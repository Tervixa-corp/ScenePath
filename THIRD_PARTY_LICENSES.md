# Third-Party Licenses & Upstream Attribution

**Tervixa ScenePath** incorporates and builds upon open-source Rust libraries and open-licensed fonts. All upstream copyrights and license notices are preserved below.

## 1. Upstream Core NLE Engine & UI Foundation (`MIT OR Apache-2.0`)

- **FilmCraft (`storytold/filmcraft`)** — `Copyright (c) 2026 ArtCraft Team and the FilmCraft contributors`
  - License: Dual-licensed under `MIT` (`LICENSE-MIT`) OR `Apache-2.0` (`LICENSE-APACHE`).
  - Role: Clean-room pure-Rust NLE workspace crates (`crates/*`), non-destructive timeline & edit engine, software/GPU compositing, scopes, audio DSP, captions, interchange, and `egui`/`wgpu` workbench UI.
  - Compliance: All ArtCraft brand marks (`docs/brand/*`), icons, and update endpoints were removed and replaced with original Tervixa ScenePath assets.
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
