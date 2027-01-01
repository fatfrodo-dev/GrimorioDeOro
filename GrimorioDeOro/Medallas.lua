-- Las piezas que comparten Inicio, la Ruta, Lo que viene y la ficha de un objeto: medallones, láminas, paradas de un camino, placas con un número y agujas de precio.
-- Los dibujos salen de Arte\Medallas.tga (lo hace pruebas/0.17.0/arte17.py) y, las láminas, del diario de aventuras del juego.
local _, G = ...
local Z = G.Piezas_
local A = G.Animar
local HOJA_, DISCO = Z.ARTE .. "Medallas.tga", "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local BLANCO = "Interface\\Buttons\\WHITE8X8"
local imagen, poner = Z.imagen, Z.poner

-- dónde está cada dibujo: x, y, ancho y alto, en una hoja de 512
local DONDE = {
	abierta = { 0, 0, 128, 128 }, llena = { 128, 0, 128, 128 }, papel = { 256, 0, 128, 128 }, hoy = { 384, 0, 128, 128 }, rango = { 0, 128, 128, 128 }, si = { 128, 128, 128, 128 }, no = { 256, 128, 128, 128 }, luz = { 384, 128, 128, 128 },
	de = { 128, 256, 64, 64 }, sube = { 192, 256, 64, 64 }, hueco = { 256, 256, 64, 64 }, aguja = { 320, 256, 32, 64 }, precio = { 0, 320, 256, 32 }, mapa = { 0, 352, 420, 160 },
}
local function cortar(t, cual)
	local d = DONDE[cual]
	t:SetTexCoord(d[1] / 512, (d[1] + d[3]) / 512, d[2] / 512, (d[2] + d[4]) / 512)
	return t
end
local function dibujo(p, cual, capa) return cortar(imagen(p, HOJA_, capa), cual) end
Z.dibujoSuelto = dibujo

