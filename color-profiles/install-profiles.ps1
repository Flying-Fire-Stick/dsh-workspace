# 安装外接显示器 (SGT0000) 的 ICC 色彩配置文件
#
# 必须以管理员身份运行一次：右键 install.cmd →「以管理员身份运行」
#
# 作用：
#   1. 把本目录下所有 .icm 安装进系统色彩目录
#   2. 把指定配置文件关联到外接显示器（当前用户范围）
#
# 用法：
#   .\install-profiles.ps1                        # 安装并关联建议的 sRGB 配置
#   .\install-profiles.ps1 -Profile xxx.icm       # 安装并关联指定配置
#   .\install-profiles.ps1 -NoAssociate           # 只安装，不改变当前关联

[CmdletBinding()]
param(
    [string]$Profile = 'SGT0000-sRGB-g2.2.icm',
    [switch]$NoAssociate
)

$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host '需要管理员权限。请右键 install.cmd →「以管理员身份运行」。' -ForegroundColor Red
    exit 1
}

$icm = @'
using System;
using System.Runtime.InteropServices;
using System.Text;

public static class Icm
{
    // pMachineName 必须是 NULL（IntPtr.Zero）；传空字符串会得到 ERROR_INVALID_PARAMETER
    [DllImport("mscms.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool InstallColorProfileW(IntPtr pMachineName, string pProfileName);

    [DllImport("mscms.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool WcsAssociateColorProfileWithDevice(int scope, string pProfileName, string pDeviceName);

    [DllImport("mscms.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool WcsGetDefaultColorProfile(int scope, string pDeviceName, uint cpt, uint cpst,
        uint profileID, uint cbSize, StringBuilder pName, out uint pcbSize);
}
'@
Add-Type -TypeDefinition $icm

$colorDir = Join-Path $env:WINDIR 'System32\spool\drivers\color'
$srcDir = $PSScriptRoot

Write-Host ''
Write-Host '=== 1) 安装配置文件到系统色彩目录 ===' -ForegroundColor Cyan
Get-ChildItem -LiteralPath $srcDir -Filter *.icm | ForEach-Object {
    $dest = Join-Path $colorDir $_.Name
    $copied = $false
    try {
        Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
        $copied = Test-Path -LiteralPath $dest
    } catch {
        Write-Host ("  复制异常 {0}: {1}" -f $_.Name, $_.Exception.Message) -ForegroundColor Red
    }

    # 再调用 ICM 接口做正式注册（失败不影响已复制到位的文件）
    $api = $false
    try { $api = [Icm]::InstallColorProfileW([IntPtr]::Zero, $dest) } catch { }
    $err = [Runtime.InteropServices.Marshal]::GetLastWin32Error()

    if ($copied) {
        Write-Host ("  OK   {0}  ({1} 字节)  注册接口={2}{3}" -f
            $_.Name, $_.Length, $api, $(if ($api) { '' } else { " (Win32 $err，已以文件方式就位)" })) -ForegroundColor Green
    } else {
        Write-Host ("  失败 {0} (Win32 {1})" -f $_.Name, $err) -ForegroundColor Red
    }
}

if ($NoAssociate) {
    Write-Host ''
    Write-Host '已按 -NoAssociate 跳过关联步骤。' -ForegroundColor Yellow
    exit 0
}

Write-Host ''
Write-Host '=== 2) 关联到外接显示器 ===' -ForegroundColor Cyan

$classGuid = '{4d36e96e-e325-11ce-bfc1-08002be10318}'
$extKey = 'HKLM:\SYSTEM\CurrentControlSet\Enum\DISPLAY\SGT0000\5&16cc1ae1&0&UID4354'
$driver = $null
if (Test-Path -LiteralPath $extKey) {
    $driver = (Get-ItemProperty -LiteralPath $extKey).Driver
}
$keyNum = if ($driver -match '\\(\d+)$') { $Matches[1] } else { '0003' }
Write-Host ("  外接屏驱动键编号: {0}" -f $keyNum)

$assocRoot = "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ICM\ProfileAssociations\Display\$classGuid\$keyNum"
if (-not (Test-Path $assocRoot)) { New-Item -Path $assocRoot -Force | Out-Null }
New-ItemProperty -Path $assocRoot -Name 'ICMProfile' -Value $Profile -PropertyType String -Force | Out-Null
New-ItemProperty -Path $assocRoot -Name 'ICMProfileSnapshot' -Value $Profile -PropertyType String -Force | Out-Null
New-ItemProperty -Path $assocRoot -Name 'UsePerUserProfiles' -Value 1 -PropertyType DWord -Force | Out-Null
Write-Host ("  已写入当前用户关联: {0}" -f $Profile) -ForegroundColor Green

# WCS 认的设备名是 MONITOR\<PnP>\<实例>，不是 \\.\DISPLAY1
$wcsDevice = 'MONITOR\SGT0000\5&16cc1ae1&0&UID4354'
$ok = $false
try { $ok = [Icm]::WcsAssociateColorProfileWithDevice(1, $Profile, $wcsDevice) } catch { }
if ($ok) { Write-Host ("  WCS 关联成功: {0}" -f $wcsDevice) -ForegroundColor Green }
else { Write-Host '  WCS 接口未生效，已由注册表关联保证（下方回读验证）' -ForegroundColor Yellow }

Write-Host ''
Write-Host '=== 3) 校验 ===' -ForegroundColor Cyan
$found = Get-ChildItem -LiteralPath $colorDir -Filter 'SGT0000-*.icm' -ErrorAction SilentlyContinue
if ($found) {
    $found | ForEach-Object { Write-Host ("  已就位: {0}  ({1} 字节)" -f $_.Name, $_.Length) }
} else {
    Write-Host '  未找到已安装的 SGT0000-*.icm' -ForegroundColor Red
}
$cur = Get-ItemProperty -Path $assocRoot
Write-Host ("  当前关联: {0}  (UsePerUserProfiles={1})" -f $cur.ICMProfile, $cur.UsePerUserProfiles)
Write-Host ''
Write-Host '提示：若应用未立刻生效，注销并重新登录一次。' -ForegroundColor Yellow
