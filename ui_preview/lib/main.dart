import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// FlClash UI 预览（仅供审批，不是正式版）
///
/// - 布局、导航、卡片结构沿用原版：桌面左侧栏 + 主面板，
///   手机（宽度 ≤ 600）底部导航，仪表盘卡片顺序与原版默认一致。
/// - 设计变更：去掉莫奈与 Material 3 粉彩语言，扁平细线 + 黑白灰
///   + 单强调色（见 app_theme.dart），主题只剩强调色 + 自动/浅色/深色。
/// - 数据为演示数据，按钮可点、开关可拨、页面可切换，
///   但不连接任何真实核心。正式版仍面向 macOS / Android / Linux，
///   Web 只是预览载体。
///
/// 预览参数（URL 查询串，方便截图与分享定位）：
///   ?theme=dark|light   初始浅/深色
///   ?page=dashboard|proxies|profiles|requests|connections|tools|theme
///   ?frame=mobile|desktop  强制手机/桌面外框
///   ?accent=blue|orange|lime  强调色（电光蓝/国际橙/青柠）
void main() {
  final params = Uri.base.queryParameters;
  runApp(PreviewApp(params: params));
}

const _font = 'NotoSansSC';
const _monoFont = 'JetBrainsMono';

enum _Page { dashboard, proxies, profiles, requests, connections, tools }

extension on _Page {
  String get label => switch (this) {
    _Page.dashboard => '仪表盘',
    _Page.proxies => '代理',
    _Page.profiles => '配置',
    _Page.requests => '请求',
    _Page.connections => '连接',
    _Page.tools => '工具',
  };

  IconData get icon => switch (this) {
    _Page.dashboard => Icons.space_dashboard,
    _Page.proxies => Icons.article,
    _Page.profiles => Icons.folder,
    _Page.requests => Icons.view_timeline,
    _Page.connections => Icons.ballot,
    _Page.tools => Icons.construction,
  };
}

