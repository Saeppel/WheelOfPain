local _,W=...
local locale=GetLocale and GetLocale() or "enUS"
local languages={enUS={},deDE={}}
local function add(key,en,de)
    languages.enUS[key]=en
    languages.deDE[key]=de
end

add("close", "Close", "Schließen")
add("countdown", "Close (%d s)", "Schließen (%d s)")
add("decimal", ".", ",")
add("active", "Active", "Aktiv")
add("summary", "%d fields   •   %d automatic   •   Total 100%%", "%d Felder   •   %d automatisch   •   Gesamt 100 %%")
add("closePrompt", "Save all drafts? Discarding them will erase your changes.", "Alle Entwürfe speichern? Beim Verwerfen gehen die Änderungen verloren.")
add("saveClose", "Save and close", "Speichern und schließen")
add("savedAll", "All changes saved.", "Alle Änderungen gespeichert.")
add("queued", "Group spin queued for %s.", "Gruppendrehung für %s vorgemerkt.")
add("died", "%s died. Let the wheel decide!", "%s ist gestorben. Das Rad entscheidet!")
add("penalties", "Penalties: %d", "Strafen: %d")
add("everyone", "Everyone", "Alle")
add("disabled", "Wheel of Pain is disabled. Use /wop enable to turn it on.", "Wheel of Pain ist deaktiviert. Mit /wop enable einschalten.")
add("leaderOnly", "Only the Wheel of Pain host can start a group spin.", "Nur der Spielleiter kann das Gruppenrad starten.")
add("busy", "A spin is already running or queued.", "Eine Drehung läuft bereits oder wartet.")
add("preview", "Local test spin. No history entry will be saved.", "Lokale Testdrehung ohne Eintrag im Verlauf.")
add("off", "Wheel of Pain: disabled", "Wheel of Pain: aus")
add("on", "Wheel of Pain: enabled", "Wheel of Pain: aktiv")
add("solo", "Solo mode", "Solo-Modus")
add("groupReady", "[Wheel of Pain] Active with %d participants. Host: %s. Other participants:",
    "[Wheel of Pain] Aktiv mit %d Teilnehmern. Spielleiter: %s. Weitere Teilnehmer:")
add("tipSolo", "Automatic spins normally require two active addon users. Enable this to spin privately on your own death when no other participant is present. Your location and combat settings still apply.",
    "Normalerweise sind zwei aktive Addon-Nutzer nötig. Wenn nur du teilnimmst, dreht sich das Rad bei deinem Tod privat. Die Einstellungen für Einsatzort und Kampf gelten weiterhin.")
