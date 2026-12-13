import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secureshieldx/core/services/app_scanner_service.dart';
import 'package:secureshieldx/core/services/network_security_service.dart';
import 'package:secureshieldx/core/services/quarantine_service.dart';
import 'package:secureshieldx/core/services/security_state_service.dart';
import 'package:secureshieldx/core/widgets/risk_badge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Network Harm Scoring & Security State Tests', () {
    test('AppScannerService scores harmful network behavior on installed apps', () async {
      final apps = await AppScannerService().scanInstalledApps(forceRefresh: true);
      expect(apps, isNotEmpty);

      final harmfulApps = apps.where((a) => a.hasHarmfulNetworkBehavior).toList();
      expect(harmfulApps, isNotEmpty);

      for (final app in apps) {
        expect(app.networkRiskScore, inInclusiveRange(0, 100));
      }
    });

    test('NetworkSecurityService detects critical harming networks and supports blocking', () async {
      final apps = await AppScannerService().scanInstalledApps();
      final service = NetworkSecurityService();

      final audit = await service.auditNetworks(scannedApps: apps);
      expect(audit.detectedNetworks, isNotEmpty);
      expect(audit.criticalNetworksCount, greaterThan(0));
      expect(audit.overallNetworkRiskScore, greaterThanOrEqualTo(75));

      final criticalNet =
          audit.detectedNetworks.firstWhere((n) => n.riskLevel == RiskLevel.critical);
      service.toggleBlockNetwork(criticalNet.id);
      expect(service.isNetworkBlocked(criticalNet.id), isTrue);

      // Unblock to keep singleton clean
      service.toggleBlockNetwork(criticalNet.id);
      expect(service.isNetworkBlocked(criticalNet.id), isFalse);
    });

    test('SecurityStateService JSON backup and restore preserves settings', () {
      final state = SecurityStateService();
      state.updateSettings(() {
        state.autoQuarantineCritical = true;
        state.scheduledFrequency = 'Weekly';
      });

      final exported = state.exportConfigJson();
      state.updateSettings(() {
        state.autoQuarantineCritical = false;
        state.scheduledFrequency = 'Daily';
      });

      final ok = state.importConfigJson(exported);
      expect(ok, isTrue);
      expect(state.autoQuarantineCritical, isTrue);
      expect(state.scheduledFrequency, equals('Weekly'));
    });

    test('Quarantine mitigation recalculates score safely', () async {
      final apps = await AppScannerService().scanInstalledApps();
      final quarantine = QuarantineService();
      final state = SecurityStateService();

      for (final app in apps.where((a) => a.riskLevel == RiskLevel.critical)) {
        quarantine.quarantineApp(app);
      }
      state.recalculateScoreAfterMitigation(apps);
      expect(state.latestScan, isNotNull);
      expect(state.latestScan!.criticalCount, equals(0));

      for (final app in apps) {
        quarantine.unquarantineApp(app.packageName);
      }
    });

    test('Live Android channel returns real apps (Instagram, Snapchat, Camera) and nearby Wi-Fi without mock Wi-Fi', () async {
      const channel = MethodChannel('com.secureshieldx.app/scanner');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'getInstalledApps') {
          return [
            {
              'appName': 'Instagram',
              'packageName': 'com.instagram.android',
              'versionName': '310.0',
              'isSystemApp': false,
              'hasLaunchIntent': true,
              'isCameraApp': false,
              'requestedPermissions': ['android.permission.CAMERA', 'android.permission.INTERNET'],
            },
            {
              'appName': 'Snapchat',
              'packageName': 'com.snapchat.android',
              'versionName': '12.0',
              'isSystemApp': false,
              'hasLaunchIntent': true,
              'isCameraApp': false,
              'requestedPermissions': ['android.permission.CAMERA', 'android.permission.RECORD_AUDIO'],
            },
            {
              'appName': 'Camera',
              'packageName': 'com.android.camera',
              'versionName': '4.0',
              'isSystemApp': true,
              'hasLaunchIntent': true,
              'isCameraApp': true,
              'requestedPermissions': ['android.permission.CAMERA'],
            },
          ];
        }
        if (call.method == 'getNetworkSecurityAudit') {
          return {
            'isConnected': true,
            'transportType': 'Wi-Fi',
            'ssid': 'HomeFiber_5G',
            'isWifi': true,
            'isVpnActive': false,
            'isValidated': true,
            'isCaptivePortal': false,
            'privateDnsActive': true,
            'dnsServers': ['1.1.1.1'],
            'localIp': '192.168.1.24',
            'interfaceName': 'wlan0',
            'wifiPermissionGranted': true,
            'locationEnabled': true,
            'nearbyWifiNetworks': [
              {
                'ssid': 'HomeFiber_5G',
                'bssid': 'aa:bb:cc:dd:ee:01',
                'capabilities': '[WPA2-PSK-CCMP][ESS]',
                'level': -48,
                'frequency': 5180,
                'isCurrent': true,
              },
              {
                'ssid': 'Neighbor_Open_Router',
                'bssid': 'aa:bb:cc:dd:ee:02',
                'capabilities': '[ESS]',
                'level': -72,
                'frequency': 2437,
                'isCurrent': false,
              },
            ],
          };
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      final apps = await AppScannerService().scanInstalledApps(forceRefresh: true);
      expect(AppScannerService().isLiveNativeScan, isTrue);
      expect(apps.map((a) => a.name), containsAll(['Instagram', 'Snapchat', 'Camera']));

      final audit = await NetworkSecurityService().auditNetworks(scannedApps: apps);
      expect(audit.isLiveNativeAudit, isTrue);
      expect(audit.nearbyWifiCount, equals(2));
      expect(audit.detectedNetworks.any((n) => n.networkName == 'Neighbor_Open_Router'), isTrue);
      expect(audit.detectedNetworks.any((n) => n.networkName == 'FreeAirport_5G_Unsecured'), isFalse);
    });
  });
}
