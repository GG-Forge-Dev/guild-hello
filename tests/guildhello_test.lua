-- Bienvenidas: detección, espera, no repetir si otro saludó, mensajes y ajustes.
local T = {}

local function Reset(ns, WOW)
    WOW.sent, WOW.popup, WOW.blockChat, WOW.inGuild, WOW.instance, WOW.lockdown = {}, nil, false, true, nil, nil
    WOW.combat = nil
    wipe(WOW.restricted)
    WOW.advance(60) -- vacía esperas de otros tests
    WOW.sent = {}
    ns.db.enabled, ns.db.last, ns.warned, ns.manual, ns.db.blocks = true, nil, nil, nil, nil
    wipe(ns.db.custom)
end

local function Join(WOW, name)
    WOW.fire("CHAT_MSG_SYSTEM", string.format(ERR_GUILD_JOIN_S, name))
end

T["saluda al nuevo en el chat de hermandad tras unos segundos"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, "Nuevito")
    WOW.advance(2)
    assert(#WOW.sent == 0, "espera antes de saludar")
    WOW.advance(7)
    assert(#WOW.sent == 1, "un saludo, no " .. #WOW.sent)
    assert(WOW.sent[1].chat == "GUILD", "en el chat de hermandad")
    assert(WOW.sent[1].text:find("Nuevito", 1, true), WOW.sent[1].text)
    assert(not WOW.sent[1].text:find("{", 1, true), "sin huecos sin rellenar: " .. WOW.sent[1].text)
end

T["no saluda si otro ya nombró al nuevo"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, "Nuevito-Realm")
    WOW.fire("CHAT_MSG_GUILD", "bienvenido nuevito!!", "Otro-Realm")
    WOW.advance(10)
    assert(#WOW.sent == 0, "otro ya lo saludó")
end

T["lo que dice el propio nuevo no cuenta como saludo"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, "Nuevito")
    WOW.fire("CHAT_MSG_GUILD", "hola soy Nuevito", "Nuevito-Realm")
    WOW.advance(10)
    assert(#WOW.sent == 1, "debería saludar")
end

T["no se saluda a sí mismo ni con las bienvenidas apagadas"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, WOW.me)
    WOW.advance(10)
    assert(#WOW.sent == 0, "a uno mismo no")
    WOW.slash("/guildhello", "off")
    Join(WOW, "Otro")
    WOW.advance(10)
    assert(#WOW.sent == 0, "apagado no saluda")
    WOW.slash("/guildhello", "on")
end

T["otros mensajes del sistema no hacen nada"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.fire("CHAT_MSG_SYSTEM", "Nuevito has come online.")
    WOW.advance(10)
    assert(#WOW.sent == 0)
end

T["invitación en masa: como mucho 5 saludos"] = function(ns, WOW)
    Reset(ns, WOW)
    for i = 1, 8 do Join(WOW, "Nuevo" .. i) end
    WOW.advance(10)
    assert(#WOW.sent == 5, #WOW.sent)
end

T["si el juego bloquea el chat, pregunta y un clic lo envía"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.blockChat = true
    Join(WOW, "Nuevito")
    WOW.advance(10)
    assert(#WOW.sent == 0, "bloqueado")
    assert(WOW.popup and WOW.popup.text:find("Nuevito", 1, true), "pregunta con un botón")
    WOW.answer(true)
    assert(#WOW.sent == 1 and WOW.sent[1].text:find("Nuevito", 1, true), "el clic envía")
    Join(WOW, "Otro")
    WOW.advance(10)
    assert(WOW.popup and WOW.popup.text:find("Otro", 1, true))
    WOW.answer(false)
    assert(#WOW.sent == 1, "cancelar no envía")
end

T["tras un bloqueo, el resto de la sesión pregunta sin intentarlo"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.blockChat = true
    Join(WOW, "Nuevito")
    WOW.advance(10)
    WOW.answer(false)
    local blocked, before = 0, WOW.fire
    WOW.fire = function(event, ...)
        if event == "ADDON_ACTION_BLOCKED" then blocked = blocked + 1 end
        return before(event, ...)
    end
    Join(WOW, "Otro")
    WOW.advance(10)
    WOW.fire = before
    assert(blocked == 0, "no repite el error")
    assert(WOW.popup and WOW.popup.text:find("Otro", 1, true), "pregunta directamente")
    WOW.answer(true)
    assert(#WOW.sent == 1 and WOW.sent[1].text:find("Otro", 1, true), "el clic envía")
    -- Nueva sesión: vuelve a intentarlo solo.
    ns.manual = nil
    WOW.blockChat = false
    Join(WOW, "Tercero")
    WOW.advance(10)
    assert(WOW.popup == nil and #WOW.sent == 2, "enviado solo en la nueva sesión")
end

T["cada bloqueo guarda el estado del juego (las 10 últimas)"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.blockChat, WOW.instance = true, "pvp"
    WOW.restricted.PvPMatch = nil
    for i = 1, 12 do
        ns.manual = nil
        Join(WOW, "Nuevo" .. i)
        WOW.advance(10)
    end
    local blocks = ns.db.blocks
    assert(blocks and #blocks == 10, "10 líneas, no " .. tostring(blocks and #blocks))
    assert(blocks[1]:find("inst=pvp", 1, true) and blocks[1]:find("combat=false", 1, true)
        and blocks[1]:find("PvPMatch=false", 1, true), blocks[1])
end

T["el aviso del bloqueo sale como mucho una vez por sesión"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.blockChat = true
    local before = #WOW.printed
    Join(WOW, "Uno")
    WOW.advance(10)
    WOW.answer(false)
    Join(WOW, "Dos")
    WOW.advance(10)
    WOW.answer(false)
    local warnings = 0
    for i = before + 1, #WOW.printed do
        if tostring(WOW.printed[i]):find(ns.L.BLOCKED, 1, true) then warnings = warnings + 1 end
    end
    assert(warnings == 1, "avisos: " .. warnings)
end

T["en campos de batalla y arenas no pide clic"] = function(ns, WOW)
    for _, kind in ipairs({ "pvp", "arena" }) do
        Reset(ns, WOW)
        WOW.blockChat, WOW.instance = true, kind
        Join(WOW, "Nuevito")
        WOW.advance(10)
        assert(WOW.popup == nil, "sin aviso en " .. kind)
        assert(#WOW.sent == 0)
    end
    Reset(ns, WOW)
    WOW.blockChat, WOW.instance = true, "party"
    Join(WOW, "Nuevito")
    WOW.advance(10)
    assert(WOW.popup, "en mazmorra sí pregunta")
    WOW.answer(false)
end

T["con el chat restringido espera sin provocar el error y envía al levantarse"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.lockdown = true
    local blocked = 0
    local before = WOW.fire
    WOW.fire = function(event, ...)
        if event == "ADDON_ACTION_BLOCKED" then blocked = blocked + 1 end
        return before(event, ...)
    end
    Join(WOW, "Nuevito")
    WOW.advance(10)
    WOW.advance(20)
    assert(#WOW.sent == 0 and WOW.popup == nil, "espera")
    WOW.lockdown = false
    WOW.advance(5)
    WOW.fire = before
    assert(blocked == 0, "no llama a la función bloqueada")
    assert(#WOW.sent == 1 and WOW.sent[1].text:find("Nuevito", 1, true), "enviado al levantarse")
end

T["con el chat restringido, si otro saluda en la espera no envía"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.lockdown = true
    Join(WOW, "Nuevito")
    WOW.advance(15)
    WOW.fire("CHAT_MSG_GUILD", "bienvenido Nuevito", "Otro")
    WOW.lockdown = false
    WOW.advance(10)
    assert(#WOW.sent == 0)
end

-- Cuenta los ADDON_ACTION_BLOCKED (el error que ve el jugador) mientras corre fn.
local function CountBlocked(WOW, fn)
    local blocked, before = 0, WOW.fire
    WOW.fire = function(event, ...)
        if event == "ADDON_ACTION_BLOCKED" then blocked = blocked + 1 end
        return before(event, ...)
    end
    fn()
    WOW.fire = before
    return blocked
end

T["si el chat sigue restringido 3 minutos: no saluda ni pregunta"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.lockdown = true
    local blocked = CountBlocked(WOW, function()
        Join(WOW, "Nuevito")
        for _ = 1, 40 do WOW.advance(5) end
        WOW.lockdown = false
        WOW.advance(10)
    end)
    assert(blocked == 0, "sin error")
    assert(WOW.popup == nil and #WOW.sent == 0, "se rinde en silencio")
end

T["en combate espera sin provocar el error y envía al salir"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.combat = true
    local blocked = CountBlocked(WOW, function()
        Join(WOW, "Nuevito")
        WOW.advance(30)
        assert(#WOW.sent == 0 and WOW.popup == nil, "espera")
        WOW.combat = false
        WOW.advance(5)
    end)
    assert(blocked == 0, "no llama a la función bloqueada")
    assert(#WOW.sent == 1 and WOW.sent[1].text:find("Nuevito", 1, true), "enviado al salir de combate")
end

T["con una restricción de addons activa (partida PvP, encuentro...) espera"] = function(ns, WOW)
    for _, kind in ipairs({ "PvPMatch", "Encounter", "ChallengeMode", "Chat" }) do
        Reset(ns, WOW)
        WOW.restricted[kind] = true
        local blocked = CountBlocked(WOW, function()
            Join(WOW, "Nuevito")
            WOW.advance(30)
            assert(#WOW.sent == 0, "espera con " .. kind)
            WOW.restricted[kind] = nil
            WOW.advance(5)
        end)
        assert(blocked == 0, "sin error con " .. kind)
        assert(#WOW.sent == 1, "enviado al levantarse " .. kind)
    end
end

T["un valor secreto cuenta como restringido"] = function(ns, WOW)
    Reset(ns, WOW)
    local secret = {}
    issecretvalue = function(v) return v == secret end
    local real = C_ChatInfo.InChatMessagingLockdown
    C_ChatInfo.InChatMessagingLockdown = function() return secret end
    Join(WOW, "Nuevito")
    WOW.advance(30)
    assert(#WOW.sent == 0, "espera")
    C_ChatInfo.InChatMessagingLockdown = real
    issecretvalue = nil
    WOW.advance(5)
    assert(#WOW.sent == 1, "enviado al poder leerlo")
end

T["clic con el chat restringido: no provoca el error, espera y vuelve a preguntar"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.blockChat = true
    Join(WOW, "Nuevito")
    WOW.advance(10)
    assert(WOW.popup, "pregunta")
    WOW.blockChat, WOW.combat = false, true
    local blocked = CountBlocked(WOW, function()
        WOW.answer(true)
        WOW.advance(20)
        assert(#WOW.sent == 0 and WOW.popup == nil, "espera")
        WOW.combat = false
        WOW.advance(5)
    end)
    assert(blocked == 0, "sin error")
    assert(WOW.popup and WOW.popup.text:find("Nuevito", 1, true), "vuelve a preguntar al salir de combate")
    WOW.answer(true)
    assert(#WOW.sent == 1 and WOW.sent[1].text:find("Nuevito", 1, true), "el clic envía")
end

T["de partida trae un mensaje sencillo en el idioma del cliente, ya escrito"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.slash("/guildhello")
    local frame = _G[ADDON_NAME .. "Frame"]
    if not frame:IsShown() then WOW.slash("/guildhello") end
    frame:Hide()
    frame:Show()
    assert(frame.custom:GetText() == ns.L.DEFAULT_MESSAGE, "el cuadro enseña el mensaje de partida")
    Join(WOW, "Nuevito")
    WOW.advance(10)
    local expected = ns.Fill(ns.L.DEFAULT_MESSAGE, "Nuevito", WOW.guild)
    assert(WOW.sent[1].text == expected, WOW.sent[1].text)
    assert(not expected:find("{", 1, true), expected)
end

T["con varias líneas no repite la última"] = function(ns, WOW)
    Reset(ns, WOW)
    ns.db.custom[1], ns.db.custom[2] = "A {name}", "B {name}"
    local last
    for _ = 1, 10 do
        local m = ns.PickMessage("X")
        assert(m ~= last, "repite")
        last = m
    end
end

T["los mensajes propios mandan y rellenan los huecos en cualquier idioma"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.slash("/guildhello")
    local frame = _G[ADDON_NAME .. "Frame"]
    if not frame:IsShown() then WOW.slash("/guildhello") end
    frame.custom:SetText("Hola {nombre} de {hermandad}\n\n  Olá {nome}  \n")
    frame.custom:Fire("OnTextChanged", true)
    assert(#ns.db.custom == 2, "líneas vacías fuera: " .. #ns.db.custom)
    Join(WOW, "Nuevito")
    WOW.advance(10)
    local text = WOW.sent[1].text
    assert(text == "Hola Nuevito de Los Test" or text == "Olá Nuevito", text)
    frame.custom:SetText("")
    frame.custom:Fire("OnTextChanged", true)
    assert(#ns.db.custom == 0, "vacío")
    assert(ns.PickMessage("Z") == ns.Fill(ns.L.DEFAULT_MESSAGE, "Z", WOW.guild), "sin mensajes vuelve al de partida")
end

T["la casilla activa y desactiva"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.slash("/guildhello")
    local frame = _G[ADDON_NAME .. "Frame"]
    if not frame:IsShown() then WOW.slash("/guildhello") end
    frame.enabled:SetChecked(false)
    frame.enabled:Click()
    assert(ns.db.enabled == false)
end

T["probar enseña un mensaje solo al jugador"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.slash("/guildhello", "test")
    assert(#WOW.sent == 0, "no se envía al chat")
    assert(WOW.lastPrint():find(WOW.me, 1, true), WOW.lastPrint())
end

return T