add("bothDays", "Both play days", "Beide Spieltage")
add("today", "Today", "Heute")
add("previous", "Last play day", "Letzter Spieltag")
add("ranking", "Leaderboard", "Rangliste")
add("history", "History", "Verlauf")
add("empty", "No entries", "Keine Einträge")
add("historyToggle", "History / Leaderboard", "Verlauf / Rangliste")
add("back", "Back", "Zurück")
add("next", "Next", "Weiter")
add("limit", "Max. entries (1–1000)", "Max. Einträge (1–1000)")
add("apply", "Apply", "Übernehmen")
add("clearLogout", "Clear history on logout or /reload", "Verlauf beim Ausloggen oder /reload löschen")
add("clear", "Clear all", "Alles löschen")
add("confirmClear", "Clear all entries?", "Wirklich löschen?")
add("backOptions", "Back to settings", "Zurück zu den Einstellungen")
add("leftClick", "Left-click: Settings", "Linksklick: Einstellungen")
add("rightClick", "Right-click: History and leaderboard", "Rechtsklick: Verlauf und Rangliste")
add("drag", "Drag to reposition", "Ziehen: Position ändern")
add("unsaved", "Changes have not been saved.", "Änderungen noch nicht gespeichert.")
add("wheels", "My wheels", "Meine Räder")
add("testDraft", "Preview spin", "Vorschau drehen")
add("start", "Spin wheel", "Rad starten")
add("wheelName", "Wheel name", "Radname")
add("entry", "Entry", "Eintrag")
add("manual", "Fixed chance", "Feste Chance")
add("chance", "Chance (%)", "Chance (%)")
add("scroll", "Use the mouse wheel to scroll through the lists.", "Mit dem Mausrad durch die Listen scrollen.")
add("new", "New wheel", "Neues Rad")
add("addWheel", "+ New wheel", "+ Neues Rad")
add("addEntry", "+ Entry", "+ Eintrag")
add("maxEntries", "Up to 18 regular entries allowed.", "Maximal 18 normale Einträge.")
add("special", "Special fields", "Sonderfelder")
add("zones", "Locations & combat", "Einsatzorte & Kampf")
add("world", "Open world", "Freie Welt")
add("dungeon", "Dungeon", "Dungeon")
add("raid", "Raid", "Schlachtzug")
add("wait", "Wait for combat to end", "Kampfende abwarten")
add("semicolon", "Entries cannot contain semicolons.", "Einträge dürfen kein Semikolon enthalten.")
add("invalid", "Name up to 48 bytes, entries up to 80 bytes. No empty fields, semicolons or vertical bars.", "Name bis 48 Byte, Einträge bis 80 Byte. Keine Leerfelder, Semikolons oder senkrechten Striche.")
add("activated", "Wheel saved and activated.", "Rad gespeichert und aktiviert.")
add("saved", "Wheel saved.", "Rad gespeichert.")
add("save", "Save", "Speichern")
add("saveActivate", "Save & activate", "Speichern & aktivieren")
add("changes", "Unsaved changes", "Ungespeicherte Änderungen")
add("keepEditing", "Keep editing", "Weiter bearbeiten")
add("discardClose", "Discard and close", "Verwerfen und schließen")
add("lastWheel", "You cannot delete the last saved wheel.", "Das letzte gespeicherte Rad kann nicht gelöscht werden.")
add("deletePrompt", "Permanently delete wheel?", "Rad endgültig löschen?")
add("deleteDraft", "Delete this draft?", "Entwurf wirklich löschen?")
add("replacement", "The first remaining wheel will become active.", "Das erste verbleibende Rad wird aktiviert.")
add("keepHistory", "History will be preserved.", "Der Verlauf bleibt erhalten.")
add("deleteWheel", "Delete wheel", "Rad löschen")
add("cancel", "Cancel", "Abbrechen")
add("delete", "Delete", "Löschen")
add("deleted", "Wheel deleted. History preserved.", "Rad gelöscht. Der Verlauf bleibt erhalten.")
add("activate", "Activate wheel", "Rad aktivieren")
add("discard", "Discard", "Verwerfen")
add("transfer", "Import & export", "Import & Export")
add("import", "Import", "Importieren")
add("badCode", "Invalid wheel code.", "Ungültiger Radcode.")
add("imported", "Imported as a new wheel.", "Als neues Rad importiert.")
add("export", "Save & export", "Speichern & Export")
add("chat", "Chat for all wheels", "Chat für alle Räder")
add("channels", "Channels", "Kanäle")
add("party", "Party", "Gruppe")
add("messages", "Messages", "Nachrichten")
add("result", "Result", "Ergebnis")
add("death", "Death notice", "Todesmeldung")
add("record", "Save history", "Verlauf speichern")
add("historyButton", "History & leaderboard", "Verlauf & Rangliste")
add("reroll", "Spin again", "Noch einmal drehen")
add("pass", "Pass the penalty", "Strafe weitergeben")
add("all", "Everyone gets a penalty", "Alle werden bestraft")
add("adventure", "Adventure", "Abenteuer")
add("pushups", "10 push-ups", "10 Liegestütze")
add("joke", "Tell a joke", "Erzähle einen Witz")
add("whisper", "Whisper for one minute", "Eine Minute flüstern")
add("song", "Sing a song", "Sing ein Lied")
add("invalidChance", "Enter 0 to 100% with up to two decimal places.", "Bitte 0 bis 100 % mit maximal zwei Nachkommastellen eingeben.")
add("over", "Fixed chances exceed 100%.", "Die festen Chancen überschreiten 100 %.")
add("sum", "If all chances are fixed, their chances must add up to 100%.", "Ohne automatische Felder muss die Summe 100 % sein.")
add("positive", "At least one regular penalty needs a chance above 0%.", "Mindestens eine normale Strafe benötigt eine Chance über 0 %.")

