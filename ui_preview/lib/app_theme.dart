import 'package:flutter/material.dart';

/// FlClash 固定配色主题（替代 Material You / 莫奈动态取色）
///
/// 设计原则：
/// - 不要莫奈 ≠ 不要颜色。莫奈的问题是跟着壁纸/系统乱变、没有设计；
///   这里是几套固定配好的色，不随壁纸、系统强调色变化。
/// - 每套配色 = 一个主色 + 一个辅色 + 带色温的中性色阶。
///   背景不用纯黑纯白：浅色是带色温的纸面，深色是带色相的墨色，
///   这样才有层次、不阴间。
/// - 强调只用主色/辅色：选中态、开关、图表、启动按钮；
///   其余界面保持中性，颜色才显得贵。
/// - 主题设置只有两件事：配色方案（三选一）+ 模式（自动/浅色/深色）。
///   删除 dynamic_color、种子色生成、配色风格、自定义主题色。
///
/// 本文件不依赖预览工程的任何代码，定稿后可直接移入主工程 lib/common/。
enum AppPalette {
  /// 黛青：青绿主色 + 琥珀辅色，清爽、偏工具感
  teal('黛青', '青绿 · 琥珀'),

  /// 藏蓝·朱红：藏蓝主色 + 朱红辅色 + 米白纸面，沉稳、有东方感
  navy('藏蓝·朱红', '藏蓝 · 朱红 · 米白'),

  /// 紫藤：紫主色 + 薄荷辅色，柔和、偏现代
  violet('紫藤', '紫 · 薄荷');

  const AppPalette(this.label, this.description);

  final String label;
  final String description;
}

/// 语义色：延迟、状态、错误。三套配色共用，只随明暗变化，
/// 都是调过的柔和色，不用 Colors.green / Colors.red 这种生色。
class SemanticColors {
  const SemanticColors._();

  static Color success(Brightness b) =>
      b == Brightness.light ? const Color(0xFF1F9D66) : const Color(0xFF4CC38A);

  static Color warning(Brightness b) =>
      b == Brightness.light ? const Color(0xFFD98A16) : const Color(0xFFF0B35E);

  static Color danger(Brightness b) =>
      b == Brightness.light ? const Color(0xFFD64545) : const Color(0xFFFF7A72);
}

class AppTheme {
  AppTheme._();

  static ColorScheme scheme(AppPalette palette, Brightness brightness) {
    return switch ((palette, brightness)) {
      (AppPalette.teal, Brightness.light) => _tealLight,
      (AppPalette.teal, Brightness.dark) => _tealDark,
      (AppPalette.navy, Brightness.light) => _navyLight,
      (AppPalette.navy, Brightness.dark) => _navyDark,
      (AppPalette.violet, Brightness.light) => _violetLight,
      (AppPalette.violet, Brightness.dark) => _violetDark,
    };
  }

  static ThemeData light(AppPalette palette, {String? fontFamily}) =>
      _build(scheme(palette, Brightness.light), fontFamily: fontFamily);

  static ThemeData dark(AppPalette palette, {String? fontFamily}) =>
      _build(scheme(palette, Brightness.dark), fontFamily: fontFamily);

