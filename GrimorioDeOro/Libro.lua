-- El libro: la ventana, las pestañas y el pase de hojas. Está cerrado hasta que lo abrís y solo dibuja lo que ya calculó el motor.
local _, G = ...
local L = {}
G.Libro = L
local Z, A = G.Piezas_, G.Animar
L.piezas = Z
local ANCHO, ALTO, ARRIBA, COSTADO = Z.ANCHO, Z.ALTO, Z.ARRIBA, Z.COSTADO
local ABAJO = 63 -- entre la hoja y el borde de la ventana: el grosor de las hojas, la tapa y un poco de fondo
local color, imagen, poner, texto, sombra = Z.color, Z.imagen, Z.poner, Z.texto, Z.sombra

-- Los capítulos, en el orden de las pestañas. Para cambiar ese orden alcanza con mover un renglón: las pestañas, los números de página y el pase de hojas salen de acá.
-- El primer nombre es la página de la pestaña; los demás, las páginas que van adentro.
local CAPITULOS = {
	{ "Inicio", "Lo que viene" },
	{ "Mi personaje", "Bolsas y banco" },
	{ "Mazmorras", "Bandas" },
	{ "Profesiones" },
	{ "Hacer oro", "Diario" },
	{ "Objetos" },
}
local FINALES = { { "Guía", "Aprendé", "Info" }, { "Opciones" } } -- los dos botones chicos: siempre al final del libro
local TAPAS, DENTRO = {}, {}
L.ORDEN = {} -- las páginas, en el orden en que se pasan
for _, T in ipairs({ CAPITULOS, FINALES }) do
	for _, c in ipairs(T) do
		if T == CAPITULOS then TAPAS[#TAPAS + 1] = c[1] end
		for k, n in ipairs(c) do
			L.ORDEN[#L.ORDEN + 1] = n
			if k > 1 then DENTRO[n] = c[1] end
		end
	end
end
local CHICAS = { { "Guía", "Ayuda", "INV_Misc_QuestionMark" }, { "Opciones", "Opciones", "INV_Gizmo_02" } } -- arriba a la derecha: {página, rótulo, ícono}
local NOMBRE = { ["Diario"] = "Diario de oro", ["Guía"] = "Ayuda: guía", ["Aprendé"] = "Ayuda: consejos", ["Info"] = "Ayuda: sobre el libro" }
local LUGAR = {}
for k, n in ipairs(L.ORDEN) do LUGAR[n] = k end
-- Una hoja suelta: se llega solo desde la suya y no cuenta como página. Está justo después de ella, y para lo demás vale como ella.
local SUELTAS = { ["Oro abierto"] = "Hacer oro", ["Mis marcas"] = "Inicio" }
for n, de in pairs(SUELTAS) do LUGAR[n], DENTRO[n], NOMBRE[n] = LUGAR[de] + 0.5, de, NOMBRE[de] or de end
-- la página que sigue para ese lado; desde una hoja suelta, para atrás se vuelve a la suya
local function vecina(n, paso)
	if SUELTAS[n] and paso < 0 then return SUELTAS[n] end
	return L.ORDEN[math.floor(LUGAR[n]) + paso]
end
local COMO, paginas, tapas, actual = {}, {}, {}, "Inicio"
-- de qué pestaña es la página abierta. El mapa es de la pestaña desde donde lo pediste; tus marcas, de ninguna
local function capitulo()
	local n = actual
	if n == "Mis marcas" then
		n = G.Mapa.DeDonde()
		if not n then return end
	end
	return DENTRO[n] or n
end
L.Capitulo = capitulo
local libro, hoja, WH, HH
local visto = {} -- las páginas que ya se mostraron desde que se abrió el libro

function L.Pagina(nombre, hacer, refrescar) COMO[nombre] = { hacer, refrescar } end
-- los modelos en 3D se guardan mientras pasa una hoja: el juego los dibuja siempre encima
L.MODELOS = {}
function L.AlPasarHoja(si) for _, f in ipairs(L.MODELOS) do pcall(f, si) end end
-- Un modelo en 3D no se dobla con la hoja. Al irse se queda hasta que la hoja lo alcanza y se desvanece debajo de ella; al llegar aparece de a poco,
-- cuando la hoja lo destapa o cuando ya se apoyó. p: su página; x0 y x1: dónde empieza y dónde termina en el libro abierto.
local enPase = {}
function L.Modelo3D(f, p, x0, x1)
	local lomo, papel = WH / 2, nil
	local der = x0 >= lomo
	local cerca, lejos = der and x0 - lomo or lomo - x1, der and x1 - lomo or lomo - x0 -- del lomo a cada borde
	local medio = (cerca + lejos) / 2
	table.insert(L.MODELOS, function(pasa)
		if not pasa then
			if papel == "llega" and f:IsVisible() then
				local a = f:GetAlpha()
				A.Ir(f, A.MEDIO, function(q) f:SetAlpha(a + (1 - a) * q) end)
			else f:SetAlpha(1) end
			papel = nil
			return
		end
		A.Cortar(f)
		local visible = f:IsVisible()
		papel = paginas[actual] == p and "llega" or visible and "sale" or "esconde"
		f:SetAlpha(papel == "sale" and 1 or 0)
	end)
	-- primero y ultimo: a cuánto del lomo está el pliegue de la primera hoja y el de la última
	enPase[#enPase + 1] = function(primero, ultimo, atras, W)
		local deAca = der ~= (atras or false) -- la hoja se levanta de esta página; si no, se apoya en ella
		local v
		if papel == "sale" then
			if deAca then v = (2 * primero - W - medio) / (lejos - medio) else v = (medio - (W - 2 * primero)) / (medio - cerca) end
		elseif papel == "llega" and deAca then v = (medio - ultimo) / (medio - cerca)
		else return end
		f:SetAlpha(math.max(0, math.min(1, v)))
	end
end
function L.Ventana() return libro end
function L.Actual() return actual end

-- si una página falla, el resto sigue andando y /grimorio prueba dice qué pasó
local function probar(n, f, p)
	local ok, e = pcall(f, p)
	if ok then return end
	if not G.falla then G.Decir("|cffff5a4aFalló la página " .. n .. ".|r Escribí /grimorio reporte y enviá ese texto.") end
	G.falla = n .. ": " .. tostring(e)
	G.Reporte.Falla(n, e)
end
-- Cada página está partida en dos por el lomo, y cada mitad vive en su propio recorte. Así, al pasar la hoja, la mitad que llega viaja
-- entera arriba de la hoja, con sus textos y botones de verdad, mientras la otra mitad ya espera abajo.
local function lado(p)
	local r = CreateFrame("Frame", nil, hoja)
	r:SetClipsChildren(true)
	r:SetAllPoints()
	r:Hide()
	p = p or CreateFrame("Frame", nil, r)
	p:SetPoint("TOPLEFT", hoja)
	p:SetSize(WH, HH)
	p.recorte = r
	return p
end
-- Pasa a "der" todo lo que está a la derecha del lomo. Lo que ocupa las dos hojas (los grupos que se muestran juntos) se parte igual, por dentro.
local function mudar(o, viejo, nuevo, marco)
	local P = {}
	for k = 1, o:GetNumPoints() do
		local a, r, b, x, y = o:GetPoint(k)
		P[k] = { a, (r == nil or r == viejo) and nuevo or r, b, x, y }
	end
	local nivel = marco and o:GetFrameLevel() - viejo:GetFrameLevel()
	o:SetParent(nuevo)
	if nivel then o:SetFrameLevel(math.max(0, nuevo:GetFrameLevel() + nivel)) end
	o:ClearAllPoints()
	for _, q in ipairs(P) do o:SetPoint(q[1], q[2], q[3], q[4], q[5]) end
end
local function partir(izq, der)
	local x0, W = izq:GetLeft(), WH / 2
	if not x0 then return end
	for tipo, lista in ipairs({ { izq:GetRegions() }, { izq:GetChildren() } }) do
		for _, o in ipairs(lista) do
			local a, w = o:GetLeft(), o:GetWidth() or 0
			a = a and a - x0
			if a and a >= W - 1 then mudar(o, izq, der, tipo == 2)
			elseif a and a + w > W + 60 and tipo == 2 then
				local d = CreateFrame("Frame", nil, der)
				d:SetAllPoints(der)
				d:SetFrameLevel(der:GetFrameLevel() + o:GetFrameLevel() - izq:GetFrameLevel())
				d:SetShown(o:IsShown())
				hooksecurefunc(o, "Show", function() d:Show() end)
				hooksecurefunc(o, "Hide", function() d:Hide() end)
				hooksecurefunc(o, "SetShown", function(_, v) d:SetShown(v and true or false) end)
				partir(o, d)
			end
		end
	end
end
local function mostrar(p, si)
	p.recorte:SetShown(si)
	p.der.recorte:SetShown(si)
end
-- Cada página se arma la primera vez que se abre.
-- Las demás se van armando de fondo y de a pedacitos: cada uno usa unos milisegundos del cuadro y sigue en el próximo, así nada se traba.
-- Z.respiro() marca dónde se puede cortar (Piezas.lua). Si abren una a medio armar, se termina en el acto.
local obra, TROZO = nil, 3
local function hacerPagina(n)
	local p = lado()
	p.der, p.Refrescar, p.AlIrse, p.AlLlegar = lado(), COMO[n][2], false, false
	return p
end
local function empezarObra(n)
	local o = { n = n, p = hacerPagina(n) }
	o.co = coroutine.create(function()
		COMO[n][1](o.p)
		partir(o.p, o.p.der)
		o.armada = true
		if not o.ya then o.p.Refrescar(o.p) end -- y se escribe una vez: los renglones también se crean la primera vez
	end)
	obra = o
end
-- Un pedacito más, o todo lo que falta. Devuelve true cuando la página quedó lista (o hay que armarla de nuevo, de una vez).
local function seguirObra(todo)
	local o = obra
	o.ya = todo -- la abrieron: quien la abre la escribe
	Z.cortes(o.co, not todo and debugprofilestop() + TROZO or nil)
	local ok, e = coroutine.resume(o.co)
	Z.cortes()
	if ok and coroutine.status(o.co) ~= "dead" then return false end
	obra = nil
	if o.armada then paginas[o.n] = o.p
	else -- no se dejó armar por partes: se descarta, y al abrirla se arma entera
		mostrar(o.p, false)
		L.entera = L.entera or {}
		L.entera[o.n] = tostring(e)
	end
	return true
end
local function pagina(n)
	if not paginas[n] and obra and obra.n == n then seguirObra(true) end
	if not paginas[n] then
		local p = hacerPagina(n)
		paginas[n] = p
		probar(n, COMO[n][1], p)
		probar(n, function() partir(p, p.der) end)
	end
	return paginas[n]
end
function L.Obra() return obra and obra.n end
L.PaginaDe = pagina

-- ---- pasar de a una página: se toca la esquina de abajo o el borde de afuera de la hoja, como en los lectores de libros.
-- La esquina está siempre apenas levantada, para que se note que se puede tocar, y al acercarte se dobla del todo.
local PUNTA, QUIETA = 66, 0.3
local pase -- el pase de hojas en curso: { hojas, paginas (la que trae cada hoja; la última es la que llega), t, sale, entra, atras }
local puntas = {}
local guarda = {} -- la primera hoja del libro
local function asomar(izq, si, tarda)
	local t = puntas[izq]
	if not t then
		if not si then return end
		local f = CreateFrame("Frame", nil, hoja)
		f:SetAllPoints()
		f:SetFrameLevel(hoja:GetFrameLevel() + 60)
		t = imagen(f, Z.ARTE .. "Punta.tga", "ARTWORK", izq and 1 or 0, izq and 0 or 1, 0, 1)
		t:SetPoint(izq and "BOTTOMLEFT" or "BOTTOMRIGHT", izq and -0.6 or 0.6, -0.6) -- pisa apenas el canto de las hojas: si no, asoma una línea de la página
		t.va = 0
		puntas[izq] = t
	end
	local desde, meta = t.va, si == true and 1 or si or 0
	A.Ir(t, tarda or (meta > desde and 0.24 or 0.16), function(q)
		t.va = desde + (meta - desde) * q
		t:SetShown(t.va > 0.03)
		t:SetSize(math.max(1, PUNTA * t.va), math.max(1, PUNTA * t.va))
	end)
end
local function bajarPuntas()
	for _, t in pairs(puntas) do
		A.Cortar(t)
		t.va = 0
		t:Hide()
	end
end
-- cada esquina en su lugar: doblada si el mouse está encima, apenas levantada si hay una página para ese lado
local lenguetas = {}
local function enSolapa()
	for _, t in ipairs(lenguetas) do if t:IsVisible() and t.b:IsMouseOver() then return true end end
	return false
end
local function acomodarPuntas(tarda)
	for _, b in ipairs({ libro.antes, libro.despues }) do
		local t = puntas[b == libro.antes]
		if b.anda and b:IsVisible() then asomar(b == libro.antes, b:IsMouseOver() and not enSolapa() and true or QUIETA, tarda)
		elseif t and t.va > 0 then asomar(b == libro.antes, false) end
	end
end
-- mientras no la usaste, al abrir el libro la esquina derecha se mueve una vez, como si entrara aire
local function invitar()
	if (G.DB.esquina or 0) >= 3 or not A.Prendido() or not libro.despues.anda then return end
	C_Timer.After(1.6, function()
		if not L.Abierto() or pase or not libro.despues.anda or libro.despues:IsMouseOver() then return end
		asomar(false, 0.8, 0.45)
		C_Timer.After(0.6, function() if L.Abierto() and not pase then acomodarPuntas(0.4) end end)
	end)
end

-- ---- el pase de hojas
-- La hoja es blanda: se levanta del borde y se da vuelta sobre un pliegue que viaja hasta el lomo. Adelante del pliegue sigue la página que se va,
-- atrás ya se ve la que llega, y en el dorso de la hoja viene la otra mitad de la que llega, hasta que se apoya en su lugar.
local DURA, ENTRE = 0.75, 0.11
local DURA_PUNTA = 0.85 -- la hoja tomada de la esquina
local PAPEL = "Interface\\ItemTextFrame\\Book"
local PU, PA, PV = 476.5 / 512, 17 / 512, 495.5 / 512 -- lo que ocupa el papel dentro de su imagen
-- El papel baja hacia el lomo, arriba y abajo por igual, como en el libro de hechizos del juego, y se oscurece de a poco. d: distancia al lomo, en píxeles.
local function penumbra(d) return 1 - 0.56 * math.exp(-d / 13) - 0.2 * math.exp(-d / 46) end
local function hundido(d) return 13 * math.exp(-d / 20) end -- la misma curva que tapa.py
local LOMO = { 0, 2, 5, 9, 14, 20, 28, 38, 52, 72, 100, 140 } -- dónde se corta el papel quieto, contando desde el lomo
local PLIEGUE = { { 0, 0.34 }, { 4, 0.52 }, { 10, 0.74 }, { 20, 0.94 }, { 32, 1 }, { 60, 0.93 }, { 100, 0.87 }, { 180, 0.96 } } -- la luz sobre la curva de la hoja, contando desde el pliegue
local capaPase, resguardo = nil, {}
-- Cada sombra va en tiras: así se apaga de a poco y sigue el borde curvo del papel sobre el que cae, sin asomar por arriba ni por abajo.
local TIRAS = 9
local function tiras(f, capa)
	local T = {}
	for k = 1, TIRAS do
		T[k] = f:CreateTexture(nil, capa)
		T[k]:SetTexture("Interface\\Buttons\\WHITE8X8")
	end
	return T
end
local function hacerHoja()
	local f = CreateFrame("Frame", nil, capaPase)
	f:SetAllPoints()
	f.papel = {}
	for k = 1, #LOMO + #PLIEGUE do
		f.papel[k] = f:CreateTexture(nil, "ARTWORK")
		f.papel[k]:SetTexture(PAPEL)
	end
	-- la sombra que la hoja levantada hace a cada lado
	f.antes, f.despues = tiras(f, "BACKGROUND"), tiras(f, "BACKGROUND")
	f.arriba = CreateFrame("Frame", nil, capaPase)
	f.arriba:SetAllPoints()
	f.curva = tiras(f.arriba, "ARTWORK")
	return f
end
local function suave(x)
	x = math.max(0, math.min(1, x))
	return x * x * (3 - 2 * x)
end
local function luzPliegue(c)
	for k = 2, #PLIEGUE do
		local a, b = PLIEGUE[k - 1], PLIEGUE[k]
		if c <= b[1] then return a[2] + (b[2] - a[2]) * (c - a[1]) / (b[1] - a[1]) end
	end
	return 1
end
local NEGRO = { [0] = CreateColor(0, 0, 0, 0) }
local function negro(a)
	local k = math.floor(a * 100 + 0.5)
	NEGRO[k] = NEGRO[k] or CreateColor(0, 0, 0, k / 100)
	return NEGRO[k]
end
-- Una sombra que nace en "fuerte" con fuerza a y se apaga en "nada", sin salirse del libro.
-- borde(x): cuánto sube ahí el borde de arriba y cuánto el de abajo; sin él, el del papel apoyado.
local function apoyado(x)
	local y = hundido(math.abs(x - WH / 2))
	return -y, -y
end
local function sombrear(T, fuerte, nada, a, borde)
	borde = borde or apoyado
	local n = #T
	for k, t in ipairs(T) do
		-- las tiras son más angostas junto al borde fuerte, que es donde más cambia
		local u, v = ((k - 1) / n) ^ 1.5, (k / n) ^ 1.5
		local p, q = fuerte + (nada - fuerte) * u, fuerte + (nada - fuerte) * v
		local ap, aq = a * (1 - u) ^ 2, a * (1 - v) ^ 2
		if p > q then p, q, ap, aq = q, p, aq, ap end
		local dentro = q > 0 and p < WH and q - p > 0.05 and a > 0.005
		if p < 0 then ap, p = ap + (aq - ap) * -p / (q - p), 0 end
		if q > WH then aq, q = aq + (ap - aq) * (q - WH) / (q - p), WH end
		t:SetShown(dentro)
		if dentro then
			t:ClearAllPoints()
			t:SetPoint("TOPLEFT", hoja, "TOPLEFT", p, 0)
			t:SetSize(math.max(0.1, q - p), HH)
			t:SetGradient("HORIZONTAL", negro(ap), negro(aq))
			local sp, bp = borde(p)
			local sq, bq = borde(q)
			t:SetVertexOffset(1, 0, sp)
			t:SetVertexOffset(2, 0, bp)
			t:SetVertexOffset(3, 0, sq)
			t:SetVertexOffset(4, 0, bq)
		end
	end
end
-- cuánto levanta la hoja en el aire a d píxeles del lomo, con el pliegue en f: en el pliegue está a media altura; enseguida llega a lo más alto y baja de a poco hasta la punta
local function levanta(d, f)
	local W = WH / 2
	local c, alza = math.max(0, d - f), 9 * math.sin(math.pi * f / W)
	return alza * (0.35 + 0.65 * math.sin(math.pi / 2 * math.min(1, c / 45))) * (1 - 0.45 * c / math.max(1, W - f)), hundido(d) * (1 - f / W) ^ 3
end
-- Dibuja el dorso de una hoja con el pliegue a f píxeles del lomo. De ahí en más, cada punto del papel que está a d del lomo cae en W ± (2f - d).
local function dibujarHoja(h, f, atras)
	local W = WH / 2
	local s = atras and -1 or 1
	local quieta = (1 - f / W) ^ 3 -- cuánto se parece ya a la página apoyada
	-- los cortes: los del pliegue y los del lomo que ya pasaron, en orden
	local Q, n = {}, 0
	local i, j = 1, 1
	while i <= #PLIEGUE or j <= #LOMO do
		local a, b = PLIEGUE[i] and f + PLIEGUE[i][1] or 1e9, LOMO[j] or 1e9
		local d = math.min(a, b)
		if a <= b then i = i + 1 end
		if b <= a then j = j + 1 end
		if d >= f and d < W - 0.5 and (n == 0 or d - Q[n] > 0.5) then
			n = n + 1
			Q[n] = d
		end
	end
	Q[n + 1] = W
	for k, t in ipairs(h.papel) do
		local a, b = Q[k], Q[k + 1]
		t:SetShown(k <= n)
		if k <= n then
			local function luz(d) return (1 - (1 - penumbra(d)) * quieta) * (1 - (1 - luzPliegue(d - f)) * (1 - quieta)) end
			local xa, xb = W + s * (2 * f - a), W + s * (2 * f - b)
			local da, db = a, b
			if xb < xa then xa, xb, da, db = xb, xa, b, a end
			local la, lb = luz(da), luz(db)
			t:ClearAllPoints()
			t:SetPoint("TOPLEFT", hoja, "TOPLEFT", xa, 0)
			t:SetSize(math.max(0.5, xb - xa), HH)
			t:SetTexCoord(da / W * PU, db / W * PU, PA, PV)
			t:SetGradient("HORIZONTAL", CreateColor(la, la, la, 1), CreateColor(lb, lb, lb, 1))
			local sa, ba = levanta(da, f)
			local sb, bb = levanta(db, f)
			t:SetVertexOffset(1, 0, sa - ba)
			t:SetVertexOffset(2, 0, -sa - ba)
			t:SetVertexOffset(3, 0, sb - bb)
			t:SetVertexOffset(4, 0, -sb - bb)
		end
	end
	local alto = math.sin(math.pi * f / W)
	local punta, pliegue = W + s * (2 * f - W), W + s * f
	sombrear(h.antes, punta, punta - s * (18 + 50 * alto), 0.55 * alto)
	sombrear(h.despues, pliegue, pliegue + s * (24 + 130 * alto), 0.55 * alto)
end
-- ---- la hoja tomada de la esquina. La punta va de su lugar hasta el otro lado del libro, primero en el aire y al final apoyada; el pliegue es la línea que
-- queda a mitad de camino entre la punta y su lugar, así que nace inclinado y se endereza. Derecho, sigue el dibujo de arriba.
-- Las cuentas van en distancias al lomo, para un solo lado: el otro es su espejo.
-- Cuánto levanta la punta según cuánto avanzó, en partes del ancho de la hoja
local ALZA = { { 0, 0 }, { 0.12, 0.12 }, { 0.38, 0.175 }, { 0.75, 0.15 }, { 1.1, 0.075 }, { 1.42, 0 } }
local function alzada(dx)
	local W = WH / 2
	local x = dx / W
	for k = 2, #ALZA do
		local a, b = ALZA[k - 1], ALZA[k]
		if x <= b[1] then
			local q = (x - a[1]) / (b[1] - a[1])
			return W * (a[2] + (b[2] - a[2]) * (k == 2 and q or suave(q)))
		end
	end
	return 0
end
local function otra(h, capa) -- las imágenes de la hoja inclinada se arman a medida que hacen falta
	h.sueltas = h.sueltas or {}
	local L_ = h.sueltas[capa] or { n = 0 }
	h.sueltas[capa] = L_
	L_.n = L_.n + 1
	local t = L_[L_.n]
	if not t then
		t = (capa == "piso" and h or h.arriba):CreateTexture(nil, capa == "vuelta" and "ARTWORK" or "BACKGROUND", nil, capa == "piso" and -8 or 0)
		t:SetTexture(capa == "sombra" and "Interface\\Buttons\\WHITE8X8" or PAPEL)
		L_[L_.n] = t
	end
	return t
end
local function guardarSueltas(h)
	for _, L_ in pairs(h.sueltas or {}) do
		for _, t in ipairs(L_) do t:Hide() end
		L_.n = 0
	end
end
-- Un cuadro con cada punta donde haga falta. A y B: la punta de arriba y la de abajo de un lado; C y D, las del otro. { x, y, de qué lugar del papel sale (x, y) }
local function cuadro(t, s, A_, B, C, D, ca, cb)
	local W = WH / 2
	local function x(p) return W + s * p[1] end
	if x(A_) + x(B) > x(C) + x(D) then A_, B, C, D, ca, cb = C, D, A_, B, cb, ca end
	local x0, x1 = math.min(x(A_), x(B), x(C), x(D)), math.max(x(A_), x(B), x(C), x(D))
	local y0, y1 = math.min(A_[2], B[2], C[2], D[2]), math.max(A_[2], B[2], C[2], D[2])
	x1, y1 = math.max(x1, x0 + 0.5), math.max(y1, y0 + 0.5)
	t:ClearAllPoints()
	t:SetPoint("TOPLEFT", hoja, "TOPLEFT", x0, -y0)
	t:SetSize(x1 - x0, y1 - y0)
	if A_[3] and B[3] and C[3] and D[3] then
		local function uv(p) return p[3] / W * PU, PA + (PV - PA) * p[4] / HH end
		local a, b = uv(A_)
		local c, d = uv(B)
		local e, f = uv(C)
		local g, i = uv(D)
		t:SetTexCoord(a, b, c, d, e, f, g, i)
	end
	t:SetGradient("HORIZONTAL", ca, cb)
	t:SetVertexOffset(1, x(A_) - x0, y0 - A_[2])
	t:SetVertexOffset(2, x(B) - x0, y1 - B[2])
	t:SetVertexOffset(3, x(C) - x1, y0 - C[2])
	t:SetVertexOffset(4, x(D) - x1, y1 - D[2])
	t:Show()
end
-- Dibuja la hoja con la punta corrida dx y levantada "alza". Devuelve dónde corta el pliegue el borde de abajo y el de arriba, y desde dónde se puede ver lo escrito en la que llega
local function dibujarInclinada(h, dx, alza, atras)
	local W, H, s = WH / 2, HH, atras and -1 or 1
	guardarSueltas(h)
	local largo = math.sqrt(dx * dx + alza * alza)
	local cos, sen = dx / largo, alza / largo
	local tan = sen / cos
	local xb = W - dx / 2 - alza / 2 * tan -- el pliegue, abajo
	local xt = xb + H * tan -- y arriba; puede caer afuera de la hoja
	local lejos = largo / 2 -- de la punta al pliegue
	local derecha = (1 - math.min(1, alza / (0.075 * W))) -- cuánto se enderezó ya
	local quieta = math.max(0, 1 - xb / W) ^ 3
	-- la línea paralela al pliegue a c de distancia, adentro de la hoja: su punta de arriba y la de abajo
	local function corte(c)
		local x = xb + c / cos
		local arriba = x + H * tan
		return arriba <= W and { arriba, 0 } or { W, math.min(H, H - (W - x) / tan) }, { math.min(W, x), H }
	end
	-- y dónde caen del otro lado del pliegue
	local function reflejo(p, c, arriba)
		local sube, baja = levanta(xb + c, math.max(0, xb))
		return { p[1] - 2 * c * cos, p[2] - 2 * c * sen - derecha * (arriba and sube - baja or -sube - baja), p[1], p[2] }
	end
	-- lo que ya se destapó: papel limpio, encima de lo escrito en la página que se va
	local function gris(l) return CreateColor(l, l, l, 1) end
	local function papel(p) return { p[1], p[2], p[1], p[2] } end
	local hasta = math.min(W, math.max(xt, xb))
	local A_, B = corte(0)
	if xt > W then cuadro(otra(h, "piso"), s, papel(A_), papel(B), papel({ W, A_[2] }), papel({ W, H }), gris(1), gris(1))
	else cuadro(otra(h, "piso"), s, papel(A_), papel(B), papel({ xt + 0.5, 0 }), papel({ xt + 0.5, H }), gris(penumbra(math.max(0, xb))), gris(penumbra(hasta))) end
	-- la sombra de la hoja sobre la que llega
	local hondo, alto = math.min(lejos, 24 + 0.5 * lejos), math.min(1, lejos / 60)
	local antes, oscuro = 0, 0.5 * alto
	for k = 1, 5 do
		local c = hondo * (k / 5) ^ 1.5
		local a, b = corte(antes)
		local x, y = corte(c)
		local o = 0.5 * alto * (1 - (k / 5) ^ 1.5) ^ 2
		cuadro(otra(h, "sombra"), s, a, b, x, y, negro(oscuro), negro(o))
		antes, oscuro = c, o
	end
	-- la hoja dada vuelta, en tiras paralelas al pliegue
	local C = {}
	for _, p in ipairs(PLIEGUE) do if p[1] < lejos - 0.5 then C[#C + 1] = p[1] end end
	local codo = (W - xt) * cos -- la otra punta de la hoja, la de arriba
	if codo > 0.5 and codo < lejos - 0.5 then C[#C + 1] = codo end
	table.sort(C)
	C[#C + 1] = lejos
	local function luz(c) return (1 - (1 - penumbra(xb + c)) * quieta) * (1 - (1 - luzPliegue(c)) * (1 - quieta)) end
	-- la sombra que hace alrededor, en los dos bordes sueltos
	local function borde(p, q, nx, ny)
		local g = 5 + 13 * alto
		cuadro(otra(h, "sombra"), s, p, q, { p[1] + nx * g, p[2] + ny * g }, { q[1] + nx * g, q[2] + ny * g }, negro(0.4 * alto), negro(0))
	end
	local punta = { W - dx, H - alza }
	local arriba0, abajo0 = corte(0)
	local lado
	if codo > 0.5 then
		local a = corte(codo)
		lado = reflejo(a, codo, true)
	else lado = arriba0 end
	-- el borde que era el de abajo, y el que era el de afuera
	local function normal(p, q) -- hacia el lado de afuera de la hoja dada vuelta
		local vx, vy = q[1] - p[1], q[2] - p[2]
		local l = math.max(0.01, math.sqrt(vx * vx + vy * vy))
		return -vy / l, vx / l
	end
	local nx, ny = normal(abajo0, punta)
	borde(abajo0, punta, -nx, -ny)
	nx, ny = normal(punta, lado)
	borde(lado, punta, -nx, -ny)
	for k = 1, #C - 1 do
		local a, b = corte(C[k])
		local x, y = corte(C[k + 1])
		local la, lb = luz(C[k]), luz(C[k + 1])
		cuadro(otra(h, "vuelta"), s, reflejo(a, C[k], true), reflejo(b, C[k]), reflejo(x, C[k + 1], true), reflejo(y, C[k + 1]), gris(la), gris(lb))
	end
	-- lo escrito en la que llega se ve desde donde la hoja dada vuelta alcanza a tapar lo que sobra
	local doble = 2 * cos * cos
	return xb, xt, math.max(xb, (doble * xt - W) / (doble - 1))
end
local function recortar(p, a, b)
	local r = p.recorte
	r:ClearAllPoints()
	r:SetPoint("TOPLEFT", hoja, "TOPLEFT", a, 0)
	r:SetPoint("BOTTOMRIGHT", hoja, "BOTTOMLEFT", math.max(a + 1, b), 0)
	r:SetShown(b - a > 1)
end
local function correr(p, x) p:SetPoint("TOPLEFT", hoja, "TOPLEFT", x, 0) end
-- Sube (o baja) un marco con todo lo que tiene adentro, sin cambiar el orden entre ellos.
local function subir(o, cuanto)
	local T, n = { o }, 1
	local nivel = { o:GetFrameLevel() }
	local k = 1
	while T[k] do
		for _, h in ipairs({ T[k]:GetChildren() }) do
			n = n + 1
			T[n], nivel[n] = h, h:GetFrameLevel()
		end
		k = k + 1
	end
	for i = 1, n do T[i]:SetFrameLevel(math.max(0, nivel[i] + cuanto)) end
end
-- Antes de levantar una página se anota el orden de todo lo que tiene; al apoyarla se vuelve a ese orden, aunque el juego lo haya cambiado en el medio
-- (pasa al tocar el libro mientras la hoja gira). Sin esto, lo escrito en una mitad podía quedar encima de lo de la otra.
local function recorrer(o, hace)
	hace(o)
	for _, h in ipairs({ o:GetChildren() }) do recorrer(h, hace) end
end
local function anotarOrden(p)
	local b, T = hoja:GetFrameLevel(), {}
	for _, q in ipairs({ p, p.der }) do recorrer(q.recorte, function(f) T[f] = f:GetFrameLevel() - b end) end
	p.alturas = T
end
local function volverAlOrden(p)
	local b, T = hoja:GetFrameLevel(), p.alturas
	p.alturas = nil
	if not T then return end
	for _, q in ipairs({ p, p.der }) do recorrer(q.recorte, function(f)
		if T[f] and f:GetFrameLevel() ~= b + T[f] then f:SetFrameLevel(math.max(0, b + T[f])) end
	end) end
end
local PISO = 150 -- cada hoja que gira ocupa su piso, con lo escrito encima del papel
-- ---- las lengüetas: cuando una pestaña tiene dos hojas, una lengüeta de cuero cosida a la hoja que las separa. De un lado dice adónde lleva y del otro, adónde vuelve.
-- Mide 73 x 80: 29 salen del papel y 44 quedan sobre la página. Lo que sale del papel no entra en el recorte de la página, así que cada una tiene el suyo.
local AFUERA, ADENTRO, CUERO, ALTA = 29, 44, 80, 67 -- ALTA: del borde de arriba de la hoja a la lengüeta
-- la página donde está cosida, lo que dice, de qué lado, el dibujo, adónde lleva y qué hay ahí
local LENGUETAS = {
	{ "Mi personaje", "Bolsas", 1, "Bolsas-der", "Bolsas y banco", "Qué hacer con cada cosa de tus bolsas y tu banco." },
	{ "Bolsas y banco", "Equipo", -1, "Equipo-izq", "Mi personaje", "Lo que llevás puesto y cómo mejorarlo." },
	{ "Inicio", "Próximo", 1, "Proximo-der", "Lo que viene", "Qué se habilita en tus próximos niveles, cuánto cuesta y dónde ir.", "Próximo" },
	{ "Lo que viene", "Inicio", -1, "Inicio-izq", "Inicio", "Qué te conviene hacer hoy." },
	{ "Hacer oro", "Diario", 1, "Diario-der", "Diario", "Cuánto oro entró y salió, y en qué." },
	{ "Oro abierto", "Diario", 1, "Diario-der", "Diario", "Cuánto oro entró y salió, y en qué." },
	{ "Diario", "Hacer oro", -1, "Hoy-izq", "Hacer oro", "Qué te conviene vender y fabricar hoy." },
	{ "Mazmorras", "Bandas", 1, "Bandas-der", "Bandas", "Grupos grandes, en el nivel 60." },
	{ "Bandas", "Mazmorras", -1, "Mazmorras-izq", "Mazmorras", "Grupos de cinco, desde el nivel 13." },
}
local function hacerLenguetas()
	for k, q in ipairs(LENGUETAS) do
		local t = CreateFrame("Frame", nil, libro)
		t:SetClipsChildren(true)
		t:Hide()
		t.pagina, t.lado = q[1], q[3]
		local b = CreateFrame("Button", nil, t)
		b:SetSize(AFUERA + ADENTRO, CUERO)
		t.b = b
		-- el cuero se mueve; el lugar donde se toca queda quieto, para que no se escape del mouse
		local v = CreateFrame("Frame", nil, b)
		v:SetSize(AFUERA + ADENTRO, CUERO)
		local function cuero(capa) return poner(imagen(v, Z.ARTE .. "Lengueta-" .. q[4] .. ".tga", capa), -9, -9, 98, 98) end
		local debajo, luz = cuero("BACKGROUND"), nil
		b.f = cuero("BORDER")
		luz = cuero("ARTWORK")
		debajo:SetVertexColor(0, 0, 0)
		luz:SetBlendMode("ADD")
		b.t = sombra(Z.en(v, (AFUERA + ADENTRO) / 2 - 30 + 2 * q[3], 54, 11, "FFDE80", "CENTER", 60)) -- lo que queda libre adentro de la costura
		b.t:SetText(q[2])
		-- alza: 1 levantada, 0 en su lugar, -1 hundida
		local function mover(alza)
			b.alza = alza
			local arriba, e = math.max(0, alza), 1 + 0.035 * alza
			v:SetScale(e)
			v:ClearAllPoints()
			v:SetPoint("CENTER", b, "CENTER", q[3] * 2.3 * alza / e, 3.8 * alza / e)
			debajo:SetAlpha(0.55 * arriba)
			debajo:SetPoint("TOPLEFT", -9 + q[3] * 1.5 * arriba, 9 - 6 * arriba)
			luz:SetAlpha(0.25 * arriba)
			local c = 1 + 0.22 * math.min(0, alza)
			b.f:SetVertexColor(c, c, c)
		end
		function b:Alzar(meta, dura)
			local desde = self.alza
			if desde == meta then return end
			A.Ir(self, dura, function(t) mover(desde + (meta - desde) * t) end, A.suave)
		end
		mover(0)
		b:SetScript("OnEnter", function(self)
			self:Alzar(1, 0.2)
			-- el cartel, para afuera del libro; si ahí no entra en la pantalla, para adentro
			GameTooltip:SetOwner(self, "ANCHOR_NONE")
			G.CT(q[7] or q[5])
			G.CL(q[6], 1, 1, 1, true)
			GameTooltip:Show()
			local e, ancho = self:GetEffectiveScale(), (GameTooltip:GetWidth() + 6) * GameTooltip:GetEffectiveScale()
			local cabe
			if q[3] > 0 then cabe = self:GetRight() * e + ancho <= UIParent:GetRight() * UIParent:GetEffectiveScale() else cabe = self:GetLeft() * e >= ancho end
			local der = (q[3] > 0) == cabe
			GameTooltip:ClearAllPoints()
			GameTooltip:SetPoint(der and "TOPLEFT" or "TOPRIGHT", self, der and "TOPRIGHT" or "TOPLEFT", der and 6 or -6, 0)
		end)
		b:SetScript("OnLeave", function(self)
			self:Alzar(0, 0.16)
			GameTooltip:Hide()
			if not pase then acomodarPuntas() end -- al salir por acá, el borde de la hoja no se entera
		end)
		b:SetScript("OnMouseDown", function(self) self:Alzar(-0.9, 0.13) end)
		b:SetScript("OnMouseUp", function(self) self:Alzar(self:IsMouseOver() and 1 or 0, 0.16) end)
		b:SetScript("OnHide", function()
			A.Cortar(b)
			mover(0)
		end)
		b:SetScript("OnClick", function(self)
			self:Alzar(0, 0.3) -- se afloja mientras gira
			L.Ir(q[5])
		end)
		lenguetas[k] = t
	end
	L.lenguetas = lenguetas
end
-- La muestra entre a y b (distancias al lomo, de su lado), corrida "corre" hacia el otro lado.
local function ponerLengueta(t, a, b, corre, piso, alfa)
	local W, s = WH / 2, t.lado
	b = math.min(b, W + AFUERA + 12)
	local si = b - a > 0.5 and alfa > 0.01
	t:SetShown(si)
	if not si then return end
	t:ClearAllPoints()
	t:SetPoint("TOPLEFT", hoja, "TOPLEFT", s > 0 and W + a or W - b, 12 - ALTA)
	t:SetSize(b - a, CUERO + 24)
	t:SetAlpha(alfa)
	t:SetFrameLevel(hoja:GetFrameLevel() + piso)
	t.b:SetFrameLevel(hoja:GetFrameLevel() + piso + 1)
	t.b:ClearAllPoints()
	t.b:SetPoint("TOPLEFT", hoja, "TOPLEFT", (s > 0 and WH - ADENTRO or -AFUERA) - s * corre, -ALTA)
end
-- ---- el canto de las hojas: al avanzar quedan más a la izquierda y menos a la derecha. k: de 0, la primera hoja, a 1, la última.
local FINO, GRUESO, BAJOS = 2.3, 10, 9 -- BAJOS: cuánto sobresalen las hojas por abajo (tapa.py)
local canto
local function hacerCanto()
	local f = CreateFrame("Frame", nil, libro)
	f:SetFrameLevel(libro:GetFrameLevel() + 9) -- sobre la tapa, debajo del papel
	f:SetPoint("TOPLEFT", hoja)
	f:SetSize(WH, HH + BAJOS)
	canto = { f = f }
	for lado = 1, 2 do
		local t, s = imagen(f, Z.ARTE .. "Canto.tga", "ARTWORK"), imagen(f, Z.ARTE .. "CantoSombra.tga", "BORDER", lado == 1 and 1 or 0, lado == 1 and 0 or 1, 0, 1) -- se apaga también en las puntas
		if lado == 1 then
			t:SetPoint("TOPRIGHT", f, "TOPLEFT")
			s:SetPoint("TOPRIGHT", t, "TOPLEFT")
		else
			t:SetPoint("TOPLEFT", f, "TOPRIGHT")
			s:SetPoint("TOPLEFT", t, "TOPRIGHT")
		end
		s:SetSize(4, HH + BAJOS)
		canto[lado] = t
	end
end
-- k: cuánto del libro hay a la izquierda, de 0 a 1. d: lo mismo contado desde la derecha; en pleno pase no coinciden, porque hay hojas en el aire
local function ponerCanto(k, d)
	d = d or k
	if canto.k == k and canto.d == d then return end
	canto.k, canto.d = k, d
	for lado, t in ipairs(canto) do
		local g = FINO + (GRUESO - FINO) * (lado == 1 and k or 1 - d)
		local u = 1 - g / GRUESO -- la hoja de afuera es siempre la misma; las que se suman salen de abajo del papel
		t:SetSize(g, HH + BAJOS)
		if lado == 1 then t:SetTexCoord(1, u, 0, 1) else t:SetTexCoord(u, 1, 0, 1) end
	end
end
local function cuantoVa(n) return guarda.puesta and 0 or (LUGAR[n] - 1) / math.max(1, #L.ORDEN - 1) end

-- El lado que da la hoja adelgaza cuando se levanta; el que la recibe engorda cuando se apoya. avance(k): cuánto giró la hoja k.
local function cantoEnPase(n, avance)
	local alza, apoya = 0, 0
	for k = 1, n do
		local q = avance(k)
		alza = alza + math.min(1, q / 0.2) / n
		apoya = apoya + math.max(0, (q - 0.8) / 0.2) / n
	end
	local a, b = pase.desde, pase.hasta - pase.desde
	if pase.atras then ponerCanto(a + b * alza, a + b * apoya) else ponerCanto(a + b * apoya, a + b * alza) end
end

local QUIETO = 70 -- encima de la página y de sus bordes, debajo de cualquier hoja que gire
local function verLenguetas()
	if pase then return end -- mientras gira una hoja las mueve ella
	for _, t in ipairs(lenguetas) do
		if t.pagina == actual and not guarda.puesta then ponerLengueta(t, 0, 1e4, 0, QUIETO, 1) else t:Hide() end
	end
end
-- En pleno pase. primero y ultimo: a cuánto del lomo está el pliegue de la primera hoja y el de la última, a la altura de la lengüeta.
-- alEntrar y dorso: cuánto se ve ya de la página que se destapa y de la que viene en el dorso.
local function moverLenguetas(primero, ultimo, borde, alEntrar, dorso)
	local W, n = WH / 2, #pase.hojas
	local gira = pase.atras and -1 or 1 -- de qué lado se levanta la hoja
	-- el cuero sale del papel: el pliegue lo alcanza un poco antes que a la hoja
	local function pliegue(f) return f + AFUERA * math.max(0, math.min(1, 1 - (W - f) / 60)) end
	local f, u = pliegue(math.min(W, primero)), pliegue(math.min(W, ultimo))
	for _, t in ipairs(lenguetas) do
		local p = paginas[t.pagina]
		if p and p == pase.sale then
			if t.lado == gira then ponerLengueta(t, 0, f, 0, QUIETO, 1)
			else ponerLengueta(t, 0, 1e4, 0, QUIETO, math.min(1, borde / 25)) end -- la va tapando la hoja que se apoya
		elseif p and p == pase.entra then
			if t.lado == gira then ponerLengueta(t, u, 1e4, 0, pase.punta and 90 + PISO * 2 or QUIETO, alEntrar)
			else ponerLengueta(t, -u, 1e4, 2 * u, 90 + PISO * (n + 1), dorso) end
		else t:Hide() end
	end
end
local function terminarPase()
	if not pase then return end
	local x = pase
	pase = nil
	ponerCanto(x.hasta)
	for _, h in ipairs(x.hojas) do guardarSueltas(h) end
	if L.AlPasarHoja then pcall(L.AlPasarHoja, false) end -- si el modelo falla, la hoja pasa igual
	capaPase:Hide()
	mostrar(x.sale, false)
	for k, p in ipairs(x.paginas) do
		if p then
			local v = x.atras and p.der or p
			correr(v, 0)
			p.recorte:SetAlpha(1)
			p.der.recorte:SetAlpha(1)
			subir(v.recorte, -(100 + PISO * k))
			if x.punta then subir((x.atras and p or p.der).recorte, -(100 + PISO * k)) end
			recortar(p, 0, WH)
			recortar(p.der, 0, WH)
			volverAlOrden(p)
			mostrar(p, p == x.entra)
		end
	end
	verLenguetas()
	acomodarPuntas()
end
L.TerminarPase = terminarPase
local function cuadroPase(_, dt)
	if not pase then return capaPase:Hide() end
	pase.t = pase.t + math.min(dt, 0.05)
	local W, s, atras, n = WH / 2, pase.sale, pase.atras, #pase.hojas
	local F = {}
	if pase.punta then
		-- tomada de la esquina: una sola hoja
		local q = math.min(1, pase.t / DURA_PUNTA)
		local dx = pase.punta + (2 * W - pase.punta) * (0.3 * q + 0.7 * suave(q))
		local alza = math.min(alzada(dx), dx)
		cantoEnPase(1, function() return dx / (2 * W) end)
		local h, p = pase.hojas[1], pase.paginas[1]
		local viene, trae = atras and p or p.der, atras and p.der or p -- la que se destapa, y la que viene en el dorso
		if alza > 0.5 then
			local bien, xb, xt, ve = pcall(dibujarInclinada, h, dx, alza, atras)
			if not bien then G.falla = G.falla or tostring(xb) return terminarPase() end -- antes que trabarse, la página llega sin animación
			h:Show()
			for _, T in ipairs({ h.papel, h.antes, h.despues, h.curva }) do for _, t in ipairs(T) do t:Hide() end end
			local tope = math.min(W, math.max(0, xt))
			if atras then recortar(s.der, W, WH) recortar(s, W - tope, W) else recortar(s, 0, W) recortar(s.der, W, W + tope) end
			local si = math.max(0, math.min(1, (W - ve) / (0.25 * W)))
			viene.recorte:SetAlpha(si)
			if atras then recortar(viene, 0, W - ve) else recortar(viene, W + ve, WH) end
			recortar(trae, 0, 0)
			pase.recta = nil
			for _, m in ipairs(enPase) do m(W - dx / 2, W - dx / 2, atras, W) end
			local f = xt + (xb - xt) * ALTA / HH
			moverLenguetas(f, f, W - dx / 2, si, 0)
			return
		end
		pase.recta = (pase.recta or 0) + dt
		guardarSueltas(h)
		viene.recorte:SetAlpha(1)
		trae.recorte:SetAlpha(math.min(1, pase.recta / 0.12)) -- lo escrito en el dorso aparece cuando la hoja ya está derecha
		F[1] = W - dx / 2
	else for k = 1, n do
		local q = math.max(0, math.min(1, (pase.t - (k - 1) * ENTRE) / DURA))
		F[k] = W * (1 - 0.25 * q - 0.75 * suave(q))
	end end
	if not pase.punta then cantoEnPase(n, function(k) return 1 - F[k] / W end) end
	for _, m in ipairs(enPase) do m(F[1], F[n], atras, W) end
	moverLenguetas(F[1], F[n], F[1], 1, pase.recta and math.min(1, pase.recta / 0.12) or 1)
	F[n + 1] = W
	-- la página que se va: su mitad que gira se ve hasta el primer pliegue; la otra la va tapando la hoja
	if atras then
		recortar(s.der, W, WH)
		recortar(s, W - F[1], W)
	else
		recortar(s, 0, W)
		recortar(s.der, W, W + F[1])
	end
	for k, h in ipairs(pase.hojas) do
		local f, p = F[k], pase.paginas[k]
		h:SetShown(f < W - 1)
		if f < W - 1 then dibujarHoja(h, f, atras) end
		-- junto al pliegue, la curva también oscurece lo escrito
		local c, ancho, s = 0.6 * (1 - (1 - f / W) ^ 3), math.min(64, W - f), atras and -1 or 1
		sombrear(h.curva, W + s * f, W + s * (f - ancho), c, function(x)
			local a, b = levanta(2 * f - s * (x - W), f)
			return a - b, -a - b
		end)
		if p and atras then
			recortar(p, W - F[k + 1], W - f)
			recortar(p.der, W - f, WH - 2 * f)
			correr(p.der, -2 * f)
		elseif p then
			recortar(p.der, W + f, W + F[k + 1])
			recortar(p, 2 * f, W + f)
			correr(p, 2 * f)
		end
	end
	if pase.t >= (pase.punta and DURA_PUNTA or DURA + (n - 1) * ENTRE) then terminarPase() end
end
-- ---- la tinta: cuando algo cambia sin pasar la hoja, lo nuevo aparece de arriba abajo. No se toca lo escrito: encima va el papel limpio, que se va
-- aclarando de a una franja, y solo donde algo cambió. No atrapa el mouse, así que todo se puede tocar desde el primer instante.
local FRANJAS, SECA, SIGUE = 10, 0.16, 0.022
local tinta
local CORTES = { 28, 52, 100 } -- más cerca del lomo no hay nada escrito
-- qué se ve en cada franja de una hoja, para saber cuáles cambian
local function leer(o, T)
	local cima, alto = hoja:GetTop(), HH / FRANJAS
	for _, t in ipairs({ o:GetRegions() }) do
		local y = t:IsShown() and t:GetTop()
		if y then
			local que
			if t:GetObjectType() == "FontString" then que = t:GetText() elseif t.GetTexture then que = t:GetTexture() end
			if que and que ~= "" then
				y = cima - y
				local a, b = math.floor(y / alto) + 1, math.floor((y + t:GetHeight() - 1) / alto) + 1
				for k = math.max(1, a), math.min(FRANJAS, math.max(a, b)) do
					local F = T[k]
					F[#F + 1] = tostring(que)
				end
			end
		end
	end
	for _, h in ipairs({ o:GetChildren() }) do if h:IsShown() and not h.quieto then leer(h, T) end end -- quieto: el mapa, que se mueve por su cuenta
	return T
end
local function firma(p)
	local R = {}
	for lado, q in ipairs({ p, p.der }) do
		local T = {}
		for k = 1, FRANJAS do T[k] = {} end
		leer(q, T)
		R[lado] = T
		for k = 1, FRANJAS do T[k] = table.concat(T[k], "\1") end
	end
	return R
end
local function hacerTinta()
	tinta = CreateFrame("Frame", nil, hoja)
	tinta:SetAllPoints()
	tinta:SetFrameLevel(hoja:GetFrameLevel() + 58) -- encima de lo escrito, debajo de las esquinas y las lengüetas
	local W, alto = WH / 2, HH / FRANJAS
	for lado = 1, 2 do
		tinta[lado] = {}
		for k = 1, FRANJAS do
			local f = CreateFrame("Frame", nil, tinta)
			f:SetAllPoints()
			for i, a in ipairs(CORTES) do
				local b = CORTES[i + 1] or W
				local x, z = lado == 1 and b or a, lado == 1 and a or b
				local t = f:CreateTexture(nil, "ARTWORK")
				t:SetTexture(PAPEL)
				t:SetPoint("TOPLEFT", lado == 1 and W - b or W + a, -(k - 1) * alto)
				t:SetSize(b - a, alto)
				t:SetTexCoord(x / W * PU, z / W * PU, PA + (PV - PA) * (k - 1) / FRANJAS, PA + (PV - PA) * k / FRANJAS)
				local la, lb = penumbra(x), penumbra(z)
				t:SetGradient("HORIZONTAL", CreateColor(la, la, la, 1), CreateColor(lb, lb, lb, 1))
			end
			f:Hide()
			tinta[lado][k] = f
		end
	end
end
local function secar() -- todo a la vista, ya
	if not tinta then return end
	A.Cortar(tinta)
	tinta:Hide()
end
local function entintar(antes, p)
	local despues, V, n = firma(p), {}, 0
	for lado = 1, 2 do
		local va = 0
		for k = 1, FRANJAS do
			if antes[lado][k] ~= despues[lado][k] then
				V[#V + 1] = { lado, k, va * SIGUE }
				va = va + 1
				n = math.max(n, va)
			end
		end
	end
	if n == 0 then return end
	if not tinta then hacerTinta() end
	for lado = 1, 2 do for k = 1, FRANJAS do tinta[lado][k]:Hide() end end
	tinta:Show()
	local dura = SECA + (n - 1) * SIGUE
	A.Ir(tinta, dura, function(t)
		for _, v in ipairs(V) do
			local q = suave((t * dura - v[3]) / SECA)
			local f = tinta[v[1]][v[2]]
			f:SetAlpha(0.75 * (1 - q))
			f:SetShown(q < 1)
		end
	end, function(t) return t end, 0, function() tinta:Hide() end)
end

-- "por" son las páginas por las que pasa en el camino: cada hoja lleva la suya, si ya está armada.
local desdeLaPunta -- se tocó la esquina: la hoja sigue desde ahí
local function pasar(sale, entra, por, atras)
	terminarPase()
	secar()
	local punta = desdeLaPunta and #por == 0 and math.max(14, PUNTA * ((puntas[atras or false] or {}).va or 0))
	bajarPuntas()
	Z.sonar("hoja")
	local hasta = cuantoVa(actual)
	if G.DB.sinAnimacion then
		ponerCanto(hasta)
		return mostrar(sale, false)
	end
	local n = #por + 1
	if L.AlPasarHoja then pcall(L.AlPasarHoja, true) end -- si el modelo falla, la hoja pasa igual
	pase = { t = 0, sale = sale, entra = entra, atras = atras, desde = canto.k or hasta, hasta = hasta, hojas = {}, paginas = {}, punta = punta or nil }
	for k = 1, math.max(n, #resguardo) do
		resguardo[k] = resguardo[k] or hacerHoja()
		local h = resguardo[k]
		h:SetShown(k <= n)
		h.arriba:SetShown(k <= n)
		if k <= n then
			h:SetFrameLevel(hoja:GetFrameLevel() + 100 + PISO * k)
			h.arriba:SetFrameLevel(hoja:GetFrameLevel() + 100 + PISO * k + PISO - 1)
			pase.hojas[k] = h
			local p = k == n and entra or paginas[por[k]] or false
			pase.paginas[k] = p
			if p then
				mostrar(p, true)
				anotarOrden(p)
				subir((atras and p.der or p).recorte, 100 + PISO * k)
				if punta then subir((atras and p or p.der).recorte, 100 + PISO * k) end -- va sobre el papel limpio que se destapa
			end
		end
	end
	capaPase:Show()
	cuadroPase(nil, 0)
end
-- ---- la guarda: la primera hoja del libro, con el nombre de su dueño. Sale una vez por sesión y queda puesta hasta que pasás la página: con un clic, con la esquina o con una pestaña.
local function hacerGuarda()
	local p = lado()
	p.der = lado()
	guarda.hoja = p
	local W = WH / 2
	local en = Z.en
	-- a la izquierda, solo una frase al medio, como en los libros viejos
	local x, ancho = Z.MARGEN, Z.HOJA
	local a = en(p, x + 40, HH / 2 - 30, 16, "7A5A30", "CENTER", ancho - 80, 3, true)
	a:SetText("Este libro mira, cuenta y aconseja.\nLa decisión es tuya.")
	-- a la derecha, el dueño
	local d = p.der
	x = Z.DERECHA
	local function adorno(y)
		local t = imagen(d, "Interface\\QuestFrame\\UI-HorizontalBreak", "ARTWORK", 0.05, 0.95, 0, 1)
		t:SetVertexColor(0.55, 0.36, 0.16)
		poner(t, x + ancho / 2 - 130, y - 8, 260, 260 / 7.2)
	end
	en(d, x, 92, 30, Z.VINO, "CENTER", ancho, nil, true):SetText("Grimorio del Aventurero")
	adorno(138)
	guarda.escudo = imagen(d, "Interface\\TargetingFrame\\UI-Classes-Circles", "ARTWORK")
	poner(guarda.escudo, x + ancho / 2 - 44, 184, 88, 88)
	guarda.escudo:SetVertexColor(1, 0.94, 0.82)
	en(d, x, 298, 14, Z.SUAVE, "CENTER", ancho, nil, true):SetText("Este libro pertenece a")
	guarda.nombre = en(d, x, 322, 28, Z.VINO, "CENTER", ancho, nil, true)
	guarda.quien = en(d, x, 362, 14, Z.TINTA, "CENTER", ancho, nil, true)
	adorno(398)
	en(d, x, 462, 12, Z.SUAVE, "CENTER", ancho, nil, true):SetText("Pasá la página para empezar.")
	for _, q in ipairs({ p, d }) do
		q:EnableMouse(true)
		q:SetScript("OnMouseDown", function() L.Ir(actual) end)
	end
end
local function sacarGuarda()
	if not guarda.puesta then return end
	guarda.puesta = nil
	mostrar(guarda.hoja, false)
	if libro:IsShown() then mostrar(pagina(actual), true) end
	verLenguetas()
end
local function ponerGuarda()
	local P = G.R and G.R.P
	if not P then return end
	if not guarda.hoja then hacerGuarda() end
	local _, clase = UnitClass("player")
	local c = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[clase]
	guarda.escudo:SetShown(c ~= nil)
	if c then guarda.escudo:SetTexCoord(c[1], c[2], c[3], c[4]) end
	guarda.nombre:SetText(P.nombre)
	guarda.quien:SetText(P.clase .. " " .. P.raza:lower() .. ", nivel " .. P.nivel)
	guarda.puesta = true
	mostrar(pagina(actual), false)
	mostrar(guarda.hoja, true)
	L.Refrescar() -- las esquinas
end
-- ---- la luz de vela: dos resplandores muy suaves sobre las hojas, que laten despacio y a destiempo. Los mueve el propio juego, sin costo.
local velas
function L.Vela()
	if not hoja then return end
	if not velas then
		velas = CreateFrame("Frame", nil, hoja)
		velas:SetAllPoints()
		velas:SetFrameLevel(hoja:GetFrameLevel() + 1)
		velas.g = {}
		for k, v in ipairs({ { -60, -90, 620, 520, 2.6, 0.10, 0.20 }, { WH - 560, -90, 620, 520, 3.7, 0.08, 0.19 } }) do
			local t = imagen(velas, Z.ARTE .. "Luz.tga", "BACKGROUND")
			t:SetBlendMode("ADD")
			t:SetPoint("TOPLEFT", v[1], -v[2])
			t:SetSize(v[3], v[4])
			t:SetAlpha(v[6])
			local g = t:CreateAnimationGroup()
			g:SetLooping("BOUNCE")
			local a = g:CreateAnimation("Alpha")
			a:SetFromAlpha(v[6])
			a:SetToAlpha(v[7])
			a:SetDuration(v[5])
			a:SetSmoothing("IN_OUT")
			velas.g[k] = g
		end
		velas:SetClipsChildren(true)
	end
	local si = A.Prendido()
	velas:SetShown(si)
	for _, g in ipairs(velas.g) do if si then g:Play() else g:Stop() end end
end

-- ---- la tapa: el marco del registro de misiones, estirado a la medida del libro
local MI, MD = "Interface\\QuestFrame\\UI-QuestLogDualPane-Left", "Interface\\QuestFrame\\UI-QUESTLOGDUALPANE-RIGHT"
local function hacerMarco()
	-- recorte de la imagen (en píxeles) puesto en un lugar del libro
	local function parte(archivo, w, x0, y0, x1, y1, x, y, ancho, alto, capa, sub)
		local t = libro:CreateTexture(nil, capa or "BORDER", nil, sub)
		t:SetTexture(archivo)
		t:SetTexCoord(x0 / w, x1 / w, y0 / 512, y1 / 512)
		return poner(t, x, y, ancho, alto)
	end
	local fondo = color(libro, "BACKGROUND", "060604")
	poner(fondo, 10, 14, ANCHO - 20, ALTO - 24)
	-- la piedra donde apoya el libro
	for fx = 12, ANCHO - 13, 256 do
		for fy = 70, ALTO - 31, 256 do
			local t, w, h = libro:CreateTexture(nil, "BACKGROUND", nil, 1), math.min(256, ANCHO - 12 - fx), math.min(256, ALTO - 30 - fy)
			t:SetTexture("Interface\\HelpFrame\\DarkSandstone-Tile")
			t:SetTexCoord(0, w / 256, 0, h / 256)
			t:SetVertexColor(0.8, 0.78, 0.74)
			poner(t, fx, fy, w, h)
		end
	end
	-- y se oscurece hacia el marco, como un hueco
	local negro, nada = CreateColor(0.024, 0.024, 0.016, 1), CreateColor(0.024, 0.024, 0.016, 0)
	for _, o in ipairs({ { 11, 68, 24, ALTO - 98, "HORIZONTAL", negro, nada }, { ANCHO - 35, 68, 24, ALTO - 98, "HORIZONTAL", nada, negro }, { 11, 68, ANCHO - 22, 22, "VERTICAL", nada, negro }, { 11, ALTO - 44, ANCHO - 22, 14, "VERTICAL", negro, nada } }) do
		local t = libro:CreateTexture(nil, "BACKGROUND", nil, 2)
		t:SetTexture("Interface\\Buttons\\WHITE8X8")
		t:SetGradient(o[5], o[6], o[7])
		poner(t, o[1], o[2], o[3], o[4])
	end
	-- la tapa de cuero, el lomo, el grosor de las hojas y la sombra del libro: media imagen y su espejo. Va por delante de las solapas, que salen de atrás.
	local tapa = CreateFrame("Frame", nil, libro)
	tapa:SetAllPoints()
	tapa:SetFrameLevel(libro:GetFrameLevel() + 8)
	for lado = 1, 2 do
		local t = tapa:CreateTexture(nil, "BACKGROUND")
		t:SetTexture(Z.ARTE .. "Tapa.tga")
		t:SetTexCoord(lado == 1 and 0 or 1, lado == 1 and 1 or 0, 0, 1)
		poner(t, lado == 1 and ANCHO / 2 or ANCHO / 2 - 580, ARRIBA - 16, 580, 592)
	end
	-- arriba
	parte(MI, 512, 0, 0, 110, 72, -8, -6, 110, 72, "ARTWORK")
	local x, k = 102, 0
	while x < ANCHO - 111 do
		local w = math.min(400, ANCHO - 111 - x)
		if k % 2 == 0 then parte(MI, 512, 110, 0, 110 + w, 72, x, -6, w, 72) else parte(MI, 512, 510, 0, 510 - w, 72, x, -6, w, 72) end
		x, k = x + w, k + 1
	end
	parte(MD, 256, 60, 0, 170, 72, ANCHO - 111, -6, 110, 72)
	parte(MI, 512, 12, 100, 8, 160, ANCHO - 4, 6, 4, 60)
	-- Los costados, las esquinas y el borde de abajo salen todos del mismo marco, y la derecha es el espejo de la izquierda: así calza cada unión.
	local function dos(x0, y0, x1, y1, y, alto, dx, capa, sub)
		parte(MI, 512, x0, y0, x1, y1, dx, y, x1 - x0, alto, capa, sub)
		parte(MI, 512, x1, y0, x0, y1, ANCHO - dx - (x1 - x0), y, x1 - x0, alto, capa, sub)
	end
	-- una tira que se repite dada vuelta, para que no se note dónde empieza cada pedazo
	local function tira(x0, y0, ancho, y1, x, hastaX, y, capa, sub)
		local n = 0
		while x < hastaX do
			local w = math.min(ancho, hastaX - x)
			if n % 2 == 0 then parte(MI, 512, x0, y0, x0 + w, y1, x, y, w, y1 - y0, capa, sub) else parte(MI, 512, x0 + ancho, y0, x0 + ancho - w, y1, x, y, w, y1 - y0, capa, sub) end
			x, n = x + w, n + 1
		end
	end
	local BAJO = ALTO - 440 -- de la imagen al libro: su borde de abajo cae en el del libro
	dos(8, 72, 40, 84, 66, 12, 0, "ARTWORK", 1)
	tira(130, 72, 170, 76, 32, ANCHO - 32, 66, "ARTWORK", 1)
	dos(8, 100, 24, 400, 78, BAJO + 406 - 78, 0)
	tira(335, 412, 170, 440, 11, ANCHO - 11, BAJO + 412, "BORDER", 0)
	tira(30, 408, 88, 413, 16, ANCHO - 16, BAJO + 408, "BORDER", 1)
	dos(8, 406, 19, 440, BAJO + 406, 34, 0, "BORDER", 2)
	dos(19, 406, 24, 414, BAJO + 406, 8, 11, "BORDER", 2)
	local i = imagen(libro, "Interface\\QuestFrame\\UI-QuestLog-BookIcon", "BORDER")
	poner(i, -1, 0, 62, 62)
end

L.BASE = 1.1 -- el tamaño normal del libro: con 1 quedaba chico para todo lo que muestra
local function agarrar() -- tomar la esquina y arrastrar agranda o achica todo el libro
	local b = CreateFrame("Button", nil, libro)
	b:SetSize(20, 20)
	b:SetPoint("BOTTOMRIGHT", -5, 5)
	b:SetFrameLevel(libro:GetFrameLevel() + 60)
	local A = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-"
	b:SetNormalTexture(A .. "Up")
	b:SetPushedTexture(A .. "Down")
	b:SetHighlightTexture(A .. "Highlight")
	-- mientras se arrastra, el tamaño se ve en porcentaje
	local function cartel(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT("Tamaño: " .. math.floor((G.DB.escala or libro:GetScale()) * 100 + 0.5) .. "%")
		G.CL("Arrastrá la esquina. Clic derecho: vuelve al tamaño normal.", 1, 1, 1, true)
		GameTooltip:Show()
	end
	b:SetScript("OnEnter", cartel)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	b:RegisterForClicks("RightButtonUp")
	b:SetScript("OnClick", function()
		L.Escala(L.BASE)
		cartel(b)
		if G.R then L.Refrescar() end
	end)
	b:SetScript("OnMouseDown", function(_, tecla)
		if tecla ~= "LeftButton" then return end
		local x0, y0 = libro:GetLeft() * libro:GetEffectiveScale(), libro:GetTop() * libro:GetEffectiveScale()
		b:SetScript("OnUpdate", function()
			local cx, cy = GetCursorPosition()
			local e = UIParent:GetEffectiveScale()
			L.Escala(math.max((cx - x0) / ANCHO, (y0 - cy) / ALTO) / e, x0 / e, y0 / e)
			cartel(b)
		end)
	end)
	b:SetScript("OnMouseUp", function() b:SetScript("OnUpdate", nil) end)
	b:SetScript("OnHide", function() b:SetScript("OnUpdate", nil) end)
end
-- El libro al lado de otra ventana, sin taparla: del lado donde entra más grande. Es por un rato: al cerrarse esa ventana vuelve a su tamaño y a su lugar.
-- Se achica solo hasta donde la letra se lee: la más chica del libro mide 11, y con menos de 0,82 píxeles por unidad ya cuesta leerla. Quien agranda la interfaz del juego quiere ver grande: nunca menos del 60%.
-- Si ni así entra, no toca nada y devuelve false: como el juego, no encima dos ventanas.
local alLado
function L.Legible()
	local _, alto = GetPhysicalScreenSize()
	return math.max(0.6, 0.82 * UIParent:GetHeight() / math.max(1, type(alto) == "number" and alto or UIParent:GetHeight()))
end
function L.AlLado(v)
	if not (libro and libro:IsShown() and v and v:GetLeft() and v:GetRight() and v:GetTop()) then return end
	local k = v:GetEffectiveScale() / UIParent:GetEffectiveScale()
	local izq, der, alto = v:GetLeft() * k, v:GetRight() * k, v:GetTop() * k
	local W, H, AIRE = UIParent:GetWidth(), UIParent:GetHeight(), 14 -- el medallón y las esquinas del libro asoman un poco
	local derecha = W - der >= izq
	local lugar = (derecha and W - der or izq) - 2 * AIRE
	local suyo = alLado and alLado[1] or G.DB.escala or libro:GetScale()
	local e = math.min(suyo, lugar / ANCHO, H / ALTO)
	if e < math.min(L.Legible(), suyo) - 0.001 then return false end
	alLado = alLado or { suyo }
	local x = derecha and der + AIRE or izq - AIRE - ANCHO * e
	local y = math.min(H, math.max(ALTO * e, alto))
	libro:SetScale(e)
	libro:ClearAllPoints()
	libro:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / e, y / e)
	return true
end
function L.Volver()
	if not alLado then return end
	local a = alLado
	alLado = nil
	if not libro then return end
	libro:SetScale(a[1])
	L.Centrar(G.DB.lugar) -- al centro, o a donde lo hayas puesto vos
end
-- cuál es su tamaño de siempre, si ahora está al lado de otra ventana
function L.Suyo() return alLado and alLado[1] end
-- ---- la ventana del personaje (la de la tecla C). El libro se pone al lado de esa y de las demás en Junto.lua
function L.EquipoAbierto() return CharacterFrame and CharacterFrame:IsShown() or false end
function L.Equipo()
	if InCombatLockdown() then return G.Decir("En combate no puedo abrir esa ventana. Usá la tecla de tu personaje.") end
	if ToggleCharacter then pcall(ToggleCharacter, "PaperDollFrame") end
end
-- escala del libro; x, y: esquina de arriba a la izquierda, que no se mueve
function L.Escala(e, x, y)
	local grande = math.min(UIParent:GetHeight() / ALTO, UIParent:GetWidth() / ANCHO)
	local menor = math.min(0.7, math.max(0.5, grande)) -- más chico que esto, la letra ya no se lee
	e = math.max(menor, math.min(1.6, math.max(menor, grande), e))
	if math.abs(e - L.BASE) < 0.015 and grande >= L.BASE then e = L.BASE end
	alLado = nil -- lo cambiaste a mano: queda así
	if libro then
		if not x and libro:GetLeft() then x, y = libro:GetLeft() * libro:GetScale(), libro:GetTop() * libro:GetScale() end
		libro:SetScale(e)
		if x then
			libro:ClearAllPoints()
			libro:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / e, y / e)
			G.DB.lugar = { "TOPLEFT", "BOTTOMLEFT", x / e, y / e }
		end
	end
	G.DB.escala = e
end
local QUE_TRAE = { ["Inicio"] = "Qué te conviene hacer hoy, y lo que viene en tus próximos niveles.", ["Hacer oro"] = "Qué vender, qué fabricar y qué ofertas hay.", ["Profesiones"] = "Cómo subirlas gastando menos.",
	["Objetos"] = "Precio, origen y usos de cualquier objeto.", ["Mi personaje"] = "Tu equipo, y qué hacer con lo que tenés en las bolsas y el banco.", ["Mazmorras"] = "Mazmorras y bandas: jefes, botín, mapas y misiones.", ["Guía"] = "Guía, consejos y datos del libro.", ["Opciones"] = "Idioma, tamaño, sonidos y ayudas." }
-- Las secciones de Ayuda, arriba a la derecha de cada una: el mismo índice de tinta del resto del libro
local AYUDA = { { "Guía", "Cada función del libro, paso a paso." }, { "Consejos", "Ocho ideas para decidir mejor." }, { "Sobre el libro", "Novedades, de dónde salen los datos y avisos." } }
local CUALES = { "Guía", "Aprendé", "Info" }
function L.Partes(p, propia)
	p.indice = Z.indice(p, Z.MARGEN + Z.HOJA - 320, 10, 320, 28, AYUDA, function(k) if CUALES[k] ~= propia then L.Ir(CUALES[k]) end end)
	for k, n in ipairs(CUALES) do if n == propia then p.indice:Poner(k) end end
end

-- "Mi personaje" y "Mazmorras" se abren en la hoja que miraste la última vez
local function ultimaDe(n)
	if n ~= "Mi personaje" and n ~= "Mazmorras" then return n end
	if capitulo() == n and actual ~= "Mis marcas" and L.Abierto() then return actual end
	if n == "Mazmorras" then return L.HojaDeMazmorras() end
	return G.PJ and G.PJ.bolsas and "Bolsas y banco" or n
end

local function hacerTapa(k, n, x, ancho)
	local b = CreateFrame("Button", nil, libro)
	b:SetPoint("TOPLEFT", x, -(ARRIBA - 42))
	b:SetSize(ancho, 34)
	-- las solapas de la ventana del personaje, dadas vuelta porque acá van arriba: la abierta trae su luz dorada
	local SOLAPA = "Interface\\PaperDollInfoFrame\\UI-Character-"
	local quieta, abierta = CreateFrame("Frame", nil, b), CreateFrame("Frame", nil, b)
	quieta:SetPoint("TOPLEFT", 0, -5)
	quieta:SetPoint("BOTTOMRIGHT", 0, -9)
	abierta:SetPoint("TOPLEFT", -3, 0)
	abierta:SetPoint("BOTTOMRIGHT", 3, -9)
	Z.tresTramos(quieta, SOLAPA .. "InActiveTab", "BORDER", 7 / 128, 120 / 128, 29 / 32, 0, 0.1, 13)
	Z.tresTramos(abierta, SOLAPA .. "ActiveTab", "BORDER", 9 / 128, 119 / 128, 36 / 64, 5 / 64, 0.1, 13)
	-- al apuntar, la misma luz azul que usa el juego
	local luz = b:CreateTexture(nil, "OVERLAY")
	luz:SetTexture(SOLAPA .. "Tab-RealHighlight")
	luz:SetTexCoord(13 / 128, 116 / 128, 25 / 32, 5 / 32)
	luz:SetPoint("TOPLEFT", 3, -8)
	luz:SetPoint("BOTTOMRIGHT", -3, 4)
	luz:SetBlendMode("ADD")
	luz:Hide()
	local arriba = CreateFrame("Frame", nil, b)
	arriba:SetAllPoints()
	arriba:SetFrameLevel(b:GetFrameLevel() + 3)
	luz:SetParent(arriba)
	b.t = sombra(texto(arriba, 13, Z.ORO, "CENTER", ancho - 14))
	b.t:SetText(n)
	local si, encima, abajo
	local function dibujar()
		abierta:SetShown(si)
		quieta:SetShown(not si)
		luz:SetShown(encima and not si)
		b.t:SetTextColor(Z.hex((si or encima) and "FFFFFF" or Z.ORO))
		if not A.Moviendo(b) then b.t:SetPoint("CENTER", abajo and not si and 1 or 0, si and 0 or abajo and -5 or -4) end
	end
	-- al elegirla sube a su lugar y se le enciende el dorado; la que dejás se apaga
	function b:Elegir(v)
		if v == si then return end
		local antes = si
		si = v
		dibujar()
		if antes == nil then return end
		quieta:Show()
		abierta:Show()
		A.Ir(b, v and 0.18 or 0.14, function(t)
			local q = v and t or 1 - t
			abierta:SetAlpha(q)
			b.t:SetPoint("CENTER", 0, -4 + 4 * q)
		end, nil, 0, function()
			abierta:SetAlpha(1)
			dibujar()
		end)
	end
	b:SetScript("OnEnter", function(self)
		encima = true
		dibujar()
		if si then return end
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		G.CT(QUE_TRAE[n], 1, 1, 1)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function()
		encima, abajo = nil, nil
		dibujar()
		GameTooltip:Hide()
	end)
	b:SetScript("OnMouseDown", function() abajo = true dibujar() end)
	b:SetScript("OnMouseUp", function() abajo = nil dibujar() end)
	b:SetScript("OnClick", function() L.Ir(ultimaDe(n)) end)
	tapas[n] = b
	return b
end

-- "Ayuda" y "Opciones": no son capítulos del libro, así que van como dos botones chicos, con su ícono, al lado de las pestañas
local function hacerChica(n, rotulo, icono, x, ancho)
	local b = CreateFrame("Button", nil, libro)
	b:SetPoint("TOPLEFT", x, -(ARRIBA - 37))
	b:SetSize(ancho, 28)
	b.i = Z.icono(b, 22, 2, 3)
	b.i:SetTexture("Interface\\Icons\\" .. icono)
	b.t = sombra(texto(b, 13, Z.ORO, "LEFT", ancho - 34))
	b.t:SetPoint("LEFT", 31, 0)
	b.t:SetText(rotulo)
	local luz = b:CreateTexture(nil, "HIGHLIGHT")
	luz:SetTexture(Z.ARTE .. "Mancha.tga") -- un resplandor sin bordes, detrás de la palabra
	luz:SetBlendMode("ADD")
	luz:SetVertexColor(0.5, 0.4, 0.04)
	local largo = b.t:GetStringWidth()
	luz:SetSize(largo + 44, 34)
	luz:SetPoint("CENTER", b.t, "LEFT", largo / 2, 0)
	local si, encima
	local function dibujar() b.t:SetTextColor(Z.hex((si or encima) and "FFFFFF" or Z.ORO)) end
	function b:Elegir(v)
		si = v
		if v then self:LockHighlight() else self:UnlockHighlight() end
		dibujar()
	end
	b:SetScript("OnEnter", function(self)
		encima = true
		dibujar()
		if si then return end
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		G.CT(QUE_TRAE[n], 1, 1, 1)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function()
		encima = nil
		dibujar()
		GameTooltip:Hide()
	end)
	b:SetScript("OnMouseDown", function() b.t:SetPoint("LEFT", 32, -1) end)
	b:SetScript("OnMouseUp", function() b.t:SetPoint("LEFT", 31, 0) end)
	b:SetScript("OnClick", function() L.Ir(n) end)
	tapas[n] = b
	return b
end

local function hacerLibro()
	libro = CreateFrame("Frame", "GrimorioDeOroLibro", UIParent)
	libro:SetSize(ANCHO, ALTO)
	libro:SetFrameStrata("HIGH")
	libro:SetToplevel(true)
	libro:SetClampedToScreen(true)
	libro:EnableMouse(true)
	libro:SetMovable(true)
	libro:RegisterForDrag("LeftButton")
	libro:SetScript("OnDragStart", libro.StartMoving)
	libro:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		if alLado then return end -- al lado de otra ventana es solo por ahora
		local a, _, b, x, y = self:GetPoint()
		G.DB.lugar = { a, b, x, y }
	end)
	libro:Hide()
	table.insert(UISpecialFrames, "GrimorioDeOroLibro") -- Escape lo cierra
	-- la primera vez, en pantallas chicas arranca achicado
	local entra = math.min(UIParent:GetHeight() / ALTO, UIParent:GetWidth() / ANCHO)
	-- con la interfaz muy chica para esa pantalla, arranca un poco más grande para que se lea
	local _, alto = GetPhysicalScreenSize()
	local nace = math.max(L.BASE, UIParent:GetHeight() / math.max(1, type(alto) == "number" and alto or UIParent:GetHeight()))
	libro:SetScale(math.min(G.DB.escala or math.min(nace, entra * 0.95), entra))
	hacerMarco()

	local t = sombra(texto(libro, 15, Z.ORO, "CENTER", 420, true))
	t:SetPoint("TOP", 0, -10)
	t:SetText("Grimorio del Aventurero")
	libro.quien = sombra(texto(libro, 13, "F1D9A0", "LEFT", 560))
	libro.quien:SetPoint("TOPLEFT", 74, -44)
	libro.oro = sombra(texto(libro, 13, "FFFFFF", "RIGHT", 300))
	libro.oro:SetPoint("TOPRIGHT", -26, -44)
	local x = Z.botonImagen(libro, ANCHO - 32, 2, 32, "Interface\\Buttons\\UI-Panel-MinimizeButton", function() libro:Hide() end, "Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
	Z.ayuda(x, "Cerrar", "También con Escape.")

	-- en la piedra de abajo, como en el registro de misiones: qué tan al día está todo, y el botón de cerrar
	-- cada dato se toca por su cuenta y muestra cómo ponerlo al día
	libro.estado = {}
	for k = 1, 5 do
		local b = CreateFrame("Button", nil, libro)
		b:SetHeight(21)
		b.t = sombra(texto(b, 12, "C8B080", "LEFT"))
		b.t:SetPoint("LEFT", 7, 0)
		b.filo = {}
		for j, q in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
			local i = imagen(b, "Interface\\Buttons\\WHITE8X8", "HIGHLIGHT")
			i:SetVertexColor(Z.hex("C79A3E"))
			i:SetPoint(q[1])
			i:SetPoint(q[2])
			if j < 3 then i:SetHeight(1) else i:SetWidth(1) end
		end
		Z.luz(b, true, 0.5)
		b:SetScript("OnClick", function(self)
			Z.sonar("boton")
			GameTooltip:Hide()
			self.e.hacer()
		end)
		b:SetScript("OnEnter", function(self)
			local e = self.e
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			G.CT(e.n)
			G.CL(e.t, e.ok and 0.4 or 1, e.ok and 0.9 or e.naranja and 0.6 or e.opcional and 0.88 or 0.4, 0.35, true)
			G.CL(e.clic or e.ok and "Clic para ver cómo se mantiene al día." or "Clic para ver cómo ponerlo al día.", 0.6, 0.9, 0.6, true)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:Hide()
		libro.estado[k] = b
	end
	function libro.estado:Poner(T, E)
		local x = 19
		for k, b in ipairs(self) do
			b:SetShown(T ~= nil and T[k] ~= nil)
			if T and T[k] then
				b.e = E[k]
				b.t:SetText(T[k])
				local w = math.ceil(b.t:GetUnboundedStringWidth()) + 14
				b:SetWidth(w)
				b:ClearAllPoints()
				b:SetPoint("LEFT", libro, "BOTTOMLEFT", x, 18)
				x = x + w + 6
			end
		end
	end
	local cerrar = Z.boton(libro, ANCHO - 142, ALTO - 30, 108, 22, "Cerrar", nil, function() libro:Hide() end, 12)
	cerrar:SetFrameLevel(libro:GetFrameLevel() + 12)
	G.Marcas.HacerPie(libro, ANCHO - 172, ALTO - 19)

	hoja = CreateFrame("Frame", nil, libro)
	hoja:SetFrameLevel(libro:GetFrameLevel() + 10)
	hoja:SetPoint("TOPLEFT", COSTADO, -ARRIBA)
	hoja:SetPoint("BOTTOMRIGHT", -COSTADO, ABAJO)
	WH, HH = ANCHO - 2 * COSTADO, ALTO - ARRIBA - ABAJO
	libro.hoja = hoja
	local W = WH / 2
	-- las dos páginas quietas, con la misma curva y la misma luz que las hojas que se mueven
	for k, a in ipairs(LOMO) do
		local b = LOMO[k + 1] or W
		local la, lb = penumbra(a), penumbra(b)
		for lado = 1, 2 do
			local t = hoja:CreateTexture(nil, "BACKGROUND")
			t:SetTexture(PAPEL)
			t:SetSize(b - a, HH)
			local ca, cb = CreateColor(la, la, la, 1), CreateColor(lb, lb, lb, 1)
			if lado == 1 then
				t:SetPoint("TOPLEFT", W + a, 0)
				t:SetTexCoord(a / W * PU, b / W * PU, PA, PV)
				t:SetGradient("HORIZONTAL", ca, cb)
				t:SetVertexOffset(1, 0, -hundido(a))
				t:SetVertexOffset(2, 0, -hundido(a))
				t:SetVertexOffset(3, 0, -hundido(b))
				t:SetVertexOffset(4, 0, -hundido(b))
			else
				t:SetPoint("TOPLEFT", W - b, 0)
				t:SetTexCoord(b / W * PU, a / W * PU, PA, PV)
				t:SetGradient("HORIZONTAL", cb, ca)
				t:SetVertexOffset(1, 0, -hundido(b))
				t:SetVertexOffset(2, 0, -hundido(b))
				t:SetVertexOffset(3, 0, -hundido(a))
				t:SetVertexOffset(4, 0, -hundido(a))
			end
		end
	end

	-- el filo curvo de las hojas junto al lomo, arriba y abajo: lo que hay detrás lo pisa apenas, con borde suave, y no se ven escalones (bordes19.py)
	for lado = 0, 1 do
		for k, n in ipairs({ "LomoFilo.tga", "LomoPie.tga" }) do
			local t = imagen(hoja, Z.ARTE .. n, "BACKGROUND", 1 - lado, lado, 0, 1)
			t:SetDrawLayer("BACKGROUND", 2)
			t:SetPoint("TOPLEFT", W - 100 + 100 * lado, k == 1 and 6 or 6 - HH)
			t:SetSize(100, 24)
		end
	end

	-- las pestañas: el ancho va con el largo del nombre
	local CHICA = 112
	local largo, x0 = 0, 32
	for _, n in ipairs(TAPAS) do largo = largo + strlenutf8(n) + 6 end
	for k, n in ipairs(TAPAS) do
		local w = (ANCHO - 63 - #CHICAS * CHICA - 12) * (strlenutf8(n) + 6) / largo
		hacerTapa(k, n, x0, w - 1)
		x0 = x0 + w
	end
	for k, q in ipairs(CHICAS) do hacerChica(q[1], q[2], q[3], ANCHO - 31 - (#CHICAS - k + 1) * CHICA, CHICA - 4) end

	-- el pase de hojas va por encima de todo y no deja tocar mientras dura
	capaPase = CreateFrame("Frame", nil, libro)
	capaPase:SetAllPoints(hoja)
	capaPase:SetFrameLevel(hoja:GetFrameLevel() + 100 + PISO * 7)
	-- un clic en el medio apoya la hoja al instante, y el clic llega a lo que haya abajo. En combate el juego no deja pedir eso: ahí el primer clic solo apoya la hoja
	capaPase:EnableMouse(true)
	if capaPase.SetPropagateMouseClicks and not InCombatLockdown() then pcall(capaPase.SetPropagateMouseClicks, capaPase, true) end
	capaPase:SetScript("OnMouseDown", function() terminarPase() end)
	capaPase:Hide()
	capaPase:SetScript("OnUpdate", cuadroPase)

	-- el borde de afuera de cada hoja, de arriba abajo, con su esquina: apuntarlo la dobla y tocarlo pasa la página
	local BORDE = 40
	for paso = -1, 1, 2 do
		local b = CreateFrame("Button", nil, hoja)
		b:SetSize(BORDE, HH)
		b:SetPoint(paso < 0 and "TOPLEFT" or "TOPRIGHT")
		b:SetFrameLevel(hoja:GetFrameLevel() + 50)
		b.anda = true
		function b:Activar(si)
			self.anda = si
			self:EnableMouse(si)
			self:SetShown(si)
		end
		local function destino() return guarda.puesta and actual or vecina(actual, paso) end
		b:SetScript("OnClick", function()
			local n = destino()
			if not n then return end
			G.DB.esquina = (G.DB.esquina or 0) + 1
			desdeLaPunta = true
			L.Ir(n)
			desdeLaPunta = nil
		end)
		b:SetScript("OnEnter", function(self)
			local n = destino()
			if not n then return end
			-- junto a la esquina que se dobla, no en el medio de la página
			GameTooltip:SetOwner(self, "ANCHOR_NONE")
			GameTooltip:SetPoint(paso < 0 and "BOTTOMRIGHT" or "BOTTOMLEFT", self, paso < 0 and "BOTTOMLEFT" or "BOTTOMRIGHT", paso * 6, 40)
			G.CT(NOMBRE[n] or n)
			G.CL("Clic para pasar la página.", 1, 1, 1)
			GameTooltip:Show()
			asomar(paso < 0, true)
		end)
		b:SetScript("OnLeave", function()
			GameTooltip:Hide()
			if not pase then acomodarPuntas() end
		end)
		libro[paso < 0 and "antes" or "despues"] = b
	end
	hacerCanto()
	hacerLenguetas()
	agarrar()
	L.Vela()

	libro.armador = CreateFrame("Frame", nil, libro)
	libro.armador:SetScript("OnUpdate", function(self, dt)
		if pase or not G.R then return end
		-- lo que se mueve va primero; si algo no para nunca, a los tres segundos sigue igual
		if A.Cuantos() > 0 and self.quieto < 3 then self.quieto = self.quieto + dt return end
		self.espera = self.espera - dt
		if self.espera > 0 then return end
		if not obra then
			local falta
			for _, x in ipairs(L.ORDEN) do if not paginas[x] and not (L.entera and L.entera[x]) then falta = x break end end
			if not falta then return self:Hide() end
			empezarObra(falta)
		end
		if seguirObra() then self.espera, self.quieto = 0.15, 0 end
	end)
	libro:SetScript("OnShow", function(self)
		Z.sonar("abrir")
		visto = {}
		if G.NoVuelve then G.NoVuelve() end
		G.Junto.AlAbrir()
		A.Ir(self, A.MEDIO, function(t) self:SetAlpha(t) end, A.suave)
		G.Ya()
		-- la primera vez que lo abrís en el día de juego, se abre por la primera hoja, que tiene tu nombre
		local primera = not guarda.vista and A.Prendido() and not G.DB.sinAnimacion and not (G.Tutorial and G.Tutorial.Falta())
		guarda.vista = true
		if primera then ponerGuarda() end
		if not guarda.puesta then L.Estrenar(actual, 0.1) end
		if G.Tutorial then G.Tutorial.AlAbrir() end
		invitar()
		-- las demás páginas se arman de a una, sin apuro, para que al pasar varias hojas ya tengan lo suyo; nunca mientras algo se mueve
		libro.armador.espera, libro.armador.quieto = 0.6, 0
		libro.armador:Show()
	end)
	A.AlCerrar(libro, A.CORTO)
	A.Suena(libro, "cerrar")
	libro:HookScript("OnHide", function()
		L.Volver()
		Z.cerrarLista()
		Z.dejarTecla()
		if G.Extras then G.Extras.CerrarHoja() end
		sacarGuarda()
		terminarPase()
		bajarPuntas()
		A.Terminar()
	end)
	G.Junto.Vigilar(libro) -- después de lo de arriba: SetScript borra los ganchos anteriores
	L.Centrar(G.DB.lugar)
end

function L.Centrar(lugar)
	if not libro then return end
	if not lugar then G.DB.lugar = nil end
	libro:ClearAllPoints()
	if lugar and type(lugar[1]) == "string" and type(lugar[2]) == "string" and type(lugar[3]) == "number" and type(lugar[4]) == "number" then libro:SetPoint(lugar[1], UIParent, lugar[2], lugar[3], lugar[4]) else libro:SetPoint("CENTER") end
end

-- La primera vez que ves una página desde que abriste el libro, sus barras y gráficos se dibujan al llegar. Después ya están.
-- L.estrena y L.espera (cuánto falta para que se apoye la hoja) valen solo mientras la página se escribe.
function L.Estrenar(n, espera)
	L.estrena, L.espera = not visto[n], espera
	visto[n] = true
	L.Refrescar()
	-- lo que se llena al llegar, cada vez: acá y no en OnShow, que avisa antes de que se vea la hoja derecha
	local p = paginas[n]
	if p and p.AlLlegar then p.AlLlegar((espera or 0) + 0.1) end
	L.estrena, L.espera = nil, nil
end
function L.PasandoHoja() return pase ~= nil end
function L.Abierto() return libro ~= nil and libro:IsShown() and not libro.yendo end

-- Los libros viejos cierran la página corta con un adorno. Si después de lo último queda lugar, va ahí. Y cada página lleva su número.
local function fondo(o, hondo)
	local bajo = 0
	for _, t in ipairs({ o:GetRegions() }) do
		if t:IsShown() and t ~= o.adorno and not t.deAdorno and t ~= o.numero then
			local letra = t:GetObjectType() == "FontString"
			local s = letra and t:GetText()
			local b = (not letra or s and s ~= "") and t:GetTop()
			if b then bajo = math.max(bajo, hoja:GetTop() - b + (letra and t:GetStringHeight() or t:GetHeight())) end
		end
	end
	for _, h in ipairs({ o:GetChildren() }) do
		if h:IsShown() and h:GetTop() then
			-- los marcos que ocupan toda la página, o que no tienen alto, son solo un grupo: cuenta lo que tienen adentro
			if h:GetHeight() > HH * 0.9 or h:GetHeight() < 2 then if hondo < 3 then bajo = math.max(bajo, fondo(h, hondo + 1)) end
			else bajo = math.max(bajo, hoja:GetTop() - h:GetTop() + h:GetHeight()) end
		end
	end
	return bajo
end
-- ¿ya cierra con un adorno, puesto en un marco de adentro?
local function yaAdornado(o, menos, hondo)
	for _, h in ipairs({ o:GetChildren() }) do
		if h ~= menos and h:IsShown() then
			for _, t in ipairs({ h:GetRegions() }) do if t.esAdorno and t:IsShown() then return true end end
			if hondo < 3 and yaAdornado(h, menos, hondo + 1) then return true end
		end
	end
	return false
end
local function adornar(p)
	for lado, q in ipairs({ p, p.der }) do
		if not q.adorno then
			q.adorno = Z.adorno(q, 0, 0)
			q.numero = texto(q, 12, "7A5A30", "CENTER", 40, true)
			q.numero:SetPoint("CENTER", q, "TOPLEFT", lado == 1 and 32 or WH - 32, -(HH - 26))
			q.numero:SetText(math.floor(LUGAR[actual]) * 2 - 2 + lado)
		end
		local b = p.sinAdorno and HH or fondo(q, 1)
		local si = b > 60 and HH - b > 84
		-- si ya termina con uno, no va otro
		for _, t in ipairs({ q:GetRegions() }) do
			if t.esAdorno and t ~= q.adorno and t:IsShown() and hoja:GetTop() - t:GetTop() + t:GetHeight() > b - 2 then si = false end
		end
		if si and yaAdornado(q, q == p and p.der or nil, 1) then si = false end
		-- mientras una boleta se abre o se cierra, todo se corre: el adorno espera
		if lado == 2 and L.Boleta and L.Boleta.Moviendo() then si = false end
		q.adorno:SetShown(si)
		if si then q.adorno:Ubicar((lado == 1 and Z.MARGEN or Z.DERECHA) + Z.HOJA / 2, b + 16) end
	end
end
-- la boleta ya se apoyó: el adorno aparece donde va
function L.Adornar()
	local p = paginas[actual]
	if not p or not L.Abierto() then return end
	probar(actual, adornar, p)
	local a = p.der and p.der.adorno
	if a and a:IsShown() then A.Ir(a, 0.2, function(t) a:Apagar(t) end, A.suave) end
end
-- seco: lo pidió la rueda, el buscador o el juego, no un clic. Ahí nada aparece de a poco.
function L.Refrescar(seco)
	if not L.Abierto() then return end
	local vieja = paginas[actual]
	local moja = not (seco or L.seco or L.estrena ~= nil or pase or guarda.puesta) and vieja and vieja.recorte:IsShown() and A.Prendido()
	secar()
	local antes = moja and firma(vieja)
	local P = G.R and G.R.P
	libro.quien:SetText(P and P.nombre .. "  ·  " .. P.clase .. " " .. P.raza:lower() .. "  ·  nivel " .. P.nivel or "")
	local tengo = P and P.dinero
	if tengo ~= libro.tengo then
		local antes = libro.tengo
		libro.tengo = tengo
		-- cuando cambia tu oro con el libro abierto, el número corre hasta el nuevo
		if tengo then A.Contar(libro.oro, antes and math.floor(antes * 100 + 0.5), math.floor(tengo * 100 + 0.5), function(c) libro.oro:SetText("Tenés  " .. G.Plata(c / 100)) end) else libro.oro:SetText("") end
	end
	local p = pagina(actual)
	for n, b in pairs(tapas) do b:Elegir(n == capitulo()) end
	libro.antes:Activar(vecina(actual, -1) ~= nil and not guarda.puesta)
	libro.despues:Activar(vecina(actual, 1) ~= nil or guarda.puesta == true)
	if not pase then acomodarPuntas() end
	if not pase and not guarda.puesta then mostrar(p, true) end
	if G.PJ and (DENTRO[actual] or actual) == "Mi personaje" then G.PJ.bolsas = actual == "Bolsas y banco" or nil end
	verLenguetas()
	probar(actual, p.Refrescar, p)
	probar(actual, adornar, p)
	if not pase then ponerCanto(cuantoVa(actual)) end
	if antes then entintar(antes, p) end
	if G.R then libro.estado:Poner(Z.estado()) else libro.estado:Poner() end
	if G.Tutorial then G.Tutorial.Datos() end
end
-- más arriba que cualquier hoja en pleno pase
function L.Encima() return hoja:GetFrameLevel() + 100 + PISO * 8 end

-- Va a otra página: pasan tantas hojas como pestañas saltea (hasta 4), para el lado que corresponde.
function L.Ir(n)
	if not COMO[n] then return end
	local aca = paginas[actual]
	if n ~= actual and aca and aca.antesDeIr and L.Abierto() and aca.antesDeIr(function() L.Ir(n) end) then return end -- primero deja todo en su lugar, como la lámina del mapa
	local deja = n ~= actual and paginas[actual]
	if deja and deja.AlIrse then deja.AlIrse() end
	Z.cerrarLista()
	Z.dejarTecla()
	GameTooltip:Hide()
	if guarda.puesta and L.Abierto() then -- desde la primera hoja: se da vuelta una sola, hacia la página pedida
		guarda.puesta = nil
		terminarPase()
		mostrar(pagina(actual), false)
		actual = n
		local entra = pagina(n)
		mostrar(entra, true)
		local k = canto.k
		L.Estrenar(n, G.DB.sinAnimacion and 0 or DURA - 0.2)
		if k then ponerCanto(k) end -- el canto cambia con las hojas que pasan, no antes
		pasar(guarda.hoja, entra, {}, false)
		return verLenguetas()
	end
	if n == actual or not L.Abierto() then
		if n ~= actual and paginas[actual] then mostrar(paginas[actual], false) end
		actual = n
		return L.Refrescar()
	end
	terminarPase()
	local sale, d = pagina(actual), LUGAR[n] - LUGAR[actual]
	actual = n
	local entra = pagina(n)
	mostrar(entra, true)
	local hojas = math.min(4, math.ceil(math.abs(d)))
	local k = canto.k
	L.Estrenar(n, G.DB.sinAnimacion and 0 or DURA + (hojas - 1) * ENTRE - 0.2)
	if k then ponerCanto(k) end -- el canto cambia con las hojas que pasan, no antes
	-- hasta cuatro hojas; las del medio llevan las páginas que están en el camino
	local por, paso = {}, d < 0 and -1 or 1
	local de = d < 0 and math.ceil(LUGAR[n] - d) or math.floor(LUGAR[n] - d)
	for k = 1, hojas - 1 do por[k] = L.ORDEN[de + paso * k] end
	pasar(sale, entra, por, d < 0)
	verLenguetas()
end
-- Otra página puede dejar elegido algo antes de cambiar.
function L.VerReceta(r)
	if not r then return end
	local p = pagina("Objetos")
	p.elegido, p.receta = r.id > 0 and r.id or -r.rid, r.rid
	if p.fijo or p.busca ~= "" then p.campo:SetText("") end
	p.mostrar = true
	L.Ir("Objetos")
end
function L.VerObjeto(id)
	if not (G.R and id) then return end
	local p = pagina("Objetos")
	p.elegido, p.receta, p.mostrar = id, nil, true
	if p.fijo or p.busca ~= "" then p.campo:SetText("") end
	L.Ir("Objetos")
end
-- todos los pasos de la misión que da ese objeto
function L.VerPasos(id, mision)
	if not (G.R and id) then return end
	local p = pagina("Objetos")
	p.serie, p.parte = mision, 1
	if p.barra2 then p.barra2.n = 1 end
	L.VerObjeto(id)
end
function L.VerProfesion(nombre, parte)
	local p = pagina("Profesiones")
	p.elegida, p.parte = nombre, parte or p.parte
	L.Ir("Profesiones")
end

function L.Alternar()
	if not libro then hacerLibro() end
	if L.Abierto() then libro:Hide() else libro:Show() end
end
function L.Abrir(n)
	if not L.Abierto() then
		L.Alternar()
		if n and guarda.puesta then -- se abrió para ver algo puntual: la primera hoja queda para la próxima
			sacarGuarda()
			guarda.vista = nil
		end
	end
	if n then L.Ir(n) end
end
