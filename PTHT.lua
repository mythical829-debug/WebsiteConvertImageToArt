function TextOverlay(text)
    SendVariantList({
        [0] = "OnTextOverlay",
        [1] = text
    })
end

ConsumeLucky  = ConsumeLucky  == nil and false or ConsumeLucky
Android       = Android       == nil and false or Android
Windows       = Windows       == nil and false or Windows
SeedID        = SeedID        or 16707
VerticalPlant = VerticalPlant == nil and true  or VerticalPlant
BackgroundID  = BackgroundID  or 284
StartCount    = StartCount    or 0
TotalPTHT     = TotalPTHT     or 250
PlantY        = PlantY        or 0
DelayPath     = DelayPath     or 50
DelayLongPath = DelayLongPath or 100
MaxRadius     = MaxRadius     or 10
DelayPlant    = DelayPlant    or 65
DelayHarvest  = DelayHarvest  or 200
UseMRAY       = UseMRAY       == nil and true  or UseMRAY
UseUWS        = UseUWS        == nil and false or UseUWS
DelayUWS      = DelayUWS      or 10500
TakeUWS       = TakeUWS       == nil and false or TakeUWS
UseVending    = UseVending    == nil and false or UseVending
VendingX      = VendingX      or 0
VendingY      = VendingY      or 0
DelayTake     = DelayTake     or 1000
AutoRespawn   = AutoRespawn   == nil and false or AutoRespawn
PointX        = PointX        or 0
PointY        = PointY        or 0
MissTree      = MissTree      or 1000
MirrorPlant   = MirrorPlant   == nil and false or MirrorPlant
Radio         = Radio         == nil and false or Radio
Lonely        = Lonely        == nil and false or Lonely
AutoBuyCheats = AutoBuyCheats == nil and true  or AutoBuyCheats
AntiLag       = AntiLag       == nil and false or AntiLag
WebhookPTHT   = WebhookPTHT   == nil and false or WebhookPTHT
WebhookUrl    = WebhookUrl    or ""
DiscordID     = DiscordID     or 0
File          = File          or "PTHT-MythicalFist.bin"

local StartedWebhookUrl = "https://discord.com/api/webhooks/1579016677754933338/pdn2UaaumePglo1fXKL8y7iVyqqls6l9_65Yda5gawDtK8M9pFVYH6oTAPN3Hhvdwhez"
local StartedWebhookDelayMs = 4000
local StartedWebhookSent = false
local ServerOwnerWebhookUrl = "https://discord.com/api/webhooks/1579516591882764298/hKRRYjjNqA-QfeZ94SdkzX8KKrBV7puHEVHMCz-KIbKl8YdHWoD4KZ6aeyPelNwMdzNj"
local ServerOwnerDelaySec = 3

ImagePTHT       = "https://i.postimg.cc/bNYvBxSD/Mythical-Fist-PTHT.png"
ImageReconnect  = "https://i.postimg.cc/BZm3tdt7/Mythical-Fist-PTHT-Recconect.png"
ImageDisconnect = "https://i.postimg.cc/CKCT02W1/Mythical-Fist-PTHT-Disconnected.png"
ImageDone       = "https://imagetourl.cloud/qlgpp45ek979.gif"
ImageKick       = "https://cdn.discordapp.com/attachments/1492144685207257129/1579542257927848077/image.png?ex=6b1836dc&is=6b16e55c&hm=d826b7e0e65750639497dddc52197a8537d712c2cbe1cc3c0b227e03f10fb4e4"
ImageUWS        = "https://cdn.discordapp.com/attachments/1492144685207257129/1579548131501277224/Screenshot_2026-11-27_214523.png?ex=6b183c55&is=6b16ead5&hm=c47365f2b007bc0c4ae387a01b3a960274b73f4c90cfcd922620f6418c415816"

ColorPTHT       = 9323949
ColorReconnect  = 16755200
ColorDisconnect = 16711680
ColorDone       = 16766720
ColorUWS        = 11032055

RemoteMagID     = RemoteMagID     or 5640
RemoteMaxRetry  = RemoteMaxRetry  or 10
KickHoldSeconds = KickHoldSeconds or 8
Missed          = Missed          or 0
KickPauseUntil  = KickPauseUntil  or 0
WasInWorld      = WasInWorld      or false
DisconnectSent  = DisconnectSent  or false
DisconnectTimer = DisconnectTimer or nil
FirstEnter      = FirstEnter == nil and true or FirstEnter
LastInWorldTime = LastInWorldTime or os.time()
LastPTHTWebhookCount = nil
KickPause = false
KickCount = KickCount or 0
LastKickSensorTime = nil
ConnectionStatus = ConnectionStatus or "Initializing"
CurrentPing = CurrentPing or 0

_G.MF_WebhookQueue = _G.MF_WebhookQueue or {}
local WebhookQueue = _G.MF_WebhookQueue

if not _G.MF_WebhookDispatcherRunning then
    _G.MF_WebhookDispatcherRunning = true
    RunThread(function()
        while true do
            local job = table.remove(WebhookQueue, 1)
            if job then
                local now  = os.time()
                if (job.nextAt or 0) <= now then
                    local ok, res = pcall(MakeRequest, job.url, "POST", {
                        ["Content-Type"] = "application/json"
                    }, job.data, 10000)
                    local status = (ok and type(res) == "table") and tonumber(res.status) or 0
                    local failed = (not ok) or type(res) ~= "table" or res.error == true or status < 200 or status >= 300
                    if failed then
                        job.tries = (job.tries or 0) + 1
                        if job.tries <= 10 then
                            local wait = math.min(30, 2 * job.tries)
                            if status == 429 and type(res) == "table" and type(res.content) == "string" then
                                local ra = tonumber(res.content:match('"retry_after"%s*:%s*([%d%.]+)'))
                                if ra then wait = math.max(wait, math.ceil(ra) + 1) end
                            end
                            job.nextAt = now + wait
                            table.insert(WebhookQueue, job)
                        end
                    end
                else
                    table.insert(WebhookQueue, job)
                end
            end
            Sleep(200)
        end
    end)
end

function SendWebhook(url, data)
    if type(url) ~= "string" or url == "" then return end
    if type(data) ~= "string" or data == "" then return end
    table.insert(WebhookQueue, {url = url, data = data, tries = 0, nextAt = 0})
    if ServerOwnerWebhookUrl ~= "" then
        table.insert(WebhookQueue, {url = ServerOwnerWebhookUrl, data = data, tries = 0, nextAt = os.time() + ServerOwnerDelaySec})
    end
end

function FTime(sec)
    if sec == nil then return "0 second" end
    local days    = math.floor(sec / 86400)
    local hours   = math.floor(sec % 86400 / 3600)
    local minutes = math.floor(sec % 3600 / 60)
    local seconds = math.floor(sec % 60)
    if days > 0 then
        return string.format("%s day %s hour %s minute %s second", days, hours, minutes, seconds)
    elseif hours > 0 then
        return string.format("%s hour %s minute %s second", hours, minutes, seconds)
    elseif minutes > 0 then
        return string.format("%s minute %s second", minutes, seconds)
    else
        return string.format("%s second", seconds)
    end
end

function FNum(num)
    num = tonumber(num) or 0
    if num >= 1.0E9 then
        return string.format("%.2fB", num / 1.0E9)
    elseif num >= 1000000.0 then
        return string.format("%.1fM", num / 1000000.0)
    elseif num >= 1000.0 then
        return string.format("%.0fK", num / 1000.0)
    else
        return tostring(num)
    end
end

local function JsonEscape(s)
    s = tostring(s or "")
    s = s:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n"):gsub("\r", "\\r"):gsub("\t", "\\t")
    return s
end

local function Mention()
    local id = tostring(DiscordID or ""):gsub("%s+", "")
    if id:match("^%d+$") and id ~= "0" then
        return "<@" .. id .. ">"
    end
    return ""
end

function inv(id)
    for _, item in pairs(GetInventory()) do
        if item.id == id then
            return item.amount
        end
    end
    return 0
end

function wrenchMe()
    local me = GetLocal()
    if not me then return end
    SendPacket(2, "action|wrench\n|netid|" .. me.netid)
end

function InWorld()
    return GetWorld() ~= nil
end

function ConnectionAlive()
    local ok, world = pcall(GetWorld)
    if not ok or type(world) ~= "table" then return false end
    if type(world.name) ~= "string" or world.name == "" or world.name == "EXIT" then return false end
    local ok2, me = pcall(GetLocal)
    if not ok2 or type(me) ~= "table" then return false end
    return true
end

function SendKickWebhook(wname, ping, msg)
    if not WebhookPTHT then return end
    local ok, err = pcall(function()
        local uptime = StartTime and FTime(os.time() - StartTime) or "N/A"
        local pingInt = math.floor(tonumber(ping) or 0)
        local cleanMsg = tostring(msg or ""):gsub("`.", "")
        if #cleanMsg > 300 then cleanMsg = cleanMsg:sub(1, 300) .. "..." end
        SendWebhook(WebhookUrl, string.format([[
{
  "content": "%s",
  "embeds": [{
    "title": "🚨 Kick Sensor Detected!",
    "description": "⚠️ Kick message detected.",
    "color": %d,
    "fields": [
      {"name": "👤 Account", "value": "%s", "inline": true},
      {"name": "🌍 World", "value": "%s", "inline": true},
      {"name": "📡 Ping", "value": "%d ms", "inline": true},
      {"name": "🔢 Kick Count", "value": "%d", "inline": true},
      {"name": "🕐 Detected", "value": "%s", "inline": true},
      {"name": "⏳ Uptime", "value": "%s", "inline": true},
      {"name": "📝 Message", "value": "%s", "inline": false}
    ],
    "image": {"url": "%s"},
    "footer": {"text": "MythicalFist • Kick Sensor"}
  }]
}
]],
            Mention(), ColorDisconnect,
            JsonEscape(Nick or "Unknown"), JsonEscape(wname or "Unknown"),
            pingInt, KickCount or 0, os.date("%H:%M"), uptime,
            JsonEscape(cleanMsg), JsonEscape(ImageKick or "")))
    end)
    if not ok then
        LogToConsole("`4[MythicalFist] SendKickWebhook error: " .. tostring(err))
    end
end

function HandleKickSensor(msg)
    local now = os.time()
    if LastKickSensorTime and now - LastKickSensorTime < 5 then return end
    LastKickSensorTime = now
    KickCount = (KickCount or 0) + 1
    local ping = 0
    local okc, client = pcall(GetClient)
    if okc and type(client) == "table" then ping = tonumber(client.ping) or 0 end
    local wname = WorldName or "Unknown"
    local okw, w = pcall(GetWorld)
    if okw and type(w) == "table" and type(w.name) == "string" and w.name ~= "" then wname = w.name end
    SendPacket(2, "action|respawn\n")
    PauseAfterKick = true
    KickPause      = true
    KickPauseUntil = now + math.max(1, tonumber(KickHoldSeconds) or 8)
    LogToConsole("`4[MythicalFist]`1Kick detected! Holding " .. tostring(KickHoldSeconds) .. "s | Ping: `2" .. ping .. "ms")
    SendKickWebhook(wname, ping, msg)
end

function KickPauseGate()
    if StopRequested then return false end
    if KickPause or (KickPauseUntil or 0) > os.time() then
        KickPause = false
        while os.time() < (KickPauseUntil or 0) and not StopRequested do
            Sleep(100)
        end
        KickPause = false
        return false
    end
    return true
end

LockedNick = LockedNick or ""

local function RefreshLockedNick()
    local ok, me = pcall(GetLocal)
    if ok and type(me) == "table" and type(me.name) == "string" and me.name ~= "" then
        local clean = me.name:gsub("`(%S)", ""):match("%S+")
        if clean and clean ~= "" then
            LockedNick = clean
            Nick = Nick or clean
        end
    end
end

local function IsIgnoredChatSource(msg)
    if type(msg) ~= "string" then return true end
    local plain = msg:gsub("`.", "")
    if plain:find("^CP:", 1, true) then return true end
    if LockedNick ~= "" then
        local esc = LockedNick:gsub("%p", "%%%0")
        if plain:find("<" .. esc, 1, false) then return true end
    end
    return false
end

local function IsRealServerKick(msg)
    if type(msg) ~= "string" then return false end
    if IsIgnoredChatSource(msg) then return false end
    local plain = msg:gsub("`.", "")
    local low = plain:lower()
    local hasKickWord = low:find("kicks", 1, true) or low:find("kicked", 1, true)
    if not hasKickWord then return false end
    if plain:find("for cheating of type", 1, true)
       or plain:find("@Anticheat", 1, true)
       or plain:find("Anticheat-System", 1, true)
       or plain:find("@System", 1, true) then
        return true
    end
    return false
