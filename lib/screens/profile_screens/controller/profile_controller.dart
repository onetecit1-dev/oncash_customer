import 'dart:convert';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:oncash_customer/api_service/api_service.dart';
import 'package:oncash_customer/api_service/api_url.dart';
import 'package:oncash_customer/model/address_response_model.dart';
import 'package:oncash_customer/model/faQ_response_model.dart';
import 'package:oncash_customer/model/profile_response_model.dart';
import 'package:oncash_customer/model/terms_and_conditions.dart';
import 'package:oncash_customer/screens/home_screens/bottom_nav_bar.dart';
import 'package:oncash_customer/utils/common_import.dart';

class ProfileController extends GetxController {
  static ProfileController get to => Get.put(ProfileController());

  final Rx<ProfileResponseModel> profileResponseModel =
      ProfileResponseModel().obs;
  final Rx<FaQResponseModel> faqResponseModel = FaQResponseModel().obs;
  final Rx<AddressResponseModel> addressResponseModel =
      AddressResponseModel().obs;
  final Rx<AddressResponseModel> defaultAddress =
      AddressResponseModel().obs;
  final RxString supportPhoneNumber = "".obs;
  final RxString supportEmail = "".obs;

  RxString userName = ''.obs;
  RxString phoneNumber = ''.obs;
  RxString email = ''.obs;
  RxString otherPhone = ''.obs;
  RxString profileImageUrl = ''.obs;
  Rx<Uint8List?> profileImageBytes = Rx<Uint8List?>(null);
  Rx<Uint8List?> selectedImage = Rx<Uint8List?>(null);
  RxInt selectedAddressIndex = 0.obs;
  final RxString defaultFullAddress = ''.obs;

  BuildContext? context;

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
   if( SessionStorage.isLoggedIn == true) {
      fetchProfile();
      getFaQ();
      getCustomerSupport();
      getAddress();
    }

   getAbout();
   getTermsAndConditions();

  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;

      final response = await ApiService.getWithToken(ApiUrl.fetchProfile);

      if (response['success'] == true) {
        profileResponseModel.value = ProfileResponseModel.fromJson(response);
        final data = profileResponseModel.value.data;
        userName.value = data!.name!.trim();
        phoneNumber.value = data.phone != null ? '${data.phone}' : '';
        email.value = data.email ?? '';
        otherPhone.value = data.otherPhone ?? '';
        profileImageUrl.value = data.imageUrl ?? '';
        profileImageBytes.value = null;
        selectedImage.value = null;

        debugPrint("Profile fetched successfully");
      } else {
        if(response['message'] == 'Invalid or expired token'){
          SessionStorage.clearAll();
          Get.snackbar("Login", "Please Login to continue");
        }
      }
    } catch (e) {
      debugPrint("Fetch Profile Error: $e");
      Get.snackbar("Error", "Failed to load profile");
    } finally {
      isLoading.value = false;
    }
  }


