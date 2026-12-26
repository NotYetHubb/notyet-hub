--[[
	Not Yet. Rancheria v1.0 — Interfaz estilo Not Yet. Hub
	============================================================
	• Misma interfaz que Not Yet. Hub: ventana arrastrable con blur,
	  nieve, cursor personalizado, reloj de 12 horas, gatito giratorio
	  y de fondo, sidebar translúcida y apertura / cierre con RightShift.
	• Sin keysystem y sin pestaña de Scripts.
	• Conserva las funciones del script base de Rancheria:
	  Zonas de captura, Movimiento (vuelo, salto infinito, velocidad,
	  noclip), Cámara (FOV), Visuals, Jugadores y Skill (Hitbox).
	============================================================
	Atajo: RightShift abre / cierra el menú.
--]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local player = LocalPlayer
local UIS = UserInputService

-- ============================================================
-- CONFIGURACIÓN GENERAL
-- ============================================================
local SCRIPT_VERSION = "1.0"

local FRAME_WIDTH = 760
local FRAME_HEIGHT = 408
local SIDEBAR_WIDTH = 210
local BLUR_SIZE = 12

-- Paleta de colores (la misma de Not Yet. Hub)
local NEON_COLOR = Color3.fromRGB(0, 220, 255)
local SNOW_COLOR = Color3.fromRGB(235, 243, 255)
local SUCCESS_COLOR = Color3.fromRGB(64, 214, 142)
local DANGER_COLOR = Color3.fromRGB(255, 86, 104)
local BORDER_WHITE = Color3.fromRGB(255, 255, 255)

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

local ScreenGui = nil
local isUIOpen = true
local runtime = { cleanup = {} }

-- ============================================================
-- UTILIDADES
-- ============================================================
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

local function tween(instance, properties, duration, style, direction)
	local info = TweenInfo.new(
		duration or 0.15,
		style or Enum.EasingStyle.Quad,
		direction or Enum.EasingDirection.Out
	)
	local animation = TweenService:Create(instance, info, properties)
	animation:Play()
	return animation
end

local function flashButton(button, color)
	local stroke = button:FindFirstChild("FlashStroke")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Name = "FlashStroke"
		stroke.Thickness = 1.5
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = button
	end
	stroke.Color = color or Color3.new(1, 1, 1)
	stroke.Transparency = 0.05
	tween(stroke, { Transparency = 1 }, 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
end

local function popClick(button)
	local scale = button:FindFirstChild("ClickScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Name = "ClickScale"
		scale.Parent = button
	end
	scale.Scale = 0.96
	tween(scale, { Scale = 1 }, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local function trimNumber(value)
	if math.abs(value - math.floor(value + 0.5)) < 1e-6 then
		return tostring(math.floor(value + 0.5))
	end
	local text = string.format("%.2f", value)
	text = string.gsub(text, "0+$", "")
	if string.sub(text, -1) == "." then
		text = string.sub(text, 1, -2)
	end
	return text
end

-- Aviso flotante en la parte inferior de la pantalla
local function showToast(title, content)
	if not ScreenGui or not ScreenGui.Parent then
		return
	end
	local toast = new("CanvasGroup", {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -22),
		Size = UDim2.fromOffset(380, 56),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		ZIndex = 60,
		Parent = ScreenGui,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 12) }),
		new("UIStroke", { Color = NEON_COLOR, Thickness = 1, Transparency = 0.45 }),
		new("Frame", {
			Name = "Accent",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(3, 26),
			BackgroundColor3 = NEON_COLOR,
			BorderSizePixel = 0,
			ZIndex = 61,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		}),
		new("TextLabel", {
			Name = "Title",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(18, 9),
			Size = UDim2.new(1, -32, 0, 16),
			Font = Enum.Font.GothamBold,
			Text = tostring(title),
			TextColor3 = COLOR.text,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 61,
		}),
		new("TextLabel", {
			Name = "Content",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(18, 28),
			Size = UDim2.new(1, -32, 0, 16),
			Font = Enum.Font.Gotham,
			Text = tostring(content),
			TextColor3 = COLOR.textMuted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 61,
		}),
	})
	tween(toast, { GroupTransparency = 0 }, 0.18)
	task.delay(2.6, function()
		if toast.Parent then
			tween(toast, { GroupTransparency = 1 }, 0.25)
			task.wait(0.28)
			if toast.Parent then
				toast:Destroy()
			end
		end
	end)
end

-- ============================================================
-- DETECCIÓN DEL EXECUTOR
-- ============================================================
local executorEnv = nil
pcall(function()
	if type(getgenv) == "function" then
		executorEnv = getgenv()
	end
end)

local function getExecutorGlobal(name)
	local ok, value = pcall(function()
		return _G[name]
	end)
	if ok and value ~= nil and value ~= false then
		return value
	end
	if executorEnv then
		return executorEnv[name]
	end
	return nil
end

local function isUnknownName(name)
	return type(name) ~= "string" or name == "" or string.find(string.lower(name), "unknown", 1, true) ~= nil
end

local function detectExecutor()
	local identify = getExecutorGlobal("identifyexecutor")
	if type(identify) == "function" then
		local ok, name, version = pcall(identify)
		if ok and not isUnknownName(name) then
			local ver = nil
			if not isUnknownName(version) and type(version) == "string" then
				ver = version
			end
			return name, ver
		end
	end

	local getExecName = getExecutorGlobal("getexecutorname")
	if type(getExecName) == "function" then
		local ok, name = pcall(getExecName)
		if ok and not isUnknownName(name) then
			return name, nil
		end
	end

	local signatures = {
		{ "KRNL_LOADED", "Krnl" },
		{ "syn", "Synapse X" },
		{ "fluxus", "Fluxus" },
		{ "is_sirhurt_closure", "SirHurt" },
	}
	for _, signature in ipairs(signatures) do
		local value = getExecutorGlobal(signature[1])
		if value ~= nil and value ~= false then
			return signature[2], nil
		end
	end

	return nil, nil
end

local executorName, executorVersion = detectExecutor()
local executorFound = executorName ~= nil
local executorDisplay = "No detectado"
if executorFound then
	executorDisplay = executorName
	if executorVersion then
		executorDisplay = executorName .. " " .. executorVersion
	end
end

-- ============================================================
-- CONTENEDOR DE LA UI (gethui -> CoreGui -> PlayerGui)
-- ============================================================
local CoreGui = nil
pcall(function()
	CoreGui = game:GetService("CoreGui")
end)

local function resolveUIParent()
	local ok, hidden = pcall(function()
		if type(gethui) == "function" then
			return gethui()
		end
		return nil
	end)
	if ok and hidden then
		return hidden
	end
	if CoreGui then
		return CoreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local uiParent = resolveUIParent()
local playerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Eliminar instancias de una ejecución anterior
local oldContainers = { uiParent, playerGui }
if CoreGui then
	table.insert(oldContainers, CoreGui)
end
for _, container in ipairs(oldContainers) do
	local oldUI = container:FindFirstChild("NotYetRancheria")
	if oldUI then
		oldUI:Destroy()
	end
end

if Lighting:FindFirstChild("NotYetRancheriaBlur") then
	Lighting.NotYetRancheriaBlur:Destroy()
end

-- ============================================================
-- SCREEN GUI PRINCIPAL
-- ============================================================
ScreenGui = new("ScreenGui", {
	Name = "NotYetRancheria",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
	Parent = uiParent,
})

local BlurEffect
ScreenGui.Destroying:Connect(function()
	pcall(function()
		UserInputService.MouseIconEnabled = true
	end)
	if BlurEffect then
		BlurEffect:Destroy()
	end
	for _, cleanup in ipairs(runtime.cleanup) do
		pcall(cleanup)
	end
end)

-- ==========================================
-- EFECTO BLUR (difuminado del juego)
-- ==========================================
BlurEffect = new("BlurEffect", {
	Name = "NotYetRancheriaBlur",
	Size = 0,
	Enabled = true,
	Parent = Lighting,
})

-- ==========================================
-- NIEVE SUAVE (se oculta al cerrar el menú)
-- ==========================================
local SnowflakesContainer = new("Folder", {
	Name = "SnowflakesContainer",
	Parent = ScreenGui,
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
		BackgroundColor3 = SNOW_COLOR,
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

-- ==========================================
-- CURSOR PERSONALIZADO (cruz clásica de 14x14)
-- ==========================================
UserInputService.MouseIconEnabled = false

local CustomCursor = new("Frame", {
	Name = "CustomCursor",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(14, 14),
	BackgroundTransparency = 1,
	ZIndex = 100,
	Parent = ScreenGui,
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

-- ==========================================
-- MARCO PRINCIPAL (VENTANA) — ARRASTRABLE
-- ==========================================
local camera = workspace.CurrentCamera

local MainFrame = new("Frame", {
	Name = "MainFrame",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(FRAME_WIDTH, FRAME_HEIGHT),
	BackgroundColor3 = COLOR.window,
	BackgroundTransparency = WINDOW_TRANSPARENCY,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 5,
	Parent = ScreenGui,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 16) }),
	new("UIStroke", {
		Color = NEON_COLOR,
		Thickness = 1.5,
		Transparency = 0.5,
	}),
})

local hubScale = new("UIScale", { Scale = 1, Parent = MainFrame })

-- Textura de fondo sutil (gatito de fondo)
new("ImageLabel", {
	Name = "BackgroundTexture",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = "rbxassetid://125646906535297",
	ImageTransparency = 0.82,
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 1,
	Parent = MainFrame,
})

-- ==========================================
-- SISTEMA DE ARRASTRE (DRAG)
-- ==========================================
local dragging, dragInput, dragStart, startPos

MainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

MainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		local scale = hubScale.Scale
		MainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X / scale,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y / scale
		)
	end
end)

-- ==========================================
-- BARRA LATERAL (SIDEBAR)
-- ==========================================
local Sidebar = new("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, SIDEBAR_WIDTH, 1, 0),
	BackgroundColor3 = COLOR.sidebar,
	BackgroundTransparency = SIDEBAR_TRANSPARENCY,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = MainFrame,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 16) }),
})

new("Frame", {
	Name = "SidebarFix",
	Position = UDim2.new(1, -14, 0, 0),
	Size = UDim2.new(0, 14, 1, 0),
	BackgroundColor3 = COLOR.sidebar,
	BackgroundTransparency = SIDEBAR_TRANSPARENCY,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = Sidebar,
})

