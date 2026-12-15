import 'package:material_ui/material_ui.dart';

/// Warna aksen emas lembut untuk nomor ayat dan header surah.
@immutable
class NuraniAccentColors extends ThemeExtension<NuraniAccentColors> {
  const NuraniAccentColors({
    required this.gold,
    required this.goldContainer,
    required this.onGoldContainer,
  });

  final Color gold;
  final Color goldContainer;
  final Color onGoldContainer;

  static const light = NuraniAccentColors(
    gold: Color(0xFF8C681B),
    goldContainer: Color(0xFFF6ECCE),
    onGoldContainer: Color(0xFF2D2000),
  );

  static const dark = NuraniAccentColors(
    gold: Color(0xFFE0C06E),
    goldContainer: Color(0xFF3E3317),
    onGoldContainer: Color(0xFFFBE9B7),
  );

  @override
  NuraniAccentColors copyWith({
    Color? gold,
    Color? goldContainer,
    Color? onGoldContainer,
  }) {
    return NuraniAccentColors(
      gold: gold ?? this.gold,
      goldContainer: goldContainer ?? this.goldContainer,
      onGoldContainer: onGoldContainer ?? this.onGoldContainer,
    );
  }

  @override
  NuraniAccentColors lerp(
    covariant ThemeExtension<NuraniAccentColors>? other,
    double t,
  ) {
    if (other is! NuraniAccentColors) return this;
    return NuraniAccentColors(
      gold: Color.lerp(gold, other.gold, t) ?? gold,
      goldContainer:
          Color.lerp(goldContainer, other.goldContainer, t) ?? goldContainer,
      onGoldContainer: Color.lerp(onGoldContainer, other.onGoldContainer, t) ??
          onGoldContainer,
    );
  }
}

/// Tema Material 3 Nurani (terang dan gelap).
abstract final class NuraniTheme {
  /// Seed color hijau tua sesuai PRD.
  static const Color seedColor = Color(0xFF1B5E20);

  /// Latar abu gelap untuk mode gelap (bukan hitam murni #000000).
  static const Color darkSurface = Color(0xFF141816);
  static const Color darkSurfaceContainer = Color(0xFF1C221F);
  static const Color darkSurfaceContainerHigh = Color(0xFF232A26);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: colorScheme.secondaryContainer,
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(48, 48)),
        ),
      ),
      extensions: const [NuraniAccentColors.light],
    );
  }

  static ThemeData dark() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    final colorScheme = baseScheme.copyWith(
      surface: darkSurface,
      surfaceContainer: darkSurfaceContainer,
      surfaceContainerHigh: darkSurfaceContainerHigh,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkSurface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: darkSurface,
        foregroundColor: colorScheme.onSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: darkSurfaceContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: colorScheme.secondaryContainer,
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(48, 48)),
        ),
      ),
      extensions: const [NuraniAccentColors.dark],
    );
  }
}

extension NuraniThemeContext on BuildContext {
  NuraniAccentColors get nuraniAccent =>
      Theme.of(this).extension<NuraniAccentColors>() ??
      NuraniAccentColors.light;
}
