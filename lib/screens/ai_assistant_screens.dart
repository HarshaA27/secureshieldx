import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/config/env_config.dart';
import '../core/data/mock_data.dart';
import '../core/models/app_models.dart';
import '../core/services/ai_security_agent_service.dart';
import '../core/services/app_scanner_service.dart';
import '../core/services/network_security_service.dart';
import '../core/services/quarantine_service.dart';
import '../core/services/security_state_service.dart';
import '../core/services/voice_assistant_service.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/custom_app_bar.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_card.dart';
import '../core/widgets/risk_badge.dart';
import '../router/route_paths.dart';

/// 1. AI Autonomous Agent Chat & Voice Interface Screen
class AiChatScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AiChatScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<String> _suggestedPrompts = const [
    'Scan all installed apps',
    'Check critical harming networks',
    'Quarantine all critical threats',
    'Is SuperFlashlight safe?',
    'Check device health & root status',
    'Enable auto-quarantine rule',
  ];

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleSendMessage(String text, {bool isVoice = false}) async {
    final queryText = text.trim();
    if (queryText.isEmpty) return;

    _inputController.clear();
    _scrollToBottom();

    await AiSecurityAgentService().runAgentTurn(
      queryText,
      isVoice: isVoice,
      speakReply: isVoice && VoiceAssistantService().voiceReplyEnabled,
    );

    if (!mounted) return;
    _scrollToBottom();
  }

  Future<void> _handleInlineMic() async {
    final voice = VoiceAssistantService();
    if (voice.isListening) {
      await voice.stopListening();
      return;
    }

    final transcript = await voice.listenOnce();
    if (!mounted) return;
    if (transcript != null && transcript.isNotEmpty) {
      await _handleSendMessage(transcript, isVoice: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            voice.lastError ?? 'No speech detected. Opening Voice Command Hub.',
          ),
          action: SnackBarAction(
            label: 'Voice Hub',
            onPressed: () => context.go(RoutePaths.aiVoiceCommand),
          ),
        ),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final agent = AiSecurityAgentService();
    final voice = VoiceAssistantService();

    return AnimatedBuilder(
      animation: Listenable.merge([agent, voice]),
      builder: (context, _) {
        final messages = agent.messages;
        final isTyping = agent.isProcessing;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'AI Security Agent',
            subtitle:
                '${voice.selectedPersonality} • ${EnvConfig.hasApiKey ? "Live LLM Agent" : "Trained Local Agent"}',
            showBackButton: false,
            actions: [
              IconButton(
                onPressed: () => voice.setVoiceReplyEnabled(!voice.voiceReplyEnabled),
                icon: Icon(
                  voice.voiceReplyEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  color: voice.voiceReplyEnabled ? AppColors.secondary : Colors.grey,
                ),
                tooltip: voice.voiceReplyEnabled ? 'Voice Reply On' : 'Voice Reply Muted',
              ),
              IconButton(
                onPressed: () => context.go(RoutePaths.aiVoiceCommand),
                icon: const Icon(Icons.mic_rounded, color: AppColors.secondary),
                tooltip: 'Voice Command Hub',
              ),
              IconButton(
                onPressed: () => agent.startNewSession(),
                icon: const Icon(Icons.add_comment_rounded),
                tooltip: 'New Agent Session',
              ),
              IconButton(
                onPressed: () => context.go(RoutePaths.aiPrivacyAdvisor),
                icon: const Icon(Icons.history_rounded),
                tooltip: 'Sessions & Advisor',
              ),
            ],
          ),
          body: Column(
            children: [
              // Suggested Autonomous Commands Carousel
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                color: isDark ? AppColors.darkSurface.withAlpha(120) : AppColors.lightSurfaceVariant,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: _suggestedPrompts.map((prompt) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ActionChip(
                          avatar: const Icon(Icons.bolt_rounded, size: 14, color: AppColors.primary),
                          label: Text(prompt, style: const TextStyle(fontSize: 12)),
                          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
                          side: BorderSide(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                          onPressed: () => _handleSendMessage(prompt),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // Messages List Stream
              Expanded(
                child: ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length + (isTyping ? 1 : 0),
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == messages.length && isTyping) {
                      return _buildTypingIndicator(context);
                    }
                    final msg = messages[index];
                    return _buildMessageBubble(context, msg);
                  },
                ),
              ),

              // Bottom Input Bar
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  border: Border(
                    top: BorderSide(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _handleInlineMic,
                      icon: Icon(
                        voice.isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                        color: voice.isListening ? AppColors.riskCritical : AppColors.secondary,
                      ),
                      tooltip: voice.isListening ? 'Listening...' : 'Speak Command',
                    ),
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        onSubmitted: (val) => _handleSendMessage(val),
                        decoration: InputDecoration(
                          hintText: voice.isListening
                              ? 'Listening via microphone...'
                              : 'Command agent (e.g. scan apps, block networks)...',
                          border: InputBorder.none,
                          hintStyle: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.primaryGradient,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                        onPressed: () => _handleSendMessage(_inputController.text),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessageBubble(BuildContext context, ChatMessageModel msg) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUser = msg.sender == ChatSender.user;

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (msg.isVoiceOrigin) ...[
                const Icon(Icons.mic_rounded, size: 14, color: Colors.white70),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  msg.text,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.88),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          ),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.auto_awesome_rounded, size: 14, color: Colors.white),
                ),
                const SizedBox(width: 8),
                const Text(
                  'SecureShield Agent',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary),
                ),
                const Spacer(),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.volume_up_rounded, size: 16, color: AppColors.secondary),
                  tooltip: 'Read Aloud',
                  onPressed: () => VoiceAssistantService().speak(msg.text),
                ),
                const SizedBox(width: 8),
                if (msg.riskLevel != null) RiskBadge(level: msg.riskLevel!, size: RiskBadgeSize.small),
              ],
            ),
            if (msg.toolSteps.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: msg.toolSteps.map((step) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (step.succeeded ? AppColors.riskSafe : AppColors.riskMedium).withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: (step.succeeded ? AppColors.riskSafe : AppColors.riskMedium).withAlpha(90),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          step.succeeded ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                          size: 12,
                          color: step.succeeded ? AppColors.riskSafe : AppColors.riskMedium,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Tool: ${step.toolName}',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              msg.text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (msg.actionLabel != null && msg.actionRoute != null) ...[
              const SizedBox(height: 12),
              CustomButton(
                text: msg.actionLabel!,
                variant: CustomButtonVariant.primary,
                isFullWidth: false,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                onPressed: () => context.go(msg.actionRoute!, extra: msg.actionApp),
              ),
            ],
            if (msg.suggestedFollowUps != null && msg.suggestedFollowUps!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: msg.suggestedFollowUps!.map((f) {
                  return InkWell(
                    onTap: () => _handleSendMessage(f),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withAlpha(25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '💡 $f',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.secondary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha(20),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                  strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary)),
            ),
            SizedBox(width: 10),
            Text(
              'Agent planning & executing security tools...',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}

/// 2. Hands-Free AI Voice Command Agent Hub Screen
class AiVoiceCommandScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AiVoiceCommandScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<AiVoiceCommandScreen> createState() => _AiVoiceCommandScreenState();
}

class _AiVoiceCommandScreenState extends State<AiVoiceCommandScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;
  final TextEditingController _voiceInputCtrl = TextEditingController(
    text: 'Scan all installed apps and check critical harming networks',
  );
  ChatMessageModel? _lastAgentResponse;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _voiceInputCtrl.dispose();
    super.dispose();
  }

  Future<void> _listenAndExecute() async {
    final voice = VoiceAssistantService();
    if (voice.isListening) {
      await voice.stopListening();
      return;
    }

    final transcript = await voice.listenOnce();
    if (!mounted) return;
    if (transcript != null && transcript.isNotEmpty) {
      _voiceInputCtrl.text = transcript;
      await _executeVoiceCommand(transcript);
    } else if (voice.lastError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${voice.lastError} You can also tap a voice preset or type below.'),
        ),
      );
    }
  }

  Future<void> _executeVoiceCommand(String cmd) async {
    final clean = cmd.trim();
    if (clean.isEmpty) return;

    final reply = await AiSecurityAgentService().runAgentTurn(
      clean,
      isVoice: true,
      speakReply: VoiceAssistantService().voiceReplyEnabled,
    );
    if (!mounted) return;
    setState(() => _lastAgentResponse = reply);
  }

  @override
  Widget build(BuildContext context) {
    final voice = VoiceAssistantService();
    final agent = AiSecurityAgentService();

    return AnimatedBuilder(
      animation: Listenable.merge([voice, agent]),
      builder: (context, _) {
        final isListening = voice.isListening;
        final isBusy = agent.isProcessing;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'AI Voice Agent Hub',
            subtitle: 'Hands-Free Speech-to-Action & TTS',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.aiChat),
            actions: [
              IconButton(
                icon: Icon(
                  voice.voiceReplyEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  color: voice.voiceReplyEnabled ? AppColors.secondary : Colors.grey,
                ),
                tooltip: 'Toggle Spoken Agent Reply',
                onPressed: () => voice.setVoiceReplyEnabled(!voice.voiceReplyEnabled),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const SizedBox(height: 12),

                // Interactive Microphone Orb
                GestureDetector(
                  onTap: isBusy ? null : _listenAndExecute,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.94, end: 1.08).animate(_waveController),
                    child: Container(
                      width: 144,
                      height: 144,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isListening ? AppColors.criticalGradient : AppColors.primaryGradient,
                        boxShadow: [
                          BoxShadow(
                            color: (isListening ? AppColors.riskCritical : AppColors.secondary)
                                .withAlpha(110),
                            blurRadius: 32,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                      child: Icon(
                        isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                        size: 72,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  isListening
                      ? 'Listening to your voice...'
                      : isBusy
                          ? 'Executing Autonomous Tools...'
                          : 'Tap Mic to Speak or Run Command',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Editable Live Transcript Box
                CustomCard(
                  child: TextField(
                    controller: _voiceInputCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Voice Transcript / Command',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.record_voice_over_rounded, color: AppColors.primary),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildVoiceChip('Scan all installed apps'),
                    _buildVoiceChip('Check critical harming networks'),
                    _buildVoiceChip('Quarantine all critical threats'),
                    _buildVoiceChip('Block critical harming networks'),
                    _buildVoiceChip('Turn on auto quarantine'),
                  ],
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: isListening ? 'Stop Listening' : 'Listen via Mic',
                        variant: CustomButtonVariant.outline,
                        icon: Icon(isListening ? Icons.stop_rounded : Icons.mic_rounded, size: 18),
                        onPressed: isBusy ? null : _listenAndExecute,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomButton(
                        text: isBusy ? 'Running...' : 'Execute Command',
                        variant: CustomButtonVariant.primary,
                        icon: const Icon(Icons.bolt_rounded, size: 18),
                        onPressed: isBusy ? null : () => _executeVoiceCommand(_voiceInputCtrl.text),
                      ),
                    ),
                  ],
                ),

                if (_lastAgentResponse != null) ...[
                  const SizedBox(height: 20),
                  CustomCard(
                    borderGradient: AppColors.primaryGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 18),
                            const SizedBox(width: 8),
                            const Text('Agent Execution Result',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.volume_up_rounded,
                                  size: 18, color: AppColors.secondary),
                              onPressed: () => voice.speak(_lastAgentResponse!.text),
                            ),
                          ],
                        ),
                        if (_lastAgentResponse!.toolSteps.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: _lastAgentResponse!.toolSteps
                                .map((s) => Chip(
                                      label: Text(s.toolName, style: const TextStyle(fontSize: 10)),
                                      visualDensity: VisualDensity.compact,
                                    ))
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(_lastAgentResponse!.text, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 12),
                        CustomButton(
                          text: 'Open in Agent Chat →',
                          variant: CustomButtonVariant.outline,
                          onPressed: () => context.go(RoutePaths.aiChat),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVoiceChip(String label) {
    return ActionChip(
      label: Text('🎙️ "$label"', style: const TextStyle(fontSize: 11)),
      onPressed: () {
        _voiceInputCtrl.text = label;
        _executeVoiceCommand(label);
      },
    );
  }
}

/// 3. Conversation History & Privacy Advisor Screen
class AiPrivacyAdvisorScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AiPrivacyAdvisorScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  Widget build(BuildContext context) {
    final agent = AiSecurityAgentService();
    final apps = AppScannerService().cachedApps ?? MockData.installedApps;
    final avgRisk = apps.isEmpty
        ? 0
        : (apps.fold<int>(0, (s, a) => s + ((a.riskScore + a.networkRiskScore) ~/ 2)) / apps.length)
            .round();
    final privacyScore = (100 - avgRisk).clamp(0, 100);
    final criticalApps = apps.where((a) => a.riskLevel == RiskLevel.critical).length;

    return AnimatedBuilder(
      animation: agent,
      builder: (context, _) {
        final sessions = agent.sessions;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Conversation History & Advisor',
            subtitle: 'Agent Sessions & Live Privacy Posture',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.aiChat),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomCard(
                  borderGradient: AppColors.primaryGradient,
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                        ),
                        child: Center(
                          child: Text(
                            '$privacyScore',
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Personal AI Privacy Rating',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$criticalApps critical app(s) affecting your score across ${apps.length} packages.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Agent Sessions (${sessions.length})',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    TextButton(
                      onPressed: () {
                        agent.startNewSession();
                        context.go(RoutePaths.aiChat);
                      },
                      child: const Text('+ New Chat'),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sessions.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    return CustomCard(
                      child: InkWell(
                        onTap: () => context.go(RoutePaths.aiChat),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AppColors.primary,
                              child: Icon(Icons.chat_bubble_outline_rounded,
                                  color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    session.title,
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${session.messageCount} messages • ${session.lastMessagePreview}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// AI Threat Explainer & Voice Narration Screen
class AiThreatExplainerScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AiThreatExplainerScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<AiThreatExplainerScreen> createState() => _AiThreatExplainerScreenState();
}

class _AiThreatExplainerScreenState extends State<AiThreatExplainerScreen> {
  bool _isPlaying = false;

  void _toggleNarration(String narrationText) async {
    final voice = VoiceAssistantService();
    if (_isPlaying) {
      await voice.stopSpeaking();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isPlaying = true);
      await voice.speak(narrationText);
    }
  }

  @override
  Widget build(BuildContext context) {
    final apps = AppScannerService().cachedApps ?? MockData.installedApps;
    final topThreat = apps.first;
    final video = MockData.sampleThreatVideo;
    final narration =
        '${topThreat.name} has a risk score of ${topThreat.riskScore} out of 100 and a network harm score of ${topThreat.networkRiskScore} out of 100. ${topThreat.threatDescription}';

    return Scaffold(
      appBar: CustomAppBar(
        title: 'AI Threat Explainer',
        subtitle: topThreat.name,
        showBackButton: true,
        onBackPressed: () => context.go(RoutePaths.aiChat),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomCard(
              padding: EdgeInsets.zero,
              borderGradient: AppColors.primaryGradient,
              child: Column(
                children: [
                  Container(
                    height: 190,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withAlpha(180),
                            ),
                            child: IconButton(
                              icon: Icon(
                                _isPlaying
                                    ? Icons.pause_circle_filled_rounded
                                    : Icons.play_circle_fill_rounded,
                                size: 44,
                                color: Colors.white,
                              ),
                              onPressed: () => _toggleNarration(narration),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.graphic_eq_rounded,
                                  color: AppColors.secondary, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                _isPlaying ? 'Speaking Threat Briefing...' : 'Tap to Hear AI Briefing',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(narration, style: Theme.of(context).textTheme.bodySmall),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Key Transcript Breakdown',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  ...video.transcript.map(
                    (seg) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '[${seg.timestamp}] ${seg.text}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: seg.isHighlight ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'View Step-by-Step Fixes →',
              variant: CustomButtonVariant.primary,
              icon: const Icon(Icons.build_circle_rounded),
              onPressed: () => context.go(RoutePaths.aiFixRecommendations),
            ),
          ],
        ),
      ),
    );
  }
}

/// How to Fix Screen (Autonomous Agent Step-by-Step Remediation)
class AiFixRecommendationsScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AiFixRecommendationsScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<AiFixRecommendationsScreen> createState() => _AiFixRecommendationsScreenState();
}

class _AiFixRecommendationsScreenState extends State<AiFixRecommendationsScreen> {
  final List<bool> _stepCompleted = [false, false, false, false];
  bool _running = false;

  Future<void> _executeOneTapFixAll() async {
    setState(() => _running = true);
    final apps = AppScannerService().cachedApps ?? MockData.installedApps;
    final threats =
        apps.where((a) => a.riskLevel == RiskLevel.critical || a.riskLevel == RiskLevel.high).toList();
    for (final app in threats) {
      QuarantineService().quarantineApp(app);
    }
    final netService = NetworkSecurityService();
    final audit = netService.lastAudit ?? await netService.auditNetworks(scannedApps: apps);
    for (final net in audit.detectedNetworks.where((n) => n.riskLevel == RiskLevel.critical && !n.isBlocked)) {
      netService.toggleBlockNetwork(net.id);
    }
    SecurityStateService().recalculateScoreAfterMitigation(apps);
    SecurityStateService().updateSettings(() {
      SecurityStateService().autoQuarantineCritical = true;
      SecurityStateService().smsOtpShieldEnabled = true;
    });

    if (!mounted) return;
    setState(() {
      _running = false;
      for (int i = 0; i < _stepCompleted.length; i++) {
        _stepCompleted[i] = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Agent isolated ${threats.length} threat(s), blocked critical networks, and enabled shields!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = const [
      'Quarantine all critical & high-risk installed apps',
      'Block critical-score harming networks & cleartext endpoints',
      'Enable Auto-Quarantine & Banking SMS OTP Shield',
      'Recalculate device protection score & log audit',
    ];

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Autonomous AI Remediation',
        subtitle: 'Step-by-Step & One-Tap Agent Fix',
        showBackButton: true,
        onBackPressed: () => context.go(RoutePaths.aiChat),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomCard(
              borderGradient: AppColors.primaryGradient,
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.build_circle_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI-Assisted 4-Step Remediation',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Execute all remediation steps automatically with the SecureShield Agent.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CustomCard(
              child: Column(
                children: List.generate(steps.length, (i) {
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _stepCompleted[i],
                    activeColor: AppColors.riskSafe,
                    onChanged: (v) => setState(() => _stepCompleted[i] = v ?? false),
                    title: Text(steps[i], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: _running ? 'Executing Agent Fixes...' : 'Execute One-Tap Automated AI Fix-All',
              variant: CustomButtonVariant.primary,
              icon: const Icon(Icons.auto_fix_high_rounded),
              onPressed: _running ? null : _executeOneTapFixAll,
            ),
          ],
        ),
      ),
    );
  }
}

/// AI Avatar Customization & Voice Settings Screen (#26)
class AiAvatarCustomizationScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AiAvatarCustomizationScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  Widget build(BuildContext context) {
    final voice = VoiceAssistantService();

    final personalities = const [
      {
        'name': 'Cyber Guardian',
        'role': 'Proactive Defense Specialist',
        'icon': Icons.shield_rounded,
        'color': AppColors.primary,
      },
      {
        'name': 'Security Analyst',
        'role': 'Technical CVE & Network Auditor',
        'icon': Icons.analytics_rounded,
        'color': AppColors.secondary,
      },
      {
        'name': 'Friendly Assistant',
        'role': 'Plain Language Cyber Guide',
        'icon': Icons.face_rounded,
        'color': AppColors.riskSafe,
      },
      {
        'name': 'Stealth AI',
        'role': 'Zero-Logs Privacy Specialist',
        'icon': Icons.security_rounded,
        'color': AppColors.riskCritical,
      },
    ];

    return AnimatedBuilder(
      animation: voice,
      builder: (context, _) {
        return Scaffold(
          appBar: CustomAppBar(
            title: 'AI Avatar & Voice Customization',
            subtitle: 'Agent Persona • Native TTS Speed • Speech Settings',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.aiChat),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomCard(
                  borderGradient: AppColors.primaryGradient,
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primary.withAlpha(40),
                        child: const Icon(Icons.auto_awesome_rounded, size: 46, color: AppColors.primary),
                      ),
                      const SizedBox(height: 12),
                      Text(voice.selectedPersonality,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Speech Rate: ${voice.speechRate.toStringAsFixed(1)}x',
                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      Slider(
                        value: voice.speechRate,
                        min: 0.6,
                        max: 1.5,
                        divisions: 9,
                        onChanged: voice.setSpeechRate,
                      ),
                      CustomButton(
                        text: 'Test Agent Voice 🔊',
                        variant: CustomButtonVariant.outline,
                        onPressed: () {
                          voice.speak(
                              'Hello, I am ${voice.selectedPersonality}. Your SecureShield autonomous agent is monitoring all apps and networks.');
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Select AI Personality:',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Column(
                  children: personalities.map((p) {
                    final name = p['name'] as String;
                    final isSelected = name == voice.selectedPersonality;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: CustomCard(
                        borderGradient: isSelected ? AppColors.primaryGradient : null,
                        padding: const EdgeInsets.all(12),
                        child: ListTile(
                          leading: Icon(p['icon'] as IconData, color: p['color'] as Color),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text(p['role'] as String, style: const TextStyle(fontSize: 11)),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                              : null,
                          onTap: () => voice.setPersonality(name),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
