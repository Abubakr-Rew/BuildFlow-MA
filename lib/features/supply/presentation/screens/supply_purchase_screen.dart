import 'package:buildflow/app/l10n/failure_messages.dart';
import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/core/photos/photo_providers.dart';
import 'package:buildflow/core/utils/number_text.dart';
import 'package:buildflow/core/widgets/bf_text_field.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/presentation/providers/supply_provider.dart';
import 'package:buildflow/features/supply/presentation/supply_texts.dart';
import 'package:buildflow/features/supply/presentation/widgets/supply_form.dart';
import 'package:buildflow/features/supply/presentation/widgets/supply_photos_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The supplier has bought everything: what it cost and the receipts.
class SupplyPurchaseScreen extends ConsumerStatefulWidget {
  const SupplyPurchaseScreen({required this.request, super.key});

  final SupplyRequest request;

  @override
  ConsumerState<SupplyPurchaseScreen> createState() =>
      _SupplyPurchaseScreenState();
}

class _SupplyPurchaseScreenState extends ConsumerState<SupplyPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _comment = TextEditingController();
  late final _spent = TextEditingController(
    text: NumberText.amount(widget.request.totalAmount ?? 0),
  );
  late final _photoScope = 'supply:${widget.request.id}:purchase';
  bool _submitting = false;

  @override
  void dispose() {
    _comment.dispose();
    _spent.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final drafts = ref.read(photoDraftsProvider(_photoScope).notifier);
    setState(() => _submitting = true);

    // Photos still being compressed are waited for; a failed one stops the
    // step until it's retried or removed.
    final Result<SupplyRequest> result = switch (await drafts.whenReady()) {
      Err(:final failure) => Err(failure),
      Success(:final data) =>
        await ref.read(supplyProvider.notifier).purchase(
              widget.request.id,
              spent: NumberText.parse(_spent.text)!,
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
            success: (_) => l10n.supplyPurchaseSaved,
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
    final t = context.bfTheme;
    final total = widget.request.totalAmount ?? 0;
    final spent = NumberText.parse(_spent.text);
    final difference = spent == null ? 0.0 : spent - total;

    return Form(
      key: _formKey,
      child: SupplyForm(
        title: l10n.supplyActionPurchase,
        submitLabel: l10n.supplyPurchaseSubmit,
        isSubmitting: _submitting,
        onSubmit: _submit,
        children: [
          SupplySumRow(label: l10n.supplyGiven, value: l10n.money(total)),
          const SizedBox(height: AppTheme.spacing16),
          BfTextField(
            label: l10n.supplySpentLabel,
            controller: _spent,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            validator: (v) => NumberText.parse(v ?? '') == null
                ? l10n.supplyInvalidNumber
                : null,
          ),
          if (difference != 0) ...[
            const SizedBox(height: AppTheme.spacing12),
            SupplySumRow(
              label: difference > 0 ? l10n.supplyOverspent : l10n.supplySaved,
              value: l10n.money(difference.abs()),
              valueColor: difference > 0 ? t.danger.fg : t.active.fg,
            ),
          ],
          const SizedBox(height: AppTheme.spacing24),
          SupplyPhotosField(
            scope: _photoScope,
            requestId: widget.request.id,
            title: l10n.supplyReceiptPhotos,
          ),
          const SizedBox(height: AppTheme.spacing24),
          BfTextField(
            label: l10n.supplyComment,
            hint: l10n.supplyPurchaseCommentHint,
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
