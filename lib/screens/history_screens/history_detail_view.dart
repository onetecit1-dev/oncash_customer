import 'package:oncash_customer/utils/price_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:oncash_customer/components/cached_network_image.dart';
import 'package:oncash_customer/components/common_appbar.dart';
import 'package:oncash_customer/components/common_button.dart';
import 'package:oncash_customer/components/common_loader.dart';
import 'package:oncash_customer/components/common_text.dart';
import 'package:oncash_customer/model/order_detail_response_model.dart';
import 'package:oncash_customer/model/order_summary_response_model.dart';
import 'package:oncash_customer/screens/history_screens/controller/history_controller.dart';
import 'package:oncash_customer/screens/profile_screens/controller/profile_controller.dart';
import 'package:oncash_customer/screens/sell_screens/controller/sell_controller.dart';
import 'package:oncash_customer/utils/colors.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class HistoryDetailView extends StatelessWidget {
  const HistoryDetailView({super.key});

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return "${date.day} ${months[date.month]}, ${date.year}";
  }

  String _formatPickupTime(String? time) {
    if (time == null || time.isEmpty) return '';
    if (time.toLowerCase().contains("to")) {
      return time.replaceAll(RegExp(r'\s+'), ' ').trim();
    }
    // A single start time like "10:00" or "13:00": show a 3-hour window.
    final startHour = int.tryParse(time.split(':').first.trim());
    if (startHour == null) return time;
    String fmt(int h) {
      final hour = h % 24;
      final suffix = hour >= 12 ? 'PM' : 'AM';
      final h12 = hour % 12 == 0 ? 12 : hour % 12;
      return '$h12 $suffix';
    }

    // Match the booking slots: 10-1, 1-4, 5-7.
    const slotEnd = {10: 13, 13: 16, 17: 19};
    return "${fmt(startHour)} to ${fmt(slotEnd[startHour] ?? startHour + 3)}";
  }

  String _formatFullAddress(Address? address) {
    if (address == null) return '';
    final parts = [
      address.address ?? '',
      address.landmark ?? '',
      address.state ?? '',
    ].where((e) => e.isNotEmpty).join(', ');
    final pin = address.pincode ?? '';
    return parts.isEmpty
        ? pin
        : pin.isEmpty
        ? parts
        : "$parts - $pin";
  }

  @override
  Widget build(BuildContext context) {
    final controller = HistoryController.to;
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: CommonAppBar(
        title: "My Order",
        centerTitle: true,
        leadingIcon: IconButton(
          onPressed: () {
            HistoryController.to.orderList(
              "order",
              HistoryController.to.selectedTab.value.name.toString(),
            );
            Get.back();
          },
          icon: const Icon(Icons.chevron_left),
        ),
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          HistoryController.to.orderList(
            "order",
            HistoryController.to.selectedTab.value.name.toString(),
          );
          Get.back();
        },
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CommonLoader());
          }

          final model = controller.orderDetailResponseModel.value;

          if (model.success != true ||
              model.items == null ||
              model.items!.isEmpty ||
              model.address == null) {
            return Center(
              child: CommonText(
                "No order details found",
                fontSize: 18,
                color: AppColors.textGrey,
              ),
            );
          }

          final item = model.items!.first;
          final address = model.address!;

          final deviceName =
              "${item.modelTitle ?? ''} ${SellGadgetsController.formatStorage(item.capacity ?? '')}"
                  .trim();
          final displayPrice = formatRupees(item.quantityPrice ?? item.price);
          final pickupDateStr = _formatDate(model.shippingPickupDate);
          final pickupTimeStr = _formatPickupTime(model.shippingPickupTime);

          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 10.0,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Card(
                        elevation: 0.1,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.whiteColor,
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 20.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Align(
                                  alignment: Alignment.topLeft,
                                  child: CommonText(
                                    "Order No: ${model.orderId ?? 'N/A'}",
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.02),
                                CustomNetworkImage(
                                  imageUrl:
                                      item.modelImg ??
                                      'https://www.oncash.in/media/customer-app/category/phone.png',
                                  height: screenHeight * 0.20,
                                  placeholder: Icon(
                                    Icons.devices,
                                    size: 50,
                                    color: AppColors.lightGreyColor,
                                  ),
                                ),
                                CommonText(
                                  deviceName.isNotEmpty
                                      ? deviceName
                                      : "Unknown Device",
                                  fontWeight: FontWeight.w400,
                                  fontSize: screenHeight * 0.02,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  color: AppColors.blackColor,
                                ),
                                CommonText(
                                  displayPrice,
                                  fontWeight: FontWeight.w800,
                                  fontSize: screenHeight * 0.02,
                                  color: AppColors.primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      HistoryController.to.selectedTab.value ==
                              HistoryTab.completed
                          ? SizedBox.shrink()
                          : Positioned(
                              right: 2,
                              top: 2,
                              child: PopupMenuButton<String>(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: AppColors.textGrey,
                                ),
                                offset: const Offset(
                                  0,
                                  40,
                                ), // slightly below the icon
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                                color: AppColors.whiteColor,
                                onSelected: (value) {
                                  if (value == 'cancel') {
                                    cancelOrder(context, model.orderId);
                                  }
                                },
                                itemBuilder: (BuildContext context) =>
                                    <PopupMenuEntry<String>>[
                                      PopupMenuItem<String>(
                                        value: 'cancel',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.cancel_outlined,
                                              color: Colors.redAccent,
                                              size: 20,
                                            ),
                                            SizedBox(width: 12),
                                            Text(
                                              'Cancel Order',
                                              style: TextStyle(
                                                color: Colors.redAccent,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                              ),
                            ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  HistoryController.to.selectedTab.value == HistoryTab.completed
                      ? Obx(() {
                          final isFetching =
                              SellGadgetsController.to.isLoading.value;

                          return CommonButton(
                            onPressed: isFetching
                                ? null
                                : () async {
                                    await SellGadgetsController.to.viewSummary(
                                      model.orderId.toString(),
                                    );
                                    if (context.mounted &&
                                        !SellGadgetsController
                                            .to
                                            .isLoading
                                            .value) {
                                      showViewSummarySheet(
                                        context,
                                        model.orderId.toString(),
                                      );
                                    }
                                  },
                            text: isFetching
                                ? "Fetching summary..."
                                : "View Summary",
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                            color: isFetching
                                ? AppColors.textGrey
                                : AppColors.primaryColor,
                            foregroundColor: AppColors.whiteColor,
                          );
                        })
                      : Row(
                          children: [
                            SizedBox(width: screenWidth * 0.07),
                            Flexible(
                              child: SizedBox(
                                height: 50,
                                child: Obx(() {
                                  final isFetching =
                                      SellGadgetsController.to.isLoading.value;

                                  return CommonButton(
                                    onPressed: isFetching
                                        ? null
                                        : () async {
                                            await SellGadgetsController.to
                                                .viewSummary(
                                                  model.orderId.toString(),
                                                );
                                            if (context.mounted &&
                                                !SellGadgetsController
                                                    .to
                                                    .isLoading
                                                    .value) {
                                              showViewSummarySheet(
                                                context,
                                                model.orderId.toString(),
                                              );
                                            }
                                          },
                                    text: isFetching
                                        ? "Fetching summary..."
                                        : "View Summary",
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                    color: isFetching
                                        ? AppColors.textGrey
                                        : AppColors.primaryColor,
                                    foregroundColor: AppColors.whiteColor,
                                  );
                                }),
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.07),
                            Obx(() {
                              final isRescheduling = controller
                                  .isButtonClicked
                                  .value; // ← reuse if it covers reschedule
                              return Flexible(
                                child: SizedBox(
                                  height: 50,
                                  child: CommonButton(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    onPressed: isRescheduling
                                        ? null // disable button during operation
                                        : () async {
                                            // Optional: show confirmation before proceeding
                                            final confirmed =
                                                await showRescheduleDialog(
                                                  context,
                                                  model.orderId,
                                                );
                                            if (!confirmed) return;

                                            await SellGadgetsController.to
                                                .rescheduleOrder(
                                                  model.orderId.toString(),
                                                );

                                            // Optional: refresh order details after success
                                            // HistoryController.to.getOrderDetail(model.orderId.toString());
                                          },
                                    text: isRescheduling
                                        ? "Rescheduling..."
                                        : "Reschedule",
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                    icon: const Icon(Icons.calendar_month),
                                    color: isRescheduling
                                        ? AppColors.textGrey
                                        : AppColors.primaryColor,
                                    foregroundColor: AppColors.whiteColor,
                                  ),
                                ),
                              );
                            }),
                            SizedBox(width: screenWidth * 0.07),
                          ],
                        ),
                  SizedBox(height: screenHeight * 0.01),
                  CommonText(
                    "Pickup Address",
                    fontSize: screenHeight * 0.018,
                    fontWeight: FontWeight.w600,
                    color: AppColors.blackColor,
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.containerBgGreyColor,
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15.0,
                        vertical: 15.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: CommonText(
                                  address.name ?? '',
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.blackColor,
                                  fontSize: screenHeight * 0.02,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              CommonText(
                                " | ",
                                fontWeight: FontWeight.w500,
                                color: AppColors.blackColor,
                                fontSize: screenHeight * 0.02,
                              ),
                              CommonText(
                                "+91 ${address.mobileNo ?? ''}",
                                fontWeight: FontWeight.w400,
                                color: AppColors.blackColor,
                                fontSize: screenHeight * 0.018,
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          CommonText(
                            _formatFullAddress(address),
                            fontSize: screenWidth * 0.030,
                            color: AppColors.textGrey,
                            fontWeight: FontWeight.w400,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  HistoryController.to.selectedTab.value == HistoryTab.completed
                      ? Center(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 1200),
                            curve: Curves.elasticOut,
                            builder: (context, scale, child) {
                              return Transform.scale(
                                scale: scale,
                                child: child,
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.green[400]!,
                                    Colors.green[100]!,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withValues(alpha: 0.4),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 20.0,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      CupertinoIcons.checkmark_seal_fill,
                                      color: AppColors.whiteColor,
                                      size: 50,
                                    ),
                                    const SizedBox(height: 5),
                                    CommonText(
                                      "Order Completed Successfully",
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkGreenColor,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              'asset/images/boy_oncash.png',
                              height: screenHeight * 0.20,
                            ),
                            SizedBox(width: screenWidth * 0.04),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: screenHeight * 0.03),
                                CommonText(
                                  "Executive arriving on\n$pickupDateStr,\n$pickupTimeStr",
                                  fontSize: screenHeight * 0.018,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primaryColor,
                                ),
                                SizedBox(height: screenHeight * 0.02),
                                CommonText(
                                  "Keep your device charged and\nunlocked for quick verification.",
                                  fontSize: screenHeight * 0.013,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.blackColor,
                                ),
                              ],
                            ),
                          ],
                        ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

Future<dynamic> showRescheduleDialog(BuildContext context, orderId) {
  return showModalBottomSheet(
    context: context,

    builder: (BuildContext context) {
      double screenHeight = MediaQuery.of(context).size.height;
      double screenWidth = MediaQuery.of(context).size.width;
      return Container(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.bottomRight,
                  child: IconButton(
                    onPressed: () {
                      Get.back();
                    },
                    icon: Icon(CupertinoIcons.xmark_seal),
                  ),
                ),
                CommonText(
                  "Pickup Address",
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
                SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.containerBgGreyColor,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: ProfileController.to.isLoading.value == true
                      ? CommonLoader()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CommonText(
                              ProfileController.to.userName.value,
                              fontWeight: FontWeight.w500,
                              color: AppColors.blackColor,
                              fontSize: screenHeight * 0.020,
                            ),
                            CommonText(
                              "+91 ${ProfileController.to.phoneNumber.value}",
                              fontWeight: FontWeight.w400,
                              color: AppColors.primaryColor,
                              fontSize: screenHeight * 0.018,
                            ),
                            CommonText(
                              ProfileController.to.defaultFullAddress.value,
                              fontSize: screenWidth * 0.030,
                              color: AppColors.textGrey,
                              fontWeight: FontWeight.w400,
                            ),
                          ],
                        ),
                ),
                SizedBox(height: screenHeight * 0.02),
                CommonText(
                  "Choose Pickup Slot",
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
                SizedBox(height: 10),
                GestureDetector(
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate:
                          SellGadgetsController.to.selectedPickupDate.value,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                    );
                    if (picked != null) {
                      SellGadgetsController.to.selectedPickupDate.value =
                          picked;
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15.0,
                      vertical: 20.0,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.containerBgGreyColor,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(
                        color: AppColors.textGrey.withAlpha(40),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Obx(
                          () => CommonText(
                            DateFormat('EEEE, MMM d, yyyy').format(
                              SellGadgetsController.to.selectedPickupDate.value,
                            ),
                            fontSize: screenHeight * 0.018,
                            color: AppColors.blackColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Icon(
                          Icons.calendar_today,
                          color: AppColors.primaryColor,
                          size: 28,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                CommonText(
                  "Choose Time Slot",
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
                SizedBox(height: screenHeight * 0.02),
                Obx(
                  () => Row(
                    children: SellGadgetsController.to.timeSlots
                        .asMap()
                        .entries
                        .map((entry) {
                          int index = entry.key;
                          String slot = entry.value;
                          bool isSelected =
                              SellGadgetsController
                                  .to
                                  .selectedTimeSlotIndex
                                  .value ==
                              index;

                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.0,
                              ),
                              child: GestureDetector(
                                onTap: () {
                                  SellGadgetsController
                                          .to
                                          .selectedTimeSlotIndex
                                          .value =
                                      index;
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryColor
                                        : AppColors.containerBgGreyColor,
                                    borderRadius: BorderRadius.circular(8.0),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryColor
                                          : AppColors.textGrey.withAlpha(40),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10.0,
                                      vertical: 10.0,
                                    ),
                                    child: CommonText(
                                      slot,
                                      fontSize: screenHeight * 0.014,
                                      color: isSelected
                                          ? AppColors.whiteColor
                                          : AppColors.blackColor,
                                      fontWeight: FontWeight.w500,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),
                CommonButton(
                  onPressed: () async {
                    if (SellGadgetsController.to.selectedTimeSlotIndex.value ==
                        -1) {
                      Get.snackbar("Error", "Please select a time slot");
                      return;
                    }
                    await SellGadgetsController.to.rescheduleOrder(
                      orderId.toString(),
                    );
                  },
                  text: "Update",
                  textStyle: TextStyle(fontSize: screenWidth * 0.04),
                  color: AppColors.primaryColor,
                  foregroundColor: AppColors.whiteColor,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<dynamic> showViewSummarySheet(BuildContext context, String orderId) {
  // Trigger data fetch immediately
  SellGadgetsController.to.viewSummary(orderId);

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true, // Allows full height control
    enableDrag: true, // Smooth drag to dismiss
    backgroundColor: Colors.transparent, // Important for custom styling
    barrierColor: Colors.black.withValues(alpha: 0.5), // Nice dim background
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(28),
      ), // Softer radius
    ),
    builder: (BuildContext context) {
      return Obx(() {
        final controller = SellGadgetsController.to;
        final summary = controller.viewSummaryResponseModel.summary;

        // Loading state
        if (controller.isLoading.value) {
          return Container(
            height: 300,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: const Center(child: CommonLoader()),
          );
        }

        // No data state
        if (summary == null || summary.isEmpty) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                const Icon(Icons.info_outline, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const CommonText(
                  "No summary data available",
                  fontSize: 18,
                  color: Colors.grey,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        }

        final firstSummary = summary.first;
        final qaDetails = firstSummary.qaDetails ?? [];
        final yesDetails = firstSummary.yesQuestionDetails?.firstOrNull;

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Modern drag handle (thicker & shorter)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 48,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),

              // Close button (top-right corner)
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: IconButton(
                    icon: const Icon(CupertinoIcons.xmark_seal, size: 28),
                    color: Colors.grey[700],
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              // Main content with smooth scroll
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(), // nice bounce effect
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      const CommonText(
                        "Screening Questions",
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blackColor,
                      ),
                      const SizedBox(height: 20),

                      // QA List
                      if (qaDetails.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: CommonText(
                              "No screening questions answered",
                              fontSize: 15,
                              color: Colors.grey,
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: qaDetails.length,
                          itemBuilder: (context, index) {
                            final item = qaDetails[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryColor.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: CommonText(
                                      (item.originalAnswer ?? 'N/A')
                                          .toUpperCase(),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: CommonText(
                                      item.questionName ?? 'N/A',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 16),
                        ),

                      const SizedBox(height: 32),

                      // Yes Details Section
                      const CommonText(
                        "Screen / Warranty Details",
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blackColor,
                      ),
                      const SizedBox(height: 16),

                      _buildYesDetails(yesDetails),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      });
    },
  );
}

// Extracted helper method for better readability & null safety
Widget _buildYesDetails(YesQuestionDetail? yesDetails) {
  if (yesDetails == null ||
      yesDetails.fieldsProcessed == null ||
      yesDetails.fieldsProcessed!.isEmpty) {
    return const CommonText(
      "No additional screen details",
      fontSize: 14,
      color: Colors.grey,
    );
  }

  final List<String> selectedValues = [];
  final List<String> warrantyData = [];

  for (final field in yesDetails.fieldsProcessed!) {
    if (field.selectedValues != null && field.selectedValues!.isNotEmpty) {
      selectedValues.addAll(field.selectedValues!);
    }
    if (field.warranty != null && field.warranty!.isNotEmpty) {
      warrantyData.addAll(field.warranty!);
    }
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Selected values
      if (selectedValues.isNotEmpty) ...[
        ...selectedValues.map(
          (value) => Padding(
            padding: const EdgeInsets.only(left: 20, bottom: 8),
            child: CommonText(
              "• $value",
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],

      // Warranty section
      if (warrantyData.isNotEmpty) ...[
        CommonText(
          "Warranty",
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.blackColor.withValues(alpha: 0.7),
        ),
        const SizedBox(height: 12),
        ...warrantyData.map(
          (item) => Padding(
            padding: const EdgeInsets.only(left: 20, bottom: 8),
            child: CommonText(
              "• $item",
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
            ),
          ),
        ),
      ],

      if (selectedValues.isEmpty && warrantyData.isEmpty)
        const CommonText(
          "No warranty or selected details available",
          fontSize: 14,
          color: Colors.grey,
        ),
    ],
  );
}

Future<dynamic> cancelOrder(BuildContext context, dynamic orderId) async {
  // Fetch reasons first
  await HistoryController.to.getCancelReason();

  // Get reasons safely
  final reasons = HistoryController.to.cancelResponseModel.data ?? [];

  if (reasons.isEmpty) {
    Get.snackbar("Error", "No cancellation reasons available.");
    return;
  }
  if (!context.mounted) return;

  // Local controller for feedback (you can also move this to HistoryController if preferred)

  return showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          String? selectedReasonId;

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CommonText(
                      "Cancel Order",
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.blackColor,
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(CupertinoIcons.xmark_seal, size: 28),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  "Select a Cancellation Reason",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),

                const SizedBox(height: 8),

                // Reason Dropdown
                DropdownButtonFormField<String>(
                  initialValue: selectedReasonId,
                  hint: const Text("Choose a reason"),
                  isExpanded: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.primaryColor.withAlpha(40),
                        width: 1,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                  ),
                  items: reasons.map((item) {
                    return DropdownMenuItem<String>(
                      value: item.id?.toString() ?? '',
                      child: Text(item.reason ?? ''),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setModalState(() {
                      selectedReasonId = newValue;

                      final selectedItem = reasons.firstWhere(
                        (item) => item.id?.toString() == newValue,
                        // safe fallback
                      );
                      HistoryController.to.cancelReason.text =
                          selectedItem.reason ?? '';
                    });
                  },
                ),

                const SizedBox(height: 20),

                // Feedback Label
                const CommonText(
                  "Feedback (optional)",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),

                const SizedBox(height: 8),

                // Feedback TextField (multi-line)
                TextField(
                  controller: HistoryController.to.feedbackController,
                  maxLines: 5,
                  minLines: 3,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: "Enter your feedback here...",
                    filled: true,
                    fillColor: AppColors.containerBgGreyColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.primaryColor,
                        width: 1,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Submit button
                SizedBox(
                  width: double.infinity,
                  child: CommonButton(
                    onPressed: () {
                      if (HistoryController.to.cancelReason.text.isEmpty) {
                        Get.snackbar(
                          "Error",
                          "Please select a cancellation reason",
                        );
                        return;
                      }
                      HistoryController.to.feedBack();
                      HistoryController.to.cancelOrder(orderId.toString());

                      Get.back();
                    },
                    text: "Cancel Order",
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    color: AppColors.primaryColor,
                    foregroundColor: AppColors.whiteColor,
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          );
        },
      );
    },
  );
}
