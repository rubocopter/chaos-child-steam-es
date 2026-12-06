[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Instalar', 'Desinstalar')]
    [string]$Accion,
    [string]$Juego,
    [string]$Paquete,
    [string]$EstadoLocal = (Join-Path $env:LOCALAPPDATA 'Onitaku/CCSteamES/Instalador')
)

Set-StrictMode -Version 2
$ErrorActionPreference = 'Stop'
$appId = '970570'
$cozVersion = '2.2.0'
$hashPattern = '\A[0-9a-f]{64}\z'
$utf8 = [Text.UTF8Encoding]::new($false)
$targets = @('c0data.mpk', 'enscript.mpk', 'FONT_B.dds', 'font-outline_B.dds', 'patchdef.json',
    'subs/cc_ed001a_tlonly.ass', 'subs/cc_ed002a_tlonly.ass', 'subs/lq_cc_ed001a.bk2.ass',
    'subs/lq_cc_ed002a.bk2.ass', 'subs/lq_movie_op.bk2.ass', 'subs/lq_movie_op2.bk2.ass',
    'subs/movie_op2_tlonly.ass', 'subs/movie_op_tlonly.ass', 'widths.bin')

. (Join-Path $PSScriptRoot 'Estado.ps1')

function Get-GamePath($manual) {
    if (-not $manual) {
        $detected = @(Get-SteamGames $appId)
        if ($detected.Count -eq 1) { $manual = $detected[0] }
        else { $manual = Read-Host 'Carpeta de CHAOS;CHILD (la que contiene Game.exe)' }
    }
    if (-not $manual) { throw 'Falta la carpeta del juego.' }
    $root = [IO.Path]::GetFullPath($manual.Trim().Trim('"')).TrimEnd('\')
    if (-not [IO.File]::Exists((Join-Path $root 'Game.exe')) -or (Test-ReparsePoint $root)) {
        throw 'Selecciona la carpeta de CHAOS;CHILD que contiene Game.exe.'
    }
    foreach ($process in @(Get-Process -Name Game, LauncherC0, Launcher -ErrorAction SilentlyContinue)) {
        if ($process.Path -and $process.Path.StartsWith($root + '\', [StringComparison]::OrdinalIgnoreCase)) {
            throw 'Cierra el juego y su lanzador antes de continuar.'
        }
    }
    return $root
}

function Assert-ValidHashes($hashes) {
    foreach ($hash in $hashes) {
        if ($hash -isnot [string] -or $hash -cnotmatch $hashPattern) { throw 'SHA-256 no valido.' }
    }
}

function Get-ManagedFiles($state) {
    $files = @{}
    foreach ($entry in $state.files) {
        if ($entry.path -cnotin $targets -or $files.ContainsKey($entry.path)) {
            throw 'El estado del instalador es incorrecto.'
        }
        Assert-ValidHashes @($entry.original, $entry.installed)
        Assert-Hash (Get-Blob $entry.original) $entry.original
        $files[$entry.path] = $entry
    }
    if ($state.installed -and $files.Count -ne $targets.Count) { throw 'El respaldo esta incompleto.' }
    return $files
}

function Get-CurrentHash($name, $original, $installed) {
    $current = Get-Hash (Join-LocalPath $cozRoot $name)
    if (-not $current -or $current -notin @($original, $installed)) {
        throw "Archivo ausente o incompatible con CoZ $cozVersion y el respaldo registrado: $name"
    }
    return $current
}

function Register-Change($changes, $name, $before, $after) {
    if ($before -ne $after) {
        Save-Blob (Join-LocalPath $cozRoot $name) $before
        $changes.Add(@{path = $name; before = $before; after = $after})
    }
}

function Install-Distribution($managed, $changes, $next) {
    $manifestPath = Join-LocalPath $packageRoot 'manifest.json'
    if (-not [IO.File]::Exists($manifestPath)) { throw 'Falta manifest.json. Extrae todo el ZIP del instalador.' }
    $manifest = Read-Json $manifestPath
    if ($manifest.schema -ne 1 -or $manifest.steamAppId -cne $appId -or $manifest.coz -cne $cozVersion -or
        $manifest.version -cnotmatch '\A[0-9]+\.[0-9]+\.[0-9]+(?:-[A-Za-z0-9.-]+)?\z' -or
        @($manifest.files).Count -ne $targets.Count) { throw 'Paquete de CHAOS;CHILD Steam incompatible.' }
    $patch = Join-LocalPath $cozRoot 'patchdef.json'
    if (-not [IO.File]::Exists($patch) -or (Read-Json $patch).patchVersion -cne $cozVersion) {
        throw "Se requiere Committee of Zero $cozVersion para Steam."
    }

    $decoder = Join-LocalPath $packageRoot 'installer/xdelta3.exe'
    Assert-ValidHashes @($manifest.xdeltaSha256)
    Assert-Hash $decoder $manifest.xdeltaSha256
    $paths = @{}
    $members = @{}
    $entries = @(foreach ($entry in $manifest.files) {
        $name = $entry.path
        if ($name -cnotin $targets -or $paths.ContainsKey($name) -or $entry.delta -isnot [string] -or
            $entry.delta -cnotmatch '\Adelta/[0-9]{2}\.vcdiff\z' -or $members.ContainsKey($entry.delta)) {
            throw 'Entrada incorrecta o duplicada en el manifiesto.'
        }
        $paths[$name] = $true
        $members[$entry.delta] = $true
        Assert-ValidHashes @($entry.base, $entry.result, $entry.sha256)
        $previous = $managed[$name]
        if ($previous -and $previous.original -cne $entry.base) { throw "Base de respaldo incompatible: $name" }
        $installed = if ($previous) { $previous.installed }
        $current = Get-CurrentHash $name $entry.base $installed
        $deltaPath = Join-LocalPath $packageRoot $entry.delta
        Assert-Hash $deltaPath $entry.sha256
        @{entry = $entry; before = $current; deltaPath = $deltaPath}
    })

    $next.installed = $true
    $next.version = $manifest.version
    $expected = @{}
    $next.files = @(foreach ($item in $entries) {
        $entry = $item.entry
        if ($item.before -eq $entry.base) { Save-Blob (Join-LocalPath $cozRoot $entry.path) $entry.base }
        if ($item.before -ne $entry.result) {
            $inputFile = Join-LocalPath $stateDir 'entrada.vcdiff'
            $outputFile = Join-LocalPath $stateDir 'salida'
            [IO.File]::Copy($item.deltaPath, $inputFile)
            try {
                Assert-Hash $inputFile $entry.sha256
                # Xdelta recibe rutas ASCII relativas, incluso si el perfil tiene caracteres Unicode.
                $oldXd = [Environment]::GetEnvironmentVariable('XDELTA', 'Process')
                Push-Location -LiteralPath $stateDir
                try {
                    [Environment]::SetEnvironmentVariable('XDELTA', $null, 'Process')
                    & $decoder -D -d -R -s ("originales/" + $entry.base) 'entrada.vcdiff' 'salida' | Out-Host
                    if ($LASTEXITCODE -ne 0) { throw "No se pudo reconstruir $($entry.path)." }
                } finally {
                    [Environment]::SetEnvironmentVariable('XDELTA', $oldXd, 'Process')
                    Pop-Location
                }
                Save-Blob $outputFile $entry.result
            } finally {
                [IO.File]::Delete($inputFile)
                [IO.File]::Delete($outputFile)
            }
            Register-Change $changes $entry.path $item.before $entry.result
        }
        $expected[$entry.path] = $entry.result
        @{path = $entry.path; original = $entry.base; installed = $entry.result}
    })
    Complete-Transaction $next $changes $expected
    Write-Output "Traduccion $($next.version) instalada y verificada. Inicia el juego desde Steam."
}

function Restore-Distribution($managed, $changes, $next) {
    if (-not $managed.Count) {
        Write-Output 'El instalador no tiene una traduccion registrada para esta carpeta.'
        return
    }
    $expected = @{}
    foreach ($name in $targets) {
        $entry = $managed[$name]
        $current = Get-CurrentHash $name $entry.original $entry.installed
        Register-Change $changes $name $current $entry.original
        $expected[$name] = $entry.original
    }
    Complete-Transaction $next $changes $expected
    [IO.File]::Delete($ownerFile)
    Write-Output "Archivos de Committee of Zero $cozVersion restaurados y verificados. El respaldo sigue disponible."
}

function Clear-TemporaryBlobs($keep) {
    $blobDir = Join-LocalPath $stateDir 'originales'
    foreach ($file in [IO.Directory]::EnumerateFiles($blobDir)) {
        $name = [IO.Path]::GetFileName($file)
        if ($name -cmatch '^([0-9a-f]{64})\.new$' -or ($name -cmatch $hashPattern -and $name -notin $keep)) {
            [IO.File]::Delete($file)
        }
    }
}

try {
    $gameRoot = Get-GamePath $Juego
    $cozRoot = Join-LocalPath $gameRoot 'languagebarrier'
    if (-not [IO.Directory]::Exists($cozRoot)) { throw "Instala Committee of Zero $cozVersion para Steam." }
    if (-not $Paquete) { $Paquete = Split-Path -LiteralPath $PSScriptRoot }
    $packageRoot = [IO.Path]::GetFullPath($Paquete).TrimEnd('\')
    $stateRoot = [IO.Path]::GetFullPath($EstadoLocal).TrimEnd('\')
    if ($stateRoot -eq $gameRoot -or $stateRoot.StartsWith($gameRoot + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'El respaldo debe estar fuera de la carpeta del juego.'
    }
    $identity = Get-GameIdentity $gameRoot
    $gameLock = Join-LocalPath $gameRoot 'CC-ES-instalador.lock'
    $lock = [IO.FileStream]::new($gameLock, [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite,
        [IO.FileShare]::None, 4096, [IO.FileOptions]::DeleteOnClose)
    try {
        [void][IO.Directory]::CreateDirectory($stateRoot)
        if (Test-ReparsePoint $stateRoot) { throw 'Selecciona una carpeta real para el respaldo.' }
        $stateDir = Join-LocalPath $stateRoot $identity
        $ownerFile = Join-LocalPath $gameRoot 'CC-ES-estado.json'
        if ([IO.File]::Exists($ownerFile)) {
            $owner = Read-Json $ownerFile
            if ($owner.identity -ne $identity) { throw 'El estado corresponde a otra copia fisica del juego.' }
            if ($owner.state -ne $stateDir) { throw "Esta instalacion usa otro respaldo: $($owner.state)" }
            if (-not [IO.Directory]::Exists($stateDir)) { throw "Falta el respaldo de esta instalacion: $stateDir" }
        }
        [void][IO.Directory]::CreateDirectory($stateDir)
        $stateFile = Join-LocalPath $stateDir 'estado.json'
        $pendingFile = Join-LocalPath $stateDir 'pendiente.json'
        [void][IO.Directory]::CreateDirectory((Join-LocalPath $stateDir 'originales'))
        Undo-Pending
        [IO.File]::Delete((Join-LocalPath $stateDir 'entrada.vcdiff'))
        [IO.File]::Delete((Join-LocalPath $stateDir 'salida'))
        $state = if ([IO.File]::Exists($stateFile)) { Read-Json $stateFile } else { @{installed = $false; files = @()} }
        $managed = if ($state.installed) { Get-ManagedFiles $state } else { @{} }
        $changes = [Collections.Generic.List[object]]::new()
        $next = @{id = [guid]::NewGuid().ToString('N'); installed = $false; files = @($state.files)}
        if ($Accion -eq 'Instalar') { Install-Distribution $managed $changes $next }
        else { Restore-Distribution $managed $changes $next }
        if (-not [IO.File]::Exists($pendingFile)) {
            try { Clear-TemporaryBlobs @($next.files | ForEach-Object { $_.original }) }
            catch { Write-Warning "No se pudieron retirar archivos temporales: $_" }
        }
    } finally { $lock.Dispose() }
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
