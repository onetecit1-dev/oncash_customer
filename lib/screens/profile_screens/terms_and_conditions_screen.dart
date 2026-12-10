import 'package:flutter/material.dart';
import 'package:oncash_customer/components/common_appbar.dart';
import 'package:oncash_customer/model/terms_and_conditions.dart';
import 'package:oncash_customer/utils/colors.dart';

// ── If you want to keep model classes, keep them ──
// (you already have TermsAndConditionsResponseModel)

// For demo — you can remove this static data once real API works
final Map<String, dynamic> sampleResponse = {
  "status": "success",
  "data": {
    "privacy_policy": "...",
    "terms_and_conditions": {
      "website": "https://oncash.in",
      "effective_date": "January 09, 2026",
      "registered_address": "Coimbatore, Tamil Nadu, India",
      "email": "support@oncash.in",
      "services":
          "The Website facilitates the listing of used electronic devices for buyback...",
      "user_obligations": [
        "Provide accurate information about yourself and devices.",
        "Upload truthful photos and descriptions.",
        "Be available for scheduled collections.",
        "Comply with all applicable laws.",
      ],
      "prohibited_activities": [
        "List stolen, counterfeit, or misrepresented devices.",
        "Engage in fraud or scams.",
        "Harass vendors, users, or staff.",
        "Introduce viruses or tamper with the Website.",
        "Violate intellectual property rights.",
      ],
      "payments_and_transactions":
          "Payment for devices is made directly by the vendor...",
      "intellectual_property": "All content, logos, designs, and software...",
      "account_suspension_termination": "We may suspend or terminate access...",
      "limitation_of_liability": "To the maximum extent permitted by law...",
      "dispute_resolution_governing_law": "Governed by the laws of India...",
      "contact_us": "support@oncash.in",
    },
  },
};

class TermsAndConditions extends StatelessWidget {
  const TermsAndConditions({super.key});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    // For real app — replace with your API call result
    // Here we simulate already having parsed model
    final model = TermsAndConditionsResponseModel.fromJson(sampleResponse);

    final terms = model.data?.termsAndConditions;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppBar(
        title: "Terms & Conditions",
        leadingIcon: const Icon(Icons.chevron_left),
        centerTitle: true,
      ),
      body: terms == null
          ? const Center(
              child: Text(
                "No terms available",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: mq.size.width * 0.06,
                vertical: mq.size.height * 0.025,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text(
                    "Terms and Conditions",
                    style: TextStyle(
                      fontSize: mq.textScaler.scale(26),
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(height: mq.size.height * 0.012),

                  // Effective Date
                  if (terms.effectiveDate?.isNotEmpty ?? false)
                    Text(
                      "Effective Date: ${terms.effectiveDate}",
                      style: TextStyle(
                        fontSize: mq.textScaler.scale(14),
                        color: Colors.grey[700],
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                  SizedBox(height: mq.size.height * 0.03),

                  // Info row
                  _buildInfoRow("Website", terms.website, mq),
                  _buildInfoRow(
                    "Registered Address",
                    terms.registeredAddress,
                    mq,
                  ),
                  _buildInfoRow("Support Email", terms.email, mq),

                  SizedBox(height: mq.size.height * 0.02),

                  // ── All main sections ───────────────────────────────
                  _buildSection("Services", terms.services, mq),
                  _buildListSection(
                    "User Obligations",
                    terms.userObligations,
                    mq,
                  ),
                  _buildListSection(
                    "Prohibited Activities",
                    terms.prohibitedActivities,
                    mq,
                  ),
                  _buildSection(
                    "Payments and Transactions",
                    terms.paymentsAndTransactions,
                    mq,
                  ),
                  _buildSection(
                    "Intellectual Property",
                    terms.intellectualProperty,
                    mq,
                  ),
                  _buildSection(
                    "Account Suspension & Termination",
                    terms.accountSuspensionTermination,
                    mq,
                  ),
                  _buildSection(
                    "Limitation of Liability",
                    terms.limitationOfLiability,
                    mq,
                  ),
                  _buildSection(
                    "Dispute Resolution & Governing Law",
                    terms.disputeResolutionGoverningLaw,
                    mq,
                  ),
                  _buildSection("Contact Us", terms.contactUs, mq),

                  SizedBox(height: mq.size.height * 0.05),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String? value, MediaQueryData mq) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: mq.size.height * 0.018),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: mq.textScaler.scale(16),
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(height: mq.size.height * 0.004),
          SelectableText(
            value,
            style: TextStyle(
              fontSize: mq.textScaler.scale(15),
              height: 1.4,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String? content, MediaQueryData mq) {
    if (content == null || content.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(bottom: mq.size.height * 0.03),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: mq.textScaler.scale(19),
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(height: mq.size.height * 0.008),
          SelectableText(
            content,
            style: TextStyle(
              fontSize: mq.textScaler.scale(15.5),
              height: 1.48,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListSection(
    String title,
    List<String>? items,
    MediaQueryData mq,
  ) {
    if (items == null || items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: mq.size.height * 0.03),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: mq.textScaler.scale(19),
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(height: mq.size.height * 0.01),
          ...items.map((item) {
            return Padding(
              padding: EdgeInsets.only(bottom: mq.size.height * 0.008),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "•  ",
                    style: TextStyle(
                      fontSize: mq.textScaler.scale(16),
                      color: Colors.black54,
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      item,
                      style: TextStyle(
                        fontSize: mq.textScaler.scale(15.5),
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
