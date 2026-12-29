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
local function hasta(m, yo)
	if not (yo and yo[1]) then return end
	local c, n, o = enElMundo(m.mapa, m.x, m.y)
	if c ~= yo[1] then return end
	return math.sqrt((n - yo[2]) ^ 2 + (o - yo[3]) ^ 2), math.atan2(o - yo[3], n - yo[2])
end
local function miLugar()
	local m, x, y = K.Yo()
	return m and { enElMundo(m, x, y) } or nil
end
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
	sigue = sigue or T[1] and not T[1].m.hecha and T[1] or nil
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

-- ---- la flecha del propio juego sigue a la elegida o, si no elegiste, a la más cercana. El juego guarda un solo punto: si pusiste uno vos, no se toca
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
			if si and K.mira == m then K.mira = nil end -- la hoja pasa a la que sigue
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
	guiar()
	K.Cambio()
end
function K.Elegir(m)
	for _, x in ipairs(todas()) do x.elegida = nil end
	m.elegida = true
	guiar(true)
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
	if r.sabida or r.src ~= "T" and r.src ~= "V" then return end
	local l = G.Lugar(r.src == "V" and r.viaje and r.viaje.lugar or r.maestro or r.texto)
	if not l then return end
	if l.quien then l.quien = l.quien:gsub("^[Pp]robá con ", "") end
	l.icono = Z.iconoReceta(r)
	local gratis = r.txt:find("Viene con la profesión")
	return K.Que(l, "r:" .. r.rid, r.src == "T" and "aprender" or "comprar", r.es, r.src == "V" and r.viaje and r.viaje.npc or not gratis and r.precio or nil)
end

-- ---- el sello: un redondel de tinta que, al tocarlo, se vuelve lacre con el dibujo de lo que hay ahí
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
-- El sello de una lista. Llevar(lugar): qué marca; sin lugar no se ve. Un clic la pone, otro la saca.
function Z.sellar(p, x, y, tam)
	local f = Z.lacre(p, x, y, tam or 28)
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
		if m then G.CL(m.hecha and "Mañana se borra sola." or "Clic: sacarla.", 0.6, 0.9, 0.6) end
		GameTooltip:Show()
	end)
	f:SetScript("OnClick", function(self)
		local l = self.l
		if not l then return end
		GameTooltip:Hide()
		if K.Alternar(l) then
			Z.sonar("sello")
			self:Caer(l.icono)
		else
			Z.sonar("quiebra")
			self:Quebrar()
		end
		L.Refrescar(true)
	end)
	f:Hide()
	return f
end

-- ---- el dibujo de una zona, como en el mapa del juego: el papel y encima lo que ya descubriste. Poner(mapa)
function Z.mapita(p, x, y, ancho)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetClipsChildren(true)
	local c = CreateFrame("Frame", nil, f) -- el lienzo, del tamaño que ocupe la zona
	c:SetPoint("TOPLEFT")
	f.lienzo, f.t = c, {}
	local n
	local function losa(archivo, a, b, w, h, u, v, capa)
		n = n + 1
		local t = f.t[n] or c:CreateTexture(nil, "BACKGROUND")
		f.t[n] = t
		t:SetDrawLayer(capa)
		t:SetTexture(archivo)
		t:SetTexCoord(0, u, 0, v)
		t.losa = { a, b, w, h }
		t:Show()
	end
	-- cambia de tamaño sin volver a pedir los dibujos
	function f:Medir(w)
		local e = w / (self.mide or 1002)
		self:SetSize(w, (self.sube or 668) * e)
		c:SetSize(w, (self.sube or 668) * e)
		for k = 1, n or 0 do
			local q = self.t[k].losa
			Z.poner(self.t[k], q[1] * e, q[2] * e, q[3] * e, q[4] * e)
		end
	end
	function f:Poner(mapa, w)
		if mapa ~= self.mapa then
			self.mapa, n = mapa, 0
			local ok, l = pcall(function() return C_Map.GetMapArtLayers(mapa)[1] end)
			local ok2, T = pcall(C_Map.GetMapArtLayerTextures, mapa, 1)
			if ok and l and ok2 and T then
				self.mide, self.sube = l.layerWidth, l.layerHeight
				local cols = math.ceil(l.layerWidth / l.tileWidth)
				for k, a in ipairs(T) do losa(a, (k - 1) % cols * l.tileWidth, math.floor((k - 1) / cols) * l.tileHeight, l.tileWidth, l.tileHeight, 1, 1, "BACKGROUND") end
				local ok3, E = pcall(function() return C_MapExplorationInfo.GetExploredMapTextures(mapa) end)
				local function parte(k, veces, todo, lado) -- la última losa de cada fila viene cortada a la potencia de dos que la contiene
					if k < veces then return lado, 1 end
					local q, de = todo % lado, 16
					if q == 0 then return lado, 1 end
					while de < q do de = de * 2 end
					return q, q / de
				end
				for _, e in ipairs(ok3 and E or {}) do
					local cx, cy = math.ceil(e.textureWidth / l.tileWidth), math.ceil(e.textureHeight / l.tileHeight)
					for j = 1, cy do for i = 1, cx do
						local w1, u = parte(i, cx, e.textureWidth, l.tileWidth)
						local h1, v = parte(j, cy, e.textureHeight, l.tileHeight)
						losa(e.fileDataIDs[(j - 1) * cx + i], e.offsetX + (i - 1) * l.tileWidth, e.offsetY + (j - 1) * l.tileHeight, w1, h1, u, v, "BORDER")
					end end
				end
			end
			for k = n + 1, #self.t do self.t[k]:Hide() end
		end
		self:Medir(w or ancho)
		return n > 0
	end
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

