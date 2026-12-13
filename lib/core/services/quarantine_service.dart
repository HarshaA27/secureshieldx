import 'package:flutter/foundation.dart';
import '../models/app_models.dart';

/// Quarantine Service
/// Manages state and isolation registry for high-risk applications flagged for quarantine.
class QuarantineService extends ChangeNotifier {
  static final QuarantineService _instance = QuarantineService._internal();
  factory QuarantineService() => _instance;
  QuarantineService._internal();

  final Map<String, InstalledAppModel> _quarantinedApps = {};

  List<InstalledAppModel> get quarantinedApps => _quarantinedApps.values.toList();
  int get quarantinedCount => _quarantinedApps.length;

  bool isQuarantined(String packageName) {
    return _quarantinedApps.containsKey(packageName);
  }

  void quarantineApp(InstalledAppModel app) {
    _quarantinedApps[app.packageName] = app;
    notifyListeners();
  }

  void unquarantineApp(String packageName) {
    _quarantinedApps.remove(packageName);
    notifyListeners();
  }

  bool toggleQuarantine(InstalledAppModel app) {
    if (isQuarantined(app.packageName)) {
      unquarantineApp(app.packageName);
      return false;
    } else {
      quarantineApp(app);
      return true;
    }
  }
}
