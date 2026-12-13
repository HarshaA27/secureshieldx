import 'package:flutter/material.dart';
import '../widgets/risk_badge.dart';

class AppPermissionModel {
  final String id;
  final String name;
  final String description;
  final RiskLevel riskLevel;
  final IconData icon;
  final bool isGranted;

  const AppPermissionModel({
    required this.id,
    required this.name,
    required this.description,
    required this.riskLevel,
    required this.icon,
    this.isGranted = true,
  });
}

class InstalledAppModel {
  final String id;
  final String name;
  final String packageName;
  final String version;
  final String developer;
  final IconData icon;
  final RiskLevel riskLevel;
  final int riskScore; // 0 (Safe) to 100 (Critical)
  final String category;
  final List<AppPermissionModel> permissions;
  final int trackersCount;
  final String networkUsage;
  final String threatDescription;
  final bool isQuarantined;
  final DateTime installDate;

  // Extended realistic app & network risk telemetry
  final int networkRiskScore; // 0 (Safe) to 100 (Critical network harm)
  final RiskLevel networkRiskLevel;
  final bool allowsCleartextTraffic;
  final bool isSideloaded;
  final bool isSystemApp;
  final bool hasLaunchIntent;
  final bool isCameraApp;
  final String installerSource;
  final List<String> networkFindings;
  final int rxBytes;
  final int txBytes;

  const InstalledAppModel({
    required this.id,
    required this.name,
    required this.packageName,
    required this.version,
    required this.developer,
    required this.icon,
    required this.riskLevel,
    required this.riskScore,
    required this.category,
    required this.permissions,
    required this.trackersCount,
    required this.networkUsage,
    required this.threatDescription,
    this.isQuarantined = false,
    required this.installDate,
    this.networkRiskScore = 0,
    this.networkRiskLevel = RiskLevel.safe,
    this.allowsCleartextTraffic = false,
    this.isSideloaded = false,
    this.isSystemApp = false,
    this.hasLaunchIntent = true,
    this.isCameraApp = false,
    this.installerSource = 'Google Play Store',
    this.networkFindings = const [],
    this.rxBytes = 0,
    this.txBytes = 0,
  });

  bool get hasHarmfulNetworkBehavior =>
      networkRiskLevel == RiskLevel.critical ||
      networkRiskLevel == RiskLevel.high ||
      networkRiskScore >= 50;
}

class HarmfulNetworkModel {
  final String id;
  final String networkName;
  final String networkType; // Wi-Fi, Hotspot, DNS, Proxy, Endpoint
  final String ipOrBssid;
  final String encryptionType;
  final int riskScore; // 0-100 (Critical >= 75)
  final RiskLevel riskLevel;
  final List<String> harmIndicators;
  final String threatSummary;
  final bool isBlocked;
  final bool isActiveConnection;

  const HarmfulNetworkModel({
    required this.id,
    required this.networkName,
    required this.networkType,
    required this.ipOrBssid,
    required this.encryptionType,
    required this.riskScore,
    required this.riskLevel,
    required this.harmIndicators,
    required this.threatSummary,
    this.isBlocked = false,
    this.isActiveConnection = false,
  });

  HarmfulNetworkModel copyWith({bool? isBlocked}) {
    return HarmfulNetworkModel(
      id: id,
      networkName: networkName,
      networkType: networkType,
      ipOrBssid: ipOrBssid,
      encryptionType: encryptionType,
      riskScore: riskScore,
      riskLevel: riskLevel,
      harmIndicators: harmIndicators,
      threatSummary: threatSummary,
      isBlocked: isBlocked ?? this.isBlocked,
      isActiveConnection: isActiveConnection,
    );
  }
}

class NetworkAuditResult {
  final DateTime auditedAt;
  final bool isConnected;
  final String transportType;
  final String ssid;
  final bool isVpnActive;
  final bool isValidated;
  final bool isCaptivePortal;
  final bool privateDnsActive;
  final String? privateDnsServer;
  final List<String> dnsServers;
  final String? httpProxy;
  final String localIp;
  final String interfaceName;
  final int overallNetworkRiskScore; // 0-100 (100 = critical harm)
  final RiskLevel overallRiskLevel;
  final List<HarmfulNetworkModel> detectedNetworks;
  final List<String> securityRecommendations;
  final bool isLiveNativeAudit;
  final bool wifiPermissionGranted;
  final bool locationEnabled;
  final int nearbyWifiCount;

  const NetworkAuditResult({
    required this.auditedAt,
    required this.isConnected,
    required this.transportType,
    required this.ssid,
    required this.isVpnActive,
    required this.isValidated,
    required this.isCaptivePortal,
    required this.privateDnsActive,
    this.privateDnsServer,
    required this.dnsServers,
    this.httpProxy,
    required this.localIp,
    required this.interfaceName,
    required this.overallNetworkRiskScore,
    required this.overallRiskLevel,
    required this.detectedNetworks,
    required this.securityRecommendations,
    this.isLiveNativeAudit = false,
    this.wifiPermissionGranted = true,
    this.locationEnabled = true,
    this.nearbyWifiCount = 0,
  });

