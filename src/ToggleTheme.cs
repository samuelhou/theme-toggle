// ToggleTheme.cs —— Windows 11 深色/浅色模式切换（无窗口、无托盘）
//
// 用法：
//   ToggleTheme.exe              在深色与浅色之间切换（应用 + 系统界面一起切）
//   ToggleTheme.exe --dark       强制切到深色
//   ToggleTheme.exe --light      强制切到浅色
//   ToggleTheme.exe --apps-only  只切"应用"模式，保留任务栏/开始菜单不动
//
// 返回值（供脚本判断，正常双击使用时可忽略）：
//   0 成功  2 主题注册表项不存在  3 写入失败
//
// 编译：
//   build.cmd
//   或 csc /target:winexe /win32icon:assets\app.ico /out:ToggleTheme.exe src\ToggleTheme.cs

using System;
using System.Reflection;
using System.Runtime.InteropServices;
using Microsoft.Win32;

[assembly: AssemblyTitle("Theme Toggle")]
[assembly: AssemblyDescription("Toggle Windows 11 dark / light mode, no UI")]
[assembly: AssemblyProduct("Theme Toggle")]
[assembly: AssemblyCopyright("")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

internal static class Program
{
    private const string PersonalizeKey =
        @"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize";

    private const int HWND_BROADCAST = 0xffff;
    private const uint WM_SETTINGCHANGE = 0x001A;
    private const uint SMTO_ABORTIFHUNG = 0x0002;

    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern IntPtr SendMessageTimeout(
        IntPtr hWnd, uint msg, UIntPtr wParam, string lParam,
        uint flags, uint timeout, out UIntPtr result);

    [STAThread]
    private static int Main(string[] args)
    {
        bool appsOnly = false;
        int? forced = null;   // 1 = 浅色, 0 = 深色, null = 取反

        foreach (string raw in args)
        {
            switch (raw.Trim().TrimStart('-', '/').ToLowerInvariant())
            {
                case "apps-only":
                case "appsonly":
                    appsOnly = true;
                    break;
                case "light":
                    forced = 1;
                    break;
                case "dark":
                    forced = 0;
                    break;
            }
        }

        try
        {
            using (RegistryKey key = Registry.CurrentUser.CreateSubKey(PersonalizeKey))
            {
                if (key == null) return 2;

                int current = ReadDword(key, "AppsUseLightTheme", 1);
                int next = forced ?? (current == 1 ? 0 : 1);

                key.SetValue("AppsUseLightTheme", next, RegistryValueKind.DWord);
                if (!appsOnly)
                {
                    key.SetValue("SystemUsesLightTheme", next, RegistryValueKind.DWord);
                }

                // 写回读一次，确认已生效
                if (ReadDword(key, "AppsUseLightTheme", next) != next) return 3;
            }
        }
        catch (Exception)
        {
            return 3;
        }

        BroadcastSettingChange();
        return 0;
    }

    private static int ReadDword(RegistryKey key, string name, int fallback)
    {
        object value = key.GetValue(name);
        return value is int ? (int)value : fallback;
    }

    // 通知 explorer.exe 等窗口"颜色主题变了"，任务栏/开始菜单/资源管理器立即换色
    private static void BroadcastSettingChange()
    {
        UIntPtr ignored;
        SendMessageTimeout(new IntPtr(HWND_BROADCAST), WM_SETTINGCHANGE,
            UIntPtr.Zero, "ImmersiveColorSet", SMTO_ABORTIFHUNG, 2000, out ignored);
    }
}