new("Frame", {
	Name = "DividerLine",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.new(0, 1, 1, 0),
	BackgroundColor3 = BORDER_WHITE,
	BackgroundTransparency = 0.92,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = Sidebar,
})

-- Logo (gatito giratorio redondo)
local LogoContainer = new("Frame", {
	Name = "Logo",
	Size = UDim2.new(1, 0, 0, 64),
	BackgroundTransparency = 1,
	ZIndex = 3,
	Parent = Sidebar,
})

local LogoIcon = new("ImageLabel", {
	Name = "LogoIcon",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0, 30, 0.5, 0),
	Size = UDim2.fromOffset(32, 32),
	BackgroundTransparency = 1,
	Image = "rbxassetid://15771263443",
	ZIndex = 4,
	Parent = LogoContainer,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

new("TextLabel", {
	Name = "LogoTitle",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(58, 9),
	Size = UDim2.new(1, -66, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "Not Yet.",
	TextColor3 = COLOR.text,
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = LogoContainer,
})

new("TextLabel", {
	Name = "LogoSubtitle",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(59, 29),
	Size = UDim2.new(1, -66, 0, 14),
	Font = Enum.Font.GothamSemibold,
	Text = "RANCHERIA v" .. SCRIPT_VERSION,
	TextColor3 = NEON_COLOR,
	TextTransparency = 0.25,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = LogoContainer,
})

new("TextLabel", {
	Name = "SectionLabel",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(18, 72),
	Size = UDim2.new(1, -36, 0, 14),
	Font = Enum.Font.GothamSemibold,
	Text = "MENÚ",
	TextColor3 = COLOR.textDim,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = Sidebar,
})

-- ==========================================
-- PESTAÑAS (TABS)
-- ==========================================
local TabsContainer = new("Frame", {
	Name = "Tabs",
	Position = UDim2.fromOffset(0, 88),
	Size = UDim2.new(1, 0, 0, 276),
	BackgroundTransparency = 1,
	ZIndex = 3,
	Parent = Sidebar,
})

local tabButtons = {}
local tabLabels = {}
local tabIndicators = {}
local currentTab = nil
local switchTab -- se define más abajo, cuando las páginas ya existen

local function setTabStyles(activeName)
	for name, btn in pairs(tabButtons) do
		local active = (name == activeName)
		tween(btn, {
			BackgroundColor3 = active and COLOR.tabActive or COLOR.tab,
		}, 0.18)
		tween(tabLabels[name], {
			TextColor3 = active and NEON_COLOR or COLOR.textMuted,
		}, 0.18)
		tween(tabIndicators[name], {
			Size = active and UDim2.fromOffset(3, 18) or UDim2.fromOffset(3, 0),
			BackgroundTransparency = active and 0 or 1,
		}, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end
end

local function createTab(name, order, text)
	local btn = new("TextButton", {
		Name = name .. "Tab",
		Position = UDim2.fromOffset(12, (order - 1) * 40),
		Size = UDim2.new(1, -24, 0, 34),
		BackgroundColor3 = COLOR.tab,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Text = "",
		ZIndex = 3,
		Parent = TabsContainer,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
	})

	tabIndicators[name] = new("Frame", {
		Name = "Indicator",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 0),
		BackgroundColor3 = NEON_COLOR,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = btn,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	tabLabels[name] = new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -26, 1, 0),
		Font = Enum.Font.GothamSemibold,
		Text = text,
		TextColor3 = COLOR.textMuted,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = btn,
	})

	btn.MouseEnter:Connect(function()
		if currentTab == name then
			return
		end
		tween(btn, { BackgroundColor3 = COLOR.cardSoft }, 0.15)
		tween(tabLabels[name], { TextColor3 = COLOR.textSoft }, 0.15)
	end)

	btn.MouseLeave:Connect(function()
		if currentTab == name then
			return
		end
		tween(btn, { BackgroundColor3 = COLOR.tab }, 0.15)
		tween(tabLabels[name], { TextColor3 = COLOR.textMuted }, 0.15)
	end)

	btn.Activated:Connect(function()
		popClick(btn)
		if currentTab == name then
			flashButton(btn, NEON_COLOR)
			return
		end
		switchTab(name)
	end)

	tabButtons[name] = btn
end

createTab("main", 1, "Inicio")
createTab("zones", 2, "Zonas")
createTab("movement", 3, "Movimiento")
createTab("fov", 4, "Cámara")
createTab("visuals", 5, "Visuals")
createTab("players", 6, "Jugadores")
createTab("skill", 7, "Skill")

new("TextLabel", {
	Name = "SidebarFooter",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.new(1, 0, 0, 14),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Not Yet. Rancheria • v" .. SCRIPT_VERSION,
	TextColor3 = COLOR.textDim,
	TextSize = 10,
	ZIndex = 4,
	Parent = Sidebar,
})

-- ==========================================
-- CONTENEDOR DE PÁGINAS Y BOTÓN CERRAR
-- ==========================================
local ContentArea = new("Frame", {
	Name = "ContentArea",
	Position = UDim2.fromOffset(SIDEBAR_WIDTH, 0),
	Size = UDim2.new(1, -SIDEBAR_WIDTH, 1, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 2,
	Parent = MainFrame,
})

local CloseButton = new("TextButton", {
	Name = "CloseButton",
	Position = UDim2.new(1, -40, 0, 12),
	Size = UDim2.fromOffset(28, 28),
	BackgroundColor3 = DANGER_COLOR,
	BackgroundTransparency = 1,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Text = "×",
	TextColor3 = COLOR.textMuted,
	TextSize = 18,
	Font = Enum.Font.GothamBold,
	ZIndex = 20,
	Parent = MainFrame,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
})

CloseButton.MouseEnter:Connect(function()
	tween(CloseButton, {
		BackgroundTransparency = 0.8,
		TextColor3 = Color3.fromRGB(255, 255, 255),
	}, 0.12)
end)

CloseButton.MouseLeave:Connect(function()
	tween(CloseButton, {
		BackgroundTransparency = 1,
		TextColor3 = COLOR.textMuted,
	}, 0.12)
end)

local function createPage(name, title, subtitle, chipText, chipWidth)
	local page = new("CanvasGroup", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = ContentArea,
	})

	new("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(22, 16),
		Size = UDim2.new(0, 360, 0, 32),
		Font = Enum.Font.GothamBold,
		Text = title,
		TextColor3 = NEON_COLOR,
		TextSize = 25,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = page,
	})

	new("TextLabel", {
		Name = "Subtitle",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(24, 48),
		Size = UDim2.new(0, 380, 0, 16),
		Font = Enum.Font.Gotham,
		Text = subtitle,
		TextColor3 = COLOR.textMuted,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = page,
	})

	if chipText then
		new("Frame", {
			Name = "HeaderChip",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -54, 0, 23),
			Size = UDim2.fromOffset(chipWidth, 26),
			BackgroundColor3 = COLOR.card,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = page,
		}, {
			new("UICorner", { CornerRadius = UDim.new(0, 8) }),
			new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.9, Thickness = 1 }),
			new("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Font = Enum.Font.GothamSemibold,
				Text = chipText,
				TextColor3 = COLOR.textSoft,
				TextSize = 10,
			}),
		})
	end

	return page
end

local pages = {}

-- ==========================================
-- COMPONENTES DE LA INTERFAZ
-- ==========================================
local function createList(page)
	local scroll = new("ScrollingFrame", {
		Name = "Content",
		Position = UDim2.fromOffset(22, 78),
		Size = UDim2.new(1, -44, 1, -92),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = NEON_COLOR,
		ScrollBarImageTransparency = 0.2,
		ZIndex = 2,
		Parent = page,
	}, {
		new("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		new("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}),
	})

	local order = 0
	local function nextOrder()
		order = order + 1
		return order
	end

	return scroll, nextOrder
end

