-- Más piezas de las páginas: lo que se escribe con tinta (etiquetas e índice), la barra de avance de la ruta y el sello de lacre.
-- La regla: lo que tiene metal se toca. Lo escrito en tinta con un punto de color solo informa. El índice se toca, y por eso reacciona al apuntarlo y nunca lleva recuadro.
local _, G = ...
local Z = G.Piezas_
local A = G.Animar
local ARTE, hex = Z.ARTE, Z.hex

-- el color de cada etiqueta, más oscuro para que se lea sobre el papel
local TINTAS = {
	["2F8A36"] = "17480C", ["3F9A3F"] = "17480C", ["C06A10"] = "8C4208", ["E0761A"] = "8C4208", ["B89410"] = "6E5000", ["B0241A"] = "8C140A", ["A83020"] = "8C140A", ["8F2A1A"] = "8C140A",
	["2A6CB8"] = "184280", ["7E44B8"] = "5F2496", ["A83A80"] = "7A1F58", ["1F8080"] = "0C5050", ["7A6038"] = "5A4014", ["7A5A30"] = "5A4014", ["7A4A1C"] = "4F1404", ["6A4418"] = "4F1404",
	["6A6A6A"] = "4A4540", ["7A7A7A"] = "4A4540",
}
-- y sobre los fondos oscuros, más claro
local LUCES = { ["2F8A36"] = "8CE58A", ["2A6CB8"] = "9CCBFF", ["6A6A6A"] = "D0D0D0", ["8F2A1A"] = "FFA890", ["C06A10"] = "FFC080", ["1F8080"] = "9CE8E0" }
Z.TINTAS = TINTAS

-- Un aviso que no se toca: tinta, y adelante un punto de su color. El recuadro queda para lo que se puede tocar. clara: sobre un fondo oscuro.
-- lado: contra qué borde va escrito, "LEFT" (lo común), "RIGHT" o "CENTER". liso: sin punto, para un número suelto.
local PUNTO = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
function Z.etiqueta(p, x, y, ancho, alto, tam, clara, lado, liso)
	local f = CreateFrame("Frame", nil, p)
	f:SetSize(ancho, alto)
	f:SetPoint("TOPLEFT", x, -y)
	lado = lado or "LEFT"
	local mide = liso and 0 or 7
	local sangria = liso and 0 or mide + 5
	f.t = Z.texto(f, tam or 12, Z.TINTA, lado, ancho - sangria)
	if clara then Z.sombra(f.t) end
	if lado == "RIGHT" then f.t:SetPoint("RIGHT", 0, 0.5) elseif lado == "CENTER" then f.t:SetPoint("CENTER", sangria / 2, 0.5) else f.t:SetPoint("LEFT", sangria, 0.5) end
	if not liso then
		f.punto = Z.imagen(f, PUNTO, "ARTWORK")
		f.punto:SetSize(mide, mide)
		f.orla = Z.imagen(f, PUNTO, "BORDER") -- un filo oscuro: el punto se ve también sobre el papel claro
		f.orla:SetSize(mide + 2, mide + 2)
		f.orla:SetPoint("CENTER", f.punto)
		f.orla:SetVertexColor(0.16, 0.08, 0.02, clara and 0.9 or 0.6)
	end
	function f:Poner(t, h)
		self.t:SetText(t)
		if self.punto then -- pegado a lo escrito
			local w = math.min(self.t:GetWidth(), self.t:GetUnboundedStringWidth())
			self.punto:ClearAllPoints()
			if lado == "RIGHT" then self.punto:SetPoint("RIGHT", -w - 5, 0)
			elseif lado == "CENTER" then self.punto:SetPoint("CENTER", -w / 2 - 1, 0)
			else self.punto:SetPoint("LEFT", 1, 0) end
		end
		if not h then return end
		self.t:SetTextColor(hex(clara and (LUCES[h] or "FFFFFF") or TINTAS[h] or h))
		if self.punto then self.punto:SetVertexColor(hex(clara and LUCES[h] or h)) end
	end
	return f
end

