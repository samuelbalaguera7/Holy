# Configura el compartir notas (se puede ejecutar varias veces).
#  1. Instala el paquete para crear PDF.
#  2. Reemplaza MainActivity.kt para recibir archivos .holy.
#  3. Agrega al AndroidManifest los filtros para "Abrir con Holy".
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

Write-Host '  - Paquete de PDF...'
& flutter pub add pdf
if ($LASTEXITCODE -ne 0) { exit 1 }

$manifest = Join-Path $root 'android\app\src\main\AndroidManifest.xml'
$kotlinDir = Join-Path $root 'android\app\src\main\kotlin'
if (!(Test-Path $manifest) -or !(Test-Path $kotlinDir)) {
  Write-Host 'ERROR: no existe la carpeta android. Ejecuta primero preparar_windows.bat'
  exit 1
}

Write-Host '  - MainActivity.kt...'
$activity = Get-ChildItem -Path $kotlinDir -Recurse -Filter 'MainActivity.kt' | Select-Object -First 1
if ($null -eq $activity) { Write-Host 'ERROR: no encontre MainActivity.kt'; exit 1 }
$old = [IO.File]::ReadAllText($activity.FullName)
$pkg = [regex]::Match($old, '(?m)^\s*package\s+([\w\.]+)').Groups[1].Value
if ([string]::IsNullOrEmpty($pkg)) { Write-Host 'ERROR: MainActivity.kt no tiene package'; exit 1 }
$template = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'android\MainActivity.kt'))
$new = $template.Replace('package PAQUETE', "package $pkg")
[IO.File]::WriteAllText($activity.FullName, $new)

Write-Host '  - Abrir archivos .holy (AndroidManifest.xml)...'
$m = [IO.File]::ReadAllText($manifest)
# Una sola ventana de Holy aunque el archivo se abra desde otra app.
$m = $m.Replace('android:launchMode="singleTop"', 'android:launchMode="singleTask"')
if ($m -notmatch 'holy-compartir') {
  $filters = @"
            <!-- holy-compartir: abrir notas .holy -->
            <intent-filter>
                <action android:name="android.intent.action.VIEW"/>
                <category android:name="android.intent.category.DEFAULT"/>
                <category android:name="android.intent.category.BROWSABLE"/>
                <data android:scheme="content"/>
                <data android:mimeType="application/octet-stream"/>
                <data android:mimeType="application/json"/>
                <data android:mimeType="application/vnd.holy+json"/>
            </intent-filter>
            <intent-filter>
                <action android:name="android.intent.action.SEND"/>
                <category android:name="android.intent.category.DEFAULT"/>
                <data android:mimeType="application/octet-stream"/>
                <data android:mimeType="application/json"/>
                <data android:mimeType="application/vnd.holy+json"/>
            </intent-filter>

"@
  $i = $m.IndexOf('</activity>')
  if ($i -lt 0) { Write-Host 'ERROR: no encontre </activity> en el manifest'; exit 1 }
  $m = $m.Insert($i, $filters + '        ')
}
[IO.File]::WriteAllText($manifest, $m)
Write-Host '  - Listo.'
