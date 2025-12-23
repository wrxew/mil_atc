Config = {}

-- ===============================
-- RADAR ATC CONFIG
-- ===============================

-- Permitir abrir radar por comando
Config.EnableCommand = true
Config.CommandName = "radaratc"

-- Aviones autorizados para usar radar en vuelo
Config.AuthorizedAircrafts = {
    ["mrstreamer"] = true,          -- AWACS (addon)
    ["shaw"] = true,
    ["miljetspy"] = true,
    ["titan2c"]= true,
    ["lazer2"] = true,
}

-- Mensaje si no está autorizado
Config.NotAuthorizedMessage = "No estás en una aeronave autorizada para usar el radar ATC."

Config.ATCMessage = {
    Command = "atcmsg",
    NotificationIcon = "CHAR_PEGASUS_DELIVERY",
    SenderName = "CONTROL AÉREO",
    Subject = "ATC"
}

Config.AddonVehicleNames = {
    ["shaw"] = "Nimbus EW",
    ["titan2c"] = "Titan EW",
    ["miljetspy"]   = "Miljet Spy",
    ["LAZER2"] = "P996 LAZER BLOCK 40"
}

