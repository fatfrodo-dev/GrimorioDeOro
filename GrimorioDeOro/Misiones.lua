-- Las misiones que dan equipo, paso por paso: qué hay que hacer en cada uno, adónde ir y cuáles ya hiciste. Los datos están en Series.lua.
local _, G = ...
local S = {}
G.Misiones = S
local visible = G.Juego.visible
local RAZA = { Human = 1, Orc = 2, Dwarf = 3, NightElf = 4, Scourge = 5, Tauren = 6, Gnome = 7, Troll = 8 }
local CLASES = { "guerrero", "paladín", "cazador", "pícaro", "sacerdote", nil, "chamán", "mago", "brujo", nil, "druida" }
local NUMERO = { "una", "dos", "tres", "cuatro", "cinco", "seis" }

local yo
local function mio()
	if not yo then
		local _, clase, c = UnitClass("player")
		local _, raza, r = UnitRace("player")
		for k, f in pairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "", "SHAMAN", "MAGE", "WARLOCK", "", "DRUID" }) do if f == clase then c = k end end
		yo = { horda = G.esHorda, clase = tonumber(c), raza = RAZA[raza] or tonumber(r) }
	end
	return yo
end
local function si(cual, id)
	local f = C_QuestLog and C_QuestLog[cual]
	if not f then return false end
	local ok, v = pcall(f, id)
	return ok and visible(v) == true
end
local function hecha(id) return si("IsQuestFlaggedCompleted", id) end
-- 1 en curso, 2 lista para entregar, 3 la podés tomar, 4 pide más nivel, 5 hecha, 6 pide la anterior: los mismos números que las misiones de las mazmorras
local function estado(p, primera)
	if hecha(p.id) then return 5 end
	if si("IsOnQuest", p.id) then return si("ReadyForTurnIn", p.id) and 2 or 1 end
	if not primera then return 6 end
	return (p.desde or 0) > (visible(UnitLevel("player")) or 1) and 4 or 3
end

-- ---- quién y dónde
local function zonaDe(mapa) local i = C_Map.GetMapInfo(mapa) return i and i.name end
local function objeto(clave) return clave and clave:sub(1, 1) == "i" and tonumber(clave:sub(2)) or nil end
-- { nombre, zona, x, y, mapa, muchos, mazmorra }. cual: la clave de una criatura o de algo que está en el mundo
local memo = {}
local function quien(clave)
	if memo[clave] ~= nil then return memo[clave] or nil end
	local q = clave and G.QuienDe(clave)
	if not q then memo[clave or 0] = false return end
	local l = q.lugares[1]
	local r = { clave = clave, nombre = (G.Quien and G.Quien(q.nombre) or q.nombre):gsub("%s+", " "), cosa = clave:sub(1, 1) == "o", mazmorra = q.mazmorra, segura = q.segura }
	if l and zonaDe(l.mapa) then r.mapa, r.x, r.y, r.zona, r.muchos = l.mapa, l.x, l.y, zonaDe(l.mapa), l.n > 1 end
	memo[clave] = r
	return r
end
-- ", en Costa Oscura (56, 26)". corto: sin los números
local function en(q, corto)
	if q.mazmorra then local m = G.Mazmorras.De(q.mazmorra) return ", dentro de " .. (m and m.nombre or q.mazmorra) end
	if not q.zona then return "" end
	return ", en " .. q.zona .. (not corto and not q.muchos and string.format(" (%.0f, %.0f)", q.x, q.y) or "")
end
local function lugar(q, icono)
	if not (q and q.x) then return end
	-- lo que está repartido por la zona se marca entero, si el libro sabe por dónde anda
	local l = q.muchos and G.DondeVive(q.nombre, q.zona) or { quien = q.nombre, zona = q.zona, mapa = q.mapa, x = q.x, y = q.y }
	l.icono = icono
	return l
end
local function nombreObjeto(id) return id and G.Juego.Ficha(id) or nil end

-- de varios que hacen lo mismo, el primero al que podés ir: muchas misiones las da alguien de cada facción, cada uno en su capital. Lo segundo: no hay ninguno
local CAPITAL = { [1453] = "A", [1455] = "A", [1457] = "A", [1454] = "H", [1456] = "H", [1458] = "H" }
local function ajeno(clave)
	local q = clave and G.QuienDe(clave)
	if not q or #q.lugares == 0 then return false end
	for _, l in ipairs(q.lugares) do if CAPITAL[l.mapa] ~= (G.esHorda and "A" or "H") then return false end end
	return true
