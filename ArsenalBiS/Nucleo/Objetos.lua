--[[ Arsenal BiS - Nucleo/Objetos.lua
     Datos de los objetos (se piden al servidor poco a poco), qué tienes puesto, en las bolsas o en el banco,
     y revisión de encantamientos y gemas.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local O = {}
A.Objetos = O

-- pedir datos ----------------------------------------------------------------
local cola, pedido = {}, {}
local lector = CreateFrame("GameTooltip", "ArsenalBiSLector", nil, "GameTooltipTemplate")
local motor = CreateFrame("Frame")
motor:Hide()
local paso, revision = 0, 0
motor:SetScript("OnUpdate", function(self, dt)
	paso, revision = paso + dt, revision + dt
	if paso >= .06 and #cola > 0 then
		paso = 0
		local id = table.remove(cola, 1)
		if not GetItemInfo(id) then
			lector:SetOwner(UIParent, "ANCHOR_NONE")
			lector:SetHyperlink("item:" .. id)
			lector:Hide()
		end
		pedido[id] = GetTime()
	end
	if revision >= .3 then
		revision = 0
		local llego, quedan
		for id, cuando in pairs(pedido) do
			if cuando ~= true and GetItemInfo(id) then pedido[id] = nil; llego = true
			elseif cuando == true or GetTime() - cuando < 6 then quedan = true end   -- pasados 6 s se da por perdido
		end
		if llego then A:Luego(.1, function() A:Emitir("OBJETOS") end, "objetos") end
		if not quedan and #cola == 0 then self:Hide() end
	end
end)
--- nombre, enlace, calidad, nivel, tipo de ranura, textura
function O:Info(id)
	local nombre, enlace, calidad, nivel, _, _, _, _, ranura, textura = GetItemInfo(id)
	if not nombre then
		local p = pedido[id]
		if not p or (p ~= true and GetTime() - p > 60) then pedido[id] = true; cola[#cola + 1] = id; motor:Show() end
		return nil, nil, 1, nil, nil, GetItemIcon(id)
	end
	return nombre, enlace, calidad, nivel, ranura, textura
end
function O:Nombre(id, conColor)
	local n, _, q = self:Info(id)
	if not n then return "|cff8a93a3objeto " .. id .. "|r" end
	if conColor then local _, _, _, hex = GetItemQualityColor(q); return hex .. n .. "|r" end
	return n
end
function O.IdDe(enlace) return enlace and tonumber(tostring(enlace):match("item:(%d+)")) end

--- Nombre e icono de una mejora (encantamiento, gema o hechizo)
function O:Mejora(m)
	if m.tipo == "h" then
		local n, _, icono = GetSpellInfo(m.id)
		return n or ("hechizo " .. m.id), icono or "Interface\\Icons\\Trade_Engraving"
	end
	return self:Nombre(m.id), GetItemIcon(m.id) or "Interface\\Icons\\INV_Misc_QuestionMark"
end

-- qué tienes -----------------------------------------------------------------
O.puesto, O.bolsas = {}, {}      -- [id] = cuántos
local function Sumar(t, id) if id then t[id] = (t[id] or 0) + 1 end end
local function Mirar(t, desde, hasta)
	for bolsa = desde, hasta do
		for hueco = 1, GetContainerNumSlots(bolsa) or 0 do Sumar(t, O.IdDe(GetContainerItemLink(bolsa, hueco))) end
	end
end
local bancoAbierto
function O:Repasar()
	wipe(self.puesto); wipe(self.bolsas)
	for i = 1, 18 do if i ~= 4 then Sumar(self.puesto, O.IdDe(GetInventoryItemLink("player", i))) end end
	Mirar(self.bolsas, 0, 4)
	if bancoAbierto then
		wipe(A.pj.banco)
		Mirar(A.pj.banco, -1, -1)
		Mirar(A.pj.banco, 5, 11)
	end
	A:Emitir("INVENTARIO")
end
local function Pronto() A:Luego(.5, function() O:Repasar() end, "repasar") end
A:Evento("BAG_UPDATE", Pronto)
A:Evento("PLAYER_EQUIPMENT_CHANGED", Pronto)
A:Evento("UNIT_INVENTORY_CHANGED", function(u) if u == "player" then Pronto() end end)
A:Evento("PLAYER_ENTERING_WORLD", Pronto)
A:Evento("BANKFRAME_OPENED", function() bancoAbierto = true; Pronto() end)
A:Evento("PLAYERBANKSLOTS_CHANGED", Pronto)
A:Evento("BANKFRAME_CLOSED", function() bancoAbierto = nil end)

--- "puesto", "bolsas", "banco" o nil; y cuántos tienes en total
function O:Tengo(id)
	local p, b, k = self.puesto[id] or 0, self.bolsas[id] or 0, A.pj.banco[id] or 0
	return p > 0 and "puesto" or b > 0 and "bolsas" or k > 0 and "banco" or nil, p + b + k
end

-- revisión de lo puesto --------------------------------------------------------
local ENCANTABLE = { [1] = true, [3] = true, [5] = true, [7] = true, [8] = true, [9] = true, [10] = true, [15] = true, [16] = true }
local huecos = {}
--- Qué le falta a un objeto puesto: sin encantar (true) y huecos de gema vacíos (número)
function O:Falta(enlace, inv)
	if not enlace then return false, 0 end
	local id, encanto = enlace:match("item:(%d+):(%d+)")
	id = tonumber(id)
	if not id then return false, 0 end
	if not huecos[id] and GetItemInfo(id) then
		local n = 0
		for clave, v in pairs(GetItemStats((select(2, GetItemInfo(id)))) or {}) do if clave:find("^EMPTY_SOCKET") then n = n + v end end
		huecos[id] = n
	end
	local gemas = 0
	for i = 1, 4 do if GetItemGem(enlace, i) then gemas = gemas + 1 end end
	local ranura = select(9, GetItemInfo(id))
	local pide = ENCANTABLE[inv] or (inv == 17 and (ranura == "INVTYPE_SHIELD" or ranura == "INVTYPE_WEAPON"
		or ranura == "INVTYPE_WEAPONOFFHAND" or ranura == "INVTYPE_2HWEAPON"))
	return (pide and encanto == "0") and true or false, math.max(0, (huecos[id] or 0) - gemas)
end
