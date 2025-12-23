local ESX = exports["es_extended"]:getSharedObject()

ESX.RegisterServerCallback('esx_vehiclelock:getPlayerVehicles', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll('SELECT plate FROM owned_vehicles WHERE owner = @owner', {
        ['@owner'] = xPlayer.identifier
    }, function(vehicles)
        cb(vehicles)
    end)
end)

ESX.RegisterServerCallback('esx_vehiclelock:myKeys', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.fetchAll('SELECT plate FROM vehicle_keys WHERE owner = @owner', {
        ['@owner'] = xPlayer.identifier
    }, function(keys)
        cb(keys)
    end)
end)

RegisterServerEvent('esx_vehiclelock:copyKey')
AddEventHandler('esx_vehiclelock:copyKey', function(plate)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.execute('INSERT INTO vehicle_keys (owner, plate) VALUES (@owner, @plate)', {
        ['@owner'] = xPlayer.identifier,
        ['@plate'] = plate
    }, function(rows)
        if rows > 0 then
            TriggerClientEvent('esx:showNotification', xPlayer.source, "~g~Klucz został dorobiony.")
        end
    end)
end)