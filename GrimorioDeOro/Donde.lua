-- De dónde sale cada objeto, qué camino conviene, y las zonas para subir juntando.
local _, G = ...

-- lugares de la otra facción: ahí no te conviene ir. Las zonas salen de Recursos.lua, la misma tabla que da el color en el mapa; acá van las ciudades,
-- y las dos zonas en disputa donde todos los pueblos y las misiones son de la Alianza
local AJENAS = { horda = {}, alianza = {} }
for _, z in ipairs({ "Isla Bruma Azur", "Ciudad de Ventormenta", "Mazmorras de Ventormenta", "Forjaz", "Darnassus", "Sala de los Campeones", "Montañas Crestagrana", "Bosque del Ocaso" }) do AJENAS.horda[z] = true end
for _, z in ipairs({ "Orgrimmar", "Entrañas", "Cima del Trueno", "Sala de las Leyendas" }) do AJENAS.alianza[z] = true end
for _, z in pairs(G.ZonaRecoleccion) do if z[3] ~= "" then AJENAS[z[3] == "A" and "horda" or "alianza"][z[5]] = true end end
local function ajena(z) return AJENAS[G.esHorda and "horda" or "alianza"][z] end
G.ZonaAjena = ajena
function G.ZonaPropia(z) return AJENAS[G.esHorda and "alianza" or "horda"][z] end
-- de qué facción son los vendedores de cada lugar: desde honorable cobran un 10% menos. Solo donde casi todos son de la misma.
G.FamaDeZona = { ["Ciudad de Ventormenta"] = 72, ["Bosque de Elwynn"] = 72, ["Páramos de Poniente"] = 72, ["Montañas Crestagrana"] = 72, ["Bosque del Ocaso"] = 72, ["Forjaz"] = 47, ["Dun Morogh"] = 47, ["Loch Modan"] = 47,
	["Darnassus"] = 69, ["Teldrassil"] = 69, ["Costa Oscura"] = 69, ["Vallefresno"] = 69, ["Orgrimmar"] = 76, ["Durotar"] = 76, ["Cima del Trueno"] = 81, ["Mulgore"] = 81, ["Entrañas"] = 68, ["Claros de Tirisfal"] = 68 }
-- dos criaturas de nombre muy largo no entran en el renglón: queda la primera
function G.Quien(s)
	if strlenutf8(s) <= 46 then return s end
	local a = s:match("^(.-%.) y ") or s:match("^(.-) y ")
	return a and a .. " y otros" or s
end

