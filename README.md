# Tervixa ScenePath

> **"Every scene has a story."**  
> Built by **Tervixa Forge** (**Tervixa Corp**) — 100% Native Rust Desktop Non-Linear Video Editor (NLE) & Headless CLI.

---

## Overview

**Tervixa ScenePath** (short name: **ScenePath**) is a local-first, 100% native Rust desktop non-linear video editor (`scenepath` / `scenepath.exe`) and headless automation CLI / MCP server (`scenepath-cli` / `scenepath-cli.exe`).

- **100% Self-Contained Native Rust Codebase (`1,165,236+` `.rs` lines / 11.65+ Lakh LOC)**: Ships `3,314` `.rs` source files across `98` in-repo native Rust crates (`30` NLE engine & UI crates + `scenepath` desktop app + `scenepath-cli` CLI/MCP server + `xtask` + `64` vendored pure-Rust media/codec/GPU/UI foundation crates in `vendor/craft-libs`).
- **Zero Webview / Zero Electron**: Rendered natively on the GPU via `wgpu` (DirectX 12 on Windows, Metal on macOS, Vulkan on Linux) and `egui`/`eframe`, with native OS windowing (`winit`), native file pickers (`rfd`), native OS accessibility (`accesskit`), and low-latency native audio (`cpal` / WASAPI / CoreAudio / PipeWire-ALSA).
- **Local-First & Privacy-Respecting**: Runs completely offline on your workstation. Zero mandatory sign-in, zero subscription or paywall, zero export watermarks, zero telemetry, and **automatic startup network update checks disabled by default**.
- **Static Windows Runtime (`+crt-static`)**: Both `scenepath.exe` and `scenepath-cli.exe` statically link the Windows C runtime, so `Tervixa-ScenePath-Setup.exe` (`setup.exe`) installs and launches cleanly on fresh Windows 10/11 systems without requiring a separate Visual C++ Redistributable.

---

## Complete Workbench & Feature Matrix

Tervixa ScenePath provides a complete professional NLE workbench (`Import` · `Edit` · `Export` mode header, customizable workspaces, and dockable multi-tab panels):

| Area | Included Capabilities |
|---|---|
| **Workspaces & Docking** | `Editing`, `Color`, `Effects`, `Audio`, `Captions and Graphics`, `Assembly`, `Review`, custom saved workspaces, floating OS windows, panel maximize (`~`), and 17 UI languages. |
| **Project, Bins & Media Browser** | Hierarchical bins, search bins, list & thumbnail icon views with hover-scrub, metadata columns, proxy attach/reconnect, offline media relinking, and non-destructive `.spproj` (plus `.fcproj`-compatible) atomic project saves with auto-save & crash recovery. |
| **Source & Program Monitors** | Dual monitor transport (`J`/`K`/`L` shuttle, `I`/`O` marks, frame step, loop, safe margins, rulers/guides, zoom `Fit`/`100%`, comparison split/reference view, Trim Monitor, Slip Monitor, and Multicam angle view). |
| **Multitrack Timeline & Tools** | Unlimited V/A/Caption tracks, Selection (`V`), Track Select Forward/Backward (`A`), Ripple Edit (`B`), Roll Edit (`N`), Rate Stretch (`R`), Razor (`C`), Slip (`Y`), Slide (`U`), Pen (`P`), Hand (`H`), Zoom (`Z`), Type (`T`) & Shape tools, snapping, linked selection, nested sequences, multicam cutting, audio waveforms, clip/track keyframes, and markers. |
| **Effects, Motion & Masks** | Keyframeable Motion (Position, Scale, Rotation, Anchor Point, Anti-flicker), Opacity & blend modes, Crop, Time Remapping / Optical-flow-aware speed & freeze frames, Bezier/ellipse/rectangle effect masks, transitions (Cross Dissolve, Dip to Black/White, Wipes, Slides, Constant Power/Gain audio fades), and `.prfpset` / JSON preset import/export. |
| **Color Grading & Video Scopes** | Linear-light 32-bit float compositing, HDR (PQ / HLG / ITU-R BT.2390 EETF tone mapping), Basic Correction, Creative, RGB & HSL Curves, Color Wheels & Match, HSL Secondary, Vignette, `.cube` / `.3dl` LUT import & export, plus real-time **Waveform**, **RGB Parade**, **Vectorscope (YUV/HLS)**, and **Histogram** scopes. |
| **Audio Mixers, DSP & Essential Sound** | Audio Clip Mixer & Audio Track Mixer with submixes, pan, solo/mute, voiceover recording, **Essential Sound** (Dialogue, Music, SFX, Ambience, Auto-Ducking, Loudness auto-match), Parametric EQ, Compressor, Limiter, DeEsser, Noise/Hum reduction, Reverb, Delay, LUFS / True-Peak metering, and Music Remix duration retiming. |
| **Text, Transcript, Captions & TTS** | Pure-Rust CPU **Whisper** speech-to-text transcription with word timestamps & speaker labels, text-based timeline editing, **SRT / WebVTT / SCC / MCC / EBU-STL / TTML** closed & open captions, **Kokoro-82M** neural voices & built-in formant TTS narration, and **Graphics** vector shapes, rich typography, and `.fcgt` motion graphics templates. |
| **Codecs, Export & Interchange** | Pure-Rust & OS-accelerated decode/encode across **H.264, HEVC, AV1, VP9, VP8, Apple ProRes, Avid DNxHD/DNxHR, MPEG-2, MJPEG, CinemaDNG, DPX, OpenEXR, PNG, TIFF, WebP, GIF, WAV, AIFF, FLAC, AAC, MP3, Opus, Ogg Vorbis**, MP4/MOV/MKV/WebM/MXF/AVI containers, Quick Export & Batch Queue, and **CMX 3600 EDL, FCPXML, OpenTimelineIO (`.otio`), AAF, OMF, and ALE** interchange. |

