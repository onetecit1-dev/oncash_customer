import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_storage/get_storage.dart';
import 'package:oncash_customer/screens/history_screens/controller/history_controller.dart';
import 'package:oncash_customer/screens/history_screens/history_detail_view.dart';
import 'package:oncash_customer/screens/home_screens/bottom_nav_bar.dart';
import 'package:oncash_customer/screens/profile_screens/about_us.dart';
import 'package:oncash_customer/screens/profile_screens/become_partner.dart';
import 'package:oncash_customer/screens/profile_screens/customer_support.dart';
import 'package:oncash_customer/screens/profile_screens/edit_profile_screen.dart';
import 'package:oncash_customer/screens/profile_screens/faq.dart';
import 'package:oncash_customer/screens/profile_screens/termsAndConditions.dart';
import 'package:oncash_customer/screens/sell_screens/complete_order.dart';
import 'package:oncash_customer/screens/sell_screens/order_placed_success.dart';
import 'package:oncash_customer/screens/sell_screens/sell_brand.dart';
import 'package:oncash_customer/screens/sell_screens/sell_model_or_series.dart';
import 'package:oncash_customer/screens/sell_screens/sell_qa_screens.dart';
import 'package:oncash_customer/screens/sell_screens/sell_variant.dart';
import 'package:oncash_customer/screens/splash_screen.dart';
import 'package:oncash_customer/utils/common_import.dart';
import 'package:oncash_customer/utils/network_connection.dart';
import 'package:permission_handler/permission_handler.dart';
import 'firebase_options.dart';

// =============================
// LOCAL NOTIFICATION PLUGIN
// =============================
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

/// =============================
/// BACKGROUND HANDLER
/// =============================
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('📩 BG Message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initNoInternetListener();
  await GetStorage.init('persistent_auth_box');
  print("Session Storage ${SessionStorage.token}");
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  // Android 13+ notification permission
  if (Platform.isAndroid || Platform.isIOS) {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      await Permission.notification.request();
    }
  }
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Init local notifications
  await _initLocalNotifications();

  runApp(const MyApp());

  // Unified FCM init (Android + iOS)
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _initUnifiedFCM();
  });
}

/// =============================
/// LOCAL NOTIFICATION INIT
/// =============================
Future<void> _initLocalNotifications() async {
  const AndroidInitializationSettings androidInit =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );

  const InitializationSettings initSettings = InitializationSettings(
    android: androidInit,
    iOS: iosInit,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      debugPrint('Notification tapped: ${response.payload}');
    },
  );

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'Used for important notifications',
    importance: Importance.max,
    playSound: true,
  );

  final androidPlugin = flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  await androidPlugin?.createNotificationChannel(channel);
}

/// =============================
/// 🔥 UNIFIED FCM (ANDROID + IOS)
/// =============================
Future<void> _initUnifiedFCM() async {
  try {
    debugPrint('🔥 Unified FCM init');

    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('🔐 Permission status: ${settings.authorizationStatus}');

    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional) {
      debugPrint('🚫 Notifications not authorized');
      return;
    }

    // iOS foreground presentation
    if (Platform.isIOS) {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );
    }

    // Token refresh
    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      debugPrint('🔄 FCM Token refreshed');
      await _storeAndSendToken(token);
    });

    // Initial token
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null && token.isNotEmpty) {
      debugPrint('✅ FCM Token: $token');
      await _storeAndSendToken(token);
    }

    // Handlers
    FirebaseMessaging.onMessage.listen(_showLocalNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    debugPrint('✅ Unified FCM ready');
  } catch (e) {
    debugPrint('❌ Push init error: $e');
  }
}

/// =============================
/// STORAGE + SEND
/// =============================
Future<void> _storeAndSendToken(String token) async {
  final platform = Platform.isIOS ? 'ios' : 'android';

  debugPrint('🔥 FCM TOKEN STORED → $platform');

  await SessionStorage.saveFcmToken(token);

  final box = GetStorage('persistent_auth_box');
  await box.write('push_token', token);
  await box.write('platform', platform);
  await box.write('token_type', 'fcm');
  await box.write('token_time', DateTime.now().toIso8601String());

  if (SessionStorage.isLoggedIn) {
    await _sendTokenToBackend(token, platform);
  }
}

/// =============================
/// BACKEND SEND
/// =============================
Future<void> _sendTokenToBackend(String token, String platform) async {
  debugPrint('📡 Sending FCM token → backend');

  final body = {"push_token": token, "platform": platform, "token_type": "fcm"};

  debugPrint('✅ Token payload: $body');
  // TODO: API call
}

/// =============================
/// FOREGROUND NOTIFICATION
/// =============================
void _showLocalNotification(RemoteMessage message) {
  if (message.notification == null) return;

  flutterLocalNotificationsPlugin.show(
    message.hashCode,
    message.notification!.title ?? 'Notification',
    message.notification!.body ?? '',
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'high_importance_channel',
        'High Importance Notifications',
        channelDescription: 'Used for important notifications',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    ),
    payload: message.data.toString(),
  );
}

/// =============================
/// NOTIFICATION TAP
/// =============================
void _handleNotificationTap(RemoteMessage message) {
  debugPrint('🔔 Notification tapped');
  debugPrint('Title: ${message.notification?.title}');
  debugPrint('Data: ${message.data}');
}

/// =============================
/// APP
/// =============================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: GetMaterialApp(
        title: 'OnCash customer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.whiteColor),
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            },
          ),
        ),
        home: const SplashScreen(),
        initialBinding: BindingsBuilder(() {
          Get.put(HomeController());
          Get.put(SellGadgetsController());
          Get.put(HistoryController());
          Get.put(ProfileController());
          Get.put(BottomNavController());
        }),
        getPages: [
          GetPage(name: '/nav_bar', page: () => const BottomNavBar()),
          GetPage(name: '/sell_brand', page: () => const SellBrand()),
          GetPage(
            name: '/sell_model_or_series',
            page: () => const SellModelOrSeries(),
          ),
          GetPage(name: '/sell_variant', page: () => const SellVariant()),
          GetPage(name: '/sell_qa_screens', page: () => const SellQAScreen()),
          GetPage(
            name: '/sell_category',
            page: () => const SellGadgetsScreen(),
          ),
          GetPage(name: '/summary_screen', page: () => const SummaryScreen()),
          GetPage(name: '/complete_order', page: () => const CompleteOrder()),
          GetPage(name: '/success_screen', page: () => const SuccessScreen()),
          GetPage(name: '/history_list', page: () => const HistoryScreen()),
          GetPage(
            name: '/history_detail',
            page: () => const HistoryDetailView(),
          ),
          GetPage(name: '/manage_address', page: () => const ManageAddress()),
          GetPage(name: '/edit_profile', page: () => const EditProfileScreen()),
          GetPage(name: '/become_partner', page: () => const BecomePartner()),
          GetPage(name: '/faq_screen', page: () => const FAQScreen()),
          GetPage(
            name: '/customer_support',
            page: () => const CustomerSupport(),
          ),
          GetPage(name: '/terms_cond', page: () => const TermsAndConditions()),
          GetPage(name: '/about_us', page: () => const AboutUs()),
        ],
      ),
    );
  }
}
