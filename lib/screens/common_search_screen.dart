import 'package:http/http.dart' as http;

import 'package:oncash_customer/utils/common_import.dart';

class CommonSearchScreen extends StatefulWidget {
  const CommonSearchScreen({super.key});

  @override
  State<CommonSearchScreen> createState() => _CommonSearchScreenState();
}

class _CommonSearchScreenState extends State<CommonSearchScreen> {
  bool isLoading = false;
  List<SearchData> results = [];

  Future<void> searchApi(String query) async {
    if (query.isEmpty) {
      setState(() => results.clear());
      return;
    }
    setState(() => isLoading = true);
    try {
      final url = Uri.parse(
        'https://www.oncash.in/ajax/customer-app/model/model_live_search.php?query=$query',
      );
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final model = searchResponseModelFromJson(response.body);
        appLog("Response ----------- ${model.data?[0].title}");
        setState(() {
          results = model.data ?? [];
        });
      }
    } catch (e) {
      appLog("Search error: $e");
    } finally {
      setState(() => isLoading = false);
      if (query.length > 18) {
        // FocusScope.of(context).unfocus();
      }
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    HomeController.to.searchController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        FocusScope.of(context).unfocus();
        HomeController.to.searchController.clear();
        FocusScope.of(context).unfocus();
        Get.back();
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          appBar: CommonAppBar(
            title: "",
            leadingIcon: IconButton(
              onPressed: () {
                Get.back();
                FocusScope.of(context).unfocus();
                HomeController.to.searchController.text = "";
                FocusScope.of(context).unfocus();
              },
              icon: Icon(Icons.chevron_left),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              children: [
                /// 🔍 Search Field
                CommonSearchTextField(
                  isGradient: true,
                  autofocus: true,
                  showCursor: true,
                  controller: HomeController.to.searchController,
                  hintText: "Search your device here...",
                  onChanged: searchApi,
                  onEditingComplete: () {
                    FocusScope.of(context).unfocus();
                  },
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),

                /// 🔄 Loader
                if (isLoading) const CircularProgressIndicator(),
                SizedBox(height: h * 0.01),

                /// 📋 Results
                Expanded(
                  child: results.isEmpty
                      ? const Center(child: Text("Start typing to search"))
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            final item = results[index];
                            appLog("Image ${item.image}");
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.whiteColor,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      offset: const Offset(0, 4),
                                      blurRadius: 2,
                                      spreadRadius: 0,
                                      color: Colors.black.withValues(
                                        alpha: 0.1,
                                      ),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  leading: item.image != null
                                      ? Image.network(
                                          item.image!,
                                          width: 40,
                                          height: 40,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(Icons.devices),
                                  title: Text(item.title ?? ''),
                                  onTap: () {
                                    FocusScope.of(context).unfocus();
                                    HomeController.to.searchController.clear();
                                    SellGadgetsController.to.getModelVariant(
                                      item.id ?? 0,
                                    );
                                    SellGadgetsController.to.getModelVariant(
                                      item.id ?? 0,
                                    );
                                    SellGadgetsController
                                        .to
                                        .selectedCategoryId
                                        .value = item.catId != null
                                        ? int.parse(item.catId!)
                                        : 0;
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
