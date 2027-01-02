-- Motor del Grimorio: hace todas las cuentas. No toca el juego: recibe datos y devuelve tablas.
-- Es el mismo motor de la planilla. Toda la plata va en monedas de plata (1 cobre = 0,01).
local _, G = ...
local M = {}
G.Motor = M

local COMISION, TRAMOS, INF, IMPOSIBLE, CASTIGO = 0.05, 20, 99999, 1000000, 500
M.COMISION = COMISION
local POCA = 1 -- en platas: ganar menos que esto en la subasta son cobres, y no llena la lista
M.ORDEN_FICHA = { "Primeros auxilios", "Cocina", "Alquimia", "Encantamiento", "Herrería", "Ingeniería", "Peletería", "Sastrería", "Minería", "Herboristería", "Desuello", "Pesca" }
local ORDEN_CATALOGO = { "Alquimia", "Encantamiento", "Herrería", "Ingeniería", "Peletería", "Sastrería", "Cocina", "Primeros auxilios", "Minería" }
M.RECOLECTAR = { ["Herboristería"] = true, ["Desuello"] = true, ["Pesca"] = true }
M.POCA = POCA
-- barra = mena con la que se funde
local LLAVE = { [15869] = true, [15870] = true, [15871] = true, [15872] = true } -- llaves esqueleto: plata, oro, veraplata y arcanita
local MENA = { [2840] = 2770, [3576] = 2771, [2842] = 2775, [3575] = 2772, [3577] = 2776, [3860] = 3858 }

local floor, ceil, max, min, abs, sqrt, log, exp, huge = math.floor, math.ceil, math.max, math.min, math.abs, math.sqrt, math.log, math.exp, math.huge
local function num(v) return type(v) == "number" and v == v and v ~= huge and v ~= -huge end
local function N(v) return num(v) and v or 0 end
local function redondear(x, d)
	local p = 10 ^ (d or 0)
	local y = abs(x) * p
	return (x < 0 and -1 or 1) * floor(y + 0.5 + y * 1e-15) / p
