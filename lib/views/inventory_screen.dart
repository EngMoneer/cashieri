import 'dart:io'; // 📸 قطعة الليجو 1: هذه المكتبة ضرورية جداً لقراءة ملفات الصور من الهاتف
import 'package:cashieri/widget/textformfilde.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/inventory_controller.dart';

class InventoryScreen extends StatelessWidget {
  final InventoryController controller = Get.put(InventoryController());

  InventoryScreen({Key? key}) : super(key: key);

  // 📸 قطعة الليجو 2: صنعنا "مربع الكاميرا" كودجت منفصل لنستخدمه في الإضافة والتعديل بسهولة
  Widget _buildImagePicker() {
    return Obx(() => GestureDetector(
      onTap: () => controller.pickImage(), // عند الضغط، نأمر الموظف بفتح الاستوديو
      child: Container(
        height: 120,
        width: 120,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.teal.shade300, width: 2, style: BorderStyle.solid),
        ),
        // هل يوجد مسار للصورة في الإطار المؤقت؟
        child: controller.selectedImagePath.value.isEmpty
            ? const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo, size: 40, color: Colors.teal),
            SizedBox(height: 8),
            Text('صورة المنتج', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
          ],
        )
        // إذا كان يوجد مسار، قم بعرض الصورة الحقيقية من ملف الهاتف
            : ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.file(
            File(controller.selectedImagePath.value),
            fit: BoxFit.cover, // لتغطية المربع بالكامل بشكل أنيق
          ),
        ),
      ),
    ));
  }

  void _showAddProductSheet(BuildContext context) {
    controller.nameController.clear();
    controller.categoryController.clear();
    controller.buyPriceController.clear();
    controller.sellPriceController.clear();
    controller.stockController.clear();
    controller.selectedImagePath.value = ''; // تصفير الصورة

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('إضافة بضاعة جديدة 📦', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal)),
              const SizedBox(height: 15),

              // 📸 وضعنا مربع الصورة هنا في أعلى النافذة
              _buildImagePicker(),
              const SizedBox(height: 20),

              CustomTextField(controller: controller.nameController, labelText: 'اسم المنتج', prefixIcon: Icons.shopping_bag_outlined),
              const SizedBox(height: 15),
              CustomTextField(controller: controller.categoryController, labelText: 'الصنف (مثال: هواتف، شواحن، كفرات)', prefixIcon: Icons.category_outlined),
              const SizedBox(height: 15),
              CustomTextField(controller: controller.buyPriceController, labelText: 'سعر الشراء (التكلفة)', prefixIcon: Icons.attach_money, keyboardType: TextInputType.number),
              const SizedBox(height: 15),
              CustomTextField(controller: controller.sellPriceController, labelText: 'سعر البيع للزبون', prefixIcon: Icons.price_check, keyboardType: TextInputType.number),
              const SizedBox(height: 15),
              CustomTextField(controller: controller.stockController, labelText: 'الكمية المتوفرة', prefixIcon: Icons.format_list_numbered, keyboardType: TextInputType.number),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  onPressed: () => controller.saveProductFromUI(),
                  child: const Text('حفظ في الخزنة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showEditProductSheet(BuildContext context, int productId) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('تعديل بيانات المنتج ✏️', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue)),
              const SizedBox(height: 15),

              // 📸 وضعنا المربع هنا أيضاً ليتمكن من تغيير الصورة
              _buildImagePicker(),
              const SizedBox(height: 20),

              CustomTextField(controller: controller.nameController, labelText: 'اسم المنتج', prefixIcon: Icons.shopping_bag_outlined),
              const SizedBox(height: 15),
              CustomTextField(controller: controller.categoryController, labelText: 'الصنف', prefixIcon: Icons.category_outlined),
              const SizedBox(height: 15),
              CustomTextField(controller: controller.buyPriceController, labelText: 'سعر الشراء (التكلفة)', prefixIcon: Icons.attach_money, keyboardType: TextInputType.number),
              const SizedBox(height: 15),
              CustomTextField(controller: controller.sellPriceController, labelText: 'سعر البيع للزبون', prefixIcon: Icons.price_check, keyboardType: TextInputType.number),
              const SizedBox(height: 15),
              CustomTextField(controller: controller.stockController, labelText: 'الكمية المتوفرة', prefixIcon: Icons.format_list_numbered, keyboardType: TextInputType.number),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                  onPressed: () => controller.saveEditedProductFromUI(productId),
                  child: const Text('حفظ التعديلات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text('مخزن البضاعة 📦', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Obx(() {
          if (controller.products.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('المخزن فارغ حالياً!\nاضغط على الزر بالأسفل لإضافة أول بضاعة.', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Colors.grey, height: 1.5)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80, top: 10),
            itemCount: controller.products.length,
            itemBuilder: (context, index) {
              final product = controller.products[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  // 📸 قطعة الليجو 3: عرض الصورة المصغرة في القائمة
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: product.imagePath != null && product.imagePath!.isNotEmpty
                    // إذا كان لديه صورة، اعرضها
                        ? Image.file(
                      File(product.imagePath!),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    )
                    // إذا لم يضف التاجر صورة، اعرض أيقونة افتراضية
                        : Container(
                      width: 60,
                      height: 60,
                      color: Colors.teal.shade50,
                      child: const Icon(Icons.image_not_supported, color: Colors.teal),
                    ),
                  ),
                  title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold,fontSize: 18)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(5)),
                          child: Text(product.category, style: const TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 4),
                        Text('سعر البيع: ${product.sellPrice} ريال', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // نقلنا رقم الكمية ليكون هنا بشكل واضح
                      Text('الكمية: ${product.stock}', style: TextStyle(fontWeight: FontWeight.bold, color: product.stock < 5 ? Colors.red : Colors.teal, fontSize: 14)),
                      SizedBox(height: 15,),
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.edit_note, color: Colors.blue, size: 28),
                              onPressed: () {
                                controller.prepareEdit(product);
                                _showEditProductSheet(context, product.id!);
                              },
                            ),
                            const SizedBox(width: 10),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 28),
                              onPressed: () => controller.deleteProduct(product.id!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddProductSheet(context),
          icon: const Icon(Icons.add),
          label: const Text('إضافة بضاعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}