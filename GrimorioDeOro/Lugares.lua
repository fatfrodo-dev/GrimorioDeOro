-- Mostrar un lugar en el mapa, y abrir el diario de mazmorras en un jefe si ese add-on está instalado.
local _, G = ...
local Z = G.Piezas_

-- ---- de un nombre de zona a su mapa
local ALIAS = { ["Ventormenta"] = "Ciudad de Ventormenta", ["Ciudad de Ventormenta"] = "Ventormenta", ["Theramore"] = "Marjal Revolcafango" }
local mapas -- nombre de la zona, sin tildes: su número de mapa
local function mapaDe(zona)
	if not (C_Map and C_Map.GetMapChildrenInfo) then return end
	if not mapas then
		mapas = {}
		for _, raiz in ipairs({ 946, 947 }) do
			local ok, L = pcall(C_Map.GetMapChildrenInfo, raiz, 3, true) -- 3: las zonas y las ciudades
			for _, m in ipairs(ok and L or {}) do
				local n = Z.sinTildes(m.name or "")
				mapas[n] = mapas[n] or m.mapID
			end
			if next(mapas) then break end
		end
	end
	local id = mapas[Z.sinTildes(zona)] or ALIAS[zona] and mapas[Z.sinTildes(ALIAS[zona])]
	if not id and zona == GetRealZoneText() then id = C_Map.GetBestMapForUnit("player") end
	return id
end
G.MapaDe = mapaDe
-- "Stuart Fleming, Los Humedales (8.1, 58.4)": quién, zona, x, y. Si no trae coordenadas, nada.
function G.Lugar(s)
	local antes, x, y = (s or ""):match("^(.-) %((%d[%d%.]*), (%d[%d%.]*)%)")
	if not antes then return end
	local quien, zona = antes:match("^(.*), ([^,]+)$")
	if not zona then quien, zona = nil, antes end
	return { quien = quien, zona = zona, x = tonumber(x), y = tonumber(y) }
end

