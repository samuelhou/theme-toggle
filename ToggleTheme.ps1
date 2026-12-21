# ToggleTheme.ps1 —— 免编译版本：切换 Windows 11 深色/浅色模式
#
# 用法：
#   powershell -NoProfile -ExecutionPolicy Bypass -File ToggleTheme.ps1
#   powershell ... -File ToggleTheme.ps1 -Dark      强制深色
#   powershell ... -File ToggleTheme.ps1 -Light     强制浅色
#   powershell ... -File ToggleTheme.ps1 -AppsOnly  只切应用模式

param(
    [switch]$AppsOnly,
    [switch]$Light,
    [switch]$Dark
)

$ErrorActionPreference = 'Stop'
$keyPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'

try {
    if (-not (Test-Path $keyPath)) {
        New-Item -Path $keyPath -Force | Out-Null
    }

    $current = (Get-ItemProperty -Path $keyPath -Name AppsUseLightTheme -ErrorAction SilentlyContinue).AppsUseLightTheme
    if ($null -eq $current) { $current = 1 }

    if ($Light)      { $next = 1 }
    elseif ($Dark)   { $next = 0 }
    elseif ($current -eq 1) { $next = 0 }
    else             { $next = 1 }

    Set-ItemProperty -Path $keyPath -Name AppsUseLightTheme -Value $next -Type DWord
    if (-not $AppsOnly) {
        Set-ItemProperty -Path $keyPath -Name SystemUsesLightTheme -Value $next -Type DWord
    }
}
catch {
    exit 3
}

# 通知 explorer 等窗口"颜色主题已变"
$signature = @'
[DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint msg, UIntPtr wParam,
    string lParam, uint flags, uint timeout, out UIntPtr result);
'@
try {
    $native = Add-Type -MemberDefinition $signature -Name ThemeNative -Namespace Win32 -PassThru
    $out = [UIntPtr]::Zero
    [void]$native::SendMessageTimeout([IntPtr]0xffff, 0x001A, [UIntPtr]::Zero,
        'ImmersiveColorSet', 2, 2000, [ref]$out)
}
catch {
    # 广播失败不影响注册表已写入，下次登录也会生效
}

exit 0
