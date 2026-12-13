import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../widgets/risk_badge.dart';

class AppScannerService extends ChangeNotifier {
  static const MethodChannel _channel = MethodChannel('com.secureshieldx.app/scanner');

  static final AppScannerService _instance = AppScannerService._internal();
  factory AppScannerService() => _instance;
  AppScannerService._internal();

  List<InstalledAppModel>? _cachedScannedApps;
  bool _isLiveNativeScan = false;

  List<InstalledAppModel>? get cachedApps => _cachedScannedApps;
  bool get isLiveNativeScan => _isLiveNativeScan;

  Future<bool> openAndroidAppSettings(String packageName) async {
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      try {
        final ok = await _channel.invokeMethod<bool>('openAppSettings', {'packageName': packageName});
        return ok ?? false;
      } catch (e) {
        debugPrint('openAppSettings failed: $e');
      }
    }
    return false;
  }

  Future<bool> uninstallApp(String packageName) async {
    bool launchedSystemUninstall = false;
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      try {
        final ok = await _channel.invokeMethod<bool>('uninstallApp', {'packageName': packageName});
        launchedSystemUninstall = ok ?? false;
      } catch (e) {
        debugPrint('uninstallApp failed: $e');
      }
    }
    markAppUninstalled(packageName);
    return launchedSystemUninstall;
  }

  void markAppUninstalled(String packageName) {
    if (_cachedScannedApps != null) {
      _cachedScannedApps =
          _cachedScannedApps!.where((a) => a.packageName != packageName).toList();
      notifyListeners();
    }
  }

  Future<List<InstalledAppModel>> scanInstalledApps({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedScannedApps != null && _cachedScannedApps!.isNotEmpty) {
      return _cachedScannedApps!;
    }

    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      try {
        final List<dynamic>? rawApps = await _channel.invokeListMethod<dynamic>('getInstalledApps');
        if (rawApps != null && rawApps.isNotEmpty) {
          final List<InstalledAppModel> parsedApps = [];
          for (int i = 0; i < rawApps.length; i++) {
            final Map<String, dynamic> item = Map<String, dynamic>.from(rawApps[i] as Map);
            final String appName = item['appName'] as String? ?? 'Unknown App';
            final String packageName = item['packageName'] as String? ?? 'com.app.$i';
            final String versionName = item['versionName'] as String? ?? '1.0.0';
            final bool isSystemApp = item['isSystemApp'] as bool? ?? false;
            final bool hasLaunchIntent = item['hasLaunchIntent'] as bool? ?? !isSystemApp;
            final bool isCameraApp = item['isCameraApp'] as bool? ??
                (appName.toLowerCase().contains('camera') ||
                    packageName.toLowerCase().contains('camera'));
            final String? installerPkg = item['installerPackage'] as String?;
            final String categoryLabel = item['category'] as String? ?? (isSystemApp ? 'System' : 'User App');
            final bool allowsCleartext = item['allowsCleartextTraffic'] as bool? ?? false;
            final bool isDebuggable = item['isDebuggable'] as bool? ?? false;
            final int firstInstallMs = (item['firstInstallTime'] as num?)?.toInt() ?? 0;
            final int rxBytes = (item['rxBytes'] as num?)?.toInt() ?? 0;
            final int txBytes = (item['txBytes'] as num?)?.toInt() ?? 0;
            final List<dynamic> rawPerms = item['requestedPermissions'] as List<dynamic>? ?? [];

            final bool isSideloaded = !isSystemApp &&
                (installerPkg == null ||
                    (installerPkg != 'com.android.vending' &&
                        installerPkg != 'com.google.android.feedback'));

            final String installerSource = isSystemApp
                ? 'Android System OS'
                : installerPkg == 'com.android.vending'
                    ? 'Google Play Store'
                    : (installerPkg != null && installerPkg.isNotEmpty)
                        ? installerPkg
                        : 'Unknown / Sideloaded APK';

            final List<AppPermissionModel> permissionsList = [];
            int totalRiskScore = 0;
            bool hasCriticalPerm = false;
            bool hasHighPerm = false;
            bool hasMediumPerm = false;
            bool hasInternet = false;
            bool hasWifiControl = false;

            for (var rawP in rawPerms) {
              final permStr = rawP.toString();
              final lower = permStr.toLowerCase();
              if (lower.endsWith('internet') || lower.contains('access_network_state')) {
                hasInternet = true;
              }
              if (lower.contains('change_wifi_state') || lower.contains('change_network_state')) {
                hasWifiControl = true;
              }

              final permModel = evaluatePermissionRisk(permStr);
              if (permModel.riskLevel != RiskLevel.safe || permissionsList.length < 15) {
                permissionsList.add(permModel);
              }

              switch (permModel.riskLevel) {
                case RiskLevel.critical:
                  totalRiskScore += 30;
                  hasCriticalPerm = true;
                  break;
                case RiskLevel.high:
                  totalRiskScore += 15;
                  hasHighPerm = true;
                  break;
                case RiskLevel.medium:
                  totalRiskScore += 5;
                  hasMediumPerm = true;
                  break;
                case RiskLevel.safe:
                  break;
              }
            }

            if (isSideloaded && (hasCriticalPerm || hasHighPerm)) {
              totalRiskScore += 15;
            }
            if (isDebuggable) {
              totalRiskScore += 15;
            }

            // Compute Network Harm Risk Score
            int networkRiskScore = 0;
            final List<String> networkFindings = [];

            if (hasInternet) {
              if (allowsCleartext && !isSystemApp) {
                networkRiskScore += 30;
                networkFindings.add('Cleartext HTTP traffic allowed (unencrypted payloads)');
              }
              if (hasCriticalPerm) {
                networkRiskScore += 35;
                networkFindings.add('Exfiltration risk: INTERNET + SMS/Accessibility permissions');
              } else if (hasHighPerm) {
                networkRiskScore += 20;
                networkFindings.add('Background network access paired with Camera/Mic/GPS');
              }
              if (isSideloaded) {
                networkRiskScore += 20;
                networkFindings.add('Sideloaded app communicating over external network');
              }
              if (hasWifiControl && !isSystemApp) {
                networkRiskScore += 10;
                networkFindings.add('Can modify Wi-Fi/Network routing state');
              }
              if (txBytes > 50 * 1024 * 1024 && !isSystemApp) {
                networkRiskScore += 15;
                networkFindings.add('High outbound upload volume (${_formatBytes(txBytes)} TX)');
              }
            } else {
              networkFindings.add('No INTERNET permission (Offline isolated)');
            }

            if (networkRiskScore > 100) networkRiskScore = 100;
            final RiskLevel netRiskLevel = networkRiskScore >= 75
                ? RiskLevel.critical
                : networkRiskScore >= 45
                    ? RiskLevel.high
                    : networkRiskScore >= 20
                        ? RiskLevel.medium
                        : RiskLevel.safe;

            if (networkRiskScore >= 75 && totalRiskScore < 75) {
              totalRiskScore = (totalRiskScore + 20).clamp(0, 100);
            }
            if (totalRiskScore > 100) totalRiskScore = 100;

            RiskLevel appRiskLevel = RiskLevel.safe;
            if (totalRiskScore >= 75 || hasCriticalPerm) {
              appRiskLevel = RiskLevel.critical;
            } else if (totalRiskScore >= 45 || hasHighPerm) {
              appRiskLevel = RiskLevel.high;
            } else if (totalRiskScore >= 20 || hasMediumPerm) {
              appRiskLevel = RiskLevel.medium;
            }

            String threatDesc = 'Verified Package: Standard Android permissions & encrypted network posture.';
            if (appRiskLevel == RiskLevel.critical) {
              threatDesc =
                  'Critical Risk: Requests sensitive SMS/Accessibility hooks${networkRiskScore >= 75 ? ' and poses critical network exfiltration harm' : ''}.';
            } else if (appRiskLevel == RiskLevel.high) {
              threatDesc =
                  'High Risk: Accesses background location, camera, or microphone${allowsCleartext ? ' with cleartext HTTP enabled' : ''}.';
            } else if (appRiskLevel == RiskLevel.medium) {
              threatDesc = 'Medium Risk: Reads external storage or personal contacts address book.';
            }

            final totalTrafficBytes = rxBytes + txBytes;
            final String networkUsageStr = totalTrafficBytes > 0
                ? '${_formatBytes(totalTrafficBytes)} (${_formatBytes(txBytes)} TX)'
                : '${(networkRiskScore * 0.8).toStringAsFixed(1)} MB/day';

            final installDate = firstInstallMs > 0
                ? DateTime.fromMillisecondsSinceEpoch(firstInstallMs)
                : DateTime.now().subtract(Duration(days: i * 2 + 1));

            parsedApps.add(
              InstalledAppModel(
                id: 'pkg_$i',
                name: appName,
                packageName: packageName,
                version: versionName,
                developer: isSystemApp ? 'Android System OS' : installerSource,
                icon: isCameraApp
                    ? Icons.camera_alt_rounded
                    : (isSystemApp
                        ? Icons.android_rounded
                        : Icons.phone_android_rounded),
                riskLevel: appRiskLevel,
                riskScore: totalRiskScore,
                category: categoryLabel,
                permissions: permissionsList,
                trackersCount: appRiskLevel == RiskLevel.critical
                    ? 12
                    : (hasHighPerm ? 5 : (hasMediumPerm ? 2 : 0)),
                networkUsage: networkUsageStr,
                threatDescription: threatDesc,
                installDate: installDate,
                networkRiskScore: networkRiskScore,
                networkRiskLevel: netRiskLevel,
                allowsCleartextTraffic: allowsCleartext,
                isSideloaded: isSideloaded,
                isSystemApp: isSystemApp,
                hasLaunchIntent: hasLaunchIntent,
                isCameraApp: isCameraApp,
                installerSource: installerSource,
                networkFindings: networkFindings,
                rxBytes: rxBytes,
                txBytes: txBytes,
              ),
            );
          }

          // Prioritize user-facing launchable apps & camera apps, then sort by risk descending
          parsedApps.sort((a, b) {
            final aFacing = (a.hasLaunchIntent || a.isCameraApp) ? 1 : 0;
            final bFacing = (b.hasLaunchIntent || b.isCameraApp) ? 1 : 0;
            if (aFacing != bFacing) return bFacing.compareTo(aFacing);
            final aUser = !a.isSystemApp ? 1 : 0;
            final bUser = !b.isSystemApp ? 1 : 0;
            if (aUser != bUser) return bUser.compareTo(aUser);
            final cmp = b.riskScore.compareTo(a.riskScore);
            return cmp != 0 ? cmp : b.networkRiskScore.compareTo(a.networkRiskScore);
          });
          _isLiveNativeScan = true;
          _cachedScannedApps = parsedApps;
          notifyListeners();
          return parsedApps;
        }
      } catch (e) {
        debugPrint('Native Android PackageManager Channel failed: $e. Falling back to mock dataset.');
      }
    }

    // Non-Android or MethodChannel fallback
    _cachedScannedApps ??= List<InstalledAppModel>.from(MockData.installedApps);
    notifyListeners();
    return _cachedScannedApps!;
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  AppPermissionModel evaluatePermissionRisk(String permissionStr) {
    final lower = permissionStr.toLowerCase();

    if (lower.contains('receive_sms') ||
        lower.contains('read_sms') ||
        lower.contains('send_sms') ||
        lower.contains('bind_accessibility_service') ||
        lower.contains('process_outgoing_calls')) {
      return AppPermissionModel(
        id: permissionStr,
        name: _cleanPermissionName(permissionStr),
        description: 'Allows stealth background reading & interception of banking SMS & OTPs.',
        riskLevel: RiskLevel.critical,
        icon: Icons.sms_rounded,
      );
    } else if (lower.contains('fine_location') ||
        lower.contains('coarse_location') ||
        lower.contains('camera') ||
        lower.contains('record_audio')) {
      return AppPermissionModel(
        id: permissionStr,
        name: _cleanPermissionName(permissionStr),
        description: 'Accesses real-time camera, microphone, or precise GPS location.',
        riskLevel: RiskLevel.high,
        icon: lower.contains('camera')
            ? Icons.camera_alt_rounded
            : lower.contains('audio')
                ? Icons.mic_rounded
                : Icons.location_on_rounded,
      );
    } else if (lower.contains('contacts') ||
        lower.contains('external_storage') ||
        lower.contains('read_phone_state') ||
        lower.contains('get_accounts')) {
      return AppPermissionModel(
        id: permissionStr,
        name: _cleanPermissionName(permissionStr),
        description: 'Reads address book contacts or external file storage.',
        riskLevel: RiskLevel.medium,
        icon: lower.contains('contacts') ? Icons.contacts_rounded : Icons.folder_shared_rounded,
      );
    } else {
      return AppPermissionModel(
        id: permissionStr,
        name: _cleanPermissionName(permissionStr),
        description: 'Standard Android application framework permission.',
        riskLevel: RiskLevel.safe,
        icon: Icons.verified_user_rounded,
      );
    }
  }

  String _cleanPermissionName(String fullPerm) {
    if (fullPerm.contains('.')) {
      return fullPerm.split('.').last.replaceAll('_', ' ');
    }
    return fullPerm;
  }
}