end
local function arriba(x) return ceil(x - 1e-12) end
local function entero(x) return x < 0 and ceil(x) or floor(x) end
local function empieza(s, t) return s:sub(1, #t) == t end
M.redondear = redondear

-- Ordena sin que los empates cambien de lugar.
local function ordenar(t, antes)
	local o = {}
	for i, v in ipairs(t) do o[i] = { v, i } end
	table.sort(o, function(a, b)
		if antes(a[1], b[1]) then return true end
		if antes(b[1], a[1]) then return false end
		return a[2] < b[2]
	end)
	for i, v in ipairs(o) do t[i] = v[1] end
	return t
end
M.ordenar = ordenar

local function claves(t)
	local k = {}
	for i in pairs(t) do k[#k + 1] = i end
	table.sort(k)
	return k
end

-- Inversa de la normal (Acklam, con un paso de Halley).
local function normalInversa(p)
	local a1, a2, a3, a4, a5, a6 = -39.69683028665376, 220.9460984245205, -275.9285104469687, 138.357751867269, -30.66479806614716, 2.506628277459239
	local b1, b2, b3, b4, b5 = -54.47609879822406, 161.5858368580409, -155.6989798598866, 66.80131188771972, -13.28068155288572
	local c1, c2, c3, c4, c5, c6 = -0.007784894002430293, -0.3223964580411365, -2.400758277161838, -2.549732539343734, 4.374664141464968, 2.938163982698783
	local d1, d2, d3, d4 = 0.007784695709041462, 0.3224671290700398, 2.445134137142996, 3.754408661907416
	local x
	if p > 0.97575 then
		local q = sqrt(-2 * log(1 - p))
		x = -(((((c1 * q + c2) * q + c3) * q + c4) * q + c5) * q + c6) / ((((d1 * q + d2) * q + d3) * q + d4) * q + 1)
	else
		local q = p - 0.5
		local r = q * q
		x = (((((a1 * r + a2) * r + a3) * r + a4) * r + a5) * r + a6) * q / (((((b1 * r + b2) * r + b3) * r + b4) * r + b5) * r + 1)
	end
	local t, s = x, x
	for k = 1, 199 do
		if abs(t) <= 1e-17 then break end
		t = t * (-x * x / 2 / k)
		s = s + t / (2 * k + 1)
	end
	local u = (0.5 + s / sqrt(2 * math.pi) - p) * sqrt(2 * math.pi) * exp(x * x / 2)
	return x - u / (1 + x * u / 2)
end

-- Cuántas veces hay que fabricar, en promedio, para ir de a hasta b. Desde y (amarilla) no siempre sube; en z ya no sube.
local function veces(a, b, y, z)
	return max(0, min(b, y) - a) + (z - y) * log((z - max(a, y) + 0.5) / (z - max(b, y) + 0.5))
end
-- Cuántas alcanzan en el al% de los casos.
local function conSuerte(a, b, y, z, al)
	local n1 = max(0, min(b, y) - a)
	if b <= max(a, y) then return n1 end
	local k1, k2, D = z - b + 0.5, z - max(a, y) + 0.5, z - y
	local l, s2, s3 = log(k2 / k1), 1 / k1 - 1 / k2, 0.5 * (1 / (k1 * k1) - 1 / (k2 * k2))
	local V = max(0.000001, D * D * s2 - D * l)
	local K = max(0, 2 * D * D * D * s3 - 3 * D * D * s2 + D * l)
	local T = normalInversa(min(0.999, max(0.5, al)))
	return arriba(redondear(n1 + D * l + T * sqrt(V) + (T * T - 1) / 6 * K / V, 2))
end
-- Con cuántas vas a tener que contar casi seguro: en nueve de cada diez intentos hacen falta estas o más. Cuenta punto por punto.
local function casiSeguras(a, b, y, z)
	local en, n = { [a] = 1 }, 0
	while n < 2000 do
		local otra = {}
		for s, v in pairs(en) do
			local q = s < y and 1 or max(0, (z - s) / max(1, z - y))
			otra[s] = (otra[s] or 0) + v * (1 - q)
			if s + 1 < b then otra[s + 1] = (otra[s + 1] or 0) + v * q end
		end
		local queda = 0
		for _, v in pairs(otra) do queda = queda + v end
		if queda < 0.9 then return max(1, n) end
		en, n = otra, n + 1
	end
	return n
end
M.veces, M.conSuerte, M.casiSeguras = veces, conSuerte, casiSeguras

-- Ruta más barata de una profesión: hasta 8 pasos {a, b, r} (o los que se pidan). r es la receta, o nil si no hay ninguna accesible.
local function rutaMasBarata(recetas, s0, meta, pausa, pasos, peso, verde) -- peso: platas que se le suman a cada vez que hay que fabricar, para preferir las recetas que fallan menos. verde: lo que se le suma a cada punto que se hace con la receta en verde
	local ancho = max(5, ceil((meta - s0) / (TRAMOS - 1) / 5) * 5)
	local T, a, nR = {}, s0, #recetas
	for j = 0, TRAMOS - 1 do
		local b
		if j == 0 then b = min(meta, s0 % 5 == 0 and s0 + ancho or ceil((s0 + 1) / 5) * 5)
		elseif j == TRAMOS - 1 then b = meta
		else b = min(meta, a + ancho) end
		if b <= a then break end
		T[#T + 1] = { a, b }
		a = b
	end
	local function costo(r, ta, tb)
		if not r.use or r.learn > ta or r.z < tb then return IMPOSIBLE end
		local n, f = veces(ta, tb, r.y, r.z), tb > r.y and 0.19 or 0.1
		local c = (r.cd > 0 and n * CASTIGO or 0) + n * (r.u0 + r.cost * f + (peso or 0))
		if r.ds ~= 0 then
			c = c - min(r.ds * (1 + f), r.u0 + r.cost * f - 0.05) * min(n, max(0, r.kO - (ta > s0 and veces(s0, ta, r.y, r.z) or 0)))
		end
		if verde then c = c + verde * max(0, tb - max(ta, (r.y + r.z) / 2)) end
		return c
	end
	-- F: las que sirven para ese tramo. Las demás cuestan IMPOSIBLE y no pueden ganar nunca: no hace falta mirarlas en cada pasada
	local E, F = {}, {}
	for j, t in ipairs(T) do
		local e, f, n = {}, {}, 0
		for i = 1, nR do
			local c = costo(recetas[i], t[1], t[2])
			e[i] = c
			if c < IMPOSIBLE then n = n + 1 f[n] = i end
		end
		E[j], F[j] = e, f
		pausa()
	end
	local function pasada(extra)
		local p = {}
		for j = 1, #T do
			local m, k, e, f = 9.9e8, 0, E[j], F[j]
			for q = 1, #f do
				local i = f[q]
				local x = (e[i] + (extra and extra[i] or 0)) * 1000
				-- lo mismo que redondear(x), sin llamarla: esto se hace miles de veces
				local y = x < 0 and -x or x
				local v = floor(y + 0.5 + y * 1e-15)
				if x < 0 then v = -v end
				if v < m then m, k = v, i end
			end
			p[j] = k
		end
		pausa()
		return p
	end
	local function usos(p)
		local c = {}
		for i = 1, nR do c[i] = 0 end
		for _, k in ipairs(p) do if k > 0 then c[k] = c[k] + 1 end end
		return c
	end
	local function conExtra(f)
		local e = {}
		for i = 1, nR do e[i] = f(recetas[i].fe, i) end
		return pasada(e)
	end
	local c1 = usos(pasada())
	local c2 = usos(conExtra(function(f, i) return f / max(1, c1[i]) end))
	local A = conExtra(function(f, i) return c2[i] > 0 and 0 or f end)
	local c4 = usos(conExtra(function(f) return f end))
	local B = conExtra(function(f, i) return c4[i] > 0 and 0 or f end)
	local function total(p)
		local v, s = {}, 0
		for j, k in ipairs(p) do
			if k > 0 then
				s = s + E[j][k] + (v[k] and 0 or recetas[k].fe)
				v[k] = true
			end
		end
		return s
	end
	local plan, el, visto = total(A) <= total(B) and A or B, {}, {}
	for j, k in ipairs(plan) do -- no volver a una receta anterior si la de ahora todavía sirve
		local p = el[j - 1]
		if j > 1 and k > 0 and p > 0 and k ~= p and visto[k] and E[j][p] <= 10 + E[j][k] then k = p end
		el[j] = k
		visto[k] = true
	end
	local P = {}
	for j, k in ipairs(el) do
		if j > 1 and el[j - 1] == k then P[#P].b = T[j][2]
		elseif #P < (pasos or 8) then P[#P + 1] = { a = T[j][1], b = T[j][2], r = recetas[k] }
		else break end
	end
	return P
end

--[[ b: base (G.Base). x: lo que se leyó del juego:
  P = { dinero, nivel, zona, horda, sabe = {[rid]}, prof = {[nombre] = {nivel, tope}}, fama = {[facción] = 0 a 8},
        items = { {id, q, atado, nombre, npc, visto, clase, misionHecha, esMision} } }
  escaneo(id) = precio, típico (en cobre) o nil; hayEscaneo; region = {[id] = {precio, tasa, por día}}; nunca = {[id]}
  ajustes; monedas(plata) = texto; pausa() se llama seguido para repartir el trabajo ]]
function M.Calcular(b, x)
	local P, aj, pausa, monedas = x.P, x.ajustes, x.pausa or function() end, x.monedas
	local region, nunca, items = x.region or {}, x.nunca or {}, P.items
	local profs, PRO = {}, {}
	-- depósito de la subasta: el real si el juego ya lo dijo; si no, el 60% de lo que paga un NPC (la duración más larga)
	local real = x.deposito or {}
	local function deposito(i, npc) return real[i] or 0.6 * npc end
	for _, p in ipairs(M.ORDEN_FICHA) do if P.prof[p] and #profs < 5 then profs[#profs + 1] = p end end
	for _, p in ipairs(ORDEN_CATALOGO) do if P.prof[p] then PRO[#PRO + 1] = p end end
	local function hab(p) return P.prof[p] and P.prof[p][1] or 0 end
	local conMineria = P.prof["Minería"] ~= nil
	local function fama(f) return f and (P.fama[f] or 0) >= 6 and 0.9 or 1 end
	-- Las piezas con sufijo ("del Oso") comparten número: cada variante se cuenta por separado.
	local tengo, tengoVar, sueltas = {}, {}, {}
	local function clave(o) return o.var and o.id .. ":" .. o.var or o.id end
	for _, o in ipairs(items) do
		tengo[o.id] = (tengo[o.id] or 0) + o.q
		if o.sePone and not o.atado then sueltas[o.id] = (sueltas[o.id] or 0) + o.q end -- de una pieza de equipo se vende solo la que no está ligada
		if o.var and not o.atado then tengoVar[clave(o)] = (tengoVar[clave(o)] or 0) + o.q end
	end
	local function hay(i) return tengo[i] or 0 end
	local function comoBarra(h)
		local m = {}
		if not conMineria then return m end
		for k, v in pairs(MENA) do m[k] = h(v) end
		m[2841] = 2 * min(h(2770) + h(2840), h(2771) + h(3576))
		return m
	end
	local barra = comoBarra(hay)
	-- Saca n de lo que va quedando (queda) y dice cuántas salieron, y cuántas de esas hay que fundirlas. La misma mena no alcanza para dos barras.
	local function cubrir(queda, i, n)
		local function saca(k, c)
			if queda[k] == nil then queda[k] = hay(k) end
			local u = min(queda[k], c)
			queda[k] = queda[k] - u
			return u
		end
		local hechas = saca(i, n)
		local falta, fundidas = n - hechas, 0
		if falta > 1e-9 and conMineria then
			if MENA[i] then fundidas = saca(MENA[i], falta)
			elseif i == 2841 then
				saca(2840, 0) saca(2770, 0) saca(3576, 0) saca(2771, 0)
				fundidas = min(falta, 2 * min(queda[2840] + queda[2770], queda[3576] + queda[2771]))
				saca(2770, fundidas / 2 - saca(2840, fundidas / 2))
				saca(2771, fundidas / 2 - saca(3576, fundidas / 2))
			end
		end
		return hechas + fundidas, fundidas
	end

	-- ---- recetas del personaje, y objetos que intervienen
	local C, deProf, porId, hechoCon, usa = {}, {}, {}, {}, {}
	for _, p in ipairs(PRO) do
		local L = {}
		deProf[p] = L
		for _, o in ipairs(b.rec) do
			if o.p == p then
				local r = setmetatable({ fila = #C + 2 }, { __index = o })
				C[#C + 1], L[#L + 1] = r, r
				porId[r.rid] = r
				if r.hace > 0 and not hechoCon[r.id] then hechoCon[r.id] = r end
				for _, m in ipairs(r.mats) do
					usa[m[1]] = usa[m[1]] or {}
					table.insert(usa[m[1]], r)
				end
			end
		end
		pausa()
	end
	local ids, filaP = {}, {}
	local function sumar(i)
		if i and i > 0 and not filaP[i] then
			ids[#ids + 1] = i
			filaP[i] = #ids
		end
	end
	for _, i in ipairs(b.fijos) do sumar(i) end
	for _, r in ipairs(C) do for _, m in ipairs(r.mats) do sumar(m[1]) end end
	for _, r in ipairs(C) do sumar(r.id) end
	for _, o in ipairs(items) do if not o.atado then sumar(o.id) end end
	if P.prof["Herboristería"] then -- las plantas que ya podés cortar llevan precio aunque ninguna receta tuya las use
		local plantas = {}
		for i, f in pairs(x.fuentes or {}) do if f.j and f.j[1] == "Herboristería" and hab("Herboristería") >= f.j[2] then plantas[#plantas + 1] = i end end
		table.sort(plantas)
		for _, i in ipairs(plantas) do sumar(i) end
	end
	local delTexto, hechos = {}, claves(hechoCon)
	for _, o in ipairs(items) do delTexto[o.id] = o end
	-- todo lo que sale, directa o indirectamente, de un material
	local function usosDe(i)
		local t, cola, k = { [i] = true }, { i }, 1
		while cola[k] do
			for _, r in ipairs(usa[cola[k]] or {}) do
				if hechoCon[r.id] == r and not t[r.id] then
					t[r.id] = true
					cola[#cola + 1] = r.id
				end
			end
			k = k + 1
		end
		return cola
	end

	-- ---- viajes
	local vj = b.viajes
	local nodos, zona = vj.nodos, (aj.salgo or "") == "" and P.zona or aj.salgo
	if not vj.zonas[zona] then zona = P.zona end -- lo elegido puede ser de otro personaje, de la otra facción
	local aca = vj.zonas[zona] or 0
	local function tarifa(a, z)
		if a and a > 0 and a == z then return 0, 0 end
		local m = a and z and a > 0 and z > 0 and vj.M and vj.M[a][z] -- de la Horda no tengo los precios de vuelo
		if m then return m[1] / 100, m[2] end
	end
	local function factor(n) return n and n > 0 and fama(nodos[n][3]) or 1 end
	local function viaje(z)
		local ic, ib = tarifa(aca, z)
		local vc, vb = tarifa(z, aca)
		if not (ic and vc) then return { total = -1, barco = 0, ida = -1, vuelta = -1 } end
		return { total = ic * factor(aca) + vc * factor(z) * (aj.vuelta and 1 or 0), barco = ib, ida = ic + 1000 * ib, vuelta = vc + 1000 * vb }
	end
	-- el más cercano de una lista: primero los de tu zona; después, por distancia. Del otro lado del mar o en una zona que te queda grande, al final.
	local VEN = x.vendedores or { n = {}, v = {}, i = {}, z = {} }
	local yo, bando = P.mundo or VEN.z[P.zona], P.horda and "H" or "A"
	local function lejania(v)
		local z = VEN.z[v[2]]
		local d = v[6] and { v[6], v[7], v[8] } or z
		if v[2] == P.zona then return -1e6 + (P.lugar and v[3] and sqrt((v[3] - P.lugar[1]) ^ 2 + (v[4] - P.lugar[2]) ^ 2) or 0)
		elseif yo and d then return sqrt((d[2] - yo[2]) ^ 2 + (d[3] - yo[3]) ^ 2) + (d[1] ~= yo[1] and 1e5 or 0) + (z and z[4] > P.nivel + 3 and 3e4 or 0) end
		-- no sé dónde estás o dónde queda: el vuelo más barato
		local t = vj.zonas[v[2]] and viaje(vj.zonas[v[2]]).total or -1
		return 1e6 + (t < 0 and 1e6 or t)
	end
	local function cercano(viejos, nuevos)
		local m, mk, n, visto = nil, nil, 0, {}
		local function probar(v)
			if visto[v[1] .. v[2]] or x.ajena and x.ajena(v[2]) then return end
			visto[v[1] .. v[2]] = true
			n = n + 1
			local c = lejania(v) + n / 1000
			if not mk or c < mk then m, mk = v, c end
		end
		for k in (nuevos or ""):gmatch("%d+") do
			local v = VEN.n[tonumber(k)]
			if v and v[5]:find(bando, 1, true) then probar(v) end
		end
		for _, v in ipairs(viejos or {}) do probar(v) end
		return m, m ~= nil and m[2] == P.zona, n
	end
	local cerca = {}
	local function vendedor(i)
		if not cerca[i] then cerca[i] = { cercano(x.fuentes and x.fuentes[i] and x.fuentes[i].v, VEN.v[i]) } end
		return cerca[i][1], cerca[i][2], cerca[i][3]
	end
	-- lo que te descuenta por reputación
	local function rebaja(i)
		local v = aj.jugador and vendedor(i)
		return v and x.famaDe and fama(x.famaDe[v[2]]) or 1
	end

	-- ---- precios
	local sinEscaneo = aj.jugador and not x.hayEscaneo
	local Q = {}
	for k, id in ipairs(ids) do
		local o, v, g = b.obj[id] or {}, delTexto[id] or {}, region[id]
		local sF, sG, firme, ayer = x.escaneo(id)
		if not sF and aj.jugador and x.entero then sF, sG = 0, o.md or 0 end -- hiciste un escaneo entero y no apareció: hoy no lo vende nadie
		local q = { id = id, fila = 9 + k }
		q.nombre = v.nombre and v.nombre ~= "" and not v.atado and v.nombre or o.n or v.nombre or tostring(id)
		if x.nombre and q.nombre:find("^%d+$") then q.nombre = x.nombre(id) or "Objeto " .. id end
		local menos = rebaja(id)
		q.vb = (o.v or 0) / 100 * menos
		q.vp = (v.npc or 0) > 0 and v.npc or (o.s or 0) / 100
		q.F = sF and sF / 100 or o.m and o.m / 100 or v.visto or 0
		q.G = sF and sG / 100 or o.md and o.md / 100 or v.visto or 0
		q.otros = g and N(g[1]) / 100 or 0 -- lo que se paga en los demás reinos, siempre
		q.cobra = x.cobra and x.cobra[id] and math.abs(x.cobra[id]) / 100 * menos or q.vb > 0 and q.vb or nil -- lo que cobra un vendedor
		q.ext = g and N(g[1]) / 100 or redondear((o.up or 0) * 100, 2)
		q.firme, q.ayer = firme, ayer and ayer / 100
		if firme then q.ext = 0 end -- en su subasta ese precio se sostiene hace días y con muchos a la venta: vale más que lo de otros reinos
		q.sr = g and N(g[2]) or 0
		if g then q.J = N(g[3]) elseif (o.ur or 0) > 0 then q.J = o.ur end -- sin J: no hay dato
		-- lo que ya vendiste vos pesa más que lo que pasa en otros reinos, y cada venta lo hace pesar más
		local mias = x.mias and x.mias(id)
		if mias then
			q.mias, q.srGral = mias, q.sr
			local peso = q.sr > 0 and 5 or 0
			q.sr = max(0.01, (q.sr * peso + mias.n) / (peso + mias.n + mias.vencidas))
			if mias.n >= 3 and mias.n >= mias.vencidas then q.J = max(q.J or 0, 10) end
		end
		q.H = q.F == 0 and 0 or q.G == 0 and q.F or min(q.F, q.G)
		q.I = q.F == 0 and "Sin oferta" or q.ext > 0 and q.H > q.ext * aj.tope and "Inflado" or (q.F > 1.5 * q.G or q.cobra and q.F > 1.5 * q.cobra) and "Hoy caro" or q.F < 0.8 * q.G and "Hoy barato" or "Normal"
		q.infla = q.I == "Inflado"
		if sinEscaneo and q.F > 0 then q.I = "Normal" end -- con un precio de referencia no se puede decir cómo está hoy
		q.sinref = q.I == "Normal" and sF and sF == sG and q.ext == 0 and not firme and not ayer or nil -- lo vi un solo día y no hay dato de otros reinos: no hay con qué compararlo
		q.merma = q.sr > 0 and min(2, (1 - q.sr) / q.sr) or 1
		q.pc = q.ext > 0 and min(q.H, q.ext * aj.tope) or q.H
		-- lo que un vendedor da sin límite no vale más que lo que él cobra, aunque en la subasta pidan más
		if aj.jugador and q.vb > 0 then q.pc = min(q.pc, q.vb) end
		q.techo = aj.jugador and q.vb > 0 and min(q.H, q.vb) or q.H
		q.pv = aj.prudente and q.pc or q.techo -- con qué precio se cuenta lo que vendés: un precio inflado no es ganancia
		-- lo que de verdad te pagan corrige el precio: hasta la mitad de la diferencia con tus tres últimas ventas, para arriba o para abajo, y nunca menos que un vendedor
		if aj.corrige ~= false and mias and mias.media and q.pv > 0 then
			local fin = max(q.vp, (q.pv + mias.media) / 2)
			if math.abs(fin - q.pv) >= max(0.01, 0.02 * q.pv) then q.antes, q.pv, q.pc, q.techo = q.pv, fin, fin, fin end
		end
		q.ne = max(q.vp, q.pv == 0 and 0 or q.pv * (1 - COMISION) - deposito(id, q.vp) * q.merma)
		q.tn = hay(id) + (barra[id] or 0)
		Q[k] = q
		if k % 40 == 0 then pausa() end
	end
	local function pr(i) return Q[filaP[i]] end
	local function noCero(v) return v ~= 0 and v or INF end
	-- la forma más barata de conseguirlo: subasta, NPC o hacerlo
	local function costear(q)
		if q.K then return q end
		q.K, q.ra = 0, 0
		local a = q.F == 0 and INF or q.F < 0.8 * q.G and q.G or q.F
		-- un vendedor que suele tener pocas no sirve para comprar de a muchas: cuenta solo si no hay otra forma
		local pocas = x.cobra and (x.cobra[q.id] or 0) < 0
		local v, r, s, sR = pocas and INF or noCero(q.vb), hechoCon[q.id], INF, INF
		if r then
			q.fundida = r.p == "Minería"
			local mm = {}
			for k, m in ipairs(r.mats) do mm[k] = { costear(pr(m[1])), m[2] } end
			if P.sabe[r.rid] then
				s, sR = 0, 0
				for _, m in ipairs(mm) do
					s = s + m[2] * noCero(m[1].K)
					sR = sR + m[2] * noCero(m[1].ra)
				end
				s, sR = s / r.qty, sR / r.qty
			end
			for k = 1, min(2, #mm) do
				q["c" .. k] = mm[k][1].L == "Fundila vos" and mm[k][1].c1 or mm[k][1].nombre
				q["i" .. k] = mm[k][1].L == "Fundila vos" and mm[k][1].i1 or mm[k][1].id
				q["r" .. k] = mm[k][2] / r.qty
				q["b" .. k] = mm[k][1].id -- lo que pide la receta, si se funde con lo de arriba
			end
		end
		if pocas and min(a, s) >= 50000 then v = noCero(q.vb) end
		local k, kR = min(a, v, s), min(noCero(q.F), v, sR)
		q.K = k >= 50000 and 0 or k
		q.ra = kR >= 50000 and 0 or kR
		q.L = q.K == 0 and "Sin oferta" or q.K == v and "Vendedor NPC" or q.K == a and "Comprá en subasta" or r and r.p == "Minería" and "Fundila vos" or "Fabricala vos"
		q.cp = q.L == "Comprá en subasta" and max(q.K, min(q.G, 1.5 * q.K)) or q.K
		return q
	end
	for _, q in ipairs(Q) do costear(q) end
	pausa()
	for k, q in ipairs(Q) do
		local alt = MENA[q.id] and pr(MENA[q.id]).ne or q.id == 2841 and (pr(2770).ne + pr(2771).ne) / 2 or 0
		q.op = (barra[q.id] or 0) > 0 and max(q.ne, alt) or q.ne
		local normal = aj.jugador and q.ayer and min(q.G, q.ayer) or q.G
		local ps = q.ext > 0 and min(normal, q.ext * aj.tope) or normal
		q.mx = q.G == 0 and 0 or (ps * (1 - COMISION) - 0.6 * q.vp * q.merma) / 1.25
		q.gn = q.mx * 1.25 - q.F
		local g = q.gn * min(100, 0.05 * N(q.J))
		q.of = q.F > 0 and (x.fresco or not aj.jugador) and q.F <= 0.75 * normal and q.F <= q.mx and q.sr >= 0.3 and q.vb == 0 and not (q.cobra and q.cobra < q.G) and not (aj.jugador and q.otros > 0 and q.F > 1.2 * q.otros) and N(q.J) >= 30 and g >= 10 and g + q.fila / 1000000 or 0
		-- una oferta que deja monedas no se destaca. Cuánto es poco depende de tu oro: entre 1 y 5 platas por unidad, y entre 10 y 100 en total.
		q.poco = q.of > 0 and (q.gn < max(1, min(5, 0.003 * P.dinero)) or g < max(10, min(100, 0.05 * P.dinero))) and q.gn or 0
		if q.poco > 0 then q.of = 0 end
		-- cuántas comprar: lo que se vende en un día, sin poner en una sola oferta más de la quinta parte de tu oro
		q.hasta = q.of > 0 and q.mx > 0 and min(max(1, min(100, floor(0.05 * N(q.J)))), floor(0.2 * P.dinero / q.mx)) or 0
		-- ¿sirve para subir alguna profesión?
		local util = {}
		for _, i in ipairs(usosDe(q.id)) do
			for _, r in ipairs(usa[i] or {}) do
				if r.src ~= "D" and not hechoCon[r.id] and not util[r.p] then
					local s = hab(r.p)
					if s >= max(0, r.learn - 25) and s < entero(r.z - 0.25 * (r.z - r.y)) then util[r.p] = true end
				end
			end
		end
		q.ut = ""
		for _, p in ipairs(PRO) do if util[p] then q.ut = p break end end
		if k % 40 == 0 then pausa() end
	end

	local function enSubasta(i, d)
		if x.hayEscaneo then return (x.escaneo(i) or 0) / 100 end
		return (d or 0) / 100
	end
	-- quién vende la receta: todos los vendedores que se conocen en WoW Forever; si no hay ninguno, la lista vieja
	local function venden(r)
		local L = {}
		for k in (aj.jugador and VEN.r and VEN.r[r.rid] or ""):gmatch("%d+") do
			local n = VEN.n[tonumber(k)]
			if n[5]:find(bando, 1, true) and not (x.ajena and x.ajena(n[2])) then
				L[#L + 1] = { nodo = vj.zonas[n[2]] or 0, fac = x.famaDe and x.famaDe[n[2]] or nil, quien = n[1], lugar = string.format("%s (%.1f, %.1f)", (n[2]:gsub("^Ciudad de ", "")), n[3], n[4]), zona = n[2], lejos = lejania(n) }
			end
		end
		return #L > 0 and L or vj.V[r.rid]
	end
	local V, grupos = {}, {}
	for _, r in ipairs(C) do
		local cand = r.src == "V" and venden(r)
		if cand then
			local v = { r = r, sabida = P.sabe[r.rid] or false, hab = hab(r.p), bolsas = 0, sub = enSubasta(r.scroll, vj.sc[r.scroll]) }
			for _, o in ipairs(items) do if o.id == r.scroll then v.bolsas = v.bolsas + 1 end end
			for _, c in ipairs(cand) do -- si la venden varios, el que sale menos contando el viaje
				local t, npc = viaje(c.nodo), r.fee / 100 * fama(c.fac)
				if c.zona and c.zona == P.zona then t = { total = 0, barco = 0, ida = 0, vuelta = 0 } end
				local k = t.total < 0 and 1e6 + npc or npc + t.total
				if aj.jugador and t.barco > 0 then k = k + 1e5 end -- cruzar el mar para ahorrar unas platas no conviene: solo si de este lado no la vende nadie
				-- a igual gasto, el que queda más cerca
				if not v.k or k < v.k - 0.01 or k < v.k + 0.01 and (c.lejos or 0) < (v.c.lejos or 0) then v.k, v.c, v.npc, v.t = k, c, npc, t end
			end
			v.total = v.npc + max(0, v.t.total)
			v.falta = not v.sabida and v.bolsas == 0 and r.learn <= v.hab + 30 and v.sub > v.npc and 1 or 0
			v.ahorro = v.falta * (v.sub - v.npc)
			v.lugar = v.c.quien .. ", " .. v.c.lugar
			r.viaje = v
			V[#V + 1] = v
			grupos[v.c.quien] = grupos[v.c.quien] or { faltan = 0, ahorro = 0 }
			local g = grupos[v.c.quien]
			g.faltan, g.ahorro = g.faltan + v.falta, g.ahorro + v.ahorro
		end
	end
	for _, v in ipairs(V) do
		local g, t = grupos[v.c.quien], v.t.total
		v.otras = g.faltan - v.falta
		v.grupo = v.falta > 0 and g.ahorro or max(0, v.sub - v.npc)
		if v.sabida then v.modo = ""
		elseif v.bolsas > 0 then v.modo = "Ya la tenés"
		elseif t < 0 and not vj.M then v.modo = v.sub == 0 and "Viajá" or v.sub > v.npc + aj.viaje + 10 and "Viajá" or "Subasta"
		elseif t < 0 then v.modo = v.sub > 0 and "Subasta" or "NPC"
		elseif v.c.nodo == aca or v.c.zona == P.zona then v.modo = v.sub > 0 and v.sub <= v.npc and "Subasta" or "NPC acá"
		elseif v.sub == 0 then v.modo = "Viajá"
		else v.modo = v.sub > v.npc and v.grupo > t + aj.viaje and "Viajá" or "Subasta" end
		v.cuesta = (v.sabida or v.bolsas > 0) and 0 or v.modo == "Subasta" and v.sub or v.npc + max(0, t) / (v.falta > 0 and 1 + v.otras or 1)
		v.donde = v.modo == "Subasta" and "compralo en la subasta" or v.lugar
	end
	pausa()

	-- ---- catálogo
	for k, r in ipairs(C) do
		local s, mm, q = hab(r.p), {}, r.id > 0 and pr(r.id) or nil
		for j, m in ipairs(r.mats) do mm[j] = { pr(m[1]), m[2] } end
		local function S(f)
			local t = 0
			for _, m in ipairs(mm) do t = t + f(m[2], m[1]) end
			return t
		end
		r.sabida, r.s, r.M, r.q = P.sabe[r.rid] or false, s, mm, q
		r.color = s < r.learn and "Más adelante" or s < r.y and "Naranja" or s < floor((r.y + r.z) / 2) and "Amarilla" or s < r.z and "Verde" or "Gris"
		r.chance = s >= r.z and 0 or s < r.y and 1 or (r.z - s) / (r.z - r.y)
		local maestro = aj.jugador and r.src == "T" and VEN.i[r.rid] and cercano(nil, VEN.i[r.rid])
		if maestro then
			r.fac = x.famaDe and x.famaDe[maestro[2]] or nil
			r.maestro = string.format("%s, %s (%.1f, %.1f)", maestro[1], (maestro[2]:gsub("^Ciudad de ", "")), maestro[3], maestro[4])
		end
		r.texto = r.viaje and r.viaje.donde or r.maestro or r.txt
		if aj.jugador and r.texto then r.texto = r.texto:gsub("^Instructor de (.-) %(no tengo cuál%)", "Preguntale a tu instructor de %1") end
		r.precio = r.viaje and r.viaje.cuesta or r.fee / 100 * fama(r.fac)
		local falta = false
		for _, m in ipairs(mm) do if m[1].K == 0 then falta = true end end
		r.cost = falta and 0 or S(function(n, p) return n * p.K end)
		r.sale, r.npc = q and r.qty * q.pc or 0, q and r.qty * q.vp or 0
		r.rot, r.sig, r.sr = q and q.J, q and (q.infla and "Inflado" or q.I) or "Sin oferta", q and q.sr or 0
		r.net = r.sale * (1 - COMISION) - 0.6 * r.npc * (r.sr > 0 and min(2, (1 - r.sr) / r.sr) or 1)
		local function si(f) return r.cost ~= 0 and S(f) or 0 end
		local function parte(n, p) return min(1, p.tn / (n * 12)) end
		r.use = r.cost > 0 and (r.sabida or r.src ~= "D")
		r.rec = r.eq > 0 and r.npc or N(r.rot) >= 200 and r.sr >= 0.2 and max(r.npc, 0.8 * r.net) or r.npc
		r.subasta = r.rec > r.npc -- de dónde sale lo que se recupera: la subasta o un vendedor
		r.cr = si(function(n, p) return n * (p.K + parte(n, p) * (min(p.op, p.K) - p.K)) end)
		r.cu = si(function(n, p) return n * (p.K + parte(n, p) * (0.5 * min(p.op, p.K) - p.K)) end)
		r.ca = si(function(n, p) return n * p.K * (1 - parte(n, p)) end)
		r.ch = si(function(n, p) return n * noCero(p.ra) end)
		r.u0 = max(0.05, r.cost - r.rec + aj.tiempo)
		r.unit = max(0.05, r.cu - r.rec + aj.tiempo)
		local function ahorro(n, p) return p.tn > 0 and n * (p.K - 0.5 * min(p.op, p.K)) or 0 end
		r.ds = S(ahorro)
		r.kO = r.ds ~= 0 and S(function(n, p) return ahorro(n, p) * min(99, p.tn / n) end) / r.ds or 0
		r.fe = r.sabida and 0 or r.precio
		r.nx = (not r.use or r.learn > s or r.chance == 0) and 9e9 or (r.unit + r.ca * (r.chance < 1 and 0.19 or 0.1) + (r.cd > 0 and CASTIGO or 0)) / r.chance + (r.sabida and 0 or r.precio) / 20
		r.pp = r.chance > 0 and max(0, r.cr - r.rec) / r.chance or nil
		if k % 20 == 0 then pausa() end
	end

	-- ---- la ruta que se muestra. Pasado el tope de hoy, sigue rango por rango.
	-- Cómo se consigue cada material según el modo: "mio" (lo tuyo primero) o "subasta" (todo comprado, lo tuyo no se toca).
	-- Los precios son siempre los de verdad: que algo lo recolectes vos no cambia la ruta, solo lo que gastás.
	local function puedeJuntar(i)
		local f = x.fuentes and x.fuentes[i]
		if not f then return end
		if f.j and f.j[2] > 0 and P.prof[f.j[1]] and hab(f.j[1]) >= f.j[2] then return f.j[1] end
		for _, d in ipairs(f.d or {}) do if d[2] <= P.nivel + 2 and d[5] >= 10 and not (x.ajena and x.ajena(d[1])) then return "monstruos" end end
	end
	local function mirada(p, op)
		local W = {}
		local function de(i)
			if W[i] then return W[i] end
			local w = setmetatable({ id = i, de = pr(i) }, { __index = pr(i) })
			W[i] = w
			if op.modo == "subasta" then w.tn = 0 end
			w.puede = puedeJuntar(i)
			local r = hechoCon[i]
			if not w.puede and r and P.sabe[r.rid] then -- una barra: no se recolecta, pero sí la mena con que la fundís
				local como, mats = nil, {}
				for k, m in ipairs(r.mats) do
					local c = puedeJuntar(m[1])
					if not c then como = nil break end
					como, mats[k] = c, { m[1], m[2] / r.qty }
				end
				if como then w.puede, w.junta, w.juntaDe = como, mats, r end
			end
			return w
		end
		local L = {}
		for k, r in ipairs(deProf[p]) do
			local v = setmetatable({ de = r, M = {} }, { __index = r })
			local c, falta, ds, ko = 0, false, 0, 0
			for j, m in ipairs(r.mats) do
				local w = de(m[1])
				v.M[j] = { w, m[2] }
				if w.K == 0 then falta = true end
				c = c + m[2] * w.K
				if w.tn > 0 and w.K > 0.02 then
					local a = m[2] * (w.K - 0.5 * min(w.op, w.K))
					ds, ko = ds + a, ko + a * min(99, w.tn / m[2])
				end
			end
			v.cost = falta and 0 or c
			v.use = v.cost > 0 and (r.sabida or r.src ~= "D")
			v.u0 = max(0.05, (falta and 0 or c) - r.rec + aj.tiempo)
			v.ds, v.kO = ds, ds ~= 0 and ko / ds or 0
			L[k] = v
		end
		return L
	end

	local caminoSolo
	-- un 15% de la ruta. Si casi se paga sola, el 15% de casi nada no alcanza para elegir: ahí cuenta por lo menos un cuarto de los materiales
	local function quince(m) return 0.15 * max(m.limpio, 0.25 * m.total) end
	-- y cuando son monedas, tampoco: hasta 1 de oro, si no pasa del 10% de lo que tenés
	local function margen(m) return max(quince(m), min(100, 0.1 * P.dinero)) end
	-- "gastar": la ruta más barata. "igual", la de fábrica: la que menos puntos hace con recetas en verde, sin salir mucho más que la barata.
	-- una receta que se deja y más adelante vuelve ("A, B y otra vez A"): junta todo lo de A, o sigue con una sola, si no sale mucho más
	local function sinVolver(p, meta, pasos, op, m, techo)
		local function probar(T)
			local o = {}
			for k, v in pairs(op) do o[k] = v end
			o.fijo = T
			return caminoSolo(p, meta, pasos, o)
		end
		for _ = 1, 6 do
			local T, mejor = {}, nil
			for _, e in ipairs(m.pasos) do
				local u = T[#T]
				if u and u.r == e.r then u[2] = e.b else T[#T + 1] = { e.a, e.b, e.r and e.r.rid, r = e.r } end
			end
			for j = 3, #T do
				local i = nil
				for k = j - 2, 1, -1 do if T[j].r and T[k].r == T[j].r then i = k break end end
				if i then
					-- { la receta que queda, desde qué paso, hasta cuál }: todo con A, o que alguna de las vecinas ocupe el lugar de una de las dos partes
					local ops = { { i, i, j }, { i + 1, i, j - 1 }, { j - 1, i + 1, j }, { i + 1, i, i + 1 }, { j - 1, j - 1, j } }
					if i > 1 then ops[6] = { i - 1, i - 1, i } end
					if j < #T then ops[#ops + 1] = { j + 1, j, j + 1 } end
					for _, w in ipairs(ops) do
						local r, a, b = T[w[1]].r, T[w[2]][1], T[w[3]][2]
						if r and r.learn <= a and r.z >= b then
							local N = {}
							for k, t in ipairs(T) do
								if k == w[2] then N[#N + 1] = { a, b, r.rid }
								elseif k < w[2] or k > w[3] then N[#N + 1] = t end
							end
							local c = probar(N)
							if c.limpio <= techo + 0.005 and c.huecos <= m.huecos and c.verdes <= m.verdes + 5 and (not mejor or c.limpio < mejor.limpio) then mejor = c end
						end
					end
				end
			end
			if not mejor then break end
			mejor.sinOtra = m.sinOtra
			m = mejor
		end
		return m
	end
	local function camino(p, meta, pasos, op)
		local pocas = op and not op.fijo and op.pocas
		if op and not op.fijo and op.pocas == nil then pocas = x.pocas and x.pocas[p] or "igual" end
		local m, c = caminoSolo(p, meta, pasos, op)
		if not op or op.fijo or not pocas then return m end
		-- la barata de verdad: para elegir cuento un margen por la mala suerte, y a veces otra ruta termina saliendo menos
		if m.verdes > 0 then
			for _, v in ipairs({ 5000, 100, 10 }) do
				c = caminoSolo(p, meta, pasos, op, nil, v)
				if c.limpio < m.limpio - 0.005 and c.huecos <= m.huecos then m = c end
			end
		end
		if pocas == "gastar" then return sinVolver(p, meta, pasos, op, m, m.limpio + 0.05 * max(m.limpio, 0.25 * m.total)) end
		local estricta
		local techo = m.limpio + margen(m)
		if m.verdes <= 0 then return sinVolver(p, meta, pasos, op, m, techo) end
		for _, v in ipairs({ 5000, 300, 100, 30, 10, 3 }) do
			c = caminoSolo(p, meta, pasos, op, nil, v)
			estricta = estricta or c
			if c.limpio <= techo + 0.005 and c.huecos <= m.huecos and (c.verdes < m.verdes or c.verdes == m.verdes and c.limpio < m.limpio) then m = c end
			if m.verdes <= estricta.verdes then break end
		end
		m.sinOtra = m.verdes <= estricta.verdes -- lo que queda en verde es porque no hay otra receta
		return sinVolver(p, meta, pasos, op, m, techo)
	end
	function caminoSolo(p, meta, pasos, op, peso, verde)
		local s0, cap, L, T = hab(p), P.prof[p][2], op and mirada(p, op) or deProf[p], {}
		local desde, hasta = s0, min(meta, max(cap, s0))
		if op and op.fijo then -- el plan que elegiste seguir, desde donde vas
			local por = {}
			for _, r in ipairs(L) do por[r.rid] = r end
			for _, e in ipairs(op.fijo) do if e[2] > s0 and e[1] < meta then T[#T + 1] = { a = max(e[1], s0), b = min(e[2], meta), r = por[e[3]] } end end
			desde, hasta = meta, meta
		end
		while true do
			for _, t in ipairs(hasta > desde and rutaMasBarata(L, desde, hasta, op and op.pausa or function() end, pasos, peso, verde) or {}) do
				local u = T[#T]
				if u and u.r == t.r and u.b == t.a then u.b = t.b else T[#T + 1] = t end
			end
			if hasta >= meta then break end
			desde, hasta = hasta, min(meta, (floor(hasta / 75 + 0.5) + 1) * 75)
		end
		if op then -- el cambio de rango va en su lugar: el paso que lo cruza se parte en dos
			for k = floor(cap / 75 + 0.5) + 1, 4 do
				local rg = b.rangos[p] and b.rangos[p][k]
				if rg and rg[3] > s0 and rg[2] - 75 < meta then
					for j, e in ipairs(T) do
						if e.a < rg[3] and e.b > rg[3] then
							table.insert(T, j + 1, { a = rg[3], b = e.b, r = e.r, sigue = true })
							e.b = rg[3]
							break
						end
					end
				end
			end
		end
		local out = { desde = s0, meta = meta, pasos = T, compras = {}, veces = 0, huecos = 0, verdes = 0 }
		local limpio, llega, ya, pedidos, faltan, orden, quedaA, quedaB = 0, s0, {}, {}, {}, {}, {}, {}
		for k, e in ipairs(T) do
			local r = e.r
			e.n = r and arriba(redondear(veces(e.a, e.b, r.y, r.z), 2)) or 0
			out.veces, out.huecos = out.veces + e.n, out.huecos + (r and 0 or e.b - e.a)
			e.verde = r and max(0, e.b - max(e.a, (r.y + r.z) / 2)) or 0 -- puntos que se hacen con la receta en verde
			out.verdes = out.verdes + e.verde
			e.suerte = r and e.b > r.y + 1 or false -- en parte del paso la receta no siempre da el punto
			e.max = r and conSuerte(e.a, e.b, r.y, r.z, 0.99) or 0
			e.compra = not r and 0 or aj.alcance <= 0.5 and e.n or max(e.n, conSuerte(e.a, e.b, r.y, r.z, aj.alcance))
			e.pone, e.gasto, e.propio, e.compras = 0, 0, 0, {}
			for _, z in ipairs(r and r.M or {}) do
				local q, i, qa, qb = z[1], z[1].id, e.compra * z[2], e.n * z[2]
				if not pedidos[i] then orden[#orden + 1] = q end
				local tuyo, funde = 0, 0
				if q.tn > 0 then tuyo, funde = cubrir(quedaA, i, qa) end
				local fa, fb = max(0, qa - tuyo), q.tn > 0 and max(0, qb - (cubrir(quedaB, i, qb))) or qb
				e.pone, e.gasto, e.propio = e.pone + fa * q.K, e.gasto + fb * q.K, e.propio + (qb - fb) * min(q.K, q.op)
				e.compras[#e.compras + 1] = { q = q, pide = qa, falta = fa, cuesta = fa * q.K, tiene = qa - fa, funde = funde }
				pedidos[i], faltan[i] = (pedidos[i] or 0) + qa, (faltan[i] or 0) + fa
			end
			local inst = r and not ya[r] and r.fe or 0
			local puede = 0.5 * P.dinero - max(0, limpio) - inst
			if r then e.vuelve, ya[r] = ya[r] and T[k - 1].r ~= r or nil, true end
			if r and llega >= e.a and puede > 0 then llega = e.gasto <= puede and e.b or e.a + floor((e.b - e.a) * puede / e.gasto) end
			limpio = limpio + inst + (r and e.gasto - e.n * r.rec or 0)
			e.inst = inst
			out.recetas = (out.recetas or 0) + inst
		end
		out.limpio, out.llega = limpio, llega
		out.total = out.recetas or 0
		for _, q in ipairs(orden) do
			local c = { q = q, pide = pedidos[q.id], falta = faltan[q.id] }
			c.cuesta = c.falta * q.K
			out.total = out.total + c.cuesta
			out.compras[#out.compras + 1] = c
		end
		if op and op.modo ~= "mio" then return out end
		-- ¿conviene vender lo tuyo y hacer otra cosa? Mira el primer paso que usa algo tuyo
		for _, e in ipairs(T) do
			if e.propio > 0 then
				local con, o, m = e.gasto + e.propio - e.n * e.r.rec + e.r.fe, nil, 9e9
				for _, r in ipairs(L) do
					if r.use and r.ch > 0 and r.ch <= 90000 and r ~= e.r and r.learn <= e.a + 2 and r.z >= e.b then
						local v = veces(e.a, e.b, r.y, r.z) * (r.ch - r.rec) + r.fe
						if v < m then m, o = v, r end
					end
				end
				if o and m <= 8e9 then
					local z = o.M[1]
					for _, w in ipairs(o.M) do if w[2] * w[1].ra > z[2] * z[1].ra then z = w end end
					local q, lleva = z[1], arriba(redondear(veces(e.a, e.b, o.y, o.z), 2)) * z[2]
					local gana, cuantos = con - m - min(q.tn, lleva) * max(0, min(q.op, q.K) - q.ra), max(1, lleva - q.tn)
					out.aviso = { r = o, gana = gana, cuantos = cuantos, hasta = q.ra + max(0, gana - aj.avisar) / cuantos, nombre = q.ra < q.F and q.c1 or q.nombre, activo = gana >= aj.avisar }
				end
				break
			end
		end
		return out
	end

	-- ---- lo que piden las rutas completas de todas las profesiones
	local pide, directo = {}, {}
	for _, p in ipairs(PRO) do
		local s0, tope, T = hab(p), P.prof[p][2], nil
		if aj.jugador then -- la misma ruta que se ve en Profesiones, con lo que hayas elegido ahí: así nunca te digo de vender lo que después hay que comprar
			local meta, modo, fijo = tope, "mio", nil
			if x.objetivo then meta, modo, fijo = x.objetivo(p, s0, tope) end
			T = s0 < 300 and camino(p, meta, 40, { modo = modo, fuente = x.fuente, fijo = fijo, pausa = pausa }).pasos or {}
			pausa()
		else T = rutaMasBarata(deProf[p], s0, tope, pausa) end
		for _, t in ipairs(T) do
			local r = t.r
			if r then
				local n, lista = aj.jugador and (t.compra or t.n) or conSuerte(t.a, t.b, r.y, r.z, 0.99), --[[ lo mismo que dice la ruta: ni más ni menos ]] r.sabida and r.learn <= hab(p) and (r.de or r) or nil
				for _, m in ipairs(r.mats) do if hay(m[1]) < m[2] then lista = nil end end
				(r.de or r).enRuta = true
				for _, m in ipairs(r.mats) do
					pide[#pide + 1] = { i = m[1], n = n * m[2], p = p, lista = lista, r = r.de or r, a = t.a, b = t.b }
					directo[m[1]] = (directo[m[1]] or 0) + n * m[2]
				end
			end
		end
	end
	local nivel, cad = {}, {}
	local function bajar(i, d)
		nivel[i] = max(nivel[i] or 0, d)
		if hechoCon[i] then for _, m in ipairs(hechoCon[i].mats) do bajar(m[1], d + 1) end end
	end
	for _, i in ipairs(hechos) do bajar(i, 0) end
	pausa()
	-- materiales que se hacen con otros: de lo final a lo crudo
	local orden = claves(nivel)
	table.sort(orden, function(a, z)
		if nivel[a] ~= nivel[z] then return nivel[a] < nivel[z] end
		return a < z
	end)
	for _, i in ipairs(orden) do
		local padres, total = {}, directo[i] or 0
		for _, k in ipairs(hechos) do
			for _, m in ipairs(hechoCon[k].mats) do
				if m[1] == i then
					padres[#padres + 1] = { c = cad[k], r = hechoCon[k] }
					total = total + cad[k].falta * m[2] / hechoCon[k].qty
					break
				end
			end
		end
		local c = { total = arriba(total), para = {} }
		cad[i] = c
		c.falta = max(0, c.total - hay(i))
		for _, p in ipairs(PRO) do
			local t = 0
			for _, d in ipairs(pide) do if d.i == i and d.p == p then t = t + d.n end end
			for _, d in ipairs(padres) do if d.c.falta > 0 then t = t + d.c.para[p] end end
			c.para[p] = t
		end
		for _, d in ipairs(padres) do
			if d.c.falta > 0 and P.sabe[d.r.rid] then
				local todo = true
				for _, m in ipairs(d.r.mats) do if hay(m[1]) < m[2] then todo = false end end
				if todo then c.fila = d.r end
			end
		end
	end
	pausa()
	local function quien(i)
		local t = {}
		for _, p in ipairs(PRO) do
			local si = cad[i] and cad[i].para[p] > 0
			if not cad[i] then for _, d in ipairs(pide) do if d.i == i and d.p == p and d.n > 0 then si = true end end end
			if si then t[#t + 1] = p end
		end
		return table.concat(t, " y ")
	end

	-- ---- ¿para qué te sirve hoy? El motivo es siempre una receta concreta: la de tu ruta, o una que ya sabés y te sube igual de barato.
	local motivo = {}
	if aj.jugador then
		local function anotar(i, d, n)
			if motivo[i] and motivo[i].a <= d.a then return end
			motivo[i] = { r = d.r, p = d.p, a = d.a, b = d.b, con = n }
			local h = hechoCon[i]
			if h then for _, m in ipairs(h.mats) do if m[1] ~= i then anotar(m[1], d, true) end end end
		end
		local conRuta = {}
		for _, d in ipairs(pide) do
			anotar(d.i, d)
			conRuta[d.p] = true -- ya hay una ruta para esa profesión: lo que no entra en ella no se guarda "por las dudas", o el libro diría dos cosas
		end
		local barato = {}
		for _, p in ipairs(PRO) do
			local m
			for _, r in ipairs(deProf[p]) do if r.nx < 8e9 and (not m or r.nx < m.nx) then m = r end end
			barato[p] = m and m.pp
		end
		for _, q in ipairs(Q) do
			local i, mejor = q.id, nil
			if q.tn > 0 and not (cad[i] and cad[i].total > 0) and not directo[i] then
				for _, r in ipairs(usa[i] or {}) do
					local n = 0
					for _, m in ipairs(r.mats) do if m[1] == i then n = m[2] end end
					local s = r.s
					if barato[r.p] and not conRuta[r.p] and r.sabida and s >= r.learn and r.chance >= 0.5 --[[ en verde, no ]] and r.cost > 0 and hay(i) >= n and s < P.prof[r.p][2] then
						local c = 0
						for _, m in ipairs(r.M) do c = c + m[2] * (m[1].tn >= m[2] and min(m[1].op, m[1].K) or m[1].K) end
						c = max(0, c - r.rec) / r.chance
						if c <= barato[r.p] + 0.5 and (not mejor or c < mejor.c) then
							mejor = { c = c, r = r, p = r.p, a = s, b = r.z, n1 = n, n = n * min(floor(hay(i) / n), max(1, arriba(veces(s, max(s, r.z - 1), r.y, r.z)))) }
						end
					end
				end
				motivo[i] = mejor
			end
			q.uso = q.ut -- alguna receta la pide, aunque no sea la que conviene
			q.ut = motivo[i] and motivo[i].p or ""
		end
	end

	-- ---- objetos de bolsas y banco
	local vistos, libre = {}, {}
	for _, o in ipairs(items) do
		local ck = clave(o)
		o.primero = not o.atado and not vistos[ck]
		vistos[ck] = vistos[ck] or o.primero
		o.libre, o.tot = 0, 0
		if o.primero then
			local i = o.id
			local q, g = pr(i), region[i]
			o.tot, o.pq = o.var and tengoVar[ck] or sueltas[i] or hay(i), q
			o.precio = q and q.pv or o.visto or 0
			o.exacto = q and q.F or 0
			o.antes = not o.var and q and q.antes or nil
			o.sinTope = q and q.techo or o.visto or 0
			if o.var then -- la variante tiene su propio precio, el que muestra Auctionator para ese enlace
				local pf, pt, firme = x.escaneo(ck)
				pf, pt = (pf or 0) / 100, (pt or pf or 0) / 100
				local e = region[i] and N(region[i][1]) / 100 or 0
				o.exacto, o.precio, o.sinTope = pf, min(pf, pt), min(pf, pt)
				if e > 0 and not firme then o.precio = min(o.precio, e * aj.tope) end
				o.normal = e > 0 and not firme and min(pt, e * aj.tope) or pt
			end
			o.rot = q and q.J
			o.sr, o.ext = q and q.mias and q.sr or g and N(g[2]) or 0, g and not (q and q.firme) and N(g[1]) / 100 or 0
			o.nec = cad[i] and cad[i].total or directo[i] or 0
			if aj.jugador then
				o.mot = motivo[i]
				if o.nec == 0 and o.mot then o.nec = o.mot.n or 0 end
				o.plan = min(o.tot, o.nec)
			else o.plan = q and q.ut ~= "" and o.tot or min(o.tot, o.nec) end
			-- lo que pide una misión tuya no se vende; lo caro solo se guarda si la misión ya la tenés
			local m = x.mision and x.mision(i)
			if m and o.tot > o.plan then
				local n = min(o.tot - o.plan, m.n)
				if m.activa or n * max(o.npc, o.precio * (1 - COMISION)) < aj.avisar then o.mision, o.guarda = m, n else o.ojo = m end
			end
			o.libre = o.tot - o.plan - (o.guarda or 0)
			o.para = o.plan <= 0 and "" or o.nec > 0 and quien(i) ~= "" and quien(i) or q and q.ut or ""
			if o.plan > 0 then
				local l = cad[i] and cad[i].fila
				for _, d in ipairs(pide) do if d.i == i and d.lista and (not l or d.lista.fila > l.fila) then l = d.lista end end
				if not l and o.mot and o.mot.n then
					l = o.mot.r
					for _, m in ipairs(l.mats) do if hay(m[1]) < m[2] then l = nil break end end
				end
				o.hac = l
			end
			for _, r in ipairs(C) do if r.scroll == i then o.rec = r break end end
			o.real = o.sinTope == 0 and 0 or o.sinTope * (1 - COMISION) - deposito(o.id, o.npc) * (o.sr > 0 and min(2, (1 - o.sr) / o.sr) or 1)
			o.neto = o.precio == 0 and 0 or o.precio * (1 - COMISION) - deposito(o.id, o.npc) * (o.sr > 0 and min(2, (1 - o.sr) / o.sr) or 1)
		end
		libre[o.id] = (libre[o.id] or 0) + o.libre
	end
	pausa()
	local libreBarra = comoBarra(function(i) return libre[i] or 0 end)
	for _, q in ipairs(Q) do q.own = (libre[q.id] or 0) + (libreBarra[q.id] or 0) end

	-- ---- ¿da oro fabricarla?
	for k, r in ipairs(C) do
		local NP, RO = r.npc, N(r.rot)
		local sinOro = r.cost == 0 or max(r.sale, NP) == 0
		r.co, r.ko = 0, #r.M > 0 and huge or 0
		for _, m in ipairs(r.M) do
			if r.cost ~= 0 then r.co = r.co + m[2] * (m[1].own >= m[2] and min(m[1].op, m[1].ra) or m[1].ra) end
			r.ko = min(r.ko, floor(m[1].own / m[2]))
		end
		r.gb = sinOro and 0 or max(r.net, NP) - r.ch -- lo que se compra para hoy se paga al precio de hoy
		r.go = sinOro and 0 or max(r.net, NP) - r.co
		local mg = aj.margen * ((r.sr >= 0.2 or NP >= r.net) and 1 or 2)
		local GG, CC = r.ko > 0 and r.go or r.gb, r.ko > 0 and r.co or r.ch
		if r.cost == 0 then r.ver = "Falta un precio"
		elseif max(r.sale, NP) == 0 then r.ver = "Nadie la vende"
		elseif GG <= 0 then r.ver = r.q and r.qty * r.q.H * (1 - COMISION) - r.ch > 0 and "Precio inflado" or "No da oro"
		elseif GG < mg * CC then r.ver = "Gana muy poco"
		elseif NP >= r.net then r.ver = "Al vendedor"
		elseif not r.rot then r.ver = "Sin dato de venta"
		elseif RO < 1 or (r.sr > 0 and r.sr < 0.1) then r.ver = "Se vende poco"
		else r.ver = "Fabricar" end
		-- hasta 1 de cada 10 que se venden por día en una casa de subastas (es lo que cuenta TSM), menos las que ya tenés para vender
		local ya = libre[r.id] or 0
		r.cap = r.cd > 0 and 1 or NP >= r.net and 100 or r.rot and max(ya > 0 and 0 or 1, min(100, floor((0.1 * RO - ya) / max(1, r.qty)))) or 0
		local da = r.ver == "Fabricar" or r.ver == "Al vendedor"
		r.nA = da and min(r.cap, r.ko) or 0
		r.comprar = da and r.gb > 0 and r.gb >= mg * r.ch and r.cap or 0 -- cuántas, como mucho, comprando los materiales
		r.nB = max(0, r.comprar - r.nA)
		r.tot = r.nA * r.go + r.nB * r.gb
		r.score = r.sabida and r.tot > 0 and r.tot >= aj.minima and r.tot * (NP >= r.net and 1 or r.sr > 0 and min(1, 2 * r.sr) or 0.5) + r.fila / 1000000 or -1
		if k % 40 == 0 then pausa() end
	end
	local proximo = {}
	for _, p in ipairs(PRO) do
		local L = {}
		for i, r in ipairs(deProf[p]) do L[i] = r end
		ordenar(L, function(a, z) return a.nx < z.nx end)
		local m = L[1] and L[1].nx or 9e9
		local tope = min(L[3] and L[3].nx or 9e9, 3 * m)
		if m < 1e9 then proximo[p] = L[1] end
		for _, r in ipairs(L) do
			r.tag = r.score > 0 and (r.chance > 0 and "Oro y subir" or "Hacer oro") or r.nx < 8e9 and r.nx <= tope and N(r.pp) <= max(5, 0.025 * P.dinero) and "Subir" or "Nada hoy"
		end
	end
	local mejores, bronce = {}, porId[2659]
	for _, r in ipairs(C) do if r.score > 0 then mejores[#mejores + 1] = r end end
	ordenar(mejores, function(a, z) return a.score > z.score end)
	pausa()

	-- ---- qué hacer con cada objeto
	-- "lo pide Venda de lana, de 80 a 115"
	local function receta(m)
		local t = m.con and "se usa para " or "lo pide "
		return t .. m.r.es .. (m.n and "" or ", de " .. m.a .. " a " .. m.b) .. (m.r.sabida and "" or m.r.learn > m.r.s and " (la aprendés en " .. m.r.learn .. ")" or " (te falta aprenderla)")
	end
	-- Todo consejo de venta dice a quién, y si el monto es por unidad. d.vende es lo mismo que elige el cartel.
	local function aQuien(d) return d.vende == "Subasta" and "en la subasta" or d.NP > 0 and "a un vendedor" or "en la subasta" end
	local function cuanto(d, n)
		local v = d.vende ~= "Subasta" and d.NP > 0 and d.NP or d.NT
		return (d.vende == "Subasta" and "unos " or "") .. monedas(v) .. (n > 1 and " por unidad" or "")
	end
	local function porque(o, d)
		local h, FR, NT, NP = o.hac, d.FR, d.NT, d.NP
		local fun = h and empieza(h.es, "Fundir")
		if o.misionHecha and not aj.jugador then return "Ya hiciste esa misión: no lo necesitás." end
		if o.act == "Guardar" then
			return d.no and "Lo marcaste para no vender." or o.esMision and "Es para una misión." or o.clase == "H" and "Es una herramienta." or d.r and not (aj.jugador and d.r.s >= d.r.learn) and (aj.jugador and "Vas a poder aprenderla pronto: pide " .. d.r.p .. " " .. d.r.learn .. " y tenés " .. d.r.s .. "." .. (o.tot > 1 and d.mejor > 0 and " Guardá una y vendé las demás " .. aQuien(d) .. "." or "") or "Receta para más adelante.") or o.clase == "C" and d.flojo or o.unico and (x.entero and "Hoy nadie lo vende en la subasta, y puede valer. Guardalo y volvé a mirar otro día." or "No tengo su precio de subasta. Guardalo hasta hacer un escaneo.") .. " Dárselo a un vendedor no tiene vuelta atrás." or aj.jugador and x.entero and ((o.sinTope or 0) > 0 and "En la subasta no vale casi nada. Conservalo" or "No se puede vender. Conservalo") .. " si es de una misión o si lo usás." or "No tengo su precio."
		end
		if h and FR <= 0 and o.act == "Fabricar" and aj.jugador and o.mot and o.mot.p ~= h.p then
			return (fun and "Fundí " .. o.plan .. " en una forja" or "Hacé " .. h.es) .. ". Es para subir " .. o.mot.p .. ": " .. receta(o.mot) .. "." .. (o.guarda and " Pero guardá " .. o.guarda .. ": " .. o.mision.corto .. "." or "")
		end
		if h and FR <= 0 and o.act == "Fabricar" then return (fun and "Fundí " .. o.plan .. " en una forja" or "Hacé " .. (aj.jugador and o.mot and o.mot.n and floor(o.plan / o.mot.n1) .. " de " or "") .. h.es) .. ": sirve para subir " .. (aj.jugador and h.p or o.para) .. "." .. (o.guarda and " Pero guardá " .. o.guarda .. ": " .. o.mision.corto .. "." or "") end
		local tambien = o.guarda and " Además, " .. o.mision.corto .. "." or ""
		if o.act == "Para profesiones" then
			local caro = o.tot * NT >= aj.avisar and o.pq and (o.pq.I == "Hoy caro" or o.pq.I == "Inflado")
			if o.mot then return (o.mot.a > o.mot.r.s + 25 and "Guardalo para más adelante, para subir " or "Guardalo para subir ") .. o.mot.p .. ": " .. receta(o.mot) .. "." .. (caro and " Hoy está caro: en la subasta sacás unos " .. monedas(NT) .. (o.tot > 1 and " por unidad." or ".") or "") .. tambien end
			return "Guardalo: sirve para subir " .. o.para .. "." .. (caro and " Hoy está caro: en la subasta sacás unos " .. monedas(NT) .. (o.tot > 1 and " por unidad." or ".") or "")
		end
		if o.act == "Esperar" then
			o.act = "Guardar"
			return o.mision.texto
		end
		local antes = o.guarda and "Guardá " .. o.guarda .. ": " .. o.mision.corto .. ". " .. (o.act == "Usar" and "" or "El resto: ") or ""
		if o.plan > 0 and not (o.guarda and FR <= 0) then
			local resto = o.act == "Fabricar" and ". Con el resto, " or (o.act == "Subasta" or o.act == "Al vendedor") and " y vendé el resto " .. aQuien(d) .. ". " or ". El resto: "
			antes = not h and o.mot and "Guardá " .. o.plan .. " para subir " .. o.mot.p .. (o.act == "Fabricar" and ". Con el resto, " or ": " .. receta(o.mot) .. ". " .. (resto:find("^ y ") and "El resto, vendelo " .. aQuien(d) .. ". " or "El resto: ")) or (h and (fun and "Fundí " .. o.plan .. " para " or aj.jugador and "Guardá " .. o.plan .. " (lo próximo: " .. h.es .. ") para " or "Usá " .. o.plan .. " en " .. h.es .. ", para ") .. o.para or "Guardá " .. o.plan .. " para " .. o.para)
				.. resto
		end
		local function caso()
			local r, x5 = d.r, floor(0.05 * d.RT)
			if o.act == "Aprender" then return "Ya podés aprenderla (" .. r.p .. " " .. r.learn .. ")." .. (aj.jugador and o.tot > 1 and " Con una alcanza" .. (d.mejor > 0 and ": vendé las demás " .. aQuien(d) or "") .. "." or "") end
			if o.act == "Fabricar" then 
				local que = empieza(d.crf.es, "Fundir ") and "fundí " .. d.crf.es:sub(8) or "hacé " .. d.crf.es
				return (o.plan > 0 and que or que:sub(1, 1):upper() .. que:sub(2)) .. ": ganás " .. monedas(d.crf.go) .. " más " .. (aj.jugador and o.plan > 0 and "que al vender." or aj.jugador and "que vendiendo los materiales, cada vez." or "cada vez.")
			end
			if o.act == "Al vendedor" and d.flojo then return d.flojo end
			local uso = o.act == "Usar" and aj.jugador and x.paraque and x.paraque(o.id)
			local sobra = not (LLAVE[o.id] and o.tot <= 2) and o.tot * d.mejor >= 10 and " Lo que te sobre, " .. aQuien(d) .. ": " .. cuanto(d, o.tot) .. "." or ""
			if uso then return uso .. sobra end
			if o.act == "Usar" then return sobra ~= "" and "Usalo cuando te haga falta." .. sobra or NP > 0 and "Usalo, o vendelo a un vendedor si te sobra." or "Usalo cuando te haga falta." end
			if o.act == "Al vendedor" then
				if aj.jugador then
					if o.sinTope == 0 then return x.entero and "Hoy nadie lo vende en la subasta." or "No tengo su precio de subasta." end
					if o.real <= NP then return o.exacto * (1 - COMISION) > NP * 1.1 and (sinEscaneo and "El precio de referencia es " or "Hoy piden ") .. monedas(o.exacto) .. (o.tot > 1 and " por unidad" or "") .. ", pero lo normal es menos: a ese precio, el vendedor paga igual o más." or "El vendedor paga igual o más." end
					return "Mejor a un vendedor: en la subasta ganarías " .. (FR * (o.real - NP) < POCA and "solo " or "") .. monedas(FR * (o.real - NP)) .. " más" .. (FR > 1 and " en total" or "") .. (FR * (o.real - NP) < POCA and "." or ", pero casi no se vende.")
				end
				return (NP >= NT or o.precio == 0) and "El vendedor paga igual o más." or FR * (NT - NP) < 3 and "En la subasta ganarías casi lo mismo." or "Casi no se vende en la subasta."
			end
			if o.act == "No vale la pena" then return FR * NT < 5 and "En la subasta no llega a " .. monedas(5) .. " en total, y el vendedor no lo compra." or "Casi no se vende y el vendedor no lo compra." end
			if r and r.s >= r.learn and not r.sabida then return "Conviene venderla " .. aQuien(d) .. " antes que aprenderla." end
			if o.solo then return "Hoy no hay ninguno a la venta, y lo normal es " .. monedas(o.solo) .. ": publicá uno en la subasta." end
			if o.ext > 0 and not sinEscaneo and (aj.jugador and o.exacto or o.precio) > 2 * o.ext * aj.tope then return aj.jugador and "Mucho más caro que en las demás subastas (" .. monedas(o.ext) .. " por unidad): vendé pronto en la tuya." or "Tu subasta pide mucho más que otros reinos (" .. monedas(o.ext) .. "): vendé pronto." end
			local mias = o.pq and o.pq.mias
			if mias and mias.n > 0 then
				local t = "Ya vendiste " .. mias.u .. (mias.horas and ", en " .. x.tiempo(mias.horas) or "") .. ". "
				if mias.vencidas > mias.n then return t .. "Pero volvió " .. mias.vencidas .. " veces: publicá una." end
				if mias.n >= 3 or d.SR >= 0.5 then return t .. (mias.horas and mias.horas > 30 and "Se vende, aunque tarda." or "Se vende bien.") end
				antes = antes .. t
			elseif mias and mias.vencidas > 0 then antes = antes .. "Ya volvió " .. (mias.vencidas == 1 and "una vez" or mias.vencidas .. " veces") .. " sin venderse. " end
			if d.SR == 0 and d.RT == 0 then return "Sin datos de venta: publicá de a pocas." end
			-- la misma regla que el cartel: así el texto y el cartel nunca dicen cosas distintas
			local n = x.salida and x.salida(d.SR, d.RT, mias) or d.SR >= 0.5 and d.RT >= 100 and 3 or (d.SR >= 0.2 or (d.SR == 0 and d.RT >= 10)) and 2 or 1
			if n == 3 then return "Se vende con frecuencia." end
			if n == 2 then return max(1, x5) >= FR and "Se vende, pero puede tardar." or (aj.jugador and x5 <= 1 and "Publicá una sola por vez." or "Publicá " .. max(1, min(20, x5)) .. ".") end
			if aj.jugador and NP <= 0 and (d.RT or 0) < 1 then return "Casi no se vende, pero el vendedor no lo compra: probá publicando una." end
			return aj.jugador and o.real < 2 * NP and "Se vende poco, pero rinde bastante más que con un vendedor: probá con una." or "Se vende poco, pero rinde mucho más que con un vendedor: publicá una."
		end
		if o.ojo then antes = antes .. "Atención: " .. o.ojo.corto .. ". Pero hoy se paga mucho: conviene venderlo " .. aQuien(d) .. " y volver a comprarlo si hace falta. " end
		if o.clase == "C" and not d.flojo and o.act == "Subasta" and not o.aparto then antes = antes .. "Hoy conviene venderlo en la subasta antes que usarlo. " end
		if o.aparto then antes = antes .. "Guardá " .. o.aparto .. " para abrir cerraduras. El resto: " end
		if d.flojo and o.act == "Subasta" then antes = antes .. d.flojo .. " " end
		local function juntar(t) return antes .. t end -- caso() todavía puede sumar algo adelante
		local cola = o.plan == 0 and (o.act == "Subasta" or o.act == "Al vendedor") and o.pq and (o.pq.uso or "") ~= "" and " Para subir " .. o.pq.uso .. " hay opciones mejores." or ""
		if o.misionHecha and o.act == "Al vendedor" then return juntar(caso()) .. " Según el juego, ya hiciste esa misión." .. cola end
		return (o.misionHecha and "Según el juego, ya hiciste esa misión, pero a otro jugador le sirve. " or "") .. juntar(caso()) .. cola
	end
	-- El precio más bajo al que conviene publicar cada uno. Nunca menos de lo que deja un vendedor, contando la comisión y lo que se pierde en depósitos.
	-- Tampoco menos de tres cuartos de lo normal: a ese precio este mismo libro lo llama oferta, y se lo lleva alguien para revenderlo.
	-- Si hoy ya está más barato que eso, manda el precio de hoy. Va en monedas de plata, para arriba y al cobre.
	local function piso(o)
		local q = o.pq
		local vendedorDeja = (o.npc + deposito(o.id, o.npc) * (o.sr > 0 and min(2, (1 - o.sr) / o.sr) or 1)) / (1 - COMISION)
		local normal = o.solo or o.normal or q and min(q.G, (q.ayer or 0) > 0 and q.ayer or huge, q.ext > 0 and q.ext * aj.tope or huge, q.vb > 0 and q.vb or huge) or o.precio
		local barato = 0.75 * normal
		if o.exacto > 0 then barato = min(barato, o.exacto) end
		return math.ceil(max(vendedorDeja, barato) * 100 - 1e-6) / 100, vendedorDeja > barato
	end
	for k, o in ipairs(items) do
		o.act, o.why, o.val, o.sort = "", "", 0, -1
		if o.primero then
			local NT, NP, FR, SR, RT, r = o.neto, o.npc, o.libre, o.sr, N(o.rot), o.rec
			local mejor, i, crf = max(NT, NP), o.id, nil
			if (i == 2770 or i == 2771 or i == 3576 or i == 2840) and bronce and bronce.score > 0 then crf = bronce
			else for j = 1, min(30, #mejores) do local m = mejores[j].mats[1] if m and m[1] == i then crf = mejores[j] break end end end
			if crf and aj.jugador then
				local n = 0
				for _, m in ipairs(crf.mats) do if m[1] == i then n = m[2] end end
				if n == 0 or crf.nA < 1 or min(crf.nA, floor(FR / n)) * crf.go < aj.minima then crf = nil end
			end
			local seguido, mucho = RT >= 10 and (SR == 0 or SR >= 0.2), NT >= 5 * NP and FR * NT >= 50
			local vender
			-- hoy no hay ninguno a la venta: si se sabe cuánto suele valer, conviene ser el único que lo ofrece
			local solo = aj.jugador and x.entero and o.sinTope == 0 and FR > 0 and o.pq and (o.pq.G > 0 and o.pq.G or o.ext) or 0
			if solo < max(5, 3 * NP) then solo = 0 end
			-- El tope a los precios inflados sirve para no contar de más, no para malvender: contra el vendedor se compara el precio de verdad.
			-- Ir hasta la subasta no cuenta en contra: alcanza con que se venda y deje algo más que un vendedor. o.real ya viene sin la comisión ni el depósito.
			local extra = FR * (o.real - NP)
			local conviene = aj.jugador and extra >= POCA and (seguido or RT >= 1 and FR > 0 and (o.real >= 2 * NP or extra / FR >= 20) or FR > 0 and extra / FR >= 100 and o.real >= 2 * NP)
			if solo > 0 then vender, o.real, o.solo = "Subasta", solo * (1 - COMISION), solo
			elseif mejor <= 0 then vender = "Guardar"
			elseif conviene or aj.jugador and NP <= 0 and FR * o.real >= 5 then vender = "Subasta"
			elseif aj.jugador and o.sinTope == 0 and FR > 0 and NP > 0 and (o.calidad or 0) > 0 and (o.calidad >= (o.sePone and x.entero and 3 or 2) or #usosDe(o.id) > 0) then vender, o.unico = "Guardar", true -- es raro y hoy no hay ninguno: dárselo a un vendedor no tiene vuelta atrás
			elseif NP > 0 and (aj.jugador or FR * (NT - NP) < 3 or not (seguido or mucho)) then vender = "Al vendedor"
			elseif FR * NT < 5 then vender = "No vale la pena"
			else vender = (seguido or mucho) and "Subasta" or "No vale la pena" end
			local no = nunca[i]
			local flojo, espera
			if x.consumo then flojo, espera = x.consumo(i) end
			if no or o.clase == "H" or (o.esMision and not o.misionHecha) then o.act = "Guardar"
			elseif r then
				if r.sabida then o.act = vender
				elseif r.s >= r.learn then o.act = (mejor < (aj.jugador and r.s >= r.z and 3 or 20) or (r.ver == "Fabricar" or r.ver == "Al vendedor") and (not aj.jugador or mejor <= 5 * r.tot) or r.tag == "Subir" and (not aj.jugador or mejor < 50)) and "Aprender" or vender
				else o.act = r.learn - r.s <= 50 and "Guardar" or vender end
			elseif o.plan > 0 and FR <= 0 then o.act = o.hac and "Fabricar" or "Para profesiones"
			elseif o.guarda and FR <= 0 then o.act = o.plan > 0 and (o.hac and "Fabricar" or "Para profesiones") or "Esperar"
			elseif o.clase == "C" and not flojo and not (aj.jugador and vender == "Subasta" and o.real >= min(500, max(20, 0.03 * P.dinero))) then o.act = "Usar"
			elseif o.clase == "C" and espera and FR * mejor < aj.avisar then o.act = "Guardar"
			else o.act = crf and "Fabricar" or vender end
			-- las llaves esqueleto se gastan al usarlas: dos alcanzan, el resto se vende
			if LLAVE[i] and o.act == "Usar" and FR > 2 and (vender == "Subasta" or vender == "Al vendedor") then
				o.act, FR, o.aparto = vender, FR - 2, 2
				o.libre = FR
			end
			local enc = (o.act == "Al vendedor" or o.act == "No vale la pena") and not no and x.encargo and x.encargo(o.id)
			if enc then o.act, o.aparto = "Guardar", nil end
			o.crf = o.act == "Fabricar" and crf or nil
			o.why = porque(o, { NT = NT, NP = NP, FR = FR, SR = SR, RT = RT, r = r, mejor = mejor, crf = crf, no = no, flojo = flojo, vende = vender })
			if enc then o.why = enc end
			o.why = o.why:gsub("(El resto: )(%u)", function(a, b) return a .. b:lower() end)
			o.val = (o.act == "Subasta" or o.act == "Al vendedor" or o.act == "Fabricar" or o.act == "No vale la pena") and FR * (aj.jugador and (o.act == "Al vendedor" or o.act == "No vale la pena") and NP or mejor) or 0 -- lo que va al vendedor vale lo que paga él, no lo que piden en la subasta
			if o.solo and o.act == "Subasta" then o.val = o.real + (FR - 1) * max(NP, 0) end
			if aj.jugador and o.act == "Subasta" and not o.solo and RT < 1 and FR > 1 then o.val = NT + (FR - 1) * max(NP, 0) end -- casi no se vende: cuento una, y las demás a lo que paga un vendedor
			if o.antes and o.act == "Subasta" and not o.solo and o.val > 0 then o.masAntes = 1 + (RT < 1 and 1 or FR) * (o.antes - o.precio) * (1 - COMISION) / o.val end -- cuántas veces lo de ahora decía antes de corregirlo. Es una proporción porque después lo que se guarda o se usa achica el total
			if o.act == "Subasta" then o.piso, o.pisoVendedor = piso(o) end
			o.sort = o.val + (o.act == "Aprender" and 1000000 or 0) + (1000 - (k + 1)) / 1000000
		elseif o.atado and aj.jugador then
			-- lo ligado a vos no va a la subasta: o te sirve, o se lo lleva un vendedor
			local r, NP = nil, o.npc
			for _, x_ in ipairs(C) do if x_.scroll == o.id then r = x_ break end end
			o.rec = r
			local flojo
			if x.consumo and o.clase == "C" then flojo = x.consumo(o.id) end
			local m = x.mision and x.mision(o.id)
			o.tot, o.libre, o.plan = o.q, o.q, 0
			if nunca[o.id] then o.act, o.why = "Guardar", "Lo marcaste para no vender."
			elseif o.clase == "H" then o.act, o.why = "Guardar", "Es una herramienta."
			elseif o.esMision and not o.misionHecha then o.act, o.why = "Guardar", "Es para una misión."
			elseif m then o.act, o.why = "Guardar", m.texto or "Te lo pide una misión."
			elseif r and not r.sabida and r.s >= r.learn and r.z > r.s then o.act, o.why = "Aprender", "Ya podés aprenderla (" .. r.p .. " " .. r.learn .. ")."
			elseif r and not r.sabida and r.s > 0 and r.learn - r.s <= 50 and r.learn > r.s then o.act, o.why = "Guardar", "Vas a poder aprenderla pronto: pide " .. r.p .. " " .. r.learn .. " y tenés " .. r.s .. "."
			elseif o.clase == "C" and not flojo then o.act, o.why = "Usar", x.paraque and x.paraque(o.id) or "Usalo cuando lo necesites."
			elseif (directo[o.id] or cad[o.id] and cad[o.id].total or 0) > 0 then
				local de = quien(o.id)
				o.act, o.why = "Guardar", de ~= "" and "Te va a servir para subir " .. de .. "." or "Te va a servir para tu profesión."
			elseif o.sePone and (o.calidad or 1) >= 2 and not G.Pieza(o.id) then
				o.act, o.why = "Guardar", "No tengo los números de esta pieza. Antes de venderla, compará su cartel con lo que llevás puesto."
			elseif NP > 0 and (o.sePone and (o.calidad or 1) >= 2 or o.calidad == 0 or flojo) then
				local of = G.PideProfesion and G.PideProfesion[o.id] -- la pieza pide un oficio
				local yo = of and P.prof[of[1]] and hab(of[1])
				of = of and (yo or 0) < of[2] and of or nil
				o.act, o.val = "Al vendedor", o.q * NP
				if of and yo then o.act, o.val = "Guardar", 0 end
				o.why = of and yo and "Pide " .. of[1] .. " " .. of[2] .. " y tenés " .. yo .. ": guardalo para más adelante." or of and "Pide " .. of[1] .. " " .. of[2] .. ": hoy no lo podés usar, y está ligado a tu personaje. Solo lo compra un vendedor." or flojo or o.calidad == 0 and "Solo sirve para vendérselo a un vendedor." or "No te mejora y está ligado a tu personaje: solo lo compra un vendedor."
			elseif NP > 0 then o.act, o.why = "Guardar", "Está ligado a tu personaje. Si no es de una misión ni lo usás, vendelo a un vendedor."
			else o.act, o.why = "Guardar", "Está ligado a tu personaje y no se puede vender. Conservalo si es de una misión o si lo usás." end
			o.sort = o.val + (o.act == "Aprender" and 1000000 or 0) + (1000 - (k + 1)) / 1000000
		end
	end
	pausa()

	-- ---- recetas que se compran: qué conviene y por qué
	for _, v in ipairs(V) do
		local r, t, en, E, s = v.r, v.t.total, v.r.enRuta, v.r.learn, v.hab
		v.conviene = v.modo == "Viajá" and v.sub == 0 and (not en or E > s) and "Esperá" or v.modo
		local q = v.conviene
		local a = E > s and (en and "Tu ruta la usa desde " or "Pide ") .. E .. " puntos. " or s >= r.z and ((r.ver == "Fabricar" or r.ver == "Al vendedor") and "Ya no te sube puntos, pero fabricarla deja oro. " or "Ya no te sube puntos. ") or en and "Tu ruta la usa. " or "No la necesitás. "
		local opcion = q == "Viajá" and not en -- no hace falta: se cuenta como posibilidad, no como consejo
		local c = ""
		if q == "Subasta" then
			c = t < 0 and (vj.M and (P.horda and "No tengo el precio de ese vuelo. " or "Elegí tu punto de partida en Salgo de. ") or "Ir a buscarla te ahorra poco. ") or v.sub <= v.total and "Ahorrás " .. monedas(v.total - v.sub) .. (v.c.nodo == aca and ". " or " y el viaje. ") or "Viajar te ahorra solo " .. monedas(v.sub - v.total) .. ": no lo justifica. "
		elseif q == "Viajá" then
			c = v.sub == 0 and (sinEscaneo and "No tengo su precio de subasta. " or "Hoy nadie la vende en la subasta. ") or t < 0 and "Ahorrás " .. monedas(v.sub - v.npc) .. ", sin contar el vuelo. " or v.sub > v.total + aj.viaje and (opcion and "Viajar te ahorraría " or "Ahorrás ") .. monedas(v.sub - v.total) .. (opcion and ", con el vuelo. " or ", con el vuelo incluido. ")
				or "Aprovechá el viaje: ahí hay " .. (v.otras + v.falta) .. " que te faltan, y en conjunto ahorran " .. monedas(v.grupo - t) .. ". "
		elseif q == "Esperá" then c = sinEscaneo and "No tengo su precio de subasta, y sola no vale el viaje. " or "Hoy nadie la vende, y sola no vale el viaje. "
		elseif q == "NPC acá" then c = v.sub > 0 and "Estás en la zona: ahorrás " .. monedas(v.sub - v.npc) .. ". " or "Estás en la zona. "
		elseif q == "Ya la tenés" then c = "La tenés en las bolsas o el banco: hacé clic derecho para aprenderla. "
		elseif q == "NPC" or q == "" then c = (P.horda and "No tengo el precio de ese vuelo. " or "Elegí tu punto de partida en Salgo de. ") end
		v.porque = a .. c .. v.lugar .. (N(v.c.lim) > 0 and q ~= "Subasta" and q ~= "Esperá" and ". Suele tener una sola: puede estar agotada" or "") .. (max(0, v.t.barco or 0) > 0 and q == "Viajá" and ". Hay que tomar barco." or "")
		if not v.porque:find("%.$") then v.porque = v.porque .. "." end
	end

	return { cubrir = cubrir, vendedor = vendedor, rebaja = rebaja, camino = camino, veces = veces, puedeJuntar = puedeJuntar, clave = clave, P = P, C = C, Q = Q, V = V, items = items, profs = profs, PRO = PRO, proximo = proximo, mejores = mejores, deProf = deProf,
		zona = zona, aca = aca, hab = hab, viaje = viaje, factor = factor, fama = fama, enSubasta = enSubasta, pr = pr, aj = aj, hay = hay,
		libre = libre, ruta = function(p, desde, hasta) return rutaMasBarata(deProf[p], desde, hasta, pausa) end }
end