end
local function elegir(L)
	for k, e in ipairs(L) do
		local c = type(e) == "table" and e.que or type(e) == "string" and e
		if not c or not ajeno(c) then return e, false end
	end
	return L[1], #L > 0
end
-- ¿la da o la recibe solo alguien de una capital de la otra facción? Los datos no siempre dicen de quién es
function S.DeOtra(id)
	local p = id and G.PasoDe(id)
	if not p then return false end
	local _, a = elegir(p.da)
	local _, b = elegir(p.recibe)
	return a or b
end
-- quién la da: el texto entero, el corto, y quién es
local function alTomar(p, corto)
	local e = elegir(p.da)
	if not e then return "No sé quién la da.", nil end
	if e.lugar then return "Se toma en " .. (zonaDe(e.lugar.mapa) or "un lugar que no conozco") .. ".", nil end
	local id = objeto(e.que)
	if id then
		local q = e.de[1] and quien((elegir(e.de)))
		return "La empieza un objeto" .. (nombreObjeto(id) and " (" .. nombreObjeto(id) .. ")" or "") .. (q and (q.cosa and " que está en " or " que suelta ") .. q.nombre .. en(q, corto) .. "." or ". No sé de dónde sale."), q
	end
	local q = quien(e.que)
	if not q then return "No sé quién la da.", nil end
	return (q.cosa and "Tocá " or "Hablá con ") .. q.nombre .. en(q, corto) .. ".", q
end
-- en qué zona o mazmorra está quien la da
function S.DondeSeToma(id)
	local p = id and G.PasoDe(id)
	local _, q = nil, nil
	if p then _, q = alTomar(p) end
	local m = q and q.mazmorra and G.Mazmorras.De(q.mazmorra)
	return m and m.nombre or q and q.zona or nil
end
local function alEntregar(p, corto)
	local e = elegir(p.recibe)
	local q = e and e.que and not objeto(e.que) and quien(e.que)
	if not q then return "No sé a quién se entrega.", nil end
	return (q.cosa and "Terminala en " or "Entregala a ") .. q.nombre .. en(q, corto) .. ".", q
