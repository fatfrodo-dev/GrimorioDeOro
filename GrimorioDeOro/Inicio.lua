-- Arranque: datos guardados, avisos del juego, botón del minimapa y comandos.
local NOMBRE, G = ...

local f = CreateFrame("Frame")
local bancoAbierto = false
local function decir(t) print("|cffffd100Grimorio del Aventurero:|r " .. G.T(t)) end
G.Decir = decir

local function leerBanco()
	if bancoAbierto and G.Juego.LeerBanco() then G.Pedir() end
end

local AVISOS = {
	BAG_UPDATE_DELAYED = function()
		leerBanco()
		G.Pedir()
	end,
	PLAYERBANKSLOTS_CHANGED = leerBanco,
	BANKFRAME_OPENED = function()
		bancoAbierto = true
		leerBanco()
		C_Timer.After(0.5, leerBanco)
	end,
	BANKFRAME_CLOSED = function() bancoAbierto = false end,
	TRADE_SKILL_LIST_UPDATE = function() if G.Juego.AnotarRecetas() then G.Pedir() end end,
	SKILL_LINES_CHANGED = function() G.Pedir() end,
	NEW_RECIPE_LEARNED = function() G.Pedir() end,
	PLAYER_LEVEL_UP = function() G.Pedir() end,
	-- los talentos cambian qué equipo conviene; las misiones, qué hay que guardar
	TRAIT_CONFIG_UPDATED = function() G.Pedir() end,
	PLAYER_TALENT_UPDATE = function() G.Pedir() end,
	QUEST_ACCEPTED = function() G.Pedir() end,
	QUEST_REMOVED = function() G.Pedir() end,
	QUEST_TURNED_IN = function() G.Pedir() end,
	PLAYER_EQUIPMENT_CHANGED = function() G.Pedir() end,
	PLAYER_MONEY = function() G.Pedir() end,
	ZONE_CHANGED_NEW_AREA = function()
		G.Juego.PisaCiudad()
		G.Pedir()
	end,
	ITEM_DATA_LOAD_RESULT = function(id, bien) if G.Juego.Llego(id, bien) then G.Pedir() end end,
	PLAYER_REGEN_ENABLED = function() if G.sucio then G.Pedir() end end,
	PLAYER_ENTERING_WORLD = function()
		C_Timer.After(3, G.Juego.PisaCiudad)
		G.Faccion(UnitFactionGroup("player") == "Horde")
		G.Especialidades()
		G.Diario.Empezar()
		G.Juego.BancoDeBagnon()
		G.PrepararMapa()
		G.Marcas.Empezar()
		if not G.Pasos.puesto then
			G.Pasos.puesto = true
			G.Pasos.Conectar()
		end
		-- enseguida con lo que ya se sabe, y otra vez cuando el juego terminó de cargar los objetos
		G.Pedir(1)
		C_Timer.After(8, function()
			if not G.Ventas.tsm then pcall(G.Ventas.DeTSM) end
			C_Timer.After(5, function() G.Ventas.probado = true end) -- desde acá, si no hay datos de TSM es que faltan
			G.Pedir()
		end)
		if G.Autoprueba then C_Timer.After(3, G.Autoprueba.Confirmar) end
	end,
}

