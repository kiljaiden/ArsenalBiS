--[[ Arsenal BiS - Nucleo/Avisos.lua
     Avisa cuando sale algo de tu lista (dados, cadáver o aviso de banda) y, al entrar en una instancia, cuántas
     cosas tuyas caen allí. Aviso propio arriba de la pantalla, con cola.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local N = { cola = {} }
A.Avisos = N
local C = A.Catalogo

local cartel
local function Crear()
	local K = A.Kit
	cartel = CreateFrame("Button", "ArsenalBiSAviso", UIParent)
	cartel:SetSize(350, 62); cartel:SetPoint("TOP", 0, -150); cartel:SetFrameStrata("HIGH"); cartel:Hide()
	K.Placa(cartel, { .06, .07, .09, .96 }, true)
	cartel.icono = K.Objeto(cartel, 42); cartel.icono:SetPoint("LEFT", 10, 0); cartel.icono:EnableMouse(false)
	cartel.arriba = K.Texto(cartel, 11, "tenue"); cartel.arriba:SetPoint("TOPLEFT", 62, -12); cartel.arriba:SetPoint("RIGHT", -12, 0); cartel.arriba:SetHeight(13)
	cartel.abajo = K.Texto(cartel, 14, "texto"); cartel.abajo:SetPoint("TOPLEFT", 62, -30); cartel.abajo:SetPoint("RIGHT", -12, 0); cartel.abajo:SetHeight(18)
	cartel:SetScript("OnClick", function(self) if self.alClic then self.alClic() end; self.vida = math.min(self.vida, .3) end)
	cartel:SetScript("OnEnter", function(self)
		if self.enlace then GameTooltip:SetOwner(self, "ANCHOR_BOTTOM"); GameTooltip:SetHyperlink(self.enlace:match("item:[%-%d:]+")); GameTooltip:Show() end
	end)
	cartel:SetScript("OnLeave", function() GameTooltip:Hide() end)
	cartel:SetScript("OnUpdate", function(self, dt)
		if not self:IsMouseOver() then self.vida = self.vida - dt end
		self:SetAlpha(math.max(0, math.min(1, self.vida / .3)))
		if self.vida <= 0 then self:Hide(); N:Siguiente() end
	end)
	A.Letra:Add(cartel)
end
function N:Siguiente()
	local x = table.remove(self.cola, 1)
	if not x then return end
	if not cartel then Crear() end
	cartel.vida, cartel.enlace, cartel.alClic = 7, x.enlace, x.alClic
	cartel.icono:Poner(x.id, x.icono)
	cartel.arriba:SetText(x.arriba); cartel.abajo:SetText(x.abajo)
	cartel:SetAlpha(1); cartel:Show()
	if A.db.avisos.sonido then PlaySound("igQuestListComplete") end
end
function N:Mostrar(x)
	if #self.cola > 5 then return end
	self.cola[#self.cola + 1] = x
	if not (cartel and cartel:IsShown()) then self:Siguiente() end
end

local visto = {}
local function Revisar(enlace, donde)
	local id = A.Objetos.IdDe(enlace)
	if not id or not A.clase or (visto[id] and GetTime() - visto[id] < 90) then return end
	local deseo = A.pj.deseos[C:Mio(id)]
	local ranura, puesto, mejora = A.Avance:ParaMi(id)
	if not deseo and not ranura then return end
	if not deseo and A.db.avisos.soloMejora and not mejora then return end
	visto[id] = GetTime()
	local que = deseo and "Lo tienes en deseos" or (puesto == 1 and "BiS" or puesto .. ".º de tu lista") .. " · " .. C.RANURA[ranura]
	N:Mostrar({ id = id, enlace = enlace, arriba = donde .. " · " .. que, abajo = A.Objetos:Nombre(id, true) })
end
A:Evento("START_LOOT_ROLL", function(dado) if A.db.avisos.dado then Revisar(GetLootRollItemLink(dado), "A dados") end end)
A:Evento("LOOT_OPENED", function()
	if not A.db.avisos.botin then return end
	for i = 1, GetNumLootItems() do Revisar(GetLootSlotLink(i), "En el botín") end
end)
A:Evento("CHAT_MSG_RAID_WARNING", function(texto)
	if A.db.avisos.banda then for enlace in (texto or ""):gmatch("|c%x+|Hitem:.-|h.-|h|r") do Revisar(enlace, "Aviso de banda") end end
end)

local ultima
A:Evento("PLAYER_ENTERING_WORLD", function()
	A:Luego(6, function()
		local nombre, tipo = GetInstanceInfo()
		if tipo ~= "raid" and tipo ~= "party" then ultima = nil return end
		if ultima == nombre or not A.db.avisos.entrar then return end
		ultima = nombre
		local s, n = C:Mia(), 0
		for _, f in ipairs(A.Avance:Falta(C:Lista(s.clase, s.esp, s.fuente, s.fase))) do
			for _, o in ipairs(A.Procedencia:De(f.id)) do if o.sitio == nombre then n = n + 1; break end end
		end
		if n > 0 then
			N:Mostrar({ icono = "Interface\\Icons\\INV_Misc_Map_01", arriba = nombre, abajo = n == 1 and "Aquí cae 1 objeto que te falta" or ("Aquí caen %d objetos que te faltan"):format(n),
				alClic = function() A.UI:Abrir("plan") end })
		end
	end, "instancia")
end)
