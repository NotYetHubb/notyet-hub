-- Deobfuscated by 2zvh | discord.gg/syncrypt

if _G.NotYetHub_Loaded then
	local CoreGui = game:GetService("CoreGui")

	for _, item in ipairs({
		"AlexxHub_MacroGUI",
		"AlexxHub_SilentFOV",
		"NexusInvisBtn",
		"Float_Macro",
		"Float_MacroNormal",
		"Float_SilentAim",
		"Float_AutoShoot",
		"Float_AutoShootAgres",
		"Float_AutoEquip",
		"Float_AutoFarm",
		"NotYetHubSoundChanger",
		"Euphoria",
	}) do
		local v = CoreGui:FindFirstChild(item)

		if v then
			pcall(function()
				v:Destroy()
			end)
		end
	end

	for _, child in ipairs(CoreGui:GetChildren()) do
		if child.Name == "AlexxHub_TeamESP" then
			pcall(function()
				child:Destroy()
			end)
		end
	end

	pcall(function()
		if gethui then
			local hui = gethui()

			for _, item in ipairs({ "NotYetHubSoundChanger", "Euphoria" }) do
				local v = hui:FindFirstChild(item)

				if v then
					v:Destroy()
				end
			end
		end
	end)
end

_G.NotYetHub_Loaded = true

local tbl = {
	[92876937625630] = true,
	[81344624573389] = true,
	[122322877012159] = true,
	[75456685765982] = true,
}

local tbl2 = { [7219654364] = true, [7155018773] = true }

if not ({
	[135856908115931] = true,
	[131117978948830] = true,
	[74084441161738] = true,
	[134963371142373] = true,
})[game.PlaceId] then
	if tbl[game.PlaceId] then
		return
	end

	if tbl2[game.GameId] then
		return
	end
end

local Beta = loadstring(game:HttpGet("https://pastefy.app/KPMAsWwO/raw"))():init("Alexx/Beta", { title = "NotYetHub", config_name = "Alexx/Beta", width = 500, height = 420, resizable = false })
Beta:set_version("buyer")
local uiStroke = Beta.__window.main:FindFirstChildOfClass("UIStroke")

if uiStroke then
	uiStroke.Color = Color3.new(1, 1, 1)
	uiStroke.Thickness = 2
end

Beta:create_open_button({
	text = "NotYetHub",
	size = UDim2.new(0, 130, 0, 32),
	position = UDim2.new(0.5, -65, 0, 12),
	draggable = true,
})

local tbl3 = { Tab = function(arg, arg2)
	local v = Beta:create_tab(arg2.Title, arg2.Icon or "rbxassetid://10734950326")

	return {
		Section = function(arg3, options)
			v:create_divider(options.Title or "")
			return arg3
		end,
		Toggle = function(arg3, options)
			local value = options.Value

			if value == nil then
				value = options.Default
			end

			return v:create_checkbox({ title = options.Title or "Option", default = value, callback = options.Callback })
		end,
		Module = function(arg3, options)
			local value = options.Value

			if value == nil then
				value = options.Default
			end

			return v:create_module({ title = options.Title or "Module", default = value, callback = options.Callback })
		end,
		Dropdown = function(arg3, options)
			local value = options.Value

			if value == nil then
				value = options.Default
			end

			return v:create_dropdown({
				title = options.Title or "Select",
				options = options.Values or options.Options or {},
				default = value,
				multi_selection = options.Multi == true,
				callback = options.Callback,
			})
		end,
		Slider = function(arg3, arg4)
			local options = arg4.Value or {}
			local min = options.Min or arg4.Minimum or 0
			local max = options.Max or arg4.Maximum or 100
			local default = options.Default or arg4.Default or min
			local step = arg4.Step
			local n = 1

			if step and step > 0 then
				local count = 0
				local v2 = step

				while math.abs(v2 - math.floor(v2 + 0.5)) > 1e-08 do
					count += 1
					v2 *= 10
					if not (count < 6) then
						break
					end
				end

				n = math.max(1, count)
			end

			return v:create_slider({
				title = arg4.Title or "Slider",
				minimum = min,
				maximum = max,
				default = default,
				rounding = n,
				callback = function(arg5)
					if step and step > 0 then
						local n2 = math.clamp(min + math.floor((arg5 - min) / step + 0.5) * step, min, max)
						arg5 = tonumber(string.format("%." .. n .. "f", n2)) or n2
					end

					if arg4.Callback then
						arg4.Callback(arg5)
					end
				end,
			})
		end,
		Colorpicker = function(arg3, options)
			return v:create_colorpicker({ title = options.Title or "Color", default = options.Default, callback = options.Callback })
		end,
		Button = function(arg3, options)
			return v:create_button({ title = options.Title or "Button", callback = options.Callback })
		end,
		Textbox = function(arg3, arg4)
			local ok, result = pcall(function()
				return v:create_textbox({
					title = arg4.Title or "Input",
					placeholder = arg4.Placeholder or arg4.PlaceholderText or "ID",
					callback = arg4.Callback,
				})
			end)

			if ok then
				return result
			end
			return nil
		end,
		Paragraph = function(arg3, arg4)
			local title = arg4.Title or ""
			local content = arg4.Content or ""
			local v2 = v
			local createDivider = v.create_divider
			local str

			if content ~= "" then
				str = " · " .. content or ""
			else
				str = ""
				createDivider(v2, title .. str)
				return
			end

			createDivider(v2, title .. str)
		end,
	}
end }

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local localPlayer = Players.LocalPlayer
local player2 = localPlayer
local v = _G
local v2

if type(getgenv) ~= "function" then
	v2 = v
else
	local ok, result = pcall(getgenv)

	if ok then
		if type(result) ~= "table" then
			v2 = v
		else
			v2 = result
		end
	else
		v2 = v
	end
end

local NotYetHubRunToken = {}
v2.NotYetHub_RunToken = NotYetHubRunToken

Beta:on_close(function()
	v2.NotYetHub_RunToken = nil
end)

local function fn()
	return v2.NotYetHub_RunToken == NotYetHubRunToken
end

local ok, result = pcall(function()
	return require(ReplicatedStorage.Client.Modules.MatchState)
end)

local ok2, result2 = pcall(function()
	return require(ReplicatedStorage.Client.Modules.ClientGlobals)
end)

if not (ok and result) then
	result = nil
end

if ok2 then
	result2 = result2 or nil
else
	result2 = nil
end

local v3 = result
local v4 = result2
local flag = false
local phase

local object = { actualizarEstadoRonda = function()
	if v3 then
		if v4 then
			local ok3, result3 = pcall(function()
				return v3.getGameId(localPlayer)
			end)

			if ok3 then
				if not result3 then
					flag = false
					phase = nil
					return
				end

				local ok4, result4 = pcall(function()
					return v4.RunningGames:TryIndex({ result3 })
				end)

				if ok4 then
					if result4 then
						phase = result4.Phase
						flag = result4.Phase == "InGame" and result4.CurrentRoundEnded ~= true
						return
					end

					flag = false
					phase = nil
					return
				end

				flag = false
				phase = nil
				return
			end

			flag = false
			phase = nil
			return
		end

		flag = false
		phase = nil
		return
	end

	flag = false
	phase = nil
end }

task.spawn(function()
	while true do
		if task.wait(0.1) then
			if fn() then
				object.actualizarEstadoRonda()
				continue
			end
			return
		end

		break
	end
end)

object.estaEnLobby = function()
	return not flag
end

object.getCurrentCamera = function()
	return Workspace.CurrentCamera
end

local tbl4 = {
	EspTab = tbl3:Tab({ Title = "ESP", Icon = "rbxassetid://100033680381365" }),
	AimTab = tbl3:Tab({ Title = "Combat", Icon = "rbxassetid://81872698913435" }),
	KnifeTab = tbl3:Tab({ Title = "Knife", Icon = "rbxassetid://124448418211665" }),
	FloatTab = tbl3:Tab({ Title = "Buttons", Icon = "rbxassetid://130703864968637" }),
	AutoFarmTab = tbl3:Tab({ Title = "Auto Farm", Icon = "rbxassetid://105888023317688" }),
	TeleportTab = tbl3:Tab({ Title = "Match", Icon = "rbxassetid://135609604299893" }),
	GraficosTab = tbl3:Tab({ Title = "Graphics", Icon = "rbxassetid://110150589884127" }),
	AnimsTab = tbl3:Tab({ Title = "Animations", Icon = "rbxassetid://139192589041315" }),
	SoundsTab = tbl3:Tab({ Title = "Sounds", Icon = "rbxassetid://134397426600888" }),
	EffectsTab = tbl3:Tab({ Title = "Effects", Icon = "rbxassetid://82782200506348" }),
	SettingsTab = tbl3:Tab({ Title = "Utilities", Icon = "rbxassetid://112148279212860" }),
	ScriptsTab = tbl3:Tab({ Title = "Scripts", Icon = "rbxassetid://10734950326" }),
}

local floatTab = tbl4.FloatTab
local knifeTab = tbl4.KnifeTab
local autoFarmTab = tbl4.AutoFarmTab
local teleportTab = tbl4.TeleportTab
local graficosTab = tbl4.GraficosTab
local animsTab = tbl4.AnimsTab
local soundsTab = tbl4.SoundsTab
local effectsTab = tbl4.EffectsTab
local settingsTab = tbl4.SettingsTab
local scriptsTab = tbl4.ScriptsTab
local tbl5 = { MaxDistance = 2500, RefreshInterval = 0.15 }
local flag2 = false
local n = 15
local flag3 = false
local n2 = 15
local vector = Vector3.new(2, 2, 1)
local vector2 = Vector3.new(n, n, n)
local vector3 = Vector3.new(n2, n2, n2)
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
local filterDescendantsInstances = {}
local n3 = 0
local flag4 = false
local flag5 = false
local flag6 = false
local str = "Head"
local tbl6 = { "UpperTorso", "Torso", "HumanoidRootPart" }
v2.NotYetHubTargetPart = nil
v2.NotYetHubAutoShootTarget = nil
v2.AutoEquipEnabled = false
v2.AutoEquipEnabled2 = false
local vector22 = Vector2.new(0, 0)
local n4 = 0
local n5 = 20
local vector23 = Vector2.new()
local n6 = 0
local n7 = 20

local tbl7 = {
	Cooldown = 0.18,
	HoldExtra = 0.05,
	LastFire = 0,
	LastFind = 0,
	FindInterval = 0.06,
	CachedTarget = nil,
	Conn = nil,
	RayParams = nil,
}

local filterDescendantsInstances2 = {}
local tbl8 = { "Head", "HumanoidRootPart", "UpperTorso", "Torso" }
local tbl9 = { "Head", "UpperTorso", "Torso", "HumanoidRootPart" }

local tbl10 = {
	EspEnabled = false,
	BoxEnabled = false,
	SkeletonEnabled = false,
	HealthEnabled = false,
	HighlightEnabled = false,
	TracersEnabled = false,
	SelfEsp = false,
	Thickness = 1,
	BoxColor = Color3.new(0, 0, 1),
	SkeletonColor = Color3.new(1, 1, 1),
	HighlightColor = Color3.fromRGB(0, 170, 255),
	TracerColor = Color3.new(1, 1, 1),
}

local tbl11 = {}
local n8 = 0

object.getScoreboard = function()
	local playerGui = localPlayer:FindFirstChild("PlayerGui")

	if playerGui then
		playerGui = playerGui:FindFirstChild("Main")

		if playerGui then
			playerGui = playerGui:FindFirstChild("MainGameFrame")
			if playerGui then
				return (playerGui:FindFirstChild("IngameScore"))
			end
		end
	end

	return playerGui
end

object.refreshTeams = function(arg)
	local now = os.clock()
	if not arg and now - n8 < tbl5.RefreshInterval then
		return tbl11
	end
	n8 = now
	local tbl12 = {}
	local v5 = object.getScoreboard()

	if v5 then
		local teamRed = v5:FindFirstChild("TeamRed")
		local teamBlue = v5:FindFirstChild("TeamBlue")

		if teamRed then
			for _, child in ipairs(teamRed:GetChildren()) do
				tbl12[string.lower(child.Name)] = "Red"
			end
		end

		if teamBlue then
			for _, child in ipairs(teamBlue:GetChildren()) do
				tbl12[string.lower(child.Name)] = "Blue"
			end
		end
	end

	tbl11 = tbl12
	return tbl12
end

object.getPlayerTeam = function(player)
	if player then
		local v5 = object.refreshTeams(false)
		local v6 = v5[string.lower(player.Name)]
		if v6 or not player.DisplayName then
			return v6
		end
		return v5[string.lower(player.DisplayName)]
	end

	return nil
end

object.isEnemy = function(arg)
	if arg then
		if arg ~= localPlayer then
			local v5 = object.getPlayerTeam(localPlayer)
			local v6 = object.getPlayerTeam(arg)

			if v5 then
				if v6 then
					return v5 ~= v6
				end
				return false
			end

			return false
		end

		return false
	end

	return false
end

object.destroyChild = function(arg, arg2)
	if arg then
		local v5 = arg:FindFirstChild(arg2)

		if v5 then
			v5:Destroy()
		end
	end
end

object.clearHitboxes = function(arg)
	if arg then
		object.destroyChild(arg, "GhostHitbox")
		object.destroyChild(arg, "WallGhostHitbox")
	end
end

local tbl12 = {}

task.spawn(function()
	pcall(function()
		local v5 = CoreGui

		pcall(function()
			if type(gethui) == "function" then
				local hui = gethui()

				if typeof(hui) == "Instance" then
					v5 = hui
				end
			end
		end)

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "NotYetHubDrawESP"
		screenGui.ResetOnSpawn = false
		screenGui.IgnoreGuiInset = true
		screenGui.Parent = v5

		local tbl13 = {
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
			{ "Head", "Torso" },
			{ "Torso", "Left Arm" },
			{ "Torso", "Right Arm" },
			{ "Torso", "Left Leg" },
			{ "Torso", "Right Leg" },
		}

		local function fn2(parent, backgroundColor3)
			local frame = Instance.new("Frame")
			frame.AnchorPoint = Vector2.new(0.5, 0.5)
			frame.BorderSizePixel = 0
			frame.BackgroundColor3 = Color3.new(0, 0, 0)
			frame.Visible = false
			frame.ZIndex = 4
			frame.Parent = parent
			local frame2 = Instance.new("Frame")
			frame2.AnchorPoint = Vector2.new(0.5, 0.5)
			frame2.BorderSizePixel = 0
			frame2.BackgroundColor3 = backgroundColor3
			frame2.Visible = false
			frame2.ZIndex = 5
			frame2.Parent = parent
			return { Outline = frame, Line = frame2 }
		end

		local function fn3(arg, arg2, arg3)
			local magnitude = (arg2 - arg3).Magnitude
			local rotation = math.deg(math.atan2(arg3.Y - arg2.Y, arg3.X - arg2.X))
			local n9 = (arg2 + arg3) / 2
			arg.Outline.Size = UDim2.new(0, magnitude + 2, 0, tbl10.Thickness + 2)
			arg.Outline.Position = UDim2.new(0, n9.X, 0, n9.Y)
			arg.Outline.Rotation = rotation
			arg.Outline.Visible = true
			arg.Line.Size = UDim2.new(0, magnitude, 0, tbl10.Thickness)
			arg.Line.Position = UDim2.new(0, n9.X, 0, n9.Y)
			arg.Line.Rotation = rotation
			arg.Line.Visible = true
		end

		local function fn4(arg)
			arg.Line.Visible = false
			arg.Outline.Visible = false
		end

		local function fn5(player)
			if tbl12[player] then
				return
			end
			local folder = Instance.new("Folder")
			folder.Parent = screenGui
			local tbl14 = { Folder = folder, Box = {}, Skeleton = {}, Highlight = Instance.new("Highlight") }
			tbl14.Highlight.Parent = folder
			tbl14.Highlight.FillColor = tbl10.HighlightColor
			tbl14.Highlight.FillTransparency = 1
			tbl14.Highlight.OutlineTransparency = 0
			tbl14.Highlight.OutlineColor = tbl10.HighlightColor
			tbl14.Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			tbl14.Highlight.Enabled = false

			for i = 1, 8 do
				tbl14.Box[i] = fn2(folder, tbl10.BoxColor)
			end

			for i = 1, #tbl13 do
				tbl14.Skeleton[i] = fn2(folder, tbl10.SkeletonColor)
			end

			local function fn6(textSize, textColor3)
				local textLabel = Instance.new("TextLabel")
				textLabel.BackgroundTransparency = 1
				textLabel.Font = Enum.Font.GothamBold
				textLabel.TextColor3 = textColor3
				textLabel.TextStrokeTransparency = 0
				textLabel.TextSize = textSize
				textLabel.Visible = false
				textLabel.ZIndex = 6
				textLabel.Parent = folder
				return textLabel, 457879817
			end

			tbl14.Name = fn6(11, Color3.new(1, 1, 1))
			tbl14.Distance = fn6(9, Color3.fromRGB(200, 200, 200))
			tbl14.HealthBG = Instance.new("Frame")
			tbl14.HealthBG.BorderSizePixel = 0
			tbl14.HealthBG.BackgroundColor3 = Color3.new(0, 0, 0)
			tbl14.HealthBG.Visible = false
			tbl14.HealthBG.Parent = folder
			tbl14.HealthFill = Instance.new("Frame")
			tbl14.HealthFill.BorderSizePixel = 0
			tbl14.HealthFill.BackgroundColor3 = Color3.new(0, 1, 0)
			tbl14.HealthFill.Parent = tbl14.HealthBG
			tbl14.Tracer = fn2(folder, tbl10.TracerColor)
			tbl12[player] = tbl14
		end

		local function fn6(player)
			local v6 = tbl12[player]

			if v6 then
				pcall(function()
					v6.Folder:Destroy()
				end)

				tbl12[player] = nil
			end
		end

		Players.PlayerAdded:Connect(fn5)
		Players.PlayerRemoving:Connect(fn6)

		for _, player in ipairs(Players:GetPlayers()) do
			fn5(player)
		end

		task.spawn(function()
			while fn() do
				object.refreshTeams(true)
				task.wait(tbl5.RefreshInterval)
			end
		end)

		RunService.RenderStepped:Connect(function()
			if fn() then
				local currentCamera = Workspace.CurrentCamera

				if currentCamera then
					local v6 = object.estaEnLobby()

					for k, value in pairs(tbl12) do
						local character = k.Character
						local humanoid, humanoidRootPart, head

						if character then
							humanoid = character:FindFirstChildOfClass("Humanoid")
							humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
							head = character:FindFirstChild("Head")
						else
							humanoid = character
							humanoidRootPart = character
							head = character
						end

						local flag7 = k == localPlayer
						local selfEsp

						if flag7 then
							selfEsp = tbl10.SelfEsp or not flag7
						else
							selfEsp = not flag7
							selfEsp = object.isEnemy(k)
						end

						local flag8 = character and humanoid and humanoidRootPart and head and humanoid.Health > 0
						local flag9 = not v6

						if not v6 then
							flag9 = selfEsp
						end

						if flag9 then
							if flag8 then
								if tbl10.EspEnabled then
									value.Highlight.Enabled = true
									value.Highlight.Adornee = character
									value.Highlight.FillTransparency = 1
									value.Highlight.OutlineTransparency = 0
									value.Highlight.FillColor = tbl10.HighlightColor
									value.Highlight.OutlineColor = tbl10.HighlightColor
								else
									value.Highlight.Enabled = false
								end
							else
								value.Highlight.Enabled = false
							end
						else
							flag8 = flag9
							value.Highlight.Enabled = false
						end

						local boxEnabled = tbl10.BoxEnabled or tbl10.SkeletonEnabled or tbl10.HealthEnabled or tbl10.TracersEnabled

						if flag8 then
							if boxEnabled then
								local v7, v8 = currentCamera:WorldToViewportPoint(humanoidRootPart.Position)

								if v8 and v7.Z > 0 then
									local v9 = currentCamera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
									local v10 = currentCamera:WorldToViewportPoint(humanoidRootPart.Position - Vector3.new(0, 3, 0))
									local n9 = math.abs(v9.Y - v10.Y)
									local n10 = n9 / 2
									local n11 = v7.X - n10 / 2
									local n12 = v7.X + n10 / 2
									local y = v9.Y
									local y2 = v10.Y

									if tbl10.BoxEnabled then
										local n13 = math.clamp(n10 * 0.25, 6, 15)
										fn3(value.Box[1], Vector2.new(n11, y), Vector2.new(n11 + n13, y))
										fn3(value.Box[2], Vector2.new(n11, y), Vector2.new(n11, y + n13))
										fn3(value.Box[3], Vector2.new(n12, y), Vector2.new(n12 - n13, y))
										fn3(value.Box[4], Vector2.new(n12, y), Vector2.new(n12, y + n13))
										fn3(value.Box[5], Vector2.new(n11, y2), Vector2.new(n11 + n13, y2))
										fn3(value.Box[6], Vector2.new(n11, y2), Vector2.new(n11, y2 - n13))
										fn3(value.Box[7], Vector2.new(n12, y2), Vector2.new(n12 - n13, y2))
										fn3(value.Box[8], Vector2.new(n12, y2), Vector2.new(n12, y2 - n13))
									else
										for _, value2 in pairs(value.Box) do
											fn4(value2)
										end
									end

									if tbl10.BoxEnabled then
										local textSize = math.clamp(math.ceil(n9 / 15), 10, 16)
										value.Name.Text = k.Name
										value.Name.TextSize = textSize
										value.Name.Position = UDim2.new(0, v7.X - 100, 0, y - textSize - 2)
										value.Name.Size = UDim2.new(0, 200, 0, textSize)
										value.Name.Visible = true
										value.Distance.Text = math.floor((currentCamera.CFrame.Position - humanoidRootPart.Position).Magnitude) .. "m"
										value.Distance.TextSize = math.clamp(math.ceil(n9 / 20), 8, 14)
										value.Distance.Position = UDim2.new(0, v7.X - 100, 0, y2 + 2)
										value.Distance.Size = UDim2.new(0, 200, 0, 10)
										value.Distance.Visible = true
									else
										value.Name.Visible = false
										value.Distance.Visible = false
									end

									if tbl10.HealthEnabled then
										value.HealthBG.Position = UDim2.new(0, n11 - 6, 0, y)
										value.HealthBG.Size = UDim2.new(0, 2, 0, n9)
										value.HealthBG.Visible = true
										local n13 = n9 * (humanoid.Health / math.max(humanoid.MaxHealth, 1))
										value.HealthFill.Size = UDim2.new(1, 0, 0, n13)
										value.HealthFill.Position = UDim2.new(0, 0, 1, -n13)
									else
										value.HealthBG.Visible = false
									end

									if tbl10.SkeletonEnabled then
										for i, item in ipairs(tbl13) do
											local v11 = character:FindFirstChild(item[1])
											local v12 = character:FindFirstChild(item[2])

											if v11 then
												if v12 then
													local v13 = currentCamera:WorldToViewportPoint(v11.Position)
													local v14 = currentCamera:WorldToViewportPoint(v12.Position)

													if not (v13.Z > 0) then
														fn4(value.Skeleton[i])
													elseif not (v14.Z > 0) then
														fn4(value.Skeleton[i])
													else
														fn3(value.Skeleton[i], Vector2.new(v13.X, v13.Y), Vector2.new(v14.X, v14.Y))
													end
												else
													fn4(value.Skeleton[i])
												end
											else
												fn4(value.Skeleton[i])
											end
										end
									else
										for _, value2 in pairs(value.Skeleton) do
											fn4(value2)
										end
									end

									if tbl10.TracersEnabled then
										local vector24 = Vector2.new(currentCamera.ViewportSize.X / 2, currentCamera.ViewportSize.Y)
										local character2 = localPlayer.Character

										if character2 and character2:FindFirstChild("Head") then
											local v11 = currentCamera:WorldToViewportPoint(character2.Head.Position)
											vector24 = Vector2.new(v11.X, v11.Y)
										end

										fn3(value.Tracer, vector24, Vector2.new(v7.X, v7.Y))
									else
										fn4(value.Tracer)
									end
								else
									for _, value2 in pairs(value.Box) do
										fn4(value2)
									end

									for _, value2 in pairs(value.Skeleton) do
										fn4(value2)
									end

									fn4(value.Tracer)
									value.Name.Visible = false
									value.Distance.Visible = false
									value.HealthBG.Visible = false
								end
							else
								for _, value2 in pairs(value.Box) do
									fn4(value2)
								end

								for _, value2 in pairs(value.Skeleton) do
									fn4(value2)
								end

								fn4(value.Tracer)
								value.Name.Visible = false
								value.Distance.Visible = false
								value.HealthBG.Visible = false
							end
						else
							for _, value2 in pairs(value.Box) do
								fn4(value2)
							end

							for _, value2 in pairs(value.Skeleton) do
								fn4(value2)
							end

							fn4(value.Tracer)
							value.Name.Visible = false
							value.Distance.Visible = false
							value.HealthBG.Visible = false
						end
					end
				end
			end
		end)
	end)
end)