-- ---- la hoja "Mis marcas"
local FILAS, ALTO = 8, 57
local MAPITA = 446
local function hacer(p)
	Z.titulo(p, M, PAGINA)
	p.orden = en(p, M + 200, 21, 12, Z.SUAVE, "RIGHT", H - 200)
	p.f = {}
	for k = 1, FILAS do
		local f = renglon(p, k, M, 48 + (k - 1) * ALTO, H, ALTO - 1)
		f.s = Z.lacre(f, 30, 28, 42)
		f.s:EnableMouse(false)
		f.t = en(f, 60, 9, 15, Z.TINTA, "LEFT", 280)
		f.d = en(f, 60, 31, 12, Z.SUAVE, "LEFT", 280)
		f.raya = Z.color(f, "OVERLAY", Z.SUAVE, 0.8)
		f.raya:SetHeight(1)
		f.raya:SetPoint("TOPLEFT", 60, -18)
		f.m = en(f, H - 128, 9, 14, Z.VINO, "RIGHT", 98)
		f.z = en(f, H - 168, 32, 11, Z.SUAVE, "RIGHT", 160)
		f.flecha = Z.imagen(f, Z.ARTE .. "Flecha.tga", "ARTWORK")
		f.flecha:SetSize(17, 17)
		f.flecha:SetPoint("CENTER", f, "TOPLEFT", H - 16, -17)
		f.flecha:SetVertexColor(Z.hex(Z.VINO))
		f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		f:SetScript("OnClick", function(self, tecla)
			if tecla == "RightButton" then
				Z.sonar("quiebra")
				K.Sacar(self.m_)
			elseif not self.m_.hecha then K.Elegir(self.m_) end
			K.mira = tecla ~= "RightButton" and self.m_ or nil
			L.Refrescar()
		end)
		p.f[k] = f
	end
	p.barra = Z.bajar(p, M + H + 4, 48, FILAS * ALTO, function() L.Refrescar() end)
	Z.rueda(p, p.barra, nil)
	-- sin marcas: cómo se hace una, con el dibujo que hay que buscar
	local v = CreateFrame("Frame", nil, p)
	v:SetPoint("TOPLEFT", M, -130)
	v:SetSize(H, 200)
	v.hueco = Z.pieza(v, "hueco", 74)
	v.hueco:SetPoint("CENTER", v, "TOPLEFT", H / 2 - 70, -50)
	v.hueco:SetVertexColor(Z.hex("6A4418"))
	v.fl = Z.imagen(v, Z.ARTE .. "Flecha.tga", "ARTWORK")
	v.fl:SetSize(26, 26)
	v.fl:SetPoint("CENTER", v, "TOPLEFT", H / 2, -50)
	v.fl:SetRotation(-math.pi / 2)
	v.fl:SetVertexColor(Z.hex(Z.SUAVE))
	v.s = Z.lacre(v, H / 2 + 70, 50, 74)
	v.s:EnableMouse(false)
	v.s:Poner("Interface\\Icons\\INV_Scroll_03", "puesta")
	en(v, 0, 112, 15, Z.TINTA, "CENTER", H):SetText("Tocá este círculo donde lo veas")
	en(v, 0, 136, 12, Z.SUAVE, "CENTER", H):SetText("En recetas, instructores, misiones y vendedores.")
	p.vacia = v

	-- la derecha: el mapa de la zona, y la elegida
	p.zona = Z.titulo(p, D, "")
	p.plato = Z.marco(p, D, 48, H, MAPITA * 668 / 1002 + 4, "1A0F06", 0.9, "B08A48")
	p.mapa = Z.mapita(p.plato, 2, 2, MAPITA)
	p.capa = CreateFrame("Frame", nil, p.plato)
	p.capa:SetPoint("TOPLEFT", 2, -2)
	p.capa:SetFrameLevel(p.mapa:GetFrameLevel() + 4)
	p.camino, p.sellos = {}, {}
	p.yo = Z.imagen(p.capa, "Interface\\WorldMap\\WorldMapArrow", "OVERLAY")
	p.yo:SetSize(26, 26)
	local q = CreateFrame("Frame", nil, p)
	q:SetPoint("TOPLEFT", D, -360)
	q:SetSize(H, 140)
	p.q = q
	q.s = Z.lacre(q, 28, 34, 48)
	q.s:EnableMouse(false)
	q.t = en(q, 66, 12, 17, Z.VINO, "LEFT", H - 66, nil, true)
	q.d = en(q, 66, 37, 13, Z.TINTA, "LEFT", H - 66)
	q.c = Z.campo(q, 66, 11, 250, 22, 40)
	Z.ayuda(q.c, "Nombre de tu marca", "Escribí para qué es y apretá Entrar.")
	q.c:HookScript("OnEditFocusLost", function(self)
		local m, s = p.ve, strtrim(self:GetText() or "")
		if m and not m.clave then m.t = s ~= "" and s or nil end
		L.Refrescar(true)
	end)
	q.ver = Z.boton(q, 0, 76, 150, 25, "Ver en el mapa", nil, function() if p.ve then G.VerEnMapa(p.ve) end end, 12)
	q.sacar = Z.boton(q, 160, 76, 100, 25, "Sacar", nil, function()
		Z.sonar("quiebra")
		local m = p.ve
		p.ve, K.mira = nil, nil
		q.s:Quebrar()
		K.Sacar(m)
		L.Refrescar()
	end, 12)
	p.pista = en(p, D, 478, 12, Z.SUAVE, "LEFT", H)
	p.pista:SetText("En el mapa, Alt + clic deja una marca donde quieras.")
	-- mientras la mirás, las distancias te siguen
	local va = 0
	p:HookScript("OnUpdate", function(_, dt)
		va = va + dt
		if va < 1 then return end
		va = 0
		if L.Actual() == PAGINA and not L.PasandoHoja() then p.Distancias() end
	end)
	function p.Distancias()
		local yo = miLugar()
		for _, f in ipairs(p.f) do if f:IsShown() and f.m_ and not f.m_.hecha then
			local d, giro = hasta(f.m_, yo)
			f.m:SetText(d and K.Metros(d) or "")
			f.flecha:SetShown(d ~= nil)
			if d then f.flecha:SetRotation(giro) end
		end end
	end
