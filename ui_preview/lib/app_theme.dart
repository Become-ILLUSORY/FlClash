import 'package:flutter/material.dart';

/// FlClash 新主题（替代 Material You / 莫奈）
///
/// 上一版的教训：只换色号、保留 Material 3 的粉彩容器、药丸指示器、
/// 大圆角，看起来仍然是莫奈。这版换的是设计语言本身：
///
/// - 扁平 + 1px 发丝线边框 + 小圆角（卡片 10、按钮 8），无阴影堆叠。
/// - 黑白灰打底，背景/卡面/边框全是中性灰阶，不带色相的粉彩容器。
/// - 全局只留一个强调色，只出现在开关、选中标记、图表线、链接上；
///   选中态靠加粗 + 强调色小标记，不用整块彩色药丸。
/// - 主题设置：强调色（三选一）+ 自动/浅色/深色 + 文字大小。
///   删除 dynamic_color、种子色、配色风格、主题色色盘、纯黑开关。
///
/// 本文件不依赖预览工程代码，定稿后可直接移入主工程 lib/common/。
enum AppAccent {
  blue('电光蓝', Color(0xFF0066FF), Color(0xFF4D94FF)),
  orange('国际橙', Color(0xFFF24E00), Color(0xFFFF6B2C)),
  lime('青柠', Color(0xFF4D7C0F), Color(0xFFA3E635));

  const AppAccent(this.label, this.light, this.dark);

  final String label;

  /// 浅色模式下的强调色（压深保证白底对比度）
  final Color light;

  /// 深色模式下的强调色（提亮保证黑底对比度）
  final Color dark;

  Color of(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;
}

/// 语义色：延迟、状态、错误。只用于小面积文字/圆点，不做大面积容器。
class SemanticColors {
  const SemanticColors._();

  static Color success(Brightness b) =>
      b == Brightness.light ? const Color(0xFF15803D) : const Color(0xFF4ADE80);

  static Color warning(Brightness b) =>
      b == Brightness.light ? const Color(0xFFB45309) : const Color(0xFFFBBF24);

  static Color danger(Brightness b) =>
      b == Brightness.light ? const Color(0xFFDC2626) : const Color(0xFFF87171);
}

class AppTheme {
  AppTheme._();

