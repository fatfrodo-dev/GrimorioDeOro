-- Bienvenida y tutorial: la primera vez que abrís el libro, te muestra cada parte. Se corta cuando quieras.
local _, G = ...
local T = {}
G.Tutorial = T
local L = G.Libro
local Z = L.piezas
local en = Z.en
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA

local PIE = { 20, Z.ALTO - 32, 660, 26 }
local function hoja(x, y, w, h) return { x + Z.COSTADO, y + Z.ARRIBA, w, h } end
-- Cada paso: una frase y hasta tres señas. Una seña es un recorte de lo que se ve en esa página y qué quiere decir, para reconocerla después sin leer.
-- p: página; z: zona que se ilumina; t: título; d: la frase; s: las señas { dibujo, dato, texto }; pie: un renglón final. parte y abre: qué mostrar adentro de la página.
local I = "Interface\\Icons\\"
local IZQ, DER = hoja(M - 6, 4, H + 28, 520), hoja(D - 6, 4, H + 28, 520)
local PASOS = {
	{ p = "Inicio", t = "Este es tu Grimorio", d = "Miro lo que tenés y te digo qué conviene hacer hoy.", s = {
		{ "icono", I .. "INV_Misc_Coin_01", "Qué vender, y a cuánto." },
		{ "icono", I .. "INV_Chest_Plate05", "Qué equipo te mejora, y dónde está." },
		{ "icono", I .. "Trade_BlackSmithing", "Cómo subir tus profesiones gastando menos." } }, pie = "Son dos minutos. La decisión siempre es tuya.\n|cffffd84aUn libro de Fat Frodø|r" },
	{ p = "Inicio", z = { 22, 70, Z.ANCHO - 44, 36 }, t = "Moverte por el libro", d = "Cada pestaña es un capítulo.", s = {
		{ "lengueta", "Proximo-der", "La lengüeta de cuero lleva a la otra parte del capítulo." },
		{ "punta", nil, "La punta doblada pasa la hoja." } } },
	{ p = "Inicio", z = PIE, t = "Lo único que te pido", datos = true, d = "Un escaneo por día en la subasta, con Auctionator. Lo demás lo leo solo.\n\nSi algo está en rojo, tocalo y te digo cómo resolverlo." },
	{ p = "Inicio", z = hoja(M - 6, 4, H + 12, 510), t = "¿Qué hacemos hoy?", d = "Tocá una puerta y empezá por ahí.", s = {
		{ "puerta", { "Hacer oro", "Las Minas de la Muerte" }, "Cuatro puertas: cada una dice qué hay adentro." },
		{ "puerta", { "Entrar", "Gnomeregan" }, "Abajo, la mazmorra que más te mejora hoy." } }, pie = "A la derecha, lo que no conviene olvidar." },
	{ p = "Lo que viene", z = IZQ, t = "Próximo", d = "En Inicio, la lengüeta Próximo: tu camino, nivel por nivel.", s = {
		{ "parada", { "40", "papel" }, "En qué nivel llega cada cosa." },
		{ "icono", I .. "INV_Misc_Coin_02", "Tocá una y te digo cuánto oro juntar y a dónde ir." } } },
	{ p = "Mi personaje", z = DER, t = "Mejorar tu equipo", d = "Comparo miles de piezas con las tuyas, según tus talentos.", s = {
		{ "medida", 0.6, "Marrón, lo que da la tuya. Verde, lo que agrega la nueva." },
		{ "icono", I .. "INV_Misc_PocketWatch_01", "Si conviene esperar, arriba te digo cuál y en qué nivel." },
		{ "espacio", I .. "INV_Shoulder_02", "En tu personaje, tocá un espacio marcado: cuánto suma cada pieza, en número y en barra." } } },
	{ p = "Bolsas y banco", z = IZQ, t = "Qué vender", d = "En Mi personaje, la lengüeta Bolsas.", s = {
		{ "banda", "Subasta", "Rinde más en la subasta." },
		{ "banda", "Al vendedor", "Cualquier vendedor te lo compra." } } },
	{ p = "Bolsas y banco", z = DER, t = "Qué guardar", d = "Lo que vas a necesitar. Así no vendés hoy lo que mañana tendrías que comprar.", s = {
		{ "icono", I .. "INV_Misc_Eye_01", "Apuntá a un objeto y abajo te digo para qué es." },
		{ "candado", nil, "Con clic derecho queda protegido: nunca te voy a decir que lo vendas." } } },
	{ p = "Mazmorras", z = IZQ, t = "Mazmorras y bandas", d = "Primero, las que más te sirven hoy. Tocá una para entrar.", s = {
		{ "verde", "3 mejoras", "Cuántas piezas te mejoran ahí." },
		{ "icono", I .. "INV_Misc_Bone_Skull_02", "Adentro: jefes, botín, mapa y misiones." },
		{ "lengueta", "Bandas-der", "Las bandas están en la otra parte." } } },
	{ p = "Profesiones", parte = 3, z = DER, t = "La ruta de tu profesión", d = "El camino más barato, con los precios de hoy y lo que ya tenés.", s = {
		{ "parada", { "150", "hoy" }, "El paso de hoy: qué hacer, cuántas veces y a qué nivel llegás." },
		{ "parada", { "225", "rango" }, "Acá tenés que subir de rango." },
		{ "boton", "Mapa", "Te muestra a dónde ir. La chinche de al lado lo guarda en tus marcas." } } },
	{ p = "Profesiones", parte = 3, z = IZQ, t = "Qué comprar", d = "Tocá un paso de la ruta y acá ves qué te falta para hacerlo.", s = {
		{ "tilde", nil, "\"Lo junto\": lo vas a recolectar vos, y no lo cuento como gasto." },
		{ "boton", "Pasar", "\"Pasar a Auctionator\" arma la lista de compras." } } },
	{ p = "Hacer oro", z = IZQ, t = "Vender lo que ya tenés", d = "Es el oro más fácil. Primero, lo que más se vende.", s = {
		{ "candado", nil, "El precio mínimo: no bajes de ahí." },
		{ "verde", "Venta rápida", "Qué tan fácil se vende." },
		{ "icono", I .. "INV_Feather_01", "En tinta roja: lo corregí con tus ventas. Tocalo y ves tus recibos." } } },
	{ p = "Hacer oro", abre = "fabricar", z = DER, t = "Fabricar para vender", d = "Solo muestro lo que deja más que vender los materiales.", s = {
		{ "icono", I .. "INV_Misc_Coin_02", "Escribí cuánto querés gastar. Para empezar, 1 o 2 de oro alcanzan." },
		{ "icono", I .. "Trade_BlackSmithing", "Tocá una receta: qué tenés, qué comprar y cuánto te queda." },
		{ "boton", "Mi meta", "Recetas que se pagan solas: elegí una y llevo la cuenta de tus ventas." } } },
	{ p = "Hacer oro", abre = "ofertas", z = DER, t = "Ofertas, a prueba", d = "Anoto cada oferta que veo y miro si después el precio subió. No gastás nada.", s = {
		{ "borde", { I .. "INV_Ore_Copper_01", "2F8A36" }, "Acerté: comprándola, ganabas." },
		{ "borde", { I .. "INV_Fabric_Linen_01", "A8261A" }, "No acerté: perdías." } }, pie = "Recién cuando acierte seguido te digo cuánto comprar." },
	{ p = "Diario", z = IZQ, t = "A dónde se va tu oro", d = "En Hacer oro, la lengüeta Diario. Anoto cada moneda que entra y que sale.", s = {
		{ "color", "3A8A3A", "Lo que entró, y de dónde." },
		{ "color", "A8261A", "Lo que gastaste, y en qué." },
		{ "icono", I .. "INV_Misc_Coin_02", "\"Mis consejos\": lo que te dije contra lo que cobraste." } } },
	{ p = "Objetos", z = IZQ, t = "Buscar cualquier objeto", d = "Escribí dos letras. A la derecha ves qué hace, para qué te sirve y dónde se consigue.", s = {
		{ "aguja", 0.2, "La aguja a la izquierda: hoy está barato. A la derecha: caro." },
		{ "icono", I .. "INV_Misc_Bag_08", "@ATAJO@ sobre un objeto de tus bolsas abre su ficha." } } },
	{ p = "Mis marcas", mapa = true, z = DER, t = "Un mapa de todo Azeroth", d = "Se abre con la chinche del pie. Arrastralo para moverte y usá la rueda para acercarte.", s = {
		{ "plano", nil, "Cada ciudad se abre por dentro, con sus barrios." },
		{ "barco", nil, "De cerca, tocá un barco y vas a su destino; una mazmorra, y ves sus jefes." },
		{ "chinche", nil, "Lo que marcás queda acá, con el camino para llegar." } } },
	{ p = "Guía", z = { 22 + 892, 70, Z.ANCHO - 44 - 892, 36 }, t = "¡Listo!", d = "Para abrir el libro, usá el botón del minimapa o escribí /grimorio.", s = {
		{ "icono", I .. "INV_Misc_QuestionMark", "Ayuda: cada cosa, paso a paso. Desde ahí podés repetir este recorrido." },
		{ "icono", I .. "INV_Misc_Gear_01", "Opciones: idioma, tamaño, sonidos y teclas." } }, pie = "Ahora, a Inicio. ¡Buena suerte!" },
}

