import 'package:flutter/material.dart';
import '../models/transaction_category.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class CategorySelectorGrid extends StatelessWidget {
  final List<TransactionCategory> categories;
  final String selectedCategoryId;
  final ValueChanged<String> onSelected;
  final Color? activeColor;

  const CategorySelectorGrid({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Category',
              style: AppTypography.labelMd(
                color: AppColors.of(context).textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (categories.isNotEmpty)
              Text(
                '${categories.length} available',
                style: AppTypography.labelSm(
                  color: AppColors.of(context).textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),

        if (categories.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.of(context).surface01,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.of(context).ghostBorder),
            ),
            child: Text(
              'No categories found',
              style: TextStyle(color: AppColors.of(context).textMuted, fontSize: 13),
            ),
          )
        else
          // Dynamic Grid of Category Pills
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 2.2,
            ),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = selectedCategoryId == cat.id;

              return InkWell(
                onTap: () => onSelected(cat.id),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColors.of(context).surface02 : AppColors.of(context).surface01,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? (activeColor ?? AppColors.limeText(context)) : AppColors.of(context).ghostBorder,
                      width: 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: (activeColor ?? AppColors.limeText(context)).withValues(alpha: 0.12),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        cat.icon,
                        size: 15,
                        color: isSelected
                            ? ((Theme.of(context).brightness == Brightness.light &&
                                    activeColor == AppColors.primaryFixed)
                                ? const Color(0xFF15803D)
                                : (activeColor ?? AppColors.limeText(context)))
                            : cat.iconColor,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          cat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm(
                            color: isSelected
                                ? ((Theme.of(context).brightness == Brightness.light &&
                                        activeColor == AppColors.primaryFixed)
                                    ? const Color(0xFF15803D)
                                    : (activeColor ?? AppColors.limeText(context)))
                                : AppColors.of(context).textPrimary,
                            fontWeight: FontWeight.w600,
                          ).copyWith(
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
