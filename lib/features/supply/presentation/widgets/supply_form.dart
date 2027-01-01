import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/widgets/bf_button.dart';
import 'package:flutter/material.dart';

/// Frame of the supply forms: a title, scrolling fields and the main button
/// pinned at the bottom, with an optional line above it (a live total).
class SupplyForm extends StatelessWidget {
  const SupplyForm({
    required this.title,
    required this.children,
    required this.submitLabel,
    required this.onSubmit,
    required this.isSubmitting,
    this.summary,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final String submitLabel;
  final VoidCallback onSubmit;
  final bool isSubmitting;
  final Widget? summary;

  @override
  Widget build(BuildContext context) {
    final t = context.bfTheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              // Not a lazy list: picked photos live as long as their field.
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.screenPadding,
                  AppTheme.spacing8,
                  AppTheme.screenPadding,
                  AppTheme.spacing24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: t.canvas,
                border: Border(top: BorderSide(color: t.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.screenPadding,
                  vertical: AppTheme.spacing12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (summary case final summary?) ...[
                      summary,
                      const SizedBox(height: AppTheme.spacing12),
                    ],
                    BfButton(
                      label: submitLabel,
                      onPressed: onSubmit,
                      isLoading: isSubmitting,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// «Итого ………… 112 500 сом».
class SupplySumRow extends StatelessWidget {
  const SupplySumRow({
    required this.label,
    required this.value,
    this.emphasized = false,
    this.valueColor,
    super.key,
  });

  final String label;
  final String value;
  final bool emphasized;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: context.bfTheme.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spacing8),
        Text(
          value,
          style: (emphasized
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.titleSmall)
              ?.copyWith(
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