-- ---- botón del minimapa
local function botonMinimapa()
	local b = CreateFrame("Button", "GrimorioDeOroMinimapa", Minimap)
	b:SetSize(31, 31)
	b:SetFrameStrata("MEDIUM")
	b:SetFrameLevel(8)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:RegisterForDrag("LeftButton")
	b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	local i = b:CreateTexture(nil, "ARTWORK")
	i:SetSize(19, 19)
	i:SetPoint("CENTER", 0, 1)
	i:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
	i:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	local borde = b:CreateTexture(nil, "OVERLAY")
	borde:SetSize(53, 53)
	borde:SetPoint("TOPLEFT")
	borde:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	local function ubicar()
		local a, r = math.rad(G.DB.angulo), Minimap:GetWidth() / 2 + 6
		b:ClearAllPoints()
		b:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
	end
	local function arrastrar()
		local mx, my = Minimap:GetCenter()
		local x, y = GetCursorPosition()
		local e = Minimap:GetEffectiveScale()
		G.DB.angulo = math.deg(math.atan2(y / e - my, x / e - mx))
		ubicar()
	end
	b:SetScript("OnDragStart", function() b:SetScript("OnUpdate", arrastrar) end)
	b:SetScript("OnDragStop", function() b:SetScript("OnUpdate", nil) end)
	b:SetScript("OnClick", function() G.Libro.Alternar() end)
	b:SetScript("OnEnter", function()
		GameTooltip:SetOwner(b, "ANCHOR_LEFT")
		G.CT("Grimorio del Aventurero")
		G.CL("Clic para abrir el libro. Arrastrá para moverlo.", 1, 1, 1, true)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	ubicar()
	b:SetShown(not G.DB.sinMinimapa)
	return b
end

-- ---- /grimorio prueba: dice en el chat qué pudo leer y qué no
local function prueba()
	local function r(si, t) decir((si and "|cff4fd45aBien|r  " or "|cffff5a4aFalta|r  ") .. t) end
	decir("versión " .. (C_AddOns.GetAddOnMetadata(NOMBRE, "Version") or "?") .. ", juego " .. (GetBuildInfo()))
	if G.falla then r(false, "Falló una página: " .. G.falla) end
	r(G.error == nil, G.error and "Error en las cuentas: " .. G.error or "Cuentas sin errores.")
	local R = G.R
	if not R then return r(false, "Todavía estoy leyendo tus datos. Probá de nuevo en unos segundos.") end
	local n, bolsas = 0, 0
	for _ in pairs(R.precios) do n = n + 1 end
	for _, o in ipairs(R.items) do if o.bolsas > 0 then bolsas = bolsas + 1 end end
	r(G.Juego.HayAuctionator(), G.Juego.HayAuctionator() and "Auctionator encontrado." or "No encuentro Auctionator.")
	r(n > 0, n > 0 and n .. " precios, del escaneo de hace " .. R.dias .. " días." or "Sin precios: escaneá la subasta.")
	r(bolsas > 0, bolsas .. " objetos distintos en las bolsas.")
	r(G.PJ.banco ~= nil, G.PJ.banco and "Banco visto el " .. date("%d/%m %H:%M", G.PJ.banco.hora) .. "." or "Banco sin ver: abrilo una vez.")
	r(G.Juego.bancoVivo, G.Juego.bancoVivo and "El banco se lee a distancia, sin abrirlo." or "El banco no se lee a distancia: uso lo último que vi.")
	r(#R.profs > 0, #R.profs .. " profesiones.")
	r(R.P.cuantas > 0, R.P.cuantas .. " recetas conocidas; " .. R.P.solas .. " las reconocí sin abrir ninguna ventana.")
	local falta = G.Juego.Falta().prof
	if falta[1] then r(false, "No reconozco tus recetas de " .. table.concat(falta, ", ") .. ": abrí su ventana una vez.") end
end

local function comando(t)
	t = strtrim(t or ""):lower()
	if t == "prueba" then prueba()
	elseif t == "minimapa" then
		G.DB.sinMinimapa = not G.DB.sinMinimapa
		G.minimapa:SetShown(not G.DB.sinMinimapa)
		decir(G.DB.sinMinimapa and "Oculté el botón del minimapa." or "Volví a mostrar el botón del minimapa.")
	elseif t == "tooltip" then
		G.DB.sinConsejo = not G.DB.sinConsejo or nil
		decir(not G.DB.sinConsejo and "Ahora agrego un consejo a la descripción de los objetos." or "Quité el consejo de la descripción de los objetos.")
	elseif t == "centrar" then
		G.Libro.Abrir()
		G.Libro.Escala(G.Libro.BASE)
		G.Libro.Centrar()
	elseif t == "tutorial" then G.Tutorial.Empezar()
	elseif t == "reporte" then G.Reporte.Abrir()
	elseif t:match("^autoprueba") and G.Autoprueba then G.Autoprueba.Empezar(t:match("corta") ~= nil)
	elseif t == "mazmorras" then G.Mazmorras.Probar()
	elseif t == "autor" then -- para quien mantiene el libro: queda en la cuenta, apagado de fábrica
		G.DB.autor = not G.DB.autor or nil
		decir(G.DB.autor and "Modo autor prendido: en Inicio te aviso cuando el juego cambie de versión." or "Modo autor apagado.")
		G.Libro.Refrescar(true)
	elseif t == "opciones" then G.Libro.Abrir("Opciones")
	elseif t == "" then G.Libro.Alternar()
	else decir("/grimorio (o /gri) abre el libro. También: /grimorio opciones, tutorial, centrar, minimapa, tooltip o reporte.") end
end

function GrimorioDeOro_Abrir() G.Libro.Alternar() end

-- si el archivo guardado quedó dañado, se descarta solo la parte rota y el libro abre igual
local function sanar(T, tablas, numeros)
	for k in tablas:gmatch("%a+") do if T[k] ~= nil and type(T[k]) ~= "table" then T[k] = nil end end
	for k in numeros:gmatch("%a+") do if T[k] ~= nil and (type(T[k]) ~= "number" or T[k] ~= T[k]) then T[k] = nil end end
end

f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, evento, a)
	if evento ~= "ADDON_LOADED" then return AVISOS[evento](a) end
	if a ~= NOMBRE then return end
	f:UnregisterEvent("ADDON_LOADED")
	if type(GrimorioDeOroDB) ~= "table" then GrimorioDeOroDB = {} end
	if type(GrimorioDeOroPJ) ~= "table" then GrimorioDeOroPJ = {} end
	G.DB, G.PJ = GrimorioDeOroDB, GrimorioDeOroPJ
	G.DB.tsmVisto = nil -- el cartel de TSM al abrir ya no existe
	sanar(G.DB, "aviso ajustes autoprueba bloqueos deposito diario fallas lugar vigia", "angulo escaneo escala")
	if type(G.DB.atajo) ~= "string" then G.DB.atajo = nil end
	for k, v in pairs(G.DB.deposito or {}) do if type(k) ~= "number" or type(v) ~= "number" then G.DB.deposito[k] = nil end end
	sanar(G.PJ, "banco diario entrenador fuente hasta mazmorra metaReceta modo nunca ocultos ofertas pocas publicado puntos recetas sigo usadas ventas marcas guia", "orden")
	if type(G.PJ.meta) ~= "string" then G.PJ.meta = nil end -- la de Lo que viene: la clave de lo elegido
	G.PJ.vencidos = nil -- la 0.11 anotaba a quién venciste; ya no se usa
	if G.PJ.banco and type(G.PJ.banco.items) ~= "table" then G.PJ.banco = nil end
	if G.PJ.diario and type(G.PJ.diario.dias) ~= "table" then G.PJ.diario = nil end
	if G.PJ.banco then
		local L = G.PJ.banco.items
		for k = #L, 1, -1 do if type(L[k]) ~= "table" or type(L[k].id) ~= "number" or type(L[k].q) ~= "number" then table.remove(L, k) end end
	end
	if G.PJ.diario then
		for f, d in pairs(G.PJ.diario.dias) do
			if type(d) ~= "table" or not tostring(f):match("^%d%d%d%d%-%d%d%-%d%d$") then G.PJ.diario.dias[f] = nil
			else
				d.n, d.h = type(d.n) == "table" and d.n or nil, type(d.h) == "table" and d.h or nil
				for _, x in ipairs({ d.n or {}, type(d.e) == "table" and d.e or {}, type(d.s) == "table" and d.s or {} }) do for k, v in pairs(x) do if type(k) ~= "string" or type(v) ~= "number" then x[k] = nil end end end
				for k, v in pairs(d.h or {}) do if type(k) ~= "number" or type(v) ~= "table" or type(v[1]) ~= "number" or type(v[2]) ~= "number" then d.h[k] = nil end end
				d.ini, d.fin = type(d.ini) == "number" and d.ini or 0, type(d.fin) == "number" and d.fin or 0
				d.e, d.s, d.m = type(d.e) == "table" and d.e or {}, type(d.s) == "table" and d.s or {}, type(d.m) == "table" and d.m or {}
				for k = #d.m, 1, -1 do
					local m = d.m[k]
					if type(m) ~= "table" or type(m[1]) ~= "number" or type(m[2]) ~= "string" or type(m[3]) ~= "number" then table.remove(d.m, k)
					else
						if type(m[4]) ~= "string" then m[4] = "" end
						sanar(m, "", "q i v")
					end
				end
				G.Dia.Sanar(d)
				if d.v ~= nil and type(d.v) ~= "table" then d.v = nil end
				for k, v in pairs(d.v or {}) do if type(v) ~= "table" or type(v[1]) ~= "number" or type(v[2]) ~= "string" or type(v[3]) ~= "string" then d.v[k] = { 0, "", "" } end end
			end
		end
	end
	G.Ventas.SanarOfertas()
	G.Ventas.Sanar()
	G.Marcas.Sanar()
	for n, v in pairs(G.PJ.puntos or {}) do if type(v) ~= "number" then G.PJ.puntos[n] = nil end end
	for n, v in pairs(G.PJ.sigo or {}) do if type(v) ~= "table" or type(v.hasta) ~= "number" or type(v.modo) ~= "string" or v.pasos ~= nil and type(v.pasos) ~= "table" or v.aviso ~= nil and type(v.aviso) ~= "number" then G.PJ.sigo[n] = nil end end
	for n, v in pairs(G.PJ.hasta or {}) do if type(v) ~= "number" then G.PJ.hasta[n] = nil end end
	if G.PJ.soloPagable then G.PJ.filtro = 2 end -- así se llamaba antes de la 1.3.2
	G.PJ.soloPagable = nil
	if G.PJ.filtro == 4 then G.PJ.despues = true end -- hasta la 0.8.1, "Más adelante" era un filtro más
	if G.PJ.filtro ~= 2 and G.PJ.filtro ~= 3 then G.PJ.filtro = nil end
	if G.PJ.entrenador and type(G.PJ.entrenador.L) ~= "table" then G.PJ.entrenador = nil end
	G.DB.angulo, G.DB.ajustes = G.DB.angulo or 200, G.DB.ajustes or {}
	local deFabrica = {}
	for k, v in pairs(G.AJUSTES) do deFabrica[k] = v end
	function G.Reglas()
		wipe(G.DB.ajustes)
		for k, v in pairs(deFabrica) do if k ~= "salgo" then G.AJUSTES[k] = v end end
		G.Ya()
	end
	for k, v in pairs(G.DB.ajustes) do if type(v) == type(G.AJUSTES[k]) and v == v then G.AJUSTES[k] = v end end
	G.PJ.hasta, G.PJ.fuente, G.PJ.modo, G.PJ.sigo = G.PJ.hasta or {}, G.PJ.fuente or {}, G.PJ.modo or {}, G.PJ.sigo or {}
	-- el modo "Recolectar lo que se pueda" ya no existe: ahora se marca cada material
	for n, m in pairs(G.PJ.modo) do if m ~= "subasta" then G.PJ.modo[n] = nil end end
	for _, s in pairs(G.PJ.sigo) do if type(s) == "table" and s.modo ~= "subasta" then s.modo = "mio" end end
	for n, v in pairs(G.PJ.pocas or {}) do if v ~= "gastar" then G.PJ.pocas[n] = nil end end -- "Fabricar menos" ya no está: vuelve a la de fábrica
	G.PJ.nunca, G.PJ.recetas, G.PJ.ocultos, G.PJ.pocas = G.PJ.nunca or {}, G.PJ.recetas or {}, G.PJ.ocultos or {}, G.PJ.pocas or {}
	for e in pairs(AVISOS) do pcall(f.RegisterEvent, f, e) end
	G.minimapa = botonMinimapa()
	G.Tooltip.Conectar()
	G.Extras.Conectar()
	G.Ventas.Conectar()
	G.DB.aviso = G.DB.aviso or {}
	G.Aviso.Empezar(C_AddOns.GetAddOnMetadata(NOMBRE, "Version"), (C_AddOns.GetAddOnMetadata(NOMBRE, "X-SinPublicar") or "") ~= "")
	if G.Juego.HayAuctionator() and Auctionator.API.v1.RegisterForDBUpdate then
		pcall(Auctionator.API.v1.RegisterForDBUpdate, NOMBRE, function()
			G.Juego.PreciosCambiaron()
			G.Pedir()
		end)
	end
	SLASH_GRIMORIODEORO1, SLASH_GRIMORIODEORO2 = "/grimorio", "/gri"
	SlashCmdList.GRIMORIODEORO = comando
end)
