@echo off
setlocal EnableDelayedExpansion
title Remover Bloatware - Windows 11 (Seguro)

:: Verifica se esta rodando como Administrador
net session >nul 2>&1
if %errorlevel%==0 (
    set "IS_ADMIN=1"
) else (
    set "IS_ADMIN=0"
)

:: Lista de apps seguros para remover (NAO mexe em Store, Xbox, OneDrive, Fotos, Calc, Terminal)
set "N1=Clipchamp (Editor de video)"           & set "P1=Clipchamp.Clipchamp"
set "N2=Noticias (Bing News)"                  & set "P2=Microsoft.BingNews"
set "N3=Clima (Bing Weather)"                  & set "P3=Microsoft.BingWeather"
set "N4=Busca Bing (App)"                      & set "P4=Microsoft.BingSearch"
set "N5=Dicas / Introducao (Get Started)"      & set "P5=Microsoft.Getstarted"
set "N6=Obter Ajuda (Get Help)"                & set "P6=Microsoft.GetHelp"
set "N7=Hub de Feedback"                       & set "P7=Microsoft.WindowsFeedbackHub"
set "N8=Microsoft 365 / Office Hub"            & set "P8=Microsoft.MicrosoftOfficeHub"
set "N9=Solitaire Collection (Jogos)"          & set "P9=Microsoft.MicrosoftSolitaireCollection"
set "N10=Power Automate Desktop"               & set "P10=Microsoft.PowerAutomateDesktop"
set "N11=Outlook (Novo)"                       & set "P11=Microsoft.OutlookForWindows"
set "N12=Microsoft Teams"                      & set "P12=MSTeams"
set "N13=Microsoft Copilot (App)"              & set "P13=Microsoft.Copilot"
set "N14=Vincular ao Celular (Phone Link)"     & set "P14=Microsoft.YourPhone"
set "N15=Assistencia Rapida (Quick Assist)"    & set "P15=MicrosoftCorporationII.QuickAssist"
set "N16=Mapas (Windows Maps)"                 & set "P16=Microsoft.WindowsMaps"
set "N17=Notas Autoadesivas (Sticky Notes)"    & set "P17=Microsoft.MicrosoftStickyNotes"
set "N18=Microsoft To Do"                      & set "P18=Microsoft.Todos"
set "N19=Filmes e TV (Zune Video)"             & set "P19=Microsoft.ZuneVideo"

set "TOTAL=19"
set "FEEDBACK="

:MENU
cls
echo Lendo apps instalados...
call :CHECK_ALL
cls

echo ============================================================================
echo               REMOVER BLOATWARE - WINDOWS 11 (SEGURO)
echo ============================================================================
echo  Intactos: Microsoft Store, Xbox/Game Pass, OneDrive, Fotos, Calc, Terminal
if "%IS_ADMIN%"=="1" (
    echo  Modo: ADMINISTRADOR ^(remove do usuario e evita reinstalar^)
) else (
    echo  Modo: USUARIO COMUM ^(remove do seu usuario; [E] para Admin^)
)
echo.

for /L %%I in (1,1,%TOTAL%) do (
    set "IDX= %%I"
    set "IDX=!IDX:~-2!"
    set "PAD=!N%%I!                                          "
    set "PAD=!PAD:~0,42!"
    echo  [!IDX!] !PAD! !S%%I_TXT!
)

echo.
echo ----------------------------------------------------------------------------
echo  [1-19] Remover app escolhido   [A] Remover TODOS os instalados acima
if "%IS_ADMIN%"=="0" (
echo  [E]    Reabrir como Administrador ^(recomendado^)
)
echo  [0]    Sair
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

if /I "%CHOICE%"=="A" (
    echo.
    echo Removendo todos os apps instalados da lista...
    for /L %%I in (1,1,%TOTAL%) do (
        if "!S%%I_INS!"=="1" (
            echo  - Removendo !N%%I!...
            call :REMOVE_PKG "!P%%I!"
        )
    )
    set "FEEDBACK=Limpeza concluida! Apps removidos podem ser reinstalados pela Store."
    goto MENU
)

set "VALID_NUM=0"
for /L %%I in (1,1,%TOTAL%) do (
    if "%CHOICE%"=="%%I" set "VALID_NUM=1"
)
if "%VALID_NUM%"=="1" (
    call set "IS_INS=%%S%CHOICE%_INS%%"
    call set "APP_NAME=%%N%CHOICE%%%"
    call set "PKG_NAME=%%P%CHOICE%%%"
    if "!IS_INS!"=="0" (
        set "FEEDBACK=Item [%CHOICE%] (!APP_NAME!) ja nao esta instalado."
        goto MENU
    )
    echo.
    echo Removendo !APP_NAME!...
    call :REMOVE_PKG "!PKG_NAME!"
    set "FEEDBACK=Removido: !APP_NAME! ^(reinstalavel pela Microsoft Store^)."
    goto MENU
)

set "FEEDBACK=Opcao invalida: %CHOICE%"
goto MENU

:: ============================================================================
:: VERIFICA APPS INSTALADOS EM 1 UNICA CHAMADA POWERSHELL
:: ============================================================================
:CHECK_ALL
set "TMPFILE=%TEMP%\bloat_check_%RANDOM%.txt"
powershell -NoProfile -Command "Get-AppxPackage | Select-Object -ExpandProperty Name" > "%TMPFILE%" 2>nul

for /L %%I in (1,1,%TOTAL%) do (
    set "S%%I_INS=0"
    set "S%%I_TXT=[REMOVIDO / NAO INSTALADO]"
    findstr /I /X "!P%%I!" "%TMPFILE%" >nul 2>&1
    if !errorlevel!==0 (
        set "S%%I_INS=1"
        set "S%%I_TXT=[INSTALADO]"
    )
)
del /f /q "%TMPFILE%" >nul 2>&1
exit /b

:: ============================================================================
:: REMOVE O PACOTE (usuario + provisioned se Admin)
:: ============================================================================
:REMOVE_PKG
set "TARGET=%~1"
if "%IS_ADMIN%"=="1" (
    powershell -NoProfile -Command "Get-AppxPackage -AllUsers -Name '%TARGET%' | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue; Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq '%TARGET%' | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue" >nul 2>&1
) else (
    powershell -NoProfile -Command "Get-AppxPackage -Name '%TARGET%' | Remove-AppxPackage -ErrorAction SilentlyContinue" >nul 2>&1
)
exit /b
