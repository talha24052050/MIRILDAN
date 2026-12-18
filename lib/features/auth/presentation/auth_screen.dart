import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/router/app_router.dart';
import '../../../data/repositories/preferences_repository.dart';
import '../providers/auth_providers.dart';
import '../../../core/theme/app_palette.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _markOnboardingCompleted() async {
    final repo = PreferencesRepository();
    final prefs = await repo.get();
    await repo.save(prefs.copyWith(onboardingCompleted: true));
  }

  Future<void> _signInWithGoogle() async {
    await ref.read(authProvider.notifier).signInWithGoogle();
    if (!mounted) return;
    final authState = ref.read(authProvider);
    if (authState is AuthActionSuccess) {
      await _markOnboardingCompleted();
      if (!mounted) return;
      context.go(AppRoutes.galaxy);
    }
  }

  Future<void> _submitEmailForm() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) return;

    final notifier = ref.read(authProvider.notifier);
    if (_isLogin) {
      await notifier.signInWithEmail(email, password);
    } else {
      await notifier.createAccount(email, password);
    }
    if (!mounted) return;
    final authState = ref.read(authProvider);
    if (authState is AuthActionSuccess) {
      await _markOnboardingCompleted();
      if (!mounted) return;
      context.go(AppRoutes.galaxy);
    }
  }

  Future<void> _continueAsGuest() async {
    await _markOnboardingCompleted();
    if (!mounted) return;
    context.go(AppRoutes.galaxy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authProvider);
    final isLoading = authState is AuthActionLoading;
    final errorMessage = authState is AuthActionError
        ? _errorText(l10n, authState.kind)
        : null;

    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: context.palette.onSurface),
          onPressed: isLoading ? null : () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isLogin ? l10n.authSignInTitle : l10n.authCreateAccountTitle,
              style: AppTextStyles.headlineLarge.copyWith(
                color: context.palette.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            _SocialButton(
              label: l10n.authSignInWithGoogle,
              icon: Icons.g_mobiledata_rounded,
              onPressed: isLoading ? null : _signInWithGoogle,
            ),
            const SizedBox(height: AppSpacing.md),

            Row(
              children: [
                Expanded(child: Divider(color: context.palette.surfaceVariant)),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Text(
                    l10n.authOrDivider,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: context.palette.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: context.palette.surfaceVariant)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              style: AppTextStyles.bodyLarge.copyWith(
                color: context.palette.onSurface,
              ),
              decoration: _inputDecoration(l10n.authEmailHint),
              enabled: !isLoading,
            ),
            const SizedBox(height: AppSpacing.md),

            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submitEmailForm(),
              style: AppTextStyles.bodyLarge.copyWith(
                color: context.palette.onSurface,
              ),
              decoration: _inputDecoration(l10n.authPasswordHint).copyWith(
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: context.palette.onSurfaceVariant,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              enabled: !isLoading,
            ),

            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                errorMessage,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _submitEmailForm,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isLogin ? l10n.authSignIn : l10n.authCreateAccount),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            Center(
              child: TextButton(
                onPressed: isLoading
                    ? null
                    : () => setState(() => _isLogin = !_isLogin),
                child: Text(
                  _isLogin ? l10n.authNoAccount : l10n.authHaveAccount,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: context.palette.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: isLoading ? null : _continueAsGuest,
                child: Text(
                  l10n.onboardingSkip,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: context.palette.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodyLarge.copyWith(
        color: context.palette.onSurfaceVariant,
      ),
      filled: true,
      fillColor: context.palette.surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.all(AppSpacing.md),
    );
  }
}

// ── Sosyal giriş butonu ───────────────────────────────────────────────────────

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: context.palette.onSurface),
        label: Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: context.palette.onSurface,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: context.palette.surfaceVariant),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }
}

String _errorText(AppLocalizations l10n, AuthErrorKind kind) => switch (kind) {
  AuthErrorKind.notConfigured => l10n.authErrorNotConfigured,
  AuthErrorKind.googleAborted => l10n.authErrorGoogleAborted,
  AuthErrorKind.googleFailed => l10n.authErrorGoogleFailed,
  AuthErrorKind.userNotFound => l10n.authErrorUserNotFound,
  AuthErrorKind.wrongPassword => l10n.authErrorWrongPassword,
  AuthErrorKind.emailInUse => l10n.authErrorEmailInUse,
  AuthErrorKind.invalidEmail => l10n.authErrorInvalidEmail,
  AuthErrorKind.weakPassword => l10n.authErrorWeakPassword,
  AuthErrorKind.network => l10n.authErrorNetwork,
  AuthErrorKind.generic => l10n.authErrorGeneric,
};
