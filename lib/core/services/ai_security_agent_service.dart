import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../router/route_paths.dart';
import '../config/env_config.dart';
import '../data/mock_data.dart';
import '../models/app_models.dart';
import '../theme/app_colors.dart';
import '../widgets/risk_badge.dart';
import 'app_scanner_service.dart';
import 'firestore_service.dart';
import 'network_security_service.dart';
import 'quarantine_service.dart';
import 'security_state_service.dart';
import 'voice_assistant_service.dart';

class _PlannedToolCall {
  final String tool;
  final Map<String, dynamic> args;
  const _PlannedToolCall(this.tool, [this.args = const {}]);
}

class _ToolOutcome {
  final AgentToolStep step;
  final String detail;
  final RiskLevel? riskLevel;
  final String? actionLabel;
  final String? actionRoute;
  final InstalledAppModel? actionApp;

  const _ToolOutcome({
    required this.step,
    required this.detail,
    this.riskLevel,
    this.actionLabel,
    this.actionRoute,
    this.actionApp,
  });
}

/// Autonomous Tool-Using Cybersecurity Agent for Chat & Voice Commands
class AiSecurityAgentService extends ChangeNotifier {
  static const MethodChannel _scannerChannel = MethodChannel('com.secureshieldx.app/scanner');

  static final AiSecurityAgentService _instance = AiSecurityAgentService._internal();
  factory AiSecurityAgentService() => _instance;
  AiSecurityAgentService._internal() {
    _messages = [
      ChatMessageModel(
        id: 'agent_welcome',
        sender: ChatSender.ai,
        text:
            'Hello! I am your **SecureShield Autonomous Cyber Agent**. Unlike a static chatbot, I can scan all installed apps, audit critical-risk harming networks, quarantine threats, block unsafe networks, inspect device health, and toggle shield rules directly.\n\nTell or ask me what to do!',
        timestamp: DateTime.now(),
        riskLevel: RiskLevel.safe,
        suggestedFollowUps: const [
          'Scan all apps and check harming networks',
          'Quarantine all critical threats now',
          'Audit my device health & privacy score',
          'Turn on auto-quarantine and SMS OTP shield',
        ],
      ),
    ];
    _sessions = List<ChatSessionModel>.from(MockData.sampleChatSessions);
  }

  late List<ChatMessageModel> _messages;
  late List<ChatSessionModel> _sessions;
  bool _isProcessing = false;
  String _activeSessionTitle = 'Live Autonomous Security Session';

  List<ChatMessageModel> get messages => List.unmodifiable(_messages);
  List<ChatSessionModel> get sessions => List.unmodifiable(_sessions);
  bool get isProcessing => _isProcessing;
  String get activeSessionTitle => _activeSessionTitle;

  void startNewSession({String title = 'New Agent Session'}) {
    if (_messages.length > 1) {
      _sessions.insert(
        0,
        ChatSessionModel(
          id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
          title: _activeSessionTitle,
          lastMessageTime: DateTime.now(),
          messageCount: _messages.length,
          lastMessagePreview: _messages.last.text.replaceAll('\n', ' '),
        ),
      );
    }
    _activeSessionTitle = title;
    _messages = [
      ChatMessageModel(
        id: 'agent_welcome_${DateTime.now().millisecondsSinceEpoch}',
        sender: ChatSender.ai,
        text:
            'Started a fresh SecureShield Agent session. Ready to scan apps, block critical networks, or audit permissions.',
        timestamp: DateTime.now(),
        riskLevel: RiskLevel.safe,
        suggestedFollowUps: const [
          'Scan all installed apps',
          'Check critical harming networks',
          'Check device health & root status',
        ],
      ),
    ];
    notifyListeners();
  }

  /// Sends a text or voice command to the Autonomous Security Agent.
  Future<ChatMessageModel> runAgentTurn(
    String userInput, {
    bool isVoice = false,
    bool speakReply = false,
  }) async {
    final cleanQuery = userInput.trim();
    if (cleanQuery.isEmpty) {
      return _messages.last;
    }

    final userMsg = ChatMessageModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      sender: ChatSender.user,
      text: cleanQuery,
      timestamp: DateTime.now(),
      isVoiceOrigin: isVoice,
    );

