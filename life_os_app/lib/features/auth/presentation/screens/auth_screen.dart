import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/data/repositories/repositories.dart';

/// Auth state provider
final authLoadingProvider = StateProvider<bool>((ref) => false);
final authErrorProvider = StateProvider<String?>((ref) => null);

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _showEmailForm = false;
  bool _isSignUp = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    ref.read(authLoadingProvider.notifier).state = true;
    ref.read(authErrorProvider.notifier).state = null;

    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      if (mounted) {
        final user = await ref.read(authRepositoryProvider).getCurrentUser();
        if (user?.onboardingCompleted == true) {
          context.go('/dashboard');
        } else {
          context.go('/onboarding');
        }
      }
    } catch (e) {
      ref.read(authErrorProvider.notifier).state = e.toString();
    } finally {
      ref.read(authLoadingProvider.notifier).state = false;
    }
  }

  Future<void> _signInWithApple() async {
    ref.read(authLoadingProvider.notifier).state = true;
    ref.read(authErrorProvider.notifier).state = null;

    try {
      await ref.read(authRepositoryProvider).signInWithApple();
      if (mounted) {
        final user = await ref.read(authRepositoryProvider).getCurrentUser();
        if (user?.onboardingCompleted == true) {
          context.go('/dashboard');
        } else {
          context.go('/onboarding');
        }
      }
    } catch (e) {
      ref.read(authErrorProvider.notifier).state = e.toString();
    } finally {
      ref.read(authLoadingProvider.notifier).state = false;
    }
  }

  Future<void> _signInWithEmail() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ref.read(authErrorProvider.notifier).state = 'Please fill in all fields';
      return;
    }

    ref.read(authLoadingProvider.notifier).state = true;
    ref.read(authErrorProvider.notifier).state = null;

    try {
      if (_isSignUp) {
        await ref.read(authRepositoryProvider).signUpWithEmail(
              _emailController.text,
              _passwordController.text,
              displayName: _nameController.text.isNotEmpty ? _nameController.text : null,
            );
      } else {
        await ref.read(authRepositoryProvider).signInWithEmail(
              _emailController.text,
              _passwordController.text,
            );
      }

      if (mounted) {
        final user = await ref.read(authRepositoryProvider).getCurrentUser();
        if (user?.onboardingCompleted == true) {
          context.go('/dashboard');
        } else {
          context.go('/onboarding');
        }
      }
    } catch (e) {
      ref.read(authErrorProvider.notifier).state = _parseError(e.toString());
    } finally {
      ref.read(authLoadingProvider.notifier).state = false;
    }
  }

  String _parseError(String error) {
    if (error.contains('user-not-found')) {
      return 'No account found with this email';
    }
    if (error.contains('wrong-password')) {
      return 'Incorrect password';
    }
    if (error.contains('email-already-in-use')) {
      return 'An account already exists with this email';
    }
    if (error.contains('weak-password')) {
      return 'Password is too weak';
    }
    if (error.contains('invalid-email')) {
      return 'Invalid email address';
    }
    return 'Something went wrong. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLoading = ref.watch(authLoadingProvider);
    final error = ref.watch(authErrorProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacing.vGapHuge,
              // Header
              Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppShadows.primaryGlow,
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 40,
                      color: Colors.white,
                    ),
                  )
                      .animate()
                      .scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1, 1),
                        duration: 400.ms,
                        curve: Curves.easeOutCubic,
                      )
                      .fadeIn(duration: 300.ms),
                  AppSpacing.vGapLg,
                  Text(
                    'Welcome to Life OS',
                    style: AppTypography.h2(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                    textAlign: TextAlign.center,
                  )
                      .animate(delay: 100.ms)
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.2, end: 0),
                  AppSpacing.vGapSm,
                  Text(
                    'Take control of your life',
                    style: AppTypography.bodyLarge(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  )
                      .animate(delay: 200.ms)
                      .fadeIn(duration: 300.ms),
                ],
              ),
              AppSpacing.vGapXxxl,

              // Error message
              if (error != null)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: AppSpacing.borderRadiusMd,
                    border: Border.all(
                      color: AppColors.error.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: AppSpacing.iconMd,
                        color: AppColors.error,
                      ),
                      AppSpacing.hGapSm,
                      Expanded(
                        child: Text(
                          error,
                          style: AppTypography.bodySmall(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .shake(duration: 300.ms),

              if (error != null) AppSpacing.vGapLg,

              // Auth buttons
              if (!_showEmailForm) ...[
                // Apple Sign In (iOS only or both platforms)
                if (Platform.isIOS)
                  _SocialButton(
                    label: 'Continue with Apple',
                    icon: Icons.apple,
                    onPressed: isLoading ? null : _signInWithApple,
                    isDark: isDark,
                    isApple: true,
                  )
                      .animate(delay: 300.ms)
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.2, end: 0),

                if (Platform.isIOS) AppSpacing.vGapMd,

                // Google Sign In
                _SocialButton(
                  label: 'Continue with Google',
                  icon: Iconsax.google,
                  onPressed: isLoading ? null : _signInWithGoogle,
                  isDark: isDark,
                )
                    .animate(delay: 400.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.2, end: 0),

                AppSpacing.vGapMd,

                // Email Sign In
                _SocialButton(
                  label: 'Continue with Email',
                  icon: Iconsax.sms,
                  onPressed: isLoading
                      ? null
                      : () => setState(() => _showEmailForm = true),
                  isDark: isDark,
                )
                    .animate(delay: 500.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.2, end: 0),
              ] else ...[
                // Email form
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setState(() => _showEmailForm = false);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceElevated
                                  : AppColors.lightSurfaceElevated,
                              borderRadius: AppSpacing.borderRadiusSm,
                            ),
                            child: Icon(
                              Icons.arrow_back_rounded,
                              size: AppSpacing.iconMd,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ),
                        AppSpacing.hGapMd,
                        Text(
                          _isSignUp ? 'Create Account' : 'Sign In',
                          style: AppTypography.h4(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.vGapXl,
                    if (_isSignUp) ...[
                      AppTextField(
                        label: 'Name',
                        hint: 'Your name',
                        controller: _nameController,
                        prefixIcon: Iconsax.user,
                        textInputAction: TextInputAction.next,
                      ),
                      AppSpacing.vGapMd,
                    ],
                    AppTextField(
                      label: 'Email',
                      hint: 'your@email.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Iconsax.sms,
                      textInputAction: TextInputAction.next,
                    ),
                    AppSpacing.vGapMd,
                    AppTextField(
                      label: 'Password',
                      hint: '••••••••',
                      controller: _passwordController,
                      obscureText: true,
                      prefixIcon: Iconsax.lock,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _signInWithEmail(),
                    ),
                    AppSpacing.vGapXl,
                    AppButton(
                      label: _isSignUp ? 'Create Account' : 'Sign In',
                      onPressed: isLoading ? null : _signInWithEmail,
                      isLoading: isLoading,
                    ),
                    AppSpacing.vGapMd,
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() => _isSignUp = !_isSignUp);
                        },
                        child: Text.rich(
                          TextSpan(
                            text: _isSignUp
                                ? 'Already have an account? '
                                : 'Don\'t have an account? ',
                            style: AppTypography.bodyMedium(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                            children: [
                              TextSpan(
                                text: _isSignUp ? 'Sign In' : 'Sign Up',
                                style: AppTypography.buttonMedium(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )
                    .animate()
                    .fadeIn(duration: 300.ms),
              ],

              AppSpacing.vGapXxxl,

              // Terms
              Text(
                'By continuing, you agree to our Terms of Service and Privacy Policy',
                style: AppTypography.caption(
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.lightTextTertiary,
                ),
                textAlign: TextAlign.center,
              )
                  .animate(delay: 600.ms)
                  .fadeIn(duration: 300.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isDark;
  final bool isApple;

  const _SocialButton({
    required this.label,
    required this.icon,
    this.onPressed,
    required this.isDark,
    this.isApple = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onPressed != null) {
          HapticFeedback.lightImpact();
          onPressed!();
        }
      },
      child: Container(
        height: AppSpacing.buttonHeightLarge,
        decoration: BoxDecoration(
          color: isApple
              ? (isDark ? Colors.white : Colors.black)
              : (isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightSurfaceElevated),
          borderRadius: AppSpacing.borderRadiusMd,
          border: isApple
              ? null
              : Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: AppSpacing.iconLg,
              color: isApple
                  ? (isDark ? Colors.black : Colors.white)
                  : (isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary),
            ),
            AppSpacing.hGapMd,
            Text(
              label,
              style: AppTypography.buttonMedium(
                color: isApple
                    ? (isDark ? Colors.black : Colors.white)
                    : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
