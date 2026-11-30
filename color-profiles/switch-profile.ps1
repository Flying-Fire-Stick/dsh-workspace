# 切换外接显示器 (SGT0000) 当前使用的 ICC 配置
#
# 不需要管理员权限（只改当前用户的关联）。
#
# 用法：
#   .\switch-profile.ps1                           # 列出可选配置和当前关联（含回读校验）
#   .\switch-profile.ps1 -Profile SGT0000-EDID-Native-g2.2.icm
#   .\switch-profile.ps1 -Revert                    # 撤销关联，恢复系统默认(sRGB 假设)
#
# 注意：配置文件必须先由 install-profiles.ps1 以管理员身份安装过一次。

[CmdletBinding(DefaultParameterSetName = 'List')]
param(
    [Parameter(ParameterSetName = 'List')][switch]$List,
    [Parameter(ParameterSetName = 'Set')][string]$Profile,
    [Parameter(ParameterSetName = 'Revert')][switch]$Revert
)

$ErrorActionPreference = 'Stop'

$classGuid = '{4d36e96e-e325-11ce-bfc1-08002be10318}'
$colorDir = Join-Path $env:WINDIR 'System32\spool\drivers\color'

# 定位外接屏：类驱动键编号 + WCS 设备名（WCS 认的是 MONITOR\<PnP>\<实例>，不是 \\.\DISPLAY1）
$pnpId = 'SGT0000'
$extInstance = '5&16cc1ae1&0&UID4354'
$keyNum = '0003'
$instRoot = "HKLM:\SYSTEM\CurrentControlSet\Enum\DISPLAY\$pnpId"
if (Test-Path -LiteralPath $instRoot) {
    $firstInstance = Get-ChildItem -LiteralPath $instRoot | Select-Object -First 1
    if (-not (Test-Path -LiteralPath "$instRoot\$extInstance")) { $extInstance = $firstInstance.PSChildName }
    $driver = (Get-ItemProperty -LiteralPath "$instRoot\$extInstance").Driver
    if ($driver -match '\\(\d+)$') { $keyNum = $Matches[1] }
} else {
    throw "找不到外接屏 $pnpId 的枚举键，显示器可能未连接。"
}
$wcsDevice = "MONITOR\$pnpId\$extInstance"
$assocRoot = "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ICM\ProfileAssociations\Display\$classGuid\$keyNum"

# WCS 回读，确认 Windows 色彩管理真正认这个关联
$wcs = @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class WcsProbe {
  [DllImport("mscms.dll", CharSet=CharSet.Unicode, SetLastError=true)]
  public static extern bool WcsGetDefaultColorProfile(int scope, string dev, uint cpt, uint cpst,
      uint pid, uint cbSize, StringBuilder name, out uint needed);
  public static string Read(string dev) {
    var sb = new StringBuilder(1024);
    uint need = 0;
    bool ok = WcsGetDefaultColorProfile(1, dev, 0, 0, 0, 1024, sb, out need);
    return ok ? sb.ToString() : "(WCS 未返回关联)";
  }
}
'@
Add-Type -TypeDefinition $wcs

function Show-State {
    Write-Host ''
    Write-Host '系统色彩目录中的本套配置:' -ForegroundColor Cyan
    $found = Get-ChildItem -LiteralPath $colorDir -Filter 'SGT0000-*.icm' -ErrorAction SilentlyContinue
    if ($found) {
        $found | ForEach-Object { Write-Host ('  {0,-32} {1,5} 字节  {2:yyyy-MM-dd HH:mm}' -f $_.Name, $_.Length, $_.LastWriteTime) }
    } else {
        Write-Host '  (未安装，请先以管理员身份运行 install.cmd)' -ForegroundColor Yellow
    }
    Write-Host ''
    Write-Host ("当前关联 ({0}):" -f $wcsDevice) -ForegroundColor Cyan
    $regName = '(无)'
    if (Test-Path $assocRoot) {
        $cur = Get-ItemProperty -Path $assocRoot
        if ($cur.ICMProfile) { $regName = $cur.ICMProfile }
    }
    Write-Host ("  注册表记录 : {0}" -f $regName)
    Write-Host ("  WCS 实际生效: {0}" -f [WcsProbe]::Read($wcsDevice))
    Write-Host ''
    Write-Host '可选值:'
    Write-Host '  SGT0000-sRGB-g2.2.icm         标准 sRGB，γ2.2 —— 安全默认，适合网页/办公'
    Write-Host '  SGT0000-EDID-Native-g2.2.icm  EDID 原生色域(≈116% sRGB)，γ2.2 —— 适合广色域内容'
    Write-Host '  SGT0000-EDID-Native-g2.4.icm  EDID 原生色域，γ2.4 —— 适合暗室看视频'
}

if ($List) { Show-State; return }

if ($Revert) {
    if (Test-Path $assocRoot) {
        Remove-Item -Path $assocRoot -Recurse -Force
        Write-Host '已撤销关联，Windows 将按 sRGB 处理该显示器。' -ForegroundColor Green
    } else {
        Write-Host '本来就没有关联。'
    }
    Show-State
    return
}

$target = Join-Path $colorDir $Profile
if (-not (Test-Path -LiteralPath $target)) {
    Write-Host ("找不到 {0}。请先以管理员身份运行 install.cmd。" -f $Profile) -ForegroundColor Red
    exit 1
}

try {
    if (-not (Test-Path $assocRoot)) { New-Item -Path $assocRoot -Force -ErrorAction Stop | Out-Null }
    New-ItemProperty -Path $assocRoot -Name 'ICMProfile' -Value $Profile -PropertyType String -Force -ErrorAction Stop | Out-Null
    New-ItemProperty -Path $assocRoot -Name 'ICMProfileSnapshot' -Value $Profile -PropertyType String -Force -ErrorAction Stop | Out-Null
    New-ItemProperty -Path $assocRoot -Name 'UsePerUserProfiles' -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null
} catch {
    Write-Host ("写入注册表失败: {0}" -f $_.Exception.Message) -ForegroundColor Red
    Write-Host '请在普通桌面会话（双击 switch.cmd）中运行；受限/沙箱会话会阻止注册表写入。' -ForegroundColor Yellow
    exit 1
}
Write-Host ("已切换外接屏关联为: {0}" -f $Profile) -ForegroundColor Green

$effective = [WcsProbe]::Read($wcsDevice)
if ($effective -eq $Profile) {
    Write-Host 'WCS 回读一致，配置已生效。' -ForegroundColor Green
} else {
    Write-Host ("WCS 回读为: {0}（可能需要重启应用或注销后重新登录）" -f $effective) -ForegroundColor Yellow
}
Write-Host '已打开的应用程序需重启才能读取新配置。' -ForegroundColor Yellow
