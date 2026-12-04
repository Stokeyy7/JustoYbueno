@echo off
title Justo & Bueno - Servidor Web en Red Wi-Fi
echo =====================================================================
echo   Justo ^& Bueno ^| Sistema de Inventario (Tomcat + SQL Server 2022)
echo =====================================================================
echo.

set "CATALINA_HOME=C:\Users\codes\Downloads\apache-tomcat-10.1.62-windows-x64\apache-tomcat-10.1.62"

for /f "usebackq delims=" %%a in (`powershell -NoProfile -Command "$cfg = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -ne $null -and $_.IPv4Address -ne $null } | Select-Object -First 1; if ($cfg) { $cfg.IPv4Address.IPAddress } else { '' }"`) do set "IP=%%a"
if "%IP%"=="" (
    for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /C:"IPv4"') do (
        set "IP=%%a"
        goto :gotip
    )
)
:gotip
set "IP=%IP: =%"

netstat -ano | findstr ":8080 " | findstr "LISTENING" >nul
if errorlevel 1 (
    echo [1/2] Iniciando Apache Tomcat 10.1.62...
    start "Tomcat Justo y Bueno" /min cmd /c ""%CATALINA_HOME%\bin\catalina.bat" run"
    timeout /t 6 /nobreak >nul
) else (
    echo [1/2] Apache Tomcat ya esta activo en el puerto 8080.
)

echo [2/2] Servidor listo en red local y Wi-Fi:
echo.
echo   - En esta PC (local):   http://localhost:8080
echo   - Link compartido WiFi: http://%IP%:8080
echo   - Ruta directa app:     http://%IP%:8080/JavaSysWeb
echo.
echo Credenciales de prueba:
echo   - Administrador: admin / Admin123*
echo   - Empleado:      empleado / Empleado123* (solicita cambio de clave)
echo.
pause
