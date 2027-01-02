-- Las piezas con las que se arma cada página: textos, botones, listas, casilleros. Todas usan el arte y la letra del propio juego.
local _, G = ...
local Z = {}
G.Piezas_ = Z
local A = G.Animar

local ARTE = "Interface\\AddOns\\GrimorioDeOro\\Arte\\"
Z.ARTE = ARTE
Z.ANCHO, Z.ALTO, Z.ARRIBA, Z.COSTADO = 1172, 713, 110, 42 -- ARRIBA y COSTADO: donde empieza la página
Z.MARGEN, Z.HOJA = 64, 450 -- ancho útil de cada página; en el margen va la esquina doblada
Z.DERECHA = Z.ANCHO - 2 * Z.COSTADO - Z.MARGEN - Z.HOJA
Z.TINTA, Z.VINO, Z.SUAVE, Z.VERDE, Z.ORO = "2B1A0A", "4F1404", "4E3416", "17480C", "FFD100"
local TINTA, VINO, SUAVE, HOJA = Z.TINTA, Z.VINO, Z.SUAVE, Z.HOJA
Z.ACCIONES = { "Subasta", "Fabricar", "Para profesiones", "Al vendedor", "Aprender", "Usar", "Guardar", "No vale la pena" }
Z.COLOR = { ["Subasta"] = "2F8A36", ["Fabricar"] = "C06A10", ["Para profesiones"] = "A83A80", ["Al vendedor"] = "2A6CB8", ["Aprender"] = "7E44B8", ["Usar"] = "1F8080", ["Guardar"] = "7A6038", ["No vale la pena"] = "6A6A6A" }
Z.CARTEL = { ["Subila ya"] = "2F8A36", ["De a poco"] = "2A6CB8", ["Esperá"] = "C06A10", ["Jugando"] = "7E44B8", ["Pasá de rango"] = "A83020" }
Z.CALIDAD = { [0] = "6B6B6B", [2] = "1B5010", [3] = "0B4590", [4] = "5F2496", [5] = "9A4600" }

local function hex(h) return tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 end
Z.hex = hex

-- ---- sonidos del juego
local SONIDO = { boton = 856, soltar = 857, hoja = 836, abrir = 829, cerrar = 830, solapa = 841, elegir = 877, plata = 865, listo = 878, aprender = 11562, no = 17341, marca = 3175, sello = 838, quiebra = 1204 } -- no: el que usa el juego cuando rechaza un pedido; marca: el toque en el minimapa; sello: el de apoyar algo en la barra; quiebra: piedritas
local RESERVA = { aprender = 73919 } -- el de aprender una receta; si esta versión del juego no lo trae, el del aviso de receta nueva

-- El juego no deja sonar dos veces a la vez el mismo sonido: el segundo queda mudo. Por eso se corta el anterior y empieza de nuevo,
-- y si todavía no lo soltó, se vuelve a pedir enseguida.
local sonando, turno = {}, {}
-- el signo de abrir y cerrar del registro de misiones, para escribirlo adentro de un texto. El mismo en todo el libro
function Z.signo(abierto, tam) return "|TInterface\\Buttons\\UI-" .. (abierto and "Minus" or "Plus") .. "Button-Up:" .. (tam or 17) .. ":" .. (tam or 17) .. "|t" end
function Z.sonar(n)
	if not (G.DB and not G.DB.sinSonido and SONIDO[n]) then return end
	turno[n] = (turno[n] or 0) + 1
	local este, veces = turno[n], 0
	if sonando[n] then
		StopSound(sonando[n], 0)
		sonando[n] = nil
	end
	local function tocar()
		if turno[n] ~= este then return end
		local ok, cual = PlaySound(SONIDO[n], "SFX")
		if not ok and RESERVA[n] then ok, cual = PlaySound(RESERVA[n], "SFX") end
		if ok then sonando[n] = cual return end
		veces = veces + 1
		if veces <= 4 then C_Timer.After(0.04, tocar) else Z.mudos = (Z.mudos or 0) + 1 end
	end
	tocar()
end

-- ---- colores e imágenes
local function color(padre, capa, h, a)
	local t = padre:CreateTexture(nil, capa or "BACKGROUND")
	local r, g, b = hex(h)
	t.alfa = a
	t:SetColorTexture(r, g, b, a or 1)
	return t
end
local function pintar(t, h)
	local r, g, b = hex(h)
	if t.tenido then t:SetVertexColor(r, g, b) else t:SetColorTexture(r, g, b, t.alfa or 1) end
end
local function imagen(padre, archivo, capa, a, b, c, d)
	local t = padre:CreateTexture(nil, capa or "ARTWORK")
	t:SetTexture(archivo)
	if a then t:SetTexCoord(a, b, c, d) end
	return t
end
local function poner(t, x, y, ancho, alto)
	t:ClearAllPoints()
	t:SetPoint("TOPLEFT", x, -y)
	t:SetSize(ancho, alto)
	return t
end
Z.color, Z.pintar, Z.imagen, Z.poner = color, pintar, imagen, poner

-- ---- textos
local letras
local function letra(titulo)
	if not letras then
		letras = { cuerpo = GameFontNormal:GetFont() or STANDARD_TEXT_FONT, titulo = QuestTitleFont and QuestTitleFont:GetFont() or GameFontNormal:GetFont() or STANDARD_TEXT_FONT }
	end
	return titulo and letras.titulo or letras.cuerpo
end
Z.letra = letra
local juntos
-- Si no entra, se achica un poco: nunca queda cortado.
local function acomodar(t)
	if not t.ancho then return end
	local n = t.cuerpo
	t:SetFont(t.fuente, n, "")
	for _ = 1, n >= 16 and 8 or 5 do
		local pasa
		if t.renglones then pasa = t:IsTruncated() else pasa = (t:GetUnboundedStringWidth() or 0) > t.ancho + 0.5 end
		if not pasa or n <= 8 then return end
		n = n - 1
		t:SetFont(t.fuente, n, "")
	end
end
-- El juego puede cortar el renglón entre un número y su moneda, o al medio de unas coordenadas. Acá se decide dónde se corta:
-- "35" y su moneda van siempre juntos, y "(52.5, 41.5)" también. Si así no entra en los renglones que hay, queda como estaba.
local REGLA, CORTES, cuantos, APRETAR = nil, {}, 0, { 10, 22, 36 }
function juntos(t, s, menos)
	local ancho = t.ancho - (menos or 0)
	if not (s:find("%d|T") or s:find("%(%d[%d%.]*, ")) or s:find("\n") or (t:GetUnboundedStringWidth() or 0) <= t.ancho then return end
	local _, tam = t:GetFont()
	local clave = tam .. "|" .. ancho .. "|" .. t.renglones .. "|" .. s
	local r = CORTES[clave]
	if r == nil then
		if not REGLA then REGLA = UIParent:CreateFontString(nil, "OVERLAY") REGLA:Hide() end
		REGLA:SetFont(t.fuente, tam, "")
		local function mide(x) REGLA:SetText(x) return REGLA:GetUnboundedStringWidth() or 0 end
		local L, va = {}, nil
		for w in s:gsub("(%(%d[%d%.]*,) ", "%1\1"):gsub("(|t) (%d+|T)", "%1\1%2"):gmatch("%S+") do -- un monto entero tampoco se parte
			w = w:gsub("\1", " ")
			local prueba = va and va .. " " .. w or w
			if va and mide(prueba) > ancho - 1 then L[#L + 1], va = va, w else va = prueba end
		end
		L[#L + 1] = va
		r = #L <= t.renglones and table.concat(L, "\n")
		cuantos = cuantos + 1
		if cuantos > 600 then CORTES, cuantos = {}, 0 end
		CORTES[clave] = r
	end
	return r
end
local function texto(padre, tam, h, alinear, ancho, titulo)
	local t = padre:CreateFontString(nil, "OVERLAY")
	t.fuente, t.cuerpo, t.ancho = letra(titulo), tam, ancho
	t:SetFont(t.fuente, tam, "")
	t:SetTextColor(hex(h or TINTA))
	t:SetJustifyH(alinear or "LEFT")
	t:SetShadowOffset(0, 0)
	if ancho then
		t:SetWidth(ancho)
		t:SetWordWrap(false)
	end
	local escribir = t.SetText
	t.SetText = function(self, s)
		G.Idioma.Anotar(self, s)
		s = G.T(s)
		escribir(self, s)
		acomodar(self)
		local r = self.renglones and s and juntos(self, s)
		if r then
			escribir(self, r)
			-- el juego a veces corta un poco antes de lo que mide: se prueba con renglones más cortos, y si no entra, como estaba
			for _, menos in ipairs(APRETAR) do
				if not self:IsTruncated() then return end
				r = juntos(self, s, menos)
				escribir(self, r or s)
				if not r then return end
			end
			if self:IsTruncated() then escribir(self, s) end
		end
	end
	return t
end
-- texto claro sobre fondo oscuro, con la sombra de siempre
local function sombra(t)
	t:SetShadowOffset(1, -1)
	t:SetShadowColor(0, 0, 0, 1)
	return t
end
-- texto en su lugar; con lineas, se parte
local function en(p, x, y, tam, h, alinear, ancho, lineas, titulo)
	local t = texto(p, tam, h, alinear, ancho, titulo)
	t:SetPoint("TOPLEFT", x, -y)
	if lineas then
		t.renglones = lineas
		t:SetWordWrap(true)
		t:SetMaxLines(lineas)
		t:SetJustifyV("TOP")
	end
	return t
end
Z.texto, Z.en, Z.sombra = texto, en, sombra
-- al medio del alto de su renglón, mida lo que mida la letra del juego
function Z.medio(t, x)
	t:ClearAllPoints()
	t:SetPoint("LEFT", x, 0)
	return t
end
-- Escribe la primera versión que entra sin achicar la letra; si ninguna entra, la última. Así una frase larga se dice más corta, no más chica.
function Z.mejor(t, ...)
	local n = select("#", ...)
	for k = 1, n do
		local s = select(k, ...)
		if s then
			t:SetText(s)
			if select(2, t:GetFont()) >= t.cuerpo - 1 and not (t.renglones and t:IsTruncated()) then return end
		end
	end
end
-- doble: si ni achicado dos puntos entra, va en dos renglones de letra 10 en vez de seguir achicándose
-- menor: hasta qué letra se achica en un renglón; dos: la letra cuando pasa a dos
function Z.nombre(t, s, tam, doble, menor, dos)
	t.cuerpo = tam or t.cuerpo
	if doble then
		t.renglones = nil
		t:SetWordWrap(false)
		t:SetText(s)
		if select(2, t:GetFont()) >= (menor or t.cuerpo - 3) then return end
		t.cuerpo, t.renglones = dos or 10, 2
		t:SetWordWrap(true)
		t:SetMaxLines(2)
	end
	t:SetText(s)
end
local function raya(padre, h, x, y, ancho, alto)
	local t = color(padre, "ARTWORK", h, 0.55)
	t:SetPoint("TOPLEFT", x, -y)
	t:SetSize(ancho, alto or 1)
	return t
end
Z.raya = raya

-- ---- marcos con el borde de los carteles del juego
local BORDE = { bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = false, edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } }
local OSCURO = { bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } }
local DIALOGO = { bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 } }
local function marco(p, x, y, ancho, alto, fondo, a, borde, tipo)
	local f = CreateFrame(tipo or "Frame", nil, p, "BackdropTemplate")
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(ancho, alto)
	f:SetBackdrop(BORDE)
	function f:Tenir(h, alfa, hb)
		local r, g, b = hex(h)
		self:SetBackdropColor(r, g, b, alfa or 1)
		r, g, b = hex(hb or "8A6A3A")
		self:SetBackdropBorderColor(r, g, b, 1)
	end
	f:Tenir(fondo or "FFF3D0", a or 0.45, borde)
	return f
