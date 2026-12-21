# Theme Toggle

在 Windows 11 的**深色 / 浅色模式**之间一键切换的小工具：双击就换，没有窗口、没有托盘图标、没有弹窗，
不需要管理员权限，不需要装任何运行库。固定到任务栏或开始菜单后，就是一个主题开关按钮。

<img src="assets/icon-preview.png" width="96" alt="icon">

## 快速开始

1. 把整个文件夹放到一个固定位置，例如 `C:\Tools\theme-toggle\`。
   （固定到任务栏之后再挪动文件夹，任务栏图标会失效。）
2. 双击 `ToggleTheme.exe` → 深色 / 浅色互换。

如果双击没反应：

- 文件是从网页下载或解压来的，被 Windows 打了「网络来源」标记 —— 右键 `ToggleTheme.exe` → 属性 →
  底部勾选 **解除锁定** → 确定，再双击。
- 主题其实已经切了，只是你正盯着的那个应用要重开窗口才跟色 —— 先看任务栏和开始菜单变没变。

## 固定到任务栏 / 开始菜单

| 目标 | 做法 |
| --- | --- |
| 任务栏 | 右键 `ToggleTheme.exe` → **显示更多选项** → **固定到任务栏**；或直接把 exe 拖到任务栏空白处 |
| 开始菜单 | 右键 `ToggleTheme.exe` → **固定到「开始」屏幕** |
| 开始菜单里可搜索 | 运行一次 `install-shortcut.cmd`，会在 `%APPDATA%\Microsoft\Windows\Start Menu\Programs` 下建一个名为「切换深色模式」的快捷方式，之后在开始菜单搜索它、右键固定即可 |

## 命令行参数

```
ToggleTheme.exe                 深色 / 浅色互换（日常点这个）
ToggleTheme.exe --dark          强制深色
ToggleTheme.exe --light         强制浅色
ToggleTheme.exe --apps-only     只切「应用」模式，任务栏 / 开始菜单保持原样
```

退出码：`0` 成功 · `2` 主题注册表项不存在 · `3` 写入失败。

## 原理

Windows 11 的主题状态就存在当前用户注册表里：

| 注册表值 | 作用 | 取值 |
| --- | --- | --- |
| `HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\AppsUseLightTheme` | 应用模式 | 1 浅色 / 0 深色 |
| `HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\SystemUsesLightTheme` | 任务栏、开始菜单、通知中心等系统界面 | 1 浅色 / 0 深色 |

程序读 `AppsUseLightTheme` 取反后写回（默认同时写 `SystemUsesLightTheme`），再用
`SendMessageTimeout(HWND_BROADCAST, WM_SETTINGCHANGE, "ImmersiveColorSet")` 广播一次设置变更。
explorer.exe 收到后立即重绘任务栏和开始菜单，所以不需要重启资源管理器，也不需要重启机器。

核心逻辑约 70 行 C#，只依赖 `mscorlib`（.NET Framework 4.x），目标框架 4.8 —— Windows 10/11 自带。

## 目录结构

```
theme-toggle/
├── ToggleTheme.exe          预编译主程序（入库，双击即用）
├── ToggleTheme.ps1          免编译备用实现（PowerShell）
├── ToggleTheme-silent.vbs   备用启动器：优先调 exe，否则调 ps1，全程无黑框
├── install-shortcut.cmd     在开始菜单建快捷方式
├── install-shortcut.ps1     上面那个的实现
├── build.cmd                调用系统自带 csc.exe 重新构建 exe
├── src/ToggleTheme.cs       主程序源码
├── assets/app.ico           图标（9 个尺寸，16→256）
├── assets/icon-preview.png  图标预览
├── tools/make_icon.py       用 Pillow 重新生成 app.ico
├── CHANGELOG.md             版本记录
└── .github/workflows/build.yml  GitHub Actions：推送即构建并产出 exe
```

## 从源码构建

**方式一（最简单）**：Windows 上双击 `build.cmd`。它会调用系统自带的
`%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe`，把 `assets\app.ico` 嵌进 exe，产物覆盖根目录的
`ToggleTheme.exe`。若提示文件被占用，先把固定到任务栏的图标取消固定再运行。

**方式二**：任意装了 .NET SDK 的平台（Linux / macOS 也可以交叉构建）：

```bash
dotnet new console -o build-tmp --force
# 把 src/ToggleTheme.cs 加进项目，设 <OutputType>WinExe</OutputType>、
# <TargetFramework>net48</TargetFramework>、<GenerateAssemblyInfo>false</GenerateAssemblyInfo>
# 并引用 NuGet 包 Microsoft.NETFramework.ReferenceAssemblies 提供 net48 参考程序集
dotnet build -c Release
```

**换图标**：替换 `assets/app.ico`（或改 `tools/make_icon.py` 后 `python3 tools/make_icon.py`）再重新构建。

## 已知限制

- 部分应用启动时才读主题：Windows Terminal、部分 Electron / Java 应用需要重开窗口或重启才会跟色。
- 锁屏界面、UAC 提示框用的是独立设置，本工具不涉及。
- 若单位通过组策略 / Intune 强制了主题，写入会被系统改回去，属预期行为。
- 与 StartAllBack、Auto Dark Mode 等第三方主题工具可能互相覆盖，二选一。
- 只影响当前登录用户，多账户各自独立。

## 版本

见 [CHANGELOG.md](CHANGELOG.md)。当前 `v1.0.0`，仓库已打 tag。

## License

未附 License。若要开源发布，自行选择并加入 `LICENSE`（MIT 适合这类小工具）。
