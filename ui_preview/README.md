# FlClash UI 预览

仅供 UI 审批的独立 Flutter 工程。Web 只是预览载体，正式版仍面向
macOS / Android / Linux，不做 Web 版。

原 App 本身无法直接跑 Web（大量 `dart:io`、原生核心、托盘/窗口插件，
且没有 web 目录），所以预览单独成工程：布局、导航、卡片结构按原版复刻，
数据为演示数据，不连接真实核心。

## 设计变更（相对原版）

只改设计语言，不改布局。迭代记录：纯黑白版太阴间被否；三套粉彩配色
仍是 Material 3 莫奈语言被否。当前方向：

- **删除莫奈**：去掉 `dynamic_color` 壁纸/系统动态取色、种子色生成、
  `DynamicSchemeVariant` 配色风格、主题色色盘与自定义颜色。
- **拆掉 M3 粉彩语言**：无粉彩容器、无药丸导航指示器、无大圆角、
  无阴影堆叠。扁平 + 1px 发丝线边框 + 小圆角（卡片 10、按钮 8）。
- **黑白灰 + 单强调色**：背景/卡面/边框全中性灰阶；强调色只出现在
  开关、选中标记、图表线、链接。选中态靠加粗 + 强调色小标记，
  分组标签选中为黑底白字，启动按钮黑白反色。
- 强调色三选一：电光蓝 / 国际橙 / 青柠（浅/深各一档保证对比度）。
- 延迟/状态用小面积柔和语义色（绿/琥珀/红）。
- **主题设置只剩**：强调色 + 自动（跟随系统）/浅色/深色 + 文字大小。
  原「纯黑模式」开关取消。

主题定义在 `lib/app_theme.dart`，不依赖预览工程代码，
定稿后直接移入主工程 `lib/common/` 使用。

## 运行预览

```bash
cd ui_preview
flutter run -d chrome
```

URL 参数：`?theme=light|dark`、`?accent=blue|orange|lime`、
`?page=dashboard|proxies|profiles|requests|connections|tools|theme`、
`?frame=mobile|desktop`。顶部控制条是预览专用，不属于 App 设计。

## 截图

`flutter test --update-goldens test/screenshot_test.dart` 生成
`test/goldens/` 下审批图，同时是视觉回归基线。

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
   `pureBlack`，新增强调色字段，旧配置字段安全忽略。
4. 主题页简化为强调色 + 模式 + 文字大小；导航/卡片/标签按新语言收敛
   （去药丸指示器、圆角与边框统一）。
5. 收敛写死彩色：延迟色、日志级别色、核心状态 pill、柱状图、
   扫码页、备份状态，统一走主题色与语义色。
