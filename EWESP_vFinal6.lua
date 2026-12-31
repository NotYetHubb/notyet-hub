-- Eastern War ESP Hub vFinal6 — hitechy UI (FPS bar + Hotkeys panel) sobre vFinal5
-- Place ID: 16740784399 | Solo ESP tab

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local localPlayer = Players.LocalPlayer

local NEON_COLOR = Color3.fromRGB(0, 220, 255)
local DANGER_COLOR = Color3.fromRGB(255, 86, 104)
local COLOR = {
	window = Color3.fromRGB(15, 16, 24),
	sidebar = Color3.fromRGB(11, 12, 19),
	card = Color3.fromRGB(24, 26, 38),
	cardHover = Color3.fromRGB(32, 36, 53),
	cardSoft = Color3.fromRGB(31, 34, 49),
	tab = Color3.fromRGB(20, 22, 33),
	tabActive = Color3.fromRGB(27, 35, 54),
	text = Color3.fromRGB(240, 243, 252),
	textSoft = Color3.fromRGB(196, 203, 222),
	textMuted = Color3.fromRGB(120, 128, 154),
	textDim = Color3.fromRGB(88, 95, 118),
}

local WINDOW_TRANSPARENCY = 0.1
local SIDEBAR_TRANSPARENCY = 0.22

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
	BoxFilled = false,
}

local function new(className, props, children)
	local obj = Instance.new(className)
	for key, value in pairs(props) do
		if key ~= "Parent" then
			obj[key] = value
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = obj
		end
	end
	if props.Parent then
		obj.Parent = props.Parent
	end
	return obj
end

local function tween(obj, props, time, style, direction)
	pcall(function()
		TweenService:Create(obj, TweenInfo.new(time or 0.15, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), props):Play()
	end)
end

local function getScreenGuiSafe()
	local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if ok and coreGui then
		local sg = Instance.new("ScreenGui")
		sg.Name = "EWESP_ScreenGui"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 1000
		sg.Enabled = true
		local okP = pcall(function() sg.Parent = coreGui end)
		if okP and sg.Parent == coreGui then return sg end
		sg:Destroy()
	end
	ok, coreGui = pcall(function() return localPlayer:WaitForChild("PlayerGui", 2) end)
	if ok and coreGui then
		local sg = Instance.new("ScreenGui")
		sg.Name = "EWESP_ScreenGui"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 1000
		sg.Enabled = true
		local okP = pcall(function() sg.Parent = coreGui end)
		if okP and sg.Parent == coreGui then return sg end
		sg:Destroy()
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "EWESP_ScreenGui"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 1000
	local okP = pcall(function() sg.Parent = game:GetService("Workspace") end)
	if okP and sg.Parent then return sg end
	error("No se pudo crear ScreenGui")
end

local uiGui = getScreenGuiSafe()

-- ===== VENTANA PRINCIPAL =====
local MainFrame = new("Frame", {
	Name = "EasternWarESP",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(460, 560),
	BackgroundColor3 = COLOR.window,
	BackgroundTransparency = WINDOW_TRANSPARENCY,
	BorderSizePixel = 0,
	Active = true,
	Parent = uiGui,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 14) }),
	new("UIStroke", { Color = NEON_COLOR, Thickness = 1, Transparency = 0.85 }),
})

MainFrame.Visible = true

-- Title bar
local TitleBar = new("Frame", {
	Name = "TitleBar",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 0),
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundColor3 = COLOR.sidebar,
	BackgroundTransparency = SIDEBAR_TRANSPARENCY,
	BorderSizePixel = 0,
	Parent = MainFrame,
}, { new("UICorner", { CornerRadius = UDim.new(0, 14) }) })

new("Frame", {
	Name = "Accent",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, -13),
	Size = UDim2.fromOffset(3, 26),
	BackgroundColor3 = NEON_COLOR,
	BorderSizePixel = 0,
	Parent = TitleBar,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })

