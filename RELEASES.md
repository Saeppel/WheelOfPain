# Interner Veröffentlichungsstand

## 0.9.5 – CurseForge-Beta

Am 29.12.2026 von Saeppel bei CurseForge eingereicht. Zum Zeitpunkt der Meldung läuft die Prüfung. Eine Freigabe durch CurseForge ist noch nicht bestätigt.

Das eingereichte Paket bleibt unverändert. Weitere Funktionen werden ab 0.9.6 separat gebaut.

- Archiv `dist/WheelOfPain-0.9.5.zip`
- SHA-256 `7E8A79B0DED5F7F5363B3BF05946C41E0330B4B1E5B316CDB2F78485188FBDFB`

## 0.9.6 – Lokaler Entwicklungsstand

Gemeinsamer Schalter für die Teilnahme über Einstellungen und Chat. Die Konfiguration bleibt im deaktivierten Zustand erreichbar.

## 0.9.7 – Lokaler Entwicklungsstand

- Automatische Gruppendrehungen ab zwei aktiven Teilnehmern einschließlich Master.
- Die teilnehmende WoW-Gruppenleitung hat Vorrang. Andernfalls entscheidet die Sortierung der vollständigen Charakternamen.
- Optionaler privater Solo-Modus, standardmäßig aus. Lokale Chatmeldung mit Teilnehmerliste bei Aktivierung, Beitritt und Masterwechsel.
- Kommunikationsprotokoll 4 mit unveränderter Kennung WoPain1. Für gemeinsame Drehungen müssen alle Teilnehmer auf die neue Version wechseln. Die Radcodes bleiben kompatibel.

## 0.9.8 - Lokaler Entwicklungsstand

- Neuer Reiter „Teilnehmer“ mit Gruppenstatus, Klassenfarben, Rolle, Verbindungsstatus und Addon-Version.
- Rechtsklick für Teilnahme-Pause, Zuschauer, Ausschluss, Wiederaufnahme, Masterübergabe und gezielte Drehungen mit dem gespeicherten aktiven Rad.
- Rollen gelten für die laufende Gruppe. Zuschauer sehen Drehungen. Nur aktive Spieler zählen für die Mindestzahl und können Strafen erhalten.
- Kommunikationsprotokoll 5 mit unveränderter Kennung WoPain1. Alle Teilnehmer benötigen eine kompatible Version. Bestehende Radcodes bleiben gültig.

## 0.9.9 - Lokaler Entwicklungsstand

- Zwei eigene Soundpakete mit je 14 Effekten. Lokale Schalter, Vorschau, Audiokanal und Zurücksetzen im Reiter Sounds.
- Spezialtöne haben Vorrang vor dem normalen Ergebniston. „Glück gehabt!“ und „Lucky!“ werden anhand des Eintragstextes erkannt.
- Neue Lua- und OGG-Dateien. WoW vor der Installation vollständig beenden. Die optionale Todesmeldung DIED5 wird von 0.9.8 ignoriert.

## 0.9.10 - Lokaler Entwicklungsstand

- Reiter mit aktiver Markierung und Dropdowns für Soundpaket und Audiokanal.
- Ausgeschlossene Spieler können alle 120 Sekunden die Wiederaufnahme anfragen. Der Master entscheidet per Rechtsklick und erhält höchstens alle zehn Sekunden einen lokalen Hinweis. Ältere Master ignorieren REJOIN5.

## 0.9.11 - Lokaler Entwicklungsstand

### CurseForge (Beta)

- Update all group members together. Protocol 6 adds connection checks and warns about incompatible addon versions. Existing wheel codes still work.
- Check the Participants tab for Master connection status, the number of pending spins and the next three targets.
- The Master can skip the next pending spin using the button or `/wop skip`. Spins already sent to the group cannot be cancelled.
- Enable a three-second countdown or set penalty protection to 30, 60, 120 or 300 seconds. Both options default to off and follow the Master in groups.
- Right-click a wheel to duplicate it as a draft. Preview the weighted segments and percentages before saving.
- Choose 25%, 50%, 75% or 100% volume for addon sounds independently of WoW audio settings. Restart WoW after updating to load the new files.
- Open Achievements in the history window to see individual statistics and six titles. Immortal requires uninterrupted participation without dying in the last completed group session.

