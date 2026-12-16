# Plantillas de descripción

Hay dos, porque las normas no son iguales:
- **CurseForge** permite la web del autor y enlaces de donación **al final** de la descripción, en tamaño moderado (Moderation Policies, oct. 2026).
- **Wago** prohíbe "any form of advertising or promotion to a brand or service" en el addon y en su página (Developer Agreement, cláusula 1(c)(7)). Allí va solo el crédito de autor, sin enlace ni llamada a visitar la web; la web va en el campo **Website** de la ficha, que es un campo propio de Wago. Si Wago confirma por escrito que se permite más, se cambia.

Sustituye el texto entre corchetes. Va en inglés (es el idioma que más se lee en las dos webs); la línea de idiomas avisa de que el addon está en español y portugués.

## Datos de la ficha (CurseForge y Wago)

- **Título:** GuildHello - Guild Welcome Message
- **Resumen:** Automatically welcomes new guild members in guild chat with your own message. No welcome spam: it stays quiet if someone already greeted them. Lightweight.
- **Categoría:** Chat & Communication.
- **Licencia:** MIT.
- **Logo:** `docs/logo.png` (400×400).

## CurseForge

---

A free addon for **World of Warcraft Forever**, made by [GG Forge](https://gg-forge.com/en/?ref=guildhello).

Automatically welcome new guild members in guild chat with your own message.

*Español: mensaje de bienvenida automático para los nuevos de la hermandad.*

## How it works

1. Someone joins your guild: GuildHello waits a few seconds and welcomes them by name in guild chat.
2. If anyone already greeted them by name in the meantime, it stays quiet, so ten members with the addon don't send ten welcomes.
3. Write your message with `{name}` and `{guild}`. It starts with a simple one in English, Spanish or Portuguese, following your client.

It sends the welcome by itself. While the game restricts addon chat (in combat, boss encounters, keystones or PvP matches), it waits instead of triggering a game error; if it is still restricted after 3 minutes, it skips that welcome. If the game blocks a welcome anyway, it asks you and one click sends it, and for the rest of that session it asks instead of trying by itself, so the error does not repeat. In battlegrounds and arenas it never asks.

## Commands

- `/guildhello`: your welcome message, on/off and a preview.
- `/guildhello on` / `off`: turn welcomes on or off.
- `/guildhello test`: preview a message, only you see it.
- `/guildhello minimap`: show or hide the minimap icon.

## Lightweight

It only listens to the "has joined the guild" system message. No background timers, and the window is created only when you open it. English, Spanish and Portuguese.

## More from GG Forge

More free addons for WoW Forever: **[all GG Forge addons on CurseForge](https://www.curseforge.com/members/gg_forge/projects)**.

Source code: https://github.com/GG-Forge-Dev/guild-hello

---

## Wago

---

A free addon for **World of Warcraft Forever**, by GG Forge.

[Mismo texto que en CurseForge desde "Una o dos frases" hasta "Lightweight", incluido.]

Source code: https://github.com/GG-Forge-Dev/guild-hello

---

Campo **Website** de la ficha: `https://gg-forge.com/en/?ref=guildhello`
