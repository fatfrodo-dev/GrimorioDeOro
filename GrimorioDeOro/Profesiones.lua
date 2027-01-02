-- Página "Profesiones": elegís una y ves cómo pasar de rango, qué recetas te faltan y la ruta con sus compras.
local _, G = ...
local L = G.Libro
local Z = L.piezas
local en, renglon, boton = Z.en, Z.renglon, Z.boton
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
-- un aviso de un solo renglón queda en el medio de su recuadro
local function alMedio(t, alto) t:SetPoint("TOPLEFT", 9, -math.max(4, (alto - t:GetStringHeight()) / 2)) end
local RANGO = { "Aprendiz", "Oficial", "Experto", "Artesano" }
local PARTES = { "1. Subir de rango", "2. Recetas nuevas", "3. Ruta y compras" }
local MODO = {
	["Subasta"] = { "2F8A36", "Te conviene comprarla ahí." }, ["Viajá"] = { "C06A10", "Conviene ir al vendedor, incluso contando el vuelo." }, ["NPC acá"] = { "2A6CB8", "Ya estás en la zona." }, ["NPC"] = { "2A6CB8", "Te lo vende un vendedor." },
	["Opcional"] = { "7A6038", "No la necesitás ahora. Si igual la querés, conviene ir al vendedor." },
	["Ya no suma"] = { "6A6A6A", "Ya no te da puntos: aprendela solo si querés fabricarla." },
	["Esperá"] = { "6A6A6A", "Nadie la vende y todavía no la necesitás." }, ["Ya la tenés"] = { "2F8A36", "Está en tus bolsas o en el banco." }, ["Instructor"] = { "7E44B8", "Te la enseña un instructor." }, ["Botín o misión"] = { "7A6038", "La sueltan monstruos, o se obtiene por misión o reputación." },
	["Favor"] = { "2A6CB8", "Se paga con Favor del mercader, que te dan por entregar cajones arrebatados." },
}
local FILTROS = { "Todas", "Se compran", "Instructor", "Botín o misión" }

-- Un grupo de cosas que se muestran juntas
local function grupo(p)
	local g = CreateFrame("Frame", nil, p)
	g:SetAllPoints()
	return g
end
local function hasta(p, s, tope)
	local n = p.elegida
	if not s then s, tope = G.R.P.prof[n][1], G.R.P.prof[n][2] end
	local h = G.PJ.hasta[n]
	if not h or h <= s then h = s < tope and tope or math.min(300, (math.floor(tope / 75 + 0.5) + 1) * 75) end
	return h
end

-- ¿hay otra receta de la misma profesión que se llama igual y hace otra cosa?
local GEMELAS
function G.Gemela(r)
	if not GEMELAS then
		local V = {}
		GEMELAS = {}
		for _, o in ipairs(G.Base.rec) do
			local k = o.p .. o.es
			if V[k] and V[k] ~= o.id then GEMELAS[k] = true end
			V[k] = V[k] or o.id
		end
	end
	return GEMELAS[r.p .. r.es]
end

-- ---- parte 1: los rangos
local function hacerRangos(p)
	local g = grupo(p)
	g.t = Z.titulo(g, M, "", 166, 16)
	g.f = {}
	for k = 1, 4 do
		local f = renglon(g, k, M, 198 + (k - 1) * 64, H, 62)
		f.n = en(f, 12, 11, 15, Z.TINTA, "LEFT", 158)
		f.lugar = en(f, 12, 34, 12, Z.SUAVE, "LEFT", 158)
		f.p = en(f, 180, 12, 13, Z.TINTA, "LEFT", 262)
		f.c = en(f, 180, 34, 12, Z.SUAVE, "LEFT", 262)
		g.f[k] = f
	end
	g.que = Z.pregunta(g, M + H - 21, 168, "Puntos de legado")
	g.que:Mostrar(M + H - 21, "Al llegar a 150, 225 y 300 en cada profesión ganás un punto de legado, que vale para toda tu cuenta.")
	g.icono = Z.icono(g, 44, D, 10)
	g.sub = en(g, D + 56, 10, 12, Z.SUAVE, "LEFT", 390)
	g.nombre = en(g, D + 56, 26, 21, Z.VINO, "LEFT", 390, nil, true)
	Z.raya(g, "6A4418", D, 62, H)
	-- lo que pide el rango y cómo llegar va en un marco propio: con el rango máximo no queda nada de eso para mostrar
	local q = CreateFrame("Frame", nil, g)
	q:SetAllPoints(g)
	g.guia, g.fin = q, en(g, D, 78, 14, Z.TINTA, "LEFT", H, 3)
	g.pide = {}
	Z.titulo(q, D, "Requisitos", 74, 16)
	for k = 1, 2 do
		local f = renglon(q, k, D, 106 + (k - 1) * 32, H, 30)
		f.s = Z.tilde(f, 6, 3, 24)
		f.a = en(f, 40, 7, 14, Z.TINTA, "LEFT", 220)
		f.b = en(f, 264, 7, 14, Z.TINTA, "RIGHT", 174)
		g.pide[k] = f
	end
	Z.titulo(q, D, "Cómo conseguirlo", 182, 16)
	g.paso = {}
	for k = 1, 3 do
		local y = 214 + (k - 1) * 62
		local n = Z.etiqueta(q, D, y, 30, 30, 22, nil, "CENTER", true)
		n:Poner(k, "7A4A1C")
		g.paso[k] = { a = en(q, D + 42, y, 14, Z.TINTA, "LEFT", 405), b = en(q, D + 42, y + 19, 12, Z.SUAVE, "LEFT", 405, 2) }
	end
	g.mapa = Z.botonIr(g, D + H - 86, 214 + 62 + 2)
	g.cuenta = Z.titulo(q, D, "", 406, 16)
	g.caja = { Z.caja(g, D, 436, 218, ""), Z.caja(g, D + 232, 436, 218, "") }
	g.nota = { en(g, D + 8, 484, 11, Z.VERDE, "LEFT", 208, 2), en(g, D + 240, 484, 11, Z.VERDE, "LEFT", 200, 2) }
	return g
end
local function pideTexto(r) return (r[3] > 0 and r[3] .. " puntos" or "") .. (r[4] > 0 and (r[3] > 0 and " y nivel " or "Nivel ") .. r[4] or "") .. (r[3] + r[4] == 0 and "Nada" or "") end
local function refrescarRangos(g, p)
	local R, n = G.R, p.elegida
	local s, tope = R.P.prof[n][1], R.P.prof[n][2]
	local rangos = G.Base.rangos[n]
	local sig = math.floor(tope / 75 + 0.5) + 1
	g.t:SetText("Los cuatro rangos de " .. n)
	for k, f in ipairs(g.f) do
		local r = rangos[k]
		f:marcar(k == sig)
		f.n:SetText(RANGO[k] .. (tope >= r[2] and " (completo)" or ""))
		f.lugar:SetText("Llega a " .. r[2])
		f.p:SetText("Pide: " .. pideTexto(r):lower())
		f.c:SetText(r[5] == "I" and "Instructor: " .. G.Plata(r[10] / 100 ) or (r[5] == "L" and "Libro: " or "Misión: ") .. r[6])
		f.nombre, f.notas = RANGO[k], { r[7] .. ", " .. r[8] .. " (" .. r[9] .. ").", r[5] ~= "I" and r[6] .. "." or nil }
	end
	g.icono:SetTexture("Interface\\Icons\\" .. G.IconoProf[n])
	local r = rangos[sig]
	if tope >= 300 or not r then
		g.sub:SetText("No hay más rangos")
		g.nombre:SetText("Artesano, el máximo")
		g.guia:Hide()
		g.fin:SetText(s >= 300 and "Tenés los 300 puntos: esta profesión está completa." or "Podés seguir hasta 300 con la ruta de la parte 3.")
		g.mapa:Llevar()
		for k = 1, 2 do g.caja[k]:Hide() g.nota[k]:SetText("") end
		return
	end
	g.guia:Show()
	g.fin:SetText("")
	g.sub:SetText("Tu próximo rango")
	g.nombre:SetText(RANGO[sig] .. ": de " .. tope .. " a " .. r[2])
	local nv = R.P.nivel
	local function pedido(k, ok, a, b)
		local f = g.pide[k]
		f:Show()
		f.s:Poner(ok)
		f.a:SetText(a)
		f.b:SetText(b)
		f.b:SetTextColor(Z.hex(ok and Z.VERDE or "8F1A0A"))
	end
	pedido(1, s >= r[3], r[3] == 0 and "Puntos: no pide" or r[3] .. " puntos de " .. n, s >= r[3] and "Tenés " .. s or "Te faltan " .. r[3] - s)
	pedido(2, nv >= r[4], r[4] == 0 and "Nivel: no pide" or "Nivel " .. r[4], nv >= r[4] and "Tu nivel: " .. nv or "Te faltan " .. r[4] - nv .. (r[4] - nv == 1 and " nivel" or " niveles"))
	-- el viaje, y si es un libro, dónde sale menos
	local t, npc = R.viaje(r[12]), r[10] / 100 * (r[5] == "L" and R.fama(r[11]) or 1)
	local aca = r[12] == R.aca
	local libro = (r[13] or 0) > 0 and R.enSubasta(r[13], ({ [16084] = 9980, [16072] = 9775, [16083] = 9995 })[r[13]]) or 0
	local total = npc + math.max(0, t.total)
	local subasta = r[5] == "L" and libro > 0 and (t.total < 0 or libro <= total + (aca and 0 or R.aj.viaje))
	local via = aca and "Ya estás en la zona." or t.total < 0 and (G.esHorda and "No tengo el precio de los vuelos de la Horda: el maestro de vuelo te lo dice." or "Elegí tu punto de partida en la parte 2, en Salgo de.")
		or t.total == 0 and "Se llega sin pagar vuelo" .. (t.barco > 0 and ", en barco." or ".")
		or (t.barco > 0 and "Vuelo y barco: unos " or "Vuelo: unos ") .. G.Plata(t.total) .. (R.aj.vuelta and " ida y vuelta" or " solo de ida") .. ", desde " .. R.zona .. "."
	local L_, I = r[5] == "L", r[5] == "I"
	local maz = G.Mazmorras.De(r[8])
	g.paso[1].a:SetText(subasta and "Comprá el libro en la subasta" or aca and "Está en " .. r[8] or "Viajá a " .. r[8])
	g.paso[1].b:SetText(subasta and r[6] .. (R.dias and ". Hoy está a " or ". Precio de referencia: ") .. G.Plata(libro) .. "." or via)
	g.paso[2].a:SetText(subasta and "Usalo desde la bolsa" or (L_ and "Comprale el libro a " or "Hablá con ") .. r[7])
	g.paso[2].b:SetText(subasta and "Hacé clic derecho sobre el libro." or maz and r[9]:find("mazmorra", 1, true) and "Está adentro de la mazmorra " .. (maz.z or r[8]) .. ", para niveles " .. maz.niv[1] .. " a " .. maz.niv[2] .. "." .. (nv < maz.niv[2] and " Andá en grupo." or "") or "Coordenadas " .. r[9] .. (L_ and ". Es \"" .. r[6] .. "\"." or "."))
	-- a quién ir a ver, también si es un libro o una misión; si el libro sale de la subasta no hay a dónde ir
	local sitio = not subasta and G.Lugar(r[7] .. ", " .. r[8] .. " (" .. r[9] .. ")") or nil
	g.mapa:Llevar(G.Marcas.Que(sitio, "p:" .. n .. ":" .. tope, L_ and "comprar" or "aprender", RANGO[sig] .. " de " .. n, npc), not subasta and G.Mazmorras.De(r[8]) and function() L.VerMazmorra(r[8]) end or nil, "Interface\\Icons\\" .. (L_ and "INV_Misc_Book_09" or G.IconoProf[n]))
	for _, t in ipairs({ g.paso[2].a, g.paso[2].b }) do
		t.ancho = g.mapa:IsShown() and 312 or 405
		t:SetWidth(t.ancho)
	end
	g.paso[3].a:SetText(r[5] == "M" and "Hacé la misión \"" .. r[6] .. "\"" or subasta and "Seguí con la ruta" or L_ and "Usalo desde la bolsa" or "Pagá y aprendé " .. RANGO[sig])
	g.paso[3].b:SetText(r[5] == "M" and r[14] or subasta and "La parte 3 sigue sola hasta " .. r[2] .. "." or L_ and "Hacé clic derecho sobre el libro." or "Cuesta " .. G.Plata(npc) .. " y sube el límite a " .. r[2] .. ".")
	g.cuenta:SetText(L_ and "¿Comprar el libro en la subasta o viajar al vendedor?" or "Costo")
	for k = 1, 2 do g.caja[k]:Show() end
	g.caja[1].a:SetText(L_ and "En la subasta" or "Para aprenderlo")
	g.caja[1].v:SetText(L_ and (libro > 0 and G.Plata(libro) or "no hay") or r[5] == "M" and "Gratis" or G.Plata(npc))
	g.nota[1]:SetText(L_ and (subasta and "Te conviene esta" or "") or I and "Se paga al instructor" or "Es una misión")
	g.caja[2].a:SetText(L_ and "Vendedor, con el viaje" or "El viaje")
	g.caja[2].v:SetText(L_ and G.Plata(total) or aca and "Nada" or t.total < 0 and "sin datos" or G.Plata(t.total))
	g.nota[2]:SetText(L_ and (not subasta and "Te conviene esta" or G.Plata(npc) .. " el libro, y el vuelo") or aca and "Ya estás ahí" or R.aj.vuelta and "Ida y vuelta" or "Solo ida")
end

