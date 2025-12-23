local ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent('esx_vehiclelock:toggleLock')
AddEventHandler('esx_vehiclelock:toggleLock', function(vehiclePlate)
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local vehicle = ESX.Game.GetClosestVehicle(coords)
    local distance = #(coords - GetEntityCoords(vehicle))

    if vehicle ~= 0 and distance < 10.0 then
        local plate = ESX.Math.Trim(GetVehicleNumberPlateText(vehicle))

        if plate == vehiclePlate then
            local lockStatus = GetVehicleDoorLockStatus(vehicle)
            if lockStatus == 1 then
                SetVehicleDoorsLocked(vehicle, 2)
                ESX.ShowNotification("~r~Pojazd zamknięty.")
            else
                SetVehicleDoorsLocked(vehicle, 1)
                ESX.ShowNotification("~g~Pojazd otwarty.")
            end

            PlayLockAnimation(playerPed)
            FlashVehicleLights(vehicle)
        else
            ESX.ShowNotification("~r~To nie twoje auto.")
        end
    end
end)

function PlayLockAnimation(ped)
    local animDict = "anim@mp_player_intmenu@key_fob@"
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do Citizen.Wait(0) end
    TaskPlayAnim(ped, animDict, "fob_click", 8.0, 8.0, -1, 48, 0, false, false, false)
    Citizen.Wait(500)
    ClearPedTasks(ped)
end

function FlashVehicleLights(vehicle)
    SetVehicleLights(vehicle, 2)
    Citizen.Wait(150)
    SetVehicleLights(vehicle, 0)
    Citizen.Wait(150)
    SetVehicleLights(vehicle, 2)
    Citizen.Wait(150)
    SetVehicleLights(vehicle, 0)
end

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)

        if IsControlJustPressed(1, 303) then
            ESX.TriggerServerCallback('esx_vehiclelock:myKeys', function(keys)
                local vehicle = ESX.Game.GetClosestVehicle(coords)
                if vehicle ~= 0 then
                    local plate = ESX.Math.Trim(GetVehicleNumberPlateText(vehicle))
                    local hasKey = false
                    for i=1, #keys, 1 do
                        if keys[i].plate == plate then hasKey = true break end
                    end
                    if hasKey then
                        TriggerEvent('esx_vehiclelock:toggleLock', plate)
                    else
                        ESX.ShowNotification("~r~Nie masz kluczy do tego auta.")
                    end
                end
            end)
        end

        local locksmithCoords = vector3(410.0, 320.0, 103.0)
        local dist = #(coords - locksmithCoords)
        if dist < 10.0 then
            sleep = 0
            DrawMarker(2, locksmithCoords, 0,0,0,0,0,0, 0.3, 0.3, 0.2, 0, 157, 0, 100, false, true, 2, nil, nil, false)
            if dist < 2.0 then
                ESX.ShowHelpNotification("Naciśnij ~INPUT_CONTEXT~ aby dorobić klucz.")
                if IsControlJustPressed(1, 38) then
                    OpenKeyCopyMenu()
                end
            end
        end
        Citizen.Wait(sleep)
    end
end)

function OpenKeyCopyMenu()
    ESX.TriggerServerCallback('esx_vehiclelock:getPlayerVehicles', function(vehicles)
        local elements = {}
        for _, v in ipairs(vehicles) do
            table.insert(elements, { label = v.plate, value = v.plate })
        end
        ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'key_menu', {
            title = "Serrurier",
            align = 'center',
            elements = elements
        }, function(data, menu)
            TriggerServerEvent('esx_vehiclelock:copyKey', data.current.value)
            menu.close()
        end, function(data, menu)
            menu.close()
        end)
    end)
end