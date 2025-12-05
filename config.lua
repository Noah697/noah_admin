-- Noah Admin Panel V2 Configuration
Config = {}

Config.PanelName = "Noah Admin Panel V2"
Config.DiscordWebhook = ""
Config.DefaultKeybind = "F10"
Config.EnableLogs = true

Config.Colors = {
    primary = "#3b82f6",
    secondary = "#8b5cf6",
    success = "#10b981",
    danger = "#ef4444",
    warning = "#f59e0b"
}

Config.Permissions = {
    kick = 1,
    ban = 2,
    warn = 1,
    teleport = 1,
    vehicle = 2,
    weapon = 2,
    money = 3,
    noclip = 2,
    spectate = 1,
    revive = 1,
    serverTools = 3
}

Config.LogActions = {
    kick = true,
    ban = true,
    warn = true,
    teleport = true,
    vehicle = true,
    weapon = true,
    money = true,
    noclip = true
}

Config.UI = {
    refreshRate = 5000
}
