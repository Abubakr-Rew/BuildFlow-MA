import 'dart:async';

import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Three pages about the app, shown once per install before the login
/// screen. «Пропустить» and «Начать» mark it as seen; the router then
/// moves on to the login screen by itself.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pageCount = 3;
  static const _pageDuration = Duration(milliseconds: 300);

  final _controller = PageController();
  var _page = 0;

  bool get _isLast => _page == _pageCount - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    unawaited(
      _controller.nextPage(duration: _pageDuration, curve: Curves.easeOutCubic),
    );
  }

  void _finish() {
    unawaited(ref.read(onboardingDoneProvider.notifier).complete());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      (
        Icons.apartment_rounded,
        l10n.onboardingProjectsTitle,
        l10n.onboardingProjectsBody,
      ),
      (
        Icons.photo_camera_rounded,
        l10n.onboardingReportsTitle,
        l10n.onboardingReportsBody,
      ),
      (
        Icons.forum_rounded,
        l10n.onboardingChatTitle,
        l10n.onboardingChatBody,
      ),
    ];
    assert(pages.length == _pageCount, 'update _pageCount');

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Keeps its height on the last page, so the pages don't jump.
            SizedBox(
              height: AppTheme.minTouchTarget,
              child: Align(
                alignment: Alignment.centerRight,
                child: Visibility(
                  visible: !_isLast,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppTheme.spacing8),
                    child: TextButton(
                      onPressed: _finish,
                      child: Text(l10n.onboardingSkip),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (page) => setState(() => _page = page),
                children: [
                  for (final (icon, title, body) in pages)
                    _OnboardingPage(icon: icon, title: title, body: body),
                ],
              ),
            ),
            _PageDots(count: _pageCount, current: _page),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.screenPadding,
                AppTheme.spacing32,
                AppTheme.screenPadding,
                AppTheme.spacing24,
              ),
              child: SizedBox(
                height: AppTheme.primaryActionHeight,
                child: _isLast
                    ? BfButton(
                        key: const ValueKey('onboarding-start'),
                        label: l10n.onboardingStart,
                        onPressed: _finish,
                      )
                    : BfButton(
                        key: const ValueKey('onboarding-next'),
                        label: l10n.next,
                        variant: BfButtonVariant.secondary,
                        onPressed: _next,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Page ──────────────────────────────────────────────────────

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  static const _discSize = 128.0;

  @override
  Widget build(BuildContext context) {
    final t = context.bfTheme;
    final theme = Theme.of(context);
    // Scrolls only when large text doesn't fit; otherwise centered.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.screenPadding),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: _discSize,
                height: _discSize,
                decoration: BoxDecoration(
                  color: t.accentTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: _discSize * 0.5, color: t.accent),
              ),
              const SizedBox(height: AppTheme.spacing32),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineLarge,
              ),
              const SizedBox(height: AppTheme.spacing12),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: t.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Page dots ─────────────────────────────────────────────────

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  static const _dotSize = 8.0;
  static const _activeWidth = 24.0;

  @override
  Widget build(BuildContext context) {
    final t = context.bfTheme;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.onboardingPageLabel(current + 1, count),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing4,
                ),
                width: i == current ? _activeWidth : _dotSize,
                height: _dotSize,
                decoration: ShapeDecoration(
                  color: i == current ? t.accent : t.textTertiary,
                  shape: const StadiumBorder(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
