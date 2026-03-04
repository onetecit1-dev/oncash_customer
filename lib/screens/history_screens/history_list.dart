import 'package:oncash_customer/screens/history_screens/controller/history_controller.dart';
import 'package:oncash_customer/screens/home_screens/bottom_nav_bar.dart';
import 'package:oncash_customer/utils/common_import.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if( SessionStorage.isLoggedIn == true){
        HistoryController.to.orderList('order', HistoryTab.pending.name);
      }
    });
    final controller = HistoryController.to;

    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return WillPopScope(
      onWillPop: () async {
        SellGadgetsController.to.resetAll();
        BottomNavController.to.changeIndex(0);
        Get.back();
        return false;
      },
      child: Scaffold(
        appBar: CommonAppBar(
          title: "My Orders",
          centerTitle: true,
          leadingIcon: const Icon(Icons.chevron_left),
        ),
        body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Column(
              children: [
                SizedBox(height: screenHeight * 0.02),

                // Header with cart and tabs
                Row(
                  children: [
                    // Cart Icon
                    Obx(() {
                      final isCartActive = controller.isCart.value;
                      return Container(
                        decoration: BoxDecoration(
                          color: isCartActive ? AppColors.primaryColor : AppColors.whiteColor,
                          borderRadius: BorderRadius.circular(8.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 2,
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 12.0,
                          ),
                          child: GestureDetector(
                            onTap: () {
                              controller.isCart.value = true;
                              controller.orderList('cart', '');
                            },
                            child: Icon(
                              Icons.shopping_cart,
                              color: isCartActive ? AppColors.whiteColor : AppColors.blackColor,
                              size: 24,
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(width: 8),
                    // Tabs Container
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.whiteColor,
                          borderRadius: BorderRadius.circular(8.0),
                          boxShadow: [ /* your shadow */ ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final tabWidth = constraints.maxWidth / 3;

                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Animated sliding indicator
                                  Obx(() {
                                    final selectedIndex = controller.selectedTabIndex.value; // Add this RxInt in controller
                                    // Only show when not in cart mode
                                    if (controller.isCart.value) return const SizedBox.shrink();
                                    return AnimatedPositioned(
                                      duration: const Duration(milliseconds: 420),
                                      curve: Curves.easeInOutCubicEmphasized,
                                      left: selectedIndex * tabWidth,
                                      top: 0,
                                      bottom: 0,
                                      width: tabWidth,
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 2), // small inset for polish
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor,
                                          borderRadius: BorderRadius.circular(6),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primaryColor.withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),

                                  // Tab items
                                  Row(
                                    children: [
                                      Expanded(child: _buildTab(title: "Pending", tab: HistoryTab.pending, index: 0)),
                                      Expanded(child: _buildTab(title: "Completed", tab: HistoryTab.completed, index: 1)),
                                      Expanded(child: _buildTab(title: "Cancelled", tab: HistoryTab.cancelled, index: 2)),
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
                // Content Area
                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CommonLoader(),
                            SizedBox(height: screenHeight * 0.02),
                            CommonText(
                              "Loading orders...",
                              fontSize: 16,
                              color: AppColors.textGrey,
                            ),
                          ],
                        ),
                      );
                    }

                    final orders = controller.orderResponseModel.value.data ?? [];

                    if (orders.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 80,
                              color: AppColors.textGrey.withOpacity(0.5),
                            ),
                            SizedBox(height: screenHeight * 0.02),
                            CommonText(
                              controller.isCart.value
                                  ? "No Items in Cart"
                                  : "No Orders Found",
                              fontSize: 18,
                              color: AppColors.textGrey,
                              fontWeight: FontWeight.w500,
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            CommonText(
                              controller.isCart.value
                                  ? "Add items to cart to see them here"
                                  : "Your orders will appear here",
                              fontSize: 14,
                              color: AppColors.textGrey.withOpacity(0.7),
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
                          controller.orderList('order', controller.selectedTab.value.name);
                        }
                      },
                      child: ListView.separated(
                        padding: EdgeInsets.only(bottom: screenHeight * 0.02),
                        itemCount: orders.length,
                        separatorBuilder: (context, index) => SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final datum = orders[index];
                          final deviceName = "${datum.title ?? ''} ${datum.capacity ?? ''}".trim();
                          final displayName = deviceName.isEmpty ? "Unknown Device" : deviceName;
                          final isCart = controller.isCart.value;
                          return Container(
                            decoration: BoxDecoration(
                              color:         const Color(0xFF13A239),
                              borderRadius: BorderRadius.circular(16.0),
                              boxShadow: [
                                BoxShadow(
                                  offset: const Offset(0, 4),
                                  blurRadius: 12,
                                  spreadRadius: 0,
                                  color: Colors.black.withOpacity(0.1),
                                ),
                              ],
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
                                          borderRadius: BorderRadius.circular(12),
                                          child: CustomNetworkImage(
                                            imageUrl: datum.modelImg ??
                                                'https://www.oncash.in/media/customer-app/category/phone.png',
                                            height: 100,
                                            width: 100,
                                            fit: BoxFit.contain,
                                            placeholder: Icon(
                                              Icons.devices,
                                              size: 40,
                                              color: AppColors.lightGreyColor,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: screenWidth * 0.02),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              CommonText(
                                                displayName,
                                                fontSize: screenWidth * 0.039,
                                                color: AppColors.blackColor,
                                                softWrap: true,
                                                fontWeight: FontWeight.w500,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              SizedBox(height: 4),
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: AppColors.whiteColor,
                                                  borderRadius: BorderRadius.circular(20.0),
                                                ),
                                                child: CommonText(
                                                "ID ${datum.orderId}" ?? '',
                                                  fontSize: screenWidth * 0.036,
                                                  color: AppColors.primaryColor,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              SizedBox(height: 4),
                                              CommonText(
                                                "₹${datum.price ?? '0'}",
                                                fontSize: 18,
                                                color: AppColors.primaryColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              if( HistoryController.to.selectedTab.value == HistoryTab.cancelled )
                                                Align(
                                                  alignment: Alignment.centerRight,
                                                  child: CommonText(
                                                    "Cancelled",
                                                    fontSize: screenWidth * 0.029,
                                                    color: AppColors.red,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                )
                                            ],
                                          ),
                                        ),

                                      ],
                                    ),
                                  ),
                                ),
                                // Action Buttons
                               HistoryController.to.selectedTab.value == HistoryTab.cancelled ? SizedBox.shrink():

                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12.0,),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      if (!isCart) ...[
                                        Expanded(
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () { print("Re-evaluate tapped");
                                            SellGadgetsController.to.getModelVariant(
                                              datum.itemName?.modelId ?? 0,
                                            ); },
                                            child: Container(
                                              padding: const EdgeInsets.all(12), // generous touch target
                                              alignment: Alignment.center,
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Image.asset('asset/images/restart.png', height: 20, color: AppColors.whiteColor),
                                                  const SizedBox(width: 8),
                                                  CommonText("Re-evaluate", fontSize: 14, color: AppColors.whiteColor, fontWeight: FontWeight.w500),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Container(width: 1, height: 24, color: AppColors.whiteColor.withOpacity(0.3)),
                                      ],

                                      if (!isCart)
                                        Expanded(
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () {  controller.orderDetail(datum.orderId ?? '');},
                                            child: Container(
                                              padding: const EdgeInsets.all(16),
                                              alignment: Alignment.center,
                                              child: CommonText(
                                                "View Details",
                                                fontSize: screenWidth * 0.035,
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),

                                      if (isCart)
                                        Expanded(
                                          child: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () {
                                              SellGadgetsController.to.deviceName.value =
                                                  datum.title ?? '';
                                              SellGadgetsController.to.deviceUrl.value =
                                                  datum.modelImg ?? '';
                                              SellGadgetsController.to.finalPrice.value =
                                                  datum.price ?? "";
                                              Get.toNamed('/complete_order');
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(12),
                                              alignment: Alignment.center,
                                              child: CommonText(
                                                "Checkout",
                                                fontSize: screenWidth * 0.035,
                                                color: AppColors.whiteColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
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
          )
        ),

    );
  }

  Widget _buildTab({
    required String title,
    required HistoryTab tab,
    required int index,
  }) {
    final controller = HistoryController.to;

    return InkWell(
      borderRadius: BorderRadius.circular(8.0),
      onTap: () {
        controller.isCart.value = false;
        controller.selectedTab.value = tab;
        controller.selectedTabIndex.value = index;
        controller.orderList('order', tab.name);
      },
      child: Obx(() {  // ← wrap here so it rebuilds when selectedTab changes
        final isSelected = controller.selectedTab.value == tab && !controller.isCart.value;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 10.0),
          decoration: BoxDecoration(
            color: Colors.transparent, // no background here – indicator handles it
            borderRadius: BorderRadius.circular(8.0),
          ),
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