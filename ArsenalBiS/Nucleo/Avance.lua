--[[ Arsenal BiS - Nucleo/Avance.lua
     Compara el equipo con una lista: puesto de cada pieza, objetivo de cada casilla, porcentaje, lo que falta
     y si un objeto es una mejora para ti.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local V = {}
A.Avance = V
local C, O = A.Catalogo, A.Objetos

V.ORDEN = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }
local RANURA_DE = { [1] = "cab", [2] = "cue", [3] = "hom", [15] = "esp", [5] = "pec", [9] = "mun", [10] = "man", [6] = "cin", [7] = "pie",
	[8] = "bot", [11] = "ani", [12] = "ani", [13] = "aba", [14] = "aba" }
local DOBLE = { ani = true, aba = true }

local function Puesto(r, id)
	if not r or not id then return end
	id = C:Mio(id)
	for i, x in ipairs(r.objetos) do if x == id then return i end end
end
V.Puesto = Puesto
local function Valor(p) return p and math.max(.25, 1 - (p - 1) * .15) or 0 end

--- Lo que lleva una unidad: { [casilla] = enlace }
function V:Enlaces(unidad)
	local t = {}
	for _, inv in ipairs(self.ORDEN) do t[inv] = GetInventoryItemLink(unidad, inv) end
	return t
end

local function DosManos(enlace) return enlace and select(9, GetItemInfo(enlace)) == "INVTYPE_2HWEAPON" end
local function Ranuras(lista, enlaces)
	local t = {}
	for inv, r in pairs(RANURA_DE) do t[inv] = r end
	local dos = DosManos(enlaces[16])
	if lista.arm then t[16] = "arm"
		if not (dos and not enlaces[17]) then t[17] = "izq" end
	elseif lista.ar2 and (dos or not lista.ar1) then t[16] = "ar2"
	else t[16] = "ar1"; t[17] = "izq" end
	t[18] = lista.rel and "rel" or "dis"
	return t
end

--- { casillas = { [inv] = {...} }, pct, bis, total }. propio: mira también bolsas y banco
function V:Calcular(lista, enlaces, propio)
	local res = { casillas = {}, bis = 0, total = 0, pct = 0 }
	lista = lista or {}
	local ranuras, suma = Ranuras(lista, enlaces), 0
	for _, inv in ipairs(self.ORDEN) do
		local ranura = ranuras[inv]
		local r = ranura and lista[ranura]
		local id = O.IdDe(enlaces[inv])
		local c = { inv = inv, ranura = ranura, id = id, enlace = enlaces[inv], lista = r, puesto = Puesto(r, id) }
		c.sinEncanto, c.huecos = O:Falta(enlaces[inv], inv)
		res.casillas[inv] = c
	end
	-- casillas dobles: a cada una, el objetivo que aún no llevas
	local function Doble(a, b)
		local x, y = res.casillas[a], res.casillas[b]
		if not x.lista then return end
		local o = x.lista.objetos
		if x.puesto and x.puesto == y.puesto then y.puesto = nil end
		local mejor, peor = x, y
		if (y.puesto or 99) < (x.puesto or 99) then mejor, peor = y, x end
		mejor.valor = Valor(mejor.puesto)
		peor.valor = Valor(peor.puesto and math.max(1, peor.puesto - 1))
		local quedan = {}
		for i = 1, math.min(2, #o) do if x.puesto ~= i and y.puesto ~= i then quedan[#quedan + 1] = o[i] end end
		for _, c in ipairs({ peor, mejor }) do
			if c.puesto and c.puesto <= 2 then c.objetivo = o[c.puesto]; c.bis = true
			else c.objetivo = table.remove(quedan, c == peor and #quedan or 1) end
		end
	end
	Doble(11, 12); Doble(13, 14)
	for _, inv in ipairs(self.ORDEN) do
		local c = res.casillas[inv]
		if c.lista then
			if not DOBLE[c.ranura] then
				c.objetivo = c.lista.objetos[1]
				c.valor = Valor(c.puesto)
				c.bis = c.puesto == 1
			end
			if propio then
				for i, id in ipairs(c.lista.objetos) do
					if i >= (c.puesto or 99) then break end
					local donde = O:Tengo(id)
					if donde == "bolsas" or donde == "banco" then c.guardado = { id = id, puesto = i, donde = donde }; break end
				end
			end
			res.total = res.total + 1
			if c.bis then res.bis = res.bis + 1 end
			suma = suma + (c.valor or 0)
		end
	end
	if res.total > 0 then res.pct = suma / res.total end
	return res
end

-- tu personaje con tu elección (se guarda hasta que algo cambia) ----------------------------------------
local mio
local function Olvidar() mio = nil end
for _, m in ipairs({ "INVENTARIO", "ELECCION", "LISTAS", "OBJETOS" }) do A:Oir(m, Olvidar) end
function V:Mio()
	if not mio then
		local s = C:Mia()
		mio = self:Calcular(C:Lista(s.clase, s.esp, s.fuente, s.fase), self:Enlaces("player"), true)
		mio.sel = s
	end
	return mio
end

--- Mejor puesto que ya tienes (puesto o guardado) en una ranura; en las dobles, el segundo mejor
local function Actual(ranura, r)
	local n, pide = 0, DOBLE[ranura] and 2 or 1
	for i, id in ipairs(r.objetos) do
		if O:Tengo(id) then n = n + 1; if n == pide then return i end end
	end
end
--- Si el objeto está en tu lista: ranura, puesto en la lista, y si mejora lo que tienes
function V:ParaMi(id)
	local s = C:Mia()
	local lista = C:Lista(s.clase, s.esp, s.fuente, s.fase)
	if not lista then return end
	local tiene = O:Tengo(C:Mio(id))
	for _, ranura in ipairs(C.RANURAS) do
		local r = lista[ranura]
		local p = Puesto(r, id)
		if p then return ranura, p, not tiene and p < (Actual(ranura, r) or 99) end
	end
end

--- Lo que falta de la lista: { { id, ranura, puesto } }. todo: cualquier objeto mejor que lo que tienes, no solo el objetivo
function V:Falta(lista, todo)
	local out, visto = {}, {}
	if not lista then return out end
	local ranuras = Ranuras(lista, self:Enlaces("player"))
	for _, inv in ipairs(self.ORDEN) do
		local ranura = ranuras[inv]
		local r = ranura and not visto[ranura] and lista[ranura]
		if r then
			visto[ranura] = true
			local tope = todo and (Actual(ranura, r) or 99) - 1 or (DOBLE[ranura] and 2 or 1)
			for i = 1, math.min(tope, #r.objetos) do
				if not O:Tengo(r.objetos[i]) then out[#out + 1] = { id = r.objetos[i], ranura = ranura, puesto = i } end
			end
		end
	end
	return out
end

-- resumen por personaje, para la página «Personajes» -----------------------------------------------------
local function Apuntar()
	if not A.clase then return end
	local m = V:Mio()
	if m.total == 0 then return end
	local nivel, n = 0, 0
	for _, inv in ipairs(V.ORDEN) do
		local c = m.casillas[inv]
		local ni = c and c.id and select(4, GetItemInfo(c.id))
		if ni then nivel, n = nivel + ni, n + 1 end
	end
	A.db.personajes[A.nombre .. "-" .. A.reino] = { nombre = A.nombre, reino = A.reino, clase = A.clase, esp = m.sel.esp, fase = m.sel.fase, fuente = m.sel.fuente,
		pct = m.pct, bis = m.bis, total = m.total, nivel = n > 0 and nivel / n or 0, cuando = time() }
end
A:Oir("INVENTARIO", function() A:Luego(2, Apuntar, "apuntar") end)
A:Oir("ELECCION", function() A:Luego(2, Apuntar, "apuntar") end)
