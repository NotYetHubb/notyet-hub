--[[
	Not Yet. Hub v5.8 — Interfaz renovada + panel Private para Owner
	============================================================
	Novedades de v5.8:
	  • La tarjeta de Rancheria en Scripts ahora ejecuta la versión con
	    la interfaz de Not Yet. (sin keysystem y sin pestaña de Scripts)
	    alojada en GitHub, a través de RancheriaLoader.lua: al pulsarla
	    se descarga y abre la última Rancheria.lua del repositorio.
	    Las funciones del script original se conservan en 7 pestañas
	    (Inicio, Zonas, Movimiento, Cámara, Visuals, Jugadores y Skill).
	Novedades de v5.7:
	  • Keysystem de Junkie integrado al inicio del script (bloque original
	    sin cambios): el hub espera a que la clave sea válida antes de
	    abrirse; si se cierra la ventana sin validar, no se abre el hub.
	  • Pestaña Info renovada: explica qué contiene el hub (interfaz,
	    scripts, Private, rangos y extras) y muestra una tarjeta con los
	    detalles técnicos (versión, executor, atajo, scripts, actualización
	    y keysystem). El contenido se puede desplazar con la rueda.
	Novedades de v5.6:
	  • El gatito giratorio de la esquina superior izquierda ahora se ve
	    redondo (recorte circular con UICorner) en lugar de cuadrado.
	Novedades de v5.5:
	  • Actualización automática remota: si configuras AUTO_UPDATE_URL con
	    la URL de texto plano del NotYetHub.lua más reciente, cada vez que
	    alguien ejecute el hub se descarga esa URL y, si su HUB_VERSION es
	    mayor, se ejecuta la versión nueva sola (sin cambiar el script que
	    tienen). Si la URL falla o no hay versión nueva, sigue con la copia
	    local. Los compradores tienen que recibir esta v5.5 una sola vez.
	Novedades de v5.4:
	  • Los mensajes del panel Private llegan en tiempo real por WebSocket
	    (wss://ntfy.sh/<topic>/ws) si el executor lo permite; si no, se
	    usa el modo polling cada ~11 s como respaldo. Los comandos ya no
	    tardan 6-8 s ni se ignoran por tener el reloj desajustado: ahora
	    se tiene en cuenta la hora del servidor ntfy.
	  • Se reduce el número de peticiones y mensajes a ntfy.sh (latido de
	    presencia cada 15 min) para evitar bloqueos por límite diario.
	  • El pie del panel Private indica si estás en tiempo real o en modo
	    polling y avisa si ntfy.sh rechaza el envío.
	Novedades de v5.3:
	  • Al pulsar a un jugador en la lista de Private se abre su panel de
	    comandos: Traer, Que se una a mí, Unirse a su servidor, Ir,
	    Congelar / Descongelar, Matar, Cerrar hub y Kick.
	  • "Congelar" inmoviliza al jugador en su sitio (su cliente ancla su
	    personaje) y "Matar" acaba con su personaje; ambos funcionan en
	    cualquier servidor. Pasar el cursor por cada comando explica qué
	    hace y los que no aplican (por ejemplo "Ir" si está en otro
	    servidor) aparecen desactivados.
	Novedades de v5.2:
	  • Al detectar que eres Owner, el hub se abre directamente en la
	    pestaña "Private" (ventana de comandos de Owner).
	  • Los jugadores se detectan en TODOS los juegos y servidores, no
	    solo en el actual: cada cliente anuncia su JobId y PlaceId.
	  • Nuevos comandos entre servidores: "Unirse" (entras al servidor
	    del jugador, sea del juego que sea) y "Traer" (si está en tu
	    servidor lo mueve a tu lado; si está en otro servidor o juego,
	    su cliente se teletransporta a tu servidor). "Ir", "Cerrar hub"
	    y "Kick" siguen disponibles. Se muestra el nombre del juego del
	    jugador cuando está en otro juego.
	Novedades de v5.1:
	  • Pestaña "Private" (solo rango Owner): lista en tiempo real a los
	    jugadores que están usando el hub (aunque estén en otro servidor)
	    y permite administrarlos: Traer, Ir, Cerrar hub y Kick.
	    Funciona con un relay público gratuito de ntfy.sh; todos los
	    usuarios deben ejecutar este mismo hub con el mismo PRIVATE_TOPIC.
	  • Los Owner son inmunes a los comandos y solo se aceptan comandos
	    enviados por un Owner configurado en RankConfig.
	Cambios principales respecto a v4.9:
	  • Diseño más limpio y profesional: paleta unificada, tarjetas,
	    chips de estado, avatar del jugador y mejor jerarquía visual.
	  • Detección del executor (identifyexecutor, getexecutorname y
	    firmas clásicas como KRNL_LOADED, syn, fluxus...). Se muestra
	    en la tarjeta principal y en la pestaña Info.
	  • Pestaña Info con el logo de Discord y "discord.gg/2xRzcdb9jS"
	    al lado; al hacer clic se copia la invitación.
	  • Pestaña Scripts con buscador, icono real de cada juego y, al
	    pasar el cursor, visitas totales + jugadores activos (API de
	    Roblox). Sin emojis: pestañas solo con texto y sidebar translúcida.
	  • Reloj en formato de 12 horas (a. m. / p. m.), cursor clásico en
	    cruz, gatito de fondo más visible y logo giratorio sin recuadro.
	  • Animaciones al cambiar de pestaña, pop al hacer clic, pulso del
	    cursor y escala adaptable a la pantalla.
	  • Soporte para gethui() con fallback a CoreGui / PlayerGui y
	    limpieza del hub, blur y cursor al destruirse.
	============================================================
	Atajo: RightShift abre / cierra el hub.
--]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- CONFIGURACIÓN GENERAL
-- ============================================================
local HUB_VERSION = "5.8"
local DISCORD_INVITE = "discord.gg/2xRzcdb9jS"
local DISCORD_LINK = "https://" .. DISCORD_INVITE
local DISCORD_ICON = "rbxassetid://140153179015797" -- icono de Discord

local FRAME_WIDTH = 760
local FRAME_HEIGHT = 408
local SIDEBAR_WIDTH = 210
local BLUR_SIZE = 12

-- Panel Private (solo Owner): sala compartida en ntfy.sh (relay público gratuito).
-- Cambia PRIVATE_TOPIC y PRIVATE_TOKEN por cadenas aleatorias tuyas (solo letras
-- y números) y usa los MISMOS valores en el hub de todos tus usuarios. Quien
-- conozca el topic puede leer los mensajes y los comandos, así que no lo
-- compartas fuera de tu grupo.
-- ntfy.sh limita las peticiones (60 seguidas y después 1 cada 5 s) y a 250
-- mensajes publicados al día por IP. Por eso, si el executor permite WebSocket,
-- nos suscribimos con UNA conexión (wss://ntfy.sh/<topic>/ws) y recibimos todo
-- al instante; el HTTP solo se usa para publicar (presencia y comandos).
-- Si no hay WebSocket, se consulta cada ~11 s (modo polling), un ritmo seguro
-- incluso con varios clientes detrás de la misma IP. La presencia se anuncia al
-- entrar, al salir y con un latido cada 15 min; si alguien cierra el juego de
-- golpe puede seguir apareciendo "en línea" hasta 40 min.
local PRIVATE_TOPIC = "nyh-private-9c4e2a7b1f6d8035"
local PRIVATE_TOKEN = "nyhtoken9c4e2a7b1f6d8035"
local PRIVATE_POLL_INTERVAL = 11 -- solo modo polling: cada cuánto se consultan jugadores y comandos (segundos)
local PRIVATE_POLL_MAX_BACKOFF = 40 -- solo modo polling: espera máxima si falla la conexión (segundos)
local PRIVATE_HEARTBEAT_INTERVAL = 900 -- cada cuánto se reanuncia tu presencia (15 min)
local PRIVATE_USER_TTL = 2400 -- segundos sin señal para considerar offline a alguien (40 min)
local PRIVATE_COMMAND_TTL = 60 -- comandos más viejos que esto (según la hora del servidor ntfy) se ignoran
local PRIVATE_LOOKBACK = 2460 -- segundos de historial que se consultan al iniciar (~41 min)

-- Actualización automática remota: pega aquí la URL de texto plano (raw) donde
-- subas el NotYetHub.lua más reciente. Ejemplos:
--   Pastebin: https://pastebin.com/raw/TU_ID   (edita el paste, la URL no cambia)
--   GitHub:   https://raw.githubusercontent.com/usuario/repo/rama/NotYetHub.lua
-- Cada vez que alguien ejecute el hub, se descarga esta URL; si dentro hay un
-- HUB_VERSION mayor que el de la copia local, se ejecuta la versión nueva sola.
-- Si la URL falla, no hay versión nueva o no es un hub válido, se usa la copia
-- local sin interrumpir nada. Déjalo en "" para desactivar la actualización
-- automática. IMPORTANTE: al subir una versión nueva, sube también HUB_VERSION
-- (por ejemplo "5.6") y conserva esta misma URL dentro del archivo.
local AUTO_UPDATE_URL = "https://raw.githubusercontent.com/NotYetHubb/notyet-hub/main/NotYetHub.lua"

-- ============================================================
-- ACTUALIZACIÓN AUTOMÁTICA (v5.5)
-- ============================================================
-- [AUTO-UPDATE:INICIO]
local function parseHubVersion(source)
	if type(source) ~= "string" then
		return nil
	end
	local version = string.match(source, 'HUB_VERSION%s*=%s*"([%d%.]+)"')
		or string.match(source, "HUB_VERSION%s*=%s*'([%d%.]+)'")
	return version
end

local function isNewerHubVersion(candidate, current)
	local function split(value)
		local parts = {}
		for number in string.gmatch(value, "%d+") do
			parts[#parts + 1] = tonumber(number) or 0
		end
		return parts
	end
	local a, b = split(candidate), split(current)
	for index = 1, math.max(#a, #b) do
		local left, right = a[index] or 0, b[index] or 0
		if left ~= right then
			return left > right
		end
	end
	return false
end

local function getUpdateEnv()
	local env = nil
	pcall(function()
		if type(getgenv) == "function" then
			env = getgenv()
		end
	end)
	return env
end

local function tryRemoteUpdate()
	if AUTO_UPDATE_URL == "" or type(loadstring) ~= "function" then
		return false
	end
	-- Si acabamos de ejecutar una versión descargada, su propia copia ya está
	-- al día: no hace falta volver a descargar la misma URL.
	local env = getUpdateEnv()
	if env and env.__NYH_JUST_UPDATED == HUB_VERSION then
		env.__NYH_JUST_UPDATED = nil
		return false
	end
	local canHttpGet = false
	pcall(function()
		canHttpGet = type(game.HttpGet) == "function"
	end)
	if not canHttpGet then
		return false
	end
	local separator = string.find(AUTO_UPDATE_URL, "?", 1, true) and "&" or "?"
	local url = AUTO_UPDATE_URL .. separator .. "_nyh=" .. tostring(os.time())
	local ok, source = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not ok or type(source) ~= "string" then
		warn("[NotYetHub] No se pudo comprobar la actualización: " .. tostring(source))
		return false
	end
	if #source < 10000 or string.find(source, "Not Yet. Hub", 1, true) == nil then
		warn("[NotYetHub] La URL de actualización no devolvió el hub (revisa que sea el enlace /raw/)")
		return false
	end
	local remoteVersion = parseHubVersion(source)
	if not remoteVersion then
		warn("[NotYetHub] La versión remota no tiene HUB_VERSION")
		return false
	end
	if not isNewerHubVersion(remoteVersion, HUB_VERSION) then
		return false
	end
	local chunk, compileError = loadstring(source)
	if not chunk then
		warn("[NotYetHub] La actualización v" .. remoteVersion .. " no compila: " .. tostring(compileError))
		return false
	end
	if env then
		env.__NYH_JUST_UPDATED = remoteVersion
	end
	local runOk, runError = pcall(chunk)
	if env and env.__NYH_JUST_UPDATED == remoteVersion then
		env.__NYH_JUST_UPDATED = nil
	end
	if runOk then
		return true
	end
	warn("[NotYetHub] Error al iniciar la actualización v" .. remoteVersion .. ": " .. tostring(runError))
	return false
end
-- [AUTO-UPDATE:FIN]

if tryRemoteUpdate() then
	return
end

-- ============================================================
-- KEYSYSTEM DE JUNKIE (bloque original, sin cambios)
-- ============================================================
-- Docs  -- https://github.com/Cobruhehe/expert-octo-doodle
local Arqel = loadstring(game:HttpGet("https://cdn.jnkie.com/arquelui.lua"))()

Arqel.Appearance.Title = "Junkie"
Arqel.Appearance.Icon = "rbxassetid://134697043118282"
Arqel.Links.Discord = "Discord.gg/jnkie"
Arqel.Storage.FileName = "Jnkie_key"
-- Arqel.Options.KeylessUI = true

Arqel.Theme.Accent = Color3.fromRGB(110, 60, 255)
Arqel.Theme.AccentHover = Color3.fromRGB(130, 90, 255)
Arqel.Theme.Background = Color3.fromRGB(10, 10, 20)
Arqel.Theme.Header = Color3.fromRGB(15, 15, 30)
Arqel.Theme.Input = Color3.fromRGB(20, 20, 40)
Arqel.Theme.Text = Color3.fromRGB(255, 255, 255)
Arqel.Theme.TextDim = Color3.fromRGB(160, 160, 200)
Arqel.Theme.Success = Color3.fromRGB(0, 220, 180)
Arqel.Theme.Error = Color3.fromRGB(255, 70, 90)
Arqel.Theme.StatusIdle = Color3.fromRGB(120, 100, 200)

Arqel.Shop = {
    Enabled = true,
    Icon = "",
    Title = "Get Premium",
    Subtitle = "Instant delivery • 24/7 support",
    ButtonText = "Buy",
    Link = "jnkie.com"
}

Arqel:LaunchJunkie({
    Service = "NotYethub",
    Identifier = "1253973",
    Provider = "NotYet"
})

Config = {
    api = "c10ece25-8553-4e19-9ce9-c9de4fc420ff",
    service = "NotYethub",
    provider = "NotYet"
}

-- El keysystem de Junkie abre su interfaz y regresa de inmediato; esperamos a
-- que la clave quede validada antes de cargar el hub. Si se cierra la ventana
-- sin validar, el script termina sin abrir el hub.
while true do
	local scriptKey = getgenv().SCRIPT_KEY
	if scriptKey == "_CLOSED_" or getgenv().ArqelClosed then
		return
	end
	if scriptKey ~= nil and scriptKey ~= "" then
		break
	end
	task.wait(0.1)
end

-- Paleta de colores
local NEON_COLOR = Color3.fromRGB(0, 220, 255)
local SNOW_COLOR = Color3.fromRGB(235, 243, 255)
local SUCCESS_COLOR = Color3.fromRGB(64, 214, 142)
local DANGER_COLOR = Color3.fromRGB(255, 86, 104)
local BORDER_WHITE = Color3.fromRGB(255, 255, 255)
local DISCORD_BLURPLE = Color3.fromRGB(88, 101, 242)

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
local SIDEBAR_TRANSPARENCY = 0.22 -- sidebar un poco transparente (antes 0.04)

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

-- Destello en el borde al hacer clic (usa un UIStroke propio para no
-- pisar los bordes estáticos de las tarjetas y botones).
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

-- Pequeño rebote al pulsar un botón.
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

-- Formatea números grandes: 1234567 -> "1,234,567"
local function formatNumber(value)
	local text = tostring(math.floor(tonumber(value) or 0))
	local count
	repeat
		text, count = string.gsub(text, "^(-?%d+)(%d%d%d)", "%1,%2")
	until count == 0
	return text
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
	-- 1) API estándar que implementan la mayoría de executors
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

	-- 2) Alternativa usada por algunos executors
	local getExecName = getExecutorGlobal("getexecutorname")
	if type(getExecName) == "function" then
		local ok, name = pcall(getExecName)
		if ok and not isUnknownName(name) then
			return name, nil
		end
	end

	-- 3) Variables globales características de executors conocidos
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

-- Las visitas se consultan con game:HttpGet si el executor lo permite.
local httpGetAvailable = false
pcall(function()
	httpGetAvailable = type(game.HttpGet) == "function"
end)

-- ============================================================
-- RANKINGS / USUARIOS EDITABLES
-- ============================================================
local RankConfig = {
	{
		rank = "Owner",
		label = "OWNER",
		color = Color3.fromRGB(255, 105, 190),
		users = {
			"TuNombreDeUsuario", -- Edita esto con tu nombre (o pon tu ID numérico)
			"LovedDeath",
		},
	},
	{
		rank = "Buyer",
		label = "Buyer",
		color = Color3.fromRGB(255, 205, 90),
		-- El script solo se comparte con compradores: quien no figure como Owner
		-- entra directamente con rango Buyer. Puedes listar usuarios aquí si
		-- quieres, pero no hace falta.
		users = {},
	},
}

-- Rango que recibe cualquiera que ejecute el hub sin estar en la lista Owner.
local DEFAULT_RANK = "Buyer"

local function getRankData(player)
	for _, entry in ipairs(RankConfig) do
		for _, identifier in ipairs(entry.users) do
			if player.Name == identifier or player.UserId == identifier then
				return entry
			end
		end
	end
	for _, entry in ipairs(RankConfig) do
		if entry.rank == DEFAULT_RANK then
			return entry
		end
	end
	return nil
end

local rankData = getRankData(LocalPlayer)
local rankColor = rankData and rankData.color or Color3.fromRGB(255, 205, 90)
local rankLabelText = rankData and rankData.label or DEFAULT_RANK
local isOwner = rankData ~= nil and rankData.rank == "Owner"

-- ============================================================
-- PANEL PRIVATE (SOLO OWNER): PRESENCIA Y COMANDOS VÍA NTFY.SH
-- ============================================================
-- Todos los clientes que ejecutan el hub (Owner o Buyer) se anuncian en
-- el mismo topic de ntfy.sh y escuchan los comandos dirigidos a ellos. Solo
-- los Owner ven la pestaña Private y pueden enviar comandos; cada cliente
-- valida que el comando venga de un Owner de RankConfig y los propios Owner
-- son inmunes. El topic es público (sin autenticación real): úsalo con cuidado.
local closeHub -- se define más abajo, cuando ya existe el panel
local ScreenGui -- se crea más abajo (se declara aquí para usarlo en el bucle Private)

local Private = {
	baseUrl = "https://ntfy.sh/" .. PRIVATE_TOPIC,
	wsBaseUrl = "wss://ntfy.sh/" .. PRIVATE_TOPIC .. "/ws",
	myName = LocalPlayer.Name,
	myUserId = tostring(LocalPlayer.UserId),
	mySession = string.format("%x%04x", os.time(), math.random(0, 65535)),
	myJobId = "local",
	myPlaceId = "0",
	actions = { bring = true, kick = true, hub = true, freeze = true, kill = true },
	placeNames = {}, -- caché placeId -> nombre del juego ("" = buscando, false = desconocido)
	frozen = false,
	frozenSaved = nil,
	roster = {},
	seen = {},
	seenQueue = {},
	lastServerTime = nil, -- mayor "time" del servidor ntfy visto (referencia para TTL y presencia)
	lastPollOk = 0,
	failCount = 0,
	pollCount = 0,
	firstPollDone = false, -- en modo polling: el primer lote es historial y no ejecuta comandos
	transport = "connecting", -- "connecting" | "ws" | "poll" | "none"
	connector = nil, -- función que abre el WebSocket (nil si el executor no lo permite)
	wsSocket = nil,
	wsForceReconnect = false,
	pendingEchoAt = nil, -- hora en que se publicó una presencia cuya confirmación (eco) aún no llega
	publishError = nil, -- "rate" | "network" | "invalid" | "offline" (último error al publicar)
	publishErrorAt = 0,
	stopped = false,
	refreshUI = nil, -- se asigna al construir la página Private
}

pcall(function()
	local rawJob = tostring(game.JobId or "")
	rawJob = rawJob:gsub("[^%w%-]", "")
	if rawJob ~= "" then
		Private.myJobId = rawJob
	end
end)

pcall(function()
	local rawPlace = tostring(game.PlaceId or "")
	rawPlace = rawPlace:gsub("[^%d]", "")
	if rawPlace ~= "" and rawPlace ~= "0" then
		Private.myPlaceId = rawPlace
	end
end)

-- ¿La identidad (usuario o ID) pertenece al rango Owner de RankConfig?
function Private.isOwnerIdentity(username, userId)
	for _, entry in ipairs(RankConfig) do
		if entry.rank == "Owner" then
			for _, identifier in ipairs(entry.users) do
				local idText = tostring(identifier)
				if idText == username or idText == tostring(userId) then
					return true
				end
			end
		end
	end
	return false
end

-- ============================================================
-- WEBSOCKET (TIEMPO REAL) CON RESPALDO A POLLING
-- ============================================================
-- ntfy.sh permite suscribirse con WebSocket (wss://ntfy.sh/<topic>/ws), que
-- entrega cada mensaje en cuanto se publica. Muchos executors exponen
-- WebSocket.connect / websocket.connect (estilo SUNC); si no existe (o falla),
-- Private.loop usa el modo polling como respaldo.

-- Devuelve una función connect(url) que prueba las APIs de WebSocket
-- disponibles en el executor, o nil si no hay ninguna.
-- (No se usa HttpService:CreateWebStreamClient porque Roblox solo lo permite
-- en Studio, no en clientes de partidas reales.)
function Private.detectWebSocket()
	local holders = {}
	local upper = getExecutorGlobal("WebSocket")
	if upper ~= nil then
		holders[#holders + 1] = upper
	end
	local lower = getExecutorGlobal("websocket")
	if lower ~= nil and lower ~= upper then
		holders[#holders + 1] = lower
	end
	local synLib = getExecutorGlobal("syn")
	if type(synLib) == "table" and synLib.websocket ~= nil
		and synLib.websocket ~= lower and synLib.websocket ~= upper then
		holders[#holders + 1] = synLib.websocket
	end

	local connectors = {}
	for _, holder in ipairs(holders) do
		local okConnect, connectFn = pcall(function()
			return holder.connect
		end)
		if okConnect and type(connectFn) == "function" then
			connectors[#connectors + 1] = function(url)
				return connectFn(url)
			end
		elseif type(holder) == "function" then
			connectors[#connectors + 1] = holder
		end
	end
	if #connectors == 0 then
		return nil
	end
	return function(url)
		local lastErr = "sin WebSocket"
		for _, connect in ipairs(connectors) do
			local ok, socket = pcall(connect, url)
			if ok and socket ~= nil then
				return socket
			end
			if not ok then
				lastErr = tostring(socket)
			end
		end
		error(lastErr)
	end
end

local function bindSocketHandler(socket, handler, names)
	for _, name in ipairs(names) do
		local ok, bound = pcall(function()
			local signal = socket[name]
			if signal == nil or signal.Connect == nil then
				return false
			end
			signal:Connect(handler)
			return true
		end)
		if ok and bound then
			return true
		end
	end
	return false
end

-- Conecta los callbacks de mensaje/cierre. Soporta el estilo SUNC/Roblox
-- (socket.OnMessage:Connect) y el estilo de métodos (socket:onMessage(cb)).
function Private.bindSocket(socket, onMessage, onClose)
	local msgBound = bindSocketHandler(socket, onMessage, { "OnMessage", "MessageReceived" })
	bindSocketHandler(socket, onClose, { "OnClose", "Closed" })
	if not msgBound then
		local ok = pcall(function()
			if type(socket.onMessage) ~= "function" then
				error("socket sin onMessage")
			end
			socket:onMessage(onMessage)
			if type(socket.onClose) == "function" then
				socket:onClose(onClose)
			end
		end)
		if ok then
			msgBound = true
		end
	end
	return msgBound
end

function Private.socketIsClosed(socket)
	local ok, closed = pcall(function()
		return socket.IsClosed == true
	end)
	return ok and closed
end

function Private.closeSocket(socket)
	if socket == nil then
		return
	end
	pcall(function()
		if type(socket.Close) == "function" then
			socket:Close()
		elseif type(socket.close) == "function" then
			socket:close()
		end
	end)
end

-- Publica un mensaje en el topic. Los payloads solo usan letras, números,
-- "_", "-" y "." para no necesitar codificación URL.
function Private.publish(payload)
	Private.publishError = nil
	if not httpGetAvailable then
		Private.publishError = "offline"
		return false
	end
	if type(payload) ~= "string" or payload == "" or #payload > 900 or not payload:match("^[%w_%.%-]+$") then
		Private.publishError = "invalid"
		return false
	end
	Private.pollCount = Private.pollCount + 1
	-- El parámetro "_" evita que un executor con caché reutilice la respuesta
	-- de un latido anterior (mismo payload => misma URL).
	local url = Private.baseUrl .. "/publish?message=" .. payload
		.. "&_=" .. tostring(Private.pollCount) .. "x" .. tostring(math.random(100, 999))
	local ok, body = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not ok then
		local errText = string.lower(tostring(body))
		if errText:find("429", 1, true) or errText:find("rate", 1, true) or errText:find("limit", 1, true) then
			Private.publishError = "rate"
		else
			Private.publishError = "network"
		end
		Private.publishErrorAt = os.time()
		return false
	end
	if type(body) == "string" and body ~= "" and not body:find('"id"', 1, true) then
		local lowerBody = string.lower(body)
		if lowerBody:find("429", 1, true) or lowerBody:find("rate", 1, true) or lowerBody:find("limit", 1, true) then
			Private.publishError = "rate"
		else
			Private.publishError = "network"
		end
		Private.publishErrorAt = os.time()
		return false -- por ejemplo, límite diario alcanzado (HTTP 429)
	end
	return true
end

-- p.<usuario>.<userId>.<jobId>.<placeId>.<sesión>.<token>   -> estoy usando el hub
-- x.<usuario>.<userId>.<jobId>.<placeId>.<sesión>.<token>   -> cerré el hub
-- (jobId = servidor concreto; placeId = juego, para poder detectar y cruzar
--  jugadores entre todos los juegos, no solo en el servidor actual).
function Private.sendPresence(kind)
	if not httpGetAvailable then
		return false
	end
	local payload = table.concat({
		kind,
		Private.myName,
		Private.myUserId,
		Private.myJobId,
		Private.myPlaceId,
		Private.mySession,
		PRIVATE_TOKEN,
	}, ".")
	return Private.publish(payload)
end

-- c.<acción>.<usuarioDestino>.<idDestino>.<owner>.<ownerId>.<jobIdOwner>.<placeIdOwner>.<hora>.<token>
function Private.sendCommand(action, target)
	if not httpGetAvailable or not target or not Private.actions[action] then
		return false
	end
	local payload = table.concat({
		"c",
		action,
		tostring(target.username or ""),
		tostring(target.userId or ""),
		Private.myName,
		Private.myUserId,
		Private.myJobId,
		Private.myPlaceId,
		tostring(os.time()),
		PRIVATE_TOKEN,
	}, ".")
	return Private.publish(payload)
end

-- Teletransporta MI personaje junto al jugador indicado (debe estar en este
-- mismo servidor). Sirve para "Traer" (destino = Owner) y para "Ir".
function Private.teleportSelfTo(playerName, offsetBack)
	local targetPlayer = Players:FindFirstChild(playerName)
	if not targetPlayer or targetPlayer == LocalPlayer then
		return false, "Jugador no encontrado en este servidor"
	end
	local myChar = LocalPlayer.Character
	local targetChar = targetPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
	if not myRoot or not targetRoot then
		return false, "El personaje no tiene HumanoidRootPart"
	end
	local ok = pcall(function()
		myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, offsetBack or 4)
	end)
	if ok then
		return true, nil
	end
	return false, "No se pudo teletransportar"
end

-- Teletransporta MI cliente a un servidor concreto (de este u otro juego).
-- Llamado desde el cliente, TeleportToPlaceInstance usa LocalPlayer por defecto.
-- Nota: algunos juegos restringen las teletransportaciones iniciadas por el
-- cliente; en ese caso devuelve false y no ocurre nada.
function Private.teleportToServer(placeId, jobId)
	if not TeleportService then
		return false, "TeleportService no disponible"
	end
	local place = tonumber(placeId)
	local job = tostring(jobId or "")
	if not place or place <= 0 or job == "" or job == "local" then
		return false, "Servidor desconocido"
	end
	local ok = pcall(function()
		TeleportService:TeleportToPlaceInstance(place, job, LocalPlayer)
	end)
	if ok then
		return true, nil
	end
	return false, "El juego no permitió la teletransportación"
end

-- Congela o descongela MI personaje (lo llama el comando "freeze" del Owner).
-- Anclar el HumanoidRootPart y poner la velocidad a 0 desde el propio cliente
-- se replica al servidor porque tenemos la propiedad de red del personaje.
function Private.toggleFreeze()
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if Private.frozen then
		Private.frozen = false
		pcall(function()
			root.Anchored = false
		end)
		if humanoid then
			local saved = Private.frozenSaved or {}
			Private.frozenSaved = nil
			pcall(function()
				humanoid.WalkSpeed = saved.walkSpeed or 16
				humanoid.JumpPower = saved.jumpPower or 50
				humanoid.JumpHeight = saved.jumpHeight or 7.2
			end)
		end
	else
		Private.frozen = true
		if humanoid then
			Private.frozenSaved = {
				walkSpeed = humanoid.WalkSpeed,
				jumpPower = humanoid.JumpPower,
				jumpHeight = humanoid.JumpHeight,
			}
		end
		pcall(function()
			root.Anchored = true
		end)
		if humanoid then
			pcall(function()
				humanoid.WalkSpeed = 0
				humanoid.JumpPower = 0
				humanoid.JumpHeight = 0
			end)
		end
	end
end

-- Mata MI personaje (comando "kill" del Owner). Puede depender del juego.
function Private.killSelf()
	local char = LocalPlayer.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	pcall(function()
		humanoid.Health = 0
	end)
	if humanoid.Health > 0 then
		pcall(function()
			humanoid:ChangeState(Enum.HumanoidStateType.Dead)
		end)
	end
end

-- Busca (una sola vez, en segundo plano) el nombre del juego de un placeId.
-- placeNames[clave]: "" = buscando, false = desconocido, texto = nombre.
function Private.requestPlaceName(placeId)
	if type(placeId) ~= "number" and type(placeId) ~= "string" then
		return
	end
	local key = tostring(placeId)
	if key == "" or key == "0" or Private.placeNames[key] ~= nil then
		return
	end
	Private.placeNames[key] = ""
	if not httpGetAvailable then
		Private.placeNames[key] = false
		return
	end
	task.spawn(function()
		local ok, name = pcall(function()
			local placeJson = game:HttpGet("https://apis.roblox.com/universes/v1/places/" .. key .. "/universe", true)
			local placeData = HttpService:JSONDecode(placeJson)
			local universeId = placeData and placeData.universeId
			if not universeId then
				return nil
			end
			local gamesJson = game:HttpGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(universeId), true)
			local games = HttpService:JSONDecode(gamesJson)
			local first = games and games.data and games.data[1]
			if first and type(first.name) == "string" and first.name ~= "" then
				return first.name
			end
			return nil
		end)
		if ok and type(name) == "string" and name ~= "" then
			Private.placeNames[key] = name
		else
			Private.placeNames[key] = false
		end
		if Private.refreshUI then
			Private.refreshUI(true)
		end
	end)
end

function Private.markSeen(id)
	if Private.seen[id] then
		return true
	end
	Private.seen[id] = true
	Private.seenQueue[#Private.seenQueue + 1] = id
	if #Private.seenQueue > 400 then
		local oldest = table.remove(Private.seenQueue, 1)
		Private.seen[oldest] = nil
	end
	return false
end

-- Ejecuta un comando recibido dirigido a mí. Se ignora todo si soy Owner.
-- msgTime es el "time" del evento según el servidor ntfy (no el reloj local,
-- que puede estar desajustado respecto al del Owner que envió el comando).
function Private.handleCommand(fields, msgTime)
	if Private.isOwnerIdentity(Private.myName, Private.myUserId) then
		return
	end
	local action = fields[2]
	local targetUser = fields[3]
	local targetUserId = fields[4]
	local ownerUser = fields[5]
	local ownerUserId = fields[6]
	local ownerJobId = fields[7]
	local ownerPlaceId = fields[8]
	if not action or not Private.actions[action] or not targetUser or not ownerUser then
		return
	end
	if not tonumber(fields[9]) then
		return -- falta la marca de tiempo (formato antiguo de 9 campos)
	end
	if targetUser ~= Private.myName and targetUserId ~= Private.myUserId then
		return
	end
	if not Private.isOwnerIdentity(ownerUser, ownerUserId) then
		return
	end
	local eventTime = tonumber(msgTime)
	if not eventTime or eventTime <= 0 then
		return
	end
	if Private.lastServerTime and (Private.lastServerTime - eventTime) > PRIVATE_COMMAND_TTL then
		return
	end

	if action == "bring" then
		if ownerJobId == Private.myJobId then
			-- Mismo servidor: mover mi personaje junto al Owner (instantáneo)
			pcall(Private.teleportSelfTo, ownerUser, 4)
		else
			-- Otro servidor o juego: viajar al servidor del Owner
			pcall(Private.teleportToServer, ownerPlaceId, ownerJobId)
		end
	elseif action == "kick" then
		local ok = pcall(function()
			LocalPlayer:Kick("Expulsado del hub por el Owner " .. ownerUser)
		end)
		if not ok and closeHub then
			pcall(closeHub)
		end
	elseif action == "hub" then
		if closeHub then
			pcall(closeHub)
		end
	elseif action == "freeze" then
		pcall(Private.toggleFreeze)
	elseif action == "kill" then
		-- Si estaba congelado, se descongela antes de morir para que el
		-- personaje que reaparezca no quede atascado.
		if Private.frozen then
			pcall(Private.toggleFreeze)
		end
		pcall(Private.killSelf)
	end
end

-- Procesa un evento del feed de ntfy.sh (ya decodificado de JSON).
function Private.handleMessage(event)
	if type(event) ~= "table" then
		return
	end
	-- Cualquier evento (open, keepalive, message...) trae la hora del servidor:
	-- sirve para caducar comandos y presencia sin depender del reloj local.
	local msgTime = tonumber(event.time) or 0
	if msgTime > 0 and (not Private.lastServerTime or msgTime > Private.lastServerTime) then
		Private.lastServerTime = msgTime
	end
	if event.event ~= nil and event.event ~= "message" then
		return -- open, keepalive, poll_request...
	end
	local id = event.id
	if type(id) == "string" and Private.markSeen(id) then
		return
	end

	local payload = event.message
	if type(payload) ~= "string" or payload == "" or #payload > 900 then
		return
	end
	local fields = string.split(payload, ".")
	if fields[#fields] ~= PRIVATE_TOKEN then
		return
	end
	local kind = fields[1]

	if kind == "p" or kind == "x" then
		local username = fields[2]
		local userId = fields[3]
		local jobId = fields[4]
		-- La sesión es el penúltimo campo (el último es el token). El placeId
		-- solo existe en el formato nuevo de 7 campos.
		local session = fields[#fields - 1]
		local placeId = nil
		if #fields >= 7 then
			placeId = tonumber(fields[5])
			if not placeId then
				return
			end
		end
		if not username or not username:match("^[%w_]+$") or #username > 24 then
			return
		end
		if not userId or not userId:match("^%d+$") or #userId > 20 then
			return
		end
		if kind == "p" then
			if not jobId or not jobId:match("^[%w%-]+$") or #jobId > 40 or not session then
				return
			end
			Private.roster[username] = {
				username = username,
				userId = tonumber(userId) or 0,
				jobId = jobId,
				placeId = placeId,
				session = session,
				online = true,
				time = msgTime,
			}
			if username == Private.myName and session == Private.mySession then
				Private.pendingEchoAt = nil -- el WebSocket sí está entregando mensajes
			end
		else
			local existing = Private.roster[username]
			if existing and existing.session == session then
				existing.online = false
				existing.time = msgTime
			end
		end
	elseif kind == "c" then
		Private.handleCommand(fields, msgTime)
	end
end

-- Una consulta al feed (modo polling): devuelve true si la petición fue válida.
function Private.pollOnce()
	if not httpGetAvailable then
		return false
	end
	local since
	if Private.lastServerTime then
		since = tostring(Private.lastServerTime)
	else
		since = tostring(PRIVATE_LOOKBACK) .. "s"
	end
	Private.pollCount = Private.pollCount + 1
	local url = Private.baseUrl .. "/json?poll=1&since=" .. since
		.. "&_=" .. tostring(Private.pollCount) .. "x" .. tostring(math.random(100, 999))
	local ok, body = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not ok or type(body) ~= "string" then
		return false
	end
	body = string.gsub(body, "^%s+", "")
	if body == "" or body == "[]" then
		Private.firstPollDone = true
		return true
	end
	if string.sub(body, 1, 1) ~= "{" then
		return false -- respuesta inesperada (por ejemplo, límite de peticiones)
	end

	-- Decodifica todo el lote y fija la hora del servidor al evento más reciente
	-- ANTES de procesarlo: así el TTL de los comandos no depende del reloj local.
	local events = {}
	local maxTime = 0
	local hadError = false
	for line in string.gmatch(body, "[^\r\n]+") do
		local okLine, event = pcall(function()
			return HttpService:JSONDecode(line)
		end)
		if okLine and type(event) == "table" then
			if event.event == nil and event.error ~= nil then
				hadError = true -- respuesta de error de ntfy (por ejemplo, HTTP 429)
			else
				events[#events + 1] = event
				local t = tonumber(event.time) or 0
				if t > maxTime then
					maxTime = t
				end
			end
		end
	end
	if #events == 0 then
		return not hadError
	end
	if maxTime > (Private.lastServerTime or 0) then
		Private.lastServerTime = maxTime
	end
	-- En el primer lote (historial anterior al arranque) solo se procesan
	-- presencias; los comandos viejos no se ejecutan.
	local allowCommands = Private.firstPollDone
	for _, event in ipairs(events) do
		local isOldCommand = (not allowCommands) and type(event.message) == "string"
			and string.sub(event.message, 1, 2) == "c."
		if not isOldCommand then
			Private.handleMessage(event)
		end
	end
	Private.firstPollDone = true
	return not hadError
end

-- Lista de jugadores en línea (sin caducados), ordenada: yo, mismo servidor, resto.
function Private.getRoster()
	local list = {}
	local reference = Private.lastServerTime or 0
	for _, entry in pairs(Private.roster) do
		if entry.online and (reference - entry.time) <= PRIVATE_USER_TTL then
			list[#list + 1] = entry
		end
	end
	local function sortKey(e)
		if e.username == Private.myName then
			return 0
		end
		if e.jobId == Private.myJobId then
			return 1 -- mismo servidor
		end
		if e.placeId ~= nil and tostring(e.placeId) == Private.myPlaceId then
			return 2 -- mismo juego, otro servidor
		end
		return 3 -- otro juego
	end
	table.sort(list, function(a, b)
		local ka, kb = sortKey(a), sortKey(b)
		if ka ~= kb then
			return ka < kb
		end
		return string.lower(a.username) < string.lower(b.username)
	end)
	return list
end

-- URL del WebSocket con el historial necesario para no perder mensajes.
function Private.wsUrl()
	local since
	if Private.lastServerTime then
		since = tostring(Private.lastServerTime)
	else
		since = tostring(PRIVATE_LOOKBACK) .. "s"
	end
	Private.pollCount = Private.pollCount + 1
	return Private.wsBaseUrl .. "?since=" .. since
		.. "&_=" .. tostring(Private.pollCount) .. "x" .. tostring(math.random(100, 999))
end

-- Procesa un mensaje crudo recibido por WebSocket (una línea JSON de ntfy).
function Private.onSocketEvent(raw)
	if type(raw) ~= "string" or raw == "" then
		return
	end
	local okDecode, event = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not okDecode or type(event) ~= "table" then
		return
	end
	Private.lastPollOk = os.time()
	pcall(Private.handleMessage, event)
end

-- Bucle del WebSocket: conecta, escucha y reconecta si se cae. Si tras varios
-- intentos no consigue mantenerse, pasa a modo polling como respaldo.
function Private.wsLoop()
	local failures = 0
	while ScreenGui.Parent and not Private.stopped do
		local connector = Private.connector
		if not connector then
			break
		end
		Private.wsForceReconnect = false
		local openedAt = os.time()
		local okConnect, socket = pcall(connector, Private.wsUrl())
		if not okConnect then
			socket = nil
		end
		local msgBound = false
		local closed = socket == nil
		local gotFirstEvent = false
		if socket ~= nil then
			Private.wsSocket = socket
			msgBound = Private.bindSocket(socket, function(raw)
				gotFirstEvent = true
				Private.onSocketEvent(raw)
			end, function()
				closed = true
			end)
			if msgBound then
				-- Espera el evento "open" del servidor (máx. 8 s) para confirmar
				-- que el WebSocket realmente está entregando datos.
				while not gotFirstEvent and not closed and (os.time() - openedAt) < 8
					and ScreenGui.Parent and not Private.stopped do
					task.wait(0.25)
					if Private.socketIsClosed(socket) then
						closed = true
					end
				end
			else
				closed = true
			end
		end

		local connectedOk = msgBound and gotFirstEvent and not closed
		if connectedOk then
			Private.transport = "ws"
			Private.failCount = 0
			Private.lastPollOk = os.time()
			if Private.refreshUI then
				Private.refreshUI()
			end
			while ScreenGui.Parent and not Private.stopped and not closed do
				task.wait(0.5)
				if Private.wsForceReconnect or Private.socketIsClosed(socket) then
					break
				end
			end
		end

		if socket ~= nil then
			Private.closeSocket(socket)
		end
		Private.wsSocket = nil
		Private.wsForceReconnect = false

		if ScreenGui.Parent and not Private.stopped then
			-- Una conexión que dura menos de 3 s cuenta como fallo.
			if connectedOk and (os.time() - openedAt) >= 3 then
				failures = 0
				Private.transport = "connecting"
				Private.failCount = 0
				if Private.refreshUI then
					Private.refreshUI()
				end
				task.wait(1)
			else
				failures = failures + 1
				if failures >= 3 then
					-- Sin WebSocket funcional en este executor: respaldo por polling.
					Private.transport = "poll"
					Private.failCount = 0
					if Private.refreshUI then
						Private.refreshUI()
					end
					task.spawn(Private.pollLoop)
					return
				end
				Private.transport = "connecting"
				Private.failCount = failures
				if Private.refreshUI then
					Private.refreshUI()
				end
				task.wait(failures)
			end
		end
	end
end

-- Bucle de respaldo (sin WebSocket): consulta el feed de ntfy.sh cada ~11 s.
function Private.pollLoop()
	local failures = 0
	while ScreenGui.Parent and not Private.stopped do
		local ok = Private.pollOnce()
		local now = os.time()
		if ok then
			failures = 0
			Private.failCount = 0
			Private.lastPollOk = now
		else
			failures = failures + 1
			Private.failCount = failures
		end
		if Private.refreshUI then
			Private.refreshUI()
		end
		local waitTime = PRIVATE_POLL_INTERVAL + math.random() * 1.5
		if failures > 0 then
			waitTime = math.min(PRIVATE_POLL_MAX_BACKOFF, PRIVATE_POLL_INTERVAL * (2 ^ math.min(failures, 2)))
		end
		task.wait(waitTime)
	end
end

-- Bucle principal: anuncia presencia (entrada y latido), elige transporte
-- (WebSocket o polling) y refresca la interfaz. Sigue activo aunque el panel
-- esté oculto, mientras el hub no se destruya.
function Private.loop()
	if not httpGetAvailable then
		Private.transport = "none"
		if Private.refreshUI then
			Private.refreshUI()
		end
		return
	end
	task.wait(0.8)
	Private.connector = Private.detectWebSocket()
	Private.transport = "connecting"
	local lastHeartbeat = 0
	local nextPresenceAt = 0
	if Private.sendPresence("p") then
		lastHeartbeat = os.time()
	else
		nextPresenceAt = os.time() + 60
	end
	if Private.connector then
		task.spawn(Private.wsLoop)
	else
		task.spawn(Private.pollLoop)
	end
	while ScreenGui.Parent and not Private.stopped do
		local now = os.time()
		if Private.pendingEchoAt and (now - Private.pendingEchoAt) > 20 then
			-- El latido se publicó pero no volvió por el WebSocket: la conexión
			-- parece muda; se fuerza la reconexión.
			Private.pendingEchoAt = nil
			Private.wsForceReconnect = true
		end
		if (lastHeartbeat == 0 or (now - lastHeartbeat) >= PRIVATE_HEARTBEAT_INTERVAL) and now >= nextPresenceAt then
			if Private.sendPresence("p") then
				lastHeartbeat = now
				if Private.transport == "ws" then
					Private.pendingEchoAt = now
				end
			else
				-- Si falla (sin red o límite diario), reintenta en ~60 s sin saturar
				nextPresenceAt = now + 60
			end
		end
		if Private.refreshUI then
			Private.refreshUI()
		end
		task.wait(1)
	end
end

-- Avisa que ya no estamos usando el hub cuando el panel se destruye.
function Private.shutdown()
	if Private.stopped then
		return
	end
	Private.stopped = true
	Private.closeSocket(Private.wsSocket)
	Private.wsSocket = nil
	pcall(function()
		Private.sendPresence("x")
	end)
end

-- ============================================================
-- LISTA DE SCRIPTS (edita aquí tus scripts)
-- ============================================================
local scriptList = {
	{ Name = "Arsenal (Updated)", ID = 286090429, URL = 'loadstring(game:HttpGet("https://loadstring.net/raw/yEROMjgrlo"))()' },
	{ Name = "Bloxng", ID = 83784149502814, URL = 'loadstring(game:HttpGet("https://loadstring.net/raw/7OoC6hjCs5"))()' },
	{ Name = "La Colonia", ID = 5023011856, URL = 'loadstring(game:HttpGet("https://loadstring.net/raw/5PQ3PHlAco"))()' },
	{ Name = "Rancheria", ID = 17209126270, URL = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/NotYetHubb/notyet-hub/main/RancheriaLoader.lua"))()' },
	{ Name = "Ragdoll Prision", ID = 92528719214375, URL = 'loadstring(game:HttpGet("https://loadstring.net/raw/BdfNHL2eEi"))()' },
}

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
	local oldHub = container:FindFirstChild("NotYetHub")
	if oldHub then
		oldHub:Destroy()
	end
end

if Lighting:FindFirstChild("NotYetBlur") then
	Lighting.NotYetBlur:Destroy()
end

-- ============================================================
-- SCREEN GUI PRINCIPAL
-- ============================================================
local isUIOpen = true

ScreenGui = new("ScreenGui", {
	Name = "NotYetHub",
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
	if Private and Private.shutdown then
		Private.shutdown() -- avisa en el topic que este jugador ya cerró el hub
	end
end)

-- ==========================================
-- EFECTO BLUR (difuminado del juego)
-- ==========================================
BlurEffect = new("BlurEffect", {
	Name = "NotYetBlur",
	Size = 0,
	Enabled = true,
	Parent = Lighting,
})

-- ==========================================
-- NIEVE SUAVE (se oculta al cerrar el hub)
-- ==========================================
-- Nota: Folder no es un GuiObject y no admite ZIndex. Los copos se dibujan
-- con ZIndex 2, por debajo de MainFrame (ZIndex 5) y del cursor (ZIndex 100).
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

-- Los Folder no tienen Visible: se ocultan las piezas una por una.
local function setSnowVisible(visible)
	for _, flake in ipairs(activeSnowflakes) do
		if flake.Instance then
			flake.Instance.Visible = visible
		end
	end
end

-- ==========================================
-- CURSOR PERSONALIZADO (cruz clásica de 14x14, como en la v4.9)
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

-- Textura de fondo sutil
new("ImageLabel", {
	Name = "BackgroundTexture",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = "rbxassetid://125646906535297",
	ImageTransparency = 0.82, -- antes 0.94: ahora el gatito de fondo se nota más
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
		-- Se divide por la escala para que el arrastre siga al cursor 1:1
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

-- Tapa las esquinas redondeadas del lado derecho de la sidebar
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

-- Línea divisoria vertical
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

-- Logo
local LogoContainer = new("Frame", {
	Name = "Logo",
	Size = UDim2.new(1, 0, 0, 68),
	BackgroundTransparency = 1,
	ZIndex = 3,
	Parent = Sidebar,
})

-- Gatito giratorio redondo (sin recuadro, borde ni fondo)
local LogoIcon = new("ImageLabel", {
	Name = "LogoIcon",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0, 32, 0.5, 0),
	Size = UDim2.fromOffset(34, 34),
	BackgroundTransparency = 1,
	Image = "rbxassetid://15771263443",
	ZIndex = 4,
	Parent = LogoContainer,
}, {
	-- Recorta la foto cuadrada del gatito en un círculo.
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

new("TextLabel", {
	Name = "LogoTitle",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(62, 11),
	Size = UDim2.new(1, -70, 0, 24),
	Font = Enum.Font.GothamBold,
	Text = "Not Yet.",
	TextColor3 = COLOR.text,
	TextSize = 17,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = LogoContainer,
})

new("TextLabel", {
	Name = "LogoSubtitle",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(63, 33),
	Size = UDim2.new(1, -70, 0, 14),
	Font = Enum.Font.GothamSemibold,
	Text = "HUB v" .. HUB_VERSION,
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
	Position = UDim2.fromOffset(18, 82),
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
	Position = UDim2.fromOffset(0, 100),
	Size = UDim2.new(1, 0, 0, 200),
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
			Size = active and UDim2.fromOffset(3, 20) or UDim2.fromOffset(3, 0),
			BackgroundTransparency = active and 0 or 1,
		}, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end
end

local function createTab(name, order, text)
	local btn = new("TextButton", {
		Name = name .. "Tab",
		Position = UDim2.fromOffset(12, (order - 1) * 48),
		Size = UDim2.new(1, -24, 0, 40),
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
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -30, 1, 0),
		Font = Enum.Font.GothamSemibold,
		Text = text,
		TextColor3 = COLOR.textMuted,
		TextSize = 13,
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

createTab("main", 1, "Main")
createTab("scripts", 2, "Scripts")
if isOwner then
	createTab("private", 3, "Private")
end
createTab("info", isOwner and 4 or 3, "Info")

-- ==========================================
-- RANGO (chip en la parte inferior de la sidebar)
-- ==========================================
local RankBadge = new("Frame", {
	Name = "RankBadge",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 12, 1, -44),
	Size = UDim2.new(1, -24, 0, 30),
	BackgroundColor3 = COLOR.card,
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	ZIndex = 4,
	Parent = Sidebar,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

local RankStroke = new("UIStroke", {
	Color = rankColor,
	Thickness = 1,
	Transparency = 0.45,
	Parent = RankBadge,
})

new("Frame", {
	Name = "Dot",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 13, 0.5, 0),
	Size = UDim2.fromOffset(7, 7),
	BackgroundColor3 = rankColor,
	BorderSizePixel = 0,
	ZIndex = 5,
	Parent = RankBadge,
}, {
	new("UICorner", { CornerRadius = UDim.new(1, 0) }),
})

new("TextLabel", {
	Name = "Label",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(27, 0),
	Size = UDim2.new(1, -38, 1, 0),
	Font = Enum.Font.GothamSemibold,
	Text = "Rango: " .. rankLabelText,
	TextColor3 = rankColor,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 5,
	Parent = RankBadge,
})

-- Pulso suave en el borde del chip de rango
task.spawn(function()
	while ScreenGui.Parent do
		tween(RankStroke, { Transparency = 0.15 }, 0.5)
		task.wait(1.1)
		if not ScreenGui.Parent then
			break
		end
		tween(RankStroke, { Transparency = 0.5 }, 0.5)
		task.wait(0.7)
	end
end)

new("TextLabel", {
	Name = "SidebarFooter",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -18),
	Size = UDim2.new(1, 0, 0, 14),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Not Yet. Hub • v" .. HUB_VERSION,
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

-- Cabecera común a todas las páginas (título, subtítulo y chip opcional)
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

-- ==========================================
-- PÁGINA MAIN
-- ==========================================
local pages = {}

local MainPage = createPage("MainPage", "Not Yet. Hub", "Bienvenido de vuelta, " .. LocalPlayer.DisplayName, "RightShift · Menú", 128)
pages.main = MainPage

-- Tarjeta de perfil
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

-- Avatar circular con inicial de respaldo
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

-- Chips de estado (rango + executor)
local function createProfileChip(x, width, color, text)
	local chip = new("Frame", {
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
	return chip
end

createProfileChip(116, 140, rankColor, "Rango: " .. rankLabelText)
createProfileChip(264, 172, executorFound and NEON_COLOR or DANGER_COLOR, "Executor: " .. (executorName or "No detectado"))

-- Tarjetas de estadísticas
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
	Text = executorName or "No detectado",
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

-- Tarjeta: Hora local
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

-- Reloj en formato de 12 horas: "03:45:12 p. m."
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

-- ==========================================
-- PÁGINA SCRIPTS (visitas al pasar el cursor)
-- ==========================================
local ScriptsPage = createPage("ScriptsPage", "Scripts", "Selecciona un script para ejecutarlo", tostring(#scriptList) .. " scripts", 78)
pages.scripts = ScriptsPage

-- Estadísticas del juego: visitas totales y jugadores activos ahora mismo.
-- Primero usa la API pública de Roblox; si falla, MarketplaceService.
-- Devuelve dos valores: visits, playing (cualquiera puede ser nil).
local function fetchGameStats(placeId)
	if httpGetAvailable then
		local ok, visits, playing = pcall(function()
			local placeJson = game:HttpGet(
				"https://apis.roblox.com/universes/v1/places/" .. tostring(placeId) .. "/universe"
			)
			local placeData = HttpService:JSONDecode(placeJson)
			local universeId = placeData and placeData.universeId
			if not universeId then
				return nil, nil
			end

			local gamesJson = game:HttpGet(
				"https://games.roblox.com/v1/games?universeIds=" .. tostring(universeId)
			)
			local games = HttpService:JSONDecode(gamesJson)
			local first = games and games.data and games.data[1]
			if not first then
				return nil, nil
			end

			local visitsValue = type(first.visits) == "number" and first.visits or nil
			local playingValue = type(first.playing) == "number" and first.playing or nil
			return visitsValue, playingValue
		end)
		if ok and (type(visits) == "number" or type(playing) == "number") then
			return visits, playing
		end
	end

	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(placeId)
	end)
	if ok and info then
		local visits = info.VisitedPlayerCount or info.Sales
		return type(visits) == "number" and visits or nil, nil
	end
	return nil, nil
end

-- Buscador
local SearchBox = new("TextBox", {
	Name = "SearchBox",
	Position = UDim2.fromOffset(22, 78),
	Size = UDim2.new(1, -44, 0, 34),
	BackgroundColor3 = COLOR.card,
	BackgroundTransparency = 0.05,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ClearTextOnFocus = false,
	Font = Enum.Font.Gotham,
	PlaceholderText = "Buscar script...",
	PlaceholderColor3 = COLOR.textDim,
	Text = "",
	TextColor3 = COLOR.text,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 2,
	Parent = ScriptsPage,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 10) }),
	new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.93, Thickness = 1 }),
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	}),
})

local SearchStroke = SearchBox:FindFirstChildOfClass("UIStroke")

SearchBox.Focused:Connect(function()
	tween(SearchStroke, { Color = NEON_COLOR, Transparency = 0.55 }, 0.15)
end)

SearchBox.FocusLost:Connect(function()
	tween(SearchStroke, { Color = BORDER_WHITE, Transparency = 0.93 }, 0.15)
end)

-- Lista desplazable
local ScrollScripts = new("ScrollingFrame", {
	Name = "ScriptList",
	Position = UDim2.fromOffset(22, 122),
	Size = UDim2.new(1, -44, 1, -140),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = NEON_COLOR,
	ScrollBarImageTransparency = 0.2,
	ZIndex = 2,
	Parent = ScriptsPage,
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

local EmptyLabel = new("TextLabel", {
	Name = "EmptyLabel",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 240),
	Size = UDim2.fromOffset(320, 20),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "No se encontraron scripts",
	TextColor3 = COLOR.textMuted,
	TextSize = 12,
	Visible = false,
	ZIndex = 3,
	Parent = ScriptsPage,
})

local scriptCards = {}

for index, data in ipairs(scriptList) do
	local Card = new("TextButton", {
		Name = "Script_" .. tostring(index),
		LayoutOrder = index,
		Size = UDim2.new(1, -4, 0, 58),
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Text = "",
		ZIndex = 2,
		Parent = ScrollScripts,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.94, Thickness = 1 }),
	})

	-- Barra de acento lateral
	local Accent = new("Frame", {
		Name = "Accent",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 26),
		BackgroundColor3 = NEON_COLOR,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = Card,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	-- Icono del juego (se carga en segundo plano; mientras muestra la inicial)
	local IconTile = new("Frame", {
		Name = "IconTile",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = COLOR.cardSoft,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = Card,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 9) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.9, Thickness = 1 }),
	})

	local IconStroke = IconTile:FindFirstChildOfClass("UIStroke")

	new("TextLabel", {
		Name = "IconFallback",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = string.upper(string.sub(data.Name, 1, 1)),
		TextColor3 = COLOR.textMuted,
		TextSize = 14,
		ZIndex = 3,
		Parent = IconTile,
	})

	-- La imagen va por encima de la inicial; si no carga, se ve la inicial
	local IconImage = new("ImageLabel", {
		Name = "IconImage",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 4,
		Parent = IconTile,
	})

	new("TextLabel", {
		Name = "Name",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(60, 10),
		Size = UDim2.new(1, -260, 0, 20),
		Font = Enum.Font.GothamSemibold,
		Text = data.Name,
		TextColor3 = COLOR.text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
		Parent = Card,
	})

	new("TextLabel", {
		Name = "Id",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(60, 31),
		Size = UDim2.new(1, -260, 0, 14),
		Font = Enum.Font.Gotham,
		Text = "ID: " .. tostring(data.ID),
		TextColor3 = COLOR.textDim,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
		Parent = Card,
	})

	-- Panel de estadísticas al pasar el cursor: visitas + jugadores activos
	local InfoPanel = new("CanvasGroup", {
		Name = "InfoPanel",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(180, 48),
		BackgroundColor3 = Color3.fromRGB(17, 20, 32),
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 4,
		Parent = Card,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 10) }),
		new("UIStroke", { Color = NEON_COLOR, Thickness = 1, Transparency = 0.45 }),
		-- Fila 1: visitas totales
		new("Frame", {
			Name = "VisitsDot",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 11, 0, 13),
			Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = NEON_COLOR,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		}),
		new("TextLabel", {
			Name = "VisitsText",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(21, 5),
			Size = UDim2.new(1, -29, 0, 16),
			Font = Enum.Font.GothamSemibold,
			Text = "Cargando...",
			TextColor3 = Color3.fromRGB(214, 226, 246),
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		}),
		-- Fila 2: jugadores activos ahora mismo
		new("Frame", {
			Name = "PlayingDot",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 11, 0, 33),
			Size = UDim2.fromOffset(5, 5),
			BackgroundColor3 = SUCCESS_COLOR,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		}),
		new("TextLabel", {
			Name = "PlayingText",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(21, 25),
			Size = UDim2.new(1, -29, 0, 16),
			Font = Enum.Font.GothamSemibold,
			Text = "Activos: --",
			TextColor3 = COLOR.textSoft,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4,
		}),
	})

	local VisitsText = InfoPanel:FindFirstChild("VisitsText")
	local PlayingText = InfoPanel:FindFirstChild("PlayingText")

	-- Consultar visitas y jugadores activos en segundo plano
	task.spawn(function()
		local visits, playing = fetchGameStats(data.ID)
		if not InfoPanel.Parent then
			return
		end
		if type(visits) == "number" then
			VisitsText.Text = "Visitas: " .. formatNumber(visits)
		else
			VisitsText.Text = "Visitas: N/A"
		end
		if type(playing) == "number" then
			PlayingText.Text = "Activos: " .. formatNumber(playing)
		else
			PlayingText.Text = "Activos: N/A"
		end
	end)

	Card.MouseEnter:Connect(function()
		tween(Card, { BackgroundColor3 = COLOR.cardHover, BackgroundTransparency = 0 }, 0.15)
		tween(Accent, { Size = UDim2.fromOffset(4, 44), BackgroundTransparency = 0 }, 0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		tween(IconTile, { BackgroundColor3 = Color3.fromRGB(40, 46, 68) }, 0.15)
		tween(IconStroke, { Color = NEON_COLOR, Transparency = 0.35 }, 0.15)

		InfoPanel.Visible = true
		InfoPanel.GroupTransparency = 1
		InfoPanel.Position = UDim2.new(1, 6, 0.5, 0)
		tween(InfoPanel, {
			GroupTransparency = 0,
			Position = UDim2.new(1, -8, 0.5, 0),
		}, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end)

	Card.MouseLeave:Connect(function()
		tween(Card, { BackgroundColor3 = COLOR.card, BackgroundTransparency = 0.05 }, 0.15)
		tween(Accent, { Size = UDim2.fromOffset(3, 26), BackgroundTransparency = 0.3 }, 0.15)
		tween(IconTile, { BackgroundColor3 = COLOR.cardSoft }, 0.15)
		tween(IconStroke, { Color = BORDER_WHITE, Transparency = 0.9 }, 0.15)

		InfoPanel.Visible = false
		InfoPanel.GroupTransparency = 1
		InfoPanel.Position = UDim2.new(1, -8, 0.5, 0)
	end)

	Card.Activated:Connect(function()
		flashButton(Card, NEON_COLOR)
		popClick(Card)
		task.delay(0.05, function()
			local ok, err = pcall(function()
				return loadstring(data.URL)()
			end)
			if not ok then
				warn("[Not Yet] Error al ejecutar " .. data.Name .. ": " .. tostring(err))
			end
		end)
	end)

	table.insert(scriptCards, {
		card = Card,
		name = data.Name,
		placeId = tostring(data.ID),
		icon = IconImage,
	})
end

-- Iconos de los juegos: una sola petición a la API de miniaturas de Roblox.
-- Si falla o el executor no tiene HttpGet, cada tarjeta conserva su inicial.
task.spawn(function()
	if not httpGetAvailable then
		return
	end
	local ids = {}
	for _, entry in ipairs(scriptCards) do
		table.insert(ids, entry.placeId)
	end
	if #ids == 0 then
		return
	end

	local ok, iconUrls = pcall(function()
		local url = "https://thumbnails.roblox.com/v1/places/gameicons?placeIds="
			.. table.concat(ids, ",")
			.. "&returnPolicy=PlaceHolder&size=150x150&format=Png&isCircular=false"
		local decoded = HttpService:JSONDecode(game:HttpGet(url))
		local urls = {}
		if decoded and type(decoded.data) == "table" then
			for _, item in ipairs(decoded.data) do
				if item.state == "Completed" and type(item.imageUrl) == "string" and item.imageUrl ~= "" then
					urls[tostring(item.targetId)] = item.imageUrl
				end
			end
		end
		return urls
	end)

	if not ok or type(iconUrls) ~= "table" then
		return
	end

	for _, entry in ipairs(scriptCards) do
		local iconUrl = iconUrls[entry.placeId]
		if iconUrl and entry.icon and entry.icon.Parent then
			entry.icon.Image = iconUrl
		end
	end
end)

-- Filtro del buscador
local function applyFilter(rawQuery)
	local query = string.lower((rawQuery or ""):match("^%s*(.-)%s*$") or "")
	local shown = 0
	for _, entry in ipairs(scriptCards) do
		local matches = query == "" or string.find(string.lower(entry.name), query, 1, true) ~= nil
		entry.card.Visible = matches
		if matches then
			shown = shown + 1
		end
	end
	EmptyLabel.Visible = shown == 0
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	applyFilter(SearchBox.Text)
end)

-- ==========================================
-- PÁGINA INFO (contenido del hub, detalles, logo de Discord + invitación)
-- ==========================================
local InfoPage = createPage("InfoPage", "Info", "Información, contenido y enlaces del hub", "v" .. HUB_VERSION, 52)
pages.info = InfoPage

local DiscordButton = new("TextButton", {
	Name = "DiscordButton",
	Position = UDim2.fromOffset(22, 80),
	Size = UDim2.new(1, -44, 0, 76),
	BackgroundColor3 = Color3.fromRGB(27, 30, 48),
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Text = "",
	ZIndex = 2,
	Parent = InfoPage,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 14) }),
	new("UIStroke", { Color = DISCORD_BLURPLE, Transparency = 0.45, Thickness = 1.2 }),
})

local DiscordStroke = DiscordButton:FindFirstChildOfClass("UIStroke")

-- Icono de Discord (con "D" de respaldo por si el asset no carga)
local DiscordIconTile = new("Frame", {
	Name = "DiscordIcon",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 18, 0.5, 0),
	Size = UDim2.fromOffset(44, 44),
	BackgroundColor3 = DISCORD_BLURPLE,
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = DiscordButton,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 12) }),
})

new("TextLabel", {
	Name = "Fallback",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "D",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 20,
	ZIndex = 3,
	Parent = DiscordIconTile,
})

new("ImageLabel", {
	Name = "Image",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = DISCORD_ICON,
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 4,
	Parent = DiscordIconTile,
})

new("TextLabel", {
	Name = "Invite",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(76, 17),
	Size = UDim2.new(0, 300, 0, 22),
	Font = Enum.Font.GothamSemibold,
	Text = DISCORD_INVITE,
	TextColor3 = COLOR.text,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = DiscordButton,
})

new("TextLabel", {
	Name = "Hint",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(76, 41),
	Size = UDim2.new(0, 300, 0, 16),
	Font = Enum.Font.Gotham,
	Text = "Haz clic para copiar la invitación",
	TextColor3 = COLOR.textMuted,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = DiscordButton,
})

local CopyChip = new("Frame", {
	Name = "CopyChip",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -16, 0.5, 0),
	Size = UDim2.fromOffset(92, 28),
	BackgroundColor3 = DISCORD_BLURPLE,
	BackgroundTransparency = 0.2,
	BorderSizePixel = 0,
	ZIndex = 3,
	Parent = DiscordButton,
}, {
	new("UICorner", { CornerRadius = UDim.new(0, 8) }),
})