local function createSectionLabel(scroll, nextOrder, text)
	return new("TextLabel", {
		Name = "Section",
		LayoutOrder = nextOrder(),
		Size = UDim2.new(1, -4, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = text,
		TextColor3 = COLOR.textDim,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		Parent = scroll,
	})
end

local function createNote(scroll, nextOrder, text)
	return new("TextLabel", {
		Name = "Note",
		LayoutOrder = nextOrder(),
		Size = UDim2.new(1, -4, 0, 32),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = text,
		TextColor3 = COLOR.textMuted,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 2,
		Parent = scroll,
	})
end

local function createButton(scroll, nextOrder, opts)
	local height = opts.subtitle and 54 or 44
	local accentColor = opts.accent or NEON_COLOR

	local button = new("TextButton", {
		Name = opts.name or "Button",
		LayoutOrder = nextOrder(),
		Size = UDim2.new(1, -4, 0, height),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Text = "",
		ZIndex = 2,
		Parent = scroll,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.94, Thickness = 1 }),
	})

	new("Frame", {
		Name = "Accent",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 24),
		BackgroundColor3 = accentColor,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = button,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, opts.subtitle and 9 or 0),
		Size = UDim2.new(1, -44, 0, opts.subtitle and 20 or height),
		Font = Enum.Font.GothamSemibold,
		Text = opts.text,
		TextColor3 = COLOR.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
		Parent = button,
	})

	if opts.subtitle then
		new("TextLabel", {
			Name = "Subtitle",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, 28),
			Size = UDim2.new(1, -44, 0, 14),
			Font = Enum.Font.Gotham,
			Text = opts.subtitle,
			TextColor3 = COLOR.textMuted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
			Parent = button,
		})
	end

	new("TextLabel", {
		Name = "Arrow",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(12, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = ">",
		TextColor3 = accentColor,
		TextTransparency = 0.35,
		TextSize = 13,
		ZIndex = 3,
		Parent = button,
	})

	button.MouseEnter:Connect(function()
		tween(button, { BackgroundColor3 = COLOR.cardHover }, 0.12)
	end)

	button.MouseLeave:Connect(function()
		tween(button, { BackgroundColor3 = COLOR.card }, 0.12)
	end)

	button.Activated:Connect(function()
		popClick(button)
		flashButton(button, accentColor)
		if opts.callback then
			opts.callback()
		end
	end)

	return button
end

local function createToggle(scroll, nextOrder, opts)
	local enabled = opts.value == true
	local height = opts.subtitle and 56 or 48

	local row = new("TextButton", {
		Name = opts.name or "Toggle",
		LayoutOrder = nextOrder(),
		Size = UDim2.new(1, -4, 0, height),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Text = "",
		ZIndex = 2,
		Parent = scroll,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.94, Thickness = 1 }),
	})

	local switch = new("Frame", {
		Name = "Switch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BackgroundColor3 = enabled and NEON_COLOR or COLOR.tab,
		BackgroundTransparency = enabled and 0.15 or 0.1,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = row,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.86, Thickness = 1 }),
	})

	local knob = new("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = enabled and UDim2.new(1, -19, 0, 0) or UDim2.new(0, 3, 0, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = switch,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, opts.subtitle and 10 or 0),
		Size = UDim2.new(1, -80, 0, opts.subtitle and 20 or height),
		Font = Enum.Font.GothamSemibold,
		Text = opts.text,
		TextColor3 = COLOR.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
		Parent = row,
	})

	if opts.subtitle then
		new("TextLabel", {
			Name = "Subtitle",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, 29),
			Size = UDim2.new(1, -80, 0, 14),
			Font = Enum.Font.Gotham,
			Text = opts.subtitle,
			TextColor3 = COLOR.textMuted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
			Parent = row,
		})
	end

	local function apply(value, fire)
		enabled = value == true
		tween(switch, {
			BackgroundColor3 = enabled and NEON_COLOR or COLOR.tab,
			BackgroundTransparency = enabled and 0.15 or 0.1,
		}, 0.16)
		tween(knob, {
			Position = enabled and UDim2.new(1, -19, 0, 0) or UDim2.new(0, 3, 0, 0),
		}, 0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		if fire and opts.callback then
			opts.callback(enabled)
		end
	end

	row.MouseEnter:Connect(function()
		tween(row, { BackgroundColor3 = COLOR.cardHover }, 0.12)
	end)

	row.MouseLeave:Connect(function()
		tween(row, { BackgroundColor3 = COLOR.card }, 0.12)
	end)

	row.Activated:Connect(function()
		popClick(row)
		flashButton(row, NEON_COLOR)
		apply(not enabled, true)
	end)

	return {
		Set = apply,
		Get = function()
			return enabled
		end,
	}
end

local function createSlider(scroll, nextOrder, opts)
	local min = opts.min
	local max = opts.max
	local increment = opts.increment or 1
	local suffix = opts.suffix or ""
	local value = math.clamp(opts.value or min, min, max)

	local card = new("Frame", {
		Name = opts.name or "Slider",
		LayoutOrder = nextOrder(),
		Size = UDim2.new(1, -4, 0, 64),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = scroll,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.94, Thickness = 1 }),
	})

	new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -140, 0, 18),
		Font = Enum.Font.GothamSemibold,
		Text = opts.text,
		TextColor3 = COLOR.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
		Parent = card,
	})

	local valueChip = new("Frame", {
		Name = "ValueChip",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 8),
		Size = UDim2.fromOffset(96, 22),
		BackgroundColor3 = COLOR.cardSoft,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = card,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.9, Thickness = 1 }),
	})

	local valueLabel = new("TextLabel", {
		Name = "Value",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamSemibold,
		Text = "",
		TextColor3 = NEON_COLOR,
		TextSize = 11,
		ZIndex = 4,
		Parent = valueChip,
	})

	local track = new("Frame", {
		Name = "Track",
		Position = UDim2.fromOffset(16, 42),
		Size = UDim2.new(1, -32, 0, 6),
		BackgroundColor3 = COLOR.tab,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = card,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local fill = new("Frame", {
		Name = "Fill",
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = NEON_COLOR,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = track,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local knob = new("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = track,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		new("UIStroke", { Color = NEON_COLOR, Thickness = 2, Transparency = 0.1 }),
	})

	-- Zona de pulsación más alta que la barra para que sea fácil de arrastrar
	local hit = new("TextButton", {
		Name = "Hit",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -8, 0.5, 0),
		Size = UDim2.new(1, 16, 0, 30),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Text = "",
		ZIndex = 6,
		Parent = track,
	})

	local function snap(raw)
		local clamped = math.clamp(raw, min, max)
		if increment > 0 then
			clamped = min + math.floor((clamped - min) / increment + 0.5) * increment
			clamped = math.min(max, clamped)
		end
		return clamped
	end

	local function apply(raw, fire)
		value = snap(raw)
		local alpha = 0
		if max > min then
			alpha = math.clamp((value - min) / (max - min), 0, 1)
		end
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		valueLabel.Text = trimNumber(value) .. suffix
		if fire and opts.callback then
			opts.callback(value)
		end
	end

	local draggingSlider = false

	local function applyFromInput(input)
		local position = track.AbsolutePosition
		local size = track.AbsoluteSize
		if size.X <= 0 then
			return
		end
		local alpha = math.clamp((input.Position.X - position.X) / size.X, 0, 1)
		apply(min + (max - min) * alpha, true)
	end

	local dragConnection
	dragConnection = UserInputService.InputChanged:Connect(function(input)
		if not card.Parent then
			if dragConnection then
				dragConnection:Disconnect()
				dragConnection = nil
			end
			return
		end
		if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			applyFromInput(input)
		end
	end)

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = true
			applyFromInput(input)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					draggingSlider = false
				end
			end)
		end
	end)

	apply(value, false)

	return {
		Set = function(newValue, fire)
			apply(newValue, fire)
		end,
		Get = function()
			return value
		end,
	}
end

local function createDropdown(scroll, nextOrder, opts)
	local options = {}
	for index, option in ipairs(opts.options or {}) do
		options[index] = tostring(option)
	end
	local current = opts.value and tostring(opts.value) or options[1] or ""
	local expanded = false

	local card = new("Frame", {
		Name = opts.name or "Dropdown",
		LayoutOrder = nextOrder(),
		Size = UDim2.new(1, -4, 0, 48),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = scroll,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.94, Thickness = 1 }),
	})

	local header = new("TextButton", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Text = "",
		ZIndex = 3,
		Parent = card,
	})

	new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(0, 220, 0, 48),
		Font = Enum.Font.GothamSemibold,
		Text = opts.text or "Seleccionar",
		TextColor3 = COLOR.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = header,
	})

	local valueLabel = new("TextLabel", {
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -38, 0.5, 0),
		Size = UDim2.new(0.5, -60, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = current,
		TextColor3 = NEON_COLOR,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = header,
	})

	local arrow = new("TextLabel", {
		Name = "Arrow",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(14, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "+",
		TextColor3 = COLOR.textMuted,
		TextSize = 15,
		ZIndex = 4,
		Parent = header,
	})

	local optionsFrame = new("Frame", {
		Name = "Options",
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 3,
		Parent = card,
	}, {
		new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		}),
		new("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
	})

	local optionButtons = {}

	local function updateHeight()
		local count = #options
		if expanded and count > 0 then
			local body = 8 + 36 * count
			optionsFrame.Visible = true
			optionsFrame.Size = UDim2.new(1, 0, 0, body)
			card.Size = UDim2.new(1, -4, 0, 48 + body)
		else
			optionsFrame.Visible = false
			optionsFrame.Size = UDim2.new(1, 0, 0, 0)
			card.Size = UDim2.new(1, -4, 0, 48)
		end
	end

	local function rebuild()
		for _, button in ipairs(optionButtons) do
			button:Destroy()
		end
		optionButtons = {}

		for index, option in ipairs(options) do
			local isCurrent = (option == current)
			local button = new("TextButton", {
				Name = "Option_" .. tostring(index),
				LayoutOrder = index,
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundColor3 = isCurrent and COLOR.tabActive or COLOR.tab,
				BackgroundTransparency = isCurrent and 0 or 0.15,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Text = "",
				ZIndex = 4,
				Parent = optionsFrame,
			}, {
				new("UICorner", { CornerRadius = UDim.new(0, 8) }),
			})

			new("TextLabel", {
				Name = "Text",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -24, 1, 0),
				Font = Enum.Font.GothamSemibold,
				Text = option,
				TextColor3 = isCurrent and NEON_COLOR or COLOR.textSoft,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
				Parent = button,
			})

			button.MouseEnter:Connect(function()
				if not isCurrent then
					tween(button, { BackgroundColor3 = COLOR.cardHover, BackgroundTransparency = 0 }, 0.12)
				end
			end)

			button.MouseLeave:Connect(function()
				if not isCurrent then
					tween(button, { BackgroundColor3 = COLOR.tab, BackgroundTransparency = 0.15 }, 0.12)
				end
			end)

			button.Activated:Connect(function()
				popClick(button)
				current = option
				valueLabel.Text = current
				expanded = false
				arrow.Text = "+"
				updateHeight()
				rebuild()
				if opts.callback then
					opts.callback(current)
				end
			end)

			optionButtons[index] = button
		end
	end

	header.MouseEnter:Connect(function()
		tween(card, { BackgroundColor3 = COLOR.cardHover }, 0.12)
	end)

	header.MouseLeave:Connect(function()
		tween(card, { BackgroundColor3 = COLOR.card }, 0.12)
	end)

	header.Activated:Connect(function()
		popClick(header)
		expanded = not expanded
		arrow.Text = expanded and "-" or "+"
		if expanded then
			rebuild()
		end
		updateHeight()
	end)

	local api = {}

	api.Get = function()
		return current
	end

	api.Set = function(option, fire)
		current = tostring(option)
		valueLabel.Text = current
		if expanded then
			rebuild()
		end
		if fire and opts.callback then
			opts.callback(current)
		end
	end

	api.Refresh = function(list, keepSelection)
		options = {}
		for index, option in ipairs(list or {}) do
			options[index] = tostring(option)
		end
		local found = false
		if keepSelection then
			for _, option in ipairs(options) do
				if option == current then
					found = true
					break
				end
			end
		end
		if not found then
			current = options[1] or ""
			valueLabel.Text = current
		end
		if expanded then
			rebuild()
		end
		updateHeight()
	end

	return api
end

