-- Eastern War ESP Hub v3 — Not Yet. interface, no keysystem
-- Place ID: 16740784399
-- Only tab: ESP (modifiable by user)
-- Features: Complex UI, toggles, color pickers, dragable, fallback robusto

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local localPlayer = Players.LocalPlayer

-- ===== ESP CORE SETTINGS =====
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

-- ===== FUNCIONES AUXILIARES =====
local function tween(obj, props, time)
    pcall(function()
        TweenService:Create(obj, TweenInfo.new(time or 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end)
end

local function getParentSafe()
    -- Intento 1: CoreGui
    local ok, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and coreGui then
        print("[Eastern War ESP] Usando CoreGui")
        return coreGui
    end
    -- Intento 2: PlayerGui del localPlayer
    ok, coreGui = pcall(function()
        return localPlayer:WaitForChild("PlayerGui", 2)
    end)
    if ok and coreGui then
        print("[Eastern War ESP] Usando PlayerGui (fallback)")
        return coreGui
    end
    -- Intento 3: crear ScreenGui en workspace como último recurso
    local sg = Instance.new("ScreenGui")
    ok, sg = pcall(function()
        sg.Parent = game:GetService("Workspace")
        return sg
    end)
    if ok and sg then
        print("[Eastern War ESP] Usando Workspace ScreenGui (fallback final)")
        return sg
    end
    error("No se pudo encontrar ningún padre válido para la UI")
end

local parentGui = getParentSafe()

-- ===== UI: MAIN FRAME =====
local ESPFrame = Instance.new("Frame")
ESPFrame.Name = "EasternWarESP"
ESPFrame.Size = UDim2.new(0, 380, 0, 520)
ESPFrame.Position = UDim2.new(0.5, -190, 0.5, -260)
ESPFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
ESPFrame.BackgroundTransparency = 0.3
ESPFrame.BorderSizePixel = 0
ESPFrame.Active = true
ESPFrame.Draggable = true
ESPFrame.Parent = parentGui
ESPFrame.Visible = true -- Aparece directo, no se necesita presionar nada

print("[Eastern War ESP] Frame creado y visible: " .. tostring(ESPFrame.Visible))

-- Esquinas redondeadas
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = ESPFrame

-- Barra de título
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 36)
TitleBar.BackgroundColor3 = Color3.fromRGB(15, 17, 27)
TitleBar.BackgroundTransparency = 0.2
TitleBar.BorderSizePixel = 0
TitleBar.Parent = ESPFrame

local UICornerTitle = Instance.new("UICorner")
UICornerTitle.CornerRadius = UDim.new(0, 12)
UICornerTitle.Parent = TitleBar

-- Texto título
local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -80, 1, 0)
TitleText.Position = UDim2.new(0, 12, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Font = Enum.Font.GothamBold
TitleText.Text = "Eastern War ESP v3"
TitleText.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleText.TextSize = 15
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

-- Botón cerrar
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 24, 0, 24)
CloseButton.Position = UDim2.new(1, -28, 0, 6)
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseButton.Text = "×"
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 14
CloseButton.Parent = TitleBar

local UICornerClose = Instance.new("UICorner")
UICornerClose.CornerRadius = UDim.new(0, 6)
UICornerClose.Parent = CloseButton

-- Botón minimizar
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.new(0, 24, 0, 24)
MinimizeButton.Position = UDim2.new(1, -52, 0, 6)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
MinimizeButton.Text = "–"
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeButton.TextSize = 14
MinimizeButton.Parent = TitleBar

local UICornerMin = Instance.new("UICorner")
UICornerMin.CornerRadius = UDim.new(0, 6)
UICornerMin.Parent = MinimizeButton

-- Área de contenido
local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Size = UDim2.new(1, 0, 1, -40)
Content.Position = UDim2.new(0, 0, 0, 40)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 6
Content.Parent = ESPFrame