-- una imagen recortada en redondo; si el juego no sabe recortar, queda cuadrada
function Z.redonda(f, capa)
	local t = f:CreateTexture(nil, capa or "BACKGROUND")
	if f.CreateMaskTexture then
		local ok, m = pcall(f.CreateMaskTexture, f)
		if ok and m then
			m:SetTexture(DISCO, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
			m:SetAllPoints(t)
			pcall(t.AddMaskTexture, t, m)
		end
	end
	return t
end

-- ---- la placa con un número: tan ancha como haga falta. x, y: el medio de su borde de arriba
function Z.numero(p, x, y, alto, tam)
	local f = CreateFrame("Frame", nil, p)
	f:SetHeight(alto)
	f:SetPoint("TOP", p, "TOPLEFT", x, -y)
	f:EnableMouse(false)
	local L = {}
	for k, u in ipairs({ { 0, 32 }, { 32, 96 }, { 96, 128 } }) do L[k] = imagen(f, HOJA_, "BACKGROUND", u[1] / 512, u[2] / 512, 256 / 512, 320 / 512) end
	f.t = Z.sombra(Z.texto(f, tam or 12, "FFFFFF", "CENTER"))
	f.t:SetPoint("CENTER", 0, 0.5)
	function f:Poner(s, h, minimo)
		self.t:SetText(s)
		if h then self.t:SetTextColor(Z.hex(h)) end
		local w = math.max(minimo or alto, math.ceil(self.t:GetUnboundedStringWidth()) + alto * 0.62)
		self:SetWidth(w)
		local m = alto / 2
		poner(L[1], 0, 0, m, alto)
		poner(L[2], m, 0, math.max(0.1, w - 2 * m), alto)
		poner(L[3], w - m, 0, m, alto)
	end
	return f
end

-- ---- el medallón: el dibujo adentro de un aro de oro que se llena según cuánto llevás; en el tope queda todo dorado.
-- Poner(dibujo, parte de 0 a 1, número, de): sin parte, el aro es de cuero; con el mismo "de" el aro avanza hasta el valor nuevo.
local TRAMOS = 40
local AZUL, ORO, VERDE = { { 0.36, 0.67, 1 }, { 0.1, 0.27, 0.6 } }, { { 1, 0.88, 0.48 }, { 0.76, 0.52, 0.07 } }, { { 0.68, 1, 0.42 }, { 0.15, 0.5, 0.1 } }
function Z.medallon(p, x, y, tam, tipo)
	local f = CreateFrame(tipo or "Button", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(tam, tam)
	local e, c = tam / 128, tam / 2
	local fondo = imagen(f, DISCO, "BACKGROUND")
	poner(fondo, 6 * e, 6 * e, 116 * e, 116 * e)
	fondo:SetVertexColor(0.05, 0.035, 0.03)
	f.i = Z.redonda(f, "BORDER")
	poner(f.i, c - 43 * e, c - 43 * e, 86 * e, 86 * e)
	f.i:SetTexCoord(0.09, 0.91, 0.09, 0.91)
	f.aro = dibujo(f, "llena", "ARTWORK")
	f.aro:SetAllPoints()
	if not tipo or tipo == "Button" then
		local luz = dibujo(f, "luz", "HIGHLIGHT")
		luz:SetAllPoints()
		luz:SetBlendMode("ADD")
		luz:SetAlpha(0.55)
	else f:EnableMouse(false) end
	local T, va, meta = nil, 0, nil
	local function dibujar(v)
		va = v
		if not T then
			T = {}
			for k = 1, TRAMOS do T[k] = imagen(f, BLANCO, "BORDER") end
		end
		local tinte = f.tinte or v >= 1 and ORO or AZUL
		for k, t in ipairs(T) do
			local a, b = (k - 1) / TRAMOS, math.min(k / TRAMOS, v)
			t:SetShown(b > a)
			if b > a then
				-- desde arriba, para el lado del reloj; cada tramo pisa apenas al que sigue
				local g1, g2 = a * 2 * math.pi, (b + (b < v and 0.002 or 0)) * 2 * math.pi
				local s1, c1, s2, c2 = math.sin(g1), math.cos(g1), math.sin(g2), math.cos(g2)
				local r, R = 43.6 * e, 56 * e
				A.Cuadro(t, c + s1 * r, c - c1 * r, c + s1 * R, c - c1 * R, c + s2 * r, c - c2 * r, c + s2 * R, c - c2 * R)
				local m = 0.5 - 0.5 * math.cos((a + b) * math.pi)
				t:SetVertexColor(tinte[1][1] + (tinte[2][1] - tinte[1][1]) * m, tinte[1][2] + (tinte[2][2] - tinte[1][2]) * m, tinte[1][3] + (tinte[2][3] - tinte[1][3]) * m)
			end
		end
	end
	-- lo llena desde cero, o desde donde estaba
	local function llenar(desde, espera)
		if not meta then return end
		if not f:IsVisible() then
			A.Cortar(f)
			return dibujar(meta)
		end
		dibujar(desde)
		A.Ir(f, 0.65, function(q) dibujar(desde + (meta - desde) * q) end, nil, espera)
	end
	function f:Llenar(espera) if meta then llenar(0, espera) end end
	function f:Poner(cual, parte, numero, de)
		Z.dibujar(self.i, cual)
		cortar(self.aro, parte and "abierta" or "llena")
		if numero and not self.n then self.n = Z.numero(self, c, tam - tam * 0.21, math.max(15, tam * 0.25), math.max(11, math.floor(tam * 0.18))) end
		if self.n then
			self.n:SetShown(numero ~= nil)
			if numero then self.n:Poner(numero, nil, tam * 0.44) end
		end
		local mismo = de ~= nil and de == self.de and meta
		self.de = de
		if not parte then
			A.Cortar(self)
			meta = nil
			for _, t in ipairs(T or {}) do t:Hide() end
			return
		end
		parte = math.max(0, math.min(1, parte))
		if mismo == parte or meta == parte and A.Moviendo(self) then return end -- ya va para ahí: que termine de llenarse
		meta = parte
		if mismo then llenar(va) else
			A.Cortar(self)
			dibujar(parte)
		end
	end
	return f
end
Z.TINTE_VERDE = VERDE

-- ---- las paradas de un camino, y la línea de puntadas que las une. x, y: el centro
function Z.parada(p, x, y, tam)
	local f = CreateFrame("Frame", nil, p)
	f:SetSize(tam, tam)
	f:SetPoint("CENTER", p, "TOPLEFT", x, -y)
	f:EnableMouse(false)
	f.luz = dibujo(f, "luz", "BACKGROUND")
	f.luz:SetPoint("CENTER")
	f.luz:SetBlendMode("ADD")
	f.i = dibujo(f, "papel", "ARTWORK")
	f.i:SetPoint("CENTER")
	f.t = Z.texto(f, 13, Z.VINO, "CENTER")
	f.t:SetPoint("CENTER", 0, 0.5)
	function f:Medir(w)
		self:SetSize(w, w)
		self.i:SetSize(w * 128 / 116, w * 128 / 116) -- el dibujo trae su sombra alrededor
		self.luz:SetSize(w * 1.75, w * 1.75)
		self.t.cuerpo, self.t.ancho = math.floor(w * 0.37 + 0.5), w * 0.8 -- si el número no entra en el círculo, se achica
	end
	-- cual: "papel", "hoy" (la de ahora) o "rango" (hay que pasar por el instructor)
	function f:Poner(s, cual)
		cortar(self.i, cual)
		self.luz:SetShown(cual == "hoy")
		self.t:SetTextColor(Z.hex(cual == "rango" and "FFE08A" or Z.VINO))
		self.t:SetText(s)
	end
	f:Medir(tam)
	return f
end
local PUNTADA, CADA = 7, 13
-- Las puntadas viven en un marco propio que nace con la página: el libro parte la hoja en dos apenas la arma, y lo que se crea después
-- queda del lado izquierdo, encima de los renglones de la derecha. Además la línea se corta en cada parada: nunca pasa por un número.
function Z.camino(p, x)
	local T, c = {}, {}
	local m = CreateFrame("Frame", nil, p)
	m:SetFrameLevel(p:GetFrameLevel())
	m:SetPoint("TOPLEFT", x - 2, 0)
	m:SetSize(4, 10)
	m:EnableMouse(false)
	-- entre qué alturas va, y las paradas que hay en el medio: { { altura, tamaño } }
	function c.Poner(y0, y1, paradas)
		local n = 0
		local function tramo(a, b)
			local L = b - a
			if L < PUNTADA then return end
			local q = math.floor((L + CADA - PUNTADA) / CADA)
			local corre = (L - q * CADA + CADA - PUNTADA) / 2 -- centrada entre las dos paradas
			for k = 1, q do
				local cabe = math.min(PUNTADA, y1 - (a + corre + (k - 1) * CADA)) -- mientras se dibuja, la última crece hasta donde va
				if cabe < 0.5 then break end
				n = n + 1
				if not T[n] then
					T[n] = imagen(m, BLANCO, "BORDER")
					T[n]:SetVertexColor(0.48, 0.165, 0.06, 0.9)
				end
				poner(T[n], 0, a + corre + (k - 1) * CADA, 4, cabe)
			end
		end
		local a = y0
		for _, q in ipairs(paradas or {}) do
			local r = q[2] / 2 + 3
			if a >= y1 then break end
			tramo(a, q[1] - r)
			a = math.max(a, q[1] + r)
		end
		tramo(a, y1)
		for k, t in ipairs(T) do t:SetShown(k <= n) end
	end
	return c
end

-- ---- un signo de pregunta al lado de un título: la explicación espera ahí, para quien la quiera. Mostrar(x, texto); sin texto no está.
-- alTocar: si tiene, un clic abre la explicación entera
function Z.pregunta(p, x, y, titulo, alTocar)
	local f = CreateFrame("Button", nil, p)
	f:SetSize(20, 20)
	poner(dibujo(f, "papel", "ARTWORK"), -1, -1, 22, 22)
	f.t = Z.texto(f, 13, Z.VINO, "CENTER")
	f.t:SetPoint("CENTER", 0, 0.5)
	f.t:SetText("?")
	local luz = poner(dibujo(f, "luz", "HIGHLIGHT"), -5, -5, 30, 30)
	luz:SetBlendMode("ADD")
	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(titulo or "Para tener en cuenta")
		G.CL(self.dice, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	if alTocar then f:SetScript("OnClick", alTocar) end
	function f:Mostrar(x2, s)
		self:SetShown(s ~= nil)
		self.dice = s
		self:SetPoint("TOPLEFT", x2, -y)
	end
	f:Mostrar(x)
	return f
end

-- ---- un objeto, redondo y con el aro fino. El aro ancho de Z.medallon queda solo para lo que se llena
function Z.objeto(p, x, y, tam)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(tam, tam)
	f:EnableMouse(false)
	local e = math.max(0.6, tam / 98)
	for k, v in ipairs({ { 0, 0.04, 0.024, 0.012 }, { 1.5, 0.89, 0.71, 0.29 }, { 4.5, 0.416, 0.263, 0.055 }, { 5.5, 0.04, 0.024, 0.012 } }) do
		local t = imagen(f, DISCO, "BACKGROUND")
		t:SetDrawLayer("BACKGROUND", k)
		poner(t, v[1] * e, v[1] * e, tam - 2 * v[1] * e, tam - 2 * v[1] * e)
		t:SetVertexColor(v[2], v[3], v[4])
	end
	f.i = Z.redonda(f, "ARTWORK")
	poner(f.i, 6.5 * e, 6.5 * e, tam - 13 * e, tam - 13 * e)
	f.i:SetTexCoord(0.03, 0.97, 0.03, 0.97)
	function f:Poner(t) self.i:SetTexture(t) end
	return f
end
-- ---- cuánto rinde una pieza contra la que llevás: cuero, lo que da la tuya; verde, lo que agrega la nueva
function Z.medida(p, x, y, w, h)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(w, h)
	f:EnableMouse(false)
	local function t(c1, c2, capa)
		local i = imagen(f, BLANCO, capa or "ARTWORK")
		local r, g, b = Z.hex(c1)
		local r2, g2, b2 = Z.hex(c2)
		i:SetGradient("VERTICAL", CreateColor(r2, g2, b2, 1), CreateColor(r, g, b, 1))
		return i
	end
	poner(t("2A1608", "2A1608", "BACKGROUND"), 0, 0, w, h)
	poner(t("1A0E06", "3A2412", "BORDER"), 1, 1, w - 2, h - 2)
	local a, b, corte = t("C79A5E", "7A4E22"), t("8CF05A", "2C7A1C"), t("FFF0B0", "FFF0B0", "OVERLAY")
	-- vieja y suma, en la misma unidad; tope, lo que mide la barra entera
	function f:Poner(vieja, suma, tope)
		local W = w - 2
		local v, s = W * math.min(1, vieja / tope), W * math.min(1, (vieja + suma) / tope)
		a:SetShown(v > 0.5)
		if v > 0.5 then poner(a, 1, 1, v, h - 2) end
		b:SetShown(s - v > 0.5)
		if s - v > 0.5 then poner(b, 1 + v, 1, s - v, h - 2) end
		corte:SetShown(v > 0.5 and s - v > 0.5)
		if v > 0.5 then poner(corte, v + 0.5, 1, 1, h - 2) end
		self:Show()
	end
	f:Hide()
	return f
end
-- de esta a esta
function Z.deEsta(p, x, y, tam) return poner(dibujo(p, "de", "ARTWORK"), x, y, tam, tam) end
-- cumplido o no
function Z.tilde(p, x, y, tam)
	local t = poner(dibujo(p, "si", "ARTWORK"), x, y, tam, tam)
	function t:Poner(si) cortar(self, si and "si" or "no") end
	return t
end

-- ---- la placa de quien enseña o vende algo: quién, dónde y cuánto, con su botón al mapa y su chinche. La misma en todo el libro
-- Poner(ícono, nombre, renglón de abajo, lugar, dibujo de la marca, renglón más corto). Al tocarla llama a va(), si lo tiene
function Z.instructor(p, x, y, ancho, alto)
	local f = Z.marco(p, x, y, ancho, alto, "FFF3D0", 0.45, "8A5A10", "Button")
	f.luz = Z.luz(f, true, 0.4)
	f.luz:ClearAllPoints()
	f.luz:SetPoint("TOPLEFT", 4, -4)
	f.luz:SetPoint("BOTTOMRIGHT", -4, 4)
	local m = alto - 6
	f.med = Z.medallon(f, 5, 3, m, "Frame")
	f.n = Z.en(f, m + 14, alto / 2 - 19, 16, Z.VINO, "LEFT", 200, nil, true)
	f.d = Z.en(f, m + 14, alto / 2 + 1, 12, Z.SUAVE, "LEFT", 200)
	f.ir = Z.botonIr(f, ancho - 88, (alto - 19) / 2)
	f:SetScript("OnClick", function(self)
		if not self.va then return end
		Z.sonar("elegir")
		self.va()
	end)
	f:SetScript("OnEnter", function(self)
		if not (self.notas and #self.notas > 0) then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(self.n:GetText())
		for _, t in ipairs(self.notas) do G.CL(t, 1, 1, 1, true) end
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	function f:Poner(icono, nombre, abajo, lugar, dibujo, corto)
		Z.dibujar(self.med.i, icono, true)
		self.ir:Llevar(lugar, nil, dibujo)
		local w = ancho - m - 24 - (not lugar and 0 or lugar.recorrido and 108 or 88)
		for _, t in ipairs({ self.n, self.d }) do
			t.ancho = w
			t:SetWidth(w)
		end
		Z.nombre(self.n, nombre, 16)
		Z.mejor(self.d, abajo, corto)
		self.luz:SetShown(self.va ~= nil)
		self:Show()
	end
	f:Hide()
	return f
end
-- "✓ Herrería 185", en verde si ya llegás y en rojo si no
function Z.pideOficio(oficio, pide, tengo)
	local si = tengo >= pide
	return (si and "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t " or "|TInterface\\RaidFrame\\ReadyCheck-NotReady:12:12|t ") .. "|cff" .. (si and Z.VERDE or "8F1A0A") .. oficio .. " " .. pide .. "|r"
end

-- ---- la aguja: el precio de hoy entre barato (izquierda) y caro (derecha). Poner(0 a 1); sin número, la barra queda apagada
function Z.aguja(p, x, y, ancho, alto)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(ancho, alto)
	f:EnableMouse(false)
	-- en tres trozos, para que las puntas no se estiren
	local d, e, L = DONDE.precio, alto / 32, {}
	for k, u in ipairs({ { 0, 16 }, { 16, 240 }, { 240, 256 } }) do L[k] = imagen(f, HOJA_, "ARTWORK", (d[1] + u[1]) / 512, (d[1] + u[2]) / 512, d[2] / 512, (d[2] + d[4]) / 512) end
	poner(L[1], 0, 0, 16 * e, alto)
	poner(L[2], 16 * e, 0, ancho - 32 * e, alto)
	poner(L[3], ancho - 16 * e, 0, 16 * e, alto)
	local a = dibujo(f, "aguja", "OVERLAY")
	a:SetSize(alto * 0.95, alto * 1.9)
	local va, meta = nil, nil
	local function ir(v)
		va = v
		a:ClearAllPoints()
		a:SetPoint("CENTER", f, "TOPLEFT", alto * 0.5 + (ancho - alto) * v, -alto / 2)
	end
	function f:Poner(v, de)
		a:SetShown(v ~= nil)
		for _, t in ipairs(L) do
			t:SetDesaturated(v == nil)
			t:SetAlpha(v and 1 or 0.35)
		end
		local mismo = de ~= nil and de == self.de and va
		self.de = de
		if not v then
			A.Cortar(self)
			va, meta = nil, nil
			return
		end
		v = math.max(0, math.min(1, v))
		if mismo and v == meta then return end
		meta = v
		if not mismo or not self:IsVisible() then
			A.Cortar(self)
			return ir(v)
		end
		A.Ir(self, 0.25, function(q) ir(mismo + (v - mismo) * q) end, A.suave)
	end
	return f
end

-- ---- la lámina: un dibujo del juego con el marco de las mazmorras. Al apuntarla, el dibujo se acerca apenas y se enciende.
-- Arte(cual): una mazmorra, "mapa" (un pergamino), o { carga = ... } con una pantalla de carga. oscura: cuánto se oscurece del lado del texto.
local MX, MY = { { 1, 20 }, { 21, 134 }, { 155, 20 } }, { { 439, 20 }, { 459, 56 }, { 515, 20 } }
function Z.lamina(p, x, y, w, h, oscura)
	local f = CreateFrame("Button", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f.i = f:CreateTexture(nil, "BACKGROUND")
	f.velo = imagen(f, BLANCO, "BORDER")
	f.velo:SetGradient("HORIZONTAL", CreateColor(0, 0, 0, oscura or 0.72), CreateColor(0, 0, 0, 0.12))
	f.luz = Z.luz(f, true, 0.5)
	f.m = {}
	for a = 1, 3 do for b = 1, 3 do f.m[#f.m + 1] = imagen(f, "Interface\\EncounterJournal\\UI-EncounterJournalTextures", "ARTWORK", MX[a][1] / 512, (MX[a][1] + MX[a][2]) / 512, MY[b][1] / 1024, (MY[b][1] + MY[b][2]) / 1024) end end
	-- lo que se escribe encima va en g: nunca queda debajo del marco
	local g = CreateFrame("Frame", nil, f)
	g:SetAllPoints()
	g:SetFrameLevel(f:GetFrameLevel() + 3)
	f.g = g
	function f:Medir(w2, h2)
		self:SetSize(w2, h2)
		self.w, self.h = w2, h2
		for _, t in ipairs({ self.i, self.velo, self.luz }) do poner(t, 3, 3, w2 - 6, h2 - 6) end
		local c = math.min(24, h2 / 2)
		local PX, PY = { { 0, c }, { c, w2 - 2 * c }, { w2 - c, c } }, { { 0, c }, { c, h2 - 2 * c }, { h2 - c, c } }
		for k, t in ipairs(self.m) do
			local a, b = math.floor((k - 1) / 3) + 1, (k - 1) % 3 + 1
			poner(t, PX[a][1], PY[b][1], math.max(0.1, PX[a][2]), math.max(0.1, PY[b][2]))
		end
		if self.cual then self:Arte(self.cual) end
	end
	local cerca = 0
	local function mirar(v)
		cerca = v
		G.Mazmorras.Acercar(f.i, 1 + 0.07 * v)
	end
	local function ir(meta)
		local desde = cerca
		if desde ~= meta then A.Ir(f, 0.25, function(q) mirar(desde + (meta - desde) * q) end, A.suave) end
	end
	function f:Arte(cual)
		self.cual = cual
		if cual == "mapa" then -- un pergamino con montañas, sin deformarlo
			local d, w2, h2 = DONDE.mapa, self.w - 6, self.h - 6
			local a = math.min(d[3], d[4] * w2 / h2)
			local l = a * h2 / w2
			self.i:SetTexture(HOJA_)
			self.i.uv = { d[1] / 512, (d[1] + a) / 512, (d[2] + (d[4] - l) / 2) / 512, (d[2] + (d[4] + l) / 2) / 512 }
		else G.Mazmorras.Tira(self.i, cual, self.w - 6, self.h - 6) end
		G.Mazmorras.Acercar(self.i, 1 + 0.07 * cerca)
	end
	-- para sumarle un cartelito: Explicar(título, texto o función que lo da)
	function f:Explicar(t, d) self.dice, self.que = t, d end
	f:SetScript("OnEnter", function(self)
		ir(1)
		local d = type(self.que) == "function" and self.que(self) or self.que
		if not d then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(self.dice)
		G.CL(d, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function()
		ir(0)
		GameTooltip:Hide()
	end)
	f:HookScript("OnHide", function()
		A.Cortar(f)
		if f.cual then mirar(0) end
	end)
	f:Medir(w, h)
	return f
end
-- una pantalla de carga del juego, como la guarda Mazmorras_datos: dibujo, qué parte es la más linda y sus medidas
function Z.carga(n, medio) return { z = "", carga = { "Interface\\Glues\\LOADINGSCREENS\\Camelot160\\Main\\LoadScreen_Camelot_" .. n, medio or 0.5, 0, 1, 0.165, 0.835, 1.777 } } end

-- ---- la experiencia, como la barra de abajo de la pantalla: veinte divisiones, tu nivel en una punta y el que sigue en la otra
function Z.experiencia(p, x, y, ancho)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(ancho, 32)
	f:EnableMouse(true)
	local b = Z.avance(f, 15, 8, ancho - 30, 16)
	b.barra:SetVertexColor(0.78, 0.4, 1)
	local r = {}
	for k = 1, 19 do
		r[k] = imagen(b, BLANCO, "OVERLAY")
		r[k]:SetVertexColor(0, 0, 0, 0.5)
		poner(r[k], 1.7 + (ancho - 33.4) * k / 20 - 0.5, 1.7, 1, 12.6)
	end
	local puntas = { Z.numero(f, 16, 0, 32, 15), Z.numero(f, ancho - 16, 0, 32, 15) }
	for _, q in ipairs(puntas) do q:SetFrameLevel(b:GetFrameLevel() + 3) end
	f.barra = b
	-- sin tope de experiencia (nivel máximo), la barra va llena y una sola punta
	function f:Poner(nivel, xp, tope)
		local hay = tope > 0
		puntas[1]:Poner(nivel, "FFD35A")
		puntas[2]:SetShown(hay)
		if hay then puntas[2]:Poner(nivel + 1, "FFD35A") end
		b:Poner(hay and xp / tope or 1, "", nivel)
		self.dice, self.que = "Experiencia", hay and string.format("%d de %d (%d%%)", xp, tope, xp / tope * 100) or "Llegaste al nivel máximo."
	end
	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(self.dice)
		G.CL(self.que, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return f
end
