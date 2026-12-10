import 'package:oncash_customer/utils/common_import.dart';
import 'package:intl/intl.dart';

class CompleteOrder extends StatefulWidget {
  final String? fromCartPrice;
  const CompleteOrder({super.key, this.fromCartPrice});

  @override
  State<CompleteOrder> createState() => _CompleteOrderState();
}

class _CompleteOrderState extends State<CompleteOrder> {
  @override
  void initState() {
    super.initState();
    if (SessionStorage.isLoggedIn == true) {
      ProfileController.to.getAddress();
    }

    // Auto select first time slot, and default to cash if no valid payment
    // method is selected (the sell flow reset clears it).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _selectFirstTimeSlot();
      final payment = SellGadgetsController.to.selectedPaymentMethodId;
      if (_validPaymentValue(payment.value) == null) payment.value = 'cash';
    });
  }

  static const _paymentValues = {'cash', 'upi', 'bank'};

  /// The dropdown asserts if its value isn't one of its items.
  String? _validPaymentValue(String value) =>
      _paymentValues.contains(value) ? value : null;

  void _selectFirstTimeSlot() {
    SellGadgetsController.to.ensureValidTimeSlot();
  }

  @override
  Widget build(BuildContext context) {
    final controller = SellGadgetsController.to;
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Obx(
      () => Scaffold(
        appBar: CommonAppBar(
          title: "Complete Order",
          centerTitle: true,
          leadingIcon: Icon(Icons.chevron_left),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Device Card
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(10.0),
                    boxShadow: [
                      BoxShadow(
                        offset: const Offset(0, 4),
                        blurRadius: 12,
                        spreadRadius: 0,
                        color: Colors.black.withValues(alpha: 0.1),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10.0,
                      vertical: 12.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        CustomNetworkImage(
                          imageUrl: SellGadgetsController.to.deviceUrl.value,
                          height: 150,
                          placeholder: Icon(
                            Icons.devices,
                            size: 50,
                            color: AppColors.lightGreyColor,
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.002),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CommonText(
                              SellGadgetsController.to.deviceName.value,
                              fontSize: screenHeight * 0.018,
                              color: AppColors.blackColor,
                              fontWeight: FontWeight.w500,
                            ),
                            SizedBox(height: 5),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withAlpha(50),
                                borderRadius: BorderRadius.circular(20.0),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: CommonText(
                                  "Instant Cash Offer",
                                  fontSize: screenHeight * 0.012,
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(height: 5),
                            CommonText(
                              widget.fromCartPrice != null &&
                                      widget.fromCartPrice!.isNotEmpty
                                  ? SellGadgetsController
                                                .to
                                                .isApplyingPromoCode
                                                .value ==
                                            true
                                        ? formatRupees(
                                            controller
                                                .promotionalTotalAmount
                                                .value,
                                          )
                                        : formatRupees(
                                            SellGadgetsController
                                                .to
                                                .summaryResponseModel
                                                .data
                                                ?.finalPrice,
                                          )
                                  : formatRupees(
                                      SellGadgetsController.to.finalPrice.value,
                                    ),
                              fontSize: screenHeight * 0.025,
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.02),

                // Pickup Address Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CommonText(
                      "Pickup Address",
                      fontSize: screenHeight * 0.018,
                      fontWeight: FontWeight.w600,
                      color: AppColors.blackColor,
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Get.to(() => ManageAddress());
                      },
                      icon: Icon(
                        Icons.edit,
                        size: 20,
                        color: AppColors.primaryColor,
                      ),
                      label: CommonText(
                        "Manage Address",
                        fontSize: screenHeight * 0.015,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5),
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
                    child: ProfileController.to.isLoading.value == true
                        ? CommonLoader()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CommonText(
                                ProfileController.to.userName.value
                                        .trim()
                                        .isNotEmpty
                                    ? ProfileController.to.userName.value
                                    : (SessionStorage.name?.trim().isNotEmpty ??
                                          false)
                                    ? SessionStorage.name!
                                    : "User",
                                fontWeight: FontWeight.w500,
                                color: AppColors.blackColor,
                                fontSize: screenHeight * 0.02,
                              ),
                              CommonText(
                                "+91 ${ProfileController.to.phoneNumber.value.trim().isNotEmpty
                                    ? ProfileController.to.phoneNumber.value
                                    : (SessionStorage.phone?.trim().isNotEmpty ?? false)
                                    ? SessionStorage.phone
                                    : ""}",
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
                ),

                SizedBox(height: screenHeight * 0.02),

                // Choose Pickup Date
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
                      initialDate: controller.selectedPickupDate.value,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                    );
                    if (picked != null) {
                      controller.selectedPickupDate.value = picked;
                      controller.selectedTimeSlotIndex.value =
                          -1; // Reset time slot
                      _selectFirstTimeSlot(); // Auto select first slot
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
                      border: Border.all(color: AppColors.primaryColor),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Obx(
                          () => CommonText(
                            DateFormat(
                              'EEEE, MMM d, yyyy',
                            ).format(controller.selectedPickupDate.value),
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

                // Choose Time Slot
                CommonText(
                  "Choose Time Slot",
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
                SizedBox(height: screenHeight * 0.02),

                Obx(() {
                  if (controller.timeSlots.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("No time slots available"),
                      ),
                    );
                  }

                  // Keep the selection on a slot that hasn't passed yet.
                  // Reading the date here also rebuilds when it changes.
                  controller.selectedPickupDate.value;
                  if (!controller.isSlotAvailable(
                    controller.selectedTimeSlotIndex.value,
                  )) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      controller.ensureValidTimeSlot();
                    });
                  }

                  return Row(
                    children: SellGadgetsController.to.timeSlots
                        .asMap()
                        .entries
                        .map((entry) {
                          int index = entry.key;
                          String slot = entry.value;
                          bool isSelected =
                              controller.selectedTimeSlotIndex.value == index;
                          final bool isAvailable = controller.isSlotAvailable(
                            index,
                          );

                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.0,
                              ),
                              child: GestureDetector(
                                onTap: () {
                                  if (!isAvailable) {
                                    Get.snackbar(
                                      "Slot Unavailable",
                                      "This time slot has already passed. Please pick a later slot or another day.",
                                    );
                                    return;
                                  }
                                  controller.selectedTimeSlotIndex.value =
                                      index;
                                },
                                child: Opacity(
                                  opacity: isAvailable ? 1 : 0.4,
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
                            ),
                          );
                        })
                        .toList(),
                  );
                }),

                SizedBox(height: screenHeight * 0.02),

                // Payment Method Section
                CommonText(
                  "Choose Payment Method",
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
                const SizedBox(height: 12),

                Obx(() {
                  final payments = controller.paymentMethods;

                  if (payments.isEmpty &&
                      !controller.isLoading.value &&
                      !controller.hasFetchedPayment.value) {
                    controller.hasFetchedPayment.value = true;
                    controller.fetchPayment();
                  }

                  if (controller.isLoading.value) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: CommonLoader(),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        // Rebuild when the selection changes from outside
                        // (e.g. after payment methods load).
                        key: ValueKey(controller.selectedPaymentMethodId.value),
                        initialValue: _validPaymentValue(
                          controller.selectedPaymentMethodId.value,
                        ),
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: "",
                          filled: true,
                          fillColor: AppColors.whiteColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: AppColors.primaryColor,
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: AppColors.primaryColor,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: AppColors.primaryColor,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'cash',
                            child: Text('Cash on Pickup'),
                          ),
                          DropdownMenuItem(
                            value: 'upi',
                            child: Text('UPI Transfer'),
                          ),
                          DropdownMenuItem(
                            value: 'bank',
                            child: Text('Bank Transfer (Net Banking)'),
                          ),
                        ],
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            controller.selectedPaymentMethodId.value = newValue;

                            if (newValue != 'upi') {
                              controller.upiTextController.clear();
                            }
                            if (newValue != 'bank') {
                              controller.accHolderTextController.clear();
                              controller.bankNameTextController.clear();
                              controller.accNoTextController.clear();
                              controller.ifscTextController.clear();
                            }
                          }
                        },
                      ),
                      const SizedBox(height: 24),

                      // Conditional Fields
                      Obx(() {
                        final method = controller.selectedPaymentMethodId.value;

                        if (method == 'upi') {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: controller.upiTextController,
                                decoration: InputDecoration(
                                  labelText: "UPI ID",
                                  hintText: "example@okaxis",
                                  filled: true,
                                  fillColor: AppColors.whiteColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.done,
                                onChanged: (value) {},
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "Example: rahul@oksbi, priya@ybl, john@paytm",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          );
                        } else if (method == 'bank') {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: controller.accHolderTextController,
                                decoration: const InputDecoration(
                                  labelText: "Account Holder Name",
                                  filled: true,
                                  fillColor: AppColors.whiteColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: controller.bankNameTextController,
                                decoration: const InputDecoration(
                                  labelText: "Bank Name",
                                  filled: true,
                                  fillColor: AppColors.whiteColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: controller.accNoTextController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: "Account Number",
                                  filled: true,
                                  fillColor: AppColors.whiteColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: controller.ifscTextController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  labelText: "IFSC Code",
                                  hintText: "SBIN0001234",
                                  filled: true,
                                  fillColor: AppColors.whiteColor,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      }),
                    ],
                  );
                }),

                SizedBox(height: screenHeight * 0.04),

                // Book Pickup Button
                CommonButton(
                  onPressed: () async {
                    final controller = SellGadgetsController.to;

                    // Time Slot Validation
                    if (!controller.isSlotAvailable(
                      controller.selectedTimeSlotIndex.value,
                    )) {
                      Get.snackbar(
                        "Error",
                        "Please select a time slot that hasn't passed yet",
                      );
                      return;
                    }

                    // UPI Validation (e.g. name@okaxis)
                    if (controller.selectedPaymentMethodId.value == 'upi') {
                      final upiId = controller.upiTextController.text.trim();
                      final validUpi = RegExp(
                        r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z]{2,64}$',
                      ).hasMatch(upiId);
                      if (!validUpi) {
                        Get.snackbar("Error", "Please enter a valid UPI ID");
                        return;
                      }
                    }

                    // Bank Validation
                    if (controller.selectedPaymentMethodId.value == 'bank') {
                      if (controller.enteredAccHolder.value.isEmpty ||
                          controller.enteredBankName.value.isEmpty ||
                          controller.enteredAccNo.value.isEmpty ||
                          controller.enteredIfsc.value.isEmpty) {
                        Get.snackbar("Error", "Please fill all bank details");
                        return;
                      }
                    }

                    await controller.bookPickup();
                  },
                  text: "Book Pickup",
                  textStyle: TextStyle(fontSize: screenWidth * 0.04),
                  color: AppColors.primaryColor,
                  foregroundColor: AppColors.whiteColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
