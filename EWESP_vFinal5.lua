-- Eastern War ESP Hub vFinal5 — Tabs estilo NotYet Hub con blur, snow, cursor y rank
-- Place ID: 16740784399 | Only tab: ESP (configurable por el usuario)
-- UI idéntico al NotYet Hub: background texture, snowflakes, cursor gatito, blur, rango

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local localPlayer = Players.LocalPlayer

-- ===== PALETA NOTYET =====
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
}

-- ===== UTILIDADES (new/ tween idénticos al NotYet Hub) =====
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

-- ===== EFECTO BLUR (NotYet style) =====
local BlurEffect = new("BlurEffect", {
	Name = "EWESP_Blur",
	Size = 0,
	Enabled = true,
	Parent = Lighting,
})

-- ===== NIEVE SUAVE (NotYet style) =====
local SnowflakesContainer = new("Folder", {
	Name = "EWESP_SnowflakesContainer",
	Parent = uiGui,
})

local maxSnowflakes = 35
local activeSnowflakes = {}

local function createSnowflake()
	local flakeSize = math.random(5, 15)
	local snowBase = new("Frame", {
		Name = "SnowflakeBase",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(flakeSize, flakeSize),
		Position = UDim2.new(math.random(), 0, -0.1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = math.random(35, 72) / 100,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = SnowflakesContainer,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	new("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.7, 0.7),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = snowBase,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	table.insert(activeSnowflakes, {
		Instance = snowBase,
		Speed = math.random(20, 65),
		SwaySpeed = math.random(2, 5),
		SwayWidth = math.random(2, 6) / 100,
		StartX = snowBase.Position.X.Scale,
		Time = math.random() * 10,
	})
end

for _ = 1, maxSnowflakes do
	createSnowflake()
end

local function setSnowVisible(visible)
	for _, flake in ipairs(activeSnowflakes) do
		if flake.Instance then
			flake.Instance.Visible = visible
		end
	end
end

setSnowVisible(true)

-- ===== CURSOR PERSONALIZADO (cruz estilo gatito) =====
UserInputService.MouseIconEnabled = false

local CustomCursor = new("Frame", {
	Name = "EWESP_CustomCursor",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(14, 14),
	BackgroundTransparency = 1,
	ZIndex = 100,
	Parent = uiGui,
})

local cursorScale = new("UIScale", { Scale = 1, Parent = CustomCursor })

local function createCursorPart(name, size, position)
	return new("Frame", {
		Name = name,
		Size = size,
		Position = position,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		Parent = CustomCursor,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		new("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 1,
			Transparency = 0,
		}),
	})
end

createCursorPart("Top", UDim2.new(0, 2, 0, 5), UDim2.new(0.5, -1, 0, 0))
createCursorPart("Bottom", UDim2.new(0, 2, 0, 5), UDim2.new(0.5, -1, 1, -5))
createCursorPart("Left", UDim2.new(0, 5, 0, 2), UDim2.new(0, 0, 0.5, -1))
createCursorPart("Right", UDim2.new(0, 5, 0, 2), UDim2.new(1, -5, 0.5, -1))

local function pulseCursor()
	cursorScale.Scale = 0.7
	tween(cursorScale, { Scale = 1 }, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

-- Pulse cada segundo
task.spawn(function()
	while uiGui.Parent do
		pulseCursor()
		task.wait(1)
	end
end)

-- Gatito giratorio pequeño (como NotYet)
local rotatingKitten = new("ImageLabel", {
	Name = "RotatingKitten",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, -200), -- arriba en la ventana principal, visible
	Size = UDim2.fromOffset(32, 32),
	BackgroundTransparency = 1,
	Image = "rbxassetid://15771263443", -- imagen del gatito de NotYet Hub
	ZIndex = 3,
	Parent = MainFrame,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

local kittenRotation = 0
task.spawn(function()
	while uiGui.Parent and MainFrame.Parent do
		kittenRotation = kittenRotation + 1
		rotatingKitten.Rotation = kittenRotation
		task.wait(0.016)
	end
end)

-- ===== VENTANA PRINCIPAL =====
local MainFrame = new("Frame", {
	Name = "EasternWarESP",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(460, 520),
	BackgroundColor3 = COLOR.window,
	BackgroundTransparency = WINDOW_TRANSPARENCY,
	BorderSizePixel = 0,
	Active = true,
	Parent = uiGui,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 14) }),
	new("UIStroke", { Color = NEON_COLOR, Thickness = 1, Transparency = 0.85 }),
	new("ImageLabel", {
		Name = "BackgroundTexture",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = "rbxassetid://125646906535297",
		ImageTransparency = 0.82,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 1,
	}),
})