add("randomPass", "Random", "Zufällig")
add("manualPass", "Select player", "Spieler auswählen")
add("choosePass", "Who gets the penalty?", "Wer bekommt die Strafe?")
add("passTimeout", "Random choice in %d s", "Zufallsauswahl in %d s")
add("passPage", "%d / %d", "%d / %d")
add("tipReroll", "The same player spins again. Only regular penalties can come up on the second spin.",
    "Das Rad dreht sich erneut für dieselbe Person. Bei der zweiten Drehung sind nur normale Strafen möglich.")
add("tipPass", "Another participant gets the next spin. Choose how to pass the penalty below. If nobody else is eligible, the original player keeps it.",
    "Die nächste Drehung gilt für eine andere Person. Darunter legst du fest, wer sie bestimmt. Nimmt sonst niemand teil, bleibt die Strafe beim ursprünglichen Spieler.")
add("tipAll", "The wheel spins once more without special fields. Everyone participating with the addon gets the same penalty.",
    "Das Rad dreht sich einmal ohne Sonderfelder. Alle teilnehmenden Spieler mit Addon bekommen dieselbe Strafe.")
add("tipRandom", "The addon picks one other participant at random. Everyone else taking part has the same chance.",
    "Das Addon wählt eine andere Person aus. Alle übrigen Teilnehmer haben die gleiche Chance.")
add("tipChoose", "The affected player has 15 seconds to choose another participant. If time runs out, the addon picks one at random.",
    "Wer die Strafe weitergibt, hat 15 Sekunden Zeit, eine andere Person auszuwählen. Danach entscheidet der Zufall.")
add("tipEnablePass", "Enable “Pass the penalty” to change this setting.",
    "Aktiviere „Strafe weitergeben“, um diese Einstellung zu ändern.")
add("tipManual", "Check to set a fixed percentage. The remaining chance is split equally among all automatic fields, including enabled special fields.",
    "Setze das Häkchen für einen festen Prozentwert. Den Rest teilen sich alle automatischen Felder gleichmäßig, auch aktive Sonderfelder.")
add("tipChance", "Enter up to two decimal places. If every chance is fixed, the chances must add up to 100%.",
    "Du kannst bis zu zwei Nachkommastellen eingeben. Sind alle Chancen fest, muss die Summe 100 % ergeben.")
add("tipWait", "Spins wait until everyone participating is out of combat. Multiple deaths are processed one at a time.",
    "Das Rad wartet, bis alle Teilnehmer aus dem Kampf sind. Bei mehreren Todesfällen wird nacheinander gedreht.")
add("tipHistory", "Save results for today and the last day you played. Test spins are excluded. Turning this off keeps existing entries.",
    "Speichert Ergebnisse für heute und den letzten Spieltag. Testdrehungen zählen nicht. Beim Abschalten bleiben vorhandene Einträge erhalten.")
add("tipResult", "Only the host posts group results to the enabled party or raid chat. Players without the addon can read them too. Solo and test spins stay private.",
    "Nur der Spielleiter meldet Ergebnisse im aktivierten Gruppen- oder Raidchat. Auch Spieler ohne Addon können mitlesen. Solo- und Testdrehungen bleiben privat.")
add("tipDeath", "The host announces a participant's death in the enabled chat when the group spin is queued, even during combat.",
    "Der Spielleiter meldet den Tod im aktivierten Chat, sobald die Gruppendrehung vorgemerkt ist. Das gilt auch während des Kampfes.")
add("enabled", "Enable Wheel of Pain", "Wheel of Pain aktivieren")
add("tipEnabled", "Applies to all wheels. Turning this off stops spins and group participation. Settings and history remain available. Use /wop toggle to switch.",
    "Gilt für alle Räder. Ausschalten beendet Drehungen und die Gruppenteilnahme. Einstellungen und Verlauf bleiben verfügbar. Umschalten mit /wop toggle.")