-- ---- parte 2: todas las recetas que faltan
local function hacerFaltan(p)
	local g = grupo(p)
	Z.titulo(g, M, "Tus viajes", 166, 16)
	en(g, M, 207, 12, Z.TINTA, "LEFT", 90):SetText("Salgo de")
	g.salgo = Z.lista(g, M + 90, 201, H - 90, function()
		local O, z = { { "Donde estoy" .. (G.R and ": " .. G.R.P.zona or ""), "" } }, {}
		for n in pairs(G.Base.viajes.zonas) do z[#z + 1] = n end
		table.sort(z, function(x, y) return Z.sinTildes(x) < Z.sinTildes(y) end)
		for _, n in ipairs(z) do O[#O + 1] = { n, n } end
		return O
	end, function() return G.AJUSTES.salgo end, function(v) G.Ajustar("salgo", v) end, "Punto de partida", "Uso tu zona actual. Elegí otra para calcular los viajes desde ahí.")
	g.viaje = Z.monto(g, M, 236, "Mi viaje vale", "Si viajar te ahorra menos que esto, te sugiero comprar en la subasta.", H, function() return G.AJUSTES.viaje end, function(v) G.Ajustar("viaje", v) end)
	g.vuelta = Z.casilla(g, M, 267, "Contar también el vuelo de vuelta", function() return G.AJUSTES.vuelta end, function(v) G.Ajustar("vuelta", v) end, H, "Desmarcalo si no pensás volver.")
	Z.titulo(g, M, "Mostrar", 310, 16)
	g.cuales = Z.indice(g, M, 341, H, 28, { { "Todas", "Todas las que te faltan." }, { "Se compran", "Las vende un vendedor o están en la subasta." }, { "Instructor", "Te las enseña un instructor." }, { "Botín o misión", "Las sueltan monstruos o se ganan en una misión." } }, function(k)
		p.filtro = FILTROS[k]
		g.hojas.n = 1
		L.Refrescar()
	end, nil, 13)
	g.filtro = {}
	for k, n in ipairs(FILTROS) do g.filtro[n] = g.cuales.b[k] end
	g.que = Z.pregunta(g, M + H - 21, 168, "Cómo los ordeno")
	g.que:Mostrar(M + H - 21, "Primero, lo que usa tu ruta. El costo del vuelo es estimado y supone que ya conocés esos puntos de vuelo.")

	Z.titulo(g, D, "Recetas que te faltan")
	g.cuantas = en(g, D + 260, 21, 13, Z.SUAVE, "RIGHT", H - 260)
	g.f = {}
	-- cada grupo con su nombre arriba: el instructor, una sola vez, y debajo lo que enseña
	g.g = {}
	for k = 1, 6 do
		local q = CreateFrame("Frame", nil, g)
		q:SetSize(H, 30)
		q:SetPoint("TOPLEFT", D, -48) -- con lugar desde el principio: sin él, el libro no sabe que va en la hoja derecha
		q.i = Z.icono(q, 18, 4, 6)
		q.t = en(q, 30, 5, 15, Z.VINO, "LEFT", 250, nil, true)
		q.d = en(q, H - 190, 9, 11, Z.SUAVE, "RIGHT", 186)
		Z.pluma(q, 0, 27, H, 1)
		g.g[k] = q
	end
	-- y si es un instructor, su placa, con el botón y la chinche una sola vez para todas las suyas
	g.p = {}
	for k = 1, 6 do g.p[k] = Z.instructor(g, D, 48, H, 44) end
	for k = 1, 14 do
		local f = renglon(g, k, D, 48 + (k - 1) * 40, H, 39)
		f.icono = Z.icono(f, 32, 5, 12)
		f.n = en(f, 44, 3, 13, Z.TINTA, "LEFT", 190)
		f.p = en(f, 234, 4, 12, Z.TINTA, "RIGHT", 98)
		f.c = Z.etiqueta(f, H - 112, 3, 108, 17, 11, nil, "RIGHT")
		f.c:EnableMouse(false)
		f.d = en(f, 44, 20, 11, Z.SUAVE, "LEFT", 402, 2)
		f.pide = en(f, H - 130, 9, 11, Z.SUAVE, "RIGHT", 60)
		f:SetScript("OnClick", function(self) L.VerReceta(self.r) end)
		f.s = Z.botonIr(f, H - 82, 30)
		g.f[k] = f
	end
	g.hojas = Z.bajar(g, D + H + 4, 48, 452, function() L.Refrescar() end)
	Z.rueda(g, nil, g.hojas)
	g.nada = en(g, D, 200, 15, Z.SUAVE, "CENTER", H)
	return g
end
local function deja(r) return r.ver == "Fabricar" or r.ver == "Al vendedor" end -- fabricarla da oro
-- qué conviene con una receta que falta: cartel, precio y por qué
local function comoConseguir(R, r)
	if r.viaje then
		local v = r.viaje
		local q = v.conviene ~= "" and v.conviene or "NPC"
		if r.s >= r.z and q ~= "Ya la tenés" and not deja(r) then q = "Ya no suma" end
		if q == "Viajá" and not r.enRuta then q = "Opcional" end
		return q, v.cuesta, v.porque
	end
	local s = r.s
	local antes = r.learn > s and "Más adelante: pide " .. r.learn .. ". " or s >= r.z and (deja(r) and "Ya no te sube puntos, pero fabricarla deja oro. " or "Ya no te sube puntos. ") or r.enRuta and "Tu ruta la usa. " or "Ya podés aprenderla. "
	if (r.scroll or 0) > 0 and R.hay(r.scroll) > 0 then return "Ya la tenés", 0, antes .. "La tenés en las bolsas o el banco." end
	if r.src == "T" then
		local gratis = r.txt:find("Viene con la profesión")
		return "Instructor", not gratis and r.precio or 0, antes .. ((r.maestro or r.txt):gsub("^Instructor de (.-) %(no tengo cuál%)", "Preguntale a tu instructor de %1"):gsub("^%l", string.upper)) .. "."
	end
	local p = (r.scroll or 0) > 0 and R.enSubasta(r.scroll) or 0
	if p > 0 then return s >= r.z and not deja(r) and "Ya no suma" or "Subasta", p, antes .. "Alguien la vende hoy en la subasta." end
	if r.favor then return "Favor", 0, antes .. "La vende " .. G.Lugar(r.txt).quien .. " y se paga con Favor del mercader." end
	return "Botín o misión", 0, antes .. r.txt:sub(1, 1):upper() .. r.txt:sub(2) .. ". No tengo el lugar exacto."
end
-- Una sola vez el nombre de quien las enseña, y debajo sus recetas. Los grupos van en el orden de su mejor receta.
local TITULO, PLACA, AIRE, CORTO, LARGO, ALTO_RECETAS = 32, 47, 7, 31, 58, 464
local function agrupar(F)
	local Q, por = {}, {}
	for _, e in ipairs(F) do
		local r = e.r
		local quien = r.src == "T" and (r.maestro or r.txt) or r.src == "V" and "V" or r.favor and "F" or "D"
		local q = por[quien]
		if not q then
			local l = r.src == "T" and G.Lugar(r.maestro) or r.favor and G.Lugar(r.txt)
			local proba = r.src == "T" and not l and G.Lugar(r.txt:match("^[Pp]robá con (.+)$")) -- no es seguro que la enseñe, pero hay a quién preguntarle
			local de = r.src == "T" and not l and not proba and quien:match("^Instructor de (.-) %(no tengo cuál%)")
			q = { maestro = r.src == "T" or r.favor, l = l and l.quien and l or proba or nil, icono = (r.src == "T" or r.favor) and G.IconoProf[r.p] or r.src == "V" and "INV_Misc_Coin_01" or "INV_Sword_04",
				t = r.src == "V" and "Se compran" or r.src == "D" and not r.favor and "Botín o misión" or l and (l.quien or l.zona) or quien:find("Viene con la profesión") and "Vienen con la profesión" or "Tu instructor",
				d = l and l.quien and l.zona .. (r.favor and "   Pide Favor" or "") or proba and "Probá con " .. (proba.quien and proba.quien .. ", " or "") .. proba.zona or de and de:gsub("^%l", string.upper) or "" }
			por[quien] = q
			Q[#Q + 1] = q
		end
		q[#q + 1] = e
	end
	local T = {}
	for _, q in ipairs(Q) do for _, e in ipairs(q) do e.g = q T[#T + 1] = e end end
	return T
end
local refrescarFaltan
function refrescarFaltan(g, p)
	local R = G.R
	g.salgo:refrescar()
	g.viaje.refrescar()
	g.vuelta:refrescar()
	local que, F, n = p.filtro or "Todas", {}, { ["Todas"] = 0, ["Se compran"] = 0, ["Instructor"] = 0, ["Botín o misión"] = 0 }
	for _, r in ipairs(R.deProf[p.elegida] or {}) do
		if not r.sabida then
			local t = (r.src == "V" or r.favor) and "Se compran" or r.src == "T" and "Instructor" or "Botín o misión"
			n[t], n["Todas"] = n[t] + 1, n["Todas"] + 1
			if que == "Todas" or que == t then
				local s = r.s
				F[#F + 1] = { r = r, k = (r.enRuta and 0 or 1000) + (s >= r.z and 5000 or 0) + (r.src == "D" and 0.5 or 0) + (r.learn > s and 100 + r.learn - s or (300 - r.learn) / 10) }
			end
		end
	end
	if #F == 0 and que ~= "Todas" and n["Todas"] > 0 then -- esta profesión no tiene de ese tipo: se muestran todas
		p.filtro = "Todas"
		return refrescarFaltan(g, p)
	end
	G.Motor.ordenar(F, function(a, b) return a.k < b.k end)
	local cual
	for k, t in ipairs(FILTROS) do
		g.cuales:Nombre(k, t .. " (" .. n[t] .. ")")
		if t == que then cual = k end
	end
	g.cuales:Poner(cual, function(k) return k == 1 or n[FILTROS[k]] > 0 end)
	g.cuantas:SetText("De " .. p.elegida .. ": " .. #F)
	F = agrupar(F)
	-- lo que ocupa cada una: el nombre del grupo, cuando empieza o cuando es lo primero que se ve, y su renglón
	local function mide(k, primera) local arriba = F[k].g.maestro and PLACA or TITULO return ((primera or k == 1) and arriba or F[k].g ~= F[k - 1].g and arriba + AIRE or 0) + (F[k].g.maestro and CORTO or LARGO) end
	local caben, alto = 0, 0
	for k = #F, 1, -1 do
		local m = mide(k, true)
		if alto + m > ALTO_RECETAS or caben == #g.f then break end
		caben, alto = caben + 1, alto + mide(k)
	end
	local desde = g.hojas.ajustar(#F, math.max(1, caben))
	local y, t, tp = 48, 0, 0
	for k, f in ipairs(g.f) do
		local e = F[desde + k]
		if e and y + mide(desde + k, k == 1) > 48 + ALTO_RECETAS then e = nil end
		f:SetShown(e ~= nil)
		if not e then y = 1000 else
			local r, q = e.r, e.g
			if k == 1 or q ~= F[desde + k - 1].g then
				if k > 1 then y = y + AIRE end
				if q.maestro then
					tp = tp + 1
					local c = g.p[tp]
					c:SetPoint("TOPLEFT", D, -y)
					c:Poner(q.icono, q.t, (q.d ~= "" and q.d .. "   " or "") .. (#q == 1 and "1 receta" or #q .. " recetas"), q.l and G.Marcas.Instructor(p.elegida, q.l, "Interface\\Icons\\" .. q.icono) or nil)
					y = y + PLACA
				else
					t = t + 1
					local c = g.g[t]
					c:SetPoint("TOPLEFT", D, -y)
					c.t:SetText(q.t)
					c.d:SetText(q.d)
					Z.dibujar(c.i, q.icono)
					y = y + TITULO
				end
			end
			local alto = q.maestro and CORTO or LARGO
			f:ClearAllPoints()
			f:SetPoint("TOPLEFT", D, -y)
			f:SetHeight(alto - 1)
			f:Alto(alto - 1, H)
			y = y + alto
			local lado, x, z = q.maestro and 24 or 32, q.maestro and 9 or 5, q.maestro and 3 or 12
			Z.poner(f.icono, x, z, lado, lado)
			Z.poner(f.icono.borde, x - 2, z - 2, lado + 4, lado + 4)
			local modo, precio, por = comoConseguir(R, r)
			f.r, f.id, f.hechizo = r, r.id, r.rid
			f.notas = { por, modo .. ": " .. MODO[modo][2], "Clic para ver la receta." }
			f.icono:SetTexture(Z.iconoReceta(r))
			f.p:SetText(precio > 0 and G.Plata(precio) or "")
			f.c:SetShown(not q.maestro) -- el título ya dice que la enseña un instructor
			-- el botón al mapa, abajo a la derecha; sin lugar conocido no hay nada que marcar, y al instructor se lo marca en su placa
			f.s:Llevar(not q.maestro and G.Marcas.Receta(r) or nil)
			local sello = 0
			f.c:SetPoint("TOPLEFT", H - 112 - sello, -3)
			f.p:SetPoint("TOPLEFT", (q.maestro and H - 104 or 234) - sello, q.maestro and -8 or -4)
			-- el nombre usa todo lo que deja libre el precio
			local pide = q.maestro and r.learn > r.s
			f.pide:SetText(pide and "pide " .. r.learn or "")
			f.n.ancho = (q.maestro and (pide and 280 or 330) or 288 - sello - (precio > 0 and math.ceil(f.p:GetUnboundedStringWidth()) + 8 or 0))
			f.n:SetPoint("TOPLEFT", 44, q.maestro and -7 or -3)
			Z.calidad(f.n, r.id)
			f.n:SetAlpha(pide and 0.85 or 1) -- las que todavía no podés, más apagadas
			f.n:SetWidth(f.n.ancho)
			Z.mejor(f.n, r.es, (r.es:gsub("^Encantar ", ""):gsub("^%l", string.upper)), (r.es:gsub(" %(pide %d+%)$", ""))) -- "Encantar capa: …" sin la primera palabra si no entra; el número que pide ya está en el renglón
			f.d:SetShown(not q.maestro)
			f.d.ancho = f.s:IsShown() and 312 or 402
			f.d:SetWidth(f.d.ancho)
			Z.mejor(f.d, por, (por:gsub("%.? Suele tener una sola.*$", ".")), (por:gsub(" %(%d[%d%., ]*%)", ""))) -- las coordenadas ya las muestra el mapa
			f.c:Poner(modo, MODO[modo][1])
		end
	end
	for k, c in ipairs(g.g) do
		c:SetShown(k <= t)
		g.p[k]:SetShown(k <= tp)
	end
	g.nada:SetText(#F > 0 and "" or G.Motor.RECOLECTAR[p.elegida] and p.elegida .. " no tiene recetas." or "No falta ninguna de este tipo.")
end

-- ---- parte 3: la ruta completa y la lista de compras
local function modo(n) return G.PJ.modo[n] or "mio" end
-- lo mismo que muestra la ruta de esa profesión: hasta dónde, cómo, y el plan si lo estás siguiendo
function G.Objetivo(n, s, tope)
	local sigo = G.PJ.sigo[n]
	if sigo and sigo.hasta > s then return sigo.hasta, sigo.modo, sigo.pasos end
	return hasta({ elegida = n }, s, tope), modo(n)
end
-- el camino de la derecha: dónde va la línea, dónde empiezan los renglones y cuánto mide cada uno
local EJE, SANGRIA, ALTO_PASO = 20, 48, 54
local ANCHO_PASO = H - SANGRIA
local function hacerRuta(p)
	local g = grupo(p)
	-- a la izquierda, el plan y las compras del paso elegido; a la derecha, el camino completo
	local function cambio()
		p.paso = nil
		g.hojas.n, g.compras.n = 1, 1
		L.Refrescar()
	end
	local function fijar(n)
		G.PJ.hasta[p.elegida] = n
		cambio()
	end
	en(g, M, 166, 12, Z.TINTA, "LEFT", 62):SetText("Llegar a")
	g.hasta = Z.contador(g, M + 62, 162, 112, function() return G.R and p.elegida and hasta(p) or 1 end, fijar, function(v, d)
		return d > 0 and (math.floor(v / 75) + 1) * 75 or (math.ceil(v / 75) - 1) * 75
	end, function()
		local s = G.R and G.R.P.prof[p.elegida]
		return s and math.min(300, s[1] + 1) or 1
	end, 300, "Nivel objetivo", "Hasta dónde querés subir esta profesión. Cada clic salta al límite de un rango: 75, 150, 225 o 300.")
	-- qué se busca con la ruta: evitar las recetas en verde sin pagar mucho más, o gastar lo mínimo
	g.opciones = { { "Evitar recetas en verde", "igual" }, { "Gastar lo mínimo", "gastar" } }
	g.pocas = Z.lista(g, M + 186, 161, H - 186, function() return g.opciones end, function() return G.PJ.pocas[p.elegida] or "igual" end, function(v)
		G.PJ.pocas[p.elegida] = v == "gastar" and v or nil
		G.Pedir()
		cambio()
	end, "Qué ruta preferís", "Evitar recetas en verde: suben muy de vez en cuando, y sobran materiales. Puede costar hasta un 15% más. Es la opción recomendada.\n\nGastar lo mínimo: la ruta más barata, aunque algunas recetas fallen más.")
	g.igual = Z.medio(Z.texto(g, 12, Z.SUAVE, "LEFT", H - 190), 0)
	g.igual:ClearAllPoints()
	g.igual:SetPoint("LEFT", g, "TOPLEFT", M + 190, -173)
	g.igual:SetText("La ruta más barata ya evita las verdes.")
	g.total = Z.titulo(g, M, "Compras", 190, 16)
	g.total:SetWidth(88)
	g.total.ancho = 88
	g.modos = Z.casilla(g, M + 94, 189, "Usar lo que tengo", function() return modo(p.elegida) == "mio" end, function(si)
		G.PJ.modo[p.elegida] = not si and "subasta" or nil
		cambio()
	end, 136, "Marcado, primero usa tus materiales y te digo qué falta. Sin marcar, calculo la ruta comprando todo en la subasta, y lo tuyo queda intacto.")
	-- comprar por partes: si los puntos salen antes de lo previsto, no sobran materiales de lo que sigue
	g.alcance = Z.indice(g, M + H - 206, 186, 206, 26, { { "Este paso", "Solo lo que falta para el paso marcado a la derecha. Es la opción recomendada: al terminarlo, el libro sigue con el próximo y las cantidades ya son exactas." }, { "Toda la ruta", "Todo junto, hasta tu nivel objetivo, para ir una sola vez a la subasta. Atención: subir depende en parte de la suerte, y te pueden sobrar materiales." } }, function(k)
		G.PJ.listaToda = k == 2 or nil
		g.compras.n = 1
		L.Refrescar()
	end, nil, 12)
	g.parte, g.toda = g.alcance.b[1], g.alcance.b[2]
	-- la tabla: qué, cuánto pide, cuánto hay y cuánto se compra
	g.cab = {}
	for k, t in ipairs({ "Material", "Necesitás", "Tenés", "Faltan", "Cuesta", "Lo junto" }) do
		g.cab[k] = en(g, M, 221, 11, Z.VINO, k == 1 and "LEFT" or k == 5 and "RIGHT" or "CENTER", 60)
		g.cab[k]:SetText(t)
	end
	g.c = {}
	for k = 1, 7 do
		local f = renglon(g, k, M, 237 + (k - 1) * 33, H, 32)
		f.icono = Z.icono(f, 24, 6, 4)
		f.n = en(f, 40, 8, 13, Z.TINTA, "LEFT", 160)
		f.d = en(f, 40, 18, 11, Z.SUAVE, "LEFT", 160)
		f.q = { en(f, 0, 8, 13, Z.TINTA, "CENTER", 50), en(f, 0, 8, 13, Z.SUAVE, "CENTER", 50), en(f, 0, 8, 14, "8F1A0A", "CENTER", 50) }
		f.v = en(f, 0, 8, 13, Z.TINTA, "RIGHT", 82)
		-- lo que vas a recolectar vos: el renglón se pone verde y su precio queda tachado
		f.mio = Z.color(f, "BORDER", "BFD890", 0.75)
		f.mio:SetPoint("TOPLEFT", 1, -1)
		f.mio:SetPoint("BOTTOMRIGHT", -1, 1)
		f.tacha = Z.color(f, "OVERLAY", Z.SUAVE, 0.9)
		f.tacha:SetHeight(1)
		f.b = Z.casilla(f, H - 32, 4, "", function() return f.material and G.PJ.fuente[f.material] == "juntar" end, function(si)
			G.PJ.fuente[f.material] = si and "juntar" or nil
			L.Refrescar()
		end, 24, "x")
		Z.ayuda(f.b, "Lo recolecto yo", "Marcalo si no lo vas a comprar porque lo vas a conseguir jugando. Sale del gasto y de la lista para Auctionator, y te digo dónde encontrarlo. La ruta no cambia.")
		f:SetScript("OnClick", function(self) if self.id then L.VerObjeto(self.id) end end)
		g.c[k] = f
	end
	-- subir de rango y aprender recetas van en su placa: con quién y dónde
	g.pl = {}
	for k = 1, 2 do g.pl[k] = Z.instructor(g, M, 237, H, 44) end
	g.compras = Z.bajar(g, M + H + 4, 237, 230, function() L.Refrescar() end)
	g.pie = Z.marco(g, M, 471, H, 48, "BFD890", 0.5, "5E8A3A")
	g.queda = en(g.pie, 12, 7, 14, "17480C", "LEFT", 264)
	g.ahorro = en(g.pie, 12, 27, 11, "17480C", "LEFT", 264)
	g.lista = boton(g.pie, H - 168, 11, 158, 26, "Pasar a Auctionator", nil, function() G.ListaAuctionator(p.elegida, g.faltan or {}, g.aprender or {}, G.PJ.listaToda) end, 12)
	Z.ayuda(g.lista, "Pasar a Auctionator", "Te muestra cuánto vas a gastar y qué conviene comprarle a un vendedor. Elegís qué llevar y, con la subasta abierta, crea la lista. Tus otras listas no cambian.")
	-- lo más importante de la hoja cuando pasa: comprar hoy sería inmovilizar oro
	g.alto = Z.marco(g, M, 463, H, 61, "F4D68E", 1, "7A2212")
	g.altoT = en(g.alto, 14, 6, 19, "80160C", "LEFT", 262, nil, true)
	g.altoT:SetText("Todavía no compres")
	g.altoA, g.altoB = en(g.alto, 14, 28, 11, "381C0A", "LEFT", 264), en(g.alto, 14, 41, 11, "381C0A", "LEFT", 264)
	g.nadaC = en(g, M, 262, 13, Z.SUAVE, "CENTER", H, 4)

	g.t = Z.titulo(g, D, "")
	g.t:SetWidth(H - 138)
	g.t.ancho = H - 138 -- a la derecha está el botón
	g.seguir = Z.casilla(g, D + H - 126, 13, "Fijar esta ruta", function() return p.elegida and G.PJ.sigo[p.elegida] ~= nil end, function(si)
		local n = p.elegida
		if not si then G.PJ.sigo[n] = nil
		elseif g.ruta then
			local T = {}
			for _, e in ipairs(g.ruta.pasos) do if e.r then T[#T + 1] = { e.a, e.b, e.r.rid } end end
			G.PJ.sigo[n] = { hasta = hasta(p), modo = modo(n), pasos = T }
		end
		G.R.OlvidarRutas()
		L.Refrescar()
	end, 126, "Los pasos no cambian aunque cambien los precios: sirve mientras reunís los materiales. Si aparece una ruta bastante mejor, te aviso.\n\nTambién prende dos carteles al lado de la ventana del oficio: uno dice en qué paso estás y cuánto falta; el otro, al terminarlo, que frenes y qué sigue. Se apagan en Opciones.")
	g.verde = Z.marco(g, D, 49, H, 36, "BFD890", 0.5, "5E8A3A")
	g.frase = en(g.verde, 9, 4.5, 11, "17480C", "LEFT", H - 18, 2)
	g.av = Z.marco(g, D, 49, H, 36, "F7D9A0", 0.7, "A8560F")
	g.aviso = en(g.av, 9, 4.5, 11, "4A2002", "LEFT", H - 18, 2)
	-- lo que explica la ruta sin ser urgente va en el signo de pregunta, al lado del título
	g.que = Z.pregunta(g, D, 17)
	-- el camino: el paso de hoy en grande y los que siguen en un renglón cada uno, sobre una línea con paradas. f[1] es el de hoy
	g.camino = Z.camino(g, D + EJE)
	g.f = {}
	for k = 1, 7 do
		local f = renglon(g, k, D + SANGRIA, 52, ANCHO_PASO, ALTO_PASO - 2)
		f.fondo:Hide()
		f.alfa = 1
		f.parada = Z.parada(f, EJE - SANGRIA, ALTO_PASO / 2, 36)
		f:SetScript("OnClick", function(self)
			if self.r and self.paso then
				p.paso, G.PJ.listaToda = k > 1 and self.paso or nil, nil
				g.compras.n = 1
				L.Refrescar()
			elseif self.rango then L.VerProfesion(p.elegida, 1) end end)
		f:Explicar(function() end)
		f.explica, f.porque = function(self) G.Porque.Paso(self.paso) end, nil
		if k == 1 then
			f.linea:Hide()
			f.caja = Z.marco(f, 0, 0, ANCHO_PASO, 100, "FFEFB4", 0.55, "8A5A10")
			f.caja:EnableMouse(false)
			f.caja:SetAllPoints()
			Z.enMarco(f)
			local q = CreateFrame("Frame", nil, f) -- lo escrito va por encima de su recuadro
			q:SetAllPoints()
			q:SetFrameLevel(f.caja:GetFrameLevel() + 1)
			f.icono = Z.icono(q, 42, 11, 11)
			f.n = en(q, 64, 10, 17, Z.TINTA, "LEFT", ANCHO_PASO - 74)
			f.a = en(q, 64, 34, 13, Z.VERDE, "LEFT", 196)
			f.c = Z.etiqueta(q, ANCHO_PASO - 138, 33, 128, 17, 11, nil, "RIGHT")
			f.c:EnableMouse(false)
			f.barra = Z.avance(q, 11, 62, ANCHO_PASO - 22, 14)
			f.e = en(q, 11, 62, 12, Z.TINTA, "LEFT", ANCHO_PASO - 22, 3)
			-- lo que lleva, con lo que ya tenés
			f.m = {}
			for j = 1, 4 do
				local b = CreateFrame("Button", nil, q)
				b:SetPoint("TOPLEFT", 11 + (j - 1) % 2 * 193, -(86 + math.floor((j - 1) / 2) * 38))
				b:SetSize(185, 34)
				b.icono = Z.icono(b, 28, 2, 2)
				b.n = en(b, 38, 1, 12, Z.TINTA, "LEFT", 147)
				b.v = en(b, 38, 17, 12, Z.TINTA, "LEFT", 62)
				b.barra = Z.avance(b, 102, 20, 82, 9)
				b.barra.barra:SetVertexColor(0.3, 0.72, 0.26)
				Z.luz(b, true, 0.5)
				b:SetScript("OnClick", function(self)
					Z.sonar("elegir")
					if self.id then L.VerObjeto(self.id) elseif f.r then L.VerReceta(f.r) end
				end)
				b:SetScript("OnEnter", function(self)
					GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
					if self.id then GameTooltip:SetItemByID(self.id) else G.CT("Los demás materiales") end
					Z.notas(self.notas)
					GameTooltip:Show()
				end)
				b:SetScript("OnLeave", function() GameTooltip:Hide() end)
				f.m[j] = b
			end
			f.corte = Z.pluma(q, 11, 0, ANCHO_PASO - 22, 1)
			f.quien = en(q, 11, 0, 12, "8F1A0A", "LEFT", 286) -- quién la enseña o dónde está, y cuánto sale; si ya la sabés, lo que cuesta el paso
			f.mapa = Z.botonIr(q, ANCHO_PASO - 89, 86)
		else
			f.icono = Z.icono(f, 32, 7, 9)
			f.n = en(f, 50, 8, 15, Z.TINTA, "LEFT", ANCHO_PASO - 58)
			f.d = en(f, 50, 28, 11, Z.SUAVE, "LEFT", ANCHO_PASO - 58)
			f.mapa = Z.botonIr(f, ANCHO_PASO - 84, 17)
		end
		-- el ícono lleva a la receta; el renglón elige el paso, y a la izquierda se ve qué comprar
		f.ver = CreateFrame("Button", nil, f)
		f.ver:SetAllPoints(f.icono)
		f.ver:SetFrameLevel(f:GetFrameLevel() + 5)
		f.ver.luz = f.ver:CreateTexture(nil, "HIGHLIGHT")
		f.ver.luz:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
		f.ver.luz:SetBlendMode("ADD")
		f.ver.luz:SetAllPoints()
		f.ver:SetScript("OnClick", function() if f.r then Z.sonar("elegir") L.VerReceta(f.r) end end)
		Z.ayuda(f.ver, "Ver la receta", "Qué lleva, cuánto cuesta y cómo conseguirla.")
		g.f[k] = f
	end
	g.hojas = Z.bajar(g, D + H + 4, 240, 270, function() L.Refrescar() end)
	Z.rueda(g, g.compras, g.hojas)
	g.sello = Z.sello(g)
	g:HookScript("OnHide", function() -- al irse de la hoja, el festejo no espera
		g.sello:Cortar()
		g.sella, g.hecho = nil, nil
		for _, f in ipairs(g.f) do f:SetAlpha(1) end
		if g.suben then G.Animar.Cortar(g.f) end
	end)
	return g
end
local function espera(r)
	local s = r.cd or 0
	if s <= 0 then return "" end
	return " Se hace una cada " .. (s < 3600 and s / 60 .. " minutos" or s < 7200 and "hora" or s < 172800 and math.floor(s / 3600 + 0.5) .. " horas" or math.floor(s / 86400 + 0.5) .. " días") .. "."
end
-- por qué cambia de receta en este paso
local function porQueCambia(R, antes, e)
	if e.sigue then return "Seguís con la misma receta en el rango nuevo. " end
	local r = antes and antes.r
	if not r or r.rid == e.r.rid then return "" end
	if e.vuelve then return "Volvés a esta receta: hacerla toda seguida te saldría más caro. " end
	if e.a >= r.z then return "La anterior ya no te da puntos. " end
	if e.a >= (r.y + r.z) / 2 - 5 and e.b > (r.y + r.z) / 2 and not G.PJ.pocas[r.p] then return "La anterior pasa a verde: casi no sube. " end
	if e.a >= r.y then return "La anterior ya falla con frecuencia: esta cuesta menos por punto. " end
	return e.r.learn >= e.a - 5 and "Desde este punto podés hacerla, y cuesta menos que la anterior. " or "Desde acá, esta cuesta menos por punto. "
end
-- los tramos para subir juntando, desde donde estás
local function tramos(n, s, meta)
	local T = {}
	for _, t in ipairs(G.Recoleccion[n] or {}) do
		if t[2] > s and t[1] < meta then T[#T + 1] = { a = math.max(t[1], s), b = math.min(t[2], meta), junta = t } end
	end
	return T
end
local FUNDIR = { { 2657, 2840 }, { 3304, 3576 }, { 2659, 2841 }, { 3307, 3575 }, { 10097, 3860 } }
-- de dónde sale cada cantidad: "49 × Leotardos de hierro verdes, a 8 cada uno: 392."
local function paraQue(id, pasos, seguras)
	local t, vistos = {}, {}
	for _, e in ipairs(pasos) do
		for k, z in ipairs(e.r and e.r.M or {}) do
			if z[1].id == id then
				local nombre = e.r.es
				local v = vistos[nombre]
				if not v then
					v = { nombre, z[2], 0 }
					vistos[nombre], t[#t + 1] = v, v
				end
				v[3] = v[3] + e.compras[k].pide / (seguras and e.compra / seguras or 1)
			end
		end
	end
	if #t == 0 then return end
	for k, v in ipairs(t) do t[k] = math.floor(v[3] / v[2] + 0.5) .. " × " .. v[1] .. ", " .. v[2] .. " por cada una: " .. math.ceil(v[3] - 1e-9) .. "." end
	return "Es para " .. table.concat(t, "\n")
end
-- por qué cuento lo que paga un vendedor y no la subasta: el motivo verdadero de cada receta
-- corta: para los cuadros donde entra un renglón
function G.PorQueVendedor(r, corta)
	if (r.id or 0) <= 0 then return "Un encantamiento va directo en la pieza: no queda nada para vender." end
	if r.npc <= 0 then return "Ningún vendedor la compra, y en la subasta casi no se vende." end
	if corta then
		local por = r.sale <= 0 and "hoy no veo ninguna en la subasta" or r.net <= r.npc * 1.05 and "la subasta no paga más" or r.eq > 0 and "es equipo, y en la subasta puede tardar"
			or (not r.rot or r.rot < 200) and "en la subasta salen menos de 200 por día" or r.sr < 0.2 and "en la subasta la mayoría no se vende" or "la subasta no rinde más"
		return "A un vendedor: " .. por .. "."
	end
	local mas = r.net > r.npc * 1.05 and "En la subasta quedarían unos " .. G.Plata(r.net) .. ", " or nil
	if r.sale <= 0 then return "Se la vendés a un vendedor: hoy no veo ninguna en la subasta." end
	if not mas then return "Se la vendés a un vendedor: en la subasta no te quedaría más." end
	if r.eq > 0 then return mas .. "pero es equipo y puede tardar en venderse. El vendedor paga menos, pero seguro." end
	if not r.rot or r.rot < 200 then return mas .. "pero se venden menos de 200 por día. El vendedor paga menos, pero seguro." end
	if r.sr < 0.2 then return mas .. "pero la mayoría vuelve sin venderse. El vendedor paga menos, pero seguro." end
	return mas .. "pero con un precio prudente el vendedor rinde más."
end
local function redondo(x) return G.Plata(x >= 100 and math.floor(x + 0.5) or x) end
-- Lo que se hace con otra cosa, como la barra de bronce: cuántas pide la receta, cuántas hay de verdad en bolsas y banco, y con qué se hacen las que faltan.
-- "libre" lleva lo que va quedando de cada objeto, para no contar dos veces la misma mena. Devuelve lo que falta comprar y cuánto sale.
local function repartir(c, libre, mio)
	local R, q = G.R, c.q
	local function hay(i)
		if libre[i] == nil then libre[i] = libre.nada and 0 or R.hay(i) end
		return libre[i]
	end
	local function usar(i, n)
		local u = math.min(hay(i), n)
		libre[i] = libre[i] - u
		return u
	end
	local tiene = hay(q.id)
	c.tiene = tiene
	c.resta = c.pide - usar(q.id, c.pide) -- las que no están hechas
	c.partes = nil
	local vos = q.L:sub(-3) == "vos"
	if c.resta < 1e-9 or not (mio and q.junta or q.i1 and (vos or c.falta < 1e-9)) then
		-- se compra hecho; lo que cubras con tu mena, no
		if c.resta > c.falta + 1e-9 and q.i1 then c.fundis = c.resta - c.falta for k = 1, 2 do if q["i" .. k] then usar(q["i" .. k], c.fundis * q["r" .. k]) end end end
		c.cuesta = c.falta * q.K
		return c.cuesta
	end
	local P, precio, entera = {}, 0, 0
	if mio and q.junta then for k, z in ipairs(q.junta) do P[k] = { id = z[1], x = z[2] } end
	else for k = 1, 2 do if q["i" .. k] then P[k] = { id = q["i" .. k], x = q["r" .. k], hecha = q["b" .. k] ~= q["i" .. k] and q["b" .. k] or nil } end end end
	for _, z in ipairs(P) do
		z.q, z.pide = R.pr(z.id), c.resta * z.x
		z.tiene = hay(z.id)
		-- una barra que se compra hecha también sale de tu mena
		if not z.hecha and z.q.fundida and z.q.i1 and not z.q.i2 then z.hecha = z.q.i1 end
		z.barras = z.hecha and usar(z.hecha, z.pide) or 0 -- la barra de cobre que ya tenés no hay que fundirla; la mena de estaño que ya tenés reemplaza a la barra
		z.falta = z.pide - z.barras
		z.falta = z.falta - usar(z.id, z.falta)
		precio, entera = precio + z.falta * z.q.K, entera + z.x * z.q.K
	end
	local ajuste = vos and entera > 0 and q.K / entera or 1 -- si lleva algo más que esas dos cosas, el precio lo cuenta
	for _, z in ipairs(P) do z.cuesta = z.falta * z.q.K * ajuste end
	c.partes, c.cuesta = P, precio * ajuste
	return c.cuesta
end
local function copia(t) local r = {} for k, v in pairs(t) do r[k] = v end return r end

-- Dónde empezó el paso que se está haciendo. La ruta se calcula siempre desde tu nivel de ahora: sin esto, la barra no podría llenarse.
local function comienzo(n, e, s)
	local T = type(G.PJ.comienzo) == "table" and G.PJ.comienzo or {}
	G.PJ.comienzo = T
	local c = type(T[n]) == "table" and T[n] or nil
	-- la misma receta, o el mismo final: si cambió lo que conviene hacer para llegar, la barra no vuelve atrás
	if c and type(c[2]) == "number" and c[2] <= s and (c[1] == e.r.rid or c[3] == e.b) then c[1], c[3] = e.r.rid, e.b
	else
		c = { e.r.rid, s, e.b }
		for _, x in ipairs(G.PJ.sigo[n] and G.PJ.sigo[n].pasos or {}) do if x[3] == e.r.rid and x[1] <= s and x[2] > s then c[2] = x[1] end end
		T[n] = c
	end
	return c[2]
end
-- Al terminar un paso con la ruta a la vista: la barra se llena, cae el sello y el paso siguiente sube a su lugar. Mientras tanto la hoja no cambia.
local function festejar(g, n, s)
	local h = g.hecho
	g.hecho = nil
	if not h or h.n ~= n or s < h.b or s > h.b + 5 or not g:IsVisible() or not G.Animar.Prendido() or L.estrena then return false end
	local f = h.f
	g.sella = n
	f.parada:Poner(s, "hoy")
	f.barra:Poner(1, Z.faltan(0), h.clave)
	local _, _, _, x, y = f:GetPoint(1)
	g.sello:Caer(x + ANCHO_PASO / 2, f:GetHeight() / 2 - y, function(va) G.Animar.Ir(f, va, function(q) f:SetAlpha(1 - q) end) end, function()
		g.sella, g.suben = nil, true
		f:SetAlpha(1)
		L.Refrescar(true)
	end)
	return true
end
-- terminado un paso, el camino avanza: el que seguía crece en el lugar de hoy y los demás suben una parada
local function subirPasos(g)
	g.suben = nil
	local P, ultimo = {}, 1
	for k, f in ipairs(g.f) do
		local _, _, _, x, y = f:GetPoint(1)
		P[k] = { x, y }
		if f:IsShown() then ultimo = k end
	end
	G.Animar.Ir(g.f, 0.45, function(q)
		for k, f in ipairs(g.f) do
			f:SetPoint("TOPLEFT", P[k][1], P[k][2] - (k == 1 and 30 or ALTO_PASO) * (1 - q))
			f:SetAlpha((f.alfa or 1) * (k == 1 and math.min(1, q * 2.4) or k >= ultimo and math.max(0, (q - 0.75) * 4) or 1)) -- el último no estaba a la vista: aparece cuando ya tiene lugar
		end
	end, G.Animar.suave)
end
-- quién enseña una receta, o dónde se consigue. Devuelve si ya está en las bolsas, su lugar en el mapa, y el texto, largo y corto
local function comoSeAprende(R, n, r)
	local tiene = (r.scroll or 0) > 0 and R.hay(r.scroll) > 0
	if tiene then return true, nil, "Aprendé la receta: ya la tenés." end
	local l = G.Lugar(r.texto)
	l = l and G.Marcas.Receta(r) or l
	local cuesta = r.precio > 0 and ": " .. G.Plata(r.precio) or ""
	if r.viaje and r.viaje.modo == "Subasta" then return false, l, "Te falta la receta. En la subasta" .. cuesta, "Receta, en la subasta" .. cuesta end
	local donde = l and (l.quien and G.AQuien(l) .. ", " or "") .. l.zona or r.texto:sub(1, 1):upper() .. r.texto:sub(2)
	return false, l, "Te falta la receta. " .. donde .. cuesta, "Te falta la receta. " .. (l and G.AQuien(l) or donde) .. cuesta, "Receta: " .. (l and G.AQuien(l) or donde) .. cuesta
end
local function lugarDelRango(n, e)
	local d = e.dato
	return G.Marcas.Que(G.Lugar(d[7] .. ", " .. d[8] .. " (" .. d[9] .. ")"), "p:" .. n .. ":" .. d[2] - 75, d[5] == "L" and "comprar" or "aprender", RANGO[e.rango] .. " de " .. n, d[10] / 100), nil, "Interface\\Icons\\" .. (d[5] == "L" and "INV_Misc_Book_09" or G.IconoProf[n])
end
-- en Compras, la placa de lo que hay que aprender primero: subir de rango, una receta, o varias de una vez
local function placaDeCompra(f, R, n, t)
	local c = t.c
	local function plata(x) return x > 0 and "   " .. G.Plata(x >= 100 and math.floor(x + 0.5) or x) or "" end
	if c.rango then
		local d = c.dato
		local l, _, dibujo = lugarDelRango(n, c)
		f.va, f.notas = function() L.VerProfesion(n, 1) end, { "Es lo primero: hasta que lo hagas, nada te da puntos.", "Clic para ver cómo se hace, paso a paso." }
		f:Poner(dibujo, "Subir a " .. RANGO[c.rango], d[7] .. ", " .. d[8] .. plata(c.cuesta), l, nil, d[7] .. plata(c.cuesta))
		return
	end
	if not t.varias then
		local r = c.receta
		local _, l, largo = comoSeAprende(R, n, r)
		local donde = r.texto
		donde = l and (l.quien and G.AQuien(l) .. ", " or "") .. l.zona or donde:sub(1, 1):upper() .. donde:sub(2)
		if largo:find("En la subasta", 1, true) then donde = "En la subasta" end
		f.va, f.notas = function() L.VerReceta(r.de or r) end, { "Todavía no la sabés: es lo primero.", "Clic para ver la receta." }
		f:Poner(r.src == "T" and G.IconoProf[n] or "INV_Scroll_03", "Aprender " .. r.es, donde .. plata(c.cuesta), l, nil, (l and G.AQuien(l) or donde) .. plata(c.cuesta))
		return
	end
	-- varias: con un solo instructor, él; con más, todos juntos en el mapa, numerados
	local suma, dice, P, por, maestros, sinLugar = 0, { "Cada una, cuando la ruta la pida:" }, {}, {}, true, false
	local subasta = true -- las que no tienen lugar se compran todas en la subasta
	for k, v in ipairs(t.varias) do
		local r = v.receta
		local l = G.Lugar(r.texto)
		suma = suma + v.cuesta
		dice[k + 1] = r.es .. (v.cuesta > 0 and ", " .. G.Plata(v.cuesta) or "")
		local mapa = l and G.MapaDe(l.zona)
		if mapa then
			local quien = l.quien or l.zona
			local clave = quien .. l.zona
			if not por[clave] then
				P[#P + 1] = { n = { #P + 1 }, mapa = mapa, zona = l.zona, x = l.x, y = l.y, quien = quien, duda = l.duda, r = r }
				por[clave] = true
			end
			maestros = maestros and r.src == "T"
		else
			sinLugar = true
			subasta = subasta and r.texto:find("subasta", 1, true) ~= nil
		end
	end
	local lugar, donde
	local otras = sinLugar and (subasta and " y la subasta" or " y otros") or ""
	if #P == 1 then
		donde = G.AQuien(P[1]) .. (P[1].quien ~= P[1].zona and not sinLugar and ", " .. P[1].zona or "") .. otras
		local uno = { quien = P[1].quien, zona = P[1].zona, x = P[1].x, y = P[1].y }
		lugar = maestros and G.Marcas.Instructor(n, uno, "Interface\\Icons\\" .. G.IconoProf[n]) or uno
	elseif #P > 0 then
		donde = #P .. (maestros and " instructor" or " lugar") .. "es" .. otras
		lugar = { quien = "Recetas de " .. n, icono = "Interface\\Icons\\INV_Scroll_03", recorrido = P, dice = "Tu ruta usa " .. #t.varias .. " recetas de acá." }
	elseif subasta then donde = "En la subasta"
	else donde = "Mirá quién las enseña, a la derecha" end
	f.va, f.notas = function() L.VerProfesion(n, 2) end, { table.concat(dice, "\n"), "Clic para verlas en la parte 2." }
	f:Poner("INV_Scroll_03", "Aprender " .. #t.varias .. " recetas", donde .. plata(suma), lugar)
end
-- con la receta en verde nadie sabe cuántas van a hacer falta: primero se compra lo que casi seguro vas a usar, y el resto según cómo te vaya
local function casiSeguras(e)
	if not (e and e.r and e.verde > 0) then return end
	local n = G.Motor.casiSeguras(e.a, e.b, e.r.y, e.r.z)
	return e.n - n >= 3 and n or nil
end
-- lo que pide un paso, con lo que ya hay de cada cosa
local function lleva(e)
	local T, seguras, libre = {}, casiSeguras(e), copia(e.libre or {})
	for k, c0 in ipairs(e.compras) do
		local c = { q = c0.q, pide = c0.pide, falta = c0.falta }
		if seguras then
			c.pide = c0.pide / e.compra * seguras
			c.falta = math.max(0, c.pide - c0.tiene)
		end
		repartir(c, libre, false)
		T[k] = c
	end
	return T, seguras
end
-- lo que se ve al apuntar un paso
local function notasDe(R, e, antes, final)
	local r, T = e.r, {}
	for _, z in ipairs(r.M) do T[#T + 1] = z[2] .. " × " .. z[1].nombre end
	local cambia = porQueCambia(R, antes, e):gsub("%s+$", "")
	return { "Cada una lleva " .. table.concat(T, " + ") .. (r.qty > 1 and ", y salen " .. r.qty or "") .. "." .. espera(r), cambia ~= "" and cambia or "Es la primera de tu ruta.",
		e.suerte and "Vas a necesitar unas " .. e.n .. " para llegar a " .. e.b .. ". Hacelas de a pocas: puede que llegues con menos." or "Con " .. e.n .. " llegás a " .. e.b .. ": cada una da un punto.",
		e.suerte and "Da un punto siempre hasta " .. r.y .. ", y cada vez menos hasta " .. r.z .. "." .. (e.max > e.n and " En el peor caso podrían ser " .. e.max .. "." or "") or "No necesitás más.",
		r.subasta and "Dónde venderlas: en la subasta, a unos " .. G.Plata(r.rec) .. " cada una. Se venden " .. math.floor((r.rot or 0) + 0.5) .. " por día (datos del @VENTAS@), así que salen seguido." or r.npc > 0 and "Dónde venderlas: con un vendedor, a " .. G.Plata(r.npc) .. " cada una. " .. G.PorQueVendedor(r) or G.PorQueVendedor(r), final }
end
-- un tramo que se sube jugando, o para el que no hay receta: título, detalle, lugar, y el detalle más corto
local function jugando(R, n, e, s)
	if not e.junta then
		local t = n == "Minería" and G.Tramo(n, e.a)
		if not t then return "Sin receta hasta " .. e.b, "No encontré una receta que puedas aprender para este tramo. Revisá en la parte 2 las que salen de botín." end
		return "Extraé mineral hasta " .. e.b, "En este tramo, fundir no da puntos. Dónde: " .. t[3] .. G.DeNivel(t[3]) .. ". Sin costo, mientras jugás.", G.DondeSubir(n, math.max(e.a, s), t[3]), "Fundir no da puntos. Dónde: " .. t[3] .. G.DeNivel(t[3]) .. ".", "Dónde: " .. t[3] .. G.DeNivel(t[3]) .. "."
	end
	local extra = ""
	if n == "Minería" then
		for _, x in ipairs(FUNDIR) do
			for _, z in ipairs(R.deProf[n] or {}) do
				if z.rid == x[1] and z.sabida and e.a < z.z and e.b > z.learn then extra = " Fundí las barras: suben hasta " .. z.z .. "." end
			end
		end
	end
	-- lo que aparece después del tramo todavía no le sirve
	local que = e.junta[4]:gsub(" Desde (%d+), [^%.]+%.", function(q) if tonumber(q) >= e.b then return "" end end)
	local donde = "Dónde: " .. e.junta[3] .. G.DeNivel(e.junta[3]) .. "."
	return (n == "Minería" and "Extraé mineral hasta " or n == "Pesca" and "Pescá hasta " or n == "Desuello" and "Desollá hasta " or "Recolectá hierbas hasta ") .. e.b, donde .. " " .. que .. extra, G.DondeSubir(n, math.max(e.a, s), e.junta[3]), donde .. " " .. que, donde
end
local function refrescarRuta(g, p)
	local R, n = G.R, p.elegida
	local s, tope = R.P.prof[n][1], R.P.prof[n][2]
	if g.sella then
		if g.sella == n then return end
		g.sella = nil
		g.sello:Cortar()
		for _, f in ipairs(g.f) do f:SetAlpha(1) end
	end
	if festejar(g, n, s) then return end
	local meta, m = hasta(p), modo(n)
	local recolectar = G.Motor.RECOLECTAR[n]
	local sigo = G.PJ.sigo[n]
	if sigo and (sigo.hasta <= s or recolectar) then
		G.PJ.sigo[n] = nil
		sigo = nil
	end
	if sigo then meta, m = sigo.hasta, sigo.modo end
	g.hasta.refrescar()
	local juntando = recolectar or n == "Minería" and m ~= "subasta" -- picando vetas se sube gratis: no tiene sentido comprar la mena
	local quieto = recolectar or sigo -- con la ruta fija, o si solo se sube jugando, no hay nada que elegir
	g.modos:refrescar()
	g.modos.t:SetText(n == "Minería" and "Extraer el mineral" or "Usar lo que tengo")
	g.modos:SetShown(not recolectar)
	for _, b in ipairs({ g.modos, g.pocas }) do
		b:EnableMouse(not quieto)
		b:SetAlpha(quieto and 0.55 or 1)
	end
	for _, b in ipairs({ g.hasta.menos, g.hasta.campo, g.hasta.mas }) do
		b:EnableMouse(not sigo)
		b:SetAlpha(sigo and 0.55 or 1)
	end
	local C = { pasos = {}, compras = {}, total = 0, recetas = 0, limpio = 0, llega = s }
	if s < 300 then
		if juntando then C.pasos = tramos(n, s, meta) else C = R.Ruta(n, meta, m, sigo and sigo.pasos) end
	end
	g.ruta = C
	-- lo que cuesta cada paso, contando de verdad lo que hay: lo que usa uno no queda para el siguiente
	local queda = { nada = m == "subasta" }
	for _, e in ipairs(C.pasos) do
		e.libre, e.paga = copia(queda), 0
		for _, c in ipairs(e.compras or {}) do e.paga = e.paga + repartir({ q = c.q, pide = c.pide, falta = c.falta }, queda) end
	end
	local elegir = s < 300 and not juntando and #C.pasos > 0
	local hay = false
	if elegir then
		local barata, igual = R.Ruta(n, meta, m, nil, "gastar"), R.Ruta(n, meta, m, nil, "igual")
		hay = igual.verdes < barata.verdes - 0.005 -- si las dos son la misma, no hay nada para elegir
		for k, c in ipairs({ igual, barata }) do
			local pl = c.limpio >= 100 and math.floor(c.limpio + 0.5) or c.limpio -- desde 1 de oro, sin los cobres
			g.opciones[k].d = "Unas " .. c.veces .. " piezas. " .. (pl > 0.005 and "Cuesta unos " .. G.Plata(pl) or "Recuperás el gasto") .. "."
		end
		g.pocas:refrescar()
	end
	g.pocas:SetShown(hay)
	g.igual:SetShown(elegir and not hay)
	if elegir and not hay then g.igual:SetText(C.verdes > 0 and "Hoy hay una sola ruta que convenga." or "La ruta más barata ya evita las verdes.") end
	g.t:SetText((n == "Primeros auxilios" and "Ruta: " or "Ruta de ") .. n)
	g.seguir:SetShown(not juntando and s < 300)
	g.seguir:refrescar()
	-- la frase verde
	local frase
	if s >= 300 then frase = "Llegaste al máximo. No hay más ruta."
	elseif s >= tope and s >= meta then frase = "Llegaste al límite. El próximo paso es subir de rango."
	elseif n == "Minería" and C.pasos[1] and not C.pasos[1].r then frase = "Fundir no alcanza: en algunos tramos hay que extraer mineral. Comprar la mena solo sirve donde se indica."
	elseif C.pasos[1] and not C.pasos[1].r and not C.pasos[1].junta then frase = "No encontré una receta que puedas aprender para este tramo."
	end
	g.frase:SetText(frase or "")
	alMedio(g.frase, 36)
	g.verde:SetShown(frase ~= nil)
	-- el aviso: un plan mejor que el que seguís, o vender lo tuyo
	local a, t, fuerte = C.aviso, nil, false
	local verdes, corto = nil, nil -- los puntos que quedan con la receta en verde: también se avisan cuando hay algo más que decir
	if #C.pasos > 0 and (C.verdes or 0) > 0 then
		local v = C.verdes == 1 and "Un punto queda" or math.floor(C.verdes + 0.5) .. " puntos quedan"
		verdes = v .. " con la receta en verde, que sube poco"
		corto = " " .. verdes .. "."
	end
	if sigo then
		local otra = R.Ruta(n, meta, m)
		local ahorra = C.limpio - otra.limpio
		fuerte = ahorra > math.max(20, 0.1 * math.abs(C.limpio))
		t = fuerte and "Apareció una ruta mejor: gastarías unos " .. G.Plata(ahorra) .. " menos. Para verlo, desmarcá \"Fijar esta ruta\"." or "Tu ruta hasta " .. meta .. " está fija. Hoy sigue siendo buena: si aparece una bastante mejor, te aviso acá."
		if not fuerte and verdes then t = "Tu ruta hasta " .. meta .. " está fija y sigue siendo buena." end
		t = t .. (corto or "")
	elseif a and a.activo then
		fuerte = true
		t = "Alternativa: con " .. a.r.es .. " te quedan " .. G.Plata(a.gana) .. " más que con tus materiales. Solo si hay " .. a.cuantos .. " de " .. a.nombre .. " a " .. G.Plata(a.hasta) .. " o menos. Si no, usá los tuyos."
	elseif n == "Minería" and juntando then
		t = "Fundí el mineral en una forja: da puntos y se vende mejor."
	elseif recolectar then t = n == "Pesca" and (tope < 150 and "Para Oficial: 50 puntos (ver la parte 1)." or tope < 225 and "Para Experto: 125 puntos, nivel 20 y un libro (ver la parte 1)." or tope < 300 and "Para Artesano: 225 puntos, nivel 35 y una misión (ver la parte 1)." or "Ya tenés el último rango: llega hasta 300.") or "En Bolsas y banco podés ver si conviene vender o guardar lo que recolectes."
	end
	-- lo que ya tenés cambia la ruta: que se vea por qué los niveles no son los mismos
	if not t and elegir and m ~= "subasta" and C.pasos[1] and C.pasos[1].r then
		local uno, otro = C.pasos[1], R.Ruta(n, meta, "subasta").pasos[1]
		if otro and otro.r and (otro.r.es ~= uno.r.es or otro.b ~= uno.b) then
			t = "La ruta aprovecha lo que ya tenés: conviene " .. uno.r.es .. " hasta " .. uno.b .. ". Comprando todo, " .. (otro.r.es == uno.r.es and "sería " or "sería " .. otro.r.es .. " ") .. "hasta " .. otro.b .. "."
		end
	end
	if not t and elegir and verdes and not G.PJ.pocas[n] then -- no siempre se pueden evitar
		t = verdes .. ": " .. (C.sinOtra and "no hay otra que puedas usar en ese tramo." or "evitarlo encarece bastante la ruta.") .. " Para no comprar de más, seguí \"Este paso\"."
	end
	local pobre = false
	if not t and not juntando and #C.pasos > 0 and C.pasos[1].r and C.llega < meta then
		pobre = true
		t = (C.llega <= s and "Tu oro no alcanza para empezar esta ruta" or "Tu oro alcanza hasta los " .. C.llega .. " puntos, más o menos") .. ", sin gastar más de la mitad. Comprá de a un paso: lo que fabricás y vendés paga el siguiente."
	end
	-- lo urgente va arriba, en su recuadro; lo que solo explica, en el signo de pregunta. El camino ocupa todo lo que queda
	local dice = t and not fuerte and not pobre and t or nil
	-- con el signo al lado, un oficio de nombre largo achica su título: si no, el signo tapa la casilla
	g.t.ancho = H - 138 - (dice and g.que:GetWidth() + 4 or 0)
	g.t:SetWidth(g.t.ancho)
	g.t:SetText(g.t:GetText())
	g.que:Mostrar(D + math.ceil(g.t:GetUnboundedStringWidth()) + 8, dice)
	if dice then t = nil end
	g.av:SetShown(t ~= nil)
	local y0 = 50 + (frase and 40 or 0) + (t and 40 or 0)
	g.aviso:SetText(t or "")
	alMedio(g.aviso, 36)
	Z.poner(g.av, D, frase and 89 or 49, H, 36)
	-- los pasos, con los cambios de rango en su lugar
	local pasos = {}
	for _, e in ipairs(C.pasos) do pasos[#pasos + 1] = e end
	for k = math.floor(tope / 75 + 0.5) + 1, 4 do
		local r = G.Base.rangos[n][k]
		if r and (r[2] - 75 < meta or s >= r[2] - 75) then
			local lugar = 1
			for j, e in ipairs(pasos) do if e.rango or e.a < r[3] then lugar = j + 1 end end
			table.insert(pasos, lugar, { rango = k, a = math.max(s, r[3]), dato = r })
		end
	end
	-- cada cuánto da un punto: si cambia de color adentro del paso, hasta dónde vale
	for _, e in ipairs(C.pasos) do
		local r = e.r
		if r then
			local medio = math.floor((r.y + r.z) / 2)
			local co = e.a < r.y and "Naranja" or e.a < medio and "Amarilla" or "Verde"
			e.sube, e.color = co == "Naranja" and e.suerte and "Siempre hasta " .. r.y or co == "Amarilla" and e.b > medio + 1 and "Cada vez menos" or "Sube " .. Z.SUBE[co][1]:lower(), Z.SUBE[co][2]
		end
	end
	-- el paso elegido: el que se tocó o, si no, el primero que toca hacer
	local ahora, elegido
	for _, e in ipairs(C.pasos) do
		if e.r then
			ahora = ahora or e
			if p.paso and p.paso.r and p.paso.r.rid == e.r.rid and p.paso.b == e.b then elegido = elegido or e end
		end
	end
	elegido = elegido or ahora
	g.elegido = elegido
	-- en el límite del rango no hay nada para fabricar: hasta subir de rango nada da puntos, así que el paso de hoy es ese y lo demás queda apagado
	local frenado = s >= tope and tope < 300
	local sigue, tocado = math.floor(tope / 75 + 0.5) + 1, elegido and p.paso and p.paso.r and p.paso.r.rid == elegido.r.rid and p.paso.b == elegido.b
	-- el de hoy: subir de rango si estás en el límite; si no, lo primero que da puntos. Los demás, en su orden
	local hoy, cual = nil, 1
	for k, e in ipairs(pasos) do if not hoy and (frenado and e.rango == sigue or not frenado and not e.rango) then hoy, cual = e, k end end
	hoy = hoy or pasos[1]
	local resto = {}
	for k, e in ipairs(pasos) do if e ~= hoy then resto[#resto + 1] = { e, pasos[k - 1] and (pasos[k - 1].r and pasos[k - 1] or pasos[k - 2]) } end end
	local ya = not frenado and ahora and ahora.a <= s and ahora or nil
	tocado = tocado and elegido ~= hoy
	g.hecho = nil

	-- el de hoy, en grande
	local f = g.f[1]
	f:SetShown(hoy ~= nil)
	local alto, PARADAS = 0, {}
	if hoy then
		local e, r = hoy, hoy.r
		f.paso, f.r, f.rango, f.id, f.hechizo, f.nombre, f.notas, f.porque = e, r and (r.de or r), e.rango, nil, nil, nil, nil, r and f.explica or nil
		f.ver:SetShown(f.r ~= nil)
		f.alfa = 1
		f:SetAlpha(1)
		f.e:SetText("")
		f.quien:SetText("")
		f.mapa:Llevar()
		f.barra:SetShown(r ~= nil)
		f.c:SetShown(r ~= nil or e.rango ~= nil)
		f.corte:SetShown(r ~= nil)
		for _, b in ipairs(f.m) do b:SetShown(r ~= nil) end
		f.parada:Poner(e == ya and s or e.a, e.rango and "rango" or "hoy")
		f:marcar(not tocado and not G.PJ.listaToda and r ~= nil)
		f.a.ancho = (r or e.rango) and 196 or ANCHO_PASO - 74
		f.a:SetWidth(f.a.ancho)
		f.a:SetTextColor(Z.hex(Z.VERDE))
		f.n:SetTextColor(Z.hex(Z.TINTA))
		if r then
			local M_, seguras = lleva(e)
			f.id, f.hechizo = r.id, r.rid
			f.icono:SetTexture(Z.iconoReceta(r))
			-- el juego tiene recetas distintas con el mismo nombre: ahí se agrega con qué se hace
			Z.nombre(f.n, r.es .. (G.Gemela(r) and " (con " .. r.M[1][1].nombre .. ")" or ""), 17)
			Z.calidad(f.n, r.id)
			f.a:SetText("Hacé " .. (e.suerte and "unas " or "") .. e.n .. " y llegás a " .. e.b)
			f.c:Poner(e.sube, e.color)
			local desde = e == ya and comienzo(n, e, s) or e.a
			local clave = n .. " " .. e.r.rid .. " " .. desde
			if e == ya then
				f.barra:Poner((s - desde) / math.max(1, e.b - desde), Z.faltan(e.b - s), clave)
				g.hecho = { n = n, b = e.b, f = f, clave = clave }
			else f.barra:Poner(0, e.b - e.a == 1 and "1 punto" or e.b - e.a .. " puntos") end
			for j, b in ipairs(f.m) do
				local c = M_[j]
				local mas = j == 4 and #M_ > 4 and #M_ - 3 -- no entran todos: el último lugar dice cuántos faltan ver
				b:SetShown(c ~= nil)
				if c then
					local function por(x) return math.ceil(x - 1e-9) + 0 end
					local pide, hay_ = por(c.pide), por(c.pide - c.resta)
					local lista_ = hay_ >= pide
					b.id = not mas and c.q.id or nil
					b.icono:SetTexture(mas and "Interface\\Icons\\INV_Misc_Bag_08" or C_Item.GetItemIconByID(c.q.id))
					b.barra:SetShown(not mas and m ~= "subasta")
					b.n:SetText(mas and "Y otros " .. mas or c.q.nombre)
					Z.calidad(b.n, not mas and c.q.id or nil)
					b.v:SetText(mas and "" or m == "subasta" and pide or hay_ .. " de " .. pide)
					b.v:SetTextColor(Z.hex(m == "subasta" and Z.TINTA or lista_ and Z.VERDE or "8F1A0A"))
					b.barra:Poner(hay_ / math.max(1, pide), "", c.q.id)
					b.notas = {}
					if mas then for i = 4, #M_ do b.notas[#b.notas + 1] = por(M_[i].pide) .. " × " .. M_[i].q.nombre end
					else
						b.notas[1] = not lista_ and m ~= "subasta" and (c.falta <= 0 and "Lo que falta lo hacés con lo que tenés." or "Te faltan " .. pide - hay_ .. ".") or nil
						if seguras then b.notas[#b.notas + 1] = "Es para " .. seguras .. " de unas " .. e.n .. ". El resto, según cómo te vaya." end
					end
				end
			end
			alto = 86 + math.ceil(math.min(4, #M_) / 2) * 38 + 34
			Z.poner(f.corte, 11, alto - 33, ANCHO_PASO - 22, 1)
			f.quien:SetPoint("TOPLEFT", 11, -(alto - 23))
			f.mapa.y = alto - 27
			if r.sabida then
				f.quien.ancho = ANCHO_PASO - 22
				f.quien:SetWidth(f.quien.ancho)
				f.quien:SetTextColor(Z.hex(Z.TINTA))
				-- con oro de por medio, el cobre solo ensucia el renglón
				local vuelve, pone = e.n * r.rec, e.paga < 0.05 and "Tenés los materiales" or "Materiales: " .. redondo(e.paga)
				Z.mejor(f.quien, pone .. (vuelve > 0.005 and (r.subasta and ". En la subasta sacás unos " or ". Un vendedor te paga ") .. redondo(vuelve) or "") .. ".", vuelve > 0.005 and pone .. (r.subasta and ". Subasta: unos " or ". Vendedor: ") .. redondo(vuelve) .. "." or nil)
			else
				local tiene, l, a1, a2, a3 = comoSeAprende(R, n, r)
				f.mapa:Llevar(l, nil, "Interface\\Icons\\" .. (r.src == "T" and G.IconoProf[n] or "INV_Scroll_03")) -- un instructor, o quien vende la receta
				f.quien.ancho = f.mapa:IsShown() and 286 or ANCHO_PASO - 22
				f.quien:SetWidth(f.quien.ancho)
				f.quien:SetTextColor(Z.hex(tiene and Z.VERDE or "8F1A0A"))
				Z.mejor(f.quien, a1, a2, a3)
			end
			f.notas = notasDe(R, e, pasos[cual - 1] and (pasos[cual - 1].r and pasos[cual - 1] or pasos[cual - 2]), "Clic en el ícono: la receta completa.")
		else
			f.icono:SetTexture("Interface\\Icons\\" .. G.IconoProf[n])
			f.mapa.y = 34
			if e.rango then
				local d = e.dato
				local ok = s >= d[3] and R.P.nivel >= d[4]
				local pobre_ = ok and d[10] / 100 > R.P.dinero -- llegaste, pero todavía no lo podés pagar
				f.n:SetText("Subí a " .. RANGO[e.rango] .. ", hasta " .. d[2])
				f.a:SetText("Pide " .. pideTexto(d):lower())
				f.c:Poner(pobre_ and "Te falta oro" or ok and "Ya podés" or "Todavía no", pobre_ and "B0241A" or ok and "2F8A36" or "2A6CB8")
				local que = (d[5] == "L" and "Libro: " .. d[6] .. ". " or d[5] == "M" and "Misión: " .. d[6] .. ". " or "") .. d[7] .. ", " .. d[8] .. " (" .. d[9] .. ")." .. (d[10] > 0 and " Cuesta " .. G.Plata(d[10] / 100) .. "." or "")
				local cuando = pobre_ and " Hacelo apenas juntes ese oro" or ok and " Hacelo ahora" or s >= d[3] and " Ya tenés los puntos: hacelo al llegar al nivel " .. d[4] or " Hacelo al llegar a " .. d[3]
				Z.mejor(f.e, que .. cuando .. (ok and ": sin esto no podés superar " or ". Sin esto no podés superar ") .. d[2] - 75 .. ".", que .. cuando .. ".", que)
				f.mapa:Llevar(lugarDelRango(n, e))
				f.nombre, f.notas = "Subir a " .. RANGO[e.rango], { "Clic para ver cómo se hace, paso a paso." }
			else
				local t1, t2, l, t3, t4 = jugando(R, n, e, s)
				f.n:SetText(t1)
				f.a:SetText(e.junta and "Sin costo, mientras jugás" or "")
				Z.mejor(f.e, t2, t3, t4)
				f.mapa:Llevar(l)
				f.nombre = "De " .. e.a .. " a " .. e.b
			end
			-- el botón, abajo de lo escrito
			alto = 62 + math.ceil(f.e:GetStringHeight()) + 12 + (f.mapa:IsShown() and 24 or 0)
			f.mapa.y = alto - 28
			if f.mapa:IsShown() then f.mapa:Llevar(f.mapa.lugar) end
		end
		Z.poner(f, D + SANGRIA, y0, ANCHO_PASO, alto)
		f:Alto(alto, ANCHO_PASO)
		f.parada:SetPoint("CENTER", f, "TOPLEFT", EJE - SANGRIA, -32)
		f.parada:Medir(40)
		PARADAS[1] = { y0 + 32, 40 }
		y0 = y0 + alto + 5
	end

	-- los que siguen: un renglón cada uno
	local entran = math.min(#g.f - 1, math.floor((517 - y0) / ALTO_PASO))
	-- si sobra un pedazo, los renglones se separan un poco: la hoja termina siempre en el mismo lugar
	local cada = math.min(ALTO_PASO + 10, math.floor((517 - y0) / math.max(1, math.min(entran, #resto))))
	g.hojas.Mover(y0, entran * cada - 2)
	local desde = g.hojas.ajustar(#resto, entran)
	local fin
	for k = 2, #g.f do
		local f, x = g.f[k], k - 1 <= entran and resto[desde + k - 1] or nil
		f:SetShown(x ~= nil)
		if x then
			local e = x[1]
			local r, y = e.r, y0 + (k - 2) * cada
			fin = y + cada / 2
			PARADAS[#PARADAS + 1] = { fin, 36 }
			f:SetPoint("TOPLEFT", D + SANGRIA, -y)
			if f.cada ~= cada then
				f.cada = cada
				local baja = math.floor((cada - ALTO_PASO) / 2)
				f:SetHeight(cada - 2)
				f:Alto(cada - 2, ANCHO_PASO)
				f.icono:SetPoint("TOPLEFT", 7, -9 - baja)
				f.icono.borde:SetPoint("TOPLEFT", 5, -7 - baja)
				f.n:SetPoint("TOPLEFT", 50, -8 - baja)
				f.d:SetPoint("TOPLEFT", 50, -28 - baja)
				f.mapa.y = 17 + baja
				f.parada:SetPoint("CENTER", f, "TOPLEFT", EJE - SANGRIA, -cada / 2)
			end
			f.paso, f.r, f.rango, f.id, f.hechizo, f.nombre, f.notas, f.porque = e, r and (r.de or r), e.rango, nil, nil, nil, nil, r and f.explica or nil
			f.ver:SetShown(f.r ~= nil)
			-- dónde se aprende la receta o se sube de rango. Con el botón, lo escrito se corre
			local tiene, sitio = false, nil
			if r and not r.sabida then
				tiene, sitio = comoSeAprende(R, n, r)
				f.mapa:Llevar(sitio, nil, "Interface\\Icons\\" .. (r.src == "T" and G.IconoProf[n] or "INV_Scroll_03"))
			elseif e.rango then f.mapa:Llevar(lugarDelRango(n, e))
			else f.mapa:Llevar() end
			f.n.ancho = f.mapa:IsShown() and ANCHO_PASO - 142 or ANCHO_PASO - 58
			f.n:SetWidth(f.n.ancho)
			if r or e.rango then
				f.d.ancho = f.n.ancho
				f.d:SetWidth(f.d.ancho)
			end
			f.parada:Poner(e.a, e.rango and "rango" or "papel")
			f:marcar(tocado and e == elegido and not G.PJ.listaToda)
			f.alfa = frenado and not (tocado and e == elegido) and 0.62 or 1
			f:SetAlpha(f.alfa)
			f.d:SetTextColor(Z.hex(Z.SUAVE))
			f.n:SetTextColor(Z.hex(Z.TINTA))
			if r then
				f.id, f.hechizo = r.id, r.rid
				f.icono:SetTexture(Z.iconoReceta(r))
				Z.nombre(f.n, (e.suerte and "Unas " or "") .. e.n .. " × " .. r.es .. (G.Gemela(r) and " (con " .. r.M[1][1].nombre .. ")" or ""), 15)
				Z.calidad(f.n, r.id)
				local pone = e.paga < 0.05 and "Tenés los materiales" or "Materiales: " .. redondo(e.paga)
				local vale = r.precio > 0 and G.Plata(r.precio) or nil
				if r.sabida then f.d:SetText(pone)
				elseif tiene then f.d:SetText("Ya tenés la receta. " .. pone)
				elseif not sitio and r.viaje and r.viaje.modo == "Subasta" then Z.mejor(f.d, "Receta en la subasta" .. (vale and ", " .. vale or "") .. ". " .. pone, "Receta en la subasta. " .. pone, "Receta en la subasta.") -- sin botón Mapa: no hay un lugar adonde ir
				else Z.mejor(f.d, "Te falta la receta" .. (vale and ", " .. vale or "") .. ". " .. pone, vale and "Receta: " .. vale .. ". " .. pone or "Te falta la receta.") end
				f.notas = notasDe(R, e, x[2], "Clic: a la izquierda ves qué comprar para este paso.")
			else
				f.icono:SetTexture("Interface\\Icons\\" .. G.IconoProf[n])
				if e.rango then
					local d = e.dato
					local ok, plata = s >= d[3] and R.P.nivel >= d[4], d[10] > 0 and G.Plata(d[10] / 100) or nil
					f.n:SetText("Subí a " .. RANGO[e.rango] .. ", hasta " .. d[2])
					f.d:SetText((ok and "Ya podés" or "Pide " .. (R.P.nivel < d[4] and "nivel " .. d[4] or d[3] .. " puntos")) .. (plata and ", " .. plata or "") .. ".")
					f.d:SetTextColor(Z.hex(ok and Z.VERDE or "8F1A0A"))
					f.nombre, f.notas = "Subir a " .. RANGO[e.rango], { "Pide " .. pideTexto(d):lower() .. ".", d[7] .. ", " .. d[8] .. " (" .. d[9] .. ").", "Clic para ver cómo se hace, paso a paso." }
				else
					local t1, t2, l, _, t4 = jugando(R, n, e, s)
					f.n:SetText(t1)
					f.mapa:Llevar(l)
					f.nombre, f.notas = "De " .. e.a .. " a " .. e.b, { t2 }
					f.d.ancho = l and ANCHO_PASO - 142 or ANCHO_PASO - 58
					f.d:SetWidth(f.d.ancho)
					-- si no entran todas las zonas, las dos primeras o una sola
					local todas = (t4 or t2):gsub(", de nivel %d+ o más", "") -- el nivel va en el cartelito: acá no entra
					local dos, una = todas:match("^(Dónde: [^,]+, [^,]+), "), todas:match("^(Dónde: .-), ") or todas:match("^(Dónde: .-) o ")
					Z.mejor(f.d, todas, dos and dos .. " y más.", una and una .. " y más.")
				end
			end
		end
	end
	-- la línea une las paradas; si abajo quedan más, sigue
	local arriba = hoy and y0 - alto - 5 + 32 or y0
	g.camino.Poner(arriba, fin and (desde + entran < #resto and fin + cada / 2 or fin) or arriba, PARADAS)
	if g.suben then subirPasos(g) end
	-- lo que hace falta: primero aprender, después lo que hay que comprar, lo que juntás, y al final lo que ya tenés
	local L2, faltan, aprender, toda = {}, {}, {}, G.PJ.listaToda or false
	local total, ahorro = 0, 0 -- lo que vas a gastar, y lo que no gastás porque lo recolectás vos
	-- en el límite, si ya podés, "Este paso" es subir de rango: sin eso los materiales de la receta que sigue no te sirven
	local despues, rango = nil, nil
	if frenado and (toda or not tocado) then
		for _, e in ipairs(pasos) do if e.rango == sigue and s >= e.dato[3] and R.P.nivel >= e.dato[4] then rango = e end end
		if rango then
			total = rango.dato[10] / 100
			L2[1] = { rango = rango.rango, dato = rango.dato, orden = -1, cuesta = total }
			if not toda then despues, elegido = elegido, nil end
		end
	end
	for _, e in ipairs(C.pasos) do
		if e.r and (toda or e == elegido) and not e.r.sabida and not aprender[e.r.rid] and not ((e.r.scroll or 0) > 0 and R.hay(e.r.scroll) > 0) then
			local c = { receta = e.r, orden = 0, cuesta = e.r.precio or 0 }
			aprender[e.r.rid], aprender[#aprender + 1], L2[#L2 + 1] = true, c, c
			total = total + c.cuesta
		end
	end
	local seguras = not toda and casiSeguras(elegido) or nil
	local libre = toda and { nada = m == "subasta" } or elegido and copia(elegido.libre or {}) or {}
	for _, c0 in ipairs(toda and C.compras or elegido and elegido.compras or {}) do
		local c = { q = c0.q, pide = c0.pide, falta = c0.falta }
		if seguras then
			c.pide = c0.pide / elegido.compra * seguras
			c.falta = math.max(0, c.pide - c0.tiene)
		end
		c.para = paraQue(c.q.id, toda and C.pasos or { elegido }, seguras)
		c.mio = c.falta > 0 and c.q.puede and G.PJ.fuente[c.q.id] == "juntar" or false
		c.orden = c.falta <= 0 and 2 or 1
		repartir(c, libre, c.mio)
		if c.mio then ahorro = ahorro + c.cuesta else total = total + c.cuesta end
		if c.orden == 1 and not c.mio then faltan[#faltan + 1] = c end
		L2[#L2 + 1] = c
	end
	g.faltan, g.aprender = faltan, aprender
	g.alcance:Poner(toda and 2 or 1)
	g.alcance:SetShown(#C.compras > 0)
	G.Motor.ordenar(L2, function(x, y)
		if x.orden ~= y.orden then return x.orden < y.orden end
		return x.cuesta > y.cuesta
	end)
	-- los renglones de la tabla. Lo que hacés vos, como la barra de bronce, va con lo que pide la receta; debajo, con qué se hace lo que falta
	local T, casillas = {}, false
	for _, c in ipairs(L2) do
		local q = c.q
		if c.rango then T[1] = { c = c }
		elseif not q then
			-- varias recetas para aprender van en un solo renglón: si no, taparían los materiales
			local ya_ = T[#T] and T[#T].c.receta and T[#T]
			if ya_ then
				ya_.varias = ya_.varias or { ya_.c }
				table.insert(ya_.varias, c)
			else T[#T + 1] = { c = c } end
		else
			T[#T + 1] = { c = c, q = q, x = 1, cuesta = c.cuesta }
			for _, z in ipairs(c.partes or {}) do T[#T + 1] = { c = c, q = z.q, z = z, cuesta = z.cuesta } end
			casillas = casillas or c.orden == 1 and q.puede ~= nil
		end
	end
	local placas = 0
	for _, t in ipairs(T) do if t.c.rango or t.c.receta then placas = placas + 1 end end
	local d2 = g.compras.ajustar(#T, #g.c - (placas > 0 and 1 or 0))
	local yc, np = 237, 0
	for _, f in ipairs(g.pl) do f:Hide() end
	-- las columnas: con la de las casillas, las otras se aprietan un poco
	local COL = casillas and { { 40, 142 }, { 180, 56 }, { 236, 40 }, { 278, 50 }, { 326, 72 }, { 402, 48 } } or { { 40, 168 }, { 206, 58 }, { 264, 46 }, { 310, 52 }, { 362, 82 } }
	for k, t in ipairs(g.cab) do
		t:SetShown(#T > 0 and COL[k] ~= nil)
		if COL[k] then
			t:SetPoint("TOPLEFT", M + COL[k][1], -221)
			t:SetWidth(COL[k][2])
			t.ancho = COL[k][2]
		end
	end
	for k, f in ipairs(g.c) do
		local t = T[d2 + k]
		local c = t and t.c
		if c and not c.q then
			np = np + 1
			g.pl[np]:SetPoint("TOPLEFT", M, -yc)
			placaDeCompra(g.pl[np], R, n, t)
			yc, c = yc + 47, nil
		end
		if yc + 32 > 468 then c = nil end
		f:SetShown(c ~= nil)
		if c then
			f:SetPoint("TOPLEFT", M, -yc)
			yc = yc + 33
		end
		f.nombre = nil
		f.material = c and c.q and c.q.id or nil
		f.mio:SetShown(c ~= nil and c.mio == true)
		f.tacha:Hide()
		f.v:SetTextColor(Z.hex(c and (c.mio and Z.SUAVE or c.orden == 2 and Z.VERDE) or Z.TINTA))
		f.d:SetTextColor(Z.hex(c and c.mio and "17480C" or Z.SUAVE))
		f.v:SetPoint("TOPLEFT", COL[5][1], -8)
		f.v:SetWidth(COL[5][2])
		f.v.ancho = COL[5][2]
		for i, o in ipairs(f.q) do
			o:SetPoint("TOPLEFT", COL[i + 1][1], -8)
			o:SetWidth(COL[i + 1][2])
			o.ancho = COL[i + 1][2]
			o:SetText("")
		end
		-- con una segunda línea, el nombre sube
		local function nombre(ancho, ...)
			local dos = select("#", ...) > 0
			-- con qué se hace lo de arriba va un poco más adentro
			local dentro = t.z and 16 or 0
			ancho = ancho - dentro
			f.icono:SetPoint("TOPLEFT", 6 + dentro, -4)
			f.icono.borde:SetPoint("TOPLEFT", 4 + dentro, -2)
			for _, o in ipairs({ f.n, f.d }) do
				o:SetWidth(ancho)
				o.ancho = ancho
			end
			f.n:SetPoint("TOPLEFT", 40 + dentro, dos and -2 or -8)
			f.d:SetPoint("TOPLEFT", 40 + dentro, -18)
			f.d:SetText("")
			if dos then Z.mejor(f.d, ...) end
		end
		if c and c.q then
			local q, qm = c.q, t.q -- lo que pide la receta, y lo que se muestra: puede ser la mena con que se funde
			f.hechizo, f.id = nil, qm.id
			f.icono:SetTexture(C_Item.GetItemIconByID(qm.id))
			local z = t.z -- con qué se hace lo del renglón de arriba
			local function por(x) return math.ceil(x - 1e-9) + 0 end -- el + 0 le saca el signo al cero
			local pide, falta = por(z and z.pide or c.pide), por(z and z.falta or c.partes and c.resta or c.falta)
			local tiene = m == "subasta" and "-" or z and z.tiene or c.tiene
			local lista_ = falta <= 0
			f.q[1]:SetText(pide)
			f.q[2]:SetText(tiene)
			f.q[3]:SetText(falta)
			f.q[3]:SetTextColor(Z.hex(lista_ and Z.VERDE or c.mio and Z.SUAVE or "8F1A0A"))
			local barras = por(c.resta) .. " × " .. q.nombre
			local fundir = q.fundida
			-- cuánto se ahorra al hacerlas en lugar de comprarlas hechas, con el precio de hoy
			local hechas = c.partes and q.F > 0 and c.resta * q.F - c.cuesta or 0
			local conviene = fundir and "Conviene fundirlas" or "Conviene hacerlas"
			local vende = q.L == "Vendedor NPC" and G.Vende(q.id)
			local d = c.mio and (G.DondeJunto(qm.id) or "Mientras jugás")
			if c.mio and (z or not c.partes) then nombre(COL[1][2], d .. ".", d:gsub("%s*%(nivel.-%)", "") .. ".", d:match(": (.-),") and d:match(": (.-),") .. "." or d:match("^(.-), ") and d:match("^(.-), ") .. "." or nil)
			elseif z then nombre(COL[1][2], z.barras > 0 and "Y usás " .. por(z.barras) .. " × " .. R.pr(z.hecha).nombre .. "." or (fundir and "Para fundir esas " or "Para hacer esas ") .. por(c.resta) .. ".", z.barras > 0 and "Y usás " .. por(z.barras) .. " de lo tuyo." or "Para esas " .. por(c.resta) .. ".")
			elseif c.partes and c.cuesta <= 0 then nombre(COL[1][2], (fundir and "Fundí " or "Hacé ") .. por(c.resta) .. " con lo que tenés.")
			elseif c.partes and hechas > 0.5 then nombre(COL[1][2], conviene .. ": ahorrás " .. redondo(hechas) .. ".", (fundir and "Fundilas" or "Hacelas") .. ": ahorrás " .. redondo(hechas) .. ".", conviene .. ".")
			elseif c.partes then nombre(COL[1][2], fundir and "Las fundís con esto:" or "Las hacés con esto:")
			elseif c.fundis then nombre(COL[1][2], "Otras " .. por(c.fundis) .. " las hacés con lo tuyo.", "Otras " .. por(c.fundis) .. ", con lo tuyo.")
			elseif c.orden == 1 and q.K <= 0 then nombre(COL[1][2], R.dias and "Hoy no está a la venta." or "No tengo su precio.")
			elseif c.orden == 1 and q.L == "Vendedor NPC" then nombre(COL[1][2], vende and "Lo vende " .. vende[1] .. ", " .. vende[2]:gsub("^Ciudad de ", "") .. "." or "Te lo vende un vendedor.", vende and "Se vende en " .. vende[2]:gsub("^Ciudad de ", "") .. "." or "Lo tiene un vendedor.", "Lo tiene un vendedor.")
			else nombre(COL[1][2]) end
			f.n:SetText(qm.nombre)
			Z.calidad(f.n, qm.id)
			f.v:SetText(c.partes and not z and (c.cuesta <= 0 and "Ya tenés" or "") or (lista_ or c.orden == 2) and "Ya tenés" or q.K > 0 and G.Plata(t.cuesta >= 100 and math.floor(t.cuesta + 0.5) or t.cuesta) or "sin precio")
			if c.mio and q.K > 0 and (z or not c.partes) then
				f.tacha:ClearAllPoints()
				f.tacha:SetPoint("TOPRIGHT", f, "TOPLEFT", COL[5][1] + COL[5][2], -16)
				f.tacha:SetWidth(math.max(1, math.min(COL[5][2], f.v:GetStringWidth())))
				f.tacha:Show()
			end
			f.b:SetShown(c.orden == 1 and q.puede ~= nil and not z)
			f.b:refrescar()
			f.notas = { c.para, m ~= "subasta" and R.hay(qm.id) > 0 and "Tenés " .. R.hay(qm.id) .. " en bolsas y banco." or nil }
			local function nota(x) if x then f.notas[#f.notas + 1] = x end end
			nota(seguras and "Alcanza para " .. seguras .. " de unas " .. elegido.n .. ". Después comprás según cómo te vaya.")
			nota(c.mio and "Dónde: " .. d .. ".")
			nota(z and not c.mio and "Es para hacer vos " .. barras .. ".")
			nota(c.partes and not z and hechas > 0.5 and "Compradas hechas saldrían " .. redondo(c.resta * q.F) .. ". Con los materiales de abajo, " .. redondo(c.cuesta) .. ".")
			nota(c.orden == 1 and vende and "Lo vende " .. vende[1] .. ", " .. vende[2] .. ".")
			nota(q.ra > 0 and q.ra < 0.8 * q.K and c.orden == 1 and not c.mio and "Hoy figura a " .. G.Plata(q.ra) .. " cada uno, muy barato: revisá cuántos quedan.")
			nota(c.orden == 1 and q.puede and not c.mio and "Con tu nivel lo podés recolectar. Si lo vas a hacer, marcá la casilla.")
		end
	end
	-- cuánto se gasta y, abajo, lo que te ahorrás o para qué es la lista
	local gasta, abajo, espera = "", "", nil
	if #L2 > 0 or elegido then
		if total >= 100 then total = math.floor(total + 0.5) end
		gasta = total > 0.005 and "Vas a gastar " .. G.Plata(total) .. "." or ahorro > 0 and "No hace falta gastar nada." or (rango or #faltan > 0 or #aprender > 0) and "Sin costo." or #L2 > 0 and "Ya tenés todo." or ""
		-- si antes hay que subir de rango y todavía no te dan el nivel o los puntos, comprar hoy es inmovilizar oro
		local traba
		for _, e in ipairs(pasos) do
			if e.rango and not toda and elegido and e.a <= elegido.a and elegido.a >= e.dato[2] - 75 and (s < e.dato[3] or R.P.nivel < e.dato[4]) then traba = traba or e end
		end
		if traba then
			espera = "Primero necesitás " .. RANGO[traba.rango] .. (R.P.nivel < traba.dato[4] and ", a nivel " .. traba.dato[4] or "") .. "."
			g.altoA:SetText(espera)
			g.altoB:SetText(total > 0.005 and "Después te va a costar " .. G.Plata(total) .. "." or "Ya tenés los materiales: guardalos.")
		else
			-- lo que vuelve al vender lo fabricado, de este paso o de la ruta entera
			local vende, subasta = 0, 0 -- cada parte por su lado: no es lo mismo cobrar seguro que esperar a que se venda
			for _, e in ipairs(C.pasos) do
				if e.r and (toda or e == elegido) then
					if e.r.subasta then subasta = subasta + e.n * e.r.rec else vende = vende + e.n * e.r.rec end
				end
			end
			local re, corto
			if vende > 0.05 and subasta > 0.05 then
				re = "Al vender: unos " .. redondo(vende) .. " del vendedor y " .. redondo(subasta) .. " de la subasta."
				corto = "Al vender recuperás unos " .. redondo(vende + subasta) .. "." -- sin decir que es al vender, parece otra parte del gasto
			elseif subasta > 0.05 then
				re, corto = "En la subasta sacás unos " .. redondo(subasta) .. " por lo que fabricás.", "En la subasta sacás unos " .. redondo(subasta) .. "."
			elseif vende > 0.05 then
				re, corto = "Un vendedor te paga unos " .. redondo(vende) .. " por lo que fabricás.", "Un vendedor te paga unos " .. redondo(vende) .. "."
			end
			if rango and rango.dato[10] / 100 > R.P.dinero then abajo = "Te faltan " .. G.Plata(rango.dato[10] / 100 - R.P.dinero) .. " para subir de rango."
			elseif rango and not toda then abajo = despues and "Después sigue " .. despues.r.es .. "." or ""
			elseif ahorro > 0 then abajo = "Lo que recolectás te ahorra " .. G.Plata(ahorro) .. "."
			elseif seguras then abajo = #faltan > 0 and "Es para " .. seguras .. " de unas " .. elegido.n .. ". El resto, después." or "Alcanza para empezar. El resto, después."
			else abajo = re or "" end
			g.ahorro.otra = abajo == re and corto or nil
		end
	end
	g.pie:SetShown(gasta ~= "" and not espera)
	g.alto:SetShown(espera ~= nil)
	-- el botón va con el cartel que esté a la vista
	g.lista:SetParent(espera and g.alto or g.pie)
	g.lista:ClearAllPoints()
	g.lista:SetPoint("TOPLEFT", H - 168, espera and -18 or -11)
	g.queda:SetText(gasta)
	g.queda:SetPoint("TOPLEFT", 12, abajo == "" and -14 or -7)
	Z.mejor(g.ahorro, abajo, g.ahorro.otra)
	g.ahorro.otra = nil
	g.lista:SetShown(#C.compras > 0)
	local pasar = G.HayParaAuctionator(faltan, aprender)
	g.lista:Poner(pasar and "Pasar a Auctionator" or "Nada para la subasta", (espera or not pasar) and "B9A67C" or nil) -- gris mientras convenga esperar, pero anda igual
	g.lista:EnableMouse(pasar)
	g.nadaC:SetText(#L2 == 0 and (juntando and s < 300 and "No necesitás comprar nada: se sube jugando." .. (n == "Minería" and " Si preferís comprar la mena y fundir, desmarcá \"Extraer el mineral\"." or "") or "No necesitás comprar nada.") or "")
end

local function hacer(p)
	Z.titulo(p, M, "Profesiones")
	p.lista = {}
	for k = 1, 5 do
		local f = renglon(p, 1, M + (k - 1) * 91, 46, 86, 78)
		f.linea:Hide()
		f.borde = Z.marco(f, 0, 0, 86, 78, "FFF3D0", 0)
		f.borde:EnableMouse(false)
		Z.enMarco(f)
		f.icono = Z.medallon(f, 25.5, 2, 35, "Frame") -- el número termina donde empieza el nombre
		f.n = en(f, 4, 45, 11, Z.TINTA, "CENTER", 78)
		f.c = Z.etiqueta(f, 3, 57, 80, 16, 11, nil, "CENTER")
		f.c:EnableMouse(false)
		f:SetScript("OnClick", function(self)
			if self.prof == p.elegida then return end
			p.elegida = self.prof
			for _, g in ipairs(p.partes) do if g.hojas then g.hojas.n = 1 end if g.compras then g.compras.n = 1 end end
			L.Refrescar()
			Z.sonar("hoja")
		end)
		p.lista[k] = f
	end
	local T = {}
	for k, t in ipairs(PARTES) do T[k] = { t, ({ "Quién te enseña el rango siguiente, y qué pide.", "Las recetas que te faltan y cuál conviene ir a buscar.", "Qué fabricar para subir, y qué comprar para hacerlo." })[k], nil, t:sub(4) } end
	p.indice = Z.indice(p, M, 124, H, 28, T, function(k)
		if k == p.parte then return end
		p.parte = k
		L.Refrescar()
	end)
	p.botones = p.indice.b
	p.partes = { hacerRangos(p), hacerFaltan(p), hacerRuta(p) }
	p.nada = en(p, D, 108, 15, Z.SUAVE, "CENTER", H, 3)
	p.libres = en(p, M, 60, 11, Z.SUAVE, "LEFT", H, 6)
	p.pasos = G.Primeros.Hacer(p)
	p.cuales = Z.boton(p, M, 60, 96, 19, "Ver cuáles", nil, function()
		p.elige = true
		L.Refrescar()
	end, 11)
end

-- con pocas profesiones queda lugar en la lista: ahí va lo que todavía puede aprender
local function libres(p)
	local R = G.R
	local S, tiene = {}, 0
	for _, n in ipairs({ "Cocina", "Primeros auxilios", "Pesca" }) do if R and not R.P.prof[n] then S[#S + 1] = n end end
	for n in pairs(R and R.P.prof or {}) do if n ~= "Cocina" and n ~= "Primeros auxilios" and n ~= "Pesca" then tiene = tiene + 1 end end
	local cuantas = R and #R.prof or 0
	local t = ""
	if R and cuantas <= 3 then
		if tiene < 2 then t = tiene == 0 and "Podés aprender dos profesiones principales." or "Podés aprender otra profesión principal." end
		if #S > 0 then t = t .. (t ~= "" and "\n" or "") .. (#S == 1 and S[1] .. " la puede tener cualquiera: no ocupa" or table.concat(S, ", ", 1, #S - 1) .. " y " .. S[#S] .. " las puede tener cualquiera: no ocupan") .. " lugar de las principales." end
	end
	-- al lado de las que ya tenés
	local x = cuantas * 91 + 6
	p.libres:SetWidth(H - x)
	p.libres.ancho = H - x
	p.libres:SetText(t)
	-- el que tiene solo Cocina o Pesca todavía no eligió las suyas: un botón lo lleva a los primeros pasos
	local falta = G.Primeros.Falta(R) and cuantas > 0
	local alto = p.libres:GetStringHeight() + (falta and 25 or 0)
	p.libres:SetPoint("TOPLEFT", M + x, -(83 - alto / 2))
	p.cuales:SetShown(falta)
	p.cuales:ClearAllPoints()
	p.cuales:SetPoint("TOPLEFT", M + x, -(83 + alto / 2 - 19))
end
local REFRESCAR = { refrescarRangos, refrescarFaltan, refrescarRuta }
local function refrescar(p)
	local R = G.R
	p.parte = p.parte or 3
	libres(p)
	if not G.Primeros.Falta(R) then p.elige = nil end
	local pasos = R ~= nil and (#R.profs == 0 or p.elige == true)
	p.indice:SetShown(R ~= nil and not pasos)
	p.pasos:SetShown(pasos)
	if pasos then
		p.libres:SetText("")
		p.cuales:Hide()
		G.Primeros.Refrescar(p.pasos, p)
	end
	if not R or pasos then
		for _, g in ipairs(p.partes) do g:Hide() end
		for _, f in ipairs(p.lista) do f:Hide() end
		p.nada:SetText(R and "" or "Leyendo tus datos...")
		return
	end
	p.nada:SetText("")
	if not p.elegida or not R.P.prof[p.elegida] then p.elegida = R.PRO[1] and R.profs[1] or R.profs[1] end
	for k, f in ipairs(p.lista) do
		local d = R.prof[k]
		f:SetShown(d ~= nil)
		if d then
			f.prof, f.nombre = d.nombre, d.nombre
			f.notas = { d.nivel .. " de " .. d.tope .. " puntos.", d.nombre ~= p.elegida and "Clic para elegirla." or nil }
			f:marcar(d.nombre == p.elegida)
			f.borde:Tenir("FFF3D0", 0, d.nombre == p.elegida and "C8912A" or nil)
			f.icono:Poner("Interface\\Icons\\" .. G.IconoProf[d.nombre], d.nivel / d.tope, d.nivel, d.nombre) -- el tope, al apuntar
			f.n:SetText(d.nombre == "Primeros auxilios" and "P. auxilios" or d.nombre)
			f.c:Poner(d.cartel == "Pasá de rango" and "Nuevo rango" or d.cartel, Z.CARTEL[d.cartel] or "6A6A6A") -- en el recuadro chico tiene que leerse
		end
	end
	for k, g in ipairs(p.partes) do
		g:SetShown(k == p.parte)
	end
	p.indice:Poner(p.parte)
	REFRESCAR[p.parte](p.partes[p.parte], p)
end
L.Pagina("Profesiones", hacer, refrescar)