object.buscarArma = function()
	local backpack = localPlayer:FindFirstChild("Backpack")
	local character = localPlayer.Character

	if backpack then
		for _, child in ipairs(backpack:GetChildren()) do
			if child:IsA("Tool") and child:FindFirstChild("fire") then
				return child
			end
		end
	end

	if character then
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") and child:FindFirstChild("fire") then
				return child
			end
		end

		local tool = character:FindFirstChildOfClass("Tool")

		if tool then
			if tool:FindFirstChild("Kill") then
				return nil
			end

			if tool:FindFirstChild("ActivateThrowing") then
				return nil
			end
		end
	end

	return nil
end

object.hasCombatTool = function(arg)
	if arg then
		arg = arg:FindFirstChildOfClass("Tool")
		if arg then
			return (arg:FindFirstChild("Kill") or arg:FindFirstChild("ThrowKill") or arg:FindFirstChild("ActivateThrowing")) ~= nil
		end
	end

	return arg
end

object.verificarEnemigosMacro = function()
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer and object.isEnemy(player) then
			local character = player.Character
			if character and character:FindFirstChild("Humanoid") and character.Humanoid.Health > 0 then
				return true
			end
		end
	end

	return false
end

object.ejecutarAccionMacro = function()
	if object.verificarEnemigosMacro() then
		local character = localPlayer.Character
		if not character or not character:FindFirstChild("Humanoid") then
			return
		end

		if not (character.Humanoid.Health <= 0) then
			if object.hasCombatTool(character) then
				return
			end
			local backpack = localPlayer:FindFirstChild("Backpack")
			local v5 = object.buscarArma()

			if v5 then
				task.spawn(function()
					character.Humanoid:EquipTool(v5)
					task.wait(0.04)
					v5:Activate()
					task.wait(0.1)
					if v5.Parent ~= character or not backpack then
						return
					end
					v5.Parent = backpack
				end)

				return
			end

			return
		end
	end
end

object.buscarArmaMacro2 = function()
	local backpack = localPlayer:FindFirstChild("Backpack")
	local character = localPlayer.Character
	if character and object.hasCombatTool(character) then
		return nil
	end

	if backpack then
		for _, child in ipairs(backpack:GetChildren()) do
			if child:IsA("Tool") and child:FindFirstChild("fire") then
				return child
			end
		end
	end

	if character then
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") and child:FindFirstChild("fire") then
				return child
			end
		end

		return nil
	end

	return nil
end

object.verificarEnemigosMacro2 = function()
	local v5, v6 = ipairs, table.pack(Players:GetPlayers())

	for k, player in v5(table.unpack(v6, 1, v6.n)) do
		if player ~= localPlayer then
			if object.isEnemy(player) then
				k = player.Character

				if k then
					if k:FindFirstChild("Humanoid") then
						if k.Humanoid.Health > 0 then
							return true
						end
					end
				end
			end
		end
	end

	return false
end

object.ejecutarMacro2 = function()
	if not (object.verificarEnemigosMacro2()) then
		return
	end
	local character = localPlayer.Character
	if not character then
		return
	end
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local backpack = localPlayer:FindFirstChild("Backpack")
	local v5 = object.buscarArmaMacro2()

	if v5 then
		task.spawn(function()
			humanoid:EquipTool(v5)
			task.wait(0.04)
			v5:Activate()
			task.wait(0.1)

			if backpack then
				if v5.Parent == character then
					v5.Parent = backpack
				end
			end
		end)
	end
end

object.HasClearLOS = function(arg, arg2, arg3)
	if arg then
		if not (arg2) then
			return false
		end
	else
		return false
	end

	local hit = Workspace:Raycast(arg2, arg.Position - arg2, arg3)
	if not (hit) then
		return true
	end
	arg3, arg2 = hit.Instance and hit.Instance:FindFirstAncestorOfClass("Model"), arg:FindFirstAncestorOfClass("Model")
	return arg3 ~= nil and arg3 == arg2
end

object.GetEquippedGun = function()
	local character = localPlayer.Character
	if not (character) then
		return nil
	end

	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") then
			local fire, showBeam = child:FindFirstChild("fire"), child:FindFirstChild("showBeam")

			if fire and (fire:IsA("RemoteEvent")) then
				return child
			elseif showBeam then
				if showBeam:IsA("RemoteEvent") then
					return child
				end
			end
		end
	end

	return nil
end

object.FindTarget = function()
	if not flag then
		return nil
	end
	local character = localPlayer.Character
	local humanoidRootPart = character and (character:FindFirstChild("HumanoidRootPart"))

	if character then
		if not (humanoidRootPart) then
			return nil
		end
	else
		return nil
	end

	if not (tbl7.RayParams) then
		tbl7.RayParams = RaycastParams.new()
		tbl7.RayParams.FilterType = Enum.RaycastFilterType.Exclude
		tbl7.RayParams.IgnoreWater = true
	end

	local v5
	local huge = math.huge

	local function fn2(arg)
		local magnitude = (arg.Position - humanoidRootPart.Position).Magnitude

		if magnitude < huge then
			if object.HasClearLOS(arg, humanoidRootPart.Position, tbl7.RayParams) then
				v5, huge = arg, magnitude
			end
		end
	end

	local v6, v7 = ipairs, table.pack(Players:GetPlayers())

	for k, player in v6(table.unpack(v7, 1, v7.n)) do
		if player ~= localPlayer and object.isEnemy(player) and player.Character then
			k = player.Character:FindFirstChild("Humanoid")

			if k and k.Health > 0 then
				filterDescendantsInstances2[1] = character
				filterDescendantsInstances2[2] = player.Character
				tbl7.RayParams.FilterDescendantsInstances = filterDescendantsInstances2

				if flag5 then
					local v8 = ipairs

					for k2, value in v8(tbl9) do
						k2 = player.Character:FindFirstChild(value)

						if k2 then
							if k2:IsA("BasePart") then
								fn2(k2)
							end
						end
					end
				else
					local v8 = ipairs

					for k2, value in v8(tbl8) do
						k2 = player.Character:FindFirstChild(value)

						if k2 then
							if k2:IsA("BasePart") then
								fn2(k2)
							end
						end
					end
				end
			end
		end
	end

	return v5
end

object.Fire = function(NotYetHubAutoShootTarget)
	if not flag then
		v2.NotYetHubAutoShootTarget = nil
		return
	end
	local character = localPlayer.Character
	local humanoid = character and (character:FindFirstChildOfClass("Humanoid"))

	if character and humanoid then
		if not (humanoid.Health > 0) then
			return
		end
	else
		return
	end

	local v5 = object.GetEquippedGun()
	if not v5 then
		return
	end
	NotYetHubAutoShootTarget = NotYetHubAutoShootTarget or object.FindTarget()

	if NotYetHubAutoShootTarget then
		if not (NotYetHubAutoShootTarget.Parent) then
			v2.NotYetHubAutoShootTarget = nil
			return
		end
	else
		v2.NotYetHubAutoShootTarget = nil
		return
	end

	v2.NotYetHubAutoShootTarget = NotYetHubAutoShootTarget
	tbl7.LastFire = os.clock()

	pcall(function()
		v5:Activate()
	end)

	task.delay(tbl7.HoldExtra, function()
		if v5.Parent == character then
			pcall(function()
				v5:Deactivate()
			end)
		end
	end)
end

object.StartAutoShoot = function()
	if tbl7.Conn then
		return
	end
	tbl7.LastFire = 0

	tbl7.Conn = RunService.Heartbeat:Connect(function()
		if not (fn()) then
			return
		end

		if not flag4 then
			if not flag5 then
				v2.NotYetHubAutoShootTarget = nil
				tbl7.CachedTarget = nil
				return
			end
		end

		if not flag then
			v2.NotYetHubAutoShootTarget = nil
			tbl7.CachedTarget = nil
			return
		end

		if not (object.GetEquippedGun()) then
			v2.NotYetHubAutoShootTarget = nil
			return
		end
		local now, cachedTarget = os.clock(), tbl7.CachedTarget

		if now - (tbl7.LastFind or 0) >= (tbl7.FindInterval or 0.06) or not (cachedTarget and cachedTarget.Parent) then
			tbl7.LastFind = now
			cachedTarget = object.FindTarget()
			tbl7.CachedTarget = cachedTarget
		else end

		v2.NotYetHubAutoShootTarget = cachedTarget
		if not (cachedTarget) then
			return
		end

		if now - tbl7.LastFire < tbl7.Cooldown then
			return
		end
		tbl7.LastFire = now
		object.Fire(cachedTarget)
	end)
end

object.StopAutoShoot = function()
	if tbl7.Conn then
		tbl7.Conn:Disconnect()
		tbl7.Conn = nil
	end

	v2.NotYetHubAutoShootTarget = nil
	tbl7.CachedTarget = nil
end

tbl4.EspTab:Section({ Title = "ESP" })

tbl4.EspTab:Toggle({
	Title = "ESP",
	Desc = "Enemy outline",
	Value = false,
	Callback = function(enabled)
		tbl10.EspEnabled = enabled == true
	end,
})

tbl4.EspTab:Toggle({
	Title = "Box",
	Value = false,
	Callback = function(enabled)
		tbl10.BoxEnabled = enabled == true
	end,
})

tbl4.EspTab:Toggle({
	Title = "Skeleton",
	Value = false,
	Callback = function(enabled)
		tbl10.SkeletonEnabled = enabled == true
	end,
})

tbl4.EspTab:Toggle({
	Title = "Health",
	Value = false,
	Callback = function(enabled)
		tbl10.HealthEnabled = enabled == true
	end,
})

tbl4.EspTab:Toggle({
	Title = "Tracers",
	Value = false,
	Callback = function(enabled)
		tbl10.TracersEnabled = enabled == true
	end,
})

tbl4.EspTab:Toggle({
	Title = "Self ESP",
	Value = false,
	Callback = function(enabled)
		tbl10.SelfEsp = enabled == true
	end,
})

tbl4.EspTab:Colorpicker({
	Title = "ESP Color",
	Default = Color3.new(0, 0, 1),
	Callback = function(boxColor)
		tbl10.BoxColor = boxColor
		tbl10.SkeletonColor = boxColor
		tbl10.TracerColor = boxColor
		tbl10.HighlightColor = boxColor

		for _, value in pairs(tbl12) do
			for _, value2 in pairs(value.Box) do
				value2.Line.BackgroundColor3 = boxColor
			end

			for _, value2 in pairs(value.Skeleton) do
				value2.Line.BackgroundColor3 = boxColor
			end

			value.Tracer.Line.BackgroundColor3 = boxColor

			if value.Highlight then
				value.Highlight.FillColor = boxColor
				value.Highlight.OutlineColor = boxColor
			end
		end
	end,
})

tbl4.EspTab:Section({ Title = "Hitbox" })

tbl4.EspTab:Toggle({
	Title = "Enable Hitbox",
	Desc = "NotYetHub",
	Value = false,
	Callback = function(enabled)
		flag2 = enabled
		if enabled then
			return
		end

		for _, player in ipairs(Players:GetPlayers()) do
			pcall(function()
				if player.Character and player.Character:FindFirstChild("GhostHitbox") then
					player.Character.GhostHitbox:Destroy()
				end
			end)
		end
	end,
})

tbl4.EspTab:Slider({
	Title = "Hitbox Size",
	Value = { Min = 1, Max = 20, Default = 15 },
	Callback = function(value)
		n = value
		vector2 = Vector3.new(value, value, value)
	end,
})

tbl4.EspTab:Section({ Title = "Disguised Hitbox" })

tbl4.EspTab:Toggle({
	Title = "Enable Hitbox",
	Desc = "NotYetHub",
	Value = false,
	Callback = function(enabled)
		flag3 = enabled
		if enabled then
			return
		end

		for _, player in ipairs(Players:GetPlayers()) do
			pcall(function()
				if player.Character and player.Character:FindFirstChild("WallGhostHitbox") then
					player.Character.WallGhostHitbox:Destroy()
				end
			end)
		end
	end,
})

tbl4.EspTab:Slider({
	Title = "Dynamic Hitbox Size",
	Value = { Min = 1, Max = 20, Default = 15 },
	Callback = function(value)
		n2 = value
		vector3 = Vector3.new(value, value, value)
	end,
})

tbl4.AimTab:Section({ Title = "Macro" })

tbl4.AimTab:Toggle({
	Title = "Macro",
	Desc = "Redirects bullets to the enemy",
	Value = false,
	Callback = function(autoEquipEnabled)
		flag6 = autoEquipEnabled
		v2.AutoEquipEnabled = autoEquipEnabled
		if autoEquipEnabled then
			return
		end
		v2.NotYetHubTargetPart = nil
	end,
})

tbl4.AimTab:Dropdown({
	Title = "Target: Body Part",
	Values = { "Head", "Torso", "Full Body" },
	Value = "Head",
	Callback = function(option)
		str = option
	end,
})

tbl4.AimTab:Toggle({
	Title = "Macro Normal",
	Desc = "Normal",
	Value = false,
	Callback = function(autoEquipEnabled2)
		v2.AutoEquipEnabled2 = autoEquipEnabled2
	end,
})

tbl4.AimTab:Section({ Title = "Auto Shoot" })

tbl4.AimTab:Toggle({
	Title = "Auto Shoot",
	Desc = "Shoots automatically.",
	Value = false,
	Callback = function(enabled)
		flag4 = enabled
		if enabled then
			object.StartAutoShoot()
			return
		end

		if not flag5 then
			object.StopAutoShoot()
		end

		v2.NotYetHubAutoShootTarget = nil
	end,
})

tbl4.AimTab:Toggle({
	Title = "Auto Shoot Aggressive",
	Desc = "More aggressive.",
	Value = false,
	Callback = function(enabled)
		flag5 = enabled
		if enabled then
			object.StartAutoShoot()
			return
		end

		if not flag4 then
			object.StopAutoShoot()
		end

		v2.NotYetHubAutoShootTarget = nil
	end,
})

local flag7 = false
local n9 = 0
local flag8 = false
local n10 = 0.55
local raycastParams2 = RaycastParams.new()
raycastParams2.FilterType = Enum.RaycastFilterType.Exclude
raycastParams2.IgnoreWater = true

object.isGunTool = function(arg)
	if arg then
		if arg:IsA("Tool") then
			local v5 = string.lower(arg.Name)
			if string.find(v5, "knife") then
				return false
			end

			if string.find(v5, "cuchillo") then
				return false
			end

			if arg:FindFirstChild("Stab") then
				return false
			end
			local fire = arg:FindFirstChild("fire")

			if not fire then
				fire = arg:FindFirstChild("showBeam")

				if not fire then
					fire = arg:FindFirstChild("Shoot")

					if not fire then
						fire = arg.Name == "Gun"

						if not fire then
							fire = arg.Name == "DefaultGun"
							if not fire then
								return arg.Name == "Revolver"
							end
						end
					end
				end
			end

			return fire
		end

		return false
	end

	return false
end

object.obtenerArmaGun = function()
	local character = localPlayer.Character

	if character then
		local tool = character:FindFirstChildOfClass("Tool")
		if object.isGunTool(tool) then
			return tool
		end
	end

	local backpack = localPlayer:FindFirstChild("Backpack")

	if backpack then
		for _, item in ipairs({ "Gun", "DefaultGun", "Revolver" }) do
			local v5 = backpack:FindFirstChild(item)
			if object.isGunTool(v5) then
				return v5
			end
		end

		for _, child in ipairs(backpack:GetChildren()) do
			if object.isGunTool(child) then
				return child
			end
		end

		return nil
	end

	return nil
end

object.hayVisionLibreGun = function(arg, arg2, arg3)
	raycastParams2.FilterDescendantsInstances = { arg3, arg2 }
	local humanoidRootPart = arg2:FindFirstChild("HumanoidRootPart")

	if humanoidRootPart then
		local head = arg2:FindFirstChild("Head")
		local tbl13 = {}
		local position = humanoidRootPart.Position
		local position2

		if head then
			position2 = head.Position or humanoidRootPart.Position + Vector3.new(0, 2, 0)
		else
			position2 = humanoidRootPart.Position + Vector3.new(0, 2, 0)
		end

		local position3 = humanoidRootPart.Position
		tbl13[1] = position
		tbl13[2] = position2
		tbl13[3] = position3 + Vector3.new(0, -2, 0)
		local count = 0

		for _, item in ipairs(tbl13) do
			if not Workspace:Raycast(arg, item - arg, raycastParams2) then
				count += 1
			end
		end

		return count >= 2
	end

	return false
end

object.hayEnemigoValidoYVisibleGun = function()
	if flag then
		local character = localPlayer.Character

		if character then
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart then
				for _, player in ipairs(Players:GetPlayers()) do
					if player ~= localPlayer and object.isEnemy(player) then
						local character2 = player.Character

						if character2 then
							local humanoidRootPart2 = character2:FindFirstChild("HumanoidRootPart")
							local humanoid = character2:FindFirstChildOfClass("Humanoid")
							if humanoidRootPart2 and humanoid and humanoid.Health > 0 and object.hayVisionLibreGun(humanoidRootPart.Position, character2, character) then
								return true
							end
						end
					end
				end

				return false
			end
		end

		return false
	end

	return false
end

object.safeEquipGun = function()
	if not flag then
		return
	end

	if flag8 then
		return
	end

	if tick() - n9 < n10 then
		return
	end
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local backpack = localPlayer:FindFirstChild("Backpack")
	if not humanoid then
		return
	end

	if humanoid.Health <= 0 then
		return
	end

	if backpack then
		local tool = character:FindFirstChildOfClass("Tool")
		if object.isGunTool(tool) then
			return
		end

		if tool then
			return
		end
		local v5 = object.obtenerArmaGun()
		if not v5 or v5.Parent ~= backpack then
			return
		end
		flag8 = true

		pcall(function()
			humanoid:EquipTool(v5)
		end)

		n9 = tick()
	end
end

object.safeStoreGun = function()
	if flag8 then
		return
	end

	if tick() - n9 < n10 then
		return
	end
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local backpack = localPlayer:FindFirstChild("Backpack")
	if not humanoid or not backpack then
		return
	end
	local tool = character and character:FindFirstChildOfClass("Tool")

	if object.isGunTool(tool) then
		flag8 = true
		n9 = tick()

		task.spawn(function()
			pcall(function()
				humanoid:UnequipTools()
			end)

			task.wait(0.06)

			if tool.Parent == character then
				pcall(function()
					tool.Parent = backpack
				end)
			end

			flag8 = false
		end)
	end
end

RunService.Heartbeat:Connect(function()
	if not fn() then
		return
	end

	if not flag7 then
		return
	end

	if not flag then
		return
	end
	local character = localPlayer.Character
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	if humanoid.Health <= 0 then
		return
	end
	local v5 = object.hayEnemigoValidoYVisibleGun()
	local tool = character:FindFirstChildOfClass("Tool")
	local v6 = object.isGunTool(tool)

	if v5 then
		if not v6 then
			object.safeEquipGun()
		end
	elseif v6 then
		object.safeStoreGun()
	end
end)

tbl4.AimTab:Toggle({
	Title = "Auto Equip",
	Desc = "Equips weapon when there is a target. Use with Auto Shoot",
	Value = false,
	Callback = function(enabled)
		flag7 = enabled
	end,
})

tbl4.AimTab:Section({ Title = "Silent Aim" })
local str2 = "Head"
local tbl13 = { "Head", "UpperTorso", "Torso", "LeftUpperArm", "RightUpperArm", "LeftLowerLeg", "RightLowerLeg" }
local raycastParams3 = RaycastParams.new()
raycastParams3.FilterType = Enum.RaycastFilterType.Exclude
raycastParams3.IgnoreWater = true
local filterDescendantsInstances3 = {}

object.IsMobile = function()
	local ok3, result3 = pcall(function()
		return UserInputService:GetPlatform()
	end)

	if ok3 then
		if result3 == Enum.Platform.Android then
			return true
		end

		if result3 == Enum.Platform.IOS then
			return true
		end
	end

	local touchEnabled = UserInputService.TouchEnabled
	if touchEnabled then
		return not UserInputService.KeyboardEnabled
	end
	return touchEnabled
end

local v5 = object.IsMobile()

object.GetCursorPosition = function()
	if v5 then
		local currentCamera = Workspace.CurrentCamera

		if currentCamera then
			local n11 = currentCamera.ViewportSize / 2
			if n11 then
				return n11
			end
		end

		return Vector2.zero
	end

	return UserInputService:GetMouseLocation()
end

object.GetHRP = function(player)
	if player then
		local character = player.Character

		if character then
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
				return humanoidRootPart
			end
			return nil
		end
	end

	return nil
end

object.IsAlive = function(player)
	if player then
		local character = player.Character

		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				return humanoid.Health > 0
			end
			return humanoid
		end
	end

	return false
end

object.IsValidEnemy = function(arg)
	if arg then
		if arg ~= localPlayer then
			local v6 = object.isEnemy(arg)
			if v6 then
				return (object.IsAlive(arg))
			end
			return v6
		end

		return false
	end

	return false
end

object.GetAimPart = function(player)
	if player then
		local character = player.Character

		if character then
			if str2 ~= "Head" then
				if str2 ~= "Torso" then
					if str2 == "Full Body" then
						for _, item in ipairs(tbl13) do
							local v6 = character:FindFirstChild(item)
							if v6 and v6:IsA("BasePart") then
								return v6
							end
						end
					end

					local head = character:FindFirstChild("Head")
					if head then
						return head
					end
					return (character:FindFirstChild("HumanoidRootPart"))
				end

				local upperTorso = character:FindFirstChild("UpperTorso")

				if not upperTorso then
					upperTorso = character:FindFirstChild("Torso")
					if not upperTorso then
						return (character:FindFirstChild("HumanoidRootPart"))
					end
				end

				return upperTorso
			end

			local head = character:FindFirstChild("Head")

			if not head then
				head = character:FindFirstChild("UpperTorso")
				if not head then
					return (character:FindFirstChild("HumanoidRootPart"))
				end
			end

			return head
		end
	end

	return nil
end

