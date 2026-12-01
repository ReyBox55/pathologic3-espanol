# Instala la traducción al español de Pathologic 3
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'buscar_juego.ps1')
$raiz     = Split-Path -Parent $PSScriptRoot
$archivos = Join-Path $raiz 'archivos'
$utf8     = New-Object System.Text.UTF8Encoding($false)
$clave    = '{UI.Menu.Settings.Values.LanguageIds.Spanish}'

$loc = Buscar-Localizations
if (-not $loc) { Write-Host 'Instalación cancelada.' -ForegroundColor Red; exit 1 }
Write-Host "Juego encontrado en: $loc"
Write-Host ''

# 1. Copiar los textos en español al juego
foreach ($f in 'Spanish.txt', 'Spanish_Dialogs.txt', 'Spanish_Subtitles.txt') {
    Copy-Item (Join-Path $archivos $f) (Join-Path $loc $f) -Force
    Write-Host "Copiado $f"
}

# 2. Añadir el español a la lista de idiomas de texto y de subtítulos
foreach ($f in 'Languages.txt', 'Subtitles.txt') {
    $ruta = Join-Path $loc "Data\$f"
    if (-not (Test-Path $ruta)) { Write-Host "Aviso: no existe $ruta" -ForegroundColor Yellow; continue }
    $lineas = @([System.IO.File]::ReadAllLines($ruta) | Where-Object { $_.Trim() -ne '' })
    if ($lineas -notcontains 'Spanish') { $lineas += 'Spanish' }
    [System.IO.File]::WriteAllText($ruta, ($lineas -join "`r`n"), $utf8)
    Write-Host "Lista de idiomas ($f): $($lineas -join ', ')"
}

# 3. Que el selector muestre "Español" aunque el juego esté en inglés o en ruso
foreach ($f in 'English.txt', 'Russian.txt') {
    $ruta = Join-Path $loc $f
    if (-not (Test-Path $ruta)) { continue }
    $texto = [System.IO.File]::ReadAllText($ruta)
    if (-not $texto.Contains($clave)) {
        $extra = "$clave Español`r`n"
        if (-not $texto.EndsWith("`n")) { $extra = "`r`n" + $extra }
        [System.IO.File]::AppendAllText($ruta, $extra, $utf8)
        Write-Host "Añadido el nombre del idioma a $f"
    }
}

Write-Host ''
Write-Host 'Traducción instalada. En el juego: Configuración > Otros > Texto > Español' -ForegroundColor Green
