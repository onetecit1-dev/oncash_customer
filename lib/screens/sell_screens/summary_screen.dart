import 'package:oncash_customer/screens/auth_screens/login.dart';
import 'package:oncash_customer/screens/history_screens/controller/history_controller.dart';
import 'package:oncash_customer/utils/common_import.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  bool _isLoggedIn = SessionStorage.isLoggedIn;
  bool _hasShownLoginSheet = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isLoggedIn && !_hasShownLoginSheet) {
        _hasShownLoginSheet = true;
        _showLoginBottomSheet();
      }
    });
  }

  void _showLoginBottomSheet() {
    Get.bottomSheet(
      LoginOtpBottomSheet(
        onLoginSuccess: () {
          setState(() {
            _isLoggedIn = true;
          });
        },
        isDismissible: false,
      ),
      isDismissible: false,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
    );
  }

  /// Back goes to the variant page that's already in the stack. Opening a new
  /// one (as before) made Back bounce between this page and the variant page.
  void _goBackToVariant() {
    var found = false;
    Get.until((route) {
      if (route.settings.name == '/sell_variant') {
        found = true;
        return true;
      }
      return route.isFirst;
    });
    if (!found) Get.toNamed('/sell_variant');
  }

  void _onReEvaluate() {
    appLog("Re-evaluate tapped");
    SellGadgetsController.to.getModelVariant(
      SellGadgetsController.to.selectedModelId.value,
    );
    Get.offNamed('/sell_model_or_series');
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) _goBackToVariant();
      },
      child: Obx(() {
        final controller = SellGadgetsController.to;
        final hasPromo = controller.isApplyingPromoCode.value;

        // We show login sheet only once → handled in initState
        return Scaffold(
          appBar: CommonAppBar(
            title: "Sell Now",
            centerTitle: true,
            leadingIcon: IconButton(
              onPressed: _goBackToVariant,
              icon: const Icon(Icons.chevron_left),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Price Summary Card ───────────────────────────────────────
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(16),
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
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CommonText(
                          "Final Price Summary",
                          fontSize: screenHeight * 0.020,
                          color: AppColors.blackColor,
                          fontWeight: FontWeight.w500,
                        ),
                        const SizedBox(height: 16),
                        CustomNetworkImage(
                          imageUrl: controller.deviceUrl.value,
                          height: screenWidth * 0.30,
                          fit: BoxFit.cover,
                          placeholder: Icon(
                            Icons.devices,
                            size: 50,
                            color: AppColors.lightGreyColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        CommonText(
                          controller.deviceName.value,
                          fontSize: screenHeight * 0.015,
                          color: AppColors.blackColor,
                          fontWeight: FontWeight.w500,
                        ),
                        if (controller.selectedCapacityValue.value
                            .trim()
                            .isNotEmpty) ...[
                          const SizedBox(height: 4),
                          CommonText(
                            "Storage: ${SellGadgetsController.formatStorage(controller.selectedCapacityValue.value)}",
                            fontSize: screenHeight * 0.014,
                            color: AppColors.textGrey,
                          ),
                        ],
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: CommonText(
                            "Instant Cash Offer",
                            fontSize: screenHeight * 0.012,
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 20),
                        CommonText(
                          "YOUR FINAL PRICE",
                          fontSize: screenHeight * 0.013,
                          color: AppColors.textGrey,
                          fontWeight: FontWeight.w400,
                        ),
                        const SizedBox(height: 4),
                        CommonText(
                          _isLoggedIn
                              ? formatRupees(
                                  controller
                                      .summaryResponseModel
                                      .data
                                      ?.finalPrice,
                                )
                              : "XXXXXX",
                          fontSize: screenHeight * 0.028,
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                        const Divider(
                          color: AppColors.primaryColor,
                          thickness: 1.4,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.lightRed,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'asset/images/trophy.png',
                                    height: 15,
                                    color: AppColors.whiteColor,
                                  ),
                                  const SizedBox(width: 6),
                                  CommonText(
                                    "BEST PRICE GUARANTEED",
                                    fontSize: screenHeight * 0.009,
                                    color: AppColors.whiteColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: _onReEvaluate,
                              behavior: HitTestBehavior.opaque,
                              child: Row(
                                children: [
                                  Image.asset(
                                    'asset/images/restart.png',
                                    height: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  CommonText(
                                    "Re-evaluate",
                                    fontSize: screenHeight * 0.016,
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Promo Code (only for logged-in users) ─────────────────────
                if (_isLoggedIn) ...[
                  DottedBorder(
                    borderType: BorderType.RRect,
                    radius: const Radius.circular(16),
                    dashPattern: const [10, 3],
                    strokeWidth: 1.2,
                    color: AppColors.blackColor.withValues(alpha: 0.5),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        color: const Color(0xFFF6F7FF),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const CommonText(
                              "Apply Promo Code",
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: controller.promoController,
                              decoration: InputDecoration(
                                hintText: 'Have a promo code?',
                                hintStyle: TextStyle(
                                  color: AppColors.textGrey,
                                  fontSize: 14,
                                ),
                                prefixIcon: Icon(
                                  Icons.local_offer,
                                  color: AppColors.primaryColor,
                                ),
                                suffixIcon: controller.isLoading.value
                                    ? const CommonLoader()
                                    : InkWell(
                                        onTap: () {
                                          final code = controller
                                              .promoController
                                              .text
                                              .trim();

                                          // Hide keyboard on tap
                                          FocusScope.of(context).unfocus();

                                          if (code.isNotEmpty) {
                                            controller.applyPromoCode(
                                              code,
                                              controller
                                                      .summaryResponseModel
                                                      .data
                                                      ?.finalPrice
                                                      ?.toString() ??
                                                  controller
                                                      .summaryResponseModel
                                                      .data
                                                      ?.basePrice
                                                      ?.toString() ??
                                                  '0',
                                            );
                                          } else {
                                            Get.snackbar(
                                              "Error",
                                              "Please enter a promo code",
                                            );
                                          }
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            right: 16,
                                            top: 12,
                                          ),
                                          child: CommonText(
                                            "Apply",
                                            color: AppColors.primaryColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: AppColors.textGrey.withAlpha(40),
                                  ),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: AppColors.primaryColor.withAlpha(40),
                                  ),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: AppColors.textGrey.withAlpha(40),
                                  ),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // ── Price Breakdown ───────────────────────────────────────────
                CommonText(
                  "PRICE BREAKDOWN",
                  fontWeight: FontWeight.w600,
                  color: AppColors.blackColor,
                  fontSize: screenWidth * 0.045,
                ),
                const SizedBox(height: 16),

                buildPriceRow(
                  screenWidth,
                  "Device Value",
                  formatRupees(
                    controller.summaryResponseModel.data?.finalPrice,
                  ),
                ),
                buildPriceRow(screenWidth, "Pickup Charges", "₹0"),
                buildPriceRow(
                  screenWidth,
                  "Promotional Offer",
                  hasPromo
                      ? "- ${formatRupees(controller.promotionalOffer.value)}"
                      : "₹0",
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CommonText(
                      "TOTAL AMOUNT",
                      fontWeight: FontWeight.w700,
                      fontSize: screenWidth * 0.038,
                    ),
                    CommonText(
                      hasPromo
                          ? formatRupees(
                              controller.promotionalTotalAmount.value,
                            )
                          : formatRupees(
                              controller.summaryResponseModel.data?.finalPrice,
                            ),
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                      fontSize: screenWidth * 0.042,
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // ── SELL NOW Button ───────────────────────────────────────────
                CommonButton(
                  onPressed: () {
                    if (_isLoggedIn) {
                      if (HistoryController.to.isOrderExist.value == false) {
                        Get.toNamed('/complete_order');
                      } else {
                        Get.toNamed('/success_screen');
                      }
                    } else {
                      _showLoginBottomSheet();
                    }
                  },
                  text: "SELL NOW",
                  icon: const Icon(
                    Icons.shopping_cart,
                    color: AppColors.whiteColor,
                    size: 24,
                  ),
                  textStyle: TextStyle(fontSize: screenWidth * 0.042),
                  color: AppColors.primaryColor,
                  foregroundColor: AppColors.whiteColor,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget buildPriceRow(double screenWidth, String title, String price) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CommonText(
              title,
              fontWeight: FontWeight.w500,
              color: AppColors.blackColor.withValues(alpha: 0.7),
              fontSize: screenWidth * 0.036,
            ),
            CommonText(
              price,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
              fontSize: screenWidth * 0.04,
            ),
          ],
        ),
        const Divider(color: AppColors.textGrey, thickness: 0.5),
        const SizedBox(height: 8),
      ],
    );
  }
}