local CopyLabel = new("TextLabel", {
	Name = "Label",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamSemibold,
	Text = "Copiar",
	TextColor3 = Color3.fromRGB(255, 255, 255),
	TextSize = 11,
	ZIndex = 4,
	Parent = CopyChip,
})

DiscordButton.MouseEnter:Connect(function()
	tween(DiscordButton, { BackgroundColor3 = Color3.fromRGB(34, 38, 62) }, 0.15)
	tween(DiscordStroke, { Transparency = 0.15 }, 0.15)
end)

DiscordButton.MouseLeave:Connect(function()
	tween(DiscordButton, { BackgroundColor3 = Color3.fromRGB(27, 30, 48) }, 0.15)
	tween(DiscordStroke, { Transparency = 0.45 }, 0.15)
end)

local copyToken = 0

local function resetCopyChip()
	tween(CopyChip, { BackgroundColor3 = DISCORD_BLURPLE, BackgroundTransparency = 0.2 }, 0.2)
	tween(CopyLabel, { TextColor3 = Color3.fromRGB(255, 255, 255) }, 0.2)
	CopyLabel.Text = "Copiar"
end

DiscordButton.Activated:Connect(function()
	flashButton(DiscordButton, DISCORD_BLURPLE)
	popClick(DiscordButton)

	local copied = false
	if type(setclipboard) == "function" then
		copied = pcall(setclipboard, DISCORD_LINK)
	end

	copyToken = copyToken + 1
	local token = copyToken

	if copied then
		CopyLabel.Text = "¡Copiado!"
		tween(CopyChip, { BackgroundColor3 = SUCCESS_COLOR, BackgroundTransparency = 0.1 }, 0.15)
		tween(CopyLabel, { TextColor3 = Color3.fromRGB(8, 26, 18) }, 0.15)
	else
		CopyLabel.Text = "No disponible"
		tween(CopyChip, { BackgroundColor3 = DANGER_COLOR, BackgroundTransparency = 0.1 }, 0.15)
		tween(CopyLabel, { TextColor3 = Color3.fromRGB(255, 255, 255) }, 0.15)
	end

	task.delay(1.6, function()
		if token ~= copyToken or not CopyChip.Parent then
			return
		end
		resetCopyChip()
	end)
end)

