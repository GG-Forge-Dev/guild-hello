# GuildHello

[English](README.md)

Addon para WoW Forever (cliente 1.60, Interface 16001), hecho por [GG Forge](https://gg-forge.com/?ref=guildhello). En inglés, español y portugués.

Cuando alguien entra en tu hermandad, GuildHello le da la bienvenida en el chat de hermandad a los pocos segundos con tu propio mensaje. Trae uno sencillo en el idioma de tu cliente («¡Bienvenid@ a la hermandad, {nombre}!»), listo para cambiarlo. Si mientras espera alguien ya saludó al nuevo por su nombre, no dice nada, así diez miembros con el addon no mandan diez bienvenidas.

## Uso
- Icono del minimapa o `/guildhello`: tu mensaje de bienvenida, activar o desactivar y una prueba.
- `/guildhello on` / `off`: activa o desactiva las bienvenidas.
- `/guildhello test`: muestra un mensaje de prueba (solo lo ves tú).
- `/guildhello minimap`: muestra u oculta el icono del minimapa.
- El mensaje puede usar `{nombre}` y `{hermandad}` (o `{name}` y `{guild}`). Con varias líneas, se elige una al azar.

Envía la bienvenida solo. Mientras el juego restringe el chat a los addons (en combate, encuentros con jefes, piedras angulares o partidas PvP), espera a que se levante en vez de provocar un error del juego; si sigue restringido tras 3 minutos, se salta esa bienvenida. Si aun así el juego bloquea una, te pregunta y un clic la envía, y el resto de esa sesión pregunta en vez de intentarlo solo, para que el error no se repita. En campos de batalla y arenas nunca pregunta.

## Ligero
Solo escucha el aviso del sistema de "se ha unido a la hermandad". Sin temporizadores en segundo plano, y la ventana se crea solo al abrirla.

## Desarrollo
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Se publica subiendo un tag `vX.Y.Z` (ver `docs/publicar.md`).