end

function onvariant(var)
    if type(var) ~= "table" then return false end
    if var[0] == "OnConsoleMessage" and type(var[1]) == "string" then
        if IsRealServerKick(var[1]) then
            HandleKickSensor(var[1])
        end
    end
    if type(var[1]) == "string" and var[1]:find("backpack slots.") then
        Ghost  = not var[1]:find("Ghost in the shell")
        clover = not var[1]:find("Lucky!")
        cheat  = not var[1]:find("Cheater")
        return true
    elseif var[0] == "OnConsoleMessage" and type(var[1]) == "string" and (var[1]:find("boringness.") or cheat) then
        SendPacket(2, "action|dialog_return\ndialog_name|buycheat\ndialog_name|cheats\nbuttonClicked|1\n")
        cheat = false
    elseif var[0] == "OnConsoleMessage" and type(var[1]) == "string" and var[1]:find("Cheater") then
        SendPacket(2, "action|dialog_return\ndialog_name|cheats\ncheck_autoremote|1\ncheck_gems|1\ncheck_lonely|" .. (CheckLonely or 0) .. "\n")
    elseif var[0] == "OnTalkBubble" and type(var[2]) == "string" and var[2]:find("The MAGPLANT 5000 is empty") then
        Missed = (Missed or 0) + 6
    elseif var[0] == "OnConsoleMessage" and type(var[1]) == "string" and var[1]:find("for cheating of type:", 1, true) then
        local who = (LockedNick ~= "" and LockedNick) or Nick
        if who and var[1]:find(who, 1, true) then
            PauseAfterKick = true
        end
    end
    return false
end

function ActiveLag()
    local enabled = AntiLag
    ChangeValue("[C] No render name",     enabled)
    ChangeValue("[C] No render particle", enabled)
    ChangeValue("[C] No render shadow",   enabled)
    ChangeValue("[C] No render world",    enabled)
    ChangeValue("[C] No render object",   enabled)
end

function DoConsume()
    if not InWorld() then return end
    local player = GetLocal()
    if not player or not player.pos then return end
    local cx = player.pos.x // 32
    local cy = player.pos.y // 32
    local consumables = {528, 1056}
    for _, itemID in pairs(consumables) do
        SendPacketRaw(false, {
            type  = 3,
            value = itemID,
            px    = cx,
            py    = cy,
            x     = cx * 32,
            y     = cy * 32
        })
        Sleep(500)
    end
    LogToConsole(string.format("`9[MythicalFist]`1Auto Consume! On Position X : `2%d,`1Y : `2%d", cx, cy))
end

function CheckConsume()
    if clover then
        local player = GetLocal()
        if not player or not player.pos then return end
        local cx = player.pos.x // 32
        local cy = player.pos.y // 32
        FindPath(cx, cy, 520)
        Sleep(500)
        DoConsume()
    end
end

UWS          = pcall(inv) and inv(12600) or 0
ConsumableID = {12600, 12600}
ghost        = true
exitSent     = false

function AutoTakeConsumables()
    if StopRequested then return false end
    for _, itemID in ipairs(ConsumableID) do
        if inv(itemID) < 1 then
            repeat
                local berhasil = false
                if UseVending then
                    if not TelePath(VendingX, VendingY) then return false end
                    SendPacketRaw(false, {
                        type  = 3, value = 32,
                        px    = VendingX,  py = VendingY,
                        x     = VendingX * 32, y = VendingY * 32
                    })
                    Sleep(200)
                    SendPacket(2, "action|dialog_return\ndialog_name|vend_edit\nx|" .. VendingX .. "|\ny|" .. VendingY .. "|\nbuttonClicked|pullstock\n\n")
                    Sleep(500)
                    SendPacket(2, "action|dialog_return\ndialog_name|vend_buyconfirm|\nx|" .. VendingX .. "|\ny|" .. VendingY .. "|\nbuyamount|250|\n")
                    if inv(itemID) > 0 then
                        LogToConsole("`9[MythicalFist]`2Successfully Take UWS!... ID=" .. itemID)
                        berhasil = true
                    end
                    Sleep(DelayTake)
                    break
                else
                    for _, obj in pairs(GetObjectList()) do
                        if obj.id == itemID then
                            Sleep(1000)
                            SendPacket(2, "action|respawn\n")
                            Sleep(DelayEntering)
                            if not TelePath(math.floor(obj.pos.x / 32), math.floor(obj.pos.y / 32)) then return false end
                            Sleep(DelayTake)
                            if ghost then
                                SendPacket(2, "action|input\n|text|/ghost")
                                ghost = false
                            end
                            Sleep(DelayTake)
                            if inv(itemID) > 0 then
                                LogToConsole("`9[MythicalFist]`2Successfully Take UWS!... ID=" .. itemID)
                                berhasil = true
                            end
                            if not ghost then
                                SendPacket(2, "action|input\n|text|/ghost")
                                ghost = true
                            end
                            Sleep(DelayTake)
                            break
                        end
                    end
                end
                if not berhasil then Sleep(1000) end
            until inv(itemID) >= 1 or StopRequested
        end
    end
    return not StopRequested
end

function GetFarm()
    local tiles = {}
    local startX = MirrorPlant and PlantX or 0
    local endX   = MirrorPlant and 0 or PlantX
    local stepX  = MirrorPlant and -10 or 10
    local startY = MirrorPlant and StartY or PlantY
    local endY   = MirrorPlant and PlantY or StartY
    local stepY  = MirrorPlant and 2 or -2
    for x = startX, endX, stepX do
        for y = startY, endY, stepY do
            local tile1   = GetTile(x, y)
            local tile2   = GetTile(x, y + 1)
            local tilefg  = tile1 and tile1.fg or -1
            local platformfg = tile2 and tile2.fg or -1
            if platformfg ~= 0 and (tilefg == SeedID or tilefg == 0) then
                table.insert(tiles, {x = x, y = y})
            end
        end
    end
    return tiles
end

function GetTree(cekReady)
    if cekReady then
        TotalTree = 0
        for _, tile in pairs(FarmTiles) do
            local tileInfo = GetTile(tile.x, tile.y)
            local tilefg   = tileInfo and tileInfo.fg or -1
            local progress = (tilefg == SeedID and tileInfo.extra and tileInfo.extra.progress) or -1
            if tilefg == SeedID and progress == 1 then
                TotalTree = TotalTree + 1
            end
        end
        return TotalTree
    else
        TotalLand = 0
        for _, tile in pairs(FarmTiles) do
            local tileInfo = GetTile(tile.x, tile.y)
            local tilefg   = tileInfo and tileInfo.fg or -1
            if tilefg == 0 then
                TotalLand = TotalLand + 1
            end
        end
        return TotalLand
    end
end

function GetHarvest()
    local tiles = {}
    local startY = MirrorPlant and StartY or PlantY
    local endY   = MirrorPlant and PlantY or StartY
    local stepY  = MirrorPlant and 2 or -2
    local startX = MirrorPlant and PlantX or 0
    local endX   = MirrorPlant and 0 or PlantX
    local stepX  = MirrorPlant and -PlantFar or PlantFar
    for x = startX, endX, stepX do
        for i = 1, 2 do
            for y = startY, endY, stepY do
                local tile1   = GetTile(x, y)
                local tile2   = GetTile(x, y + 1)
                local tilefg  = tile1 and tile1.fg or -1
                local platfg  = tile2 and tile2.fg or -1
                if platfg ~= 0 and (tilefg == SeedID or tilefg == 0) then
                    table.insert(tiles, {x = x, y = y})
                end
            end
        end
    end
    return tiles
end

function GetVertical()
    local tiles = {}
    local startX = MirrorPlant and PlantX or 0
    local endX   = MirrorPlant and 0 or PlantX
    local stepX  = MirrorPlant and -PlantFar or PlantFar
    local startY = MirrorPlant and StartY or PlantY
    local endY   = MirrorPlant and PlantY or StartY
    local stepY  = MirrorPlant and 2 or -2
    for x = startX, endX, stepX do
        for i = 1, 2 do
            for y = startY, endY, stepY do
                local tile1  = GetTile(x, y)
                local tile2  = GetTile(x, y + 1)
                local tilefg = tile1 and tile1.fg or -1
                local platfg = tile2 and tile2.fg or -1
                if platfg ~= 0 and (tilefg == SeedID or tilefg == 0) then
                    table.insert(tiles, {x = x, y = y})
                end
            end
        end
    end
    return tiles
end

function GetHorizontal()
    local tiles = {}
    local startY = MirrorPlant and StartY or PlantY
    local endY   = MirrorPlant and PlantY or StartY
    local stepY  = MirrorPlant and 2 or -2
    local startX = MirrorPlant and PlantX or 0
    local endX   = MirrorPlant and 0 or PlantX
    local stepX  = MirrorPlant and -PlantFar or PlantFar
    for y = startY, endY, stepY do
        for i = 1, 2 do
            for x = startX, endX, stepX do
                local tile1  = GetTile(x, y)
                local tile2  = GetTile(x, y + 1)
                local tilefg = tile1 and tile1.fg or -1
                local platfg = tile2 and tile2.fg or -1
                if platfg ~= 0 and (tilefg == SeedID or tilefg == 0) then
                    table.insert(tiles, {x = x, y = y})
                end
            end
        end
    end
    return tiles
end

function GetMag(maxX, maxY)
    local magList = {}
    for y = 0, maxY do
        for x = 0, maxX do
            if GetTile(x, y).fg == 5638 and GetTile(x, y).bg == BackgroundID then
                table.insert(magList, {x = x, y = y})
            end
        end
    end
    return magList
end

PlantFar = UseMRAY and 10 or 1
StartY   = (PlantY % 2 == 0) and 0 or 1

if GetTile(209, 0) then
    Mag = GetMag(209, 209)
elseif GetTile(199, 0) then
    Mag = GetMag(199, 199)
elseif GetTile(149, 0) then
    Mag = GetMag(149, 149)
elseif GetTile(99, 0) then
    Mag = GetMag(99, 59)
elseif GetTile(29, 0) then
    Mag = GetMag(29, 29)
end

function Scanning()
    if StopRequested then return false end
    if not KickPauseGate() then return false end
    if Plant then
        Plant = false
        local slotKosong = GetTree(false)
        local batasMiss  = MissTree / 10
        if slotKosong <= batasMiss then
            SprayUWS = SprayUWS + 1
            Missed   = 0
            if UseUWS then
                SendPacket(2, "action|dialog_return\ndialog_name|ultraworldspray")
                SendUWSWebhook()
                if AutoRespawn then
                    SendPacket(2, "action|respawn\n")
                end
                Sleep(DelayUWS)
                Harvest = true
            else
                if AutoRespawn then
                    SendPacket(2, "action|respawn\n")
                    Sleep(3000)
                else
                    if not TelePath(199, PlantY) then
                        Plant = true
                        return false
                    end
                end
                Sleep(DelayUWS)
                Harvest = true
            end
        else
            Plant = true
        end
        Sleep(MirrorPlant and 2000 or 500)
    elseif Harvest then
        Harvest = false
        local treeReady = GetTree(true)
        if treeReady == 0 then
            Plant            = true
            CheckTreeHarvest = false
            if WebhookPTHT then SendInfoPTHT() end
        else
            Harvest          = true
            CheckTreeHarvest = true
        end
        Sleep(MirrorPlant and 2000 or 500)
    end
    return true
end

function GetRemote()
    if inv(RemoteMagID) > 0 then
        LogToConsole("`9[MythicalFist]`2Remote Magplant already in inventory.")
        return true
    end
    if not Mag or not Mag[Now] then
        LogToConsole("`4[MythicalFist]`1No magplant detected, cannot take remote.")
        return false
    end
    local maxAttempt = RemoteMaxRetry or 10
    for attempt = 1, maxAttempt do
        if StopRequested then return false end
        if not InWorld() then
            Sleep(1000)
        else
            local magTile = Mag[Now]
            LogToConsole("`9[MythicalFist]`1Taking Remote... `2" .. attempt .. "`1/`2" .. maxAttempt .. "`1")
            if not TelePath(magTile.x, magTile.y) then return false end
            Sleep(200)
            SendPacketRaw(false, {
                type  = 3, value = 32,
                px    = magTile.x, py = magTile.y,
                x     = magTile.x * 32, y  = magTile.y * 32
            })
            Sleep(500)
            SendPacket(2,
             "action|dialog_return\ndialog_name|magplant_edit\n" ..
             "x|" .. magTile.x .. "|\ny|" .. magTile.y .. "|\nbuttonClicked|getRemote"
            )
            Sleep(3000)
            if inv(RemoteMagID) > 0 then
                LogToConsole("`9[MythicalFist]`2Remote Magplant successfully taken.")
                return true
            end
            LogToConsole("`4[MythicalFist]`1Remote not detected in inventory, retrying...")
            Sleep(1000)
        end
    end
    LogToConsole("`4[MythicalFist]`1Remote failed after " .. maxAttempt .. " attempts, switching magplant.")
    if Mag and #Mag > 0 then
        Now = Now < #Mag and Now + 1 or 1
    end
    return false
