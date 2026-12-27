--[[
	Larping v1.2 — Cliente universal para Roblox inspirado en LarpClient
	====================================================================
	Interfaz estilo Larp Client (glass oscuro + acento violeta): barra
	lateral con iconos, buscador, tarjetas en dos columnas con favoritos,
	switches, sliders, dropdowns, colores, keybinds y config.
	La ventana se puede arrastrar desde la barra superior, el logo gira y
	el cursor es una estrella de seis puntas (Magen David) giratoria y
	permanente.

	Atajos:
	  • RightShift  abre / cierra el menú.
	  • Cada módulo tiene su propio keybind (se asigna desde los ajustes
	    de la tarjeta; pulsa el botón de tecla y presiona la tecla deseada).

	Módulos incluidos:
	  Combate:    Hitbox Expander, Aura, Aim Assist, Auto Clicker.
	  Movimiento: Fly, Speed, Infinite Jump, Noclip, Bunny Hop, Air Stuck,
	              Spin, Jump Effects.
	  Visuals:    Fullbright, Chams, Tracers, Nametags, ESP, Crosshair,
	              Camera FOV, Partículas ambientales, Lluvia, Sky Effects.
	  Jugador:    Trail, Halo, Mascota, Cuernos.
	  Extras:     Watermark (HUD), Anti AFK.
	  Config:     Guardar / cargar / restablecer + Rejoin, Server Hop y
	              copiar Job ID.

	Sin keysystem. Todo es del lado del cliente y funciona en cualquier
	juego (los módulos de combate solo afectan a jugadores de tu cliente).
]]

-- ============================================================
-- SERVICIOS
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

-- Si Larping ya estaba cargado, lo descargamos antes de volver a inyectarlo.
if type(getgenv) == "function" then
	local previous = getgenv().Larping
	if type(previous) == "table" and type(previous.unload) == "function" then
		pcall(previous.unload)
	end
end

local VERSION = "1.2"
local CONFIG_PATH = "Larping/config.json"
local CONFIG_FOLDER = "Larping"

-- ============================================================
-- COLORES Y PALETA
-- ============================================================
local ACCENT = Color3.fromRGB(168, 85, 247)
local ACCENT_DARK = Color3.fromRGB(88, 40, 150)
local DANGER = Color3.fromRGB(239, 68, 68)
local SUCCESS = Color3.fromRGB(34, 197, 94)

local COLOR = {
	bg = Color3.fromRGB(8, 9, 14),
	window = Color3.fromRGB(13, 14, 21),
	sidebar = Color3.fromRGB(10, 11, 17),
	card = Color3.fromRGB(20, 21, 31),
	cardHover = Color3.fromRGB(27, 29, 42),
	panel = Color3.fromRGB(14, 15, 23),
	field = Color3.fromRGB(24, 26, 38),
	tab = Color3.fromRGB(27, 29, 42),
	text = Color3.fromRGB(244, 245, 250),
	textSoft = Color3.fromRGB(206, 210, 228),
	textMuted = Color3.fromRGB(132, 138, 160),
	textDim = Color3.fromRGB(88, 93, 114),
}

local BORDER_WHITE = Color3.fromRGB(255, 255, 255)

local COLOR_PALETTE = {
	{ name = "Violeta", color = Color3.fromRGB(168, 85, 247) },
	{ name = "Rosa", color = Color3.fromRGB(236, 72, 153) },
	{ name = "Cian", color = Color3.fromRGB(34, 211, 238) },
	{ name = "Verde", color = Color3.fromRGB(34, 197, 94) },
	{ name = "Amarillo", color = Color3.fromRGB(250, 204, 21) },
	{ name = "Rojo", color = Color3.fromRGB(239, 68, 68) },
	{ name = "Naranja", color = Color3.fromRGB(249, 115, 22) },
	{ name = "Blanco", color = Color3.fromRGB(255, 255, 255) },
	{ name = "Azul", color = Color3.fromRGB(59, 130, 246) },
}

-- ============================================================
-- UTILIDADES GENERALES
-- ============================================================
local function new(className, props, children)
	local inst = Instance.new(className)
	local parent = nil
	if props then
		for key, value in pairs(props) do
			if key == "Parent" then
				parent = value
			else
				inst[key] = value
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			if child then
				child.Parent = inst
			end
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function tween(inst, props, duration, style, direction)
	local info = TweenInfo.new(
		duration or 0.15,
		style or Enum.EasingStyle.Quad,
		direction or Enum.EasingDirection.Out
	)
	local tw = TweenService:Create(inst, info, props)
	tw:Play()
	return tw
end

local function clampNumber(value, minValue, maxValue)
	if value < minValue then
		return minValue
	elseif value > maxValue then
		return maxValue
	end
	return value
end

local function roundTo(value, step)
	if not step or step <= 0 then
		return value
	end
	return math.floor(value / step + 0.5) * step
end

local function formatNumber(value)
	local n = tonumber(value) or 0
	if math.abs(n) >= 1000 then
		return tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^%s+", "")
	end
	if n % 1 == 0 then
		return tostring(math.floor(n))
	end
	return string.format("%.1f", n)
end

local function safeCall(fn, ...)
	local ok, a, b = pcall(fn, ...)
	if ok then
		return a, b
	end
	return nil
end

local function hasFunction(name)
	return type((getfenv())[name]) == "function"
end

local executorName = "Desconocido"
do
	local ok, name = pcall(function()
		if type(identifyexecutor) == "function" then
			return identifyexecutor()
		end
		return nil
	end)
	if ok and type(name) == "string" and name ~= "" then
		executorName = name
	end
end

local hasWriteFile = type(writefile) == "function" and type(readfile) == "function"
local hasFolderApi = type(isfolder) == "function" and type(makefolder) == "function"
local hasClipboard = type(setclipboard) == "function"
local hasHttpGet = type(game.HttpGet) == "function"

-- ============================================================
-- AYUDAS DE PERSONAJE Y JUGADORES
-- ============================================================
local function getCharacter()
	return LocalPlayer.Character
end

local function getHumanoid(char)
	char = char or getCharacter()
	if not char then
		return nil
	end
	return char:FindFirstChildOfClass("Humanoid")
end

local function getRoot(char)
	char = char or getCharacter()
	if not char then
		return nil
	end
	return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
end

local function getCamera()
	return workspace.CurrentCamera
end

local function isTeamMate(player)
	if player == LocalPlayer then
		return true
	end
	local myTeam = LocalPlayer.Team
	return myTeam ~= nil and player.Team == myTeam
end

-- Devuelve los jugadores objetivo (vivos, con HumanoidRootPart).
local function getTargets(teamCheck)
	local list = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local char = plr.Character
			if char then
				local hum = char:FindFirstChildOfClass("Humanoid")
				local root = char:FindFirstChild("HumanoidRootPart")
				if hum and hum.Health > 0 and root and (not teamCheck or not isTeamMate(plr)) then
					table.insert(list, {
						player = plr,
						char = char,
						hum = hum,
						root = root,
					})
				end
			end
		end
	end
	return list
end

-- ============================================================
-- MARCO DE MÓDULOS
-- ============================================================
local Modules = {}
local ModuleByName = {}
local CATEGORY_ORDER = { "Combate", "Movimiento", "Visuals", "Jugador", "Extras" }
local CATEGORY_INFO = {
	Combate = { title = "Combate", desc = "Ataques, hitboxes y asistencia de puntería" },
	Movimiento = { title = "Movimiento", desc = "Vuelo, velocidad y control del personaje" },
	Visuals = { title = "Visuals", desc = "Lo que ves: jugadores, cámara, cielo y pantalla" },
	Jugador = { title = "Jugador", desc = "Cosméticos del lado del cliente para tu personaje" },
	Extras = { title = "Extras", desc = "Utilidades generales para cualquier juego" },
}
local Categories = {}
for _, catName in ipairs(CATEGORY_ORDER) do
	Categories[catName] = {
		name = catName,
		title = CATEGORY_INFO[catName].title,
		desc = CATEGORY_INFO[catName].desc,
		modules = {},
	}
end

-- Módulos marcados como favoritos (se guardan en la config)
local Favorites = {}

-- Se asignan más abajo, cuando existe la interfaz.
local UI_ON_TOGGLE = nil
local UI_REFRESH_CARD = nil
local NOTIFY = nil
local SCHEDULE_SAVE = nil

local function settingById(m, id)
	for _, s in ipairs(m.settings or {}) do
		if s.id == id then
			return s
		end
	end
	return nil
end

local function normalizeSettingValue(s, value)
	if s.type == "slider" then
		local n = tonumber(value)
		if not n then
			n = s.default or s.min or 0
		end
		n = clampNumber(n, s.min or 0, s.max or 100)
		n = roundTo(n, s.step or 1)
		return clampNumber(n, s.min or 0, s.max or 100)
	elseif s.type == "toggle" then
		return value == true
	elseif s.type == "dropdown" or s.type == "color" then
		local n = tonumber(value) or 1
		n = math.floor(n)
		local count = s.type == "color" and #COLOR_PALETTE or #(s.options or {})
		if count < 1 then
			count = 1
		end
		return clampNumber(n, 1, count)
	else
		return value
	end
end

local function colorOf(m, id)
	local idx = math.floor(tonumber(m.values[id]) or 1)
	local entry = COLOR_PALETTE[idx] or COLOR_PALETTE[1]
	return entry.color, entry.name
end

local function optionOf(m, id)
	local s = settingById(m, id)
	if not s or not s.options then
		return "", 1
	end
	local idx = math.floor(tonumber(m.values[id]) or 1)
	idx = clampNumber(idx, 1, #s.options)
	return s.options[idx], idx
end

local function addModule(def)
	local m = def
	m.name = def.name
	m.category = def.category or "Extras"
	m.desc = def.desc or ""
	m.settings = def.settings or {}
	m.values = {}
	m.enabled = false
	m.key = def.key or ""
	m.expanded = false
	m.conns = {}
	m.loopToken = 0

	for _, s in ipairs(m.settings) do
		if s.type ~= "button" then
			local default = s.default
			if default == nil then
				if s.type == "slider" then
					default = s.min or 0
				elseif s.type == "toggle" then
					default = false
				elseif s.type == "dropdown" or s.type == "color" then
					default = 1
				end
			end
			m.values[s.id] = normalizeSettingValue(s, default)
		end
	end

	table.insert(Modules, m)
	ModuleByName[m.name] = m
	local cat = Categories[m.category]
	if not cat then
		cat = { name = m.category, title = m.category, desc = "", modules = {} }
		Categories[m.category] = cat
		table.insert(CATEGORY_ORDER, m.category)
	end
	table.insert(cat.modules, m)
	return m
end

local function bind(m, signal, fn)
	local conn = signal:Connect(fn)
	table.insert(m.conns, conn)
	return conn
end

local function clearConns(m)
	for _, conn in ipairs(m.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(m.conns)
end

local function runLoop(m, interval, fn)
	local token = m.loopToken
	task.spawn(function()
		while m.enabled and m.loopToken == token do
			local ok, err = pcall(fn)
			if not ok then
				warn("[Larping] " .. tostring(m.name) .. ": " .. tostring(err))
			end
			if interval and interval > 0 then
				task.wait(interval)
			else
				RunService.Heartbeat:Wait()
			end
		end
	end)
end

-- Ejecuta fn(char) con el personaje actual y con cada reaparición.
local function eachCharacter(m, fn)
	local function apply(char)
		if not char or not m.enabled then
			return
		end
		local ok, err = pcall(fn, char)
		if not ok then
			warn("[Larping] " .. tostring(m.name) .. ": " .. tostring(err))
		end
	end
	bind(m, LocalPlayer.CharacterAdded, function(char)
		task.delay(0.25, function()
			if m.enabled then
				apply(char)
			end
		end)
	end)
	if LocalPlayer.Character then
		apply(LocalPlayer.Character)
	end
end

local function setEnabled(m, state, fromKeybind)
	state = state == true
	if m.enabled == state then
		return
	end
	if state then
		m.enabled = true
		m.loopToken = (m.loopToken or 0) + 1
		local ok, err = pcall(m.onEnable or function() end, m)
		if not ok then
			warn("[Larping] " .. tostring(m.name) .. " (activar): " .. tostring(err))
		end
	else
		m.enabled = false
		m.loopToken = (m.loopToken or 0) + 1
		local ok, err = pcall(m.onDisable or function() end, m)
		if not ok then
			warn("[Larping] " .. tostring(m.name) .. " (desactivar): " .. tostring(err))
		end
		clearConns(m)
	end
	if UI_REFRESH_CARD then
		pcall(UI_REFRESH_CARD, m)
	end
	if fromKeybind and NOTIFY then
		NOTIFY(m.name .. (state and " activado" or " desactivado"), state and ACCENT or COLOR.textMuted)
	end
	if SCHEDULE_SAVE then
		SCHEDULE_SAVE()
	end
end

-- Cambia el valor de un ajuste y avisa al módulo y a la interfaz.
local function setValue(m, id, value)
	local s = settingById(m, id)
	if not s or s.type == "button" then
		return
	end
	value = normalizeSettingValue(s, value)
	if m.values[id] == value then
		return
	end
	m.values[id] = value
	if m.enabled and m.onChange then
		local ok, err = pcall(m.onChange, m, id, value)
		if not ok then
			warn("[Larping] " .. tostring(m.name) .. " (ajuste " .. tostring(id) .. "): " .. tostring(err))
		end
	end
	if UI_REFRESH_CARD then
		pcall(UI_REFRESH_CARD, m, id)
	end
	if SCHEDULE_SAVE then
		SCHEDULE_SAVE()
	end
end

local function toggleModule(m)
	setEnabled(m, not m.enabled, false)
end

-- ============================================================
-- CONFIGURACIÓN (guardar / cargar / restablecer)
-- ============================================================
local saveToken = 0

local function buildConfigTable()
	local data = {
		version = VERSION,
		modules = {},
		favorites = {},
	}
	for _, m in ipairs(Modules) do
		local entry = {
			enabled = m.enabled,
			key = m.key or "",
			values = {},
		}
		for id, value in pairs(m.values) do
			entry.values[id] = value
		end
		data.modules[m.name] = entry
	end
	for _, m in ipairs(Modules) do
		if Favorites[m.name] then
			table.insert(data.favorites, m.name)
		end
	end
	return data
end

local function saveConfig(silent)
	if not hasWriteFile then
		if not silent and NOTIFY then
			NOTIFY("Tu executor no permite guardar archivos", DANGER)
		end
		return false
	end
	local ok, err = pcall(function()
		if hasFolderApi and not isfolder(CONFIG_FOLDER) then
			makefolder(CONFIG_FOLDER)
		end
		writefile(CONFIG_PATH, HttpService:JSONEncode(buildConfigTable()))
	end)
	if not ok then
		if not silent and NOTIFY then
			NOTIFY("No se pudo guardar la configuración", DANGER)
		end
		warn("[Larping] Guardar config: " .. tostring(err))
		return false
	end
	if not silent and NOTIFY then
		NOTIFY("Configuración guardada", SUCCESS)
	end
	return true
end

local function scheduleSave()
	if not hasWriteFile then
		return
	end
	saveToken = saveToken + 1
	local token = saveToken
	task.delay(1, function()
		if token == saveToken then
			saveConfig(true)
		end
	end)
end

local function applyConfigEntry(m, entry)
	if type(entry) ~= "table" then
		return
	end
	if type(entry.key) == "string" then
		m.key = entry.key
	end
	if type(entry.values) == "table" then
		for _, s in ipairs(m.settings) do
			if s.type ~= "button" and entry.values[s.id] ~= nil then
				m.values[s.id] = normalizeSettingValue(s, entry.values[s.id])
			end
		end
	end
	if entry.enabled == true then
		setEnabled(m, true, false)
	end
end

local function loadConfig(showMessage)
	local loaded = false
	if not hasWriteFile or type(readfile) ~= "function" then
		if showMessage and NOTIFY then
			NOTIFY("Tu executor no permite leer archivos", DANGER)
		end
		return false
	end
	local ok, raw = pcall(readfile, CONFIG_PATH)
	if not ok or type(raw) ~= "string" or raw == "" then
		if showMessage and NOTIFY then
			NOTIFY("No hay configuración guardada", COLOR.textMuted)
		end
		return false
	end
	local decoded = safeCall(function()
		return HttpService:JSONDecode(raw)
	end)
	if type(decoded) ~= "table" or type(decoded.modules) ~= "table" then
		if showMessage and NOTIFY then
			NOTIFY("La configuración está dañada", DANGER)
		end
		return false
	end

	-- Primero desactiva todo para aplicar el estado guardado desde cero.
	for _, m in ipairs(Modules) do
		if m.enabled then
			setEnabled(m, false, false)
		end
	end
	table.clear(Favorites)
	if type(decoded.favorites) == "table" then
		for _, name in ipairs(decoded.favorites) do
			if type(name) == "string" and ModuleByName[name] then
				Favorites[name] = true
			end
		end
	end
	for _, m in ipairs(Modules) do
		local entry = decoded.modules[m.name]
		if entry then
			applyConfigEntry(m, entry)
		end
	end
	loaded = true
	if showMessage and NOTIFY then
		NOTIFY("Configuración cargada", SUCCESS)
	end
	return loaded
end

local function resetAll()
	table.clear(Favorites)
	for _, m in ipairs(Modules) do
		if m.enabled then
			setEnabled(m, false, false)
		end
		clearConns(m)
		m.key = ""
		for _, s in ipairs(m.settings) do
			if s.type == "button" then
				-- sin valor
			elseif s.type == "slider" then
				m.values[s.id] = normalizeSettingValue(s, s.default ~= nil and s.default or s.min or 0)
			elseif s.type == "toggle" then
				m.values[s.id] = s.default == true
			elseif s.type == "dropdown" or s.type == "color" then
				m.values[s.id] = normalizeSettingValue(s, s.default or 1)
			end
		end
		if UI_REFRESH_CARD then
			pcall(UI_REFRESH_CARD, m)
		end
	end
	if UI_ON_TOGGLE then
		pcall(UI_ON_TOGGLE, nil)
	end
	if NOTIFY then
		NOTIFY("Todo restablecido", SUCCESS)
	end
	if SCHEDULE_SAVE then
		SCHEDULE_SAVE()
	end
end

-- ============================================================
-- ESTADO COMPARTIDO DE LA INTERFAZ
-- ============================================================
local guiOpen = false

-- ============================================================
-- MÓDULOS: COMBATE
-- ============================================================
do
	-- Hitbox Expander
	local m = addModule({
		name = "Hitbox Expander",
		category = "Combate",
		desc = "Agranda la hitbox de los demás jugadores para golpearlos más fácil",
		settings = {
			{ id = "size", type = "slider", label = "Tamaño", min = 2, max = 20, step = 0.5, default = 6, suffix = "x" },
			{ id = "transparency", type = "slider", label = "Transparencia", min = 0, max = 0.95, step = 0.05, default = 0.65 },
			{ id = "color", type = "color", label = "Color", default = 1 },
			{ id = "team", type = "toggle", label = "Ignorar compañeros de equipo", default = false },
		},
	})

	local function restorePart(part, orig)
		if not part then
			return
		end
		pcall(function()
			if part.Parent then
				part.Size = orig.size
				part.Transparency = orig.transparency
				part.Color = orig.color
				part.Material = orig.material
				part.CanCollide = orig.collide
			end
		end)
	end

	local function refreshHitboxes(hm)
		if not hm.enabled then
			return
		end
		local saves = hm.hitSaves or {}
		hm.hitSaves = saves
		local wanted = {}
		local size = hm.values.size
		local alpha = hm.values.transparency
		local color = colorOf(hm, "color")
		local boxSize = Vector3.new(size, size, size)

		for _, t in ipairs(getTargets(hm.values.team)) do
			local parts = { t.root }
			local torso = t.char:FindFirstChild("Torso")
			if torso then
				table.insert(parts, torso)
			end
			local upper = t.char:FindFirstChild("UpperTorso")
			if upper then
				table.insert(parts, upper)
			end
			local lower = t.char:FindFirstChild("LowerTorso")
			if lower then
				table.insert(parts, lower)
			end
			for _, part in ipairs(parts) do
				if part:IsA("BasePart") then
					wanted[part] = true
					if not saves[part] then
						saves[part] = {
							size = part.Size,
							transparency = part.Transparency,
							color = part.Color,
							material = part.Material,
							collide = part.CanCollide,
						}
					end
					if part.Size ~= boxSize then
						part.Size = boxSize
					end
					if part.Transparency ~= alpha then
						part.Transparency = alpha
					end
					if part.Color ~= color then
						part.Color = color
					end
					if part.Material ~= Enum.Material.Neon then
						part.Material = Enum.Material.Neon
					end
					if part.CanCollide then
						part.CanCollide = false
					end
				end
			end
		end

		for part, orig in pairs(saves) do
			if not wanted[part] then
				restorePart(part, orig)
				saves[part] = nil
			end
		end
	end

	function m:onEnable()
		m.hitSaves = {}
		refreshHitboxes(m)
		runLoop(m, 0.3, function()
			refreshHitboxes(m)
		end)
	end
	function m:onChange(id)
		if m.enabled and id then
			refreshHitboxes(m)
		end
	end
	function m:onDisable()
		if m.hitSaves then
			for part, orig in pairs(m.hitSaves) do
				restorePart(part, orig)
			end
		end
		m.hitSaves = nil
	end
end

do
	-- Aura (golpe automático al más cercano)
	local m = addModule({
		name = "Aura",
		category = "Combate",
		desc = "Activa tu herramienta automáticamente contra el jugador más cercano",
		settings = {
			{ id = "range", type = "slider", label = "Rango", min = 6, max = 60, step = 1, default = 20, suffix = " studs" },
			{ id = "cps", type = "slider", label = "CPS", min = 1, max = 20, step = 1, default = 8 },
			{ id = "team", type = "toggle", label = "Ignorar compañeros de equipo", default = false },
		},
	})

	function m:onEnable()
		m.nextHit = 0
		runLoop(m, 0.04, function()
			local char = getCharacter()
			local hum = getHumanoid(char)
			local root = getRoot(char)
			if not char or not hum or hum.Health <= 0 or not root then
				return
			end
			local tool = char:FindFirstChildOfClass("Tool")
			if not tool then
				return
			end
			local bestDist = m.values.range
			local hasTarget = false
			for _, t in ipairs(getTargets(m.values.team)) do
				local dist = (t.root.Position - root.Position).Magnitude
				if dist <= bestDist then
					bestDist = dist
					hasTarget = true
				end
			end
			if not hasTarget then
				return
			end
			local now = os.clock()
			if now >= (m.nextHit or 0) then
				m.nextHit = now + (1 / math.max(1, m.values.cps))
				pcall(function()
					tool:Activate()
				end)
			end
		end)
	end
	function m:onDisable()
		m.nextHit = 0
	end
end

do
	-- Auto Clicker
	local m = addModule({
		name = "Auto Clicker",
		category = "Combate",
		desc = "Activa tu herramienta equipada automáticamente (clic automático)",
		settings = {
			{ id = "cps", type = "slider", label = "CPS", min = 1, max = 20, step = 1, default = 8 },
		},
	})

	function m:onEnable()
		m.nextActivate = 0
		runLoop(m, 0.03, function()
			local char = getCharacter()
			local tool = char and char:FindFirstChildOfClass("Tool")
			if not tool then
				return
			end
			local now = os.clock()
			if now >= (m.nextActivate or 0) then
				m.nextActivate = now + (1 / math.max(1, m.values.cps))
				pcall(function()
					tool:Activate()
				end)
			end
		end)
	end
	function m:onDisable()
		m.nextActivate = 0
	end
end

do
	-- Aim Assist
	local m = addModule({
		name = "Aim Assist",
		category = "Combate",
		desc = "Suaviza la cámara hacia el jugador más cercano a tu mira",
		settings = {
			{ id = "range", type = "slider", label = "Rango", min = 25, max = 1000, step = 25, default = 350, suffix = " studs" },
			{ id = "fov", type = "slider", label = "Ángulo de asistencia", min = 5, max = 90, step = 1, default = 30, suffix = "°" },
			{ id = "smooth", type = "slider", label = "Suavidad", min = 1, max = 20, step = 0.5, default = 8 },
			{ id = "hold", type = "toggle", label = "Solo con clic derecho", default = true },
			{ id = "team", type = "toggle", label = "Ignorar compañeros de equipo", default = false },
		},
	})

	local function findAimTarget(hm)
		local cam = getCamera()
		if not cam then
			return nil
		end
		local camPos = cam.CFrame.Position
		local look = cam.CFrame.LookVector
		local bestPos = nil
		local bestAngle = math.rad(hm.values.fov * 0.5)
		for _, t in ipairs(getTargets(hm.values.team)) do
			local head = t.char:FindFirstChild("Head") or t.root
			local dir = head.Position - camPos
			local dist = dir.Magnitude
			if dist > 0.5 and dist <= hm.values.range then
				local angle = math.acos(clampNumber(look:Dot(dir / dist), -1, 1))
				if angle <= bestAngle then
					bestAngle = angle
					bestPos = head.Position
				end
			end
		end
		return bestPos, cam
	end

	function m:onEnable()
		bind(m, RunService.RenderStepped, function(dt)
			if not m.enabled or guiOpen then
				return
			end
			if m.values.hold and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
				return
			end
			local targetPos, cam = findAimTarget(m)
			if not targetPos or not cam then
				return
			end
			local alpha = 1 - math.exp(-m.values.smooth * dt * 1.2)
			cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, targetPos), alpha)
		end)
	end
