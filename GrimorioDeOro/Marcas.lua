-- Tus marcas: lugares que dejás señalados con un sello de lacre. Cada una se acuerda de para qué es y se tacha sola:
-- comprar o aprender, cuando lo hacés; una marca libre, cuando llegás. La tachada queda apagada hasta el otro día.
local _, G = ...
local L, Z, A = G.Libro, G.Piezas_, G.Animar
local K = {}
G.Marcas = K
local en, texto, renglon = Z.en, Z.texto, Z.renglon
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
local LLEGA = 25 -- a cuántos metros de una marca libre ya cuenta como llegar
local PAGINA = "Mis marcas"
local VERBO = { aprender = "Aprender", comprar = "Comprar", tomar = "Tomar", entregar = "Entregar", hacer = "Hacer" }

-- ---- distancias
-- continente, norte y oeste, en metros del juego
local function enElMundo(mapa, x, y)
	local ok, cont, v = pcall(C_Map.GetWorldPosFromMapPos, mapa, CreateVector2D(x / 100, y / 100))
	if not (ok and cont and v) then return end
	local n, o = v:GetXY()
	return cont, n, o
end
-- dónde estás: mapa, x, y. Adentro de una mazmorra el juego no lo dice.
function K.Yo()
	local m = C_Map.GetBestMapForUnit("player")
	local ok, p = pcall(C_Map.GetPlayerMapPosition, m or 0, "player")
	if not (m and ok and p) then return end
	local x, y = G.Juego.visible(p.x), G.Juego.visible(p.y)
	if x and y and (x > 0 or y > 0) then return m, x * 100, y * 100 end
end
-- cuántos metros hay hasta esa marca y para qué lado (en radianes, 0 es el norte y crece hacia el oeste); nada si está en otro continente
local function hasta(m, yo) -- m: { mapa, x, y }
	if not (yo and yo[1]) then return end
	local c, n, o = enElMundo(m.mapa, m.x, m.y)
	if c ~= yo[1] then return end
	return math.sqrt((n - yo[2]) ^ 2 + (o - yo[3]) ^ 2), math.atan2(o - yo[3], n - yo[2])
end
local function miLugar()
	local m, x, y = K.Yo()
	return m and { enElMundo(m, x, y) } or nil
end
K.Hasta, K.MiLugar = hasta, miLugar
function K.Metros(d) return d < 995 and math.max(5, math.floor(d / 5 + 0.5) * 5) .. " m" or (string.format("%.1f km", d / 1000):gsub("%.", ",")) end

-- ---- la lista guardada: { mapa, x, y, quien, zona, icono, clave (qué es; sin clave es una marca libre), para, t, precio, tenia, hecha (qué día), elegida }
local function hoy() return date("%Y-%m-%d") end
local function todas()
	local T = G.PJ.marcas
	if type(T) ~= "table" then T = {} G.PJ.marcas = T end
	for k = #T, 1, -1 do
		local m = T[k]
		if type(m) ~= "table" or type(m.mapa) ~= "number" or type(m.x) ~= "number" or type(m.y) ~= "number" or m.hecha and m.hecha ~= hoy() then table.remove(T, k) end
	end
	return T
end
-- al entrar al juego: de un archivo dañado se saca la marca que no se entiende, o solo el dato roto
local TIPO = { quien = "string", zona = "string", para = "string", t = "string", hecha = "string", precio = "number", tenia = "number" }
function K.Sanar()
	local T = todas()
	for k = #T, 1, -1 do
		local m = T[k]
		if m.clave ~= nil and type(m.clave) ~= "string" then table.remove(T, k)
		else
			for c, tipo in pairs(TIPO) do if type(m[c]) ~= tipo then m[c] = nil end end
			if type(m.icono) ~= "string" and type(m.icono) ~= "number" then m.icono = nil end
		end
	end
end
local function mismoSitio(a, b) return a.mapa == b.mapa and math.abs(a.x - b.x) < 0.3 and math.abs(a.y - b.y) < 0.3 end
local function mismoLugar(a, b) return a.clave == b.clave and (a.clave ~= nil or mismoSitio(a, b)) end
-- un lugar del libro puede venir con el nombre de la zona en vez de su mapa
local function conMapa(l)
	if l and not l.mapa and l.zona then l.mapa = G.MapaDe(l.zona) end
	return l and l.mapa and l.x and l.y and l or nil
