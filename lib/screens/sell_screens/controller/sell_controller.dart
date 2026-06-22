import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:oncash_customer/model/order_summary_response_model.dart';
import 'package:oncash_customer/screens/history_screens/controller/history_controller.dart';
import 'package:oncash_customer/utils/common_import.dart' hide QaDetail;

class SellGadgetsController extends GetxController {
  static SellGadgetsController get to => Get.put(SellGadgetsController());
  var categories = <GadgetCategory>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isAttributesLoading = false.obs;
  final RxBool fromCat = false.obs;
  final RxBool fromBrand = false.obs;
  final RxBool isApplyingPromoCode = false.obs;
  RxString appliedPromoCode = ''.obs;
  RxList<Map<String, dynamic>> paymentMethods = <Map<String, dynamic>>[].obs;
  RxString selectedPaymentMethodId = ''.obs;
  final RxBool hasFetchedPayment = false.obs;
  final RxInt selectedCategoryId = 0.obs;
  final RxInt internalCategoryId = 0.obs;
  final RxInt selectedBrandId = 0.obs;
  final RxInt patrialOrderId = 0.obs;
  final RxString orderId = "0".obs;
  final RxDouble promotionalOffer = 0.0.obs;
  final RxDouble promotionalTotalAmount = 0.0.obs;
  final upiTextController = TextEditingController();
  final accHolderTextController = TextEditingController();
  final bankNameTextController = TextEditingController();
  final accNoTextController = TextEditingController();
  final ifscTextController = TextEditingController();

  var selectedUpiHandle = ''.obs;
  final upiPrefixController =
      TextEditingController(); // or just normal TextEditingController()
  var enteredUpiId = ''.obs; // already there — we reuse it

  final List<String> timeSlots = [
    '10 am to 1 pm',
    '1 pm to 4 pm',
    '5 pm to 7 pm',
  ];

  RxBool showUpiDefault = false.obs;
  RxBool showBankDefault = false.obs;
  RxBool showCash = false.obs;

  AllBrandsResponseModel brandResponseModel = AllBrandsResponseModel();
  OrderSummaryResponseModel viewSummaryResponseModel =
      OrderSummaryResponseModel();

  PaymentResponseModel paymentResponseModel = PaymentResponseModel();
  DeviceModelResponseModel deviceModelResponseModel =
      DeviceModelResponseModel();
  VariantResponseModel variantResponseModel = VariantResponseModel();
  AllCategoriesResponseModel categoryResponseModel =
      AllCategoriesResponseModel();
  QaResponseModel qaResponseModel = QaResponseModel();
  AttributesResponseModel atrributr = AttributesResponseModel();
  SummaryResponseModel summaryResponseModel = SummaryResponseModel();

  Rx<AttributesResponseModel> groupTwoAttributeData =
      AttributesResponseModel().obs;
  Rx<AttributesResponseModel> groupThreeAttributeData =
      AttributesResponseModel().obs;
  Rx<AttributesResponseModel> groupFourAttributeData =
      AttributesResponseModel().obs;
  Rx<AttributesResponseModel> groupFiveAttributeData =
      AttributesResponseModel().obs;

  final searchController = TextEditingController();
  final promoController = TextEditingController();

  final RxString selectedCapacityIndex = "".obs;
  final RxString selectedCapacityValue = "".obs;
  final RxString basePrice = "".obs;
  final RxString finalPrice = "".obs;
  final searchQuery = ''.obs;
  final Rx<DateTime> selectedPickupDate = DateTime.now().obs;
  final RxInt selectedTimeSlotIndex = (0).obs;

  RxList<Brand> modelSeriesList = <Brand>[].obs;
  RxList<DeviceData> filteredModels = <DeviceData>[].obs;

  final RxInt selectedSeriesId = 0.obs;
  final RxInt selectedModelId = 0.obs;

  final RxString deviceName = ''.obs;
  final RxString deviceUrl = ''.obs;
  final RxString capacity = ''.obs;

  RxString enteredAccHolder = ''.obs;
  RxString enteredBankName = ''.obs;
  RxString enteredAccNo = ''.obs;
  RxString enteredIfsc = ''.obs;

  Map<String, String> currentQaAnswers = {};
  Map<String, dynamic> currentFieldAnswers = {};

  // QA questions list – populated from getQA()
  final RxList<QaData> qaQuestions = <QaData>[].obs;

