# Quita la traducción al español de Pathologic 3 y deja el juego como estaba
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'buscar_juego.ps1')
$clave = '{UI.Menu.Settings.Values.LanguageIds.Spanish}'

$loc = Buscar-Localizations
if (-not $loc) { Write-Host 'Cancelado.' -ForegroundColor Red; exit 1 }
Write-Host "Juego encontrado en: $loc"
Write-Host ''

# 1. Borrar los textos en español
foreach ($f in 'Spanish.txt', 'Spanish_Dialogs.txt', 'Spanish_Subtitles.txt') {
    $ruta = Join-Path $loc $f
    if (Test-Path $ruta) { Remove-Item $ruta; Write-Host "Borrado $f" }
}

# 2. Quitar el español de las listas de idiomas
foreach ($f in 'Languages.txt', 'Subtitles.txt') {
    $ruta = Join-Path $loc "Data\$f"
    if (-not (Test-Path $ruta)) { continue }
    $lineas = @([System.IO.File]::ReadAllLines($ruta) | Where-Object { $_.Trim() -ne '' -and $_.Trim() -ne 'Spanish' })
    [System.IO.File]::WriteAllText($ruta, ($lineas -join "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
}

# 3. Quitar la línea "Español" de los textos en inglés y ruso
foreach ($f in 'English.txt', 'Russian.txt') {
    $ruta = Join-Path $loc $f
    if (-not (Test-Path $ruta)) { continue }
    $bytes = [System.IO.File]::ReadAllBytes($ruta)
    $bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    $texto = [System.IO.File]::ReadAllText($ruta)
    if ($texto.Contains($clave)) {
        $texto = [regex]::Replace($texto, '\{UI\.Menu\.Settings\.Values\.LanguageIds\.Spanish\}[^\r\n]*\r?\n?', '')
        [System.IO.File]::WriteAllText($ruta, $texto, (New-Object System.Text.UTF8Encoding($bom)))
        Write-Host "Quitado el nombre del idioma de $f"
    }
}

Write-Host ''
Write-Host 'Traducción desinstalada. El juego vuelve a estar como antes.' -ForegroundColor Green
