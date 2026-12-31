-- Eastern War ESP Hub vFinal3 — Not Yet. style (visual idéntico al hub)
-- Place ID: 16740784399 | Only tab: ESP (configurable por el usuario)
-- vFinal3: UI rediseñada con el mismo look & feel que NotYet Hub
--   • Colores COLOR (window/sidebar/card/text) + NEON cyan
--   • Gotham fonts, UICorner 10/14, UIStroke sutil
--   • Toggles tipo pill con ON/OFF y color neon
--   • Drag, minimizar, cerrar

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local localPlayer = Players.LocalPlayer

-- ===== PALETA NOTYET =====
local NEON_COLOR = Color3.fromRGB(0, 220, 255)
local DANGER_COLOR = Color3.fromRGB(255, 86, 104)
local SUCCESS_COLOR = Color3.fromRGB(64, 214, 142)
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

-- ===== UTILIDADES =====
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
	BoxFilled = false,
	DistanceFormat = "m",
	HealthFormat = "num",
}

-- ===== SCREENGUI SEGURO =====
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
		if okP and sg.Parent == coreGui then
			print("[Eastern War ESP] ScreenGui en CoreGui")
			return sg
		end
		sg:Destroy()
	end
	ok, coreGui = pcall(function() return localPlayer:WaitForChild("PlayerGui", 2) end)
	if ok and coreGui then
		local sg = Instance.new("ScreenGui")
		sg.Name = "EWESP_ScreenGui"
		sg.ResetOnSpawn = false
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 1000
		local okP = pcall(function() sg.Parent = coreGui end)
		if okP and sg.Parent == coreGui then
			print("[Eastern War ESP] ScreenGui en PlayerGui (fallback)")
			return sg
		end
		sg:Destroy()
	end
	local sg = Instance.new("ScreenGui")
	sg.Name = "EWESP_ScreenGui"
	sg.ResetOnSpawn = false
	sg.IgnoreGuiInset = true
	sg.DisplayOrder = 1000
	local okP = pcall(function() sg.Parent = game:GetService("Workspace") end)
	if okP and sg.Parent then
		print("[Eastern War ESP] ScreenGui en Workspace (fallback final)")
		return sg
	end
	error("No se pudo crear ScreenGui")
end

local uiGui = getScreenGuiSafe()

-- ===== VENTANA PRINCIPAL (estilo NotYet) =====
local MainFrame = new("Frame", {
	Name = "EasternWarESP",
	Size = UDim2.fromOffset(420, 560),
	Position = UDim2.new(0.5, -210, 0.5, -280),
	BackgroundColor3 = COLOR.window,
	BackgroundTransparency = WINDOW_TRANSPARENCY,
	BorderSizePixel = 0,
	Active = true,
	Draggable = true,
	Parent = uiGui,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 14) }),
	new("UIStroke", { Color = NEON_COLOR, Thickness = 1, Transparency = 0.85 }),
})
MainFrame.Visible = true

-- Barra de título
local TitleBar = new("Frame", {
	Name = "TitleBar",
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundColor3 = COLOR.sidebar,
	BackgroundTransparency = SIDEBAR_TRANSPARENCY,
	BorderSizePixel = 0,
	Parent = MainFrame,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 14) }),
})

