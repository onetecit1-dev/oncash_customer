import 'package:oncash_customer/utils/common_import.dart';

class SellVariant extends StatelessWidget {
  const SellVariant({super.key});

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Obx(() {
      final controller = SellGadgetsController.to;
      final data = controller.variantResponseModel.data;

      if (controller.isLoading.value) {
        return const CommonLoader();
      }

      if (data == null) {
        return const Center(child: CommonText("No variants available"));
      }

      return PopScope(
        canPop: false, // Prevent default back behavior
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          // Go back to the model list instead of leaving the sell flow.
          Get.back();
        },
        child: Scaffold(
          appBar: CommonAppBar(
            title: "Select Your Variant",
            centerTitle: true,
            leadingIcon: const Icon(Icons.chevron_left),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 20.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: double.infinity / 2,
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(16.0),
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
                        horizontal: 20.0,
                        vertical: 20.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: screenHeight * 0.02),
                          CustomNetworkImage(
                            imageUrl: data.modelImg ?? '',
                            height: screenWidth * 0.55,
                            fit: BoxFit.contain,
                            placeholder: const Icon(
                              Icons.devices,
                              size: 50,
                              color: AppColors.lightGreyColor,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          CommonText(
                            data.title ?? '',
                            fontWeight: FontWeight.w600,
                            fontSize: screenWidth * 0.032,
                            color: AppColors.blackColor,
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          SizedBox(height: screenHeight * 0.012),
                          const Align(
                            alignment: Alignment.topLeft,
                            child: CommonText(
                              "Select Storage",
                              textAlign: TextAlign.left,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              color: AppColors.blackColor,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          // GridView rebuilds on selection change (outer Obx tracks related observables)
                          GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: data.capacity?.length ?? 0,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                  childAspectRatio: 2.5,
                                ),
                            itemBuilder: (context, index) {
                              final capacity = data.capacity?[index];
                              final isSelected =
                                  controller.selectedCapacityIndex.value ==
                                  index.toString();

                              return GestureDetector(
                                onTap: () {
                                  controller.selectedCapacityIndex.value = index
                                      .toString();
                                  controller.selectedCapacityValue.value =
                                      capacity?.label ?? "";
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryColor
                                        : AppColors.whiteColor,
                                    borderRadius: BorderRadius.circular(10.0),
                                    boxShadow: [
                                      BoxShadow(
                                        offset: const Offset(0, 1),
                                        blurRadius: 1.0,
                                        spreadRadius: 0,
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryColor
                                          : AppColors.greyColor.withAlpha(40),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Center(
                                      child: CommonText(
                                        SellGadgetsController.formatStorage(
                                          capacity?.label ?? '',
                                        ),
                                        fontSize: screenHeight * 0.015,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.whiteColor
                                            : AppColors.blackColor,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          DottedBorder(
                            borderType: BorderType.RRect,
                            radius: const Radius.circular(16),
                            dashPattern: const [6, 3],
                            strokeWidth: 1.2,
                            color: AppColors.blackColor.withValues(alpha: 0.6),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: double.infinity,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF6F7FF),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0,
                                    vertical: 20.0,
                                  ),
                                  child:
                                      (SellGadgetsController
                                              .to
                                              .variantResponseModel
                                              .data
                                              ?.capacity
                                              ?.isNotEmpty ??
                                          false
                                      ? (SellGadgetsController
                                                        .to
                                                        .selectedCapacityValue
                                                        .value !=
                                                    "" ||
                                                SellGadgetsController
                                                    .to
                                                    .selectedCapacityValue
                                                    .value
                                                    .isNotEmpty)
                                            ? Column(
                                                children: [
                                                  const CommonText(
                                                    "You'll get up to",
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  SizedBox(
                                                    height: screenHeight * 0.01,
                                                  ),
                                                  // Removed nested Obx — outer Obx handles rebuild on selection change
                                                  Builder(
                                                    builder: (_) {
                                                      final String
                                                      selIndexStr = controller
                                                          .selectedCapacityIndex
                                                          .value;
                                                      final int selIndex =
                                                          int.tryParse(
                                                            selIndexStr,
                                                          ) ??
                                                          0;
                                                      final selectedCapacity =
                                                          data.capacity?[selIndex];

                                                      return RichText(
                                                        text: TextSpan(
                                                          children: [
                                                            TextSpan(
                                                              text: "₹",
                                                              style: TextStyle(
                                                                fontSize:
                                                                    screenWidth *
                                                                    0.05,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: AppColors
                                                                    .primaryColor,
                                                              ),
                                                            ),
                                                            TextSpan(
                                                              text: formatAmount(
                                                                selectedCapacity
                                                                    ?.uptoPrice,
                                                              ),
                                                              style: TextStyle(
                                                                fontSize:
                                                                    screenWidth *
                                                                    0.05,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color: AppColors
                                                                    .primaryColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                  SizedBox(
                                                    height: screenHeight * 0.01,
                                                  ),
                                                  CommonButton(
                                                    onPressed: () {
                                                      _proceedToQA();
                                                    },
                                                    color:
                                                        AppColors.primaryColor,
                                                    foregroundColor:
                                                        AppColors.whiteColor,
                                                    child: const CommonText(
                                                      "Get Exact Value",
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Column(
                                                children: [
                                                  const Icon(
                                                    Icons.phone_android_rounded,
                                                  ),
                                                  SizedBox(
                                                    height: screenHeight * 0.01,
                                                  ),
                                                  const CommonText(
                                                    "Select a variant to see price",
                                                  ),
                                                ],
                                              )
                                      : Column(
                                          children: [
                                            SizedBox(
                                              height: screenHeight * 0.01,
                                            ),
                                            Builder(
                                              builder: (_) {
                                                return Column(
                                                  children: [
                                                    const CommonText(
                                                      "You'll get up to",
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                    SizedBox(
                                                      height:
                                                          screenHeight * 0.01,
                                                    ),

                                                    RichText(
                                                      text: TextSpan(
                                                        children: [
                                                          TextSpan(
                                                            text: "₹",
                                                            style: TextStyle(
                                                              fontSize:
                                                                  screenWidth *
                                                                  0.05,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: AppColors
                                                                  .primaryColor,
                                                            ),
                                                          ),
                                                          TextSpan(
                                                            text: formatAmount(
                                                              controller
                                                                  .variantResponseModel
                                                                  .data
                                                                  ?.basePrice,
                                                            ),
                                                            style: TextStyle(
                                                              fontSize:
                                                                  screenWidth *
                                                                  0.05,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color: AppColors
                                                                  .primaryColor,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),

                                                    SizedBox(
                                                      height:
                                                          screenHeight * 0.01,
                                                    ),

                                                    CommonButton(
                                                      onPressed: _proceedToQA,
                                                      color: AppColors
                                                          .primaryColor,
                                                      foregroundColor:
                                                          AppColors.whiteColor,
                                                      child: const CommonText(
                                                        "Get Exact Value",
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ],
                                        )),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.info_rounded,
                            color: AppColors.textBrownColor,
                          ),
                          SizedBox(width: screenWidth * 0.04),
                          Container(
                            constraints: BoxConstraints(
                              maxWidth: screenWidth * 0.70,
                            ),
                            child: CommonText(
                              "Important: The displayed price is the highest possible offer (for excellent condition). Tap the button above to get an exact quote based on your phone's condition.",
                              maxLines: 4,
                              softWrap: true,
                              overflow: TextOverflow.ellipsis,
                              color: AppColors.textBrownColor,
                              fontSize: screenWidth * 0.02,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  void _proceedToQA() {
    final controller = SellGadgetsController.to;
    final selIndexStr = controller.selectedCapacityIndex.value;
    if (selIndexStr.isEmpty) return;

    final selIndex = int.tryParse(selIndexStr) ?? 0;
    final variantData = controller.variantResponseModel.data;
    if (variantData == null) return;

    controller.deviceUrl.value = variantData.modelImg ?? '';
    controller.deviceName.value = variantData.title ?? '';
    controller.capacity.value = variantData.capacity?[selIndex].label ?? '';
    controller.getQA();
  }
}
