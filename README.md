# sphcGEngine — SantientPHP 2D Game Engine & Studio (`v2.0.0`)

A standalone, modular 2D game engine, framework, and visual Studio editor built in **SantientPHP (`.sph` / `sphc`)** with zero external third-party runtime DLL dependencies.

This repository contains **only the engine, Studio, documentation, and engine tests**. Game projects live in a separate repository (e.g. sibling `../game/`) and import `sphcGEngine/framework/framework.sph`.

---

## Highlights in `v2.0.0`

- **Cross-Platform HAL (`framework/platform/`)**: Isolates Win32 / WGL / WinMM / kernel32 / user32 calls behind `sp_hal_*` (`hal.sph`, `hal_win32.sph`, `hal_posix_stub.sph`), with live resize detection, mouse wheel & ASCII character queue input, OS threads, mutexes, condvars, atomics, clipboard, and atomic file replacement.
- **Core Runtime & OS Thread Pool (`framework/core/`)**: Type-safe `SpErrCode` and `SpRendererMode` enums, multi-threaded worker pool (`sp_jobs_create_pool`, `sp_jobs_submit`, `sp_jobs_parallel_for`), frame arenas, block pools, profiler, crash handler, and unified `SpEngineContext` / `SpGameApp::on_render(ctx, alpha)` loop.
- **Programmable OpenGL & Software Canvas (`framework/gfx/`)**: VBO/EBO/8-sampler GLSL batching with automatic GL 1.1 fallback, offscreen `SpRenderTarget` FBO / DIB surfaces, nested scissor clipping, `SpPostFxConfig`, and printable ASCII (`32..126`) `5x9` mixed-case built-in fonts (`font_builtin.sph`).
- **Dynamic Generic ECS 2.0 & Scene Pipeline (`framework/scene/`)**: Auto-growing `SpObjectTable` and sparse ECS stores, generic `sp_ecs_add<T>` / `sp_ecs_get<T>`, exclusion masks in queries, transform interpolation, `SpWorldRuntime` fixed/update/render systems pipeline, `SpEventBus`, `SpSceneManager`, and atomic/in-memory `.spscene` v2 serialization.
- **Audio 2.0 (`framework/audio/`, `framework/assets/audio_decoder.sph`)**: Dedicated HAL audio mixer thread with mutex-guarded ring buffer, per-bus Biquad LPF/HPF + soft-knee limiter (`dsp.sph`), IMA-ADPCM WAV + `SPAC` decoding, chunked `SpAudioStream` playback, and procedural synth `SpVoiceHandle`s.
- **Assets 2.0 (`framework/assets/`)**: `SPAK` v2 archive builder/reader with CRC32 & RLE compression (`pak_archive.sph`), runtime `SpTextureAtlas` packing (`atlas.sph`), and async worker-pool image/asset decoding.
- **Physics 2.0 (`framework/physics/`)**: Rigid-body sleeping, one-way platforms, prismatic motor joints, `sp_phys_shape_cast` sweep queries, and greedy 2D tilemap collider merging (`tilemap_collider.sph`).
- **UI 2.0 & Game Studio (`framework/ui/`, `studio/`)**: Dynamic UI node growth, recursive scissor clipping, keyboard text editing & HAL clipboard copy/paste, extended widgets (`SplitPane`, `TabBar`, `TreeView`, `NumericField`, `MenuBar`, `ColorSwatch`, `Modal`), and **SantientPHP Game Studio v2.0.0** featuring hierarchy parenting, viewport picking/pan/zoom/gizmo, tile/animation tooling, Play/Stop snapshot restoration (`F5`), and `-O2` + `SPAK` project export.
- **Opt-In v1.0.0 Compatibility (`framework/compat_v1.sph`)**: Preserves Phase 1 legacy helpers and `SpGameAppV1Adapter` (`sp_engine_run_v1`) separately from the clean v2 framework umbrella.

---

## Repository Structure

