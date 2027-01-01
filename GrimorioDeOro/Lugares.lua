-- Los lugares: de un nombre a su punto, por dónde sale cada cosa, qué zona conviene. Y el mapa del juego, que se abre o recibe tus marcas solo si lo pedís.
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
-- a quién ir, dicho con la duda si la hay
function G.AQuien(l) return (l.duda and "Probá con " or "") .. (l.quien or l.zona) end
-- "Stuart Fleming, Los Humedales (8.1, 58.4)": quién, zona, x, y. Si no trae coordenadas, nada.
function G.Lugar(s)
	local antes, x, y = (s or ""):match("^(.-) %((%d[%d%.]*), (%d[%d%.]*)%)")
	if not antes then return end
	local quien, zona = antes:match("^(.*), ([^,]+)$")
	if not zona then quien, zona = nil, antes end
	local duda -- "probá con": no es seguro que la enseñe. El nombre queda limpio para el mapa, y la duda se dice al lado
	if quien then quien, duda = quien:gsub("^[Pp]robá con ", "") end
	return { quien = quien, zona = zona, x = tonumber(x), y = tonumber(y), duda = duda == 1 or nil }
end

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
G.PuntosDe, G.MasDenso, G.NombreMapa = puntosDe, masDenso, nombreMapa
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
G.MejoresZonas = mejores
local COLOR = { amiga = { 0.25, 0.85, 0.32 }, neutral = { 1, 0.8, 0.18 }, enemiga = { 0.95, 0.22, 0.16 } }
local function facciones() return G.esHorda and "la Horda" or "la Alianza", G.esHorda and "la Alianza" or "la Horda" end
-- lo que se dice de una zona: cuánto hay, si te molestan y quién tiene pueblo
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
-- el color de una zona, de quién es y si te molestan
function G.SobreZona(mapa)
	local n = G.ZonaRecoleccion[mapa]
	return COLOR[G.ColorDeZona(mapa, G.esHorda) or "neutral"], porQueColor(mapa), n and queMolesta(n) or nil
end
function G.CosaDeZona(tipo) return NOMBRES[tipo or ""] or NOMBRES.h end
-- ---- de cerca: por qué partes de la zona sale, en manchas de un solo color, y los tres rincones donde hay más juntos
local COLUMNAS, FILAS, ANCHO_CALOR = 48, 32, 4
local JUNTAS = 2.76 -- cuánto se enciman las manchas de casilleros vecinos: con eso el color no se acumula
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
G.GrillaDe, G.RinconesDe, G.GRILLA = grilla, rinconesDe, { COLUMNAS, FILAS, ANCHO_CALOR / COLUMNAS, JUNTAS }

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
-- si todos esos territorios te quedan grandes, desde qué nivel son: ", de nivel 40 o más"
function G.DeNivel(texto)
	local d, menor = G.DondeSubir("Pesca", 0, texto), nil
	for _, z in ipairs(d and d.territorios or {}) do
		if not grande(z.mapa) then return "" end
		menor = math.min(menor or 99, G.ZonaRecoleccion[z.mapa][1])
	end
	return menor and ", de nivel " .. menor .. " o más" or ""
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

-- ---- el mapa del juego (la M). El libro no lo toca: ni esconde lo de los demás ni dibuja nada, salvo tus marcas si tildás "Con mis marcas"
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
-- pone algo en el mapa a un tamaño fijo en pantalla, aunque el mapa se acerque
local function clavar(f, x, y)
	local c = f:GetParent()
	local escala = WorldMapFrame.GetCanvasScale and WorldMapFrame:GetCanvasScale() or 1
	f.clavo = { x, y }
	local e = math.max(0.05, escala)
	f:SetScale(1 / e)
	f:ClearAllPoints()
	f:SetPoint("CENTER", c, "TOPLEFT", c:GetWidth() * x / 100 * e, -c:GetHeight() * y / 100 * e)
	f:Show()
