-- ========================================
-- LOGGING SYSTEM (V2)
-- ========================================

local logFile = "logs/admin_actions.txt"
local logBuffer = {}

function LogAction(source, action, details)
    if not Config.EnableLogs then return end
    if not Config.LogActions[action] then return end
    local adminName = GetPlayerName(source)
    local timestamp = os.date("%Y-%m-%d %H:%M:%S")
    local identifiers = GetPlayerIdentifiers(source)
    local steamId = GetSteamId(source) or "Unknown"
    local logEntry = string.format("[%s] %s (%s) - %s: %s", timestamp, adminName, steamId, action:upper(), details)
    print("^3[" .. Config.PanelName .. "]^7 " .. logEntry)
    table.insert(logBuffer, logEntry)
end