add("configTab","Settings","Einstellungen")
add("peopleTab","Participants","Teilnehmer")
add("readyCount","Active – %d of %d participating","Aktiv – %d von %d nehmen teil")
add("waitingGroup","Waiting for more participants","Warte auf weitere Teilnehmer")
add("inactive","Disabled","Deaktiviert")
add("unavailable","Action no longer available.","Aktion nicht mehr verfügbar.")
add("playerName","Player","Spieler")
add("role","Role","Rolle")
add("status","Status","Status")
add("version","Version","Version")
add("member","Participant","Teilnehmer")
add("master","Host","Spielleiter")
add("watcher","Spectator","Zuschauer")
add("resting","Paused","Pausiert")
add("excluded","Excluded","Ausgeschlossen")
add("noLink","No connection","Keine Verbindung")
add("pauseMe","Pause participation","Teilnahme pausieren")
add("resumeMe","Resume participation","Teilnahme fortsetzen")
add("spinFor","Spin for this player","Für diesen Spieler drehen")
add("M","Transfer host role","Spielleitung übertragen")
add("S","Make spectator","Zum Zuschauer machen")
add("A","Reinstate participant","Wieder aufnehmen")
add("X","Exclude from wheel","Vom Rad ausschließen")
add("peopleHint","Right-click a player for actions. Spectators watch without receiving penalties.",
    "Rechtsklick auf einen Spieler für Aktionen. Zuschauer sehen Drehungen und erhalten keine Strafen.")
add("sessionHint","Exclusions apply to this group only. They never remove anyone from the WoW group.",
    "Ausschlüsse gelten nur für diese Gruppe. Alle Spieler bleiben in der WoW-Gruppe.")
add("sounds","Sounds","Sounds")
add("soundEnable","Enable sounds","Sounds aktivieren")
add("soundPack","Sound pack","Soundpaket")
add("forge","Forge","Schmiede")
add("arcane","Arcane","Arkan")
add("audioChannel","Audio channel","Audiokanal")
add("soundDefaults","Restore defaults","Standard wiederherstellen")
add("listen","Preview","Anhören")
add("soundJoin","Joining the lobby","Lobby beigetreten")
add("soundEnter","Participant joined","Neuer Teilnehmer")
add("soundLeave","Participant left","Teilnehmer gegangen")
add("soundReady","Minimum reached","Mindestzahl erreicht")
add("soundMaster","Host changed","Spielleiterwechsel")
add("soundDeath","Player death","Spieler gestorben")
add("soundStart","Spin starts","Drehung beginnt")
add("soundTick","Segment click","Ratschen beim Feldwechsel")
add("soundResult","Result","Ergebnis")
add("soundOwn","Your penalty","Eigene Strafe")
add("soundLucky","Lucky!","Glück gehabt!")
add("soundPass","Pass penalty","Strafe weitergeben")
add("soundAgain","Spin again","Noch einmal drehen")
add("soundAll","Everyone penalized","Alle werden bestraft")
add("soundHint","Your settings are saved immediately. Special sounds take priority over the regular result.",
    "Änderungen werden sofort lokal gespeichert. Spezielle Töne haben Vorrang vor dem Ergebniston.")
add("soundLuckHint","Recognizes “Glück gehabt!” and “Lucky!” as entry text.","Erkennt „Glück gehabt!“ und „Lucky!“ als Eintragstext.")
add("channelSFX","Sound effects","Soundeffekte")
add("channelMaster","Master","Master")
add("channelMusic","Music","Musik")
add("channelAmbience","Ambience","Umgebung")
add("channelDialog","Dialog","Dialog")
add("rejoin","Request to rejoin","Wiederaufnahme anfragen")
add("requested","Rejoin request","Anfrage offen")
add("requestWait","Try again in %d s","Erneut anfragen in %d s")
add("decline","Decline request","Anfrage ablehnen")
add("requestNotice","[Wheel of Pain] %s wants to rejoin. Right-click their name under Participants in /wop.",
    "[Wheel of Pain] %s möchte wieder teilnehmen. Rechtsklick auf den Namen unter /wop > Teilnehmer.")
