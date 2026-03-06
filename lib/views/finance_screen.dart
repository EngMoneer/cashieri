import 'package:cashieri/widget/textformfilde.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/finance_controller.dart';

class FinanceScreen extends StatelessWidget {
  final FinanceController controller = Get.put(FinanceController());

  // مربعات إدخال المصروف الجديد
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  FinanceScreen({Key? key}) : super(key: key);

  // 💸 نافذة إضافة مصروف جديد
  void _showAddExpenseDialog(BuildContext context) {
    titleController.clear();
    amountController.clear();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تسجيل مصروف جديد 📝', textAlign: TextAlign.center, style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: titleController,
              labelText: 'بند الصرف (مثال: غداء، إنترنت...)',
              prefixIcon: Icons.description,
            ),
            const SizedBox(height: 10),
            CustomTextField(
              controller: amountController,
              labelText: 'المبلغ',
              prefixIcon: Icons.money_off,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => controller.addExpense(titleController.text, amountController.text),
            child: const Text('خصم من الصندوق', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text('المالية والأرباح 📊', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.blueGrey.shade800,
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        // ➕ الزر العائم لإضافة مصروف
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddExpenseDialog(context),
          backgroundColor: Colors.redAccent,
          icon: const Icon(Icons.remove_circle_outline, color: Colors.white),
          label: const Text('صرف نقدية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),

        body: Column(
          children: [
            // --------------------------------------------------------
            // 💰 1. لوحة القيادة (العدادات المالية لليوم)
            // --------------------------------------------------------
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade800,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                boxShadow: [BoxShadow(color: Colors.grey.shade400, blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Obx(() {
                bool isWinning = controller.netProfit.value >= 0;

                return Column(
                  children: [
                    // 👑 الرقم الأهم: الربح الصافي
                    const Text('الربح الصافي (اليوم)', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 5),
                    Text(
                      '${controller.netProfit.value} ريال',
                      style: TextStyle(
                          color: isWinning ? Colors.greenAccent : Colors.redAccent,
                          fontSize: 36,
                          fontWeight: FontWeight.bold
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 📊 التفاصيل: مبيعات، تكلفة، مصروفات
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatColumn('المبيعات', controller.dailySales.value, Colors.blueAccent),
                        _buildStatColumn('التكلفة (رأس المال)', controller.dailyCosts.value, Colors.orangeAccent),
                        _buildStatColumn('المصروفات', controller.dailyExpenses.value, Colors.redAccent),
                      ],
                    ),
                  ],
                );
              }),
            ),
            const SizedBox(height: 15),

            // --------------------------------------------------------
            // 🧾 2. قائمة المصروفات اليومية
            // --------------------------------------------------------
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text('حركة المصروفات اليوم 💸', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: Obx(() {
                if (controller.expensesList.isEmpty) {
                  return const Center(child: Text('لم يتم تسجيل أي مصروفات اليوم. 👏', style: TextStyle(color: Colors.grey, fontSize: 16)));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  itemCount: controller.expensesList.length,
                  itemBuilder: (context, index) {
                    final exp = controller.expensesList[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.red.shade100)),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: Colors.red.shade50, child: const Icon(Icons.money_off, color: Colors.redAccent)),
                        title: Text(exp.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        subtitle: Text(exp.date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        trailing: Text('- ${exp.amount} ريال', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // 🧱 أداة مساعدة لرسم الأعمدة الثلاثة (مبيعات، تكلفة، مصروفات)
  Widget _buildStatColumn(String title, double amount, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 5),
        Text('$amount', style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}