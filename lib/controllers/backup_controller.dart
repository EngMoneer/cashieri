import 'dart:io';
import 'dart:typed_data'; // للتعامل مع البيانات الخام
import 'package:cashieri/controllers/casher_controller.dart';
import 'package:cashieri/controllers/customer_controller.dart';
import 'package:cashieri/controllers/finance_controller.dart';
import 'package:cashieri/controllers/inventory_controller.dart';
import 'package:cashieri/controllers/sales_controller.dart';
import 'package:cashieri/views/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart'; // المنقذ الفعلي
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class BackupController extends GetxController {

  // 📤 1. دالة تصدير الخزنة (تفتح نافذة "حفظ باسم" وتتجاوز حماية الأندرويد)
  Future<void> exportDatabase() async {
    try {
      // ⚠️ تأكد أن هذا هو اسم خزنتك الفعلي
      final dbPath = join(await getDatabasesPath(), 'cashier.db');
      final file = File(dbPath);

      if (await file.exists()) {

        // 1. تحويل الخزنة إلى "بيانات خام" لكي يسمح الأندرويد بنسخها
        Uint8List dbBytes = await file.readAsBytes();

        String date = DateTime.now().toString().substring(0, 10);
        String backupName = 'OnlinePhone_Backup_$date';

        // Get.snackbar(
        //   'جاري التجهيز ⏳',
        //   'الرجاء اختيار المجلد من النافذة التي ستظهر الآن...',
        //   backgroundColor: Colors.blueGrey,
        //   colorText: Colors.white,
        // );

        // 2. 🪄 السحر المطلق: إجبار الأندرويد على فتح نافذة "حفظ باسم" الرسمية
        // استخدمنا saveAs لكي لا يحفظه بصمت، بل يسألك أين تريد حفظه!
        String? savePath = await FileSaver.instance.saveAs(
          name: backupName,
          bytes: dbBytes,
          fileExtension: 'db', // صيغة الملف
          mimeType: MimeType.other,
        );

        // إذا نجح الحفظ ولم يتراجع التاجر
        if (savePath != null && savePath.isNotEmpty) {
          Get.snackbar(
            'تم الحفظ بنجاح! 💾',
            'تم وضع النسخة الاحتياطية بأمان في المجلد الذي اخترته.',
            backgroundColor: Colors.green.shade700,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
        } else {
          // إذا فتح النافذة وضغط "إلغاء"
          Get.snackbar('تم الإلغاء', 'لم تقم بحفظ النسخة.', backgroundColor: Colors.orange, colorText: Colors.white);
        }

      } else {
        Get.snackbar('تنبيه', 'لا توجد بيانات لنسخها! قم بإضافة منتج أو فاتورة أولاً.', backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('عطل فني', 'حدث خطأ أثناء النسخ: $e', backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // 📥 2. دالة استيراد الخزنة (استعادة البيانات) المحصنة 🛡️
  Future<void> importDatabase() async {
    try {
      // فتح مدير الملفات ليختار التاجر ملف النسخة الاحتياطية
      FilePickerResult? result = await FilePicker.platform.pickFiles();

      if (result != null && result.files.single.path != null) {
        File backupFile = File(result.files.single.path!);

        // 🔍 الخدعة هنا: استخراج "اسم الملف وصيغته" فقط وفصله عن مسار التطبيق
        String fileName = backupFile.path.split('/').last.toLowerCase();

        // 🛡️ جدار الحماية الصارم: يجب أن يكون الملف بصيغة .db حصراً
        if (!fileName.endsWith('.db')) {
          Get.snackbar(
            'ملف خاطئ ❌',
            'لقد قمت باختيار ملف غير مدعوم (مثل صورة أو فيديو).\nالرجاء اختيار ملف النسخة الاحتياطية الذي ينتهي بـ .db',
            backgroundColor: Colors.red.shade600,
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
          return;
        }

        // مسار الخزنة الأصلية في الهاتف
        final dbPath = join(await getDatabasesPath(), 'cashier.db');

        // استبدال الخزنة الحالية بالخزنة التي اخترناها
        // 🪄 استبدال الخزنة الحالية بالخزنة التي اخترناها
        await backupFile.copy(dbPath);

        // 🔄 السحر هنا: إيقاظ جميع الموظفين ليقرأوا من الخزنة الجديدة فوراً!
        if (Get.isRegistered<InventoryController>()) Get.find<InventoryController>().fetchProducts();
        if (Get.isRegistered<SalesController>()) Get.find<SalesController>().fetchSales();
        if (Get.isRegistered<CustomerController>()) Get.find<CustomerController>().fetchCustomers();
        if (Get.isRegistered<FinanceController>()) Get.find<FinanceController>().fetchDailyFinance();
        if (Get.isRegistered<CashierController>()) {
          Get.find<CashierController>().clearCart(); // تنظيف الطاولة
          Get.find<CashierController>().fetchDailySummary();
        }

        // 🚪 إغلاق أي نوافذ مفتوحة والعودة فوراً للشاشة الرئيسية
        Get.offAll(() => MainScreen());

        // تنبيه التاجر بنجاح العملية والتحديث الفوري
        Get.snackbar(
          'تمت الاستعادة بنجاح! 🎉',
          'تم استرجاع جميع بياناتك وتحديث الشاشات فوراً.',
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      Get.snackbar('عطل فني', 'حدث خطأ أثناء الاستعادة: $e', backgroundColor: Colors.red, colorText: Colors.white);
    }
  }
}