local function createColorPicker(scroll, nextOrder, opts)
	local colors = opts.colors or {}
	local selected = opts.value or colors[1]
	local swatches = {}

	local card = new("Frame", {
		Name = opts.name or "ColorPicker",
		LayoutOrder = nextOrder(),
		Size = UDim2.new(1, -4, 0, 72),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = scroll,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.94, Thickness = 1 }),
	})

	new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.new(1, -120, 0, 18),
		Font = Enum.Font.GothamSemibold,
		Text = opts.text or "Color",
		TextColor3 = COLOR.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = card,
	})

	local swatchRow = new("Frame", {
		Name = "Swatches",
		Position = UDim2.fromOffset(16, 34),
		Size = UDim2.new(1, -32, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = card,
	}, {
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
	})

	local function refreshSwatches()
		for _, swatch in ipairs(swatches) do
			local isSelected = (swatch.Color == selected)
			swatch.Button.BackgroundColor3 = swatch.Color
			swatch.Stroke.Color = isSelected and Color3.fromRGB(255, 255, 255) or BORDER_WHITE
			swatch.Stroke.Transparency = isSelected and 0 or 0.75
			swatch.Stroke.Thickness = isSelected and 2 or 1
		end
	end

	local function selectColor(color, fire)
		selected = color
		refreshSwatches()
		if fire and opts.callback then
			opts.callback(color)
		end
	end

	for index, color in ipairs(colors) do
		local swatchButton = new("TextButton", {
			Name = "Swatch_" .. tostring(index),
			LayoutOrder = index,
			Size = UDim2.fromOffset(24, 24),
			BackgroundColor3 = color,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Text = "",
			ZIndex = 4,
			Parent = swatchRow,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
			new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.75, Thickness = 1 }),
		})

		local stroke = swatchButton:FindFirstChildOfClass("UIStroke")
		table.insert(swatches, { Button = swatchButton, Stroke = stroke, Color = color })

		swatchButton.Activated:Connect(function()
			popClick(swatchButton)
			selectColor(color, true)
		end)
	end

	refreshSwatches()

	return {
		Set = function(color, fire)
			selectColor(color, fire)
		end,
	}
end

-- ==========================================
-- PÁGINA MAIN (INICIO)
-- ==========================================
local MainPage = createPage("MainPage", "Rancheria", "Bienvenido de vuelta, " .. LocalPlayer.DisplayName, "RightShift · Menú", 128)
pages.main = MainPage

local ProfileCard = new("Frame", {
	Name = "ProfileCard",
	Position = UDim2.fromOffset(22, 80),
	Size = UDim2.new(1, -44, 0, 130),
	BackgroundColor3 = COLOR.card,
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2,
	Parent = MainPage,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 12) }),
	new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.93, Thickness = 1 }),
})

local AvatarCircle = new("Frame", {
	Name = "Avatar",
	Position = UDim2.fromOffset(20, 24),
	Size = UDim2.fromOffset(82, 82),
	BackgroundColor3 = Color3.fromRGB(38, 42, 62),
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 3,
	Parent = ProfileCard,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	new("UIStroke", { Color = NEON_COLOR, Thickness = 2, Transparency = 0.4 }),
})

local AvatarInitial = new("TextLabel", {
	Name = "Initial",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = string.upper(string.sub(LocalPlayer.DisplayName, 1, 1)),
	TextColor3 = COLOR.textSoft,
	TextSize = 30,
	ZIndex = 3,
	Parent = AvatarCircle,
})

local AvatarImage = new("ImageLabel", {
	Name = "Image",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = "",
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 4,
	Parent = AvatarCircle,
})

task.spawn(function()
	local ok, contentId = pcall(function()
		return Players:GetUserThumbnailAsync(
			LocalPlayer.UserId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size150x150
		)
	end)
	if ok and type(contentId) == "string" and AvatarImage.Parent then
		AvatarImage.Image = contentId
		AvatarInitial.Visible = false
	end
end)

new("TextLabel", {
	Name = "DisplayName",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(116, 21),
	Size = UDim2.new(0, 350, 0, 24),
	Font = Enum.Font.GothamBold,
	Text = LocalPlayer.DisplayName,
	TextColor3 = COLOR.text,
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = ProfileCard,
})

new("TextLabel", {
	Name = "Handle",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(116, 47),
	Size = UDim2.new(0, 360, 0, 16),
	Font = Enum.Font.Gotham,
	Text = "@" .. LocalPlayer.Name .. "  ·  ID: " .. tostring(LocalPlayer.UserId),
	TextColor3 = COLOR.textMuted,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = ProfileCard,
})

local function createProfileChip(x, width, color, text)
	return new("Frame", {
		Name = "Chip",
		Position = UDim2.fromOffset(x, 78),
		Size = UDim2.fromOffset(width, 28),
		BackgroundColor3 = COLOR.cardSoft,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = ProfileCard,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		new("UIStroke", { Color = color, Thickness = 1, Transparency = 0.55 }),
		new("Frame", {
			Name = "Dot",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		}),
		new("TextLabel", {
			Name = "Label",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, -36, 1, 0),
			Font = Enum.Font.GothamSemibold,
			Text = text,
			TextColor3 = color,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		}),
	})
end

createProfileChip(116, 158, NEON_COLOR, "Rancheria · Script activo")
createProfileChip(282, 176, SUCCESS_COLOR, "RightShift · Menú")

local function createStatCard(x, caption)
	return new("Frame", {
		Name = caption .. "Card",
		Position = UDim2.fromOffset(x, 224),
		Size = UDim2.fromOffset(246, 124),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = MainPage,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 12) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.93, Thickness = 1 }),
		new("TextLabel", {
			Name = "Caption",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, 14),
			Size = UDim2.new(1, -32, 0, 14),
			Font = Enum.Font.GothamSemibold,
			Text = caption,
			TextColor3 = COLOR.textMuted,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3,
		}),
	})
end

-- Tarjeta: Executor detectado
local ExecutorCard = createStatCard(22, "EXECUTOR")

new("TextLabel", {
	Name = "Value",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 34),
	Size = UDim2.new(1, -32, 0, 28),
	Font = Enum.Font.GothamBold,
	Text = executorDisplay,
	TextColor3 = COLOR.text,
	TextSize = 19,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 3,
	Parent = ExecutorCard,
})

new("Frame", {
	Name = "StatusDot",
	Position = UDim2.fromOffset(17, 90),
	Size = UDim2.fromOffset(7, 7),
	BackgroundColor3 = executorFound and SUCCESS_COLOR or DANGER_COLOR,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = ExecutorCard,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

new("TextLabel", {
	Name = "Status",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(30, 84),
	Size = UDim2.new(1, -46, 0, 18),
	Font = Enum.Font.GothamMedium,
	Text = executorFound and "Executor detectado" or "No se detectó ningún executor",
	TextColor3 = COLOR.textSoft,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = ExecutorCard,
})

-- Tarjeta: Hora local (reloj de 12 horas)
local TimeCard = createStatCard(282, "HORA LOCAL")

local TimeValue = new("TextLabel", {
	Name = "Time",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 31),
	Size = UDim2.new(1, -32, 0, 34),
	Font = Enum.Font.GothamBold,
	Text = "--:--:-- --",
	TextColor3 = COLOR.text,
	TextSize = 26,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = TimeCard,
})

local DateValue = new("TextLabel", {
	Name = "Date",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(16, 82),
	Size = UDim2.new(1, -32, 0, 16),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = COLOR.textMuted,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = TimeCard,
})

local DIAS = { "Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado" }
local MESES = { "enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre" }

local function updateClock()
	local now = os.date("*t")
	local hour12 = now.hour % 12
	if hour12 == 0 then
		hour12 = 12
	end
	local suffix = now.hour >= 12 and "p. m." or "a. m."
	TimeValue.Text = string.format("%02d:%02d:%02d %s", hour12, now.min, now.sec, suffix)
	DateValue.Text = DIAS[now.wday] .. ", " .. now.day .. " de " .. MESES[now.month]
end

task.spawn(function()
	while ScreenGui.Parent do
		updateClock()
		task.wait(1)
	end
end)

new("TextLabel", {
	Name = "MainFooter",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 366),
	Size = UDim2.new(0, 420, 0, 16),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Not Yet. Rancheria v" .. SCRIPT_VERSION .. " · Interfaz estilo Not Yet. Hub",
	TextColor3 = COLOR.textDim,
	TextSize = 10,
	ZIndex = 2,
	Parent = MainPage,
})

-- ==========================================
-- PÁGINA ZONAS (CAPTURE ZONES)
-- ==========================================
local ZonesPage = createPage("ZonesPage", "Zonas", "Sistema de captura: ve a la zona y vuelve a tu posición", "6 acciones", 74)
pages.zones = ZonesPage
local ZonesScroll, zonesOrder = createList(ZonesPage)

do
	local function teleportAndReturn(position, duration)
		local character = player.Character or player.CharacterAdded:Wait()
		local originalPos = character:GetPivot()
		character:PivotTo(CFrame.new(position))
		task.wait(duration)
		if character and character.Parent then
			character:PivotTo(originalPos)
		end
	end

	createSectionLabel(ZonesScroll, zonesOrder, "CAPTURA NORMAL · VUELVE A LOS 24 S")

	createButton(ZonesScroll, zonesOrder, {
		name = "ZoneA",
		text = "Zone A",
		subtitle = "Captura y regresa en 24 s · (-1290, 13, -1646)",
		callback = function()
			showToast("Zonas", "Zone A: teletransportando por 24 s...")
			teleportAndReturn(Vector3.new(-1290, 13, -1646), 24)
		end,
	})

	createButton(ZonesScroll, zonesOrder, {
		name = "ZoneB",
		text = "Zone B",
		subtitle = "Captura y regresa en 24 s · (-2012, 89, 654)",
		callback = function()
			showToast("Zonas", "Zone B: teletransportando por 24 s...")
			teleportAndReturn(Vector3.new(-2012, 89, 654), 24)
		end,
	})

	createButton(ZonesScroll, zonesOrder, {
		name = "ZoneC",
		text = "Zone C",
		subtitle = "Captura y regresa en 24 s · (191, 14, 1423)",
		callback = function()
			showToast("Zonas", "Zone C: teletransportando por 24 s...")
			teleportAndReturn(Vector3.new(191, 14, 1423), 24)
		end,
	})

	createSectionLabel(ZonesScroll, zonesOrder, "ZONAS CAPTURADAS · VUELVE A LOS 43 S")

	createButton(ZonesScroll, zonesOrder, {
		name = "ZoneACaptured",
		text = "Zone A | Captured",
		subtitle = "Zona ya capturada · regresa en 43 s",
		accent = SUCCESS_COLOR,
		callback = function()
			showToast("Zonas", "Zone A capturada: teletransportando por 43 s...")
			teleportAndReturn(Vector3.new(-1290, 13, -1646), 43)
		end,
	})

	createButton(ZonesScroll, zonesOrder, {
		name = "ZoneBCaptured",
		text = "Zone B | Captured",
		subtitle = "Zona ya capturada · regresa en 43 s",
		accent = SUCCESS_COLOR,
		callback = function()
			showToast("Zonas", "Zone B capturada: teletransportando por 43 s...")
			teleportAndReturn(Vector3.new(-2012, 89, 654), 43)
		end,
	})

	createButton(ZonesScroll, zonesOrder, {
		name = "ZoneCCaptured",
		text = "Zone C | Captured",
		subtitle = "Zona ya capturada · regresa en 43 s",
		accent = SUCCESS_COLOR,
		callback = function()
			showToast("Zonas", "Zone C capturada: teletransportando por 43 s...")
			teleportAndReturn(Vector3.new(191, 14, 1423), 43)
		end,
	})

	createNote(ZonesScroll, zonesOrder, "Te lleva a la zona indicada y te devuelve automáticamente a tu posición anterior al terminar el tiempo.")
