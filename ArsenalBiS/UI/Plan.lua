--[[ Arsenal BiS - UI/Plan.lua
     Página «Plan»: dónde cae lo que te falta, agrupado por instancia y jefe, con lo más provechoso arriba.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local K, C, O = A.Kit, A.Catalogo, A.Objetos
local P = { clave = "plan", nombre = "Plan de botín", corto = "Plan", glifo = 3, seleccion = true, detalle = "Dónde cae lo que te falta de esta lista. Arriba, donde más objetos tuyos salen." }
A.UI:Pagina(P)

function P:Crear(f)
	self.modo = K.Boton(f, "", 210, 28, function() P.todo = not P.todo; P:Pintar() end); self.modo:SetPoint("TOPLEFT")
	K.Ayuda(self.modo, "Qué se busca", "Solo el objetivo de cada casilla, o cualquier objeto de la lista que mejore lo que tienes.")
	self.deseos = K.Boton(f, "Sumar mis deseos", 150, 28, function(b) P.conDeseos = not P.conDeseos; P:Pintar() end); self.deseos:SetPoint("LEFT", self.modo, "RIGHT", 6, 0)
	self.chat = K.Boton(f, "Al chat", 90, 28, function(b)
		A.UI:MenuChat(b, function()
			local ids = {}
			for _, x in ipairs(P.falta) do ids[#ids + 1] = x.id end
			return A.UI:LineasDe("Arsenal BiS · busco:", ids)
		end)
	end)
	self.chat:SetPoint("LEFT", self.deseos, "RIGHT", 6, 0)
	self.nota = K.Texto(f, 12, "tenue"); self.nota:SetPoint("LEFT", self.chat, "RIGHT", 14, 0); self.nota:SetPoint("RIGHT"); self.nota:SetHeight(28)
	local z = K.Zona(f); z:SetPoint("TOPLEFT", 0, -38); z:SetPoint("BOTTOMRIGHT"); self.zona = z
	self.sitios = K.Reserva(function()
		local s = K.Panel(z.hoja, K.COLOR.placa, true, 8); s:SetPoint("RIGHT")
		s.n = K.Texto(s, 20, "acento"); s.n:SetPoint("TOPLEFT", 14, -11); s.n:SetWidth(34); s.n:SetHeight(24)
		s.t = K.Texto(s, 14); s.t:SetPoint("TOPLEFT", 52, -8); s.t:SetPoint("RIGHT", -14, 0); s.t:SetHeight(17)
		s.d = K.Texto(s, 11, "tenue"); s.d:SetPoint("TOPLEFT", 52, -26); s.d:SetPoint("RIGHT", -14, 0); s.d:SetHeight(13)
		s.jefes = K.Reserva(function(i)
			local j = CreateFrame("Frame", nil, s); j:SetHeight(36); j:SetPoint("TOPLEFT", 14, -46 - (i - 1) * 38); j:SetPoint("RIGHT", -10, 0)
			local r = K.Liso(j, "BACKGROUND", 1, 1, 1, .05); r:SetHeight(1); r:SetPoint("TOPLEFT"); r:SetPoint("TOPRIGHT")
			j.t = K.Texto(j, 12); j.t:SetPoint("LEFT", 38, 0); j.t:SetWidth(250); j.t:SetHeight(15)
			j.objetos = K.Reserva(function(n) local b = K.Objeto(j, 30); b:SetPoint("LEFT", 300 + (n - 1) * 36, 0); return b end)
			return j
		end)
		return s
	end)
	self.hueco = K.Texto(z.hoja, 14, "tenue"); self.hueco:SetPoint("TOP", 0, -80); self.hueco:SetJustifyH("CENTER"); self.hueco:SetWidth(640)
end

local function Agrupar(falta)
	local sitios, por = {}, {}
	for _, x in ipairs(falta) do
		local de = A.Procedencia:De(x.id)
		if #de == 0 then de = { { sitio = "Origen sin datos", detalle = "Artesanía, reputación, misiones, emblemas u otros", quien = "Varios", orden = -1 } } end
		for _, o in ipairs(de) do
			local k = o.sitio .. "|" .. o.detalle
			local s = por[k]
			if not s then s = { sitio = o.sitio, detalle = o.detalle, orden = o.orden, jefes = {}, porJefe = {}, ids = {}, n = 0 }; por[k] = s; sitios[#sitios + 1] = s end
			if not s.ids[x.id] then s.ids[x.id] = true; s.n = s.n + 1 end
			local j = s.porJefe[o.quien]
			if not j then j = { quien = o.quien, objetos = {}, ids = {} }; s.porJefe[o.quien] = j; s.jefes[#s.jefes + 1] = j end
			if not j.ids[x.id] then j.ids[x.id] = true; j.objetos[#j.objetos + 1] = { id = x.id, prob = o.prob, puesto = x.puesto } end
		end
	end
	table.sort(sitios, function(a, b)
		if (a.orden < 0) ~= (b.orden < 0) then return b.orden < 0 end
		if a.n ~= b.n then return a.n > b.n end
		if a.orden ~= b.orden then return a.orden > b.orden end
		return a.sitio .. a.detalle < b.sitio .. b.detalle
	end)
	for _, s in ipairs(sitios) do table.sort(s.jefes, function(a, b) if #a.objetos ~= #b.objetos then return #a.objetos > #b.objetos end return a.quien < b.quien end) end
	return sitios
end

local POR_FILA = 17
function P:Pintar()
	local lista = C:Actual()
	self.modo.texto:SetText(self.todo and "Cualquier mejora" or "Solo lo mejor de cada casilla")
	self.deseos:Activo(self.conDeseos)
	local falta, hay = A.Avance:Falta(lista, self.todo), {}
	for _, x in ipairs(falta) do hay[x.id] = true end
	if self.conDeseos then for id in pairs(A.pj.deseos) do if not hay[id] and not O:Tengo(id) then falta[#falta + 1] = { id = id } end end end
	self.falta = falta
	self.chat:Permitir(#falta > 0)
	self.nota:SetText(#falta == 0 and "" or (#falta == 1 and "Te falta 1 objeto." or ("Te faltan %d objetos."):format(#falta)) ..
		(A.Procedencia:HayPathwatch() and "" or " Con Pathwatch Boss Loot activado verás muchos más sitios."))
	self.sitios:Empezar()
	local y = 0
	for _, s in ipairs(#falta > 0 and Agrupar(falta) or {}) do
		local x = self.sitios:Dame()
		x:ClearAllPoints(); x:SetPoint("TOPLEFT", 0, -y); x:SetPoint("RIGHT")
		x.n:SetText(s.n); x.t:SetText(s.sitio); x.d:SetText(s.detalle)
		x.jefes:Empezar()
		local filas = 0
		for _, j in ipairs(s.jefes) do
			-- si un jefe tiene muchos, sigue en la fila de abajo
			for desde = 1, #j.objetos, POR_FILA do
				filas = filas + 1
				local f = x.jefes:Dame()
				f.t:SetText(desde == 1 and j.quien or "")
				f.objetos:Empezar()
				for i = desde, math.min(#j.objetos, desde + POR_FILA - 1) do
					local o, b = j.objetos[i], f.objetos:Dame()
					b:Poner(o.id)
					b.pista = (o.puesto and (o.puesto == 1 and "Objetivo de tu lista" or o.puesto .. ".º de tu lista") or "De tus deseos") ..
						(o.prob and o.prob > 0 and o.prob < 100 and (" · cae el %.0f %% de las veces"):format(math.max(1, o.prob)) or "")
				end
				f.objetos:Acabar()
			end
		end
		x.jefes:Acabar()
		x:SetHeight(50 + filas * 38)
		y = y + x:GetHeight() + 8
	end
	self.sitios:Acabar()
	if #falta == 0 then
		self.hueco:SetText(lista and "No te falta nada de esta lista. Prueba la fase siguiente." or "Esta lista está vacía."); self.hueco:Show()
	else self.hueco:Hide() end
	self.zona:Alto(math.max(200, y))
end
