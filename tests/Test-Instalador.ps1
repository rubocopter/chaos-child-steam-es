param([Parameter(Mandatory = $true)][string]$Xdelta)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$root = Join-Path ([IO.Path]::GetTempPath()) ('CC ES pruebas ' + [guid]::NewGuid().ToString('N'))
$game = Join-Path $root 'CHAOS;CHILD [prueba]'
$coz = Join-Path $game 'languagebarrier'
$state = Join-Path $root 'Estado local'
$package = Join-Path $root 'Paquete'
$names = @('c0data.mpk', 'enscript.mpk', 'FONT_B.dds', 'font-outline_B.dds', 'patchdef.json',
    'subs/cc_ed001a_tlonly.ass', 'subs/cc_ed002a_tlonly.ass', 'subs/lq_cc_ed001a.bk2.ass',
    'subs/lq_cc_ed002a.bk2.ass', 'subs/lq_movie_op.bk2.ass', 'subs/lq_movie_op2.bk2.ass',
    'subs/movie_op2_tlonly.ass', 'subs/movie_op_tlonly.ass', 'widths.bin')

function Hash($path) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() }

function Invoke-Distribution($action, [string]$expectedError = '') {
    $launcher = Join-Path $package "$action.cmd"
    if (-not [IO.File]::Exists($launcher)) { throw "Missing launcher: $launcher" }
    $ErrorActionPreference = 'Continue'
    $result = & $launcher -Juego $game -EstadoLocal $state 2>&1
    if ($expectedError) {
        if ($LASTEXITCODE -eq 0 -or ($result | Out-String) -notmatch $expectedError) {
            throw "Expected failure matching '$expectedError', received: $result"
        }
    } elseif ($LASTEXITCODE -ne 0) {
        throw "Expected $action to succeed, received: $result"
    }
}

function Assert-Files($expected) {
    foreach ($name in $names) {
        if ((Hash (Join-Path $coz $name)) -ne $expected[$name]) { throw "Unexpected contents: $name" }
    }
}

function Set-InterruptedChange($id, $before, $after) {
    @{id = $id; changes = @(@{path = 'enscript.mpk'; before = $before; after = $after})} |
        ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $recovery -Encoding UTF8
}

function New-Package($version) {
    $files = @(for ($i = 0; $i -lt $names.Count; $i++) {
        $name = $names[$i]
        $output = Join-Path $root 'translated'
        $member = 'delta/{0:00}.vcdiff' -f $i
        $delta = Join-Path $package $member
        $text = if ($name -eq 'patchdef.json') { '{"patchVersion":"2.2.0","version":"' + $version + '"}' }
            else { "Traduccion $version $name" }
        [IO.File]::WriteAllText($output, $text)
        & $decoder -D -f -e -A -s (Join-Path $original $name) $output $delta
        if ($LASTEXITCODE -ne 0) { throw 'Fixture encoding failed' }
        @{path = $name; base = $base[$name]; result = (Hash $output); delta = $member; sha256 = (Hash $delta)}
    })
    @{schema = 1; steamAppId = '970570'; coz = '2.2.0'; version = $version; files = $files; xdeltaSha256 = (Hash $decoder)} |
        ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $package 'manifest.json') -Encoding UTF8
    $hashes = @{}
    foreach ($entry in $files) { $hashes[$entry.path] = $entry.result }
    return $hashes
}