// Existing detectMimeType (expanded slightly for safety)
  String detectMimeType(Uint8List bytes) {
    if (bytes.length < 4) return 'application/octet-stream';

    final headerBytes = bytes.sublist(0, bytes.length < 12 ? bytes.length : 12);
    final header = headerBytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    // JPEG (covers both .jpg and .jpeg)
    if (header.startsWith('ffd8ff')) {
      return 'image/jpeg';
    }

    // PNG
    if (header.startsWith('89504e470d0a1a0a')) {
      return 'image/png';
    }

    // Fallback
    return 'image/jpeg';
  }

  String getExtensionFromMime(String mimeType) {
    switch (mimeType) {
      case 'image/jpeg':
        return 'jpg'; // Standard extension (servers accept .jpg for JPEG)
      case 'image/png':
        return 'png';
      default:
        return 'jpg';
    }
  }

  Future<void> updateProfile({
    required String name,
    String? email,
    String? otherPhone,
    Uint8List? photoBytes,
  }) async {
    try {
      isLoading.value = true;

      final url = Uri.parse('${ApiConfig.baseUrl}${ApiUrl.updateProfile}');
      final token = SessionStorage.token;

      final request = http.MultipartRequest('POST', url);

      // Headers
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });

      // RAW JSON BODY
      final jsonBody = {
        "name": name,
        if (email != null && email.isNotEmpty) "email": email,
        if (otherPhone != null && otherPhone.isNotEmpty) "other_phone": otherPhone,
      };

      request.fields['data'] = jsonEncode(jsonBody);

      // IMAGE HANDLING (directly from bytes – no XFile needed)
      String? filename;
      String detectedMime = 'application/octet-stream';

      if (photoBytes != null) {
        detectedMime = detectMimeType(photoBytes);
        final fileExtension = getExtensionFromMime(detectedMime);

        // Define a proper filename with extension
        filename = 'profile_image.$fileExtension'; // e.g., profile_image.jpg or profile_image.png

        // Debug prints
        debugPrint("=== IMAGE DETAILS ===");
        debugPrint("Has image: true");
        debugPrint("Detected MIME type: $detectedMime");
        debugPrint("File extension: .$fileExtension");
        debugPrint("Filename used for upload: $filename");
        debugPrint("Image byte length: ${photoBytes.length} bytes");
        debugPrint("=====================");

        final multipartFile = http.MultipartFile.fromBytes(
          'image', // server field name
          photoBytes,
          filename: filename,
          contentType: MediaType.parse(detectedMime),
        );

        request.files.add(multipartFile);
      } else {
        debugPrint("Has image: false");
      }

      debugPrint("=== UPDATE PROFILE REQUEST ===");
      debugPrint("URL: $url");
      debugPrint("JSON BODY: ${jsonEncode(jsonBody)}");
      debugPrint("=================================");

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.body}");

      final responseData = jsonDecode(response.body);

      if (responseData['success'] == true) {
        Get.snackbar(
          "Success",
          responseData['message'] ?? "Profile updated successfully",
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
        );

        Get.until((route) => route.isFirst);
        BottomNavController.to.changeIndex(4);

        selectedImage.value = null;
        profileImageBytes.value = null;

        await fetchProfile();
      } else {
        if(responseData['message'] == 'Invalid or expired token'){
          SessionStorage.clearAll();
        }
      }
    } catch (e) {
      debugPrint("Update profile error: $e");
      Get.snackbar("Error", "Failed to update profile. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }



  void clearSelectedImage() {
    selectedImage.value = null;
    profileImageBytes.value = null;
  }

  Future<void> getFaQ() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiUrl.faq);
      if (response != null && response['success'] == true) {
        faqResponseModel.value = FaQResponseModel.fromJson(response);
        isLoading.value = false;
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load brands")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e) {
      debugPrint("Get Brand Error: $e");
      Get.snackbar("Error", "Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }
  // For About Us
  RxString aboutUsText = ''.obs;

 TermsAndConditionsResponseModel termsAndConditionsResponseModel = TermsAndConditionsResponseModel();

  Future<void> getAbout() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiUrl.aboutUs);

      if (response != null && response['success'] == true) {
        final dataList = response['data'] as List<dynamic>?;
        if (dataList != null && dataList.isNotEmpty) {
          aboutUsText.value = dataList.join('\n\n');
        }
      } else {
        Get.snackbar("Error", response?['message'] ?? "Failed to load about us");
      }
    } catch (e) {
      debugPrint("Get About Error: $e");
      Get.snackbar("Error", "Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getTermsAndConditions() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiUrl.termsAndConditions);

      if (response != null && response['status'] == "success") {
        final data = response['data'] as Map<String, dynamic>?;
        termsAndConditionsResponseModel = TermsAndConditionsResponseModel.fromJson(data ?? {});

      } else {
        Get.snackbar("Error", response?['message'] ?? "Failed to load terms");
      }
    } catch (e) {
      debugPrint("Get Terms Error: $e");
      Get.snackbar("Error", "Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> getCustomerSupport() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiUrl.customerSupport);
      if (response != null && response['status'] == true) {
        final data = response['data'] as Map<String, dynamic>? ?? {};
        supportEmail.value =
            data['corporate_email']?.toString() ?? "support@oncash.in";
        supportPhoneNumber.value = data['company_whatsapp']?.toString() ?? "";
        print(
          "Customer Support data loaded: "
          "Email = ${supportEmail.value}, "
          "Phone/WhatsApp = ${supportPhoneNumber.value}",
        );
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load support details")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e, stack) {
      debugPrint("Get Customer Support Error: $e\n$stack");
      Get.snackbar("Error", "Something went wrong. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getAddress() async {
    try {
      isLoading.value = true;
      final response = await ApiService.getWithToken(ApiUrl.fetchAddress);
      if (response != null && response['success'] == true) {
        addressResponseModel.value = AddressResponseModel.fromJson(response);
        final addresses = addressResponseModel.value.data ?? [];
        if (addresses.isEmpty) {
          userName.value = '';
          phoneNumber.value = '';
          defaultFullAddress.value = '';
          defaultAddress.value = AddressResponseModel();
          return;
        }
        // Find default address (isDefault == true), fallback to first
        final defaultAddrObj = addresses.firstWhere(
              (addr) => addr.isDefault == true,
          orElse: () => addresses[0],
        );

        // Set name & phone (used in other places)
        userName.value = defaultAddrObj.name ?? '';
        phoneNumber.value = defaultAddrObj.mobileNo ?? '';

        // ←←← NEW: Build and store full default address string
        final List<String> addressParts = [
          defaultAddrObj.address ?? '',
          if (defaultAddrObj.landmark != null && defaultAddrObj.landmark!.trim().isNotEmpty)
            defaultAddrObj.landmark!.trim(),
          defaultAddrObj.state ?? '',
          if (defaultAddrObj.pincode != null && defaultAddrObj.pincode!.trim().isNotEmpty)
            defaultAddrObj.pincode!.trim(),
        ];

        defaultFullAddress.value = addressParts
            .where((part) => part.trim().isNotEmpty)
            .join(', ');

        // Optional: Also store the single default address as a model (for full object access)
        defaultAddress.value = AddressResponseModel(
          success: addressResponseModel.value.success,
          message: addressResponseModel.value.message,
          data: [defaultAddrObj],
        );
        isLoading.value = false;
        print("Address from Profile -------------- ${defaultFullAddress.value} ${userName.value} ${phoneNumber.value}");
      } else {
        isLoading.value = false;
        if(response['message'] == 'Invalid or expired token'){
          SessionStorage.clearAll();
          Get.snackbar("Login", "Please Login to continue");
        }
      }
    } catch (e, stack) {
      isLoading.value = false;
      debugPrint("getAddress Error: $e\n$stack");
      Get.snackbar("Error", "Something went wrong. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get(ApiUrl.deleteAcc);
      if (response != null && response['status'] == true) {
        SellGadgetsController.to.resetAll();
        Get.offAllNamed('/nav_bar');
        SessionStorage.clearAll();
      } else {
        final String errorMessage = response is Map<String, dynamic>
            ? (response['message'] ?? "Failed to load support details")
            : "Invalid response from server";
        Get.snackbar("Error", errorMessage);
      }
    } catch (e, stack) {
      debugPrint("Get Customer Support Error: $e\n$stack");
      Get.snackbar("Error", "Something went wrong. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> makeAddressAsDefault(String id) async {
    final body = {
      "id": id
    };
    try {
      isLoading.value = true;
      final response = await ApiService.postWithToken(ApiUrl.defaultAddress, body,
      );
      if (response != null && response['success'] == true) {
        Get.snackbar("Success", response['message'] ?? "Address set as default");
      } else {
        if(response['message'] == 'Invalid or expired token'){
          SessionStorage.clearAll();
          Get.snackbar("Login", "Please Login to continue");
        }
      }
    } catch (e, stack) {
      debugPrint("Get Customer Support Error: $e\n$stack");
      Get.snackbar("Error", "Something went wrong. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addNewAddress({
    required String name,
    required String mobileNo,
    String? alternateMobNo,
    String? landmark,
    required String addressType,
    required String state,
    required String pincode,
    required String address,
  }) async {
    try {
      isLoading.value = true;

      final Map<String, dynamic> body = {
        "name": name.trim(),
        "mobile_no": mobileNo.trim(),
        if (alternateMobNo != null && alternateMobNo.trim().isNotEmpty)
          "alternate_mob_no": alternateMobNo.trim(),
        if (landmark != null && landmark.trim().isNotEmpty)
          "landmark": landmark.trim(),
        "address_type": addressType.toUpperCase(),
        "state": state.trim(),
        "pincode": pincode.trim(),
        "address": address.trim(),
      };
      debugPrint("Adding address with payload: $body");
      final response = await ApiService.postWithToken(
        ApiUrl.changeAddress,
        body,

      );
      print("ADDRESS BODY ${body}");
      if (response != null && response['success'] == true) {
        Get.snackbar(
          "Success",
          response['message'] ?? "Address added successfully",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        Get.back();
        SellGadgetsController.to.resetAll();
        Get.offAllNamed('/nav_bar');
      } else {
        if(response['message'] == 'Invalid or expired token'){
          SessionStorage.clearAll();
          Get.snackbar("Login", "Please Login to continue");
        }
      }
    } catch (e) {
      debugPrint("Add Address Error: $e");
      Get.snackbar("Error", "Failed to add address. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }
}

class AddressModel {
  final String? id; // from backend if exists
  final String label;
  final String name;
  final String phone;
  final String fullAddress;
  final String? address; // raw address line
  final String? landmark;
  final String? addressType; // HOME, WORK, etc.
  final String? state;
  final String? pincode;
  final bool isDefault;

  AddressModel({
    this.id,
    required this.label,
    required this.name,
    required this.phone,
    required this.fullAddress,
    this.address,
    this.landmark,
    this.addressType,
    this.state,
    this.pincode,
    this.isDefault = false,
  });
}
