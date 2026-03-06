import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart'; // 📸 استدعينا أداة الاستوديو
import '../models/product_model.dart';
import '../database/database_helper.dart';

class InventoryController extends GetxController {
  var products = <ProductModel>[].obs;

  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final buyPriceController = TextEditingController();
  final sellPriceController = TextEditingController();
  final stockController = TextEditingController();

  // 📸 قطعة الليجو 1: إطار مؤقت لحفظ "عنوان الصورة" ونراقبه بـ obs ليتحدث التصميم فوراً
  var selectedImagePath = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('products');
    products.value = maps.map((map) => ProductModel.fromMap(map)).toList();
  }

  Future<void> addProduct(ProductModel product) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('products', product.toMap());
    fetchProducts();
  }

  Future<void> updateProduct(ProductModel product) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('products', product.toMap(), where: 'id = ?', whereArgs: [product.id]);
    fetchProducts();
  }

  Future<void> deleteProduct(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
    fetchProducts();
  }

  // 📸 قطعة الليجو 2: دالة تفتح استوديو الهاتف وتأخذ عنوان الصورة
  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    // نطلب من الأداة فتح الاستوديو (gallery)
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      // إذا اختار التاجر صورة، نضع عنوانها في الإطار المؤقت
      selectedImagePath.value = image.path;
    }
  }

  // ➕ دالة إضافة منتج جديد
  void saveProductFromUI() {
    if (nameController.text.isEmpty || categoryController.text.isEmpty || buyPriceController.text.isEmpty ||
        sellPriceController.text.isEmpty || stockController.text.isEmpty) {
      Get.snackbar('خطأ', 'الرجاء تعبئة جميع البيانات!', backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    final newProduct = ProductModel(
      name: nameController.text,
      category: categoryController.text,
      buyPrice: double.parse(buyPriceController.text),
      sellPrice: double.parse(sellPriceController.text),
      stock: int.parse(stockController.text),
      // 📸 قطعة الليجو 3: نأخذ عنوان الصورة من الإطار المؤقت ونضعه في الكرتونة
      imagePath: selectedImagePath.value.isEmpty ? null : selectedImagePath.value,
    );

    addProduct(newProduct);

    // تنظيف المربعات
    nameController.clear();
    categoryController.clear();
    buyPriceController.clear();
    sellPriceController.clear();
    stockController.clear();
    selectedImagePath.value = ''; // 📸 تنظيف الإطار المؤقت للصور القادمة
    Get.back();
    Get.snackbar('نجاح', 'تمت إضافة البضاعة إلى المخزن 🥳', backgroundColor: Colors.green, colorText: Colors.white);
  }

  // 📝 دالة تجهيز التعديل
  void prepareEdit(ProductModel product) {
    nameController.text = product.name;
    categoryController.text = product.category;
    buyPriceController.text = product.buyPrice.toString();
    sellPriceController.text = product.sellPrice.toString();
    stockController.text = product.stock.toString();
    // 📸 قطعة الليجو 4: إذا أردنا تعديل منتج، نجلب صورته القديمة ونضعها في الإطار
    selectedImagePath.value = product.imagePath ?? '';
  }

  // 💾 دالة حفظ التعديلات
  void saveEditedProductFromUI(int productId) {
    if (nameController.text.isEmpty || categoryController.text.isEmpty || buyPriceController.text.isEmpty ||
        sellPriceController.text.isEmpty || stockController.text.isEmpty) {
      Get.snackbar('خطأ', 'الرجاء تعبئة جميع البيانات!', backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    final updatedProduct = ProductModel(
      id: productId,
      name: nameController.text,
      category: categoryController.text,
      buyPrice: double.parse(buyPriceController.text),
      sellPrice: double.parse(sellPriceController.text),
      stock: int.parse(stockController.text),
      // 📸 قطعة الليجو 5: تحديث عنوان الصورة في الكرتونة
      imagePath: selectedImagePath.value.isEmpty ? null : selectedImagePath.value,
    );

    updateProduct(updatedProduct);

    nameController.clear();
    categoryController.clear();
    buyPriceController.clear();
    sellPriceController.clear();
    stockController.clear();
    selectedImagePath.value = ''; // 📸 تنظيف
    Get.back();
    Get.snackbar('تم التعديل', 'تم تحديث بيانات المنتج بنجاح ✏️', backgroundColor: Colors.blue, colorText: Colors.white);
  }
}