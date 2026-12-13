import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/data/mock_data.dart';
import '../core/models/app_models.dart';
import '../core/services/app_scanner_service.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/custom_app_bar.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_card.dart';
import '../core/widgets/empty_error_widgets.dart';
import '../core/widgets/risk_badge.dart';
import '../router/route_paths.dart';
import '../core/config/env_config.dart';
import '../core/services/llm_risk_explanation_service.dart';
import '../core/services/quarantine_service.dart';
import '../core/services/security_state_service.dart';


/// 9. Installed Apps List with Risk Badges Screen
class AppsOverviewScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AppsOverviewScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<AppsOverviewScreen> createState() => _AppsOverviewScreenState();
}

class _AppsOverviewScreenState extends State<AppsOverviewScreen> {
  String _searchQuery = '';
  RiskLevel? _selectedRiskFilter;
  bool _onlyNetworkHarm = false;
  bool _hideSystemApps = false;
  bool _onlyLaunchableApps = true;
  List<InstalledAppModel> _scannedApps = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadScannedApps();
  }

  Future<void> _loadScannedApps({bool refresh = false}) async {
    if (_scannedApps.isEmpty) setState(() => _isLoading = true);
    final apps = await AppScannerService().scanInstalledApps(forceRefresh: refresh);
    if (!mounted) return;
    setState(() {
      _scannedApps = apps;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scanner = AppScannerService();
    final isLiveDevice = scanner.isLiveNativeScan;
    final allApps = _scannedApps.isNotEmpty ? _scannedApps : MockData.installedApps;

    final filteredApps = allApps.where((app) {
      final matchesSearch = app.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          app.packageName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          app.category.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesRisk = _selectedRiskFilter == null || app.riskLevel == _selectedRiskFilter;
      final matchesNet = !_onlyNetworkHarm || app.hasHarmfulNetworkBehavior;
      final matchesSys = !_hideSystemApps || !app.isSystemApp;
      final matchesLaunchable = !isLiveDevice ||
          !_onlyLaunchableApps ||
          app.hasLaunchIntent ||
          app.isCameraApp;
      return matchesSearch && matchesRisk && matchesNet && matchesSys && matchesLaunchable;
    }).toList();

    final criticalCount = allApps.where((a) => a.riskLevel == RiskLevel.critical).length;
    final highCount = allApps.where((a) => a.riskLevel == RiskLevel.high).length;
    final mediumCount = allApps.where((a) => a.riskLevel == RiskLevel.medium).length;
    final safeCount = allApps.where((a) => a.riskLevel == RiskLevel.safe).length;
    final netHarmCount = allApps.where((a) => a.hasHarmfulNetworkBehavior).length;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Installed App Inventory',
        subtitle: '${allApps.length} Apps Monitored • Heuristic Risk Auditing',
        showBackButton: false,
        actions: [
          IconButton(
            onPressed: () => _loadScannedApps(refresh: true),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Rescan Device Packages',
          ),
          IconButton(
            onPressed: () => context.go(RoutePaths.permissionManager),
            icon: const Icon(Icons.admin_panel_settings_rounded),
            tooltip: 'Permission Sentinel',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input Bar
            TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search apps by name, package, or category...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
                filled: true,
                fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Risk Level Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('All Apps (${allApps.length})'),
                    selected: _selectedRiskFilter == null,
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedRiskFilter = null);
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    avatar: const RiskBadge(level: RiskLevel.critical, size: RiskBadgeSize.small),
                    label: Text('Critical ($criticalCount)'),
                    selected: _selectedRiskFilter == RiskLevel.critical,
                    onSelected: (selected) {
                      setState(() => _selectedRiskFilter = selected ? RiskLevel.critical : null);
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    avatar: const RiskBadge(level: RiskLevel.high, size: RiskBadgeSize.small),
                    label: Text('High Risk ($highCount)'),
                    selected: _selectedRiskFilter == RiskLevel.high,
                    onSelected: (selected) {
                      setState(() => _selectedRiskFilter = selected ? RiskLevel.high : null);
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    avatar: const RiskBadge(level: RiskLevel.medium, size: RiskBadgeSize.small),
                    label: Text('Medium ($mediumCount)'),
                    selected: _selectedRiskFilter == RiskLevel.medium,
                    onSelected: (selected) {
                      setState(() => _selectedRiskFilter = selected ? RiskLevel.medium : null);
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    avatar: const RiskBadge(level: RiskLevel.safe, size: RiskBadgeSize.small),
                    label: Text('Safe ($safeCount)'),
                    selected: _selectedRiskFilter == RiskLevel.safe,
                    onSelected: (selected) {
                      setState(() => _selectedRiskFilter = selected ? RiskLevel.safe : null);
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    avatar: const Icon(Icons.wifi_tethering_error_rounded,
                        size: 16, color: AppColors.riskCritical),
                    label: Text('Harmful Net ($netHarmCount)'),
                    selected: _onlyNetworkHarm,
                    onSelected: (selected) {
                      setState(() => _onlyNetworkHarm = selected);
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Hide System'),
                    selected: _hideSystemApps,
                    onSelected: (selected) {
                      setState(() => _hideSystemApps = selected);
                    },
                  ),
                  if (isLiveDevice) ...[
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.apps_rounded, size: 16),
                      label: const Text('User & Camera Apps'),
                      selected: _onlyLaunchableApps,
                      onSelected: (selected) {
                        setState(() => _onlyLaunchableApps = selected);
                      },
                    ),
                  ],
                ],
              ),
            ),

            if (!isLiveDevice && !_isLoading) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Preview Mode (Web/Desktop): Install the Android APK on your mobile to scan your real apps (Instagram, Snapchat, Camera, etc.).',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Counter Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Apps List (${filteredApps.length})',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  _selectedRiskFilter != null
                      ? 'Filtered by ${_selectedRiskFilter!.name.toUpperCase()}'
                      : 'Sorted by Risk Score',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Installed Apps List
            Expanded(
              child: _isLoading && _scannedApps.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Scanning Android PackageManager packages...'),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredApps.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final app = filteredApps[index];
                        return CustomCard(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: InkWell(
                            onTap: () => context.go(RoutePaths.appDetails, extra: app),
                            borderRadius: BorderRadius.circular(12),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.primary.withAlpha(30),
                                      ),
                                      child: Icon(app.icon, color: AppColors.primary, size: 24),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            app.name,
                                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            app.packageName,
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  fontFamily: 'monospace',
                                                  fontSize: 11,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    RiskBadge(level: app.riskLevel, useGradientFill: true),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Risk: ${app.riskScore}/100 • Net: ${app.networkRiskScore}/100',
                                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                '${app.permissions.length} Perms • ${app.trackersCount} Trackers',
                                                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(4),
                                            child: LinearProgressIndicator(
                                              value: app.riskScore / 100,
                                              minHeight: 4,
                                              backgroundColor: isDark ? Colors.white10 : Colors.black12,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                app.riskScore > 75
                                                    ? AppColors.riskCritical
                                                    : app.riskScore > 40
                                                        ? AppColors.riskMedium
                                                        : AppColors.riskSafe,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 10. App Detail Screen with Permissions List
class AppDetailsScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;
  final InstalledAppModel? selectedApp;

  const AppDetailsScreen({
    super.key,
    this.onToggleTheme,
    this.currentThemeMode,
    this.selectedApp,
  });

  @override
  State<AppDetailsScreen> createState() => _AppDetailsScreenState();
}

class _AppDetailsScreenState extends State<AppDetailsScreen> {
  late InstalledAppModel _app;
  late Map<String, bool> _permissionState;
  LlmRiskExplanationResult? _llmResult;
  bool _isFetchingLlm = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectedApp != null) {
      _app = widget.selectedApp!;
    } else {
      final cached = AppScannerService().cachedApps;
      if (cached != null && cached.isNotEmpty) {
        _app = cached.first;
      } else {
        _app = MockData.installedApps[0];
      }
    }
    _permissionState = {
      for (var p in _app.permissions) p.id: p.isGranted,
    };
    _loadLlmExplanation();
  }

  Future<void> _loadLlmExplanation({bool force = false}) async {
    setState(() => _isFetchingLlm = true);
    final result = await LlmRiskExplanationService().generateExplanation(_app, forceRefresh: force);
    if (!mounted) return;
    setState(() {
      _llmResult = result;
      _isFetchingLlm = false;
    });
  }

  void _handleQuarantineToggle() {
    final isQuarantined = QuarantineService().isQuarantined(_app.packageName);
    if (isQuarantined) {
      QuarantineService().unquarantineApp(_app.packageName);
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_app.name} removed from Quarantine Vault.'),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.security_rounded, color: AppColors.riskCritical),
              const SizedBox(width: 10),
              const Expanded(child: Text('Quarantine Application?')),
            ],
          ),
          content: Text(
            'Quarantining "${_app.name}" will isolate its background telemetry, revoke trusted execution status, and flag it in SecureShield Security Guard.\n\nDo you want to proceed with quarantine?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.riskCritical,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                QuarantineService().quarantineApp(_app);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${_app.name} has been isolated in Quarantine Vault.'),
                    duration: const Duration(seconds: 3),
                    action: SnackBarAction(
                      label: 'View Vault',
                      textColor: Colors.amber,
                      onPressed: () => context.go(RoutePaths.appQuarantine),
                    ),
                  ),
                );
              },
              child: const Text('Quarantine Now'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isQuarantined = QuarantineService().isQuarantined(_app.packageName);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'App Security Audit',
        subtitle: _app.name,
        showBackButton: true,
        onBackPressed: () => context.go(RoutePaths.apps),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isQuarantined) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.riskCriticalBgDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.riskCritical),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.gpp_maybe_rounded, color: AppColors.riskCritical, size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'APPLICATION ISOLATED IN QUARANTINE VAULT',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // App Header Hero Card
            CustomCard(
              borderGradient: AppColors.criticalGradient,
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.riskCriticalBgLight,
                          border: Border.all(color: AppColors.riskCritical, width: 2),
                        ),
                        child: Icon(_app.icon, color: AppColors.riskCritical, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _app.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _app.developer,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.riskCritical,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Package: ${_app.packageName} • v${_app.version}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontFamily: 'monospace',
                                    fontSize: 10,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      RiskBadge(level: _app.riskLevel, useGradientFill: true, size: RiskBadgeSize.large),
                    ],
                  ),
                  const Divider(height: 24),

                  // Threat Summary
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.riskCriticalBgLight.withAlpha(50),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.riskCritical.withAlpha(80)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AppColors.riskCritical, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _llmResult?.summary ?? _app.threatDescription,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Action Buttons Row
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Uninstall App',
                          variant: CustomButtonVariant.critical,
                          icon: const Icon(Icons.delete_forever_rounded, size: 18),
                          onPressed: () async {
                            await AppScannerService().uninstallApp(_app.packageName);
                            SecurityStateService().recalculateScoreAfterMitigation(
                              AppScannerService().cachedApps ?? MockData.installedApps,
                            );
                            SecurityStateService().addLog(
                              title: 'Application Uninstalled',
                              subtitle: 'Triggered removal of ${_app.name} (${_app.packageName})',
                              icon: Icons.delete_forever_rounded,
                              color: AppColors.riskSafe,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Removal triggered for ${_app.name}!'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            context.go(RoutePaths.apps);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomButton(
                          text: isQuarantined ? 'Un-Quarantine' : 'Quarantine',
                          variant: isQuarantined ? CustomButtonVariant.outline : CustomButtonVariant.secondary,
                          icon: Icon(isQuarantined ? Icons.lock_open_rounded : Icons.security_rounded, size: 18),
                          onPressed: _handleQuarantineToggle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Risk Breakdown Cards Row
            Row(
              children: [
                _buildMetricTile(context, 'App Risk', '${_app.riskScore}/100', AppColors.riskCritical),
                const SizedBox(width: 8),
                _buildMetricTile(
                  context,
                  'Net Harm',
                  '${_app.networkRiskScore}/100',
                  _app.networkRiskScore >= 75 ? AppColors.riskCritical : AppColors.riskHigh,
                ),
                const SizedBox(width: 8),
                _buildMetricTile(context, 'Trackers', '${_app.trackersCount}', AppColors.riskHigh),
                const SizedBox(width: 8),
                _buildMetricTile(context, 'Traffic', _app.networkUsage.split(' ').first, AppColors.secondary),
              ],
            ),

            const SizedBox(height: 16),

            // Network Harm & Origin Audit Card
            CustomCard(
              borderGradient: _app.hasHarmfulNetworkBehavior ? AppColors.criticalGradient : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _app.hasHarmfulNetworkBehavior
                            ? Icons.wifi_tethering_error_rounded
                            : Icons.wifi_lock_rounded,
                        color: _app.hasHarmfulNetworkBehavior
                            ? AppColors.riskCritical
                            : AppColors.riskSafe,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Network Harm & Origin Audit',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      RiskBadge(level: _app.networkRiskLevel, size: RiskBadgeSize.small),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Installer: ${_app.installerSource} • Cleartext HTTP: ${_app.allowsCleartextTraffic ? "PERMITTED (Risk)" : "Blocked (TLS)"}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  if (_app.networkFindings.isEmpty)
                    const Text('Standard HTTPS network posture.', style: TextStyle(fontSize: 11))
                  else
                    ..._app.networkFindings.map(
                      (f) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _app.hasHarmfulNetworkBehavior
                                  ? Icons.warning_amber_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 14,
                              color: _app.hasHarmfulNetworkBehavior
                                  ? AppColors.riskCritical
                                  : AppColors.riskSafe,
                            ),
                            const SizedBox(width: 6),
                            Expanded(child: Text(f, style: const TextStyle(fontSize: 11))),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // AI Risk Explanation Card (Connected to Real LLM API)
            _buildLlmRiskExplanationCard(context, isDark),

            const SizedBox(height: 24),


            const SizedBox(height: 24),

            // Permissions Audit List Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sensitive Permissions Audit (${_app.permissions.length})',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'Revoke Risky Perms',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary),
                ),
              ],
            ),

            const SizedBox(height: 12),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _app.permissions.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final perm = _app.permissions[index];
                final isGranted = _permissionState[perm.id] ?? true;

                return CustomCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(perm.icon, color: AppColors.primary, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  perm.name,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  perm.description,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Switch(
                            value: isGranted,
                            onChanged: (val) {
                              setState(() {
                                _permissionState[perm.id] = val;
                              });
                            },
                            activeThumbColor: AppColors.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          RiskBadge(level: perm.riskLevel, size: RiskBadgeSize.small),
                          const SizedBox(width: 8),
                          Text(
                            isGranted ? 'Permission Granted' : 'Permission Revoked (Blocked)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isGranted ? AppColors.riskCritical : AppColors.riskSafe,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: CustomCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLlmRiskExplanationCard(BuildContext context, bool isDark) {
    final hasLlm = _llmResult?.isLiveLlmGenerated ?? false;
    final modelName = _llmResult?.modelUsed ?? 'Local Engine';

    return CustomCard(
      borderGradient: hasLlm ? AppColors.primaryGradient : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Title & Live LLM Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'AI Cyber Risk Explanation',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: hasLlm ? AppColors.primary.withAlpha(30) : Colors.grey.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: hasLlm ? AppColors.primary : Colors.grey,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasLlm ? Icons.bolt_rounded : Icons.shield_rounded,
                      size: 12,
                      color: hasLlm ? AppColors.primary : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      hasLlm ? 'Live LLM API ($modelName)' : 'Heuristic Engine',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: hasLlm ? AppColors.primary : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // API Key Status Banner if not using live LLM
          if (!EnvConfig.hasApiKey)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.secondary.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.secondary.withAlpha(60)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.secondary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'To enable live LLM explanations, set LLM_API_KEY in .env or run with --dart-define=LLM_API_KEY=your_key.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),

          // Visible API Error Banner if LLM call failed
          if (_llmResult?.errorMessage != null && _llmResult!.errorMessage!.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.riskCriticalBgDark,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.riskCritical),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline_rounded, color: AppColors.riskCritical, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Live LLM API Execution Notice / Error:',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        SelectableText(
                          _llmResult!.errorMessage!,
                          style: const TextStyle(fontSize: 10, color: AppColors.riskCriticalBorderLight, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Detailed AI Explanation Content
          if (_isFetchingLlm)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Column(
                  children: [
                    SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(height: 10),
                    Text('Connecting to LLM API for contextual risk analysis...', style: TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            )
          else ...[
            Text(
              _llmResult?.detailedAnalysis ?? 'Analysis unavailable.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 14),

            // Privacy Concerns Checklist
            Text(
              'Key Privacy & Security Indicators:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
            ),
            const SizedBox(height: 6),
            if (_llmResult != null)
              ..._llmResult!.privacyConcerns.map(
                (concern) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, color: AppColors.riskHigh, size: 14),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          concern,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 12),

            // Action Recommendation Box
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withAlpha(10) : Colors.black.withAlpha(5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, color: AppColors.riskSafe, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'AI Recommendation: ${_llmResult?.recommendedAction ?? "Review perms."}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Refresh Live Analysis Button
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: _isFetchingLlm ? null : () => _loadLlmExplanation(force: true),
                icon: const Icon(Icons.refresh_rounded, size: 14),
                label: Text(
                  EnvConfig.hasApiKey ? 'Re-analyze with LLM API' : 'Try Live LLM Analysis',
                  style: const TextStyle(fontSize: 11),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  side: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

}

class PermissionManagerScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const PermissionManagerScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<PermissionManagerScreen> createState() => _PermissionManagerScreenState();
}

class _PermissionManagerScreenState extends State<PermissionManagerScreen> {
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  late List<InstalledAppModel> _allApps;

  @override
  void initState() {
    super.initState();
    _allApps = AppScannerService().cachedApps ?? MockData.installedApps;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAndroidSystemSettings(InstalledAppModel app) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.settings_suggest_rounded, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(child: Text('Manage ${app.name} Permissions')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Android OS Security Rule:',
              style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 6),
            Text(
              'For user protection, Android OS restricts third-party apps from programmatically altering runtime permissions for other installed apps.\n\n'
              'To grant or revoke permissions for "${app.name}":\n'
              '1. Tap "Open Android App Settings" below.\n'
              '2. Select "Permissions".\n'
              '3. Toggle specific access (Camera, GPS, SMS, Contacts).',
              style: const TextStyle(fontSize: 12, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final opened = await AppScannerService().openAndroidAppSettings(app.packageName);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    opened
                        ? 'Opened Android System Settings for ${app.name}'
                        : 'Android App Settings preview for ${app.name} (${app.packageName})',
                  ),
                  duration: const Duration(seconds: 3),
                ),
              );
            },
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: const Text('Open Android App Settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _searchController.text.toLowerCase().trim();

    final filteredApps = _allApps.where((app) {
      final matchesQuery = app.name.toLowerCase().contains(query) ||
          app.packageName.toLowerCase().contains(query);
      if (!matchesQuery) return false;

      if (_selectedCategory == 'Camera') {
        return app.permissions.any((p) => p.name.toLowerCase().contains('camera'));
      } else if (_selectedCategory == 'Microphone') {
        return app.permissions.any((p) => p.name.toLowerCase().contains('mic') || p.name.toLowerCase().contains('record'));
      } else if (_selectedCategory == 'Location') {
        return app.permissions.any((p) => p.name.toLowerCase().contains('location') || p.name.toLowerCase().contains('gps'));
      } else if (_selectedCategory == 'SMS & Contacts') {
        return app.permissions.any((p) => p.name.toLowerCase().contains('sms') || p.name.toLowerCase().contains('contact'));
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Permission Sentinel Manager',
        subtitle: 'Audit & Revoke Risky App Access',
        showBackButton: true,
        onBackPressed: () => context.go(RoutePaths.apps),
      ),
      body: Column(
        children: [
          // Android Security Rule Notice Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.secondary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Android OS enforces user-driven permission toggling in System Settings to prevent malware hijacking.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search app or permission...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Category Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Camera', 'Microphone', 'Location', 'SMS & Contacts'].map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: FilterChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppColors.primary.withAlpha(50),
                          checkmarkColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? AppColors.primary : (isDark ? Colors.white70 : Colors.black87),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) {
                            setState(() => _selectedCategory = cat);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Apps List
          Expanded(
            child: filteredApps.isEmpty
                ? const CustomEmptyStateWidget(
                    title: 'No Apps Found',
                    description: 'No installed apps match the selected permission filter.',
                    icon: Icons.security_rounded,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredApps.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final app = filteredApps[index];
                      return CustomCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.primary.withAlpha(30),
                                  child: Icon(app.icon, color: AppColors.primary, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        app.name,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${app.permissions.length} Sensitive Perms • ${app.packageName}',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                RiskBadge(level: app.riskLevel, size: RiskBadgeSize.small),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: app.permissions.map((p) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isDark ? Colors.white10 : Colors.black.withAlpha(10),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(p.icon, size: 12, color: AppColors.primary),
                                      const SizedBox(width: 4),
                                      Text(
                                        p.name,
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: CustomButton(
                                text: 'Manage System Settings',
                                variant: CustomButtonVariant.outline,
                                icon: const Icon(Icons.settings_rounded, size: 16),
                                onPressed: () => _openAndroidSystemSettings(app),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class BehaviorTrackerScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const BehaviorTrackerScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<BehaviorTrackerScreen> createState() => _BehaviorTrackerScreenState();
}

class _BehaviorTrackerScreenState extends State<BehaviorTrackerScreen> {
  bool _onlyCleartextOrCritical = false;

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final scanner = AppScannerService();

    return AnimatedBuilder(
      animation: scanner,
      builder: (context, _) {
        final apps = List<InstalledAppModel>.from(scanner.cachedApps ?? MockData.installedApps);
        apps.sort((a, b) => b.networkRiskScore.compareTo(a.networkRiskScore));

        final displayed = _onlyCleartextOrCritical
            ? apps.where((a) => a.allowsCleartextTraffic || a.networkRiskScore >= 65).toList()
            : apps;

        final totalTrackers = apps.fold<int>(0, (sum, a) => sum + a.trackersCount);
        final cleartextCount = apps.where((a) => a.allowsCleartextTraffic).length;
        final criticalNetCount = apps.where((a) => a.networkRiskScore >= 75).length;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'App Behavior & Network Monitor',
            subtitle: 'Background Sockets, Trackers & Data Exfiltration',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.apps),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _summaryTile('Critical Net Apps', '$criticalNetCount', AppColors.riskCritical),
                    const SizedBox(width: 8),
                    _summaryTile('Cleartext HTTP', '$cleartextCount', AppColors.riskHigh),
                    const SizedBox(width: 8),
                    _summaryTile('Active Trackers', '$totalTrackers', AppColors.secondary),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'App Network Behavior (${displayed.length})',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    FilterChip(
                      label: const Text('Critical / Cleartext Only', style: TextStyle(fontSize: 11)),
                      selected: _onlyCleartextOrCritical,
                      onSelected: (v) => setState(() => _onlyCleartextOrCritical = v),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayed.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final app = displayed[index];
                    return CustomCard(
                      padding: const EdgeInsets.all(14),
                      borderGradient: app.networkRiskScore >= 75 ? AppColors.criticalGradient : null,
                      child: InkWell(
                        onTap: () => context.go(RoutePaths.appDetails, extra: app),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(app.icon, color: AppColors.primary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(app.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      Text(
                                        'Net Harm: ${app.networkRiskScore}/100 • ${app.trackersCount} Trackers',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                RiskBadge(level: app.networkRiskLevel, size: RiskBadgeSize.small),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Traffic: ${app.networkUsage} (RX ${_formatBytes(app.rxBytes)} / TX ${_formatBytes(app.txBytes)})',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                            if (app.networkFindings.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                app.networkFindings.first,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _summaryTile(String label, String value, Color color) {
    return Expanded(
      child: CustomCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class UninstallerAssistantScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const UninstallerAssistantScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<UninstallerAssistantScreen> createState() => _UninstallerAssistantScreenState();
}

class _UninstallerAssistantScreenState extends State<UninstallerAssistantScreen> {
  final Set<String> _selectedPackages = {};

  @override
  Widget build(BuildContext context) {
    final scanner = AppScannerService();

    return AnimatedBuilder(
      animation: scanner,
      builder: (context, _) {
        final allApps = scanner.cachedApps ?? MockData.installedApps;
        final candidates = allApps
            .where((a) =>
                !a.isSystemApp &&
                (a.riskLevel != RiskLevel.safe || a.isSideloaded || a.hasHarmfulNetworkBehavior))
            .toList();

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Uninstaller & Threat Removal',
            subtitle: 'Bulk Cleanup for Risky & Sideloaded Apps',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.apps),
          ),
          body: Column(
            children: [
              Expanded(
                child: candidates.isEmpty
                    ? CustomEmptyStateWidget(
                        title: 'Device Clean',
                        description: 'No high-risk, sideloaded, or harmful user apps found to remove.',
                        icon: Icons.verified_user_rounded,
                        actionButtonText: 'Rescan Apps',
                        onActionButtonTap: () => context.go(RoutePaths.scanProgress),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: candidates.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final app = candidates[index];
                          final isSelected = _selectedPackages.contains(app.packageName);
                          return CustomCard(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: isSelected,
                              activeColor: AppColors.riskCritical,
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _selectedPackages.add(app.packageName);
                                  } else {
                                    _selectedPackages.remove(app.packageName);
                                  }
                                });
                              },
                              secondary: CircleAvatar(
                                backgroundColor: AppColors.riskCritical.withAlpha(25),
                                child: Icon(app.icon, color: AppColors.riskCritical),
                              ),
                              title: Text(app.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              subtitle: Text(
                                'Risk ${app.riskScore}/100 • Net ${app.networkRiskScore}/100 • ${app.installerSource}',
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              if (candidates.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: CustomButton(
                    text: _selectedPackages.isEmpty
                        ? 'Select Apps to Uninstall'
                        : 'Uninstall ${_selectedPackages.length} Selected App(s)',
                    variant: CustomButtonVariant.critical,
                    icon: const Icon(Icons.delete_sweep_rounded),
                    onPressed: _selectedPackages.isEmpty
                        ? null
                        : () async {
                            final toRemove = _selectedPackages.toList();
                            for (final pkg in toRemove) {
                              await scanner.uninstallApp(pkg);
                            }
                            SecurityStateService().recalculateScoreAfterMitigation(
                              scanner.cachedApps ?? [],
                            );
                            SecurityStateService().addLog(
                              title: 'Bulk Uninstaller Executed',
                              subtitle: 'Triggered removal for ${toRemove.length} suspicious package(s).',
                              icon: Icons.delete_sweep_rounded,
                              color: AppColors.riskSafe,
                            );
                            setState(() => _selectedPackages.clear());
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Triggered uninstall for ${toRemove.length} app(s).')),
                            );
                          },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class AppComparisonScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AppComparisonScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<AppComparisonScreen> createState() => _AppComparisonScreenState();
}

class _AppComparisonScreenState extends State<AppComparisonScreen> {
  String? _firstPkg;
  String? _secondPkg;

  @override
  Widget build(BuildContext context) {
    final apps = AppScannerService().cachedApps ?? MockData.installedApps;
    final appA = apps.firstWhere(
      (a) => a.packageName == _firstPkg,
      orElse: () => apps.first,
    );
    final appB = apps.firstWhere(
      (a) => a.packageName == _secondPkg,
      orElse: () => apps.length > 1 ? apps[1] : apps.first,
    );

    return Scaffold(
      appBar: CustomAppBar(
        title: 'App Safety Comparison',
        subtitle: 'Side-by-Side Permission & Network Audit',
        showBackButton: true,
        onBackPressed: () => context.go(RoutePaths.apps),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: appA.packageName,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'App A'),
                    items: apps
                        .map((a) => DropdownMenuItem(
                              value: a.packageName,
                              child: Text(a.name, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _firstPkg = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: appB.packageName,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'App B'),
                    items: apps
                        .map((a) => DropdownMenuItem(
                              value: a.packageName,
                              child: Text(a.name, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _secondPkg = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            CustomCard(
              child: Column(
                children: [
                  _compareRow('Overall Risk', '${appA.riskScore}/100', '${appB.riskScore}/100'),
                  const Divider(),
                  _compareRow('Network Harm', '${appA.networkRiskScore}/100', '${appB.networkRiskScore}/100'),
                  const Divider(),
                  _compareRow('Trackers Found', '${appA.trackersCount}', '${appB.trackersCount}'),
                  const Divider(),
                  _compareRow('Sensitive Perms', '${appA.permissions.length}', '${appB.permissions.length}'),
                  const Divider(),
                  _compareRow(
                    'Cleartext HTTP',
                    appA.allowsCleartextTraffic ? 'Allowed (Risk)' : 'Blocked',
                    appB.allowsCleartextTraffic ? 'Allowed (Risk)' : 'Blocked',
                  ),
                  const Divider(),
                  _compareRow('Install Origin', appA.installerSource, appB.installerSource),
                  const Divider(),
                  _compareRow('Net Traffic', appA.networkUsage, appB.networkUsage),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CustomCard(
              borderGradient: AppColors.primaryGradient,
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      appA.riskScore < appB.riskScore
                          ? 'Safer Choice: ${appA.name} has lower risk (${appA.riskScore} vs ${appB.riskScore}).'
                          : appB.riskScore < appA.riskScore
                              ? 'Safer Choice: ${appB.name} has lower risk (${appB.riskScore} vs ${appA.riskScore}).'
                              : 'Both applications share an identical risk rating (${appA.riskScore}/100).',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compareRow(String metric, String valA, String valB) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(valA, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          Expanded(
            flex: 3,
            child: Text(metric, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ),
          Expanded(
            flex: 3,
            child: Text(valB, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

/// 3. Flagged Apps Overview & Quarantine Screen
class AppQuarantineScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AppQuarantineScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<AppQuarantineScreen> createState() => _AppQuarantineScreenState();
}

class _AppQuarantineScreenState extends State<AppQuarantineScreen> {
  bool _showEmptyStateDemo = false;

  @override
  Widget build(BuildContext context) {
    final quarantineService = QuarantineService();

    return AnimatedBuilder(
      animation: quarantineService,
      builder: (context, _) {
        final quarantinedApps = quarantineService.quarantinedApps;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Flagged Apps & Quarantine',
            subtitle: 'Isolated Suspicious Packages (${quarantinedApps.length})',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.apps),
            actions: [
              IconButton(
                icon: Icon(_showEmptyStateDemo ? Icons.view_list_rounded : Icons.filter_alt_off_rounded),
                tooltip: 'Toggle Empty State Demo',
                onPressed: () => setState(() => _showEmptyStateDemo = !_showEmptyStateDemo),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomCard(
                  borderGradient: AppColors.criticalGradient,
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppColors.riskCriticalBgLight,
                        child: Icon(Icons.verified_user_rounded, color: AppColors.riskCritical),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Isolated Security Vault',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Quarantined apps are isolated from trusted execution and background telemetry.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                if (_showEmptyStateDemo || quarantinedApps.isEmpty)
                  CustomEmptyStateWidget(
                    title: 'Zero Flagged Apps in Quarantine',
                    description:
                        'No malicious or suspicious applications currently isolated. Run a scan or quarantine an app from App Details.',
                    icon: Icons.shield_rounded,
                    actionButtonText: 'Run Deep Scan',
                    onActionButtonTap: () => context.go(RoutePaths.fullScan),
                  )
                else ...[
                  Text(
                    'Quarantined Applications (${quarantinedApps.length})',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: quarantinedApps.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final app = quarantinedApps[index];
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
                                        app.packageName,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              fontFamily: 'monospace',
                                              fontSize: 11,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                RiskBadge(level: app.riskLevel),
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
                                    text: 'Unquarantine',
                                    variant: CustomButtonVariant.outline,
                                    onPressed: () {
                                      quarantineService.unquarantineApp(app.packageName);
                                      SecurityStateService().recalculateScoreAfterMitigation(
                                        AppScannerService().cachedApps ?? MockData.installedApps,
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Restored ${app.name} from vault.')),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: CustomButton(
                                    text: 'Force Delete',
                                    variant: CustomButtonVariant.critical,
                                    onPressed: () async {
                                      quarantineService.unquarantineApp(app.packageName);
                                      await AppScannerService().uninstallApp(app.packageName);
                                      SecurityStateService().recalculateScoreAfterMitigation(
                                        AppScannerService().cachedApps ?? MockData.installedApps,
                                      );
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Triggered removal for ${app.name}!')),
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
                ],

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AppPrivacyScorecardScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const AppPrivacyScorecardScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  String _grade(int privacyScore) {
    if (privacyScore >= 85) return 'A';
    if (privacyScore >= 70) return 'B';
    if (privacyScore >= 55) return 'C';
    if (privacyScore >= 40) return 'D';
    return 'F';
  }

  @override
  Widget build(BuildContext context) {
    final apps = AppScannerService().cachedApps ?? MockData.installedApps;
    final avgRisk = apps.isEmpty
        ? 0
        : (apps.fold<int>(0, (s, a) => s + ((a.riskScore + a.networkRiskScore) ~/ 2)) / apps.length)
            .round();
    final privacyScore = (100 - avgRisk).clamp(0, 100);
    final grade = _grade(privacyScore);

    final smsApps = apps
        .where((a) => a.permissions.any((p) => p.name.toLowerCase().contains('sms')))
        .length;
    final camMicApps = apps
        .where((a) => a.permissions.any((p) =>
            p.name.toLowerCase().contains('camera') ||
            p.name.toLowerCase().contains('mic') ||
            p.name.toLowerCase().contains('record')))
        .length;
    final cleartextApps = apps.where((a) => a.allowsCleartextTraffic).length;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'App Privacy Scorecard',
        subtitle: 'Data Exposure & Network Privacy Grading',
        showBackButton: true,
        onBackPressed: () => context.go(RoutePaths.apps),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomCard(
              borderGradient: AppColors.primaryGradient,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      grade,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Device Privacy Score: $privacyScore/100',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 4),
                        Text(
                          '$smsApps SMS Readers • $camMicApps Camera/Mic • $cleartextApps Cleartext HTTP Apps',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Per-App Privacy Grades',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: apps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final app = apps[index];
                final appPrivacy = (100 - ((app.riskScore + app.networkRiskScore) ~/ 2)).clamp(0, 100);
                final appGrade = _grade(appPrivacy);
                return CustomCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: InkWell(
                    onTap: () => context.go(RoutePaths.appDetails, extra: app),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: appPrivacy >= 70
                              ? AppColors.riskSafe.withAlpha(30)
                              : AppColors.riskCritical.withAlpha(30),
                          child: Text(
                            appGrade,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: appPrivacy >= 70 ? AppColors.riskSafe : AppColors.riskCritical,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(app.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text(
                                'Privacy $appPrivacy/100 • ${app.trackersCount} Trackers • ${app.permissions.length} Perms',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
