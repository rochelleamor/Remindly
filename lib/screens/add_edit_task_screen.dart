import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_switch.dart';

class AddEditTaskScreen extends StatefulWidget {
  const AddEditTaskScreen({
    super.key,
    required this.appState,
    this.existingTask,
  });

  final AppState appState;
  final SchoolTask? existingTask;

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late String _selectedSubject;
  late DateTime _dueDate;
  late TimeOfDay _dueTime;
  late TaskPriority _priority;
  late bool _reminderEnabled;

  @override
  void initState() {
    super.initState();
    final task = widget.existingTask;
    _titleCtrl = TextEditingController(
      text: task?.title ?? '',
    );
    _descCtrl = TextEditingController(
      text: task?.description ?? '',
    );
    _selectedSubject = task?.subjectCode ??
        (widget.appState.subjects.isNotEmpty
            ? widget.appState.subjects.first.code
            : 'GENERAL');
    _dueDate = task?.dueDate ?? DateTime(2026, 12, 8);
    if (task != null) {
      final parts = task.dueTime.split(':');
      _dueTime = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 23,
        minute: int.tryParse(parts.length > 1 ? parts[1] : '59') ?? 59,
      );
    } else {
      _dueTime = const TimeOfDay(hour: 23, minute: 59);
    }
    _priority = task?.priority ?? TaskPriority.medium;
    _reminderEnabled = task?.reminderEnabled ?? true;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  String _formatTime24(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatDueLabel(DateTime d, TimeOfDay t) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final wd = weekdays[d.weekday - 1];
    final mo = months[d.month - 1];
    final hour12 = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final min = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$wd, $mo ${d.day} · $hour12:$min $period';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime,
    );
    if (picked != null) {
      setState(() => _dueTime = picked);
    }
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    final isNew = widget.existingTask == null;
    final task = SchoolTask(
      id: widget.existingTask?.id ??
          't_${DateTime.now().millisecondsSinceEpoch}',
      subjectCode: _selectedSubject,
      title: title,
      description: _descCtrl.text.trim(),
      dueDate: _dueDate,
      dueTime: _formatTime24(_dueTime),
      dueLabel: _formatDueLabel(_dueDate, _dueTime),
      priority: _priority,
      isDone: widget.existingTask?.isDone ?? false,
      reminderEnabled: _reminderEnabled,
    );

    widget.appState.saveTask(task, isNew: isNew);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTask != null;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.gutterLg,
                      AppSpacing.pageMargin,
                      AppSpacing.gutterLg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _CircleIconButton(
                              icon: Icons.arrow_back,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            Text(
                              isEditing ? 'Edit Schoolwork' : 'Add Schoolwork',
                              style: AppTextStyles.titleLg,
                            ),
                            _CircleIconButton(
                              icon: Icons.close,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.gutterLg),

                        // Task Title
                        Text('Task Title', style: AppTextStyles.labelMd),
                        const SizedBox(height: AppSpacing.gutterSm),
                        TextField(
                          controller: _titleCtrl,
                          style: AppTextStyles.bodyMd,
                          decoration: _fieldDecoration(
                            hintText: 'e.g., Lab Report 4 or Midterm Review',
                          ),
                        ),

                        const SizedBox(height: AppSpacing.gutterMd),

                        // Description
                        Text('Description', style: AppTextStyles.labelMd),
                        const SizedBox(height: AppSpacing.gutterSm),
                        TextField(
                          controller: _descCtrl,
                          maxLines: 3,
                          style: AppTextStyles.bodyMd,
                          decoration: _fieldDecoration(
                            hintText:
                                'Notes, rubric requirements, or submission portal...',
                          ),
                        ),

                        const SizedBox(height: AppSpacing.gutterMd),

                        // Subject Selector Dropdown
                        Text('Subject', style: AppTextStyles.labelMd),
                        const SizedBox(height: AppSpacing.gutterSm),
                        Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutterMd,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.menu_book_outlined,
                                size: 20,
                                color: AppColors.onPrimaryContainer,
                              ),
                              const SizedBox(width: AppSpacing.gutter12),
                              Expanded(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedSubject,
                                    isExpanded: true,
                                    dropdownColor:
                                        AppColors.surfaceContainerHigh,
                                    style: AppTextStyles.bodyMd,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                    items: widget.appState.subjects.isEmpty
                                        ? [
                                            const DropdownMenuItem<String>(
                                              value: 'GENERAL',
                                              child: Text('GENERAL — General'),
                                            ),
                                          ]
                                        : widget.appState.subjects.map((s) {
                                            return DropdownMenuItem<String>(
                                              value: s.code,
                                              child: Text(
                                                '${s.code} — ${s.name}',
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            );
                                          }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _selectedSubject = val);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: AppSpacing.gutterMd),

                        // Date & Time Pickers
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Due Date',
                                      style: AppTextStyles.labelMd),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  _PickerBox(
                                    icon: Icons.calendar_today_outlined,
                                    text: _formatDate(_dueDate),
                                    onTap: _pickDate,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutter12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Due Time',
                                      style: AppTextStyles.labelMd),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  _PickerBox(
                                    icon: Icons.schedule,
                                    text: _formatTime24(_dueTime),
                                    onTap: _pickTime,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.gutterMd),

