import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart' show Get;
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:oncash_customer/components/cached_network_image.dart';
import 'package:oncash_customer/components/common_button.dart';
import 'package:oncash_customer/components/common_text.dart';
import 'package:oncash_customer/screens/home_screens/bottom_nav_bar.dart';
import 'package:oncash_customer/screens/sell_screens/controller/sell_controller.dart';
import 'package:oncash_customer/utils/colors.dart';

import '../../utils/common_import.dart' show Obx;

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen>
    with TickerProviderStateMixin {
  late final AnimationController _animationController;

  // Define time slots (same as in controller to stay consistent)
  static const List<String> _timeSlots = [
    '10 am to 1 pm',
    '1 pm to  4 pm',
    '5 pm to 7 pm',
  ];

  // Helper to format time slot for display (e.g., "10AM-1PM")
  String _formatTimeSlot(int index) {
    if (index < 0 || index >= _timeSlots.length) {
      return "No time slot selected";
    }
    return _timeSlots[index]
        .replaceAll(' am', 'AM')
        .replaceAll(' pm', 'PM')
        .replaceAll(' to ', '-')
        .toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Obx(() => SafeArea(
      top: false,
      bottom: false,
      child: WillPopScope(
        onWillPop: () async {
          BottomNavController.to.changeIndex(0);
          Get.offAll(() => BottomNavBar(initialIndex: 0));
          return false;
        },
        child: Scaffold(
          appBar: AppBar(
            leading: SizedBox.shrink(),
          ),
          bottomNavigationBar: _bottomBar(screenWidth),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: screenHeight * 0.06),
                CommonText(
                  "Request Success !",
                  fontSize: screenHeight * 0.035,
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: screenHeight * 0.02),

                // Phone image with full-screen overflowing Lottie animation
                SizedBox(
                  height: screenHeight * 0.25,
                  width: screenWidth * 0.45,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      CustomNetworkImage(
                        imageUrl: SellGadgetsController.to.deviceUrl.value,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                        placeholder: const Icon(
                          Icons.devices,
                          size: 80,
                          color: AppColors.lightGreyColor,
                        ),
                      ),
                      OverflowBox(
                        maxWidth: double.infinity,
                        maxHeight: double.infinity,
                        child: Lottie.asset(
                          'asset/success.json',
                          controller: _animationController,
                          onLoaded: (composition) {
                            _animationController
                              ..duration = composition.duration
                              ..forward();
                          },
                          width: screenWidth * 1.0,
                          height: screenHeight * 2.5,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                CommonText(
                  SellGadgetsController.to.deviceName.value,
                  fontSize: screenHeight * 0.022,
                  color: AppColors.blackColor,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: screenHeight * 0.03),
                CommonText(
                  "Pickup Confirmed! Our Executive will contact you shortly",
                  fontSize: screenHeight * 0.020,
                  color: AppColors.primaryColor,
                  textAlign: TextAlign.center,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: screenHeight * 0.03),
                CommonText(
                  "SCHEDULED AT",
                  fontSize: screenHeight * 0.017,
                  color: AppColors.blackColor,
                  textAlign: TextAlign.center,
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: screenHeight * 0.02),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(color: AppColors.primaryColor, width: 1.2),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: AppColors.primaryColor,
                          size: 32,
                        ),
                        SizedBox(width: screenWidth * 0.04),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CommonText(
                                DateFormat('dd MMMM yyyy').format(
                                  SellGadgetsController.to.selectedPickupDate.value,
                                ),
                                fontSize: screenHeight * 0.018,
                                fontWeight: FontWeight.w600,
                                color: AppColors.blackColor,
                              ),
                              SizedBox(height: 6),
                              CommonText(
                                _formatTimeSlot(SellGadgetsController.to.selectedTimeSlotIndex.value),
                                fontSize: screenHeight * 0.018,
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.05),
              ],
            ),
          ),
        ),
      ),
    ));
  }

  Widget? _bottomBar(double screenWidth) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: CommonButton(
        onPressed: () {
          Get.toNamed('/nav_bar');
        },
        text: "Sell Another",
        textStyle: TextStyle(fontSize: screenWidth * 0.04),
        color: AppColors.primaryColor,
        foregroundColor: AppColors.whiteColor,
      ),
    );
  }
}