end
Z.marco = marco
Z.DIALOGOS, Z.BARRAS, Z.LISTAS = {}, {}, {} -- todo lo que se abre, se baja o se despliega: lo recorre la autoprueba
function Z.dialogo(p, ancho, alto, oscuro)
	local f = CreateFrame("Frame", nil, p, "BackdropTemplate")
	f:SetSize(ancho, alto)
	f:SetBackdrop(oscuro and OSCURO or DIALOGO)
	if oscuro then
		f:SetBackdropColor(0.05, 0.04, 0.03, 0.97)
		f:SetBackdropBorderColor(0.75, 0.62, 0.35, 1)
	else
		-- el fondo del juego es medio transparente: abajo va uno liso para que no se mezcle con el libro
		local negro = f:CreateTexture(nil, "BACKGROUND", nil, -8)
		negro:SetTexture("Interface\\Buttons\\WHITE8X8")
		negro:SetVertexColor(0.04, 0.03, 0.025, 0.97)
		negro:SetPoint("TOPLEFT", 8, -8)
		negro:SetPoint("BOTTOMRIGHT", -8, 8)
	end
	f:EnableMouse(true)
	A.AlMostrar(f)
	table.insert(Z.DIALOGOS, f)
	return f
end

-- ícono con el borde de los casilleros
local function icono(padre, tam, x, y)
	local b = imagen(padre, "Interface\\Buttons\\UI-Quickslot2", "OVERLAY", 0.17, 0.83, 0.17, 0.83)
	b:SetSize(tam + 4, tam + 4)
	b:SetPoint("TOPLEFT", x - 2, -(y - 2))
	local t = padre:CreateTexture(nil, "ARTWORK")
	local m = math.max(0, 3.1 * (tam + 4) / 42.24 - 2) -- el marco crece con el ícono: en los grandes, el dibujo se mete un poco más para no asomar por las puntas
	t:SetSize(tam - 2 * m, tam - 2 * m)
	t:SetPoint("TOPLEFT", x + m, -(y + m))
	t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	t.borde = b
	hooksecurefunc(t, "SetShown", function(_, si) b:SetShown(si) end)
	return t
end
Z.icono = icono

-- Los materiales de una receta como los muestra el juego: el ícono de cada uno con la cantidad al lado. En rojo, si no te alcanza lo que tenés.
-- Al apuntar se ve el objeto, y con un clic se abre su ficha.
-- la luz del juego al apuntar: en un cuadrado o en algo largo
function Z.luz(b, largo, fuerza)
	local l = imagen(b, largo and "Interface\\QuestFrame\\UI-QuestTitleHighlight" or "Interface\\Buttons\\ButtonHilight-Square", "HIGHLIGHT")
	l:SetAllPoints()
	l:SetBlendMode("ADD")
	l:SetAlpha(fuerza or 1)
	return l
end
function Z.materiales(padre, x, y, n, paso)
	local F = {}
	for k = 1, n do
		local b = CreateFrame("Button", nil, padre)
		b:SetPoint("TOPLEFT", x + (k - 1) * paso, -y)
		b:SetSize(paso - 4, 18)
		b.i = icono(b, 16, 1, 1)
		Z.luz(b):SetAllPoints(b.i)
		b.t = texto(b, 12, "3A1A08", "LEFT", paso - 24)
		b.t:SetPoint("TOPLEFT", 21, -2)
		b:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetItemByID(self.id)
			G.CL("Necesitás " .. self.pide .. " cada vez. Tenés " .. self.hay .. ".", 1, 1, 1)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:SetScript("OnClick", function(self)
			Z.sonar("elegir")
			G.Libro.VerObjeto(self.id)
		end)
		F[k] = b
	end
	return function(M, hay)
		for k, b in ipairs(F) do
			local m = M and M[k]
			b:SetShown(m ~= nil)
			if m then
				b.id, b.pide, b.hay = m[1].id, m[2], hay(m[1].id)
				b.i:SetTexture(C_Item.GetItemIconByID(b.id))
				b.t:SetText(b.pide)
				b.t:SetTextColor(Z.hex(b.hay >= b.pide and "3A1A08" or "8F1A0A"))
			end
		end
	end
end

local function ayuda(f, titulo, detalle)
	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(titulo)
		if detalle then G.CL(detalle, 1, 1, 1, true) end
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
Z.ayuda = ayuda

-- barra de tres tramos del juego: los bordes no se estiran
local BARRA, BARRA_BORDE = "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar", "Interface\\PaperDollInfoFrame\\UI-Character-Skills-BarBorder"
-- fuera: cuánto se sale de cada lado (izquierda, arriba, derecha, abajo), para los dibujos que traen su sombra
local function tresTramos(f, archivo, capa, u1, u2, v1, v2, tapa, anchoTapa, fuera)
	local a, b, c, d = unpack(fuera or { 0, 0, 0, 0 })
	local L = { imagen(f, archivo, capa, u1, u1 + tapa, v1, v2), imagen(f, archivo, capa, u1 + tapa, u2 - tapa, v1, v2), imagen(f, archivo, capa, u2 - tapa, u2, v1, v2) }
	L[1]:SetPoint("TOPLEFT", -a, b)
	L[1]:SetPoint("BOTTOMLEFT", -a, -d)
	L[1]:SetWidth(anchoTapa)
	L[3]:SetPoint("TOPRIGHT", c, b)
	L[3]:SetPoint("BOTTOMRIGHT", c, -d)
	L[3]:SetWidth(anchoTapa)
	L[2]:SetPoint("TOPLEFT", anchoTapa - a, b)
	L[2]:SetPoint("BOTTOMRIGHT", c - anchoTapa, -d)
	return L
end
Z.tresTramos = tresTramos

-- un cartel de color con texto al medio: la barra de habilidades del juego, teñida
local function cartel(padre, x, y, ancho, alto, tam)
	local f = CreateFrame("Button", nil, padre)
	f:SetSize(ancho, alto)
	f:SetPoint("TOPLEFT", x, -y)
	f.fondo = imagen(f, BARRA, "BACKGROUND", 0, 1, 0.05, 0.95)
	f.fondo:SetPoint("TOPLEFT", 2, -2)
	f.fondo:SetPoint("BOTTOMRIGHT", -2, 3)
	f.fondo.tenido = true
	f.borde = tresTramos(f, BARRA_BORDE, "BORDER", 0.008, 0.99, 0.2, 0.8, 0.03, 6)
	f.t = sombra(texto(f, tam or 12, "FFFFFF", "CENTER", ancho - (ancho < 50 and 8 or 14)))
	f.t:SetPoint("CENTER", 0, 0.5)
	function f:Poner(t, h)
		self.t:SetText(t)
		if h then pintar(self.fondo, h) end
	end
	-- los que se tocan se iluminan al apuntarlos y se hunden al apretarlos
	local ponerScript = f.SetScript
	f.SetScript = function(self, k, fn)
		if k == "OnClick" and fn and not self.luz then
			self.luz = tresTramos(self, BARRA_BORDE .. "Highlight", "HIGHLIGHT", 0.008, 0.99, 0.2, 0.8, 0.03, 6)
			local l = imagen(self, "Interface\\Buttons\\UI-Panel-Button-YellowHighlight", "HIGHLIGHT", 0.03, 0.6, 0.1, 0.66)
			l:SetPoint("TOPLEFT", 3, -3)
			l:SetPoint("BOTTOMRIGHT", -3, 3)
			l:SetBlendMode("ADD")
			ponerScript(self, "OnMouseDown", function(s) s.t:SetPoint("CENTER", 1, -0.5) end)
			ponerScript(self, "OnMouseUp", function(s) s.t:SetPoint("CENTER", 0, 0.5) end)
		end
		return ponerScript(self, k, fn)
	end
	return f
end
Z.cartel = cartel

-- el botón rojo del juego. Poner(t, h): h verde lo deja apretado (elegido); h gris, apagado.
local APRETADO, APAGADO = { ["1C6B22"] = true, ["D4A017"] = true }, { ["B9A67C"] = true, ["CDB98C"] = true }
local BOTON = "Interface\\Buttons\\UI-Panel-Button-"
-- Dos altos y nada más: el normal y el chico, que es el que va adentro de un renglón. El que se pide solo dice cuál de los dos; queda centrado en el mismo lugar.
local NORMAL, CHICO = 25, 19
local function boton(p, x, y, ancho, alto, t, h, alTocar, tam)
	local va = alto > 20 and NORMAL or CHICO
	y, alto, tam = y + math.floor((alto - va) / 2), va, math.min(12, tam or 12)
	local b = CreateFrame("Button", nil, p)
	b:SetSize(ancho, alto)
	b:SetPoint("TOPLEFT", x, -y)
	local tapa = math.min(12, ancho / 3)
	b.tramos = tresTramos(b, BOTON .. "Up", "BACKGROUND", 0, 0.625, 0, 0.6875, 0.09, tapa)
	b.luz = tresTramos(b, BOTON .. "Highlight", "HIGHLIGHT", 0, 0.625, 0, 0.6875, 0.09, tapa)
	for _, l in ipairs(b.luz) do l:SetBlendMode("ADD") end
	b.t = sombra(texto(b, tam or 12, Z.ORO, "CENTER", ancho - (ancho < 50 and 10 or 16))) -- que las letras no toquen el marco
	b.t:SetPoint("CENTER", 0, 0.5)
	b.estado = "Up"
	local function dibujar(e)
		for _, l in ipairs(b.tramos) do l:SetTexture(BOTON .. e) end
		b.t:SetPoint("CENTER", (b.corre or 0) + (e == "Down" and 1 or 0), e == "Down" and -0.5 or 0.5)
	end
	function b:Poner(s, c)
		self.t:SetText(s)
		self:Estado(c)
	end
	function b:Estado(c)
		self.estado = APRETADO[c or ""] and "Down" or APAGADO[c or ""] and "Disabled" or "Up"
		self.t:SetTextColor(hex(self.estado == "Down" and "FFFFFF" or self.estado == "Disabled" and "9A9A9A" or Z.ORO))
		dibujar(self.estado)
		if self.estado == "Down" then self:LockHighlight() else self:UnlockHighlight() end
	end
	b.fondo = { SetColorTexture = function() end, SetVertexColor = function() end, tenido = true }
	b:SetScript("OnMouseDown", function(self) if self.estado ~= "Disabled" then dibujar("Down") end end)
	b:SetScript("OnMouseUp", function(self) dibujar(self.estado) end)
	b:SetScript("OnClick", function(self, tecla)
		Z.sonar("boton")
		if alTocar then alTocar(self, tecla) end
	end)
	b:Poner(t, h)
	return b
