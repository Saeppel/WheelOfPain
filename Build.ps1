# Erstellt ein versionsbezogenes ZIP direkt aus der TOC-Datei.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.IO.Compression

$name = 'WheelOfPain'
$source = Join-Path $PSScriptRoot $name
$toc = "$name.toc"
$lines = Get-Content -LiteralPath (Join-Path $source $toc) -Encoding UTF8
$version = $null
$files = @($toc, 'Icon.tga')
foreach ($line in $lines) {
    $entry = $line.Trim()
    if ($entry -match '^## Version:\s*([0-9]+\.[0-9]+\.[0-9]+)$') {
        $version = $Matches[1]
    }
    if (!$entry -or $entry.StartsWith('#')) { continue }
    if ($entry -notmatch '^[\w.-]+\.(lua|xml)$' -or $files -contains $entry) {
        throw "Ungueltiger oder doppelter TOC-Eintrag: $entry"
    }
    $files += $entry
}
if (!$version -or $files.Count -lt 3) { throw 'Version oder Addon-Dateien fehlen.' }

foreach ($pack in @('Forge','Arcane')) {
    foreach ($event in 'join enter leave ready death start tick result lucky pass again all own master'.Split(' ')) {
        $files += "Sounds/$pack/$event.ogg"
        foreach ($level in 25,50,75) { $files += "Sounds/$pack/$level/$event.ogg" }
    }
}
$dist = Join-Path $PSScriptRoot 'dist'
[void][IO.Directory]::CreateDirectory($dist)
$output = Join-Path $dist "$name-$version.zip"
$temp = Join-Path $dist ([IO.Path]::GetRandomFileName())
try {
    $zip = [IO.Compression.ZipFile]::Open($temp, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $files) {
            $path = Join-Path $source $file
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $path, "$name/$file")
        }
    } finally { $zip.Dispose() }

    $zip = [IO.Compression.ZipFile]::OpenRead($temp)
    try {
        foreach ($file in $files) {
            $entry = $zip.GetEntry("$name/$file")
            if (!$entry -or !$entry.Length) { throw "Fehlende oder leere Datei: $file" }
            $stream = $entry.Open()
            try { $hash = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
            finally { $stream.Dispose() }
            if ($hash -ne (Get-FileHash -LiteralPath (Join-Path $source $file) -Algorithm SHA256).Hash) {
                throw "Pruefsumme stimmt nicht: $file"
            }
        }
    } finally { $zip.Dispose() }
    & (Join-Path $PSScriptRoot 'Update-Changelog.ps1')
    Move-Item -LiteralPath $temp -Destination $output -Force
    Write-Output "Installationspaket geprueft: $output"
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
}
