; Tervixa ScenePath — Native Windows Setup Installer (NSIS 3 Unicode)
; Builds Tervixa-ScenePath-Setup.exe (standalone Windows setup.exe installer)
Unicode True

!ifndef APP_VERSION
  !define APP_VERSION "0.21.0"
!endif
!ifndef VI_VERSION
  !define VI_VERSION "0.21.0.0"
!endif
!ifndef STAGE_DIR
  !define STAGE_DIR "..\..\target\windows-package\x64"
!endif
!ifndef ICON_FILE
  !define ICON_FILE "..\..\assets\app-icon\scenepath.ico"
!endif
!ifndef OUT_FILE
  !define OUT_FILE "..\..\dist\release\Tervixa-ScenePath-Setup.exe"
!endif

!define PRODUCT_NAME "Tervixa ScenePath"
!define SHORT_NAME "ScenePath"
!define PUBLISHER "Tervixa Forge (Tervixa Corp)"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\TervixaScenePath"

Name "${PRODUCT_NAME} ${APP_VERSION}"
OutFile "${OUT_FILE}"
InstallDir "$LOCALAPPDATA\Programs\Tervixa\ScenePath"
InstallDirRegKey HKCU "Software\Tervixa\ScenePath" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma
ShowInstDetails show
ShowUninstDetails show

VIProductVersion "${VI_VERSION}"
VIFileVersion "${VI_VERSION}"
VIAddVersionKey "ProductName" "${PRODUCT_NAME}"
VIAddVersionKey "CompanyName" "${PUBLISHER}"
VIAddVersionKey "FileDescription" "${PRODUCT_NAME} Setup — Every scene has a story."
VIAddVersionKey "FileVersion" "${APP_VERSION}"
VIAddVersionKey "ProductVersion" "${APP_VERSION}"
VIAddVersionKey "LegalCopyright" "Tervixa Forge (Tervixa Corp). Portions MIT OR Apache-2.0."
VIAddVersionKey "OriginalFilename" "Tervixa-ScenePath-Setup.exe"

!include "MUI2.nsh"

!define MUI_ABORTWARNING
!define MUI_ICON "${ICON_FILE}"
!define MUI_UNICON "${ICON_FILE}"
!define MUI_WELCOMEPAGE_TITLE "Welcome to ${PRODUCT_NAME} Setup"
!define MUI_WELCOMEPAGE_TEXT "Every scene has a story.$\r$\n$\r$\nThis wizard will install ${PRODUCT_NAME} (${APP_VERSION}) — a 100% native Rust non-linear video editor by ${PUBLISHER} — on your computer.$\r$\n$\r$\nExperimental unsigned build. Back up important projects. Codec and graphics support depend on your system."

!insertmacro MUI_PAGE_WELCOME
!define MUI_LICENSEPAGE_CHECKBOX
!insertmacro MUI_PAGE_LICENSE "${STAGE_DIR}\NOTICE"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\scenepath.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Launch ${PRODUCT_NAME}"
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

; Historical Inno builds have a different uninstall owner. Do not create two uninstallers
; for the same product or silently adopt files owned by the other installer.
Function .onInit
  ReadRegStr $0 HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\{7F25054E-42E6-4D8A-A3A7-54A47C71E3E0}_is1" "UninstallString"
  StrCmp $0 "" no_legacy_inno
  MessageBox MB_OK|MB_ICONSTOP "An older Inno experimental ScenePath installation was found. Back up projects and settings, then uninstall that build before running this installer." /SD IDOK
  SetErrorLevel 2
  Abort
no_legacy_inno:
FunctionEnd

