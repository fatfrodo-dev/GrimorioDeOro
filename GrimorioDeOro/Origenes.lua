-- Las demás formas de conseguir un objeto: pescarlo, desollar, desencantar, abrir cofres y lo que suelta cualquier criatura.
-- Los campos de G.Fuentes están explicados arriba de todo en Fuentes.lua. Lo que solo figura en WoW Classic se dice en el renglón.
local _, G = ...
G.Origenes = {}
local O = G.Origenes

-- lo que sale solo en una banda que todavía no abrió no es un lugar para mandarte
for id, f in pairs(G.Fuentes) do
	for clave, lugar in pairs({ s = 1, o = 2, p = 1 }) do
		local L = f[clave]
		for k = L and #L or 0, 1, -1 do
			if G.Cerrada(L[k][lugar]) then G.SoloCerrada[id] = G.SoloCerrada[id] or L[k][lugar] table.remove(L, k) end
		end
		if L and #L == 0 then f[clave] = nil end
	end
end

-- "Sale 5 de cada 100." El último valor dice si está contado en WoW Forever o viene de Classic; sin número, se dice que no se sabe
function O.Cada(por, forever)
	if not por or por <= 0 then return "No sé cada cuánto sale." end
	local n = por >= 1 and math.floor(por + 0.5) or nil
	if n and n >= 98 then return "Sale casi siempre." end
	if not forever then return n and "En Classic sale " .. n .. " de cada 100." or "En Classic es muy poco frecuente." end
	return n and "Sale " .. n .. " de cada 100." or "Es muy poco frecuente."
end
-- Los puntos de Desuello que pide una criatura de ese nivel
local function pideDesuello(nivel) return nivel <= 10 and 1 or nivel <= 20 and (nivel - 10) * 10 or nivel * 5 end
local function niveles(a, b) return a == b and "nivel " .. a or "nivel " .. a .. " a " .. b end
-- El mejor lugar para pescarlo: donde ya te alcanza y sale más seguido; si no te alcanza, donde pide menos
function O.Pesca(id, hab)
	local m, mv
	for _, p in ipairs(G.Fuentes[id] and G.Fuentes[id].p or {}) do
		if not G.ZonaAjena(p[1]) then
			local v = (p[3] <= hab and 1000 or 0) + p[5] - p[3] / 1000 - (hab < p[4] and p[4] - hab or 0) / 20
			if p[3] > hab then v = v - p[3] end
			if not mv or v > mv then m, mv = p, v end
		end
	end
	return m
end
local CUANDO = { i = "En Classic, solo de septiembre a marzo.", v = "En Classic, solo de marzo a septiembre.", n = "En Classic, sobre todo de noche.", d = "En Classic, sobre todo de día." }
local EVENTO = { [2] = "Festival de Invierno", [4] = "Feria de la Luna Negra" }
local CALIDAD = { [2] = "verdes", [3] = "azules", [4] = "épicas" }
local function peso(por, l) return l > 0 and 96000 or por >= 25 and 6 or por >= 8 and 40 or 80000 end

