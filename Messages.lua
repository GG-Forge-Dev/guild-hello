-- GuildHello - by GG Forge
-- El mensaje de bienvenida lo escribe el jugador en la ventana. De partida
-- viene uno sencillo en el idioma del cliente (L.DEFAULT_MESSAGE). Si escribe
-- varias líneas, se elige una al azar sin repetir la última.
-- Huecos: {name} y {guild} (también {nombre}/{hermandad} y {nome}/{guilda}).
local _, ns = ...
local L = ns.L

-- Los mensajes que se usan: los del jugador o, si borró todos, el de partida.
function ns.MessageList()
    local custom = ns.db.custom
    if custom and #custom > 0 then return custom end
    return { L.DEFAULT_MESSAGE }
end

local function Fill(text, name, guild)
    name = name:gsub("%%", "%%%%")
    guild = (guild or ""):gsub("%%", "%%%%")
    for _, key in ipairs({ "{name}", "{nombre}", "{nome}" }) do text = text:gsub(key, name) end
    for _, key in ipairs({ "{guild}", "{hermandad}", "{guilda}" }) do text = text:gsub(key, guild) end
    return text
end
ns.Fill = Fill

function ns.PickMessage(name)
    local list = ns.MessageList()
    local pick = list[math.random(#list)]
    if #list > 1 and pick == ns.db.last then
        for _, m in ipairs(list) do if m ~= ns.db.last then pick = m break end end
    end
    ns.db.last = pick
    local guild = GetGuildInfo and GetGuildInfo("player") or ""
    local text = Fill(pick, name, guild)
    if #text > 255 then -- el chat no admite más; sin cortar una letra por la mitad
        text = text:sub(1, 255):gsub("[\192-\255][\128-\191]*$", "")
    end
    return text
end