end
-- qué pide: cada cosa en una frase, y el primer lugar que se conoce
local function alHacer(p)
	local T, donde, maz = {}, nil, nil
	for _, e in ipairs(p.hacer) do
		if e.lugar then
			local z = zonaDe(e.lugar.mapa)
			if z then
				T[#T + 1] = string.format("Andá a %s (%.0f, %.0f)", z, e.lugar.x, e.lugar.y)
				donde = donde or { nombre = p.nombre, zona = z, mapa = e.lugar.mapa, x = e.lugar.x, y = e.lugar.y }
			end
		elseif e.que and e.como ~= "te lo dan" then
			local id = objeto(e.que)
			local q = quien(id and elegir(e.de) or not id and e.que or "")
			local n = id and nombreObjeto(id)
			local s
			if not id then s = q and (q.cosa and "Buscá " or "Buscá a ") .. q.nombre .. en(q, true)
			elseif e.como == "comprar" then s = "Comprá " .. (n or "lo que pide") .. (q and " a " .. q.nombre .. en(q, true) or "")
			elseif e.como == "fabricar" then s = "Conseguí " .. (n or "lo que pide") .. ": se fabrica"
			elseif e.como == "no se sabe" or not q then s = "Conseguí " .. (n or "lo que pide") .. ": no sé de dónde sale"
			else s = "Juntá " .. (n or "lo que pide") .. (q.cosa and ": está en " or ": sale de ") .. q.nombre .. en(q, true) end
			if s then T[#T + 1] = s end
			if q then donde, maz = donde or q.x and q or nil, maz or q.mazmorra end
		end
	end
	return T, donde, maz
end

-- cómo va una misión: 1 en curso, 2 lista para entregar, 3 se puede tomar, 4 falta nivel, 5 hecha
function S.Como(id)
	return id and estado(G.PasoDe(id) or { id = id }, true)
end
-- La serie entera hasta la misión que da el premio. Devuelve { pasos = { { p, n, estado } }, hechas, faltan, toca = el que sigue }, o nada si no la conoce
function S.De(id)
	if not (id and G.PasoDe(id)) then return end
	local L, faltan = G.Serie(id, mio(), hecha)
	local r = { id = id, pasos = {}, faltan = faltan, hechas = #L - faltan }
	for k, x in ipairs(L) do
		local e = estado(x.paso, not r.toca)
		r.pasos[k] = { p = x.paso, n = k, estado = e, de = r }
		if e ~= 5 and not r.toca then r.toca = r.pasos[k] end
	end
	return r
end
-- Lo que se escribe de un paso: { textos, notas, lugar, mazmorra }
function S.Paso(x)
	local p, e = x.p, x.estado
	local toma, da = alTomar(p)
	local tomaCorto = alTomar(p, true)
	local entrega, recibe = alEntregar(p)
	local hacer, donde, maz = alHacer(p)
	local mismo = da and recibe and da.clave == recibe.clave
	local hacerTodo = #hacer > 0 and table.concat(hacer, ". ") .. "." or ""
	local uno = #hacer > 0 and hacer[1] .. (#hacer > 1 and ", y " .. (#hacer - 1) .. " más." or ".") or nil
	local r = { notas = {} }
	if e == 5 then r.textos = { "Ya la hiciste." }
	elseif e == 2 then
		r.textos = { "Lista. " .. entrega, "Lista. " .. (alEntregar(p, true)) }
		r.lugar = lugar(recibe, "Interface\\AddOns\\GrimorioDeOro\\Arte\\MisionEntrega.tga")
	elseif e == 1 then
		local despues = " " .. (mismo and "Después volvé con " .. recibe.nombre .. "." or entrega)
		r.textos = { "En curso. " .. (hacerTodo ~= "" and hacerTodo .. despues or entrega), uno and "En curso. " .. uno .. despues or nil }
		if uno then r.textos[#r.textos + 1] = "En curso. " .. uno end
		r.textos[#r.textos + 1] = "En curso. " .. (alEntregar(p, true))
		r.lugar = donde and lugar(donde, "Interface\\AddOns\\GrimorioDeOro\\Arte\\MisionEntrega.tga") or not maz and lugar(recibe, "Interface\\AddOns\\GrimorioDeOro\\Arte\\MisionEntrega.tga") or nil
	else
		local nivel = e == 4 and " Desde el nivel " .. p.desde .. "." or ""
		local fin = not mismo and recibe and " " .. entrega or ""
		r.textos = { toma .. nivel .. (hacerTodo ~= "" and " " .. hacerTodo or fin) }
		if uno and #hacer > 1 then r.textos[2] = toma .. nivel .. " " .. uno end
		-- antes de callar qué hay que hacer, se acorta quién la da
		if uno and da and da.zona and not objeto(p.da[1].que) then
			r.textos[#r.textos + 1] = da.nombre .. ", " .. da.zona .. "." .. nivel .. " " .. hacerTodo
			if #hacer > 1 then r.textos[#r.textos + 1] = da.nombre .. ", " .. da.zona .. "." .. nivel .. " " .. uno end
			r.textos[#r.textos + 1] = da.nombre .. ", " .. da.zona .. "." .. nivel .. " " .. uno:gsub(", en [^,]-([,%.])", "%1", 1)
		end
		r.textos[#r.textos + 1] = toma .. nivel
		r.textos[#r.textos + 1] = tomaCorto .. nivel
		r.lugar = lugar(da, "Interface\\AddOns\\GrimorioDeOro\\Arte\\Mision.tga")
	end
	G.Marcas.Que(r.lugar, "q:" .. p.id .. ":" .. e, e == 2 and "entregar" or e == 1 and "hacer" or "tomar", p.nombre)
	r.mazmorra = maz or da and da.mazmorra or recibe and recibe.mazmorra or nil
	-- entero, al pasar el cursor
	local N = r.notas
	if e ~= 5 then
		N[#N + 1] = toma
		for _, s in ipairs(hacer) do N[#N + 1] = s .. "." end
		N[#N + 1] = mismo and "Se entrega ahí mismo." or entrega
		if (p.desde or 0) > 1 then N[#N + 1] = "Se toma desde el nivel " .. p.desde .. "." end
		if p.senas:find("e", 1, true) then N[#N + 1] = "Solo se puede hacer durante un evento del juego." end
	end
	if p.duda then N[#N + 1] = "No es seguro que vaya en este orden: mis fuentes no coinciden." elseif p.senas:find("1", 1, true) then N[#N + 1] = "La conozco por una sola fuente." end
	return r
end
-- ¿Hace falta una banda que todavía no abrió? Solo si lo que pide no sale de ningún otro lado
local cerrada = {}
function S.Cerrada(id)
	if cerrada[id] ~= nil then return cerrada[id] or nil end
	cerrada[id] = false
	local visto = {}
	local function mirar(q)
		local p = not visto[q] and G.PasoDe(q)
		visto[q] = true
		if not p then return end
		for _, L in ipairs({ p.da, p.hacer, p.recibe }) do
			for _, e in ipairs(L) do
				local cual, abierta
				for _, c in ipairs(e.que and objeto(e.que) and e.de or { e.que }) do
					local x = G.QuienDe(c)
					if x and x.mazmorra and G.Cerrada(x.mazmorra) and #x.lugares == 0 then cual = x.mazmorra else abierta = true end
				end
				if cual and not abierta then return cual end
			end
		end
		if p.todas or #p.antes == 1 then for _, a in ipairs(p.antes) do local c = mirar(a) if c then return c end end end
	end
	cerrada[id] = mirar(id) or false
	return cerrada[id] or nil
end
-- La mazmorra adonde lleva la serie: la del primer paso que te falta y pasa adentro de una
function S.Mazmorra(id)
	local s = S.De(id)
	for _, x in ipairs(s and s.pasos or {}) do
		if x.estado ~= 5 then
			local m = S.Paso(x).mazmorra
			m = m and G.Mazmorras.De(m)
			if m then return m end
		end
	end
end
-- "Son 6 misiones y no hiciste ninguna."
function S.Cuantas(s)
	local n = #s.pasos
	if n == 1 then local e = s.pasos[1].estado return e == 1 and "La tenés en curso." or e == 2 and "Ya la terminaste: entregala." or "No la hiciste todavía." end
	if s.faltan == 1 then local e = s.pasos[n].estado return "Es la última de " .. n .. " misiones" .. (e == 1 and ", y la tenés en curso." or e == 2 and ". Ya la terminaste: entregala." or ".") end
	return "Son " .. n .. " misiones" .. (s.hechas == 0 and " y no hiciste ninguna." or " y hiciste " .. (NUMERO[s.hechas] or s.hechas) .. ".")
end
-- "Solo para paladín."
function S.Para(s)
	local c = s.pasos[#s.pasos].p.clases
	if not c then return "" end
	for k, n in pairs(CLASES) do if c == 2 ^ (k - 1) then return "Solo para " .. n .. ". " end end
	return ""
end
-- El recorrido, para el mapa: un punto numerado por cada lugar adonde hay que ir. Las hechas no se marcan.
function S.Recorrido(s, nombre, icono)
	local P, primero, toca = {}, nil, nil
	local function mas(q, x)
		if not (q and q.x) then return end
		for _, o in ipairs(P) do
			if o.mapa == q.mapa and math.abs(o.x - q.x) < 6 and math.abs(o.y - q.y) < 6 then
				if o.n[#o.n] ~= x.n then o.n[#o.n + 1] = x.n end
				if not o.quien:find(q.nombre, 1, true) and not o.quien:find(" y ", 1, true) then o.quien = o.quien .. " y " .. q.nombre end
				return
			end
		end
		P[#P + 1] = { n = { x.n }, mapa = q.mapa, zona = q.zona, x = q.x, y = q.y, quien = q.nombre }
		primero = primero or q
	end
	for _, x in ipairs(s.pasos) do
		if x.estado ~= 5 then
			toca = toca or x
			local _, da = alTomar(x.p)
			local _, donde = alHacer(x.p)
			local _, recibe = alEntregar(x.p)
			if x.estado ~= 1 and x.estado ~= 2 then mas(da, x) end
			if x.estado ~= 2 and donde and not (da and donde.mapa == da.mapa and math.abs(donde.x - da.x) < 12 and math.abs(donde.y - da.y) < 12) then mas(donde, x) end
			if x.n == #s.pasos or x.estado == 1 or x.estado == 2 then mas(recibe, x) end
		end
	end
	if #P == 0 then return end
	-- lo primero puede no tener un punto en el mapa: casi siempre, porque es adentro de una mazmorra
	local por = primero.zona .. "."
	if P[1].n[1] ~= toca.n then
		local m = S.Paso(toca).mazmorra
		m = m and G.Mazmorras.De(m)
		por = m and m.nombre .. ": es adentro, no está marcado acá." or nil
	end
	local van = s.hechas > 0 and "Te faltan " .. s.faltan .. " de " .. #s.pasos .. " misiones. " or #s.pasos .. " misiones. "
	return { quien = nombre, icono = "Interface\\AddOns\\GrimorioDeOro\\Arte\\Mision.tga", recorrido = P, dice = van .. (por and (s.hechas > 0 and "Seguí por " or "Empezá por ") .. por or "De la que sigue no sé el lugar.") }
end