end

-- ============================================================
-- MÓDULOS: MOVIMIENTO
-- ============================================================
do
	-- Fly
	local m = addModule({
		name = "Fly",
		category = "Movimiento",
		desc = "Vuela con W A S D, Espacio para subir y Ctrl para bajar",
		settings = {
			{ id = "speed", type = "slider", label = "Velocidad", min = 10, max = 500, step = 5, default = 80 },
			{ id = "face", type = "toggle", label = "Mirar hacia la cámara", default = true },
		},
	})

	local function destroyFly(hm)
		local st = hm.flyState
		if st then
			hm.flyState = nil
			if st.bv then
				pcall(function()
					st.bv:Destroy()
				end)
			end
			if st.hum then
				pcall(function()
					if st.hum.Parent then
						st.hum.PlatformStand = false
					end
				end)
			end
		end
	end

	local function attachFly(hm, char)
		destroyFly(hm)
		if not hm.enabled or not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then
			return
		end
		local bv = Instance.new("BodyVelocity")
		bv.Name = "LarpingFlyVelocity"
		bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
		bv.Velocity = Vector3.zero
		bv.Parent = root
		pcall(function()
			hum.PlatformStand = true
		end)
		hm.flyState = { bv = bv, hum = hum, root = root, char = char }
	end

	local function stepFly(hm)
		local char = getCharacter()
		local st = hm.flyState
		if not st or not st.root or not st.root.Parent or not st.hum or st.hum.Health <= 0 or st.char ~= char then
			if char then
				local now = os.clock()
				if now - (hm.lastAttachTry or 0) > 0.15 then
					hm.lastAttachTry = now
					attachFly(hm, char)
				end
			end
			return
		end
		local cam = getCamera()
		if not cam then
			return
		end
		if guiOpen then
			st.bv.Velocity = Vector3.zero
			return
		end
		local look = cam.CFrame.LookVector
		local right = cam.CFrame.RightVector
		local move = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			move = move + look
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			move = move - look
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			move = move + right
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			move = move - right
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			move = move + Vector3.yAxis
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
			move = move - Vector3.yAxis
		end
		if move.Magnitude > 0.01 then
			move = move.Unit * hm.values.speed
		else
			move = Vector3.zero
		end
		st.bv.Velocity = move
		if hm.values.face then
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude > 0.01 then
				st.root.CFrame = CFrame.lookAt(st.root.Position, st.root.Position + flat.Unit * 10)
			end
		end
	end

	function m:onEnable()
		m.flyState = nil
		m.lastAttachTry = 0
		eachCharacter(m, function(char)
			attachFly(m, char)
		end)
		bind(m, RunService.RenderStepped, function()
			if m.enabled then
				stepFly(m)
			end
		end)
	end
	function m:onDisable()
		destroyFly(m)
	end
end

do
	-- Speed (WalkSpeed)
	local m = addModule({
		name = "Speed",
		category = "Movimiento",
		desc = "Aumenta tu velocidad de caminar",
		settings = {
			{ id = "speed", type = "slider", label = "Velocidad", min = 16, max = 500, step = 2, default = 60 },
		},
	})

	local function applySpeed(hm, char)
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum.WalkSpeed = hm.values.speed
			end)
		end
	end

	function m:onEnable()
		local hum = getHumanoid()
		m.origSpeed = hum and hum.WalkSpeed or 16
		eachCharacter(m, function(char)
			applySpeed(m, char)
		end)
	end
	function m:onChange(id)
		if m.enabled and id == "speed" then
			applySpeed(m, getCharacter())
		end
	end
	function m:onDisable()
		local hum = getHumanoid()
		if hum then
			pcall(function()
				hum.WalkSpeed = m.origSpeed or 16
			end)
		end
		m.origSpeed = nil
	end
end

do
	-- Infinite Jump
	local m = addModule({
		name = "Infinite Jump",
		category = "Movimiento",
		desc = "Permite saltar sin parar en el aire",
		settings = {},
	})

	function m:onEnable()
		bind(m, UserInputService.JumpRequest, function()
			if not m.enabled then
				return
			end
			local hum = getHumanoid()
			if hum and hum.Health > 0 then
				pcall(function()
					hum:ChangeState(Enum.HumanoidStateType.Jumping)
				end)
			end
		end)
	end
end

do
	-- Noclip
	local m = addModule({
		name = "Noclip",
		category = "Movimiento",
		desc = "Atraviesa paredes y objetos sin colisionar",
		settings = {},
	})

	function m:onEnable()
		m.saved = {}
		runLoop(m, 0.03, function()
			local char = getCharacter()
			if not char then
				return
			end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					if m.saved[part] == nil then
						m.saved[part] = part.CanCollide
					end
					if part.CanCollide then
						part.CanCollide = false
					end
				end
			end
		end)
	end
	function m:onDisable()
		if m.saved then
			for part, collide in pairs(m.saved) do
				pcall(function()
					if part and part.Parent then
						part.CanCollide = collide
					end
				end)
			end
		end
		m.saved = nil
	end
end

do
	-- Bunny Hop
	local m = addModule({
		name = "Bunny Hop",
		category = "Movimiento",
		desc = "Salta automáticamente al tocar el suelo",
		settings = {
			{ id = "move", type = "toggle", label = "Solo al moverse", default = true },
		},
	})

	function m:onEnable()
		bind(m, RunService.Heartbeat, function()
			if not m.enabled or guiOpen then
				return
			end
			local hum = getHumanoid()
			if not hum or hum.Health <= 0 then
				return
			end
			if hum.FloorMaterial ~= Enum.Material.Air then
				if not m.values.move or hum.MoveDirection.Magnitude > 0.1 then
					hum.Jump = true
				end
			end
		end)
	end
end

do
	-- Air Stuck
	local m = addModule({
		name = "Air Stuck",
		category = "Movimiento",
		desc = "Congela tu personaje en el sitio (también en el aire)",
		settings = {},
	})

	local function anchorChar(hm, char)
		if not char then
			return
		end
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				if hm.saved[part] == nil then
					hm.saved[part] = part.Anchored
				end
				if not part.Anchored then
					part.Anchored = true
				end
			end
		end
	end

	function m:onEnable()
		m.saved = {}
		eachCharacter(m, function(char)
			anchorChar(m, char)
		end)
		runLoop(m, 0.25, function()
			anchorChar(m, getCharacter())
		end)
	end
	function m:onDisable()
		if m.saved then
			for part, anchored in pairs(m.saved) do
				pcall(function()
					if part and part.Parent then
						part.Anchored = anchored
					end
				end)
			end
		end
		m.saved = nil
	end
end

do
	-- Spin (gira el personaje)
	local m = addModule({
		name = "Spin",
		category = "Movimiento",
		desc = "Gira tu personaje a toda velocidad (estilo SpinBot)",
		settings = {
			{ id = "speed", type = "slider", label = "Velocidad", min = 90, max = 1440, step = 90, default = 540, suffix = "°/s" },
		},
	})

	function m:onEnable()
		m.angle = 0
		bind(m, RunService.RenderStepped, function(dt)
			if not m.enabled or guiOpen then
				return
			end
			local char = getCharacter()
			local hum = getHumanoid(char)
			local root = getRoot(char)
			if not hum or hum.Health <= 0 or not root then
				return
			end
			m.angle = (m.angle or 0) + dt * math.rad(m.values.speed)
			root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, m.angle, 0)
		end)
	end
	function m:onDisable()
		m.angle = 0
	end
end

do
	-- Jump Effects (partículas y anillo al saltar)
	local m = addModule({
		name = "Jump Effects",
		category = "Movimiento",
		desc = "Explosión de partículas y anillo al saltar o caer",
		settings = {
			{ id = "style", type = "dropdown", label = "Estilo", options = { "Anillo", "Chispas", "Fuego", "Estrellas", "Confeti" }, default = 1 },
			{ id = "color", type = "color", label = "Color", default = 1 },
			{ id = "power", type = "slider", label = "Cantidad", min = 10, max = 40, step = 2, default = 22 },
			{ id = "size", type = "slider", label = "Tamaño", min = 0.5, max = 2, step = 0.1, default = 1, suffix = "x" },
		},
	})

	local function spawnBurst(hm)
		local root = getRoot()
		if not root then
			return
		end
		local feet = root.Position - Vector3.new(0, 2.6, 0)
		local style = hm.values.style
		local power = hm.values.power or 22
		local scale = hm.values.size or 1
		local color = colorOf(hm, "color")

		local holder = Instance.new("Part")
		holder.Name = "LarpingJumpBurst"
		holder.Size = Vector3.new(1, 1, 1)
		holder.Transparency = 1
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.CanTouch = false
		holder.CastShadow = false
		holder.CFrame = CFrame.new(feet)
		holder.Parent = workspace

		if style == 1 then
			local disc = Instance.new("Part")
			disc.Name = "LarpingJumpRing"
			disc.Shape = Enum.PartType.Cylinder
			disc.Size = Vector3.new(0.12, 0.6, 0.6)
			disc.Material = Enum.Material.Neon
			disc.Color = color
			disc.Transparency = 0.1
			disc.Anchored = true
			disc.CanCollide = false
			disc.CanQuery = false
			disc.CanTouch = false
			disc.CastShadow = false
			disc.CFrame = CFrame.new(feet + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90))
			disc.Parent = workspace
			local endDiameter = 9 * scale
			tween(disc, {
				Size = Vector3.new(0.05, endDiameter, endDiameter),
				Transparency = 1,
			}, 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			task.delay(0.55, function()
				if disc and disc.Parent then
					disc:Destroy()
				end
			end)
		end

		local texture = "rbxasset://textures/particles/sparkles_main.dds"
		local colorSeq = nil
		local sizeMin, sizeMax = 0.12, 0.28
		local speedMin, speedMax = 14, 28
		local lifeMin, lifeMax = 0.35, 0.65
		local accel = Vector3.new(0, -22, 0)
		local light = 0.9
		local rotSpeed = 90
		if style == 1 then
			sizeMin, sizeMax = 0.1, 0.24
			speedMin, speedMax = 6, 14
			lifeMin, lifeMax = 0.3, 0.5
		elseif style == 3 then
			texture = "rbxasset://textures/particles/fire_main.dds"
			sizeMin, sizeMax = 0.3, 0.7
			speedMin, speedMax = 8, 20
			lifeMin, lifeMax = 0.35, 0.7
			accel = Vector3.new(0, 10, 0)
			light = 1
		elseif style == 4 then
			sizeMin, sizeMax = 0.15, 0.35
			speedMin, speedMax = 8, 18
			lifeMin, lifeMax = 0.6, 1.0
			accel = Vector3.new(0, -8, 0)
		elseif style == 5 then
			speedMin, speedMax = 15, 30
			lifeMin, lifeMax = 0.7, 1.2
			accel = Vector3.new(0, -28, 0)
			light = 0.5
			rotSpeed = 300
			colorSeq = {
				ColorSequenceKeypoint.new(0, ACCENT),
				ColorSequenceKeypoint.new(0.25, Color3.fromRGB(250, 204, 21)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(34, 211, 238)),
				ColorSequenceKeypoint.new(0.75, Color3.fromRGB(236, 72, 153)),
				ColorSequenceKeypoint.new(1, ACCENT),
			}
		end

		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "LarpingJumpParticles"
		emitter.Rate = 0
		emitter.Texture = texture
		if colorSeq then
			emitter.Color = ColorSequence.new(colorSeq)
		else
			emitter.Color = ColorSequence.new(color)
		end
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, sizeMin * scale),
			NumberSequenceKeypoint.new(1, sizeMax * scale),
		})
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.7, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Speed = NumberRange.new(speedMin * scale, speedMax * scale)
		emitter.Lifetime = NumberRange.new(lifeMin, lifeMax)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Acceleration = accel
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.RotSpeed = NumberRange.new(-rotSpeed, rotSpeed)
		emitter.LightEmission = light
		emitter.Parent = holder

		local emitCount = math.floor(power * 1.6)
		if style == 1 then
			emitCount = math.floor(power)
		end
		emitter:Emit(emitCount)

		task.delay(1.5, function()
			if holder and holder.Parent then
				holder:Destroy()
			end
		end)
	end

	function m:onEnable()
		m.wasGrounded = nil
		eachCharacter(m, function()
			m.wasGrounded = nil
		end)
		bind(m, RunService.Heartbeat, function()
			if not m.enabled or guiOpen then
				return
			end
			local hum = getHumanoid()
			if not hum or hum.Health <= 0 then
				m.wasGrounded = nil
				return
			end
			local grounded = hum.FloorMaterial ~= Enum.Material.Air
			if m.wasGrounded == nil then
				m.wasGrounded = grounded
			elseif grounded then
				m.wasGrounded = true
			elseif m.wasGrounded then
				m.wasGrounded = false
				spawnBurst(m)
			end
		end)
	end
	function m:onDisable()
		m.wasGrounded = nil
	end
end

-- ============================================================
-- PADRE DE INTERFAZ PARA OVERLAYS (gethui / CoreGui / PlayerGui)
-- ============================================================
local function getGuiParent()
	local ok, parent = pcall(function()
		if type(gethui) == "function" then
			return gethui()
		end
		return nil
	end)
	if ok and parent then
		return parent
	end
	local ok2, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok2 and core then
		return core
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local REFRESH_CURSOR = nil

-- ============================================================
-- MÓDULOS: VISUALS
-- ============================================================
do
	-- Fullbright
	local m = addModule({
		name = "Fullbright",
		category = "Visuals",
		desc = "Ilumina todo el mapa y quita las sombras",
		settings = {
			{ id = "brightness", type = "slider", label = "Brillo", min = 1, max = 5, step = 0.25, default = 3 },
		},
	})

	local function applyFullbright(hm)
		if hm.orig then
			Lighting.Brightness = hm.values.brightness
		end
		Lighting.Ambient = Color3.fromRGB(255, 255, 255)
		Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		Lighting.ColorShift_Top = Color3.fromRGB(255, 255, 255)
		Lighting.ColorShift_Bottom = Color3.fromRGB(255, 255, 255)
		pcall(function()
			Lighting.EnvironmentDiffuseScale = 1
			Lighting.EnvironmentSpecularScale = 1
			Lighting.ExposureCompensation = 0.2
			Lighting.GlobalShadows = false
		end)
	end

	function m:onEnable()
		m.orig = {
			Brightness = Lighting.Brightness,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			ColorShift_Top = Lighting.ColorShift_Top,
			ColorShift_Bottom = Lighting.ColorShift_Bottom,
			ExposureCompensation = Lighting.ExposureCompensation,
			GlobalShadows = Lighting.GlobalShadows,
		}
		applyFullbright(m)
	end
	function m:onChange(id)
		if m.enabled and id == "brightness" then
			applyFullbright(m)
		end
	end
	function m:onDisable()
		local o = m.orig
		if not o then
			return
		end
		m.orig = nil
		pcall(function()
			Lighting.Brightness = o.Brightness
			Lighting.Ambient = o.Ambient
			Lighting.OutdoorAmbient = o.OutdoorAmbient
			Lighting.ColorShift_Top = o.ColorShift_Top
			Lighting.ColorShift_Bottom = o.ColorShift_Bottom
			Lighting.ExposureCompensation = o.ExposureCompensation
			Lighting.GlobalShadows = o.GlobalShadows
		end)
	end
end

