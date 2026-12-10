import 'package:oncash_customer/utils/app_log.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:oncash_customer/api_service/api_service.dart';
import 'package:oncash_customer/api_service/api_url.dart';
import 'package:oncash_customer/components/common_appbar.dart';
import 'package:oncash_customer/components/common_button.dart';
import 'package:oncash_customer/utils/colors.dart';

import 'controller/profile_controller.dart';

class BecomePartner extends StatefulWidget {
  const BecomePartner({super.key});

  @override
  State<BecomePartner> createState() => _BecomePartnerState();
}

class _BecomePartnerState extends State<BecomePartner> {
  final ProfileController controller = ProfileController.to;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController citiesController = TextEditingController();
  final TextEditingController monthlyDevicesController =
      TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController gstController = TextEditingController();

  String? agentsCount;
  bool? workedWithOnCash;

  RxBool isLoading = false.obs;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    nameController.text = controller.userName.value;
    contactController.text = controller.phoneNumber.value
        .replaceAll('+91', '')
        .replaceAll(' ', '')
        .trim();
  }

  @override
  void dispose() {
    emailController.dispose();
    companyController.dispose();
    citiesController.dispose();
    monthlyDevicesController.dispose();
    nameController.dispose();
    contactController.dispose();
    gstController.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    if (agentsCount == null) {
      Get.snackbar(
        'Error',
        'Please select number of agents',
        backgroundColor: Colors.red,
      );
      return;
    }
    if (workedWithOnCash == null) {
      Get.snackbar(
        'Error',
        'Please select if you worked with OnCash before',
        backgroundColor: Colors.red,
      );
      return;
    }

    isLoading.value = true;

    try {
      final queryParams = {
        'name': nameController.text.trim(),
        'phone_no': contactController.text.trim(),
        'email': emailController.text.trim(),
        'company_name': companyController.text.trim(),
        'location': citiesController.text.trim(),
        'sell_device_per_month': monthlyDevicesController.text.trim(),
        'agent_count': agentsCount == 'more' ? '3+' : agentsCount ?? '',
        'hasWorked_our_company': workedWithOnCash == true ? 'yes' : 'no',
        'gst_no': gstController.text.trim(),
      };

      final uri = Uri.parse(
        ApiUrl.becomeAPartner,
      ).replace(queryParameters: queryParams);

      final response = await ApiService.get(uri.toString());

      if (response != null && response['success'] == true) {
        setState(() {
          _isSuccess = true;
        });
      } else {
        final errorMsg = response?['message'] ?? "Failed to submit application";
        Get.snackbar("Error", errorMsg, backgroundColor: Colors.red);
      }
    } catch (e, stack) {
      appLog("Become Partner Submission Error: $e\n$stack");
    } finally {
      isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppBar(
        title: 'Become a Partner',
        leadingIcon: const Icon(
          Icons.chevron_left,
          color: AppColors.blackColor,
        ),
      ),
      body: Obx(
        () => isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : _isSuccess
            ? _buildSuccessScreen()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Email *'),
                      _buildTextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        hint: 'Enter your email address',
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (!GetUtils.isEmail(v)) return 'Invalid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      _buildLabel('Company/Firm Name as per GST Certificate *'),
                      _buildTextField(
                        controller: companyController,
                        hint: 'Enter your company name',
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 24),

                      _buildLabel('Your Location / Cities you want to serve *'),
                      _buildTextField(
                        controller: citiesController,
                        hint: 'List cities or areas (one per line)',
                        maxLines: 4,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 24),

                      _buildLabel(
                        'How many old devices are you selling/purchasing monthly? *',
                      ),
                      _buildTextField(
                        controller: monthlyDevicesController,
                        keyboardType: TextInputType.number,
                        hint: 'Enter approximate number',
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 24),

                      _buildLabel('Do you have agents for the pickup? *'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: ['1', '2', 'More than 2'].map((count) {
                          return ChoiceChip(
                            label: Text(count),
                            selected:
                                agentsCount ==
                                (count == 'More than 2' ? 'more' : count),
                            onSelected: (_) {
                              setState(() {
                                agentsCount = count == 'More than 2'
                                    ? 'more'
                                    : count;
                              });
                            },
                            selectedColor: AppColors.primaryColor,
                            backgroundColor: Colors.grey[200],
                            labelStyle: TextStyle(
                              color:
                                  agentsCount ==
                                      (count == 'More than 2' ? 'more' : count)
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 32),

                      _buildLabel('Your Name *'),
                      _buildTextField(
                        controller: nameController,
                        hint: 'Enter your full name',
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 24),

                      _buildLabel('Have you worked with OnCash in the past? *'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildChoiceChip('Yes', true),
                          const SizedBox(width: 16),
                          _buildChoiceChip('No', false),
                        ],
                      ),
                      const SizedBox(height: 32),

                      _buildLabel('Contact Number *'),
                      _buildTextField(
                        controller: contactController,
                        keyboardType: TextInputType.phone,
                        hint: '9876543210',
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (v.length != 10 || !GetUtils.isNumericOnly(v)) {
                            return 'Enter valid 10-digit number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Enter 10-digit Indian mobile number (without +91)',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      const SizedBox(height: 24),

                      _buildLabel('GST Number *'),
                      _buildTextField(
                        controller: gstController,
                        hint: 'e.g. 22AAAAA0000A1Z5',
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 40),

                      CommonButton(
                        onPressed: isLoading.value ? null : _submitApplication,
                        text: isLoading.value
                            ? "Submitting..."
                            : "Submit Application",
                        textStyle: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                        color: AppColors.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSuccessScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 140, color: Colors.green.shade600),
            const SizedBox(height: 32),
            const Text(
              "Application Submitted!",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text(
              "Our team will contact you shortly.\nThank you for your interest in partnering with OnCash!",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            CommonButton(
              onPressed: () {
                Get.back();
              },
              text: "Back to Profile",
              textStyle: const TextStyle(fontSize: 18, color: Colors.white),
              color: AppColors.primaryColor,
              foregroundColor: Colors.white,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () =>
                  Get.offAllNamed('/nav_bar'), // adjust to your home route
              child: const Text(
                "Go to Home",
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    TextInputType? keyboardType,
    String? hint,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildChoiceChip(String label, bool value) {
    final isSelected = workedWithOnCash == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => workedWithOnCash = value),
      selectedColor: AppColors.primaryColor,
      backgroundColor: Colors.grey[200],
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
  }
}
