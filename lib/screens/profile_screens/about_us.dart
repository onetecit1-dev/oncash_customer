import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:oncash_customer/components/common_appbar.dart';
import 'package:oncash_customer/components/common_loader.dart';
import 'package:oncash_customer/screens/profile_screens/controller/profile_controller.dart'; // adjust path
import 'package:oncash_customer/utils/colors.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutUs extends StatelessWidget {
  const AboutUs({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ProfileController.to;
    final mq = MediaQuery.of(context);

    // Call once when screen opens (you can also call in initState if Stateful)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.aboutUsText.value.isEmpty) {
        controller.getAbout();
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppBar(
        title: "About Us",
        leadingIcon: const Icon(Icons.chevron_left),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CommonLoader());
        }

        if (controller.aboutUsText.value.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  "No content available",
                  style: TextStyle(
                    fontSize: mq.textScaler.scale(18),
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: mq.size.width * 0.06, // ~6% of screen width
            vertical: mq.size.height * 0.02,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "About OnCash",
                style: TextStyle(
                  fontSize: mq.textScaler.scale(24),
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor,
                ),
              ),
              SizedBox(height: mq.size.height * 0.025),
              ...controller.aboutUsText.value.split('\n\n').map((paragraph) {
                return Padding(
                  padding: EdgeInsets.only(bottom: mq.size.height * 0.022),
                  child: Text(
                    paragraph.trim(),
                    style: TextStyle(
                      fontSize: mq.textScaler.scale(16),
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                );
              }).toList(),
              SizedBox(height: mq.size.height * 0.04),
            ],
          ),
        );
      }),
    );
  }
}

