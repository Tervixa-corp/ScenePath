; Experimental, per-user installer. No release/signing is performed by this script.
#define AppName "Tervixa ScenePath (Experimental)"
#ifndef AppVersion
  #error AppVersion must be supplied from Cargo.toml workspace.package.version
#endif
[Setup]
AppId={{7F25054E-42E6-4D8A-A3A7-54A47C71E3E0}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Tervixa Forge
DefaultDirName={localappdata}\Programs\ScenePath
DefaultGroupName=ScenePath
PrivilegesRequired=lowest
OutputDir=output
OutputBaseFilename=setup
Compression=lzma2
SolidCompression=yes
SetupIconFile=..\..\assets\app-icon\scenepath.ico
UninstallDisplayIcon={app}\scenepath.exe
[Files]
Source: "..\..\target\release\scenepath.exe"; DestDir: "{app}"; DestName: "scenepath.exe"; Flags: ignoreversion
Source: "..\..\NOTICE-UPSTREAM"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "..\..\THIRD_PARTY_LICENSES.md"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "..\..\NOTICE"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "..\..\LICENSE-MIT"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "..\..\LICENSE-APACHE"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "..\..\ATTRIBUTION.md"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "..\..\assets\fonts\OFL-*.txt"; DestDir: "{app}\licenses"; Flags: ignoreversion
Source: "..\..\licenses\same-file-MIT.txt"; DestDir: "{app}\licenses"; Flags: ignoreversion
[Icons]
Name: "{group}\ScenePath (Experimental)"; Filename: "{app}\scenepath.exe"
[Run]
Filename: "{app}\scenepath.exe"; Description: "Launch ScenePath (experimental)"; Flags: nowait postinstall skipifsilent
