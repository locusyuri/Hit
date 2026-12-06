#Requires -Version 5
<#
.SYNOPSIS
    Hit 自更新脚本（Windows）

.DESCRIPTION
    更新 hit.exe 到最新版本或指定版本。不更新 hit-shim.exe（功能固定，无需更新）。

    用法：
        # 交互式更新（推荐）
        .\update-hit.ps1

        # 静默更新到最新版
        .\update-hit.ps1 -NonInteractive

        # 使用本地编译的 exe
        .\update-hit.ps1 -FromLocal C:\Repos\Hit\target\release\hit.exe

        # 指定版本
        .\update-hit.ps1 -Version 1.2.0

        # 强制更新（即使已是最新）
        .\update-hit.ps1 -Force

.PARAMETER Mirror
    下载镜像：github（默认）/ cnb

.PARAMETER Version
    指定版本号（如 1.2.0）；默认 latest

.PARAMETER Force
    强制更新（即使已是最新版本）

.PARAMETER FromLocal
    跳过网络下载，直接使用本地预编译的 hit.exe

.PARAMETER NonInteractive
    跳过交互提示，使用参数或默认值（静默模式）

.NOTES
    与 install-hit.ps1 对称设计。仅更新 hit.exe，不更新 hit-shim.exe（功能固定）。
#>

param(
    [ValidateSet('github', 'cnb')]
    [string]$Mirror = 'github',
    [string]$Version = 'latest',
    [switch]$Force,
    [string]$FromLocal,
    [switch]$NonInteractive
)

$ErrorActionPreference = 'Stop'

# ── 辅助函数 ─────────────────────────────────────────────────────────────

function Write-Step  { param([string]$msg) Write-Host "[Hit] " -NoNewline -ForegroundColor Cyan; Write-Host $msg }
function Write-Ok    { param([string]$msg) Write-Host "[Hit] " -NoNewline -ForegroundColor Green; Write-Host $msg }
function Write-Warn  { param([string]$msg) Write-Host "[Hit] " -NoNewline -ForegroundColor Yellow; Write-Host "WARNING: $msg" }
function Write-Fail  { param([string]$msg) Write-Host "[Hit] " -NoNewline -ForegroundColor Red; Write-Host "ERROR: $msg"; exit 1 }

# ── 0. 确定安装路径 ──────────────────────────────────────────────────────

# 优先级：-Path（不支持） > $HIT_ROOT > $SCOOP > 默认 ~/.hit
if ($env:HIT_ROOT) {
    $installDir = $env:HIT_ROOT
}
elseif ($env:SCOOP) {
    $installDir = $env:SCOOP
}
else {
    $homeDir = if ($env:USERPROFILE) { $env:USERPROFILE } else { $env:HOME }
    if (-not $homeDir) {
        Write-Fail "无法确定安装目录：请设置 HIT_ROOT 或 USERPROFILE 环境变量"
    }
    $installDir = Join-Path $homeDir '.hit'
}

$hitExe = Join-Path $installDir 'hit.exe'

if (-not (Test-Path $hitExe)) {
    Write-Fail "未找到 hit.exe（$hitExe）`n    请先运行 install-hit.ps1 安装"
}

# ── 1. 获取当前版本 ──────────────────────────────────────────────────────

Write-Step "检查当前版本..."
$currentVersion = & $hitExe --version 2>&1 | Select-Object -First 1
if (-not $currentVersion) {
    Write-Fail "无法获取当前版本（hit --version 失败）"
}
Write-Host "    当前版本：$currentVersion"

# ── 2. 交互式引导 ───────────────────────────────────────────────────────

if (-not $NonInteractive -and -not $FromLocal) {
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║      Hit 更新向导                        ║" -ForegroundColor Cyan
    Write-Host "║  直接回车使用默认值                       ║" -ForegroundColor Cyan
    Write-Host "╚══════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""

    # 安装方式
    Write-Host "  更新方式：" -ForegroundColor Yellow
    Write-Host "    1) 从远程下载（默认）"
    Write-Host "    2) 使用本地编译的 exe（开发调试）"
    $modeInput = Read-Host "请选择 [1/2]（默认: 1）"
    if ($modeInput -eq '2') {
        do {
            $localInput = Read-Host "请输入 hit.exe 路径"
            if ([string]::IsNullOrWhiteSpace($localInput)) {
                Write-Host "  路径不能为空，请重新输入" -ForegroundColor Yellow
            }
            elseif (-not (Test-Path $localInput)) {
                Write-Host "  文件不存在：$localInput，请重新输入" -ForegroundColor Yellow
            }
            else { break }
        } while ($true)
        $FromLocal = $localInput
    }
    else {
        # 镜像
        Write-Host ""
        Write-Host "  下载镜像：" -ForegroundColor Yellow
        Write-Host "    1) GitHub（默认）"
        Write-Host "    2) CNB 云原生"
        $mirrorInput = Read-Host "请选择 [1/2]（默认: 1）"
        $Mirror = switch ($mirrorInput) {
            '2' { 'cnb' }
            default { 'github' }
        }

        # 版本
        Write-Host ""
        $versionInput = Read-Host "请输入版本号（直接回车 = latest）"
        if (-not [string]::IsNullOrWhiteSpace($versionInput)) {
            $Version = $versionInput
        }
    }

    Write-Host ""
}

