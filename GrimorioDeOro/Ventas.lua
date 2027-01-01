-- Aprende de tus ventas: anota lo que publicás y, cuando sacás el correo de la subasta, qué se vendió, a cuánto y cuánto tardó.
-- Solo mira lo que hacés vos en la subasta y en el correo; no publica ni saca nada.
local _, G = ...
local V = {}
G.Ventas = V
local visible = G.Juego.visible
local DIAS_CORREO, MAX_PUBLICADO, MAX_ITEMS = 30, 200, 600
local RECIBOS, VIEJO, MAX_BALANZA = 3, 30, 200 -- cuántas ventas hacen falta para corregir un precio; pasado un mes ya no cuentan

local function libro()
	G.PJ.ventas = G.PJ.ventas or {}
	G.PJ.publicado = G.PJ.publicado or {}
	return G.PJ.ventas, G.PJ.publicado
end
local function ficha(id)
	local T = libro()
	if not T[id] then
		-- no crece para siempre: sale lo que hace más que no se vende
		local n, viejo = 0, nil
		for k, e in pairs(T) do
			n = n + 1
			if not viejo or e.ultima < T[viejo].ultima then viejo = k end
		end
		if n >= MAX_ITEMS then T[viejo] = nil end
		T[id] = { n = 0, u = 0, cobre = 0, vencidas = 0, horas = 0, con = 0, ultima = 0 }
	end
	return T[id]
end

-- ---- lo que publicás
-- el precio que el libro te estaba diciendo, si te aconsejaba venderlo en la subasta. Sin consejo no hay nada que comparar
local function dicho(id)
	local o = G.R and G.R.porId and G.R.porId[id]
	if not o or o.act ~= "Subasta" or o.var then return end
	local p = o.solo or o.precio
	return p and p > 0 and math.floor(p * 100 + 0.5) or nil
