-- Las cuentas de las mazmorras: jefes, qué suelta cada uno, qué te mejora, las misiones y el plan de cada visita. Los datos están en Mazmorras_datos.lua; el botín sale de Equipo.lua.
local _, G = ...
local Z = G.Piezas_
local X = {}
G.Mazmorras = X

local function visible(v) return G.Juego.visible(v) end
local function partir(s, sep) -- strsplit no deja pasar de un tope cómodo de campos: se guarda en una lista
	local t = {}
	for x in (s .. sep):gmatch("(.-)%" .. sep) do t[#t + 1] = x end
	return t
end
local function numeros(s)
	local t = {}
	for n in s:gmatch("%d+") do t[#t + 1] = tonumber(n) end
	return t
end

-- ---- las mazmorras, en orden de nivel. Cada una se termina de leer la primera vez que hace falta.
local por, jefePor = {}, {}
for k, m in ipairs(G.Maz) do
	m.k, m.nombre = k, (m.z:gsub(" %(banda%)$", ""))
	por[m.z], por[m.nombre] = m, m
end
por["Minas de la Muerte"], por["El Templo de Atal'Hakkar"], por["Las Mazmorras"] = por["Las Minas de la Muerte"], por["Templo Sumergido"], por["Mazmorras de Ventormenta"]
-- los otros nombres con que las llaman los datos de las misiones
for otro, z in pairs({ ["Bastión de Krol'dok"] = "Bastión Krol'dok", ["El Bancal del Creador"] = "Bancal del Creador", ["El Salón de Señores Feudales"] = "Salón de los Feudales", ["La Ciudad Anegada"] = "Ciudad Sumergida", ["Las Cavernas del Túmulo"] = "Cavernas del Túmulo", ["Sitio de Excavación: Los Humedales"] = "Excavación de Whelgar" }) do por[otro] = por[z] end
function X.De(zona) return por[zona or ""] end
-- está dentro de una ciudad de la otra facción
local CIUDAD = { Orgrimmar = "la Horda", Forjaz = "la Alianza", ["Ciudad de Ventormenta"] = "la Alianza" }
function X.Ajena(m) return CIUDAD[m.en] and G.ZonaAjena(m.en) and CIUDAD[m.en] or nil end

-- la entrada está en tierra de la otra facción: se avisa, y no cambia el orden (28/12/2026). Muchos van igual
function X.Lejana(m) return G.ZonaAjena(m.en) and (G.esHorda and "la Alianza" or "la Horda") or nil end
-- "Queda en Los Baldíos, territorio de la Horda"
function X.Queda(m) return "Queda en " .. m.en .. (X.Lejana(m) and ", territorio de " .. X.Lejana(m) or G.ZonaPropia(m.en) and ", tu territorio" or "") end
local function leerJefes(m)
	if m.jefes then return m.jefes end
	m.jefes, m.deQuien = {}, {}
	for k, s in ipairs(m.j) do
		local c = partir(s, ";")
		local j = { k = k, maz = m, nombre = c[1], ids = numeros(c[2]), rango = tonumber(c[3]) or 1, nivel = tonumber(c[4]) or 0, encuentro = tonumber(c[5]) or 0, retrato = tonumber(c[7]), parte = c[8] ~= "" and c[8] or nil, raro = c[9] == "1", sueltas = numeros(c[11]), recetas = numeros(c[12]), foto = c[13] ~= "" and c[13] or nil, hechizos = {}, forever = c[15] == "F" }
		local p, x, y = c[6]:match("^(%d+),([%d%.]+),([%d%.]+)$")
		if p then j.piso, j.x, j.y = tonumber(p), tonumber(x) / 100, tonumber(y) / 100 end
		for h in (c[14] .. "~"):gmatch("(.-)~") do
			local id, senas, cuando, nombre = h:match("^(%d+) (%S+) (%S+) (.*)$")
			if id then j.hechizos[#j.hechizos + 1] = { id = tonumber(id), senas = senas == "-" and "" or senas, cuando = cuando ~= "-" and cuando or nil, nombre = nombre ~= "" and nombre or nil } end
		end
		m.jefes[k], m.deQuien[j.nombre] = j, j
		for o in c[10]:gmatch("[^|]+") do m.deQuien[o] = m.deQuien[o] or j end
	end
	return m.jefes
end
X.Jefes = leerJefes

-- ---- el botín: de cada mazmorra, { id, jefe (nada si lo suelta cualquiera), quien, por (de cada 100; 0 si no se sabe), receta }
local botin
-- lo que contaron los jugadores en WoW Forever: cuántas veces salió esa pieza de ese jefe. Solo donde no hay otro dato, así una pieza dice lo mismo en todo el libro.
-- Con 20 cuerpos o más ya es un porcentaje; con menos se dice tal cual, "Salió 3 de 8".
local BASTAN = 20
local function contadas(b)
	if not b.jefe or b.por > 0 then return end
	local pct, n = 0, 0
	for _, quien in ipairs(b.jefe.ids) do
		local p, c = (" " .. (G.MazBotin[quien] or "")):match(" " .. b.id .. ":([%d%.]+):(%d+)")
		if c and tonumber(c) > n then pct, n = tonumber(p), tonumber(c) end
	end
	if n >= BASTAN then b.por = pct elseif n > 0 then b.salio = { math.max(1, math.floor(pct * n / 100 + 0.5)), n } end
end
local function armarBotin()
	botin = {}
	local comun = G.BotinComun or ""
	for _, m in ipairs(G.Maz) do botin[m] = {} end
	for _, s in ipairs(G.Piezas) do
		if s:find("d|", 1, true) then
			local id = tonumber(s:match("^%d+"))
			for f in (partir(s, ";")[13] .. "~"):gmatch("(.-)~") do
				local quien, zona, pct = f:match("^d|([^|]*)|([^|]*)|[^|]*|[^|]*|?([%d%.]*)")
				local m = quien and por[zona]
				if m then
					leerJefes(m)
					local j = m.deQuien[quien]
					if not j and quien:find(" y ", 1, true) then j = m.deQuien[quien:match("^(.-) y ")] or m.deQuien[quien:match(" y (.-)$")] end
					local ya
					for _, b in ipairs(botin[m]) do if b.id == id and b.jefe == j then ya = b end end
					if ya then ya.por = math.max(ya.por, tonumber(pct) or 0)
					else table.insert(botin[m], { id = id, jefe = j, quien = quien, por = tonumber(pct) or 0 }) end
				end
			end
		end
	end
	for _, m in ipairs(G.Maz) do
		local tiene = {}
		for _, b in ipairs(botin[m]) do if b.jefe then tiene[b.id .. ":" .. b.jefe.k] = true end end
		for _, j in ipairs(leerJefes(m)) do
			for _, id in ipairs(j.sueltas) do if not tiene[id .. ":" .. j.k] then table.insert(botin[m], { id = id, jefe = j, quien = j.nombre, por = 0 }) end end
			for _, id in ipairs(j.recetas) do table.insert(botin[m], { id = id, jefe = j, quien = j.nombre, por = 0, receta = true }) end
		end
		-- lo de un jefe que además figura suelto, una sola vez
		local de = {}
		for _, b in ipairs(botin[m]) do if b.jefe then de[b.id] = true end end
		for k = #botin[m], 1, -1 do if not botin[m][k].jefe and de[botin[m][k].id] then table.remove(botin[m], k) end end
		for _, b in ipairs(botin[m]) do
			contadas(b)
			b.comun = b.jefe and comun:find(" " .. b.id .. " ", 1, true) and true or nil -- también lo sueltan muchas criaturas de otros lugares
			if b.jefe and not jefePor[b.id] then jefePor[b.id] = b.jefe end
		end
	end
end
function X.Botin(m)
	if not botin then armarBotin() end
	return botin[m]
end

-- Qué te mejora hoy, con la misma cuenta que el cartel de la pieza. Se guarda hasta que el libro vuelve a calcular.
-- Devuelve la mejora (con chica = cambia poco; tuya = ya la tenés) y, si pide más nivel, la que sería al llegar.
local valor, deCual = {}, nil
-- desde qué nivel es para vos sacarla de esta mazmorra, si todavía no: hay piezas que hoy están en la subasta y acá las suelta alguien que te supera
local function desdeAca(v, m)
	v.aca = v.aca or {}
	if v.aca[m] == nil then
		local desde
		for _, c in ipairs(G.OrigenPieza(v.p)) do
			if c.tipo == "Botín" and c.maz == m then
				if not c.aun then desde = nil break end
				desde = math.min(desde or 99, c.aun)
			end
		end
		v.aca[m] = desde or false
	end
	return v.aca[m] or nil
end
local CERCA = 8 -- más lejos que esto, para entonces vas a llevar otra cosa
-- m: la mazmorra que se está mirando; sin ella, venga de donde venga
function X.Mejora(id, m)
	local E = G.R and G.R.equipo
	if E ~= deCual then valor, deCual = {}, E end
	if not E then return end
	local v = valor[id]
	if v == nil then
		v = false
		local p, nivel = G.Pieza(id), UnitLevel("player") or 1
		if p and p.req <= nivel + CERCA then
			-- primero, la cuenta rápida con los datos del libro; el cartel del juego se lee solo si puede llegar a mejorar
			local s = G.ValorPieza(id, nil, nil, true)
			local total = math.max(1, E.total)
			if s and (s > -0.05 * total or p.numeros == "") then
				local suma, r, _, _, _, _, sube = G.ValorPieza(id, "item:" .. id)
				local antes = r and E.puesto[r]
				if suma and suma > 0.5 and not (antes and antes.id == id) then
					v = { p = p, suma = suma, pega = sube, ranura = r, vacio = not (antes and antes.id) }
					v.chica = G.EsCasi(v, E) or nil
					v.tuya = (C_Item.GetItemCount(id, true) or 0) > 0 or nil
					v.nivel = p.req > nivel and p.req or E.desde[id] -- la que hoy no podés usar o conseguir es para más adelante, igual que en Mi personaje
					v.luego = v.nivel and true or nil
				end
			end
		end
		valor[id] = v
	end
	if not v then return end
	if v.luego then return nil, not v.chica and v or nil end
	local desde = m and not v.chica and not v.tuya and desdeAca(v, m)
	if desde then return nil, { p = v.p, suma = v.suma, pega = v.pega, ranura = v.ranura, vacio = v.vacio, nivel = desde, luego = true } end
	return v
end
-- Cuánto te mejora hoy una mazmorra, o un solo jefe: la mejor pieza de cada espacio, porque te ponés una sola. Devuelve la suma y en cuántos espacios.
function X.Rinde(m, j)
	local mejor, suma, n = {}, 0, 0
	if X.Ajena(m) then return 0, 0 end
	for _, b in ipairs(X.Botin(m)) do
		if (not j or b.jefe == j) and not b.receta and not b.comun then
			local v = X.Mejora(b.id, m)
			if v and not v.chica and not v.tuya and (not mejor[v.ranura] or v.suma > mejor[v.ranura].suma) then mejor[v.ranura] = v end
		end
	end
	-- con un arma de dos manos no queda lugar para la izquierda: vale la que más mejora de las dos
	local a, b = mejor[16], mejor[17]
	if a and b and a.p.hueco == 16 then mejor[a.suma >= b.suma and 17 or 16] = nil end
	for _, v in pairs(mejor) do suma, n = suma + v.suma, n + 1 end
	return suma, n
end
-- en cuántos espacios te mejora
function X.Cuantas(m, j) return (select(2, X.Rinde(m, j))) end

-- ---- de una pieza a su jefe. Antes lo contestaba otro add-on; ahora, el propio libro.
function X.JefeDe(id)
	if not botin then armarBotin() end
	return jefePor[id]
end
function G.JefeDe(id)
	local j = X.JefeDe(id)
	if j then return j.maz.z, j.k, j.raro end
end
function G.AbrirJefe(id)
	local j = X.JefeDe(id)
	if not j then return false end
	G.Libro.VerMazmorra(j.maz, j, "botin", id)
	return true
end

-- ---- dónde estás
function X.Aca()
	if not (IsInInstance and select(1, IsInInstance())) then return end
	local nombre, _, _, _, _, _, _, inst = GetInstanceInfo()
	nombre, inst = visible(nombre), visible(inst)
	for _, m in ipairs(G.Maz) do if inst and m.inst == inst or nombre and (m.nombre == nombre or por[nombre] == m) then return m end end
end

-- ---- los hechizos. El nombre, el ícono y el texto los da el juego, en su idioma; si no conoce ese número, el renglón no va.
function X.Hechizo(h)
	local n = C_Spell and C_Spell.GetSpellName and visible(C_Spell.GetSpellName(h.id))
	if type(n) ~= "string" or n == "" then n = h.nombre end
	if not n then return end
	local t = C_Spell and C_Spell.GetSpellDescription and visible(C_Spell.GetSpellDescription(h.id))
	if type(t) ~= "string" or t:gsub("%s", "") == "" then
		t = nil
		if C_Spell and C_Spell.RequestLoadSpellData then pcall(C_Spell.RequestLoadSpellData, h.id) end
	end
	return n, C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(h.id) or "Interface\\Icons\\INV_Misc_QuestionMark", t
end
function X.Hechizos(j)
	local L = {}
	for _, h in ipairs(j.hechizos) do
		local n, i, t = X.Hechizo(h)
		if n then L[#L + 1] = { id = h.id, nombre = n, icono = i, texto = t, senas = h.senas, cuando = h.cuando } end
	end
	return L
end
-- qué hace, dicho en palabras, para cuando el juego no trae el texto
local HACE = { h = "Cura.", t = "Asusta: salís corriendo unos segundos.", s = "Aturde.", d = "Te deja unos segundos fuera de la pelea.", r = "No te deja moverte.", k = "No te deja lanzar hechizos.", x = "Llama a otros a pelear.", a = "Alcanza a varios a la vez.", b = "Deja una herida que sangra.", f = "Se enfurece y pega más fuerte.", q = "Te empuja lejos.", u = "Por unos segundos, las curaciones te sirven menos." }
function X.EnPalabras(h)
	local t = {}
	for c in h.senas:gmatch(".") do if HACE[c] then t[#t + 1] = HACE[c] end end
	return table.concat(t, " ")
end
local QUITA = { m = "Es magia: se puede quitar.", c = "Es una maldición: se puede quitar.", v = "Es veneno: se puede quitar.", e = "Es una enfermedad: se puede quitar." }
function X.Cuando(h)
	local c = h.cuando
	local t = c == "n" and "La usa apenas aparece." or c == "e" and "La usa al empezar la pelea." or c == "z" and "La usa al morir." or c == "bajo" and "La usa cuando le queda poca vida." or tonumber(c or "") and "La usa cuando le queda " .. c .. "% de vida." or "La usa cada tanto durante la pelea."
	for k, q in pairs(QUITA) do if h.senas:find(k, 1, true) then t = t .. " " .. q end end
	if h.senas:find("i", 1, true) then t = t .. " Se puede cortar." end
	return t
end

-- los que giran un rato pegándole a todo lo que tienen al lado: solo el de Herod, que lo confirman las guías de WoW Forever
local GIRA = { [8989] = true }
-- ---- el resumen de un jefe, armado con lo que hacen sus hechizos: tres puntos para todos y consejos para cada papel
local function y(L) return #L == 1 and L[1] or #L > 1 and table.concat(L, ", ", 1, #L - 1) .. " y " .. L[#L] or nil end
function X.Resumen(j)
	local H = X.Hechizos(j)
	if #H == 0 then return end
	local de = {} -- por seña, los nombres
	for _, h in ipairs(H) do for c in h.senas:gmatch(".") do de[c] = de[c] or {} table.insert(de[c], h) end end
	local function con(c, max)
		local n = {}
		for k, h in ipairs(de[c] or {}) do if k <= (max or 2) then n[k] = h.nombre end end
		return y(n)
	end
	local R = { puntos = {}, Tanque = {}, Sanador = {}, ["Daño"] = {} }
	local function punto(t) if #R.puntos < 3 then table.insert(R.puntos, t) end end
	local function para(q, t) if #R[q] < 3 then table.insert(R[q], t) end end
	local curaYcorta
	for _, h in ipairs(de.h or {}) do if h.senas:find("i", 1, true) then curaYcorta = h.nombre end end
	if curaYcorta then punto("Se cura con " .. curaYcorta .. ": hay que cortarlo.") elseif de.h then punto("Se cura con " .. con("h", 1) .. ".") end
	if de.f then
		local c = de.f[1].cuando
		punto((tonumber(c or "") and "Cuando le queda " .. c .. "% de vida se enfurece" or c == "bajo" and "Con poca vida se enfurece" or "Se enfurece") .. " y pega más fuerte (" .. con("f", 1) .. ").")
	end
	if de.x then punto("Llama a otros a pelear (" .. con("x", 1) .. ").") end
	if de.t then punto("Asusta con " .. con("t", 1) .. ": salís corriendo unos segundos.") end
	if de.a then punto("Hiere a varios a la vez con " .. con("a") .. ".") end
	if de.d then punto("Deja a uno fuera de la pelea con " .. con("d", 1) .. ".") end
	if de.s then punto("Aturde con " .. con("s", 1) .. ".") end
	if de.u then punto("Con " .. con("u", 1) .. ", las curaciones sirven menos.") end
	if #R.puntos == 0 then
		local n = {}
		for k = 1, math.min(4, #H) do n[k] = H[k].nombre end
		punto((#n == 1 and "Además de pegar, usa " or "Además de pegar, usa: ") .. y(n) .. ".")
	end

	if de.q then para("Tanque", "Ponete de espaldas a una pared: " .. con("q", 1) .. " te empuja.") end
	if de.t or de.s then para("Tanque", "Mientras " .. (de.t and "corrés asustado" or "estás aturdido") .. ", otro puede recibir los golpes: volvé a llamarle la atención.") end

	for _, q in ipairs({ { "m", "la magia de " }, { "v", "el veneno de " }, { "c", "la maldición de " }, { "e", "la enfermedad de " } }) do
		if de[q[1]] then para("Sanador", "Si podés, quitá " .. q[2] .. con(q[1]) .. ".") end
	end
	if de.a then para("Sanador", "Preparate para curar a varios cuando usa " .. con("a", 1) .. ".") end
	if de.k then para("Sanador", con("k", 1) .. " no te deja lanzar hechizos: curá antes.") end
	if de.u then para("Sanador", "Curá antes de que baje mucho: con " .. con("u", 1) .. " las curaciones rinden menos.") end

	if curaYcorta then para("Daño", "Cortale " .. curaYcorta .. ".") elseif de.i then para("Daño", "Si podés, cortale " .. con("i") .. ".") end
	for _, h in ipairs(H) do if GIRA[h.id] then para("Daño", "Si peleás de cerca, alejate cuando usa " .. h.nombre .. " y volvé cuando termina.") end end
	-- que llama a otros o que se enfurece va como dato, sin orden: qué hacer depende del jefe, y las guías a veces dicen lo contrario
	-- el papel sin nada propio queda vacío, y no se muestra
	return R
end
-- tu papel, según la rama que usa el libro para tu equipo
function X.Papel()
	local E = G.R and G.R.equipo
	local r = E and E.rama and E.rama.nombre or ""
	return (r == "Protección" or r == "Guardián") and "Tanque" or (r == "Sagrado" or r == "Disciplina" or r == "Restauración") and "Sanador" or "Daño"
end

-- ---- las misiones: solo las de tu facción y tu clase. estado: 1 en curso, 2 lista para entregar, 3 la podés tomar, 4 pide más nivel, 5 hecha
local function sitio(s)
	local z, u, x, y2 = s:match("^(.-),(%d+),([%d%.]+),([%d%.]+)$")
	if z then return { zona = z, mapa = tonumber(u), x = tonumber(x), y = tonumber(y2) } end
end
function X.Misiones(m)
	if not m.misiones then
		m.misiones = {}
		local yo, clase = G.esHorda and "H" or "A", select(2, UnitClass("player"))
		for _, s in ipairs(m.m) do
			local c = partir(s, ";")
			if (c[5] == "" or c[5] == yo) and (c[6] == "" or (" " .. c[6] .. " "):find(" " .. clase .. " ", 1, true)) then
				local q = { id = tonumber(c[1]), nombre = c[2], nivel = tonumber(c[3]) or 0, desde = tonumber(c[4]) or 0, da = c[7], daEn = sitio(c[8]), recibe = c[9] ~= "=" and c[9] or nil, recibeEn = sitio(c[10]), antes = tonumber(c[11]) or 0, antesNombre = c[12], premios = numeros(c[13]), pide = c[14], previa = (c[15] or ""):find("p") and true, entrada = (c[15] or ""):find("e") and true, dentro = (c[15] or ""):find("a") and true, alFinal = (c[15] or ""):find("s") and true }
				table.insert(m.misiones, q)
			end
		end
	end
	local nivel = visible(UnitLevel("player")) or 1
	local function si(n, id) local fn = C_QuestLog and C_QuestLog[n] local ok, v = pcall(fn or error, id) return ok and visible(v) == true end
	for k, q in ipairs(m.misiones) do
		q.k = k
		q.estado = si("IsQuestFlaggedCompleted", q.id) and 5 or si("IsOnQuest", q.id) and (si("ReadyForTurnIn", q.id) and 2 or 1) or q.desde > nivel and 4 or 3
		q.falta = q.antes > 0 and q.estado == 3 and not si("IsQuestFlaggedCompleted", q.antes) or nil
	end
	G.Motor.ordenar(m.misiones, function(a, b)
		if (a.previa or false) ~= (b.previa or false) then return not a.previa end -- los pasos que se hacen en otro lado, al final
		if a.estado ~= b.estado then return a.estado < b.estado end
		if (a.falta or false) ~= (b.falta or false) then return not a.falta end
		if a.desde ~= b.desde then return a.desde < b.desde end
		return a.k < b.k
	end)
	return m.misiones
end

-- dónde está quien la da: { zona }. Si esta lista no lo dice, lo que saben los pasos de las misiones. Las que se toman adentro ya lo dicen aparte
function X.DondeLaDan(q)
	if q.daEn or q.dentro then return q.daEn end
	local z = G.Misiones.DondeSeToma(q.id)
	return z and { zona = z } or nil
end

-- ---- el plan de una visita: qué hacer ahí con tu personaje, hoy. Lo usan la portada de cada mazmorra e Inicio.
local PARTE = { Cementerio = "el Cementerio", Biblioteca = "la Biblioteca", ["Armería"] = "la Armería", Catedral = "la Catedral", Este = "el ala este", Oeste = "el ala oeste", Norte = "el ala norte", Inferior = "la parte inferior", Superior = "la parte superior" }
local NUMERO = { "Una", "Dos", "Tres", "Cuatro", "Cinco", "Seis", "Siete", "Ocho", "Nueve", "Diez" }
local function cuantas(n) return NUMERO[n] or tostring(n) end
local function nombres(T, max) -- los primeros, y cuántos quedan
	local n = {}
	for k = 1, math.min(max, #T) do n[k] = T[k] end
	if #T > max then n[max + 1] = (#T - max) .. " más" end
	return y(n)
end
function X.Visita(m)
	local nivel = visible(UnitLevel("player")) or 1
	local W = { m = m, ajena = X.Ajena(m), piezas = {}, luego = {}, tomar = {}, adentro = {}, curso = {}, entregar = {}, despues = {}, dificil = m.niv[1] > nivel }
	local vista = {}
	for _, b in ipairs(X.Botin(m)) do
		if not vista[b.id] and not b.receta and not b.comun then
			vista[b.id] = true
			local v, l = X.Mejora(b.id, m)
			if v and not v.chica and not v.tuya then W.piezas[#W.piezas + 1] = b b.vale = v.suma elseif l and not l.tuya then W.luego[#W.luego + 1] = { b = b, nivel = l.nivel } end
		end
	end
	local todas, hechas = 0, 0
	for _, q in ipairs(X.Misiones(m)) do
		if not q.previa or q.estado < 3 then
			todas = todas + 1
			if q.estado == 5 then hechas = hechas + 1
			elseif q.estado == 1 then table.insert(W.curso, q)
			elseif q.estado == 2 then table.insert(W.entregar, q)
			elseif q.estado == 4 or q.falta then table.insert(W.despues, q)
			else table.insert(q.dentro and W.adentro or W.tomar, q) end
		end
	end
	W.todas, W.hechas = todas, hechas
	-- por dónde empezar: la parte de tu nivel donde más ganás; si no tiene partes, el jefe que suelta lo que más te mejora
	local porParte, porJefe = {}, {}
	for _, b in ipairs(W.piezas) do
		local j = b.jefe
		if j then
			porJefe[j] = (porJefe[j] or 0) + 1
			if j.parte then porParte[j.parte] = (porParte[j.parte] or 0) + 1 end
		end
	end
	W.porParte = porParte
	if m.p then
		local mejor
		for _, q in ipairs(m.p) do
			if q[2] <= nivel and nivel <= q[3] and (not mejor or (porParte[q[1]] or 0) > (porParte[mejor[1]] or 0)) then mejor = q end
		end
		W.parte = mejor
	end
	for _, b in ipairs(W.piezas) do
		if b.jefe and (not W.mejor or b.vale > W.mejor.vale) then W.mejor, W.suelta = b, porJefe[b.jefe] end
	end
	return W
end
-- los renglones de "Para vos, hoy": { título, detalle, botón, página }. Hasta cuatro.
function X.Consejos(W)
	local m, T = W.m, {}
	local nivel = visible(UnitLevel("player")) or 1
	-- 1. lo que te mejora
	local n = #W.piezas
	if W.ajena then T[1] = { "Queda en una ciudad de " .. W.ajena, "Te van a atacar al llegar. Por eso no te la aconsejo ni cuento sus piezas." }
	elseif n > 0 then
		local raros, sueltas, de, visto = 0, 0, {}, {}
		for _, b in ipairs(W.piezas) do
			if not b.jefe then sueltas = sueltas + 1
			else
				if b.jefe.raro then raros = raros + 1 end
				if not visto[b.jefe] then visto[b.jefe] = true de[#de + 1] = b.jefe.nombre end
			end
		end
		local d
		if m.p and next(W.porParte) then
			local e = {}
			for _, q in ipairs(m.p) do local c = W.porParte[q[1]] if c then e[#e + 1] = { c, "en " .. (PARTE[q[1]] or q[1]) } end end
			if sueltas > 0 then e[#e + 1] = { sueltas, "de enemigos comunes" } end
			if #e == 1 and e[1][1] == n then d = (n == 1 and "Sale " or "Salen ") .. e[1][2]
			else
				local t = {}
				for k, q in ipairs(e) do t[k] = (k == 1 and cuantas(q[1]) or cuantas(q[1]):lower()) .. " " .. q[2] end
				d = y(t)
			end
		elseif #de > 0 then d = (n - sueltas == 1 and "La suelta " or "Las sueltan ") .. nombres(de, 2)
			if #de > 3 then d = "Salen de " .. #de .. " jefes distintos" end
			if #de == 1 and n - sueltas > 1 then d = "Las suelta " .. de[1] end
			if sueltas > 0 then d = d .. ". " .. cuantas(sueltas) .. (sueltas == 1 and " es de enemigos comunes" or " son de enemigos comunes") end
		else d = n == 1 and "La sueltan enemigos comunes, no un jefe" or "Las sueltan enemigos comunes, no los jefes"
		end
		if raros == n or raros * 2 >= n then
			d = d .. ". " .. (raros == n and (n == 1 and "Es un jefe raro: no siempre está" or #de == 1 and "Es un jefe raro: no siempre está" or "Son jefes raros: no siempre están") or cuantas(raros) .. (raros == 1 and " es de un jefe raro, que no siempre está" or " son de jefes raros, que no siempre están"))
		end
		local e = X.Cuantas(m)
		T[1] = { n == 1 and "1 pieza te mejora" or n .. " piezas te mejoran" .. (e < n and (e == 1 and ", en 1 espacio" or ", en " .. e .. " espacios") or ""), d .. ".", "Ver botín", "botin" }
	else
		local l, desde = #W.luego, 99
		for _, q in ipairs(W.luego) do desde = math.min(desde, q.nivel) end
		T[1] = { "Hoy ninguna pieza te mejora", l > 0 and (l == 1 and "Hay una que te va a servir desde el nivel " or "Hay " .. l .. " que te van a servir, la primera desde el nivel ") .. desde .. "." or W.dificil and "Todavía es difícil para vos: es desde el nivel " .. m.niv[1] .. "." or "Lo que llevás puesto es mejor, o lo de acá no es para tu clase.", "Ver botín", "botin" }
	end
	-- 2. las misiones de hoy
	local t, a, c, e = #W.tomar, #W.adentro, #W.curso, #W.entregar
	local function de(L) local x = {} for k, q in ipairs(L) do x[k] = q.nombre end return x end
	if t > 0 then
		local q = W.tomar[1]
		local quien = (q.da or "") ~= "" and G.Quien(q.da) .. (X.DondeLaDan(q) and ", en " .. X.DondeLaDan(q).zona or "") or nil
		local d = t == 1 and q.nombre .. "." .. (quien and " La da " .. quien .. "." or "") or nombres(de(W.tomar), 2) .. "." .. (quien and " La primera la da " .. quien .. "." or "")
		if c > 0 then d = d .. (c == 1 and " Otra ya la tenés." or " Otras " .. c .. " ya las tenés.") end
		T[2] = { t == 1 and "1 misión para tomar antes de entrar" or t .. " misiones para tomar antes de entrar", d, "Ver misiones", "misiones" }
	elseif c > 0 then T[2] = { c == 1 and "Ya tenés una misión de acá" or "Ya tenés " .. c .. " misiones de acá", nombres(de(W.curso), 3) .. ".", "Ver misiones", "misiones" }
	elseif a > 0 then T[2] = { a == 1 and "1 misión que se toma adentro" or a .. " misiones que se toman adentro", nombres(de(W.adentro), 3) .. ".", "Ver misiones", "misiones" }
	elseif e > 0 then T[2] = { e == 1 and "Tenés una misión para entregar" or "Tenés " .. e .. " misiones para entregar", nombres(de(W.entregar), 3) .. ".", "Ver misiones", "misiones" }
	elseif W.todas == 0 then T[2] = { "Sin misiones para vos", "No conozco misiones de acá para tu facción y tu clase." }
	elseif #W.despues == 0 then T[2] = { "Ya hiciste todas sus misiones", W.hechas == 1 and "Era una sola." or "Eran " .. W.hechas .. "." }
	end
	-- 3. las que vienen después
	local s = #W.despues
	if s > 0 then
		local por, pide, niveles = {}, 0, {}
		for _, q in ipairs(W.despues) do
			if q.estado == 4 then
				if not por[q.desde] then por[q.desde] = 0 niveles[#niveles + 1] = q.desde end
				por[q.desde] = por[q.desde] + 1
			else pide = pide + 1 end
		end
		table.sort(niveles)
		local d
		if #niveles == 1 then d = por[niveles[1]] == s and (s == 1 and "Se toma" or "Se toman") .. " desde el nivel " .. niveles[1] or cuantas(por[niveles[1]]) .. " desde el nivel " .. niveles[1]
		elseif #niveles == 2 and s - pide == 2 then d = "Una desde el nivel " .. niveles[1] .. " y otra desde el " .. niveles[2]
		elseif #niveles > 1 then d = "Desde el nivel " .. niveles[1] .. " hasta el " .. niveles[#niveles] end
		if pide > 0 then
			local otra = s == 1 and "pide hacer otra antes" or pide == s and "piden hacer otra antes" or pide == 1 and "una pide hacer otra antes" or cuantas(pide):lower() .. " piden hacer otra antes"
			d = d and d .. "; " .. otra or otra:gsub("^%l", string.upper)
		end
		T[#T + 1] = { s == 1 and "1 misión más adelante" or s .. " misiones más adelante", d .. ".", T[2] == nil and "Ver misiones" or nil, "misiones" }
	end
	-- 4. por dónde empezar
	if not W.ajena then
		local q, j = W.parte, W.mejor and W.mejor.jefe
		if q then
			local c = 0
			for _, o in ipairs(m.p) do if o[2] <= nivel and nivel <= o[3] then c = c + 1 end end
			local suelta = W.porParte[q[1]]
			T[#T + 1] = { "Empezá por " .. (PARTE[q[1]] or q[1]), c == 1 and "Es la parte de tu nivel: " .. q[2] .. " a " .. q[3] .. "." or suelta and "Es de tu nivel, y es donde más piezas te sirven." or "Es de tu nivel: " .. q[2] .. " a " .. q[3] .. ".", m.mapa and "Ver mapa" or nil, "mapa" }
		elseif j and #leerJefes(m) > 1 then T[#T + 1] = { "El que más te sirve: " .. j.nombre, "Suelta " .. (G.Con((G.Juego.Ficha(W.mejor.id)) or (G.Pieza(W.mejor.id) or {}).nombre, W.mejor.id) or "la pieza") .. ", lo que más te mejora" .. (W.suelta == 2 and ", y otra más." or W.suelta > 2 and ", y " .. W.suelta - 1 .. " más." or ".") .. (j.raro and " No siempre está." or ""), j.piso and m.mapa and "Ver mapa" or nil, "mapa", j }
		elseif W.dificil then T[#T + 1] = { "Todavía no es para tu nivel", "Es para niveles " .. m.niv[1] .. " a " .. m.niv[2] .. ". Te " .. (m.niv[1] - nivel == 1 and "falta uno" or "faltan " .. (m.niv[1] - nivel)) .. "." }
		elseif nivel > m.niv[2] then T[#T + 1] = { "Te queda fácil", "Es para niveles " .. m.niv[1] .. " a " .. m.niv[2] .. ", y ya tenés " .. nivel .. "." } end
	end
	return T
end
-- La que más te conviene hoy: entre las de tu nivel, la que más te mejora; si empatan, la que más misiones tiene para tomar; después, la más pareja con tu nivel.
-- cual: 1 te conviene, 2 es de tu nivel pero hoy no te da nada nuevo, 3 es la próxima que se abre
-- De la que más conviene hoy a la que menos: cuánto te mejora entre todos los espacios, las misiones que podés hacer ahí y qué tan cerca está de tu nivel.
function X.PorConveniencia(M)
	local nivel = visible(UnitLevel("player")) or 1
	local L, T, dato = {}, {}, {}
	for _, m in ipairs(M) do
		local mis = 0
		for _, q in ipairs(X.Misiones(m)) do if not q.previa and (q.estado == 3 and not q.falta or q.estado == 1) then mis = mis + 1 end end
		local vale, n = X.Rinde(m)
		L[#L + 1] = { m = m, vale = vale, n = n, mis = mis, lejos = math.abs((m.niv[1] + m.niv[2]) / 2 - nivel) }
	end
	G.Motor.ordenar(L, function(a, b)
		if a.vale ~= b.vale then return a.vale > b.vale end
		if a.mis ~= b.mis then return a.mis > b.mis end
		if a.lejos ~= b.lejos then return a.lejos < b.lejos end
		return a.m.k < b.m.k
	end)
	for k, a in ipairs(L) do T[k], dato[k] = a.m, a.n + a.mis end
	return T, dato[1]
end
function X.DelDia()
	local nivel = visible(UnitLevel("player")) or 1
	local M, prox = {}, nil
	for _, m in ipairs(G.Maz) do
		if not m.banda and not G.Cerrada(m.z) and not X.Ajena(m) then
			if m.niv[1] <= nivel and nivel <= m.niv[2] then M[#M + 1] = m
			elseif m.niv[1] > nivel and (not prox or m.niv[1] < prox.niv[1]) then prox = m end
		end
	end
	local T, rinde = X.PorConveniencia(M)
	-- primero una a la que se llega sin cruzar territorio de la otra facción; si la que más conviene queda allá, va como opción (pedido del 1/1/2027)
	if T[1] and X.Lejana(T[1]) then
		for k = 2, #T do if not X.Lejana(T[k]) then return T[k], rinde > 0 and 1 or 2, T[1] end end
	end
	if T[1] then return T[1], rinde > 0 and 1 or 2 end
	return prox, prox and 3 or nil
end

-- Mirar todas las piezas de las mazmorras de tu nivel lleva unas centésimas: se hace de a poquito, entre cuadro y cuadro, para que el juego no se trabe.
-- Devuelve si ya está hecho; si no, lo empieza y avisa al terminar.
local listo, tarea, avisar
local obrero = CreateFrame("Frame")
obrero:Hide()
obrero:SetScript("OnUpdate", function(self)
	local E, hasta = G.R and G.R.equipo, debugprofilestop() + 4
	if not E or E ~= tarea.E then return self:Hide() end
	while tarea.L[tarea.k] do
		X.Mejora(tarea.L[tarea.k])
		tarea.k = tarea.k + 1
		if debugprofilestop() > hasta then return end
	end
	self:Hide()
	listo = E
	if avisar then avisar() end
end)
function X.Preparar(alTerminar)
	local E = G.R and G.R.equipo
	if not E then return false end
	X.Precargar()
	if listo == E then return true end
	avisar = alTerminar
	if tarea and tarea.E == E and obrero:IsShown() then return false end
	local nivel, T = visible(UnitLevel("player")) or 1, {}
	for _, m in ipairs(G.Maz) do
		if not m.banda and m.niv[1] <= nivel and nivel <= m.niv[2] and not G.Cerrada(m.z) and not X.Ajena(m) then
			for _, b in ipairs(X.Botin(m)) do if not b.receta and not b.comun then T[#T + 1] = b.id end end
		end
	end
	tarea = { E = E, L = T, k = 1 }
	obrero:Show()
	return false
end

-- ---- buscar en jefes, objetos, misiones y mazmorras. { tipo, nombre, detalle, icono, maz, jefe, id }
local indice, mirado
local function armarIndice()
	indice, mirado = {}, GetTime()
	local porId = {}
	local function mas(t, extra)
		t.clave = Z.sinTildes(t.nombre .. " " .. (extra or ""))
		t.solo = Z.sinTildes(t.nombre)
		indice[#indice + 1] = t
	end
	for _, m in ipairs(G.Maz) do
		mas({ tipo = "Mazmorra", orden = 2, nombre = m.nombre, detalle = m.en, maz = m, banda = m.banda })
		for _, j in ipairs(leerJefes(m)) do mas({ tipo = "Jefe", orden = 1, nombre = j.nombre, detalle = m.nombre, maz = m, jefe = j }) end
		for _, b in ipairs(X.Botin(m)) do
			local p = G.Pieza(b.id)
			local suyo = visible((G.Juego.Ficha(b.id)))
			local n = suyo or p and p.nombre
			local ya = porId[b.id]
			if ya then -- la misma pieza, un solo renglón
				ya.veces = ya.veces + 1
				if ya.maz ~= m then ya.otro = true else ya.jefe = nil end
				ya.detalle = ya.maz.nombre .. (ya.otro and " y otros lugares" or ", " .. ya.veces .. " jefes")
				if b.jefe then ya.extra = (ya.extra or "") .. " " .. b.jefe.nombre ya.clave = ya.clave .. " " .. Z.sinTildes(b.jefe.nombre) end
			elseif n then
				porId[b.id] = { veces = 1, sinCargar = not suyo or nil, extra = b.jefe and b.jefe.nombre,  tipo = b.receta and "Receta" or "Objeto", orden = 3, nombre = G.Con(n, b.id), detalle = m.nombre .. (b.jefe and ", " .. b.jefe.nombre or ""), id = b.id, maz = m, jefe = b.jefe, calidad = p and p.calidad }
				mas(porId[b.id], b.jefe and b.jefe.nombre)
			end
		end
		for _, q in ipairs(X.Misiones(m)) do mas({ tipo = "Misión", orden = 4, nombre = q.nombre, detalle = m.nombre, maz = m, mision = q.id }) end
	end
end
function X.Buscar(s)
	if not indice then armarIndice()
	elseif GetTime() - mirado > 3 then -- el juego va cargando los nombres: los que faltaban se ponen al día
		mirado = GetTime()
		for _, t in ipairs(indice) do
			local n = t.sinCargar and visible((G.Juego.Ficha(t.id)))
			if n then n = G.Con(n, t.id) t.nombre, t.solo, t.clave, t.sinCargar = n, Z.sinTildes(n), Z.sinTildes(n .. " " .. (t.extra or "")), nil end
		end
	end
	local L = {}
	for _, t in ipairs(indice) do
		local a = t.clave:find(s, 1, true)
		if a then
			t.va = t.solo:sub(1, #s) == s and 1 or t.solo:find(" " .. s, 1, true) and 2 or t.solo:find(s, 1, true) and 3 or 4
			L[#L + 1] = t
		end
	end
	G.Motor.ordenar(L, function(a, b)
		if a.va ~= b.va then return a.va < b.va end
		if a.orden ~= b.orden then return a.orden < b.orden end
		return Z.antes(a.nombre, b.nombre)
	end)
	return L
end

-- ---- la comprobación para hacer en el juego: /grimorio mazmorras. Dice qué anda y qué no, y el libro ya sabe qué hacer si algo falta.
function X.Comprobar()
	local L = {}
	local function mas(n, si, t, normal) L[#L + 1] = { n, si, t, normal } end -- normal: que diga que no, no es una falla
	local t = UIParent:CreateTexture()
	local ok = pcall(t.SetTexture, t, "Interface\\EncounterJournal\\UI-EncounterJournalTextures")
	local arch = ok and visible(t.GetTextureFileID and t:GetTextureFileID() or t:GetTexture())
	mas("Dibujos del diario", arch and arch ~= 0, tostring(arch))
	ok = pcall(function() SetPortraitTextureFromCreatureDisplayID(t, 2041) end)
	mas("Retratos de los jefes", ok and SetPortraitTextureFromCreatureDisplayID ~= nil, "Herod")
	local cargas, malas = 0, {}
	for _, m in ipairs(G.Maz) do
		if m.carga then
			local bien = pcall(t.SetTexture, t, m.carga[1])
			local num = bien and visible(t.GetTextureFileID and t:GetTextureFileID() or t:GetTexture())
			cargas = cargas + 1
			if not num or num == 0 then malas[#malas + 1] = m.nombre end
		end
	end
	mas("Láminas de las mazmorras nuevas", #malas == 0, #malas == 0 and cargas .. " dibujos" or "faltan: " .. table.concat(malas, ", "))
	local planos, sin = 0, {}
	for _, m in ipairs(G.Maz) do
		for piso = 1, m.mapa and #m.pisos or 0 do
			for k = 1, 2 do
				local bien, si = pcall(t.SetTexture, t, "Interface\\AddOns\\GrimorioDeOro\\Arte\\Planos\\" .. m.mapa[1] .. piso .. "_" .. k .. ".blp")
				planos = planos + 1
				if not bien or si == false then sin[#sin + 1] = m.mapa[1] .. piso .. "_" .. k end
			end
		end
	end
	mas("Planos de las mazmorras", planos > 0 and #sin == 0, #sin == 0 and planos .. " dibujos" or "faltan " .. #sin .. " de " .. planos .. ": " .. table.concat(sin, ", ", 1, math.min(3, #sin)))
	t:Hide()
	local niveles = EJ_GetNumTiers and select(2, pcall(EJ_GetNumTiers))
	local primera = niveles and EJ_GetInstanceByIndex and select(3, pcall(EJ_GetInstanceByIndex, 1, false))
	mas("Datos del diario de Blizzard", type(primera) == "string", tostring(visible(niveles)) .. " " .. tostring(visible(primera)), true)
	local n = C_Spell and C_Spell.GetSpellName and visible(C_Spell.GetSpellName(8989))
	mas("Habilidades en tu idioma", type(n) == "string", tostring(n))
	local q = C_QuestLog and (C_QuestLog.GetTitleForQuestID and visible(C_QuestLog.GetTitleForQuestID(1053)))
	mas("Nombres de las misiones", type(q) == "string", tostring(q))
	return L
end
