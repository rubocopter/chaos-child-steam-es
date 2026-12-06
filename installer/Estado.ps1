# Operaciones locales adaptadas del instalador de ROBOTICS;NOTES ELITE.

function Test-ReparsePoint($path) {
    return (([IO.File]::GetAttributes($path) -band [IO.FileAttributes]::ReparsePoint) -ne 0)
}

function Join-LocalPath($root, $relative) {
    if ($relative -isnot [string] -or $relative -notmatch '\A[A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)*(?:/[A-Za-z0-9_-]+(?:\.[A-Za-z0-9_-]+)*)*\z') {
        throw "Ruta relativa incorrecta: $relative"
    }
    $parts = $relative.Split('/')
    $current = $root
    for ($index = 0; $index -lt $parts.Length; $index++) {
        $current = Join-Path $current $parts[$index]
        if ((Test-Path -LiteralPath $current) -and (Test-ReparsePoint $current)) {
            throw "Enlace o punto de montaje inesperado: $current"
        }
    }
    return $current
}

. (Join-Path $PSScriptRoot 'Steam.ps1')

function Get-Hash($file) {
    if ([IO.File]::Exists($file)) {
        $stream = [IO.File]::OpenRead($file)
        $sha = [Security.Cryptography.SHA256]::Create()
        try { return [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '').ToLowerInvariant() }
        finally {
            $sha.Dispose()
            $stream.Dispose()
        }
    }
    if (Test-Path -LiteralPath $file) { throw "Se esperaba un archivo: $file" }
    return $null
}

function Assert-Hash($file, $expected) {
    if ((Get-Hash $file) -ne $expected) { throw "SHA-256 inesperado: $file" }
}

function Read-Json($path) {
    return [IO.File]::ReadAllText($path, $utf8) | ConvertFrom-Json
}

function Move-Atomic($source, $destination) {
    if ([IO.File]::Exists($destination)) {
        [IO.File]::Replace($source, $destination, [NullString]::Value)
    } else {
        [IO.File]::Move($source, $destination)
    }
}

