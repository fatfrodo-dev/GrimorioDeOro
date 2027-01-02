-- Lo que cambia el consejo según lo que tu personaje de verdad tiene: sus talentos, si juega solo o en grupo y el encantamiento del arma.
-- Los valores de cada talento salen de los archivos del juego (1.60.1); cuánto pesan, de WoWSims Forever, que solo mide a nivel 60: más abajo es una cuenta con lo mismo.
-- Detalle y fuentes de cada renglón: addon/estudio-talentos/condiciones.json. Si el juego no contesta por un talento, vale lo de antes y no se nombra.
local _, G = ...
local T = {}
G.Talento = T

-- ---- la llave de Mi personaje: solo o en grupo. Se recuerda por personaje; sin tocarla, solo
function T.EnGrupo() return G.PJ.grupo == true end
-- El aguante no suma daño: cuánto vale es un criterio. En grupo y haciendo daño, la mitad; el que tanquea y el que cura, como siempre
function T.PesaMitad(peso) return T.EnGrupo() and peso.arma ~= "e" and not peso.heal end

-- ---- lo que enseña cada talento. nodo: su lugar en el árbol; h: su hechizo, para el nombre y el dibujo del juego; r: la rama (0, vale para todas); desde: el nivel en que se puede empezar; max: sus puntos
-- int: el Intelecto también suma poder de ataque o con hechizos. { a = a cuál, da = cuánto por punto de Intelecto, con todo }
-- crit: los críticos pegan más: el peso de Crítico es para quien lo tiene completo; sin él se divide por ese número
-- por: agranda un atributo, { cuál, cuánto con todo }
local LISTA = {
	PALADIN = {
		{ nodo = 110882, h = 1311084, r = 3, desde = 35, max = 5, int = { { "sp", 0.6 } } },
		{ nodo = 105693, h = 20049, r = 3, desde = 30, max = 3, crit = 1.17 },
		{ nodo = 113630, h = 20262, r = 0, desde = 10, max = 5, por = { { "str", 0.1, true } } },
		{ nodo = 105630, h = 20143, r = 0, desde = 20, max = 5, por = { { "sta", 0.1 }, { "arm", 0.1 } } },
	},
	WARRIOR = { { nodo = 105928, h = 12319, r = 2, desde = 35, max = 3, crit = 1.29 }, { nodo = 105947, h = 16493, r = 1, desde = 25, max = 2, crit = 1.1 } },
	HUNTER = {
		{ nodo = 105008, h = 1223984, r = 2, desde = 15, max = 5, int = { { "rap", 1 } } },
		{ nodo = 105002, h = 19485, r = 2, desde = 25, max = 5, crit = 1.19 },
		{ nodo = 110859, h = 19168, r = 0, desde = 35, max = 5, por = { { "agi", 0.15 } } },
	},
	SHAMAN = {
		{ nodo = 104755, h = 415140, r = 2, desde = 15, max = 3, int = { { "ap", 0.73 } } },
		{ nodo = 104744, h = 30812, r = 2, desde = 30, max = 2, int = { { "sp", 0.24 } } },
		{ nodo = 104766, h = 16089, r = 1, desde = 35, max = 5, crit = 2.02 },
		{ nodo = 104747, h = 16256, r = 2, desde = 25, max = 5, crit = 1.31 },
		{ nodo = 104746, h = 16252, r = 0, desde = 25, max = 5, por = { { "sta", 0.1 } } },
	},
	MAGE = {
		{ nodo = 105806, h = 400574, r = 1, desde = 20, max = 1, explosion = true },
		{ nodo = 105800, h = 11232, r = 1, desde = 30, max = 5, mente = 0.25 },
		{ nodo = 105803, h = 18462, r = 1, desde = 25, max = 3, mana = 0.5 },
		{ nodo = 105794, h = 11119, r = 2, desde = 15, max = 5, crit = 1.71 },
		{ nodo = 105777, h = 11207, r = 3, desde = 15, max = 5, crit = 2.03 },
	},
	WARLOCK = {
		{ nodo = 105917, h = 427712, r = 1, desde = 20, max = 3, crit = 1.78 },
		{ nodo = 105883, h = 17959, r = 3, desde = 20, max = 5, crit = 1.55 },
		{ nodo = 105907, h = 18697, r = 0, desde = 10, max = 5, por = { { "sta", 0.15 } } },
	},
	DRUID = {
		{ nodo = 104932, h = 16909, r = 1, desde = 25, max = 5, crit = 1.82 },
		{ nodo = 104958, h = 17003, r = 0, desde = 10, max = 5, por = { { "str", 0.1, true }, { "int", 0.1 } } },
	},
}
-- cuánto vale un punto de Intelecto sin esos talentos, por el maná que da: subiendo de nivel y a nivel 60. El tercero: antes de ese nivel vale el orden de las guías, que es para quien todavía no puede tenerlos
local INT = { PALADIN = { [3] = { 0.35, 0.23 } }, HUNTER = { [2] = { 0.36, 0.47, 15 } }, SHAMAN = { [2] = { 0.5, 0.15, 15 } } }
-- El tipo de arma, con todos los puntos: cuánto más rinde el daño del arma. El simulador da bastante más y una guía dice que cualquiera sirve:
-- acá va un tercio, para que decida entre dos armas parecidas y no mande sobre el resto.
local ESPADA, HACHA, MAZA = { e1 = true, e2 = true }, { h1 = true, h2 = true, as = true }, { m1 = true, m2 = true, ba = true }
local ARMA = {
	WARRIOR = { [1] = { nodo = 105944, h = 1290261, desde = 30, max = 5, da = { { ESPADA, 0.1 }, { HACHA, 0.06 }, { MAZA, 0.035 } }, dice = { "Con este talento te conviene una espada.", "Con este talento un hacha te rinde más que una maza.", "" } } },
	ROGUE = { [2] = { nodo = 105727, h = 13960, desde = 30, max = 5, da = { { ESPADA, 0.06 }, { HACHA, 0.06 }, { MAZA, 0.05 } }, dice = { "Con este talento, espada, hacha o maza antes que daga.", "Con este talento, espada, hacha o maza antes que daga.", "Con este talento, espada, hacha o maza antes que daga." } },
		[3] = { nodo = 105748, h = 16511, desde = 30, max = 1, solo16 = true, da = { { { da = true }, 0.27 } }, dice = { "Este golpe pega más fuerte con una daga." } } }, -- 210% con daga y 145% con otra: 4% más de daño en total
}
-- La mano izquierda: lo que suma con todos los puntos. medido: el número de IZQUIERDA (Vestir.lua) ya lo trae adentro
local IZQUIERDA = {
	WARRIOR = { nodo = 105933, h = 23584, desde = 25, max = 5, da = 0.25, medido = { [2] = true } },
	ROGUE = { nodo = 113635, h = 13715, desde = 30, max = 2, da = 1, medido = { [2] = true }, sin = { [1] = true } }, -- Asesinato: no se sabe si lo traía
	HUNTER = { nodo = 110861, h = 1310627, desde = 25, max = 5, da = 0.5, medido = {} },
}
-- el talento que decide si conviene un arma lenta (CLAVE, en Vestir.lua): su hechizo y qué decir
local LENTA = {
	[105696] = { 20375, "Con este talento, un arma lenta te rinde más." }, [104743] = { 17364, "Con este talento, un arma lenta te rinde más." },
	[105748] = { 16511, "Con este talento, un arma lenta te rinde más." }, [105941] = { 12294, "Con este talento, un arma lenta te rinde más." },
}
local function nivel() return G.Juego.visible(UnitLevel("player")) or 1 end
-- qué parte del talento tiene, de 0 a 1. Mirando una rama que no es la suya, lo que tendría a ese nivel si la jugara. nil: el juego no lo dice
local function tiene(t, rama, suya)
	if t.r ~= 0 and t.r ~= rama and rama ~= suya then return 0 end -- los pesos de otra rama (Supervivencia, mientras dispara): esos talentos no los tendría
	if t.r ~= 0 and rama ~= suya then return math.max(0, math.min(1, (nivel() - t.desde + 1) / t.max)) end
	local v = G.Juego.Rango(t.nodo)
	return v and math.max(0, math.min(1, v / t.max))