object.HasLineOfSight = function(player, arg)
	local character, v6 = localPlayer.Character, object.GetHRP(localPlayer)

	if character then
		if v6 then
			if player then
				if player.Character then
					if not (arg) then
						return false
					end
				else
					return false
				end
			else
				return false
			end
		else
			return false
		end
	else
		return false
	end

	local n11 = arg.Position - v6.Position
	if n11.Magnitude <= 0 then
		return false
	end
	filterDescendantsInstances3[1] = character
	raycastParams3.FilterDescendantsInstances = filterDescendantsInstances3
	character = Workspace:Raycast(v6.Position, n11, raycastParams3)
	return if character then character.Instance and character.Instance:IsDescendantOf(player.Character) else not character
end

local flag9 = false
local n11 = 150
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AlexxHub_SilentFOV"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.Parent = CoreGui
local frame = Instance.new("Frame")
frame.Name = "FOVCircle"
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Size = UDim2.fromOffset(n11 * 2, n11 * 2)
frame.BackgroundTransparency = 1
frame.Visible = false
frame.Parent = screenGui
local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(1, 0)
uiCorner.Parent = frame
local uiStroke2 = Instance.new("UIStroke")
uiStroke2.Thickness = 1.5
uiStroke2.Transparency = 0
uiStroke2.Color = Color3.new(1, 1, 1)
uiStroke2.Parent = frame

local object2 = {
	_hookInstalled = false,
	_target = nil,
	_maxDistance = 5000,
	_minRayLength = 20,
	_running = false,
	_loopConn = nil,
}

RunService.RenderStepped:Connect(function()
	if fn() and frame.Visible then
		local v6 = object.GetCursorPosition()
		frame.Position = UDim2.fromOffset(v6.X, v6.Y)

		if object2._target then
			if object2._target.Parent then
				uiStroke2.Color = Color3.new(0, 1, 0)
				return
			end
			uiStroke2.Color = Color3.new(1, 1, 1)
			return
		end

		uiStroke2.Color = Color3.new(1, 1, 1)
	end
end)

object2.Set = function(arg, target)
	arg._target = target
end

object2.InstallHook = function(arg)
	if arg._hookInstalled then
		return true
	end

	if type(getrawmetatable) ~= "function" then
		return false
	elseif type(setreadonly) ~= "function" then
		return false
	elseif type(getnamecallmethod) ~= "function" then
		return false
	elseif type(checkcaller) ~= "function" then
		return false
	end

	local v6 = arg

	local fn2 = type(newcclosure) == "function" and newcclosure or function(arg2)
		return arg2
	end

	local ok3 = pcall(function()
		local v7 = getrawmetatable(game)
		local namecall = v7.__namecall

		local v8 = fn2(function(arg2, ...)
			if checkcaller() then
				return namecall(arg2, ...)
			end
			local target = v6._target

			if flag then
				if target then
					if target.Parent then
						if arg2 ~= Workspace then
							return namecall(arg2, ...)
						end
					else
						return namecall(arg2, ...)
					end
				else
					return namecall(arg2, ...)
				end
			else
				return namecall(arg2, ...)
			end

			local v8 = getnamecallmethod()

			if v8 == "Raycast" then
				local v9, v10, v11 = ...

				if typeof(v10) == "Vector3" then
					if v10.Magnitude > v6._minRayLength then
						return namecall(arg2, v9, (target.Position - v9).Unit * v6._maxDistance, v11)
					end
				end
			elseif v8 == "FindPartOnRay" or v8 == "FindPartOnRayWithIgnoreList" or v8 == "FindPartOnRayWithWhitelist" then
				local v9, v10, v11, v12 = ...

				if typeof(v9) == "Ray" then
					if v9.Direction.Magnitude > v6._minRayLength then
						return namecall(arg2, Ray.new(v9.Origin, (target.Position - v9.Origin).Unit * v6._maxDistance), v10, v11, v12)
					end
				end
			end

			return namecall(arg2, ...)
		end)

		setreadonly(v7, false)
		v7.__namecall = v8
		setreadonly(v7, true)
		v6._origNamecall = namecall
		v6._hookWrapper = v8
		v6._hookInstalled = true
	end)

	return ok3 and arg._hookInstalled
end

object2.RemoveHook = function(arg)
	if not (arg._hookInstalled) then
		return
	end

	pcall(function()
		local v6 = getrawmetatable(game)

		if arg._hookWrapper then
			if arg._origNamecall then
				if rawequal(v6.__namecall, arg._hookWrapper) then
					setreadonly(v6, false)
					v6.__namecall = arg._origNamecall
					setreadonly(v6, true)
				end
			end
		end
	end)

	arg._hookInstalled = false
	arg._origNamecall = nil
	arg._hookWrapper = nil
end

object2.FindClosestToCursor = function(arg)
	local character, v6 = localPlayer.Character, object.GetHRP(localPlayer)

	if character then
		if not (v6) then
			return nil
		end
	else
		return nil
	end

	character = Workspace.CurrentCamera
	if not character then
		return nil
	end
	v6 = object.GetCursorPosition()
	local x, y, n12, v7, v8, v9, v10 = v6.X, v6.Y, 1 / 0, flag9, n11, ipairs, table.pack(Players:GetPlayers())
	v6 = nil

	for k, value in v9(table.unpack(v10, 1, v10.n)) do
		if object.IsValidEnemy(value) then
			k = object.GetAimPart(value)

			if k then
				if object.HasLineOfSight(value, k) then
					local v11, v12 = character:WorldToViewportPoint(k.Position)

					if v12 then
						local n13, n14 = v11.X - x, v11.Y - y
						local v13 = math.sqrt(n13 * n13 + n14 * n14)

						if v7 then
							if v13 <= v8 then
								if v13 < n12 then
									n12, v6 = v13, k
								else end
							else end
						else
							if v13 < n12 then
								n12, v6 = v13, k
							else end
						end
					else end
				else end
			else end
		else end
	end

	return v6
end

object2.Start = function(arg)
	if not (arg:InstallHook()) then
		return
	end

	if arg._running then
		return
	end
	arg._running = true
	arg._lastFind = 0

	arg._loopConn = RunService.Heartbeat:Connect(function()
		if fn() then
			if not (arg._running) then
				return
			end
		else
			return
		end

		if not flag then
			arg:Set(nil)
			v2.NotYetHubTargetPart = nil
			return
		end

		local now = os.clock()
		if now - (arg._lastFind or 0) < 0.05 then
			return
		end
		arg._lastFind = now
		now = arg:FindClosestToCursor()
		arg:Set(now)
		v2.NotYetHubTargetPart = now
	end)
end

object2.Stop = function(arg)
	if not (arg._running) then
		arg:RemoveHook()
		return
	end
	arg._running = false
	arg._target = nil
	v2.NotYetHubTargetPart = nil

	if arg._loopConn then
		pcall(function()
			arg._loopConn:Disconnect()
		end)

		arg._loopConn = nil
	end

	arg:RemoveHook()
end

tbl4.AimTab:Toggle({
	Title = "Silent Aim",
	Value = false,
	Callback = function(enabled)
		if enabled then
			object2:Start()
			return
		end
		object2:Stop()
	end,
})

tbl4.AimTab:Toggle({
	Title = "Silent Aim FOV",
	Desc = "Only aims inside the circle.",
	Value = false,
	Callback = function(visible)
		flag9 = visible
		frame.Visible = visible
	end,
})

tbl4.AimTab:Slider({
	Title = "FOV Size",
	Value = { Min = 25, Max = 500, Default = 150 },
	Callback = function(value)
		n11 = value
		frame.Size = UDim2.fromOffset(value * 2, value * 2)
	end,
})

tbl4.AimTab:Dropdown({
	Title = "Target: Body Part",
	Values = { "Head", "Torso", "Full Body" },
	Value = "Head",
	Callback = function(option)
		str2 = option
	end,
})

RunService.Heartbeat:Connect(function()
	if not fn() then
		return
	end

	if not flag then
		return
	end

	if not (flag2 or flag3) then
		return
	end
	local now = os.clock()
	if now - n3 < 0.05 then
		return
	end
	n3 = now
	local character = localPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= localPlayer and object.isEnemy(player) and player.Character then
			local character2 = player.Character
			local humanoidRootPart2 = character2:FindFirstChild("HumanoidRootPart")
			local humanoid = character2:FindFirstChild("Humanoid")

			if humanoidRootPart2 then
				if humanoid then
					if not (humanoid.Health > 0) then
						object.clearHitboxes(character2)
					else
						if flag2 then
							local ghostHitbox = character2:FindFirstChild("GhostHitbox")

							if ghostHitbox then
								ghostHitbox.Size = vector2
							else
								local part = Instance.new("Part")
								part.Name = "GhostHitbox"
								part.Size = vector2
								part.Transparency = 0.5
								part.CanCollide = false
								part.Massless = true
								part.CFrame = humanoidRootPart2.CFrame
								part.Parent = character2
								local weldConstraint = Instance.new("WeldConstraint")
								weldConstraint.Part0 = humanoidRootPart2
								weldConstraint.Part1 = part
								weldConstraint.Parent = part
							end
						else
							object.destroyChild(character2, "GhostHitbox")
						end

						if flag3 then
							if humanoidRootPart then
								filterDescendantsInstances[1] = character
								filterDescendantsInstances[2] = character2
								raycastParams.FilterDescendantsInstances = filterDescendantsInstances
								local flag10 = Workspace:Raycast(humanoidRootPart.Position, humanoidRootPart2.Position - humanoidRootPart.Position, raycastParams) ~= nil
								local wallGhostHitbox = character2:FindFirstChild("WallGhostHitbox")

								if wallGhostHitbox then
									if flag10 then
										wallGhostHitbox.Size = vector
										wallGhostHitbox.Transparency = 1
									else
										wallGhostHitbox.Size = vector3
										wallGhostHitbox.Transparency = 0.5
									end

									continue
								end

								wallGhostHitbox = Instance.new("Part")
								wallGhostHitbox.Name = "WallGhostHitbox"
								wallGhostHitbox.Transparency = 0.7
								wallGhostHitbox.CanCollide = false
								wallGhostHitbox.Massless = true
								wallGhostHitbox.CFrame = humanoidRootPart2.CFrame
								wallGhostHitbox.Parent = character2
								local weldConstraint = Instance.new("WeldConstraint")
								weldConstraint.Part0 = humanoidRootPart2
								weldConstraint.Part1 = wallGhostHitbox
								weldConstraint.Parent = wallGhostHitbox

								if flag10 then
									wallGhostHitbox.Size = vector
									wallGhostHitbox.Transparency = 1
								else
									wallGhostHitbox.Size = vector3
									wallGhostHitbox.Transparency = 0.5
								end

								continue
							end

							object.destroyChild(character2, "WallGhostHitbox")
						else
							object.destroyChild(character2, "WallGhostHitbox")
						end
					end
				else
					object.clearHitboxes(character2)
				end
			else
				object.clearHitboxes(character2)
			end
		else
			object.clearHitboxes(player.Character)
		end
	end
end)

if type(hookmetamethod) == "function" and type(checkcaller) == "function" and type(getnamecallmethod) == "function" and not _G.NotYetHub_HookActivo then
	_G.NotYetHub_HookActivo = true
	local oldNamecall

	oldNamecall = hookmetamethod(game, "__namecall", function(namecall, ...)
		local v6, NotYetHubTargetPart = getnamecallmethod(), v2.NotYetHubTargetPart or v2.NotYetHubAutoShootTarget

		if checkcaller() then elseif NotYetHubTargetPart then
			if NotYetHubTargetPart.Parent then
				if v6 == "Raycast" and namecall == Workspace then
					local v7, v8, v9 = ...

					if typeof(v8) == "Vector3" then
						if v8.Magnitude > 15 then
							local v10 = oldNamecall
							return v10(namecall, v7, (NotYetHubTargetPart.Position - v7).Unit * 8000, v9)
						end
					end
				else
					local flag10 = namecall == Workspace and (v6 == "FindPartOnRay" or v6 == "FindPartOnRayWithIgnoreList" or v6 == "FindPartOnRayWithWhitelist")

					if flag10 then
						local v7, v8, v9, v10 = ...

						if typeof(v7) == "Ray" then
							if v7.Direction.Magnitude > 15 then
								local v11 = oldNamecall
								return v11(namecall, Ray.new(v7.Origin, (NotYetHubTargetPart.Position - v7.Origin).Unit * 8000), v8, v9, v10)
							end
						end
					end
				end
			end
		end

		NotYetHubTargetPart = oldNamecall
		return NotYetHubTargetPart(namecall, ...)
	end)
end

local raycastParams4 = RaycastParams.new()
raycastParams4.FilterType = Enum.RaycastFilterType.Exclude
raycastParams4.IgnoreWater = true
local filterDescendantsInstances4 = {}

local function fn2(arg, position2, position, huge, arg2)
	if arg then
		if not (arg:IsA("BasePart")) then
			return huge, arg2
		end
	else
		return huge, arg2
	end

	local magnitude = (arg.Position - position).Magnitude

	if magnitude < huge then
		if not (Workspace:Raycast(position2, arg.Position - position2, raycastParams4)) then
			return magnitude, arg
		end
	end

	return huge, arg2
end

task.spawn(function()
	while true do
		if task.wait(0.12) then
			if fn() then
				if flag then
					if flag6 or flag4 or flag5 then
						local character = localPlayer.Character

						if character then
							local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

							if humanoidRootPart then
								local position = humanoidRootPart.Position
								local head = character:FindFirstChild("Head")
								local position2

								if head then
									position2 = head.Position or position
								else
									position2 = position
								end

								local huge = math.huge
								local v6

								for _, player in ipairs(Players:GetPlayers()) do
									if player ~= localPlayer then
										local character2 = player.Character

										if character2 and object.isEnemy(player) then
											local humanoid = character2:FindFirstChildOfClass("Humanoid")

											if humanoid and humanoid.Health > 0 then
												filterDescendantsInstances4[1] = character
												filterDescendantsInstances4[2] = character2
												raycastParams4.FilterDescendantsInstances = filterDescendantsInstances4

												if str2 ~= "Head" then
													if str2 ~= "Torso" then
														for _, child in ipairs(character2:GetChildren()) do
															if child.Name ~= "HumanoidRootPart" then
																huge, v6 = fn2(child, position2, position, huge, v6)
															end
														end
													else
														for _, item in ipairs(tbl6) do
															huge, v6 = fn2(character2:FindFirstChild(item), position2, position, huge, v6)
														end
													end
												else
													huge, v6 = fn2(character2:FindFirstChild("Head"), position2, position, huge, v6)
												end
											end
										end
									end
								end

								v2.NotYetHubTargetPart = v6
							end
						end
					elseif not v2.NotYetHubAutoShootTarget then
						v2.NotYetHubTargetPart = nil
					end
				else
					v2.NotYetHubTargetPart = nil
				end

				continue
			end

			return
		end

		break
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	local v6 = fn

	if fn() and v2.AutoEquipEnabled then
		if gameProcessed then
			return
		end

		if object.estaEnLobby() then
			return
		end

		if object.hasCombatTool(localPlayer.Character) then
			return
		end

		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			if input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			vector22 = input.Position
			n4 = tick()
			return
		end

		object.ejecutarAccionMacro()
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if fn() and v2.AutoEquipEnabled then
		if gameProcessed then
			return
		end

		if object.hasCombatTool(localPlayer.Character) then
			return
		end

		if input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		if not ((input.Position - vector22).Magnitude < n5) or not (tick() - n4 < 0.25) then
			return
		end
		object.ejecutarAccionMacro()
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if fn() then
		if gameProcessed then
			return
		end

		if v2.AutoEquipEnabled2 then
			if object.estaEnLobby() then
				return
			end
			local character = localPlayer.Character

			if character then
				local tool = character:FindFirstChildOfClass("Tool")

				if tool then
					if tool:FindFirstChild("Kill") then
						return
					end

					if tool:FindFirstChild("ThrowKill") then
						return
					end

					if tool:FindFirstChild("ActivateThrowing") then
						return
					end
				end
			end

			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				if input.UserInputType ~= Enum.UserInputType.Touch then
					return
				end
				vector23 = input.Position
				n6 = tick()
				return
			end

			object.ejecutarMacro2()
		end
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if fn() then
		if gameProcessed then
			return
		end

		if v2.AutoEquipEnabled2 then
			if input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			local character = localPlayer.Character

			if character then
				local tool = character:FindFirstChildOfClass("Tool")

				if tool then
					if tool:FindFirstChild("Kill") then
						return
					end

					if tool:FindFirstChild("ThrowKill") then
						return
					end

					if tool:FindFirstChild("ActivateThrowing") then
						return
					end
				end
			end

			if not ((input.Position - vector23).Magnitude < n7) or not (tick() - n6 < 0.25) then
				return
			end
			object.ejecutarMacro2()
		end
	end
end)

local screenGui2 = Instance.new("ScreenGui")
screenGui2.Name = "AlexxHub_MacroGUI"
screenGui2.ResetOnSpawn = false
screenGui2.Parent = CoreGui
local lib

pcall(function()
	lib = loadstring(game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/latest/download/lucide-roblox.luau"))()
end)

local function fn3(icon, arg)
	if lib then
		local ok3, result3 = pcall(function()
			return lib.GetAsset(icon, arg or 48)
		end)

		if ok3 and result3 then
			return result3
		end
		return nil
	end

	return nil
end

local function fn4(target, arg, goal)
	if not target or not target.Parent then
		return nil
	end

	local ok3, result3 = pcall(function()
		return TweenService:Create(target, arg, goal)
	end)

	if ok3 and result3 then
		result3:Play()
		return result3
	end
	return nil
end

createFloatButton = function(arg)
	local tbl14 = arg or {}
	local name = tbl14.name or "FloatButton"
	local icon = tbl14.icon or "circle"
	local position = tbl14.position or UDim2.new(1, -90, 1, -160)
	local displayOrder = tbl14.displayOrder or 997
	local onToggle = tbl14.onToggle
	local defaultActive = tbl14.defaultActive or false
	local flag10 = false
	local flag11 = false
	local color = Color3.fromRGB(46, 204, 113)
	local screenGui3 = Instance.new("ScreenGui")
	screenGui3.Name = name
	screenGui3.ResetOnSpawn = false
	screenGui3.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui3.DisplayOrder = displayOrder
	local textButton = Instance.new("TextButton")
	textButton.Name = "FloatBtn"
	textButton.Size = UDim2.new(0, 52, 0, 52)
	textButton.Position = position
	textButton.AnchorPoint = Vector2.new(0.5, 0.5)
	textButton.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
	textButton.BackgroundTransparency = 0.15
	textButton.BorderSizePixel = 0
	textButton.Text = ""
	textButton.AutoButtonColor = false
	textButton.ZIndex = 5
	textButton.Parent = screenGui3
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(0, 13)
	uiCorner2.Parent = textButton
	local uiStroke3 = Instance.new("UIStroke")
	local color2 = Color3.fromRGB(46, 204, 113)
	local color3 = Color3.fromRGB(220, 50, 50)

	if not defaultActive then
		color2 = color3
	end

	uiStroke3.Color = color2
	uiStroke3.Thickness = 1.5
	uiStroke3.Transparency = 0
	uiStroke3.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke3.Parent = textButton
	local v6 = fn3(icon, 48)
	local v7

	if v6 then
		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Name = "Icon"
		imageLabel.Size = UDim2.new(0, 26, 0, 26)
		imageLabel.Position = UDim2.new(0.5, -13, 0.5, -13)
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = v6.Url
		imageLabel.ImageRectSize = v6.ImageRectSize
		imageLabel.ImageRectOffset = v6.ImageRectOffset
		imageLabel.ScaleType = Enum.ScaleType.Fit
		imageLabel.ImageColor3 = Color3.new(1, 1, 1)
		imageLabel.ZIndex = 6
		imageLabel.Parent = textButton
		v7 = imageLabel
	else
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = "Icon"
		textLabel.Size = UDim2.new(1, -6, 1, -6)
		textLabel.Position = UDim2.new(0, 3, 0, 3)
		textLabel.BackgroundTransparency = 1
		textLabel.Text = tostring(icon):upper()
		textLabel.TextSize = 10
		textLabel.Font = Enum.Font.GothamBold
		textLabel.TextColor3 = Color3.new(1, 1, 1)
		textLabel.TextXAlignment = Enum.TextXAlignment.Center
		textLabel.TextYAlignment = Enum.TextYAlignment.Center
		textLabel.ZIndex = 6
		textLabel.Parent = textButton
		v7 = textLabel
	end

	local dragging = false
	local position2
	local position3
	local list = {}

	textButton.InputBegan:Connect(function(input)
		if flag10 then
			return
		end

		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		dragging = true
		position2 = input.Position
		position3 = textButton.Position
	end)

	table.insert(list, UserInputService.InputChanged:Connect(function(input)
		if dragging then
			if flag10 then
				return
			end

			if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end
			local n12 = input.Position - position2
			textButton.Position = UDim2.new(position3.X.Scale, position3.X.Offset + n12.X, position3.Y.Scale, position3.Y.Offset + n12.Y)
		end
	end))

	table.insert(list, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch then
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			dragging = false
			return
		end

		dragging = false
	end))

	textButton.MouseButton1Click:Connect(function()
		defaultActive = not defaultActive
		local color4

		if defaultActive then
			color4 = Color3.fromRGB(46, 204, 113)

			if not color then
				color4 = Color3.fromRGB(220, 50, 50)
			end
		else
			color4 = Color3.fromRGB(220, 50, 50)
		end

		fn4(uiStroke3, TweenInfo.new(0.25), { Color = color4 })
		fn4(textButton, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, 62, 0, 62) })

		task.delay(0.1, function()
			if textButton and textButton.Parent then
				fn4(textButton, TweenInfo.new(0.2, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Size = UDim2.new(0, 52, 0, 52) })
			end
		end)

		textButton.Rotation = 0
		local v8 = fn4(textButton, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 360 })

		if v8 then
			v8.Completed:Connect(function()
				if textButton and textButton.Parent then
					textButton.Rotation = 0
				end
			end)
		end

		if v7 then
			v7.Rotation = 0
			local v9 = fn4(v7, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 360 })

			if v9 then
				v9.Completed:Connect(function()
					if v7 and v7.Parent then
						v7.Rotation = 0
					end
				end)
			end
		end

		if onToggle then
			onToggle(defaultActive)
		end
	end)

	if not pcall(function()
		screenGui3.Parent = CoreGui
	end) then
		screenGui3.Parent = localPlayer:WaitForChild("PlayerGui")
	end

	return {
		setActive = function(arg2)
			defaultActive = arg2
			local color4

			if arg2 then
				color4 = Color3.fromRGB(46, 204, 113)

				if not color then
					color4 = Color3.fromRGB(220, 50, 50)
				end
			else
				color4 = Color3.fromRGB(220, 50, 50)
				fn4(uiStroke3, TweenInfo.new(0.2), { Color = color4 })
				return
			end

			fn4(uiStroke3, TweenInfo.new(0.2), { Color = color4 })
		end,
		setFixed = function(arg2)
			flag10 = arg2
		end,
		setHidden = function(arg2)
			flag11 = arg2
			local guiObject = textButton
			local backgroundTransparency

			if arg2 then
				backgroundTransparency = 1
			else
				backgroundTransparency = 0.15
			end

			guiObject.BackgroundTransparency = backgroundTransparency
			local v8 = uiStroke3
			local transparency

			if arg2 then
				transparency = 1
			else
				transparency = 0
			end

			v8.Transparency = transparency

			if v7 then
				if v7:IsA("ImageLabel") then
					local v9 = v7
					local imageTransparency

					if arg2 then
						imageTransparency = 1
					else
						imageTransparency = 0
					end

					v9.ImageTransparency = imageTransparency
					return
				end

				if v7:IsA("TextLabel") then
					local guiObject2 = v7
					local textTransparency

					if arg2 then
						textTransparency = 1
					else
						textTransparency = 0
					end

					guiObject2.TextTransparency = textTransparency
				end
			end
		end,
		destroy = function(arg2)
			if not arg2 and defaultActive then
				defaultActive = false

				if onToggle then
					pcall(onToggle, false)
				end
			end

			for _, item in ipairs(list) do
				pcall(function()
					item:Disconnect()
				end)
			end

			table.clear(list)

			if screenGui3 then
				screenGui3:Destroy()
			end
		end,
		gui = screenGui3,
		button = textButton,
	}
