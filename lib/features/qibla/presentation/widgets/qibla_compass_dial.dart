import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/l10n.dart';
import 'package:nurani/app/theme.dart';

/// Kompas Kiblat besar (280×280) yang menampilkan arah Utara (U/T/S/B) dan
/// panah arah Kiblat berdasarkan sudut derajat dari Utara sejati.
///
/// Pada mode live sensor, piringan berputar sesuai `headingDegrees`.
/// Pada HP tanpa magnetometer (`isLiveSensor == false`), Utara tetap di atas
/// agar pengguna langsung melihat sudut Kiblat terhadap Utara sejati.
class QiblaCompassDial extends StatelessWidget {
  const QiblaCompassDial({
    required this.qiblaBearingDegrees,
    required this.headingDegrees,
    required this.isLiveSensor,
    required this.isAligned,
    super.key,
  });

  final double qiblaBearingDegrees;
  final double headingDegrees;
  final bool isLiveSensor;
  final bool isAligned;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final accent = context.nuraniAccent;

    final dialRotationRad = isLiveSensor ? -headingDegrees * math.pi / 180.0 : 0.0;

    return Semantics(
      label: l10n.qiblaBearingLabel(qiblaBearingDegrees.toStringAsFixed(1)),
      child: SizedBox(
        width: 280,
        height: 280,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Penanda atas perangkat (garis acuan arah hadap HP pada mode live)
            if (isLiveSensor)
              Positioned(
                top: 0,
                child: Icon(
                  Icons.arrow_drop_down,
                  size: 28,
                  color: isAligned ? colorScheme.primary : colorScheme.outline,
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Transform.rotate(
                angle: dialRotationRad,
                child: CustomPaint(
                  size: const Size(240, 240),
                  painter: _CompassDialPainter(
                    qiblaBearingDegrees: qiblaBearingDegrees,
                    isAligned: isAligned,
                    surfaceColor: colorScheme.surfaceContainerLowest,
                    ringColor: isAligned
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                    tickColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                    majorTickColor: colorScheme.onSurfaceVariant,
                    northColor: colorScheme.error,
                    cardinalColor: colorScheme.onSurface,
                    qiblaColor: colorScheme.primary,
                    goldColor: accent.gold,
                    goldContainerColor: accent.goldContainer,
                    fontFamily:
                        Theme.of(context).textTheme.titleMedium?.fontFamily ??
                            'Roboto',
                    northLabel: l10n.compassNorthShort,
                    eastLabel: l10n.compassEastShort,
                    southLabel: l10n.compassSouthShort,
                    westLabel: l10n.compassWestShort,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompassDialPainter extends CustomPainter {
  const _CompassDialPainter({
    required this.qiblaBearingDegrees,
    required this.isAligned,
    required this.surfaceColor,
    required this.ringColor,
    required this.tickColor,
    required this.majorTickColor,
    required this.northColor,
    required this.cardinalColor,
    required this.qiblaColor,
    required this.goldColor,
    required this.goldContainerColor,
    required this.fontFamily,
    required this.northLabel,
    required this.eastLabel,
    required this.southLabel,
    required this.westLabel,
  });

  final double qiblaBearingDegrees;
  final bool isAligned;
  final Color surfaceColor;
  final Color ringColor;
  final Color tickColor;
  final Color majorTickColor;
  final Color northColor;
  final Color cardinalColor;
  final Color qiblaColor;
  final Color goldColor;
  final Color goldContainerColor;
  final String fontFamily;
  final String northLabel;
  final String eastLabel;
  final String southLabel;
  final String westLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Latar piringan kompas
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = surfaceColor,
    );

    // Lingkaran tepi (menebal & hijau saat menghadap Kiblat)
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isAligned ? 4.0 : 2.0,
    );

    // Lingkaran dalam dekoratif halus
    canvas.drawCircle(
      center,
      radius * 0.62,
      Paint()
        ..color = tickColor.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Garis skala derajat (setiap 5°, lebih panjang setiap 30°)
    for (var deg = 0; deg < 360; deg += 5) {
      final isMajor = deg % 30 == 0;
      final isCardinal = deg % 90 == 0;
      final angle = (deg - 90) * math.pi / 180.0;
      final outer = radius - 4;
      final inner = outer - (isCardinal ? 14 : (isMajor ? 10 : 5));
      final p1 = Offset(
        center.dx + outer * math.cos(angle),
        center.dy + outer * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + inner * math.cos(angle),
        center.dy + inner * math.sin(angle),
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = deg == 0
              ? northColor
              : (isMajor ? majorTickColor : tickColor)
          ..strokeWidth = isCardinal ? 2.2 : (isMajor ? 1.5 : 1.0)
          ..strokeCap = StrokeCap.round,
      );
    }

    // Label arah mata angin (U, T, S, B)
    final labelRadius = radius - 30;
    final cardinals = <(String, double, Color)>[
      (northLabel, 0, northColor),
      (eastLabel, 90, cardinalColor),
      (southLabel, 180, cardinalColor),
      (westLabel, 270, cardinalColor),
    ];

    for (final (text, deg, color) in cardinals) {
      final angle = (deg - 90) * math.pi / 180.0;
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: fontFamily,
            color: color,
            fontSize: deg == 0 ? 18 : 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = Offset(
        center.dx + labelRadius * math.cos(angle) - tp.width / 2,
        center.dy + labelRadius * math.sin(angle) - tp.height / 2,
      );
      tp.paint(canvas, pos);
    }

    // Jarum & penanda arah Kiblat (berputar ke qiblaBearingDegrees dari Utara)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(qiblaBearingDegrees * math.pi / 180.0);

    // Batang jarum menuju Kiblat (arah -Y setelah rotasi)
    final needleTipY = -(radius - 20);
    final needlePath = Path()
      ..moveTo(0, needleTipY)
      ..lineTo(9, -12)
      ..lineTo(0, 18)
      ..lineTo(-9, -12)
      ..close();
    canvas.drawPath(needlePath, Paint()..color = qiblaColor);

    // Lencana emas di ujung penunjuk Kiblat (simbol Ka'bah)
    final badgeCenter = Offset(0, needleTipY + 12);
    canvas.drawCircle(
      badgeCenter,
      11,
      Paint()..color = goldContainerColor,
    );
    canvas.drawCircle(
      badgeCenter,
      11,
      Paint()
        ..color = goldColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawRect(
      Rect.fromCenter(center: badgeCenter, width: 9, height: 9),
      Paint()..color = qiblaColor,
    );

    canvas.restore();

    // Titik poros tengah emas
    canvas.drawCircle(center, 7, Paint()..color = goldContainerColor);
    canvas.drawCircle(
      center,
      7,
      Paint()
        ..color = goldColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawCircle(center, 3, Paint()..color = qiblaColor);
  }

  @override
  bool shouldRepaint(covariant _CompassDialPainter oldDelegate) {
    return oldDelegate.qiblaBearingDegrees != qiblaBearingDegrees ||
        oldDelegate.isAligned != isAligned ||
        oldDelegate.ringColor != ringColor ||
        oldDelegate.surfaceColor != surfaceColor;
  }
}
