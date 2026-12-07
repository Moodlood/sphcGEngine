# Migration Guide: sphcGEngine v1.0.0 -> v2.0.0

## Overview
`sphcGEngine v2.0.0` introduces strict cross-platform HAL isolation, true OS multi-threaded job pools, a programmable OpenGL 2.0+/3.3+ VBO/EBO/FBO pipeline, dynamic generic ECS 2.0 with `SpWorldRuntime`, Audio 2.0 DSP/streaming, Assets 2.0 (`SPAK` v2 archives + `SpTextureAtlas`), Physics 2.0 (sleeping, prismatic motors, greedy tilemap colliders), UI 2.0 (`SplitPane`, `TabBar`, `TreeView`, `NumericField`, scissor clipping, clipboard), and an interactive Studio 2.0 editor.

## Quick Upgrade Path (Compat Bridge)
Existing v1 projects can keep legacy APIs working immediately by changing:
```php
import "../framework/framework.sph";
```
to:
```php
import "../framework/compat_v1.sph";
```
and switching `sp_engine_run(cfg, app)` to `sp_engine_run_v1(cfg, app)` if your game implements the 5-argument `on_render(ctx)` callback without `alpha: f32`.

## Breaking API Changes in v2.0.0

1. **`SpGameApp::on_render` Signature**:
   - **v1.0.0**: `fn on_render(ctx: *SpEngineContext): void`
   - **v2.0.0**: `fn on_render(ctx: *SpEngineContext, alpha: f32): void` (provides fixed-timestep sub-tick interpolation fraction `0.0..1.0`).

2. **Enums Replacing Magic Integer Constants**:
   - `SpEngineConfig.renderer_mode`: now `enum SpRendererMode` (`Auto`, `SoftwareCanvas`, `OpenGL`, `Headless`) instead of `0/1/2/3`.
   - `SpError.code`: now `enum SpErrCode` (`Ok`, `InvalidConfig`, `InvalidArgument`, `NotFound`, `IoFailed`, `PlatformFailed`, `RenderFailed`, `AudioFailed`, `OutOfMemory`, `CapacityExceeded`, `Unsupported`, `DecodeFailed`, `Internal`).
   - Platform cursor & HAL events: `enum SpHalCursorKind` and `enum SpHalEventKind`.

3. **Platform Isolation (`framework/platform/hal.sph`)**:
   - Non-platform modules no longer import `win32_ffi.sph` directly. Use `sp_hal_*` functions from `framework/platform/hal.sph` for timers, threads, mutexes, condvars, atomics, directories, atomic file replacement, clipboard, cursors, and subprocesses.

4. **Removed from Default `framework/framework.sph` Umbrella** (available via `framework/compat_v1.sph`):
   - `physics/spatial_grid.sph` -> use `physics/spatial_hash.sph`
   - `physics/body.sph` -> use `physics/world.sph` (`SpRigidBody2D`)
   - `fx/particle.sph` -> use `gameplay/particles.sph` (`SpParticlePool` SIMD)
   - `world/tile_grid.sph` -> use `gameplay/tilemap.sph` (`SpTilemap`) + `physics/tilemap_collider.sph`
   - `audio/audio_legacy.sph` -> use `audio/mixer.sph` (`sp_audio_play_synth` / `sp_audio_play_stream`)
   - `SpOcclusionGrid` in `gfx/lighting.sph` now uses raw `sp_occlusion_from_raw(tiles, cols, rows, tile_size, ...)` (`sp_occlusion_grid_from_v1(&tile_grid, ...)` is in `compat_v1.sph`).

5. **ECS 2.0 Component Indices & `.spscene` v2**:
   - Built-in components now occupy IDs `0..10` (`Light2D=8`, `Tilemap=9`, `TagScript=10`). Custom user components registered via `sp_ecs_register_custom` now start at ID `11`.
   - Prefer `sp_ecs_add<T>(&ecs, id, comp)` and `sp_ecs_get<T>(&ecs, id)` alongside `SpWorldRuntime` systems (`sp_world_runtime_fixed_step`, `sp_world_runtime_update`, `sp_world_runtime_render`).
   - `SpTransformComp` now includes `prev_world_x/y/rot/sx/sy` for smooth physics interpolation.
   - `scene_io.sph` saves `SCENE|name|2` with in-memory snapshot APIs (`sp_scene_save_buffer` / `sp_scene_load_buffer`) and loads both v1 and v2 `.spscene` files.

6. **Mixed-Case Fonts (`5x9`)**:
   - Built-in glyph renderer (`gfx/font_builtin.sph`) and `ui_render.sph` now render lowercase letters and descenders cleanly instead of folding lowercase ASCII into uppercase.

