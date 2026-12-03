import 'package:flutter/material.dart';
import '../models/family_member.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Simplified 3-segment scope toggle bar for HomeScreen:
/// - **Family**: Combined household view (`selectedMemberId == null`)
/// - **You**: Logged-in / primary self member view
/// - **Others ▾**: Shown only when other family members exist; opens member picker
class FamilyOrbitSelector extends StatelessWidget {
  final List<FamilyMember> members;
  final String selectedLabel;
  final String? selectedMemberId;
  final VoidCallback? onTap;
  final ValueChanged<FamilyMember?>? onScopeChanged;

  const FamilyOrbitSelector({
    super.key,
    required this.members,
    this.selectedLabel = 'Family (All)',
    this.selectedMemberId,
    this.onTap,
    this.onScopeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    FamilyMember? selfMember;
    for (final m in members) {
      if (m.relationType == MemberRelation.self) {
        selfMember = m;
        break;
      }
    }
    selfMember ??= members.isNotEmpty ? members.first : null;

    final otherMembers = selfMember == null
        ? <FamilyMember>[]
        : members.where((m) => m.id != selfMember!.id).toList();

    final isFamilySelected = selectedMemberId == null;
    final isSelfSelected = !isFamilySelected &&
        selfMember != null &&
        selectedMemberId == selfMember.id;
    final isOtherSelected = !isFamilySelected && !isSelfSelected;

    FamilyMember? selectedOther;
    if (isOtherSelected) {
      for (final m in otherMembers) {
        if (m.id == selectedMemberId) {
          selectedOther = m;
          break;
        }
      }
    }

    final selfFirstName = selfMember != null
        ? selfMember.name.trim().split(' ').first
        : '';
    final youLabel =
        selfFirstName.isNotEmpty && selfFirstName.length <= 10
            ? 'You ($selfFirstName)'
            : 'You';

    final otherLabel = selectedOther != null
        ? selectedOther.name.trim().split(' ').first
        : 'Others';

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surface01,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.ghostBorder, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSegmentTab(
              context: context,
              palette: palette,
              label: 'Family',
              icon: Icons.group_rounded,
              isSelected: isFamilySelected,
              onTap: () => onScopeChanged?.call(null),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildSegmentTab(
              context: context,
              palette: palette,
              label: youLabel,
              icon: Icons.person_rounded,
              isSelected: isSelfSelected,
              onTap: selfMember == null
                  ? null
                  : () => onScopeChanged?.call(selfMember),
            ),
          ),
          if (otherMembers.isNotEmpty) ...[
            const SizedBox(width: 4),
            Expanded(
              child: _buildSegmentTab(
                context: context,
                palette: palette,
                label: otherLabel,
                icon: Icons.people_outline_rounded,
                hasDropdown: true,
                isSelected: isOtherSelected,
                onTap: onTap,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSegmentTab({
    required BuildContext context,
    required FinimoPalette palette,
    required String label,
    required IconData icon,
    required bool isSelected,
    bool hasDropdown = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryFixed : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? palette.onPrimaryFixed : palette.textMuted,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMd(
                  color:
                      isSelected ? palette.onPrimaryFixed : palette.textMuted,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ).copyWith(fontSize: 12.5),
              ),
            ),
            if (hasDropdown) ...[
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: isSelected ? palette.onPrimaryFixed : palette.textMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
