class SaleModel {
  final int? id;
  final String productsSummary;
  final double totalAmount; // بكم بعنا للزبون
  final double totalCost;   // 🆕 بكم اشترينا نحن البضاعة (رأس المال)
  final double amountPaid;
  final double remainingAmount;
  final String paymentType;
  final String? customerName;
  final int? customerId;
  final String date;
  final String? lastPaymentDate;

  SaleModel({
    this.id,
    required this.productsSummary,
    required this.totalAmount,
    required this.totalCost, // 🆕
    required this.amountPaid,
    required this.remainingAmount,
    required this.paymentType,
    this.customerName,
    this.customerId,
    required this.date,
    this.lastPaymentDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productsSummary': productsSummary,
      'totalAmount': totalAmount,
      'totalCost': totalCost, // 🆕
      'amountPaid': amountPaid,
      'remainingAmount': remainingAmount,
      'paymentType': paymentType,
      'customerName': customerName,
      'customerId': customerId,
      'date': date,
      'lastPaymentDate': lastPaymentDate ?? date,
    };
  }

  factory SaleModel.fromMap(Map<String, dynamic> map) {
    return SaleModel(
      id: map['id'],
      productsSummary: map['productsSummary'],
      totalAmount: map['totalAmount'],
      totalCost: map['totalCost'] ?? 0.0, // 🆕
      amountPaid: map['amountPaid'],
      remainingAmount: map['remainingAmount'],
      paymentType: map['paymentType'],
      customerName: map['customerName'],
      customerId: map['customerId'],
      date: map['date'],
      lastPaymentDate: map['lastPaymentDate'],
    );
  }
}