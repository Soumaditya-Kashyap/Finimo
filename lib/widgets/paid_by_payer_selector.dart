import 'package:flutter/material.dart';
import '../models/family_member.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class PaidByPayerSelector extends StatelessWidget {
  final List<FamilyMember> members;
  final String selectedMemberId;
  final ValueChanged<String> onSelected;
  final String title;
  final String subtitle;
  final Color? activeColor;

  const PaidByPayerSelector({
    super.key,
    required this.members,
    required this.selectedMemberId,
    required this.onSelected,
    this.title = 'Paid By',
    this.subtitle = 'Family Account',
    this.activeColor,
  });

  String _formatRole(FamilyMember member) {
    if (member.role != null && member.role!.trim().isNotEmpty) {
      final r = member.role!.trim();
      return r[0].toUpperCase() + r.substring(1).toLowerCase();
    }
    switch (member.relationType) {
      case MemberRelation.admin:
        return 'Primary';
      case MemberRelation.spouse:
        return 'Spouse';
      case MemberRelation.child:
        return 'Child';
      case MemberRelation.parent:
        return 'Parent';
      case MemberRelation.sibling:
        return 'Sibling';
      case MemberRelation.self:
        return 'Self';
      case MemberRelation.other:
        return 'Member';
    }
  }

  Color _getAvatarBg(BuildContext context, int index) {
    final palette = [
      AppColors.secondaryContainer,
      AppColors.of(context).surface03,
      Color(0xFF1E293B),
      Color(0xFF282828),
      Color(0xFF1A3322),
    ];
    return palette[index % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title Lockup
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTypography.labelMd(
                color: AppColors.of(context).textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              subtitle,
              style: AppTypography.labelSm(
                color: (Theme.of(context).brightness == Brightness.light &&
                        activeColor == AppColors.primaryFixed)
                    ? const Color(0xFF15803D)
                    : (activeColor ?? AppColors.limeText(context)),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        if (members.isEmpty)
          _buildPayerCard(context, memberId: 'self',
            name: 'Self',
            role: 'Primary',
            initial: 'U',
            isSelected: true,
            avatarBg: AppColors.secondaryContainer,
          )
        else if (members.length <= 2)
          Row(
            children: [
              for (int i = 0; i < members.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _buildPayerCard(context, memberId: members[i].id,
                    name: members[i].name,
                    role: _formatRole(members[i]),
                    initial: members[i].initial,
                    isSelected: selectedMemberId == members[i].id,
                    avatarBg: _getAvatarBg(context, i),
                  ),
                ),
              ],
            ],
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (int i = 0; i < members.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  SizedBox(
                    width: 160,
                    child: _buildPayerCard(context, memberId: members[i].id,
                      name: members[i].name,
                      role: _formatRole(members[i]),
                      initial: members[i].initial,
                      isSelected: selectedMemberId == members[i].id,
                      avatarBg: _getAvatarBg(context, i),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPayerCard(BuildContext context, {
    required String memberId,
    required String name,
    required String role,
    required String initial,
    required bool isSelected,
    required Color avatarBg,
  }) {
    return InkWell(
      onTap: () => onSelected(memberId),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.of(context).surface02 : AppColors.of(context).surface01,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? (activeColor ?? AppColors.limeText(context)).withValues(alpha: 0.3)
                : AppColors.of(context).ghostBorder,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: (activeColor ?? AppColors.limeText(context)).withValues(alpha: 0.12),
                    blurRadius: 16,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Avatar with colored border if selected
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: avatarBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? (activeColor ?? AppColors.limeText(context)) : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  initial,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Name and role
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMd(
                      color: AppColors.of(context).textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySm(
                      color: isSelected
                          ? ((Theme.of(context).brightness == Brightness.light &&
                                  activeColor == AppColors.primaryFixed)
                              ? const Color(0xFF15803D)
                              : (activeColor ?? AppColors.limeText(context)))
                          : AppColors.of(context).textMuted,
                    ).copyWith(
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            // Radio check indicator
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected
                  ? (activeColor ?? AppColors.limeText(context))
                  : AppColors.of(context).textMuted.withValues(alpha: 0.4),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
