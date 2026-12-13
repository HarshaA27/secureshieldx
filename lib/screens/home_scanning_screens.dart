import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/data/mock_data.dart';
import '../core/models/app_models.dart';
import '../core/services/app_scanner_service.dart';
import '../core/services/firestore_service.dart';
import '../core/services/network_security_service.dart';
import '../core/services/quarantine_service.dart';
import '../core/services/security_state_service.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/custom_app_bar.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_card.dart';
import '../core/widgets/risk_badge.dart';
import '../router/route_paths.dart';

/// 6. Home Dashboard Screen
class HomeScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const HomeScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final securityState = SecurityStateService();
    final networkService = NetworkSecurityService();

    return AnimatedBuilder(
      animation: Listenable.merge([securityState, networkService, QuarantineService(), AppScannerService()]),
      builder: (context, _) {
        return StreamBuilder<List<ScanResultModel>>(
          stream: FirestoreService().getScanHistoryStream(),
          builder: (context, snapshot) {
            final firestoreLatest =
                (snapshot.hasData && snapshot.data!.isNotEmpty) ? snapshot.data!.first : null;
            final scanResult = securityState.latestScan ?? firestoreLatest ?? MockData.lastScanResult;
            final threats = scanResult.detectedThreats;
            final topThreat = threats.isNotEmpty ? threats.first : null;
            final netAudit = networkService.lastAudit;
            final criticalNetCount = netAudit?.criticalNetworksCount ??
                MockData.sampleHarmfulNetworks
                    .where((n) => n.riskLevel == RiskLevel.critical)
                    .length;
            final netScore = netAudit?.overallNetworkRiskScore ?? 93;
            final logs = securityState.logs;

            return Scaffold(
              appBar: CustomAppBar(
                title: 'SecureShield X',
                subtitle: '2026 AI Mobile Security Engine',
                showBackButton: false,
                actions: [
                  IconButton(
                    onPressed: () => context.go(RoutePaths.profile),
                    icon: const Icon(Icons.account_circle_rounded, color: AppColors.secondary),
                    tooltip: 'User Profile & Identity',
                  ),
                  IconButton(
                    onPressed: () => context.go(RoutePaths.notifications),
                    icon: Badge(
                      isLabelVisible: securityState.unreadAlertsCount > 0,
                      label: Text('${securityState.unreadAlertsCount}'),
                      child: const Icon(Icons.notifications_outlined),
                    ),
                    tooltip: 'Alerts Feed',
                  ),
                  if (onToggleTheme != null)
                    IconButton(
                      onPressed: onToggleTheme,
                      icon: Icon(
                        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                        color: isDark ? AppColors.secondary : AppColors.primary,
                      ),
                      tooltip: 'Toggle Light/Dark Theme',
                    ),
                  const SizedBox(width: 8),
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Security Score Hero Card
                    CustomCard(
                      borderGradient: AppColors.primaryGradient,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppColors.primaryGradient,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withAlpha(80),
                                      blurRadius: 16,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${scanResult.securityScore}',
                                        style: const TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                          height: 1,
                                        ),
                                      ),
                                      const Text(
                                        '/100',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.white70,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        RiskBadge(
                                          level: (scanResult.criticalCount > 0)
                                              ? RiskLevel.critical
                                              : (scanResult.highCount > 0)
                                                  ? RiskLevel.high
                                                  : RiskLevel.safe,
                                          size: RiskBadgeSize.small,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '${scanResult.criticalCount + scanResult.highCount} Threats Pending',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  color: (scanResult.criticalCount + scanResult.highCount > 0)
                                                      ? AppColors.riskHigh
                                                      : AppColors.riskSafe,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Device Protection Rating',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Audited ${scanResult.totalAppsScanned} apps. ${scanResult.criticalCount} critical & ${scanResult.highCount} high risk apps.',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  text: 'Quick Scan (15s)',
                                  variant: CustomButtonVariant.primary,
                                  icon: const Icon(Icons.flash_on_rounded, size: 18),
                                  onPressed: () => context.go(RoutePaths.scanProgress),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: CustomButton(
                                  text: 'Scan Results',
                                  variant: CustomButtonVariant.outline,
                                  icon: const Icon(Icons.fact_check_rounded, size: 18),
                                  onPressed: () => context.go(RoutePaths.scanResults),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Critical Network Harm Alert Card
                    CustomCard(
                      borderGradient: criticalNetCount > 0 ? AppColors.criticalGradient : null,
                      child: InkWell(
                        onTap: () => context.go(RoutePaths.networkSecurity),
                        borderRadius: BorderRadius.circular(12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: criticalNetCount > 0
                                  ? AppColors.riskCriticalBgLight
                                  : AppColors.riskSafeBgLight,
                              child: Icon(
                                criticalNetCount > 0
                                    ? Icons.wifi_tethering_error_rounded
                                    : Icons.wifi_lock_rounded,
                                color: criticalNetCount > 0 ? AppColors.riskCritical : AppColors.riskSafe,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    criticalNetCount > 0
                                        ? '$criticalNetCount Critical-Risk Networks Detected'
                                        : 'Network Transport Shielded',
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: criticalNetCount > 0
                                              ? AppColors.riskCritical
                                              : AppColors.riskSafe,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Network Harm Score: $netScore/100 • ${netAudit?.transportType ?? "Live Audit Ready"}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // High Risk Threat Warning Banner
                    if (topThreat != null)
                      CustomCard(
                        borderGradient: AppColors.criticalGradient,
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AppColors.riskCriticalBgLight,
                              child: Icon(Icons.warning_amber_rounded, color: AppColors.riskCritical),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    topThreat.name,
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.riskCritical,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    topThreat.threatDescription,
                                    style: Theme.of(context).textTheme.bodySmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => context.go(RoutePaths.appDetails, extra: topThreat),
                              child: const Text('Resolve', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Feature Quick Hub Grid
                    Text(
                      'Security Management Hub',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.35,
                      children: [
                        _buildHubCard(
                          context,
                          title: 'App Analysis',
                          subtitle: '${scanResult.totalAppsScanned} Apps Monitored',
                          icon: Icons.apps_rounded,
                          color: AppColors.primary,
                          onTap: () => context.go(RoutePaths.apps),
                        ),
                        _buildHubCard(
                          context,
                          title: 'Permission Guard',
                          subtitle: 'Camera & Mic Audit',
                          icon: Icons.admin_panel_settings_rounded,
                          color: AppColors.secondary,
                          onTap: () => context.go(RoutePaths.permissionManager),
                        ),
                        _buildHubCard(
                          context,
                          title: 'AI Cyber Assistant',
                          subtitle: 'Ask Security Queries',
                          icon: Icons.auto_awesome_rounded,
                          color: Colors.pinkAccent,
                          onTap: () => context.go(RoutePaths.aiChat),
                        ),
                        _buildHubCard(
                          context,
                          title: 'Cyber Fraud Portal',
                          subtitle: 'Report Scams & Phishing',
                          icon: Icons.report_problem_rounded,
                          color: AppColors.riskCritical,
                          onTap: () => context.go(RoutePaths.fraudReporting),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Real-Time Activity Log
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Real-Time Security Log',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        TextButton(
                          onPressed: () => context.go(RoutePaths.threatHistory),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    CustomCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        children: [
                          for (int i = 0; i < logs.take(4).length; i++) ...[
                            if (i > 0) const Divider(height: 20),
                            _buildActivityItem(
                              context,
                              title: logs[i].title,
                              subtitle: logs[i].subtitle,
                              time: logs[i].relativeTime,
                              icon: logs[i].icon,
                              color: logs[i].color,
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHubCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return CustomCard(
      padding: const EdgeInsets.all(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withAlpha(35),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withAlpha(30),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          time,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }
}

/// 7. Animated Scanning in Progress Screen
class ScanProgressScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const ScanProgressScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<ScanProgressScreen> createState() => _ScanProgressScreenState();
}

class _ScanProgressScreenState extends State<ScanProgressScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _radarController;
  int _scannedApps = 0;
  int _totalApps = 0;
  double _progress = 0.05;
  int _flaggedAppsCount = 0;
  int _criticalNetworksFound = 0;
  String _currentStepText = 'Initializing package inventory & network socket analyzer...';
  InstalledAppModel _currentApp = MockData.installedApps[0];
  Timer? _scanTimer;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _startScanningAnimation();
  }

  void _startScanningAnimation() async {
    final realApps = await AppScannerService().scanInstalledApps(forceRefresh: true);
    final netAudit = await NetworkSecurityService().auditNetworks(scannedApps: realApps);

    if (!mounted) return;
    final total = realApps.isEmpty ? 1 : realApps.length;
    // Target ~40 animation ticks (~3.6 seconds) regardless of whether phone has 10 or 300 apps
    final int stepSize = (total / 35).ceil().clamp(1, 20);

    setState(() {
      _totalApps = total;
      _scannedApps = 0;
      _criticalNetworksFound = netAudit.criticalNetworksCount;
    });

    _scanTimer = Timer.periodic(const Duration(milliseconds: 90), (timer) async {
      if (!mounted) return;
      if (_scannedApps < total) {
        final nextCount = (_scannedApps + stepSize).clamp(0, total);
        final app = realApps[(nextCount - 1) % realApps.length];
        final flaggedSoFar = realApps
            .take(nextCount)
            .where((a) =>
                a.riskLevel == RiskLevel.critical ||
                a.riskLevel == RiskLevel.high ||
                a.networkRiskScore >= 75)
            .length;

        setState(() {
          _scannedApps = nextCount;
          _progress = _scannedApps / total;
          _currentApp = app;
          _flaggedAppsCount = flaggedSoFar;

          if (_progress < 0.25) {
            _currentStepText = 'Scanning all $total installed user & system packages...';
          } else if (_progress < 0.55) {
            _currentStepText = 'Auditing SMS, Camera, Mic & Accessibility permissions...';
          } else if (_progress < 0.85) {
            _currentStepText = 'Scoring cleartext HTTP & critical-risk harming networks...';
          } else {
            _currentStepText = 'Finalizing AI heuristic & network threat report...';
          }
        });
      } else {
        _scanTimer?.cancel();

        final criticals = realApps.where((a) => a.riskLevel == RiskLevel.critical).toList();
        final highs = realApps.where((a) => a.riskLevel == RiskLevel.high).toList();
        final mediums = realApps.where((a) => a.riskLevel == RiskLevel.medium).toList();
        final safes = realApps.where((a) => a.riskLevel == RiskLevel.safe).toList();
        final threats = [...criticals, ...highs];

        if (SecurityStateService().autoQuarantineCritical) {
          for (final crit in criticals) {
            QuarantineService().quarantineApp(crit);
          }
        }

        final networkPenalty = netAudit.criticalNetworksCount * 6;
        int computedScore =
            100 - (criticals.length * 18 + highs.length * 8 + mediums.length * 2 + networkPenalty);
        if (computedScore < 15) computedScore = 15;
        if (computedScore > 100) computedScore = 100;

        final scanResult = ScanResultModel(
          scanTime: DateTime.now(),
          totalAppsScanned: total,
          safeCount: safes.length,
          mediumCount: mediums.length,
          highCount: highs.length,
          criticalCount: criticals.length,
          detectedThreats: threats,
          securityScore: computedScore,
        );

        SecurityStateService().updateLatestScan(
          scanResult,
          allApps: realApps,
          networkAudit: netAudit,
        );

        await FirestoreService().saveScanResult(scanResult);
        await FirestoreService().logSecurityAction(
          title: 'Full System & Network Scan Completed',
          subtitle:
              'Scanned $total installed apps, ${netAudit.criticalNetworksCount} critical harming networks flagged.',
          category: 'HeuristicScan',
          riskLevel: threats.isNotEmpty || netAudit.criticalNetworksCount > 0 ? 'critical' : 'safe',
        );

        Timer(const Duration(milliseconds: 350), () {
          if (mounted) {
            context.go(RoutePaths.scanResults);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _radarController.dispose();
    _scanTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Deep System & Network Scan',
        subtitle: 'Live Heuristic Engine Active',
        showBackButton: true,
        onBackPressed: () => context.go(RoutePaths.home),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Spacer(),

            RotationTransition(
              turns: _radarController,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(90),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.radar_rounded,
                  size: 86,
                  color: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 32),

            Text(
              'Scanning System (${(_progress * 100).toInt()}%)',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _currentStepText,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
            ),

            const SizedBox(height: 20),

            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _progress,
                minHeight: 10,
                backgroundColor: isDark ? Colors.white10 : Colors.black12,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
              ),
            ),

            const SizedBox(height: 20),

            // Currently Scanning App Card
            CustomCard(
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _currentApp.riskLevel == RiskLevel.critical
                        ? AppColors.riskCriticalBgLight
                        : AppColors.primary.withAlpha(30),
                    child: Icon(_currentApp.icon, color: AppColors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Inspecting: ${_currentApp.name}',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_currentApp.packageName} • Net Risk ${_currentApp.networkRiskScore}/100',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontFamily: 'monospace',
                                fontSize: 10,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _totalApps > 0 ? '$_scannedApps/$_totalApps' : '...',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: CustomCard(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.bug_report_rounded, size: 16, color: AppColors.riskHigh),
                        const SizedBox(width: 6),
                        Text(
                          '$_flaggedAppsCount Flagged Apps',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomCard(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_tethering_error_rounded,
                            size: 16, color: AppColors.riskCritical),
                        const SizedBox(width: 6),
                        Text(
                          '$_criticalNetworksFound Harming Nets',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const Spacer(),

            CustomButton(
              text: 'Cancel Scan',
              variant: CustomButtonVariant.outline,
              onPressed: () => context.go(RoutePaths.home),
            ),
          ],
        ),
      ),
    );
  }
}

class QuickScanScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const QuickScanScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  Widget build(BuildContext context) {
    return ScanProgressScreen(
      onToggleTheme: onToggleTheme,
      currentThemeMode: currentThemeMode,
    );
  }
}

class FullScanScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const FullScanScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  Widget build(BuildContext context) {
    return ScanProgressScreen(
      onToggleTheme: onToggleTheme,
      currentThemeMode: currentThemeMode,
    );
  }
}

/// 8. Scan Results Summary Screen
class ScanResultsScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const ScanResultsScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<ScanResultsScreen> createState() => _ScanResultsScreenState();
}

class _ScanResultsScreenState extends State<ScanResultsScreen> {
  String _inventoryFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final scanner = AppScannerService();
    final netService = NetworkSecurityService();
    final quarantine = QuarantineService();

    return AnimatedBuilder(
      animation: Listenable.merge([scanner, netService, quarantine]),
      builder: (context, _) {
        final scannedApps = scanner.cachedApps ?? MockData.installedApps;
        final totalCount = scannedApps.length;
        final mediumCount = scannedApps.where((a) => a.riskLevel == RiskLevel.medium).length;
        final safeCount = scannedApps.where((a) => a.riskLevel == RiskLevel.safe).length;
        final threats = scannedApps
            .where((a) => a.riskLevel == RiskLevel.critical || a.riskLevel == RiskLevel.high)
            .toList();
        final threatsCount = threats.length;

        final harmfulNetworks = (netService.lastAudit?.detectedNetworks ?? MockData.sampleHarmfulNetworks)
            .where((n) => n.riskLevel == RiskLevel.critical || n.riskLevel == RiskLevel.high)
            .toList();

        final filteredInventory = scannedApps.where((app) {
          if (_inventoryFilter == 'Threats') {
            return app.riskLevel == RiskLevel.critical || app.riskLevel == RiskLevel.high;
          }
          if (_inventoryFilter == 'Network Harm') {
            return app.hasHarmfulNetworkBehavior;
          }
          if (_inventoryFilter == 'Safe') {
            return app.riskLevel == RiskLevel.safe;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Scan Summary',
            subtitle: '$totalCount Apps Audited • $threatsCount Threats • ${harmfulNetworks.length} Harming Nets',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.home),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Result Header Banner
                CustomCard(
                  borderGradient:
                      threatsCount > 0 ? AppColors.criticalGradient : AppColors.safeGradient,
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: threatsCount > 0
                              ? AppColors.criticalGradient
                              : AppColors.safeGradient,
                        ),
                        child: Icon(
                          threatsCount > 0 ? Icons.gavel_rounded : Icons.verified_user_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              threatsCount > 0
                                  ? 'Action Required: $threatsCount High-Risk Threats'
                                  : 'Device Verified: 0 Critical Threats',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: threatsCount > 0
                                        ? AppColors.riskCritical
                                        : AppColors.riskSafe,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              threatsCount > 0
                                  ? 'Quarantine or uninstall flagged apps and block critical harming networks.'
                                  : 'All scanned packages passed heuristic inspection.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Statistics Breakdown Grid
                Row(
                  children: [
                    _buildStatBox(context, 'Total Scanned', '$totalCount', AppColors.primary),
                    const SizedBox(width: 10),
                    _buildStatBox(context, 'Safe Apps', '$safeCount', AppColors.riskSafe),
                    const SizedBox(width: 10),
                    _buildStatBox(context, 'Medium Risk', '$mediumCount', AppColors.riskMedium),
                    const SizedBox(width: 10),
                    _buildStatBox(context, 'Critical', '$threatsCount', AppColors.riskCritical),
                  ],
                ),

                const SizedBox(height: 24),

                // Critical-Score Harming Networks Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Critical-Score Harming Networks (${harmfulNetworks.length})',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    TextButton(
                      onPressed: () => context.go(RoutePaths.networkSecurity),
                      child: const Text('Network Shield'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...harmfulNetworks.take(3).map(
                      (net) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CustomCard(
                          padding: const EdgeInsets.all(14),
                          borderGradient: net.isBlocked ? null : AppColors.criticalGradient,
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: net.isBlocked
                                    ? AppColors.riskSafeBgLight
                                    : AppColors.riskCriticalBgLight,
                                child: Icon(
                                  net.isBlocked
                                      ? Icons.shield_rounded
                                      : Icons.wifi_tethering_error_rounded,
                                  color: net.isBlocked ? AppColors.riskSafe : AppColors.riskCritical,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      net.networkName,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    Text(
                                      '${net.networkType} • Score ${net.riskScore}/100',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.riskCritical,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      net.threatSummary,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () {
                                  netService.toggleBlockNetwork(net.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        net.isBlocked
                                            ? 'Unblocked ${net.networkName}'
                                            : 'Blocked & flagged ${net.networkName}',
                                      ),
                                    ),
                                  );
                                },
                                child: Text(net.isBlocked ? 'Blocked' : 'Block'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                const SizedBox(height: 20),

                // Detected Threats List Header
                Text(
                  'Detected Threats & Remediations',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),

                const SizedBox(height: 12),

                if (threats.isEmpty)
                  const CustomCard(
                    child: Row(
                      children: [
                        Icon(Icons.verified_user_rounded, color: AppColors.riskSafe),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'No critical or high-risk applications remaining on your device.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: threats.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final app = threats[index];
                      final isQuarantined = quarantine.isQuarantined(app.packageName);
                      return CustomCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(app.icon, color: AppColors.primary, size: 28),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        app.name,
                                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      Text(
                                        '${app.packageName} • Net Score ${app.networkRiskScore}/100',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              fontFamily: 'monospace',
                                              fontSize: 10,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                RiskBadge(
                                  level: app.riskLevel,
                                  customLabel: isQuarantined ? 'Quarantined' : null,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              app.threatDescription,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomButton(
                                    text: 'Inspect Details',
                                    variant: CustomButtonVariant.outline,
                                    onPressed: () => context.go(RoutePaths.appDetails, extra: app),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: CustomButton(
                                    text: 'Uninstall Threat',
                                    variant: CustomButtonVariant.critical,
                                    onPressed: () async {
                                      await scanner.uninstallApp(app.packageName);
                                      SecurityStateService().recalculateScoreAfterMitigation(
                                        scanner.cachedApps ?? MockData.installedApps,
                                      );
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Removed ${app.name} from scanned apps!'),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                const SizedBox(height: 24),

                if (threats.isNotEmpty)
                  CustomButton(
                    text: 'Resolve All Threats (One-Tap Fix)',
                    variant: CustomButtonVariant.primary,
                    icon: const Icon(Icons.auto_fix_high_rounded),
                    onPressed: () {
                      for (final t in threats) {
                        quarantine.quarantineApp(t);
                      }
                      for (final net in harmfulNetworks) {
                        if (!net.isBlocked) netService.toggleBlockNetwork(net.id);
                      }
                      SecurityStateService().recalculateScoreAfterMitigation(scannedApps);
                      SecurityStateService().addLog(
                        title: 'One-Tap Threat Isolation Executed',
                        subtitle: 'Quarantined ${threats.length} threats and blocked ${harmfulNetworks.length} networks.',
                        icon: Icons.auto_fix_high_rounded,
                        color: AppColors.riskSafe,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Isolated ${threats.length} threats & blocked ${harmfulNetworks.length} harmful networks!',
                          ),
                          duration: const Duration(seconds: 3),
                        ),
                      );
                      context.go(RoutePaths.home);
                    },
                  ),

                const SizedBox(height: 28),

                // All Scanned Installed Apps Breakdown
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'All Scanned Apps ($totalCount)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    TextButton(
                      onPressed: () => context.go(RoutePaths.apps),
                      child: const Text('Full Inventory'),
                    ),
                  ],
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Threats', 'Network Harm', 'Safe'].map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(filter, style: const TextStyle(fontSize: 11)),
                          selected: _inventoryFilter == filter,
                          onSelected: (sel) {
                            if (sel) setState(() => _inventoryFilter = filter);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredInventory.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final app = filteredInventory[index];
                    return CustomCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: InkWell(
                        onTap: () => context.go(RoutePaths.appDetails, extra: app),
                        child: Row(
                          children: [
                            Icon(app.icon, size: 22, color: AppColors.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    app.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'App Risk ${app.riskScore}/100 • Net Risk ${app.networkRiskScore}/100 • ${app.networkUsage}',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            RiskBadge(
                              level: app.riskLevel,
                              size: RiskBadgeSize.small,
                              customLabel: '${app.riskLevel.name.toUpperCase()} ${app.riskScore}',
                            ),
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

  Widget _buildStatBox(BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: CustomCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class ScheduledScansScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const ScheduledScansScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  Widget build(BuildContext context) {
    final state = SecurityStateService();

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final formattedTime = state.scheduledTime.format(context);

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Scheduled Scans Manager',
            subtitle: 'Automated Background Malware & Network Audits',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.home),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomCard(
                  borderGradient: state.scheduledScanEnabled ? AppColors.primaryGradient : null,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Automated Scheduled Scanning',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: Text(
                      state.scheduledScanEnabled
                          ? 'Next audit: ${state.scheduledFrequency} at $formattedTime'
                          : 'Scheduled background audits paused',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: state.scheduledScanEnabled,
                    activeThumbColor: AppColors.primary,
                    onChanged: (val) => state.updateSettings(() => state.scheduledScanEnabled = val),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Scan Frequency',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ['Every 12 Hours', 'Daily', 'Weekly'].map((freq) {
                    return ChoiceChip(
                      label: Text(freq),
                      selected: state.scheduledFrequency == freq,
                      onSelected: (sel) {
                        if (sel) state.updateSettings(() => state.scheduledFrequency = freq);
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                CustomCard(
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.access_time_rounded, color: AppColors.primary),
                        title: const Text('Preferred Audit Window',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('Runs automatically at $formattedTime'),
                        trailing: TextButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: state.scheduledTime,
                            );
                            if (picked != null) {
                              state.updateSettings(() => state.scheduledTime = picked);
                            }
                          },
                          child: const Text('Change'),
                        ),
                      ),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Wi-Fi Only Cloud Hash Sync',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: const Text('Avoid mobile data usage during signature updates',
                            style: TextStyle(fontSize: 11)),
                        value: state.scanOnlyOnWifi,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) => state.updateSettings(() => state.scanOnlyOnWifi = val),
                      ),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Run Only While Charging',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: const Text('Preserve battery during deep APK inspections',
                            style: TextStyle(fontSize: 11)),
                        value: state.scanOnlyWhileCharging,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) =>
                            state.updateSettings(() => state.scanOnlyWhileCharging = val),
                      ),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Include Critical Network & DNS Audit',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: const Text('Scan Wi-Fi encryption & cleartext HTTP sockets',
                            style: TextStyle(fontSize: 11)),
                        value: state.includeNetworkAuditInSchedule,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) =>
                            state.updateSettings(() => state.includeNetworkAuditInSchedule = val),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                CustomButton(
                  text: 'Run Scheduled Scan Now',
                  variant: CustomButtonVariant.primary,
                  icon: const Icon(Icons.play_arrow_rounded),
                  onPressed: () => context.go(RoutePaths.scanProgress),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