end
local function publicar(lugar, cuantos, precio)
	local ok, id = pcall(C_Item.GetItemID, lugar)
	id, cuantos, precio = ok and visible(id), visible(cuantos), visible(precio)
	if type(id) ~= "number" then return end
	local _, P = libro()
	P[#P + 1] = { id = id, nombre = (G.Juego.Ficha(id)), q = type(cuantos) == "number" and cuantos or 1, precio = type(precio) == "number" and precio or 0, hora = time(), dije = dicho(id) }
	while #P > MAX_PUBLICADO or P[1] and time() - P[1].hora > 35 * 86400 do table.remove(P, 1) end
end

-- ---- el correo
local function numero(nombre)
	local _, P = libro()
	for k = #P, 1, -1 do if P[k].nombre == nombre then return P[k].id end end
	local ok, id = pcall(C_Item.GetItemInfoInstant, nombre)
	id = ok and visible(id)
	if type(id) == "number" then return id end
	for _, q in ipairs(G.R and G.R.Q or {}) do if q.nombre == nombre then return q.id end end
end
-- Saca de la lista de publicados lo que ya terminó y dice cuándo lo habías puesto, y a cuánto te lo había dicho.
local function sacar(id, cuantos)
	local _, P = libro()
	for k, p in ipairs(P) do
		if p.id == id then
			p.q = p.q - cuantos
			if p.q <= 0 then table.remove(P, k) end
			return p.hora, p.dije
		end
	end
end
local ultimo = {}
function V.Correo(k)
	local ok = pcall(function()
		local _, _, _, asunto, plata, _, quedan = GetInboxHeaderInfo(k)
		asunto, plata, quedan = visible(asunto), visible(plata) or 0, visible(quedan)
		-- tocar dos veces la misma carta no cuenta dos veces
		local marca = tostring(k) .. tostring(asunto) .. plata .. tostring(quedan)
		if ultimo.marca == marca and GetTime() - ultimo.hora < 5 then return end
		local tipo, objeto, _, total, _, _, _, _, _, _, cuantos = GetInboxInvoiceInfo(k)
		tipo, objeto, total, cuantos = visible(tipo), visible(objeto), visible(total), visible(cuantos)
		local llego = type(quedan) == "number" and time() - math.max(0, DIAS_CORREO - quedan) * 86400 or time()
		if tipo == "seller" and objeto and plata > 0 then
			local id = numero(objeto)
			if not id then return end
			ultimo.marca, ultimo.hora = marca, GetTime()
			cuantos = type(cuantos) == "number" and cuantos > 0 and cuantos or 1
			local e = ficha(id)
			e.n, e.u, e.cobre, e.ultima = e.n + 1, e.u + cuantos, e.cobre + (type(total) == "number" and total > 0 and total or plata), time()
			local cobre = type(total) == "number" and total > 0 and total or plata
			-- las tres últimas, cada una con su precio por unidad: son "Tus recibos"
			e.r = e.r or {}
			table.insert(e.r, { cobre / cuantos, cuantos, llego })
			while #e.r > RECIBOS do table.remove(e.r, 1) end
			local puesto, dije = sacar(id, cuantos)
			if type(dije) == "number" then
				local B = G.PJ.balanza or {}
				G.PJ.balanza = B
				B[#B + 1] = { id = id, nombre = objeto, q = cuantos, dije = dije * cuantos, cobre = cobre, hora = llego }
				while #B > MAX_BALANZA do table.remove(B, 1) end
			end
			if puesto and llego >= puesto then e.horas, e.con = e.horas + (llego - puesto) / 3600, e.con + 1 end
			G.Pedir()
			return
		end
		-- la que vuelve sin venderse
		local molde = AUCTION_EXPIRED_MAIL_SUBJECT or ERR_AUCTION_EXPIRED_S
		local nombre = not tipo and molde and asunto and asunto:match("^" .. molde:gsub("([%-%.%+%(%)%[%]%?%*%^%$])", "%%%1"):gsub("%%s", "(.+)") .. "$")
		local id = nombre and numero(nombre:gsub("%s*%(%d+%)$", ""))
		if not id then return end
		ultimo.marca, ultimo.hora = marca, GetTime()
		local e = ficha(id)
		e.vencidas, e.ultima = e.vencidas + 1, time()
		sacar(id, tonumber(nombre:match("%((%d+)%)$")) or 1)
		G.Pedir()
	end)
	return ok
end

-- ---- cómo terminan las ofertas que te muestro: si de verdad volvieron a su precio. Desde la 0.17 se ve en "Si me hubieras hecho caso".
-- Cada una: id; h, la hora del escaneo en que apareció; F, a cuánto estaba; G, su precio normal; mx, hasta cuánto pagarla; q, cuántas; y v, lo que pasó después: { horas, precio }, con 0 si no había ninguna a la venta.
local DIAS_OFERTA, MAX_OFERTAS, CADA = 14, 150, 12
local function numeros(T, ...)
	for k = 1, select("#", ...) do
		local v = T[select(k, ...)]
		if type(v) ~= "number" or v ~= v then return false end
	end
	return true
end
function V.SanarOfertas()
	local L = G.PJ.ofertas
	if not L then return end
	local B = {}
	for _, o in ipairs(L) do
		if type(o) == "table" and type(o.v) == "table" and numeros(o, "id", "h", "F", "G", "mx", "q") then
			local W = {}
			for _, x in ipairs(o.v) do if type(x) == "table" and numeros(x, 1, 2) then W[#W + 1] = x end end
			o.v = W
			B[#B + 1] = o
		end
	end
	G.PJ.ofertas = B
end
local function anotar(R)
	local h = G.Juego.HoraEscaneo()
	if not R.dias or type(h) ~= "number" then return end
	local L, porId, abierta = G.PJ.ofertas or {}, {}, {}
	for _, q in ipairs(R.Q) do porId[q.id] = q end
	for _, o in ipairs(L) do
		local horas = math.floor((h - o.h) / 360) / 10
		if horas <= DIAS_OFERTA * 24 then
			abierta[o.id] = true
			local u, q = o.v[#o.v], porId[o.id]
			if q and horas - (u and u[1] or 0) >= CADA then o.v[#o.v + 1] = { horas, q.F } end
		end
	end
	for _, q in ipairs(R.Q) do
		if q.of > 0 and q.hasta >= 1 and not abierta[q.id] then
			L[#L + 1], abierta[q.id] = { id = q.id, h = h, F = q.F, G = q.G, mx = q.mx, q = q.hasta, v = {} }, true
		end
	end
	while #L > MAX_OFERTAS do table.remove(L, 1) end
	G.PJ.ofertas = L[1] and L or nil
end
function V.Seguir(R)
	local ok, e = pcall(anotar, R)
	if not ok then G.Reporte.Falla("Ofertas", e) end
end

-- Qué habría pasado con cada una, comprando lo que decía. Si el precio volvió a subir (al menos al 90% de lo normal), se vendía ahí, sin contar más que lo normal.
-- Si en tres días no volvió, se vendía al último precio visto: puede dejar algo o perder. Antes de tres días todavía no se sabe. Un 0 es que no había ninguna: no dice nada.
-- Confío en mis consejos con diez terminados y al menos 7 de cada 10 que dejan ganancia.
local ESPERA_OFERTA, HACEN_FALTA, DE_CADA_DIEZ = 72, 10, 7
function V.Acierto()
	local T, E, bien = {}, {}, 0
	for _, o in ipairs(G.PJ.ofertas or {}) do
		local sale, ultimo, horas = nil, nil, 0
		for _, x in ipairs(o.v) do
			if x[2] > 0 then
				ultimo, horas = x[2], x[1]
				if x[2] >= 0.9 * o.G then sale = math.min(x[2], o.G) break end
			end
		end
		sale = sale or horas >= ESPERA_OFERTA and ultimo or nil
		local e = { id = o.id, F = o.F, q = o.q, sale = sale }
		if sale then
			e.gana = (sale * 0.95 - o.F) * o.q
			if e.gana > 0 then bien = bien + 1 end
			T[#T + 1] = e
		else E[#E + 1] = e end
	end
	local n = #T
	return { hechas = T, esperan = E, n = n, bien = bien, faltan = HACEN_FALTA, probando = n < HACEN_FALTA, confio = n >= HACEN_FALTA and bien * 10 >= n * DE_CADA_DIEZ }
end

-- ---- "Tus recibos": tus últimas ventas de un objeto, de la más vieja a la más nueva: { cobre por unidad, cuántas, cuándo }
function V.Recibos(id)
	local e, T = G.PJ.ventas and G.PJ.ventas[id], {}
	for _, r in ipairs(e and e.r or {}) do if time() - r[3] < VIEJO * 86400 then T[#T + 1] = r end end
	return T
end
V.PIDE = RECIBOS
-- ---- la balanza del Diario: lo que te dije y lo que cobraste, junto por objeto, de los días elegidos. Acierto si quedó a un 15% o menos
local CERCA = 0.15
function V.Acerte(dije, cobre) return dije > 0 and math.abs(cobre / dije - 1) <= CERCA end
function V.Balanza(de, a) -- días, como "2026-12-30"
	local T, por, dije, cobre, bien = {}, {}, 0, 0, 0
	for _, b in ipairs(G.PJ.balanza or {}) do
		local dia = date("%Y-%m-%d", b.hora)
		if dia >= de and dia <= a then
			local e = por[b.id]
			if not e then
				e = { id = b.id, nombre = b.nombre, q = 0, dije = 0, cobre = 0, hora = 0 }
				por[b.id], T[#T + 1] = e, e
			end
			e.q, e.dije, e.cobre, e.hora = e.q + b.q, e.dije + b.dije, e.cobre + b.cobre, math.max(e.hora, b.hora)
			dije, cobre = dije + b.dije, cobre + b.cobre
		end
	end
	for _, e in ipairs(T) do
		e.bien = V.Acerte(e.dije, e.cobre)
		if e.bien then bien = bien + 1 end
	end
	table.sort(T, function(a, b) if a.hora ~= b.hora then return a.hora > b.hora end return a.id < b.id end)
	return { L = T, dije = dije, cobre = cobre, bien = bien, n = #T }
end
-- al entrar al juego: de un archivo dañado se saca solo lo que no se entiende
function V.Sanar()
	if type(G.PJ.ventas) ~= "table" then G.PJ.ventas = nil end
	for id, e in pairs(G.PJ.ventas or {}) do
		if type(e) ~= "table" or not numeros(e, "n", "u", "cobre", "vencidas", "horas", "con", "ultima") then G.PJ.ventas[id] = nil
		elseif e.r ~= nil then
			local B = {}
			for _, r in ipairs(type(e.r) == "table" and e.r or {}) do if type(r) == "table" and numeros(r, 1, 2, 3) and r[1] > 0 then B[#B + 1] = r end end
			while #B > RECIBOS do table.remove(B, 1) end
			e.r = B[1] and B or nil
		end
	end
	local B = {}
	for _, b in ipairs(type(G.PJ.balanza) == "table" and G.PJ.balanza or {}) do
		if type(b) == "table" and type(b.nombre) == "string" and numeros(b, "id", "q", "dije", "cobre", "hora") then B[#B + 1] = b end
	end
	G.PJ.balanza = B[1] and B or nil
end

-- ---- lo que ya sé de un objeto: ventas, cuántas volvieron, horas por venta y precio medio en platas
function V.De(id)
	local e = G.PJ.ventas and G.PJ.ventas[id]
	if not e or e.n + e.vencidas == 0 then return end
	local T, media = V.Recibos(id), nil
	if #T >= RECIBOS then
		media = 0
		for _, r in ipairs(T) do media = media + r[1] / #T / 100 end
	end
	return { media = media, n = e.n, u = e.u, vencidas = e.vencidas, horas = e.con > 0 and e.horas / e.con or nil, precio = e.u > 0 and e.cobre / e.u / 100 or nil, ultima = e.ultima }
end
function V.Tiempo(h) return h < 1.5 and "una hora" or h < 36 and math.floor(h + 0.5) .. " horas" or math.floor(h / 24 + 0.5) .. " días" end

-- ---- qué tan seguido se vende: 3 rápido, 2 de a poco, 1 casi nada o no se sabe.
-- El dato general es la foto de TradeSkillMaster de todas las subastas juntas: no es la tuya, y envejece. Lo que vendiste vos pesa más.
-- Cambiar esta fecha cada vez que se bajan de nuevo las ventas de Datos.lua: es la única.
V.FOTO = time({ year = 2026, month = 12, day = 23, hour = 12 })
function V.Edad() return math.max(0, math.floor((time() - V.FOTO) / 86400)) end
function V.Fecha() return date("%d/%m", V.FOTO) end

-- ---- TradeSkillMaster, si lo tenés: su aplicación trae estos mismos datos más nuevos, y el libro los toma de ahí con su función pública.
local QUE = { "DBRegionSaleAvg", "DBRegionSaleRate", "DBRegionSoldPerDay" }
local function leer(que, id)
	local ok, v = pcall(TSM_API.GetCustomPriceValue, que, "i:" .. id)
	return ok and type(v) == "number" and v or nil
end
-- La unidad de cada número (entero o en milésimos) no está documentada: se saca comparando con la foto. Si no se parece, no se usa.
local function escala(que, k, ids)
	local C = {}
	for _, id in ipairs(ids) do
		local v, foto = leer(que, id), tonumber(G.Base.region[id][k])
		if v and v > 0 and foto and foto > 0 then C[#C + 1] = v / foto end
	end
	if #C < 20 then return end
	table.sort(C)
	local m = C[math.ceil(#C / 2)]
	return m > 0.2 and m < 5 and 1 or m > 200 and m < 5000 and 1000 or nil
end
function V.DeTSM()
	if not (TSM_API and TSM_API.GetCustomPriceValue) then return end
	local base, ids, muestra = G.Base.region, {}, {}
	for id in pairs(base) do ids[#ids + 1] = id end
	table.sort(ids)
	-- las que más se venden: son las que seguro tienen dato
	for _, id in ipairs(ids) do if (tonumber(base[id][3]) or 0) >= 100 and #muestra < 120 then muestra[#muestra + 1] = id end end
	local F = {}
	for k, que in ipairs(QUE) do F[k] = escala(que, k, muestra) end
	V.medida = { F[1] or 0, F[2] or 0, F[3] or 0, #muestra } -- para la autoprueba: qué se entendió de TSM
	if not (F[1] and F[2] and F[3]) then return end
	-- TSM no dice de cuándo es el dato: anoto el día en que lo vi cambiar
	local huella = 0
	for n, id in ipairs(muestra) do huella = (huella * 31 + math.floor((leer(QUE[1], id) or 0) + n)) % 2147483647 end
	local era = G.DB.tsm
	if not era or era.huella ~= huella then G.DB.tsm = { huella = huella, hora = time() } end
	-- de a poco, para que el juego no se trabe
	local k = 0
	local function seguir()
		local fin = GetTimePreciseSec() + 0.004
		while k < #ids and GetTimePreciseSec() < fin do
			k = k + 1
			local r, a, b, c = base[ids[k]], leer(QUE[1], ids[k]), leer(QUE[2], ids[k]), leer(QUE[3], ids[k])
			if a then r[1] = a / F[1] end
			if b then r[2] = b / F[2] end
			if c then r[3] = c / F[3] end
		end
		if k < #ids then return C_Timer.After(0, seguir) end
		V.tsm, V.FOTO = true, G.DB.tsm.hora
		G.Idioma.Olvidar()
		G.Pedir()
	end
	seguir()
end
-- cuántas publicar por vez: hasta el 5% de lo que se vende por día, para que salgan sin bajar el precio
function V.PorVez(o)
	local n = math.max(1, math.floor(0.05 * (o.rot or 0)))
	return V.Salida(o.sr, o.rot, o.pq and o.pq.mias) == 3 and n or math.min(20, n)
end
V.CARTEL = { "Probá con 1", "De a poco", "Sale rápido" }
function V.Salida(sr, rot, mias)
	sr, rot = sr or 0, rot or 0
	local n = sr >= 0.4 and rot >= 50 and 3 or (sr >= 0.2 or sr == 0) and rot >= 10 and 2 or 1
	local dias = V.Edad()
	if dias > 120 then n = 1 elseif dias > 45 then n = math.min(n, 2) end -- una foto vieja ya no asegura nada
	if mias then
		if mias.vencidas >= 2 and mias.vencidas > mias.n then return 1
		elseif mias.n >= 3 and mias.n >= 2 * mias.vencidas then return (mias.horas or 0) <= 36 and 3 or 2
		elseif mias.n >= 1 and mias.n >= mias.vencidas then n = math.max(n, 2)
		elseif mias.vencidas > mias.n then n = math.min(n, 2) end
	end
	return n
end

function V.Conectar()
	if C_AuctionHouse and C_AuctionHouse.PostItem then
		hooksecurefunc(C_AuctionHouse, "PostItem", function(lugar, _, cuantos, puja, compra) publicar(lugar, cuantos, compra or puja) end)
		hooksecurefunc(C_AuctionHouse, "PostCommodity", function(lugar, _, cuantos, precio) publicar(lugar, cuantos, precio) end)
	end
	if TakeInboxMoney then hooksecurefunc("TakeInboxMoney", V.Correo) end
	if AutoLootMailItem then hooksecurefunc("AutoLootMailItem", V.Correo) end
	if TakeInboxItem then hooksecurefunc("TakeInboxItem", V.Correo) end
end
