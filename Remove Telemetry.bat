@echo off
setlocal EnableDelayedExpansion
title Gerenciador de Telemetria - Windows 11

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

echo ======================================================================
echo          GERENCIADOR DE TELEMETRIA - WINDOWS 11 (SEGURO)
echo ======================================================================
if "%IS_ADMIN%"=="1" (
    echo  Modo: ADMINISTRADOR ^(pode alterar todos os itens^)
) else (
    echo  Modo: USUARIO COMUM ^(itens marcados com * exigem Administrador^)
    echo  Dica: digite [E] para reabrir como Administrador.
)
echo.
echo  [1]* Servico DiagTrack ^(Telemetria principal^)        !S1_TXT!
echo  [2]* Servico dmwappushservice ^(Push/Telemetria^)      !S2_TXT!
echo  [3]* Politica de Registro ^(AllowTelemetry=0^)         !S3_TXT!
echo  [4]* Tarefas Agendadas ^(CEIP / Appraiser / Disk^)     !S4_TXT!
echo  [5]* Relatorio de Erros do Windows ^(WER^)             !S5_TXT!
echo  [6]  Privacidade do Usuario ^(Ads / Digitacao^)        !S6_TXT!
echo.
echo ----------------------------------------------------------------------
echo  [1-6] Alternar item ^(ATIVO -^> desativa ^| DESATIVADO -^> restaura^)
echo  [A]   Desativar TODOS
echo  [R]   Restaurar TODOS ao padrao do Windows
if "%IS_ADMIN%"=="0" (
echo  [E]   Reabrir como Administrador
)
echo  [0]   Sair
echo ----------------------------------------------------------------------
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

if /I "%CHOICE%"=="A" (
    if "%IS_ADMIN%"=="0" (
        set "FEEDBACK=Precisa ser Administrador para desativar todos. Digite [E]."
        goto MENU
    )
    for /L %%I in (1,1,6) do call :SET_%%I 0
    set "FEEDBACK=Todos os itens de telemetria foram DESATIVADOS."
    goto MENU
)

if /I "%CHOICE%"=="R" (
    if "%IS_ADMIN%"=="0" (
        set "FEEDBACK=Precisa ser Administrador para restaurar todos. Digite [E]."
        goto MENU
    )
    for /L %%I in (1,1,6) do call :SET_%%I 1
    set "FEEDBACK=Todos os itens foram RESTAURADOS ao padrao do Windows."
    goto MENU
)