-- Contenido informativo con scroll
local InfoScroll = new("ScrollingFrame", {
	Name = "InfoScroll",
	Position = UDim2.fromOffset(22, 166),
	Size = UDim2.new(1, -44, 0, 200),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = NEON_COLOR,
	ScrollBarImageTransparency = 0.2,
	ZIndex = 2,
	Parent = InfoPage,
}, {
	new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	}),
})

local function createInfoCard(name, layoutOrder)
	return new("Frame", {
		Name = name,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, -4, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = COLOR.card,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = InfoScroll,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 12) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.93, Thickness = 1 }),
		new("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
		}),
		new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		}),
	})
end

-- Tarjeta 1: qué contiene el hub
local AboutCard = createInfoCard("AboutCard", 1)

new("TextLabel", {
	Name = "AboutTitle",
	LayoutOrder = 1,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "¿Qué contiene Not Yet. Hub?",
	TextColor3 = COLOR.text,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = AboutCard,
})

local aboutFeatures = {
	{
		title = "Interfaz",
		text = "Hub arrastrable con blur, nieve animada, cursor personalizado, reloj de 12 horas, gatito giratorio y de fondo. Se abre y cierra con RightShift.",
	},
	{
		title = "Scripts",
		text = "Lista de scripts con buscador, icono real de cada juego, visitas totales y jugadores activos; se ejecutan con un clic.",
	},
	{
		title = "Private (solo Owner)",
		text = "Jugadores usando el hub en todos los juegos y servidores. Al pulsar a uno se abren sus comandos: Traer, Que se una a mí, Unirse a su servidor, Ir, Congelar/Descongelar, Matar, Cerrar hub y Kick.",
	},
	{
		title = "Rangos",
		text = "Owner (pestaña Private y comandos) y Buyer (rango por defecto para el resto de usuarios).",
	},
	{
		title = "Extras",
		text = "Detección del executor, Discord copiable, actualización automática remota y keysystem de Junkie.",
	},
}

