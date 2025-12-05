-- ========================================
-- CLIENT MAIN - Admin Panel V2
-- ========================================

local isOpen = false
local isAdmin = false
local currentKeybind = Config.DefaultKeybind
local noclipEnabled = false
local spectateMode = false
local targetPlayer = nil

-- Prüfe Adminrechte beim Start
Citizen.CreateThread(function()
    TriggerServerEvent('adminpanel:checkPermission')
    local savedKeybind = GetResourceKvpString('adminpanel_keybind')
    if savedKeybind then currentKeybind = savedKeybind end
end)

-- Adminrechte vom Server erhalten
RegisterNetEvent('adminpanel:setAdmin')
AddEventHandler('adminpanel:setAdmin', function(admin, level)
    isAdmin = admin
    if admin then
        print("^2[" .. Config.PanelName .. "]^7 Admin Zugriff gewährt (Level: " .. level .. ")")
    end
end)

-- Toggle Command + Keybind
RegisterCommand('adminpanel_toggle', function()
    if isAdmin then
        ToggleAdminPanel()
    else
        TriggerEvent('chat:addMessage', {color={255,0,0}, args={"["..Config.PanelName.."]","Keine Berechtigung!"}})
    end
end, false)

RegisterKeyMapping('adminpanel_toggle', 'Admin Panel öffnen/schließen', 'keyboard', Config.DefaultKeybind or 'F10')

-- Panel öffnen/schließen
function ToggleAdminPanel()
    isOpen = not isOpen
    SetNuiFocus(isOpen, isOpen)
    SendNUIMessage({
        type="toggle",
        open=isOpen,
        config={
            panelName = Config.PanelName,
            colors = Config.Colors,
            keybind = currentKeybind
        }
    })
    if isOpen then RefreshPlayerList() end
end

-- Spielerliste vom Server anfordern
function RefreshPlayerList()
    TriggerServerEvent('adminpanel:getPlayers')
end

RegisterNetEvent('adminpanel:receivePlayerList')
AddEventHandler('adminpanel:receivePlayerList', function(players)
    SendNUIMessage({type="updatePlayers", players=players})
end)

-- NUI Callbacks
RegisterNUICallback('close', function(data, cb)
    ToggleAdminPanel()
    cb('ok')
end)

local function SendServerEventSafe(event, ...)
    local args = {...}
    Citizen.CreateThread(function()
        TriggerServerEvent(event, table.unpack(args))
    end)
end

RegisterNUICallback('kickPlayer', function(data, cb)
    SendServerEventSafe('adminpanel:kickPlayer', data.id, data.reason)
    cb('ok')
end)

RegisterNUICallback('banPlayer', function(data, cb)
    SendServerEventSafe('adminpanel:banPlayer', data.id, data.duration, data.reason)
    cb('ok')
end)

RegisterNUICallback('warnPlayer', function(data, cb)
    SendServerEventSafe('adminpanel:warnPlayer', data.id, data.reason)
    cb('ok')
end)

RegisterNUICallback('bringPlayer', function(data, cb)
    SendServerEventSafe('adminpanel:bringPlayer', data.id)
    cb('ok')
end)

RegisterNUICallback('freezePlayer', function(data, cb)
    SendServerEventSafe('adminpanel:freezePlayer', data.id)
    cb('ok')
end)

RegisterNUICallback('healPlayer', function(data, cb)
    SendServerEventSafe('adminpanel:healPlayer', data.id)
    cb('ok')
end)

RegisterNUICallback('revivePlayer', function(data, cb)
    SendServerEventSafe('adminpanel:revivePlayer', data.id)
    cb('ok')
end)

RegisterNUICallback('teleportToPlayer', function(data, cb)
    local targetPed = GetPlayerPed(GetPlayerFromServerId(data.id))
    if targetPed then
        local coords = GetEntityCoords(targetPed)
        SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z, false, false, false, false)
        TriggerEvent('chat:addMessage', {color={59,130,246}, args={"["..Config.PanelName.."]","Zu Spieler teleportiert"}})
    end
    cb('ok')
end)

-- Notify Event
RegisterNetEvent('adminpanel:notify')
AddEventHandler('adminpanel:notify', function(message, type)
    SendNUIMessage({type="notification", message=message, notifType=type or "info"})
end)
