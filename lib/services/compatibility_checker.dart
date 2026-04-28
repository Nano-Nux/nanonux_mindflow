import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_model.dart';
import 'device_info_service.dart';
import 'model_catalog_service.dart';

class CompatibilityChecker {
  final DeviceInfoService _deviceInfo;

  CompatibilityChecker(this._deviceInfo);

  bool checkLocalModel(AiModel model) {
    if (model.source != ModelSource.local) return true;
    final requiredRam = model.requiredRam ?? 0;
    final totalRam = _deviceInfo.getTotalRAM();
    return totalRam >= requiredRam;
  }

  bool checkCatalogModel(CatalogModel model) {
    final totalRam = _deviceInfo.getTotalRAM();
    return totalRam >= model.requiredRamMB;
  }

  String getWarningMessage(int requiredRam) {
    final totalRam = _deviceInfo.getTotalRAM();
    if (totalRam < requiredRam) {
      return 'Warning: This model requires ${(requiredRam / 1024).toStringAsFixed(1)} GB RAM. Your system has ${(totalRam / 1024).toStringAsFixed(1)} GB.';
    }
    return '';
  }
}

final compatibilityCheckerProvider = Provider((ref) {
  final deviceInfo = ref.read(deviceInfoProvider);
  return CompatibilityChecker(deviceInfo);
});
