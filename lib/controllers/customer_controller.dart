import 'dart:ffi';

import 'package:cashieri/controllers/casher_controller.dart';
import 'package:cashieri/controllers/sales_controller.dart';
import 'package:cashieri/database/database_helper.dart';
import 'package:cashieri/models/customer_model.dart';
import 'package:cashieri/models/sale_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomerController extends GetxController {
  var customers = <CustomerModel>[].obs;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  // --------------------------------------------------------
  // 📊 متغيرات كشف حساب العميل (الجديدة)
  // --------------------------------------------------------
  var customerSales = <SaleModel>[].obs; // قائمة فواتير العميل المحدد
  var totalCustomerDebt = 0.0.obs;       // إجمالي الديون المتراكمة عليه

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    fetchCustomers();
  }

  Future<void> fetchCustomers() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('customers');
    customers.value = maps.map((e) => CustomerModel.fromMap(e)).toList();
  }

  Future<void> addCustomers(CustomerModel customer) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('customers', customer.toMap());
    fetchCustomers();
  }

  void saveCustomerFromUI() {
    if (nameController.text.isEmpty || phoneController.text.isEmpty) {
      Get.snackbar(
        'خطأ',
        'الرجاء إدخال اسم العميل ورقم هاتفه!',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }
    final newCustomer = CustomerModel(
      name: nameController.text,
      phone: phoneController.text,
    );
    addCustomers(newCustomer);
    nameController.clear();
    phoneController.clear();
    Get.back(); // إغلاق النافذة
    Get.snackbar(
      'نجاح',
      'تم تسجيل العميل الرسمي بنجاح 🤝',
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }
  // 📥 دالة جلب فواتير عميل محدد وحساب إجمالي ديونه
  Future<void> fetchCustomerSales(int customerId) async {
    final db = await DatabaseHelper.instance.database;

    // 🪄 السحر هنا: نأمر الخزنة بجلب الفواتير التي يطابق فيها رقم العميل (customerId)
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT * FROM sales 
      WHERE customerId = ? 
      ORDER BY id DESC
    ''', [customerId]);

    List<SaleModel> sales = maps.map((map) => SaleModel.fromMap(map)).toList();
    customerSales.value = sales;

    // 🧮 الحاسبة الآلية: نمر على كل فواتيره ونجمع "المتبقي" لنعرف إجمالي دينه
    double debt = 0.0;
    for (var sale in sales) {
      debt += sale.remainingAmount;
    }
    totalCustomerDebt.value = debt;
  }
  //------------------
// 🆕 مربع نص لكتابة مبلغ التسديد الشامل
  final bulkPaymentController = TextEditingController();

  // 💸 دالة التسديد الشامل (توزع المبلغ على أقدم الفواتير تلقائياً)
  Future<void> payBulkDebt(int customerId) async {
    double payment = double.tryParse(bulkPaymentController.text) ?? 0.0;

    // 🛡️ جدار حماية
    if (payment <= 0 || payment > totalCustomerDebt.value) {
      Get.snackbar('تنبيه', 'المبلغ غير صحيح أو أكبر من إجمالي الدين!', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    final db = await DatabaseHelper.instance.database;

    // 1. جلب فواتير العميل (غير المسددة فقط)، وترتيبها من الأقدم للأحدث (ASC)
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT * FROM sales 
      WHERE customerId = ? AND remainingAmount > 0
      ORDER BY id ASC
    ''', [customerId]);

    List<SaleModel> unpaidSales = maps.map((map) => SaleModel.fromMap(map)).toList();

    double remainingPayment = payment; // الفلوس التي في يدك الآن لتوزيعها

    // 2. المرور على الفواتير القديمة واحدة تلو الأخرى وتسديدها
    for (var sale in unpaidSales) {
      if (remainingPayment <= 0) break; // إذا خلصت الفلوس التي بيدك، أوقف العملية

      double payForThisInvoice = 0;

      // إذا كانت الفلوس التي بيدك تغطي الفاتورة وأكثر
      if (remainingPayment >= sale.remainingAmount) {
        payForThisInvoice = sale.remainingAmount;
      } else {
        // إذا كانت الفلوس لا تكفي إلا لتسديد جزء من الفاتورة
        payForThisInvoice = remainingPayment;
      }

      // حساب المبالغ الجديدة للفاتورة
      // حساب المبالغ الجديدة
      double newPaid = sale.amountPaid + payForThisInvoice;
      double newRemaining = sale.remainingAmount - payForThisInvoice;
      DateTime now = DateTime.now();
      int h = now.hour;
      String amPm = h >= 12 ? 'م' : 'ص';
      h = h % 12;
      if (h == 0) h = 12;
      String m = now.minute.toString().padLeft(2, '0');
      String nowTime = '${now.toString().substring(0, 10)}  $h:$m $amPm'; // ⏰ وقت التسديد بنظام 12

      // تحديث الفاتورة
      await db.update(
        'sales',
        {
          'amountPaid': newPaid,
          'remainingAmount': newRemaining,
          'lastPaymentDate': nowTime, // 🆕 تحديث التاريخ
        },
        where: 'id = ?',
        whereArgs: [sale.id],
      );

      // خصم المبلغ الذي دفعناه من الفلوس التي بيدك
      remainingPayment -= payForThisInvoice;
    }

    // 3. تنظيف المربع وتحديث الشاشات
    bulkPaymentController.clear();
    fetchCustomerSales(customerId); // تحديث كشف الحساب لترى الدين ينقص فوراً

    // إخبار باقي الموظفين (المبيعات والكاشير) بتحديث أرقامهم
    if (Get.isRegistered<SalesController>()) {
      Get.find<SalesController>().fetchSales();
    }
    if (Get.isRegistered<CashierController>()) {
      Get.find<CashierController>().fetchDailySummary();
    }

    Get.back(); // إغلاق النافذة
    Get.snackbar('تم التسديد 💸', 'تم استلام الدفعة وتوزيعها على الفواتير القديمة بنجاح!', backgroundColor: Colors.green, colorText: Colors.white);
  }
}
