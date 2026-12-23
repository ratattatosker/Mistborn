import 'package:control_core/control_core.dart';
import 'package:material_ui/material_ui.dart';

/// Iconos de Lucide (licencia ISC, `fonts/LICENCIA_LUCIDE.txt`).
abstract final class Ic {
  static const _f = 'Lucide';
  static const pizza = IconData(0xe354, fontFamily: _f);
  static const milk = IconData(0xe399, fontFamily: _f);
  static const iceCream = IconData(0xe353, fontFamily: _f);
  static const cigarette = IconData(0xe2c6, fontFamily: _f);
  static const cookie = IconData(0xe26b, fontFamily: _f);
  static const popcorn = IconData(0xe4be, fontFamily: _f);
  static const cup = IconData(0xe2d1, fontFamily: _f);
  static const glass = IconData(0xe2d5, fontFamily: _f);
  static const beer = IconData(0xe2cf, fontFamily: _f);
  static const bottle = IconData(0xe67b, fontFamily: _f);
  static const zap = IconData(0xe1b4, fontFamily: _f);
  static const lollipop = IconData(0xe4bd, fontFamily: _f);
  static const candy = IconData(0xe391, fontFamily: _f);
  static const coins = IconData(0xe097, fontFamily: _f);
  static const egg = IconData(0xe25d, fontFamily: _f);
  static const cake = IconData(0xe4b9, fontFamily: _f);
  static const dessert = IconData(0xe4bb, fontFamily: _f);
  static const donut = IconData(0xe4bc, fontFamily: _f);
  static const croissant = IconData(0xe2ae, fontFamily: _f);
  static const nut = IconData(0xe39b, fontFamily: _f);
  static const bag = IconData(0xe15b, fontFamily: _f);
  static const flame = IconData(0xe0d2, fontFamily: _f);
  static const package = IconData(0xe129, fontFamily: _f);
  static const packageIn = IconData(0xe268, fontFamily: _f);
  static const packageOut = IconData(0xe267, fontFamily: _f);
  static const banknote = IconData(0xe052, fontFamily: _f);
  static const cart = IconData(0xe15c, fontFamily: _f);
  static const tag = IconData(0xe17f, fontFamily: _f);
  static const receipt = IconData(0xe3d3, fontFamily: _f);
  static const store = IconData(0xe3e4, fontFamily: _f);
  static const paste = IconData(0xe3e8, fontFamily: _f);
  static const copy = IconData(0xe09e, fontFamily: _f);
  static const sun = IconData(0xe178, fontFamily: _f);
  static const moon = IconData(0xe11e, fontFamily: _f);
  static const plus = IconData(0xe13d, fontFamily: _f);
  static const minus = IconData(0xe11c, fontFamily: _f);
  static const pencil = IconData(0xe1f9, fontFamily: _f);
  static const check = IconData(0xe06c, fontFamily: _f);
  static const chevronRight = IconData(0xe06f, fontFamily: _f);
  static const sunMoon = IconData(0xe2b2, fontFamily: _f);
  static const boxes = IconData(0xe2d0, fontFamily: _f);
  static const clipboardCheck = IconData(0xe219, fontFamily: _f);
  static const history = IconData(0xe1f5, fontFamily: _f);
  static const chart = IconData(0xe2a3, fontFamily: _f);
  static const inbox = IconData(0xe0f7, fontFamily: _f);
  static const languages = IconData(0xe0fe, fontFamily: _f);
  static const backup = IconData(0xe3ab, fontFamily: _f);
  static const palette = IconData(0xe1dd, fontFamily: _f);
}

/// Un color por tipo de producto; se oscurecen en los temas claros.
enum Family {
  comida(Color(0xFFFF8453)),
  bebida(Color(0xFF36C9DE)),
  cigarro(Color(0xFFC99763)),
  galleta(Color(0xFFFFD866)),
  caramelo(Color(0xFFFF7DB8)),
  dulce(Color(0xFFA98BFF)),
  otro(Color(0xFFB0B0B0));

  final Color color;
  const Family(this.color);
}

/// Palabra del nombre → icono y tipo. Gana la primera que aparece.
const _products = <(String, IconData, Family)>[
  ('pizza', Ic.pizza, Family.comida),
  ('yogurt', Ic.milk, Family.comida),
  ('crema de leche', Ic.milk, Family.comida),
  ('helado', Ic.iceCream, Family.comida),
  ('cigarro', Ic.cigarette, Family.cigarro),
  ('galleta', Ic.cookie, Family.galleta),
  ('sorbeto', Ic.cookie, Family.galleta),
  ('pellys', Ic.popcorn, Family.galleta),
  ('saltitaco', Ic.popcorn, Family.galleta),
  ('refresco', Ic.cup, Family.bebida),
  ('nayara', Ic.cup, Family.bebida),
  ('jugo', Ic.glass, Family.bebida),
  ('nectar', Ic.glass, Family.bebida),
  ('agua', Ic.glass, Family.bebida),
  ('cerveza', Ic.beer, Family.bebida),
  ('malta', Ic.beer, Family.bebida),
  ('ron ', Ic.bottle, Family.bebida),
  ('whisky', Ic.bottle, Family.bebida),
  ('planchao', Ic.bottle, Family.bebida),
  ('energizante', Ic.zap, Family.bebida),
  ('chupa', Ic.lollipop, Family.caramelo),
  ('caramelo', Ic.candy, Family.caramelo),
  ('chicle', Ic.candy, Family.caramelo),
  ('mentiplus', Ic.candy, Family.caramelo),
  ('botoneta', Ic.candy, Family.caramelo),
  ('peter', Ic.candy, Family.caramelo),
  ('moneda', Ic.coins, Family.caramelo),
  ('huevo', Ic.egg, Family.caramelo),
  ('pastel', Ic.cake, Family.dulce),
  ('bizcocho', Ic.cake, Family.dulce),
  ('ponque', Ic.cake, Family.dulce),
  ('parranda', Ic.dessert, Family.dulce),
  ('merenguito', Ic.dessert, Family.dulce),
  ('raspadura', Ic.dessert, Family.dulce),
  ('mantecado', Ic.donut, Family.dulce),
  ('paniqu', Ic.croissant, Family.dulce),
  ('turron', Ic.nut, Family.dulce),
  ('mani', Ic.nut, Family.dulce),
  ('jabita', Ic.bag, Family.otro),
  ('fosforera', Ic.flame, Family.otro),
];

(IconData, Family) productLook(String name) {
  final k = normalizeKey(name);
  for (final (word, icon, family) in _products) {
    if (k.contains(word)) return (icon, family);
  }
  return (Ic.package, Family.otro);
}