-- desde, hasta, dónde, qué. Herboristería y Minería: las zonas en que coinciden las guías de WoW Forever de wow-professions.com, Icy Veins y Method (26/12/2026)
G.Recoleccion = {
	["Herboristería"] = {
		{ 1, 70, "Bosque de Elwynn, Dun Morogh o Teldrassil", "Flor de paz, Hojaplata y Raíz de tierra. Desde 50, también Marregal." },
		{ 70, 115, "Costa Oscura o Loch Modan", "Brezospina, Hierba cardenal y Marregal." },
		{ 115, 170, "Los Humedales, Laderas de Trabalomas o Sierra Espolón", "Hierba cardenal, Acérita salvaje, Sangrerregia y Vidarraíz." },
		{ 170, 205, "Vega de Tuercespina o Tierras Altas de Arathi", "Vidarraíz, Pálida, Espina de oro y Mostacho de Khadgar." },
		{ 205, 230, "Tanaris o La Garganta de Fuego", "Flor de fuego y Loto cárdeno." },
		{ 230, 270, "Tierras del Interior o Feralas", "Solea, Champiñón fantasma y Sansam dorado." },
		{ 270, 300, "Frondavil o Tierras de la Peste del Este", "Hojasueño, Salviargenta de montaña y Flor de plaga." } },
	["Minería"] = {
		{ 1, 65, "Bosque de Elwynn, Dun Morogh o Teldrassil", "Filón de cobre." },
		{ 65, 125, "Los Humedales, Páramos de Poniente o Vallefresno", "Filón de estaño. Si encontrás plata, extraela también." },
		{ 125, 175, "Las Mil Agujas, Tierras Altas de Arathi o Desolace", "Depósito de hierro. Desde 155, también Filón de oro." },
		{ 175, 245, "Tierras del Interior o Tanaris", "Depósito de mitril. Desde 230, veraplata." },
		{ 245, 275, "Cráter de Un'Goro o Frondavil", "Filón pequeño de torio y Depósito de mitril." },
		{ 275, 300, "Cuna del Invierno o Tierras de la Peste del Este", "Filón pequeño de torio y los ricos." } },
	["Desuello"] = {
		{ 1, 75, "Bosque de Elwynn o Dun Morogh", "Lobos, jabalíes y osos de nivel 5 a 15." },
		{ 75, 130, "Loch Modan", "Osos, jabalíes y crocoliscos de nivel 12 a 20." },
		{ 130, 150, "Los Humedales", "Crocoliscos y raptores de nivel 20 a 27." },
		{ 150, 225, "Bosque del Ocaso y Laderas de Trabalomas", "Lobos, osos y yetis de nivel 28 a 40." },
		{ 225, 250, "Feralas", "Yetis y osos de nivel 40 a 48." },
		{ 250, 300, "Cráter de Un'Goro", "Dinosaurios y gorilas de nivel 48 a 55." } },
	["Pesca"] = {
		{ 1, 75, "Las aguas de tu zona de inicio", "Con cualquier caña. Un cebo brillante ayuda al principio." },
		{ 75, 150, "Los canales de Ventormenta o Forjaz, Loch Modan o Costa Oscura", "Es una zona tranquila: ideal mientras esperás la subasta." },
		{ 150, 225, "Los Humedales, Tierras Altas de Arathi, Desolace o Vega de Tuercespina", "Con cebo se escapan menos peces." },
		{ 225, 300, "Tanaris, Feralas, Tierras del Interior o Frondavil", "El cebo es imprescindible, y una caña mejor ayuda." } },
}
-- Los tramos que cambian para la Horda
local HORDA = {
	["Herboristería"] = { [1] = "Durotar, Mulgore o Claros de Tirisfal", [2] = "Bosque de Argénteos o Los Baldíos", [3] = "Laderas de Trabalomas o Sierra Espolón" },
	["Minería"] = { [1] = "Durotar, Mulgore o Claros de Tirisfal", [2] = "Bosque de Argénteos, Laderas de Trabalomas o Los Baldíos" },
	["Desuello"] = { [1] = "Durotar, Mulgore o Claros de Tirisfal", [2] = "Los Baldíos", [3] = "Vallefresno o Laderas de Trabalomas", [4] = "Laderas de Trabalomas y Las Mil Agujas" },
	["Pesca"] = { [2] = "Orgrimmar, Entrañas, Los Baldíos o Bosque de Argénteos", [3] = "Laderas de Trabalomas, Tierras Altas de Arathi, Desolace o Vega de Tuercespina" },
}
-- Lo que enseñan solo a los especialistas cuenta como receta de instructor cuando ya tenés esa especialidad
local ESPECIAL = { ["Ingeniería gnómica"] = 20219, ["Ingeniería goblin"] = 20222, ["Peletería de escamas de dragón"] = 10656, ["Peletería de elemental"] = 10658, ["Peletería tribal"] = 10660 }
function G.Especialidades()
	for k = #G.Base.rec, 1, -1 do if G.DeOtraFaccion(G.Base.rec[k].id) then table.remove(G.Base.rec, k) end end
	for _, r in ipairs(G.Base.rec) do if r.esp then r.src = IsPlayerSpell and IsPlayerSpell(ESPECIAL[r.esp]) and "T" or "D" end end