add("volume","Volume","Lautstärke")
add("startsIn","Starting in %d s","Start in %d s")
add("awards","Achievements","Erfolge")
add("favorite","Wheel's Favorite · Most penalties","Liebling des Rades · Meiste Strafen")
add("luckyTitle","Lucky One · Most escapes","Glückspilz · Am häufigsten Glück gehabt")
add("badDay","Bad Day · 3+ consecutive penalties","Pechtag · Mindestens drei Strafen in Folge")
add("traitor","Traitor · Most passes","Verräter · Meiste Weitergaben")
add("destroyer","Mass Destroyer · Most group penalties triggered","Massenvernichter · Meiste Gruppenstrafen ausgelöst")
add("immortal","Immortal · Deathless group sessions","Unsterblich · Gruppensitzungen ohne Tod")
add("currentSession","Current session","Aktuelle Sitzung")
add("previousSession","Last session","Letzte Sitzung")
add("allTime","All time","Allzeit")
add("resetScope","Reset stats for %s","%s zurücksetzen")
add("confirmScope","Permanently reset %s? Click again","%s wirklich löschen? Erneut klicken")
add("liveHint","Immortal is provisional until the group session ends.","„Unsterblich“ ist bis zum Ende der Gruppensitzung vorläufig.")
add("previousHint","Results from the last completed session.","Ergebnisse der letzten abgeschlossenen Sitzung.")
add("allTimeHint","Local lifetime totals survive history cleanup. Reset affects this view only.","Lokale Gesamtwerte bleiben beim Löschen der Verlauf erhalten.")
add("oldVersion","[Wheel of Pain] %s uses an incompatible version (%s).","[Wheel of Pain] %s nutzt eine inkompatible Version (%s).")
add("shielded","This player is protected.","Dieser Spieler hat noch Strafenschutz.")
add("skipped","Skipped the spin for %s.","Drehung für %s übersprungen.")
add("queue","Pending spins · Next up","Warteschlange · Als Nächstes")
add("skip","Skip next","Nächste überspringen")
add("countdownOption","3-second countdown","3 Sekunden Countdown")
add("countdownHint","The host sets the countdown for group spins.","Bei Gruppendrehungen gilt die Einstellung des Spielleiters.")
add("protection","Penalty protection","Strafenschutz")
add("protectionHint","The host sets the time after a penalty during which a player cannot receive another. Click to change.","Der Spielleiter legt fest, wie lange ein Spieler nach einer Strafe vor weiteren Strafen geschützt ist. Zum Ändern klicken.")
add("noneTime","Off","Aus")
add("incompatible","Incompatible","Inkompatibel")
add("synced","Connected","Verbunden")
add("syncWait","Connecting…","Verbinde…")
add("safeFor","Protected · %d s","Geschützt · %d s")
add("syncInfo","Host connection confirmed for %d/%d active players. Group settings follow the host.","Verbindung zum Spielleiter für %d/%d Aktive bestätigt. Für die Gruppe gelten die Einstellungen des Spielleiters.")
add("noQueue","No pending spins","Keine ausstehenden Drehungen")
add("chart","Preview","Vorschau")
add("duplicate","Duplicate wheel","Rad duplizieren")
add("copyName","Copy","Kopie")
add("playerStats","Penalties %d  ·  Lucky %d  ·  Longest streak %d  ·  Passed %d  ·  Group %d","Strafen %d  ·  Glück %d  ·  Längste Serie %d  ·  Weitergaben %d  ·  Gruppe %d")
add("enableAll","Enable all effects","Alle aktivieren")
add("disableAll","Disable all effects","Alle deaktivieren")
add("historyPrefs","History settings","Verlaufseinstellungen")
add("filterPlayer","Click to filter spins by player. Click again to clear.","Klick filtert die Drehungen nach Spieler. Erneuter Klick hebt den Filter auf.")
add("spins","Spins","Drehungen")
add("personalStats","Player statistics","Spielerstatistiken")
add("resetShort","Reset","Zurücksetzen")
add("stat1","Penalties received","Strafen erhalten")
add("stat2","Lucky escapes","Glück gehabt")
add("stat3","Longest streak","Längste Pechsträhne")
add("stat4","Penalties passed","Strafen weitergegeben")
add("stat5","Group penalties triggered","Gruppenstrafen ausgelöst")
add("stat6","Deathless sessions","Sitzungen ohne Tod")
add("shameWheel", "Wheel of Shame",
    "Das Rad der Schande")
add("shameIntro", "Introduce yourself as the floor inspector",
    "Stell dich als Beauftragter für Bodeninspektion vor")
add("shameSpeech", "Give a brief acceptance speech for your defeat",
    "Halte eine kurze Dankesrede für deine Niederlage")
add("shameVoice", "Speak like a murloc for the next 30 seconds",
    "Sprich 30 Sekunden lang wie ein Murloc")
add("shameBoast", "Explain why that death was a brilliant tactic",
    "Erkläre, warum dein Tod taktisch genial war")
add("shameDance", "Perform a victory dance after combat",
    "Führe nach dem Kampf einen Siegestanz auf")
add("dungeonWheel", "Dungeon Challenge",
    "Dungeon-Challenge")
