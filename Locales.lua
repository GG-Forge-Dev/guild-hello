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
        HELP = "/guildhello: your welcome message. /guildhello on|off: turn welcomes on or off. /guildhello test: preview a message. /guildhello minimap: show or hide the minimap icon.",
        TIP = "Click: welcome message settings.",
        MINIMAP_ON = "Minimap icon shown.",
        MINIMAP_OFF = "Minimap icon hidden. /guildhello minimap brings it back.",
        ENABLED = "Welcome new guild members",
        CUSTOM = "Your welcome message. Use {name} and {guild}. With several lines, one is picked at random.",
        DEFAULT_MESSAGE = "Welcome to the guild, {name}!",
        TEST = "Preview",
        PREVIEW = "Preview, only you see it: %s",
        ON = "Welcomes on.",
        OFF = "Welcomes off.",
        BLOCKED = "The game did not let GuildHello send the welcome by itself: until you log in again, it asks and one click sends it. In battlegrounds and arenas it does not ask.",
        ASK = "Welcome %s to the guild?",
        SEND = "Send",
    },
    -- Español
    {
        DEVELOPED = "Desarrollado por GG Forge",
        COPY = "Ctrl+C para copiar, Escape para cerrar",
        HELP = "/guildhello: tu mensaje de bienvenida. /guildhello on|off: activa o desactiva las bienvenidas. /guildhello test: muestra un mensaje de prueba. /guildhello minimap: muestra u oculta el icono del minimapa.",
        TIP = "Clic: ajustes del mensaje de bienvenida.",
        MINIMAP_ON = "Icono del minimapa visible.",
        MINIMAP_OFF = "Icono del minimapa oculto. /guildhello minimap lo vuelve a mostrar.",
        ENABLED = "Dar la bienvenida a los nuevos de la hermandad",
        CUSTOM = "Tu mensaje de bienvenida. Usa {nombre} y {hermandad}. Con varias líneas, se elige una al azar.",
        DEFAULT_MESSAGE = "¡Bienvenid@ a la hermandad, {nombre}!",
        TEST = "Probar",
        PREVIEW = "Prueba, solo la ves tú: %s",
        ON = "Bienvenidas activadas.",
        OFF = "Bienvenidas desactivadas.",
        BLOCKED = "El juego no ha dejado que GuildHello enviara la bienvenida solo: hasta que vuelvas a entrar, te pregunta y un clic la envía. En campos de batalla y arenas no pregunta.",
        ASK = "¿Dar la bienvenida a %s?",
        SEND = "Enviar",
    },
    -- Portugués
    {
        DEVELOPED = "Desenvolvido por GG Forge",
        COPY = "Ctrl+C para copiar, Escape para fechar",
        HELP = "/guildhello: sua mensagem de boas-vindas. /guildhello on|off: ativa ou desativa as boas-vindas. /guildhello test: mostra uma mensagem de teste. /guildhello minimap: mostra ou oculta o ícone do minimapa.",
        TIP = "Clique: ajustes da mensagem de boas-vindas.",
        MINIMAP_ON = "Ícone do minimapa visível.",
        MINIMAP_OFF = "Ícone do minimapa oculto. /guildhello minimap o mostra de novo.",
        ENABLED = "Dar boas-vindas aos novos da guilda",
        CUSTOM = "Sua mensagem de boas-vindas. Use {nome} e {guilda}. Com várias linhas, uma é escolhida ao acaso.",
        DEFAULT_MESSAGE = "Boas-vindas à guilda, {nome}!",
        TEST = "Testar",
        PREVIEW = "Teste, só você vê: %s",
        ON = "Boas-vindas ativadas.",
        OFF = "Boas-vindas desativadas.",
        BLOCKED = "O jogo não deixou o GuildHello enviar as boas-vindas sozinho: até você entrar de novo, ele pergunta e um clique envia. Em campos de batalha e arenas não pergunta.",
        ASK = "Dar boas-vindas a %s?",
        SEND = "Enviar",
    },
}

ns.L = TEXTS[ns.LANG]
