import 'package:flutter/material.dart';

/// Restrained desktop workbench tokens (Plan A).
@immutable
class KinoTokens extends ThemeExtension<KinoTokens> {
  const KinoTokens({
    required this.canvasBg,
    required this.sidebarBg,
    required this.panelBg,
    required this.subtleBg,
    required this.hoverBg,
    required this.hairline,
    required this.hairlineStrong,
    required this.textPrimary,
    required this.textMuted,
    required this.textFaint,
    required this.terminalBg,
    required this.terminalFg,
    required this.statusOk,
    required this.statusWarn,
    required this.statusErr,
  });

  final Color canvasBg;
  final Color sidebarBg;
  final Color panelBg;
  final Color subtleBg;
  final Color hoverBg;
  final Color hairline;
  final Color hairlineStrong;
  final Color textPrimary;
  final Color textMuted;
  final Color textFaint;
  final Color terminalBg;
  final Color terminalFg;
  final Color statusOk;
  final Color statusWarn;
  final Color statusErr;

  static const dark = KinoTokens(
    canvasBg: Color(0xFF111215),
    sidebarBg: Color(0xFF15171B),
    panelBg: Color(0xFF181A1F),
    subtleBg: Color(0xFF20232A),
    hoverBg: Color(0xFF262A33),
    hairline: Color(0x14FFFFFF),
    hairlineStrong: Color(0x24FFFFFF),
    textPrimary: Color(0xFFEBECEF),
    textMuted: Color(0xFF939AA8),
    textFaint: Color(0xFF666D7B),
    terminalBg: Color(0xFF0C0D10),
    terminalFg: Color(0xFFD5DAE3),
    statusOk: Color(0xFF34C77B),
    statusWarn: Color(0xFFE5A93B),
    statusErr: Color(0xFFE55D67),
  );

  static const light = KinoTokens(
    canvasBg: Color(0xFFF4F5F7),
    sidebarBg: Color(0xFFECEEF2),
    panelBg: Color(0xFFFFFFFF),
    subtleBg: Color(0xFFF1F3F6),
    hoverBg: Color(0xFFE6EAF0),
    hairline: Color(0x160F172A),
    hairlineStrong: Color(0x280F172A),
    textPrimary: Color(0xFF161A23),
    textMuted: Color(0xFF5B6474),
    textFaint: Color(0xFF8A93A4),
    terminalBg: Color(0xFF17191F),
    terminalFg: Color(0xFFD5DAE3),
    statusOk: Color(0xFF1E9E5A),
    statusWarn: Color(0xFFC58216),
    statusErr: Color(0xFFD03E49),
  );

  @override
  KinoTokens copyWith({
    Color? canvasBg,
    Color? sidebarBg,
    Color? panelBg,
    Color? subtleBg,
    Color? hoverBg,
    Color? hairline,
    Color? hairlineStrong,
    Color? textPrimary,
    Color? textMuted,
    Color? textFaint,
    Color? terminalBg,
    Color? terminalFg,
    Color? statusOk,
    Color? statusWarn,
    Color? statusErr,
  }) {
    return KinoTokens(
      canvasBg: canvasBg ?? this.canvasBg,
      sidebarBg: sidebarBg ?? this.sidebarBg,
      panelBg: panelBg ?? this.panelBg,
      subtleBg: subtleBg ?? this.subtleBg,
      hoverBg: hoverBg ?? this.hoverBg,
      hairline: hairline ?? this.hairline,
      hairlineStrong: hairlineStrong ?? this.hairlineStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      terminalBg: terminalBg ?? this.terminalBg,
      terminalFg: terminalFg ?? this.terminalFg,
      statusOk: statusOk ?? this.statusOk,
      statusWarn: statusWarn ?? this.statusWarn,
      statusErr: statusErr ?? this.statusErr,
    );
  }

  @override
  KinoTokens lerp(KinoTokens? other, double t) {
    if (other is! KinoTokens) return this;
    return KinoTokens(
      canvasBg: Color.lerp(canvasBg, other.canvasBg, t)!,
      sidebarBg: Color.lerp(sidebarBg, other.sidebarBg, t)!,
      panelBg: Color.lerp(panelBg, other.panelBg, t)!,
      subtleBg: Color.lerp(subtleBg, other.subtleBg, t)!,
      hoverBg: Color.lerp(hoverBg, other.hoverBg, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      hairlineStrong: Color.lerp(hairlineStrong, other.hairlineStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      terminalBg: Color.lerp(terminalBg, other.terminalBg, t)!,
      terminalFg: Color.lerp(terminalFg, other.terminalFg, t)!,
      statusOk: Color.lerp(statusOk, other.statusOk, t)!,
      statusWarn: Color.lerp(statusWarn, other.statusWarn, t)!,
      statusErr: Color.lerp(statusErr, other.statusErr, t)!,
    );
  }
}

KinoTokens kinoTokensOf(BuildContext context) =>
    Theme.of(context).extension<KinoTokens>() ?? KinoTokens.dark;

const String kUiFont = 'MiSans';
const String kMonoFont = 'CascadiaMono';

ThemeData buildKinoTheme(Color seed, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final tokens = isDark ? KinoTokens.dark : KinoTokens.light;
  final baseScheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
  );
  final scheme = baseScheme.copyWith(
    surface: tokens.panelBg,
    surfaceContainerLowest: tokens.canvasBg,
    surfaceContainerLow: tokens.sidebarBg,
    surfaceContainer: tokens.panelBg,
    surfaceContainerHigh: tokens.subtleBg,
    surfaceContainerHighest: tokens.hoverBg,
    outline: tokens.hairlineStrong,
    outlineVariant: tokens.hairline,
    onSurface: tokens.textPrimary,
    onSurfaceVariant: tokens.textMuted,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: tokens.canvasBg,
    fontFamily: kUiFont,
    visualDensity: VisualDensity.compact,
    extensions: [tokens],
    dividerTheme: DividerThemeData(
      color: tokens.hairline,
      thickness: 1,
      space: 1,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tokens.panelBg,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: tokens.hairlineStrong),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: tokens.subtleBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: tokens.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: tokens.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: scheme.primary, width: 1.2),
      ),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 3,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
      activeTrackColor: scheme.primary,
      inactiveTrackColor: tokens.hairlineStrong,
      thumbColor: scheme.primary,
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 350),
      textStyle: TextStyle(
        fontFamily: kUiFont,
        fontSize: 12,
        color: isDark ? const Color(0xFF161A23) : const Color(0xFFF4F5F7),
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFFE6E9EF) : const Color(0xFF1F242D),
        borderRadius: BorderRadius.circular(6),
      ),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(5),
      radius: const Radius.circular(999),
      thumbColor: WidgetStatePropertyAll(tokens.hairlineStrong),
    ),
  );
}
