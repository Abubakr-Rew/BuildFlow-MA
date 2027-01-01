import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/widgets/bf_text_field.dart';
import 'package:buildflow/features/supply/domain/entities/supply_enums.dart';
import 'package:buildflow/features/supply/presentation/supply_texts.dart';
import 'package:flutter/material.dart';

/// Asks for the reason of a return, a rejection or a short closing. Pops the
/// trimmed text, never empty, or `null` if the user changed their mind.
Future<String?> showSupplyReasonDialog(
  BuildContext context, {
  required String title,
  required String hint,
}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(title: title, hint: hint),
    );

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = _controller.text.trim();
    return AlertDialog(
      title: Text(widget.title),
      content: BfTextField(
        label: l10n.supplyReason,
        hint: widget.hint,
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: text.isEmpty ? null : () => Navigator.pop(context, text),
          child: Text(l10n.confirm),
        ),
      ],
    );
  }
}

/// A yes/no question before a step that can't be taken back.
Future<bool> showSupplyConfirmDialog(
  BuildContext context, {
  required String title,
  required String text,
  required String confirmLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(AppLocalizations.of(ctx).cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// How the accountant gives [amount]: pops the choice, or `null`.
Future<SupplyPayment?> showSupplyPaymentSheet(
  BuildContext context, {
  required double amount,
}) =>
    showModalBottomSheet<SupplyPayment>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx);
        final theme = Theme.of(ctx);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.screenPadding,
                  0,
                  AppTheme.screenPadding,
                  AppTheme.spacing8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.supplyFundTitle(l10n.money(amount)),
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppTheme.spacing4),
                    Text(
                      l10n.supplyFundHint,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: ctx.bfTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              for (final payment in SupplyPayment.values)
                ListTile(
                  leading: Icon(
                    payment == SupplyPayment.cash
                        ? Icons.payments_rounded
                        : Icons.account_balance_rounded,
                  ),
                  title: Text(l10n.supplyPayment(payment)),
                  onTap: () => Navigator.pop(ctx, payment),
                ),
              const SizedBox(height: AppTheme.spacing8),
            ],
          ),
        );
      },
    );
