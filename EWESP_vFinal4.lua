-- Eastern War ESP Hub vFinal4 — Not Yet. style + debug
-- Place ID: 16740784399 | Only tab: ESP
-- vFinal4: patrón directo (como vFinal2 que funcionaba) + estilo NotYet + debug prints

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local localPlayer = Players.LocalPlayer

print("[EWESP vFinal4] Iniciando script...")

-- ===== PALETA NOTYET =====
local NEON_COLOR = Color3.fromRGB(0, 220, 255)
local DANGER_COLOR = Color3.fromRGB(255, 86, 104)
local COLOR = {
	window = Color3.fromRGB(15, 16, 24),
	sidebar = Color3.fromRGB(11, 12, 19),
	card = Color3.fromRGB(24, 26, 38),
	cardSoft = Color3.fromRGB(31, 34, 49),
	tab = Color3.fromRGB(20, 22, 33),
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
}

-- ===== SCREENGUI SEGURO =====
local function getScreenGuiSafe()
	print("[EWESP vFinal4] getScreenGuiSafe() llamado")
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
			print("[EWESP vFinal4] ScreenGui en CoreGui")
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
			print("[EWESP vFinal4] ScreenGui en PlayerGui (fallback)")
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
		print("[EWESP vFinal4] ScreenGui en Workspace (fallback final)")
		return sg
	end
	error("No se pudo crear ScreenGui")
end

local uiGui = getScreenGuiSafe()
print("[EWESP vFinal4] uiGui obtenido: " .. tostring(uiGui and uiGui.Name or "nil"))

-- ===== VENTANA PRINCIPAL =====
print("[EWESP vFinal4] Creando MainFrame...")
local MainFrame = Instance.new("Frame")
MainFrame.Name = "EasternWarESP"
MainFrame.Size = UDim2.fromOffset(420, 560)
MainFrame.Position = UDim2.new(0.5, -210, 0.5, -280)
MainFrame.BackgroundColor3 = COLOR.window
MainFrame.BackgroundTransparency = WINDOW_TRANSPARENCY
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = uiGui
MainFrame.Visible = true
print("[EWESP vFinal4] MainFrame creado. Visible=" .. tostring(MainFrame.Visible) .. " Padre=" .. tostring(MainFrame.Parent and MainFrame.Parent.Name or "nil"))

-- Esquinas
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = MainFrame

-- Stroke neon
local stroke = Instance.new("UIStroke")
stroke.Color = NEON_COLOR
stroke.Thickness = 1
stroke.Transparency = 0.85
stroke.Parent = MainFrame

-- Barra de título
print("[EWESP vFinal4] Creando TitleBar...")
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 44)
TitleBar.BackgroundColor3 = COLOR.sidebar
TitleBar.BackgroundTransparency = SIDEBAR_TRANSPARENCY
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 14)
titleCorner.Parent = TitleBar

-- Acento neon
local accent = Instance.new("Frame")
accent.Name = "Accent"
accent.Size = UDim2.fromOffset(3, 26)
accent.Position = UDim2.new(0, 12, 0.5, -13)
accent.BackgroundColor3 = NEON_COLOR
accent.BorderSizePixel = 0
accent.Parent = TitleBar
local accentCorner = Instance.new("UICorner")
accentCorner.CornerRadius = UDim.new(1, 0)
accentCorner.Parent = accent

-- Título
local titleText = Instance.new("TextLabel")
titleText.Name = "Title"
titleText.Position = UDim2.fromOffset(24, 0)
titleText.Size = UDim2.new(1, -110, 1, 0)
titleText.BackgroundTransparency = 1
titleText.Font = Enum.Font.GothamBold
titleText.Text = "Eastern War ESP"
titleText.TextColor3 = COLOR.text
titleText.TextSize = 15
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = TitleBar

-- Botón minimizar
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "Minimize"
minimizeBtn.Position = UDim2.new(1, -72, 0.5, -13)
minimizeBtn.Size = UDim2.fromOffset(26, 26)
minimizeBtn.BackgroundColor3 = COLOR.card
minimizeBtn.BackgroundTransparency = 0.4
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Text = "–"
minimizeBtn.TextColor3 = COLOR.textMuted
minimizeBtn.TextSize = 16
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.AutoButtonColor = false
minimizeBtn.Parent = TitleBar
local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minimizeBtn

-- Botón cerrar
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "Close"
closeBtn.Position = UDim2.new(1, -40, 0.5, -13)
closeBtn.Size = UDim2.fromOffset(26, 26)
closeBtn.BackgroundColor3 = DANGER_COLOR
closeBtn.BackgroundTransparency = 0.85
closeBtn.BorderSizePixel = 0
closeBtn.Text = "×"
closeBtn.TextColor3 = COLOR.textMuted
closeBtn.TextSize = 18
closeBtn.Font = Enum.Font.GothamBold
closeBtn.AutoButtonColor = false
closeBtn.Parent = TitleBar
local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

