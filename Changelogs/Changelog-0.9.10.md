# Wheel of Pain 0.9.10 (Beta)

Changes since 0.9.5 (Beta).

## Updating from 0.9.5

- **Update everyone in the group to 0.9.10.** The communication protocol has changed since 0.9.5.
- **Exit WoW completely before installing the update** so the game loads the new addon and sound files.
- Existing wheels, saved settings and wheel import codes remain compatible.

## Group play and Solo Mode

- Automatic group spins now require at least two active participants, including the Master.
- Enable **Solo Mode** to spin privately on your own death when no other active participant is available. This option is off by default.
- The addon automatically selects the participating group leader as Master. If the leader is unavailable, the first active player alphabetically by full character name takes over.
- A local chat message lists the Master and active participants when the lobby becomes active, when you join an active lobby or when the Master changes.

## Participant management

- The new **Participants** tab shows lobby status, class-colored names, roles, connection status and addon versions.
- Right-click your name to pause or resume participation.
- The Master can right-click a player to start a spin for them, assign spectator status, exclude or reinstate them, or transfer the Master role.
- Spectators can watch spins without receiving penalties. Only active participants count toward the minimum group size.
- Exclusions apply to the current lobby only. Players remain in the WoW group.
- Excluded players can request to rejoin once every two minutes. The Master can accept or decline requests in the Participants tab. Local notifications are limited to one every ten seconds across all requests.

## Sounds

- Choose between two original sound packs, **Forge** and **Arcane**, each with 14 effects.
- Hear the wheel click as segments pass the pointer. The clicks slow down as the wheel comes to a stop.
- Customize sounds for lobby events, deaths, spins, results and special outcomes. Special effects take priority over the regular result sound.
- The lucky sound recognizes wheel entries such as “Lucky!” and “Glück gehabt!”.
- Preview effects, choose an audio channel, toggle individual sounds or mute them all. You can also restore the defaults.
- Sound preferences are saved locally for each player.

## Settings and interface

- Switch between **Settings**, **Participants** and **Sounds** using the new tabs. A gold highlight marks the selected tab.
- Select sound packs and audio channels from dropdown menus.
- Enable or disable Wheel of Pain in Settings or use `/wop enable`, `/wop disable` and `/wop toggle`. Settings and history remain accessible while the addon is disabled.
- Added English and German translations for the new controls and messages.
