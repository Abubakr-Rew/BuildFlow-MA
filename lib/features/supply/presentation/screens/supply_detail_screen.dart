import 'package:buildflow/app/l10n/failure_messages.dart';
import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_text_theme.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/core/utils/date_formatter.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:buildflow/core/widgets/bf_card.dart';
import 'package:buildflow/core/widgets/empty_state.dart';
import 'package:buildflow/core/widgets/error_state.dart';
import 'package:buildflow/core/widgets/photo_thumbnail.dart';
import 'package:buildflow/core/widgets/photo_viewer.dart';
import 'package:buildflow/core/widgets/status_badge.dart';
import 'package:buildflow/features/auth/presentation/providers/auth_provider.dart';
import 'package:buildflow/features/auth/presentation/role_label.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/domain/entities/supply_event.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/domain/supply_rules.dart';
import 'package:buildflow/features/supply/presentation/providers/supply_provider.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_price_screen.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_purchase_screen.dart';
import 'package:buildflow/features/supply/presentation/screens/supply_receive_screen.dart';
import 'package:buildflow/features/supply/presentation/supply_texts.dart';
import 'package:buildflow/features/supply/presentation/widgets/supply_dialogs.dart';
import 'package:buildflow/features/supply/presentation/widgets/supply_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A supply request: where it is, the materials, the money, the history,
/// and at the bottom what the user can do with it now.
class SupplyDetailScreen extends ConsumerWidget {
  const SupplyDetailScreen({required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final request = ref.watch(supplyByIdProvider(requestId));
    final loaded = request.valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loaded == null ? l10n.supplyTitle : l10n.supplyNumber(loaded.number),
        ),
      ),
      body: request.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorState(
          message: l10n.failureMessage(error),
          onRetry: () => ref.invalidate(supplyProvider),
          retryLabel: l10n.retry,
        ),
        data: (request) => request == null
            ? EmptyState(
                icon: Icons.local_shipping_outlined,
                title: l10n.supplyNotFound,
              )
            : RefreshIndicator(
                onRefresh: () => ref.refresh(supplyProvider.future),
                child: _Body(request: request),
              ),
      ),
      bottomNavigationBar: loaded == null ? null : _Actions(request: loaded),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.request});

  final SupplyRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppTheme.screenPadding,
        AppTheme.spacing8,
        AppTheme.screenPadding,
        AppTheme.spacing32,
      ),
      children: [
        _StatusCard(request: request),
        const SizedBox(height: AppTheme.cardGap),
        _ItemsCard(request: request),
        if (request.totalAmount != null) ...[
          const SizedBox(height: AppTheme.cardGap),
          _MoneyCard(request: request),
        ],
        const SizedBox(height: AppTheme.spacing24),
        Text(l10n.supplyHistory, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppTheme.spacing12),
        // The latest step first: that's what people open it for.
        for (final event in request.events.reversed) _EventRow(event: event),
      ],
    );
  }
}

