<#
.SYNOPSIS
Godot 4 三段式自动体检脚本（环境预检 + 资源导入 + 全量脚本/场景加载 + 玩法节点冒烟）。
.DESCRIPTION
自动以脚本自身所在目录的上级（starter/）作为工程根目录，不依赖当前工作目录。
#>
param(
    [switch]$CheckEnvOnly,
    [string]$GodotPath
)

$ErrorActionPreference = "Stop"
$ProjectDir = Split-Path -Parent $PSScriptRoot
$EngineErrorPattern = "SCRIPT ERROR|PARSE ERROR|ERROR:"

function Find-GodotBinary {
    foreach ($cmdName in @("godot", "godot4")) {
        $found = Get-Command $cmdName -CommandType Application -ErrorAction SilentlyContinue |
            Select-Object -First 1
        if ($found) { return $found.Source }
    }

    $searchDirs = @("C:\Program Files\Godot", "C:\Program Files (x86)\Godot")
    if ($env:LOCALAPPDATA) {
        $searchDirs += Join-Path $env:LOCALAPPDATA "Programs\Godot"
    }
    foreach ($dir in $searchDirs) {
        if (Test-Path -LiteralPath $dir -PathType Container) {
            $exe = Get-ChildItem -LiteralPath $dir -Filter "*.exe" -File |
                Where-Object { $_.Name -match '^(Godot_v4.*|godot4?)(_console)?\.exe$' } |
                Sort-Object @{ Expression = { $_.Name -notlike "*_console.exe" } }, Name |
                Select-Object -First 1
            if ($exe) { return $exe.FullName }
        }
    }
}

function Invoke-Godot {
    param([string[]]$GodotArgs)

    # Windows PowerShell 5.1 把重定向后的原生命令 stderr 包装成错误记录。
    # 在函数作用域内收集这些日志，然后统一检查退出码和引擎报错。
    $ErrorActionPreference = "Continue"
    $PSNativeCommandUseErrorActionPreference = $false
    $global:LASTEXITCODE = $null
    $output = & $GodotBin @GodotArgs 2>&1 | ForEach-Object { $_.ToString() } | Out-String
    return @{ Output = $output.Trim(); ExitCode = $global:LASTEXITCODE }
}

if ($PSBoundParameters.ContainsKey("GodotPath")) {
    if ([string]::IsNullOrWhiteSpace($GodotPath) -or
        -not (Test-Path -LiteralPath $GodotPath -PathType Leaf)) {
        Write-Host "[ENV_INVALID] -GodotPath 指定的文件不存在：$GodotPath" -ForegroundColor Red
        exit 2
    }
    $GodotBin = (Resolve-Path -LiteralPath $GodotPath).ProviderPath
} else {
    $GodotBin = Find-GodotBinary
}

if (-not $GodotBin) {
    Write-Host "[ENV_MISSING] 未检测到 Godot 4 可执行文件。" -ForegroundColor Red
    Write-Host "请前往 https://godotengine.org/download/ 下载 Godot 4.3+ 标准版并解压，或通过 -GodotPath 指定路径。"
    exit 2
}

$Version = Invoke-Godot -GodotArgs @("--version")
if ($Version.ExitCode -ne 0 -or
    $Version.Output -cnotmatch '\A4\.(?<minor>[0-9]{1,9})(?:\.[0-9]+)?(?:\.(?:stable|dev[0-9]*|alpha[0-9]*|beta[0-9]*|rc[0-9]*)(?:\.[A-Za-z0-9_-]+)*)?\z') {
    Write-Host "[ENV_INVALID] 无法从 Godot --version 确认 Godot 4。退出码：$($Version.ExitCode)" -ForegroundColor Red
    Write-Host $Version.Output
    exit 2
}
$MinorVersion = [int]$Matches["minor"]

Write-Host "[ENV_OK] Godot: $GodotBin (版本: $($Version.Output))" -ForegroundColor Green
Write-Host "[ENV_OK] 工程目录: $ProjectDir"
if ($CheckEnvOnly) {
    exit 0
}
if ($MinorVersion -lt 3) {
    Write-Host "[FAIL] 本模板需要 Godot 4.3+（对齐 project.godot 与单线程 Web 导出要求）。请升级后重新运行完整体检。" -ForegroundColor Red
    exit 2
}

# 1. 资源导入预热
Write-Host "[1/3] 正在导入/刷新资源缓存 (--headless --import --quit)..."
$Import = Invoke-Godot -GodotArgs @("--headless", "--path", $ProjectDir, "--import", "--quit")
Write-Host $Import.Output
if ($Import.ExitCode -ne 0 -or $Import.Output -cmatch $EngineErrorPattern) {
    Write-Host "[FAIL] 资源导入发现错误。退出码：$($Import.ExitCode)" -ForegroundColor Red
    exit 1
}

# 2. 全量脚本与场景加载检查
Write-Host "[2/3] 正在全量检查 .gd / .tscn / .tres ..."
$Check = Invoke-Godot -GodotArgs @("--headless", "--path", $ProjectDir, "-s", "res://tools/check_all.gd", "--", "--test-smoke")
Write-Host $Check.Output
if ($Check.ExitCode -ne 0 -or $Check.Output -cmatch "$EngineErrorPattern|\[CHECK_FAIL\]") {
    Write-Host "[FAIL] 全量加载检查发现错误。退出码：$($Check.ExitCode)" -ForegroundColor Red
    exit 1
}

# 3. 玩法启动冒烟检查（Godot 4.3+ 支持 --quit-after 与单线程 Web 导出）
Write-Host "[3/3] 正在运行 30 帧玩法冒烟检查 (--test-smoke)..."
$Smoke = Invoke-Godot -GodotArgs @("--headless", "--path", $ProjectDir, "--quit-after", "30", "--", "--test-smoke")
Write-Host $Smoke.Output
if ($Smoke.ExitCode -ne 0 -or $Smoke.Output -cmatch $EngineErrorPattern) {
    Write-Host "[FAIL] 冒烟运行发现错误。退出码：$($Smoke.ExitCode)" -ForegroundColor Red
    exit 1
}
if ($Smoke.Output -cnotmatch '(?m)^\[SMOKE_OK\](?! main_menu ready\b)') {
    Write-Host "[FAIL] 未检测到玩法场景启动标记 [SMOKE_OK]。" -ForegroundColor Red
    exit 1
}

Write-Host "[ALL_PASS] 三段式自动体检全部通过！" -ForegroundColor Green
exit 0
