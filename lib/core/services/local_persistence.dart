import 'package:flutter/services.dart';

/// Zero-dependency atomic JSON persistence bridge backed by Android `filesDir`.
/// Falls back gracefully to in-memory storage when running in widget tests.
class LocalPersistence {
  static const _channel = MethodChannel('dev.lifeos/storage');
  String? _memoryCache;

  Future<String?> readState() async {
    try {
      final result = await _channel.invokeMethod<String>('readState');
      if (result != null && result.isNotEmpty) {
        _memoryCache = result;
        return result;
      }
      return _memoryCache;
    } on MissingPluginException {
      return _memoryCache;
    } on PlatformException {
      return _memoryCache;
    }
  }

  Future<void> writeState(String json) async {
    _memoryCache = json;
    try {
      await _channel.invokeMethod<void>('writeState', {'payload': json});
    } on MissingPluginException {
      // Safe fallback during tests or non-Android previews.
    } on PlatformException {
      // Keep in-memory copy; retry on next mutation.
    }
  }
}
