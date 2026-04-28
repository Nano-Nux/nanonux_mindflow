import 'dart:io';
import 'package:system_info2/system_info2.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeviceInfoService {
  int getTotalRAM() {
    try {
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        return SysInfo.getTotalPhysicalMemory() ~/ (1024 * 1024);
      }
    } catch (_) {}
    return 8192; // Default to 8GB fallback if unknown
  }

  int getAvailableRAM() {
    try {
      if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        return SysInfo.getFreePhysicalMemory() ~/ (1024 * 1024);
      }
    } catch (_) {}
    return 4096; // Default to 4GB fallback
  }
}

final deviceInfoProvider = Provider((ref) => DeviceInfoService());
