local CONFIG = LOGIN_PANEL_CONFIG or {}
local screenW, screenH = guiGetScreenSize()

local textures = {
    background = nil,
    logo = nil,
}

local fonts = {
    title = nil,
    subtitle = nil,
    labels = nil,
}

local ui = {
    elements = {},
    statusText = CONFIG.messages and CONFIG.messages.missingCredentials or "",
    isVisible = false,
    hudStates = {},
    loginInProgress = false,
    buttonHovered = false,
}

local sounds = {
    music = nil,
}

local panelRect = {
    width = CONFIG.ui and CONFIG.ui.windowWidth or 420,
    height = CONFIG.ui and CONFIG.ui.windowHeight or 360,
    x = 0,
    y = 0,
}

local function tocolorFromList(list, alphaOverride)
    if not list then
        return tocolor(255, 255, 255, alphaOverride or 255)
    end

    local r, g, b, a = list[1] or 255, list[2] or 255, list[3] or 255, list[4] or 255
    if alphaOverride then
        a = alphaOverride
    end
    return tocolor(r, g, b, a)
end

local function loadAssets()
    if CONFIG.assets then
        if CONFIG.assets.background and fileExists(CONFIG.assets.background) then
            textures.background = dxCreateTexture(CONFIG.assets.background, "dxt5")
        end
        if CONFIG.assets.logo and CONFIG.assets.logo ~= "" and fileExists(CONFIG.assets.logo) then
            textures.logo = dxCreateTexture(CONFIG.assets.logo, "dxt5")
        end
    end

    fonts.title = dxCreateFont("assets/Roboto-Bold.ttf", 24) or "default-bold"
    fonts.subtitle = dxCreateFont("assets/Roboto-Regular.ttf", 16) or "default"
    fonts.labels = dxCreateFont("assets/Roboto-Regular.ttf", 14) or "default"
end

local function destroyAssets()
    for _, texture in pairs(textures) do
        if isElement(texture) then
            destroyElement(texture)
        end
    end
    textures.background = nil
    textures.logo = nil

    for key, font in pairs(fonts) do
        if isElement(font) then
            destroyElement(font)
            fonts[key] = nil
        end
    end

    if isElement(sounds.music) then
        destroyElement(sounds.music)
        sounds.music = nil
    end
end

local function applyHudVisibility(hide)
    if hide then
        ui.hudStates = {}
        if CONFIG.hudComponents then
            for _, component in ipairs(CONFIG.hudComponents) do
                ui.hudStates[component] = isPlayerHudComponentVisible(component)
                showPlayerHudComponent(component, false)
            end
        end
        showChat(false)
        showCursor(true)
        if CONFIG.controls and CONFIG.controls.disableWhilePanelVisible then
            toggleAllControls(false, true, true)
        end
    else
        if CONFIG.hudComponents then
            for component, wasVisible in pairs(ui.hudStates) do
                if wasVisible ~= nil then
                    showPlayerHudComponent(component, wasVisible)
                end
            end
        end
        ui.hudStates = {}
        showChat(true)
        showCursor(false)
        if CONFIG.controls and CONFIG.controls.disableWhilePanelVisible then
            toggleAllControls(true, true, true)
        end
    end
end

local function updatePanelGeometry()
    panelRect.width = CONFIG.ui and CONFIG.ui.windowWidth or panelRect.width
    panelRect.height = CONFIG.ui and CONFIG.ui.windowHeight or panelRect.height
    panelRect.x = (screenW - panelRect.width) / 2
    panelRect.y = (screenH - panelRect.height) / 2
end