-- ===== SECTION FACTORY =====
local function createSection(name, parent)
    local sectionFrame = Instance.new("Frame")
    sectionFrame.Size = UDim2.new(1, 0, 0, 40)
    sectionFrame.BackgroundTransparency = 1
    sectionFrame.Parent = parent

    local sectionLabel = Instance.new("TextLabel")
    sectionLabel.Size = UDim2.new(1, 0, 0, 20)
    sectionLabel.BackgroundTransparency = 1
    sectionLabel.Font = Enum.Font.GothamSemibold
    sectionLabel.Text = name
    sectionLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
    sectionLabel.TextSize = 11
    sectionLabel.TextXAlignment = Enum.TextXAlignment.Left
    sectionLabel.Parent = sectionFrame

    return sectionFrame
end

-- Toggle factory
local function createToggle(title, flagRef, parent)
    local toggleFrame = Instance.new("Frame")
    toggleFrame.Size = UDim2.new(1, 0, 0, 32)
    toggleFrame.BackgroundTransparency = 1
    toggleFrame.Parent = parent

    local toggleLabel = Instance.new("TextLabel")
    toggleLabel.Size = UDim2.new(0.7, 0, 1, 0)
    toggleLabel.BackgroundTransparency = 1
    toggleLabel.Font = Enum.Font.Gotham
    toggleLabel.Text = title
    toggleLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
    toggleLabel.TextSize = 10
    toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
    toggleLabel.Parent = toggleFrame

    local toggleButton = Instance.new("TextButton")
    toggleButton.Size = UDim2.new(0.3, 0, 0.6, 0)
    toggleButton.Position = UDim2.new(0.7, 0, 0.2, 0)
    toggleButton.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
    toggleButton.BackgroundTransparency = 0.5
    toggleButton.Text = flagRef and "ON" or "OFF"
    toggleButton.Font = Enum.Font.Gotham
    toggleButton.TextColor3 = flagRef and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(200, 50, 50)
    toggleButton.TextSize = 9
    toggleButton.Parent = toggleFrame

    local UICornerToggle = Instance.new("UICorner")
    UICornerToggle.CornerRadius = UDim.new(0, 4)
    UICornerToggle.Parent = toggleButton

    toggleButton.MouseButton1Click:Connect(function()
        flagRef = not flagRef
        toggleButton.Text = flagRef and "ON" or "OFF"
        toggleButton.BackgroundColor3 = flagRef and Color3.fromRGB(60, 180, 90) or Color3.fromRGB(60, 70, 90)
        toggleButton.TextColor3 = flagRef and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(200, 50, 50)
    end)

    return toggleFrame
end

-- Color picker factory (simple)
local function createColorPicker(title, colorRef, parent)
    local colorFrame = Instance.new("Frame")
    colorFrame.Size = UDim2.new(1, 0, 0, 32)
    colorFrame.BackgroundTransparency = 1
    colorFrame.Parent = parent

    local colorLabel = Instance.new("TextLabel")
    colorLabel.Size = UDim2.new(0.7, 0, 1, 0)
    colorLabel.BackgroundTransparency = 1
    colorLabel.Font = Enum.Font.Gotham
    colorLabel.Text = title
    colorLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
    colorLabel.TextSize = 10
    colorLabel.TextXAlignment = Enum.TextXAlignment.Left
    colorLabel.Parent = colorFrame

    local colorDisplay = Instance.new("TextButton")
    colorDisplay.Size = UDim2.new(0.3, 0, 0.6, 0)
    colorDisplay.Position = UDim2.new(0.7, 0, 0.2, 0)
    colorDisplay.BackgroundColor3 = colorRef
    colorDisplay.BackgroundTransparency = 0.3
    colorDisplay.Text = ""
    colorDisplay.Font = Enum.Font.SourceSans
    colorDisplay.Parent = colorFrame

    local UICornerColor = Instance.new("UICorner")
    UICornerColor.CornerRadius = UDim.new(0, 4)
    UICornerColor.Parent = colorDisplay

    colorDisplay.MouseButton1Click:Connect(function()
        local newColor = colorDisplay.BackgroundColor3 == Color3.fromRGB(255, 50, 50)
            and Color3.fromRGB(50, 255, 100)
            or Color3.fromRGB(255, 50, 50)
        colorDisplay.BackgroundColor3 = newColor
        colorRef = newColor
    end)

    return colorFrame
