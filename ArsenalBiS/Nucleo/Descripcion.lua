--[[ Arsenal BiS - Nucleo/Descripcion.lua
     Líneas en la descripción de los objetos: para quién son, en qué puesto y fase, y si a ti te sirven.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local D = {}
A.Descripcion = D
local C = A.Catalogo

function D.Puesto(p) return p == 1 and "|cffffd36eBiS|r" or ("|cffb8c2d0" .. p .. ".º|r") end

--- Resumen por especialización: { { clase, esp, puesto, fases = "T9, T10" } }, lo tuyo primero
local resumen = {}
A:Oir("LISTAS", function() wipe(resumen) end)
A:Oir("ELECCION", function() wipe(resumen) end)
function D:Resumen(id)
	if resumen[id] then return resumen[id] end
	local por, out = {}, {}
	for _, u in ipairs(C:Usos(id)) do
		local k = u.clase .. u.esp
		local x = por[k]
		if not x then x = { clase = u.clase, esp = u.esp, puesto = 99, en = {} }; por[k] = x; out[#out + 1] = x end
		if u.puesto < x.puesto then x.puesto = u.puesto; wipe(x.en) end
		if u.puesto == x.puesto then x.en[u.fase] = true end
	end
	local miEsp = A.pj.eleccion.esp
	for _, x in ipairs(out) do
		local f = {}
		for _, fase in ipairs(C.FASES) do if x.en[fase[1]] then f[#f + 1] = fase[2] end end
		x.fases = table.concat(f, ", ")
		x.peso = x.puesto + (x.clase == A.clase and (x.esp == miEsp and -200 or -100) or 0)
	end
	table.sort(out, function(a, b) if a.peso ~= b.peso then return a.peso < b.peso end return a.clase .. a.esp < b.clase .. b.esp end)
	resumen[id] = out
	return out
end

local function Escribir(t)
	local op = A.db and A.db.descripcion
	if t.arsenalListo or not op or not op.activa or not A.clase then return end
	if op.conMayus and not IsShiftKeyDown() then return end
	local _, enlace = t:GetItem()
	local id = A.Objetos.IdDe(enlace)
	if not id then return end
	local usos = D:Resumen(id)
	local deseo = A.pj.deseos[C:Mio(id)]
	if #usos == 0 and not deseo then return end
	t.arsenalListo = true
	local escrito, n = 0, 0
	local tope = IsShiftKeyDown() and 40 or op.lineas
	for _, x in ipairs(usos) do
		if not op.soloMiClase or x.clase == A.clase then
			n = n + 1
			if n <= tope then
				if escrito == 0 then t:AddLine(" "); t:AddLine("Arsenal BiS", .37, .82, .94) end
				escrito = escrito + 1
				local nombre, icono = C:Espec(x.clase, x.esp)
				t:AddDoubleLine(("|T%s:14:14:0:0:64:64:5:59:5:59|t %s%s|r"):format(icono, C:Hex(x.clase), nombre), D.Puesto(x.puesto) .. "  |cff8a93a3" .. x.fases .. "|r")
			end
		end
	end
	if escrito == 0 and not deseo then return end
	if n > tope then t:AddLine(("y %d más (Mayús para verlas)"):format(n - tope), .54, .58, .64) end
	local ranura, puesto, mejora = A.Avance:ParaMi(id)
	if mejora then t:AddLine(("Mejora para ti: %d.º de tu lista en %s"):format(puesto, C.RANURA[ranura]:lower()), .45, .95, .55)
	elseif ranura then
		local donde = A.Objetos:Tengo(C:Mio(id))
		if donde then t:AddLine(donde == "puesto" and "Ya lo llevas puesto" or donde == "bolsas" and "Lo tienes en las bolsas" or "Lo tienes en el banco", .54, .58, .64) end
	end
	if deseo then t:AddLine("Está en tu lista de deseos", 1, .83, .43) end
	-- Pathwatch Boss Loot ya escribe su «Cae de»: no se repite
	local pw = PathwatchBossLoot
	if op.origen and not (pw and pw.db and pw.db.tooltip) then
		local o = A.Procedencia:Texto(C:Mio(id))
		if o then t:AddLine(o, .72, .76, .82, true) end
	end
	t:Show()
end
A:Oir("CARGADO", function()
	for _, t in ipairs({ GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2 }) do
		t:HookScript("OnTooltipSetItem", Escribir)
		t:HookScript("OnTooltipCleared", function(self) self.arsenalListo = nil end)
	end
end)
