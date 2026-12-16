# FlClash UI 预览

仅供 UI 审批的独立 Flutter 工程。Web 只是预览载体，正式版仍面向
macOS / Android / Linux，不做 Web 版。

原 App 本身无法直接跑 Web（大量 `dart:io`、原生核心、托盘/窗口插件，
且没有 web 目录），所以预览单独成工程：布局、导航、卡片结构按原版复刻，
数据为演示数据，不连接真实核心。

## 设计变更（相对原版）

只改配色体系，不改布局：

- **删除莫奈风格**：去掉 `dynamic_color` 壁纸/系统动态取色、
  `ColorScheme.fromSeed` 种子色生成、`DynamicSchemeVariant` 配色风格、
  主题色色盘与自定义颜色。不要莫奈 ≠ 不要颜色。
- **三套固定配色**（不随壁纸/系统变化），每套含浅/深两版：
  - 黛青：青绿主色 + 琥珀辅色
  - 藏蓝·朱红：藏蓝主色 + 朱红辅色 + 米白纸面
  - 紫藤：紫主色 + 薄荷辅色
- 背景不用纯黑纯白：浅色是带色温的纸面，深色是带色相的墨色，
  卡面与背景差一档明度，层级靠明度 + 细描边 + 柔和阴影。
- 强调只用主色/辅色：选中态、开关、图表渐变、启动按钮；
  延迟/状态用调过的柔和语义色（绿/琥珀/红），不用生色。
- **主题设置只剩**：配色方案（三选一）+ 自动（跟随系统）/浅色/深色
  + 文字大小。原「纯黑模式」开关取消。

主题定义在 `lib/app_theme.dart`，不依赖预览工程代码，
定稿后直接移入主工程 `lib/common/` 使用。

## 运行预览

```bash
cd ui_preview
flutter run -d chrome
```

URL 参数方便定位截图：`?theme=light|dark`、`?palette=teal|navy|violet`、
`?page=dashboard|proxies|profiles|requests|connections|tools|theme`、
`?frame=mobile|desktop`。顶部控制条（配色圆点/浅深/桌面手机）是预览专用，
不属于 App 设计。

## 截图

`flutter test --update-goldens test/screenshot_test.dart` 生成
`test/goldens/` 下三套配色的审批图，同时是视觉回归基线。

## 云端编译

`.github/workflows/ui-preview.yaml`：推送到 `ui/monochrome-preview`
分支自动触发，Flutter SDK / pub / 构建产物三层缓存，
产物为 Web 静态文件 + 截图两个 artifact。

## 审批通过后的移植清单（未实施）

1. `lib/app_theme.dart` 移入主工程，`application.dart` 改用
   `AppTheme.light()/dark()`，`themeMode` 沿用现有设置（自动/浅/深）。
2. 删除 `dynamic_color`、`material_color_utilities` 依赖与
   `state.dart` 的系统取色、`providers/state.dart` 的种子色生成。
3. `ThemeProps` 删除 `primaryColor`/`primaryColors`/`schemeVariant`/
   `pureBlack`，新增配色方案字段，旧配置字段安全忽略。
4. 主题页简化为配色方案 + 模式 + 文字大小。
5. 收敛写死彩色：延迟色、日志级别色、核心状态 pill、柱状图、
   扫码页、备份状态，统一走主题色与语义色。
