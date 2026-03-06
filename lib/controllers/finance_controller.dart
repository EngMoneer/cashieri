import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../database/database_helper.dart';

class FinanceController extends GetxController {
  // 📊 شاشات العرض (العدادات اللحظية)
  var dailySales = 0.0.obs;      // إجمالي المبيعات (بكم بعنا)
  var dailyCosts = 0.0.obs;      // إجمالي التكلفة (رأس مال البضاعة المباعة)
  var dailyExpenses = 0.0.obs;   // المصروفات (غداء، إيجار، مواصلات...)
  var netProfit = 0.0.obs;       // الربح الصافي 💵

  // قائمة المصروفات لعرضها في الشاشة
  var expensesList = <ExpenseModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDailyFinance(); // جلب حسابات اليوم فور فتح الشاشة
  }

  // 📥 1. دالة جرد الحسابات اليومية
  Future<void> fetchDailyFinance() async {
    final db = await DatabaseHelper.instance.database;
    String today = DateTime.now().toString().substring(0, 10); // تاريخ اليوم فقط (مثال: 2026-03-05)

    // أ. حساب المبيعات والتكلفة من جدول المبيعات (لليوم الحالي)
    final salesResult = await db.rawQuery('''
      SELECT SUM(totalAmount) as sales, SUM(totalCost) as costs
      FROM sales WHERE date LIKE ?
    ''', ['$today%']);

    double sales = 0.0;
    double costs = 0.0;
    if (salesResult.isNotEmpty) {
      sales = double.tryParse(salesResult.first['sales']?.toString() ?? '0') ?? 0.0;
      costs = double.tryParse(salesResult.first['costs']?.toString() ?? '0') ?? 0.0;
    }

    // ب. جلب قائمة مصروفات اليوم وحساب إجماليها
    final expensesResult = await db.rawQuery('''
      SELECT * FROM expenses WHERE date LIKE ? ORDER BY id DESC
    ''', ['$today%']);

    expensesList.value = expensesResult.map((map) => ExpenseModel.fromMap(map)).toList();

    double expensesTotal = 0.0;
    for (var exp in expensesList) {
      expensesTotal += exp.amount;
    }

    // ج. تحديث العدادات وتطبيق معادلة "الربح الصافي"
    dailySales.value = sales;
    dailyCosts.value = costs;
    dailyExpenses.value = expensesTotal;

    // 🪄 الربح الصافي = (المبيعات) - (رأس المال) - (المصروفات)
    netProfit.value = sales - costs - expensesTotal;
  }

  // 💸 2. دالة إضافة مصروف جديد (يُسحب من الدرج)
  Future<void> addExpense(String title, String amountText) async {
    double amount = double.tryParse(amountText) ?? 0.0;

    if (title.isEmpty || amount <= 0) {
      Get.snackbar('بيانات ناقصة', 'الرجاء إدخال اسم المصروف والمبلغ بشكل صحيح.', backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    // تجهيز وقت الصرف
    DateTime now = DateTime.now();
    int h = now.hour;
    String amPm = h >= 12 ? 'م' : 'ص';
    h = h % 12; if (h == 0) h = 12;
    String m = now.minute.toString().padLeft(2, '0');
    String nowTime = '${now.toString().substring(0, 10)}  $h:$m $amPm';

    // حفظ المصروف في الخزنة
    final newExpense = ExpenseModel(title: title, amount: amount, date: nowTime);
    final db = await DatabaseHelper.instance.database;
    await db.insert('expenses', newExpense.toMap());

    // تحديث الشاشة
    fetchDailyFinance();
    Get.back(); // إغلاق النافذة
    Get.snackbar('تم الصرف', 'تم تقييد المصروف وخصمه من الأرباح.', backgroundColor: Colors.green, colorText: Colors.white);
  }
}