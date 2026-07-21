import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

/// Central place for environment-driven configuration.
///
/// Override at build/run time with, e.g.:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.23:4010/api/v1`
/// (needed for a physical device, which can't reach the host machine via
/// either `localhost` or the emulator-only `10.0.2.2` alias).
class AppConfig {
  AppConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  // zpay_server defaults to PORT=4010 (see zpay_server/.env) -- port 4000 on
  // dev machines here is already held by an unrelated Docker container.
  static String get apiBaseUrl {
    if (_override.isNotEmpty) return _override;

    // On the Android emulator, `localhost` refers to the emulator itself, not
    // the host machine -- 10.0.2.2 is the documented alias back to the host.
    // A physical Android device needs an explicit --dart-define instead,
    // since there's no fixed address for "the host machine" from there.
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:4010/api/v1';
    }

    return 'http://localhost:4010/api/v1';
  }
}
