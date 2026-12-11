import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FloatingNavDock extends StatelessWidget {
  const FloatingNavDock({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static const _items = [
    (
      label: 'Today',
      icon: Icons.today_outlined,
      activeIcon: Icons.today,
    ),
    (
      label: 'Subjects',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book,
    ),
    (
      label: 'Deadlines',
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month,
    ),
    (
      label: 'Profile',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 358),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.gutterSm),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadii.xxl),
              border: Border.all(color: AppColors.outline),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final isActive = index == currentIndex;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: index == 0 ? 0 : 2,
                      right: index == _items.length - 1 ? 0 : 2,
                    ),
                    child: Material(
                      color: isActive
                          ? AppColors.primaryContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        onTap: () => onSelect(index),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isActive ? item.activeIcon : item.icon,
                                size: 22,
                                color: isActive
                                    ? AppColors.onPrimaryContainer
                                    : AppColors.onSurfaceVariant,
                              ),
                              const SizedBox(height: AppSpacing.gutterXs),
                              Text(
                                item.label,
                                style: AppTextStyles.labelSm.copyWith(
                                  color: isActive
                                      ? AppColors.onPrimaryContainer
                                      : AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
