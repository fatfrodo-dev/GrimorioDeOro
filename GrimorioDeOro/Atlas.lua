-- El mapa pintado del libro: los dos continentes en un solo dibujo, a varios tamaños, con rueda, viajes, lápiz que pasa a tinta, nombres y marcas.
-- Vive en la hoja derecha y nunca toca el mapa del juego. Las medidas del dibujo ("u") están en Atlas_datos.lua; las de la hoja, en píxeles del libro.
local _, G = ...
local Z, A, P, CI = G.Piezas_, G.Animar, G.AtlasDatos, G.Ciudades
local M = {}
G.Atlas = M
local ARTE = Z.ARTE .. "Mapa\\"
M.ARTE = ARTE
local FELL, CURSIVA = Z.ARTE .. "Fell.ttf", Z.ARTE .. "FellItalica.ttf"
local MW, MH = 2960, 1900 -- el dibujo entero, en u
local TINTA_ROJA, MARRON = "9C1C10", "4A2C12"
-- La lámina en la hoja: de punta a punta abierta, y los dos dobleces. Plegada ocupa toda la hoja derecha, y junto al lomo asoma el canto de los paños doblados.
local C = { x0 = 33, y0 = 6, x1 = 1055, y1 = 500, px1 = 288.5, px2 = 544, canto = 20 }
M.CAJA = C
local AIRE = 14 -- del borde del papel al dibujo
local PLEGADA = { C.px2 + C.canto, C.y0 + AIRE, C.x1 - AIRE, C.y1 - AIRE }
local SINCANTO = { C.px2, PLEGADA[2], PLEGADA[3], PLEGADA[4] } -- mientras se dobla: toda la hoja derecha
local ABIERTA = { C.px1 + 10, C.y0 + AIRE, C.x1 - AIRE, C.y1 - AIRE }
M.PLEGADA, M.ABIERTA = PLEGADA, ABIERTA
-- El punto de la hoja que nunca se mueve: el medio de la lámina plegada. Al abrirla, el dibujo queda donde estaba y se ve más alrededor.
local RX, RY = (PLEGADA[1] + PLEGADA[3]) / 2, (PLEGADA[2] + PLEGADA[4]) / 2
local CERCA, LEJOS = 6.4, 0.178 -- cuántos píxeles mide una u, de lo más cerca a lo más lejos. El país no aguanta más sin verse borroso
local FINO = { 1.9, 2.3 } -- de qué tamaño a qué tamaño aparecen las láminas con el doble de detalle
-- Las ciudades se abren en medio del país cuando su plano ya se lee. Más cerca que CERCA solo quedan ellas, tapando toda la ventana: entre una cosa y la otra se pasa, nunca se queda ahí
local SUELTA = 70 -- cuántos píxeles se puede arrastrar fuera de la ciudad antes de salir al país

local raiz, mapa, eje, lienzo, letras, capa, grano
local v = { x = 2452, y = 876, s = 1.6 } -- qué u cae en el punto fijo, y a qué tamaño
M.v = v
local meta, ancla, viaje
local va, quiere, dejada -- a qué tamaño se está pasando solo; cuánto estaba de cerca la ciudad de la que se salió arrastrando; y cuál es, hasta que se la pierde de vista
local resto -- lo que el dibujo estaba corrido al tocar la rueda: se acomoda de a poco
local ven = PLEGADA -- lo que se ve ahora
local afuera = 1 -- lo que está fuera del paño plegado aparece de a poco al terminar de abrir
local niveles = {}

local function paso(x, a, b)
	local k = math.min(1, math.max(0, (x - a) / (b - a)))
	return k * k * (3 - 2 * k)
end
M.paso = paso
local function quieta(t) -- un dibujo que se mueve de a fracciones de píxel, sin saltar
	t:SetSnapToPixelGrid(false)
	t:SetTexelSnappingBias(0)
	return t
end
M.quieta = quieta
local function letra(p, tam, h, fuente)
	local t = p:CreateFontString(nil, "OVERLAY")
	if not t:SetFont(fuente or FELL, tam, "") then t:SetFont(STANDARD_TEXT_FONT, tam, "") end
	t:SetTextColor(Z.hex(h))
	return t
end

-- ---- de un lugar del juego a su lugar en el dibujo
local REF = {} -- por continente: una zona que ya se sabe dónde cae, para ubicar por medidas del mundo lo que no tiene zona propia, como una ciudad
for _, id in ipairs({ 1437, 1413 }) do REF[id] = P.ZONAS[id] end
local function mundo(id, x, y)
	local ok, cont, p = pcall(C_Map.GetWorldPosFromMapPos, id, CreateVector2D(x, y))
	if not (ok and cont and p) then return end
	local n, o = p:GetXY()
	return cont, n, o
end
-- x, y: de 0 a 100 en su mapa. Devuelve u, o nada si ese lugar no está en el dibujo
function M.Lugar(id, x, y)
	local U = P.ZONAS[id] or CI.D[id] and CI.D[id].u
	if U then return U[1] + U[3] * x / 100, U[2] + U[4] * y / 100 end
	local c, n, o = mundo(id, x / 100, y / 100)
	if not c then return end
	for ref, R in pairs(REF) do
		local c0, n0, o0 = mundo(ref, 0, 0)
		if c0 == c then
			local _, n1, o1 = mundo(ref, 1, 1)
			local a, b = R[1] + R[3] * (o - o0) / (o1 - o0), R[2] + R[4] * (n - n0) / (n1 - n0)
			if a > 0 and a < MW and b > 0 and b < MH then return a, b end
			return
		end
	end
end
-- la zona que hay en ese punto del dibujo, y dónde cae en ella: { mapa, x, y }
function M.Zona(ux, uy)
	local c = CI.Toda()
	if c then
		local x, y = CI.DeU(c, ux, uy)
		if x >= 0 and x <= 100 and y >= 0 and y <= 100 then return { mapa = c.id, x = x, y = y } end
	end
	local ref = ux > 1480 and 1437 or 1413
	local R, cont = REF[ref], (C_Map.GetMapInfo(ref) or {}).parentMapID
	local ok, a, b, c, d = pcall(C_Map.GetMapRectOnMap, ref, cont or 0)
	if not (ok and a and b > a) then return end
	local x, y = a + (b - a) * (ux - R[1]) / R[3], c + (d - c) * (uy - R[2]) / R[4]
	if x < 0 or x > 1 or y < 0 or y > 1 then return end
	local ok2, i = pcall(C_Map.GetMapInfoAtPosition, cont, x, y)
	local U = ok2 and i and P.ZONAS[i.mapID]
	if not U then return end
	return { mapa = i.mapID, x = math.min(100, math.max(0, (ux - U[1]) / U[3] * 100)), y = math.min(100, math.max(0, (uy - U[2]) / U[4] * 100)) }
end

