# Busca la carpeta de Pathologic 3 (Steam) o se la pide al usuario.
function Buscar-Localizations {
    $sub = 'Pathologic3_Data\StreamingAssets\Localizations'
    $candidatos = New-Object System.Collections.Generic.List[string]

    # 1. Bibliotecas de Steam
    $steam = $null
    foreach ($k in 'HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam') {
        try {
            $p = Get-ItemProperty -Path $k -ErrorAction Stop
            if ($p.SteamPath) { $steam = $p.SteamPath; break }
            if ($p.InstallPath) { $steam = $p.InstallPath; break }
        } catch {}
    }
    $bibliotecas = New-Object System.Collections.Generic.List[string]
    if ($steam) {
        $bibliotecas.Add(($steam -replace '/', '\'))
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            foreach ($m in [regex]::Matches((Get-Content $vdf -Raw), '"path"\s+"([^"]+)"')) {
                $bibliotecas.Add(($m.Groups[1].Value -replace '\\\\', '\'))
            }
        }
    }
    foreach ($d in [System.IO.DriveInfo]::GetDrives()) {
        if ($d.DriveType -eq 'Fixed') {
            $r = $d.RootDirectory.FullName
            $bibliotecas.Add((Join-Path $r 'SteamLibrary'))
            $bibliotecas.Add((Join-Path $r 'Steam'))
            $bibliotecas.Add((Join-Path $r 'Program Files (x86)\Steam'))
            $bibliotecas.Add((Join-Path $r 'Program Files\Steam'))
            $bibliotecas.Add((Join-Path $r 'Games'))
            $bibliotecas.Add((Join-Path $r 'GOG Games'))
        }
    }
    foreach ($b in $bibliotecas) {
        $candidatos.Add((Join-Path $b 'steamapps\common\Pathologic 3'))
        $candidatos.Add((Join-Path $b 'Pathologic 3'))
    }
    foreach ($c in $candidatos) {
        $loc = Join-Path $c $sub
        if (Test-Path $loc) { return $loc }
    }

    # 2. Si no aparece, preguntar
    Write-Host 'No he encontrado Pathologic 3 automáticamente.' -ForegroundColor Yellow
    Write-Host 'Pega aquí la carpeta del juego (la que contiene Pathologic3.exe).'
    Write-Host 'En Steam: clic derecho en el juego > Administrar > Ver archivos locales, y copia la ruta.'
    while ($true) {
        $ruta = (Read-Host 'Carpeta del juego').Trim().Trim('"')
        if ($ruta -eq '') { return $null }
        $loc = Join-Path $ruta $sub
        if (Test-Path $loc) { return $loc }
        Write-Host "Ahí no está el juego: no encuentro $loc" -ForegroundColor Red
        Write-Host 'Prueba otra vez, o deja la línea vacía y pulsa Intro para salir.'
    }
}
