# Third-Party Licenses & Upstream Attribution

**Tervixa ScenePath** incorporates and builds upon open-source Rust libraries and open-licensed fonts. This is a partial inventory, not a complete license audit or redistribution clearance. The verbatim imported FilmCraft notice is in `NOTICE-UPSTREAM`; bundled font notices remain in `assets/fonts`. Transitive dependencies and optional model packages still require verification against their pinned source.

## 1. Upstream Core NLE Engine & UI Foundation (`MIT OR Apache-2.0`)

- **FilmCraft (`storytold/filmcraft`)** — `Copyright (c) 2026 ArtCraft Team and the FilmCraft contributors`
  - License: Dual-licensed under `MIT` (`LICENSE-MIT`) OR `Apache-2.0` (`LICENSE-APACHE`).
  - Role: Clean-room pure-Rust NLE workspace crates (`crates/*`), non-destructive timeline & edit engine, software/GPU compositing, scopes, audio DSP, captions, interchange, and `egui`/`wgpu` workbench UI.
  - Branding: restricted `docs/brand/*` files are absent and the desktop updater is disabled. The inherited code and links still need a full branding/network audit. Plain-text attribution is not endorsement.
- **craft-libs (`storytold/craft-libs` & `storytold/craft-fcproj-format`)** — `Copyright (c) ArtCraft Team and contributors`
  - License: `MIT OR Apache-2.0`
  - Role: Pure-Rust codecs (H.264, HEVC, AV1, VP8, VP9, ProRes, DNxHD/DNxHR, MPEG-2, MJPEG, AAC, MP3, FLAC, Opus, Vorbis, ALAC), containers (ISOBMFF/MP4/MOV, Matroska/WebM, MXF, MPEG-TS/PS, Ogg, RIFF/AVI/WAV, CFB/AAF/OMF), color/HDR, OpenTimelineIO/EDL/FCPXML timeline interchange, Whisper speech inference, Kokoro TTS, and UI docking primitives.

## 2. Native Rust Ecosystem Crates (`Cargo.lock`)

| Component / Crate | License | Role in Tervixa ScenePath |
|---|---|---|
| `egui`, `eframe`, `egui-wgpu`, `epaint` | `MIT OR Apache-2.0` | Native immediate-mode GPU desktop UI (zero Electron / zero webview / zero DOM) |
| `wgpu`, `naga` | `MIT OR Apache-2.0` | Native DirectX 12, Vulkan, and Metal GPU rendering, compositing, and compute shaders |
| `winit` | `Apache-2.0` | Native OS windowing, DPI scaling, keyboard/mouse/drag-and-drop input |
| `cpal` | `Apache-2.0` | Native low-latency OS audio output & voiceover input (WASAPI on Windows, CoreAudio on macOS, ALSA/Pulse/PipeWire on Linux) |
| `rfd` | `MIT` | Native Windows (`IFileDialog`), macOS, and Linux file pickers |
| `arboard` | `MIT OR Apache-2.0` | Native OS clipboard integration |
| `accesskit` | `MIT OR Apache-2.0` | Native OS accessibility tree integration (Windows UI Automation, macOS NSAccessibility, Linux AT-SPI) |
| `serde`, `serde_json`, `quick-xml` | `MIT OR Apache-2.0` | Project serialization (`.spproj` / `.fcproj`), FCPXML, XMP metadata, and preferences |
| `rayon`, `tokio`, `crossbeam-channel` | `MIT OR Apache-2.0` | Multi-threaded frame decode, waveform peak building, background export, and MCP control server |
| `rustfft`, `realfft`, `rubato` | `MIT OR Apache-2.0` | Spectral audio repair, loudness, pitch-preserving time stretch, and sample-rate conversion |
| `winresource`, `winsafe`, `winreg` | `MIT` | Windows PE icon/VERSIONINFO resource embedding, taskbar identity, and display driver inspection |

## 3. Bundled Fonts (`SIL Open Font License 1.1`)

- **Inter** (`assets/fonts/Inter-*.ttf`) — Copyright (c) The Inter Project Authors (`assets/fonts/OFL-Inter.txt`)
- **Noto Serif** (`assets/fonts/NotoSerif-Regular.ttf`) — Copyright (c) The Noto Project Authors (`assets/fonts/OFL-NotoSerif.txt`)
- **JetBrains Mono** (`assets/fonts/JetBrainsMono-Regular.ttf`) — Copyright (c) The JetBrains Mono Project Authors (`assets/fonts/OFL-JetBrainsMono.txt`)
- **craft-fonts** (embedded during CI builds via `CRAFT_FONTS_DIR`) — SIL OFL 1.1 / Apache-2.0 open typography collection for titles, captions, and CJK UI rendering.

## Imported notice provenance

`NOTICE-UPSTREAM` is copied verbatim from FilmCraft revision
`99073f6e407140f9da3850a7d376de7d44d14a18`, the documented import baseline.
It includes dependency-font and icon notices that must not be replaced by a summary.
Its descriptions of upstream screenshots/branding do not mean those assets ship with
ScenePath. Newer upstream was inspected at `431d5df1b1d0d2f4732e7b3d9140787ea96df575`
on 2026-11-30; that revision was **not** imported wholesale.

No conclusion about codec patent obligations, optional model licensing, or the
ScenePath owner's undecided product license follows from this inventory.

## Windows file identity

`same-file` 1.0.6 (MIT OR Unlicense), https://github.com/BurntSushi/same-file/tree/1.0.6,
is now a direct Windows export dependency; it was already pinned transitively.
Copyright (c) 2017 Andrew Gallant. Used unmodified through its safe API.
The MIT license text is retained in `licenses/same-file-MIT.txt`.