end
-- Bandas del WoW clásico que en WoW Forever todavía no abrieron: el 9 de diciembre de 2026 abrieron solo Guarida de Onyxia, Cima Hyjal y Túmulos (hoja de ruta de Blizzard). Cuando abra una, se saca de esta lista.
G.Cerradas = { ["Núcleo de Magma"] = true, ["Guarida Alanegra"] = true, ["Zul'Gurub"] = true, ["Ahn'Qiraj"] = true, ["Ruinas de Ahn'Qiraj"] = true, ["Naxxramas"] = true }
function G.Cerrada(zona) return G.Cerradas[(zona or ""):gsub(" %(banda%)$", "")] and true or false end
-- Los seis jefes de mazmorra y la Sombra de fatalidad, que en el WoW clásico salen solo durante la Invasión de la Plaga. En la primera etapa de WoW Forever ese evento no está
-- (WoWSims Forever los sacó por lo mismo el 3 de diciembre de 2026, cambio 1366). Cuando llegue la invasión, se vacía esta lista.
G.DeInvasion = { ["Desdén"] = true, ["Cercenador"] = true, ["Balzaphon"] = true, ["Lady Falther'ess"] = true, ["Revanchion"] = true, ["Lord Bosque Negro"] = true, ["Sombra de fatalidad"] = true }
-- lo que solo sale en una banda cerrada no es un lugar para mandarte: queda anotado cuál es
G.SoloCerrada = {}
-- las recetas que se venden solo en una fiesta no se proponen como de vendedor: { cuál, quién (Alianza), quién (Horda) }
G.DeFiesta = { [17200] = { 2, "Khole Calderilla", "Penney Cobrellizco" }, [17201] = { 2, "Khole Calderilla", "Penney Cobrellizco" } }
for id, x in pairs(G.DeFiesta) do G.Fuentes[id] = { e = { x[1], x[2] } } end
for id, f in pairs(G.Fuentes) do
	for clave, lugar in pairs({ d = 1, m = 2, mh = 2 }) do
		local L = f[clave]
		for k = L and #L or 0, 1, -1 do
			if G.Cerrada(L[k][lugar]) then G.SoloCerrada[id] = L[k][lugar] table.remove(L, k) end
		end
		if clave == "d" and L and #L == 0 then f.d = nil end
	end
end
if G.Fuentes[19726] then G.Fuentes[19726].j = nil end -- la Vid de sangre sale de plantas, pero solo de las de Zul'Gurub
function G.Fiestas(lado)
	for _, r in ipairs(G.Base.rec) do
		local x = G.DeFiesta[r.scroll or 0]
		if x then r.src, r.txt, G.Fuentes[r.scroll].e[2] = "D", "Solo durante el Festival de Invierno", x[lado] end
	end
end
-- La receta que ningún instructor de tu facción enseña, pero que alguien vende: se compra. El ala de águila ratonera la enseña solo la Horda, y la Alianza la compra (aviso del amigo, 30 de diciembre de 2026).
local function compradas(lado)
	local V, I = G.Vendedores, G.Base.obj
	local function primero(quienes)
		for k in (quienes or ""):gmatch("%d+") do
			local n = V.n[tonumber(k)]
			if n and n[5]:find(lado, 1, true) then return n end
		end
	end
	for _, r in ipairs(G.Base.rec) do
		local quien = r.src == "T" and (r.scroll or 0) > 0 and not primero(V.i[r.rid]) and primero(V.r[r.rid])
		if quien then
			r.src, r.fac = "V", nil
			r.txt = string.format("%s, %s (%.1f, %.1f)", quien[1], (quien[2]:gsub("^Ciudad de ", "")), quien[3], quien[4])
			-- un vendedor cobra cuatro veces lo que paga: así sale el precio de todas las recetas compradas de Datos.lua
			if I[r.scroll] and I[r.scroll].s > 0 then r.fee = I[r.scroll].s * 4 end
		end
	end
