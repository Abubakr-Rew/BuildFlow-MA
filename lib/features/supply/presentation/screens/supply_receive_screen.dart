import 'package:buildflow/app/l10n/failure_messages.dart';
import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/core/photos/photo_providers.dart';
import 'package:buildflow/core/utils/number_text.dart';
import 'package:buildflow/core/widgets/bf_card.dart';
import 'package:buildflow/core/widgets/bf_text_field.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/presentation/providers/supply_provider.dart';
import 'package:buildflow/features/supply/presentation/supply_texts.dart';
import 'package:buildflow/features/supply/presentation/widgets/supply_form.dart';
import 'package:buildflow/features/supply/presentation/widgets/supply_photos_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The foreman confirms a delivery. The fields start with everything that
/// was ordered: a full delivery is one tap, a short one is corrected.
class SupplyReceiveScreen extends ConsumerStatefulWidget {
  const SupplyReceiveScreen({required this.request, super.key});

  final SupplyRequest request;

  @override
  ConsumerState<SupplyReceiveScreen> createState() =>
      _SupplyReceiveScreenState();
}

class _SupplyReceiveScreenState extends ConsumerState<SupplyReceiveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _comment = TextEditingController();
  late final Map<String, TextEditingController> _quantities = {
    for (final item in widget.request.items)
      item.id: TextEditingController(
        text: NumberText.quantity(
          // More may have come than was ordered.
          item.receivedQuantity > item.quantity
              ? item.receivedQuantity
              : item.quantity,
        ),
      ),
  };
  late final _photoScope = 'supply:${widget.request.id}:delivery';
  bool _submitting = false;

  @override
  void dispose() {
    _comment.dispose();
    for (final controller in _quantities.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _received(SupplyItem item) =>
      NumberText.parse(_quantities[item.id]!.text);

  bool get _isShort => widget.request.items.any(
        (item) => (_received(item) ?? item.quantity) < item.quantity,
      );

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final quantities = {
      for (final item in widget.request.items) item.id: _received(item)!,
    };
    if (quantities.values.every((q) => q == 0)) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.supplyNothingReceived)),
      );
      return;
    }
    final drafts = ref.read(photoDraftsProvider(_photoScope).notifier);
    setState(() => _submitting = true);

    final Result<SupplyRequest> result = switch (await drafts.whenReady()) {
      Err(:final failure) => Err(failure),
      Success(:final data) => await ref.read(supplyProvider.notifier).receive(
            widget.request.id,
            quantities: quantities,
            photos: data,
            comment: _comment.text.trim(),
          ),
    };
    if (!mounted) return;
    setState(() => _submitting = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.when(
            success: (r) => r.status.isClosed
                ? l10n.supplyReceivedAll
                : l10n.supplyReceivedPart,
            failure: l10n.failureMessage,
          ),
        ),
      ),
    );
    if (result.isSuccess) {
      drafts.clear();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;
    return Form(
      key: _formKey,
      child: SupplyForm(
        title: l10n.supplyActionReceive,
        submitLabel:
            _isShort ? l10n.supplyReceiveSubmitPart : l10n.supplyReceiveSubmit,
        isSubmitting: _submitting,
        onSubmit: _submit,
        children: [
          Text(
            l10n.supplyReceiveHint,
            style: theme.textTheme.bodyMedium?.copyWith(color: t.textSecondary),
          ),
          const SizedBox(height: AppTheme.spacing16),
          for (final item in widget.request.items) ...[
            BfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(item.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.supplyOrdered(
                      l10n.supplyQuantity(item.quantity, item.unit),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: t.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  BfTextField(
                    label: l10n.supplyReceivedLabel(item.unit),
                    controller: _quantities[item.id],
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      final quantity = NumberText.parse(v ?? '');
                      if (quantity == null) return l10n.supplyInvalidNumber;
                      // What has already been accepted stays accepted.
                      return quantity < item.receivedQuantity
                          ? l10n.supplyReceivedBefore(
                              l10n.supplyQuantity(
                                item.receivedQuantity,
                                item.unit,
                              ),
                            )
                          : null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.cardGap),
          ],
          const SizedBox(height: AppTheme.spacing12),
          SupplyPhotosField(
            scope: _photoScope,
            requestId: widget.request.id,
            title: l10n.supplyDeliveryPhotos,
          ),
          const SizedBox(height: AppTheme.spacing24),
          BfTextField(
            label: l10n.supplyComment,
            hint: l10n.supplyReceiveCommentHint,
            controller: _comment,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }
}