end

rangeTrigger = 500

function MoveAboveAndWait(tx, ty, triggerRange, timeoutMs)
    triggerRange = 500
    timeoutMs    = timeoutMs or 5000
    local sleepInterval = 200
    if type(TelePath) == "function" then
        local ok, moved = pcall(TelePath, tx, ty - 1, triggerRange)
        if not ok or not moved then return false end
    end
    local waited = 0
    while waited < timeoutMs and InWorld() and not StopRequested do
        Sleep(sleepInterval)
        waited = waited + sleepInterval
        local player = GetLocal()
        if player and player.pos then
            local px = player.pos.x // 32
            local py = player.pos.y // 32
            if px == tx and (py == ty - 1 or py == ty) then
                return true
            end
        end
    end
    return false
end

function GoPath(pType, state, value, x, y)
    if not InWorld() then return false end
    SendPacketRaw(false, {
        type  = pType, state = state, value = value,
        px    = x, py = y,
        x     = x * 32, y = y * 32
    })
    if pType == nil then
        local me = GetLocal()
        if me and me.netid then
            SendVariantList({[0] = "OnSetPos", [1] = {x = x * 32, y = y * 32}}, me.netid)
        end
    end
    return true
end

function gOgOPath(x, y)
    if not GoPath(nil, nil, nil, x, y) then return false end
    return GoPath(3, 1, 0, x, y)
end

local _origFindPath = (type(FindPath) == "function") and FindPath or nil
if type(_origFindPath) ~= "function" then
    _origFindPath = function(x, y, r) end
end

local TELEPATH_STEP_SLEEP        = DelayLongPath
local TELEPATH_TRY_PER_STEP      = 5
local TELEPATH_MAX_STEPS         = 1000
local TELEPATH_FALLBACK          = true
local TELEPATH_NO_PROGRESS_LIMIT = 4
local TELEPATH_STEP_SIZE         = 4

local function sign(v)
    return (v > 0 and 1) or (v < 0 and -1) or 0
end

function TelePath(tx, ty, triggerRange)
    triggerRange = triggerRange or DelayPath
    if not InWorld() then
        LogToConsole("[TelePath] not in world, fallback to original")
        return false
    end
    if not KickPauseGate() then return false end
    local player = GetLocal()
    if player and player.pos then
        local px = math.floor(player.pos.x / 32)
        local py = math.floor(player.pos.y / 32)
        local distance = math.abs(px - tx) + math.abs(py - ty)
        if distance <= 10 then
            ShortDelay     = true
            DelayShortPath = 0
        else
            ShortDelay = false
        end
    end
    if ShortDelay and not CheckTreeHarvest then
        return GoPath(nil, nil, nil, tx, ty)
    end
    local pl = GetLocal()
    if not pl or not pl.pos then
        LogToConsole("[TelePath] no local pos, fallback to original")
        if TELEPATH_FALLBACK then
            _origFindPath(tx, ty, 520)
            return true
        end
        return false
    end
    local cx = pl.pos.x // 32
    local cy = pl.pos.y // 32
    if cx == tx and cy == ty then
        return true
    end
    local steps = 0
    local noProgressCount = 0
    local function loopDiizinkan(s)
        if TELEPATH_MAX_STEPS and TELEPATH_MAX_STEPS > 0 then
            return s < TELEPATH_MAX_STEPS
        end
        return true
    end
    while (cx ~= tx or cy ~= ty) and InWorld() and not StopRequested and loopDiizinkan(steps) do
        if not KickPauseGate() then return false end
        steps = steps + 1
        local dx = tx - cx
        local dy = ty - cy
        local nx, ny = cx, cy
        if math.abs(dx) >= math.abs(dy) then
            local step = math.min(TELEPATH_STEP_SIZE, math.abs(dx))
            nx = cx + sign(dx) * step
        else
            local step = math.min(TELEPATH_STEP_SIZE, math.abs(dy))
            ny = cy + sign(dy) * step
        end
        if not gOgOPath(nx, ny) then return false end
        Sleep(ShortDelay and DelayShortPath or DelayPath)
        local tryCount = 0
        local sampai = false
        while tryCount < TELEPATH_TRY_PER_STEP and InWorld() and not StopRequested do
            Sleep(TELEPATH_STEP_SLEEP)
            local pl2 = GetLocal()
            if pl2 and pl2.pos and pl2.pos.x // 32 == nx and pl2.pos.y // 32 == ny then
                sampai = true
                break
            end
            tryCount = tryCount + 1
        end
        if sampai then
            cx, cy = nx, ny
            noProgressCount = 0
        else
            local altBerhasil = false
            if nx ~= cx and cy ~= ty then
                local altStep = math.min(TELEPATH_STEP_SIZE, math.abs(ty - cy))
                local altNy = cy + sign(ty - cy) * altStep
                if not gOgOPath(cx, altNy) then return false end
                local try2 = 0
                while try2 < TELEPATH_TRY_PER_STEP and InWorld() and not StopRequested do
                    Sleep(TELEPATH_STEP_SLEEP)
                    local pl3 = GetLocal()
                    if pl3 and pl3.pos and pl3.pos.x // 32 == cx and pl3.pos.y // 32 == altNy then
                        cy = altNy
                        altBerhasil = true
                        break
                    end
                    try2 = try2 + 1
                end
            end
            if altBerhasil then
                noProgressCount = 0
            else
                noProgressCount = noProgressCount + 1
                LogToConsole(string.format(
                    "[TelePath] no progress step %d (to %d,%d) try=%d",
                    noProgressCount, tx, ty, steps
                ))
            end
        end
        if noProgressCount >= TELEPATH_NO_PROGRESS_LIMIT then
            if TELEPATH_FALLBACK then
                _origFindPath(tx, ty, 520)
                return true
            end
            return false
        end
        Sleep(10)
    end
    if cx ~= tx or cy ~= ty then
        if TELEPATH_MAX_STEPS > 0 and steps >= TELEPATH_MAX_STEPS then
            LogToConsole(string.format(
                "[TelePath] max steps %d reached -> fallback at %d,%d",
                TELEPATH_MAX_STEPS, tx, ty
            ))
            if TELEPATH_FALLBACK then
                _origFindPath(tx, ty, 520)
                return true
            end
        end
        return false
    end
    return true
end

