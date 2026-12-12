-- GuildHello - by GG Forge
-- Mensajes de bienvenida predeterminados (serios y graciosos) en inglés,
-- español y portugués, y la elección del mensaje: al azar, sin repetir el
-- último. Si el jugador escribe los suyos, se usan solo esos.
-- Huecos: {name} y {guild} (también {nombre}/{hermandad} y {nome}/{guilda}).
local _, ns = ...

ns.LANG_NAMES = { "English", "Español", "Português" }
ns.STYLES = { "mix", "serious", "funny" }

ns.MESSAGES = {
    -- Inglés
    {
        serious = {
            "Welcome to {guild}, {name}! Glad to have you with us.",
            "Welcome aboard, {name}! If you need anything, just ask in guild chat.",
            "Hi {name}, welcome to {guild}! Happy to have you here.",
            "Welcome, {name}! Make yourself at home and have fun.",
            "{name}, welcome to the guild! Ask for help or a group anytime.",
            "A warm welcome to {name}! Great to have you in {guild}.",
        },
        funny = {
            "Welcome {name}! Rule #1: always loot the boss. Rule #2: there is no rule #2.",
            "{name} has joined {guild}! Please keep your arms and legs inside the raid at all times.",
            "Welcome {name}! Snacks are in the guild bank. Probably. Don't check.",
            "A wild {name} appears! Welcome to {guild}!",
            "Welcome {name}! Your free hug is waiting in the mailbox.",
            "{name} joined the party! Repair bills are now shared emotionally.",
        },
    },
    -- Español
    {
        serious = {
            "¡Te damos la bienvenida a {guild}, {name}! Nos alegra tenerte con nosotros.",
            "¡Hola, {name}, qué bueno tenerte en {guild}! Si necesitas algo, pregunta por aquí.",
            "¡{name}, ya eres parte de {guild}! Siéntete en casa y a disfrutar.",
            "¡Un gran saludo para {name}, que se acaba de unir a {guild}!",
            "¡Hola, {name}! Cuando quieras grupo o ayuda, avísanos en el chat de la hermandad.",
            "¡Qué alegría verte por aquí, {name}! Te damos la bienvenida a la hermandad.",
        },
        funny = {
            "¡Un {name} salvaje ha aparecido! Te damos la bienvenida a {guild}.",
            "¡{name} se une a {guild}! Regla n.º 1: siempre se despoja al jefe. Regla n.º 2: no hay regla n.º 2.",
            "¡Hola, {name}! Los bocadillos están en el banco de la hermandad. Seguramente. No lo compruebes.",
            "¡Llegó {name}! Por favor, mantén brazos y piernas dentro de la banda en todo momento.",
            "¡Te damos la bienvenida, {name}! Tu abrazo gratis te espera en el buzón.",
            "¡{name} entró en la hermandad! Desde ahora las facturas de reparación se comparten emocionalmente.",
        },
    },
    -- Portugués
    {
        serious = {
            "Boas-vindas, {name}! Que bom ter você com a gente em {guild}.",
            "Olá, {name}! Se precisar de algo, é só perguntar no chat da guilda.",
            "{name}, agora você faz parte de {guild}! Sinta-se em casa e divirta-se.",
            "Um grande salve para {name}, que acabou de entrar em {guild}!",
            "Olá, {name}! Quando quiser grupo ou ajuda, é só chamar aqui na guilda.",
            "Que alegria ter você aqui, {name}! Boas-vindas à guilda.",
        },
        funny = {
            "Um {name} selvagem apareceu! Boas-vindas à guilda!",
            "{name} entrou em {guild}! Regra nº 1: sempre saquear o chefe. Regra nº 2: não existe regra nº 2.",
            "Olá, {name}! Os lanchinhos estão no banco da guilda. Provavelmente. Não confira.",
            "Chegou {name}! Por favor, mantenha braços e pernas dentro da raide o tempo todo.",
            "Boas-vindas, {name}! Seu abraço grátis está te esperando na caixa de correio.",
            "{name} entrou na guilda! A partir de agora, a conta do reparo é dividida emocionalmente.",
        },
    },
}

-- Lista de la que se elige según los ajustes.
function ns.MessageList()
    local db = ns.db
    if db.custom and #db.custom > 0 then return db.custom end
    local set = ns.MESSAGES[db.lang] or ns.MESSAGES[1]
    if db.style == "serious" or db.style == "funny" then return set[db.style] end
    local all = {}
    for _, m in ipairs(set.serious) do all[#all + 1] = m end
    for _, m in ipairs(set.funny) do all[#all + 1] = m end
    return all
end

local function Fill(text, name, guild)
    name = name:gsub("%%", "%%%%")
    guild = (guild or ""):gsub("%%", "%%%%")
    for _, key in ipairs({ "{name}", "{nombre}", "{nome}" }) do text = text:gsub(key, name) end
    for _, key in ipairs({ "{guild}", "{hermandad}", "{guilda}" }) do text = text:gsub(key, guild) end
    return text
end
ns.Fill = Fill

-- Un mensaje al azar, distinto del último que se envió (si hay más de uno).
function ns.PickMessage(name)
    local list = ns.MessageList()
    if #list == 0 then return nil end
    local pick = list[math.random(#list)]
    if #list > 1 and pick == ns.db.last then
        for _ = 1, 5 do
            pick = list[math.random(#list)]
            if pick ~= ns.db.last then break end
        end
        if pick == ns.db.last then
            for _, m in ipairs(list) do if m ~= ns.db.last then pick = m break end end
        end
    end
    ns.db.last = pick
    local guild = GetGuildInfo and GetGuildInfo("player") or ""
    local text = Fill(pick, name, guild)
    if #text > 255 then -- el chat no admite más; sin cortar una letra por la mitad
        text = text:sub(1, 255):gsub("[\192-\255][\128-\191]*$", "")
    end
    return text
end
