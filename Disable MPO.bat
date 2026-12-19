@echo off
chcp 65001 >nul
echo Aplicando preset de Efeitos Visuais (Desempenho + Fontes suaves + Miniaturas)...

:: Define modo Personalizado (3)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 3 /f >nul

:: Desativa animacoes, sombras e efeitos pesados
reg add "HKCU\Control Panel\Desktop" /v UserPreferencesMask /t REG_BINARY /d 9012038010000000 /f >nul
reg add "HKCU\Control Panel\Desktop" /v DragFullWindows /t REG_SZ /d 0 /f >nul
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d 0 /f >nul

reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewAlphaSelect /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewShadow /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAnimations /t REG_DWORD /d 0 /f >nul

reg add "HKCU\Software\Microsoft\Windows\DWM" /v EnableAeroPeek /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\DWM" /v AlwaysHibernateThumbnails /t REG_DWORD /d 0 /f >nul

:: Desativa transparencia nas configuracoes modernas do Windows
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 0 /f >nul

:: MANTEM ATIVO: Usar fontes de tela com cantos arredondados
reg add "HKCU\Control Panel\Desktop" /v FontSmoothing /t REG_SZ /d 2 /f >nul

:: MANTEM ATIVO: Mostrar miniaturas em vez de icones (0 = mostrar miniaturas)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v IconsOnly /t REG_DWORD /d 0 /f >nul

:: Desativa MPO (Multi-Plane Overlay) e Inicializacao Rapida (Fast Startup) - requer Administrador
echo Desativando MPO e Inicializacao Rapida (Fast Startup)...
net session >nul 2>&1
if %errorlevel%==0 (
    reg add "HKLM\SOFTWARE\Microsoft\Windows\Dwm" /v OverlayTestMode /t REG_DWORD /d 5 /f >nul
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled /t REG_DWORD /d 0 /f >nul
) else (
    powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -Wait -ArgumentList '-NoProfile -Command reg add ''HKLM\SOFTWARE\Microsoft\Windows\Dwm'' /v OverlayTestMode /t REG_DWORD /d 5 /f; reg add ''HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power'' /v HiberbootEnabled /t REG_DWORD /d 0 /f'"
)

:: Reinicia o Explorer para aplicar as mudancas na hora
echo Reiniciando o Windows Explorer para aplicar...
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe

echo.
echo Pronto! Reinicie o PC para que as mudancas de MPO e Inicializacao Rapida entrem em vigor.
pause