do
	-- Chams (Highlight)
	local m = addModule({
		name = "Chams",
		category = "Visuals",
		desc = "Resalta a los jugadores con relleno y borde de luz personalizables",
		settings = {
			{ id = "color", type = "color", label = "Color de relleno", default = 1 },
			{ id = "outlineColor", type = "color", label = "Color del borde", default = 8 },
			{ id = "opacity", type = "slider", label = "Opacidad", min = 0.05, max = 1, step = 0.05, default = 0.5 },
			{ id = "outline", type = "toggle", label = "Borde", default = true },
			{ id = "outlineOpacity", type = "slider", label = "Opacidad del borde", min = 0.1, max = 1, step = 0.05, default = 0.9 },
			{ id = "pulse", type = "toggle", label = "Pulso de brillo", default = true },
			{ id = "top", type = "toggle", label = "Siempre visible", default = true },
			{ id = "team", type = "toggle", label = "Ignorar compañeros de equipo", default = false },
		},
	})

	local function styleCham(hm, hl)
		local opacity = hm.values.opacity or 0.5
		if hm.values.pulse then
			opacity = opacity * (0.82 + 0.18 * math.sin(os.clock() * 3.5))
		end
		hl.FillColor = colorOf(hm, "color")
		hl.OutlineColor = colorOf(hm, "outlineColor")
		hl.FillTransparency = clampNumber(1 - opacity, 0, 1)
		if hm.values.outline then
			hl.OutlineTransparency = clampNumber(1 - (hm.values.outlineOpacity or 0.9), 0, 1)
		else
			hl.OutlineTransparency = 1
		end
		hl.DepthMode = hm.values.top and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
	end

	local function refreshChams(hm)
		if not hm.enabled then
			return
		end
		if not hm.chams then
			hm.chams = {}
		end
		local wanted = {}
		for _, t in ipairs(getTargets(hm.values.team)) do
			local char = t.char
			wanted[char] = true
			local hl = hm.chams[char]
			if not hl or not hl.Parent then
				if hl then
					pcall(function()
						hl:Destroy()
					end)
				end
				hl = Instance.new("Highlight")
				hl.Name = "LarpingChams"
				hl.Adornee = char
				hl.Parent = char
				hm.chams[char] = hl
			end
			styleCham(hm, hl)
		end
		for char, hl in pairs(hm.chams) do
			if not wanted[char] then
				pcall(function()
					if hl and hl.Parent then
						hl:Destroy()
					end
				end)
				hm.chams[char] = nil
			end
		end
	end

	function m:onEnable()
		m.chams = {}
		refreshChams(m)
		runLoop(m, 0.05, function()
			refreshChams(m)
		end)
	end
	function m:onChange()
		if m.enabled then
			refreshChams(m)
		end
	end
	function m:onDisable()
		if m.chams then
			for _, hl in pairs(m.chams) do
				pcall(function()
					if hl and hl.Parent then
						hl:Destroy()
					end
				end)
			end
		end
		m.chams = nil
	end
end

