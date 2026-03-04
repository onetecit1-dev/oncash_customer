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

  final Rx<HistoryTab> selectedTab = HistoryTab.pending.obs; // Default to first tab

  final RxBool isLoading = false.obs;
  final RxBool isButtonClicked = false.obs;
  final RxBool isCart = false.obs;
  final selectedTabIndex = 0.obs;

  final TextEditingController feedbackController = TextEditingController();
  final orderResponseModel = OrderResponseModel().obs;
  final orderDetailResponseModel = OrderDetailResponseModel().obs;
  CancelResponseModel cancelResponseModel = CancelResponseModel();
  final TextEditingController cancelReason = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    getCancelReason();
  }

  Future<void> orderList(String? type, String? status) async {
    try {
      isLoading.value = true;

      final response = await ApiService.getWithToken("${ApiUrl.orderList}?type=$type&status=$status");

      if (response['success'] == true) {
        orderResponseModel.value = OrderResponseModel.fromJson(response);
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed receive List")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
        orderResponseModel.value.data = []; // Clear on error
      }
    } catch (e) {
      debugPrint("List -----  $e in orderList");
      orderResponseModel.value.data = [];
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> orderDetail(String id) async {
    try {
      isLoading.value = true;

      final response = await ApiService.getWithToken("${ApiUrl.orderDetail}?order_id=$id");

      if (response['success'] == true) {
        orderDetailResponseModel.value = OrderDetailResponseModel.fromJson(response);
        if (Get.currentRoute != '/history_detail') {
          Get.toNamed('/history_detail');
        }
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed receive List")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("List -----  $e in orderDetail");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getCancelReason() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(
        ApiUrl.cancelReason,
      );
      if (response != null && response['success'] == true) {
        print("cancelReason response: $response");
        cancelResponseModel = CancelResponseModel.fromJson(response);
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

  Future<void> cancelOrder(String id,) async {
    try {
      print("id ${id}, cancelReason ${cancelReason.text}");
      isLoading.value = true;
      final response = await ApiService.getWithToken("${ApiUrl.cancelOrder}?order_id=$id&cancel_reason=${cancelReason.text}");
      if (response['success'] == true) {
        BottomNavController.to.changeIndex(2);
        HistoryController.to.orderList("order", "pending");
        Get.back();
        Get.snackbar("Success", response['message']);
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed receive List")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("List -----  $e in orderDetail");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> feedBack() async {
    final body = {
      "feedback": feedbackController.text.trim()
    };
    try {
      isLoading.value = true;
      final response = await ApiService.postWithToken(ApiUrl.feedback,body);
      if (response['success'] == true) {
        Get.snackbar("Success", response['message']);
        Get.back();
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed receive List")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("List -----  $e in orderDetail");
    } finally {
      isLoading.value = false;
    }
  }

}
