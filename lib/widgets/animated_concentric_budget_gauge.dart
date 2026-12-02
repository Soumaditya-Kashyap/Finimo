import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/targets_dashboard_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/currency_formatter.dart';

class AnimatedConcentricBudgetGauge extends StatefulWidget {
  final TargetsDashboardData data;
  final bool isActive;

  const AnimatedConcentricBudgetGauge({
    super.key,
    required this.data,
    this.isActive = true,
  });

  @override
  State<AnimatedConcentricBudgetGauge> createState() =>
      _AnimatedConcentricBudgetGaugeState();
}

class _AnimatedConcentricBudgetGaugeState
    extends State<AnimatedConcentricBudgetGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _curveAnimation;

  @override
  void initState() {
    super.initState();
    // Smooth 1.3s ease-out animation lasting approximately 1.2–1.5s
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _curveAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    if (widget.isActive) {
      _animController.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedConcentricBudgetGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger animation every time the user navigates to this page!
    if (widget.isActive && (!oldWidget.isActive || widget.data != oldWidget.data)) {
      _animController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface01,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.of(context).ghostBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Ambient Radial Glows (top-right lime glow, bottom-left cyan glow)
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.limeText(context).withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.of(context).tertiaryFixed.withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Column(
            children: [
              // Top Status Pill: Dynamic Pacing / No Budget Status
              Builder(
                builder: (context) {
                  final hasBudget =
                      widget.data.hasMasterBudget && widget.data.safeCapAmount > 0;
                  final (statusText, statusColor) = !hasBudget
                      ? ('NO MASTER BUDGET SET (${widget.data.daysLeft} DAYS LEFT)',
                          AppColors.of(context).textMuted)
                      : widget.data.budgetRemainingPct <= 0
                          ? ('BUDGET EXCEEDED', AppColors.of(context).dangerCoral)
                          : widget.data.budgetRemainingPct <= 20
                              ? ('CAUTION (LOW BUFFER)', const Color(0xFFFF9500))
                              : ('ON TRACK (${widget.data.daysLeft} DAYS LEFT)',
                                  AppColors.limeText(context));

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).surface02,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: statusColor.withValues(alpha: 0.8),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          statusText,
                          style: AppTypography.labelSm(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ).copyWith(
                            letterSpacing: 0.8,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 22),

              // Animated Dual Concentric Arcs Gauge with Center Text
              SizedBox(
                width: 230,
                height: 230,
                child: AnimatedBuilder(
                  animation: _curveAnimation,
                  builder: (context, child) {
                    final progress = _curveAnimation.value;
                    final hasBudget =
                        widget.data.hasMasterBudget && widget.data.safeCapAmount > 0;

                    return CustomPaint(
                      painter: _ConcentricGaugePainter(
                        runwayProgress: widget.data.runwayProgress * progress,
                        pacingProgress: widget.data.pacingProgress * progress,
                        trackColor: AppColors.of(context).surface02,
                        runwayColor: AppColors.of(context).tertiaryFixed,
                        pacingColor: AppColors.limeText(context),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              hasBudget
                                  ? '${(widget.data.budgetRemainingPct * progress).round()}%'
                                  : '0%',
                              style: AppTypography.displayLg(
                                color: AppColors.of(context).textPrimary,
                              ).copyWith(
                                fontSize: 44,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.2,
                              ),
                            ),
                            Text(
                              hasBudget ? 'BUDGET REMAINING' : 'NO MASTER BUDGET',
                              style: AppTypography.labelSm(
                                color: AppColors.of(context).textMuted,
                                fontWeight: FontWeight.w700,
                              ).copyWith(
                                fontSize: 9.5,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hasBudget
                                  ? '${CurrencyFormatter.formatInr(widget.data.budgetRemainingAmount)} left'
                                  : 'Set cap below to activate',
                              style: AppTypography.labelMd(
                                color: hasBudget
                                    ? AppColors.limeText(context)
                                    : AppColors.of(context).textMuted,
                                fontWeight: FontWeight.w600,
                              ).copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Micro Legend & Safe Cap Bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.of(context).surface02.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.limeText(context),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Spend Speed',
                          style: AppTypography.bodySm(color: AppColors.of(context).textPrimary),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.of(context).tertiaryFixed,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Budget Left',
                          style: AppTypography.bodySm(color: AppColors.of(context).textPrimary),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          'Safe Limit: ',
                          style: AppTypography.bodySm(color: AppColors.of(context).textMuted),
                        ),
                        Text(
                          CurrencyFormatter.formatInr(widget.data.safeCapAmount),
                          style: AppTypography.bodySm(
                            color: AppColors.of(context).textPrimary,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConcentricGaugePainter extends CustomPainter {
  final double runwayProgress; // Outer Cyber Cyan
  final double pacingProgress; // Inner Electric Lime
  final Color trackColor;
  final Color runwayColor;
  final Color pacingColor;

  _ConcentricGaugePainter({
    required this.runwayProgress,
    required this.pacingProgress,
    required this.trackColor,
    required this.runwayColor,
    required this.pacingColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 10.0;
    final outerRadius = (size.width / 2) - strokeWidth;
    final innerRadius = outerRadius - 16.0;

    // Background track paint
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw background tracks
    canvas.drawCircle(center, outerRadius, trackPaint);
    canvas.drawCircle(center, innerRadius, trackPaint);

    // Starting from top-center (-90 degrees / -pi / 2)
    const startAngle = -math.pi / 2;

    // Outer Arc: Cyber Cyan (Runway)
    if (runwayProgress > 0) {
      final outerPaint = Paint()
        ..color = runwayColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * runwayProgress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        startAngle,
        sweepAngle,
        false,
        outerPaint,
      );
    }

    // Inner Arc: Electric Lime (Pacing)
    if (pacingProgress > 0) {
      final innerPaint = Paint()
        ..color = pacingColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * math.pi * pacingProgress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: innerRadius),
        startAngle,
        sweepAngle,
        false,
        innerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ConcentricGaugePainter oldDelegate) {
    return oldDelegate.runwayProgress != runwayProgress ||
        oldDelegate.pacingProgress != pacingProgress;
  }
}
