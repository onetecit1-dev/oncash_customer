import 'package:flutter/material.dart';
import 'package:oncash_customer/utils/common_import.dart';

class SellModelOrSeries extends StatefulWidget {
  const SellModelOrSeries({super.key});

  @override
  State<SellModelOrSeries> createState() => _SellModelOrSeriesState();
}

class _SellModelOrSeriesState extends State<SellModelOrSeries> {
  final ScrollController _seriesScrollController = ScrollController();
  bool _hasScrolledOnce = false;

  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasScrolledOnce && _seriesScrollController.hasClients) {
        _seriesScrollController.animateTo(
          _seriesScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
        _hasScrolledOnce = true;
      }
      _searchController.addListener(_onSearchChanged);
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _seriesScrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();

    if (query.isEmpty) {
      SellGadgetsController.to.filterModelsBySeries(
        SellGadgetsController.to.selectedSeriesId.value,
      );
    } else {
      final currentModels = SellGadgetsController.to.filteredModels;
      final filtered = currentModels
          .where((model) =>
          (model.title ?? '').toLowerCase().contains(query))
          .toList();

      SellGadgetsController.to.filteredModels.assignAll(filtered);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;

    bool isTablet = size.shortestSide >= 600;

    double fontScale = isTablet ? 1.3 : 1.0;
    double paddingScale = isTablet ? 1.4 : 1.0;
    int gridCount = isTablet ? 5 : 3;

    return Scaffold(
      appBar: CommonAppBar(
        title:  "Select your Series & model to sell",
        leadingIcon: const Icon(Icons.chevron_left),
      ),
      body: Obx(() {
        if (SellGadgetsController.to.isLoading.value) {
          return const CommonLoader();
        }

        final seriesList = SellGadgetsController.to.modelSeriesList;
        final filteredModels = SellGadgetsController.to.filteredModels;
        final selectedSeriesId =
            SellGadgetsController.to.selectedSeriesId.value;

        if (filteredModels.isEmpty && seriesList.isEmpty) {
          return const Center(child: CommonText("No Model"));
        }

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.all(12 * paddingScale),
              child: Column(
                children: [
                  /// SEARCH
                  CommonSearchTextField(
                    controller: _searchController,
                    isGradient: false,
                    searchIconColor: AppColors.primaryColor,
                    hintText: "Search your model here...",
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12 * paddingScale,
                      vertical: 12 * paddingScale,
                    ),
                  ),

                  SizedBox(height: isTablet ? 20 : 12),

                  /// SERIES CHIPS
                  SizedBox(
                    height: isTablet ? 55 : 40,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            SellGadgetsController.to.filterModelsBySeries(0);
                            _searchController.clear();
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: EdgeInsets.symmetric(
                              horizontal: 14 * paddingScale,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: selectedSeriesId == 0
                                  ? AppColors.primaryColor
                                  : AppColors.whiteColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selectedSeriesId == 0
                                    ? AppColors.primaryColor
                                    : AppColors.textGrey.withAlpha(50),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  offset: Offset(0, 1),
                                  blurRadius: 3,
                                  color: Colors.black12,
                                ),
                              ],
                            ),
                            child: CommonText(
                              "All Series",
                              fontSize: 12 * fontScale,
                              fontWeight: FontWeight.w500,
                              color: selectedSeriesId == 0
                                  ? AppColors.whiteColor
                                  : AppColors.textGrey,
                            ),
                          ),
                        ),

                        Expanded(
                          child: ListView.separated(
                            controller: _seriesScrollController,
                            scrollDirection: Axis.horizontal,
                            itemCount: seriesList.length,
                            itemBuilder: (context, index) {
                              final series = seriesList[index];
                              final isSelected =
                                  selectedSeriesId == series.id;

                              return GestureDetector(
                                onTap: () {
                                  SellGadgetsController.to
                                      .filterModelsBySeries(
                                      series.id ?? 0);
                                  _searchController.clear();
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14 * paddingScale,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryColor
                                        : AppColors.whiteColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryColor
                                          : AppColors.textGrey.withAlpha(50),
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        offset: Offset(0, 1),
                                        blurRadius: 3,
                                        color: Colors.black12,
                                      ),
                                    ],
                                  ),
                                  child: CommonText(
                                    series.title ?? 'Unknown',
                                    fontSize: 12 * fontScale,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.whiteColor
                                        : AppColors.textGrey,
                                  ),
                                ),
                              );
                            },
                            separatorBuilder: (_, __) =>
                            const SizedBox(width: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// GRID
            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                ),
                itemCount: filteredModels.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: gridCount,
                  mainAxisSpacing: isTablet ? 12 : 8,
                  crossAxisSpacing: isTablet ? 12 : 10,
                  childAspectRatio: isTablet ? 0.75 : 0.62,
                ),
                itemBuilder: (context, index) {
                  final category = filteredModels[index];

                  return GestureDetector(
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      SellGadgetsController.to
                          .getModelVariant(category?.id ?? 0);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.whiteColor,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                offset: const Offset(0, 4),
                                blurRadius: 12,
                                color: Colors.black.withOpacity(0.1),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8),
                            child: CustomNetworkImage(
                              imageUrl: category?.modelImg ?? '',
                              height: isTablet
                                  ? screenHeight * 0.10
                                  : screenHeight * 0.12,
                              width: isTablet
                                  ? screenWidth * 0.18
                                  : screenWidth * 0.40,
                              fit: BoxFit.contain,
                              placeholder: Icon(
                                Icons.devices,
                                size: isTablet ? 40 : 50,
                                color: AppColors.lightGreyColor,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: isTablet ? 12 : 8),

                        CommonText(
                          category.title ?? '',
                          fontSize: isTablet ? 14 : 11,
                          fontWeight: FontWeight.w500,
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
          ],
        );
      }),
    );
  }
}