  // ---- 黛青 -------------------------------------------------------------
  static const _tealLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0E7C7B),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD9ECEA),
    onPrimaryContainer: Color(0xFF073F3E),
    secondary: Color(0xFFD98A16),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFBEDD2),
    onSecondaryContainer: Color(0xFF5C3A05),
    tertiary: Color(0xFF5B7C99),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFDFE9F1),
    onTertiaryContainer: Color(0xFF22384C),
    error: Color(0xFFD64545),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFBE3E1),
    onErrorContainer: Color(0xFF6B1712),
    surface: Color(0xFFF4F7F6),
    onSurface: Color(0xFF14201F),
    onSurfaceVariant: Color(0xFF5F7370),
    surfaceDim: Color(0xFFE6ECEA),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFEFF4F3),
    surfaceContainer: Color(0xFFE7EFED),
    surfaceContainerHigh: Color(0xFFDCE7E4),
    surfaceContainerHighest: Color(0xFFCFDEDB),
    outline: Color(0xFFB9CCC8),
    outlineVariant: Color(0xFFDCE7E4),
    inverseSurface: Color(0xFF14201F),
    onInverseSurface: Color(0xFFEAF3F1),
    inversePrimary: Color(0xFF35C4B5),
    shadow: Color(0xFF0B2B2A),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  static const _tealDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF35C4B5),
    onPrimary: Color(0xFF04211D),
    primaryContainer: Color(0xFF0E3A36),
    onPrimaryContainer: Color(0xFFB8EDE6),
    secondary: Color(0xFFF0B35E),
    onSecondary: Color(0xFF3D2703),
    secondaryContainer: Color(0xFF4A340E),
    onSecondaryContainer: Color(0xFFFBE3BC),
    tertiary: Color(0xFF9DBFD8),
    onTertiary: Color(0xFF122A3D),
    tertiaryContainer: Color(0xFF24425C),
    onTertiaryContainer: Color(0xFFD6E7F3),
    error: Color(0xFFFF7A72),
    onError: Color(0xFF4A0E0A),
    errorContainer: Color(0xFF5C1D18),
    onErrorContainer: Color(0xFFFBD9D5),
    surface: Color(0xFF0B1214),
    onSurface: Color(0xFFE4F0EE),
    onSurfaceVariant: Color(0xFF93A8A4),
    surfaceDim: Color(0xFF0B1214),
    surfaceBright: Color(0xFF24393B),
    surfaceContainerLowest: Color(0xFF080E10),
    surfaceContainerLow: Color(0xFF101A1C),
    surfaceContainer: Color(0xFF142124),
    surfaceContainerHigh: Color(0xFF1A2B2E),
    surfaceContainerHighest: Color(0xFF22373A),
    outline: Color(0xFF365154),
    outlineVariant: Color(0xFF24393B),
    inverseSurface: Color(0xFFE4F0EE),
    onInverseSurface: Color(0xFF14201F),
    inversePrimary: Color(0xFF0E7C7B),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  // ---- 藏蓝·朱红 ---------------------------------------------------------
  static const _navyLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF23406B),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCE6F2),
    onPrimaryContainer: Color(0xFF12263F),
    secondary: Color(0xFFD95030),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFBE3DC),
    onSecondaryContainer: Color(0xFF5F1E0E),
    tertiary: Color(0xFF6A8EA0),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFE0EAF0),
    onTertiaryContainer: Color(0xFF2C4350),
    error: Color(0xFFC93A3A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF5F1212),
    surface: Color(0xFFF6F4EF),
    onSurface: Color(0xFF1C2430),
    onSurfaceVariant: Color(0xFF6E7683),
    surfaceDim: Color(0xFFEAE5D9),
    surfaceBright: Color(0xFFFFFDF8),
    surfaceContainerLowest: Color(0xFFFFFDF8),
    surfaceContainerLow: Color(0xFFFBF8F1),
    surfaceContainer: Color(0xFFF1EBDF),
    surfaceContainerHigh: Color(0xFFE9E1D1),
    surfaceContainerHighest: Color(0xFFDFD4BF),
    outline: Color(0xFFC4B99F),
    outlineVariant: Color(0xFFE3DCD0),
    inverseSurface: Color(0xFF1C2430),
    onInverseSurface: Color(0xFFF3EFE5),
    inversePrimary: Color(0xFF8FB4DE),
    shadow: Color(0xFF2A2118),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  static const _navyDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF7FB0E0),
    onPrimary: Color(0xFF0A1E38),
    primaryContainer: Color(0xFF1E3A5F),
    onPrimaryContainer: Color(0xFFD6E6F7),
    secondary: Color(0xFFFF7A59),
    onSecondary: Color(0xFF471505),
    secondaryContainer: Color(0xFF5C2412),
    onSecondaryContainer: Color(0xFFFFDCCF),
    tertiary: Color(0xFFA8C4D4),
    onTertiary: Color(0xFF1C3442),
    tertiaryContainer: Color(0xFF2E4A5C),
    onTertiaryContainer: Color(0xFFDCEAF2),
    error: Color(0xFFFF7A72),
    onError: Color(0xFF4A0E0A),
    errorContainer: Color(0xFF5C1D18),
    onErrorContainer: Color(0xFFFBD9D5),
    surface: Color(0xFF0C1220),
    onSurface: Color(0xFFE8EDF5),
    onSurfaceVariant: Color(0xFF9AA7BB),
    surfaceDim: Color(0xFF0C1220),
    surfaceBright: Color(0xFF2A3C5E),
    surfaceContainerLowest: Color(0xFF090E19),
    surfaceContainerLow: Color(0xFF101827),
    surfaceContainer: Color(0xFF142034),
    surfaceContainerHigh: Color(0xFF1B2A45),
    surfaceContainerHighest: Color(0xFF24365A),
    outline: Color(0xFF3D5480),
    outlineVariant: Color(0xFF243350),
    inverseSurface: Color(0xFFE8EDF5),
    onInverseSurface: Color(0xFF1C2430),
    inversePrimary: Color(0xFF23406B),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  // ---- 紫藤 -------------------------------------------------------------
  static const _violetLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF6D5BD0),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE3DEFA),
    onPrimaryContainer: Color(0xFF2A1F63),
    secondary: Color(0xFF12876C),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD9F2EA),
    onSecondaryContainer: Color(0xFF06382C),
    tertiary: Color(0xFFC05A8A),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFF8E0EC),
    onTertiaryContainer: Color(0xFF571F3B),
    error: Color(0xFFD64545),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFBE3E1),
    onErrorContainer: Color(0xFF6B1712),
    surface: Color(0xFFF6F5FA),
    onSurface: Color(0xFF211D33),
    onSurfaceVariant: Color(0xFF6F6A85),
    surfaceDim: Color(0xFFE9E6F3),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF0EEF8),
    surfaceContainer: Color(0xFFE9E5F5),
    surfaceContainerHigh: Color(0xFFDFD9F0),
    surfaceContainerHighest: Color(0xFFD2C9E8),
    outline: Color(0xFFB7AED4),
    outlineVariant: Color(0xFFE0DCEC),
    inverseSurface: Color(0xFF211D33),
    onInverseSurface: Color(0xFFEFECFA),
    inversePrimary: Color(0xFFB7A9FF),
    shadow: Color(0xFF241B4D),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  static const _violetDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA99BFF),
    onPrimary: Color(0xFF1B1440),
    primaryContainer: Color(0xFF322A63),
    onPrimaryContainer: Color(0xFFE3DEFA),
    secondary: Color(0xFF3ED6B5),
    onSecondary: Color(0xFF04382C),
    secondaryContainer: Color(0xFF0B4A3B),
    onSecondaryContainer: Color(0xFFC4F2E6),
    tertiary: Color(0xFFF0A6C8),
    onTertiary: Color(0xFF471A30),
    tertiaryContainer: Color(0xFF5C2A44),
    onTertiaryContainer: Color(0xFFF8E0EC),
    error: Color(0xFFFF7A72),
    onError: Color(0xFF4A0E0A),
    errorContainer: Color(0xFF5C1D18),
    onErrorContainer: Color(0xFFFBD9D5),
    surface: Color(0xFF100E1A),
    onSurface: Color(0xFFECE9FA),
    onSurfaceVariant: Color(0xFFA49DC0),
    surfaceDim: Color(0xFF100E1A),
    surfaceBright: Color(0xFF332D57),
    surfaceContainerLowest: Color(0xFF0C0A15),
    surfaceContainerLow: Color(0xFF151228),
    surfaceContainer: Color(0xFF1A1633),
    surfaceContainerHigh: Color(0xFF221C42),
    surfaceContainerHighest: Color(0xFF2C2554),
    outline: Color(0xFF4A4180),
    outlineVariant: Color(0xFF2C2750),
    inverseSurface: Color(0xFFECE9FA),
    onInverseSurface: Color(0xFF211D33),
    inversePrimary: Color(0xFF6D5BD0),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  static ThemeData _build(ColorScheme scheme, {String? fontFamily}) {
    final borderColor = scheme.outlineVariant;
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: borderColor),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      splashColor: scheme.primary.withValues(alpha: 0.08),
      highlightColor: scheme.primary.withValues(alpha: 0.05),
      hoverColor: scheme.onSurface.withValues(alpha: 0.04),
      dividerTheme: DividerThemeData(color: borderColor, thickness: 1),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        shape: cardShape,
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
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      // 侧栏/底栏选中指示器：主色浅容器，不用生硬的反色块
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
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
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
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
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: scheme.onSurfaceVariant),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.surfaceContainerLowest;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primary,
        labelStyle: TextStyle(fontFamily: fontFamily, fontSize: 13),
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primaryContainer;
            }
            return scheme.surfaceContainer;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onPrimaryContainer;
            }
            return scheme.onSurfaceVariant;
          }),
          side: WidgetStateProperty.all(BorderSide(color: borderColor)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: borderColor),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          side: BorderSide(color: borderColor),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: scheme.onInverseSurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(8),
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
