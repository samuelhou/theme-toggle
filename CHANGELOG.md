# 更新记录

## 1.0.0 — 2026-12-21

首个版本。

- 双击即在 Windows 11 深色 / 浅色模式之间切换，无窗口、无托盘、无弹窗。
- 同时切换应用模式（`AppsUseLightTheme`）与系统界面模式（`SystemUsesLightTheme`）。
- 写入后广播 `WM_SETTINGCHANGE` + `ImmersiveColorSet`，任务栏 / 开始菜单 / 资源管理器即时换色。
- 支持 `--dark` / `--light` / `--apps-only` 参数。
- 自带 9 尺寸图标（半太阳 + 弯月），可直接固定到任务栏或开始菜单。
- 免编译备用方案：`ToggleTheme.ps1` + `ToggleTheme-silent.vbs`。
- `build.cmd` 调用系统自带 `csc.exe` 重新构建，附 GitHub Actions 自动构建流程。