end
-- Las que se pagan con Favor del mercader: no cuestan oro, así que no entran en las cuentas de la ruta, pero se sabe quién las vende y dónde
local function conFavor(lado)
	local F, es = G.Vendedores.favor, {}
	for n in F.recetas:gmatch("%d+") do es[tonumber(n)] = true end
	for _, r in ipairs(G.Base.rec) do if es[r.rid] and r.src == "D" then r.favor, r.txt, r.fee = true, F[lado][r.p], 0 end end
end
-- Se llama una vez, al entrar: si el personaje es de la Horda, cambia instructores, vendedores, misiones y zonas por los suyos.
function G.Faccion(horda)
	if G.esHorda then G.Fiestas(3) return end
	if not horda then compradas("A") conFavor("A") G.Fiestas(2) return end
	G.esHorda = true
	local b, H = G.Base, G.Horda
	b.viajes.nodos, b.viajes.zonas, b.viajes.V, b.viajes.M, b.rangos = H.nodos, H.zonas, H.V, nil, H.rangos
	for _, r in ipairs(b.rec) do
		local e = H.rec[r.rid]
		if e then
			r.txt, r.fac = e.txt, e.fac or nil
			r.src, r.fee = e.src or r.src, e.fee or r.fee
		end
	end
	for _, f in pairs(G.Fuentes) do
		if f.vh then f.va, f.v = f.v, f.vh end -- va y ma: los de la Alianza, para decir de quién es
		if f.mh then f.ma, f.m = f.m, f.mh end
	end
	compradas("H")
	conFavor("H")
	G.Fiestas(3)
	for prof, T in pairs(HORDA) do for k, z in pairs(T) do G.Recoleccion[prof][k][3] = z end end
end

-- El tramo que toca con esos puntos
function G.Tramo(prof, s)
	for _, t in ipairs(G.Recoleccion[prof] or {}) do if s < t[2] then return t end end
