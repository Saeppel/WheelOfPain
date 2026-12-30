$ErrorActionPreference = 'Stop'
$toc = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'WheelOfPain/WheelOfPain.toc') -Raw -Encoding UTF8
if ($toc -notmatch '(?m)^## Version:\s*(\d+\.\d+\.\d+)\s*$') { throw 'TOC-Version fehlt.' }
$version = $Matches[1]
$folder = Join-Path $PSScriptRoot 'Changelogs'
$file = Join-Path $folder "Changelog-$version.md"
$notes = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'RELEASES.md') -Raw -Encoding UTF8
$section = $notes -split '(?m)(?=^## )' | Where-Object { $_ -match "^## $([regex]::Escape($version))(?=\s|$)" }
if (@($section).Count -gt 1) { throw "Doppelter Abschnitt fuer $version." }
$exists = Test-Path -LiteralPath $file
if ($section -notmatch '(?m)^### CurseForge \((Beta|Alpha|Release)\)[ \t]*\r?$') {
    # Older, hand-written changelogs have no source section.
    if ($exists) { return }
    Write-Warning "Keine englischen CurseForge-Notizen fuer $version in RELEASES.md."
    return
}
$stage = $Matches[1]
$body = (($section -split '(?m)^### CurseForge \(.+?\)\r?$',2)[1] -split '(?m)^#{1,3} ',2)[0]
$items = @($body -split '\r?\n' | Where-Object { $_ -match '^- \S' } | Select-Object -Unique)
if (!$items.Count) { Write-Warning "Keine Changelog-Eintraege fuer $version."; return }
[void][IO.Directory]::CreateDirectory($folder)
$utf8 = [Text.UTF8Encoding]::new($false)
if (!$exists) {
    [IO.File]::WriteAllText($file,"# Wheel of Pain $version ($stage)`n`n"+($items -join "`n")+"`n",$utf8)
} else {
    # Append only. Never rewrite a manually edited release description.
    $current = [IO.File]::ReadAllText($file)
    $lines = $current -split '\r?\n'
    $new = @($items | Where-Object { $lines -notcontains $_ })
    if (!$new.Count) { return }
    $separator = if ($current.EndsWith("`n")) { '' } else { "`n" }
    [IO.File]::AppendAllText($file,$separator+($new -join "`n")+"`n",$utf8)
}
Write-Output "Changelog aktualisiert: $file"