-- ---- lo que el libro muestra en el mapa: un punto, o todos los lugares donde sale algo. Es por un rato: al cerrar el mapa se va y vuelve el libro.
-- Lo único que queda son tus marcas.
local puesto -- { mapa, x, y, quien, zona, icono, zonas = { { mapa, n, puntos } }, k (cuál se está viendo) }
local vuelve -- el libro estaba abierto al tocar "Mapa": se abre solo al cerrarlo
local pin, barra
local manchas = {} -- las manchas de la parte de la zona donde vive algo
local AB = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local function nombreMapa(id) local i = C_Map.GetMapInfo(id) return i and i.name or "" end
-- los puntos de una zona, de 0 a 100
local function puntosDe(t)
	local P = {}
	for a, b in t:gmatch("(.)(.)") do P[#P + 1] = { ((AB:find(a, 1, true) or 1) - 0.5) / 0.64, ((AB:find(b, 1, true) or 1) - 0.5) / 0.64 } end
	return P
end
-- el punto con más vecinos cerca, y entre varios el que está más al medio de ellos: ahí conviene empezar
local function masDenso(P)
	local mejor, n = P[1], -1
	for _, a in ipairs(P) do
		local c = 0
		for _, b in ipairs(P) do
			local d = math.max(math.abs(a[1] - b[1]), math.abs(a[2] - b[2]))
			if d < 14 then c = c + 1 - d / 14 end
		end
		if c > n then mejor, n = a, c end
	end
	return mejor
end
-- ---- territorios enteros, pintados con la forma de cada zona (Formas.lua)
local MUNDO = 947
-- dónde caen los continentes en el mapa de Azeroth: ancho, alto, izquierda y arriba, en pasos del juego (las medidas de HereBeDragons para WoW Forever)
local AZEROTH = { [0] = { 44688.53, 29795.12, 32601.03, 9894.93 }, [1] = { 44878.66, 29916.1, 8723.96, 14824.53 } }
local continentes = {}
-- izquierda, derecha, arriba y abajo de un continente en el mapa del mundo, de 0 a 1
local function enMundo(cont)
	if continentes[cont] == nil then
		continentes[cont] = false
		pcall(function()
			local cual, medio = C_Map.GetWorldPosFromMapPos(cont, CreateVector2D(0.5, 0.5))
			local ancho, alto = C_Map.GetMapWorldSize(cont)
			local A = AZEROTH[cual]
			if not (A and medio and ancho > 0 and alto > 0) then return end
			local arriba, izq = medio:GetXY()
			arriba, izq = arriba + alto / 2, izq + ancho / 2
			continentes[cont] = { (A[3] - izq) / A[1], (A[3] - izq + ancho) / A[1], (A[4] - arriba) / A[2], (A[4] - arriba + alto) / A[2] }
		end)
	end
	return continentes[cont]
end
-- OpenMap cose todas las zonas en un mapa solo: al acercarse, el de abajo cambia de mundo a continente y a zona. Se usa lo que él ofrece a otros add-ons.
local function openmap() return OpenMapAPI and OpenMapAPI.major == 1 and OpenMapAPI.IsStitched and OpenMapAPI.IsStitched() and OpenMapAPI or nil end
-- un lugar de una zona (de 0 a 1 en su mapa) en el mapa que está puesto, también de 0 a 1. Afuera de 0 a 1, cae al lado. Nada: no se sabe.
local function llevar(zona, x, y, enCual)
	local id, OM = enCual or WorldMapFrame:GetMapID(), openmap()
	if zona == id then return x, y end
	if OM then
		local u, v = OM.WorldFromMap(zona, x, y)
		if u then return OM.MapFromWorld(id, u, v) end
		return
	end
	local cont = (C_Map.GetMapInfo(zona) or {}).parentMapID
	if id == MUNDO and cont == MUNDO then -- un continente: el juego no da su recuadro en el mundo
		local r = enMundo(zona)
		if r then return r[1] + (r[2] - r[1]) * x, r[3] + (r[4] - r[3]) * y end
		return
	end
	local r = cont == id and { 0, 1, 0, 1 } or id == MUNDO and cont and cont ~= MUNDO and enMundo(cont)
	if not r then return end
	local ok, a, b, c, d = pcall(C_Map.GetMapRectOnMap, zona, cont)
	if not ok or not a or b <= a then return end
	x, y = a + (b - a) * x, c + (d - c) * y
	return r[1] + (r[2] - r[1]) * x, r[3] + (r[4] - r[3]) * y
end
-- ¿es para tu nivel, o todavía te queda grande?
-- Los niveles de cada zona están en Recursos.lua: el juego no los da (GetMapLevels vuelve vacío).
local function grande(mapa)
	local n = mapa and G.ZonaRecoleccion[mapa]
	return n ~= nil and n[1] > UnitLevel("player") + 3
end
-- lo mismo con el nombre de la zona o de la mazmorra, para lo que no tiene nivel propio, como un cofre
function G.LugarDificil(zona)
	local m = G.Mazmorras.De(zona)
	if m then return m.niv[1] > UnitLevel("player") + 2 end
	return grande(mapaDe(zona))
end
-- Hasta tres zonas donde te conviene empezar, en orden. Cuenta cuánto hay y cuánto cuesta juntarlo:
--   tranquilo: la parte de la zona donde los monstruos no te pasan por más de dos niveles
--   acceso: si los tuyos tienen vuelo ahí, si solo lo tiene la otra facción o si no hay pueblos
--   viaje: si está en el otro continente
-- Las mismas para el mapa y para los textos. Si ninguna está a tu alcance, las de menos nivel; las de la otra facción, solo si no hay otra.
-- La Isla de Zephras es donde empiezan los Cielonatos y desde afuera cuesta llegar: solo si estás ahí.
local ISLA = 2521
local function continenteDe(mapa)
	for _ = 1, 6 do
		local i = mapa and C_Map.GetMapInfo(mapa)
		if not i then return end
		if i.mapType == 2 then return mapa end
		mapa = i.parentMapID
	end
end
local function valor(z, n, yo, continente)
	local a, b = n[1], n[2]
	local tranquilo = b <= yo + 2 and 1 or math.max(0.25, math.min(1, (yo + 2 - a) / math.max(1, b - a)))
	local mio, otro = G.esHorda and "H" or "A", G.esHorda and "A" or "H"
	local acceso = n[4]:find(mio, 1, true) and 1.25 or n[4]:find(otro, 1, true) and 0.5 or 0.9
	local suyo = continente and continenteDe(z.mapa)
	return (z.n or z.peso or 1) * tranquilo * acceso * (suyo and suyo ~= continente and 0.8 or 1)
end
local function mejores(T)
	local yo, aca, tandas = UnitLevel("player") or 1, C_Map.GetBestMapForUnit("player"), { {}, {}, {}, {} }
	local continente = continenteDe(aca)
	for _, z in ipairs(T) do
		z.bueno = nil
		local n = G.ZonaRecoleccion[z.mapa]
		if n then
			local que = (G.ZonaAjena(z.nombre) or z.mapa == ISLA and aca ~= ISLA) and 4 or n[1] <= yo and 1 or n[1] <= yo + 2 and 2 or 3
			table.insert(tandas[que], { z, que == 3 and -n[1] or valor(z, n, yo, continente) })
		end
	end
	for que, L in ipairs(tandas) do
		if #L > 0 then
			table.sort(L, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1].mapa < b[1].mapa end)
			local N = {}
			for k = 1, math.min(3, #L) do L[k][1].bueno, N[k] = k, L[k][1] end
			return N, que
		end
	end
	return {}, 0
end
local function nombresDe(T) local N = {} for k, z in ipairs(T) do N[k] = z.nombre end return N end
-- pone algo en el mapa a un tamaño fijo en pantalla, aunque el mapa se acerque
local function clavar(f, x, y)
	local c = f:GetParent()
	local escala = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
	f.clavo = { x, y }
	local e = math.max(0.05, escala) / (f.agranda or 1) -- agranda: mientras cae en su lugar
	f:SetScale(1 / e)
	f:ClearAllPoints()
	f:SetPoint("CENTER", c, "TOPLEFT", c:GetWidth() * x / 100 * e, -c:GetHeight() * y / 100 * e)
	f:Show()
end
local tela, tintas, senales = nil, {}, {}
local ENCIMA = 9000 -- las marcas del libro: por encima de los íconos de los demás add-ons
-- La tela va pegada al mapa y lleva el velo, que oscurece todo, y lo que se pinta. El velo va en la misma tela, abajo de todo: aparte, el juego lo dibujaba
-- encima de lo pintado (la prueba del 26/12/2026). Tapa también los íconos ajenos; queda debajo de la flecha de tu personaje.
local function hacerTela(si)
	if not si then
		if tela then tela:Hide() end
		return
	end
	if not tela then
		tela = G.Limpio.Mio(CreateFrame("Frame", nil, WorldMapFrame:GetCanvas()))
		tela:SetAllPoints()
		tela:EnableMouse(false)
		tela.velo = tela:CreateTexture(nil, "BACKGROUND")
		tela.velo:SetColorTexture(0, 0, 0, 1)
		tela.velo:SetPoint("CENTER")
	end
	local s, n = WorldMapFrame.ScrollContainer or WorldMapFrame:GetCanvas(), nil
	if openmap() then n = math.min(8900, s:GetFrameLevel() + 8400) -- la flecha va 8500 arriba del mapa
	else
		local ok, v = pcall(function() return WorldMapFrame:GetPinFrameLevelsManager():GetValidFrameLevel("PIN_FRAME_LEVEL_GROUP_MEMBER") end)
		n = ok and v and v - 1 or 2900
	end
	tela:SetFrameLevel(n)
	-- mucho más grande que el mapa de una zona: con OpenMap se ve todo lo que hay alrededor
	tela.velo:SetSize(tela:GetWidth() * 60, tela:GetHeight() * 60)
	tela.velo:SetAlpha(si)
	tela:Show()
end
local COLOR = { amiga = { 0.25, 0.85, 0.32 }, neutral = { 1, 0.8, 0.18 }, enemiga = { 0.95, 0.22, 0.16 } }
local function facciones() return G.esHorda and "la Horda" or "la Alianza", G.esHorda and "la Alianza" or "la Horda" end
-- las tres cosas que decide la tarjeta de una zona: cuánto hay, si te molestan y quién tiene pueblo
local NOMBRES = { m = { "veta", "vetas" }, h = { "planta", "plantas" }, f = { "banco", "bancos de peces" } }
local function queMolesta(n)
	local yo = UnitLevel("player") or 1
	return "Monstruos de nivel " .. n[1] .. " a " .. n[2] .. ": " .. (n[2] <= yo + 2 and "no te molestan" or n[1] > yo + 3 and "te quedan grandes" or "cuidado en una parte")
end
local function porQueColor(mapa)
	local color, dato = G.ColorDeZona(mapa, G.esHorda)
	local _, otra = facciones()
	if dato == "territorio" then return color == "amiga" and "Territorio de tu facción" or "Territorio de " .. otra end
	if dato == "sin vuelos" then return "No hay pueblos ni vuelos" end
	return color == "amiga" and "Solo tu facción tiene pueblo y vuelo" or color == "enemiga" and "Solo " .. otra .. " tiene pueblo y vuelo" or "Las dos facciones tienen pueblo y vuelo"
end
local function colorDe(mapa) return COLOR[G.ColorDeZona(mapa, G.esHorda) or "neutral"] end
-- La marca de una zona: el dibujo de lo que se busca en un redondel. Las tres para empezar llevan además su número y un cartel.
local REDONDO = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local function redondel(f, tam, capa, sub)
	local t = f:CreateTexture(nil, capa, nil, sub)
	t:SetTexture(REDONDO)
	t:SetPoint("CENTER")
	t:SetSize(tam, tam)
	return t
end
local function hacerSenal(k)
	local f = senales[k]
	if f then return f end
	f = CreateFrame("Frame", nil, tela)
	f:EnableMouse(false)
	f:SetFrameStrata("HIGH")
	f.aro = redondel(f, 44, "BACKGROUND")
	f.fondo = redondel(f, 39, "BORDER")
	f.fondo:SetVertexColor(0.05, 0.04, 0.03)
	f.i = f:CreateTexture(nil, "ARTWORK")
	f.i:SetPoint("CENTER")
	if f.CreateMaskTexture then -- redondo; si el juego no sabe recortar, queda cuadrado
		local ok, m = pcall(f.CreateMaskTexture, f)
		if ok and m then
			m:SetTexture(REDONDO, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
			m:SetAllPoints(f.i)
			pcall(f.i.AddMaskTexture, f.i, m)
		end
	end
	f.nivel = f:CreateFontString(nil, "OVERLAY")
	f.nivel:SetTextColor(1, 0.95, 0.82)
	-- la medalla: oro, plata o bronce, con su número
	f.num = CreateFrame("Frame", nil, f)
	f.num:SetSize(26, 26)
	f.num.m = Z.pieza(f.num, "medalla", 26)
	f.num.luz = Z.pieza(f.num, "aro", 40, "BACKGROUND")
	f.num.luz:SetBlendMode("ADD")
	f.num.t = f.num:CreateFontString(nil, "OVERLAY")
	f.num.t:SetFont(STANDARD_TEXT_FONT, 14, "")
	f.num.t:SetPoint("CENTER", 0, 0)
	f.num.t:SetTextColor(0.14, 0.09, 0.04)
	senales[k] = f
	return f
end
local MEDALLAS = { { 1, 0.83, 0.3 }, { 0.84, 0.87, 0.92 }, { 0.86, 0.55, 0.32 } }
-- la medalla de una señal, a medio caer (t de 0 a 1); crece desde su centro, que no se mueve
local function medalla(f, t)
	local e = 1.7 - 0.7 * t
	f.num:SetScale(e)
	f.num:SetAlpha(math.min(1, t * 2.5))
	f.num:ClearAllPoints()
	f.num:SetPoint("CENTER", f, "BOTTOMRIGHT", -6 / e, 6 / e)
end
-- Busca dónde poner un cartel de a x h junto a (x, y) sin pisar lo que ya hay (T: { x, y, ancho, alto, cuánto importa }). r: cuánto mide la marca del medio al borde.
local function buscarLugar(x, y, r, a, h, T, ancho, alto)
	local mejor, menos
	for _, q in ipairs({ { r + 5, -h / 2 }, { -r - 5 - a, -h / 2 }, { -a / 2, r + 5 }, { -a / 2, -r - 5 - h }, { r + 5, -h - 4 }, { r + 5, 4 }, { -r - 5 - a, -h - 4 }, { -r - 5 - a, 4 }, { r + 60, -h / 2 }, { -r - 60 - a, -h / 2 }, { r + 90, -h - 20 }, { -r - 90 - a, -h - 20 }, { r + 90, 20 }, { -r - 90 - a, 20 } }) do
		local X, Y = x + q[1], y + q[2]
		local pisa = (math.max(0, -X) + math.max(0, X + a - ancho) + math.max(0, -Y) + math.max(0, Y + h - alto)) * 90
		for _, o in ipairs(T) do pisa = pisa + (o[5] or 1) * math.max(0, math.min(X + a, o[1] + o[3]) - math.max(X, o[1])) * math.max(0, math.min(Y + h, o[2] + o[4]) - math.max(Y, o[2])) end
		if not menos or pisa < menos then mejor, menos = q, pisa end
		if pisa == 0 then break end
	end
	return mejor[1], mejor[2]
end
-- el lugar de la barra de abajo, para no taparla ni quedar debajo
local barraEn = 1
local function lugarDeBarra(ancho, alto)
	if not barra or openmap() then return end -- con OpenMap el mapa se mueve y la barra no: no hay un lugar fijo
	local a, h = barra:GetWidth(), barra:GetHeight() + 18
	return { barraEn == 2 and 10 or barraEn == 3 and ancho - a - 10 or ancho / 2 - a / 2, barraEn == 4 and 0 or alto - h, a, barraEn == 4 and h - 10 or h, 3 }
end
-- abajo al centro; si ahí tapa una parada de un recorrido, abajo a un costado o arriba
local function correrBarra(k)
	barraEn = k
	if not barra then return end
	local donde = WorldMapFrame.ScrollContainer or WorldMapFrame
	barra:ClearAllPoints()
	if k == 2 then barra:SetPoint("BOTTOMLEFT", donde, "BOTTOMLEFT", 10, 14)
	elseif k == 3 then barra:SetPoint("BOTTOMRIGHT", donde, "BOTTOMRIGHT", -10, 14)
	elseif k == 4 then barra:SetPoint("TOP", donde, "TOP", 0, -6)
	else barra:SetPoint("BOTTOM", donde, "BOTTOM", 0, 14) end
end
local tarjeta, encendida -- la tarjeta de la zona que se apunta, y su luz
local apuntada
local function ponerSenales(L, icono)
	local escala = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
	local ancho, alto = tela:GetWidth() * escala, tela:GetHeight() * escala
	-- en un mapa chico las marcas se achican, para que no se tapen entre ellas
	local mundo = openmap() and select(3, OpenMapAPI.GetView()) or 1
	local vista = (WorldMapFrame.ScrollContainer or tela):GetWidth()
	local chico = vista < 1300 and mundo < 1.6
	table.sort(L, function(a, b) return (a.z.bueno or 9) > (b.z.bueno or 9) end)
	for k, e in ipairs(L) do
		local f, z = hacerSenal(k), e.z
		local n, c = G.ZonaRecoleccion[z.mapa], colorDe(z.mapa)
		local tam = z.bueno and (chico and 34 or 46) or chico and 18 or 26
		f:SetFrameLevel(ENCIMA + k * 3)
		f.num:SetFrameLevel(ENCIMA + k * 3 + 1)
		f:SetSize(tam, tam)
		f.aro:SetSize(tam, tam)
		f.fondo:SetSize(tam - 4, tam - 4)
		f.i:SetSize(tam - 5, tam - 5)
		f.aro:SetVertexColor(c[1], c[2], c[3])
		f.i:SetTexture(icono)
		f.i:SetTexCoord(0.09, 0.91, 0.09, 0.91)
		f.i:SetDesaturated(z.grande and not z.bueno or false)
		f.nivel:SetFont(STANDARD_TEXT_FONT, chico and 10 or 12, "OUTLINE")
		f.nivel:ClearAllPoints()
		f.nivel:SetPoint("TOP", f, "BOTTOM", 0, 1)
		f.nivel:SetText(not z.bueno and n and n[1] .. " a " .. n[2] or "")
		f.nivel:SetAlpha(z.grande and 0.75 or 1)
		f.num:SetShown(z.bueno ~= nil)
		if z.bueno then
			f.num.m:SetVertexColor(unpack(MEDALLAS[z.bueno]))
			f.num.t:SetText(z.bueno)
			f.num.luz:SetAlpha(0)
			if not G.Animar.Moviendo(f.num) then medalla(f, 1) end
		end
		e.f, e.cx, e.cy, e.r = f, e.x * ancho, e.y * alto, tam / 2
		clavar(f, e.x * 100, e.y * 100)
	end
	tela.lista = L
end
-- Las medallas caen de a una, de la tercera a la primera, y solo la de oro brilla. Nada más al abrir el mapa; un clic las muestra todas.
local function caenMedallas()
	local A = G.Animar
	for _, e in ipairs(tela and tela:IsShown() and tela.lista or {}) do
		local f, k = e.f, e.z.bueno
		if k then
			medalla(f, A.Prendido() and 0 or 1)
			A.Ir(f.num, 0.26, function(t) medalla(f, t) end, A.rebota, 0.25 + (3 - k) * 0.22, function()
				if k ~= 1 then return end
				A.Ir(f.num.luz, 0.5, function(t)
					f.num.luz:SetSize(30 + 44 * t, 30 + 44 * t)
					f.num.luz:SetAlpha(1 - t)
				end)
			end)
		end
	end
end
-- ---- la tarjeta de una zona: sale al apuntar su territorio, que se enciende
local function zonaBajoElCursor()
	local L = tela and tela:IsVisible() and tela.lista
	local s = WorldMapFrame.ScrollContainer
	if not (L and s and s:IsMouseOver()) then return end
	local e, x, y = tela:GetEffectiveScale(), GetCursorPosition()
	x, y = x / e - (tela:GetLeft() or 0), (tela:GetTop() or 0) - y / e
	local ancho, alto = tela:GetWidth(), tela:GetHeight()
	local escala = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
	-- primero, los dibujos
	for k = #L, 1, -1 do
		local q = L[k]
		if (x - q.x * ancho) ^ 2 + (y - q.y * alto) ^ 2 < ((q.r + 3) / escala) ^ 2 then return q end
	end
	x, y = x / ancho, y / alto
	local id, OM, cual = WorldMapFrame:GetMapID(), openmap(), nil
	if OM then
		local ok, u, v = pcall(OM.CursorPosition)
		cual = ok and u and OM.MapAt(u, v)
	else
		if id == MUNDO then -- a qué continente cae, y ahí a qué zona
			local de
			for _, c in ipairs(C_Map.GetMapChildrenInfo(MUNDO, 2) or {}) do
				local r = enMundo(c.mapID)
				if r and x > r[1] and x < r[2] and y > r[3] and y < r[4] then
					local a, b = (x - r[1]) / (r[2] - r[1]), (y - r[3]) / (r[4] - r[3])
					local z = C_Map.GetMapInfoAtPosition(c.mapID, a, b)
					if z and z.mapID ~= c.mapID then de = z break end
				end
			end
			cual = de and de.mapID
		elseif x >= 0 and x <= 1 and y >= 0 and y <= 1 then
			local z = C_Map.GetMapInfoAtPosition(id, x, y)
			cual = z and z.mapID
		end
	end
	if not cual then return end
	local de = (C_Map.GetMapInfo(cual) or {}).parentMapID -- una ciudad, adentro de su zona
	for _, q in ipairs(L) do if q.z.mapa == cual then return q end end
	for _, q in ipairs(L) do if q.z.mapa == de then return q end end
end
local function hacerTarjeta()
	encendida = Z.imagen(tela, "", "ARTWORK")
	encendida:SetDrawLayer("ARTWORK", 7)
	encendida:SetBlendMode("ADD")
	encendida:Hide()
	local f = Z.dialogo(tela, 200, 82, true)
	f:SetFrameStrata("HIGH")
	f:SetFrameLevel(ENCIMA + 180)
	f:EnableMouse(false)
	f:Hide()
	f.a = Z.sombra(Z.en(f, 11, 9, 15, Z.ORO, "LEFT", 300))
	f.b = Z.sombra(Z.en(f, 11, 30, 12, "FFFFFF", "LEFT", 300))
	f.c = Z.sombra(Z.en(f, 11, 46, 12, "FFFFFF", "LEFT", 300))
	f.d = Z.sombra(Z.en(f, 11, 62, 12, "FFFFFF", "LEFT", 300))
	tarjeta = f
end
local function apuntar(q, quieta) -- quieta: ya estaba, y solo se movió el mapa
	if q == apuntada and (not q or tarjeta:IsShown()) then return end
	apuntada = q
	if not tarjeta then
		if not q then return end
		hacerTarjeta()
	end
	tarjeta:SetShown(q ~= nil)
	encendida:SetShown(q ~= nil and q.t ~= nil)
	if not q then return end
	local z, f = q.z, tarjeta
	local n, c = G.ZonaRecoleccion[z.mapa], colorDe(z.mapa)
	local cosa = NOMBRES[z.tipo or ""]
	local T = {
		z.n and z.n .. " lugares de " .. puesto.quien or z.peso and cosa and math.floor(z.peso + 0.5) .. " " .. cosa[2] .. " de tu nivel" or false,
		n and queMolesta(n) or false, porQueColor(z.mapa),
	}
	Z.nombre(f.a, z.nombre, 15)
	local a, k = f.a:GetUnboundedStringWidth(), 0
	for _, t in ipairs({ f.b, f.c, f.d }) do
		repeat k = k + 1 until T[k] ~= false
		t:SetText(T[k] or "")
		t:SetTextColor(1, 1, 1)
		if k == 3 then t:SetTextColor(math.min(1, c[1] + 0.25), math.min(1, c[2] + 0.25), math.min(1, c[3] + 0.25)) end
		a = math.max(a, t:GetUnboundedStringWidth())
	end
	a = math.min(330, math.ceil(a) + 24)
	local h = 82 - (T[1] and 0 or 16) - (T[2] and 0 or 16)
	f:SetSize(a, h)
	f:SetBackdropBorderColor(c[1], c[2], c[3], 1)
	-- al lado de la zona, sin taparla ni salirse de lo que se ve
	local s = WorldMapFrame.ScrollContainer
	local e = tela:GetEffectiveScale() / s:GetEffectiveScale()
	local x = (tela:GetLeft() + q.x * tela:GetWidth()) * e - s:GetLeft()
	local y = s:GetTop() - (tela:GetTop() - q.y * tela:GetHeight()) * e
	local medio = q.t and q.t:GetWidth() * e / 2 or 0
	local lado = math.min(math.max(q.r + 8, medio * 0.75), 120)
	local X = x + lado + a <= s:GetWidth() - 6 and x + lado or x - lado - a
	X = math.max(6, math.min(s:GetWidth() - a - 6, X))
	local Y = math.max(6, math.min(s:GetHeight() - h - 6, y - h / 2))
	if barra and barraEn == 1 and barra:IsShown() then Y = math.min(Y, s:GetHeight() - barra:GetHeight() - 20 - h) end
	f:SetScale(1 / e)
	f:ClearAllPoints()
	f:SetPoint("TOPLEFT", s, "TOPLEFT", X, -Y)
	if quieta then f:SetAlpha(1) else G.Animar.Aparecer(f, 0.12) end
	if q.t then
		encendida:SetTexture(Z.ARTE .. "Zonas\\" .. z.mapa .. ".tga")
		encendida:SetVertexColor(c[1], c[2], c[3])
		encendida:ClearAllPoints()
		encendida:SetAllPoints(q.t)
		if quieta then encendida:SetAlpha(0.6) else G.Animar.Ir(encendida, 0.12, function(t) encendida:SetAlpha(0.6 * t) end) end
	end
end
G.ApuntarZona = function(mapa) -- para probar sin ratón
	for _, q in ipairs(tela and tela.lista or {}) do if q.z.mapa == mapa then apuntar(q) return true end end
	apuntar(nil)
end
-- ---- de cerca: por qué partes de la zona sale, en manchas de un solo color, y los tres rincones donde hay más juntos
local COLUMNAS, FILAS, ANCHO_CALOR = 48, 32, 4
local JUNTAS = 2.76 -- cuánto se enciman las manchas de casilleros vecinos: con eso el color no se acumula
local TINTA = { 1, 0.478, 0.063 }
local calor, rincones = {}, {} -- las manchas y los círculos
local grillas, picos = {}, {}
-- cuánto hay en cada casillero de la zona, de 0 a 1: { columna, fila, cuánto }
local function grilla(z)
	if grillas[z.lugares] then return grillas[z.lugares] end
	local D, tope = {}, 0
	for _, q in ipairs(G.LugaresDe(z.lugares)) do
		local cx, cy = q[1] / 100 * COLUMNAS + 0.5, q[2] / 100 * FILAS + 0.5
		for i = math.max(1, math.floor(cx) - 3), math.min(COLUMNAS, math.floor(cx) + 4) do for j = math.max(1, math.floor(cy) - 3), math.min(FILAS, math.floor(cy) + 4) do
			local k = i * 100 + j
			D[k] = (D[k] or 0) + math.exp(-((i - cx) ^ 2 + (j - cy) ^ 2) / 2)
			tope = math.max(tope, D[k])
		end end
	end
	local L = {}
	for k, d in pairs(D) do
		local q = d / math.max(2, tope * 0.75)
		if q > 0.06 then L[#L + 1] = { math.floor(k / 100), k % 100, math.min(1, q) } end
	end
	table.sort(L, function(a, b) return a[1] * 100 + a[2] < b[1] * 100 + b[2] end)
	grillas[z.lugares] = L
	return L
end
-- Los tres rincones: donde caben más en un círculo, sin encimarse. Los lugares van de 0 a 100 y el mapa es la mitad más ancho que alto.
local RADIO, LEJOS = 4.8, 12
local function rinconesDe(z)
	if picos[z.lugares] then return picos[z.lugares] end
	local P, R = G.LugaresDe(z.lugares), {}
	local function lejos(ax, ay, bx, by) return (ax - bx) ^ 2 + ((ay - by) / 1.5) ^ 2 end
	local function hay(x, y)
		local n, sx, sy = 0, 0, 0
		for _, q in ipairs(P) do if lejos(x, y, q[1], q[2]) <= RADIO ^ 2 then n, sx, sy = n + 1, sx + q[1], sy + q[2] end end
		return n, sx / math.max(1, n), sy / math.max(1, n)
	end
	for k = 1, 3 do
		local mejor
		for _, q in ipairs(P) do
			local libre = true
			for _, r in ipairs(R) do libre = libre and lejos(q[1], q[2], r[1], r[2]) > LEJOS ^ 2 end
			if libre then
				local n, x, y = hay(q[1], q[2])
				local m = hay(x, y) -- corrido al medio de los que juntó, si así no pierde ninguno
				if m < n then x, y, m = q[1], q[2], n end
				for _, r in ipairs(R) do if lejos(x, y, r[1], r[2]) <= LEJOS ^ 2 then m = 0 end end
				if not mejor or m > mejor[3] then mejor = { x, y, m } end
			end
		end
		if not mejor or mejor[3] < 3 then break end
		R[k] = mejor
	end
	picos[z.lugares] = R
	return R
end
local function hacerRincon(k)
	local f = rincones[k]
	if f then return f end
	f = CreateFrame("Frame", nil, tela)
	f:SetFrameStrata("HIGH")
	f:SetFrameLevel(ENCIMA + k * 3)
	f:EnableMouse(false)
	f.aro = Z.pieza(f, "aro", 100)
	f.aro:SetVertexColor(1, 0.88, 0.59)
	f.aro:SetAllPoints()
	f.m = Z.pieza(f, "medalla", 26, "OVERLAY")
	f.m:SetVertexColor(unpack(MEDALLAS[k]))
	f.m:ClearAllPoints()
	f.m:SetPoint("CENTER", f, "BOTTOMRIGHT")
	f.n = f:CreateFontString(nil, "OVERLAY")
	f.n:SetDrawLayer("OVERLAY", 3)
	f.n:SetFont(STANDARD_TEXT_FONT, 14, "")
	f.n:SetTextColor(0.14, 0.09, 0.04)
	f.n:SetPoint("CENTER", f.m)
	f.n:SetText(k)
	f.t = f:CreateFontString(nil, "OVERLAY")
	f.t:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
	f.t:SetTextColor(1, 0.94, 0.78)
	f.t:SetPoint("TOP", f, "BOTTOM", 0, -4)
	rincones[k] = f
	return f
end
local function pintarRincones(z, x0, y0, x1, y1)
	local R = z and rinconesDe(z) or {}
	local escala = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
	for k = 1, math.max(#R, #rincones) do
		local r = R[k]
		if r then
			local f = hacerRincon(k)
			local d = RADIO * 2 / 100 * (x1 - x0) * tela:GetWidth() * escala
			d = math.max(44, d * 1.12) -- el dibujo del aro deja un margen
			f:SetSize(d, d)
			f.m:ClearAllPoints()
			f.m:SetPoint("CENTER", f, "CENTER", d * 0.31, -d * 0.31)
			f.t:SetText(r[3] .. " " .. (NOMBRES[z.tipo or ""] or NOMBRES.h)[2] .. (z.tipo == "f" and " juntos" or " juntas"))
			clavar(f, (x0 + (x1 - x0) * r[1] / 100) * 100, (y0 + (y1 - y0) * r[2] / 100) * 100)
		else rincones[k]:Hide() end
	end
end
local function pintarCalor(z)
	local ancho, alto = tela and tela:GetWidth() or 0, tela and tela:GetHeight() or 0
	local x0, y0, x1, y1
	if z then
		x0, y0 = llevar(z.mapa, 0, 0)
		x1, y1 = llevar(z.mapa, 1, 1)
		if not (x0 and x1) then z = nil end
	end
	if z or #rincones > 0 then pintarRincones(z, x0, y0, x1, y1) end
	local clave = z and table.concat({ z.mapa, z.n, #z.lugares, WorldMapFrame:GetMapID() or 0, math.floor(ancho), math.floor(alto) }, " ")
	if clave == calor.clave then return end
	calor.clave = clave
	local L = z and grilla(z) or {}
	for k, c in ipairs(L) do
		local t = calor[k]
		if not t then
			t = Z.imagen(tela, Z.ARTE .. "Mancha.tga", "ARTWORK")
			t:SetVertexColor(TINTA[1], TINTA[2], TINTA[3])
			calor[k] = t
		end
		-- lo que se busca ver, y de ahí cuánto pone cada mancha para que entre todas den eso
		local ver = 0.72 * math.min(1, 0.12 + c[3] * 1.15)
		t:SetAlpha(1 - (1 - ver) ^ (1 / JUNTAS))
		t:ClearAllPoints()
		t:SetSize(ANCHO_CALOR / COLUMNAS * (x1 - x0) * ancho, ANCHO_CALOR / FILAS * (y1 - y0) * alto)
		t:SetPoint("CENTER", tela, "TOPLEFT", (x0 + (x1 - x0) * (c[1] - 0.5) / COLUMNAS) * ancho, -(y0 + (y1 - y0) * (c[2] - 0.5) / FILAS) * alto)
		t:Show()
	end
	for k = #L + 1, #calor do calor[k]:Hide() end
end
-- La zona que llena la vista, si está entre las pintadas. Con OpenMap el mapa de abajo puede seguir siendo el continente aunque la vista ya esté en una zona:
-- se mira qué hay en el medio de la vista y cuánto ocupa.
local CERCA = 0.6
local function deCerca(Zs)
	if not (Zs and Zs[1] and Zs[1].lugares) then return end
	local OM, id = openmap(), WorldMapFrame:GetMapID()
	if not OM then
		for _, z in ipairs(Zs) do if z.mapa == id then return z end end
		return
	end
	local u, v, zoom = OM.GetView()
	if not u then return end
	local bien, aca = pcall(OM.MapAt, u, v)
	if not (bien and aca) then return end
	local de = (C_Map.GetMapInfo(aca) or {}).parentMapID -- una ciudad, adentro de su zona
	for _, z in ipairs(Zs) do
		if z.mapa == aca or z.mapa == de then
			local a, b = OM.WorldFromMap(z.mapa, 0, 0)
			local c, d = OM.WorldFromMap(z.mapa, 1, 1)
			if a and c and math.max(c - a, d - b) * zoom >= CERCA then return z end
		end
	end
end
G.DeCerca = function() return puesto and puesto.cerca and puesto.cerca.nombre, calor.clave and #calor or 0 end -- para la autoprueba
local function pintarTerritorios(id, Zs)
	for _, t in ipairs(tintas) do t:Hide() end
	for _, f in ipairs(senales) do f:Hide() end
	if tela then tela.lista = nil end
	local era = apuntada and apuntada.z.mapa
	apuntar(nil)
	if puesto then puesto.cerca = deCerca(Zs) end
	if Zs and puesto.cerca then hacerTela(0.45) end
	pintarCalor(Zs and puesto.cerca)
	if not Zs or puesto.cerca then return end
	-- todo lo demás casi negro: el mapa ya es dorado, y sin eso no se distingue qué está pintado y qué es lo que descubriste
	hacerTela(0.8)
	local ancho, alto, n, L = tela:GetWidth(), tela:GetHeight(), 0, {}
	mejores(Zs)
	for _, z in ipairs(Zs) do
		local F = G.Formas[z.mapa]
		local x1, y1, x2, y2, x, y
		if F then
			x1, y1 = llevar(z.mapa, F[1], F[3])
			x2, y2 = llevar(z.mapa, F[2], F[4])
			x, y = llevar(z.mapa, F[5], F[6])
		else x, y = llevar(z.mapa, 0.5, 0.5) end
		local e = x and { z = z, x = x, y = y } or {}
		if x then L[#L + 1] = e end
		if x1 and x2 and x2 > x1 and y2 > y1 then
			for vez = 1, z.bueno and 2 or 1 do -- las tres para empezar, más encendidas
				n = n + 1
				local t = tintas[n] or Z.imagen(tela, "", "ARTWORK")
				tintas[n] = t
				e.t = e.t or t
				t:SetTexture(Z.ARTE .. "Zonas\\" .. z.mapa .. ".tga")
				t:SetBlendMode(vez == 2 and "ADD" or "BLEND")
				local c = colorDe(z.mapa)
				t:SetVertexColor(c[1], c[2], c[3], vez == 2 and 0.45 or z.bueno and 1 or z.grande and 0.55 or 0.8)
				t:ClearAllPoints()
				t:SetSize((x2 - x1) * ancho, (y2 - y1) * alto)
				t:SetPoint("TOPLEFT", tela, "TOPLEFT", x1 * ancho, -y1 * alto)
				t:Show()
			end
		end
	end
	ponerSenales(L, puesto.icono)
	for _, q in ipairs(L) do if q.z.mapa == era then apuntar(q, true) end end
end
-- ---- del mundo a la zona: la zona crece desde el lugar que tenía hasta llenar la vista. Con OpenMap no hace falta: ya se acerca de corrido.
local vista = {} -- cómo se veía el mapa hace un instante: { mapa, izquierda, arriba, ancho }
local telon
local function mirarVista()
	local s, c = WorldMapFrame.ScrollContainer, WorldMapFrame:GetCanvas()
	local e = c:GetEffectiveScale() / s:GetEffectiveScale()
	if not (c:GetLeft() and s:GetLeft()) then return 0, 0, s:GetWidth() end
	return c:GetLeft() * e - s:GetLeft(), s:GetTop() - c:GetTop() * e, c:GetWidth() * e
end
local function terminarCrece()
	if not (telon and telon:IsShown()) then return end
	G.Animar.Cortar(telon)
	telon:Hide()
	if tela then G.Animar.Aparecer(tela, 0.25) end
end
local function crecer(id)
	local de, s = vista[1], WorldMapFrame.ScrollContainer
	terminarCrece()
	if not (puesto and puesto.territorios and de and de ~= id and s and G.Animar.Prendido()) or openmap() then return end
	local esta
	for _, z in ipairs(puesto.territorios) do esta = esta or z.mapa == id end
	if not esta then return end
	local x1, y1 = llevar(id, 0, 0, de)
	local x2, y2 = llevar(id, 1, 1, de)
	if not (x1 and x2 and x2 > x1 and x2 - x1 < 0.9) then return end
	if not telon then
		telon = G.Limpio.Mio(CreateFrame("Frame", nil, s))
		telon:SetAllPoints()
		telon:SetFrameStrata("HIGH")
		telon:SetFrameLevel(ENCIMA + 190)
		telon:SetClipsChildren(true)
		telon:EnableMouse(true) -- un clic la muestra ya
		telon:SetScript("OnMouseDown", terminarCrece)
		telon.negro = telon:CreateTexture(nil, "BACKGROUND")
		telon.negro:SetAllPoints()
		telon.negro:SetColorTexture(0.04, 0.03, 0.02, 1)
		telon.viejo = Z.mapita(telon, 0, 0, 1)
		telon.viejo:SetAlpha(0.45)
		telon.nuevo = Z.mapita(telon, 0, 0, 1)
		telon.nuevo:SetFrameLevel(telon:GetFrameLevel() + 6)
		telon.filo = CreateFrame("Frame", nil, telon, "BackdropTemplate")
		telon.filo:SetFrameLevel(telon:GetFrameLevel() + 9)
		telon.filo:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2 })
		telon.filo:SetBackdropBorderColor(1, 0.82, 0.3)
	end
	local vx, vy, va = vista[2], vista[3], vista[4]
	local ax, ay, aw = vx + x1 * va, vy + y1 * va / 1.5, (x2 - x1) * va
	telon.viejo:Poner(de, va)
	telon.viejo:ClearAllPoints()
	telon.viejo:SetPoint("TOPLEFT", vx, -vy)
	telon.nuevo:Poner(id, aw)
	telon:Show()
	telon:SetAlpha(1)
	if tela then tela:SetAlpha(0) end
	G.Animar.Ir(telon, 0.4, function(t)
		local bx, by, bw = mirarVista()
		local w = aw + (bw - aw) * t
		telon.nuevo:Medir(w)
		telon.nuevo:ClearAllPoints()
		telon.nuevo:SetPoint("TOPLEFT", ax + (bx - ax) * t, -(ay + (by - ay) * t))
		telon.filo:ClearAllPoints()
		telon.filo:SetPoint("TOPLEFT", telon.nuevo, -2, 2)
		telon.filo:SetPoint("BOTTOMRIGHT", telon.nuevo, 2, -2)
	end, G.Animar.suave, nil, terminarCrece)
end
-- lo que pasa mientras se mira: qué zona se apunta, y cómo se ve el mapa
local function vigilar()
	local va = 0
	tela:SetScript("OnUpdate", function(_, dt)
		va = va + dt
		if va < 0.04 then return end
		va = 0
		vista[1], vista[2], vista[3], vista[4] = WorldMapFrame:GetMapID(), mirarVista()
		if puesto and puesto.territorios and not puesto.cerca then apuntar(zonaBajoElCursor()) end
	end)
end
-- ---- un recorrido: cada lugar con su número y, al lado, qué zona es y a quién se busca
local vuelta = {}
local function hacerParada(k)
	local f = vuelta[k]
	if f then return f end
	f = CreateFrame("Frame", nil, tela)
	f:EnableMouse(false)
	f:SetFrameStrata("HIGH")
	f:SetFrameLevel(ENCIMA + k * 5)
	f:SetSize(28, 28)
	-- un redondel; si lleva varios números, se estira
	f.cinta = CreateFrame("Frame", nil, f)
	f.cinta:SetPoint("CENTER")
	f.cinta:EnableMouse(false)
	for j, c in ipairs({ { 28, 1, 0.82, 0.25 }, { 24, 0.5, 0.03, 0.02 } }) do
		local capa = j == 1 and "BACKGROUND" or "ARTWORK"
		for _, lado in ipairs({ "LEFT", "RIGHT" }) do
			local t = Z.imagen(f.cinta, "Interface\\CharacterFrame\\TempPortraitAlphaMask", capa)
			t:SetVertexColor(c[2], c[3], c[4])
			t:SetSize(c[1], c[1])
			t:SetPoint(lado, lado == "LEFT" and 14 - c[1] / 2 or c[1] / 2 - 14, 0)
		end
		local m = f.cinta:CreateTexture(nil, capa)
		m:SetColorTexture(c[2], c[3], c[4], 1)
		m:SetPoint("TOPLEFT", 14, c[1] / 2 - 14)
		m:SetPoint("BOTTOMRIGHT", -14, 14 - c[1] / 2)
	end
	f.n = f.cinta:CreateFontString(nil, "OVERLAY")
	f.n:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
	f.n:SetPoint("CENTER", 0, 0)
	f.n:SetTextColor(1, 0.93, 0.7)
	f.caja = Z.dialogo(f, 100, 36, true)
	f.caja:EnableMouse(false)
	f.a = Z.sombra(Z.en(f.caja, 8, 5, 12, Z.ORO, "LEFT", 220))
	f.b = Z.sombra(Z.en(f.caja, 8, 19, 11, "FFFFFF", "LEFT", 220))
	vuelta[k] = f
	return f
end
-- los números de una parada, y cuánto ocupa el redondel con ellos
local function rotular(f, v)
	local N, ya = {}, {}
	table.sort(v.n)
	for _, n in ipairs(v.n) do if not ya[n] then ya[n], N[#N + 1] = true, n end end
	local s = #N <= 3 and (#N > 1 and table.concat(N, ", ", 1, #N - 1) .. " y " .. N[#N] or tostring(N[1])) or N[1] .. " a " .. N[#N]
	-- salteados no son "del 2 al 9"
	if #N > 3 and N[#N] - N[1] ~= #N - 1 then s = N[1] .. ", " .. N[2] .. "..." .. N[#N] end
	f.n:SetText(s)
	v.w = math.max(28, math.ceil(f.n:GetStringWidth()) + 16)
end
-- dos paradas en un solo redondel, con los números, las zonas y la gente de las dos
local function juntar(a, b)
	for _, n in ipairs(b.n) do a.n[#a.n + 1] = n end
	for _, z in ipairs(b.zonas) do
		local ya
		for _, o in ipairs(a.zonas) do ya = ya or o == z end
		if not ya then a.zonas[#a.zonas + 1] = z end
	end
	if not a.quien:find(b.quien, 1, true) then a.quien = a.quien:find(" y ", 1, true) and a.quien or a.quien .. " y " .. (b.quien:find(" y ", 1, true) and "otros" or b.quien) end
end
local function pintarRecorrido(P)
	for _, f in ipairs(vuelta) do f:Hide() end
	correrBarra(1)
	if not P then return end
	hacerTela(0.6)
	local escala = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
	local ancho, alto = tela:GetWidth() * escala, tela:GetHeight() * escala
	local V, T = {}, {}
	for _, q in ipairs(P) do
		local x, y = llevar(q.mapa, q.x / 100, q.y / 100)
		if x and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
			x, y = x * ancho, y * alto
			local con
			for _, v in ipairs(V) do if math.abs(v.x - x) < 30 and math.abs(v.y - y) < 26 then con = v break end end
			local v = { x = x, y = y, n = { unpack(q.n) }, zonas = { q.zona }, quien = q.quien }
			if con then juntar(con, v) else V[#V + 1] = v end -- de lejos caen en el mismo lugar: un solo redondel con los dos números
		end
	end
	-- con varios números el redondel se estira: si llega a pisar a otro, también van juntos
	local k = 1
	while k <= #V do
		local v, con = V[k], nil
		rotular(hacerParada(k), v)
		for j = 1, k - 1 do
			local o = V[j]
			if math.abs(o.x - v.x) < (o.w + v.w) / 2 + 2 and math.abs(o.y - v.y) < 30 then con = o break end
		end
		if con then
			juntar(con, v)
			table.remove(V, k)
			k = 1 -- el que creció puede pisar a otro
		else k = k + 1 end
	end
	-- la barra, donde no tape ninguna parada
	local menos, mejor
	for lado = 1, 4 do
		correrBarra(lado)
		local b, tapa = lugarDeBarra(ancho, alto), 0
		if not b then mejor = 1 break end
		for _, v in ipairs(V) do if v.x + v.w / 2 > b[1] and v.x - v.w / 2 < b[1] + b[3] and v.y + 14 > b[2] and v.y - 14 < b[2] + b[4] then tapa = tapa + 1 end end
		if not menos or tapa < menos then mejor, menos = lado, tapa end
		if tapa == 0 then break end
	end
	correrBarra(mejor)
	for k, v in ipairs(V) do
		local f = hacerParada(k)
		rotular(f, v)
		f.cinta:SetSize(v.w, 28)
		f:SetSize(v.w, 28)
		Z.nombre(f.a, #v.zonas > 2 and v.zonas[1] .. " y " .. #v.zonas - 1 .. " zonas más" or table.concat(v.zonas, " y "), 12)
		if #v.zonas == 2 and f.a:GetUnboundedStringWidth() > 218 then Z.nombre(f.a, v.zonas[1] .. " y otra zona", 12) end
		Z.nombre(f.b, v.quien, 11)
		v.f, v.a = f, math.min(236, math.ceil(math.max(f.a:GetUnboundedStringWidth(), f.b:GetUnboundedStringWidth())) + 18)
		f.caja:SetSize(v.a, 38)
		T[#T + 1] = { v.x - v.w / 2, v.y - 14, v.w, 28 }
	end
	-- el cartel de cada uno, del lado que quede libre
	T[#T + 1] = lugarDeBarra(ancho, alto)
	for _, v in ipairs(V) do
		local mejor, menos
		for _, q in ipairs({ { v.w / 2 + 4, -19 }, { -v.w / 2 - 4 - v.a, -19 }, { -v.a / 2, 18 }, { -v.a / 2, -56 }, { v.w / 2 + 4, 6 }, { v.w / 2 + 4, -46 }, { -v.w / 2 - 4 - v.a, 6 }, { -v.w / 2 - 4 - v.a, -46 } }) do
			local x, y = v.x + q[1], v.y + q[2]
			local pisa = (math.max(0, -x) + math.max(0, x + v.a - ancho) + math.max(0, -y) + math.max(0, y + 38 - alto)) * 60
			for _, o in ipairs(T) do pisa = pisa + math.max(0, math.min(x + v.a, o[1] + o[3]) - math.max(x, o[1])) * math.max(0, math.min(y + 38, o[2] + o[4]) - math.max(y, o[2])) end
			if not menos or pisa < menos then mejor, menos = q, pisa end
			if pisa == 0 then break end
		end
		T[#T + 1] = { v.x + mejor[1], v.y + mejor[2], v.a, 38 }
		v.f.caja:ClearAllPoints()
		v.f.caja:SetPoint("TOPLEFT", v.f, "CENTER", mejor[1], -mejor[2])
		clavar(v.f, v.x / ancho * 100, v.y / alto * 100)
	end
end
local function mapaVisto() return WorldMapFrame and WorldMapFrame.GetMapID and WorldMapFrame:GetMapID() end
local function nuevoBoton(tam, nivel)
	local b = G.Limpio.Mio(CreateFrame("Button", nil, WorldMapFrame:GetCanvas()))
	b:SetSize(tam, tam)
	b:SetFrameStrata("HIGH")
	b:SetFrameLevel(nivel)
	b:RegisterForClicks("AnyUp")
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	b:Hide()
	return b
end
local ubicar
-- ---- tus marcas en el mapa (Marcas.lua): los sellos con su número, el camino de puntos hasta la que seguís, y Alt + clic para dejar una
local sellos, camino, sombraSello = {}, nil, nil
local function nombresEn(L) -- qué hay en ese sitio, para el cartelito
	local K, T = G.Marcas, {}
	for _, e in ipairs(L) do T[#T + 1] = K.Nombre(e.m) .. " · " .. K.Para(e.m) end
	return T
end
local function hacerSelloMapa(k)
	local f = sellos[k]
	if f then return f end
	f = G.Limpio.Mio(Z.lacre(WorldMapFrame:GetCanvas(), nil, nil, 34, "FFD860"))
	f:SetFrameStrata("HIGH")
	f:RegisterForClicks("AnyUp")
	f:SetScript("OnEnter", function(self)
		local K, L = G.Marcas, self.lista
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(#L > 1 and (L[1].m.quien or L[1].m.zona) or K.Nombre(L[1].m), 1, 0.82, 0)
		if #L > 1 then for _, t in ipairs(nombresEn(L)) do G.CL(t, 1, 1, 1) end else G.CL(K.Para(L[1].m), 1, 1, 1) end
		if L[1].d then G.CL(K.Metros(L[1].d), 0.6, 0.9, 0.6) end
		G.CL("Clic: seguirla. Clic derecho: sacarla.", 0.6, 0.9, 0.6)
		GameTooltip:Show()
	end)
	f:SetScript("OnClick", function(self, tecla)
		GameTooltip:Hide()
		local K, L = G.Marcas, self.lista
		if tecla == "RightButton" then
			Z.sonar("quiebra")
			for _, e in ipairs(L) do K.Sacar(e.m) end
		elseif not L[1].m.hecha then
			Z.sonar("elegir")
			K.Elegir(L[1].m)
		end
	end)
	sellos[k] = f
	return f
end
local function dondeCae(x, y) -- en el mapa que está puesto: adentro; con OpenMap, también lo de al lado
	return x and (openmap() or x >= 0 and x <= 1 and y >= 0 and y <= 1)
end
local function pintarCamino(T)
	local c = WorldMapFrame:GetCanvas()
	if not camino then
		camino = G.Limpio.Mio(CreateFrame("Frame", nil, c))
		camino:SetFrameStrata("HIGH")
		camino:SetFrameLevel(2985)
		camino:EnableMouse(false)
		camino:SetPoint("TOPLEFT")
		camino.lista = {}
		-- caminando con el mapa abierto, los puntos se acortan
		local va = 0
		camino:SetScript("OnUpdate", function(_, dt)
			va = va + dt
			if va < 0.3 then return end
			va = 0
			pintarCamino(select(2, G.Marcas.Lista()))
		end)
	end
	local e, m, x, y = T, G.Marcas.Yo()
	local x1, y1, x2, y2
	if e and m then
		x1, y1 = llevar(m, x / 100, y / 100)
		x2, y2 = llevar(e.m.mapa, e.m.x / 100, e.m.y / 100)
	end
	local si = dondeCae(x1, y1) and dondeCae(x2, y2)
	camino:SetShown(si and true or false)
	if not si then return end
	local escala = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
	local w, h = c:GetWidth() * escala, c:GetHeight() * escala
	camino:SetScale(1 / math.max(0.05, escala))
	camino:SetSize(w, h)
	G.Marcas.Camino(camino, camino.lista, x1 * w, y1 * h, x2 * w, y2 * h, 13, 7, 22)
end
local cayendo -- la marca recién puesta desde el mapa: entra con su golpe
local function pintarMarcas()
	local T, sigue = {}, nil
	if not (puesto and (puesto.territorios or puesto.recorrido)) then T, sigue = G.Marcas.Lista() end
	local n, por = 0, {}
	for _, e in ipairs(T) do
		local x, y = llevar(e.m.mapa, e.m.x / 100, e.m.y / 100)
		local ya
		for k = 1, n do if por[k][1].n == e.n and math.abs(por[k][1].m.x - e.m.x) < 0.3 and por[k][1].m.mapa == e.m.mapa then ya = por[k] end end
		if ya then
			ya[#ya + 1] = e
			ya.sigue = ya.sigue or e.sigue
		elseif dondeCae(x, y) then
			n = n + 1
			por[n] = { e, x = x, y = y, sigue = e.sigue or puesto ~= nil and G.Marcas.Buscar(puesto) == e.m }
		end
	end
	local lejos = WorldMapFrame:GetMapID() and (C_Map.GetMapInfo(WorldMapFrame:GetMapID()) or {}).mapType
	for k = 1, n do
		local f, L = hacerSelloMapa(k), por[k]
		f.lista = L
		f:Tam(lejos and lejos < 3 and not openmap() and 26 or 34)
		f:SetFrameLevel(2990 + (L.sigue and 60 or n - k))
		clavar(f, L.x * 100, L.y * 100)
		local m = L[1].m
		if cayendo == m then
			cayendo = nil
			f:Caer(m.icono, L[1].n, L.sigue)
		else f:Poner(m.icono, m.hecha and "hecha" or "puesta", L[1].n, L.sigue) end
	end
	for k = n + 1, #sellos do sellos[k]:Hide() end
	if sigue or camino then pintarCamino(sigue) end
end
-- El punto del mapa que está bajo el cursor: { mapa, x, y, zona }. De lejos, el de la zona que se está apuntando.
local function bajoElCursor()
	local id, OM = WorldMapFrame:GetMapID(), openmap()
	if OM then
		local ok, u, v = pcall(OM.CursorPosition)
		local z = ok and u and OM.MapAt(u, v)
		local x, y
		if z then x, y = OM.MapFromWorld(z, u, v) end
		return x and { mapa = z, x = x * 100, y = y * 100, zona = nombreMapa(z) } or nil
	end
	local ok, x, y = pcall(WorldMapFrame.GetNormalizedCursorPosition, WorldMapFrame)
	if not (ok and x and id) or x < 0 or x > 1 or y < 0 or y > 1 then return end
	if ((C_Map.GetMapInfo(id) or {}).mapType or 0) < 3 then
		local z = C_Map.GetMapInfoAtPosition(id, x, y)
		if not z or z.mapID == id or (z.mapType or 0) < 3 then return end
		local a, b, c, d = C_Map.GetMapRectOnMap(z.mapID, id)
		if not a or b <= a then return end
		id, x, y = z.mapID, (x - a) / (b - a), (y - c) / (d - c)
	end
	return { mapa = id, x = x * 100, y = y * 100, zona = nombreMapa(id) }
end
local function conAlt()
	local s = WorldMapFrame.ScrollContainer
	if not s or sombraSello then return end
	-- con Alt apretado, el círculo acompaña al cursor
	local f = G.Limpio.Mio(CreateFrame("Frame", nil, s))
	sombraSello = f
	f:SetFrameStrata("HIGH")
	f:SetFrameLevel(ENCIMA + 150)
	f:SetSize(1, 1)
	f:EnableMouse(false)
	f.hueco = Z.pieza(f, "hueco", 34, "OVERLAY")
	f.hueco:SetVertexColor(Z.hex("FFD860"))
	f.hueco:Hide()
	f:SetScript("OnUpdate", function(self)
		local si = IsAltKeyDown() and s:IsMouseOver()
		self.hueco:SetShown(si)
		if not si then return end
		local x, y = GetCursorPosition()
		local e = self:GetEffectiveScale()
		self:ClearAllPoints()
		self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / e, y / e)
	end)
	local toma
	s:HookScript("OnMouseDown", function(_, tecla)
		toma = tecla == "LeftButton" and IsAltKeyDown() and bajoElCursor() or nil
		if toma then toma.cx, toma.cy = GetCursorPosition() end
	end)
	s:HookScript("OnMouseUp", function()
		local l = toma
		toma = nil
		if not l then return end
		local x, y = GetCursorPosition()
		if math.abs(x - l.cx) + math.abs(y - l.cy) > 8 then return end -- arrastró el mapa
		l.icono = "Interface\\Icons\\INV_Misc_Map_01"
		G.DejarMarca(l)
	end)
end
-- pone una marca y la muestra caer en el mapa
function G.DejarMarca(l)
	if G.Marcas.Buscar(l) then return end
	Z.sonar("sello")
	local m = G.Marcas.Poner(l)
	cayendo = m
	ubicar()
	cayendo = nil
end
-- la pone, o la saca si ya estaba
function G.Marcador(l)
	local m = G.Marcas.Buscar(l)
	if not m then return G.DejarMarca(l) end
	Z.sonar("quiebra")
	G.Marcas.Sacar(m)
end
G.NombreMapa = nombreMapa
-- cada marca lleva el dibujo de lo que hay ahí: bolsa, un vendedor; la profesión, su instructor; pergamino, quien vende una receta; signo, una misión. Sin dato, un mapa
local function dibujar(t, cual)
	t:SetTexture(cual or "Interface\\Icons\\INV_Misc_Map_01")
	if tostring(cual):find("GrimorioDeOro", 1, true) then t:SetTexCoord(0, 1, 0, 1) else t:SetTexCoord(0.07, 0.93, 0.07, 0.93) end
end
local function hacerPin()
	if pin or not (WorldMapFrame and WorldMapFrame.GetCanvas) then return end
	pin = nuevoBoton(30, 3000)
	pin.icono = Z.icono(pin, 24, 3, 3)
	pin.luz = Z.imagen(pin, "Interface\\Buttons\\UI-ActionButton-Border", "OVERLAY")
	pin.luz:SetBlendMode("ADD")
	pin.luz:SetPoint("CENTER")
	pin.luz:SetSize(54, 54)
	pin.caja = Z.dialogo(pin, 100, 58, true)
	pin.caja:EnableMouse(false)
	pin.caja.a = Z.sombra(Z.en(pin.caja, 10, 7, 14, Z.ORO, "LEFT", 270))
	pin.caja.b = Z.sombra(Z.en(pin.caja, 10, 25, 12, "FFFFFF", "LEFT", 270))
	pin.caja.c = Z.sombra(Z.en(pin.caja, 10, 40, 12, "B8E8A0", "LEFT", 270))
	-- las ondas del minimapa cuando alguien marca un lugar: salen del punto unos segundos, para encontrarlo de un vistazo
	pin.ondas = {}
	for k = 1, 2 do
		pin.ondas[k] = Z.imagen(pin, "Interface\\Minimap\\UI-Minimap-Ping-Expand", "BACKGROUND")
		pin.ondas[k]:SetBlendMode("ADD")
		pin.ondas[k]:SetPoint("CENTER")
		pin.ondas[k]:SetAlpha(0)
	end
	pin:SetScript("OnUpdate", function(self)
		local si, va = G.Animar.Prendido(), GetTime() - (self.desde or 0)
		self.luz:SetAlpha(si and 0.55 + 0.35 * math.sin(GetTime() * 4) or 0.8)
		for k, o in ipairs(self.ondas) do
			local t = (va - (k - 1) * 0.55) / 1.1
			local q = t % 1
			if si and t >= 0 and t < 6 then
				o:SetSize(40 + 130 * q, 40 + 130 * q)
				o:SetAlpha(math.min(1, 5 * q, 1.6 * (1 - q)))
			else o:SetAlpha(0) end
		end
	end)
	pin:SetScript("OnEnter", function(self)
		if not puesto then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(puesto.quien or puesto.zona, 1, 0.82, 0)
		G.CL("Se va al cerrar el mapa. Para que quede, usá \"Dejar marca\".", 1, 1, 1, true)
		GameTooltip:Show()
	end)
	hooksecurefunc(WorldMapFrame, "OnMapChanged", function()
		crecer(WorldMapFrame:GetMapID())
		ubicar()
	end)
	if WorldMapFrame.ScrollContainer then
		WorldMapFrame.ScrollContainer:HookScript("OnMouseDown", function() -- un clic apura las medallas
			for _, e in ipairs(tela and tela.lista or {}) do
				if e.z.bueno and G.Animar.Moviendo(e.f.num) then
					G.Animar.Cortar(e.f.num)
					medalla(e.f, 1)
				end
			end
		end)
	end
	if WorldMapFrame.OnCanvasScaleChanged then hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", function() ubicar() end) end
	conAlt()
	-- con OpenMap, acercarse no siempre cambia el mapa de abajo: avisa él cuando se mueve la vista
	if OpenMapAPI and OpenMapAPI.RegisterCallback then
		local yo = {}
		pcall(OpenMapAPI.RegisterCallback, yo, "OpenMap_StitchedChanged", function() if puesto then ubicar() end end)
		pcall(OpenMapAPI.RegisterCallback, yo, "OpenMap_ViewChanged", function() if puesto and puesto.territorios and deCerca(puesto.territorios) ~= puesto.cerca then ubicar() end end)
	end
	WorldMapFrame:HookScript("OnShow", function() ubicar() end)
	WorldMapFrame:HookScript("OnHide", function(self)
		if self:IsShown() then return end -- se escondió toda la interfaz, no el mapa
		C_Timer.After(0, function()
			if self:IsShown() then return end
			G.QuitarMarca()
			local si = vuelve
			vuelve = nil
			if si then G.Junto.Regresar() end
		end)
	end)
end
-- la barra de abajo del mapa: qué se está viendo, y qué se puede hacer
local function hacerBarra()
	if barra or not WorldMapFrame then return end
	local donde = WorldMapFrame.ScrollContainer or WorldMapFrame
	barra = Z.dialogo(WorldMapFrame, 560, 62, true)
	barra:SetFrameStrata("HIGH")
	barra:SetFrameLevel(ENCIMA + 200)
	barra:SetPoint("BOTTOM", donde, "BOTTOM", 0, 14)
	barra.icono = Z.icono(barra, 34, 14, 14)
	barra.t = Z.sombra(Z.en(barra, 58, 13, 14, Z.ORO, "LEFT", 222))
	barra.d = Z.sombra(Z.en(barra, 58, 33, 11, "FFFFFF", "LEFT", 222))
	barra.marca = Z.boton(barra, 350, 19, 112, 24, "Dejar marca", nil, function() if puesto and puesto.x then G.Marcador(puesto) end end, 11)
	Z.ayuda(barra.marca, "Tus marcas", "Queda en tu mapa hasta que la cumplas o la saques.")
	barra.vuelve = Z.boton(barra, 468, 19, 78, 24, "Volver", nil, function()
		vuelve = true
		if InCombatLockdown() then return end
		if HideUIPanel then HideUIPanel(WorldMapFrame) end
		if WorldMapFrame:IsShown() then pcall(ToggleWorldMap) end
	end, 11)
	Z.ayuda(barra.vuelve, "Volver al libro", "Cierra el mapa. Con Escape pasa lo mismo.")
	-- el ojo: trae de vuelta los íconos del juego y de los demás add-ons
	barra.ojo = Z.boton(barra, 0, 19, 104, 24, "Ver todo", nil, function()
		if puesto then
			puesto.todo = not puesto.todo
			ubicar()
		end
	end, 11)
	barra.ojo.d = Z.imagen(barra.ojo, Z.ARTE .. "Ojo.tga", "OVERLAY")
	barra.ojo.d:SetSize(18, 18)
	barra.ojo.d:SetPoint("LEFT", 8, 0)
	barra.ojo.corre = 11
	barra.ojo.t:SetPoint("CENTER", 11, 0.5)
	Z.ayuda(barra.ojo, "Ver todo", "Muestra u oculta los demás íconos del mapa. Al cerrarlo, todo queda como estaba.")
	-- qué quiere decir cada color
	barra.c = {}
	for k = 1, 3 do
		local t = barra:CreateTexture(nil, "ARTWORK")
		t:SetSize(11, 11)
		t.t = Z.sombra(Z.en(barra, 0, 0, 11, "FFFFFF", "LEFT", 120))
		t.t:ClearAllPoints()
		t.t:SetPoint("LEFT", t, "RIGHT", 6, 0)
		barra.c[k] = t
	end
end
local COLORES = { { "Amistosa", COLOR.amiga }, { "Neutral", COLOR.neutral }, { "Peligrosa", COLOR.enemiga } }
local function ponerBarra(id)
	if not barra then return end
	barra:SetShown(puesto ~= nil)
	if not puesto then return end
	local Zs, T = puesto.zonas, puesto.territorios or puesto.recorrido
	barra.vuelve:ClearAllPoints()
	barra.vuelve:SetPoint("RIGHT", barra, "RIGHT", -14, 0)
	barra.ojo:ClearAllPoints()
	barra.ojo:SetPoint("RIGHT", barra.vuelve, "LEFT", -6, 0)
	barra.ojo:Poner(puesto.todo and "Esconder" or "Ver todo")
	barra.ojo.d:SetTexCoord(puesto.todo and 0.5 or 0, puesto.todo and 1 or 0.5, 0, 1)
	barra.marca:ClearAllPoints()
	barra.marca:SetPoint("RIGHT", barra.ojo, "LEFT", -6, 0)
	barra:SetWidth(620)
	for _, t in ipairs({ barra.t, barra.d }) do
		t.ancho = T and 350 or 232
		t:SetWidth(t.ancho)
	end
	dibujar(barra.icono, puesto.icono)
	Z.nombre(barra.t, puesto.quien or puesto.zona, 14)
	barra.marca:SetShown(not T)
	barra:SetHeight(puesto.territorios and not puesto.cerca and 78 or 62)
	for k, t in ipairs(barra.c) do
		t:SetShown(puesto.territorios ~= nil and not puesto.cerca)
		t.t:SetShown(puesto.territorios ~= nil and not puesto.cerca)
		local q = COLORES[k]
		t:SetColorTexture(q[2][1], q[2][2], q[2][3], 1)
		t.t:SetText(q[1])
		t:SetPoint("TOPLEFT", 58 + (k - 1) * 100, -54)
	end
	if puesto.recorrido then return barra.d:SetText(puesto.dice) end
	if T then
		local z = puesto.cerca
		if z then
			Z.nombre(barra.t, puesto.quien .. " en " .. z.nombre, 14)
			local n = #rinconesDe(z)
			barra.d:SetText(n > 1 and "Los círculos son los " .. (n == 3 and "tres" or "dos") .. " rincones con más." or z.n .. " lugares donde puede salir.")
			return
		end
		local L, que = mejores(T)
		local N = nombresDe(L)
		local _, otra = facciones()
		Z.nombre(barra.t, puesto.quien .. (que == 3 and ": más adelante" or que == 4 and ": lejos de los tuyos" or ": por dónde empezar"), 14)
		for k, n in ipairs(N) do N[k] = k .. ". " .. n end
		local dice = table.concat(N, "   ")
		if que == 3 then Z.mejor(barra.d, "Todavía te quedan grandes: " .. dice, dice)
		elseif que == 4 then Z.mejor(barra.d, "Son zonas de " .. otra .. ": " .. dice, dice)
		else Z.mejor(barra.d, dice, table.concat(N, "  ")) end
		return
	end
	local n = Zs and Zs[puesto.k]
	local coords = string.format(" (%.0f, %.0f)", puesto.x, puesto.y)
	barra.d:SetText(not Zs and puesto.zona .. coords or nombreMapa(n.mapa) .. (n.n > 1 and ". Anda por la parte pintada." or coords .. "."))
	barra.marca:Poner(G.Marcas.Buscar(puesto) and "Sacar la marca" or "Dejar marca")
end
-- ---- una criatura: por dónde anda, y un cartel donde hay más juntas
-- Cada lugar es una mancha grande del tamaño del mapa y no de la pantalla: de cerca se juntan en una sola parte pintada y de lejos se achican con la zona.
-- Son lugares aproximados (los datos vienen en casilleros), así que no se marca ninguno suelto como si fuera exacto.
local ANCHO_MANCHA, PINTURA = 0.13, 0.72
-- Muy de cerca una sola mancha llenaba la pantalla: desde que ocupa casi la mitad de lo que se ve, se aclara de a poco, y queda apenas teñido.
local MUCHO, APENAS = 0.45, 0.2
local function pinturaDe(ancho)
	local s = WorldMapFrame.ScrollContainer
	local vista = s and math.min(s:GetWidth(), s:GetHeight()) or 0
	local escala = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
	if vista <= 0 then return PINTURA end
	return PINTURA * math.max(APENAS, math.min(1, MUCHO * vista / math.max(1, ancho * escala)))
end
local function nivelTexto(a, b) return a and "Nivel " .. (a == b and a or a .. " a " .. b) or nil end
local function queSuelta(l) 
	local n = l.id and (C_Item.GetItemInfo(l.id) or G.Juego.Ficha(l.id))
	return n and (l.como or "Suelta: ") .. n or nil
end
local function pintarCriatura(z)
	local ancho, alto = tela and tela:GetWidth() or 0, tela and tela:GetHeight() or 0
	local x0, y0, x1, y1
	if z then
		x0, y0 = llevar(z.mapa, 0, 0)
		x1, y1 = llevar(z.mapa, 1, 1)
	end
	local P = x0 and x1 and puntosDe(z.puntos) or {}
	local w = P[1] and ANCHO_MANCHA * (x1 - x0) * ancho or 0
	local pintura = pinturaDe(w)
	for k = 1, math.max(#P, #manchas) do
		local t, p = manchas[k], P[k]
		if p then
			if not t then
				t = Z.imagen(tela, Z.ARTE .. "Mancha.tga", "ARTWORK")
				t:SetVertexColor(1, 0.5, 0.1)
				manchas[k] = t
			end
			-- cuantas más se enciman, más tenue cada una: donde hay muchas queda más marcado, pero se sigue leyendo el mapa abajo
			local c = 0
			for _, q in ipairs(P) do if math.abs(p[1] - q[1]) < 6 and math.abs(p[2] - q[2]) < 9 then c = c + 1 end end
			t:SetAlpha(1 - (1 - pintura) ^ (1 / c ^ 0.55))
			t:SetSize(w, w)
			t:ClearAllPoints()
			t:SetPoint("CENTER", tela, "TOPLEFT", (x0 + (x1 - x0) * p[1] / 100) * ancho, -(y0 + (y1 - y0) * p[2] / 100) * alto)
			t:Show()
		elseif t then t:Hide() end
	end
end
-- el cartel de la criatura, pegado a la marca: quién es, de qué nivel y qué suelta
local function rotularPin(l, x, y)
	local f = pin.caja
	f:SetShown(l ~= nil)
	if not l then return end
	local T = {}
	T[1] = nivelTexto(l.a, l.b)
	T[#T + 1] = queSuelta(l)
	if #T < 2 then T[#T + 1] = l.zona end
	Z.nombre(f.a, l.quien, 14)
	f.b:SetText(T[1] or "")
	f.c:SetText(T[2] or "")
	local a, h = math.min(290, math.ceil(math.max(f.a:GetUnboundedStringWidth(), f.b:GetUnboundedStringWidth(), f.c:GetUnboundedStringWidth())) + 22), T[2] and 64 or 46
	f:SetSize(a, h)
	local escala = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
	local ancho, alto = tela:GetWidth() * escala, tela:GetHeight() * escala
	if y * alto > alto - 190 and not openmap() then correrBarra(4) end -- si vive bien abajo, la barra va arriba: el lugar queda para el cartel
	local T2 = {}
	T2[1] = lugarDeBarra(ancho, alto)
	local X, Y = buscarLugar(x * ancho, y * alto, 18, a, h, T2, openmap() and 1e6 or ancho, openmap() and 1e6 or alto)
	f:ClearAllPoints()
	f:SetPoint("TOPLEFT", pin, "CENTER", X, -Y)
end
function ubicar()
	local id = mapaVisto()
	if not (id and pin) then return end
	if not (puesto and (puesto.territorios or puesto.recorrido)) then hacerTela(false) end
	pintarTerritorios(id, puesto and puesto.territorios)
	pintarRecorrido(puesto and puesto.recorrido)
	local Zs = puesto and puesto.zonas
	pin:Hide()
	rotularPin()
	-- una criatura: se ve en el mapa de su zona y también alejándose, en el continente y en el mundo
	local z, x, y = Zs and Zs[puesto.k], nil, nil
	if z then x, y = llevar(z.mapa, puesto.x / 100, puesto.y / 100) end
	if x then hacerTela(0.45) end
	pintarCriatura(x and z.n > 1 and z)
	if x then
		dibujar(pin.icono, puesto.icono)
		clavar(pin, x * 100, y * 100)
		rotularPin(puesto, x, y)
	end
	-- si ya es una de tus marcas, alcanza con su sello
	if puesto and not Zs and puesto.x and puesto.mapa == id and not G.Marcas.Buscar(puesto) then dibujar(pin.icono, puesto.icono) clavar(pin, puesto.x, puesto.y) end
	pintarMarcas()
	ponerBarra(id)
	if tela and not tela:GetScript("OnUpdate") then vigilar() end
	G.Limpio.Poner(puesto and not puesto.todo and WorldMapFrame:IsShown())
end
-- saca lo que el libro estaba mostrando. Tus marcas no se tocan.
function G.QuitarMarca()
	puesto = nil
	terminarCrece()
	ubicar()
	G.Limpio.Poner(false)
	if barra then barra:Hide() end
end
-- Acerca el mapa hasta dejar el punto en el centro, si el mapa de esa zona se puede acercar. Cerca de un borde queda lo más al centro que da.
-- Hasta el doble de la zona entera: así se ve el punto y también dónde queda. La medida sale del tamaño de la zona y no de los topes del mapa,
-- porque otros add-ons los cambian (con OpenMap, el mínimo es el mundo entero y el máximo es una mancha).
local ACERCAR = 2
local function centrar()
	local s = puesto and WorldMapFrame and WorldMapFrame:IsShown() and WorldMapFrame:GetMapID() == puesto.mapa and WorldMapFrame.ScrollContainer
	if not (s and s.Child and s.SetPanTarget and s.SetZoomTarget and s.GetScaleForMaxZoom) then return end
	pcall(function()
		local ancho, alto = s.Child:GetSize()
		if not (ancho > 0 and alto > 0) then return end
		local entera = math.min(s:GetWidth() / ancho, s:GetHeight() / alto)
		local muchos = not puesto.x or puesto.zonas ~= nil and puesto.zonas[1].n > 1 -- muchos lugares: el mapa entero
		s:SetPanTarget(muchos and 0.5 or puesto.x / 100, muchos and 0.5 or puesto.y / 100)
		s:SetZoomTarget(math.min(s:GetScaleForMaxZoom(), entera * (muchos and 1 or ACERCAR)))
	end)
end
local function irA(id)
	if OpenWorldMap and not WorldMapFrame:IsShown() then pcall(OpenWorldMap, id)
	elseif WorldMapFrame then
		if not WorldMapFrame:IsShown() then pcall(ToggleWorldMap) end
		if WorldMapFrame.SetMapID then pcall(WorldMapFrame.SetMapID, WorldMapFrame, id) end
	end
	ubicar()
	C_Timer.After(0.15, centrar) -- recién abierto, el mapa todavía acomoda su tamaño
end
local function elegirZona(k)
	local z = puesto.zonas[k]
	local d = masDenso(puntosDe(z.puntos))
	puesto.k, puesto.mapa, puesto.zona, puesto.x, puesto.y = k, z.mapa, nombreMapa(z.mapa), d[1], d[2]
end
local mostrar
-- Abre el mapa en ese lugar y lo muestra. También territorios enteros: { quien, icono, territorios = { { mapa, nombre } } }. l: { quien, zona, x, y } o { quien, icono, zonas }. Devuelve si pudo.
function G.VerEnMapa(l)
	if not l then return false end
	if l.recorrido then
		if InCombatLockdown() then G.Decir("En combate no puedo abrir el mapa. " .. l.quien .. ".") return false end
		-- el mapa más chico donde entran todos: la zona, su continente o el mundo
		local zona, cont
		for _, q in ipairs(l.recorrido) do
			local c = (C_Map.GetMapInfo(q.mapa) or {}).parentMapID or MUNDO
			zona = zona == nil and q.mapa or zona == q.mapa and zona
			cont = cont == nil and c or cont == c and c or MUNDO
		end
		puesto = { mapa = zona or cont, quien = l.quien, icono = l.icono, recorrido = l.recorrido, dice = l.dice }
		return mostrar(puesto.mapa)
	end
	if l.territorios then
		if InCombatLockdown() then G.Decir("En combate no puedo abrir el mapa. " .. l.quien .. ".") return false end
		-- si están todos en un continente, ese; si no, el mundo entero. Sin medidas del mundo, el continente del primero.
		local cont
		for _, z in ipairs(l.territorios) do
			z.grande = grande(z.mapa)
			local c = (C_Map.GetMapInfo(z.mapa) or {}).parentMapID
			cont = cont == nil and c or cont == c and c or MUNDO
		end
		if cont == MUNDO then for _, z in ipairs(l.territorios) do
			local c = (C_Map.GetMapInfo(z.mapa) or {}).parentMapID
			if not (c and enMundo(c)) then cont = (C_Map.GetMapInfo(l.territorios[1].mapa) or {}).parentMapID break end
		end end
		puesto = { mapa = cont, quien = l.quien, icono = l.icono, territorios = l.territorios }
		return mostrar(cont)
	end
	local donde = l.zonas and (l.quien or "") or (l.quien and l.quien .. ": " or "") .. l.zona .. string.format(" (%.1f, %.1f)", l.x, l.y)
	if InCombatLockdown() then G.Decir("En combate no puedo abrir el mapa. " .. donde .. ".") return false end
	local id = l.zonas and l.zonas[1].mapa or l.mapa or mapaDe(l.zona)
	if not id then G.Decir("No encontré esa zona en el mapa. " .. donde .. ".") return false end
	puesto = { mapa = id, x = l.x, y = l.y, quien = l.quien, zona = l.zona, zonas = l.zonas, icono = l.icono, id = l.id, a = l.a, b = l.b, como = l.como, clave = l.clave, para = l.para, t = l.t, precio = l.precio, tenia = l.tenia }
	if l.zonas then elegirZona(1) end
	return mostrar(id)
end
function mostrar(id)
	hacerPin()
	hacerBarra()
	-- el libro se cierra para que se vea el mapa, y vuelve donde estaba al cerrarlo
	local libro = G.Libro.Ventana()
	vuelve = vuelve or G.Libro.Abierto()
	if libro then libro:Hide() end
	vista[1] = nil
	irA(id)
	-- el mapa aparece de a poco, y la marca se apoya en su lugar
	local s = WorldMapFrame and WorldMapFrame.ScrollContainer
	if s then G.Animar.Ir("mapa", 0.2, function(t) s:SetAlpha(t) end) end
	if pin then
		pin.desde = GetTime() + 0.3
		G.Animar.Ir(pin, 0.25, function(t)
			pin.agranda = 1.6 - 0.6 * t
			if pin.clavo and pin:IsShown() then clavar(pin, pin.clavo[1], pin.clavo[2]) end
		end, G.Animar.rebota, 0.12)
	end
	if puesto.territorios then caenMedallas() end
	Z.sonar("marca")
	return true
end
function G.MarcaPuesta() return puesto end
-- para la autoprueba: qué territorios tienen forma, y dónde caen los continentes en el mapa del mundo
function G.RevisarTerritorios(T)
	local L = {}
	for k, z in ipairs(T) do
		local F, c = G.Formas[z.mapa], (C_Map.GetMapInfo(z.mapa) or {}).parentMapID
		local r = c and enMundo(c)
		L[k] = z.nombre .. " · " .. (F and (r and string.format("%.3f %.3f %.3f %.3f", unpack(r)) or "sin medida del mundo") or "SIN FORMA")
	end
	return L
end
-- tus marcas y el Alt + clic tienen que andar en el mapa desde que entrás, sin haber abierto el libro
function G.PrepararMapa() if WorldMapFrame then hacerPin() end end
-- cambiaron tus marcas: si el mapa está a la vista, se ve
function G.UbicarMapa() if WorldMapFrame and WorldMapFrame:IsShown() then hacerPin() ubicar() end end
-- si abrís el libro vos, ya no hace falta que vuelva solo
function G.NoVuelve() vuelve = nil end

-- ---- dónde sale cada cosa (Recursos.lua)
local MINIMO = 15 -- con menos lugares, la zona no se pinta: no vale el viaje
local DE = { ["Herboristería"] = "h", ["Minería"] = "m", ["Pesca"] = "f" }
local memoria = {}
-- los lugares de ese objeto en cada zona, sin repetir: { [mapa] = { cuántos, textos, los vio alguien en Forever } }, y el nombre si sale de una sola cosa
local function buscar(id, prof)
	local clave = id .. prof
	if memoria[clave] == nil then
		local T, nombre, uno = {}, nil, nil
		for _, N in ipairs(G.Recursos) do
			local lo = false
			if N[1] == DE[prof] then for _, i in ipairs(N[4]) do lo = lo or i == id end end
			if lo then
				uno = uno or N[2]
				nombre = nombre == nil and N[2] or nombre and nombre == N[2] and nombre or false
				for m, z in pairs(N[5]) do
					local a = T[m] or { 0, {}, false, {} }
					T[m] = a
					for k = 1, 2 do
						for q in z[k]:gmatch("...") do
							if not a[4][q] then a[4][q], a[1], a[2][#a[2] + 1] = true, a[1] + 1, q end
							if k == 1 then a[3] = true end
						end
					end
				end
			end
		end
		for _, a in pairs(T) do a[2], a[4] = table.concat(a[2]), nil end
		memoria[clave] = next(T) and { T, nombre or nil, uno } or false
	end
	return memoria[clave]
end
-- Las zonas donde hay vetas, plantas o bancos de peces que dan ese objeto; nada si no se sabe dónde están. "texto": dónde lo recomienda el libro.
-- Para buscar un recurso se muestran las zonas enteras, y al acercarse, por qué partes sale.
function G.DondeSeJunta(id, prof, texto)
	local e = C_Map and C_Map.GetMapInfo and buscar(id, prof)
	if not e then return end
	local L, tope = {}, 0
	for m, z in pairs(e[1]) do
		local n = nombreMapa(m)
		if n ~= "" then
			L[#L + 1] = { mapa = m, n = z[1], lugares = z[2], visto = z[3], nombre = n, tipo = DE[prof] }
			tope = math.max(tope, z[1])
		end
	end
	-- si en ninguna hay tantos, las que más tienen. La que nombra el texto queda siempre
	for k = #L, 1, -1 do
		if L[k].n < math.min(MINIMO, tope * 0.5) and not (texto and texto:find(L[k].nombre, 1, true)) then table.remove(L, k) end
	end
	if #L == 0 then return end
	table.sort(L, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.mapa < b.mapa end)
	mejores(L)
	return { quien = e[2] or C_Item.GetItemInfo(id) or e[3], icono = C_Item.GetItemIconByID(id), territorios = L }
end
-- Hasta tres zonas donde sale y a las que ya podés ir, las mismas que numera el mapa. Falso si todas te quedan grandes; nada si no se sabe dónde sale.
-- "igual": también las que te quedan grandes o son de la otra facción, para decir dónde sale aunque todavía no convenga
function G.ZonasDeTuNivel(id, prof, igual)
	local d = G.DondeSeJunta(id, prof)
	if not d then return end
	local L, que = mejores(d.territorios)
	if #L == 0 then return end
	if que > 2 and not igual then return false end
	local N = nombresDe(L)
	if igual then return #N > 1 and table.concat(N, ", ", 1, #N - 1) .. " o " .. N[#N] or N[1] end
	return table.concat(N, ", ") .. (que == 2 and " (zona de nivel más alto)" or "")
end
-- Los territorios que recomienda el libro para un tramo de la profesión, tal como están escritos ahí
-- Cuántas vetas o plantas de tu nivel hay en ese mapa; las que ya no suben puntos no cuentan.
local TIPO = { ["Minería"] = "m", ["Herboristería"] = "h" }
local function cuantasHay(prof, s, mapa)
	local n = 0
	for _, x in ipairs(TIPO[prof] and G.Recursos or {}) do
		local P = x[1] == TIPO[prof] and x[3] <= s and x[3] + 100 > s and x[5][mapa]
		if P then n = n + (#P[1] + #P[2]) / 3 end
	end
	return n > 0 and n or nil
end
function G.DondeSubir(prof, s, texto)
	local L, vistos = {}, {}
	for t in ((texto or ""):gsub(" [oy] ", ", ") .. ", "):gmatch("(.-), ") do
		local m = mapaDe(t) or mapaDe((t:gsub("^Los canales de ", "")))
		if m and not vistos[m] then
			vistos[m] = true
			L[#L + 1] = { mapa = m, nombre = nombreMapa(m), peso = cuantasHay(prof, s, m), tipo = TIPO[prof] }
		end
	end
	return #L > 0 and { quien = "Para subir " .. prof, icono = "Interface\\Icons\\" .. G.IconoProf[prof], territorios = L } or nil
end
-- de qué nivel es, por lo que suelta: para las misiones, que no lo dicen
local function nivelDe(quien, zona)
	local a, b
	for _, f in pairs(G.Fuentes) do for _, k in ipairs({ "d", "s" }) do for _, d in ipairs(f[k] or {}) do
		if d[4] == quien and d[1] == zona and d[2] > 0 then a, b = math.min(a or 99, d[2]), math.max(b or 0, d[3]) end
	end end end
	return a, b
end
-- La guarida de quien lo suelta; "quien" y "zona" como figuran en los datos. a, b: de qué nivel a qué nivel. como: qué se le saca, si no es "Suelta"
function G.DondeVive(quien, zona, id, a, b, como)
	local m = not G.EsMazmorra[zona] and G.Guaridas and mapaDe(zona)
	local t = m and G.Guaridas[m] and G.Guaridas[m][quien]
	if not t then return end
	if not (a and a > 0) then a, b = nivelDe(quien, zona) end
	local p = #t == 2 and puntosDe(t)[1] or {}
	return { quien = G.Quien(quien), icono = id and C_Item.GetItemIconByID(id), zona = nombreMapa(m), x = p[1], y = p[2], id = id, a = a, b = b, como = como,
		zonas = { { mapa = m, n = #t / 2, puntos = t, nombre = zona } } }
end
