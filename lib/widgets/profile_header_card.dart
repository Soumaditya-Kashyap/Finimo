import 'package:flutter/material.dart';
import '../models/user_profile_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class ProfileHeaderCard extends StatelessWidget {
  final UserProfileData profile;

  const ProfileHeaderCard({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final greenAccent = isLight ? const Color(0xFF15803D) : AppColors.primaryFixed;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.of(context).surface01,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.of(context).ghostBorder,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Clean Architectural Avatar + Name/Email/Role
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Clean Avatar circle (no tacky AI-slop fuzzy halo, no awkward floating dot)
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isLight
                      ? const Color(0xFF064E3B)
                      : AppColors.of(context).surface02,
                  border: Border.all(
                    color: isLight
                        ? const Color(0xFF064E3B)
                        : AppColors.of(context).ghostBorder,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    profile.initials,
                    style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      color: isLight
                          ? const Color(0xFFA3E635)
                          : AppColors.primaryFixed,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Name, Role Badge, Email, Verification
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.fullName,
                            style: AppTypography.headlineSm(
                              color: AppColors.of(context).textPrimary,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 18),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Role Pill Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F3035),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.tertiaryFixedDim.withValues(alpha: 0.3),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            profile.roleBadge,
                            style: const TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              color: AppColors.tertiaryFixed,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.email,
                      style: AppTypography.bodySm(
                        color: AppColors.of(context).textMuted,
                      ).copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 13,
                          color: greenAccent,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Primary Account Owner',
                          style: AppTypography.bodySm(
                            color: greenAccent,
                          ).copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (profile.finimoId.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Text(
                            '· ID ${profile.finimoId}',
                            style: AppTypography.caption(
                              color: AppColors.of(context).textMuted,
                            ).copyWith(fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Bottom telemetry bar: ACCOUNT STATUS & DEVICE SESSION
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.of(context).surface02,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.of(context).ghostBorder,
              ),
            ),
            child: Row(
              children: [
                // Account Status
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ACCOUNT STATUS',
                        style: AppTypography.caption(
                          color: AppColors.of(context).textMuted,
                        ).copyWith(
                          fontSize: 10,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: greenAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            profile.syncState,
                            style: AppTypography.headlineSm(
                              color: greenAccent,
                              fontWeight: FontWeight.w700,
                            ).copyWith(fontSize: 15),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Divider line
                Container(
                  width: 1,
                  height: 30,
                  color: AppColors.of(context).ghostBorder,
                ),
                const SizedBox(width: 16),

                // Device Session
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DEVICE SESSION',
                        style: AppTypography.caption(
                          color: AppColors.of(context).textMuted,
                        ).copyWith(
                          fontSize: 10,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.sessionNode,
                        style: AppTypography.bodyMd(
                          color: AppColors.of(context).textPrimary,
                          fontWeight: FontWeight.w600,
                        ).copyWith(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
