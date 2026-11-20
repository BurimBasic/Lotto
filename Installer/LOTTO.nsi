; -*- coding: utf-8 -*-
Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"
!include "x64.nsh"

!ifndef PAYLOAD_DIR
  !error "PAYLOAD_DIR must point to a complete Windows game build."
!endif
!ifndef OUTPUT_FILE
  !error "OUTPUT_FILE must point to the Setup executable."
!endif
!ifndef UNINSTALL_MANIFEST
  !error "UNINSTALL_MANIFEST must point to the generated list of installed files."
!endif
!ifndef APP_VERSION
  !define APP_VERSION "0.1.0"
!endif

Name "LOTTO — Лото в уме"
OutFile "${OUTPUT_FILE}"
InstallDir "$LOCALAPPDATA\Programs\LOTTO"
InstallDirRegKey HKCU "Software\BurimBasic\LOTTO" "InstallLocation"
RequestExecutionLevel user
ManifestDPIAware true
SetCompressor /SOLID lzma
SetCompressorDictSize 32
CRCCheck on
ShowInstDetails show
ShowUninstDetails show
VIProductVersion "0.1.0.0"
VIAddVersionKey /LANG=1049 "ProductName" "LOTTO — Лото в уме"
VIAddVersionKey /LANG=1049 "CompanyName" "BurimBasic"
VIAddVersionKey /LANG=1049 "FileDescription" "Установка LOTTO — Лото в уме"
VIAddVersionKey /LANG=1049 "FileVersion" "${APP_VERSION}"
VIAddVersionKey /LANG=1049 "ProductVersion" "${APP_VERSION}"
VIAddVersionKey /LANG=1049 "LegalCopyright" "BurimBasic"

Var TestMode
Var AppKey
Var UninstallKey
Var StartMenuDir
Var DesktopDir

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "LOTTO$\r$\nЛото в уме"
!define MUI_WELCOMEPAGE_TEXT "Математическое лото за столом на четверых.$\r$\n$\r$\nТренировка с соперниками и игра по локальной сети. Все файлы игры уже включены в установщик — подключение к интернету не требуется.$\r$\n$\r$\nИгра устанавливается только для текущего пользователя.$\r$\n$\r$\nНажмите «Далее», чтобы продолжить."
!define MUI_FINISHPAGE_TITLE "LOTTO установлено"
!define MUI_FINISHPAGE_TEXT "Игра готова к запуску. Ярлыки находятся в меню «Пуск» и, если выбран соответствующий пункт, на рабочем столе.$\r$\n$\r$\nУдалить игру можно через список установленных приложений Windows."
!define MUI_FINISHPAGE_RUN "$INSTDIR\VelvetLoto.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Запустить LOTTO"
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!define MUI_FINISHPAGE_LINK "Страница игры и обновления"
!define MUI_FINISHPAGE_LINK_LOCATION "https://github.com/BurimBasic/Lotto"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Russian"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "Для игры требуется 64-разрядная Windows."
    SetErrorLevel 2
    Quit
  ${EndIf}
  SetShellVarContext current
  SetRegView 64
  StrCpy $TestMode "0"
  ${GetParameters} $R0
  ClearErrors
  ${GetOptions} $R0 "/TESTMODE" $R1
  ${IfNot} ${Errors}
    StrCpy $TestMode "1"
  ${EndIf}
  StrCpy $AppKey "Software\BurimBasic\LOTTO"
  StrCpy $UninstallKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\LOTTO"
  ${If} $TestMode == "1"
    StrCpy $AppKey "Software\BurimBasic\LOTTO-InstallerTest"
    StrCpy $UninstallKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\LOTTO-InstallerTest"
  ${EndIf}
FunctionEnd

