import 'package:flutter/material.dart';

/// A pulsing placeholder card shown while a list loads.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key});

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Derived from the scheme rather than a fixed grey, which was invisible
    // against the dark theme's surfaces.
    final baseColor = cs.onSurface.withValues(alpha: 0.08);

    Widget bar({required double height, double? width, double radius = 6}) =>
        Container(
          height: height,
          width: width ?? double.infinity,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return FadeTransition(
      opacity: _pulse,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: baseColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(height: 14, width: 140, radius: 7),
                    const SizedBox(height: 10),
                    bar(height: 12),
                    const SizedBox(height: 6),
                    bar(height: 12, width: 180),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              bar(height: 22, width: 22, radius: 4),
            ],
          ),
        ),
      ),
    );
  }
}

/// A non-scrollable column of skeleton cards, used as a list's loading state.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      itemBuilder: (_, _) => const SkeletonCard(),
    );
  }
}
