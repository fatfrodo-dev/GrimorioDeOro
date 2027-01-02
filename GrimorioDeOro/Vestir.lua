-- Equipo: qué suma cada pieza según tu clase y tus talentos, qué mejoras hay y dónde conseguirlas.
local _, G = ...

local LUGAR = {} -- número de objeto = lugar en G.Piezas
local IDS, PIDE = {}, {} -- lo mismo de cada lugar: su número y el nivel que pide, para no volver a abrirla solo por eso
for k, s in ipairs(G.Piezas) do
	local id, _, _, _, req = strsplit(";", s, 6)
	id = tonumber(id)
	LUGAR[id], IDS[k], PIDE[k] = k, id, tonumber(req)
end
local CAMPOS = { "id", "nombre", "hueco", "tipo", "req", "calidad", "armadura", "dps", "vel", "liga", "numeros", "clase", "fuentes", "efecto", "ilvl" }
local NUMERO = { id = true, hueco = true, req = true, calidad = true, armadura = true, dps = true, vel = true, efecto = true, ilvl = true }
local function abrir(s)
	local t, v = {}, { strsplit(";", s) }
	for k, c in ipairs(CAMPOS) do t[c] = NUMERO[c] and tonumber(v[k]) or v[k] end
	t.st = { armor = t.armadura > 0 and t.armadura or nil, dps = t.dps > 0 and t.dps or nil }
	for n, x in t.numeros:gmatch("(%a[%a%d]-)(%-?%d+)%f[%s%z]") do t.st[n] = tonumber(x) end
	for n, x in (t.numeros .. " "):gmatch("mp5(%d+) ") do t.st.mp5 = tonumber(x) end
	return t
end
-- lo que dice el juego, si ya la cargó: el nombre en tu idioma y el nivel que pide
local function delCliente(p)
	local nombre, _, _, _, pide = C_Item.GetItemInfo(p.id)
	nombre, pide = G.Juego.visible(nombre), G.Juego.visible(pide)
	if type(nombre) == "string" and nombre ~= "" then p.nombre = nombre
	elseif p.id >= 200000 then G.Juego.QueVenga(p.id) end -- las piezas nuevas de Forever: de muchas solo tengo el nombre en inglés
	if type(pide) == "number" and (pide > p.req or G.NivelEstimado[p.id] and pide > 0) then p.req = pide end
	p.estimado = G.NivelEstimado[p.id] and not (type(pide) == "number" and pide > 0) or nil
	return p
end
-- el nivel que pide, sin abrir la pieza entera. Si el mío es estimado y el juego ya la cargó, vale el del juego.
local function nivelDe(k)
	local id, req = IDS[k], PIDE[k]
	if G.NivelEstimado[id] then
		local pide = G.Juego.visible((select(5, C_Item.GetItemInfo(id))))
		if type(pide) == "number" and pide > 0 then return pide end
	end
	return req
end
function G.Pieza(id) return LUGAR[id] and delCliente(abrir(G.Piezas[LUGAR[id]])) end

G.NombreNumero = { str = "Fuerza", agi = "Agilidad", sta = "Aguante", int = "Intelecto", spi = "Espíritu", ap = "Poder de ataque", rap = "Poder de ataque a distancia", sp = "Poder con hechizos", sd = "Daño con hechizos", sar = "Daño Arcano", sfu = "Daño de Fuego", sfr = "Daño de Escarcha", ssa = "Daño Sagrado", sna = "Daño de Naturaleza", sso = "Daño de Sombras", heal = "Sanación", crit = "Crítico", hit = "Golpe",
	haste = "Celeridad", exp = "Pericia", def = "Defensa", dodge = "Esquivar", parry = "Parar", block = "Bloqueo", bv = "Valor de bloqueo", mp5 = "Maná cada 5 s", armor = "Armadura", barm = "Armadura extra", dps = "Daño por segundo", pro = "Daño de su efecto" }
local ORDEN = { "dps", "pro", "str", "agi", "sta", "int", "spi", "ap", "rap", "sp", "sd", "sar", "sfu", "sfr", "ssa", "sna", "sso", "heal", "hit", "crit", "exp", "haste", "def", "dodge", "parry", "block", "bv", "mp5", "armor", "barm" }
-- Piezas que suben una sola escuela: qué parte del daño de cada rama sale de ella. Elemental, Equilibrio y Destrucción con Incinerar (con), medido en WoWSims Forever; las demás, estimado.
local ESCUELA = { MAGE = { { sar = 1 }, { sfu = 1 }, { sfr = 1 } }, WARLOCK = { { sso = 1 }, { sso = 0.9, sfu = 0.1 }, { sso = 0.6, sfu = 0.4, con = { sfu = 0.7, sso = 0.3 } } }, PRIEST = { { ssa = 0.8, sso = 0.2 }, { ssa = 0.8, sso = 0.2 }, { sso = 1 } },
	SHAMAN = { { sna = 0.9, sfu = 0.1 }, { sna = 0.5, sfu = 0.5 }, {} }, DRUID = { { sar = 0.62, sna = 0.38 }, {}, {} }, PALADIN = { { ssa = 0.5 }, { ssa = 1 }, { ssa = 1 } } }
local ES_ESCUELA = { sar = true, sfu = true, sfr = true, ssa = true, sna = true, sso = true }
-- cuánto vale para tu rama un punto de daño de esa escuela
local function deEscuela(n, peso)
	local E = ESCUELA[select(2, UnitClass("player"))]
	E = peso.escuela or E and E[peso.num or 0]
	if E and peso.con and E.con then E = E.con end
	return (E and E[n] or 0) * (peso.sd or peso.sp or 0)
end
-- El Golpe y la Pericia tienen tope: lo que pasa de ahí no suma. A nivel 60, contra un jefe de banda; subiendo, contra enemigos de tu nivel.
-- De cada 100 (guías de Icy Veins y Method para WoW Forever, y WoWSims Forever): golpe cuerpo a cuerpo o con arco 8 y 5; con un arma en cada mano, 27 y 24; hechizos 17 y 4. Pericia 6,5 y 5; el tanque pelea de frente y también evita que le paren, 20,5 y 10.
-- A nivel 60, 10 puntos son 1 de cada 100. Más abajo, si el juego no lo dice, se usa lo mismo.
local LLEVA = setmetatable({}, { __mode = "k" }) -- por pesos: lo que ya da el equipo puesto y el tope, en puntos
local function contarTopes(puesto, peso)
	local a, sube = peso.arma, peso.subiendo
	local talentos, cada = G.Juego.Golpe(a)
	cada = cada or 10
	local dos = a == "12" or a == "d" or a == "1"
	local T = { hit = { tiene = 0, tope = math.max(0, (a == "b" and (sube and 4 or 17) or dos and (sube and 24 or 27) or sube and 5 or 8) - talentos) * cada }, exp = { tiene = 0, tope = (a == "e" and (sube and 10 or 20.5) or sube and 5 or 6.5) * cada } }
	for _, e in pairs(puesto) do for n, t in pairs(T) do t.tiene = t.tiene + (e.st and e.st[n] or 0) end end
	LLEVA[peso] = T
end
-- de "x" puntos nuevos, cuántos suman de verdad si se sacan "saca" de los puestos
local function sirven(peso, n, x, saca)
	local t = LLEVA[peso] and LLEVA[peso][n]
	if not t then return x end
	return math.max(0, math.min(x, t.tope - math.max(0, t.tiene - (saca or 0))))
end
-- los dos lados de una comparación, sin lo que pasa del tope
local function conTope(nueva, vieja, peso)
	if not LLEVA[peso] then return nueva, vieja end
	for _, n in ipairs({ "hit", "exp" }) do
		local w = peso[n] or 0
		if w > 0 and ((nueva[n] or 0) > 0 or (vieja[n] or 0) > 0) then
			local a, b, saca = {}, {}, (vieja[n] or 0) / w
			for k, v in pairs(nueva) do a[k] = v end
			for k, v in pairs(vieja) do b[k] = v end
			a[n], b[n] = sirven(peso, n, (nueva[n] or 0) / w, saca) * w, sirven(peso, n, saca, saca) * w
			nueva, vieja = a, b
		end
	end
	return nueva, vieja
