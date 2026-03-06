import 'package:cashieri/controllers/finance_controller.dart';
import 'package:cashieri/controllers/sales_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../models/sale_model.dart'; // 🆕 استدعينا قالب الفاتورة
import '../database/database_helper.dart'; // 🆕 استدعينا الخزنة
import 'inventory_controller.dart';
import 'customer_controller.dart'; // 🆕 استدعينا مدير العملاء لنجلب أسماء الزبائن

class CashierController extends GetxController {
  var cartItems = <CartItemModel>[].obs;
  var totalAmount = 0.0.obs;

  var searchQuery = ''.obs;
  var selectedCategory = 'الكل'.obs;
  // 📊 متغيرات إحصائيات اليوم للكاشير
  // 📊 متغيرات إحصائيات اليوم للكاشير
  var dailySales = 0.0.obs; // إجمالي قيمة البضاعة المباعة
  var dailyCash = 0.0.obs; // 🆕 النقدية الفعلية المستلمة في الدرج (الكاش)
  var dailyDebts = 0.0.obs; // الديون المتبقية

  final InventoryController invCtrl = Get.find<InventoryController>();
  // نستدعي مدير العملاء لكي نتمكن من قراءة قائمة العملاء الرسميين لاحقاً
  final CustomerController custCtrl = Get.put(CustomerController());

  // --------------------------------------------------------
  // 🧠 1. المتغيرات الجديدة الخاصة بنافذة الدفع الذكية
  // --------------------------------------------------------
  final amountPaidController =
      TextEditingController(); // المربع الذي نكتب فيه كم دفع الزبون
  final casualNameController =
      TextEditingController(); // مربع اسم الزبون الطياري
  var selectedPaymentType = 'نقد'.obs; // نوع البيعة الافتراضي
  var selectedCustomerId =
      Rxn<int>(); // رقم العميل الرسمي (نستخدم Rxn لأنه قد يكون فارغاً null)
  // 🆕 أضف هذين السطرين:
  var typedPaidAmount = 0.0.obs; // مراقب حي للمبلغ الذي يكتبه التاجر بيده
  double get instantRemaining => totalAmount.value - typedPaidAmount.value;

  @override
  void onInit() {
    super.onInit();
    fetchDailySummary(); // 🆕 جلب الإحصائيات عند فتح الكاشير
  }

  List<String> get categories {
    Set<String> cats = {'الكل'};
    for (var p in invCtrl.products) {
      cats.add(p.category.trim());
    }
    return cats.toList();
  }

  List<ProductModel> get filteredProducts {
    return invCtrl.products.where((p) {
      final matchCategory =
          selectedCategory.value == 'الكل' ||
          p.category == selectedCategory.value;
      final matchSearch = p.name.toLowerCase().contains(
        searchQuery.value.toLowerCase(),
      );
      return matchCategory && matchSearch;
    }).toList();
  }