end
function K.Buscar(l)
	if not conMapa(l) then return end
	for k, m in ipairs(todas()) do if mismoLugar(m, l) then return m, k end end
end
function K.Cuantas()
	local n = 0
	for _, m in ipairs(todas()) do if not m.hecha then n = n + 1 end end
	return n
end
-- Las marcas con su distancia: la más cercana, primero; las tachadas, al final. Dos que están en el mismo sitio llevan el mismo número.
-- Cada una: { m, d, giro, n (número), sigue (es la que indica la flecha) }
function K.Lista()
	local T, yo = {}, miLugar()
	for k, m in ipairs(todas()) do
		local d, giro = hasta(m, yo)
		T[k] = { m = m, d = d, giro = giro, k = k }
	end
	table.sort(T, function(a, b)
		if (a.m.hecha ~= nil) ~= (b.m.hecha ~= nil) then return b.m.hecha ~= nil end
		local x, y = a.d or 1e9, b.d or 1e9
		if x ~= y then return x < y end
		return a.k < b.k
	end)
	local n, sigue = 0, nil
	for k, e in ipairs(T) do
		if not e.m.hecha then
			for j = 1, k - 1 do if mismoSitio(T[j].m, e.m) then e.n = T[j].n end end
			if not e.n then n = n + 1 e.n = n end
			if e.m.elegida then sigue = e end
		end
	end
	if sigue then sigue.sigue = true end
	return T, sigue
end
function K.Nombre(m) return m.t or m.quien or "Tu marca" end
-- "Aprender · 50p", con los puntos que el juego sabe dibujar
function K.Para(m)
	if m.hecha then return "Hecho" end
	if not m.para and not m.t and not m.quien then return string.format("(%.0f, %.0f)", m.x, m.y) end -- ya se llama "Tu marca"
	return (m.para and VERBO[m.para] or "Tu marca") .. ((m.precio or 0) > 0 and " · " .. G.Plata(m.precio) or "")
end

-- ---- la flecha del propio juego sigue a la que tenga tildado "Seguirla", y a ninguna más. El juego guarda un solo punto: si pusiste uno vos, no se toca
local function puntoDelJuego()
	local ok, p = pcall(C_Map.GetUserWaypoint or error)
	return ok and p or nil
end
local function esNuestro(p)
	local g = G.PJ.guia
	return g and p.uiMapID == g.mapa and p.position and math.abs(p.position.x * 100 - g.x) < 0.2 and math.abs(p.position.y * 100 - g.y) < 0.2
end
local function guiar(aLaFuerza)
	if not (C_Map.SetUserWaypoint and UiMapPoint) then return end
	local p = puntoDelJuego()
	if p and not esNuestro(p) and not aLaFuerza then return end
	local _, e = K.Lista()
	local m = e and e.m
	if not m then
		if p and esNuestro(p) then pcall(C_Map.ClearUserWaypoint) end
		G.PJ.guia = nil
		return
	end
	if C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(m.mapa) then return end
	if pcall(C_Map.SetUserWaypoint, UiMapPoint.CreateFromCoordinates(m.mapa, m.x / 100, m.y / 100)) then
		G.PJ.guia = { mapa = m.mapa, x = m.x, y = m.y }
		if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true) end
	end
end

-- ---- tacharse solas
local function receta(m)
	local n = tonumber((m.clave or ""):match("^r:(%d+)"))
	for _, T in pairs(n and G.R and G.R.deProf or {}) do for _, r in ipairs(T) do if r.rid == n then return r end end end
end
local function cumplida(m)
	local que, a, b = (m.clave or ""):match("^(%a+):([^:]+):?(.*)$")
	if que == "r" then
		local r = receta(m)
		return r and (r.sabida or m.para == "comprar" and (r.scroll or 0) > 0 and G.R.hay(r.scroll) > 0)
	elseif que == "i" then
		local n, ya = K.LeFaltan(a, b)
		return G.R and n < (m.tenia or 0) and ya == 0
	elseif que == "o" then return G.R and G.R.hay(tonumber(a)) > (m.tenia or 0) -- un objeto: tenés más que cuando la pusiste
	elseif que == "p" then return G.R and G.R.P.prof[a] and G.R.P.prof[a][2] > (tonumber(b) or 0) -- el rango de un oficio
	elseif que == "montar" then return G.Viene.Monta() > (tonumber(a) or 0)
	elseif que == "q" then
		local antes, ya = tonumber(b), G.Misiones.Como(tonumber(a))
		if antes == 1 then return ya == 2 or ya == 5 elseif antes == 2 then return ya == 5 end
		return ya == 1 or ya == 2 or ya == 5
	elseif que == "cajon" then return G.Cajones.Cuantos() < (m.tenia or 0) end
