# GuildHello

[Español](README.es.md)

Addon for WoW Forever (client 1.60, Interface 16001), made by [GG Forge](https://gg-forge.com/en/?ref=guildhello). In English, Spanish and Portuguese.

When someone joins your guild, GuildHello welcomes them in guild chat after a few seconds with your own message. It comes with a simple one in your client's language ("Welcome to the guild, {name}!"), ready to change. If anyone already greeted the new member by name while it waits, it stays quiet, so ten members with the addon don't send ten welcomes.

## Usage
- Minimap icon or `/guildhello`: your welcome message, on/off and a preview.
- `/guildhello on` / `off`: turn welcomes on or off.
- `/guildhello test`: preview a message (only you see it).
- `/guildhello minimap`: show or hide the minimap icon.
- The message can use `{name}` and `{guild}`. With several lines, one is picked at random.

It sends the welcome by itself. While the game restricts addon chat (in combat, boss encounters, keystones or PvP matches), it waits for the restriction to lift instead of triggering a game error; if it is still restricted after 3 minutes, it skips that welcome. If the game blocks a welcome anyway, it asks you and one click sends it, and for the rest of that session it asks instead of trying by itself, so the error does not repeat. In battlegrounds and arenas it never asks.

## Lightweight
It only listens to the "has joined the guild" system message. No background timers, and the window is created only when you open it.

## Development
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Releases are published to CurseForge and Wago by pushing a `vX.Y.Z` tag (see `docs/publicar.md`).