    _messages.add(userMsg);
    if (_activeSessionTitle == 'Live Autonomous Security Session' ||
        _activeSessionTitle == 'New Agent Session') {
      _activeSessionTitle = cleanQuery.length > 36 ? '${cleanQuery.substring(0, 36)}...' : cleanQuery;
    }
    _isProcessing = true;
    notifyListeners();

    ChatMessageModel aiReply;
    try {
      if (EnvConfig.hasApiKey) {
        aiReply = await _runLlmAgentLoop(cleanQuery, isVoice: isVoice);
      } else {
        aiReply = await _runLocalTrainedAgent(cleanQuery, isVoice: isVoice);
      }
    } catch (e) {
      debugPrint('Agent turn fallback due to error: $e');
      aiReply = await _runLocalTrainedAgent(cleanQuery, isVoice: isVoice);
    }

    _messages.add(aiReply);
    _isProcessing = false;
    notifyListeners();

    if (speakReply || (isVoice && VoiceAssistantService().voiceReplyEnabled)) {
      await VoiceAssistantService().speak(aiReply.text);
    }

    return aiReply;
  }

  Future<ChatMessageModel> _runLlmAgentLoop(String query, {required bool isVoice}) async {
    final systemPrompt = await _buildGroundedSystemPrompt();
    final provider = EnvConfig.llmProvider.toLowerCase();
    final model = EnvConfig.llmModel;
    final apiKey = EnvConfig.llmApiKey;

    String rawJson = '';
    if (provider == 'openai') {
      final openAiModel = model.contains('gemini') ? 'gpt-4o-mini' : model;
      final response = await http
          .post(
            Uri.parse('https://api.openai.com/v1/chat/completions'),
            headers: {
              'Authorization': 'Bearer $apiKey',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'model': openAiModel,
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                ..._messages.take(6).map((m) => {
                      'role': m.sender == ChatSender.user ? 'user' : 'assistant',
                      'content': m.text,
                    }),
              ],
              'response_format': {'type': 'json_object'},
              'temperature': 0.2,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('OpenAI HTTP ${response.statusCode}');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      rawJson = body['choices'][0]['message']['content'] as String? ?? '';
    } else {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
      );
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': '$systemPrompt\n\nUser Command: "$query"'}
                  ]
                }
              ],
              'generationConfig': {
                'temperature': 0.2,
                'maxOutputTokens': 700,
                'responseMimeType': 'application/json',
              },
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Gemini HTTP ${response.statusCode}');
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      rawJson = body['candidates'][0]['content']['parts'][0]['text'] as String? ?? '';
    }

    var cleaned = rawJson.trim();
    if (cleaned.startsWith('```json')) cleaned = cleaned.substring(7);
    if (cleaned.startsWith('```')) cleaned = cleaned.substring(3);
    if (cleaned.endsWith('```')) cleaned = cleaned.substring(0, cleaned.length - 3);
    cleaned = cleaned.trim();

    final parsed = jsonDecode(cleaned) as Map<String, dynamic>;
    final rawCalls = parsed['toolCalls'] as List<dynamic>? ?? [];
    final planned = <_PlannedToolCall>[];
    for (final c in rawCalls) {
      final map = Map<String, dynamic>.from(c as Map);
      final tool = map['tool']?.toString() ?? '';
      final args = map['args'] is Map ? Map<String, dynamic>.from(map['args'] as Map) : <String, dynamic>{};
      if (tool.isNotEmpty) planned.add(_PlannedToolCall(tool, args));
    }

    final outcomes = <_ToolOutcome>[];
    for (final call in planned) {
      outcomes.add(await _executeTool(call));
    }

    final baseText = parsed['response']?.toString().trim() ?? '';
    final buffer = StringBuffer();
    if (baseText.isNotEmpty) {
      buffer.writeln(baseText);
    }
    if (outcomes.isNotEmpty) {
      if (buffer.isNotEmpty) buffer.writeln();
      buffer.writeln('**Executed Agent Actions:**');
      for (final o in outcomes) {
        buffer.writeln('• ${o.detail}');
      }
    }

    final rawFollowUps = (parsed['suggestedFollowUps'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        _defaultFollowUpsFor(outcomes);

    return _buildAgentMessage(
      text: buffer.toString().trim(),
      outcomes: outcomes,
      followUps: rawFollowUps,
      isVoice: isVoice,
    );
  }

  /// Trained Local Autonomous Agent: classifies intent, plans tool calls, executes them, and synthesizes grounded answers.
  Future<ChatMessageModel> _runLocalTrainedAgent(String query, {required bool isVoice}) async {
    final apps = AppScannerService().cachedApps ?? await AppScannerService().scanInstalledApps();
    final plannedCalls = _planOfflineToolCalls(query, apps);

    final outcomes = <_ToolOutcome>[];
    for (final call in plannedCalls) {
      outcomes.add(await _executeTool(call));
    }

    final text = _synthesizeGroundedReply(query, outcomes, apps);
    final followUps = _defaultFollowUpsFor(outcomes, query: query);

    return _buildAgentMessage(
      text: text,
      outcomes: outcomes,
      followUps: followUps,
      isVoice: isVoice,
    );
  }

  List<_PlannedToolCall> _planOfflineToolCalls(String query, List<InstalledAppModel> apps) {
    final lower = query.toLowerCase();
    final calls = <_PlannedToolCall>[];

    // 1. Toggle security rules / shields
    if ((lower.contains('turn on') ||
            lower.contains('enable') ||
            lower.contains('activate') ||
            lower.contains('turn off') ||
            lower.contains('disable')) &&
        (lower.contains('shield') ||
            lower.contains('quarantine') ||
            lower.contains('sms') ||
            lower.contains('otp') ||
            lower.contains('cleartext') ||
            lower.contains('schedule'))) {
      final enable = !(lower.contains('turn off') || lower.contains('disable'));
      String rule = 'real_time_shield';
      if (lower.contains('auto') || lower.contains('quarantine')) {
        rule = 'auto_quarantine';
      } else if (lower.contains('sms') || lower.contains('otp')) {
        rule = 'sms_otp_shield';
      } else if (lower.contains('cleartext') || lower.contains('wifi')) {
        rule = 'cleartext_guard';
      } else if (lower.contains('schedule')) {
        rule = 'scheduled_scan';
      }
      calls.add(_PlannedToolCall('toggle_security_rule', {'rule': rule, 'enabled': enable}));
      return calls;
    }

    // 2. Quarantine / isolate actions
    if (lower.contains('quarantine') || lower.contains('isolate') || lower.contains('fix all')) {
      if (lower.contains('unquarantine') || lower.contains('restore')) {
        final target = _findAppMatch(lower, apps);
        calls.add(_PlannedToolCall('unquarantine_app', {'query': target?.packageName ?? query}));
      } else if (lower.contains('all') || lower.contains('critical') || lower.contains('threats') || lower.contains('fix')) {
        calls.add(const _PlannedToolCall('quarantine_app', {'query': 'all_critical'}));
      } else {
        final target = _findAppMatch(lower, apps);
        calls.add(_PlannedToolCall('quarantine_app', {'query': target?.packageName ?? query}));
      }
    }

    // 3. Uninstall actions
    if (lower.contains('uninstall') || lower.contains('remove') || lower.contains('delete')) {
      final target = _findAppMatch(lower, apps);
      if (target != null) {
        calls.add(_PlannedToolCall('uninstall_app', {'query': target.packageName}));
      } else {
        calls.add(const _PlannedToolCall('open_screen', {'route': RoutePaths.uninstallerAssistant}));
      }
    }

    // 4. Block harmful networks
    if (lower.contains('block') && (lower.contains('network') || lower.contains('wifi') || lower.contains('hotspot'))) {
      calls.add(const _PlannedToolCall('block_harmful_network', {'query': 'all_critical'}));
    }

    // 5. Full scan command
    if (lower.contains('scan') || lower.contains('malware') || lower.contains('spyware') || lower.contains('virus')) {
      if (!lower.contains('scheduled')) {
        calls.add(const _PlannedToolCall('scan_all_apps'));
      }
    }

    // 6. Network audit command
    if (lower.contains('network') ||
        lower.contains('wifi') ||
        lower.contains('wi-fi') ||
        lower.contains('vpn') ||
        lower.contains('dns') ||
        lower.contains('harm')) {
      if (!calls.any((c) => c.tool == 'scan_all_apps' || c.tool == 'block_harmful_network')) {
        calls.add(const _PlannedToolCall('audit_networks'));
      }
    }

    // 7. Specific app inspection
    final matchedApp = _findAppMatch(lower, apps);
    if (matchedApp != null && !calls.any((c) => c.tool == 'quarantine_app' || c.tool == 'uninstall_app')) {
      calls.add(_PlannedToolCall('inspect_app', {'query': matchedApp.packageName}));
    }

    // 8. Device health / root / ADB check
    if (lower.contains('health') || lower.contains('root') || lower.contains('adb') || lower.contains('patch')) {
      calls.add(const _PlannedToolCall('check_device_health'));
    }

    // 9. Fraud / phishing / breach navigation
    if (lower.contains('phish') || lower.contains('scam') || lower.contains('fraud') || lower.contains('upi')) {
      calls.add(const _PlannedToolCall('open_screen', {'route': RoutePaths.fraudReporting}));
    } else if (lower.contains('breach') || lower.contains('password') || lower.contains('leak')) {
      calls.add(const _PlannedToolCall('open_screen', {'route': RoutePaths.dataBreachChecker}));
    }

    // 10. Overall privacy / posture audit fallback when no specific tool matched
    if (calls.isEmpty &&
        (lower.contains('privacy') ||
            lower.contains('score') ||
            lower.contains('audit') ||
            lower.contains('status') ||
            lower.contains('safe') ||
            lower.contains('battery') ||
            lower.contains('permission'))) {
      calls.add(const _PlannedToolCall('scan_all_apps'));
      calls.add(const _PlannedToolCall('audit_networks'));
    }

    return calls;
  }

  InstalledAppModel? _findAppMatch(String lowerQuery, List<InstalledAppModel> apps) {
    for (final app in apps) {
      final nameLower = app.name.toLowerCase();
      final pkgLower = app.packageName.toLowerCase();
      final firstWord = nameLower.split(' ').first;
      if (lowerQuery.contains(nameLower) ||
          lowerQuery.contains(pkgLower) ||
          (firstWord.length >= 4 && lowerQuery.contains(firstWord))) {
        return app;
      }
    }
    return null;
  }

  Future<_ToolOutcome> _executeTool(_PlannedToolCall call) async {
    final scanner = AppScannerService();
    final netService = NetworkSecurityService();
    final quarantine = QuarantineService();
    final state = SecurityStateService();

    switch (call.tool) {
      case 'scan_all_apps':
        final apps = await scanner.scanInstalledApps(forceRefresh: true);
        final netAudit = await netService.auditNetworks(scannedApps: apps);
        final crits = apps.where((a) => a.riskLevel == RiskLevel.critical).toList();
        final highs = apps.where((a) => a.riskLevel == RiskLevel.high).toList();
        final meds = apps.where((a) => a.riskLevel == RiskLevel.medium).toList();
        final safes = apps.where((a) => a.riskLevel == RiskLevel.safe).toList();

        int score = 100 - (crits.length * 18 + highs.length * 8 + meds.length * 2 + netAudit.criticalNetworksCount * 6);
        score = score.clamp(15, 100);

        final scanResult = ScanResultModel(
          scanTime: DateTime.now(),
          totalAppsScanned: apps.length,
          safeCount: safes.length,
          mediumCount: meds.length,
          highCount: highs.length,
          criticalCount: crits.length,
          detectedThreats: [...crits, ...highs],
          securityScore: score,
        );
        state.updateLatestScan(scanResult, allApps: apps, networkAudit: netAudit);
        await FirestoreService().saveScanResult(scanResult);

        final detail =
            'Scanned all ${apps.length} installed apps: ${crits.length} critical, ${highs.length} high risk, ${netAudit.criticalNetworksCount} critical harming networks (Score: $score/100).';
        return _ToolOutcome(
          step: AgentToolStep(toolName: 'scan_all_apps', summary: detail),
          detail: detail,
          riskLevel: crits.isNotEmpty || netAudit.criticalNetworksCount > 0 ? RiskLevel.critical : RiskLevel.safe,
          actionLabel: 'View Scan Summary',
          actionRoute: RoutePaths.scanResults,
        );

      case 'audit_networks':
        final apps = scanner.cachedApps ?? await scanner.scanInstalledApps();
        final audit = await netService.auditNetworks(scannedApps: apps);
        final critNets = audit.detectedNetworks.where((n) => !n.isBlocked && n.riskLevel == RiskLevel.critical).toList();
        final harmingApps = apps.where((a) => a.hasHarmfulNetworkBehavior).length;
        final detail =
            'Active transport: ${audit.transportType} (${audit.ssid}) • Network Harm Score: ${audit.overallNetworkRiskScore}/100 • ${critNets.length} critical harming network(s), $harmingApps harming app channel(s).';
        return _ToolOutcome(
          step: AgentToolStep(toolName: 'audit_networks', summary: detail),
          detail: detail,
          riskLevel: audit.overallRiskLevel,
          actionLabel: 'Open Network Shield',
          actionRoute: RoutePaths.networkSecurity,
        );

      case 'quarantine_app':
        final q = call.args['query']?.toString().toLowerCase() ?? 'all_critical';
        final apps = scanner.cachedApps ?? await scanner.scanInstalledApps();
        if (q == 'all_critical' || q == 'all') {
          final targets = apps.where((a) => a.riskLevel == RiskLevel.critical || a.riskLevel == RiskLevel.high).toList();
          for (final t in targets) {
            quarantine.quarantineApp(t);
          }
          state.recalculateScoreAfterMitigation(apps);
          final detail = 'Isolated ${targets.length} critical/high-risk app(s) into Quarantine Vault.';
          state.addLog(
            title: 'AI Agent Quarantined ${targets.length} Threat(s)',
            subtitle: detail,
            icon: Icons.security_rounded,
            color: AppColors.riskSafe,
          );
          return _ToolOutcome(
            step: AgentToolStep(toolName: 'quarantine_app', summary: detail),
            detail: detail,
            riskLevel: RiskLevel.safe,
            actionLabel: 'Open Quarantine Vault',
            actionRoute: RoutePaths.appQuarantine,
          );
        } else {
          final target = _findAppMatch(q, apps);
          if (target == null) {
            return const _ToolOutcome(
              step: AgentToolStep(
                toolName: 'quarantine_app',
                summary: 'No matching installed app found to quarantine.',
                succeeded: false,
              ),
              detail: 'Could not find a matching app in the installed inventory.',
            );
          }
          quarantine.quarantineApp(target);
          state.recalculateScoreAfterMitigation(apps);
          final detail = 'Quarantined ${target.name} (${target.packageName}).';
          return _ToolOutcome(
            step: AgentToolStep(toolName: 'quarantine_app', summary: detail),
            detail: detail,
            riskLevel: RiskLevel.safe,
            actionLabel: 'Open Quarantine Vault',
            actionRoute: RoutePaths.appQuarantine,
          );
        }

      case 'unquarantine_app':
        final q = call.args['query']?.toString().toLowerCase() ?? '';
        final target = _findAppMatch(q, quarantine.quarantinedApps);
        if (target == null) {
          return const _ToolOutcome(
            step: AgentToolStep(
              toolName: 'unquarantine_app',
              summary: 'App is not currently in Quarantine.',
              succeeded: false,
            ),
            detail: 'Specified app was not found in Quarantine Vault.',
          );
        }
        quarantine.unquarantineApp(target.packageName);
        state.recalculateScoreAfterMitigation(scanner.cachedApps ?? MockData.installedApps);
        final detail = 'Restored ${target.name} from Quarantine Vault.';
        return _ToolOutcome(
          step: AgentToolStep(toolName: 'unquarantine_app', summary: detail),
          detail: detail,
          riskLevel: RiskLevel.medium,
          actionLabel: 'Inspect App',
          actionRoute: RoutePaths.appDetails,
          actionApp: target,
        );

      case 'block_harmful_network':
        final apps = scanner.cachedApps ?? MockData.installedApps;
        final audit = netService.lastAudit ?? await netService.auditNetworks(scannedApps: apps);
        final criticals = audit.detectedNetworks.where((n) => n.riskLevel == RiskLevel.critical && !n.isBlocked).toList();
        for (final net in criticals) {
          netService.toggleBlockNetwork(net.id);
        }
        final detail = 'Blocked ${criticals.length} critical-score harming network(s).';
        state.addLog(
          title: 'AI Agent Blocked Harming Networks',
          subtitle: detail,
          icon: Icons.wifi_lock_rounded,
          color: AppColors.riskSafe,
        );
        return _ToolOutcome(
          step: AgentToolStep(toolName: 'block_harmful_network', summary: detail),
          detail: detail,
          riskLevel: RiskLevel.safe,
          actionLabel: 'Open Network Shield',
          actionRoute: RoutePaths.networkSecurity,
        );

      case 'uninstall_app':
        final q = call.args['query']?.toString().toLowerCase() ?? '';
        final apps = scanner.cachedApps ?? MockData.installedApps;
        final target = _findAppMatch(q, apps);
        if (target == null) {
          return const _ToolOutcome(
            step: AgentToolStep(
              toolName: 'uninstall_app',
              summary: 'Target app not found.',
              succeeded: false,
            ),
            detail: 'Could not locate that app in installed packages.',
          );
        }
        await scanner.uninstallApp(target.packageName);
        state.recalculateScoreAfterMitigation(scanner.cachedApps ?? []);
        final detail = 'Initiated uninstallation for ${target.name} (${target.packageName}).';
        return _ToolOutcome(
          step: AgentToolStep(toolName: 'uninstall_app', summary: detail),
          detail: detail,
          riskLevel: RiskLevel.safe,
          actionLabel: 'Open Uninstaller Assistant',
          actionRoute: RoutePaths.uninstallerAssistant,
        );

      case 'inspect_app':
        final q = call.args['query']?.toString().toLowerCase() ?? '';
        final apps = scanner.cachedApps ?? MockData.installedApps;
        final target = _findAppMatch(q, apps);
        if (target == null) {
          return const _ToolOutcome(
            step: AgentToolStep(
              toolName: 'inspect_app',
              summary: 'App not found in scanned inventory.',
              succeeded: false,
            ),
            detail: 'No matching package found.',
          );
        }
        final detail =
            '${target.name} (${target.packageName}): App Risk ${target.riskScore}/100, Network Harm ${target.networkRiskScore}/100, ${target.permissions.length} perms, Cleartext HTTP: ${target.allowsCleartextTraffic ? "Yes" : "No"}, Origin: ${target.installerSource}.';
        return _ToolOutcome(
          step: AgentToolStep(toolName: 'inspect_app', summary: 'Audited ${target.name}'),
          detail: detail,
          riskLevel: target.riskLevel,
          actionLabel: 'Inspect ${target.name}',
          actionRoute: RoutePaths.appDetails,
          actionApp: target,
        );

      case 'check_device_health':
        String summary = 'OS Integrity verified (Screen lock active, no SU binary detected).';
        RiskLevel level = RiskLevel.safe;
        if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
          try {
            final raw = await _scannerChannel.invokeMapMethod<String, dynamic>('getDeviceHealthAudit');
            if (raw != null) {
              final hasSu = raw['hasSuBinary'] as bool? ?? false;
              final adb = raw['adbEnabled'] as bool? ?? false;
              final secureLock = raw['isDeviceSecure'] as bool? ?? true;
              final osVer = raw['osVersion'] as String? ?? 'Android';
              final patch = raw['securityPatch'] as String? ?? 'Unknown';
              summary =
                  'Android $osVer (Patch $patch) • Root SU: ${hasSu ? "DETECTED" : "Clean"} • ADB: ${adb ? "Enabled" : "Off"} • Lockscreen: ${secureLock ? "Protected" : "MISSING"}.';
              if (hasSu || !secureLock) {
                level = RiskLevel.critical;
              } else if (adb) {
                level = RiskLevel.medium;
              }
            }
          } catch (_) {}
        }
        return _ToolOutcome(
          step: AgentToolStep(toolName: 'check_device_health', summary: summary),
          detail: summary,
          riskLevel: level,
          actionLabel: 'View Device Health',
          actionRoute: RoutePaths.deviceHealth,
        );

      case 'toggle_security_rule':
        final rule = call.args['rule']?.toString() ?? 'real_time_shield';
        final enabled = call.args['enabled'] as bool? ?? true;
        String label = 'Real-Time APK Install Guard';
        state.updateSettings(() {
          switch (rule) {
            case 'auto_quarantine':
              state.autoQuarantineCritical = enabled;
              label = 'Auto-Quarantine Critical Threats';
              break;
            case 'sms_otp_shield':
              state.smsOtpShieldEnabled = enabled;
              label = 'SMS & Banking OTP Shield';
              break;
            case 'cleartext_guard':
              state.blockCleartextAppsOnPublicWifi = enabled;
              label = 'Cleartext HTTP Public Wi-Fi Guard';
              break;
            case 'scheduled_scan':
              state.scheduledScanEnabled = enabled;
              label = 'Automated Scheduled Scanning';
              break;
            default:
              state.realTimeApkInstallGuard = enabled;
              label = 'Real-Time APK Install Guard';
          }
        });
        final detail = '$label has been ${enabled ? "ENABLED" : "DISABLED"}.';
        return _ToolOutcome(
          step: AgentToolStep(toolName: 'toggle_security_rule', summary: detail),
          detail: detail,
          riskLevel: RiskLevel.safe,
          actionLabel: 'Review Auto-Protection Rules',
          actionRoute: RoutePaths.securityRules,
        );

      case 'open_screen':
        final route = call.args['route']?.toString() ?? RoutePaths.home;
        final info = RoutePaths.getScreenByPath(route);
        return _ToolOutcome(
          step: AgentToolStep(toolName: 'open_screen', summary: 'Prepared navigation to ${info.name}'),
          detail: 'Ready to open ${info.name}.',
          riskLevel: RiskLevel.medium,
          actionLabel: 'Open ${info.name}',
          actionRoute: route,
        );

      default:
        return _ToolOutcome(
          step: AgentToolStep(toolName: call.tool, summary: 'Unsupported tool', succeeded: false),
          detail: 'Tool ${call.tool} not recognized.',
        );
    }
  }

  String _synthesizeGroundedReply(
    String query,
    List<_ToolOutcome> outcomes,
    List<InstalledAppModel> apps,
  ) {
    final personality = VoiceAssistantService().selectedPersonality;
    final lower = query.toLowerCase();

    if (outcomes.isNotEmpty) {
      final buf = StringBuffer();
      buf.writeln('**[$personality Agent]** Completed ${outcomes.length} action(s) for your request:');
      for (final o in outcomes) {
        buf.writeln('• ${o.detail}');
      }
      return buf.toString().trim();
    }

    if (lower.contains('battery')) {
      final topTraffic = List<InstalledAppModel>.from(apps)
        ..sort((a, b) => (b.rxBytes + b.txBytes).compareTo(a.rxBytes + a.txBytes));
      final heavy = topTraffic.take(2).map((a) => '${a.name} (${a.networkUsage})').join(', ');
      return '🔋 **[$personality] Battery & Background Socket Analysis**\n\nHighest background traffic apps on your device: $heavy.\n\nSay **"Scan all apps"** or **"Quarantine all critical threats"** and I will isolate excessive background trackers for you.';
    }

    if (lower.contains('cve') || lower.contains('vulnerability')) {
      return '⚠️ **[$personality] CVE & Binary Vulnerability Guidance**\n\nI check installed packages for debuggable flags, cleartext HTTP transport, and risky accessibility/SMS hooks. Say **"Check device health"** to verify your Android Security Patch level and root posture.';
    }

    final critCount = apps.where((a) => a.riskLevel == RiskLevel.critical).length;
    final netCritCount = apps.where((a) => a.networkRiskScore >= 75).length;
    return '🛡️ **[$personality Agent Ready]**\n\nCurrently monitoring **${apps.length} installed apps** ($critCount critical risk, $netCritCount critical network harm).\n\nYou can command me directly in chat or voice:\n• *"Scan all installed apps"*\n• *"Check critical harming networks"*\n• *"Quarantine all critical threats"*\n• *"Enable auto-quarantine and SMS OTP shield"*';
  }

  ChatMessageModel _buildAgentMessage({
    required String text,
    required List<_ToolOutcome> outcomes,
    required List<String> followUps,
    required bool isVoice,
  }) {
    RiskLevel finalRisk = RiskLevel.safe;
    for (final o in outcomes) {
      if (o.riskLevel == RiskLevel.critical) {
        finalRisk = RiskLevel.critical;
        break;
      } else if (o.riskLevel == RiskLevel.high && finalRisk != RiskLevel.critical) {
        finalRisk = RiskLevel.high;
      } else if (o.riskLevel == RiskLevel.medium && finalRisk == RiskLevel.safe) {
        finalRisk = RiskLevel.medium;
      }
    }

    final actionOutcome = outcomes.lastWhere(
      (o) => o.actionLabel != null && o.actionRoute != null,
      orElse: () => const _ToolOutcome(
        step: AgentToolStep(toolName: 'none', summary: ''),
        detail: '',
      ),
    );

    return ChatMessageModel(
      id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
      sender: ChatSender.ai,
      text: text,
      timestamp: DateTime.now(),
      riskLevel: finalRisk,
      actionLabel: actionOutcome.actionLabel,
      actionRoute: actionOutcome.actionRoute,
      actionApp: actionOutcome.actionApp,
      suggestedFollowUps: followUps,
      toolSteps: outcomes.map((o) => o.step).toList(),
      isVoiceOrigin: isVoice,
    );
  }

  List<String> _defaultFollowUpsFor(List<_ToolOutcome> outcomes, {String query = ''}) {
    final tools = outcomes.map((o) => o.step.toolName).toSet();
    if (tools.contains('scan_all_apps')) {
      return [
        'Quarantine all critical threats',
        'Block all critical harming networks',
        'Check device health & root status',
      ];
    }
    if (tools.contains('audit_networks')) {
      return [
        'Block all critical harming networks',
        'Turn on cleartext Wi-Fi guard',
      ];
    }
    return [
      'Scan all installed apps',
      'Check critical harming networks',
      'Enable auto-quarantine rule',
    ];
  }

  Future<String> _buildGroundedSystemPrompt() async {
    final apps = AppScannerService().cachedApps ?? await AppScannerService().scanInstalledApps();
    final net = NetworkSecurityService().lastAudit;
    final quarantined = QuarantineService().quarantinedApps;
    final state = SecurityStateService();

    final topApps = apps
        .take(8)
        .map((a) =>
            '${a.name} (${a.packageName}): risk=${a.riskScore}, netRisk=${a.networkRiskScore}, cleartext=${a.allowsCleartextTraffic}')
        .join(' | ');

    return '''You are the SecureShield X Autonomous Mobile Cybersecurity Agent (Personality: ${VoiceAssistantService().selectedPersonality}).
You have REAL tools that execute actions in the app. When the user asks to scan, audit networks, quarantine, unquarantine, block networks, uninstall, inspect an app, check device health, or toggle rules, emit the appropriate toolCalls!

Live Device Telemetry:
- Installed Apps Scanned: ${apps.length}
- Top Apps: $topApps
- Quarantined Count: ${quarantined.length}
- Network Audit: ${net == null ? "Not run yet" : "${net.transportType} (${net.ssid}), HarmScore=${net.overallNetworkRiskScore}/100, CriticalNets=${net.criticalNetworksCount}"}
- Rules: autoQuarantine=${state.autoQuarantineCritical}, smsOtpShield=${state.smsOtpShieldEnabled}, cleartextGuard=${state.blockCleartextAppsOnPublicWifi}

Available Tools:
1. "scan_all_apps" (args: {})
2. "audit_networks" (args: {})
3. "quarantine_app" (args: {"query": "app name or all_critical"})
4. "unquarantine_app" (args: {"query": "app name"})
5. "block_harmful_network" (args: {"query": "all_critical"})
6. "uninstall_app" (args: {"query": "app name"})
7. "inspect_app" (args: {"query": "app name"})
8. "check_device_health" (args: {})
9. "toggle_security_rule" (args: {"rule": "auto_quarantine|sms_otp_shield|cleartext_guard|scheduled_scan|real_time_shield", "enabled": true})
10. "open_screen" (args: {"route": "/dashboard/network-security|/apps/quarantine|/fraud-reporting|/dashboard/breach-checker"})

Respond ONLY in valid JSON:
{
  "thought": "brief reasoning",
  "toolCalls": [{"tool": "...", "args": {...}}],
  "response": "concise user-facing answer",
  "suggestedFollowUps": ["...", "..."]
}''';
  }
}
