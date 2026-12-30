-- Eastern War ESP Hub (Not Yet. interface, no keysystem)
-- Place ID: 16740784399
-- Only tab: ESP (modifiable by user)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local localPlayer = Players.LocalPlayer

-- ===== ESP SETTINGS =====
local ESP = {
    Enabled = true,
    Box = true,
    Name = true,
    Distance = true,
    Health = true,
    TeamCheck = true,
    Tracers = false,
    BoxColor = Color3.fromRGB(255, 50, 50),
    TracerColor = Color3.fromRGB(255, 255, 255),
    TextColor = Color3.fromRGB(255, 255, 255),
    MaxDistance = 1000,
}

-- ===== UI (Not Yet. style) =====
local Beta = loadstring(game:HttpGet("https://pastefy.app/KPMAsWwO/raw"))():init("Alexx/Beta", { title = "Eastern War ESP", config_name = "EasternWarESP", width = 420, height = 360, resizable = false })
Beta:set_version("buyer")

local uiStroke = Beta.__window.main:FindFirstChildOfClass("UIStroke")
if uiStroke then uiStroke.Color = Color3.fromRGB(255, 50, 50) end

local espTab = Beta:Tab({ Title = "ESP", Icon = "rbxassetid://10734950326" })

espTab:Toggle({ Title = "ESP Enabled", Flag = "EspEnabled", Value = ESP.Enabled, Callback = function(v) ESP.Enabled = v end })
espTab:Toggle({ Title = "Boxes", Flag = "EspBoxes", Value = ESP.Box, Callback = function(v) ESP.Box = v end })
espTab:Toggle({ Title = "Names", Flag = "EspNames", Value = ESP.Name, Callback = function(v) ESP.Name = v end })
espTab:Toggle({ Title = "Distance", Flag = "EspDistance", Value = ESP.Distance, Callback = function(v) ESP.Distance = v end })
espTab:Toggle({ Title = "Health", Flag = "EspHealth", Value = ESP.Health, Callback = function(v) ESP.Health = v end })
espTab:Toggle({ Title = "Team Check", Flag = "EspTeamCheck", Value = ESP.TeamCheck, Callback = function(v) ESP.TeamCheck = v end })
espTab:Toggle({ Title = "Tracers", Flag = "EspTracers", Value = ESP.Tracers, Callback = function(v) ESP.Tracers = v end })
espTab:Slider({ Title = "Max Distance", Flag = "EspMaxDist", Value = ESP.MaxDistance, Min = 100, Max = 5000, Step = 50, Callback = function(v) ESP.MaxDistance = v end })

-- ===== ESP RENDER =====
local espObjects = {}

local function createESP(player)
    if player == localPlayer then return end
    local box = Drawing.new("Square")
    box.Visible = false
    box.Color = ESP.BoxColor
    box.Thickness = 1
    box.Filled = false

    local name = Drawing.new("Text")
    name.Visible = false
    name.Color = ESP.TextColor
    name.Size = 13
    name.Center = true
    name.Outline = true

    local tracer = Drawing.new("Line")
    tracer.Visible = false
    tracer.Color = ESP.TracerColor
    tracer.Thickness = 1

    espObjects[player] = { box = box, name = name, tracer = tracer }
end

local function removeESP(player)
    local o = espObjects[player]
    if o then
        pcall(function() o.box:Remove() end)
        pcall(function() o.name:Remove() end)
        pcall(function() o.tracer:Remove() end)
        espObjects[player] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

RunService.RenderStepped:Connect(function()
    if not ESP.Enabled then
        for _, o in pairs(espObjects) do
            o.box.Visible = false
            o.name.Visible = false
            o.tracer.Visible = false
        end
        return
    end

    local cam = workspace.CurrentCamera
    if not cam then return end

    for player, o in pairs(espObjects) do
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 then
            local pos, onScreen = cam:WorldToViewportPoint(hrp.Position)
            local dist = (cam.CFrame.Position - hrp.Position).Magnitude

            if onScreen and dist <= ESP.MaxDistance then
                if ESP.TeamCheck and player.Team == localPlayer.Team then
                    o.box.Visible = false
                    o.name.Visible = false
                    o.tracer.Visible = false
                else
                    local size = Vector2.new(2000 / pos.Z, 3000 / pos.Z)
                    local topLeft = Vector2.new(pos.X - size.X/2, pos.Y - size.Y/2)

                    if ESP.Box then
                        o.box.Size = size
                        o.box.Position = topLeft
                        o.box.Color = ESP.BoxColor
                        o.box.Visible = true
                    else
                        o.box.Visible = false
                    end

                    if ESP.Name or ESP.Distance or ESP.Health then
                        local text = ""
                        if ESP.Name then text = player.Name end
                        if ESP.Distance then text = text .. " [" .. math.floor(dist) .. "m]" end
                        if ESP.Health then text = text .. " HP:" .. math.floor(hum.Health) end
                        o.name.Text = text
                        o.name.Position = Vector2.new(pos.X, topLeft.Y - 16)
                        o.name.Color = ESP.TextColor
                        o.name.Visible = true
                    else
                        o.name.Visible = false
                    end

                    if ESP.Tracers then
                        o.tracer.From = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y)
                        o.tracer.To = Vector2.new(pos.X, pos.Y)
                        o.tracer.Color = ESP.TracerColor
                        o.tracer.Visible = true
                    else
                        o.tracer.Visible = false
                    end
                end
            else
                o.box.Visible = false
                o.name.Visible = false
                o.tracer.Visible = false
            end
        else
            o.box.Visible = false
            o.name.Visible = false
            o.tracer.Visible = false
        end
    end
end)

print("[Eastern War ESP] Loaded")
