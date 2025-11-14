-- Weapon label mappings for ps-dispatch
-- Provides a lookup table from weapon hash -> display label used by dispatch

local WeaponLabels = {
    -- GGC Custom Weapons -- Lethals
    [GetHashKey("WEAPON_BEANBAG")] = "Bean Bag",
    -- GGC Custom Weapons -- Hand Guns
    [GetHashKey("WEAPON_GLOCK17")] = "CLASS 1: Glock-17",
    [GetHashKey("WEAPON_GLOCK18C")] = "CLASS 2: Glock-18 Custom",
    [GetHashKey("WEAPON_GLOCK22")] = "CLASS 1: Glock-22",
    [GetHashKey("WEAPON_DEAGLE")] = "CLASS 2: Desert Eagle",
    [GetHashKey("WEAPON_FNX45")] = "CLASS 1: FN FNX-45",
    [GetHashKey("WEAPON_M1911")] = "CLASS 1: M1911",
    [GetHashKey("WEAPON_GLOCK20")] = "CLASS 1: Glock-20",
    [GetHashKey("WEAPON_GLOCK19GEN4")] = "CLASS 1: Glock-19 Gen 4",
    [GetHashKey("WEAPON_BROWNING")] = "CLASS 1: Browning",
    -- GGC Custom Weapons -- SMGs
    [GetHashKey("WEAPON_PMXFM")] = "CLASS 2: Beretta PMX",
    [GetHashKey("WEAPON_MAC10")] = "CLASS 2: MAC-10",
    -- GGC Custom Weapons -- Rifles
    [GetHashKey("WEAPON_MK47FM")] = "CLASS 3: MK47 Mutant",
    [GetHashKey("WEAPON_M6IC")] = "CLASS 3: LWRC M6IC",
    [GetHashKey("WEAPON_SCARSC")] = "CLASS 3: Scar SC",
    [GetHashKey("WEAPON_M4")] = "CLASS 3: M4A1 Carbine",
    [GetHashKey("WEAPON_AK47")] = "CLASS 3: AK-47",
    [GetHashKey("WEAPON_AK74")] = "CLASS 3: AK-74",
    [GetHashKey("WEAPON_AKS74")] = "CLASS 3: AKS-74",
    [GetHashKey("WEAPON_GROZA")] = "CLASS 3: OTs-14 Groza",
}

-- Accessor function other client scripts can call. This creates a global function named
-- GetPSDispatchWeaponLabel(hash) which returns a label or nil if unknown.
-- Avoids modifying other scripts directly — they can call the global to lookup labels.
_G.GetPSDispatchWeaponLabel = function(hash)
    return WeaponLabels[hash]
end

-- Optionally, expose the whole table locally for this resource
local function GetAllWeaponLabels()
    return WeaponLabels
end

-- Example usage (commented):
-- local label = GetPSDispatchWeaponLabel(GetHashKey("WEAPON_GLOCK17"))
-- print("Label:", label)

return {
    GetPSDispatchWeaponLabel = _G.GetPSDispatchWeaponLabel,
    GetAllWeaponLabels = GetAllWeaponLabels,
}
