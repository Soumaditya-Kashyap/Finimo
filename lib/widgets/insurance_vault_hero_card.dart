import 'package:flutter/material.dart';
import '../models/insurance_policy_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/currency_formatter.dart';

class InsuranceVaultHeroCard extends StatelessWidget {
  final InsuranceVaultOverview overview;

  const InsuranceVaultHeroCard({
    super.key,
    required this.overview,
  });

  @override
  Widget build(BuildContext context) {
    // Parse umbrella amount into main number and unit
    String mainNumber = '₹0';
    String? unit;
    final total = overview.totalSumAssuredUmbrella;
    if (total >= 10000000) {
      final cr = total / 10000000;
      mainNumber = '₹${cr.toStringAsFixed(cr.truncateToDouble() == cr ? 0 : 2)}';
      unit = 'Cr';
    } else if (total >= 100000) {
      final l = total / 100000;
      mainNumber = '₹${l.toStringAsFixed(l.truncateToDouble() == l ? 0 : 1)}';
      unit = 'L';
    } else {
      mainNumber = CurrencyFormatter.formatInr(total);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F151A) : const Color(0xFFF0FDFA),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? AppColors.tertiaryFixedDim.withValues(alpha: 0.22)
              : const Color(0xFFCCFBF1),
          width: 1,
        ),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: AppColors.of(context)
                      .tertiaryFixed
                      .withValues(alpha: 0.08),
                  blurRadius: 30,
                  offset: const Offset(0, 8),
                ),
              ]
            : const [],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Glowing Cyan Dot + TOTAL PROTECTION UMBRELLA + Shield Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.of(context).tertiaryFixed
                          : const Color(0xFF0F766E),
                      shape: BoxShape.circle,
                      boxShadow: isDark
                          ? [
                              BoxShadow(
                                color: AppColors.of(context)
                                    .tertiaryFixed
                                    .withValues(alpha: 0.8),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ]
                          : const [],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'TOTAL FAMILY COVER',
                    style: AppTypography.caption(
                      color: isDark
                          ? AppColors.of(context).textMuted
                          : const Color(0xFF0F766E),
                    ).copyWith(
                      fontSize: 10,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.shield_outlined,
                color: isDark
                    ? AppColors.tertiaryFixedDim
                    : const Color(0xFF0F766E),
                size: 18,
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Master Metric: Dynamic ₹X Cr / ₹Y L
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                mainNumber,
                style: AppTypography.displayLg(
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ).copyWith(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 8),
                Text(
                  unit,
                  style: TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    color: AppColors.of(context).tertiaryFixed,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 8),

          // Coverage Badge: 👥 X Family Members Covered
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.of(context).ghostBorder,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.groups_outlined,
                  size: 14,
                  color: AppColors.limeText(context),
                ),
                const SizedBox(width: 6),
                Text(
                  overview.coveredFamilyMembersCount > 0
                      ? '${overview.coveredFamilyMembersCount} Family Members Covered'
                      : 'No Members Currently Insured',
                  style: AppTypography.caption(
                    color: AppColors.of(context).textMuted,
                  ).copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 3 Bottom Telemetry Columns: Annual Cost | Next Renewal | Active Policies
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0A0E12) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? AppColors.of(context).ghostBorder
                    : const Color(0xFFCCFBF1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 1. Annual Cost
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Annual Premium',
                        style: AppTypography.caption(
                          color: AppColors.of(context).textMuted,
                        ).copyWith(fontSize: 10),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        CurrencyFormatter.formatInr(overview.annualCostTotal),
                        style: AppTypography.headlineSm(
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF0F172A),
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${overview.monthlyCostEquivalent.toInt()}/mo',
                        style: AppTypography.caption(
                          color: AppColors.of(context).textMuted,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),

                // 2. Next Renewal
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Next Renewal',
                        style: AppTypography.caption(
                          color: AppColors.of(context).textMuted,
                        ).copyWith(fontSize: 10),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        overview.nextCycleText,
                        style: AppTypography.headlineSm(
                          color: isDark
                              ? AppColors.of(context).tertiaryFixed
                              : const Color(0xFF0369A1),
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        overview.nextCycleStatus,
                        style: AppTypography.caption(
                          color: AppColors.of(context).textMuted,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),

                // 3. Active Policies
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Policies',
                        style: AppTypography.caption(
                          color: AppColors.of(context).textMuted,
                        ).copyWith(fontSize: 10),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${overview.policies.length} Active',
                        style: AppTypography.headlineSm(
                          color: isDark
                              ? AppColors.limeText(context)
                              : const Color(0xFF15803D),
                          fontWeight: FontWeight.w700,
                        ).copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Live Protection',
                        style: AppTypography.caption(
                          color: AppColors.of(context).textMuted,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