end

floatTab:Section({ Title = "Floating Buttons - Combat" })
local tbl14 = {}
local flag10 = false
local flag11 = false
local flag12 = false

local tbl15 = {
	Macro = UDim2.new(1, -70, 0.55000001192092896, 0),
	MacroNormal = UDim2.new(1, -70, 0.62000000476837158, 0),
	SilentAim = UDim2.new(1, -70, 0.68999999761581421, 0),
	AutoShoot = UDim2.new(1, -70, 0.75999999046325684, 0),
	AutoShootAgres = UDim2.new(1, -70, 0.82999998331069946, 0),
	AutoEquip = UDim2.new(1, -140, 0.62000000476837158, 0),
	AutoFarm = UDim2.new(1, -140, 0.82999998331069946, 0),
}

floatTab:Toggle({
	Title = "Lock All Buttons",
	Flag = "FijarTodosLosBotones",
	Desc = "Locks all floating buttons in one place",
	Value = false,
	Callback = function(enabled)
		flag10 = enabled

		for _, value in pairs(tbl14) do
			if value and value.setFixed then
				value.setFixed(enabled)
			end
		end
	end,
})

floatTab:Section({ Title = "Show Buttons" })

local function fn5(key, arg)
	if tbl14[key] then
		tbl14[key].destroy(arg)
		tbl14[key] = nil
	end
end

local function fn6(key, arg)
	fn5(key, true)
	tbl14[key] = createFloatButton(arg)

	if flag10 then
		tbl14[key].setFixed(true)
	end
end

floatTab:Toggle({
	Title = "Show: Macro",
	Flag = "MostrarMacro",
	Value = false,
	Callback = function(enabled)
		if enabled then
			fn6("Macro", {
				name = "Float_Macro",
				icon = "target",
				position = tbl15.Macro,
				defaultActive = flag6,
				onToggle = function(autoEquipEnabled)
					flag6 = autoEquipEnabled
					v2.AutoEquipEnabled = autoEquipEnabled
					if autoEquipEnabled then
						return
					end
					v2.NotYetHubTargetPart = nil
				end,
			})

			return
		end

		fn5("Macro")
	end,
})

floatTab:Toggle({
	Title = "Show: Macro Normal",
	Flag = "MostrarMacroNormal",
	Value = false,
	Callback = function(enabled)
		if enabled then
			fn6("MacroNormal", {
				name = "Float_MacroNormal",
				icon = "mouse-pointer",
				position = tbl15.MacroNormal,
				defaultActive = v2.AutoEquipEnabled2,
				onToggle = function(autoEquipEnabled2)
					v2.AutoEquipEnabled2 = autoEquipEnabled2
				end,
			})

			return
		end

		fn5("MacroNormal")
	end,
})

floatTab:Toggle({
	Title = "Show: Silent Aim",
	Flag = "MostrarSilentAim",
	Value = false,
	Callback = function(enabled)
		if enabled then
			fn6("SilentAim", {
				name = "Float_SilentAim",
				icon = "crosshair",
				position = tbl15.SilentAim,
				defaultActive = object2._running,
				onToggle = function(arg)
					if arg then
						object2:Start()
						return
					end
					object2:Stop()
				end,
			})

			return
		end

		fn5("SilentAim")
	end,
})

floatTab:Toggle({
	Title = "Show: Auto Shoot",
	Flag = "MostrarAutoShoot",
	Value = false,
	Callback = function(enabled)
		if enabled then
			fn6("AutoShoot", {
				name = "Float_AutoShoot",
				icon = "mouse-pointer-2",
				position = tbl15.AutoShoot,
				defaultActive = flag4,
				onToggle = function(arg)
					flag4 = arg
					if arg then
						object.StartAutoShoot()
						return
					end

					if flag5 then
						return
					end
					object.StopAutoShoot()
				end,
			})

			return
		end

		fn5("AutoShoot")
	end,
})

floatTab:Toggle({
	Title = "Show: Auto Shoot Aggressive",
	Flag = "MostrarAutoShootAgresivo",
	Value = false,
	Callback = function(enabled)
		if enabled then
			fn6("AutoShootAgres", {
				name = "Float_AutoShootAgres",
				icon = "zap",
				position = tbl15.AutoShootAgres,
				defaultActive = flag5,
				onToggle = function(arg)
					flag5 = arg
					if arg then
						object.StartAutoShoot()
						return
					end

					if flag4 then
						return
					end
					object.StopAutoShoot()
				end,
			})

			return
		end

		fn5("AutoShootAgres")
	end,
})

floatTab:Toggle({
	Title = "Show: Auto Equip",
	Flag = "MostrarAutoEquipar",
	Value = false,
	Callback = function(enabled)
		if enabled then
			fn6("AutoEquip", {
				name = "Float_AutoEquip",
				icon = "hand",
				position = tbl15.AutoEquip,
				defaultActive = flag7,
				onToggle = function(arg)
					flag7 = arg
				end,
			})

			return
		end

		fn5("AutoEquip")
	end,
})

floatTab:Toggle({
	Title = "Show: Auto Farm",
	Flag = "MostrarAutoFarm",
	Value = false,
	Callback = function(enabled)
		if enabled then
			fn6("AutoFarm", {
				name = "Float_AutoFarm",
				icon = "bot",
				position = tbl15.AutoFarm,
				defaultActive = flag11,
				onToggle = function(arg)
					flag11 = arg

					if flag11 and not flag12 then
						flag12 = true

						task.spawn(function()
							local spawnablesClient = Workspace:WaitForChild("SpawnablesClient")

							while flag11 and fn() do
								for _, child in ipairs(spawnablesClient:GetChildren()) do
									if not flag11 then
										break
									end
									local touch = child:FindFirstChild("Touch")

									if touch and player2.Character and player2.Character:FindFirstChild("HumanoidRootPart") then
										pcall(function()
											firetouchinterest(player2.Character.HumanoidRootPart, touch, 0)
											firetouchinterest(player2.Character.HumanoidRootPart, touch, 1)
										end)
									end
								end

								task.wait(0.45)
							end

							flag12 = false
						end)
					end
				end,
			})

			return
		end

		fn5("AutoFarm")
	end,
})

autoFarmTab:Section({ Title = "Automatic Features" })

autoFarmTab:Toggle({
	Title = "Auto Farm",
	Flag = "AutoFarm",
	Value = false,
	Callback = function(enabled)
		flag11 = enabled

		if flag11 and not flag12 then
			flag12 = true

			task.spawn(function()
				local spawnablesClient = Workspace:WaitForChild("SpawnablesClient")

				while flag11 and fn() do
					for _, child in ipairs(spawnablesClient:GetChildren()) do
						if not flag11 then
							break
						end
						local touch = child:FindFirstChild("Touch")

						if touch and player2.Character and player2.Character:FindFirstChild("HumanoidRootPart") then
							pcall(function()
								firetouchinterest(player2.Character.HumanoidRootPart, touch, 0)
								firetouchinterest(player2.Character.HumanoidRootPart, touch, 1)
							end)
						end
					end

					task.wait(0.45)
				end

				flag12 = false
			end)
		end
	end,
})

autoFarmTab:Section({ Title = "Player" })
_G.SpeedEnabled = false
_G.SpeedMultiplier = 0

autoFarmTab:Toggle({
	Title = "Enable Speed",
	Flag = "ActivarSpeed",
	Value = false,
	Callback = function(speedEnabled)
		_G.SpeedEnabled = speedEnabled
	end,
})

autoFarmTab:Slider({
	Title = "Speed",
	Value = { Min = 0, Max = 100, Default = 0 },
	Callback = function(value)
		_G.SpeedMultiplier = value / 100
	end,
})

RunService.RenderStepped:Connect(function()
	if fn() and _G.SpeedEnabled and _G.SpeedMultiplier > 0 then
		local character = player2.Character

		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart and humanoid and humanoid.MoveDirection.Magnitude > 0 then
				humanoidRootPart.CFrame = humanoidRootPart.CFrame + humanoid.MoveDirection * _G.SpeedMultiplier
			end
		end
	end
end)

_G.InfiniteJump = false

autoFarmTab:Toggle({
	Title = "Infinite Jump",
	Flag = "SaltoInfinito",
	Value = false,
	Callback = function(infiniteJump)
		_G.InfiniteJump = infiniteJump
	end,
})

UserInputService.JumpRequest:Connect(function()
	if fn() and _G.InfiniteJump then
		local character = player2.Character

		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")

			if humanoid then
				humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end
end)

_G.FOVEnabled = false
local fieldOfView = 70

autoFarmTab:Toggle({
	Title = "Enable FOV",
	Flag = "ActivarFOV",
	Value = false,
	Callback = function(fovEnabled)
		_G.FOVEnabled = fovEnabled
		local v6 = object.getCurrentCamera()

		if v6 and not fovEnabled then
			v6.FieldOfView = fieldOfView
		end
	end,
})

autoFarmTab:Slider({
	Title = "FOV Value",
	Value = { Min = 70, Max = 120, Default = 70 },
	Callback = function(fieldOfView2)
		local v6 = object.getCurrentCamera()

		if v6 and _G.FOVEnabled then
			v6.FieldOfView = fieldOfView2
		end
	end,
})

_G.WallClimb = false

autoFarmTab:Toggle({
	Title = "Wall Climb",
	Flag = "WallClimb",
	Value = false,
	Callback = function(wallClimb)
		_G.WallClimb = wallClimb
	end,
})

RunService.RenderStepped:Connect(function()
	if fn() and _G.WallClimb then
		local character = player2.Character

		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

			if humanoid and humanoidRootPart and humanoid.MoveDirection.Magnitude > 0 then
				humanoidRootPart.Velocity = Vector3.new(humanoidRootPart.Velocity.X, 25, humanoidRootPart.Velocity.Z)
			end
		end
	end
end)

local meshId = "rbxassetid://101851696"
local textureId = "rbxassetid://101851254"
local color = Color3.fromRGB(64, 64, 64)

local function fn7()
	local character = player2.Character

	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")

		if humanoid then
			if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
				local rightLeg = character:FindFirstChild("Right Leg")

				if rightLeg then
					for _, child in ipairs(character:GetChildren()) do
						if child:IsA("CharacterMesh") and child.BodyPart == Enum.BodyPart.RightLeg then
							child:Destroy()
						end
					end

					local specialMesh = rightLeg:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh", rightLeg)
					rightLeg.Color = color
					rightLeg.Transparency = 0
					specialMesh.MeshType = Enum.MeshType.FileMesh
					specialMesh.MeshId = meshId
					specialMesh.TextureId = textureId
					specialMesh.Scale = Vector3.one
				end
			else
				local rightFoot = character:FindFirstChild("RightFoot")
				local rightLowerLeg = character:FindFirstChild("RightLowerLeg")
				local rightUpperLeg = character:FindFirstChild("RightUpperLeg")

				if rightUpperLeg and rightLowerLeg and rightFoot then
					rightFoot.Transparency = 1
					rightLowerLeg.Transparency = 1
					rightUpperLeg.MeshId = "http://www.roblox.com/asset/?id=902942096"
					rightUpperLeg.TextureID = "http://roblox.com/asset/?id=902843398"
					rightUpperLeg.Color = Color3.new(1, 1, 1)
					rightUpperLeg.Transparency = 0
				end
			end
		end
	end
end

autoFarmTab:Button({
	Title = "Korblox",
	Desc = "NotYetHub",
	Callback = function()
		fn7()
	end,
})

scriptsTab:Section({ Title = "CRASH DOWN A HILL" })

scriptsTab:Toggle({
	Title = "Crash Down a Hill",
	Flag = "CrashDownHill",
	Value = false,
	Callback = function(crashEnabled)
		_G.CrashDownHill = crashEnabled
		if crashEnabled then
			task.spawn(function()
				while _G.CrashDownHill do
					task.wait(0.1)
					local character = player2.Character
					local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")
					if humanoidRootPart and humanoid then
						local pos = humanoidRootPart.Position
						pos = Vector3.new(-14, 74 + math.random(0, 50), -2310)
						humanoidRootPart.CFrame = CFrame.new(pos)
					end
				end
			end)
		end
	end,
})

scriptsTab:Section({ Title = "EASTERN WAR" })

scriptsTab:Button({
	Title = "Eastern War",
	Desc = "NotYetHub",
	Callback = function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/NotYetHubb/notyet-hub/main/EasternWarESP.lua"))()
	end,
})

tbl4.AimTab:Section({ Title = "Invisible" })
local flag13 = false
local screenGui3 = Instance.new("ScreenGui")
screenGui3.Name = "NexusInvisBtn"
screenGui3.Parent = CoreGui
screenGui3.IgnoreGuiInset = true
screenGui3.ResetOnSpawn = false
local frame2 = Instance.new("Frame")
frame2.Parent = screenGui3
frame2.Size = UDim2.new(0, 80, 0, 30)
frame2.Position = UDim2.new(0.69999998807907104, 0, 0.60000002384185791, 0)
frame2.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame2.BackgroundTransparency = 0.5
frame2.BorderSizePixel = 0
frame2.Visible = false
local uiCorner2 = Instance.new("UICorner")
uiCorner2.CornerRadius = UDim.new(0, 6)
uiCorner2.Parent = frame2
local tbl16 = { Ghost = Color3.fromRGB(140, 50, 255) }
local uiStroke3 = Instance.new("UIStroke")
uiStroke3.Parent = frame2
uiStroke3.Color = tbl16.Ghost
uiStroke3.Thickness = 1.5
local textButton = Instance.new("TextButton")
textButton.Parent = frame2
textButton.Size = UDim2.new(1, 0, 1, 0)
textButton.BackgroundTransparency = 1
textButton.Text = "INVISIBLE"
textButton.TextColor3 = tbl16.Ghost
textButton.Font = Enum.Font.GothamBlack
textButton.TextSize = 11

local function fn8(visible)
	frame2.Visible = visible

	if not visible then
		flag13 = false
		textButton.Text = "INVISIBLE"
		textButton.TextColor3 = tbl16.Ghost
		uiStroke3.Color = tbl16.Ghost

		if localPlayer.Character then
			for _, descendant in pairs(localPlayer.Character:GetDescendants()) do
				if descendant:IsA("BasePart") and descendant.Transparency == 0.5 then
					descendant.Transparency = 0
				end
			end
		end
	end
end

textButton.MouseButton1Click:Connect(function()
	if frame2.Visible then
		flag13 = not flag13

		if flag13 then
			textButton.Text = "ACTIVE"
			textButton.TextColor3 = Color3.fromRGB(0, 255, 100)
			uiStroke3.Color = Color3.fromRGB(0, 255, 100)

			if localPlayer.Character then
				for _, descendant in pairs(localPlayer.Character:GetDescendants()) do
					if descendant:IsA("BasePart") and descendant.Transparency == 0 then
						descendant.Transparency = 0.5
					end
				end
			end

			return
		end

		textButton.Text = "INVISIBLE"
		textButton.TextColor3 = tbl16.Ghost
		uiStroke3.Color = tbl16.Ghost

		if localPlayer.Character then
			for _, descendant in pairs(localPlayer.Character:GetDescendants()) do
				if descendant:IsA("BasePart") and descendant.Transparency == 0.5 then
					descendant.Transparency = 0
				end
			end
		end
	end
end)

RunService.Heartbeat:Connect(function()
	if not fn() then
		return
	end

	if not (flag13 and frame2.Visible) then
		return
	end
	local character = localPlayer.Character
	if not character then
		return
	end
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChild("Humanoid")
	if not (humanoidRootPart and humanoid and humanoid.Health > 0) then
		return
	end

	if humanoidRootPart.Position.Y > 200 then
		return
	end
	local cFrame = humanoidRootPart.CFrame
	local cameraOffset = humanoid.CameraOffset
	local cFrame2 = cFrame * CFrame.new(0, -40, 0)
	humanoidRootPart.CFrame = cFrame2
	humanoid.CameraOffset = cFrame2:ToObjectSpace(CFrame.new(cFrame.Position)).Position
	RunService.RenderStepped:Wait()

	if humanoidRootPart.Parent and humanoid.Health > 0 then
		humanoidRootPart.CFrame = cFrame
		humanoid.CameraOffset = cameraOffset
	end
end)

localPlayer.CharacterAdded:Connect(function()
	if fn() and frame2.Visible then
		flag13 = false
		textButton.Text = "INVISIBLE"
		textButton.TextColor3 = tbl16.Ghost
		uiStroke3.Color = tbl16.Ghost
	end
end)

task.spawn(function()
	while fn() do
		if frame2 then
			if frame2.Visible then
				if flag13 then
					task.wait(0.5)
				else
					local tween = TweenService:Create(uiStroke3, TweenInfo.new(1, Enum.EasingStyle.Sine), { Transparency = 0.4 })
					tween:Play()
					tween.Completed:Wait()
					local tween2 = TweenService:Create(uiStroke3, TweenInfo.new(1, Enum.EasingStyle.Sine), { Transparency = 0 })
					tween2:Play()
					tween2.Completed:Wait()
				end
			else
				task.wait(0.5)
			end
		else
			task.wait(0.5)
		end
	end
end)

tbl4.AimTab:Toggle({
	Title = "Invisible",
	Desc = "NotYetHub.",
	Value = false,
	Callback = function(enabled)
		fn8(enabled)
	end,
})

teleportTab:Section({ Title = "Pad" })

local tbl17 = {
	["Right Platforms"] = {
		["1v1"] = { zone = "PadZone1", Main = "Pad1", Alt = "Pad2" },
		["2v2"] = { zone = "PadZone2", Main = "Pad1", Alt = "Pad2" },
		["3v3"] = { zone = "PadZone3", Main = "Pad1", Alt = "Pad2" },
		["4v4"] = { zone = "PadZone4", Main = "Pad1", Alt = "Pad2" },
	},
	["Left Platforms"] = {
		["1v1"] = { zone = "PadZone5", Main = "Pad1", Alt = "Pad2" },
		["2v2"] = { zone = "PadZone6", Main = "Pad1", Alt = "Pad2" },
		["3v3"] = { zone = "PadZone7", Main = "Pad1", Alt = "Pad2" },
		["4v4"] = { zone = "PadZone8", Main = "Pad1", Alt = "Pad2" },
	},
}

local tbl18 = { Main = false, Alt = false, DuelType = "1v1", PlatformRow = "Right Platforms" }

object.GetHRP = function(player)
	if player then
		local character = player.Character

		if character then
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
				return humanoidRootPart
			end
			return nil
		end
	end

	return nil
end

local function fn9(localPlayer2)
	if localPlayer2 then
		local character = localPlayer2.Character

		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				return humanoid
			end
		end
	end

	return nil
end

local function fn10(localPlayer2)
	if localPlayer2 then
		local attribute = localPlayer2:GetAttribute("Game")
		local flag14 = typeof(attribute) == "string"
		if flag14 then
			return attribute ~= ""
		end
		return flag14
	end

	return false
end

local function fn11()
	local playerGui = localPlayer:FindFirstChild("PlayerGui")
	if not playerGui then
		return false
	end
	playerGui = playerGui:FindFirstChild("Main") or playerGui
	local mainGameFrame = playerGui:FindFirstChild("MainGameFrame")

	if mainGameFrame then
		local ingameScore = mainGameFrame:FindFirstChild("IngameScore")

		if ingameScore then
			local timer = ingameScore:FindFirstChild("Timer")

			if timer then
				local v6 = tostring
				local text = timer.Text
				if text then
					return v6(text):match("^%s*%d+:%d%d%s*$") ~= nil
				end
				return v6(""):match("^%s*%d+:%d%d%s*$") ~= nil
			end

			return false
		end

		return false
	end

	return false
end

local function fn12(role)
	local platformRow

	if tbl17[tbl18.PlatformRow] then
		platformRow = tbl18.PlatformRow or "Right Platforms"
	else
		platformRow = "Right Platforms"
	end

	local duelType

	if tbl17[platformRow][tbl18.DuelType] then
		duelType = tbl18.DuelType or "1v1"
	else
		duelType = "1v1"
	end

	local v6 = tbl17[platformRow][duelType]
	local padZones = Workspace:FindFirstChild("PadZones")

	if padZones then
		local v7 = padZones:FindFirstChild(v6.zone)

		if v7 then
			local v8 = v7:FindFirstChild(v6[role] or v6.Main)

			if v8 then
				local pad = v8:FindFirstChild("Pad")
				if pad and pad:IsA("BasePart") then
					return pad
				end
			end
		end
	end

	return nil
end

local function fn13(descendant)
	if tbl18.Main or tbl18.Alt then
		if descendant.Name ~= "Game Stats" and descendant.Name ~= "You won!" then
			return
		end
		local screenGui4 = descendant:FindFirstAncestorWhichIsA("ScreenGui")

		if screenGui4 and screenGui4.Parent then
			pcall(function()
				screenGui4:Destroy()
			end)
		end
	end
end

local function fn14()
	if tbl18.Main or tbl18.Alt then
		local playerGui = localPlayer:FindFirstChild("PlayerGui")

		if playerGui then
			for _, descendant in ipairs(playerGui:GetDescendants()) do
				fn13(descendant)
			end
		end
	end
end

task.spawn(function()
	if fn() then
		localPlayer:WaitForChild("PlayerGui").DescendantAdded:Connect(function(descendant)
			if fn() then
				fn13(descendant)
			end
		end)
	end
end)

local function fn15()
	local packages = ReplicatedStorage:FindFirstChild("Packages")

	if packages then
		local networking = packages:FindFirstChild("Networking")

		if networking then
			local reMatchSetStatePlr = networking:FindFirstChild("RE/Match/SetStatePlr")
			if reMatchSetStatePlr and reMatchSetStatePlr:IsA("RemoteEvent") then
				return reMatchSetStatePlr
			end
		end
	end

	return nil
end

task.spawn(function()
	local v6

	while fn() do
		if tbl18.Main or tbl18.Alt then
			if not v6 or not v6.Parent then
				v6 = fn15()

				if v6 then
					pcall(function()
						v6:FireServer("REMOVE")
					end)
				end
			else
				pcall(function()
					v6:FireServer("REMOVE")
				end)

				task.wait(0.5)
				continue
			end
		end

		task.wait(0.5)
	end
end)

local index = {}
index.__index = index

index.new = function(arg)
	return setmetatable({
		_role = arg or "Main",
		_running = false,
		_conns = {},
		_tick = 0,
		_lastMove = 0,
		_highlightedPad = nil,
		_savedPadColor = nil,
	}, index)
end

index.IsEnabled = function(arg)
	if arg._role ~= "Main" then
		return tbl18.Alt
	end
	return tbl18.Main
end