do
	-- Tracers
	local m = addModule({
		name = "Tracers",
		category = "Visuals",
		desc = "Líneas con degradado, sombra y punto en la cabeza",
		settings = {
			{ id = "color", type = "color", label = "Color", default = 1 },
			{ id = "thickness", type = "slider", label = "Grosor", min = 1, max = 4, step = 0.5, default = 1.8 },
			{ id = "maxDist", type = "slider", label = "Distancia máxima", min = 100, max = 5000, step = 50, default = 1800, suffix = " studs" },
			{ id = "dot", type = "toggle", label = "Punto en la cabeza", default = true },
			{ id = "shadow", type = "toggle", label = "Sombra", default = true },
			{ id = "team", type = "toggle", label = "Ignorar compañeros de equipo", default = false },
		},
	})

	local function createTracerEntry(hm, player)
		local shadow = new("Frame", {
			Name = "TracerShadow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 2,
			Parent = hm.gui,
		}, {
			new("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.88),
					NumberSequenceKeypoint.new(0.6, 0.55),
					NumberSequenceKeypoint.new(1, 0.35),
				}),
			}),
		})
		local line = new("Frame", {
			Name = "TracerLine",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 3,
			Parent = hm.gui,
		}, {
			new("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.62),
					NumberSequenceKeypoint.new(0.55, 0.16),
					NumberSequenceKeypoint.new(1, 0),
				}),
			}),
		})
		local dotShadow = new("Frame", {
			Name = "TracerDotShadow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 4,
			Parent = hm.gui,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local dot = new("Frame", {
			Name = "TracerDot",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 5,
			Parent = hm.gui,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
			new("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.3, Thickness = 1 }),
		})
		return {
			shadow = shadow,
			line = line,
			dotShadow = dotShadow,
			dot = dot,
		}
	end

	local function destroyTracers(hm)
		if hm.entries then
			for _, entry in pairs(hm.entries) do
				pcall(function()
					if entry.shadow then
						entry.shadow:Destroy()
					end
					if entry.line then
						entry.line:Destroy()
					end
					if entry.dotShadow then
						entry.dotShadow:Destroy()
					end
					if entry.dot then
						entry.dot:Destroy()
					end
				end)
			end
		end
		hm.entries = nil
		if hm.gui then
			pcall(function()
				hm.gui:Destroy()
			end)
			hm.gui = nil
		end
	end

	local function hideEntries(hm)
		if hm.entries then
			for _, entry in pairs(hm.entries) do
				entry.shadow.Visible = false
				entry.line.Visible = false
				entry.dotShadow.Visible = false
				entry.dot.Visible = false
			end
		end
	end

	function m:onEnable()
		m.entries = {}
		m.gui = new("ScreenGui", {
			Name = "LarpingTracers",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 999998,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Parent = getGuiParent(),
		})
		bind(m, RunService.RenderStepped, function()
			if not m.enabled or not m.gui then
				return
			end
			if guiOpen then
				hideEntries(m)
				return
			end
			local cam = getCamera()
			if not cam then
				return
			end
			local viewport = cam.ViewportSize
			local originX = viewport.X * 0.5
			local originY = viewport.Y
			local color = colorOf(m, "color")
			local thick = m.values.thickness or 1.8
			local dotSize = 4 + thick * 1.6
			local showShadow = m.values.shadow == true
			local showDot = m.values.dot == true
			local wanted = {}

			for _, t in ipairs(getTargets(m.values.team)) do
				local head = t.char:FindFirstChild("Head") or t.root
				local headPos = head.Position
				local dist = (headPos - cam.CFrame.Position).Magnitude
				local pos, onScreen = cam:WorldToViewportPoint(headPos)
				local visible = onScreen and pos.Z > 0 and dist <= m.values.maxDist
					and pos.X >= 0 and pos.X <= viewport.X and pos.Y >= 0 and pos.Y <= viewport.Y
				local player = t.player
				local entry = m.entries[player]
				if visible then
					wanted[player] = true
					if not entry or not entry.line or not entry.line.Parent then
						entry = createTracerEntry(m, player)
						m.entries[player] = entry
					end
					local dx = pos.X - originX
					local dy = pos.Y - originY
					local length = math.sqrt(dx * dx + dy * dy)
					local midX = (originX + pos.X) * 0.5
					local midY = (originY + pos.Y) * 0.5
					local angle = math.deg(math.atan2(dy, dx))

					entry.line.Visible = true
					entry.line.BackgroundColor3 = color
					entry.line.Size = UDim2.fromOffset(length, thick)
					entry.line.Position = UDim2.fromOffset(midX, midY)
					entry.line.Rotation = angle

					entry.shadow.Visible = showShadow
					if showShadow then
						entry.shadow.Size = UDim2.fromOffset(length, thick + 2.4)
						entry.shadow.Position = UDim2.fromOffset(midX, midY)
						entry.shadow.Rotation = angle
					end

					entry.dot.Visible = showDot
					entry.dotShadow.Visible = showDot and showShadow
					if showDot then
						entry.dot.Size = UDim2.fromOffset(dotSize, dotSize)
						entry.dot.Position = UDim2.fromOffset(pos.X, pos.Y)
						entry.dot.BackgroundColor3 = color
						entry.dotShadow.Size = UDim2.fromOffset(dotSize + 2.5, dotSize + 2.5)
						entry.dotShadow.Position = UDim2.fromOffset(pos.X, pos.Y)
					end
				elseif entry then
					entry.line.Visible = false
					entry.shadow.Visible = false
					entry.dot.Visible = false
					entry.dotShadow.Visible = false
				end
			end

			for player, entry in pairs(m.entries) do
				if not wanted[player] then
					pcall(function()
						if entry.shadow then
							entry.shadow:Destroy()
						end
						if entry.line then
							entry.line:Destroy()
						end
						if entry.dotShadow then
							entry.dotShadow:Destroy()
						end
						if entry.dot then
							entry.dot:Destroy()
						end
					end)
					m.entries[player] = nil
				end
			end
		end)
	end
	function m:onDisable()
		destroyTracers(m)
	end
end

do
	-- Nametags
	local m = addModule({
		name = "Nametags",
		category = "Visuals",
		desc = "Tarjetas profesionales con nombre, distancia y barra de vida",
		settings = {
			{ id = "color", type = "color", label = "Color de acento", default = 1 },
			{ id = "maxDist", type = "slider", label = "Distancia máxima", min = 100, max = 3000, step = 50, default = 1000, suffix = " studs" },
			{ id = "health", type = "toggle", label = "Barra de vida", default = true },
			{ id = "distance", type = "toggle", label = "Distancia", default = true },
			{ id = "team", type = "toggle", label = "Ignorar compañeros de equipo", default = false },
		},
	})

	local function clearNametags(hm)
		if hm.tags then
			for _, entry in pairs(hm.tags) do
				pcall(function()
					if entry.billboard then
						entry.billboard:Destroy()
					end
				end)
			end
		end
		hm.tags = nil
	end

	local function createTagEntry(hm, target)
		local head = target.char:FindFirstChild("Head") or target.root
		local billboard = new("BillboardGui", {
			Name = "LarpingTag",
			Adornee = head,
			AlwaysOnTop = true,
			Size = UDim2.fromOffset(214, 56),
			StudsOffset = Vector3.new(0, 2.35, 0),
			MaxDistance = hm.values.maxDist or 1000,
			Parent = head,
		})
		local card = new("Frame", {
			Name = "Card",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.fromOffset(196, 40),
			BackgroundColor3 = Color3.fromRGB(9, 10, 16),
			BackgroundTransparency = 0.22,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = billboard,
		}, {
			new("UICorner", { CornerRadius = UDim.new(0, 9) }),
			new("UIStroke", { Color = ACCENT, Transparency = 0.55, Thickness = 1 }),
		})
		local stroke = card:FindFirstChildOfClass("UIStroke")
		local accent = new("Frame", {
			Name = "Accent",
			Position = UDim2.fromOffset(7, 7),
			Size = UDim2.fromOffset(3, 26),
			BackgroundColor3 = ACCENT,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = card,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local nameLabel = new("TextLabel", {
			Name = "Name",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(17, 5),
			Size = UDim2.new(1, -78, 0, 16),
			Font = Enum.Font.GothamSemibold,
			Text = target.player.DisplayName,
			TextColor3 = Color3.fromRGB(245, 246, 252),
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
			Parent = card,
		})
		local distLabel = new("TextLabel", {
			Name = "Distance",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 7),
			Size = UDim2.fromOffset(52, 14),
			Font = Enum.Font.Gotham,
			Text = "",
			TextColor3 = Color3.fromRGB(190, 195, 215),
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 3,
			Parent = card,
		})
		local healthBg = new("Frame", {
			Name = "HealthBg",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.86,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(17, 26),
			Size = UDim2.new(1, -27, 0, 5),
			ZIndex = 3,
			Parent = card,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local healthFill = new("Frame", {
			Name = "HealthFill",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(34, 197, 94),
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = healthBg,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		return {
			billboard = billboard,
			card = card,
			stroke = stroke,
			accent = accent,
			nameLabel = nameLabel,
			distLabel = distLabel,
			healthBg = healthBg,
			healthFill = healthFill,
		}
	end

	local function refreshNametags(hm)
		if not hm.enabled then
			return
		end
		if not hm.tags then
			hm.tags = {}
		end
		if guiOpen then
			for _, entry in pairs(hm.tags) do
				if entry.billboard then
					entry.billboard.Enabled = false
				end
			end
			return
		end
		local wanted = {}
		local cam = getCamera()
		local camPos = cam and cam.CFrame.Position or Vector3.zero
		local accentColor = colorOf(hm, "color")
		local maxDist = hm.values.maxDist or 1000

		for _, t in ipairs(getTargets(hm.values.team)) do
			local char = t.char
			local head = char:FindFirstChild("Head") or t.root
			local entry = hm.tags[char]
			if not entry or not entry.billboard or not entry.billboard.Parent then
				entry = createTagEntry(hm, t)
				hm.tags[char] = entry
			end
			wanted[char] = true
			entry.billboard.Enabled = true
			entry.billboard.MaxDistance = maxDist
			if entry.billboard.Adornee ~= head then
				entry.billboard.Adornee = head
				entry.billboard.Parent = head
			end
			entry.stroke.Color = accentColor
			entry.accent.BackgroundColor3 = accentColor
			entry.nameLabel.Text = t.player.DisplayName
			local dist = math.floor((t.root.Position - camPos).Magnitude + 0.5)
			entry.distLabel.Visible = hm.values.distance == true
			entry.distLabel.Text = tostring(dist) .. "m"
			entry.healthBg.Visible = hm.values.health == true
			if hm.values.health then
				local ratio = clampNumber(t.hum.Health / math.max(1, t.hum.MaxHealth), 0, 1)
				entry.healthFill.Size = UDim2.fromScale(ratio, 1)
				entry.healthFill.BackgroundColor3 = Color3.fromHSV(ratio * 0.33, 0.78, 0.95)
			end
		end

		for char, entry in pairs(hm.tags) do
			if not wanted[char] then
				pcall(function()
					if entry.billboard then
						entry.billboard:Destroy()
					end
				end)
				hm.tags[char] = nil
			end
		end
	end

	function m:onEnable()
		m.tags = {}
		refreshNametags(m)
		runLoop(m, 0.2, function()
			refreshNametags(m)
		end)
	end
	function m:onChange()
		if m.enabled then
			refreshNametags(m)
		end
	end
	function m:onDisable()
		clearNametags(m)
	end
end

do
	-- ESP 2D
	local m = addModule({
		name = "ESP",
		category = "Visuals",
		desc = "Cajas 2D con esquinas, barra de vida, nombre y distancia por jugador",
		settings = {
			{ id = "color", type = "color", label = "Color", default = 1 },
			{ id = "box", type = "toggle", label = "Caja", default = true },
			{ id = "corners", type = "toggle", label = "Esquinas", default = true },
			{ id = "health", type = "toggle", label = "Barra de vida", default = true },
			{ id = "name", type = "toggle", label = "Nombre", default = true },
			{ id = "distance", type = "toggle", label = "Distancia", default = true },
			{ id = "team", type = "toggle", label = "Ignorar compañeros de equipo", default = false },
			{ id = "maxDist", type = "slider", label = "Distancia máxima", min = 100, max = 5000, step = 50, default = 1500, suffix = " studs" },
		},
	})

	local function createEspEntry(hm, player)
		local container = new("Frame", {
			Name = "Esp_" .. player.Name,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(0, 0),
			Visible = false,
			ZIndex = 2,
			Parent = hm.gui,
		})
		local box = new("Frame", {
			Name = "Box",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = container,
		}, {
			new("UIStroke", { Color = ACCENT, Transparency = 0.55, Thickness = 1.2 }),
		})
		local boxStroke = box:FindFirstChildOfClass("UIStroke")
		local corners = {}
		for i = 1, 8 do
			corners[i] = new("Frame", {
				Name = "Corner" .. tostring(i),
				BackgroundColor3 = ACCENT,
				BorderSizePixel = 0,
				ZIndex = 4,
				Parent = container,
			})
		end
		local healthBg = new("Frame", {
			Name = "HealthBg",
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = container,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local healthFill = new("Frame", {
			Name = "HealthFill",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(34, 197, 94),
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = healthBg,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local nameLabel = new("TextLabel", {
			Name = "Name",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0, -4),
			Size = UDim2.fromOffset(190, 15),
			Font = Enum.Font.GothamSemibold,
			Text = "",
			TextColor3 = Color3.fromRGB(245, 246, 252),
			TextSize = 11,
			TextStrokeTransparency = 0.45,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 5,
			Parent = container,
		})
		local distLabel = new("TextLabel", {
			Name = "Distance",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, 3),
			Size = UDim2.fromOffset(96, 13),
			Font = Enum.Font.Gotham,
			Text = "",
			TextColor3 = ACCENT,
			TextSize = 9,
			TextStrokeTransparency = 0.4,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
			Parent = container,
		})
		return {
			container = container,
			box = box,
			boxStroke = boxStroke,
			corners = corners,
			healthBg = healthBg,
			healthFill = healthFill,
			nameLabel = nameLabel,
			distLabel = distLabel,
		}
	end

	local function destroyEspEntry(entry)
		pcall(function()
			if entry.container and entry.container.Parent then
				entry.container:Destroy()
			end
		end)
	end

	local function setCorner(bar, x, y, w, h, color, alpha)
		bar.Position = UDim2.fromOffset(x, y)
		bar.Size = UDim2.fromOffset(w, h)
		bar.BackgroundColor3 = color
		bar.BackgroundTransparency = clampNumber(1 - alpha, 0, 1)
	end

	local function refreshEsp(hm)
		if not hm.enabled or not hm.gui then
			return
		end
		if not hm.entries then
			hm.entries = {}
		end
		if guiOpen then
			for _, entry in pairs(hm.entries) do
				entry.container.Visible = false
			end
			return
		end
		local cam = getCamera()
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local color = colorOf(hm, "color")
		local maxDist = hm.values.maxDist or 1500
		local wanted = {}

		for _, t in ipairs(getTargets(hm.values.team)) do
			local root = t.root
			local dist = (root.Position - cam.CFrame.Position).Magnitude
			local entry = hm.entries[t.player]
			local visible = false
			local fade = clampNumber((maxDist - dist) / math.max(1, maxDist * 0.3), 0, 1)
			if dist <= maxDist and fade > 0.03 then
				local topScreen = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 2.9, 0))
				local bottomScreen = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2.9, 0))
				if topScreen.Z > 0 and bottomScreen.Z > 0 then
					local height = math.abs(bottomScreen.Y - topScreen.Y)
					if height >= 10 then
						local width = height * 0.52
						local centerX = (topScreen.X + bottomScreen.X) * 0.5
						local topY = math.min(topScreen.Y, bottomScreen.Y)
						local leftX = centerX - width * 0.5
						local bottomY = topY + height
						if leftX + width >= 0 and leftX <= vp.X and bottomY >= 0 and topY <= vp.Y then
							visible = true
							if not entry or not entry.container or not entry.container.Parent then
								entry = createEspEntry(hm, t.player)
								hm.entries[t.player] = entry
							end
							wanted[t.player] = true
							local alpha = fade
							local container = entry.container
							container.Visible = true
							container.Position = UDim2.fromOffset(leftX, topY)
							container.Size = UDim2.fromOffset(width, height)

							entry.box.Visible = hm.values.box == true
							if hm.values.box then
								entry.boxStroke.Color = color
								entry.boxStroke.Transparency = clampNumber(1 - 0.5 * alpha, 0, 1)
							end

							local showCorners = hm.values.corners == true
							local cornerLen = math.min(11, math.max(4, width * 0.28))
							local thick = 1.8
							for i = 1, 8 do
								entry.corners[i].Visible = showCorners
							end
							if showCorners then
								local c = entry.corners
								setCorner(c[1], 0, 0, cornerLen, thick, color, alpha)
								setCorner(c[2], width - cornerLen, 0, cornerLen, thick, color, alpha)
								setCorner(c[3], 0, height - thick, cornerLen, thick, color, alpha)
								setCorner(c[4], width - cornerLen, height - thick, cornerLen, thick, color, alpha)
								setCorner(c[5], 0, 0, thick, cornerLen, color, alpha)
								setCorner(c[6], width - thick, 0, thick, cornerLen, color, alpha)
								setCorner(c[7], 0, height - cornerLen, thick, cornerLen, color, alpha)
								setCorner(c[8], width - thick, height - cornerLen, thick, cornerLen, color, alpha)
							end

							local showHealth = hm.values.health == true
							entry.healthBg.Visible = showHealth
							if showHealth then
								entry.healthBg.Position = UDim2.fromOffset(-7, 0)
								entry.healthBg.Size = UDim2.fromOffset(4, height)
								entry.healthBg.BackgroundTransparency = clampNumber(1 - 0.6 * alpha, 0, 1)
								local ratio = clampNumber(t.hum.Health / math.max(1, t.hum.MaxHealth), 0, 1)
								entry.healthFill.Size = UDim2.fromScale(1, ratio)
								entry.healthFill.BackgroundColor3 = Color3.fromHSV(ratio * 0.33, 0.78, 0.95)
								entry.healthFill.BackgroundTransparency = clampNumber(1 - alpha, 0, 1)
							end

							entry.nameLabel.Visible = hm.values.name == true
							if hm.values.name then
								entry.nameLabel.Text = t.player.DisplayName
								entry.nameLabel.TextTransparency = clampNumber(1 - alpha, 0, 1)
							end

							entry.distLabel.Visible = hm.values.distance == true
							if hm.values.distance then
								entry.distLabel.Text = tostring(math.floor(dist + 0.5)) .. "m"
								entry.distLabel.TextColor3 = color
								entry.distLabel.TextTransparency = clampNumber(1 - alpha, 0, 1)
							end
						end
					end
				end
			end
			if not visible and entry and entry.container then
				entry.container.Visible = false
			end
		end

		for player, entry in pairs(hm.entries) do
			if not wanted[player] then
				destroyEspEntry(entry)
				hm.entries[player] = nil
			end
		end
	end

	function m:onEnable()
		m.entries = {}
		m.gui = new("ScreenGui", {
			Name = "LarpingESP",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 999994,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Parent = getGuiParent(),
		})
		refreshEsp(m)
		bind(m, RunService.RenderStepped, function()
			if m.enabled then
				refreshEsp(m)
			end
		end)
	end
	function m:onDisable()
		if m.entries then
			for _, entry in pairs(m.entries) do
				destroyEspEntry(entry)
			end
		end
		m.entries = nil
		if m.gui then
			pcall(function()
				m.gui:Destroy()
			end)
		end
		m.gui = nil
	end
end

do
	-- Custom Crosshair
	local m = addModule({
		name = "Crosshair",
		category = "Visuals",
		desc = "Mira personalizada en el centro de la pantalla",
		settings = {
			{ id = "style", type = "dropdown", label = "Estilo", options = { "Cruz", "Punto", "Círculo" }, default = 1 },
			{ id = "size", type = "slider", label = "Tamaño", min = 4, max = 24, step = 1, default = 9 },
			{ id = "color", type = "color", label = "Color", default = 1 },
		},
	})

	local function buildCrosshair(hm)
		if hm.gui then
			pcall(function()
				hm.gui:Destroy()
			end)
			hm.gui = nil
		end
		if not hm.enabled then
			return
		end
		local color = colorOf(hm, "color")
		local size = hm.values.size
		local style = hm.values.style
		local gui = new("ScreenGui", {
			Name = "LarpingCrosshair",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 999999,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Visible = not guiOpen,
			Parent = getGuiParent(),
		})
		local center = new("Frame", {
			Name = "Center",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			Parent = gui,
		})
		if style == 2 then
			local dotSize = math.max(4, math.floor(size * 0.45))
			new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(dotSize, dotSize),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Parent = center,
			}, {
				new("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
		elseif style == 3 then
			local ringSize = size * 2
			new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(ringSize, ringSize),
				BackgroundTransparency = 1,
				Parent = center,
			}, {
				new("UICorner", { CornerRadius = UDim.new(1, 0) }),
				new("UIStroke", { Color = color, Thickness = 2, Transparency = 0 }),
			})
			new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(3, 3),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Parent = center,
			}, {
				new("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
		else
			local gap = math.max(2, math.floor(size * 0.35))
			local thickness = 2
			local function bar(anchor, pos, barSize)
				new("Frame", {
					AnchorPoint = anchor,
					Position = pos,
					Size = barSize,
					BackgroundColor3 = color,
					BorderSizePixel = 0,
					Parent = center,
				})
			end
			bar(Vector2.new(0.5, 1), UDim2.fromOffset(0, -gap), UDim2.fromOffset(thickness, size))
			bar(Vector2.new(0.5, 0), UDim2.fromOffset(0, gap), UDim2.fromOffset(thickness, size))
			bar(Vector2.new(1, 0.5), UDim2.fromOffset(-gap, 0), UDim2.fromOffset(size, thickness))
			bar(Vector2.new(0, 0.5), UDim2.fromOffset(gap, 0), UDim2.fromOffset(size, thickness))
		end
		hm.gui = gui
	end

	function m:onEnable()
		buildCrosshair(m)
		if REFRESH_CURSOR then
			REFRESH_CURSOR()
		end
	end
	function m:onChange()
		if m.enabled then
			buildCrosshair(m)
		end
	end
	function m:onDisable()
		buildCrosshair(m)
		if REFRESH_CURSOR then
			REFRESH_CURSOR()
		end
	end
end

do
	-- Camera FOV
	local m = addModule({
		name = "Camera FOV",
		category = "Visuals",
		desc = "Cambia el campo de visión de la cámara",
		settings = {
			{ id = "fov", type = "slider", label = "FOV", min = 30, max = 120, step = 1, default = 70 },
		},
	})

	local function applyFov(hm)
		local cam = getCamera()
		if cam then
			pcall(function()
				cam.FieldOfView = hm.values.fov
			end)
		end
	end

	function m:onEnable()
		local cam = getCamera()
		m.origFov = cam and cam.FieldOfView or 70
		applyFov(m)
	end
	function m:onChange(id)
		if m.enabled and id == "fov" then
			applyFov(m)
		end
	end
	function m:onDisable()
		local cam = getCamera()
		if cam then
			pcall(function()
				cam.FieldOfView = m.origFov or 70
			end)
		end
		m.origFov = nil
	end
end

do
	-- Partículas ambientales
	local m = addModule({
		name = "Ambient Particles",
		category = "Visuals",
		desc = "Partículas ambientales alrededor de la cámara (nieve, brasas, estrellas...)",
		settings = {
			{ id = "style", type = "dropdown", label = "Estilo", options = { "Nieve", "Brasas", "Estrellas", "Pétalos", "Polvo" }, default = 1 },
			{ id = "rate", type = "slider", label = "Cantidad", min = 10, max = 120, step = 5, default = 40 },
		},
	})

	local PARTICLE_STYLES = {
		{ texture = "rbxasset://textures/particles/smoke_main.dds", color = Color3.fromRGB(255, 255, 255), speedMin = 6, speedMax = 14, sizeMin = 0.15, sizeMax = 0.45, lifeMin = 5, lifeMax = 9, dir = Enum.NormalId.Bottom, accel = Vector3.new(0, -2, 0), spin = 10 },
		{ texture = "rbxasset://textures/particles/fire_main.dds", color = Color3.fromRGB(255, 130, 45), speedMin = 8, speedMax = 20, sizeMin = 0.15, sizeMax = 0.4, lifeMin = 2, lifeMax = 4, dir = Enum.NormalId.Top, accel = Vector3.new(0, 4, 0), spin = 0 },
		{ texture = "rbxasset://textures/particles/sparkles_main.dds", color = Color3.fromRGB(190, 220, 255), speedMin = 1, speedMax = 4, sizeMin = 0.1, sizeMax = 0.35, lifeMin = 4, lifeMax = 8, dir = Enum.NormalId.Bottom, accel = Vector3.new(0, -0.5, 0), spin = 30 },
		{ texture = "rbxasset://textures/particles/smoke_main.dds", color = Color3.fromRGB(255, 150, 200), speedMin = 4, speedMax = 10, sizeMin = 0.2, sizeMax = 0.5, lifeMin = 5, lifeMax = 9, dir = Enum.NormalId.Bottom, accel = Vector3.new(1, -1.5, 0), spin = 40 },
		{ texture = "rbxasset://textures/particles/sparkles_main.dds", color = Color3.fromRGB(205, 205, 215), speedMin = 1, speedMax = 3, sizeMin = 0.05, sizeMax = 0.2, lifeMin = 5, lifeMax = 9, dir = Enum.NormalId.Bottom, accel = Vector3.new(0, -0.3, 0), spin = 10 },
	}

	local function clearAmbient(hm)
		if hm.part then
			pcall(function()
				hm.part:Destroy()
			end)
		end
		hm.part = nil
		hm.emitter = nil
	end

	local function buildAmbient(hm)
		clearAmbient(hm)
		if not hm.enabled then
			return
		end
		local camera = getCamera()
		local style = PARTICLE_STYLES[hm.values.style] or PARTICLE_STYLES[1]
		local part = Instance.new("Part")
		part.Name = "LarpingAmbientEmitter"
		part.Size = Vector3.new(1, 1, 1)
		part.Transparency = 1
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		if camera then
			part.CFrame = camera.CFrame + Vector3.new(0, 22, 0)
		else
			part.CFrame = CFrame.new(0, 60, 0)
		end
		part.Parent = workspace

		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "LarpingAmbient"
		emitter.Texture = style.texture
		emitter.Color = ColorSequence.new(style.color)
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, style.sizeMin),
			NumberSequenceKeypoint.new(1, style.sizeMax),
		})
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.7, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Lifetime = NumberRange.new(style.lifeMin, style.lifeMax)
		emitter.Rate = hm.values.rate
		emitter.Speed = NumberRange.new(style.speedMin, style.speedMax)
		emitter.SpreadAngle = Vector2.new(35, 35)
		emitter.EmissionDirection = style.dir
		emitter.Acceleration = style.accel
		emitter.Rotation = NumberRange.new(0, 360)
		if style.spin and style.spin > 0 then
			emitter.RotSpeed = NumberRange.new(-style.spin, style.spin)
		end
		emitter.LightEmission = 0.3
		emitter.Parent = part
		hm.part = part
		hm.emitter = emitter
	end

	function m:onEnable()
		buildAmbient(m)
		bind(m, RunService.RenderStepped, function()
			if not m.enabled then
				return
			end
			local camera = getCamera()
			if camera and m.part then
				m.part.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(0, 22, 0))
			end
		end)
	end
	function m:onChange()
		if m.enabled then
			buildAmbient(m)
		end
	end
	function m:onDisable()
		clearAmbient(m)
	end
end

do
	-- Sky Effects
	local m = addModule({
		name = "Sky Effects",
		category = "Visuals",
		desc = "Cambia el ambiente del mapa con cielos y niebla temáticos",
		settings = {
			{ id = "preset", type = "dropdown", label = "Ambiente", options = { "Noche", "Atardecer", "Amanecer", "Aurora", "Vaporwave", "Tormenta", "Infierno" }, default = 1 },
		},
	})

	local SKY_PRESETS = {
		{
			clock = 0, brightness = 1.2,
			ambient = Color3.fromRGB(25, 30, 55), outdoor = Color3.fromRGB(25, 30, 55),
			fogColor = Color3.fromRGB(8, 12, 28), fogStart = 0, fogEnd = 900,
			atmoDensity = 0.42, atmoOffset = 0, atmoColor = Color3.fromRGB(35, 55, 120),
			atmoDecay = Color3.fromRGB(35, 45, 90), atmoGlare = 0.2, atmoHaze = 2.4,
		},
		{
			clock = 18.3, brightness = 2.2,
			ambient = Color3.fromRGB(110, 70, 80), outdoor = Color3.fromRGB(150, 90, 70),
			fogColor = Color3.fromRGB(255, 150, 90), fogStart = 0, fogEnd = 1400,
			atmoDensity = 0.35, atmoOffset = 0.15, atmoColor = Color3.fromRGB(255, 140, 70),
			atmoDecay = Color3.fromRGB(120, 70, 120), atmoGlare = 0.8, atmoHaze = 2,
		},
		{
			clock = 6.2, brightness = 2.4,
			ambient = Color3.fromRGB(100, 95, 110), outdoor = Color3.fromRGB(170, 150, 140),
			fogColor = Color3.fromRGB(255, 200, 170), fogStart = 0, fogEnd = 1600,
			atmoDensity = 0.3, atmoOffset = 0.1, atmoColor = Color3.fromRGB(255, 200, 170),
			atmoDecay = Color3.fromRGB(90, 110, 180), atmoGlare = 0.6, atmoHaze = 1.8,
		},
		{
			clock = 23.5, brightness = 1.5,
			ambient = Color3.fromRGB(30, 60, 60), outdoor = Color3.fromRGB(30, 70, 60),
			fogColor = Color3.fromRGB(40, 200, 170), fogStart = 0, fogEnd = 1200,
			atmoDensity = 0.4, atmoOffset = 0.25, atmoColor = Color3.fromRGB(60, 255, 190),
			atmoDecay = Color3.fromRGB(40, 90, 190), atmoGlare = 0.5, atmoHaze = 2.2,
		},
		{
			clock = 17.5, brightness = 2,
			ambient = Color3.fromRGB(90, 50, 90), outdoor = Color3.fromRGB(120, 60, 110),
			fogColor = Color3.fromRGB(255, 110, 210), fogStart = 0, fogEnd = 1500,
			atmoDensity = 0.38, atmoOffset = 0.1, atmoColor = Color3.fromRGB(255, 110, 220),
			atmoDecay = Color3.fromRGB(90, 60, 220), atmoGlare = 0.9, atmoHaze = 2,
		},
		{
			clock = 14, brightness = 1.6,
			ambient = Color3.fromRGB(70, 80, 90), outdoor = Color3.fromRGB(80, 90, 100),
			fogColor = Color3.fromRGB(90, 100, 115), fogStart = 0, fogEnd = 280,
			atmoDensity = 0.65, atmoOffset = 0, atmoColor = Color3.fromRGB(120, 130, 140),
			atmoDecay = Color3.fromRGB(60, 70, 80), atmoGlare = 0, atmoHaze = 3.5,
		},
		{
			clock = 12, brightness = 1.8,
			ambient = Color3.fromRGB(100, 35, 25), outdoor = Color3.fromRGB(120, 40, 25),
			fogColor = Color3.fromRGB(200, 50, 20), fogStart = 0, fogEnd = 450,
			atmoDensity = 0.55, atmoOffset = 0, atmoColor = Color3.fromRGB(255, 70, 30),
			atmoDecay = Color3.fromRGB(130, 25, 10), atmoGlare = 0.7, atmoHaze = 3,
		},
	}

	local function applySky(hm)
		local preset = SKY_PRESETS[hm.values.preset] or SKY_PRESETS[1]
		pcall(function()
			Lighting.ClockTime = preset.clock
			Lighting.Brightness = preset.brightness
			Lighting.Ambient = preset.ambient
			Lighting.OutdoorAmbient = preset.outdoor
			Lighting.FogColor = preset.fogColor
			Lighting.FogStart = preset.fogStart
			Lighting.FogEnd = preset.fogEnd
			Lighting.GlobalShadows = false
		end)
		local atmo = hm.atmo
		if atmo then
			pcall(function()
				atmo.Density = preset.atmoDensity
				atmo.Offset = preset.atmoOffset
				atmo.Color = preset.atmoColor
				atmo.Decay = preset.atmoDecay
				atmo.Glare = preset.atmoGlare
				atmo.Haze = preset.atmoHaze
			end)
		end
	end

	function m:onEnable()
		m.orig = {
			ClockTime = Lighting.ClockTime,
			Brightness = Lighting.Brightness,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			FogColor = Lighting.FogColor,
			FogStart = Lighting.FogStart,
			FogEnd = Lighting.FogEnd,
			GlobalShadows = Lighting.GlobalShadows,
		}
		local existing = Lighting:FindFirstChildOfClass("Atmosphere")
		if existing then
			m.atmo = existing
			m.origAtmo = {
				Density = existing.Density,
				Offset = existing.Offset,
				Color = existing.Color,
				Decay = existing.Decay,
				Glare = existing.Glare,
				Haze = existing.Haze,
			}
			m.createdAtmo = false
		else
			local atmo = Instance.new("Atmosphere")
			atmo.Name = "LarpingAtmosphere"
			atmo.Parent = Lighting
			m.atmo = atmo
			m.origAtmo = nil
			m.createdAtmo = true
		end
		applySky(m)
	end
	function m:onChange()
		if m.enabled then
			applySky(m)
		end
	end
	function m:onDisable()
		local o = m.orig
		if o then
			pcall(function()
				Lighting.ClockTime = o.ClockTime
				Lighting.Brightness = o.Brightness
				Lighting.Ambient = o.Ambient
				Lighting.OutdoorAmbient = o.OutdoorAmbient
				Lighting.FogColor = o.FogColor
				Lighting.FogStart = o.FogStart
				Lighting.FogEnd = o.FogEnd
				Lighting.GlobalShadows = o.GlobalShadows
			end)
		end
		if m.atmo then
			if m.createdAtmo then
				pcall(function()
					m.atmo:Destroy()
				end)
			elseif m.origAtmo then
				pcall(function()
					m.atmo.Density = m.origAtmo.Density
					m.atmo.Offset = m.origAtmo.Offset
					m.atmo.Color = m.origAtmo.Color
					m.atmo.Decay = m.origAtmo.Decay
					m.atmo.Glare = m.origAtmo.Glare
					m.atmo.Haze = m.origAtmo.Haze
				end)
			end
		end
		m.orig = nil
		m.atmo = nil
		m.origAtmo = nil
		m.createdAtmo = nil
	end
end

do
	-- Lluvia / tormenta
	local m = addModule({
		name = "Lluvia",
		category = "Visuals",
		desc = "Hace llover alrededor de la cámara con relámpagos opcionales",
		settings = {
			{ id = "intensity", type = "slider", label = "Intensidad", min = 30, max = 400, step = 10, default = 140 },
			{ id = "speed", type = "slider", label = "Velocidad de caída", min = 40, max = 180, step = 10, default = 90, suffix = " studs/s" },
			{ id = "color", type = "color", label = "Color", default = 9 },
			{ id = "storm", type = "toggle", label = "Relámpagos", default = false },
		},
	})

	local RAIN_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"

	local function applyRain(hm)
		if not hm.emitter then
			return
		end
		local color = colorOf(hm, "color")
		local speed = hm.values.speed or 90
		hm.emitter.Rate = hm.values.intensity or 140
		hm.emitter.Speed = NumberRange.new(speed * 0.85, speed * 1.15)
		hm.emitter.Color = ColorSequence.new(color)
	end

	local function clearRain(hm)
		if hm.part then
			pcall(function()
				hm.part:Destroy()
			end)
		end
		if hm.gui then
			pcall(function()
				hm.gui:Destroy()
			end)
		end
		hm.part = nil
		hm.emitter = nil
		hm.gui = nil
		hm.flash = nil
	end

	local function triggerLightning(hm)
		if not hm.flash or not hm.flash.Parent then
			return
		end
		hm.flash.BackgroundTransparency = 0.45
		hm.flash.Visible = true
		local token = (hm.flashToken or 0) + 1
		hm.flashToken = token
		tween(hm.flash, { BackgroundTransparency = 1 }, 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.38, function()
			if hm.flashToken == token and hm.flash and hm.flash.Parent then
				hm.flash.Visible = false
			end
		end)
	end

	function m:onEnable()
		clearRain(m)
		local camera = getCamera()
		local part = Instance.new("Part")
		part.Name = "LarpingRainEmitter"
		part.Size = Vector3.new(80, 1, 80)
		part.Transparency = 1
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.CFrame = camera and (camera.CFrame + Vector3.new(0, 34, 0)) or CFrame.new(0, 40, 0)
		part.Parent = workspace

		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "LarpingRain"
		emitter.Texture = RAIN_TEXTURE
		emitter.Rate = 140
		emitter.Lifetime = NumberRange.new(0.55, 0.75)
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.07),
			NumberSequenceKeypoint.new(0.5, 0.1),
			NumberSequenceKeypoint.new(1, 0.05),
		})
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.8, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Speed = NumberRange.new(76, 104)
		emitter.SpreadAngle = Vector2.new(3, 3)
		emitter.EmissionDirection = Enum.NormalId.Bottom
		emitter.Acceleration = Vector3.new(0, -120, 0)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.LightEmission = 0.35
		emitter.Parent = part

		local gui = new("ScreenGui", {
			Name = "LarpingRainFlash",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 999995,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Parent = getGuiParent(),
		})
		local flash = new("Frame", {
			Name = "Flash",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(235, 242, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
			Parent = gui,
		})

		m.part = part
		m.emitter = emitter
		m.gui = gui
		m.flash = flash
		m.flashToken = 0
		m.nextFlash = os.clock() + math.random(30, 70) / 10
		applyRain(m)

		bind(m, RunService.RenderStepped, function(dt)
			if not m.enabled or not m.part then
				return
			end
			local cam = getCamera()
			if cam then
				m.part.CFrame = cam.CFrame + Vector3.new(0, 34, 0)
			end
			if m.values.storm then
				local now = os.clock()
				if now >= (m.nextFlash or 0) then
					m.nextFlash = now + math.random(35, 90) / 10
					triggerLightning(m)
				end
			end
		end)
	end
	function m:onChange()
		if m.enabled then
			applyRain(m)
		end
	end
	function m:onDisable()
		clearRain(m)
	end
end

-- ============================================================
-- MÓDULOS: JUGADOR (COSMÉTICOS DEL LADO DEL CLIENTE)
-- ============================================================
do
	-- Trail
	local m = addModule({
		name = "Trail",
		category = "Jugador",
		desc = "Estela de luz detrás de tu personaje (solo la ves tú)",
		settings = {
			{ id = "color", type = "color", label = "Color", default = 1 },
			{ id = "lifetime", type = "slider", label = "Duración", min = 0.2, max = 2, step = 0.1, default = 0.8, suffix = " s" },
		},
	})

	local function clearTrail(hm)
		if hm.current then
			for _, obj in pairs(hm.current) do
				pcall(function()
					if obj and obj.Parent then
						obj:Destroy()
					end
				end)
			end
			hm.current = nil
		end
	end

	local function attachTrail(hm, char)
		clearTrail(hm)
		if not hm.enabled or not char then
			return
		end
		local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		if not root then
			return
		end
		local color = colorOf(hm, "color")
		local a0 = new("Attachment", { Name = "LarpingTrailA", Position = Vector3.new(0, 0.7, 0), Parent = root })
		local a1 = new("Attachment", { Name = "LarpingTrailB", Position = Vector3.new(0, -0.7, 0), Parent = root })
		local trail = new("Trail", {
			Name = "LarpingTrail",
			Attachment0 = a0,
			Attachment1 = a1,
			Color = ColorSequence.new(color),
			Lifetime = hm.values.lifetime,
			MinLength = 0,
			FaceCamera = true,
			LightEmission = 1,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = root,
		})
		hm.current = { a0, a1, trail }
	end

	function m:onEnable()
		eachCharacter(m, function(char)
			attachTrail(m, char)
		end)
	end
	function m:onChange()
		if m.enabled then
			attachTrail(m, getCharacter())
		end
	end
	function m:onDisable()
		clearTrail(m)
	end
end

do
	-- Halo
	local m = addModule({
		name = "Halo",
		category = "Jugador",
		desc = "Un halo brillante flotando sobre tu cabeza (solo lo ves tú)",
		settings = {
			{ id = "color", type = "color", label = "Color", default = 1 },
			{ id = "size", type = "slider", label = "Tamaño", min = 0.5, max = 1.6, step = 0.05, default = 1 },
			{ id = "spin", type = "slider", label = "Giro", min = 0, max = 3, step = 0.25, default = 1 },
		},
	})

	local HALO_ORBS = 12

	local function clearHalo(hm)
		if hm.folder then
			pcall(function()
				hm.folder:Destroy()
			end)
		end
		hm.folder = nil
		hm.parts = nil
	end

	local function buildHalo(hm)
		clearHalo(hm)
		if not hm.enabled then
			return
		end
		local folder = Instance.new("Folder")
		folder.Name = "LarpingHalo"
		folder.Parent = workspace
		local color = colorOf(hm, "color")
		local parts = {}
		for i = 1, HALO_ORBS do
			local p = Instance.new("Part")
			p.Name = "HaloOrb"
			p.Shape = Enum.PartType.Ball
			p.Size = Vector3.new(0.22, 0.22, 0.22)
			p.Material = Enum.Material.Neon
			p.Color = color
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.Transparency = 1
			p.Parent = folder
			parts[i] = p
		end
		hm.folder = folder
		hm.parts = parts
		hm.angle = 0
	end

	function m:onEnable()
		buildHalo(m)
		bind(m, RunService.RenderStepped, function(dt)
			if not m.enabled or not m.parts then
				return
			end
			local char = getCharacter()
			local hum = getHumanoid(char)
			local head = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
			local visible = head ~= nil and hum ~= nil and hum.Health > 0
			if visible then
				local nextAngle = (m.angle or 0) + dt * m.values.spin * 1.2
				m.angle = nextAngle
				local radius = 1.1 * m.values.size
				local center = head.Position + Vector3.new(0, 1.05 + 0.2 * m.values.size, 0)
				local cam = getCamera()
				local right = cam and cam.CFrame.RightVector or Vector3.xAxis
				local look = cam and cam.CFrame.LookVector or Vector3.zAxis
				local flatRight = Vector3.new(right.X, 0, right.Z)
				if flatRight.Magnitude < 0.01 then
					flatRight = Vector3.xAxis
				else
					flatRight = flatRight.Unit
				end
				local flatLook = Vector3.new(look.X, 0, look.Z)
				if flatLook.Magnitude < 0.01 then
					flatLook = Vector3.zAxis
				else
					flatLook = flatLook.Unit
				end
				for i, p in ipairs(m.parts) do
					if p.Parent then
						local a = m.angle + (i - 1) * (math.pi * 2 / HALO_ORBS)
						local offset = flatRight * (math.cos(a) * radius) + flatLook * (math.sin(a) * radius)
						p.CFrame = CFrame.new(center + offset) * CFrame.Angles(0, -a, 0)
						if p.Transparency ~= 0 then
							p.Transparency = 0
						end
					end
				end
			else
				for _, p in ipairs(m.parts) do
					if p.Parent and p.Transparency ~= 1 then
						p.Transparency = 1
					end
				end
			end
		end)
	end
	function m:onChange(id)
		if not m.enabled then
			return
		end
		if id == "color" and m.parts then
			local color = colorOf(m, "color")
			for _, p in ipairs(m.parts) do
				if p.Parent then
					p.Color = color
				end
			end
		end
	end
	function m:onDisable()
		clearHalo(m)
	end
end

do
	-- Mascota
	local m = addModule({
		name = "Mascota",
		category = "Jugador",
		desc = "Una bolita brillante que te sigue a todas partes (solo la ves tú)",
		settings = {
			{ id = "color", type = "color", label = "Color", default = 1 },
			{ id = "size", type = "slider", label = "Tamaño", min = 0.5, max = 2, step = 0.05, default = 1 },
			{ id = "trail", type = "toggle", label = "Estela", default = true },
			{ id = "light", type = "toggle", label = "Luz", default = true },
		},
	})

	local function clearPet(hm)
		if hm.pet then
			pcall(function()
				hm.pet:Destroy()
			end)
		end
		hm.pet = nil
		hm.trail = nil
		hm.light = nil
	end

	local function buildPet(hm)
		clearPet(hm)
		if not hm.enabled then
			return
		end
		local color = colorOf(hm, "color")
		local size = 0.9 * hm.values.size
		local pet = Instance.new("Part")
		pet.Name = "LarpingPet"
		pet.Shape = Enum.PartType.Ball
		pet.Size = Vector3.new(size, size, size)
		pet.Material = Enum.Material.Neon
		pet.Color = color
		pet.Transparency = 0.05
		pet.Anchored = true
		pet.CanCollide = false
		pet.CanQuery = false
		pet.CanTouch = false
		pet.CastShadow = false
		pet.Parent = workspace

		local a0 = new("Attachment", { Name = "TrailA", Position = Vector3.new(0, size * 0.45, 0), Parent = pet })
		local a1 = new("Attachment", { Name = "TrailB", Position = Vector3.new(0, -size * 0.45, 0), Parent = pet })
		local trail = new("Trail", {
			Name = "PetTrail",
			Attachment0 = a0,
			Attachment1 = a1,
			Color = ColorSequence.new(color),
			Lifetime = 0.45,
			MinLength = 0,
			FaceCamera = true,
			LightEmission = 1,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Enabled = hm.values.trail == true,
			Parent = pet,
		})
		local light = new("PointLight", {
			Name = "PetLight",
			Color = color,
			Brightness = hm.values.light and 2 or 0,
			Range = 12,
			Shadows = false,
			Parent = pet,
		})
		hm.pet = pet
		hm.trail = trail
		hm.light = light
		hm.position = nil
	end

	function m:onEnable()
		buildPet(m)
		bind(m, RunService.RenderStepped, function(dt)
			if not m.enabled or not m.pet then
				return
			end
			local char = getCharacter()
			local hum = getHumanoid(char)
			local root = getRoot(char)
			if not root or not hum or hum.Health <= 0 then
				if m.pet.Transparency ~= 1 then
					m.pet.Transparency = 1
				end
				return
			end
			local cam = getCamera()
			if not cam then
				return
			end
			local look = cam.CFrame.LookVector
			local right = cam.CFrame.RightVector
			local flatLook = Vector3.new(look.X, 0, look.Z)
			if flatLook.Magnitude < 0.01 then
				flatLook = Vector3.zAxis
			else
				flatLook = flatLook.Unit
			end
			local flatRight = Vector3.new(right.X, 0, right.Z)
			if flatRight.Magnitude < 0.01 then
				flatRight = Vector3.xAxis
			else
				flatRight = flatRight.Unit
			end
			local target = root.Position + Vector3.new(0, 2.4, 0) - flatLook * 3.0 + flatRight * 2.0
			if not m.position or (m.position - target).Magnitude > 40 then
				m.position = target
			else
				m.position = m.position:Lerp(target, 1 - math.exp(-dt * 6))
			end
			m.pet.CFrame = CFrame.new(m.position) * CFrame.Angles(os.clock() * 0.7, os.clock() * 1.1, 0)
			if m.pet.Transparency ~= 0.05 then
				m.pet.Transparency = 0.05
			end
		end)
	end
	function m:onChange()
		if m.enabled then
			buildPet(m)
		end
	end
	function m:onDisable()
		clearPet(m)
	end
end

do
	-- Cuernos demoníacos con fuego
	local m = addModule({
		name = "Cuernos",
		category = "Jugador",
		desc = "Cuernos curvos con llamas y partículas de fuego (solo los ves tú)",
		settings = {
			{ id = "style", type = "dropdown", label = "Estilo", options = { "Obsidiana", "Hueso", "Infierno" }, default = 1 },
			{ id = "fire", type = "toggle", label = "Llamas", default = true },
			{ id = "color", type = "color", label = "Color del fuego", default = 7 },
			{ id = "intensity", type = "slider", label = "Intensidad", min = 10, max = 90, step = 5, default = 45 },
			{ id = "size", type = "slider", label = "Tamaño", min = 0.6, max = 1.6, step = 0.05, default = 1, suffix = "x" },
			{ id = "light", type = "toggle", label = "Luz", default = true },
		},
	})

	-- Segmentos del cuerno: x, y, z, dx, dy, dz, largo, radio (en studs)
	local HORN_SEGMENTS = {
		{ 0.62, 0.36, 0.06, 0.52, 0.85, 0.00, 0.36, 0.155 },
		{ 0.80, 0.66, 0.06, 0.80, 0.60, 0.00, 0.36, 0.125 },
		{ 1.08, 0.83, 0.05, 0.56, 0.83, 0.00, 0.34, 0.096 },
		{ 1.26, 1.09, 0.04, 0.16, 0.99, 0.00, 0.30, 0.068 },
		{ 1.30, 1.38, 0.03, -0.24, 0.97, 0.00, 0.28, 0.042 },
	}

	local function hornPalette(style)
		if style == 2 then
			return Color3.fromRGB(228, 219, 198), Enum.Material.Slate
		elseif style == 3 then
			return Color3.fromRGB(86, 18, 12), Enum.Material.Neon
		end
		return Color3.fromRGB(13, 11, 17), Enum.Material.Slate
	end

	local function clearHorns(hm)
		if hm.folder then
			pcall(function()
				hm.folder:Destroy()
			end)
		end
		hm.folder = nil
		hm.parts = nil
		hm.emitters = nil
		hm.light = nil
	end

	local function makeFireEmitter(parent, rate, scale, color)
		local hot = Color3.fromRGB(255, 244, 208)
		return new("ParticleEmitter", {
			Name = "LarpingHornFire",
			Texture = "rbxasset://textures/particles/fire_main.dds",
			Rate = rate,
			Lifetime = NumberRange.new(0.4, 0.75),
			Speed = NumberRange.new(3.2 * scale, 6.4 * scale),
			SpreadAngle = Vector2.new(16, 16),
			EmissionDirection = Enum.NormalId.Top,
			Acceleration = Vector3.new(0, 9, 0),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.14 * scale),
				NumberSequenceKeypoint.new(0.35, 0.34 * scale),
				NumberSequenceKeypoint.new(1, 0.02 * scale),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(0.55, 0.4),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, hot),
				ColorSequenceKeypoint.new(0.35, color),
				ColorSequenceKeypoint.new(1, Color3.new(color.R * 0.45, color.G * 0.25, color.B * 0.2)),
			}),
			LightEmission = 1,
			LightInfluence = 0,
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-55, 55),
			Parent = parent,
		})
	end

	local function buildHorns(hm, char)
		clearHorns(hm)
		if not hm.enabled or not char then
			return
		end
		local head = char:FindFirstChild("Head")
		if not head then
			return
		end
		local scale = hm.values.size or 1
		local style = hm.values.style or 1
		local hornColor, hornMaterial = hornPalette(style)
		local folder = Instance.new("Folder")
		folder.Name = "LarpingHorns"
		folder.Parent = char
		local parts = {}
		local headCF = head.CFrame
		local sizeX = 2
		local sizeY = 1
		if head.Size then
			sizeX = math.max(1, head.Size.X)
			sizeY = math.max(0.6, head.Size.Y)
		end
		local widthFactor = sizeX / 2
		local emitters = {}

		for side = -1, 1, 2 do
			for index, seg in ipairs(HORN_SEGMENTS) do
				local sx, sy, sz, dx, dy, dz, len, radius = seg[1], seg[2], seg[3], seg[4], seg[5], seg[6], seg[7], seg[8]
				local localStart = Vector3.new(side * sx * widthFactor * scale, (sy * sizeY + 0.2) * scale, sz * scale)
				local dir = Vector3.new(side * dx, dy, dz).Unit
				local worldStart = (headCF * CFrame.new(localStart)).Position
				local segLen = len * scale
				local worldMid = worldStart + dir * (segLen * 0.5)
				local part = Instance.new("Part")
				part.Name = "LarpingHorn"
				part.Shape = Enum.PartType.Cylinder
				part.Size = Vector3.new(segLen, radius * 2 * scale, radius * 2 * scale)
				part.Material = hornMaterial
				part.Color = hornColor
				if style == 1 then
					part.Reflectance = 0.08
				elseif style == 3 then
					part.Transparency = 0.05
				end
				part.Anchored = false
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				part.CastShadow = false
				part.Massless = true
				part.CFrame = CFrame.lookAt(worldMid, worldMid + dir) * CFrame.Angles(0, math.rad(90), 0)
				part.Parent = folder
				local weld = Instance.new("WeldConstraint")
				weld.Name = "LarpingHornWeld"
				weld.Part0 = part
				weld.Part1 = head
				weld.Parent = part
				table.insert(parts, part)

				if index == #HORN_SEGMENTS then
					local tip = new("Attachment", {
						Name = "LarpingHornTip",
						Position = Vector3.new(segLen * 0.5, 0, 0),
						Parent = part,
					})
					table.insert(emitters, { attachment = tip, tip = true })
				end
			end
		end

		-- Llama central entre los cuernos (como en la referencia)
		local crown = Instance.new("Part")
		crown.Name = "LarpingHornCrown"
		crown.Size = Vector3.new(0.1, 0.1, 0.1)
		crown.Transparency = 1
		crown.Anchored = false
		crown.CanCollide = false
		crown.CanQuery = false
		crown.CanTouch = false
		crown.CastShadow = false
		crown.Massless = true
		crown.CFrame = headCF * CFrame.new(0, (sizeY * 0.5 + 0.32) * scale, 0.05)
		crown.Parent = folder
		local crownWeld = Instance.new("WeldConstraint")
		crownWeld.Name = "LarpingCrownWeld"
		crownWeld.Part0 = crown
		crownWeld.Part1 = head
		crownWeld.Parent = crown
		local crownAttach = new("Attachment", { Name = "LarpingHornCrownAttachment", Parent = crown })
		table.insert(emitters, { attachment = crownAttach, tip = false })

		local fireColor = colorOf(hm, "color")
		local intensity = hm.values.intensity or 45
		local created = {}
		if hm.values.fire ~= false then
			for _, entry in ipairs(emitters) do
				local rate = entry.tip and (intensity * 0.55) or (intensity * 0.95)
				local emitter = makeFireEmitter(entry.attachment, rate, entry.tip and scale or (scale * 1.15), fireColor)
				table.insert(created, emitter)
			end
		end

		local light = nil
		if hm.values.light ~= false then
			light = new("PointLight", {
				Name = "LarpingHornLight",
				Color = fireColor,
				Brightness = 2.4,
				Range = 11 * scale,
				Shadows = false,
				Parent = crown,
			})
		end

		hm.folder = folder
		hm.parts = parts
		hm.emitters = created
		hm.light = light
	end

	function m:onEnable()
		eachCharacter(m, function(char)
			buildHorns(m, char)
		end)
	end
	function m:onChange()
		if m.enabled then
			buildHorns(m, getCharacter())
		end
	end
	function m:onDisable()
		clearHorns(m)
	end
