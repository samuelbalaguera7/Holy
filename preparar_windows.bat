@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ==================================================
echo   Holy - preparar el proyecto y generar el APK
echo ==================================================
echo.

where flutter >nul 2>nul || (echo ERROR: Flutter no esta instalado o no esta en el PATH. & goto :error)
where git >nul 2>nul || (echo ERROR: Git no esta instalado. Instalalo desde git-scm.com & goto :error)

echo [1/7] Creando los archivos de Android e iOS...
call flutter create --project-name devocionales --org com.devocionales --platforms android,ios . >nul || goto :error
if exist test\widget_test.dart del test\widget_test.dart

echo [2/7] Instalando dependencias...
findstr /c:"drift_flutter" pubspec.yaml >nul || call flutter pub add drift drift_flutter flutter_riverpod shared_preferences share_plus path_provider || goto :error
findstr /c:"build_runner" pubspec.yaml >nul || call flutter pub add dev:drift_dev dev:build_runner dev:flutter_launcher_icons || goto :error
call flutter pub get || goto :error

echo      Configurando notificaciones...
powershell -NoProfile -ExecutionPolicy Bypass -File tools\configurar_notificaciones.ps1 || goto :error

echo      Configurando compartir (PDF y archivos .holy)...
powershell -NoProfile -ExecutionPolicy Bypass -File tools\configurar_compartir.ps1 || goto :error

echo [3/7] Generando el codigo de la base de datos (tarda un par de minutos)...
call dart run build_runner build || goto :error

echo [4/7] Aplicando el logo de Holy...
call dart run flutter_launcher_icons || goto :error

echo [5/7] Poniendo el nombre "Holy"...
powershell -NoProfile -ExecutionPolicy Bypass -File tools\set_app_name.ps1 || goto :error

echo [6/7] Compilando el APK (la primera vez tarda varios minutos)...
call flutter build apk --release || goto :error

echo [7/7] Copiando el APK...
copy /y build\app\outputs\flutter-apk\app-release.apk Holy.apk >nul || goto :error

echo.
echo ==================================================
echo   LISTO: Holy.apk esta en esta carpeta.
echo   Copialo al telefono e instalalo ENCIMA de la app actual.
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