index.IsOnPad = function(arg)
	local v6 = fn12(arg._role)
	local v7 = object.GetHRP(localPlayer)

	if v6 then
		if v7 then
			local v8 = v6.CFrame:PointToObjectSpace(v7.Position)
			local n12 = v6.Size / 2
			local flag14 = math.abs(v8.X) <= n12.X + 0.5

			if flag14 then
				flag14 = math.abs(v8.Z) <= n12.Z + 0.5

				if flag14 then
					flag14 = v8.Y >= -(n12.Y + 6)
					if flag14 then
						return v8.Y <= n12.Y + 14
					end
				end
			end

			return flag14
		end

		return false
	end

	return false
end

index.TimerVisible = function()
	return fn11()
end

index.TeleportToPad = function(arg)
	if arg:IsEnabled() then
		local v6 = fn12(arg._role)
		if not v6 or arg:IsOnPad() then
			return
		end

		if not (os.clock() - arg._lastMove < 0.5) then
			arg._lastMove = os.clock()
			local v7 = fn9(localPlayer)

			if v7 then
				pcall(function()
					v7:MoveTo(v6.Position)
				end)

				return
			end

			return
		end
	end
end

index.HighlightPad = function(arg, highlightedPad)
	if highlightedPad then
		if arg._highlightedPad ~= highlightedPad then
			if arg._highlightedPad and arg._savedPadColor then
				local highlightedPad2 = arg._highlightedPad
				local savedPadColor = arg._savedPadColor

				pcall(function()
					if highlightedPad2.Parent then
						highlightedPad2.Color = savedPadColor.Color
						highlightedPad2.Transparency = savedPadColor.Transparency
					end
				end)
			end

			arg._highlightedPad = highlightedPad
			arg._savedPadColor = { Color = highlightedPad.Color, Transparency = highlightedPad.Transparency }
		end

		local color2

		if arg._role ~= "Alt" then
			color2 = Color3.fromRGB(70, 145, 255)
		else
			color2 = Color3.fromRGB(255, 70, 70)
		end

		highlightedPad.Color = color2
		highlightedPad.Transparency = 0.5
		return
	end

	if arg._highlightedPad and arg._savedPadColor then
		local highlightedPad2 = arg._highlightedPad
		local savedPadColor = arg._savedPadColor

		pcall(function()
			if highlightedPad2.Parent then
				highlightedPad2.Color = savedPadColor.Color
				highlightedPad2.Transparency = savedPadColor.Transparency
			end
		end)
	end

	arg._highlightedPad = nil
	arg._savedPadColor = nil
end

index.Refresh = function(arg)
	if arg._running then
		if fn10(localPlayer) and localPlayer.Character then
			arg:HighlightPad(nil)
			return
		end
		local v6 = fn12(arg._role)
		arg:HighlightPad(v6)
		if arg:TimerVisible() then
			return
		end

		if arg:IsOnPad() then
			return
		end
		arg:TeleportToPad()
	end
end

index.Start = function(arg)
	if arg:IsEnabled() then
		if arg._running then
			return
		end
		arg._running = true
		arg._tick = 0

		local connection = RunService.Heartbeat:Connect(function(deltaTime)
			if fn() and arg._running then
				arg._tick = arg._tick + deltaTime

				if not (arg._tick < 0.5) then
					arg._tick = 0
					arg:Refresh()
					return
				end
			end
		end)

		table.insert(arg._conns, connection)
		arg:Refresh()
	end
end

index.Stop = function(arg)
	if arg._running then
		arg._running = false

		for _, conn in ipairs(arg._conns) do
			pcall(function()
				conn:Disconnect()
			end)
		end

		arg._conns = {}
		arg:HighlightPad(nil)
		return
	end

	arg:HighlightPad(nil)
end

local Main = index.new("Main")
local Alt = index.new("Alt")

local function fn16()
	if tbl18.Main then
		Main:Start()
	else
		Main:Stop()
	end

	if tbl18.Alt then
		Alt:Start()
		return
	end
	Alt:Stop()
end

teleportTab:Dropdown({
	Title = "Mode",
	Desc = "Select match type",
	Values = { "1v1", "2v2", "3v3", "4v4" },
	Value = "1v1",
	Callback = function(duelType)
		tbl18.DuelType = duelType
		fn16()
	end,
})

teleportTab:Dropdown({
	Title = "Platform",
	Desc = "Select pad row",
	Values = { "Right Platforms", "Left Platforms" },
	Value = "Right Platforms",
	Callback = function(platformRow)
		tbl18.PlatformRow = platformRow
		fn16()
	end,
})

teleportTab:Toggle({
	Title = "Auto Teleport Main",
	Desc = "NotYetHub",
	Value = false,
	Callback = function(main)
		tbl18.Main = main

		if main then
			fn14()
		end

		fn16()
	end,
})

teleportTab:Toggle({
	Title = "Auto Teleport ALT",
	Desc = "NotYetHub",
	Value = false,
	Callback = function(alt)
		tbl18.Alt = alt

		if alt then
			fn14()
		end

		fn16()
	end,
})

local flag14 = false
local connection
local globalShadows
local fogEnd
local shadowSoftness
local tbl19
local obj = setmetatable({}, { __mode = "k" })

local function fn17(arg)
	print("[Alexx Hub] " .. arg)
end

graficosTab:Section({ Title = "Optimization" })

