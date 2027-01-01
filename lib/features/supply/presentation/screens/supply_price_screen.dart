import 'package:buildflow/app/l10n/failure_messages.dart';
import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/core/utils/number_text.dart';
import 'package:buildflow/core/widgets/bf_card.dart';
import 'package:buildflow/core/widgets/bf_text_field.dart';
import 'package:buildflow/features/supply/domain/entities/supply_item.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/presentation/providers/supply_provider.dart';
import 'package:buildflow/features/supply/presentation/supply_texts.dart';
import 'package:buildflow/features/supply/presentation/widgets/supply_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The supplier sets the price of every material; the total adds up live.
/// Prices of a returned request are filled in.
class SupplyPriceScreen extends ConsumerStatefulWidget {
  const SupplyPriceScreen({required this.request, super.key});

  final SupplyRequest request;

  @override
  ConsumerState<SupplyPriceScreen> createState() => _SupplyPriceScreenState();
}

class _SupplyPriceScreenState extends ConsumerState<SupplyPriceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _comment = TextEditingController();
  late final Map<String, TextEditingController> _prices = {
    for (final item in widget.request.items)
      item.id: TextEditingController(
        text: item.price == null ? '' : NumberText.amount(item.price!),
      ),
  };
  bool _submitting = false;

  @override
  void dispose() {
    _comment.dispose();
    for (final controller in _prices.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _price(SupplyItem item) => NumberText.parse(_prices[item.id]!.text);

  double? _sum(SupplyItem item) => switch (_price(item)) {
        final price? => supplyAmount(item.quantity, price),
        null => null,
      };

  double get _total => widget.request.items
      .fold(0, (sum, item) => sum + (_sum(item) ?? 0));

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _submitting = true);
    final result = await ref.read(supplyProvider.notifier).setPrices(
      widget.request.id,
      {for (final item in widget.request.items) item.id: _price(item)!},
      comment: _comment.text.trim(),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.when(
            success: (_) => l10n.supplyPricesSent,
            failure: l10n.failureMessage,
          ),
        ),
      ),
    );
    if (result.isSuccess) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;
    return Form(
      key: _formKey,
      child: SupplyForm(
        title: l10n.supplyActionPrice,
        submitLabel: l10n.supplySendToApproval,
        isSubmitting: _submitting,
        onSubmit: _submit,
        summary: SupplySumRow(
          label: l10n.supplyTotal,
          value: l10n.money(_total),
          emphasized: true,
        ),
        children: [
          for (final item in widget.request.items) ...[
            BfCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(item.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.supplyQuantity(item.quantity, item.unit),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: t.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacing12),
                  BfTextField(
                    label: l10n.supplyPricePer(item.unit),
                    controller: _prices[item.id],
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      final price = NumberText.parse(v ?? '');
                      return price == null || price < 0.01
                          ? l10n.supplyInvalidNumber
                          : null;
                    },
                  ),
                  if (_sum(item) case final sum?) ...[
                    const SizedBox(height: AppTheme.spacing8),
                    SupplySumRow(
                      label: l10n.supplyItemSum,
                      value: l10n.money(sum),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppTheme.cardGap),
          ],
          const SizedBox(height: AppTheme.spacing4),
          BfTextField(
            label: l10n.supplyComment,
            hint: l10n.supplyPriceCommentHint,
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