local capa, paso
local function luces()
	-- cuatro sombras alrededor de la zona, y un marco dorado
	local s = {}
	for k = 1, 4 do s[k] = Z.color(capa, "BACKGROUND", "000000", 0.62) end
	return s
end
-- ---- los dibujos de las señas, hechos con las mismas piezas que el libro. Cada uno llena un papelito de ANCHO_ por ALTO_
local ANCHO_, ALTO_, CADA = 74, 38, 45
local MX, MY = ANCHO_ / 2, ALTO_ / 2
local function letrero(f, t, c, tam)
	local s = en(f, 4, MY - tam / 2 - 1, tam, c, "CENTER", ANCHO_ - 8)
	s:SetText(t)
	return s
end
local DIBUJO = {
	icono = function(f, cual) Z.icono(f, 26, MX - 13, MY - 13):SetTexture(cual) end,
	-- un espacio del personaje, con la flecha que avisa que hay una mejora
	espacio = function(f, cual)
		Z.icono(f, 26, MX - 13, MY - 13):SetTexture(cual)
		local s = CreateFrame("Frame", nil, f)
		s:SetAllPoints()
		Z.poner(Z.imagen(s, "Interface\\Buttons\\UI-MicroStream-Green", "OVERLAY", 0, 1, 1, 0), MX, MY - 2, 18, 18)
	end,
	borde = function(f, c)
		Z.poner(Z.color(f, "BORDER", c[2], 1), MX - 15, MY - 15, 30, 30)
		Z.poner(Z.imagen(f, c[1], "ARTWORK", 0.07, 0.93, 0.07, 0.93), MX - 12, MY - 12, 24, 24)
	end,
	lengueta = function(f, cual) Z.poner(Z.imagen(f, Z.ARTE .. "Lengueta-" .. cual .. ".tga"), MX - 18, MY - 20, 40, 40) end,
	punta = function(f) Z.poner(Z.imagen(f, Z.ARTE .. "Punta.tga"), ANCHO_ - 35, ALTO_ - 35, 32, 32) end,
	medida = function(f, n) Z.medida(f, MX - 26, MY - 5, 52, 10):Poner(1, n, 1 + n) end,
	parada = function(f, c) Z.parada(f, MX, MY, 28):Poner(c[1], c[2]) end,
	aguja = function(f, v) Z.aguja(f, 7, MY - 5, ANCHO_ - 14, 10):Poner(v) end,
	candado = function(f) Z.poner(Z.imagen(f, Z.ARTE .. "Candado.tga"), MX - 13, MY - 13, 26, 26) end,
	chinche = function(f) Z.chinche(f, MX, MY, 30):Poner(nil, "puesta") end,
	barco = function(f) Z.poner(Z.imagen(f, G.Atlas.ARTE .. "Puertos.tga", "ARTWORK", 0, 96 / 512, 16 / 128, 112 / 128), MX - 17, MY - 17, 34, 34) end,
	plano = function(f) Z.poner(Z.imagen(f, G.Atlas.ARTE .. "ciu1453_12.blp", "ARTWORK", 0.1, 0.72, 0.42, 0.72), 2, 2, ANCHO_ - 4, ALTO_ - 4) end, -- un pedazo de Ventormenta
	tilde = function(f)
		Z.poner(Z.imagen(f, "Interface\\Buttons\\UI-CheckBox-Up"), MX - 14, MY - 14, 28, 28)
		Z.poner(Z.imagen(f, "Interface\\Buttons\\UI-CheckBox-Check", "OVERLAY"), MX - 14, MY - 14, 28, 28)
	end,
	boton = function(f, t) Z.boton(f, 4, MY - 11, ANCHO_ - 8, 22, t, nil, nil, 11):EnableMouse(false) end,
	banda = function(f, cual)
		Z.poner(Z.color(f, "BORDER", Z.COLOR[cual], 1), 4, MY - 9, ANCHO_ - 8, 18)
		Z.sombra(letrero(f, cual, "FFFFFF", 11))
	end,
	color = function(f, c) Z.poner(Z.color(f, "ARTWORK", c, 1), MX - 7, 6, 14, ALTO_ - 12) end,
	verde = function(f, t) letrero(f, t, Z.VERDE, 11) end,
	-- una puerta de Inicio, en chico
	puerta = function(f, c)
		Z.poner(Z.color(f, "BORDER", "1E2A2E", 1), 4, 4, ANCHO_ - 8, ALTO_ - 8)
		local maz = G.Mazmorras.De(c[2])
		if maz then
			local i = Z.imagen(f, nil, "ARTWORK")
			Z.poner(i, 4, 4, ANCHO_ - 8, ALTO_ - 8)
			G.Mazmorras.Tira(i, maz, ANCHO_ - 8, ALTO_ - 8)
			i:SetVertexColor(0.65, 0.65, 0.65)
		end
		Z.sombra(letrero(f, c[1], Z.ORO, 11)):SetDrawLayer("OVERLAY")
	end,
}
local SENAS = 3
-- cada dibujo se hace una vez, la primera que hace falta
local function mostrarSenas(c, e, alto)
	for _, f in pairs(c.hechas) do f:Hide() end
	for k = 1, SENAS do
		local q, t = (e.s or {})[k], c.que[k]
		t:SetShown(q ~= nil)
		if q then
			local y, f = alto + (k - 1) * CADA, c.hechas[q]
			if not f then
				f = Z.marco(c, 26, y, ANCHO_, ALTO_, "F3E2B8", 1, "A8844C")
				DIBUJO[q[1]](f, q[2])
				c.hechas[q] = f
			end
			f:Show()
			t:SetText(q[3])
			-- llegan una atrás de otra, con la luz
			local function ir(v)
				f:SetAlpha(v)
				t:SetAlpha(v)
				f:SetPoint("TOPLEFT", 26 - 10 * (1 - v), -y)
				t:SetPoint("LEFT", c, "TOPLEFT", 26 + ANCHO_ + 14, -(y + MY))
			end
			G.Animar.Ir(t, 0.25, ir, G.Animar.frena, 0.12 + 0.1 * k)
		else G.Animar.Cortar(t) end
	end
	return alto + #(e.s or {}) * CADA