end
function K.Cambio() -- algo cambió: el pie del libro, la hoja y el mapa
	K.PonerPie()
	if G.UbicarMapa then G.UbicarMapa() end
end
local vigilando
local function vigilar()
	if vigilando then return end
	local hay = false
	for _, m in ipairs(todas()) do hay = hay or not m.clave and not m.hecha end
	if not hay then return end
	vigilando = true
	C_Timer.After(1.5, function()
		vigilando = nil
		K.Revisar(true)
		vigilar()
	end)
end
-- soloLibres: en el camino se miran las libres; las demás, cuando el libro rehace las cuentas
function K.Revisar(soloLibres)
	local cambio, yo = false, miLugar()
	for _, m in ipairs(todas()) do
		if not m.hecha then
			local si
			if m.clave then si = not soloLibres and cumplida(m)
			else
				local d = hasta(m, yo)
				if d and d > LLEGA * 1.6 then m.lejos = true end -- recién vale cuando te alejaste: si la dejás donde estás parado, no se tacha en el acto
				si = m.lejos and d and d <= LLEGA
			end
			if si then m.hecha, m.elegida, m.lejos, cambio = hoy(), nil, nil, true end
		end
	end
	if not cambio then return end
	Z.sonar("listo")
	guiar()
	K.Cambio()
	if L.Abierto() then L.Refrescar(true) end
end

-- ---- poner y sacar
function K.Poner(l)
	if not conMapa(l) or K.Buscar(l) then return end
	local m = { mapa = l.mapa, x = l.x, y = l.y, quien = l.quien, zona = l.zona, icono = l.icono, clave = l.clave, para = l.para, t = l.t, precio = l.precio, tenia = l.tenia }
	table.insert(todas(), m)
	guiar()
	vigilar()
	K.Cambio()
	return m
end
function K.Sacar(m)
	for k, x in ipairs(todas()) do if x == m then table.remove(G.PJ.marcas, k) break end end
	G.Mapa.Olvidar(m)
	guiar()
	K.Cambio()
end
function K.Elegir(m)
	for _, x in ipairs(todas()) do x.elegida = nil end
	m.elegida = true
	guiar(true)
	K.Cambio()
end
function K.Soltar(m)
	if m then m.elegida = nil end
	guiar()
	K.Cambio()
end
-- Pone la marca o la saca si ya estaba. Devuelve la que puso
function K.Alternar(l)
	local m = K.Buscar(l)
	if m then K.Sacar(m) return end
	return K.Poner(l)
end
-- desde que entrás: lo de ayer se borra y las libres se vigilan
function K.Empezar()
	todas()
	guiar()
	vigilar()
end

-- ---- para qué es cada lugar. Se escribe en el mismo lugar que después va al botón Mapa y al sello
function K.Que(l, clave, para, t, precio, tenia)
	if not l then return end
	l.clave, l.para, l.t, l.precio, l.tenia = clave, para, t, precio, tenia
	return l
end
-- dónde se aprende o se compra una receta; nada si no se sabe el lugar exacto
function K.Receta(r)
	if r.sabida or r.src ~= "T" and r.src ~= "V" and not r.favor then return end
	local l = G.Lugar(r.src == "V" and r.viaje and r.viaje.lugar or r.maestro or r.texto)
	if not l then return end
	l.icono = Z.iconoReceta(r)
	local gratis = r.txt:find("Viene con la profesión")
	return K.Que(l, "r:" .. r.rid, r.src == "T" and "aprender" or "comprar", r.es, r.src == "V" and r.viaje and r.viaje.npc or not gratis and r.precio or nil)
end

