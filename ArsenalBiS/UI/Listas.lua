--[[ Arsenal BiS - UI/Listas.lua
     Página «Listas»: la lista completa de cualquier clase y fase, con lo que ya tienes marcado. En «Mi lista» se
     pueden soltar objetos, ordenarlos y quitarlos; las listas se copian, se comparten y se reciben por texto.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local K, C, O = A.Kit, A.Catalogo, A.Objetos
local P = { clave = "listas", nombre = "Listas", glifo = 2, seleccion = true, detalle = "Clic derecho en un objeto: a tus deseos. Mayús + clic: enlazarlo en el chat. Ctrl + clic: probártelo." }
A.UI:Pagina(P)

local function Soltar(fila)
	if C.sel.fuente ~= "mia" then return end
	local tipo, id = GetCursorInfo()
	if tipo ~= "item" then return end
	ClearCursor()
	C:Editar(fila.ranura, "poner", nil, C:Mio(id))
end
local function MenuObjeto(b, boton)
	if C.sel.fuente ~= "mia" or boton ~= "LeftButton" or IsModifierKeyDown() then return end
	if GetCursorInfo() then Soltar(b.fila) return true end
	local r, i = b.fila.ranura, b.puesto
	K.Menu(b, {
		{ "Subir un puesto", function() C:Editar(r, "subir", i) end },
		{ "Bajar un puesto", function() C:Editar(r, "bajar", i) end },
		{ "Quitar de la lista", function() C:Editar(r, "quitar", i) end, color = K.COLOR.mal },
	})
	return true
end

function P:Crear(f)
	self.copiar = K.Boton(f, "Copiar a mi lista", 140, 28, function()
		local lista = C:Actual()
		if lista then C:Copiar(lista, C.sel); A:Decir("copiada a «Mi lista». Ahora puedes cambiarla.") end
	end, "fuerte")
	self.copiar:SetPoint("TOPLEFT")
	K.Ayuda(self.copiar, "Copiar a mi lista", "Copia esta lista a «Mi lista» en la misma fase, para cambiarla a tu gusto. Sustituye lo que hubiera allí.")
	self.vaciar = K.Boton(f, "Vaciar mi lista", 140, 28, function() K.Menu(self.vaciar, { { "Sí, vaciar esta fase", function() C:BorrarMia() end, color = K.COLOR.mal }, { "No" } }) end)
	self.vaciar:SetPoint("TOPLEFT")
	local comp = K.Boton(f, "Compartir", 100, 28, function()
		local lista = C:Actual()
		if lista then A.UI:Dialogo("Compartir esta lista", "Copia el texto con Ctrl + C y pásaselo a quien quieras. Lo pega en «Recibir una lista».", C:Exportar(lista, C.sel)) end
	end)
	comp:SetPoint("LEFT", self.copiar, "RIGHT", 6, 0); self.compartir = comp
	local rec = K.Boton(f, "Recibir una lista", 140, 28, function()
		local d
		d = A.UI:Dialogo("Recibir una lista", "Pega aquí el texto que te han pasado (Ctrl + V). Se guarda en «Mi lista» y sustituye lo que hubiera en esa fase.", nil, function(t)
			local ok, por = C:Importar(t)
			if ok then d:Hide(); A:Decir("lista guardada en «Mi lista».") else A:Decir(por .. ".") end
		end)
	end)
	rec:SetPoint("LEFT", comp, "RIGHT", 6, 0)
	self.nota = K.Texto(f, 11, "tenue"); self.nota:SetPoint("LEFT", rec, "RIGHT", 14, 0); self.nota:SetPoint("RIGHT"); self.nota:SetHeight(28)

	local z = K.Zona(f); z:SetPoint("TOPLEFT", 0, -38); z:SetPoint("BOTTOMRIGHT"); self.zona = z
	self.filas = K.Reserva(function(i)
		local r = K.Panel(z.hoja, K.COLOR.placa, true, 7)
		r:SetHeight(50); r:SetPoint("TOPLEFT", 0, -(i - 1) * 56); r:SetPoint("RIGHT"); r:EnableMouse(true)
		r.nombre = K.Texto(r, 13); r.nombre:SetPoint("LEFT", 14, 0); r.nombre:SetWidth(140); r.nombre:SetHeight(16)
		r.objetos = K.Reserva(function(n)
			local b = K.Objeto(r, 38); b:SetPoint("LEFT", 160 + (n - 1) * 46, 0)
			b.fila, b.alClic = r, MenuObjeto
			b.n = K.Texto(b, 10, "texto", true); b.n:SetPoint("BOTTOMLEFT", 3, 3)
			b:SetScript("OnReceiveDrag", function() Soltar(r) end)
			return b
		end)
		r.vacio = K.Texto(r, 11, "tenue"); r.vacio:SetPoint("LEFT", 160, 0); r.vacio:SetText("Suelta aquí un objeto")
		r.raya = K.Liso(r, "ARTWORK", 1, 1, 1, .08); r.raya:SetSize(1, 30); r.raya:SetPoint("LEFT", 536, 0)
		r.mejoras = K.Reserva(function(n) local b = K.Objeto(r, 30); b:SetPoint("LEFT", 552 + (n - 1) * 36, 0); return b end)
		r:SetScript("OnReceiveDrag", Soltar); r:SetScript("OnMouseUp", function(self) if GetCursorInfo() then Soltar(self) end end)
		return r
	end)
	self.hueco = K.Texto(z.hoja, 13, "tenue"); self.hueco:SetPoint("TOP", 0, -60); self.hueco:SetJustifyH("CENTER")
end

function P:Pintar()
	local lista, mia = C:Actual(), C.sel.fuente == "mia"
	if mia then self.copiar:Hide(); self.vaciar:Show() else self.copiar:Show(); self.vaciar:Hide() end
	self.compartir:Permitir(lista)
	self.vaciar:Permitir(lista)
	self.nota:SetText(mia and "Suelta un objeto en su fila para añadirlo. Clic en uno para moverlo o quitarlo." or "Marca verde: ya lo tienes. Estrella: está en tus deseos. A la derecha, encantamiento y gemas.")
	self.filas:Empezar()
	local n = 0
	for _, ranura in ipairs(C.RANURAS) do
		local r = lista and lista[ranura]
		if r or mia then
			n = n + 1
			local x = self.filas:Dame()
			x.ranura = ranura; x.nombre:SetText(C.RANURA[ranura])
			x.objetos:Empezar()
			for i, id in ipairs(r and r.objetos or {}) do
				local b = x.objetos:Dame()
				b.puesto = i; b:Poner(id); b:Tengo(O:Tengo(id)); b.n:SetText(i)
				b.n:SetTextColor(unpack(i == 1 and K.COLOR.oro or K.COLOR.texto))
			end
			x.objetos:Acabar()
			if r then x.vacio:Hide() else x.vacio:Show() end
			x.mejoras:Empezar()
			for _, m in ipairs(r and r.mejoras or {}) do if m then x.mejoras:Dame():PonerMejora(m) end end
			x.mejoras:Acabar()
		end
	end
	self.filas:Acabar()
	if n == 0 then self.hueco:SetText("No hay lista para esta selección."); self.hueco:Show() else self.hueco:Hide() end
	self.zona:Alto(math.max(120, n * 56))
end
-- al cambiar de lista se vuelve arriba (al editarla, no)
local ultima
A:Oir("SELECCION", function()
	local s = C.sel
	local esta = table.concat({ s.clase, s.esp, s.fuente, s.fase }, ":")
	if P.zona and esta ~= ultima then P.zona:Arriba() end
	ultima = esta
end)
