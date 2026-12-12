-- GuildHello - by GG Forge
-- Ventana de ajustes, icono del minimapa y comandos. La bienvenida en sí está
-- en Welcome.lua y los mensajes en Messages.lua.
--
-- Rendimiento: sin OnUpdate ni temporizadores repetitivos; la ventana se crea
-- al abrirla por primera vez; los eventos se registran después de cargar.
local ADDON, ns = ...
local L = ns.L
local Brand = ns.Brand

local PREFIX = "|cffe6b84d" .. ADDON .. "|r: "

local db
local frame -- ventana principal (se crea al abrirla por primera vez)

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. msg)
end
ns.Print = Print

-- En combate y en algunas instancias el cliente da valores "secretos" que un
-- addon no puede comparar ni usar como clave. Esos datos se ignoran.
local issecretvalue = _G.issecretvalue
function ns.Secret(v)
    return issecretvalue ~= nil and issecretvalue(v)
end

------------------------------------------------------------------------
-- Ventana: pequeña, sin plantillas pesadas, movible y redimensionable.
------------------------------------------------------------------------

local function SavePlace(self)
    local point, _, relPoint, x, y = self:GetPoint()
    db.pos = { point, relPoint, x, y }
    db.size = { self:GetWidth(), self:GetHeight() }
end

local STYLE_TEXT = { mix = "STYLE_MIX", serious = "STYLE_SERIOUS", funny = "STYLE_FUNNY" }

-- Pone los controles como están los ajustes. Solo se llama con la ventana abierta.
local function Refresh()
    if not frame or not frame:IsShown() then return end
    frame.enabled:SetChecked(db.enabled)
    frame.style:SetText(string.format(L.STYLE, L[STYLE_TEXT[db.style]]))
    frame.lang:SetText(string.format(L.LANGUAGE, ns.LANG_NAMES[db.lang]))
    local hasCustom = #db.custom > 0
    frame.style:SetEnabled(not hasCustom)
    frame.lang:SetEnabled(not hasCustom)
    if not frame.custom:HasFocus() then frame.custom:SetText(table.concat(db.custom, "\n")) end
end
ns.Refresh = Refresh

