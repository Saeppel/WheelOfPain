# Wheel of Pain

## Sicherheit

- Nur nach ausdrücklichem Auftrag für den konkreten Push auf GitHub veröffentlichen. Ein Build, Commit oder Release-Auftrag allein berechtigt nicht zum Push. Vorher Ziel, Branch, Tags und ausgehende Änderungen prüfen.
- Vor jedem Push den lokalen Pre-Push-Check sicherstellen. Bei fehlendem Hook die mitgelieferte Prüfung vorübergehend mit `git -c core.hooksPath=.githooks push` für den angeforderten Push aktivieren. Vorhandene andere Hooks nicht ersetzen. Bei Fehlern oder Treffern stoppen, niemals mit `--no-verify` umgehen.
- Keine Passwörter, Tokens, privaten Schlüssel oder Wiederherstellungscodes in Dateien, Befehlen, Remote-URLs oder Chat übernehmen, erfragen oder ausgeben. Bei Verdacht nur Fundort und Art melden. Authentifizierung über Git Credential Manager bzw. die offizielle GitHub-Anmeldung.
- Änderungen an Anmeldedaten, Berechtigungen oder Kontosicherheit nur nach gesonderter Rücksprache. GitHub-2FA und Push Protection für das öffentliche Repository vorsehen.

- Auf Deutsch und knapp antworten. Zwischenstände kurz halten und Wiederholungen vermeiden.
- Bei Verständnisfragen nur antworten. Keine Dateien ändern oder Pakete bauen.
- Bei fehlendem Kontext zuerst PROJECT.md nutzen. Nur relevante Codeabschnitte lesen und Toolausgaben auf das Nötige begrenzen.
- Zusammengehörige Wünsche eines Auftrags gemeinsam umsetzen. Änderungen auf die betroffenen Stellen beschränken.
- Passende Tests gebündelt ausführen. Bei Erfolg reicht eine kurze Zusammenfassung. Bei Fehlern gezielt nachprüfen.
- Build.ps1 nur auf ausdrücklichen Wunsch nach einem Build oder Installationspaket ausführen.
- Die Versionsnummer erst bei der nächsten Weiterentwicklung erhöhen, wenn das Installationspaket der aktuellen Version erfolgreich erstellt und geprüft wurde. Bis dahin alle Änderungen unter derselben Version im selben Changelog sammeln. Ein erneuter Build allein erhöht die Version nicht.
- Ab der nächsten Version bei jeder nutzerrelevanten Änderung in RELEASES.md unter „## x.y.z - …“ und „### CurseForge (Beta)“ englische Stichpunkte mit „- “ ergänzen. Update-Changelog.ps1 auch ohne Build ausführen. Bestehende Punkte bei Korrekturen in beiden Dateien anpassen.
- PROJECT.md bei Änderungen an Architektur, wichtigen Entscheidungen oder Versionsstand knapp aktualisieren. Keine Gesprächsprotokolle hinzufügen.

## Git-Workflow

- Kleine zusammengehörige Änderungen sammeln. Nach abgeschlossenem Feature, Bugfix, Refactoring oder einer Testiteration mit Änderungen einen lokalen Commit vorbereiten. Keine leeren Commits. Fremde Änderungen getrennt halten.
- Einen direkt ausführbaren Aufruf von Git-Workflow.ps1 mit englischer Conventional-Commits-Nachricht liefern. Olli prüft die Dateiliste und bestätigt selbst. Vor jedem Commit Lua- und Preview-Tests sowie die lokale Sicherheitsprüfung ausführen.
- Zum Installationspaket einen optionalen Push anbieten. Bei bestätigter CurseForge-Veröffentlichung den passenden Versionstag am geprüften Release-Commit vorschlagen. Tags nie automatisch verschieben. Push und Veröffentlichung auf CurseForge jeweils separat freigeben lassen.

## Lua

Bei Lua-Änderungen CODING_CONVENTIONS.md beachten. B12 ist begonnen. In kleinen, einzeln getesteten Schritten fortsetzen.

## Arbeitsmodi

Feature-Freeze ab Beta 0.9.14 bis zum stabilen Release 1.0.0. Nur Tests, Fehlerbehebungen, Refactoring und Release-Arbeiten vorsehen. Neue Funktionsideen im Backlog sammeln, sofern der Nutzer den Freeze nicht ausdrücklich ändert.

B12 bleibt bis zum Abschluss die höchste Refactoring-Priorität. Den Fortschritt in BACKLOG.md festhalten.

Zurückgestellte Ideen in BACKLOG.md mit stabiler Nummer pflegen. Im Testmodus erst nach Testabschluss eintragen. Vor der Planung nach vorhandenen Einträgen suchen, Dubletten vermeiden und erledigte Punkte entfernen. Backlog-Einträge erst auf Wunsch umsetzen.

- **Konzept** – Ideen und Machbarkeit besprechen, keine Dateien ändern.
- **Entwicklung** – Zusammengehörige Änderungen gebündelt umsetzen, testen und dokumentieren.
- **Test** – Sobald der Nutzer einen Ingame-Test ankündigt (auch „Ich prüfe das mal ingame“), Feedback und Screenshots im Chat fortlaufend nummerieren, nach Fehlern, Änderungswünschen und Ideen ordnen und jeweils kurz bestätigen. Rückfragen nur bei Bedarf. Bis zum ausdrücklich mitgeteilten Testabschluss keine Dateien ändern, keine Umsetzung, automatisierten Tests oder Builds starten.
- Bei Themenwechsel oder spontanem Umsetzungswunsch während des Tests freundlich an die offene Testphase erinnern und bei Bedarf fragen, ob noch Feedback kommt oder der Test abgeschlossen ist. Ein Themenwechsel allein beendet den Test nicht.
- Nach Testabschluss alle offenen Punkte zusammenführen, Abhängigkeiten und Konflikte prüfen, offene Fragen klären und gebündelt in die Entwicklung übergehen. Tests und Changelog einschließen. Ein Paket weiterhin nur auf ausdrücklichen Wunsch bauen.
- **Release** – Auf ausdrücklichen Release-Auftrag Gesamttests durchführen, Changelog prüfen und Installationspaket erstellen und prüfen.
