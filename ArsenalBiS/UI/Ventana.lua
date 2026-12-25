--[[ Arsenal BiS - UI/Ventana.lua
     Ventana principal: carril de páginas a la izquierda, barra de selección (clase, especialización, fuente y
     fase) y la página elegida. También los deseos, el envío al chat y la ventanita de texto.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local U = { paginas = {}, orden = {} }
A.UI = U
local K, C = A.Kit, A.Catalogo

--- def = { clave, nombre, glifo, seleccion = usa la barra, Crear(pagina), Pintar(pagina) }
function U:Pagina(def) self.paginas[def.clave] = def; self.orden[#self.orden + 1] = def end

-- deseos ---------------------------------------------------------------------
A.Deseos = {}
function A.Deseos:Cambiar(id)
	id = C:Mio(id)
	if A.pj.deseos[id] then A.pj.deseos[id] = nil else A.pj.deseos[id] = time() end
	PlaySound("igMainMenuOptionCheckBoxOn")
	A:Emitir("DESEOS")
end

-- envío al chat, despacio para que el servidor no corte ---------------------------
local cola, enviando = {}, false
local function Enviar()
	local x = table.remove(cola, 1)
	if not x then enviando = false return end
	SendChatMessage(x[1], x[2])
	A:Luego(1.2, Enviar)
end
function U:MenuChat(ancla, lineas)
	local function A_(canal) return function()
		for _, l in ipairs(lineas()) do cola[#cola + 1] = { l, canal } end
		if not enviando and #cola > 0 then enviando = true; Enviar() end
	end end
	local o = { { "Decir", A_("SAY") } }
	if GetNumPartyMembers() > 0 then o[#o + 1] = { "Grupo", A_("PARTY") } end
	if GetNumRaidMembers() > 0 then o[#o + 1] = { "Banda", A_("RAID") } end
	if IsInGuild() then o[#o + 1] = { "Hermandad", A_("GUILD") } end
	K.Menu(ancla, o)
end
--- Junta enlaces en líneas de 255 bytes como mucho
function U:LineasDe(titulo, ids)
	local out, l = {}, titulo
	for _, id in ipairs(ids) do
		local enlace = select(2, GetItemInfo(id))
		if enlace then
			if #l + #enlace + 1 > 250 then out[#out + 1] = l; l = "" end
			l = l .. (l ~= "" and " " or "") .. enlace
		end
	end
	if l ~= "" then out[#out + 1] = l end
	return out
end

-- ventanita de texto (compartir y recibir) -----------------------------------------
local dialogo
function U:Dialogo(titulo, detalle, texto, alAceptar)
	if not dialogo then
		local d = CreateFrame("Frame", "ArsenalBiSTexto", UIParent)
		dialogo = d
		d:SetSize(520, 268); d:SetPoint("CENTER"); d:SetFrameStrata("DIALOG"); d:SetToplevel(true); d:EnableMouse(true)
		K.Placa(d, { .07, .08, .10, .98 }, true, 10)
		d.titulo = K.Texto(d, 15); d.titulo:SetPoint("TOPLEFT", 18, -16)
		d.detalle = K.Texto(d, 11, "tenue"); d.detalle:SetPoint("TOPLEFT", 18, -38); d.detalle:SetPoint("RIGHT", -18, 0); d.detalle:SetHeight(28); d.detalle:SetJustifyV("TOP")
		local caja = K.Panel(d, K.COLOR.honda, true, 6); caja:SetPoint("TOPLEFT", 18, -72); caja:SetPoint("BOTTOMRIGHT", -18, 54)
		local z = K.Zona(caja); z:SetPoint("TOPLEFT", 10, -8); z:SetPoint("BOTTOMRIGHT", -6, 8)
		local e = CreateFrame("EditBox", nil, z.hoja); d.campo = e
		e:SetMultiLine(true); e:SetAutoFocus(false); e:SetPoint("TOPLEFT"); e:SetWidth(450); e:SetFont("Fonts\\ARIALN.TTF", 12, ""); e:SetTextColor(.85, .88, .93)
		e:SetScript("OnTextChanged", function(self) z:Alto(self:GetHeight()) end)
		e:SetScript("OnEscapePressed", function() d:Hide() end)
		caja:EnableMouse(true); caja:SetScript("OnMouseDown", function() e:SetFocus() end)
		d.si = K.Boton(d, "Recibir", 120, 28, function() d.fn(e:GetText()) end, "fuerte"); d.si:SetPoint("BOTTOMRIGHT", -18, 14)
		d.no = K.Boton(d, "Cerrar", 100, 28, function() d:Hide() end)
		tinsert(UISpecialFrames, "ArsenalBiSTexto")
		A.Letra:Add(d)
	end
	local d = dialogo
	d.titulo:SetText(titulo); d.detalle:SetText(detalle); d.fn = alAceptar
	if alAceptar then d.si:Show() else d.si:Hide() end
	d.no:ClearAllPoints(); d.no:SetPoint("BOTTOMRIGHT", alAceptar and -146 or -18, 14)
	d:Show(); d.campo:SetText(texto or ""); d.campo:SetFocus()
	if texto then d.campo:HighlightText() end
	return d
end

-- barra de selección ------------------------------------------------------------
local function Barra(f)
	local b = CreateFrame("Frame", nil, f)
	b:SetPoint("TOPLEFT", 104, -66); b:SetPoint("RIGHT", -14, 0); b:SetHeight(40)
	b.clase = K.Desplegable(b, 184, function()
		local o = {}
		for _, c in ipairs(C.CLASES) do
			o[#o + 1] = { C:NombreClase(c), function() C.ajena = nil; C:Elegir("clase", c) end, color = { C:Color(c) }, marcado = c == C.sel.clase,
				icono = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes", coord = CLASS_ICON_TCOORDS[c] }
		end
		return o
	end)
	b.clase:SetPoint("LEFT")
	b.esp = K.Reserva(function(i)
		local e = K.Objeto(b, 30); e:SetPoint("LEFT", 194 + (i - 1) * 36, 0)
		e.alClic = function(self) C:Elegir("esp", self.esp) return true end
		e.alEntrar = function(self) GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine((C:Espec(C.sel.clase, self.esp)), 1, 1, 1); GameTooltip:Show() end
		return e
	end)
	b.nombre = K.Texto(b, 13, "acento"); b.nombre:SetWidth(132); b.nombre:SetHeight(16)
	b.fuente = K.Desplegable(b, 140, function()
		local o = {}
		for _, x in ipairs(C.FUENTES) do
			if C:TieneFuente(C.sel.clase, C.sel.esp, x[1]) then o[#o + 1] = { x[2], function() C:Elegir("fuente", x[1]) end, marcado = x[1] == C.sel.fuente } end
		end
		return o
	end)
	K.Ayuda(b.fuente, "De qué lista", "Cada fuente tiene su propio orden. «Mi lista» es la tuya y se puede cambiar.")
	b.fases = K.Reserva(function()
		local x
		x = K.Boton(b, "", 46, 30, function() C:Elegir("fase", x.fase) end)
		K.Ayuda(x, function() return (select(2, C:NombreFase(x.fase))) end)
		return x
	end)
	function b:Pintar()
		local s = C.sel
		self.clase:Poner(C:NombreClase(s.clase), "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes", CLASS_ICON_TCOORDS[s.clase], { C:Color(s.clase) })
		self.esp:Empezar()
		local n = 0
		for _, e in ipairs(C.ESPECS[s.clase]) do
			n = n + 1
			local x = self.esp:Dame()
			local _, icono = C:Espec(s.clase, e[1])
			x.esp = e[1]; x:Poner(nil, icono)
			if e[1] == s.esp then x.borde:SetVertexColor(unpack(K.acento)); x.icono:SetAlpha(1) else x.icono:SetAlpha(.45) end
		end
		self.esp:Acabar()
		self.nombre:ClearAllPoints(); self.nombre:SetPoint("LEFT", 200 + n * 36, 0); self.nombre:SetText((C:Espec(s.clase, s.esp)))
		self.fuente:Poner((C:NombreFuente(s.fuente)))
		self.fases:Empezar()
		local fases, x = C:Fases(s.clase, s.esp, s.fuente), 0
		for i = #fases, 1, -1 do
			local p = self.fases:Dame()
			p.fase = fases[i]; p.texto:SetText((C:NombreFase(fases[i])))
			p:SetWidth(fases[i] == "PR" and 58 or 46)
			p:ClearAllPoints(); p:SetPoint("RIGHT", -x, 0); x = x + p:GetWidth() + 4
			p:Activo(fases[i] == s.fase)
		end
		self.fases:Acabar()
		self.fuente:ClearAllPoints(); self.fuente:SetPoint("RIGHT", -x - 6, 0)
	end
	return b
end

-- ventana --------------------------------------------------------------------
local function Crear()
	local f = CreateFrame("Frame", "ArsenalBiSVentana", UIParent)
	U.marco = f
	f:SetSize(1086, 694); f:SetFrameStrata("HIGH"); f:SetToplevel(true); f:EnableMouse(true); f:SetMovable(true); f:SetClampedToScreen(true); f:Hide()
	local v = A.db.ventana
	if v.punto then f:SetPoint(v.punto, UIParent, v.punto, v.x, v.y) else f:SetPoint("CENTER") end
	tinsert(UISpecialFrames, "ArsenalBiSVentana")

	local fondo = f:CreateTexture(nil, "BACKGROUND"); fondo:SetTexture(A.MEDIA .. "Fondo"); fondo:SetAllPoints()
	local halo = f:CreateTexture(nil, "BORDER"); halo:SetTexture(A.MEDIA .. "Halo"); halo:SetBlendMode("ADD"); halo:SetSize(900, 330); halo:SetPoint("CENTER", f, "TOP", 0, -10)
	halo:SetTexCoord(0, 1, .5, 1); halo:ClearAllPoints(); halo:SetPoint("TOP")
	local linea = K.Liso(f, "ARTWORK", 1, 1, 1); linea:SetHeight(2); linea:SetPoint("TOPLEFT"); linea:SetPoint("TOPRIGHT")
	local carril = K.Liso(f, "BORDER", 0, 0, 0, .28); carril:SetPoint("TOPLEFT", 0, -2); carril:SetPoint("BOTTOMLEFT"); carril:SetWidth(92)
	for _, l in ipairs({ { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" } }) do
		local t = K.Liso(f, "ARTWORK", 0, 0, 0, .9); t:SetPoint(l[1]); t:SetPoint(l[2])
		if l[1] == "BOTTOMLEFT" then t:SetHeight(1) else t:SetWidth(1) end
	end
	K.ConAcento(function(r, g, b) halo:SetVertexColor(r, g, b, .16); linea:SetVertexColor(r, g, b, .9) end)

	local asa = CreateFrame("Frame", nil, f); asa:SetPoint("TOPLEFT"); asa:SetPoint("TOPRIGHT", -50, 0); asa:SetHeight(62); asa:EnableMouse(true); asa:RegisterForDrag("LeftButton")
	asa:SetScript("OnDragStart", function() f:StartMoving() end)
	asa:SetScript("OnDragStop", function()
		f:StopMovingOrSizing()
		local p, _, _, x, y = f:GetPoint()
		local r = select(3, f:GetPoint())
		if p == r then v.punto, v.x, v.y = p, x, y end
	end)
	local logo = f:CreateTexture(nil, "ARTWORK"); logo:SetTexture(A.MEDIA .. "Emblema"); logo:SetSize(66, 66); logo:SetPoint("TOPLEFT", 13, -6)
	f.titulo = K.Texto(f, 20); f.titulo:SetPoint("TOPLEFT", 106, -14)
	f.sub = K.Texto(f, 11, "tenue"); f.sub:SetPoint("TOPLEFT", 107, -39); f.sub:SetHeight(13); f.sub:SetPoint("RIGHT", -260, 0)
	local x = CreateFrame("Button", nil, f); x:SetSize(34, 34); x:SetPoint("TOPRIGHT", -10, -12)
	local xg = K.Glifo(x, 8, 26); xg:SetPoint("CENTER"); xg:SetVertexColor(.6, .65, .72)
	x:SetScript("OnEnter", function() xg:SetVertexColor(1, .45, .4) end); x:SetScript("OnLeave", function() xg:SetVertexColor(.6, .65, .72) end)
	x:SetScript("OnClick", function() f:Hide() end)
	local pie = K.Texto(f, 10, "tenue"); pie:SetPoint("TOPRIGHT", -54, -16); pie:SetJustifyH("RIGHT"); pie:SetText(A.DEDICATORIA .. "\n" .. A.version)

	f.botones = {}
	for i, p in ipairs(U.orden) do
		local b = CreateFrame("Button", nil, f); b:SetSize(92, 66); b:SetPoint("TOPLEFT", 0, -88 - (i - 1) * 70)
		b.luz = K.Liso(b, "ARTWORK", 1, 1, 1); b.luz:SetWidth(3); b.luz:SetPoint("TOPLEFT", 0, -6); b.luz:SetPoint("BOTTOMLEFT", 0, 6)
		b.velo = K.Liso(b, "BORDER", 1, 1, 1, .06); b.velo:SetAllPoints()
		b.g = K.Glifo(b, p.glifo, 30); b.g:SetPoint("TOP", 0, -9)
		b.t = K.Texto(b, 11); b.t:SetPoint("BOTTOM", 0, 8); b.t:SetText(p.corto or p.nombre)
		function b:Pintar(encima)
			local r, g, c = unpack(K.acento)
			if U.actual == p.clave then self.luz:SetVertexColor(r, g, c); self.luz:Show(); self.velo:Show(); self.g:SetVertexColor(r, g, c); self.t:SetTextColor(1, 1, 1)
			else
				local k = encima and .9 or .55
				self.luz:Hide(); if encima then self.velo:Show() else self.velo:Hide() end
				self.g:SetVertexColor(k, k * 1.04, k * 1.12); self.t:SetTextColor(k, k * 1.04, k * 1.12)
			end
		end
		b:SetScript("OnEnter", function(self) self:Pintar(true) end); b:SetScript("OnLeave", function(self) self:Pintar() end)
		b:SetScript("OnClick", function() PlaySound("igCharacterInfoTab"); U:Abrir(p.clave) end)
		f.botones[i] = b
	end
	f.barra = Barra(f)
	f:SetScript("OnShow", function() PlaySound("igCharacterInfoOpen") end)
	f:SetScript("OnHide", function() PlaySound("igCharacterInfoClose"); if ArsenalBiSMenu then ArsenalBiSMenu:Hide() end end)
	A.Letra:Add(f, { escala = true })
end

function U:Pintar()
	local f = self.marco
	if not f or not f:IsShown() then return end
	local p = self.paginas[self.actual]
	local r, g, b = C:Color(C.sel.clase)
	if self.colorDe ~= C.sel.clase then self.colorDe = C.sel.clase; K.CambiarAcento(r, g, b) end
	for _, x in ipairs(f.botones) do x:Pintar() end
	f.titulo:SetText(p.nombre)
	f.sub:SetText(p.detalle or "")
	if p.seleccion then f.barra:Show(); f.barra:Pintar() else f.barra:Hide() end
	p:Pintar(p.marco)
end
function U:Abrir(clave)
	if not A.clase then return end
	if not self.marco then Crear() end
	if not C.sel.clase then C:VolverAMi() end
	clave = self.paginas[clave or ""] and clave or self.actual or "equipo"
	for k, p in pairs(self.paginas) do if k ~= clave and p.marco then p.marco:Hide() end end
	local p = self.paginas[clave]
	if not p.marco then
		p.marco = CreateFrame("Frame", nil, self.marco)
		p.marco:SetPoint("TOPLEFT", 104, p.seleccion and -116 or -74); p.marco:SetPoint("BOTTOMRIGHT", -14, 12)
		p:Crear(p.marco)
	end
	self.actual = clave
	p.marco:Show(); self.marco:Show()
	self:Pintar()
end
function U:Alternar() if self.marco and self.marco:IsShown() then self.marco:Hide() else self:Abrir() end end

local function Repintar() A:Luego(.05, function() U:Pintar() end, "pintar") end
for _, m in ipairs({ "SELECCION", "INVENTARIO", "OBJETOS", "DESEOS", "LISTAS" }) do A:Oir(m, Repintar) end
