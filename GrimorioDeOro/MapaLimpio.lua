-- El mapa abierto desde el libro empieza limpio: se apagan los íconos del juego y de los demás add-ons, y un ojo los trae de vuelta.
-- Solo se los hace transparentes y al cerrar cada uno recupera lo suyo: nunca se esconden, ni se tocan sus opciones.
local _, G = ...
local M = { limpio = false }
G.Limpio = M

local mios, apagados = {}, {} -- los marcos del libro; lo que está apagado, con la transparencia que tenía
function M.Mio(f) mios[f] = true return f end
-- lo que es parte del mapa y no un ícono: el dibujo, lo descubierto, vos, tu grupo, tu cuerpo y el punto que seguís
local QUEDA = { "Exploration", "FogOfWar", "MapHighlight", "GroupMembers", "Vehicle", "Corpse", "DeathRelease", "Waypoint", "Flag" }
local function esDelMapa(plantilla)
	for _, q in ipairs(QUEDA) do if plantilla:find(q, 1, true) then return true end end
	return false
end
local function apagar(f)
	local a = f:GetAlpha()
	if a > 0 then -- también si su dueño lo volvió a prender
		apagados[f] = a
		f:SetAlpha(0)
	end
end
local function repasar()
	local lienzo = WorldMapFrame:GetCanvas()
	for _, f in ipairs({ lienzo:GetChildren() }) do
		if not mios[f] and not (f.IsForbidden and f:IsForbidden()) then
			local p = f.pinTemplate
			-- sin plantilla: los botones que otros cuelgan del mapa. Las capas del dibujo no responden al ratón.
			if type(p) == "string" and not esDelMapa(p) or not p and (f:IsObjectType("Button") or f:IsMouseEnabled()) then apagar(f) end
		end
	end
	-- OpenMap tiene los suyos en un marco aparte, sobre la vista: el primero de adentro lleva tu flecha
	if OpenMapAPI and WorldMapFrame.ScrollContainer then
		for _, f in ipairs({ WorldMapFrame.ScrollContainer:GetChildren() }) do
			if f ~= lienzo and not mios[f] and not f:GetName() and f.DoesClipChildren and f:DoesClipChildren() then
				for k, g in ipairs({ f:GetChildren() }) do if k > 1 then apagar(g) end end
			end
		end
	end
end
-- Un ícono transparente sigue respondiendo al ratón: este marco lo tapa. Solo se queda con el pasar por encima; los clics y la rueda siguen de largo.
local escudo
local function cubrir(si)
	local s = WorldMapFrame.ScrollContainer
	if not escudo then
		if not (si and s and s.SetMouseMotionEnabled and s.SetMouseClickEnabled) then return end
		escudo = M.Mio(CreateFrame("Frame", nil, s))
		escudo:SetAllPoints()
		escudo:SetFrameLevel(math.min(10000, s:GetFrameLevel() + 10000))
		escudo:SetMouseClickEnabled(false)
		escudo:SetMouseMotionEnabled(true)
	end
	escudo:SetShown(si)
end
local reloj, va = CreateFrame("Frame"), 0
reloj:Hide()
reloj:SetScript("OnUpdate", function(_, dt) -- los demás add-ons siguen poniendo íconos mientras el mapa se mueve
	va = va + dt
	if va < 0.15 then return end
	va = 0
	repasar()
end)
function M.Poner(si)
	si = si and true or false
	if si then repasar() end
	if si == M.limpio then return end
	M.limpio = si
	cubrir(si)
	reloj:SetShown(si)
	if si then return end
	for f, a in pairs(apagados) do if f:GetAlpha() == 0 then f:SetAlpha(a) end end
	wipe(apagados)
end