Section "LOTTO и ярлыки в меню «Пуск»" SecGame
  SectionIn RO
  SetOutPath "$INSTDIR"
  SetOverwrite on
  File /r "${PAYLOAD_DIR}\*"
  WriteINIStr "$INSTDIR\lotto-install.ini" "Setup" "ProductId" "BurimBasic.LOTTO"
  WriteINIStr "$INSTDIR\lotto-install.ini" "Setup" "TestMode" "$TestMode"
  WriteINIStr "$INSTDIR\lotto-install.ini" "Setup" "Version" "${APP_VERSION}"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "$AppKey" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "$UninstallKey" "DisplayName" "LOTTO — Лото в уме"
  WriteRegStr HKCU "$UninstallKey" "DisplayVersion" "${APP_VERSION}"
  WriteRegStr HKCU "$UninstallKey" "Publisher" "BurimBasic"
  WriteRegStr HKCU "$UninstallKey" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "$UninstallKey" "DisplayIcon" "$INSTDIR\VelvetLoto.exe,0"
  WriteRegStr HKCU "$UninstallKey" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  WriteRegStr HKCU "$UninstallKey" "QuietUninstallString" '$\"$INSTDIR\Uninstall.exe$\" /S'
  WriteRegStr HKCU "$UninstallKey" "URLInfoAbout" "https://github.com/BurimBasic/Lotto"
  WriteRegDWORD HKCU "$UninstallKey" "NoModify" 1
  WriteRegDWORD HKCU "$UninstallKey" "NoRepair" 1
  !ifdef PAYLOAD_SIZE_KB
    WriteRegDWORD HKCU "$UninstallKey" "EstimatedSize" ${PAYLOAD_SIZE_KB}
  !endif
  StrCpy $StartMenuDir "$SMPROGRAMS\LOTTO"
  StrCpy $DesktopDir "$DESKTOP"
  ${If} $TestMode == "1"
    StrCpy $StartMenuDir "$INSTDIR\TestLinks\StartMenu\LOTTO"
    StrCpy $DesktopDir "$INSTDIR\TestLinks\Desktop"
    CreateDirectory "$DesktopDir"
  ${EndIf}
  CreateDirectory "$StartMenuDir"
  CreateShortCut "$StartMenuDir\LOTTO.lnk" "$INSTDIR\VelvetLoto.exe" "" "$INSTDIR\VelvetLoto.exe" 0
  CreateShortCut "$StartMenuDir\Удалить LOTTO.lnk" "$INSTDIR\Uninstall.exe"
SectionEnd

Section "Создать ярлык на рабочем столе" SecDesktop
  CreateShortCut "$DesktopDir\LOTTO.lnk" "$INSTDIR\VelvetLoto.exe" "" "$INSTDIR\VelvetLoto.exe" 0
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecGame} "Все файлы игры, русский интерфейс, меню «Пуск» и удаление через настройки Windows."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesktop} "Ярлык LOTTO на рабочем столе текущего пользователя."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Function un.onInit
  SetShellVarContext current
  SetRegView 64
  ReadINIStr $R0 "$INSTDIR\lotto-install.ini" "Setup" "ProductId"
  ${If} $R0 != "BurimBasic.LOTTO"
    MessageBox MB_OK|MB_ICONSTOP "Не найдены сведения об установленной игре. Повторите установку LOTTO в эту папку и затем запустите удаление."
    SetErrorLevel 3
    Abort
  ${EndIf}
  ReadINIStr $TestMode "$INSTDIR\lotto-install.ini" "Setup" "TestMode"
  StrCpy $AppKey "Software\BurimBasic\LOTTO"
  StrCpy $UninstallKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\LOTTO"
  StrCpy $StartMenuDir "$SMPROGRAMS\LOTTO"
  StrCpy $DesktopDir "$DESKTOP"
  ${If} $TestMode == "1"
    StrCpy $AppKey "Software\BurimBasic\LOTTO-InstallerTest"
    StrCpy $UninstallKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\LOTTO-InstallerTest"
    StrCpy $StartMenuDir "$INSTDIR\TestLinks\StartMenu\LOTTO"
    StrCpy $DesktopDir "$INSTDIR\TestLinks\Desktop"
  ${EndIf}
FunctionEnd

Section "Uninstall"
  ; Delete only files included by this installer; preserve unrelated files.
  !include "${UNINSTALL_MANIFEST}"
  Delete "$StartMenuDir\LOTTO.lnk"
  Delete "$StartMenuDir\Удалить LOTTO.lnk"
  RMDir "$StartMenuDir"
  Delete "$DesktopDir\LOTTO.lnk"
  ${If} $TestMode == "1"
    RMDir "$DesktopDir"
    RMDir "$INSTDIR\TestLinks\StartMenu"
    RMDir "$INSTDIR\TestLinks"
  ${EndIf}
  DeleteRegKey HKCU "$UninstallKey"
  DeleteRegKey HKCU "$AppKey"
  Delete "$INSTDIR\lotto-install.ini"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