end
local function refrescar(p)
	local T, sigue = K.Lista()
	local ve = sigue and sigue.m
	for _, e in ipairs(T) do if e.m == K.mira then ve = e.m end end
	ve = ve or T[1] and T[1].m
	p.ve = ve
	p.orden:SetText(#T > 1 and "La más cercana, primero" or "")
	p.vacia:SetShown(#T == 0)
	local desde = p.barra.ajustar(#T, FILAS)
	for k, f in ipairs(p.f) do
		local e = T[desde + k]
		f:SetShown(e ~= nil)
		if e then
			local m = e.m
			f.m_ = m
			f:marcar(m == ve)
			f.s:Poner(m.icono, m.hecha and "hecha" or "puesta", e.n)
			Z.nombre(f.t, K.Nombre(m), 15)
			f.t:SetTextColor(Z.hex(m.hecha and Z.SUAVE or Z.TINTA))
			f.raya:SetShown(m.hecha ~= nil)
			f.raya:SetWidth(math.max(10, math.min(280, f.t:GetStringWidth())))
			local para = K.Para(m)
			local quien = m.t and m.quien
			f.d.ancho = 210
			f.d:SetWidth(210)
			Z.mejor(f.d, quien and para .. " · " .. quien or para, para)
			f.d:SetTextColor(Z.hex(m.hecha and Z.VERDE or Z.SUAVE))
			f.m:SetText("")
			f.z:SetText(m.hecha and "" or G.NombreMapa(m.mapa))
			f.flecha:Hide()
			f.nombre = K.Nombre(m)
			f.notas = { (m.quien and m.quien .. ", " or "") .. G.NombreMapa(m.mapa) .. string.format(" (%.0f, %.0f).", m.x, m.y), m.hecha and "Mañana se borra sola." or "Clic: seguirla con la flecha.", "Clic derecho: sacarla." }
		end
	end
	p.Distancias()
	-- el mapa de la zona de la elegida; sin marcas, el de donde estás
	local mapa = ve and ve.mapa or (K.Yo())
	p.zona:SetText(mapa and G.NombreMapa(mapa) or "Tu mapa")
	local hay = mapa and p.mapa:Poner(mapa)
	p.plato:SetShown(mapa ~= nil)
	local w, h = p.mapa:GetWidth(), p.mapa:GetHeight()
	p.capa:SetSize(w, h)
	p.plato:SetHeight(h + 4)
	local n, vistos = 0, {}
	for k = #T, 1, -1 do
		local e = T[k]
		if e.m.mapa == mapa and not (e.n and vistos[e.n]) then
			if e.n then vistos[e.n] = true end
			n = n + 1
			local s = p.sellos[n]
			if not s then
				s = Z.lacre(p.capa, 0, 0, 30)
				s:EnableMouse(false)
				p.sellos[n] = s
			end
			s:ClearAllPoints()
			s:SetPoint("CENTER", p.capa, "TOPLEFT", w * e.m.x / 100, -h * e.m.y / 100)
			s:SetFrameLevel(p.capa:GetFrameLevel() + 2 + (e.sigue and 20 or n % 10))
			s:Poner(e.m.icono, e.m.hecha and "hecha" or "puesta", e.n, e.sigue)
			s:Show()
		end
	end
	for k = n + 1, #p.sellos do p.sellos[k]:Hide() end
	local m, x, y = K.Yo()
	local aca = m == mapa and hay
	p.yo:SetShown(aca or false)
	if aca then
		p.yo:SetPoint("CENTER", p.capa, "TOPLEFT", w * x / 100, -h * y / 100)
		local bien, giro = pcall(GetPlayerFacing or error)
		giro = bien and G.Juego.visible(giro)
		if giro then p.yo:SetRotation(giro) end
	end
	local si = aca and sigue and sigue.m.mapa == mapa
	K.Camino(p.capa, p.camino, si and w * x / 100, si and h * y / 100, si and w * sigue.m.x / 100, si and h * sigue.m.y / 100, 10, 5, 18)
	local q = p.q
	q:SetShown(ve ~= nil)
	p.pista:SetPoint("TOPLEFT", D, -(ve and 478 or h + 66))
	if not ve then return end
	local libre = not ve.clave and not ve.quien
	q.s:Poner(ve.icono, ve.hecha and "hecha" or "puesta")
	q.t:SetShown(not libre)
	q.c:SetShown(libre)
	if libre and not q.c:HasFocus() then q.c:SetText(ve.t or "Tu marca") end
	Z.nombre(q.t, K.Nombre(ve), 17)
	local sitio = string.format("(%.0f, %.0f)", ve.x, ve.y)
	local para = K.Para(ve)
	q.d:SetText(para == sitio and para or para .. (ve.t and ve.quien and " · " .. ve.quien or "") .. " " .. sitio)
	q.ver:Estado(ve.hecha and "B9A67C" or nil)
	q.ver:EnableMouse(not ve.hecha)
end
L.Pagina(PAGINA, hacer, refrescar)

-- ---- el sello del pie: siempre a la vista, con cuántas te quedan. Un clic abre la hoja; otro vuelve adonde estabas
local pie
function K.HacerPie(libro, x, y)
	pie = Z.lacre(libro, x, y, 34, "C8A860")
	pie:SetFrameLevel(libro:GetFrameLevel() + 14)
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
		if L.Actual() == PAGINA then return L.Ir(antes or "Inicio") end
		antes = L.Actual()
		L.Ir(PAGINA)
	end)
	K.PonerPie()
end
local cuantas
function K.PonerPie()
	if not pie then return end
	local n = K.Cuantas()
	local dibujo = "Interface\\Icons\\INV_Misc_Map_01"
	if cuantas and n > cuantas and pie:IsVisible() then pie:Caer(dibujo, n)
	elseif n > 0 then pie:Poner(dibujo, "puesta", n)
	else pie:Poner(nil, nil) end
	cuantas = n
end
