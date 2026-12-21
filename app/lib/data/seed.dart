import 'package:control_core/control_core.dart';

import 'repo.dart';

/// Catálogo e inventario inicial reales del director (21/12/2026, D-12).
/// Solo productos con existencias; precios del ciclo 08–10/12 y los que dio él.
const _seed = [
  ('Caramelo duros de 30', '30', '12'),
  ('Caramelos Alokados', '30', '102'),
  ('Caramelos de Leche', '50', '117'),
  ('Caramelos en Paquetes', '400', '6'),
  ('Caramelos Un Gustazo', '30', '286'),
  ('Chicle', '50', '21'),
  ('Chicle Americano', '100', '29'),
  ('Chicle con Calcomanía', '50', '76'),
  ('Chupa Chupa XXL', '100', '34'),
  ('Cigarro Criollo de Caja', '800', '20,15'),
  ('Cigarro H.U. Sin Filtro', '1100', '13,20'),
  ('Energizante Tigon', '750', '26'),
  ('Galletas Borbom', '200', '8'),
  ('Galletas Creme', '300', '32'),
  ('Galletas Maria Medianas', '550', '24'),
  ('Galletas Mini Soda', '200', '2'),
  ('Galletas Porleo', '250', '2'),
  ('Huevo Sorpresas', '160', '12'),
  ('Jabita de Nailon', '20', '50'),
  ('Malta Guajira', '850', '18'),
  ('Mantecados', '70', '20'),
  ('Mentiplus Freegels', '260', '22'),
  ('Moneda de Chocolate', '40', '46'),
  ('Nayara', '50', '152'),
  ('Néctar', '900', '66'),
  ('Parranda Chiquita', '800', '28'),
  ('Parranda Mediana', '900', '33'),
  ('Pellys', '350', '10'),
  ('Peter (60)', '60', '35'),
  ('Pizzas', '350', '127'),
  ('Pomos de Agua Mineral', '350', '13'),
  ('Raspadura', '120', '1'),
  ('Refresco de Lata', '700', '23'),
  ('Refresco Frio Cups', '280', '139'),
  ('Ron Royal Blue', '2000', '4'),
  ('Saltitacos', '450', '10'),
  ('Turron de Coco (180)', '180', '41'),
  ('Turrones De Coco (160)', '160', '4'),
  ('Yogurt en Vaso', '150', '122'),
  ('Paniquiques Peque', '80', '52'),
  ('Pastica de Mani Molida Grande', '400', '35'),
];

/// En una instalación limpia (sin productos ni ciclos) carga el catálogo y
/// abre un ciclo que empieza hoy con ese inventario inicial. Solo una vez.
Future<void> seedIfEmpty(Repo repo, {DateTime? today}) async {
  if (await repo.setting('precargado') != null) return;
  await repo.setSetting('precargado', '1');
  if ((await repo.products()).isNotEmpty || (await repo.cycles()).isNotEmpty) return;
  final now = today ?? DateTime.now();
  final cycle = await repo.createCycle(CommercialDate(now.year, now.month, now.day));
  for (final (name, price, qty) in _seed) {
    final cigar = name.startsWith('Cigarro');
    final id = await repo.addProduct(name, Dec.parse(price), step: cigar ? Dec.parse('0,05') : null);
    await repo.setCount(cycle, id, 'inicial', Dec.parse(qty));
  }
}
