@echo off
setlocal EnableDelayedExpansion
title Windows Limpo - Interface e Segundo Plano

:: Verifica se esta rodando como Administrador
net session >nul 2>&1
if %errorlevel%==0 (
    set "IS_ADMIN=1"
) else (
    set "IS_ADMIN=0"
)

set "FEEDBACK="

:MENU
cls
call :CHECK_ALL

echo ============================================================================
echo          WINDOWS 11 LIMPO - INTERFACE E SEGUNDO PLANO (SEGURO)
echo ============================================================================
if "%IS_ADMIN%"=="1" (
    echo  Modo: ADMINISTRADOR ^(pode alterar todos os 8 itens^)
) else (
    echo  Modo: USUARIO COMUM ^(itens marcados com * exigem Administrador^)
    echo  Dica: digite [E] para reabrir como Administrador.
)
echo.
echo  --- INTERFACE LIMPA ("CRUA") ---------------------------------------------
echo  [1]  Busca Web/Bing no Menu Iniciar                    !S1_TXT!
echo  [2]* Windows Copilot                                   !S2_TXT!
echo  [3]  Anuncios, Dicas e Sugestoes do Windows            !S3_TXT!
echo  [4]  Menu Botao Direito Moderno ^(desativar=Classico^)   !S4_TXT!
echo.
echo  --- PROCESSOS EM SEGUNDO PLANO -------------------------------------------
echo  [5]* Microsoft Edge em Segundo Plano ^(Startup Boost^)   !S5_TXT!
echo  [6]  Apps da Store em Segundo Plano                    !S6_TXT!
echo  [7]* Otimizacao de Entrega P2P ^(Upload de updates^)     !S7_TXT!
echo  [8]* Xbox Game DVR ^(Gravacao em 2o plano^)              !S8_TXT!
echo.
echo ----------------------------------------------------------------------------
echo  [1-8] Alternar item   [A] Desativar TODOS   [R] Restaurar TODOS
echo  [X]   Reiniciar Explorer ^(aplica mudancas visuais na hora^)
if "%IS_ADMIN%"=="0" (
echo  [E]   Reabrir como Administrador
)
echo  [0]   Sair
echo ----------------------------------------------------------------------------
if defined FEEDBACK (
    echo  ^> !FEEDBACK!
    set "FEEDBACK="
)
echo.
set "CHOICE="
set /p "CHOICE=Escolha uma opcao: "

if /I "%CHOICE%"=="0" goto :EOF
if /I "%CHOICE%"=="Q" goto :EOF

if /I "%CHOICE%"=="E" (
    if "%IS_ADMIN%"=="0" (
        powershell -NoProfile -Command "Start-Process cmd.exe -Verb RunAs -ArgumentList '/c \"\"%~f0\"\"'"
        goto :EOF
    )
)

if /I "%CHOICE%"=="X" (
    taskkill /f /im explorer.exe >nul 2>&1
    start explorer.exe
    set "FEEDBACK=Explorer reiniciado com sucesso."
    goto MENU
)

if /I "%CHOICE%"=="A" (
    if "%IS_ADMIN%"=="0" (
        set "FEEDBACK=Precisa ser Administrador para desativar todos. Digite [E]."
        goto MENU
    )
    for /L %%I in (1,1,8) do call :SET_%%I 0
    set "FEEDBACK=Todos os 8 itens foram DESATIVADOS. Use [X] para aplicar mudancas visuais."
    goto MENU
)

if /I "%CHOICE%"=="R" (
    if "%IS_ADMIN%"=="0" (
        set "FEEDBACK=Precisa ser Administrador para restaurar todos. Digite [E]."
        goto MENU
    )
    for /L %%I in (1,1,8) do call :SET_%%I 1
    set "FEEDBACK=Todos os 8 itens foram RESTAURADOS ao padrao do Windows."
    goto MENU
)

set "VALID_NUM=0"
for /L %%I in (1,1,8) do (
    if "%CHOICE%"=="%%I" set "VALID_NUM=1"
)
if "%VALID_NUM%"=="1" (
    call :HANDLE_ITEM %CHOICE%
    goto MENU
)

set "FEEDBACK=Opcao invalida: %CHOICE%"
goto MENU

:HANDLE_ITEM
set "ID=%1"
set "NEEDS_ADMIN=0"
for %%A in (2 5 7 8) do (
    if "%ID%"=="%%A" set "NEEDS_ADMIN=1"
)
if "%NEEDS_ADMIN%"=="1" if "%IS_ADMIN%"=="0" (
    set "FEEDBACK=Item [%ID%] exige Administrador. Digite [E] para elevar."
    exit /b
)
call set "CUR_ACT=%%S%ID%_ACT%%"
if "%CUR_ACT%"=="1" (
    call :SET_%ID% 0
    set "FEEDBACK=Item [%ID%] -> DESATIVADO."
) else (
    call :SET_%ID% 1
    set "FEEDBACK=Item [%ID%] -> RESTAURADO ao padrao."
)
exit /b

:: ============================================================================
:: VERIFICACAO DE STATUS (1 a 8)
:: ============================================================================
:CHECK_ALL

