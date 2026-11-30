import 'package:flutter/material.dart';

@immutable
class HotelThemeColors extends ThemeExtension<HotelThemeColors> {
  const HotelThemeColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.input,
    required this.border,
    required this.heading,
    required this.secondaryText,
    required this.accent,
    required this.success,
    required this.warning,
    required this.info,
    required this.highlight,
    required this.error,
    required this.navigationBackground,
    required this.shadow,
  });

  static const light = HotelThemeColors(
    background: Color(0xFFF5F7FA),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    input: Color(0xFFF1F4F7),
    border: Color(0xFFE2E8F0),
    heading: Color(0xFF172B3A),
    secondaryText: Color(0xFF718096),
    accent: Color(0xFF079C91),
    success: Color(0xFF2F855A),
    warning: Color(0xFFB7791F),
    info: Color(0xFF2B6CB0),
    highlight: Color(0xFF975A16),
    error: Color(0xFFC53030),
    navigationBackground: Color(0xFFFFFFFF),
    shadow: Color(0x160D2334),
  );

  static const dark = HotelThemeColors(
    background: Color(0xFF292929),
    surface: Color(0xFF363636),
    surfaceRaised: Color(0xFF404040),
    input: Color(0xFF404040),
    border: Color(0xFF505050),
    heading: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFB0B0B0),
    accent: Color(0xFF00C8C8),
    success: Color(0xFF45CC8A),
    warning: Color(0xFFFFA64D),
    info: Color(0xFF68A7FF),
    highlight: Color(0xFFFFD166),
    error: Color(0xFFFF6B6B),
    navigationBackground: Color(0xFF222222),
    shadow: Color(0x22000000),
  );

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color input;
  final Color border;
  final Color heading;
  final Color secondaryText;
  final Color accent;
  final Color success;
  final Color warning;
  final Color info;
  final Color highlight;
  final Color error;
  final Color navigationBackground;
  final Color shadow;

  static HotelThemeColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<HotelThemeColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  HotelThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? input,
    Color? border,
    Color? heading,
    Color? secondaryText,
    Color? accent,
    Color? success,
    Color? warning,
    Color? info,
    Color? highlight,
    Color? error,
    Color? navigationBackground,
    Color? shadow,
  }) {
    return HotelThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      input: input ?? this.input,
      border: border ?? this.border,
      heading: heading ?? this.heading,
      secondaryText: secondaryText ?? this.secondaryText,
      accent: accent ?? this.accent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      highlight: highlight ?? this.highlight,
      error: error ?? this.error,
      navigationBackground: navigationBackground ?? this.navigationBackground,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  HotelThemeColors lerp(covariant HotelThemeColors? other, double t) {
    if (other == null) return this;
    return HotelThemeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      input: Color.lerp(input, other.input, t)!,
      border: Color.lerp(border, other.border, t)!,
      heading: Color.lerp(heading, other.heading, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      error: Color.lerp(error, other.error, t)!,
      navigationBackground: Color.lerp(
        navigationBackground,
        other.navigationBackground,
        t,
      )!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

ThemeData _hotelTheme(HotelThemeColors colors, Brightness brightness) {
  final isLight = brightness == Brightness.light;
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: brightness,
        surface: colors.surface,
      ).copyWith(
        primary: colors.accent,
        onPrimary: isLight ? Colors.white : colors.background,
        secondary: colors.accent,
        onSecondary: isLight ? Colors.white : colors.background,
        error: colors.error,
        onError: isLight ? Colors.white : colors.background,
        surface: colors.surface,
        onSurface: colors.heading,
        outline: colors.border,
        surfaceContainerHighest: colors.input,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colors.background,
    canvasColor: colors.surface,
    extensions: [colors],
    fontFamily: 'Roboto',
    cardTheme: CardThemeData(
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(backgroundColor: WidgetStatePropertyAll(colors.surface)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.heading,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.navigationBackground,
      indicatorColor: colors.accent.withValues(alpha: .18),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected)
              ? colors.accent
              : colors.secondaryText,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.accent
              : colors.secondaryText,
          size: 22,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.input,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.accent, width: 1.4),
      ),
    ),
    dividerTheme: DividerThemeData(color: colors.border),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      modalBackgroundColor: colors.surface,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.surfaceRaised,
      contentTextStyle: TextStyle(color: colors.heading),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

final ThemeData lightTheme = _hotelTheme(
  HotelThemeColors.light,
  Brightness.light,
);

final ThemeData darkTheme = _hotelTheme(HotelThemeColors.dark, Brightness.dark);