end

-- ==========================================
-- PÁGINA MOVIMIENTO (FLY, JUMP, SPEED, NOCLIP)
-- ==========================================
local MovementPage = createPage("MovementPage", "Movimiento", "Controla tu vuelo, velocidad, salto y colisiones", "4 funciones", 80)
pages.movement = MovementPage
local MoveScroll, moveOrder = createList(MovementPage)

do
	-- Vuelo
	local flying = false
	local flySpeed = 200
	local flyConnection = nil
	local flyAttachment = nil
	local flyVelocity = nil
	local flyGyro = nil
	local flyFaceCamera = true

	local function stopFly()
		flying = false
		if flyConnection then
			flyConnection:Disconnect()
			flyConnection = nil
		end
		if flyVelocity then
			flyVelocity:Destroy()
			flyVelocity = nil
		end
		if flyAttachment then
			flyAttachment:Destroy()
			flyAttachment = nil
		end
		if flyGyro then
			flyGyro:Destroy()
			flyGyro = nil
		end
		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.PlatformStand = false
			end
		end
	end

	local function startFly()
		if flying then
			return
		end
		local character = player.Character or player.CharacterAdded:Wait()
		local root = character:WaitForChild("HumanoidRootPart")
		local humanoid = character:WaitForChild("Humanoid")

		flying = true

		-- PlatformStand = pose de "T" (derecho, brazos abiertos)
		humanoid.PlatformStand = true

		flyAttachment = Instance.new("Attachment")
		flyAttachment.Parent = root

		flyVelocity = Instance.new("LinearVelocity")
		flyVelocity.Attachment0 = flyAttachment
		flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
		flyVelocity.MaxForce = math.huge
		flyVelocity.VectorVelocity = Vector3.zero
		flyVelocity.Parent = root

		-- BodyGyro para mantener la orientación correcta (solo yaw)
		flyGyro = Instance.new("BodyGyro")
		flyGyro.P = 9e4
		flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		flyGyro.D = 500
		flyGyro.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, root.Orientation.Y * math.pi / 180, 0)
		flyGyro.Parent = root

		flyConnection = RunService.Heartbeat:Connect(function()
			if not flying or not character.Parent or not root.Parent then
				stopFly()
				return
			end

			local cameraRef = workspace.CurrentCamera
			local direction = Vector3.zero

			-- Movimiento libre en la dirección de la cámara (permite apuntar mientras vuelas)
			if UIS:IsKeyDown(Enum.KeyCode.W) then direction = direction + cameraRef.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then direction = direction - cameraRef.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then direction = direction + cameraRef.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then direction = direction - cameraRef.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.new(0, 1, 0) end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then direction = direction - Vector3.new(0, 1, 0) end

			if flyVelocity and flyVelocity.Parent then
				if direction.Magnitude > 0 then
					flyVelocity.VectorVelocity = direction.Unit * flySpeed
				else
					flyVelocity.VectorVelocity = Vector3.zero
				end
			end

			-- Rotación suave hacia la cámara (solo yaw, sin inclinarse)
			if flyFaceCamera and flyGyro and flyGyro.Parent then
				local look = cameraRef.CFrame.LookVector
				local flat = Vector3.new(look.X, 0, look.Z)
				if flat.Magnitude > 0.01 then
					flyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
				else
					flyGyro.CFrame = CFrame.new(root.Position)
				end
			end
		end)
	end

	table.insert(runtime.cleanup, stopFly)

	createSectionLabel(MoveScroll, moveOrder, "VUELO")

	createToggle(MoveScroll, moveOrder, {
		name = "FlyMode",
		text = "Fly Mode",
		subtitle = "Vuela con W A S D, Espacio y Ctrl izquierdo",
		value = false,
		callback = function(value)
			if value then
				startFly()
			else
				stopFly()
			end
		end,
	})

	createSlider(MoveScroll, moveOrder, {
		name = "FlySpeed",
		text = "Fly Speed",
		min = 10,
		max = 500,
		increment = 10,
		value = 200,
		suffix = " studs/s",
		callback = function(value)
			flySpeed = value
		end,
	})

	createToggle(MoveScroll, moveOrder, {
		name = "FaceCamera",
		text = "Face Camera While Flying",
		subtitle = "Mira hacia donde apunta la cámara",
		value = true,
		callback = function(value)
			flyFaceCamera = value
		end,
	})

	createSectionLabel(MoveScroll, moveOrder, "SALTO Y VELOCIDAD")

	local jumpConnection
	createToggle(MoveScroll, moveOrder, {
		name = "InfiniteJump",
		text = "Infinite Jump",
		subtitle = "Salta todas las veces que quieras",
		value = false,
		callback = function(value)
			if jumpConnection then
				jumpConnection:Disconnect()
				jumpConnection = nil
			end
			if value then
				jumpConnection = UIS.JumpRequest:Connect(function()
					local character = player.Character
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")
					if humanoid then
						humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
					end
				end)
			end
		end,
	})

	local speedEnabled = false
	local walkSpeedValue = 50
	local normalSpeed = 16

	createSlider(MoveScroll, moveOrder, {
		name = "WalkSpeed",
		text = "Walk Speed",
		min = 16,
		max = 300,
		increment = 5,
		value = 50,
		suffix = " studs/s",
		callback = function(value)
			walkSpeedValue = value
			if speedEnabled then
				local character = player.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				if humanoid then
					humanoid.WalkSpeed = walkSpeedValue
				end
			end
		end,
	})

	createToggle(MoveScroll, moveOrder, {
		name = "SpeedBoost",
		text = "Speed Boost",
		subtitle = "Aplica la velocidad de caminata seleccionada",
		value = false,
		callback = function(value)
			speedEnabled = value
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.WalkSpeed = value and walkSpeedValue or normalSpeed
			end
		end,
	})

	createSectionLabel(MoveScroll, moveOrder, "COLISIONES")

	local noclipConnection
	local originalCollisions = {}

	local function setNoclip(value)
		if noclipConnection then
			noclipConnection:Disconnect()
			noclipConnection = nil
		end
		if value then
			originalCollisions = {}
			noclipConnection = RunService.Stepped:Connect(function()
				local char = player.Character
				if char then
					for _, part in ipairs(char:GetDescendants()) do
						if part:IsA("BasePart") then
							if originalCollisions[part] == nil then
								originalCollisions[part] = part.CanCollide
							end
							part.CanCollide = false
						end
					end
				end
			end)
		else
			for part, oldValue in pairs(originalCollisions) do
				if part and part.Parent then
					part.CanCollide = oldValue
				end
			end
			originalCollisions = {}
		end
	end

	table.insert(runtime.cleanup, function()
		setNoclip(false)
	end)

	createToggle(MoveScroll, moveOrder, {
		name = "Noclip",
		text = "Noclip",
		subtitle = "Atraviesa paredes y partes del mapa",
		value = false,
		callback = function(value)
			setNoclip(value)
		end,
	})

	createNote(MoveScroll, moveOrder, "El vuelo usa la dirección de la cámara: apunta con el ratón mientras te mueves con W A S D, Espacio para subir y Ctrl izquierdo para bajar.")
end

-- ==========================================
-- PÁGINA CÁMARA (FOV CONTROL)
-- ==========================================
local FovPage = createPage("FovPage", "Cámara", "Ajusta el campo de visión (FOV) y bloquea su valor", "FOV", 46)
pages.fov = FovPage
local FovScroll, fovOrder = createList(FovPage)

do
	local fovCam = workspace.CurrentCamera
	local selectedFOV = math.clamp(fovCam and fovCam.FieldOfView or 70, 40, 120)
	local fovEnabled = true

	local function applyFOVToCamera()
		local currentCamera = workspace.CurrentCamera
		if currentCamera then
			currentCamera.FieldOfView = selectedFOV
		end
	end

	createSlider(FovScroll, fovOrder, {
		name = "FovSlider",
		text = "Field Of View",
		min = 40,
		max = 120,
		increment = 1,
		value = selectedFOV,
		suffix = " FOV",
		callback = function(value)
			selectedFOV = value
			applyFOVToCamera()
		end,
	})

	createToggle(FovScroll, fovOrder, {
		name = "LockFov",
		text = "Lock FOV",
		subtitle = "Mantiene el FOV aunque el juego intente cambiarlo",
		value = true,
		callback = function(value)
			fovEnabled = value
			if fovEnabled then
				applyFOVToCamera()
			end
		end,
	})

	local resetButton = createButton(FovScroll, fovOrder, {
		name = "ResetCamera",
		text = "Reset Camera",
		subtitle = "Vuelve al FOV por defecto (70)",
		callback = function()
			selectedFOV = 70
			applyFOVToCamera()
			showToast("Cámara", "FOV restablecido a 70.")
		end,
	})
	resetButton.Name = "ResetCamera"

	local fovConnection

	fovConnection = RunService.RenderStepped:Connect(function()
		if not ScreenGui.Parent then
			if fovConnection then
				fovConnection:Disconnect()
				fovConnection = nil
			end
			return
		end
		if fovEnabled then
			local currentCamera = workspace.CurrentCamera
			if currentCamera and currentCamera.FieldOfView ~= selectedFOV then
				currentCamera.FieldOfView = selectedFOV
			end
		end
	end)

	table.insert(runtime.cleanup, function()
		if fovConnection then
			fovConnection:Disconnect()
			fovConnection = nil
		end
		if workspace.CurrentCamera then
			pcall(function()
				workspace.CurrentCamera.FieldOfView = 70
			end)
		end
	end)

	createNote(FovScroll, fovOrder, "El FOV se aplica a la cámara actual. Con Lock FOV activado, se vuelve a aplicar si el juego intenta cambiarlo o si respawneas.")
end

-- ==========================================
-- PÁGINA VISUALS
-- ==========================================
local VisualsPage = createPage("VisualsPage", "Visuals", "Indicadores visuales para otros jugadores", "6 opciones", 76)
pages.visuals = VisualsPage
local VisualsScroll, visualsOrder = createList(VisualsPage)