-- Contenido scrollable
print("[EWESP vFinal4] Creando Content...")
local content = Instance.new("ScrollingFrame")
content.Name = "Content"
content.Position = UDim2.fromOffset(0, 44)
content.Size = UDim2.new(1, 0, 1, -44)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 6
content.ScrollBarImageColor3 = NEON_COLOR
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.Parent = MainFrame

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8)
pad.PaddingBottom = UDim.new(0, 8)
pad.PaddingLeft = UDim.new(0, 12)
pad.PaddingRight = UDim.new(0, 12)
pad.Parent = content

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)
layout.Parent = content

-- ===== FÁBRICA DE SECCIONES =====
local function createSection(name, parent)
	local section = Instance.new("Frame")
	section.Size = UDim2.new(1, 0, 0, 24)
	section.BackgroundTransparency = 1
	section.Parent = parent
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamSemibold
	label.Text = name:upper()
	label.TextColor3 = COLOR.textDim
	label.TextSize = 10
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = section
	return section
end

-- ===== TOGGLE PILL =====
local function createToggle(title, key, parent)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 36)
	row.BackgroundColor3 = COLOR.card
	row.BackgroundTransparency = 0.05
	row.BorderSizePixel = 0
	row.Parent = parent
	local rowCorner = Instance.new("UICorner")
	rowCorner.CornerRadius = UDim.new(0, 10)
	rowCorner.Parent = row
	local rowStroke = Instance.new("UIStroke")
	rowStroke.Color = COLOR.textDim
	rowStroke.Thickness = 1
	rowStroke.Transparency = 0.85
	rowStroke.Parent = row

	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromOffset(14, 0)
	label.Size = UDim2.new(1, -110, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Gotham
	label.Text = title
	label.TextColor3 = COLOR.textSoft
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local btn = Instance.new("TextButton")
	btn.Position = UDim2.new(1, -86, 0.5, -12)
	btn.Size = UDim2.fromOffset(72, 24)
	btn.BackgroundColor3 = ESP[key] and NEON_COLOR or COLOR.tab
	btn.BackgroundTransparency = ESP[key] and 0.15 or 0.4
	btn.BorderSizePixel = 0
	btn.Text = ESP[key] and "ON" or "OFF"
	btn.TextColor3 = ESP[key] and COLOR.text or COLOR.textMuted
	btn.TextSize = 11
	btn.Font = Enum.Font.GothamBold
	btn.AutoButtonColor = false
	btn.Parent = row
	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	btnCorner.Parent = btn

	btn.MouseButton1Click:Connect(function()
		ESP[key] = not ESP[key]
		btn.Text = ESP[key] and "ON" or "OFF"
		btn.BackgroundColor3 = ESP[key] and NEON_COLOR or COLOR.tab
		btn.BackgroundTransparency = ESP[key] and 0.15 or 0.4
		btn.TextColor3 = ESP[key] and COLOR.text or COLOR.textMuted
	end)
	return row
end

-- ===== COLOR PICKER =====
local function createColorPicker(title, key, parent)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 36)
	row.BackgroundColor3 = COLOR.card
	row.BackgroundTransparency = 0.05
	row.BorderSizePixel = 0
	row.Parent = parent
	local rowCorner = Instance.new("UICorner")
	rowCorner.CornerRadius = UDim.new(0, 10)
	rowCorner.Parent = row
	local rowStroke = Instance.new("UIStroke")
	rowStroke.Color = COLOR.textDim
	rowStroke.Thickness = 1
	rowStroke.Transparency = 0.85
	rowStroke.Parent = row

	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromOffset(14, 0)
	label.Size = UDim2.new(1, -110, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Gotham
	label.Text = title
	label.TextColor3 = COLOR.textSoft
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local box = Instance.new("TextButton")
	box.Position = UDim2.new(1, -86, 0.5, -12)
	box.Size = UDim2.fromOffset(72, 24)
	box.BackgroundColor3 = ESP[key]
	box.BackgroundTransparency = 0.15
	box.BorderSizePixel = 0
	box.Text = "Color"
	box.TextColor3 = COLOR.text
	box.TextSize = 11
	box.Font = Enum.Font.GothamBold
	box.AutoButtonColor = false
	box.Parent = row
	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 8)
	boxCorner.Parent = box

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
createSection("Generales", content)
createToggle("ESP Enabled", "Enabled", content)
createToggle("Cuadros", "Box", content)
createToggle("Nombres", "Name", content)
createToggle("Distancia", "Distance", content)
createToggle("Salud", "Health", content)
createToggle("Check de equipo", "TeamCheck", content)
createToggle("Rastreadores", "Tracers", content)

