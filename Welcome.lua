-- GuildHello - by GG Forge
-- Cuando el chat del sistema dice que alguien ha entrado en la hermandad,
-- espera unos segundos al azar y te pregunta con un botón si darle la
-- bienvenida: un clic la envía al chat de hermandad. Nunca escribe solo, porque
-- el juego no deja que los addons escriban solos en el chat (da un error).
-- Si en esa espera alguien ya lo ha nombrado en el chat, no pregunta: así diez
-- miembros con el addon no mandan diez mensajes.
-- Mientras el juego restringe el chat a los addons (combate, encuentros,
-- partidas PvP...), espera para preguntar, porque ahí ni el clic funcionaría;
-- si no se levanta en 3 minutos, no pregunta. En campos de batalla y arenas
-- no pregunta nunca.
local ADDON, ns = ...
local L = ns.L

local MIN_WAIT, MAX_WAIT = 3, 8 -- segundos antes de preguntar
local MAX_PENDING = 5            -- invitaciones en masa: no más de 5 a la vez
local RETRY, MAX_TRIES = 5, 36   -- chat restringido: mira cada 5 s durante 3 min

local pending = {} -- nombre en minúsculas -> { name = "Nombre" }
local queue = {}   -- nombres listos para preguntar, en orden de llegada
local asking       -- nombre del aviso con botón que está abierto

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
-- Envío (solo desde el clic del jugador)
------------------------------------------------------------------------

local function Send(name)
    local text = ns.PickMessage(name)
    if not text then return end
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

-- true si el juego no deja ahora escribir en el chat ni con un clic.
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

------------------------------------------------------------------------
-- Pregunta
------------------------------------------------------------------------

local Wait

-- Abre el aviso del siguiente de la cola que siga sin saludar.
local function ShowNext()
    if asking then return end
    while queue[1] do
        local name = table.remove(queue, 1)
        if pending[strlower(name)] then
            -- Entre tanto entraste en PvP o en combate: Wait lo descarta o espera.
            if InPvP() or Locked() then
                Wait(name)
            else
                asking = name
                StaticPopup_Show("GUILDHELLO_ASK", string.format(L.ASK, name))
                return
            end
        end
    end
end

local function Answered()
    asking = nil
    C_Timer.After(0.5, ShowNext) -- tras cerrarse este aviso
end

StaticPopupDialogs.GUILDHELLO_ASK = {
    text = "%s",
    button1 = L.SEND,
    button2 = CANCEL,
    OnAccept = function()
        local name = asking
        Answered()
        if not name then return end
        if Locked() then return Wait(name) end -- ni el clic pasaría: espera y vuelve a preguntar
        pending[strlower(name)] = nil
        Send(name)
    end,
    OnCancel = function()
        if asking then pending[strlower(asking)] = nil end
        Answered()
    end,
    timeout = 60,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

-- Espera a que el chat no esté restringido y lo pone en la cola de preguntas.
function Wait(name, tries)
    local key = strlower(name)
    if not pending[key] then return end -- alguien ya lo saludó
    if InPvP() then pending[key] = nil return end
    if Locked() then
        tries = (tries or 0) + 1
        if tries < MAX_TRIES then
            C_Timer.After(RETRY, function() Wait(name, tries) end)
        else
            pending[key] = nil -- 3 minutos restringido: no pregunta
        end
        return
    end
    queue[#queue + 1] = name
    ShowNext()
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
    C_Timer.After(math.random(MIN_WAIT, MAX_WAIT), function() Wait(name) end)
end

-- Un mensaje de la hermandad que nombra al nuevo cuenta como saludo; si su
-- aviso estaba abierto, se cierra.
local function OnGuildChat(text, sender)
    if not next(pending) then return end
    local from = strlower(Short(sender) or "")
    local lower = strlower(text)
    for key in pairs(pending) do
        if from ~= key and lower:find(key, 1, true) then
            pending[key] = nil
            if asking and strlower(asking) == key then
                StaticPopup_Hide("GUILDHELLO_ASK")
                Answered()
            end
        end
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
    end
end

ns.WELCOME_EVENTS = { "CHAT_MSG_SYSTEM", "CHAT_MSG_GUILD" }