local function renderPanel()
    if not ui.isVisible then
        return
    end

    if textures.background then
        dxDrawImage(0, 0, screenW, screenH, textures.background)
    else
        dxDrawRectangle(0, 0, screenW, screenH, tocolor(20, 20, 20, 240))
    end

    if CONFIG.ui and CONFIG.ui.backgroundTint then
        local tint = CONFIG.ui.backgroundTint
        dxDrawRectangle(0, 0, screenW, screenH, tocolor(tint[1] or 0, tint[2] or 0, tint[3] or 0, tint[4] or 160))
    else
        dxDrawRectangle(0, 0, screenW, screenH, tocolor(0, 0, 0, 160))
    end

    local x, y, w, h = panelRect.x, panelRect.y, panelRect.width, panelRect.height
    dxDrawRectangle(x, y, w, h, tocolor(18, 18, 20, 230))
    dxDrawRectangle(x, y, w, 4, tocolorFromList(CONFIG.ui and CONFIG.ui.accentColor))

    if textures.logo then
        local logoSize = math.min(120, w * 0.35)
        dxDrawImage(x + (w - logoSize) / 2, y + 20, logoSize, logoSize, textures.logo, 0, 0, 0, tocolor(255, 255, 255, 240))
    end

    local title = CONFIG.ui and CONFIG.ui.title or "Painel de Login"
    local subtitle = CONFIG.ui and CONFIG.ui.subtitle or "Autentique-se para continuar"

    local textYOffset = textures.logo and (y + 150) or (y + 40)
    dxDrawText(title, x, textYOffset, x + w, textYOffset + 40, tocolor(255, 255, 255, 245), 1, fonts.title or "default-bold", "center", "top", false, false, false, true)
    dxDrawText(subtitle, x, textYOffset + 45, x + w, textYOffset + 70, tocolor(220, 220, 220, 220), 1, fonts.subtitle or "default", "center", "top")

    local editTop = y + h * 0.45
    local editHeight = 40
    local editMargin = 32
    local editWidth = w - editMargin * 2

    dxDrawRectangle(x + editMargin, editTop - 6, editWidth, editHeight, tocolor(35, 35, 40, 220))
    dxDrawText("Usuário", x + editMargin + 10, editTop - 26, x + editMargin + editWidth, editTop - 10, tocolor(180, 180, 190, 220), 1, fonts.labels or "default", "left", "top")

    dxDrawRectangle(x + editMargin, editTop + editHeight + 18, editWidth, editHeight, tocolor(35, 35, 40, 220))
    dxDrawText("Senha", x + editMargin + 10, editTop + editHeight - 8, x + editMargin + editWidth, editTop + editHeight + 8, tocolor(180, 180, 190, 220), 1, fonts.labels or "default", "left", "top")

    local buttonY = y + h - 82
    local buttonColor = ui.buttonHovered and (CONFIG.ui and tocolorFromList(CONFIG.ui.accentHoverColor)) or tocolorFromList(CONFIG.ui and CONFIG.ui.accentColor)
    dxDrawRectangle(x + editMargin, buttonY, editWidth, 48, buttonColor)
    dxDrawText(ui.loginInProgress and "Entrando..." or "Entrar", x + editMargin, buttonY, x + editMargin + editWidth, buttonY + 48, tocolor(255, 255, 255, 240), 1, fonts.subtitle or "default", "center", "center")

    if ui.statusText and ui.statusText ~= "" then
        dxDrawText(ui.statusText, x + 20, y + h - 28, x + w - 20, y + h - 8, tocolor(200, 200, 200, 210), 1, fonts.labels or "default", "center", "top", false, false, false, true)
    end
end

local function destroyPanel()
    if not ui.isVisible then
        return
    end

    if isElement(ui.elements.button) then
        removeEventHandler("onClientGUIClick", ui.elements.button, attemptLogin)
    end
    if isElement(ui.elements.password) then
        removeEventHandler("onClientGUIAccepted", ui.elements.password, attemptLogin)
    end

    for key, element in pairs(ui.elements) do
        if isElement(element) then
            destroyElement(element)
        end
        ui.elements[key] = nil
    end

    if isElement(sounds.music) then
        stopSound(sounds.music)
        destroyElement(sounds.music)
        sounds.music = nil
    end

    removeEventHandler("onClientRender", root, renderPanel)
    if ui.onMouseMove then
        removeEventHandler("onClientMouseMove", root, ui.onMouseMove)
        ui.onMouseMove = nil
    end

    if ui.onEnterKey then
        removeEventHandler("onClientKey", root, ui.onEnterKey)
        ui.onEnterKey = nil
    end

    ui.isVisible = false
    ui.loginInProgress = false
    ui.statusText = ""
    ui.buttonHovered = false

    applyHudVisibility(false)
end

