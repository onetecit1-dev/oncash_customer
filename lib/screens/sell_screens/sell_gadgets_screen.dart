import 'package:oncash_customer/utils/common_import.dart';

class SellGadgetsScreen extends StatelessWidget {
  final bool fromCategory;
  const SellGadgetsScreen({super.key, this.fromCategory = false});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // As a bottom-nav tab, the nav bar handles Back. When opened as its own
    // page (from a brand), Back pops normally and clears the sell flow.
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) SellGadgetsController.to.resetAll();
      },
      child: Obx(() {
        final fromCategory = SellGadgetsController.to.fromCat.value;

        // Categories for the chosen brand when coming from a brand; otherwise all.
        final brandCategories =
            SellGadgetsController.to.categoryResponseModel.data ?? [];
        final brandList = fromCategory && brandCategories.isNotEmpty
            ? brandCategories
            : HomeController.to.allCategoriesResponseModel.data ?? [];

        final isLoading = fromCategory
            ? SellGadgetsController.to.isLoading.value
            : HomeController.to.isLoading.value;

        return SafeArea(
          top: false,
          bottom: false,
          child: Scaffold(
            bottomNavigationBar: _bottomNavBar(),
            appBar: CommonAppBar(
              title: "Select Your Category",
              leadingIcon: Icon(Icons.chevron_left),
              centerTitle: true,
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                if (SellGadgetsController.to.fromCat.value == true) {
                  await SellGadgetsController.to.getCategory();
                } else {
                  await HomeController.to.getAllCategories();
                }
              },
              child: HomeController.to.isLoading.value == true
                  ? CommonLoader()
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 2.0,
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            isLoading
                                ? SizedBox(
                                    height: screenHeight * 0.7,
                                    child: const CommonLoader(),
                                  )
                                : brandList.isEmpty
                                ? SizedBox(
                                    height: screenHeight * 0.7,
                                    child: const Center(
                                      child: CommonText(
                                        "No categories available",
                                      ),
                                    ),
                                  )
                                : GridView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.04,
                                      vertical: screenWidth * 0.01,
                                    ),
                                    itemCount: brandList.length,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 3,
                                          mainAxisSpacing: screenWidth > 700
                                              ? 20
                                              : 10,
                                          crossAxisSpacing: screenWidth > 700
                                              ? 20
                                              : 10,
                                          childAspectRatio: screenWidth > 700
                                              ? 0.99
                                              : 0.65,
                                        ),
                                    itemBuilder: (context, index) {
                                      var category = brandList[index];
                                      return GestureDetector(
                                        onTap: () {
                                          if (category.status == '0') {
                                            Get.snackbar(
                                              "Coming Soon",
                                              "${category.title ?? 'This category'} will be available soon.",
                                            );
                                            return;
                                          }
                                          SellGadgetsController
                                                  .to
                                                  .selectedCategoryId
                                                  .value =
                                              category.id ?? 0;
                                          if (SellGadgetsController
                                                  .to
                                                  .fromCat
                                                  .value ==
                                              true) {
                                            SellGadgetsController
                                                    .to
                                                    .selectedCategoryId
                                                    .value =
                                                category.id ?? 0;
                                            SellGadgetsController
                                                    .to
                                                    .internalCategoryId
                                                    .value =
                                                category.id ?? 0;
                                            SellGadgetsController.to.getModel();
                                          } else if (SellGadgetsController
                                                      .to
                                                      .fromBrand
                                                      .value ==
                                                  true ||
                                              SellGadgetsController
                                                      .to
                                                      .selectedBrandId
                                                      .value !=
                                                  0) {
                                            SellGadgetsController.to.getModel();
                                          } else {
                                            SellGadgetsController
                                                    .to
                                                    .fromCat
                                                    .value =
                                                true;
                                            HomeController.to.getAllBrands();
                                            Get.toNamed('/sell_brand');
                                          }
                                        },
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              decoration: BoxDecoration(
                                                color: category.status == '0'
                                                    ? AppColors.textGrey
                                                          .withAlpha(70)
                                                    : AppColors.whiteColor,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                boxShadow: [
                                                  BoxShadow(
                                                    offset: const Offset(0, 4),
                                                    blurRadius: 12,
                                                    spreadRadius: 0,
                                                    color: Colors.black
                                                        .withValues(alpha: 0.1),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          top: 25.0,
                                                        ),
                                                    child: CustomNetworkImage(
                                                      imageUrl:
                                                          category.appImage ??
                                                          '',
                                                      opacity:
                                                          category.status == '0'
                                                          ? 0.3
                                                          : 1.0,
                                                      height:
                                                          screenHeight * 0.10,
                                                      fit: BoxFit.contain,
                                                      placeholder: Icon(
                                                        Icons.devices,
                                                        size: 50,
                                                        color: AppColors
                                                            .lightGreyColor,
                                                      ),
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
                                                            category.status ==
                                                                '0'
                                                            ? AppColors
                                                                  .blackColor
                                                            : AppColors
                                                                  .whiteColor,
                                                        borderRadius:
                                                            category.status ==
                                                                '0'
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
                                                        padding:
                                                            const EdgeInsets.all(
                                                              4.0,
                                                            ),
                                                        child: CommonText(
                                                          "Coming Soon",
                                                          fontSize:
                                                              screenWidth *
                                                              0.02,
                                                          color:
                                                              category.status ==
                                                                  '0'
                                                              ? AppColors
                                                                    .whiteColor
                                                              : AppColors
                                                                    .transparent,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              height: screenHeight * 0.01,
                                            ),
                                            CommonText(
                                              category.title ?? 'N/A',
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
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        );
      }),
    );
  }
}

Widget? _bottomNavBar() {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 10.0),
    child: CommonSearchTextField(
      isGradient: true,
      enableNavigation: true,
      controller: HomeController.to.searchController,
      hintText: "Search your device here...",
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
  );
}
