import 'package:get/get.dart';
import 'package:oncash_customer/api_service/api_service.dart';
import 'package:oncash_customer/api_service/api_url.dart';
import 'package:oncash_customer/model/cancel_reason_response_model.dart';
import 'package:oncash_customer/model/order_detail_response_model.dart';
import 'package:oncash_customer/model/order_response_mdoel.dart';
import 'package:oncash_customer/screens/home_screens/bottom_nav_bar.dart';
import 'package:oncash_customer/utils/common_import.dart';

enum HistoryTab { completed, cancelled, pending }

class HistoryController extends GetxController {
  static HistoryController get to => Get.find<HistoryController>();

  final Rx<HistoryTab> selectedTab = HistoryTab.pending.obs;
  final RxBool isLoading = false.obs;
  final RxBool isButtonClicked = false.obs;
  final RxBool isCart = false.obs;
  final RxInt cartCount = 0.obs;
  final selectedTabIndex = 0.obs;
  final RxBool isOrderExist = false.obs;

  final TextEditingController feedbackController = TextEditingController();
  final TextEditingController cancelReason = TextEditingController();

  final orderResponseModel = OrderResponseModel().obs;
  final orderDetailResponseModel = OrderDetailResponseModel().obs;
  CancelResponseModel cancelResponseModel = CancelResponseModel();

  @override
  void onInit() {
    super.onInit();
    getCancelReason();
    // Removed initial orderList call — screen's initState now handles proper initial load
  }

  Future<void> orderList(String? type, String? status) async {
    if (SessionStorage.isLoggedIn != true) return;

    try {
      isLoading.value = true;
      final response = await ApiService.getWithToken(
          "${ApiUrl.orderList}?type=$type&status=$status");

      if (response['success'] == true) {
        orderResponseModel.value = OrderResponseModel.fromJson(response);

        if (type == 'cart') {
          cartCount.value = orderResponseModel.value.data?.length ?? 0;
        }
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to receive List")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
        orderResponseModel.value.data = [];
      }
    } catch (e) {
      debugPrint("List ----- $e in orderList");
      orderResponseModel.value.data = [];
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> orderDetail(String id) async {
    try {
      isLoading.value = true;
      final response = await ApiService.getWithToken(
          "${ApiUrl.orderDetail}?order_id=$id");

      if (response['success'] == true) {
        orderDetailResponseModel.value =
            OrderDetailResponseModel.fromJson(response);
        if (Get.currentRoute != '/history_detail') {
          Get.toNamed('/history_detail');
        }
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to receive details")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("List ----- $e in orderDetail");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getCancelReason() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiUrl.cancelReason);
      if (response != null && response['success'] == true) {
        cancelResponseModel = CancelResponseModel.fromJson(response);
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load cancel reasons")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("getCancelReason error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> cancelOrder(String id) async {
    try {
      isLoading.value = true;
      final response = await ApiService.getWithToken(
          "${ApiUrl.cancelOrder}?order_id=$id&cancel_reason=${cancelReason.text}");

      if (response['success'] == true) {
        BottomNavController.to.changeIndex(2);
        orderList("order", "pending");
        Get.back();
        Get.snackbar("Success", response['message']);
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to cancel order")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("cancelOrder error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> feedBack() async {
    final body = {"feedback": feedbackController.text.trim()};
    try {
      isLoading.value = true;
      final response = await ApiService.postWithToken(ApiUrl.feedback, body);
      if (response['success'] == true) {
        Get.snackbar("Success", response['message']);
        Get.back();
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to submit feedback")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("feedBack error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void clearAllData() {
    orderResponseModel.value = OrderResponseModel();
    orderDetailResponseModel.value = OrderDetailResponseModel();
    cancelResponseModel = CancelResponseModel();
    feedbackController.clear();
    cancelReason.clear();
    selectedTab.value = HistoryTab.pending;
    selectedTabIndex.value = 0;
    isButtonClicked.value = false;
    isCart.value = false;
    isOrderExist.value = false;
    cartCount.value = 0;
  }
}