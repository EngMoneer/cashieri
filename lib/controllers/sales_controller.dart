import 'package:cashieri/controllers/casher_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/sale_model.dart';
import '../database/database_helper.dart';

class SalesController extends GetxController {
  var sales = <SaleModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchSales();
  }

  // 📥 دالة جلب الفواتير (المحدثة والذكية)
  Future<void> fetchSales() async {
    final db = await DatabaseHelper.instance.database;

    // 🪄 السحر البرمجي هنا (SQL JOIN):
    // نأمر الخزنة بدمج جدول المبيعات مع جدول العملاء لجلب الاسم الحقيقي
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        sales.*, 
        -- إذا كان العميل رسمياً، اجلب اسمه من جدول العملاء.. وإلا استخدم اسم الزبون الطياري
        COALESCE(customers.name, sales.customerName) AS customerName 
      FROM sales
      LEFT JOIN customers ON sales.customerId = customers.id
      ORDER BY sales.id DESC
    ''');

    sales.value = maps.map((map) => SaleModel.fromMap(map)).toList();
  }
  // 🆕 مربع نص لكتابة مبلغ التسديد
  final paymentController = TextEditingController();

  // 💸 دالة تسديد الدين
  Future<void> payDebt(SaleModel sale) async {
    // 1. قراءة المبلغ الذي كتبه التاجر
    double payment = double.tryParse(paymentController.text) ?? 0.0;

    // 2. جدار حماية لمنع إدخال أرقام وهمية أو أكبر من الدين نفسه!
    if (payment <= 0 || payment > sale.remainingAmount) {
      Get.snackbar('تنبيه', 'المبلغ غير صحيح أو أكبر من الدين!', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    // 3. العمليات الحسابية والتقاط وقت التسديد
    double newPaid = sale.amountPaid + payment;
    double newRemaining = sale.remainingAmount - payment;
    DateTime now = DateTime.now();
    int h = now.hour;
    String amPm = h >= 12 ? 'م' : 'ص';
    h = h % 12;
    if (h == 0) h = 12;
    String m = now.minute.toString().padLeft(2, '0');
    String nowTime = '${now.toString().substring(0, 10)}  $h:$m $amPm'; // ⏰ وقت التسديد بنظام 12

    // 4. فتح الخزنة وتحديث الفاتورة وتاريخها
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'sales',
      {
        'amountPaid': newPaid,
        'remainingAmount': newRemaining,
        'lastPaymentDate': nowTime, // 🆕 ختم الفاتورة بتاريخ اللحظة!
      },
      where: 'id = ?',
      whereArgs: [sale.id],
    );

    // 5. تنظيف المربع، تحديث الشاشة، إغلاق النافذة، والاحتفال!
    paymentController.clear();
    fetchSales();
    // 5. تنظيف المربع، تحديث الشاشة
    paymentController.clear();
    fetchSales(); // هذا يحدّث دفتر الفواتير

    // 🪄 السطر السحري الجديد: إجبار الكاشير على تحديث شريط الإحصائيات السفلي!
    if (Get.isRegistered<CashierController>()) {
      Get.find<CashierController>().fetchDailySummary();
    }// تحديث دفتر المبيعات فوراً ليتغير اللون
    Get.back(); // إغلاق النافذة
    Get.snackbar('تم التسديد', 'تم خصم الدفعة من الدين بنجاح! 💸', backgroundColor: Colors.green, colorText: Colors.white);
  }
}