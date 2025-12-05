-- ========================================
-- CLIENT PLAYER FUNCTIONS
-- ========================================

local isFrozen = false

RegisterNetEvent('adminpanel:teleport')
AddEventHandler('adminpanel:teleport', function(coords)
    local ped = PlayerPedId()
    SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, false)
    TriggerEvent('adminpanel:notify', 'Teleportiert!', 'success')
end)

RegisterNetEvent('adminpanel:freeze')
AddEventHandler('adminpanel:freeze', function()
    isFrozen = not isFrozen
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, isFrozen)
    if isFrozen then
        TriggerEvent('adminpanel:notify', 'Du wurdest eingefroren!', 'warning')
    else
        TriggerEvent('adminpanel:notify', 'Du wurdest aufgetaut!', 'success')
    end
end)

RegisterNetEvent('adminpanel:heal')
AddEventHandler('adminpanel:heal', function()
    local ped = PlayerPedId()
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    SetPedArmour(ped, 100)
    ClearPedBloodDamage(ped)
    ResetPedVisibleDamage(ped)
    TriggerEvent('adminpanel:notify', 'Du wurdest geheilt!', 'success')
end)

RegisterNetEvent('adminpanel:revive')
AddEventHandler('adminpanel:revive', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, GetEntityHeading(ped), true, false)
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    ClearPedTasksImmediately(ped)
    TriggerEvent('adminpanel:notify', 'Du wurdest wiederbelebt!', 'success')
end)
