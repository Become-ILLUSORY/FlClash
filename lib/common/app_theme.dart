import 'package:flutter/material.dart';

/// 固定配色（替代 Material You / 莫奈动态取色）
///
/// 只改配色，不改布局与组件形状：
/// - 删除 dynamic_color 壁纸/系统取色、种子色生成、配色风格、主题色色盘。
/// - 黑白灰打底，背景/卡面/边框为中性灰阶；全局一个强调色：电光蓝，
///   只出现在开关、选中标记、图表、启动按钮上。
/// - 选中容器（导航指示器、选中卡片）用浅蓝，深色下用深蓝，
///   保持原版布局的层级关系，只换颜色。
/// - 主题设置只剩自动（跟随系统）/ 浅色 / 深色 + 文字大小。
class AppTheme {
  AppTheme._();

  /// 电光蓝：浅色压深保对比度，深色提亮保对比度
  static const _primaryLight = Color(0xFF0066FF);
  static const _primaryDark = Color(0xFF4D94FF);

  static ColorScheme scheme(Brightness brightness) {
    return brightness == Brightness.light ? _light : _dark;
  }

  static const _light = ColorScheme(
    brightness: Brightness.light,
    primary: _primaryLight,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCE9FF),
    onPrimaryContainer: Color(0xFF0A2A5E),
    secondary: Color(0xFF525252),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE3EDFF),
    onSecondaryContainer: Color(0xFF0B2A5B),
    tertiary: Color(0xFF737373),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFF0F0F0),
    onTertiaryContainer: Color(0xFF262626),
    error: Color(0xFFDC2626),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFEF2F2),
    onErrorContainer: Color(0xFF7F1D1D),
    surface: Color(0xFFFCFCFC),
    onSurface: Color(0xFF111111),
    onSurfaceVariant: Color(0xFF666666),
    surfaceDim: Color(0xFFF0F0F1),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF5F5F6),
    surfaceContainer: Color(0xFFEFF0F2),
    surfaceContainerHigh: Color(0xFFE8E9EC),
    surfaceContainerHighest: Color(0xFFDEDFE3),
    outline: Color(0xFFC9CBD1),
    outlineVariant: Color(0xFFE4E5E8),
    inverseSurface: Color(0xFF111111),
    onInverseSurface: Color(0xFFFAFAFA),
    inversePrimary: _primaryDark,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  static const _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: _primaryDark,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF12315F),
    onPrimaryContainer: Color(0xFFD6E6FF),
    secondary: Color(0xFFA3A3A3),
    onSecondary: Color(0xFF111111),
    secondaryContainer: Color(0xFF16305E),
    onSecondaryContainer: Color(0xFFD6E6FF),
    tertiary: Color(0xFF8A8A8A),
    onTertiary: Color(0xFF111111),
    tertiaryContainer: Color(0xFF1F1F1F),
    onTertiaryContainer: Color(0xFFE5E5E5),
    error: Color(0xFFF87171),
    onError: Color(0xFF450A0A),
    errorContainer: Color(0xFF2A1212),
    onErrorContainer: Color(0xFFFECACA),
    surface: Color(0xFF0A0A0A),
    onSurface: Color(0xFFEDEDED),
    onSurfaceVariant: Color(0xFF9A9A9A),
    surfaceDim: Color(0xFF0A0A0A),
    surfaceBright: Color(0xFF262626),
    surfaceContainerLowest: Color(0xFF000000),
    surfaceContainerLow: Color(0xFF141414),
    surfaceContainer: Color(0xFF1A1A1A),
    surfaceContainerHigh: Color(0xFF202020),
    surfaceContainerHighest: Color(0xFF2A2A2A),
    outline: Color(0xFF3A3A3A),
    outlineVariant: Color(0xFF262626),
    inverseSurface: Color(0xFFF5F5F5),
    onInverseSurface: Color(0xFF111111),
    inversePrimary: _primaryLight,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  /// 启动/暂停按钮：强调色实心白字（只改颜色，形状保持原版）
  static FloatingActionButtonThemeData fabTheme(Brightness brightness) {
    final scheme = AppTheme.scheme(brightness);
    return FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
    );
  }
}

/// 语义色：延迟、状态、错误。只用于小面积文字/圆点。
class SemanticColors {
  SemanticColors._();

  static Color success(Brightness b) =>
      b == Brightness.light ? const Color(0xFF15803D) : const Color(0xFF4ADE80);

  static Color warning(Brightness b) =>
      b == Brightness.light ? const Color(0xFFB45309) : const Color(0xFFFBBF24);

  static Color danger(Brightness b) =>
      b == Brightness.light ? const Color(0xFFDC2626) : const Color(0xFFF87171);
}
