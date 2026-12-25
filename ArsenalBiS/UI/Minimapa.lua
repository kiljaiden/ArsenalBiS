--[[ Arsenal BiS - UI/Minimapa.lua
     Botón propio del minimapa: clic abre la ventana, clic derecho el plan; se arrastra alrededor.
     Creado por Don Arequipa - Líder de la Comunidad Wargames. ]]
local _, A = ...
local N = {}
A.Minimapa = N
local b
-- en minimapas cuadrados (lo dicen otros addons con GetMinimapShape) el botón sigue el borde recto
local function Punto(angulo)
	local a = math.rad(angulo)
	local x, y, r = math.cos(a), math.sin(a), Minimap:GetWidth() / 2 + 8
	if GetMinimapShape and GetMinimapShape() == "SQUARE" then
		local k = 1 / math.max(math.abs(x), math.abs(y))
		x, y = x * k, y * k
	end
	return x * r, y * r
end
local function Colocar() b:ClearAllPoints(); b:SetPoint("CENTER", Minimap, "CENTER", Punto(A.db.minimapa.angulo)) end
-- Muchos addons nacen en la misma esquina y se tapan: se busca el ángulo libre más cercano al de siempre.
-- punto(ángulo) da el sitio del botón respecto al centro del minimapa; ocupados = { { x, y }, ... }
local function Hueco(ocupados, punto, inicio, vale)
	local mejor, lejos = inicio, -1
	for paso = 0, 36 do
		for lado = 1, -1, -2 do
			local a = (inicio + paso * 5 * lado) % 360
			local x, y = punto(a)
			if vale(x, y) then
				local d = 1e9
				for _, o in ipairs(ocupados) do d = math.min(d, math.sqrt((o[1] - x) ^ 2 + (o[2] - y) ^ 2)) end
				if d >= 31 then return a end
				if d > lejos then mejor, lejos = a, d end
			end
		end
	end
	return mejor
end
local function BuscarHueco(b, punto, inicio)
	local e, mx, my = Minimap:GetEffectiveScale(), Minimap:GetCenter()
	if not mx then return inicio end
	local ocupados, borde = {}, Minimap:GetWidth() / 2 - 22
	for _, padre in ipairs({ Minimap, MinimapBackdrop or false, MinimapCluster or false }) do
		for _, f in ipairs(padre and { padre:GetChildren() } or {}) do
			local x, y = f:GetCenter()
			local n = f:GetName() or ""
			-- el correo y otros del juego aparecen y desaparecen: su sitio se respeta siempre
			if f ~= b and x and (f:IsShown() or n:find("^MiniMap")) then
				local k = f:GetEffectiveScale() / e
				local w = f:GetWidth() * k
				x, y = x * k - mx, y * k - my
				if w >= 14 and w <= 60 and math.max(math.abs(x), math.abs(y)) > borde * .7 and math.sqrt(x * x + y * y) > borde then ocupados[#ocupados + 1] = { x, y } end
			end
		end
	end
	local k = UIParent:GetEffectiveScale() / e
	local ancho, alto = UIParent:GetWidth() * k, UIParent:GetHeight() * k
	return Hueco(ocupados, punto, inicio, function(x, y) return mx + x > 16 and mx + x < ancho - 16 and my + y > 16 and my + y < alto - 16 end)
end
local function Arrastrar()
	local mx, my = Minimap:GetCenter()
	local x, y = GetCursorPosition()
	local e = Minimap:GetEffectiveScale()
	A.db.minimapa.angulo, A.db.minimapa.sitio = math.deg(math.atan2(y / e - my, x / e - mx)), true
	Colocar()
end
function N:Pintar()
	if not b then return end
	if A.db.minimapa.ver then Colocar(); b:Show() else b:Hide() end
end
A:Oir("ENTRAR", function()
	b = CreateFrame("Button", "ArsenalBiSMinimapa", Minimap)
	b:SetSize(32, 32); b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(8); b:RegisterForClicks("LeftButtonUp", "RightButtonUp"); b:RegisterForDrag("LeftButton")
	local f = b:CreateTexture(nil, "BACKGROUND"); f:SetTexture(A.MEDIA .. "Disco"); f:SetSize(28, 28); f:SetPoint("CENTER"); f:SetVertexColor(.05, .06, .08)
	local e = b:CreateTexture(nil, "ARTWORK"); e:SetTexture(A.MEDIA .. "Boton"); e:SetSize(23, 23); e:SetPoint("CENTER")
	local o = b:CreateTexture(nil, "OVERLAY"); o:SetTexture(A.MEDIA .. "Aro"); o:SetSize(31, 31); o:SetPoint("CENTER"); o:SetVertexColor(.55, .62, .72)
	b:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", Arrastrar) end)
	b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	b:SetScript("OnClick", function(_, boton) if boton == "RightButton" then A.UI:Abrir("plan") else A.UI:Alternar() end end)
	b:SetScript("OnEnter", function(self)
		o:SetVertexColor(.37, .82, .94)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("Arsenal BiS", 1, 1, 1)
		local m = A.Avance:Mio()
		if m.total > 0 then GameTooltip:AddLine(("%s, %s: %d %% · %d de %d BiS"):format((A.Catalogo:Espec(A.clase, m.sel.esp)), (A.Catalogo:NombreFase(m.sel.fase)), m.pct * 100 + .5, m.bis, m.total), 1, .83, .43) end
		GameTooltip:AddLine("Clic: abrir. Clic derecho: plan de botín.", .54, .58, .64)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() o:SetVertexColor(.55, .62, .72); GameTooltip:Hide() end)
	N:Pintar()
	-- una sola vez, cuando los demás addons ya han puesto los suyos; si lo arrastras, manda tu sitio
	A:Luego(6, function()
		local m = A.db.minimapa
		if m.sitio or not m.ver then return end
		m.angulo, m.sitio = BuscarHueco(b, Punto, m.angulo), true
		Colocar()
	end)
end)
