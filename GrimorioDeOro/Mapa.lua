-- La página del mapa: siempre el mismo dibujo, y al margen las notas de lo que se está mirando: tus marcas, un lugar, por dónde sale algo o un recorrido.
local _, G = ...
local L, Z, A, K, M, F = G.Libro, G.Piezas_, G.Animar, G.Marcas, G.Atlas, G.Pliego
local en = Z.en
local MARGEN, H = Z.MARGEN, Z.HOJA
local PAGINA = "Mis marcas"
local X = {}
G.Mapa = X
local tema, vino -- lo que se está mostrando (nada: tus marcas), y la página desde donde se pidió
local elegida -- la nota elegida, por su clave
local T, titulo, dice = {}, PAGINA, nil -- las notas de ahora
local LEJANO = "cruzando el mar"
local visto, vistaDe = {}, nil -- las marcas que ya se escribieron una vez, y para qué se acomodó la vista
local pagina

-- ---- qué se muestra. Cada nota: { clave, n, t, d, m (la marca), l (el lugar), mapa, x, y, zona (es una zona entera), tipo, hecha, punto, notas }
local function nota(e)
	T[#T + 1] = e
	if e.mapa and e.x and not e.zona then e.ux, e.uy = M.Lugar(e.mapa, e.x, e.y) end
	return e
end
local function deMarca(l) -- la marca puesta en ese lugar, si hay
	return l and K.Buscar(l) or nil
end
local function misMarcas()
	titulo, dice = PAGINA, nil
	local vistos = {}
	for _, q in ipairs(K.Lista()) do
		local m = q.m
		local para, quien, precio = K.Para(m), m.t and m.quien, (m.precio or 0) > 0 and not m.hecha and G.Plata(m.precio) or nil
		local e = nota({ clave = m, n = q.n, t = K.Nombre(m), d = quien and para .. " · " .. quien or para, corto = para, breve = precio, m = m, l = m, mapa = m.mapa, x = m.x, y = m.y, tipo = "cruz", hecha = m.hecha ~= nil })
		e.repetida = q.n and vistos[q.n] -- dos en el mismo sitio llevan una sola cruz
		if q.n then vistos[q.n] = true end
		e.notas = { (m.quien and m.quien .. ", " or "") .. G.NombreMapa(m.mapa) .. string.format(" (%.0f, %.0f).", m.x, m.y), m.hecha and "Mañana se borra sola." or nil }
	end
end
local function unLugar(l)
	titulo, dice = "Dónde está", nil
	local m = deMarca(l)
	local que = l.t and l.quien
	nota({ clave = "lugar", t = l.t or l.quien or l.zona, d = que or l.quien and l.zona or string.format("(%.0f, %.0f)", l.x, l.y), m = m, l = l, mapa = l.mapa, x = l.x, y = l.y, tipo = "cruz", hecha = m and m.hecha ~= nil })
end
local function unaCriatura(l)
	titulo, dice = "Dónde vive", nil
	local z = l.zonas[1]
	local nivel = l.a and "Nivel " .. (l.a == l.b and l.a or l.a .. " a " .. l.b)
	local suelta = l.id and (C_Item.GetItemInfo(l.id) or G.Juego.Ficha(l.id))
	local e = nota({ clave = "lugar", t = l.quien, d = (nivel and nivel .. " · " or "") .. l.zona, corto = nivel or l.zona, l = l, m = deMarca(l), mapa = z.mapa, x = l.x, y = l.y, tipo = "cruz" })
	e.notas = { suelta and (l.como or "Suelta: ") .. suelta or nil, z.n > 1 and "Anda por la parte pintada." or nil }
end
local function unasZonas(l)
	titulo, dice = l.quien, nil
	local Zs, que = G.MejoresZonas(l.territorios)
	if not Zs[1] then for k = 1, math.min(3, #l.territorios) do Zs[k] = l.territorios[k] end end
	local cual
	for _, z in ipairs(Zs) do if elegida == z.mapa or type(elegida) == "string" and elegida:match("^(%d+):") == tostring(z.mapa) then cual = z end end
	cual = cual or Zs[1]
	if not elegida then elegida = cual.mapa end
	for _, z in ipairs(Zs) do
		local n = G.ZonaRecoleccion[z.mapa]
		local color, porque, molesta = G.SobreZona(z.mapa)
		nota({ clave = z.mapa, zona = true, mapa = z.mapa, t = z.nombre, d = n and "Nivel " .. n[1] .. " a " .. n[2] .. (que == 3 and ", todavía no" or "") or "", punto = color, cuenta = z.n and z.n .. " " .. G.CosaDeZona(z.tipo)[2] or nil, abierta = z == cual, notas = { porque .. ".", molesta and molesta .. "." or nil } })
		if z == cual and z.lugares then
			for k, r in ipairs(G.RinconesDe(z)) do
				local cosa = G.CosaDeZona(z.tipo)[2]
				nota({ clave = z.mapa .. ":" .. k, n = k, sub = true, t = r[3] .. " " .. cosa .. (z.tipo == "f" and " juntos" or " juntas"), d = "", l = { mapa = z.mapa, x = r[1], y = r[2], quien = l.quien, zona = z.nombre, icono = l.icono }, m = deMarca({ mapa = z.mapa, x = r[1], y = r[2] }), mapa = z.mapa, x = r[1], y = r[2], tipo = "rincon" })
			end
		end
	end
end
local function unRecorrido(l)
	titulo, dice = l.quien, l.dice
	for k, q in ipairs(l.recorrido) do
		local N, ya = {}, {}
		for _, n in ipairs(q.n) do if not ya[n] then ya[n] = true N[#N + 1] = n end end
		local s = #N > 3 and N[1] .. "..." .. N[#N] or table.concat(N, ",")
		nota({ clave = "parada" .. k, n = s, ancho = 26 + 4 * math.min(4, #s), t = q.quien, d = q.zona ~= q.quien and q.zona or "", l = q, m = deMarca(q), mapa = q.mapa, x = q.x, y = q.y, tipo = "parada" })
	end
end
-- lo pintado: por dónde sale o por dónde anda
local function aguada()
	local P = {}
	local function mancha(id, x, y, w, a, dx, dy)
		local ux, uy = M.Lugar(id, x, y)
		if ux then P[#P + 1] = { x = ux, y = uy, ancho = w, alto = w, a = a, espera = math.min(1, math.sqrt((dx or 0) ^ 2 + (dy or 0) ^ 2)) } end
	end
	if not tema then return "", P end
	if tema.zonas and tema.zonas[1].n > 1 then
		local z = tema.zonas[1]
		local U, T_ = G.AtlasDatos.ZONAS[z.mapa], G.PuntosDe(z.puntos)
		for _, p in ipairs(T_) do
			local c = 0 -- donde hay muchas, cada una más tenue: así no se tapa el dibujo
			for _, q in ipairs(T_) do if math.abs(p[1] - q[1]) < 6 and math.abs(p[2] - q[2]) < 9 then c = c + 1 end end
			mancha(z.mapa, p[1], p[2], (U and U[3] or 300) * 0.13, 1 - (1 - 0.55) ^ (1 / c ^ 0.55), (p[1] - tema.x) / 50, (p[2] - tema.y) / 50)
		end
		return "c" .. z.mapa .. tema.quien, P
	elseif tema.territorios then
		local clave = {}
		for _, e in ipairs(T) do if e.zona then
			local z
			for _, q in ipairs(tema.territorios) do if q.mapa == e.mapa then z = q end end
			local U = G.AtlasDatos.ZONAS[e.mapa]
			clave[#clave + 1] = e.mapa
			if U and z.lugares then
				local R = G.RinconesDe(z)[1] or { 50, 50 }
				for _, c in ipairs(G.GrillaDe(z)) do
					local ver = 0.6 * math.min(1, 0.12 + c[3] * 1.15)
					local x, y = (c[1] - 0.5) / G.GRILLA[1] * 100, (c[2] - 0.5) / G.GRILLA[2] * 100
					mancha(e.mapa, x, y, U[3] * G.GRILLA[3], 1 - (1 - ver) ^ (1 / G.GRILLA[4]), (x - R[1]) / 60, (y - R[2]) / 60)
				end
			elseif U then -- la zona entera: unas pocas manchas grandes, como pasadas de pincel
				local B = G.Formas[e.mapa] or { 0.1, 0.9, 0.1, 0.9, 0.5, 0.5 }
				for k, q in ipairs({ { 0, 0, 0.8 }, { -0.24, -0.16, 0.6 }, { 0.24, -0.14, 0.62 }, { -0.2, 0.2, 0.58 }, { 0.22, 0.2, 0.56 } }) do
					mancha(e.mapa, (B[5] + q[1] * (B[2] - B[1])) * 100, (B[6] + q[2] * (B[4] - B[3])) * 100, U[3] * (B[2] - B[1]) * q[3], 0.3, (k - 1) / 5, 0)
				end
			end
		end end
		return "z" .. (tema.quien or "") .. table.concat(clave, " "), P
	end
	return "", P
end

local function laElegida()
	local primera
	for _, e in ipairs(T) do
		if e.clave == elegida then return e end
		if not e.hecha and not primera then primera = e end
	end
	return primera or T[1]
end
-- acerca el mapa a lo elegido; sin nada, a tu personaje
local function mirar(e, ya)
	if not e then
		local id, a, b = K.Yo()
		local x, y
		if id and G.Ciudades.D[id] then return M.IrACiudad(id, a, b, ya) end
		if id then x, y = M.Lugar(id, a, b) end
		if not x then x, y = M.Yo() end
		if x then return M.Ir(x, y, 1.6, ya) end
		return M.Ir(1480, 950, 0.178, ya)
	end
	if e.zona then return M.IrAZona(e.mapa, ya) end
	if not e.ux then return end
	local c = G.Ciudades.D[e.mapa]
	if c then -- adentro de una ciudad: se entra. Al llegar a la página, primero se la ve de afuera y se abre cuando la hoja se apoyó
		if not ya or not G.Animar.Prendido() then return M.IrACiudad(e.mapa, e.x, e.y, ya) end
		M.Ir(c.cx, c.cy, 2, true)
		local de = tema
		return C_Timer.After((L.espera or 0) + 0.25, function()
			if tema == de and L.Abierto() and L.Actual() == PAGINA and M.Quieto() and not M.doblando and M.v.s <= 2.01 then M.IrACiudad(e.mapa, e.x, e.y) end
		end)
	end
	-- vos y ese lugar juntos, si están cerca
	local x, y = M.Yo()
	if x and math.sqrt((x - e.ux) ^ 2 + (y - e.uy) ^ 2) < 230 then return M.Encuadrar({ { x, y }, { e.ux, e.uy } }, 1.75, ya) end
	M.Ir(e.ux, e.uy, 1.6, ya)
end
local function tocar(e)
	elegida = e.clave
	Z.sonar("elegir")
	L.Refrescar()
	mirar(e)
end

-- ---- las notas al margen: una lista en la hoja izquierda y otra, más angosta, en el papel de la lámina abierta
local listas = {}
local function hacerNota(p, k, x, y, w, alto)
	local f = Z.renglon(p, k, x, y, w, alto - 1)
	local angosta = w < 300
	f.w = w
	f.h = CreateFrame("Frame", nil, f) -- lo escrito: una nota nueva se escribe de izquierda a derecha
	f.h:SetPoint("TOPLEFT")
	f.h:SetSize(w, alto - 1)
	f.h:EnableMouse(false)
	f.num = Z.parada(f.h, 22, alto / 2 - 1, 30)
	f.cruz = {}
	for j = 1, 2 do
		local t = Z.imagen(f.h, M.ARTE .. "Cruz.tga", "ARTWORK", (j - 1) / 2, j / 2, 0, 1)
		t:SetVertexColor(Z.hex("A5190D"))
		t:SetSize(24, 24)
		t:SetPoint("CENTER", f.h, "TOPLEFT", 22, -(alto / 2 - 1))
		f.cruz[j] = t
	end
	f.punto = Z.imagen(f.h, M.ARTE .. "Punto.tga", "ARTWORK")
	f.punto:SetSize(10, 10)
	f.borde = Z.imagen(f.h, M.ARTE .. "Punto.tga", "BORDER")
	f.borde:SetVertexColor(Z.hex(Z.TINTA))
	f.borde:SetSize(14, 14)
	f.borde:SetPoint("CENTER", f.punto)
	f.t = en(f.h, 44, angosta and 7 or 9, 15, Z.TINTA, "LEFT", 100)
	f.d = en(f.h, 44, angosta and 28 or 31, 12, Z.SUAVE, "LEFT", 100)
	f.raya = Z.color(f.h, "OVERLAY", Z.SUAVE, 0.8)
	f.raya:SetHeight(1)
	f.m = en(f.h, w - 128, angosta and 28 or 19, angosta and 12 or 14, Z.VINO, "RIGHT", 100)
	f.flecha = Z.imagen(f.h, Z.ARTE .. "Flecha.tga", "ARTWORK")
	f.flecha:SetSize(angosta and 14 or 17, angosta and 14 or 17)
	f.flecha:SetPoint("CENTER", f, "TOPLEFT", w - 14, -(angosta and 35 or alto / 2 - 1))
	f.flecha:SetVertexColor(Z.hex(Z.VINO))
	f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	f:SetScript("OnClick", function(self, tecla)
		local e = self.e
		if tecla == "RightButton" then
			if tema or not e.m then return end
			Z.sonar("quiebra")
			K.Sacar(e.m)
			return L.Refrescar()
		end
		tocar(e)
	end)
	-- la nota y su cruz se señalan una a la otra
	f:HookScript("OnEnter", function(self)
		local q = self.e and M.Marca(self.e.cruz or self.e.clave)
		if q then q:Latir(true) end
	end)
	f:HookScript("OnLeave", function(self)
		local q = self.e and M.Marca(self.e.cruz or self.e.clave)
		if q then q:Latir(false) end
	end)
	return f
end
-- está del otro lado del mar: no hay camino para dibujar ni distancia para decir
local function cruzaElMar(e)
	local x = M.Yo()
	return x and e and e.ux and not e.zona and (x > 1480) ~= (e.ux > 1480)
end
local function cuanto(e, yo) -- a qué distancia y hacia dónde
	if e and not e.hecha and not e.zona and e.mapa and e.x then return K.Hasta(e, yo) end
end
local function medir(f, yo)
	local e = f.e
	local d, giro = cuanto(e, yo)
	f.m:SetText(e and e.cuenta or d and K.Metros(d) or "")
	f.flecha:SetShown(d ~= nil)
	if d then f.flecha:SetRotation(giro) end
end
local function escribir(f, e, nueva)
	f.e = e
	local angosta = f.w < 300
	f:marcar(e == T.ve or e.zona and e.abierta and T.ve and T.ve.sub == nil)
	local x = e.zona and 24 or 44
	f.num:SetShown(e.n ~= nil)
	if e.n then f.num:Poner(e.n, "papel") end
	f.num.t:SetTextColor(Z.hex(e.tipo == "rincon" and "5A2A08" or Z.VINO))
	for _, t in ipairs(f.cruz) do t:SetShown(not e.n and not e.zona) t:SetAlpha(e.hecha and 0.45 or 1) end
	f.punto:SetShown(e.zona == true)
	f.borde:SetShown(e.zona == true)
	if e.zona then
		local c = e.punto
		f.punto:SetVertexColor(c[1] * 0.75, c[2] * 0.75, c[3] * 0.75)
		f.punto:SetPoint("CENTER", f.h, "TOPLEFT", 12, -(angosta and 16 or 18))
	end
	local derecha = e.zona and 6 or 28
	f.m:ClearAllPoints()
	f.m:SetPoint("TOPRIGHT", f, "TOPRIGHT", -derecha, angosta and -28 or -19)
	local resto = angosta and f.w - x - 14 or f.w - x - 120
	for _, t in ipairs({ f.t, f.d }) do
		t:ClearAllPoints()
		t.ancho = t == f.t and resto or angosta and (e.cuenta or cuanto(e, K.MiLugar())) and resto - 72 or resto
		t:SetWidth(t.ancho)
	end
	local solo = e.d == "" and not angosta
	f.t:SetPoint("TOPLEFT", x, -(solo and 18 or angosta and 7 or 9))
	f.d:SetPoint("TOPLEFT", x, -(angosta and 28 or 31))
	Z.nombre(f.t, e.t, 15, angosta, 12, 12)
	if angosta then -- un nombre largo va en dos renglones, y lo demás baja un poco
		local baja = f.t.renglones and 3 or 0
		f.t:SetPoint("TOPLEFT", x, -(f.t.renglones and 3 or 7))
		f.d:SetPoint("TOPLEFT", x, -(28 + baja))
		f.m:SetPoint("TOPRIGHT", f, "TOPRIGHT", -derecha, -28 - baja)
		f.flecha:SetPoint("CENTER", f, "TOPLEFT", f.w - 14, -(35 + baja))
	end
	f.t:SetTextColor(Z.hex(e.hecha and Z.SUAVE or Z.TINTA))
	Z.mejor(f.d, e.d, e.corto or e.d, angosta and e.breve or nil)
	f.d:SetTextColor(Z.hex(e.hecha and Z.VERDE or Z.SUAVE))
	f.raya:SetShown(e.hecha == true)
	f.raya:SetPoint("TOPLEFT", x, -(angosta and 16 or 18))
	f.raya:SetWidth(math.max(10, math.min(resto, f.t:GetStringWidth())))
	f.nombre, f.notas = e.t, {}
	for _, s in pairs(e.notas or {}) do f.notas[#f.notas + 1] = s end
	f.notas[#f.notas + 1] = "Clic: verla en el mapa." .. (not tema and e.m and " Clic derecho: sacarla." or "")
	if nueva and A.Prendido() and f:IsVisible() then
		f.h:SetClipsChildren(true)
		A.Ir(f.h, 0.55, function(t) f.h:SetWidth(math.max(1, f.w * t)) end, A.suave, M.demora or 0, function() f.h:SetClipsChildren(false) end)
	elseif not A.Moviendo(f.h) then f.h:SetWidth(f.w) end
end
local function hacerLista(p, x, y, w, filas, alto)
	local q = { p = p, f = {}, filas = filas }
	for k = 1, filas + 1 do q.f[k] = hacerNota(p, k, x, y + (k - 1) * alto, w, alto) end
	q.barra = Z.bajar(p, x + w + 4, y, filas * alto, function() L.Refrescar() end)
	q.barra.Fluida(alto, q.f) -- el renglón de más entra mientras corre
	Z.rueda(p, q.barra, nil)
	listas[#listas + 1] = q
	return q
end

-- ---- lo que se puede hacer con la elegida. Va al pie de la hoja izquierda y, con la lámina abierta, debajo de las notas
local pies = {}
local function hacerPie(p, x, y, w)
	local q = CreateFrame("Frame", nil, p)
	local ancha = w > 300
	q:SetPoint("TOPLEFT", x, -y)
	q:SetSize(w, ancha and 120 or 116)
	q.t = en(q, 0, 0, 17, Z.VINO, "LEFT", w - 40, nil, true)
	q.d = en(q, 0, ancha and 24 or 4, 13, Z.TINTA, "LEFT", w - 40)
	q.t:SetShown(ancha)
	q.c = Z.campo(q, 0, ancha and -1 or 0, ancha and 250 or w, 22, 40)
	Z.ayuda(q.c, "Nombre de tu marca", "Escribí para qué es y apretá Entrar.")
	q.c:HookScript("OnEditFocusLost", function(self)
		local m, s = T.ve and T.ve.m, strtrim(self:GetText() or "")
		if m and not m.clave then m.t = s ~= "" and s or nil end
		L.Refrescar(true)
	end)
	q.chinche = Z.sellar(q, w - 18, 14, 32)
	local y1 = ancha and 48 or 28
	q.sigue = Z.casilla(q, 0, y1, "Seguirla", function() return T.ve and T.ve.m and T.ve.m.elegida end, function(v)
		local e = T.ve
		if not e then return end
		if v then K.Elegir(e.m or K.Poner(e.l)) else K.Soltar(e.m) end
		L.Refrescar(true)
	end, 104, "La flecha del juego te lleva hasta ahí.")
	q.sacar = Z.boton(q, 112, y1, ancha and 100 or w - 112, 24, "Sacar", nil, function()
		local e = T.ve
		if not (e and e.m) then return end
		Z.sonar("quiebra")
		if not tema then elegida = nil end
		K.Sacar(e.m)
		L.Refrescar()
	end, 12)
	local y2 = ancha and 84 or 68 -- en el papel abierto, el doblez pasa entre los dos renglones
	q.juego = Z.boton(q, 0, y2, 130, 24, "Mapa del juego", nil, function() G.VerEnJuego(T.ve and (T.ve.l or T.ve)) end, 12)
	Z.ayuda(q.juego, "Mapa del juego", "Lo abre en esa zona. Al cerrarlo, vuelve el libro.")
	q.pasar = Z.casilla(q, ancha and 144 or 0, ancha and y2 or y2 + 28, "Con mis marcas", function() return G.PJ.enElJuego end, function(v) G.MarcasEnJuego(v) end, 170, "Las dibuja también en el mapa del juego. Ahí, Alt + clic deja otra.")
	pies[#pies + 1] = q
	return q
end
local function ponerPie(q)
	local e = T.ve
	local ancha = q:GetWidth() > 300
	local m = e and e.m
	local suya = m and not m.clave and not m.quien -- una marca que dejaste vos: tiene el nombre que le quieras poner
	local hay = e ~= nil and not e.zona
	q.t:SetShown(ancha and e ~= nil and not suya)
	q.d:SetShown(e ~= nil and (ancha or not suya and hay))
	q.c:SetShown(suya or false)
	if suya and not q.c:HasFocus() then q.c:SetText(m.t or "Tu marca") end
	if e then
		Z.nombre(q.t, e.t, 17)
		local sitio = e.x and string.format("(%.0f, %.0f)", e.x, e.y) or ""
		local mar = cruzaElMar(e) and LEJANO or nil
		if e.zona then q.d:SetText(e.d)
		elseif ancha then
			local s = (e.d ~= "" and e.d .. " " or "") .. (e.d:find("%(%d") and "" or sitio)
			Z.mejor(q.d, mar and s .. ", " .. mar or s, mar and sitio .. ", " .. mar or s)
		else Z.mejor(q.d, mar and sitio .. ", " .. mar or sitio, sitio) end
	end
	q.sigue:SetShown(hay and not e.hecha)
	q.sigue:refrescar()
	q.sacar:SetShown(m ~= nil and not tema)
	q.chinche:Llevar(tema and hay and e.l or nil)
	q.pasar:refrescar()
end

-- ---- la página
local function hacer(p)
	pagina = p
	p.sinAdorno, p.listas = true, listas
	-- lo que la lámina abierta tapa: mientras está abierta no se dibuja
	local h = CreateFrame("Frame", nil, p)
	h:SetPoint("TOPLEFT")
	h:SetSize(MARGEN + H + 24, 530)
	p.hoja = h
	p.titulo = Z.titulo(h, MARGEN, PAGINA)
	p.pregunta = Z.pregunta(h, MARGEN, 14, "El recorrido")
	p.volver = Z.pasar(h, MARGEN + H - 190, 12, 190, "Volver", true, function() X.Volver() end)
	p.volver.t:ClearAllPoints() -- pegado a la derecha, con su flecha adelante
	p.volver.t:SetPoint("RIGHT", 0, 0)
	p.volver.i:ClearAllPoints()
	p.orden = en(h, MARGEN + 200, 21, 12, Z.SUAVE, "RIGHT", H - 200)
	hacerLista(h, MARGEN, 48, H, 6, 54)
	hacerPie(h, MARGEN, 390, H)
	-- sin marcas: cómo se hace una, con el dibujo que hay que buscar
	local v = CreateFrame("Frame", nil, h)
	v:SetPoint("TOPLEFT", MARGEN, -130)
	v:SetSize(H, 200)
	v.s = Z.chinche(v, H / 2, 50, 64)
	v.s:EnableMouse(false)
	en(v, 0, 104, 15, Z.TINTA, "CENTER", H):SetText("Tocá este redondel donde lo veas")
	en(v, 0, 128, 12, Z.SUAVE, "CENTER", H):SetText("En recetas, instructores, misiones y vendedores.")
	en(v, 0, 146, 12, Z.SUAVE, "CENTER", H):SetText("O en este mapa, con Alt + clic.")
	p.vacia = { v }
	-- la derecha: el mapa, a hoja entera
	local raiz = M.Hacer(p)
	F.Hacer(raiz)
	-- lo escrito en el papel de la lámina abierta
	local C = M.CAJA
	local q = CreateFrame("Frame", nil, raiz)
	q:SetFrameLevel(raiz:GetFrameLevel() + 19)
	q:SetPoint("TOPLEFT", -C.px2, C.y0) -- con las medidas de la hoja
	q:SetSize(C.px1 - 6, C.y1)
	q:EnableMouse(true)
	q:Hide()
	p.margen = q
	local W = 206
	q.titulo = Z.texto(q, 25, Z.VINO, "LEFT", W, true)
	q.titulo:SetPoint("TOPLEFT", MARGEN, -10)
	Z.pluma(q, MARGEN, 44, W, 2)
	Z.pluma(q, MARGEN, 47, W * 0.62, 1)
	hacerLista(q, MARGEN - 14, 54, W + 8, 5, 48)
	hacerPie(q, MARGEN, 302, W)
	local u = CreateFrame("Frame", nil, q) -- lo mismo que en la hoja, a la medida de este margen
	u:SetPoint("TOPLEFT", MARGEN, -96)
	u:SetSize(W, 170)
	u.s = Z.chinche(u, W / 2, 34, 52)
	u.s:EnableMouse(false)
	for k, t in ipairs({ "Tocá este redondel", "donde lo veas" }) do en(u, 0, 62 + k * 19, 15, Z.TINTA, "CENTER", W):SetText(t) end
	for k, t in ipairs({ "En recetas, instructores,", "misiones y vendedores.", "O en el mapa, con Alt + clic." }) do en(u, 0, 110 + k * 17, 12, Z.SUAVE, "CENTER", W):SetText(t) end
	p.vacia[2] = u
	q.volver = Z.pasar(q, MARGEN, 426, W, "Volver", true, function() X.Volver() end)
	function F.escrito(t) q:SetAlpha(t) end
	-- el papel de la lámina siempre va encima de lo escrito en la hoja izquierda, y ese texto se corta justo en su borde
	local entera = h:GetWidth()
	function F.alDoblar()
		local alto = 0
		local function mirar_(f)
			alto = math.max(alto, f:GetFrameLevel())
			for _, c in ipairs({ f:GetChildren() }) do mirar_(c) end
		end
		mirar_(h)
		F.orden = alto .. " contra " .. raiz:GetFrameLevel() -- para la autoprueba: cómo lo había dejado el juego
		if raiz:GetFrameLevel() <= alto then raiz:SetFrameLevel(alto + 1) end
		h:SetClipsChildren(true)
	end
	function F.alBorde(x) -- sin x, como siempre
		if not x then h:SetClipsChildren(false) end
		h:SetWidth(x and math.max(1, math.min(entera, x)) or entera)
	end
	function F.alCambiar(si)
		F.alBorde()
		q:SetShown(si)
		q:SetAlpha(si and 0 or 1)
		h:SetShown(not si)
		if L.Actual() == PAGINA then L.Refrescar(true) end
	end
	function F.alPlegar()
		q:Hide()
		h:Show()
	end
	-- Alt + clic deja una marca donde quieras
	function M.alAlt(ux, uy)
		local z = M.Zona(ux, uy)
		if not z then return Z.sonar("no") end
		z.zona, z.icono = G.NombreMapa(z.mapa), "Interface\\Icons\\INV_Misc_Map_01"
		local m = K.Poner(z)
		if not m then return end
		Z.sonar("sello")
		if tema then tema, vino = nil, nil end
		elegida = m
		vistaDe = "marcas" -- queda donde la dejaste: el mapa no se mueve
		L.Refrescar()
	end
	-- antes de pasar la hoja la lámina se pliega; al volver, se abre otra vez
	function p.antesDeIr(sigue)
		if M.doblando then F.Ya() end
		if not F.Abierta() then return end
		F.Poner(false, sigue)
		return true
	end
	-- mientras la mirás, las distancias te siguen
	local va = 0
	p:HookScript("OnUpdate", function(_, dt)
		va = va + dt
		if va < 1 then return end
		va = 0
		if L.Actual() == PAGINA and not L.PasandoHoja() then X.Distancias() end
	end)
end
function X.Distancias()
	local yo = K.MiLugar()
	for _, q in ipairs(listas) do for _, f in ipairs(q.f) do if f:IsShown() and f.e then medir(f, yo) end end end
end
local function refrescar(p)
	wipe(T)
	if not tema then misMarcas() elseif tema.recorrido then unRecorrido(tema) elseif tema.territorios then unasZonas(tema) elseif tema.zonas then unaCriatura(tema) else unLugar(tema) end
	T.ve = laElegida()
	if L.espera then M.demora = L.espera + 0.1 end
	local C = p.margen
	Z.nombre(p.titulo, titulo, 25)
	Z.nombre(C.titulo, titulo, 25)
	local de = tema and vino
	for _, b in ipairs({ p.volver, C.volver }) do
		b:SetShown(de ~= nil)
		if de then b:Poner("Volver a " .. de) end
	end
	if de then
		p.volver.i:ClearAllPoints()
		p.volver.i:SetPoint("RIGHT", p.volver.t, "LEFT", -2, 0)
	end
	p.orden:SetText(not tema and #T > 1 and "La más cercana, primero" or "")
	p.pregunta:Mostrar(MARGEN + math.ceil(p.titulo:GetStringWidth()) + 10, dice)
	for _, v in ipairs(p.vacia) do v:SetShown(#T == 0) end
	-- las notas
	local yo = K.MiLugar()
	for _, q in ipairs(listas) do
		local desde = q.barra.ajustar(#T, q.filas)
		for k, f in ipairs(q.f) do
			local e = T[desde + k]
			if not q.barra.Cabe(k) then e = nil end
			f:SetShown(e ~= nil)
			if e then
				escribir(f, e, not tema and visto.ya and not visto[e.clave])
				medir(f, yo)
			else f.e = nil end
		end
	end
	for _, q in ipairs(pies) do ponerPie(q) end
	-- el mapa
	M.Aguada(aguada())
	local C_, por = {}, {}
	for _, e in ipairs(T) do
		if e.ux and not e.repetida then
			local m = { x = e.ux, y = e.uy, mapa = e.mapa, nombre = e.t, n = e.n, tipo = e.tipo, ancho = e.ancho, hecha = e.hecha, clave = e.clave, elegida = e == T.ve, nueva = not tema and visto.ya and not visto[e.clave] or nil }
			m.alTocar = function() tocar(e) end
			m.alApuntar = function(si) for _, q in ipairs(listas) do for _, f in ipairs(q.f) do if f.e and f:IsVisible() and (f.e == e or f.e.cruz == e.clave) then f.Brillar(si and 1 or 0, si and 0.12 or 0.25) end end end end
			m.cartel = function(juntas)
				if juntas > 1 then
					G.CT(juntas .. " marcas")
					return G.CL("Clic: acercarse.", 0.6, 0.9, 0.6)
				end
				G.CT(e.t)
				if e.d ~= "" then G.CL(e.d, 1, 1, 1) end
				local d = K.Hasta(e, K.MiLugar())
				if d and not e.hecha then G.CL(K.Metros(d), 0.6, 0.9, 0.6) end
			end
			C_[#C_ + 1] = m
			if e.n then por[e.n] = e.clave end
		elseif e.repetida then e.cruz = por[e.n] end
	end
	local ve = T.ve
	M.deQuien = ve and ve.mapa
	M.Marcas(C_, ve and ve.ux and not ve.hecha and (not cruzaElMar(ve) or G.Ciudades.D[ve.mapa]) and not (tema and tema.recorrido) and { clave = ve.cruz or ve.clave, puerta = cruzaElMar(ve) } or nil, tema and tema.recorrido ~= nil)
	if not tema then
		for _, e in ipairs(T) do visto[e.clave] = true end
		visto.ya = true
	end
	-- la vista se acomoda cuando cambia lo que se mira, no cada vez que algo se vuelve a escribir
	-- tus marcas: la primera vez, donde está tu personaje; después, como la dejaste (pedido del 1/1/2027). Tocar una marca sí la mueve: eso lo hace "tocar"
	local cosa = tema or "marcas"
	if cosa ~= vistaDe then
		local primera = vistaDe == nil
		local ya = primera or L.espera ~= nil
		vistaDe = cosa
		if tema and tema.recorrido then
			local P = {}
			for _, e in ipairs(T) do if e.ux then P[#P + 1] = { e.ux, e.uy } end end
			M.Encuadrar(P, 1.6, ya)
		elseif tema then mirar(ve, ya)
		elseif primera then mirar(nil, ya) end
	end
	-- quedó abierta la última vez: se despliega sola cuando la hoja se apoyó
	if G.PJ.lamina and not F.Abierta() and not M.doblando and L.espera then
		C_Timer.After(L.espera + 0.3, function()
			if L.Abierto() and L.Actual() == PAGINA and not L.PasandoHoja() and G.PJ.lamina then F.Poner(true) end
		end)
	end
end
L.Pagina(PAGINA, hacer, refrescar)

function X.Volver()
	local de = vino
	tema, vino, elegida = nil, nil, nil
	L.Ir(de or "Inicio")
end
-- el redondel del pie: tus marcas. Con otra cosa en el mapa, primero vuelve a ellas
function X.MisMarcas()
	if L.Actual() == PAGINA and tema then
		tema, vino, elegida = nil, nil, nil
		L.Refrescar()
		return true
	end
	tema, vino, elegida = nil, nil, nil
end
function X.Tema() return tema end
function X.DeDonde() return tema and vino end -- la página desde donde se pidió lo que se ve
function X.Elegida() return T.ve end
-- Muestra algo en el mapa del libro: { quien, zona, x, y }, { quien, zonas } (por dónde anda), { quien, territorios } o { quien, recorrido }. Devuelve si pudo
function G.VerEnMapa(l)
	if not l then return false end
	if l.x and not l.mapa and not l.zonas then l.mapa = G.MapaDe(l.zona) end
	local hay
	if l.recorrido then for _, q in ipairs(l.recorrido) do hay = hay or M.Lugar(q.mapa, q.x, q.y) end
	elseif l.territorios then for _, z in ipairs(l.territorios) do hay = hay or G.AtlasDatos.ZONAS[z.mapa] end
	else
		if l.zonas and not l.x then
			local d = G.MasDenso(G.PuntosDe(l.zonas[1].puntos))
			l.x, l.y = d[1], d[2]
		end
		if l.zonas then l.mapa, l.zona = l.zonas[1].mapa, G.NombreMapa(l.zonas[1].mapa) end
		if not l.mapa then G.Decir("No encontré esa zona en el mapa. " .. (l.quien and l.quien .. ": " or "") .. l.zona .. string.format(" (%.1f, %.1f).", l.x, l.y)) return false end
		hay = M.Lugar(l.mapa, l.x, l.y)
	end
	if not hay then return G.VerEnJuego(l) end -- no está en el dibujo, como la Isla de Zephras
	local de = L.Abierto() and L.Actual() or nil
	if de ~= PAGINA then vino = de end
	tema, elegida, vistaDe = l, nil, vistaDe and "otra" or nil
	Z.sonar("marca")
	if L.Abierto() then L.Ir(PAGINA) else L.Abrir(PAGINA) end
	return true
end
-- cada marca que sacás se olvida: si la volvés a poner, se escribe de nuevo
function X.Olvidar(m) visto[m] = nil end
