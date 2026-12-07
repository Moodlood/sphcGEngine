# API Freeze Declaration - sphcGEngine v2.0.0

## Release Tag
- **Version**: `2.0.0`
- **Target Toolchain**: SantientPHP `sphc 0.2.2` (`language_version = "0.2"`, `target = "x86_64-windows"`)
- **Dependencies**: Zero external runtime DLLs (Pure SantientPHP `.sph` + standard OS APIs behind `framework/platform/hal.sph`).

## Frozen v2.0.0 Public Contract
1. **Platform HAL (`framework/platform/`)**:
   - `hal.sph`, `hal_types.sph`, `window.sph`, `time.sph`, `input_raw.sph` (`SpHalCursorKind`, `SpHalEventKind`, `SpHalThread`, `SpHalMutex`, `SpHalCondVar`, `SpHalAtomicI32`, `SpHalDirEntry`, `SpWindow`, `SpRawInput`).
2. **Core Runtime 2.0 (`framework/core/`)**:
   - `SpErrCode`, `SpRendererMode`, `SpEngineConfig`, `SpEngineContext`, `SpGameApp` (`on_init`, `on_update`, `on_fixed_update`, `on_render(ctx, alpha)`, `on_shutdown`), `sp_engine_run`.
   - `SpJobSystem`, `sp_jobs_create_pool`, `sp_jobs_submit`, `sp_jobs_wait`, `sp_jobs_wait_all`, `sp_jobs_parallel_for`.
3. **Graphics 2.0 (`framework/gfx/`)**:
   - `SpRenderTarget`, `sp_rt_create`, `sp_rt_create_offscreen`, `SpGLBackend` (VBO/EBO/FBO multi-texture batcher + GL 1.1 fallback), `SpCanvasBackend`, `SpRenderBackend` (`set_render_target`, `set_custom_shader`, `push_clip_rect`, `pop_clip_rect`), `SpPostFxConfig`, `sp_font_builtin_row` (printable ASCII 32..126 `5x9`).
4. **ECS & Scene 2.0 (`framework/scene/`)**:
   - Auto-growing `SpObjectManager` & `SpEcsWorld`, generic `sp_ecs_add<T>` / `sp_ecs_get<T>`, `sp_ecs_query_filter` (required + excluded bitmasks), built-in components `0..10` (`Light2D`, `Tilemap`, `TagScript`), `SpWorldRuntime` systems pipeline, `.spscene` v2 atomic file & memory buffer serialization.
5. **Audio 2.0 (`framework/audio/`, `framework/assets/audio_decoder.sph`)**:
   - `SpAudioMixer` with HAL worker thread option, `SpVoiceHandle`, `SpBiquadFilter` LPF/HPF per bus, `sp_soft_limiter_sample`, IMA-ADPCM WAV + `SPAC` codec, chunked `SpAudioStream`, and `sp_audio_play_synth`.
6. **Assets 2.0 (`framework/assets/`)**:
   - `SPAK` v2 `SpPakBuilder` / `SpPakArchive`, `SpTextureAtlas`, `sp_asset_mgr_mount_pak`, and `sp_asset_load_texture_async`.
7. **Physics 2.0 (`framework/physics/`)**:
   - Dynamic body sleeping, one-way platforms (`sp_phys_set_one_way`), `sp_joint_desc_prismatic` motor joints, `sp_phys_shape_cast`, and `sp_tilemap_build_colliders` greedy rect merger.
8. **UI 2.0 (`framework/ui/`)**:
   - Dynamic node array growth, recursive scissor clipping (`clip_children`), mixed-case `5x9` labels, HAL clipboard copy/paste, keyboard editing (`sp_ui_process_keyboard`), and `ui_widgets_ext.sph` (`SplitPane`, `TabBar`, `TreeView`, `NumericField`, `MenuBar`, `ColorSwatch`, `ModalDialog`).
9. **Backward Compatibility (`framework/compat_v1.sph`)**:
   - Frozen opt-in v1 bridge preserved throughout the `2.x` release line.

