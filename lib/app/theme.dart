import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Design tokens. Graphite neutrals, one ember accent, Geist.
///
/// Shape rule: sheets and dialogs 20, surfaces 16, inputs and buttons 12,
/// chips 10, small marks 6. One level of surface: a page sits on [bg],
/// anything raised sits on [surface], and nothing raised sits inside that.
abstract final class Tokens {
  // Spacing scale.
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
  static const s48 = 48.0;

  static const gutter = s16;

  // Radii.
  static const radiusSheet = 20.0;
  static const radiusSurface = 16.0;
  static const radiusInput = 12.0;
  static const radiusChip = 10.0;
  static const radiusMark = 6.0;

  // Motion.
  static const fast = Duration(milliseconds: 140);
  static const medium = Duration(milliseconds: 220);
}

class _Palette {
  const _Palette({
    required this.bg,
    required this.surface,
    required this.surfaceHi,
    required this.line,
    required this.text,
    required this.muted,
    required this.faint,
    required this.accent,
    required this.onAccent,
    required this.danger,
  });

  final Color bg, surface, surfaceHi, line, text, muted, faint, accent, onAccent, danger;
}

const _dark = _Palette(
  bg: Color(0xFF111214),
  surface: Color(0xFF191A1D),
  surfaceHi: Color(0xFF232428),
  line: Color(0xFF2A2B30),
  text: Color(0xFFECECEE),
  muted: Color(0xFF9B9CA4),
  faint: Color(0xFF6C6D75),
  accent: Color(0xFFFF8F57),
  onAccent: Color(0xFF241006),
  danger: Color(0xFFFF6E6E),
);

const _light = _Palette(
  bg: Color(0xFFF7F7F6),
  surface: Color(0xFFFFFFFF),
  surfaceHi: Color(0xFFEEEEEC),
  line: Color(0xFFE3E3E0),
  text: Color(0xFF17171A),
  muted: Color(0xFF5F6068),
  faint: Color(0xFF8C8D94),
  accent: Color(0xFFC94F14),
  onAccent: Color(0xFFFFF8F4),
  danger: Color(0xFFC62828),
);

const _font = 'Geist';

/// Full type scale with sizes, so nothing depends on the localized geometry.
TextTheme _typeScale(_Palette c) {
  TextStyle s(double size, FontWeight w, double ls, {double? h, Color? color}) =>
      TextStyle(fontFamily: _font, fontSize: size, fontWeight: w, letterSpacing: ls, height: h, color: color ?? c.text);
  return TextTheme(
    displaySmall: s(34, FontWeight.w600, -1.2, h: 1.1),
    headlineMedium: s(28, FontWeight.w600, -0.9, h: 1.15),
    headlineSmall: s(23, FontWeight.w600, -0.6, h: 1.2),
    titleLarge: s(19, FontWeight.w600, -0.35, h: 1.25),
    titleMedium: s(15.5, FontWeight.w600, -0.15, h: 1.3),
    titleSmall: s(13.5, FontWeight.w600, -0.05, h: 1.3),
    bodyLarge: s(15, FontWeight.w400, -0.1, h: 1.4),
    bodyMedium: s(14, FontWeight.w400, -0.05, h: 1.45),
    bodySmall: s(12.5, FontWeight.w400, 0, h: 1.4, color: c.muted),
    labelLarge: s(13.5, FontWeight.w600, 0, h: 1.2),
    labelMedium: s(12, FontWeight.w500, 0.1, h: 1.2, color: c.muted),
    labelSmall: s(11, FontWeight.w600, 0.7, h: 1.2, color: c.faint),
  );
}