-- ---- las láminas: el archivo se carga recién cuando esa parte entra en la vista
local function nivel(nombre, k)
	local f = CreateFrame("Frame", nil, lienzo)
	f:SetAllPoints()
	f:SetFrameLevel(lienzo:GetFrameLevel() + k)
	f.piezas = {}
	for _, d in ipairs(P.LAMINAS[nombre]) do
		local t = quieta(f:CreateTexture(nil, "BACKGROUND"))
		t.d = d
		t:SetPoint("TOPLEFT", d[2], -d[3])
		t:SetSize(d[4], d[5])
		f.piezas[#f.piezas + 1] = t
	end
	niveles[nombre] = f
end
local function alrededor(q) return v.x - (RX - ABIERTA[1] + q) / v.s, v.y - (RY - ABIERTA[2] + q) / v.s, v.x + (ABIERTA[3] - RX + q) / v.s, v.y + (ABIERTA[4] - RY + q) / v.s end
local function traer(f) -- con un margen, para que al pasear ya estén
	local a0, b0, a1, b1 = alrededor(90)
	for _, t in ipairs(f.piezas) do
		local d = t.d
		local si = d[2] < a1 and d[2] + d[4] > a0 and d[3] < b1 and d[3] + d[5] > b0
		if si and not t.puesta then
			t.puesta = true
			t:SetTexture(ARTE .. d[1] .. ".blp", "CLAMP", "CLAMP", "TRILINEAR")
			t:SetTexCoord(0, d[6], 0, d[7])
		elseif f.fina and t.puesta and not si then -- las de más detalle se sueltan al alejarse: en la memoria quedan solo las de acá
			local x0, y0, x1, y1 = alrededor(420)
			if d[2] > x1 or d[2] + d[4] < x0 or d[3] > y1 or d[3] + d[5] < y0 then
				t.puesta = nil
				t:SetTexture(nil)
			end
		end
		t:SetShown(si)
	end
end

local function soltar(f) -- de lejos no hace falta ninguna de las de más detalle
	for _, t in ipairs(f.piezas) do if t.puesta then t.puesta = nil t:SetTexture(nil) t:Hide() end end
end

-- ---- lápiz que pasa a tinta: la parte que el juego da por explorada lleva encima la tinta, recortada con la forma de esa parte
local ABRE = 1.12 -- un poco más grande que la forma del juego: sus bordes son blandos y sin esto quedan rendijas entre dos partes ya pisadas
local partes = {} -- [zona] = { [clave] = { cx, cy, r, piezas = { { t, m, d = { x0, y0, x1, y1 en u }, ... } } } }
M.partes = partes
local function recorte(marco, d, x0, y0, x1, y1, mascara, mx, my, mw, mh, despues)
	local t = quieta(marco:CreateTexture(nil, "ARTWORK", nil, despues and 1 or 0))
	if not despues then t:SetTexture(ARTE .. d[1] .. ".blp", "CLAMP", "CLAMP", "TRILINEAR") end
	t:SetTexCoord((x0 - d[2]) / d[4] * d[6], (x1 - d[2]) / d[4] * d[6], (y0 - d[3]) / d[5] * d[7], (y1 - d[3]) / d[5] * d[7])
	t:SetPoint("TOPLEFT", x0, -y0)
	t:SetSize(x1 - x0, y1 - y0)
	local m = marco:CreateMaskTexture()
	m:SetTexture(mascara, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	m:SetPoint("TOPLEFT", mx, -my)
	m:SetSize(mw, mh)
	t:AddMaskTexture(m)
	return t
end
local function pinta(q, cual, mascara, x, y, ancho, alto, fw, fh)
	for _, d in ipairs(P.LAMINAS[cual]) do
		-- las piezas del dibujo se pisan un poco: cada una llega hasta donde empieza la que sigue
		local x0, y0 = math.max(x, d[2]), math.max(y, d[3])
		local x1, y1 = math.min(x + ancho, d[2] + d[4] - 1.58), math.min(y + alto, d[3] + d[5] - 1.58)
		if x1 - x0 > 0.05 and y1 - y0 > 0.05 then
			q.piezas[#q.piezas + 1] = { t = recorte(niveles.tinta, d, x0, y0, x1, y1, mascara, x, y, fw, fh), d = d, x0 = x0, y0 = y0, x1 = x1, y1 = y1, mascara = mascara, x = x, y = y, w = fw, h = fh }
		end
	end
end
-- De cerca, encima de cada parte ya seca va la misma con el doble de detalle. Se arma y se carga la primera vez que se ve, y se suelta al alejarse
local afinadas, afinando = {}, nil
local function armarFina(q)
	q.finas = {}
	local cual = q.cx > 1480 and "fino_este" or "fino_kali"
	for _, p in ipairs(q.piezas) do
		for _, d in ipairs(P.LAMINAS[cual]) do
			local x0, y0 = math.max(p.x0, d[2]), math.max(p.y0, d[3])
			local x1, y1 = math.min(p.x1, d[2] + d[4] - 0.79), math.min(p.y1, d[3] + d[5] - 0.79)
			if x1 - x0 > 0.05 and y1 - y0 > 0.05 then
				q.finas[#q.finas + 1] = { t = recorte(niveles.tinta, d, x0, y0, x1, y1, p.mascara, p.x, p.y, p.w, p.h, true), d = d, x0 = x0, y0 = y0, x1 = x1, y1 = y1, mascara = p.mascara, x = p.x, y = p.y, w = p.w, h = p.h }
			end
		end
	end
end
local function afinar(a)
	if a <= 0 and not next(afinadas) then return end
	local a0, b0, a1, b1 = alrededor(90)
	local x0, y0, x1, y1 = alrededor(a > 0 and 420 or -9999)
	local hechas = 0
	afinando = nil
	if a > 0 then
		for id, H in pairs(partes) do
			local U = P.ZONAS[id]
			if U[1] - 30 < a1 and U[1] + U[3] + 30 > a0 and U[2] - 30 < b1 and U[2] + U[4] + 30 > b0 then
				for _, q in pairs(H) do
					if not afinadas[q] and not q.seca and q.cx - q.r < a1 and q.cx + q.r > a0 and q.cy - q.r < b1 and q.cy + q.r > b0 then
						-- de a dos por cuadro: mientras tanto se ve la de siempre, que es el mismo dibujo
						if q.finas or hechas < 2 then
							if not q.finas then hechas = hechas + 1 armarFina(q) end
							afinadas[q] = true
						else afinando = true end
					end
				end
			end
		end
	end
	for q in pairs(afinadas) do
		local queda
		for _, p in ipairs(q.finas) do
			local si = a > 0 and p.x0 < a1 and p.x1 > a0 and p.y0 < b1 and p.y1 > b0
			if si and not p.puesta then
				p.puesta = true
				p.t:SetTexture(ARTE .. p.d[1] .. ".blp", "CLAMP", "CLAMP", "TRILINEAR")
			elseif p.puesta and not si and (p.x0 > x1 or p.x1 < x0 or p.y0 > y1 or p.y1 < y0) then
				p.puesta = nil
				p.t:SetTexture(nil)
			end
			p.t:SetAlpha(a)
			p.t:SetShown(si)
			queda = queda or p.puesta
		end
		if not queda then afinadas[q] = nil end
	end
end
-- Lee lo pisado de una zona y arma lo que falte. Devuelve las partes que no estaban la última vez que se miró el mapa
local function explorado(zona)
	local U, nuevas = P.ZONAS[zona], {}
	local ok, capas = pcall(C_Map.GetMapArtLayers, zona)
	local c = ok and capas and capas[1]
	local ok2, E = pcall(C_MapExplorationInfo.GetExploredMapTextures, zona)
	local H = partes[zona] or {}
	partes[zona] = H
	if not (c and ok2 and E) then return nuevas end
	local visto = G.PJ.tinta[zona]
	if type(visto) ~= "table" then visto = {} G.PJ.tinta[zona] = visto end
	local k = U[3] / c.layerWidth
	for _, e in ipairs(E) do
		local clave = e.offsetX .. ":" .. e.offsetY .. ":" .. e.textureWidth
		if not H[clave] then
			local cols, filas = math.ceil(e.textureWidth / c.tileWidth), math.ceil(e.textureHeight / c.tileHeight)
			local q = { cx = U[1] + (e.offsetX + e.textureWidth / 2) * k, cy = U[2] + (e.offsetY + e.textureHeight / 2) * k, piezas = {} }
			q.r = math.sqrt(e.textureWidth ^ 2 + e.textureHeight ^ 2) / 2 * k * ABRE
			H[clave] = q
			local function mide(n, cuantas, total, casilla) -- cuánto se ve de esta casilla, y cuánto mide su archivo
				local a = n < cuantas and casilla or total % casilla
				if a == 0 then a = casilla end
				local f = 16
				while f < a do f = f * 2 end
				return a, n < cuantas and casilla or f
			end
			local g = k * ABRE
			for j = 1, filas do
				local ph, fh = mide(j, filas, e.textureHeight, c.tileHeight)
				for i = 1, cols do
					local pw, fw = mide(i, cols, e.textureWidth, c.tileWidth)
					pinta(q, q.cx > 1480 and "este" or "kali", e.fileDataIDs[(j - 1) * cols + i], q.cx + ((i - 1) * c.tileWidth - e.textureWidth / 2) * g, q.cy + ((j - 1) * c.tileHeight - e.textureHeight / 2) * g, pw * g, ph * g, fw * g, fh * g)
				end
			end
			if not visto[clave] then
				visto[clave] = true
				nuevas[#nuevas + 1] = q
			end
		end
	end
	return nuevas
end
-- Lo recién pisado se entinta delante de vos: primero la tinta, como si el papel se mojara, y enseguida el color. De oeste a este
local MOJA, PINTA = { 0, 0.95 }, { 0.45, 1.6 }
local function secar(q) -- como si ya hubiera terminado
	if not q.seca then return end
	A.Cortar(q)
	for _, p in ipairs(q.piezas) do
		if p.gota then p.t:RemoveMaskTexture(p.gota) end
		if p.moja then p.moja:Hide() end
		p.t:Show()
	end
	q.seca = nil
end
local function entintar(q, espera)
	q.seca = true
	local function gota(t)
		local g = niveles.tinta:CreateMaskTexture()
		g:SetTexture(ARTE .. "Gota.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		g:SetPoint("CENTER", niveles.tinta, "TOPLEFT", q.cx, -q.cy)
		g:SetSize(0.5, 0.5)
		t:AddMaskTexture(g)
		return g
	end
	for _, p in ipairs(q.piezas) do
		p.moja = recorte(niveles.tinta, p.d, p.x0, p.y0, p.x1, p.y1, p.mascara, p.x, p.y, p.w, p.h)
		p.moja:SetDrawLayer("BORDER")
		p.moja:SetDesaturated(true)
		p.moja:SetVertexColor(1, 0.9, 0.67, 0.85)
		p.gotaMoja, p.gota = gota(p.moja), gota(p.t)
		p.moja:Hide()
		p.t:Hide()
	end
	A.Ir(q, PINTA[2], function(t)
		t = t * PINTA[2]
		local a, b = A.frena(math.min(1, t / MOJA[2])), A.frena(math.min(1, math.max(0, (t - PINTA[1]) / (PINTA[2] - PINTA[1]))))
		for _, p in ipairs(q.piezas) do
			p.moja:SetShown(a > 0)
			p.t:SetShown(b > 0)
			p.gotaMoja:SetSize(math.max(0.5, q.r * 3.1 * a), math.max(0.5, q.r * 3.1 * a))
			p.gota:SetSize(math.max(0.5, q.r * 3.1 * b), math.max(0.5, q.r * 3.1 * b))
		end
	end, function(t) return t end, espera, function() secar(q) end)
end
local mirar, espera = {}, 0 -- las zonas que ya se leyeron, y cuándo termina de entintarse lo que está en curso
local function preparar() -- las zonas a la vista, una por cuadro
	if v.s < 0.8 then return end
	local a0, b0, a1, b1 = v.x - (RX - ABIERTA[1]) / v.s, v.y - (RY - ABIERTA[2]) / v.s, v.x + (ABIERTA[3] - RX) / v.s, v.y + (ABIERTA[4] - RY) / v.s
	for id, U in pairs(P.ZONAS) do
		if not mirar[id] and U[1] < a1 and U[1] + U[3] > a0 and U[2] < b1 and U[2] + U[4] > b0 then
			mirar[id] = true
			local N = explorado(id)
			if #N > 0 and A.Prendido() then
				local ahora, seguidas = GetTime(), math.min(0.65, 3 / #N)
				table.sort(N, function(p, q) return p.cx < q.cx end)
				for _, q in ipairs(N) do
					-- fuera de la vista no hace falta
					if q.cx > v.x - (RX - ven[1]) / v.s and q.cx < v.x + (ven[3] - RX) / v.s and q.cy > v.y - (RY - ven[2]) / v.s and q.cy < v.y + (ven[4] - RY) / v.s then
						espera = math.max(espera, ahora + 0.35)
						entintar(q, espera - ahora)
						espera = espera + seguidas
					end
				end
			end
			return
		end
	end
end
function M.Pisado() wipe(mirar) end -- descubriste algo: se vuelve a leer al mirar
function M.Secar() for _, H in pairs(partes) do for _, q in pairs(H) do secar(q) end end end

-- ---- los nombres, siempre del mismo tamaño. Cada clase tiene su distancia: de qué tamaño a qué tamaño del dibujo se lee
local CLASE = {
	continente = { 0, 0, 0.42, 0.52 },
	mar = { 0, 0, 0.8, 1 },
	zona = { 0.5, 0.6, 1.95, 2.3 },
	ciudad = { 0.95, 1.1, 9, 10 },
	pueblo = { 1.3, 1.5, 9, 10 },
	barrio = { 0, 0, 90, 99 },
}
local MAR = "Mare Magnum"
local nombres = {}
local function escribir(clase, t, x, y, tam, baja)
	if not t or t == "" then return end
	local n = { clase = clase, t = t, x = x, y = y, tam = tam, baja = baja }
	nombres[#nombres + 1] = n
	return n
end
local function armar(n) -- la primera vez que se ve
	local boton = n.mapa ~= nil or n.clase == "continente"
	n.f = CreateFrame(boton and "Button" or "Frame", nil, letras)
	n.t_ = letra(n.f, n.tam, n.clase == "mar" and MARRON or TINTA_ROJA, n.clase == "mar" and CURSIVA or FELL)
	n.t_:SetPoint("CENTER")
	n.t_:SetText(n.t)
	local w = math.ceil(n.t_:GetStringWidth())
	n.f:SetSize(w + 10, n.tam + 6)
	n.ancho = w
	if n.clase == "barrio" then n.t_:SetTextColor(Z.hex(MARRON)) end
	if n.clase ~= "mar" and n.clase ~= "continente" then -- el papel, apenas más limpio detrás de la letra
		local s = n.f:CreateTexture(nil, "BACKGROUND")
		s:SetTexture(ARTE .. "Gota.tga")
		if n.clase == "barrio" then s:SetVertexColor(238 / 255, 217 / 255, 168 / 255, 0.85) else s:SetVertexColor(222 / 255, 199 / 255, 148 / 255, 0.62) end
		s:SetPoint("CENTER")
		s:SetSize(w + n.tam * 1.8, n.tam * 2)
	end
	if not boton then return end
	-- un trazo de pluma debajo: ese nombre se puede tocar
	local raya = Z.imagen(n.f, Z.ARTE .. "Trazo.tga", "ARTWORK")
	raya:SetVertexColor(Z.hex(TINTA_ROJA))
	raya:SetPoint("TOPLEFT", n.f, "BOTTOMLEFT", 5, 6)
	raya:Hide()
	local va = 0
	local function trazar(a, dura)
		local desde = va
		A.Ir(n.f, dura, function(t)
			va = desde + (a - desde) * t
			raya:SetShown(va > 0.02)
			raya:SetSize(math.max(1, w * va), 7)
			raya:SetTexCoord(0, math.max(0.01, va), 0, 1)
		end)
	end
	n.f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	n.f:SetScript("OnEnter", function() trazar(1, 0.26) end)
	n.f:SetScript("OnLeave", function() trazar(0, 0.16) end)
	n.f:SetScript("OnHide", function() A.Cortar(n.f) va = 0 raya:Hide() end)
	n.f:SetScript("OnClick", function(_, tecla)
		if tecla == "RightButton" then return M.Salir() end
		Z.sonar("elegir")
		if n.ciu then M.IrACiudad(n.ciu) elseif n.mapa then M.IrAZona(n.mapa) else M.Ir(n.ix, n.iy, 0.62) end
	end)
end
local function hacerNombres()
	local function de(id) local i = C_Map.GetMapInfo(id) return i and i.name end
	local k = escribir("continente", de(1414) or "Kalimdor", 790, 165, 24) if k then k.ix, k.iy = 560, 965 end
	k = escribir("continente", de(1415) or "Reinos del Este", 1520, 480, 24) if k then k.ix, k.iy = 2430, 940 end
	local puestos = {}
	escribir("mar", MAR, 1530, 960, 21)
	local ciudad = {} -- una ciudad que además es una zona se escribe una sola vez, al lado de su dibujo
	for _, q in ipairs(P.CIUDADES) do ciudad[q[1]] = P.ZONAS[q[1]] ~= nil end
	for _, q in ipairs(P.NOMBRES) do local n = not ciudad[q[1]] and escribir("zona", de(q[1]), q[2], q[3], 15) if n then n.mapa = q[1] puestos[#puestos + 1] = n end end
	for _, q in ipairs(P.CIUDADES) do
		local n = escribir("ciudad", de(q[1]), q[2], q[3], 15, 1)
		if n then
			n.ciu, n.mapa = q[1], q[1]
			puestos[#puestos + 1] = n
		end
	end
	-- los barrios, solo con la ciudad abierta: el que pisaría a otro espera a que te acerques
	local medida = letra(letras, 14, MARRON)
	medida:Hide()
	for id, c in pairs(CI.D) do
		local ya = {}
		for _, b in ipairs(c.barrios) do
			local x, y = CI.AU(c, b[1], b[2])
			medida:SetText(b[3])
			local n = { clase = "barrio", t = b[3], x = x, y = y, tam = 14, de = c, w = medida:GetStringWidth() + 8 }
			for _, o in ipairs(ya) do
				local cabe = math.min((n.w + o.w) / 2 / math.max(0.01, math.abs(n.x - o.x)), 19 / math.max(0.01, math.abs(n.y - o.y)))
				if (o.cabe or 0) <= cabe then n.cabe = math.max(n.cabe or 0, cabe) end
			end
			ya[#ya + 1] = n
			nombres[#nombres + 1] = n
		end
	end
	-- los pueblos: van entrando por orden, y el que pisaría a otro nombre no se escribe
	local E = 1.6
	local regla = letra(letras, 13, MARRON)
	regla:Hide()
	local function ancho(n) regla:SetText(n.t) n.w = n.w or regla:GetStringWidth() / E + 6 return n.w end
	-- los de las zonas que se pisarían vistos de lejos: el segundo espera a que haya lugar
	for k, n in ipairs(puestos) do
		for j = 1, k - 1 do
			local o = puestos[j]
			if n.clase == "zona" and o.clase == "zona" then
				local cabe = math.min((ancho(n) + ancho(o)) * E / 2 * 1.15 / math.max(0.1, math.abs(n.x - o.x)), 19 / math.max(0.1, math.abs(n.y - o.y)))
				if (o.cabe or 0) <= cabe then n.cabe = math.max(n.cabe or 0, cabe) end
			end
		end
	end
	local grandes = {} -- el que se llama como una ciudad o una zona ya está escrito
	for _, o in ipairs(puestos) do grandes[o.t] = true end
	for zona, T in pairs(P.LUGARES) do
		local U, hay, ya = P.ZONAS[zona], 0, {}
		for _, q in ipairs(T) do
			local ok, t = pcall(C_Map.GetAreaInfo or error, q[1])
			local x, y = U[1] + U[3] * q[2] / 100, U[2] + U[4] * q[3] / 100
			if ok and t and t ~= "" and hay < 9 and not grandes[t] and not ya[t] then
				local n = { t = t, x = x, y = y + (q[4] == 1 and 8 or 0) }
				local w, libre = ancho(n), true
				for _, o in ipairs(puestos) do
					if math.abs(o.x - n.x) < (w + ancho(o)) / 2 and math.abs(o.y + (o.baja and 8 or 0) - n.y) < 13 then libre = false break end
				end
				if libre then
					hay, ya[t] = hay + 1, true
					local p = escribir("pueblo", t, x, y, 13, q[4] == 1 and 0.6 or nil)
					p.w = w
					puestos[#puestos + 1] = p
				end
			end
		end
	end
end

-- ---- las marcas: cruces rojas, paradas y rincones con su número. De lejos, las que se encimarían viajan hasta una sola, que dice cuántas son
local marcas, usadas, camino, ruta, puntos = {}, 0, nil, nil, {}
local JUNTA = 40 -- a menos de esto, en píxeles, se juntan
local function trazos(f, a, b) -- la cruz en dos pinceladas: a y b, cuánto se trazó de cada una
	local w = f.tam
	f.t1:SetShown(a > 0.01)
	f.t2:SetShown(b > 0.01)
	f.t1:SetSize(math.max(0.5, w * a), w)
	f.t1:SetTexCoord(0, 0.5 * a, 0, 1)
	f.t2:SetSize(math.max(0.5, w * b), w)
	f.t2:SetTexCoord(1 - 0.5 * b, 1, 0, 1)
end
local function hacerMarca(k)
	local f = CreateFrame("Button", nil, capa)
	f.tam = 28
	f:SetSize(28, 28)
	f.luz = Z.imagen(f, ARTE .. "Gota.tga", "BACKGROUND")
	f.luz:SetVertexColor(1, 0.88, 0.5)
	f.luz:SetPoint("CENTER")
	f.luz:SetAlpha(0)
	f.t1 = quieta(Z.imagen(f, ARTE .. "Cruz.tga", "ARTWORK"))
	f.t2 = quieta(Z.imagen(f, ARTE .. "Cruz.tga", "ARTWORK"))
	f.t1:SetPoint("LEFT")
	f.t2:SetPoint("RIGHT")
	f.n = Z.parada(f, 0, 0, 20)
	f.n.t.cuerpo = 11
	f.cuantas = letra(f, 17, TINTA_ROJA)
	f.cuantas:SetPoint("LEFT", f, "RIGHT", -1, 6)
	f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	-- late al apuntarla, o al apuntar su nota
	function f:Latir(si)
		local desde = self.late or 0
		A.Ir(self.luz, si and 0.18 or 0.25, function(t)
			f.late = desde + ((si and 1 or 0) - desde) * t
			f.luz:SetAlpha(0.75 * f.late)
			f.luz:SetSize(34 + 12 * f.late, 34 + 12 * f.late)
		end)
	end
	f:SetScript("OnEnter", function(self)
		local m = self.m
		if not m then return end
		self:Latir(true)
		if m.alApuntar then m.alApuntar(true) end
		if m.cartel then
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			m.cartel(self.junta)
			GameTooltip:Show()
		end
	end)
	f:SetScript("OnLeave", function(self)
		self:Latir(false)
		if self.m and self.m.alApuntar then self.m.alApuntar(false) end
		GameTooltip:Hide()
	end)
	f:SetScript("OnClick", function(self, tecla)
		GameTooltip:Hide()
		local m = self.m
		if tecla == "RightButton" then return M.Salir() end
		if self.junta > 1 then -- un montón: se acerca hasta que se separan
			Z.sonar("elegir")
			return M.Ir(m.x, m.y, math.max(v.s * 2, 0.95))
		end
		if m.alTocar then m.alTocar() end
	end)
	marcas[k] = f
	return f
end
-- T: { x, y (en u), n, tipo ("cruz", "parada" o "rincon"), hecha, clave, nueva, alTocar, alApuntar, cartel }
function M.Marcas(T, caminoDe, rutaDe)
	local antes = {}
	for k = 1, usadas do if marcas[k].m.clave then antes[marcas[k].m.clave] = true end end
	usadas = #T
	for k, m in ipairs(T) do
		local f = marcas[k] or hacerMarca(k)
		if f.m and f.m.clave ~= m.clave then A.Cortar(f) f.late = 0 A.Cortar(f.luz) f.luz:SetAlpha(0) end
		f.m, f.junta = m, 1
		f:SetFrameLevel(capa:GetFrameLevel() + 2 + (m.elegida and 2 or 0))
		local cruz = m.tipo == "cruz"
		f.n:ClearAllPoints()
		if cruz then f.n:SetPoint("CENTER", f, "TOPRIGHT", 1, -3) else f.n:SetPoint("CENTER") end
		f.n:Medir(cruz and 20 or m.ancho or 28)
		f.n.t.cuerpo = cruz and 11 or 13
		f.n:Poner(m.n or "", "papel")
		f.n.t:SetTextColor(Z.hex(m.tipo == "rincon" and "5A2A08" or TINTA_ROJA))
		f.n:SetShown(m.n ~= nil)
		for _, t in ipairs({ f.t1, f.t2 }) do
			t:SetVertexColor(Z.hex(m.hecha and "6E5A40" or "A5190D"))
			t:SetAlpha(m.hecha and 0.6 or 1)
		end
		-- la primera vez que aparece, se traza
		if not (m.clave and antes[m.clave]) and raiz:IsVisible() then
			local dura = m.nueva and 0.2 or 0.14
			trazos(f, 0, 0)
			f.n:SetAlpha(0)
			A.Ir(f, dura * 2 + 0.12, function(t)
				t = t * (dura * 2 + 0.12)
				if cruz then trazos(f, A.frena(math.min(1, t / dura)), A.frena(math.min(1, math.max(0, (t - dura) / dura)))) end
				f.nace = math.min(1, math.max(0, (t - (cruz and dura or 0)) / 0.18))
				f.n:SetAlpha(f.nace)
			end, function(t) return t end, (M.demora or 0) + 0.09 * (k - 1), function() f.nace = nil end)
		elseif not A.Moviendo(f) then
			trazos(f, cruz and 1 or 0, cruz and 1 or 0)
			f.n:SetAlpha(1)
		end
	end
	for k = usadas + 1, #marcas do A.Cortar(marcas[k]) marcas[k]:Hide() marcas[k].m = nil end
	-- cada una sigue a la anterior que tenga más cerca: a qué tamaño del dibujo se tocan
	for k, m in ipairs(T) do
		m.sigue, m.tope = nil, nil
		if m.tipo ~= "rincon" then for j = 1, k - 1 do
			local o = T[j]
			local d = math.max(0.01, math.sqrt((o.x - m.x) ^ 2 + (o.y - m.y) ^ 2))
			if not m.tope or JUNTA / d > m.tope then m.sigue, m.tope = j, JUNTA / d end
		end end
	end
	-- el camino de puntos de vos a la elegida, y el de una parada a la otra
	local cambia = (caminoDe and caminoDe.clave) ~= (camino and camino.clave)
	camino, ruta = caminoDe, rutaDe
	if camino then
		camino.k = 1
		if cambia and raiz:IsVisible() then
			camino.k = 0
			local c = camino
			A.Ir("camino del mapa", 0.5, function(t) c.k = t M.Dibujar() end, A.suave, M.demora or 0)
		end
	end
	M.demora = nil
	M.Dibujar()
end
function M.Marca(clave) for k = 1, usadas do if marcas[k].m.clave == clave then return marcas[k] end end end

-- vos
local yo
local function ponerYo()
	local K = G.Marcas
	local m, x, y = K.Yo()
	local ux, uy
	if m then ux, uy = M.Lugar(m, x, y) end
	yo.x, yo.y, yo.mapa = ux, uy, m
	yo:SetShown(ux ~= nil)
	if not ux then return end
	yo:ClearAllPoints()
	yo:SetPoint("CENTER", eje, "CENTER", (ux - v.x) * v.s, -(uy - v.y) * v.s)
	local ok, giro = pcall(GetPlayerFacing or error)
	giro = ok and G.Juego.visible(giro)
	if giro then yo.t:SetRotation(giro) end
end
function M.Yo() if yo and yo.x then return yo.x, yo.y end end

-- una línea de puntos entre dos lugares, solo por donde se ve. k: hasta qué parte llegó
local function punto(n, x, y, g)
	n = n + 1
	local t = puntos[n]
	if not t then
		t = quieta(Z.imagen(capa, ARTE .. "Punto.tga", "BACKGROUND"))
		t:SetVertexColor(Z.hex("A5190D"))
		puntos[n] = t
	end
	t:SetSize(math.max(0.5, g), math.max(0.5, g))
	t:SetPoint("CENTER", eje, "CENTER", x, -y)
	t:Show()
	return n
end
local function lineaDe(n, x1, y1, x2, y2, r1, r2, k)
	local dx, dy = x2 - x1, y2 - y1
	local l = math.sqrt(dx * dx + dy * dy)
	if l < r1 + r2 + 6 then return n end
	dx, dy = dx / l, dy / l
	-- el tramo que cae adentro de la ventana
	local a, b = r1, l - r2
	for _, q in ipairs({ { x1, dx, ven[1] - RX, ven[3] - RX }, { y1, dy, ven[2] - RY, ven[4] - RY } }) do
		if math.abs(q[2]) > 1e-4 then
			local t1, t2 = (q[3] - q[1]) / q[2], (q[4] - q[1]) / q[2]
			a, b = math.max(a, math.min(t1, t2)), math.min(b, math.max(t1, t2))
		elseif q[1] < q[3] or q[1] > q[4] then return n end
	end
	local PASO = 9.5
	local fin = r1 + (l - r1 - r2) * k
	for j = math.max(0, math.ceil((a - r1) / PASO)), math.floor((b - r1) / PASO) do
		local d = r1 + j * PASO
		if d > fin or n >= 260 then break end
		n = punto(n, x1 + dx * d, y1 + dy * d, 4.6 * math.min(1, (fin - d) / 14 + (k >= 1 and 1 or 0))) -- el último todavía se está apoyando
	end
	return n
end
-- Por las calles: P, los puntos del camino en píxeles. Las mismas medidas que la línea de arriba
local function lineaPor(n, P_, r1, r2, k)
	local total = 0
	for j = 2, #P_ do total = total + math.sqrt((P_[j][1] - P_[j - 1][1]) ^ 2 + (P_[j][2] - P_[j - 1][2]) ^ 2) end
	local fin, toca, va = r1 + (total - r1 - r2) * k, r1, 0
	local a0, a1, b0, b1 = ven[1] - RX, ven[3] - RX, ven[2] - RY, ven[4] - RY
	for j = 2, #P_ do
		local p, q = P_[j - 1], P_[j]
		local dx, dy = q[1] - p[1], q[2] - p[2]
		local l = math.sqrt(dx * dx + dy * dy)
		while toca <= va + l and l > 0 do
			if toca > fin or n >= 260 then return n end
			local x, y = p[1] + dx * (toca - va) / l, p[2] + dy * (toca - va) / l
			if x > a0 and x < a1 and y > b0 and y < b1 then n = punto(n, x, y, 4.6 * math.min(1, (fin - toca) / 14 + (k >= 1 and 1 or 0))) end
			toca = toca + 9.5
		end
		va = va + l
	end
	return n
end
-- De a hasta b ({ x, y en u, mapa }): adentro de una ciudad abierta se va por las calles; hasta su puerta, derecho
local function enCiudad(a)
	local c = CI.D[a.mapa or 0]
	return c and c.p > 0 and c
end
local function tramo(n, a, b, r1, r2, k)
	local function px(x, y) return (x - v.x) * v.s, (y - v.y) * v.s end
	local ca, cb = enCiudad(a), enCiudad(b)
	local function calles(c, x1, y1, x2, y2, r, q)
		local R = CI.Camino(c, x1, y1, x2, y2)
		c.lista = R ~= nil or c.lista
		if not R or c.q <= 0 then return end
		local T = {}
		for j, p in ipairs(R) do T[j] = { px(CI.AU(c, p[1], p[2])) } end
		n = lineaPor(n, T, r, q, c.q)
	end
	local ax, ay, bx, by = a.x, a.y, b.x, b.y
	if ca and ca == cb then
		local x1, y1 = CI.DeU(ca, ax, ay)
		local x2, y2 = CI.DeU(ca, bx, by)
		calles(ca, x1, y1, x2, y2, r1, r2)
		return n
	end
	if ca then
		local x, y = CI.DeU(ca, ax, ay)
		calles(ca, x, y, ca.e[1], ca.e[2], r1, 0)
		ax, ay, r1 = ca.ex, ca.ey, 0
	end
	if cb then
		local x, y = CI.DeU(cb, bx, by)
		calles(cb, cb.e[1], cb.e[2], x, y, 0, r2)
		bx, by, r2 = cb.ex, cb.ey, 0
	end
	-- lo de afuera llega hasta el borde de lo pintado: nunca cruza la ciudad por encima
	local function borde(c, fx, fy)
		local t = 0
		for _, e in ipairs({ { fx, c.ex, c.x0, c.x1 }, { fy, c.ey, c.y0, c.y1 } }) do
			local d = e[2] - e[1]
			if e[1] < e[3] then t = math.max(t, (e[3] - e[1]) / d) elseif e[1] > e[4] then t = math.max(t, (e[4] - e[1]) / d) end
		end
		return fx + (c.ex - fx) * t, fy + (c.ey - fy) * t
	end
	local ix, iy = ax, ay
	if ca then ax, ay = borde(ca, bx, by) end
	if cb then bx, by = borde(cb, ix, iy) end
	local x1, y1 = px(ax, ay)
	local x2, y2 = px(bx, by)
	return lineaDe(n, x1, y1, x2, y2, r1, r2, k)
end
-- lo de afuera del paño plegado recién aparece cuando la lámina terminó de abrirse
local function asoma(x, y)
	if afuera >= 1 or x > PLEGADA[1] - RX and y < PLEGADA[4] - RY then return 1 end
	return afuera
end
-- juntas o sueltas, nunca a medias: al cruzar la distancia, la cruz viaja sola hasta la otra
local function cuantoJunta(f, k)
	local m = f.m
	local si = v.s < m.tope * (m.van and 1.04 or 0.96)
	if m.van == nil or not raiz:IsVisible() then m.van, m.t = si, si and 1 or 0
	elseif si ~= m.van then
		m.van = si
		local desde = m.t
		m.pide = true -- el primer cuadro ya se está dibujando
		A.Ir("marca que se junta " .. k, 0.3, function(p)
			m.t = desde + ((si and 1 or 0) - desde) * p
			if f.m == m and not m.pide then
				m.pide = true
				M.Dibujar()
				m.pide = nil
			end
		end, A.suave)
		m.pide = nil
	end
	return m.t
end
local function dibujarMarcas()
	local X, Y, junto = {}, {}, {}
	for k = 1, usadas do
		local m = marcas[k].m
		X[k], Y[k], junto[k] = (m.x - v.x) * v.s, (m.y - v.y) * v.s, 1
		marcas[k].t = 0
		if m.sigue then
			local t = cuantoJunta(marcas[k], k)
			marcas[k].t = t
			X[k], Y[k] = X[k] + (X[m.sigue] - X[k]) * t, Y[k] + (Y[m.sigue] - Y[k]) * t
		end
	end
	for k = usadas, 1, -1 do -- cuántas llegaron a cada una
		local m = marcas[k].m
		if m.sigue and marcas[k].t > 0.96 then junto[m.sigue], junto[k] = junto[m.sigue] + junto[k], 0 end
	end
	for k = 1, usadas do
		local f, x, y = marcas[k], X[k], Y[k]
		local a = (1 - paso(f.t, 0.9, 1)) * asoma(x, y)
		local si = a > 0.02 and x > ven[1] - RX - 20 and x < ven[3] - RX + 20 and y > ven[2] - RY - 20 and y < ven[4] - RY + 20
		f:SetShown(si)
		f.junta = junto[k]
		if si then
			f:SetPoint("CENTER", eje, "CENTER", x, -y)
			f:SetAlpha(a)
			local muchas = junto[k] > 1
			-- el número propio se va mientras se acercan, y al llegar todas aparece cuántas hay
			local cerca = 0
			for j = k + 1, usadas do if marcas[j].m.sigue == k then cerca = math.max(cerca, marcas[j].t) end end
			if not f.nace then f.n:SetAlpha(f.m.tipo == "cruz" and 1 - paso(math.max(cerca, f.t), 0, 0.45) or 1) end
			f.cuantas:SetText(muchas and "×" .. junto[k] or "")
			f.cuantas:SetAlpha(paso(cerca, 0.9, 1))
		end
	end
	-- adentro de una ciudad, la elegida lleva su nombre escrito
	local dice
	for k = 1, usadas do
		local m, c = marcas[k].m, enCiudad(marcas[k].m)
		if c and m.elegida and m.nombre and marcas[k]:IsShown() and junto[k] == 1 then
			dice = true
			if capa.quien.t ~= m.nombre then
				capa.quien.t = m.nombre
				capa.quien.l:SetText(m.nombre)
				capa.quien:SetSize(capa.quien.l:GetStringWidth() + 34, 34)
			end
			local arriba = Y[k] - 30 > ven[2] - RY + 12
			local w = capa.quien.l:GetStringWidth() / 2 + 6
			capa.quien:SetPoint("CENTER", eje, "CENTER", math.max(ven[1] - RX + w, math.min(ven[3] - RX - w, X[k])), -(Y[k] + (arriba and -27 or 27)))
			capa.quien:SetAlpha(paso(c.p, 0.75, 1))
		end
	end
	capa.quien:SetShown(dice == true)
	local n = 0
	if camino and camino.puerta then -- estás del otro lado del mar: solo se dibuja de la puerta de la ciudad para adentro
		for j = 1, usadas do
			local m = marcas[j].m
			local c = m.clave == camino.clave and enCiudad(m)
			if c then n = tramo(n, { x = c.ex, y = c.ey, mapa = c.id }, m, 4, 17, 1) end
		end
	elseif camino and yo.x then
		local k
		for j = 1, usadas do if marcas[j].m.clave == camino.clave then k = j end end
		if k then
			local m = marcas[k].m
			if enCiudad(yo) or enCiudad(m) then n = tramo(n, yo, m, 16, 17, camino.k)
			else n = lineaDe(n, (yo.x - v.x) * v.s, (yo.y - v.y) * v.s, X[k], Y[k], 16, 17, camino.k) end
		end
	end
	if ruta then for k = 2, usadas do if (marcas[k - 1].m.x > 1480) == (marcas[k].m.x > 1480) then
		local a, b = marcas[k - 1].m, marcas[k].m
		if enCiudad(a) or enCiudad(b) then n = tramo(n, a, b, 17, 17, 1) else n = lineaDe(n, X[k - 1], Y[k - 1], X[k], Y[k], 17, 17, 1) end
	end end end -- de un continente al otro se va en barco: no hay línea que seguir
	-- el rumbo del barco o del zepelín que se está mirando
	local R, k = G.Puertos.Rumbo()
	if R then n = lineaPor(n, R, 14, 10, k) end
	for j = n + 1, #puntos do puntos[j]:Hide() end
end

-- ---- la aguada: por dónde sale algo, en un solo color que se pinta creciendo. T: { x, y, ancho, alto (en u), a (cuánto se ve), espera (de 0 a 1) }
local aguada, manchas = nil, {}
M.manchas = manchas
function M.Aguada(clave, T)
	if clave == aguada.clave then return end
	aguada.clave = clave
	aguada.n = #T
	for k, q in ipairs(T) do
		local t = manchas[k]
		if not t then
			t = quieta(Z.imagen(aguada, Z.ARTE .. "Mancha.tga", "ARTWORK"))
			t:SetVertexColor(0.80, 0.33, 0.06)
			manchas[k] = t
		end
		t.q = q
		t:ClearAllPoints()
		t:SetPoint("CENTER", aguada, "TOPLEFT", q.x, -q.y)
		t:Show()
	end
	for k = #T + 1, #manchas do manchas[k]:Hide() end
	A.Ir(aguada, 1.1, function(p)
		for k = 1, aguada.n do
			local t, q = manchas[k], manchas[k].q
			local g = A.frena(math.min(1, math.max(0, (p - q.espera * 0.55) / 0.45)))
			t:SetSize(math.max(0.1, q.ancho * (0.35 + 0.65 * g)), math.max(0.1, q.alto * (0.35 + 0.65 * g)))
			t:SetAlpha(q.a * g)
		end
	end, function(t) return t end, raiz:IsVisible() and 0.15 or 0)
end

-- ---- el cartel: qué se está mirando
local cartel
local sitios -- todos los lugares con nombre, y de qué zona son
local ult = {}
-- la zona de ese punto, como la dice el juego; donde no dice nada, la del lugar más cercano; lejos de todo, el mar (nada)
local function zonaDe(x, y)
	if ult.x and math.abs(ult.x - x) < 0.5 and math.abs(ult.y - y) < 0.5 then return ult.id end
	if not sitios then
		sitios = {}
		for id, U in pairs(P.ZONAS) do
			for _, q in ipairs(P.LUGARES[id] or { { 0, 50, 50 } }) do sitios[#sitios + 1] = { U[1] + U[3] * q[2] / 100, U[2] + U[4] * q[3] / 100, id } end
		end
	end
	local z = M.Zona(x, y)
	local id = z and P.ZONAS[z.mapa] and z.mapa
	if not id then
		local menos = 70 ^ 2
		for _, q in ipairs(sitios) do
			local d = (q[1] - x) ^ 2 + (q[2] - y) ^ 2
			if d < menos then menos, id = d, q[3] end
		end
	end
	ult.x, ult.y, ult.id = x, y, id or nil
	return ult.id
end
local function queSeVe()
	local x, y = v.x + ((ven[1] + ven[3]) / 2 - RX) / v.s, v.y + ((ven[2] + ven[4]) / 2 - RY) / v.s
	if v.s < 0.3 then return "Azeroth" end
	local function de(id) local i = C_Map.GetMapInfo(id) return i and i.name or "" end
	if v.s < 0.8 then return de(x > 1480 and 1415 or 1414) end
	local c = CI.Toda()
	if c and x > c.x0 and x < c.x1 and y > c.y0 and y < c.y1 then return de(c.id), c.id end
	-- entre dos zonas que se pisan, la de lo que elegiste, mientras no muevas el mapa
	local U = not M.suelto and P.ZONAS[M.deQuien or 0]
	if U and x > U[1] and x < U[1] + U[3] and y > U[2] and y < U[2] + U[4] then return de(M.deQuien), M.deQuien end
	local cual = zonaDe(x, y)
	if not cual then return MAR end
	return de(cual), cual
end
function M.ZonaALaVista() local _, id = queSeVe() return id end
local function ponerCartel()
	local n = queSeVe()
	if n == cartel.n then return end
	local antes = cartel.n
	cartel.n = n
	-- lo que dice el cartel no se repite escrito en el medio del dibujo
	for _, q in ipairs(nombres) do
		if (q.mapa or q.clase == "continente") and (q.t == n or q.v and q.v < 1) then
			local v0, v1 = q.v or 1, q.t == n and 0 or 1
			A.Ir(q, antes and 0.3 or 0.01, function(t)
				q.v = v0 + (v1 - v0) * t
				if q.f then q.f:SetAlpha((q.a or 0) * q.v * (q.b or 1)) end
			end)
		end
	end
	local function poner()
		cartel.t:SetText(n)
		cartel:SetWidth(math.ceil(cartel.t:GetStringWidth()) + 30)
	end
	if not antes or not raiz:IsVisible() then cartel.t:SetAlpha(1) return poner() end
	-- se borra uno y se escribe el otro; el papel se estira a su medida
	local w0, listo, a0 = cartel:GetWidth(), nil, cartel.t:GetAlpha()
	local BAJO = 0.45 -- nunca queda en blanco
	A.Ir(cartel, A.MEDIO, function(t)
		if t >= 0.4 and not listo then
			listo = true
			poner()
			listo = cartel:GetWidth()
		end
		if listo then cartel:SetWidth(w0 + (listo - w0) * A.suave((t - 0.4) / 0.6)) end
		cartel.t:SetAlpha(t < 0.4 and a0 + (BAJO - a0) * t / 0.4 or BAJO + (1 - BAJO) * (t - 0.4) / 0.6)
		if t >= 1 then M.Dibujar() end -- con el ancho nuevo puede tapar un nombre
	end, function(t) return t end)
end

-- Un nombre que se cortaría con el borde del mapa, o que quedaría detrás del cartel, se va de a poco
local function entero(x, y, w, h)
	local k = ven ~= ABIERTA and 0 or afuera
	local function b(i) return PLEGADA[i] + (ABIERTA[i] - PLEGADA[i]) * k end
	local a = math.min(x - w - b(1) + RX, b(3) - RX - x - w, y - h - b(2) + RY, b(4) - RY - y - h)
	local c = math.max(b(3) - RX - 10 - cartel:GetWidth() - x - w, y - h - (b(2) - RY + 38))
	return a, c
end
-- o se lee entero o no está: nunca a medio borrar
-- ve: cuánto se lee a esta distancia; a y c: cuánto lugar le queda hasta el borde y hasta el cartel
local function asomarNombre(n, ve, a, c)
	local si = ve > (n.entra and 0.35 or 0.65) and a > (n.entra and 1 or 6) and c > (n.entra and -2 or 3)
	if not raiz:IsVisible() then n.entra, n.b = si, si and 1 or 0 return end
	if n.entra == nil then n.entra, n.b = false, 0 end
	if si == n.entra then return end
	n.entra = si
	n.filo = n.filo or {}
	local desde = n.b
	A.Ir(n.filo, A.CORTO, function(t)
		n.b = desde + ((si and 1 or 0) - desde) * t
		if n.f and n.a then n.f:SetAlpha(n.a * (n.v or 1) * n.b) n.f:SetShown(n.a * n.b > 0.02) end
	end)
end

-- ---- la vista
function M.Debajo(q) -- la ciudad que entra en la vista
	local W, H = (ven[3] - ven[1]) / 2 / q.s, (ven[4] - ven[2]) / 2 / q.s
	return CI.Cerca(q.x + ((ven[1] + ven[3]) / 2 - RX) / q.s, q.y + ((ven[2] + ven[4]) / 2 - RY) / q.s, W, H)
end
local function masCerca(c) return math.max(CI.Tope(c, ven[3] - ven[1]), CERCA * 1.35) end -- una ciudad siempre deja acercarse más que el país
local function llena(c) return math.min(masCerca(c), math.max(CI.Llena(c, ven[3] - ven[1], ven[4] - ven[2]), CERCA * 1.1)) end
-- libre: sin acomodarlo a la ciudad de abajo; suya: a cuál, si ya se sabe
local function tope(q, libre, suya) -- que el dibujo no se vaya de la ventana; si entra entero, queda al medio
	-- solo arriba de una ciudad se puede bajar más
	local c = not libre and q.s > CERCA and (suya or M.Debajo(q))
	if not libre then q.s = math.min(c and masCerca(c) or CERCA, math.max(LEJOS, q.s)) end
	for _, e in ipairs({ { "x", RX - ven[1], ven[3] - RX, MW }, { "y", RY - ven[2], ven[4] - RY, MH } }) do
		local a, b = e[2] / q.s, e[3] / q.s
		q[e[1]] = e[4] <= a + b and e[4] / 2 + (a - b) / 2 or math.min(e[4] - b, math.max(a, q[e[1]]))
	end
	if c and q.s > CERCA then -- y cuanto más cerca, menos se sale de lo pintado
		local t = paso(q.s, CERCA, llena(c)) * 2 - 1
		for _, e in ipairs({ { "x", RX - ven[1], ven[3] - RX, c.x0, c.x1 }, { "y", RY - ven[2], ven[4] - RY, c.y0, c.y1 } }) do
			local a, b = e[4] + e[2] / q.s * t, e[5] - e[3] / q.s * t
			q[e[1]] = a > b and (a + b) / 2 or math.min(b, math.max(a, q[e[1]]))
		end
	end
	return q
end
-- cuánto le sobra hasta el nombre más cercano; menos de 0, se pisan
local escritos = {}
local function aire(n, x, y)
	local a = 99
	for _, m in ipairs(escritos) do
		if m ~= n and math.abs(m.px - x) < (m.ancho + n.ancho) / 2 + 4 then a = math.min(a, math.abs((m.cy or m.py) - y) - (m.tam + n.tam) / 2) end
	end
	return a
end
-- un nombre que quedaría detrás de una marca se corre para arriba o para abajo, hasta que se lee
local function correr(x, y, n, s)
	if n.de and yo.x then -- un barrio no se escribe encima tuyo
		local dy = y - (yo.y - v.y) * s
		if math.abs((yo.x - v.x) * s - x) < n.ancho / 2 + 10 and math.abs(dy) < 20 then y = y + (dy < 0 and -20 or 20) - dy end
	end
	for k = 1, usadas do
		local m = marcas[k].m
		if m.elegida and m.nombre and capa.quien:IsShown() then -- el nombre escrito sobre su cruz
			local cy = (m.y - v.y) * s - 27
			if y < cy + 17 and y > cy - 20 and math.abs((m.x - v.x) * s - x) < n.ancho / 2 + capa.quien.l:GetStringWidth() / 2 + 6 then y = cy - 20 end
		end
		if (marcas[k].t or 0) < 0.5 then
			local cruz = m.tipo == "cruz"
			local dy = y - (m.y - v.y) * s
			local D = (cruz and (dy < 0 and m.n and 21 or 12) or 17) + n.tam / 2 -- el número de la cruz va arriba, a la derecha
			local lado = 1 - paso(math.abs((m.x - v.x) * s - x) - n.ancho / 2, cruz and m.n and 14 or 6, cruz and m.n and 28 or 22)
			if lado > 0 and math.abs(dy) < D then y = y + ((dy < 0 and -D or D) - dy) * lado end
		end
	end
	local y2 = G.Puertos.Correr(x, y, n, n.lado)
	if math.abs(y2 - y) < 1 then return y2 end
	-- que al correrse no caiga sobre otro nombre: si hay lugar del otro lado del dibujo, va ahí, y ahí se queda mientras se ve
	local libre = aire(n, x, y2)
	if libre >= 0 then return y2 end
	local lado = y2 > y and -1 or 1
	local y3 = G.Puertos.Correr(x, y, n, lado)
	if aire(n, x, y3) < libre + 2 then return y2 end
	n.lado = lado
	return y3
end
local lapiz, lapizMeta
function M.Dibujar()
	if not lienzo then return end
	local s = v.s
	lienzo:SetScale(s)
	lienzo:ClearAllPoints()
	lienzo:SetPoint("TOPLEFT", eje, "CENTER", -v.x, v.y)
	-- de lejos a cerca: cada dibujo tapa al anterior cuando ya se ve entero
	local me, md = paso(s, 0.42, 0.55), paso(s, 0.85, 1)
	-- de lejos, todo pintado; de cerca, a lápiz lo que no pisaste. Se pasa de uno a otro de a poco, también con la rueda rápida, y nunca queda a medias
	local z = s > (lapizMeta == 1 and 0.84 or 0.94) and 1 or 0
	if not lapiz or not raiz:IsVisible() or not A.Prendido() or M.doblando then lapiz = z end
	lapizMeta = z
	z = lapiz
	local este, kali = v.x > 1000, v.x < 1960
	local function pon(n, a, si)
		niveles[n]:SetShown(a > 0 and si)
		niveles[n]:SetAlpha(a)
	end
	pon("lejos", 1, me < 1)
	pon("medio_kali", me, md < 1 and kali)
	pon("medio_este", me, md < 1 and este)
	pon("kali", md, z < 1 and kali)
	pon("este", md, z < 1 and este)
	pon("lapiz_kali", z, kali)
	pon("lapiz_este", z, este)
	pon("tinta", z, true)
	local fino = paso(s, FINO[1], FINO[2])
	pon("fino_lapiz_kali", z * fino, kali)
	pon("fino_lapiz_este", z * fino, este)
	for _, f in pairs(niveles) do if f.piezas and f:IsShown() then traer(f) end end
	if s < FINO[1] * 0.7 then for _, f in pairs(niveles) do if f.fina then soltar(f) end end end
	afinar(z > 0 and fino or 0)
	G.Puertos.Dibujar(v, ven, RX, RY, asoma)
	local alfa, dentro = {}, nil
	for _, c in pairs(CI.D) do if c.p > 0 then dentro = c end end
	for c, q in pairs(CLASE) do alfa[c] = math.min(q[2] > 0 and paso(s, q[1], q[2]) or 1, 1 - paso(s, q[3], q[4])) end
	wipe(escritos)
	for _, n in ipairs(nombres) do
		local a = alfa[n.clase]
		if n.de then a = paso(n.de.p, 0.6, 1)
		elseif dentro and n.x > dentro.x0 - 12 and n.x < dentro.x1 + 12 and n.y > dentro.y0 - 12 and n.y < dentro.y1 + 12 then a = a * (1 - paso(dentro.p, 0, 0.35)) end
		if n.cabe then a = a * paso(s, n.cabe, n.cabe * 1.12) end
		n.pa = nil
		if a > 0.03 or n.entra ~= nil and n.b > 0.02 then
			local x, y = (n.x - v.x) * s, (n.y - v.y) * s + (n.baja and n.baja * (11 + 4.5 * s) or 0)
			if x > ven[1] - RX - 90 and x < ven[3] - RX + 90 and y > ven[2] - RY - 12 and y < ven[4] - RY + 12 then
				if not n.f then armar(n) end
				n.px, n.py, n.pa, n.cy = x, y, a, nil
				if a > 0.35 then escritos[#escritos + 1] = n end
			end
		end
	end
	for _, n in ipairs(escritos) do n.cy = correr(n.px, n.py, n, s) end -- primero a dónde va cada uno; después, si alguno cayó sobre otro
	for _, n in ipairs(nombres) do
		local si = false
		if n.pa then
			local x, y = n.px, correr(n.px, n.py, n, s)
			n.cy = y
			n.f:SetPoint("CENTER", eje, "CENTER", x, -y)
			n.a = asoma(x, y)
			asomarNombre(n, n.pa, entero(x, y, n.ancho / 2, n.tam / 2))
			n.f:SetAlpha(n.a * (n.v or 1) * n.b)
			si = n.entra or n.a * n.b > 0.02
		end
		if n.f then n.f:SetShown(si) end
		if not si then -- si estaba apareciendo o yéndose, se corta ahí: quedaba escrito en el lugar que ya no se ve
			if n.filo then A.Cortar(n.filo) end
			n.entra, n.a, n.lado = nil, nil, nil
		end
	end
	if yo.x then yo:SetPoint("CENTER", eje, "CENTER", (yo.x - v.x) * s, -(yo.y - v.y) * s) end
	dibujarMarcas()
	ponerCartel()
end

-- ---- moverse
local function rueda(k, px, py)
	viaje, va, quiere, M.suelto = nil, nil, nil, true
	local ux, uy = v.x + px / v.s, v.y + py / v.s
	local c = CI.Cerca(ux, uy, 0, 0) or v.s > CERCA and M.Debajo(v)
	meta = math.min(math.log(c and masCerca(c) or CERCA), math.max(math.log(LEJOS), (meta or math.log(v.s)) + k))
	if c and meta > math.log(CERCA) + 0.001 and meta < math.log(llena(c)) then meta = math.log(k > 0 and llena(c) or CERCA) end -- se entra a la ciudad, o se sale
	local q = tope({ x = v.x, y = v.y, s = v.s }, nil, c)
	if k < 0 then dejada = CI.Toda() or dejada end -- si salís de una ciudad con la rueda, no se abre sola al soltar el mapa
	resto = { (v.x - q.x) * v.s, (v.y - q.y) * v.s }
	ancla = { px, py, ux, uy, c or nil }
end
-- Un viaje se aleja lo justo, cruza y se acerca, como un ave (van Wijk y Nuij): con dos lugares cerca casi no se aleja, y nunca marea.
local RHO = 1.25
local function cosh(x) return (math.exp(x) + math.exp(-x)) / 2 end
local function sinh(x) return (math.exp(x) - math.exp(-x)) / 2 end
local function tanh(x) return sinh(x) / cosh(x) end
local function medio(q) return q.x + ((ven[1] + ven[3]) / 2 - RX) / q.s, q.y + ((ven[2] + ven[4]) / 2 - RY) / q.s end
function M.Centro() local x, y = medio(v) return x, y, v.s end
local function desdeMedio(x, y, s) return { x = x - ((ven[1] + ven[3]) / 2 - RX) / s, y = y - ((ven[2] + ven[4]) / 2 - RY) / s, s = s } end
-- x, y: qué queda en el medio de lo que se ve. ya: sin viajar. seguir: es parte de haberlo movido a mano
function M.Ir(x, y, s, ya, seguir)
	s = math.max(LEJOS, s or v.s)
	local c = s > CERCA and CI.Cerca(x, y, 20, 20)
	s = c and math.max(llena(c), math.min(s, masCerca(c))) or math.min(s, CERCA)
	local q = tope(desdeMedio(x, y, s))
	meta, va, quiere = nil, nil, nil
	if not seguir then M.suelto = nil end
	if ya or not A.Prendido() or not raiz:IsVisible() then
		viaje = nil
		v.x, v.y, v.s = q.x, q.y, q.s
		lapiz = nil
		CI.Ya(v.s, M.Debajo(v))
		return M.Dibujar()
	end
	local W = ven[3] - ven[1]
	local x0, y0 = medio(v)
	local x1, y1 = medio(q)
	local w0, w1, d = W / v.s, W / q.s, math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
	local c = { x0 = x0, y0 = y0, w0 = w0, dx = x1 - x0, dy = y1 - y0, d = d, W = W, fin = q, t = 0 }
	if d < 0.5 then
		c.S = math.log(w1 / w0) / RHO
		if math.abs(c.S) < 0.004 then
			viaje = nil
			v.x, v.y, v.s = q.x, q.y, q.s
			return M.Dibujar()
		end
	else
		local b0 = (w1 ^ 2 - w0 ^ 2 + RHO ^ 4 * d * d) / (2 * w0 * RHO ^ 2 * d)
		local b1 = (w1 ^ 2 - w0 ^ 2 - RHO ^ 4 * d * d) / (2 * w1 * RHO ^ 2 * d)
		c.r0 = math.log(math.sqrt(b0 * b0 + 1) - b0)
		c.S = (math.log(math.sqrt(b1 * b1 + 1) - b1) - c.r0) / RHO
	end
	c.dura = math.min(1.5, math.max(0.45, 0.3 + 0.32 * math.abs(c.S)))
	viaje = c
end
function M.IrAZona(id, ya)
	local U = P.ZONAS[id]
	if not U then return end
	local W, H = ven[3] - ven[1], ven[4] - ven[2]
	M.Ir(U[1] + U[3] / 2, U[2] + U[4] / 2, math.max(1.32, math.min(2, W / U[3] * 1.04, H / U[4] * 1.04)), ya)
end
-- adentro de una ciudad, con ese lugar a la vista (en % de su plano); sin lugar, el medio
function M.IrACiudad(id, x, y, ya)
	local c = CI.D[id]
	local a, b, s = CI.Encuadre(c, x or 50, y or 50, ven[3] - ven[1], ven[4] - ven[2])
	M.Ir(a, b, s, ya)
end
-- encuadra esos lugares ({ { x, y } }, en u), sin pasarse de cerca
function M.Encuadrar(T, cerca, ya)
	local a, b, c, d = 1e9, -1e9, 1e9, -1e9
	for _, q in ipairs(T) do a, b, c, d = math.min(a, q.x or q[1]), math.max(b, q.x or q[1]), math.min(c, q.y or q[2]), math.max(d, q.y or q[2]) end
	if b < a then return end
	local W, H = ven[3] - ven[1] - 110, ven[4] - ven[2] - 100
	M.Ir((a + b) / 2, (c + d) / 2, math.min(cerca or 1.6, W / math.max(1, b - a), H / math.max(1, d - c)), ya)
end
function M.Salir() -- un paso hacia afuera: de la zona al continente, y de ahí al mundo
	local x, y = medio(v)
	Z.sonar("elegir")
	local c = CI.Toda()
	if c then return M.Ir(c.cx, c.cy, 2) end
	if v.s > 0.8 then M.Ir(x > 1480 and 2430 or 560, y, 0.62) else M.Ir(MW / 2, MH / 2, LEJOS) end
end
local function mover(dt)
	if meta then
		local d = meta - math.log(v.s)
		local cruza = (v.s > CERCA * 1.01) ~= (math.exp(meta) > CERCA * 1.01) -- entrar o salir de una ciudad lleva un poco más
		local fin = math.abs(d) < 0.002 or not A.Prendido()
		v.s = fin and math.exp(meta) or math.exp(math.log(v.s) + d * (1 - math.exp(-dt * (cruza and 9 or 18))))
		v.x, v.y = ancla[3] - ancla[1] / v.s, ancla[4] - ancla[2] / v.s
		tope(v, nil, ancla[5])
		if resto then
			local k = fin and 0 or math.exp(-dt * 9)
			resto[1], resto[2] = resto[1] * k, resto[2] * k
			v.x, v.y = v.x + resto[1] / v.s, v.y + resto[2] / v.s
			tope(v, true)
			if math.abs(resto[1]) + math.abs(resto[2]) < 1 then resto = nil end
		end
		if fin and not resto then meta = nil end
		return true
	elseif viaje then
		local c = viaje
		c.t = c.t + dt
		if c.t >= c.dura then
			v.x, v.y, v.s = c.fin.x, c.fin.y, c.fin.s
			viaje = nil
			return true
		end
		local k = A.suave(c.t / c.dura) * c.S
		local w, u
		if c.r0 then
			w = c.w0 * cosh(c.r0) / cosh(RHO * k + c.r0)
			u = c.w0 / (RHO ^ 2 * c.d) * (cosh(c.r0) * tanh(RHO * k + c.r0) - sinh(c.r0))
		else w, u = c.w0 * math.exp(RHO * k), A.suave(c.t / c.dura) end
		local q = desdeMedio(c.x0 + c.dx * u, c.y0 + c.dy * u, c.W / w)
		v.x, v.y, v.s = q.x, q.y, q.s
		return true
	end
end
-- pasar solo de un tamaño a otro, sin mover lo que está al medio
local function pasar(dt)
	if not va then return end
	local x, y = medio(v)
	local d = math.log(va) - math.log(v.s)
	local fin = math.abs(d) < 0.004 or not A.Prendido()
	local q = desdeMedio(x, y, fin and va or math.exp(math.log(v.s) + d * (1 - math.exp(-dt * 8))))
	v.x, v.y, v.s = q.x, q.y, q.s
	tope(v, true)
	if fin then
		va = nil
		if v.s > CERCA * 1.01 and not M.agarrado then M.Acomodar() end
	end
	return true
end
local function salirDe() -- arrastrando más allá de la ciudad: el país se ve a su tamaño, y se sigue de largo
	dejada, quiere, va = M.Debajo(v), v.s, CERCA
end
-- agarrar el mapa en medio de un viaje o de la rueda: a medio entrar en una ciudad no se queda
local function agarrar()
	local hacia = viaje and viaje.fin.s or meta and math.exp(meta)
	meta, viaje, resto = nil, nil, nil
	if hacia and v.s > CERCA then
		local c = M.Debajo(v)
		if not c or hacia <= CERCA * 1.01 then va = CERCA elseif v.s < llena(c) then va = llena(c) end
	end
end
local function arrastrar(dx, dy) -- en píxeles
	if dx == 0 and dy == 0 then return end
	M.suelto = true
	v.x, v.y = v.x - dx / v.s, v.y - dy / v.s
	tope(v, true)
	if v.s > CERCA * 1.01 and not va then
		local q = tope({ x = v.x, y = v.y, s = v.s })
		if math.max(math.abs(v.x - q.x), math.abs(v.y - q.y)) * v.s > SUELTA then salirDe() end
	end
	if dejada then
		local x, y = medio(v)
		if x < dejada.x0 or x > dejada.x1 or y < dejada.y0 or y > dejada.y1 then dejada = nil end
	end
end
-- al soltar: si quedó un poco corrida, vuelve; y si venías mirando ciudades de cerca y la que quedó al medio es una, se abre
local function soltarMapa()
	if va then return end
	if v.s > CERCA * 1.01 then return M.Acomodar() end
	if dejada or v.s < CI.ABRE then return end
	local x, y = medio(v)
	local c = CI.Cerca(x, y, 0, 0)
	if not (c and math.abs(x - c.cx) < (c.x1 - c.x0) * 0.35 and math.abs(y - c.cy) < (c.y1 - c.y0) * 0.35) then return end
	if quiere and v.s >= CERCA * 0.99 then M.Ir(x, y, quiere, nil, true)
	elseif c.p <= 0 and v.s < c.abre then M.Ir(x, y, c.abre * 1.08, nil, true) end -- una más chica: un paso más cerca y se abre
end
function M.Quieto() return not (meta or viaje or va) end
function M.Parar() -- a su lugar, ya: antes de doblar la lámina
	if meta then
		v.s = math.exp(meta)
		v.x, v.y = ancla[3] - ancla[1] / v.s, ancla[4] - ancla[2] / v.s
		tope(v, nil, ancla[5])
	elseif viaje then v.x, v.y, v.s = viaje.fin.x, viaje.fin.y, viaje.fin.s
	elseif va then
		local x, y = medio(v)
		local q = tope(desdeMedio(x, y, va))
		v.x, v.y, v.s = q.x, q.y, q.s
	end
	meta, viaje, va, quiere, resto = nil, nil, nil, nil, nil
	CI.Ya(v.s, M.Debajo(v))
	M.Secar()
	M.Dibujar()
end
-- la ventana: plegada, abierta o, con doblando, la hoja derecha entera
function M.Ventana(abierta, doblando)
	ven = doblando and SINCANTO or abierta and ABIERTA or PLEGADA
	mapa:ClearAllPoints()
	mapa:SetPoint("TOPLEFT", raiz, "TOPLEFT", ven[1] - C.px2, C.y0 - ven[2])
	mapa:SetSize(ven[3] - ven[1], ven[4] - ven[2])
end
function M.Afuera(a) afuera = a end
-- después de abrir o plegar: si el dibujo quedó corrido, se acomoda deslizándose
function M.Acomodar()
	local q = tope({ x = v.x, y = v.y, s = v.s })
	local c = q.s > CERCA and M.Debajo(q)
	if not (c and q.s < llena(c) - 0.01) and math.abs(q.x - v.x) * v.s < 1 and math.abs(q.y - v.y) * v.s < 1 then return end
	local x, y = medio(q)
	M.Ir(x, y, q.s, nil, true)
end
local function cursor() -- desde el punto fijo, en píxeles del libro
	local e = eje:GetEffectiveScale()
	local x, y = GetCursorPosition()
	local cx, cy = eje:GetCenter()
	return x / e - cx, cy - y / e
end
function M.Cursor()
	local x, y = cursor()
	return v.x + x / v.s, v.y + y / v.s
end

-- padre: la página. Arma todo sobre una raíz clavada en el doblez de arriba, que no se mueve al abrir la lámina
function M.Hacer(padre)
	G.PJ.tinta = type(G.PJ.tinta) == "table" and G.PJ.tinta or {}
	raiz = CreateFrame("Frame", nil, padre)
	raiz:SetPoint("TOPLEFT", C.px2, -C.y0)
	raiz:SetSize(C.x1 - C.px2, C.y1 - C.y0)
	raiz:SetFrameLevel(padre:GetFrameLevel() + 22)
	raiz.quieto = true
	local b = raiz:GetFrameLevel()
	eje = CreateFrame("Frame", nil, raiz)
	eje:SetSize(2, 2)
	eje:SetPoint("CENTER", raiz, "TOPLEFT", RX - C.px2, C.y0 - RY)
	mapa = CreateFrame("Frame", nil, raiz)
	mapa:SetFrameLevel(b + 1)
	mapa:SetClipsChildren(true)
	mapa:EnableMouse(true)
	mapa:EnableMouseWheel(true)
	M.mapa, M.eje, M.raiz = mapa, eje, raiz
	M.Ventana(false)
	-- el mismo color y el mismo tipo de archivo que las láminas: no se ve dónde terminan
	local papel = mapa:CreateTexture(nil, "BACKGROUND")
	papel:SetAllPoints()
	papel:SetTexture(ARTE .. "papel.blp")
	lienzo = CreateFrame("Frame", nil, mapa)
	lienzo:SetSize(MW, MH)
	lienzo:SetFrameLevel(b + 1)
	nivel("lejos", 0) nivel("medio_kali", 1) nivel("medio_este", 1) nivel("kali", 2) nivel("este", 2) nivel("lapiz_kali", 3) nivel("lapiz_este", 3)
	nivel("fino_lapiz_kali", 4) nivel("fino_lapiz_este", 4)
	niveles.fino_lapiz_kali.fina, niveles.fino_lapiz_este.fina = true, true
	niveles.tinta = CreateFrame("Frame", nil, lienzo)
	niveles.tinta:SetAllPoints()
	niveles.tinta:SetFrameLevel(b + 6)
	local ciudades = CreateFrame("Frame", nil, lienzo)
	ciudades:SetAllPoints()
	ciudades:SetFrameLevel(b + 7)
	CI.Hacer(ciudades, ARTE)
	aguada = CreateFrame("Frame", nil, lienzo)
	aguada:SetAllPoints()
	aguada:SetFrameLevel(b + 8)
	aguada.n = 0
	M.aguada, M.niveles = aguada, niveles
	local rosa = quieta(Z.imagen(aguada, ARTE .. "Rosa.tga", "BACKGROUND"))
	rosa:SetSize(230, 230)
	rosa:SetPoint("CENTER", aguada, "TOPLEFT", 1500, -1290)
	letras = CreateFrame("Frame", nil, mapa)
	letras:SetAllPoints(eje)
	letras:SetFrameLevel(b + 10)
	capa = CreateFrame("Frame", nil, mapa)
	capa:SetAllPoints(eje)
	capa:SetFrameLevel(b + 12)
	M.letras, M.capa = letras, capa
	G.Puertos.Hacer(mapa, eje, b + 11)
	capa.quien = CreateFrame("Frame", nil, capa)
	capa.quien:SetFrameLevel(b + 16)
	capa.quien.s = capa.quien:CreateTexture(nil, "BACKGROUND")
	capa.quien.s:SetTexture(ARTE .. "Gota.tga")
	capa.quien.s:SetVertexColor(238 / 255, 217 / 255, 168 / 255, 0.85)
	capa.quien.s:SetAllPoints()
	capa.quien.l = letra(capa.quien, 17, TINTA_ROJA)
	capa.quien.l:SetPoint("CENTER")
	capa.quien:Hide()
	-- las manchas del pergamino, una sola vez y por encima de todo el dibujo
	grano = CreateFrame("Frame", nil, mapa)
	grano:SetFrameLevel(b + 9)
	grano:SetPoint("TOPLEFT", raiz, "TOPLEFT", C.x0 - C.px2, 0)
	grano:SetSize(C.x1 - C.x0, C.y1 - C.y0)
	local g = grano:CreateTexture(nil, "ARTWORK")
	g:SetAllPoints()
	g:SetTexture(ARTE .. "grano.tga")
	g:SetBlendMode("MOD")
	yo = CreateFrame("Frame", nil, capa)
	yo:SetSize(24, 24)
	yo:SetFrameLevel(b + 17)
	yo.t = quieta(Z.imagen(yo, ARTE .. "Yo.tga", "ARTWORK"))
	yo.t:SetAllPoints()
	yo:Hide()
	cartel = CreateFrame("Frame", nil, mapa)
	cartel:SetFrameLevel(b + 18)
	cartel:SetSize(120, 28)
	cartel:SetPoint("TOPRIGHT", -10, -10)
	for k, q in ipairs({ { MARRON, 0 }, { "F1DFB0", 1.5 }, { MARRON, 3.5 }, { "F1DFB0", 4.3 } }) do
		local t = cartel:CreateTexture(nil, "BACKGROUND", nil, k)
		t:SetColorTexture(Z.hex(q[1]))
		t:SetPoint("TOPLEFT", q[2], -q[2])
		t:SetPoint("BOTTOMRIGHT", -q[2], q[2])
	end
	cartel.t = letra(cartel, 16, "5A1408")
	cartel.t:SetPoint("CENTER", 0, 0.5)
	hacerNombres()

	mapa:SetScript("OnMouseWheel", function(_, d)
		if M.doblando then return end
		local x, y = cursor()
		rueda(d * 0.29, x, y)
	end)
	local agarre
	mapa:SetScript("OnMouseDown", function(_, b_)
		if M.doblando then return end
		G.Puertos.Cerrar()
		if b_ == "RightButton" then return M.Salir() end
		agarrar()
		local x, y = cursor()
		agarre = { x, y, x, y, IsAltKeyDown() } M.agarrado = true -- dónde se agarró, y dónde estaba en el cuadro anterior
	end)
	local function soltar()
		if not agarre then return end
		local x, y = cursor()
		local a = agarre
		agarre, M.agarrado = nil, nil
		soltarMapa()
		if a[5] and math.abs(x - a[1]) + math.abs(y - a[2]) < 6 and M.alAlt then M.alAlt(v.x + x / v.s, v.y + y / v.s) end
	end
	mapa:SetScript("OnMouseUp", soltar)
	-- con Alt apretado, el redondel acompaña al cursor: ahí va a quedar la marca
	local hueco = CreateFrame("Frame", nil, capa)
	hueco:SetSize(30, 30)
	hueco.t = Z.pieza(hueco, "hueco", 30)
	hueco.t:SetVertexColor(Z.hex(TINTA_ROJA))
	hueco:Hide()
	local falta = 0
	raiz:SetScript("OnUpdate", function(_, dt)
		dt = math.min(dt, 0.05)
		if not M.doblando then preparar() end
		local movio = mover(dt)
		if agarre then
			local x, y = cursor()
			arrastrar(x - agarre[3], y - agarre[4])
			agarre[3], agarre[4] = x, y
			movio = true
		end
		if pasar(dt) then movio = true end
		falta = falta - dt
		if falta <= 0 then
			falta = 0.1
			local x, y = yo.x, yo.y
			ponerYo()
			if yo.x ~= x or yo.y ~= y then movio = true end
		end
		if lapiz and lapiz ~= lapizMeta then
			local d = lapizMeta - lapiz
			lapiz = lapiz + math.max(-dt / 0.55, math.min(dt / 0.55, d))
			movio = true
		end
		if not M.doblando and CI.Andar(dt, v.s, M.Debajo(viaje and viaje.fin or v)) then movio = true end
		if movio or afinando then M.Dibujar() end
		local si = IsAltKeyDown() and mapa:IsMouseOver() and not M.doblando
		hueco:SetShown(si)
		if si then
			local x, y = cursor()
			hueco:SetPoint("CENTER", eje, "CENTER", x, -y)
		end
	end)
	raiz:SetScript("OnShow", function()
		wipe(mirar)
		ponerYo()
		M.Dibujar()
	end)
	raiz:SetScript("OnHide", function()
		agarre, hueco.va, M.agarrado = nil, nil, nil
		if meta or viaje or va then M.Parar() elseif v.s > CERCA * 1.01 then tope(v) end
	end)
	raiz:RegisterEvent("MAP_EXPLORATION_UPDATED")
	raiz:SetScript("OnEvent", function() M.Pisado() end)
	ponerYo()
	return raiz
end