add("dungeonGuide", "Introduce the next room like a tour guide",
    "Stell den nächsten Raum wie ein Reiseführer vor")
add("dungeonPraise", "Praise a teammate in the style of a raid boss",
    "Lobe ein Gruppenmitglied im Stil eines Raidbosses")
add("dungeonNews", "Report your death as breaking news",
    "Verkünde deinen Tod als Eilmeldung")
add("dungeonMotto", "Invent a battle cry for your party",
    "Erfinde einen Schlachtruf für eure Gruppe")
add("dungeonBoss", "Give the next boss a ridiculous nickname",
    "Gib dem nächsten Boss einen albernen Spitznamen")
add("spectatorStatus", "Watching · No penalties",
    "Zuschauer · Keine Strafen")
add("zoneOff", "Auto-spin off in this area",
    "Hier keine automatische Drehung")
add("pendingCount", "%d queued",
    "%d warten")
add("roleCount", "%s · %d active",
    "%s · %d aktiv")
add("currentWheel", "Wheel",
    "Rad")
add("unknownWheel", "Not received yet",
    "Noch nicht empfangen")
add("statusHint", "See Participants for connection and queue details. The editor shows your own wheels.",
    "Verbindung und Warteschlange findest du unter Teilnehmer. Im Editor siehst du deine eigenen Räder.")
add("help", "Help",
    "Hilfe")
add("firstSteps", "Getting started",
    "Erste Schritte")
add("wheelHelp", "Wheels and chances",
    "Räder und Chancen")
add("roleHelp", "Participants and roles",
    "Teilnehmer und Rollen")
add("questions", "Frequently asked questions",
    "Häufige Fragen")
add("commands", "Chat commands",
    "Chatbefehle")
add("about", "About Wheel of Pain",
    "Über Wheel of Pain")
add("credits", "Wheel of Pain %s · Beta\nCreated by Saeppel together with ChatGPT (OpenAI)\nFULL AI CODED",
    "Wheel of Pain %s · Beta\nEntwickelt von Saeppel zusammen mit ChatGPT (OpenAI)\nFULL AI CODED")
add("guideStart", "Joining friends? Enable Wheel of Pain and join their WoW group. Check Participants to see who is playing. You can use the host’s wheel without importing anything.\n\nHosting? Choose a wheel in Settings and select Save & activate. Adventure is ready to use on a fresh install. A death triggers a spin with at least two active players. By default the wheel waits for combat to end.\n\nTry /wop test for a private spin with the saved wheel.",
    "Du spielst mit? Aktiviere Wheel of Pain und tritt der WoW-Gruppe bei. Unter Teilnehmer siehst du, wer mitmacht. Das Rad des Spielleiters wird automatisch verwendet.\n\nDu leitest die Gruppe? Wähle unter Einstellungen ein Rad und klicke auf „Speichern & aktivieren“. Bei einer Neuinstallation ist „Abenteuer“ sofort startklar. Ab zwei aktiven Spielern löst ein Tod eine Drehung aus. Standardmäßig wartet das Rad bis zum Kampfende.\n\nMit /wop test kannst du dein gespeichertes Rad privat ausprobieren.")
add("guideWheels", "Create a wheel, name it and add entries. Use Preview to check the slices. Preview spin tests unsaved changes privately.\n\nFixed chance reserves a percentage for an entry. If you give one entry 20%, four automatic entries get 20% each. Enabled special fields share in the distribution. If every chance is fixed, the total must be 100%.\n\nSave & export generates a code. Paste a code into Import & Export and select Import to add a separate wheel.",
    "Gib deinem neuen Rad einen Namen und füge Einträge hinzu. „Vorschau“ zeigt die Aufteilung. Mit „Vorschau drehen“ probierst du ungespeicherte Änderungen privat aus.\n\n„Feste Chance“ reserviert einen Prozentanteil. Bei 40 % für einen Eintrag teilen sich drei automatische Einträge die restlichen 60 % und erhalten je 20 %. Aktive Sonderfelder zählen mit. Sind alle Chancen fest, muss die Summe 100 % ergeben.\n\n„Speichern & Export“ erzeugt einen Code. Füge ihn unter „Import & Export“ ein und klicke auf „Importieren“, um ein eigenes Rad daraus zu erstellen.")
