import 'package:cashieri/widget/textformfilde.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/customer_controller.dart';
import '../models/customer_model.dart';

class CustomerProfileScreen extends StatelessWidget {
  final CustomerModel customer;
  final CustomerController controller = Get.find<CustomerController>();

  CustomerProfileScreen({Key? key, required this.customer}) : super(key: key) {
    controller.fetchCustomerSales(customer.id!);
  }

  // --------------------------------------------------------
  // 💸 نافذة تسديد الدفعة الشاملة المنبثقة
  // --------------------------------------------------------
  void _showPayBulkDebtDialog(BuildContext context) {
    controller.bulkPaymentController.clear();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'تسديد دفعة للعميل 💰',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.blueAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'إجمالي الدين: ${controller.totalCustomerDebt.value} ريال',
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
            CustomTextField(
              controller: controller.bulkPaymentController,
              labelText: 'المبلغ المستلم الآن',
              prefixIcon: Icons.payments,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            const Text(
              '💡 سيقوم النظام بخصم هذا المبلغ من أقدم الفواتير تلقائياً.',
              style: TextStyle(color: Colors.grey, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('إلغاء', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => controller.payBulkDebt(customer.id!),
            child: const Text(
              'تأكيد الدفع',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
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
          title: Text(
            'كشف حساب: ${customer.name}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          centerTitle: true,
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Column(
          children: [
            // --------------------------------------------------------
            // 💳 1. بطاقة إجمالي الديون وزر التسديد
            // --------------------------------------------------------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade200,
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'إجمالي الديون المتراكمة',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(() {
                    bool hasDebt = controller.totalCustomerDebt.value > 0;
                    return Text(
                      '${controller.totalCustomerDebt.value} ريال',
                      style: TextStyle(
                        color: hasDebt ? Colors.red : Colors.green,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }),
                  const SizedBox(height: 5),
                  Text(
                    customer.phone.toString(),
                    style: const TextStyle(
                      color: Colors.blueAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  // 🆕 زر التسديد الشامل يظهر فقط إذا كان هناك دين!
                  Obx(() {
                    if (controller.totalCustomerDebt.value > 0) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 15),
                        child: SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            icon: const Icon(Icons.payment),
                            label: const Text(
                              'تسديد دفعة من الحساب',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            onPressed: () => _showPayBulkDebtDialog(context),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink(); // إذا لم يكن هناك دين، لا نعرض الزر
                  }),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // --------------------------------------------------------
            // 🧾 2. قائمة فواتير العميل (السجل التاريخي)
            // --------------------------------------------------------
            Expanded(
              child: Obx(() {
                if (controller.customerSales.isEmpty) {
                  return const Center(
                    child: Text(
                      'لا توجد أي فواتير سابقة لهذا العميل. 🤷‍♂️',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: controller.customerSales.length,
                  itemBuilder: (context, index) {
                    final sale = controller.customerSales[index];
                    final bool hasDebt = sale.remainingAmount > 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: hasDebt
                              ? Colors.red.shade200
                              : Colors.green.shade200,
                          width: 2,
                        ),
                      ),
                      child: // 🪄 شكل الفاتورة المحدث داخل كشف حساب العميل
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: hasDebt
                              ? Colors.red.shade50
                              : Colors.green.shade50,
                          child: Icon(
                            hasDebt ? Icons.money_off : Icons.check_circle,
                            color: hasDebt ? Colors.red : Colors.green,
                          ),
                        ),
                        title: Text(
                          'فاتورة #${sale.id}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),

                        // 🆕 وضعنا الملخص والتواريخ في شكل عمودي أنيق
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sale.productsSummary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.black87),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'تاريخ الشراء: ${sale.date}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),

                              // ⏰ السطر السحري: إظهار تاريخ آخر سداد إذا اختلف عن تاريخ الشراء
                              if (sale.lastPaymentDate != null &&
                                  sale.lastPaymentDate != sale.date)
                                Text(
                                  'آخر سداد: ${sale.lastPaymentDate}',
                                  style: const TextStyle(
                                    color: Colors.blueAccent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                        ),

                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${sale.totalAmount} ريال',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (hasDebt)
                              Text(
                                'باقي: ${sale.remainingAmount}',
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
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
      ),
    );
  }
}
