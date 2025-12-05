-- ========================================
-- NATIVE KEYBIND SYSTEM
-- Spieler können Keybind in ESC > Einstellungen > Tastenbelegung > FiveM setzen
-- ========================================

RegisterCommand('adminpanel', function()
    -- Der Keybind ruft die lokale Toggle-Funktion auf; die Server-Prüfung findet dort statt oder beim initialen Check
    ExecuteCommand('adminpanel_toggle')
end, false)

-- Registriere Keybind in FiveM Settings
-- Key mapping is registered in client/main.lua to avoid duplicates

-- Server-side permission check is handled by the server. The client simply triggers the event.

-- Client empfängt Signal zum Öffnen
RegisterNetEvent('adminpanel:openPanel')
AddEventHandler('adminpanel:openPanel', function()
    -- Trigger die ToggleAdminPanel Funktion
    ExecuteCommand('adminpanel_toggle')
end)
