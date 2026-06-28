import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoModel {
  final String deviceId;
  final String deviceName;
  final String deviceType;

  DeviceInfoModel({
    required this.deviceId,
    required this.deviceName,
    required this.deviceType,
  });
}

class DeviceInfoUtil {
  static Future<DeviceInfoModel> getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    String deviceId = 'unknown_device';
    String deviceName = 'Unknown';
    String deviceType = 'unknown';

    try {
      if (kIsWeb) {
        final webBrowserInfo = await deviceInfo.webBrowserInfo;
        deviceId = webBrowserInfo.vendor ?? 'web_device';
        deviceName = webBrowserInfo.userAgent ?? 'Web Browser';
        deviceType = 'web';
      } else {
        if (Platform.isAndroid) {
          final androidInfo = await deviceInfo.androidInfo;
          deviceId = androidInfo.id;
          deviceName = '${androidInfo.brand} ${androidInfo.model}';
          deviceType = 'android';
        } else if (Platform.isIOS) {
          final iosInfo = await deviceInfo.iosInfo;
          deviceId = iosInfo.identifierForVendor ?? 'ios_device';
          deviceName = iosInfo.name;
          deviceType = 'ios';
        } else if (Platform.isWindows) {
          final windowsInfo = await deviceInfo.windowsInfo;
          deviceId = windowsInfo.deviceId;
          deviceName = windowsInfo.computerName;
          deviceType = 'windows';
        } else if (Platform.isMacOS) {
          final macInfo = await deviceInfo.macOsInfo;
          deviceId = macInfo.systemGUID ?? 'macos_device';
          deviceName = macInfo.computerName;
          deviceType = 'macos';
        } else if (Platform.isLinux) {
          final linuxInfo = await deviceInfo.linuxInfo;
          deviceId = linuxInfo.machineId ?? 'linux_device';
          deviceName = linuxInfo.name;
          deviceType = 'linux';
        }
      }
    } catch (e) {
      debugPrint('Error getting device info: $e');
    }

    return DeviceInfoModel(
      deviceId: deviceId,
      deviceName: deviceName,
      deviceType: deviceType,
    );
  }
}