-- Acento neon en la izquierda del título
new("Frame", {
	Name = "Accent",
	Size = UDim2.fromOffset(3, 26),
	Position = UDim2.new(0, 12, 0.5, -13),
	BackgroundColor3 = NEON_COLOR,
	BorderSizePixel = 0,
	Parent = TitleBar,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

local TitleText = new("TextLabel", {
	Name = "Title",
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

-- Botón minimizar
local MinimizeButton = new("TextButton", {
	Name = "Minimize",
	Position = UDim2.new(1, -72, 0.5, -13),
	Size = UDim2.fromOffset(26, 26),
	BackgroundColor3 = COLOR.card,
	BackgroundTransparency = 0.4,
	BorderSizePixel = 0,
	Text = "–",
	TextColor3 = COLOR.textMuted,
	TextSize = 16,
	Font = Enum.Font.GothamBold,
	AutoButtonColor = false,
	Parent = TitleBar,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
})

-- Botón cerrar
local CloseButton = new("TextButton", {
	Name = "Close",
	Position = UDim2.new(1, -40, 0.5, -13),
	Size = UDim2.fromOffset(26, 26),
	BackgroundColor3 = DANGER_COLOR,
	BackgroundTransparency = 0.85,
	BorderSizePixel = 0,
	Text = "×",
	TextColor3 = COLOR.textMuted,
	TextSize = 18,
	Font = Enum.Font.GothamBold,
	AutoButtonColor = false,
	Parent = TitleBar,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
})

CloseButton.MouseEnter:Connect(function()
	tween(CloseButton, { BackgroundTransparency = 0.4, TextColor3 = Color3.fromRGB(255, 255, 255) }, 0.12)
end)
CloseButton.MouseLeave:Connect(function()
	tween(CloseButton, { BackgroundTransparency = 0.85, TextColor3 = COLOR.textMuted }, 0.12)
end)
MinimizeButton.MouseEnter:Connect(function()
	tween(MinimizeButton, { BackgroundTransparency = 0.1, TextColor3 = COLOR.text }, 0.12)
end)
MinimizeButton.MouseLeave:Connect(function()
	tween(MinimizeButton, { BackgroundTransparency = 0.4, TextColor3 = COLOR.textMuted }, 0.12)
end)

-- Contenido scrollable
local Content = new("ScrollingFrame", {
	Name = "Content",
	Position = UDim2.fromOffset(0, 44),
	Size = UDim2.new(1, 0, 1, -44),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = NEON_COLOR,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	Parent = MainFrame,
})
new("UIPadding", {
	PaddingTop = UDim.new(0, 8),
	PaddingBottom = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 12),
	PaddingRight = UDim.new(0, 12),
	Parent = Content,
})
new("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
	Parent = Content,
})

-- ===== FÁBRICA DE SECCIONES =====
local function createSection(name, parent)
	local section = new("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = name:upper(),
		TextColor3 = COLOR.textDim,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = section,
	})
	return section
end

-- ===== TOGGLE PILL (estilo NotYet) =====
local function createToggle(title, key, parent)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Parent = parent,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = COLOR.textDim, Thickness = 1, Transparency = 0.85 }),
	})

	new("TextLabel", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = title,
		TextColor3 = COLOR.textSoft,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})

	local btn = new("TextButton", {
		Position = UDim2.new(1, -86, 0.5, -12),
		Size = UDim2.fromOffset(72, 24),
		BackgroundColor3 = ESP[key] and NEON_COLOR or COLOR.tab,
		BackgroundTransparency = ESP[key] and 0.15 or 0.4,
		BorderSizePixel = 0,
		Text = ESP[key] and "ON" or "OFF",
		TextColor3 = ESP[key] and COLOR.text or COLOR.textMuted,
		TextSize = 11,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Parent = row,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 8) }),
	})

	btn.MouseButton1Click:Connect(function()
		ESP[key] = not ESP[key]
		btn.Text = ESP[key] and "ON" or "OFF"
		tween(btn, {
			BackgroundColor3 = ESP[key] and NEON_COLOR or COLOR.tab,
			BackgroundTransparency = ESP[key] and 0.15 or 0.4,
			TextColor3 = ESP[key] and COLOR.text or COLOR.textMuted,
		}, 0.15)
	end)
	return row
end

-- ===== COLOR PICKER (estilo NotYet) =====
local function createColorPicker(title, key, parent)
	local row = new("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Parent = parent,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = COLOR.textDim, Thickness = 1, Transparency = 0.85 }),
	})

	new("TextLabel", {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -110, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = title,
		TextColor3 = COLOR.textSoft,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})

	local box = new("TextButton", {
		Position = UDim2.new(1, -86, 0.5, -12),
		Size = UDim2.fromOffset(72, 24),
		BackgroundColor3 = ESP[key],
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Text = "Color",
		TextColor3 = COLOR.text,
		TextSize = 11,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Parent = row,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 8) }),
		new("UIStroke", { Color = COLOR.textDim, Thickness = 1, Transparency = 0.7 }),
	})

	box.MouseButton1Click:Connect(function()
		local newC = box.BackgroundColor3 == Color3.fromRGB(255, 50, 50)
			and Color3.fromRGB(50, 255, 100)
			or Color3.fromRGB(255, 50, 50)
		box.BackgroundColor3 = newC
		ESP[key] = newC
	end)
	return row
end

-- ===== SECCIONES =====
createSection("Generales", Content)
createToggle("ESP Enabled", "Enabled", Content)
createToggle("Cuadros", "Box", Content)
createToggle("Nombres", "Name", Content)
createToggle("Distancia", "Distance", Content)
createToggle("Salud", "Health", Content)
createToggle("Check de equipo", "TeamCheck", Content)
createToggle("Rastreadores", "Tracers", Content)

createSection("Avanzado", Content)
createToggle("Cuadros llenos", "BoxFilled", Content)

createSection("Colores", Content)
createColorPicker("Color Cuadros", "BoxColor", Content)
createColorPicker("Color Nombres", "TextColor", Content)
createColorPicker("Color Rastreadores", "TracerColor", Content)

