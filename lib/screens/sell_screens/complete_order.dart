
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
    // TODO: implement initState
    super.initState();
    if(SessionStorage.isLoggedIn == true){
     ProfileController.to.getAddress();
    }
  }
  @override
  Widget build(BuildContext context) {
    final controller = SellGadgetsController.to;
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Obx(()=>
      Scaffold(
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
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(10.0),
                    boxShadow: [
                      BoxShadow(
                        offset: const Offset(0, 4),
                        blurRadius: 12,
                        spreadRadius: 0,
                        color: Colors.black.withOpacity(0.1),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0,vertical: 12.0),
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
                        SizedBox(width: screenWidth * 0.002,),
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
                                  "Instant Cash offer",
                                  fontSize: screenHeight * 0.012,
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(height: 5),
                            CommonText(
                              widget.fromCartPrice != null && widget.fromCartPrice!.isNotEmpty?
                              SellGadgetsController.to.isApplyingPromoCode.value == true ?
                                  "₹${int.parse(controller.promotionalTotalAmount.value.toStringAsFixed(0))}" :
                              "₹${SellGadgetsController.to.summaryResponseModel.data?.finalPrice?.toStringAsFixed(0) ?? '0'}" :
                              "₹${SellGadgetsController.to.finalPrice.value}",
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
                        "MANAGE ADDRESS",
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
                          ProfileController.to.userName.value,
                          fontWeight: FontWeight.w500,
                          color: AppColors.blackColor,
                          fontSize: screenHeight * 0.02,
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
                      initialDate: controller.selectedPickupDate.value,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                    );
                    if (picked != null) {
                      controller.selectedPickupDate.value = picked;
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
                        color: AppColors.primaryColor,

                      )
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
                CommonText(
                  "Choose Time Slot",
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
                SizedBox(height: screenHeight * 0.02),
                Obx(
                      () => Row(
                    children: SellGadgetsController.to.timeSlots.asMap().entries.map((entry) {
                      int index = entry.key;
                      String slot = entry.value;
                      bool isSelected =
                          controller.selectedTimeSlotIndex.value == index;

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6.0),
                          child: GestureDetector(
                            onTap: () {
                              controller.selectedTimeSlotIndex.value = index;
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
                                )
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
                    }).toList(),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),

                CommonText(
                  "Choose Payment Method",
                  fontSize: screenHeight * 0.018,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                ),
                const SizedBox(height: 12),

                Obx(() {
                  final payments = controller.paymentMethods;

                  // Auto-fetch (keep your logic)
                  if (payments.isEmpty && !controller.isLoading.value && !controller.hasFetchedPayment.value) {
                    controller.hasFetchedPayment.value = true;
                    controller.fetchPayment();
                  }

                  if (controller.isLoading.value) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: CommonLoader(),
                    );
                  }

                  // Default to cash if invalid
                  final validMethods = ['cash', 'upi', 'bank'];
                  if (!validMethods.contains(controller.selectedPaymentMethodId.value)) {
                    controller.selectedPaymentMethodId.value = 'cash';
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Dropdown for selecting method ──
                      DropdownButtonFormField<String>(
                        value: controller.selectedPaymentMethodId.value,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: "",
                          filled: true,
                          fillColor: AppColors.whiteColor,

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
                          ),

                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
                          ),

                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
                          ),

                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.red, width: 1.5),
                          ),

                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.red, width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'cash', child: Text('Cash on Pickup')),
                          DropdownMenuItem(value: 'upi',  child: Text('UPI Transfer')),
                          DropdownMenuItem(value: 'bank', child: Text('Bank Transfer (Net Banking)')),
                        ],
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            controller.selectedPaymentMethodId.value = newValue;

                            if (newValue != 'upi') {
                              controller.upiTextController?.clear();
                            }
                            if (newValue != 'bank') {
                              controller.accHolderTextController?.clear();
                              controller.bankNameTextController?.clear();
                              controller.accNoTextController?.clear();
                              controller.ifscTextController?.clear();
                            }
                          }
                        },
                      ),
                      const SizedBox(height: 24),
                      // ── Conditional fields based on selected method ──
                      Obx(() {
                        final method = controller.selectedPaymentMethodId.value;

                        if (method == 'upi') {
                          return TextField(
                            controller: controller.upiTextController,
                            decoration: InputDecoration(
                              labelText: "UPI ID",
                              hintText: "example@okaxis / yourname@ybl",
                              filled: true,
                              fillColor: AppColors.whiteColor,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            keyboardType: TextInputType.emailAddress, // good for UPI IDs
                            textInputAction: TextInputAction.done,
                          );
                        }
                        else if (method == 'bank') {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: controller.accHolderTextController,
                                decoration: const InputDecoration(
                                  labelText: "Account Holder Name",
                                  filled: true,
                                  fillColor: AppColors.whiteColor,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: controller.bankNameTextController,
                                decoration: const InputDecoration(
                                  labelText: "Bank Name",
                                  filled: true,
                                  fillColor: AppColors.whiteColor,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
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
                                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: controller.ifscTextController,
                                textCapitalization: TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  labelText: "IFSC Code",
                                  hintText: "SBIN0001234",
                                  filled: true,
                                  fillColor: AppColors.whiteColor,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                                ),
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink(); // nothing for cash
                      }),
                    ],
                  );
                }),
                SizedBox(height: screenHeight * 0.04),

                // Book Pickup Button with validation
                CommonButton(
                  onPressed: () async {
                    if (controller.selectedTimeSlotIndex.value == -1) {
                      Get.snackbar("Error", "Please select a time slot");
                      return;
                    }

                    if (controller.selectedPaymentMethodId.value == 'new_upi' &&
                        controller.enteredUpiId.value.isEmpty) {
                      Get.snackbar("Error", "Please enter UPI ID");
                      return;
                    }

                    if (controller.selectedPaymentMethodId.value == 'new_bank') {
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

  // Helper widget for consistent payment tiles
  Widget _buildPaymentTile({
    required String title,
    String subtitle = '',
    required bool isSelected,
    bool isDefault = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.containerBgGreyColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.primaryColor : Colors.transparent,
          width: isSelected ? 2.5 : 0,
        ),
        boxShadow: isSelected
            ? [BoxShadow(color: AppColors.primaryColor.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: AppColors.primaryColor,
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CommonText(
                      title,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.blackColor,
                    ),
                    if (isDefault == true)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: CommonText(
                          "Default",
                          color: AppColors.primaryColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  CommonText(
                    subtitle,
                    fontSize: 14.5,
                    color: AppColors.textGrey,
                    fontWeight: FontWeight.w400,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper for text fields
  Widget _buildTextField({
    required String label,
    String hint = '',
    TextInputType keyboardType = TextInputType.text,
    required Function(String) onChanged,
  }) {
    return TextField(
      onChanged: onChanged,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.whiteColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.textGrey.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.textGrey.withOpacity(0.3)),
        ),
      ),
    );
  }
}