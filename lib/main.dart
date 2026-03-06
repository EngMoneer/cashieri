import 'package:cashieri/views/cashier_screen.dart';
import 'package:cashieri/views/inventory_screen.dart';
import 'package:cashieri/views/main_screen.dart';
import 'package:cashieri/views/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() async {
  // هذا السطر مهم جداً قبل التعامل مع قواعد البيانات المحلية
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // استخدمنا GetMaterialApp بدلاً من MaterialApp لكي تعمل مكتبة GetX
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'المحاسب الذكي',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal), // لون مريح للتجار
        useMaterial3: true,
      ),
      // home: InventoryScreen(),
      home: SplashScreen()
    );

  }
} 