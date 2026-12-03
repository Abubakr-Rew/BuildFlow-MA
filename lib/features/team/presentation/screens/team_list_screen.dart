import 'package:buildflow/app/l10n/failure_messages.dart';
import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/routes.dart';
import 'package:buildflow/app/theme/app_text_theme.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/widgets/avatar_initials.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/core/widgets/bf_icon_button.dart';
import 'package:buildflow/core/widgets/empty_state.dart';
import 'package:buildflow/core/widgets/error_state.dart';
import 'package:buildflow/core/widgets/loading_shimmer.dart';
import 'package:buildflow/core/widgets/screen_header.dart';
import 'package:buildflow/features/auth/domain/entities/user_role.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/role_label.dart';
import 'package:buildflow/features/projects/presentation/providers/project_provider.dart';
import 'package:buildflow/features/team/domain/entities/invite_code.dart';
import 'package:buildflow/features/team/domain/entities/member.dart';
import 'package:buildflow/features/team/presentation/providers/team_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Team list screen — members grouped by role, invites and removal.
class TeamListScreen extends ConsumerStatefulWidget {
  const TeamListScreen({super.key});

  @override
  ConsumerState<TeamListScreen> createState() => _TeamListScreenState();
}

class _TeamListScreenState extends ConsumerState<TeamListScreen> {
  /// Members being removed: their cards show progress instead of the menu,
  /// so the removal can't be started twice.
  final Set<String> _removing = {};
  bool _inviting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final members = ref.watch(membersProvider);
    final projects = ref.watch(projectsProvider).valueOrNull ?? const [];
    final currentUserId = ref.watch(currentUserProvider)?.id;

    int projectCount(Member m) => projects
        .where(
          (p) =>
              p.foremanIds.contains(m.userId) || p.workerIds.contains(m.userId),
        )
        .length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        // The director's shell keeps the projects tab, which has a FAB too,
        // alive: two default hero tags break every page transition.
        heroTag: null,
        onPressed: _invite,
        icon: const Icon(Icons.person_add_rounded),
        label: Text(l10n.inviteMember),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              title: l10n.teamTitle,
              actions: [
                BfIconButton(
                  icon: Icons.person_search_rounded,
                  tooltip: l10n.searchPeople,
                  onPressed: () => context.push(Routes.peopleSearch),
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(membersProvider.future),
                child: members.when(
                  loading: () => const LoadingShimmerList(),
                  error: (error, _) => ErrorState(
                    message: l10n.failureMessage(error),
                    onRetry: () => ref.invalidate(membersProvider),
                    retryLabel: l10n.retry,
                  ),
                  data: (list) {
                    if (list.isEmpty) {
                      return EmptyState(
                        icon: Icons.group_outlined,
                        title: l10n.noMembers,
                        actionLabel: l10n.inviteMember,
                        onAction: _invite,
                      );
                    }

                    // Grouped by role under a plain title, directors first:
                    // the group says the role, so the cards don't repeat it.
                    final groups = [
                      (l10n.roleOwner, UserRole.owner),
                      (l10n.foremen, UserRole.foreman),
                      (l10n.workers, UserRole.worker),
                    ];

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppTheme.screenPadding,
                        0,
                        AppTheme.screenPadding,
                        96, // keep the last card above the FAB
                      ),
                      children: [
                        for (final (title, role) in groups)
                          if (list.any((m) => m.role == role)) ...[
                            _GroupTitle(title: title),
                            for (final member
                                in list.where((m) => m.role == role)) ...[
                              _MemberCard(
                                member: member,
                                projectCount: projectCount(member),
                                isRemoving: _removing.contains(member.id),
                                onRemove: !member.role.isOwner &&
                                        member.userId != currentUserId
                                    ? () => _confirmRemove(member)
                                    : null,
                              ),
                              const SizedBox(height: AppTheme.spacing8),
                            ],
                            const SizedBox(height: AppTheme.spacing16),
                          ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Ignores taps while an earlier invite is still being chosen or created.
  Future<void> _invite() async {
    if (_inviting) return;
    _inviting = true;
    try {
      await _createInvite();
    } finally {
      _inviting = false;
    }
  }

  Future<void> _createInvite() async {
    final l10n = AppLocalizations.of(context);

    final role = await showModalBottomSheet<UserRole>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.inviteWho,
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            for (final role in [UserRole.foreman, UserRole.worker])
              ListTile(
                leading: Icon(role.icon),
                title: Text(role.label(l10n)),
                onTap: () => Navigator.pop(ctx, role),
              ),
          ],
        ),
      ),
    );
    if (role == null || !mounted) return;

    final result = await ref
        .read(teamRepositoryProvider)
        .generateInviteCode(role: role);
    if (!mounted) return;

    result.when(
      success: (invite) => _showInviteCodeSheet(invite, role),
      failure: (f) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.failureMessage(f))));
      },
    );
  }

  Future<void> _confirmRemove(Member member) async {
    if (_removing.contains(member.id)) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.removeMember),
        content: Text(l10n.removeMemberConfirm(member.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: context.bfTheme.danger.fg,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !mounted || _removing.contains(member.id)) {
      return;
    }

    setState(() => _removing.add(member.id));
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(membersProvider.notifier)
        .removeMember(member);
    if (mounted) setState(() => _removing.remove(member.id));
    final message = result.when(
      success: (_) => l10n.memberRemoved,
      failure: l10n.failureMessage,
    );
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _showInviteCodeSheet(InviteCode invite, UserRole role) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.screenPadding,
            0,
            AppTheme.screenPadding,
            AppTheme.spacing24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.inviteCode,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacing4),
              Text(
                role.label(l10n),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: t.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacing8),
              Text(
                l10n.inviteCodeHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: t.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacing24),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: t.muted,
                  borderRadius: BorderRadius.circular(
                    BuildFlowThemeExtension.inputRadius,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      invite.code,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        letterSpacing: 4,
                        fontFeatures: AppTextTheme.tabular,
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: invite.code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.codeCopied)),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded),
                      tooltip: l10n.copy,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacing24),
              BfButton(label: l10n.done, onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.projectCount,
    this.isRemoving = false,
    this.onRemove,
  });

  final Member member;
  final int projectCount;
  final bool isRemoving;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 16, right: 4),
        leading: AvatarInitials(name: member.name),
        title: Text(member.name),
        subtitle: Text(
          member.role.isOwner
              ? member.email
              : '${member.email}\n${l10n.navProjects}: $projectCount',
        ),
        isThreeLine: !member.role.isOwner,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isRemoving)
              const SizedBox.square(
                dimension: AppTheme.minTouchTarget,
                child: Center(
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (onRemove != null)
              // onSelected runs after the menu has closed, so the
              // confirmation dialog isn't popped together with the menu.
              PopupMenuButton<bool>(
                onSelected: (_) => onRemove!(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: true,
                    child: Row(
                      children: [
                        Icon(Icons.person_remove_rounded, color: scheme.error),
                        const SizedBox(width: 12),
                        Text(l10n.removeMember),
                      ],
                    ),
                  ),
                ],
              )
            else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
