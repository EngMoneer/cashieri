import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'main_screen.dart'; // الشاشة التي سننتقل إليها

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // 🪄 إعداد حركة الظهور المتدرج (Fade In) للشعار
    _animationController = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    _animationController.forward();

    // ⏱️ مؤقت زمني: بعد 3 ثوانٍ ننتقل للشاشة الرئيسية ونغلق شاشة الترحيب
    Future.delayed(const Duration(seconds: 3), () {
      Get.offAll(() => MainScreen(), transition: Transition.fadeIn, duration: const Duration(milliseconds: 800));
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // يمكنك تغيير اللون ليتناسب مع شعارك
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🖼️ عرض الشعار الخاص بك (تأكد أن مسار الصورة صحيح)
              Image.asset(
                'assets/images/logo.png',
                width: 180,
                height: 180,
              ),
              const SizedBox(height: 20),
              // 🏷️ اسم التطبيق
              const Text(
                'Online Phone',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'لإدارة الهواتف الذكية والإلكترونيات',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),
              // ⏳ دائرة التحميل الأنيقة
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.indigo),
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}