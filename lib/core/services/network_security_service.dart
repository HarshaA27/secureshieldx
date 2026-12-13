import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../widgets/risk_badge.dart';

class NetworkSecurityService extends ChangeNotifier {
  static const MethodChannel _channel = MethodChannel('com.secureshieldx.app/scanner');

  static final NetworkSecurityService _instance = NetworkSecurityService._internal();
  factory NetworkSecurityService() => _instance;
  NetworkSecurityService._internal();

  NetworkAuditResult? _lastAudit;
  final Set<String> _blockedNetworkIds = {};

  NetworkAuditResult? get lastAudit => _lastAudit;
  bool isNetworkBlocked(String id) => _blockedNetworkIds.contains(id);

  void toggleBlockNetwork(String id) {
    if (_blockedNetworkIds.contains(id)) {
      _blockedNetworkIds.remove(id);
    } else {
      _blockedNetworkIds.add(id);
    }
    if (_lastAudit != null) {
      final updated = _lastAudit!.detectedNetworks
          .map((n) => n.copyWith(isBlocked: _blockedNetworkIds.contains(n.id)))
          .toList();
      _lastAudit = NetworkAuditResult(
        auditedAt: _lastAudit!.auditedAt,
        isConnected: _lastAudit!.isConnected,
        transportType: _lastAudit!.transportType,
        ssid: _lastAudit!.ssid,
        isVpnActive: _lastAudit!.isVpnActive,
        isValidated: _lastAudit!.isValidated,
        isCaptivePortal: _lastAudit!.isCaptivePortal,
        privateDnsActive: _lastAudit!.privateDnsActive,
        privateDnsServer: _lastAudit!.privateDnsServer,
        dnsServers: _lastAudit!.dnsServers,
        httpProxy: _lastAudit!.httpProxy,
        localIp: _lastAudit!.localIp,
        interfaceName: _lastAudit!.interfaceName,
        overallNetworkRiskScore: _recalculateScore(updated),
        overallRiskLevel: _scoreToLevel(_recalculateScore(updated)),
        detectedNetworks: updated,
        securityRecommendations: _lastAudit!.securityRecommendations,
        isLiveNativeAudit: _lastAudit!.isLiveNativeAudit,
        wifiPermissionGranted: _lastAudit!.wifiPermissionGranted,
        locationEnabled: _lastAudit!.locationEnabled,
        nearbyWifiCount: _lastAudit!.nearbyWifiCount,
      );
    }
    notifyListeners();
  }

