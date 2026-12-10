import 'package:flutter/foundation.dart';

/// Debug-only logging. Prints nothing in release builds, so tokens, phone
/// numbers and API responses never end up in a production device's logs.
void appLog(Object? message) {
  if (kDebugMode) debugPrint(message?.toString());
}