  @override
  void onInit() {
    super.onInit();
    debounce(
      searchQuery,
      (_) => searchModel(),
      time: const Duration(milliseconds: 500),
    );

    if (SessionStorage.isLoggedIn == true) {
      fetchPayment();
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    promoController.dispose();
    super.onClose();
  }

  // ──────────────────────────────────────────────
  //  Save QA + Field answers from SellQAScreen
  // ──────────────────────────────────────────────
  void setCurrentEvaluationData(
    Map<String, String> qaAnswers,
    Map<String, dynamic> fieldAnswers,
  ) {
    currentQaAnswers = Map<String, String>.from(qaAnswers);
    currentFieldAnswers = Map<String, dynamic>.from(fieldAnswers);

    print("Answers SAVED to controller → QA count: ${currentQaAnswers.length}");
    print("Saved QA answers: $currentQaAnswers");
    print("Saved Field answers keys: ${currentFieldAnswers.keys.toList()}");
  }

  // ──────────────────────────────────────────────
  //  Get complete payload (used for price calculation)
  // ──────────────────────────────────────────────
  Map<String, dynamic> getCompleteEvaluationPayload() {
    return {
      "model_id": selectedModelId.value,
      "capacity": capacity.value,
      "qa_answers": currentQaAnswers,
      "field_answers": currentFieldAnswers,
    };
  }

  // ──────────────────────────────────────────────
  //  Fetch brands
  // ──────────────────────────────────────────────
  Future<void> getBrand() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(
        "${ApiUrl.getBrand}?category_id=${selectedCategoryId.value}",
      );
      if (response != null && response['success'] == true) {
        brandResponseModel = AllBrandsResponseModel.fromJson(response);
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load brands")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("getBrand error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ──────────────────────────────────────────────
  //  Fetch categories
  // ──────────────────────────────────────────────
  Future<void> getCategory() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(
        "${ApiUrl.getCategory}?brand_id=${selectedBrandId.value}",
      );
      if (response != null && response['success'] == true) {
        categoryResponseModel = AllCategoriesResponseModel.fromJson(response);
        Get.toNamed('/sell_category');
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load categories")
            : "Invalid response";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("getCategory error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getModel() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(
        "${ApiUrl.model}?brand_id=${selectedBrandId.value}&category_id=${selectedCategoryId.value}",
      );
      if (response != null && response['success'] == true) {
        deviceModelResponseModel = DeviceModelResponseModel.fromJson(response);
        extractSeriesFromModels();
        selectedSeriesId.value = 0;
        filteredModels.assignAll(deviceModelResponseModel.data ?? []);
        Get.toNamed('/sell_model_or_series');
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load models")
            : "Invalid response";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("getModel error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void extractSeriesFromModels() {
    final models = deviceModelResponseModel.data ?? [];
    final seriesSet = <int, Brand>{};

    for (var model in models) {
      if (model.modelSeries != null) {
        final series = model.modelSeries!;
        if (!seriesSet.containsKey(series.id)) {
          seriesSet[series.id!] = series;
        }
      }
    }

    final seriesList = seriesSet.values.toList();
    modelSeriesList.clear();
    modelSeriesList.addAll(seriesList);
  }

  void filterModelsBySeries(int seriesId) {
    selectedSeriesId.value = seriesId;

    if (seriesId == 0) {
      filteredModels.assignAll(deviceModelResponseModel.data ?? []);
    } else {
      final filtered = (deviceModelResponseModel.data ?? [])
          .where((model) => model.modelSeries?.id == seriesId)
          .toList();
      filteredModels.assignAll(filtered);
    }
  }

  Future<void> getModelVariant(int modelId) async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(
        "${ApiUrl.modelVariant}?model_id=$modelId",
      );
      if (response != null && response['success'] == true) {
        variantResponseModel = VariantResponseModel.fromJson(response);
        selectedModelId.value = modelId;
        selectedCategoryId.value = int.parse(
          variantResponseModel.data?.categoryId ?? '',
        );
        SellGadgetsController.to.selectedCapacityValue.value = "";
        SellGadgetsController.to.selectedCapacityIndex.value = "";
        Get.toNamed('/sell_variant');
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load variants")
            : "Invalid response";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("getModelVariant error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getQA() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(
        "${ApiUrl.getQA}?category_id=${selectedCategoryId.value}&model_id=${selectedModelId.value}",
      );
      if (response != null && response['success'] == true) {
        qaResponseModel = QaResponseModel.fromJson(response);

        // IMPORTANT: Store questions here
        if (qaResponseModel.data != null && qaResponseModel.data!.isNotEmpty) {
          qaQuestions.assignAll(qaResponseModel.data!);
          print("Loaded ${qaQuestions.length} QA questions into controller");
        }

        Get.toNamed('/sell_qa_screens');
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load QA")
            : "Invalid response";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("getQA error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ──────────────────────────────────────────────
  //  Fetch attributes based on Yes answers
  // ──────────────────────────────────────────────
  Future<void> getAttributes(List<String> yesAnswersId) async {
    print("=== Calling getAttributes API ===");
    print("Selected Yes IDs: $yesAnswersId");
    print("Model ID: ${selectedModelId.value}");

    if (selectedModelId.value <= 0) {
      print("Error: Invalid Model ID");
      Get.snackbar("Error", "Please select a valid device model");
      return;
    }

    final String selectedIds = yesAnswersId.join(',');
    isAttributesLoading.value = true;

    try {
      final String url =
          "${ApiUrl.getAttribute}?selected_id=$selectedIds&model_id=${selectedModelId.value}";
      print("API URL: $url");
      final response = await ApiService.get(url);
      if (response != null && response['status'] == "success") {
        final atrributr = AttributesResponseModel.fromJson(response);
        final List<AttributeData>? allData = atrributr.data ?? [];
        print("Total attributes received: ${allData?.length}");
        final Map<String, List<AttributeData>> groupedData = {};
        for (final item in allData ?? []) {
          final groupKey = item.groupAttributes ?? "unknown";
          groupedData.putIfAbsent(groupKey, () => []).add(item);
        }
        groupTwoAttributeData.value = AttributesResponseModel(
          status: atrributr.status,
          data: groupedData["2"] ?? [],
        );
        groupThreeAttributeData.value = AttributesResponseModel(
          status: atrributr.status,
          data: groupedData["3"] ?? [],
        );
        groupFourAttributeData.value = AttributesResponseModel(
          status: atrributr.status,
          data: groupedData["4"] ?? [],
        );
        groupFiveAttributeData.value = AttributesResponseModel(
          status: atrributr.status,
          data: groupedData["5"] ?? [],
        );

        print("Group 2: ${groupedData["2"]?.length ?? 0} items");
        print("Group 3: ${groupedData["3"]?.length ?? 0} items");
        print("Group 4: ${groupedData["4"]?.length ?? 0} items");
        print("Group 5: ${groupedData["5"]?.length ?? 0} items");
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load attributes")
            : "Invalid response";
        Get.snackbar(
          "Error",
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e, stack) {
      print("getAttributes error: $e\n$stack");
    } finally {
      isAttributesLoading.value = false;
      print("=== getAttributes finished ===");
    }
  }

  // ──────────────────────────────────────────────
  //  Refresh brands if needed
  // ──────────────────────────────────────────────
  Future<void> refreshBrands() async {
    if (fromCat.value && selectedCategoryId.value > 0) {
      await getBrand();
    }
  }

  // ──────────────────────────────────────────────
  //  Live search models
  // ──────────────────────────────────────────────
  Future<void> searchModel() async {
    if (searchQuery.value.isEmpty) {
      filterModelsBySeries(selectedSeriesId.value);
      return;
    }
    isLoading.value = true;
    try {
      final url = Uri.parse(
        'https://www.oncash.in/ajax/customer-app/model/model_live_search.php?query=${searchQuery.value.trim()}&category_id=${selectedCategoryId.value}&brand_id=${selectedBrandId.value}',
      );
      print("Search URL: $url");
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final searchResult = DeviceModelResponseModel.fromJson(
          json.decode(response.body),
        );
        filteredModels.assignAll(searchResult.data ?? []);
      }
    } catch (e) {
      debugPrint("searchModel error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ──────────────────────────────────────────────
  //  Submit evaluation → calculate price → add to cart if logged in
  // ──────────────────────────────────────────────
  Future<void> submitEvaluation(
    Map<String, String> qaAnswers,
    Map<String, dynamic> fieldAnswers,
  ) async {
    print("submitEvaluation called → received QA count: ${qaAnswers.length}");
    print("QA map: $qaAnswers");
    setCurrentEvaluationData(qaAnswers, fieldAnswers);
    final payload = {
      "device_id": selectedModelId.value,
      "form_data": {
        "model_id": selectedModelId.value,
        "capacity": capacity.value.isEmpty ? null : capacity.value,
        "qa_answers": qaAnswers,
        "field_answers": fieldAnswers,
      },
      "capacity": capacity.value,
    };
    print("Price Calculation Payload:\n${jsonEncode(payload)}");
    try {
      final response = await http.post(
        Uri.parse(
          "https://www.oncash.in/ajax/customer-app/calculation/get_price.php",
        ),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(payload),
      );
      print("Price API → Status: ${response.statusCode}");
      print("Price API → Body: ${response.body}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        summaryResponseModel = SummaryResponseModel.fromJson(data);
        if (data['success'] == true || data['status'] == true) {
          basePrice.value =
              summaryResponseModel.data?.basePrice.toString() ?? '';
          finalPrice.value =
              summaryResponseModel.data?.finalPrice.toString() ?? '';

          print(
            "Price calculated → base: ${basePrice.value}, final: ${finalPrice.value}",
          );

          if (SessionStorage.isLoggedIn == true) {
            Future.delayed(const Duration(milliseconds: 300), () {
              addToCart();
            });
          }
          Get.toNamed('/summary_screen');
        } else {
          Get.snackbar(
            "Evaluation Failed",
            data['message'] ?? "Unable to fetch price",
          );
        }
      } else {
        Get.snackbar("Server Error", "Status: ${response.statusCode}");
      }
    } catch (e) {
      print("submitEvaluation error: $e");
      Get.snackbar("Error", "Failed to calculate price");
    }
  }

  // ──────────────────────────────────────────────
  Future<void> addToCart() async {
    print("Current QA answers count: ${currentQaAnswers.length}");
    print("Current QA answers: $currentQaAnswers");
    print("Current Field Answers keys: ${currentFieldAnswers.keys.toList()}");

    if (currentQaAnswers.isEmpty) {
      print("WARNING: No QA answers found – lists will be empty");
    }
    if (!SessionStorage.isLoggedIn) {
      Get.snackbar("Login Required", "Please login to add to cart");
      return;
    }

    // Build qa_details (unchanged)
    final List<Map<String, dynamic>> qaDetails = [];
    currentQaAnswers.forEach((qIdStr, ans) {
      final qId = int.tryParse(qIdStr) ?? 0;
      final q = qaQuestions.firstWhere(
        (item) => item.id == qId,
        orElse: () => QaData(id: qId, name: "Question $qId"),
      );
      qaDetails.add({
        "question_id": qId,
        "question_name": q.name ?? "Q-$qId",
        "original_answer": ans,
        "processed_answer": ans,
      });
    });

    // --- Create mapping from group number to question ID based on order ---
    // Get all "yes" question IDs in the order they appear in the map
    final yesQuestionIds = currentQaAnswers.entries
        .where((e) => e.value.toLowerCase() == "yes")
        .map((e) => e.key)
        .toList();

    // Get all group keys from currentFieldAnswers and sort them (as strings)
    final groupKeys = currentFieldAnswers.keys.toList()..sort();

    // Build mapping: groupKey -> questionId
    Map<String, String> groupToQuestionId = {};
    for (int i = 0; i < groupKeys.length && i < yesQuestionIds.length; i++) {
      groupToQuestionId[groupKeys[i]] = yesQuestionIds[i];
    }

    print("Group to Question mapping: $groupToQuestionId");
    // ----------------------------------------------------------------

    // Build yes_question_details – only fields belonging to the current question
    final List<Map<String, dynamic>> yesQuestionDetails = [];
    currentQaAnswers.forEach((qIdStr, ans) {
      if ((ans ?? "").toLowerCase() != "yes") return;

      final qId = int.tryParse(qIdStr) ?? 0;
      final q = qaQuestions.firstWhere(
        (item) => item.id == qId,
        orElse: () => QaData(id: qId, name: "Q-$qId"),
      );

      final List<Map<String, dynamic>> fields = [];

      // Find the group key that maps to this question ID
      final groupForQuestion = groupToQuestionId.entries
          .firstWhere((entry) => entry.value == qIdStr)
          ?.key;

      if (groupForQuestion != null) {
        final questionFields = currentFieldAnswers[groupForQuestion];
        if (questionFields is Map<String, dynamic>) {
          questionFields.forEach((fieldKey, fieldValue) {
            if (fieldValue is! Map) return;

            List<String> selected = [];

            if (fieldValue["value"] != null) {
              selected = [fieldValue["value"].toString()];
            } else if (fieldValue["values"] is List) {
              selected = List<String>.from(fieldValue["values"]);
            }

            if (selected.isNotEmpty) {
              fields.add({
                "field_id": int.tryParse(fieldKey.toString()) ?? 0,
                "has_data": true,
                "selected_values_count": selected.length,
                "selected_values": selected,
              });
            }
          });
        } else {
          print("⚠️ Fields for group $groupForQuestion are not a Map");
        }
      } else {
        print("⚠️ No group found for question $qIdStr");
      }

      yesQuestionDetails.add({
        "question_id": qId,
        "question_name": q.name ?? "Question $qId",
        "fields_processed": fields,
      });
    });

    final payload = {
      "model_id": selectedModelId.value,
      "base_price": basePrice.value,
      "final_price": finalPrice.value,
      "yes_question_details": yesQuestionDetails,
      "qa_details": qaDetails,
      "capacity": capacity.value.isNotEmpty ? capacity.value : null,
    };

    // Debug print (same as before) ...
    void printLongJson(String text) {
      const int chunkSize = 1000;
      for (int i = 0; i < text.length; i += chunkSize) {
        print(
          text.substring(
            i,
            i + chunkSize > text.length ? text.length : i + chunkSize,
          ),
        );
      }
    }

    print("→ FINAL ADD TO CART PAYLOAD:");
    // final prettyJson = const JsonEncoder.withIndent(' ').convert(payload);
    // printLongJson(prettyJson);

    try {
      final response = await http.post(
        Uri.parse(
          "https://www.oncash.in/ajax/customer-app/calculation/put_in_cart.php",
        ),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer ${SessionStorage.token}",
        },
        body: jsonEncode(payload),
      );
      if (response.statusCode != 200) {
        Get.snackbar("Server Error", "HTTP ${response.statusCode}");
        return;
      }
      final Map<String, dynamic> res = jsonDecode(response.body);
      final success =
          res['success'] == true ||
          res['status'] == true ||
          "${res['success']}" == "true";

      if (success) {
        patrialOrderId.value = res['partial_order_id'];
        orderId.value = res['order_id'];
        selectedModelId.value = res['model_id'];
        print(
          "data Uploaded ${patrialOrderId.value}   ${orderId.value} ${selectedModelId.value} ${res['partial_order_id']} ........  ${res['order_id']}}",
        );
      } else {
        if (res['message'] == 'Invalid or expired token') {
          SessionStorage.clearAll();
        }
      }
    } catch (e, stack) {
      print("══════════════ EXCEPTION ══════════════");
      print("ERROR : $e");
      print("STACK : $stack");
      print("═══════════════════════════════════════");
    }
  }

  // ──────────────────────────────────────────────
  //  Apply promo code
  // ──────────────────────────────────────────────
  Future<void> applyPromoCode(String promoCode, String priceStr) async {
    isLoading.value = true;

    // Early validation
    if (promoCode.trim().isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter a promo code",
        backgroundColor: Colors.red,
      );
      isLoading.value = false;
      return;
    }

    final double originalPrice = double.tryParse(priceStr) ?? 0.0;
    if (originalPrice <= 0) {
      Get.snackbar(
        "Error",
        "Invalid price amount",
        backgroundColor: Colors.red,
      );
      isLoading.value = false;
      return;
    }

    final body = {
      "promo_code": promoCode.trim(),
      "amt": priceStr, // send original string as API expects
      "user_id": SessionStorage.userId,
      "csrf_token": "no_check",
    };

    try {
      final String url = ApiUrl.promoCode;
      print("Promo API URL: $url");
      print("Request body: $body");

      final response = await ApiService.postWithToken(url, body);

      if (response == null || response is! Map<String, dynamic>) {
        Get.snackbar(
          "Error",
          "Invalid response from server",
          backgroundColor: Colors.red,
        );
        return;
      }

      final String mode = (response['mode'] ?? '').toString().toLowerCase();

      if (mode == "applied") {
        // ──────────────────────────────────────────────────────────────
        // Parse discount percentage from API
        // Example values backend might send: "10", "15%", "₹10", " 20 ", "25.5"
        // ──────────────────────────────────────────────────────────────
        String discountRaw = (response['percentage_amt'] ?? '0')
            .toString()
            .trim();

        // Clean the string: remove ₹, %, spaces, etc.
        discountRaw = discountRaw
            .replaceAll('₹', '')
            .replaceAll('%', '')
            .replaceAll(' ', '')
            .trim();

        final double discountPercentage = double.tryParse(discountRaw) ?? 0.0;

        // Calculate discount amount and new total
        final double discountAmount =
            discountPercentage * (originalPrice / 100);
        print(
          "Discount AMount ---- ${discountAmount} ${originalPrice} ${discountPercentage}",
        );
        final double newTotal = originalPrice + discountAmount;
        print("New Total  AMount ---- ${newTotal}");

        // Update reactive variables
        isApplyingPromoCode.value = true;
        appliedPromoCode.value = promoCode.trim();
        promotionalOffer.value = discountAmount;
        promotionalTotalAmount.value = newTotal;

        // Optional: you can also store the percentage if needed later
        // promotionalPercentage.value = discountPercentage;

        Get.snackbar(
          "Promo Applied",
          response['message'] ?? 'Promo Code Applied Successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      } else {
        // Reset everything on failure
        isApplyingPromoCode.value = false;
        appliedPromoCode.value = '';
        promotionalOffer.value = 0.0;
        promotionalTotalAmount.value = originalPrice;

        Get.snackbar(
          "Invalid Promo",
          response['message'] ?? "This promo code is invalid or expired",
          backgroundColor: Colors.orange[800]!,
          colorText: Colors.white,
        );
      }
    } catch (e, stackTrace) {
      print("applyPromoCode error: $e");
      print("Stack trace: $stackTrace");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchPayment() async {
    if (hasFetchedPayment.value) return;

    try {
      isLoading.value = true;
      hasFetchedPayment.value = true;

      final Map<String, dynamic> body = {};

      final response = await ApiService.postWithToken(
        ApiUrl.fetchPayment,
        body,
      );

      print("=== FETCH PAYMENT RESPONSE ===");
      print("Raw response: $response");

      if (response != null && response['success'] == true) {
        final List<dynamic> rawList = response['data'] ?? [];
        final List<Map<String, dynamic>> typedList = rawList
            .map((e) => e as Map<String, dynamic>)
            .toList();

        // Store all payment methods (in case needed elsewhere)
        paymentMethods.assignAll(typedList);

        // Reset defaults and selection first
        showUpiDefault.value = false;
        showBankDefault.value = false;
        selectedPaymentMethodId.value = 'cash';

        upiTextController.clear();
        accHolderTextController.clear();
        bankNameTextController.clear();
        accNoTextController.clear();
        ifscTextController.clear();

        // Find the default payment method (assume only one)
        final defaultPm = typedList.firstWhereOrNull(
          (pm) => pm['is_default'] == '1' || pm['is_default'] == true,
        );

        if (defaultPm != null) {
          final String type = (defaultPm['payment_type'] ?? '')
              .toString()
              .toLowerCase();

          if (type == 'upi') {
            selectedPaymentMethodId.value = 'upi';
            upiTextController.text =
                defaultPm['upi_id']?.toString().trim() ?? '';
            showUpiDefault.value = true;
          } else if (type == 'cash') {
            showCash.value = true;
          } else if (type.contains('bank') ||
              type == 'neft' ||
              type == 'imps') {
            selectedPaymentMethodId.value = 'bank';
            accHolderTextController.text =
                defaultPm['acc_holder_name']?.toString().trim() ?? '';
            bankNameTextController.text =
                defaultPm['bank_name']?.toString().trim() ?? '';
            accNoTextController.text =
                defaultPm['acc_no']?.toString().trim() ?? '';
            ifscTextController.text =
                defaultPm['ifsc_code']?.toString().trim() ?? '';
            showBankDefault.value = true;
          }
          // If default is something else (e.g., cash), keep cash selected
        }

        print("Payment methods loaded: ${paymentMethods.length}");
        print("Pre-selected method: ${selectedPaymentMethodId.value}");
        if (showUpiDefault.value) print("Default UPI pre-filled");
        if (showBankDefault.value) print("Default Bank pre-filled");
      } else {
        print("Fetch payment failed: ${response?['message']}");
        paymentMethods.clear();

        // Fallback to cash
        selectedPaymentMethodId.value = 'cash';
        showUpiDefault.value = false;
        showBankDefault.value = false;
        if (response['message'] == 'Invalid or expired token') {
          SessionStorage.clearAll();
        }
      }
    } catch (e, stack) {
      print("fetchPayment EXCEPTION: $e\n$stack");
      paymentMethods.clear();

      // Fallback to cash on error
      selectedPaymentMethodId.value = 'cash';
      showUpiDefault.value = false;
      showBankDefault.value = false;

      if (Get.context != null && !Get.isSnackbarOpen) {
        Get.snackbar("Error", "Failed to load payment methods");
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> bookPickup() async {
    // Validate time slot
    if (selectedTimeSlotIndex.value == -1) {
      Get.snackbar("Error", "Please select a time slot");
      return;
    }

    isLoading.value = true;

    try {
      // Ensure default address is loaded
      if (ProfileController.to.defaultAddress.value.data == null ||
          ProfileController.to.defaultAddress.value.data!.isEmpty) {
        await ProfileController.to.getAddress();
      }

      final defaultAddr = ProfileController.to.defaultAddress.value.data?.first;

      if (defaultAddr == null) {
        Get.snackbar("No Address", "Please add a pickup address");
        Get.to(() => ManageAddress());
        isLoading.value = false;
        return;
      }

      // Selected payment method details
      String paymentMethod = 'cash';
      String upiId = '';
      String accountNo = '';
      String ifscCode = '';
      String accountHolderName = '';
      String bankName = '';

      if (selectedPaymentMethodId.value == 'new_upi') {
        paymentMethod = 'upi';
        upiId = enteredUpiId.value;
      } else if (selectedPaymentMethodId.value == 'new_bank') {
        paymentMethod = 'bank';
        accountHolderName = enteredAccHolder.value;
        bankName = enteredBankName.value;
        accountNo = enteredAccNo.value;
        ifscCode = enteredIfsc.value;
      } else {
        // Existing saved payment methods
        final selectedPm = paymentMethods.firstWhere(
          (pm) => pm['id'].toString() == selectedPaymentMethodId.value,
          orElse: () => <String, dynamic>{},
        );

        if (selectedPm.isNotEmpty) {
          final type = (selectedPm['payment_type'] ?? 'cash')
              .toString()
              .toLowerCase();

          paymentMethod = type == 'cash'
              ? 'cash'
              : type.contains('bank')
              ? 'bank'
              : 'upi';

          if (paymentMethod == 'upi') {
            upiId = selectedPm['upi_id'] ?? '';
          }

          if (paymentMethod == 'bank') {
            accountHolderName = selectedPm['acc_holder_name'] ?? '';
            bankName = selectedPm['bank_name'] ?? '';
            accountNo = selectedPm['acc_no'] ?? '';
            ifscCode = selectedPm['ifsc_code'] ?? '';
          }
        }
      }

      // Time slot
      const List<String> timeSlots = [
        '10 am to 1 pm',
        '1 pm to 4 pm',
        '5 pm to 7 pm',
      ];

      final String pickupTime = timeSlots[selectedTimeSlotIndex.value];

      // Pickup date
      final String pickupDate = DateFormat(
        'yyyy-MM-dd',
      ).format(selectedPickupDate.value);

      // Final price
      final double finalAmount = promotionalTotalAmount.value > 0
          ? promotionalTotalAmount.value
          : double.tryParse(finalPrice.value) ?? 0.0;

      // Create MultipartRequest
      final uri = Uri.parse(
        "https://www.oncash.in/ajax/customer-app/orders/cart_to_order.php",
      );

      final request = http.MultipartRequest('POST', uri);

      // Headers
      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer ${SessionStorage.token}",
      });

      print(
        "Partial Order Id : ${patrialOrderId.value} "
        "Model Id : ${selectedModelId.value}",
      );

      // Add all fields
      request.fields.addAll({
        "partial_order_item_id": patrialOrderId.value.toString(),
        "order_id": orderId.value,
        "model_id": selectedModelId.value.toString(),
        "user_id": SessionStorage.userId.toString(),
        "name": defaultAddr.name ?? '',
        "mobile_no": defaultAddr.mobileNo ?? '',
        "alternate_mob_no": defaultAddr.alternateMobNo ?? '',
        "email": ProfileController.to.email.value,
        "address": defaultAddr.address ?? '',
        "landmark": defaultAddr.landmark ?? '',
        "state": defaultAddr.state ?? '',
        "pincode": defaultAddr.pincode ?? '',
        "address_type": (defaultAddr.addressType ?? 'HOME').toUpperCase(),
        "price": finalPrice.value,
        "payment_method": paymentMethod,
        "pickup_date": pickupDate,
        "pickup_time": pickupTime,
      });

      // Conditional fields
      if (paymentMethod == 'upi') {
        request.fields['upi_id'] = upiId;
      }

      if (paymentMethod == 'bank') {
        request.fields.addAll({
          "account_no": accountNo,
          "ifsc_code": ifscCode,
          "account_holder_name": accountHolderName,
          "bank_name": bankName,
        });
      }

      // Promo
      if (appliedPromoCode.value.isNotEmpty) {
        request.fields.addAll({
          "promocode": appliedPromoCode.value,
          "promo_amount": promotionalOffer.value.toString(),
        });
      }

      /// ================================
      /// PRINT FULL PAYLOAD HERE
      /// ================================
      debugPrint("========== API PAYLOAD ==========");
      debugPrint("URL : ${uri.toString()}");

      debugPrint("HEADERS :");
      request.headers.forEach((key, value) {
        debugPrint("$key : $value");
      });

      debugPrint("FIELDS :");
      request.fields.forEach((key, value) {
        debugPrint("$key : $value");
      });

      debugPrint("FINAL AMOUNT : $finalAmount");
      debugPrint("================================");

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("Response Status : ${response.statusCode}");

      debugPrint("Response Body : ${response.body}");

      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);

        final bool success =
            res['success'] == true ||
            res['status'] == true ||
            res['success'].toString() == 'true';

        if (success) {
          Get.snackbar(
            "Success",
            res['message'] ?? "Pickup booked successfully!",
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );

          Get.toNamed('/success_screen');

          // resetAll();
        } else {


          if (res['message'] == 'Invalid or expired token') {
            SessionStorage.clearAll();
          }
        }
      } else {
        Get.snackbar(
          "Error",
          "Something went Wrong Please try Again : ${response.statusCode}",
        );
      }
    } catch (e, stack) {
      debugPrint("bookPickup error: $e");
      debugPrint("STACK : $stack");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> rescheduleOrder(String orderId) async {
    isLoading.value = true;

    final String pickupTime = timeSlots[selectedTimeSlotIndex.value];
    final String pickupDate = DateFormat(
      'yyyy-MM-dd',
    ).format(selectedPickupDate.value);

    final body = {
      "order_id": orderId,
      "pickup_date": pickupDate,
      "pickup_time": pickupTime,
    };

    try {
      final String url = ApiUrl.rescheduleOrder;
      final fullUrl = "https://www.oncash.in$url";

      print("Reschedule API URL: $fullUrl");
      print("Request body (form-data): $body");

      // Create multipart request
      final request = http.MultipartRequest('POST', Uri.parse(fullUrl));

      // Add headers
      request.headers.addAll({
        "Accept": "application/json",
        "Authorization": "Bearer ${SessionStorage.token}",
        // Note: Do NOT set Content-Type manually when using MultipartRequest
        // It will be set automatically with boundary
      });

      // Add form fields (this is what makes it form-data)
      body.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // Send the request
      final streamedResponse = await request.send();

      // Convert to normal response so we can read body easily
      final response = await http.Response.fromStream(streamedResponse);

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        if (decoded != null && decoded['success'] == true) {
          // Refresh detail BEFORE closing the sheet
          await HistoryController.to.orderDetail(orderId);
          Get.back();
          Get.snackbar(
            "Success",
            decoded['message'] ?? 'Order Rescheduled Successfully',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
        } else {
          if (decoded['message'] == 'Invalid or expired token') {
            SessionStorage.clearAll();
          }
        }
      } else {
        Get.snackbar(
          "Error",
          "Server error: ${response.statusCode}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e, stackTrace) {
      print("Reschedule error: $e\n$stackTrace");
    } finally {
      isLoading.value = false;
    }
  }

  // 3. Updated viewSummary API function with manual fallback parsing (because API returns "yes_question_details" but model expects "qaDetails")
  Future<void> viewSummary(String orderId) async {
    isLoading.value = true;
    try {
      final response = await ApiService.getWithToken(
        "${ApiUrl.viewSummary}?order_id=$orderId",
      );

      if (response != null && response['success'] == true) {
        viewSummaryResponseModel = OrderSummaryResponseModel.fromJson(response);
      } else {
        if (response['message'] == 'Invalid or expired token') {
          SessionStorage.clearAll();
        }
      }
    } catch (e) {
      debugPrint("viewSummary error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // ──────────────────────────────────────────────
  //  Reset everything
  // ──────────────────────────────────────────────
  void resetAll() {
    isLoading.value = false;
    isAttributesLoading.value = false;
    fromCat.value = false;
    fromBrand.value = false;
    selectedCategoryId.value = 0;
    internalCategoryId.value = 0;
    selectedBrandId.value = 0;
    selectedSeriesId.value = 0;
    selectedModelId.value = 0;

    selectedCapacityIndex.value = "";
    selectedCapacityValue.value = "";
    searchQuery.value = "";
    deviceName.value = "";
    deviceUrl.value = "";
    capacity.value = "";

    enteredUpiId.value = '';
    enteredAccHolder.value = '';
    enteredBankName.value = '';
    enteredAccNo.value = '';
    enteredIfsc.value = '';

    selectedPickupDate.value = DateTime.now();
    selectedTimeSlotIndex.value = -1;

    searchController.clear();
    promoController.clear();

    modelSeriesList.clear();
    filteredModels.clear();

    brandResponseModel = AllBrandsResponseModel();
    deviceModelResponseModel = DeviceModelResponseModel();
    variantResponseModel = VariantResponseModel();
    categoryResponseModel = AllCategoriesResponseModel();
    qaResponseModel = QaResponseModel();
    atrributr = AttributesResponseModel();
    summaryResponseModel = SummaryResponseModel();

    groupTwoAttributeData.value = AttributesResponseModel();
    groupThreeAttributeData.value = AttributesResponseModel();
    groupFourAttributeData.value = AttributesResponseModel();
    groupFiveAttributeData.value = AttributesResponseModel();

    currentQaAnswers.clear();
    currentFieldAnswers.clear();
    qaQuestions.clear();

    basePrice.value = "";
    finalPrice.value = "";

    print("SellGadgetsController → FULL RESET COMPLETED");
  }
}

class GadgetCategory {
  final String title;
  final String imageUrl;

  GadgetCategory({required this.title, required this.imageUrl});
}