  Future<bool> requestWifiPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      try {
        final granted = await _channel.invokeMethod<bool>('requestWifiPermissions');
        return granted ?? false;
      } catch (e) {
        debugPrint('requestWifiPermissions failed: $e');
      }
    }
    return false;
  }

  Future<void> openWifiSettings() async {
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      try {
        await _channel.invokeMethod('openWifiSettings');
      } catch (e) {
        debugPrint('openWifiSettings failed: $e');
      }
    }
  }

  /// Audits the live device network connection and evaluates critical-score networks that can harm security.
  Future<NetworkAuditResult> auditNetworks({
    List<InstalledAppModel> scannedApps = const [],
  }) async {
    bool isConnected = true;
    String transportType = 'Wi-Fi';
    String ssid = 'Current Wireless Network';
    bool isVpnActive = false;
    bool isValidated = true;
    bool isCaptivePortal = false;
    bool privateDnsActive = false;
    String? privateDnsServer;
    List<String> dnsServers = ['8.8.8.8', '1.1.1.1'];
    String? httpProxy;
    String localIp = '192.168.1.45';
    String interfaceName = 'wlan0';
    bool isLiveNativeAudit = false;
    bool wifiPermissionGranted = true;
    bool locationEnabled = true;
    List<Map<String, dynamic>> rawNearbyWifi = [];

    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      try {
        final raw = await _channel.invokeMapMethod<String, dynamic>('getNetworkSecurityAudit');
        if (raw != null) {
          isLiveNativeAudit = true;
          isConnected = raw['isConnected'] as bool? ?? false;
          transportType = raw['transportType'] as String? ?? 'Unknown';
          ssid = raw['ssid'] as String? ?? transportType;
          isVpnActive = raw['isVpnActive'] as bool? ?? false;
          isValidated = raw['isValidated'] as bool? ?? true;
          isCaptivePortal = raw['isCaptivePortal'] as bool? ?? false;
          privateDnsActive = raw['privateDnsActive'] as bool? ?? false;
          privateDnsServer = raw['privateDnsServer'] as String?;
          dnsServers = (raw['dnsServers'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
          httpProxy = raw['httpProxy'] as String?;
          localIp = raw['localIp'] as String? ?? 'Unavailable';
          interfaceName = raw['interfaceName'] as String? ?? 'none';
          wifiPermissionGranted = raw['wifiPermissionGranted'] as bool? ?? true;
          locationEnabled = raw['locationEnabled'] as bool? ?? true;
          final rawWifiList = raw['nearbyWifiNetworks'] as List<dynamic>? ?? [];
          rawNearbyWifi = rawWifiList
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
        }
      } catch (e) {
        debugPrint('Native network audit failed: $e. Using heuristic baseline.');
      }
    }

    final List<HarmfulNetworkModel> detectedNetworks = [];
    final List<String> recommendations = [];

    // 1. Evaluate the active live network connection
    int activeScore = 10;
    final List<String> activeIndicators = [];

    if (!isConnected) {
      activeScore = 0;
      activeIndicators.add('Device offline — zero active external network exposure');
    } else {
      if (isCaptivePortal) {
        activeScore += 55;
        activeIndicators.add('Captive portal interception active (possible open public hotspot)');
        recommendations.add('Avoid banking/UPI transactions until captive portal authentication is verified.');
      }
      if (httpProxy != null && httpProxy.isNotEmpty) {
        activeScore += 45;
        activeIndicators.add('Active HTTP Proxy ($httpProxy) can inspect or modify web traffic');
        recommendations.add('Remove untrusted HTTP proxy in Wi-Fi advanced settings.');
      }
      if (!privateDnsActive) {
        activeScore += 20;
        activeIndicators.add('Private DNS (DNS-over-TLS) disabled — DNS queries visible to ISP/router');
        recommendations.add('Enable Android Private DNS (dns.google or 1dot1dot1dot1.cloudflare-dns.com).');
      }
      if (!isVpnActive && transportType.contains('Wi-Fi')) {
        activeScore += 20;
        activeIndicators.add('No encrypted VPN tunnel active on Wi-Fi transport');
        recommendations.add('Use a verified VPN when connected to shared or public Wi-Fi.');
      }
      if (!isValidated) {
        activeScore += 15;
        activeIndicators.add('Network failed upstream internet validation check');
      }
      if (activeIndicators.isEmpty) {
        activeIndicators.add('Encrypted transport & Private DNS validated');
      }
    }

    activeScore = activeScore.clamp(0, 100);
    final activeLevel = _scoreToLevel(activeScore);

    detectedNetworks.add(
      HarmfulNetworkModel(
        id: 'active_net',
        networkName: ssid.isEmpty ? transportType : ssid,
        networkType: 'Active $transportType',
        ipOrBssid: '$localIp ($interfaceName)',
        encryptionType: isVpnActive
            ? 'VPN Encrypted Tunnel'
            : (privateDnsActive ? 'DoT / TLS Active' : 'Standard Transport'),
        riskScore: activeScore,
        riskLevel: activeLevel,
        harmIndicators: activeIndicators,
        threatSummary: activeScore >= 75
            ? 'Critical Active Network Risk: Traffic interception or proxy manipulation detected.'
            : activeScore >= 45
                ? 'Elevated Exposure: Unencrypted DNS or unshielded Wi-Fi session.'
                : 'Active connection posture verified.',
        isActiveConnection: true,
        isBlocked: _blockedNetworkIds.contains('active_net'),
      ),
    );

    // 2. Include real nearby Wi-Fi networks scanned from Android WifiManager
    for (final wifi in rawNearbyWifi) {
      final wifiSsid = wifi['ssid'] as String? ?? 'Unknown Wi-Fi';
      final bssid = wifi['bssid'] as String? ?? 'unknown';
      final caps = (wifi['capabilities'] as String? ?? '[ESS]').toUpperCase();
      final level = (wifi['level'] as num?)?.toInt() ?? -70;
      final freq = (wifi['frequency'] as num?)?.toInt() ?? 2412;
      final isCurrent = wifi['isCurrent'] as bool? ?? false;
      final band = freq >= 4900 ? '5 GHz' : '2.4 GHz';

      int score = 15;
      String encLabel = 'WPA2 / RSN';
      final List<String> indicators = [
        'Signal: $level dBm • Band: $band ($freq MHz)',
        'BSSID: $bssid${isCurrent ? " (Connected)" : ""}',
      ];
      String summary = 'Encrypted nearby Wi-Fi access point.';

      if (caps.contains('WEP')) {
        score = 90;
        encLabel = 'WEP (Broken Encryption)';
        indicators.add('Critical: WEP encryption can be cracked in minutes');
        summary = 'Critical Threat: Outdated WEP Wi-Fi exposes traffic to interception.';
      } else if (!caps.contains('WPA') &&
          !caps.contains('RSN') &&
          !caps.contains('SAE') &&
          !caps.contains('EAP')) {
        score = 85;
        encLabel = 'OPEN / Unencrypted';
        indicators.add('Critical: Open hotspot with zero link-layer encryption');
        summary = 'Critical Threat: Unencrypted public Wi-Fi — attackers nearby can sniff traffic.';
      } else if (caps.contains('WPA-') &&
          !caps.contains('WPA2') &&
          !caps.contains('RSN') &&
          !caps.contains('SAE')) {
        score = 58;
        encLabel = 'WPA-TKIP (Legacy)';
        indicators.add('High: Legacy WPA1/TKIP encryption detected');
        summary = 'Elevated Risk: Legacy WPA encryption — prefer WPA2 or WPA3.';
      } else if (caps.contains('SAE')) {
        score = 10;
        encLabel = 'WPA3-SAE Encrypted';
        summary = 'Strong WPA3-SAE encryption verified.';
      } else {
        score = 18;
        encLabel = 'WPA2 / RSN Encrypted';
        summary = 'Standard WPA2/RSN encryption verified.';
      }

      final netId = 'wifi_${bssid.replaceAll(':', '_')}';
      detectedNetworks.add(
        HarmfulNetworkModel(
          id: netId,
          networkName: wifiSsid,
          networkType: isCurrent ? 'Connected Nearby Wi-Fi' : 'Nearby Wi-Fi Router',
          ipOrBssid: '$bssid • $band • $level dBm',
          encryptionType: encLabel,
          riskScore: score,
          riskLevel: _scoreToLevel(score),
          harmIndicators: indicators,
          threatSummary: summary,
          isActiveConnection: isCurrent,
          isBlocked: _blockedNetworkIds.contains(netId),
        ),
      );
    }

    // 3. Include app-triggered harmful network endpoints from scanned apps
    final appsWithCriticalNet = scannedApps.where((a) => a.networkRiskScore >= 65).take(5);
    for (final app in appsWithCriticalNet) {
      final netId = 'app_net_${app.packageName}';
      detectedNetworks.add(
        HarmfulNetworkModel(
          id: netId,
          networkName: '${app.name} Background Socket',
          networkType: app.allowsCleartextTraffic ? 'Cleartext HTTP App Channel' : 'High-Risk App Telemetry',
          ipOrBssid: '${app.packageName} • ${app.networkUsage}',
          encryptionType: app.allowsCleartextTraffic ? 'Cleartext HTTP Permitted' : 'Unpinned TLS / Trackers',
          riskScore: app.networkRiskScore,
          riskLevel: app.networkRiskLevel,
          harmIndicators: app.networkFindings.isNotEmpty
              ? app.networkFindings
              : ['Sensitive data permissions paired with active outbound sockets'],
          threatSummary:
              'App network score ${app.networkRiskScore}/100: Potential background exfiltration or cleartext traffic.',
          isBlocked: _blockedNetworkIds.contains(netId),
        ),
      );
    }

    // 4. Only use sample baseline networks when native Android audit is unavailable (Web/Desktop/Unit tests)
    if (!isLiveNativeAudit) {
      for (final sample in MockData.sampleHarmfulNetworks) {
        if (sample.riskLevel == RiskLevel.critical || sample.riskLevel == RiskLevel.high) {
          detectedNetworks.add(
            sample.copyWith(isBlocked: _blockedNetworkIds.contains(sample.id)),
          );
        }
      }
    }

    if (isLiveNativeAudit && !wifiPermissionGranted) {
      recommendations.insert(
        0,
        'Grant Location & Nearby Wi-Fi permission so SecureShield X can scan real nearby Wi-Fi networks around you.',
      );
    } else if (isLiveNativeAudit && !locationEnabled) {
      recommendations.insert(
        0,
        'Turn on device Location (GPS) in Android Quick Settings so nearby Wi-Fi routers appear.',
      );
    }

    detectedNetworks.sort((a, b) => b.riskScore.compareTo(a.riskScore));

    if (recommendations.isEmpty) {
      recommendations.add('Keep Private DNS enabled and block cleartext HTTP apps in Quarantine.');
    }

    final overallScore = _recalculateScore(detectedNetworks);
    final result = NetworkAuditResult(
      auditedAt: DateTime.now(),
      isConnected: isConnected,
      transportType: transportType,
      ssid: ssid,
      isVpnActive: isVpnActive,
      isValidated: isValidated,
      isCaptivePortal: isCaptivePortal,
      privateDnsActive: privateDnsActive,
      privateDnsServer: privateDnsServer,
      dnsServers: dnsServers,
      httpProxy: httpProxy,
      localIp: localIp,
      interfaceName: interfaceName,
      overallNetworkRiskScore: overallScore,
      overallRiskLevel: _scoreToLevel(overallScore),
      detectedNetworks: detectedNetworks,
      securityRecommendations: recommendations,
      isLiveNativeAudit: isLiveNativeAudit,
      wifiPermissionGranted: wifiPermissionGranted,
      locationEnabled: locationEnabled,
      nearbyWifiCount: rawNearbyWifi.length,
    );

    _lastAudit = result;
    notifyListeners();
    return result;
  }

  int _recalculateScore(List<HarmfulNetworkModel> nets) {
    final activeHarmful = nets.where((n) => !n.isBlocked).toList();
    if (activeHarmful.isEmpty) return 10;
    final topScore = activeHarmful.map((n) => n.riskScore).reduce((a, b) => a > b ? a : b);
    return topScore;
  }

  RiskLevel _scoreToLevel(int score) {
    if (score >= 75) return RiskLevel.critical;
    if (score >= 45) return RiskLevel.high;
    if (score >= 20) return RiskLevel.medium;
    return RiskLevel.safe;
  }
}