end

-- ============================================================
-- MÓDULOS: EXTRAS
-- ============================================================
do
	-- Watermark / HUD
	local m = addModule({
		name = "Watermark",
		category = "Extras",
		desc = "Muestra Larping, FPS, ping y hora en la esquina de la pantalla",
		settings = {
			{ id = "ping", type = "toggle", label = "Mostrar ping", default = true },
			{ id = "clock", type = "toggle", label = "Mostrar hora", default = true },
		},
	})

	local function destroyHud(hm)
		if hm.gui then
			pcall(function()
				hm.gui:Destroy()
			end)
		end
		hm.gui = nil
		hm.fpsLabel = nil
		hm.pingLabel = nil
		hm.clockLabel = nil
	end

	function m:onEnable()
		destroyHud(m)
		local gui = new("ScreenGui", {
			Name = "LarpingHUD",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 999997,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Parent = getGuiParent(),
		})
		local pill = new("Frame", {
			Name = "Pill",
			Position = UDim2.fromOffset(14, 12),
			Size = UDim2.fromOffset(0, 28),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(10, 11, 17),
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			Parent = gui,
		}, {
			new("UICorner", { CornerRadius = UDim.new(0, 9) }),
			new("UIStroke", { Color = ACCENT, Transparency = 0.55, Thickness = 1 }),
			new("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			new("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}),
		})
		new("Frame", {
			Name = "Mark",
			LayoutOrder = 1,
			Size = UDim2.fromOffset(8, 8),
			Rotation = 45,
			BackgroundColor3 = ACCENT,
			BorderSizePixel = 0,
			Parent = pill,
		})
		local function hudLabel(name, order, text, color, bold)
			return new("TextLabel", {
				Name = name,
				LayoutOrder = order,
				Size = UDim2.new(0, 0, 1, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
				Text = text,
				TextColor3 = color,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Parent = pill,
			})
		end
		hudLabel("Brand", 2, "LARPING", COLOR.text, true)
		hudLabel("Version", 3, "v" .. VERSION, COLOR.textDim, false)
		m.fpsLabel = hudLabel("Fps", 4, "-- FPS", COLOR.textSoft, false)
		m.pingLabel = hudLabel("Ping", 5, "Ping -- ms", COLOR.textMuted, false)
		m.clockLabel = hudLabel("Clock", 6, os.date("%H:%M:%S"), COLOR.textMuted, false)
		m.gui = gui
		m.frames = 0

		bind(m, RunService.RenderStepped, function()
			m.frames = (m.frames or 0) + 1
		end)
		runLoop(m, 0.5, function()
			if not m.gui then
				return
			end
			local fps = math.floor((m.frames or 0) / 0.5 + 0.5)
			m.frames = 0
			if m.fpsLabel then
				m.fpsLabel.Text = tostring(fps) .. " FPS"
			end
			if m.pingLabel then
				m.pingLabel.Visible = m.values.ping == true
				if m.values.ping then
					local ok, ping = pcall(function()
						return Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
					end)
					if ok and ping then
						m.pingLabel.Text = "Ping " .. tostring(ping)
					end
				end
			end
			if m.clockLabel then
				m.clockLabel.Visible = m.values.clock == true
				if m.values.clock then
					m.clockLabel.Text = os.date("%H:%M:%S")
				end
			end
		end)
	end
	function m:onDisable()
		destroyHud(m)
	end
end

do
	-- Anti AFK
	local m = addModule({
		name = "Anti AFK",
		category = "Extras",
		desc = "Simula entrada cada cierto tiempo para que no te expulsen por inactividad",
		settings = {
			{ id = "interval", type = "slider", label = "Intervalo", min = 20, max = 120, step = 5, default = 50, suffix = " s" },
		},
	})

	local function sendAntiAfk()
		local sent = false
		pcall(function()
			local vim = game:GetService("VirtualInputManager")
			vim:SendKeyEvent(true, Enum.KeyCode.W, false, game)
			task.wait(0.08)
			vim:SendKeyEvent(false, Enum.KeyCode.W, false, game)
			sent = true
		end)
		if not sent then
			local hum = getHumanoid()
			if hum then
				pcall(function()
					hum.Jump = true
				end)
			end
		end
	end

	function m:onEnable()
		m.elapsed = 0
		runLoop(m, 1, function()
			m.elapsed = (m.elapsed or 0) + 1
			if m.elapsed >= m.values.interval then
				m.elapsed = 0
				sendAntiAfk()
			end
		end)
	end
	function m:onDisable()
		m.elapsed = 0
	end
end

-- ============================================================
-- INTERFAZ: ESTILO LARP CLIENT
-- ============================================================
local uiParent = getGuiParent()

local gui = new("ScreenGui", {
	Name = "LarpingUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999990,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = uiParent,
})

local BlurEffect = new("BlurEffect", {
	Name = "LarpingBlur",
	Size = 0,
	Enabled = true,
	Parent = Lighting,
})

local currentCategory = "Combate"
local searchText = ""
local listeningModule = nil
local navRefs = {}
local CARD_BASE = 56
local PANEL_TOP = 56
local WINDOW_W = 980
local WINDOW_H = 620
local SIDEBAR_W = 198
local FOOTER_H = 52

-- Switch tipo píldora SIN bola blanca: solo cambia de color.
local function createSwitch(width, height)
	local enabled = false
	local switch = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(width or 42, height or 22),
		BackgroundColor3 = COLOR.tab,
		BackgroundTransparency = 0.05,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 6,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.86, Thickness = 1 }),
	})
	local stroke = switch:FindFirstChildOfClass("UIStroke")
	local glow = new("Frame", {
		Name = "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -14, 0, 4),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 7,
		Parent = switch,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local function setState(on, instant)
		enabled = on == true
		local bg = enabled and ACCENT or COLOR.tab
		local bgTr = enabled and 0 or 0.05
		local strokeC = enabled and ACCENT or BORDER_WHITE
		local strokeTr = enabled and 0.05 or 0.86
		local glowTr = enabled and 0.3 or 1
		if instant then
			switch.BackgroundColor3 = bg
			switch.BackgroundTransparency = bgTr
			stroke.Color = strokeC
			stroke.Transparency = strokeTr
			glow.BackgroundTransparency = glowTr
		else
			tween(switch, { BackgroundColor3 = bg, BackgroundTransparency = bgTr }, 0.14)
			tween(stroke, { Color = strokeC, Transparency = strokeTr }, 0.14)
			tween(glow, { BackgroundTransparency = glowTr }, 0.14)
		end
	end
	setState(false, true)
	return switch, setState
end

-- Fondo que bloquea clics del juego
local backdrop = new("TextButton", {
	Name = "Backdrop",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.45,
	AutoButtonColor = false,
	Text = "",
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 1,
	Parent = gui,
})

-- Ventana principal
local window = new("CanvasGroup", {
	Name = "Window",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(WINDOW_W, WINDOW_H),
	BackgroundColor3 = Color3.fromRGB(16, 15, 24),
	BackgroundTransparency = 0.04,
	BorderSizePixel = 0,
	GroupTransparency = 0,
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 2,
	Parent = gui,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 18) }),
	new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.88, Thickness = 1 }),
	new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(31, 27, 48)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 13, 20)),
		}),
		Rotation = 125,
	}),
})

