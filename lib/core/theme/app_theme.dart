import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/theme/status_colors.dart';

/// The app's light and dark themes, carried over from the prototype.
///
/// Material 3 generates most colour roles from the petrol-teal brand seed;
/// the amber accent (the oil-warning lamp) is placed in the tertiary role so
/// the floating action button picks it up. See UI doc, section 4.2.
abstract final class AppTheme {
  static const Color _brand = Color(0xFF0A6B7A);
  static const Color _brandDark = Color(0xFF4FBECD);
  static const Color _accent = Color(0xFFE08A00);
  static const Color _accentDark = Color(0xFFF2A83C);

  /// Corner radius of cards and sheets.
  static const double radius = 20;

  /// The light theme.
  static ThemeData light() => _build(Brightness.light);

  /// The dark theme.
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: _brand,
          brightness: brightness,
        ).copyWith(
          primary: isDark ? _brandDark : _brand,
          onPrimary: isDark ? const Color(0xFF00363D) : Colors.white,
          tertiary: isDark ? _accentDark : _accent,
          onTertiary: const Color(0xFF2B1A00),
        );
    final background = isDark
        ? const Color(0xFF0F1417)
        : const Color(0xFFF0F3F5);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.tertiary,
        foregroundColor: scheme.onTertiary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: shape,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: shape,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      extensions: [if (isDark) StatusColors.dark else StatusColors.light],
    );
  }
}
