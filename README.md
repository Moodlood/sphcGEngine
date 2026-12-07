# sphcGEngine — SantientPHP 2D Game Engine & Studio (`v1.0.0`)

A standalone, modular 2D game engine, framework, and visual Studio editor built in **SantientPHP (`.sph` / `sphc`)** with zero third-party runtime dependencies.

This repository contains **only the engine, Studio, documentation, and engine tests**. Game projects live in a separate repository (e.g. sibling `../game/`) and import `sphcGEngine/framework/framework.sph`.

---

## Repository Structure

```text
sphcGEngine/
├── framework/                 # Reusable, game-agnostic 2D Game Framework (v1.0.0)
│   ├── framework.sph          # Public umbrella import
│   ├── core/                  # error, fmt (SpFmtBuf), log, config, engine, mem, jobs, profiler, crash
│   ├── math/                  # scalar, vec, geom, transform, color, easing, simd
│   ├── platform/              # win32_ffi, time, window, input_raw
│   ├── gfx/                   # backend, renderer, canvas_backend, gl_backend, sprite_batch, camera, lighting, post_fx
│   ├── physics/               # aabb, shapes, spatial_hash, narrowphase, world, joints, queries
│   ├── fx/                    # particle
│   ├── world/                 # tile_grid
│   ├── anim/                  # sprite_anim, anim_state_machine, skeleton2d
│   ├── audio/                 # audio_legacy, mixer
│   ├── input/                 # gamepad, input_system
│   ├── scene/                 # object, ecs, transform_system, events, scene_manager, scene_io
│   ├── assets/                # binary, image_decoders, audio_decoder, font_asset, data_assets, asset_manager
│   ├── gameplay/              # particles, tilemap, prefab, ai, nav, save
│   └── ui/                    # ui_theme, ui_tree, ui_input, ui_render
├── studio/                    # SantientPHP Game Studio (standalone editor executable)
├── docs/                      # Architecture manuals, API freeze, tutorials, and generated API docs
├── tests/framework/           # 15 automated engine & studio validation suites
├── scripts/
│   ├── run_tests.ps1          # Runs all 15 framework & studio tests at -O2
│   └── package.ps1            # Packages studio.exe into dist/studio/
├── build.ps1                  # Check, test, build, and run Studio
└── sph.toml                   # Engine manifest
```

---

## Prerequisites

- **SantientPHP Compiler (`sphc`)** with `SPH_HOME` configured (or installed at `C:\Program Files\SantientPHP` / `C:\Users\waula\OneDrive\Desktop\santientphp`).
- **MinGW-w64 GCC** toolchain on `PATH`.

---

## Build, Test & Run (Standalone Engine)

```powershell
# 1. Semantic check of framework umbrella and Studio:
.\build.ps1 -CheckOnly

# 2. Run all 15 framework & studio tests:
.\build.ps1 -Test

# 3. Build SantientPHP Game Studio (bin/studio.exe):
.\build.ps1 -Release

# 4. Build and launch Studio:
.\build.ps1 -Run

# 5. Package Studio into dist/studio/:
.\scripts\package.ps1 -PackageAll -OptLevel -O2 -SmokeTest
```

---

## Using `sphcGEngine` from an External Games Repository

Place `sphcGEngine` alongside your games repository:

```text
workspace/
├── sphcGEngine/
└── game/
    └── games/
        └── my_game/
            └── main.sph
```

In `games/my_game/main.sph`, import the framework umbrella:

```php
<?php
import "../../../sphcGEngine/framework/framework.sph";
```

Or import individual subsystems (e.g. `../../../sphcGEngine/framework/math/vec.sph`).

