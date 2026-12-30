# Wheel of Pain

WoW-Forever-Addon von Saeppel. Einstieg über /wop oder das Minimap-Icon. Deutsch und Englisch mit englischem Fallback.

## Stand

Lokale Entwicklung 0.9.17. 0.9.16 im Spiel T01–T22 bestanden, T23–T29 offen. B12 läuft in kleinen Schritten nach CODING_CONVENTIONS.md. Feature-Freeze bis 1.0.0. Referenz 0.9.15 im Zweiertest bestätigt (MP-01, Lobby-Sound, manuelle Drehung, identisches Ergebnis, Gruppenleiterwechsel). Todesfall und Kampfende im Dungeon noch offen.

Nach 1.0.0 folgen mit niedriger Priorität Retail und TBC Classic (B13 in BACKLOG.md).

## Wegweiser für WheelOfPain/

- Options.lua steuert Fenster, Reiter und Kampfminimierung. WheelEditor.lua verwaltet Entwürfe und Schließen-Dialog. SoundPage.lua und ParticipantPage.lua erstellen die jeweiligen Reiter. Die Teilnehmerseite aktualisiert auch die gemeinsame Statuszeile.

- Group.lua kapselt Gruppenkanal, Einheiten und Namensabgleich. Widgets.lua stellt gemeinsame UI-Elemente für Options.lua bereit. WheelDraft.lua kopiert Radentwürfe und verarbeitet Prozentangaben.

- WheelOfPain.toc legt Version und Ladereihenfolge fest. WheelOfPainDB speichert die Einstellungen.
- Core.lua verwaltet Befehle, Teilnehmer, Todesfälle, Warteschlange und Synchronisation. Der Master bestimmt Rad und Ergebnis. Die WoW-Gruppenleitung hat bei der automatischen Wahl Vorrang. Eine manuelle Übergabe ist möglich.
- Automatische Drehungen benötigen zwei aktive Spieler, außer im optionalen Solo-Modus. Zuschauer sehen das Rad ohne Strafrisiko. Pausierte und ausgeschlossene Spieler zählen nicht mit. Standardmäßig wartet das Rad bis zum Kampfende.
- Rules.lua enthält Gewichte, Sonderfelder, Ziehung und Radcodes. Netzwerkprotokoll 6 mit Kennung WoPain1 und Radexportformat sind unabhängig.
- Core.lua synchronisiert die Warteschlange und prüft Verbindungen per Bestätigung. /wop skip überspringt die nächste wartende Drehung. Strafenschutz und Countdown des Masters sind standardmäßig aus.
- Options.lua verwaltet sechs Reiter. Help.lua enthält die aufklappbare Hilfe. Die Danksagung bleibt auf Deutsch. Rules.lua legt drei Beispielräder nur bei leerer Radliste an. WHEEL6 übermittelt optional Radname und Einsatzorte des Spielleiters für die Statusanzeige. Display.lua zeichnet das Rad und die Auswahl zur Weitergabe. Minimap.lua verwaltet das Icon.
- Sounds.lua verwaltet lokale Soundpakete und Schalter. Sounds/ enthält Schmiede und Arkan mit je 14 eigenen OGG-Effekten in vier Lautstärkestufen. Kein Bonjwa-Audiomaterial.
- History.lua zeigt Historie und Rangliste nebeneinander mit Spielerfilter. Erfolge und persönliche Werte vergleichen aktuelle Sitzung, letzte Sitzung und Allzeit. Die Zähler bleiben beim Löschen der Historie erhalten. Locale.lua enthält die Übersetzungen.

## Entwicklung

Git-Workflow.ps1 bereitet auf main alle nicht ignorierten Änderungen bei leerer Staging Area vor. Beispiel `./Git-Workflow.ps1 -Message 'fix: prevent duplicate spins'`. Optional `-Push` für die separate Push-Freigabe oder `./Git-Workflow.ps1 -Push` für bereits erstellte Commits. Tags separat verwalten. Nach einem Fehler nach dem Staging den Index mit `git diff --cached --stat` prüfen.

Vor dem ersten Push pro Klon die Anleitung in SECURITY.md beachten. Der lokale Pre-Push-Hook prüft die Historie offline mit Node.js. Keine Zugangsdaten ins Repo oder in den Chat übernehmen.

Zurückgestellte Ideen stehen in [BACKLOG.md](BACKLOG.md). Über die Nummern lässt sich später gezielt auf einzelne Vorschläge zurückgreifen.

Englische Versionshinweise liegen in Changelogs/Changelog-x.y.z.md. Update-Changelog.ps1 ergänzt neue Stichpunkte aus dem CurseForge-Abschnitt der aktuellen TOC-Version in RELEASES.md. Build.ps1 ruft das Skript ebenfalls auf. 0.9.10 bleibt der manuell erstellte Sammelchangelog.

Tests/Test.ps1 führt Lua-Tests mit simulierter WoW-Oberfläche aus. Build.ps1 erstellt und prüft auf Anfrage das ZIP unter dist/. Bei Versionswechseln TOC, Versionsangabe in Core.lua und Testdaten abgleichen.
