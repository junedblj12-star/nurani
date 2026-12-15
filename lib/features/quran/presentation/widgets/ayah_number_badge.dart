import 'package:material_ui/material_ui.dart';
import 'package:nurani/app/theme.dart';

/// Bingkai nomor surah/ayat dengan aksen emas lembut.
class AyahNumberBadge extends StatelessWidget {
  const AyahNumberBadge({
    required this.number,
    this.size = 36,
    super.key,
  });

  final int number;
  final double size;

  @override
  Widget build(BuildContext context) {
    final accent = context.nuraniAccent;
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent.goldContainer,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: accent.gold.withValues(alpha: 0.45),
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: size,
          minHeight: size,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              '$number',
              maxLines: 1,
              softWrap: false,
              style: theme.textTheme.labelMedium?.copyWith(
                color: accent.onGoldContainer,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
