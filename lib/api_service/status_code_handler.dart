
import 'package:oncash_customer/utils/common_import.dart';
class StatusCodeHandler {
  static bool handle(int code) {
    switch (code) {
      case 200:
        return true;
      case 201:
        return true;
      case 400:
        Get.snackbar(
          "Error",
          'Please check your input.',
          backgroundColor: AppColors.lightRed,
        );
        break;
      case 401:
        break;
      case 403:
        print("Access Forbidden. Contact support.");
        Get.snackbar(
          "Error",
          'Access Forbidden. Contact support.',
          backgroundColor: AppColors.lightRed,
        );
        break;
      case 404:
        Get.snackbar(
          "Error",
          'Not Found. Please try again later.',
          backgroundColor: AppColors.lightRed,
        );
        break;
      case 500:
        Get.snackbar(
          "Error",
          'Internal Server Error. Try again later.',
          backgroundColor: AppColors.lightRed,
        );
        break;
      default:
        print('Unexpected error occurred (code: $code)');
        Get.snackbar(
          "Error",
          'Unexpected error occurred, Try Again Later',
          backgroundColor: AppColors.lightRed,
        );
        break;
    }
    return false;
  }
}
