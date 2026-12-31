-- Eastern War ESP Hub vFinal2 — Not Yet. interface, no keysystem
-- Place ID: 16740784399 | Only tab: ESP (configurable por el usuario)
-- vFinal2: SIEMPRE crea un ScreenGui propio (Frame directo a CoreGui/PlayerGui no renderiza)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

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
    BoxFilled = false,
    DistanceFormat = "m",
    HealthFormat = "num",
}

-- ===== UTILIDADES =====
local function tween(obj, props, time)
    pcall(function()
        TweenService:Create(obj, TweenInfo.new(time or 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end)
end

-- Crea/entrega SIEMPRE un ScreenGui visible como padre de la UI
local function getScreenGuiSafe()
    -- Intento 1: parentar un ScreenGui nuevo a CoreGui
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
    -- Intento 2: PlayerGui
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
    -- Intento 3: ScreenGui en Workspace (último recurso)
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

-- ===== UI PRINCIPAL =====
local ESPFrame = Instance.new("Frame")
ESPFrame.Name = "EasternWarESP"
ESPFrame.Size = UDim2.new(0, 380, 0, 540)
ESPFrame.Position = UDim2.new(0.5, -190, 0.5, -270)
ESPFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
ESPFrame.BackgroundTransparency = 0.3
ESPFrame.BorderSizePixel = 0
ESPFrame.Active = true
ESPFrame.Draggable = true
ESPFrame.Parent = uiGui
ESPFrame.Visible = true -- Aparece AUTOMÁTICAMENTE al cargar

print("[Eastern War ESP] Frame creado. Visible=" .. tostring(ESPFrame.Visible) .. " Padre=" .. tostring(ESPFrame.Parent and ESPFrame.Parent.Name or "nil"))

-- Esquinas redondeadas
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 14)
UICorner.Parent = ESPFrame

-- Barra de título
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(15, 17, 27)
TitleBar.BackgroundTransparency = 0.2
TitleBar.BorderSizePixel = 0
TitleBar.Parent = ESPFrame

local UICornerTitle = Instance.new("UICorner")
UICornerTitle.CornerRadius = UDim.new(0, 14)
UICornerTitle.Parent = TitleBar

-- Título
local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -90, 1, 0)
TitleText.Position = UDim2.new(0, 14, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Font = Enum.Font.GothamBold
TitleText.Text = "Eastern War ESP"
TitleText.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleText.TextSize = 15
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

-- Botón cerrar
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 26, 0, 26)
CloseButton.Position = UDim2.new(1, -30, 0, 7)
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseButton.Text = "×"
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 15
CloseButton.Parent = TitleBar
local UICornerClose = Instance.new("UICorner")
UICornerClose.CornerRadius = UDim.new(0, 8)
UICornerClose.Parent = CloseButton

-- Botón minimizar
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.new(0, 26, 0, 26)
MinimizeButton.Position = UDim2.new(1, -58, 0, 7)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
MinimizeButton.Text = "–"
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeButton.TextSize = 15
MinimizeButton.Parent = TitleBar
local UICornerMin = Instance.new("UICorner")
UICornerMin.CornerRadius = UDim.new(0, 8)
UICornerMin.Parent = MinimizeButton

-- Contenido scrollable
local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Size = UDim2.new(1, 0, 1, -44)
Content.Position = UDim2.new(0, 0, 0, 44)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 6
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = ESPFrame

-- ===== FÁBRICA DE SECCIONES =====
local function createSection(name, parent)
    local section = Instance.new("Frame")
    section.Size = UDim2.new(1, -12, 0, 30)
    section.Position = UDim2.new(0, 6, 0, 0)
    section.BackgroundTransparency = 1
    section.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamSemibold
    label.Text = name
    label.TextColor3 = Color3.fromRGB(170, 170, 190)
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = section

    return section
end

-- Toggle funcional: realmente actualiza ESP.[key]
local function createToggle(title, key, parent)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -12, 0, 34)
    row.Position = UDim2.new(0, 6, 0, 0)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Gotham
    label.Text = title
    label.TextColor3 = Color3.fromRGB(210, 210, 220)
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.3, 0, 0.6, 0)
    btn.Position = UDim2.new(0.7, 0, 0.2, 0)
    btn.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
    btn.BackgroundTransparency = 0.4
    btn.Text = ESP[key] and "ON" or "OFF"
    btn.Font = Enum.Font.GothamBold
    btn.TextColor3 = ESP[key] and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(200, 50, 50)
    btn.TextSize = 10
    btn.Parent = row
    local cBtn = Instance.new("UICorner")
    cBtn.CornerRadius = UDim.new(0, 6)
    cBtn.Parent = btn

    btn.MouseButton1Click:Connect(function()
        ESP[key] = not ESP[key]
        btn.Text = ESP[key] and "ON" or "OFF"
        btn.BackgroundColor3 = ESP[key] and Color3.fromRGB(60, 180, 90) or Color3.fromRGB(60, 70, 90)
        btn.TextColor3 = ESP[key] and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(200, 50, 50)
    end)
    return row