// ── Cards ─────────────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.request});

  final SupplyRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;
    final awaits = supplyAwaits(request.status);
    final overdue = request.isOverdue(DateTime.now());
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: t.textSecondary,
    );

    return BfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: l10n.supplyStatus(request.status),
                tone: supplyStatusTone(request.status),
              ),
              const SizedBox(width: AppTheme.spacing8),
              if (awaits != null)
                Expanded(
                  child: Text(
                    l10n.supplyWaitingFor(awaits.label(l10n)),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: t.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          if (request.status.step > 0) ...[
            const SizedBox(height: AppTheme.spacing12),
            _Steps(done: request.status.step),
          ],
          const SizedBox(height: AppTheme.spacing16),
          Text(request.projectName, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppTheme.spacing4),
          Text(l10n.supplyAuthor(request.authorName), style: secondary),
          if (request.neededBy != null)
            Text(
              l10n.supplyNeededOn(request),
              style: overdue
                  ? secondary?.copyWith(
                      color: t.danger.fg,
                      fontWeight: FontWeight.w700,
                    )
                  : secondary,
            ),
          if (request.note.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacing12),
            Text(request.note, style: theme.textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }
}

/// How far the request has come: a segment per step.
class _Steps extends StatelessWidget {
  const _Steps({required this.done});

  final int done;

  @override
  Widget build(BuildContext context) {
    final t = context.bfTheme;
    return Semantics(
      label: AppLocalizations.of(context)
          .supplyStepOf(done, SupplyStatus.stepCount),
      child: Row(
        children: [
          for (var i = 0; i < SupplyStatus.stepCount; i++) ...[
            if (i > 0) const SizedBox(width: AppTheme.spacing4),
            Expanded(
              child: Container(
                height: 6,
                decoration: ShapeDecoration(
                  color: i < done ? t.accent : t.muted,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.request});

  final SupplyRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BfCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.supplyMaterials,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: context.bfTheme.textSecondary,
            ),
          ),
          for (final (i, item) in request.items.indexed) ...[
            if (i > 0) const Divider(),
            _ItemRow(item: item, status: request.status),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.status});

  final SupplyItem item;
  final SupplyStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;
    final quantity = l10n.supplyQuantity(item.quantity, item.unit);
    final delivered =
        status == SupplyStatus.partial || status == SupplyStatus.received;
    final isShort = delivered && item.receivedQuantity < item.quantity;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacing12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.price == null
                      ? quantity
                      : '$quantity × ${l10n.money(item.price!)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: t.textSecondary,
                    fontFeatures: AppTextTheme.tabular,
                  ),
                ),
                if (isShort)
                  Text(
                    l10n.supplyArrived(
                      l10n.supplyQuantity(item.receivedQuantity, item.unit),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: t.danger.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          if (item.total case final total?) ...[
            const SizedBox(width: AppTheme.spacing8),
            Text(
              l10n.money(total),
              style: theme.textTheme.titleSmall?.copyWith(
                fontFeatures: AppTextTheme.tabular,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MoneyCard extends StatelessWidget {
  const _MoneyCard({required this.request});

  final SupplyRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.bfTheme;
    final overspend = request.overspend ?? 0;
    return BfCard(
      child: Column(
        children: [
          SupplySumRow(
            label: l10n.supplyTotal,
            value: l10n.money(request.totalAmount!),
            emphasized: true,
          ),
          if (request.paymentMethod case final payment?) ...[
            const SizedBox(height: AppTheme.spacing8),
            SupplySumRow(
              label: l10n.supplyPaymentLabel,
              value: l10n.supplyPayment(payment),
            ),
          ],
          if (request.spentAmount case final spent?) ...[
            const SizedBox(height: AppTheme.spacing8),
            SupplySumRow(label: l10n.supplySpent, value: l10n.money(spent)),
          ],
          if (overspend != 0) ...[
            const SizedBox(height: AppTheme.spacing8),
            SupplySumRow(
              label: overspend > 0 ? l10n.supplyOverspent : l10n.supplySaved,
              value: l10n.money(overspend.abs()),
              valueColor: overspend > 0 ? t.danger.fg : t.active.fg,
            ),
          ],
        ],
      ),
    );
  }
}

// ── History ───────────────────────────────────────────────────

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final SupplyEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;
    final time = DateFormatter.reportDateTime(
      event.createdAt,
      today: l10n.today,
      yesterday: l10n.yesterday,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacing16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: t.muted, shape: BoxShape.circle),
            child: Icon(
              supplyEventIcon(event.type),
              size: 18,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(width: AppTheme.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    l10n.supplyEvent(event.type),
                    if (event.amount case final amount?) l10n.money(amount),
                  ].join(' · '),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${event.actorName} · $time',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: t.textTertiary,
                  ),
                ),
                // The note of a new request is already at the top.
                if (event.comment.isNotEmpty &&
                    event.type != SupplyEventType.created) ...[
                  const SizedBox(height: AppTheme.spacing4),
                  Text(event.comment, style: theme.textTheme.bodyMedium),
                ],
                if (event.photos.isNotEmpty) ...[
                  const SizedBox(height: AppTheme.spacing8),
                  Wrap(
                    spacing: AppTheme.spacing8,
                    runSpacing: AppTheme.spacing8,
                    children: [
                      for (final (i, photo) in event.photos.indexed)
                        PhotoThumbnail(
                          photoId: photo.id,
                          url: photo.url,
                          size: 72,
                          onTap: () => showPhotoViewer(
                            context,
                            initialIndex: i,
                            photos: [
                              for (final p in event.photos)
                                ViewerPhoto(
                                  url: p.url,
                                  author: event.actorName,
                                  time: time,
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Actions ───────────────────────────────────────────────────

/// What the user can do with the request now, pinned at the bottom; nothing
/// if it waits for someone else.
class _Actions extends ConsumerStatefulWidget {
  const _Actions({required this.request});

  final SupplyRequest request;

  @override
  ConsumerState<_Actions> createState() => _ActionsState();
}

class _ActionsState extends ConsumerState<_Actions> {
  /// The step being sent: it shows progress, the others are disabled.
  SupplyAction? _running;

  SupplyRequest get _request => widget.request;

  Future<void> _run(SupplyAction action) async {
    if (_running != null) return;
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(supplyProvider.notifier);
    final id = _request.id;

    switch (action) {
      case SupplyAction.setPrices:
        await _open(SupplyPriceScreen(request: _request));
      case SupplyAction.purchase:
        await _open(SupplyPurchaseScreen(request: _request));
      case SupplyAction.receive:
        await _open(SupplyReceiveScreen(request: _request));
      case SupplyAction.approve:
        final total = _request.totalAmount!;
        final confirmed = await showSupplyConfirmDialog(
          context,
          title: l10n.supplyApproveTitle(l10n.money(total)),
          text: l10n.supplyApproveText,
          confirmLabel: l10n.supplyApprove,
        );
        if (confirmed) {
          await _send(action, () => notifier.approve(id, total: total));
        }
      case SupplyAction.fund:
        final method = await showSupplyPaymentSheet(
          context,
          amount: _request.totalAmount!,
        );
        if (method != null) {
          await _send(action, () => notifier.fund(id, method));
        }
      case SupplyAction.cancel:
        final confirmed = await showSupplyConfirmDialog(
          context,
          title: l10n.supplyActionCancel,
          text: l10n.supplyCancelText,
          confirmLabel: l10n.supplyActionCancel,
        );
        if (confirmed) await _send(action, () => notifier.cancel(id));
      case SupplyAction.returnToSupplier:
        final reason = await _askReason(l10n.supplyActionReturn);
        if (reason != null) {
          await _send(action, () => notifier.returnToSupplier(id, reason));
        }
      case SupplyAction.reject:
        final reason = await _askReason(l10n.supplyActionReject);
        if (reason != null) {
          await _send(action, () => notifier.reject(id, reason));
        }
      case SupplyAction.close:
        final reason = await _askReason(l10n.supplyActionClose);
        if (reason != null) {
          await _send(action, () => notifier.close(id, reason));
        }
    }
  }

  Future<String?> _askReason(String title) => showSupplyReasonDialog(
        context,
        title: title,
        hint: AppLocalizations.of(context).supplyReasonHint,
      );

  Future<void> _open(Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _send(
    SupplyAction action,
    Future<Result<SupplyRequest>> Function() send,
  ) async {
    if (!mounted || _running != null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _running = action);
    final result = await send();
    if (mounted) setState(() => _running = null);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.when(
            success: (r) => l10n.supplyEvent(r.events.last.type),
            failure: l10n.failureMessage,
          ),
        ),
      ),
    );
  }

  String _label(AppLocalizations l10n, SupplyAction action) => switch (action) {
        SupplyAction.setPrices => l10n.supplyActionPrice,
        SupplyAction.approve => l10n.supplyApprove,
        SupplyAction.returnToSupplier => l10n.supplyActionReturn,
        SupplyAction.reject => l10n.supplyActionReject,
        SupplyAction.cancel => l10n.supplyActionCancel,
        SupplyAction.fund => l10n.supplyActionFund,
        SupplyAction.purchase => l10n.supplyActionPurchase,
        SupplyAction.receive => l10n.supplyActionReceive,
        SupplyAction.close => l10n.supplyActionClose,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.bfTheme;
    final user = ref.watch(currentUserProvider);
    final actions =
        user == null ? const <SupplyAction>[] : supplyActions(user, _request);
    if (actions.isEmpty) return const SizedBox.shrink();

    // Moving the request forward is the accent button; taking it back or
    // refusing it alone is a quiet one.
    final awaitsMe = supplyAwaits(_request.status) == user?.role;

    Widget button(SupplyAction action, BfButtonVariant variant) => BfButton(
          label: _label(l10n, action),
          variant: variant,
          isLoading: _running == action,
          onPressed: _running == null ? () => _run(action) : null,
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.canvas,
        border: Border(top: BorderSide(color: t.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.screenPadding,
            vertical: AppTheme.spacing12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              button(
                actions.first,
                awaitsMe ? BfButtonVariant.primary : BfButtonVariant.outline,
              ),
              if (actions.length > 1) ...[
                const SizedBox(height: AppTheme.spacing8),
                Row(
                  children: [
                    for (final (i, action) in actions.skip(1).indexed) ...[
                      if (i > 0) const SizedBox(width: AppTheme.spacing8),
                      Expanded(child: button(action, BfButtonVariant.outline)),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
