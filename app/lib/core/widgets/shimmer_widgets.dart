import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smart_qr_billing/core/config/theme.dart';

/// Shimmer base color and highlight for the dark theme.
const _shimmerBase = AppTheme.darkSurface;
final _shimmerHighlight = AppTheme.darkCard.withOpacity(0.8);

/// Wraps children in a Shimmer effect for the dark theme.
class ShimmerWrap extends StatelessWidget {
  final Widget child;
  const ShimmerWrap({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _shimmerBase,
      highlightColor: _shimmerHighlight,
      child: child,
    );
  }
}

/// A rounded shimmer box used as a building block.
class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppTheme.radiusSm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

/// Shimmer placeholder for a single stat/metric card (dashboard).
class ShimmerStatCard extends StatelessWidget {
  const ShimmerStatCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWrap(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: AppTheme.darkBorder.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShimmerBox(width: 40, height: 40),
            const SizedBox(height: AppTheme.spaceMd),
            const ShimmerBox(width: 80, height: 28),
            const SizedBox(height: AppTheme.spaceSm),
            ShimmerBox(width: 100, height: 14, borderRadius: AppTheme.radiusXs),
          ],
        ),
      ),
    );
  }
}

/// Shimmer placeholder for a 2×2 grid of stat cards.
class ShimmerStatGrid extends StatelessWidget {
  const ShimmerStatGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.1,
      children: const [
        ShimmerStatCard(),
        ShimmerStatCard(),
        ShimmerStatCard(),
        ShimmerStatCard(),
      ],
    );
  }
}

/// Shimmer placeholder for a product/order list tile.
class ShimmerListTile extends StatelessWidget {
  const ShimmerListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWrap(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(color: AppTheme.darkBorder.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const ShimmerBox(width: 48, height: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 140, height: 14, borderRadius: AppTheme.radiusXs),
                  const SizedBox(height: 8),
                  ShimmerBox(width: 90, height: 12, borderRadius: AppTheme.radiusXs),
                ],
              ),
            ),
            const ShimmerBox(width: 60, height: 16),
          ],
        ),
      ),
    );
  }
}

/// Shimmer list of N tiles for a full-screen loading state.
class ShimmerList extends StatelessWidget {
  final int itemCount;
  const ShimmerList({super.key, this.itemCount = 6});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (_, __) => const ShimmerListTile(),
    );
  }
}

/// Shimmer placeholder for an inventory row with a progress bar.
class ShimmerInventoryTile extends StatelessWidget {
  const ShimmerInventoryTile({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWrap(
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(color: AppTheme.darkBorder.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const ShimmerBox(width: 4, height: 48, borderRadius: 2),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 120, height: 14, borderRadius: AppTheme.radiusXs),
                  const SizedBox(height: 8),
                  ShimmerBox(width: 80, height: 12, borderRadius: AppTheme.radiusXs),
                ],
              ),
            ),
            const ShimmerBox(width: 80, height: 10),
          ],
        ),
      ),
    );
  }
}
