import 'package:flutter/material.dart';
import '../models/conjoined_event_summary.dart';
import '../theme/app_colors.dart';
import 'active_event_snapshot_card.dart';

class ActiveEventsCarousel extends StatefulWidget {
  final List<ConjoinedEventSummary> events;
  final void Function(ConjoinedEventSummary event) onBreakdownTap;

  const ActiveEventsCarousel({
    super.key,
    required this.events,
    required this.onBreakdownTap,
  });

  @override
  State<ActiveEventsCarousel> createState() => _ActiveEventsCarouselState();
}

class _ActiveEventsCarouselState extends State<ActiveEventsCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.events.isEmpty) {
      return const ActiveEventSnapshotCard(event: null);
    }

    if (widget.events.length == 1) {
      final event = widget.events.first;
      return ActiveEventSnapshotCard(
        event: event,
        onBreakdownTap: () => widget.onBreakdownTap(event),
      );
    }

    final isLight = Theme.of(context).brightness == Brightness.light;
    final activeDotColor =
        isLight ? const Color(0xFF7D01B1) : AppColors.of(context).secondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 176,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.events.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final event = widget.events[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: ActiveEventSnapshotCard(
                  event: event,
                  onBreakdownTap: () => widget.onBreakdownTap(event),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.events.length, (index) {
            final isActive = index == _currentPage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isActive ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: isActive
                    ? activeDotColor
                    : AppColors.of(context).textMuted.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(9999),
              ),
            );
          }),
        ),
      ],
    );
  }
}
