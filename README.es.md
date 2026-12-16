# GuildHello

[English](README.md)

Addon para WoW Forever (cliente 1.60, Interface 16001), hecho por [GG Forge](https://gg-forge.com/?ref=guildhello). En inglés, español y portugués.

Cuando alguien entra en tu hermandad, GuildHello espera unos segundos y te pregunta si darle la bienvenida: un clic envía tu propio mensaje al chat de hermandad. Trae uno sencillo en el idioma de tu cliente («¡Bienvenid@ a la hermandad, {nombre}!»), listo para cambiarlo. Si mientras espera alguien ya saludó al nuevo por su nombre, no pregunta, así diez miembros con el addon no mandan diez bienvenidas.

## Uso
- Icono del minimapa o `/guildhello`: tu mensaje de bienvenida, activar o desactivar y una prueba.
- `/guildhello on` / `off`: activa o desactiva las bienvenidas.
- `/guildhello test`: muestra un mensaje de prueba (solo lo ves tú).
- `/guildhello minimap`: muestra u oculta el icono del minimapa.
- El mensaje puede usar `{nombre}` y `{hermandad}` (o `{name}` y `{guild}`). Con varias líneas, se elige una al azar.

Nunca escribe solo: el juego bloquea a los addons que escriben solos en el chat, así que la bienvenida sale siempre con tu clic. Mientras el juego restringe el chat a los addons (en combate, encuentros con jefes, piedras angulares o partidas PvP), espera para preguntar, porque ni el clic pasaría; si sigue restringido tras 3 minutos, se salta esa bienvenida. En campos de batalla y arenas nunca pregunta. Si entran varios a la vez, pregunta uno detrás de otro.

## Ligero
Solo escucha el aviso del sistema de "se ha unido a la hermandad". Sin temporizadores en segundo plano, y la ventana se crea solo al abrirla.

## Desarrollo
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Se publica subiendo un tag `vX.Y.Z` (ver `docs/publicar.md`).
