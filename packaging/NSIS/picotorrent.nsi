# PicoTorrent installer (NSIS 3, Modern UI 2).
# Build: makensis -DVERSION=0.26.5 -DSRC=<folder with the release files> -DOUT=<setup.exe> picotorrent.nsi
# (packaging/NSIS/build.sh wraps this.) Silent install: setup.exe /S [/D=C:\path]; uninstall: uninstall.exe /S

Unicode true
SetCompressor /SOLID lzma
ManifestDPIAware true

!ifndef VERSION
  !error "pass -DVERSION=x.y.z"
!endif
!ifndef SRC
  !error "pass -DSRC=<folder with PicoTorrent.exe>"
!endif
!ifndef OUT
  !define OUT "picotorrent-${VERSION}-x64-setup.exe"
!endif

!define NAME      "PicoTorrent"
!define EXE       "PicoTorrent.exe"
!define REGKEY    "Software\PicoTorrent"
!define UNINSTKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\PicoTorrent"
!define ICON      "..\..\res\app.ico"

Name "${NAME}"
OutFile "${OUT}"
InstallDir "$PROGRAMFILES64\${NAME}"
InstallDirRegKey HKLM "${REGKEY}" "InstallDirectory"
RequestExecutionLevel admin
BrandingText "${NAME} ${VERSION}"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${NAME}"
VIAddVersionKey "FileDescription" "${NAME} installer"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "PicoTorrent contributors"

!include "MUI2.nsh"
!include "x64.nsh"
!include "FileFunc.nsh"

!define MUI_ICON "${ICON}"
!define MUI_UNICON "${ICON}"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXE}"
!define MUI_FINISHPAGE_RUN_NOTCHECKED

!insertmacro MUI_PAGE_LICENSE "${SRC}\LICENSE"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

; A running copy locks PicoTorrent.exe. Silent runs close it (WM_CLOSE, so it saves its state); interactive
; runs ask the user to close it.
!macro CheckRunningFn PFX
Function ${PFX}CheckRunning
  FindWindow $0 "wxWindowNR" "PicoTorrent"
  ${If} $0 == 0
    Return
  ${EndIf}
  ${If} ${Silent}
    SendMessage $0 ${WM_CLOSE} 0 0
    Sleep 4000
    FindWindow $0 "wxWindowNR" "PicoTorrent"
    ${If} $0 != 0
      Abort
    ${EndIf}
    Return
  ${EndIf}
  retry:
  MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "${NAME} is running. Close it, then click Retry." IDRETRY check
  Abort
  check:
  FindWindow $0 "wxWindowNR" "PicoTorrent"
  ${If} $0 != 0
    Goto retry
  ${EndIf}
FunctionEnd
!macroend
!insertmacro CheckRunningFn ""
!insertmacro CheckRunningFn "un."

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "${NAME} needs a 64-bit version of Windows."
    Abort
  ${EndIf}
  SetRegView 64
  Call CheckRunning
FunctionEnd

Function un.onInit
  SetRegView 64
  Call un.CheckRunning
FunctionEnd

