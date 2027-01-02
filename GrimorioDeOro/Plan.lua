-- Junta lo leído con el motor, y arma los textos de Inicio.
local _, G = ...

-- Los mismos valores que trae la planilla. Plata en monedas de plata.
G.AJUSTES = { minima = 10, margen = 0.1, tope = 1.6, avisar = 50, tiempo = 0.3, viaje = 5, vuelta = true, salgo = "", oro = 200, alcance = 0.5, prudente = true, corrige = true, jugador = true }

function G.Plata(x)
	local c = math.floor(math.abs(x) * 100 + 0.5)
	if c == 0 then return "0" end
	return (x < 0 and "-" or "") .. GetMoneyString(c)
end

-- el dibujo de cada paso; si recomienda algo puntual, va el de esa cosa (abajo, en "plan")
local ICONO = { "INV_Misc_Coin_01", "INV_Misc_Bag_10_Blue", "INV_Scroll_03", "Trade_BlackSmithing", "INV_Misc_Book_09", "INV_Misc_Bag_08" }
G.IconoProf = { ["Primeros auxilios"] = "Spell_Holy_SealOfSacrifice", ["Cocina"] = "INV_Misc_Food_15", ["Herrería"] = "Trade_BlackSmithing", ["Minería"] = "Trade_Mining", ["Pesca"] = "Trade_Fishing", ["Alquimia"] = "Trade_Alchemy",
	["Encantamiento"] = "Trade_Engraving", ["Ingeniería"] = "Trade_Engineering", ["Peletería"] = "INV_Misc_ArmorKit_17", ["Sastrería"] = "Trade_Tailoring", ["Herboristería"] = "Trade_Herbalism", ["Desuello"] = "INV_Misc_Pelt_Wolf_01" }
local function veta(s)
	local t = G.Tramo("Minería", math.min(s, 299))
	return t[4]:match("^[^.]+") .. ": " .. t[3]
end

function G.Pesca(s)
	local h = G.esHorda
	return s < 75 and "Las aguas de tu zona de inicio o de tu capital" or s < 150 and (h and "Orgrimmar o Los Baldíos" or "Canales de Ventormenta") or s < 225 and (h and "Laderas de Trabalomas" or "Los Humedales") .. "; con cebo, Arathi o Vega de Tuercespina" or "Tanaris o Feralas, con cebo"
end

