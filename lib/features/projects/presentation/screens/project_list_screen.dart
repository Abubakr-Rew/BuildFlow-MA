import 'package:buildflow/app/l10n/failure_messages.dart';
import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/routes.dart';
import 'package:buildflow/app/theme/app_text_theme.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/utils/date_formatter.dart';
import 'package:buildflow/core/widgets/avatar_initials.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/core/widgets/bf_card.dart';
import 'package:buildflow/core/widgets/bf_chip.dart';
import 'package:buildflow/core/widgets/bf_icon_button.dart';
import 'package:buildflow/core/widgets/bf_progress_bar.dart';
import 'package:buildflow/core/widgets/bf_text_field.dart';
import 'package:buildflow/core/widgets/empty_state.dart';
import 'package:buildflow/core/widgets/error_state.dart';
import 'package:buildflow/core/widgets/loading_shimmer.dart';
import 'package:buildflow/core/widgets/photo_thumbnail.dart';
import 'package:buildflow/core/widgets/screen_header.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/projects/domain/entities/project.dart';
import 'package:buildflow/features/projects/domain/entities/project_status.dart';
import 'package:buildflow/features/projects/presentation/providers/project_provider.dart';
import 'package:buildflow/features/projects/presentation/widgets/project_status_badge.dart';
import 'package:buildflow/features/reports/presentation/providers/report_provider.dart';
import 'package:buildflow/features/team/presentation/providers/team_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Project list — all projects for a director, assigned ones otherwise.
class ProjectListScreen extends ConsumerStatefulWidget {
  const ProjectListScreen({super.key});

