import 'package:oncash_customer/screens/auth_screens/login.dart';
import 'package:oncash_customer/screens/history_screens/controller/history_controller.dart';
import 'package:oncash_customer/screens/home_screens/bottom_nav_bar.dart';
import 'package:oncash_customer/screens/profile_screens/edit_profile_screen.dart';
import 'package:oncash_customer/utils/common_import.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final ProfileController controller = ProfileController.to;

  // Logout confirmation
  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              SessionStorage.clearAll();
              SellGadgetsController.to.resetAll();
              HistoryController.to.clearAllData();

              Get.offAllNamed('/nav_bar');
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Delete account confirmation
  void _showDeleteDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'This action is permanent and cannot be undone. All your data will be lost.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ProfileController.to.deleteAccount();

              // TODO: Add real delete account logic here
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildListTile(
    String title,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    final tileColor = isDestructive ? Colors.red : AppColors.textGrey;
    return ListTile(
      dense: true,
      leading: Icon(icon, color: tileColor),
      title: CommonText(
        title,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: tileColor,
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: isDestructive ? Colors.red : AppColors.primaryColor,
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ProfileController.to.fetchProfile();
    });
    return WillPopScope(
      onWillPop: () async {
        SellGadgetsController.to.resetAll();
        BottomNavController.to.changeIndex(0);
        return false;
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Colors.white,
          body: !SessionStorage.isLoggedIn
              ? _buildGuestView(context, screenHeight)
              : RefreshIndicator(
                  onRefresh: () async {
                    await ProfileController.to.fetchProfile();
                  },
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Profile Header with gradient
                        Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.only(
                              bottomRight: Radius.circular(16),
                              bottomLeft: Radius.circular(16),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF093814),
                                Color(0xFF0A4518),
                                Color(0xFF0D5F22),
                                Color(0xFF10822D),
                                Color(0xFF129634),
                                Color(0xFF13A239),
                              ],
                            ),
                          ),
                          padding: const EdgeInsets.only(top: 60),
                          child: Column(
                            children: [
                              SizedBox(height: screenHeight * 0.03),
                              Center(
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      width: 180,
                                      height: 180,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.whiteColor,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.white.withOpacity(
                                              0.5,
                                            ),
                                            blurRadius: 2,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Obx(() {
                                      final bytes =
                                          controller.profileImageBytes.value;
                                      final url =
                                          controller.profileImageUrl.value;

                                      ImageProvider? bgImage;
                                      if (bytes != null) {
                                        bgImage = MemoryImage(bytes);
                                      } else if (url.isNotEmpty) {
                                        bgImage = NetworkImage(url);
                                      }
                                      return CircleAvatar(
                                        radius: 70,
                                        backgroundImage: bgImage,
                                        backgroundColor: bgImage == null
                                            ? AppColors.transparent
                                            : null,
                                        child: bgImage == null
                                            ? Image.asset(
                                                'asset/images/profile_avatar.png',
                                                width: 160,
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                      );
                                    }),
                                  ],
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              Obx(
                                () => CommonText(
                                  controller.userName.value.isEmpty
                                      ? ""
                                      : controller.userName.value,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  color: AppColors.whiteColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Obx(
                                () => CommonText(
                                  controller.phoneNumber.value,
                                  fontSize: 16,
                                  color: AppColors.whiteColor.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Edit Profile Button (floating up)
                        Transform.translate(
                          offset: const Offset(0, -20),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  Get.to(() => const EditProfileScreen()),
                              icon: const Icon(Icons.person_outline),
                              label: const Text(
                                'Edit Profile',
                                style: TextStyle(fontSize: 16),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF0A4518),
                                side: const BorderSide(
                                  color: Color(0xFF0A4518),
                                  width: 2,
                                ),
                                backgroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 56),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 8,
                              ),
                            ),
                          ),
                        ),

                        // Menu items
                        _buildListTile(
                          'My Orders',
                          Icons.receipt_long,
                          () {
                            BottomNavController.to.changeIndex(2);
                          }
                        ),
                        _buildListTile(
                          'Manage Address',
                          Icons.location_on,
                          () => Get.toNamed('/manage_address'),
                        ),
                        _buildListTile(
                          'Terms & Conditions',
                          Icons.description,
                          (){
                            ProfileController.to.getTermsAndConditions();
                            Get.toNamed('/terms_cond');
                          }
                        ),
                        _buildListTile(
                          'About Us',
                          Icons.info_outline,
                                () => Get.toNamed('/about_us')
                        ),
                        _buildListTile(
                          'Customer Support',
                          Icons.headset_mic,
                          () => Get.toNamed('/customer_support'),
                        ),
                        _buildListTile(
                          'Become a Partner',
                          Icons.handshake,
                          () => Get.toNamed('/become_partner'),
                        ),
                        _buildListTile(
                          'FAQ',
                          Icons.question_answer,
                          () => Get.toNamed('/faq_screen'),
                        ),
                        _buildListTile(
                          SessionStorage.isLoggedIn == true
                              ? 'Logout'
                              : 'Login',
                          Icons.logout,
                          () {
                            if (SessionStorage.isLoggedIn == true) {
                              _showLogoutDialog();
                            } else {
                              showLoginBottomSheet();
                            }
                          },
                        ),
                        _buildListTile(
                          'Delete Account',
                          Icons.delete_outline,
                          _showDeleteDialog,
                          isDestructive: true,
                        ),

                        SizedBox(height: screenHeight * 0.04),
                        FutureBuilder<PackageInfo>(
                          future: PackageInfo.fromPlatform(),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              final info = snapshot.data!;
                              return Text(
                                'v ${info.version}+${info.buildNumber}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              );
                            } else if (snapshot.hasError) {
                              // ← This branch is active
                              debugPrint(
                                'PackageInfo error: ${snapshot.error}',
                              );
                              debugPrint('Stack trace: ${snapshot.stackTrace}');
                              return Text(
                                'v unknown (error: ${snapshot.error.toString().split('\n').first})',
                              );
                            }
                            return const Text('v ...');
                          },
                        ),
                        SizedBox(height: screenHeight * 0.03),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildGuestView(BuildContext context, double screenHeight) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_circle_outlined,
              size: 120,
              color: AppColors.primaryColor.withOpacity(0.7),
            ),
            const SizedBox(height: 32),
            const Text(
              "Welcome to OnCash",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              "Login to view your profile, orders, addresses, and more",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            CommonButton(
              onPressed: () {
                showLoginBottomSheet();
              },
              color: AppColors.primaryColor,
              foregroundColor: AppColors.whiteColor,
              child: const CommonText("Login "),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> openUrl(String link) async {
    final uri = Uri.parse(link);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar('Error', 'No browser found to open this link');
      }
    } catch (e) {
      debugPrint('Launch URL error: $e');

    }
  }

  void showLoginBottomSheet() {
    Get.bottomSheet(
      LoginOtpBottomSheet(onLoginSuccess: () {
        BottomNavController.to.changeIndex(0);
        Get.offAllNamed('/nav_bar');
      }, isDismissible: false),
      isDismissible: false,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
    );
  }


}