end
local function hacer()
	local libro = L.Ventana()
	capa = CreateFrame("Frame", nil, libro)
	capa:SetAllPoints()
	capa:SetFrameLevel(L.Encima()) -- más arriba que todas las hojas que se dan vuelta: la sombra y la luz acompañan el pase desde el principio
	capa:EnableMouse(true)
	capa.sombras = luces()
	capa.marco = Z.marco(capa, 0, 0, 10, 10, "FFE9A0", 0.06, "FFD84A")
	local c = Z.dialogo(capa, 440, 300)
	capa.c = c
	c.n = Z.sombra(en(c, 26, 24, 11, "C8B48A", "LEFT", 200))
	c.t = Z.sombra(en(c, 26, 42, 20, Z.ORO, "LEFT", 388, nil, true))
	c.d = Z.sombra(en(c, 26, 76, 15, "FFFFFF", "LEFT", 388, 6))
	c.hechas, c.que = {}, {}
	for k = 1, SENAS do
		local t = Z.sombra(Z.texto(c, 14, "FFFFFF", "LEFT", 388 - ANCHO_ - 14))
		t:SetWordWrap(true)
		t.renglones = 2
		t:SetMaxLines(2)
		c.que[k] = t
	end
	c.pie = Z.sombra(en(c, 26, 0, 13, "C8B48A", "LEFT", 388, 3))
	c.datos = {}
	for k = 1, 4 do c.datos[k] = Z.dato(c, 26, 0, 388, 22, 13, true) end
	c.salir = Z.boton(c, 24, 258, 120, 25, "Salir", nil, function() T.Terminar() end, 12)
	c.antes = Z.boton(c, 176, 258, 110, 25, "Anterior", nil, function() T.Ir(paso - 1) end, 12)
	c:SetClipsChildren(true) -- el alto cambia de a poco: lo de abajo no asoma
	c.sigue = Z.boton(c, 294, 258, 122, 25, "Siguiente", nil, function() if paso >= #PASOS then T.Terminar() else T.Ir(paso + 1) end end, 12)
	capa:Hide()
	G.Animar.AlCerrar(capa)
end
local function iluminar(z)
	local W, A = Z.ANCHO, Z.ALTO
	local x, y, w, h = 0, 0, 0, 0
	if z then x, y, w, h = z[1], z[2], z[3], z[4] end
	local s = capa.sombras
	Z.poner(s[1], 4, 4, W - 8, math.max(1, (z and y or A - 4) - 4))
	for k = 2, 4 do s[k]:SetShown(z ~= nil) end
	capa.marco:SetShown(z ~= nil)
	if not z then return end
	Z.poner(s[2], 4, y + h, W - 8, math.max(1, A - 6 - y - h))
	Z.poner(s[3], 4, y, math.max(1, x - 4), h)
	Z.poner(s[4], x + w, y, math.max(1, W - 4 - x - w), h)
	Z.poner(capa.marco, x - 2, y - 2, w + 4, h + 4)
end
-- la luz se corre de una parte a la otra
local VIAJE, antes = {}, nil
local function cubrir(z)
	local a = antes
	antes = z
	if not (z and a and capa:IsShown()) then
		G.Animar.Cortar(capa)
		return iluminar(z)
	end
	G.Animar.Ir(capa, 0.35, function(t)
		local q = {}
		for k = 1, 4 do q[k] = a[k] + (z[k] - a[k]) * t end
		iluminar(q)
	end, G.Animar.suave)
end
-- y el cartel viaja con ella: cambia de lugar y de alto mientras aparece el texto nuevo
local function viajar(c, x1, y1, h1)
	local function poner(x, y, h)
		c.x, c.y, c.h = x, y, h
		c:ClearAllPoints()
		c:SetPoint("CENTER", x, y)
		c:SetHeight(h)
	end
	local letras = { c.n, c.t, c.d, c.pie }
	if not (capa:IsShown() and not capa.yendo and c.x and G.Animar.Prendido()) then
		G.Animar.Cortar(VIAJE)
		for _, o in ipairs(letras) do o:SetAlpha(1) end
		return poner(x1, y1, h1)
	end
	local x0, y0, h0 = c.x, c.y, c.h
	G.Animar.Ir(VIAJE, 0.35, function(t)
		poner(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, h0 + (h1 - h0) * t)
		for _, o in ipairs(letras) do o:SetAlpha(t) end
	end, G.Animar.suave)
end
-- el estado de cada dato, que cambia solo cuando hacés lo que faltaba
function T.Datos()
	if not capa then return end
	local e = PASOS[paso]
	local E = e and e.datos and G.Juego.Estados() or {}
	for k, f in ipairs(capa.c.datos) do f:Poner(E[k]) end
end
function T.Ir(n)
	paso = math.max(1, math.min(#PASOS, n))
	local e = PASOS[paso]
	if e.abre then L.VerOro(e.abre)
	elseif e.parte then
		if G.R and G.R.prof[1] then L.VerProfesion(L.PaginaDe("Profesiones").elegida or G.R.prof[1].nombre, e.parte) else L.Ir(e.p) end
	else L.Ir(e.p) end
	if e.mapa then -- apoyada la hoja, el mapa viaja hasta tu capital, que se abre delante tuyo
		C_Timer.After(G.Animar.Prendido() and 0.9 or 0, function()
			if PASOS[paso] == e and capa:IsShown() and L.Actual() == e.p then G.Atlas.IrACiudad(G.esHorda and 1454 or 1453) end
		end)
	end
	local z = e.z
	cubrir(z)
	local c = capa.c
	c.n:SetText(paso == 1 and (G.DB.tutorialVisto and "Repaso" or "Primera vez") or "Paso " .. paso - 1 .. " de " .. #PASOS - 1)
	c.t:SetText(e.t)
	c.d:SetText(type(e.d) == "function" and e.d() or e.d)
	c.salir:SetShown(paso < #PASOS)
	c.salir:Poner(paso == 1 and "Ahora no" or "Salir")
	c.antes:SetShown(paso > 1)
	c.sigue:Poner(paso == 1 and "Empezar" or paso == #PASOS and "Terminar" or "Siguiente")
	-- el cartel mide lo que mide el texto
	local alto = 76 + math.ceil(c.d:GetStringHeight()) + 22
	T.Datos()
	if e.datos then
		for k, f in ipairs(c.datos) do f:SetPoint("TOPLEFT", 26, -(alto - 8 + (k - 1) * 25)) end
		alto = alto + #G.Juego.Estados() * 25 + 4
	end
	if e.s then alto = mostrarSenas(c, e, alto - 8) + 6 else mostrarSenas(c, e, alto) end
	c.pie:SetText(e.pie or "")
	if e.pie then
		c.pie:SetPoint("TOPLEFT", 26, -alto)
		alto = alto + math.ceil(c.pie:GetStringHeight()) + 14
	else alto = alto + (e.s and 6 or 0) end
	c.salir:SetPoint("TOPLEFT", 24, -alto)
	c.antes:SetPoint("TOPLEFT", 176, -alto)
	c.sigue:SetPoint("TOPLEFT", 294, -alto)
	-- el cartel va del lado que no tapa lo que se está mostrando
	local x1, y1, h1 = 0, 0, alto + 43
	if not z or z[3] > 700 then y1 = z and z[4] > 100 and -60 or 0
	else x1, y1 = z[1] + z[3] / 2 < Z.ANCHO / 2 and 256 or -256, -20 end
	viajar(c, x1, y1, h1)
	capa:Show()
end
-- Sale una vez con cada versión grande (0.18, 0.19) y no con las que solo traen arreglos (0.18.1): cuentan los dos primeros números.
local function version() return C_AddOns.GetAddOnMetadata("GrimorioDeOro", "Version") or "?" end
local function grande(v) return type(v) == "string" and (v:match("^%d+%.%d+") or v) or nil end
local function visto() return grande(G.DB.tutorialVisto) == grande(version()) end
function T.Cuantos() return #PASOS end
function T.Falta() return not visto() end
function T.Empezar()
	L.Abrir()
	if not capa then hacer() end
	T.Ir(1)
end
function T.Terminar()
	G.DB.tutorialVisto = version()
	if capa then capa:Hide() end
	if paso and paso < #PASOS and paso > 1 then G.Decir("Podés repetirlo desde Ayuda.") end
end
-- la primera vez que se abre el libro. Si lo cierra a la mitad, sigue donde quedó.
function T.Ocultar() if capa then capa:Hide() end end
function T.AlAbrir()
	if visto() or G.Autoprueba and G.Autoprueba.Corriendo then return end
	C_Timer.After(0.1, function()
		if not L.Abierto() or visto() or G.Autoprueba and G.Autoprueba.Corriendo then return end
		if not capa then
			hacer()
			T.Ir(1)
		end
	end)
end
