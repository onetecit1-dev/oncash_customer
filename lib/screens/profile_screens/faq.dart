import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:oncash_customer/components/common_appbar.dart';
import 'package:oncash_customer/utils/colors.dart';

import 'controller/profile_controller.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = ProfileController.to;

    return Scaffold(
      appBar: CommonAppBar(
        title: "FAQ",
        leadingIcon: Icon(Icons.chevron_left, color: AppColors.blackColor),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final faqs = controller.faqResponseModel.value.data ?? [];

        if (faqs.isEmpty) {
          return const Center(
            child: Text(
              "No FAQs available",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: faqs.length,
          physics: const BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            final faq = faqs[index];
            return Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 12.0,
              ),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    title: Text(
                      faq.title ?? "Untitled Question",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          faq.description ?? "",
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.blackColor.withValues(alpha: 0.7),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
