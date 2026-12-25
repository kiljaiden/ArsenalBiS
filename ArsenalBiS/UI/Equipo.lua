--[[ Arsenal BiS - UI/Equipo.lua
     Página «Mi equipo»: tu personaje con sus casillas alrededor, cada una comparada con la lista, y a la derecha
     las opciones de la casilla elegida con sus mejoras. También mira el equipo de tu objetivo y viste al modelo
     con lo mejor de la lista.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local K, C, O, V = A.Kit, A.Catalogo, A.Objetos, A.Avance
local P = { clave = "equipo", nombre = "Mi equipo", corto = "Equipo", glifo = 1, seleccion = true, elegida = 1 }
A.UI:Pagina(P)

local SITIO = { [1] = { 1, 1 }, [2] = { 1, 2 }, [3] = { 1, 3 }, [15] = { 1, 4 }, [5] = { 1, 5 }, [9] = { 1, 6 }, [10] = { 3, 1 }, [6] = { 3, 2 }, [7] = { 3, 3 },
	[8] = { 3, 4 }, [11] = { 3, 5 }, [12] = { 3, 6 }, [13] = { 3, 7 }, [14] = { 3, 8 }, [16] = { 1, 9 }, [17] = { 2, 9 }, [18] = { 3, 9 } }
local COL = { { 0, 214 }, { 222, 204 }, { 434, 214 } }
local NOMBRE = { [11] = "Anillo 1", [12] = "Anillo 2", [13] = "Abalorio 1", [14] = "Abalorio 2", [16] = "Arma", [17] = "Mano izquierda", [18] = "A distancia" }
local ANCHO_DETALLE = 304

local function NombreCasilla(c) return c.inv == 18 and c.ranura == "rel" and "Reliquia" or NOMBRE[c.inv] or C.RANURA[c.ranura] end

local function Casilla(f, inv)
	local s = SITIO[inv]
	local b = CreateFrame("Button", nil, f)
	b:SetSize(COL[s[1]][2], 50); b:SetPoint("TOPLEFT", COL[s[1]][1], -(s[2] - 1) * 56)
	K.Placa(b, K.COLOR.placa, true, 7)
	b.nivel = K.Liso(b, "ARTWORK", 1, 1, 1); b.nivel:SetSize(3, 34); b.nivel:SetPoint("LEFT", 3, 0)
	b.obj = K.Objeto(b, 38); b.obj:SetPoint("LEFT", 11, 0)
	b.meta = K.Objeto(b, 28); b.meta:SetPoint("RIGHT", -8, 0); b.meta.pista = "Objetivo de esta casilla"
	b.a = K.Texto(b, 10, "tenue"); b.b = K.Texto(b, 12); b.c = K.Texto(b, 10)
	for i, t in ipairs({ b.a, b.b, b.c }) do t:SetPoint("TOPLEFT", 56, ({ -6, -18, -34 })[i]); t:SetPoint("RIGHT", -40, 0); t:SetHeight(i == 2 and 14 or 11) end
	local function Elegir() P.elegida = inv; P:Pintar() end
	b:SetScript("OnClick", Elegir)
	b:SetScript("OnEnter", function(self) if P.elegida ~= inv then self:Filo(1, 1, 1, .3) end end)
	b:SetScript("OnLeave", function(self) if P.elegida ~= inv then self:Filo(1, 1, 1, .10) end end)
	for _, x in ipairs({ b.obj, b.meta }) do
		x.alClic = function(_, boton) if boton == "LeftButton" and not IsModifierKeyDown() then Elegir() return true end end
	end
	return b
end

local function Fila(padre, i)
	local r = CreateFrame("Frame", nil, padre); r:SetSize(ANCHO_DETALLE - 24, 38); r:SetPoint("TOPLEFT", 12, -44 - (i - 1) * 40)
	r.obj = K.Objeto(r, 34); r.obj:SetPoint("LEFT")
	r.puesto = K.Texto(r, 12); r.puesto:SetPoint("TOPRIGHT", 0, -4); r.puesto:SetJustifyH("RIGHT"); r.puesto:SetWidth(30)
	r.nombre = K.Texto(r, 12); r.nombre:SetPoint("TOPLEFT", 42, -4); r.nombre:SetPoint("RIGHT", -34, 0); r.nombre:SetHeight(14)
	r.de = K.Texto(r, 10, "tenue"); r.de:SetPoint("TOPLEFT", 42, -20); r.de:SetPoint("RIGHT"); r.de:SetHeight(12)
	return r
end

function P:Crear(f)
	self.casillas = {}
	for _, inv in ipairs(V.ORDEN) do self.casillas[inv] = Casilla(f, inv) end

	-- modelo
	local caja = K.Panel(f, K.COLOR.honda, true, 8); caja:SetPoint("TOPLEFT", COL[2][1], 0); caja:SetSize(COL[2][2], 442)
	local halo = caja:CreateTexture(nil, "ARTWORK"); halo:SetTexture(A.MEDIA .. "Halo"); halo:SetBlendMode("ADD"); halo:SetPoint("CENTER", 0, -40); halo:SetSize(200, 420)
	K.ConAcento(function(r, g, b) halo:SetVertexColor(r, g, b, .22) end)
	local m = CreateFrame("DressUpModel", nil, caja); m:SetPoint("TOPLEFT", 4, -30); m:SetPoint("BOTTOMRIGHT", -4, 4); self.modelo = m
	m:EnableMouse(true)
	m.giro = 0
	m:SetScript("OnMouseDown", function(s) s.x0 = GetCursorPosition() end)
	m:SetScript("OnMouseUp", function(s) s.x0 = nil end)
	m:SetScript("OnHide", function(s) s.x0 = nil; P.modeloDe = nil end)
	m:SetScript("OnUpdate", function(s)
		if not s.x0 then return end
		local x = GetCursorPosition()
		s.giro = s.giro + (x - s.x0) * .012; s.x0 = x; s:SetFacing(s.giro)
	end)
	self.quien = K.Texto(caja, 13); self.quien:SetPoint("TOP", 0, -10); self.quien:SetWidth(190); self.quien:SetHeight(16); self.quien:SetJustifyH("CENTER")

	-- resumen
	local r = K.Panel(f, K.COLOR.placa, true, 8); r:SetPoint("TOPLEFT", 0, -336); r:SetSize(214, 106); self.resumen = r
	r.pct = K.Texto(r, 30); r.pct:SetPoint("TOPLEFT", 14, -12)
	r.bis = K.Texto(r, 12); r.bis:SetPoint("TOPRIGHT", -14, -16); r.bis:SetJustifyH("RIGHT")
	r.barra = K.Barra(r, 186, 8); r.barra:SetPoint("TOPLEFT", 14, -52)
	r.nota = K.Texto(r, 11, "tenue"); r.nota:SetPoint("TOPLEFT", 14, -68); r.nota:SetSize(188, 28); r.nota:SetJustifyV("TOP")

	-- botones
	self.vestir = K.Boton(f, "Vestir el ideal", 128, 28, function() P:Vestir() end, "fuerte"); self.vestir:SetPoint("TOPLEFT", 0, -512)
	K.Ayuda(self.vestir, "Vestir el ideal", "El modelo se pone el objetivo de cada casilla. No cambia tu equipo.")
	self.quitar = K.Boton(f, "Como estoy", 100, 28, function() P:Modelo() end); self.quitar:SetPoint("LEFT", self.vestir, "RIGHT", 6, 0)
	self.mirar = K.Boton(f, "Ver a mi objetivo", 150, 28, function() if P.unidad then P:Volver() else P:Inspeccionar() end end); self.mirar:SetPoint("LEFT", self.quitar, "RIGHT", 6, 0)
	K.Ayuda(self.mirar, "Revisar a otro jugador", "Compara el equipo de tu objetivo con la lista de su especialización. Tiene que estar cerca.")
	self.chat = K.Boton(f, "Al chat", 90, 28, function(b) A.UI:MenuChat(b, function() return P:Lineas() end) end); self.chat:SetPoint("LEFT", self.mirar, "RIGHT", 6, 0)
	K.Ayuda(self.chat, "Contarlo", "Manda el avance y lo que falta de esta lista.")
	self.guia = K.Boton(f, "Guía", 90, 28, function() SlashCmdList.WARGAMESGUIAS(C:NombreClase(C.sel.clase)) end); self.guia:SetPoint("LEFT", self.chat, "RIGHT", 6, 0)
	K.Ayuda(self.guia, "Guía de la clase", "Talentos, topes y rotación en Guías Wargames.")

	-- detalle
	local d = K.Panel(f, K.COLOR.placa, true, 8); d:SetPoint("TOPRIGHT"); d:SetSize(ANCHO_DETALLE, 540); self.detalle = d
	d.titulo = K.Texto(d, 15, "acento"); d.titulo:SetPoint("TOPLEFT", 14, -14)
	d.nota = K.Texto(d, 11, "tenue"); d.nota:SetPoint("TOPLEFT", 14, -48); d.nota:SetWidth(ANCHO_DETALLE - 28)
	d.filas = K.Reserva(function(i) return Fila(d, i) end)
	d.sub = K.Texto(d, 12, "acento"); d.sub:SetText("Encantamiento y gemas")
	d.mejoras = K.Reserva(function()
		local m = CreateFrame("Frame", nil, d); m:SetSize(ANCHO_DETALLE - 24, 24)
		m.obj = K.Objeto(m, 22); m.obj:SetPoint("LEFT")
		m.t = K.Texto(m, 11); m.t:SetPoint("LEFT", 30, 0); m.t:SetPoint("RIGHT"); m.t:SetHeight(13)
		return m
	end)
end

function P:Modelo()
	local m = self.modelo
	m:ClearModel(); m:SetUnit(self.unidad or "player"); m:SetFacing(m.giro); self.modeloDe = self.guid or "yo"
end
function P:Vestir()
	self:Modelo()
	self.modelo:Undress()
	-- primero las armaduras y al final las armas, para que queden en su mano
	for _, inv in ipairs(V.ORDEN) do
		local c = self.res.casillas[inv]
		local id = c and (c.objetivo or c.id)
		if id and inv ~= 18 then self.modelo:TryOn(select(2, GetItemInfo(id)) or "item:" .. id) end
	end
end

-- mirar al objetivo -------------------------------------------------------------
function P:Volver() C:VolverAMi() end      -- P:Pintar olvida al objetivo al ver que ya no se mira a nadie
function P:Inspeccionar()
	if not UnitIsPlayer("target") or UnitIsUnit("target", "player") or not CanInspect("target") then
		A:Decir("elige como objetivo a un jugador que esté cerca.") return
	end
	NotifyInspect("target")
	self.unidad, self.guid, self.quienEs, self.modeloDe = "target", UnitGUID("target"), UnitName("target"), nil
	self.nombre = "Equipo de " .. self.quienEs
	self.enlacesDe = V:Enlaces("target")
	C.ajena = true
	C:Elegir("clase", (select(2, UnitClass("target"))))
	-- los objetos y los talentos llegan un poco después
	local function Leer()
		if self.guid and UnitGUID("target") == self.guid then self.enlacesDe = V:Enlaces("target"); A.UI:Pintar() end
	end
	A:Luego(.6, Leer, "mirar1"); A:Luego(1.8, Leer, "mirar2")
end
A:Evento("INSPECT_TALENT_READY", function()
	if not P.guid or UnitGUID("target") ~= P.guid or C.sel.clase ~= select(2, UnitClass("target")) then return end
	local rama = C:RamaDe("target")
	local esp = rama and C:EspecDeRama(C.sel.clase, rama)
	-- mismo árbol con dos papeles: se respeta el que ya estuviera elegido
	if esp and select(3, C:Espec(C.sel.clase, C.sel.esp)) ~= rama then C:Elegir("esp", esp) end
end)
A:Evento("PLAYER_TARGET_CHANGED", function()
	-- el objetivo ya es otro: se conserva lo leído, pero el modelo deja de poder pedirse
	if P.guid and UnitGUID("target") ~= P.guid then P.perdido = true else P.perdido = nil end
end)

function P:Lineas()
	local s, res = C.sel, self.res
	local ids = {}
	for _, inv in ipairs(V.ORDEN) do local c = res.casillas[inv]; if c.objetivo and not c.bis then ids[#ids + 1] = c.objetivo end end
	return A.UI:LineasDe(("Arsenal BiS · %s · %s %s: %d %%, %d de %d BiS. Falta:"):format(self.unidad and self.quienEs or A.nombre, C:NombreClase(s.clase) .. " " .. C:Espec(s.clase, s.esp),
		(C:NombreFase(s.fase)), res.pct * 100, res.bis, res.total), ids)
end

function P:PintarCasilla(b, c)
	local elegida = self.elegida == c.inv
	local r, g, a = unpack(K.acento)
	if elegida then b:Filo(r, g, a, .9) else b:Filo(1, 1, 1, .10) end
	b.a:SetText(NombreCasilla(c) or "")
	b.c:SetText("")
	if c.id then b.obj:Poner(c.id, nil, c.enlace); b.obj:SetAlpha(1) else b.obj:Poner(nil, "Interface\\PaperDoll\\UI-Backpack-EmptySlot"); b.obj:SetAlpha(.6) end
	if not c.lista then
		b.b:SetText(c.id and "Sin comparar" or "No hace falta"); b.b:SetTextColor(unpack(K.COLOR.tenue)); b.nivel:Hide(); b.meta:Hide()
		return
	end
	local cr, cg, cb = K.ColorAvance(c.valor or 0)
	if c.bis then cr, cg, cb = unpack(K.COLOR.oro) end
	b.nivel:SetVertexColor(cr, cg, cb); b.nivel:Show()
	b.b:SetText(c.bis and "BiS" or c.puesto and c.puesto .. ".º de la lista" or c.id and "Fuera de la lista" or "Vacía")
	b.b:SetTextColor(cr, cg, cb)
	if c.objetivo and not c.bis then b.meta:Poner(c.objetivo); b.meta:Tengo(not self.unidad and O:Tengo(c.objetivo)); b.meta:Show() else b.meta:Hide() end
	local aviso
	if c.guardado then b.c:SetTextColor(unpack(K.COLOR.bien)); aviso = "Mejor en " .. (c.guardado.donde == "banco" and "el banco" or "las bolsas")
	elseif c.sinEncanto or c.huecos > 0 then
		b.c:SetTextColor(unpack(K.COLOR.mal))
		aviso = (c.sinEncanto and "Sin encantar" or "") .. (c.sinEncanto and c.huecos > 0 and " · " or "") .. (c.huecos > 0 and c.huecos .. (c.huecos == 1 and " gema" or " gemas") .. (c.sinEncanto and "" or " por poner") or "")
	end
	b.c:SetText(aviso or "")
end

function P:PintarDetalle(c)
	local d = self.detalle
	d.filas:Empezar(); d.mejoras:Empezar(); d.sub:Hide(); d.nota:SetText("")
	d.titulo:SetText(NombreCasilla(c) or "")
	if not c.lista then
		d.nota:SetText(C.sel.fuente == "mia" and "Tu lista aún no tiene nada aquí. En «Listas» puedes copiar otra lista o soltar objetos en la fila." or "Esta lista no tiene objetos para esta casilla.")
	else
		local y = 44
		for i, id in ipairs(c.lista.objetos) do
			local r = d.filas:Dame()
			r.obj:Poner(id)
			local donde = not self.unidad and O:Tengo(id)
			r.obj:Tengo(donde or c.id == id)
			r.nombre:SetText(O:Nombre(id, true))
			r.puesto:SetText(i == 1 and "BiS" or i .. ".º"); r.puesto:SetTextColor(unpack(i == 1 and K.COLOR.oro or K.COLOR.tenue))
			r.de:SetText(donde == "puesto" and "Puesto" or donde == "bolsas" and "En las bolsas" or donde == "banco" and "En el banco" or A.Procedencia:Texto(id) or "Origen sin datos")
			r.de:SetTextColor(unpack(donde and K.COLOR.bien or K.COLOR.tenue))
			y = y + 40
		end
		local primera = true
		y = y + 8
		for i, m in ipairs(c.lista.mejoras) do
			if m and y < 510 then
				if primera then d.sub:ClearAllPoints(); d.sub:SetPoint("TOPLEFT", 14, -y); d.sub:Show(); y = y + 20; primera = nil end
				local x = d.mejoras:Dame()
				x:ClearAllPoints(); x:SetPoint("TOPLEFT", 12, -y); y = y + 25
				x.obj:PonerMejora(m); x.t:SetText((O:Mejora(m)))
			end
		end
	end
	d.filas:Acabar(); d.mejoras:Acabar()
end

function P:Pintar()
	local s = C.sel
	-- si cambia de clase en la barra, se deja de mirar al objetivo
	if self.unidad and not C.ajena then self.unidad, self.guid, self.enlacesDe, self.modeloDe, self.nombre = nil, nil, nil, nil, "Mi equipo"; A.UI.marco.titulo:SetText(self.nombre) end
	local lista = C:Actual()
	local mio = s.clase == A.clase and not self.unidad
	local enlaces = self.unidad and self.enlacesDe or s.clase == A.clase and V:Enlaces("player") or {}
	self.res = V:Calcular(lista, enlaces, mio)
	local sinEncantar, gemas = 0, 0
	for _, inv in ipairs(V.ORDEN) do
		local c = self.res.casillas[inv] or { inv = inv, huecos = 0 }
		self.res.casillas[inv] = c
		self:PintarCasilla(self.casillas[inv], c)
		if c.sinEncanto then sinEncantar = sinEncantar + 1 end
		gemas = gemas + c.huecos
	end
	self:PintarDetalle(self.res.casillas[self.elegida])

	local r = self.resumen
	local cr, cg, cb = K.ColorAvance(self.res.pct)
	r.pct:SetText(("%d %%"):format(self.res.pct * 100 + .5)); r.pct:SetTextColor(cr, cg, cb)
	r.bis:SetText(("|cffffd36e%d|r de %d BiS"):format(self.res.bis, self.res.total))
	r.barra:Valor(self.res.pct, cr, cg, cb)
	r.nota:SetText(not lista and "Esta lista está vacía." or not self.unidad and not mio and "Estás viendo otra clase: solo la lista, sin comparar." or
		(sinEncantar + gemas == 0) and "Todo encantado y con gemas." or ("Por hacer: %d sin encantar y %d huecos de gema."):format(sinEncantar, gemas))
	self.quien:SetText(self.unidad and self.quienEs or A.nombre)
	self.quien:SetTextColor(C:Color(self.unidad and s.clase or A.clase))
	self.mirar.texto:SetText(self.unidad and "Volver a mi equipo" or "Ver a mi objetivo")
	self.vestir:Permitir(lista and not (self.unidad and self.perdido)); self.quitar:Permitir(not (self.unidad and self.perdido)); self.chat:Permitir(lista and (mio or self.unidad))
	if SlashCmdList.WARGAMESGUIAS then self.guia:Show() else self.guia:Hide() end
	if self.modeloDe ~= (self.guid or "yo") and not (self.unidad and self.perdido) then self:Modelo() end
end
A:Evento("PLAYER_EQUIPMENT_CHANGED", function() if not P.unidad then P.modeloDe = nil end end)