  @override
  ConsumerState<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends ConsumerState<ProjectListScreen> {
  /// Status filter; `null` shows every project.
  ProjectStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final projects = ref.watch(projectsProvider);
    final user = ref.watch(currentUserProvider);
    final isOwner = user?.role.isOwner ?? false;

    return Scaffold(
      floatingActionButton: isOwner
          ? FloatingActionButton(
              heroTag: null, // shares the shell with the team tab's FAB
              tooltip: l10n.addProject,
              onPressed: () => _showCreateSheet(context),
              child: const Icon(Icons.add_rounded, size: 28),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              // Reports are daily, so the day is the useful context here.
              overline: DateFormatter.weekdayDayMonth(DateTime.now()),
              title: l10n.projectsTitle,
              // Directors search people from the team tab; the other roles
              // have none.
              actions: [
                if (user != null && !isOwner)
                  BfIconButton(
                    icon: Icons.person_search_rounded,
                    tooltip: l10n.searchPeople,
                    onPressed: () => context.push(Routes.peopleSearch),
                  ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(projectsProvider.future),
                child: projects.when(
                  loading: () => const LoadingShimmerList(),
                  error: (error, _) => ErrorState(
                    message: l10n.failureMessage(error),
                    onRetry: () => ref.invalidate(projectsProvider),
                    retryLabel: l10n.retry,
                  ),
                  data: (list) {
                    if (list.isEmpty) {
                      return EmptyState(
                        icon: Icons.construction_outlined,
                        title: l10n.noProjects,
                        description: isOwner
                            ? l10n.noProjectsHint
                            : l10n.noAssignedProjects,
                        actionLabel: isOwner ? l10n.addProject : null,
                        onAction: isOwner
                            ? () => _showCreateSheet(context)
                            : null,
                      );
                    }
                    final shown = _filter == null
                        ? list
                        : list.where((p) => p.status == _filter).toList();
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppTheme.screenPadding,
                        0,
                        AppTheme.screenPadding,
                        96, // keep the last card above the FAB
                      ),
                      children: [
                        _DaySummary(projects: list),
                        _StatusFilter(
                          selected: _filter,
                          onSelected: (s) => setState(() => _filter = s),
                        ),
                        const SizedBox(height: AppTheme.spacing16),
                        for (final project in shown) ...[
                          _ProjectCard(project: project),
                          const SizedBox(height: AppTheme.cardGap),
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

  void _showCreateSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CreateProjectSheet(),
    );
  }
}

// ── Day summary ───────────────────────────────────────────────

/// One line on today's reports and, when some are missing, which active
/// projects still owe one: the only thing a director acts on here.
class _DaySummary extends ConsumerWidget {
  const _DaySummary({required this.projects});

  final List<Project> projects;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;
    final summary = ref.watch(daySummaryProvider).valueOrNull;
    if (summary == null || summary.activeProjects == 0) {
      return const SizedBox(height: AppTheme.spacing4);
    }

    final missing = [
      for (final p in projects)
        if (p.status.isActive &&
            ref.watch(todayReportTimeProvider(p.id)) == null)
          p.name,
    ];
    final allSent = missing.isEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (allSent) ...[
                Icon(Icons.check_circle_rounded, size: 20, color: t.active.fg),
                const SizedBox(width: AppTheme.spacing8),
              ],
              Text(
                '${l10n.summaryReportsSent}: '
                '${summary.reportsSent}/${summary.activeProjects}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFeatures: AppTextTheme.tabular,
                ),
              ),
            ],
          ),
          if (!allSent) ...[
            const SizedBox(height: AppTheme.spacing4),
            Text(
              '${l10n.noReportForToday}: ${missing.join(', ')}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: t.danger.fg),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Filter ────────────────────────────────────────────────────

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.selected, required this.onSelected});

  final ProjectStatus? selected;
  final ValueChanged<ProjectStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Lets the chips scroll to the screen edge.
      clipBehavior: Clip.none,
      child: Row(
        children: [
          BfChip(
            label: l10n.filterAll,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final status in ProjectStatus.values) ...[
            const SizedBox(width: AppTheme.spacing8),
            BfChip(
              label: projectStatusLabel(l10n, status),
              selected: selected == status,
              onTap: () => onSelected(status),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Project card ──────────────────────────────────────────────

/// Latest photo, name and address; readiness; team and today's report.
///
/// The status badge shows only off the usual course (paused, finished):
/// «in progress» on every card would be noise.
class _ProjectCard extends ConsumerWidget {
  const _ProjectCard({required this.project});

  static const _thumbSize = 56.0;

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = context.bfTheme;
    final l10n = AppLocalizations.of(context);
    final members = ref.watch(membersProvider).valueOrNull ?? const [];
    final team = [...project.foremanIds, ...project.workerIds]
        .map((id) => members.where((m) => m.userId == id).firstOrNull?.name)
        .nonNulls
        .toList();
    final cover = ref.watch(projectCoverProvider(project.id));
    final reportTime = ref.watch(todayReportTimeProvider(project.id));
    final reportsLoaded = ref.watch(reportsProvider).hasValue;
    final missingReport =
        project.status.isActive && reportsLoaded && reportTime == null;

    return BfCard(
      onTap: () => context.push(Routes.project(project.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  BuildFlowThemeExtension.photoRadius,
                ),
                child: SizedBox.square(
                  dimension: _thumbSize,
                  child: cover == null
                      ? ColoredBox(
                          color: t.muted,
                          child: Icon(
                            Icons.construction_rounded,
                            size: 24,
                            color: t.textTertiary,
                          ),
                        )
                      : PhotoImage(url: cover, iconSize: 24),
                ),
              ),
              const SizedBox(width: AppTheme.spacing12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!project.status.isActive) ...[
                const SizedBox(width: AppTheme.spacing8),
                ProjectStatusBadge(status: project.status),
              ],
            ],
          ),
          const SizedBox(height: AppTheme.spacing16),
          Row(
            children: [
              Expanded(child: BfProgressBar(percent: project.progress)),
              const SizedBox(width: AppTheme.spacing12),
              Semantics(
                label: l10n.progressLabel,
                child: Text(
                  l10n.percentValue(project.progress),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontFeatures: AppTextTheme.tabular,
                  ),
                ),
              ),
            ],
          ),
          if (team.isNotEmpty || reportTime != null || missingReport) ...[
            const SizedBox(height: AppTheme.spacing12),
            Row(
              children: [
                if (team.isNotEmpty) AvatarStack(names: team),
                const Spacer(),
                if (reportTime != null)
                  _ReportLine(
                    icon: Icons.check_circle_rounded,
                    label: l10n.reportAt(DateFormatter.time(reportTime)),
                    color: t.active.fg,
                  )
                else if (missingReport)
                  _ReportLine(
                    icon: Icons.error_outline_rounded,
                    label: l10n.noReportForToday,
                    color: t.danger.fg,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Today's report on a project card: sent at a time, or missing.
class _ReportLine extends StatelessWidget {
  const _ReportLine({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AppTheme.spacing4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontFeatures: AppTextTheme.tabular,
              ),
        ),
      ],
    );
  }
}

// ── Create sheet ──────────────────────────────────────────────

class _CreateProjectSheet extends ConsumerStatefulWidget {
  const _CreateProjectSheet();

  @override
  ConsumerState<_CreateProjectSheet> createState() =>
      _CreateProjectSheetState();
}

class _CreateProjectSheetState extends ConsumerState<_CreateProjectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(projectsProvider.notifier)
        .createProject(
          name: _nameController.text,
          address: _addressController.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);

    final message = result.when(
      success: (_) => l10n.projectSaved,
      failure: l10n.failureMessage,
    );
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (result.isSuccess) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTheme.screenPadding,
        0,
        AppTheme.screenPadding,
        MediaQuery.of(context).viewInsets.bottom + AppTheme.spacing24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.addProject,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppTheme.spacing24),
            BfTextField(
              label: l10n.projectName,
              hint: l10n.projectNameHint,
              controller: _nameController,
              autofocus: true,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.construction_rounded,
              validator: (v) => v == null || v.trim().isEmpty
                  ? l10n.validationProjectName
                  : null,
            ),
            const SizedBox(height: AppTheme.spacing16),
            BfTextField(
              label: l10n.projectAddress,
              hint: l10n.projectAddressHint,
              controller: _addressController,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
              prefixIcon: Icons.location_on_rounded,
              validator: (v) => v == null || v.trim().isEmpty
                  ? l10n.validationProjectAddress
                  : null,
            ),
            const SizedBox(height: AppTheme.spacing24),
            BfButton(label: l10n.save, onPressed: _save, isLoading: _saving),
          ],
        ),
      ),
    );
  }
}
