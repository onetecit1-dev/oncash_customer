import 'package:oncash_customer/screens/auth_screens/login.dart';
import 'package:oncash_customer/screens/history_screens/controller/history_controller.dart';
import 'package:oncash_customer/screens/home_screens/bottom_nav_bar.dart';
import 'package:oncash_customer/utils/common_import.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final controller = HistoryController.to;

  @override
  void initState() {
    super.initState();
    if (SessionStorage.isLoggedIn == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.clearAllData();

        // === Changed to show Pending by default ===
        controller.isCart.value = false;
        controller.selectedTab.value = HistoryTab.pending;
        controller.selectedTabIndex.value = 0;

        // Load Pending orders initially
        controller.orderList('order', HistoryTab.pending.name);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Back button is handled by the bottom navigation bar.
    return Scaffold(
      appBar: CommonAppBar(
        title: "My Orders",
        centerTitle: true,
        leadingIcon: const Icon(Icons.chevron_left),
      ),
      body: !SessionStorage.isLoggedIn
          ? _buildGuestView()
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Column(
                children: [
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    children: [
                      // Cart Icon
                      Obx(() {
                        final isCartActive = controller.isCart.value;
                        return Stack(
                          children: [
                            GestureDetector(
                              onTap: () {
                                controller.isCart.value = true;
                                controller.orderList('cart', '');
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isCartActive
                                      ? AppColors.primaryColor
                                      : AppColors.whiteColor,
                                  borderRadius: BorderRadius.circular(8.0),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withValues(alpha: 0.5),
                                      spreadRadius: 2,
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                  vertical: 12.0,
                                ),
                                child: Icon(
                                  Icons.shopping_cart,
                                  color: isCartActive
                                      ? AppColors.whiteColor
                                      : AppColors.blackColor,
                                  size: 24,
                                ),
                              ),
                            ),
                            if (controller.cartCount.value > 0)
                              Positioned(
                                right: 2,
                                top: 2,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 12,
                                    minHeight: 12,
                                  ),
                                  child: Center(
                                    child: Text(
                                      controller.cartCount.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      }),
                      const SizedBox(width: 8),

                      // Tabs
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.whiteColor,
                            borderRadius: BorderRadius.circular(8.0),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withValues(alpha: 0.1),
                                spreadRadius: 1,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4.0,
                              vertical: 4.0,
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final tabWidth = constraints.maxWidth / 3;
                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Obx(() {
                                      if (controller.isCart.value) {
                                        return const SizedBox.shrink();
                                      }
                                      final selectedIndex =
                                          controller.selectedTabIndex.value;
                                      return AnimatedPositioned(
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        curve: Curves.easeInOut,
                                        left: selectedIndex * tabWidth,
                                        top: 0,
                                        bottom: 0,
                                        width: tabWidth,
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryColor,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildTab(
                                            title: "Pending",
                                            tab: HistoryTab.pending,
                                            index: 0,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildTab(
                                            title: "Completed",
                                            tab: HistoryTab.completed,
                                            index: 1,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildTab(
                                            title: "Cancelled",
                                            tab: HistoryTab.cancelled,
                                            index: 2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CommonLoader(),
                              SizedBox(height: 16),
                              Text("Loading orders..."),
                            ],
                          ),
                        );
                      }

                      final orders =
                          controller.orderResponseModel.value.data ?? [];

                      if (orders.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 80,
                                color: AppColors.textGrey.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              const SizedBox(height: 20),
                              CommonText(
                                controller.isCart.value
                                    ? "Your Cart Is Empty"
                                    : "No Orders Yet",
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textGrey,
                              ),
                              const SizedBox(height: 8),
                              CommonText(
                                controller.isCart.value
                                    ? "Devices you add to your cart will appear here"
                                    : "Your orders will appear here",
                                fontSize: 14,
                                color: AppColors.textGrey.withValues(
                                  alpha: 0.7,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          if (controller.isCart.value) {
                            controller.orderList('cart', '');
                          } else {
                            controller.orderList(
                              'order',
                              controller.selectedTab.value.name,
                            );
                          }
                        },
                        child: ListView.separated(
                          padding: EdgeInsets.only(bottom: screenHeight * 0.02),
                          itemCount: orders.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final datum = orders[index];
                            final deviceName =
                                "${datum.title ?? ''} ${SellGadgetsController.formatStorage(datum.capacity ?? '')}"
                                    .trim();
                            final displayName = deviceName.isEmpty
                                ? "Unknown Device"
                                : deviceName;
                            final isCart = controller.isCart.value;

                            return Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF13A239),
                                borderRadius: BorderRadius.circular(16.0),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.whiteColor,
                                      borderRadius: BorderRadius.circular(16.0),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            child: CustomNetworkImage(
                                              imageUrl:
                                                  datum.modelImg ??
                                                  'https://www.oncash.in/media/customer-app/category/phone.png',
                                              height: 100,
                                              width: 100,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          SizedBox(width: screenWidth * 0.02),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CommonText(
                                                  displayName,
                                                  fontSize: screenWidth * 0.039,
                                                  fontWeight: FontWeight.w500,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 6),
                                                CommonText(
                                                  "ID ${datum.orderId ?? ''}",
                                                  fontSize: screenWidth * 0.036,
                                                  color: AppColors.primaryColor,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                                const SizedBox(height: 6),
                                                CommonText(
                                                  formatRupees(datum.price),
                                                  fontSize: 18,
                                                  color: AppColors.primaryColor,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                if (controller
                                                        .selectedTab
                                                        .value ==
                                                    HistoryTab.cancelled)
                                                  Align(
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: CommonText(
                                                      "Cancelled",
                                                      color: AppColors.red,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (controller.selectedTab.value !=
                                      HistoryTab.cancelled)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0,
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          if (!isCart &&
                                              controller.selectedTab.value !=
                                                  HistoryTab.completed) ...[
                                            Expanded(
                                              child: _actionButton(
                                                text: "Re-evaluate",
                                                icon:
                                                    'asset/images/restart.png',
                                                onTap: () {
                                                  SellGadgetsController
                                                          .to
                                                          .partialOrderId
                                                          .value =
                                                      int.tryParse(
                                                        datum.partialOrderId
                                                            .toString(),
                                                      ) ??
                                                      0;
                                                  HistoryController
                                                          .to
                                                          .isOrderExist
                                                          .value =
                                                      datum.isExist == "yes"
                                                      ? true
                                                      : false;

                                                  SellGadgetsController.to
                                                      .getModelVariant(
                                                        datum
                                                                .itemName
                                                                ?.modelId ??
                                                            0,
                                                      );
                                                },
                                              ),
                                            ),
                                            Container(
                                              width: 1,
                                              height: 35,
                                              color: Colors.white.withValues(
                                                alpha: 0.3,
                                              ),
                                            ),
                                          ],
                                          Expanded(
                                            child: _actionButton(
                                              text: isCart
                                                  ? "Checkout"
                                                  : "View Details",
                                              onTap: () {
                                                if (isCart) {
                                                  SellGadgetsController
                                                          .to
                                                          .deviceName
                                                          .value =
                                                      datum.title ?? '';
                                                  SellGadgetsController
                                                          .to
                                                          .deviceUrl
                                                          .value =
                                                      datum.modelImg ?? '';
                                                  SellGadgetsController
                                                          .to
                                                          .finalPrice
                                                          .value =
                                                      datum.price ?? "";
                                                  SellGadgetsController
                                                          .to
                                                          .selectedModelId
                                                          .value =
                                                      int.tryParse(
                                                        datum.itemName?.modelId
                                                                .toString() ??
                                                            '0',
                                                      ) ??
                                                      0;
                                                  SellGadgetsController
                                                          .to
                                                          .partialOrderId
                                                          .value =
                                                      int.tryParse(
                                                        datum.partialOrderId
                                                            .toString(),
                                                      ) ??
                                                      0;
                                                  SellGadgetsController
                                                      .to
                                                      .orderId
                                                      .value = datum.orderId
                                                      .toString();
                                                  Get.toNamed(
                                                    '/complete_order',
                                                  );
                                                } else {
                                                  controller.orderDetail(
                                                    datum.orderId ?? '',
                                                  );
                                                }
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _actionButton({
    required String text,
    String? icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Image.asset(icon, height: 20, color: AppColors.whiteColor),
              const SizedBox(width: 8),
            ],
            CommonText(
              text,
              fontSize: MediaQuery.of(context).size.width * 0.035,
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 80,
              color: AppColors.textGrey.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 20),
            const CommonText(
              "Log In to See Your Orders",
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.blackColor,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            CommonText(
              "Your pickups and their status will appear here.",
              fontSize: 14,
              color: AppColors.textGrey,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CommonButton(
              onPressed: () {
                Get.bottomSheet(
                  LoginOtpBottomSheet(
                    onLoginSuccess: () {
                      BottomNavController.to.changeIndex(2);
                      Get.offAllNamed('/nav_bar');
                    },
                  ),
                  backgroundColor: Colors.transparent,
                );
              },
              color: AppColors.primaryColor,
              foregroundColor: AppColors.whiteColor,
              child: const CommonText("Log In"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab({
    required String title,
    required HistoryTab tab,
    required int index,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8.0),
      onTap: () {
        controller.isCart.value = false;
        controller.selectedTab.value = tab;
        controller.selectedTabIndex.value = index;
        controller.orderList('order', tab.name);
      },
      child: Obx(() {
        final isSelected =
            controller.selectedTab.value == tab && !controller.isCart.value;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.whiteColor : AppColors.textGrey,
                fontSize: 13,
              ),
            ),
          ),
        );
      }),
    );
  }
}
