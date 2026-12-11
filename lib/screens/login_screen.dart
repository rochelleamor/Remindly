import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.appState,
    required this.onAuthenticated,
  });

  final AppState appState;
  final VoidCallback onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;

  @override
  void initState() {
    super.initState();
    _firstNameCtrl = TextEditingController();
    _lastNameCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _passwordCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _setRegisterMode(bool register) {
    setState(() {
      _isRegister = register;
      _errorMessage = null;
    });
  }

  Future<void> _submit() async {
    final first = _firstNameCtrl.text.trim();
    final last = _lastNameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Please enter your email and password.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_isRegister) {
        await widget.appState.createAccount(
          first: first,
          last: last,
          mail: email,
          password: password,
        );
      } else {
        await widget.appState.signIn(
          mail: email,
          password: password,
        );
      }
      widget.onAuthenticated();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.message ?? e.code);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.gutterLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.gutterSm),
                  // Top Brand Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(AppRadii.md),
                                border: Border.all(color: AppColors.outline),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                'assets/images/logo.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Flexible(
                              child: Text(
                                'Remindly',
                                style: AppTextStyles.titleMd,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.gutterSm,
                          vertical: AppSpacing.gutterXs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(AppRadii.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.notifications_active_outlined,
                              size: 14,
                              color: AppColors.onSecondaryContainer,
                            ),
                            const SizedBox(width: AppSpacing.gutterXs),
                            Text(
                              widget.appState.termLabel,
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.onSecondaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.gutter12),

                  // Hero Banner Image
                  Container(
                    height: 144,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      border: Border.all(color: AppColors.outline),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      'assets/images/login_hero.jpg',
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.gutter12),

                  // Headline & Subtitle
                  Text(
                    'Stay ahead of every deadline',
                    style: AppTextStyles.headlineLgMobile,
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text(
                    'Sign in or set up your student profile to sync coursework, lab reports, and exam reminders.',
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.gutterLg),

                  // Segmented Account Mode Switcher
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.gutterXs),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ModeTabButton(
                            label: 'Sign In',
                            selected: !_isRegister,
                            onTap: () => _setRegisterMode(false),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutterXs),
                        Expanded(
                          child: _ModeTabButton(
                            label: 'Create Student Account',
                            selected: _isRegister,
                            onTap: () => _setRegisterMode(true),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.gutterLg),

                  // Name Fields (Create Student Account only)
                  if (_isRegister) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _LabeledInput(
                            label: 'First Name',
                            controller: _firstNameCtrl,
                            hintText: 'Enter first name',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutter12),
                        Expanded(
                          child: _LabeledInput(
                            label: 'Last Name',
                            controller: _lastNameCtrl,
                            hintText: 'Enter last name',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gutterMd),
                  ],

                  // Email Field
                  _LabeledInput(
                    label: 'Gmail or University Email',
                    controller: _emailCtrl,
                    hintText: 'you@gmail.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.mail_outline,
                  ),

                  const SizedBox(height: AppSpacing.gutterMd),

                  // Password Field
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Password', style: AppTextStyles.labelMd),
                          GestureDetector(
                            onTap: () async {
                              final email = _emailCtrl.text.trim();
                              if (email.isEmpty) {
                                setState(() => _errorMessage =
                                    'Enter your email first to reset password.');
                                return;
                              }
                              final messenger = ScaffoldMessenger.of(context);
                              try {
                                await widget.appState.sendPasswordReset(email);
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Password reset link sent to $email',
                                    ),
                                    backgroundColor:
                                        AppColors.surfaceContainerHigh,
                                  ),
                                );
                              } on FirebaseAuthException catch (e) {
                                if (mounted) {
                                  setState(
                                      () => _errorMessage = e.message ?? e.code);
                                }
                              }
                            },
                            child: Text(
                              'Forgot password?',
                              style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextField(
                        controller: _passwordCtrl,
                        obscureText: _obscurePassword,
                        style: AppTextStyles.bodyMd,
                        decoration: _inputDecoration(
                          hintText: 'Enter your password',
                          prefixIcon: Icons.lock_outline,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.gutterMd),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.gutter12),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(color: AppColors.error),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.onErrorContainer,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.gutterLg),

                  // Primary CTA
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        disabledBackgroundColor:
                            AppColors.primary.withValues(alpha: 0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.onPrimary,
                              ),
                            )
                          : Text(
                              _isRegister ? 'Create Student Account' : 'Sign In',
                              style: AppTextStyles.labelLg.copyWith(
                                color: AppColors.onPrimary,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.gutter12),

                  // Secondary CTA
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => _setRegisterMode(!_isRegister),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.surfaceContainer,
                        foregroundColor: AppColors.onSurface,
                        side: const BorderSide(color: AppColors.outline),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                        ),
                      ),
                      child: Text(
                        _isRegister
                            ? 'Already have an account? Sign In'
                            : 'Create Student Account',
                        style: AppTextStyles.labelLg,
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.gutterLg),

                  // Footer
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.gutterSm,
                      bottom: AppSpacing.gutterXs,
                    ),
                    child: Text(
                      'Synced across iOS & Android · Smart deadline alerts',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySm,
                    ),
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

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelMd.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledInput extends StatelessWidget {
  const _LabeledInput({
    required this.label,
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.prefixIcon,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMd),
        const SizedBox(height: AppSpacing.gutterSm),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: AppTextStyles.bodyMd,
          decoration: _inputDecoration(
            hintText: hintText,
            prefixIcon: prefixIcon,
          ),
        ),
      ],
    );
  }
}

InputDecoration _inputDecoration({
  required String hintText,
  IconData? prefixIcon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
    filled: true,
    fillColor: AppColors.surfaceContainer,
    contentPadding: EdgeInsets.symmetric(
      horizontal: prefixIcon != null ? 12 : AppSpacing.gutterMd,
      vertical: 14,
    ),
    prefixIcon: prefixIcon != null
        ? Icon(prefixIcon, size: 20, color: AppColors.onSurfaceVariant)
        : null,
    suffixIcon: suffixIcon,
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