---

## Building & Installing on Windows

### Automated GitHub Actions Installer (`setup.exe`)

Pushes to `arena/**` or `main` (and manual `workflow_dispatch` runs) trigger `.github/workflows/windows-installer.yml` on `windows-latest`, which:
1. Verifies crate architecture boundaries (`cargo run -p xtask -- layers`) and asset attribution sidecars (`cargo run -p xtask -- assets`).
2. Compiles native `scenepath.exe` (Windows GUI subsystem `2`, embedded `scenepath.ico` + `VERSIONINFO`) and `scenepath-cli.exe` (Windows Console subsystem `3`) with `+crt-static`, Whisper speech-to-text, and Kokoro neural TTS enabled.
3. Packages **`Tervixa-ScenePath-Setup.exe`** (`setup.exe`) via NSIS (`packaging/windows/installer.nsi`) and **`Tervixa-ScenePath-Windows-x64-Portable.zip`**.
4. Performs an automated silent install (`Tervixa-ScenePath-Setup.exe /S`), runs an end-to-end `.spproj` save + H.264 `.mp4` export verification with `scenepath-cli.exe`, and uploads the installer artifacts.

### Local Developer Build (Windows PowerShell 7 + Rust 1.95+ + NSIS)

```powershell
# Build release executables, verify PE headers, and generate dist\release\Tervixa-ScenePath-Setup.exe:
pwsh ./packaging/windows/package.ps1 -Arch x64
```

### Headless CLI & MCP Server (`scenepath-cli`)

```powershell
scenepath-cli --version
scenepath-cli commands
scenepath-cli probe clip.mp4
scenepath-cli --project MyEdit.spproj export Render.mp4 --format h264
scenepath-cli mcp
```

---

## Provenance, Attribution & Licensing

- **Upstream Foundation**: Derived from open-source **FilmCraft** (`storytold/filmcraft`) and **craft-libs** (`storytold/craft-libs`), `Copyright (c) 2026 ArtCraft Team and the FilmCraft contributors`, used under their dual **`MIT OR Apache-2.0`** licenses (`LICENSE-MIT`, `LICENSE-APACHE`).
- **ScenePath Product License Status**: Tervixa Corp has not yet finalized or announced a license for Tervixa ScenePath's own product distribution as a whole; upstream `MIT OR Apache-2.0` crates and `SIL OFL 1.1` fonts retain their respective open licenses in full (see `NOTICE`, `THIRD_PARTY_LICENSES.md`, and `ATTRIBUTION.md`).
- **Trademark Compliance & Working Name Caveat**: All ArtCraft brand marks, logos, icons, and domains have been removed and replaced with original Tervixa ScenePath artwork. Tervixa ScenePath is an independent product by Tervixa Forge (Tervixa Corp) and is not affiliated with or endorsed by ArtCraft or Adobe Inc. *"Tervixa ScenePath"* and *"ScenePath"* are working names without completed formal trademark registration and remain configurable in `assets/brand/branding.json`.