  void addToCart(ProductModel product) {
    int index = cartItems.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      if (cartItems[index].quantity < product.stock) {
        cartItems[index].quantity++;
        cartItems.refresh();
      } else {
        Get.snackbar(
          'عذراً',
          'الكمية لا تكفي!',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } else {
      if (product.stock > 0) {
        cartItems.add(CartItemModel(product: product));
      } else {
        Get.snackbar(
          'نفدت الكمية',
          'هذا المنتج غير متوفر!',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
    calculateTotal();
  }

  void removeFromCart(ProductModel product) {
    int index = cartItems.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      if (cartItems[index].quantity > 1) {
        cartItems[index].quantity--;
        cartItems.refresh();
      } else {
        cartItems.removeAt(index);
      }
      calculateTotal();
    }
  }

  void clearCart() {
    cartItems.clear();
    calculateTotal();
  }

  void calculateTotal() {
    double total = 0.0;
    for (var item in cartItems) {
      total += item.totalPrice;
    }
    totalAmount.value = total;
  }

  // --------------------------------------------------------
  // 💸 2. دالة الدفع والمحاسبة الذكية (القلب النابض للتطبيق)
  // --------------------------------------------------------
  Future<void> processCheckout() async {
    if (cartItems.isEmpty) return;

    // أ. حساب المبالغ
    double total = totalAmount.value;
    // نقرأ المبلغ المدفوع، وإذا كان المربع فارغاً نعتبره 0
    // 🆕 حساب التكلفة (رأس المال) من المخزن مباشرة!
    double cost = 0.0;
    for (var item in cartItems) {
      cost += item.product.buyPrice * item.quantity; // سعر الشراء × الكمية
    }
    double paid = double.tryParse(amountPaidController.text) ?? 0.0;
    double remaining = total - paid; // حساب الدين

    // ب. 🛡️ جدار الحماية (Business Logic) لمنع أخطاء التاجر
    if (paid < total && selectedPaymentType.value == 'نقد') {
      Get.snackbar(
        'خطأ محاسبي',
        'المبلغ ناقص! اختر " دين طياري" أو "دين رسمي".',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (selectedPaymentType.value == 'هامش_دين' &&
        casualNameController.text.isEmpty) {
      Get.snackbar(
        'نقص بيانات',
        'الرجاء كتابة اسم أو وصف للزبون الطياري!',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    if (selectedPaymentType.value == 'دين_رسمي' &&
        selectedCustomerId.value == null) {
      Get.snackbar(
        'نقص بيانات',
        'الرجاء اختيار العميل الرسمي من القائمة!',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // ج. 📝 صناعة "ملخص الطلب" النصي (مثال: شاحن سامسونج x2، كفر آيفون x1)
    String summary = cartItems
        .map((item) => '${item.product.name} x${item.quantity}')
        .join('، ');

    // د. ⏰ التقاط التاريخ والوقت الحالي من الهاتف
    // د. ⏰ التقاط التاريخ والوقت بنظام 12 ساعة (ص / م)
    DateTime now = DateTime.now();
    int h = now.hour;
    String amPm = h >= 12 ? 'م' : 'ص'; // م = مساءً، ص = صباحاً
    h = h % 12;
    if (h == 0) h = 12; // تحويل الصفر إلى 12 في منتصف الليل
    String m = now.minute.toString().padLeft(
      2,
      '0',
    ); // إضافة صفر إذا كانت الدقيقة أقل من 10
    String currentDate = '${now.toString().substring(0, 10)}  $h:$m $amPm';

    // هـ. 📦 تجهيز الفاتورة (الكرتونة) بالبيانات الكاملة
    final newSale = SaleModel(
      totalCost: cost,
      productsSummary: summary,
      totalAmount: total,
      amountPaid: paid,
      remainingAmount: remaining,
      paymentType: selectedPaymentType.value,
      // إذا كان طياري نأخذ الاسم من المربع، وإلا نتركه فارغاً
      customerName: selectedPaymentType.value == 'هامش_دين'
          ? casualNameController.text
          : null,
      // إذا كان رسمي نأخذ رقم العميل من القائمة، وإلا نتركه فارغاً
      customerId: selectedPaymentType.value == 'دين_رسمي'
          ? selectedCustomerId.value
          : null,
      date: currentDate,
    );

    // و. 🗄️ فتح الخزنة ورمي الفاتورة في جدول المبيعات
    final db = await DatabaseHelper.instance.database;
    await db.insert('sales', newSale.toMap());

    // ز. 🛒 الخصم من المخزن (كما برمجناها سابقاً)
    for (var item in cartItems) {
      int newStock = item.product.stock - item.quantity;
      final updatedProduct = ProductModel(
        id: item.product.id,
        name: item.product.name,
        category: item.product.category,
        buyPrice: item.product.buyPrice,
        sellPrice: item.product.sellPrice,
        stock: newStock,
        imagePath: item.product.imagePath,
      );
      invCtrl.updateProduct(updatedProduct); // نأمر أمين المخزن بالتحديث
    }

    // ح. 🧹 تنظيف الطاولة لاستقبال زبون جديد
    clearCart();
    amountPaidController.clear();
    casualNameController.clear();
    selectedPaymentType.value = 'نقد';
    selectedCustomerId.value = null;

    // ط. إغلاق النوافذ وإعلان النجاح
    fetchDailySummary(); // 🆕 تحديث العدادات اللحظية بعد كل بيعة!
    // 🪄 السطر السحري: إخبار موظف المبيعات بتحديث دفتره فوراً لأن هناك بيعة جديدة!
    if (Get.isRegistered<SalesController>()) {
      Get.find<SalesController>().fetchSales();
    }

    if (Get.isRegistered<FinanceController>()) {
      Get.find<FinanceController>().fetchDailyFinance();
    }
    Get.back();
    Get.back();
    Get.snackbar(
      'تم الدفع 💸',
      'تم تسجيل الفاتورة وحفظها في الدفاتر بنجاح!',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

  // 📥 دالة حساب مبيعات وديون (اليوم فقط)
  // 📥 دالة حساب مبيعات وديون وكاش (اليوم فقط)
  Future<void> fetchDailySummary() async {
    final db = await DatabaseHelper.instance.database;
    String today = DateTime.now().toString().substring(0, 10);

    // نطلب من الخزنة 3 أرقام: الإجمالي، المدفوع، والمتبقي
    final result = await db.rawQuery(
      '''
      SELECT 
        SUM(totalAmount) as total, 
        SUM(amountPaid) as cash, 
        SUM(remainingAmount) as debt 
      FROM sales 
      WHERE date LIKE ?
    ''',
      ['$today%'],
    );

    if (result.isNotEmpty) {
      // استخدمنا tryParse للجميع، وصححنا المبيعات لتأخذ 'total' بدلاً من 'debt'
      dailySales.value =
          double.tryParse(result.first['total']?.toString() ?? '0') ?? 0.0;
      dailyCash.value =
          double.tryParse(result.first['cash']?.toString() ?? '0') ?? 0.0;
      dailyDebts.value =
          double.tryParse(result.first['debt']?.toString() ?? '0') ?? 0.0;
    }
  }
}