## 0.9.12 - Lokaler Entwicklungsstand

### CurseForge (Beta)

- Switch between Current session, Last session and All time in Achievements.
- Local per-player totals survive logout, history limits and history cleanup. Existing history is imported once on upgrade. Previously deleted records cannot be recovered.
- Immortal is provisional during a group session. All time shows the number of completed deathless group sessions per player.
- Reset only the selected statistics view with a second click within five seconds. Other views and spin history are preserved.
- History and Achievements now have their own tabs in the main window. Switch between tabs without losing unsaved wheel drafts.
- Access the leaderboard from History. Both new tabs show ten rows per page and remember their filters independently.
- Use `/wop history` or right-click the minimap icon to open the History tab directly.
- Toggle penalty protection with a checkbox and choose 30, 60, 120 or 300 seconds from the dropdown below it. Turning protection off preserves your duration.
- Select 25%, 50%, 75% or 100% directly from the volume dropdown. A short preview plays when sounds are enabled.

## 0.9.13 - Lokaler Entwicklungsstand

### CurseForge (Beta)

- View history and the leaderboard side by side. Scroll each list separately and click a player to filter spins. Click the same player again to clear the filter.
- Find Save history alongside the other history settings below both lists.
- Compare all six achievements across the current session, last session and all time. Hover over icons for requirements and results for the full list of winners.
- Compare individual player statistics using a scrollable player selector that defaults to your character. Class colors appear when known.
- Scroll the achievement view with the mouse wheel when needed. Each time period has a separate reset button with a confirmation naming the period.
- Enable or disable all individual sound effects in one click. The main sound switch preserves your selection.

## 0.9.14 - Lokaler Entwicklungsstand

Feature-Freeze bis zum stabilen Release. Der nächste Schwerpunkt sind Multiplayer-Tests und Fehlerbehebungen, anschließend B12.

### CurseForge (Beta)

- Start with Adventure, Wheel of Shame and Dungeon Challenge when no wheels are saved. Existing wheel collections are preserved.
- See your role, active player count, host and wheel at the top of the window. Hosts running 0.9.14 share their active wheel name and enabled locations for this display.
- Open the Help tab for a quick start, chance examples, special fields, group roles, troubleshooting and chat commands.
- Updated English and German labels to make fixed chances, preview spins and player selection easier to find.
- Restart WoW after installing this update so the new Help.lua file loads.
- Use `/wop help` or `/wop ?` to list all commands in your local chat, even when participation is disabled.

## 0.9.15 - Lokaler Entwicklungsstand

0.9.15 bei CurseForge als Beta eingereicht (Post Processing), 0.9.14 archiviert. MP-01 im Zweiertest behoben.

### CurseForge (Beta)

- Recognize full character names with a space or a trailing -Forever suffix when matching incoming lobby messages to group members.

## 0.9.16 - Lokaler Entwicklungsstand

B12 begonnen. Gruppenabfragen und Radentwürfe getrennt.

### CurseForge (Beta)

- Separated group handling and wheel draft editing into dedicated Lua modules. Existing settings and wheel codes are unchanged.
- Restart WoW after installing this update so Group.lua and WheelDraft.lua load.

## 0.9.17 - Lokaler Entwicklungsstand

B12 Abschnitte 2 und 3: Gemeinsame UI-Elemente, Radeditor, Sounds und Teilnehmer aus der Fenstersteuerung ausgelagert.

### CurseForge (Beta)

- Moved shared settings controls into Widgets.lua. Restart WoW after installing this update to load the new file.
- Separated the wheel editor, sound settings and participant list from the main window. Install the complete addon folder to include all three new modules.
