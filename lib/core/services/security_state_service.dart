import 'dart:convert';
import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../widgets/risk_badge.dart';
import 'quarantine_service.dart';

class SecurityLogEntry {
  final String id;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final IconData icon;
  final Color color;
  final RiskLevel riskLevel;

  const SecurityLogEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.icon,
    required this.color,
    this.riskLevel = RiskLevel.safe,
  });

  String get relativeTime {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class SecurityStateService extends ChangeNotifier {
  static final SecurityStateService _instance = SecurityStateService._internal();
  factory SecurityStateService() => _instance;
  SecurityStateService._internal() {
    _alerts = MockData.notificationsFeed.map((e) => Map<String, dynamic>.from(e)).toList();
    _logs = [
      SecurityLogEntry(
        id: 'log_1',
        title: 'Background Network Socket Guard',
        subtitle: 'Monitoring outbound HTTP/TLS sockets across installed apps',
        timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
        icon: Icons.lan_rounded,
        color: Color(0xFF00D2D3),
        riskLevel: RiskLevel.medium,
      ),
      SecurityLogEntry(
        id: 'log_2',
        title: 'Virus Signatures Ready (v4.2.8)',
        subtitle: '14,200 zero-day malware & phishing signatures active',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        icon: Icons.cloud_done_rounded,
        color: Color(0xFF10B981),
        riskLevel: RiskLevel.safe,
      ),
    ];
  }

  ScanResultModel? _latestScan;
  late List<Map<String, dynamic>> _alerts;
  final List<Map<String, dynamic>> _archivedAlerts = [];
  late List<SecurityLogEntry> _logs;

  // Scheduled Scan Settings
  bool scheduledScanEnabled = true;
  String scheduledFrequency = 'Daily';
  TimeOfDay scheduledTime = const TimeOfDay(hour: 2, minute: 0);
  bool scanOnlyOnWifi = true;
  bool scanOnlyWhileCharging = false;
  bool includeNetworkAuditInSchedule = true;

  // Auto-Protection Security Rules
  bool autoQuarantineCritical = false;
  bool blockCleartextAppsOnPublicWifi = true;
  bool realTimeApkInstallGuard = true;
  bool smsOtpShieldEnabled = true;
  bool backgroundMicCameraAlert = true;

  // Privacy Preferences
  bool shareAnonymousThreatTelemetry = true;
  bool cloudHashLookup = true;
  bool storeLocalScanHistory = true;
  bool maskSensitiveIdentifiersInLogs = true;

  // Notification Settings & Filter Rules
  bool pushCriticalThreats = true;
  bool pushNetworkWarnings = true;
  bool pushPermissionAlerts = true;
  bool weeklyDigestEmail = false;
  bool soundAlertsEnabled = true;
  bool muteSafeInfoAlerts = false;
  String minimumAlertSeverity = 'Medium';

  ScanResultModel? get latestScan => _latestScan;
  List<Map<String, dynamic>> get alerts => List.unmodifiable(_alerts);
  List<Map<String, dynamic>> get archivedAlerts => List.unmodifiable(_archivedAlerts);
  List<SecurityLogEntry> get logs => List.unmodifiable(_logs);

  int get unreadAlertsCount => _alerts.where((a) => !(a['isRead'] as bool? ?? false)).length;

  void updateLatestScan(ScanResultModel result, {List<InstalledAppModel>? allApps, NetworkAuditResult? networkAudit}) {
    _latestScan = result;

    addLog(
      title: 'System & Network Scan Complete',
      subtitle:
          'Scanned ${result.totalAppsScanned} apps (${result.criticalCount} critical, ${result.highCount} high) • Score ${result.securityScore}/100',
      icon: result.criticalCount > 0 ? Icons.gpp_maybe_rounded : Icons.verified_user_rounded,
      color: result.criticalCount > 0 ? const Color(0xFFFF3B5C) : const Color(0xFF10B981),
      riskLevel: result.criticalCount > 0 ? RiskLevel.critical : RiskLevel.safe,
    );

    if (networkAudit != null && networkAudit.criticalNetworksCount > 0) {
      addAlert(
        title: '${networkAudit.criticalNetworksCount} Critical-Risk Network Threat(s) Found',
        body:
            'Active transport (${networkAudit.transportType}) & app network scan flagged critical network harm risks (Score ${networkAudit.overallNetworkRiskScore}/100).',
        category: 'Network Security',
        riskLevel: RiskLevel.critical,
        icon: Icons.wifi_tethering_error_rounded,
      );
    }

    if (result.criticalCount > 0 && result.detectedThreats.isNotEmpty) {
      final top = result.detectedThreats.first;
      addAlert(
        title: 'Critical Threat: ${top.name}',
        body: '${top.threatDescription} (App Risk: ${top.riskScore}/100, Network Risk: ${top.networkRiskScore}/100)',
        category: 'Malware Scan',
        riskLevel: RiskLevel.critical,
        icon: Icons.security_rounded,
        extraApp: top,
      );
    }

    notifyListeners();
  }

  void addLog({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    RiskLevel riskLevel = RiskLevel.safe,
  }) {
    _logs.insert(
      0,
      SecurityLogEntry(
        id: 'log_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        subtitle: subtitle,
        timestamp: DateTime.now(),
        icon: icon,
        color: color,
        riskLevel: riskLevel,
      ),
    );
    if (_logs.length > 40) {
      _logs.removeLast();
    }
    notifyListeners();
  }

  void addAlert({
    required String title,
    required String body,
    required String category,
    required RiskLevel riskLevel,
    required IconData icon,
    InstalledAppModel? extraApp,
  }) {
    if (muteSafeInfoAlerts && riskLevel == RiskLevel.safe) return;
    _alerts.insert(0, {
      'id': 'notif_${DateTime.now().microsecondsSinceEpoch}',
      'title': title,
      'body': body,
      'time': 'Just now',
      'isRead': false,
      'riskLevel': riskLevel,
      'icon': icon,
      'category': category,
      'app': ?extraApp,
    });
    notifyListeners();
  }

  void markAlertRead(String id) {
    for (final item in _alerts) {
      if (item['id'] == id) {
        item['isRead'] = true;
      }
    }
    notifyListeners();
  }

  void markAllAlertsRead() {
    for (final item in _alerts) {
      item['isRead'] = true;
    }
    notifyListeners();
  }

  void archiveAlert(String id) {
    final idx = _alerts.indexWhere((a) => a['id'] == id);
    if (idx != -1) {
      final removed = _alerts.removeAt(idx);
      removed['isRead'] = true;
      _archivedAlerts.insert(0, removed);
      notifyListeners();
    }
  }

  void clearArchivedAlerts() {
    _archivedAlerts.clear();
    notifyListeners();
  }

  void recalculateScoreAfterMitigation(List<InstalledAppModel> remainingApps) {
    final quarantine = QuarantineService();
    final activeApps = remainingApps.where((a) => !quarantine.isQuarantined(a.packageName)).toList();
    final criticals = activeApps.where((a) => a.riskLevel == RiskLevel.critical).length;
    final highs = activeApps.where((a) => a.riskLevel == RiskLevel.high).length;
    final mediums = activeApps.where((a) => a.riskLevel == RiskLevel.medium).length;
    final safes = activeApps.where((a) => a.riskLevel == RiskLevel.safe).length;

    int computedScore = 100 - (criticals * 20 + highs * 8 + mediums * 2);
    if (computedScore < 15) computedScore = 15;
    if (computedScore > 100) computedScore = 100;

    _latestScan = ScanResultModel(
      scanTime: DateTime.now(),
      totalAppsScanned: remainingApps.length,
      safeCount: safes,
      mediumCount: mediums,
      highCount: highs,
      criticalCount: criticals,
      detectedThreats: activeApps
          .where((a) => a.riskLevel == RiskLevel.critical || a.riskLevel == RiskLevel.high)
          .toList(),
      securityScore: computedScore,
    );
    notifyListeners();
  }

  void updateSettings(VoidCallback mutator) {
    mutator();
    notifyListeners();
  }

  String exportConfigJson() {
    final map = {
      'version': '4.2.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'scheduledScans': {
        'enabled': scheduledScanEnabled,
        'frequency': scheduledFrequency,
        'hour': scheduledTime.hour,
        'minute': scheduledTime.minute,
        'wifiOnly': scanOnlyOnWifi,
        'chargingOnly': scanOnlyWhileCharging,
        'includeNetworkAudit': includeNetworkAuditInSchedule,
      },
      'securityRules': {
        'autoQuarantineCritical': autoQuarantineCritical,
        'blockCleartextAppsOnPublicWifi': blockCleartextAppsOnPublicWifi,
        'realTimeApkInstallGuard': realTimeApkInstallGuard,
        'smsOtpShieldEnabled': smsOtpShieldEnabled,
        'backgroundMicCameraAlert': backgroundMicCameraAlert,
      },
      'privacy': {
        'shareAnonymousThreatTelemetry': shareAnonymousThreatTelemetry,
        'cloudHashLookup': cloudHashLookup,
        'storeLocalScanHistory': storeLocalScanHistory,
        'maskSensitiveIdentifiersInLogs': maskSensitiveIdentifiersInLogs,
      },
      'notifications': {
        'pushCriticalThreats': pushCriticalThreats,
        'pushNetworkWarnings': pushNetworkWarnings,
        'pushPermissionAlerts': pushPermissionAlerts,
        'weeklyDigestEmail': weeklyDigestEmail,
        'soundAlertsEnabled': soundAlertsEnabled,
        'muteSafeInfoAlerts': muteSafeInfoAlerts,
        'minimumAlertSeverity': minimumAlertSeverity,
      },
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  bool importConfigJson(String rawJson) {
    try {
      final data = jsonDecode(rawJson) as Map<String, dynamic>;
      final sched = data['scheduledScans'] as Map<String, dynamic>?;
      if (sched != null) {
        scheduledScanEnabled = sched['enabled'] as bool? ?? scheduledScanEnabled;
        scheduledFrequency = sched['frequency'] as String? ?? scheduledFrequency;
        final h = (sched['hour'] as num?)?.toInt() ?? scheduledTime.hour;
        final m = (sched['minute'] as num?)?.toInt() ?? scheduledTime.minute;
        scheduledTime = TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
        scanOnlyOnWifi = sched['wifiOnly'] as bool? ?? scanOnlyOnWifi;
        scanOnlyWhileCharging = sched['chargingOnly'] as bool? ?? scanOnlyWhileCharging;
        includeNetworkAuditInSchedule =
            sched['includeNetworkAudit'] as bool? ?? includeNetworkAuditInSchedule;
      }
      final rules = data['securityRules'] as Map<String, dynamic>?;
      if (rules != null) {
        autoQuarantineCritical = rules['autoQuarantineCritical'] as bool? ?? autoQuarantineCritical;
        blockCleartextAppsOnPublicWifi =
            rules['blockCleartextAppsOnPublicWifi'] as bool? ?? blockCleartextAppsOnPublicWifi;
        realTimeApkInstallGuard =
            rules['realTimeApkInstallGuard'] as bool? ?? realTimeApkInstallGuard;
        smsOtpShieldEnabled = rules['smsOtpShieldEnabled'] as bool? ?? smsOtpShieldEnabled;
        backgroundMicCameraAlert =
            rules['backgroundMicCameraAlert'] as bool? ?? backgroundMicCameraAlert;
      }
      final priv = data['privacy'] as Map<String, dynamic>?;
      if (priv != null) {
        shareAnonymousThreatTelemetry =
            priv['shareAnonymousThreatTelemetry'] as bool? ?? shareAnonymousThreatTelemetry;
        cloudHashLookup = priv['cloudHashLookup'] as bool? ?? cloudHashLookup;
        storeLocalScanHistory = priv['storeLocalScanHistory'] as bool? ?? storeLocalScanHistory;
        maskSensitiveIdentifiersInLogs =
            priv['maskSensitiveIdentifiersInLogs'] as bool? ?? maskSensitiveIdentifiersInLogs;
      }
      final notif = data['notifications'] as Map<String, dynamic>?;
      if (notif != null) {
        pushCriticalThreats = notif['pushCriticalThreats'] as bool? ?? pushCriticalThreats;
        pushNetworkWarnings = notif['pushNetworkWarnings'] as bool? ?? pushNetworkWarnings;
        pushPermissionAlerts = notif['pushPermissionAlerts'] as bool? ?? pushPermissionAlerts;
        weeklyDigestEmail = notif['weeklyDigestEmail'] as bool? ?? weeklyDigestEmail;
        soundAlertsEnabled = notif['soundAlertsEnabled'] as bool? ?? soundAlertsEnabled;
        muteSafeInfoAlerts = notif['muteSafeInfoAlerts'] as bool? ?? muteSafeInfoAlerts;
        minimumAlertSeverity = notif['minimumAlertSeverity'] as String? ?? minimumAlertSeverity;
      }
      addLog(
        title: 'Security Configuration Restored',
        subtitle: 'Imported encrypted settings & auto-protection rules successfully',
        icon: Icons.restore_rounded,
        color: const Color(0xFF10B981),
      );
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
