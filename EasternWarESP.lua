-- Eastern War ESP Hub (Not Yet. interface, no keysystem)
-- Place ID: 16740784399
-- Only tab: ESP (modifiable by user)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local function getCoreGui()
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		return coreGui
	end
	-- Fallback: PlayerGui
	local Players = game:GetService("Players")
	local lplr = Players.LocalPlayer
	if lplr and lplr:IsA("Player") then
		return lplr:WaitForChild("PlayerGui")
	end
	return nil
end

local CoreGui = getCoreGui()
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

-- ===== UI (Simple interface) =====
local ESPFrame = Instance.new("Frame")
ESPFrame.Name = "EasternWarESP"
ESPFrame.Size = UDim2.new(0, 300, 0, 400)
ESPFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
ESPFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ESPFrame.BackgroundTransparency = 0.5
ESPFrame.BorderSizePixel = 0

-- Try CoreGui first, then PlayerGui fallback
local success = pcall(function()
	ESPFrame.Parent = CoreGui
end)
if not success then
	-- Fallback to PlayerGui if CoreGui fails
	local playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	if playerGui then
		ESPFrame.Parent = playerGui
	end
end

ESPFrame.Visible = true -- Ya no necesitas presionar nada, aparece directo

-- Title
local Title = Instance.new("TextLabel")
Title.Text = "Eastern War ESP"
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 14
Title.BackgroundTransparency = 1
Title.Parent = ESPFrame

-- Content
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, 0, 1, -30)
Content.Position = UDim2.new(0, 0, 30, 0)
Content.BackgroundTransparency = 1
Content.Parent = ESPFrame

-- Toggle buttons
local function createToggle(title, flag, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.BackgroundTransparency = 1
    frame.Parent = Content
    
    local label = Instance.new("TextLabel")
    label.Text = title
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.BackgroundTransparency = 1
    label.Parent = frame
    
    local toggle = Instance.new("TextButton")
    toggle.Text = "OFF"
    toggle.Size = UDim2.new(0.3, 0, 1, 0)
    toggle.Position = UDim2.new(0.7, 0, 0, 0)
    toggle.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggle.Font = Enum.Font.Gotham
    toggle.TextSize = 10
    toggle.Parent = frame
    
    toggle.MouseButton1Click:Connect(function()
        flag = not flag
        toggle.Text = flag and "ON" or "OFF"
        toggle.BackgroundColor3 = flag and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(100, 100, 100)
        if callback then callback(flag) end
    end)
    
    return frame
end

-- Create toggles
createToggle("ESP Enabled", ESP.Enabled, function(v) ESP.Enabled = v end)
createToggle("Boxes", ESP.Box, function(v) ESP.Box = v end)
createToggle("Names", ESP.Name, function(v) ESP.Name = v end)
createToggle("Distance", ESP.Distance, function(v) ESP.Distance = v end)
createToggle("Health", ESP.Health, function(v) ESP.Health = v end)
createToggle("Team Check", ESP.TeamCheck, function(v) ESP.TeamCheck = v end)
createToggle("Tracers", ESP.Tracers, function(v) ESP.Tracers = v end)

-- Slider
local SliderFrame = Instance.new("Frame")
SliderFrame.Size = UDim2.new(1, 0, 0, 50)
SliderFrame.BackgroundTransparency = 1
SliderFrame.Parent = Content

local SliderLabel = Instance.new("TextLabel")
SliderLabel.Text = "Max Distance: " .. ESP.MaxDistance
SliderLabel.Size = UDim2.new(1, 0, 0, 20)
SliderLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
SliderLabel.Font = Enum.Font.Gotham
SliderLabel.TextSize = 12
SliderLabel.BackgroundTransparency = 1
SliderLabel.Parent = SliderFrame

local Slider = Instance.new("TextButton")
Slider.Text = "→"
Slider.Size = UDim2.new(1, 0, 0, 30)
Slider.Position = UDim2.new(0, 0, 20, 0)
Slider.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
Slider.TextColor3 = Color3.fromRGB(255, 255, 255)
Slider.Font = Enum.Font.Gotham
Slider.TextSize = 14
Slider.Parent = SliderFrame

Slider.MouseButton1Click:Connect(function()
    local newDist = ESP.MaxDistance + 100
    if newDist > 5000 then newDist = 100 end
    ESP.MaxDistance = newDist
    SliderLabel.Text = "Max Distance: " .. ESP.MaxDistance
end)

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
        pcal(function() o.tracer:Remove() end)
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