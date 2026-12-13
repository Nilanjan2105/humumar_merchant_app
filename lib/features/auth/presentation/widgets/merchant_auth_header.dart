import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import 'merchant_store_illustration.dart';

/// Curved Crimson header matching the Humumar Merchant design:
/// - Crimson Red (#E23744) banner with smooth downward arc
/// - Golden Yellow (#FFC107) "HUMUMAR" branding + curved underline swoosh
/// - "Merchant" pill badge
/// - Optional back arrow and corner storefront illustration (Create Account screen)
class MerchantAuthHeader extends StatelessWidget {
  const MerchantAuthHeader({
    super.key,
    this.showBackButton = false,
    this.showCornerStore = false,
    this.onBack,
  });

  final bool showBackButton;
  final bool showCornerStore;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return ClipPath(
      clipper: _HeaderCurveClipper(),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary,
              AppColors.primaryContainer,
            ],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Subtle ambient highlight circles (matching Customer App AuthHeader)
            Positioned(
              top: -45,
              right: -35,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -25,
              left: -30,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // Corner Store Illustration on Create Account screen
            if (showCornerStore)
              Positioned(
                right: 14,
                bottom: 24,
                child: SizedBox(
                  width: 82,
                  height: 76,
                  child: const MerchantStoreIllustration(compact: true),
                ),
              ),

            // Main Header Content
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimensions.margin,
                topPadding + 14,
                AppDimensions.margin,
                40,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 32,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: showBackButton
                          ? IconButton(
                              onPressed:
                                  onBack ?? () => Navigator.of(context).maybePop(),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  // Golden Yellow "HUMUMAR" Logo + Swoosh
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'HUMUMAR',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            height: 1.05,
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SizedBox(
                          width: 120,
                          height: 8,
                          child: CustomPaint(
                            painter: _GoldenSwooshPainter(),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // "Merchant" Capsule Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.18),
                            borderRadius: AppDimensions.roundedFull,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            'Merchant',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 34);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 24,
      size.width,
      size.height - 34,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _GoldenSwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(4, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.5,
        -size.height * 0.3,
        size.width - 4,
        size.height * 0.75,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