class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key, required this.params});

  final Map<String, String> params;

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  late ThemeMode _themeMode;
  late AppAccent _accent;
  late _Page _page;
  bool _inThemePage = false;
  // null = 跟随窗口宽度；true = 强制手机外框；false = 强制桌面外框
  bool? _forceMobile;
  bool _running = true;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.params['theme'] == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;
    _accent = AppAccent.values.firstWhere(
      (p) => p.name == widget.params['accent'],
      orElse: () => AppAccent.blue,
    );
    final pageName = widget.params['page'];
    if (pageName == 'theme') {
      _page = _Page.tools;
      _inThemePage = true;
    } else {
      _page = _Page.values.firstWhere(
        (p) => p.name == pageName,
        orElse: () => _Page.dashboard,
      );
    }
    _forceMobile = switch (widget.params['frame']) {
      'mobile' => true,
      'desktop' => false,
      _ => null,
    };
  }

  void _go(_Page page) => setState(() {
    _page = page;
    _inThemePage = false;
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlClash UI 预览',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.light(_accent, fontFamily: _font),
      darkTheme: AppTheme.dark(_accent, fontFamily: _font),
      home: Builder(
        builder: (context) {
          final scheme = Theme.of(context).colorScheme;
          return Scaffold(
            backgroundColor: scheme.surfaceContainer,
            body: Column(
              children: [
                _PreviewBar(
                  themeMode: _themeMode,
                  accent: _accent,
                  onAccentChanged: (p) => setState(() => _accent = p),
                  forceMobile: _forceMobile,
                  onThemeChanged: (mode) => setState(() => _themeMode = mode),
                  onFrameChanged: (v) => setState(() => _forceMobile = v),
                ),
                Expanded(child: _buildFrame(context)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFrame(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = _forceMobile ?? constraints.maxWidth <= 600;
        final frameWidth = isMobile
            ? math.min(420.0, constraints.maxWidth)
            : math.min(1240.0, constraints.maxWidth);
        final scheme = Theme.of(context).colorScheme;
        return Center(
          child: Container(
            width: frameWidth,
            height: constraints.maxHeight,
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border.symmetric(
                vertical: BorderSide(color: scheme.outlineVariant),
              ),
            ),
            child: isMobile ? _buildMobile(context) : _buildDesktop(context),
          ),
        );
      },
    );
  }

  Widget _pageBody() {
    if (_inThemePage) {
      return _ThemePage(
        accent: _accent,
        onAccentChanged: (p) => setState(() => _accent = p),
        themeMode: _themeMode,
        onThemeChanged: (mode) => setState(() => _themeMode = mode),
        onBack: () => setState(() => _inThemePage = false),
      );
    }
    return switch (_page) {
      _Page.dashboard => _DashboardPage(
        running: _running,
        onToggleRunning: () => setState(() => _running = !_running),
      ),
      _Page.proxies => const _ProxiesPage(),
      _Page.profiles => const _ProfilesPage(),
      _Page.requests => const _RequestsPage(),
      _Page.connections => const _ConnectionsPage(),
      _Page.tools => _ToolsPage(
        onOpenTheme: () => setState(() => _inThemePage = true),
      ),
    };
  }

  Widget _buildDesktop(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pages = _Page.values;
    return Row(
      children: [
        Material(
          color: scheme.surfaceContainer,
          child: Column(
            children: [
              const SizedBox(height: 18),
              _AppLogo(scheme: scheme),
              const SizedBox(height: 12),
              Expanded(
                child: NavigationRail(
                  labelType: NavigationRailLabelType.all,
                  selectedIndex: pages.indexOf(_page),
                  onDestinationSelected: (i) => _go(pages[i]),
                  destinations: [
                    for (final page in pages)
                      NavigationRailDestination(
                        icon: Icon(page.icon),
                        label: Text(page.label),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: '折叠标签',
                onPressed: () {},
                icon: const Icon(Icons.menu),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        Expanded(child: _pageBody()),
      ],
    );
  }

  Widget _buildMobile(BuildContext context) {
    const pages = [_Page.dashboard, _Page.proxies, _Page.profiles, _Page.tools];
    final index = pages.contains(_page) ? pages.indexOf(_page) : 3;
    return Column(
      children: [
        Expanded(child: _pageBody()),
        NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => _go(pages[i]),
          destinations: [
            for (final page in pages)
              NavigationDestination(icon: Icon(page.icon), label: page.label),
          ],
        ),
      ],
    );
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: scheme.onSurface,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Stack(
        children: [
          Center(child: Icon(Icons.flight, color: scheme.surface, size: 22)),
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 预览专用控制条，不属于 App 设计本身。
class _PreviewBar extends StatelessWidget {
  const _PreviewBar({
    required this.themeMode,
    required this.accent,
    required this.onAccentChanged,
    required this.forceMobile,
    required this.onThemeChanged,
    required this.onFrameChanged,
  });

  final ThemeMode themeMode;
  final AppAccent accent;
  final ValueChanged<AppAccent> onAccentChanged;
  final bool? forceMobile;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<bool?> onFrameChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.visibility_outlined,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '预览 · ${accent.label}',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _AccentDots(accent: accent, onChanged: onAccentChanged),
          const SizedBox(width: 10),
          _BarToggle(
            options: const ['浅色', '深色'],
            selected: themeMode == ThemeMode.dark ? 1 : 0,
            onChanged: (i) =>
                onThemeChanged(i == 1 ? ThemeMode.dark : ThemeMode.light),
          ),
          const SizedBox(width: 8),
          _BarToggle(
            options: const ['桌面', '手机'],
            selected: forceMobile == true ? 1 : 0,
            onChanged: (i) => onFrameChanged(i == 1),
          ),
        ],
      ),
    );
  }
}

/// 预览条上的强调色切换：三个纯色圆点，选中带描边圈。
class _AccentDots extends StatelessWidget {
  const _AccentDots({required this.accent, required this.onChanged});

  final AppAccent accent;
  final ValueChanged<AppAccent> onChanged;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final p in AppAccent.values) ...[
          Tooltip(
            message: p.label,
            child: GestureDetector(
              onTap: () => onChanged(p),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.of(brightness),
                  border: Border.all(
                    color: p == accent
                        ? scheme.onSurface
                        : scheme.outlineVariant,
                    width: p == accent ? 2 : 1,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _BarToggle extends StatelessWidget {
  const _BarToggle({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < options.length; i++)
            GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: i == selected ? scheme.onSurface : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  options[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: i == selected
                        ? scheme.surface
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 页面骨架：标题栏 + 内容区，与原版 CommonScaffold 的观感一致。
class _PageScaffold extends StatelessWidget {
  const _PageScaffold({
    required this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButton,
    this.onBack,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: onBack == null
            ? null
            : IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
        title: Text(title),
        actions: [...actions, const SizedBox(width: 8)],
      ),
      floatingActionButton: floatingActionButton,
      body: body,
    );
  }
}

/// 原版 CommonCard 的新版：卡面比背景亮一档 + 细描边 + 柔和阴影，
/// 选中时描边变主色并加粗。
class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.title,
    this.icon,
    this.selected = false,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.trailing,
    this.height,
  });

  final Widget child;
  final String? title;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Widget? trailing;

  /// 仪表盘网格里同行卡片等高用；列表里不传，按内容高度。
  final double? height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (title != null) ...[
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title!,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
        ],
        child,
      ],
    );
    final card = Material(
      color: scheme.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 1.6 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: content),
      ),
    );
    return height == null ? card : SizedBox(height: height, child: card);
  }
}

TextStyle _numStyle(
  BuildContext context,
  double size, {
  FontWeight weight = FontWeight.w600,
  Color? color,
}) {
  return TextStyle(
    fontFamily: _monoFont,
    // 等宽字体没有汉字，混排时回退到正文字体，避免豆腐块
    fontFamilyFallback: const [_font],
    fontSize: size,
    fontWeight: weight,
    color: color ?? Theme.of(context).colorScheme.onSurface,
  );
}

/// 三个页面右下角统一的胶囊按钮：白/深灰底 + 发丝边 + 蓝色圆标 + 黑字。
/// 主页是播放/暂停标 + 计时，代理是延迟测试，配置是添加配置。
class _PillFab extends StatelessWidget {
  const _PillFab({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Widget icon;
  final Widget label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLight = scheme.brightness == Brightness.light;
    return Material(
      color: isLight ? scheme.surfaceContainerLowest : scheme.surfaceContainer,
      shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: isLight ? 0.12 : 0.5),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                height: 40,
                width: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: icon,
              ),
            ),
            label,
            const SizedBox(width: 20),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 仪表盘：卡片顺序与原版 defaultDashboardWidgets 一致
// 网络速度 / 系统代理 / 虚拟网卡 / 出站模式 / 网络检测 / 流量统计 / 内网 IP
// ---------------------------------------------------------------------------

class _DashboardPage extends StatefulWidget {
  const _DashboardPage({required this.running, required this.onToggleRunning});

  final bool running;
  final VoidCallback onToggleRunning;

  @override
  State<_DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<_DashboardPage> {
  String _mode = '规则';
  bool _systemProxy = true;
  bool _tun = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _PageScaffold(
      title: '仪表盘',
      actions: [
        _CoreStatusPill(running: widget.running),
        IconButton(
          tooltip: '编辑卡片',
          onPressed: () {},
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
      floatingActionButton: _PillFab(
        onPressed: widget.onToggleRunning,
        icon: Icon(
          widget.running ? Icons.pause : Icons.play_arrow,
          color: scheme.onPrimary,
          size: 22,
        ),
        label: widget.running
            ? Text(
                '01:23:45',
                style: _numStyle(context, 15, color: scheme.onSurface),
              )
            : const SizedBox.shrink(),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const spacing = 14.0;
          final perRow = constraints.maxWidth > 900 ? 4 : 2;
          final cardW =
              (constraints.maxWidth - 32 - spacing * (perRow - 1)) / perRow;
          final wideW = math.min(
            constraints.maxWidth - 32,
            cardW * 2 + spacing,
          );
          Widget sized(double width, Widget child) =>
              SizedBox(width: width, child: child);
          final isDesktop = perRow == 4;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                sized(wideW, _NetworkSpeedCard(running: widget.running)),
                sized(
                  cardW,
                  _switchCard(
                    height: isDesktop ? 178 : 124,
                    title: '系统代理',
                    icon: Icons.lan_outlined,
                    value: _systemProxy && widget.running,
                    onChanged: (v) => setState(() => _systemProxy = v),
                  ),
                ),
                sized(
                  cardW,
                  _switchCard(
                    height: isDesktop ? 178 : 124,
                    title: '虚拟网卡',
                    icon: Icons.vpn_lock_outlined,
                    value: _tun && widget.running,
                    onChanged: (v) => setState(() => _tun = v),
                  ),
                ),
                sized(cardW, _outboundCard()),
                sized(cardW, _networkDetectionCard()),
                sized(cardW, _trafficCard(height: isDesktop ? 184 : 150)),
                sized(cardW, _intranetCard(height: isDesktop ? 184 : 150)),
                sized(cardW, _memoryCard()),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _switchCard({
    required double height,
    required String title,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return _Card(
      height: height,
      title: title,
      icon: icon,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value ? '已开启' : '已关闭',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: value ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _outboundCard() {
    return _Card(
      height: 184,
      title: '出站模式',
      icon: Icons.call_split_sharp,
      child: Column(
        children: [
          for (final mode in ['规则', '全局', '直连'])
            _RadioRow(
              label: mode,
              selected: _mode == mode,
              onTap: () => setState(() => _mode = mode),
            ),
        ],
      ),
    );
  }

  Widget _networkDetectionCard() {
    final scheme = Theme.of(context).colorScheme;
    return _Card(
      height: 184,
      title: '网络检测',
      icon: Icons.public,
      trailing: IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: () {},
        icon: const Icon(Icons.refresh, size: 18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('203.0.113.42', style: _numStyle(context, 17)),
          const SizedBox(height: 6),
          Text(
            '香港 · 示例出口',
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: SemanticColors.success(scheme.brightness),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text('延迟 38 ms', style: _numStyle(context, 13)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _trafficCard({required double height}) {
    final scheme = Theme.of(context).colorScheme;
    return _Card(
      height: height,
      title: '流量统计',
      icon: Icons.data_usage,
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: CustomPaint(
              painter: _DonutPainter(
                fraction: 0.62,
                fg: scheme.primary,
                bg: scheme.surfaceContainerHighest,
              ),
              child: Center(child: Text('62%', style: _numStyle(context, 13))),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            // 手机窄卡里数字不换行，整体等比缩小
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '↓ 128.4 GB',
                    softWrap: false,
                    style: _numStyle(context, 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '↑ 21.7 GB',
                    softWrap: false,
                    style: _numStyle(
                      context,
                      14,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '总量 256 GB',
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _intranetCard({required double height}) {
    final scheme = Theme.of(context).colorScheme;
    return _Card(
      height: height,
      title: '内网 IP',
      icon: Icons.router_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('192.168.1.8', style: _numStyle(context, 17)),
          const SizedBox(height: 6),
          Text(
            '混合端口 7890',
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _memoryCard() {
    final scheme = Theme.of(context).colorScheme;
    return _Card(
      height: 150,
      title: '内存信息',
      icon: Icons.memory,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('86.2 MB', style: _numStyle(context, 17)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: 0.34, minHeight: 6),
          ),
          const SizedBox(height: 6),
          Text(
            '核心占用',
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _CoreStatusPill extends StatelessWidget {
  const _CoreStatusPill({required this.running});

  final bool running;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final success = SemanticColors.success(scheme.brightness);
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: running ? success : scheme.onSurfaceVariant,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            running ? '核心已连接' : '核心未启动',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: running ? success : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _NetworkSpeedCard extends StatelessWidget {
  const _NetworkSpeedCard({required this.running});

  final bool running;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _Card(
      height: 178,
      title: '网络速度',
      icon: Icons.speed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(Icons.arrow_downward, size: 20, color: scheme.primary),
              const SizedBox(width: 4),
              Text(running ? '8.42' : '0.00', style: _numStyle(context, 30)),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  'MB/s',
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_upward,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                running ? '1.16 MB/s' : '0.00 MB/s',
                style: _numStyle(context, 15, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 56,
            width: double.infinity,
            child: CustomPaint(
              painter: _SparklinePainter(
                values: running
                    ? const [2, 3.2, 2.6, 4.8, 4.1, 6.2, 5.4, 7.8, 6.9, 8.42]
                    : const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
                line: scheme.primary,
                lineEnd: scheme.primary,
                fill: scheme.primary.withValues(alpha: 0.06),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.values,
    required this.line,
    required this.lineEnd,
    required this.fill,
  });

  final List<double> values;
  final Color line;
  final Color lineEnd;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final maxV = math.max(1.0, values.reduce(math.max));
    final stepX = size.width / (values.length - 1);
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          i * stepX,
          size.height - (values[i] / maxV) * (size.height - 6) - 3,
        ),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final cur = points[i];
      final midX = (prev.dx + cur.dx) / 2;
      path.cubicTo(midX, prev.dy, midX, cur.dy, cur.dx, cur.dy);
    }
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fillPath, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [line, lineEnd],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.values != values || old.line != line || old.lineEnd != lineEnd;
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.fraction, required this.fg, required this.bg});

  final double fraction;
  final Color fg;
  final Color bg;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(4), 0, math.pi * 2, false, paint..color = bg);
    canvas.drawArc(
      rect.deflate(4),
      -math.pi / 2,
      math.pi * 2 * fraction,
      false,
      paint..color = fg,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.fraction != fraction || old.fg != fg || old.bg != bg;
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outline,
                  width: selected ? 6 : 2,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 代理：分组切换 + 节点卡片网格，选中态描边加粗 + 反色对勾
// 延迟只用灰阶深浅区分：越快越黑（深色模式越白），不引入红绿
// ---------------------------------------------------------------------------

class _ProxyNode {
  const _ProxyNode(this.name, this.detail, this.delay);

  final String name;
  final String detail;
  final int? delay; // null = 超时
}

class _ProxiesPage extends StatefulWidget {
  const _ProxiesPage();

  @override
  State<_ProxiesPage> createState() => _ProxiesPageState();
}

class _ProxiesPageState extends State<_ProxiesPage> {
  String _group = '节点选择';
  String _selected = '香港 01';

  static const _groups = ['节点选择', '自动选择', '故障转移', '流媒体', 'AI 服务'];

  static const _nodes = [
    _ProxyNode('香港 01', 'Hysteria2 · hk01.example.com', 38),
    _ProxyNode('香港 02', 'Trojan · hk02.example.com', 52),
    _ProxyNode('日本 01', 'Shadowsocks · jp01.example.com', 76),
    _ProxyNode('日本 02', 'VMess · jp02.example.com', 91),
    _ProxyNode('新加坡 01', 'Hysteria2 · sg01.example.com', 64),
    _ProxyNode('美国 01', 'Trojan · us01.example.com', 158),
    _ProxyNode('美国 02', 'Shadowsocks · us02.example.com', 183),
    _ProxyNode('台湾 01', 'VMess · tw01.example.com', 58),
    _ProxyNode('韩国 01', 'Trojan · kr01.example.com', 88),
    _ProxyNode('英国 01', 'Hysteria2 · uk01.example.com', 212),
    _ProxyNode('德国 01', 'Shadowsocks · de01.example.com', null),
    _ProxyNode('直连', 'DIRECT', 6),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _PageScaffold(
      title: '代理',
      actions: [
        IconButton(
          tooltip: '测速',
          onPressed: () {},
          icon: const Icon(Icons.bolt_outlined),
        ),
        IconButton(
          tooltip: '排序',
          onPressed: () {},
          icon: const Icon(Icons.sort),
        ),
      ],
      floatingActionButton: _PillFab(
        onPressed: () {},
        icon: Icon(Icons.network_ping, color: scheme.onPrimary, size: 20),
        label: Text(
          '延迟测试',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: '搜索节点',
                prefixIcon: Icon(Icons.search, color: scheme.onSurfaceVariant),
                isDense: true,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final group in _groups) ...[
                  _GroupChip(
                    label: group,
                    selected: _group == group,
                    onTap: () => setState(() => _group = group),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final perRow = constraints.maxWidth > 900
                    ? 4
                    : constraints.maxWidth > 600
                    ? 3
                    : 2;
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: perRow,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 104,
                  ),
                  itemCount: _nodes.length,
                  itemBuilder: (context, i) => _nodeCard(_nodes[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _nodeCard(_ProxyNode node) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _selected == node.name;
    // 延迟语义色（调过的柔和色）：<80 绿，<160 琥珀，其余红；超时删除线
    final delayColor = node.delay == null
        ? SemanticColors.danger(scheme.brightness)
        : node.delay! < 80
        ? SemanticColors.success(scheme.brightness)
        : node.delay! < 160
        ? SemanticColors.warning(scheme.brightness)
        : SemanticColors.danger(scheme.brightness);
    return _Card(
      selected: selected,
      onTap: () => setState(() => _selected = node.name),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  node.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (selected)
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, size: 13, color: scheme.onPrimary),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            node.detail,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          Text(
            node.delay == null ? '超时' : '${node.delay} ms',
            style: _numStyle(context, 13, color: delayColor).copyWith(
              decoration: node.delay == null
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupChip extends StatelessWidget {
  const _GroupChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.onSurface : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: selected ? scheme.onSurface : scheme.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              color: selected ? scheme.surface : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 配置：订阅卡片列表，选中描边加粗，流量进度条灰阶
// ---------------------------------------------------------------------------

class _Profile {
  const _Profile(this.name, this.updated, this.used, this.total, this.nodes);

  final String name;
  final String updated;
  final double used; // GB
  final double total; // GB
  final int nodes;
}

class _ProfilesPage extends StatefulWidget {
  const _ProfilesPage();

  @override
  State<_ProfilesPage> createState() => _ProfilesPageState();
}

class _ProfilesPageState extends State<_ProfilesPage> {
  String _selected = '主力订阅';

  static const _profiles = [
    _Profile('主力订阅', '今天 08:30 更新', 128.4, 256, 42),
    _Profile('备用订阅', '昨天 21:04 更新', 12.6, 100, 28),
    _Profile('本地配置', '手动导入 · config.yaml', 0, 0, 16),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _PageScaffold(
      title: '配置',
      actions: [
        IconButton(
          tooltip: '添加配置',
          onPressed: () {},
          icon: const Icon(Icons.add),
        ),
      ],
      floatingActionButton: _PillFab(
        onPressed: () {},
        icon: Icon(Icons.add, color: scheme.onPrimary, size: 22),
        label: Text(
          '添加配置',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: '粘贴订阅链接导入',
              prefixIcon: Icon(Icons.link, color: scheme.onSurfaceVariant),
              suffixIcon: TextButton(onPressed: () {}, child: const Text('导入')),
              isDense: true,
            ),
          ),
          const SizedBox(height: 16),
          for (final profile in _profiles) ...[
            _profileCard(profile),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _profileCard(_Profile profile) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _selected == profile.name;
    final hasQuota = profile.total > 0;
    return _Card(
      selected: selected,
      onTap: () => setState(() => _selected = profile.name),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.description_outlined,
                  size: 20,
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${profile.updated} · ${profile.nodes} 个节点',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, size: 13, color: scheme.onPrimary),
                ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
            ],
          ),
          if (hasQuota) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: profile.used / profile.total,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '已用 ${profile.used.toStringAsFixed(1)} GB',
                  style: _numStyle(context, 12, color: scheme.onSurfaceVariant),
                ),
                Text(
                  '共 ${profile.total.toStringAsFixed(0)} GB · 剩 ${(profile.total - profile.used).toStringAsFixed(1)} GB',
                  style: _numStyle(context, 12, color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 请求 / 连接（桌面端页面，简版列表）
// ---------------------------------------------------------------------------

class _RequestsPage extends StatelessWidget {
  const _RequestsPage();

  static const _rows = [
    ('api.example.com', '节点选择 · 香港 01', 'DOMAIN-SUFFIX', '38 ms'),
    ('cdn.static.example.net', '流媒体 · 日本 01', 'GEOSITE', '76 ms'),
    ('update.example.org', '直连', 'DOMAIN', '6 ms'),
    ('telemetry.example.com', 'REJECT', 'DOMAIN-SUFFIX', '—'),
    ('chat.example.ai', 'AI 服务 · 美国 01', 'DOMAIN-SUFFIX', '158 ms'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _PageScaffold(
      title: '请求',
      actions: [
        IconButton(
          tooltip: '暂停',
          onPressed: () {},
          icon: const Icon(Icons.pause_circle_outline),
        ),
      ],
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: _rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final (host, chain, rule, delay) = _rows[i];
          final rejected = chain == 'REJECT';
          return _Card(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  rejected ? Icons.block : Icons.arrow_outward,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        host,
                        style: _numStyle(context, 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$chain · $rule',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  delay,
                  style: _numStyle(context, 13, color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ConnectionsPage extends StatelessWidget {
  const _ConnectionsPage();

  static const _rows = [
    ('浏览器', '142 条连接', '↓ 8.42 MB/s'),
    ('聊天应用', '18 条连接', '↓ 0.36 MB/s'),
    ('系统服务', '64 条连接', '↓ 0.12 MB/s'),
    ('下载工具', '9 条连接', '↓ 2.05 MB/s'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _PageScaffold(
      title: '连接',
      actions: [
        IconButton(
          tooltip: '断开全部',
          onPressed: () {},
          icon: const Icon(Icons.link_off),
        ),
      ],
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: _rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final (app, count, speed) = _rows[i];
          return _Card(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        count,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(speed, style: _numStyle(context, 13)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 工具：设置入口列表
// ---------------------------------------------------------------------------

class _ToolsPage extends StatelessWidget {
  const _ToolsPage({required this.onOpenTheme});

  final VoidCallback onOpenTheme;

  @override
  Widget build(BuildContext context) {
    return _PageScaffold(
      title: '工具',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _toolGroup(context, [
            _ToolItem(
              Icons.palette_outlined,
              '主题',
              '强调色 · 自动/浅色/深色',
              onOpenTheme,
            ),
            _ToolItem(Icons.tune, '应用设置', '语言、启动、更新', () {}),
            _ToolItem(Icons.backup_outlined, '备份与恢复', 'WebDAV 同步', () {}),
          ]),
          const SizedBox(height: 14),
          _toolGroup(context, [
            _ToolItem(
              Icons.storage_outlined,
              '资源',
              'GeoIP / GeoSite 数据',
              () {},
            ),
            _ToolItem(Icons.view_timeline_outlined, '请求', '实时请求记录', () {}),
            _ToolItem(Icons.ballot_outlined, '连接', '当前活动连接', () {}),
            _ToolItem(Icons.adb_outlined, '日志', '核心运行日志', () {}),
          ]),
          const SizedBox(height: 14),
          _toolGroup(context, [
            _ToolItem(Icons.info_outline, '关于', 'FlClash · 新主题预览', () {}),
          ]),
        ],
      ),
    );
  }

  Widget _toolGroup(BuildContext context, List<_ToolItem> items) {
    final scheme = Theme.of(context).colorScheme;
    return _Card(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ListTile(
              leading: Icon(items[i].icon),
              title: Text(
                items[i].title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                items[i].subtitle,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
              trailing: Icon(
                Icons.chevron_right,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
              onTap: items[i].onTap,
            ),
            if (i < items.length - 1)
              Divider(height: 1, indent: 56, color: scheme.outlineVariant),
          ],
        ],
      ),
    );
  }
}

class _ToolItem {
  const _ToolItem(this.icon, this.title, this.subtitle, this.onTap);

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

// ---------------------------------------------------------------------------
// 主题页：去掉莫奈之后，设置只剩强调色、模式与文字大小
// 原版的「主题色」色盘、「配色风格」选择、自定义颜色全部移除
// ---------------------------------------------------------------------------

class _ThemePage extends StatefulWidget {
  const _ThemePage({
    required this.accent,
    required this.onAccentChanged,
    required this.themeMode,
    required this.onThemeChanged,
    required this.onBack,
  });

  final AppAccent accent;
  final ValueChanged<AppAccent> onAccentChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onBack;

  @override
  State<_ThemePage> createState() => _ThemePageState();
}

class _ThemePageState extends State<_ThemePage> {
  double _textScale = 1.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final modes = [
      (ThemeMode.system, Icons.auto_mode, '自动'),
      (ThemeMode.light, Icons.light_mode_outlined, '浅色'),
      (ThemeMode.dark, Icons.dark_mode_outlined, '深色'),
    ];
    return _PageScaffold(
      title: '主题',
      onBack: widget.onBack,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _SectionHeader(icon: Icons.brightness_high_outlined, label: '主题模式'),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (mode, icon, label) in modes) ...[
                Expanded(child: _modeCard(mode, icon, label)),
                if (mode != modes.last.$1) const SizedBox(width: 12),
              ],
            ],
          ),
          const SizedBox(height: 24),
          _SectionHeader(icon: Icons.palette_outlined, label: '强调色'),
          const SizedBox(height: 12),
          for (final accent in AppAccent.values) ...[
            _accentCard(accent),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 24),
          _SectionHeader(icon: Icons.text_fields, label: '文字大小'),
          const SizedBox(height: 12),
          _Card(
            child: Row(
              children: [
                Text(
                  'A',
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _textScale,
                    min: 0.8,
                    max: 1.4,
                    divisions: 6,
                    onChanged: (v) => setState(() => _textScale = v),
                  ),
                ),
                const Text('A', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  '${(_textScale * 100).round()}%',
                  style: _numStyle(context, 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '说明：原版的主题色色盘与配色风格（莫奈取色）已移除，'
            '界面为黑白灰 + 单个强调色，不再跟随壁纸变化；'
            '原「纯黑模式」开关随之取消。',
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _accentCard(AppAccent accent) {
    final scheme = Theme.of(context).colorScheme;
    final selected = widget.accent == accent;
    return _Card(
      selected: selected,
      onTap: () => widget.onAccentChanged(accent),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: accent.of(scheme.brightness),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              accent.label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (selected) Icon(Icons.check, size: 18, color: scheme.primary),
        ],
      ),
    );
  }

  Widget _modeCard(ThemeMode mode, IconData icon, String label) {
    final scheme = Theme.of(context).colorScheme;
    final selected = widget.themeMode == mode;
    return _Card(
      selected: selected,
      onTap: () => widget.onThemeChanged(mode),
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          Icon(
            icon,
            size: 26,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