local function computeFit()
	local cam = getCamera()
	local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
	return clampNumber(math.min(vp.X / 1040, vp.Y / 680), 0.5, 1.25)
end

local hubScale = new("UIScale", { Scale = computeFit(), Parent = window })

-- Franja superior para arrastrar la ventana (ratón / táctil)
local topStrip = new("Frame", {
	Name = "DragStrip",
	Position = UDim2.fromOffset(SIDEBAR_W, 0),
	Size = UDim2.new(1, -SIDEBAR_W, 0, 12),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 5,
	Parent = window,
})

-- ============================================================
-- BARRA LATERAL
-- ============================================================
local sidebar = new("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, SIDEBAR_W, 1, 0),
	BackgroundColor3 = Color3.fromRGB(9, 9, 14),
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
	ZIndex = 2,
	Parent = window,
})
new("Frame", {
	Name = "SidebarLine",
	Position = UDim2.fromOffset(SIDEBAR_W - 1, 0),
	Size = UDim2.new(0, 1, 1, 0),
	BackgroundColor3 = BORDER_WHITE,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = window,
})

-- Zona de marca (también sirve para arrastrar la ventana)
local brandBox = new("Frame", {
	Name = "Brand",
	Size = UDim2.fromOffset(SIDEBAR_W, 66),
	BackgroundTransparency = 1,
	ZIndex = 3,
	Parent = sidebar,
})
brandBox.Active = true

-- Logo: estrella de seis puntas (Magen David) de barras
local brandLogo = new("Frame", {
	Name = "Logo",
	Position = UDim2.fromOffset(27, 33),
	Size = UDim2.fromOffset(0, 0),
	BackgroundTransparency = 1,
	ZIndex = 4,
	Parent = brandBox,
})
local brandBars = {}
do
	local radius = 9.5
	local thickness = 2.4
	local edge = radius * math.sqrt(3)
	for triangle = 0, 1 do
		local startAngle = math.rad(-90 + triangle * 60)
		for edgeIndex = 0, 2 do
			local a1 = startAngle + edgeIndex * (math.pi * 2 / 3)
			local a2 = a1 + (math.pi * 2 / 3)
			local x1, y1 = math.cos(a1) * radius, math.sin(a1) * radius
			local x2, y2 = math.cos(a2) * radius, math.sin(a2) * radius
			local midX, midY = (x1 + x2) * 0.5, (y1 + y2) * 0.5
			local edgeAngle = math.deg(math.atan2(y2 - y1, x2 - x1))
			table.insert(brandBars, {
				bar = new("Frame", {
					Name = "Edge",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(midX, midY),
					Size = UDim2.fromOffset(edge, thickness),
					Rotation = edgeAngle,
					BackgroundColor3 = Color3.fromRGB(244, 244, 250),
					BorderSizePixel = 0,
					ZIndex = 4,
					Parent = brandLogo,
				}, {
					new("UICorner", { CornerRadius = UDim.new(1, 0) }),
				}),
				baseRotation = edgeAngle,
			})
		end
	end
end
new("TextLabel", {
	Name = "Brand",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(48, 14),
	Size = UDim2.fromOffset(130, 22),
	Font = Enum.Font.GothamBold,
	Text = "Larping",
	TextColor3 = COLOR.text,
	TextSize = 17,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4,
	Parent = brandBox,
})
new("TextLabel", {
	Name = "BrandSub",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(49, 36),
	Size = UDim2.fromOffset(120, 12),
	Font = Enum.Font.GothamSemibold,
	Text = "v" .. VERSION .. " · Universal",
	TextColor3 = Color3.fromRGB(160, 165, 190),
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4,
	Parent = brandBox,
})

local closeButton = new("TextButton", {
	Name = "Close",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -10, 0, 33),
	Size = UDim2.fromOffset(26, 26),
	BackgroundColor3 = DANGER,
	BackgroundTransparency = 1,
	AutoButtonColor = false,
	Text = "×",
	Font = Enum.Font.GothamBold,
	TextColor3 = COLOR.textMuted,
	TextSize = 18,
	BorderSizePixel = 0,
	ZIndex = 6,
	Parent = brandBox,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
})
closeButton.MouseEnter:Connect(function()
	tween(closeButton, { BackgroundTransparency = 0.2, TextColor3 = COLOR.text }, 0.12)
end)
closeButton.MouseLeave:Connect(function()
	tween(closeButton, { BackgroundTransparency = 1, TextColor3 = COLOR.textMuted }, 0.12)
end)

-- Navegación lateral
local IPO = {
	fav = "◆",
	combat = "▲",
	motion = "►",
	visuals = "●",
	player = "■",
	extras = "▼",
	config = "≡",
}

local selectCategory -- se define más abajo

local function updateNavActive()
	for catName, ref in pairs(navRefs) do
		local active = searchText == "" and currentCategory == catName
		ref.setActive(active)
	end
end

local function createNavEntry(key, title, icon, yPos)
	local navButton = new("TextButton", {
		Name = "Nav_" .. key,
		Position = UDim2.fromOffset(12, yPos),
		Size = UDim2.fromOffset(SIDEBAR_W - 24, 34),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = sidebar,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
	})
	local navBar = new("Frame", {
		Name = "Bar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 16),
		BackgroundColor3 = ACCENT,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = navButton,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	local navIcon = new("TextLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.fromOffset(18, 34),
		Font = Enum.Font.GothamBold,
		Text = icon,
		TextColor3 = COLOR.textDim,
		TextSize = 11,
		ZIndex = 4,
		Parent = navButton,
	})
	local navLabel = new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -46, 1, 0),
		Font = Enum.Font.GothamSemibold,
		Text = title,
		TextColor3 = COLOR.textMuted,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = navButton,
	})

	local active = false
	local function setActive(isActive)
		if active == isActive then
			return
		end
		active = isActive
		tween(navButton, { BackgroundTransparency = active and 0.9 or 1 }, 0.14)
		tween(navLabel, { TextColor3 = active and COLOR.text or COLOR.textMuted }, 0.14)
		tween(navIcon, { TextColor3 = active and ACCENT or COLOR.textDim }, 0.14)
		tween(navBar, { BackgroundTransparency = active and 0 or 1 }, 0.14)
	end

	navButton.MouseEnter:Connect(function()
		if not active then
			tween(navButton, { BackgroundTransparency = 0.95 }, 0.12)
		end
	end)
	navButton.MouseLeave:Connect(function()
		if not active then
			tween(navButton, { BackgroundTransparency = 1 }, 0.12)
		end
	end)
	navButton.Activated:Connect(function()
		if listeningModule then
			return
		end
		selectCategory(key)
	end)

	navRefs[key] = { button = navButton, setActive = setActive }
	return navButton
end

new("TextLabel", {
	Name = "FeaturesLabel",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, 78),
	Size = UDim2.fromOffset(120, 12),
	Font = Enum.Font.GothamSemibold,
	Text = "FEATURES",
	TextColor3 = COLOR.textDim,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = sidebar,
})

local NAV_FEATURES = {
	{ key = "Favoritos", icon = IPO.fav },
	{ key = "Combate", icon = IPO.combat },
	{ key = "Movimiento", icon = IPO.motion },
	{ key = "Visuals", icon = IPO.visuals },
	{ key = "Jugador", icon = IPO.player },
	{ key = "Extras", icon = IPO.extras },
}
local navY = 94
for _, item in ipairs(NAV_FEATURES) do
	createNavEntry(item.key, item.key, item.icon, navY)
	navY = navY + 38
end

navY = navY + 10
new("TextLabel", {
	Name = "OthersLabel",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(22, navY),
	Size = UDim2.fromOffset(120, 12),
	Font = Enum.Font.GothamSemibold,
	Text = "OTHERS",
	TextColor3 = COLOR.textDim,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = sidebar,
})
createNavEntry("Config", "Config", IPO.config, navY + 16)

-- Tarjeta de usuario al pie de la barra lateral
local userCard = new("Frame", {
	Name = "UserCard",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 12, 1, -14),
	Size = UDim2.fromOffset(SIDEBAR_W - 24, 52),
	BackgroundColor3 = COLOR.field,
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = sidebar,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 11) }),
	new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.93, Thickness = 1 }),
})
local avatarImage = new("ImageLabel", {
	Name = "Avatar",
	Position = UDim2.fromOffset(9, 9),
	Size = UDim2.fromOffset(34, 34),
	BackgroundColor3 = COLOR.card,
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Image = "",
	ImageTransparency = 1,
	ZIndex = 4,
	Parent = userCard,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})
new("TextLabel", {
	Name = "Initial",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = Enum.Font.GothamBold,
	Text = string.upper(string.sub(LocalPlayer.DisplayName ~= "" and LocalPlayer.DisplayName or LocalPlayer.Name, 1, 1)),
	TextColor3 = ACCENT,
	TextSize = 14,
	ZIndex = 5,
	Parent = avatarImage,
})
new("TextLabel", {
	Name = "DisplayName",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(51, 9),
	Size = UDim2.fromOffset(106, 16),
	Font = Enum.Font.GothamSemibold,
	Text = LocalPlayer.DisplayName,
	TextColor3 = COLOR.text,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 4,
	Parent = userCard,
})
new("TextLabel", {
	Name = "UserName",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(51, 25),
	Size = UDim2.fromOffset(106, 14),
	Font = Enum.Font.Gotham,
	Text = "@" .. LocalPlayer.Name,
	TextColor3 = COLOR.textMuted,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 4,
	Parent = userCard,
})

task.spawn(function()
	local ok, content, ready = pcall(function()
		return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok and ready and type(content) == "string" then
		avatarImage.Image = content
		avatarImage.ImageTransparency = 0
	end
end)

-- ============================================================
-- CONTENIDO PRINCIPAL
-- ============================================================
local content = new("Frame", {
	Name = "Content",
	Position = UDim2.fromOffset(SIDEBAR_W + 18, 16),
	Size = UDim2.new(1, -(SIDEBAR_W + 38), 1, -32),
	BackgroundTransparency = 1,
	ZIndex = 2,
	Parent = window,
})

-- Buscador
local searchBox = new("TextBox", {
	Name = "Search",
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, -102, 0, 40),
	BackgroundColor3 = Color3.fromRGB(7, 7, 11),
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	PlaceholderText = "Buscar módulos...",
	PlaceholderColor3 = COLOR.textDim,
	Text = "",
	TextColor3 = COLOR.text,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
	ZIndex = 3,
	Parent = content,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 13) }),
	new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.92, Thickness = 1 }),
	new("UIPadding", { PaddingLeft = UDim.new(0, 40), PaddingRight = UDim.new(0, 12) }),
})
local searchStroke = searchBox:FindFirstChildOfClass("UIStroke")
searchBox.Focused:Connect(function()
	tween(searchStroke, { Color = ACCENT, Transparency = 0.25 }, 0.12)
end)
searchBox.FocusLost:Connect(function()
	tween(searchStroke, { Color = BORDER_WHITE, Transparency = 0.92 }, 0.12)
end)

-- Icono de lupa dibujado con frames
local magnifier = new("Frame", {
	Name = "SearchIcon",
	Position = UDim2.fromOffset(16, 15),
	Size = UDim2.fromOffset(9, 9),
	BackgroundTransparency = 1,
	ZIndex = 4,
	Parent = content,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	new("UIStroke", { Color = COLOR.textDim, Thickness = 1.4, Transparency = 0.05 }),
})
new("Frame", {
	Name = "Handle",
	Position = UDim2.fromOffset(8, 9),
	Size = UDim2.fromOffset(5, 1.5),
	Rotation = 45,
	BackgroundColor3 = COLOR.textDim,
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	ZIndex = 5,
	Parent = magnifier,
})

-- Chip de atajo
local keyHint = new("Frame", {
	Name = "KeyHint",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 5),
	Size = UDim2.fromOffset(94, 30),
	BackgroundColor3 = COLOR.field,
	BackgroundTransparency = 0.35,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = content,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 10) }),
	new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.9, Thickness = 1 }),
	new("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.GothamSemibold,
		Text = "RightShift",
		TextColor3 = COLOR.textMuted,
		TextSize = 9,
		ZIndex = 4,
	}),
})

-- Encabezado compacto de categoría
local eyebrowLabel = new("TextLabel", {
	Name = "Eyebrow",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(2, 0),
	Size = UDim2.fromOffset(300, 12),
	Font = Enum.Font.GothamSemibold,
	Text = "COMBATE",
	TextColor3 = ACCENT,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left,
	Visible = false,
	ZIndex = 3,
	Parent = content,
})
local titleLabel = new("TextLabel", {
	Name = "Title",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(2, 50),
	Size = UDim2.new(1, -130, 0, 22),
	Font = Enum.Font.GothamBold,
	Text = "Combate",
	TextColor3 = COLOR.text,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = content,
})
local descLabel = new("TextLabel", {
	Name = "Description",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(2, 42),
	Size = UDim2.new(1, -125, 0, 16),
	Font = Enum.Font.Gotham,
	Text = "",
	TextColor3 = COLOR.textMuted,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Visible = false,
	ZIndex = 3,
	Parent = content,
})
local countChip = new("Frame", {
	Name = "CountChip",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 51),
	Size = UDim2.fromOffset(98, 21),
	BackgroundColor3 = COLOR.field,
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = content,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 7) }),
	new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.93, Thickness = 1 }),
})
local countChipLabel = new("TextLabel", {
	Name = "Label",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Font = Enum.Font.GothamSemibold,
	Text = "0 módulos",
	TextColor3 = COLOR.textMuted,
	TextSize = 9,
	ZIndex = 4,
	Parent = countChip,
})

-- Lista de módulos en dos columnas
local listFrame = new("ScrollingFrame", {
	Name = "ModuleList",
	Position = UDim2.fromOffset(0, 80),
	Size = UDim2.new(1, 0, 1, -(80 + FOOTER_H + 6)),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = ACCENT,
	ScrollBarImageTransparency = 0.25,
	ClipsDescendants = true,
	ZIndex = 2,
	Parent = content,
})

local function createColumn(name, position)
	return new("Frame", {
		Name = name,
		Position = position,
		Size = UDim2.new(0.5, -5, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = listFrame,
	}, {
		new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
	})
end
local colLeft = createColumn("ColumnLeft", UDim2.fromOffset(0, 0))
local colRight = createColumn("ColumnRight", UDim2.new(0.5, 5, 0, 0))

local emptyLabel = new("TextLabel", {
	Name = "Empty",
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 0, 0, 120),
	Size = UDim2.new(1, 0, 0, 40),
	Font = Enum.Font.Gotham,
	Text = "No se encontraron módulos",
	TextColor3 = COLOR.textMuted,
	TextSize = 12,
	Visible = false,
	ZIndex = 3,
	Parent = listFrame,
})

-- Pie: Israel mode, Larp Preset y pistas
local footer = new("Frame", {
	Name = "Footer",
	Position = UDim2.new(0, 0, 1, -FOOTER_H),
	Size = UDim2.new(1, 0, 0, FOOTER_H),
	BackgroundTransparency = 1,
	ZIndex = 3,
	Parent = content,
})
new("Frame", {
	Name = "FooterLine",
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = BORDER_WHITE,
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = footer,
})
new("TextLabel", {
	Name = "IsraelLabel",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(2, 9),
	Size = UDim2.fromOffset(76, 18),
	Font = Enum.Font.GothamSemibold,
	Text = "Israel mode",
	TextColor3 = COLOR.textSoft,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4,
	Parent = footer,
})
local israelSwitch, setIsraelSwitch = createSwitch(36, 18)
israelSwitch.Name = "IsraelSwitch"
israelSwitch.AnchorPoint = Vector2.new(0, 0)
israelSwitch.Position = UDim2.fromOffset(84, 9)
israelSwitch.Parent = footer
setIsraelSwitch(false, true)

new("TextLabel", {
	Name = "PresetLabel",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(136, 9),
	Size = UDim2.fromOffset(76, 18),
	Font = Enum.Font.GothamSemibold,
	Text = "Larp Preset",
	TextColor3 = COLOR.textSoft,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4,
	Parent = footer,
})
local presetSwitch, setPresetSwitch = createSwitch(36, 18)
presetSwitch.Name = "PresetSwitch"
presetSwitch.AnchorPoint = Vector2.new(0, 0)
presetSwitch.Position = UDim2.fromOffset(218, 9)
presetSwitch.Parent = footer
setPresetSwitch(false, true)

new("TextLabel", {
	Name = "Version",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, 0, 0, 9),
	Size = UDim2.fromOffset(190, 18),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Larping v" .. VERSION .. " · Estilo Larp Client",
	TextColor3 = COLOR.textDim,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 4,
	Parent = footer,
})
new("TextLabel", {
	Name = "Hints",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(2, 31),
	Size = UDim2.new(1, -4, 0, 14),
	Font = Enum.Font.Gotham,
	Text = "Clic en tarjeta: ajustes · Switch: activar · Estrella: favorito · RightShift: ocultar menú",
	TextColor3 = COLOR.textDim,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 4,
	Parent = footer,
})

-- ============================================================
-- AVISOS (TOAST)
-- ============================================================
local toastGui = new("ScreenGui", {
	Name = "LarpingToast",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999996,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = uiParent,
})
local toastToken = 0

local function showToast(text, color)
	toastToken = toastToken + 1
	local token = toastToken
	for _, child in ipairs(toastGui:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local toast = new("CanvasGroup", {
		Name = "Toast",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.new(0, 0, 0, 36),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.03,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		ZIndex = 2,
		Parent = toastGui,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = color or ACCENT, Transparency = 0.35, Thickness = 1 }),
		new("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
		}),
	})
	new("TextLabel", {
		Name = "Text",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Font = Enum.Font.GothamSemibold,
		Text = text,
		TextColor3 = COLOR.text,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
		Parent = toast,
	})
	tween(toast, { GroupTransparency = 0 }, 0.15)
	task.delay(2.2, function()
		if token ~= toastToken then
			return
		end
		local tw = tween(toast, { GroupTransparency = 1 }, 0.2)
		tw.Completed:Connect(function()
			if toast and toast.Parent then
				toast:Destroy()
			end
		end)
	end)
end

NOTIFY = showToast

-- ============================================================
-- TARJETAS DE MÓDULOS (ESTILO LARP CLIENT)
-- ============================================================
local toggleExpanded
local refreshCard
local styleStarIcon
local beginListening
local UI_REFRESH_LIST = nil

local function formatSettingValue(s, value)
	if s.type == "slider" then
		return formatNumber(value) .. (s.suffix or "")
	elseif s.type == "dropdown" then
		local label = s.options and s.options[math.floor(value)] or ""
		return tostring(label)
	elseif s.type == "color" then
		local entry = COLOR_PALETTE[math.floor(value)] or COLOR_PALETTE[1]
		return entry.name
	end
	return tostring(value)
end

