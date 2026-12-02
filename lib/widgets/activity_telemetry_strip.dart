import 'package:flutter/material.dart';
import '../models/activity_summary.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/currency_formatter.dart';

class ActivityTelemetryStrip extends StatelessWidget {
  final ActivitySummary summary;

  const ActivityTelemetryStrip({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final total = summary.outflowAmount + summary.inflowAmount;
    final outflowRatio = total > 0 ? (summary.outflowAmount / total) : 0.0;
    final inflowRatio = total > 0 ? (summary.inflowAmount / total) : 0.0;

    final netPrefix = summary.netAmount > 0
        ? '+'
        : summary.netAmount < 0
            ? '-'
            : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface01,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.of(context).ghostBorder, width: 1),
      ),
      child: Column(
        children: [
          // Top Row: Total Activity & Net
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.limeText(context),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'THIS MONTH • ${summary.totalCount} TRANSACTIONS',
                    style: AppTypography.labelSm(
                      color: AppColors.of(context).textMuted,
                      fontWeight: FontWeight.w700,
                    ).copyWith(
                      fontSize: 10,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
              Text(
                'NET: $netPrefix${CurrencyFormatter.formatInr(summary.netAmount.abs())}',
                style: AppTypography.labelMd(
                  color: summary.netAmount >= 0
                      ? AppColors.limeText(context)
                      : AppColors.of(context).dangerCoral,
                  fontWeight: FontWeight.w700,
                ).copyWith(
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Middle Numbers Row: Expenses vs Income
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Expenses',
                    style: AppTypography.bodySm(color: AppColors.of(context).textMuted),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyFormatter.formatInr(summary.outflowAmount),
                    style: AppTypography.headlineSm(
                      color: AppColors.of(context).dangerCoral,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 18),
                  ),
                ],
              ),
              Container(
                height: 16,
                width: 1,
                color: AppColors.of(context).surface03,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Income',
                    style: AppTypography.bodySm(color: AppColors.of(context).textMuted),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+${CurrencyFormatter.formatInr(summary.inflowAmount)}',
                    style: AppTypography.headlineSm(
                      color: AppColors.limeText(context),
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 18),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Micro Dual-Color Velocity Bar
          Container(
            width: double.infinity,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.of(context).surface02,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: total > 0
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(9999),
                    child: Row(
                      children: [
                        if (summary.outflowAmount > 0)
                          Expanded(
                            flex: (outflowRatio * 1000).round().clamp(1, 1000),
                            child: Container(
                              color: AppColors.of(context).dangerCoral,
                            ),
                          ),
                        if (summary.inflowAmount > 0)
                          Expanded(
                            flex: (inflowRatio * 1000).round().clamp(1, 1000),
                            child: Container(
                              color: AppColors.limeText(context),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