local function Next(list, current)
    for i, v in ipairs(list) do
        if v == current then return list[i % #list + 1] end
    end
    return list[1]
end

local function SaveCustom(text)
    wipe(db.custom)
    for line in (text .. "\n"):gmatch("(.-)\r?\n") do
        line = strtrim(line)
        if line ~= "" then db.custom[#db.custom + 1] = line end
    end
    db.last = nil
end

local function Preview()
    local text = ns.PickMessage(UnitName("player") or "")
    if text then Print(string.format(L.PREVIEW, text)) end
end
ns.Preview = Preview

local function SmallButton(parent, width)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 20)
    return b
end

-- Controles: activar, estilo, idioma, mensajes propios y probar.
local function AddControls(f)
    local enabled = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
    enabled:SetSize(22, 22)
    enabled:SetPoint("TOPLEFT", 6, -22)
    local label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("LEFT", enabled, "RIGHT", 2, 0)
    label:SetText(L.ENABLED)
    enabled:SetScript("OnClick", function(self)
        db.enabled = self:GetChecked() and true or false
        Print(db.enabled and L.ON or L.OFF)
    end)
    f.enabled = enabled

    local style = SmallButton(f, 150)
    style:SetPoint("TOPLEFT", 10, -50)
    style:SetScript("OnClick", function()
        db.style = Next(ns.STYLES, db.style)
        db.last = nil
        Refresh()
    end)
    f.style = style

    local lang = SmallButton(f, 120)
    lang:SetPoint("LEFT", style, "RIGHT", 6, 0)
    lang:SetScript("OnClick", function()
        db.lang = db.lang % #ns.LANG_NAMES + 1
        db.last = nil
        Refresh()
    end)
    f.lang = lang

    local hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", 10, -78)
    hint:SetPoint("RIGHT", -10, 0)
    hint:SetJustifyH("LEFT")
    hint:SetText(L.CUSTOM)

    local box = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate" or nil)
    box:SetPoint("TOPLEFT", 8, -108)
    box:SetPoint("BOTTOMRIGHT", -8, 54)
    box:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    box:SetBackdropColor(0, 0, 0, 0.5)
    box:SetBackdropBorderColor(0.5, 0.5, 0.5, 0.8)

    local scroll = CreateFrame("ScrollFrame", nil, box, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", -26, 6)
    local custom = CreateFrame("EditBox", nil, scroll)
    custom:SetMultiLine(true)
    custom:SetAutoFocus(false)
    custom:SetFontObject(ChatFontNormal)
    custom:SetWidth(240)
    custom:SetMaxLetters(2000)
    scroll:SetScrollChild(custom)
    scroll:HookScript("OnSizeChanged", function(_, w) if w and w > 0 then custom:SetWidth(w) end end)
    box:EnableMouse(true)
    box:SetScript("OnMouseDown", function() custom:SetFocus() end)
    custom:SetScript("OnEscapePressed", custom.ClearFocus)
    custom:SetScript("OnTextChanged", function(self, userInput)
        if not userInput then return end
        SaveCustom(self:GetText())
        f.style:SetEnabled(#db.custom == 0)
        f.lang:SetEnabled(#db.custom == 0)
    end)
    f.custom = custom

    local test = SmallButton(f, 90)
    test:SetPoint("BOTTOMLEFT", 22, 28)
    test:SetText(L.TEST)
    test:SetScript("OnClick", Preview)
    f.test = test
end

local function CreateMainFrame()
    local name = ADDON .. "Frame"
    local f = CreateFrame("Frame", name, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(db.size and db.size[1] or 330, db.size and db.size[2] or 260)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:SetResizable(true)
    if f.SetResizeBounds then
        f:SetResizeBounds(300, 220, 600, 600)
    else
        f:SetMinResize(300, 220)
        f:SetMaxResize(600, 600)
    end
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePlace(self)
    end)
    if db.pos then
        f:SetPoint(db.pos[1], UIParent, db.pos[2], db.pos[3], db.pos[4])
    else
        f:SetPoint("CENTER")
    end
    f:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    f:SetBackdropColor(0, 0, 0, 0.8)
    f:SetBackdropBorderColor(0.6, 0.6, 0.6, 0.9)

    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(Brand.MEDIA .. "Icon")
    icon:SetSize(14, 14)
    icon:SetPoint("TOPLEFT", 6, -5)

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("LEFT", icon, "RIGHT", 4, 0)
    title:SetText(ADDON)

    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetSize(20, 20)
    close:SetPoint("TOPRIGHT", 1, 1)

    AddControls(f)

    local grip = CreateFrame("Button", nil, f)
    grip:SetSize(14, 14)
    grip:SetPoint("BOTTOMLEFT", 2, 2)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:GetNormalTexture():SetTexCoord(1, 0, 0, 1) -- esquina izquierda: la derecha es para la marca
    grip:GetHighlightTexture():SetTexCoord(1, 0, 0, 1)
    grip:GetPushedTexture():SetTexCoord(1, 0, 0, 1)
    grip:SetScript("OnMouseDown", function() f:StartSizing("BOTTOMLEFT") end)
    grip:SetScript("OnMouseUp", function()
        f:StopMovingOrSizing()
        SavePlace(f)
    end)

    Brand.AddLogo(f)
    Brand.AddCredit(f)

    f:SetScript("OnShow", Refresh)
    tinsert(UISpecialFrames, name) -- se cierra con Escape
    f:Hide()
    return f
end

local function Toggle()
    frame = frame or CreateMainFrame()
    frame:SetShown(not frame:IsShown())
end
ns.Toggle = Toggle

------------------------------------------------------------------------
-- Icono del minimapa (LibDBIcon: lo recogen los addons que agrupan iconos)
------------------------------------------------------------------------

local function MinimapLibs()
    local stub = _G.LibStub
    if not stub then return nil, nil end
    return stub:GetLibrary("LibDataBroker-1.1", true), stub:GetLibrary("LibDBIcon-1.0", true)
end

local function CreateMinimapIcon()
    local ldb, dbicon = MinimapLibs()
    if not ldb or not dbicon then return end
    local launcher = ldb:NewDataObject(ADDON, {
        type = "launcher",
        text = ADDON,
        icon = Brand.MEDIA .. "Icon",
        OnClick = Toggle,
        OnTooltipShow = function(tip)
            tip:AddLine(ADDON)
            tip:AddLine(L.TIP, 0.8, 0.8, 0.8, true)
            Brand.TooltipLine(tip)
        end,
    })
    dbicon:Register(ADDON, launcher, db.minimap)
end

local function ToggleMinimapIcon()
    local _, dbicon = MinimapLibs()
    if not dbicon then return end
    db.minimap.hide = not db.minimap.hide or nil
    if db.minimap.hide then
        dbicon:Hide(ADDON)
        Print(L.MINIMAP_OFF)
    else
        dbicon:Show(ADDON)
        Print(L.MINIMAP_ON)
    end
end

------------------------------------------------------------------------
-- Eventos: solo ADDON_LOADED al principio; el resto después de cargar.
------------------------------------------------------------------------


local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, event, ...)
    if event ~= "ADDON_LOADED" then
        ns.OnWelcomeEvent(event, ...)
    else
        if ... ~= ADDON then return end
        GuildHelloDB = GuildHelloDB or {}
        db = GuildHelloDB
        db.minimap = db.minimap or {}
        if db.enabled == nil then db.enabled = true end
        if not STYLE_TEXT[db.style or ""] then db.style = "mix" end
        if not ns.LANG_NAMES[db.lang or 0] then db.lang = ns.LANG end
        db.custom = db.custom or {}
        ns.db = db
        CreateMinimapIcon()
        self:UnregisterEvent("ADDON_LOADED")
        for _, e in ipairs(ns.WELCOME_EVENTS) do
            pcall(self.RegisterEvent, self, e) -- por si el cliente no tiene alguno
        end
    end
end)

SLASH_GUILDHELLO1 = "/guildhello"
SlashCmdList.GUILDHELLO = function(msg)
    if not db then return end
    msg = strlower(strtrim(msg or ""))
    if msg == "minimap" then
        ToggleMinimapIcon()
    elseif msg == "on" or msg == "off" then
        db.enabled = msg == "on"
        Print(db.enabled and L.ON or L.OFF)
        Refresh()
    elseif msg == "test" or msg == "probar" or msg == "testar" then
        Preview()
    elseif msg == "?" or msg == "help" or msg == "ayuda" or msg == "ajuda" then
        Print(L.HELP)
    else
        Toggle()
    end
end
