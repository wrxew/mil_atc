print("cl_main")
local RADAR_POS = vector3(-2356.966797, 3251.281494, 101.450768)
local RADAR_DIST = 2.0
local radarOpen = false
local playerCoords = vector3(0.0, 0.0, 0.0)

CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        if #(coords - RADAR_POS) < RADAR_DIST then
            sleep = 0
            DrawText3D(RADAR_POS.x, RADAR_POS.y, RADAR_POS.z + 0.3, "[E] Abrir Radar Aéreo")

            if IsControlJustPressed(0, 38) then -- E
                OpenRadar()
            end
        end

        Wait(sleep)
    end
end)

CreateThread(function()
    while true do
        if radarOpen and IsControlJustPressed(0, 202) then
            CloseRadar()
        end
        Wait(0)
    end
end)

function OpenRadar()
    if radarOpen then return end
    radarOpen = true

    -- NO capturamos foco
    SetNuiFocus(false, false)

    SendNUIMessage({
        action = "openRadar"
    })
end


function CloseRadar()
    radarOpen = false
    SetNuiFocus(false, false)

    SendNUIMessage({
        action = "closeRadar"
    })
end

RegisterNUICallback("close", function()
    CloseRadar()
end)

--RADAR

CreateThread(function()
    while true do
        if radarOpen then
            local aircrafts = {}

            -- JUGADORES
            for _, player in ipairs(GetActivePlayers()) do
                local ped = GetPlayerPed(player)
                if IsPedInAnyPlane(ped) or IsPedInAnyHeli(ped) then
                    local veh = GetVehiclePedIsIn(ped)
                    local coords = GetEntityCoords(veh)

                    table.insert(aircrafts, {
                        x = coords.x,
                        y = coords.y,
                        z = coords.z,
                        type = "player"
                    })
                end
            end

            -- NPCs
            local handle, veh = FindFirstVehicle()
            local success

            repeat
                if IsThisModelAPlane(GetEntityModel(veh)) or IsThisModelAHeli(GetEntityModel(veh)) then
                    local coords = GetEntityCoords(veh)

                    table.insert(aircrafts, {
                        x = coords.x,
                        y = coords.y,
                        z = coords.z,
                        type = "npc"
                    })
                end

                success, veh = FindNextVehicle(handle)
            until not success

            EndFindVehicle(handle)

            SendNUIMessage({
                action = "updateTraffic",
                aircrafts = aircrafts
            })
        end

        Wait(1000) -- actualización 1s
    end
end)

CreateThread(function()
    while true do
        if radarOpen then
            local aircrafts = {}
            local radarOrigin = GetEntityCoords(PlayerPedId())

            -- =========================
            -- JUGADORES
            -- =========================
            for _, player in ipairs(GetActivePlayers()) do
                local ped = GetPlayerPed(player)

                if IsPedInAnyPlane(ped) or IsPedInAnyHeli(ped) then
                    local veh = GetVehiclePedIsIn(ped)
                    local coords = GetEntityCoords(veh)
                    local speed = GetEntitySpeed(veh) * 3.6 -- km/h

                    aircrafts[#aircrafts + 1] = {
                        x = coords.x - radarOrigin.x,
                        y = coords.y - radarOrigin.y,

                        altitude = math.floor(coords.z),
                        speed = math.floor(speed),

                        plate = GetVehicleNumberPlateText(veh),
                        name = GetLabelText(GetDisplayNameFromVehicleModel(GetEntityModel(veh))),
                        --VECTOR DE VUELO
                        --heading = GetEntityHeading(ped),
                       --speed = math.floor(GetEntitySpeed(veh) * 3.6)
                    }
                end
            end

            -- =========================
            -- NPCs
            -- =========================
            local handle, veh = FindFirstVehicle()
            local success = true

            while success do
                if DoesEntityExist(veh) then
                    local model = GetEntityModel(veh)

                    if IsThisModelAPlane(model) or IsThisModelAHeli(model) then
                        local coords = GetEntityCoords(veh)
                        local speed = GetEntitySpeed(veh) * 3.6

                        aircrafts[#aircrafts + 1] = {
                            x = coords.x - radarOrigin.x,
                            y = coords.y - radarOrigin.y,

                            altitude = math.floor(coords.z),
                            speed = math.floor(speed),

                            plate = GetVehicleNumberPlateText(veh),
                            name = GetLabelText(GetDisplayNameFromVehicleModel(model)),
                            --VECTOR DE VUELO
                            --heading = GetEntityHeading(ped),
                           --speed = math.floor(GetEntitySpeed(veh) * 3.6)

                        }
                    end
                end

                success, veh = FindNextVehicle(handle)
            end

            EndFindVehicle(handle)

            SendNUIMessage({
                action = "updateTraffic",
                aircrafts = aircrafts
            })
        end

        Wait(500) 
    end
end)

CreateThread(function()
    Wait(0)
    SendNUIMessage({
        action = "closeRadar"
    })
end)

function OpenRadar()
    if radarOpen then return end

    radarOpen = true

    SetNuiFocus(false, false)

    SendNUIMessage({
        action = "openRadar"
    })
end


local function IsInAuthorizedAircraft()
    local ped = PlayerPedId()

    if not IsPedInAnyPlane(ped) then
        return false
    end

    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 then return false end

    local model = GetEntityModel(veh)
    local modelName = GetDisplayNameFromVehicleModel(model)

    return Config.AuthorizedAircrafts[modelName] == true
end

if Config.EnableCommand then
    RegisterCommand(Config.CommandName, function()
        if radarOpen then
            CloseRadar()
            return
        end

        if IsInAuthorizedAircraft() then
            OpenRadar()
        else
            TriggerEvent("chat:addMessage", {
                color = {255, 0, 0},
                multiline = false,
                args = {"ATC", Config.NotAuthorizedMessage}
            })
        end
    end, false)
end


SendNUIMessage({
    action = "updateTraffic",
    aircrafts = aircrafts,
    playerPos = {
        x = playerCoords.x,
        y = playerCoords.y
    }
})

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        playerCoords = GetEntityCoords(ped)
        Wait(500) -- suficiente para radar
    end
end)

--SET
RegisterCommand("setplane", function(_, args)
    if #args < 1 then return end

    -- Permitir múltiples matrículas
    local plates = {}

    for _, plate in ipairs(args) do
        table.insert(plates, string.upper(plate))
    end

    SendNUIMessage({
        action = "selectPlanes",
        plates = plates
    })
end, false)

RegisterCommand("clearplane", function()
    SendNUIMessage({
        action = "selectPlanes",
        plates = {}
    })
end, false)