set "VALID_NUM=0"
for /L %%I in (1,1,6) do (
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
for %%A in (1 2 3 4 5) do (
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

:: ======================================================================
:: FUNCOES DE VERIFICACAO
:: ======================================================================
:CHECK_ALL

:: 1. DiagTrack
set "S1_ACT=1"
set "S1_TXT=[ATIVO]"
reg query "HKLM\SYSTEM\CurrentControlSet\Services\DiagTrack" /v Start 2>nul | findstr /I "0x4" >nul
if %errorlevel%==0 (
    sc query DiagTrack >nul 2>&1
    if !errorlevel!==0 (
        sc query DiagTrack 2>nul | findstr /I "STOPPED" >nul
        if !errorlevel!==0 (
            set "S1_ACT=0"
            set "S1_TXT=[DESATIVADO]"
        ) else (
            set "S1_ACT=1"
            set "S1_TXT=[DESATIVADO - ainda rodando]"
        )
    ) else (
        set "S1_ACT=0"
        set "S1_TXT=[DESATIVADO]"
    )
)

:: 2. dmwappushservice
set "S2_ACT=1"
set "S2_TXT=[ATIVO]"
reg query "HKLM\SYSTEM\CurrentControlSet\Services\dmwappushservice" /v Start 2>nul | findstr /I "0x4" >nul
if %errorlevel%==0 (
    sc query dmwappushservice >nul 2>&1
    if !errorlevel!==0 (
        sc query dmwappushservice 2>nul | findstr /I "STOPPED" >nul
        if !errorlevel!==0 (
            set "S2_ACT=0"
            set "S2_TXT=[DESATIVADO]"
        ) else (
            set "S2_ACT=1"
            set "S2_TXT=[DESATIVADO - ainda rodando]"
        )
    ) else (
        set "S2_ACT=0"
        set "S2_TXT=[DESATIVADO]"
    )
)

:: 3. Politica AllowTelemetry
set "S3_ACT=1"
set "S3_TXT=[ATIVO]"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry 2>nul | findstr /I "0x0" >nul
if %errorlevel%==0 (
    set "S3_ACT=0"
    set "S3_TXT=[DESATIVADO]"
)

:: 4. Tarefas Agendadas
set /a T_TOTAL=0
set /a T_ENABLED=0
for %%T in (
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser"
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater"
    "\Microsoft\Windows\Application Experience\StartupAppTask"
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator"
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip"
    "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector"
) do (
    schtasks /query /tn %%T /fo CSV /nh >nul 2>&1
    if !errorlevel!==0 (
        set /a T_TOTAL+=1
        schtasks /query /tn %%T /fo CSV /nh 2>nul | findstr /I "Disabled Desabilitad Desativad" >nul
        if !errorlevel! NEQ 0 (
            set /a T_ENABLED+=1
        )
    )
)
if !T_TOTAL!==0 (
    set "S4_ACT=0"
    set "S4_TXT=[SEM ACESSO]"
) else if !T_ENABLED!==0 (
    set "S4_ACT=0"
    set "S4_TXT=[DESATIVADO 0/!T_TOTAL!]"
) else (
    set "S4_ACT=1"
    set "S4_TXT=[ATIVO !T_ENABLED!/!T_TOTAL!]"
)

:: 5. WER
set "S5_ACT=1"
set "S5_TXT=[ATIVO]"
reg query "HKLM\SOFTWARE\Microsoft\Windows\Windows Error Reporting" /v Disabled 2>nul | findstr /I "0x1" >nul
if %errorlevel%==0 (
    reg query "HKLM\SYSTEM\CurrentControlSet\Services\WerSvc" /v Start 2>nul | findstr /I "0x4" >nul
    if !errorlevel!==0 (
        set "S5_ACT=0"
        set "S5_TXT=[DESATIVADO]"
    )
)

:: 6. Privacidade do Usuario (HKCU)
set /a U_OFF=0
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled 2>nul | findstr /I "0x0" >nul && set /a U_OFF+=1
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Privacy" /v TailoredExperiencesWithDiagnosticDataEnabled 2>nul | findstr /I "0x0" >nul && set /a U_OFF+=1
reg query "HKCU\Software\Microsoft\Input\TIPC" /v Enabled 2>nul | findstr /I "0x0" >nul && set /a U_OFF+=1
if !U_OFF!==3 (
    set "S6_ACT=0"
    set "S6_TXT=[DESATIVADO 3/3]"
) else (
    set "S6_ACT=1"
    set "S6_TXT=[ATIVO !U_OFF!/3 off]"
)
exit /b

:: ======================================================================
:: FUNCOES DE ACAO (parametro: 0 = DESATIVAR, 1 = RESTAURAR)
:: ======================================================================
:SET_1
if "%1"=="0" (
    sc stop DiagTrack >nul 2>&1
    sc config DiagTrack start= disabled >nul 2>&1
) else (
    sc config DiagTrack start= auto >nul 2>&1
    sc start DiagTrack >nul 2>&1
)
exit /b

:SET_2
if "%1"=="0" (
    sc stop dmwappushservice >nul 2>&1
    sc config dmwappushservice start= disabled >nul 2>&1
) else (
    sc config dmwappushservice start= demand >nul 2>&1
)
exit /b

:SET_3
if "%1"=="0" (
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v DoNotShowFeedbackNotifications /t REG_DWORD /d 1 /f >nul 2>&1
) else (
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /f >nul 2>&1
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v DoNotShowFeedbackNotifications /f >nul 2>&1
)
exit /b

:SET_4
for %%T in (
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser"
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater"
    "\Microsoft\Windows\Application Experience\StartupAppTask"
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator"
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip"
    "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector"
) do (
    if "%1"=="0" (
        schtasks /change /tn %%T /disable >nul 2>&1
    ) else (
        schtasks /change /tn %%T /enable >nul 2>&1
    )
)
exit /b

:SET_5
if "%1"=="0" (
    sc stop WerSvc >nul 2>&1
    sc config WerSvc start= disabled >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\Windows Error Reporting" /v Disabled /t REG_DWORD /d 1 /f >nul 2>&1
) else (
    reg delete "HKLM\SOFTWARE\Microsoft\Windows\Windows Error Reporting" /v Disabled /f >nul 2>&1
    sc config WerSvc start= demand >nul 2>&1
)
exit /b

:SET_6
if "%1"=="0" (
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Privacy" /v TailoredExperiencesWithDiagnosticDataEnabled /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Input\TIPC" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Privacy" /v TailoredExperiencesWithDiagnosticDataEnabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Input\TIPC" /v Enabled /t REG_DWORD /d 1 /f >nul 2>&1
)
exit /b