for featureIndex, feature in ipairs(aboutFeatures) do
	new("TextLabel", {
		Name = "Feature_" .. tostring(featureIndex),
		LayoutOrder = featureIndex + 1,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Font = Enum.Font.Gotham,
		RichText = true,
		Text = "<b>" .. feature.title .. ":</b> " .. feature.text,
		TextColor3 = COLOR.textSoft,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 3,
		Parent = AboutCard,
	})
end

-- Tarjeta 2: detalles técnicos del hub
local DetailsCard = createInfoCard("DetailsCard", 2)

new("TextLabel", {
	Name = "DetailsTitle",
	LayoutOrder = 1,
	BackgroundTransparency = 1,
	Size = UDim2.new(1, 0, 0, 18),
	Font = Enum.Font.GothamBold,
	Text = "Detalles del hub",
	TextColor3 = COLOR.text,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 3,
	Parent = DetailsCard,
})

local detailRows = {
	{ label = "Versión del hub", value = "v" .. HUB_VERSION },
	{ label = "Executor", value = executorDisplay },
	{ label = "Atajo del menú", value = "RightShift" },
	{ label = "Scripts disponibles", value = tostring(#scriptList) },
	{ label = "Actualización", value = AUTO_UPDATE_URL ~= "" and "Automática" or "Manual" },
	{ label = "Keysystem", value = "Junkie" },
}

for rowIndex, row in ipairs(detailRows) do
	local rowFrame = new("Frame", {
		Name = "Row_" .. tostring(rowIndex),
		LayoutOrder = rowIndex + 1,
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = DetailsCard,
	})

	new("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 180, 1, 0),
		Font = Enum.Font.Gotham,
		Text = row.label,
		TextColor3 = COLOR.textMuted,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = rowFrame,
	})

	new("TextLabel", {
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 280, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = row.value,
		TextColor3 = COLOR.text,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = rowFrame,
	})
end

new("TextLabel", {
	Name = "InfoFooter",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -20),
	Size = UDim2.new(0, 400, 0, 14),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Gracias por usar Not Yet. Hub",
	TextColor3 = COLOR.textDim,
	TextSize = 10,
	ZIndex = 2,
	Parent = InfoPage,
})