new("TextLabel", {
	Name = "Title",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromOffset(24, 0),
	Size = UDim2.new(1, -110, 1, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "Eastern War ESP",
	TextColor3 = COLOR.text,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = TitleBar,
})

-- ===== FPS STATUS BAR (hitechy) =====
local FpsBar = new("Frame", {
	Name = "FpsBar",
	Position = UDim2.new(0, 8, 0, 50),
	Size = UDim2.new(1, -16, 0, 24),
	BackgroundColor3 = Color3.fromRGB(43, 44, 48),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	Parent = MainFrame,
}, { new("UICorner", { CornerRadius = UDim.new(0, 4) }) })

local FpsLabel = new("TextLabel", {
	Name = "FpsLabel",
	Position = UDim2.fromOffset(8, 0),
	Size = UDim2.new(0.5, -8, 1, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.Arial,
	Text = "FPS: 0",
	TextColor3 = Color3.fromRGB(249, 250, 252),
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = FpsBar,
})

local StatusLabel = new("TextLabel", {
	Name = "StatusLabel",
	Position = UDim2.new(0.5, 0, 0, 0),
	Size = UDim2.new(0.5, -8, 1, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.Arial,
	Text = "Status: Active",
	TextColor3 = Color3.fromRGB(249, 250, 252),
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = FpsBar,
})

task.spawn(function()
	local last = tick()
	local frames = 0
	while uiGui.Parent do
		frames = frames + 1
		local now = tick()
		if now - last >= 1 then
			FpsLabel.Text = "FPS: " .. frames
			frames = 0
			last = now
		end
		RunService.RenderStepped:Wait()
	end
end)

-- ===== HOTKEYS PANEL (hitechy) =====
local HotkeysPanel = new("Frame", {
	Name = "HotkeysPanel",
	Position = UDim2.new(0, 8, 0, 82),
	Size = UDim2.new(1, -16, 1, -90),
	BackgroundColor3 = Color3.fromRGB(43, 44, 48),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	Parent = MainFrame,
}, { new("UICorner", { CornerRadius = UDim.new(0, 4) }) })

local HotkeysTitle = new("TextLabel", {
	Name = "HotkeysTitle",
	Position = UDim2.fromOffset(8, 4),
	Size = UDim2.new(1, -16, 0, 20),
	BackgroundTransparency = 1,
	Font = Enum.Font.Arial,
	Text = "Hotkeys",
	TextColor3 = Color3.fromRGB(249, 250, 252),
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = HotkeysPanel,
})

local ScrollFrame = new("ScrollingFrame", {
	Name = "ScrollFrame",
	Position = UDim2.fromOffset(4, 28),
	Size = UDim2.new(1, -8, 1, -32),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ScrollBarThickness = 4,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Parent = HotkeysPanel,
}, {
	new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	}),
})

local function createToggleRow(name, key, holdKey, toggleKey)
	local row = new("TextButton", {
		Name = name .. "Row",
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundColor3 = Color3.fromRGB(43, 44, 48),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Parent = ScrollFrame,
	})

	new("TextLabel", {
		Name = "HoldLabel",
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(0, 40, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Arial,
		Text = "Hold",
		TextColor3 = Color3.fromRGB(249, 250, 252),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})

	new("TextLabel", {
		Name = "NameLabel",
		Position = UDim2.fromOffset(54, 0),
		Size = UDim2.new(1, -120, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Arial,
		Text = name,
		TextColor3 = Color3.fromRGB(249, 250, 252),
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})

	local indicator = new("Frame", {
		Name = "Indicator",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(1, -72, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.fromRGB(43, 44, 48),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Parent = row,
	}, { new("UICorner", { CornerRadius = UDim.new(0, 2) }) })

	new("ImageLabel", {
		Name = "Check",
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/Topbar/On.png",
		Parent = indicator,
	})

	new("TextLabel", {
		Name = "KeybindLabel",
		Position = UDim2.new(1, -56, 0, 0),
		Size = UDim2.new(0, 50, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Arial,
		Text = toggleKey,
		TextColor3 = Color3.fromRGB(249, 250, 252),
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})

	row.MouseButton1Click:Connect(function()
		if key and ESP[key] ~= nil then
			ESP[key] = not ESP[key]
		end
	end)
	return row
end

createToggleRow("ESP Enabled", "Enabled", nil, "F1")
createToggleRow("Box", "Box", nil, "F2")
createToggleRow("Names", "Name", nil, "F3")
createToggleRow("Distance", "Distance", nil, "F4")
createToggleRow("Health", "Health", nil, "F5")
createToggleRow("Team Check", "TeamCheck", nil, "F6")
createToggleRow("Tracers", "Tracers", nil, "F7")
createToggleRow("Max Distance", nil, nil, "F8")

-- ===== RENDER ESP =====
local espObjects = {}

local function createESP(player)
	if player == localPlayer then return end
	local box = Drawing.new("Square")
	box.Visible = false
	box.Color = ESP.BoxColor
	box.Thickness = 1
	box.Filled = ESP.BoxFilled
	local name = Drawing.new("Text")
	name.Visible = false
	name.Color = ESP.TextColor
	name.Size = 11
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
					local size = Vector2.new(1000/pos.Z, 1500/pos.Z)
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
						o.name.Position = Vector2.new(pos.X, topLeft.Y - 14)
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

print("[EWESP vFinal6] Loaded - hitechy UI (FPS bar + Hotkeys panel)")