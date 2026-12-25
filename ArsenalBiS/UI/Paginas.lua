--[[ Arsenal BiS - UI/Paginas.lua
     Páginas «Deseos», «¿Para quién?» (busca un objeto en todas las listas) y «Personajes».
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local K, C, O = A.Kit, A.Catalogo, A.Objetos

-- Deseos ------------------------------------------------------------------------
local D = { clave = "deseos", nombre = "Lista de deseos", corto = "Deseos", glifo = 4, detalle = "Lo que quieres conseguir, esté o no en las listas. Se añade con clic derecho en cualquier objeto de Arsenal BiS." }
A.UI:Pagina(D)
function D:Crear(f)
	local caja = K.Campo(f, 360, "Pega un enlace (Mayús + clic) o el número del objeto")
	caja:SetPoint("TOPLEFT")
	local function Poner()
		local t = caja.campo:GetText()
		local id = O.IdDe(t) or tonumber(t:match("^%s*(%d+)%s*$"))
		if id and not A.pj.deseos[C:Mio(id)] then A.Deseos:Cambiar(id) elseif not id then A:Decir("eso no es un objeto.") return end
		caja.campo:SetText("")
	end
	caja.campo:SetScript("OnEnterPressed", Poner)
	self.campo = caja.campo
	local mas = K.Boton(f, "Añadir", 90, 30, Poner, "fuerte"); mas:SetPoint("LEFT", caja, "RIGHT", 6, 0)
	self.chat = K.Boton(f, "Al chat", 90, 30, function(b) A.UI:MenuChat(b, function() return A.UI:LineasDe("Arsenal BiS · mis deseos:", D.ids) end) end); self.chat:SetPoint("LEFT", mas, "RIGHT", 6, 0)
	local z = K.Zona(f); z:SetPoint("TOPLEFT", 0, -42); z:SetPoint("BOTTOMRIGHT"); self.zona = z
	self.filas = K.Reserva(function(i)
		local r = K.Panel(z.hoja, K.COLOR.placa, true, 7); r:SetHeight(52); r:SetPoint("TOPLEFT", 0, -(i - 1) * 58); r:SetPoint("RIGHT")
		r.obj = K.Objeto(r, 38); r.obj:SetPoint("LEFT", 8, 0)
		r.n = K.Texto(r, 13); r.n:SetPoint("TOPLEFT", 58, -9); r.n:SetWidth(500); r.n:SetHeight(16)
		r.d = K.Texto(r, 11, "tenue"); r.d:SetPoint("TOPLEFT", 58, -29); r.d:SetWidth(640); r.d:SetHeight(13)
		r.e = K.Texto(r, 12); r.e:SetPoint("RIGHT", -112, 0); r.e:SetJustifyH("RIGHT")
		local q = K.Boton(r, "Quitar", 84, 26, function() A.Deseos:Cambiar(r.obj.id) end); q:SetPoint("RIGHT", -12, 0)
		return r
	end)
	self.hueco = K.Texto(z.hoja, 14, "tenue"); self.hueco:SetPoint("TOP", 0, -80); self.hueco:SetWidth(560); self.hueco:SetJustifyH("CENTER")
	self.hueco:SetText("Aún no tienes deseos. Haz clic derecho en un objeto de «Listas» o «Mi equipo», o pega aquí arriba su enlace.")
end
function D:Pintar()
	local ids = {}
	for id in pairs(A.pj.deseos) do ids[#ids + 1] = id end
	table.sort(ids, function(a, b) if A.pj.deseos[a] ~= A.pj.deseos[b] then return A.pj.deseos[a] < A.pj.deseos[b] end return a < b end)
	self.ids = ids
	self.filas:Empezar()
	for _, id in ipairs(ids) do
		local r = self.filas:Dame()
		r.obj:Poner(id); r.n:SetText(O:Nombre(id, true)); r.d:SetText(A.Procedencia:Texto(id) or "Origen sin datos")
		local donde = O:Tengo(id)
		r.obj:Tengo(donde)
		r.e:SetText(donde and "Conseguido" or "Pendiente"); r.e:SetTextColor(unpack(donde and K.COLOR.bien or K.COLOR.tenue))
	end
	self.filas:Acabar()
	if #ids == 0 then self.hueco:Show() else self.hueco:Hide() end
	self.chat:Permitir(#ids > 0)
	self.zona:Alto(math.max(200, #ids * 58))
end

-- ¿Para quién? --------------------------------------------------------------------
local B = { clave = "buscar", nombre = "¿Para quién es?", corto = "¿Para quién?", glifo = 5, detalle = "Escribe parte del nombre, pega un enlace o suelta un objeto: verás qué especializaciones lo quieren y en qué puesto." }
A.UI:Pagina(B)
function B:Crear(f)
	local caja = K.Campo(f, 460, "Nombre, número o enlace del objeto", function(t) B.texto = t; A:Luego(.3, function() if B.marco:IsShown() then B.elegido = nil; B:Pintar() end end, "buscar") end)
	caja:SetPoint("TOPLEFT"); self.campo = caja.campo
	local function Soltar()
		local tipo, id = GetCursorInfo()
		if tipo == "item" then ClearCursor(); caja.campo:SetText(id) end
	end
	caja.campo:SetScript("OnReceiveDrag", Soltar); caja.campo:SetScript("OnMouseDown", Soltar)
	self.nota = K.Texto(f, 11, "tenue"); self.nota:SetPoint("LEFT", caja, "RIGHT", 14, 0); self.nota:SetPoint("RIGHT"); self.nota:SetHeight(26)
	local z = K.Zona(f); z:SetPoint("TOPLEFT", 0, -42); z:SetPoint("BOTTOMLEFT"); z:SetWidth(460); self.zona = z
	self.filas = K.Reserva(function(i)
		local r = CreateFrame("Button", nil, z.hoja); r:SetHeight(42); r:SetPoint("TOPLEFT", 0, -(i - 1) * 46); r:SetPoint("RIGHT")
		K.Placa(r, K.COLOR.placa, true, 6)
		r.obj = K.Objeto(r, 32); r.obj:SetPoint("LEFT", 6, 0)
		r.n = K.Texto(r, 12); r.n:SetPoint("TOPLEFT", 46, -7); r.n:SetPoint("RIGHT", -10, 0); r.n:SetHeight(14)
		r.d = K.Texto(r, 10, "tenue"); r.d:SetPoint("TOPLEFT", 46, -24); r.d:SetPoint("RIGHT", -10, 0); r.d:SetHeight(12)
		r:SetScript("OnClick", function() B.elegido = r.obj.id; B:Pintar() end)
		r.obj.alClic = function(o, boton) if boton == "LeftButton" and not IsModifierKeyDown() then B.elegido = o.id; B:Pintar() return true end end
		return r
	end)
	local d = K.Panel(f, K.COLOR.placa, true, 8); d:SetPoint("TOPLEFT", 474, -42); d:SetPoint("BOTTOMRIGHT"); self.detalle = d
	d.obj = K.Objeto(d, 44); d.obj:SetPoint("TOPLEFT", 14, -14)
	d.n = K.Texto(d, 15); d.n:SetPoint("TOPLEFT", 68, -16); d.n:SetPoint("RIGHT", -14, 0); d.n:SetHeight(18)
	d.d = K.Texto(d, 11, "tenue"); d.d:SetPoint("TOPLEFT", 68, -38); d.d:SetPoint("RIGHT", -14, 0); d.d:SetHeight(26); d.d:SetJustifyV("TOP")
	local zd = K.Zona(d); zd:SetPoint("TOPLEFT", 14, -72); zd:SetPoint("BOTTOMRIGHT", -8, 10); d.zona = zd
	d.filas = K.Reserva(function(i)
		local r = CreateFrame("Button", nil, zd.hoja); r:SetHeight(32); r:SetPoint("TOPLEFT", 0, -(i - 1) * 34); r:SetPoint("RIGHT")
		r.luz = K.Liso(r, "BACKGROUND", 1, 1, 1, .06); r.luz:SetAllPoints(); r.luz:Hide()
		r.i = r:CreateTexture(nil, "ARTWORK"); r.i:SetSize(24, 24); r.i:SetPoint("LEFT", 4, 0); r.i:SetTexCoord(.08, .92, .08, .92)
		r.t = K.Texto(r, 12); r.t:SetPoint("LEFT", 36, 0); r.t:SetWidth(190); r.t:SetHeight(14)
		r.p = K.Texto(r, 13); r.p:SetPoint("LEFT", 232, 0); r.p:SetWidth(40); r.p:SetHeight(15)
		r.f = K.Texto(r, 11, "tenue"); r.f:SetPoint("LEFT", 278, 0); r.f:SetPoint("RIGHT", -6, 0); r.f:SetHeight(13)
		r:SetScript("OnEnter", function(self) self.luz:Show() end); r:SetScript("OnLeave", function(self) self.luz:Hide() end)
		r:SetScript("OnClick", function(self)
			C.ajena = nil
			C:Elegir("clase", self.dato.clase); C:Elegir("esp", self.dato.esp); A.UI:Abrir("listas")
		end)
		return r
	end)
end
local function Encontrar(t)
	local id = O.IdDe(t) or tonumber((t:match("^%s*(%d+)%s*$")))
	if id then return { id }, 0 end
	t = t:lower():gsub("^%s+", ""):gsub("%s+$", "")
	if #t < 3 then return {}, 0 end
	local out, faltan, visto = {}, 0, {}
	for i in pairs(C:Indice()) do
		local mio = C:Mio(i)
		if not visto[mio] then
			visto[mio] = true
			local n = GetItemInfo(mio)
			if not n then faltan = faltan + 1; O:Info(mio)      -- se pide: aparecerá en unos segundos
			elseif n:lower():find(t, 1, true) then out[#out + 1] = mio end
		end
	end
	table.sort(out, function(a, b)
		local na, nb = select(4, GetItemInfo(a)) or 0, select(4, GetItemInfo(b)) or 0
		if na ~= nb then return na > nb end
		return a < b
	end)
	return out, faltan
end
function B:Pintar()
	local ids, faltan = Encontrar(self.texto or "")
	local total = #ids
	self.filas:Empezar()
	for i = 1, math.min(60, total) do
		local r = self.filas:Dame()
		r.obj:Poner(ids[i]); r.n:SetText(O:Nombre(ids[i], true))
		local nivel = select(4, GetItemInfo(ids[i]))
		r.d:SetText((nivel and "Nivel " .. nivel .. " · " or "") .. (A.Procedencia:Texto(ids[i]) or "Origen sin datos"))
	end
	self.filas:Acabar(); self.zona:Alto(math.min(60, total) * 46)
	self.nota:SetText(#(self.texto or "") < 3 and "Escribe al menos tres letras." or
		(total == 0 and "Sin resultados." or total > 60 and ("%d resultados: se ven los 60 de más nivel."):format(total) or total .. (total == 1 and " resultado." or " resultados.")) ..
		(faltan > 0 and (" Pidiendo %d nombres al servidor..."):format(faltan) or ""))
	local d, id = self.detalle, self.elegido or ids[1]
	if not id then d:Hide() return end
	d:Show(); d.obj:Poner(id); d.obj:Tengo(O:Tengo(id)); d.n:SetText(O:Nombre(id, true)); d.d:SetText(A.Procedencia:Texto(id) or "Origen sin datos")
	local usos = A.Descripcion:Resumen(id)
	d.filas:Empezar()
	for _, x in ipairs(usos) do
		local r = d.filas:Dame()
		local nombre, icono = C:Espec(x.clase, x.esp)
		r.dato = x; r.i:SetTexture(icono); r.t:SetText(C:Hex(x.clase) .. nombre .. "|r"); r.p:SetText(A.Descripcion.Puesto(x.puesto)); r.f:SetText(x.fases)
	end
	d.filas:Acabar(); d.zona:Alto(#usos * 34)
	if #usos == 0 then d.d:SetText("No está en ninguna lista. " .. (A.Procedencia:Texto(id) or "")) end
end
function A.UI:Buscar(texto) if B.campo then B.campo:SetText(texto) end end

-- con la ventana abierta, Mayús + clic en un objeto del juego lo pone en el campo que esté activo
hooksecurefunc("HandleModifiedItemClick", function(enlace)
	if not enlace or not IsModifiedClick("CHATLINK") then return end
	for _, c in ipairs({ D.campo or false, B.campo or false }) do
		if c and c:IsVisible() and c:HasFocus() then c:SetText(enlace) end
	end
end)

-- Personajes ----------------------------------------------------------------------
local G = { clave = "personajes", nombre = "Mis personajes", corto = "Personajes", glifo = 6, detalle = "Se apunta solo al entrar con cada personaje de esta cuenta." }
A.UI:Pagina(G)
function G:Crear(f)
	local z = K.Zona(f); z:SetAllPoints(); self.zona = z
	self.fichas = K.Reserva(function(i)
		local r = K.Panel(z.hoja, K.COLOR.placa, true, 8)
		r:SetSize(468, 92); r:SetPoint("TOPLEFT", ((i - 1) % 2) * 478, -math.floor((i - 1) / 2) * 102)
		r.i = r:CreateTexture(nil, "ARTWORK"); r.i:SetSize(48, 48); r.i:SetPoint("TOPLEFT", 14, -14); r.i:SetTexCoord(.08, .92, .08, .92)
		r.n = K.Texto(r, 16); r.n:SetPoint("TOPLEFT", 74, -14); r.n:SetWidth(220); r.n:SetHeight(19)
		r.d = K.Texto(r, 11, "tenue"); r.d:SetPoint("TOPLEFT", 74, -36); r.d:SetWidth(270); r.d:SetHeight(26); r.d:SetJustifyV("TOP")
		r.p = K.Texto(r, 24); r.p:SetPoint("TOPRIGHT", -44, -14); r.p:SetJustifyH("RIGHT")
		r.b = K.Barra(r, 440, 6); r.b:SetPoint("BOTTOMLEFT", 14, 12)
		local q = CreateFrame("Button", nil, r); q:SetSize(22, 22); q:SetPoint("TOPRIGHT", -10, -10)
		local g = K.Glifo(q, 8, 18); g:SetPoint("CENTER"); g:SetVertexColor(.5, .54, .6)
		q:SetScript("OnClick", function() A.db.personajes[r.clave] = nil; G:Pintar() end)
		K.Ayuda(q, "Olvidar este personaje", "Vuelve a aparecer si entras con él.")
		return r
	end)
	self.hueco = K.Texto(z.hoja, 14, "tenue"); self.hueco:SetPoint("TOP", 0, -80); self.hueco:SetText("Tu avance se apuntará en unos segundos.")
end
function G:Pintar()
	local l = {}
	for k, p in pairs(A.db.personajes) do l[#l + 1] = { k, p } end
	table.sort(l, function(a, b) if a[2].pct ~= b[2].pct then return a[2].pct > b[2].pct end return a[1] < b[1] end)
	self.fichas:Empezar()
	for _, x in ipairs(l) do
		local r, p = self.fichas:Dame(), x[2]
		local esp, icono = C:Espec(p.clase, p.esp)
		r.clave = x[1]; r.i:SetTexture(icono); r.n:SetText(p.nombre); r.n:SetTextColor(C:Color(p.clase))
		r.d:SetText(("%s · %s · %s\n%d de %d BiS · nivel medio %d · %s"):format(esp, (C:NombreFase(p.fase)), p.reino, p.bis, p.total, p.nivel, date("%d/%m", p.cuando)))
		local cr, cg, cb = K.ColorAvance(p.pct)
		r.p:SetText(("%d %%"):format(p.pct * 100 + .5)); r.p:SetTextColor(cr, cg, cb); r.b:Valor(p.pct, cr, cg, cb)
	end
	self.fichas:Acabar()
	if #l == 0 then self.hueco:Show() else self.hueco:Hide() end
	self.zona:Alto(math.max(120, math.ceil(#l / 2) * 102))
end
