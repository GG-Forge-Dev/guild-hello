# GuildHello

[Español](README.es.md)

Addon for WoW Forever (client 1.60, Interface 16001), made by [GG Forge](https://gg-forge.com/en/?ref=guildhello). In English, Spanish and Portuguese.

When someone joins your guild, GuildHello waits a few seconds and asks you whether to welcome them: one click sends your own message to guild chat. It comes with a simple one in your client's language ("Welcome to the guild, {name}!"), ready to change. If anyone already greeted the new member by name while it waits, it doesn't ask, so ten members with the addon don't send ten welcomes.

## Usage
- Minimap icon or `/guildhello`: your welcome message, on/off and a preview.
- `/guildhello on` / `off`: turn welcomes on or off.
- `/guildhello test`: preview a message (only you see it).
- `/guildhello minimap`: show or hide the minimap icon.
- The message can use `{name}` and `{guild}`. With several lines, one is picked at random.

It never writes by itself: the game blocks addons that write in chat on their own, so the welcome always goes out with your click. While the game restricts addon chat (in combat, boss encounters, keystones or PvP matches), it waits to ask, because not even a click would get through; if it is still restricted after 3 minutes, it skips that welcome. In battlegrounds and arenas it never asks. If several people join at once, it asks one after another.

## Lightweight
It only listens to the "has joined the guild" system message. No background timers, and the window is created only when you open it.

## Development
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Releases are published to CurseForge and Wago by pushing a `vX.Y.Z` tag (see `docs/publicar.md`).
