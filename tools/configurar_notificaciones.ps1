# Configura las notificaciones de recordatorios (se puede ejecutar varias veces).
#  1. Instala los paquetes de notificaciones.
#  2. Agrega los permisos y receptores al AndroidManifest.
#  3. Activa "desugaring" en Gradle (lo exige la librería de notificaciones).
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

Write-Host '  - Paquetes de notificaciones...'
& flutter pub add 'flutter_local_notifications:^19.0.0' 'timezone:^0.10.0'
if ($LASTEXITCODE -ne 0) { exit 1 }

$manifest = Join-Path $root 'android\app\src\main\AndroidManifest.xml'
$gradle = Join-Path $root 'android\app\build.gradle.kts'
if (!(Test-Path $manifest) -or !(Test-Path $gradle)) {
  Write-Host 'ERROR: no existe la carpeta android. Ejecuta primero preparar_windows.bat'
  exit 1
}

Write-Host '  - Permisos en AndroidManifest.xml...'
$m = [IO.File]::ReadAllText($manifest)
if ($m -notmatch 'POST_NOTIFICATIONS') {
  $perms = "    <uses-permission android:name=`"android.permission.POST_NOTIFICATIONS`"/>`n" +
           "    <uses-permission android:name=`"android.permission.RECEIVE_BOOT_COMPLETED`"/>`n" +
           "    <uses-permission android:name=`"android.permission.SCHEDULE_EXACT_ALARM`"/>`n"
  $i = $m.IndexOf('<application')
  $m = $m.Insert($i, $perms + '    ')
}
if ($m -notmatch 'ScheduledNotificationReceiver') {
  $rec = @"
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>

"@
  $i = $m.LastIndexOf('</application>')
  $m = $m.Insert($i, $rec + '    ')
}
[IO.File]::WriteAllText($manifest, $m)

Write-Host '  - Opciones de Gradle...'
$g = [IO.File]::ReadAllText($gradle)
if ($g -notmatch 'isCoreLibraryDesugaringEnabled') {
  $i = $g.IndexOf('compileOptions {')
  if ($i -lt 0) { Write-Host 'ERROR: no encontre compileOptions en build.gradle.kts'; exit 1 }
  $g = $g.Insert($i + 'compileOptions {'.Length, "`n        isCoreLibraryDesugaringEnabled = true")
}
if ($g -notmatch 'desugar_jdk_libs') {
  $g = $g.TrimEnd() + "`n`ndependencies {`n    coreLibraryDesugaring(`"com.android.tools:desugar_jdk_libs:2.1.4`")`n}`n"
}
[IO.File]::WriteAllText($gradle, $g)
Write-Host '  - Listo.'
