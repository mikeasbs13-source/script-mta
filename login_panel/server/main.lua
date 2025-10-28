local CONFIG = LOGIN_PANEL_CONFIG or {}

local function showLoginPanel(player, message)
    if not isElement(player) then
        return
    end

    triggerClientEvent(player, "loginPanel:show", player, message)
    setElementData(player, "loginPanel:isLoggedIn", false)
end

local function hideLoginPanel(player, message)
    if not isElement(player) then
        return
    end

    triggerClientEvent(player, "loginPanel:hide", player, message)
    setElementData(player, "loginPanel:isLoggedIn", true)
end

addEventHandler("onPlayerJoin", root, function()
    fadeCamera(source, true)
    setCameraTarget(source, source)

    showLoginPanel(source, CONFIG.messages and CONFIG.messages.missingCredentials or nil)
end)

addEvent("loginPanel:requestState", true)
addEventHandler("loginPanel:requestState", root, function()
    local player = client or source
    if not isElement(player) then
        return
    end

    if not isGuestAccount(getPlayerAccount(player)) then
        hideLoginPanel(player, CONFIG.messages and CONFIG.messages.loginSuccess or "")
    else
        showLoginPanel(player, CONFIG.messages and CONFIG.messages.missingCredentials or nil)
    end
end)

addEvent("loginPanel:attemptLogin", true)
addEventHandler("loginPanel:attemptLogin", root, function(username, password)
    local player = client or source
    if not isElement(player) then
        return
    end

    if not username or not password or username == "" or password == "" then
        triggerClientEvent(player, "loginPanel:loginResponse", player, false, CONFIG.messages and CONFIG.messages.missingCredentials or "Preencha todos os campos.")
        return
    end

    if not isGuestAccount(getPlayerAccount(player)) then
        triggerClientEvent(player, "loginPanel:loginResponse", player, false, CONFIG.messages and CONFIG.messages.alreadyLogged or "Você já está logado.")
        hideLoginPanel(player)
        return
    end

    local account = getAccount(username, password)
    if not account then
        triggerClientEvent(player, "loginPanel:loginResponse", player, false, CONFIG.messages and CONFIG.messages.loginFailed or "Credenciais inválidas.")
        return
    end

    if logIn(player, account, password) then
        hideLoginPanel(player, CONFIG.messages and CONFIG.messages.loginSuccess or "Login efetuado!")
        triggerClientEvent(player, "loginPanel:loginResponse", player, true, CONFIG.messages and CONFIG.messages.loginSuccess or "Login efetuado!")
    else
        triggerClientEvent(player, "loginPanel:loginResponse", player, false, CONFIG.messages and CONFIG.messages.loginFailed or "Não foi possível autenticar.")
    end
end)

addEventHandler("onPlayerLogout", root, function(previousAccount)
    if isGuestAccount(previousAccount) then
        return
    end

    showLoginPanel(source, CONFIG.messages and CONFIG.messages.missingCredentials or nil)
end)

addEventHandler("onPlayerCommand", root, function()
    if not CONFIG.security or not CONFIG.security.disallowCommandsUntilLogin then
        return
    end

    if isGuestAccount(getPlayerAccount(source)) then
        cancelEvent()
        outputChatBox("Você precisa estar logado para usar comandos.", source, 255, 80, 80)
    end
end)

addEventHandler("onPlayerChat", root, function()
    if isGuestAccount(getPlayerAccount(source)) then
        cancelEvent()
    end
end)

addEventHandler("onResourceStop", resourceRoot, function()
    for _, player in ipairs(getElementsByType("player")) do
        showChat(player, true)
        showCursor(player, false)
        if CONFIG.controls and CONFIG.controls.disableWhilePanelVisible then
            toggleAllControls(player, true, true, true)
        end
    end
end)

