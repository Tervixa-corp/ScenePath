# AMD hardware encoding integration (SP-012)

## Provenance and scope

`crates/platform/src/amf/{mod,export,ffi,session,abi_tests}.rs` is imported from
`storytold/filmcraft` revision `1c2616fa0ad0f6f51bdab050b8d59dc0c17ce339`.
That repository offers MIT OR Apache-2.0; this import uses the MIT option. Its
copyright and permission notice is already retained in root `LICENSE-MIT`.
The FFI declarations retain the AMD SDK's separate MIT notice in `ffi.rs` and
identify their public-header version/revision. No AMD DLL or SDK is bundled.
Test bytes/assertions come from the same immutable upstream code and its
existing original parameter-set/ABI test sources, not a proprietary app install.

Changes here: registered the Windows AMF H.264/HEVC export factory and capability
probes; clarified that internal AV1 scaffolding is not enabled for export.
No dependency or lockfile update. Existing Windows bindings suffice.

## Behaviour and boundaries

- Loads `amfrt64.dll` only from Windows System32 at runtime, not the working folder.
- Safe session boundary contains FFI handles and reference counting. FFI and
  session modules are the only unsafe allowances inside the existing platform crate.
- HEVC/Main 10 availability is probed, not assumed from the GPU brand.
- Unsupported configurations and missing drivers decline to the existing encoder
  fallback path. Two-pass/CRF, interlace, non-square pixels and unsupported colour
  signals are not silently encoded as something else.
- AMF yields H.264/HEVC to a present NVENC backend on mixed-adapter systems.
- AV1 export is deliberately **not** advertised or registered by this import.

## Validation still required

Windows run 46887785183 at `b330e39` passed platform formatting, clippy
(`--no-deps`, warnings denied) and platform library tests, including the AMF ABI
and factory policy coverage. That is source-level validation, not an AMD export.
Hardware exports still must run on an appropriate integrated revision. Physical AMD and mixed AMD/NVIDIA tests need
real devices; reference pixels, HDR metadata, bitrate and decoder acceptance must
be checked independently. Importing reviewed upstream source does not certify
those results. Do not mark hardware acceptance complete from headless tests.

Related PDF topics: SP-011 (conditional encoders), SP-012 (missing AMF integration),
SP-022 (physical colour/HDR acceptance). This narrows SP-012's source gap only.