ThemeData buildTheme(Brightness b) {
  final c = b == Brightness.dark ? _dark : _light;
  final scheme = ColorScheme(
    brightness: b,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.accent.withValues(alpha: 0.16),
    onPrimaryContainer: c.accent,
    secondary: c.accent,
    onSecondary: c.onAccent,
    secondaryContainer: c.accent.withValues(alpha: 0.16),
    onSecondaryContainer: c.text,
    error: c.danger,
    onError: c.bg,
    surface: c.bg,
    onSurface: c.text,
    onSurfaceVariant: c.muted,
    surfaceContainerLowest: c.bg,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surfaceHi,
    surfaceContainerHighest: c.surfaceHi,
    outline: c.line,
    outlineVariant: c.line,
    inverseSurface: c.text,
    onInverseSurface: c.bg,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );
  final text = _typeScale(c);
  final tint = c.accent.withValues(alpha: 0.16);
  final hover = c.text.withValues(alpha: 0.05);
  final press = c.text.withValues(alpha: 0.09);
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusInput));
  final chipShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusChip));
  final labelStyle = text.labelLarge!;

  // Quiet hover and press layers shared by every button.
  WidgetStateProperty<Color?> overlay(Color base) => WidgetStateProperty.resolveWith((s) {
    if (s.contains(WidgetState.pressed)) return base.withValues(alpha: 0.12);
    if (s.contains(WidgetState.hovered) || s.contains(WidgetState.focused)) return base.withValues(alpha: 0.07);
    return null;
  });

  InputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Tokens.radiusInput),
    borderSide: color == Colors.transparent ? BorderSide.none : BorderSide(color: color, width: width),
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    fontFamily: _font,
    textTheme: text,
    visualDensity: VisualDensity.standard,
    splashFactory: InkRipple.splashFactory,
    hoverColor: hover,
    highlightColor: Colors.transparent,
    splashColor: press,
    focusColor: hover,
  );

  return base.copyWith(
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    dividerColor: c.line,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: Tokens.gutter,
      iconTheme: IconThemeData(color: c.text, size: 22),
      actionsIconTheme: IconThemeData(color: c.muted, size: 22),
      titleTextStyle: text.headlineSmall,
    ),
    iconTheme: IconThemeData(color: c.text, size: 22),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: buttonShape,
        elevation: 0,
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s20, vertical: Tokens.s12),
        textStyle: labelStyle,
        disabledBackgroundColor: c.surfaceHi,
        disabledForegroundColor: c.faint,
      ).copyWith(overlayColor: overlay(c.onAccent)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: buttonShape,
        elevation: 0,
        backgroundColor: c.surfaceHi,
        foregroundColor: c.text,
        minimumSize: const Size(64, 44),
        textStyle: labelStyle,
      ).copyWith(overlayColor: overlay(c.text)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: buttonShape,
        side: BorderSide(color: c.line),
        foregroundColor: c.text,
        minimumSize: const Size(64, 44),
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s16, vertical: Tokens.s12),
        textStyle: labelStyle,
      ).copyWith(overlayColor: overlay(c.text)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: buttonShape,
        foregroundColor: c.accent,
        minimumSize: const Size(48, 40),
        padding: const EdgeInsets.symmetric(horizontal: Tokens.s12, vertical: Tokens.s8),
        textStyle: labelStyle,
      ).copyWith(overlayColor: overlay(c.accent)),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: c.muted,
        hoverColor: hover,
        highlightColor: press,
        minimumSize: const Size.square(40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusChip)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.accent,
      foregroundColor: c.onAccent,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 2,
      highlightElevation: 0,
      extendedTextStyle: labelStyle,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusSurface)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(buttonShape),
        side: WidgetStatePropertyAll(BorderSide(color: c.line)),
        textStyle: WidgetStatePropertyAll(labelStyle),
        minimumSize: const WidgetStatePropertyAll(Size(64, 40)),
        backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? tint : null),
        foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : c.muted),
        overlayColor: overlay(c.text),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: chipShape,
      side: WidgetStateBorderSide.resolveWith(
        (s) => BorderSide(color: s.contains(WidgetState.selected) ? Colors.transparent : c.line),
      ),
      color: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? tint : Colors.transparent),
      labelStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w500, color: c.text),
      secondaryLabelStyle: text.labelLarge!.copyWith(color: c.accent),
      padding: const EdgeInsets.symmetric(horizontal: Tokens.s8, vertical: Tokens.s4),
      iconTheme: IconThemeData(color: c.muted, size: 16),
      checkmarkColor: c.accent,
      showCheckmark: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceHi,
      hoverColor: c.text.withValues(alpha: 0.03),
      contentPadding: const EdgeInsets.symmetric(horizontal: Tokens.s16, vertical: Tokens.s12),
      border: inputBorder(Colors.transparent),
      enabledBorder: inputBorder(Colors.transparent),
      disabledBorder: inputBorder(Colors.transparent),
      focusedBorder: inputBorder(c.accent, 1.5),
      errorBorder: inputBorder(c.danger),
      focusedErrorBorder: inputBorder(c.danger, 1.5),
      hintStyle: text.bodyMedium!.copyWith(color: c.faint),
      labelStyle: text.bodyMedium!.copyWith(color: c.muted),
      helperStyle: text.bodySmall,
      errorStyle: text.bodySmall!.copyWith(color: c.danger),
      prefixIconColor: c.muted,
      suffixIconColor: c.muted,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionColor: c.accent.withValues(alpha: 0.3),
      selectionHandleColor: c.accent,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onAccent : c.muted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : c.surfaceHi),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.transparent : c.line,
      ),
      overlayColor: overlay(c.accent),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusMark)),
      side: BorderSide(color: c.faint, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : null),
      checkColor: WidgetStatePropertyAll(c.onAccent),
      overlayColor: overlay(c.accent),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : c.faint),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.accent,
      inactiveTrackColor: c.line,
      thumbColor: c.accent,
      overlayColor: c.accent.withValues(alpha: 0.12),
      trackHeight: 3,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
      minVerticalPadding: Tokens.s12,
      horizontalTitleGap: Tokens.s16,
      iconColor: c.muted,
      textColor: c.text,
      titleTextStyle: text.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
      subtitleTextStyle: text.bodySmall,
      selectedColor: c.accent,
      selectedTileColor: tint,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      dragHandleColor: c.line,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.radiusSheet)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.muted),
      actionsPadding: const EdgeInsets.fromLTRB(Tokens.s24, 0, Tokens.s24, Tokens.s20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusSheet)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surfaceHi,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.4),
      textStyle: text.bodyMedium,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusInput)),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.surfaceHi),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusInput))),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 500),
      textStyle: text.labelMedium!.copyWith(color: c.bg),
      decoration: BoxDecoration(color: c.text, borderRadius: BorderRadius.circular(Tokens.radiusMark)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.surfaceHi,
      elevation: 2,
      actionTextColor: c.accent,
      contentTextStyle: text.bodyMedium,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusInput)),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: c.accent,
      textColor: c.onAccent,
      textStyle: const TextStyle(fontFamily: _font, fontSize: 10, fontWeight: FontWeight.w700),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: tint,
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusChip)),
      height: 64,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(size: 22, color: s.contains(WidgetState.selected) ? c.accent : c.muted),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelMedium!.copyWith(
          color: s.contains(WidgetState.selected) ? c.text : c.muted,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.bg,
      indicatorColor: tint,
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusChip)),
      selectedIconTheme: IconThemeData(size: 22, color: c.accent),
      unselectedIconTheme: IconThemeData(size: 22, color: c.muted),
      selectedLabelTextStyle: text.labelMedium!.copyWith(color: c.text, fontWeight: FontWeight.w600),
      unselectedLabelTextStyle: text.labelMedium,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.line,
      circularTrackColor: Colors.transparent,
      linearMinHeight: 3,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(6),
      radius: const Radius.circular(3),
      thumbColor: WidgetStatePropertyAll(c.muted.withValues(alpha: 0.35)),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusSurface)),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: c.muted,
      collapsedIconColor: c.muted,
      shape: const Border(),
      collapsedShape: const Border(),
    ),
  );
}
