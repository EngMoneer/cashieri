class ExpenseModel {
  final int? id;
  final String title;   // بند الصرف (مثال: فاتورة كهرباء)
  final double amount;  // المبلغ
  final String date;    // تاريخ ووقت الصرف

  ExpenseModel({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      date: map['date'],
    );
  }
}