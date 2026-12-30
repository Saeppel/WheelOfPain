**FULL AI CODED** — Created by Saeppel with ChatGPT.

# Wheel of Pain

Death is only the beginning. Wheel of Pain is a World of Warcraft Forever addon that turns deaths into shared challenges for friends. The host chooses a wheel, and everyone taking part sees the same spin and result.

**Status:** Beta. The current focus is multiplayer testing, fixes and maintainability.

## Install

1. Exit WoW and download the source ZIP from **Code → Download ZIP**, or clone this repository.
2. Copy only the inner `WheelOfPain` folder into your game's `Interface/AddOns` directory. Check that `Interface/AddOns/WheelOfPain/WheelOfPain.toc` exists.
3. Start WoW and open the addon with `/wop` or the minimap button.

## First spin

Install the same version as your friends. Automatic group spins require at least two active participants. The participating WoW group leader hosts by default. Check **Participants** to see who's hosting.

New installations start with three editable wheels. **Adventure** is active immediately. Only the host needs to set up a wheel. By default the group waits for combat to end before spinning.

Try `/wop test` for a private spin. Use `/wop help` for the command list or the **Help** tab for examples. The interface supports English and German.

Wheel entries are shared with the group through addon messages. Results can also appear in group chat. Keep personal information out of challenges.

## Development

- [Addon source](WheelOfPain/) and [tests](Tests/)
- [Full feature overview](description.md) and [changelogs](Changelogs/)
- [Project notes](PROJECT.md) and [backlog](BACKLOG.md) in German

From the repository root in PowerShell on Windows:

```powershell
./Tests/Test.ps1
node ./Tests/preview.cjs
./Build.ps1
```

The Lua tests run against a simulated WoW interface. They require a trusted Lua 5.1 DLL matching your PowerShell architecture. Set the DLL path at the top of `Tests/Test.ps1` for your installation. The separate preview test requires Node.js. Multiplayer behavior still needs in-game testing.

The build script reads the addon version from the TOC, creates a ZIP in `dist/` and verifies the packaged files. Build outputs and local screenshots are excluded from Git.

## Inspiration

Thanks to [Bonjwa](https://www.twitch.tv/bonjwa) and Matteo (“Chef”) for *Judge Mental*. The wheel is fully customizable. Unfortunately, it is not 1,50 breit.