-- quien enseña varias, de una sola vez: se cumple cuando ya aprendiste de ahí todo lo que tu nivel permite. "tenia" es cuántas te faltaban al marcarlo
local function leFaltan(oficio, quien)
	local n, ya = 0, 0
	for _, r in ipairs(G.R and G.R.deProf[oficio] or {}) do
		local l = not r.sabida and (r.src == "T" and G.Lugar(r.maestro) or r.favor and G.Lugar(r.txt))
		if l and l.quien == quien then
			n = n + 1
			if r.learn <= r.s then ya = ya + 1 end
		end
	end
	return n, ya
end
K.LeFaltan = leFaltan
function K.Instructor(oficio, l, dibujo)
	if not (l and l.quien) then return l end
	l.icono = dibujo
	return K.Que(l, "i:" .. oficio .. ":" .. l.quien, "aprender", nil, nil, (leFaltan(oficio, l.quien)))
end

-- ---- el sello: un redondel de tinta con una chinche de mapa que, al tocarlo, se vuelve lacre con el dibujo de lo que hay ahí
local HOJA_SELLOS = Z.ARTE .. "Marcas.tga"
local CUAL = { lacre = 0, izq = 1, der = 2, hueco = 3, gota = 4, disco = 5, medalla = 6, aro = 7 }
function Z.pieza(f, cual, tam, capa, sub)
	local n = CUAL[cual]
	local t = Z.imagen(f, HOJA_SELLOS, capa or "ARTWORK", n % 4 / 4, (n % 4 + 1) / 4, math.floor(n / 4) / 2, math.floor(n / 4) / 2 + 0.5)
	if sub then t:SetDrawLayer(capa or "ARTWORK", sub) end
	t:SetSize(tam, tam)
	t:SetPoint("CENTER")
	return t
end
local function redondo(f, t)
	local ok, m = pcall(f.CreateMaskTexture or error, f)
	if not (ok and m) then return end -- si el juego no sabe recortar, queda cuadrado
	m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	m:SetAllPoints(t)
	pcall(t.AddMaskTexture, t, m)