end
-- Lo que cambia al ponértela: { {texto, sube} }, primero lo que más le importa a tu rama
function G.Cambios(nueva, vieja, peso)
	local L = {}
	for k, n in ipairs(ORDEN) do
		local d = (nueva[n] or 0) - (vieja and vieja[n] or 0)
		if math.abs(d) >= 0.05 then
			local t = (n == "dps" or n == "pro") and (string.format("%.1f", math.abs(d) / (n == "pro" and 100 or 1)):gsub("%.", ",")) or tostring(math.floor(math.abs(d) + 0.5))
			-- si ya estás en el tope, ese Golpe de más va último
			local tope = peso and d > 0 and (n == "hit" or n == "exp") and sirven(peso, n, nueva[n], vieja and vieja[n]) - sirven(peso, n, vieja and vieja[n] or 0, vieja and vieja[n]) < d / 2 or nil
			L[#L + 1] = { tope = tope, t = (d > 0 and "+" or "-") .. t .. " " .. (G.NombreNumero[n] or n), sube = d > 0, v = tope and k / 1e4 or math.abs(d) * (not peso and 1 or ES_ESCUELA[n] and deEscuela(n, peso) or peso[n] or n == "sd" and peso.sp or n == "pro" and (peso.dps or 0) / 100 or (n == "armor" or n == "barm") and (peso.arm or 0.02) or 0.01) + k / 1e4, n = n }
		end
	end
	return G.Motor.ordenar(L, function(a, b) return a.v > b.v end)
end

-- Los números de una pieza en particular: lo que sé de ella más lo que dice el juego. Donde el juego dice algo, manda el juego.
function G.Juntar(p, del)
	local st = {}
	for k, v in pairs(p and p.st or {}) do st[k] = v end
	if p and st.barm and (del.armor or 0) > p.armadura then st.barm = nil end -- el cartel ya la trae sumada
	if (del.str or 0) + (del.agi or 0) + (del.sta or 0) + (del.int or 0) + (del.spi or 0) > 0 then st.str, st.agi, st.sta, st.int, st.spi = nil, nil, nil, nil, nil end
	local escuela = false -- "daño con hechizos" del juego y daño de una escuela en mis datos: es el mismo número, no se suma dos veces
	for k in pairs(ES_ESCUELA) do if st[k] then escuela = true end end
	for k, v in pairs(del) do if k ~= "enc" and k ~= "salta" and not (escuela and k == "sd" and not (p and p.st.sd)) and not (k == "barm" and p and (del.armor or 0) > p.armadura) then st[k] = v end end
	-- el encantamiento del arma: lo que suma a cada golpe, repartido en su velocidad. Si cambiás de arma, lo perdés
	if p and del.enc and st.dps and (p.vel or 0) > 0 then st.dps, st.enc = st.dps + del.enc / p.vel, del.enc end
	st.salta = del.salta
	return st
end
-- La velocidad del arma: los golpes que usan el daño del arma pegan más con una lenta. Cuánto vale un segundo más, como parte del daño del arma.
-- VEL, medido en WoWSims Forever a nivel 60. ANTES, hasta el nivel 40: cuentas con los archivos del juego, porque hay menos golpes de esos.
-- Entre los dos sube de a poco: esos golpes también suman el poder de ataque, que crece con el equipo. Antes saltaba entero al llegar a 40, y ese día una lenta de menos daño le ganaba a todas.
-- Paladín de Reprensión, chamán de Mejora y pícaro de Sutileza cambian según un talento, el de CLAVE: { con él, sin él, si el juego no lo dice }.
local DESDE = { [105941] = 40, [105709] = 40, [105696] = 20, [104743] = 25, [105748] = 30, [105874] = 40 } -- el nivel en que se consigue cada uno
local CLAVE = { WARRIOR = { 105941 }, PALADIN = { [3] = 105696 }, SHAMAN = { [2] = 104743 }, ROGUE = { 105709, nil, 105748 }, WARLOCK = { [3] = 105874 } } -- Golpe mortal, Sello de orden, Golpe de tormenta, Mutilar, Hemorragia, Incinerar
-- Medido de las dos formas: en grupo el poder de ataque y las ayudas agrandan esos golpes, y la lenta vale más (en Furia, casi nada contra mucho). Antes del 40 no hay con qué separarlo.
local VEL = { PALADIN = { nil, -0.06, { 0.31, -0.12, 0.36 } }, WARRIOR = { { 0.175, 0.12, 0.175 }, 0.01 }, SHAMAN = { nil, { 0.17, 0, 0.19 } }, ROGUE = { { -0.03, 0.04, 0 }, 0.29, 0.24 }, HUNTER = { 0.12, 0.12, 0.37 } }
local VEL_GRUPO = { PALADIN = { nil, -0.07, { 0.42, -0.12, 0.48 } }, WARRIOR = { 0.36, 0.32 }, SHAMAN = { nil, { 0.19, 0, 0.22 } }, ROGUE = { { 0.17, 0.24, 0.2 }, 0.41, 0.4 }, HUNTER = { 0.12, 0.12, 0.37 } }
local ANTES = { PALADIN = { nil, 0, { 0.2, 0.05, 0.12 } }, WARRIOR = { 0.1, 0.1 }, SHAMAN = { nil, { 0.12, 0, 0.1 } }, ROGUE = { 0.12, 0.12, { 0.17, 0.12, 0.12 } }, HUNTER = { 0.12, 0.12, 0.24 } }
-- Cuánto rinde un arma en la mano izquierda, comparada con la derecha. Medido igual; cazador, sin medir.
local IZQUIERDA = { WARRIOR = { 0.41, 0.41, 0.41 }, ROGUE = { 0.43, 0.38, 0.22 } }
-- En la izquierda del pícaro, al revés: el veneno salta por golpe, pegue lento o rápido, así que conviene rápida. Desde que hay venenos, nivel 20.
local VEL_IZQ, ANTES_IZQ, VENENO = { ROGUE = { -0.25, -0.5, -0.5 } }, { ROGUE = { -0.25, -0.25, -0.25 } }, 20
local function plus(antes, a60, peso)
	local _, clase = UnitClass("player")
	local a, b = antes[clase] and antes[clase][peso.num or 0], a60[clase] and a60[clase][peso.num or 0]
	local cual = peso.con and 1 or peso.con == false and 2 or 3
	if type(a) == "table" then a = a[cual] end
	if type(b) == "table" then b = b[cual] end
	return a and b and a + (b - a) * math.max(0, math.min(1, ((G.Juego.visible(UnitLevel("player")) or 1) - 40) / 20))
end
local function hasta1(x) return math.max(-1, math.min(1, x)) end
local function porVelocidad(peso, hueco, vel)
	local k = plus(ANTES, peso.grupo and VEL_GRUPO or VEL, peso)
	local cerca = peso.arma ~= "c" or peso.num == 3 -- el cazador pega con el arco, menos en Supervivencia de cerca
	if not k or not vel or vel <= 0 or (hueco == 18) == cerca then return 1 end
	return 1 + k * hasta1(vel - ((hueco == 16 or peso.arma == "c" and cerca) and 3.3 or hueco == 18 and 2.8 or peso.arma == "d" and 1.8 or 2.4))
end
local function porVelocidadIzquierda(peso, vel)
	local k = vel and vel > 0 and (G.Juego.visible(UnitLevel("player")) or 1) >= VENENO and plus(ANTES_IZQ, VEL_IZQ, peso)
	return k and 1 + k * hasta1(vel - 1.8) or 1
end
-- Cuántos puntos vale para tu rama. hueco 18 (a distancia) solo cuenta de verdad para el cazador.
function G.Puntaje(st, peso, hueco, vel)
	local v = 0
	for n, x in pairs(st or {}) do
		if n == "armor" or n == "barm" then v = v + x * (peso.arm or 0.02)
		elseif n == "dps" then v = v + x * (hueco == 18 and (peso.rdps or 0) or peso.dps or 0) * porVelocidad(peso, hueco, vel)
		-- el efecto que salta al pegar, en daño por segundo x 100. En forma de felino o de oso salta menos (estimado)
		elseif n == "pro" then v = v + x / 100 * (hueco == 18 and (peso.rdps or 0) or (peso.dps or 0) * (peso.arma == "f" and 0.6 or 1))
		elseif ES_ESCUELA[n] then v = v + x * deEscuela(n, peso)
		else v = v + x * (peso[n] or n == "sd" and peso.sp or 0) end
	end
	return v
end
-- lo mismo, número por número: cuánto vale cada uno
local EN_IZQUIERDA = setmetatable({}, { __mode = "k" }) -- cuánto vale su daño si va en la mano izquierda
local function partes(st, peso, hueco, vel, tipo)
	local V = {}
	for n, x in pairs(st or {}) do V[n] = G.Puntaje({ [n] = x }, peso, hueco, vel) end
	if V.dps then
		local k = IZQUIERDA[select(2, UnitClass("player"))]
		EN_IZQUIERDA[V] = V.dps / porVelocidad(peso, hueco, vel) * (k and k[peso.num or 0] or 0.5) * (peso.izquierda or 1) * porVelocidadIzquierda(peso, vel) * G.Talento.PorTipo(peso, tipo, 17)
		V.dps = V.dps * G.Talento.PorTipo(peso, tipo, 16)
	end
	return V
end
-- el arma de la mano izquierda pega bastante menos, y ahí una lenta no ayuda: por eso la mejor va en la derecha
local function enMano(V, r)
	if r ~= 17 or not V.dps then return V end
	local t = {}
	for n, v in pairs(V) do t[n] = v end
	t.dps = EN_IZQUIERDA[V] or V.dps * 0.5
	return t
end
local function suma_(V) local v = 0 for _, x in pairs(V) do v = v + x end return v end
-- Cuánto ganás de verdad al cambiar una por otra, respetando el orden de importancia de tu rama.
-- Si perdés algo importante, lo que ganás de cosas menos importantes cuenta la mitad: no se compensa sumando puntitos sueltos.
-- Devuelve también qué es lo más importante que perdés.
local MITAD = 0.5
function G.Compara(nueva, vieja, peso)
	local R, D, V = peso.rango or {}, {}, {}
	for n, v in pairs(nueva) do D[n] = v end
	for n, v in pairs(vieja) do D[n] = (D[n] or 0) - v end
	local function rango(n) return R[n] or (n == "sd" or ES_ESCUELA[n]) and (R.sd or R.sp) or (n == "armor" or n == "barm") and 90 or 50 end
	local pierde, peor
	for n, d in pairs(D) do if d < -0.05 and rango(n) < 50 and (not pierde or rango(n) < pierde or rango(n) == pierde and d < D[peor]) then pierde, peor = rango(n), n end end
	local v = 0
	for n, d in pairs(D) do v = v + (d > 0 and pierde and rango(n) > pierde and d * MITAD or d) end
	return v, peor
end
-- Las armas con las que pegás se comparan por cuánto más daño hacés con ellas, no por puntos sueltos.
-- El daño que no sale del arma ni del poder de ataque (venenos, sellos, mascota, golpes con daño fijo) no cambia con el arma: si no se cuenta, toda mejora parece más grande.
-- El número es cuántas veces más grande es tu daño entero que la parte del arma y del poder de ataque, a nivel 60. Medido en WoWSims Forever (25/12/2026); el cazador, disparando de lejos y con mascota.
local ENTERO = { WARRIOR = { 1.2, 1.2 }, PALADIN = { nil, nil, 2.3 }, HUNTER = { 1.65, 1.65, 1.65 }, ROGUE = { 2, 1.5, 1.5 }, SHAMAN = { nil, 2.05 }, DRUID = { nil, 1.4 } }
local PEGAN = { "dps", "pro", "str", "agi", "ap", "rap", "crit", "hit", "haste", "exp", "sp", "sd", "sar", "sfu", "sfr", "ssa", "sna", "sso" }
-- ¿con lo que va en esa ranura pega tu rama? El cazador, con el arco; en Supervivencia, cuerpo a cuerpo.
local function pega(peso, r)
	local clase = select(2, UnitClass("player"))
	local k = ENTERO[clase] and ENTERO[clase][peso.num or 0]
	if not k then return end
	if clase == "HUNTER" and peso.num ~= 3 then return r == 18 and k or nil end
	return (r == 16 or r == 17) and k or nil
end
G.PegaCon = pega
-- el renglón del "por qué" con el talento que más mueve esta comparación, o nil
function G.RenglonTalento(m, vieja, peso)
	local clave = CLAVE[select(2, UnitClass("player"))]
	return G.Talento.Renglon(m, vieja, peso, porVelocidad, clave and clave[peso.num or 0])
end
local function deDano(V)
	local v = 0
	for _, n in ipairs(PEGAN) do v = v + (V[n] or 0) end
	return v
end
-- Tu daño de hoy, en los mismos puntos que las piezas: las armas que llevás más tu poder de ataque.
local function fuerzaDe(puesto, peso)
	local r = peso.num and (pega(peso, 18) and 18 or pega(peso, 16) and 16)
	if not r then return end
	local v = 0
	for _, x in ipairs(r == 18 and { 18 } or { 16, 17 }) do
		local V = puesto[x] and puesto[x].partes
		if V then v = v + (V.dps or 0) + (V.pro or 0) end
	end
	local ap, rap = G.Juego.Poder()
	local nivel = G.Juego.visible(UnitLevel("player")) or 1
	local suele = nivel * (6 + nivel / 10) -- si el juego no dice el poder de ataque, uno común para ese nivel
	v = v + (ap or suele) * (peso.ap or 0) + (peso.rap and (rap or suele) * peso.rap or 0)
	return math.max(1, v * (1 + (pega(peso, r) - 1) * math.min(1, nivel / 60)))
end
-- Compara dos armas (o las dos manos) y dice, además, qué parte de tu daño ganás. Lo que no pega (aguante, espíritu) solo desempata.
-- Devuelve: puntos, lo más importante que perdés, parte de tu daño que cambia, y puntos de lo que no pega
local function comparar(nueva, vieja, peso, r, fuerza)
	nueva, vieja = conTope(nueva, vieja, peso)
	if not fuerza or not pega(peso, r) then return G.Compara(nueva, vieja, peso) end
	local d, todo = deDano(nueva) - deDano(vieja), 0
	for _, v in pairs(nueva) do todo = todo + v end
	for _, v in pairs(vieja) do todo = todo - v end
	return d + 0.05 * (todo - d), nil, d / fuerza, todo - d
end
local function sumar(a, b)
	if not b then return a end
	local t = {}
	for n, v in pairs(a) do t[n] = v end
	for n, v in pairs(b) do t[n] = (t[n] or 0) + v end
	return t
end
-- Tu rama y sus pesos. Si todavía no pusiste talentos, la que mejor sube sola.
local SOLA = { WARRIOR = 1, PALADIN = 3, HUNTER = 1, ROGUE = 2, PRIEST = 3, SHAMAN = 2, MAGE = 3, WARLOCK = 1, DRUID = 2 }
-- los pesos de la rama con lo que tu personaje tiene de verdad (Talentos.lua); se rehacen solo si algo cambió
local AJUSTADOS = setmetatable({}, { __mode = "k" })
local function ajustado(clase, r, m, peso)
	local huella = r .. "/" .. tostring(m) .. "/" .. G.Talento.Huella(clase, r, m)
	local T = AJUSTADOS[peso] or {}
	AJUSTADOS[peso] = T
	if not T[huella] then
		local p = {}
		for n, v in pairs(peso) do p[n] = v end
		T[huella] = G.Talento.Ajustar(clase, p, r, m)
	end
	return T[huella]
end
function G.MiRama()
	local _, clase = UnitClass("player")
	local C = G.Clases[clase]
	if not C then return end
	local m, pts = G.Juego.Rama()
	local elegida = C.ramas[G.PJ.rama or 0] and G.PJ.rama or nil -- lo guardado puede venir roto
	local r = elegida or m or SOLA[clase] or 1
	local rama = C.ramas[r]
	local clave = CLAVE[clase] and CLAVE[clase][r]
	local con = clave and G.Juego.Tiene(clave)
	-- mirando una rama que no es la de tus talentos, lo que te serviría si la jugaras: a ese nivel lo tendrías
	if con == false and r ~= m then con = (G.Juego.visible(UnitLevel("player")) or 1) >= DESDE[clave] end
	local peso = ajustado(clase, r, m, G.PesoDe(clase, r, rama, G.Juego.visible(UnitLevel("player")) or 1, pts, con))
	return { nombre = rama.nombre, nodos = rama.nodos, peso = peso }, C, r, m, pts
end

-- Las que comparten categoría única: aunque sean dos piezas distintas, se lleva una sola. Las sortijas de Don Julio y de Don Rodrigo, desde el 1/12/2026.
local UNA_SOLA = { [19325] = 1, [21563] = 1 }
local function juntas(id) return UNA_SOLA[id] and -UNA_SOLA[id] or id end
-- ¿va en este hueco? No, si en el otro ya llevás una de las mismas
local OTRO_HUECO = { [11] = 12, [12] = 11, [13] = 14, [14] = 13 }
local function chocan(id, r, puesto)
	local o = UNA_SOLA[id] and OTRO_HUECO[r] and puesto[OTRO_HUECO[r]]
	return o and o.id and UNA_SOLA[o.id] == UNA_SOLA[id] or false
end

-- en qué ranuras va cada pieza, y con qué forma de pelear
local RANURA = { [1] = { 1 }, [2] = { 2 }, [3] = { 3 }, [5] = { 5 }, [6] = { 6 }, [7] = { 7 }, [8] = { 8 }, [9] = { 9 }, [10] = { 10 }, [11] = { 11, 12 }, [13] = { 13, 14 }, [15] = { 15 }, [18] = { 18 }, [181] = { 18 } }
local ARMAS = {
	["2"] = { [16] = 16 }, ["f"] = { [16] = 16 },
	["1"] = { [161] = 16, [162] = 16, [17] = 17, [171] = 17 }, ["e"] = { [161] = 16, [162] = 16, [17] = 17 },
	["12"] = { [161] = 16, [162] = 16, [172] = 17, [16] = 16 }, ["d"] = { [161] = 16, [162] = 16, [172] = 17 },
	["c"] = { [16] = 16, [161] = 16, [162] = 16, [172] = 17 }, ["b"] = { [16] = 16, [161] = 16, [162] = 16, [171] = 17, [17] = 17 },
}
local function ranuras(p, C, rama)
	if RANURA[p.hueco] then return RANURA[p.hueco] end
	local _, clase = UnitClass("player")
	local f = rama.peso.arma
	if (clase == "ROGUE" or clase == "HUNTER") and p.hueco == 162 and (f == "1" or f == "d" or f == "c") or clase == "WARRIOR" and p.hueco == 162 and f == "12" then return { 16, 17 } end
	if clase == "ROGUE" and (p.hueco == 17 or p.hueco == 171) then return {} end
	if clase == "ROGUE" and p.hueco == 172 then return { 17 } end
	local r = (ARMAS[f] or {})[p.hueco]
	return r and { r } or {}
end
-- un arma en la mano izquierda, solo cuando ya podés llevar dos: pícaro desde el nivel 10, guerrero y cazador desde el 20
local DOS = { ROGUE = 10, WARRIOR = 20, HUNTER = 20 }
function G.Ranuras(p, C, rama)
	local L = ranuras(p, C, rama)
	-- Mutilar pide una daga en cada mano: desde que la sabés, otra arma te deja sin tu golpe principal
	if rama.peso.arma == "d" and p.tipo ~= "da" and (p.hueco == 161 or p.hueco == 162 or p.hueco == 172) and IsPlayerSpell and (IsPlayerSpell(399956) or IsPlayerSpell(1241582) or IsPlayerSpell(1241584)) then return {} end
	if p.hueco ~= 162 and p.hueco ~= 172 then return L end
	local _, clase = UnitClass("player")
	if (UnitLevel("player") or 1) >= (DOS[clase] or 99) or IsPlayerSpell and IsPlayerSpell(674) then return L end
	local b = {}
	for _, r in ipairs(L) do if r ~= 17 then b[#b + 1] = r end end
	return b
end
-- Las ramas de arma de dos manos buscan una de dos manos, pero mientras no la lleven también les sirve lo que tengan: una de una mano y un escudo.
local MIENTRAS = { [161] = 16, [162] = 16, [17] = 17, [171] = 17 }
local function huecos(p, C, rama, dosManos)
	local L, f = G.Ranuras(p, C, rama), rama.peso.arma
	-- si el juego dice que aprendiste a llevar dos armas, también cuentan
	if #L == 0 and f == "2" and (p.hueco == 162 or p.hueco == 172) and IsPlayerSpell and IsPlayerSpell(674) then return p.hueco == 162 and { 16, 17 } or { 17 } end
	if #L == 0 and f == "e" and p.hueco == 16 then return { 16 } end -- sin nada mejor, un arma de dos manos antes que las manos vacías
	return #L == 0 and not dosManos and (f == "2" or f == "f") and MIENTRAS[p.hueco] and { MIENTRAS[p.hueco] } or L
end
-- lo que se fabrica con materiales que solo salen de una banda cerrada, y que nadie vende, hoy no se puede conseguir
local IMPOSIBLE
local function imposible(p)
	if p.fuentes:sub(1, 2) ~= "c|" or p.fuentes:find("~", 1, true) then return false end
	if not IMPOSIBLE then
		IMPOSIBLE = {}
		for _, r in ipairs(G.Base.rec) do
			for _, m in ipairs(r.mats) do
				local f = G.SoloCerrada[m[1]] and G.Fuentes[m[1]]
				if G.SoloCerrada[m[1]] and not (f and next(f)) then IMPOSIBLE[r.id] = IMPOSIBLE[r.id] or {} table.insert(IMPOSIBLE[r.id], m[1]) end
			end
		end
	end
	for _, id in ipairs(IMPOSIBLE[p.id] or {}) do if G.PrecioDe(id) <= 0 then return true end end
	return false
end
-- ¿la puede usar tu clase? Devuelve también desde qué nivel
-- suya: ya la tiene, así que no importa si mis datos creen que no se consigue
function G.PuedeUsar(p, C, clase, nivel, suya)
	if clase == "HUNTER" and p.tipo == "ro" then return false end -- con una arrojadiza no se usan los disparos
	if not suya and imposible(p) and G.PrecioDe(p.id) <= 0 then return false end
	if p.clase ~= "" and not (" " .. p.clase .. " "):find(" " .. clase .. " ", 1, true) or clase == select(2, UnitClass("player")) and G.Juego.YaSeQueEsDeOtra(p.id) then return false end -- lo que dice el juego es sobre tu clase, no sobre otra que estés mirando
	local oficio = G.PideProfesion[p.id]
	if oficio and (G.Juego.Profesiones()[oficio[1]] or { 0 })[1] < oficio[2] then return false end
	local t = tonumber(p.tipo)
	if t and t >= 1 and t <= 4 or t == 6 then return (C.armaduras[t] or 99) <= nivel, C.armaduras[t] end
	if p.hueco == 16 or p.hueco == 161 or p.hueco == 162 or p.hueco == 172 or p.hueco == 18 then return C.armas[p.tipo] ~= nil end
	if p.hueco == 181 then return p.tipo == ({ PALADIN = "li", SHAMAN = "to", DRUID = "id" })[clase] end
	return true
end

-- precio en la subasta, en platas; 0 si no hay
function G.PrecioDe(id)
	local c = G.Juego.PrecioPieza(id)
	return c and c / 100 or 0
end

local HONOR = { ["Oficial Areyn"] = true, ["Sargento Ba'sha"] = true }
local NUMERO_FAMA = { ["Gadgetzan"] = 369, ["Vista Eterna"] = 577, ["Bahía del Botín"] = 21, ["Trinquete"] = 470, ["Polvomecha"] = 2827 }
local CON_HONOR = "Se paga con puntos de honor, que se ganan peleando contra la otra facción."
-- quien vende por reputación (Intendentes.lua): dónde está, qué te pide y cuánto cuesta. Con la fuente que trae solo la facción, se busca a su vendedor
local intendenteDe
local function intendente(id, quien, faccion, rango)
	if not intendenteDe then
		intendenteDe = {}
		for n, q in pairs(G.Intendentes) do intendenteDe[q[4]] = n end
	end
	quien = quien or intendenteDe[faccion]
	local q = quien and G.Intendentes[quien]
	if not q then return end
	local pide, cuesta = (G.PideRango[id] or ""):match("(%d+),(%d+)")
	pide, cuesta = tonumber(pide) or 0, (tonumber(cuesta) or 0) / 100
	if pide == 0 then pide = rango or 0 end
	local ok, d = pcall(C_Reputation.GetFactionDataByID, q[5])
	d = ok and type(d) == "table" and d or {}
	local con, yo = G.Juego.visible(d.name) or q[4], pide > 0 and (G.Juego.visible(d.reaction) or 0) >= pide
	local caro = cuesta > (G.Juego.visible(GetMoney()) or 0) / 100
	local s = yo and "Ya tenés la reputación que pide." or pide > 0 and "Te lo vende cuando llegás a " .. (_G["FACTION_STANDING_LABEL" .. pide] or "más reputación") .. " con " .. con .. "." or "Pide reputación con " .. con .. ", pero no sé cuánta."
	return { tipo = yo and "NPC" or "Reputación", t = "Lo vende " .. quien, d = q[1] .. ". " .. s .. (cuesta > 0 and " Cuesta " .. G.Plata(cuesta) .. "." or " No sé cuánto cuesta.") .. (yo and caro and " Hoy no te alcanza." or ""),
		-- para donde no entra todo: lo que no se calla nunca es la reputación
		cortos = { q[1] .. ". " .. (yo and s or pide > 0 and "Pide ser " .. (_G["FACTION_STANDING_LABEL" .. pide] or "conocido") .. " con " .. con .. "." or "Pide reputación con " .. con .. ".") .. (cuesta > 0 and " Cuesta " .. G.Plata(cuesta) .. "." or ""),
			q[1] .. ". " .. (yo and s or pide > 0 and "Pide ser " .. (_G["FACTION_STANDING_LABEL" .. pide] or "conocido") .. " con " .. con .. "." or "Pide reputación con " .. con .. "."), q[1] .. ". " .. (yo and s or "Pide reputación.") },
		peso = not yo and 80 or caro and 31 or 4, lugar = q[2] and { quien = quien, zona = q[1], x = q[2], y = q[3] } or nil }
end
local FAMA = { ["Fuerza Expedicionaria de Theramore"] = "A", ["Asaltantes Lanza Negra"] = "H", ["Los Rapiñadores"] = "H", ["Liga de Arathor"] = "A", ["Los Vigías"] = false, ["Centinelas Ala de Plata"] = "A", ["Escoltas Grito de Guerra"] = "H" }
-- ¿lo que lleva en la derecha ocupa las dos manos? Si no está en mis datos, lo dice el juego.
local function esDeDos(e)
	if not (e and e.id) then return false end
	if e.pieza then return e.pieza.hueco == 16 end
	return select(4, C_Item.GetItemInfoInstant(e.id)) == "INVTYPE_2HWEAPON"
end
-- lugares a los que se va en grupo: las bandas quedan para el final, y las mazmorras se avisan
local BANDAS = { ["Naxxramas"] = true, ["Ahn'Qiraj"] = true, ["Ruinas de Ahn'Qiraj"] = true, ["Zul'Gurub"] = true, ["Núcleo de Magma"] = true, ["Guarida Alanegra"] = true, ["Guarida de Onyxia"] = true }
local MAZMORRAS = { ["Sima Ígnea"] = true, ["Las Minas de la Muerte"] = true, ["Minas de la Muerte"] = true, ["Cuevas de los Lamentos"] = true, ["Castillo de Colmillo Oscuro"] = true, ["Cavernas de Brazanegra"] = true, ["Las Mazmorras"] = true, ["Gnomeregan"] = true,
	["Horado Rajacieno"] = true, ["Zahúrda Rajacieno"] = true, ["Monasterio Escarlata"] = true, ["Uldaman"] = true, ["Zul'Farrak"] = true, ["Maraudon"] = true, ["Templo Sumergido"] = true, ["El Templo de Atal'Hakkar"] = true,
	["Profundidades de Roca Negra"] = true, ["Cumbre de Roca Negra"] = true, ["Scholomance"] = true, ["Stratholme"] = true, ["La Masacre"] = true, ["Mazmorras de Ventormenta"] = true,
	-- las nueve que estrenó WoW Forever
	["Salón de los Feudales"] = true, ["Ruinas de Lordaeron"] = true, ["Excavación de Whelgar"] = true, ["Ciudad de Dalaran"] = true, ["Ciudad Sumergida"] = true, ["Bastión Krol'dok"] = true, ["Prisión de Alcaz"] = true, ["Bastión Faucenegra"] = true, ["Bancal del Creador"] = true }
G.EsMazmorra = MAZMORRAS
local function enGrupo(zona)
	if zona == "Valle de Alterac" then return " Es un campo de batalla.", 85 end
	if BANDAS[zona] or (zona or ""):find("(banda)", 1, true) then return " Es una banda: hace falta un grupo grande.", 88 end
	return MAZMORRAS[zona] and " Es una mazmorra: andá en grupo." or ""
end
-- Jefes que no están siempre: su porcentaje de botín vale solo cuando aparecen.
local RAROS = { ["Azshir el Insomne"] = true, ["Campeón caído"] = true, ["Dorsacerado"] = true, ["Minero Johnson"] = true, ["Capitán Juramorte"] = true, ["Clamatierras Halmgar"] = true, ["Cazador ciego"] = true, ["Dragón feérico descarriado"] = true, ["Zerillis"] = true, ["Ánima de polvo"] = true, ["Embajador Hierro Negro"] = true, ["Morrandrajos"] = true,
	["Jed Vigía de las Runas"] = true, ["Carnicero Cumbrerroca"] = true, ["Bannok Hacha Macabra"] = true, ["Colmillo de cristal"] = true, ["Ghok Bashguud"] = true, ["Señor Magus Cumbrerroca"] = true, ["Señor de batalla Cumbrerroca"] = true, ["Panzor el Invencible"] = true, ["Verek"] = true, ["Piromántico Fruto del Saber"] = true, ["Skul"] = true, ["Pidrespina"] = true, ["Cantachimeneas Forresten"] = true, ["Meshlok el Cosechador"] = true }
-- la receta que hace un objeto, y si ya la sabés
local HACE
local function recetaDe(id, oficio)
	if not HACE then
		HACE = {}
		for _, r in ipairs(G.Base.rec) do
			if r.id > 0 then
				HACE[r.id] = HACE[r.id] or {}
				table.insert(HACE[r.id], r)
			end
		end
	end
	for _, r in ipairs(HACE[id] or {}) do if r.p == oficio then return r end end
end
local FALTA = { T = "Te enseña la receta un instructor.", V = "Te falta la receta: la vende un vendedor.", D = "Te falta la receta: sale de botín, misión o reputación." }
-- De dónde sale una pieza: lista de caminos, el mejor primero. sabe: tus recetas, por número
-- para: el nivel que pide una pieza de más adelante. Lo que hoy es difícil no se descarta si a ese nivel, o hasta cinco más arriba, ya se puede hacer. Esos caminos van con tarde
-- en las misiones de clase la fuente trae la clase en vez del lugar
local DE_CLASE = { Guerrero = "WARRIOR", Mago = "MAGE", Brujo = "WARLOCK", ["Pícaro"] = "ROGUE", Sacerdote = "PRIEST", Druida = "DRUID", ["Paladín"] = "PALADIN", ["Chamán"] = "SHAMAN", Cazador = "HUNTER" }
function G.LugarMision(lugar, nivel)
	local de = DE_CLASE[lugar]
	if not de and nivel == 0 then return (lugar or "") ~= "" and lugar .. "." or "No tengo el lugar." end -- no se sabe de qué nivel es
	if not de then return ((lugar or "") ~= "" and lugar .. ", nivel " or "Nivel ") .. nivel .. "." end
	if nivel == 0 then return (de == select(2, UnitClass("player")) and "Misión de " .. lugar:lower() .. ". " or "") .. "No tengo el lugar exacto." end
	return (de == select(2, UnitClass("player")) and "Misión de " .. lugar:lower() .. ", nivel " or "Nivel ") .. nivel .. ". No tengo el lugar exacto."
end
local LADO = { [14022] = "H", [14023] = "A" } -- la misma misión da una a cada facción
function G.OrigenPieza(p, sabe, para)
	local L, S_ = {}, G.Misiones
	if LADO[p.id] and LADO[p.id] ~= (G.esHorda and "H" or "A") then return L end
	sabe = sabe or G.R and G.R.P.sabe or {}
	local nivel = UnitLevel("player") or 1
	local function mas(tipo, t, d, peso) L[#L + 1], L.vive = { tipo = tipo, t = t, d = d, peso = peso, vive = L.vive }, nil end -- vive: quién lo suelta y en qué zona, para el mapa
	local conFama, rango -- la reputación que pide el vendedor, si la trae
	if ("~" .. p.fuentes):find("~v|", 1, true) then conFama, rango = ("~" .. p.fuentes):match("~r|([^|~]+)|?(%d*)") end
	rango = tonumber(rango or "") or 0
	for f in (p.fuentes .. "~"):gmatch("(.-)~") do
		local a, b, c, d, e, g, h = strsplit("|", f)
		if a == "d" and G.Elites[b] and G.Elites[b][2] then c = G.Elites[b][2] end -- el lugar del jefe, si la fuente no lo dice
		if a == "d" and G.DeInvasion[b] then
			mas("Todavía no", "Lo suelta " .. G.Quien(b), "Sale solo durante la Invasión de la Plaga, que en WoW Forever todavía no llegó.", 99)
		elseif (a == "d" or a == "m") and G.Cerrada(c) then
			local otra = a == "m" and ((g or "") ~= "" and not (" " .. g .. " "):find(" " .. select(2, UnitClass("player")) .. " ", 1, true) or h == (G.esHorda and "A" or "H"))
			if not otra then mas("Todavía no", a == "d" and "Lo suelta " .. G.Quien(b) or "Misión \"" .. b .. "\"", c:gsub(" %(banda%)$", "") .. ". Esa banda todavía no abrió en WoW Forever.", 99) end
		elseif a == "o" then -- un cofre u otro objeto que se abre: o|cofre|zona|cada cuántas veces|w si además es de pelea libre
			local por, g1, banda = tonumber(d) or 0, enGrupo(c)
			mas("Cofre", "Sale de \"" .. b .. "\"", c .. "." .. (por >= 100 and " Sale siempre." or por > 0 and " Sale " .. (por >= 1 and math.floor(por + 0.5) or "menos de 1") .. " de cada 100 veces que se abre." or "") .. g1 .. (e == "w" and " Es una pelea de todos contra todos." or ""), banda or e == "w" and 60 or por >= 10 and 25 or por >= 1 and 45 or 70)
			L[#L].maz, L[#L].quien, L[#L].por100, L[#L].cofre = G.Mazmorras.De(c), b, por, true
		elseif a == "c" then
			local r = recetaDe(p.id, b)
			local yo, pide = (G.Juego.Profesiones()[b] or {})[1], r and r.learn or tonumber(c) or 0
			local se = r and sabe[r.rid]
			-- lo que se liga al hacerlo no te lo puede dar otro
			if yo or p.liga ~= "P" then 
				if se then mas("Fabricar", "La podés fabricar con " .. b, "Ya sabés la receta.", 3)
				elseif yo then mas("Fabricar", "Se fabrica con " .. b, (r and (r.esp and "La enseña un instructor de " .. r.esp:sub(1, 1):lower() .. r.esp:sub(2) .. ": hace falta esa especialidad." or FALTA[r.src]) or "Te falta la receta.") .. " Pide " .. pide .. " puntos y tenés " .. yo .. ".", yo + 25 < pide and 60 or r and r.src == "T" and 6 or r and r.src == "V" and 20 or 45)
				else mas("Fabricar", "Lo fabrica " .. b, "Pide " .. pide .. " puntos. Podés encargársela a otro jugador.", 60) end
			end
		elseif a == "m" then
			local n = tonumber(d) or 0
			local _, clase = UnitClass("player")
			local otra = (g or "") ~= "" and not (" " .. g .. " "):find(" " .. clase .. " ", 1, true) or h == (G.esHorda and "A" or "H") or (g or "") == "" and DE_CLASE[c] and DE_CLASE[c] ~= clase or S_.DeOtra(tonumber(e or ""))
			local hecha = tonumber(e or "") and C_QuestLog.IsQuestFlaggedCompleted(tonumber(e))
			local g1, banda = enGrupo(c)
			local de = G.DeGrupo[tonumber(e or "") or 0]
			if not banda and de == 62 then g1, banda = " Es de una banda: hace falta un grupo grande.", 88
			elseif not banda and de == 41 then g1, banda = " Es de un campo de batalla.", 85
			elseif g1 == "" and de then g1 = de == 81 and " Es de una mazmorra: andá en grupo." or " Es una misión de grupo." end
			if not banda and p.calidad >= 4 and n >= 55 then g1, banda = " Es épica: suele pedir una banda.", 86 end
			local desde = G.MinMision[tonumber(e or "") or 0] or 0 -- el nivel en que te la dan, que suele ser menor que el de la misión
			-- el nivel que falta para tomarla (nil: ya se puede). Apenas te la dan se ofrece, aunque pida ayuda (pedido del 1/1/2027); si no sé cuándo la dan, dos niveles antes del de la misión
			local falta_ = desde > nivel and desde or desde == 0 and n > nivel + 2 and n - 2 or nil
			local duda = G.SinConfirmar[tonumber(e or "") or 0]
			if duda then g1 = g1 .. " No está confirmada en WoW Forever." end
			if not otra and not hecha and not G.ZonaAjena(c) then
				local falta = S_.Cerrada(tonumber(e or "") or 0)
				if falta then mas("Todavía no", "Misión \"" .. b .. "\"", "Pide algo de " .. falta .. ". Esa banda todavía no abrió en WoW Forever.", 99)
				else mas("Misión", "Misión \"" .. b .. "\"", G.LugarMision(c, n) .. (desde > nivel and " Se toma desde el nivel " .. desde .. "." or n > nivel + 2 and (banda and " Todavía es difícil para tu nivel." or g1 ~= "" and " Es de nivel " .. n .. "." or " Es de nivel " .. n .. ": vas a necesitar ayuda.") or n == 0 and " No sé de qué nivel es." or " No la hiciste todavía.") .. g1,
					banda or falta_ and (para and falta_ <= para + 5 and (duda and 72 or 45) or 90 + math.max(n, desde)) or n > nivel + 2 and (duda and 72 or 28) or n == 0 and 40 or duda and 72 or n >= nivel - 6 and (de and n > nivel - 5 and 12 or 5) or 20)
					L[#L].mision, L[#L].nombre, L[#L].nivel, L[#L].desde, L[#L].grupo, L[#L].maz = tonumber(e or ""), b, n, desde, g1 ~= "" and de ~= nil, G.Mazmorras.De(c)
					L[#L].tarde = para and not banda and falta_ and true or nil
					L[#L].aun = not banda and falta_ or nil -- desde qué nivel se puede
				end
			end
		elseif a == "d" then
			local mi, ma, por = tonumber(d) or 0, tonumber(e) or 0, tonumber(g) or 0
			local el = G.Elites[b]
			local g1, banda = enGrupo(c)
			if el and g1 == "" then
				if el[1] == 3 then g1, banda = " Es un jefe para un grupo grande.", 88
				else g1 = ma > 0 and ma <= nivel - 8 and "" or " Es de élite: andá en grupo." end
			end
			local raro = RAROS[b] or el and el[1] == 2 or select(3, G.JefeDe(p.id))
			local tope = mi > 0 and ma - mi > 10 and mi or ma -- tan separados son dos versiones de la misma criatura: alcanza con poder con la más fácil
			local dificil = not banda and mi > nivel + (MAZMORRAS[c] and 5 or 2)
			local medio = not banda and ma > nivel + 2 and not MAZMORRAS[c]
			if dificil then g1 = " Todavía es difícil para tu nivel." .. g1 end
			if not G.ZonaAjena(c) then L.vive = { b, c, mi, ma } mas("Botín", "Lo suelta " .. G.Quien(b), (c or "") .. (ma > 0 and ((c or "") ~= "" and ", nivel " or "Nivel ") .. (mi == ma and mi or mi .. " a " .. ma) or "") .. (por > 0 and ". Sale " .. (por >= 1 and math.floor(por + 0.5) or "menos de 1") .. " de cada 100" .. (raro and " cuando aparece: es raro." or ".") or raro and ". Es raro: no siempre está." or ". No sé cada cuánto sale.") .. g1, banda or tope > math.max(nivel, para or 0) + 5 and 90 + tope or por >= 10 and (medio and 45 or (raro or g1 ~= "" and not MAZMORRAS[c]) and 25 or 10) or por >= 1 and 30 or 70) L[#L].maz, L[#L].quien, L[#L].por100, L[#L].raro, L[#L].dificil = G.Mazmorras.De(c), G.Quien(b), por, raro and true or nil, dificil or nil L[#L].tarde = para and not banda and tope > nivel + 5 or nil
				L[#L].aun = not banda and tope > nivel + 5 and tope - 5 or nil
				if raro and por > 0 then
					local cada = "Sale " .. (por >= 1 and math.floor(por + 0.5) or "menos de 1") .. " de cada 100"
					local donde = (c or "") ~= "" and c .. ". " or ""
					L[#L].cortos = { donde .. cada .. " cuando aparece: es raro." .. g1, donde .. cada .. ", y es raro.", donde .. cada .. "." }
				end
			end
		elseif a == "v" and (h == (G.esHorda and "A" or "H") or c == (G.esHorda and "Sala de los Campeones" or "Sala de las Leyendas")) then -- es un vendedor de la otra facción
		elseif a == "v" and (b == "Deliana" or b == "Mokvar") then -- el conjunto de mazmorra mejorado: no se compra, es una cadena de misiones
			mas("Misión", "Cadena de misiones de " .. b, c .. (nivel < 58 and ". Se toma desde el nivel 58." or ".") .. " Hay que entregar la pieza anterior del conjunto, ser honorable con Alba Argenta y gastar cientos de monedas de oro.", nivel < 58 and 148 or 76)
		elseif a == "v" and b == "Pix Xizzix" then mas("NPC", "Lo vende " .. b, c .. ". No cobra en oro y todavía no sé qué pide: preguntale antes de contar con esto.", 87) L[#L].cortos = { c .. ". No cobra en oro, y no sé qué pide.", c .. ". No cobra en oro.", c .. ". No cobra en oro." }
		elseif a == "v" and G.Intendentes[b] then L[#L + 1] = intendente(p.id, b, nil, rango)
		elseif a == "v" and (HONOR[b] or c == "Sala de los Campeones" or c == "Sala de las Leyendas") then mas("JcJ", "Lo vende " .. b, c .. ". " .. CON_HONOR, 85)
			L[#L].cortos = { c .. ". Se paga con puntos de honor.", c .. ". Se paga con honor.", c .. ". Se paga con honor." }
			if b == "Oficial Areyn" then L[#L].lugar = { quien = b, zona = c, x = 76.8, y = 65.9 } end
		elseif a == "v" and conFama then -- el vendedor pide reputación
			local d_ = NUMERO_FAMA[conFama] and C_Reputation.GetFactionDataByID(NUMERO_FAMA[conFama])
			local yo = rango > 0 and (d_ and G.Juego.visible(d_.reaction) or 0) >= rango
			if not G.ZonaAjena(c) then mas(yo and "NPC" or "Reputación", "Lo vende " .. b, c .. (yo and ". Ya tenés la reputación que pide." or ". Pide reputación con " .. conFama .. (rango > 0 and _G["FACTION_STANDING_LABEL" .. rango] and ": " .. _G["FACTION_STANDING_LABEL" .. rango] or "") .. "."), yo and 4 or 80) end
		elseif a == "r" and conFama then -- ya está dicho en su vendedor
		elseif a == "v" then 
			if not G.ZonaAjena(c) then
				local cuesta = G.CobraNPC(p.id)
				local caro = cuesta and cuesta > (G.Juego.visible(GetMoney()) or 0) / 100
				mas("NPC", "Lo vende " .. b, c .. "." .. (caro and " Hoy no te alcanza." or ""), caro and 31 or 4)
				L[#L].precio = cuesta
			end
		elseif a == "r" and FAMA[b] and FAMA[b] ~= (G.esHorda and "H" or "A") then -- es la reputación de la otra facción
		elseif a == "r" then L[#L + 1] = intendente(p.id, nil, b, tonumber(c or "")) or { tipo = "Reputación", t = "Reputación con " .. b, d = "Te lo vende su intendente al subir la reputación. No sé dónde está ni cuánto cuesta.", peso = 80 }
		elseif a == "p" and h == (G.esHorda and "A" or "H") then -- el premio de la otra facción
		elseif a == "p" then mas("JcJ", "Premio de jugador contra jugador", CON_HONOR, 85)
		elseif a == "b" then mas("Botín al azar", "Botín al azar del mundo", "Es muy raro: puede salir de " .. (b and "muchas criaturas de nivel " .. (b == c and b or b .. " a " .. c) or "cualquier criatura de nivel parecido") .. ". No sirve salir a buscarla.", 75) end
	end
	return G.Motor.ordenar(L, function(x, y) return x.peso < y.peso end)
end

local TODAS = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }
G.RANURAS = TODAS
G.NombreRanura = { "Cabeza", "Cuello", "Hombros", [5] = "Pecho", [6] = "Cintura", [7] = "Piernas", [8] = "Pies", [9] = "Muñecas", [10] = "Manos", [11] = "Anillo 1", [12] = "Anillo 2", [13] = "Abalorio 1", [14] = "Abalorio 2", [15] = "Espalda", [16] = "Arma", [17] = "Mano izquierda", [18] = "A distancia" }

-- Lo que se liga al hacerlo solo le sirve a quien tiene esa profesión: se dice, para que nadie lo busque de más.
function G.SoloSuya(p)
	local prof = p.fuentes:match("^c|([^|~]+)") or p.fuentes:match("~c|([^|~]+)")
	return prof and p.liga == "P" and p.nombre .. " es para tu nivel, pero la fabrica " .. prof .. " y se liga a quien la fabrica: sin esa profesión no se puede conseguir." or ""
end
-- Las que valen por su efecto: ¿le hablan a tu forma de pelear?
function G.LeSirve(p, num, peso)
	local q = G.ParaQuien[p.id]
	if not q or q == "u" then return q ~= nil end
	if q:find("%d") then return q:find(num, 1, true) ~= nil end
	local R = peso.rango or {}
	local function primero(...) local m = 99 for _, n in ipairs({ ... }) do m = math.min(m, R[n] or 99) end return m end
	local magia = primero("sp", "sd", "heal") < primero("str", "agi", "ap", "dps", "rdps")
	return magia == (q == "m")
end
-- Lo que viene: las primeras mejoras de cada hueco que todavía no podés usar por nivel. Cada una mejor que la anterior.
local LUEGO, DE, DE0, VUELTAS = nil, nil, nil, 0
local DESDE, HASTA = 0, math.huge -- con cuánta plata sigue valiendo la lista: lo más caro que alcanzaba y lo más barato que no
function G.Proximas(M, P, C, clase, pausa)
	local clave = { clase, M.num or 0, P.nivel, P.dinero > 0 and "" or "0", M.rama.nombre, tostring(M.rama.peso) } -- los pesos son otra tabla si cambió un talento o la llave de Solo / En grupo
	for r = 1, 18 do clave[#clave + 1] = M.puesto[r] and M.puesto[r].id or 0 end
	for n, d in pairs(P.prof) do clave[#clave + 1] = n .. math.floor(d[1] / 25) end
	clave = table.concat(clave, ",")
	if DE == clave and P.dinero >= DESDE and P.dinero < HASTA then return LUEGO end
	DESDE, HASTA = 0, math.huge
	local peso, F = M.rama.peso, {}
	local base2 = esDeDos(M.puesto[16])
	for k, s in ipairs(G.Piezas) do
		if k % 60 == 0 then pausa() end
		local req = nivelDe(k)
		if req and req > P.nivel and req <= 60 then
			local p = abrir(s)
			if p.calidad >= 2 and p.calidad < 5 and G.PuedeUsar(p, C, clase, req) then
				local solo = G.ParaQuien[p.id]
				local suyas = not solo and partes(p.st, peso, p.hueco, p.vel, p.tipo)
				if not solo or G.LeSirve(p, M.num or 1, peso) then for _, r in ipairs(G.Ranuras(p, C, M.rama)) do
					local e = M.puesto[r]
					local vacio, suma, pierde, sube = not (e and e.id), 0, nil, nil
					if not solo then
						local base = e and e.partes or {}
						if r == 16 and p.hueco == 16 and not base2 then base = sumar(base, M.puesto[17] and M.puesto[17].partes) end
						suma, pierde, sube = comparar(enMano(suyas, r), base, peso, r, M.fuerza)
					end
					if not (r == 17 and base2) and not chocan(p.id, r, M.puesto) and (solo or suma > 0.5 and not G.EsCasi({ suma = suma, ranura = r, p = p, vacio = vacio }, M)) then
						F[r] = F[r] or {}
						table.insert(F[r], { p = p, suma = suma, pierde = pierde, pega = sube, ranura = r, vacio = vacio, efecto = solo and true, luego = true, facil = 0, precio = 0 })
					end
				end end
			end
		end
	end
	local faltan = false -- si el juego todavía no cargó alguna, la próxima vez se vuelve a mirar
	for r, L in pairs(F) do
		pausa()
		G.Motor.ordenar(L, function(a, b) if a.p.req ~= b.p.req then return a.p.req < b.p.req end return a.suma > b.suma end)
		local N, mejor, efectos, sueltas = {}, 0, 0, 0
		local tardes, mejorT, efectosT = 0, 0, 0 -- las que hoy son difíciles van aparte: se suman, no tapan a las que están más a mano
		for _, m in ipairs(L) do
			if #N - tardes >= 16 then break end -- de más: las que no le ganan a lo de hoy se sacan después
			local ajena, supuesta = G.Juego.OtraClase(m.p.id, true)
			if ajena == nil or supuesta then faltan = true end
			if ajena then -- es de otra clase
			elseif m.efecto and efectos < 4 or not m.efecto and m.suma > mejor * 1.1 then
				m.caminos = G.OrigenPieza(m.p, P.sabe, m.p.req)
				m.camino = m.caminos[1]
				m.precio = m.p.liga ~= "P" and G.PrecioDe(m.p.id) or 0
				-- sale al azar de cualquiera y hoy no la podés pagar: no es un plan. Va al final y no tapa a las que tienen un lugar
				if m.precio > 0 and m.camino and m.camino.tipo == "Botín al azar" then
					m.azar = m.precio > P.dinero or nil
					if m.azar then HASTA = math.min(HASTA, m.precio) else DESDE = math.max(DESDE, m.precio) end
				end
				local hoy -- el primer camino que ya se puede hoy
				for _, c in ipairs(m.caminos) do if not c.tarde then hoy = c break end end
				m.tarde = m.precio <= 0 and m.camino and m.camino.tarde and not (hoy and hoy.peso < 86 and hoy.tipo ~= "Botín al azar") or nil
				if m.precio > 0 then table.insert(m.caminos, 1, { tipo = "Subasta", t = "Hoy está en la subasta", precio = m.precio, peso = 2, d = "" }) m.camino = m.caminos[1] end
				if m.camino and m.camino.peso < 86 and m.camino.tipo ~= "Botín al azar" and not (m.azar and sueltas >= 2) and not (m.tarde and (tardes >= 4 or m.efecto and efectosT >= 2 or not m.efecto and m.suma <= mejorT * 1.1)) then
					delCliente(m.p)
					if m.p.req <= P.nivel then faltan = true -- su nivel era estimado y ya te la podés poner: en la próxima cuenta va con las de hoy
					else
						N[#N + 1] = m
						-- si a ese nivel todavía es difícil conseguirla, el nivel que se promete es el otro
						local desde
						for _, c in ipairs(m.caminos) do if c.peso < 86 then desde = math.min(desde or 99, c.aun or 0) end end
						m.desde = desde and desde > m.p.req and desde or nil
						if m.tarde then
							tardes = tardes + 1
							if m.efecto then efectosT = efectosT + 1 else mejorT = m.suma end
						elseif m.azar then sueltas = sueltas + 1 elseif m.efecto then efectos = efectos + 1 else mejor = m.suma end
					end
				end
			end
		end
		-- el juego pudo corregir un nivel estimado: el orden, con los niveles de verdad
		F[r] = G.Motor.ordenar(N, function(a, b) if a.azar ~= b.azar then return b.azar == true end if G.NivelDe(a) ~= G.NivelDe(b) then return G.NivelDe(a) < G.NivelDe(b) end return a.suma < b.suma end)
	end
	VUELTAS = DE0 == clave and VUELTAS + 1 or 0
	LUEGO, DE, DE0 = F, (not faltan or VUELTAS >= 5) and clave or nil, clave
	return F
end

-- Qué va primero: lo que más te mejora de verdad. De dónde sale (subasta, misión o mazmorra) se muestra y lo elige el jugador: no cambia el orden (28/12/2026).
-- Solo dos cosas lo cambian: lo que ya tenés va antes, porque es ponérselo y listo; y lo que hoy no podés pagar o es pagar mucho por casi nada (facil menor a 0,5) va después.
function G.Prioridad(m) return m.suma * (m.tuya and 3 or m.facil < 0.5 and m.facil or 1) end
-- lo mismo dentro de un espacio: entre armas, siempre la que más pega
function G.Rinde(m) return m.pega and m.suma or G.Prioridad(m) end
-- Una misión que pasa tu nivel por más de 5 se ofrece con su aviso, pero no abre una lista: arriba queda algo que puedas conseguir hoy (pedido del 1/1/2027)
function G.MuyArriba(m, nivel)
	local a = m.camino
	return not m.tuya and a and a.tipo == "Misión" and (a.nivel or 0) > (nivel or G.R.P.nivel) + 5 or false
end
-- De una misión que te queda grande: lo mejor que podés conseguir hoy para ese mismo espacio, y dónde. sirve: el filtro de la lista
function G.HoyPodes(m, sirve)
	if not G.MuyArriba(m) then return end
	local y
	for _, o in ipairs(G.R.equipo.por[m.ranura] or {}) do
		if o.p.id ~= m.p.id and not o.efecto and not o.casi and not o.luego and (o.tuya or (o.facil or 0) >= 0.5) and not G.MuyArriba(o) and (not sirve or sirve(o)) and (not y or o.suma > y.suma) then y = o end
	end
	if not y then return end
	local a = y.camino or {}
	local zona = a.maz and a.maz.nombre or a.d and (a.d:match("^(.-), nivel ") or a.d:match("^([^%d]-)%.")) or nil
	local donde = y.tuya and "en tus bolsas o el banco" or a.tipo == "Subasta" and "en la subasta" or a.tipo == "Fabricar" and (a.t:find("^La podés fabricar") and "la fabricás vos" or "se fabrica") or zona and "en " .. zona or ""
	return y, donde
end
function G.QuePuedas(L, nivel)
	if L[1] and G.MuyArriba(L[1], nivel) then
		for k = 2, #L do
			local m = L[k]
			if not m.efecto and not m.casi and not m.luego and (m.facil or 0) >= 0.5 and not G.MuyArriba(m, nivel) then
				table.insert(L, 1, table.remove(L, k))
				break
			end
		end
	end
	return L
end
-- desde qué nivel es un plan una pieza de "Más adelante": el que pide o, si ya la podés usar, el que hace falta para conseguirla
function G.NivelDe(m) return m.desde or m.p.req end
local MAX_TARDE = 3 -- por espacio, cuántas de hoy pasan a "Más adelante"
-- Todas las mejoras: { equipo, por[ranura] = { {pieza, suma, precio, caminos, camino} }, mejores = {...} }
function G.CalcularMejoras(P, pausa)
	local rama, C, num, talentos, pts = G.MiRama()
	if not rama then return end
	local _, clase = UnitClass("player")
	local peso, nivel = rama.peso, P.nivel
	local puesto, valor, M = {}, {}, { rama = rama, num = num, talentos = talentos, pts = pts, por = {}, efecto = {}, mejores = {}, pronto = {}, ajena = {}, tarde = {}, desde = {} } -- desde[id]: ya la podés usar, pero recién a ese nivel es para vos conseguirla
	for _, e in ipairs(G.Juego.Equipo()) do
		local z = e.id and G.Pieza(e.id)
		if e.id then e.st = G.Juntar(z, e.st or {}) end
		e.pieza = z
		e.partes = e.id and enMano(partes(e.st, peso, z and z.hueco or e.ranura, z and z.vel, z and z.tipo), e.ranura) or {}
		e.vale = suma_(e.partes)
		puesto[e.ranura], valor[e.ranura] = e, e.vale
	end
	M.puesto, M.elegida = puesto, G.PJ.rama
	contarTopes(puesto, peso)
	M.fuerza = fuerzaDe(puesto, peso)
	local dosManos = esDeDos(puesto[16])
	if not C.armaduras[6] or peso.arma == "2" then M.sinIzquierda = peso.arma == "2" or peso.arma == "f" end
	local tuyas, manos = {}, {} -- tuyas: queda en M.tuyas para el cartel; manos: lo tuyo que puede ir en la derecha o en la izquierda
	-- de una misma pieza podés tener varias, cada una con su sufijo: compite la mejor de todas
	for _, o in ipairs(P.items) do
		if o.link and LUGAR[o.id] then
			local v = G.Puntaje(G.Juego.Numeros_(o.link), peso)
			if not tuyas[o.id] or v > tuyas[o.id].cuanto then
				tuyas[o.id] = setmetatable({ cuanto = v }, { __index = o })
			end
		else tuyas[o.id] = tuyas[o.id] or setmetatable({ cuanto = 0 }, { __index = o }) end
	end
	for _, e in pairs(puesto) do
		local m = e.id and tuyas[e.id]
		local dos = m and e.pieza and (e.pieza.hueco == 161 or e.pieza.hueco == 162 or e.pieza.hueco == 172) -- otra arma igual, para la otra mano
		if e.id and not dos and not (m and m.link and G.Juego.Variante(m.link) ~= G.Juego.Variante(e.link)) then tuyas[e.id] = "puesta" end
	end
	M.tuyas = tuyas
	-- Protección pelea con arma y escudo: si ya tiene las dos cosas (puestas o guardadas), una de dos manos no es mejora
	if peso.arma == "e" then
		local una = puesto[16] and puesto[16].id and not dosManos
		local escudo = puesto[17] and puesto[17].id and (not puesto[17].pieza or puesto[17].pieza.tipo == "6")
		for id, o in pairs(tuyas) do
			local p = o ~= "puesta" and G.Pieza(id)
			if p and p.req <= nivel and (p.hueco == 161 or p.hueco == 162 or p.tipo == "6") and not G.Juego.OtraClase(id) and G.PuedeUsar(p, C, clase, nivel, true) then
				if p.tipo == "6" then escudo = true else una = true end
			end
		end
		M.conEscudo = una and escudo and true or nil
	end
	for k, s in ipairs(G.Piezas) do
		if k % 60 == 0 then pausa() end
		local req = nivelDe(k)
		-- las tuyas se miran siempre: en un hueco vacío hasta una pieza vieja suma
		if req and (req <= nivel + 1 and (req >= nivel - 25 or req <= 1) or req <= nivel + 8 and tuyas[IDS[k]]) then
			local p = abrir(s)
			if p.calidad >= 1 and p.calidad < 5 and (tuyas[p.id] or not (req <= 1 and p.ilvl > nivel + 12)) and tuyas[p.id] ~= "puesta" and G.PuedeUsar(p, C, clase, nivel, tuyas[p.id]) then
				local mia = tuyas[p.id]
				if mia and mia.link then -- la tuya puede tener sufijo: valen sus propios números
					p.st = G.Juntar(p, G.Juego.Numeros_(mia.link))
				end
				local vale = G.Puntaje(p.st, peso, p.hueco, p.vel)
				local suyas = partes(p.st, peso, p.hueco, p.vel, p.tipo)
				if G.ParaQuien[p.id] then -- vale por su efecto: no hay números para comparar
					if p.req <= nivel and G.LeSirve(p, num, peso) then for _, r in ipairs(G.Ranuras(p, C, rama)) do
						M.efecto[r] = M.efecto[r] or {}
						table.insert(M.efecto[r], { p = p, vale = 0, suma = 0, ranura = r, tuya = mia, efecto = true, vacio = not (puesto[r] and puesto[r].id) })
					end end
				else
					local H = G.Ranuras(p, C, rama)
					if mia then
						local T = huecos(p, C, rama)
						if p.req <= nivel and vale > 0 and (T[1] == 16 or T[1] == 17) then manos[#manos + 1] = { p = p, V = suyas, vale = vale, H = T, tuya = mia } end
						if not (peso.arma == "e" and p.hueco == 16) then H = huecos(p, C, rama, dosManos) end
					end
					for _, r in ipairs(H) do
					local base = puesto[r] and puesto[r].partes or {}
					if r == 16 and p.hueco == 16 and not dosManos then base = sumar(base, puesto[17] and puesto[17].partes) end -- un arma de dos manos reemplaza las dos
					local suma, pierde, sube, otros = comparar(enMano(suyas, r), base, peso, r, M.fuerza)
					if r == 17 and dosManos then suma = -1e9 end
					-- va a la lista de cada hueco donde mejora: los anillos, los abalorios y las armas de una mano tienen dos
					if suma > 0.5 and vale > 0 and not chocan(p.id, r, puesto) then
						M.por[r] = M.por[r] or {}
						table.insert(M.por[r], { p = p, vale = vale, suma = suma, pierde = pierde, pega = sube, otros = otros, ranura = r, tuya = mia, vacio = not (puesto[r] and puesto[r].id) })
					end
				end end
			end
		end
	end
	M.total = 0
	for _, v in pairs(valor) do M.total = M.total + v end
	for n, t in pairs(LLEVA[peso]) do M.total = M.total - math.max(0, t.tiene - t.tope) * (peso[n] or 0) end -- lo que pasa del tope no cuenta
	local nPrecio = 0
	for r, L in pairs(M.efecto) do
		local N = {}
		for _, m in ipairs(L) do
			local p = m.p
			m.precio = p.liga ~= "P" and G.PrecioDe(p.id) or 0
			m.caminos = G.OrigenPieza(p, P.sabe)
			if m.precio > 0 then table.insert(m.caminos, 1, { tipo = "Subasta", t = "En la subasta", precio = m.precio, peso = 2, d = m.precio <= P.dinero and "La podés pagar." or "Todavía no tenés oro suficiente." }) end
			if m.tuya then table.insert(m.caminos, 1, { tipo = "Ya la tenés", t = "Ya la tenés", d = "Está en tus bolsas o en el banco.", peso = -1 }) end
			m.camino, m.paga = m.caminos[1], m.precio > 0 and m.precio <= P.dinero
			m.facil = 0.3
			if G.Juego.OtraClase(p.id, true) then -- es de otra clase
			elseif m.camino and m.camino.peso < 86 and m.camino.tipo ~= "Botín al azar" then N[#N + 1] = m
			elseif not m.camino then M.ajena[r] = M.ajena[r] and M.ajena[r].req >= p.req and M.ajena[r] or p end
		end
		M.efecto[r] = G.Motor.ordenar(N, function(a, b) return a.camino.peso < b.camino.peso end)
	end
	-- Con lo tuyo, la mejor forma de llenar las dos manos: un arma de dos manos, dos armas, o arma y escudo. Cuenta también lo que ya llevás.
	M.pareja = {}
	if #manos > 0 then
		local van = { [16] = {}, [17] = {} }
		for r = 16, 17 do
			local e = puesto[r]
			if e and e.id then
				table.insert(manos, 1, { p = e.pieza or { id = e.id, nombre = "", hueco = esDeDos(e) and 16 or nil }, V = partes(e.st, peso, e.pieza and e.pieza.hueco or r, e.pieza and e.pieza.vel, e.pieza and e.pieza.tipo), H = e.pieza and huecos(e.pieza, C, rama) or { r }, puesta = r }) -- primero: si da igual, queda la puesta
			end
		end
		for _, m in ipairs(manos) do
			local suya = not m.puesta
			for _, r in ipairs(m.H) do van[r][#van[r] + 1], suya = m, suya or r == m.puesta end
			if not suya then van[m.puesta][#van[m.puesta] + 1] = m end -- lo que llevás puesto siempre puede quedarse donde está
		end
		local hoy = sumar(puesto[16] and puesto[16].partes or {}, puesto[17] and puesto[17].partes)
		local gana, a, b = 0.5, nil, nil
		local unaMano = M.conEscudo -- Protección: la de dos manos solo si no tiene arma y escudo
		local function probar(x, y)
			if not (x and x.tuya or y and y.tuya) then return end
			if peso.arma == "e" and x and x.p.hueco == 16 and unaMano then return end
			local v = comparar(sumar(x and x.V or {}, y and enMano(y.V, 17)), hoy, peso, 16, M.fuerza)
			-- para dejar una de dos manos en una rama que vive de ella, la ventaja tiene que ser clara
			if dosManos and (peso.arma == "2" or peso.arma == "f") and x and x.p.hueco ~= 16 and v < 0.3 * suma_(hoy) then return end
			if x and x.puesta == 17 or y and y.puesta == 16 then v = v - 0.5 end -- cambiar de mano lo puesto, solo si suma
			if v > gana + 0.01 then gana, a, b = v, x, y end
		end
		local function todas()
			for _, x in ipairs(van[16]) do
				probar(x)
				if x.p.hueco ~= 16 then for _, y in ipairs(van[17]) do if x ~= y or (x.tuya and x.tuya.tot or 1) > 1 then probar(x, y) end end end
			end
		end
		todas()
		-- si ya pelea con una de dos manos y ninguna de una le gana, otra de dos manos mejor sí le sirve
		if unaMano and not a and not b and esDeDos(puesto[16]) then unaMano = nil; todas() end
		if not puesto[16] or not puesto[16].id then for _, y in ipairs(van[17]) do probar(nil, y) end end
		if a or b then
			M.pareja.hay = true
			local function anotar(m, r, otra)
				if not (m and m.tuya) then return end
				local e
				for _, x in ipairs(M.por[r] or {}) do if x.p == m.p and x.tuya then e = x end end
				if not e then -- sola no alcanza, pero junto con la otra sí
					M.por[r] = M.por[r] or {}
					local resto = otra and otra.tuya and gana / 2 or gana
					e = { p = m.p, vale = m.vale, suma = resto, pega = M.fuerza and pega(peso, r) and resto / M.fuerza or nil, ranura = r, tuya = m.tuya, vacio = not (puesto[r] and puesto[r].id) }
					table.insert(M.por[r], e)
				end
				if otra and otra.puesta and otra.puesta ~= 33 - r then e.pasa = otra.p.nombre end
				M.pareja[r] = e
			end
			anotar(a, 16, b)
			anotar(b, 17, a)
		end
	end
	M.manos = {} -- lo tuyo que va en las manos y ya se comparó en pareja
	for _, m in ipairs(manos) do if m.tuya then M.manos[m.p.id] = true end end
	-- con las manos vacías, cualquier arma propia es mejor que ninguna, aunque no tenga números para tu rama
	M.izquierdas = {} -- lo mismo para la mano izquierda vacía
	if not (puesto[17] and puesto[17].id) and not dosManos then
		for _, m in ipairs(manos) do
			local va = false
			for _, r in ipairs(m.H) do va = va or r == 17 end
			if va and m.tuya and m.vale > 0 and not (M.pareja[16] and M.pareja[16].p.id == m.p.id) then M.izquierdas[#M.izquierdas + 1] = { p = m.p, tuya = m.tuya, vale = suma_(enMano(m.V, 17)) } end
		end
		G.Motor.ordenar(M.izquierdas, function(a, b) return a.vale > b.vale end)
	end
	M.armas = {} -- si la elegida conviene venderla, la siguiente
	if not (puesto[16] and puesto[16].id) then
		for id, o in pairs(tuyas) do
			local p = type(id) == "number" and o ~= "puesta" and G.Pieza(id)
			if p and (p.hueco == 16 or p.hueco == 161 or p.hueco == 162) and p.req <= nivel and not G.Juego.OtraClase(id) and G.PuedeUsar(p, C, clase, nivel, true) and (p.dps or 0) > 0 and (p.hueco ~= 16 or not (puesto[17] and puesto[17].id or M.pareja[17])) then M.armas[#M.armas + 1] = { p = p, tuya = o } end
		end
		G.Motor.ordenar(M.armas, function(a, b)
			if a.p.dps ~= b.p.dps then return a.p.dps > b.p.dps end
			return a.p.id < b.p.id
		end)
		local arma = M.armas[1]
		if arma and not M.pareja[16] then
			local e = { p = arma.p, vale = G.Puntaje(arma.p.st, peso, arma.p.hueco, arma.p.vel), suma = 1, ranura = 16, tuya = arma.tuya, vacio = true }
			M.por[16] = M.por[16] or {}
			for k = #M.por[16], 1, -1 do if M.por[16][k].p.id == e.p.id then table.remove(M.por[16], k) end end
			table.insert(M.por[16], e)
			M.pareja.hay, M.pareja[16], M.manos[e.p.id] = true, e, true
		end
	end
	for r, L in pairs(M.por) do
		G.Motor.ordenar(L, function(a, b) return a.suma > b.suma end)
		local N, iguales, posibles = {}, {}, 0 -- se sigue mirando hasta tener al menos 6 que se puedan conseguir
		for _, m in ipairs(L) do
			if (#N < 25 or posibles < 6 or m.tuya) and not G.Juego.OtraClase(m.p.id, #N < 6) then -- las tuyas se miran siempre: si no, se aconsejaría vender una que te mejora
				local p = m.p
				delCliente(p) -- si el juego ya la cargó, vale su dato y no el mío
				m.precio = p.liga ~= "P" and G.PrecioDe(p.id) or 0
				nPrecio = nPrecio + 1
				if nPrecio % 20 == 0 then pausa() end
				m.caminos = G.OrigenPieza(p, P.sabe)
				if m.tuya then table.insert(m.caminos, 1, { tipo = "Ya la tenés", t = "Ya la tenés", d = "Está en tus bolsas o en el banco: equipala" .. (m.pasa and " y pasá " .. m.pasa .. (r == 16 and " a la mano izquierda." or " a la derecha.") or "."), peso = -1 }) end
				if m.precio > 0 then
					local barata = m.precio <= 0.25 * P.dinero
					local rival = m.caminos[1]
					local suerte = p.numeros == "" and p.calidad == 2
					table.insert(m.caminos, (not rival or barata and rival.peso > 4 or rival.peso >= 30) and 1 or 2, { tipo = "Subasta", t = "En la subasta", precio = m.precio, peso = barata and 2 or 29, d = (barata and "La podés pagar sin problema." or m.precio <= P.dinero and "La podés pagar, pero es buena parte de tu oro." or "Hoy no tenés oro suficiente.") .. (suerte and " Puede venir con distintos números (\"del oso\", \"del tigre\"): comprobá que sea la que te sirve." or "") })
				end
				m.camino = m.caminos[1]
				m.paga = m.precio > 0 and m.precio <= P.dinero
				-- qué tan a mano está: lo que ya tenés, lo que podés pagar y las misiones de tu nivel van primero
				m.facil = m.tuya and 3 or m.precio > 0 and m.precio <= 0.25 * P.dinero and 2 or m.camino and m.camino.peso <= 5 and 1.6 or m.paga and 1.3 or m.camino and m.camino.peso <= 30 and 1 or m.camino and m.camino.peso < 75 and 0.5 or 0.1
				-- pagar mucho por casi nada no es un consejo: queda en la lista de esa ranura, pero no entre lo mejor
				m.casi = G.EsCasi(m, M) -- cambia tan poco que no vale la pena salir a buscarla
				if m.pega then
					-- el precio se muestra, pero no la baja: si el arma vale la pena, el oro lo decide el jugador
					if m.precio > 0 then m.facil = math.max(m.facil, 1) end
					m.falta = m.camino and m.camino.tipo == "Subasta" and m.precio > P.dinero and m.precio - P.dinero or nil
				end
				local npc = m.camino and m.camino.tipo == "NPC" and m.camino.precio or 0 -- lo que cobra el vendedor
				if npc > P.dinero then m.falta = npc - P.dinero end
				if m.casi and not m.tuya then m.facil = math.min(m.facil, 0.3) end
				if m.pega then -- nada más que mirar
				elseif npc > P.dinero then m.facil = math.min(m.facil, 0.3)
				elseif m.camino and m.camino.tipo == "Subasta" and m.precio > P.dinero then m.facil = math.min(m.facil, 0.3) -- hoy no se puede pagar: no va entre lo mejor
				elseif m.camino and m.camino.tipo == "Subasta" and m.precio > (m.suma / math.max(1, M.total) < 0.012 and 0.05 or 0.4) * P.dinero and m.suma / math.max(1, M.total) < 0.03 then m.facil = math.min(m.facil, 0.3) end
				if m.tuya and p.req > nivel then M.pronto[#M.pronto + 1] = m -- ya la tenés, pero todavía no te la podés poner
				elseif m.camino and m.camino.aun and p.req <= nivel then -- la podés usar, pero su misión o su criatura hoy es demasiado para vos: es un plan para después
					if not m.casi and not G.Juego.OtraClase(p.id, true) then
						m.luego, m.tarde, m.desde, m.facil = true, true, m.camino.aun, 0
						M.desde[p.id] = m.desde
						M.tarde[r] = M.tarde[r] or {}
						table.insert(M.tarde[r], m)
					end
				elseif m.camino and m.camino.tipo ~= "Todavía no" and (m.camino.tipo ~= "Botín al azar" or m.precio > 0) and p.req <= nivel then
					-- la misma pieza existe en versiones para distintos niveles: queda la mejor, salvo que otra sea más fácil de conseguir
					local otra = iguales[p.nombre]
					if m.tuya or not otra or m.facil > otra then N[#N + 1], iguales[p.nombre] = m, math.max(otra or 0, m.facil) posibles = posibles + (m.facil >= 0.5 and 1 or 0) end
				end
			end
		end
		M.por[r] = N
		-- la mejor de la lista. Antes de mostrarla se pregunta de qué clase es, aunque esté lejos en la lista
		local function mejor(solo)
			while true do
				local x, lugar
				for k, m in ipairs(N) do if m.facil >= 0.5 and (not solo or not m.tuya) and (not x or G.Rinde(m) > G.Rinde(x)) then x, lugar = m, k end end
				if not x or not G.Juego.OtraClase(x.p.id, true) then return x end
				table.remove(N, lugar)
			end
		end
		local top = mejor()
		-- en las manos, de lo tuyo solo se aconseja lo que forma la mejor combinación
		local par = M.pareja[r]
		if par and par.camino and (not top or top.tuya) then top = par
		elseif (r == 16 or r == 17) and M.pareja.hay and not par and top and top.tuya then
			top = mejor(true)
		end
		-- si la mejor arma todavía no la podés pagar, qué usar mientras tanto
		if top and top.falta then
			for _, m in ipairs(N) do if not m.falta and not m.casi and m.facil >= 0.5 and m ~= top then top.mientras = m break end end
		end
		if r == 17 and top and M.pareja[16] and M.pareja[16].p.hueco == 16 then top = nil end
		if top then M.mejores[#M.mejores + 1] = top end
	end
	G.Motor.ordenar(M.mejores, function(a, b) return G.Prioridad(a) > G.Prioridad(b) end)
	-- la misma pieza no se aconseja para dos huecos a la vez
	local vistas, U = {}, {}
	for _, m in ipairs(M.mejores) do
		if vistas[juntas(m.p.id)] then
			local otra
			for _, x in ipairs(M.por[m.ranura]) do if x.facil >= 0.5 and not vistas[juntas(x.p.id)] and not G.Juego.OtraClase(x.p.id, true) and (not otra or G.Rinde(x) > G.Rinde(otra)) then otra = x end end
			m = otra
		end
		if m then vistas[juntas(m.p.id)], U[#U + 1] = true, m end
	end
	M.mejores = G.QuePuedas(G.Motor.ordenar(U, function(a, b) return G.Prioridad(a) > G.Prioridad(b) end), nivel)
	-- las de hoy que todavía no se pueden conseguir van con las de más adelante. Lista nueva: la otra queda guardada de una cuenta a la otra
	M.luego = {}
	-- y solo las que le ganan a lo que ya se puede conseguir hoy para ese espacio: algo peor no es un plan. En anillos y abalorios, a la segunda, porque llevás dos
	local function hoy(r)
		local a, b = 0, 0
		for _, m in ipairs(M.por[r] or {}) do
			if m.facil >= 0.5 then if m.suma > a then a, b = m.suma, a elseif m.suma > b then b = m.suma end end
		end
		return OTRO_HUECO[r] and b or a
	end
	local proximas = G.Proximas(M, P, C, clase, pausa)
	for _, r in ipairs(G.RANURAS) do
		local L, N, van = {}, {}, 0
		for _, m in ipairs(proximas[r] or {}) do L[#L + 1] = m end
		local T = M.tarde[r] or {}
		G.Motor.ordenar(T, function(a, b) return a.suma > b.suma end)
		for k = 1, math.min(MAX_TARDE, #T) do L[#L + 1] = T[k] end
		G.Motor.ordenar(L, function(a, b)
			if (a.azar or false) ~= (b.azar or false) then return not a.azar end
			if G.NivelDe(a) ~= G.NivelDe(b) then return G.NivelDe(a) < G.NivelDe(b) end
			return a.suma < b.suma
		end)
		local piso = hoy(r)
		for _, m in ipairs(L) do
			if m.efecto or m.suma > piso and (m.tarde or van < 8) then
				N[#N + 1] = m
				-- una difícil de conseguir no tapa a las que están más a mano
				if not m.tarde and not m.azar and not m.efecto then van, piso = van + 1, m.suma end
			end
		end
		M.luego[r] = #N > 0 and N or nil
	end
	return M
end
-- Con arma y escudo a mano, Protección no cambia a una de dos manos, aunque pegue más. Devuelve la frase, o nil.
function G.SigueConEscudo(p, e)
	return e and e.conEscudo and p and p.hueco == 16 and not esDeDos(e.puesto[16]) and "Para " .. e.rama.nombre .. " te conviene arma y escudo" or nil
end
-- Cuánto te suma ponerte algo que estás mirando: puntos (negativo si empeora), ranura, la pieza y sus números. Sin datos o si no la podés usar, nil.
-- El último valor es el motivo por el que no se cuenta como mejora, si lo hay.
function G.ValorPieza(id, link, lineas, soloLibro)
	local p, e = G.Pieza(id), G.R and G.R.equipo
	if not (p and e) then return nil, nil, p end
	local _, C = G.MiRama()
	local _, clase = UnitClass("player")
	if G.Juego.OtraClase(id) or not G.PuedeUsar(p, C, clase, math.max(p.req, UnitLevel("player") or 1), e.tuyas and e.tuyas[id]) then return nil, nil, p end
	local st = G.Juntar(p, soloLibro and {} or (link or lineas) and G.Juego.Numeros_(link or "item:" .. id, lineas) or {})
	local suyas, r, suma, pierde, sube = partes(st, e.rama.peso, p.hueco, p.vel, p.tipo), nil, nil, nil, nil
	local puesta = e.puesto[16]
	local dos = esDeDos(puesta)
	for _, n in ipairs(huecos(p, C, e.rama, dos)) do if not chocan(id, n, e.puesto) then
		local base = e.puesto[n] and e.puesto[n].partes or {}
		if n == 16 and p.hueco == 16 and not dos then base = sumar(base, e.puesto[17] and e.puesto[17].partes) end
		local s, q, g = comparar(enMano(suyas, n), base, e.rama.peso, n, e.fuerza)
		if not (n == 17 and dos) and (not suma or s > suma) then r, suma, pierde, sube = n, s, q, g end
	end end
	local no = G.SigueConEscudo(p, e)
	if no then return math.min(suma or 0, 0), r, p, st, pierde, nil, nil, no end
	-- lo tuyo que va en las manos se decide en pareja: el cartel tiene que decir lo mismo que el consejo
	local nota
	if e.manos and e.manos[id] and e.pareja then
		local A, B = e.pareja[16], e.pareja[17]
		local x = A and A.p.id == id and A or B and B.p.id == id and B
		local otra = x and (x == A and B or x == B and A)
		if x then
			if otra then nota = "Junto con " .. G.Con(otra.p.nombre, otra.p.id) .. "." elseif suma and suma <= 0.5 then nota = "Junto con lo que ya llevás." end
			suma, sube, r = x.suma, x.pega, x.ranura -- la medida del mismo espacio que se nombra
		elseif suma and suma > 0.5 and (A or B) then nota = "Pero de lo tuyo te conviene más: " .. (A and G.Con(A.p.nombre, A.p.id) or "") .. (A and B and " y " or "") .. (B and G.Con(B.p.nombre, B.p.id) or "") .. "." end
	end
	return suma, r, p, st, pierde, nota, sube
end
-- las palabras de una mejora ya calculada. Con la mano vacía no hay con qué comparar el daño
-- Siempre contra la que llevás en ese espacio, no contra todo el personaje (pedido del 31/12/2026).
G.CASI = 0.10 -- menos de un 10% más que la tuya es casi igual
-- Lo que da la tuya y cuánto más rinde la nueva (0,59 = 59% más). Con el espacio vacío, o si la tuya no suma nada, no hay con qué comparar: rinde es nil. E: el equipo, si todavía se está calculando
function G.Contra(m, E)
	E = E or G.R and G.R.equipo
	local function vale(r)
		local s = 0
		for _, v in pairs(E and E.puesto[r] and E.puesto[r].partes or {}) do s = s + v end
		return s
	end
	local s = m.vacio and 0 or vale(m.ranura)
	if m.ranura == 16 and m.p and m.p.hueco == 16 then s = s + vale(17) end -- una de dos manos reemplaza a las dos
	if s <= 0.5 then return 0, nil end
	return s, m.suma / s
end
-- Tan parecida a la que llevás que no vale la pena ni cambiar ni lamentarse: para arriba o para abajo
function G.EsCasi(m, E)
	local _, v = G.Contra(m, E)
	return v ~= nil and math.abs(v) < G.CASI
end
function G.CuantoDe(m, E)
	if m.efecto then return "Efecto especial", "1F8080" end
	local _, v = G.Contra(m, E)
	if not v then return "Te mejora", "2F8A36" end
	if v < G.CASI then return "Casi igual", "6A6A6A" end
	return v >= 2 and "El triple" or v >= 0.995 and "El doble" or "+" .. math.floor(v * 100 + 0.5) .. "%", "2F8A36"
end
-- sin nada con qué comparar: por qué
function G.SinTuya(m) return m.vacio and "Espacio vacío" or "La tuya no suma" end
-- lo mismo en una frase. tuya: cómo se nombra la que llevás
function G.FraseDe(m, tuya)
	local cuanto = G.CuantoDe(m)
	if cuanto == "Te mejora" then return m.vacio and "Te mejora: ese espacio está vacío" or "Te mejora: la tuya no te suma nada" end
	if cuanto == "Casi igual" then return "Casi igual a " .. tuya end
	return cuanto:find("^%+") and cuanto .. " contra " .. tuya or cuanto .. " que " .. tuya
end
-- La habilidad con un tipo de arma nuevo se sube rápido: se avisa, sin bajarla en la lista. Devuelve el aviso, o nil.
local HABILIDAD = { e1 = 43, h1 = 44, m1 = 54, da = 173, pu = 473, e2 = 55, h2 = 172, m2 = 160, ba = 136, as = 229, ar = 45, fu = 46, bl = 226 }
-- ¿El juego dice que todavía no aprendiste este tipo de arma? Es solo una indicación: no cambia el orden.
-- Si tampoco conoce la del arma que llevás puesta, es que no contesta, y entonces no se dice nada.
local function aprendida(tipo)
	local id = HABILIDAD[tipo]
	if not id or not (C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID) then return end
	local ok, d = pcall(C_SkillInfo.GetSkillLineInfoByID, id)
	if not ok then return end
	if d == nil then return false end
	local rango = type(d) == "table" and G.Juego.visible(d.rank)
	if type(rango) == "number" then return rango > 0 end
end
function G.NoSabeUsar(p)
	if not HABILIDAD[p.tipo] or aprendida(p.tipo) ~= false then return false end
	local E = G.R and G.R.equipo
	for _, r in ipairs({ 16, 17, 18 }) do
		local e = E and E.puesto[r]
		if e and e.pieza and aprendida(e.pieza.tipo) then return true end
	end
	return false
end
function G.AvisoHabilidad(p)
	local id = HABILIDAD[p.tipo]
	if not id or not (C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID) then return end
	local ok, d = pcall(C_SkillInfo.GetSkillLineInfoByID, id)
	local rango = ok and type(d) == "table" and G.Juego.visible(d.rank)
	local nivel = G.Juego.visible(UnitLevel("player")) or 1
	if not ok then return end
	if G.NoSabeUsar(p) then return "No sabés usar este tipo de arma. Te lo enseña un maestro de armas" .. (p.tipo == "as" and " desde el nivel 20, por 1 de oro." or " por 10 de plata.") .. " Al principio vas a fallar golpes: se pasa peleando." end
	if type(rango) ~= "number" or rango <= 0 then return "Si todavía no sabés usar este tipo de arma, te lo enseña un maestro de armas." end
	if rango < nivel * 4 then return "Tu habilidad con este tipo de arma es " .. rango .. " de " .. nivel * 5 .. ": sube rápido contra enemigos de menor nivel." end
end