add("guideSpecial", "Spin again gives the same player another spin.\n\nPass the penalty hands the next spin to another eligible player. Choose Random or Select player. If the choice times out after 15 seconds, the addon chooses at random. If nobody qualifies, the original player keeps the spin.\n\nEveryone gets a penalty draws one result for all eligible participants. Follow-up spins use regular entries only.",
    "„Noch einmal drehen“ gibt demselben Spieler eine weitere Drehung.\n\n„Strafe weitergeben“ überträgt die Drehung auf einen anderen Spieler. Wähle „Zufällig“ oder „Spieler auswählen“. Nach 15 Sekunden ohne Auswahl entscheidet der Zufall. Gibt es keinen geeigneten Empfänger, bleibt die Drehung beim ursprünglichen Spieler.\n\n„Alle werden bestraft“ ermittelt eine gemeinsame Strafe für alle berechtigten Teilnehmer. Bei Folgedrehungen kommen nur normale Einträge vor.")
add("guideRoles", "The participating WoW group leader is the default host. Otherwise the first active player by full character name takes over. The host can transfer this role without changing WoW leadership.\n\nRight-click a name under Participants. You can pause your own participation. The host can manage players, assign spectators and skip pending spins. Spectators can watch without being penalized. Excluded players can request to rejoin every two minutes.",
    "Die aktive WoW-Gruppenleitung ist standardmäßig Spielleiter. Andernfalls übernimmt der erste aktive Spieler nach alphabetischer Sortierung der vollständigen Namen. Die Rolle kann unabhängig von der WoW-Gruppenleitung übertragen werden.\n\nRechtsklick auf einen Namen unter Teilnehmer öffnet das Menü. Du kannst selbst pausieren. Der Spielleiter verwaltet die Gruppe und kann wartende Drehungen überspringen. Zuschauer sehen das Rad ohne Strafrisiko. Ausgeschlossene Spieler können alle zwei Minuten um Wiederaufnahme bitten.")
add("guideFAQ", "No spin after a death? Check that both players are active and connected, the wheel is enabled for this area and the player is not protected. A pending spin may be waiting for combat to end or for another spin to finish.\n\nPlaying alone? Enable Solo mode for private spins on your own deaths.\n\nSeeing a different wheel? Settings lists your own wheels. The status bar shows the host’s active wheel when available.",
    "Keine Drehung nach einem Tod? Prüfe, ob beide Spieler aktiv und verbunden sind, das Rad am aktuellen Einsatzort erlaubt ist und der Spieler keinen Strafenschutz hat. Eine Drehung kann auf das Kampfende oder eine vorherige Drehung warten.\n\nDu spielst allein? Der Solo-Modus erlaubt private Drehungen bei deinem eigenen Tod.\n\nDu siehst ein anderes Rad? Unter Einstellungen stehen deine eigenen Räder. Oben siehst du das aktive Rad des Spielleiters, sobald sein Addon den Namen meldet.")
add("guideCommands", "/wop   Open or close settings\n/wop help · /wop ?   List commands in local chat\n/wop enable · /wop disable · /wop toggle   Change participation\n/wop test   Test your saved wheel privately\n/wop spin   Start a spin as host\n/wop skip   Skip the next waiting spin as host\n/wop history   Show history and leaderboard\n/wop history on · /wop history off   Toggle recording\n/wop history clear   Delete history immediately. Statistics are kept.",
    "/wop   Einstellungen öffnen oder schließen\n/wop help · /wop ?   Befehle im lokalen Chat anzeigen\n/wop enable · /wop disable · /wop toggle   Teilnahme ein-, aus- oder umschalten\n/wop test   Gespeichertes Rad privat testen\n/wop spin   Als Spielleiter eine Drehung starten\n/wop skip   Als Spielleiter die nächste wartende Drehung überspringen\n/wop history   Verlauf und Rangliste öffnen\n/wop history on · /wop history off   Aufzeichnung ein- oder ausschalten\n/wop history clear   Verlauf sofort löschen. Statistiken bleiben erhalten.")
local english=languages.enUS
W.L=languages[locale] or english
if W.L~=english then setmetatable(W.L,{__index=english}) end

-- Keep the existing group protocol and saved target stable across locales.
function W.targetLabel(target)
    return target=="Alle" and W.L.everyone or target
end

function W.dateLabel(y,m,d)
    if locale=="deDE" then return d.."."..m.."."..y end
    return y.."-"..m.."-"..d
end
