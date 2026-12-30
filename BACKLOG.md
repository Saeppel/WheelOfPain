# Wheel of Pain – Ideen für später

Die Einträge sind offen und keiner Version zugeordnet. Gruppen haben derzeit Vorrang vor Raids.

## Oberste Priorität

- **B12 – Refactoring für menschliche Entwickler.** Nach dem nächsten erfolgreichen Multiplayer-Test als eigene Iteration vor neuen Features einplanen. Lua- und WoW-typische Konventionen für Benennung, Formatierung und Dokumentation festlegen. Zuerst Core.lua und Options.lua in überschaubare Verantwortungsbereiche aufteilen. Formatierung und strukturelle Änderungen getrennt prüfen. Verhalten, Kommunikationsprotokoll, Radcodes und gespeicherte Einstellungen beibehalten. Tests vor Beginn und nach jedem Teilschritt ausführen.

  Geplante Abschnitte (ein Testpaket kann mehrere Abschnitte enthalten)

  1. Gruppenabfragen und Radentwürfe – erledigt in 0.9.16.
  2. UI-Hilfsfunktionen – Widgets.lua in 0.9.17 ausgelagert, automatisiert getestet.
  3. Einstellungsseiten und Fenstersteuerung – in 0.9.17 getrennt, Ingame-Test gemeinsam mit Abschnitt 2 offen.
  4. Nachrichtenverarbeitung und Lobby-Synchronisation (nach Multiplayer-Test).
  5. Todeserkennung, Warteschlange und Drehungen (nach Multiplayer-Test).
  6. Lesbarkeit der übrigen Module und abschließende Regressionstests.

  Vereinbarter Stil für B12

  - Dateien, Module und öffentliche Funktionen in `PascalCase`, lokale Funktionen, Variablen und Parameter in `camelCase`, Konstanten in `UPPER_SNAKE_CASE`. Boolesche Namen mit `is`, `has`, `can` oder `should` beginnen.
  - Vier Leerzeichen pro Einrückung, maximal 120 Zeichen pro Zeile, Leerzeichen um Operatoren und nach Kommas. Aussagekräftige englische Namen und Kommentare verwenden. Komprimierte Einzeiler vermeiden.
  - Variablen möglichst lokal halten, fachliche Zahlenwerte als benannte Konstanten ausdrücken und frühzeitig zurückkehren, um Verschachtelung zu reduzieren. Lua-Module mit klaren Aufgaben verwenden. C#-Klassenstrukturen nur übernehmen, wenn sie in Lua sinnvoll sind.
  - Komplexe Entscheidungen erklären. Wichtige Funktionen, Parameter, Rückgabewerte und Datenstrukturen mit LuaLS-Annotationen dokumentieren. Bestehende öffentliche Schnittstellen möglichst stabil halten.
  - Beim Refactoring den Standard in `CODING_CONVENTIONS.md` dokumentieren und aus `AGENTS.md` darauf verweisen. StyLua, Luacheck, Lua Language Server und `.editorconfig` für die Qualitätssicherung prüfen.

## Bedienung und Räder

- **B01 – Einträge per Drag-and-drop sortieren.** Manuelle Chancen und zugehörige Optionen beim Verschieben beibehalten.
- **B02 – Zufällige Radwahl.** Der Master wählt mehrere Räder aus. Vor jeder Drehung bestimmt das Addon eines davon für die gesamte Gruppe.
- **B03 – Erledigte Strafen bestätigen.** Klären, ob der betroffene Spieler oder der Master die Erledigung bestätigt und wo sie sichtbar ist.
- **B04 – Weitere Soundpakete.** Eigene Effekte für die vorhandenen Ereignisse und Lautstärkestufen ergänzen. Kein Bonjwa-Soundpaket vorgesehen.

## Optionale Sonderfelder

Neue Sonderfelder sollen standardmäßig deaktiviert sein.

- **B05 – Joker.** Die nächste Strafe überspringen.
- **B06 – Doppelte Strafe.** Zweimal für denselben Spieler drehen.
- **B07 – Rache.** Einen anderen Teilnehmer für eine zusätzliche Drehung auswählen.
- **B08 – Begnadigung.** Die Gruppe stimmt darüber ab, ob die Strafe gilt.
- **B09 – Klassenjustiz.** Alle aktiven Teilnehmer derselben Klasse bestrafen.
- **B10 – Glück gehabt!** Als eigenes Sonderfeld behandeln. Derzeit erkennen Sound und Statistik bestimmte Eintragstexte.

## Weitere WoW-Versionen – niedrige Priorität

- **B13 – Retail und TBC Classic unterstützen.** Nach dem stabilen Forever-Release zuerst Retail, danach TBC Classic prüfen. Nur bestätigte Unterschiede bei TOC und APIs gezielt behandeln. Pro Client die gegenseitige Erkennung, den Wiederbeitritt und identische Drehergebnisse im Gruppenspiel verifizieren, bevor die Version freigegeben wird.

## Raids - zurückgestellt

- **B11 – Wipe-Erkennung.** Viele Todesfälle in kurzer Zeit zusammenfassen. Als Diskussionsgrundlage gelten 80 % der aktiven Teilnehmer innerhalb von 15 Sekunden. Mögliche Reaktionen sind das Verwerfen der betroffenen Drehungen, eine Drehung für den ersten oder einen zufälligen Verstorbenen, eine Gruppenstrafe oder ein separates Wipe-Rad.
