import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_switch.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.appState,
    required this.onSignOut,
  });

  final AppState appState;
  final VoidCallback onSignOut;

  Future<void> _showEditProfileDialog(BuildContext context) async {
    final firstCtrl = TextEditingController(text: appState.firstName);
    final lastCtrl = TextEditingController(text: appState.lastName);
    final majorCtrl = TextEditingController(text: appState.majorAndYear);

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            side: const BorderSide(color: AppColors.outline),
          ),
          title: Text('Edit Profile', style: AppTextStyles.titleLg),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstCtrl,
                style: AppTextStyles.bodyMd,
                decoration: const InputDecoration(labelText: 'First Name'),
              ),
              const SizedBox(height: AppSpacing.gutter12),
              TextField(
                controller: lastCtrl,
                style: AppTextStyles.bodyMd,
                decoration: const InputDecoration(labelText: 'Last Name'),
              ),
              const SizedBox(height: AppSpacing.gutter12),
              TextField(
                controller: majorCtrl,
                style: AppTextStyles.bodyMd,
                decoration: const InputDecoration(labelText: 'Major & Year'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
              ),
              onPressed: () {
                appState.updateProfile(
                  first: firstCtrl.text.trim().isNotEmpty
                      ? firstCtrl.text.trim()
                      : appState.firstName,
                  last: lastCtrl.text.trim(),
                  mail: appState.email,
                  major: majorCtrl.text.trim().isNotEmpty
                      ? majorCtrl.text.trim()
                      : appState.majorAndYear,
                );
                Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    firstCtrl.dispose();
    lastCtrl.dispose();
    majorCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initial = appState.firstName.isNotEmpty
        ? appState.firstName[0].toUpperCase()
        : 'M';

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterLg,
        AppSpacing.pageMargin,
        AppSpacing.dockClearance,
      ),
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Student Account',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text('Profile', style: AppTextStyles.headlineLgMobile),
              ],
            ),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.outline),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () => _showEditProfileDialog(context),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.gutterMd),

        // Student Identity Card
        Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.electricIndigo),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: AppTextStyles.headlineMd.copyWith(
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${appState.firstName} ${appState.lastName}',
                            style: AppTextStyles.titleLg.copyWith(
                              color: AppColors.onSurfaceContainer,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterSm,
                            vertical: AppSpacing.gutterXs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainer,
                            borderRadius: BorderRadius.circular(AppRadii.full),
                          ),
                          child: Text(
                            appState.termLabel,
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      appState.majorAndYear,
                      style: AppTextStyles.bodySm,
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      appState.email,
                      style: AppTextStyles.monoSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.gutterMd),

        // Semester Overview Metrics
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                value: '${appState.subjects.length}',
                label: 'Subjects',
                valueColor: AppColors.onSurface,
              ),
            ),
            const SizedBox(width: AppSpacing.gutter12),
            Expanded(
              child: _MetricCard(
                value: '${appState.totalCompletedMetric}',
                label: 'Completed',
                valueColor: AppColors.softTeal,
              ),
            ),
            const SizedBox(width: AppSpacing.gutter12),
            Expanded(
              child: _MetricCard(
                value: '${appState.streakDays}d',
                label: 'Streak',
                valueColor: AppColors.warmAmber,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.gutterMd),

        // Reminder Preferences
        Text('Reminder Preferences', style: AppTextStyles.titleMd),
        const SizedBox(height: AppSpacing.gutter12),

        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            children: [
              _PreferenceRow(
                icon: Icons.notifications_active_outlined,
                iconBg: AppColors.primaryContainer,
                iconFg: AppColors.onPrimaryContainer,
                title: 'Deadline Alerts',
                subtitle: 'Notify 2 hours before due time',
                trailing: AppSwitch(
                  value: appState.deadlineAlerts,
                  onChanged: appState.toggleDeadlineAlerts,
                ),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.outline),
              _PreferenceRow(
                icon: Icons.wb_sunny_outlined,
                iconBg: AppColors.tertiaryContainer,
                iconFg: AppColors.onTertiaryContainer,
                title: 'Morning Digest',
                subtitle: 'Daily summary at 8:00 AM',
                trailing: AppSwitch(
                  value: appState.morningDigest,
                  onChanged: appState.toggleMorningDigest,
                ),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.outline),
              _PreferenceRow(
                icon: Icons.cloud_done_outlined,
                iconBg: AppColors.secondaryContainer,
                iconFg: AppColors.onSecondaryContainer,
                title: 'Calendar Sync',
                subtitle: 'iOS & Android cloud backup',
                trailing: Text(
                  'Active',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.softTeal,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.gutterMd),

        // Sign Out Action
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: onSignOut,
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.surfaceContainer,
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
            ),
            icon: const Icon(Icons.logout, size: 20),
            label: Text(
              'Sign Out',
              style: AppTextStyles.labelLg.copyWith(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutter12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.headlineMd.copyWith(color: valueColor),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            label,
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(icon, size: 20, color: iconFg),
          ),
          const SizedBox(width: AppSpacing.gutter12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.titleMd),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(subtitle, style: AppTextStyles.bodySm),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          trailing,
        ],
      ),
    );
  }
}