end

-- ===== SECCIONES =====
createSection("GENERALES", Content)
createToggle("ESP Enabled", ESP.Enabled, Content)
createToggle("Cuadros", ESP.Box, Content)
createToggle("Nombres", ESP.Name, Content)
createToggle("Distancia", ESP.Distance, Content)
createToggle("Salud", ESP.Health, Content)
createToggle("Check de equipo", ESP.TeamCheck, Content)
createToggle("Rastreadores", ESP.Tracers, Content)

createSection("AVANZADO", Content)
createToggle("Cuadros llenos", ESP.BoxFilled, Content)

createSection("COLORES", Content)
createColorPicker("Color Cuadros", ESP.BoxColor, Content)
createColorPicker("Color Nombres", ESP.TextColor, Content)
createColorPicker("Color Rastreadores", ESP.TracerColor, Content)

-- Slider distancia
local sliderFrame = Instance.new("Frame")
sliderFrame.Size = UDim2.new(1, 0, 0, 40)
sliderFrame.BackgroundTransparency = 1
sliderFrame.Parent = Content

local sliderLabel = Instance.new("TextLabel")
sliderLabel.Size = UDim2.new(0.6, 0, 0, 20)
sliderLabel.BackgroundTransparency = 1
sliderLabel.Font = Enum.Font.Gotham
sliderLabel.Text = "Distancia máxima: " .. ESP.MaxDistance .. "m"
sliderLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
sliderLabel.TextSize = 10
sliderLabel.Parent = sliderFrame

local sliderButton = Instance.new("TextButton")
sliderButton.Size = UDim2.new(0.4, 0, 0, 28)
sliderButton.Position = UDim2.new(0.6, 0, 0, 0)
sliderButton.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
sliderButton.BackgroundTransparency = 0.5
sliderButton.Text = "→"
sliderButton.Font = Enum.Font.Gotham
sliderButton.TextColor3 = Color3.fromRGB(255, 255, 255)
sliderButton.TextSize = 10
sliderButton.Parent = sliderFrame

local UICornerSlider = Instance.new("UICorner")
UICornerSlider.CornerRadius = UDim.new(0, 4)
UICornerSlider.Parent = sliderButton

sliderButton.MouseButton1Click:Connect(function()
    ESP.MaxDistance = ESP.MaxDistance + 200
    if ESP.MaxDistance > 5000 then ESP.MaxDistance = 100 end
    sliderLabel.Text = "Distancia máxima: " .. ESP.MaxDistance .. "m"
end)

-- ===== MINIMIZE / CLOSE =====
local isMinimized = false

MinimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        tween(ESPFrame, {Size = UDim2.new(0, 380, 0, 36)}, 0.2)
        Content.Visible = false
        MinimizeButton.Text = "+"
    else
        tween(ESPFrame, {Size = UDim2.new(0, 380, 0, 520)}, 0.2)
        Content.Visible = true
        MinimizeButton.Text = "–"
    end
end)

CloseButton.MouseButton1Click:Connect(function()
    ESPFrame.Visible = false
end)

-- ===== DRAG =====
local dragging = false
local dragStart = nil
local startPos = nil
local dragInput = nil

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = ESPFrame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        ESPFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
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

-- ===== ESP RENDERING =====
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
                        ESP.BoxFilled and 2000 / pos.Z or 1000 / pos.Z,
                        ESP.BoxFilled and 3000 / pos.Z or 1500 / pos.Z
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
                        if ESP.Distance then
                            local distText = ESP.DistanceFormat == "km" and (dist/1000).."km" or math.floor(dist).."m"
                            text = text .. " [" .. distText .. "]"
                        end
                        if ESP.Health then
                            local hp = ESP.HealthFormat == "num" and math.floor(hum.Health) or "Alive"
                            text = text .. " HP:" .. hp
                        end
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

print("[Eastern War ESP v3] Loaded - UI debería estar visible")
print("[Eastern War ESP] Frame visible: " .. tostring(ESPFrame.Visible))
print("[Eastern War ESP] Frame parent: " .. tostring(ESPFrame.Parent and ESPFrame.Parent.Name or "nil"))