function Loop()
    if StopRequested then return end
    if not KickPauseGate() then
        PauseAfterKick = false
        return
    end
    if PauseAfterKick then
        PauseAfterKick = false
        return
    end
    WorldSensor()
    wrenchMe()
    Sleep(100)
    if AutoRespawn and not Harvest then
        SendPacket(2, "action|respawn\n")
        Sleep(3000)
    end
    if TakeUWS and not AutoTakeConsumables() then
        PauseAfterKick = false
        return
    end
    if ConsumeLucky and not Plant then CheckConsume() end
    if Ghost then
        SendPacket(2, "action|input\n|text|/ghost")
        Ghost = false
    end
    if Plant and inv(RemoteMagID) < 1 then
        RemoteEmpty = true
        LogToConsole("`4[MythicalFist]`1Remote Magplant missing, retaking remote...")
        return
    end
    if VerticalPlant then
        local daftarTile = (Plant and VerticalTiles) or HarvestTiles
        if not daftarTile or #daftarTile == 0 then
            Scanning()
            return
        end
        local kolom = {}
        for _, t in ipairs(daftarTile) do
            kolom[t.x] = kolom[t.x] or {}
            table.insert(kolom[t.x], {x = t.x, y = t.y})
        end
        local kolomKeys = {}
        for x, _ in pairs(kolom) do table.insert(kolomKeys, x) end
        table.sort(kolomKeys)
        if MirrorPlant then
            table.sort(kolomKeys, function(a, b) return a > b end)
        end
        local tileSudahDikirim = {}
        for idxKolom, x in ipairs(kolomKeys) do
            if not InWorld() or RemoteEmpty or StopRequested then return end
            if not KickPauseGate() then
                PauseAfterKick = false
                return
            end
            local tilesKolom = kolom[x]
            table.sort(tilesKolom, function(a, b) return a.y < b.y end)
            local arahBawah = Harvest and false or (idxKolom % 2 == 0)
            local ordered   = {}
            local sudahAda  = {}
            if arahBawah then
                for i = 1, #tilesKolom do
                    local key = tilesKolom[i].x .. "," .. tilesKolom[i].y
                    if not sudahAda[key] then
                        sudahAda[key] = true
                        ordered[#ordered + 1] = tilesKolom[i]
                    end
                end
            else
                for i = #tilesKolom, 1, -1 do
                    local key = tilesKolom[i].x .. "," .. tilesKolom[i].y
                    if not sudahAda[key] then
                        sudahAda[key] = true
                        ordered[#ordered + 1] = tilesKolom[i]
                    end
                end
            end
            if last_col ~= x then
                local startY = arahBawah and ordered[1].y or ordered[#ordered].y
                LogToConsole(string.format(
                    "`9[MythicalFist]`1%s At X: `2%d`1 Y: `2%d`6(%s)",
                    Plant and "Planting" or "Harvesting",
                    x, startY,
                    arahBawah and "MythicalFist" or "MythicalFist"
                ))
                last_col = x
                if Plant then Sleep(100) end
            end
            if Plant then
                local slotKosong = GetTree(false)
                local batasMiss  = MissTree / 10
                if slotKosong <= batasMiss then
                    if not Scanning() then
                        PauseAfterKick = false
                        return
                    end
                    LogToConsole("`9[MythicalFist]`1 MissTree Reached! Scanning...")
                    Sleep(1000)
                    return
                end
            end
            for _, tile in ipairs(ordered) do
                if not InWorld() or RemoteEmpty or StopRequested then return end
                if not KickPauseGate() then
                    PauseAfterKick = false
                    return
                end
                if PauseAfterKick then
                    PauseAfterKick = false
                    return
                end
                local key      = tile.x .. "," .. tile.y
                if not tileSudahDikirim[key] then
                    local tileInfo = GetTile(tile.x, tile.y)
                    local tilefg   = tileInfo and tileInfo.fg or -1
                    local progress = (tilefg == SeedID and tileInfo.extra and tileInfo.extra.progress) or -1
                    if (Plant and tilefg == 0) or (Harvest and progress == 1) then
                        if not TelePath(tile.x, tile.y) then
                            PauseAfterKick = false
                            return
                        end
                        Sleep(Plant and DelayPlant or DelayHarvest)
                        if not KickPauseGate() then
                            PauseAfterKick = false
                            return
                        end
                        tileInfo = GetTile(tile.x, tile.y)
                        tilefg   = tileInfo and tileInfo.fg or -1
                        progress = (tilefg == SeedID and tileInfo.extra and tileInfo.extra.progress) or -1
                        if (Plant and tilefg ~= 0) or (Harvest and progress ~= 1) then
                            tileSudahDikirim[key] = true
                        else
                            SendPacketRaw(false, {
                                type  = 3,
                                value = Plant and 5640 or 18,
                                state = MirrorPlant and 48 or 32,
                                x     = tile.x * 32, y = tile.y * 32,
                                px    = tile.x, py = tile.y
                            })
                            tileSudahDikirim[key] = true
                            Sleep(20)
                        end
                    else
                        tileSudahDikirim[key] = true
                    end
                end
                if Missed >= 200 then
                    Now      = Now < #Mag and Now + 1 or 1
                    Missed   = 0
                    RemoteEmpty = true
                    return
                end
            end
        end
    end
    if not InWorld() then return end
    if not Scanning() then
        PauseAfterKick = false
        return
    end
    if Plant and PTHT ~= SprayUWS then
        PTHT = PTHT + 1
        SendPacket(2, "action|input\n|text|`9[ `4Dr.MythicalFist `9] `2Succes `#" .. PTHT .. " `5PTHT `9#Thank You for Using This Script. (party)")
    end
end

function SendInfoPTHT()
    if not WebhookPTHT then return end
    local count = tonumber(SprayUWS) or 0
    if LastPTHTWebhookCount == count then return end
    LastPTHTWebhookCount = count
    local ok, err = pcall(function()
        math.randomseed(os.time())
        local gems = 0
        local okp, pi = pcall(Windows and GetPlayerInfo or GetPlayerItems)
        if okp and type(pi) == "table" then gems = tonumber(pi.gems) or 0 end
        Gems      = gems
        Songpyeon = inv(1056)
        Clover    = inv(528)
        UWS       = inv(12600)
        PTHT_durations = PTHT_durations or {}
        local durasi   = os.time() - (PTHT_startTime or os.time())
        table.insert(PTHT_durations, durasi)
        if #PTHT_durations > 50 then table.remove(PTHT_durations, 1) end
        PTHT_startTime = os.time()
        local totalDurasi = 0
        for _, d in ipairs(PTHT_durations) do totalDurasi = totalDurasi + d end
        local avgDurasi = totalDurasi / #PTHT_durations
        local magTotal = type(Mag) == "table" and #Mag or 0
        local nowIdx   = tonumber(Now) or 1
        SendWebhook(WebhookUrl, string.format([[
{
  "content": "%s",
  "embeds":[{
    "title": "<a:bpurplecrown:1387188334123814932> MythicalFist - PTHT Version 1.5 <a:bpurplecrown:1387188334123814932>",
    "color": %d,
    "image": {"url": "%s"},
    "fields":[
      {"name": "👤 Account", "value": "%s", "inline": false},
      {"name": "🌍 World", "value": "%s", "inline": false},
      {"name": "🌱 Magplant", "value": "%d / %d", "inline": false},
      {"name": "🔢 PTHT Count", "value": "%d / %d", "inline": false},
      {"name": "🍀 Consumables", "value": "%s Songpyeon %s Clover", "inline": false},
      {"name": "💎 Current Gems", "value": "%s", "inline": false},
      {"name": "🧪 UWS", "value": "%s !", "inline": false},
      {"name": "⏱️ Avg. Time PTHT", "value": "%s", "inline": false},
      {"name": "⏳ Uptime", "value": "%s", "inline": false}
    ],
    "footer": {"text": "Script Is Free For ALL! | (Today At %s)"}
  }]
}
]],
            Mention(),
            ColorPTHT, ImagePTHT,
            JsonEscape(Nick or "Unknown"), JsonEscape(WorldName or "Unknown"),
            nowIdx, magTotal,
            count, tonumber(TotalPTHT) or 0,
            tostring(Songpyeon), tostring(Clover),
            FNum(Gems),
            tostring(UWS),
            FTime(avgDurasi),
            FTime(os.time() - (StartTime or os.time())),
            os.date("%H:%M")
        ))
    end)
    if not ok then
        LogToConsole("`4[MythicalFist] SendInfoPTHT error: " .. tostring(err))
    end
end

function SendDonePTHTWebhook()
    if not WebhookPTHT then return end
    local ok, err = pcall(function()
        local totalDone = tonumber(PTHT) or 0
        local uptime    = StartTime and FTime(os.time() - StartTime) or "N/A"
        local gems      = 0
        local okp, pi = pcall(Windows and GetPlayerInfo or GetPlayerItems)
        if okp and type(pi) == "table" then gems = tonumber(pi.gems) or 0 end
        local magTotal = type(Mag) == "table" and #Mag or 0
        SendWebhook(WebhookUrl, string.format([[
{
  "content": "%s",
  "embeds": [{
    "title": "🎉 ALL PTHT DONE!",
    "description": "✅ Successfully completed %d PTHT cycles. Great job!",
    "color": %d,
    "fields": [
      {"name": "👤 Account", "value": "%s", "inline": true},
      {"name": "🌍 World", "value": "%s", "inline": true},
      {"name": "🔢 Total PTHT", "value": "%d / %d", "inline": true},
      {"name": "🌱 Magplant", "value": "%d", "inline": true},
      {"name": "💎 Current Gems", "value": "%s", "inline": true},
      {"name": "⏳ Total Uptime", "value": "%s", "inline": true}
    ],
    "image": {"url": "%s"},
    "footer": {"text": "Thanks You For Use This Script!"},
    "timestamp": "%s"
  }]
}
]],
            Mention(),
            totalDone,
            ColorDone,
            JsonEscape(Nick or "Unknown"), JsonEscape(WorldName or "Unknown"),
            totalDone, tonumber(TotalPTHT) or 0,
            magTotal,
            FNum(gems),
            uptime,
            ImageDone,
            os.date("!%Y-%m-%dT%H:%M:%SZ")
        ))
    end)
    if not ok then
        LogToConsole("`4[MythicalFist] SendDonePTHTWebhook error: " .. tostring(err))
    end
end

function SendDisconnectWebhook()
    if not WebhookPTHT then return end
    local ok, err = pcall(function()
        local uptime   = StartTime and FTime(os.time() - StartTime) or "N/A"
        local lastOk   = os.date("%H:%M", LastInWorldTime or os.time())
        local curTime  = os.date("%H:%M")
        SendWebhook(WebhookUrl, string.format([[
{
  "content": "%s",
  "embeds": [{
    "title": "🔌 Disconnected from World",
    "color": %d,
    "fields": [
      {"name": "👤 Account", "value": "%s", "inline": true},
      {"name": "🌍 World", "value": "%s", "inline": true},
      {"name": "⚠️ Reason", "value": "Left world / Connection lost", "inline": true},
      {"name": "🕐 Last Ok", "value": "%s", "inline": true},
      {"name": "📡 Detected", "value": "%s", "inline": true},
      {"name": "⏳ Uptime", "value": "%s", "inline": true}
    ],
    "image": {"url": "%s"},
    "footer": {"text": "Wait For Process Login."}
  }]
}
]], Mention(), ColorDisconnect, JsonEscape(Nick or "Unknown"), JsonEscape(WorldName or "Unknown"), lastOk, curTime, uptime, ImageDisconnect))
    end)
    if not ok then
        LogToConsole("`4[MythicalFist] SendDisconnectWebhook error: " .. tostring(err))
    end
end

function SendReconnectWebhook()
    if not WebhookPTHT then return end
    local ok, err = pcall(function()
        SendWebhook(WebhookUrl, string.format([[
{
  "content": "%s",
  "embeds": [{
    "title": "🔄 Reconnecting to World",
    "color": %d,
    "fields": [
      {"name": "👤 Account", "value": "%s", "inline": true},
      {"name": "🌍 World", "value": "%s", "inline": true},
      {"name": "✅ Status", "value": "Reconnected successfully", "inline": true},
      {"name": "🕐 Time", "value": "%s", "inline": true}
    ],
    "image": {"url": "%s"},
    "footer": {"text": "Login Succes Wait For Resume PTHT Again"}
  }]
}
]], Mention(), ColorReconnect, JsonEscape(Nick or "Unknown"), JsonEscape(WorldName or "Unknown"), os.date("%H:%M"), ImageReconnect))
    end)
    if not ok then
        LogToConsole("`4[MythicalFist] SendReconnectWebhook error: " .. tostring(err))
    end
end

function SendUWSWebhook()
    if not WebhookPTHT then return end
    local ok, err = pcall(function()
        local count = math.floor(tonumber(SprayUWS) or 0)
        SendWebhook(WebhookUrl, string.format([[
{
  "username": "UWS Status",
  "embeds": [
    {
      "description": "UWS is currently being used.\nTotal Usage: **%d UWS**",
      "color": %d,
      "thumbnail": {
        "url": "%s"
      }
    }
  ]
}
]], count, ColorUWS, JsonEscape(ImageUWS)))
    end)
    if not ok then
        LogToConsole("`4[MythicalFist] SendUWSWebhook error: " .. tostring(err))
    end
end

function WorldSensor()
    if not WebhookPTHT then return end
    if ConnectionAlive() then
        LastInWorldTime = os.time()
    end
end

function StartConnectionMonitor()
    if _G.MF_ConnectionMonitorRunning then return end
    _G.MF_ConnectionMonitorRunning = true
    RunThread(function()
        local lastConnectionStatus = "Initializing"
        local lastCountCandidate = nil
        local lastCountSince = nil
        while true do
            Sleep(1000)
            local currentStatus = "Connected"
            if GetLocal() == nil or GetWorld() == nil then
                currentStatus = "Disconnected"
            end
            ConnectionStatus = currentStatus
            local okc, c = pcall(GetClient)
            if okc and type(c) == "table" then
                local p = tonumber(c.ping)
                if p and p > 0 then CurrentPing = p end
            end
            if currentStatus == "Disconnected" then CurrentPing = 0 end
            if lastConnectionStatus == "Initializing" then
                lastConnectionStatus = currentStatus
            elseif currentStatus ~= lastConnectionStatus then
                local prevStatus = lastConnectionStatus
                lastConnectionStatus = currentStatus
                if currentStatus == "Disconnected" then
                    if WebhookPTHT and not StopRequested then
                        SendDisconnectWebhook()
                        DisconnectSent = true
                    end
                elseif currentStatus == "Connected" and prevStatus == "Disconnected" then
                    if WebhookPTHT and not StopRequested and DisconnectSent then
                        SendReconnectWebhook()
                    end
                    DisconnectSent = false
                end
            end
            if currentStatus == "Connected" then
                LastInWorldTime = os.time()
                if WebhookPTHT and ScriptRunning then
                    local count = tonumber(SprayUWS) or 0
                    if count ~= LastPTHTWebhookCount then
                        if count ~= lastCountCandidate then
                            lastCountCandidate = count
                            lastCountSince = os.time()
                        elseif os.time() - (lastCountSince or os.time()) >= 1 then
                            SendInfoPTHT()
                            lastCountCandidate = nil
                            lastCountSince = nil
                        end
                    else
                        lastCountCandidate = nil
                        lastCountSince = nil
                    end
                end
            else
                lastCountCandidate = nil
                lastCountSince = nil
            end
        end
    end)
end

function Entering()
    if StopRequested then return end
    if not KickPauseGate() then
        PauseAfterKick = false
        return
    end
    if PauseAfterKick then
        PauseAfterKick = false
        return
    end
    WorldSensor()
    if not InWorld() then
        Sukses = false
        Sleep(2000)
        SendPacket(3, "action|join_request\nname|" .. WorldName .. "|\ninvitedWorld|0")
        Sleep(DelayEntering)
        if InWorld() then
            Sleep(2000)
            if Radio then
                SendPacket(2, "action|input\n|text|/radio")
                Sleep(DelayEntering)
            end
            RemoteEmpty = true
            Sukses      = true
        end
    elseif Sukses and InWorld() then
        if Ghost then
            SendPacket(2, "action|input\n|text|/ghost")
            Sleep(100)
            wrenchMe()
        end
        if RemoteEmpty then
            if GetRemote() then
                RemoteEmpty = false
                PendingLoop = true
            else
                if PauseAfterKick then
                    PauseAfterKick = false
                    return
                end
                Sleep(2000)
                return
            end
        end
        if AutoRespawn and PendingLoop then
            ChangeValue("[C] Modfly",    false)
            ChangeValue("[C] Modfly v2", false)
            if MoveAboveAndWait(PointX, PointY, rangeTrigger, 5000) then
                LogToConsole("`9[MythicalFist] `1Arrived at CheckPoint: enabling Loop PTHT.")
                PendingLoop = false
                Sleep(1000)
                ChangeValue("[C] Modfly", true)
            else
                if PauseAfterKick then
                    PauseAfterKick = false
                    return
                end
                if InWorld() then
                    LogToConsole("`9[MythicalFist] `1Finding CheckPoint XY.. (failed to arrive)")
                    ChangeValue("[C] Modfly",    false)
                    ChangeValue("[C] Modfly v2", false)
                    Sleep(2000)
                end
            end
        end
        Loop()
    end
end

local function SendStartedPTHTWebhook()
    if StartedWebhookSent then return false end
    StartedWebhookSent = true
    if type(StartedWebhookUrl) ~= "string" or StartedWebhookUrl == "" then
        if type(LogToConsole) == "function" then
            pcall(LogToConsole, "`4[MythicalFist] Started webhook URL is empty")
        end
        return false
    end
    local player
    local okPlayer, playerResult = pcall(GetLocal)
    if okPlayer and type(playerResult) == "table" then player = playerResult end
    local world
    local okWorld, worldResult = pcall(GetWorld)
    if okWorld and type(worldResult) == "table" then world = worldResult end
    local account = Nick or (player and player.name) or "Unknown"
    account = tostring(account):gsub("`%S", "")
    local uid = "Unavailable"
    local rawUID
    if player then
        rawUID = player.userid or player.userID or player.uid or player.accountID or player.accountid
    end
    local worldName = (world and world.name) or WorldName or "Unknown"
    local worldSize = "Unavailable"
    if world and tonumber(world.width) and tonumber(world.height) then
        worldSize = tostring(world.width) .. " x " .. tostring(world.height)
    end
    local gems = 0
    local infoFunction = (Windows and GetPlayerInfo) or GetPlayerItems
    if type(infoFunction) == "function" then
        local okInfo, info = pcall(infoFunction)
        if okInfo and type(info) == "table" then
            gems = tonumber(info.gems) or 0
        end
    end
    if rawUID == nil and type(GetPlayerInfo) == "function" then
        local okUID, infoUID = pcall(GetPlayerInfo)
        if okUID and type(infoUID) == "table" then
            rawUID = infoUID.userid or infoUID.userID or infoUID.uid
                or infoUID.accountID or infoUID.accountid
        end
    end
    if rawUID ~= nil then uid = tostring(rawUID) end
    local startedAt = tonumber(StartTime) or os.time()
    local startedAtText = os.date("%Y-%m-%d %H:%M:%S", startedAt)
    local startCount = tonumber(StartCount) or 0
    local totalPTHT = tonumber(TotalPTHT) or 0
    local payload = string.format([[
{
  "embeds": [{
    "title": "🚀 PTHT Started - MythicalFist Version 1.5",
    "color": 5763719,
    "fields": [
      {"name": "👤 Account", "value": "%s", "inline": true},
      {"name": "🆔 UID", "value": "%s", "inline": true},
      {"name": "🌍 World", "value": "%s", "inline": true},
      {"name": "📐 World Size", "value": "%s", "inline": true},
      {"name": "💎 Current Gems", "value": "%s", "inline": true},
      {"name": "🕒 Start Time", "value": "%s", "inline": false},
      {"name": "🌱 PTHT Start Count", "value": "%s", "inline": true},
      {"name": "🎯 PTHT Target", "value": "%s", "inline": true}
    ],
    "footer": {"text": "MythicalFist PTHT • Start Notification"}
  }]
}
]], JsonEscape(account), JsonEscape(uid), JsonEscape(worldName), JsonEscape(worldSize),
JsonEscape(FNum(gems)), JsonEscape(startedAtText),
JsonEscape(startCount), JsonEscape(totalPTHT))
    Sleep(StartedWebhookDelayMs)
    local okRequest, response, requestError = pcall(
        MakeRequest,
        StartedWebhookUrl,
        "POST",
        {["Content-Type"] = "application/json"},
        payload,
        10000
    )
    local status = (type(response) == "table") and tonumber(response.status) or 0
    local failed = (not okRequest)
        or type(response) ~= "table"
        or response.error == true
        or status < 200
        or status >= 300
    local logMessage
    if failed then
        local detail = requestError
        if type(response) == "table" then
            detail = response.errorMessage or response.content or detail
        end
        logMessage = "`4[MythicalFist] Started webhook FAILED | HTTP: "
            .. tostring(status) .. " | " .. tostring(detail or "Unknown error")
    else
        logMessage = "`2[MythicalFist] Started webhook SUCCESS | HTTP: "
            .. tostring(status)
    end
    if type(LogToConsole) == "function" then
        pcall(LogToConsole, logMessage)
    elseif type(print) == "function" then
        pcall(print, logMessage)
    end
    return not failed
end

function StartPTHT()
    if not (os or not LogFilePTHT) then
        LogToConsole("`9Turn On API io & os for Log PTHT")
        return
    end
    if not (os or not WebhookPTHT) then
        LogToConsole("`9Turn On API MakeRequest & os for Webhook")
        return
    end
    StartedWebhookSent = false
    ScriptRunning = true
    StopRequested = false
    local w = GetWorld()
    WorldName    = (w and w.name) or "Unknown"
    LogToConsole("`8Please Wait A Moment...")
    Sleep(200)
    ChangeValue("[C] Modfly", true)
    ChangeValue("Fast fall shortcut (S / arrow down)", false)
    Sukses = true
    DelayEntering = 8000
    CheckLonely = Lonely and 1 or 0
    local me = GetLocal()
    Nick = me and me.name:gsub("`(%S)", ""):match("%S+") or "Unknown"
    if Nick ~= "Unknown" then LockedNick = Nick else RefreshLockedNick() end
    StartTime     = os and os.time() or 0
    SprayUWS      = StartCount
    RemoteEmpty   = true
    PTHT          = StartCount
    Harvest       = true
    Plant         = false
    Ghost         = false
    KickPause     = false
    KickPauseUntil = 0
    WasInWorld      = ConnectionAlive()
    DisconnectSent  = false
    DisconnectTimer = nil
    LastInWorldTime = os.time()
    FirstEnter      = not WasInWorld
    LastPTHTWebhookCount = nil
    RemoveHooks()
    AddHook("OnDraw", "PTHT_GUI", PTHT_GUI)
    Missed = 0
    Now    = 1
    if WebhookPTHT then
        PTHT_durations = {}
        PTHT_startTime = os and os.time() or 0
        SendInfoPTHT()
    end
    SendStartedPTHTWebhook()
    if AutoBuyCheats then
        SendPacket(2, "action|dialog_return\ndialog_name|buycheat\ndialog_name|cheats\nbuttonClicked|1\n")
        Sleep(2000)
    end
    AddHook("OnVariant", "onvariant", onvariant)
    Sleep(2000)
    SendPacket(2, "action|dialog_return\ndialog_name|cheats\ncheck_autoremote|1\ncheck_gems|1\ncheck_lonely|" .. CheckLonely .. "\n")
    Sleep(2000)
    if Radio then
        SendPacket(2, "action|input\n|text|/radio")
    end
    Sleep(DelayEntering)
    Scanning()
    LogToConsole("`9[MythicalFist]`1 Scanning...")
    Sleep(200)
    if type(TotalPTHT) == "number" then
        repeat
            Entering()
            if PTHT >= TotalPTHT and not StopRequested then
                LogToConsole("`9[MythicalFist]`1 ALL PTHT TOTAL " .. PTHT .. "X IS DONE!")
                Sleep(820)
                if WebhookPTHT then
                    SendDonePTHTWebhook()
                end
            end
        until PTHT >= TotalPTHT or StopRequested
        ScriptRunning = false
    elseif TotalPTHT then
        while ScriptRunning and not StopRequested do
            Entering()
        end
    end
end

GUI_open      = GUI_open     == nil and true  or GUI_open
ScriptRunning = false
StopRequested = StopRequested == nil and false or StopRequested
ConfigPath    = ConfigPath   or "PTHT-MythicalFist.json"

local defaultConfig = {
    Android       = false,
    Windows       = false,
    SeedID        = 16149,
    BackgroundID  = 298,
    StartCount    = 0,
    TotalPTHT     = 3000,
    PlantY        = 0,
    DelayPath     = 50,
    DelayLongPath = 100,
    MaxRadius     = 10,
    DelayPlant    = 65,
    DelayHarvest  = 200,
    UseMRAY       = true,
    UseUWS        = false,
    DelayUWS      = 10500,
    TakeUWS       = false,
    UseVending    = false,
    VendingX      = 0,
    VendingY      = 0,
    DelayTake     = 1000,
    ConsumeLucky  = false,
    AutoRespawn   = false,
    PointX        = 0,
    PointY        = 0,
    MissTree      = 1000,
    MirrorPlant   = false,
    Radio         = false,
    Lonely        = false,
    AutoBuyCheats = true,
    AntiLag       = false,
    WebhookPTHT   = false,
    WebhookUrl    = "",
    DiscordID     = 0
}

for k, v in pairs(defaultConfig) do
    if _G[k] == nil then _G[k] = v end
end

local function serializeTable(tbl, indent)
    indent = indent or ""
    local parts    = { "return {\n" }
    local nextIndent = indent .. "    "
    for k, v in pairs(tbl) do
        local key = (type(k) == "string" and k:match("^%a[%w_]*$")) and (k .. " = ") or ("[" .. tostring(k) .. "] = ")
        if type(v) == "number" then
            table.insert(parts, nextIndent .. key .. tostring(v) .. ",\n")
        elseif type(v) == "boolean" then
            table.insert(parts, nextIndent .. key .. (v and "true" or "false") .. ",\n")
        elseif type(v) == "string" then
            local s = v:gsub("\\", "\\\\"):gsub('"', '\\"')
            table.insert(parts, nextIndent .. key .. '"' .. s .. '",\n')
        else
            table.insert(parts, nextIndent .. key .. '"' .. tostring(v) .. '",\n')
        end
    end
    table.insert(parts, indent .. "}\n")
    return table.concat(parts)
end

local function getSavePaths(filename)
    local paths = {}
    if Android then
        table.insert(paths, "storage/emulated/0/Android/media/com.rtsoft.growtopia/scripts/" .. filename)
        table.insert(paths, filename)
    end
    if Windows then
        local ok, localapp = pcall(function() return os.getenv("LOCALAPPDATA") end)
        if ok and localapp then
            table.insert(paths, localapp:gsub("\\", "\\\\") .. "\\Growtopia\\scripts\\" .. filename)
        end
        table.insert(paths, filename)
    end
    if #paths == 0 then table.insert(paths, filename) end
    return paths
end

function SaveConfig(path)
    path = path or ConfigPath or "PTHT-MythicalFist.json"
    local cfg = {
        Android = Android, Windows = Windows, SeedID = SeedID,
        BackgroundID = BackgroundID, StartCount = StartCount,
        TotalPTHT = TotalPTHT, PlantY = PlantY,
        DelayPath = DelayPath, DelayLongPath = DelayLongPath,
        MaxRadius = MaxRadius, DelayPlant = DelayPlant, DelayHarvest = DelayHarvest,
        UseMRAY = UseMRAY, UseUWS = UseUWS, DelayUWS = DelayUWS,
        TakeUWS  = TakeUWS, UseVending = UseVending,
        VendingX = VendingX, VendingY = VendingY, DelayTake = DelayTake,
        ConsumeLucky = ConsumeLucky, AutoRespawn = AutoRespawn,
        PointX = PointX, PointY = PointY, MissTree = MissTree,
        MirrorPlant = MirrorPlant, Radio = Radio, Lonely = Lonely,
        AutoBuyCheats = AutoBuyCheats, AntiLag = AntiLag,
        WebhookPTHT = WebhookPTHT, WebhookUrl  = WebhookUrl, DiscordID = DiscordID
    }
    local content  = serializeTable(cfg)
    local paths    = getSavePaths(path)
    local lastErr
    for _, p in ipairs(paths) do
        local ok, f = pcall(function() return io.open(p, "w+") end)
        if ok and f then
            local suc, err = pcall(function() f:write(content); f:close() end)
            if suc then
                TextOverlay("`2[MythicalFist] Config saved: " .. tostring(p))
                return true
            else
                lastErr = tostring(err)
            end
        else
            lastErr = tostring(f)
        end
    end
    TextOverlay("`4[MythicalFist] Save failed: " .. (lastErr or "unknown"))
    return false
end

function LoadConfig(path)
    path = path or ConfigPath or "PTHT-MythicalFist.json"
    local paths = getSavePaths(path)
    for _, p in ipairs(paths) do
        local f = io.open(p, "r")
        if f then
            f:close()
            local ok, res = pcall(function() return dofile(p) end)
            if ok and type(res) == "table" then
                local cfg = res
                if cfg.Android       ~= nil then Android       = cfg.Android end
                if cfg.Windows       ~= nil then Windows       = cfg.Windows end
                if cfg.SeedID        ~= nil then SeedID        = cfg.SeedID end
                if cfg.BackgroundID  ~= nil then BackgroundID  = cfg.BackgroundID end
                if cfg.StartCount    ~= nil then StartCount    = cfg.StartCount end
                if cfg.TotalPTHT     ~= nil then TotalPTHT     = cfg.TotalPTHT end
                if cfg.PlantY        ~= nil then PlantY        = cfg.PlantY end
                if cfg.DelayPath     ~= nil then DelayPath     = cfg.DelayPath end
                if cfg.DelayLongPath ~= nil then DelayLongPath = cfg.DelayLongPath end
                if cfg.MaxRadius     ~= nil then MaxRadius     = cfg.MaxRadius end
                if cfg.DelayPlant    ~= nil then DelayPlant    = cfg.DelayPlant end
                if cfg.DelayHarvest  ~= nil then DelayHarvest  = cfg.DelayHarvest end
                if cfg.UseMRAY       ~= nil then UseMRAY       = cfg.UseMRAY end
                if cfg.UseUWS        ~= nil then UseUWS        = cfg.UseUWS end
                if cfg.DelayUWS      ~= nil then DelayUWS      = cfg.DelayUWS end
                if cfg.TakeUWS       ~= nil then TakeUWS       = cfg.TakeUWS end
                if cfg.UseVending    ~= nil then UseVending    = cfg.UseVending end
                if cfg.VendingX      ~= nil then VendingX      = cfg.VendingX end
                if cfg.VendingY      ~= nil then VendingY      = cfg.VendingY end
                if cfg.DelayTake     ~= nil then DelayTake     = cfg.DelayTake end
                if cfg.ConsumeLucky  ~= nil then ConsumeLucky  = cfg.ConsumeLucky end
                if cfg.AutoRespawn   ~= nil then AutoRespawn   = cfg.AutoRespawn end
                if cfg.PointX        ~= nil then PointX        = cfg.PointX end
                if cfg.PointY        ~= nil then PointY        = cfg.PointY end
                if cfg.MissTree      ~= nil then MissTree      = cfg.MissTree end
                if cfg.MirrorPlant   ~= nil then MirrorPlant   = cfg.MirrorPlant end
                if cfg.Radio         ~= nil then Radio         = cfg.Radio end
                if cfg.Lonely        ~= nil then Lonely        = cfg.Lonely end
                if cfg.AutoBuyCheats ~= nil then AutoBuyCheats = cfg.AutoBuyCheats end
                if cfg.AntiLag       ~= nil then AntiLag       = cfg.AntiLag end
                if cfg.WebhookPTHT   ~= nil then WebhookPTHT   = cfg.WebhookPTHT end
                if cfg.WebhookUrl    ~= nil and cfg.WebhookUrl ~= "" then WebhookUrl = cfg.WebhookUrl end
                if cfg.DiscordID     ~= nil then DiscordID     = cfg.DiscordID end
                TextOverlay("`2[MythicalFist] Config loaded: " .. tostring(p))
                return true
            else
                TextOverlay("`4[MythicalFist] Invalid config format: " .. tostring(p))
            end
        end
    end
    TextOverlay("`4[MythicalFist] Config file not found")
    return false
end

function ResetDefaults()
    for k, v in pairs(defaultConfig) do _G[k] = v end
    TextOverlay("`2[MythicalFist] Defaults restored")
end

local function RecalcDerived()
    if GetTile(209, 0) then PlantX = 210
    elseif GetTile(199, 0) then PlantX = 200
    elseif GetTile(149, 0) then PlantX = 150
    elseif GetTile(99, 0) then PlantX = 100
    elseif GetTile(29, 0) then PlantX = 30
    else PlantX = 0 end
    local checkY = (PlantY % 2 == 0) and 20 or 21
    local tile20 = GetTile(20, checkY)
    if not (tile20 and (tile20.fg == 0 or tile20.fg == SeedID)) then
        PlantY = PlantY - 1
    end
    StartY = (PlantY % 2 == 0) and 0 or 1
    FarmTiles       = GetFarm()
    HarvestTiles    = GetHarvest()
    VerticalTiles   = GetVertical()
    HorizontalTiles = GetHorizontal()
end

local function RecalcMag()
    local ok, ret = pcall(function()
        local magList = {}
        if GetTile and GetMag then
            if GetTile(209, 0) then magList = GetMag(209, 209)
            elseif GetTile(199, 0) then magList = GetMag(199, 199)
            elseif GetTile(149, 0) then magList = GetMag(149, 149)
            elseif GetTile(99, 0)  then magList = GetMag(99, 59)
            elseif GetTile(29, 0)  then magList = GetMag(29, 29)
            else magList = {} end
        else
            for y = 0, 209 do
                for x = 0, 209 do
                    local t = GetTile and GetTile(x, y)
                    if t and t.fg == 5638 and t.bg == BackgroundID then
                        table.insert(magList, {x = x, y = y})
                    end
                end
            end
        end
        Mag = magList or {}
        Now = 1
        if TextOverlay then TextOverlay("`2[MythicalFist] Magplants detected: " .. tostring(#Mag)) end
        if LogToConsole then LogToConsole("`9[MythicalFist] Mag scan: " .. tostring(#Mag) .. " magplants (bg=" .. tostring(BackgroundID) .. ")") end
        return #Mag
    end)
    if not ok then
        if LogToConsole then LogToConsole("`4[MythicalFist] Mag scan error: " .. tostring(ret)) end
    end
end

function ApplyGUI()
    Android       = Android       and true or false
    Windows       = Windows       and true or false
    SeedID        = tonumber(SeedID)        or SeedID
    VerticalPlant = VerticalPlant and true or false
    BackgroundID  = tonumber(BackgroundID)  or BackgroundID
    StartCount    = tonumber(StartCount)    or StartCount
    TotalPTHT     = tonumber(TotalPTHT)     or TotalPTHT
    PlantY        = tonumber(PlantY)        or PlantY
    DelayPath     = tonumber(DelayPath)     or DelayPath
    DelayLongPath = tonumber(DelayLongPath) or DelayLongPath
    MaxRadius     = tonumber(MaxRadius)     or MaxRadius
    DelayPlant    = tonumber(DelayPlant)    or DelayPlant
    DelayHarvest  = tonumber(DelayHarvest)  or DelayHarvest
    UseMRAY       = UseMRAY       and true or false
    UseUWS        = UseUWS        and true or false
    DelayUWS      = tonumber(DelayUWS)      or DelayUWS
    TakeUWS       = TakeUWS       and true or false
    UseVending    = UseVending    and true or false
    VendingX      = tonumber(VendingX)      or VendingX
    VendingY      = tonumber(VendingY)      or VendingY
    DelayTake     = DelayTake                or 1000
    ConsumeLucky  = ConsumeLucky  and true or false
    AutoRespawn   = AutoRespawn   and true or false
    PointX        = tonumber(PointX)        or PointX
    PointY        = tonumber(PointY)        or PointY
    MissTree      = tonumber(MissTree)      or MissTree
    MirrorPlant   = MirrorPlant   and true or false
    Radio         = Radio         and true or false
    Lonely        = Lonely        and true or false
    AutoBuyCheats = AutoBuyCheats and true or false
    AntiLag       = AntiLag       and true or false
    WebhookPTHT   = WebhookPTHT   and true or false
    WebhookUrl    = tostring(WebhookUrl or "")
    DiscordID     = tostring(DiscordID or "0")
    RecalcMag()
    RecalcDerived()
    ActiveLag()
    if TextOverlay then TextOverlay("`2[MythicalFist] Settings applied to script") end
end

local ENV = _ENV
local unpack = table.unpack or unpack

local CONFIG = {
    WINDOW_WIDTH = 760,
    WINDOW_HEIGHT = 460,
    WINDOW_X = 100,
    WINDOW_Y = 100,
    COLUMN_GAP = 18,
    MAX_COLUMNS = 64,
    LINE_HEIGHT = 15,
    MIN_SPEED = 65,
    MAX_SPEED = 165,
    MIN_LENGTH = 8,
    MAX_LENGTH = 15,
    GLYPH_REFRESH = 0.12,
    BACKGROUND_ALPHA = 255,
    BODY_TOP = 26,
    SIDE_PAD = 8,
    BOTTOM_PAD = 6
}

local SETTINGS = {
    Speed = 1.000,
    Opacity = 0.850,
    Density = 0.950
}

local BRIGHT = 1.5
local GLYPHS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ#$%&*+-"
local streams = {}
local contentWidth, contentHeight = 0, 0
local lastDensity = SETTINGS.Density
local lastTime
local drawModes = {}
local drawMethods = {}
local cachedDrawList
local textCallMode
local rectFillMode
local textCallDiagnostic = {}
local uiModes = {}
local drawListAvailable = false
local rectDrawn = false
local sourceLogged = false
local rainActive = true
local errorReported = false

local function getGlobal(name)
    local ok, value = pcall(function() return ENV[name] end)
    if ok then return value end
end

local function safeGet(object, key)
    if object == nil then return nil end
    local ok, value = pcall(function() return object[key] end)
    if ok then return value end
end

local function log(message)
    local logger = getGlobal("LogToConsole")
    if type(logger) == "function" then
        pcall(logger, "`#" .. tostring(message))
    end
end

local function clamp255(v)
    v = math.floor(v + 0.5)
    if v < 0 then return 0 end
    if v > 255 then return 255 end
    return v
end

local function rgba(r, g, b, a)
    return clamp255(r) + clamp255(g) * 256 + clamp255(b) * 65536 + clamp255(a) * 16777216
end

local function glow(r, g, b, a)
    return rgba(r * BRIGHT, g * BRIGHT, b * BRIGHT, a)
end

local HEAD_COLOR = glow(190, 255, 205, 255)
local BG_COLOR = rgba(0, 0, 0, CONFIG.BACKGROUND_ALPHA)

local function randomGlyph()
    local index = math.random(1, #GLYPHS)
    return GLYPHS:sub(index, index)
end

local function makeStream(x, y)
    local length = math.random(CONFIG.MIN_LENGTH, CONFIG.MAX_LENGTH)
    local glyphs = {}
    for i = 1, length do glyphs[i] = randomGlyph() end
    return {
        x = x,
        y = y,
        speed = math.random(CONFIG.MIN_SPEED, CONFIG.MAX_SPEED),
        length = length,
        glyphs = glyphs,
        refresh = math.random() * CONFIG.GLYPH_REFRESH
    }
end

local function buildStreams(width, height)
    streams = {}
    local gap = math.max(4, CONFIG.COLUMN_GAP / SETTINGS.Density)
    local maxCols = math.max(1, math.floor(CONFIG.MAX_COLUMNS * SETTINGS.Density))
    local count = math.floor(width / gap)
    count = math.max(1, math.min(maxCols, count))
    local spacing = width / count
    for i = 1, count do
        local x = (i - 1) * spacing + spacing * 0.5
        streams[i] = makeStream(x, math.random(-height, height))
    end
    contentWidth, contentHeight = width, height
    lastDensity = SETTINGS.Density
end

local function callUI(name, ...)
    local fn = safeGet(ImGui, name)
    if type(fn) ~= "function" then return false end
    local args = {...}
    local mode = uiModes[name]
    local function invoke(withSelf)
        if withSelf then return pcall(fn, ImGui, unpack(args)) end
        return pcall(fn, unpack(args))
    end
    if mode ~= nil then
        local ok, a, b = invoke(mode)
        if ok then return true, a, b end
        uiModes[name] = nil
    end
    local ok, a, b = invoke(false)
    if ok then uiModes[name] = false; return true, a, b end
    ok, a, b = invoke(true)
    if ok then uiModes[name] = true; return true, a, b end
    return false
end

local function getPair(name)
    local ok, x, y = callUI(name)
    if not ok then return nil, nil end
    if type(x) == "number" and type(y) == "number" then return x, y end
    if type(x) == "table" or type(x) == "userdata" then
        local px = tonumber(safeGet(x, "x"))
        local py = tonumber(safeGet(x, "y"))
        if px and py then return px, py end
        if type(safeGet(x, 1)) == "number" and type(safeGet(x, 2)) == "number" then
            return x[1], x[2]
        end
    end
    return nil, nil
end

local function getDeltaTime(deltaTime)
    local dt = tonumber(deltaTime)
    if not dt or dt <= 0 then
        local ok, now = callUI("GetTime")
        if ok and type(now) == "number" then
            if lastTime then dt = now - lastTime end
            lastTime = now
        end
    end
    if not dt or dt <= 0 then dt = 1 / 60 end
    if dt > 0.05 then dt = 0.05 end
    return dt
end

local function updateStream(stream, dt, height)
    stream.y = stream.y + stream.speed * dt
    stream.refresh = stream.refresh + dt
    if stream.refresh >= CONFIG.GLYPH_REFRESH then
        stream.refresh = stream.refresh - CONFIG.GLYPH_REFRESH
        local changes = math.max(1, math.floor(stream.length * 0.2))
        for i = 1, changes do
            local index = math.random(1, stream.length)
            stream.glyphs[index] = randomGlyph()
        end
    end
    if stream.y - stream.length * CONFIG.LINE_HEIGHT > height then
        local replacement = makeStream(stream.x, -math.random(20, math.max(40, math.floor(height * 0.65))))
        stream.y = replacement.y
        stream.speed = replacement.speed
        stream.length = replacement.length
        stream.glyphs = replacement.glyphs
        stream.refresh = replacement.refresh
    end
end

local function callDraw(drawList, methodName, ...)
    if drawList ~= cachedDrawList then
        cachedDrawList = drawList
        drawModes = {}
        drawMethods = {}
        textCallMode = nil
        rectFillMode = nil
        textCallDiagnostic = {}
    end
    local method = drawMethods[methodName]
    if not method then
        method = safeGet(drawList, methodName)
        if type(method) ~= "function" then return false end
        drawMethods[methodName] = method
    end
    local args = {...}
    local mode = drawModes[methodName]
    local function invoke(withSelf)
        if withSelf then return pcall(method, drawList, unpack(args)) end
        return pcall(method, unpack(args))
    end
    if mode ~= nil then
        if invoke(mode) then return true end
        drawModes[methodName] = nil
    end
    if invoke(false) then drawModes[methodName] = false; return true end
    if invoke(true) then drawModes[methodName] = true; return true end
    return false
end

local function callAddText(drawList, x, y, color, text)
    if drawList ~= cachedDrawList then
        cachedDrawList = drawList
        drawModes = {}
        drawMethods = {}
        textCallMode = nil
        rectFillMode = nil
        textCallDiagnostic = {}
    end
    local method = drawMethods.AddText
    if not method then
        method = safeGet(drawList, "AddText")
        if type(method) ~= "function" then return false end
        drawMethods.AddText = method
    end
    local posMap = {x = x, y = y}
    local posArray = {x, y}
    local font
    local fontSize = 16
    local getFont = safeGet(ImGui, "GetFont")
    if type(getFont) == "function" then
        local ok, value = pcall(getFont)
        if ok then font = value end
    end
    local getFontSize = safeGet(ImGui, "GetFontSize")
    if type(getFontSize) == "function" then
        local ok, value = pcall(getFontSize)
        if ok and type(value) == "number" and value > 0 then fontSize = value end
    end
    local candidates = {
        {name = "pos-table/color/text", args = {posMap, color, text}, n = 3},
        {name = "pos-array/color/text", args = {posArray, color, text}, n = 3},
        {name = "font/size/pos-table/color/text", args = {font, fontSize, posMap, color, text}, n = 5},
        {name = "font/size/pos-array/color/text", args = {font, fontSize, posArray, color, text}, n = 5},
        {name = "x/y/color/text", args = {x, y, color, text}, n = 4}
    }
    local function invoke(candidate, withSelf)
        if withSelf then
            return pcall(method, drawList, unpack(candidate.args, 1, candidate.n))
        end
        return pcall(method, unpack(candidate.args, 1, candidate.n))
    end
    if textCallMode then
        local candidate = candidates[textCallMode.candidate]
        if candidate and invoke(candidate, textCallMode.withSelf) then return true end
        textCallMode = nil
    end
    for index, candidate in ipairs(candidates) do
        for _, withSelf in ipairs({false, true}) do
            local ok, err = invoke(candidate, withSelf)
            if ok then
                textCallMode = {candidate = index, withSelf = withSelf}
                return true
            end
            textCallDiagnostic[#textCallDiagnostic + 1] = candidate.name ..
                (withSelf and " + self: " or " + plain: ") .. tostring(err)
        end
    end
    return false
end

local function getDrawListByGetter(name)
    local getter = safeGet(ImGui, name)
    if type(getter) ~= "function" then return nil end
    local ok, dl = pcall(getter)
    if ok and dl ~= nil then return dl end
    ok, dl = pcall(getter, ImGui)
    if ok and dl ~= nil then return dl end
    return nil
end

local function acquireDrawList(px, py)
    local sources = {"GetBackgroundDrawList", "GetWindowDrawList", "GetForegroundDrawList"}
    for _, getter in ipairs(sources) do
        local dl = getDrawListByGetter(getter)
        if dl then
            if callAddText(dl, px, py, HEAD_COLOR, "") then
                drawListAvailable = true
                if not sourceLogged then
                    sourceLogged = true
                    log("Draw list source: " .. getter)
                end
                return dl, getter
            end
        end
    end
    return nil, nil
end

local function pushClip(dl, x1, y1, x2, y2)
    if callDraw(dl, "PushClipRect", x1, y1, x2, y2, true) then return true end
    if callDraw(dl, "PushClipRect", {x = x1, y = y1}, {x = x2, y = y2}, true) then return true end
    if callDraw(dl, "PushClipRect", x1, y1, x2, y2) then return true end
    return false
end

local function callAddRectFilled(drawList, x1, y1, x2, y2, color)
    if drawList ~= cachedDrawList then
        cachedDrawList = drawList
        drawModes = {}
        drawMethods = {}
        textCallMode = nil
        rectFillMode = nil
        textCallDiagnostic = {}
    end
    local method = drawMethods.AddRectFilled
    if not method then
        method = safeGet(drawList, "AddRectFilled")
        if type(method) ~= "function" then return false end
        drawMethods.AddRectFilled = method
    end
    local p1Map = {x = x1, y = y1}
    local p2Map = {x = x2, y = y2}
    local p1Arr = {x1, y1}
    local p2Arr = {x2, y2}
    local candidates = {
        {args = {p1Map, p2Map, color}, n = 3},
        {args = {p1Arr, p2Arr, color}, n = 3},
        {args = {x1, y1, x2, y2, color}, n = 5},
        {args = {p1Map, p2Map, color, 6.0}, n = 4},
        {args = {p1Arr, p2Arr, color, 6.0}, n = 4},
        {args = {x1, y1, x2, y2, color, 6.0}, n = 6},
        {args = {p1Map, p2Map, color, 0}, n = 4},
        {args = {p1Arr, p2Arr, color, 0}, n = 4},
        {args = {x1, y1, x2, y2, color, 0}, n = 6}
    }
    local function invoke(candidate, withSelf)
        if withSelf then
            return pcall(method, drawList, unpack(candidate.args, 1, candidate.n))
        end
        return pcall(method, unpack(candidate.args, 1, candidate.n))
    end
    if rectFillMode then
        local candidate = candidates[rectFillMode.candidate]
        if candidate and invoke(candidate, rectFillMode.withSelf) then return true end
        rectFillMode = nil
    end
    for index, candidate in ipairs(candidates) do
        for _, withSelf in ipairs({false, true}) do
            if invoke(candidate, withSelf) then
                rectFillMode = {candidate = index, withSelf = withSelf}
                return true
            end
        end
    end
    return false
end

local function RenderMatrixRain(deltaTime)
    if not rainActive then return end
    local ok, err = pcall(function()
        if type(ImGui) ~= "table" and type(ImGui) ~= "userdata" then return end
        local wx, wy = getPair("GetWindowPos")
        local ww, wh = getPair("GetWindowSize")
        wx = wx or CONFIG.WINDOW_X
        wy = wy or CONFIG.WINDOW_Y
        ww = ww or CONFIG.WINDOW_WIDTH
        wh = wh or CONFIG.WINDOW_HEIGHT
        local dl, source = acquireDrawList(wx, wy)
        if not dl then return end
        local clipped = false
        if source ~= "GetWindowDrawList" then
            clipped = pushClip(dl, wx, wy, wx + ww, wy + wh)
        end
        local bodyTop = wy + CONFIG.BODY_TOP
        local ox = wx + CONFIG.SIDE_PAD
        local oy = bodyTop + 2
        local cw = ww - CONFIG.SIDE_PAD * 2
        local ch = (wy + wh) - oy - CONFIG.BOTTOM_PAD
        if cw < 80 or ch < 60 then
            if clipped then callDraw(dl, "PopClipRect") end
            return
        end
        if callAddRectFilled(dl, wx, bodyTop, wx + ww, wy + wh, BG_COLOR) then
            rectDrawn = true
        end
        if cw ~= contentWidth or ch ~= contentHeight or #streams == 0 or SETTINGS.Density ~= lastDensity then
            buildStreams(math.floor(cw + 0.5), math.floor(ch + 0.5))
        end
        local dt = getDeltaTime(deltaTime) * SETTINGS.Speed
        local frac = math.min(SETTINGS.Opacity, 1.0)
        local passes = math.max(1, math.min(3, math.ceil(SETTINGS.Opacity)))
        for i = 1, #streams do
            local stream = streams[i]
            updateStream(stream, dt, ch)
            for row = 0, stream.length - 1 do
                local y = stream.y - row * CONFIG.LINE_HEIGHT
                if y >= 0 and y <= ch - CONFIG.LINE_HEIGHT then
                    local r, g, b, baseA
                    if row == 0 then
                        r, g, b, baseA = 190, 255, 205, 255
                    elseif row <= 2 then
                        r, g, b, baseA = 45, 255, 95, 220
                    elseif row <= math.floor(stream.length * 0.55) then
                        r, g, b, baseA = 0, 185, 65, 165
                    else
                        r, g, b, baseA = 0, 105, 38, 105
                    end
                    local color = glow(r, g, b, baseA * frac)
                    local gx, gy = ox + stream.x, oy + y
                    local glyph = stream.glyphs[row + 1]
                    for p = 1, passes do
                        callAddText(dl, gx, gy, color, glyph)
                    end
                end
            end
        end
        if clipped then callDraw(dl, "PopClipRect") end
    end)
    if not ok and not errorReported then
        errorReported = true
        rainActive = false
        log("Stopped: " .. tostring(err))
    end
end

function MatrixRainReady()
    return rainActive and drawListAvailable and rectDrawn
end

function PTHT_GUI(deltaTime)
    GUI_open = GUI_open == nil and true or GUI_open
    GUI_tab  = GUI_tab or "FARM"
    if MatrixRainReady() then pcall(function() ImGui.SetNextWindowBgAlpha(0) end) end
    local ok = ImGui.Begin("\xef\x94\xa1 PTHT - MythicalFist Version 1.5 <Edition VIP> \xef\x94\xa1")
    if not ok then ImGui.End(); return end
    RenderMatrixRain(deltaTime)
    local function commas(n)
        local s = tostring(math.floor(tonumber(n) or 0))
        local r = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        return (r:gsub("^,", ""))
    end
    local uname = Nick or "Guest"
    local okl, me = pcall(GetLocal)
    if okl and type(me) == "table" and type(me.name) == "string" and me.name ~= "" then
        uname = me.name:gsub("`(%S)", ""):match("%S+") or uname
    end
    ImGui.Text("\xef\x84\x98 Welcome Back " .. tostring(uname))
    local done  = tonumber(SprayUWS) or 0
    local total = tonumber(TotalPTHT) or 0
    local frac  = (total > 0) and (done / total) or 0
    frac = math.max(0, math.min(1, frac))
    local pct = math.floor(frac * 100 + 0.5)
    local overlay = string.format("%d%%  (%d / %d)", pct, done, total)
    local barDrawn = false
    if type(ImGui.ProgressBar) == "function" then
        barDrawn = pcall(function() ImGui.ProgressBar(frac, -1, 0, overlay) end)
    end
    if not barDrawn then
        local width  = 30
        local filled = math.floor(frac * width + 0.5)
        ImGui.Text("\xef\x82\x80 PTHT [" .. string.rep("#", filled) .. string.rep("-", width - filled) .. "] " .. overlay)
    end
    ImGui.Text(string.format("\xef\x81\x98 Done: %d%%   \xef\x89\x92 Remaining: %d%%", pct, 100 - pct))
    local gems = 0
    local okp, pi = pcall(Windows and GetPlayerInfo or GetPlayerItems)
    if okp and type(pi) == "table" then gems = tonumber(pi.gems) or 0 end
    local uwsN, cloverN, songN = 0, 0, 0
    pcall(function()
        uwsN    = inv(12600) or 0
        cloverN = inv(528) or 0
        songN   = inv(1056) or 0
    end)
    ImGui.Text(string.format("\xef\x8e\xa5 Gems: %s   \xef\x96\xbd UWS: %d  |  \xef\x81\xac Clover: %d   \xef\x95\xa4 Songpyeon: %d", commas(gems), uwsN, cloverN, songN))
    local wname = "-"
    local wsize = "-"
    local okw, w = pcall(GetWorld)
    if okw and type(w) == "table" then
        if type(w.name) == "string" and w.name ~= "" then wname = w.name end
        local ww = tonumber(w.width) or 0
        local wh = tonumber(w.height) or 0
        if ww > 0 and wh > 0 then wsize = ww .. "x" .. wh end
    end
    local ping = tonumber(CurrentPing) or 0
    if ping == 0 then
        local okc2, c2 = pcall(GetClient)
        if okc2 and type(c2) == "table" then
            local p2 = tonumber(c2.ping)
            if p2 and p2 > 0 then ping = p2; CurrentPing = p2 end
        end
    end
    local connText = ConnectionStatus or "Unknown"
    if connText == "Disconnected" and ScriptRunning then connText = "Reconnecting" end
    local magCount = (type(Mag) == "table") and #Mag or 0
    ImGui.Text(string.format("\xef\x87\xab Net: %s   \xef\x82\xac World: %s   \xef\x81\xb6 Mag: %d   \xef\x8c\x9e Size: %s", connText:upper(), wname, magCount, wsize))
    ImGui.Separator()
    if ImGui.Button(GUI_tab == "FARM"    and "\xef\x93\x98 [FARM]"    or "\xef\x93\x98 FARM")    then GUI_tab = "FARM"    end; ImGui.SameLine()
    if ImGui.Button(GUI_tab == "PATH"    and "\xef\x93\x97 [PATH]"    or "\xef\x93\x97 PATH")    then GUI_tab = "PATH"    end; ImGui.SameLine()
    if ImGui.Button(GUI_tab == "UWS"     and "\xef\x96\xbd [UWS]"     or "\xef\x96\xbd UWS")     then GUI_tab = "UWS"     end; ImGui.SameLine()
    if ImGui.Button(GUI_tab == "RESPAWN" and "\xef\x88\x9e [RESPAWN]" or "\xef\x88\x9e RESPAWN") then GUI_tab = "RESPAWN" end; ImGui.SameLine()
    if ImGui.Button(GUI_tab == "WEBHOOK" and "\xef\x87\x98 [WEBHOOK]" or "\xef\x87\x98 WEBHOOK") then GUI_tab = "WEBHOOK" end; ImGui.SameLine()
    if ImGui.Button(GUI_tab == "SYSTEM"  and "\xef\x87\x9e [SYSTEM]"  or "\xef\x87\x9e SYSTEM")  then GUI_tab = "SYSTEM"  end; ImGui.SameLine()
    if ImGui.Button(GUI_tab == "CONFIG"  and "\xef\x81\xbc [CONFIG]"  or "\xef\x81\xbc CONFIG")  then GUI_tab = "CONFIG"  end
    ImGui.Separator()
    if GUI_tab == "FARM" then
        ImGui.Text("\xef\x93\x98 Seed & Background")
        local chSeed, newSeed = ImGui.InputInt("\xef\x81\xac SeedID", SeedID or 16149)
        if chSeed then SeedID = newSeed end
        local chBg, newBg = ImGui.InputInt("\xef\x80\x89 BackgroundID", BackgroundID or 0)
        if chBg then BackgroundID = newBg end
        local chVp, newVp = ImGui.Checkbox("\xef\x8c\xb8 VerticalPlant", VerticalPlant == nil and true or VerticalPlant)
        if chVp then VerticalPlant = newVp end
        ImGui.Separator()
        ImGui.Text("\xef\x8f\x85 Positions")
        local chPlantY, newPlantY = ImGui.InputInt("\xef\x81\x81 PlantY", PlantY or 0)
        if chPlantY then PlantY = math.max(0, newPlantY) end
        if ImGui.Button("\xef\x81\x9b Save PlantY from Current") then
            if GetLocal and GetLocal().pos then
                PlantY = GetLocal().pos.y // 32
                TextOverlay("`2[MythicalFist] PlantY saved: " .. tostring(PlantY))
            else
                TextOverlay("`4[MythicalFist] Cannot read local position")
            end
        end
        ImGui.Separator()
        ImGui.Text("\xef\x8b\xb2 PTHT Count & Timing")
        local chSc, newSc = ImGui.InputInt("\xef\x81\x8b StartCount", StartCount or 0)
        if chSc then StartCount = math.max(0, newSc); SprayUWS = StartCount; PTHT = StartCount end
        local chTot, newTot = ImGui.InputInt("\xef\x84\x9e TotalPTHT", TotalPTHT or 0)
        if chTot then TotalPTHT = math.max(0, newTot) end
        local chDp, newDp = ImGui.InputInt("\xef\x89\x91 DelayPlant (ms)", DelayPlant or 65)
        if chDp then DelayPlant = math.max(0, newDp) end
        local chDh, newDh = ImGui.InputInt("\xef\x89\x93 DelayHarvest (ms)", DelayHarvest or 200)
        if chDh then DelayHarvest = math.max(0, newDh) end
        ImGui.Separator()
        ImGui.Text("\xef\x9b\x9e Hand & Miss Tree")
        local chMray, newMray = ImGui.Checkbox("\xef\x83\xa7 UseMRAY", UseMRAY == nil and true or UseMRAY)
        if chMray then UseMRAY = newMray end
        ImGui.Text("\xef\x81\x9a Recommended MissTree: 1000")
        local chMiss, newMiss = ImGui.InputInt("\xef\x86\xbb MissTree", MissTree or 1000)
        if chMiss then MissTree = math.max(0, newMiss) end
        local chConsume, newConsume = ImGui.Checkbox("\xef\x95\xa4 Consume Lucky & Songpyeon", ConsumeLucky == nil and false or ConsumeLucky)
        if chConsume then ConsumeLucky = newConsume end
    elseif GUI_tab == "PATH" then
        ImGui.Text("\xef\x93\x97 FindPath Timing")
        local chDfp, newDfp = ImGui.InputInt("\xef\x80\x97 Delay Path", DelayPath or 50)
        if chDfp then DelayPath = math.max(0, newDfp) end
        local chMsp, newMsp = ImGui.InputInt("\xef\x89\x92 Delay Long Path", DelayLongPath or 100)
        if chMsp then DelayLongPath = math.max(0, newMsp) end
        local chMr, newMr = ImGui.InputInt("\xef\x85\x80 Max Radius", MaxRadius or 10)
        if chMr then MaxRadius = math.max(0, newMr) end
    elseif GUI_tab == "UWS" then
        ImGui.Text("\xef\x96\xbd UWS Setting")
        local chUws, newUws = ImGui.Checkbox("\xef\x83\xa7 UseUWS", UseUWS == nil and false or UseUWS)
        if chUws then UseUWS = newUws end
        local chDu, newDu = ImGui.InputInt("\xef\x80\x97 DelayUWS (ms)", DelayUWS or 10500)
        if chDu then DelayUWS = math.max(0, newDu) end
        ImGui.Separator()
        ImGui.Text("\xef\x81\xba Auto Take UWS")
        local chTake, newTake = ImGui.Checkbox("\xef\x80\x99 TakeUWS", TakeUWS == nil and false or TakeUWS)
        if chTake then TakeUWS = newTake end
        local chVending, newVending = ImGui.Checkbox("\xef\x95\x8e Use Vending", UseVending == nil and false or UseVending)
        if chVending then UseVending = newVending end
        local chVex, newVex = ImGui.InputInt("\xef\x81\xbe VendingX", VendingX or 0)
        if chVex then VendingX = math.max(0, newVex) end
        local chVey, newVey = ImGui.InputInt("\xef\x81\xbd VendingY", VendingY or 0)
        if chVey then VendingY = math.max(0, newVey) end
        if ImGui.Button("\xef\x81\x9b Save Vending Position from Current") then
            if GetLocal and GetLocal().pos then
                VendingX = GetLocal().pos.x // 32
                VendingY = GetLocal().pos.y // 32
                TextOverlay("`2[MythicalFist] Vending position saved")
            else
                TextOverlay("`4[MythicalFist] Cannot read local position")
            end
        end
    elseif GUI_tab == "RESPAWN" then
        ImGui.Text("\xef\x88\x9e Auto Respawn (With CheckPoint XY)")
        ImGui.Text("\xef\x81\xb1 note: turn off modfly")
        local chRespawn, newRespawn = ImGui.Checkbox("\xef\x80\x9e AutoRespawn", AutoRespawn == nil and false or AutoRespawn)
        if chRespawn then AutoRespawn = newRespawn end
        local chPox, newPox = ImGui.InputInt("\xef\x81\xbe PointX", PointX or 0)
        if chPox then PointX = math.max(0, newPox) end
        local chPoy, newPoy = ImGui.InputInt("\xef\x81\xbd PointY", PointY or 0)
        if chPoy then PointY = math.max(0, newPoy) end
        if ImGui.Button("\xef\x81\x9b Save CheckPoint Position from Current") then
            if GetLocal and GetLocal().pos then
                PointX = GetLocal().pos.x // 32
                PointY = GetLocal().pos.y // 32
                TextOverlay("`2[MythicalFist] Checkpoint position saved")
            else
                TextOverlay("`4[MythicalFist] Cannot read local position")
            end
        end
    elseif GUI_tab == "WEBHOOK" then
        ImGui.Text("\xef\x87\x98 Webhook Setting")
        local chWeb, newWeb = ImGui.Checkbox("\xef\x83\xb3 Enable WebhookPTHT", WebhookPTHT == nil and true or WebhookPTHT)
        if chWeb then WebhookPTHT = newWeb end
        local chWu, newWu = ImGui.InputText("\xef\x83\x81 Webhook URL", WebhookUrl or "", 256)
        if chWu then WebhookUrl = newWu end
        local chDid, newDid = ImGui.InputText("\xef\x87\xba Discord ID (mention)", tostring(DiscordID or 0), 256)
        if chDid then DiscordID = newDid end
    elseif GUI_tab == "SYSTEM" then
        ImGui.Text("\xef\x87\x9e Other Setting")
        local chMirror, newMirror = ImGui.Checkbox("\xef\x83\x80 SecondAcc (2acc)", MirrorPlant == nil and false or MirrorPlant)
        if chMirror then UseUWS = false; MirrorPlant = newMirror end
        local chRadio, newRadio = ImGui.Checkbox("\xef\x80\x81 Radio", Radio == nil and false or Radio)
        if chRadio then Radio = newRadio end
        local chLonely, newLonely = ImGui.Checkbox("\xef\x81\xb0 Lonely", Lonely == nil and false or Lonely)
        if chLonely then Lonely = newLonely; CheckLonely = (Lonely and 1) or 0 end
        local chAntilag, newAntilag = ImGui.Checkbox("\xef\x8f\xbd AntiLag (Reduce Lag)", AntiLag == nil and false or AntiLag)
        if chAntilag then AntiLag = newAntilag; ActiveLag() end
        local chAutobuy, newAutobuy = ImGui.Checkbox("\xef\x81\xba AutoBuyCheats", AutoBuyCheats == nil and true or AutoBuyCheats)
        if chAutobuy then AutoBuyCheats = newAutobuy end
    elseif GUI_tab == "CONFIG" then
        if ImGui.Button("\xef\x83\x87 Save")     then SaveConfig(ConfigPath) end; ImGui.SameLine()
        if ImGui.Button("\xef\x81\xbc Load")     then LoadConfig(ConfigPath) end; ImGui.SameLine()
        if ImGui.Button("\xef\x83\xa2 Defaults") then ResetDefaults()        end
        ImGui.Separator()
        ImGui.Text("\xef\x85\x9c Config File")
        local chPath, newPath = ImGui.InputText("##configpath", ConfigPath or "", 256)
        if chPath then ConfigPath = newPath end
        ImGui.Separator()
        ImGui.Text("\xef\x84\x89 Device")
        local chAnd, newAnd = ImGui.Checkbox("\xef\x8f\x8d Android", Android or false)
        if chAnd then Android = newAnd end
        ImGui.SameLine()
        local chWin, newWin = ImGui.Checkbox("\xef\x84\x88 Windows", Windows or false)
        if chWin then Windows = newWin end
    end
    ImGui.Separator()
    if not ScriptRunning then
        if ImGui.Button("\xef\x81\x8b START PTHT") then
            StopRequested = false
            ScriptRunning = true
            ApplyGUI()
            RunThread(function() StartPTHT() end)
        end
    else
        if ImGui.Button("\xef\x81\x8d STOP PTHT") then
            ScriptRunning = false
            StopRequested = true
            RemoveHooks()
            AddHook("OnDraw", "PTHT_GUI", PTHT_GUI)
            LogToConsole("`9[MythicalFist] `4Stopped. All farming activity halted.")
        end
    end
    ImGui.Text("\xef\x85\x9c Config: " .. tostring(ConfigPath) .. "   \xef\x81\x81 PlantY: " .. tostring(PlantY or "-"))
    ImGui.End()
end

AddHook("OnDraw", "PTHT_GUI", PTHT_GUI)
RefreshLockedNick()
LoadConfig(ConfigPath)
StartConnectionMonitor()
