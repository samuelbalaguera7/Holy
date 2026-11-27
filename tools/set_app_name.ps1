# Cambia el nombre visible de la app en Android a "Holy".
$f = Join-Path $PSScriptRoot "..\android\app\src\main\AndroidManifest.xml"
$c = [IO.File]::ReadAllText($f)
$c = $c -replace 'android:label="[^"]*"', 'android:label="Holy"'
[IO.File]::WriteAllText($f, $c)   # UTF-8 sin BOM
Write-Host "Nombre de la app cambiado a Holy"
