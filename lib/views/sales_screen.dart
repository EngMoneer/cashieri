import 'package:cashieri/controllers/casher_controller.dart';
import 'package:cashieri/services/pdf_service.dart';
import 'package:cashieri/widget/textformfilde.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/sales_controller.dart';
import '../models/sale_model.dart';

class SalesScreen extends StatelessWidget {
  final SalesController controller = Get.put(SalesController());
  final cashCtrl = Get.find<CashierController>();

  SalesScreen({Key? key}) : super(key: key);

  // --------------------------------------------------------
  // 💸 نافذة تسديد الدفعة المنبثقة
  // --------------------------------------------------------
  void _showPayDebtDialog(BuildContext context, SaleModel sale) {
    controller.paymentController.clear();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تسديد دفعة من الدين 💰', textAlign: TextAlign.center, style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('المتبقي على الزبون: ${sale.remainingAmount} ريال', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            CustomTextField(
              controller: controller.paymentController,
              labelText: 'المبلغ المستلم الآن',
              prefixIcon: Icons.payments,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء', style: TextStyle(color: Colors.red))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            onPressed: () => controller.payDebt(sale),
            child: const Text('تأكيد الدفع', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // controller.fetchSales();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text('دفتر المبيعات 📊', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Column(
          children: [
            // 🪄 1. وضعنا قائمة الفواتير داخل Expanded لكي تأخذ المساحة المتاحة فقط
            Expanded(
              child: Obx(() {
                if (controller.sales.isEmpty) {
                  return const Center(child: Text('لا توجد مبيعات حتى الآن.', style: TextStyle(color: Colors.grey, fontSize: 18)));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: controller.sales.length,
                  itemBuilder: (context, index) {
                    final sale = controller.sales[index];
                    final bool hasDebt = sale.remainingAmount > 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(color: hasDebt ? Colors.red.shade300 : Colors.green.shade300, width: 2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 🖨️ رأس الفاتورة مع زر الطباعة
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text('فاتورة #${sale.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(width: 10),
                                    // 🪄 زر الطباعة والمشاركة الجديد!
                                    InkWell(
                                      onTap: () => PdfInvoiceService.generateAndPrintInvoice(sale),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle),
                                        child: const Icon(Icons.print, color: Colors.blueAccent, size: 20),
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: hasDebt ? Colors.red.shade50 : Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
                                  child: Text(
                                    sale.paymentType.replaceAll('_', ' '),
                                    style: TextStyle(color: hasDebt ? Colors.red : Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            // ⏰ عرض تواريخ الفاتورة بذكاء
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('تاريخ الشراء: ${sale.date}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                // 🆕 إذا كان هناك تاريخ سداد وهو مختلف عن تاريخ الشراء، اعرضه!
                                if (sale.lastPaymentDate != null && sale.lastPaymentDate != sale.date)
                                  Text('آخر دفعة سداد: ${sale.lastPaymentDate}', style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const Divider(),

                            Text(sale.productsSummary, style: const TextStyle(fontSize: 14, height: 1.5)),
                            const Divider(),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('الإجمالي:', style: TextStyle(fontWeight: FontWeight.bold)),
                                Text('${sale.totalAmount} ريال', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('المدفوع:', style: TextStyle(color: Colors.green)),
                                Text('${sale.amountPaid} ريال', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                              ],
                            ),

                            if (hasDebt) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('المتبقي على (${sale.customerName ?? "عميل رسمي # ${sale.customerId}"}):', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                                        Text('${sale.remainingAmount} ريال', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14)),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade400, foregroundColor: Colors.white),
                                        icon: const Icon(Icons.payment),
                                        label: const Text('تسديد دفعة', style: TextStyle(fontWeight: FontWeight.bold)),
                                        onPressed: () => _showPayDebtDialog(context, sale),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),

            // 📊 2. شريط الإحصائيات في الأسفل (بدون أي أخطاء)
            // --------------------------------------------------------
            // 📊 شريط إحصائيات اليوم (الثلاثي الاحترافي)
            // --------------------------------------------------------
            Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5, offset: const Offset(0, -2))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // 1. مربع المبيعات (قيمة البضاعة)
                  Column(
                    children: [
                      const Text('المبيعات', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                      Text('${cashCtrl.dailySales.value}', style: const TextStyle(color: Colors.teal, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(width: 1, height: 30, color: Colors.grey.shade300),

                  // 2. 🆕 مربع الكاش (الدرج) - لونه أخضر
                  Column(
                    children: [
                      const Text('الكاش المستلم', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                      Text('${cashCtrl.dailyCash.value}', style: const TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(width: 1, height: 30, color: Colors.grey.shade300),

                  // 3. مربع الديون
                  Column(
                    children: [
                      const Text('الديون', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                      Text('${cashCtrl.dailyDebts.value}', style: const TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            )),
            // --------------------------------------------------------),
          ],
        ),
      ),
    );
  }
}