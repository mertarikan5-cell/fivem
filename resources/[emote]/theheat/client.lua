-- Shooting Style: The Heat for QBCore
local QBCore = exports['qb-core']:GetCoreObject()

local styleActive = false
local effectActive = false
local shootingHandled = false

-- Attempts to clear/nulify stress from various common stress resources/events
local function TryClearStress()
    -- Try common qb-stress export
    local ok, _ = pcall(function()
        if exports and exports['qb-stress'] and exports['qb-stress'].SetStress then
            exports['qb-stress']:SetStress(0)
        end
    end)
    -- Try other common events (safe pcall)
    pcall(function() TriggerEvent('hud:client:RelieveStress', 0) end)
    pcall(function() TriggerEvent('stress:client:Set', 0) end)
    pcall(function() TriggerEvent('esx_status:set', 'stress', 0) end)
    -- Try other qb-stress variants
    pcall(function()
        if exports and exports['qb-stress'] and exports['qb-stress'].RemoveStress then
            exports['qb-stress']:RemoveStress(100000)
        end
    end)
end

function StopHeatEffects()
    StopScreenEffect('Rampage')
    ClearTimecycleModifier()
    ShakeGameplayCam('ROAD_VIBRATION_SHAKE', 0.0)
    effectActive = false
end

function ToggleTheHeat()
    styleActive = not styleActive
    local ped = PlayerPedId()
    if styleActive then
        QBCore.Functions.Notify('The Heat shooting style activated!', 'success')
        RequestAnimSet('move_m@gangster@var_i')
        while not HasAnimSetLoaded('move_m@gangster@var_i') do Wait(10) end
        SetPedMovementClipset(ped, 'move_m@gangster@var_i', 0.2)
        SetWeaponAnimationOverride(ped, 'Gang1H')
        -- För automatvapen och gevär, försök använda annan anim om tillgänglig
        local weapon = GetSelectedPedWeapon(ped)
        if IsPedArmed(ped, 4) then -- gevär/automat
            SetWeaponAnimationOverride(ped, 'Gang2H')
        end
    else
        QBCore.Functions.Notify('The Heat shooting style deactivated.', 'error')
        ResetPedMovementClipset(ped, 0.2)
        SetWeaponAnimationOverride(ped, 'Default')
        StopHeatEffects()
    end
end

RegisterCommand('theheat', function()
    ToggleTheHeat()
end)

RegisterKeyMapping('theheat', 'Toggle The Heat shooting style', 'keyboard', 'F5')

-- Main loop for recoil and screen shake
local lastShotTime = 0

CreateThread(function()
    local stressTimer = 0
    while true do
        Wait(0)
        local ped = PlayerPedId()

        -- Periodically try to clear stress while styleActive
        if styleActive then
            local now = GetGameTimer()
            if now - stressTimer > 1000 then
                stressTimer = now
                TryClearStress()
            end
        end

        -- Check weapon (support all weapons by excluding unarmed)
        local weapon = GetSelectedPedWeapon(ped)
        local hasWeaponEquipped = weapon ~= nil and weapon ~= 0 and weapon ~= GetHashKey('weapon_unarmed')

        if styleActive and hasWeaponEquipped then
            -- Use control just pressed so effects trigger once per press
            if IsControlJustPressed(0, 24) then -- INPUT_ATTACK
                if not shootingHandled then
                    shootingHandled = true
                    local now = GetGameTimer()
                    if now - lastShotTime > 200 then
                        lastShotTime = now
                        -- Mildare vibration
                        ShakeGameplayCam('ROAD_VIBRATION_SHAKE', 0.18)
                        -- Skärm-effekt
                        StartScreenEffect('Rampage', 100, false)
                        -- Färgskiftning
                        SetTimecycleModifier('rply_vignette_neg')
                        SetTimecycleModifierStrength(0.13)
                        -- Mild kamerarotation
                        local cam = GetGameplayCamRelativePitch()
                        SetGameplayCamRelativePitch(cam + 0.7 + math.random() * 0.3, 0.3)
                        -- Ljud
                        PlaySoundFrontend(-1, 'FocusIn', 'HintCamSounds', true)
                        effectActive = true
                    end
                end
            end

            -- Reset handling when attack control released so next press works
            if IsControlJustReleased(0, 24) then
                shootingHandled = false
                if effectActive then
                    StopHeatEffects()
                end
            end
        else
            if effectActive then
                StopHeatEffects()
            end
            shootingHandled = false
        end
    end
end)

-- Optional: Add QBCore item or menu integration here if needed
