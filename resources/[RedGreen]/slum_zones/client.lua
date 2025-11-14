local QBCore = exports['qb-core']:GetCoreObject()

-- === CONFIG ===
local redzones = {
    {coords = vector3(94.65, -1931.13, 20.8), radius = 150.0, name = "Redzone Grove"},
    {coords = vector3(-58.22, -1802.12, 27.37), radius = 150.0, name = "Redzone Strawberry"},
}

local greenzones = {
    {coords = vector3(-268.5, -957.1, 31.2), radius = 100.0, name = "Greenzone PDM"},
    {coords = vector3(441.1, -982.0, 30.7), radius = 80.0, name = "Greenzone MRPD"},
}

local function isInZone(zones, coords)
    for _, zone in pairs(zones) do
        if #(coords - zone.coords) < zone.radius then
            return true, zone
        end
    end
    return false, nil
end

-- === BLIPS ===
Citizen.CreateThread(function()
    for _, zone in pairs(redzones) do
        local blip = AddBlipForRadius(zone.coords.x, zone.coords.y, zone.coords.z, zone.radius)
        SetBlipColour(blip, 1)
        SetBlipAlpha(blip, 100)
        local mainBlip = AddBlipForCoord(zone.coords.x, zone.coords.y, zone.coords.z)
        SetBlipSprite(mainBlip, 161)
        SetBlipColour(mainBlip, 1)
        SetBlipScale(mainBlip, 0.8)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(zone.name)
        EndTextCommandSetBlipName(mainBlip)
    end

    for _, zone in pairs(greenzones) do
        local blip = AddBlipForRadius(zone.coords.x, zone.coords.y, zone.coords.z, zone.radius)
        SetBlipColour(blip, 2)
        SetBlipAlpha(blip, 100)
        local mainBlip = AddBlipForCoord(zone.coords.x, zone.coords.y, zone.coords.z)
        SetBlipSprite(mainBlip, 280)
        SetBlipColour(mainBlip, 2)
        SetBlipScale(mainBlip, 0.8)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(zone.name)
        EndTextCommandSetBlipName(mainBlip)
    end
end)

-- === GREENZONE SKYDD ===
Citizen.CreateThread(function()
    local wasInGreen = false
    while true do
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local inGreen = isInZone(greenzones, coords)

        if inGreen and not wasInGreen then
            QBCore.Functions.Notify("Du gick in i en Greenzone", "success")
            wasInGreen = true
        elseif not inGreen and wasInGreen then
            QBCore.Functions.Notify("Du lämnade Greenzone", "primary")
            wasInGreen = false
        end

        if inGreen then
            SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
            DisablePlayerFiring(ped, true)
            SetEntityInvincible(ped, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
        else
            SetEntityInvincible(ped, false)
        end

        Wait(0)
    end
end)

-- === REDZONE RESPAWN + NOTIS ===
Citizen.CreateThread(function()
    local wasInRed = false
    local wasDeadInRedzone = false

    while true do
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local inRed, zone = isInZone(redzones, coords)

        if inRed and not wasInRed then
            QBCore.Functions.Notify("Du gick in i Kriget", "error")
            wasInRed = true
        elseif not inRed and wasInRed then
            QBCore.Functions.Notify("Du lämnade Kriget", "primary")
            wasInRed = false
        end

        if inRed then
            if IsEntityDead(ped) and not wasDeadInRedzone then
                wasDeadInRedzone = true
                Wait(3000)
                local newCoords = zone.coords + vector3(math.random(-20,20), math.random(-20,20), 0)
                NetworkResurrectLocalPlayer(newCoords.x, newCoords.y, newCoords.z, 0.0, true, false)
                ClearPedTasksImmediately(ped)
                SetEntityHealth(ped, 200)
                TriggerEvent('hospital:client:Revive')
                QBCore.Functions.Notify("Du dog i kriget du återupplivas snart!", "error")
            end
        else
            wasDeadInRedzone = false
        end

        Wait(500)
    end
end)

-- === MARKERS ===
Citizen.CreateThread(function()
    while true do
        local coords = GetEntityCoords(PlayerPedId())
        for _, rz in pairs(redzones) do
            DrawMarker(1, rz.coords.x, rz.coords.y, rz.coords.z - 1.0, 0,0,0, 0,0,0, rz.radius*2.0, rz.radius*2.0, 1.0, 255,0,0,70, false, false, 2, nil, nil, false)
        end
        for _, gz in pairs(greenzones) do
            DrawMarker(1, gz.coords.x, gz.coords.y, gz.coords.z - 1.0, 0,0,0, 0,0,0, gz.radius*2.0, gz.radius*2.0, 1.0, 0,255,0,50, false, false, 2, nil, nil, false)
        end
        Wait(0)
    end
end)
