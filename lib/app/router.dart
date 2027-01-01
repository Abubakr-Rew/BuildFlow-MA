import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/routes.dart';
import 'package:buildflow/core/photos/lost_capture.dart';
import 'package:buildflow/core/photos/photo_providers.dart';
import 'package:buildflow/core/widgets/bf_bottom_nav.dart';
import 'package:buildflow/features/auth/domain/entities/user.dart';
import 'package:buildflow/features/auth/domain/entities/user_role.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/providers/launch_phase_provider.dart';
import 'package:buildflow/features/auth/presentation/screens/join_screen.dart';
import 'package:buildflow/features/auth/presentation/screens/login_screen.dart';
import 'package:buildflow/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:buildflow/features/auth/presentation/screens/splash_screen.dart';
import 'package:buildflow/features/chat/presentation/providers/chat_provider.dart';
import 'package:buildflow/features/chat/presentation/screens/chat_list_screen.dart';
import 'package:buildflow/features/chat/presentation/screens/chat_screen.dart';
import 'package:buildflow/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:buildflow/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:buildflow/features/profile/presentation/screens/profile_screen.dart';
import 'package:buildflow/features/projects/presentation/screens/project_detail_screen.dart';
import 'package:buildflow/features/projects/presentation/screens/project_list_screen.dart';
import 'package:buildflow/features/reports/presentation/screens/new_report_screen.dart';
import 'package:buildflow/features/reports/presentation/screens/report_detail_screen.dart';
import 'package:buildflow/features/reports/presentation/screens/report_list_screen.dart';
import 'package:buildflow/features/supply/presentation/providers/supply_provider.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_detail_screen.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_list_screen.dart';
import 'package:buildflow/features/team/presentation/screens/people_search_screen.dart';
import 'package:buildflow/features/team/presentation/screens/team_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final _rolePrefixes = [for (final role in UserRole.values) Routes.prefixFor(role)];

/// Where to send the user who is opening [path], or `null` to let them stay.
///
/// Pure function of the auth state, the onboarding flag and the splash hold
/// so it can be unit-tested; the router's `redirect` calls it with the
/// current values.
String? authRedirect(
  AuthState auth,
  String path, {
  required bool onboardingDone,
  required bool holdSplash,
}) {
  final isSplash = path == Routes.splash;

  // Session restore still running, or the splash text still fading in:
  // hold everything on the splash screen.
  if (auth.status == AuthStatus.initial || holdSplash) {
    return isSplash ? null : Routes.splash;
  }

  final user = auth.user;
  final isOnboarding = path == Routes.onboarding;
  final isAuthPage =
      path == Routes.login ||
      path == Routes.join ||
      path == Routes.resetPassword;
  if (user == null) {
    // The first launch shows the onboarding before anything else.
    if (!onboardingDone) return isOnboarding ? null : Routes.onboarding;
    return isAuthPage ? null : Routes.login;
  }
  if (isSplash || isOnboarding || isAuthPage) return Routes.homeFor(user.role);

  // Keep each role inside its own section.
  final ownPrefix = Routes.prefixFor(user.role);
  final isOtherRoleSection =
      _rolePrefixes.any((p) => p != ownPrefix && path.startsWith(p));
  if (isOtherRoleSection) return Routes.homeFor(user.role);

  return null;
}