end
-- Dónde crece cada planta en WoW Forever. Las zonas en las que coinciden Warcraft Wiki, theforeverguides.com y conquestcapped.com (diciembre de 2026). Las de las zonas de inicio siguen el tramo.
local CRECE = {
	[785] = "Los Baldíos,Bosque de Argénteos,Loch Modan,Páramos de Poniente", [2452] = "Los Baldíos,Bosque de Argénteos,Bosque del Ocaso,Loch Modan",
	[2450] = "Bosque del Ocaso,Montañas Crestagrana,Laderas de Trabalomas", [3820] = "Los Humedales,Vega de Tuercespina",
	[2453] = "Sierra Espolón,Vallefresno", [249399] = "Los Baldíos,Sierra Espolón,Vallefresno", [3355] = "Vega de Tuercespina,Sierra Espolón,Tierras Altas de Arathi", [3369] = "Desolace,Bosque del Ocaso",
	[3356] = "Vega de Tuercespina,Los Humedales,Laderas de Trabalomas", [3357] = "Marjal Revolcafango,Los Humedales", [3818] = "Marjal Revolcafango,Vega de Tuercespina,Tierras Altas de Arathi",
	[3821] = "Vega de Tuercespina,Feralas,Tierras Altas de Arathi", [3358] = "Vega de Tuercespina,Feralas,Tierras Altas de Arathi", [3819] = "Montañas de Alterac",
	[4625] = "Tanaris,La Garganta de Fuego,Las Tierras Devastadas", [8831] = "Azshara,Tierras del Interior,Feralas", [8153] = "Azshara,Tierras del Interior,Feralas",
	[8836] = "Tierras de la Peste del Este,Tierras de la Peste del Oeste,Frondavil", [8838] = "Feralas,Azshara,Tierras del Interior", [8839] = "Pantano de las Penas,Cráter de Un'Goro",
	[8845] = "Tierras del Interior", [8846] = "Frondavil,Las Tierras Devastadas,Desolace", [13464] = "Azshara,Cráter de Un'Goro,Frondavil", [13463] = "Azshara,Cráter de Un'Goro,Frondavil",
	[13465] = "Cuna del Invierno,Azshara,Cráter de Un'Goro", [13466] = "Tierras de la Peste del Este,Tierras de la Peste del Oeste,Frondavil", [13467] = "Cuna del Invierno",
	[13468] = "Las Estepas Ardientes,Silithus,Cuna del Invierno", [248821] = "Monte Hyjal",
	[11370] = "La Garganta de Fuego,Las Estepas Ardientes", [249399] = "Sierra Espolón,Los Humedales,Laderas de Trabalomas", -- contados en ForeverDB
}
-- El lugar de lo que se recolecta: el de esa planta, o el del tramo que toca
function G.LugarJuntar(id, prof, pide)
	local sale = G.ZonasDeTuNivel(id, prof, true) -- las mismas zonas que numera el mapa
	if sale then return sale end
	local L = {}
	for z in (CRECE[id] or ""):gmatch("[^,]+") do if not ajena(z) then L[#L + 1] = z end end
	if #L > 1 then L[#L - 1], L[#L] = L[#L - 1] .. " o " .. L[#L], nil end
	if #L > 0 then return table.concat(L, ", ") end
	local t = G.Tramo(prof, pide)
	return t and t[3]
end

-- Cuántos niveles de más o de menos te separan de esos monstruos; 0 si están bien para vos
local function lejos(d, nivel) return nivel < d[2] - 2 and d[2] - 2 - nivel or nivel > d[3] + 6 and (nivel - d[3] - 6) * 0.3 or 0 end
-- El mejor lugar para que lo suelten monstruos
function G.MejorBotin(id)
	local f, m, mv = G.Fuentes[id], nil, nil
	local nivel = G.R and G.R.P.nivel or 60
	for _, d in ipairs(f and f.d or {}) do
		if not ajena(d[1]) then
			local v = math.max(d[5], 0.1) / (1 + lejos(d, nivel) * 0.7) * (d[1] == "Valle de Alterac" and 0.01 or G.EsMazmorra[d[1]] and 0.4 or 1) -- un campo de batalla no es un lugar para ir a juntar, y a una mazmorra se va en grupo
			if not mv or v > mv then m, mv = d, v end
		end
	end
	return m
end
local function niveles(d) return d[2] == d[3] and "nivel " .. d[2] or "nivel " .. d[2] .. " a " .. d[3] end
-- "en Vallefresno" para los pasos de una ruta
function G.DondeJunto(id)
	local f = G.Fuentes[id]
	if not f then return end
	if f.j then
		if f.j[2] < 1 or f.j[1] == "Pesca" then return f.j[1] == "Pesca" and "pescando" .. (f.p and ", en " .. (G.Origenes.Pesca(id, G.R and G.R.P.prof["Pesca"] and G.R.hab("Pesca") or 0) or f.p[1])[1] or f.pb and ", en " .. f.pb[2] or " (no sé en qué aguas)") or nil, f.j[1] end
		return G.LugarJuntar(id, f.j[1], f.j[2]), f.j[1]
	end
	local d = G.MejorBotin(id)
	if d then return (d[4]:match("^(.-) y ") or d[4]) .. ", en " .. d[1] .. " (" .. niveles(d) .. ")", "monstruos" end
end

-- Lo que cobra un vendedor por uno, en platas, o nil si no se sabe. Lo segundo: suele tener pocas.
function G.CobraNPC(id)
	local q, p = G.R and G.R.pr(id), G.Cobra[id]
	if q and q.vb > 0 then return q.vb, p ~= nil and p < 0 end
	if p then return math.abs(p) / 100 * (G.R and G.R.rebaja(id) or 1), p < 0 end
end
-- El vendedor de tu facción que lo tiene: el de la zona donde estás, si hay; si no, el que cuesta menos en vuelo. Lo segundo dice si está en tu zona; lo tercero, cuántos son.
function G.Vende(id)
	if G.R then return G.R.vendedor(id) end
end

-- ¿Lo usa la ruta de alguna profesión? { p, paso, r, pide, falta }: el primer paso que lo pide, o el que lo fabrica (hace)
function G.EnRuta(id)
	local R, hace = G.R, nil
	if not R or not id or id <= 0 then return end
	for _, p in ipairs(R.PRO) do
		local s, tope = R.P.prof[p][1], R.P.prof[p][2]
		if s < 300 and not G.Motor.RECOLECTAR[p] and p ~= "Minería" then
			for _, e in ipairs(R.Ruta(p, G.Objetivo(p, s, tope)).pasos) do
				if e.r then
					for _, c in ipairs(e.compras or {}) do if c.q.id == id then return { p = p, paso = e, r = e.r, pide = c.pide, falta = c.falta, funde = math.floor((c.funde or 0) + 0.5) } end end
					if e.r.id == id then hace = hace or { p = p, paso = e, r = e.r, hace = true, falta = 1 } end
				end
			end
		end
	end
	return hace
end

-- Todas las formas de conseguirlo: { {tipo, título, detalle, precio (en platas) o nil, orden} }. La primera es la que recomiendo, con el porqué.
function G.Caminos(id)
	local R, L = G.R, {}
	if not R then return L end
	local q, f, nivel = R.pr(id), G.Fuentes[id] or {}, R.P.nivel
	local function mas(tipo, t, d, precio, peso, ir) L[#L + 1] = { tipo = tipo, t = t, d = d, precio = precio, peso = peso, ir = ir } end
	local pieza = G.Pieza and G.Pieza(id)
	local sub = q and q.F > 0 and q.F or G.PrecioDe and G.PrecioDe(id) or 0
	-- lo que no te alcanza para pagar va después de lo que sí podés hacer, y antes de lo imposible
	local function pagable(p) return p > R.P.dinero and 70000 + p / 1000 or p end
	if sub > 0 then
		mas("Subasta", "Comprarlo en la subasta", q and q.I == "Hoy caro" and "Hoy está más caro que lo normal." or q and q.I == "Hoy barato" and "Hoy está más barato que lo normal." or q and q.I == "Inflado" and "En las demás subastas del juego se paga mucho menos." or R.dias and "Precio de tu último escaneo." or "Es un precio de referencia: no tengo tu escaneo.", sub, pagable(sub))
	end
	local v, aca, cuantos = G.Vende(id)
	local cobra, pocas = G.CobraNPC(id)
	if f.f then cobra = nil end -- no se paga con oro
	if v then
		-- si está en otra zona, tiene que ahorrar algo para justificar el viaje; si no se sabe cuánto cobra pero está acá, va primero
		mas("NPC", "Comprárselo a " .. v[1], v[2] .. (v[3] and string.format(" (%.0f, %.0f)", v[3], v[4]) or "") .. (aca and ". Estás en la zona." or ".") .. (pocas and " Suele tener pocas unidades." or cuantos > 1 and " También lo venden otros." or "") .. G.Origenes.Pide(f), cobra, cobra and pagable(cobra + (aca and 0 or 2)) or (f.f or f.r) and 84000 or aca and sub > 0 and math.min(50, sub * 0.99) or 50)
		L[#L].lejos = not aca
		if v[3] then L[#L].lugar = G.Marcas.Que({ quien = v[1], zona = v[2], x = v[3], y = v[4] }, "o:" .. id, "comprar", G.Juego.visible((C_Item.GetItemInfo(id))) or q and q.nombre, cobra, R.hay(id)) end
	end
	for _, r in ipairs(R.C) do
		if r.id == id and (r.sabida or r.src ~= "D") then
			local c = r.cost > 0 and r.cost / r.qty or nil
			mas("Fabricar", (r.p == "Minería" and "Fundirlo" or "Fabricarlo") .. " con " .. r.p, r.sabida and "Ya sabés la receta. Este es el costo de los materiales por unidad." or ("Te falta la receta: " .. r.texto .. "."):gsub("%.%.$", "."), c, r.sabida and (c or 900) or 90000, r)
			if not r.sabida then L[#L].lugar = G.Marcas.Receta(r) or G.Lugar(r.texto) end
			break
		end
	end
	-- la pesca y el desuello con criatura conocida van en Origenes.lua
	if f.j and f.j[1] ~= "Pesca" and not (f.j[1] == "Desuello" and f.s) then
		local t, hab = G.LugarJuntar(id, f.j[1], f.j[2]), R.P.prof[f.j[1]] and R.hab(f.j[1])
		mas("Juntar", "Recolectarlo con " .. f.j[1], (t and t .. "." or "") .. (not hab and " No tenés esa profesión." or hab < f.j[2] and " Pide " .. f.j[2] .. " y tenés " .. hab .. "." or " Ya podés."), nil, hab and hab >= f.j[2] and 2 or 95000)
		L[#L].oficio, L[#L].lugar, L[#L].listo = f.j[1], G.DondeSeJunta(id, f.j[1], t), hab ~= nil and hab >= f.j[2]
	end
	local b = G.MejorBotin(id)
	if b then
		local l = lejos(b, nivel)
		mas("Botín", "Lo suelta " .. G.Quien(b[4]), (b[1] ~= "" and b[1] .. ", " .. niveles(b) or "Criatura de " .. niveles(b)) .. ". " .. G.Origenes.Cada(b[5], b[6]) .. (l > 0 and nivel < b[2] and " Difícil para tu nivel." or "") .. (b[1] == "Valle de Alterac" and " Es un campo de batalla." or G.EsMazmorra[b[1]] and " Es una mazmorra: andá en grupo." or ""), nil, l > 0 and 96000 or b[5] >= 25 and 6 or b[5] >= 8 and 40 or 80000)
		L[#L].jefe, L[#L].sale = G.JefeDe(id) ~= nil or nil, b[5]
		if not L[#L].jefe then L[#L].lugar = G.DondeVive(b[4], b[1], id, b[2], b[3]) end
	end
	for k, m in ipairs(f.m or {}) do
		if k <= 2 and not ajena(m[2]) then mas("Misión", "Recompensa de \"" .. m[1] .. "\"", G.LugarMision(m[2], m[3]), nil, m[3] <= nivel and 85000 or 97000) end
	end
	if pieza and #L == 0 or pieza and not G.Fuentes[id] then 
		local fabrica = false
		for _, x in ipairs(L) do fabrica = fabrica or x.tipo == "Fabricar" end
		-- lo que todavía no podés hacer va después de comprarlo; y si la receta ya está arriba con su precio, no se repite
		for _, o in ipairs(G.OrigenPieza(pieza)) do
			if not (fabrica and o.tipo == "Fabricar") then mas(o.tipo, o.t, o.d, nil, (o.peso >= 30 or o.d:find("Todavía es difícil", 1, true) or o.tipo == "Botín" and (tonumber(o.d:match("[Nn]ivel (%d+)")) or 0) > nivel + 3) and 80000 + o.peso or o.peso)
				L[#L].jefe = o.tipo == "Botín" and G.JefeDe(id) ~= nil or nil
				if o.vive and not L[#L].jefe then L[#L].lugar = G.DondeVive(o.vive[1], o.vive[2], id, o.vive[3], o.vive[4]) end
				L[#L].lugar, L[#L].cortos, L[#L].mision, L[#L].nombre, L[#L].maz = L[#L].lugar or o.lugar, o.cortos, o.mision, o.nombre, o.maz
				if o.tipo == "NPC" and cobra then L[#L].precio, L[#L].peso = cobra, pagable(cobra + 2) L[#L].lejos = true end end
		end
	end
	G.Origenes.Sumar(id, f, L, mas, lejos)
	local otro = false
	for _, x in ipairs(L) do otro = otro or x.tipo ~= "Subasta" end
	if not otro and not G.SoloCerrada[id] then G.Origenes.Ajeno(id, f, pieza, mas) end
	if not otro and G.SoloCerrada[id] then mas("Todavía no", "Sale en " .. G.SoloCerrada[id], "Esa banda todavía no abrió en WoW Forever.", nil, 99000) end
	G.Motor.ordenar(L, function(a, z) return a.peso < z.peso end)
	local m = L[1]
	local e = G.EnRuta(id)
	if m then
		m.elegida = m.tipo ~= "Todavía no" and m.tipo ~= "Ajeno" and m.tipo ~= "Botín al azar" -- lo que hoy no se puede conseguir, o es pura suerte, no se recomienda
		-- si no te alcanza y lo demás es pura suerte, no hay nada para recomendarte hoy
		if m.tipo == "Subasta" and m.precio > R.P.dinero then
			local otra = false
			for k = 2, #L do otra = otra or L[k].tipo ~= "Botín al azar" and L[k].tipo ~= "Ajeno" end
			if not otra then m.elegida, m.d = false, "Hoy no te alcanza: tenés " .. G.Plata(R.P.dinero) .. ". " .. m.d end
		end
		m.sobra = e and e.falta <= 0 and (e.funde or 0) == 0 or nil -- ya tenés los que pide tu ruta
		local otra, menos -- la otra con precio que sale más cara, y la que saldría menos pero hoy no conviene
		for k = 2, #L do
			local x = L[k]
			if x.precio and x.tipo ~= m.tipo then
				if m.precio and x.precio < m.precio - 0.005 then menos = menos or x else otra = otra or x end
			end
		end
		m.por = m.tipo == "Todavía no" and "Por ahora no se puede conseguir." or m.tipo == "Ajeno" and m.d or f.f and m.tipo == "NPC" and "Se paga con " .. f.f[1] .. " de Favor del mercader, no con oro." or m.tipo == "NPC" and not m.precio and otra and (m.lejos and "" or "Está en tu zona. ") .. "No sé cuánto cobra: comparalo con la subasta." or (m.precio or 0) > R.P.dinero and "Es la forma más accesible, pero hoy no te alcanza: tenés " .. G.Plata(R.P.dinero) .. "." or m.listo and "Es gratis y ya tenés los puntos." or m.tipo == "Botín" and (otra and ((m.sale or 0) >= 25 and "Es gratis y frecuente." or "Es gratis, pero lleva tiempo.") or "Es la forma más accesible.")
			or menos and (menos.tipo == "Fabricar" and "Fabricarlo cuesta " .. G.Plata(menos.precio) .. (menos.ir and menos.ir.sabida and "" or ", pero todavía no sabés la receta") or menos.tipo == "NPC" and "Un vendedor lo vende a " .. G.Plata(menos.precio) .. ", pero está en otra zona" or "Hay una forma de " .. G.Plata(menos.precio) .. ", menos accesible") .. "."
			or m.precio and otra and "Es la más barata: la otra opción cuesta " .. G.Plata(otra.precio) .. "." or #L == 1 and (m.tipo == "Subasta" and "No sé de dónde sale: solo lo vi en la subasta." or "Es la única forma que conozco.") or m.tipo == "Subasta" and (m.precio > 0.4 * R.P.dinero and "Es la forma más rápida, pero es buena parte de tu oro." or "Es la forma más rápida.") or "Es la forma más accesible."
		if e and e.falta <= 0 and (e.funde or 0) > 0 then m.sobra, m.por = true, "Con tu mena te alcanza para lo que pide tu ruta: fundila." elseif m.sobra then m.por = "Ya tenés los que pide tu ruta. Si querés más: " .. m.por:sub(1, 1):lower() .. m.por:sub(2) end
	end
	return L
end