end
Z.redondo = redondo
-- Un sello en p, con su centro en (x, y). Poner(dibujo, estado, número): estado "puesta", "hecha" o nada para el hueco.
-- Caer() y Quebrar(fin): los dos movimientos. Se usa en las listas, en la hoja, en el pie y en el mapa.
function Z.lacre(p, x, y, tam, tinta)
	local f = CreateFrame("Button", nil, p)
	f:SetSize(tam, tam)
	if x then f:SetPoint("CENTER", p, "TOPLEFT", x, -y) end
	f:SetFrameLevel(p:GetFrameLevel() + 3)
	f.hueco = Z.pieza(f, "hueco", tam, "BACKGROUND")
	f.hueco:SetVertexColor(Z.hex(tinta or "6A4418"))
	f.hueco:SetAlpha(0.75)
	-- lo que cae va en su propio marco: así crece y se achica entero
	local s = CreateFrame("Frame", nil, f)
	s:SetPoint("CENTER")
	s:EnableMouse(false)
	f.sello = s
	f.aro = Z.pieza(s, "aro", tam * 1.42, "BACKGROUND", -2)
	f.aro:SetBlendMode("ADD")
	f.lacre = Z.pieza(s, "lacre", tam, "BACKGROUND", 1)
	f.i = s:CreateTexture(nil, "ARTWORK")
	f.i:SetPoint("CENTER")
	redondo(s, f.i)
	f.num = CreateFrame("Frame", nil, s)
	f.num:SetPoint("CENTER", s, "BOTTOMRIGHT", -tam * 0.14, tam * 0.14)
	f.num.d = Z.pieza(f.num, "disco", tam * 0.44)
	f.num.t = f.num:CreateFontString(nil, "OVERLAY")
	f.num.t:SetPoint("CENTER", 0, 0)
	f.num.t:SetTextColor(Z.hex("2B1A0A"))
	f.mitades = {}
	for k, n in ipairs({ "izq", "der" }) do
		f.mitades[k] = Z.pieza(f, n, tam, "ARTWORK")
		f.mitades[k]:Hide()
	end
	f.gotas = {}
	local luz = Z.pieza(f, "aro", tam * 1.25, "HIGHLIGHT")
	luz:SetBlendMode("ADD")
	luz:SetAlpha(0.7)
	local function medir(e) -- todo a escala e, sin tocar la escala del marco
		s:SetSize(tam * e, tam * e)
		f.lacre:SetSize(tam * e, tam * e)
		f.aro:SetSize(tam * 1.42 * e, tam * 1.42 * e)
		f.i:SetSize(tam * 0.64 * e, tam * 0.64 * e)
		local n = math.max(12, tam * 0.44)
		f.num:SetSize(n * e, n * e)
		f.num.d:SetSize(n * e, n * e)
	end
	function f:Medir(t) medir(t / tam) end -- solo lo que se ve, para agrandarlo en el aire
	function f:Tam(t)
		if t == tam then return end
		tam = t
		self:SetSize(t, t)
		self.hueco:SetSize(t, t)
		luz:SetSize(t * 1.25, t * 1.25)
		for _, m in ipairs(self.mitades) do m:SetSize(t, t) end
		f.num:SetPoint("CENTER", s, "BOTTOMRIGHT", -t * 0.14, t * 0.14)
		medir(1)
	end
	function f:Poner(dibujo, estado, numero, sigue)
		self.estado = estado
		if A.Moviendo(self) then return end
		medir(1)
		self:SetAlpha(1)
		s:SetAlpha(estado == "hecha" and 0.55 or 1)
		s:SetShown(estado ~= nil)
		self.hueco:SetShown(estado == nil)
		if not estado then return end
		Z.dibujar(self.i, dibujo or "Interface\\Icons\\INV_Misc_Map_01")
		for _, t in ipairs({ self.i, self.lacre, self.num.d }) do t:SetDesaturated(estado == "hecha") end
		self.aro:SetShown(sigue or false)
		self.num:SetShown(numero ~= nil)
		if numero then
			self.num.t:SetFont(STANDARD_TEXT_FONT, math.max(8, math.floor(tam * 0.27)), "")
			self.num.t:SetText(numero)
		end
	end
	function f:Parar()
		A.Cortar(self)
		for _, m in ipairs(self.mitades) do m:Hide() end
		for _, g in ipairs(self.gotas) do g:Hide() end
	end
	-- golpe de lacre: cae, golpea, salpica y se apoya
	function f:Caer(dibujo, numero, sigue, espera)
		self:Parar()
		self:Poner(dibujo, "puesta", numero, sigue)
		if not A.Prendido() or not self:IsVisible() then return end
		for k = #self.gotas + 1, 9 do
			local g = Z.pieza(self, "gota", tam * (0.1 + 0.05 * (k % 3)), "OVERLAY")
			g:Hide()
			self.gotas[k] = g
		end
		local TODO, CAE = 0.38, 0.13
		s:SetAlpha(0)
		A.Ir(self, TODO, function(q)
			local t = q * TODO
			local e
			if t < CAE then e = 2.4 - 1.54 * (t / CAE) ^ 2
			elseif t < 0.19 then e = 0.86 + 0.19 * (t - CAE) / 0.06
			elseif t < 0.26 then e = 1.05 - 0.05 * (t - 0.19) / 0.07
			else e = 1 end
			medir(e)
			s:SetAlpha(math.min(1, t / 0.07))
			for k, g in ipairs(f.gotas) do
				local v = (t - CAE) / (TODO - CAE)
				g:SetShown(v > 0 and v < 1)
				if v > 0 then
					local a, r = k / 9 * 6.283 + 0.4, tam * (0.5 + (0.28 + 0.2 * ((k * 7) % 5) / 5) * (1 - (1 - v) ^ 2))
					g:SetPoint("CENTER", f, "CENTER", math.cos(a) * r, math.sin(a) * r - tam * 0.18 * v * v)
					g:SetAlpha(1 - v * v)
				end
			end
		end, function(q) return q end, espera or 0, function() f:Poner(dibujo, f.estado, numero, sigue) end)
	end
	-- se quiebra en dos y queda el hueco
	function f:Quebrar(fin)
		self:Parar()
		self:Poner(nil, nil)
		if not A.Prendido() or not self:IsVisible() then
			if fin then fin() end
			return
		end
		self.hueco:SetAlpha(0)
		A.Ir(self, 0.42, function(t)
			for k, m in ipairs(f.mitades) do
				local lado = k == 1 and -1 or 1
				m:SetShown(t < 1)
				m:ClearAllPoints()
				m:SetPoint("CENTER", lado * tam * 0.34 * t, -tam * 0.5 * t * t)
				m:SetAlpha(1 - t * t)
			end
			f.hueco:SetAlpha(0.75 * t)
		end, function(q) return q end, 0, fin)
	end
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	f:HookScript("OnHide", function(self)
		self:Parar()
		self.hueco:SetAlpha(0.75)
	end)
	f:Poner(nil, nil)
	return f
