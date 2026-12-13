import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../router/route_paths.dart';
import '../theme/app_colors.dart';

/// Visual personality modes for the SecureShield X animated cat mascot.
enum CatCompanionMode {
  /// Sleek guardian cat that walks across the stage for new users / account creation.
  walkingNewUser,

  /// Extra-cute bouncy kitten that greets returning users and guides app features.
  kittenOldUserGuide,

  /// Alert sentinel cat for biometric / PIN / password recovery screens.
  securitySentinel,
}

/// Interactive step item used by the kitten guide to explain what's in the app & what to click.
class AppFeatureGuideItem {
  final String id;
  final String title;
  final String tabOrLocation;
  final String whatToClick;
  final String kittenTip;
  final String routePath;
  final IconData icon;
  final Color accentColor;

  const AppFeatureGuideItem({
    required this.id,
    required this.title,
    required this.tabOrLocation,
    required this.whatToClick,
    required this.kittenTip,
    required this.routePath,
    required this.icon,
    required this.accentColor,
  });
}

/// Default feature tour catalog explaining SecureShield X features and where to tap.
const List<AppFeatureGuideItem> kDefaultKittenFeatureGuide = [
  AppFeatureGuideItem(
    id: 'home_scan',
    title: 'Security Shield & Quick Scan',
    tabOrLocation: 'Bottom Tab: Shield',
    whatToClick: 'Click "Quick Scan (15s)" or "Network Shield" card',
    kittenTip:
        'Meow! Start on the Shield tab! Tap "Quick Scan (15s)" to inspect all apps, check your /100 safety score, and spot risky Wi-Fi networks.',
    routePath: RoutePaths.home,
    icon: Icons.shield_rounded,
    accentColor: AppColors.primary,
  ),
  AppFeatureGuideItem(
    id: 'app_analysis',
    title: 'App Analysis & Permission Guard',
    tabOrLocation: 'Bottom Tab: Apps',
    whatToClick: 'Click "Apps" tab -> tap any app or "Permission Guard"',
    kittenTip:
        'Purr-tect your privacy! Open the Apps tab to see which apps sneakily use your Camera, Mic, Location, or SMS, and Quarantine risky ones!',
    routePath: RoutePaths.apps,
    icon: Icons.apps_rounded,
    accentColor: AppColors.secondary,
  ),
  AppFeatureGuideItem(
    id: 'ai_cyber',
    title: 'AI Cyber Agent & Voice Hub',
    tabOrLocation: 'Bottom Tab: AI Cyber',
    whatToClick: 'Click "AI Cyber" -> tap prompt chips or Voice Mic',
    kittenTip:
        'Need smart help? Tap "AI Cyber" to chat with our autonomous security agent—ask it to scan apps, block harmful networks, or auto-fix threats!',
    routePath: RoutePaths.aiChat,
    icon: Icons.auto_awesome_rounded,
    accentColor: Color(0xFFEC4899),
  ),
  AppFeatureGuideItem(
    id: 'fraud_portal',
    title: 'Cyber Fraud & Scam Portal',
    tabOrLocation: 'Bottom Tab: Fraud',
    whatToClick: 'Click "Fraud" -> tap Phishing, UPI Fraud, or Vault',
    kittenTip:
        'Got a scam SMS or fake UPI link? Click the Fraud tab to lock screenshots in Evidence Vault and auto-generate cybercrime complaints!',
    routePath: RoutePaths.fraudReporting,
    icon: Icons.report_problem_rounded,
    accentColor: AppColors.riskCritical,
  ),
  AppFeatureGuideItem(
    id: 'hub_55',
    title: '55-Screen Security Hub',
    tabOrLocation: 'Bottom Tab: 55 Hub',
    whatToClick: 'Click "55 Hub" -> search Wi-Fi, Breach Checker, Settings',
    kittenTip:
        'Want everything? Tap "55 Hub" to unlock all 55 screens—Data Breach Checker, Wi-Fi Monitor, Device Health, Backup, & 16 Languages!',
    routePath: RoutePaths.appStructureHub,
    icon: Icons.grid_view_rounded,
    accentColor: Color(0xFFF59E0B),
  ),
];

/// Animated Cat & Kitten Companion widget drawn with crisp custom vector paths.
class AnimatedCatCompanion extends StatefulWidget {
  final CatCompanionMode mode;
  final String? speechText;
  final double height;
  final VoidCallback? onCatTap;

