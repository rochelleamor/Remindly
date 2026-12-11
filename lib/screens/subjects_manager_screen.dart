import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class SubjectsManagerScreen extends StatelessWidget {
  const SubjectsManagerScreen({
    super.key,
    required this.appState,
    required this.onSelectSubject,
  });

  final AppState appState;
  final ValueChanged<String> onSelectSubject;

  Future<void> _showSubjectDialog(
    BuildContext context, {
    SubjectItem? existing,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => _SubjectDialog(
        appState: appState,
        existing: existing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fall Semester 2026',
                    style: AppTextStyles.labelMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    'Subjects',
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
                onPressed: () => _showSubjectDialog(context),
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
                  'Add Subject',
                  style: AppTextStyles.labelMd.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.gutterMd),

        // Subject Cards
        if (appState.subjects.isEmpty)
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
                  Icons.menu_book_outlined,
                  size: 32,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                Text('No subjects yet', style: AppTextStyles.titleMd),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Tap + Add Subject to add your courses for this semester.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySm,
                ),
              ],
            ),
          )
        else
          for (int i = 0; i < appState.subjects.length; i++) ...[
            _SubjectCard(
              subject: appState.subjects[i],
              activeCount:
                  appState.activeTasksForSubject(appState.subjects[i].code),
              onEdit: () =>
                  _showSubjectDialog(context, existing: appState.subjects[i]),
              onDelete: () => appState.deleteSubject(appState.subjects[i].code),
              onTap: () => onSelectSubject(appState.subjects[i].code),
            ),
            if (i < appState.subjects.length - 1)
              const SizedBox(height: AppSpacing.gutter12),
          ],
      ],
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.subject,
    required this.activeCount,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
  });

  final SubjectItem subject;
  final int activeCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (badgeBg, badgeFg, badgeText) = switch (activeCount) {
      0 => (
          AppColors.secondaryContainer,
          AppColors.onSecondaryContainer,
          'All clear',
        ),
      2 => (
          AppColors.errorContainer,
          AppColors.onErrorContainer,
          '$activeCount active',
        ),
      _ => (
          AppColors.tertiaryContainer,
          AppColors.onTertiaryContainer,
          '$activeCount active',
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
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterSm,
                        vertical: AppSpacing.gutterXs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadii.def),
                      ),
                      child: Text(
                        subject.code,
                        style: AppTextStyles.monoMd,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterXs),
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
                          badgeText,
                          style: AppTextStyles.labelSm.copyWith(color: badgeFg),
                        ),
                      ),
                      IconButton(
                        onPressed: onEdit,
                        tooltip: 'Edit subject',
                        constraints: const BoxConstraints(
                          minWidth: 26,
                          minHeight: 26,
                        ),
                        padding: EdgeInsets.zero,
                        iconSize: 18,
                        color: AppColors.onSurfaceVariant,
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        onPressed: onDelete,
                        tooltip: 'Delete subject',
                        constraints: const BoxConstraints(
                          minWidth: 26,
                          minHeight: 26,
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
              const SizedBox(height: AppSpacing.gutter12),
              Text(
                subject.name,
                style: AppTextStyles.titleMd.copyWith(
                  color: AppColors.onSurfaceContainer,
                ),
              ),
              const SizedBox(height: AppSpacing.gutterXs),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 16,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.gutterXs),
                  Text(subject.instructor, style: AppTextStyles.bodySm),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectDialog extends StatefulWidget {
  const _SubjectDialog({
    required this.appState,
    this.existing,
  });

  final AppState appState;
  final SubjectItem? existing;

  @override
  State<_SubjectDialog> createState() => _SubjectDialogState();
}

class _SubjectDialogState extends State<_SubjectDialog> {
  late final TextEditingController _codeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _instCtrl;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.existing?.code ?? '');
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _instCtrl = TextEditingController(text: widget.existing?.instructor ?? '');
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _instCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return AlertDialog(
      backgroundColor: AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        side: const BorderSide(color: AppColors.outline),
      ),
      title: Text(
        isEditing ? 'Edit Subject' : 'Add Subject',
        style: AppTextStyles.titleLg,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _codeCtrl,
            style: AppTextStyles.bodyMd,
            decoration: const InputDecoration(
              labelText: 'Course Code (e.g., BIO101)',
            ),
          ),
          const SizedBox(height: AppSpacing.gutter12),
          TextField(
            controller: _nameCtrl,
            style: AppTextStyles.bodyMd,
            decoration: const InputDecoration(
              labelText: 'Subject Name',
            ),
          ),
          const SizedBox(height: AppSpacing.gutter12),
          TextField(
            controller: _instCtrl,
            style: AppTextStyles.bodyMd,
            decoration: const InputDecoration(
              labelText: 'Instructor',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
          ),
          onPressed: () {
            final code = _codeCtrl.text.trim().toUpperCase();
            final name = _nameCtrl.text.trim();
            final inst = _instCtrl.text.trim();
            if (code.isNotEmpty && name.isNotEmpty) {
              final item = SubjectItem(
                code: code,
                name: name,
                instructor: inst.isEmpty ? 'TBA' : inst,
              );
              if (isEditing) {
                widget.appState.updateSubject(
                  originalCode: widget.existing!.code,
                  updated: item,
                );
              } else {
                widget.appState.addSubject(item);
              }
            }
            Navigator.of(context).pop();
          },
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
