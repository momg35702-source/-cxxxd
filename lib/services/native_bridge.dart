import 'package:flutter/services.dart';

class NativeBridge {
  static const _channel = MethodChannel('com.remote.two/native');
  static Future<bool> requestScreenCapture() async =>
      await _channel.invokeMethod<bool>('requestScreenCapture') ?? false;
  static Future<bool> stopScreenCapture() async =>
      await _channel.invokeMethod<bool>('stopScreenCapture') ?? false;
  static Future<bool> accessibilityEnabled() async =>
      await _channel.invokeMethod<bool>('accessibilityEnabled') ?? false;
  static Future<bool> performRemoteAction(String action, {double? x, double? y}) async =>
      await _channel.invokeMethod<bool>('performRemoteAction', {'action': action, 'x': x, 'y': y}) ?? false;
  static Future<String?> readClipboard() => _channel.invokeMethod<String>('readClipboard');
  static Future<void> writeClipboard(String text) =>
      _channel.invokeMethod<void>('writeClipboard', {'text': text});
}
