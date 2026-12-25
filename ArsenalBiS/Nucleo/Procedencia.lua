--[[ Arsenal BiS - Nucleo/Procedencia.lua
     De dónde sale cada objeto. Pregunta a Pathwatch Boss Loot si está (jefe, dificultad y probabilidad);
     lo que él no sabe sale de Datos/Origen.lua.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local P = {}
A.Procedencia = P

local SITIO = {   -- nombre, detalle, orden (mayor = antes)
	["Ruby Sanctum (25) (Heroic)"] = { "El Sagrario Rubí", "25 heroico", 99 }, ["Ruby Sanctum (10) (Heroic)"] = { "El Sagrario Rubí", "10 heroico", 98 },
	["Ruby Sanctum (25)"] = { "El Sagrario Rubí", "25 normal", 97 }, ["Ruby Sanctum (10)"] = { "El Sagrario Rubí", "10 normal", 96 },
	["ICC (25) Heroic"] = { "Ciudadela de la Corona de Hielo", "25 heroico", 95 }, ["ICC (25)"] = { "Ciudadela de la Corona de Hielo", "25 normal", 94 },
	["ICC (10) Heroic"] = { "Ciudadela de la Corona de Hielo", "10 heroico", 93 }, ["ICC (10)"] = { "Ciudadela de la Corona de Hielo", "10 normal", 92 },
	["Trial of the Crusader (25) (Heroic)"] = { "Prueba del Cruzado", "25 heroico", 89 }, ["Trial of the Crusader (25)"] = { "Prueba del Cruzado", "25 normal", 88 },
	["Trial of the Crusader (10) (Heroic)"] = { "Prueba del Cruzado", "10 heroico", 87 }, ["Trial of the Crusader (10)"] = { "Prueba del Cruzado", "10 normal", 86 },
	["Onyxia's Lair (25)"] = { "Guarida de Onyxia", "25 jugadores", 85 }, ["Onyxia's Lair (10)"] = { "Guarida de Onyxia", "10 jugadores", 84 },
	["Halls of Reflection (Heroic)"] = { "Cámaras de Reflexión", "heroico", 50 }, ["Pit of Saron (Heroic)"] = { "Foso de Saron", "heroico", 49 },
	["Trial of the Champion (Heroic)"] = { "Prueba del Campeón", "heroico", 48 }, ["Trial of the Champion"] = { "Prueba del Campeón", "normal", 47 },
	["Heroic Mode Tokens"] = { "Emblemas", "vendedores de emblemas", 40 }, ["Tier 7 Tokens (25)"] = { "Conjuntos T7", "ficha de 25", 39 },
	["Tier 7 Tokens (10)"] = { "Conjuntos T7", "ficha de 10", 38 }, ["Tier 6 Tokens"] = { "Conjuntos T6", "ficha", 20 },
	["Arena Season 7"] = { "Arenas", "temporada 7", 31 }, ["Arena Season 6"] = { "Arenas", "temporada 6", 30 },
	["Arena Season 5"] = { "Arenas", "temporada 5", 29 }, ["Level 80 Honor PVP"] = { "Honor", "nivel 80", 28 },
}
local QUIEN = {
	["Blood Princes"] = "Príncipes de Sangre", ["Blood-Queen Lana'thel"] = "Reina de Sangre Lana'thel", ["Deathbringer Saurfang"] = "Libramorte Colmillosauro",
	["Festergut"] = "Panzachancro", ["Rotface"] = "Carapútrea", ["Professor Putricide"] = "Profesor Putricidio", ["Icecrown Gunship Battle"] = "Batalla de naves de guerra",
	["Lady Deathwhisper"] = "Lady Susurramuerte", ["Lord Marrowgar"] = "Lord Tuétano", ["The Lich King"] = "El Rey Exánime", ["Valithria Dreamwalker"] = "Valithria Caminasueños",
	["Trash Mobs"] = "Bichos de la zona", ["Faction Champions"] = "Campeones de facción", ["The Beasts of Northrend"] = "Bestias de Rasganorte",
	["The Twin Val'kyr"] = "Gemelas Val'kyr", ["Tribute Run"] = "Cofre del tributo", ["The Black Knight"] = "El Caballero Negro", ["Eadric the Pure"] = "Eadric el Puro",
	["Argent Confessor Paletress"] = "Confesora Argenta Cabelloclaro", ["Emblems of Heroism"] = "Emblemas de heroísmo", ["Emblems of Valor"] = "Emblemas de valor",
	["The Four Horsemen"] = "Los Cuatro Jinetes", ["Wintergrasp"] = "Conquista del Invierno", ["Grizzly Hills"] = "Colinas Pardas", ["Weapons"] = "Armas",
	["Druid Set"] = "Conjunto de druida", ["Paladin Set"] = "Conjunto de paladín", ["Priest Set"] = "Conjunto de sacerdote", ["Shaman Set"] = "Conjunto de chamán",
	["Warlock Set"] = "Conjunto de brujo", ["Non Set Accessories"] = "Accesorios", ["Non Set Cloth"] = "Tela", ["Non Set Leather"] = "Cuero", ["Non Set Plate"] = "Placas",
	["Accessories (Shattrath City)"] = "Accesorios (Shattrath)", ["Relics (Shattrath City)"] = "Reliquias (Shattrath)",
	["Deadly Gladiator's Weapons"] = "Armas de gladiador mortal", ["Savage Gladiator's Weapons"] = "Armas de gladiador salvaje",
}

local base
local function Base()
	if base then return base end
	base = {}
	for _, l in ipairs(A.OrigenBase) do
		local s = SITIO[l[1]] or { l[1], "", 10 }
		local dato = { sitio = s[1], detalle = s[2], orden = s[3], quien = QUIEN[l[2]] or l[2] }
		for id in l[3]:gmatch("%d+") do
			id = tonumber(id)
			base[id] = base[id] or {}
			table.insert(base[id], dato)
		end
	end
	return base
end

local intentado
local function Pathwatch()
	local B = PathwatchBossLoot
	if type(B) ~= "table" or type(B.byItem) ~= "table" then return end
	if not B.loaded and not intentado and B.Load and B.db and not InCombatLockdown() then intentado = true; pcall(B.Load, B) end
	return B.loaded and B or nil
end
function P:HayPathwatch() return Pathwatch() ~= nil end

local nombresDif = {}
local function Dificultad(B, inst, d)
	local t = nombresDif[inst]
	if not t then
		t = {}
		for _, x in ipairs(B:DiffNames(inst)) do t[x[1]] = x[2] end
		nombresDif[inst] = t
	end
	return t[d] or ""
end

local memoria = {}
--- { { sitio, detalle, quien, prob, orden } } de mejor a peor; tabla vacía si no se sabe
function P:De(id)
	if memoria[id] then return memoria[id] end
	local out, B = {}, Pathwatch()
	if B then
		for _, x in ipairs(B.byItem[id] or B.byItem[A.Catalogo:Otro(id) or 0] or {}) do
			local i = x.boss.inst
			local niv = type(i.niveles) == "table" and tonumber(i.niveles[1]) or 0
			out[#out + 1] = { sitio = i.nombreTxt, detalle = Dificultad(B, i, x.diff), quien = x.boss.nombreTxt, prob = x.chance, inst = i,
				orden = (i.tipo == "banda" and 60 or 0) + niv / 10 + (tonumber(x.diff) or 0) }
		end
	end
	if #out == 0 then
		local b = Base()
		for _, x in ipairs(b[id] or b[A.Catalogo:Otro(id) or 0] or {}) do out[#out + 1] = x end
	end
	table.sort(out, function(a, b) return a.orden > b.orden end)
	if B then memoria[id] = out end    -- sin Pathwatch cargado aún no se guarda: puede llegar después
	return out
end
function P:Texto(id)
	local x = self:De(id)[1]
	if not x then return end
	local t = x.quien .. " · " .. x.sitio
	if x.detalle ~= "" then t = t .. " (" .. x.detalle .. ")" end
	if x.prob and x.prob > 0 and x.prob < 100 then t = t .. (" · %.0f %%"):format(math.max(1, x.prob)) end
	return t
end
