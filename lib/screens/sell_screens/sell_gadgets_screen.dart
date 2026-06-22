import 'package:oncash_customer/screens/home_screens/bottom_nav_bar.dart';
import 'package:oncash_customer/utils/common_import.dart';
class SellGadgetsScreen extends StatelessWidget {

  final bool fromCategory;
  const SellGadgetsScreen({super.key,  this.fromCategory = false});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    print("fromcategory ${fromCategory}");

    return PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (!didPop) {
            if (SellGadgetsController.to.fromCat.value == true) {
              print("1 ------- ");
              SellGadgetsController.to.resetAll();
              BottomNavController.to.changeIndex(0);
            } else {
              print("2 ------- ");
              SellGadgetsController.to.resetAll();
              BottomNavController.to.changeIndex(0);// ✅ normal back
            }
          }
        },
      child: Obx(() {
        final fromCategory = SellGadgetsController.to.fromCat.value;
        print("fromcategory ${fromCategory}");

        final brandList = fromCategory
            ? SellGadgetsController.to.categoryResponseModel.data ?? []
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
                title: "Select your Category",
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
                      horizontal: 8.0, vertical: 2.0),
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
                            child: CommonText("No Category available"),
                          ),
                        ) :
                        GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.04,
                            vertical: screenWidth * 0.01,
                          ),
                          itemCount: HomeController
                              .to
                              .allCategoriesResponseModel.data?.length,
                          gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing:  screenWidth> 700 ? 20: 10,
                            crossAxisSpacing:  screenWidth > 700 ? 20: 10,
                            childAspectRatio:  screenWidth> 700 ?  0.99 : 0.65,
                          ),
                          itemBuilder: (context, index) {
                            var category = HomeController
                                .to
                                .allCategoriesResponseModel
                                .data?[index];
                            return GestureDetector(
                              onTap: () {
                                SellGadgetsController.to.selectedCategoryId.value = category?.id ?? 0;
                                if (SellGadgetsController.to.fromCat.value == true) {
                                  print("Data ----- ${SellGadgetsController.to.fromCat.value}");
                                  SellGadgetsController
                                      .to
                                      .selectedCategoryId
                                      .value =
                                      category?.id ?? 0;
                                  SellGadgetsController
                                      .to
                                      .internalCategoryId
                                      .value =
                                      category?.id ?? 0;
                                  SellGadgetsController.to.getModel();
                                }
                                else if(SellGadgetsController.to.fromBrand.value == true ||
                                    SellGadgetsController.to.selectedBrandId.value !=0) {
                                  SellGadgetsController.to.getModel();
                                }
                                else {
                                  print("Data ----- ${SellGadgetsController.to.fromCat.value}");
                                  SellGadgetsController.to.fromCat.value =
                                      true;
                                  HomeController.to.getAllBrands();
                                  Get.toNamed('/sell_brand');
                                }
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: category?.status == '0'
                                          ? AppColors.textGrey.withAlpha(70)
                                          : AppColors.whiteColor,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          offset: const Offset(0, 4),
                                          blurRadius: 12,
                                          spreadRadius: 0,
                                          color: Colors.black.withOpacity(
                                            0.1,
                                          ),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(top: 25.0),
                                          child: CustomNetworkImage(
                                            imageUrl:
                                            category?.appImage ?? '',
                                            opacity:category?.status == '0' ?  0.3 :1.0,
                                            height: screenHeight * 0.10,
                                            fit: BoxFit.contain,
                                            placeholder: Icon(
                                              Icons.devices,
                                              size: 50,
                                              color: AppColors.lightGreyColor,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: screenHeight * 0.01),
                                        Align(
                                          alignment: Alignment.bottomRight,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: category?.status == '0'
                                                  ? AppColors.blackColor
                                                  : AppColors.whiteColor,
                                              borderRadius:
                                              category?.status == '0'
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
                                              padding: EdgeInsets.all(
                                                category?.status == '0'
                                                    ? 4.0
                                                    : 0,
                                              ),
                                              child: CommonText(
                                                category?.status == '0'
                                                    ? "Coming Soon"
                                                    : "",
                                                fontSize: screenWidth * 0.02,
                                                color: AppColors.whiteColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: screenHeight * 0.01),
                                  CommonText(
                                    category?.title ?? 'N/A',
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
  return   Padding(
    padding: const EdgeInsets.symmetric(vertical: 12.0,horizontal: 10.0),
    child: CommonSearchTextField(
      isGradient: true,
      enableNavigation: true,
      controller: HomeController.to.searchController,
      hintText: "Search your device here...",
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
    ),
  );
}
