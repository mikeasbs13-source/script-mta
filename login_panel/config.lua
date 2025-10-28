--[[
    Configuration file for the login panel resource.
    Adjust the values below to customize the appearance and behavior
    of the panel without touching the core scripts.
]]

LOGIN_PANEL_CONFIG = {
    assets = {
        background = "assets/background.png", -- Path to the background image displayed on the panel
        logo = "assets/logo.png",               -- Optional logo rendered above the login form (leave blank to hide)
        music = "assets/music.mp3",            -- Path to the looping background music (set to false to disable)
    },

    ui = {
        accentColor = { 70, 130, 180 },         -- RGB color for buttons and highlights
        accentHoverColor = { 90, 150, 200 },    -- RGB color when hovering a button
        backgroundTint = { 0, 0, 0, 180 },      -- RGBA tint overlayed above the background image
        windowWidth = 420,
        windowHeight = 360,
        title = "Bem-vindo ao Servidor",
        subtitle = "Faça login para continuar",
    },

    messages = {
        missingCredentials = "Por favor, informe usuário e senha.",
        loginInProgress = "Processando login...",
        loginSuccess = "Login efetuado com sucesso!",
        loginFailed = "Usuário ou senha incorretos.",
        alreadyLogged = "Você já está autenticado.",
    },

    hudComponents = {
        "ammo", "armour", "breath", "clock", "health", "money", "radar", "vehicle_name", "area_name", "weapon"
    },

    controls = {
        disableWhilePanelVisible = true,         -- Set to false to keep player controls enabled while the panel is open
    },

    security = {
        disallowCommandsUntilLogin = true,       -- When true, prevents players from using commands before logging in
    }
}

return LOGIN_PANEL_CONFIG
