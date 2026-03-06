import 'package:cashieri/views/customer_profile_screen.dart';
import 'package:cashieri/widget/textformfilde.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/customer_controller.dart';

class CustomerScreen extends StatelessWidget {
  final CustomerController controller = Get.put(CustomerController());

  CustomerScreen({Key? key}) : super(key: key);

  void _showAddCustomerSheet(BuildContext context) {
    controller.nameController.clear();
    controller.phoneController.clear();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('إضافة عميل رسمي 🤝', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            const SizedBox(height: 20),
            CustomTextField(controller: controller.nameController, labelText: 'اسم العميل / المحل', prefixIcon: Icons.person),
            const SizedBox(height: 15),
            CustomTextField(controller: controller.phoneController, labelText: 'رقم الهاتف', prefixIcon: Icons.phone, keyboardType: TextInputType.phone),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                onPressed: () => controller.saveCustomerFromUI(),
                child: const Text('حفظ العميل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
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
          title: const Text('العملاء الرسميون 👥', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Obx(() {
          if (controller.customers.isEmpty) {
            return const Center(
              child: Text('لا يوجد عملاء مسجلين حالياً.\nاضغط على الزر بالأسفل لإضافة عميل.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 18)),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 80, top: 10),
            itemCount: controller.customers.length,
            itemBuilder: (context, index) {
              final customer = controller.customers[index];
            // 🪄 جعلنا البطاقة قابلة للضغط لتفتح كشف الحساب
              return InkWell(
                onTap: () {
                  // عند الضغط، ننتقل لشاشة الملف الشخصي ونرسل بيانات العميل إليها
                  Get.to(() => CustomerProfileScreen(customer: customer));
                },
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: Colors.blue.shade50, child: const Icon(Icons.person, color: Colors.blueAccent)),
                    title: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text(customer.phone.toString(), style: const TextStyle(color: Colors.grey)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey), // سهم صغير للدلالة على وجود صفحة بالداخل
                  ),
                ),
              );
            },
          );
        }),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddCustomerSheet(context),
          icon: const Icon(Icons.person_add),
          label: const Text('إضافة عميل', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}