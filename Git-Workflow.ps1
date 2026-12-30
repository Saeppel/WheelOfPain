[CmdletBinding()]
param(
    [ValidatePattern('^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-zA-Z0-9._/-]+\))?!?: \S[^\r\n"]*$')]
    [string]$Message,
    [switch]$Push
)

$ErrorActionPreference = 'Stop'
function Invoke-ProjectGit {
    & git @args
    if ($LASTEXITCODE -ne 0) { throw 'Git-Befehl fehlgeschlagen.' }
}

function Assert-PushTarget {
    $urls = @(Invoke-ProjectGit remote get-url --push --all origin)
    if ($urls.Count -ne 1 -or $urls[0] -cne 'https://github.com/Saeppel/WheelOfPain.git') {
        throw 'Unerwartetes Push-Ziel. Bitte origin lokal pruefen.'
    }
    if ((Invoke-ProjectGit config --get core.hooksPath) -cne '.githooks') {
        throw 'Hook-Konfiguration pruefen. Siehe SECURITY.md.'
    }
}

Push-Location $PSScriptRoot
try {
    if (!$Message -and !$Push) { throw 'Bitte -Message oder -Push angeben.' }
    if ((Invoke-ProjectGit branch --show-current) -cne 'main') { throw 'Nur auf main ausfuehren.' }
    foreach ($state in 'MERGE_HEAD','CHERRY_PICK_HEAD','REVERT_HEAD','rebase-merge','rebase-apply') {
        if (Test-Path (Invoke-ProjectGit rev-parse --git-path $state)) { throw 'Laufenden Git-Vorgang abschliessen.' }
    }
    if ($Push) { Assert-PushTarget }
    if (Invoke-ProjectGit diff --cached --name-only) { throw 'Index bereits belegt. Bitte separat pruefen.' }
    $changes = @(Invoke-ProjectGit status --porcelain=v1 -uall)
    if ($changes.Count) {
        if (!$Message) { throw 'Offene Aenderungen. Bitte zuerst committen.' }
        $changes | Out-Host
        Write-Host "Alle angezeigten Aenderungen auf main committen? $Message"
        if ((Read-Host 'Mit ja bestaetigen') -ne 'ja') { return }
        & ./Tests/Test.ps1
        & node Tests/preview.cjs
        if ($LASTEXITCODE -ne 0) { throw 'Preview-Test fehlgeschlagen.' }
        $current = @(Invoke-ProjectGit status --porcelain=v1 -uall)
        if (($current -join "`n") -cne ($changes -join "`n")) { throw 'Dateiliste geaendert. Neu starten.' }
        Invoke-ProjectGit add -A -- .
        $Message | & node .githooks/pre-push --check-index
        if ($LASTEXITCODE -ne 0) { throw 'Index pruefen. Kein Commit erstellt.' }
        Invoke-ProjectGit commit -m $Message
    } else { Write-Host 'Keine offenen Aenderungen.' }

    if ($Push) {
        $tip = Invoke-ProjectGit rev-parse HEAD
        Invoke-ProjectGit merge-base --is-ancestor origin/main $tip
        if ($tip -eq (Invoke-ProjectGit rev-parse origin/main)) { Write-Host 'Keine neuen Commits.'; return }
        & node .githooks/pre-push --check
        if ($LASTEXITCODE -ne 0) { throw 'Historienpruefung fehlgeschlagen.' }
        Write-Host 'GitHub Saeppel/WheelOfPain -> main (ohne Tags), seit lokalem origin/main'
        Invoke-ProjectGit log --oneline --stat "origin/main..$tip"
        if ((Read-Host 'Zum Veroeffentlichen push eingeben') -ne 'push') { return }
        Assert-PushTarget
        Invoke-ProjectGit push --no-follow-tags origin "${tip}:refs/heads/main"
    }
} finally {
    Pop-Location
}
