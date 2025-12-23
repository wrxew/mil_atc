print("Server Side Working")

--TRAFFIC

RegisterNetEvent("mil_atc:requestTraffic", function()
    local src = source
    local aircrafts = {}

    -- Jugadores
    for _, player in ipairs(GetPlayers()) do
        local ped = GetPlayerPed(player)
        if ped ~= 0 then
            local veh = GetVehiclePedIsIn(ped, false)
            if veh ~= 0 and IsThisModelAPlane(GetEntityModel(veh)) or IsThisModelAHeli(GetEntityModel(veh)) then
                local coords = GetEntityCoords(veh)
                aircrafts[#aircrafts + 1] = {
                    type = "player",
                    x = coords.x,
                    y = coords.y,
                    z = coords.z
                }
            end
        end
    end

    -- NPCs
    for _, veh in ipairs(GetAllVehicles()) do
        if IsThisModelAPlane(GetEntityModel(veh)) or IsThisModelAHeli(GetEntityModel(veh)) then
            local coords = GetEntityCoords(veh)
            aircrafts[#aircrafts + 1] = {
                type = "npc",
                x = coords.x,
                y = coords.y,
                z = coords.z
            }
        end
    end

    TriggerClientEvent("mil_atc:updateTraffic", src, aircrafts)
end)

local AircraftRegistry = {}

-- Registrar matrícula
RegisterNetEvent("mil_atc:registerAircraft", function(plate)
    local src = source
    if not plate or plate == "" then return end

    AircraftRegistry[plate] = src
end)

-- Limpiar al salir
AddEventHandler("playerDropped", function()
    local src = source
    for plate, owner in pairs(AircraftRegistry) do
        if owner == src then
            AircraftRegistry[plate] = nil
        end
    end
end)

-- Comando ATC
RegisterCommand(Config.ATCMessage.Command, function(source, args)
    if #args < 2 then
        TriggerClientEvent("chat:addMessage", source, {
            color = {255,0,0},
            args = {"ATC", "Uso: /atcmsg [MATRICULA] [MENSAJE]"}
        })
        return
    end

    local plate = args[1]
    table.remove(args, 1)
    local msg = table.concat(args, " ")

    local target = AircraftRegistry[plate]

    if not target then
        TriggerClientEvent("chat:addMessage", source, {
            color = {255,0,0},
            args = {"ATC", "No se encontró ninguna aeronave con esa matrícula."}
        })
        return
    end

    TriggerClientEvent("mil_atc:receiveMessage", target, msg)
end, true)

