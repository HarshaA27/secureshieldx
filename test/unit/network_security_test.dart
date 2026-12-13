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
  });
}
