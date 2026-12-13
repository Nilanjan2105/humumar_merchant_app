import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Vector merchant storefront illustration used on:
/// - Create Account header (compact mode)
/// - Login screen hero (with city skyline, delivery boxes, and location pin)
/// - Merchant Profile store thumbnail (thumbnail mode)
class MerchantStoreIllustration extends StatelessWidget {
  const MerchantStoreIllustration({
    super.key,
    this.compact = false,
    this.showLocationPin = false,
    this.showSkyline = false,
  });

  final bool compact;
  final bool showLocationPin;
  final bool showSkyline;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StorefrontPainter(
        compact: compact,
        showLocationPin: showLocationPin,
        showSkyline: showSkyline,
      ),
      size: Size.infinite,
    );
  }
}

class _StorefrontPainter extends CustomPainter {
  _StorefrontPainter({
    required this.compact,
    required this.showLocationPin,
    required this.showSkyline,
  });

  final bool compact;
  final bool showLocationPin;
  final bool showSkyline;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Optional subtle city skyline silhouette behind store
    if (showSkyline) {
      final skylinePaint = Paint()..color = const Color(0xFFF3ECE9);
      final buildings = [
        Rect.fromLTWH(w * 0.04, h * 0.25, w * 0.11, h * 0.65),
        Rect.fromLTWH(w * 0.13, h * 0.14, w * 0.10, h * 0.76),
        Rect.fromLTWH(w * 0.76, h * 0.18, w * 0.09, h * 0.72),
        Rect.fromLTWH(w * 0.84, h * 0.30, w * 0.12, h * 0.60),
      ];
      for (final b in buildings) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(b, const Radius.circular(4)),
          skylinePaint,
        );
      }

      // Ground strip
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.02, h * 0.88, w * 0.96, h * 0.06),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFFEFE6E2),
      );
    }

    // Store bounds centered
    final storeW = compact ? w * 0.88 : w * 0.44;
    final storeLeft = (w - storeW) / 2;
    final roofTop = compact ? h * 0.08 : h * 0.10;
    final awningTop = compact ? h * 0.18 : h * 0.20;
    final awningH = compact ? h * 0.22 : h * 0.20;
    final bodyTop = awningTop + awningH * 0.75;
    final bodyBottom = compact ? h * 0.94 : h * 0.89;

    // 2. Store Base Building
    final wallPaint = Paint()..color = const Color(0xFFFFF6EE);
    final wallRect = RRect.fromRectAndCorners(
      Rect.fromLTRB(
        storeLeft + storeW * 0.06,
        bodyTop,
        storeLeft + storeW * 0.94,
        bodyBottom,
      ),
      bottomLeft: const Radius.circular(4),
      bottomRight: const Radius.circular(4),
    );
    canvas.drawRRect(wallRect, wallPaint);
    canvas.drawRRect(
      wallRect,
      Paint()
        ..color = const Color(0xFFE6D5C8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Roof cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          storeLeft + storeW * 0.04,
          roofTop,
          storeW * 0.92,
          awningTop - roofTop + 4,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFDFC8B8),
    );

    // 3. Large Storefront Window (left) & Crimson Door (right)
    final windowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        storeLeft + storeW * 0.14,
        bodyTop + (bodyBottom - bodyTop) * 0.22,
        storeW * 0.40,
        (bodyBottom - bodyTop) * 0.50,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      windowRect,
      Paint()..color = const Color(0xFFFFD8A8),
    );
    canvas.drawRRect(
      windowRect,
      Paint()
        ..color = const Color(0xFF9E5A47)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Door
    final doorRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(
        storeLeft + storeW * 0.62,
        bodyTop + (bodyBottom - bodyTop) * 0.22,
        storeW * 0.24,
        (bodyBottom - bodyTop) * 0.78,
      ),
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
    );
    canvas.drawRRect(doorRect, Paint()..color = const Color(0xFFAD202C));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          storeLeft + storeW * 0.66,
          bodyTop + (bodyBottom - bodyTop) * 0.30,
          storeW * 0.16,
          (bodyBottom - bodyTop) * 0.28,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFFFE6C7),
    );

    // 4. Striped Red & White Awning
    const stripeCount = 6;
    final awningLeft = storeLeft;
    final stripeW = storeW / stripeCount;
    for (int i = 0; i < stripeCount; i++) {
      final isRed = i.isEven;
      final sx = awningLeft + i * stripeW;
      final stripeRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(sx, awningTop, stripeW + 0.5, awningH),
        topLeft: i == 0 ? const Radius.circular(4) : Radius.zero,
        topRight:
            i == stripeCount - 1 ? const Radius.circular(4) : Radius.zero,
        bottomLeft: const Radius.circular(6),
        bottomRight: const Radius.circular(6),
      );
      canvas.drawRRect(
        stripeRect,
        Paint()..color = isRed ? const Color(0xFFC92A37) : Colors.white,
      );
    }

    // 5. Cardboard Parcel Boxes on Bottom-Left
    final boxX = compact ? storeLeft + storeW * 0.08 : storeLeft - storeW * 0.16;
    final boxY = bodyBottom - (compact ? h * 0.24 : h * 0.22);
    final boxW = compact ? storeW * 0.28 : storeW * 0.24;
    final boxH = compact ? h * 0.24 : h * 0.22;

    final boxRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(boxX, boxY, boxW, boxH),
      const Radius.circular(3),
    );
    canvas.drawRRect(boxRect, Paint()..color = const Color(0xFFF4B860));
    canvas.drawRRect(
      boxRect,
      Paint()
        ..color = const Color(0xFFD99335)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // Box tape
    canvas.drawRect(
      Rect.fromLTWH(boxX + boxW * 0.36, boxY, boxW * 0.28, boxH * 0.42),
      Paint()..color = const Color(0xFFFFDC9E),
    );

    if (!compact) {
      // Smaller side box
      final smallBoxRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          boxX + boxW * 0.72,
          bodyBottom - boxH * 0.72,
          boxW * 0.72,
          boxH * 0.72,
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(smallBoxRect, Paint()..color = const Color(0xFFE8A248));
    }

    // 6. Optional Crimson Location Pin on Right (Login Hero)
    if (showLocationPin) {
      final pinCenter = Offset(storeLeft + storeW * 0.98, bodyBottom - h * 0.26);
      final pinRadius = h * 0.14;

      final pinPath = Path()
        ..moveTo(pinCenter.dx, pinCenter.dy + pinRadius * 1.65)
        ..quadraticBezierTo(
          pinCenter.dx - pinRadius * 1.1,
          pinCenter.dy + pinRadius * 0.5,
          pinCenter.dx - pinRadius,
          pinCenter.dy,
        )
        ..arcToPoint(
          Offset(pinCenter.dx + pinRadius, pinCenter.dy),
          radius: Radius.circular(pinRadius),
        )
        ..quadraticBezierTo(
          pinCenter.dx + pinRadius * 1.1,
          pinCenter.dy + pinRadius * 0.5,
          pinCenter.dx,
          pinCenter.dy + pinRadius * 1.65,
        )
        ..close();

      canvas.drawPath(pinPath, Paint()..color = AppColors.primary);
      canvas.drawCircle(
        pinCenter,
        pinRadius * 0.42,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StorefrontPainter oldDelegate) {
    return oldDelegate.compact != compact ||
        oldDelegate.showLocationPin != showLocationPin ||
        oldDelegate.showSkyline != showSkyline;
  }
}