local function updateButtonHoverState(_, _, absX, absY)
    if not ui.isVisible then
        return
    end

    local x, y, w, h = panelRect.x, panelRect.y, panelRect.width, panelRect.height
    local editMargin = 32
    local buttonY = y + h - 82
    local editWidth = w - editMargin * 2

    ui.buttonHovered = absX >= x + editMargin and absX <= x + editMargin + editWidth and absY >= buttonY and absY <= buttonY + 48
end

local function attemptLogin()
    if not ui.isVisible or ui.loginInProgress then
        return
    end

    local username = guiGetText(ui.elements.username or nil)
    local password = guiGetText(ui.elements.password or nil)

    if not username or username == "" or not password or password == "" then
        ui.statusText = CONFIG.messages and CONFIG.messages.missingCredentials or "Informe usuário e senha."
        return
    end

    ui.loginInProgress = true
    ui.statusText = CONFIG.messages and CONFIG.messages.loginInProgress or "Processando..."
    triggerServerEvent("loginPanel:attemptLogin", localPlayer, username, password)
end

local function onLoginResponse(success, message)
    ui.loginInProgress = false
    ui.statusText = message or ""

    if success then
        setTimer(destroyPanel, 750, 1)
    end
end

local function handleEnterKey(button, press)
    if not ui.isVisible or button ~= "enter" or not press then
        return
    end
    attemptLogin()
end

local function showPanel(message)
    if ui.isVisible then
        if message then
            ui.statusText = message
        end
        return
    end

    loadAssets()
    updatePanelGeometry()

    ui.elements.username = guiCreateEdit(panelRect.x + 42, panelRect.y + panelRect.height * 0.45, panelRect.width - 84, 32, "", false)
    ui.elements.password = guiCreateEdit(panelRect.x + 42, panelRect.y + panelRect.height * 0.45 + 64, panelRect.width - 84, 32, "", false)
    guiEditSetMasked(ui.elements.password, true)

    ui.elements.button = guiCreateButton(panelRect.x + 42, panelRect.y + panelRect.height - 78, panelRect.width - 84, 42, "", false)
    guiSetAlpha(ui.elements.button, 0)

    ui.elements.status = guiCreateLabel(panelRect.x + 42, panelRect.y + panelRect.height - 34, panelRect.width - 84, 24, "", false)
    guiLabelSetHorizontalAlign(ui.elements.status, "center", false)

    addEventHandler("onClientGUIClick", ui.elements.button, attemptLogin, false)
    addEventHandler("onClientRender", root, renderPanel)

    ui.onMouseMove = updateButtonHoverState
    addEventHandler("onClientMouseMove", root, ui.onMouseMove)

    ui.onEnterKey = handleEnterKey
    addEventHandler("onClientKey", root, ui.onEnterKey)

    addEventHandler("onClientGUIAccepted", ui.elements.password, attemptLogin, false)

    ui.isVisible = true
    ui.statusText = message or (CONFIG.messages and CONFIG.messages.missingCredentials or "")
    ui.loginInProgress = false
    ui.buttonHovered = false

    applyHudVisibility(true)

    if CONFIG.assets and CONFIG.assets.music and CONFIG.assets.music ~= "" and CONFIG.assets.music ~= false and fileExists(CONFIG.assets.music) then
        sounds.music = playSound(CONFIG.assets.music, true)
        if sounds.music and CONFIG.assets.musicVolume then
            setSoundVolume(sounds.music, CONFIG.assets.musicVolume)
        end
    end
end

addEvent("loginPanel:show", true)
addEventHandler("loginPanel:show", root, function(message)
    showPanel(message)
end)

addEvent("loginPanel:hide", true)
addEventHandler("loginPanel:hide", root, function(message)
    if message and message ~= "" then
        ui.statusText = message
    end
    destroyPanel()
    destroyAssets()
end)

addEvent("loginPanel:message", true)
addEventHandler("loginPanel:message", root, function(message)
    if message then
        ui.statusText = message
    end
end)

addEvent("loginPanel:loginResponse", true)
addEventHandler("loginPanel:loginResponse", root, function(success, message)
    onLoginResponse(success, message)
end)

addEventHandler("onClientResourceStop", resourceRoot, function()
    destroyPanel()
    destroyAssets()
end)

addEventHandler("onClientResourceStart", resourceRoot, function()
    triggerServerEvent("loginPanel:requestState", localPlayer)
end)