local hubScale = new("UIScale", { Scale = 1, Parent = MainFrame })

MainFrame.Visible = true

-- Barra de título idéntica a NotYet Hub
local TitleBar = new("Frame", {
	Name = "TitleBar",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 0),
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundColor3 = COLOR.sidebar,
	BackgroundTransparency = SIDEBAR_TRANSPARENCY,
	BorderSizePixel = 0,
	Parent = MainFrame,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 14) }),
})

new("Frame", {
	Name = "Accent",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, -13),
	Size = UDim2.fromOffset(3, 26),
	BackgroundColor3 = NEON_COLOR,
	BorderSizePixel = 0,
	Parent = TitleBar,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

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

-- Botón cerrar
local closeBtn = new("TextButton", {
	Name = "Close",
	AnchorPoint = Vector2.new(0, 0.5),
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
	Parent = MainFrame,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
})

closeBtn.MouseEnter:Connect(function()
	tween(closeBtn, { BackgroundTransparency = 0.4, TextColor3 = Color3.fromRGB(255, 255, 255) }, 0.12)
end)
closeBtn.MouseLeave:Connect(function()
	tween(closeBtn, { BackgroundTransparency = 0.85, TextColor3 = COLOR.textMuted }, 0.12)
end)
closeBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
end)

-- ===== SIDEBAR + CONTENT =====
local sidebarWidth = 110
local Sidebar = new("Frame", {
	Name = "Sidebar",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.new(0, 0, 0, 44),
	Size = UDim2.new(0, sidebarWidth, 1, -44),
	BackgroundColor3 = COLOR.sidebar,
	BackgroundTransparency = SIDEBAR_TRANSPARENCY,
	BorderSizePixel = 0,
	Parent = MainFrame,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 10) }),
})

local ContentArea = new("Frame", {
	Name = "ContentArea",
	Position = UDim2.new(0, sidebarWidth, 0, 44),
	Size = UDim2.new(1, -sidebarWidth, 1, -44),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Parent = MainFrame,
})

-- ===== PESTAÑAS REALIDAS (ESP / Colores / Ajustes) =====
local tabButtons = {}
local tabContents = {}
local activeTab = nil

local function switchTab(name)
	if activeTab == name then return end
	if tabButtons[activeTab] then
		tween(tabButtons[activeTab], { BackgroundColor3 = COLOR.tab, TextColor3 = COLOR.textMuted }, 0.15)
	end
	if tabButtons[name] then
		tween(tabButtons[name], { BackgroundColor3 = COLOR.tabActive, TextColor3 = NEON_COLOR }, 0.15)
	end
	for _, content in pairs(tabContents) do
		content.Visible = false
	end
	if tabContents[name] then
		tabContents[name].Visible = true
	end
	activeTab = name
end

local tabNames = { "ESP", "Colores", "Ajustes" }
local yPos = 10

