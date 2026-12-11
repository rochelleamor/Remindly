import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class DeadlinesScreen extends StatelessWidget {
  const DeadlinesScreen({
    super.key,
    required this.appState,
    required this.onAddTask,
    required this.onEditTask,
  });

  final AppState appState;
  final VoidCallback onAddTask;
  final ValueChanged<SchoolTask> onEditTask;

  @override
  Widget build(BuildContext context) {
    final upcoming = appState.tasks.where((t) => !t.isDone).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterLg,
        AppSpacing.pageMargin,
        AppSpacing.dockClearance,
      ),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'December 2026',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    'Deadlines',
                    style: AppTextStyles.headlineLgMobile,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: onAddTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterMd,
                    vertical: AppSpacing.gutterSm,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                  ),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: Text(
                  'New Task',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        if (upcoming.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.gutterLg),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 32,
                  color: AppColors.softTeal,
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                Text('All deadlines cleared', style: AppTextStyles.titleMd),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Add a new schoolwork task to track upcoming due dates.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySm,
                ),
              ],
            ),
          )
        else
          for (int i = 0; i < upcoming.length; i++) ...[
            _DeadlineCard(
              task: upcoming[i],
              onDelete: () => appState.deleteTask(upcoming[i].id),
              onTap: () => onEditTask(upcoming[i]),
            ),
            if (i < upcoming.length - 1)
              const SizedBox(height: AppSpacing.gutter12),
          ],
      ],
    );
  }
}

class _DeadlineCard extends StatelessWidget {
  const _DeadlineCard({
    required this.task,
    required this.onDelete,
    required this.onTap,
  });

  final SchoolTask task;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (badgeBg, badgeFg, badgeLabel) = switch (task.priority) {
      TaskPriority.high => (
          AppColors.errorContainer,
          AppColors.onErrorContainer,
          'High',
        ),
      TaskPriority.medium => (
          AppColors.tertiaryContainer,
          AppColors.onTertiaryContainer,
          'Medium',
        ),
      TaskPriority.low => (
          AppColors.secondaryContainer,
          AppColors.onSecondaryContainer,
          'Low',
        ),
    };

    return Material(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterSm,
                      vertical: AppSpacing.gutterXs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadii.def),
                    ),
                    child: Text(task.subjectCode, style: AppTextStyles.monoSm),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterSm,
                          vertical: AppSpacing.gutterXs,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(AppRadii.full),
                        ),
                        child: Text(
                          badgeLabel,
                          style: AppTextStyles.labelSm.copyWith(color: badgeFg),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterXs),
                      IconButton(
                        onPressed: onDelete,
                        tooltip: 'Delete task',
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        padding: EdgeInsets.zero,
                        iconSize: 18,
                        color: AppColors.onSurfaceVariant,
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterSm),
              Text(
                task.title,
                style: AppTextStyles.titleMd.copyWith(
                  color: AppColors.onSurfaceContainer,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterSm),
              Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 16,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.gutterXs),
                  Text(task.dueLabel, style: AppTextStyles.bodySm),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