Section "Tervixa ScenePath (Required)" SecMain
  SectionIn RO
  SetOutPath "$INSTDIR"

  File "${STAGE_DIR}\scenepath.exe"
  File "${STAGE_DIR}\scenepath-cli.exe"
  File "${STAGE_DIR}\scenepath.ico"
  File "${STAGE_DIR}\NOTICE"
  File "${STAGE_DIR}\NOTICE-UPSTREAM"
  File "${STAGE_DIR}\THIRD_PARTY_LICENSES.md"
  File "${STAGE_DIR}\LICENSE-MIT"
  File "${STAGE_DIR}\LICENSE-APACHE"
  File "${STAGE_DIR}\README.md"
  File "${STAGE_DIR}\ATTRIBUTION.md"

  SetOutPath "$INSTDIR\licenses"
  File "${STAGE_DIR}\licenses\same-file-MIT.txt"

  SetOutPath "$INSTDIR\font-licences"
  File /nonfatal "${STAGE_DIR}\font-licences\*.*"
  SetOutPath "$INSTDIR"

  ; Persist install folder
  WriteRegStr HKCU "Software\Tervixa\ScenePath" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "Software\Tervixa\ScenePath" "Version" "${APP_VERSION}"

  ; Create Uninstaller
  WriteUninstaller "$INSTDIR\Uninstall.exe"

  ; Register in Windows Installed Apps / Add or Remove Programs
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${PRODUCT_NAME}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${APP_VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "${PUBLISHER}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\scenepath.exe,0"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" "$\"$INSTDIR\Uninstall.exe$\""
  WriteRegStr HKCU "${UNINSTALL_KEY}" "QuietUninstallString" "$\"$INSTDIR\Uninstall.exe$\" /S"
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1

  ; Associate .spproj project files with Tervixa ScenePath (per-user HKCU\Software\Classes)
  ; Offer Open With without replacing another editor's chosen default.
  ReadRegStr $0 HKCU "Software\Classes\.spproj" ""
  StrCmp $0 "" 0 +2
    WriteRegStr HKCU "Software\Classes\.spproj" "" "Tervixa.ScenePath.Project"
  WriteRegStr HKCU "Software\Classes\.spproj\OpenWithProgids" "Tervixa.ScenePath.Project" ""
  WriteRegStr HKCU "Software\Classes\Tervixa.ScenePath.Project" "" "Tervixa ScenePath Project"
  WriteRegStr HKCU "Software\Classes\Tervixa.ScenePath.Project\DefaultIcon" "" "$\"$INSTDIR\scenepath.ico$\""
  WriteRegStr HKCU "Software\Classes\Tervixa.ScenePath.Project\shell\open\command" "" "$\"$INSTDIR\scenepath.exe$\" $\"%1$\""

  ; Start Menu & Desktop shortcuts
  CreateDirectory "$SMPROGRAMS\${PRODUCT_NAME}"
  CreateShortcut "$SMPROGRAMS\${PRODUCT_NAME}\${PRODUCT_NAME}.lnk" "$INSTDIR\scenepath.exe" "" "$INSTDIR\scenepath.exe" 0
  CreateShortcut "$SMPROGRAMS\${PRODUCT_NAME}\Uninstall ${PRODUCT_NAME}.lnk" "$INSTDIR\Uninstall.exe" "" "$INSTDIR\Uninstall.exe" 0
  CreateShortcut "$DESKTOP\${PRODUCT_NAME}.lnk" "$INSTDIR\scenepath.exe" "" "$INSTDIR\scenepath.exe" 0
SectionEnd

Section "Uninstall"
  Delete "$DESKTOP\${PRODUCT_NAME}.lnk"
  Delete "$SMPROGRAMS\${PRODUCT_NAME}\${PRODUCT_NAME}.lnk"
  Delete "$SMPROGRAMS\${PRODUCT_NAME}\Uninstall ${PRODUCT_NAME}.lnk"
  RMDir "$SMPROGRAMS\${PRODUCT_NAME}"

  ; Only remove registration still owned by this installation. Never recursively delete the
  ; extension key: it may hold another application's default, Open With entries or metadata.
  ReadRegStr $0 HKCU "Software\Classes\Tervixa.ScenePath.Project\shell\open\command" ""
  StrCmp $0 '$\"$INSTDIR\scenepath.exe$\" $\"%1$\"' 0 registration_done
  DeleteRegValue HKCU "Software\Classes\.spproj\OpenWithProgids" "Tervixa.ScenePath.Project"
  DeleteRegKey /ifempty HKCU "Software\Classes\.spproj\OpenWithProgids"
  ReadRegStr $0 HKCU "Software\Classes\.spproj" ""
  StrCmp $0 "Tervixa.ScenePath.Project" 0 +2
    DeleteRegValue HKCU "Software\Classes\.spproj" ""
  DeleteRegKey /ifempty HKCU "Software\Classes\.spproj"
  DeleteRegKey HKCU "Software\Classes\Tervixa.ScenePath.Project"
registration_done:
  ReadRegStr $0 HKCU "Software\Tervixa\ScenePath" "InstallDir"
  StrCmp $0 $INSTDIR 0 product_registration_done
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  DeleteRegKey HKCU "Software\Tervixa\ScenePath"
product_registration_done:

  Delete "$INSTDIR\licenses\same-file-MIT.txt"
  RMDir "$INSTDIR\licenses"
  Delete "$INSTDIR\font-licences\*.*"
  RMDir "$INSTDIR\font-licences"
  Delete "$INSTDIR\scenepath.exe"
  Delete "$INSTDIR\scenepath-cli.exe"
  Delete "$INSTDIR\scenepath.ico"
  Delete "$INSTDIR\NOTICE"
  Delete "$INSTDIR\NOTICE-UPSTREAM"
  Delete "$INSTDIR\THIRD_PARTY_LICENSES.md"
  Delete "$INSTDIR\LICENSE-MIT"
  Delete "$INSTDIR\LICENSE-APACHE"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\ATTRIBUTION.md"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
