import 'package:oncash_customer/utils/app_log.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:oncash_customer/screens/home_screens/controllers/home_controller.dart';
import 'package:oncash_customer/utils/colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Animation setup
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
      ),
    );

    // Start animation
    _animationController.forward();

    // Initialize app (controllers, APIs, auth check, etc.)
    _initializeApp();

    // Navigate after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Get.offAllNamed('/nav_bar');
      }
    });
  }

  Future<void> _initializeApp() async {
    // Put your initialization logic here
    try {
      HomeController.to.onInit();
      HomeController.to.getAllCategories();
      HomeController.to.getAllBrands();
    } catch (e) {
      appLog("Splash init error: $e");
      // Optionally show error and go to login or retry
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor.withAlpha(
        100,
      ), // or your brand color
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Your logo here
                Image.asset('asset/icon/app_logo.png', width: 160, height: 160),

                const SizedBox(height: 32),
                // Optional loading indicator
                SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.whiteColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
