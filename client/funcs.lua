print("funcs")
function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())

    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)

        local factor = (string.len(text)) / 370
        DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 80)
    end
end

CreateThread(function()
    while true do
        if radarOpen then
            -- Flecha ARRIBA
            if IsControlJustPressed(0, 172) then
                SendNUIMessage({ action = "zoomIn" })
            end

            -- Flecha ABAJO
            if IsControlJustPressed(0, 173) then
                SendNUIMessage({ action = "zoomOut" })
            end
        end
        Wait(0)
    end
end)

CreateThread(function()
    while true do
        local ped = PlayerPedId()

        if IsPedInAnyPlane(ped) then
            local veh = GetVehiclePedIsIn(ped, false)
            local plate = GetVehicleNumberPlateText(veh)

            if plate and plate ~= "" then
                TriggerServerEvent("mil_atc:registerAircraft", plate)
            end
        end

        Wait(5000)
    end
end)

RegisterNetEvent("mil_atc:receiveMessage", function(msg)
    ATC_Message(
        Config.ATCMessage.NotificationIcon,
        Config.ATCMessage.SenderName,
        Config.ATCMessage.Subject,
        msg,
        true
    )
end)

function ATC_Message(NotiPic, SenderName, Subject, MessageText, PlaySound)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(MessageText)
    SetNotificationBackgroundColor(140)
    SetNotificationMessage(
        NotiPic,
        NotiPic,
        true,
        4,
        SenderName,
        Subject,
        MessageText
    )
    DrawNotification(false, true)

    if PlaySound then
        PlaySoundFrontend(
            GetSoundId(),
            "Text_Arrive_Tone",
            "Phone_SoundSet_Default",
            true
        )
    end
end


local function GetWeatherName(hash)
    local map = {
        [GetHashKey("CLEAR")] = "CLEAR",
        [GetHashKey("EXTRASUNNY")] = "EXTRA SUNNY",
        [GetHashKey("CLOUDS")] = "CLOUDS",
        [GetHashKey("OVERCAST")] = "OVERCAST",
        [GetHashKey("RAIN")] = "RAIN",
        [GetHashKey("THUNDER")] = "THUNDER",
        [GetHashKey("SMOG")] = "SMOG",
        [GetHashKey("FOGGY")] = "FOG"
    }

    return map[hash] or "DESCONOCIDO"
end

CreateThread(function()
    while true do
        local hours = GetClockHours()
        local minutes = GetClockMinutes()

        local weatherHash = GetPrevWeatherTypeHashName()
        local weather = GetWeatherName(weatherHash)

        SendNUIMessage({
            action = "updateATCStatus",
            weather = weather,
            time = string.format("%02d:%02d", hours, minutes),
            wind = math.random(19, 20) .. " KM/H", -- GTA no expone viento real
            visibility = weather == "NIEBLA" and "BAJA" or "ALTA"
        })

        Wait(0)
    end
end)