-- Cartel de cada profesión: Subila ya, De a poco, Esperá...
local function profesiones(R)
	local L = {}
	for _, p in ipairs(R.profs) do
		local s, tope = R.P.prof[p][1], R.P.prof[p][2]
		local e = { nombre = p, nivel = s, tope = tope }
		-- la receta es la del primer paso de la ruta elegida: así Inicio y Profesiones dicen lo mismo
		local r
		if s < tope and not G.Motor.RECOLECTAR[p] and p ~= "Minería" then
			local meta, modo, fijo = G.Objetivo(p, s, tope)
			for _, t in ipairs(R.Ruta(p, meta, modo, fijo).pasos) do
				if t.r then
					r = t.r.de or t.r
					break
				end
			end
			r = r or R.proximo[p]
		end
		local sig = G.Base.rangos[p][math.min(4, math.floor(tope / 75 + 0.5) + 1)]
		if tope >= 300 and s >= tope then e.cartel = "Al máximo"
		elseif s >= tope then e.cartel = R.P.nivel < sig[4] and "Te falta nivel" or "Pasá de rango"
		elseif G.Motor.RECOLECTAR[p] or p == "Minería" then e.cartel = "Jugando"
		elseif r then
			e.receta, e.diez = r, 10 * (r.cr - r.rec) / math.max(r.chance, 0.05)
			e.cartel = e.diez <= 0.05 * R.P.dinero and "Subila ya" or e.diez <= 0.25 * R.P.dinero and "De a poco" or "Esperá"
		else e.cartel = "Sin receta" end
		L[#L + 1] = e
	end
	return L
end

-- cuántas da cada planta, para las que no siguen la regla general: ForeverDB trae Cardopresto en 2 de cada 10 Marregal y 4 de cada 10 Brezospina, y Atriplex en 1 de cada 10 Loto cárdeno; Liquen con volantes salió de 15 de 130 plantas comunes contadas
local POR_PLANTA = { [2452] = 0.2, [8153] = 0.1, [13468] = 0, [248821] = 1, [249399] = 0.12 }
-- Lo que más rinde juntar mientras juega, según tu nivel, tu facción y tus profesiones: {id, nombre, dónde, valor cada 10}
local function juntar(R)
	local nv, L, mejor = R.P.nivel, {}, {}
	local franja = nv < 30 and 1 or nv < 35 and 2 or nv < 40 and 3 or nv < 45 and 4 or nv < 50 and 5 or 6
	local function mas(id, prob, donde)
		local q = R.pr(id)
		if not (q and q.H > 0 and prob >= 0.1 and ((q.J or 0) >= 50 or (q.J or 0) == 0) and not q.infla) then return end
		local val = 10 * q.pv * 0.95 * prob -- con la comisión de la subasta descontada
		local e = mejor[id]
		if e and e.val >= val then return end
		if not e then
			e = { id = id, nombre = q.nombre, sale = G.Ventas.Salida(q.sr, q.J, q.mias) }
			mejor[id], L[#L + 1] = e, e
		end
		e.donde, e.val = donde, val
	end
	for _, j in ipairs(G.Base.juntar) do
		local id, tipo, prob, pide, donde = j[2], j[3], j[4], j[5], j[6]
		if tipo == 0 then
			if pide >= 0 and R.P.prof["Minería"] and R.hab("Minería") >= pide then
				local z = G.ZonasDeTuNivel(id, "Minería")
				if z then donde = donde:match("^(.-):") .. ": " .. z .. (donde:match(" %([^%)]+%)$") or "") end
				if z ~= false then mas(id, prob, donde) end
			end
		elseif tipo == franja then
			-- solo monstruos que puedas matar, y en zonas de tu facción
			local a, b = donde:match("nivel (%d+) a (%d+)")
			a = tonumber(a or donde:match("nivel (%d+)"))
			b = tonumber(b) or a
			if (not a or a <= nv + 2 and b <= nv + 8 and b >= nv - 10) and not G.ZonaAjena(donde:match(", ([^,]+)$") or "") then mas(id, prob, donde) end
		end
	end
	for id, f in pairs(G.Fuentes) do
		for _, d in ipairs(f.d or {}) do
			if d[5] >= 10 and d[2] <= nv + 2 and d[3] <= nv + 8 and d[3] >= nv - 10 and d[1] ~= "" and d[1] ~= "Valle de Alterac" and not G.ZonaAjena(d[1]) then mas(id, d[5] / 100, d[4] .. " (nivel " .. (d[2] == d[3] and d[2] or d[2] .. " a " .. d[3]) .. "), " .. d[1] .. (G.EsMazmorra[d[1]] and " (mazmorra, en grupo)" or "")) end
		end
		-- Desde el 17/12/2026 cada planta da en promedio el doble (arreglo de Blizzard). Antes daba al menos una: cuento dos, sin exagerar. El Loto negro no cambió y aparece tan poco que no sirve como lugar para ir a juntar; Cardopresto y Atriplex salen solo a veces, de otras plantas.
		if f.j and f.j[1] == "Herboristería" and R.P.prof["Herboristería"] and R.hab("Herboristería") >= f.j[2] then
			local z = G.ZonasDeTuNivel(id, "Herboristería")
			local t = z or z == nil and G.LugarJuntar(id, "Herboristería", f.j[2])
			if t then mas(id, POR_PLANTA[id] or 2, t) end
		end
	end
	return G.Motor.ordenar(L, function(a, b)
		if (a.sale == 1) ~= (b.sale == 1) then return b.sale == 1 end -- lo que casi no se vende, al final
		if a.val ~= b.val then return a.val > b.val end
		return a.id < b.id
	end)
end
-- Qué fabricar para vender, repartiendo el oro que pusiste: {r, n, gasto, gana, cartel}
-- "fabricar Vara de plata", "fundir bronce"
function G.ParaHacer(r) return r.es:find("^Fundir ") and r.es:gsub("^F", "f") or "fabricar " .. r.es end
-- el cálculo se reparte en varios cuadros para que el juego no se trabe
local MILISEGUNDOS, CERRADO = 6, 3 -- con el libro cerrado estás jugando: menos por cuadro, aunque tarde un rato más
local trabajo, limite
local function pausa()
	if limite and debugprofilestop() > limite then coroutine.yield() end
end
-- Repartir el oro entre lo que hay que comprar, para que deje lo más posible. Cada x es { cost, gb, op = { cuántas, ... } }; de cada una se elige una cantidad, o ninguna.
-- Los costos se redondean para arriba en 400 partes: nunca se pasa de lo que hay. Con las cuentas de los montos más chicos adentro, poner más oro nunca da menos.
local PARTES = 400
local HECHAS = setmetatable({}, { __mode = "k" }) -- en una misma cuenta se reparten varios montos entre las mismas cosas: lo ya hecho no se repite
local function mochila(X, oro)
	local H = HECHAS[X]
	if not H then H = {} HECHAS[X] = H end
	if H[oro] then return H[oro] end
	local g, elige = {}, {}
	local u = oro / PARTES
	for c = 0, PARTES do g[c] = 0 end
	for k, x in ipairs(X) do
		local d, n = {}, {}
		local O, W, B = {}, {}, {} -- las cantidades que entran, cuánto cuesta y cuánto deja cada una
		for _, q in ipairs(x.op) do
			local w = math.ceil(q * x.cost / u - 1e-9)
			if w <= PARTES then O[#O + 1], W[#W + 1], B[#B + 1] = q, w, q * x.gb end
		end
		local nO = #O
		for c = PARTES, 0, -1 do
			local m = g[c]
			for j = 1, nO do
				local w = W[j]
				if w <= c then
					local v = g[c - w] + B[j]
					if v > m + 1e-9 then m, n[c] = v, O[j] end
				end
			end
			d[c] = m
		end
		g, elige[k] = d, n
		pausa()
	end
	local r, c = { gana = g[PARTES] }, PARTES
	for k = #X, 1, -1 do
		local q = elige[k][c] or 0
		r[k], c = q, c - (q > 0 and math.ceil(q * X[k].cost / u - 1e-9) or 0)
	end
	H[oro] = r
	return r
end
local function repartir(X, oro)
	local todo, chico = 0, math.huge
	for _, x in ipairs(X) do todo, chico = todo + x.op[1] * x.cost, math.min(chico, x.op[#x.op] * x.cost) end
	local mejor = { gana = 0 }
	for k = 1, #X do mejor[k] = 0 end
	if todo <= oro + 1e-9 then -- alcanza para todo
		for k, x in ipairs(X) do mejor[k], mejor.gana = x.op[1], mejor.gana + x.op[1] * x.gb end
		return mejor
	end
	-- los montos fijos (1, 2, 4, 8...) por debajo del tuyo, y el tuyo
	local paso = 1
	while paso < chico do paso = paso * 2 end
	while paso < oro do
		local r = mochila(X, paso)
		if r.gana > mejor.gana + 1e-9 then mejor = r end
		paso = paso * 2
	end
	if oro >= chico then
		local r = mochila(X, oro)
		if r.gana > mejor.gana + 1e-9 then mejor = r end
	end
	return mejor
end
G.RepartirOro = repartir -- para probarla sola
-- lo que guardás de cada cosa, y para qué: no se toca, y la boleta lo dice ("20 para tu Alquimia")
local function guardado(R)
	local T = {}
	for _, o in ipairs(R.items) do
		if not o.var and not T[o.id] then
			if (o.plan or 0) > 0 then
				local p = o.mot and o.mot.p or o.para
				T[o.id] = { o.plan, (p or "") ~= "" and "tu " .. p or "tus profesiones" }
			elseif (o.guarda or 0) > 0 then T[o.id] = { o.guarda, "una misión" }
			elseif (o.aparto or 0) > 0 then T[o.id] = { o.aparto, "abrir cerraduras" } end
		end
	end
	return T
end
-- de a cuántas lo vende el vendedor, si hoy es de quien más conviene comprarlo
local function paquete(q)
	return q.vb > 0 and q.ra >= q.vb - 1e-9 and (G.DB.pila and G.DB.pila[q.id] or G.Pila[q.id]) or 1
end
local function enPaquetes(falta, q) -- cuántas hay que comprar para que alcance
	local p = paquete(q)
	return math.ceil(math.ceil(falta - 1e-6) / p) * p
end
local function suyo(q) return math.min(q.op, q.ra > 0 and q.ra or q.op) end -- lo que vale lo tuyo: lo que te darían, y nunca más que volver a comprarlo
-- cuánto cobrás por cada vez que la hacés, vendiendo todo. El depósito va aparte: vuelve si se vende.
local function cobra(r) return r.ver == "Al vendedor" and r.npc or r.sale * (1 - G.Motor.COMISION) end
-- La boleta: E en orden, cada una con n. Lo tuyo se reparte en ese orden (lo que usa una receta ya no cuenta para la siguiente); primero lo que sale entero de las bolsas.
local function boletas(R, E, libre, guarda)
	local queda, bolsas = setmetatable({}, { __index = function(_, i) return libre(i) end }), {}
	for _, o in ipairs(R.items) do if not o.var then bolsas[o.id] = (bolsas[o.id] or 0) + o.bolsas end end
	for _, e in ipairs(E) do
		e.mats = {}
		for k, m in ipairs(e.r.M) do e.mats[k] = { q = m[1], por = m[2], pide = e.n * m[2], tuyas = 0, banco = 0, guarda = guarda[m[1].id], usa = {} } end
	end
	for vuelta = 1, 2 do
		for _, e in ipairs(E) do
			local n = vuelta == 1 and math.min(e.mio, e.n) or e.n - math.min(e.mio, e.n)
			for _, x in ipairs(n > 0 and e.mats or {}) do
				local antes = {}
				for i, v in pairs(queda) do antes[i] = v end
				antes[x.q.id] = queda[x.q.id]
				x.tuyas = x.tuyas + math.floor(R.cubrir(queda, x.q.id, n * x.por) + 1e-6)
				for i in pairs(queda) do
					local va = (antes[i] or libre(i)) - queda[i]
					if va > 1e-6 then x.usa[i] = (x.usa[i] or 0) + va end
				end
			end
		end
	end
	for _, e in ipairs(E) do
		e.gasto, e.propio = 0, 0
		for _, x in ipairs(e.mats) do
			-- primero lo de las bolsas; lo demás hay que ir a buscarlo al banco
			for i, n in pairs(x.usa) do
				local b = math.min(bolsas[i] or 0, n)
				bolsas[i], x.banco = (bolsas[i] or 0) - b, x.banco + math.ceil(n - b - 1e-6)
			end
			x.falta = math.max(0, x.pide - x.tuyas)
			x.pila = paquete(x.q)
			x.compra = x.falta > 0 and enPaquetes(x.falta, x.q) or 0
			x.cuesta = x.compra * x.q.ra
			e.gasto, e.propio = e.gasto + x.cuesta, e.propio + x.tuyas * suyo(x.q)
		end
		e.cobra = e.n * cobra(e.r)
		e.gana = e.cobra - e.gasto
	end
	return E
end
-- Cuántas querés hacer vos, cambiadas con + y −. Duran hasta cerrar el juego o volver a calcular.
G.Cuantas = {}
-- El plan que ya se pasó a Auctionator queda quieto hasta que lo fabricás: si no, comprar los materiales cambiaría el consejo.
local function planFijo(R)
	local p = G.PJ.plan
	if not p then return end
	if time() - p.hora > 86400 then G.PJ.plan = nil return end
	local por, E = {}, {}
	for _, r in ipairs(R.C) do por[r.rid] = r end
	for k, x in ipairs(p.L) do
		local r = por[x.rid]
		if r and x.n > 0 then E[#E + 1] = { r = r, n = x.n, mio = 0, compra = x.n, sale = r.ver == "Al vendedor" and 3 or G.Ventas.Salida(r.sr, r.rot, r.q and r.q.mias), k = k, fijo = true } end
	end
	if #E == 0 then G.PJ.plan = nil return end
	local function libre(i) return math.max(0, R.hay(i) - (p.guarda[i] or 0)) end
	return boletas(R, E, libre, guardado(R))
end
function G.FijarPlan()
	local L, guarda = {}, {}
	for _, e in ipairs(G.R.fabricar) do
		if e.n > 0 then
			L[#L + 1] = { rid = e.r.rid, n = e.n }
			for _, x in ipairs(e.mats) do guarda[x.q.id] = math.max(0, G.R.hay(x.q.id) - (G.R.libre[x.q.id] or 0)) end
		end
	end
	if #L > 0 then G.PJ.plan = { hora = time(), L = L, guarda = guarda } end
	G.Pedir(0.05)
end
function G.SoltarPlan()
	G.PJ.plan, G.Cuantas = nil, {}
	G.Pedir(0.05)
end
-- cada una que fabricás se descuenta del plan
function G.HiceUna(rid)
	local p = G.PJ.plan
	for k, x in ipairs(p and p.L or {}) do
		if x.rid == rid then
			x.n = x.n - 1
			if x.n <= 0 then table.remove(p.L, k) end
			if #p.L == 0 then G.PJ.plan = nil end
			return G.Pedir()
		end
	end
end
local function fabricar(R)
	local tope, L = math.max(0, math.min(G.AJUSTES.oro, R.P.dinero)), {}
	-- lo que el libro te dice de vender: si una receta lo usa, se descuenta de ahí, así no te digo las dos cosas del mismo objeto
	local venta = {}
	for _, o in ipairs(R.items) do
		if (o.act == "Subasta" or o.act == "Al vendedor" or o.act == "Fabricar" and o.val > 0) and o.libre > 0 and not o.var then
			venta[o.id] = venta[o.id] or { L = {}, n = 0, rapido = o.act == "Subasta" and G.Ventas.Salida(o.sr, o.rot, o.pq and o.pq.mias) >= 2 }
			local v = venta[o.id]
			v.L[#v.L + 1], v.n = o, v.n + o.libre
		end
	end
	local function libre(i) return R.libre[i] or 0 end
	local todo, minima = true, G.AJUSTES.minima
	local E = planFijo(R)
	R.fijo = E ~= nil
	R.oro, R.conMas, R.completo = G.AJUSTES.oro, nil, nil
	if not E then
		E = {}
		-- lo tuyo se reparte en orden: el material que gasta una receta ya no cuenta para la siguiente
		-- la mena que se funde sale de la misma cuenta: si va para barras, no se publica
		local queda = setmetatable({}, { __index = function(_, i) return libre(i) end })
		-- saca los materiales de n veces la receta (o lo que haya). Devuelve si alcanzó
		local function sacar(de, r, n)
			local alcanza = true
			for _, m in ipairs(r.M) do if R.cubrir(de, m[1].id, n * m[2]) < n * m[2] - 1e-6 then alcanza = false end end
			return alcanza
		end
		local function prueba(de) return setmetatable({}, { __index = de or queda }) end
		-- lo que casi no se vende, después de todo lo demás
		local orden = {}
		for vuelta = 1, 2 do
			for _, r in ipairs(R.mejores) do
				r.seVende = r.ver == "Al vendedor" and 3 or G.Ventas.Salida(r.sr, r.rot, r.q and r.q.mias)
				-- "probá con una" no vale la pena si gasta materiales tuyos que se venden rápido: lo seguro gana
				local pierde = false
				if r.seVende == 1 then for _, m in ipairs(r.M) do pierde = pierde or venta[m[1].id] and venta[m[1].id].rapido end end
				if (r.seVende == 1) == (vuelta == 2) and not pierde then orden[#orden + 1] = r end
			end
		end
		-- 1. Con lo que ya tenés, sin gastar. No mira el oro que pusiste: por eso ese número no cambia lo que te digo de vender.
		for k, r in ipairs(orden) do
			local lo, hi = 0, r.seVende == 1 and math.min(1, r.nA) or r.nA -- cuántas veces alcanza con lo que queda; lo que casi no sale se prueba con una
			while lo < hi do
				local c = math.ceil((lo + hi) / 2)
				if sacar(prueba(), r, c) then lo = c else hi = c - 1 end
			end
			local mio = lo * r.go >= minima and lo or 0 -- si así deja menos que tu mínimo, no se sugiere
			if mio > 0 then sacar(queda, r, mio) end
			E[k] = { r = r, mio = mio, sale = r.seVende, k = k }
		end
		-- 2. Comprando lo que falta: cuántas de cada una, con el oro que pusiste
		local seguras, dudosas = {}, {}
		for _, e in ipairs(E) do
			local r = e.r
			local max = math.max(0, r.comprar - e.mio)
			if r.seVende == 1 then max = e.mio > 0 and 0 or math.min(1, max) end
			local menos = e.mio > 0 and 1 or math.max(1, math.ceil(minima / math.max(r.gb, 1e-6) - 1e-9)) -- menos que esto no llega a tu mínimo
			e.limite = e.mio + max
			if max >= menos and r.cost > 0 then
				local x, ya = { e = e, cost = r.ch, gb = r.gb, op = {}, menos = menos, max = max }, {}
				for p = 8, 1, -1 do -- de más a menos, sin repetir
					local q = math.max(menos, math.ceil(max * p / 8))
					if not ya[q] then ya[q], x.op[#x.op + 1] = true, q end
				end
				if not ya[menos] then x.op[#x.op + 1] = menos end
				local T = r.seVende == 1 and dudosas or seguras
				T[#T + 1] = x
			end
		end
		-- La cuenta exacta: descuenta lo tuyo que sobró, va en paquetes enteros y nunca se pasa. La mochila dice con qué empezar; lo que sobra se completa de a una, por lo que más rinde.
		local function probar(oro, sinMochila)
			local st, n, gasta, gana, completo = prueba(), {}, 0, 0, true
			local deja = 0 -- lo que se suma a la vista: lo que cobrás, menos lo que gastás y lo que dejás de vender suelto
			local falta = {}
			local function sumar(x, k) -- k más de esta receta, si entran
				if k <= 0 then return false end
				local de, mas, ahorra, f = prueba(st), 0, 0, falta[x.e] or {}
				local nuevo = {}
				for j, m in ipairs(x.e.r.M) do
					local u = math.floor(R.cubrir(de, m[1].id, k * m[2]) + 1e-6)
					nuevo[j] = (f[j] or 0) + k * m[2] - u
					mas = mas + (enPaquetes(nuevo[j], m[1]) - enPaquetes(f[j] or 0, m[1])) * m[1].ra
					ahorra = ahorra + u * suyo(m[1])
				end
				if gasta + mas > oro + 1e-9 then return false end
				for i, v in pairs(de) do st[i] = v end
				falta[x.e], n[x.e], gasta = nuevo, (n[x.e] or 0) + k, gasta + mas
				gana = gana + k * math.max(x.e.r.net, x.e.r.npc) - mas - ahorra
				if x.e.sale ~= 1 then deja = deja + k * cobra(x.e.r) - mas end
				return true
			end
			local r, F = sinMochila and {} or repartir(seguras, oro), {}
			for k, x in ipairs(seguras) do
				F[k] = x
				if r[k] and not sumar(x, r[k]) then for _ = 1, r[k] >= x.menos and r[k] or 0 do if not sumar(x, n[x.e] and 1 or x.menos) then break end end end
			end
			G.Motor.ordenar(F, function(a, b)
				local p, q = a.gb / math.max(a.cost, 1e-6), b.gb / math.max(b.cost, 1e-6)
				return p > q
			end)
			for _, x in ipairs(F) do
				while (n[x.e] or 0) < x.max and sumar(x, n[x.e] and 1 or x.menos) do end
				if (n[x.e] or 0) < x.max then completo = false end
				if limite and coroutine.running() then pausa() end
			end
			-- lo que se sabe que se vende va primero; con lo que sobra, una de cada una de las dudosas
			local seguro = gana
			for _, x in ipairs(dudosas) do if not sumar(x, 1) then completo = false end end
			for i, v in pairs(st) do
				local w = venta[i]
				local x = w and math.min(w.n, math.ceil(queda[i] - v - 1e-6)) or 0
				if x > 0 then
					local s = 0
					for _, o in ipairs(w.L) do s = s + o.val end
					deja = deja - s * x / w.n
				end
			end
			return n, seguro, gasta, completo, deja
		end
		-- dos formas de empezar: con la mochila, o directo por lo que más rinde. Queda la que deja más
		local function comprar(oro)
			local a, b = { probar(oro) }, { probar(oro, true) }
			if b[2] > a[2] + 1e-9 then a = b end
			return unpack(a, 1, 5)
		end
		local n, gana, deja, _
		n, gana, _, todo, deja = comprar(tope)
		for _, e in ipairs(E) do
			e.compra = n[e] or 0
			e.n = e.mio + e.compra
		end
		-- ¿sumaría poner más oro? Se hace la misma cuenta con todo el que tenés, y después con la cantidad que se va a mostrar
		R.completo = todo and #E > 0
		if not todo and R.P.dinero > tope + 0.005 then
			local _, g2, pone = comprar(R.P.dinero)
			if g2 - gana >= minima then
				-- redonda y para arriba, sin pasar de lo que tenés
				pone = math.min(R.P.dinero, pone >= 100 and math.ceil(pone / 100 - 1e-9) * 100 or math.ceil(pone - 1e-9))
				local _, _, _, _, d3 = comprar(pone)
				if pone > tope and d3 - deja >= minima then R.conMas = { oro = pone, gana = d3 - deja } end
			end
		end
		local guarda = guardado(R)
		local function gasto()
			local s = 0
			for _, e in ipairs(boletas(R, E, libre, guarda)) do s = s + e.gasto end
			return s
		end
		-- lo que cambiaste vos con + y −, mientras entre en el oro
		local toco = false
		for _, e in ipairs(E) do
			local q = G.Cuantas[e.r.rid]
			if q and e.n > 0 then e.antes, e.n, toco = e.n, math.max(1, math.min(q, e.limite)), true end
		end
		local va = gasto()
		if toco and va > tope + 1e-9 then
			for _, e in ipairs(E) do e.n = e.antes or e.n end
			G.Cuantas = {}
			va = gasto()
		end
		-- por qué ese número, y si entra una más
		local function porque()
			local va = gasto()
			for _, e in ipairs(E) do
				if e.n > 0 then
					e.n = e.n + 1
					local pasa = gasto() > math.max(tope, va) + 1e-9
					e.n = e.n - 1
					e.mas = not pasa and e.n < e.limite
					e.porque = e.limite == 1 and e.sale == 1 and "casi no se vende" or e.n >= e.limite and (e.r.comprar <= e.mio and e.r.cap > e.n and "es lo que sale de tus bolsas" or "más ya cuesta venderlas") or pasa and (tope > 0 and "todo lo que te alcanza" or "sale de tus bolsas") or "podés hacer más"
				end
			end
			gasto()
		end
		porque()
		-- con + y −: la cuenta al instante; lo demás del libro se pone al día enseguida
		function R.Cambiar(e, n)
			e.n = math.max(1, math.min(e.limite, n))
			G.Cuantas[e.r.rid] = e.n
			porque()
			R.gana = 0
			for _, f in ipairs(E) do if f.n > 0 and f.cartel ~= G.Ventas.CARTEL[1] then R.gana = R.gana + f.gana end end
			G.Libro.Refrescar(true)
			G.Pedir(0.8)
		end
	end
	-- lo que se usa de lo tuyo sale de lo que te digo de vender
	for _, e in ipairs(E) do
		e.deja = 0
		for _, m in ipairs(e.mats) do
			for i, x in pairs(m.usa) do
				local v = venta[i]
				x = math.ceil(x - 1e-6)
				for _, o in ipairs(v and v.L or {}) do
					local y = math.min(x, o.libre)
					if y > 0 then
						local va = o.val * y / o.libre
						o.val, o.sort, o.libre = o.val - va, o.sort - va, o.libre - y
						o.fabrica = o.fabrica or {}
						local f = o.fabrica[#o.fabrica]
						if f and f.r == e.r then f.n = f.n + y else o.fabrica[#o.fabrica + 1] = { n = y, r = e.r } end
						x, v.n, e.deja = x - y, v.n - y, e.deja + va
					end
				end
			end
		end
	end
	-- primero lo que se hace, por lo que deja; lo que no entra solo completa la lista, hasta cuatro
	G.Motor.ordenar(E, function(a, b)
		if (a.n > 0) ~= (b.n > 0) then return a.n > 0 end
		if (a.sale == 1) ~= (b.sale == 1) then return b.sale == 1 end
		if a.n > 0 and math.abs(a.gana - b.gana) > 1e-9 then return a.gana > b.gana end
		return a.k < b.k
	end)
	local hubo = E[1] and E[1].n > 0
	for k, e in ipairs(E) do
		if e.n > 0 or k <= 4 then
			e.cartel = e.n == 0 and (not hubo and "Te falta oro" or "Ya no entra") or e.r.ver == "Al vendedor" and "Al vendedor" or G.Ventas.CARTEL[e.sale]
			L[#L + 1] = e
		end
	end
	-- el consejo de cada material, con lo que se lleva la receta
	for _, o in ipairs(R.items) do
		if o.fabrica then
			local t, s = {}, 0
			for _, f in ipairs(o.fabrica) do t[#t + 1], s = G.ParaHacer(f.r), s + f.n end
			local para = "Usá " .. s .. " para " .. table.concat(t, " y ")
			o.why = o.why:gsub("^Guardá (%d+) %b() para (.-) y vendé", ", guardá %1 para %2 y vendé")
			if o.why:sub(1, 1) == "," then o.why = para .. o.why
			elseif o.libre > 0 and o.act ~= "Fabricar" then o.why = para .. (o.why:find("vendé el resto", 1, true) and ". " or (o.act == "Subasta" or o.act == "Al vendedor") and " y vendé el resto " .. (o.act == "Subasta" and "en la subasta. " or "a un vendedor. ") or ". El resto: ") .. o.why
			else
				if o.libre <= 0 then o.val, o.sort = 0, 0 end
				local donde = (o.act == "Al vendedor" or o.act ~= "Subasta" and (o.npc or 0) >= (o.neto or 0) and (o.npc or 0) > 0) and " a un vendedor" or " en la subasta"
				o.act, o.crf = "Fabricar", o.fabrica[1].r
				o.why = para .. ": rinde más que vender el material" .. donde .. "." .. ((o.plan or 0) > 0 and " Guardá " .. o.plan .. " para " .. ((o.para or "") ~= "" and o.para or "tus profesiones") .. "." or "")
			end
		end
	end
	return L
end

-- El reparto de un objeto: a dónde va cada parte de lo que tenés. { { rótulo, cantidad, acción }, ... }, o nada si va todo junto al mismo lugar.
-- El verbo es el de la profesión que lo usa: cada una dice lo suyo.
local VERBO = { ["Minería"] = "Fundir", ["Herrería"] = "Forjar", ["Alquimia"] = "Preparar", ["Cocina"] = "Cocinar", ["Sastrería"] = "Coser", ["Peletería"] = "Coser", ["Encantamiento"] = "Encantar", ["Ingeniería"] = "Armar", ["Primeros auxilios"] = "Preparar" }
function G.Verbo(r)
	local s = r.es or ""
	if r.p == "Herrería" and s:find("^Piedra de") then return "Pulir" end
	if r.p == "Peletería" and (s:find("curtid") or s:find("^Cuero")) then return "Curtir" end
	if r.p == "Sastrería" and s:find("^Madeja") then return "Tejer" end
	if s:find("^Hoguera") then return "Armar" end
	return VERBO[r.p] or "Fabricar"
end
local CON_REPARTO = { ["Subasta"] = true, ["Al vendedor"] = true, ["Fabricar"] = true, ["Para profesiones"] = true }
function G.Reparto(o)
	if not CON_REPARTO[o.act] or o.atado then return end
	local L, por, suma = {}, {}, 0
	local function mas(t, n, a)
		if (n or 0) <= 0 then return end
		suma = suma + n
		local k = t .. a
		if por[k] then por[k][2] = por[k][2] + n return end
		por[k] = { t, n, a }
		L[#L + 1] = por[k]
	end
	for _, f in ipairs(o.fabrica or {}) do mas(G.Verbo(f.r), f.n, "Fabricar") end
	-- lo que guardás para subir una profesión; si ya lo podés hacer, se dice qué hacer
	if o.act == "Fabricar" and not o.fabrica and o.libre <= 0 and o.hac and o.hac.p then mas(G.Verbo(o.hac), o.plan, "Fabricar")
	else mas("Guardar", o.plan, "Para profesiones") end
	mas("Misión", o.guarda, "Guardar")
	mas("Guardar", o.aparto, "Guardar")
	if o.act == "Subasta" then mas("Vender", o.libre, "Subasta")
	elseif o.act == "Al vendedor" then mas("Al vendedor", o.libre, "Al vendedor")
	elseif o.act == "Fabricar" and o.libre > 0 then
		-- lo que no llega a usarse: a donde más pagan, si la diferencia no son cobres (la misma cuenta que hace Motor.lua)
		if not o.fabrica and o.crf then mas(G.Verbo(o.crf), o.libre, "Fabricar")
		elseif (o.neto or 0) > (o.npc or 0) and ((o.npc or 0) <= 0 or o.libre * ((o.real or o.neto) - o.npc) >= G.Motor.POCA) then mas("Vender", o.libre, "Subasta")
		else mas("Al vendedor", o.libre, "Al vendedor") end
	end
	-- si no suma lo que hay, el libro ya apartó algo por otra cosa: mejor la frase entera
	if #L < 2 or suma ~= o.tot then return end
	return L
end
local function plan(R, prof)
	local por, suma, n = {}, {}, {}
	for _, o in ipairs(R.items) do
		if o.act ~= "" then
			por[o.act] = por[o.act] or {}
			table.insert(por[o.act], o)
			-- lo que casi no se vende va aparte: no es plata que puedas contar para hoy
			o.sale = o.act == "Subasta" and G.Ventas.Salida(o.sr, o.rot, o.pq and o.pq.mias) or nil
			suma[o.act] = suma[o.act] or 0
			if o.sale == 1 then R.aparte, R.lentas = (R.aparte or 0) + o.val, (R.lentas or 0) + 1
			else suma[o.act] = suma[o.act] + o.val end
			n[o.act] = (n[o.act] or 0) + 1
		end
	end
	local function lista(a) return G.Motor.ordenar(por[a] or {}, function(x, y) return x.sort > y.sort end) end
	local P = {}
	local s = G.Motor.ordenar(por["Subasta"] or {}, function(x, y)
		if (x.sale == 1) ~= (y.sale == 1) then return y.sale == 1 end
		return x.sort > y.sort
	end)
	-- lo que no se llega a fabricar también se puede vender: va en este punto, así los dos primeros suman lo mismo que "Podés vender por"
	local sobra = suma["Fabricar"] or 0
	local t = sobra > 0 and "Lo que te sobra de Fabricar." or "Nada por ahora."
	if s[1] then
		t = s[1].libre .. " × " .. s[1].nombre
		-- con dos nombres largos el renglón no entra: va uno y cuántos quedan
		local dos = s[2] and sobra <= 0 and #(s[1].nombre .. s[2].nombre) <= 58
		if dos then t = t .. ", " .. s[2].libre .. " × " .. s[2].nombre end
		local quedan = #s - (dos and 2 or 1)
		t = t .. (quedan > 0 and " y " .. quedan .. " más" or "") .. (sobra > 0 and ", y lo que te sobra de Fabricar." or ".")
	end
	P[1] = { t = "Vendé en la subasta", d = t, val = suma["Subasta"] and suma["Subasta"] + sobra or sobra > 0 and sobra or nil, ver = "Subasta" }
	local v = n["Al vendedor"] or 0
	P[2] = { t = "Llevá al vendedor", d = v == 0 and "Nada por ahora." or v == 1 and "Un objeto con etiqueta azul: ganás espacio en las bolsas." or v .. " objetos con etiqueta azul: ganás espacio en las bolsas.", val = suma["Al vendedor"], ver = "Al vendedor" }
	local a = lista("Aprender")
	P[3] = { t = "Aprendé", d = not a[1] and "No tenés recetas para aprender." or a[1].nombre .. (#a > 1 and " y " .. (#a - 1) .. " más" or "") .. ". Hacé clic derecho para aprenderla.", ver = "Aprender" }
	local gana, L = 0, {}
	for _, f in ipairs(R.fabricar) do
		if f.cartel ~= G.Ventas.CARTEL[1] then gana = gana + f.gana end
		if f.n > 0 then L[#L + 1] = f.n .. " × " .. f.r.es end
	end
	P[4] = { t = "Fabricá para vender", ir = "Hacer oro", abre = "fabricar", val = gana, d = #R.mejores == 0 and "Hoy conviene vender los materiales sin fabricar." or #L == 0 and "Hoy no tenés oro suficiente para los materiales." or L[1] .. (L[2] and ", " .. L[2] or "") .. (L[3] and " y más." or ".") }
	R.gana = gana
	local mejor, tope, pasa, falta = nil, #prof > 0, {}
	for _, e in ipairs(prof) do
		if e.nivel < e.tope then tope = false end
		if e.cartel == "Pasá de rango" then pasa[#pasa + 1] = e.nombre elseif e.cartel == "Te falta nivel" then falta = true end
		if e.diez and (not mejor or e.diez < mejor.diez) then mejor = e end
	end
	local d = tope and (falta and "Llegaste al límite. El rango siguiente pide más nivel." or "Ya están todas al máximo.") or #prof == 0 and "Todavía no tenés. Primeros auxilios y Cocina son útiles para todos." or "Hoy no hay recetas que den puntos."
	if pasa[1] and not (mejor and mejor.cartel == "Subila ya") then
		d = (#pasa == 1 and pasa[1] .. " llegó" or table.concat(pasa, ", ", 1, #pasa - 1) .. " y " .. pasa[#pasa] .. " llegaron") .. " a su límite: subí de rango."
	elseif mejor then
		local con = mejor.nombre .. " con " .. mejor.receta.es .. " (" .. mejor.receta.color:lower() .. "). " .. (mejor.receta.sabida and "" or "Primero, aprendé la receta. ")
		d = mejor.cartel == "Subila ya" and con .. "Casi no cuesta." or mejor.cartel == "De a poco" and con .. "Unas " .. G.Plata(mejor.diez) .. " cada 10 puntos." or "Hoy todas son caras: recolectá los materiales."
	end
	P[5] = { t = "Subí una profesión", d = d, ir = "Profesiones" }
	local j = R.juntar[1]
	P[6] = { t = "Recolectá mientras jugás", ir = "Objetos", d = j and j.nombre .. ". " .. j.donde .. "." or R.P.prof["Minería"] and veta(R.hab("Minería")) .. "." or "Nada en especial por ahora." }
	-- lo que hoy tiene algo para hacer; Inicio muestra primero eso
	P[1].hay, P[2].hay, P[3].hay, P[4].hay = (P[1].val or 0) > 0, v > 0, a[1] ~= nil, #L > 0
	P[5].hay = pasa[1] ~= nil or mejor ~= nil and mejor.cartel ~= "Esperá"
	P[6].hay = j ~= nil or R.P.prof["Minería"] ~= nil
	local CORTO = { "vender en la subasta", "llevar al vendedor", "aprender recetas", "fabricar", "subir una profesión", "recolectar" }
	for k, p in ipairs(P) do p.icono, p.corto, p.k = "Interface\\Icons\\" .. ICONO[k], CORTO[k], k end
	local I = "Interface\\Icons\\"
	for _, f in ipairs(R.fabricar) do
		if f.n > 0 then P[4].icono = G.Piezas_.iconoReceta(f.r) or P[4].icono break end
	end
	local prof1 = pasa[1] and not (mejor and mejor.cartel == "Subila ya") and pasa[1] or mejor and mejor.nombre
	if prof1 and G.IconoProf[prof1] then P[5].icono = I .. G.IconoProf[prof1] end
	P[6].icono = j and C_Item.GetItemIconByID(j.id) or not j and R.P.prof["Minería"] and I .. G.IconoProf["Minería"] or P[6].icono
	return P, suma
end
-- ---- el cálculo completo, repartido en varios cuadros para que el juego no se trabe
local cuadro = CreateFrame("Frame")
cuadro:Hide()


local function calcular()
	local P = G.Juego.Personaje(pausa)
	local precios, dias = G.Juego.Precios(P.items, pausa)
	for _, o in ipairs(P.items) do
		local v = G.Juego.vistos and G.Juego.vistos[o.id]
		if o.var then v = G.Juego.vistos and G.Juego.vistos[o.id .. ":" .. o.var] end
		o.visto = v and v[1] / 100 or 0
	end
	G.Especialidades() -- se puede aprender una en cualquier momento
	local R = G.Motor.Calcular(G.Base, { P = P, ajustes = G.AJUSTES, region = G.Base.region, fuentes = G.Fuentes, vendedores = G.Vendedores, cobra = G.Cobra, famaDe = G.FamaDeZona, pocas = G.PJ.pocas, nunca = G.PJ.nunca, hayEscaneo = dias ~= nil, entero = dias ~= nil and G.Juego.escaneoEntero, fresco = dias ~= nil and (select(3, G.Juego.Frescura(dias)) or 99) < G.Juego.DEJA, monedas = G.Plata, pausa = pausa, deposito = G.DB.deposito, nombre = function(id) return G.Juego.visible((C_Item.GetItemInfo(id))) or G.Cajones.Es(id) and "Cajón arrebatado" or nil end, objetivo = G.Objetivo, fuente = G.PJ.fuente, mias = G.Ventas.De, ajena = G.ZonaAjena, tiempo = G.Ventas.Tiempo, salida = G.Ventas.Salida,
		mision = function(id) return G.Juego.Mision(id, P) end, consumo = function(id) return G.Juego.Consumo(id, P) end, encargo = function(id) return G.DeEncargo(id, P) end, paraque = G.Juego.ParaQue,
		escaneo = function(id)
			local e = precios[id]
			if e then return e[1], e[2], e[4], e[5] end
		end })
	R.precios, R.dias = precios, dias
	R.equipo = G.CalcularMejoras(P, pausa)
	G.Extras.Reservar(R)
	G.Cajones.Reservar(R)
	R.juntar, R.fabricar = juntar(R), fabricar(R)
	R.porId, R.porClave = {}, {}
	for _, o in ipairs(R.items) do
		if o.act ~= "" then
			R.porClave[R.clave(o)] = o
			R.porId[o.id] = R.porId[o.id] or o
		end
	end
	-- La única decisión sobre un objeto. Todas las páginas y el cartel preguntan acá, así no se contradicen.
	function R.De(id, link)
		local var = link and G.Juego.Variante(link)
		return var and R.porClave[id .. ":" .. var] or not var and R.porId[id] or nil
	end
	-- las rutas se calculan al pedirlas y se guardan hasta la próxima cuenta
	local rutas = {}
	local corre = pausa -- mientras dura esta cuenta, también las rutas descansan entre cuadro y cuadro; después las pide una página y salen de una vez
	function R.Ruta(p, hasta, modo, fijo, pocas)
		if pocas == nil then pocas = G.PJ.pocas[p] or "igual" end
		local k = p .. hasta .. modo .. (fijo and "f" or tostring(pocas))
		if not (R.P.prof[p] and R.deProf[p]) then return { pasos = {}, compras = {}, total = 0, recetas = 0, limpio = 0, llega = hasta, veces = 0, verdes = 0 } end
		rutas[k] = rutas[k] or R.camino(p, hasta, 40, { modo = modo, fuente = G.PJ.fuente, fijo = fijo, pocas = pocas, pausa = corre })
		return rutas[k]
	end
	function R.OlvidarRutas() rutas = {} end
	R.prof = profesiones(R)
	R.plan, R.suma = plan(R, R.prof)
	R.total = 0
	for _, v in pairs(R.suma) do R.total = R.total + v end
	corre = nil
	return R
end

cuadro:SetScript("OnUpdate", function(self)
	local abierto = G.Libro.Abierto()
	if G.R and not abierto and InCombatLockdown() then return end -- en combate y con el libro cerrado espera, igual que una cuenta que todavía no empezó
	limite = debugprofilestop() + (abierto and (G.R and MILISEGUNDOS or 25) or G.R and CERRADO or MILISEGUNDOS) -- con el libro abierto y todavía vacío, se apura
	local ok, r = coroutine.resume(trabajo)
	if ok and coroutine.status(trabajo) ~= "dead" then return end
	self:Hide()
	trabajo = nil
	if ok then
		G.R, G.error = r, nil
		G.Extras.RepasarMarcas()
		G.Marcas.Revisar()
		G.Ventas.Seguir(r)
	else
		G.error = tostring(r)
		G.Reporte.Falla("Cuentas", r)
	end
	G.Libro.Refrescar(true)
	if G.sucio then G.Pedir() end
end)

-- Cambia una regla y rehace las cuentas. Todas se recuerdan, menos de dónde salís: esa vuelve a donde estés.
function G.Ajustar(k, v)
	G.AJUSTES[k] = v
	if k ~= "salgo" then G.DB.ajustes[k] = v end
	G.Libro.Refrescar()
	G.Pedir()
end

-- Pide rehacer las cuentas. Muchos avisos juntos (abrir una bolsa, lotear) cuentan como uno.
local esperando
function G.Pedir(demora)
	G.sucio = true
	if esperando or trabajo then return end
	esperando = true
	C_Timer.After(demora or (G.Libro.Abierto() and 0.3 or 4), function()
		esperando = false
		if InCombatLockdown() and not G.Libro.Abierto() then return end -- sigue pendiente hasta salir de combate
		G.Ya()
	end)
end
-- ¿hay cuentas en marcha o por empezar?
function G.Calculando() return trabajo ~= nil or esperando == true end
function G.Ya()
	if trabajo then
		G.sucio = true
		return
	end
	G.sucio = false
	trabajo = coroutine.create(calcular)
	cuadro:Show()
end
