@echo off
chcp 65001 >nul
title Controle de Pausa - Windows Update

:: Solicita elevacao de Administrador automaticamente
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Solicitando permissao de Administrador...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "REG_KEY=HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings"
set "END_DATE=2050-01-01T00:00:00Z"

:MENU
cls
echo ===================================================
echo        CONTROLE DE PAUSA DO WINDOWS UPDATE
echo ===================================================
echo.
echo   [1] Pausar Windows Update ate 2050
echo   [2] Reativar Windows Update (restaurar padrao)
echo   [3] Ver status atual
echo   [4] Bloquear atualizacao de drivers (recomendado AMD)
echo   [5] Desbloquear atualizacao de drivers (padrao)
echo   [0] Sair
echo.
set /p "OP=Escolha uma opcao: "

if "%OP%"=="1" goto PAUSAR
if "%OP%"=="2" goto REATIVAR
if "%OP%"=="3" goto STATUS
if "%OP%"=="4" goto BLOQUEAR_DRIVERS
if "%OP%"=="5" goto DESBLOQUEAR_DRIVERS
if "%OP%"=="0" exit /b
echo.
echo Opcao invalida.
timeout /t 2 >nul
goto MENU

:PAUSAR
echo.
echo Aplicando pausa no Windows Update ate 2050...

set "NOW_UTC="
for /f %%i in ('powershell -NoProfile -Command "(Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')"') do set "NOW_UTC=%%i"
if not defined NOW_UTC set "NOW_UTC=2026-01-01T00:00:00Z"

set "HAS_ERR=0"
reg add "%REG_KEY%" /v FlightSettingsMaxPauseDays /t REG_DWORD /d 10000 /f >nul || set "HAS_ERR=1"
reg add "%REG_KEY%" /v PauseFeatureUpdatesStartTime /t REG_SZ /d "%NOW_UTC%" /f >nul || set "HAS_ERR=1"
reg add "%REG_KEY%" /v PauseFeatureUpdatesEndTime /t REG_SZ /d "%END_DATE%" /f >nul || set "HAS_ERR=1"
reg add "%REG_KEY%" /v PauseQualityUpdatesStartTime /t REG_SZ /d "%NOW_UTC%" /f >nul || set "HAS_ERR=1"
reg add "%REG_KEY%" /v PauseQualityUpdatesEndTime /t REG_SZ /d "%END_DATE%" /f >nul || set "HAS_ERR=1"
reg add "%REG_KEY%" /v PauseUpdatesStartTime /t REG_SZ /d "%NOW_UTC%" /f >nul || set "HAS_ERR=1"
reg add "%REG_KEY%" /v PauseUpdatesExpiryTime /t REG_SZ /d "%END_DATE%" /f >nul || set "HAS_ERR=1"

if "%HAS_ERR%"=="0" (
    echo.
    echo [OK] Windows Update pausado ate 01/01/2050!
    echo Voce pode confirmar abrindo Configuracoes ^> Windows Update.
) else (
    echo.
    echo [ERRO] Nao foi possivel aplicar todas as chaves no Registro.
)
echo.
pause
goto MENU

:REATIVAR
echo.
echo Removendo pausa e restaurando configuracao padrao...

reg delete "%REG_KEY%" /v FlightSettingsMaxPauseDays /f >nul 2>&1
reg delete "%REG_KEY%" /v PauseFeatureUpdatesStartTime /f >nul 2>&1
reg delete "%REG_KEY%" /v PauseFeatureUpdatesEndTime /f >nul 2>&1
reg delete "%REG_KEY%" /v PauseQualityUpdatesStartTime /f >nul 2>&1
reg delete "%REG_KEY%" /v PauseQualityUpdatesEndTime /f >nul 2>&1
reg delete "%REG_KEY%" /v PauseUpdatesStartTime /f >nul 2>&1
reg delete "%REG_KEY%" /v PauseUpdatesExpiryTime /f >nul 2>&1

echo.
echo [OK] Windows Update reativado (padrao restaurado).
echo.
pause
goto MENU

:STATUS
echo.
echo --- Status atual no Registro ---
echo.
reg query "%REG_KEY%" /v FlightSettingsMaxPauseDays 2>nul
reg query "%REG_KEY%" /v PauseUpdatesExpiryTime 2>nul
reg query "%REG_KEY%" /v PauseQualityUpdatesEndTime 2>nul
reg query "%REG_KEY%" /v PauseFeatureUpdatesEndTime 2>nul
echo.
echo --- Status de Drivers no Windows Update ---
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v ExcludeWUDriversInQualityUpdate 2>nul
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching" /v SearchOrderConfig 2>nul
echo.
echo (ExcludeWUDriversInQualityUpdate=0x1 e SearchOrderConfig=0x0 = drivers bloqueados.)
echo.
pause
goto MENU

:BLOQUEAR_DRIVERS
echo.
echo Bloqueando atualizacao automatica de drivers pelo Windows Update...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v ExcludeWUDriversInQualityUpdate /t REG_DWORD /d 1 /f >nul
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching" /v SearchOrderConfig /t REG_DWORD /d 0 /f >nul
echo.
echo [OK] Drivers bloqueados no Windows Update (funciona em Windows Home e Pro)!
echo Voce pode atualizar o Windows sem que ele sobrescreva o driver da AMD.
echo.
pause
goto MENU

:DESBLOQUEAR_DRIVERS
echo.
echo Restaurando atualizacao de drivers pelo Windows Update para o padrao...
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v ExcludeWUDriversInQualityUpdate /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching" /v SearchOrderConfig /t REG_DWORD /d 1 /f >nul
echo.
echo [OK] Atualizacao de drivers restaurada ao padrao.
echo.
pause
goto MENU
