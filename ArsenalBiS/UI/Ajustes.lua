--[[ Arsenal BiS - UI/Ajustes.lua
     Página «Ajustes» y entrada en Interfaz > Accesorios.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local K = A.Kit
local P = { clave = "ajustes", nombre = "Ajustes", glifo = 7, detalle = "Los cambios se guardan al momento." }
A.UI:Pagina(P)

local function Tarjeta(f, titulo, x, y, w, h)
	local t = K.Panel(f, K.COLOR.placa, true, 8); t:SetPoint("TOPLEFT", x, -y); t:SetSize(w, h)
	local n = K.Texto(t, 14, "acento"); n:SetPoint("TOPLEFT", 16, -14); n:SetText(titulo)
	local sig = 40
	function t:Opcion(texto, detalle, tabla, clave, alCambiar)
		local b = K.Interruptor(self, texto, detalle, function() return A.db[tabla][clave] end, function(v) A.db[tabla][clave] = v; if alCambiar then alCambiar() end end)
		b:SetPoint("TOPLEFT", 16, -sig); b:SetPoint("RIGHT", -12, 0)
		sig = sig + b:GetHeight() + 6
		return b
	end
	return t
end
function P:Crear(f)
	local d = Tarjeta(f, "Descripción de los objetos", 0, 0, 476, 296)
	d:Opcion("Enseñar para quién es cada objeto", "Especialización, puesto y fase, dentro de la descripción", "descripcion", "activa")
	d:Opcion("Solo las especializaciones de mi clase", nil, "descripcion", "soloMiClase")
	d:Opcion("Solo con Mayús pulsada", nil, "descripcion", "conMayus")
	d:Opcion("Decir de dónde sale", "Si Pathwatch Boss Loot ya lo dice, aquí no se repite", "descripcion", "origen")
	local n = K.Texto(d, 12); n:SetPoint("TOPLEFT", 16, -212); n:SetText("Líneas como mucho")
	self.lineas = {}
	for i, v in ipairs({ 3, 5, 8, 12 }) do
		local b = K.Boton(d, tostring(v), 44, 26, function() A.db.descripcion.lineas = v; P:Pintar() end)
		b:SetPoint("TOPLEFT", 180 + (i - 1) * 50, -206); b.v = v; self.lineas[i] = b
	end
	local a = Tarjeta(f, "Avisos", 488, 0, 476, 296)
	a:Opcion("Cuando algo mío sale a dados", nil, "avisos", "dado")
	a:Opcion("Cuando está en el botín que abro", nil, "avisos", "botin")
	a:Opcion("Cuando lo anuncian en aviso de banda", nil, "avisos", "banda")
	a:Opcion("Al entrar en una instancia donde cae algo mío", nil, "avisos", "entrar")
	a:Opcion("Solo si mejora lo que tengo", "Apagado: avisa de todo lo que esté en tu lista", "avisos", "soloMejora")
	a:Opcion("Con sonido", nil, "avisos", "sonido")
	local v = Tarjeta(f, "Ventana", 0, 308, 476, 206)
	A.Letra:Controls(v, 16, -40, { texto = K.COLOR.texto, tenue = K.COLOR.tenue, acento = { .37, .82, .94 }, fondo = K.COLOR.honda }, true, 280)
	local m = Tarjeta(f, "Arsenal BiS", 488, 308, 476, 206)
	m:Opcion("Botón en el minimapa", nil, "minimapa", "ver", function() A.Minimapa:Pintar() end)
	local e = m:CreateTexture(nil, "ARTWORK"); e:SetTexture(A.MEDIA .. "Emblema"); e:SetSize(96, 96); e:SetPoint("BOTTOMLEFT", 12, 16)
	local t = K.Texto(m, 12); t:SetPoint("TOPLEFT", 122, -96); t:SetPoint("RIGHT", -14, 0); t:SetText("Versión " .. A.version .. "\n" .. A.DEDICATORIA)
	local t2 = K.Texto(m, 10, "tenue"); t2:SetPoint("TOPLEFT", 122, -134); t2:SetPoint("RIGHT", -14, 0); t2:SetText("Código, arte e interfaz propios, con todos los derechos reservados (LICENCIA.txt). Procedencia de las listas: Datos\\AVISO-LISTAS.txt")
end
function P:Pintar() for _, b in ipairs(self.lineas) do b:Activo(A.db.descripcion.lineas == b.v) end end

-- Interfaz > Accesorios: solo la puerta de entrada
local puerta = CreateFrame("Frame"); puerta.name = "Arsenal BiS"; puerta:Hide()
puerta:SetScript("OnShow", function(self)
	self:SetScript("OnShow", nil)
	local e = self:CreateTexture(nil, "ARTWORK"); e:SetTexture(A.MEDIA .. "Emblema"); e:SetSize(128, 128); e:SetPoint("TOP", 0, -50)
	local t = K.Texto(self, 20); t:SetPoint("TOP", e, "BOTTOM", 0, -8); t:SetText("Arsenal BiS " .. A.version)
	local d = K.Texto(self, 11, "tenue"); d:SetPoint("TOP", t, "BOTTOM", 0, -6); d:SetText(A.DEDICATORIA)
	local function Ir(p) return function() InterfaceOptionsFrame:Hide(); if GameMenuFrame:IsShown() then HideUIPanel(GameMenuFrame) end A.UI:Abrir(p) end end
	local a = K.Boton(self, "Abrir", 130, 30, Ir("equipo"), "fuerte"); a:SetPoint("TOP", d, "BOTTOM", -70, -20)
	local b = K.Boton(self, "Ajustes", 130, 30, Ir("ajustes")); b:SetPoint("LEFT", a, "RIGHT", 10, 0)
end)
InterfaceOptions_AddCategory(puerta)
