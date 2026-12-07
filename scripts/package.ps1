# sphcGEngine - Studio Packaging & Distribution Script (v2.0.0)
[CmdletBinding()]
param (
    [string]$Target = "studio/main.sph",
    [string]$Name = "studio",
    [string]$OptLevel = "-O2",
    [switch]$Release,
    [switch]$DebugSymbols,
    [switch]$PackageAll,
    [switch]$SmokeTest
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
    Write-Host "[ERROR] sphc not found." -ForegroundColor Red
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

$engineRoot = Split-Path -Parent $PSScriptRoot
Push-Location $engineRoot
try {
    function Build-Package {
        param([string]$Entry, [string]$PkgName, [string]$Opt, [bool]$WithDebug, [bool]$DoSmoke)

        if (-not (Test-Path $Entry)) {
            Write-Host "[ERROR] Entry not found: $Entry" -ForegroundColor Red
            exit 1
        }

        Write-Host "[PKG] Checking $Entry ..." -ForegroundColor Cyan
        & $sphcPath check $Entry
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

        $distDir = Join-Path $engineRoot "dist\$PkgName"
        if (-not (Test-Path $distDir)) {
            New-Item -ItemType Directory -Path $distDir -Force | Out-Null
        }

        $exeOut = Join-Path $distDir "$PkgName.exe"
        $args = @("build", $Entry, "--gui", $Opt, "-o", $exeOut)
        if ($WithDebug) { $args += @("-g", "--check-bounds") }

        Write-Host "[PKG] Building $exeOut ($Opt, debug=$WithDebug) ..." -ForegroundColor Cyan
        & $sphcPath @args
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

        $exeInfo = Get-Item $exeOut
        $manifest = @"
package=$PkgName
version=2.0.0
entry=$Entry
opt=$Opt
debug_symbols=$WithDebug
exe_bytes=$($exeInfo.Length)
"@
        Set-Content -Path (Join-Path $distDir "package_manifest.txt") -Value $manifest

        if ($DoSmoke) {
            Write-Host "[SMOKE] Verifying launchable PE header for $exeOut ..." -ForegroundColor Yellow
            $bytes = [System.IO.File]::ReadAllBytes($exeOut)
            if ($bytes.Length -lt 1024 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
                Write-Host "[FAIL] Invalid PE executable: $exeOut" -ForegroundColor Red
                exit 1
            }
            Write-Host "[SMOKE] OK ($($bytes.Length) bytes, valid MZ/PE)." -ForegroundColor Green
        }

        Write-Host "[OK] Packaged $PkgName -> $distDir" -ForegroundColor Green
    }

    $chosenOpt = if ($PSBoundParameters.ContainsKey("OptLevel")) { $OptLevel } elseif ($DebugSymbols) { "-O0" } elseif ($Release) { "-O2" } else { "-O2" }

    if ($PackageAll) {
        Build-Package -Entry "studio/main.sph" -PkgName "studio" -Opt $chosenOpt -WithDebug:$DebugSymbols -DoSmoke:$SmokeTest
    } else {
        Build-Package -Entry $Target -PkgName $Name -Opt $chosenOpt -WithDebug:$DebugSymbols -DoSmoke:$SmokeTest
    }
} finally {
    Pop-Location
}