for i, tabName in ipairs(tabNames) do
	local btn = new("TextButton", {
		Name = "Tab_" .. tabName,
		Position = UDim2.new(0, 12, 0, yPos),
		Size = UDim2.new(1, -24, 0, 34),
		BackgroundColor3 = (i == 1) and COLOR.tabActive or COLOR.tab,
		BorderSizePixel = 0,
		Text = tabName,
		TextColor3 = (i == 1) and NEON_COLOR or COLOR.textMuted,
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		Parent = Sidebar,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 8) }),
	})
	tabButtons[tabName] = btn
	btn.MouseButton1Click:Connect(function()
		switchTab(tabName)
	end)

	local content = new("Frame", {
		Name = "Content_" .. tabName,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = (i == 1),
		Parent = ContentArea,
	}, {
		new("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
	})
	tabContents[tabName] = content

	yPos = yPos + 42
end

-- ===== FÁBRICA DE TOGGLE (pestana ESP) =====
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
		btn.BackgroundColor3 = ESP[key] and NEON_COLOR or COLOR.tab
		btn.BackgroundTransparency = ESP[key] and 0.15 or 0.4
		btn.TextColor3 = ESP[key] and COLOR.text or COLOR.textMuted
	end)
	return row
end

-- ===== FÁBRICA DE COLOR PICKER (pestana Colores) =====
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

-- ===== PESTAÑA ESP =====
local espTab = tabContents["ESP"]

new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamSemibold,
	Text = "VISUAL",
	TextColor3 = COLOR.textDim,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = espTab,
})

createToggle("ESP Enabled", "Enabled", espTab)
createToggle("Cuadros", "Box", espTab)
createToggle("Nombres", "Name", espTab)
createToggle("Distancia", "Distance", espTab)
createToggle("Salud", "Health", espTab)
createToggle("Check de equipo", "TeamCheck", espTab)
createToggle("Rastreadores", "Tracers", espTab)

-- ===== PESTAÑA COLORES =====
local colTab = tabContents["Colores"]

new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamSemibold,
	Text = "COLORES",
	TextColor3 = COLOR.textDim,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = colTab,
})

createColorPicker("Color Cuadros", "BoxColor", colTab)
createColorPicker("Color Nombres", "TextColor", colTab)
createColorPicker("Color Rastreadores", "TracerColor", colTab)

-- ===== PESTAÑA AJUSTES =====
local ajTab = tabContents["Ajustes"]

new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamSemibold,
	Text = "CONFIG",
	TextColor3 = COLOR.textDim,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = ajTab,
})

local distRow = new("Frame", {
	Size = UDim2.new(1, 0, 0, 36),
	BackgroundColor3 = COLOR.card,
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	Parent = ajTab,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 10) }),
	new("UIStroke", { Color = COLOR.textDim, Thickness = 1, Transparency = 0.85 }),
})

new("TextLabel", {
	Position = UDim2.fromOffset(14, 0),
	Size = UDim2.new(1, -110, 1, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Distancia máxima",
	TextColor3 = COLOR.textSoft,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = distRow,
})

local distBtn = new("TextButton", {
	Position = UDim2.new(1, -86, 0.5, -12),
	Size = UDim2.fromOffset(72, 24),
	BackgroundColor3 = COLOR.tab,
	BackgroundTransparency = 0.4,
	BorderSizePixel = 0,
	Text = ESP.MaxDistance .. "m",
	TextColor3 = COLOR.textMuted,
	TextSize = 11,
	Font = Enum.Font.GothamBold,
	AutoButtonColor = false,
	Parent = distRow,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
})

distBtn.MouseButton1Click:Connect(function()
	ESP.MaxDistance = ESP.MaxDistance + 200
	if ESP.MaxDistance > 5000 then ESP.MaxDistance = 100 end
	distBtn.Text = ESP.MaxDistance .. "m"
end)

new("TextLabel", {
	Size = UDim2.new(1, 0, 0, 16),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Not Yet. Hub • Eastern War ESP",
	TextColor3 = COLOR.textDim,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Center,
	Parent = ajTab,
})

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
		end)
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

-- ===== RENDER ESP (Drawing.new) =====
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
					local size = Vector2.new(
						ESP.BoxFilled and 2000/pos.Z or 1000/pos.Z,
						ESP.BoxFilled and 3000/pos.Z or 1500/pos.Z
					)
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

print("[EWESP vFinal5] Loaded - UI con pestañas estilo NotYet (blur, snow, cursor, kitten, rank info)")