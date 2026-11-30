#!/usr/bin/env bash
# CI-only independent executables; never staged or linked into ScenePath.
set -euo pipefail
[[ "$(uname -s)-$(uname -m)" == Linux-x86_64 ]] || { echo 'This pinned oracle build requires Linux x86_64'; exit 1; }
: "${RUNNER_TEMP:?RUNNER_TEMP must name the CI scratch directory}"
root="$RUNNER_TEMP/scenepath-media-oracles"
mkdir -p "$root"
archive="$root/ffmpeg.tar.xz"
# Versioned autobuild URL and digest inspected through the GitHub release API on 2026-11-30.
curl --fail --location --retry 3 \
  'https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/download/autobuild-2026-11-30-12-45/ffmpeg-N-129410-g7deb6639f9-linux64-gpl.tar.xz' \
  --output "$archive"
printf '%s  %s\n' 'd6f0959892078e58b7e1c7f90c00a8385c69bbcbfbce7a26f53892523ab972d7' "$archive" | sha256sum --check --status
tar -xJf "$archive" -C "$root"
bin="$root/ffmpeg-N-129410-g7deb6639f9-linux64-gpl/bin"
"$bin/ffmpeg" -version
"$bin/ffprobe" -version
# Ubuntu 24.04's system FFmpeg predates APV; the full preset oracle requires its decoder.
"$bin/ffmpeg" -hide_banner -decoders | grep -E '[[:space:]]apv[[:space:]]'
if [[ -n "${GITHUB_PATH:-}" ]]; then printf '%s\n' "$bin" >> "$GITHUB_PATH"; fi
rm "$archive"
