import 'package:buildflow/app/l10n/generated/app_localizations.dart';
import 'package:buildflow/app/routes.dart';
import 'package:buildflow/app/theme/app_text_theme.dart';
import 'package:buildflow/app/theme/app_theme.dart';
import 'package:buildflow/app/theme/theme_extensions.dart';
import 'package:buildflow/core/widgets/bf_card.dart';
import 'package:buildflow/core/widgets/status_badge.dart';
import 'package:buildflow/features/supply/domain/entities/supply_request.dart';
import 'package:buildflow/features/supply/presentation/supply_texts.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A supply request in the list: number, status, materials, project, sum.
class SupplyCard extends StatelessWidget {
  const SupplyCard({required this.request, super.key});

  final SupplyRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = context.bfTheme;
    final overdue = request.isOverdue(DateTime.now());
    final amount = request.spentAmount ?? request.totalAmount;

    return BfCard(
      onTap: () => context.push(Routes.supply(request.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.supplyNumber(request.number),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: t.textSecondary,
                    fontFeatures: AppTextTheme.tabular,
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacing8),
              StatusBadge(
                label: l10n.supplyStatus(request.status),
                tone: supplyStatusTone(request.status),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacing8),
          Text(
            l10n.supplyItemsSummary(request.items),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppTheme.spacing4),
          Text(
            request.projectName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: t.textSecondary),
          ),
          if (amount != null || request.neededBy != null) ...[
            const SizedBox(height: AppTheme.spacing12),
            Row(
              children: [
                if (amount != null)
                  Text(
                    l10n.money(amount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppTextTheme.tabular,
                    ),
                  ),
                const SizedBox(width: AppTheme.spacing8),
                if (request.neededBy != null && request.status.isOpen)
                  Expanded(
                    child: Text(
                      l10n.supplyNeededOn(request),
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: overdue ? t.danger.fg : t.textSecondary,
                        fontWeight: overdue ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
