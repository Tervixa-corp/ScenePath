<#
.SYNOPSIS
  Build, verify, and package Tervixa ScenePath for Windows (native x64 setup.exe + portable ZIP).

.DESCRIPTION
  Produces, in $env:DIST (default: dist/release):
    Tervixa-ScenePath-Setup.exe                       Windows NSIS GUI installer (setup.exe)
    setup.exe                                         Direct setup.exe alias copy
    Tervixa-ScenePath-Windows-<arch>-Portable.zip     Portable bundle (scenepath.exe + scenepath-cli.exe + portable.txt)
    SHA256SUMS.txt                                    Cryptographic SHA-256 digests of all release artifacts

  Both binaries are built with +crt-static. Other runtime dependencies and behavior on a clean
  Windows installation still need independent verification.
#>
param(
  [ValidateSet('x64', 'arm64')] [string] $Arch = 'x64',
  [switch] $SkipBuild,
  # Optional model downloads/inference are deliberately absent from local-editor builds.
  [switch] $WithOnlineModels
)
$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path

function Invoke-Native([string] $What, [scriptblock] $Block) {
  Write-Output "==> $What"
  & $Block
  if ($LASTEXITCODE -ne 0) { throw "$What failed with exit code $LASTEXITCODE" }
}

$Version = $env:SCENEPATH_VERSION
if (-not $Version) {
  $inPkg = $false
  foreach ($line in Get-Content (Join-Path $Root 'Cargo.toml')) {
    if ($line -match '^\s*\[') { $inPkg = ($line.Trim() -eq '[workspace.package]'); continue }
    if ($inPkg -and $line -match '^\s*version\s*=\s*"([^"]+)"') { $Version = $Matches[1]; break }
  }
}
if (-not $Version) { throw 'could not read [workspace.package] version from Cargo.toml' }

$BaseVer = (($Version -split '-')[0]).Split('.')
while ($BaseVer.Count -lt 4) { $BaseVer += '0' }
$ViVersion = ($BaseVer[0..3] -join '.')

$Target = switch ($Arch) {
  'x64'   { 'x86_64-pc-windows-msvc' }
  'arm64' { 'aarch64-pc-windows-msvc' }
}
$Dist = if ($env:DIST) { $env:DIST } else { Join-Path $Root 'dist\release' }
$TargetDir = if ($env:CARGO_TARGET_DIR) { $env:CARGO_TARGET_DIR } else { Join-Path $Root 'target' }
New-Item -ItemType Directory -Force -Path $Dist | Out-Null

Write-Output "Building Tervixa ScenePath $Version for Windows $Arch ($Target)..."

if (-not $SkipBuild) {
  $env:FILMCRAFT_BUILD_CHANNEL = 'stable'
  $env:FILMCRAFT_REQUIRE_WINRES = '1'
  $flagVar = 'CARGO_TARGET_' + ($Target.ToUpper() -replace '-', '_') + '_RUSTFLAGS'
  [Environment]::SetEnvironmentVariable($flagVar, '-C target-feature=+crt-static')

  $FeatureArgs = @()
  if ($WithOnlineModels) {
    $FeatureArgs = @('--features', 'scenepath/whisper,scenepath/neural-voices,scenepath-cli/whisper')
  }
  Invoke-Native "cargo build ($Target)" {
    cargo build --locked --release -p scenepath -p scenepath-cli --target $Target @FeatureArgs
  }
}

$Bin = Join-Path $TargetDir "$Target\release"

# 1. Verify PE headers: Machine = 0x8664 (x64) / 0xAA64 (arm64); Subsystem 2 = Windows GUI, 3 = Console
function Get-PeHeader([string] $Path) {
  $bytes = [System.IO.File]::ReadAllBytes($Path)
  $pe = [BitConverter]::ToInt32($bytes, 0x3C)
  return @{
    Machine   = [BitConverter]::ToUInt16($bytes, $pe + 4)
    Subsystem = [BitConverter]::ToUInt16($bytes, $pe + 0x5C)
  }
}
$Machine = switch ($Arch) { 'x64' { 0x8664 } 'arm64' { 0xAA64 } }
foreach ($check in @(@('scenepath.exe', 2), @('scenepath-cli.exe', 3))) {
  $exePath = Join-Path $Bin $check[0]
  if (-not (Test-Path $exePath)) { throw "Missing compiled binary: $exePath" }
  $h = Get-PeHeader $exePath
  if ($h.Machine -ne $Machine) {
    throw "$($check[0]) machine 0x$('{0:X}' -f $h.Machine) != expected 0x$('{0:X}' -f $Machine)"
  }
  if ($h.Subsystem -ne $check[1]) {
    throw "$($check[0]) PE subsystem $($h.Subsystem) != expected $($check[1])"
  }
  Write-Output "Verified $($check[0]): $Arch PE header ok (Subsystem=$($h.Subsystem))"
}

