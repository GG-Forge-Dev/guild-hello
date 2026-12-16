-- GuildHello - by GG Forge
-- Cuando el chat del sistema dice que alguien ha entrado en la hermandad,
-- espera unos segundos al azar y le da la bienvenida en el chat de hermandad.
-- Si en esa espera alguien ya lo ha nombrado en el chat (a mano o con este
-- addon), no saluda: así diez miembros con el addon no mandan diez mensajes.
-- Si el juego tiene el chat restringido para los addons (combate, encuentros,
-- partidas PvP...), espera a que se levante sin intentarlo, para no provocar el
-- error del juego. Si no se levanta en 3 minutos, no saluda.
-- Si aun así el juego lo bloquea, pregunta con un botón (un clic envía) y el
-- resto de la sesión ya no lo intenta solo: pregunta directamente, para no
-- repetir el error. En campos de batalla y arenas no pregunta.
-- Cada bloqueo deja una línea con el estado del juego en GuildHelloDB.blocks
-- (las 10 últimas), para saber qué lo provoca.
local ADDON, ns = ...
local L = ns.L

local MIN_WAIT, MAX_WAIT = 3, 8 -- segundos antes de saludar
local MAX_PENDING = 5            -- invitaciones en masa: no más de 5 a la vez
local RETRY, MAX_TRIES = 5, 36   -- chat restringido: reintenta cada 5 s durante 3 min

local pending = {} -- nombre en minúsculas -> { name = "Nombre" }
local asking       -- nombre del aviso con botón que está abierto
local Welcome

local function Short(name)
    if not name then return nil end
    return Ambiguate and Ambiguate(name, "short") or (name:match("^[^-]+") or name)
end

