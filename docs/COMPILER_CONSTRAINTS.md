# SantientPHP Compiler (`sphc 0.2.2` Upgraded) Guide & Constraints

Following the Phases 1–4 upgrades to SantientPHP (`sphc`) and `libsph_gui.a`, previously required `-O0` workarounds and custom C asset/audio couplings have been eliminated:

1. **Optimizer Parity (`-O0` through `-O3`)**:
   - `Mem2RegPass`, DSE, store-to-load forwarding, and Win64/x86_64 codegen support full optimization across GUI loops, SIMD `f32x4`, chained structs, and interfaces. `sph.toml`, `build.ps1`, `scripts/run_tests.ps1`, and `scripts/package.ps1` now default to `-O2` (with `-O0 -g --check-bounds` available via `-DebugMode` / `-DebugSymbols`).
2. **Chained `< ... >` Comparison Parsing**:
   - Because call/member sites support `<T>` generic type arguments, avoid placing `<` before `>` on the same chained comparison expression (e.g., rewrite `a < (0.0 as f32) || a > (1.0 as f32)` as `a > (1.0 as f32) || a < (0.0 as f32)`).
3. **Byte-Accurate `*u8` / `*u16` & Large Structs**:
   - `*u8` and `*u16` pointer dereferences emit exact 8-bit/16-bit loads/stores, non-8-byte struct assignments copy exact sizes without overwriting adjacent fields, and Win64 stack probing (`__chkstk`) handles multi-KB local arrays safely.
4. **Modern Language & Zero-Leak Primitives (Available for New Modules)**:
   - Value-type `Result<T, E>` / `Option<T>` (`?` + `match` without deprecated `.destroy()`), `enum` fields inside `struct`, fixed `[T; N]` value struct arrays, generics, Rust-style closures (`|x: i32|: i32 { ... }`), `FmtBuf` / `StringBuf` / `format()`, `Drop` RAII, `std/collections`, `std/image`, `std/wav`, `std/json`, `#[test]`, and `--check-bounds` / `--subsystem=console` CLI options.
   - To preserve [API_FREEZE_v1.0.0.md](file:///c:/Users/waula/OneDrive/Desktop/game/docs/API_FREEZE_v1.0.0.md), public `framework/` `Sp*`/`sp_*` signatures retain their `v1.0.0` pointer/handle contracts (`SpFmtBuf`, `*SpVec2`, etc.).
5. **Decoupled `libsph_gui.a` Audio & Assets**:
   - Game-specific `sph_canvas_inject_bigfoot`, `sph_audio_play_sfx`, and `sph_audio_set_bgm` symbols are decoupled from `libsph_gui.a`. Games provide their own pure-`.sph` pixel tables (`games/bigfoot/bigfoot_sheet.sph`) and route audio through `SpAudioMixer` or `sph_audio_trigger_tone()` (`framework/audio/audio_legacy.sph`).

