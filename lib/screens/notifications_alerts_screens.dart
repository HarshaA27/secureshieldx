import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/models/app_models.dart';
import '../core/services/security_state_service.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/custom_app_bar.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_card.dart';
import '../core/widgets/empty_error_widgets.dart';
import '../core/widgets/risk_badge.dart';
import '../router/route_paths.dart';

/// 8. Notifications List Screen
class NotificationsFeedScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const NotificationsFeedScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<NotificationsFeedScreen> createState() => _NotificationsFeedScreenState();
}

class _NotificationsFeedScreenState extends State<NotificationsFeedScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final state = SecurityStateService();

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final notifs = state.alerts;
        final filteredNotifs = notifs.where((item) {
          if (_selectedFilter == 'Critical Only') {
            return item['riskLevel'] == RiskLevel.critical || item['riskLevel'] == RiskLevel.high;
          } else if (_selectedFilter == 'System Info') {
            return item['riskLevel'] == RiskLevel.safe || item['riskLevel'] == RiskLevel.medium;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Security Alerts Feed',
            subtitle: 'Live System, App & Network Notifications',
            showBackButton: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.history_edu_rounded),
                tooltip: 'Alert Archive',
                onPressed: () => context.go(RoutePaths.notificationHistory),
              ),
              IconButton(
                icon: const Icon(Icons.filter_alt_rounded),
                tooltip: 'Alert Rules',
                onPressed: () => context.go(RoutePaths.notificationRules),
              ),
              IconButton(
                icon: const Icon(Icons.done_all_rounded),
                tooltip: 'Mark All Read',
                onPressed: () {
                  state.markAllAlertsRead();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All notifications marked as read!')),
                  );
                },
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Critical Only', 'System Info'].map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedFilter = filter);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Alerts Feed (${filteredNotifs.length})',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      '${state.unreadAlertsCount} Unread',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: filteredNotifs.isEmpty
                      ? const CustomEmptyStateWidget(
                          title: 'No Matching Alerts',
                          description: 'All alerts in this category have been resolved or archived.',
                          icon: Icons.notifications_none_rounded,
                        )
                      : ListView.separated(
                          itemCount: filteredNotifs.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = filteredNotifs[index];
                            final isRead = item['isRead'] as bool? ?? false;
                            final RiskLevel risk = item['riskLevel'] as RiskLevel? ?? RiskLevel.safe;

                            Color accentColor;
                            switch (risk) {
                              case RiskLevel.critical:
                                accentColor = AppColors.riskCritical;
                                break;
                              case RiskLevel.high:
                                accentColor = AppColors.riskHigh;
                                break;
                              case RiskLevel.medium:
                                accentColor = AppColors.riskMedium;
                                break;
                              case RiskLevel.safe:
                                accentColor = AppColors.riskSafe;
                                break;
                            }

                            return CustomCard(
                              padding: const EdgeInsets.all(14),
                              borderGradient:
                                  !isRead && risk == RiskLevel.critical ? AppColors.criticalGradient : null,
                              child: InkWell(
                                onTap: () {
                                  state.markAlertRead(item['id'] as String);
                                  context.go(RoutePaths.notificationDetail, extra: item);
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor: accentColor.withAlpha(30),
                                          child: Icon(
                                            item['icon'] as IconData? ?? Icons.notifications_rounded,
                                            size: 18,
                                            color: accentColor,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item['title'] as String,
                                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                      fontWeight:
                                                          !isRead ? FontWeight.bold : FontWeight.normal,
                                                    ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${item['category']} • ${item['time']}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(fontSize: 10, color: Colors.grey),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!isRead)
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item['body'] as String,
                                      style: Theme.of(context).textTheme.bodySmall,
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
      },
    );
  }
}

class NotificationDetailScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;
  final Map<String, dynamic>? alertData;

  const NotificationDetailScreen({
    super.key,
    this.onToggleTheme,
    this.currentThemeMode,
    this.alertData,
  });

  @override
  Widget build(BuildContext context) {
    final state = SecurityStateService();
    final item = alertData ?? (state.alerts.isNotEmpty ? state.alerts.first : null);

    if (item == null) {
      return Scaffold(
        appBar: CustomAppBar(
          title: 'Alert Deep-Dive',
          showBackButton: true,
          onBackPressed: () => context.go(RoutePaths.notifications),
        ),
        body: const CustomEmptyStateWidget(
          title: 'No Alert Selected',
          description: 'Select any alert from the notifications feed to inspect remediation steps.',
          icon: Icons.notifications_none_rounded,
        ),
      );
    }

    final RiskLevel risk = item['riskLevel'] as RiskLevel? ?? RiskLevel.medium;
    final String category = item['category'] as String? ?? 'Security Alert';
    final InstalledAppModel? app = item['app'] as InstalledAppModel?;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Critical Alert Deep-Dive',
        subtitle: category,
        showBackButton: true,
        onBackPressed: () => context.go(RoutePaths.notifications),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomCard(
              borderGradient: risk == RiskLevel.critical ? AppColors.criticalGradient : AppColors.primaryGradient,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      RiskBadge(level: risk, size: RiskBadgeSize.medium),
                      const Spacer(),
                      Text(item['time'] as String? ?? 'Recent',
                          style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item['title'] as String? ?? 'Security Event',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['body'] as String? ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Recommended Remediation',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  SizedBox(height: 8),
                  Text('1. Inspect the flagged package or network endpoint.',
                      style: TextStyle(fontSize: 12)),
                  SizedBox(height: 4),
                  Text('2. Revoke sensitive SMS/Camera/Mic permissions or isolate in Quarantine.',
                      style: TextStyle(fontSize: 12)),
                  SizedBox(height: 4),
                  Text('3. Re-run Deep System & Network Scan to verify remediation.',
                      style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (category.toLowerCase().contains('network'))
              CustomButton(
                text: 'Open Network Shield Monitor',
                variant: CustomButtonVariant.primary,
                icon: const Icon(Icons.wifi_password_rounded),
                onPressed: () => context.go(RoutePaths.networkSecurity),
              )
            else if (app != null)
              CustomButton(
                text: 'Inspect ${app.name}',
                variant: CustomButtonVariant.primary,
                icon: const Icon(Icons.find_in_page_rounded),
                onPressed: () => context.go(RoutePaths.appDetails, extra: app),
              )
            else
              CustomButton(
                text: 'Inspect Installed Apps',
                variant: CustomButtonVariant.primary,
                icon: const Icon(Icons.apps_rounded),
                onPressed: () => context.go(RoutePaths.apps),
              ),
            const SizedBox(height: 10),
            CustomButton(
              text: 'Archive & Dismiss Alert',
              variant: CustomButtonVariant.outline,
              icon: const Icon(Icons.archive_rounded),
              onPressed: () {
                state.archiveAlert(item['id'] as String);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alert moved to archive.')),
                );
                context.go(RoutePaths.notifications);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationHistoryScreen extends StatefulWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const NotificationHistoryScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  State<NotificationHistoryScreen> createState() => _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState extends State<NotificationHistoryScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final state = SecurityStateService();

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final combined = [...state.archivedAlerts, ...state.alerts].where((item) {
          final q = _search.toLowerCase().trim();
          if (q.isEmpty) return true;
          return (item['title'] as String).toLowerCase().contains(q) ||
              (item['body'] as String).toLowerCase().contains(q) ||
              (item['category'] as String).toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Alert Archive & History',
            subtitle: '${combined.length} Historical Security Events',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.notifications),
            actions: [
              if (state.archivedAlerts.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded),
                  tooltip: 'Clear Archive',
                  onPressed: state.clearArchivedAlerts,
                ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Search alert history...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: combined.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = combined[index];
                    return CustomCard(
                      padding: const EdgeInsets.all(12),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: RiskBadge(
                          level: item['riskLevel'] as RiskLevel? ?? RiskLevel.safe,
                          size: RiskBadgeSize.small,
                        ),
                        title: Text(item['title'] as String,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('${item['category']} • ${item['body']}',
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                        onTap: () => context.go(RoutePaths.notificationDetail, extra: item),
                      ),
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

class NotificationRulesScreen extends StatelessWidget {
  final VoidCallback? onToggleTheme;
  final ThemeMode? currentThemeMode;

  const NotificationRulesScreen({super.key, this.onToggleTheme, this.currentThemeMode});

  @override
  Widget build(BuildContext context) {
    final state = SecurityStateService();

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          appBar: CustomAppBar(
            title: 'Alert Filter & Rules',
            subtitle: 'Severity Thresholds & Alert Suppression',
            showBackButton: true,
            onBackPressed: () => context.go(RoutePaths.notifications),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Minimum Alert Severity',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ['Low / All', 'Medium', 'High', 'Critical Only'].map((sev) {
                    return ChoiceChip(
                      label: Text(sev),
                      selected: state.minimumAlertSeverity == sev,
                      onSelected: (sel) {
                        if (sel) state.updateSettings(() => state.minimumAlertSeverity = sev);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                CustomCard(
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Mute Routine Safe/Info Alerts',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: const Text('Hide signature sync & clean scan notifications',
                            style: TextStyle(fontSize: 11)),
                        value: state.muteSafeInfoAlerts,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) => state.updateSettings(() => state.muteSafeInfoAlerts = val),
                      ),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Alert on Background Camera/Mic Access',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: const Text('Notify immediately when background sensors trigger',
                            style: TextStyle(fontSize: 11)),
                        value: state.backgroundMicCameraAlert,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) =>
                            state.updateSettings(() => state.backgroundMicCameraAlert = val),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
