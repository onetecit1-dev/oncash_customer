import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:oncash_customer/api_service/api_service.dart';
import 'package:oncash_customer/api_service/api_url.dart';
import 'package:oncash_customer/model/all_brands_response_model.dart';
import 'package:oncash_customer/model/all_categories_response_model.dart';
import 'package:oncash_customer/model/notification_response.dart';
import 'package:oncash_customer/screens/profile_screens/controller/profile_controller.dart';
import 'package:oncash_customer/utils/common_import.dart';

class HomeController extends GetxController {
  static HomeController get to => Get.put(HomeController());

  Position? currentPosition;
  Rx<String> currentLocation = "Location Fetching...".obs;
  final searchController = TextEditingController();

  RxList<String> homeList = <String>[
    "DoorStep Pickup",
    "Reasonable Offer",
    "Instant Cash",
  ].obs;

  final RxBool isLoading = false.obs;
  AllCategoriesResponseModel allCategoriesResponseModel =
      AllCategoriesResponseModel();
  AllBrandsResponseModel allBrandsResponseModel = AllBrandsResponseModel();
  AllBrandsResponseModel brandResponseModel = AllBrandsResponseModel();
  NotificationResponseModel notification = NotificationResponseModel();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getLocation();
      getAllCategories();
      getAllBrands();
    });
    if(SessionStorage.isLoggedIn == true){
       ProfileController.to.getAddress();
      SellGadgetsController.to.fetchPayment();
      getNotificationList();
    }
  }

  Future<void> getLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          currentLocation.value = "Location permission denied";
          return;
        }
      }

      final position = await getCurrentLatLong();
      if (position != null) {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          currentLocation.value = '\t\t${place.locality} | ${place.subLocality}\t\t';
        } else {
          currentLocation.value = "Not Found";
        }
      } else {
        currentLocation.value = "Failed to get location.";
      }
    } catch (e) {
      debugPrint("Location Error: $e");
      currentLocation.value = "Failed to get location.";
    }
  }

  Future<Position?> getCurrentLatLong() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      return position;
    } catch (e) {
      debugPrint("Get Position Error: $e");
      return null;
    }
  }

  Future<void> getAllCategories() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiUrl.allCategory);

      if (response != null && response['success'] == true) {
        allCategoriesResponseModel = AllCategoriesResponseModel.fromJson(
          response,
        );
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load categories")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("Get Categories Error: $e");
      Get.snackbar("Error", "Failed to load categories");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getAllBrands() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiUrl.allBrands);

      if (response != null && response['success'] == true) {
        allBrandsResponseModel = AllBrandsResponseModel.fromJson(response);
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load brands")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("Get Brands Error: $e");
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> handleLogin(phone) async {
    try {
      isLoading.value = true;
      final response = await ApiService.get("${ApiUrl.login}?phone=$phone");

      if (response != null && response['success'] == true) {
        Get.snackbar("Success", response['success'] );

      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load categories")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {}
    finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp(String phone, String otp) async {
    try {
      isLoading.value = true;

      final response = await ApiService.get("${ApiUrl.verifyOtp}?phone=$phone&otp=$otp");

      if (response != null && response['success'] == true) {
        // Show proper success message from API
        Get.snackbar(
          "Success",
          response['message'] ?? "OTP verified successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
        );

        // Token is at root level (not inside 'data')
        final String? token = response['token'] as String?;

        // Explicitly convert user_id to String (API returns int)
        final String userId = (response['user_id'] ?? '').toString();

        if (token != null && token.isNotEmpty) {
          SessionStorage.saveLoginData(token: token, userId: userId);
          debugPrint("OTP Verified Successfully | Token: $token | User ID: $userId | Logged In: ${SessionStorage.isLoggedIn}");
          updateFCM();
        } else {
          Get.snackbar("Error", "Login successful but token missing", backgroundColor: Colors.red);
        }
      } else {
        // Handle API failure
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Invalid OTP")
            : "Invalid response from server";

        Get.snackbar("Error", errorMessage, backgroundColor: Colors.red);
      }
    } catch (e) {
      debugPrint("Verify OTP Error: $e");
      Get.snackbar("Error", "Failed to verify OTP. Please try again.", backgroundColor: Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateFCM() async {
    try {
      isLoading.value = true;
      final body = {
        "firebase_token": SessionStorage.fcmToken,
      };
      debugPrint("📡 Sending FCM/APNS token to backend ---- ${SessionStorage.fcmToken}");
      final response = await ApiService.postWithToken(
        ApiUrl.updateFCM,
        body,
      );
      if (response['success'] == true) {
        debugPrint("✅ FCM token updated successfully");
      }
      // else {
      //   if(response['message'] == 'Invalid or expired token'){
      //     SessionStorage.clearAll();
      //     Get.snackbar("Login", "Please Login to continue");
      //   }
      // }
    } catch (e) {
      debugPrint("❌ FCM Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getNotificationList() async {
    try {
      isLoading.value = true;
      final response = await ApiService.getWithToken(ApiUrl.notification);
      debugPrint("Response body: $response");
      if ( response['success'] == true) {
        notification  =  NotificationResponseModel.fromJson(response);
        isLoading.value = false;
      } else {
        isLoading.value = false;
         if(response['message'] == 'Invalid or expired token'){
           SessionStorage.clearAll();
           Get.snackbar("Login", "Please Login to continue");
         }
      }
    } catch (e) {
      debugPrint("List -----  $e");

    } finally {
      isLoading.value = false;
    }
  }
}