/// The app router. Built once; auth, onboarding and launch-phase changes
/// re-run [authRedirect] through `refreshListenable` instead of recreating
/// the router.
final routerProvider = Provider<GoRouter>((ref) {
  // Fires only when the session status, the user, the onboarding flag or
  // the splash hold changes, not on isLoading / failure updates.
  final authChanges = _RouterRefresh();
  ref
    ..listen<(AuthStatus, User?)>(
      authProvider.select((s) => (s.status, s.user)),
      (_, __) => authChanges.refresh(),
    )
    ..listen<bool>(onboardingDoneProvider, (_, __) => authChanges.refresh())
    ..listen<bool>(
      launchPhaseProvider.select((p) => p.holdsSplash),
      (_, __) => authChanges.refresh(),
    );

  // The screen the splash leaves for fades in; later the same screens
  // open with their own transitions.
  Duration afterSplash(Duration otherwise) =>
      ref.read(launchPhaseProvider) == LaunchPhase.entering
          ? LaunchPhaseNotifier.entranceDuration
          : otherwise;

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: authChanges,
    routes: [
      // The splash plays its own exit; the screen after it fades in.
      GoRoute(
        path: Routes.splash,
        pageBuilder: (_, state) =>
            NoTransitionPage(key: state.pageKey, child: const SplashScreen()),
      ),
      // The onboarding and the login screen otherwise take over the whole
      // app (logout, a session that ended) in one frame: a fade would show
      // the screen being left, already without its user, through them.
      GoRoute(
        path: Routes.onboarding,
        pageBuilder: (_, state) => _FadePage(
          key: state.pageKey,
          duration: afterSplash(Duration.zero),
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: Routes.login,
        pageBuilder: (_, state) => _FadePage(
          key: state.pageKey,
          duration: afterSplash(Duration.zero),
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: Routes.join,
        builder: (_, __) => const JoinScreen(),
      ),
      GoRoute(
        path: Routes.resetPassword,
        builder: (_, __) => const ResetPasswordScreen(),
      ),

      // Shared detail screens
      GoRoute(
        path: Routes.projectDetail,
        builder: (_, state) =>
            ProjectDetailScreen(projectId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.reportDetail,
        builder: (_, state) =>
            ReportDetailScreen(reportId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.peopleSearch,
        builder: (_, __) => const PeopleSearchScreen(),
      ),
      GoRoute(
        path: Routes.chatDetail,
        builder: (_, state) =>
            ChatScreen(chatId: state.pathParameters['id']!),
      ),

      GoRoute(
        path: Routes.supplyDetail,
        builder: (_, state) =>
            SupplyDetailScreen(requestId: state.pathParameters['id']!),
      ),
      // The director's team, opened from the profile, and the foreman's
      // sent reports, opened from the new report.
      GoRoute(
        path: Routes.ownerTeam,
        builder: (_, __) => const TeamListScreen(),
      ),
      GoRoute(
        path: Routes.foremanReports,
        builder: (_, __) => const ReportListScreen(),
      ),

      // Director shell: Объекты · Снабжение · Чаты · Отчёты · Профиль
      _shell(_ShellRole.owner, afterSplash, [
        (Routes.ownerProjects, const ProjectListScreen()),
        (Routes.ownerSupply, const SupplyListScreen()),
        (Routes.ownerChats, const ChatListScreen()),
        (Routes.ownerReports, const ReportListScreen()),
        (Routes.ownerProfile, const ProfileScreen()),
      ]),

      // Foreman shell: Объекты · Чаты · Отчёт · Снабжение · Профиль
      _shell(_ShellRole.foreman, afterSplash, [
        (Routes.foremanProjects, const ProjectListScreen()),
        (Routes.foremanChats, const ChatListScreen()),
        (Routes.foremanNewReport, const NewReportScreen()),
        (Routes.foremanSupply, const SupplyListScreen()),
        (Routes.foremanProfile, const ProfileScreen()),
      ]),

      // Worker shell: Объекты · Чаты · Отчёты · Профиль
      _shell(_ShellRole.worker, afterSplash, [
        (Routes.workerProjects, const ProjectListScreen()),
        (Routes.workerChats, const ChatListScreen()),
        (Routes.workerReports, const ReportListScreen()),
        (Routes.workerProfile, const ProfileScreen()),
      ]),

      // Office shells: Снабжение · Чаты · Профиль
      _shell(_ShellRole.supplier, afterSplash, [
        (Routes.supplierSupply, const SupplyListScreen()),
        (Routes.supplierChats, const ChatListScreen()),
        (Routes.supplierProfile, const ProfileScreen()),
      ]),
      _shell(_ShellRole.accountant, afterSplash, [
        (Routes.accountantSupply, const SupplyListScreen()),
        (Routes.accountantChats, const ChatListScreen()),
        (Routes.accountantProfile, const ProfileScreen()),
      ]),
    ],
    redirect: (context, state) => authRedirect(
      ref.read(authProvider),
      state.uri.path,
      onboardingDone: ref.read(onboardingDoneProvider),
      holdSplash: ref.read(launchPhaseProvider).holdsSplash,
    ),
  );

  ref.onDispose(() {
    router.dispose();
    authChanges.dispose();
  });
  return router;
});

/// The router's `refreshListenable`: the providers it listens to decide
/// when, it only passes the signal on.
class _RouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}

/// Fades in with a slight zoom over `duration`; a zero duration is a cut.
/// One page type whatever the duration, so a rebuild with another one
/// updates the route instead of replacing it.
class _FadePage extends CustomTransitionPage<void> {
  const _FadePage({
    required LocalKey super.key,
    required Duration duration,
    required super.child,
  }) : super(
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: _fadeIn,
        );

  static final _opacity = CurveTween(curve: Curves.easeOutCubic);
  static final _scale = Tween<double>(begin: 0.98, end: 1)
      .chain(CurveTween(curve: Curves.easeOutCubic));

  static Widget _fadeIn(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return FadeTransition(
      opacity: animation.drive(_opacity),
      child: ScaleTransition(scale: animation.drive(_scale), child: child),
    );
  }
}

/// How long a role's shell takes to fade in after login.
const _shellFadeDuration = Duration(milliseconds: 300);

StatefulShellRoute _shell(
  _ShellRole role,
  Duration Function(Duration otherwise) afterSplash,
  List<(String, Widget)> tabs,
) {
  return StatefulShellRoute.indexedStack(
    pageBuilder: (context, state, shell) => _FadePage(
      key: state.pageKey,
      duration: afterSplash(_shellFadeDuration),
      child: _RoleShell(role: role, shell: shell),
    ),
    branches: [
      for (final (path, screen) in tabs)
        StatefulShellBranch(
          routes: [GoRoute(path: path, builder: (_, __) => screen)],
        ),
    ],
  );
}

// ── Shell scaffold with bottom navigation ─────────────────────

enum _ShellRole { owner, foreman, worker, supplier, accountant }

class _RoleShell extends ConsumerWidget {
  const _RoleShell({required this.role, required this.shell});

  final _ShellRole role;
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    final projects = BfNavItem(
      icon: Icons.construction_outlined,
      selectedIcon: Icons.construction,
      label: l10n.navProjects,
    );
    final reports = BfNavItem(
      icon: Icons.article_outlined,
      selectedIcon: Icons.article,
      label: l10n.navReports,
    );
    final profile = BfNavItem(
      icon: Icons.person_outlined,
      selectedIcon: Icons.person,
      label: l10n.navProfile,
    );
    final chats = BfNavItem(
      icon: Icons.chat_bubble_outline_rounded,
      selectedIcon: Icons.chat_bubble_rounded,
      label: l10n.navChats,
      badgeCount: ref.watch(totalUnreadProvider),
    );
    BfNavItem supply() => BfNavItem(
          icon: Icons.local_shipping_outlined,
          selectedIcon: Icons.local_shipping_rounded,
          label: l10n.navSupply,
          badgeCount: ref.watch(supplyAwaitingProvider).length,
        );

    final destinations = switch (role) {
      _ShellRole.owner => [
          projects,
          supply(),
          chats,
          reports,
          profile,
        ],
      _ShellRole.foreman => [
          projects,
          chats,
          BfNavItem(
            icon: Icons.photo_camera_outlined,
            selectedIcon: Icons.photo_camera_rounded,
            label: l10n.navNewReport,
            prominent: true,
          ),
          supply(),
          profile,
        ],
      _ShellRole.worker => [projects, chats, reports, profile],
      _ShellRole.supplier || _ShellRole.accountant => [
          supply(),
          chats,
          profile,
        ],
    };

    return Scaffold(
      body: _LostCaptureOpener(role: role, child: shell),
      bottomNavigationBar: BfBottomNav(
        selectedIndex: shell.currentIndex,
        onSelected: (i) => shell.goBranch(
          i,
          initialLocation: i == shell.currentIndex,
        ),
        items: destinations,
      ),
    );
  }
}

/// Opens the screen a camera shot was for when the shot came back after
/// Android killed the app under the camera: the chat, or the new report.
/// The screen then takes the shot into its photos.
class _LostCaptureOpener extends ConsumerStatefulWidget {
  const _LostCaptureOpener({required this.role, required this.child});

  final _ShellRole role;
  final Widget child;

  @override
  ConsumerState<_LostCaptureOpener> createState() => _LostCaptureOpenerState();
}

class _LostCaptureOpenerState extends ConsumerState<_LostCaptureOpener> {
  @override
  void initState() {
    super.initState();
    ref.listenManual<LostCapture?>(
      lostCaptureProvider,
      (_, capture) {
        if (capture == null) return;
        // Navigation and provider changes wait for the frame to finish.
        WidgetsBinding.instance.addPostFrameCallback((_) => _open(capture));
      },
      fireImmediately: true,
    );
  }

  void _open(LostCapture capture) {
    if (!mounted || ref.read(lostCaptureProvider) != capture) return;
    final target = capture.target;
    if (target.userId != ref.read(currentUserProvider)?.id) {
      ref.read(lostCaptureProvider.notifier).discard();
      return;
    }
    switch (target.kind) {
      case CaptureKind.chat:
        context.push(Routes.chat(target.id!));
      // The shot waits until its purchase or delivery form is opened.
      case CaptureKind.supply:
        context.push(Routes.supply(target.id!));
      case CaptureKind.report when widget.role == _ShellRole.foreman:
        context.go(Routes.foremanNewReport);
      case CaptureKind.report:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => NewReportScreen(initialProjectId: target.id),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