end

-- Picker de color simple (cambia entre dos colores y actualiza ESP[key])
local function createColorPicker(title, key, parent)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -12, 0, 34)
    row.Position = UDim2.new(0, 6, 0, 0)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Gotham
    label.Text = title
    label.TextColor3 = Color3.fromRGB(210, 210, 220)
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local box = Instance.new("TextButton")
    box.Size = UDim2.new(0.3, 0, 0.6, 0)
    box.Position = UDim2.new(0.7, 0, 0.2, 0)
    box.BackgroundColor3 = ESP[key]
    box.BackgroundTransparency = 0.3
    box.Text = ""
    box.Font = Enum.Font.SourceSans
    box.Parent = row
    local cBox = Instance.new("UICorner")
    cBox.CornerRadius = UDim.new(0, 6)
    cBox.Parent = box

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
createSection("GENERALES", Content)
createToggle("ESP Enabled", "Enabled", Content)
createToggle("Cuadros", "Box", Content)
createToggle("Nombres", "Name", Content)
createToggle("Distancia", "Distance", Content)
createToggle("Salud", "Health", Content)
createToggle("Check de equipo", "TeamCheck", Content)
createToggle("Rastreadores", "Tracers", Content)

createSection("AVANZADO", Content)
createToggle("Cuadros llenos", "BoxFilled", Content)

createSection("COLORES", Content)
createColorPicker("Color Cuadros", "BoxColor", Content)
createColorPicker("Color Nombres", "TextColor", Content)
createColorPicker("Color Rastreadores", "TracerColor", Content)

-- Slider de distancia máxima
local sliderRow = Instance.new("Frame")
sliderRow.Size = UDim2.new(1, -12, 0, 40)
sliderRow.Position = UDim2.new(0, 6, 0, 0)
sliderRow.BackgroundTransparency = 1
sliderRow.Parent = Content

local sliderLabel = Instance.new("TextLabel")
sliderLabel.Size = UDim2.new(0.6, 0, 0, 22)
sliderLabel.BackgroundTransparency = 1
sliderLabel.Font = Enum.Font.Gotham
sliderLabel.Text = "Distancia máxima: " .. ESP.MaxDistance .. "m"
sliderLabel.TextColor3 = Color3.fromRGB(210, 210, 220)
sliderLabel.TextSize = 11
sliderLabel.Parent = sliderRow

local sliderBtn = Instance.new("TextButton")
sliderBtn.Size = UDim2.new(0.4, 0, 0, 28)
sliderBtn.Position = UDim2.new(0.6, 0, 0, 0)
sliderBtn.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
sliderBtn.BackgroundTransparency = 0.4
sliderBtn.Text = "→"
sliderBtn.Font = Enum.Font.GothamBold
sliderBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
sliderBtn.TextSize = 11
sliderBtn.Parent = sliderRow
local cSlider = Instance.new("UICorner")
cSlider.CornerRadius = UDim.new(0, 6)
cSlider.Parent = sliderBtn

sliderBtn.MouseButton1Click:Connect(function()
    ESP.MaxDistance = ESP.MaxDistance + 200
    if ESP.MaxDistance > 5000 then ESP.MaxDistance = 100 end
    sliderLabel.Text = "Distancia máxima: " .. ESP.MaxDistance .. "m"
end)

-- ===== MINIMIZAR / CERRAR =====
local minimized = false
MinimizeButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        tween(ESPFrame, {Size = UDim2.new(0, 380, 0, 40)}, 0.2)
        Content.Visible = false
        MinimizeButton.Text = "+"
    else
        tween(ESPFrame, {Size = UDim2.new(0, 380, 0, 540)}, 0.2)
        Content.Visible = true
        MinimizeButton.Text = "–"
    end
end)

CloseButton.MouseButton1Click:Connect(function()
    ESPFrame.Visible = false
end)

-- ===== ARRASTRAR VENTANA =====
local dragging = false
local dragStart, startPos, dragInput = nil, nil, nil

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

print("[Eastern War ESP vFinal2] Loaded - UI visible automáticamente (sin presionar nada)")
print("[Eastern War ESP vFinal2] uiGui=" .. tostring(uiGui and uiGui.Name or "nil") .. " FrameVisible=" .. tostring(ESPFrame.Visible))