```text
sphcGEngine/
├── framework/                 # Reusable, game-agnostic 2D Game Framework (v2.0.0)
│   ├── framework.sph          # Public v2.0.0 umbrella import
│   ├── compat_v1.sph          # Opt-in v1.0.0 backward-compatibility bridge
│   ├── platform/              # HAL boundary (hal, hal_types, hal_win32, hal_posix_stub, win32_ffi, time, window, input_raw)
│   ├── core/                  # config, crash, engine, error, fmt, jobs, log, mem, profiler, runtime_ffi
│   ├── math/                  # color, easing, geom, math, scalar, simd, transform, vec
│   ├── gfx/                   # backend, camera, canvas, canvas_backend, font_builtin, gl_backend, gl_context, lighting, post_fx, render_target, renderer, shader, sprite_batch, texture, texture_manager
│   ├── physics/               # aabb, joints, narrowphase, queries, shapes, spatial_hash, tilemap_collider, world (+ v1 body, spatial_grid)
│   ├── anim/                  # sprite_anim, anim_state_machine, skeleton2d
│   ├── audio/                 # dsp, mixer (+ v1 audio_legacy)
│   ├── input/                 # gamepad, input_system
│   ├── scene/                 # ecs, events, object, scene_io, scene_manager, systems, transform_system
│   ├── assets/                # asset_manager, atlas, audio_decoder, binary, data_assets, font_asset, image_decoders, pak_archive
│   ├── gameplay/              # ai, nav, particles, prefab, save, tilemap
│   ├── ui/                    # ui_input, ui_render, ui_theme, ui_tree, ui_widgets_ext
│   ├── fx/                    # Legacy v1 particle module (re-exported by compat_v1.sph)
│   └── world/                 # Legacy v1 tile_grid module (re-exported by compat_v1.sph)
├── studio/                    # SantientPHP Game Studio v2.0.0 desktop editor
├── docs/                      # Manuals, migration guide, API freeze, tutorials, and generated API reference
├── tests/framework/           # 23 automated engine, compat & studio validation suites
├── scripts/
│   ├── run_tests.ps1          # Runs all 23 framework & studio tests at -O2 (zero-leak enforced)
│   └── package.ps1            # Packages standalone studio.exe into dist/studio/
├── build.ps1                  # Check, test, build, and run Studio
└── sph.toml                   # Engine manifest (v2.0.0)
```

---

## Prerequisites

- **SantientPHP Compiler (`sphc`)** with `SPH_HOME` configured (or installed at `C:\Program Files\SantientPHP` / `C:\Users\waula\OneDrive\Desktop\santientphp`).
- **MinGW-w64 GCC** toolchain on `PATH` (for Windows native compilation/linking via `sphc`).

---

## Build, Test & Run (Standalone Engine)

```powershell
# 1. Semantic check of framework umbrella and Studio:
.\build.ps1 -CheckOnly

# 2. Run all 23 framework, compatibility & studio test suites (-O2, zero-leak asserted):
.\build.ps1 -Test

# 3. Build SantientPHP Game Studio (bin/studio.exe):
.\build.ps1 -Release

# 4. Build and launch Studio:
.\build.ps1 -Run

# 5. Package standalone Studio into dist/studio/:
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

In `games/my_game/main.sph`, import the `v2.0.0` framework umbrella:

```php
<?php
import "../../../sphcGEngine/framework/framework.sph";
```

Or import individual subsystems (e.g. `../../../sphcGEngine/framework/math/vec.sph`), or use `framework/compat_v1.sph` when migrating `v1.0.0` projects.

---

## Documentation

- [Architecture Manual](docs/ARCHITECTURE_MANUAL.md)
- [Studio Manual](docs/STUDIO_MANUAL.md)
- [v1.0.0 to v2.0.0 Migration Guide](docs/MIGRATION_v1_to_v2.md)
- [v2.0.0 API Freeze](docs/API_FREEZE_v2.0.0.md)
- [Compiler Constraints](docs/COMPILER_CONSTRAINTS.md)
- [Tutorials](docs/TUTORIALS.md)
- [Generated API Reference (Markdown)](docs/api/framework_api.md) / [HTML](docs/api/framework_api.html)
