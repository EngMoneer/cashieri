class TransactionModel {
  final int? id; // رقم الفاتورة أو العملية (قاعدة البيانات ستولده تلقائياً)
  final String type; // نوع العملية: كاش 'cash'، أو سحب دين 'debt_purchase'، أو تسديد دين 'debt_payment'
  final double amount; // المبلغ المالي
  final String date; // تاريخ ووقت العملية
  final int? customerId; // رقم العميل (ركز هنا: جعلناه اختيارياً!)

  TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.date,
    this.customerId, // لم نضع required لأن مبيعات الكاش لا تحتاج لاسم عميل
  });

  // 1. المترجم الأول: من التطبيق إلى الخزنة
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'date': date,
      'customer_id': customerId, // لاحظ أن الاسم هنا يطابق اسم العمود في جدول الخزنة
    };
  }

  // 2. المترجم الثاني: من الخزنة إلى التطبيق لعرض الفواتير
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      type: map['type'],
      amount: map['amount'],
      date: map['date'],
      customerId: map['customer_id'],
    );
  }
}