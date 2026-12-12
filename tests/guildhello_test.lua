-- Bienvenidas: detección, espera, no repetir si otro saludó, mensajes y ajustes.
local T = {}

local function Reset(ns, WOW)
    WOW.sent, WOW.popup, WOW.blockChat, WOW.inGuild = {}, nil, false, true
    WOW.advance(60) -- vacía esperas de otros tests
    WOW.sent = {}
    ns.db.enabled, ns.db.style, ns.db.lang, ns.db.needClick, ns.db.last = true, "mix", 1, nil, nil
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
    assert(ns.db.needClick, "lo recuerda")
    WOW.answer(true)
    assert(#WOW.sent == 1 and WOW.sent[1].text:find("Nuevito", 1, true), "el clic envía")
    -- La siguiente vez pregunta directamente, sin intentarlo solo.
    Join(WOW, "Otro")
    WOW.advance(10)
    assert(WOW.popup and WOW.popup.text:find("Otro", 1, true))
    WOW.answer(false)
    assert(#WOW.sent == 1, "cancelar no envía")
end

T["mensajes en los tres idiomas y estilos, sin repetir el último"] = function(ns, WOW)
    Reset(ns, WOW)
    for lang = 1, 3 do
        for _, style in ipairs({ "serious", "funny" }) do
            local list = ns.MESSAGES[lang][style]
            assert(#list >= 5, lang .. style)
            for _, m in ipairs(list) do
                assert(m:find("{name}", 1, true), "falta {name}: " .. m)
                assert(#ns.Fill(m, "Personajelargo", "Una Hermandad Larga") <= 255, m)
            end
        end
    end
    ns.db.style = "serious"
    local last
    for _ = 1, 20 do
        local m = ns.PickMessage("X")
        assert(m ~= last, "repite el último")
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
    assert(not frame.style:IsEnabled(), "con mensajes propios el estilo no aplica")
    Join(WOW, "Nuevito")
    WOW.advance(10)
    local text = WOW.sent[1].text
    assert(text == "Hola Nuevito de Los Test" or text == "Olá Nuevito", text)
    frame.custom:SetText("")
    frame.custom:Fire("OnTextChanged", true)
    assert(#ns.db.custom == 0 and frame.style:IsEnabled())
end

T["los botones cambian estilo e idioma"] = function(ns, WOW)
    Reset(ns, WOW)
    WOW.slash("/guildhello")
    local frame = _G[ADDON_NAME .. "Frame"]
    if not frame:IsShown() then WOW.slash("/guildhello") end
    frame.style:Click()
    assert(ns.db.style == "serious", ns.db.style)
    frame.style:Click()
    frame.style:Click()
    assert(ns.db.style == "mix")
    frame.lang:Click()
    assert(ns.db.lang == 2 and frame.lang:GetText():find("Español", 1, true))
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
