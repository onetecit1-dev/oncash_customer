class ApiConfig {
  static const String baseUrl = 'https://www.oncash.in';
}

class ApiUrl {
  static const String allBrands = '/ajax/customer-app/model/all_brands.php';
  static const String allCategory = '/ajax/customer-app/model/all_category.php';
  static const String getBrand = '/ajax/customer-app/model/get_brands.php';
  static const String getCategory = '/ajax/customer-app/model/get_category.php';
  static const String model = '/ajax/customer-app/model/model_list.php';
  static const String modelVariant =
      '/ajax/customer-app/model/select_variant.php';
  static const String getQA = '/ajax/customer-app/qa/get_qa.php';
  static const String getAttribute =
      '/ajax/customer-app/qa/get_filtered_attributes.php';
  static const String login = '/ajax/customer-app/authenticate/get_otp.php';
  static const String verifyOtp =
      '/ajax/customer-app/authenticate/verify_otp.php';
  static const String orderList = '/ajax/customer-app/orders/orders.php';
  static const String orderDetail =
      '/ajax/customer-app/orders/order_details.php';
  static const String fetchProfile =
      '/ajax/customer-app/profile/fetch_profile.php';
  static const String updateProfile =
      '/ajax/customer-app/profile/update_profile.php';
  static const String faq = '/ajax/customer-app/general/faq.php';
  static const String customerSupport =
      '/ajax/customer-app/general/concaact_us.php';
  static const String deleteAcc =
      '/ajax/customer-app/profile/delete_account.php';
  static const String logout = '/ajax/customer-app/profile/logout.php';
  static const String becomeAPartner = '/ajax/mail/become_a_partner.php';
  static const String changeAddress =
      '/ajax/customer-app/profile/update_address.php';
  static const String putInCart = '/ajax/put_in_cart.php';
  static const String promoCode =
      '/ajax/customer-app/calculation/promocode.php';
  static const String fetchAddress =
      '/ajax/customer-app/profile/fetch_address.php';
  static const String fetchPayment =
      '/ajax/customer-app/profile/fetch_payments.php';
  static const String bookPickUp = '/ajax/cart_to_order.php';
  static const String notification =
      '/ajax/customer-app/notification/notificaiton_list.php';
  static const String rescheduleOrder =
      '/ajax/customer-app/orders/reshedule.php';
  static const String defaultAddress =
      '/ajax/customer-app/profile/set_default_address.php';
  static const String cancelReason =
      '/ajax/customer-app/orders/cancel_reason.php';
  static const String cancelOrder =
      '/ajax/customer-app/orders/cancel_order.php';
  static const String feedback = '/ajax/customer-app/general/add_feedback.php';
  static const String viewSummary =
      '/ajax/customer-app/orders/view_summary.php';
  static const String aboutUs = '/ajax/customer-app/general/about-us.php';
  static const String termsAndConditions =
      '/ajax/customer-app/general/terms%26condition.php';
  static const String updateFCM =
      '/ajax/customer-app/profile/update_firebase_token.php';
}