                        // Priority Selector
                        Text('Priority', style: AppTextStyles.labelMd),
                        const SizedBox(height: AppSpacing.gutterSm),
                        Row(
                          children: [
                            Expanded(
                              child: _PriorityButton(
                                label: 'Low',
                                active: _priority == TaskPriority.low,
                                activeBg: AppColors.secondaryContainer,
                                activeBorder: AppColors.softTeal,
                                activeFg: AppColors.onSecondaryContainer,
                                onTap: () => setState(
                                    () => _priority = TaskPriority.low),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Expanded(
                              child: _PriorityButton(
                                label: 'Medium',
                                active: _priority == TaskPriority.medium,
                                activeBg: AppColors.tertiaryContainer,
                                activeBorder: AppColors.warmAmber,
                                activeFg: AppColors.onTertiaryContainer,
                                onTap: () => setState(
                                    () => _priority = TaskPriority.medium),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Expanded(
                              child: _PriorityButton(
                                label: 'High',
                                active: _priority == TaskPriority.high,
                                activeBg: AppColors.errorContainer,
                                activeBorder: AppColors.error,
                                activeFg: AppColors.onErrorContainer,
                                onTap: () => setState(
                                    () => _priority = TaskPriority.high),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.gutterMd),

                        // Reminder Toggle Card
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.gutterMd),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            border: Border.all(color: AppColors.outline),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.md),
                                ),
                                child: const Icon(
                                  Icons.notifications_active_outlined,
                                  size: 20,
                                  color: AppColors.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.gutter12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Deadline Reminder',
                                      style: AppTextStyles.titleMd,
                                    ),
                                    const SizedBox(height: AppSpacing.gutterXs),
                                    Text(
                                      'Push alert 2 hours before due time',
                                      style: AppTextStyles.bodySm,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.gutterMd),
                              AppSwitch(
                                value: _reminderEnabled,
                                onChanged: () => setState(() =>
                                    _reminderEnabled = !_reminderEnabled),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Footer Save & Delete CTAs
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.gutterSm,
                    AppSpacing.pageMargin,
                    AppSpacing.gutterLg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadii.lg),
                            ),
                          ),
                          icon: const Icon(Icons.check, size: 20),
                          label: Text(
                            'Save Task',
                            style: AppTextStyles.labelLg.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      if (isEditing) ...[
                        const SizedBox(height: AppSpacing.gutter12),
                        SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              widget.appState
                                  .deleteTask(widget.existingTask!.id);
                              Navigator.of(context).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.surfaceContainer,
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: AppColors.outline),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadii.lg),
                              ),
                            ),
                            icon: const Icon(Icons.delete_outline, size: 20),
                            label: Text(
                              'Delete Task',
                              style: AppTextStyles.labelLg.copyWith(
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({required String hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle:
          AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
      filled: true,
      fillColor: AppColors.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutter12,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.electricIndigo),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outline),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: AppColors.onSurface),
      ),
    );
  }
}

class _PickerBox extends StatelessWidget {
  const _PickerBox({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
              const SizedBox(width: AppSpacing.gutterSm),
              Text(text, style: AppTextStyles.bodyMd),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityButton extends StatelessWidget {
  const _PriorityButton({
    required this.label,
    required this.active,
    required this.activeBg,
    required this.activeBorder,
    required this.activeFg,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color activeBg;
  final Color activeBorder;
  final Color activeFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? activeBg : AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(
              color: active ? activeBorder : AppColors.outline,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              color: active ? activeFg : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