  const AnimatedCatCompanion({
    super.key,
    required this.mode,
    this.speechText,
    this.height = 148,
    this.onCatTap,
  });

  @override
  State<AnimatedCatCompanion> createState() => _AnimatedCatCompanionState();
}

class _AnimatedCatCompanionState extends State<AnimatedCatCompanion>
    with TickerProviderStateMixin {
  late final AnimationController _walkController;
  late final AnimationController _cycleController;
  late final AnimationController _blinkController;
  late final AnimationController _tapBounceController;

  bool _purrBoost = false;

  @override
  void initState() {
    super.initState();

    _walkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();

    _cycleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();

    _tapBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _walkController.dispose();
    _cycleController.dispose();
    _blinkController.dispose();
    _tapBounceController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _tapBounceController.forward(from: 0);
    setState(() => _purrBoost = !_purrBoost);
    widget.onCatTap?.call();
  }

  String get _defaultSpeech {
    switch (widget.mode) {
      case CatCompanionMode.walkingNewUser:
        return _purrBoost
            ? 'Purr-fect! I\'m ShieldCat — walking beside you to set up your safe new account!'
            : 'Meow! New here? Watch me walk you into SecureShield X—fill your details below to create your account!';
      case CatCompanionMode.kittenOldUserGuide:
        return _purrBoost
            ? 'Purr~ Welcome back, friend! Tap Login below or click any feature pill to see where to tap!'
            : 'Meow! Welcome back! Log in to your account & let me guide you through what\'s inside your app!';
      case CatCompanionMode.securitySentinel:
        return 'ShieldCat is guarding your vault! Verify below to unlock your cyber protection.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final speech = widget.speechText ?? _defaultSpeech;

    return GestureDetector(
      onTap: _handleTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: isDark
                ? [
                    AppColors.primary.withValues(alpha: 0.22),
                    AppColors.secondary.withValues(alpha: 0.14),
                    AppColors.darkSurface,
                  ]
                : [
                    AppColors.primary.withValues(alpha: 0.12),
                    AppColors.secondary.withValues(alpha: 0.10),
                    AppColors.lightSurface,
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: (widget.mode == CatCompanionMode.kittenOldUserGuide
                    ? AppColors.secondary
                    : AppColors.primary)
                .withValues(alpha: 0.4),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Stage Canvas
            SizedBox(
              height: widget.height,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _walkController,
                    _cycleController,
                    _blinkController,
                    _tapBounceController,
                  ]),
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _CatStagePainter(
                        mode: widget.mode,
                        walkProgress: _walkController.value,
                        cycleProgress: _cycleController.value,
                        blinkProgress: _blinkController.value,
                        tapBounce: Curves.elasticOut.transform(_tapBounceController.value),
                        purrBoost: _purrBoost,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
              ),
            ),

            // Speech Bubble Bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.28)
                    : Colors.white.withValues(alpha: 0.85),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(19)),
                border: Border(
                  top: BorderSide(
                    color: (isDark ? AppColors.darkBorder : AppColors.lightBorder)
                        .withValues(alpha: 0.6),
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      gradient: widget.mode == CatCompanionMode.kittenOldUserGuide
                          ? AppColors.safeGradient
                          : AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.mode == CatCompanionMode.kittenOldUserGuide
                          ? 'Mochi Kitten'
                          : 'ShieldCat',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        speech,
                        key: ValueKey(speech),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                      ),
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

class _CatStagePainter extends CustomPainter {
  final CatCompanionMode mode;
  final double walkProgress;
  final double cycleProgress;
  final double blinkProgress;
  final double tapBounce;
  final bool purrBoost;
  final bool isDark;

  const _CatStagePainter({
    required this.mode,
    required this.walkProgress,
    required this.cycleProgress,
    required this.blinkProgress,
    required this.tapBounce,
    required this.purrBoost,
    required this.isDark,
  });

  bool get _isBlinking => blinkProgress > 0.92 && blinkProgress < 0.97;

  @override
  void paint(Canvas canvas, Size size) {
    _paintBackgroundAtmosphere(canvas, size);

    final groundY = size.height * 0.80;
    _paintGroundPath(canvas, size, groundY);

    if (mode == CatCompanionMode.walkingNewUser) {
      _paintWalkingCat(canvas, size, groundY);
    } else if (mode == CatCompanionMode.kittenOldUserGuide) {
      _paintCuteKittenGuide(canvas, size, groundY);
    } else {
      _paintSentinelCat(canvas, size, groundY);
    }
  }

  void _paintBackgroundAtmosphere(Canvas canvas, Size size) {
    final starPaint = Paint()
      ..color = (isDark ? AppColors.secondary : AppColors.primary).withValues(alpha: 0.25);

    for (int i = 0; i < 8; i++) {
      final dx = (size.width * ((i * 0.14 + 0.06) % 0.94));
      final dy = size.height * (0.14 + ((i * 0.19) % 0.42));
      final twinkle = 1.8 + 1.4 * math.sin((cycleProgress * 2 * math.pi) + i);
      canvas.drawCircle(Offset(dx, dy), twinkle.abs(), starPaint);
    }

    // Subtle floating cyber shield emblem in background
    final shieldCenter = Offset(size.width * 0.84, size.height * 0.30);
    final auraPaint = Paint()
      ..color = AppColors.secondary.withValues(alpha: isDark ? 0.10 : 0.08);
    canvas.drawCircle(shieldCenter, 26, auraPaint);
  }

  void _paintGroundPath(Canvas canvas, Size size, double groundY) {
    final pathPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.primary.withValues(alpha: 0.18),
          AppColors.secondary.withValues(alpha: 0.30),
          AppColors.primary.withValues(alpha: 0.18),
        ],
      ).createShader(Rect.fromLTWH(0, groundY, size.width, size.height - groundY));

    canvas.drawRect(
      Rect.fromLTWH(0, groundY, size.width, size.height - groundY),
      pathPaint,
    );

    final linePaint = Paint()
      ..color = AppColors.secondary.withValues(alpha: 0.55)
      ..strokeWidth = 2;
    canvas.drawLine(Offset(0, groundY), Offset(size.width, groundY), linePaint);
  }

  void _paintWalkingCat(Canvas canvas, Size size, double groundY) {
    // Walk smoothly from left to right and wrap seamlessly
    final travelSpan = size.width + 90;
    final catX = (walkProgress * travelSpan) - 45;
    final stridePhase = cycleProgress * 4 * math.pi;
    final bobY = math.sin(stridePhase * 2).abs() * 3.5;
    final jumpY = math.sin(tapBounce * math.pi) * 16;
    final catY = groundY - bobY - jumpY;

    // Trailing paw prints behind the walking cat
    for (int i = 1; i <= 4; i++) {
      final pawX = catX - (i * 34.0);
      if (pawX > 10 && pawX < size.width - 10) {
        final alpha = (0.42 - i * 0.08).clamp(0.05, 0.5);
        final pawColor = AppColors.secondary.withValues(alpha: alpha);
        _drawPawPrint(
          canvas,
          Offset(pawX, groundY + (i.isEven ? 7 : 12)),
          pawColor,
        );
      }
    }

    canvas.save();
    canvas.translate(catX, catY);

    // Shadow on ground
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: isDark ? 0.35 : 0.14);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, bobY + jumpY + 2), width: 52, height: 9),
      shadowPaint,
    );

    // Colors
    final furMain = isDark ? const Color(0xFFF3ECE4) : const Color(0xFFFFF4E6);
    final furAccent = isDark ? const Color(0xFFD7C8BA) : const Color(0xFFE7D0BA);
    final outline = isDark ? const Color(0xFF282D3D) : const Color(0xFF475569);

    final bodyPaint = Paint()..color = furMain;
    final accentPaint = Paint()..color = furAccent;
    final strokePaint = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Animated Tail
    final tailSwing = math.sin(stridePhase * 0.7) * 8;
    final tailPath = Path()
      ..moveTo(-24, -22)
      ..cubicTo(-44, -28 + tailSwing, -50, -52 + tailSwing, -36, -58 + tailSwing * 0.6);
    canvas.drawPath(
      tailPath,
      Paint()
        ..color = furAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(tailPath, strokePaint);

    // Back legs (behind body)
    final legSwingA = math.sin(stridePhase) * 9;
    final legSwingB = math.sin(stridePhase + math.pi) * 9;
    _drawCatLeg(canvas, Offset(-16, -14), legSwingB, accentPaint, strokePaint);
    _drawCatLeg(canvas, Offset(14, -14), legSwingA, accentPaint, strokePaint);

    // Torso
    final torsoRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-27, -36, 50, 24),
      const Radius.circular(14),
    );
    canvas.drawRRect(torsoRect, bodyPaint);
    canvas.drawRRect(torsoRect, strokePaint);

    // Cute cyber stripe patches on back
    canvas.drawArc(
      const Rect.fromLTWH(-14, -36, 18, 12),
      0,
      math.pi,
      false,
      Paint()..color = AppColors.primary.withValues(alpha: 0.25),
    );

    // Front legs (in front of body)
    _drawCatLeg(canvas, Offset(-11, -14), legSwingA, bodyPaint, strokePaint);
    _drawCatLeg(canvas, Offset(19, -14), legSwingB, bodyPaint, strokePaint);

    // Cyber Collar + Shield Tag
    final collarPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(14, -33), const Offset(24, -24), collarPaint);
    canvas.drawCircle(
      const Offset(24, -21),
      4.2,
      Paint()..color = AppColors.secondary,
    );

    // Head (facing right, gently nodding)
    final headNod = math.sin(stridePhase) * 1.6;
    canvas.save();
    canvas.translate(23, -44 + headNod);

    // Ears
    final earPathL = Path()
      ..moveTo(-11, -10)
      ..lineTo(-14, -25)
      ..lineTo(-2, -15)
      ..close();
    final earPathR = Path()
      ..moveTo(2, -15)
      ..lineTo(13, -25)
      ..lineTo(14, -9)
      ..close();
    canvas.drawPath(earPathL, bodyPaint);
    canvas.drawPath(earPathL, strokePaint);
    canvas.drawPath(earPathR, bodyPaint);
    canvas.drawPath(earPathR, strokePaint);

    // Inner pink ears
    final pinkPaint = Paint()..color = const Color(0xFFFF9EBB);
    canvas.drawPath(
      Path()
        ..moveTo(-9, -12)
        ..lineTo(-12, -21)
        ..lineTo(-4, -15)
        ..close(),
      pinkPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(4, -14)
        ..lineTo(11, -21)
        ..lineTo(12, -11)
        ..close(),
      pinkPaint,
    );

    // Head oval
    final headRect = Rect.fromCenter(center: Offset.zero, width: 32, height: 27);
    canvas.drawOval(headRect, bodyPaint);
    canvas.drawOval(headRect, strokePaint);

    // Eyes
    _drawCatEye(canvas, const Offset(-3, -2), _isBlinking, 3.2);
    _drawCatEye(canvas, const Offset(9, -2), _isBlinking, 3.2);

    // Nose & cute ":3" mouth
    canvas.drawCircle(const Offset(4, 3), 2.1, pinkPaint);
    final mouthPaint = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(const Rect.fromLTWH(0, 3, 4, 4), 0, math.pi, false, mouthPaint);
    canvas.drawArc(const Rect.fromLTWH(4, 3, 4, 4), 0, math.pi, false, mouthPaint);

    // Whiskers
    final whiskerPaint = Paint()
      ..color = outline.withValues(alpha: 0.65)
      ..strokeWidth = 1.1;
    canvas.drawLine(const Offset(-9, 1), const Offset(-19, -1), whiskerPaint);
    canvas.drawLine(const Offset(-9, 4), const Offset(-19, 6), whiskerPaint);
    canvas.drawLine(const Offset(13, 1), const Offset(22, -1), whiskerPaint);
    canvas.drawLine(const Offset(13, 4), const Offset(22, 6), whiskerPaint);

    canvas.restore();
    canvas.restore();

    // Badge on right side showing "NEW USER GUIDE"
    _drawStatusPill(
      canvas,
      Offset(size.width - 118, 12),
      'WALKING IN • NEW USER',
      AppColors.primary,
    );
  }

  void _paintCuteKittenGuide(Canvas canvas, Size size, double groundY) {
    final centerX = size.width * 0.5;
    final bounce = math.sin(cycleProgress * 2 * math.pi) * 4.0;
    final jumpY = math.sin(tapBounce * math.pi) * 18.0;
    final tilt = math.sin(cycleProgress * 2 * math.pi) * 0.05;
    final kittenY = groundY - bounce - jumpY;

    // Floating hearts & sparkles around the cute kitten!
    for (int i = 0; i < 4; i++) {
      final phase = (cycleProgress + i * 0.25) % 1.0;
      final fx = centerX + (i.isEven ? -1 : 1) * (46 + i * 12);
      final fy = groundY - 26 - (phase * 58);
      final alpha = (1.0 - phase).clamp(0.0, 0.85);
      _drawMiniHeart(
        canvas,
        Offset(fx, fy),
        5.5,
        (i.isEven ? const Color(0xFFFF6B9D) : AppColors.secondary).withValues(alpha: alpha),
      );
    }

    canvas.save();
    canvas.translate(centerX, kittenY);

    // Soft shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, bounce + jumpY + 3), width: 64, height: 11),
      Paint()..color = Colors.black.withValues(alpha: isDark ? 0.35 : 0.14),
    );

    final kittenFur = isDark ? const Color(0xFFFFF5EB) : const Color(0xFFFFF7EE);
    final kittenPatch = isDark ? const Color(0xFFFFD8B8) : const Color(0xFFFFCFA8);
    final outline = isDark ? const Color(0xFF2B3042) : const Color(0xFF475569);

    final furPaint = Paint()..color = kittenFur;
    final patchPaint = Paint()..color = kittenPatch;
    final strokePaint = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Happy wagging kitten tail
    final tailAngle = math.sin(cycleProgress * 4 * math.pi) * 10;
    final tailPath = Path()
      ..moveTo(22, -16)
      ..quadraticBezierTo(44 + tailAngle * 0.5, -24, 40 + tailAngle, -44);
    canvas.drawPath(
      tailPath,
      Paint()
        ..color = kittenPatch
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(tailPath, strokePaint);

    // Chubby sitting kitten body
    final bodyPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(-24, -42, 48, 38),
        const Radius.circular(20),
      ));
    canvas.drawPath(bodyPath, furPaint);
    canvas.drawPath(bodyPath, strokePaint);

    // Fluffy belly patch
    canvas.drawOval(
      const Rect.fromLTWH(-13, -30, 26, 22),
      Paint()..color = Colors.white.withValues(alpha: 0.75),
    );

    // Cyber cyan bow-tie / collar charm
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -43, 28, 6),
        const Radius.circular(3),
      ),
      Paint()..color = AppColors.primary,
    );
    canvas.drawCircle(
      const Offset(0, -37),
      4.5,
      Paint()..color = AppColors.secondary,
    );

    // Left waving/pointing paw!
    final waveOffset = math.sin(cycleProgress * 4 * math.pi) * 6;
    canvas.save();
    canvas.translate(-22, -24 + waveOffset);
    canvas.rotate(-0.45 + math.sin(cycleProgress * 4 * math.pi) * 0.25);
    canvas.drawOval(const Rect.fromLTWH(-7, -12, 13, 18), furPaint);
    canvas.drawOval(const Rect.fromLTWH(-7, -12, 13, 18), strokePaint);
    // Tiny pink toe beans!
    canvas.drawCircle(const Offset(-1, -6), 2.1, Paint()..color = const Color(0xFFFF8FB1));
    canvas.restore();

    // Right sitting paw
    canvas.drawOval(const Rect.fromLTWH(8, -10, 14, 10), furPaint);
    canvas.drawOval(const Rect.fromLTWH(8, -10, 14, 10), strokePaint);
    canvas.drawOval(const Rect.fromLTWH(-21, -10, 14, 10), furPaint);
    canvas.drawOval(const Rect.fromLTWH(-21, -10, 14, 10), strokePaint);

    // Big adorable kitten head (tilting cheerfully)
    canvas.save();
    canvas.translate(0, -58);
    canvas.rotate(tilt);

    // Ears (with slight wiggle)
    final earWiggle = math.sin(cycleProgress * 4 * math.pi) * 1.8;
    final earL = Path()
      ..moveTo(-21, -12)
      ..lineTo(-24 - earWiggle, -34)
      ..lineTo(-6, -20)
      ..close();
    final earR = Path()
      ..moveTo(6, -20)
      ..lineTo(24 + earWiggle, -34)
      ..lineTo(21, -12)
      ..close();
    canvas.drawPath(earL, patchPaint);
    canvas.drawPath(earL, strokePaint);
    canvas.drawPath(earR, furPaint);
    canvas.drawPath(earR, strokePaint);

    // Inner pink ears
    final pinkPaint = Paint()..color = const Color(0xFFFF9EBB);
    canvas.drawPath(
      Path()
        ..moveTo(-18, -15)
        ..lineTo(-20 - earWiggle * 0.6, -29)
        ..lineTo(-9, -20)
        ..close(),
      pinkPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(9, -20)
        ..lineTo(20 + earWiggle * 0.6, -29)
        ..lineTo(18, -15)
        ..close(),
      pinkPaint,
    );

    // Round chubby kitten face
    const faceRect = Rect.fromLTWH(-26, -22, 52, 42);
    canvas.drawOval(faceRect, furPaint);
    canvas.drawOval(faceRect, strokePaint);

    // Cute caramel forehead patch
    canvas.drawArc(
      const Rect.fromLTWH(-24, -22, 24, 22),
      math.pi * 0.9,
      math.pi * 0.7,
      true,
      patchPaint,
    );

    // Big sparkling kawaii eyes
    _drawCatEye(canvas, const Offset(-10, -2), _isBlinking, 5.2);
    _drawCatEye(canvas, const Offset(10, -2), _isBlinking, 5.2);

    // Rosy blush cheeks
    final blushPaint = Paint()..color = const Color(0xFFFF7AA8).withValues(alpha: 0.45);
    canvas.drawOval(const Rect.fromLTWH(-21, 3, 9, 5.5), blushPaint);
    canvas.drawOval(const Rect.fromLTWH(12, 3, 9, 5.5), blushPaint);

    // Tiny pink nose + happy ":3" smile
    canvas.drawCircle(const Offset(0, 4), 2.5, pinkPaint);
    final mouthPaint = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(const Rect.fromLTWH(-5, 4, 5, 5), 0, math.pi, false, mouthPaint);
    canvas.drawArc(const Rect.fromLTWH(0, 4, 5, 5), 0, math.pi, false, mouthPaint);

    // Whiskers
    final whiskerPaint = Paint()
      ..color = outline.withValues(alpha: 0.6)
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(-18, 2), const Offset(-32, -1), whiskerPaint);
    canvas.drawLine(const Offset(-18, 6), const Offset(-32, 8), whiskerPaint);
    canvas.drawLine(const Offset(18, 2), const Offset(32, -1), whiskerPaint);
    canvas.drawLine(const Offset(18, 6), const Offset(32, 8), whiskerPaint);

    canvas.restore();
    canvas.restore();

    _drawStatusPill(
      canvas,
      const Offset(12, 12),
      'KITTEN GUIDE • RETURNING USER',
      AppColors.secondaryDark,
    );
  }

  void _paintSentinelCat(Canvas canvas, Size size, double groundY) {
    // Re-use cute kitten posture with a purple cyber-shield badge
    _paintCuteKittenGuide(canvas, size, groundY);
  }

  void _drawCatLeg(
    Canvas canvas,
    Offset hip,
    double swing,
    Paint fill,
    Paint stroke,
  ) {
    final path = Path()
      ..moveTo(hip.dx - 3.5, hip.dy)
      ..lineTo(hip.dx + swing - 3, 0)
      ..arcToPoint(
        Offset(hip.dx + swing + 4, 0),
        radius: const Radius.circular(3.5),
        clockwise: false,
      )
      ..lineTo(hip.dx + 4, hip.dy)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  void _drawCatEye(Canvas canvas, Offset center, bool blinking, double radius) {
    if (blinking) {
      final blinkPaint = Paint()
        ..color = const Color(0xFF1E293B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(center: center, width: radius * 2.1, height: radius),
        0,
        math.pi,
        false,
        blinkPaint,
      );
      return;
    }

    // Iris
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF1E1B4B));
    // Bright kawaii sparkle highlights
    canvas.drawCircle(
      center + Offset(-radius * 0.3, -radius * 0.35),
      radius * 0.38,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      center + Offset(radius * 0.32, radius * 0.32),
      radius * 0.18,
      Paint()..color = AppColors.secondaryLight,
    );
  }

  void _drawPawPrint(Canvas canvas, Offset center, Color color) {
    final paint = Paint()..color = color;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 8, height: 6),
      paint,
    );
    canvas.drawCircle(center + const Offset(-4, -4), 1.8, paint);
    canvas.drawCircle(center + const Offset(0, -5), 1.8, paint);
    canvas.drawCircle(center + const Offset(4, -4), 1.8, paint);
  }

  void _drawMiniHeart(Canvas canvas, Offset center, double size, Color color) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(center.dx, center.dy + size * 0.6)
      ..cubicTo(
        center.dx - size * 1.4,
        center.dy - size * 0.2,
        center.dx - size * 0.6,
        center.dy - size * 1.2,
        center.dx,
        center.dy - size * 0.3,
      )
      ..cubicTo(
        center.dx + size * 0.6,
        center.dy - size * 1.2,
        center.dx + size * 1.4,
        center.dy - size * 0.2,
        center.dx,
        center.dy + size * 0.6,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawStatusPill(Canvas canvas, Offset origin, String label, Color color) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(origin.dx, origin.dy, 108, 22),
      const Radius.circular(11),
    );
    canvas.drawRRect(rect, Paint()..color = color.withValues(alpha: 0.88));

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 7.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: 100);

    tp.paint(
      canvas,
      Offset(origin.dx + (108 - tp.width) / 2, origin.dy + (22 - tp.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _CatStagePainter oldDelegate) {
    return oldDelegate.mode != mode ||
        oldDelegate.walkProgress != walkProgress ||
        oldDelegate.cycleProgress != cycleProgress ||
        oldDelegate.blinkProgress != blinkProgress ||
        oldDelegate.tapBounce != tapBounce ||
        oldDelegate.purrBoost != purrBoost ||
        oldDelegate.isDark != isDark;
  }
}

/// Interactive "What's In My App & What To Click" feature tour powered by Mochi Kitten.
class KittenAppFeatureGuide extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int> onSelectFeature;
  final void Function(AppFeatureGuideItem item)? onTryFeature;

  const KittenAppFeatureGuide({
    super.key,
    required this.activeIndex,
    required this.onSelectFeature,
    this.onTryFeature,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = kDefaultKittenFeatureGuide;
    final current = items[activeIndex.clamp(0, items.length - 1)];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: current.accentColor.withValues(alpha: 0.45),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: current.accentColor.withValues(alpha: isDark ? 0.14 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.explore_rounded, size: 18, color: current.accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kitten App Guide: What\'s Inside & What to Click',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                ),
              ),
              Text(
                '${activeIndex + 1}/${items.length}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: current.accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Feature selector pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(items.length, (i) {
                final item = items[i];
                final selected = i == activeIndex;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(
                      item.icon,
                      size: 16,
                      color: selected ? Colors.white : item.accentColor,
                    ),
                    label: Text(
                      item.title.split('&').first.trim(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary),
                      ),
                    ),
                    selected: selected,
                    selectedColor: item.accentColor,
                    backgroundColor: isDark
                        ? AppColors.darkSurfaceVariant
                        : AppColors.lightSurfaceVariant,
                    side: BorderSide(
                      color: selected
                          ? item.accentColor
                          : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    ),
                    onSelected: (_) => onSelectFeature(i),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 12),

          // Active feature spotlight
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Container(
              key: ValueKey(current.id),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: current.accentColor.withValues(alpha: isDark ? 0.12 : 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: current.accentColor.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: current.accentColor,
                        child: Icon(current.icon, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              current.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              current.tabOrLocation,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: current.accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    current.kittenTip,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.35,
                        ),
                  ),
                  const SizedBox(height: 10),

                  // "What to click" pointer pill
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.28)
                          : Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          size: 16,
                          color: current.accentColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            current.whatToClick,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Step controls + Quick Open button
                  Row(
                    children: [
                      IconButton.outlined(
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          final prev = (activeIndex - 1 + items.length) % items.length;
                          onSelectFeature(prev);
                        },
                        icon: const Icon(Icons.chevron_left_rounded, size: 18),
                        tooltip: 'Previous feature',
                      ),
                      const SizedBox(width: 6),
                      IconButton.outlined(
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          final next = (activeIndex + 1) % items.length;
                          onSelectFeature(next);
                        },
                        icon: const Icon(Icons.chevron_right_rounded, size: 18),
                        tooltip: 'Next feature',
                      ),
                      const Spacer(),
                      if (onTryFeature != null)
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: current.accentColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: () => onTryFeature!(current),
                          icon: const Icon(Icons.open_in_new_rounded, size: 15),
                          label: const Text('Open Feature'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

