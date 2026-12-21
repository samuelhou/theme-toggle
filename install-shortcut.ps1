# 在当前用户的"开始菜单 → 程序"里放一个快捷方式，方便搜索和固定
$ErrorActionPreference = 'Stop'
$base = Split-Path -Parent $MyInvocation.MyCommand.Path
$target = Join-Path $base 'ToggleTheme.exe'
if (-not (Test-Path $target)) { $target = Join-Path $base 'ToggleTheme-silent.vbs' }

$startMenu = [Environment]::GetFolderPath('Programs')
$linkPath = Join-Path $startMenu '切换深色模式.lnk'

$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut($linkPath)
$sc.TargetPath = $target
$sc.WorkingDirectory = $base
$sc.IconLocation = "$base\ToggleTheme.exe,0"
$sc.Description = '在 Windows 深色 / 浅色模式之间切换'
$sc.WindowStyle = 7
$sc.Save()

Write-Host "[OK] 快捷方式已创建：$linkPath"
Write-Host "     现在可以在开始菜单搜索“切换深色模式”，右键选择固定到任务栏 / 固定到开始屏幕。"