:: 1. Busca Web/Bing no Menu Iniciar
set "S1_ACT=1"
set "S1_TXT=[ATIVO]"
reg query "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions 2>nul | findstr /I "0x1" >nul
if %errorlevel%==0 (
    set "S1_ACT=0"
    set "S1_TXT=[DESATIVADO]"
)

:: 2. Windows Copilot
set "S2_ACT=1"
set "S2_TXT=[ATIVO]"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot 2>nul | findstr /I "0x1" >nul
if %errorlevel%==0 (
    set "S2_ACT=0"
    set "S2_TXT=[DESATIVADO]"
)

:: 3. Anuncios, Dicas e Sugestoes
set "S3_ACT=1"
set "S3_TXT=[ATIVO]"
set /a AD_OFF=0
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SystemPaneSuggestionsEnabled 2>nul | findstr /I "0x0" >nul && set /a AD_OFF+=1
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SoftLandingEnabled 2>nul | findstr /I "0x0" >nul && set /a AD_OFF+=1
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowSyncProviderNotifications 2>nul | findstr /I "0x0" >nul && set /a AD_OFF+=1
if !AD_OFF!==3 (
    set "S3_ACT=0"
    set "S3_TXT=[DESATIVADO]"
)

:: 4. Menu Botao Direito Moderno (desativar = Classico)
set "S4_ACT=1"
set "S4_TXT=[ATIVO - Win11]"
reg query "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" >nul 2>&1
if %errorlevel%==0 (
    set "S4_ACT=0"
    set "S4_TXT=[DESATIVADO - Classico]"
)

:: 5. Edge em Segundo Plano
set "S5_ACT=1"
set "S5_TXT=[ATIVO]"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v StartupBoostEnabled 2>nul | findstr /I "0x0" >nul
if %errorlevel%==0 (
    reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v BackgroundModeEnabled 2>nul | findstr /I "0x0" >nul
    if !errorlevel!==0 (
        set "S5_ACT=0"
        set "S5_TXT=[DESATIVADO]"
    )
)

:: 6. Apps da Store em Segundo Plano
set "S6_ACT=1"
set "S6_TXT=[ATIVO]"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled 2>nul | findstr /I "0x1" >nul
if %errorlevel%==0 (
    set "S6_ACT=0"
    set "S6_TXT=[DESATIVADO]"
)

:: 7. Otimizacao de Entrega P2P
set "S7_ACT=1"
set "S7_TXT=[ATIVO]"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v DODownloadMode 2>nul | findstr /I "0x0" >nul
if %errorlevel%==0 (
    set "S7_ACT=0"
    set "S7_TXT=[DESATIVADO]"
)

:: 8. Xbox Game DVR
set "S8_ACT=1"
set "S8_TXT=[ATIVO]"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR 2>nul | findstr /I "0x0" >nul
if %errorlevel%==0 (
    set "S8_ACT=0"
    set "S8_TXT=[DESATIVADO]"
)

exit /b

:: ============================================================================
:: ACOES (parametro: 0 = DESATIVAR, 1 = RESTAURAR)
:: ============================================================================
:SET_1
if "%1"=="0" (
    reg add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BingSearchEnabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v IsDynamicSearchBoxEnabled /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg delete "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions /f >nul 2>&1
    reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BingSearchEnabled /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v IsDynamicSearchBoxEnabled /t REG_DWORD /d 1 /f >nul 2>&1
)
exit /b

:SET_2
if "%1"=="0" (
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowCopilotButton /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /f >nul 2>&1
    reg delete "HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowCopilotButton /t REG_DWORD /d 1 /f >nul 2>&1
)
exit /b

:SET_3
set "CDM=HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
if "%1"=="0" (
    reg add "%CDM%" /v SystemPaneSuggestionsEnabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%CDM%" /v SoftLandingEnabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%CDM%" /v RotatingLockScreenOverlayEnabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-338388Enabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-338389Enabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-338393Enabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-353694Enabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-353696Enabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowSyncProviderNotifications /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg add "%CDM%" /v SystemPaneSuggestionsEnabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%CDM%" /v SoftLandingEnabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%CDM%" /v RotatingLockScreenOverlayEnabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-338388Enabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-338389Enabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-338393Enabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-353694Enabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "%CDM%" /v SubscribedContent-353696Enabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowSyncProviderNotifications /t REG_DWORD /d 1 /f >nul 2>&1
)
exit /b

:SET_4
if "%1"=="0" (
    reg add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /ve /d "" /f >nul 2>&1
) else (
    reg delete "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" /f >nul 2>&1
)
exit /b

:SET_5
if "%1"=="0" (
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v StartupBoostEnabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v BackgroundModeEnabled /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v StartupBoostEnabled /f >nul 2>&1
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v BackgroundModeEnabled /f >nul 2>&1
)
exit /b

:SET_6
if "%1"=="0" (
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BackgroundAppGlobalToggle /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BackgroundAppGlobalToggle /t REG_DWORD /d 1 /f >nul 2>&1
)
exit /b

:SET_7
if "%1"=="0" (
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v DODownloadMode /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v DODownloadMode /f >nul 2>&1
)
exit /b

:SET_8
if "%1"=="0" (
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /f >nul 2>&1
    reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 1 /f >nul 2>&1
)
exit /b