  int get criticalNetworksCount =>
      detectedNetworks.where((n) => !n.isBlocked && n.riskLevel == RiskLevel.critical).length;
}

class DeviceHealthAuditResult {
  final String model;
  final String manufacturer;
  final String osVersion;
  final int sdkInt;
  final String securityPatch;
  final String buildTags;
  final bool isTestKeys;
  final bool hasSuBinary;
  final bool adbEnabled;
  final bool devOptionsEnabled;
  final bool isDeviceSecure;
  final int integrityScore;

  const DeviceHealthAuditResult({
    required this.model,
    required this.manufacturer,
    required this.osVersion,
    required this.sdkInt,
    required this.securityPatch,
    required this.buildTags,
    required this.isTestKeys,
    required this.hasSuBinary,
    required this.adbEnabled,
    required this.devOptionsEnabled,
    required this.isDeviceSecure,
    required this.integrityScore,
  });
}

class ScanResultModel {
  final DateTime scanTime;
  final int totalAppsScanned;
  final int safeCount;
  final int mediumCount;
  final int highCount;
  final int criticalCount;
  final List<InstalledAppModel> detectedThreats;
  final int securityScore; // 0-100

  const ScanResultModel({
    required this.scanTime,
    required this.totalAppsScanned,
    required this.safeCount,
    required this.mediumCount,
    required this.highCount,
    required this.criticalCount,
    required this.detectedThreats,
    required this.securityScore,
  });
}

class LanguageModel {
  final String code;
  final String name;
  final String nativeName;
  final String flagEmoji;
  final bool isPopular;

  const LanguageModel({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flagEmoji,
    this.isPopular = false,
  });
}

class OnboardingSlideModel {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final List<String> highlightTags;

  const OnboardingSlideModel({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.highlightTags,
  });
}

class TranscriptSegmentModel {
  final String timestamp; // e.g. "00:15"
  final String speaker;
  final String text;
  final bool isHighlight;

  const TranscriptSegmentModel({
    required this.timestamp,
    required this.speaker,
    required this.text,
    this.isHighlight = false,
  });
}

class AiThreatVideoModel {
  final String id;
  final String title;
  final String appName;
  final String duration;
  final String quality;
  final String summary;
  final List<TranscriptSegmentModel> transcript;
  final List<String> remediationSteps;

  const AiThreatVideoModel({
    required this.id,
    required this.title,
    required this.appName,
    required this.duration,
    required this.quality,
    required this.summary,
    required this.transcript,
    required this.remediationSteps,
  });
}

enum EvidenceFileType { screenshot, documentPdf, callLog }

class EvidenceFileModel {
  final String id;
  final String fileName;
  final String fileSize;
  final EvidenceFileType fileType;
  final String aiExtractedMetadata;
  final DateTime uploadTime;

  const EvidenceFileModel({
    required this.id,
    required this.fileName,
    required this.fileSize,
    required this.fileType,
    required this.aiExtractedMetadata,
    required this.uploadTime,
  });
}

enum FraudStatus { submitted, dispatched, underInvestigation, resolved }

class FraudReportModel {
  final String id;
  final String referenceNumber; // e.g. CRN-2026-9842019
  final String title;
  final String category;
  final String lossAmount;
  final String scammerIdentifier;
  final String incidentSummary;
  final String? associatedAppName;
  final String aiGeneratedComplaintBody;
  final FraudStatus status;
  final DateTime dateReported;
  final List<EvidenceFileModel> attachedEvidence;

  const FraudReportModel({
    required this.id,
    required this.referenceNumber,
    required this.title,
    required this.category,
    required this.lossAmount,
    required this.scammerIdentifier,
    required this.incidentSummary,
    this.associatedAppName,
    required this.aiGeneratedComplaintBody,
    required this.status,
    required this.dateReported,
    required this.attachedEvidence,
  });
}

enum ChatSender { user, ai }

class AgentToolStep {
  final String toolName;
  final String summary;
  final bool succeeded;

  const AgentToolStep({
    required this.toolName,
    required this.summary,
    this.succeeded = true,
  });
}

class ChatMessageModel {
  final String id;
  final ChatSender sender;
  final String text;
  final DateTime timestamp;
  final RiskLevel? riskLevel;
  final String? actionLabel;
  final String? actionRoute;
  final InstalledAppModel? actionApp;
  final List<String>? suggestedFollowUps;
  final List<AgentToolStep> toolSteps;
  final bool isVoiceOrigin;

  const ChatMessageModel({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.riskLevel,
    this.actionLabel,
    this.actionRoute,
    this.actionApp,
    this.suggestedFollowUps,
    this.toolSteps = const [],
    this.isVoiceOrigin = false,
  });
}

class ChatSessionModel {
  final String id;
  final String title;
  final DateTime lastMessageTime;
  final int messageCount;
  final String lastMessagePreview;

  const ChatSessionModel({
    required this.id,
    required this.title,
    required this.lastMessageTime,
    required this.messageCount,
    required this.lastMessagePreview,
  });
}