end
-- La chinche: mientras no marcaste nada, el redondel de rayitas; puesta, una chinche roja clavada; hecha, la misma gastada.
-- Clavar(espera), Sacar(fin): los dos movimientos. alto: cuánto se separa de la hoja (0 a 1), giro en grados.
local CHINCHE, PUNTA = Z.ARTE .. "Chinche.tga", 25 / 64 -- cuánto baja la punta desde el medio del dibujo
function Z.chinche(p, x, y, tam, tinta)
	local f = CreateFrame("Button", nil, p)
	f:SetSize(tam, tam)
	if x then f:SetPoint("CENTER", p, "TOPLEFT", x, -y) end
	f:SetFrameLevel(p:GetFrameLevel() + 3)
	f.hueco = Z.pieza(f, "hueco", tam, "BACKGROUND")
	f.hueco:SetVertexColor(Z.hex(tinta or "6A4418"))
	f.hueco:SetAlpha(0.75)
	f.sombra = Z.imagen(f, CHINCHE, "BORDER", 0.5, 1, 0, 1)
	f.pin = Z.imagen(f, CHINCHE, "ARTWORK", 0, 0.5, 0, 1)
	f.num = CreateFrame("Frame", nil, f)
	f.num:SetPoint("CENTER", f, "BOTTOMRIGHT", -tam * 0.12, tam * 0.2)
	f.num.d = Z.pieza(f.num, "disco", tam * 0.46)
	f.num.t = f.num:CreateFontString(nil, "OVERLAY")
	f.num.t:SetPoint("CENTER", 0, 0)
	f.num.t:SetTextColor(Z.hex("2B1A0A"))
	local luz = Z.pieza(f, "aro", tam * 1.25, "HIGHLIGHT")
	luz:SetBlendMode("ADD")
	luz:SetAlpha(0.7)
	function f:Medir(e, alto, giro)
		local t = tam * 1.16 * e
		alto = alto or 0
		self.pin:SetSize(t, t)
		self.pin:ClearAllPoints()
		self.pin:SetPoint("CENTER", 0, tam * 0.55 * alto + (e - 1) * tam * 1.16 * PUNTA)
		self.pin:SetRotation(math.rad(giro or 0))
		self.sombra:SetSize(t, t * (1 - 0.25 * alto))
		self.sombra:ClearAllPoints()
		self.sombra:SetPoint("CENTER", tam * (0.05 + 0.22 * alto), -tam * (0.04 + 0.12 * alto))
		self.sombra:SetAlpha(0.6 - 0.3 * alto)
	end
	local function numerar(e)
		local n = math.max(13, tam * 0.46) * e
		f.num:SetSize(n, n)
		f.num.d:SetSize(n, n)
	end
	function f:Poner(_, estado, numero)
		self.estado = estado
		if A.Moviendo(self) then return end
		self:Medir(1)
		numerar(1)
		local si = estado ~= nil
		self.hueco:SetShown(not si)
		self.pin:SetShown(si)
		self.sombra:SetShown(si)
		self.pin:SetAlpha(estado == "hecha" and 0.55 or 1)
		self.pin:SetDesaturated(estado == "hecha")
		self.num:SetShown(si and numero ~= nil)
		if numero then
			self.num.t:SetFont(STANDARD_TEXT_FONT, math.max(8, math.floor(tam * 0.29)), "")
			self.num.t:SetText(numero)
		end
	end
	function f:Parar() A.Cortar(self) end
	-- se clava: baja, se hunde apenas y vuelve; el número late
	function f:Clavar(numero, espera, llego) -- llego: viene de volar, ya está a la vista y apoyada
		self:Parar()
		local nuevo = self.num:IsShown() -- ya tenía un número
		self:Poner(nil, "puesta", numero)
		f.num.t:SetAlpha(1)
		if not A.Prendido() or not self:IsVisible() then return end
		self.pin:SetAlpha(0)
		self.sombra:SetAlpha(0)
		A.Ir(self, llego and 0.32 or 0.24, function(t)
			local ve = llego and 1 or math.min(1, t * 4)
			f.pin:SetAlpha(ve)
			f:Medir(t < 0.45 and 1 - 0.12 * t / 0.45 or t < 0.75 and 0.88 + 0.18 * (t - 0.45) / 0.3 or 1.06 - 0.06 * (t - 0.75) / 0.25, llego and 0 or math.max(0, 0.3 * (1 - t / 0.45)))
			f.sombra:SetAlpha(0.6 * ve)
			-- el primer número brota; los demás laten
			numerar(math.max(0.05, nuevo and 1 + 0.35 * math.sin(math.pi * t) or t < 0.6 and 1.25 * A.suave(t / 0.6) or 1.25 - 0.25 * A.suave((t - 0.6) / 0.4)))
			f.num.t:SetAlpha(nuevo and 1 or math.min(1, t / 0.4))
		end, function(q) return q end, espera or 0, function() f:Poner(nil, f.estado, numero) end)
	end
	-- la sacás: se levanta, se inclina y queda el redondel
	function f:Sacar()
		self:Parar()
		local habia = self.pin:IsShown()
		self:Poner(nil, nil)
		if not habia or not A.Prendido() or not self:IsVisible() then return end
		self.pin:Show()
		self.sombra:Show()
		A.Ir(self, 0.24, function(t)
			f:Medir(1 + 0.2 * t, t, -14 * t)
			f.pin:SetAlpha(1 - t * t)
			f.sombra:SetAlpha(0.5 * (1 - t))
			f.hueco:Show()
			f.hueco:SetAlpha(0.75 * t)
		end, function(q) return q end, 0, function()
			f.hueco:SetAlpha(0.75)
			f:Poner(nil, f.estado)
		end)
	end
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	f:HookScript("OnHide", function(self)
		if not A.Moviendo(self) then return end
		self:Parar()
		self.hueco:SetAlpha(0.75)
		self:Poner(nil, self.estado)
	end)
	f:Poner(nil, nil)
	return f
