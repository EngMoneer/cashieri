import 'package:cashieri/controllers/backup_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/main_controller.dart';
import 'cashier_screen.dart';
import 'inventory_screen.dart';
import 'customer_screen.dart';
import 'sales_screen.dart';
import 'finance_screen.dart'; // 🆕 1. استدعاء شاشة المالية والأرباح

class MainScreen extends StatelessWidget {
  final MainController controller = Get.put(MainController());
  final BackupController backupCtrl = Get.put(BackupController());

  // 🆕 2. أضفنا شاشة المالية لتصبح رقم 5 في القائمة (المؤشر رقم 4)
  final List<Widget> screens = [
    CashierScreen(),
    InventoryScreen(),
    CustomerScreen(),
    SalesScreen(),
    FinanceScreen(), // 📊 الشاشة الخامسة (المالية)
  ];

  MainScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Obx(() => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.indigo), // لون زر القائمة
          toolbarHeight: 40, // جعلناه صغيراً لكي لا يأخذ مساحة
        ),
        body: screens[controller.selectedIndex.value],
        // 🛡️ القائمة الجانبية المخفية للإدارة والأمان
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.blueGrey.shade900),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.security, size: 40, color: Colors.greenAccent),
                    SizedBox(height: 10),
                    Text('Online Phone', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('المدير: منير عبدالرحمن حسين الرصابي', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.cloud_upload, color: Colors.blue),
                title: const Text('نسخ احتياطي للبيانات', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('حفظ نسخة في درايف أو واتساب', style: TextStyle(fontSize: 11)),
                onTap: () {
                  Get.back(); // إغلاق القائمة الجانبية
                  backupCtrl.exportDatabase(); // تشغيل النسخ
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.settings_backup_restore, color: Colors.orange),
                title: const Text('استعادة البيانات', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('استرجاع نسخة سابقة', style: TextStyle(fontSize: 11)),
                onTap: () {
                  Get.back();
                  backupCtrl.importDatabase(); // تشغيل الاستعادة
                },
              ),
            ],
          ),
        ),

        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.selectedIndex.value,
          onTap: (index) => controller.selectedIndex.value = index,
          selectedItemColor: Colors.indigo, // لون التفعيل
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          type: BottomNavigationBarType.fixed, // 👈 مهم جداً لكي تظهر كل الأزرار الخمسة
          elevation: 10,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.point_of_sale_outlined), activeIcon: Icon(Icons.point_of_sale), label: 'الكاشير'),
            BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory), label: 'المخزن'),
            BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: 'العملاء'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'المبيعات'),

            // 🆕 3. الزر الخامس الخاص بالمالية والأرباح مع أيقونة مناسبة
            BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), activeIcon: Icon(Icons.analytics), label: 'المالية'),
          ],
        ),
      )),
    );
  }
}