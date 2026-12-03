import 'dart:async';

import 'package:buildflow/app/l10n/failure_messages.dart';
import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/routes.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/error/failures.dart';
import 'package:buildflow/core/utils/validators.dart';
import 'package:buildflow/core/widgets/app_logo.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/core/widgets/bf_text_field.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// How long a new code can't be asked for: the hosted project sends a
/// reset email to one address at most once a minute.
const resetCodeResendDelay = Duration(seconds: 60);

/// «Забыли пароль?» — the email first, then the code from the email and a
/// new password. On success the user is signed in and the router opens the
/// home screen of the role. Only this screen's own failures are shown, not
/// the failed sign-in that likely brought the user here.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  bool _obscurePassword = true;
  Failure? _failure;
  Timer? _cooldown;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _cooldown?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _sendCode({bool validate = true}) async {
    if (_busy) return;
    if (validate && !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final result = await ref
        .read(authProvider.notifier)
        .requestPasswordReset(_emailController.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      result.when(
        success: (_) {
          _codeSent = true;
          _codeController.clear();
          _startCooldown();
        },
        failure: (failure) => _failure = failure,
      );
    });
  }

  void _startCooldown() {
    _cooldown?.cancel();
    _secondsLeft = resetCodeResendDelay.inSeconds;
    _cooldown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final result = await ref.read(authProvider.notifier).resetPassword(
          email: _emailController.text,
          code: _codeController.text,
          newPassword: _passwordController.text,
        );
    if (!mounted) return;
    // Success: signed in, the router leaves this screen.
    setState(() {
      _busy = false;
      _failure = result.isFailure ? result.failure : null;
    });
  }

  void _changeEmail() {
    _cooldown?.cancel();
    setState(() {
      _codeSent = false;
      _secondsLeft = 0;
      _failure = null;
      _codeController.clear();
      _passwordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.screenPadding,
              vertical: AppTheme.spacing24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: AppLogo(),
                    ),
                    const SizedBox(height: AppTheme.spacing24),
                    Text(l10n.resetTitle, style: theme.textTheme.headlineLarge),
                    const SizedBox(height: AppTheme.spacing8),
                    Text(
                      _codeSent
                          ? l10n.resetCodeSent(_emailController.text.trim())
                          : l10n.resetSubtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: t.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacing32),
                    if (!_codeSent)
                      BfTextField(
                        label: l10n.email,
                        hint: l10n.emailHint,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        prefixIcon: Icons.email_outlined,
                        onFieldSubmitted: (_) => _sendCode(),
                        validator: (v) => Validators.email(
                          v,
                          requiredMsg: l10n.validationEmailRequired,
                          invalidMsg: l10n.validationEmailInvalid,
                        ),
                      )
                    else ...[
                      BfTextField(
                        label: l10n.resetCode,
                        hint: l10n.resetCodeHint,
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Icons.pin_outlined,
                        validator: (v) => Validators.resetCode(
                          v,
                          requiredMsg: l10n.validationResetCodeRequired,
                          invalidMsg: l10n.validationResetCodeInvalid,
                        ),
                      ),
                      const SizedBox(height: AppTheme.spacing16),
                      BfTextField(
                        label: l10n.newPassword,
                        hint: l10n.passwordHint,
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        prefixIcon: Icons.lock_outlined,
                        onFieldSubmitted: (_) => _save(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        validator: (v) => Validators.password(
                          v,
                          requiredMsg: l10n.validationPasswordRequired,
                          shortMsg: l10n.validationPasswordShort,
                        ),
                      ),
                    ],
                    if (_failure case final failure?) ...[
                      const SizedBox(height: AppTheme.spacing12),
                      Text(
                        l10n.failureMessage(failure),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: t.danger.fg,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: AppTheme.spacing24),
                    if (!_codeSent)
                      BfButton(
                        label: l10n.sendResetCode,
                        onPressed: _sendCode,
                        isLoading: _busy,
                        icon: Icons.mail_outline_rounded,
                      )
                    else ...[
                      BfButton(
                        label: l10n.savePasswordButton,
                        onPressed: _save,
                        isLoading: _busy,
                        icon: Icons.lock_reset_rounded,
                      ),
                      const SizedBox(height: AppTheme.spacing8),
                      TextButton(
                        onPressed: _secondsLeft > 0 || _busy
                            ? null
                            : () => _sendCode(validate: false),
                        child: Text(
                          _secondsLeft > 0
                              ? l10n.resendResetCodeIn(_secondsLeft)
                              : l10n.resendResetCode,
                        ),
                      ),
                      TextButton(
                        onPressed: _busy ? null : _changeEmail,
                        child: Text(l10n.changeEmail),
                      ),
                    ],
                    const SizedBox(height: AppTheme.spacing8),
                    TextButton(
                      onPressed: () => context.go(Routes.login),
                      child: Text(l10n.backToLogin),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