graficosTab:Toggle({
	Title = "FPS Boost (Remove Textures)",
	Value = false,
	Callback = function(enabled)
		flag14 = enabled
		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		local NotYetHubPBRCache = Lighting:FindFirstChild("NotYetHubPBRCache")
		local v6

		if NotYetHubPBRCache then
			v6 = NotYetHubPBRCache
		else
			local folder = Instance.new("Folder")
			folder.Name = "NotYetHubPBRCache"
			folder.Parent = Lighting
			v6 = folder
		end

		if enabled then
			globalShadows = Lighting.GlobalShadows
			fogEnd = Lighting.FogEnd
			shadowSoftness = Lighting.ShadowSoftness
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 9e9
			Lighting.ShadowSoftness = 0

			if terrain then
				pcall(function()
					if not tbl19 then
						tbl19 = {
							WaterWaveSize = terrain.WaterWaveSize,
							WaterWaveSpeed = terrain.WaterWaveSpeed,
							WaterReflectance = terrain.WaterReflectance,
							WaterTransparency = terrain.WaterTransparency,
							Decoration = terrain.Decoration,
						}
					end

					terrain.WaterWaveSize = 0
					terrain.WaterWaveSpeed = 0
					terrain.WaterReflectance = 0
					terrain.WaterTransparency = 1
					terrain.Decoration = false
				end)
			end

			local function fn18(descendant)
				if flag14 and (descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") or descendant:IsA("SpecialMesh") or descendant:IsA("Light") or descendant:IsA("PostEffect") or descendant:IsA("SurfaceAppearance") or descendant:IsA("Clothing")) then
					pcall(function()
						if descendant:IsA("ScreenGui") then
							return
						end

						if descendant.Parent and descendant.Parent:FindFirstChild("Humanoid") then
							return
						end

						if descendant:IsA("BasePart") and not descendant:IsA("Terrain") then
							if not descendant:GetAttribute("OrigMat") then
								descendant:SetAttribute("OrigMat", descendant.Material.Name)
								descendant:SetAttribute("OrigCast", descendant.CastShadow)
								descendant:SetAttribute("OrigReflectance", descendant.Reflectance)
							end

							descendant.Material = Enum.Material.SmoothPlastic
							descendant.Reflectance = 0
							descendant.CastShadow = false

							if descendant:IsA("MeshPart") then
								if not descendant:GetAttribute("OrigTex") then
									descendant:SetAttribute("OrigTex", descendant.TextureID)
								end

								descendant.TextureID = ""
							end

							return
						end

						if descendant:IsA("SpecialMesh") then
							if not descendant:GetAttribute("OrigTex") then
								descendant:SetAttribute("OrigTex", descendant.TextureId)
							end

							descendant.TextureId = ""
							return
						end

						if descendant:IsA("SurfaceAppearance") or descendant:IsA("BaseWrap") or descendant:IsA("Clothing") then
							if not obj[descendant] then
								obj[descendant] = descendant.Parent
							end

							descendant.Parent = v6
							return
						end

						if descendant:IsA("Decal") or descendant:IsA("Texture") then
							if not descendant:GetAttribute("OrigTrans") then
								descendant:SetAttribute("OrigTrans", descendant.Transparency)
							end

							descendant.Transparency = 1
							return
						end

						if descendant:IsA("Light") or descendant:IsA("PostEffect") then
							if descendant:GetAttribute("OrigEnabled") == nil then
								descendant:SetAttribute("OrigEnabled", descendant.Enabled)
							end

							descendant.Enabled = false
						end
					end)
				end
			end

			task.spawn(function()
				local count = 0

				for _, descendant in pairs(Workspace:GetDescendants()) do
					if not flag14 then
						break
					end
					fn18(descendant)
					count += 1

					if count % 300 == 0 then
						task.wait()
					end
				end
			end)

			if not connection then
				connection = Workspace.DescendantAdded:Connect(function(descendant)
					if flag14 then
						fn18(descendant)
					end
				end)
			end

			fn17("FPS Boost Aplicando...")
			return
		end

		if globalShadows == nil and fogEnd == nil and not tbl19 then
			return
		end

		if globalShadows ~= nil then
			Lighting.GlobalShadows = globalShadows
		end

		if fogEnd ~= nil then
			Lighting.FogEnd = fogEnd
		end

		if shadowSoftness ~= nil then
			Lighting.ShadowSoftness = shadowSoftness
		end

		globalShadows = nil
		fogEnd = nil
		shadowSoftness = nil

		if terrain and tbl19 then
			pcall(function()
				terrain.WaterWaveSize = tbl19.WaterWaveSize
				terrain.WaterWaveSpeed = tbl19.WaterWaveSpeed
				terrain.WaterReflectance = tbl19.WaterReflectance
				terrain.WaterTransparency = tbl19.WaterTransparency
				terrain.Decoration = tbl19.Decoration
			end)

			tbl19 = nil
		end

		task.spawn(function()
			local count = 0

			for _, descendant in pairs(Workspace:GetDescendants()) do
				pcall(function()
					if descendant:IsA("BasePart") and descendant:GetAttribute("OrigMat") then
						local attribute = descendant:GetAttribute("OrigMat")

						if Enum.Material[attribute] then
							descendant.Material = Enum.Material[attribute]
						end

						descendant.CastShadow = descendant:GetAttribute("OrigCast")
						descendant.Reflectance = descendant:GetAttribute("OrigReflectance") or 0

						if descendant:IsA("MeshPart") and descendant:GetAttribute("OrigTex") then
							descendant.TextureID = descendant:GetAttribute("OrigTex")
						end

						return
					end

					if descendant:IsA("SpecialMesh") and descendant:GetAttribute("OrigTex") then
						descendant.TextureId = descendant:GetAttribute("OrigTex")
					elseif (descendant:IsA("Decal") or descendant:IsA("Texture")) and descendant:GetAttribute("OrigTrans") then
						descendant.Transparency = descendant:GetAttribute("OrigTrans")
					elseif (descendant:IsA("Light") or descendant:IsA("PostEffect")) and descendant:GetAttribute("OrigEnabled") ~= nil then
						descendant.Enabled = descendant:GetAttribute("OrigEnabled")
					end
				end)

				count += 1

				if count % 300 == 0 then
					task.wait()
				end
			end

			for _, child in pairs(v6:GetChildren()) do
				pcall(function()
					local parent = obj[child]

					if parent then
						child.Parent = parent
						obj[child] = nil
					end
				end)
			end
		end)

		if connection then
			connection:Disconnect()
			connection = nil
		end

		fn17("Graficos normales restaurados.")
	end,
})

graficosTab:Section({ Title = "Shaders" })
local tbl20 = {}

local function fn18()
	local terrain = Workspace:FindFirstChildOfClass("Terrain")

	tbl20 = {
		Brightness = Lighting.Brightness,
		ColorShift_Bottom = Lighting.ColorShift_Bottom,
		ColorShift_Top = Lighting.ColorShift_Top,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		ClockTime = Lighting.ClockTime,
		FogColor = Lighting.FogColor,
		FogEnd = Lighting.FogEnd,
		ExposureCompensation = Lighting.ExposureCompensation,
		ShadowSoftness = Lighting.ShadowSoftness,
		Ambient = Lighting.Ambient,
		GeographicLatitude = Lighting.GeographicLatitude,
		GlobalShadows = Lighting.GlobalShadows,
		EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
		EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
	}

	if terrain then
		tbl20.terrainSettings = {
			WaterWaveSize = terrain.WaterWaveSize,
			WaterWaveSpeed = terrain.WaterWaveSpeed,
			WaterReflectance = terrain.WaterReflectance,
			WaterTransparency = terrain.WaterTransparency,
			WaterColor = terrain.WaterColor,
		}
	end
end

task.spawn(function()
	task.wait(0.2)
	fn18()
end)

local function fn19()
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("BloomEffect") or child:IsA("ColorCorrectionEffect") then
			child:Destroy()
		elseif child:IsA("SunRaysEffect") then
			child:Destroy()
		elseif child:IsA("BlurEffect") then
			child:Destroy()
		elseif child:IsA("Sky") then
			child:Destroy()
		elseif child:IsA("Atmosphere") then
			child:Destroy()
		elseif child:IsA("DepthOfFieldEffect") then
			child:Destroy()
		end
	end

	if tbl20.Brightness then
		Lighting.Brightness = tbl20.Brightness
		Lighting.ColorShift_Bottom = tbl20.ColorShift_Bottom
		Lighting.ColorShift_Top = tbl20.ColorShift_Top
		Lighting.OutdoorAmbient = tbl20.OutdoorAmbient
		Lighting.ClockTime = tbl20.ClockTime
		Lighting.FogColor = tbl20.FogColor
		Lighting.FogEnd = tbl20.FogEnd
		Lighting.ExposureCompensation = tbl20.ExposureCompensation
		Lighting.ShadowSoftness = tbl20.ShadowSoftness
		Lighting.Ambient = tbl20.Ambient
		Lighting.GeographicLatitude = tbl20.GeographicLatitude
		Lighting.GlobalShadows = tbl20.GlobalShadows
		Lighting.EnvironmentSpecularScale = tbl20.EnvironmentSpecularScale
		Lighting.EnvironmentDiffuseScale = tbl20.EnvironmentDiffuseScale
	end

	local terrain = Workspace:FindFirstChildOfClass("Terrain")

	if terrain and tbl20.terrainSettings then
		terrain.WaterWaveSize = tbl20.terrainSettings.WaterWaveSize
		terrain.WaterWaveSpeed = tbl20.terrainSettings.WaterWaveSpeed
		terrain.WaterReflectance = tbl20.terrainSettings.WaterReflectance
		terrain.WaterTransparency = tbl20.terrainSettings.WaterTransparency
		terrain.WaterColor = tbl20.terrainSettings.WaterColor
	end
end

local function fn20()
	fn19()
	local bloomEffect = Instance.new("BloomEffect")
	bloomEffect.Intensity = 0.1
	bloomEffect.Threshold = 0
	bloomEffect.Size = 100
	bloomEffect.Parent = Lighting
	local blurEffect = Instance.new("BlurEffect")
	blurEffect.Size = 2
	blurEffect.Parent = Lighting
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.Saturation = 0.05
	colorCorrectionEffect.TintColor = Color3.fromRGB(255, 224, 219)
	colorCorrectionEffect.Parent = Lighting
	local sunRaysEffect = Instance.new("SunRaysEffect")
	sunRaysEffect.Intensity = 0.05
	sunRaysEffect.Parent = Lighting
	local sky = Instance.new("Sky")
	sky.SkyboxUp = "http://www.roblox.com/asset/?id=169210149"
	sky.SkyboxLf = "http://www.roblox.com/asset/?id=169210133"
	sky.SkyboxBk = "http://www.roblox.com/asset/?id=169210090"
	sky.SkyboxFt = "http://www.roblox.com/asset/?id=169210121"
	sky.SkyboxDn = "http://www.roblox.com/asset/?id=169210108"
	sky.SkyboxRt = "http://www.roblox.com/asset/?id=169210143"
	sky.StarCount = 100
	sky.Parent = Lighting
	local sky2 = Instance.new("Sky")
	sky2.SkyboxUp = "rbxassetid://323493360"
	sky2.SkyboxLf = "rbxassetid://323494252"
	sky2.SkyboxBk = "rbxassetid://323494035"
	sky2.SkyboxFt = "rbxassetid://323494130"
	sky2.SkyboxDn = "rbxassetid://323494368"
	sky2.SkyboxRt = "rbxassetid://323494067"
	sky2.SunAngularSize = 14
	sky2.Parent = Lighting
	Lighting.Brightness = 2.14
	Lighting.ColorShift_Bottom = Color3.fromRGB(11, 0, 20)
	Lighting.ColorShift_Top = Color3.fromRGB(240, 127, 14)
	Lighting.OutdoorAmbient = Color3.fromRGB(34, 0, 49)
	Lighting.ClockTime = 6.7
	Lighting.FogColor = Color3.fromRGB(94, 76, 106)
	Lighting.FogEnd = 1000
	Lighting.ExposureCompensation = 0.24
	Lighting.ShadowSoftness = 0
	Lighting.Ambient = Color3.fromRGB(59, 33, 27)
end

local function fn21()
	fn19()
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.Saturation = 0.2
	colorCorrectionEffect.Contrast = 0.05
	colorCorrectionEffect.Brightness = 0.02
	colorCorrectionEffect.TintColor = Color3.fromRGB(240, 200, 230)
	colorCorrectionEffect.Parent = Lighting
	local bloomEffect = Instance.new("BloomEffect")
	bloomEffect.Intensity = 0.3
	bloomEffect.Size = 80
	bloomEffect.Threshold = 0.4
	bloomEffect.Parent = Lighting
	local blurEffect = Instance.new("BlurEffect")
	blurEffect.Size = 0.8
	blurEffect.Parent = Lighting
	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.3
	atmosphere.Offset = 0.1
	atmosphere.Color = Color3.fromRGB(210, 170, 190)
	atmosphere.Decay = Color3.fromRGB(180, 140, 170)
	atmosphere.Glare = 0.4
	atmosphere.Parent = Lighting
	local sky = Instance.new("Sky")
	sky.SkyboxUp = "rbxassetid://169210149"
	sky.SkyboxLf = "rbxassetid://169210133"
	sky.SkyboxBk = "rbxassetid://169210090"
	sky.SkyboxFt = "rbxassetid://169210121"
	sky.SkyboxDn = "rbxassetid://169210108"
	sky.SkyboxRt = "rbxassetid://169210143"
	sky.SunAngularSize = 6
	sky.StarCount = 200
	sky.Parent = Lighting
	Lighting.Brightness = 2.5
	Lighting.ClockTime = 16
	Lighting.FogColor = Color3.fromRGB(160, 140, 160)
	Lighting.FogEnd = 1500
	Lighting.ShadowSoftness = 0.2
	Lighting.ColorShift_Top = Color3.fromRGB(230, 190, 220)
	Lighting.ColorShift_Bottom = Color3.fromRGB(140, 120, 180)
	Lighting.OutdoorAmbient = Color3.fromRGB(180, 160, 190)
	Lighting.Ambient = Color3.fromRGB(130, 120, 150)
	Lighting.EnvironmentSpecularScale = 0.7
	Lighting.EnvironmentDiffuseScale = 0.7
	local terrain = Workspace:FindFirstChildOfClass("Terrain")

	if terrain then
		terrain.WaterColor = Color3.fromRGB(120, 110, 160)
		terrain.WaterTransparency = 0.7
		terrain.WaterReflectance = 0.7
	end
end

local function fn22()
	fn19()
	local bloomEffect = Instance.new("BloomEffect")
	bloomEffect.Intensity = 0.45
	bloomEffect.Size = 40
	bloomEffect.Threshold = 0.2
	bloomEffect.Parent = Lighting
	local blurEffect = Instance.new("BlurEffect")
	blurEffect.Size = 2
	blurEffect.Parent = Lighting
	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect.Brightness = 0.02
	colorCorrectionEffect.Contrast = 0.15
	colorCorrectionEffect.Saturation = 0.15
	colorCorrectionEffect.TintColor = Color3.fromRGB(210, 225, 255)
	colorCorrectionEffect.Parent = Lighting
	local sunRaysEffect = Instance.new("SunRaysEffect")
	sunRaysEffect.Intensity = 0.15
	sunRaysEffect.Spread = 0.75
	sunRaysEffect.Parent = Lighting
	local sky = Instance.new("Sky")
	sky.SkyboxUp = "http://www.roblox.com/asset/?id=169210149"
	sky.SkyboxLf = "http://www.roblox.com/asset/?id=169210133"
	sky.SkyboxBk = "http://www.roblox.com/asset/?id=169210090"
	sky.SkyboxFt = "http://www.roblox.com/asset/?id=169210121"
	sky.SkyboxDn = "http://www.roblox.com/asset/?id=169210108"
	sky.SkyboxRt = "http://www.roblox.com/asset/?id=169210143"
	sky.StarCount = 5000
	sky.MoonAngularSize = 18
	sky.Parent = Lighting
	Lighting.Brightness = 4
	Lighting.ColorShift_Bottom = Color3.fromRGB(25, 40, 60)
	Lighting.ColorShift_Top = Color3.fromRGB(160, 180, 240)
	Lighting.OutdoorAmbient = Color3.fromRGB(50, 65, 95)
	Lighting.ClockTime = 0
	Lighting.FogColor = Color3.fromRGB(15, 20, 30)
	Lighting.FogEnd = 2500
	Lighting.ExposureCompensation = 0.28
	Lighting.ShadowSoftness = 0.1
	Lighting.Ambient = Color3.fromRGB(5, 8, 10)
	Lighting.GeographicLatitude = 85
	Lighting.GlobalShadows = true
	Lighting.EnvironmentSpecularScale = 1
	Lighting.EnvironmentDiffuseScale = 1
	local terrain = Workspace:FindFirstChildOfClass("Terrain")

	if terrain then
		terrain.WaterWaveSize = 0.12
		terrain.WaterWaveSpeed = 8
		terrain.WaterReflectance = 1
		terrain.WaterTransparency = 0.85
		terrain.WaterColor = Color3.fromRGB(15, 25, 45)
	end
end

graficosTab:Slider({
	Title = "Game Time",
	Desc = "Changes in-game time of day.",
	Step = 0.1,
	Value = { Min = 0, Max = 24, Default = 14 },
	Callback = function(clockTime)
		Lighting.ClockTime = clockTime
	end,
})

graficosTab:Button({
	Title = "Tokyowami",
	Desc = "Warm sunset with fog.",
	Callback = function()
		fn20()
		fn17("Tokyowami aplicado")
	end,
})

graficosTab:Button({
	Title = "Night",
	Desc = "Starry night with neons.",
	Callback = function()
		fn22()
		fn17("Modo Noche aplicado")
	end,
})

graficosTab:Button({
	Title = "Pink",
	Desc = "Pink and purple synthwave style.",
	Callback = function()
		fn21()
		fn17("Pink Hour aplicado")
	end,
})

graficosTab:Button({
	Title = "Reset Shader",
	Desc = "Restore default values.",
	Callback = function()
		fn19()
		fn17("Shader original restaurado")
	end,
})

animsTab:Section({ Title = "Animation Packs" })
local v6

local tbl21 = {
	idle2 = "Animation2",
	idle3 = "Animation3",
	swimidle = "SwimIdle",
	walk = "WalkAnim",
	run = "RunAnim",
	jump = "JumpAnim",
	fall = "FallAnim",
	climb = "ClimbAnim",
	toolnone = "ToolNoneAnim",
	toolslash = "ToolSlashAnim",
	toollunge = "ToolLungeAnim",
	sit = "SitAnim",
	wave = "WaveAnim",
	point = "PointAnim",
	cheer = "CheerAnim",
	laugh = "LaughAnim",
	stylishpose = "StylishPose",
	ninjapose = "NinjaPose",
	elderpose = "ElderPose",
}

local function fn23(list)
	task.spawn(function()
		local animate = (player2.Character or player2.CharacterAdded:Wait()):WaitForChild("Animate", 5)
		if not animate then
			return
		end
		animate.Disabled = true

		for k, animationId in pairs(list) do
			local v7 = animate:FindFirstChild(k)

			if not v7 then
				v7 = animate:FindFirstChild(k:gsub("^%l", string.upper) .. "Anim")

				if not v7 then
					v7 = animate:FindFirstChild(k:upper())
					if not v7 then
						continue
					end
				end
			end

			local v8 = v7:FindFirstChild(tbl21[k] or "Animation1")

			if v8 and v8:IsA("Animation") then
				v8.AnimationId = animationId
			end
		end

		local function fn24(key, key2)
			local v7 = animate:FindFirstChild(key)

			if v7 then
				local v8 = v7:FindFirstChild(key2)

				if v8 and v8:IsA("Animation") then
					v8.AnimationId = ""
				end
			end

			return 116394450
		end

		fn24("stylishpose", "StylishPose")
		fn24("ninjapose", "NinjaPose")
		fn24("elderpose", "ElderPose")
		task.wait()
		animate.Disabled = false
	end)
end

player2.CharacterAdded:Connect(function()
	if v6 then
		fn23(v6)
	end
end)

local tbl22 = {
	Ninja = {
		walk = "rbxassetid://10921162768",
		run = "rbxassetid://10921157929",
		jump = "rbxassetid://10921160088",
		fall = "rbxassetid://10921159222",
		climb = "rbxassetid://10921154678",
		idle = "rbxassetid://10921155160",
		ninjapose = "rbxassetid://10921156883",
		toolnone = "rbxassetid://507768375",
		toollunge = "rbxassetid://522638767",
		toolslash = "rbxassetid://522635514",
		swim = "rbxassetid://10922757002",
		sit = "rbxassetid://2506281703",
		cheer = "rbxassetid://507770677",
		laugh = "rbxassetid://507770818",
		wave = "rbxassetid://507770239",
		point = "rbxassetid://507770453",
	},
	Zombie = {
		walk = "rbxassetid://10921355261",
		run = "rbxassetid://616163682",
		jump = "rbxassetid://10921351278",
		fall = "rbxassetid://10921350320",
		climb = "rbxassetid://10921343576",
		toolnone = "rbxassetid://507768375",
		idle = "rbxassetid://10921347258",
	},
	Stylish = {
		walk = "rbxassetid://109168724482748",
		run = "rbxassetid://81024476153754",
		jump = "rbxassetid://116936326516985",
		fall = "rbxassetid://92294537340807",
		climb = "rbxassetid://119377220967554",
		idle = "rbxassetid://133806214992291",
		stylishpose = "rbxassetid://87105332133518",
		toolnone = "rbxassetid://507768375",
		toollunge = "rbxassetid://522638767",
		toolslash = "rbxassetid://522635514",
		swim = "rbxassetid://134591743181628",
		swimidle = "rbxassetid://98854111361360",
		sit = "rbxassetid://2506281703",
		cheer = "rbxassetid://507770677",
		laugh = "rbxassetid://507770818",
		wave = "rbxassetid://507770239",
		point = "rbxassetid://507770453",
	},
	Ghost = {
		walk = "rbxassetid://122150855457006",
		run = "rbxassetid://82598234841035",
		jump = "rbxassetid://75290611992385",
		fall = "rbxassetid://98600215928904",
		climb = "rbxassetid://88763136693023",
		idle = "rbxassetid://122257458498464",
		stylishpose = "rbxassetid://89262795687364",
		toolnone = "rbxassetid://507768375",
		toollunge = "rbxassetid://522638767",
		toolslash = "rbxassetid://522635514",
		swim = "rbxassetid://133308483266208",
		swimidle = "rbxassetid://109346520324160",
		sit = "rbxassetid://2506281703",
		cheer = "rbxassetid://507770677",
		laugh = "rbxassetid://507770818",
		wave = "rbxassetid://507770239",
		point = "rbxassetid://507770453",
	},
	Mage = {
		walk = "rbxassetid://84782014405060",
		run = "rbxassetid://85232146719894",
		jump = "rbxassetid://140300561900880",
		fall = "rbxassetid://129591520941189",
		climb = "rbxassetid://94364927317793",
		idle = "rbxassetid://133226513780673",
		toolnone = "rbxassetid://507768375",
		toollunge = "rbxassetid://522638767",
		toolslash = "rbxassetid://522635514",
		swim = "rbxassetid://117741052845105",
		swimidle = "rbxassetid://133871172755161",
		sit = "rbxassetid://2506281703",
		cheer = "rbxassetid://507770677",
		laugh = "rbxassetid://507770818",
		wave = "rbxassetid://507770239",
		point = "rbxassetid://507770453",
	},
	Levitation = {
		walk = "rbxassetid://83842218823011",
		run = "rbxassetid://118320322718866",
		jump = "rbxassetid://109996626521204",
		fall = "rbxassetid://95603166884636",
		climb = "rbxassetid://97824616490448",
		idle = "rbxassetid://110211186840347",
		stylishpose = "rbxassetid://99129837931148",
		toolnone = "rbxassetid://507768375",
		toollunge = "rbxassetid://522638767",
		toolslash = "rbxassetid://522635514",
		swim = "rbxassetid://134530128383903",
		swimidle = "rbxassetid://94922130551805",
		sit = "rbxassetid://2506281703",
		cheer = "rbxassetid://507770677",
		laugh = "rbxassetid://507770818",
		wave = "rbxassetid://507770239",
		point = "rbxassetid://507770453",
	},
	Elder = {
		walk = "rbxassetid://10921111375",
		run = "rbxassetid://10921104374",
		jump = "rbxassetid://10921107367",
		fall = "rbxassetid://10921105765",
		climb = "rbxassetid://10921100400",
		idle = "rbxassetid://10921101664",
		elderpose = "rbxassetid://10921103538",
		toolnone = "rbxassetid://507768375",
		toollunge = "rbxassetid://522638767",
		toolslash = "rbxassetid://522635514",
		swim = "rbxassetid://10921108971",
		swimidle = "rbxassetid://1092110146",
		sit = "rbxassetid://2506281703",
		cheer = "rbxassetid://507770677",
		laugh = "rbxassetid://507770818",
		wave = "rbxassetid://507770239",
		point = "rbxassetid://507770453",
	},
	Bicicleta = {
		walk = "rbxassetid://98707881660541",
		run = "rbxassetid://102775737211919",
		jump = "rbxassetid://129144847881258",
		fall = "rbxassetid://110684787086498",
		climb = "rbxassetid://88267082364595",
		idle = "rbxassetid://126390120399173",
		idle2 = "rbxassetid://136791517336633",
		idle3 = "rbxassetid://14366558676",
		swim = "rbxassetid://116700888013068",
		swimidle = "rbxassetid://87621024705272",
		toolnone = "rbxassetid://507768375",
		toollunge = "rbxassetid://522638767",
		toolslash = "rbxassetid://522635514",
		sit = "rbxassetid://2506281703",
		cheer = "rbxassetid://507770677",
		laugh = "rbxassetid://507770818",
		wave = "rbxassetid://507770239",
		point = "rbxassetid://507770453",
	},
	Bubbly = {
		walk = "rbxassetid://90478085024465",
		run = "rbxassetid://134824450619865",
		jump = "rbxassetid://121454505477205",
		fall = "rbxassetid://94788218468396",
		climb = "rbxassetid://12114583950231",
		idle = "rbxassetid://98281136301627",
		swim = "rbxassetid://105962919001086",
		swimidle = "rbxassetid://129126268464847",
		stylishpose = "rbxassetid://133117300343405",
		toolnone = "rbxassetid://507768375",
		toollunge = "rbxassetid://522638767",
		toolslash = "rbxassetid://522635514",
		sit = "rbxassetid://2506281703",
		cheer = "rbxassetid://507770677",
		laugh = "rbxassetid://507770818",
		wave = "rbxassetid://507770239",
		point = "rbxassetid://507770453",
	},
}

animsTab:Dropdown({
	Title = "Select Pack",
	Values = {
		"None",
		"Ninja",
		"Zombie",
		"Stylish",
		"Ghost",
		"Mage",
		"Levitation",
		"Elder",
		"Bicicleta",
		"Bubbly",
	},
	Value = "None",
	Callback = function(option)
		if option ~= "None" then
			local v7 = tbl22[option]

			if v7 then
				v6 = v7
				fn23(v7)
				return
			end

			return
		end

		v6 = nil
	end,
})

animsTab:Section({ Title = "Emotes" })
local v7
local v8

local tbl23 = {
	["YB Jump"] = "15609995579",
	Dance = "10714340543",
	Bubly = "93120341268524",
	Baile = "114774556469581",
	Baile2 = "88050523705839",
	mediohueva = "92747295139963",
	Baile3 = "104748118296461",
	Elmejordetodos = "74430100028293",
	Emote1 = "82238508652742",
}

local function fn24()
	if v7 then
		v7:Stop()
		v7:Destroy()
		v7 = nil
	end

	if v8 then
		v8:Destroy()
		v8 = nil
	end
end

local function fn25(arg)
	local v9 = fn24
	fn24()
	local humanoid = (player2.Character or player2.CharacterAdded:Wait()):WaitForChild("Humanoid")
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. arg
	v8 = animation
	v7 = animator:LoadAnimation(animation)
	v7.Priority = Enum.AnimationPriority.Action
	v7.Looped = true
	v7:Play()
end

if player2.Character then
	player2.Character:WaitForChild("Humanoid").Running:Connect(function(arg)
		if not (arg > 0) then
			return
		end
		fn24()
	end)
end

player2.CharacterAdded:Connect(function(character)
	character:WaitForChild("Humanoid").Running:Connect(function(arg)
		if not (arg > 0) then
			return
		end
		fn24()
	end)
end)

animsTab:Dropdown({
	Title = "Select Emote",
	Values = {
		"None",
		"YB Jump",
		"Dance",
		"Bubly",
		"Baile",
		"Baile2",
		"mediohueva",
		"Baile3",
		"Elmejordetodos",
		"Emote1",
	},
	Value = "None",
	Callback = function(option)
		if option ~= "None" then
			fn25(tbl23[option])
			return
		end
		fn24()
	end,
})

settingsTab:Section({ Title = "Avatar" })
local str3 = "NotYetHubSkin"
local flag15 = false

local function fn26()
	if type(getgenv) == "function" then
		local ok3, result3 = pcall(getgenv)
		if ok3 and type(result3) == "table" then
			return result3
		end
	end

	return _G
end

local function fn27()
	local v9 = fn26()[str3]

	if type(v9) ~= "table" or not v9.gui then
		local ok3, result3 = pcall(function()
			if gethui then
				local hui = gethui()
				if hui then
					return hui
				end
			end

			return CoreGui
		end)

		if not (ok3 and result3) then
			result3 = CoreGui
		end

		return result3:FindFirstChild("NotYetHubSkin")
	end

	return v9.gui
end

local function fn28()
	local v9 = fn26()

	if flag15 then
		local v10 = fn27()
		if v10 then
			v10.Enabled = true
			return
		end
		v9[str3] = nil
		flag15 = false
	end

	local function fn29()
		loadstring(game:HttpGet("https://gist.githubusercontent.com/carlossano888-create/a218ceef3220c4848d67ed830265b0bf/raw/5f3fa826e634c17409caad50de26b050254a680f/gistfile1.txt"))()
	end

	if pcall(fn29) then
		flag15 = true
	end
end

local function fn29()
	local v9 = fn26()
	local v10 = fn27()
	if v10 then
		v10.Enabled = false
		return
	end
	local v11 = v9[str3]

	if type(v11) == "table" and type(v11.quitar) == "function" then
		pcall(v11.quitar)
	end

	v9[str3] = nil
	flag15 = false
end

settingsTab:Toggle({
	Title = "Avatar",
	Desc = "Shows the UI",
	Value = false,
	Callback = function(enabled)
		if enabled then
			fn28()
			return
		end
		fn29()
	end,
})

settingsTab:Section({ Title = "Auto Load" })
local flag16 = false

local function fn30()
	if flag16 then
		return
	end

	if v2.AutoLoadEnabled then
		if type(queue_on_teleport) ~= "function" then
			return
		end

		if pcall(queue_on_teleport, [[        local env = _G
        if type(getgenv) == "function" then
            local envOk, executorEnv = pcall(getgenv)
            if envOk and type(executorEnv) == "table" then
                env = executorEnv
            end
        end
        if env.AutoLoadEnabled == false then
            return
        end
        env.AutoLoadEnabled = true
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ale818516-droid/NotYetHub/main/NotYetHub.lua"))()
    ]]) then
			flag16 = true
		end
	end
end

settingsTab:Toggle({
	Title = "Auto Load",
	Desc = "Re-runs the script when changing servers.",
	Value = v2.AutoLoadEnabled == true,
	Callback = function(autoLoadEnabled)
		v2.AutoLoadEnabled = autoLoadEnabled

		if autoLoadEnabled then
			fn30()
		end
	end,
})

if v2.AutoLoadEnabled then
	fn30()
end

settingsTab:Section({ Title = "Chests" })

local values = {
	"Mythic Box #1",
	"Mythic Box #2",
	"Mythic Box #3",
	"Mythic Box #4",
	"Gun Box #1",
	"Gun Box #2",
	"Knife Box #1",
	"Knife Box #2",
}

local tbl24 = { selected = values[1], autoBuy = false }

local function fn31()
	local rfShopBuyCase = ReplicatedStorage.Packages.Networking:FindFirstChild("RF/Shop/BuyCase")
	if not rfShopBuyCase then
		return
	end

	local ok3, result3 = pcall(function()
		return rfShopBuyCase:InvokeServer(tbl24.selected)
	end)

	if ok3 then
		local str4

		if type(result3) ~= "table" then
			str4 = "Desconocido (Revisa tu inventario)"

			if result3 ~= nil then
				str4 = tostring(result3)
			end
		else
			str4 = result3.Item or result3.Weapon or result3.Name or result3[1] or HttpService:JSONEncode(result3)
		end

		fn17(string.sub(tostring(str4), 1, 35))
		return
	end

	fn17("Error al comprar o sin dinero.")
end

settingsTab:Dropdown({
	Title = "Select Chest",
	Values = values,
	Value = values[1],
	Callback = function(selected)
		tbl24.selected = selected
	end,
})

settingsTab:Button({
	Title = "Buy 1 Chest",
	Desc = "Opens the selected chest.",
	Callback = function()
		task.spawn(fn31)
	end,
})

settingsTab:Toggle({
	Title = "Auto Buy Chests",
	Desc = "Buys the selected chest",
	Value = false,
	Callback = function(autoBuy)
		tbl24.autoBuy = autoBuy

		if autoBuy then
			fn17("Comprar Cofres")

			task.spawn(function()
				while tbl24.autoBuy and fn() do
					fn31()
					task.wait(1.5)
				end
			end)

			return
		end

		fn17("Detenido")
	end,
})

settingsTab:Section({ Title = "Codes" })
local canjeado = "HOTEL"

local function fn32(arg)
	local rfCodesCode = ReplicatedStorage.Packages.Networking:FindFirstChild("RF/Codes/Code")
	if not rfCodesCode then
		return false
	end

	return (pcall(function()
		rfCodesCode:InvokeServer(arg)
	end))
end

settingsTab:Dropdown({
	Title = "Select Code",
	Values = { "HOTEL", "FREE", "BACK", "GAME", "EGGHUNT" },
	Value = "HOTEL",
	Callback = function(option)
		canjeado = option
	end,
})

settingsTab:Button({
	Title = "Redeem Selected",
	Callback = function()
		fn32(canjeado)
		fn17("Canjeado: " .. canjeado)
	end,
})

settingsTab:Button({
	Title = "Redeem ALL",
	Desc = "Redeems the full list.",
	Callback = function()
		task.spawn(function()
			for _, item in ipairs({ "HOTEL", "FREE", "BACK", "GAME", "EGGHUNT" }) do
				fn32(item)
				task.wait(1)
			end

			fn17("Todos canjeados")
		end)
	end,
})

settingsTab:Section({ Title = "Configuration" })
local str4 = "Config 1"

local function fn33(arg)
	return "NotYetHub_" .. string.gsub(tostring(arg or "Config1"), "[^%w_%-]", "")
end

local function fn34(title)
	if Beta and type(Beta.notify) == "function" then
		pcall(function()
			Beta:notify({ title = title, content = "", duration = 2.5, notify_type = "normal" })
		end)
	end

	if type(fn17) ~= "function" then
		return
	end
	pcall(fn17, title)
end

local function fn35(arg)
	if type(writefile) ~= "function" then
		fn34("Configuración no disponible")
		return false
	end
	local values2 = {}
	local configItems = Beta.__config_items or {}

	for _, configItem in ipairs(configItems) do
		local ok3, result3 = pcall(configItem.get)

		if ok3 and result3 ~= nil then
			values2[configItem.id] = result3
		end
	end

	local ok3, result3 = pcall(function()
		return HttpService:JSONEncode({ version = 1, values = values2 })
	end)

	if ok3 then
		if pcall(writefile, "Euphoria_" .. fn33(arg) .. ".json", result3) then
			fn34("Configuración guardada")
			return true
		end
		fn34("Configuración no disponible")
		return false
	end

	fn34("Configuración no disponible")
	return false
end

local function deepCopy(value)
	if type(readfile) ~= "function" then
		fn34("Configuración no disponible")
		return false
	end
	local ok3, result3 = pcall(readfile, "Euphoria_" .. fn33(value) .. ".json")

	if ok3 then
		if type(result3) ~= "string" then
			fn34("Configuración no disponible")
			return false
		end

		local ok4, result4 = pcall(function()
			return HttpService:JSONDecode(result3)
		end)

		if ok4 then
			if type(result4) ~= "table" then
				fn34("Configuración no disponible")
				return false
			end

			if type(result4.values) ~= "table" then
				fn34("Configuración no disponible")
				return false
			end
			local configItems = Beta.__config_items or {}

			for _, configItem in ipairs(configItems) do
				local v9 = result4.values[configItem.id]

				if v9 ~= nil then
					pcall(configItem.set, v9)
				end
			end

			fn34("Configuración cargada")
			return true
		end

		fn34("Configuración no disponible")
		return false
	end

	fn34("Configuración no disponible")
	return false
end

settingsTab:Dropdown({
	Title = "Config",
	Values = { "Config 1", "Config 2", "Config 3", "Config 4", "Config 5", "Config 6" },
	Value = "Config 1",
	Callback = function(option)
		str4 = option
	end,
})

settingsTab:Button({
	Title = "Save Config",
	Desc = "Saves toggles/sliders/dropdowns to the slot",
	Callback = function()
		fn35(str4)
	end,
})

settingsTab:Button({
	Title = "Load Config",
	Desc = "Loads the slot and applies controls",
	Callback = function()
		deepCopy(str4)
	end,
})

task.spawn(function()
	pcall(function()
		if soundsTab then
			local tbl25 = {
				{ Name = "Onichaaan", Id = "114361503583259" },
				{ Name = "Omagaaa", Id = "4496966777" },
				{ Name = "korummm", Id = "119896940405402" },
				{ Name = "FAAAH XD", Id = "92076037937225" },
				{ Name = "FNAF", Id = "109302722677792" },
			}

			local tbl26 = {
				{ Name = "Revolver", Id = "680140087" },
				{ Name = "Magia de Anime", Id = "109296938403067" },
				{ Name = "Laser", Id = "4400449399" },
			}

			local tbl27 = { { Name = "Revolver", Id = "138084889" }, { Name = "Laser", Id = "129456040607483" } }

			local function fn36(list)
				local tbl28 = {}

				for i, item in ipairs(list) do
					tbl28[i] = item.Name
				end

				return 38378409, tbl28
			end

			local function fn37(arg, option)
				for _, item in ipairs(arg) do
					if item.Name ~= option then
						continue
					end
					return item.Id
				end

				return arg[1].Id
			end

			local id = tbl25[1].Id
			local id2 = tbl26[1].Id
			local id3 = tbl27[1].Id
			local flag17 = false
			local flag18 = false
			local flag19 = false
			local str5 = id
			local str6 = id2
			local str7 = id3
			local obj2 = setmetatable({}, { __mode = "k" })

			local function fn38(arg)
				local str8 = tostring(arg or ""):gsub("%D", "")
				if str8 ~= "" then
					return "rbxassetid://" .. str8
				end
				return nil
			end

			local function fn39(descendant)
				local character = localPlayer.Character
				local backpack = localPlayer:FindFirstChildOfClass("Backpack")
				local renderedObjects = workspace:FindFirstChild("RenderedObjects")
				renderedObjects = renderedObjects and renderedObjects:FindFirstChild("LocalThrowingKnife")
				local throwingLocalKnife = workspace:FindFirstChild("ThrowingLocalKnife")
				local v9

				if character then
					v9 = descendant:IsDescendantOf(character)
					if v9 then
						return v9
					end
				end

				if backpack then
					v9 = descendant:IsDescendantOf(backpack)
					if v9 then
						return v9
					end
				end

				if renderedObjects then
					v9 = descendant:IsDescendantOf(renderedObjects)
					if v9 then
						return v9
					end
				end

				if throwingLocalKnife then
					return (descendant:IsDescendantOf(throwingLocalKnife))
				end
				return throwingLocalKnife
			end

			local function fn40(descendant)
				if not descendant or not descendant:IsA("Sound") then
					return
				end

				if not obj2[descendant] then
					obj2[descendant] = { Id = descendant.SoundId, Volume = descendant.Volume }
				end

				local v9 = obj2[descendant]
				local str8 = descendant.Name:lower()

				if str8 ~= "died" then
					if fn39(descendant) then
						if str8 ~= "kill" and str8 ~= "throwkill" and str8 ~= "gunkill" and str8 ~= "killsound" and str8 ~= "kill sound" then
							if str8 ~= "gunshot" then
								if str8 ~= "reload" then
									return
								end
								local id4 = fn38(id3)

								if not (flag19 and id4) then
									id4 = v9.Id
								end

								descendant.SoundId = id4
								return
							end

							local id4 = fn38(id2)

							if not (flag18 and id4) then
								id4 = v9.Id
							end

							descendant.SoundId = id4
							return
						end

						local id4 = fn38(id)

						if not (flag17 and id4) then
							id4 = v9.Id
						end

						descendant.SoundId = id4
						return
					end

					return
				end

				local model = descendant:FindFirstAncestorOfClass("Model")

				if model and model:FindFirstChildOfClass("Humanoid") then
					if model ~= localPlayer.Character then
						if flag17 then
							local soundId = fn38(id)

							if soundId then
								descendant.SoundId = soundId
								descendant.Volume = v9.Volume
								return
							end

							return
						end

						descendant.SoundId = v9.Id
						descendant.Volume = v9.Volume
						return
					end

					descendant.Volume = 0

					pcall(function()
						descendant:Stop()
					end)
				end
			end

			local function fn41()
				local tbl28 = {}

				if localPlayer.Character then
					tbl28[#tbl28 + 1] = localPlayer.Character
				end

				local backpack = localPlayer:FindFirstChildOfClass("Backpack")

				if backpack then
					tbl28[#tbl28 + 1] = backpack
				end

				local renderedObjects = workspace:FindFirstChild("RenderedObjects")

				if renderedObjects then
					tbl28[#tbl28 + 1] = renderedObjects
				end

				local throwingLocalKnife = workspace:FindFirstChild("ThrowingLocalKnife")

				if throwingLocalKnife then
					tbl28[#tbl28 + 1] = throwingLocalKnife
				end

				for _, item in ipairs(tbl28) do
					for _, descendant in ipairs(item:GetDescendants()) do
						fn40(descendant)
					end
				end
			end

			game.DescendantAdded:Connect(function(descendant)
				if fn() then
					task.defer(function()
						fn40(descendant)
					end)
				end
			end)

			localPlayer.CharacterAdded:Connect(function()
				if fn() then
					task.wait(1)
					fn41()
				end
			end)

			soundsTab:Section({ Title = "Kill Sound" })

			soundsTab:Toggle({
				Title = "Kill Sounds",
				Value = false,
				Callback = function(enabled)
					flag17 = enabled == true
					fn41()
				end,
			})

			soundsTab:Dropdown({
				Title = "Kill Preset",
				Values = table.pack(fn36(tbl25))[2],
				Value = tbl25[1].Name,
				Callback = function(option)
					id = fn37(tbl25, option)
					str5 = id
					fn41()
				end,
			})

			soundsTab:Textbox({
				Title = "Kill ID",
				Placeholder = "Escribe un ID de Roblox",
				Callback = function(text)
					str5 = tostring(text or "")
				end,
			})

			soundsTab:Button({
				Title = "Apply Kill ID",
				Callback = function()
					local v9 = fn38(str5)

					if v9 then
						id = v9:gsub("rbxassetid://", "")
						fn41()
					end
				end,
			})

			soundsTab:Section({ Title = "Shoot Sound" })

			soundsTab:Toggle({
				Title = "Shoot Sound",
				Value = false,
				Callback = function(enabled)
					flag18 = enabled == true
					fn41()
				end,
			})

			soundsTab:Dropdown({
				Title = "Shoot Preset",
				Values = table.pack(fn36(tbl26))[2],
				Value = tbl26[1].Name,
				Callback = function(option)
					id2 = fn37(tbl26, option)
					str6 = id2
					fn41()
				end,
			})

			soundsTab:Textbox({
				Title = "Shoot ID",
				Placeholder = "Escribe un ID de Roblox",
				Callback = function(text)
					str6 = tostring(text or "")
				end,
			})

			soundsTab:Button({
				Title = "Apply Shoot ID",
				Callback = function()
					local v9 = fn38(str6)

					if v9 then
						id2 = v9:gsub("rbxassetid://", "")
						fn41()
					end
				end,
			})

			soundsTab:Section({ Title = "Reload Sound" })

			soundsTab:Toggle({
				Title = "Reload Sound",
				Value = false,
				Callback = function(enabled)
					flag19 = enabled == true
					fn41()
				end,
			})

			soundsTab:Dropdown({
				Title = "Reload Preset",
				Values = table.pack(fn36(tbl27))[2],
				Value = tbl27[1].Name,
				Callback = function(option)
					id3 = fn37(tbl27, option)
					str7 = id3
					fn41()
				end,
			})

			soundsTab:Textbox({
				Title = "Reload ID",
				Placeholder = "Escribe un ID de Roblox",
				Callback = function(text)
					str7 = tostring(text or "")
				end,
			})

			soundsTab:Button({
				Title = "Apply Reload ID",
				Callback = function()
					local v9 = fn38(str7)

					if v9 then
						id3 = v9:gsub("rbxassetid://", "")
						fn41()
					end
				end,
			})
		end
	end)
end)

task.spawn(function()
	pcall(function()
		if effectsTab then
			local Debris = game:GetService("Debris")
			local v9
			local flag17 = false
			local n12 = -math.huge
			local flag18 = false
			local connection2
			local flag19 = false
			local count = 0

			local tbl25 = {
				Enabled = false,
				Selected = "SpiritOverload",
				Request = 0,
				PositionConnections = {},
				TrackedPlayers = {},
				RecentPositions = {},
				Spawned = {},
				SourceTemplates = {},
				PendingTemplates = {},
			}

			local function fn36(arg)
				if arg then
					for k, connection3 in pairs(arg) do
						if connection3 then
							pcall(function()
								if type(connection3) ~= "userdata" then
									if type(connection3) == "table" and connection3.Disconnect then
										connection3:Disconnect()
									end
								elseif connection3.Disconnect then
									connection3:Disconnect()
								end
							end)
						end

						arg[k] = nil
					end
				end
			end

			local function fn37(arg, ...)
				local value = select("#", ...)
				local tbl26 = { ... }

				task.spawn(function()
					pcall(arg, table.unpack(tbl26, 1, value))
				end)
			end

			local function fn38(seconds, arg, ...)
				local value = select("#", ...)
				local tbl26 = { ... }

				task.delay(seconds, function()
					pcall(arg, table.unpack(tbl26, 1, value))
				end)
			end

			local function fn39(key, key2)
				pcall(function()
					if Beta and type(Beta.notify) == "function" then
						Beta:notify({
							title = tostring(key or "Effects"),
							content = tostring(key2 or ""),
							duration = 3,
							notify_type = "normal",
						})
					end
				end)
			end

			local function fn40()
				if flag18 then
					return nil
				end

				if v9 then
					return v9
				end

				if flag17 then
					while true do
						task.wait()
						local flag20 = not flag17
						if flag17 then
							continue
						end

						if flag20 then
							break
						end
					end

					return v9
				end

				if not (os.clock() - n12 < 10) then
					flag17 = true

					local ok3, result3 = pcall(function()
						local response = game:HttpGet("https://raw.githubusercontent.com/Xyraniz/Roblox/refs/heads/main/Scripts/Utilities/Dmvs-Effects.luau")
						local chunk = loadstring(response)
						if type(chunk) ~= "function" then
							return nil
						end
						return chunk()
					end)

					flag17 = false

					if ok3 and type(result3) == "table" then
						for k, value in pairs(result3) do
							if type(k) == "string" and type(value) == "function" then
								v9 = result3
								break
							end
						end
					end

					if not v9 then
						n12 = os.clock()
					end

					return v9
				end

				return nil
			end

			local function fn41(selected)
				if flag18 then
					return nil
				end

				if tbl25.Enabled then
					local request = tbl25.Request
					if tbl25.SourceTemplates[selected] then
						return tbl25.SourceTemplates[selected]
					end
					local v10 = fn40()

					if v10 then
						if tbl25.Enabled then
							if request ~= tbl25.Request then
								return nil
							end
							local v11 = v10[selected]
							if type(v11) ~= "function" then
								return nil
							end

							if tbl25.PendingTemplates[selected] then
								while true do
									task.wait()
									local v12 = tbl25.PendingTemplates[selected]
									local flag20 = not v12

									if v12 then
										if tbl25.Enabled then
											continue
										end
										break
									end

									if flag20 then
										break
									end
								end

								return tbl25.SourceTemplates[selected]
							end

							tbl25.PendingTemplates[selected] = true
							local ok3, result3 = pcall(v11)
							tbl25.PendingTemplates[selected] = nil

							if ok3 then
								if typeof(result3) == "Instance" then
									if result3:IsA("BasePart") or result3:IsA("Model") or result3:IsA("Folder") then
										tbl25.SourceTemplates[selected] = result3
										return result3
									end
									result3:Destroy()
									return nil
								end

								if typeof(result3) == "Instance" then
									result3:Destroy()
									return nil
								end
							end

							return nil
						end

						return nil
					end

					return nil
				end

				return nil
			end

			local function fn42()
				local packages = ReplicatedStorage:FindFirstChild("Packages")

				if packages then
					local networking = packages:FindFirstChild("Networking")

					if networking then
						local reCombatKilled = networking:FindFirstChild("RE/Combat/Killed")
						if reCombatKilled and reCombatKilled:IsA("RemoteEvent") then
							return reCombatKilled
						end
					end
				end

				return nil
			end

			local function fn43(player, arg)
				local humanoidRootPart

				if arg then
					humanoidRootPart = arg:FindFirstChild("HumanoidRootPart")
					if humanoidRootPart then
						return humanoidRootPart
					end
				elseif player then
					arg = player.Character

					if arg then
						humanoidRootPart = arg:FindFirstChild("HumanoidRootPart")
						if humanoidRootPart then
							return humanoidRootPart
						end
					end
				end

				return nil
			end

			local function fn44(player, arg, time)
				if arg and arg:IsA("BasePart") then
					local v10 = tbl25.RecentPositions[player]

					if v10 then
						v10.CFrame = arg.CFrame
						v10.Time = time
						return
					end

					tbl25.RecentPositions[player] = { CFrame = arg.CFrame, Time = time }
				end
			end

			local function fn45(player)
				local v10 = tbl25.TrackedPlayers[player]

				if v10 then
					fn36(v10.CharacterConnections)
					fn36(v10.PlayerConnections)
					fn36(v10.DeathConnections)
					tbl25.TrackedPlayers[player] = nil
					tbl25.RecentPositions[player] = nil
				end
			end

			local function fn46(player)
				if player ~= localPlayer then
					if tbl25.TrackedPlayers[player] then
						return
					end

					if tbl25.Enabled then
						local player3 = {
							Character = nil,
							Part = nil,
							Humanoid = nil,
							DeathConnections = {},
							CharacterConnections = {},
							PlayerConnections = {},
						}

						tbl25.TrackedPlayers[player] = player3

						local function fn47(character)
							fn36(player3.CharacterConnections)
							fn36(player3.DeathConnections)
							player3.Character = character
							player3.Part = fn43(player, character)
							player3.Humanoid = nil
							if not character then
								return
							end

							local function fn48()
								if player3.Character ~= character then
									return
								end
								fn44(player, fn43(player, character) or player3.Part, os.clock())
							end

							local function fn49(humanoid)
								if player3.Humanoid ~= humanoid then
									fn36(player3.DeathConnections)
									player3.Humanoid = humanoid

									if humanoid then
										player3.DeathConnections[1] = humanoid.Died:Connect(fn48)

										player3.DeathConnections[2] = humanoid.HealthChanged:Connect(function(health)
											if not (health <= 0) then
												return
											end
											fn48()
										end)

										return
									end

									return
								end
							end

							fn49(character:FindFirstChildOfClass("Humanoid"))

							if player3.Part then
								fn48()
							end

							player3.CharacterConnections[1] = character.ChildAdded:Connect(function(child)
								if child:IsA("Humanoid") then
									fn49(child)
									return
								end

								if child.Name ~= "HumanoidRootPart" then
									return
								end
								player3.Part = child
								fn48()
							end)

							player3.CharacterConnections[2] = character.ChildRemoved:Connect(function(child)
								if child ~= player3.Part then
									if child ~= player3.Humanoid then
										return
									end
									fn49(nil)
									return
								end

								fn44(player, child, os.clock())
								player3.Part = fn43(player, character)
							end)
						end

						player3.PlayerConnections[1] = player.CharacterAdded:Connect(fn47)

						player3.PlayerConnections[2] = player.CharacterRemoving:Connect(function(character)
							if player3.Character ~= character then
								return
							end
							fn44(player, fn43(player, character) or player3.Part, os.clock())
							fn47(nil)
						end)

						if player.Character then
							fn47(player.Character)
						end
					end
				end
			end

			local function fn47(arg)
				local v10 = fn43(arg)
				if v10 and v10:IsA("BasePart") then
					return v10.CFrame
				end
				local v11 = tbl25.RecentPositions[arg]
				if v11 and os.clock() - v11.Time <= 3 then
					return v11.CFrame
				end
				return nil
			end

			local color2 = Color3.fromRGB(53, 124, 133)

			local function fn48(player)
				if tbl25.Enabled then
					if tbl25.Selected ~= "Frostbite" then
						return
					end

					if player then
						local character = player.Character

						if character and character ~= localPlayer.Character then
							for _, descendant in ipairs(character:GetDescendants()) do
								if descendant:IsA("BasePart") then
									local cFrame = descendant.CFrame

									pcall(function()
										descendant.Anchored = true
										descendant.CanCollide = false
										descendant.CFrame = cFrame

										if descendant.Name ~= "HumanoidRootPart" then
											descendant.Color = color2
											descendant.Material = Enum.Material.Ice
											return
										end
									end)
								end
							end
						end
					end
				end
			end

			local function fn49(arg)
				if tbl25.Enabled then
					local selected = tbl25.Selected
					local v10 = fn41(selected)
					if not v10 then
						return
					end

					local ok3, result3 = pcall(function()
						return v10:Clone()
					end)

					if ok3 and result3 then
						local model = Instance.new("Model")
						model.Name = "DMVS_" .. tostring(selected) .. "_Local"
						result3.Parent = model
						local attribute = result3:GetAttribute("DMVS_EffectOrigin")

						if typeof(attribute) ~= "CFrame" then
							attribute = CFrame.new()

							if result3:IsA("BasePart") then
								attribute = result3.CFrame
							elseif result3:IsA("Model") then
								attribute = result3:GetPivot()
							end
						end

						local descendants = model:GetDescendants()
						local tbl26 = {}

						for _, descendant in ipairs(descendants) do
							if descendant:IsA("LuaSourceContainer") then
								pcall(function()
									descendant:Destroy()
								end)
							elseif descendant:IsA("BasePart") then
								tbl26[#tbl26 + 1] = descendant
							end
						end

						if #tbl26 ~= 0 then
							for _, item in ipairs(tbl26) do
								item.Anchored = true
								item.CanCollide = false
								item.CanTouch = false
								item.CanQuery = false
								item.Massless = true
								item.CFrame = arg * attribute:ToObjectSpace(item.CFrame)
							end

							if tbl25.Enabled then
								model.Parent = Workspace
								tbl25.Spawned[model] = true

								for _, descendant in ipairs(model:GetDescendants()) do
									if descendant:IsA("ParticleEmitter") then
										pcall(function()
											descendant.Enabled = false
											local attribute2 = descendant:GetAttribute("EmitCount")

											if typeof(attribute2) ~= "number" then
												attribute2 = 10
											end

											descendant:Emit(math.ceil(attribute2))
										end)
									elseif descendant:IsA("Sound") and descendant.SoundId ~= "" then
										pcall(function()
											descendant:Play()
										end)
									end
								end

								Debris:AddItem(model, 8)

								fn38(8, function()
									tbl25.Spawned[model] = nil
								end)

								return
							end

							model:Destroy()
							return
						end

						model:Destroy()
					end
				end
			end

			local function fn50()
				if tbl25.Enabled then
					if connection2 then
						return
					end

					if flag19 then
						return
					end
					count += 1
					local v10 = count
					flag19 = true

					fn37(function()
						while v10 == count and tbl25.Enabled do
							local v11 = fn42()

							if v11 then
								if v10 == count then
									connection2 = v11.OnClientEvent:Connect(function(arg, arg2)
										if arg ~= localPlayer then
											return
										end

										if typeof(arg2) ~= "Instance" then
											return
										end

										if arg2:IsA("Player") and tbl25.Enabled then
											local v12 = fn47(arg2)

											if tbl25.Selected == "Frostbite" then
												fn48(arg2)
											end

											if v12 then
												pcall(fn49, v12)
											end
										end
									end)
								end

								break
							end

							task.wait(1)
						end

						if v10 ~= count then
							return
						end
						flag19 = false
					end)

					return
				end

				count += 1
				flag19 = false

				if connection2 then
					connection2:Disconnect()
					connection2 = nil
				end
			end

			local function fn51()
				fn36(tbl25.PositionConnections)

				for k in pairs(tbl25.TrackedPlayers) do
					fn45(k)
				end

				for k in pairs(tbl25.Spawned) do
					pcall(function()
						k:Destroy()
					end)

					tbl25.Spawned[k] = nil
				end

				table.clear(tbl25.RecentPositions)
			end

			local function fn52(arg)
				local enabled = arg == true

				if tbl25.Enabled ~= enabled then
					tbl25.Enabled = enabled
					tbl25.Request = tbl25.Request + 1
					local request = tbl25.Request
					fn51()
					fn50()

					if enabled then
						fn37(function()
							if tbl25.Enabled and request == tbl25.Request then
								fn41(tbl25.Selected)
							end
						end)

						tbl25.PositionConnections[1] = Players.PlayerAdded:Connect(fn46)
						tbl25.PositionConnections[2] = Players.PlayerRemoving:Connect(fn45)

						for _, player in ipairs(Players:GetPlayers()) do
							fn46(player)
						end
					end
				end
			end

			effectsTab:Section({ Title = "Death Effects" })

			effectsTab:Toggle({
				Title = "Death Effects (Visuals)",
				Desc = "RE/Combat/Killed",
				Value = false,
				Callback = function(enabled)
					fn52(enabled == true)
				end,
			})

			effectsTab:Dropdown({
				Title = "Effect",
				Values = {
					"SpiritOverload",
					"BunnyBoys",
					"Freeze",
					"SakuraEffect",
					"Frostbite",
					"BlackholeEffect",
					"BloodmoonEffect",
					"BlueNature",
					"ClanFlagEffect",
					"DragonBlossom",
					"DusekkarEffect",
					"GhostHauntEffect",
					"Ghosted",
					"MarigoldEffect",
					"PrismbloomEffect",
					"SoulveilEffect",
					"SpookyNightEffect",
					"SweetDemiseEffect",
					"YellowFire",
				},
				Value = "SpiritOverload",
				Callback = function(selected)
					if type(selected) == "string" then
						if selected == "" then
							return
						end
						tbl25.Selected = selected

						if tbl25.Enabled then
							fn37(fn41, selected)
						end
					end
				end,
			})

			effectsTab:Button({
				Title = "Reload Effects Module",
				Callback = function()
					v9 = nil
					n12 = -math.huge

					for k, sourceTemplate in pairs(tbl25.SourceTemplates) do
						pcall(function()
							if sourceTemplate then
								sourceTemplate:Destroy()
							end
						end)

						tbl25.SourceTemplates[k] = nil
					end

					fn37(function()
						if fn40() then
							fn39("Effects", "Module loaded")
							return
						end
						fn39("Effects", "Failed to load")
					end)
				end,
			})

			effectsTab:Button({
				Title = "Preview on my HRP",
				Callback = function()
					local character = localPlayer.Character

					if character then
						local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

						if humanoidRootPart then
							local enabled = tbl25.Enabled

							if not enabled then
								tbl25.Enabled = true
								tbl25.Request = tbl25.Request + 1
							end

							pcall(fn49, humanoidRootPart.CFrame)
							if enabled then
								return
							end
							tbl25.Enabled = false
							return
						end
					end

					fn39("Effects", "No HRP")
				end,
			})

			fn37(fn40)
		end
	end)
end)

task.spawn(function()
	pcall(function()
		if autoFarmTab then
			local flag17 = false
			local n12 = 40
			local connection2

			local function fn36()
				flag17 = false

				if connection2 then
					pcall(function()
						connection2:Disconnect()
					end)

					connection2 = nil
				end

				local character = localPlayer.Character
				local humanoidRootPart

				if character then
					local humanoid = character:FindFirstChildOfClass("Humanoid")
					humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

					if humanoid then
						pcall(function()
							humanoid.PlatformStand = false
						end)
					end
				else
					humanoidRootPart = character
				end

				if humanoidRootPart then
					pcall(function()
						humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
						humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
					end)
				end
			end

			local function fn37()
				if connection2 then
					return
				end
				local character = localPlayer.Character
				if not character then
					return
				end
				local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if not humanoidRootPart or not humanoid then
					return
				end

				if not (humanoid.Health <= 0) then
					local position = humanoidRootPart.Position
					humanoid.PlatformStand = true

					connection2 = RunService.RenderStepped:Connect(function(deltaTime)
						if fn() then
							if flag17 and character.Parent and humanoidRootPart.Parent and character == localPlayer.Character and not (humanoid.Health <= 0) then
								local currentCamera = Workspace.CurrentCamera

								if currentCamera then
									local lookVector = currentCamera.CFrame.LookVector
									local moveDirection = humanoid.MoveDirection
									local n13 = 0

									if moveDirection.Magnitude > 0 then
										local vector4 = Vector3.new(lookVector.X, 0, lookVector.Z)

										if vector4.Magnitude > 0.001 then
											local v9 = moveDirection:Dot(vector4.Unit)

											if not (v9 > 0.5) then
												if v9 < -0.5 then
													n13 = -lookVector.Y * moveDirection.Magnitude
												end
											else
												n13 = lookVector.Y * moveDirection.Magnitude
											end
										end
									end

									position += (moveDirection * n12 + Vector3.new(0, n13 * n12, 0)) * (deltaTime or 0.016)
									humanoidRootPart.CFrame = CFrame.new(position, position + lookVector)
									humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
									return
								end

								return
							end

							pcall(function()
								humanoid.PlatformStand = false
							end)

							if connection2 then
								connection2:Disconnect()
								connection2 = nil
							end
						end
					end)

					return
				end
			end

			task.spawn(function()
				while fn() do
					task.wait(0.5)

					if flag17 and not connection2 then
						task.wait(2.5)

						if flag17 and not connection2 and fn() then
							local character = localPlayer.Character

							if character then
								local humanoid = character:FindFirstChildOfClass("Humanoid")
								local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

								if humanoid and humanoidRootPart and humanoid.Health > 0 and humanoidRootPart.Parent then
									pcall(fn37)
								end
							end
						end
					end
				end
			end)

			localPlayer.CharacterAdded:Connect(function()
				if connection2 then
					pcall(function()
						connection2:Disconnect()
					end)

					connection2 = nil
				end

				if flag17 then
					task.defer(function()
						task.wait(0.5)

						if flag17 and fn() then
							pcall(fn37)
						end
					end)
				end
			end)

			autoFarmTab:Section({ Title = "Player Fly" })

			autoFarmTab:Toggle({
				Title = "Noclip Fly",
				Flag = "NoclipFly",
				Value = false,
				Callback = function(enabled)
					if enabled ~= true then
						fn36()
						return
					end
					flag17 = true
					pcall(fn37)
				end,
			})

			autoFarmTab:Slider({
				Title = "Fly Speed",
				Value = { Min = 10, Max = 150, Default = 40 },
				Callback = function(value)
					n12 = tonumber(value) or 40
				end,
			})
		end
	end)
end)

task.spawn(function()
	pcall(function()
		if autoFarmTab then
			local player = {
				ConstraintsByWall = {},
				Character = nil,
				DescendantConnection = nil,
				HeartbeatConnection = nil,
				ElapsedTime = 0,
				Active = false,
			}

			local n12 = 0.08

			local tbl25 = {
				Vector3.zero,
				Vector3.new(2, 0, 0),
				Vector3.new(-2, 0, 0),
				Vector3.new(0, 0, 2),
				Vector3.new(0, 0, -2),
				Vector3.new(1.5, 0, 1.5),
				Vector3.new(-1.5, 0, 1.5),
				Vector3.new(1.5, 0, -1.5),
				Vector3.new(-1.5, 0, -1.5),
			}

			local overlapParams = OverlapParams.new()
			overlapParams.FilterType = Enum.RaycastFilterType.Exclude
			overlapParams.RespectCanCollide = true
			overlapParams.MaxParts = 0
			local raycastParams5 = RaycastParams.new()
			raycastParams5.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams5.RespectCanCollide = true
			local raycastParams6 = RaycastParams.new()
			raycastParams6.FilterType = Enum.RaycastFilterType.Include
			raycastParams6.RespectCanCollide = true

			local function fn36(k)
				local v9 = player.ConstraintsByWall[k]

				if v9 then
					for _, item in ipairs(v9) do
						pcall(function()
							item:Destroy()
						end)
					end

					player.ConstraintsByWall[k] = nil
				end
			end

			local function fn37()
				for k in pairs(player.ConstraintsByWall) do
					fn36(k)
				end
			end

			local function fn38(part1)
				if player.ConstraintsByWall[part1] then
					return
				end

				if player.Character then
					local tbl26 = {}

					for _, descendant in ipairs(player.Character:GetDescendants()) do
						if descendant:IsA("BasePart") and descendant.CanCollide then
							local noCollisionConstraint = Instance.new("NoCollisionConstraint")
							noCollisionConstraint.Part0 = descendant
							noCollisionConstraint.Part1 = part1
							noCollisionConstraint.Enabled = true
							noCollisionConstraint.Parent = descendant
							tbl26[#tbl26 + 1] = noCollisionConstraint
						end
					end

					if #tbl26 > 0 then
						player.ConstraintsByWall[part1] = tbl26
					end
				end
			end

			local function fn39(position)
				local tbl26 = {}

				for _, item in ipairs(tbl25) do
					local hit = Workspace:Raycast(position + item, Vector3.new(0, -5.5, 0), raycastParams5)

					if hit and hit.Normal.Y > 0.55 then
						tbl26[hit.Instance] = true
					end
				end

				return tbl26
			end

			local function fn40(arg, position)
				local v9 = arg.CFrame:PointToObjectSpace(position)
				local n13 = arg.Size * 0.5
				local z = n13.Z
				local vector4 = Vector3.new(math.clamp(v9.X, -n13.X, n13.X), math.clamp(v9.Y, -n13.Y, n13.Y), math.clamp(v9.Z, -n13.Z, z))
				local v10 = arg.CFrame:PointToWorldSpace(vector4)
				local vector5 = Vector3.new
				local n14 = v10.X - position.X
				local z2 = v10.Z
				local z3 = position.Z

				repeat
					local v11 = vector5(n14, 0, z2 - z3)
					local magnitude = v11.Magnitude

					if not (magnitude < 0.1) then
						if not (magnitude > 4.5) then
							raycastParams6.FilterDescendantsInstances = { arg }

							for _, item in ipairs({ -1.2, 0, 1.2 }) do
								local hit = Workspace:Raycast(position + Vector3.new(0, item, 0), v11.Unit * (magnitude + 2), raycastParams6)
								if hit and math.abs(hit.Normal.Y) < 0.55 then
									return true
								end
							end

							return false
						end

						return false
					end

					z2 = player.ConstraintsByWall[arg]
					z3 = not not z
				until z3

				return z2 ~= nil
			end

			local function fn41(character)
				fn37()

				if player.DescendantConnection then
					player.DescendantConnection:Disconnect()
					player.DescendantConnection = nil
				end

				player.Character = character

				if character then
					overlapParams.FilterDescendantsInstances = { character }
					raycastParams5.FilterDescendantsInstances = { character }

					player.DescendantConnection = character.DescendantAdded:Connect(function(descendant)
						if player.Active and descendant:IsA("BasePart") and descendant.CanCollide then
							for k, value in pairs(player.ConstraintsByWall) do
								if k.Parent then
									local noCollisionConstraint = Instance.new("NoCollisionConstraint")
									noCollisionConstraint.Part0 = descendant
									noCollisionConstraint.Part1 = k
									noCollisionConstraint.Enabled = true
									noCollisionConstraint.Parent = descendant
									value[#value + 1] = noCollisionConstraint
								end
							end
						end
					end)
				end
			end

			local function fn42()
				player.Active = false

				if player.HeartbeatConnection then
					player.HeartbeatConnection:Disconnect()
					player.HeartbeatConnection = nil
				end

				if player.DescendantConnection then
					player.DescendantConnection:Disconnect()
					player.DescendantConnection = nil
				end

				fn37()
				player.Character = nil
			end

			local function fn43()
				if player.HeartbeatConnection then
					return
				end
				player.Active = true
				player.ElapsedTime = 0
				fn41(localPlayer.Character)

				player.HeartbeatConnection = RunService.Heartbeat:Connect(function(deltaTime)
					if not fn() then
						return
					end

					if not player.Active then
						return
					end
					player.ElapsedTime = player.ElapsedTime + deltaTime
					if player.ElapsedTime < n12 then
						return
					end
					player.ElapsedTime = 0

					if player.Character ~= localPlayer.Character then
						fn41(localPlayer.Character)
					end

					local character = player.Character

					if character then
						local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
						local humanoid = character:FindFirstChildOfClass("Humanoid")

						if humanoidRootPart then
							if humanoid then
								if not (humanoid.Health <= 0) then
									local position = humanoidRootPart.Position
									local v9 = fn39(position)
									local tbl26 = {}
									local partBoundsInBox = Workspace:GetPartBoundsInBox(humanoidRootPart.CFrame, Vector3.new(9, 7, 9), overlapParams)

									for _, item in ipairs(partBoundsInBox) do
										if item.CanCollide and not v9[item] then
											tbl26[item] = true

											if fn40(item, position) then
												fn38(item)
											end
										end
									end

									for k in pairs(player.ConstraintsByWall) do
										if k.Parent then
											if v9[k] then
												fn36(k)
											elseif tbl26[k] then
												if not fn40(k, position) then
													fn36(k)
												end
											else
												fn36(k)
											end
										else
											fn36(k)
										end
									end

									return
								end

								fn37()
								return
							end

							fn37()
							return
						end

						fn37()
					end
				end)
			end

			autoFarmTab:Toggle({
				Title = "Wall Noclip",
				Flag = "WallNoclip",
				Value = false,
				Callback = function(enabled)
					if enabled ~= true then
						fn42()
						return
					end
					fn43()
				end,
			})
		end
	end)
end)

task.spawn(function()
	pcall(function()
		if knifeTab then
			local str5 = "959d5e90-231d-4f6e-8861-050e2c22b938"
			local str6 = "bb15e94b-1af0-48fe-be2b-b2f9e007565a"

			pcall(function()
				for _, item in ipairs({ "Float_SilentKnife", "Float_DirectHit", "Float_AutoThrow" }) do
					local v9 = CoreGui:FindFirstChild(item)

					if v9 then
						v9:Destroy()
					end

					if gethui then
						local hui = gethui()

						if hui then
							local v10 = hui:FindFirstChild(item)

							if v10 then
								v10:Destroy()
							end
						end
					end
				end
			end)

			local uzSk = { on = false, tp = false, wall = false, cache = nil, t = 0, captured = nil, throwRemote = nil }
			v2.UZ_SK = uzSk

			if type(getgenv) == "function" then
				pcall(function()
					getgenv().UZ_SK = uzSk
				end)
			end

			local uzAt = { on = false, auto = false, autoT = 0, delay = 1.2, last = 0, busy = false, ultimo = 0 }
			v2.UZ_AT = uzAt

			if type(getgenv) == "function" then
				pcall(function()
					getgenv().UZ_AT = uzAt
				end)
			end

			local function isKnife(tool)
				if tool then
					if not (tool:IsA("Tool")) then
						return false
					end
				else
					return false
				end

				if tool:FindFirstChild("fire") then
					return false
				elseif tool:FindFirstChild("showBeam") then
					return false
				end

				return tool:FindFirstChild("Slash") ~= nil or tool:FindFirstChild("SlashStart") ~= nil
			end

			uzSk.isKnife = isKnife
			uzSk.esCuch = isKnife
			local captured
			local n12 = 0
			local raycastParams5 = RaycastParams.new()
			raycastParams5.FilterType = Enum.RaycastFilterType.Exclude

			local function fn36()
				if getgc then
					if debug then
						if debug.getconstants then
							if not (debug.getupvalues) then
								return
							end
						else
							return
						end
					else
						return
					end
				else
					return
				end

				pcall(function()
					local v9, v10 = ipairs, table.pack(getgc(true))

					for k, value in v9(table.unpack(v10, 1, v10.n)) do
						if type(value) == "function" and not (isexecutorclosure and isexecutorclosure(value)) then
							local ok3, result3 = pcall(debug.getconstants, value)

							if ok3 and type(result3) == "table" then
								local result4, flag17 = pairs, false

								for _, value2 in result4(result3) do
									if value2 == str6 then
										flag17 = true
										break
									end
								end

								if flag17 then
									k, result4 = pcall(debug.getupvalues, value)

									if k and type(result4) == "table" then
										local v11 = pairs

										for _, captured2 in v11(result4) do
											if typeof(captured2) == "Instance" then
												if captured2:IsA("RemoteEvent") then
													captured = captured2
													uzSk.captured = captured2
													return
												end
											end
										end
									end
								end
							end
						end
					end
				end)
			end

			local function kill(arg)
				if object.estaEnLobby() then
					return
				end
				task.wait(0.1)
				if os.clock() - n12 < 0.25 then
					return
				end

				if not (arg and arg.Parent) then
					return
				end
				local playerFromCharacter = Players:GetPlayerFromCharacter(arg.Parent)
				local humanoid = arg.Parent:FindFirstChildOfClass("Humanoid")

				if playerFromCharacter and playerFromCharacter ~= localPlayer then
					if humanoid then
						if not (humanoid.Health > 0) then
							return
						end
					else
						return
					end
				else
					return
				end

				if not (captured and captured.Parent) then
					if uzSk.captured then
						if uzSk.captured.Parent then
							captured = uzSk.captured
						end
					end
				end

				if captured then
					if not (captured.Parent) then
						fn36()
					end
				else
					fn36()
				end

				if not (captured and captured.Parent) then
					pcall(function()
						local Net = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Net"))
						captured = Net:RemoteEvent("KnifeKill")
					end)
				end

				if not captured then
					return
				end
				n12 = os.clock()

				pcall(function()
					captured:FireServer(str6, playerFromCharacter, arg.Position)
				end)
			end

			uzSk.kill = kill
			uzSk.matar = kill

			local function fn37(arg, position, filterDescendantsInstances5)
				local n13 = position - arg
				if n13.Magnitude < 0.05 then
					return true
				end
				raycastParams5.FilterDescendantsInstances = filterDescendantsInstances5
				filterDescendantsInstances5 = Workspace:Raycast(arg, n13, raycastParams5)
				position = filterDescendantsInstances5 and filterDescendantsInstances5.Instance
				if not position then
					return true
				end
				n13 = position:FindFirstAncestorOfClass("Model")

				if n13 then
					if n13:FindFirstChildOfClass("Humanoid") then
						return true
					end
				end

				return position.Transparency >= 0.9 or position.CanCollide == false
			end

			local function getTarget(arg)
				if object.estaEnLobby() then
					return nil
				end
				local now = os.clock()

				if not (arg) then
					if now - uzSk.t < 0.05 then
						return uzSk.cache
					end
					uzSk.t = now
					uzSk.cache = nil
				end

				now = localPlayer.Character
				local humanoid, currentCamera, humanoidRootPart = now and (now:FindFirstChildOfClass("Humanoid")), Workspace.CurrentCamera, now and (now:FindFirstChild("HumanoidRootPart"))

				if humanoid then
					if humanoid.Health > 0 then
						if currentCamera then
							if not (humanoidRootPart) then
								return nil
							end
						else
							return nil
						end
					else
						return nil
					end
				else
					return nil
				end

				local tbl25, magnitude = { now }, ipairs

				for _, player in magnitude(Players:GetPlayers()) do
					if player.Character then
						tbl25[#tbl25 + 1] = player.Character
					end
				end

				local v9, v10, n13, v11 = ipairs, table.pack(Players:GetPlayers()), 1 / 0
				now, humanoid = 1 / 0

				for k, player in v9(table.unpack(v10, 1, v10.n)) do
					if player ~= localPlayer then
						if object.isEnemy(player) then
							k = player.Character

							if k then
								if k:FindFirstChildOfClass("ForceField") then else
									local humanoid2, upperTorso = k:FindFirstChildOfClass("Humanoid"), k:FindFirstChild("UpperTorso") or k:FindFirstChild("Torso") or k:FindFirstChild("HumanoidRootPart")

									if humanoid2 then
										if humanoid2.Health > 0 then
											if upperTorso then
												magnitude = (upperTorso.Position - humanoidRootPart.Position).Magnitude

												if magnitude < n13 then
													n13, v11 = magnitude, upperTorso
												else end

												if fn37(currentCamera.CFrame.Position, upperTorso.Position, tbl25) then
													if magnitude < now then
														now, humanoid = magnitude, upperTorso
													else end
												else
													if fn37(humanoidRootPart.Position + Vector3.new(0, 1.5, 0), upperTorso.Position, tbl25) then
														if magnitude < now then
															now, humanoid = magnitude, upperTorso
														else end
													else end
												end
											else end
										else end
									else end
								end
							else end
						else end
					else end
				end

				if arg then
					return humanoid or v11
				end

				if uzSk.wall then
					uzSk.cache = humanoid
				else
					uzSk.cache = humanoid or v11
				end

				return uzSk.cache
			end

			uzSk.getTarget = getTarget
			uzSk.pick = getTarget
			local flag17 = false
			local namecall

			local function knifeInstall()
				if flag17 then
					return
				end

				if type(getrawmetatable) ~= "function" then
					return
				elseif type(setreadonly) ~= "function" then
					return
				end

				if type(getnamecallmethod) ~= "function" then
					return
				elseif type(checkcaller) ~= "function" then
					return
				end

				local ok3, result3 = pcall(getrawmetatable, game)

				if ok3 then
					if not result3 then
						return
					end
				else
					return
				end

				namecall = result3.__namecall
				if type(namecall) ~= "function" then
					return
				end
				local flag18 = true

				pcall(function()
					flag18 = isreadonly(result3)
				end)

				pcall(setreadonly, result3, false)
				local flag19 = false

				ok3 = type(newcclosure) == "function" and newcclosure or function(arg)
					return arg
				end

				result3.__namecall = ok3(function(captured2, ...)
					if checkcaller() then
						local v9 = namecall
						return v9(captured2, ...)
					end

					if object.estaEnLobby() then
						local v9 = namecall
						return v9(captured2, ...)
					end
					local uzSk2 = v2.UZ_SK
					local uzAt2 = v2.UZ_AT

					if type(getgenv) == "function" then
						pcall(function()
							uzSk2 = getgenv().UZ_SK or uzSk2
							uzAt2 = getgenv().UZ_AT or uzAt2
						end)
					end

					local on = uzSk2 and (uzSk2.on or uzAt2 and uzAt2.auto)
					if not (on) then
						local v9 = namecall
						return v9(captured2, ...)
					end
					on = getnamecallmethod()

					if captured2 ~= Workspace then
						if on == "FireServer" then
							local v9 = table.pack(...)
							local flag20 = v9[1] == str5 and typeof(v9[2]) == "CFrame"

							if v9[1] == str6 then
								if typeof(captured2) == "Instance" then
									uzSk2.captured = captured2
								end
							end

							if flag20 then
								if typeof(captured2) == "Instance" then
									uzSk2.throwRemote = captured2
								end
							end

							if flag20 then
								if typeof(v9[3]) == "Vector3" then
									flag19 = true
									local ok4, result4 = pcall(uzSk2.getTarget or uzSk2.pick)
									flag19 = false
									local fireServer, parent = captured2.FireServer, ok4 and result4 and result4.Parent

									if parent then
										ok4 = result4.Parent:FindFirstChild("HumanoidRootPart")
										v9[2] = CFrame.new(ok4 and ok4.Position or result4.Position)
									end

									fireServer(captured2, table.unpack(v9, 1, v9.n))

									if parent then
										if uzSk2.tp then
											task.spawn(uzSk2.kill or uzSk2.matar, result4)
										end
									end

									return
								end
							end
						end
					elseif not (flag19) then
						if on == "FindPartOnRayWithIgnoreList" then
							local v9 = ...

							if typeof(v9) == "Ray" then
								if math.abs(v9.Direction.Magnitude - 1000) < 1 then
									local character = localPlayer.Character
									local tool = character and (character:FindFirstChildOfClass("Tool"))

									if tool then
										if (uzSk2.isKnife or uzSk2.esCuch)(tool) then
											flag19 = true
											local ok4, result4 = pcall(uzSk2.getTarget or uzSk2.pick)
											flag19 = false

											if ok4 then
												if result4 then
													if result4.Parent then
														local humanoidRootPart, v10 = result4.Parent:FindFirstChild("HumanoidRootPart") or result4, if result4.Transparency >= 1 then result4.Parent:FindFirstChild("UpperTorso") or result4.Parent:FindFirstChild("Torso") or result4.Parent:FindFirstChild("Head") or result4 else result4
														if v10.Transparency < 1 then
															return v10, humanoidRootPart.Position, Vector3.new(0, 1, 0), v10.Material
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end

					on = namecall
					return on(captured2, ...)
				end)

				pcall(setreadonly, result3, flag18)
				flag17 = true
			end

			v2.__KnifeInstall = knifeInstall

			if type(getgenv) == "function" then
				pcall(function()
					getgenv().__KnifeInstall = knifeInstall
				end)
			end

			local function fn38()
				if uzAt.busy then
					return
				elseif object.estaEnLobby() then
					return
				end

				local character = localPlayer.Character
				local humanoid, tool = character and (character:FindFirstChildOfClass("Humanoid")), character and (character:FindFirstChildOfClass("Tool"))

				if humanoid then
					if humanoid.Health > 0 then
						if tool then
							if not (isKnife(tool)) then
								return
							end
						else
							return
						end
					else
						return
					end
				else
					return
				end

				if not (firesignal) then
					return
				end
				tool = getTarget()

				if tool then
					if not (tool.Parent) then
						return
					end
				else
					return
				end

				uzAt.busy = true

				task.spawn(function()
					local currentCamera = Workspace.CurrentCamera
					local viewportSize, now = currentCamera and currentCamera.ViewportSize or Vector2.new(800, 400), os.clock()
					uzAt.auto = true
					uzAt.autoT = now

					task.delay(1.2, function()
						if uzAt.autoT == now then
							uzAt.auto = false
						end
					end)

					pcall(firesignal, UserInputService.TouchTapInWorld, Vector2.new(viewportSize.X * 0.5, viewportSize.Y * 0.5), false)
					task.wait(0.5)
					uzAt.busy = false
				end)
			end

			RunService.Heartbeat:Connect(function()
				if uzAt.on then
					if object.estaEnLobby() then
						return
					end
				else
					return
				end

				if os.clock() - uzAt.last < uzAt.delay then
					return
				end
				uzAt.last = os.clock()
				uzAt.ultimo = uzAt.last
				pcall(fn38)
			end)

			local v9
			local v10
			local v11

			local function fn39()
				uzSk.cache = nil
				uzSk.t = 0
			end

			local function fn40(key, arg)
				local on = arg == true

				if key == "Silent" then
					uzSk.on = on
					fn39()

					if on then
						knifeInstall()
					end

					if v9 and v9.setActive then
						pcall(v9.setActive, on)
					end
				elseif key ~= "Direct" then
					if key == "Auto" then
						uzAt.on = on
						uzAt.last = 0
						uzAt.ultimo = 0
						fn39()

						if on then
							knifeInstall()
						end

						if v11 and v11.setActive then
							pcall(v11.setActive, on)
						end
					end
				else
					uzSk.tp = on

					if v10 and v10.setActive then
						pcall(v10.setActive, on)
					end
				end
			end

			knifeTab:Section({ Title = "Knife" })

			knifeTab:Toggle({
				Title = "Silent Knife",
				Value = false,
				Callback = function(enabled)
					fn40("Silent", enabled)
				end,
			})

			knifeTab:Toggle({
				Title = "Direct Hit",
				Value = false,
				Callback = function(enabled)
					fn40("Direct", enabled)
				end,
			})

			knifeTab:Toggle({
				Title = "Wall Check",
				Value = false,
				Callback = function(enabled)
					uzSk.wall = enabled == true
					fn39()
				end,
			})

			knifeTab:Toggle({
				Title = "Auto Throw",
				Value = false,
				Callback = function(enabled)
					fn40("Auto", enabled)
				end,
			})

			knifeTab:Section({ Title = "Buttons" })

			if Beta.create_float_button then
				v9 = Beta:create_float_button({
					name = "Float_SilentKnife",
					title = "Silent Knife",
					icon = "crosshair",
					position = UDim2.new(1, -70, 0.55000001192092896, 0),
					default = false,
					callback = function(arg)
						fn40("Silent", arg)
					end,
				})

				v10 = Beta:create_float_button({
					name = "Float_DirectHit",
					title = "Direct Hit",
					icon = "target",
					position = UDim2.new(1, -70, 0.63999998569488525, 0),
					default = false,
					callback = function(arg)
						fn40("Direct", arg)
					end,
				})

				v11 = Beta:create_float_button({
					name = "Float_AutoThrow",
					title = "Auto Throw",
					icon = "sword",
					position = UDim2.new(1, -70, 0.73000001907348633, 0),
					default = false,
					callback = function(arg)
						fn40("Auto", arg)
					end,
				})

				if v9 then
					if v9.setVisible then
						pcall(v9.setVisible, false)
					elseif v9.setHidden then
						pcall(v9.setHidden, true)
					end
				end

				if v10 then
					if v10.setVisible then
						pcall(v10.setVisible, false)
					elseif v10.setHidden then
						pcall(v10.setHidden, true)
					end
				end

				if v11 then
					if v11.setVisible then
						pcall(v11.setVisible, false)
					elseif v11.setHidden then
						pcall(v11.setHidden, true)
					end
				end
			end

			local function fn41(arg, enabled)
				if arg then
					if arg.setVisible then
						pcall(arg.setVisible, enabled)
						return
					end

					if arg.setHidden then
						pcall(arg.setHidden, not enabled)
					end
				end
			end

			knifeTab:Toggle({
				Title = "Show Knife Buttons",
				Value = false,
				Callback = function(enabled)
					fn41(v9, enabled)
					fn41(v10, enabled)
					fn41(v11, enabled)
				end,
			})

			knifeTab:Toggle({
				Title = "Lock Knife Buttons",
				Value = false,
				Callback = function(enabled)
					for _, item in ipairs({ v9, v10, v11 }) do
						if item and item.setFixed then
							pcall(item.setFixed, enabled == true)
						end
					end
				end,
			})

			Beta.__config_items = Beta.__config_items or {}

			local function fn42(id, get, set)
				for _, configItem in ipairs(Beta.__config_items) do
					if configItem.id ~= id then
						continue
					end
					configItem.get = get
					configItem.set = set
					return 296066948
				end

				table.insert(Beta.__config_items, { id = id, get = get, set = set })
				return 296066948
			end

			local function fn43()
				return uzSk.on == true
			end

			fn42("Knife_SilentKnife", fn43, function(arg)
				fn40("Silent", arg == true)
			end)

			local function fn44()
				return uzSk.tp == true
			end

			fn42("Knife_DirectHit", fn44, function(arg)
				fn40("Direct", arg == true)
			end)

			fn42("Knife_WallCheck", function()
				return uzSk.wall == true
			end, function(arg)
				uzSk.wall = arg == true
				fn39()
			end)

			local function fn45()
				return uzAt.on == true
			end

			local function fn46(arg)
				fn40("Auto", arg == true)
			end

			fn42("Knife_AutoThrow", fn45, fn46)
		end
	end)
end)