end
Z.boton = boton
-- El botón que lleva a un lugar: al mapa o a la página de esa mazmorra. Solo él lleva, no el renglón entero.
-- "Mapa" es igual en todo el libro: mismo tamaño y mismo sitio, y al lado la chinche si es un punto exacto (pedido del 1/1/2027).
function Z.botonIr(p, x, y)
	local b = boton(p, x, y, 78, 19, "", nil, function(self)
		if type(self.jefe) == "function" then self.jefe() elseif self.jefe then G.AbrirJefe(self.jefe) elseif self.lugar then G.VerEnMapa(self.lugar) end
	end, 11)
	b.i = b:CreateTexture(nil, "OVERLAY")
	b.i:SetSize(13, 13)
	-- dibujo: con cuál se marca en el mapa, según qué hay ahí
	function b:Llevar(lugar, jefe, dibujo)
		if lugar then lugar.icono = lugar.icono or dibujo or nil end
		self.lugar, self.jefe = lugar, jefe
		self:SetShown(lugar ~= nil or jefe ~= nil)
		if not (lugar or jefe) then return end
		local todo = lugar and lugar.recorrido
		self:Poner(jefe and "Mazmorra" or "Mapa") -- a un lugar, siempre la misma palabra; adónde lleva lo dice el cartel
		-- el remolino azul es el que usa el propio juego para las mazmorras
		if jefe and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("Dungeon") then self.i:SetAtlas("Dungeon", false)
		else
			self.i:SetTexture("Interface\\Icons\\INV_Misc_Bone_Skull_02")
			self.i:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		end
		self.i:SetSize(15, 15)
		-- un lugar exacto lleva al lado su sello, para dejarlo marcado sin abrir el mapa. Los dos ocupan lo mismo que el botón solo
		local sella = lugar and lugar.x and not (jefe or todo or lugar.zonas or lugar.territorios)
		if sella and not self.sello then
			self.sello = Z.sellar(self, 0, 0, 24)
			self.sello:ClearAllPoints()
			self.sello:SetPoint("LEFT", self, "RIGHT", 1, 0)
		end
		if self.sello then self.sello:Llevar(sella and lugar or nil) end
		local ancho = jefe and 92 or 53 -- crece hacia la izquierda: lo de al lado no se mueve
		self:SetWidth(ancho)
		self:ClearAllPoints()
		self:SetPoint("TOPLEFT", x + 78 - ancho - (jefe and 0 or 25), -(self.y or y))
		local w = math.ceil(self.t:GetUnboundedStringWidth())
		self.t:ClearAllPoints()
		self.t:SetWidth(w + 2)
		self.t.ancho = w + 2
		self.i:SetShown(jefe ~= nil)
		self.corre = jefe and 8 or 0 -- el lugar del ícono, también con el botón apretado
		self.t:SetPoint("CENTER", self.corre, 0.5)
		self.i:ClearAllPoints()
		self.i:SetPoint("RIGHT", self.t, "LEFT", -2, 0)
		Z.ayuda(self, jefe and "Ver la mazmorra" or "Ver en el mapa", type(jefe) == "function" and "Muestra esa mazmorra en el libro: sus jefes, su plano y sus misiones." or jefe and "Muestra a ese jefe y lo que suelta, en la página de esa mazmorra." or todo and "Muestra en el mapa todos los lugares, numerados en orden." or lugar.territorios and "Pinta las zonas donde sale." or lugar.zonas and lugar.zonas[1].n > 1 and "Pinta la parte de la zona donde está." or "Muestra el lugar.")
	end
	b:Hide()
	return b
end
-- de dónde sale algo, con el signo que usa el juego y su nombre: "!" una misión, el remolino celeste una mazmorra, el verde una banda. Se toca.
function Z.signoLugar(t, banda)
	local n = banda and "Raid" or "Dungeon"
	if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(n) then t:SetAtlas(n, false) else
		t:SetTexture("Interface\\MINIMAP\\" .. n)
		t:SetTexCoord(0, 1, 0, 1)
	end
end
function Z.placa(padre)
	local b = CreateFrame("Button", nil, padre)
	b:SetSize(100, 16)
	local borde, fondo = color(b, "BACKGROUND", "9A7638", 1), color(b, "BORDER", "2A1608", 1)
	borde:SetAllPoints()
	fondo:SetPoint("TOPLEFT", 1, -1)
	fondo:SetPoint("BOTTOMRIGHT", -1, 1)
	b.i = imagen(b, nil, "ARTWORK")
	b.i:SetSize(13, 13)
	b.i:SetPoint("LEFT", 3, 0)
	b.t = sombra(texto(b, 11, "FFD100", "LEFT", 300))
	b.t:SetPoint("LEFT", 18, 0.5)
	Z.luz(b, true, 0.8)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	-- cuánto ocupa escrita entera, sin achicar la letra
	function b:Mide(s)
		self.t.ancho = 600
		self.t:SetWidth(600)
		self.t:SetText(s)
		return math.ceil(self.t:GetUnboundedStringWidth()) + 25
	end
	-- que: mision, mazmorra o banda. max: lo que puede ocupar. Devuelve lo que ocupa
	function b:Poner(que, s, max, alTocar)
		if que == "mision" then
			self.i:SetTexture("Interface\\AddOns\\GrimorioDeOro\\Arte\\Mision.tga")
			self.i:SetTexCoord(0, 1, 0, 1)
		else Z.signoLugar(self.i, que == "banda") end
		self.t:SetTextColor(Z.hex(que == "mision" and "FFD100" or que == "banda" and "8CF08C" or "9ADCFF"))
		local chica = max < 30 -- solo el dibujo: el nombre lo dice al apuntarla
		self.t:SetShown(not chica)
		self.t.ancho = chica and 300 or max - 24
		self.t:SetWidth(self.t.ancho)
		self.t:SetText(s)
		local corto = s
		while not chica and select(2, self.t:GetFont()) < 10 and corto:find(" ") do -- un nombre larguísimo se corta en una palabra: entero lo dice al apuntarla
			corto = corto:gsub("%s+%S+$", "")
			self.t:SetText(corto .. "...")
		end
		local w = chica and 19 or math.min(max, math.ceil(self.t:GetUnboundedStringWidth()) + 25)
		self:SetWidth(w)
		self:SetScript("OnClick", function()
			Z.sonar("elegir")
			alTocar()
		end)
		Z.ayuda(self, s, que == "mision" and "Clic: ver todos los pasos y adónde ir." or "Clic: ver esa " .. (que == "banda" and "banda" or "mazmorra") .. " en el libro.")
		self:Show()
		return w
	end
	b:Hide()
	return b
end
-- botón cuadrado con una imagen del juego (flechas, más, menos, cerrar)
function Z.botonImagen(p, x, y, tam, archivo, alTocar, luz)
	local b = CreateFrame("Button", nil, p)
	b:SetSize(tam, tam)
	b:SetPoint("TOPLEFT", x, -y)
	b.i = imagen(b, archivo .. "-Up", "ARTWORK")
	b.i:SetAllPoints()
	local l = imagen(b, luz or "Interface\\Buttons\\UI-Common-MouseHilight", "HIGHLIGHT")
	l:SetAllPoints()
	l:SetBlendMode("ADD")
	b.anda = true
	function b:Activar(si)
		self.anda = si
		self.i:SetTexture(archivo .. (si and "-Up" or "-Disabled"))
		self:EnableMouse(si)
	end
	function b:Apretar(si) self.i:SetTexture(archivo .. (not self.anda and "-Disabled" or si and "-Down" or "-Up")) end
	b:SetScript("OnMouseDown", function(self) self:Apretar(true) end)
	b:SetScript("OnMouseUp", function(self) self:Apretar(false) end)
	if alTocar then b:SetScript("OnClick", alTocar) end
	return b
end

-- ---- un botón que se queda esperando una tecla, como en los controles del juego: Escape cancela y clic derecho la quita.
-- Con "clic", lo que espera son Ctrl, Mayús o Alt apretadas junto con un clic sobre el botón.
local MODIFICA = { LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true, LALT = true, RALT = true, LMETA = true, RMETA = true, UNKNOWN = true }
local function apretadas() return (IsControlKeyDown() and "ctrl" or "") .. (IsShiftKeyDown() and "may" or "") .. (IsAltKeyDown() and "alt" or "") end
local esperando
function Z.dejarTecla() if esperando then esperando() end end
function Z.tecla(p, x, y, ancho, leer, ponerla, nombre, clic, guia)
	local b
	local function decir()
		if guia then guia:SetText(b.espera and (clic and "Mantené Ctrl, Mayús o Alt, y hacé clic. Escape cancela." or "Apretá la tecla nueva. Escape cancela.") or "Clic para cambiar. Clic derecho para quitar.") end
	end
	local function dejar()
		b.espera, esperando = nil, nil
		b:EnableKeyboard(false)
		b:SetScript("OnUpdate", nil)
		b:refrescar()
	end
	b = boton(p, x, y, ancho, 25, "", nil, function(self, raton)
		if self.espera then
			local m = clic and raton == "LeftButton" and apretadas() or ""
			if clic and m == "" and raton == "LeftButton" then return end
			dejar()
			if m ~= "" then ponerla(m) end
			return
		end
		if raton == "RightButton" then return ponerla(nil) end
		if esperando then esperando() end
		self.espera, esperando = true, dejar
		self:EnableKeyboard(true)
		self:Poner(clic and "Teclas + clic..." or "Apretá una tecla...", "8E1B10")
		if clic then
			-- va mostrando lo que tenés apretado
			local antes = ""
			self:SetScript("OnUpdate", function(self)
				local m = apretadas()
				if m ~= antes then
					antes = m
					self.t:SetText(m == "" and "Teclas + clic..." or G.Idioma.Atajo(m))
				end
			end)
		end
		decir()
	end, 12)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:EnableKeyboard(false)
	b:SetScript("OnKeyDown", function(self, t)
		if not self.espera or MODIFICA[t] then return end
		if t == "ESCAPE" then return dejar() end
		if clic then return end
		dejar()
		ponerla((IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown() and "CTRL-" or "") .. (IsShiftKeyDown() and "SHIFT-" or "") .. t)
	end)
	b:SetScript("OnHide", function(self) if self.espera then dejar() end end)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(nombre)
		G.CL(clic and "Clic para cambiarlo: mantené las teclas que quieras y hacé clic otra vez. Escape cancela." or "Clic para cambiarla: apretá la tecla nueva, sola o con Ctrl, Mayús o Alt. Escape cancela.", 1, 1, 1, true)
		G.CL(clic and "Clic derecho para quitarlo." or "Clic derecho para quitarla.", 0.6, 0.9, 0.6, true)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	function b:refrescar()
		if self.espera then return end
		self:Poner(leer() or "Sin asignar", nil)
		decir()
	end
	return b
end

-- ---- casillero para tildar
function Z.casilla(p, x, y, t, leer, ponerlo, ancho, detalle)
	local b = CreateFrame("Button", nil, p)
	b:SetPoint("TOPLEFT", x, -y)
	b:SetSize(ancho or 220, 24)
	local f = imagen(b, "Interface\\Buttons\\UI-CheckBox-Up", "ARTWORK")
	poner(f, -4, 0, 26, 26)
	b.tilde = imagen(b, "Interface\\Buttons\\UI-CheckBox-Check", "OVERLAY")
	poner(b.tilde, -4, 0, 26, 26)
	local l = imagen(b, "Interface\\Buttons\\UI-CheckBox-Highlight", "HIGHLIGHT")
	poner(l, -4, 0, 26, 26)
	l:SetBlendMode("ADD")
	b:SetScript("OnMouseDown", function() f:SetTexture("Interface\\Buttons\\UI-CheckBox-Down") end)
	b:SetScript("OnMouseUp", function() f:SetTexture("Interface\\Buttons\\UI-CheckBox-Up") end)
	b.t = Z.medio(texto(b, 12, TINTA, "LEFT", (ancho or 220) - 26), 24)
	b.t:SetText(t)
	function b:refrescar() self.tilde:SetShown(leer() and true or false) end
	b:SetScript("OnClick", function(self)
		local v = not leer()
		Z.sonar(v and "boton" or "soltar")
		ponerlo(v)
		self:refrescar()
		if not v and A.Prendido() and not leer() then -- y se va de a poco
			b.tilde:Show()
			poner(b.tilde, -4, 0, 26, 26)
			A.Ir(b, 0.14, function(q) b.tilde:SetAlpha(1 - q) end, A.suave, nil, function()
				b:refrescar()
				b.tilde:SetAlpha(1)
			end)
		end
		-- el tilde cae en su lugar
		if v then A.Ir(b, 0.16, function(q)
			local m = 26 + 10 * (1 - q)
			poner(b.tilde, -4 - (m - 26) / 2, -(m - 26) / 2, m, m)
			b.tilde:SetAlpha(0.3 + 0.7 * q)
		end) end
	end)
	ayuda(b, t, detalle)
	b:refrescar()
	return b
