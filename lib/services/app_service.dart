import 'dart:typed_data';
import 'package:flutter/services.dart';
import '../models/app_info.dart';

class AppService {
  static const _channel = MethodChannel('samsung_icons/apps');

  static Uint8List _toBytes(dynamic v) {
    if (v is Uint8List) return v;
    if (v is List<int>) return Uint8List.fromList(v);
    if (v is List) return Uint8List.fromList(v.cast<int>());
    throw Exception('Invalid icon payload');
  }

  static Future<List<AppInfo>> getApps() async {
    final List<dynamic>? result =
        await _channel.invokeMethod<List<dynamic>>('getApps');
    if (result == null) return [];
    return result.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return AppInfo(
        name: m['name'] as String,
        package: m['package'] as String,
        icon: _toBytes(m['icon']),
      );
    }).toList();
  }

  static Future<void> launchApp(String package) async {
    await _channel.invokeMethod('launchApp', {'package': package});
  }

  static Future<void> openAppInfo(String package) async {
    await _channel.invokeMethod('openAppInfo', {'package': package});
  }

  static Future<bool> isDefaultLauncher() async {
    final r = await _channel.invokeMethod<bool>('isDefaultLauncher');
    return r ?? false;
  }

  static Future<void> openDefaultLauncherSettings() async {
    await _channel.invokeMethod('openDefaultLauncherSettings');
  }
}