end

-- p: los pesos de la rama (copia nueva, se puede tocar). rama: la que se mira; suya: la de sus talentos
-- Deja en p.cuenta lo que se usó, para poder contarlo en el "por qué"
function T.Ajustar(clase, p, rama, suya)
	local C, a60 = {}, not p.subiendo
	p.cuenta = C
	if T.PesaMitad(p) then p.sta = (p.sta or 0) / 2 end
	p.grupo = T.EnGrupo()
	local base = INT[clase] and INT[clase][p.num]
	if base and base[3] and nivel() < base[3] then base = nil end
	local suma, sabe = base and base[a60 and 2 or 1], true
	-- los pesos de subir de nivel salen de guías: son para quien tiene los talentos de su nivel. Si te faltan, valen menos; a nivel 60, medidos con todo puesto
	local function falta(t, q, todo)
		local toca = a60 and 1 or math.max(0, math.min(1, (nivel() - t.desde + 1) / t.max))
		return (1 + (todo - 1) * math.min(q, toca)) / (1 + (todo - 1) * toca)
	end
	for _, t in ipairs(LISTA[clase] or {}) do
		if t.r == 0 or t.r == p.num then
			local q = tiene(t, rama, suya)
			if t.int and not q then sabe = false end
			if q then
				if t.int and base then
					local da = 0
					for _, x in ipairs(t.int) do da = da + x[2] * q * (p[x[1]] or 0) end
					suma = suma + da
					if q > 0 then C[#C + 1] = { h = t.h, n = "int", v = da, d = "Con este talento, tu Intelecto también suma " .. (t.int[1][1] == "sp" and "poder con hechizos." or "poder de ataque.") } end
				elseif t.crit and p.crit then
					p.crit = p.crit * falta(t, q, t.crit)
					if q > 0 then C[#C + 1] = { h = t.h, n = "crit", v = p.crit * (1 - 1 / (1 + (t.crit - 1) * q)), d = "Con este talento, tus críticos pegan más." } end
				elseif t.por then
					for _, x in ipairs(t.por) do
						local w = p[x[1]]
						if w then
							local antes = a60 and x[3] and w / (1 + x[2]) or w -- a nivel 60 el simulador ya lo traía puesto
							p[x[1]] = antes * (1 + x[2] * q)
							if q > 0 then C[#C + 1] = { h = t.h, n = x[1] == "arm" and "armor" or x[1], v = p[x[1]] - antes, d = "Con este talento, cada punto de " .. (G.NombreNumero[x[1] == "arm" and "armor" or x[1]]) .. " te suma más." } end
						end
					end
				elseif t.explosion then -- sin Explosión arcana, el mago pega con varias escuelas y el Intelecto le da solo maná
					if q == 0 then
						p.int = p.int * (a60 and 0.37 or nivel() >= t.desde and 0.7 or 1)
						p.escuela = { sar = 0.42 }
						p.sinExplosion = true
					else C[#C + 1] = { h = t.h, n = "int", v = p.int * 0.3, d = "Este hechizo usa tu Intelecto para pegar más." } end
				elseif t.mente and not p.sinExplosion then
					p.int = p.int * falta(t, q, 1 / (1 - t.mente))
					if q > 0 then C[#C + 1] = { h = t.h, n = "int", v = p.int * t.mente * q, d = "Con este talento, cada punto de Intelecto te suma más." } end
				elseif t.mana and p.spi then
					p.spi = p.spi * falta(t, q, 1 / t.mana)
					if q > 0 then C[#C + 1] = { h = t.h, n = "spi", v = p.spi * (1 - 1 / (1 + (1 / t.mana - 1) * q)), d = "Con este talento recuperás maná también peleando." } end
				end
			end
		end
	end
	if base and sabe then p.int = suma end
	local w = ARMA[clase] and ARMA[clase][rama]
	local q = w and tiene(setmetatable({ r = rama }, { __index = w }), rama, suya)
	if q and q > 0 then
		p.porArma = {}
		for k, x in ipairs(w.da) do for tipo in pairs(x[1]) do p.porArma[tipo] = { q * x[2], w.h, w.dice[k] } end end
		p.porArma.solo16 = w.solo16
	end
	local z = IZQUIERDA[clase]
	if z and not (z.sin and z.sin[p.num]) then
		q = G.Juego.Rango(z.nodo)
		if q then
			q = math.max(0, math.min(1, q / z.max))
			p.izquierda = (1 + z.da * q) / (z.medido[p.num] and 1 + z.da or 1)
			if q > 0 then p.izquierdaDe = z.h end
		end
	end
	return p
end
-- todo lo que puede cambiar los pesos, en una palabra: para no rehacerlos si nada cambió
function T.Huella(clase, rama, suya)
	local t = { T.EnGrupo() and "g" or "s" }
	local function va(x, r)
		local q = tiene(r and setmetatable({ r = r }, { __index = x }) or x, rama, suya)
		t[#t + 1] = q and string.format("%.2f", q) or "-"
	end
	for _, x in ipairs(LISTA[clase] or {}) do va(x) end
	if ARMA[clase] and ARMA[clase][rama] then va(ARMA[clase][rama], rama) end
	if IZQUIERDA[clase] then t[#t + 1] = tostring(G.Juego.Rango(IZQUIERDA[clase].nodo)) end
	return table.concat(t, ",")
end
-- cuánto más rinde el daño de un arma de ese tipo
function T.PorTipo(peso, tipo, ranura)
	local x = peso.porArma and peso.porArma[tipo or ""]
	return x and not (peso.porArma.solo16 and ranura == 17) and 1 + x[1] or 1
end

-- El renglón del "por qué": el talento que más mueve esta comparación, con el nombre y el dibujo que da el juego. Nada, si ninguno la cambia.
-- m: la mejora; vieja: lo que llevás en ese lugar; vel(peso, hueco, v): el premio por lenta (Vestir.lua)
function T.Renglon(m, vieja, peso, vel, clave)
	local M, x, y = nil, m.p, vieja and vieja.pieza
	local function prueba(h, v, d) if h and d ~= "" and v > 0 and (not M or v > M.v) then M = { h = h, v = v, d = d } end end
	local a, b = x.st or {}, vieja and vieja.st or {}
	for _, c in ipairs(peso.cuenta or {}) do prueba(c.h, math.abs((a[c.n] or 0) - (b[c.n] or 0)) * c.v, c.d) end
	local pegan = (m.ranura == 16 or m.ranura == 17) and (a.dps or 0) * (peso.dps or 0) or 0
	if pegan > 0 then
		if peso.con and clave and LENTA[clave] and m.ranura == 16 then
			local d = vel(peso, x.hueco, x.vel) - (y and vel(peso, y.hueco, y.vel) or 1)
			if d > 0 then prueba(LENTA[clave][1], pegan * d, LENTA[clave][2]) end
		end
		local t = peso.porArma and peso.porArma[x.tipo]
		if t and not (peso.porArma.solo16 and m.ranura == 17) and not (y and T.PorTipo(peso, y.tipo, m.ranura) >= 1 + t[1]) then prueba(t[2], pegan * t[1], t[3]) end
		if m.ranura == 17 and peso.izquierdaDe then prueba(peso.izquierdaDe, pegan * 0.1, "Con este talento, tu mano izquierda pega más.") end
	end
	if not M or M.v < 0.05 * math.abs(m.suma or 0) then return end
	local S, visible = C_Spell, G.Juego.visible
	local n = S and S.GetSpellName and visible(S.GetSpellName(M.h))
	if type(n) ~= "string" or n == "" then
		if S and S.RequestLoadSpellData then pcall(S.RequestLoadSpellData, M.h) end
		return -- sin el nombre del juego no se nombra: la próxima vez ya lo tiene
	end
	return { icono = S.GetSpellTexture and S.GetSpellTexture(M.h) or "INV_Misc_Book_11", t = n, d = M.d, val = "" }
end

-- ---- el encantamiento del arma. Número del encantamiento = daño que suma a cada golpe (tabla SpellItemEnchantment del juego)
local DANO = { [13] = 3, [14] = 4, [19] = 2, [20] = 3, [21] = 4, [30] = 1, [32] = 2, [33] = 3, [40] = 2, [67] = 1, [77] = 2, [78] = 3, [117] = 4, [118] = 5, [119] = 6, [120] = 7, [241] = 2, [250] = 1, [286] = 2, [287] = 4, [288] = 6, [289] = 8, [290] = 10, [291] = 12, [292] = 14,
	[483] = 6, [484] = 6, [663] = 5, [664] = 7, [805] = 4, [864] = 4, [943] = 3, [963] = 7, [1643] = 8, [1703] = 8, [1895] = 9, [1896] = 9, [1897] = 5, [7657] = 10, [7944] = 10, [8205] = 6 }
-- los que saltan al pegar: el juego no dice cada cuánto, así que no se cuentan y se avisa
local SALTA = { [803] = true, [912] = true, [1894] = true, [1898] = true, [1899] = true, [1900] = true, [7940] = true, [7943] = true }
-- de un enlace: cuánto daño suma a cada golpe, y si tiene uno de los que saltan
function T.Encanto(link)
	local n = tonumber(type(link) == "string" and link:match("item:%d+:(%d+)"))
	return n and DANO[n], n and SALTA[n] and 1 or nil -- números los dos: van con los de la pieza, y ninguno tiene peso propio
end
