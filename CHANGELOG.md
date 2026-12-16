# Changelog

## 0.2.0
- GuildHello no longer tries to send by itself: the game blocks addons that write in chat on their own (the ADDON_ACTION_BLOCKED error), even in a city out of combat. Now it always asks, and one click sends the welcome. No more errors.
- If several people join at once, it asks one after another.
- If someone greets the new member while the question is open, it closes.
- It still waits while the chat is restricted (combat, encounters, keystones, PvP matches) and never asks in battlegrounds or arenas.

## 0.1.4
- If the game still blocks a welcome, the error shows at most once per session: for the rest of the session GuildHello asks (one click sends it) instead of trying by itself. Next session it tries by itself again.
- Each block saves one line with the game state (zone, combat, restrictions) in the saved variables, the last 10, to find what causes it.

## 0.1.3
- Fixes the ADDON_ACTION_BLOCKED error that could still appear: the game's chat-restriction check does not cover combat, so GuildHello now also waits while you are in combat, in a boss encounter, a keystone or a PvP match.
- Still restricted after 3 minutes: it skips that welcome quietly instead of asking (a click would be blocked too).
- Clicking Send while the chat is restricted no longer triggers the error: it waits and sends it when allowed.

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
