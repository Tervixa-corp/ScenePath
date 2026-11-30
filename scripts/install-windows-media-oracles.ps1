# CI-only external decoder tools. Never copied into ScenePath's package stage.
[CmdletBinding()]
param([string]$Destination = (Join-Path $env:RUNNER_TEMP "scenepath-media-oracles"))
$ErrorActionPreference = "Stop"
# Immutable version URL plus digest from the GitHub release API, inspected 2026-11-30.
$Url = "https://github.com/GyanD/codexffmpeg/releases/download/9.1/ffmpeg-9.1-essentials_build.zip"
$Sha256 = "b9bbbb3acece000cbeec994f856649354e52c773807841e78908374b24d658fd"
New-Item -ItemType Directory -Force -Path $Destination | Out-Null
$Archive = Join-Path $Destination "ffmpeg.zip"
Invoke-WebRequest -Uri $Url -OutFile $Archive -MaximumRetryCount 3
$Actual = (Get-FileHash -Algorithm SHA256 $Archive).Hash.ToLowerInvariant()
if ($Actual -ne $Sha256) { throw "Media oracle archive checksum mismatch: $Actual" }
Expand-Archive -LiteralPath $Archive -DestinationPath $Destination -Force
$Bin = Join-Path $Destination "ffmpeg-9.1-essentials_build\bin"
foreach ($Tool in @("ffmpeg", "ffprobe")) {
    $Exe = Join-Path $Bin "$Tool.exe"
    if (-not (Test-Path -LiteralPath $Exe)) { throw "Missing media oracle: $Exe" }
    & $Exe -version
    if ($LASTEXITCODE -ne 0) { throw "$Tool failed its version check ($LASTEXITCODE)" }
}
# Update this process AND future Actions steps. Do not depend on Chocolatey shim refresh.
$env:PATH = "$Bin;$env:PATH"
if ($env:GITHUB_PATH) { $Bin | Out-File -FilePath $env:GITHUB_PATH -Encoding utf8 -Append }
Remove-Item -LiteralPath $Archive
