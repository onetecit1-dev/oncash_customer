import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:oncash_customer/components/common_appbar.dart';
import 'package:oncash_customer/screens/profile_screens/controller/profile_controller.dart';
import 'package:oncash_customer/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerSupport extends StatelessWidget {
  const CustomerSupport({super.key});

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Customer Support Query - OnCash App',
        'body': 'Hello Support Team,\n\nDescribe your issue here...\n\n',
      },
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      Get.snackbar(
        'Error',
        'Could not open email app. Please email us at $email manually.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _launchPhone(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);

    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      Get.snackbar(
        'Error',
        'Could not open dialer. Please call $phone manually.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ProfileController.to;

    return Scaffold(
      appBar: CommonAppBar(
        title: "Customer Support",
        leadingIcon: const Icon(
          Icons.chevron_left,
          color: AppColors.blackColor,
        ),
        centerTitle: true,
      ),
      body: Obx(
        () => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text(
                "We're here to help!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Reach out to us anytime",
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 40),

              // Email Card
              _SupportCard(
                icon: Icons.email_outlined,
                title: "Email Us",
                subtitle: controller.supportEmail.value.isNotEmpty
                    ? controller.supportEmail.value
                    : "support@oncash.in",
                onTap: () {
                  final email = controller.supportEmail.value.isNotEmpty
                      ? controller.supportEmail.value
                      : "support@oncash.in";
                  _launchEmail(email);
                },
              ),
              const SizedBox(height: 20),

              // Phone Card
              _SupportCard(
                icon: Icons.phone_outlined,
                title: "Call Us",
                // No placeholder number: show a message until the real one loads.
                subtitle: controller.supportPhoneNumber.value.isNotEmpty
                    ? controller.supportPhoneNumber.value
                    : "Number not available right now",
                onTap: () {
                  final phone = controller.supportPhoneNumber.value;
                  if (phone.isEmpty) {
                    Get.snackbar(
                      "Not Available",
                      "Please email us and we'll call you back.",
                    );
                    return;
                  }
                  _launchPhone(phone);
                },
              ),

              const Spacer(),

              // Footer note
              Center(
                child: Text(
                  "We usually reply within 24 hours",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _SupportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 32, color: AppColors.primaryColor),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 20,
                  color: Colors.grey,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
