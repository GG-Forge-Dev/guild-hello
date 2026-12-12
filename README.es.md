# GuildHello

[English](README.md)

Addon para WoW Forever (cliente 1.60, Interface 16001), hecho por [GG Forge](https://gg-forge.com/?ref=guildhello). En inglés, español y portugués.

Cuando alguien entra en tu hermandad, GuildHello le da la bienvenida en el chat de hermandad a los pocos segundos: un mensaje serio, gracioso o tuyo, en inglés, español o portugués. Si mientras espera alguien ya saludó al nuevo por su nombre, no dice nada, así diez miembros con el addon no mandan diez bienvenidas.

## Uso
- Icono del minimapa o `/guildhello`: ajustes (activar, estilo, idioma, tus mensajes y prueba).
- `/guildhello on` / `off`: activa o desactiva las bienvenidas.
- `/guildhello test`: muestra un mensaje de prueba (solo lo ves tú).
- `/guildhello minimap`: muestra u oculta el icono del minimapa.
- Tus mensajes pueden usar `{nombre}` y `{hermandad}` (o `{name}` y `{guild}`).

Si el juego no deja que los addons escriban solos en el chat de hermandad, GuildHello te pregunta y un clic envía la bienvenida.

## Ligero
Solo escucha el aviso del sistema de "se ha unido a la hermandad". Sin temporizadores en segundo plano, y la ventana se crea solo al abrirla.

## Desarrollo
```
cd tools && npm ci && cd ..
node tools/check.js
node tools/test.js
```
Se publica subiendo un tag `vX.Y.Z` (ver `docs/publicar.md`).