-- "%s has joined the guild." -> "^(.+) has joined the guild%.$", en el idioma del cliente.
local joinPattern
local function JoinPattern()
    if joinPattern then return joinPattern end
    local text = ERR_GUILD_JOIN_S or "%s has joined the guild."
    local escaped = text:gsub("[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
    joinPattern = "^" .. escaped:gsub("%%s", "(.+)", 1) .. "$"
    return joinPattern
end

local function Me()
    return Short(UnitName("player"))
end

------------------------------------------------------------------------
-- Envío
------------------------------------------------------------------------

local function Send(name)
    local text = ns.PickMessage(name)
    if not text then return end
    -- Si el juego lo bloquea, avisa con ADDON_ACTION_BLOCKED (justo después).
    ns.lastAttempt = { name = name, at = GetServerTime() }
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    send(text, "GUILD")
end

-- En campos de batalla y arenas un aviso con botón molesta: ahí no se pregunta.
local function InPvP()
    if not IsInInstance then return false end
    local _, kind = IsInInstance()
    return kind == "pvp" or kind == "arena"
end

-- Un valor secreto (ilegible para los addons) cuenta como "sí": mejor esperar.
local function On(v)
    if issecretvalue and issecretvalue(v) then return true end
    return v == true
end

local RESTRICTIONS = { "Chat", "Combat", "Encounter", "ChallengeMode", "PvPMatch" }

-- true si el juego no deja ahora que los addons escriban en el chat. La
-- restricción del chat no cubre todos los casos (el combate, por ejemplo),
-- así que mira también el combate, los encuentros y las restricciones de addons.
local function Locked()
    if InCombatLockdown and InCombatLockdown() then return true end
    local chat = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if chat and On(chat()) then return true end
    if IsEncounterInProgress and On(IsEncounterInProgress()) then return true end
    local R, E = C_RestrictedActions, Enum and Enum.AddOnRestrictionType
    if R and R.IsAddOnRestrictionActive and E then
        for _, kind in ipairs(RESTRICTIONS) do
            if E[kind] ~= nil and On(R.IsAddOnRestrictionActive(E[kind])) then return true end
        end
    end
    return false
end

local function Ask(name)
    asking = name
    StaticPopupDialogs.GUILDHELLO_ASK = StaticPopupDialogs.GUILDHELLO_ASK or {
        text = "%s",
        button1 = L.SEND,
        button2 = CANCEL,
        OnAccept = function()
            local name = asking
            asking = nil
            if not name then return end
            if not Locked() then return Send(name) end
            -- Restringido justo ahora: espera a que se levante y vuelve a preguntar.
            ns.manual = true
            pending[strlower(name)] = { name = name }
            Welcome(name)
        end,
        OnCancel = function() asking = nil end,
        timeout = 60,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
    }
    StaticPopup_Show("GUILDHELLO_ASK", string.format(L.ASK, name))
end

function Welcome(name, tries)
    local key = strlower(name)
    if not pending[key] then return end -- alguien ya lo saludó
    if Locked() then
        tries = (tries or 0) + 1
        if tries < MAX_TRIES then
            C_Timer.After(RETRY, function() Welcome(name, tries) end)
            return
        end
        pending[key] = nil -- 3 minutos restringido: no saluda (ni pregunta)
        return
    end
    pending[key] = nil
    if ns.manual then -- ya bloqueó en esta sesión: pregunta en vez de intentarlo
        if not InPvP() then Ask(name) end
        return
    end
    Send(name)
end

-- Una línea con el estado del juego en el momento del bloqueo.
local function Show(v)
    if issecretvalue and issecretvalue(v) then return "secret" end
    return tostring(v)
end

local function LogBlock()
    local _, kind = IsInInstance()
    local chat = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    local parts = {
        date and date("%Y-%m-%d %H:%M:%S") or tostring(GetServerTime()),
        "zone=" .. Show(GetRealZoneText and GetRealZoneText()),
        "inst=" .. Show(kind),
        "combat=" .. Show(InCombatLockdown()),
        "lock=" .. Show(chat and chat()),
        "afk=" .. Show(UnitIsAFK and UnitIsAFK("player")),
        "group=" .. Show(IsInGroup and IsInGroup()),
    }
    local R, E = C_RestrictedActions, Enum and Enum.AddOnRestrictionType
    if R and R.IsAddOnRestrictionActive and E then
        for k, v in pairs(E) do parts[#parts + 1] = k .. "=" .. Show(R.IsAddOnRestrictionActive(v)) end
    end
    local blocks = ns.db.blocks or {}
    ns.db.blocks = blocks
    table.insert(blocks, 1, table.concat(parts, " "))
    while #blocks > 10 do table.remove(blocks) end
end

------------------------------------------------------------------------
-- Eventos
------------------------------------------------------------------------

local function OnJoin(msg)
    local name = msg:match(JoinPattern())
    name = Short(name)
    if not name or name == "" or name == Me() then return end
    local key = strlower(name)
    if pending[key] then return end
    local count = 0
    for _ in pairs(pending) do count = count + 1 end
    if count >= MAX_PENDING then return end
    pending[key] = { name = name }
    C_Timer.After(math.random(MIN_WAIT, MAX_WAIT), function() Welcome(name) end)
end

-- Un mensaje de la hermandad que nombra al nuevo cuenta como saludo.
local function OnGuildChat(text, sender)
    if not next(pending) then return end
    local from = strlower(Short(sender) or "")
    local lower = strlower(text)
    for key in pairs(pending) do
        if from ~= key and lower:find(key, 1, true) then pending[key] = nil end
    end
end

function ns.OnWelcomeEvent(event, ...)
    if event == "CHAT_MSG_SYSTEM" then
        local msg = ...
        if not ns.db.enabled or type(msg) ~= "string" or ns.Secret(msg) then return end
        if IsInGuild and not IsInGuild() then return end
        OnJoin(msg)
    elseif event == "CHAT_MSG_GUILD" then
        local text, sender = ...
        if type(text) ~= "string" or ns.Secret(text) or ns.Secret(sender) then return end
        OnGuildChat(text, sender)
    elseif event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
        -- El juego no ha dejado enviarlo solo: un clic lo envía, y hasta que
        -- vuelvas a entrar ya no lo intenta solo (pregunta directamente).
        local addon = ...
        local last = ns.lastAttempt
        if addon ~= ADDON or not last or GetServerTime() - last.at > 2 then return end
        ns.lastAttempt = nil
        ns.manual = true
        pcall(LogBlock)
        if InPvP() then return end
        if not ns.warned then -- el aviso, como mucho una vez por sesión
            ns.warned = true
            ns.Print(L.BLOCKED)
        end
        Ask(last.name)
    end
end

ns.WELCOME_EVENTS = { "CHAT_MSG_SYSTEM", "CHAT_MSG_GUILD", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN" }
