--[[ Arsenal BiS - Nucleo/Catalogo.lua
     Clases, especializaciones, ranuras y fases; lectura de las listas (se descifran al usarlas), listas propias
     del jugador, índice de objetos y la selección actual (clase, especialización, fuente y fase).
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local C = {}
A.Catalogo = C
local I = "Interface\\Icons\\"

C.CLASES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
-- clave, nombre, rama de talentos, icono. La primera de cada rama es la que se elige sola.
C.ESPECS = {
	WARRIOR = { { "armas", "Armas", 1, "Ability_Warrior_SavageBlow" }, { "furia", "Furia", 2, "Ability_Warrior_InnerRage" }, { "proteccion", "Protección", 3, "Ability_Warrior_DefensiveStance" } },
	PALADIN = { { "sagrado", "Sagrado", 1, "Spell_Holy_HolyBolt" }, { "proteccion", "Protección", 2, "Spell_Holy_DevotionAura" }, { "reprension", "Reprensión", 3, "Spell_Holy_AuraOfLight" } },
	HUNTER = { { "bestias", "Bestias", 1, "Ability_Hunter_BeastTaming" }, { "punteria", "Puntería", 2, "Ability_Marksmanship" }, { "supervivencia", "Supervivencia", 3, "Ability_Hunter_SwiftStrike" } },
	ROGUE = { { "asesinato", "Asesinato", 1, "Ability_Rogue_Eviscerate" }, { "combate", "Combate", 2, "Ability_BackStab" }, { "sutileza", "Sutileza", 3, "Ability_Stealth" } },
	PRIEST = { { "disciplina", "Disciplina", 1, "Spell_Holy_WordFortitude" }, { "sagrado", "Sagrado", 2, "Spell_Holy_GuardianSpirit" }, { "sombra", "Sombra", 3, "Spell_Shadow_ShadowWordPain" } },
	DEATHKNIGHT = { { "sangre_t", "Sangre (tanque)", 1, "Spell_Deathknight_BloodPresence" }, { "sangre_d", "Sangre (daño)", 1, "Spell_Shadow_BloodBoil" }, { "escarcha", "Escarcha", 2, "Spell_Deathknight_FrostPresence" }, { "profano", "Profano", 3, "Spell_Deathknight_UnholyPresence" } },
	SHAMAN = { { "elemental", "Elemental", 1, "Spell_Nature_Lightning" }, { "mejora", "Mejora", 2, "Spell_Nature_LightningShield" }, { "restauracion", "Restauración", 3, "Spell_Nature_MagicImmunity" } },
	MAGE = { { "arcano", "Arcano", 1, "Spell_Holy_MagicalSentry" }, { "fuego", "Fuego", 2, "Spell_Fire_FireBolt02" }, { "fuego_ffb", "Fuego (Pirofrío)", 2, "Ability_Mage_FrostFireBolt" }, { "escarcha", "Escarcha", 3, "Spell_Frost_FrostBolt02" } },
	WARLOCK = { { "afliccion", "Aflicción", 1, "Spell_Shadow_DeathCoil" }, { "demonologia", "Demonología", 2, "Spell_Shadow_Metamorphosis" }, { "destruccion", "Destrucción", 3, "Spell_Shadow_RainOfFire" } },
	DRUID = { { "equilibrio", "Equilibrio", 1, "Spell_Nature_StarFall" }, { "feral_d", "Feral (felino)", 2, "Ability_Druid_CatForm" }, { "feral_t", "Feral (oso)", 2, "Ability_Racial_BearForm" }, { "restauracion", "Restauración", 3, "Spell_Nature_HealingTouch" } },
}
C.FUENTES = {
	{ "wg", "Lista Wargames", "La nuestra: une las demás listas, comprobada con los datos del juego y con orden propio." },
	{ "tbc", "WoWTBC.gg", "Lista de WoWTBC.gg, de antes de las bandas al Sagrario Rubí." },
	{ "wh", "Wowhead", "Lista de Wowhead, de antes de las bandas a la Ciudadela." },
	{ "clase", "Lista de clase", "Una sola lista final para cada especialización." },
	{ "mia", "Mi lista", "La tuya: copia otra lista y cámbiala a tu gusto, o recibe la de un compañero." },
}
C.FASES = {
	{ "PR", "Previo", "Antes de las bandas" }, { "T7", "T7", "Naxxramas, Obsidiana y Malygos" }, { "T8", "T8", "Ulduar" },
	{ "T9", "T9", "Prueba del Cruzado" }, { "T10", "T10", "Ciudadela de la Corona de Hielo" }, { "RS", "Rubí", "Sagrario Rubí" },
	{ "TOP", "Final", "Lista final, sin fases" },
}
C.RANURAS = { "cab", "cue", "hom", "esp", "pec", "mun", "man", "cin", "pie", "bot", "ani", "aba", "arm", "ar1", "izq", "ar2", "dis", "rel" }
C.RANURA = {
	cab = "Cabeza", cue = "Cuello", hom = "Hombros", esp = "Espalda", pec = "Pecho", mun = "Muñecas", man = "Manos", cin = "Cintura",
	pie = "Piernas", bot = "Pies", ani = "Anillos", aba = "Abalorios", arm = "Arma", ar1 = "Arma de una mano", ar2 = "Arma de dos manos",
	izq = "Mano izquierda", dis = "A distancia", rel = "Reliquia",
}

function C:Color(clase)
	local c = RAID_CLASS_COLORS[clase or ""]
	if not c then return .37, .82, .94 end
	return c.r, c.g, c.b
end
function C:Hex(clase) local r, g, b = self:Color(clase); return ("|cff%02x%02x%02x"):format(r * 255, g * 255, b * 255) end
function C:NombreClase(clase) return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[clase]) or clase end
function C:Espec(clase, esp)
	for _, e in ipairs(self.ESPECS[clase] or {}) do if e[1] == esp then return e[2], I .. e[4], e[3] end end
	return esp or "?", I .. "INV_Misc_QuestionMark", 1
end
local function Nombre(lista, clave) for _, x in ipairs(lista) do if x[1] == clave then return x[2], x[3] end end return clave end
function C:NombreFuente(k) return Nombre(self.FUENTES, k) end
function C:NombreFase(k) return Nombre(self.FASES, k) end

-- lectura --------------------------------------------------------------------
local PROPIO, AJENO   -- según tu facción: cómo se ve cada objeto
A:Oir("ENTRAR", function()
	PROPIO, AJENO = {}, {}
	for h, al in pairs(A.Equivalencias) do
		if A.alianza then PROPIO[h] = al; AJENO[al] = h else PROPIO[al] = h; AJENO[h] = al end
	end
end)
function C:Mio(id) return PROPIO and PROPIO[id] or id end          -- el objeto equivalente de tu facción
function C:Otro(id) return AJENO and AJENO[id] end

local function Descifrar(texto)
	local lista = {}
	for clave, objetos, mejoras in texto:gmatch("(%w+)=([%d,]+)/?([^;]*)") do
		local r = { objetos = {}, mejoras = {} }
		for id in objetos:gmatch("%d+") do r.objetos[#r.objetos + 1] = C:Mio(tonumber(id)) end
		for m in mejoras:gmatch("[^,]+") do
			local tipo, id = m:match("^([ho])(%d+)$")
			r.mejoras[#r.mejoras + 1] = tipo and { tipo = tipo, id = tonumber(id) } or false
		end
		lista[clave] = r
	end
	return lista
end

local leidas = {}
--- Lista { [ranura] = { objetos = {ids}, mejoras = {{tipo,id}|false} } } o nil si esa combinación no existe
function C:Lista(clase, esp, fuente, fase)
	if not (clase and esp and fuente and fase) then return end
	if fuente == "mia" then
		local p = A.db.propias
		p = p[clase] and p[clase][esp] and p[clase][esp][fase]
		return p and next(p) and p or nil
	end
	local f = A.Listas[fuente]
	local texto = f and f[clase] and f[clase][esp] and f[clase][esp][fase]
	if not texto then return end
	if not leidas[texto] then leidas[texto] = Descifrar(texto) end
	return leidas[texto]
end
function C:Fases(clase, esp, fuente)
	local out = {}
	for _, f in ipairs(self.FASES) do
		if (fuente == "mia" and f[1] ~= "TOP") or (fuente ~= "mia" and self:Lista(clase, esp, fuente, f[1])) then out[#out + 1] = f[1] end
	end
	return out
end
function C:TieneFuente(clase, esp, fuente) return fuente == "mia" or #self:Fases(clase, esp, fuente) > 0 end

-- índice: objeto -> { números }, cada uno especialización * 1000 + fase * 10 + puesto (ocupa muy poco) ---------
local indice
local TODAS = {}
for _, clase in ipairs(C.CLASES) do for _, e in ipairs(C.ESPECS[clase]) do TODAS[#TODAS + 1] = { clase, e[1] } end end
function C:Indice()
	if indice then return indice end
	indice = {}
	local function Anotar(id, n)
		local t = indice[id]
		if not t then
			t = {}; indice[id] = t
			local otro = self:Otro(id)
			if otro then indice[otro] = t end
		end
		for _, x in ipairs(t) do if x == n then return end end
		t[#t + 1] = n
	end
	for ne, e in ipairs(TODAS) do
		for nf, fase in ipairs(self.FASES) do
			for _, f in ipairs(self.FUENTES) do
				local base = ne * 1000 + nf * 10
				if f[1] == "mia" then
					for _, r in pairs(self:Lista(e[1], e[2], "mia", fase[1]) or {}) do for i, id in ipairs(r.objetos) do Anotar(id, base + i) end end
				else
					local l = A.Listas[f[1]]
					l = l[e[1]] and l[e[1]][e[2]]
					for objetos in ((l and l[fase[1]]) or ""):gmatch("=([%d,]+)") do
						local i = 0
						for id in objetos:gmatch("%d+") do i = i + 1; Anotar(self:Mio(tonumber(id)), base + i) end
					end
				end
			end
		end
	end
	return indice
end
--- { { clase, esp, fase, puesto } }
function C:Usos(id)
	local out = {}
	for i, n in ipairs(self:Indice()[id] or {}) do
		local e = TODAS[math.floor(n / 1000)]
		out[i] = { clase = e[1], esp = e[2], fase = self.FASES[math.floor(n % 1000 / 10)][1], puesto = n % 10 }
	end
	return out
end

-- selección ------------------------------------------------------------------
-- C.sel es lo que se está mirando; si es de tu clase, se recuerda como tu elección (la usan avisos y descripciones)
C.sel = {}
function C:Ajustar(s)
	local esps = self.ESPECS[s.clase]
	local vale
	for _, e in ipairs(esps) do if e[1] == s.esp then vale = true end end
	if not vale then s.esp = esps[1][1] end
	if not s.fuente or not self:TieneFuente(s.clase, s.esp, s.fuente) then
		s.fuente = "wg"
		for _, f in ipairs(self.FUENTES) do if self:TieneFuente(s.clase, s.esp, f[1]) then s.fuente = f[1]; break end end
	end
	local fases, ok = self:Fases(s.clase, s.esp, s.fuente)
	for _, f in ipairs(fases) do if f == s.fase then ok = true end end
	if not ok then
		s.fase = fases[#fases]
		for _, f in ipairs(fases) do if f == "T10" then s.fase = f end end
	end
	return s
end
function C:RamaDe(unidad)
	local inspeccion = unidad ~= "player"
	local grupo = GetActiveTalentGroup and GetActiveTalentGroup(inspeccion) or 1
	local rama, mejor = nil, 0
	for i = 1, 3 do
		local _, _, puntos = GetTalentTabInfo(i, inspeccion, false, grupo)
		if puntos and puntos > mejor then rama, mejor = i, puntos end
	end
	return rama
end
function C:EspecDeRama(clase, rama)
	for _, e in ipairs(self.ESPECS[clase] or {}) do if e[3] == rama then return e[1] end end
end
--- Tu elección (la de tu personaje), aunque estés mirando otra clase
function C:Mia()
	local e = A.pj.eleccion
	e.clase = A.clase
	if not e.esp then
		local rama = self:RamaDe("player")
		if not rama then return self:Ajustar({ clase = A.clase }) end   -- talentos aún sin leer: provisional
		e.esp = self:EspecDeRama(A.clase, rama)
	end
	return self:Ajustar(e)
end
function C:Elegir(campo, valor)
	local s = self.sel
	if campo == "clase" and valor == A.clase then
		local m = self:Mia()
		s.clase, s.esp, s.fuente, s.fase = m.clase, m.esp, m.fuente, m.fase
	else
		s[campo] = valor
		self:Ajustar(s)
	end
	if s.clase == A.clase and not self.ajena then
		local e = A.pj.eleccion
		e.esp, e.fuente, e.fase = s.esp, s.fuente, s.fase
		A:Emitir("ELECCION")
	end
	A:Emitir("SELECCION")
end
function C:VolverAMi() self.ajena = nil; self:Elegir("clase", A.clase) end
function C:Actual() if not self.sel.clase then self:VolverAMi() end return self:Lista(self.sel.clase, self.sel.esp, self.sel.fuente, self.sel.fase) end

-- listas propias -------------------------------------------------------------
local function Sitio(s, crear)
	local t = A.db.propias
	for _, k in ipairs({ s.clase, s.esp, s.fase }) do
		if not t[k] then if not crear then return end; t[k] = {} end
		t = t[k]
	end
	return t
end
local function Cambiada() indice = nil; A:Emitir("LISTAS"); A:Emitir("SELECCION") end
--- Copia la lista que se está mirando a «Mi lista» (fase TOP -> T10) y pasa a ella
function C:Copiar(lista, s)
	local d = { clase = s.clase, esp = s.esp, fase = s.fase == "TOP" and "T10" or s.fase }
	local t = Sitio(d, true)
	if t == lista then return end
	wipe(t)
	for ranura, r in pairs(lista) do
		local n = { objetos = {}, mejoras = {} }
		for i, id in ipairs(r.objetos) do n.objetos[i] = id end
		for i, m in ipairs(r.mejoras) do n.mejoras[i] = m and { tipo = m.tipo, id = m.id } or false end
		t[ranura] = n
	end
	self.sel.clase, self.sel.esp, self.sel.fuente, self.sel.fase = d.clase, d.esp, "mia", d.fase
	indice = nil
	A:Emitir("LISTAS")
	self:Elegir("fuente", "mia")
end
function C:Editar(ranura, accion, puesto, id)
	local t = Sitio(self.sel, true)
	local r = t[ranura]
	if not r then r = { objetos = {}, mejoras = {} }; t[ranura] = r end
	local o = r.objetos
	if accion == "subir" and puesto > 1 then o[puesto], o[puesto - 1] = o[puesto - 1], o[puesto]
	elseif accion == "bajar" and puesto < #o then o[puesto], o[puesto + 1] = o[puesto + 1], o[puesto]
	elseif accion == "quitar" then table.remove(o, puesto)
	elseif accion == "poner" then
		for i = #o, 1, -1 do if o[i] == id then table.remove(o, i) end end
		table.insert(o, math.min(puesto or #o + 1, #o + 1), id)
		if #o > 8 then table.remove(o) end
	end
	if #o == 0 then t[ranura] = nil end
	Cambiada()
end
function C:BorrarMia() local t = Sitio(self.sel); if t then wipe(t); Cambiada() end end

-- texto para compartir: ABS2:clase:esp:fase:ranura=ids/mejoras;...
function C:Exportar(lista, s)
	local p = {}
	for _, ranura in ipairs(self.RANURAS) do
		local r = lista[ranura]
		if r then
			local m = {}
			for i, x in ipairs(r.mejoras) do m[i] = x and (x.tipo .. x.id) or "-" end
			p[#p + 1] = ranura .. "=" .. table.concat(r.objetos, ",") .. (#m > 0 and "/" .. table.concat(m, ",") or "")
		end
	end
	return ("ABS2:%s:%s:%s:%s"):format(s.clase, s.esp, s.fase, table.concat(p, ";"))
end
function C:Importar(texto)
	local clase, esp, fase, cuerpo = (texto or ""):gsub("%s", ""):match("^ABS2:(%u+):([%w_]+):(%w+):(.+)$")
	local existe
	for _, e in ipairs(self.ESPECS[clase or ""] or {}) do if e[1] == esp then existe = true end end
	local faseBuena
	for _, f in ipairs(self.FASES) do if f[1] == fase then faseBuena = true end end
	if not existe or not faseBuena then return false, "ese texto no es una lista de Arsenal BiS" end
	local lista, algo = Descifrar(cuerpo), nil
	for ranura in pairs(lista) do if self.RANURA[ranura] then algo = true else lista[ranura] = nil end end
	if not algo then return false, "la lista está vacía" end
	self.ajena = nil
	self:Copiar(lista, { clase = clase, esp = esp, fase = fase })
	return true
end
