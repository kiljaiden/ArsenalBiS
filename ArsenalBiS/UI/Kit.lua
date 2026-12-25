--[[ Arsenal BiS - UI/Kit.lua
     Piezas de la interfaz, dibujadas con el arte propio del addon: placas redondeadas de nueve trozos, textos,
     botones, desplegables, interruptores, campos, barras, zonas con desplazamiento y casillas de objeto.
     El acento de color es el de la clase que se está mirando.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local K = {}
A.Kit = K
local M = A.MEDIA
local BLANCO = "Interface\\Buttons\\WHITE8X8"

K.COLOR = {
	texto = { .92, .94, .97 }, tenue = { .54, .58, .64 }, oro = { 1, .83, .43 }, bien = { .45, .95, .55 }, mal = { 1, .45, .40 },
	placa = { .105, .12, .15, .94 }, alta = { .15, .17, .21, .96 }, honda = { .045, .052, .066, .92 },
}
K.acento = { .37, .82, .94 }
local pintores = {}
--- fn(r, g, b) se llama ahora y cada vez que cambia el acento
function K.ConAcento(fn) pintores[#pintores + 1] = fn; fn(unpack(K.acento)) end
function K.CambiarAcento(r, g, b)
	-- el negro azulado del caballero o el blanco del sacerdote siguen leyéndose: se aclara lo muy oscuro
	local luz = math.max(r, g, b)
	if luz < .75 then local f = .75 / luz; r, g, b = r * f, g * f, b * f end
	K.acento = { r, g, b }
	for _, fn in ipairs(pintores) do fn(r, g, b) end
end

function K.Texto(padre, tam, tono, grueso)
	local t = padre:CreateFontString(nil, "OVERLAY")
	t:SetFont("Fonts\\FRIZQT__.TTF", tam or 12, grueso and "OUTLINE" or "")
	t:SetShadowOffset(1, -1); t:SetShadowColor(0, 0, 0, .7)
	t:SetJustifyH("LEFT")
	if tono == "acento" then K.ConAcento(function(r, g, b) t:SetTextColor(r, g, b) end)
	else t:SetTextColor(unpack(K.COLOR[tono or "texto"])) end
	return t
end

-- placas ---------------------------------------------------------------------
local CORTE = { { 0, .25 }, { .25, .75 }, { .75, 1 } }
local function Nueve(f, archivo, capa, radio)
	local t = {}
	for fila = 1, 3 do
		for col = 1, 3 do
			local x = f:CreateTexture(nil, capa)
			x:SetTexture(M .. archivo)
			x:SetTexCoord(CORTE[col][1], CORTE[col][2], CORTE[fila][1], CORTE[fila][2])
			-- cada trozo entre dos esquinas exactas de la placa
			local x1, x2 = col == 1 and 0 or col == 2 and radio or -radio, col == 1 and radio or col == 2 and -radio or 0
			local y1, y2 = fila == 1 and 0 or fila == 2 and -radio or radio, fila == 1 and -radio or fila == 2 and radio or 0
			x:SetPoint("TOPLEFT", f, (fila == 3 and "BOTTOM" or "TOP") .. (col == 3 and "RIGHT" or "LEFT"), x1, y1)
			x:SetPoint("BOTTOMRIGHT", f, (fila == 1 and "TOP" or "BOTTOM") .. (col == 1 and "LEFT" or "RIGHT"), x2, y2)
			t[#t + 1] = x
		end
	end
	return t
end
--- Da a f fondo redondeado y, si se pide, un filo. f:Fondo(r,g,b,a) y f:Filo(r,g,b,a) lo tiñen
function K.Placa(f, color, filo, radio)
	radio = radio or 8
	local relleno, borde = Nueve(f, "Placa", "BACKGROUND", radio), filo and Nueve(f, "Filo", "BORDER", radio)
	function f:Fondo(r, g, b, a) for _, x in ipairs(relleno) do x:SetVertexColor(r, g, b, a or 1) end end
	function f:Filo(r, g, b, a) if borde then for _, x in ipairs(borde) do x:SetVertexColor(r, g, b, a or 1) end end end
	f:Fondo(unpack(color or K.COLOR.placa))
	f:Filo(1, 1, 1, .10)
	return f
end
function K.Panel(padre, color, filo, radio) return K.Placa(CreateFrame("Frame", nil, padre), color, filo, radio) end
function K.Liso(padre, capa, r, g, b, a) local t = padre:CreateTexture(nil, capa or "ARTWORK"); t:SetTexture(BLANCO); t:SetVertexColor(r, g, b, a or 1); return t end
function K.Glifo(padre, n, tam)
	local t = padre:CreateTexture(nil, "ARTWORK")
	t:SetTexture(M .. "Glifos"); t:SetTexCoord((n - 1) / 8, n / 8, 0, 1); t:SetSize(tam, tam)
	return t
end
-- 1 marca, 2 flecha abajo, 3 flecha arriba, 4 flecha derecha
function K.Signo(padre, n, tam, capa)
	local t = padre:CreateTexture(nil, capa or "OVERLAY")
	t:SetTexture(M .. "Signos"); t:SetTexCoord((n - 1) / 4, n / 4, 0, 1); t:SetSize(tam, tam)
	return t
end

-- ayuda al pasar el ratón -----------------------------------------------------
function K.Ayuda(f, titulo, texto)
	f:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(type(titulo) == "function" and titulo() or titulo, 1, 1, 1)
		if texto then GameTooltip:AddLine(texto, .72, .76, .82, true) end
		GameTooltip:Show()
	end)
	f:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

-- botones ---------------------------------------------------------------------
--- estilo: nil (normal) o "fuerte" (relleno con el acento)
function K.Boton(padre, texto, ancho, alto, alPulsar, estilo)
	local b = CreateFrame("Button", nil, padre)
	b:SetSize(ancho, alto or 26)
	K.Placa(b, K.COLOR.alta, true, 6)
	b.texto = K.Texto(b, 12); b.texto:SetPoint("LEFT", 6, 0); b.texto:SetPoint("RIGHT", -6, 0); b.texto:SetHeight(14); b.texto:SetJustifyH("CENTER")
	b.texto:SetText(texto or "")
	local dentro
	function b:Pintar()
		local r, g, c = unpack(K.acento)
		local si = self:IsEnabled() == 1
		if self.activo or estilo == "fuerte" then self:Fondo(r * .42, g * .42, c * .42, si and 1 or .35); self:Filo(r, g, c, dentro and 1 or .65)
		else
			local t = dentro and .21 or .15
			self:Fondo(t, t * 1.13, t * 1.4, .96); self:Filo(1, 1, 1, dentro and .28 or .10)
		end
		self.texto:SetAlpha(si and 1 or .4)
	end
	function b:Activo(si) self.activo = si; self:Pintar() end
	function b:Permitir(si) if si then self:Enable() else self:Disable() end self:Pintar() end
	b:SetScript("OnEnter", function(self) dentro = true; self:Pintar() end)
	b:SetScript("OnLeave", function(self) dentro = nil; self:Pintar() end)
	b:SetScript("OnMouseDown", function(self) if self:IsEnabled() == 1 then self.texto:SetPoint("LEFT", 6, -1) end end)
	b:SetScript("OnMouseUp", function(self) self.texto:SetPoint("LEFT", 6, 0) end)
	b:SetScript("OnClick", function(self, ...) PlaySound("igMainMenuOptionCheckBoxOn"); if alPulsar then alPulsar(self, ...) end end)
	K.ConAcento(function() b:Pintar() end)
	return b
end

-- menú único para todos los desplegables ----------------------------------------
local menu
local function CrearMenu()
	menu = CreateFrame("Frame", "ArsenalBiSMenu", UIParent)
	menu:SetFrameStrata("FULLSCREEN_DIALOG"); menu:SetClampedToScreen(true); menu:EnableMouse(true); menu:Hide()
	K.Placa(menu, { .07, .08, .10, .98 }, true)
	menu.filas = {}
	menu.tapa = CreateFrame("Button", nil, UIParent)      -- un clic fuera lo cierra
	menu.tapa:SetAllPoints(UIParent); menu.tapa:SetFrameStrata("FULLSCREEN"); menu.tapa:Hide()
	menu.tapa:RegisterForClicks("AnyUp")
	menu.tapa:SetScript("OnClick", function() menu:Hide() end)
	menu:SetScript("OnHide", function() menu.tapa:Hide(); menu:Hide() end)
	tinsert(UISpecialFrames, "ArsenalBiSMenu")
	A.Letra:Add(menu)
end
--- opciones = { { texto, fn, icono =, marcado =, color = {r,g,b}, coord = {...} } }
function K.Menu(ancla, opciones, ancho)
	if not menu then CrearMenu() end
	if menu:IsShown() and menu.ancla == ancla then menu:Hide() return end
	menu.ancla = ancla
	ancho = ancho or math.max(170, ancla:GetWidth())
	for i, o in ipairs(opciones) do
		local f = menu.filas[i]
		if not f then
			f = CreateFrame("Button", nil, menu)
			f:SetHeight(24); f:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 24); f:SetPoint("RIGHT", -6, 0)
			f.luz = K.Liso(f, "BACKGROUND", 1, 1, 1, .08); f.luz:SetAllPoints(); f.luz:Hide()
			f.icono = f:CreateTexture(nil, "ARTWORK"); f.icono:SetSize(18, 18); f.icono:SetPoint("LEFT", 4, 0)
			f.texto = K.Texto(f, 12)
			f.marca = K.Signo(f, 1, 16); f.marca:SetPoint("RIGHT", -4, 0)
			K.ConAcento(function(r, g, b) f.marca:SetVertexColor(r, g, b) end)
			f:SetScript("OnEnter", function(self) self.luz:Show() end)
			f:SetScript("OnLeave", function(self) self.luz:Hide() end)
			f:SetScript("OnClick", function(self) menu:Hide(); PlaySound("igMainMenuOptionCheckBoxOn"); if self.fn then self.fn() end end)
			menu.filas[i] = f
		end
		f.fn = o[2]
		f.texto:SetText(o[1])
		f.texto:SetTextColor(unpack(o.color or K.COLOR.texto))
		f.texto:ClearAllPoints(); f.texto:SetPoint("LEFT", o.icono and 28 or 6, 0); f.texto:SetPoint("RIGHT", -22, 0); f.texto:SetHeight(14)
		if o.icono then f.icono:SetTexture(o.icono); f.icono:SetTexCoord(unpack(o.coord or { .08, .92, .08, .92 })); f.icono:Show() else f.icono:Hide() end
		if o.marcado then f.marca:Show() else f.marca:Hide() end
		f.luz:Hide(); f:Show()
	end
	for i = #opciones + 1, #menu.filas do menu.filas[i]:Hide() end
	menu:SetSize(ancho, 12 + #opciones * 24)
	menu:SetScale(A.UI.marco and A.UI.marco:GetEffectiveScale() / UIParent:GetEffectiveScale() or 1)
	menu:ClearAllPoints(); menu:SetPoint("TOPLEFT", ancla, "BOTTOMLEFT", 0, -3)
	menu.tapa:Show(); menu:Show()
end
--- opciones() devuelve la lista del menú; d:Poner(texto, icono, coord, color) cambia lo que enseña
function K.Desplegable(padre, ancho, opciones)
	local b
	b = K.Boton(padre, "", ancho, 30, function() K.Menu(b, opciones()) end)
	b.icono = b:CreateTexture(nil, "ARTWORK"); b.icono:SetSize(20, 20); b.icono:SetPoint("LEFT", 6, 0)
	b.punta = K.Signo(b, 2, 14); b.punta:SetPoint("RIGHT", -6, 0); b.punta:SetVertexColor(.7, .75, .82)
	b.texto:SetJustifyH("LEFT")
	b:SetScript("OnMouseDown", nil); b:SetScript("OnMouseUp", nil)
	function b:Poner(texto, icono, coord, color)
		self.texto:SetText(texto)
		self.texto:SetTextColor(unpack(color or K.COLOR.texto))
		self.texto:ClearAllPoints(); self.texto:SetPoint("LEFT", icono and 32 or 10, 0); self.texto:SetPoint("RIGHT", -22, 0); self.texto:SetHeight(14)
		if icono then self.icono:SetTexture(icono); self.icono:SetTexCoord(unpack(coord or { .08, .92, .08, .92 })); self.icono:Show() else self.icono:Hide() end
	end
	return b
end

-- interruptor, campo y barra ------------------------------------------------------
function K.Interruptor(padre, texto, detalle, leer, poner)
	local b = CreateFrame("Button", nil, padre)
	b:SetHeight(detalle and 40 or 26)
	local via = K.Panel(b, K.COLOR.honda, true, 9); via:SetSize(36, 18); via:SetPoint("LEFT", 0, 0)
	local bola = b:CreateTexture(nil, "OVERLAY"); bola:SetTexture(M .. "Disco"); bola:SetSize(12, 12); bola:SetParent(via)
	local t = K.Texto(b, 12); t:SetPoint("TOPLEFT", 46, detalle and -5 or -6); t:SetPoint("RIGHT"); t:SetHeight(14); t:SetText(texto)
	if detalle then local d = K.Texto(b, 10, "tenue"); d:SetPoint("TOPLEFT", 46, -21); d:SetPoint("RIGHT"); d:SetHeight(12); d:SetText(detalle) end
	function b:Pintar()
		local r, g, c = unpack(K.acento)
		bola:ClearAllPoints()
		if leer() then bola:SetPoint("RIGHT", -3, 0); bola:SetVertexColor(1, 1, 1); via:Fondo(r * .6, g * .6, c * .6, 1)
		else bola:SetPoint("LEFT", 3, 0); bola:SetVertexColor(.5, .54, .6); via:Fondo(unpack(K.COLOR.honda)) end
	end
	b:SetScript("OnClick", function(self) poner(not leer()); self:Pintar(); PlaySound("igMainMenuOptionCheckBoxOn") end)
	b:SetScript("OnShow", b.Pintar)
	K.ConAcento(function() if A.db then b:Pintar() end end)
	return b
end
function K.Campo(padre, ancho, pista, alCambiar)
	local caja = K.Panel(padre, K.COLOR.honda, true, 6); caja:SetSize(ancho, 30)
	local e = CreateFrame("EditBox", nil, caja)
	e:SetPoint("TOPLEFT", 10, 0); e:SetPoint("BOTTOMRIGHT", -10, 0); e:SetAutoFocus(false)
	e:SetFont("Fonts\\FRIZQT__.TTF", 13, ""); e:SetTextColor(unpack(K.COLOR.texto))
	local p = K.Texto(caja, 12, "tenue"); p:SetPoint("LEFT", 11, 0); p:SetText(pista or "")
	e:SetScript("OnTextChanged", function(self) if self:GetText() == "" then p:Show() else p:Hide() end if alCambiar then alCambiar(self:GetText()) end end)
	e:SetScript("OnEscapePressed", e.ClearFocus); e:SetScript("OnEnterPressed", e.ClearFocus)
	e:SetScript("OnEditFocusGained", function() caja:Filo(K.acento[1], K.acento[2], K.acento[3], .8) end)
	e:SetScript("OnEditFocusLost", function() caja:Filo(1, 1, 1, .10) end)
	caja.campo = e
	return caja
end
function K.Barra(padre, ancho, alto)
	local f = K.Panel(padre, K.COLOR.honda, false, alto / 2); f:SetSize(ancho, alto)
	local l = CreateFrame("Frame", nil, f); l:SetPoint("LEFT"); l:SetHeight(alto)
	K.Placa(l, { 1, 1, 1, 1 }, false, alto / 2)
	function f:Valor(v, r, g, b)
		if v <= 0 then l:Hide() return end
		l:SetWidth(math.max(alto, self:GetWidth() * math.min(1, v))); l:Fondo(r, g, b, 1); l:Show()
	end
	return f
end
--- Color según lo cerca que está del ideal (0-1)
function K.ColorAvance(v)
	if v >= .999 then return 1, .83, .43 elseif v >= .7 then return .45, .95, .55 elseif v >= .4 then return 1, .72, .32 end
	return 1, .42, .38
end

-- zona con desplazamiento: z.hoja es donde se dibuja; z:Alto(n) fija su altura ----------------------------------
function K.Zona(padre)
	local z = CreateFrame("ScrollFrame", nil, padre)
	local hoja = CreateFrame("Frame", nil, z); hoja:SetSize(10, 10); z:SetScrollChild(hoja); z.hoja = hoja
	local via = K.Liso(z, "OVERLAY", 1, 1, 1, .05); via:SetWidth(4); via:SetPoint("TOPRIGHT"); via:SetPoint("BOTTOMRIGHT")
	local asa = CreateFrame("Button", nil, z); asa:SetWidth(10)
	local t = K.Liso(asa, "OVERLAY", 1, 1, 1, .35); t:SetWidth(4); t:SetPoint("TOPRIGHT"); t:SetPoint("BOTTOMRIGHT")
	K.ConAcento(function(r, g, b) t:SetVertexColor(r, g, b, .75) end)
	local alto = 1
	local function Colocar()
		local h = z:GetHeight()
		local sobra = alto - h
		if sobra <= 1 then asa:Hide(); via:Hide(); z:SetVerticalScroll(0) return end
		local v = math.max(0, math.min(sobra, z:GetVerticalScroll()))
		z:SetVerticalScroll(v)
		local ha = math.max(26, h * h / alto)
		asa:SetHeight(ha); asa:ClearAllPoints(); asa:SetPoint("TOPRIGHT", 0, -(h - ha) * v / sobra)
		asa:Show(); via:Show()
	end
	function z:Alto(n) alto = n; hoja:SetHeight(math.max(1, n)); Colocar() end
	function z:Arriba() self:SetVerticalScroll(0); Colocar() end
	z:EnableMouseWheel(true)
	z:SetScript("OnMouseWheel", function(self, d) self:SetVerticalScroll(self:GetVerticalScroll() - d * 60); Colocar() end)
	z:SetScript("OnSizeChanged", function(self, w) hoja:SetWidth(math.max(1, w - 12)); Colocar() end)
	asa:SetScript("OnMouseDown", function(self)
		local y0, v0 = select(2, GetCursorPosition()) / z:GetEffectiveScale(), z:GetVerticalScroll()
		self:SetScript("OnUpdate", function(s)
			if not IsMouseButtonDown("LeftButton") then s:SetScript("OnUpdate", nil) return end
			local y, h = select(2, GetCursorPosition()) / z:GetEffectiveScale(), z:GetHeight()
			z:SetVerticalScroll(v0 + (y0 - y) * (alto - h) / math.max(1, h - s:GetHeight())); Colocar()
		end)
	end)
	return z
end

-- casilla de objeto -----------------------------------------------------------------
-- clic: probárselo con Ctrl, enlazar con Mayús; clic derecho: deseos. b.alClic(b, botón) manda si devuelve true
function K.Objeto(padre, tam)
	local b = CreateFrame("Button", nil, padre)
	b:SetSize(tam, tam); b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b.borde = K.Liso(b, "BACKGROUND", .3, .33, .38); b.borde:SetAllPoints()
	b.fondo = K.Liso(b, "BORDER", .04, .045, .055); b.fondo:SetPoint("TOPLEFT", 2, -2); b.fondo:SetPoint("BOTTOMRIGHT", -2, 2)
	b.icono = b:CreateTexture(nil, "ARTWORK"); b.icono:SetPoint("TOPLEFT", 2, -2); b.icono:SetPoint("BOTTOMRIGHT", -2, 2); b.icono:SetTexCoord(.08, .92, .08, .92)
	b.marca = K.Signo(b, 1, math.max(14, tam * .45)); b.marca:SetPoint("BOTTOMRIGHT", 2, -2); b.marca:SetVertexColor(.45, .95, .55); b.marca:Hide()
	b.estrella = K.Glifo(b, 4, math.max(12, tam * .36)); b.estrella:SetDrawLayer("OVERLAY"); b.estrella:SetPoint("TOPLEFT", -3, 3); b.estrella:SetVertexColor(1, .83, .43); b.estrella:Hide()
	--- id del objeto (o nil con un icono suelto); enlace: el concreto, con gemas y encantamiento
	function b:Poner(id, icono, enlace)
		self.id, self.enlace, self.mejora = id, enlace, nil
		self.marca:Hide(); self.estrella:Hide()
		if not id then
			self.icono:SetTexture(icono); self.borde:SetVertexColor(.22, .25, .30)
			return
		end
		local _, _, calidad, _, _, textura = A.Objetos:Info(id)
		self.icono:SetTexture(textura or GetItemIcon(id) or "Interface\\Icons\\INV_Misc_QuestionMark")
		local r, g, c = GetItemQualityColor(calidad or 1)
		self.borde:SetVertexColor(r * .85, g * .85, c * .85)
		if A.pj.deseos[id] then self.estrella:Show() end
	end
	function b:PonerMejora(m)
		local _, icono = A.Objetos:Mejora(m)
		self:Poner(m.tipo == "o" and m.id or nil, icono)
		self.mejora = m
	end
	function b:Tengo(si) if si then self.marca:Show() else self.marca:Hide() end end
	b:SetScript("OnEnter", function(self)
		if self.alEntrar then self:alEntrar() end
		if not self.id and not self.mejora then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetHyperlink((self.enlace and self.enlace:match("item:[%-%d:]+")) or (self.mejora and self.mejora.tipo == "h" and "spell:" .. self.mejora.id) or "item:" .. self.id)
		if self.pista then GameTooltip:AddLine(self.pista, .54, .58, .64, true) end
		GameTooltip:Show()
		if IsShiftKeyDown() and self.id and GameTooltip_ShowCompareItem then GameTooltip_ShowCompareItem() end
	end)
	b:SetScript("OnLeave", function(self) GameTooltip:Hide(); if self.alSalir then self:alSalir() end end)
	b:SetScript("OnClick", function(self, boton)
		if self.alClic and self:alClic(boton) then return end
		if not self.id then return end
		local enlace = self.enlace or select(2, GetItemInfo(self.id))
		if boton == "RightButton" then A.Deseos:Cambiar(self.id)
		elseif enlace and IsModifiedClick("CHATLINK") then
			ChatEdit_InsertLink(enlace)      -- no se abre el chat por código: contaminaría las macros
		elseif enlace and IsModifiedClick("DRESSUP") then DressUpItemLink(enlace) end
	end)
	return b
end

--- Reserva de piezas que se reutilizan: r:Dame() entrega la siguiente, r:Empezar() vuelve a la primera
function K.Reserva(crear)
	local r, usadas = {}, 0
	function r:Empezar() usadas = 0 end
	function r:Dame() usadas = usadas + 1; if not self[usadas] then self[usadas] = crear(usadas) end self[usadas]:Show(); return self[usadas] end
	function r:Acabar() for i = usadas + 1, #self do self[i]:Hide() end end
	return r
end