do
	local settings = {
		Chams = false,
		Skeleton = false,
		Distance = false,
		Health = false,
		Name = false,
		TeamCheck = true,
	}

	local visuals = {}
	local playerConnections = {}

	local function isEnemy(enemyPlr)
		if enemyPlr == LocalPlayer then
			return false
		end
		if settings.TeamCheck and LocalPlayer.Team ~= nil then
			return enemyPlr.Team ~= LocalPlayer.Team
		end
		return true
	end

	local function createBillboard(character)
		local head = character:FindFirstChild("Head")
		if not head then
			return
		end
		local gui = Instance.new("BillboardGui")
		gui.Name = "RancheriaVisuals"
		gui.Adornee = head
		gui.Size = UDim2.new(0, 160, 0, 65)
		gui.StudsOffset = Vector3.new(0, 2.8, 0)
		gui.AlwaysOnTop = true
		gui.Enabled = false
		gui.Parent = head

		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.TextStrokeTransparency = 0.3
		label.TextScaled = false
		label.TextSize = 11
		label.Font = Enum.Font.Gotham
		label.Parent = gui
		return gui, label
	end

	local function createHighlight(character)
		local highlight = Instance.new("Highlight")
		highlight.Name = "RancheriaChams"
		highlight.FillColor = Color3.fromRGB(135, 75, 255)
		highlight.OutlineColor = Color3.fromRGB(80, 220, 255)
		highlight.FillTransparency = 0.5
		highlight.OutlineTransparency = 0
		highlight.Enabled = false
		highlight.Parent = character
		return highlight
	end

	local skeletonBones = {
		{ "Head", "UpperTorso" },
		{ "UpperTorso", "LowerTorso" },
		{ "UpperTorso", "LeftUpperArm" },
		{ "LeftUpperArm", "LeftLowerArm" },
		{ "LeftLowerArm", "LeftHand" },
		{ "UpperTorso", "RightUpperArm" },
		{ "RightUpperArm", "RightLowerArm" },
		{ "RightLowerArm", "RightHand" },
		{ "LowerTorso", "LeftUpperLeg" },
		{ "LeftUpperLeg", "LeftLowerLeg" },
		{ "LeftLowerLeg", "LeftFoot" },
		{ "LowerTorso", "RightUpperLeg" },
		{ "RightUpperLeg", "RightLowerLeg" },
		{ "RightLowerLeg", "RightFoot" },
	}

	local function createSkeleton(character)
		local folder = Instance.new("Folder")
		folder.Name = "RancheriaSkeleton"
		folder.Parent = character
		for _, pair in ipairs(skeletonBones) do
			local part0 = character:FindFirstChild(pair[1])
			local part1 = character:FindFirstChild(pair[2])
			if part0 and part1 then
				local a0 = Instance.new("Attachment")
				a0.Parent = part0
				local a1 = Instance.new("Attachment")
				a1.Parent = part1
				local beam = Instance.new("Beam")
				beam.Attachment0 = a0
				beam.Attachment1 = a1
				beam.Width0 = 0.035
				beam.Width1 = 0.035
				beam.Color = ColorSequence.new(Color3.fromRGB(80, 220, 255))
				beam.FaceCamera = true
				beam.Enabled = false
				beam.Parent = folder
			end
		end
		return folder
	end

	local function cleanupPlayer(enemyPlr)
		local data = visuals[enemyPlr]
		if data then
			for _, object in pairs(data) do
				if typeof(object) == "Instance" then
					object:Destroy()
				end
			end
			visuals[enemyPlr] = nil
		end
	end

	local function setupPlayer(enemyPlr)
		if enemyPlr == LocalPlayer then
			return
		end
		local function setupCharacter(character)
			cleanupPlayer(enemyPlr)
			local humanoid = character:WaitForChild("Humanoid", 5)
			local head = character:WaitForChild("Head", 5)
			if not humanoid or not head then
				return
			end
			local gui, label = createBillboard(character)
			local highlight = createHighlight(character)
			local skeleton = createSkeleton(character)
			visuals[enemyPlr] = {
				Character = character,
				Gui = gui,
				Label = label,
				Highlight = highlight,
				Skeleton = skeleton,
			}
		end
		if enemyPlr.Character then
			task.spawn(setupCharacter, enemyPlr.Character)
		end
		playerConnections[enemyPlr] = enemyPlr.CharacterAdded:Connect(setupCharacter)
	end

	for _, enemyPlr in ipairs(Players:GetPlayers()) do
		setupPlayer(enemyPlr)
	end

	Players.PlayerAdded:Connect(setupPlayer)

	Players.PlayerRemoving:Connect(function(enemyPlr)
		cleanupPlayer(enemyPlr)
		if playerConnections[enemyPlr] then
			playerConnections[enemyPlr]:Disconnect()
			playerConnections[enemyPlr] = nil
		end
	end)

	local visualsConnection
	visualsConnection = RunService.RenderStepped:Connect(function()
		if not ScreenGui.Parent then
			if visualsConnection then
				visualsConnection:Disconnect()
				visualsConnection = nil
			end
			return
		end
		local myCharacter = LocalPlayer.Character
		local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
		for enemyPlr, data in pairs(visuals) do
			local character = data.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local enemy = isEnemy(enemyPlr)
			if character and character.Parent and humanoid and root then
				local distance = 0
				if myRoot then
					distance = (myRoot.Position - root.Position).Magnitude
				end
				local lines = {}
				if enemy then
					if settings.Name then table.insert(lines, enemyPlr.Name) end
					if settings.Distance then table.insert(lines, math.floor(distance) .. " studs") end
					if settings.Health then table.insert(lines, "HP: " .. math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)) end
				end
				if data.Label then
					data.Label.Text = table.concat(lines, "\n")
				end
				if data.Gui then
					data.Gui.Enabled = enemy and (settings.Name or settings.Distance or settings.Health)
				end
				if data.Highlight then
					data.Highlight.Enabled = enemy and settings.Chams
				end
				if data.Skeleton then
					for _, beam in ipairs(data.Skeleton:GetChildren()) do
						if beam:IsA("Beam") then
							beam.Enabled = enemy and settings.Skeleton
						end
					end
				end
			end
		end
	end)

	table.insert(runtime.cleanup, function()
		for enemyPlr, _ in pairs(visuals) do
			cleanupPlayer(enemyPlr)
		end
		for enemyPlr, connection in pairs(playerConnections) do
			connection:Disconnect()
			playerConnections[enemyPlr] = nil
		end
	end)

	local tChams, tSkeleton, tDistance, tHealth, tName, tEnableAll

	local function syncEnableAll()
		local all = settings.Chams and settings.Skeleton and settings.Distance and settings.Health and settings.Name
		if tEnableAll and tEnableAll.Get() ~= all then
			tEnableAll.Set(all, false)
		end
	end

	createSectionLabel(VisualsScroll, visualsOrder, "INDICADORES")

	tChams = createToggle(VisualsScroll, visualsOrder, {
		name = "Chams",
		text = "Chams Highlight",
		subtitle = "Resalta a los jugadores enemigos",
		value = false,
		callback = function(value)
			settings.Chams = value
			syncEnableAll()
		end,
	})

	tSkeleton = createToggle(VisualsScroll, visualsOrder, {
		name = "Skeleton",
		text = "Skeleton ESP",
		subtitle = "Dibuja el esqueleto del personaje",
		value = false,
		callback = function(value)
			settings.Skeleton = value
			syncEnableAll()
		end,
	})

	tDistance = createToggle(VisualsScroll, visualsOrder, {
		name = "Distance",
		text = "Distance Display",
		subtitle = "Muestra la distancia en studs",
		value = false,
		callback = function(value)
			settings.Distance = value
			syncEnableAll()
		end,
	})

	tHealth = createToggle(VisualsScroll, visualsOrder, {
		name = "Health",
		text = "Health Display",
		subtitle = "Muestra la vida actual y máxima",
		value = false,
		callback = function(value)
			settings.Health = value
			syncEnableAll()
		end,
	})

	tName = createToggle(VisualsScroll, visualsOrder, {
		name = "PlayerName",
		text = "Player Name",
		subtitle = "Muestra el nombre del jugador",
		value = false,
		callback = function(value)
			settings.Name = value
			syncEnableAll()
		end,
	})

	createSectionLabel(VisualsScroll, visualsOrder, "FILTROS")

	createToggle(VisualsScroll, visualsOrder, {
		name = "TeamCheck",
		text = "Team Check",
		subtitle = "Ignora a los jugadores de tu mismo equipo",
		value = true,
		callback = function(value)
			settings.TeamCheck = value
		end,
	})

	createSectionLabel(VisualsScroll, visualsOrder, "ATAJOS")

	tEnableAll = createToggle(VisualsScroll, visualsOrder, {
		name = "EnableAllVisuals",
		text = "Enable All Visuals",
		subtitle = "Activa o desactiva todos los indicadores a la vez",
		value = false,
		callback = function(value)
			settings.Chams = value
			settings.Skeleton = value
			settings.Distance = value
			settings.Health = value
			settings.Name = value
			tChams.Set(value, false)
			tSkeleton.Set(value, false)
			tDistance.Set(value, false)
			tHealth.Set(value, false)
			tName.Set(value, false)
		end,
	})
end

-- ==========================================
-- PÁGINA JUGADORES (PLAYER LIST)
-- ==========================================
local PlayersPage = createPage("PlayersPage", "Jugadores", "Selecciona un jugador y usa las acciones", "Lista", 50)
pages.players = PlayersPage
local PlayersScroll, playersOrder = createList(PlayersPage)