  static ColorScheme scheme(AppAccent accent, Brightness brightness) {
    final a = accent.of(brightness);
    if (brightness == Brightness.light) {
      return ColorScheme(
        brightness: brightness,
        primary: a,
        onPrimary: const Color(0xFFFFFFFF),
        // 容器一律中性灰，拒绝粉彩
        primaryContainer: const Color(0xFFF0F0F0),
        onPrimaryContainer: const Color(0xFF111111),
        secondary: const Color(0xFF525252),
        onSecondary: const Color(0xFFFFFFFF),
        secondaryContainer: const Color(0xFFECEEF1),
        onSecondaryContainer: const Color(0xFF111111),
        tertiary: const Color(0xFF737373),
        onTertiary: const Color(0xFFFFFFFF),
        tertiaryContainer: const Color(0xFFF5F5F5),
        onTertiaryContainer: const Color(0xFF262626),
        error: const Color(0xFFDC2626),
        onError: const Color(0xFFFFFFFF),
        errorContainer: const Color(0xFFFEF2F2),
        onErrorContainer: const Color(0xFF7F1D1D),
        surface: const Color(0xFFFAFAFA),
        onSurface: const Color(0xFF111111),
        onSurfaceVariant: const Color(0xFF737373),
        surfaceDim: const Color(0xFFF0F0F0),
        surfaceBright: const Color(0xFFFFFFFF),
        surfaceContainerLowest: const Color(0xFFFFFFFF),
        surfaceContainerLow: const Color(0xFFFFFFFF),
        surfaceContainer: const Color(0xFFF5F5F5),
        surfaceContainerHigh: const Color(0xFFF0F0F0),
        surfaceContainerHighest: const Color(0xFFE5E5E5),
        outline: const Color(0xFFD4D4D4),
        outlineVariant: const Color(0xFFE5E5E5),
        inverseSurface: const Color(0xFF111111),
        onInverseSurface: const Color(0xFFFAFAFA),
        inversePrimary: accent.dark,
        shadow: const Color(0xFF000000),
        scrim: const Color(0xFF000000),
        surfaceTint: Colors.transparent,
      );
    }
    return ColorScheme(
      brightness: brightness,
      primary: a,
      onPrimary: accent == AppAccent.lime
          ? const Color(0xFF1A2E05)
          : const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFF1F1F1F),
      onPrimaryContainer: const Color(0xFFF5F5F5),
      secondary: const Color(0xFFA3A3A3),
      onSecondary: const Color(0xFF111111),
      secondaryContainer: const Color(0xFF232323),
      onSecondaryContainer: const Color(0xFFF5F5F5),
      tertiary: const Color(0xFF8A8A8A),
      onTertiary: const Color(0xFF111111),
      tertiaryContainer: const Color(0xFF1A1A1A),
      onTertiaryContainer: const Color(0xFFE5E5E5),
      error: const Color(0xFFF87171),
      onError: const Color(0xFF450A0A),
      errorContainer: const Color(0xFF2A1212),
      onErrorContainer: const Color(0xFFFECACA),
      surface: const Color(0xFF0A0A0A),
      onSurface: const Color(0xFFEDEDED),
      onSurfaceVariant: const Color(0xFF8A8A8A),
      surfaceDim: const Color(0xFF0A0A0A),
      surfaceBright: const Color(0xFF262626),
      surfaceContainerLowest: const Color(0xFF000000),
      surfaceContainerLow: const Color(0xFF111111),
      surfaceContainer: const Color(0xFF161616),
      surfaceContainerHigh: const Color(0xFF1F1F1F),
      surfaceContainerHighest: const Color(0xFF262626),
      outline: const Color(0xFF333333),
      outlineVariant: const Color(0xFF262626),
      inverseSurface: const Color(0xFFF5F5F5),
      onInverseSurface: const Color(0xFF111111),
      inversePrimary: accent.light,
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      surfaceTint: Colors.transparent,
    );
  }

  static ThemeData light(AppAccent accent, {String? fontFamily}) =>
      _build(scheme(accent, Brightness.light), fontFamily: fontFamily);

  static ThemeData dark(AppAccent accent, {String? fontFamily}) =>
      _build(scheme(accent, Brightness.dark), fontFamily: fontFamily);

  static ThemeData _build(ColorScheme scheme, {String? fontFamily}) {
    final border = scheme.outlineVariant;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      splashColor: scheme.onSurface.withValues(alpha: 0.05),
      highlightColor: scheme.onSurface.withValues(alpha: 0.03),
      hoverColor: scheme.onSurface.withValues(alpha: 0.03),
      dividerTheme: DividerThemeData(color: border, thickness: 1),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: border),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: scheme.onSurface,
        ),
      ),
      // 导航选中：不要药丸指示器，靠图标/文字变色加粗
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        selectedIconTheme: IconThemeData(color: scheme.primary),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          color: scheme.onSurfaceVariant,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.onSurface,
          foregroundColor: scheme.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: scheme.onSurfaceVariant),
      ),
      // 启动按钮：强调色实心 + 投影，全局最醒目的一个元素
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.surfaceContainerLow;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      // 分组标签：描边小方块，选中黑底白字
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: scheme.onSurface,
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: scheme.surface,
        ),
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onSurface;
            }
            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.surface;
            }
            return scheme.onSurfaceVariant;
          }),
          side: WidgetStateProperty.all(BorderSide(color: scheme.outline)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.1),
        trackHeight: 3,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          side: BorderSide(color: border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: scheme.onInverseSurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          color: scheme.onInverseSurface,
        ),
      ),
    );
  }
}
