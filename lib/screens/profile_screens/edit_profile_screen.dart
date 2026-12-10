import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:oncash_customer/utils/app_log.dart';
import 'package:image_picker/image_picker.dart';
import 'package:oncash_customer/components/common_appbar.dart';
import 'package:oncash_customer/components/common_button.dart';
import 'package:oncash_customer/components/common_loader.dart';
import 'package:oncash_customer/components/common_text.dart';
import 'package:oncash_customer/screens/home_screens/controllers/home_controller.dart';
import 'package:oncash_customer/screens/profile_screens/controller/profile_controller.dart';
import 'package:oncash_customer/utils/colors.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ProfileController controller = ProfileController.to;
  final ImagePicker picker = ImagePicker();

  late String originalName;
  late String originalPhoneRaw;
  late String originalEmail;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  Uint8List? localBytes;
  bool photoChanged = false;

  String pendingPhone = '';
  bool isOtpSent = false;
  bool isPhoneVerified = false;
  bool isVerifying = false;

  @override
  void initState() {
    super.initState();
    originalName = controller.userName.value;
    originalEmail = controller.email.value;
    originalPhoneRaw = controller.phoneNumber.value.replaceAll('+91 ', '');

    nameController.text = originalName;
    emailController.text = originalEmail;
    phoneController.text = originalPhoneRaw;
    localBytes = controller.profileImageBytes.value;

    phoneController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        localBytes = bytes;
        photoChanged = true;
      });
    }
  }

  Future<void> _sendOtp() async {
    pendingPhone = phoneController.text.trim();
    if (pendingPhone.length != 10 ||
        !RegExp(r'^[0-9]+$').hasMatch(pendingPhone)) {
      Get.snackbar('Error', 'Please enter a valid 10-digit phone number');
      return;
    }

    setState(() => controller.isLoading.value = true);

    try {
      final sent = await HomeController.to.handleLogin(pendingPhone);
      if (sent && mounted) setState(() => isOtpSent = true);
    } catch (e) {
      appLog("Send OTP error: $e");
    } finally {
      if (mounted) setState(() => controller.isLoading.value = false);
    }
  }

  Future<void> _verifyOtp() async {
    final otp = otpController.text.trim();
    if (otp.length != 4) {
      Get.snackbar('Error', 'Please enter 4-digit OTP');
      return;
    }

    setState(() => isVerifying = true);

    try {
      final verified = await HomeController.to.verifyOtp(pendingPhone, otp);
      if (verified && mounted) setState(() => isPhoneVerified = true);
    } catch (e) {
      appLog("Verify OTP error: $e");
    } finally {
      if (mounted) setState(() => isVerifying = false);
    }
  }

  Future<void> _saveChanges() async {
    final newName = nameController.text.trim();
    final newEmail = emailController.text.trim();
    final newPhoneRaw = phoneController.text.trim();

    final nameChanged = newName != originalName;
    final emailChanged = newEmail != originalEmail;
    final phoneChanged = newPhoneRaw != originalPhoneRaw;
    final hasChanges =
        nameChanged || emailChanged || phoneChanged || photoChanged;

    if (!hasChanges) {
      Get.back();
      return;
    }

    if (phoneChanged && !isPhoneVerified) {
      Get.snackbar('Error', 'Please verify the new phone number with OTP');
      return;
    }

    setState(() => controller.isLoading.value = true);

    try {
      controller.userName.value = newName.isEmpty ? '' : newName;
      controller.email.value = newEmail;
      if (phoneChanged) {
        controller.phoneNumber.value = '+91 $newPhoneRaw';
      }
      if (photoChanged && localBytes != null) {
        controller.profileImageBytes.value = localBytes;
      }

      await controller.updateProfile(
        name: newName,
        email: newEmail.isNotEmpty ? newEmail : null,
        photoBytes: photoChanged ? localBytes : null,
      );
    } catch (e) {
      appLog("Update profile error: $e");
      Get.snackbar('Error', 'Could not save your profile. Please try again.');
    } finally {
      controller.isLoading.value = false;
    }
  }

  bool get phoneChanged => phoneController.text.trim() != originalPhoneRaw;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: 'Edit Profile',
        leadingIcon: const Icon(Icons.chevron_left),
      ),
      body: Obx(
        () => Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Center(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryColor,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryColor.withValues(
                                    alpha: 0.5,
                                  ),
                                  blurRadius: 2,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 80,
                              backgroundImage: localBytes != null
                                  ? MemoryImage(localBytes!)
                                  : null,
                              backgroundColor: localBytes == null
                                  ? Colors.white
                                  : null,
                              child: localBytes == null
                                  ? Image.asset(
                                      'asset/images/profile_avatar.png',
                                      width: 160,
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                          ),
                          GestureDetector(
                            onTap: _pickImage,
                            child: const CircleAvatar(
                              radius: 22,
                              backgroundColor: Color(0xFF0A4518),
                              child: Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email ID',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [LengthLimitingTextInputFormatter(10)],
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        hintText: 'Enter 10-digit number',
                        prefixText: '+91 ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (phoneChanged) ...[
                      const SizedBox(height: 20),
                      if (!isOtpSent)
                        CommonButton(
                          onPressed: _sendOtp,
                          text: "Send OTP",
                          color: AppColors.primaryColor,
                          foregroundColor: Colors.white,
                        )
                      else if (!isPhoneVerified) ...[
                        Text(
                          'OTP sent to +91 $pendingPhone',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          decoration: const InputDecoration(
                            labelText: 'Enter OTP',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton(
                                onPressed: _sendOtp,
                                child: const Text('Resend OTP'),
                              ),
                              const SizedBox(width: 16),
                              SizedBox(
                                width: 140,
                                child: CommonButton(
                                  onPressed: isVerifying ? null : _verifyOtp,
                                  text: isVerifying
                                      ? "Verifying..."
                                      : "Verify OTP",
                                  color: AppColors.primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else
                        Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green),
                            const SizedBox(width: 8),
                            CommonText(
                              "Phone number verified",
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ],
                        ),
                    ],
                    const SizedBox(height: 40),
                    CommonButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : _saveChanges,
                      text: controller.isLoading.value
                          ? "Saving..."
                          : "Save Changes",
                      textStyle: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                      color: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
            if (controller.isLoading.value) const Center(child: CommonLoader()),
          ],
        ),
      ),
    );
  }
}