# ── 3. 获取新版 hit.exe ─────────────────────────────────────────────────

if ($FromLocal) {
    # 本地文件模式
    if (-not (Test-Path $FromLocal)) {
        Write-Fail "本地文件不存在：$FromLocal"
    }
    $exeSource = Resolve-Path $FromLocal
    Write-Step "使用本地文件：$exeSource"
}
else {
    # 远程下载模式
    $arch = if ([Environment]::Is64BitOperatingSystem) { 'x86_64' } else { 'i686' }
    if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { $arch = 'aarch64' }

    $baseUrl = switch ($Mirror) {
        'github' { 'https://github.com/hit-buckets/hit/releases' }
        'cnb'    { 'https://cnb.cool/catmono/Hit/-/releases' }
    }

    if ($Version -eq 'latest') {
        $downloadUrl = "$baseUrl/latest/download/hit.exe"
    }
    else {
        $downloadUrl = "$baseUrl/download/v$Version/hit.exe"
    }

    $tempExe = Join-Path $env:TEMP "hit-update-$Version-$arch.exe"
    Write-Step "下载 $downloadUrl"
    try {
        Invoke-WebRequest -Uri $downloadUrl -OutFile $tempExe -UseBasicParsing
    }
    catch {
        Write-Fail "下载失败：$($_.Exception.Message)`n    请检查网络或切换镜像 (-Mirror cnb)"
    }

    $exeSource = Resolve-Path $tempExe

    # 检查新版本
    $newVersion = & $exeSource --version 2>&1 | Select-Object -First 1
    if ($newVersion) {
        Write-Host "    新版本：$newVersion"
    }
}

# ── 4. 版本比较（远程模式） ─────────────────────────────────────────────

if (-not $FromLocal -and -not $Force) {
    if ($newVersion -and $newVersion -eq $currentVersion) {
        Write-Ok "已是最新版本（$currentVersion），无需更新"
        if (Test-Path $tempExe) { Remove-Item $tempExe -Force -ErrorAction SilentlyContinue }
        exit 0
    }
}

# ── 5. 确认更新（交互模式） ─────────────────────────────────────────────

if (-not $NonInteractive) {
    $confirm = Read-Host "确认更新？[Y/n]"
    if ($confirm -in @('n', 'N', 'no', 'NO')) {
        Write-Ok "已取消更新"
        if (Test-Path $tempExe) { Remove-Item $tempExe -Force -ErrorAction SilentlyContinue }
        exit 0
    }
}

# ── 6. 替换 hit.exe ─────────────────────────────────────────────────────

Write-Step "更新 hit.exe..."

try {
    # 备份旧文件（可选，便于回滚）
    $backupExe = "$hitExe.bak"
    if (Test-Path $backupExe) {
        Remove-Item $backupExe -Force -ErrorAction SilentlyContinue
    }
    Copy-Item -Path $hitExe -Destination $backupExe -Force -ErrorAction SilentlyContinue

    # 替换（PowerShell 可覆盖运行中的 exe）
    Copy-Item -Path $exeSource -Destination $hitExe -Force

    Write-Ok "hit.exe 已更新"
}
catch {
    # 回滚
    if (Test-Path $backupExe) {
        Copy-Item -Path $backupExe -Destination $hitExe -Force -ErrorAction SilentlyContinue
        Write-Warn "更新失败，已回滚到旧版本"
    }
    Write-Fail "更新失败：$($_.Exception.Message)"
}
finally {
    # 清理临时文件
    if (-not $FromLocal -and (Test-Path $tempExe)) {
        Remove-Item $tempExe -Force -ErrorAction SilentlyContinue
    }
}

# ── 7. 验证更新 ─────────────────────────────────────────────────────────

Write-Step "验证更新..."
$verifyVersion = & $hitExe --version 2>&1 | Select-Object -First 1
if ($verifyVersion) {
    Write-Host "    当前版本：$verifyVersion"
}

# 清理备份（成功后）
if (Test-Path $backupExe) {
    Remove-Item $backupExe -Force -ErrorAction SilentlyContinue
}

# ── 8. 完成 ─────────────────────────────────────────────────────────────

Write-Host ""
Write-Ok "Hit 更新完成！"
Write-Host ""
Write-Host "    安装路径：$installDir"
Write-Host "    版本    ：$verifyVersion"
Write-Host ""
Write-Host "    注意：hit-shim.exe 未更新（功能固定，无需更新）"
Write-Host ""