$prodName = (Get-Item -LiteralPath (Join-Path $Bin 'scenepath.exe')).VersionInfo.ProductName
Write-Output "Embedded PE ProductName: '$prodName'"
if ($prodName -ne 'Tervixa ScenePath') {
  throw "Unexpected PE ProductName '$prodName' (expected 'Tervixa ScenePath')"
}

# 2. Stage binaries, icons, attribution, and font licenses
$Stage = Join-Path $TargetDir "windows-package\$Arch"
Remove-Item -Recurse -Force $Stage -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $Stage | Out-Null

Copy-Item (Join-Path $Bin 'scenepath.exe'), (Join-Path $Bin 'scenepath-cli.exe') $Stage
Copy-Item -LiteralPath (Join-Path $Root 'assets\app-icon\scenepath.ico') -Destination $Stage
foreach ($doc in @('NOTICE', 'NOTICE-UPSTREAM', 'THIRD_PARTY_LICENSES.md', 'LICENSE-MIT', 'LICENSE-APACHE', 'ATTRIBUTION.md', 'README.md')) {
  Copy-Item -LiteralPath (Join-Path $Root $doc) -Destination $Stage
}

Copy-Item -LiteralPath (Join-Path $Root 'licenses') -Destination (Join-Path $Stage 'licenses') -Recurse

$FontLicDir = Join-Path $Stage 'font-licences'
New-Item -ItemType Directory -Force -Path $FontLicDir | Out-Null
foreach ($bundledOfl in Get-ChildItem -Path (Join-Path $Root 'assets\fonts\OFL-*.txt') -File) {
  Copy-Item -LiteralPath $bundledOfl.FullName -Destination $FontLicDir
}
if ($env:CRAFT_FONTS_DIR -and (Test-Path $env:CRAFT_FONTS_DIR)) {
  foreach ($ofl in Get-ChildItem -Path (Join-Path $env:CRAFT_FONTS_DIR 'fonts\*\OFL.txt') -File -ErrorAction SilentlyContinue) {
    Copy-Item -LiteralPath $ofl.FullName -Destination (Join-Path $FontLicDir "OFL-$($ofl.Directory.Name).txt")
  }
}

# 3. Build Windows Installer setup.exe via NSIS (makensis.exe)
$Makensis = @(
  'C:\Program Files (x86)\NSIS\makensis.exe',
  'C:\Program Files\NSIS\makensis.exe'
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $Makensis) {
  $cmd = Get-Command makensis -ErrorAction SilentlyContinue
  if ($cmd) { $Makensis = $cmd.Source }
}
if (-not $Makensis) {
  Write-Output "NSIS not on default path; installing via Chocolatey..."
  Invoke-Native "choco install nsis" { choco install nsis -y --no-progress }
  $Makensis = 'C:\Program Files (x86)\NSIS\makensis.exe'
}

$SetupExe = Join-Path $Dist "Tervixa-ScenePath-Setup.exe"
$SetupAlias = Join-Path $Dist "setup.exe"
$IconPath = Join-Path $Root "assets\app-icon\scenepath.ico"
$NsiScript = Join-Path $PSScriptRoot "installer.nsi"

Invoke-Native "makensis ($SetupExe)" {
  & $Makensis `
    "/DAPP_VERSION=$Version" `
    "/DVI_VERSION=$ViVersion" `
    "/DSTAGE_DIR=$Stage" `
    "/DICON_FILE=$IconPath" `
    "/DOUT_FILE=$SetupExe" `
    $NsiScript
}
Copy-Item -LiteralPath $SetupExe -Destination $SetupAlias -Force

# 4. Build Portable ZIP bundle alongside setup.exe
$PortableDir = Join-Path $TargetDir "windows-package\Tervixa-ScenePath-$Version-windows-$Arch-portable"
Remove-Item -Recurse -Force $PortableDir -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $PortableDir | Out-Null
Copy-Item (Join-Path $Stage '*') -Destination $PortableDir -Recurse
Set-Content -Encoding ascii -Path (Join-Path $PortableDir 'portable.txt') -Value @(
  'Tervixa ScenePath portable mode: preferences, presets, logs, and crash recovery are kept in .\data',
  'next to scenepath.exe. Delete portable.txt to store settings in %APPDATA%\Tervixa\ScenePath.'
)
$PortableZip = Join-Path $Dist "Tervixa-ScenePath-Windows-$Arch-Portable.zip"
Remove-Item -Force $PortableZip -ErrorAction SilentlyContinue
Compress-Archive -Path "$PortableDir\*" -DestinationPath $PortableZip

