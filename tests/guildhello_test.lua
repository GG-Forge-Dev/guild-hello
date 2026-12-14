-- Bienvenidas: detección, espera, no repetir si otro saludó, mensajes y ajustes.
local T = {}

local function Reset(ns, WOW)
    WOW.sent, WOW.popup, WOW.blockChat, WOW.inGuild, WOW.instance = {}, nil, false, true, nil
    WOW.advance(60) -- vacía esperas de otros tests
    WOW.sent = {}
    ns.db.enabled, ns.db.last, ns.warned = true, nil, nil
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

T["un bloqueo no deja el clic puesto: la siguiente vez lo intenta solo"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.blockChat = true
    Join(WOW, "Nuevito")
    WOW.advance(10)
    WOW.answer(false)
    WOW.blockChat = false
    Join(WOW, "Otro")
    WOW.advance(10)
    assert(WOW.popup == nil, "no pregunta si el juego deja enviarlo")
    assert(#WOW.sent == 1 and WOW.sent[1].text:find("Otro", 1, true), "enviado solo")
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