end

-- ---- franjas, títulos y cuadros
function Z.titulo(p, x, t, y, tam)
	local a = texto(p, tam and tam + 2 or 25, VINO, "LEFT", HOJA, true)
	a:SetPoint("TOPLEFT", x, -(y or 10))
	a:SetText(t)
	-- la raya, como de pluma: firme al empezar y se va afinando. La de los títulos grandes es doble.
	local yl = (y or 12) + (tam and tam + 5 or 30) + 2
	Z.pluma(p, x, yl, HOJA, tam and 1 or 2)
	if not tam then Z.pluma(p, x, yl + 3, HOJA * 0.62, 1) end
	return a
end
-- el adorno de fin de página: el escudo de la facción del personaje, en tinta, entre las dos puntas de la filigrana del registro de misiones.
-- Para volver a la filigrana sola, como la usa el juego: ESCUDO = nil.
local ESCUDO = { -- archivo, recorte dentro de sus 64 píxeles, y alto en la página
	Alliance = { "Interface\\TargetingFrame\\UI-PVP-Alliance", 6, 34, 1, 40, 43 },
	Horde = { "Interface\\TargetingFrame\\UI-PVP-Horde", 1, 40, 1, 40, 41 },
}
Z.ALTO_ADORNO = 40
function Z.adorno(p, medio, y)
	local RAYA = "Interface\\QuestFrame\\UI-HorizontalBreak" -- la imagen es de 256 × 32
	local e, t = ESCUDO and ESCUDO[UnitFactionGroup("player") or ""], nil
	local lados = {}
	if e then
		t = imagen(p, e[1], "ARTWORK", e[2] / 64, e[3] / 64, e[4] / 64, e[5] / 64)
		t:SetSize(e[6] * (e[3] - e[2]) / (e[5] - e[4]), e[6])
		t:SetDesaturated(true)
		t:SetVertexColor(0.95, 0.68, 0.38, 0.9)
		local suave, fuerte = CreateColor(0.62, 0.42, 0.2, 0.15), CreateColor(0.62, 0.42, 0.2, 1)
		for k, u in ipairs({ { 20, 108 }, { 148, 236 } }) do
			local l = imagen(p, RAYA, "ARTWORK", u[1] / 256, u[2] / 256, 0, 1)
			l:SetSize(88, 32)
			l:SetPoint(k == 1 and "RIGHT" or "LEFT", t, k == 1 and "LEFT" or "RIGHT", k == 1 and -4 or 4, 0)
			l:SetGradient("HORIZONTAL", k == 1 and fuerte or suave, k == 1 and suave or fuerte)
			l.deAdorno = true
			lados[k] = l
		end
	else
		t = imagen(p, RAYA, "ARTWORK")
		t:SetSize(256, 32)
		t:SetVertexColor(0.62, 0.42, 0.2)
	end
	t.esAdorno = true
	function t:Apagar(v)
		self:SetAlpha(v)
		for _, l in ipairs(lados) do l:SetAlpha(v) end
	end
	local mostrar = t.SetShown
	function t:SetShown(si)
		mostrar(self, si)
		for _, l in ipairs(lados) do l:SetShown(si) end
	end
	function t:Ubicar(m, arriba)
		self:ClearAllPoints()
		self:SetPoint("TOP", p, "TOPLEFT", m, -arriba)
	end
	t:Ubicar(medio, y)
	return t
end
function Z.pluma(p, x, y, ancho, alto)
	local l = imagen(p, "Interface\\Buttons\\WHITE8X8", "ARTWORK")
	l:SetGradient("HORIZONTAL", CreateColor(0.42, 0.24, 0.08, 0.85), CreateColor(0.42, 0.24, 0.08, 0.12))
	return poner(l, x, y, ancho, alto)
end
function Z.caja(p, x, y, ancho, rotulo)
	local f = marco(p, x, y, ancho, 44)
	f.a = en(f, 8, 6, 11, SUAVE, "LEFT", ancho - 14)
	f.a:SetText(rotulo)
	f.v = en(f, 8, 21, 14, TINTA, "LEFT", ancho - 14)
	return f
end
-- lo que dice el libro debajo de un cartel: lo que es un dato, en crema; lo que se puede hacer, en el verde con que lo escribe el juego
function Z.notas(N)
	for _, l in ipairs(N or {}) do
		if l:find("^Clic") then G.CL(l, 0.6, 0.9, 0.6, true) else G.CL(l, 0.95, 0.89, 0.76, true) end
	end
