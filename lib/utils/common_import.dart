// lib/utils/common_export.dart
// Common barrel file - export this single file in most screens/widgets

// Flutter & Dart core
import 'package:get_storage/get_storage.dart';

export 'package:flutter/material.dart';
export 'package:flutter/services.dart';
export 'dart:io';
export 'dart:async';
export 'package:oncash_customer/utils/colors.dart';
export 'package:oncash_customer/utils/price_format.dart';
export 'package:oncash_customer/utils/app_log.dart';
export 'package:oncash_customer/components/cached_network_image.dart';

// GetX - Core & Navigation (most commonly used)
export 'package:get/get_core/src/get_main.dart';
export 'package:get/get_instance/src/extension_instance.dart';
export 'package:get/get_state_manager/src/simple/get_controllers.dart';
export 'package:get/get_navigation/src/extension_navigation.dart';
export 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
export 'package:get/get_rx/src/rx_types/rx_types.dart';

// App-specific common utilities & components
export 'package:oncash_customer/components/common_appbar.dart';
export 'package:oncash_customer/components/common_text.dart';

// Third-party packages
export 'package:image_picker/image_picker.dart';
export 'package:url_launcher/url_launcher_string.dart';
export 'package:connectivity_plus/connectivity_plus.dart';
export 'package:get/get_navigation/src/snackbar/snackbar.dart';
export 'package:oncash_customer/screens/common_search_screen.dart';
export 'package:oncash_customer/components/common_loader.dart';

// Controllers (commonly used across screens)
export 'package:oncash_customer/screens/sell_screens/controller/sell_controller.dart';
export 'package:google_fonts/google_fonts.dart';
export 'package:oncash_customer/components/common_search.dart';
export 'package:oncash_customer/components/common_textfield.dart';
export 'package:oncash_customer/screens/home_screens/controllers/home_controller.dart';

// Main navigation & root screens (useful in main.dart and deep links)
export 'package:get/get_instance/src/bindings_interface.dart';
export 'package:get/get_navigation/src/root/get_material_app.dart';
export 'package:get/get_navigation/src/routes/get_route.dart';

// Home module screens
export 'package:oncash_customer/screens/history_screens/history_list.dart';
export 'package:oncash_customer/screens/home_screens/home_screen.dart';
export 'package:oncash_customer/screens/profile_screens/profile_screen.dart';
export 'package:oncash_customer/screens/sell_screens/sell_gadgets_screen.dart';
export 'package:oncash_customer/components/common_view_all_button.dart';

export 'package:dotted_border/dotted_border.dart';
export 'package:oncash_customer/components/common_button.dart';
export 'package:oncash_customer/screens/sell_screens/summary_screen.dart';

export 'package:oncash_customer/model/all_brands_response_model.dart';
export 'package:oncash_customer/model/search_response_model.dart';
export 'dart:convert';
export 'package:oncash_customer/api_service/api_service.dart';
export 'package:oncash_customer/api_service/api_url.dart';
export 'package:oncash_customer/model/address_response_model.dart';

export 'package:oncash_customer/model/attributes_response_model.dart';
export 'package:oncash_customer/model/device_model_response_model.dart';
export 'package:oncash_customer/model/qa_response_model.dart';
export 'package:oncash_customer/model/summary_response_model.dart';
export 'package:oncash_customer/screens/profile_screens/controller/profile_controller.dart';
export 'package:oncash_customer/screens/profile_screens/manage_address.dart';
export 'package:oncash_customer/model/all_categories_response_model.dart';
export 'package:oncash_customer/model/variant_response_model.dart';

class SessionStorage {
  static final GetStorage _storage = GetStorage('persistent_auth_box');

  // Keys
  static const String _tokenKey = 'token';
  static const String _userId = 'user_id';
  static const String _phone = 'phone';
  static const String _nameKey = 'user_name'; // ← NEW
  static const String _fcmTokenKey = 'fcm_token';

  // Save session data
  static Future<void> saveLoginData({
    required String token,
    required String userId,
  }) async {
    await _storage.write(_tokenKey, token);
    await _storage.write(_userId, userId);
  }

  static Future<void> savePhone({required String phone}) async {
    await _storage.write(_phone, phone);
  }

  // NEW: Save fetched name
  static Future<void> saveName({required String name}) async {
    await _storage.write(_nameKey, name);
  }

  // Getters
  static String? get token => _storage.read(_tokenKey);
  static String? get fcmToken => _storage.read(_fcmTokenKey);
  static String? get phone => _storage.read(_phone);
  static String? get userId => _storage.read(_userId);
  static String? get name => _storage.read(_nameKey); // ← NEW

  // Check if user is logged in
  static bool get isLoggedIn => token != null && token!.isNotEmpty;

  // Clear all session data (logout)
  static Future<void> clearAll() async {
    final String? fcmToken = _storage.read(_fcmTokenKey);
    await _storage.erase();

    if (fcmToken != null && fcmToken.isNotEmpty) {
      await _storage.write(_fcmTokenKey, fcmToken);
    }
  }

  // Save FCM token separately
  static Future<void> saveFcmToken(String token) async {
    await _storage.write(_fcmTokenKey, token);
  }
}