try {
    $original = Join-Path $root 'Original'
    $decoder = Join-Path $package 'installer/xdelta3.exe'
    foreach ($dir in @($coz, "$coz/subs", $original, "$original/subs", "$package/delta", "$package/installer")) {
        [void][IO.Directory]::CreateDirectory($dir)
    }
    foreach ($file in @('Instalar.cmd', 'Desinstalar.cmd', 'installer/Distribucion.ps1', 'installer/Estado.ps1', 'installer/Steam.ps1')) {
        [IO.File]::Copy((Join-Path $repo $file), (Join-Path $package $file))
    }
    [IO.File]::Copy((Resolve-Path -LiteralPath $Xdelta).Path, $decoder)
    [IO.File]::WriteAllText((Join-Path $game 'Game.exe'), '')
    [IO.File]::WriteAllText((Join-Path $game 'partida.bin'), 'Partida de prueba')
    $base = @{}
    foreach ($name in $names) {
        $text = if ($name -eq 'patchdef.json') { '{"patchVersion":"2.2.0"}' } else { "Base CoZ $name" }
        [IO.File]::WriteAllText((Join-Path $original $name), $text)
        [IO.File]::Copy((Join-Path $original $name), (Join-Path $coz $name))
        $base[$name] = Hash (Join-Path $original $name)
    }
    [void](New-Package '0.1.0')
    $target = Join-Path $coz 'enscript.mpk'
    [IO.File]::WriteAllText($target, 'Otro mod')
    Invoke-Distribution Instalar 'incompatible'
    if ([IO.File]::ReadAllText($target) -ne 'Otro mod') { throw 'External modification was overwritten' }
    [IO.File]::Copy((Join-Path $original 'enscript.mpk'), $target, $true)
    $damaged = Join-Path $package 'delta/13.vcdiff'
    [IO.File]::AppendAllText($damaged, 'Paquete danado')
    Invoke-Distribution Instalar 'SHA-256'
    Assert-Files $base
    $first = New-Package '0.1.0'
    Invoke-Distribution Instalar
    Assert-Files $first
    Invoke-Distribution Instalar
    Assert-Files $first
    $installedState = Get-ChildItem -LiteralPath $state -Recurse -Filter estado.json | Select-Object -First 1
    if (-not $installedState) { throw 'Missing installation state' }
    $recovery = Join-Path $installedState.DirectoryName 'pendiente.json'
    [IO.File]::Copy($target, (Join-Path $installedState.DirectoryName ('originales/' + $first['enscript.mpk'])))
    [IO.File]::Copy((Join-Path $original 'enscript.mpk'), $target, $true)
    Set-InterruptedChange ([guid]::NewGuid().ToString('N')) $first['enscript.mpk'] $base['enscript.mpk']
    Invoke-Distribution Instalar
    if ([IO.File]::Exists($recovery)) { throw 'Interrupted transaction was not cleared' }
    Assert-Files $first

    # ReplaceFile can displace the destination without moving the staged result into place.
    $interruptedId = [guid]::NewGuid().ToString('N')
    [IO.File]::Copy($target, (Join-Path $installedState.DirectoryName ('originales/' + $first['enscript.mpk'])))
    [IO.File]::Move($target, "$target.cc-es-$interruptedId.bak")
    Set-InterruptedChange $interruptedId $first['enscript.mpk'] $base['enscript.mpk']
    Invoke-Distribution Instalar
    Assert-Files $first

    # CoZ may have been reapplied after the translation committed, before the journal was cleared.
    $committedId = (Get-Content -LiteralPath $installedState.FullName -Raw | ConvertFrom-Json).id
    Set-InterruptedChange $committedId $base['enscript.mpk'] $first['enscript.mpk']
    [IO.File]::Copy((Join-Path $original 'enscript.mpk'), $target, $true)
    Invoke-Distribution Instalar
    Assert-Files $first

    $second = New-Package '0.2.0'
    Invoke-Distribution Instalar
    Assert-Files $second
    [IO.File]::WriteAllText($target, 'Otro mod')
    Invoke-Distribution Desinstalar 'incompatible'
    [IO.File]::WriteAllText($target, 'Traduccion 0.2.0 enscript.mpk')
    Move-Item -LiteralPath (Join-Path $package 'manifest.json') -Destination (Join-Path $root 'manifest-removed.json')
    Move-Item -LiteralPath (Join-Path $package 'delta') -Destination (Join-Path $root 'delta-removed')
    Invoke-Distribution Desinstalar
    Assert-Files $base
    Invoke-Distribution Desinstalar
    if ([IO.File]::ReadAllText((Join-Path $game 'partida.bin')) -ne 'Partida de prueba') { throw 'Save changed' }
    & {
        function Get-ItemPropertyValue { throw 'Missing Steam value' }
        . (Join-Path $repo 'installer/Steam.ps1')
        [void]@(Get-SteamGames '970570')
    }

    $steamRoot = Join-Path $root 'Steam'
    $library = Join-Path $root 'Steam Library'
    $gameInstall = Join-Path $library 'steamapps/common/CHAOS CHILD'
    foreach ($directory in @((Join-Path $steamRoot 'steamapps'), (Join-Path $library 'steamapps'), $gameInstall)) {
        [void][IO.Directory]::CreateDirectory($directory)
    }
    # Steam stores each Windows path separator as two backslashes in libraryfolders.vdf.
    $escapedSteamRoot = $steamRoot.Replace('\', '\\')
    $escapedLibrary = $library.Replace('\', '\\')
    $vdf = @"
"libraryfolders"
{
    "0"
    {
        "path" "$escapedSteamRoot"
    }
    "1"
    {
        "path" "$escapedLibrary"
    }
}
"@
    [IO.File]::WriteAllText((Join-Path $steamRoot 'steamapps/libraryfolders.vdf'), $vdf)
    $appManifest = @"
"AppState"
{
    "installdir" "CHAOS CHILD"
}
"@
    [IO.File]::WriteAllText((Join-Path $library 'steamapps/appmanifest_970570.acf'), $appManifest)
    [IO.File]::WriteAllText((Join-Path $gameInstall 'Game.exe'), '')
    $global:mockSteamRoot = $steamRoot
    try {
        $foundGames = & {
            function global:Get-ItemPropertyValue {
                [CmdletBinding()]
                param([string]$LiteralPath, [string]$Name)
                if ($LiteralPath -eq 'HKCU:\Software\Valve\Steam' -and $Name -eq 'SteamPath') {
                    return $global:mockSteamRoot
                }
                throw 'Missing Steam value'
            }
            . (Join-Path $repo 'installer/Steam.ps1')
            @(Get-SteamGames '970570')
        }
    } finally {
        Remove-Item Function:\global:Get-ItemPropertyValue -ErrorAction SilentlyContinue
        Remove-Variable mockSteamRoot -Scope Global -ErrorAction SilentlyContinue
    }
    if ($foundGames -notcontains $gameInstall) {
        throw "Steam secondary library was not detected: $foundGames"
    }
    Write-Output 'OK: install, update, reinstallation, interruption recovery, restore, compatibility and secondary Steam library checks'
} finally {
    if ([IO.Directory]::Exists($root)) {
        $resolved = (Resolve-Path -LiteralPath $root).Path
        if ($resolved -eq $root -and (Split-Path -Leaf $resolved) -match '^CC ES pruebas [a-f0-9]{32}$') {
            Remove-Item -LiteralPath $resolved -Recurse -Force
        }
    }
}