end
-- La chinche de una lista. Llevar(lugar): qué marca; sin lugar no se ve. Un clic la manda volando al pie y la deja clavada; otro la saca.
function Z.sellar(p, x, y, tam)
	local f = Z.chinche(p, x, y, tam or 28)
	function f:Llevar(l)
		l = conMapa(l)
		if self.l and l and not mismoLugar(self.l, l) or not l then self:Parar() end
		self.l = l
		self:SetShown(l ~= nil)
		if not l then return end
		local m = K.Buscar(l)
		self:Poner(l.icono, m and (m.hecha and "hecha" or "puesta") or nil)
	end
	f:SetScript("OnEnter", function(self)
		local l = self.l
		if not l then return end
		local m = K.Buscar(l)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(m and (m.hecha and "Hecho" or "Está en tus marcas") or "Marcar en el mapa")
		G.CL((l.quien and l.quien .. ", " or "") .. (l.zona or "") .. ".", 1, 1, 1, true)
		G.CL(not m and "Clic: guardarlo en \"Mis marcas\"." or m.hecha and "Mañana se borra sola." or "Clic: sacarla.", 0.6, 0.9, 0.6)
		GameTooltip:Show()
	end)
	f:SetScript("OnClick", function(self)
		local l = self.l
		if not l then return end
		GameTooltip:Hide()
		K.Volar(not K.Buscar(l) and self)
		if K.Alternar(l) then
			Z.sonar("sello")
			self:Clavar(nil, 0.4) -- la que se fue volando; acá aparece otra, ya clavada
		else
			Z.sonar("quiebra")
			self:Sacar()
		end
		L.Refrescar(true)
	end)
	f:Hide()
	return f
end

-- El camino de puntos, de vos a la marca que seguís. En "p", con las dos puntas en píxeles desde arriba a la izquierda. T guarda los puntos
function K.Camino(p, T, x1, y1, x2, y2, paso, tam, r)
	local n = 0
	if x1 then
		local dx, dy = x2 - x1, y2 - y1
		local l = math.sqrt(dx * dx + dy * dy)
		local desde, fin = r * 0.7, l - r
		paso = math.max(paso, (fin - desde) / 60)
		for d = desde, fin, paso do
			n = n + 1
			local t = T[n]
			if not t then
				t = Z.pieza(p, "disco", tam, "ARTWORK")
				T[n] = t
			end
			t:SetSize(tam, tam)
			t:ClearAllPoints()
			t:SetPoint("CENTER", p, "TOPLEFT", x1 + dx * d / l, -(y1 + dy * d / l))
			t:Show()
		end
	end
	for k = n + 1, #T do T[k]:Hide() end
