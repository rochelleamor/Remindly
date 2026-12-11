import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onCompleted,
    required this.sessionReady,
  });

  final VoidCallback onCompleted;
  final bool sessionReady;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasCompleted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..addListener(() {
        if (mounted) {
          setState(() {});
          _tryFinish();
        }
      });
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sessionReady && !oldWidget.sessionReady) {
      _tryFinish();
    }
  }

  void _tryFinish() {
    if (!_hasCompleted && _controller.value >= 1.0 && widget.sessionReady) {
      _hasCompleted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onCompleted();
      });
    }
  }

  Future<void> _boostProgress() async {
    final next = (_controller.value + 0.25).clamp(0.0, 1.0);
    await _controller.animateTo(
      next,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
    if (!mounted) return;
    if (next < 1.0) {
      await _controller.forward();
    } else {
      _tryFinish();
    }
  }

  void _scrubProgress(double localDx, double maxWidth) {
    if (maxWidth <= 0) return;
    final ratio = (localDx / maxWidth).clamp(0.0, 1.0);
    _controller.value = ratio;
    if (ratio < 1.0) {
      _controller.forward();
    }
    _tryFinish();
  }

  String _statusLabel(double value) {
    if (value < 0.3) return 'Initializing Remindly...';
    if (value < 0.65) return 'Connecting to Firebase...';
    if (value < 0.95) return 'Syncing coursework & reminders...';
    return widget.sessionReady ? 'Ready' : 'Finalizing session...';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _controller.value.clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutterXl,
                vertical: AppSpacing.gutterLg,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: 24),

                  // Center Brand Lockup
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadii.xxl),
                          border: Border.all(
                            color: AppColors.electricIndigo,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 28,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/images/logo.jpg',
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Text(
                        'Remindly',
                        style: AppTextStyles.displayLgMobile,
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        'Smart student reminder & deadline tracker',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),

                  // Interactive Loading Bar Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              _statusLabel(progress),
                              style: AppTextStyles.labelMd.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Text(
                            '$percent%',
                            style: AppTextStyles.monoMd.copyWith(
                              color: AppColors.softTeal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          return GestureDetector(
                            onTapDown: (details) => _scrubProgress(
                              details.localPosition.dx,
                              constraints.maxWidth,
                            ),
                            onHorizontalDragUpdate: (details) => _scrubProgress(
                              details.localPosition.dx,
                              constraints.maxWidth,
                            ),
                            child: Container(
                              height: 16,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainer,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.full),
                                border: Border.all(color: AppColors.outline),
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: progress.clamp(0.04, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          AppColors.electricIndigo,
                                          AppColors.softTeal,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.full,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.gutter12),
                      Center(
                        child: TextButton.icon(
                          onPressed: _boostProgress,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.onPrimaryContainer,
                            minimumSize: const Size(0, 32),
                          ),
                          icon: const Icon(Icons.bolt, size: 16),
                          label: Text(
                            'Tap or drag bar to boost',
                            style: AppTextStyles.labelSm.copyWith(
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
