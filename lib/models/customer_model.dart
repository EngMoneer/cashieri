class CustomerModel {
  final int? id;
  final String name;
  final String? phone; // قد لا يمتلك العميل رقم هاتف، فجعلناه اختيارياً
  // final double totalDebt;

  CustomerModel({
    this.id,
    required this.name,
    this.phone,
    // this.totalDebt = 0.0, // افتراضياً، الدين صفر عند إضافة عميل جديد
  });



// تغليف البيانات للخزنة
Map<String, dynamic> toMap() {
  return {
    'id': id,
    'name': name,
    'phone': phone,
    // 'total_debt': totalDebt,
  };
}

// فك التغليف من الخزنة
factory CustomerModel.fromMap(Map<String, dynamic> map) {
return CustomerModel(
id: map['id'],
name: map['name'],
phone: map['phone'],
// totalDebt: map['total_debt'],
);
}
}

