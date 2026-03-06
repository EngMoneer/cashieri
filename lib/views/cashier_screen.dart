import 'dart:io';
import 'package:cashieri/controllers/casher_controller.dart';
import 'package:cashieri/widget/textformfilde.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/inventory_controller.dart';

class CashierScreen extends StatelessWidget {
  final InventoryController invCtrl = Get.put(InventoryController());
  final CashierController cashCtrl = Get.put(CashierController());

  final FocusNode searchFocus =
      FocusNode(); //هذه الأداة للتحكم في لوحة المفاتيح. عند استدعاء

  CashierScreen({Key? key}) : super(key: key);

  // --------------------------------------------------------
  // 💸 1. نافذة الصندوق الذكية (الجديدة)
  // --------------------------------------------------------
  void _showCheckoutDialog(BuildContext context) {
    searchFocus.unfocus();
    // تصفير المربعات قبل فتح النافذة
    cashCtrl.amountPaidController.text = cashCtrl.totalAmount.value.toString();
    cashCtrl.typedPaidAmount.value =
        cashCtrl.totalAmount.value; // 🆕 إخبار المراقب بالرقم الافتراضي
    cashCtrl.casualNameController.clear();
    cashCtrl.selectedPaymentType.value = 'نقد';
    cashCtrl.selectedCustomerId.value = null;

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'إتمام الدفع 🧾',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. عرض الإجمالي الثابت
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'الإجمالي المطلوب:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${cashCtrl.totalAmount.value} ريال',
                        style: const TextStyle(
                          color: Colors.teal,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),

                // 2. 🆕 مربع المبلغ المدفوع (أصبح ذكياً ومراقباً)
                TextField(
                  onTapOutside: (event) => searchFocus.unfocus(),
                  autofocus: false,
                  focusNode: searchFocus,
                  controller: cashCtrl.amountPaidController,
                  keyboardType: TextInputType.number,
                  // 🪄 السطر السحري: في كل مرة تكتب رقماً، نحدث المراقب فوراً!
                  onChanged: (value) => cashCtrl.typedPaidAmount.value =
                      double.tryParse(value) ?? 0.0,
                  decoration: InputDecoration(
                    labelText: 'المبلغ المستلم من الزبون',
                    prefixIcon: const Icon(
                      Icons.payments_outlined,
                      color: Colors.teal,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // 3. 🆕 لوحة (المتبقي) التفاعلية اللحظية
                Obx(() {
                  double remaining = cashCtrl.instantRemaining;
                  bool hasDebt = remaining > 0; // هل يوجد دين؟
                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      // إذا كان هناك دين يصبح أحمر فاتح، وإذا كان مسدداً يصبح أخضر فاتح
                      color: hasDebt
                          ? Colors.red.shade50
                          : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: hasDebt ? Colors.red : Colors.green,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'المتبقي (الدين):',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: hasDebt ? Colors.red : Colors.green,
                          ),
                        ),
                        Text(
                          '${hasDebt ? remaining : 0} ريال',
                          style: TextStyle(
                            color: hasDebt ? Colors.red : Colors.green,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 15),

                // 4. أزرار اختيار نوع الدفع
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPaymentRadio('نقد', Icons.money),
                      _buildPaymentRadio('هامش_دين', Icons.edit_note),
                      _buildPaymentRadio('دين_رسمي', Icons.handshake),
                    ],
                  ),
                ),
                const SizedBox(height: 15),

                // 5. واجهة تتغير بذكاء حسب نوع الدفع
                Obx(() {
                  if (cashCtrl.selectedPaymentType.value == 'هامش_دين') {
                    return CustomTextField(
                      controller: cashCtrl.casualNameController,
                      labelText: 'وصف أو اسم الزبون (مثال: صاحب البقالة)',
                      prefixIcon: Icons.person_outline,
                    );
                  } else if (cashCtrl.selectedPaymentType.value == 'دين_رسمي') {
                    if (cashCtrl.custCtrl.customers.isEmpty) {
                      return const Text(
                        'لا يوجد عملاء رسميون مسجلون! اذهب لشاشة العملاء أولاً.',
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      );
                    }
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          hint: const Text('اختر العميل الرسمي'),
                          value: cashCtrl.selectedCustomerId.value,
                          items: cashCtrl.custCtrl.customers.map((customer) {
                            return DropdownMenuItem<int>(
                              value: customer.id,
                              child: Text(
                                customer.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) =>
                              cashCtrl.selectedCustomerId.value = value,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
            onPressed: () => cashCtrl.processCheckout(),
            child: const Text(
              'حفظ الفاتورة',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // أداة مساعدة لرسم أزرار نوع الدفع
  Widget _buildPaymentRadio(String value, IconData icon) {
    bool isSelected = cashCtrl.selectedPaymentType.value == value;
    String label = value == 'نقد'
        ? 'نقد'
        : value == 'هامش_دين'
        ? 'طياري'
        : 'رسمي';
    return GestureDetector(
      onTap: () => cashCtrl.selectedPaymentType.value = value,
      child: Column(
        children: [
          Icon(icon, color: isSelected ? Colors.teal : Colors.grey, size: 30),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.teal : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------
  // 🛒 2. نافذة السلة السفلية
  // --------------------------------------------------------
  void _showCartBottomSheet(BuildContext context) {
    searchFocus.unfocus();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(15),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const Text(
              'سلة المشتريات 🛒',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const Divider(),
            Expanded(
              child: Obx(() {
                if (cashCtrl.cartItems.isEmpty)
                  return const Center(child: Text('السلة فارغة حالياً!'));
                return ListView.builder(
                  itemCount: cashCtrl.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cashCtrl.cartItems[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child:
                            item.product.imagePath != null &&
                                item.product.imagePath!.isNotEmpty
                            ? Image.file(
                                File(item.product.imagePath!),
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 50,
                                height: 50,
                                color: Colors.teal.shade50,
                                child: const Icon(
                                  Icons.image,
                                  color: Colors.teal,
                                ),
                              ),
                      ),
                      title: Text(
                        item.product.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'الإجمالي: ${item.totalPrice} ريال',
                        style: const TextStyle(color: Colors.green),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.add_circle,
                              color: Colors.teal,
                            ),
                            onPressed: () => cashCtrl.addToCart(item.product),
                          ),
                          Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle,
                              color: Colors.red,
                            ),
                            onPressed: () =>
                                cashCtrl.removeFromCart(item.product),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
            const Divider(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.point_of_sale),
                label: Obx(
                  () => Text(
                    'إتمام الدفع (${cashCtrl.totalAmount.value} ريال)',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                onPressed: () {
                  if (cashCtrl.cartItems.isEmpty) {
                    Get.snackbar(
                      'تنبيه',
                      'السلة فارغة!',
                      backgroundColor: Colors.orange,
                      colorText: Colors.white,
                    );
                    return;
                  }
                  // بدلاً من الخصم مباشرة، نفتح نافذة الصندوق الذكية!
                  _showCheckoutDialog(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------
  // 📦 3. واجهة الكاشير الرئيسية (لم تتغير، فقط أضفنا Directionality)
  // --------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        child: Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            title: const Text(
              'نقطة البيع (الكاشير)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  focusNode: searchFocus,
                  autofocus: false,
                  onTapOutside: (event) => searchFocus.unfocus(),
                  onChanged: (value) => cashCtrl.searchQuery.value = value,
                  decoration: InputDecoration(
                    hintText: 'ابحث عن منتج...',
                    prefixIcon: const Icon(Icons.search, color: Colors.teal),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              Container(
                height: 45,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Obx(() {
                  final categories = cashCtrl.categories;
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      return Obx(() {
                        final isSelected =
                            cashCtrl.selectedCategory.value == cat;
                        return GestureDetector(
                          onTap: () {
                            searchFocus.unfocus();
                            cashCtrl.selectedCategory.value = isSelected
                                ? 'الكل'
                                : cat;
                          },
                          child: Container(
                            margin: const EdgeInsets.only(left: 8.0),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.teal : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.teal
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                cat,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      });
                    },
                  );
                }),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: Obx(() {
                  final products = cashCtrl.filteredProducts;
                  if (products.isEmpty) {
                    return const Center(
                      child: Text(
                        'لا يوجد منتجات تطابق بحثك 🤷‍♂️',
                        style: TextStyle(color: Colors.grey, fontSize: 18),
                      ),
                    );
                  }
                  return GridView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.all(10),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return InkWell(
                        onTap: () {
                          searchFocus.unfocus();
                          cashCtrl.addToCart(product);
                        },
                        child: Card(
                          elevation: 2,
                          color: product.stock > 0
                              ? Colors.white
                              : Colors.red.shade50,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 3,
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(15),
                                  ),
                                  child:
                                      product.imagePath != null &&
                                          product.imagePath!.isNotEmpty
                                      ? Image.file(
                                          File(product.imagePath!),
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          color: Colors.teal.shade50,
                                          child: const Icon(
                                            Icons.image_not_supported,
                                            size: 40,
                                            color: Colors.teal,
                                          ),
                                        ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        product.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${product.sellPrice} ريال',
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'المخزن: ${product.stock}',
                                        style: TextStyle(
                                          color: product.stock > 0
                                              ? Colors.grey
                                              : Colors.red,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),

          bottomNavigationBar: Obx(() {
            if (cashCtrl.cartItems.isEmpty) return const SizedBox.shrink();

            return GestureDetector(
              onTap: () => _showCartBottomSheet(context),
              child: Container(
                height: 60,
                margin: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shopping_cart, color: Colors.white),
                        const SizedBox(width: 10),
                        Text(
                          '${cashCtrl.cartItems.length} منتجات',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'الإجمالي: ${cashCtrl.totalAmount.value} ريال',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