# 5. Functional Smoke Test & Real Silent Installer Verification on Windows!
$HostArch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLowerInvariant()
if ($Arch -ne 'arm64' -or $HostArch -eq 'arm64') {
  Invoke-Native 'scenepath-cli --version' { & (Join-Path $Stage 'scenepath-cli.exe') --version }

  $SmokeDir = Join-Path $env:SystemDrive "scenepath-verify-$([Guid]::NewGuid().ToString('N').Substring(0,8))"
  Write-Output "==> Testing silent installation of Tervixa-ScenePath-Setup.exe into $SmokeDir"
  $proc = Start-Process -FilePath $SetupExe -ArgumentList @('/S', "/D=$SmokeDir") -Wait -PassThru
  if ($proc.ExitCode -ne 0) { throw "Silent setup.exe install exited with $($proc.ExitCode)" }

  foreach ($expectedFile in @('scenepath.exe', 'scenepath-cli.exe', 'scenepath.ico', 'NOTICE', 'THIRD_PARTY_LICENSES.md', 'Uninstall.exe')) {
    $installedPath = Join-Path $SmokeDir $expectedFile
    if (-not (Test-Path $installedPath)) {
      throw "Installer verification failed: expected file missing after setup.exe /S: $installedPath"
    }
  }
  Invoke-Native 'Installed scenepath-cli.exe --version' { & (Join-Path $SmokeDir 'scenepath-cli.exe') --version }
  Invoke-Native 'Installed scenepath-cli.exe commands count' {
    $cmds = & (Join-Path $SmokeDir 'scenepath-cli.exe') commands
    Write-Output "Registered engine commands in installed binary: $($cmds.Count)"
    if ($cmds.Count -lt 100) { throw "Expected 100+ engine commands, got $($cmds.Count)" }
  }

  # Create a real engine project beside the executable; no user's media/profile is accessed.
  $UserProject = Join-Path $SmokeDir 'retain-user-project.spproj'
  Invoke-Native 'Save installed CLI acceptance project' {
    & (Join-Path $SmokeDir 'scenepath-cli.exe') --demo exec file.newBin 'name=Installer Preservation' --save-as $UserProject
  }
  $UserProjectHash = (Get-FileHash -LiteralPath $UserProject -Algorithm SHA256).Hash

  # Same-version repair/reinstall acceptance. This is not a cross-version migration test.
  $repair = Start-Process -FilePath $SetupExe -ArgumentList @('/S', "/D=$SmokeDir") -Wait -PassThru
  if ($repair.ExitCode -ne 0) { throw "Reinstall failed: $($repair.ExitCode)" }
  if ((Get-FileHash -LiteralPath $UserProject -Algorithm SHA256).Hash -ne $UserProjectHash) {
    throw 'Reinstall modified a user-created project'
  }
  Invoke-Native 'Reinstalled CLI version' { & (Join-Path $SmokeDir 'scenepath-cli.exe') --version }
  Invoke-Native 'Reopen project after reinstall' {
    $project = & (Join-Path $SmokeDir 'scenepath-cli.exe') --project $UserProject inspect project
    if ($LASTEXITCODE -ne 0 -or -not ($project -match 'Installer Preservation')) {
      throw 'Reinstalled editor could not reopen the preserved project'
    }
  }

  # Clean up silent install test via uninstaller
  $uninst = Start-Process -FilePath (Join-Path $SmokeDir 'Uninstall.exe') -ArgumentList @('/S', "_?=$SmokeDir") -Wait -PassThru
  if ($uninst.ExitCode -ne 0) { throw "Silent Uninstall.exe exited with $($uninst.ExitCode)" }
  if (-not (Test-Path -LiteralPath $UserProject) -or
      (Get-FileHash -LiteralPath $UserProject -Algorithm SHA256).Hash -ne $UserProjectHash) {
    throw 'Uninstall removed or modified a user-created project beside the application'
  }
  # NSIS may leave its own executable behind with _?= (no copied self-deleting uninstaller).
  # Do not hide leftover application files by recursively deleting the smoke-test directory.
  $Remaining = @(Get-ChildItem -LiteralPath $SmokeDir -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -ne (Join-Path $SmokeDir 'Uninstall.exe') -and $_.FullName -ne $UserProject })
  if ($Remaining.Count -gt 0) { throw "Uninstall left application files: $($Remaining.FullName -join ', ')" }
  Remove-Item -LiteralPath $UserProject -ErrorAction Stop
  Remove-Item -LiteralPath (Join-Path $SmokeDir 'Uninstall.exe') -Force -ErrorAction SilentlyContinue
  if (Test-Path $SmokeDir) { Remove-Item -LiteralPath $SmokeDir -Recurse -ErrorAction Stop }
  Write-Output "Silent install, installed CLI smoke check and application-file removal passed (not a GUI/upgrade test)."
}

# 6. Write SHA256SUMS.txt
$SumsFile = Join-Path $Dist "SHA256SUMS.txt"
$HashLines = @()
foreach ($artifact in @($SetupExe, $SetupAlias, $PortableZip)) {
  $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $artifact).Hash.ToLowerInvariant()
  $name = Split-Path -Leaf $artifact
  $HashLines += "$hash  $name"
}
Set-Content -Encoding ascii -Path $SumsFile -Value $HashLines

Get-ChildItem $Dist | Format-Table Name, Length -AutoSize