end

-- ---- el sello del pie: siempre a la vista, con cuántas te quedan. Un clic abre la hoja; otro vuelve adonde estabas
local pie, vuelo
-- Al marcar, una copia del sello vuela del renglón al pie. Hasta que llega, el pie sigue contando las de antes. Sin "desde", se corta el vuelo.
function K.Volar(desde)
	if vuelo then A.Cortar(vuelo) vuelo:Hide() vuelo.va = nil end
	if not (desde and pie and A.Prendido() and desde:IsVisible() and pie:IsVisible()) then return end
	local libro = pie:GetParent()
	if not vuelo then
		vuelo = Z.chinche(libro, 0, 0, 34)
		vuelo:EnableMouse(false)
		vuelo:SetFrameLevel(libro:GetFrameLevel() + 60)
		-- si el libro se cierra en el medio, la marca igual queda contada
		vuelo:HookScript("OnHide", function(self)
			if not self.va then return end
			A.Cortar(self)
			self.va = nil
			K.PonerPie()
		end)
	end
	local function donde(f) -- el centro, en las medidas del libro
		local x, y = f:GetCenter()
		local e = f:GetEffectiveScale() / libro:GetEffectiveScale()
		return x * e - libro:GetLeft(), y * e - libro:GetTop()
	end
	local x1, y1 = donde(desde)
	local x2, y2 = donde(pie)
	local sube = math.max(y1, y2) + 34 -- la curva: primero se levanta de la hoja, después baja al pie
	local xm = x1 + (x2 - x1) * 0.45
	local t1 = desde:GetWidth() / 34
	vuelo:Poner(nil, "puesta")
	vuelo.va = true
	vuelo:Show()
	A.Ir(vuelo, 0.6, function(t)
		local u = 1 - t
		vuelo:ClearAllPoints()
		vuelo:SetPoint("CENTER", libro, "TOPLEFT", u * u * x1 + 2 * u * t * xm + t * t * x2, u * u * y1 + 2 * u * t * sube + t * t * y2)
		-- se despega inclinada hacia atrás, se endereza al otro lado y llega derecha
		vuelo:Medir((t1 + (1 - t1) * t) * (1 + 0.4 * math.sin(math.pi * t)), math.min(1, t / 0.2, (1 - t) / 0.15), 16 * math.sin(2 * math.pi * t) * (1 - 0.3 * t))
	end, A.suave, 0, function()
		vuelo.va = nil
		vuelo:Hide()
		K.PonerPie(true)
	end)
end
function K.HacerPie(libro, x, y)
	pie = Z.chinche(libro, x, y, 34, "C8A860")
	pie:SetFrameLevel(libro:GetFrameLevel() + 14)
	-- el nombre al lado, para que se sepa adónde vuelan
	local t = Z.sombra(texto(libro, 12, "FFD100", "RIGHT", 100))
	t:SetPoint("RIGHT", pie, "LEFT", -5, 0)
	t:SetText(PAGINA)
	pie:SetScript("OnEnter", function(self)
		local n = K.Cuantas()
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		G.CT(PAGINA)
		G.CL(n == 0 and "Todavía no marcaste ningún lugar." or n == 1 and "Un lugar para ir." or n .. " lugares para ir.", 1, 1, 1)
		GameTooltip:Show()
	end)
	local antes
	pie:SetScript("OnClick", function()
		GameTooltip:Hide()
		Z.sonar("boton")
		if G.Mapa.Tema() and L.Actual() == PAGINA then return G.Mapa.MisMarcas() end
		if L.Actual() == PAGINA then return L.Ir(antes or "Inicio") end
		antes = L.Actual()
		G.Mapa.MisMarcas()
		L.Ir(PAGINA)
	end)
	K.PonerPie()
end
local cuantas
function K.PonerPie(llego)
	if not pie or vuelo and vuelo.va then return end
	local n = K.Cuantas()
	if cuantas and n > cuantas and pie:IsVisible() then pie:Clavar(n, 0, llego)
	elseif n > 0 then pie:Poner(nil, "puesta", n)
	elseif cuantas and cuantas > 0 then pie:Sacar()
	else pie:Poner(nil, nil) end
	cuantas = n
end
