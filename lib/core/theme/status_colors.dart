import 'package:material_ui/material_ui.dart';

/// Colours for the three urgency levels: on track, due soon, overdue.
///
/// A theme extension rather than constants, so widgets read the light or dark
/// variant from the theme and never hard-code a colour (UI doc, section 4.2).
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  /// Creates a palette; use [light] or [dark].
  const new({
    required this.good,
    required this.goodContainer,
    required this.warning,
    required this.warningContainer,
    required this.critical,
    required this.criticalContainer,
  });

  /// Palette for the light theme.
  static const light = StatusColors(
    good: Color(0xFF1A7A45),
    goodContainer: Color(0xFFDDF1E4),
    warning: Color(0xFFA35F00),
    warningContainer: Color(0xFFFBEBD2),
    critical: Color(0xFFBD3128),
    criticalContainer: Color(0xFFF9DEDB),
  );

  /// Palette for the dark theme.
  static const dark = StatusColors(
    good: Color(0xFF5BC98D),
    goodContainer: Color(0xFF1C3A29),
    warning: Color(0xFFECAA45),
    warningContainer: Color(0xFF3D2E14),
    critical: Color(0xFFF27D73),
    criticalContainer: Color(0xFF45201D),
  );

  /// Text and icons for "on track".
  final Color good;

  /// Background for "on track".
  final Color goodContainer;

  /// Text and icons for "due soon".
  final Color warning;

  /// Background for "due soon".
  final Color warningContainer;

  /// Text and icons for "overdue".
  final Color critical;

  /// Background for "overdue".
  final Color criticalContainer;

  @override
  StatusColors copyWith({
    Color? good,
    Color? goodContainer,
    Color? warning,
    Color? warningContainer,
    Color? critical,
    Color? criticalContainer,
  }) => StatusColors(
    good: good ?? this.good,
    goodContainer: goodContainer ?? this.goodContainer,
    warning: warning ?? this.warning,
    warningContainer: warningContainer ?? this.warningContainer,
    critical: critical ?? this.critical,
    criticalContainer: criticalContainer ?? this.criticalContainer,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      good: Color.lerp(good, other.good, t)!,
      goodContainer: Color.lerp(goodContainer, other.goodContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      critical: Color.lerp(critical, other.critical, t)!,
      criticalContainer: Color.lerp(
        criticalContainer,
        other.criticalContainer,
        t,
      )!,
    );
  }
}

/// Access to [StatusColors] from a widget.
extension StatusColorsContext on BuildContext {
  /// The status palette of the current theme.
  StatusColors get statusColors =>
      Theme.of(this).extension<StatusColors>() ?? StatusColors.light;
}