-- Construye los ajustes dentro del panel de una tarjeta. Devuelve la altura.
local function buildSettingsPanel(m)
	local panel = m.ui.panel
	for _, child in ipairs(panel:GetChildren()) do
		child:Destroy()
	end
	local controls = {}
	m.ui.controls = controls
	local y = 8

	-- Fila de tecla (siempre presente al abrir los ajustes)
	do
		local rowH = 30
		local row = new("Frame", {
			Name = "KeybindRow",
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.new(1, -24, 0, rowH),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = panel,
		})
		new("TextLabel", {
			Name = "Label",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, -140, 1, 0),
			Font = Enum.Font.Gotham,
			Text = "Tecla",
			TextColor3 = COLOR.textSoft,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
			Parent = row,
		})
		local keyBtn = new("TextButton", {
			Name = "Keybind",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(128, 24),
			BackgroundColor3 = COLOR.field,
			BackgroundTransparency = 0.25,
			AutoButtonColor = false,
			Text = "Asignar",
			Font = Enum.Font.GothamSemibold,
			TextColor3 = COLOR.textSoft,
			TextSize = 10,
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = row,
		}, {
			new("UICorner", { CornerRadius = UDim.new(0, 7) }),
			new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.88, Thickness = 1 }),
		})
		local keyStroke = keyBtn:FindFirstChildOfClass("UIStroke")
		keyBtn.Activated:Connect(function()
			beginListening(m)
		end)
		m.ui.keyBtn = keyBtn
		m.ui.keyStroke = keyStroke
		y = y + rowH + 6
	end

	for _, s in ipairs(m.settings) do
		local rowH = 34
		if s.type == "slider" then
			rowH = 38
		elseif s.type == "toggle" then
			rowH = 30
		elseif s.type == "dropdown" or s.type == "color" then
			rowH = 34
		elseif s.type == "button" then
			rowH = 32
		end

		local row = new("Frame", {
			Name = "Set_" .. tostring(s.id),
			Position = UDim2.fromOffset(0, y),
			Size = UDim2.new(1, 0, 0, rowH),
			BackgroundTransparency = 1,
			ZIndex = 4,
			Parent = panel,
		})

		if s.type == "slider" then
			new("TextLabel", {
				Name = "Label",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 3),
				Size = UDim2.new(1, -110, 0, 16),
				Font = Enum.Font.Gotham,
				Text = s.label or s.id,
				TextColor3 = COLOR.textSoft,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 5,
				Parent = row,
			})
			local valueLabel = new("TextLabel", {
				Name = "Value",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -12, 0, 3),
				Size = UDim2.fromOffset(90, 16),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamSemibold,
				Text = "",
				TextColor3 = ACCENT,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 5,
				Parent = row,
			})
			local track = new("Frame", {
				Name = "Track",
				Position = UDim2.fromOffset(12, 22),
				Size = UDim2.new(1, -24, 0, 6),
				BackgroundColor3 = COLOR.field,
				BackgroundTransparency = 0.05,
				BorderSizePixel = 0,
				ZIndex = 5,
				Parent = row,
			}, {
				new("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
			local fill = new("Frame", {
				Name = "Fill",
				Size = UDim2.new(0, 0, 1, 0),
				BackgroundColor3 = ACCENT,
				BorderSizePixel = 0,
				ZIndex = 6,
				Parent = track,
			}, {
				new("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
			local knob = new("Frame", {
				Name = "Knob",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.fromOffset(12, 12),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				ZIndex = 7,
				Parent = track,
			}, {
				new("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
			local hit = new("TextButton", {
				Name = "Hit",
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				Position = UDim2.fromOffset(0, 8),
				Size = UDim2.new(1, 0, 0, 28),
				ZIndex = 8,
				Parent = row,
			})

			local function refreshSlider()
				local value = m.values[s.id]
				local minV = s.min or 0
				local maxV = s.max or 100
				local alpha = clampNumber((value - minV) / math.max(0.0001, maxV - minV), 0, 1)
				fill.Size = UDim2.new(alpha, 0, 1, 0)
				knob.Position = UDim2.new(alpha, 0, 0.5, 0)
				valueLabel.Text = formatSettingValue(s, value)
			end
			controls[s.id] = refreshSlider
			refreshSlider()

			local dragging = false
			local function updateFromInput(input)
				local absX = hit.AbsolutePosition.X
				local absW = hit.AbsoluteSize.X
				if absW <= 24 then
					return
				end
				local alpha = clampNumber((input.Position.X - absX - 12) / (absW - 24), 0, 1)
				local raw = (s.min or 0) + alpha * ((s.max or 100) - (s.min or 0))
				local value = normalizeSettingValue(s, raw)
				setValue(m, s.id, value)
			end
			hit.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					updateFromInput(input)
				end
			end)
			hit.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					updateFromInput(input)
				end
			end)
			hit.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
		elseif s.type == "toggle" then
			new("TextLabel", {
				Name = "Label",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 6),
				Size = UDim2.new(1, -70, 0, 18),
				Font = Enum.Font.Gotham,
				Text = s.label or s.id,
				TextColor3 = COLOR.textSoft,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
				Parent = row,
			})
			local sw, setSw = createSwitch(38, 20)
			sw.Position = UDim2.new(1, -12, 0.5, 0)
			sw.Parent = row
			setSw(m.values[s.id] == true, true)
			sw.Activated:Connect(function()
				setValue(m, s.id, not m.values[s.id])
			end)
			controls[s.id] = function()
				setSw(m.values[s.id] == true)
			end
		elseif s.type == "dropdown" or s.type == "color" then
			new("TextLabel", {
				Name = "Label",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(12, 8),
				Size = UDim2.new(1, -230, 0, 18),
				Font = Enum.Font.Gotham,
				Text = s.label or s.id,
				TextColor3 = COLOR.textSoft,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
				Parent = row,
			})
			local box = new("Frame", {
				Name = "Box",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(196, 26),
				BackgroundColor3 = COLOR.field,
				BackgroundTransparency = 0.05,
				BorderSizePixel = 0,
				ZIndex = 5,
				Parent = row,
			}, {
				new("UICorner", { CornerRadius = UDim.new(0, 8) }),
				new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.88, Thickness = 1 }),
			})
			local boxStroke = box:FindFirstChildOfClass("UIStroke")
			local valueLabel = new("TextLabel", {
				Name = "Value",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(26, 0),
				Size = UDim2.new(1, -52, 1, 0),
				Font = Enum.Font.GothamSemibold,
				Text = "",
				TextColor3 = COLOR.textSoft,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 6,
				Parent = box,
			})
			local prev = new("TextButton", {
				Name = "Prev",
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "<",
				Font = Enum.Font.GothamBold,
				TextColor3 = ACCENT,
				TextSize = 13,
				Size = UDim2.fromOffset(26, 26),
				ZIndex = 7,
				Parent = box,
			})
			local next = new("TextButton", {
				Name = "Next",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = ">",
				Font = Enum.Font.GothamBold,
				TextColor3 = ACCENT,
				TextSize = 13,
				Size = UDim2.fromOffset(26, 26),
				ZIndex = 7,
				Parent = box,
			})
			local function refreshChoice()
				valueLabel.Text = formatSettingValue(s, m.values[s.id])
				if s.type == "color" then
					local c = colorOf(m, s.id)
					boxStroke.Color = c
					boxStroke.Transparency = 0.25
				else
					boxStroke.Color = BORDER_WHITE
					boxStroke.Transparency = 0.88
				end
			end
			local function cycle(delta)
				local count = s.type == "color" and #COLOR_PALETTE or #(s.options or {})
				if count < 1 then
					return
				end
				local idx = math.floor(m.values[s.id] or 1) + delta
				if idx < 1 then
					idx = count
				elseif idx > count then
					idx = 1
				end
				setValue(m, s.id, idx)
			end
			prev.Activated:Connect(function()
				cycle(-1)
			end)
			next.Activated:Connect(function()
				cycle(1)
			end)
			controls[s.id] = refreshChoice
			refreshChoice()
		elseif s.type == "button" then
			local button = new("TextButton", {
				Name = "Button_" .. tostring(s.id),
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -24, 0, 30),
				BackgroundColor3 = ACCENT,
				BackgroundTransparency = 0.82,
				AutoButtonColor = false,
				Text = s.label or s.id,
				Font = Enum.Font.GothamSemibold,
				TextColor3 = COLOR.text,
				TextSize = 12,
				BorderSizePixel = 0,
				ZIndex = 5,
				Parent = row,
			}, {
				new("UICorner", { CornerRadius = UDim.new(0, 8) }),
				new("UIStroke", { Color = ACCENT, Transparency = 0.45, Thickness = 1 }),
			})
			button.MouseEnter:Connect(function()
				tween(button, { BackgroundTransparency = 0.68 }, 0.12)
			end)
			button.MouseLeave:Connect(function()
				tween(button, { BackgroundTransparency = 0.82 }, 0.12)
			end)
			button.Activated:Connect(function()
				if type(s.action) == "function" then
					local ok, err = pcall(s.action, m)
					if not ok then
						warn("[Larping] Acción " .. tostring(s.id) .. ": " .. tostring(err))
					end
				end
			end)
		end

		y = y + rowH + 6
	end

	local panelHeight = y + 4
	panel.Size = UDim2.new(1, -24, 0, panelHeight)
	return panelHeight
end

toggleExpanded = function(m)
	local ui = m.ui
	if not ui then
		return
	end
	m.expandToken = (m.expandToken or 0) + 1
	local token = m.expandToken
	if m.expanded then
		m.expanded = false
		tween(ui.card, { Size = UDim2.new(1, 0, 0, CARD_BASE) }, 0.16)
		task.delay(0.18, function()
			if m.ui and token == m.expandToken and not m.expanded then
				for _, child in ipairs(m.ui.panel:GetChildren()) do
					child:Destroy()
				end
				m.ui.panel.Visible = false
				m.ui.panel.Size = UDim2.new(1, -24, 0, 0)
				m.ui.controls = {}
				m.ui.keyBtn = nil
				m.ui.keyStroke = nil
			end
		end)
	else
		m.expanded = true
		ui.panel.Visible = true
		local panelHeight = buildSettingsPanel(m)
		ui.expandedHeight = CARD_BASE + panelHeight + 10
		tween(ui.card, { Size = UDim2.new(1, 0, 0, ui.expandedHeight) }, 0.18)
		refreshCard(m)
	end
end

refreshCard = function(m, changedId)
	local ui = m.ui
	if not ui then
		return
	end
	ui.setSwitch(m.enabled, true)
	tween(ui.stroke, {
		Color = m.enabled and ACCENT or BORDER_WHITE,
		Transparency = m.enabled and 0.62 or 0.92,
	}, 0.14)
	if ui.activeBar then
		ui.activeBar.BackgroundTransparency = m.enabled and 0 or 1
	end
	if ui.starEdges then
		local fav = Favorites[m.name] == true
		styleStarIcon(ui.starEdges, fav)
	end
	if ui.keyBtn and ui.keyStroke then
		if listeningModule == m then
			ui.keyBtn.Text = "Pulsa una tecla..."
		else
			ui.keyBtn.Text = m.key ~= "" and m.key or "Asignar"
		end
		local hasKey = m.key ~= ""
		ui.keyBtn.BackgroundColor3 = hasKey and ACCENT or COLOR.field
		ui.keyBtn.BackgroundTransparency = hasKey and 0.8 or 0.25
		ui.keyStroke.Color = hasKey and ACCENT or BORDER_WHITE
		ui.keyStroke.Transparency = hasKey and 0.35 or 0.88
		ui.keyBtn.TextColor3 = hasKey and COLOR.text or COLOR.textSoft
	end
	if changedId and ui.controls and ui.controls[changedId] then
		pcall(ui.controls[changedId])
	end
end

beginListening = function(m)
	if listeningModule == m then
		listeningModule = nil
		refreshCard(m)
		return
	end
	if listeningModule then
		local prev = listeningModule
		listeningModule = nil
		refreshCard(prev)
	end
	listeningModule = m
	refreshCard(m)
end

local function createStarIcon(parent, radius)
	local edges = {}
	local inner = radius * 0.42
	local points = {}
	for i = 0, 9 do
		local ang = math.rad(-90 + i * 36)
		local r = (i % 2 == 0) and radius or inner
		points[i + 1] = { x = math.cos(ang) * r, y = math.sin(ang) * r }
	end
	for i = 1, 10 do
		local a = points[i]
		local b = points[(i % 10) + 1]
		local mx, my = (a.x + b.x) * 0.5, (a.y + b.y) * 0.5
		local len = math.sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y))
		local angle = math.deg(math.atan2(b.y - a.y, b.x - a.x))
		table.insert(edges, {
			bar = new("Frame", {
				Name = "StarEdge" .. tostring(i),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(12 + mx, 12 + my),
				Size = UDim2.fromOffset(len, 1.4),
				Rotation = angle,
				BackgroundColor3 = COLOR.textDim,
				BorderSizePixel = 0,
				ZIndex = 7,
				Parent = parent,
			}, {
				new("UICorner", { CornerRadius = UDim.new(1, 0) }),
			}),
			length = len,
		})
	end
	return edges
end

styleStarIcon = function(edges, active)
	local thick = active and 1.9 or 1.35
	local color = active and ACCENT or COLOR.textDim
	for _, edge in ipairs(edges) do
		edge.bar.Size = UDim2.fromOffset(edge.length + (active and 0.9 or 0.5), thick)
		edge.bar.BackgroundColor3 = color
	end
end

local function createModuleCard(m)
	local card = new("Frame", {
		Name = "Module_" .. m.name,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, CARD_BASE),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = listFrame,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 12) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.92, Thickness = 1 }),
	})
	local cardStroke = card:FindFirstChildOfClass("UIStroke")

	local activeBar = new("Frame", {
		Name = "ActiveBar",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0, PANEL_TOP * 0.5),
		Size = UDim2.fromOffset(3, 22),
		BackgroundColor3 = ACCENT,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = card,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local bodyHit = new("TextButton", {
		Name = "Body",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, PANEL_TOP),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 3,
		Parent = card,
	})
	local nameLabel = new("TextLabel", {
		Name = "Name",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 9),
		Size = UDim2.new(1, -100, 0, 17),
		Font = Enum.Font.GothamSemibold,
		Text = m.name,
		TextColor3 = COLOR.text,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = card,
	})
	local descLabel = new("TextLabel", {
		Name = "Desc",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 28),
		Size = UDim2.new(1, -100, 0, 14),
		Font = Enum.Font.Gotham,
		Text = m.desc,
		TextColor3 = COLOR.textMuted,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = card,
	})

	local starBtn = new("TextButton", {
		Name = "Favorite",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -68, 0, PANEL_TOP * 0.5),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 6,
		Parent = card,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 7) }),
	})
	starBtn.MouseEnter:Connect(function()
		tween(starBtn, { BackgroundTransparency = 0.92 }, 0.12)
	end)
	starBtn.MouseLeave:Connect(function()
		tween(starBtn, { BackgroundTransparency = 1 }, 0.12)
	end)
	local starEdges = createStarIcon(starBtn, 7.6)
	starBtn.Activated:Connect(function()
		Favorites[m.name] = (not Favorites[m.name]) or nil
		refreshCard(m)
		if SCHEDULE_SAVE then
			SCHEDULE_SAVE()
		end
		if UI_REFRESH_LIST then
			UI_REFRESH_LIST()
		end
	end)

	local switch, setSwitch = createSwitch(38, 20)
	switch.Position = UDim2.new(1, -12, 0, PANEL_TOP * 0.5)
	switch.Parent = card
	switch.Activated:Connect(function()
		toggleModule(m)
	end)

	local panel = new("Frame", {
		Name = "SettingsPanel",
		Position = UDim2.fromOffset(12, PANEL_TOP),
		Size = UDim2.new(1, -24, 0, 0),
		BackgroundColor3 = COLOR.panel,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 3,
		Parent = card,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.94, Thickness = 1 }),
	})

	m.ui = {
		card = card,
		stroke = cardStroke,
		setSwitch = setSwitch,
		starBtn = starBtn,
		starEdges = starEdges,
		activeBar = activeBar,
		toggleHit = bodyHit,
		body = bodyHit,
		panel = panel,
		controls = {},
		keyBtn = nil,
		keyStroke = nil,
		expandedHeight = CARD_BASE,
	}
	m.expanded = false
	m.expandToken = 0

	bodyHit.Activated:Connect(function()
		if listeningModule then
			local prev = listeningModule
			listeningModule = nil
			refreshCard(prev)
			return
		end
		toggleExpanded(m)
	end)
	card.MouseEnter:Connect(function()
		if m.ui and not m.enabled then
			tween(card, { BackgroundColor3 = COLOR.cardHover, BackgroundTransparency = 0.02 }, 0.12)
		end
	end)
	card.MouseLeave:Connect(function()
		if m.ui then
			tween(card, { BackgroundColor3 = COLOR.card, BackgroundTransparency = 0.08 }, 0.12)
		end
	end)
	refreshCard(m)
end

-- ============================================================
-- PÁGINA DE CONFIGURACIÓN
-- ============================================================
local configFrame = new("ScrollingFrame", {
	Name = "ConfigPage",
	Position = UDim2.fromOffset(0, 80),
	Size = UDim2.new(1, 0, 1, -132),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = ACCENT,
	ScrollBarImageTransparency = 0.25,
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 2,
	Parent = content,
}, {
	new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	}),
	new("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 12),
	}),
})

local function createConfigCard(order, title, subtitle)
	local card = new("Frame", {
		Name = "ConfigCard_" .. tostring(title),
		LayoutOrder = order,
		Size = UDim2.new(1, -4, 0, 56),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = configFrame,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 12) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.93, Thickness = 1 }),
	})
	new("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -32, 0, 18),
		Font = Enum.Font.GothamSemibold,
		Text = title,
		TextColor3 = COLOR.text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = card,
	})
	if subtitle then
		new("TextLabel", {
			Name = "Subtitle",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, 28),
			Size = UDim2.new(1, -32, 0, 14),
			Font = Enum.Font.Gotham,
			Text = subtitle,
			TextColor3 = COLOR.textMuted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
			Parent = card,
		})
	end

	local y = subtitle and 50 or 38
	local api = {}

	local function finishRow(rowHeight)
		y = y + rowHeight + 6
		card.Size = UDim2.new(1, -4, 0, y + 6)
	end

	function api.addButton(label, hint, tint, onClick)
		local rowHeight = 40
		local tintColor = tint or ACCENT
		local row = new("TextButton", {
			Name = "Row_" .. tostring(label),
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.new(1, -24, 0, rowHeight),
			BackgroundColor3 = COLOR.field,
			BackgroundTransparency = 0.3,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = card,
		}, {
			new("UICorner", { CornerRadius = UDim.new(0, 9) }),
			new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.92, Thickness = 1 }),
		})
		local stroke = row:FindFirstChildOfClass("UIStroke")
		new("TextLabel", {
			Name = "Label",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -280, 1, 0),
			Font = Enum.Font.GothamSemibold,
			Text = label,
			TextColor3 = COLOR.textSoft,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
			Parent = row,
		})
		new("TextLabel", {
			Name = "Hint",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(250, 16),
			Font = Enum.Font.Gotham,
			Text = hint or "",
			TextColor3 = COLOR.textDim,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
			Parent = row,
		})
		row.MouseEnter:Connect(function()
			tween(row, { BackgroundColor3 = COLOR.tab, BackgroundTransparency = 0.15 }, 0.12)
			tween(stroke, { Color = tintColor, Transparency = 0.45 }, 0.12)
		end)
		row.MouseLeave:Connect(function()
			tween(row, { BackgroundColor3 = COLOR.field, BackgroundTransparency = 0.3 }, 0.12)
			tween(stroke, { Color = BORDER_WHITE, Transparency = 0.92 }, 0.12)
		end)
		row.Activated:Connect(function()
			if type(onClick) == "function" then
				local ok, err = pcall(onClick)
				if not ok then
					warn("[Larping] Config " .. tostring(label) .. ": " .. tostring(err))
				end
			end
		end)
		finishRow(rowHeight)
		return row
	end

	function api.addInfo(label, value, valueColor)
		local rowHeight = 34
		local row = new("Frame", {
			Name = "Info_" .. tostring(label),
			Position = UDim2.fromOffset(12, y),
			Size = UDim2.new(1, -24, 0, rowHeight),
			BackgroundColor3 = COLOR.field,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = card,
		}, {
			new("UICorner", { CornerRadius = UDim.new(0, 9) }),
		})
		new("TextLabel", {
			Name = "Label",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(0.5, -16, 1, 0),
			Font = Enum.Font.Gotham,
			Text = label,
			TextColor3 = COLOR.textMuted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
			Parent = row,
		})
		local valueLabel = new("TextLabel", {
			Name = "Value",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.new(0.5, -16, 1, 0),
			Font = Enum.Font.GothamSemibold,
			Text = value or "",
			TextColor3 = valueColor or COLOR.textSoft,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 4,
			Parent = row,
		})
		finishRow(rowHeight)
		return valueLabel
	end

	return api
end

local function refreshAllCards()
	for _, m in ipairs(Modules) do
		if m.ui then
			refreshCard(m)
			for _, fn in pairs(m.ui.controls or {}) do
				pcall(fn)
			end
		end
	end
	if UI_REFRESH_LIST then
		pcall(UI_REFRESH_LIST)
	end
end

local function teleportToServer(jobId)
	if type(jobId) ~= "string" or jobId == "" then
		NOTIFY("No se encontró un servidor disponible", DANGER)
		return
	end
	local ok, err = pcall(function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LocalPlayer)
	end)
	if ok then
		NOTIFY("Reconectando al servidor...", ACCENT)
	else
		NOTIFY("No se pudo teleportar", DANGER)
		warn("[Larping] Teleport: " .. tostring(err))
	end
end