-- Slider de distancia máxima
local sliderRow = new("Frame", {
	Size = UDim2.new(1, 0, 0, 36),
	BackgroundColor3 = COLOR.card,
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	Parent = Content,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 10) }),
	new("UIStroke", { Color = COLOR.textDim, Thickness = 1, Transparency = 0.85 }),
})

local sliderLabel = new("TextLabel", {
	Position = UDim2.fromOffset(14, 0),
	Size = UDim2.new(1, -110, 1, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Distancia máxima: " .. ESP.MaxDistance .. "m",
	TextColor3 = COLOR.textSoft,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = sliderRow,
})

local sliderBtn = new("TextButton", {
	Position = UDim2.new(1, -86, 0.5, -12),
	Size = UDim2.fromOffset(72, 24),
	BackgroundColor3 = COLOR.tab,
	BackgroundTransparency = 0.4,
	BorderSizePixel = 0,
	Text = "Cambiar",
	TextColor3 = COLOR.textMuted,
	TextSize = 11,
	Font = Enum.Font.GothamBold,
	AutoButtonColor = false,
	Parent = sliderRow,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
})

sliderBtn.MouseButton1Click:Connect(function()
	ESP.MaxDistance = ESP.MaxDistance + 200
	if ESP.MaxDistance > 5000 then ESP.MaxDistance = 100 end
	sliderLabel.Text = "Distancia máxima: " .. ESP.MaxDistance .. "m"
end)

-- Footer
new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Not Yet. Hub • Eastern War ESP",
	TextColor3 = COLOR.textDim,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = Content,
})

-- ===== MINIMIZAR / CERRAR =====
local minimized = false
MinimizeButton.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		tween(MainFrame, {Size = UDim2.fromOffset(420, 44)}, 0.2)
		Content.Visible = false
		MinimizeButton.Text = "+"
	else
		tween(MainFrame, {Size = UDim2.fromOffset(420, 560)}, 0.2)
		Content.Visible = true
		MinimizeButton.Text = "–"
	end
end)

CloseButton.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
end)

-- ===== ARRASTRAR VENTANA =====
local dragging = false
local dragStart, startPos, dragInput = nil, nil, nil

TitleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

TitleBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		dragInput = input
	end
end)

TitleBar.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

-- ===== RENDER ESP =====
local espObjects = {}

local function createESP(player)
	if player == localPlayer then return end
	local box = Drawing.new("Square")
	box.Visible = false; box.Color = ESP.BoxColor; box.Thickness = 1; box.Filled = ESP.BoxFilled
	local name = Drawing.new("Text")
	name.Visible = false; name.Color = ESP.TextColor; name.Size = 11; name.Center = true; name.Outline = true
	local tracer = Drawing.new("Line")
	tracer.Visible = false; tracer.Color = ESP.TracerColor; tracer.Thickness = 1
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
			o.box.Visible = false; o.name.Visible = false; o.tracer.Visible = false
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
					o.box.Visible = false; o.name.Visible = false; o.tracer.Visible = false
				else
					local size = Vector2.new(
						ESP.BoxFilled and 2000/pos.Z or 1000/pos.Z,
						ESP.BoxFilled and 3000/pos.Z or 1500/pos.Z
					)
					local topLeft = Vector2.new(pos.X - size.X/2, pos.Y - size.Y/2)
					if ESP.Box then
						o.box.Size = size; o.box.Position = topLeft; o.box.Color = ESP.BoxColor; o.box.Visible = true
					else o.box.Visible = false end
					if ESP.Name or ESP.Distance or ESP.Health then
						local text = ""
						if ESP.Name then text = player.Name end
						if ESP.Distance then
							local d = ESP.DistanceFormat == "km" and (dist/1000).."km" or math.floor(dist).."m"
							text = text .. " [" .. d .. "]"
						end
						if ESP.Health then
							local hp = ESP.HealthFormat == "num" and math.floor(hum.Health) or "Alive"
							text = text .. " HP:" .. hp
						end
						o.name.Text = text; o.name.Position = Vector2.new(pos.X, topLeft.Y - 14)
						o.name.Color = ESP.TextColor; o.name.Visible = true
					else o.name.Visible = false end
					if ESP.Tracers then
						o.tracer.From = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y)
						o.tracer.To = Vector2.new(pos.X, pos.Y); o.tracer.Color = ESP.TracerColor; o.tracer.Visible = true
					else o.tracer.Visible = false end
				end
			else
				o.box.Visible = false; o.name.Visible = false; o.tracer.Visible = false
			end
		else
			o.box.Visible = false; o.name.Visible = false; o.tracer.Visible = false
		end
	end
end)

print("[Eastern War ESP vFinal3] Loaded - UI visible automáticamente (estilo NotYet)")
print("[Eastern War ESP vFinal3] Frame=" .. tostring(MainFrame.Name) .. " Visible=" .. tostring(MainFrame.Visible))