createSection("Avanzado", content)
createToggle("Cuadros llenos", "BoxFilled", content)

createSection("Colores", content)
createColorPicker("Color Cuadros", "BoxColor", content)
createColorPicker("Color Nombres", "TextColor", content)
createColorPicker("Color Rastreadores", "TracerColor", content)

-- Slider distancia máxima
local sliderRow = Instance.new("Frame")
sliderRow.Size = UDim2.new(1, 0, 0, 36)
sliderRow.BackgroundColor3 = COLOR.card
sliderRow.BackgroundTransparency = 0.05
sliderRow.BorderSizePixel = 0
sliderRow.Parent = content
local sliderCorner = Instance.new("UICorner")
sliderCorner.CornerRadius = UDim.new(0, 10)
sliderCorner.Parent = sliderRow
local sliderStroke = Instance.new("UIStroke")
sliderStroke.Color = COLOR.textDim
sliderStroke.Thickness = 1
sliderStroke.Transparency = 0.85
sliderStroke.Parent = sliderRow

local sliderLabel = Instance.new("TextLabel")
sliderLabel.Position = UDim2.fromOffset(14, 0)
sliderLabel.Size = UDim2.new(1, -110, 1, 0)
sliderLabel.BackgroundTransparency = 1
sliderLabel.Font = Enum.Font.Gotham
sliderLabel.Text = "Distancia máxima: " .. ESP.MaxDistance .. "m"
sliderLabel.TextColor3 = COLOR.textSoft
sliderLabel.TextSize = 12
sliderLabel.TextXAlignment = Enum.TextXAlignment.Left
sliderLabel.Parent = sliderRow

local sliderBtn = Instance.new("TextButton")
sliderBtn.Position = UDim2.new(1, -86, 0.5, -12)
sliderBtn.Size = UDim2.fromOffset(72, 24)
sliderBtn.BackgroundColor3 = COLOR.tab
sliderBtn.BackgroundTransparency = 0.4
sliderBtn.BorderSizePixel = 0
sliderBtn.Text = "Cambiar"
sliderBtn.TextColor3 = COLOR.textMuted
sliderBtn.TextSize = 11
sliderBtn.Font = Enum.Font.GothamBold
sliderBtn.AutoButtonColor = false
sliderBtn.Parent = sliderRow
local sliderBtnCorner = Instance.new("UICorner")
sliderBtnCorner.CornerRadius = UDim.new(0, 8)
sliderBtnCorner.Parent = sliderBtn

sliderBtn.MouseButton1Click:Connect(function()
	ESP.MaxDistance = ESP.MaxDistance + 200
	if ESP.MaxDistance > 5000 then ESP.MaxDistance = 100 end
	sliderLabel.Text = "Distancia máxima: " .. ESP.MaxDistance .. "m"
end)

-- Footer
local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, 0, 0, 16)
footer.BackgroundTransparency = 1
footer.Font = Enum.Font.Gotham
footer.Text = "Not Yet. Hub • Eastern War ESP"
footer.TextColor3 = COLOR.textDim
footer.TextSize = 10
footer.TextXAlignment = Enum.TextXAlignment.Center
footer.Parent = content

-- ===== MINIMIZAR / CERRAR =====
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		MainFrame.Size = UDim2.fromOffset(420, 44)
		content.Visible = false
		minimizeBtn.Text = "+"
	else
		MainFrame.Size = UDim2.fromOffset(420, 560)
		content.Visible = true
		minimizeBtn.Text = "–"
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
end)

-- ===== ARRASTRAR =====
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
	box.Visible = false; box.Color = ESP.BoxColor; box.Thickness = 1; box.Filled = false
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
					local size = Vector2.new(1000/pos.Z, 1500/pos.Z)
					local topLeft = Vector2.new(pos.X - size.X/2, pos.Y - size.Y/2)
					if ESP.Box then
						o.box.Size = size; o.box.Position = topLeft; o.box.Color = ESP.BoxColor; o.box.Visible = true
					else o.box.Visible = false end
					if ESP.Name or ESP.Distance or ESP.Health then
						local text = ""
						if ESP.Name then text = player.Name end
						if ESP.Distance then text = text .. " [" .. math.floor(dist) .. "m]" end
						if ESP.Health then text = text .. " HP:" .. math.floor(hum.Health) end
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

print("[EWESP vFinal4] Loaded - UI visible automáticamente (estilo NotYet)")