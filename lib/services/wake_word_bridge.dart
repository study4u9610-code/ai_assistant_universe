import 'dart:async';
import 'package:flutter/services.dart';
import '../config/app_config.dart';

class WakeWordBridge {
  static const MethodChannel _methods =
      MethodChannel(AppConfig.methodChannelName);
  static const EventChannel _events =
      EventChannel(AppConfig.eventChannelName);

  Stream<String> get eventStream =>
      _events.receiveBroadcastStream().map((e) => e.toString());

  Future<bool> hasMicPermission() async {
    try {
      final res = await _methods.invokeMethod<bool>('hasMicPermission');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> requestMicPermission() async {
    try {
      await _methods.invokeMethod('requestMicPermission');
    } catch (_) {}
  }

  Future<bool> startService({
    required String accessKey,
    required List<String> enabledKeywords,
  }) async {
    final res = await _methods.invokeMethod<bool>('startWakeWordService', {
      'accessKey': accessKey,
      'enabledKeywords': enabledKeywords,
    });
    return res ?? false;
  }

  Future<bool> stopService() async {
    final res = await _methods.invokeMethod<bool>('stopWakeWordService');
    return res ?? false;
  }

  Future<bool> isServiceRunning() async {
    try {
      final res = await _methods.invokeMethod<bool>('isServiceRunning');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}
