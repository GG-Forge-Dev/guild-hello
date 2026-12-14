# Changelog

## 0.1.2
- No more ADDON_ACTION_BLOCKED errors: before sending, GuildHello checks whether the game restricts addon chat and, if so, waits (up to a minute) for it to lift instead of trying.
- Still restricted after a minute: it asks for a click, except in battlegrounds and arenas.

## 0.1.1
- One blocked send no longer makes GuildHello ask for a click forever: every welcome tries to go out by itself, and it only asks when the game blocks that one.
- Never asks for a click in battlegrounds or arenas.
- The blocked-send notice shows at most once per session.

## 0.1.0
- First version: welcomes new guild members in guild chat after a few seconds, with your own message; it starts with a simple one in English, Spanish or Portuguese, following your client.
- Stays quiet if someone already greeted the new member by name.
- If the game blocks automatic guild chat, it asks and one click sends the welcome.