end
local ubicar
-- tus marcas en ese mapa (Marcas.lua): los sellos con su número, el camino de puntos hasta la que seguís, y Alt + clic para dejar una
local sellos, camino, sombraSello = {}, nil, nil
local function nombresEn(L) -- qué hay en ese sitio, para el cartelito
	local K, T = G.Marcas, {}
	for _, e in ipairs(L) do T[#T + 1] = K.Nombre(e.m) .. " · " .. K.Para(e.m) end
	return T
end
local function hacerSelloMapa(k)
	local f = sellos[k]
	if f then return f end
	f = Z.lacre(WorldMapFrame:GetCanvas(), nil, nil, 34, "FFD860")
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
		camino = CreateFrame("Frame", nil, c)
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
	if G.PJ.enElJuego then T, sigue = G.Marcas.Lista() end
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
			por[n] = { e, x = x, y = y, sigue = e.sigue }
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
	local f = CreateFrame("Frame", nil, s)
	sombraSello = f
	f:SetFrameStrata("HIGH")
	f:SetFrameLevel(9150)
	f:SetSize(1, 1)
	f:EnableMouse(false)
	f.hueco = Z.pieza(f, "hueco", 34, "OVERLAY")
	f.hueco:SetVertexColor(Z.hex("FFD860"))
	f.hueco:Hide()
	f:SetScript("OnUpdate", function(self)
		local si = G.PJ.enElJuego and IsAltKeyDown() and s:IsMouseOver()
		self.hueco:SetShown(si)
		if not si then return end
		local x, y = GetCursorPosition()
		local e = self:GetEffectiveScale()
		self:ClearAllPoints()
		self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / e, y / e)
	end)
	local toma
	s:HookScript("OnMouseDown", function(_, tecla)
		toma = G.PJ.enElJuego and tecla == "LeftButton" and IsAltKeyDown() and bajoElCursor() or nil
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
function ubicar()
	if WorldMapFrame and WorldMapFrame:IsShown() then pintarMarcas() end
end
local preparado
local function preparar() -- recién cuando pedís las marcas ahí
	if preparado or not (WorldMapFrame and WorldMapFrame.GetCanvas) then return end
	preparado = true
	hooksecurefunc(WorldMapFrame, "OnMapChanged", function() ubicar() end)
	if WorldMapFrame.OnCanvasScaleChanged then hooksecurefunc(WorldMapFrame, "OnCanvasScaleChanged", function() ubicar() end) end
	WorldMapFrame:HookScript("OnShow", function() ubicar() end)
	conAlt()
	if OpenMapAPI and OpenMapAPI.RegisterCallback then pcall(OpenMapAPI.RegisterCallback, {}, "OpenMap_StitchedChanged", function() ubicar() end) end
end
function G.PrepararMapa() if G.PJ.enElJuego then preparar() end end
-- cambiaron tus marcas: si el mapa del juego las lleva y está a la vista, se ve
function G.UbicarMapa() if preparado then ubicar() end end
function G.MarcasEnJuego(si)
	G.PJ.enElJuego = si or nil
	if si then preparar() end
	G.UbicarMapa()
end
-- Lo abre en la zona de ese lugar, y nada más. El libro se cierra para que se vea y vuelve donde estaba al cerrarlo.
local vuelve, mirando
function G.VerEnJuego(l)
	local quien = l and (l.quien or l.t)
	local donde = l and l.x and (quien and quien .. ": " or "") .. (l.zona or l.mapa and nombreMapa(l.mapa) or "") .. string.format(" (%.1f, %.1f)", l.x, l.y)
	if InCombatLockdown() then G.Decir("En combate no puedo abrir el mapa." .. (donde and " " .. donde .. "." or "")) return false end
	if not WorldMapFrame then return false end
	local id = l and (l.zonas and l.zonas[1].mapa or l.mapa or l.zona and mapaDe(l.zona)) or C_Map.GetBestMapForUnit("player")
	if donde and not (G.PJ.enElJuego and G.Marcas.Buscar(l)) then G.Decir(donde .. ".") end -- ahí no queda dibujado: va escrito
	if not mirando then
		mirando = true
		WorldMapFrame:HookScript("OnHide", function(self)
			if not vuelve or self:IsShown() then return end -- se escondió toda la interfaz, no el mapa
			C_Timer.After(0, function()
				if self:IsShown() then return end
				local si = vuelve
				vuelve = nil
				if si then G.Junto.Regresar() end
			end)
		end)
	end
	vuelve = vuelve or G.Libro.Abierto()
	local libro = G.Libro.Ventana()
	if libro then libro:Hide() end
	if OpenWorldMap and not WorldMapFrame:IsShown() then pcall(OpenWorldMap, id)
	else
		if not WorldMapFrame:IsShown() then pcall(ToggleWorldMap) end
		if id and WorldMapFrame.SetMapID then pcall(WorldMapFrame.SetMapID, WorldMapFrame, id) end
	end
	return true
end
-- si abrís el libro vos, ya no hace falta que vuelva solo
function G.NoVuelve() vuelve = nil end
