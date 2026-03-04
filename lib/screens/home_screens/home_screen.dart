import 'package:oncash_customer/screens/home_screens/bottom_nav_bar.dart';
import 'package:oncash_customer/screens/home_screens/notification_screen.dart';
import 'package:oncash_customer/utils/common_import.dart';

class ResponsiveHomeScreen extends StatelessWidget {
  const ResponsiveHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth > 700) {
      return const HomeScreenTablet();
    } else {
      return const HomeScreen();
    }
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    FocusScope.of(context).unfocus();

    return Obx(() {
      final brands = HomeController.to.allBrandsResponseModel.data ?? [];
      final reversedBrands = brands.isEmpty ? [] : brands.reversed.toList();

      return Scaffold(
        bottomNavigationBar: _bottomNavBar(),
        // No AppBar anymore
        body: Column(
          children: [
            // Fixed header (former AppBar content)
            _buildFixedHeader(context, screenWidth, screenHeight),

            // Scrollable content
            Expanded(
              child: RefreshIndicator(
                color: AppColors.transparent,
                backgroundColor: AppColors.transparent,
                elevation: 0,
                onRefresh: () async {
                  await HomeController.to.getAllCategories();
                  await HomeController.to.getAllBrands();
                },
                child: HomeController.to.isLoading.value
                    ? const CommonLoader()
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6.0,
                            vertical: 10.0,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: screenHeight * 0.01),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CommonText(
                                      "Select your Category",
                                      style: TextStyle(
                                        color: AppColors.primaryColor,
                                        fontSize: screenHeight * 0.020,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    CommonViewAllButton(
                                      onTap: () {
                                        BottomNavController.to.changeIndex(1);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.04,
                                ),
                                itemCount: 6,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      mainAxisSpacing: 10,
                                      crossAxisSpacing: 20,
                                      childAspectRatio: 0.65,
                                    ),
                                itemBuilder: (context, index) {
                                  var category = HomeController
                                      .to
                                      .allCategoriesResponseModel
                                      .data?[index];
                                  return GestureDetector(
                                    onTap: () {
                                      SellGadgetsController.to.fromCat.value =
                                          true;
                                      SellGadgetsController
                                              .to
                                              .selectedCategoryId
                                              .value =
                                          category?.id ?? 0;
                                      SellGadgetsController.to.getBrand();
                                      Get.toNamed('/sell_brand');
                                    },
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: category?.status == '0'
                                                ? AppColors.textGrey.withAlpha(
                                                    70,
                                                  )
                                                : AppColors.whiteColor,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                offset: const Offset(0, 4),
                                                blurRadius: 12,
                                                spreadRadius: 0,
                                                color: Colors.black.withOpacity(
                                                  0.1,
                                                ),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Padding(
                                                padding:  EdgeInsets.only(
                                                  top: 25.0,
                                                ),
                                                child: Image.network(
                                                      category?.appImage ?? '',
                                                  opacity: category?.status == '0' ? AlwaysStoppedAnimation(0.3) : AlwaysStoppedAnimation(1.0),
                                                  height: screenHeight * 0.08,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              SizedBox(
                                                height: screenHeight * 0.01,
                                              ),
                                              Align(
                                                alignment:
                                                    Alignment.bottomRight,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color:
                                                        category?.status == '0'
                                                        ? AppColors.blackColor
                                                        : AppColors.whiteColor,
                                                    borderRadius:
                                                        category?.status == '0'
                                                        ? const BorderRadius.only(
                                                            bottomRight:
                                                                Radius.circular(
                                                                  8.0,
                                                                ),
                                                            bottomLeft:
                                                                Radius.circular(
                                                                  8.0,
                                                                ),
                                                          )
                                                        : BorderRadius.circular(
                                                            14.0,
                                                          ),
                                                  ),
                                                  child: Padding(
                                                    padding: EdgeInsets.all(
                                                      category?.status == '0'
                                                          ? 4.0
                                                          : 0,
                                                    ),
                                                    child: CommonText(
                                                      category?.status == '0'
                                                          ? "Coming Soon"
                                                          : "",
                                                      fontSize:
                                                          screenWidth * 0.02,
                                                      color:
                                                          AppColors.whiteColor,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: screenHeight * 0.01),
                                        CommonText(
                                          category?.title ?? 'N/A',
                                          fontSize: screenHeight * 0.012,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.blackColor,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              Divider(
                                color: AppColors.primaryColor,
                                thickness: 1.5,
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CommonText(
                                      "Top Brands",
                                      style: TextStyle(
                                        color: AppColors.primaryColor,
                                        fontSize: screenHeight * 0.020,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    CommonViewAllButton(
                                      onTap: () {
                                        Get.toNamed('/sell_brand');
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              SizedBox(
                                height: screenHeight * 0.08,
                                child: ListView.separated(
                                  itemCount: brands.length >= 3
                                      ? 3
                                      : brands.length,
                                  scrollDirection: Axis.horizontal,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.02,
                                  ),
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    final brand = brands[index];
                                    return brandContainer(
                                      screenWidth,
                                      screenHeight,
                                      brand,
                                    );
                                  },
                                  separatorBuilder: (_, __) =>
                                      SizedBox(width: screenWidth * 0.02),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              SizedBox(
                                height: screenHeight * 0.08,
                                child: ListView.separated(
                                  itemCount: reversedBrands.length >= 3
                                      ? 3
                                      : reversedBrands.length,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.02,
                                  ),
                                  scrollDirection: Axis.horizontal,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    final brand = reversedBrands[index];
                                    return brandContainer(
                                      screenWidth,
                                      screenHeight,
                                      brand,
                                    );
                                  },
                                  separatorBuilder: (_, __) =>
                                      SizedBox(width: screenWidth * 0.02),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.02),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFixedHeader(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [
            Color(0xFF093814),
            Color(0xFF083713),
            Color(0xFF083713),
            Color(0xFF083612),
            Color(0xFF083612),
            Color(0xFF083913),
            Color(0xFF093D15),
            Color(0xFF094116),
            Color(0xFF0A4518),
            Color(0xFF0A4B1A),
            Color(0xFF0B521D),
            Color(0xFF0C581F),
            Color(0xFF0D5F22),
            Color(0xFF0D6022),
            Color(0xFF0D6223),
            Color(0xFF0D6423),
            Color(0xFF0E6624),
            Color(0xFF0E6A25),
            Color(0xFF0E6E26),
            Color(0xFF0E7227),
            Color(0xFF0F7729),
            Color(0xFF0F7C2B),
            Color(0xFF10822D),
            Color(0xFF11882F),
            Color(0xFF128E32),
            Color(0xFF129233),
            Color(0xFF129634),
            Color(0xFF129A36),
            Color(0xFF129E37),
            Color(0xFF13A239),
          ],
          stops: const [
            0.033,
            0.067,
            0.100,
            0.133,
            0.167,
            0.200,
            0.233,
            0.267,
            0.300,
            0.333,
            0.367,
            0.400,
            0.433,
            0.467,
            0.500,
            0.533,
            0.567,
            0.600,
            0.633,
            0.667,
            0.700,
            0.733,
            0.767,
            0.800,
            0.833,
            0.867,
            0.900,
            0.933,
            0.967,
            1.000,
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomRight: Radius.circular(16.0),
          bottomLeft: Radius.circular(16.0),
        ),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 6),
            blurRadius: 15,
            color: AppColors.greyColor.withOpacity(0.9),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        "asset/icon/app_logo.png",
                        width: screenWidth * 0.40,
                        fit: BoxFit.contain,
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.to(() => const NotificationScreen());
                        },
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(
                            0xFFD9D9D9,
                          ).withOpacity(0.7),
                          child: CustomNetworkImage(
                            imageUrl:
                                "https://oncash.in/media/customer-app/notification.png",
                            height: 26,
                            width: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    constraints: const BoxConstraints(
                      maxWidth: 260,
                      minWidth: 120,
                    ),
                    child: Obx(
                      () => Text(
                        HomeController.to.currentLocation.value,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  SizedBox(
                    width: screenWidth * 0.82,
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.18,
                        ),
                        children: [
                          const TextSpan(text: "Sell Your Old Gadgets for "),
                          TextSpan(
                            text: "Instant cash",
                            style: GoogleFonts.inter(
                              fontSize: screenWidth * 0.075,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Door Step PickUp",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.028,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.check_circle_sharp,
                      color: Colors.white,
                      size: 14,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Reasonable Offer",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.028,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.check_circle_sharp,
                      color: Colors.white,
                      size: 14,
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Instant Cash",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.028,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.check_circle_sharp,
                      color: Colors.white,
                      size: 14,
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: screenHeight * 0.013),
          ],
        ),
      ),
    );
  }

  Widget brandContainer(
    double screenWidth,
    double screenHeight,
    BrandData data,
  ) {
    return GestureDetector(
      onTap: () {
        SellGadgetsController.to.fromCat.value = true;
        SellGadgetsController.to.selectedBrandId.value = data.id ?? 0;
        SellGadgetsController.to.getCategory();
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: AppColors.primaryColor, width: 0.5),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
          child: CustomNetworkImage(
            imageUrl: data.image ?? '',
            width: screenWidth * 0.24,
            height: screenHeight * 0.12,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

Widget? _bottomNavBar() {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: CommonSearchTextField(
      isGradient: true,
      autofocus: false,
      showCursor: false,
      enableNavigation: true,
      controller: HomeController.to.searchController,
      hintText: "Search your device here...",
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
  );
}

// class UpdateService {
//   static Future<bool> checkForRequiredUpdate(BuildContext context) async {
//     final remoteConfig = FirebaseRemoteConfig.instance;
//     final requiredVersionStr = remoteConfig.getString('required_version').trim();
//
//     if (requiredVersionStr.isEmpty || requiredVersionStr == '0.0.0') {
//       return false; // no force update
//     }
//
//     try {
//       final packageInfo = await PackageInfo.fromPlatform();
//       final currentVersion = Version.parse(packageInfo.version); // pub_semver
//       final requiredVersion = Version.parse(requiredVersionStr);
//
//       if (currentVersion < requiredVersion) {
//         _showForceUpdateDialog(context);
//         return true;
//       }
//     } catch (e) {
//       debugPrint("Version compare error: $e");
//     }
//
//     return false;
//   }
//
//   static void _showForceUpdateDialog(BuildContext context) {
//     final remoteConfig = FirebaseRemoteConfig.instance;
//     final title = remoteConfig.getString('update_title');
//     final message = remoteConfig.getString('update_message');
//
//     showDialog(
//       context: context,
//       barrierDismissible: false, // ← key point: non-dismissible
//       builder: (BuildContext dialogContext) {
//         return WillPopScope(
//           onWillPop: () async => false, // prevent back button dismiss
//           child: AlertDialog(
//             title: Text(title.isNotEmpty ? title : 'Update Required'),
//             content: Text(message.isNotEmpty
//                 ? message
//                 : 'A new version is required.\nPlease update to continue.'),
//             actions: [
//               TextButton(
//                 onPressed: () async {
//                   // Open Play Store / App Store
//                   const playStoreUrl = 'https://play.google.com/apps/internaltest/4701516813684692185';
//                   const appStoreUrl = 'https://apps.apple.com/app/idYOUR_APP_ID';
//
//                   final url = Uri.parse(
//                     Theme.of(context).platform == TargetPlatform.iOS
//                         ? appStoreUrl
//                         : playStoreUrl,
//                   );
//
//                   if (await canLaunchUrl(url)) {
//                     await launchUrl(url, mode: LaunchMode.externalApplication);
//                   } else {
//                     // Fallback
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text('Could not open store')),
//                     );
//                   }
//                 },
//                 child: const Text('Update Now', style: TextStyle(fontWeight: FontWeight.bold)),
//               ),
//             ],
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           ),
//         );
//       },
//     );
//   }
// }

class HomeScreenTablet extends StatelessWidget {
  const HomeScreenTablet({super.key});

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    FocusScope.of(context).unfocus();

    return Obx(() {
      final brands = HomeController.to.allBrandsResponseModel.data ?? [];
      final reversedBrands = brands.isEmpty ? [] : brands.reversed.toList();

      return Scaffold(
        bottomNavigationBar: _bottomNavBar(),
        body: Column(
          children: [
            // Fixed header (adjusted slightly for larger screens)
            _buildFixedHeader(context, screenWidth, screenHeight),

            // Scrollable content
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryColor,
                backgroundColor: AppColors.transparent,
                elevation: 0,
                onRefresh: () async {
                  await HomeController.to.getAllCategories();
                  await HomeController.to.getAllBrands();
                },
                child: HomeController.to.isLoading.value
                    ? const CommonLoader()
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20.0,
                            vertical: 10.0,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: screenHeight * 0.01),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CommonText(
                                      "Select your Category",
                                      style: TextStyle(
                                        color: AppColors.primaryColor,
                                        fontSize: screenHeight * 0.020,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    CommonViewAllButton(
                                      onTap: () {
                                        BottomNavController.to.changeIndex(1);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.01),
                              GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                padding: EdgeInsets.symmetric(
                                  horizontal: screenWidth * 0.02,
                                ),
                                itemCount: 6,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      mainAxisSpacing: 20,
                                      crossAxisSpacing: 20,
                                      childAspectRatio: 0.85,
                                    ),
                                itemBuilder: (context, index) {
                                  var category = HomeController
                                      .to
                                      .allCategoriesResponseModel
                                      .data?[index];
                                  return GestureDetector(
                                    onTap: () {
                                      SellGadgetsController.to.fromCat.value =
                                          true;
                                      SellGadgetsController
                                              .to
                                              .selectedCategoryId
                                              .value =
                                          category?.id ?? 0;
                                      SellGadgetsController.to.getBrand();
                                      Get.toNamed('/sell_brand');
                                    },
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: category?.status == '0'
                                                ? AppColors.textGrey.withAlpha(
                                                    70,
                                                  )
                                                : AppColors.whiteColor,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                offset: const Offset(0, 4),
                                                blurRadius: 15,
                                                spreadRadius: 0,
                                                color: Colors.black.withOpacity(
                                                  0.15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 30.0,
                                                ),
                                                child: CustomNetworkImage(
                                                  imageUrl:
                                                      category?.appImage ?? '',
                                                  opacity:
                                                      category?.status == '0'
                                                      ? 0.3
                                                      : 1.0,
                                                  height: screenHeight * 0.11,
                                                  fit: BoxFit.cover,
                                                  placeholder: Icon(
                                                    Icons.devices,
                                                    size: 70,
                                                    color: AppColors
                                                        .lightGreyColor,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                height: screenHeight * 0.015,
                                              ),
                                              Align(
                                                alignment:
                                                    Alignment.bottomRight,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color:
                                                        category?.status == '0'
                                                        ? AppColors.blackColor
                                                        : AppColors.whiteColor,
                                                    borderRadius:
                                                        category?.status == '0'
                                                        ? const BorderRadius.only(
                                                            bottomRight:
                                                                Radius.circular(
                                                                  12.0,
                                                                ),
                                                            bottomLeft:
                                                                Radius.circular(
                                                                  12.0,
                                                                ),
                                                          )
                                                        : BorderRadius.circular(
                                                            20.0,
                                                          ),
                                                  ),
                                                  child: Padding(
                                                    padding: EdgeInsets.all(
                                                      category?.status == '0'
                                                          ? 6.0
                                                          : 0,
                                                    ),
                                                    child: CommonText(
                                                      category?.status == '0'
                                                          ? "Coming Soon"
                                                          : "",
                                                      fontSize:
                                                          screenWidth * 0.028,
                                                      color:
                                                          AppColors.whiteColor,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: screenHeight * 0.015),
                                        CommonText(
                                          category?.title ?? 'N/A',
                                          fontSize: screenHeight * 0.018,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.blackColor,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              Divider(
                                color: AppColors.primaryColor,
                                thickness: 2.0,
                              ),
                              SizedBox(height: screenHeight * 0.02),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CommonText(
                                      "Top Brands",
                                      style: TextStyle(
                                        color: AppColors.primaryColor,
                                        fontSize: screenHeight * 0.025,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    CommonViewAllButton(
                                      onTap: () {
                                        Get.toNamed('/sell_brand');
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.03),
                              // First row of brands (up to 6)
                              SizedBox(
                                height: screenHeight * 0.18,
                                child: ListView.separated(
                                  itemCount: brands.length >= 6
                                      ? 6
                                      : brands.length,
                                  scrollDirection: Axis.horizontal,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.05,
                                  ),
                                  physics: const BouncingScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    final brand = brands[index];
                                    return brandContainer(
                                      screenWidth,
                                      screenHeight,
                                      brand,
                                    );
                                  },
                                  separatorBuilder: (_, __) =>
                                      SizedBox(width: screenWidth * 0.05),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.04),
                              // Second row of brands (up to 6 from reversed)
                              SizedBox(
                                height: screenHeight * 0.18,
                                child: ListView.separated(
                                  itemCount: reversedBrands.length >= 6
                                      ? 6
                                      : reversedBrands.length,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.05,
                                  ),
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    final brand = reversedBrands[index];
                                    return brandContainer(
                                      screenWidth,
                                      screenHeight,
                                      brand,
                                    );
                                  },
                                  separatorBuilder: (_, __) =>
                                      SizedBox(width: screenWidth * 0.05),
                                ),
                              ),
                              SizedBox(height: screenHeight * 0.04),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFixedHeader(
    BuildContext context,
    double screenWidth,
    double screenHeight,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [
            Color(0xFF093814),
            Color(0xFF083713),
            Color(0xFF083713),
            Color(0xFF083612),
            Color(0xFF083612),
            Color(0xFF083913),
            Color(0xFF093D15),
            Color(0xFF094116),
            Color(0xFF0A4518),
            Color(0xFF0A4B1A),
            Color(0xFF0B521D),
            Color(0xFF0C581F),
            Color(0xFF0D5F22),
            Color(0xFF0D6022),
            Color(0xFF0D6223),
            Color(0xFF0D6423),
            Color(0xFF0E6624),
            Color(0xFF0E6A25),
            Color(0xFF0E6E26),
            Color(0xFF0E7227),
            Color(0xFF0F7729),
            Color(0xFF0F7C2B),
            Color(0xFF10822D),
            Color(0xFF11882F),
            Color(0xFF128E32),
            Color(0xFF129233),
            Color(0xFF129634),
            Color(0xFF129A36),
            Color(0xFF129E37),
            Color(0xFF13A239),
          ],
          stops: const [
            0.033,
            0.067,
            0.100,
            0.133,
            0.167,
            0.200,
            0.233,
            0.267,
            0.300,
            0.333,
            0.367,
            0.400,
            0.433,
            0.467,
            0.500,
            0.533,
            0.567,
            0.600,
            0.633,
            0.667,
            0.700,
            0.733,
            0.767,
            0.800,
            0.833,
            0.867,
            0.900,
            0.933,
            0.967,
            1.000,
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomRight: Radius.circular(20.0),
          bottomLeft: Radius.circular(20.0),
        ),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 8),
            blurRadius: 20,
            color: AppColors.greyColor.withOpacity(0.9),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        "asset/icon/app_logo.png",
                        width: screenWidth * 0.3,
                        fit: BoxFit.contain,
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.to(() => const NotificationScreen());
                        },
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(
                            0xFFD9D9D9,
                          ).withOpacity(0.7),
                          child: CustomNetworkImage(
                            imageUrl:
                                "https://oncash.in/media/customer-app/notification.png",
                            width: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    constraints: BoxConstraints(maxWidth: screenWidth * 0.5),
                    child: Obx(
                      () => Text(
                        HomeController.to.currentLocation.value,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  SizedBox(
                    width: screenWidth * 0.9,
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                        children: [
                          const TextSpan(text: "Sell Your Old Gadgets for "),
                          TextSpan(
                            text: "Instant cash",
                            style: GoogleFonts.inter(
                              fontSize: screenWidth * 0.03,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Door Step PickUp",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.015,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.check_circle_sharp,
                        color: Colors.white,
                        size: 22,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Reasonable Offer",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.015,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.check_circle_sharp,
                        color: Colors.white,
                        size: 22,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Instant Cash",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.015,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.check_circle_sharp,
                        color: Colors.white,
                        size: 22,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
          ],
        ),
      ),
    );
  }

  Widget brandContainer(
    double screenWidth,
    double screenHeight,
    BrandData data,
  ) {
    return GestureDetector(
      onTap: () {
        SellGadgetsController.to.fromCat.value = true;
        SellGadgetsController.to.selectedBrandId.value = data.id ?? 0;
        SellGadgetsController.to.getCategory();
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: AppColors.primaryColor, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: CustomNetworkImage(
            imageUrl: data.image ?? '',
            width: screenWidth * 0.24,
            height: screenHeight * 0.18,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