Section "${NAME} (required)" SecMain
  SectionIn RO
  SetShellVarContext all
  SetOutPath "$INSTDIR"
  File "${SRC}\${EXE}"
  File "${SRC}\coredb.sqlite"
  File "${SRC}\LICENSE"
  File /nonfatal "${SRC}\crashpad_handler.exe"
  File /nonfatal "${SRC}\Plugin_Updater.dll"
  WriteUninstaller "$INSTDIR\uninstall.exe"

  ; the app reads this key to know it is installed (data then lives in %LOCALAPPDATA%\PicoTorrent)
  WriteRegStr HKLM "${REGKEY}" "InstallDirectory" "$INSTDIR"

  ; shortcuts
  CreateShortcut "$SMPROGRAMS\${NAME}.lnk" "$INSTDIR\${EXE}"

  ; .torrent files and magnet links
  WriteRegStr HKLM "Software\Classes\.torrent" "" "PicoTorrent"
  WriteRegStr HKLM "Software\Classes\.torrent" "Content Type" "application/x-bittorrent"
  WriteRegStr HKLM "Software\Classes\.torrent\OpenWithProgIds" "PicoTorrent" ""
  WriteRegStr HKLM "Software\Classes\PicoTorrent" "" "PicoTorrent BitTorrent file"
  WriteRegStr HKLM "Software\Classes\PicoTorrent\DefaultIcon" "" "$INSTDIR\${EXE},1"
  WriteRegStr HKLM "Software\Classes\PicoTorrent\shell\open\command" "" '"$INSTDIR\${EXE}" "%1"'
  WriteRegStr HKLM "Software\Classes\magnet" "" "URL:BitTorrent magnet link"
  WriteRegStr HKLM "Software\Classes\magnet" "Content Type" "application/x-magnet"
  WriteRegStr HKLM "Software\Classes\magnet" "URL Protocol" ""
  WriteRegStr HKLM "Software\Classes\magnet\OpenWithProgIds" "PicoTorrent" ""
  WriteRegStr HKLM "Software\Classes\magnet\shell\open\command" "" '"$INSTDIR\${EXE}" "%1"'
  WriteRegStr HKLM "Software\Classes\Applications\${EXE}\shell\open\command" "" '"$INSTDIR\${EXE}" "%1"'
  WriteRegStr HKLM "Software\Classes\Applications\${EXE}\SupportedTypes" ".torrent" ""
  System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, p 0, p 0)'

  ; Add/Remove Programs entry
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayName" "${NAME}"
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKLM "${UNINSTKEY}" "DisplayIcon" "$INSTDIR\${EXE}"
  WriteRegStr HKLM "${UNINSTKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${UNINSTKEY}" "Publisher" "PicoTorrent"
  WriteRegStr HKLM "${UNINSTKEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKLM "${UNINSTKEY}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNINSTKEY}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKLM "${UNINSTKEY}" "EstimatedSize" "$0"
SectionEnd

Section /o "Desktop shortcut" SecDesktop
  SetShellVarContext all
  CreateShortcut "$DESKTOP\${NAME}.lnk" "$INSTDIR\${EXE}"
SectionEnd

Section "Uninstall"
  SetShellVarContext all
  Delete "$INSTDIR\${EXE}"
  Delete "$INSTDIR\coredb.sqlite"
  Delete "$INSTDIR\LICENSE"
  Delete "$INSTDIR\crashpad_handler.exe"
  Delete "$INSTDIR\Plugin_Updater.dll"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"   ; only if empty: leftover plugins or user files stay

  Delete "$SMPROGRAMS\${NAME}.lnk"
  Delete "$DESKTOP\${NAME}.lnk"

  DeleteRegKey HKLM "Software\Classes\PicoTorrent"
  DeleteRegKey HKLM "Software\Classes\Applications\${EXE}"
  DeleteRegValue HKLM "Software\Classes\.torrent\OpenWithProgIds" "PicoTorrent"
  DeleteRegValue HKLM "Software\Classes\magnet\OpenWithProgIds" "PicoTorrent"
  ReadRegStr $0 HKLM "Software\Classes\.torrent" ""
  ${If} $0 == "PicoTorrent"
    DeleteRegValue HKLM "Software\Classes\.torrent" ""
  ${EndIf}
  ReadRegStr $0 HKLM "Software\Classes\.torrent" "Content Type"
  ${If} $0 == "application/x-bittorrent"
    DeleteRegValue HKLM "Software\Classes\.torrent" "Content Type"
  ${EndIf}
  DeleteRegKey /ifempty HKLM "Software\Classes\.torrent\OpenWithProgIds"
  DeleteRegKey /ifempty HKLM "Software\Classes\.torrent"
  DeleteRegKey /ifempty HKLM "Software\Classes\magnet\OpenWithProgIds"
  DeleteRegKey HKLM "Software\Classes\magnet"
  DeleteRegKey HKLM "${REGKEY}"
  DeleteRegKey HKLM "${UNINSTKEY}"
  System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, p 0, p 0)'
SectionEnd