do
	local selectedPlayer = nil
	local espEnabled = false
	local loopTPConnection = nil
	local selectedHighlight = nil
	local selectedBillboard = nil
	local selectedCharacterConnection = nil
	local playerDropdown = nil

	local function getPlayerNames()
		local names = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				table.insert(names, plr.Name)
			end
		end
		table.sort(names)
		return names
	end

	local function clearESPObjects()
		if selectedHighlight then
			selectedHighlight:Destroy()
			selectedHighlight = nil
		end
		if selectedBillboard then
			selectedBillboard:Destroy()
			selectedBillboard = nil
		end
	end

	local function clearSelectedESP()
		clearESPObjects()
		if selectedCharacterConnection then
			selectedCharacterConnection:Disconnect()
			selectedCharacterConnection = nil
		end
	end

	local function applySelectedESP()
		clearESPObjects()
		if not espEnabled or not selectedPlayer then
			return
		end
		local character = selectedPlayer.Character
		if not character then
			return
		end

		selectedHighlight = Instance.new("Highlight")
		selectedHighlight.Name = "PlayerListHighlight"
		selectedHighlight.FillColor = Color3.fromRGB(135, 75, 255)
		selectedHighlight.OutlineColor = Color3.fromRGB(80, 220, 255)
		selectedHighlight.FillTransparency = 0.5
		selectedHighlight.Parent = character

		local head = character:FindFirstChild("Head")
		if head then
			selectedBillboard = Instance.new("BillboardGui")
			selectedBillboard.Name = "PlayerListInfo"
			selectedBillboard.Adornee = head
			selectedBillboard.Size = UDim2.new(0, 160, 0, 35)
			selectedBillboard.StudsOffset = Vector3.new(0, 2.5, 0)
			selectedBillboard.AlwaysOnTop = true
			selectedBillboard.Parent = head

			local label = Instance.new("TextLabel")
			label.Size = UDim2.fromScale(1, 1)
			label.BackgroundTransparency = 1
			label.TextColor3 = Color3.fromRGB(255, 255, 255)
			label.TextStrokeTransparency = 0
			label.TextSize = 12
			label.Font = Enum.Font.GothamBold
			label.Text = selectedPlayer.Name
			label.Parent = selectedBillboard
		end
	end

	local function updateSelectedESP(enabled)
		clearSelectedESP()
		if not enabled or not selectedPlayer then
			return
		end

		applySelectedESP()

		local watchedPlayer = selectedPlayer
		selectedCharacterConnection = watchedPlayer.CharacterAdded:Connect(function()
			task.wait(1)
			if espEnabled and selectedPlayer == watchedPlayer then
				applySelectedESP()
			end
		end)
	end

	local function startLoopTP()
		if loopTPConnection then
			return
		end
		loopTPConnection = RunService.Heartbeat:Connect(function()
			if not selectedPlayer then
				return
			end
			local targetChar = selectedPlayer.Character
			local myChar = player.Character
			local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			if targetRoot and myRoot then
				myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
			end
		end)
	end

	local function stopLoopTP()
		if loopTPConnection then
			loopTPConnection:Disconnect()
			loopTPConnection = nil
		end
	end

	table.insert(runtime.cleanup, function()
		stopLoopTP()
		clearSelectedESP()
	end)

	createSectionLabel(PlayersScroll, playersOrder, "SELECCIÓN")

	playerDropdown = createDropdown(PlayersScroll, playersOrder, {
		name = "PlayerDropdown",
		text = "Select Player",
		options = getPlayerNames(),
		callback = function(option)
			selectedPlayer = Players:FindFirstChild(option)
			clearSelectedESP()
			if espEnabled and selectedPlayer then
				updateSelectedESP(true)
			end
		end,
	})

	local function getSelectedFromDropdown()
		local name = playerDropdown.Get()
		if name == "" then
			return nil
		end
		return Players:FindFirstChild(name)
	end

	selectedPlayer = getSelectedFromDropdown()

	local function refreshPlayers(keepSelection)
		playerDropdown.Refresh(getPlayerNames(), keepSelection)
		local newSelected = getSelectedFromDropdown()
		if newSelected ~= selectedPlayer then
			selectedPlayer = newSelected
			clearSelectedESP()
			if espEnabled and selectedPlayer then
				updateSelectedESP(true)
			end
		end
	end

	createButton(PlayersScroll, playersOrder, {
		name = "RefreshPlayers",
		text = "Refresh Player List",
		subtitle = "Actualiza la lista con los jugadores de la partida",
		callback = function()
			refreshPlayers(true)
		end,
	})

	createSectionLabel(PlayersScroll, playersOrder, "ACCIONES")

	createButton(PlayersScroll, playersOrder, {
		name = "TeleportToSelected",
		text = "Teleport To Selected",
		subtitle = "Aparece detrás del jugador seleccionado",
		callback = function()
			if not selectedPlayer then
				showToast("Jugadores", "Selecciona un jugador primero.")
				return
			end
			local targetCharacter = selectedPlayer.Character
			local myCharacter = player.Character
			local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
			if not myCharacter or not targetRoot then
				showToast("Jugadores", "El jugador seleccionado no está disponible.")
				return
			end
			myCharacter:PivotTo(targetRoot.CFrame * CFrame.new(0, 0, 3))
		end,
	})

	createToggle(PlayersScroll, playersOrder, {
		name = "SelectedESP",
		text = "Selected Player ESP",
		subtitle = "Resalta al jugador seleccionado",
		value = false,
		callback = function(value)
			espEnabled = value
			updateSelectedESP(value)
		end,
	})

	createToggle(PlayersScroll, playersOrder, {
		name = "LoopTP",
		text = "Loop TP Behind",
		subtitle = "Sigue al jugador seleccionado todo el tiempo",
		value = false,
		callback = function(value)
			if value then
				startLoopTP()
			else
				stopLoopTP()
			end
		end,
	})

	Players.PlayerAdded:Connect(function()
		task.wait(0.5)
		refreshPlayers(true)
	end)

	Players.PlayerRemoving:Connect(function(plr)
		if plr == selectedPlayer then
			selectedPlayer = nil
			clearSelectedESP()
		end
		task.wait(0.5)
		refreshPlayers(true)
	end)
end

-- ==========================================
-- PÁGINA SKILL (HITBOX EXPANDER)
-- ==========================================
local SkillPage = createPage("SkillPage", "Skill", "Expande la hitbox de los enemigos para acertar más fácil", "Hitbox", 52)
pages.skill = SkillPage
local SkillScroll, skillOrder = createList(SkillPage)

do
	local SkillSettings = {
		HitboxEnabled = false,
		HitboxSize = 5,
		HitboxTransparency = 0.8,
		HitboxColor = Color3.fromRGB(255, 0, 0),
		HitboxTeamCheck = false,
		HitboxOnlyHead = false,
		HitboxMaterial = Enum.Material.ForceField,
	}

	local HitboxObjects = {}
	local OriginalSizes = {}
	local hitboxConnections = {}

	local function isEnemySkill(enemyPlr)
		if not SkillSettings.HitboxTeamCheck then
			return true
		end
		return enemyPlr.Team ~= player.Team
	end

	local function getTargetParts(character)
		local parts = {}
		if SkillSettings.HitboxOnlyHead then
			local head = character:FindFirstChild("Head")
			if head then
				table.insert(parts, head)
			end
		else
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					table.insert(parts, part)
				end
			end
		end
		return parts
	end

	local function saveOriginal(enemyPlr, part)
		OriginalSizes[enemyPlr][part] = {
			Size = part.Size,
			Transparency = part.Transparency,
			Color = part.Color,
			Material = part.Material,
			CanCollide = part.CanCollide,
			Massless = part.Massless,
		}
	end

	local function applyHitboxToPart(part)
		part.Size = Vector3.new(SkillSettings.HitboxSize, SkillSettings.HitboxSize, SkillSettings.HitboxSize)
		part.Transparency = SkillSettings.HitboxTransparency
		part.Color = SkillSettings.HitboxColor
		part.Material = SkillSettings.HitboxMaterial
		part.CanCollide = false
		part.Massless = true
	end

	local function applyHitboxToChar(enemyPlr, char)
		if not char then
			return
		end
		local parts = getTargetParts(char)
		if #parts == 0 then
			return
		end
		if not HitboxObjects[enemyPlr] then
			HitboxObjects[enemyPlr] = {}
			OriginalSizes[enemyPlr] = {}
		end
		for _, part in ipairs(parts) do
			local already = false
			for _, existing in ipairs(HitboxObjects[enemyPlr]) do
				if existing == part then
					already = true
					break
				end
			end
			if not already then
				saveOriginal(enemyPlr, part)
				applyHitboxToPart(part)
				table.insert(HitboxObjects[enemyPlr], part)
			else
				-- Reaplicar ajustes por si cambiaron los sliders
				applyHitboxToPart(part)
			end
		end
	end

	local function removeHitbox(enemyPlr)
		local objects = HitboxObjects[enemyPlr]
		if objects then
			for _, part in ipairs(objects) do
				if part and part.Parent and OriginalSizes[enemyPlr] and OriginalSizes[enemyPlr][part] then
					local orig = OriginalSizes[enemyPlr][part]
					part.Size = orig.Size
					part.Transparency = orig.Transparency
					part.Color = orig.Color
					part.Material = orig.Material
					part.CanCollide = orig.CanCollide
					part.Massless = orig.Massless
				end
			end
			HitboxObjects[enemyPlr] = nil
			OriginalSizes[enemyPlr] = nil
		end
	end

	local function refreshAllHitboxes()
		for enemyPlr, _ in pairs(HitboxObjects) do
			removeHitbox(enemyPlr)
		end
		if SkillSettings.HitboxEnabled then
			for _, enemyPlr in ipairs(Players:GetPlayers()) do
				if enemyPlr ~= player and isEnemySkill(enemyPlr) and enemyPlr.Character then
					applyHitboxToChar(enemyPlr, enemyPlr.Character)
				end
			end
		end
	end

	local function setupHitboxPlayer(enemyPlr)
		if enemyPlr == player then
			return
		end

		local function onChar()
			if SkillSettings.HitboxEnabled then
				task.wait(0.5)
				if SkillSettings.HitboxEnabled and isEnemySkill(enemyPlr) then
					applyHitboxToChar(enemyPlr, enemyPlr.Character)
				end
			end
		end

		if enemyPlr.Character then
			task.spawn(onChar)
		end
		if hitboxConnections[enemyPlr] then
			hitboxConnections[enemyPlr]:Disconnect()
		end
		hitboxConnections[enemyPlr] = enemyPlr.CharacterAdded:Connect(onChar)
	end

	Players.PlayerRemoving:Connect(function(enemyPlr)
		removeHitbox(enemyPlr)
		if hitboxConnections[enemyPlr] then
			hitboxConnections[enemyPlr]:Disconnect()
			hitboxConnections[enemyPlr] = nil
		end
	end)

	for _, enemyPlr in ipairs(Players:GetPlayers()) do
		setupHitboxPlayer(enemyPlr)
	end

	Players.PlayerAdded:Connect(setupHitboxPlayer)

	local hitboxHeartbeat
	hitboxHeartbeat = RunService.Heartbeat:Connect(function()
		if not ScreenGui.Parent then
			if hitboxHeartbeat then
				hitboxHeartbeat:Disconnect()
				hitboxHeartbeat = nil
			end
			return
		end
		if not SkillSettings.HitboxEnabled then
			return
		end
		for enemyPlr, _ in pairs(HitboxObjects) do
			if enemyPlr ~= player and not isEnemySkill(enemyPlr) then
				removeHitbox(enemyPlr)
			end
		end
		for enemyPlr, _ in pairs(HitboxObjects) do
			if enemyPlr ~= player and isEnemySkill(enemyPlr) then
				local char = enemyPlr.Character
				if char then
					applyHitboxToChar(enemyPlr, char)
				end
			end
		end
	end)

	table.insert(runtime.cleanup, function()
		SkillSettings.HitboxEnabled = false
		for enemyPlr, _ in pairs(HitboxObjects) do
			removeHitbox(enemyPlr)
		end
		for enemyPlr, connection in pairs(hitboxConnections) do
			connection:Disconnect()
			hitboxConnections[enemyPlr] = nil
		end
		if hitboxHeartbeat then
			hitboxHeartbeat:Disconnect()
			hitboxHeartbeat = nil
		end
	end)

	createSectionLabel(SkillScroll, skillOrder, "HITBOX EXPANDER")

	createToggle(SkillScroll, skillOrder, {
		name = "HitboxEnabled",
		text = "Hitbox Expander",
		subtitle = "Agranda las partes del enemigo para acertar tiros",
		value = false,
		callback = function(value)
			SkillSettings.HitboxEnabled = value
			refreshAllHitboxes()
		end,
	})

	createToggle(SkillScroll, skillOrder, {
		name = "HitboxTeamCheck",
		text = "Team Check",
		subtitle = "No aplica la hitbox a tu mismo equipo",
		value = false,
		callback = function(value)
			SkillSettings.HitboxTeamCheck = value
			refreshAllHitboxes()
		end,
	})

	createToggle(SkillScroll, skillOrder, {
		name = "HitboxOnlyHead",
		text = "Solo Cabeza (Head Only)",
		subtitle = "Expande únicamente la cabeza",
		value = false,
		callback = function(value)
			SkillSettings.HitboxOnlyHead = value
			refreshAllHitboxes()
		end,
	})

	createSlider(SkillScroll, skillOrder, {
		name = "HitboxSize",
		text = "Tamaño Hitbox",
		min = 2,
		max = 20,
		increment = 0.5,
		value = 5,
		suffix = " studs",
		callback = function(value)
			SkillSettings.HitboxSize = value
		end,
	})

	createSlider(SkillScroll, skillOrder, {
		name = "HitboxTransparency",
		text = "Transparencia",
		min = 0,
		max = 1,
		increment = 0.05,
		value = 0.8,
		suffix = "",
		callback = function(value)
			SkillSettings.HitboxTransparency = value
		end,
	})

	createColorPicker(SkillScroll, skillOrder, {
		name = "HitboxColor",
		text = "Color Hitbox",
		colors = {
			Color3.fromRGB(255, 0, 0),
			Color3.fromRGB(255, 105, 190),
			Color3.fromRGB(135, 75, 255),
			Color3.fromRGB(80, 220, 255),
			Color3.fromRGB(64, 214, 142),
			Color3.fromRGB(255, 205, 90),
			Color3.fromRGB(255, 140, 60),
			Color3.fromRGB(255, 255, 255),
		},
		value = SkillSettings.HitboxColor,
		callback = function(color)
			SkillSettings.HitboxColor = color
		end,
	})

	createDropdown(SkillScroll, skillOrder, {
		name = "HitboxMaterial",
		text = "Material",
		options = { "ForceField", "Neon", "Glass", "Plastic", "SmoothPlastic" },
		value = "ForceField",
		callback = function(option)
			local materials = {
				ForceField = Enum.Material.ForceField,
				Neon = Enum.Material.Neon,
				Glass = Enum.Material.Glass,
				Plastic = Enum.Material.Plastic,
				SmoothPlastic = Enum.Material.SmoothPlastic,
			}
			SkillSettings.HitboxMaterial = materials[option]
		end,
	})

	createNote(SkillScroll, skillOrder, "Nota: expande las partes del enemigo sin deformar su modelo. 5-8 es el balance recomendado.")
