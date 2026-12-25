--[[ Arsenal BiS - Nucleo/Nucleo.lua
     Base del addon: eventos, mensajes internos, temporizadores, ajustes guardados y órdenes de chat.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local ADDON, A = ...
ArsenalBiS = A
A.version = GetAddOnMetadata(ADDON, "Version") or "2.0.0"
A.MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
A.DEDICATORIA = "Creado por Don Arequipa - Líder de la Comunidad Wargames"

function A:Decir(...)
	DEFAULT_CHAT_FRAME:AddMessage("|cff5fd0f0Arsenal BiS|r: " .. table.concat({ ... }, " "))
end

local function Proteger(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then geterrorhandler()(err) end
end

-- eventos del juego y mensajes propios ---------------------------------------
local oyente, delJuego, propios = CreateFrame("Frame"), {}, {}
function A:Evento(nombre, fn)
	if not delJuego[nombre] then delJuego[nombre] = {}; oyente:RegisterEvent(nombre) end
	table.insert(delJuego[nombre], fn)
end
oyente:SetScript("OnEvent", function(_, nombre, ...)
	for _, fn in ipairs(delJuego[nombre]) do Proteger(fn, ...) end
end)
function A:Oir(mensaje, fn) propios[mensaje] = propios[mensaje] or {}; table.insert(propios[mensaje], fn) end
function A:Emitir(mensaje, ...) for _, fn in ipairs(propios[mensaje] or {}) do Proteger(fn, ...) end end

-- temporizadores: A:Luego(segundos, función, clave). Con clave, el nuevo sustituye al pendiente ------------
local espera, reloj = {}, CreateFrame("Frame")
reloj:Hide()
reloj:SetScript("OnUpdate", function(self)
	local ahora, listos = GetTime(), nil
	for i = #espera, 1, -1 do
		if ahora >= espera[i].cuando then listos = listos or {}; table.insert(listos, 1, table.remove(espera, i)) end
	end
	if #espera == 0 then self:Hide() end
	if listos then for _, x in ipairs(listos) do Proteger(x.fn) end end
end)
function A:Luego(seg, fn, clave)
	if clave then
		for i = #espera, 1, -1 do if espera[i].clave == clave then table.remove(espera, i) end end
	end
	espera[#espera + 1] = { cuando = GetTime() + seg, fn = fn, clave = clave }
	reloj:Show()
end

-- ajustes --------------------------------------------------------------------
local CUENTA = {
	letra = { font = "", letra = 1, escala = 1 },
	descripcion = { activa = true, soloMiClase = false, conMayus = false, lineas = 5, origen = true },
	avisos = { dado = true, botin = true, banda = true, entrar = true, sonido = true, soloMejora = true },
	minimapa = { ver = true, angulo = 205 },
	ventana = {},
	propias = {},        -- [clase][especialización][fase][ranura] = { objetos = {}, mejoras = {} }
	personajes = {},     -- resumen de avance de cada personaje de la cuenta
}
local PERSONAJE = { eleccion = {}, deseos = {}, banco = {} }
local function Completar(t, base)
	for k, v in pairs(base) do
		if type(v) == "table" then
			if type(t[k]) ~= "table" then t[k] = {} end
			Completar(t[k], v)
		elseif t[k] == nil then t[k] = v end
	end
	return t
end

A:Evento("ADDON_LOADED", function(nombre)
	if nombre ~= ADDON then return end
	ArsenalBiSCuenta = Completar(ArsenalBiSCuenta or {}, CUENTA)
	ArsenalBiSPersonaje = Completar(ArsenalBiSPersonaje or {}, PERSONAJE)
	A.db, A.pj = ArsenalBiSCuenta, ArsenalBiSPersonaje
	A.Letra:Init(function() return A.db.letra end)
	A:Emitir("CARGADO")
end)
A:Evento("PLAYER_LOGIN", function()
	A.nombre, A.reino = UnitName("player"), GetRealmName()
	A.clase = select(2, UnitClass("player"))
	A.alianza = UnitFactionGroup("player") == "Alliance"
	A:Emitir("ENTRAR")
end)

-- órdenes --------------------------------------------------------------------
local ORDENES = {
	{ "equipo", "tu equipo frente a la lista" }, { "listas", "las listas de todas las clases" },
	{ "plan", "dónde cae lo que te falta" }, { "deseos", "tu lista de deseos" },
	{ "buscar", "para quién es un objeto (nombre o enlace)" }, { "personajes", "el avance de tus personajes" },
	{ "ajustes", "las opciones" },
}
SLASH_ARSENALBIS1, SLASH_ARSENALBIS2, SLASH_ARSENALBIS3 = "/arsenal", "/arsenalbis", "/bis"
SlashCmdList.ARSENALBIS = function(texto)
	local orden, resto = (texto or ""):match("^%s*(%S*)%s*(.-)%s*$")
	orden = (orden or ""):lower()
	if orden == "" then A.UI:Alternar() return end
	for _, o in ipairs(ORDENES) do
		if o[1] == orden then
			A.UI:Abrir(orden)
			if orden == "buscar" and resto ~= "" then A.UI:Buscar(resto) end
			return
		end
	end
	A:Decir("órdenes de |cffffffff/arsenal|r:")
	for _, o in ipairs(ORDENES) do DEFAULT_CHAT_FRAME:AddMessage("  |cffffffff" .. o[1] .. "|r  " .. o[2]) end
end
