import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/floating_nav_dock.dart';
import 'add_edit_task_screen.dart';
import 'deadlines_screen.dart';
import 'profile_screen.dart';
import 'subjects_manager_screen.dart';
import 'today_dashboard_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.appState,
    required this.onSignOut,
  });

  final AppState appState;
  final VoidCallback onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  void _openAddEditTask([SchoolTask? task]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditTaskScreen(
          appState: widget.appState,
          existingTask: task,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: ListenableBuilder(
              listenable: widget.appState,
              builder: (context, _) {
                return Stack(
                  children: [
                    IndexedStack(
                      index: _currentIndex,
                      children: [
                        TodayDashboardScreen(
                          appState: widget.appState,
                          onAddTask: () => _openAddEditTask(),
                          onEditTask: (task) => _openAddEditTask(task),
                        ),
                        SubjectsManagerScreen(
                          appState: widget.appState,
                          onSelectSubject: (code) {
                            widget.appState.setFilter(code);
                            setState(() => _currentIndex = 0);
                          },
                        ),
                        DeadlinesScreen(
                          appState: widget.appState,
                          onAddTask: () => _openAddEditTask(),
                          onEditTask: (task) => _openAddEditTask(task),
                        ),
                        ProfileScreen(
                          appState: widget.appState,
                          onSignOut: widget.onSignOut,
                        ),
                      ],
                    ),
                    FloatingNavDock(
                      currentIndex: _currentIndex,
                      onSelect: (index) => setState(() => _currentIndex = index),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
