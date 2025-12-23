print("vehnames")
print(GetDisplayNameFromVehicleModel(GetEntityModel(veh)))


local RegisteredVehicles = {}

function RegisterAddonVehicleName(modelName, displayName)
    local modelHash = GetHashKey(modelName)

    if RegisteredVehicles[modelHash] then return end

    AddTextEntryByHash(modelHash, displayName)
    RegisteredVehicles[modelHash] = true
end

CreateThread(function()
    for modelName, displayName in pairs(Config.AddonVehicleNames) do
        RegisterAddonVehicleName(modelName, displayName)
    end
end)