end
-- renglón que se ilumina al pasar el mouse
local function renglon(p, k, x, y, ancho, alto)
	local f = CreateFrame("Button", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(ancho, alto)
	f.fondo = color(f, "BACKGROUND", k % 2 == 0 and "7A4E1C" or "FFF6DC", k % 2 == 0 and 0.10 or 0.22)
	f.fondo:SetAllPoints()
	-- al correr la lista, cada uno conserva su tono: la franja clara o la oscura viaja con lo que tiene escrito
	local oscura = k % 2 == 0
	local hoy = oscura
	function f.Corrido(n)
		local va = oscura
		if n % 2 == 1 then va = not va end
		if va == hoy then return end
		hoy = va
		local r, g, b = hex(va and "7A4E1C" or "FFF6DC")
		f.fondo:SetColorTexture(r, g, b, va and 0.10 or 0.22)
	end
	f.linea = raya(f, "6A4418", 0, alto - 1, ancho, 1)
	f.linea:SetAlpha(0.45)
	f.brillo = imagen(f, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "BORDER")
	f.brillo:SetBlendMode("ADD")
	f.brillo:SetAllPoints()
	f.brillo:SetAlpha(0)
	-- se enciende rápido y se apaga de a poco, como los renglones del registro de misiones
	local brillo = 0
	local function brillar(hasta, dura)
		if hasta == brillo and not A.Moviendo(f) then return end
		local desde = brillo
		A.Ir(f, dura, function(t)
			brillo = desde + (hasta - desde) * t
			f.brillo:SetAlpha(brillo)
		end)
	end
	f.Brillar = brillar -- para los renglones que escriben su propio cartel
	f.elegido = { color(f, "BACKGROUND", "FFD860", 0.42), raya(f, "8A5A10", 0, 0, ancho, 2), raya(f, "8A5A10", 0, alto - 2, ancho, 2), raya(f, "8A5A10", 0, 0, 2, alto), raya(f, "8A5A10", ancho - 2, 0, 2, alto) }
	-- el marco de la elegida va colgado de una guía: al elegir otra, viene deslizándose desde la anterior
	local guia = CreateFrame("Frame", nil, f)
	guia:EnableMouse(false)
	guia:SetPoint("TOPLEFT")
	guia:SetSize(1, 1)
	for k = 2, 5 do f.elegido[k]:SetPoint("TOPLEFT", guia, "TOPLEFT", k == 5 and ancho - 2 or 0, k == 3 and 2 - alto or 0) end
	f.elegido[1]:SetPoint("TOPLEFT", guia)
	f.elegido[1]:SetSize(ancho, alto)
	-- el renglón cambia de alto en las páginas que muestran lo mismo de varias formas
	function f:Alto(alto2, ancho2)
		self.linea:SetPoint("TOPLEFT", 0, -(alto2 - 1))
		self.linea:SetWidth(ancho2)
		local e = self.elegido
		e[1]:SetSize(ancho2, alto2)
		e[3]:SetPoint("TOPLEFT", guia, "TOPLEFT", 0, -(alto2 - 2))
		e[5]:SetPoint("TOPLEFT", guia, "TOPLEFT", ancho2 - 2, 0)
		for k = 2, 3 do e[k]:SetWidth(ancho2) e[k + 2]:SetHeight(alto2) end
	end
	-- al tocarlo, un destello corto
	f.destello = imagen(f, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "ARTWORK")
	f.destello:SetBlendMode("ADD")
	f.destello:SetAllPoints()
	f.destello:SetAlpha(0)
	function f:marcar(si)
		si = si and true or false
		local estaba = self.marcada
		self.marcada = si
		for _, t in ipairs(self.elegido) do t:SetShown(si) end
		if estaba == si then return end
		local q = p.elegida_ or {} -- cuál estaba elegida en esta página, y cuándo dejó de estarlo
		p.elegida_ = q
		if not si then
			if q.f == self then q.fue = GetTime() end
			return
		end
		local u = q.f
		local vale = u and u ~= self and (u.marcada or q.fue == GetTime())
		q.f, q.fue = self, nil
		A.Cortar(guia)
		guia:SetPoint("TOPLEFT")
		if not vale or G.Libro.seco or not (u:IsVisible() and self:IsVisible()) then return end
		local dx, dy = (u:GetLeft() or 0) - (self:GetLeft() or 0), (u:GetTop() or 0) - (self:GetTop() or 0)
		if math.abs(dx) > 4 then return end -- de otra lista
		A.Ir(guia, 0.16, function(t) guia:SetPoint("TOPLEFT", 0, dy * (1 - t)) end)
	end
	f:marcar(false)
	f:SetScript("OnEnter", function(self)
		brillar(1, 0.08)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		if self.pieza and self.id then
			G.Tooltip.Pieza(self, self.id, self.pieza)
			return GameTooltip:Show()
		end
		if self.link then GameTooltip:SetHyperlink(self.link) elseif self.id and self.id > 0 then GameTooltip:SetItemByID(self.id) elseif self.hechizo then GameTooltip:SetSpellByID(self.hechizo) elseif self.nombre then G.CT(self.nombre) else return end
		Z.notas(self.notas)
		if self.porque then G.CL("Clic derecho: ¿por qué este consejo?", 0.6, 0.9, 0.6, true) end
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function(self)
		brillar(0, 0.2)
		G.Tooltip.Soltar()
		GameTooltip:Hide()
	end)
	-- con clic derecho muestra en qué se basa el consejo
	function f:Explicar(fn)
		self.porque = fn
		self:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	end
	-- al tocarlo suena, y sigue haciendo lo que cada página le ponga
	local ponerScript = f.SetScript
	f.SetScript = function(self, k2, fn)
		if k2 == "OnClick" and fn then
			return ponerScript(self, k2, function(...)
				Z.sonar("elegir")
				local tecla = select(2, ...)
				if A.Prendido() then A.Ir(self.destello, 0.3, function(t) self.destello:SetAlpha(1 - t) end) end
				if self.porque and tecla == "RightButton" then
					GameTooltip:Hide()
					return self:porque()
				end
				fn(...)
			end)
		end
		return ponerScript(self, k2, fn)
	end
	return f
end
Z.renglon = renglon
-- un renglón con marco de puntas redondeadas: lo que se pinta o se enciende queda adentro del marco, y el recuadro de elegido lo hace el marco
function Z.enMarco(f)
	for _, t in ipairs({ f.fondo, f.brillo, f.destello, f.elegido[1] }) do
		t:ClearAllPoints()
		t:SetPoint("TOPLEFT", 3, -3)
		t:SetPoint("BOTTOMRIGHT", -3, 3)
	end
	for k = 2, 5 do f.elegido[k]:SetAlpha(0) end
end
-- cual: el dibujo de esa sección, como en los títulos de los libros del juego
function Z.tarjeta(p, x, y, cual, t, detalle, h)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(HOJA, 38)
	local fo = imagen(f, BARRA, "BACKGROUND", 0, 1, 0, 1)
	fo:SetPoint("TOPLEFT", 3, -3)
	fo:SetPoint("BOTTOMRIGHT", -3, 3)
	fo:SetVertexColor(hex(h))
	local b = marco(f, 0, 0, HOJA, 38, "000000", 0.12, "B08A48")
	f.icono = icono(b, 24, 9, 7)
	f.icono:SetTexture("Interface\\Icons\\" .. cual)
	f.t = sombra(en(b, 44, 4, 15, "FFFFFF", "LEFT", 270, nil, true))
	f.t:SetText(t)
	f.d = sombra(en(b, 44, 22, 11, "FFF0C8", "LEFT", 290))
	f.d:SetText(detalle)
	f.v = sombra(en(b, HOJA - 200, 11, 14, "FFFFFF", "RIGHT", 190))
	return f
end

-- barra de progreso: Poner(0 a 1), Mostrar
local function L_() return G.Libro end
Z.LLENAR = 0.55 -- lo que tarda en llenarse cualquier barra del libro
function Z.progreso(p, x, y, ancho, alto, h)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(ancho, alto)
	color(f, "BACKGROUND", "1A0F06", 0.75):SetAllPoints()
	local b = imagen(f, BARRA, "BORDER")
	b:SetPoint("TOPLEFT", 2, -2)
	b:SetHeight(alto - 4)
	b:SetVertexColor(hex(h))
	b.tenido = true
	tresTramos(f, BARRA_BORDE, "ARTWORK", 0.008, 0.99, 0.2, 0.8, 0.03, 6)
	f.t = sombra(texto(f, math.min(12, alto - 5), "FFFFFF", "CENTER", ancho - 10))
	f.t:SetPoint("CENTER", 0, 0.5)
	f.barra = b
	local chispa = imagen(f, "Interface\\CastingBar\\UI-CastingBar-Spark", "OVERLAY")
	chispa:SetBlendMode("ADD")
	chispa:SetSize(alto * 1.2, alto * 2)
	chispa:SetPoint("CENTER", b, "RIGHT", 0, 0)
	chispa:Hide()
	local va, meta = 0, nil
	local function dibujar(v)
		va = v
		b:SetShown(v > 0)
		b:SetWidth(math.max(1, (ancho - 4) * math.min(1, v)))
	end
	-- de: a quién mide la barra. Si es el mismo de antes, sube o baja hasta el valor nuevo; si es otro, cambia sin moverse.
	-- La primera vez que se ve la página, se llena desde cero.
	function f:Poner(v, t, de)
		self.t:SetText(t or "")
		local desde = L_().estrena and 0 or de ~= nil and de == self.de and va or nil
		self.de = de
		if v == meta and not L_().estrena then return end
		meta = v
		if not desde or not self:IsVisible() and not L_().estrena then
			A.Cortar(self)
			chispa:Hide()
			return dibujar(v)
		end
		A.Ir(self, Z.LLENAR, function(q)
			dibujar(desde + (v - desde) * q)
			chispa:SetShown(q > 0.02 and q < 0.97 and v > 0.02)
			chispa:SetAlpha(math.min(1, (1 - q) * 3))
		end, nil, L_().espera)
	end
	function f:Mostrar(si) self:SetShown(si) end
	return f
end

local renglonesDe, deslizar
-- ---- las listas se deslizan hasta su lugar. Los renglones no viajan de verdad: cada uno cambia de contenido y arranca donde ese contenido estaba.
-- Lo que hay en el lugar de una lista: { marco, x, y, transparencia }, de arriba hacia abajo.
function renglonesDe(p, barra, x, y, alto)
	local T = {}
	local function sumar(o)
		if o == barra or not o:IsShown() or o:GetNumPoints() ~= 1 then return end
		local a, de, b, dx, dy = o:GetPoint(1)
		if a ~= "TOPLEFT" or b ~= "TOPLEFT" or de ~= p and de ~= nil then return end
		if dx < x - Z.HOJA - 12 or dx >= x or -dy < y - 1 or -dy >= y + alto - 2 then return end
		T[#T + 1] = { o, dx, -dy, o:GetAlpha(), o:GetHeight() }
	end
	for _, o in ipairs({ p:GetChildren() }) do sumar(o) end
	for _, o in ipairs({ p:GetRegions() }) do sumar(o) end
	table.sort(T, function(a, b) if a[3] ~= b[3] then return a[3] < b[3] end return a[2] < b[2] end)
	-- las alturas distintas: dos en la misma línea cuentan una vez
	local L = {}
	for _, q in ipairs(T) do if q[5] > 20 and (#L == 0 or q[3] - L[#L] > 12) then L[#L + 1] = q[3] end end
	T.lineas = L
	return T
end
-- d: cuántos renglones pasó. falta: lo que le quedaba por recorrer al movimiento anterior: sigue desde ahí.
function deslizar(corre, antes, T, d, falta, y, alto)
	local V, N = antes.lineas, T.lineas
	local dy
	if d > 0 then dy = V[1 + d] and N[1] and V[1 + d] - N[1] else dy = V[1] and N[1 - d] and V[1] - N[1 - d] end
	dy = (dy or (d > 0 and 1 or -1) * alto * 0.4) + falta
	dy = math.max(-alto * 0.8, math.min(alto * 0.8, dy))
	local va = dy
	local function poner(cuanto)
		va = cuanto
		for k = #T, 1, -1 do
			local q = T[k]
			local o = q[1]
			-- si la página lo movió mientras tanto, manda la página
			local _, _, _, _, oy = o:GetPoint(1)
			if q[6] and math.abs((oy or 0) - q[6]) > 0.6 then
				o:SetAlpha(q[4])
				table.remove(T, k)
			else
				local ahora = q[3] + cuanto
				o:SetPoint("TOPLEFT", q[2], -ahora)
				q[6] = -ahora
				-- lo que asoma por arriba o por abajo se desvanece: no pisa el título ni el pie
				local fuera = math.max(0, y - ahora, ahora + q[5] - y - alto - 2)
				o:SetAlpha(q[4] * math.max(0, 1 - fuera / math.max(8, q[5] * 0.6)))
			end
		end
	end
	local function fin()
		poner(0)
		corre.parar = nil
	end
	corre.parar = function()
		local queda = va
		A.Cortar(corre)
		fin()
		return queda
	end
	A.Ir(corre, 0.15, function(t) poner(dy * (1 - t)) end, A.frena, nil, fin)
end
-- ---- barra para bajar, a la derecha de cada lista. n: primer renglón que se ve.
function Z.bajar(p, x, y, alto, alPasar)
	local h = { n = 1, total = 0, por = 1 }
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(16, alto)
	h.f = f
	color(f, "BACKGROUND", "1A0F06", 0.35):SetAllPoints()
	local corre = {} -- lo que se está deslizando
	-- ---- con h.Fluida, la lista corre de verdad: sin huecos ni frenadas entre un giro de la rueda y otro.
	-- salto: lo que mide un renglón, todos iguales. Después, las listas de renglones; la página pone uno más (o una fila más), el que entra mientras se mueve.
	local salto, filas
	function h.Fluida(mide, ...) salto, filas = mide, { ... } end
	local va, vel, puesto, T = nil, nil, nil, {}
	local function quieta() -- cada renglón a su lugar, antes de volver a escribirlos
		for _, q in ipairs(T) do
			q[1]:SetPoint("TOPLEFT", q[2], -q[3])
			q[1]:SetAlpha(q[4])
		end
		T = {}
	end
	local function escribir()
		quieta()
		G.Libro.seco = true
		alPasar()
		G.Libro.seco = nil
	end
	local function frenar()
		if not h.mueve then return end
		A.Cortar(corre)
		h.mueve, h.meta, va, vel = nil, nil, nil, nil
		escribir()
	end
	local function correr(meta)
		meta = math.max(1, math.min(math.max(1, h.total - h.por + 1), math.floor(meta + 0.5)))
		if meta == (h.meta or h.n) then return end
		local p0, dura = va or h.n, 0.3
		local d = meta - p0
		local v0 = h.mueve and vel or 1.6 * d / dura
		h.mueve, h.meta, puesto = true, meta, h.mueve and puesto or h.n
		local escrito
		A.Ir(corre, dura, function(t)
			if h.n ~= puesto then return frenar() end -- la página cambió de lista mientras corría: manda ella
			vel = (d * (6 * t - 6 * t * t) + v0 * dura * (3 * t * t - 4 * t + 1)) / dura
			va = p0 + d * (3 * t * t - 2 * t ^ 3) + v0 * dura * (t ^ 3 - 2 * t * t + t)
			va = math.max(1, math.min(va, math.max(1, h.total - h.por + 1)))
			local n = math.floor(va + 1e-4)
			if n ~= h.n or not escrito then
				h.n, puesto, escrito = n, n, true
				escribir()
				if h.n ~= n then return frenar() end
				for _, L in ipairs(filas) do for _, o in ipairs(L) do if o:IsShown() then
					local _, _, _, dx, dy = o:GetPoint(1)
					T[#T + 1] = { o, dx, -dy, o:GetAlpha(), o:GetHeight() }
				end end end
			end
			for _, q in ipairs(T) do
				local ahora = q[3] - (va - n) * salto
				q[1]:SetPoint("TOPLEFT", q[2], -ahora)
				-- lo que asoma por arriba o por abajo se desvanece: no pisa el título ni el pie
				local fuera = math.max(0, y - ahora, ahora + q[5] - y - alto - 2)
				q[1]:SetAlpha(q[4] * math.max(0, 1 - fuera / (q[5] * 0.8)))
			end
		end, function(t) return t end, nil, function()
			if not h.mueve then return end
			if h.n == puesto then h.n = meta end
			h.mueve, h.meta, va, vel = nil, nil, nil, nil
			escribir()
		end)
	end
	-- ¿se ve el renglón k? Los que entran, siempre; el de más, solo en movimiento
	function h.Cabe(k) return k <= (h.por + (h.mueve and 1 or 0)) * (h.ancho or 1) end
	local function mover(n)
		if salto and A.Prendido() and f:IsVisible() then return correr(n) end
		h.ir(n)
	end
	local function ir(n)
		frenar()
		n = math.max(1, math.min(math.max(1, h.total - h.por + 1), math.floor(n + 0.5)))
		if n ~= h.n then
			local falta, antes, de = corre.parar and corre.parar() or 0, renglonesDe(f:GetParent(), f, x, y, alto), h.n -- el de la barra: en la hoja derecha no es la página
			h.n = n
			G.Libro.seco = true
			alPasar()
			G.Libro.seco = nil
			if f:IsVisible() and A.Prendido() then deslizar(corre, antes, renglonesDe(f:GetParent(), f, x, y, alto), h.n - de, falta, y, alto) end
		end
	end
	h.ir = ir
	function h.pasar(d)
		d = d * math.max(1, math.min(3, h.por - 1))
		mover((h.meta or h.n) + d)
	end
	local function flecha(yy, cual, d)
		local b = Z.botonImagen(f, 0, yy, 16, "Interface\\Buttons\\UI-ScrollBar-Scroll" .. cual .. "Button", function()
			Z.sonar("boton")
			mover((h.meta or h.n) + d)
		end, "Interface\\Buttons\\UI-ScrollBar-Scroll" .. cual .. "Button-Highlight")
		b.i:SetTexCoord(0.25, 0.75, 0.25, 0.75)
		return b
	end
	h.a, h.b = flecha(0, "Up", -1), flecha(alto - 16, "Down", 1)
	local riel = CreateFrame("Button", nil, f)
	riel:SetPoint("TOPLEFT", 0, -16)
	riel:SetSize(16, alto - 32)
	local pul = CreateFrame("Button", nil, riel)
	pul:SetSize(16, 20)
	local i = imagen(pul, "Interface\\Buttons\\UI-ScrollBar-Knob", "ARTWORK", 0.2, 0.8, 0.125, 0.875)
	i:SetAllPoints()
	h.pulgar = pul
	local largo = alto - 32 - 20
	local function cursor()
		local _, cy = GetCursorPosition()
		return riel:GetTop() - cy / riel:GetEffectiveScale()
	end
	local function seguir(self)
		ir(1 + (cursor() - (self.toma or 10)) / largo * math.max(1, h.total - h.por))
	end
	pul:SetScript("OnMouseDown", function(self)
		self.toma = 10
		self:SetScript("OnUpdate", seguir)
	end)
	pul:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
	pul:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
	riel:SetScript("OnClick", function() mover(h.n + (cursor() > -select(5, pul:GetPoint()) and h.por or -h.por)) end)
	function h.Alto(a) -- cuando la lista se corre y le entran menos renglones
		alto = a
		f:SetHeight(a)
		riel:SetHeight(a - 32)
		h.b:SetPoint("TOPLEFT", 0, -(a - 16))
		largo = a - 32 - 20
	end
	function h.Mover(y2, a) -- cuando lo de arriba de la lista cambia de alto
		y = y2
		f:SetPoint("TOPLEFT", x, -y)
		h.Alto(a)
	end
	-- cuántos hay y cuántos entran; devuelve cuántos saltear
	function h.ajustar(total, por)
		if h.mueve and total ~= h.total then puesto = nil end -- es otra lista: la que corría se detiene
		h.total, h.por = total, por
		h.n = math.max(1, math.min(h.n, math.max(1, total - por + 1)))
		for _, L in ipairs(filas or {}) do for _, o in ipairs(L) do if o.Corrido and not h.ancho then o.Corrido(h.n - 1) end end end
		f:SetShown(total > por)
		pul:ClearAllPoints()
		pul:SetPoint("TOPLEFT", 0, -largo * (h.n - 1) / math.max(1, total - por))
		h.a:Activar(h.n > 1)
		h.b:Activar(h.n < total - por + 1)
		return h.n - 1
	end
	function h.ver(si) if not si then f:Hide() end end
	table.insert(Z.BARRAS, h)
	return h
end
-- la rueda mueve solo la lista de la página donde está el mouse, como en las ventanas del juego
function Z.rueda(f, izq, der)
	f:EnableMouseWheel(true)
	f:SetScript("OnMouseWheel", function(self, d)
		local cx = GetCursorPosition()
		local medio = self:GetLeft() and self:GetLeft() + self:GetWidth() / 2 or 0
		local h
		if cx / self:GetEffectiveScale() > medio then h = der else h = izq end
		if h then h.pasar(-d) end
	end)
end

-- ---- mantener apretado: empieza de a poco y acelera, como los contadores del juego
function Z.mantener(b, paso)
	local espera, van
	b:SetScript("OnMouseDown", function(self)
		espera, van = 0.5, 0
		self:Apretar(true)
		self.corrio = false
		self:SetScript("OnUpdate", function(_, dt)
			van = van + dt
			espera = espera - dt
			if espera <= 0 then
				self.corrio = true
				paso()
				espera = math.max(0.03, 0.25 - van * 0.075)
			end
		end)
	end)
	local function soltar(self)
		self:SetScript("OnUpdate", nil)
		self:Apretar(false)
	end
	b:SetScript("OnMouseUp", soltar)
	b:SetScript("OnHide", soltar)
	b:SetScript("OnLeave", function(self)
		soltar(self)
		GameTooltip:Hide()
	end)
	b:SetScript("OnClick", function(self)
		if self.corrio then
			self.corrio = false
			return
		end
		Z.sonar("boton")
		paso()
	end)
end

-- ---- casillero para escribir, con el borde del juego
function Z.campo(p, x, y, ancho, alto, max, soloNumeros)
	local e = CreateFrame("EditBox", nil, p)
	e:SetPoint("TOPLEFT", x, -y)
	e:SetSize(ancho, alto or 20)
	local B = "Interface\\Common\\Common-Input-Border"
	local a, m, c = imagen(e, B, "BACKGROUND", 0, 0.0625, 0, 0.625), imagen(e, B, "BACKGROUND", 0.0625, 0.9375, 0, 0.625), imagen(e, B, "BACKGROUND", 0.9375, 1, 0, 0.625)
	a:SetPoint("TOPLEFT")
	a:SetPoint("BOTTOMLEFT")
	a:SetWidth(8)
	c:SetPoint("TOPRIGHT")
	c:SetPoint("BOTTOMRIGHT")
	c:SetWidth(8)
	m:SetPoint("TOPLEFT", 8, 0)
	m:SetPoint("BOTTOMRIGHT", -8, 0)
	e:SetFont(letra(), 12, "")
	e:SetTextColor(1, 1, 1)
	e:SetTextInsets(6, 6, 0, 0)
	e:SetAutoFocus(false)
	e:SetMaxLetters(max or 40)
	if soloNumeros then
		e:SetNumeric(true)
		e:SetJustifyH("CENTER")
	end
	e:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
	e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	return e
end
-- Un número que se escribe o se cambia con - y +
function Z.contador(p, x, y, ancho, leer, ponerlo, paso, desde, hasta, titulo, detalle)
	local c = {}
	local function limpio(v) return math.max(type(desde) == "function" and desde() or desde, math.min(hasta, v)) end
	c.menos = Z.botonImagen(p, x, y, 22, "Interface\\Buttons\\UI-MinusButton", nil, "Interface\\Buttons\\UI-PlusButton-Hilight")
	c.campo = Z.campo(p, x + 26, y + 1, ancho - 52, 20, 6, true)
	c.mas = Z.botonImagen(p, x + ancho - 22, y, 22, "Interface\\Buttons\\UI-PlusButton", nil, "Interface\\Buttons\\UI-PlusButton-Hilight")
	-- paso: cuánto cambia con cada clic, o una función que dice a dónde salta
	local function mover(d) ponerlo(limpio(type(paso) == "function" and paso(leer(), d) or leer() + d * paso)) c.refrescar() end
	Z.mantener(c.menos, function() mover(-1) end)
	Z.mantener(c.mas, function() mover(1) end)
	c.campo:SetScript("OnEditFocusLost", function(self)
		self:HighlightText(0, 0)
		local v = tonumber(self:GetText())
		if v and v ~= leer() then ponerlo(limpio(v)) end
		c.refrescar()
	end)
	function c.refrescar()
		if not c.campo:HasFocus() then c.campo:SetText(tostring(leer())) end
	end
	function c.ver(si) for _, o in ipairs({ c.menos, c.campo, c.mas }) do o:SetShown(si) end end
	if titulo then
		for _, o in ipairs({ c.menos, c.mas }) do o:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT(titulo)
			G.CL((detalle or "") .. (type(paso) == "function" and "" or " Mantené presionado para avanzar más rápido.") .. " También podés escribir el número.", 1, 1, 1, true)
			GameTooltip:Show()
		end) end
	end
	return c
end
-- Una cantidad de plata: tres casilleros, oro, plata y cobre. El valor va en monedas de plata.
function Z.monto(p, x, y, rotulo, detalle, ancho, leer, ponerlo)
	local a = { t = en(p, x, y + 4, 12, TINTA, "LEFT", ancho - 196) }
	a.t:SetText(rotulo)
	local zona = CreateFrame("Frame", nil, p)
	zona:SetPoint("TOPLEFT", x, -y)
	zona:SetSize(ancho - 196, 22)
	zona:EnableMouse(true)
	ayuda(zona, rotulo, detalle)
	local x0, C = x + ancho - 190, {}
	local function guardar()
		local v = (tonumber(C[1]:GetText()) or 0) * 100 + (tonumber(C[2]:GetText()) or 0) + (tonumber(C[3]:GetText()) or 0) / 100
		if math.abs(v - leer()) > 0.001 then ponerlo(v) end
		a.refrescar()
	end
	for k, d in ipairs({ { 62, 6, "Gold" }, { 34, 2, "Silver" }, { 34, 2, "Copper" } }) do
		local e = Z.campo(p, x0, y, d[1], 20, d[2], true)
		local m = imagen(p, "Interface\\MoneyFrame\\UI-" .. d[3] .. "Icon", "OVERLAY")
		poner(m, x0 + d[1] + 2, y + 3, 14, 14)
		x0 = x0 + d[1] + 20
		C[k] = e
		e:SetScript("OnEditFocusLost", function(self)
			self:HighlightText(0, 0)
			guardar()
		end)
		e:SetScript("OnTabPressed", function() C[k % 3 + 1]:SetFocus() end)
	end
	function a.refrescar()
		for _, e in ipairs(C) do if e:HasFocus() then return end end
		local c = math.floor(leer() * 100 + 0.5)
		C[1]:SetText(tostring(math.floor(c / 10000)))
		C[2]:SetText(tostring(math.floor(c % 10000 / 100)))
		C[3]:SetText(tostring(c % 100))
	end
	a.campos = C
	return a
end

-- ---- lista desplegable, como las del juego. opciones() = { {texto, valor}, ... }
local abierta
local function cerrarLista() if Z.lista_ then Z.lista_:Hide() end end
Z.cerrarLista = cerrarLista
function Z.desplegar(ancla, ancho, opciones, elegido, alElegir, max)
	local f = Z.lista_
	if not f then
		f = Z.dialogo(G.Libro.Ventana(), ancho, 100, true)
		f:SetFrameStrata("DIALOG")
		f.b, f.n, f.sinCaer = {}, 1, true
		function f:Cerrando(t) if self.alto then self:SetHeight(self.alto * (1 - 0.65 * t)) end end -- se enrolla hacia el botón
		f:EnableMouseWheel(true)
		f:SetScript("OnHide", function(self)
			abierta = nil
			if self:IsShown() then self:Hide() end -- se cerró el libro con la lista abierta: que no vuelva a aparecer sola
		end)
		f:SetScript("OnMouseWheel", function(self, d)
			self.n = math.max(1, math.min(math.max(1, #self.op - self.ver + 1), self.n - d * 3))
			self:Pintar()
		end)
		f.mas = sombra(texto(f, 10, "B0A080", "CENTER", 100))
		f.mas:SetPoint("BOTTOM", 0, 5)
		function f:Pintar()
			for k = 1, math.max(#self.b, self.ver) do
				local b, o = self.b[k], k <= self.ver and self.op[self.n + k - 1] or nil
				if not b then
					b = CreateFrame("Button", nil, self)
					b.luz = imagen(b, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "HIGHLIGHT")
					b.luz:SetBlendMode("ADD")
					b.luz:SetAllPoints()
					b.tilde = imagen(b, "Interface\\Buttons\\UI-CheckBox-Check", "ARTWORK")
					poner(b.tilde, 0, 0, 18, 18)
					b.i = b:CreateTexture(nil, "ARTWORK")
					poner(b.i, 2, 1, 16, 16)
					b.t = sombra(en(b, 22, 3, 12, "FFFFFF", "LEFT", 100))
					b.d = sombra(en(b, 22, 19, 11, "D8C8A0", "LEFT", 100)) -- una segunda línea, si la opción la trae en "d"
					b:SetScript("OnClick", function(self_)
						Z.sonar("boton")
						local v, g = self_.valor, f.alElegir
						f:Hide()
						g(v)
					end)
					self.b[k] = b
				end
				b:SetShown(o ~= nil)
				if o then
					poner(b, 8, 8 + (k - 1) * self.paso, self:GetWidth() - 16, self.paso)
					b.d.ancho = self:GetWidth() - 42
					b.d:SetWidth(b.d.ancho)
					b.d:SetText(o.d or "")
					b.valor = o[2]
					b.t.ancho = self:GetWidth() - 42
					b.t:SetWidth(b.t.ancho)
					b.t:SetText(o[1])
					b.tilde:SetShown(not o[3] and o[2] == self.elegido)
					b.i:SetShown(o[3] ~= nil)
					if o[3] then b.i:SetTexture(o[3]) end
					b.t:SetTextColor(hex(k == self.marcado and "FFFFFF" or o[2] == self.elegido and "FFFFFF" or Z.ORO))
				end
			end
			self.mas:SetText(#self.op > self.ver and "rueda del ratón: ver más" or "")
		end
		Z.lista_ = f
	end
	if abierta and f.ancla == ancla and not f.sigue and not f.yendo then
		f:Hide()
		return
	end
	f.op, f.elegido, f.alElegir, f.ancla, f.ver, f.n, f.marcado, f.sigue = opciones, elegido, alElegir, ancla, math.min(#opciones, max or 14), 1, nil, nil
	for k, o in ipairs(opciones) do if o[2] == elegido and k > f.ver then f.n = math.min(k, #opciones - f.ver + 1) end end
	-- la lista se ensancha hasta que entre su renglón más largo: así todos quedan con la misma letra
	f.regla = f.regla or texto(f, 12, "FFFFFF", "LEFT")
	f.regla:Hide()
	f.paso = 18
	for _, o in ipairs(opciones) do
		f.regla:SetText(o[1])
		ancho = math.max(ancho, math.min(320, math.ceil(f.regla:GetUnboundedStringWidth()) + 46))
		if o.d then f.paso = 38 end
	end
	f:SetSize(ancho, 16 + f.ver * f.paso + (#opciones > f.ver and 12 or 0))
	f:ClearAllPoints()
	local borde = (G.Libro.Ventana():GetRight() or 0) - 12 - (ancla:GetLeft() or 0) - ancho -- cerca del borde del libro, se corre a la izquierda
	f:SetPoint("TOPLEFT", ancla, "BOTTOMLEFT", ancla:GetLeft() and math.min(0, borde) or 0, 0)
	f:SetFrameLevel(200)
	f:Pintar()
	f:Show()
	abierta = f
	-- se desenrolla desde el botón
	local alto = f:GetHeight()
	f.alto = alto
	f:SetClipsChildren(true)
	A.Ir(f, 0.18, function(t)
		f:SetAlpha(t)
		f:SetHeight(alto * (0.35 + 0.65 * t))
	end, A.suave)
	return f
end
-- el botón que la abre: Elegir(texto) cambia lo que muestra
function Z.lista(p, x, y, ancho, opciones, leer, ponerlo, titulo, detalle)
	local b = CreateFrame("Button", nil, p)
	b:SetPoint("TOPLEFT", x, -y)
	b:SetSize(ancho, 24)
	local A = "Interface\\Glues\\CharacterCreate\\CharacterCreate-LabelFrame"
	tresTramos(b, A, "ARTWORK", 10 / 128, 118 / 128, 12 / 64, 52 / 64, 16 / 128, 16, { 8, 7, 7, 9 }) -- con sus puntas redondeadas y su sombra
	local fl = imagen(b, "Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up", "OVERLAY", 0.22, 0.78, 0.22, 0.78)
	fl:SetSize(18, 18)
	fl:SetPoint("RIGHT", -4, 0)
	local luz = imagen(b, "Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Highlight", "HIGHLIGHT", 0.22, 0.78, 0.22, 0.78)
	luz:SetAllPoints(fl)
	luz:SetBlendMode("ADD")
	local l2 = imagen(b, "Interface\\Buttons\\UI-Panel-Button-YellowHighlight", "HIGHLIGHT", 0.03, 0.6, 0.1, 0.66)
	l2:SetPoint("TOPLEFT", 5, -4)
	l2:SetPoint("BOTTOMRIGHT", -24, 4)
	l2:SetBlendMode("ADD")
	b:SetScript("OnMouseDown", function() fl:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Down") end)
	b:SetScript("OnMouseUp", function() fl:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up") end)
	b.t = sombra(texto(b, 12, "FFFFFF", "LEFT", ancho - 36))
	b.t:SetPoint("LEFT", 10, 0.5)
	function b:refrescar()
		local v = leer()
		for _, o in ipairs(opciones()) do if o[2] == v then return self.t:SetText(o[1]) end end
		self.t:SetText(tostring(v or ""))
	end
	b:SetScript("OnClick", function(self)
		Z.sonar("boton")
		Z.desplegar(self, ancho, opciones(), leer(), function(v)
			ponerlo(v)
			self:refrescar()
		end)
	end)
	if titulo then ayuda(b, titulo, detalle) end
	b.opciones, b.leer, b.ponerlo = opciones, leer, ponerlo
	table.insert(Z.LISTAS, b)
	return b
end

-- ---- texto sin acentos ni mayúsculas, para buscar
local SIN = { ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ü"] = "u", ["Ñ"] = "ñ" }
function Z.sinTildes(s) return (s:lower():gsub("\195[\128-\191]", SIN)) end
-- orden alfabético como en un diccionario: la "á" junto a la "a", y la "ñ" después de la "n"
local LETRAS = setmetatable({}, { __index = function(t, s)
	local v = Z.sinTildes(s):gsub("ñ", "n~")
	t[s] = v
	return v
end })
function Z.antes(a, b) return LETRAS[a] < LETRAS[b] end

-- buscador con lista que se completa sola. candidatos(texto) = { {texto, valor, ícono}, ... }
-- alto y guia: para uno más grande que lo común, y lo que dice vacío
function Z.buscador(p, x, y, ancho, alCambiar, candidatos, alElegir, alto, guia)
	local grande = (alto or 22) > 26
	local x1 = grande and 34 or 24
	local e = Z.campo(p, x, y, ancho, alto or 22, 40)
	if grande then
		e:SetFont(e:GetFont(), 15, "")
		-- más oscuro que los campos chicos: es lo primero que se ve de la hoja
		local f = color(e, "BACKGROUND", "140B04", 0.72)
		f:SetPoint("TOPLEFT", 2, -2)
		f:SetPoint("BOTTOMRIGHT", -2, 2)
	end
	e:SetTextInsets(x1, 22, 0, 0)
	local lupa = imagen(e, "Interface\\Common\\UI-Searchbox-Icon", "OVERLAY")
	lupa:SetSize(grande and 18 or 14, grande and 18 or 14)
	lupa:SetPoint("LEFT", grande and 10 or 6, -2)
	lupa:SetVertexColor(0.8, 0.8, 0.8)
	e.guia = en(e, x1, grande and 8 or 5, grande and 15 or 12, grande and "D8C08A" or "9A8A6A", "LEFT", ancho - 50)
	e.guia:SetText(guia or "Buscar un objeto")
	local x2 = CreateFrame("Button", nil, e)
	x2:SetSize(16, 16)
	x2:SetPoint("RIGHT", -4, 0)
	local ix = imagen(x2, "Interface\\FriendsFrame\\ClearBroadcastIcon", "ARTWORK")
	ix:SetAllPoints()
	x2:SetScript("OnClick", function()
		e:SetText("")
		e:ClearFocus()
	end)
	x2:Hide()
	local lista
	local function elegir(v, t)
		e.puesto = strtrim(t)
		e:SetText(t) -- queda escrito lo que se eligió
		alCambiar(Z.sinTildes(t), v)
		e:ClearFocus()
		cerrarLista()
		alElegir(v)
	end
	e:SetScript("OnTextChanged", function(self)
		local t = strtrim(self:GetText() or "")
		self.guia:SetShown(t == "" and not self:HasFocus())
		x2:SetShown(t ~= "")
		local s = Z.sinTildes(t)
		if t == self.puesto and t ~= "" then return end -- lo escribió el libro: el juego avisa un instante después
		self.puesto = nil
		G.Libro.seco = true
		alCambiar(s)
		G.Libro.seco = nil
		lista = nil
		if candidatos and strlenutf8(s) >= 2 and self:HasFocus() then
			local C = candidatos(s)
			if #C > 0 then
				if Z.lista_ then Z.lista_.sigue = true end
				lista = Z.desplegar(self, ancho, C, nil, function(v) for _, c in ipairs(C) do if c[2] == v then return elegir(v, c[4] or c[1]) end end end, 8)
			end
		end
		if not lista then cerrarLista() end
	end)
	local function mover(d)
		if not (lista and lista:IsShown()) then return end
		lista.marcado = ((lista.marcado or (d > 0 and 0 or 1)) + d - 1) % #lista.op + 1
		lista:Pintar()
		for k, b in ipairs(lista.b) do if k == lista.marcado then b:LockHighlight() else b:UnlockHighlight() end end
	end
	e:SetScript("OnArrowPressed", function(_, k) mover(k == "DOWN" and 1 or k == "UP" and -1 or 0) end)
	e:SetScript("OnEnterPressed", function(self)
		if lista and lista:IsShown() then
			local o = lista.op[lista.marcado or 1]
			return elegir(o[2], o[4] or o[1])
		end
		self:ClearFocus()
	end)
	e:SetScript("OnEscapePressed", function(self)
		if lista and lista:IsShown() then return cerrarLista() end
		self:SetText("")
		self:ClearFocus()
	end)
	e:SetScript("OnEditFocusGained", function(self) self.guia:Hide() end)
	e:SetScript("OnEditFocusLost", function(self) self.guia:SetShown((self:GetText() or "") == "") end)
	return e
end

Z.SUBE = { ["Naranja"] = { "Siempre", "E0761A" }, ["Amarilla"] = { "Casi siempre", "B89410" }, ["Verde"] = { "A veces", "3F9A3F" }, ["Gris"] = { "Nunca", "7A7A7A" }, ["Más adelante"] = { "Todavía no", "2A6CB8" } }
-- ícono de una receta: el del objeto que sale, o el del hechizo
-- el dibujo de un renglón: el nombre de un ícono del juego, su número o la dirección de un dibujo del libro
function Z.dibujar(t, cual)
	t:SetTexture((type(cual) == "number" or tostring(cual):find("\\", 1, true)) and cual or "Interface\\Icons\\" .. (cual or "INV_Misc_QuestionMark"))
end
function Z.iconoReceta(r) return r.id > 0 and C_Item.GetItemIconByID(r.id) or C_Spell.GetSpellTexture(r.rid) or "Interface\\Icons\\INV_Scroll_03" end

-- ---- avisos: qué le falta para que los consejos sirvan
local function hora(t)
	local d = date("%d/%m/%y", t)
	return (d == date("%d/%m/%y") and "hoy" or d == date("%d/%m/%y", time() - 86400) and "ayer" or "el " .. date("%d/%m", t)) .. " a las " .. date("%H:%M", t)
end
Z.hora = hora
function Z.aviso()
	local R = G.R
	if G.error then return "Hubo un error. Escribí /grimorio reporte y enviá ese texto.", true end
	if not R then return "Leyendo tus datos..." end
	if not G.Juego.HayAuctionator() then return "No encuentro Auctionator: uso precios de referencia, del 22/12.", true end
	if not R.dias then return "Uso precios de referencia, del 22/12: escaneá la subasta con Auctionator.", true end
	if not G.PJ.banco and not G.Juego.bancoVivo then return "Falta leer tu banco: abrilo una sola vez.", true end
	local f = G.Juego.Falta().prof[1]
	if f then return "Faltan tus recetas de " .. f .. ": abrí su ventana una sola vez.", true end
	local como, hace = G.Juego.Frescura()
	if como == "viejo" then return "Tus precios son de " .. hace .. ": escaneá antes de vender o comprar.", "rojo" end
	if como == "pasado" then return "Tus precios son de " .. hace .. ": hacé otro escaneo pronto.", "naranja" end
	if como == "tibio" then return "Tus precios son de " .. hace .. ": conviene escanear otra vez.", "amarillo" end
	return "Todo al día: precios de " .. hace .. "."
end
-- en una línea, al pie: en verde lo que está al día, en ámbar lo que conviene mejorar y en rojo lo que falta
function Z.estado()
	local t, E = {}, G.Juego.Estados()
	for k, e in ipairs(E) do t[k] = "|cff" .. (e.ok and "8FD46A" or e.naranja and "FF9A3C" or e.opcional and "FFE04A" or "FF6A5A") .. e.n .. ":|r " .. (e.t:find("^Auctionator") and e.t or e.t:gsub("^%u", string.lower)):gsub("TradeSkillMaster", "TSM") end
	return t, E
end
-- Un dato que el libro necesita: en verde si está al día, en rojo si falta algo, y con un clic te lleva a hacerlo.
function Z.dato(p, x, y, ancho, alto, tam, claro)
	local f = CreateFrame("Button", nil, p)
	poner(f, x, y, ancho, alto)
	f.brillo = imagen(f, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "HIGHLIGHT")
	f.brillo:SetBlendMode("ADD")
	f.brillo:SetAllPoints()
	f.i = imagen(f, "Interface\\Buttons\\UI-CheckBox-Check", "ARTWORK")
	f.i:SetPoint("LEFT", 0, 0)
	f.i:SetSize(alto, alto)
	f.n = Z.medio(texto(f, tam, claro and "FFFFFF" or Z.VINO, "LEFT", 64), alto + 5)
	f.t = Z.medio(texto(f, tam, TINTA, "LEFT", ancho - alto - 72), alto + 70)
	if claro then Z.sombra(f.n) Z.sombra(f.t) end
	function f:Poner(e)
		self:SetShown(e ~= nil)
		if not e then return end
		self.e = e
		self.i:SetTexture(e.ok and "Interface\\Buttons\\UI-CheckBox-Check" or e.opcional and "Interface\\AddOns\\GrimorioDeOro\\Arte\\Mision.tga" or "Interface\\Buttons\\UI-GroupLoot-Pass-Up")
		self.i:SetVertexColor(1, e.naranja and 0.6 or 1, e.naranja and 0.3 or 1)
		self.n:SetText(e.n)
		self.t:SetText(e.t)
		self.t:SetTextColor(hex(e.ok and (claro and "5FD65F" or Z.VERDE) or e.naranja and (claro and "FF9A3C" or "B24A00") or e.opcional and (claro and "FFE04A" or "6B4A00") or claro and "FF6A5A" or "A01408"))
	end
	f:SetScript("OnClick", function(self)
		if self.e.ok and self.e.n == "Recetas" then return end
		Z.sonar("boton")
		self.e.hacer()
	end)
	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(self.e.n .. ": " .. (self.e.ok and "al día" or self.e.naranja and "conviene actualizar" or self.e.opcional and "se puede mejorar" or "falta actualizar"))
		G.CL(self.e.ok and self.e.t .. "." or "Clic para ver cómo hacerlo.", 1, 1, 1, true)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return f
end
function Z.franja(padre, x, y, ancho)
	local f = marco(padre, x, y, ancho, 30, "F7D9A0", 0.7)
	f.t = texto(f, 12, "4A2002", "LEFT", ancho - 20)
	f.t:SetPoint("LEFT", 10, 0)
	function f:Refrescar()
		local t, falta = Z.aviso()
		self.t:SetText(t)
		if falta == "rojo" then self:Tenir("E8806A", 0.6, "A01408")
		elseif falta == "naranja" then self:Tenir("F0A050", 0.65, "B24A00")
		elseif falta == "amarillo" then self:Tenir("F5DC70", 0.6, "9A7A10")
		elseif falta then self:Tenir("F2B050", 0.55, "A8560F") else self:Tenir("BFD890", 0.5, "5E8A3A") end
	end
	return f
end
-- Cuántos hay encima y cuántos en el banco: una bolsita y un cofre, cada uno con su número
-- Con "lado" (-1 o 1) van en un renglón y sin los ceros: hacia la izquierda desde x, o hacia la derecha. Poner devuelve cuánto ocupan.
function Z.donde(p, x, y, lado)
	local d = {}
	for k, a in ipairs({ "INV_Misc_Bag_08", "INV_Box_02" }) do
		local i = p:CreateTexture(nil, "ARTWORK")
		i:SetTexture("Interface\\Icons\\" .. a)
		local dx = (k - 1) * 50
		poner(i, x + dx, y - 1, 17, 17) -- entero, con el borde que ya trae el dibujo
		d[k] = { i = i, t = en(p, x + 20 + dx, y + 1, 12, TINTA, "LEFT", 30) }
	end
	function d.Poner(bolsas, banco)
		for k, n in ipairs({ bolsas or 0, banco or 0 }) do
			d[k].t.ancho = 60 -- el ancho justo del número anterior no vale para el nuevo
			d[k].t:SetWidth(lado and 60 or 30)
			if not lado then d[k].t.ancho = 30 end
			d[k].t:SetText(n)
			d[k].i:SetDesaturated(n == 0)
			d[k].i:SetAlpha(n == 0 and 0.45 or 1)
			d[k].t:SetTextColor(hex(n == 0 and "9A8A6A" or TINTA))
		end
		if not lado then return end
		local x1 = x
		for k = lado < 0 and 2 or 1, lado < 0 and 1 or 2, lado do
			local n = k == 1 and bolsas or banco
			d[k].i:SetShown(n > 0)
			d[k].t:SetShown(n > 0)
			if n > 0 then
				local w = math.ceil(d[k].t:GetUnboundedStringWidth())
				d[k].t.ancho = w + 2
				d[k].t:SetWidth(w + 2)
				local x2 = lado < 0 and x1 - w - 21 or x1
				poner(d[k].i, x2, y - 1, 17, 17)
				d[k].t:ClearAllPoints()
				d[k].t:SetPoint("TOPLEFT", x2 + 20, -(y + 1))
				x1 = x1 + lado * (w + 28)
			end
		end
		return math.abs(x - x1)
	end
	function d.Mostrar(si) for k = 1, 2 do d[k].i:SetShown(si) d[k].t:SetShown(si) end end
	return d
end
-- El precio mínimo: un candado y el número, en tinta porque no lleva a ningún lado; pegado por la derecha a x. Al apuntarla, los tres números que hacen falta para publicar.
-- fila: el renglón donde va; un clic acá hace lo mismo que en el renglón. Poner(o) devuelve cuánto ocupa.
function Z.candado(fila, x, y)
	local b = CreateFrame("Button", nil, fila)
	b:SetSize(60, 15)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b.i = imagen(b, ARTE .. "Candado.tga", "ARTWORK")
	poner(b.i, 3, 0.5, 14, 14)
	b.i:SetVertexColor(0.55, 0.33, 0.12)
	b.t = en(b, 19, 1.5, 11, SUAVE, "LEFT", 100)
	b:SetScript("OnEnter", function(self)
		fila.Brillar(1, 0.08)
		local o = self.o
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(o.libre > 1 and "Precio por unidad" or "Precio de venta")
		G.CD("Hoy se vende a", o.exacto > 0 and G.Plata(o.exacto) or "no hay", 1, 1, 1, 1, 1, 1)
		G.CD("No bajes de", G.Plata(o.piso), 1, 0.82, 0, 1, 0.82, 0)
		G.CD("El vendedor paga", o.npc > 0 and G.Plata(o.npc) or "nada", 0.65, 0.65, 0.65, 0.65, 0.65, 0.65)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function()
		fila.Brillar(0, 0.2)
		GameTooltip:Hide()
	end)
	b:SetScript("OnClick", function(_, tecla) fila:GetScript("OnClick")(fila, tecla) end)
	function b:Poner(o)
		self.o = o
		self:SetShown(o ~= nil)
		if not o then return 0 end
		self.t.ancho = 100
		self.t:SetWidth(100)
		self.t:SetText(G.Plata(o.piso))
		local w = math.ceil(self.t:GetUnboundedStringWidth()) + 24
		self:SetWidth(w)
		self:ClearAllPoints()
		self:SetPoint("TOPLEFT", x - w, -y)
		return w
	end
	return b
end
-- El nombre de un objeto lleva su color de calidad en todo el libro. id: el objeto (negativo, un hechizo: en tinta). calidad: si ya se sabe. comun: el color de uno blanco, si no es tinta.
function Z.calidad(t, id, calidad, comun)
	if not calidad and id and id > 0 then
		local p = G.Pieza(id)
		calidad = p and p.calidad or select(3, G.Juego.Ficha(id))
	end
	t:SetTextColor(hex(Z.CALIDAD[calidad or 1] or comun or TINTA))
end
-- Lo que abre una sección o vuelve de ella: escrito con tinta y con la flecha de pasar la página del libro de hechizos.
-- atras: la flecha va adelante y mira para la izquierda. resto: lo que se lee en la otra punta del renglón.
function Z.pasar(p, x, y, ancho, t, atras, alTocar)
	local b = CreateFrame("Button", nil, p)
	b:SetPoint("TOPLEFT", x, -y)
	b:SetSize(ancho, 24)
	local FLECHA = "Interface\\Buttons\\UI-SpellbookIcon-" .. (atras and "Prev" or "Next") .. "Page-"
	b.i = imagen(b, FLECHA .. "Up", "ARTWORK")
	b.i:SetSize(24, 24)
	b.t = texto(b, 13, Z.VINO, atras and "LEFT" or "RIGHT", 150)
	b.t:SetPoint(atras and "LEFT" or "RIGHT", atras and 26 or -26, 0)
	b.resto = texto(b, 11, SUAVE, "LEFT", ancho - 150)
	b.resto:SetPoint("LEFT", 10, 0)
	b.resto:SetShown(not atras)
	local va = 0
	local function mover(v)
		va = v
		b.i:ClearAllPoints()
		b.i:SetPoint(atras and "LEFT" or "RIGHT", (atras and -1 or 1) * (3 * v - (atras and 0 or 1)), 0)
		b.t:SetTextColor(hex(v > 0.5 and "B0241A" or Z.VINO))
	end
	local function ir(meta, dura)
		local desde = va
		A.Ir(b, dura, function(q) mover(desde + (meta - desde) * q) end, A.suave)
	end
	mover(0)
	b:SetScript("OnEnter", function() ir(1, 0.14) end)
	b:SetScript("OnLeave", function() ir(0, 0.18) end)
	b:SetScript("OnMouseDown", function() b.i:SetTexture(FLECHA .. "Down") end)
	b:SetScript("OnMouseUp", function() b.i:SetTexture(FLECHA .. "Up") end)
	b:SetScript("OnHide", function()
		A.Cortar(b)
		mover(0)
		b.i:SetTexture(FLECHA .. "Up")
	end)
	b:SetScript("OnClick", function() alTocar(b) end)
	function b:Poner(s, otro)
		self.t:SetText(s)
		self.resto:SetText(otro or "")
	end
	b:Poner(t)
	return b
end
-- Volver: siempre arriba a la derecha de la hoja y dice adónde. Termina en el borde, sin importar cuánto diga. b.ancho: lo que ocupa.
function Z.volver(p, borde, t, alTocar)
	local b = Z.pasar(p, borde - 150, 14, 150, t, true, alTocar)
	local poner = b.Poner
	function b:Poner(s)
		if s == self.dice then return end
		self.dice = s
		self.t.ancho = 204 -- con lugar de sobra para medir: si no, hereda el de antes y se achica la letra
		self.t:SetWidth(204)
		poner(self, s)
		self.ancho = math.min(230, math.ceil(self.t:GetUnboundedStringWidth()) + 27)
		self.t.ancho = self.ancho - 26
		self.t:SetWidth(self.t.ancho)
		self:SetWidth(self.ancho)
		self:SetPoint("TOPLEFT", borde - self.ancho, -14)
	end
	b:Poner(t)
	return b
end
