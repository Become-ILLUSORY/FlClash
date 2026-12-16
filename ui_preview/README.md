# FlClash 黑白 UI 预览

仅供 UI 审批的独立 Flutter 工程。Web 只是预览载体，正式版仍面向
macOS / Android / Linux，不做 Web 版。

原 App 本身无法直接跑 Web（大量 `dart:io`、原生核心、托盘/窗口插件，
且没有 web 目录），所以预览单独成工程：布局、导航、卡片结构按原版复刻，
数据为演示数据，不连接真实核心。

## 设计变更（相对原版）

只改配色体系，不改布局：

- **删除莫奈风格**：去掉 `dynamic_color` 壁纸/系统动态取色、
  `ColorScheme.fromSeed` 种子色生成、`DynamicSchemeVariant` 配色风格、
  主题色色盘与自定义颜色。
- **黑就是黑，白就是白**：整套配色只有灰阶。浅色纯白底 `#FFFFFF`，
  深色纯黑底 `#000000`（原「纯黑模式」开关取消，深色即纯黑）。
- **主题设置只剩三档**：自动（跟随系统）/ 浅色 / 深色，外加文字大小。
- 层级靠明度差 + 细描边表达；选中/激活态用反色
  （浅色黑底白字、深色白底黑字），这是唯一的强调手段。
- 延迟、状态、错误也不引入红绿等语义色，靠灰阶深浅、文案和图标区分。

主题定义在 `lib/mono_theme.dart`，不依赖预览工程代码，
定稿后直接移入主工程 `lib/common/` 使用。

## 运行预览

```bash
cd ui_preview
flutter run -d chrome
# 或构建静态文件后用任意静态服务器打开 build/web
flutter build web --release
```

预览页顶部有一条控制条（不属于 App 设计），可切换浅/深色与桌面/手机外框。
也可用 URL 参数定位：`?theme=dark&page=proxies&frame=mobile`，
page 可选 dashboard / proxies / profiles / requests / connections /
tools / theme。

## 定稿后的移植清单（审批通过再做）

1. `lib/mono_theme.dart` 移入主工程，`application.dart` 改用
   `MonoTheme.light()/dark()`，`themeMode` 沿用现有设置（自动/浅/深）。
2. 删除 `dynamic_color`、`material_color_utilities` 依赖，
   以及 `state.dart` 里取系统色板的代码。
3. `ThemeProps` 删除 `primaryColor` / `primaryColors` /
   `schemeVariant` / `pureBlack` 字段（含 freezed 生成代码与旧配置迁移：
   读到旧字段直接忽略）。
4. 主题设置页删除色盘与配色风格选择，只留模式与文字大小。
5. 全局排查写死的彩色（图表、状态色、节点延迟色等），
   统一收敛到灰阶或 `colorScheme` 角色色。
6. macOS / Android / Linux 三端构建验证，重点看侧栏、底栏、
   FAB、开关、选中卡片在浅/深两套下的对比度。
