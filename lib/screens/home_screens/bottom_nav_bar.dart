import 'package:oncash_customer/utils/common_import.dart';

class BottomNavController extends GetxController {
  static BottomNavController get to => Get.find();

  final RxInt selectedIndex = 0.obs;

  void changeIndex(int index) {
    if (index >= 0 && index < 4) {
      // safe guard
      selectedIndex.value = index;
    }
  }
}

class BottomNavBar extends StatelessWidget {
  final int initialIndex;

  const BottomNavBar({super.key, this.initialIndex = 0});

  Future<bool> showExitDialog(BuildContext context) async {
    return await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.whiteColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              "Exit App",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: const Text("Do you want to exit the app?"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(false);
                },
                child: CommonText("No", color: AppColors.textGrey),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  SystemNavigator.pop(); // 👈 exits app
                },
                child: CommonText("Yes", color: AppColors.whiteColor),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    // Make sure controller exists (safe even if called multiple times)
    final controller = Get.put(BottomNavController(), permanent: true);

    // Set initial index only once – safe in build because it's conditional
    if (controller.selectedIndex.value == 0 && initialIndex != 0) {
      // Only set if it's still default (prevents overwriting user changes)
      controller.changeIndex(initialIndex);
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final double iconSize = screenWidth * 0.05;
    final double selectedIconSize = iconSize * 1.20;

    final List<Widget> pages = [
      ResponsiveHomeScreen(),
      SellGadgetsScreen(),
      HistoryScreen(),
      ProfileScreen(),
    ];

    final List<String> unselectedIcons = [
      "asset/icon/home_unselected.png",
      "asset/icon/category_unselected.png",
      "asset/icon/order_unselected.png",
      "asset/icon/profile_unselected.png",
    ];

    final List<String> selectedIcons = [
      "asset/icon/home_selected.png",
      "asset/icon/category_selected.png",
      "asset/icon/order_selected.png",
      "asset/icon/profile_selected.png",
    ];

    final List<String> labels = ["Home", "Category", "Orders", "Profile"];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (BottomNavController.to.selectedIndex.value == 0) {
          showExitDialog(context);
        } else {
          BottomNavController.to.changeIndex(0);
        }
      },
      child: Scaffold(
        body: Obx(
          // Light status-bar icons over the green headers; dark ones on the
          // white guest Profile page.
          () => AnnotatedRegion<SystemUiOverlayStyle>(
            value:
                controller.selectedIndex.value == 3 &&
                    !SessionStorage.isLoggedIn
                ? SystemUiOverlayStyle.dark
                : SystemUiOverlayStyle.light,
            child: IndexedStack(
              index: controller.selectedIndex.value,
              children: pages,
            ),
          ),
        ),
        bottomNavigationBar: Material(
          elevation: 5,
          child: Obx(
            () => SizedBox(
              child: Row(
                children: List.generate(4, (index) {
                  final bool isSelected =
                      index == controller.selectedIndex.value;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => controller.changeIndex(index),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            height: 40,
                            alignment: Alignment.center,
                            child: Image.asset(
                              isSelected
                                  ? selectedIcons[index]
                                  : unselectedIcons[index],
                              width: isSelected ? selectedIconSize : iconSize,
                              height: isSelected ? selectedIconSize : iconSize,
                              fit: BoxFit.contain,
                            ),
                          ),
                          CommonText(
                            labels[index],
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.blackColor
                                  : Colors.grey,
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w500
                                  : FontWeight.w300,
                            ),
                          ),
                          const SizedBox(height: 5),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