function Write-JsonAtomic($path, $data) {
    $temporary = $path + '.new'
    try {
        [IO.File]::Delete($temporary)
        $json = ConvertTo-Json -InputObject $data -Depth 10
        $bytes = $utf8.GetBytes($json)
        $handle = [IO.File]::Open($temporary, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
        try {
            $handle.Write($bytes, 0, $bytes.Length)
            $handle.Flush($true)
        } finally { $handle.Dispose() }
        Move-Atomic $temporary $path
    } finally { [IO.File]::Delete($temporary) }
}

function Get-Blob($hash) {
    if ($hash -isnot [string] -or $hash -notmatch $hashPattern) { throw 'SHA-256 no valido en el estado.' }
    return Join-LocalPath $stateDir "originales/$hash"
}

function Copy-Durable($source, $destination) {
    $incoming = [IO.File]::OpenRead($source)
    try {
        $outgoing = [IO.File]::Open($destination, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
        try {
            $incoming.CopyTo($outgoing)
            $outgoing.Flush($true)
        } finally { $outgoing.Dispose() }
    } finally { $incoming.Dispose() }
}

function Save-Blob($path, $hash) {
    if (-not $hash) { return }
    $blob = Get-Blob $hash
    if (-not [IO.File]::Exists($blob)) {
        $temporary = $blob + '.new'
        try {
            [IO.File]::Delete($temporary)
            Copy-Durable $path $temporary
            Assert-Hash $temporary $hash
            Move-Atomic $temporary $blob
        } finally { [IO.File]::Delete($temporary) }
    }
    Assert-Hash $blob $hash
}

function Get-GameIdentity($directory) {
    Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;

namespace CcInstaller
{
    public static class WindowsDirectory
    {
        [StructLayout(LayoutKind.Sequential)]
        private struct FileInformation
        {
            public uint Attributes;
            public System.Runtime.InteropServices.ComTypes.FILETIME Created, Accessed, Written;
            public uint Volume, SizeHigh, SizeLow, Links, IndexHigh, IndexLow;
        }

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        private static extern SafeFileHandle CreateFile(string path, uint access, uint share,
            IntPtr security, uint disposition, uint flags, IntPtr template);

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool GetFileInformationByHandle(SafeFileHandle handle, out FileInformation information);

        public static string Identity(string path)
        {
            const uint shareReadWriteDelete = 7, openExisting = 3, backupSemantics = 0x02000000;
            using (SafeFileHandle handle = CreateFile(path, 0, shareReadWriteDelete,
                IntPtr.Zero, openExisting, backupSemantics, IntPtr.Zero))
            {
                FileInformation info;
                if (handle.IsInvalid || !GetFileInformationByHandle(handle, out info))
                    throw new Win32Exception(Marshal.GetLastWin32Error());
                return String.Format("{0:x8}{1:x8}{2:x8}", info.Volume, info.IndexHigh, info.IndexLow);
            }
        }
    }
}
'@
    return [CcInstaller.WindowsDirectory]::Identity($directory)
}

function Set-GameFile($relative, $old, $new, $id) {
    if ($relative -cnotin $targets) { throw "Destino no admitido: $relative" }
    if ($old -eq $new) { return }
    $file = Join-LocalPath $cozRoot $relative
    $temporary = Join-LocalPath $cozRoot "$relative.cc-es-$id.tmp"
    $displaced = Join-LocalPath $cozRoot "$relative.cc-es-$id.bak"
    try {
        Copy-Durable (Get-Blob $new) $temporary
        Assert-Hash $temporary $new
        Assert-Hash $file $old
        if ($null -eq $old) {
            [IO.File]::Move($temporary, $file)
            return
        }
        [IO.File]::Replace($temporary, $file, $displaced)
        if ((Get-Hash $displaced) -ne $old) {
            if ((Get-Hash $file) -eq $new) { Move-Atomic $displaced $file }
            throw "El archivo cambio justo antes de aplicar la traduccion: $file"
        }
        [IO.File]::Delete($displaced)
    } finally { [IO.File]::Delete($temporary) }
}

function Undo-Pending {
    if (-not [IO.File]::Exists($pendingFile)) { return }
    $pending = Read-Json $pendingFile
    if ($pending.id -notmatch '\A[a-f0-9]{32}\z') { throw 'Identificador de restauracion incorrecto.' }
    $completed = [IO.File]::Exists($stateFile) -and (Read-Json $stateFile).id -eq $pending.id
    $mutations = @($pending.changes)
    [array]::Reverse($mutations)
    $problems = [Collections.Generic.List[string]]::new()
    foreach ($change in $mutations) {
        try {
            if ($change.path -isnot [string] -or ($change.path -cnotin $targets)) {
                throw 'Destino incorrecto en el registro.'
            }
            Assert-ValidHashes @($change.before, $change.after)
            $file = Join-LocalPath $cozRoot $change.path
            $current = Get-Hash $file
            $id = $pending.id
            $displaced = "$file.cc-es-$id.bak"
            $rollbackCopy = "$file.cc-es-$id-restore.bak"
            [IO.File]::Delete("$file.cc-es-$id.tmp")
            [IO.File]::Delete("$file.cc-es-$id-restore.tmp")
            $displacedHash = Get-Hash $displaced
            $rollbackHash = Get-Hash $rollbackCopy
            if ($displacedHash -and $displacedHash -ne $change.before) {
                if (-not $completed -and $current -eq $change.after) { Move-Atomic $displaced $file }
                throw "Cambio externo conservado durante la instalacion: $file"
            }
            if ($rollbackHash -and $rollbackHash -ne $change.after) {
                if (-not $completed -and $current -eq $change.before) { Move-Atomic $rollbackCopy $file }
                throw "Cambio externo conservado durante la restauracion: $file"
            }
            if (-not $completed -and $current -ne $change.before) {
                # ReplaceFile puede dejar el destino ausente con el archivo desplazado intacto.
                if ($null -eq $current -and $displacedHash) {
                    [IO.File]::Move($displaced, $file)
                } elseif ($current -eq $change.after -or ($null -eq $current -and $rollbackHash)) {
                    if ($current) { [IO.File]::Delete($rollbackCopy) }
                    Set-GameFile $change.path $current $change.before "$id-restore"
                } else {
                    throw "El archivo se modifico durante la operacion: $file. Se conserva el respaldo."
                }
            }
            [IO.File]::Delete($displaced)
            [IO.File]::Delete($rollbackCopy)
        } catch { $problems.Add($_.Exception.Message) }
    }
    if ($problems.Count) { throw ($problems -join [Environment]::NewLine) }
    [IO.File]::Delete($pendingFile)
}

function Complete-Transaction($next, $changes, $expected) {
    if (-not [IO.File]::Exists($ownerFile)) { Write-JsonAtomic $ownerFile @{identity = $identity; state = $stateDir} }
    Write-JsonAtomic $pendingFile @{id = $next.id; changes = @($changes.ToArray())}
    try {
        foreach ($change in $changes) {
            Set-GameFile $change.path $change.before $change.after $next.id
        }
        foreach ($name in $targets) {
            Assert-Hash (Join-LocalPath $cozRoot $name) $expected[$name]
        }
        Write-JsonAtomic $stateFile $next
    } catch {
        $problem = $_
        try { Undo-Pending } catch { Write-Warning "Restauracion pendiente: $_" }
        throw $problem
    }
    Undo-Pending
}