-- Suma esas formas con "mas" (la de G.Caminos). "lejos": cuántos niveles te separan de esas criaturas
function O.Sumar(id, f, L, mas, lejos)
	local R = G.R
	local prof, nivel = R.P.prof, R.P.nivel
	local function hab(p) return prof[p] and R.hab(p) end
	if f.p or f.pb or f.j and f.j[1] == "Pesca" then
		local h = hab("Pesca")
		local p, l = O.Pesca(id, h or 0), G.DondeSeJunta(id, "Pesca")
		if p then
			local lugar = p[2] ~= "" and p[2]:sub(1, 1):upper() .. p[2]:sub(2) .. ". " or ""
			local puntos = not h and "Pide " .. p[3] .. " de Pesca." or h < p[3] and "Pide " .. p[3] .. " de Pesca" .. (p[3] > 300 and " y un cebo: tenés " or " y tenés ") .. h .. "." or h < p[4] and "Ya podés, pero con menos de " .. p[4] .. " puntos algunos se escapan." or "Ya podés."
			mas("Pesca", "Pescarlo en " .. p[1], lugar .. puntos .. " " .. (CUANDO[f.ps] or O.Cada(p[5])), nil, h and h >= p[3] and (p[5] >= 25 and 6 or p[5] >= 8 and 40 or 60) or 95000)
		elseif f.pb then
			mas("Pesca", "Pescarlo en un " .. f.pb[1]:sub(1, 1):lower() .. f.pb[1]:sub(2), table.concat(f.pb, ", ", 2) .. (h and "." or ". No tenés Pesca."), nil, h and 60 or 95000)
		else
			mas("Pesca", "Pescarlo", l and "Sale en bancos de peces: mirá el mapa." or "No sé en qué aguas sale.", nil, 95000)
		end
		L[#L].lugar, L[#L].listo = l, h ~= nil and p ~= nil and h >= p[3]
	end
	if f.s then
		local h, m, mv = hab("Desuello"), nil, nil
		for _, s in ipairs(f.s) do
			if not G.ZonaAjena(s[1]) then
				local v = math.max(s[5], 0.1) / (1 + lejos(s, nivel) * 0.7) * (G.EsMazmorra[s[1]] and 0.4 or 1)
				if not mv or v > mv then m, mv = s, v end
			end
		end
		if m then
			local pide, l = f.j and f.j[1] == "Desuello" and f.j[2] or pideDesuello(m[2]), lejos(m, nivel)
			mas("Desuello", "Desollar a " .. G.Quien(m[4]), m[1] .. ", " .. niveles(m[2], m[3]) .. ". " .. (not h and "No tenés Desuello." or h < pide and "Pide unos " .. pide .. " de Desuello y tenés " .. h .. "." or O.Cada(m[5], m[6])) .. (l > 0 and nivel < m[2] and " Difícil para tu nivel." or ""), nil, (not h or h < pide) and 95000 or peso(m[5], l))
			L[#L].lugar, L[#L].listo = G.DondeVive(m[4], m[1], id, m[2], m[3], "Se desuella: "), h ~= nil and h >= pide and l == 0
		end
	end
	for k, g in ipairs(f.g or {}) do
		if k == 1 then
			local h = hab(g[1])
			mas("Juntar", (g[1] == "Minería" and "Minar " or "Cortar ") .. g[3], (not h and "No tenés " .. g[1] .. ". " or h < g[2] and "Pide " .. g[2] .. " de " .. g[1] .. " y tenés " .. h .. ". " or "") .. (g[4] >= 98 and "Sale casi siempre." or g[4] > 0 and "Sale a veces, junto con lo demás." or "No sé cada cuánto sale."), nil, h and h >= g[2] and (g[4] >= 25 and 6 or g[4] >= 8 and 40 or 80000) or 95000)
			L[#L].oficio, L[#L].lugar = g[1], G.DondeSeJunta(id, g[1])
			L[#L].listo = h ~= nil and h >= g[2]
		end
	end
	if f.x then
		local m = f.x[1]
		for _, x in ipairs(f.x) do if x[5] > m[5] then m = x end end
		local h = hab("Encantamiento")
		mas("Desencantar", "Desencantar " .. m[1] .. " " .. (CALIDAD[m[2]] or ""), "De nivel de objeto " .. m[3] .. " a " .. m[4] .. ". " .. (h and "" or "No tenés Encantamiento. ") .. O.Cada(m[5]), nil, h and 78000 or 95000)
	end
	local o = f.o and f.o[1]
	for _, x in ipairs(f.o or {}) do if G.ZonaAjena(o[2]) and not G.ZonaAjena(x[2]) then o = x end end -- uno al que puedas ir
	if o then
		local ajena = G.ZonaAjena(o[2])
		mas("Cofre", "Abrir \"" .. o[1] .. "\"", o[2] .. ". " .. (ajena and "Es zona de " .. (G.esHorda and "la Alianza" or "la Horda") .. ". " or "") .. O.Cada(o[3], true) .. (G.LugarDificil(o[2]) and " Difícil para tu nivel." or "") .. (G.EsMazmorra[o[2]] and " Es una mazmorra: andá en grupo." or ""), nil, ajena and 97000 or 81000)
	end
	for k, c in ipairs(f.c or {}) do
		if k == 1 then
			local como, quien, zona = strsplit("|", c[3])
			mas("Cofre", "Viene dentro de \"" .. c[1] .. "\"", (como == "c" and "Lo suelta " .. quien .. ", en " .. zona or como == "o" and "Sale de \"" .. quien .. "\", en " .. zona or "Se pesca en " .. zona) .. ". " .. (G.ZonaAjena(zona) and "Es zona de " .. (G.esHorda and "la Alianza" or "la Horda") .. ". " or "") .. O.Cada(c[2], true) .. (G.LugarDificil(zona) and " Difícil para tu nivel." or ""), nil, G.ZonaAjena(zona) and 97000 or 82000)
		end
	end
	if f.n then
		mas("Mercado negro", "Comprárselo al " .. f.n[1], f.n[2] .. string.format(" (%.0f, %.0f)", f.n[3], f.n[4]) .. ". Es el mercado negro: cobra mucho, comparalo antes.", nil, 83000)
		L[#L].lugar = { quien = f.n[1], zona = f.n[2], x = f.n[3], y = f.n[4] }
	end
	if f.e then mas("Evento", "Comprárselo a " .. f.e[2], "Solo durante " .. (f.e[1] == 2 and "el " or "la ") .. (EVENTO[f.e[1]] or "un evento") .. ".", nil, 98000) end
	-- lo que se fabrica con una receta que te falta, o con una profesión que no tenés
	local hecho = false
	for _, x in ipairs(L) do hecho = hecho or x.tipo == "Fabricar" end
	if not hecho then
		local r
		for _, x in ipairs(G.Base.rec) do if x.id == id and (not r or prof[x.p] and not prof[r.p]) then r = x end end
		local pieza = G.Pieza and G.Pieza(id)
		if r and prof[r.p] then
			mas("Fabricar", "Fabricarlo con " .. r.p, ("Te falta la receta: " .. O.Receta(r) .. "."):gsub("%.%.$", "."), nil, 90000, r)
		elseif r and not pieza then -- de las piezas ya lo dice G.OrigenPieza
			mas("Fabricar", "Lo fabrica " .. r.p, "Pide " .. r.learn .. (r.learn == 1 and " punto" or " puntos") .. ". Podés encargárselo a otro jugador.", nil, 90000)
		end
	end
	-- lo que puede salir de cualquiera ayuda solo cuando no hay nada mejor
	local mejor = false
	for _, x in ipairs(L) do mejor = mejor or x.tipo ~= "Subasta" end
	if f.w and not mejor then
		mas("Botín al azar", "Lo suelta cualquier criatura", "De " .. niveles(f.w[1], f.w[2]) .. ". Es muy poco frecuente: no vale la pena salir a buscarlo.", nil, 90500)
	end
end

-- Quién soltó una pieza de botín al azar, según lo que contaron otros jugadores de WoW Forever: un renglón por criatura, y cuántas más hay
function O.QuienSolto(id)
	local s, L, mia = G.Azar[id] or "", {}, 0
	for k, v, n in s:gmatch("(%d+),(%d+),(%d+)") do
		local quien, zona, a, b, t = strsplit("|", G.AzarDe[tonumber(k)])
		a, b, v, n = tonumber(a), tonumber(b), tonumber(v), tonumber(n)
		if t == (G.esHorda and "H" or "A") then mia = mia + 1 else -- una criatura de tu facción no se puede atacar
		local donde = (a > 0 and niveles(a, b) or "") .. (a > 0 and zona ~= "" and ", " or "") .. zona
		donde = donde ~= "" and donde:sub(1, 1):upper() .. donde:sub(2) .. "." or "Sin lugar conocido."
		L[#L + 1] = { tipo = "Visto", t = quien, d = donde, nota = "Jugadores de WoW Forever contaron " .. n .. (n == 1 and " y salió " or ", y salió ") .. (v == 1 and "una vez" or v .. " veces") .. "." .. (n < 50 and " Son muy pocas para sacar un porcentaje." or ""), n = v .. " de " .. n, lugar = zona ~= "" and G.DondeVive(quien, zona, id) or nil } end
	end
	return L, tonumber(s:match("%+(%d+)$")) or 0
end

local RANGO = { [4] = "amistoso", [5] = "honorable", [6] = "venerado", [7] = "exaltado" }
-- Lo que pide el vendedor además de oro, o en lugar de oro
function O.Pide(f)
	if f.f then return " Cuesta " .. f.f[1] .. " de Favor del mercader" .. (RANGO[f.f[2]] and " y pide ser " .. RANGO[f.f[2]] or "") .. "." end
	if f.r then return " Pide ser " .. RANGO[f.r[2]] .. " con " .. f.r[1] .. "." end
	return ""
end
-- De dónde sale una receta que no enseña un instructor: "la suelta Tarántula, en Vallefresno"
function O.Receta(r)
	if r.esp then return "la enseña un instructor de " .. r.esp:sub(1, 1):lower() .. r.esp:sub(2) .. ", y hace falta esa especialidad" end
	if r.favor then return "la vende " .. (r.txt:gsub("^(.-), ", "%1, en ", 1)) .. ", por Favor del mercader" end
	local f = (r.scroll or 0) > 0 and G.Fuentes[r.scroll]
	if not f then return "no sé de dónde sale" end
	local v = G.Vende(r.scroll)
	if v then return "la vende " .. v[1] .. ", en " .. v[2] .. (v[3] and string.format(" (%.0f, %.0f)", v[3], v[4]) or "") .. "." .. O.Pide(f):gsub("%.$", "") end
	local m = f.m and f.m[1]
	if m and not G.ZonaAjena(m[2]) then return "es recompensa de \"" .. m[1] .. "\"" .. (m[2] ~= "" and ", en " .. m[2] or "") end
	local d = G.MejorBotin(r.scroll)
	if d and d[4] ~= "" then return "la suelta " .. G.Quien(d[4]) .. ", en " .. d[1] end
	if f.o then return "sale de \"" .. f.o[1][1] .. "\", en " .. f.o[1][2] end
	if f.e then return "la venden durante " .. (f.e[1] == 2 and "el " or "la ") .. EVENTO[f.e[1]] end
	if f.w then return "la suelta cualquier criatura de nivel " .. f.w[1] .. " a " .. f.w[2] .. ", y es muy raro" end
	if G.SoloCerrada[r.scroll] then return "sale en " .. G.SoloCerrada[r.scroll] .. ", que todavía no abrió" end
	if f.d or f.v or f.vh or f.va or f.m or f.mh or f.ma then return "solo la consigue " .. (G.esHorda and "la Alianza" or "la Horda") end
	return "no sé de dónde sale"
end

local CLASE = { WARRIOR = "Guerrero", MAGE = "Mago", WARLOCK = "Brujo", ROGUE = "Pícaro", PRIEST = "Sacerdote", DRUID = "Druida", PALADIN = "Paladín", SHAMAN = "Chamán", HUNTER = "Cazador" }
-- Lo que existe, pero tu personaje no puede conseguir así: es de la otra facción, de otra clase o de una misión que ya hiciste
function O.Ajeno(id, f, pieza, mas)
	local yo, otra = select(2, UnitClass("player")), G.esHorda and "la Alianza" or "la Horda"
	local en = function(z) return (z or "") ~= "" and ", en " .. z or "" end
	local function va(t, d) mas("Ajeno", t, d, nil, 98500) return true end
	local function mision(n, z, lado, clases, num)
		if lado then return va("Recompensa de \"" .. n .. "\"", "Es una misión de " .. otra .. en(z) .. ".") end
		if clases and clases ~= "" and not (" " .. clases .. " "):find(" " .. yo .. " ", 1, true) then return va("Recompensa de \"" .. n .. "\"", "Es una misión de otra clase: " .. (CLASE[clases:match("^%S+")] or clases) .. ".") end
		if num and C_QuestLog.IsQuestFlaggedCompleted(num) then return va("Recompensa de \"" .. n .. "\"", "Ya hiciste esa misión.") end
	end
	if pieza then
		for x in (pieza.fuentes .. "~"):gmatch("(.-)~") do
			local a, b, c, _, e, g, h = strsplit("|", x)
			local deOtra = h == (G.esHorda and "A" or "H")
			if a == "m" then
				local cl = (g or "") ~= "" and g or nil
				if not cl then for k, n in pairs(CLASE) do if n == c then cl = k end end end
				if mision(b, not cl and c or "", deOtra or G.ZonaAjena(c), cl, tonumber(e or "")) then return end
			elseif a == "v" and (deOtra or G.ZonaAjena(c)) then return va("Lo vende " .. b, "Solo a " .. otra .. en(c) .. ".")
			elseif a == "r" then return va("Reputación con " .. b, "Es una facción de " .. otra .. ".")
			elseif a == "c" then return va("Lo fabrica " .. b, "Se liga a quien lo hace: hay que tener esa profesión.")
			elseif a == "d" and G.ZonaAjena(c) then return va("Lo suelta " .. G.Quien(b), c .. ". Es zona de " .. otra .. ".") end
		end
		return
	end
	for _, d in ipairs(f.d or {}) do if d[4] ~= "" then return va("Lo suelta " .. G.Quien(d[4]), d[1] .. ", " .. niveles(d[2], d[3]) .. ". Es zona de " .. otra .. ".") end end
	for _, d in ipairs(f.s or {}) do return va("Desollar a " .. G.Quien(d[4]), d[1] .. ". Es zona de " .. otra .. ".") end
	local v = f.v and f.v[1] or f.va and f.va[1] or f.vh and f.vh[1]
	if v then return va("Lo vende " .. v[1], "Solo a " .. otra .. en(v[2]) .. ".") end
	local m = f.m and f.m[1] or f.ma and f.ma[1] or f.mh and f.mh[1]
	if m then return va("Recompensa de \"" .. m[1] .. "\"", "Es una misión de " .. otra .. en(m[2]) .. ".") end
end

-- El mismo detalle con menos palabras, para cuando no entra en el renglón
function O.Corto(d)
	d = d:gsub("^([^,%.]+), ([^,%.]+) o [^%.]+%.", "%1 o %2."):gsub(" Difícil para tu nivel%.", ""):gsub(" Todavía es difícil para tu nivel%.", "")
	d = d:gsub(" Es una mazmorra: andá en grupo%.", " Andá en grupo."):gsub(" Es de élite: andá en grupo%.", " Andá en grupo.")
	d = d:gsub("Ya podés, pero con menos de (%d+) puntos algunos se escapan%.", "Ya podés; con %1 no se escapan."):gsub("^Te falta la receta: ", ""):gsub(" %(%d+, %d+%)", ""):gsub("Pide ser", "Ser")
	d = d:gsub(", que se ganan peleando contra la otra facción", "")
	return d
end
