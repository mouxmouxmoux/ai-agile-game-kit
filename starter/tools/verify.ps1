<#
.SYNOPSIS
Godot 4 三段式自动体检脚本（环境预检 + 资源导入 + 全量脚本/场景加载 + 玩法节点冒烟）。
.DESCRIPTION
自动以脚本自身所在目录的上级（starter/）作为工程根目录，不依赖当前工作目录。
#>
param(
    [switch]$CheckEnvOnly,
    [string]$GodotPath = ""
)

$ErrorActionPreference = "Stop"
$ProjectDir = Split-Path -Parent $PSScriptRoot

function Find-GodotBinary {
    param([string]$ExplicitPath)
    if ($ExplicitPath -and (Test-Path $ExplicitPath)) {
        return (Resolve-Path $ExplicitPath).Path
    }
    foreach ($cmdName in @("godot", "godot4")) {
        $found = Get-Command $cmdName -ErrorAction SilentlyContinue
        if ($found) { return $found.Source }
    }
    $searchDirs = @(
        "C:\Program Files\Godot",
        "C:\Program Files (x86)\Godot",
        "$env:USERPROFILE\Desktop",
        "$env:USERPROFILE\Downloads",
        "$env:LOCALAPPDATA\Programs"
    )
    foreach ($dir in $searchDirs) {
        if (Test-Path $dir) {
            $exe = Get-ChildItem -Path $dir -Filter "Godot_v4*.exe" -Recurse -Depth 2 -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -notmatch "_console\.exe$" } |
                Select-Object -First 1
            if ($exe) { return $exe.FullName }
        }
    }
    return $null
}

$GodotBin = Find-GodotBinary -ExplicitPath $GodotPath
if (-not $GodotBin) {
    Write-Host "[ENV_MISSING] 未检测到 Godot 4 可执行文件。" -ForegroundColor Red
    Write-Host "请前往 https://godotengine.org/download/ 下载 Godot 4.3+ 标准版并解压，或通过 -GodotPath 指定路径。"
    exit 2
}

$VersionRaw = (& $GodotBin --version 2>&1 | Out-String).Trim()
Write-Host "[ENV_OK] Godot: $GodotBin (版本: $VersionRaw)" -ForegroundColor Green
Write-Host "[ENV_OK] 工程目录: $ProjectDir"

if ($CheckEnvOnly) {
    exit 0
}

# 1. 资源导入预热
Write-Host "`n[1/3] 正在导入/刷新资源缓存 (--headless --import)..."
& $GodotBin --headless --path $ProjectDir --import --quit | Out-Host
if ($LASTEXITCODE -ne 0) {
    Write-Host "[FAIL] 资源导入失败，退出码: $LASTEXITCODE" -ForegroundColor Red
    exit $LASTEXITCODE
}

# 2. 全量脚本与场景加载检查
Write-Host "`n[2/3] 正在全量检查 .gd / .tscn / .tres ..."
$CheckOut = (& $GodotBin --headless --path $ProjectDir -s "res://tools/check_all.gd" 2>&1 | Out-String)
Write-Host $CheckOut
if ($LASTEXITCODE -ne 0 -or $CheckOut -match "SCRIPT ERROR|PARSE ERROR|\[CHECK_FAIL\]") {
    Write-Host "[FAIL] 全量加载检查发现错误。" -ForegroundColor Red
    exit 1
}

# 3. 玩法启动冒烟检查（需 Godot 4.2+ 支持 --quit-after）
$SupportsQuitAfter = $false
if ($VersionRaw -match "^4\.(\d+)") {
    if ([int]$Matches[1] -ge 2) { $SupportsQuitAfter = $true }
}

if (-not $SupportsQuitAfter) {
    Write-Host "[SKIP] 当前 Godot 版本低于 4.2，不支持 --quit-after 冒烟，跳过第 3 步。" -ForegroundColor Yellow
    exit 0
}

Write-Host "`n[3/3] 正在运行 30 帧玩法冒烟检查 (--test-smoke)..."
$SmokeOut = (& $GodotBin --headless --path $ProjectDir --quit-after 30 -- --test-smoke 2>&1 | Out-String)
Write-Host $SmokeOut

if ($LASTEXITCODE -ne 0) {
    Write-Host "[FAIL] 冒烟运行异常退出，退出码: $LASTEXITCODE" -ForegroundColor Red
    exit $LASTEXITCODE
}
if ($SmokeOut -match "SCRIPT ERROR|PARSE ERROR|ERROR:") {
    Write-Host "[FAIL] 冒烟日志中检测到引擎错误。" -ForegroundColor Red
    exit 1
}
if ($SmokeOut -notmatch "\[SMOKE_OK\]") {
    Write-Host "[FAIL] 未检测到玩法场景启动标记 [SMOKE_OK]，可能停在了菜单或未进入主舞台。" -ForegroundColor Red
    exit 1
}

Write-Host "`n[ALL_PASS] 三段式自动体检全部通过！" -ForegroundColor Green
exit 0
