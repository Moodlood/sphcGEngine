# sphcGEngine - SantientPHP 2D Game Engine & Studio Build Script
[CmdletBinding()]
param (
    [switch]$Run,
    [switch]$CheckOnly,
    [switch]$Clean,
    [switch]$Release,
    [switch]$DebugMode,
    [switch]$Test,
    [string]$Target = "studio/main.sph",
    [string]$OptLevel = "-O2"
)

$ErrorActionPreference = "Stop"

$sphcCandidates = @(
    "C:\Users\waula\OneDrive\Desktop\santientphp\build\bin\sphc.exe",
    "C:\Program Files\SantientPHP\bin\sphc.exe",
    (Get-Command sphc -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue)
)

$sphcPath = $null
foreach ($cand in $sphcCandidates) {
    if ($cand -and (Test-Path $cand)) {
        $sphcPath = $cand
        break
    }
}

if (-not $sphcPath) {
    Write-Host "[ERROR] SantientPHP compiler 'sphc' not found." -ForegroundColor Red
    exit 1
}

if (-not $env:SPH_HOME) {
    $resolvedDir = Split-Path -Parent $sphcPath
    $parentDir = Split-Path -Parent $resolvedDir
    if ((Split-Path -Leaf $parentDir) -eq "build") {
        $env:SPH_HOME = Split-Path -Parent $parentDir
    } else {
        $env:SPH_HOME = $parentDir
    }
}

$sphcVersionLine = (& $sphcPath --version 2>&1 | Select-Object -First 1)
if ($sphcVersionLine) {
    Write-Host "[INFO] Using $sphcVersionLine" -ForegroundColor DarkCyan
}

if ($Clean) {
    Write-Host "[CLEAN] Purging engine build artifacts..." -ForegroundColor Yellow
    Remove-Item (Join-Path $PSScriptRoot "bin\studio.exe") -Force -ErrorAction SilentlyContinue
    Remove-Item (Join-Path $PSScriptRoot "bin\tests\*") -Force -ErrorAction SilentlyContinue
    Remove-Item (Join-Path $PSScriptRoot "*.s"), (Join-Path $PSScriptRoot "*.exe"), (Join-Path $PSScriptRoot "*.o"), (Join-Path $PSScriptRoot "*.res") -Force -ErrorAction SilentlyContinue
    Write-Host "[OK] Clean complete." -ForegroundColor Green
    if (-not $Run -and -not $CheckOnly -and -not $Test) { exit 0 }
}

if ($Test) {
    Write-Host "[TEST] Running sphcGEngine framework & studio test suite..." -ForegroundColor Cyan
    & "$PSScriptRoot\scripts\run_tests.ps1" -SphcPath $sphcPath
    exit $LASTEXITCODE
}

Push-Location $PSScriptRoot
try {
    Write-Host "[1/3] Checking framework umbrella (framework/framework.sph)..." -ForegroundColor Cyan
    & $sphcPath check "framework/framework.sph"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Framework semantic check failed." -ForegroundColor Red
        exit $LASTEXITCODE
    }

    Write-Host "[2/3] Checking target ($Target)..." -ForegroundColor Cyan
    & $sphcPath check $Target
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Target semantic check failed." -ForegroundColor Red
        exit $LASTEXITCODE
    }
    Write-Host "[OK] Semantic validation passed." -ForegroundColor Green

    if ($CheckOnly) { exit 0 }

    if (-not (Test-Path "bin")) {
        New-Item -ItemType Directory -Path "bin" | Out-Null
    }

    $opt = if ($DebugMode) { "-O0" } elseif ($PSBoundParameters.ContainsKey("OptLevel")) { $OptLevel } else { "-O2" }
    $buildArgs = @("build", $Target, "--gui", $opt, "-o", "bin/studio.exe")
    if ($DebugMode) {
        $buildArgs += @("-g", "--check-bounds")
    }
    Write-Host "[3/3] Compiling Studio binary ($Target, $opt --gui, debug=$DebugMode)..." -ForegroundColor Cyan

    & $sphcPath @buildArgs
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Build failed." -ForegroundColor Red
        exit $LASTEXITCODE
    }

    Write-Host "[OK] Build succeeded: bin/studio.exe" -ForegroundColor Green

    if ($Run) {
        Write-Host "`nLaunching SantientPHP Game Studio..." -ForegroundColor Magenta
        Start-Process -FilePath "bin/studio.exe"
    }
} finally {
    Pop-Location
}

