import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class TodayDashboardScreen extends StatelessWidget {
  const TodayDashboardScreen({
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
    final tasks = appState.filteredTasks;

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
                  'Sun, Dec 6',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Hi, ${appState.firstName}',
                  style: AppTextStyles.headlineLgMobile,
                ),
              ],
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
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
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('3 upcoming deadline reminders today'),
                          backgroundColor: AppColors.surfaceContainerHigh,
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.notifications_outlined,
                      size: 22,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                if (appState.pendingCount > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      constraints:
                          const BoxConstraints(minWidth: 20, minHeight: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${appState.pendingCount}',
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.gutterMd),

        // Compact Progress Summary Card
        Container(
          padding: const EdgeInsets.all(AppSpacing.gutterMd),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "This Week's Schoolwork",
                          style: AppTextStyles.titleMd,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          '${appState.completedCount} completed · ${appState.pendingCount} pending',
                          style: AppTextStyles.bodySm,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Text(
                    '${appState.progressPercent}%',
                    style: AppTextStyles.titleLg.copyWith(
                      color: AppColors.softTeal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutter12),
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  border: Border.all(color: AppColors.outline),
                ),
                clipBehavior: Clip.antiAlias,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: appState.progressRatio.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.gutterMd),

        // Horizontal Subject Filter Chips
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: 'All',
                isMono: false,
                selected: appState.selectedFilter == 'ALL',
                onTap: () => appState.setFilter('ALL'),
              ),
              for (final subject in appState.subjects) ...[
                const SizedBox(width: AppSpacing.gutterSm),
                _FilterChip(
                  label: subject.code,
                  isMono: true,
                  selected: appState.selectedFilter == subject.code,
                  onTap: () => appState.setFilter(subject.code),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.gutterMd),

        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Today & Upcoming',
                style: AppTextStyles.titleLg,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton.icon(
              onPressed: onAddTask,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.onPrimaryContainer,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterSm),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: Text(
                'New Task',
                style: AppTextStyles.labelMd.copyWith(
                  color: AppColors.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.gutter12),

        // Task Cards
        if (tasks.isEmpty)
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
                  Icons.assignment_outlined,
                  size: 32,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                Text('No schoolwork yet', style: AppTextStyles.titleMd),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Tap + New Task to add your first assignment or exam reminder.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySm,
                ),
              ],
            ),
          )
        else
          for (int i = 0; i < tasks.length; i++) ...[
            _TaskCard(
              task: tasks[i],
              onToggleDone: () => appState.toggleTaskDone(tasks[i].id),
              onDelete: () => appState.deleteTask(tasks[i].id),
              onTap: () => onEditTask(tasks[i]),
            ),
            if (i < tasks.length - 1) const SizedBox(height: AppSpacing.gutter12),
          ],
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isMono,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool isMono;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textStyle = (isMono ? AppTextStyles.monoMd : AppTextStyles.labelMd)
        .copyWith(
      color: selected ? AppColors.onPrimary : AppColors.onSurfaceVariant,
    );

    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.full),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: AppSpacing.gutterXs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.full),
            border: Border.all(
              color: selected ? AppColors.electricIndigo : AppColors.outline,
            ),
          ),
          alignment: Alignment.center,
          child: Text(label, style: textStyle),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onToggleDone,
    required this.onDelete,
    required this.onTap,
  });

  final SchoolTask task;
  final VoidCallback onToggleDone;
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onToggleDone,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  margin: const EdgeInsets.only(top: 2),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: task.isDone ? AppColors.secondary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: task.isDone
                          ? AppColors.secondary
                          : AppColors.outlineVariant,
                      width: 2,
                    ),
                  ),
                  child: task.isDone
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: AppColors.onSecondary,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: AppSpacing.gutter12),
              Expanded(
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
                          child: Text(
                            task.subjectCode,
                            style: AppTextStyles.monoSm,
                          ),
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
                                borderRadius:
                                    BorderRadius.circular(AppRadii.full),
                              ),
                              child: Text(
                                badgeLabel,
                                style:
                                    AppTextStyles.labelSm.copyWith(color: badgeFg),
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
                        color: task.isDone
                            ? AppColors.onSurfaceVariant
                            : AppColors.onSurfaceContainer,
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                        decorationColor: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterSm),
                    Row(
                      children: [
                        Icon(
                          task.isDone
                              ? Icons.check_circle_outline
                              : Icons.schedule,
                          size: 16,
                          color: task.isDone
                              ? AppColors.softTeal
                              : AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.gutterXs),
                        Text(
                          task.isDone ? 'Completed today' : task.dueLabel,
                          style: AppTextStyles.bodySm,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
