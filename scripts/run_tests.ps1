param (
    [string]$SphcPath = ""
)

$ErrorActionPreference = "Stop"

if (-not $SphcPath) {
    $candidates = @(
        "C:\Users\waula\OneDrive\Desktop\santientphp\build\bin\sphc.exe",
        "C:\Program Files\SantientPHP\bin\sphc.exe",
        (Get-Command sphc -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue)
    )
    foreach ($c in $candidates) {
        if ($c -and (Test-Path $c)) {
            $SphcPath = $c
            break
        }
    }
}

if (-not $SphcPath -or -not (Test-Path $SphcPath)) {
    Write-Host "[ERROR] sphc not found." -ForegroundColor Red
    exit 1
}

if (-not $env:SPH_HOME) {
    $resolvedDir = Split-Path -Parent $SphcPath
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
    $binDir = Join-Path $engineRoot "bin\tests"
    if (-not (Test-Path $binDir)) {
        New-Item -ItemType Directory -Path $binDir -Force | Out-Null
    }

    # All 23 framework, compatibility, and studio validation suites compile and validate at -O2.
    $tests = @(
        @{ Path = "tests/framework/test_hal.sph";              Opt = "-O2" },
        @{ Path = "tests/framework/test_math.sph";             Opt = "-O2" },
        @{ Path = "tests/framework/test_core.sph";             Opt = "-O2" },
        @{ Path = "tests/framework/test_jobs_mt.sph";          Opt = "-O2" },
        @{ Path = "tests/framework/test_engine_lifecycle.sph"; Opt = "-O2" },
        @{ Path = "tests/framework/test_scene_ecs.sph";        Opt = "-O2" },
        @{ Path = "tests/framework/test_ecs_systems.sph";      Opt = "-O2" },
        @{ Path = "tests/framework/test_scene_mgr_events.sph"; Opt = "-O2" },
        @{ Path = "tests/framework/test_gfx.sph";              Opt = "-O2" },
        @{ Path = "tests/framework/test_gl_pipeline.sph";      Opt = "-O2" },
        @{ Path = "tests/framework/test_gfx_bench.sph";        Opt = "-O2" },
        @{ Path = "tests/framework/test_physics.sph";          Opt = "-O2" },
        @{ Path = "tests/framework/test_assets.sph";           Opt = "-O2" },
        @{ Path = "tests/framework/test_pak_atlas.sph";        Opt = "-O2" },
        @{ Path = "tests/framework/test_anim_audio_input.sph"; Opt = "-O2" },
        @{ Path = "tests/framework/test_audio_stream_dsp.sph"; Opt = "-O2" },
        @{ Path = "tests/framework/test_gameplay.sph";         Opt = "-O2" },
        @{ Path = "tests/framework/test_ui.sph";               Opt = "-O2" },
        @{ Path = "tests/framework/test_tile_grid.sph";        Opt = "-O2" },
        @{ Path = "tests/framework/test_compat_v1.sph";        Opt = "-O2" },
        @{ Path = "tests/framework/test_studio.sph";           Opt = "-O2" },
        @{ Path = "tests/framework/test_studio_v2.sph";        Opt = "-O2" },
        @{ Path = "tests/framework/test_perf_soak.sph";        Opt = "-O2" }
    )

    $passed = 0
    $failed = 0

    foreach ($t in $tests) {
        $testSrc = $t.Path
        $opt = $t.Opt
        $name = [System.IO.Path]::GetFileNameWithoutExtension($testSrc)
        $exePath = Join-Path $binDir "$name.exe"

        Write-Host "[CHECK] $testSrc" -ForegroundColor Cyan
        & $SphcPath check $testSrc
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[FAIL] Semantic check failed: $testSrc" -ForegroundColor Red
            $failed++
            continue
        }

        Write-Host "[BUILD] $testSrc ($opt) -> $exePath" -ForegroundColor Cyan
        & $SphcPath build $testSrc $opt --subsystem=console -o $exePath
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[FAIL] Build failed: $testSrc" -ForegroundColor Red
            $failed++
            continue
        }

        Write-Host "[RUN]   $exePath" -ForegroundColor Yellow
        $proc = Start-Process -FilePath $exePath -Wait -PassThru -NoNewWindow
        if ($proc.ExitCode -ne 0) {
            Write-Host "[FAIL] Runtime assertions failed: $name (exit $($proc.ExitCode))" -ForegroundColor Red
            $failed++
        } else {
            $passed++
        }
    }

    Write-Host ""
    Write-Host "========================================" -ForegroundColor DarkGray
    Write-Host "sphcGEngine Test Summary: $passed passed, $failed failed" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Red" })
    Write-Host "========================================" -ForegroundColor DarkGray

    if ($failed -gt 0) { exit 1 }
    exit 0
} finally {
    Pop-Location
}

