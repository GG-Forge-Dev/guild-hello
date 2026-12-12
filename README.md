# GuildHello

[Español](README.es.md)

Addon for WoW Forever (client 1.60, Interface 16001), made by [GG Forge](https://gg-forge.com/en/?ref=guildhello). In English, Spanish and Portuguese.

When someone joins your guild, GuildHello welcomes them in guild chat after a few seconds: a serious, funny or custom message, in English, Spanish or Portuguese. If anyone already greeted the new member by name while it waits, it stays quiet, so ten members with the addon don't send ten welcomes.

## Usage
- Minimap icon or `/guildhello`: settings (on/off, style, language, your own messages, preview).
- `/guildhello on` / `off`: turn welcomes on or off.
- `/guildhello test`: preview a message (only you see it).
- `/guildhello minimap`: show or hide the minimap icon.
- Your own messages can use `{name}` and `{guild}`.

If the game does not let addons write in guild chat by themselves, GuildHello asks you instead and one click sends the welcome.

## Lightweight
It only listens to the "has joined the guild" system message. No background timers, and the window is created only when you open it.

## Development
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Releases are published by pushing a `vX.Y.Z` tag (see `docs/publicar.md`).
