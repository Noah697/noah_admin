-- ========================================
-- SERVER MAIN - Admin Panel V2
-- ========================================

local adminLevels = {}
local bannedPlayers = {}
local playerWarnings = {}

-- Lade Admins aus admins.json
local function LoadAdmins()
    local jsonData = LoadResourceFile(GetCurrentResourceName(), "admins.json")
    if not jsonData then
        print("^1[ADMIN PANEL]^7 admins.json nicht gefunden!")
        return {}
    end
    local ok, data = pcall(function() return json.decode(jsonData) end)
    if not ok then
        print("^1[ADMIN PANEL]^7 Fehler beim Lesen von admins.json!")
        return {}
    end
    return data or {}
end

local adminList = LoadAdmins()

-- Adminlevel ermitteln
function GetAdminLevel(source)
    local identifiers = GetPlayerIdentifiers(source)

    for _, admin in ipairs(adminList) do
        for provider, idData in pairs(admin.providers or {}) do
            for _, id in ipairs(identifiers) do
                if idData.identifier == id then
                    if admin.master or admin.role == "superadmin" then
                        return 3
                    elseif admin.role == "admin" then
                        return 2
                    elseif admin.role == "mod" then
                        return 1
                    end
                end
            end
        end
    end

    -- Fallback: ACE Permissions
    if IsPlayerAceAllowed(source, "adminpanel.superadmin") then return 3 end
    if IsPlayerAceAllowed(source, "adminpanel.admin") then return 2 end
    if IsPlayerAceAllowed(source, "adminpanel.mod") then return 1 end

    return 0
end

-- Prüft, ob Spieler Aktion ausführen darf
function HasPermission(source, action)
    local level = GetAdminLevel(source)
    local required = Config.Permissions[action] or 1
    return level >= required
end

-- Prüft Adminrechte beim Einloggen
RegisterServerEvent('adminpanel:checkPermission')
AddEventHandler('adminpanel:checkPermission', function()
    local source = source
    local level = GetAdminLevel(source)
    if level > 0 then
        adminLevels[source] = level
        TriggerClientEvent('adminpanel:setAdmin', source, true, level)
    else
        TriggerClientEvent('adminpanel:setAdmin', source, false, 0)
    end
end)

-- Spielerliste senden
RegisterServerEvent('adminpanel:getPlayers')
AddEventHandler('adminpanel:getPlayers', function()
    local source = source
    local players = {}
    for _, playerId in ipairs(GetPlayers()) do
        table.insert(players, {
            id = playerId,
            name = GetPlayerName(playerId),
            identifiers = GetPlayerIdentifiers(playerId),
            ping = GetPlayerPing(playerId),
            steamId = GetSteamId(playerId),
            license = GetLicense(playerId)
        })
    end
    TriggerClientEvent('adminpanel:receivePlayerList', source, players)
end)

-- Hilfsfunktionen
function GetSteamId(source)
    for _, v in pairs(GetPlayerIdentifiers(source)) do
        if string.find(v, "steam:") then return v end
    end
    return nil
end

function GetLicense(source)
    for _, v in pairs(GetPlayerIdentifiers(source)) do
        if string.find(v, "license:") then return v end
    end
    return nil
end
