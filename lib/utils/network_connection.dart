import 'common_import.dart';

class ConnectionStatusListener {
  static final ConnectionStatusListener _singleton =
      ConnectionStatusListener._internal();
  factory ConnectionStatusListener() => _singleton;
  ConnectionStatusListener._internal();

  final Connectivity _connectivity = Connectivity();
  bool hasConnection = true;
  bool hasShownToast = false;

  StreamController<bool> connectionChangeController =
      StreamController<bool>.broadcast();

  Stream<bool> get connectionChange => connectionChangeController.stream;

  Future<bool> checkConnection() async {
    bool previousConnection = hasConnection;

    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      if (connectivityResult.isEmpty ||
          connectivityResult.every((r) => r == ConnectivityResult.none)) {
        hasConnection = false;
      } else {
        final result = await InternetAddress.lookup(
          'google.com',
        ).timeout(const Duration(seconds: 5));
        hasConnection = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      }
    } catch (_) {
      hasConnection = false;
    }

    if (previousConnection != hasConnection) {
      connectionChangeController.add(hasConnection);
    }

    return hasConnection;
  }

  void initialize() async {
    await checkConnection();

    _connectivity.onConnectivityChanged.listen((result) async {
      if (result.isEmpty || result.every((r) => r == ConnectivityResult.none)) {
        final wasConnected = hasConnection;
        hasConnection = false;
        if (wasConnected) connectionChangeController.add(false);
      } else {
        await checkConnection();
      }
    });
  }

  void dispose() {
    connectionChangeController.close();
  }
}

void updateConnectivity(bool hasConnection) {
  final connectionStatus = ConnectionStatusListener();

  if (!hasConnection) {
    if (!connectionStatus.hasShownToast) {
      connectionStatus.hasShownToast = true;
      Get.rawSnackbar(
        message: "No Internet Connection",
        duration: const Duration(seconds: 4),
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.wifi_off, color: Colors.white),
      );
    }
  } else {
    if (connectionStatus.hasShownToast) {
      connectionStatus.hasShownToast = false;
      Get.rawSnackbar(
        message: "Internet Connection Restored",
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.green.withValues(alpha: 0.9),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.wifi, color: Colors.white),
      );
    }
  }
}

void initNoInternetListener() {
  final connectionStatus = ConnectionStatusListener();
  connectionStatus.initialize();

  if (!connectionStatus.hasConnection) {
    updateConnectivity(false);
  }

  connectionStatus.connectionChange.listen((hasConnection) {
    updateConnectivity(hasConnection);
  });
}