-- ==========================================
-- PÁGINA PRIVATE (SOLO OWNER)
-- ==========================================
if isOwner then
	local PrivatePage = createPage("PrivatePage", "Private", "Jugadores usando el hub en todos los juegos", "Solo Owner", 86)
	pages.private = PrivatePage

	local ScrollPrivate = new("ScrollingFrame", {
		Name = "PlayerList",
		Position = UDim2.fromOffset(22, 80),
		Size = UDim2.new(1, -44, 1, -116),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = NEON_COLOR,
		ScrollBarImageTransparency = 0.2,
		ZIndex = 2,
		Parent = PrivatePage,
	}, {
		new("UIListLayout", {
			Padding = UDim.new(0, 7),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		new("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}),
	})

	local PrivateEmpty = new("TextLabel", {
		Name = "EmptyLabel",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 200),
		Size = UDim2.new(1, -80, 0, 34),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = "No hay jugadores usando el hub ahora mismo",
		TextColor3 = COLOR.textMuted,
		TextSize = 12,
		TextWrapped = true,
		ZIndex = 3,
		Parent = PrivatePage,
	})

	local PrivateFooter = new("TextLabel", {
		Name = "PrivateFooter",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.new(1, -70, 0, 14),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = "Conectando con el servidor...",
		TextColor3 = COLOR.textDim,
		TextSize = 10,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
		Parent = PrivatePage,
	})

	local privateRows = {}
	local privateRosterSignature = ""
	local privateFooterMessage = nil
	local privateFooterMessageTime = 0
	local panelUsername = nil -- jugador abierto en el panel de comandos (nil = lista)
	local panelTarget = nil -- entrada actual del roster seleccionado
	local frozenTargets = {} -- [username] = true si le enviamos "Congelar"
	-- Se definen más abajo, cuando el panel de comandos ya existe:
	local updatePlayerPanel, openPlayerPanel, closePlayerPanel

	local function privateNotify(text, isError)
		privateFooterMessage = text
		privateFooterMessageTime = os.time()
		PrivateFooter.Text = text
		PrivateFooter.TextColor3 = isError and DANGER_COLOR or SUCCESS_COLOR
	end

	-- Devuelve " · Nombre del juego" para jugadores de otro juego (y lanza la consulta).
	local function getGameSuffix(entry)
		if entry.placeId and tostring(entry.placeId) ~= Private.myPlaceId then
			Private.requestPlaceName(entry.placeId)
			local cached = Private.placeNames[tostring(entry.placeId)]
			if cached == nil or cached == "" then
				return " · buscando juego..."
			elseif type(cached) == "string" then
				return " · " .. cached
			end
		end
		return ""
	end

	-- Panel de comandos del jugador seleccionado (se abre al pulsar una fila).
	local PlayerPanel = new("Frame", {
		Name = "PlayerPanel",
		Position = UDim2.fromOffset(22, 78),
		Size = UDim2.new(1, -44, 1, -108),
		BackgroundColor3 = COLOR.window,
		BackgroundTransparency = 0.02,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 12,
		Parent = PrivatePage,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 12) }),
		new("UIStroke", { Color = NEON_COLOR, Transparency = 0.6, Thickness = 1 }),
	})

	local PanelBackButton = new("TextButton", {
		Name = "Back",
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.fromOffset(64, 24),
		BackgroundColor3 = COLOR.card,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Text = "< Volver",
		Font = Enum.Font.GothamSemibold,
		TextColor3 = COLOR.textSoft,
		TextSize = 10,
		ZIndex = 14,
		Parent = PlayerPanel,
	}, {
		new("UICorner", { CornerRadius = UDim.new(0, 7) }),
		new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.9, Thickness = 1 }),
	})

	local PanelAvatar = new("Frame", {
		Name = "Avatar",
		Position = UDim2.fromOffset(86, 8),
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = COLOR.cardSoft,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 14,
		Parent = PlayerPanel,
	}, {
		new("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local PanelInitial = new("TextLabel", {
		Name = "Initial",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "?",
		TextColor3 = COLOR.textSoft,
		TextSize = 15,
		ZIndex = 15,
		Parent = PanelAvatar,
	})

	local PanelHeadshot = new("ImageLabel", {
		Name = "Headshot",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = "",
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 16,
		Parent = PanelAvatar,
	})

	local PanelName = new("TextLabel", {
		Name = "PlayerName",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(134, 7),
		Size = UDim2.new(1, -148, 0, 18),
		Font = Enum.Font.GothamBold,
		Text = "",
		TextColor3 = COLOR.text,
		TextSize = 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = PlayerPanel,
	})

	local PanelStatus = new("TextLabel", {
		Name = "PlayerStatus",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(134, 26),
		Size = UDim2.new(1, -148, 0, 14),
		Font = Enum.Font.Gotham,
		Text = "",
		TextColor3 = COLOR.textMuted,
		TextSize = 10,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = PlayerPanel,
	})

	new("Frame", {
		Name = "Divider",
		Position = UDim2.new(0, 14, 0, 54),
		Size = UDim2.new(1, -28, 0, 1),
		BackgroundColor3 = BORDER_WHITE,
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		ZIndex = 13,
		Parent = PlayerPanel,
	})

	new("TextLabel", {
		Name = "CommandsTitle",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 62),
		Size = UDim2.fromOffset(200, 14),
		Font = Enum.Font.GothamBold,
		Text = "COMANDOS",
		TextColor3 = COLOR.textDim,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = PlayerPanel,
	})

	local PanelHint = new("TextLabel", {
		Name = "Hint",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 238),
		Size = UDim2.new(1, -32, 0, 46),
		Font = Enum.Font.Gotham,
		Text = "",
		TextColor3 = COLOR.textMuted,
		TextSize = 10,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 14,
		Parent = PlayerPanel,
	})

	-- Botones de comando del panel (2 columnas x 4 filas).
	local panelActions = {}
	local panelButtonMeta = {}

	local function createPanelButton(key, col, rowIndex, danger)
		local meta = { enabled = false, danger = danger, hint = "" }
		local btn = new("TextButton", {
			Name = "Cmd_" .. key,
			Position = UDim2.new(col == 1 and 0 or 0.5, col == 1 and 14 or 6, 0, 82 + (rowIndex - 1) * 38),
			Size = UDim2.new(0.5, -20, 0, 34),
			BackgroundColor3 = COLOR.card,
			BackgroundTransparency = 0.5,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Text = "",
			Font = Enum.Font.GothamSemibold,
			TextColor3 = COLOR.textDim,
			TextSize = 11,
			TextTransparency = 0.3,
			ZIndex = 14,
			Parent = PlayerPanel,
		}, {
			new("UICorner", { CornerRadius = UDim.new(0, 8) }),
			new("UIStroke", { Color = BORDER_WHITE, Transparency = 0.9, Thickness = 1 }),
		})
		meta.button = btn
		meta.stroke = btn:FindFirstChildOfClass("UIStroke")
		panelButtonMeta[key] = meta

		btn.MouseEnter:Connect(function()
			if not meta.enabled then
				return
			end
			tween(btn, {
				BackgroundColor3 = meta.danger and Color3.fromRGB(58, 25, 34) or COLOR.cardHover,
				TextColor3 = meta.danger and DANGER_COLOR or NEON_COLOR,
			}, 0.12)
			if meta.hint ~= "" then
				PanelHint.Text = meta.hint
				PanelHint.TextColor3 = meta.danger and DANGER_COLOR or COLOR.textSoft
			end
		end)

		btn.MouseLeave:Connect(function()
			if not meta.enabled then
				return
			end
			if panelTarget then
				updatePlayerPanel(panelTarget)
			end
		end)

		btn.Activated:Connect(function()
			if not meta.enabled then
				return
			end
			popClick(btn)
			flashButton(btn, meta.danger and DANGER_COLOR or NEON_COLOR)
			local action = panelActions[key]
			if action then
				action()
			end
		end)

		return btn
	end

	createPanelButton("bring", 1, 1, false)
	createPanelButton("bringRemote", 2, 1, false)
	createPanelButton("join", 1, 2, false)
	createPanelButton("goto", 2, 2, false)
	createPanelButton("freeze", 1, 3, false)
	createPanelButton("kill", 2, 3, true)
	createPanelButton("hub", 1, 4, false)
	createPanelButton("kick", 2, 4, true)

	local function setPanelButton(key, text, enabled, hint)
		local meta = panelButtonMeta[key]
		if not meta then
			return
		end
		local btn = meta.button
		meta.enabled = enabled
		meta.hint = hint or ""
		btn.Text = text
		btn.BackgroundColor3 = COLOR.card
		btn.BackgroundTransparency = enabled and 0 or 0.5
		btn.TextColor3 = enabled and (meta.danger and Color3.fromRGB(255, 150, 160) or COLOR.textSoft) or COLOR.textDim
		btn.TextTransparency = enabled and 0 or 0.3
		if meta.stroke then
			meta.stroke.Color = (enabled and meta.danger) and DANGER_COLOR or BORDER_WHITE
			meta.stroke.Transparency = (enabled and meta.danger) and 0.55 or 0.9
		end
	end

	updatePlayerPanel = function(entry)
		if not entry or not PlayerPanel.Visible then
			return
		end
		local sameServer = entry.jobId == Private.myJobId
		local samePlace = entry.placeId ~= nil and tostring(entry.placeId) == Private.myPlaceId
		local statusText, statusColor
		if sameServer then
			statusText = "En este servidor"
			statusColor = SUCCESS_COLOR
		elseif samePlace then
			statusText = "En otro servidor"
			statusColor = COLOR.textMuted
		else
			statusText = "En otro juego" .. getGameSuffix(entry)
			statusColor = COLOR.textMuted
		end

		PanelName.Text = entry.username
		PanelInitial.Text = string.upper(string.sub(entry.username, 1, 1))
		if entry.userId and entry.userId > 0 then
			PanelHeadshot.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(entry.userId) .. "&w=96&h=96"
			PanelHeadshot.Visible = true
		else
			PanelHeadshot.Image = ""
			PanelHeadshot.Visible = false
		end
		PanelStatus.Text = statusText
		PanelStatus.TextColor3 = statusColor

		local knownServer = Private.myJobId ~= "local" and Private.myPlaceId ~= "0"
		local canBringRemote = (not sameServer) and knownServer and entry.placeId ~= nil and entry.jobId ~= "local"
		local canJoin = (not sameServer) and entry.placeId ~= nil and entry.jobId ~= "local"
		local isFrozen = frozenTargets[entry.username] == true

		setPanelButton("bring", "Traer", sameServer, "Mueve el personaje del jugador a tu lado ahora mismo.")
		setPanelButton("bringRemote", "Que se una a mí", canBringRemote, "Hace que el jugador viaje a tu servidor actual.")
		setPanelButton("join", "Unirse a su servidor", canJoin, "Teletransporta tu cliente al servidor exacto del jugador.")
		setPanelButton("goto", "Ir", sameServer, "Teletransporta tu personaje junto al jugador.")
		setPanelButton(
			"freeze",
			isFrozen and "Descongelar" or "Congelar",
			true,
			isFrozen and "Libera al jugador para que pueda volver a moverse." or "Inmoviliza al jugador en su posición actual."
		)
		setPanelButton("kill", "Matar", true, "Mata al personaje del jugador (puede variar según el juego).")
		setPanelButton("hub", "Cerrar hub", true, "Cierra el panel del hub en el cliente del jugador.")
		setPanelButton("kick", "Kick", true, "Expulsa al jugador de la partida desde su propio cliente.")

		if sameServer then
			PanelHint.Text = "Está en tu servidor: puedes traerlo a tu lado, ir a él, congelarlo, matarlo, cerrar su hub o kickearlo. Pasa el cursor por un comando para ver qué hace."
		else
			PanelHint.Text = "Está en otro servidor: puedes unirte a su servidor, hacer que se una al tuyo, congelarlo, matarlo, cerrar su hub o kickearlo. Pasa el cursor por un comando para ver qué hace."
		end
		PanelHint.TextColor3 = COLOR.textMuted
	end

	local function sendTargetCommand(action, successText)
		local entry = panelTarget
		if not entry then
			return false
		end
		local target = { username = entry.username, userId = entry.userId }
		if Private.sendCommand(action, target) then
			privateNotify(successText, false)
			return true
		end
		if Private.publishError == "rate" then
			privateNotify("No se pudo enviar: ntfy.sh limitó los envíos, espera unos minutos", true)
		elseif Private.publishError == "offline" then
			privateNotify("No se pudo enviar: tu executor no permite conexiones HTTP", true)
		else
			privateNotify("No se pudo enviar el comando (revisa la conexión)", true)
		end
		return false
	end

	panelActions.bring = function()
		local entry = panelTarget
		if not entry then
			return
		end
		sendTargetCommand("bring", "Traer enviado a " .. entry.username)
	end

	panelActions.bringRemote = function()
		local entry = panelTarget
		if not entry then
			return
		end
		sendTargetCommand("bring", "Que se una enviado: " .. entry.username .. " viajará a tu servidor")
	end

	panelActions.join = function()
		local entry = panelTarget
		if not entry then
			return
		end
		local ok, err = Private.teleportToServer(entry.placeId, entry.jobId)
		if ok then
			privateNotify("Uniéndote al servidor de " .. entry.username .. "...", false)
		else
			privateNotify("No se pudo unir: " .. tostring(err), true)
		end
	end

	panelActions.goto = function()
		local entry = panelTarget
		if not entry then
			return
		end
		local ok, err = Private.teleportSelfTo(entry.username, 4)
		if ok then
			privateNotify("Teletransportado a " .. entry.username, false)
		else
			privateNotify(err or ("No se pudo ir con " .. entry.username), true)
		end
	end

	panelActions.freeze = function()
		local entry = panelTarget
		if not entry then
			return
		end
		local freezing = not frozenTargets[entry.username]
		local text = (freezing and "Congelación enviada a " or "Descongelación enviada a ") .. entry.username
		if sendTargetCommand("freeze", text) then
			if freezing then
				frozenTargets[entry.username] = true
			else
				frozenTargets[entry.username] = nil
			end
			updatePlayerPanel(entry)
		end
	end

	panelActions.kill = function()
		local entry = panelTarget
		if not entry then
			return
		end
		if sendTargetCommand("kill", "Matar enviado a " .. entry.username) then
			frozenTargets[entry.username] = nil
			updatePlayerPanel(entry)
		end
	end

	panelActions.hub = function()
		local entry = panelTarget
		if not entry then
			return
		end
		sendTargetCommand("hub", "Cierre del hub enviado a " .. entry.username)
	end

	panelActions.kick = function()
		local entry = panelTarget
		if not entry then
			return
		end
		if sendTargetCommand("kick", "Kick enviado a " .. entry.username) then
			frozenTargets[entry.username] = nil
			updatePlayerPanel(entry)
		end
	end

	closePlayerPanel = function()
		panelUsername = nil
		panelTarget = nil
		PlayerPanel.Visible = false
		ScrollPrivate.Visible = true
		PrivateEmpty.Visible = (#Private.getRoster() == 0)
	end

	openPlayerPanel = function(entry)
		panelUsername = entry.username
		panelTarget = entry
		PlayerPanel.Visible = true
		ScrollPrivate.Visible = false
		PrivateEmpty.Visible = false
		updatePlayerPanel(entry)
	end

	PanelBackButton.MouseEnter:Connect(function()
		tween(PanelBackButton, { BackgroundColor3 = COLOR.cardHover, TextColor3 = NEON_COLOR }, 0.12)
	end)

	PanelBackButton.MouseLeave:Connect(function()
		tween(PanelBackButton, { BackgroundColor3 = COLOR.card, TextColor3 = COLOR.textSoft }, 0.12)
	end)

	PanelBackButton.Activated:Connect(function()
		popClick(PanelBackButton)
		closePlayerPanel()
	end)

	-- Fila de jugador: avatar, nombre, estado. Al pulsarla se abre su panel de comandos.
	local function createPlayerRow(entry, order, isSelf, isOwnerRow)
		local sameServer = entry.jobId == Private.myJobId
		local samePlace = entry.placeId ~= nil and tostring(entry.placeId) == Private.myPlaceId
		local row = new("Frame", {
			Name = "Player_" .. entry.username,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 50),
			BackgroundColor3 = COLOR.card,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = ScrollPrivate,
		}, {
			new("UICorner", { CornerRadius = UDim.new(0, 11) }),
			new("UIStroke", {
				Color = isSelf and NEON_COLOR or BORDER_WHITE,
				Transparency = isSelf and 0.55 or 0.93,
				Thickness = 1,
			}),
		})

		local avatar = new("Frame", {
			Name = "Avatar",
			Position = UDim2.fromOffset(10, 9),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = COLOR.cardSoft,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 4,
			Parent = row,
		}, {
			new("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})

		new("TextLabel", {
			Name = "Initial",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = string.upper(string.sub(entry.username, 1, 1)),
			TextColor3 = COLOR.textSoft,
			TextSize = 14,
			ZIndex = 4,
			Parent = avatar,
		})

		if entry.userId and entry.userId > 0 then
			new("ImageLabel", {
				Name = "Headshot",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(entry.userId) .. "&w=48&h=48",
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = 5,
				Parent = avatar,
			})
		end

		local otherServerText
		if sameServer then
			otherServerText = "En este servidor"
		elseif samePlace then
			otherServerText = "En otro servidor"
		else
			otherServerText = "En otro juego" .. getGameSuffix(entry)
		end
		local statusText
		local statusColor
		if isSelf then
			statusText = "Tú · En este servidor"
			statusColor = NEON_COLOR
		elseif isOwnerRow then
			statusText = "OWNER · " .. otherServerText
			statusColor = Color3.fromRGB(255, 105, 190)
		elseif sameServer then
			statusText = "En este servidor"
			statusColor = SUCCESS_COLOR
		else
			statusText = otherServerText
			statusColor = COLOR.textMuted
		end

		new("TextLabel", {
			Name = "Name",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(50, 7),
			Size = UDim2.new(1, -150, 0, 17),
			Font = Enum.Font.GothamSemibold,
			Text = entry.username .. (isSelf and " (tú)" or ""),
			TextColor3 = isSelf and Color3.fromRGB(255, 255, 255) or COLOR.text,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
			Parent = row,
		})

		new("TextLabel", {
			Name = "Status",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(50, 25),
			Size = UDim2.new(1, -150, 0, 14),
			Font = Enum.Font.Gotham,
			Text = statusText,
			TextColor3 = statusColor,
			TextSize = 10,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 5,
			Parent = row,
		})

		local function createRowTag(name, text, color)
			new("TextLabel", {
				Name = name,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(116, 16),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamSemibold,
				Text = text,
				TextColor3 = color,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 5,
				Parent = row,
			})
		end

		if isSelf then
			createRowTag("SelfTag", "Este eres tú", NEON_COLOR)
			return row
		end

		if isOwnerRow then
			-- Los Owner son inmunes: su fila no abre el panel de comandos.
			createRowTag("OwnerTag", "OWNER", Color3.fromRGB(255, 105, 190))
			return row
		end

		createRowTag("CommandsTag", "Comandos >", COLOR.textMuted)

		-- Toda la fila es clicable: abre el panel de comandos del jugador.
		local openButton = new("TextButton", {
			Name = "OpenPanel",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 8,
			Parent = row,
		})

		openButton.MouseEnter:Connect(function()
			tween(row, { BackgroundColor3 = COLOR.cardHover }, 0.12)
		end)

		openButton.MouseLeave:Connect(function()
			tween(row, { BackgroundColor3 = COLOR.card }, 0.12)
		end)

		openButton.Activated:Connect(function()
			popClick(openButton)
			openPlayerPanel(entry)
		end)

		return row
	end

	-- Reconstruye la lista solo si cambió (evita parpadeos) y actualiza el pie.
	local function refreshPrivateUI(force)
		if not PrivatePage or not PrivatePage.Parent then
			return -- el hub ya se destruyó (por ejemplo, tras teletransportarse)
		end
		local list = Private.getRoster()
		local signatureParts = {}
		for i, entry in ipairs(list) do
			signatureParts[i] = entry.username .. ":" .. tostring(entry.userId) .. ":" .. entry.jobId
				.. ":" .. tostring(entry.placeId)
		end
		local signature = table.concat(signatureParts, "|")
		if force or signature ~= privateRosterSignature then
			privateRosterSignature = signature
			for _, row in ipairs(privateRows) do
				if row and row.Parent then
					row:Destroy()
				end
			end
			privateRows = {}
			for index, entry in ipairs(list) do
				local isSelf = entry.username == Private.myName
				local isOwnerRow = Private.isOwnerIdentity(entry.username, entry.userId)
				privateRows[index] = createPlayerRow(entry, index, isSelf, isOwnerRow)
			end
		end

		-- Panel de comandos abierto: si el jugador sigue en línea se refresca
		-- (cambios de servidor, nombre del juego, estado congelado...); si ya
		-- no está, se cierra y se avisa en el pie.
		if panelUsername then
			local selected = nil
			for _, entry in ipairs(list) do
				if entry.username == panelUsername then
					selected = entry
					break
				end
			end
			if selected then
				panelTarget = selected
				updatePlayerPanel(selected)
			else
				local goneName = panelUsername
				frozenTargets[goneName] = nil
				closePlayerPanel()
				privateNotify(goneName .. " ya no está usando el hub", true)
			end
		end
		PrivateEmpty.Visible = (not PlayerPanel.Visible) and (#list == 0)

		local now = os.time()
		if privateFooterMessage and (now - privateFooterMessageTime) < 5 then
			return
		end
		local count = #list
		local noun = count == 1 and "jugador" or "jugadores"
		if not httpGetAvailable then
			PrivateFooter.Text = "Sin conexión HTTP: tu executor no permite game:HttpGet"
			PrivateFooter.TextColor3 = DANGER_COLOR
		elseif Private.publishError and (now - Private.publishErrorAt) < 30 then
			if Private.publishError == "rate" then
				PrivateFooter.Text = "ntfy.sh limitó los envíos (espera un momento); la recepción sigue activa"
			else
				PrivateFooter.Text = "No se pudo publicar en ntfy.sh (revisa tu conexión)"
			end
			PrivateFooter.TextColor3 = DANGER_COLOR
		elseif Private.transport == "ws" then
			PrivateFooter.Text = string.format("Tiempo real · En línea: %d %s", count, noun)
			PrivateFooter.TextColor3 = SUCCESS_COLOR
		elseif Private.transport == "poll" then
			if Private.lastPollOk == 0 or Private.failCount > 0 then
				PrivateFooter.Text = "Sin conexión con el servidor, reintentando..."
				PrivateFooter.TextColor3 = DANGER_COLOR
			else
				local age = math.max(0, now - Private.lastPollOk)
				PrivateFooter.Text = string.format("En línea: %d %s · actualizado hace %d s (modo polling)", count, noun, age)
				PrivateFooter.TextColor3 = COLOR.textDim
			end
		elseif Private.failCount > 0 then
			PrivateFooter.Text = "Reconectando con el servidor..."
			PrivateFooter.TextColor3 = DANGER_COLOR
		else
			PrivateFooter.Text = "Conectando con el servidor..."
			PrivateFooter.TextColor3 = COLOR.textDim
		end
	end
	Private.refreshUI = refreshPrivateUI
	refreshPrivateUI()
end

-- ==========================================
-- CAMBIO DE PESTAÑA (animación de entrada/salida)
-- ==========================================
local pageAnimToken = 0
local TAB_ORDER = isOwner
	and { main = 1, scripts = 2, private = 3, info = 4 }
	or { main = 1, scripts = 2, info = 3 }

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

	-- La página anterior se desvanece y se desplaza
	if outgoing and outgoing.Visible then
		tween(outgoing, {
			GroupTransparency = 1,
			Position = UDim2.new(0, goingRight and -16 or 16, 0, 0),
		}, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end

	-- La página nueva entra deslizándose y fundiéndose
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
-- ABRIR / CERRAR EL HUB (RightShift o botón ×)
-- ==========================================
local function getFitScale()
	local viewport = camera.ViewportSize
	local scaleX = (viewport.X - 40) / FRAME_WIDTH
	local scaleY = (viewport.Y - 40) / FRAME_HEIGHT
	return math.clamp(math.min(scaleX, scaleY), 0.45, 1)
end

local function setHubOpen(open, animate)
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

closeHub = function()
	if not isUIOpen or not ScreenGui.Parent then
		return
	end
	setHubOpen(false, true)
end

CloseButton.Activated:Connect(function()
	flashButton(CloseButton, DANGER_COLOR)
	popClick(CloseButton)
	task.delay(0.06, closeHub)
end)

-- Atajo de teclado: RightShift
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.RightShift and not gameProcessed then
		setHubOpen(not isUIOpen, true)
	end

	-- Pulso del cursor al hacer clic
	if isUIOpen and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		pulseCursor()
	end
end)

-- Mantener la escala al cambiar el tamaño de la ventana
camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	if isUIOpen then
		hubScale.Scale = getFitScale()
	end
end)

-- ==========================================
-- BUCLE DE RENDER: logo giratorio, cursor y nieve
-- ==========================================
local logoRotation = 0

local renderConnection
renderConnection = RunService.RenderStepped:Connect(function(dt)
	if not ScreenGui.Parent then
		if renderConnection then
			renderConnection:Disconnect()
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
-- Si el rango es Owner, el hub se abre directamente en la ventana de
-- comandos "Private"; el resto de usuarios entra en "Main".
switchTab(isOwner and "private" or "main", false)

local initialScale = getFitScale()
hubScale.Scale = initialScale * 0.94
tween(hubScale, { Scale = initialScale }, 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
tween(BlurEffect, { Size = BLUR_SIZE }, 0.35)

-- Panel Private: anuncia tu presencia y escucha comandos mientras el hub siga vivo
task.spawn(Private.loop)

