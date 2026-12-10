import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:oncash_customer/model/notification_response.dart';
import 'package:oncash_customer/utils/common_import.dart';

class HomeController extends GetxController {
  static HomeController get to => Get.put(HomeController());
  Position? currentPosition;
  Rx<String> currentLocation = "Fetching location...".obs;
  final searchController = TextEditingController();
  RxList<String> homeList = <String>[
    "Doorstep Pickup",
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
    if (SessionStorage.isLoggedIn == true) {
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
          currentLocation.value =
              '\t\t${place.locality} | ${place.subLocality}\t\t';
        } else {
          currentLocation.value = "Not Found";
        }
      } else {
        currentLocation.value = "Failed to get location.";
      }
    } catch (e) {
      appLog("Location Error: $e");
      currentLocation.value = "Failed to get location.";
    }
  }

  Future<Position?> getCurrentLatLong() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      return position;
    } catch (e) {
      appLog("Get Position Error: $e");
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
      appLog("Get Categories Error: $e");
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
      appLog("Get Brands Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// Sends an OTP. Returns true when the server accepted the request.
  Future<bool> handleLogin(String phone) async {
    try {
      isLoading.value = true;
      final response = await ApiService.get("${ApiUrl.login}?phone=$phone");

      if (response != null && response['success'] == true) {
        Get.snackbar("OTP Sent", "We have sent an OTP to +91 $phone.");
        return true;
      } else {
        final String errorMessage = response is Map
            ? (response['message']?.toString() ?? "Failed to send OTP")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      appLog("Handle Login Error: $e");
      Get.snackbar("Error", "Could not send the OTP. Please try again.");
    } finally {
      isLoading.value = false;
    }
    return false;
  }

  /// Returns true only when the OTP is correct and the session is saved.
  Future<bool> verifyOtp(String phone, String otp) async {
    try {
      isLoading.value = true;

      final response = await ApiService.get(
        "${ApiUrl.verifyOtp}?phone=$phone&otp=$otp",
      );

      if (response != null && response['success'] == true) {
        final String? token = response['token'] as String?;
        final String userId = (response['user_id'] ?? '').toString();

        if (token != null && token.isNotEmpty) {
          await SessionStorage.saveLoginData(token: token, userId: userId);
          await SessionStorage.savePhone(phone: phone);

          // Fetch Name from Third Party API
          await _fetchNameFromMobile(phone);

          appLog("OTP Verified | Name: ${SessionStorage.name}");
          updateFCM();
          return true;
        } else {
          Get.snackbar(
            "Error",
            "Login failed. Please try again.",
            backgroundColor: Colors.red,
          );
        }
      } else {
        final message = response is Map
            ? response['message']?.toString()
            : null;
        Get.snackbar(
          "Invalid OTP",
          message ?? "The OTP you entered is incorrect. Please try again.",
        );
      }
    } catch (e) {
      appLog("Verify OTP Error: $e");
      Get.snackbar("Error", "Could not verify the OTP. Please try again.");
    } finally {
      isLoading.value = false;
    }
    return false;
  }

  // Global variable to store DeepVue Access Token
  String? accessDeepVueToken;
  // ==================== GET ACCESS TOKEN ====================
  Future<String?> getAccessToken() async {
    try {
      final Uri url = Uri.parse("https://production.deepvue.tech/v1/authorize");

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          "client_id": "9d9c1b41eb",
          "client_secret": "538b83843fe34e87b6525c65c8dc18b1",
        },
      );

      appLog("Access Token Status: ${response.statusCode}");
      appLog("Access Token Response: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['access_token'] != null) {
          accessDeepVueToken = data['access_token'].toString();
          appLog("✅ DeepVue Access Token Saved Successfully");
          return accessDeepVueToken;
        }
      } else {
        appLog("❌ Failed to get access token: ${response.body}");
      }
    } catch (e) {
      appLog("Access Token Error: $e");
    }
    return null;
  }

  // ==================== FETCH NAME USING ACCESS TOKEN ====================
  Future<void> _fetchNameFromMobile(String phone) async {
    try {
      isLoading.value = true;

      // Step 1: Get Access Token if needed
      if (accessDeepVueToken == null || accessDeepVueToken!.isEmpty) {
        await getAccessToken();
      }

      if (accessDeepVueToken == null || accessDeepVueToken!.isEmpty) {
        await SessionStorage.saveName(name: "User");
        return;
      }

      const String deepViewBaseUrl = "https://production.deepvue.tech";

      // ✅ FIXED: Use mobile_number instead of phone
      final String url =
          "$deepViewBaseUrl/v1/mobile-intelligence/mobile-to-name?mobile_number=$phone";

      appLog("Calling Name API: $url");

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessDeepVueToken',
          'x-api-key': '538b83843fe34e87b6525c65c8dc18b1',
        },
      );

      appLog("Name API Status: ${response.statusCode}");
      appLog("Name API Response: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['code'] == 200 && data['data'] != null) {
          final String name = data['data']['name']?.toString().trim() ?? "User";

          await SessionStorage.saveName(name: name);
          appLog("✅ Name fetched successfully: $name");
          return;
        }
      }

      appLog("❌ Name API failed with status: ${response.statusCode}");
      await SessionStorage.saveName(name: "User");
    } catch (e) {
      appLog("Name Fetch Error: $e");
      await SessionStorage.saveName(name: "User");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateFCM() async {
    try {
      isLoading.value = true;
      final body = {"firebase_token": SessionStorage.fcmToken};
      appLog(
        "📡 Sending FCM/APNS token to backend ---- ${SessionStorage.fcmToken}",
      );
      final response = await ApiService.postWithToken(ApiUrl.updateFCM, body);
      if (response['success'] == true) {
        appLog("✅ FCM token updated successfully");
      }
      // else {
      //   if(response['message'] == 'Invalid or expired token'){
      //     SessionStorage.clearAll();
      //
      //   }
      // }
    } catch (e) {
      appLog("❌ FCM Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getNotificationList() async {
    try {
      isLoading.value = true;
      final response = await ApiService.getWithToken(ApiUrl.notification);
      appLog("Response body: $response");
      if (response['success'] == true) {
        notification = NotificationResponseModel.fromJson(response);
        isLoading.value = false;
      } else {
        isLoading.value = false;
        if (response['message'] == 'Invalid or expired token') {
          SessionStorage.clearAll();
        }
      }
    } catch (e) {
      appLog("List -----  $e");
    } finally {
      isLoading.value = false;
    }
  }
}
