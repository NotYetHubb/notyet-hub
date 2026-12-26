-- Not Yet. Rancheria v1.0 - loader que descarga la ultima version desde GitHub.
-- Ejecuta este script (o ponlo en auto-execute): cada vez que se ejecute
-- descargara Rancheria.lua del repositorio y abrira la interfaz estilo Not Yet.
-- Sin keysystem. Atajo: RightShift abre / cierra el menu.

local RANCHERIA_URL = "https://raw.githubusercontent.com/NotYetHubb/notyet-hub/main/Rancheria.lua"
local source = game:HttpGet(RANCHERIA_URL .. "?_nyh=" .. tostring(os.time()), true)
loadstring(source)()
