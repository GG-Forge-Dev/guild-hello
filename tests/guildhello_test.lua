-- Bienvenidas: detección, espera, aviso con botón, no repetir si otro saludó,
-- mensajes y ajustes. El addon nunca escribe solo: el envío sale del clic.
local T = {}

local function Reset(ns, WOW)
    WOW.inGuild, WOW.instance, WOW.lockdown, WOW.combat = true, nil, nil, nil
    wipe(WOW.restricted)
    issecretvalue = nil
    -- vacía avisos y esperas de otros tests
    for _ = 1, 50 do
        if WOW.popup then WOW.answer(false) end
        WOW.advance(5)
    end
    WOW.sent, WOW.popup = {}, nil
    ns.db.enabled, ns.db.last = true, nil
    wipe(ns.db.custom)
end

local function Join(WOW, name)
    WOW.fire("CHAT_MSG_SYSTEM", string.format(ERR_GUILD_JOIN_S, name))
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

T["pregunta tras unos segundos y un clic envía al chat de hermandad"] = function(ns, WOW)
    Reset(ns, WOW)
    local blocked = CountBlocked(WOW, function()
        Join(WOW, "Nuevito")
        WOW.advance(2)
        assert(WOW.popup == nil, "espera antes de preguntar")
        WOW.advance(7)
    end)
    assert(blocked == 0, "nunca intenta escribir solo")
    assert(#WOW.sent == 0, "no envía sin clic")
    assert(WOW.popup and WOW.popup.text:find("Nuevito", 1, true), "pregunta con un botón")
    WOW.answer(true)
    assert(#WOW.sent == 1, "un saludo, no " .. #WOW.sent)
    assert(WOW.sent[1].chat == "GUILD", "en el chat de hermandad")
    assert(WOW.sent[1].text:find("Nuevito", 1, true), WOW.sent[1].text)
    assert(not WOW.sent[1].text:find("{", 1, true), "sin huecos sin rellenar: " .. WOW.sent[1].text)
end

T["cancelar no envía"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, "Nuevito")
    WOW.advance(10)
    WOW.answer(false)
    WOW.advance(10)
    assert(#WOW.sent == 0 and WOW.popup == nil)
end

T["no pregunta si otro ya nombró al nuevo"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, "Nuevito-Realm")
    WOW.fire("CHAT_MSG_GUILD", "bienvenido nuevito!!", "Otro-Realm")
    WOW.advance(10)
    assert(WOW.popup == nil and #WOW.sent == 0, "otro ya lo saludó")
end

T["si otro saluda con el aviso abierto, el aviso se cierra"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, "Nuevito")
    WOW.advance(10)
    assert(WOW.popup, "pregunta")
    WOW.fire("CHAT_MSG_GUILD", "bienvenido Nuevito", "Otro")
    assert(WOW.popup == nil, "aviso cerrado")
    WOW.advance(10)
    assert(WOW.popup == nil and #WOW.sent == 0)
end

T["lo que dice el propio nuevo no cuenta como saludo"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, "Nuevito")
    WOW.fire("CHAT_MSG_GUILD", "hola soy Nuevito", "Nuevito-Realm")
    WOW.advance(10)
    assert(WOW.popup, "debería preguntar")
end

T["no se saluda a sí mismo ni con las bienvenidas apagadas"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, WOW.me)
    WOW.advance(10)
    assert(WOW.popup == nil, "a uno mismo no")
    WOW.slash("/guildhello", "off")
    Join(WOW, "Otro")
    WOW.advance(10)
    assert(WOW.popup == nil, "apagado no pregunta")
    WOW.slash("/guildhello", "on")
end

T["otros mensajes del sistema no hacen nada"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.fire("CHAT_MSG_SYSTEM", "Nuevito has come online.")
    WOW.advance(10)
    assert(WOW.popup == nil)
end

T["varios a la vez: un aviso detrás de otro, como mucho 5"] = function(ns, WOW)
    Reset(ns, WOW)
    for i = 1, 8 do Join(WOW, "Nuevo" .. i) end
    WOW.advance(10)
    local asked = 0
    for _ = 1, 10 do
        if not WOW.popup then break end
        asked = asked + 1
        WOW.answer(true)
        WOW.advance(1)
    end
    assert(asked == 5, "avisos: " .. asked)
    assert(#WOW.sent == 5, "enviados: " .. #WOW.sent)
end

T["en la cola: si entras en combate espera y en un BG no pregunta"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, "Uno")
    Join(WOW, "Dos")
    WOW.advance(10)
    assert(WOW.popup, "pregunta por el primero")
    WOW.combat = true
    WOW.answer(false)
    WOW.advance(10)
    assert(WOW.popup == nil, "en combate no abre el siguiente")
    WOW.combat = false
    WOW.advance(5)
    assert(WOW.popup, "al salir de combate pregunta por el segundo")
    Reset(ns, WOW)
    Join(WOW, "Uno")
    Join(WOW, "Dos")
    WOW.advance(10)
    WOW.instance = "pvp"
    WOW.answer(false)
    for _ = 1, 10 do WOW.advance(5) end
    WOW.instance = nil
    WOW.advance(10)
    assert(WOW.popup == nil, "el de la cola se descarta en BG")
end

T["en campos de batalla y arenas no pregunta"] = function(ns, WOW)
    for _, kind in ipairs({ "pvp", "arena" }) do
        Reset(ns, WOW)
        WOW.instance = kind
        Join(WOW, "Nuevito")
        WOW.advance(10)
        assert(WOW.popup == nil and #WOW.sent == 0, "sin aviso en " .. kind)
    end
    Reset(ns, WOW)
    WOW.instance = "party"
    Join(WOW, "Nuevito")
    WOW.advance(10)
    assert(WOW.popup, "en mazmorra sí pregunta")
end

T["con el chat restringido o en combate espera para preguntar"] = function(ns, WOW)
    local cases = {
        { "lockdown", function(on) WOW.lockdown = on end },
        { "combate", function(on) WOW.combat = on end },
    }
    for _, kind in ipairs({ "PvPMatch", "Encounter", "ChallengeMode", "Chat" }) do
        cases[#cases + 1] = { kind, function(on) WOW.restricted[kind] = on or nil end }
    end
    for _, case in ipairs(cases) do
        Reset(ns, WOW)
        case[2](true)
        Join(WOW, "Nuevito")
        WOW.advance(30)
        assert(WOW.popup == nil, "espera con " .. case[1])
        case[2](false)
        WOW.advance(5)
        assert(WOW.popup and WOW.popup.text:find("Nuevito", 1, true), "pregunta al levantarse " .. case[1])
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
    assert(WOW.popup == nil, "espera")
    C_ChatInfo.InChatMessagingLockdown = real
    issecretvalue = nil
    WOW.advance(5)
    assert(WOW.popup, "pregunta al poder leerlo")
end

T["con el chat restringido, si otro saluda en la espera no pregunta"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.lockdown = true
    Join(WOW, "Nuevito")
    WOW.advance(15)
    WOW.fire("CHAT_MSG_GUILD", "bienvenido Nuevito", "Otro")
    WOW.lockdown = false
    WOW.advance(10)
    assert(WOW.popup == nil and #WOW.sent == 0)
end

T["si sigue restringido 3 minutos, no pregunta"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.lockdown = true
    Join(WOW, "Nuevito")
    for _ = 1, 40 do WOW.advance(5) end
    WOW.lockdown = false
    WOW.advance(10)
    assert(WOW.popup == nil and #WOW.sent == 0, "se rinde en silencio")
end

T["clic justo al entrar en combate: sin error, espera y vuelve a preguntar"] = function(ns, WOW)
    Reset(ns, WOW)
    Join(WOW, "Nuevito")
    WOW.advance(10)
    assert(WOW.popup, "pregunta")
    WOW.combat = true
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
    WOW.answer(true)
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
    WOW.answer(true)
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
