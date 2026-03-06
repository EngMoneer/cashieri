import 'product_model.dart';

class CartItemModel {
  final ProductModel product; // المنتج نفسه بكل تفاصيله (اسمه، سعره، الخ)
  int quantity; // الكمية المطلوبة للبيع (لم نجعلها final لأننا قد نزيدها أو ننقصها في السلة)

  CartItemModel({
    required this.product,
    this.quantity = 1, // افتراضياً: أول ما تضيف منتج للكاشير، تكون الكمية حبة واحدة
  });

  // 🧮 دالة سحرية صغيرة تحسب الإجمالي لهذا العنصر فوراً (سعر البيع × الكمية المطلوبة)
  double get totalPrice => product.sellPrice * quantity;
}