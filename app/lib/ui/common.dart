import 'dart:convert';
import 'dart:io';

import 'package:control_core/control_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repo.dart';
import 'style.dart';

/// Ejecuta [f] y muestra el error al usuario en vez de tragárselo.
Future<bool> guard(BuildContext context, Future<void> Function() f) async {
  try {
    await f();
    return true;
  } catch (e) {
    if (context.mounted) {
      final msg = switch (e) {
        StateError(:final message) => message,
        ArgumentError(:final message) => '$message',
        FormatException(:final message) => message,
        _ => '$e',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
    return false;
  }
}

/// Pide un número decimal. Devuelve null si se cancela.
Future<Dec?> askNumber(BuildContext context, String title, {Dec? initial, String? hint}) async {
  final ctl = TextEditingController(text: initial?.format() ?? '');
  String? error;
  return showDialog<Dec>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        void submit() {
          try {
            Navigator.pop(ctx, Dec.parse(ctl.text));
          } on FormatException {
            setState(() => error = 'Número no válido');
          }
        }

        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: ctl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            decoration: InputDecoration(hintText: hint, errorText: error),
            onSubmitted: (_) => submit(),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(onPressed: submit, child: const Text('Aceptar')),
          ],
        );
      },
    ),
  );
}

Future<String?> askText(BuildContext context, String title, {String initial = '', String? hint}) {
  final ctl = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctl,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text.trim()), child: const Text('Aceptar')),
      ],
    ),
  );
}

/// Selector de producto: primero los que más se anotan, para elegir casi
/// siempre sin escribir. Muestra el precio para distinguir nombres iguales.
Future<ProductRow?> pickProduct(BuildContext context, Repo repo) async {
  final all = await repo.products(onlyActive: true, byUse: true);
  if (!context.mounted) return null;
  return showModalBottomSheet<ProductRow>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      var q = '';
      return StatefulBuilder(builder: (ctx, setState) {
        final k = normalizeKey(q);
        final list = all.where((p) => normalizeKey(p.name).contains(k)).toList();
        return Container(
          height: MediaQuery.sizeOf(ctx).height * 0.85,
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom), // el teclado no tapa la lista
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar producto'),
                onChanged: (v) => setState(() => q = v),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('Ningún producto activo coincide'))
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) => ListTile(
                        minTileHeight: 52,
                        leading: ProductAvatar(list[i].name, size: 36),
                        title: Text(list[i].name, style: ts(16.5, FontWeight.w600)),
                        trailing: FutureBuilder(
                          future: repo.currentPrice(list[i].id),
                          builder: (_, s) => Text(s.data?.money() ?? '', style: ts(15.5, FontWeight.w600, ctx.pal.muted)),
                        ),
                        onTap: () => Navigator.pop(ctx, list[i]),
                      ),
                    ),
            ),
          ]),
        );
      });
    },
  );
}

/// Muestra un informe de texto con botón de copiar.
Future<void> showReport(BuildContext context, String title, String text) => Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (ctx) => Scaffold(
          appBar: AppBar(title: Text(title), actions: [
            IconButton(
              tooltip: 'Copiar',
              icon: const Icon(Icons.copy),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: text));
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Informe copiado')));
                }
              },
            ),
          ]),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SelectableText(text, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
          ),
        ),
      ),
    );

Future<bool> confirm(BuildContext context, String title, String body, {String ok = 'Aceptar'}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ok)),
        ],
      ),
    ) ??
    false;

/// Escribe [content] en un fichero temporal [name] y abre el menú de
/// compartir de Android (guardar en Drive, enviar por WhatsApp, etc.).
Future<void> shareText(BuildContext context, String name, String content) => guard(context, () async {
      final f = File(p.join((await getTemporaryDirectory()).path, name));
      await f.writeAsString(content);
      await SharePlus.instance.share(ShareParams(files: [XFile(f.path)], subject: name));
    });

Future<void> shareFile(BuildContext context, File f) =>
    guard(context, () => SharePlus.instance.share(ShareParams(files: [XFile(f.path)], subject: p.basename(f.path))));

/// Elige un fichero y devuelve sus bytes (null si se cancela). Rechaza los
/// mayores de [maxBytes].
Future<List<int>?> pickBytes(BuildContext context, {int maxBytes = 50 * 1024 * 1024}) async {
  List<int>? out;
  await guard(context, () async {
    final f = await FilePicker.pickFile(dialogTitle: 'Elegir archivo');
    if (f == null) return;
    final len = await f.length();
    if (len != null && len > maxBytes) throw StateError('Archivo demasiado grande (${len ~/ 1024} KB).');
    out = await f.readAsBytes();
  });
  return out;
}

/// Lee un fichero de texto (TXT, CSV, chat exportado). Avisa si no es texto.
Future<String?> pickTextFile(BuildContext context) async {
  final bytes = await pickBytes(context, maxBytes: 2 * 1024 * 1024);
  if (bytes == null || !context.mounted) return null;
  try {
    return utf8.decode(bytes).replaceFirst('\uFEFF', '');
  } on FormatException {
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El archivo no es texto UTF-8: no se ha podido leer.')));
    return null;
  }
}
