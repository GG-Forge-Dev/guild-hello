-- Textos en inglés, español y portugués. El idioma sale del cliente;
-- cualquier otro idioma usa el inglés.
local _, ns = ...

local locale = GetLocale()
-- 1 inglés, 2 español, 3 portugués.
ns.LANG = (locale == "esES" or locale == "esMX") and 2
    or (locale == "ptBR" or locale == "ptPT") and 3
    or 1

local TEXTS = {
    -- Inglés
    {
        DEVELOPED = "Developed by GG Forge",
        COPY = "Ctrl+C to copy, Escape to close",
        HELP = "/guildhello: settings. /guildhello on|off: turn welcomes on or off. /guildhello test: preview a message. /guildhello minimap: show or hide the minimap icon.",
        TIP = "Click: welcome message settings.",
        MINIMAP_ON = "Minimap icon shown.",
        MINIMAP_OFF = "Minimap icon hidden. /guildhello minimap brings it back.",
        ENABLED = "Welcome new guild members",
        STYLE = "Style: %s",
        STYLE_MIX = "serious and funny",
        STYLE_SERIOUS = "serious",
        STYLE_FUNNY = "funny",
        LANGUAGE = "Language: %s",
        CUSTOM = "Your own messages, one per line (empty: the ones above). Use {name} and {guild}.",
        TEST = "Preview",
        PREVIEW = "Preview, only you see it: %s",
        ON = "Welcomes on.",
        OFF = "Welcomes off.",
        BLOCKED = "The game does not let addons write in guild chat by themselves: from now on GuildHello asks you, and one click sends the welcome.",
        ASK = "Welcome %s to the guild?",
        SEND = "Send",
    },
    -- Español
    {
        DEVELOPED = "Desarrollado por GG Forge",
        COPY = "Ctrl+C para copiar, Escape para cerrar",
        HELP = "/guildhello: ajustes. /guildhello on|off: activa o desactiva las bienvenidas. /guildhello test: muestra un mensaje de prueba. /guildhello minimap: muestra u oculta el icono del minimapa.",
        TIP = "Clic: ajustes del mensaje de bienvenida.",
        MINIMAP_ON = "Icono del minimapa visible.",
        MINIMAP_OFF = "Icono del minimapa oculto. /guildhello minimap lo vuelve a mostrar.",
        ENABLED = "Dar la bienvenida a los nuevos de la hermandad",
        STYLE = "Estilo: %s",
        STYLE_MIX = "serio y gracioso",
        STYLE_SERIOUS = "serio",
        STYLE_FUNNY = "gracioso",
        LANGUAGE = "Idioma: %s",
        CUSTOM = "Tus propios mensajes, uno por línea (vacío: los de arriba). Usa {nombre} y {hermandad}.",
        TEST = "Probar",
        PREVIEW = "Prueba, solo la ves tú: %s",
        ON = "Bienvenidas activadas.",
        OFF = "Bienvenidas desactivadas.",
        BLOCKED = "El juego no deja que los addons escriban solos en el chat de hermandad: a partir de ahora GuildHello te pregunta y un clic envía la bienvenida.",
        ASK = "¿Dar la bienvenida a %s?",
        SEND = "Enviar",
    },
    -- Portugués
    {
        DEVELOPED = "Desenvolvido por GG Forge",
        COPY = "Ctrl+C para copiar, Escape para fechar",
        HELP = "/guildhello: ajustes. /guildhello on|off: ativa ou desativa as boas-vindas. /guildhello test: mostra uma mensagem de teste. /guildhello minimap: mostra ou oculta o ícone do minimapa.",
        TIP = "Clique: ajustes da mensagem de boas-vindas.",
        MINIMAP_ON = "Ícone do minimapa visível.",
        MINIMAP_OFF = "Ícone do minimapa oculto. /guildhello minimap o mostra de novo.",
        ENABLED = "Dar boas-vindas aos novos da guilda",
        STYLE = "Estilo: %s",
        STYLE_MIX = "sério e engraçado",
        STYLE_SERIOUS = "sério",
        STYLE_FUNNY = "engraçado",
        LANGUAGE = "Idioma: %s",
        CUSTOM = "Suas próprias mensagens, uma por linha (vazio: as de cima). Use {nome} e {guilda}.",
        TEST = "Testar",
        PREVIEW = "Teste, só você vê: %s",
        ON = "Boas-vindas ativadas.",
        OFF = "Boas-vindas desativadas.",
        BLOCKED = "O jogo não deixa os addons escreverem sozinhos no chat da guilda: a partir de agora o GuildHello pergunta e um clique envia as boas-vindas.",
        ASK = "Dar boas-vindas a %s?",
        SEND = "Enviar",
    },
}

ns.L = TEXTS[ns.LANG]
