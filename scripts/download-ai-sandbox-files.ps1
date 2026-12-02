<#
.SYNOPSIS
Download a complete Debian 12 amd64 offline provisioning bundle and split ZIPs.
.REQUIREMENTS
Windows PowerShell 5.1+ or PowerShell 7, curl.exe, Docker Desktop running Linux
containers, and internet access. Docker pulls the official debian:12-slim image.
No WSL distribution, Rust installation, administrator shell, or local apt needed.
Downloads only: nothing is installed into Windows. Docker uses temporary containers.

Debian URLs are resolved at runtime from signed official repository indexes, using
APT rather than a hand-maintained/incomplete dependency list. Each category retains
its direct-download-urls.txt, package versions, and SHA256SUMS.txt.

Run: .\download-ai-sandbox-files.ps1
Output: Documents\AI Sandbox Files\<category>\Split-zip\*.zip
Upload ALL ZIPs from ALL four categories. Existing output is never overwritten;
a timestamped Bundle-* directory is made inside each category on every run.
#>
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -ge 7) { $PSNativeCommandUseErrorActionPreference = $false }
foreach ($tool in @('docker.exe', 'curl.exe')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { throw "Required: $tool. Install/start Docker Desktop in Linux-container mode first." }
}
& docker.exe info --format '{{.OSType}}' | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Docker Desktop is not running or is not accessible.' }
$os = & docker.exe info --format '{{.OSType}}'
if ($os.Trim() -ne 'linux') { throw 'Switch Docker Desktop to Linux containers.' }
$Documents = [Environment]::GetFolderPath('MyDocuments')
if (-not $Documents) { throw 'Windows Documents folder could not be located.' }
$Root = Join-Path $Documents 'AI Sandbox Files'
$Run = 'Bundle-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + ([Guid]::NewGuid().ToString('N').Substring(0,8))
$Categories = @('native build dependencies', 'desktop testing environment', 'ffmpeg', 'ffprobe')
foreach ($category in $Categories) {
    New-Item -ItemType Directory -Force -Path (Join-Path $Root "$category\$Run\Files") | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $Root "$category\Split-zip") | Out-Null
}
$Utf8 = New-Object System.Text.UTF8Encoding($false)
$Work = Join-Path $Root $Run
New-Item -ItemType Directory -Path $Work | Out-Null
$Resolver = @'
#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
run="$1"
apt-get update
# Needed only inside the disposable resolver/extractor container.
apt-get install -y --no-install-recommends ca-certificates xz-utils
native=(pkg-config libasound2-dev libudev-dev libwayland-dev libxkbcommon-dev libxkbcommon-x11-dev libx11-dev libxcursor-dev libxi-dev libxrandr-dev cmake libfontconfig1-dev libgl1-mesa-dev libegl1-mesa-dev)
desktop=(xvfb xauth openbox dbus dbus-x11 mesa-vulkan-drivers libvulkan1 libgl1 libegl1 libxkbcommon-x11-0 vulkan-tools mesa-utils libasound2 libasound2-plugins pulseaudio pulseaudio-utils at-spi2-core python3 python3-gi python3-pyatspi python3-pil)
# Resolve from an EMPTY installed-package database so dependencies already present
# in this container are NOT silently omitted from the offline bundle.
touch /tmp/empty-status
bundle() {
    category="$1"; shift
    dest="/out/$category/$run"
    mkdir -p "$dest/Files/partial"
    printf '%s\n' "$@" > "$dest/requested-packages.txt"
    opts=(-o Dir::State::status=/tmp/empty-status -o "Dir::Cache::archives=$dest/Files/" -o Acquire::ForceHash=sha256)
    apt-get "${opts[@]}" --yes --download-only --print-uris install "$@" > "$dest/apt-download-plan.txt"
    sed -n "s/^'\([^']*\)'.*/\1/p" "$dest/apt-download-plan.txt" > "$dest/direct-download-urls.txt"
    test -s "$dest/direct-download-urls.txt"
    apt-get "${opts[@]}" --yes --download-only install "$@"
    # APT checks downloaded archives against the signed repository metadata.
    (cd "$dest/Files"; sha256sum ./*.deb) > "$dest/SHA256SUMS.txt"
    for f in "$dest"/Files/*.deb; do dpkg-deb --show --showformat='${Package}\t${Version}\t${Architecture}\n' "$f"; done > "$dest/package-versions.tsv"
    rm -f "$dest/Files/lock"
    rmdir "$dest/Files/partial"
}
bundle 'native build dependencies' "${native[@]}"
bundle 'desktop testing environment' "${desktop[@]}"
# Record the exact container environment for this provisioning attempt.
cat /etc/os-release > "/out/$run/resolver-os-release.txt"
'@
$ResolverPath = Join-Path $Work 'resolve-debian.sh'
[IO.File]::WriteAllText($ResolverPath, ($Resolver -replace "`r`n", "`n"), $Utf8)
Write-Host 'Resolving and downloading Debian packages and ALL dependencies...' -ForegroundColor Cyan
& docker.exe run --rm --platform linux/amd64 --mount "type=bind,source=$Root,target=/out" debian:12-slim bash "/out/$Run/resolve-debian.sh" $Run
if ($LASTEXITCODE -ne 0) { throw 'Debian resolution/download failed. No complete bundle is claimed. Check Docker networking and the console error.' }

# Pinned independent media oracle already used by ScenePath CI. Includes BOTH tools.
$Url = 'https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases/download/autobuild-2026-11-30-12-45/ffmpeg-N-129410-g7deb6639f9-linux64-gpl.tar.xz'
$Expected = 'd6f0959892078e58b7e1c7f90c00a8385c69bbcbfbce7a26f53892523ab972d7'
$Archive = Join-Path $Work 'ffmpeg-linux64.tar.xz'
& curl.exe --fail --location --retry 3 --connect-timeout 30 --output "$Archive.partial" $Url
if ($LASTEXITCODE -ne 0) { throw 'Pinned FFmpeg archive download failed.' }
if ((Get-FileHash "$Archive.partial" -Algorithm SHA256).Hash.ToLowerInvariant() -ne $Expected) { throw 'FFmpeg SHA-256 mismatch; refusing to extract or package it.' }
Move-Item "$Archive.partial" $Archive
$Extract = @'
set -euo pipefail
run="$1"
apt-get update
apt-get install -y --no-install-recommends xz-utils
mkdir -p /tmp/oracle
tar -xJf "/out/$run/ffmpeg-linux64.tar.xz" -C /tmp/oracle
base=/tmp/oracle/ffmpeg-N-129410-g7deb6639f9-linux64-gpl
for tool in ffmpeg ffprobe; do
    "$base/bin/$tool" -version > "/out/$tool/$run/version.txt"
    cp "$base/bin/$tool" "/out/$tool/$run/Files/$tool"
done
"$base/bin/ffmpeg" -hide_banner -decoders 2>/dev/null | grep -E '[[:space:]]apv[[:space:]]' > "/out/ffmpeg/$run/apv-decoder.txt"
# Retain accompanying distribution notices/documentation without reading source.
mkdir -p "/out/ffmpeg/$run/distribution-notices"
find "$base" -maxdepth 1 -type f -exec cp '{}' "/out/ffmpeg/$run/distribution-notices/" ';'
'@
[IO.File]::WriteAllText((Join-Path $Work 'extract-oracles.sh'), ($Extract -replace "`r`n", "`n"), $Utf8)
& docker.exe run --rm --platform linux/amd64 --mount "type=bind,source=$Root,target=/out" debian:12-slim bash "/out/$Run/extract-oracles.sh" $Run
if ($LASTEXITCODE -ne 0) { throw 'Media tool extraction/version/APV check failed.' }
foreach ($tool in @('ffmpeg','ffprobe')) {
    $dir = Join-Path $Root "$tool\$Run"
    [IO.File]::WriteAllText((Join-Path $dir 'direct-download-urls.txt'), "$Url`nArchive SHA256: $Expected`nBoth binaries originate from this same archive.`n", $Utf8)
    $hash = (Get-FileHash (Join-Path $dir "Files\$tool") -Algorithm SHA256).Hash.ToLowerInvariant()
    [IO.File]::WriteAllText((Join-Path $dir 'SHA256SUMS.txt'), "$hash  Files/$tool`n", $Utf8)
}

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
# Each payload piece is <=40,000,000 bytes. Each finished ZIP is <90,000,000 bytes,
# comfortably below both decimal 100 MB and binary 100 MiB limits.
$PieceLimit = 40000000L
$ZipLimit = 90000000L
$Buffer = New-Object byte[] 1048576
foreach ($category in $Categories) {
    $Source = Join-Path $Root "$category\$Run"
    $Stage = Join-Path $Work ($category + '-staging')
    New-Item -ItemType Directory -Path $Stage | Out-Null
    $Manifest = @()
    foreach ($file in @(Get-ChildItem -LiteralPath $Source -File -Recurse | Sort-Object FullName)) {
        $relative = $file.FullName.Substring($Source.Length + 1).Replace('\','/')
        $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        $pieces = @()
        if ($file.Length -le $PieceLimit) {
            $dest = Join-Path $Stage $relative
            New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
            Copy-Item -LiteralPath $file.FullName -Destination $dest
            $pieces += $relative
        } else {
            $inputStream = [IO.File]::OpenRead($file.FullName)
            try {
                $part = 0
                while ($inputStream.Position -lt $inputStream.Length) {
                    $part++
                    $piece = $relative + ('.chunk{0:D4}' -f $part)
                    $dest = Join-Path $Stage $piece
                    New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
                    $outputStream = [IO.File]::Create($dest)
                    try {
                        $remaining = $PieceLimit
                        while ($remaining -gt 0) {
                            $n = $inputStream.Read($Buffer, 0, [int][Math]::Min($Buffer.Length, $remaining))
                            if ($n -eq 0) { break }
                            $outputStream.Write($Buffer, 0, $n)
                            $remaining -= $n
                        }
                    } finally { $outputStream.Dispose() }
                    $pieces += $piece
                }
            } finally { $inputStream.Dispose() }
        }
        $Manifest += [PSCustomObject]@{ path=$relative; bytes=$file.Length; sha256=$hash; pieces=@($pieces) }
    }
    $ManifestJson = ConvertTo-Json -InputObject @($Manifest) -Depth 6
    [IO.File]::WriteAllText((Join-Path $Stage 'reassembly-manifest.json'), $ManifestJson, $Utf8)
    $Readme = @'
Extract ALL ZIPs of this category/run into ONE empty directory. These are normal
standalone ZIPs, NOT a .zip.001 multipart archive. Do not run/install the downloads
on Windows: they target Debian 12 amd64 / Linux x86-64.

If a file has multiple pieces in reassembly-manifest.json, concatenate those pieces
IN THE ORDER LISTED into the manifest's original path; verify the resulting byte
length and SHA-256 before use. A file with a single piece equal to its path needs
no reassembly. Keep the chunks until the reconstructed file is verified.

The receiving agent can perform reconstruction and checksum validation. On Linux,
chmod +x Files/ffmpeg Files/ffprobe as appropriate after reconstruction/extraction.
Debian packages must be installed with dependency-aware tooling, not force flags.
These tools are test dependencies; do not ship them as part of ScenePath.
'@
    [IO.File]::WriteAllText((Join-Path $Stage 'READ-ME-FIRST.txt'), $Readme, $Utf8)
    $partNo = 0; $zip = $null; $zipPath = $null; $zipBudget = 0L
    try {
        foreach ($file in @(Get-ChildItem -LiteralPath $Stage -File -Recurse | Sort-Object FullName)) {
            # Reserve conservative central-directory/header space; verify actual size too.
            if ($null -ne $zip -and ($zipBudget + $file.Length + 1048576) -ge $ZipLimit) {
                $zip.Dispose(); $zip = $null
                if ((Get-Item -LiteralPath $zipPath).Length -ge $ZipLimit) { throw "ZIP exceeded limit: $zipPath" }
            }
            if ($null -eq $zip) {
                $partNo++
                $zipBudget = 0L
                $zipPath = Join-Path $Root ("$category\Split-zip\$Run-part{0:D3}.zip" -f $partNo)
                $zip = [IO.Compression.ZipFile]::Open($zipPath, [IO.Compression.ZipArchiveMode]::Create)
            }
            $entry = $file.FullName.Substring($Stage.Length + 1).Replace('\','/')
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $entry, [IO.Compression.CompressionLevel]::NoCompression) | Out-Null
            $zipBudget += $file.Length + 4096L + (2L * [Text.Encoding]::UTF8.GetByteCount($entry))
        }
    } finally { if ($null -ne $zip) { $zip.Dispose() } }
    $zips = @(Get-ChildItem -LiteralPath (Join-Path $Root "$category\Split-zip") -Filter "$Run-part*.zip")
    foreach ($z in $zips) {
        if ($z.Length -ge $ZipLimit) { throw "ZIP exceeded limit: $($z.FullName)" }
        $check = [IO.Compression.ZipFile]::OpenRead($z.FullName)
        try { foreach ($e in $check.Entries) { $s=$e.Open(); try { $s.CopyTo([IO.Stream]::Null) } finally { $s.Dispose() } } } finally { $check.Dispose() }
        Write-Host ('{0} ({1:N2} MB)' -f $z.FullName, ($z.Length/1000000)) -ForegroundColor Green
    }
}
Write-Host "COMPLETE. Upload every $Run-part*.zip from the four Split-zip folders under: $Root" -ForegroundColor Cyan
Write-Host 'Original downloads and staging files were retained. No older ZIPs or downloads were deleted.'
