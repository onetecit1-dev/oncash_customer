import 'package:oncash_customer/utils/common_import.dart';

class SellBrand extends StatefulWidget {
  const SellBrand({super.key});

  @override
  State<SellBrand> createState() => _SellBrandState();
}

class _SellBrandState extends State<SellBrand> {
  late final TextEditingController searchController;
  late final RxList<dynamic> filteredBrandList;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    filteredBrandList = <dynamic>[].obs;
    if (SellGadgetsController.to.fromCat.value == true) {
      SellGadgetsController.to.getBrand();
    } else {
      HomeController.to.getAllBrands();
    }
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase().trim();
    final fromCategory = SellGadgetsController.to.fromCat.value;
    final fullList = fromCategory
        ? SellGadgetsController.to.brandResponseModel.data
        : HomeController.to.allBrandsResponseModel.data;
    if (query.isEmpty) {
      filteredBrandList.assignAll(fullList ?? []);
    } else {
      filteredBrandList.assignAll(
        fullList
                ?.where(
                  (brand) => (brand.title ?? '').toLowerCase().contains(query),
                )
                .toList() ??
            [],
      );
    }
  }

  void _refreshFilteredList() {
    _onSearchChanged();
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          if (SellGadgetsController.to.fromCat.value == true) {
            SellGadgetsController.to.fromCat.value = false;
            HomeController.to.getAllCategories();
            SellGadgetsController.to.resetAll();
            Get.offAllNamed('/nav_bar');
          } else {
            Get.back();
          }
        }
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          appBar: CommonAppBar(
            title: "Select Your Brand",
            leadingIcon: const Icon(Icons.chevron_left),
          ),
          body: Obx(() {
            final fromCategory = SellGadgetsController.to.fromCat.value;
            final isLoading = fromCategory
                ? SellGadgetsController.to.isLoading.value
                : HomeController.to.isLoading.value;
            // Re-apply filter when data changes (after loading / refresh)
            if (!isLoading) {
              _refreshFilteredList();
            }
            return Column(
              children: [
                // Fixed search bar section
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: CommonSearchTextField(
                    enableNavigation: false,
                    controller: searchController,
                    isGradient: false,
                    searchIconColor: AppColors.primaryColor,
                    hintText: "Search your brand here...",
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),

                // Scrollable content area
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      if (fromCategory) {
                        await SellGadgetsController.to.getBrand();
                      } else {
                        await HomeController.to.getAllBrands();
                      }
                    },
                    child: isLoading
                        ? const Center(child: CommonLoader())
                        : filteredBrandList.isEmpty
                        ? Center(
                            child: CommonText(
                              searchController.text.isEmpty
                                  ? "No brands available"
                                  : "No brands found",
                            ),
                          )
                        : GridView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.04,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: screenWidth > 700 ? 4 : 3,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 20,
                                  childAspectRatio: screenWidth > 700
                                      ? 0.75
                                      : 0.80,
                                ),
                            itemCount: filteredBrandList.length,
                            itemBuilder: (context, index) {
                              final brand = filteredBrandList[index];
                              return GestureDetector(
                                onTap: () {
                                  SellGadgetsController
                                          .to
                                          .selectedBrandId
                                          .value =
                                      brand.id ?? 0;

                                  if (!fromCategory) {
                                    // Coming from home → go to category first
                                    SellGadgetsController.to.fromBrand.value =
                                        true;
                                    Get.toNamed('/sell_category');
                                  } else {
                                    // Already have category → go to model
                                    if (SellGadgetsController
                                                .to
                                                .selectedCategoryId
                                                .value !=
                                            0 &&
                                        SellGadgetsController
                                                .to
                                                .selectedBrandId
                                                .value !=
                                            0) {
                                      SellGadgetsController.to.getModel();
                                    }
                                  }
                                },
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      // Same width for every card, whatever
                                      // the logo's shape.
                                      width: double.infinity,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.whiteColor,
                                        borderRadius: BorderRadius.circular(
                                          14.0,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            offset: const Offset(0, 4),
                                            blurRadius: 12,
                                            spreadRadius: 0,
                                            color: Colors.black.withValues(
                                              alpha: 0.1,
                                            ),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: CustomNetworkImage(
                                          imageUrl: brand.image ?? '',
                                          height: screenWidth > 700
                                              ? screenHeight * 0.15
                                              : screenHeight * 0.10,
                                          fit: BoxFit.contain,
                                          placeholder: const Icon(
                                            Icons.devices,
                                            size: 50,
                                            color: AppColors.lightGreyColor,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: screenHeight * 0.009),
                                    CommonText(
                                      brand.title ?? 'N/A',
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
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
