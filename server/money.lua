-- ========================================
-- MONEY MANAGEMENT (V2)
-- ========================================

RegisterServerEvent('adminpanel:giveMoney')
AddEventHandler('adminpanel:giveMoney', function(targetId, moneyType, amount)
    local source = source
    if not HasPermission(source, 'money') then
        TriggerClientEvent('adminpanel:notify', source, 'Keine Berechtigung!', 'error')
        return
    end
    local targetName = GetPlayerName(targetId)
    if not targetName then
        TriggerClientEvent('adminpanel:notify', source, 'Spieler nicht gefunden!', 'error')
        return
    end
    TriggerClientEvent('adminpanel:notify', source, string.format('$%d %s zu %s hinzugefügt (Standalone Mode)', amount, moneyType, targetName), 'success')
    LogAction(source, 'money', string.format('Gab %s $%d %s', targetName, amount, moneyType))
end)

RegisterServerEvent('adminpanel:removeMoney')
AddEventHandler('adminpanel:removeMoney', function(targetId, moneyType, amount)
    local source = source
    if not HasPermission(source, 'money') then
        TriggerClientEvent('adminpanel:notify', source, 'Keine Berechtigung!', 'error')
        return
    end
    local targetName = GetPlayerName(targetId)
    if not targetName then
        TriggerClientEvent('adminpanel:notify', source, 'Spieler nicht gefunden!', 'error')
        return
    end
    TriggerClientEvent('adminpanel:notify', source, string.format('$%d %s von %s entfernt (Standalone Mode)', amount, moneyType, targetName), 'success')
    LogAction(source, 'money', string.format('Entfernte %s $%d %s', targetName, amount, moneyType))
end)
