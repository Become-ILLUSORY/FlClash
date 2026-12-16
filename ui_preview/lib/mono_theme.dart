import 'package:flutter/material.dart';

/// FlClash 黑白主题（替代 Material You / 莫奈动态取色）
///
/// 设计原则：
/// - 黑就是黑，白就是白。整套配色只有灰阶，没有色相。
/// - 不再从壁纸/系统取色（dynamic_color），不再有种子色
///   （ColorScheme.fromSeed）和配色风格（DynamicSchemeVariant）。
/// - 层级靠明度差 + 描边表达，不靠色相：卡片描边、选中态反色。
/// - 选中/激活 = 反色（浅色模式黑底白字，深色模式白底黑字），
///   这是全应用唯一的强调手段，因此必须克制，只用在真正的选中态。
/// - 深色模式背景为纯黑 #000000，浅色模式背景为纯白 #FFFFFF。
///
/// 本文件不依赖预览工程的任何代码，定稿后可直接移入
/// 主工程 lib/common/ 并在 application.dart 中引用。
class MonoTheme {
  MonoTheme._();

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    // 主色即纯黑：按钮、选中态、开关开启态
    primary: Color(0xFF000000),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF000000),
    onPrimaryContainer: Color(0xFFFFFFFF),
    // 次级容器：导航指示器、选中卡片底色（浅灰，不抢戏）
    secondary: Color(0xFF525252),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFEDEDED),
    onSecondaryContainer: Color(0xFF000000),
    tertiary: Color(0xFF737373),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFF0F0F0),
    onTertiaryContainer: Color(0xFF171717),
    // 错误同样不用红色，靠文案与图标表达；删除等危险操作用反色按钮
    error: Color(0xFF000000),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFEDEDED),
    onErrorContainer: Color(0xFF000000),
    // 表面层级：纯白打底，容器逐级加深
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0A0A0A),
    onSurfaceVariant: Color(0xFF666666),
    surfaceDim: Color(0xFFF0F0F0),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFAFAFA),
    surfaceContainer: Color(0xFFF5F5F5),
    surfaceContainerHigh: Color(0xFFEEEEEE),
    surfaceContainerHighest: Color(0xFFE5E5E5),
    outline: Color(0xFFD4D4D4),
    outlineVariant: Color(0xFFE8E8E8),
    inverseSurface: Color(0xFF0A0A0A),
    onInverseSurface: Color(0xFFFAFAFA),
    inversePrimary: Color(0xFFFFFFFF),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    // 主色即纯白：与浅色模式严格镜像
    primary: Color(0xFFFFFFFF),
    onPrimary: Color(0xFF000000),
    primaryContainer: Color(0xFFFFFFFF),
    onPrimaryContainer: Color(0xFF000000),
    secondary: Color(0xFFD4D4D4),
    onSecondary: Color(0xFF000000),
    secondaryContainer: Color(0xFF262626),
    onSecondaryContainer: Color(0xFFFFFFFF),
    tertiary: Color(0xFFA3A3A3),
    onTertiary: Color(0xFF000000),
    tertiaryContainer: Color(0xFF1F1F1F),
    onTertiaryContainer: Color(0xFFF5F5F5),
    error: Color(0xFFFFFFFF),
    onError: Color(0xFF000000),
    errorContainer: Color(0xFF262626),
    onErrorContainer: Color(0xFFFFFFFF),
    // 纯黑打底（原 pureBlack 选项成为深色模式的默认且唯一形态）
    surface: Color(0xFF000000),
    onSurface: Color(0xFFFAFAFA),
    onSurfaceVariant: Color(0xFFA3A3A3),
    surfaceDim: Color(0xFF000000),
    surfaceBright: Color(0xFF262626),
    surfaceContainerLowest: Color(0xFF000000),
    surfaceContainerLow: Color(0xFF0A0A0A),
    surfaceContainer: Color(0xFF141414),
    surfaceContainerHigh: Color(0xFF1C1C1C),
    surfaceContainerHighest: Color(0xFF262626),
    outline: Color(0xFF333333),
    outlineVariant: Color(0xFF262626),
    inverseSurface: Color(0xFFFAFAFA),
    onInverseSurface: Color(0xFF0A0A0A),
    inversePrimary: Color(0xFF000000),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  static ThemeData light({String? fontFamily}) =>
      _build(lightScheme, fontFamily: fontFamily);

  static ThemeData dark({String? fontFamily}) =>
      _build(darkScheme, fontFamily: fontFamily);

  static ThemeData _build(ColorScheme scheme, {String? fontFamily}) {
    final isLight = scheme.brightness == Brightness.light;
    // 描边是黑白体系里区分层级的主要手段，统一收敛到一条线
    final borderColor = scheme.outlineVariant;
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: borderColor),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      // 去掉 Material 默认的彩色涟漪倾向，统一为灰阶
      splashColor: scheme.onSurface.withValues(alpha: 0.06),
      highlightColor: scheme.onSurface.withValues(alpha: 0.04),
      hoverColor: scheme.onSurface.withValues(alpha: 0.04),
      dividerTheme: DividerThemeData(color: borderColor, thickness: 1),
      cardTheme: CardThemeData(
        color: scheme.surface,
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
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      // 桌面侧栏：与原版一致用 surfaceContainer 打底，
      // 选中指示器改为反色药丸，图标随之反色
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primary,
        selectedIconTheme: IconThemeData(color: scheme.onPrimary),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          color: scheme.onSurfaceVariant,
        ),
      ),
      // 手机底栏：同理，指示器反色
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        indicatorColor: scheme.primary,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      // 主按钮：黑底白字 / 白底黑字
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
        style: TextButton.styleFrom(foregroundColor: scheme.onSurface),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: scheme.onSurfaceVariant),
      ),
      // FAB（仪表盘启动按钮）：反色，是页面上最醒目的元素
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      // 开关：开启 = 反色轨道，关闭 = 灰轨道
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return isLight ? const Color(0xFFFFFFFF) : const Color(0xFFA3A3A3);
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
              return scheme.primary;
            }
            return scheme.surfaceContainer;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onPrimary;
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
        overlayColor: scheme.onSurface.withValues(alpha: 0.08),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: borderColor),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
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
