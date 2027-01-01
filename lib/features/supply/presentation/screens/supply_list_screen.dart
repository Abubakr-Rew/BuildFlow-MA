import 'package:buildflow/app/l10n/failure_messages.dart';
import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/routes.dart';
import 'package:buildflow/app/theme/app_text_theme.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/widgets/bf_card.dart';
import 'package:buildflow/core/widgets/bf_chip.dart';
import 'package:buildflow/core/widgets/bf_icon_button.dart';
import 'package:buildflow/core/widgets/empty_state.dart';
import 'package:buildflow/core/widgets/error_state.dart';
import 'package:buildflow/core/widgets/loading_shimmer.dart';
import 'package:buildflow/core/widgets/screen_header.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/presentation/providers/supply_provider.dart';
import 'package:buildflow/features/supply/presentation/screens/new_supply_request_screen.dart';
import 'package:buildflow/features/supply/presentation/supply_texts.dart';
import 'package:buildflow/features/supply/presentation/widgets/supply_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _Filter { mine, open, closed }

/// «Снабжение»: the requests waiting for the user first, then all open and
/// closed ones. A foreman orders materials from here.
class SupplyListScreen extends ConsumerStatefulWidget {
  const SupplyListScreen({super.key});

  @override
  ConsumerState<SupplyListScreen> createState() => _SupplyListScreenState();
}

class _SupplyListScreenState extends ConsumerState<SupplyListScreen> {
  /// `null` until the user picks one: what waits for them, if anything does.
  _Filter? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final requests = ref.watch(supplyProvider);
    final mine = ref.watch(supplyAwaitingProvider);
    final filter = _picked ?? (mine.isEmpty ? _Filter.open : _Filter.mine);
    final isForeman = user?.role.isForeman ?? false;
    final isOnSite = user?.role.isOnSite ?? false;
    final isOwner = user?.role.isOwner ?? false;

    return Scaffold(
      floatingActionButton: isForeman
          ? FloatingActionButton.extended(
              heroTag: null, // the shell keeps other tabs with FABs alive
              onPressed: _create,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.supplyNew),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              title: l10n.supplyTitle,
              actions: [
                // The office has no projects tab, where the others search.
                if (!isOnSite && !isOwner)
                  BfIconButton(
                    icon: Icons.person_search_rounded,
                    tooltip: l10n.searchPeople,
                    onPressed: () => context.push(Routes.peopleSearch),
                  ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.screenPadding,
              ),
              child: Row(
                children: [
                  for (final f in _Filter.values) ...[
                    BfChip(
                      label: switch (f) {
                        _Filter.mine when mine.isNotEmpty =>
                          l10n.supplyFilterMineCount(mine.length),
                        _Filter.mine => l10n.supplyFilterMine,
                        _Filter.open => l10n.supplyFilterOpen,
                        _Filter.closed => l10n.supplyFilterClosed,
                      },
                      selected: f == filter,
                      onTap: () => setState(() => _picked = f),
                    ),
                    const SizedBox(width: AppTheme.spacing8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacing8),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(supplyProvider.future),
                child: requests.when(
                  loading: () => const LoadingShimmerList(),
                  error: (error, _) => ErrorState(
                    message: l10n.failureMessage(error),
                    onRetry: () => ref.invalidate(supplyProvider),
                    retryLabel: l10n.retry,
                  ),
                  data: (list) => _list(
                    l10n,
                    shown: switch (filter) {
                      _Filter.mine => mine,
                      _Filter.open =>
                        list.where((r) => r.status.isOpen).toList(),
                      _Filter.closed =>
                        list.where((r) => r.status.isClosed).toList(),
                    },
                    filter: filter,
                    // The one who pays sees where the money is.
                    summary: isOwner && filter != _Filter.closed
                        ? _MoneySummary(requests: list)
                        : null,
                    isForeman: isForeman,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(
    AppLocalizations l10n, {
    required List<SupplyRequest> shown,
    required _Filter filter,
    required Widget? summary,
    required bool isForeman,
  }) {
    // Always scrollable, so an empty list can be pulled to refresh too.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppTheme.screenPadding,
        0,
        AppTheme.screenPadding,
        isForeman ? 96 : AppTheme.spacing24, // keep the last card above the FAB
      ),
      children: [
        if (summary != null) ...[
          summary,
          const SizedBox(height: AppTheme.cardGap),
        ],
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppTheme.spacing48),
            child: EmptyState(
              icon: Icons.local_shipping_outlined,
              title: switch (filter) {
                _Filter.mine => l10n.supplyEmptyMine,
                _Filter.open => l10n.supplyEmptyOpen,
                _Filter.closed => l10n.supplyEmptyClosed,
              },
              description: isForeman && filter == _Filter.open
                  ? l10n.supplyEmptyForemanHint
                  : null,
            ),
          ),
        for (final request in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.cardGap),
            child: SupplyCard(key: ValueKey(request.id), request: request),
          ),
      ],
    );
  }

  Future<void> _create() async {
    final created = await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<bool>(builder: (_) => const NewSupplyRequestScreen()),
    );
    // The new request waits for the supplier, so «Ждут вас» would hide it.
    if ((created ?? false) && mounted) setState(() => _picked = _Filter.open);
  }
}

/// Two sums for the director: what waits for the approval and what is
/// already given out but hasn't arrived.
class _MoneySummary extends StatelessWidget {
  const _MoneySummary({required this.requests});

  final List<SupplyRequest> requests;

  double _sum(Set<SupplyStatus> statuses) => requests
      .where((r) => statuses.contains(r.status))
      .fold(0, (sum, r) => sum + (r.spentAmount ?? r.totalAmount ?? 0));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;

    Widget cell(String label, double amount) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.money(amount),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: t.onGraphite,
                    fontFeatures: AppTextTheme.tabular,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: t.onGraphiteSecondary,
                ),
              ),
            ],
          ),
        );

    return BfCard(
      color: t.graphite,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          cell(l10n.supplySumToApprove, _sum({SupplyStatus.priced})),
          const SizedBox(width: AppTheme.spacing16),
          cell(
            l10n.supplySumOnTheWay,
            _sum({
              SupplyStatus.funded,
              SupplyStatus.purchased,
              SupplyStatus.partial,
            }),
          ),
        ],
      ),
    );
  }
}
