import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';

/// Animasi pembuka (launch motion) tenang dan ringan saat membuka Nurani.
///
/// - Menyelaraskan warna latar dengan splash native (`#F6FBF5` terang / `#141816` gelap)
///   agar transisi dari OS splash ke layar utama terasa mulus.
/// - Menampilkan emblem Rub el Hizb + bulan sabit & bintang cahaya emas lembut
///   dengan rotasi geometris halus, teks "Nurani", lalu melarut bersih (`~1,45 dtk`)
///   sehingga tidak menghambat cold start dan otomatis terlepas dari widget tree.
/// - Menghormati pengaturan aksesibilitas sistem (`MediaQuery.disableAnimations`).
class LaunchMotionOverlay extends StatefulWidget {
  const LaunchMotionOverlay({
    required this.onCompleted,
    this.duration = const Duration(milliseconds: 1450),
    this.debugProgress,
    super.key,
  });

  final VoidCallback onCompleted;
  final Duration duration;

  /// Jika diisi (`0.0..1.0`), membekukan animasi pada frame tersebut (untuk uji/pratinjau).
  final double? debugProgress;

  @override
  State<LaunchMotionOverlay> createState() => _LaunchMotionOverlayState();
}

class _LaunchMotionOverlayState extends State<LaunchMotionOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _notifiedCompleted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    if (widget.debugProgress != null) {
      _controller.value = widget.debugProgress!.clamp(0.0, 1.0);
    } else {
      _controller.addStatusListener((status) {
        if (status == AnimationStatus.completed && !_notifiedCompleted) {
          _notifiedCompleted = true;
          widget.onCompleted();
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (MediaQuery.disableAnimationsOf(context)) {
          if (!_notifiedCompleted) {
            _notifiedCompleted = true;
            widget.onCompleted();
          }
          return;
        }
        _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = context.nuraniAccent;

    // Samakan warna latar dengan native Android splash screen
    final bgColor =
        isDark ? NuraniTheme.darkSurface : const Color(0xFFF6FBF5);
    final titleColor =
        isDark ? const Color(0xFFF3F6F3) : NuraniTheme.seedColor;
    final taglineColor = theme.colorScheme.onSurfaceVariant;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;

        // Fase 1: Emblem muncul & rotasi geometris halus (0.00 -> 0.44)
        final emblemT = Curves.easeOutBack.transform(
          (t / 0.44).clamp(0.0, 1.0),
        );
        final emblemFade = Curves.easeOut.transform(
          (t / 0.25).clamp(0.0, 1.0),
        );
        final geometrySettle = Curves.easeOutCubic.transform(
          (t / 0.52).clamp(0.0, 1.0),
        );

        // Fase 2: Cahaya halo & kerlip bintang (0.12 -> 0.78)
        final haloProgress = ((t - 0.10) / 0.65).clamp(0.0, 1.0);
        final haloOpacity = math.sin(haloProgress * math.pi) * 0.24;
        final sparkScale = 0.72 + 0.34 * math.sin(
          ((t - 0.18) / 0.55).clamp(0.0, 1.0) * math.pi,
        );

        // Fase 3: Wordmark "Nurani" & subjudul naik halus (0.24 -> 0.60)
        final textT = Curves.easeOutCubic.transform(
          ((t - 0.24) / 0.36).clamp(0.0, 1.0),
        );

        // Fase 4: Keluar melarut bersih (0.76 -> 1.00)
        final exitT = Curves.easeInOutCubic.transform(
          ((t - 0.76) / 0.24).clamp(0.0, 1.0),
        );
        final overlayOpacity = (1.0 - exitT).clamp(0.0, 1.0);
        final exitScale = 1.0 + (0.04 * exitT);

        return IgnorePointer(
          ignoring: exitT > 0.3,
          child: Opacity(
            opacity: overlayOpacity,
            child: ColoredBox(
              color: bgColor,
              child: Transform.scale(
                scale: exitScale,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 172,
                        height: 172,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (haloOpacity > 0.005)
                              Transform.scale(
                                scale: 0.78 + 0.38 * haloProgress,
                                child: Container(
                                  width: 148,
                                  height: 148,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: accent.gold
                                          .withValues(alpha: haloOpacity * 1.4),
                                      width: 2.0,
                                    ),
                                    color: NuraniTheme.seedColor
                                        .withValues(alpha: haloOpacity * 0.45),
                                  ),
                                ),
                              ),
                            Opacity(
                              opacity: emblemFade,
                              child: Transform.scale(
                                scale: 0.76 + 0.24 * emblemT,
                                child: CustomPaint(
                                  size: const Size.square(120),
                                  painter: _NuraniEmblemPainter(
                                    settleProgress: geometrySettle,
                                    sparkScale: sparkScale,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Opacity(
                        opacity: textT,
                        child: Transform.translate(
                          offset: Offset(0, (1.0 - textT) * 14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.appTitle,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: titleColor,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: 42 * textT,
                                height: 2.5,
                                decoration: BoxDecoration(
                                  color: accent.gold,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.launchTagline,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: taglineColor,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NuraniEmblemPainter extends CustomPainter {
  const _NuraniEmblemPainter({
    required this.settleProgress,
    required this.sparkScale,
  });

  final double settleProgress;
  final double sparkScale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Lingkaran hijau tua utama (#1B5E20) dengan aksen dua nada tenang
    final bgPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    canvas.save();
    canvas.clipPath(bgPath);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF1B5E20),
    );
    final lowerShade = Path()
      ..moveTo(0, size.height * 0.58)
      ..lineTo(size.width, size.height * 0.32)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(lowerShade, Paint()..color = const Color(0xFF154D19));
    canvas.restore();

    // Bingkai luar emas lembut tipis
    canvas.drawCircle(
      center,
      radius - 1.5,
      Paint()
        ..color = const Color(0xFFE0C06E).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // 1) Kotak tegak Rub el Hizb (berputar halus dari -14 deg -> 0 deg)
    final sqHalf = size.width * 0.215;
    final sqRect = Rect.fromCenter(
      center: Offset.zero,
      width: sqHalf * 2,
      height: sqHalf * 2,
    );
    final angleOffset = (1.0 - settleProgress) * (14 * math.pi / 180);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-angleOffset);
    canvas.drawRect(
      sqRect,
      Paint()
        ..color = const Color(0xFFF6ECCE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.032
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();

    // 2) Kotak 45 derajat Rub el Hizb (berputar halus berlawanan -> 45 deg)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate((math.pi / 4) + angleOffset);
    canvas.drawRect(
      sqRect,
      Paint()
        ..color = const Color(0xFFE0C06E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.032
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();

    // 3) Bulan sabit emas lembut di tengah
    final outerR = size.width * 0.145;
    final innerR = size.width * 0.118;
    final outerCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(center.dx - size.width * 0.01, center.dy),
          radius: outerR,
        ),
      );
    final innerCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            center.dx + size.width * 0.048,
            center.dy - size.width * 0.025,
          ),
          radius: innerR,
        ),
      );
    final crescent = Path.combine(
      PathOperation.difference,
      outerCircle,
      innerCircle,
    );
    canvas.drawPath(crescent, Paint()..color = const Color(0xFFF6ECCE));

    // 4) Bintang cahaya 4-ujung ("Nurani") berkerlip lembut
    final sparkCenter = Offset(
      center.dx + size.width * 0.075,
      center.dy - size.width * 0.03,
    );
    final sr = size.width * 0.052 * sparkScale;
    final innerSr = sr * 0.34;
    final spark = Path()
      ..moveTo(sparkCenter.dx, sparkCenter.dy - sr)
      ..lineTo(sparkCenter.dx + innerSr, sparkCenter.dy - innerSr)
      ..lineTo(sparkCenter.dx + sr, sparkCenter.dy)
      ..lineTo(sparkCenter.dx + innerSr, sparkCenter.dy + innerSr)
      ..lineTo(sparkCenter.dx, sparkCenter.dy + sr)
      ..lineTo(sparkCenter.dx - innerSr, sparkCenter.dy + innerSr)
      ..lineTo(sparkCenter.dx - sr, sparkCenter.dy)
      ..lineTo(sparkCenter.dx - innerSr, sparkCenter.dy - innerSr)
      ..close();
    canvas.drawPath(spark, Paint()..color = const Color(0xFFE0C06E));
  }

  @override
  bool shouldRepaint(_NuraniEmblemPainter oldDelegate) {
    return oldDelegate.settleProgress != settleProgress ||
        oldDelegate.sparkScale != sparkScale;
  }
}
