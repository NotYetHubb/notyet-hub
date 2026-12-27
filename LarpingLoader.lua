--[[
	LarpingLoader — cargador de Larping v1.1
	Uso en tu executor:
	  loadstring(game:HttpGet("https://raw.githubusercontent.com/NotYetHubb/notyet-hub/main/LarpingLoader.lua"))()
]]

local URL = "https://raw.githubusercontent.com/NotYetHubb/notyet-hub/main/Larping.lua"

local function fetch(url)
	if type(game) == "table" and type(game.HttpGet) == "function" then
		return game:HttpGet(url)
	end
	if type(request) == "function" then
		local res = request({ Url = url, Method = "GET" })
		if res and res.Body then
			return res.Body
		end
		error("Respuesta HTTP vacía")
	end
	if type(http_request) == "function" then
		local res = http_request({ Url = url, Method = "GET" })
		if res and res.Body then
			return res.Body
		end
		error("Respuesta HTTP vacía")
	end
	error("Tu executor no soporta peticiones HTTP")
end

local sep = URL:find("?", 1, true) and "&" or "?"
local ok, source = pcall(fetch, URL .. sep .. "t=" .. tostring(os.time()))
if not ok or type(source) ~= "string" or #source == 0 then
	error("[Larping] No se pudo descargar el script: " .. tostring(source))
end

local chunk, compileErr = loadstring(source, "Larping")
if not chunk then
	error("[Larping] Error de compilación: " .. tostring(compileErr))
end

local runOk, result = pcall(chunk)
if not runOk then
	error("[Larping] Error de ejecución: " .. tostring(result))
end

return result