local function hopServer()
	if not hasHttpGet then
		NOTIFY("Tu executor no permite HttpGet", DANGER)
		return
	end
	NOTIFY("Buscando servidores...", ACCENT)
	local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
	local ok, raw = pcall(function()
		return game:HttpGet(url)
	end)
	if not ok or type(raw) ~= "string" then
		NOTIFY("No se pudo consultar la lista de servidores", DANGER)
		return
	end
	local decoded = safeCall(function()
		return HttpService:JSONDecode(raw)
	end)
	local servers = type(decoded) == "table" and decoded.data or nil
	if type(servers) ~= "table" then
		NOTIFY("Respuesta inválida del servidor", DANGER)
		return
	end
	local candidates = {}
	for _, info in ipairs(servers) do
		if type(info) == "table" and type(info.id) == "string" and info.id ~= game.JobId then
			local playing = tonumber(info.playing) or 0
			local maxPlayers = tonumber(info.maxPlayers) or 100
			if playing < maxPlayers then
				table.insert(candidates, info.id)
			end
		end
	end
	if #candidates == 0 then
		NOTIFY("No hay otros servidores disponibles", DANGER)
		return
	end
	local chosen = candidates[math.random(1, #candidates)]
	teleportToServer(chosen)
end

local function copyJobId()
	if not hasClipboard then
		NOTIFY("Tu executor no permite copiar al portapapeles", DANGER)
		return
	end
	local ok = pcall(function()
		setclipboard(game.JobId)
	end)
	if ok then
		NOTIFY("Job ID copiado: " .. tostring(game.JobId), SUCCESS)
	else
		NOTIFY("No se pudo copiar el Job ID", DANGER)
	end
end

local configActions = createConfigCard(1, "Configuración", "Guarda o restaura módulos, ajustes y teclas")
configActions.addButton("Guardar configuración", "Escribe Larping/config.json", SUCCESS, function()
	saveConfig(false)
end)
configActions.addButton("Cargar configuración", "Aplica el archivo guardado", ACCENT, function()
	if loadConfig(true) then
		refreshAllCards()
	end
end)
configActions.addButton("Restablecer todo", "Desactiva módulos y valores por defecto", DANGER, function()
	resetAll()
	refreshAllCards()
end)

local configServer = createConfigCard(2, "Servidor", "Reconéctate o salta a otra partida del mismo juego")
configServer.addButton("Rejoin", "Vuelve a esta misma partida", ACCENT, function()
	teleportToServer(game.JobId)
end)
configServer.addButton("Server Hop", "Entra a otro servidor público", ACCENT, function()
	task.spawn(hopServer)
end)
configServer.addButton("Copiar Job ID", tostring(game.JobId), COLOR.textSoft, copyJobId)

local configInfo = createConfigCard(3, "Información", "Datos del cliente y del entorno actual")
configInfo.addInfo("Versión", "Larping v" .. VERSION, ACCENT)
configInfo.addInfo("Executor", executorName, COLOR.textSoft)
configInfo.addInfo("Módulos", tostring(#Modules) .. " en " .. tostring(#CATEGORY_ORDER) .. " categorías", COLOR.textSoft)
configInfo.addInfo("Interfaz", "Estilo Larp Client · 2 columnas", COLOR.textSoft)
configInfo.addInfo("Menú", "RightShift", COLOR.textSoft)
configInfo.addInfo("Ventana", "Arrastra desde la barra superior", COLOR.textSoft)
configInfo.addInfo("Cursor", "Estrella de 6 puntas fija (Israel mode)", ACCENT)
if hasWriteFile then
	configInfo.addInfo("Configuración", CONFIG_PATH, COLOR.textSoft)
else
	configInfo.addInfo("Configuración", "Sin soporte de archivos", COLOR.textMuted)
end

-- ============================================================
-- LISTA DE MÓDULOS, BÚSQUEDA Y NAVEGACIÓN
-- ============================================================
local cardOrder = 0
for _, m in ipairs(Modules) do
	cardOrder = cardOrder + 1
	createModuleCard(m)
end

local function refreshModuleList()
	local query = string.lower(searchText)
	local isSearch = query ~= ""
	local isConfig = (not isSearch) and currentCategory == "Config"
	local isFavorites = (not isSearch) and currentCategory == "Favoritos"
	configFrame.Visible = isConfig
	listFrame.Visible = not isConfig

	local shown = 0
	for _, m in ipairs(Modules) do
		if m.ui then
			local show = false
			if isSearch then
				local haystack = string.lower(m.name .. " " .. m.desc .. " " .. m.category)
				show = string.find(haystack, query, 1, true) ~= nil
			elseif isFavorites then
				show = Favorites[m.name] == true
			elseif not isConfig then
				show = m.category == currentCategory
			end
			m.ui.card.Visible = show
			if show then
				shown = shown + 1
				m.ui.card.LayoutOrder = math.floor((shown + 1) / 2)
				m.ui.card.Parent = (shown % 2 == 1) and colLeft or colRight
			end
		end
	end

	emptyLabel.Visible = (not isConfig) and shown == 0
	if isFavorites and shown == 0 then
		emptyLabel.Text = "Aún no tienes favoritos: pulsa la estrella de una tarjeta"
	elseif isSearch then
		emptyLabel.Text = "Sin coincidencias para \"" .. searchText .. "\""
	else
		emptyLabel.Text = "No hay módulos en esta categoría"
	end

	if isSearch then
		eyebrowLabel.Text = "BÚSQUEDA"
		titleLabel.Text = "Resultados"
		descLabel.Text = "Coincidencias para \"" .. searchText .. "\""
		countChip.Visible = true
		countChipLabel.Text = shown == 1 and "1 encontrado" or (tostring(shown) .. " encontrados")
	elseif isConfig then
		eyebrowLabel.Text = "SISTEMA"
		titleLabel.Text = "Config"
		descLabel.Text = "Guarda tus ajustes, reconéctate o cambia de servidor"
		countChip.Visible = false
	elseif isFavorites then
		eyebrowLabel.Text = "FAVORITOS"
		titleLabel.Text = "Favoritos"
		descLabel.Text = "Módulos marcados con la estrella"
		countChip.Visible = true
		countChipLabel.Text = shown == 1 and "1 módulo" or (tostring(shown) .. " módulos")
	else
		local cat = Categories[currentCategory]
		eyebrowLabel.Text = string.upper(currentCategory)
		titleLabel.Text = cat and cat.title or currentCategory
		descLabel.Text = cat and cat.desc or ""
		countChip.Visible = true
		countChipLabel.Text = shown == 1 and "1 módulo" or (tostring(shown) .. " módulos")
	end

	updateNavActive()
end
UI_REFRESH_LIST = refreshModuleList

local function cancelListening()
	if listeningModule then
		local prev = listeningModule
		listeningModule = nil
		refreshCard(prev)
	end
end

selectCategory = function(catName)
	cancelListening()
	currentCategory = catName
	if searchBox.Text ~= "" then
		searchBox.Text = ""
	end
	searchText = ""
	refreshModuleList()
end

-- ============================================================
-- CURSOR: ESTRELLA DE SEIS PUNTAS (MAGEN DAVID) GIRATORIA
-- ============================================================
local CURSOR_RADIUS = 7
local CURSOR_THICK = 1.6
local CURSOR_EDGE = CURSOR_RADIUS * math.sqrt(3)

local cursorGui = new("ScreenGui", {
	Name = "LarpingCursor",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 1000000,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = true,
	Parent = uiParent,
})

local cursorRoot = new("Frame", {
	Name = "Cursor",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.fromOffset(0, 0),
	BackgroundTransparency = 1,
	ZIndex = 2,
	Parent = cursorGui,
})

-- Sombra oscura detrás de la estrella para que se lea en fondos claros
new("Frame", {
	Name = "Shadow",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.fromOffset(CURSOR_RADIUS * 2 + 3, CURSOR_RADIUS * 2 + 3),
	BackgroundColor3 = Color3.fromRGB(0, 0, 0),
	BackgroundTransparency = 0.72,
	BorderSizePixel = 0,
	ZIndex = 1,
	Parent = cursorRoot,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

local cursorStars = {}
local cursorIndex = 0
for triangle = 0, 1 do
	local startAngle = math.rad(-90 + triangle * 60)
	for edge = 0, 2 do
		local a1 = startAngle + edge * (math.pi * 2 / 3)
		local a2 = a1 + (math.pi * 2 / 3)
		local x1, y1 = math.cos(a1) * CURSOR_RADIUS, math.sin(a1) * CURSOR_RADIUS
		local x2, y2 = math.cos(a2) * CURSOR_RADIUS, math.sin(a2) * CURSOR_RADIUS
		local midX, midY = (x1 + x2) * 0.5, (y1 + y2) * 0.5
		local edgeAngle = math.deg(math.atan2(y2 - y1, x2 - x1))
		cursorIndex = cursorIndex + 1
		local shadowBar = new("Frame", {
			Name = "StarShadow" .. tostring(cursorIndex),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(midX, midY),
			Size = UDim2.fromOffset(CURSOR_EDGE + 1.6, CURSOR_THICK + 1.8),
			Rotation = edgeAngle,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = cursorRoot,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local bar = new("Frame", {
			Name = "StarEdge" .. tostring(cursorIndex),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(midX, midY),
			Size = UDim2.fromOffset(CURSOR_EDGE, CURSOR_THICK),
			Rotation = edgeAngle,
			BackgroundColor3 = Color3.fromRGB(248, 250, 255),
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = cursorRoot,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		cursorStars[cursorIndex] = {
			bar = bar,
			shadowBar = shadowBar,
			baseRotation = edgeAngle,
		}
	end
end
new("Frame", {
	Name = "Core",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(0, 0),
	Size = UDim2.fromOffset(3.5, 3.5),
	Rotation = 45,
	BackgroundColor3 = ACCENT,
	BorderSizePixel = 0,
	ZIndex = 4,
	Parent = cursorRoot,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 1) }),
})

local cursorAngle = 0
local logoAngle = 0
local cursorHiddenByUs = false
local dragState = { active = false }
local israelMode = true
local larpPreset = false
local presetSaved = nil
local PRESET_MODULES = { "Fullbright", "ESP", "Tracers", "Nametags", "Chams", "Jump Effects", "Cuernos" }

local function isPointInside(guiObject, position)
	if not guiObject then
		return false
	end
	local absPos = guiObject.AbsolutePosition
	local absSize = guiObject.AbsoluteSize
	if not absPos or not absSize then
		return false
	end
	return position.X >= absPos.X
		and position.X <= absPos.X + absSize.X
		and position.Y >= absPos.Y
		and position.Y <= absPos.Y + absSize.Y
end

-- ============================================================
-- ABRIR / CERRAR MENÚ, CURSOR Y BLUR
-- ============================================================
local windowToken = 0

local function applyGuiState(open, instant)
	windowToken = windowToken + 1
	local token = windowToken
	guiOpen = open == true
	if not guiOpen then
		dragState.active = false
	end

	if guiOpen then
		if instant then
			backdrop.Visible = true
			backdrop.BackgroundTransparency = 0.42
			window.Visible = true
			window.GroupTransparency = 0
			BlurEffect.Size = 16
		else
			backdrop.Visible = true
			backdrop.BackgroundTransparency = 1
			tween(backdrop, { BackgroundTransparency = 0.42 }, 0.18)
			window.Visible = true
			window.GroupTransparency = 0.4
			tween(window, { GroupTransparency = 0 }, 0.18)
			tween(BlurEffect, { Size = 16 }, 0.2)
		end
	else
		cancelListening()
		if instant then
			window.Visible = false
			window.GroupTransparency = 1
			backdrop.Visible = false
			backdrop.BackgroundTransparency = 1
			BlurEffect.Size = 0
		else
			tween(window, { GroupTransparency = 1 }, 0.14)
			tween(backdrop, { BackgroundTransparency = 1 }, 0.14)
			tween(BlurEffect, { Size = 0 }, 0.2)
			task.delay(0.16, function()
				if token == windowToken and not guiOpen then
					window.Visible = false
					backdrop.Visible = false
				end
			end)
		end
	end

	local cross = ModuleByName["Crosshair"]
	if cross and cross.gui then
		cross.gui.Visible = not guiOpen
	end
	if REFRESH_CURSOR then
		REFRESH_CURSOR()
	end
end

local function toggleGui(force)
	local target = force
	if target == nil then
		target = not guiOpen
	end
	if target == guiOpen then
		return
	end
	applyGuiState(target, false)
end

-- ============================================================
-- EVENTOS DE INTERFAZ Y ATAJOS
-- ============================================================
window.Active = true
UI_REFRESH_CARD = function(m, changedId)
	refreshCard(m, changedId)
end

closeButton.Activated:Connect(function()
	toggleGui(false)
end)
backdrop.Activated:Connect(function()
	toggleGui(false)
end)

local searchConn = searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	searchText = searchBox.Text
	refreshModuleList()
end)

-- Cursor estrella: permanente mientras Israel mode esté activo.
-- Oculta el cursor del sistema y dibuja la estrella giratoria encima.
local function updateCursorMode()
	local cross = ModuleByName["Crosshair"]
	local hideSystem = israelMode or (cross ~= nil and cross.enabled == true)
	pcall(function()
		UserInputService.MouseIconEnabled = not hideSystem
	end)
	cursorHiddenByUs = hideSystem
	cursorGui.Enabled = israelMode
end
REFRESH_CURSOR = updateCursorMode

-- Bucle del cursor giratorio y del logo animado
local cursorConn = RunService.RenderStepped:Connect(function(dt)
	local cross = ModuleByName["Crosshair"]
	local hide = israelMode or (cross ~= nil and cross.enabled == true)
	if hide then
		if UserInputService.MouseIconEnabled then
			pcall(function()
				UserInputService.MouseIconEnabled = false
			end)
		end
		cursorHiddenByUs = true
	elseif cursorHiddenByUs then
		pcall(function()
			UserInputService.MouseIconEnabled = true
		end)
		cursorHiddenByUs = false
	end
	local mousePos = Vector2.new(0, 0)
	pcall(function()
		mousePos = UserInputService:GetMouseLocation()
	end)
	cursorRoot.Position = UDim2.fromOffset(mousePos.X, mousePos.Y)
	if israelMode then
		cursorAngle = (cursorAngle + dt * 150) % 360
		for _, entry in ipairs(cursorStars) do
			local rot = entry.baseRotation + cursorAngle
			entry.bar.Rotation = rot
			entry.shadowBar.Rotation = rot
		end
	end
	logoAngle = (logoAngle + dt * 40) % 360
	for i = 1, #brandBars do
		brandBars[i].bar.Rotation = brandBars[i].baseRotation + logoAngle
	end
end)

-- Pie: Israel mode (cursor estrella) y Larp Preset
local function applyIsraelMode(on)
	israelMode = on == true
	setIsraelSwitch(israelMode, true)
	updateCursorMode()
end
applyIsraelMode(true)
israelSwitch.Activated:Connect(function()
	applyIsraelMode(not israelMode)
end)

local function applyLarpPreset(on)
	on = on == true
	if on then
		presetSaved = {}
		for _, m in ipairs(Modules) do
			presetSaved[m.name] = m.enabled == true
		end
		for _, name in ipairs(PRESET_MODULES) do
			local m = ModuleByName[name]
			if m and not m.enabled then
				setEnabled(m, true, false)
			end
		end
		NOTIFY("Preset Larp aplicado", ACCENT)
	else
		if presetSaved then
			for _, m in ipairs(Modules) do
				local was = presetSaved[m.name] == true
				if m.enabled ~= was then
					setEnabled(m, was, false)
				end
			end
		end
		presetSaved = nil
		NOTIFY("Preset Larp desactivado", COLOR.textMuted)
	end
	larpPreset = on
	setPresetSwitch(larpPreset, true)
end
presetSwitch.Activated:Connect(function()
	applyLarpPreset(not larpPreset)
end)

-- Arrastrar la ventana desde la barra superior (ratón y táctil)
local dragConns = {}
for _, handle in ipairs({ brandBox, topStrip }) do
	handle.Active = true
	table.insert(dragConns, handle.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if not guiOpen or dragState.active then
			return
		end
		if UserInputService:GetFocusedTextBox() then
			return
		end
		if isPointInside(closeButton, input.Position) then
			return
		end
		dragState.active = true
		dragState.startMouse = input.Position
		dragState.startTopLeft = window.AbsolutePosition
		dragState.size = window.AbsoluteSize
	end))
end

local dragConnChange = UserInputService.InputChanged:Connect(function(input)
	if not dragState.active then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local scale = hubScale and hubScale.Scale or 1
	local delta = (input.Position - dragState.startMouse) / scale
	local cam = getCamera()
	local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
	local size = dragState.size or Vector2.new(WINDOW_W * scale, WINDOW_H * scale)
	local topLeft = dragState.startTopLeft or Vector2.new(0, 0)
	local maxX = math.max(0, vp.X / scale - size.X / scale)
	local maxY = math.max(0, vp.Y / scale - size.Y / scale)
	local x = clampNumber(topLeft.X / scale + delta.X, 0, maxX)
	local y = clampNumber(topLeft.Y / scale + delta.Y, 0, maxY)
	window.Position = UDim2.fromOffset(x + (size.X / scale) * 0.5, y + (size.Y / scale) * 0.5)
end)

local dragConnEnd = UserInputService.InputEnded:Connect(function(input)
	if not dragState.active then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragState.active = false
	end
end)

local inputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
	local keyCode = input.KeyCode

	if listeningModule then
		local target = listeningModule
		if keyCode == Enum.KeyCode.Unknown then
			return
		end
		if keyCode == Enum.KeyCode.RightShift then
			showToast("RightShift está reservado para el menú", DANGER)
			return
		end
		listeningModule = nil
		if keyCode == Enum.KeyCode.Escape then
			refreshCard(target)
			return
		end
		if keyCode == Enum.KeyCode.Backspace or keyCode == Enum.KeyCode.Delete then
			target.key = ""
			refreshCard(target)
			if SCHEDULE_SAVE then
				SCHEDULE_SAVE()
			end
			showToast(target.name .. ": tecla eliminada", COLOR.textMuted)
			return
		end
		target.key = keyCode.Name
		refreshCard(target)
		if SCHEDULE_SAVE then
			SCHEDULE_SAVE()
		end
		showToast(target.name .. " → " .. keyCode.Name, ACCENT)
		return
	end

	if keyCode == Enum.KeyCode.Unknown then
		return
	end

	if keyCode == Enum.KeyCode.RightShift then
		local focused = UserInputService:GetFocusedTextBox()
		if focused and focused ~= searchBox then
			return
		end
		toggleGui()
		return
	end

	if gameProcessed then
		return
	end
	if UserInputService:GetFocusedTextBox() then
		return
	end

	local keyName = keyCode.Name
	for _, m in ipairs(Modules) do
		if m.key ~= "" and m.key == keyName then
			setEnabled(m, not m.enabled, true)
		end
	end
end)

-- ============================================================
-- API PÚBLICA, INICIO Y DESCARGA
-- ============================================================
local function unloadLarping()
	cancelListening()
	SCHEDULE_SAVE = nil
	for _, m in ipairs(Modules) do
		if m.enabled then
			pcall(setEnabled, m, false, false)
		end
	end
	if inputConn then
		pcall(function()
			inputConn:Disconnect()
		end)
		inputConn = nil
	end
	if searchConn then
		pcall(function()
			searchConn:Disconnect()
		end)
		searchConn = nil
	end
	if cursorConn then
		pcall(function()
			cursorConn:Disconnect()
		end)
		cursorConn = nil
	end
	for _, conn in ipairs(dragConns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(dragConns)
	if dragConnChange then
		pcall(function()
			dragConnChange:Disconnect()
		end)
		dragConnChange = nil
	end
	if dragConnEnd then
		pcall(function()
			dragConnEnd:Disconnect()
		end)
		dragConnEnd = nil
	end
	pcall(function()
		cursorGui:Destroy()
	end)
	pcall(function()
		gui:Destroy()
	end)
	pcall(function()
		toastGui:Destroy()
	end)
	pcall(function()
		BlurEffect:Destroy()
	end)
	pcall(function()
		UserInputService.MouseIconEnabled = true
	end)
	cursorHiddenByUs = false
	REFRESH_CURSOR = function() end
	if type(getgenv) == "function" then
		getgenv().Larping = nil
	end
end

local api = {}
api.version = VERSION
function api.toggle(name, state)
	local m = ModuleByName[name]
	if not m then
		return false
	end
	if state == nil then
		setEnabled(m, not m.enabled, false)
	else
		setEnabled(m, state == true, false)
	end
	return m.enabled
end
function api.isEnabled(name)
	local m = ModuleByName[name]
	return m ~= nil and m.enabled == true
end
function api.getModules()
	local names = {}
	for _, m in ipairs(Modules) do
		table.insert(names, m.name)
	end
	return names
end
function api.getModule(name)
	return ModuleByName[name]
end
function api.getSettings(name)
	local m = ModuleByName[name]
	if not m then
		return nil
	end
	local copy = {}
	for id, value in pairs(m.values) do
		copy[id] = value
	end
	return copy
end
function api.setSetting(name, id, value)
	local m = ModuleByName[name]
	if not m then
		return false
	end
	setValue(m, id, value)
	return true
end
function api.saveConfig()
	return saveConfig(false)
end
function api.loadConfig()
	local ok = loadConfig(true)
	if ok then
		refreshAllCards()
	end
	return ok
end
function api.reset()
	resetAll()
	refreshAllCards()
end
function api.open()
	if not guiOpen then
		toggleGui(true)
	end
end
function api.close()
	if guiOpen then
		toggleGui(false)
	end
end
function api.unload()
	unloadLarping()
end

SCHEDULE_SAVE = scheduleSave
if type(getgenv) == "function" then
	getgenv().Larping = api
end

applyGuiState(false, true)
selectCategory("Combate")
task.delay(0.4, function()
	showToast("Larping v" .. VERSION .. " cargado · RightShift para abrir", ACCENT)
end)

return api