end

-- ==========================================
-- CAMBIO DE PESTAÑA (animación de entrada/salida)
-- ==========================================
local pageAnimToken = 0
local TAB_ORDER = { main = 1, zones = 2, movement = 3, fov = 4, visuals = 5, players = 6, skill = 7 }

switchTab = function(tabName, animate)
	if animate == nil then
		animate = true
	end

	local incoming = pages[tabName]
	if not incoming then
		return
	end

	if currentTab == tabName then
		setTabStyles(tabName)
		return
	end

	local outgoing = pages[currentTab]
	local goingRight = currentTab == nil or (TAB_ORDER[tabName] or 0) >= (TAB_ORDER[currentTab] or 0)

	pageAnimToken = pageAnimToken + 1
	local token = pageAnimToken

	currentTab = tabName
	setTabStyles(tabName)

	local activeBtn = tabButtons[tabName]
	if activeBtn then
		flashButton(activeBtn, NEON_COLOR)
	end

	if not animate then
		for name, page in pairs(pages) do
			page.Visible = (name == tabName)
			page.GroupTransparency = 0
			page.Position = UDim2.new(0, 0, 0, 0)
		end
		return
	end

	if outgoing and outgoing.Visible then
		tween(outgoing, {
			GroupTransparency = 1,
			Position = UDim2.new(0, goingRight and -16 or 16, 0, 0),
		}, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end

	incoming.Visible = true
	incoming.GroupTransparency = 1
	incoming.Position = UDim2.new(0, goingRight and 18 or -18, 0, 0)
	tween(incoming, {
		GroupTransparency = 0,
		Position = UDim2.new(0, 0, 0, 0),
	}, 0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	task.delay(0.17, function()
		if token ~= pageAnimToken or not outgoing then
			return
		end
		outgoing.Visible = false
		outgoing.GroupTransparency = 0
		outgoing.Position = UDim2.new(0, 0, 0, 0)
	end)
end

-- ==========================================
-- ABRIR / CERRAR EL MENÚ (RightShift o botón ×)
-- ==========================================
local function getFitScale()
	local currentCamera = workspace.CurrentCamera or camera
	local viewport = currentCamera and currentCamera.ViewportSize or Vector2.new(1280, 720)
	local scaleX = (viewport.X - 40) / FRAME_WIDTH
	local scaleY = (viewport.Y - 40) / FRAME_HEIGHT
	return math.clamp(math.min(scaleX, scaleY), 0.45, 1)
end

local function setUIOpen(open, animate)
	if animate == nil then
		animate = true
	end

	local fit = getFitScale()

	if not animate then
		isUIOpen = open
		MainFrame.Visible = open
		CustomCursor.Visible = open
		UserInputService.MouseIconEnabled = not open
		BlurEffect.Enabled = open
		BlurEffect.Size = open and BLUR_SIZE or 0
		setSnowVisible(open)
		hubScale.Scale = fit
		return
	end

	if open then
		isUIOpen = true
		MainFrame.Visible = true
		CustomCursor.Visible = true
		UserInputService.MouseIconEnabled = false
		BlurEffect.Enabled = true
		setSnowVisible(true)
		hubScale.Scale = fit * 0.94
		tween(hubScale, { Scale = fit }, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		tween(BlurEffect, { Size = BLUR_SIZE }, 0.2)
	else
		isUIOpen = false
		setSnowVisible(false)
		CustomCursor.Visible = false
		UserInputService.MouseIconEnabled = true
		tween(hubScale, { Scale = fit * 0.96 }, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(BlurEffect, { Size = 0 }, 0.12)
		task.delay(0.13, function()
			if not isUIOpen then
				MainFrame.Visible = false
				hubScale.Scale = fit
			end
		end)
	end
end

local function closeHub()
	if not isUIOpen or not ScreenGui.Parent then
		return
	end
	setUIOpen(false, true)
end

CloseButton.Activated:Connect(function()
	flashButton(CloseButton, DANGER_COLOR)
	popClick(CloseButton)
	task.delay(0.06, closeHub)
end)

-- Atajo de teclado: RightShift
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.RightShift and not gameProcessed then
		setUIOpen(not isUIOpen, true)
	end

	-- Pulso del cursor al hacer clic
	if isUIOpen and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		pulseCursor()
	end
end)

-- Mantener la escala al cambiar el tamaño de la ventana
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if isUIOpen then
			hubScale.Scale = getFitScale()
		end
	end)
end

-- ==========================================
-- BUCLE DE RENDER: logo giratorio, cursor y nieve
-- ==========================================
local logoRotation = 0

local renderConnection
renderConnection = RunService.RenderStepped:Connect(function(dt)
	if not ScreenGui.Parent then
		if renderConnection then
			renderConnection:Disconnect()
			renderConnection = nil
		end
		return
	end

	if not isUIOpen then
		return
	end

	-- Logo giratorio
	logoRotation = (logoRotation + dt * 90) % 360
	LogoIcon.Rotation = logoRotation

	-- Cursor personalizado
	local mouseLocation = UserInputService:GetMouseLocation()
	CustomCursor.Position = UDim2.new(0, mouseLocation.X, 0, mouseLocation.Y)

	-- Nieve
	for i = #activeSnowflakes, 1, -1 do
		local flake = activeSnowflakes[i]
		local frame = flake.Instance
		if frame and frame.Parent then
			flake.Time = flake.Time + dt * flake.SwaySpeed
			local currentY = frame.Position.Y.Scale + (flake.Speed * dt) / 1800
			local swayX = flake.StartX + math.sin(flake.Time) * flake.SwayWidth
			frame.Position = UDim2.new(swayX, 0, currentY, 0)

			if currentY > 1.1 then
				local newX = math.random()
				frame.Position = UDim2.new(newX, 0, -0.1, 0)
				flake.StartX = newX
				flake.Speed = math.random(20, 65)
				flake.SwaySpeed = math.random(2, 5)
				flake.SwayWidth = math.random(2, 6) / 100
			end
		end
	end
end)

-- ==========================================
-- INICIO
-- ==========================================
switchTab("main", false)

local initialScale = getFitScale()
hubScale.Scale = initialScale * 0.94
tween(hubScale, { Scale = initialScale }, 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
tween(BlurEffect, { Size = BLUR_SIZE }, 0.35)

