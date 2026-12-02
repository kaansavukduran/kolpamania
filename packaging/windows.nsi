Unicode true
!include "MUI2.nsh"

Name "Kolpamania"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\Kolpamania"
InstallDirRegKey HKCU "Software\Kolpamania" "InstallLocation"
RequestExecutionLevel user
SetCompressor /SOLID lzma

!define MUI_ICON "${ICON}"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Turkish"

Section "Kolpamania"
    SetShellVarContext current
    SetOutPath "$INSTDIR"
    File "${SOURCE}/Kolpamania.exe"
    File "${SOURCE}/Kolpamania.pck"
    File "${SOURCE}/Kolpamania.ico"
    File "${SOURCE}/LICENSE"
    File "${SOURCE}/THIRD-PARTY.txt"
    CreateDirectory "$SMPROGRAMS\Kolpamania"
    CreateShortcut "$SMPROGRAMS\Kolpamania\Kolpamania.lnk" "$INSTDIR\Kolpamania.exe" "" "$INSTDIR\Kolpamania.ico"
    WriteUninstaller "$INSTDIR\Uninstall.exe"
    WriteRegStr HKCU "Software\Kolpamania" "InstallLocation" "$INSTDIR"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Kolpamania" "DisplayName" "Kolpamania"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Kolpamania" "DisplayVersion" "${VERSION}"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Kolpamania" "DisplayIcon" '"$INSTDIR\Kolpamania.ico"'
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Kolpamania" "UninstallString" '"$INSTDIR\Uninstall.exe"'
    WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Kolpamania" "NoModify" 1
    WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Kolpamania" "NoRepair" 1
SectionEnd

Section "Uninstall"
    SetShellVarContext current
    Delete "$SMPROGRAMS\Kolpamania\Kolpamania.lnk"
    RMDir "$SMPROGRAMS\Kolpamania"
    Delete "$INSTDIR\Kolpamania.exe"
    Delete "$INSTDIR\Kolpamania.pck"
    Delete "$INSTDIR\Kolpamania.ico"
    Delete "$INSTDIR\LICENSE"
    Delete "$INSTDIR\THIRD-PARTY.txt"
    Delete "$INSTDIR\Uninstall.exe"
    RMDir "$INSTDIR"
    DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Kolpamania"
    DeleteRegKey HKCU "Software\Kolpamania"
SectionEnd
