class ProductModel {
  final int? id;
  final String name;
  final String category;
  final double buyPrice;
  final double sellPrice;
  final int stock;
  final String? imagePath; // 📸 المكان الجديد للصورة (وضعنا ؟ لأنه قد لا يضيف التاجر صورة)

  ProductModel({
    this.id,
    required this.name,
    required this.category,
    required this.buyPrice,
    required this.sellPrice,
    required this.stock,
    this.imagePath, // 📸
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'buyPrice': buyPrice,
      'sellPrice': sellPrice,
      'stock': stock,
      'imagePath': imagePath, // 📸
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'],
      name: map['name'],
      category: map['category'] ?? 'عام',
      buyPrice: map['buyPrice'],
      sellPrice: map['sellPrice'],
      stock: map['stock'],
      imagePath: map['imagePath'], // 📸
    );
  }
}