-- El índice: las secciones de una hoja, escritas con tinta. La elegida va en rojo, con un trazo de pluma que se desliza hasta la nueva.
-- T: { { nombre, qué hay ahí, dibujito (opcional: un número de Vistas.tga, que va en tinta, o un ícono del juego, en colores), título del cartel (opcional) }, ... }. alTocar(k). porQueNo(k): por qué una está apagada.
-- cada: ancho fijo de cada una, desde la izquierda; sin eso se reparten todo el ancho.
local OSCURA, ROJA, DIBUJO = "4A2A12", "7A0F08", 14
function Z.indice(p, x, y, ancho, alto, T, alTocar, porQueNo, letra, cada)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(ancho, alto)
	local raya = Z.imagen(f, ARTE .. "RayaFina.tga", "BACKGROUND")
	raya:SetVertexColor(100 / 255, 60 / 255, 26 / 255, 0.55)
	local medio = Z.imagen(f, ARTE .. "Trazo.tga", "BORDER") -- el que asoma al apuntar
	local trazo = Z.imagen(f, ARTE .. "Trazo.tga", "ARTWORK")
	for _, t in ipairs({ medio, trazo }) do
		t:SetVertexColor(138 / 255, 20 / 255, 16 / 255)
		t:Hide()
	end
	medio:SetAlpha(0.4)
	f.b, f.trazo, f.nombres = {}, trazo, {}
	local function bajo(t, izq, an) Z.poner(t, izq, alto - 9, an, 9) end
	for k, q in ipairs(T) do
		local b = CreateFrame("Button", nil, f)
		b.t = Z.texto(b, letra or 14, OSCURA, "CENTER")
		if q[3] then
			b.color = type(q[3]) == "string"
			if b.color then b.d = Z.imagen(b, "Interface\\Icons\\" .. q[3], "ARTWORK", 0.07, 0.93, 0.07, 0.93)
			else b.d = Z.imagen(b, ARTE .. "Vistas.tga", "ARTWORK", q[3] / 8, (q[3] + 1) / 8, 0, 1) end
			b.d:SetSize(DIBUJO, DIBUJO)
			if b.color then -- el mismo marquito que los demás íconos
				b.marco = Z.imagen(b, "Interface\\Buttons\\UI-Quickslot2", "OVERLAY", 0.17, 0.83, 0.17, 0.83)
				b.marco:SetPoint("TOPLEFT", b.d, -2, 2)
				b.marco:SetPoint("BOTTOMRIGHT", b.d, 2, -2)
			end
		end
		f.nombres[k] = q[1]
		if b.SetMotionScriptsWhileDisabled then b:SetMotionScriptsWhileDisabled(true) end
		local function tinte(encima)
			local r1, g1, b1 = hex((f.elegida == k or encima and b.hay) and ROJA or OSCURA)
			b.t:SetTextColor(r1, g1, b1)
			b.t:SetAlpha(b.hay and 1 or 0.42)
			if b.d then
				if not b.color then b.d:SetVertexColor(r1, g1, b1) end
				b.d:SetAlpha(b.hay and 1 or 0.42)
				if b.marco then b.marco:SetAlpha(b.hay and 1 or 0.42) end
			end
		end
		b.tinte = tinte
		b:SetScript("OnEnter", function(self)
			tinte(true)
			if self.hay and f.elegida ~= k then
				bajo(medio, self.x + self.w * 0.05, self.w * 0.9)
				medio:Show()
			end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT(q[4] or f.nombres[k])
			G.CL(self.hay and q[2] or porQueNo and porQueNo(k) or q[2], 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function()
			tinte(false)
			medio:Hide()
			GameTooltip:Hide()
		end)
		b:SetScript("OnClick", function(self)
			if not self.hay then return end
			Z.sonar("boton")
			medio:Hide()
			alTocar(k)
		end)
		f.b[k] = b
	end
	-- reparte las palabras en el ancho. corto: solo los dibujitos
	function f:Medir(w, corto)
		self:SetWidth(w)
		Z.poner(raya, 0, alto - 6, w, 4)
		local tam, suma, W = (letra or 14) + 1, nil, {}
		repeat -- con una letra más ancha, un punto menos para todas
			tam, suma = tam - 1, 0
			for k, b in ipairs(self.b) do
				b.t.cuerpo = tam
				b.t:SetText(corto and "" or self.nombres[k])
				W[k] = (corto and 0 or math.ceil(b.t:GetUnboundedStringWidth())) + (b.d and DIBUJO + (corto and 0 or 5) or 0)
				suma = suma + W[k]
			end
		until suma + 10 * #T <= w or tam <= 11
		local aire, va = (w - suma) / #T, 0
		for k, b in ipairs(self.b) do
			b.x, b.w = va, cada and not corto and cada or W[k] + aire
			b:ClearAllPoints()
			b:SetPoint("TOPLEFT", va, 0)
			b:SetSize(b.w, alto) -- se toca en todo el alto de la fila
			b.t:ClearAllPoints()
			b.t:SetPoint("CENTER", b.d and (DIBUJO + 5) / 2 or 0, 1)
			if b.d then b.d:SetPoint("LEFT", (b.w - W[k]) / 2, 0) end
			va = va + b.w
		end
		self.medida = w .. (corto and "c" or "")
		self.vx = nil
		trazo:Hide()
	end
	function f:Nombre(k, t)
		if self.nombres[k] == t then return end
		self.nombres[k] = t
		self.medida = nil
	end
	f:Medir(ancho)
	-- cual: la elegida. hay(k): si esa sección tiene algo
	function f:Poner(cual, hay)
		if not self.medida then self:Medir(self:GetWidth()) end -- cambió un nombre
		local antes = self.elegida
		self.elegida = cual
		for k, b in ipairs(self.b) do
			b.hay = hay == nil or hay(k) and true or false
			b:SetEnabled(b.hay)
			b.tinte(false)
		end
		local b = self.b[cual]
		trazo:SetShown(b ~= nil)
		if not b or antes == cual and A.Moviendo(trazo) then return end
		local x1, w1 = b.x + b.w * 0.05, b.w * 0.9
		local x0, w0 = self.vx, self.vw
		self.vx, self.vw = x1, w1
		if not x0 or antes == cual or not self:IsVisible() then
			A.Cortar(trazo)
			return bajo(trazo, x1, w1)
		end
		A.Ir(trazo, A.CORTO, function(q) bajo(trazo, x0 + (x1 - x0) * q, w0 + (w1 - w0) * q) end, A.suave)
	end
	return f
end

-- La barra de un oficio, como la del juego, con lo que falta escrito adentro.
-- Poner(parte de 0 a 1, texto, de): con el mismo "de" el relleno avanza hasta el valor nuevo; con otro, cambia sin moverse.
function Z.avance(p, x, y, ancho, alto)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(ancho, alto)
	local fondo, marco = Z.imagen(f, ARTE .. "BarraFondo.tga", "BACKGROUND"), Z.imagen(f, ARTE .. "BarraMarco.tga", "ARTWORK")
	for _, t in ipairs({ fondo, marco }) do t:SetPoint("CENTER") end
	local b = Z.imagen(f, "Interface\\TargetingFrame\\UI-StatusBar", "BORDER")
	b:SetPoint("TOPLEFT", 1.7, -1.7)
	b:SetHeight(alto - 3.4)
	b:SetVertexColor(50 / 255, 71 / 255, 201 / 255)
	f.barra = b
	f.t = Z.sombra(Z.texto(f, 11, "FFFFFF", "CENTER", ancho - 14))
	f.t:SetPoint("CENTER", 0, 0.5)
	local va, meta = 0, nil
	local function dibujar(v)
		va = v
		b:SetShown(v > 0.004)
		b:SetWidth(math.max(1, (f.ancho - 3.4) * math.min(1, v)))
		b:SetTexCoord(0, math.max(0.01, math.min(1, v)), 0, 1)
	end
	function f:Ancho(w)
		if w == self.ancho then return end
		self.ancho = w
		self:SetWidth(w)
		for _, t in ipairs({ fondo, marco }) do t:SetSize(w * 1.0407, alto * 2.222) end
		self.t.ancho = w - 14
		self.t:SetWidth(w - 14)
		dibujar(va)
	end
	function f:Poner(v, t, de)
		self.t:SetText(t or "")
		v = math.max(0, math.min(1, v))
		local desde = de ~= nil and de == self.de and self:IsVisible() and va or nil
		self.de = de
		if desde and v == meta then return end
		meta = v
		if not desde then
			A.Cortar(self)
			return dibujar(v)
		end
		A.Ir(self, Z.LLENAR, function(q) dibujar(desde + (v - desde) * q) end)
	end
	f:Ancho(ancho)
	return f
end
function Z.faltan(n) return n <= 0 and "Listo" or n == 1 and "Te falta 1 punto" or "Te faltan " .. n .. " puntos" end

-- El sello de lacre: cae sobre un renglón terminado, queda un segundo y se va. x, y: el centro, en p.
function Z.sello(p)
	local f = CreateFrame("Frame", nil, p)
	f:SetSize(78, 78)
	local t = Z.imagen(f, ARTE .. "Sello.tga", "OVERLAY")
	t:SetPoint("CENTER")
	t:SetSize(78, 78)
	t:SetRotation(math.rad(11))
	f:Hide()
	local cae, queda, va = 0.2, 1, 0.25
	function f:Caer(x, y, alIrse, fin)
		self:ClearAllPoints()
		self:SetPoint("CENTER", p, "TOPLEFT", x, -y)
		self:SetFrameLevel(p:GetFrameLevel() + 20)
		self:Show()
		local todo, golpe, yendo = cae + queda + va, nil, nil
		A.Ir(self, todo, function(q)
			local s = q * todo
			local k = math.min(1, s / cae)
			local e = 1.7 - 0.7 * k * k
			if s > cae then e = 1 - 0.05 * math.sin(math.pi * math.min(1, (s - cae) / 0.15)) end
			t:SetSize(78 * e, 78 * e)
			if s >= cae and not golpe then
				golpe = true
				Z.sonar("listo")
			end
			local r = math.max(0, (s - cae - queda) / va)
			if r > 0 and not yendo then
				yendo = true
				if alIrse then alIrse(va) end
			end
			f:SetAlpha(math.min(1, k * 2) * (1 - math.min(1, r)))
		end, function(q) return q end, 0, function()
			f:Hide()
			if fin then fin() end
		end)
	end
	function f:Cortar()
		A.Cortar(self)
		self:Hide()
	end
	return f
end
