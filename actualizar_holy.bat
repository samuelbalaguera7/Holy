@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ==================================================
echo   Holy - actualizar (compartir PDF y archivos .holy)
echo ==================================================
echo.
echo [1/4] Configurando notificaciones y compartir...
powershell -NoProfile -ExecutionPolicy Bypass -File tools\configurar_notificaciones.ps1 || goto :error
echo       Configurando compartir (PDF y archivos .holy)...
powershell -NoProfile -ExecutionPolicy Bypass -File tools\configurar_compartir.ps1 || goto :error

echo [2/4] Generando el codigo de la base de datos...
call dart run build_runner build || goto :error

echo [3/4] Compilando el APK (puede tardar unos minutos)...
call flutter build apk --release || goto :error

echo [4/4] Copiando el APK...
copy /y build\app\outputs\flutter-apk\app-release.apk Holy.apk >nul || goto :error

echo.
echo ==================================================
echo   LISTO: Holy.apk esta en esta carpeta.
echo   Instalalo ENCIMA de la app actual.
echo ==================================================
goto :fin

:error
echo.
echo ==================================================
echo   Hubo un error. Copia todo el texto de esta ventana
echo   y pegaselo a Claude para corregirlo.
echo ==================================================

:fin
pause
