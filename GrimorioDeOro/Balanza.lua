-- Rendir cuentas. La balanza del Diario: lo que te dije contra lo que cobraste. Y "Tus recibos": por qué le corregí el precio a un objeto.
local _, G = ...
local L = G.Libro
local Z, A = L.piezas, G.Animar
local en = Z.en
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
local B = {}
G.Balanza = B
local HOJA_ = Z.ARTE .. "Balanza.tga"
local DONDE = { viga = { 0, 0, 512, 40 }, pie = { 0, 40, 200, 288 }, plato = { 200, 40, 216, 176 }, moneda = { 420, 40, 48, 28 }, pluma = { 420, 70, 90, 90 }, papel = { 204, 222, 200, 158 }, falta = { 2, 330, 200, 152 }, vara = { 240, 484, 236, 26 } }
local function dibujo(p, cual, capa, sub)
	local d = DONDE[cual]
	local t = Z.imagen(p, HOJA_, capa, d[1] / 512, (d[1] + d[3]) / 512, d[2] / 512, (d[2] + d[4]) / 512)
	if sub then t:SetDrawLayer(capa, sub) end
	return t
end
local function plata(c) return G.Plata(c / 100) end
-- en los totales, desde un oro alcanza con las platas
local function redondo(c) return c >= 10000 and plata(math.floor(c / 100 + 0.5) * 100) or plata(c) end

-- una raya a mano sobre un texto alineado a la derecha o al medio
function Z.tachar(p, t)
	local r = Z.imagen(p, Z.ARTE .. "Trazo.tga", "OVERLAY")
	r:SetVertexColor(Z.hex("8A1410"))
	function r:Ver(si)
		self:SetShown(si)
		if not si then return end
		local w, alto = math.ceil(t:GetUnboundedStringWidth()) + 8, t.cuerpo
		self:SetSize(w, math.max(5, alto * 0.42))
		self:ClearAllPoints()
		local lado = t:GetJustifyH()
		if lado == "RIGHT" then self:SetPoint("RIGHT", t, "RIGHT", 4, -0.5) elseif lado == "CENTER" then self:SetPoint("CENTER", t, "CENTER", 0, -0.5) else self:SetPoint("LEFT", t, "LEFT", -4, -0.5) end
	end
	r:Hide()
	return r
end
-- cuánto cobraste contra lo que te dije: al medio, justo; a la izquierda, menos; a la derecha, más
local function vara(p, x, y, ancho)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(ancho, ancho * 26 / 236)
	f:EnableMouse(false)
	dibujo(f, "vara", "ARTWORK"):SetAllPoints()
	local a = Z.dibujoSuelto(f, "aguja", "OVERLAY")
	a:SetSize(12, 24)
	function f:Poner(r)
		local v = math.max(0.05, math.min(0.95, 0.5 + (r - 1) * 1.1))
		a:SetPoint("CENTER", f, "LEFT", ancho * v, 0)
	end
	return f
end

-- ---- la balanza: el eje, el largo de cada brazo y hasta dónde se inclina
local EJE_X, EJE_Y, BRAZO, TOPE, MONEDAS = H / 2, 116, 133, math.rad(8), 24
local FILAS, ALTO = 5, 38
local function hacerPlato(p)
	local f = CreateFrame("Frame", nil, p)
	f:SetSize(117, 95)
	f.m = {}
	for k = 1, MONEDAS do
		local t = dibujo(f, "moneda", "ARTWORK", math.min(7, math.floor((k - 1) / 4)))
		t:SetSize(25, 14.6)
		local fila = math.floor((k - 1) / 4)
		t.x, t.y = ((k - 1) % 4 - 1.5) * 13.5 + (fila % 2 == 0 and -1.5 or 1.5), -(67 - fila * 6.2)
		t:SetPoint("CENTER", f, "TOP", t.x, t.y)
		f.m[k] = t
	end
	local plato = dibujo(f, "plato", "OVERLAY")
	plato:SetAllPoints()
	f.a = Z.texto(f, 13, Z.SUAVE, "CENTER", 130)
	f.a:SetPoint("TOP", f, "BOTTOM", 0, -1)
	f.v = Z.texto(f, 18, Z.TINTA, "CENTER", 150)
	f.v:SetPoint("TOP", f, "BOTTOM", 0, -16)
	return f
end
function B.Hacer(p)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", M, 0)
	f:SetSize(H + 24, p:GetHeight())
	local pie = dibujo(f, "pie", "BACKGROUND")
	Z.poner(pie, EJE_X - 52.5, EJE_Y - 16, 105, 151)
	local alto = CreateFrame("Frame", nil, f) -- la viga pasa por delante del pie
	alto:SetAllPoints()
	local viga = dibujo(alto, "viga", "ARTWORK")
	local perno = dibujo(alto, "pie", "OVERLAY") -- y la perilla, por delante de la viga
	perno:SetTexCoord(70 / 512, 130 / 512, 40 / 512, 80 / 512)
	Z.poner(perno, EJE_X - 52.5 + 70 * 0.525, EJE_Y - 16, 31.5, 21)
	f.p = { hacerPlato(f), hacerPlato(f) }
	f.p[1].a:SetText("Te dije")
	f.p[2].a:SetText("Vendiste")
	f.p[2].v:SetTextColor(Z.hex(Z.VERDE)) -- lo que ganaste
	-- inclina la viga y cuelga los platos de sus puntas. Positivo: pesa más la izquierda
	local va = 0
	local function inclinar(g)
		va = g
		local c, s = math.cos(g), math.sin(g)
		local function punta(x, y) return EJE_X + x * c + y * s, EJE_Y - x * s + y * c end
		local w, h1, h2 = 137, -11, 11
		local x1, y1 = punta(-w, h1)
		local x2, y2 = punta(-w, h2)
		local x3, y3 = punta(w, h1)
		local x4, y4 = punta(w, h2)
		A.Cuadro(viga, x1, y1, x2, y2, x3, y3, x4, y4)
		for k, q in ipairs(f.p) do
			local x, y = punta(k == 1 and -BRAZO or BRAZO, 4)
			q:SetPoint("TOP", f, "TOPLEFT", x, -(y - 2))
		end
	end
	f.titulo = en(f, 0, 267, 17, Z.VINO, "CENTER", H, nil, true)
	f.menos, f.mas = en(f, 246, 291, 11, Z.SUAVE, "LEFT", 60), en(f, 306, 291, 11, Z.SUAVE, "RIGHT", 58)
	f.menos:SetText("Menos")
	f.mas:SetText("Más")
	f.f = {}
	for k = 1, FILAS + 1 do -- el último entra solo mientras la lista corre
		local r = Z.renglon(f, k, 0, 306 + (k - 1) * ALTO, H, ALTO - 1)
		r.icono = Z.icono(r, 28, 5, 4.5)
		r.n = en(r, 42, 3, 14, Z.TINTA, "LEFT", 196)
		r.d = en(r, 42, 21, 11, Z.SUAVE, "LEFT", 196)
		r.vara = vara(r, 246, 12, 118)
		r.v = en(r, H - 82, 9, 15, Z.VERDE, "RIGHT", 76)
		r:SetScript("OnClick", function(self) L.VerObjeto(self.id) end)
		f.f[k] = r
	end
	f.baja = Z.bajar(f, H + 4, 306, FILAS * ALTO, function() L.Refrescar() end)
	f.baja.Fluida(ALTO, f.f)
	f.nada = en(f, 60, 312, 15, Z.TINTA, "CENTER", H - 120, 2)
	f.nada2 = en(f, 60, 356, 12, Z.SUAVE, "CENTER", H - 120, 3)
	f.adorno = Z.adorno(f, H / 2, 420)
	local firma
	-- de, a: los días que se miran. estrena: recién se abre la hoja o se eligió esta vista
	function f:Ver(de, a, estrena)
		local R = G.Ventas.Balanza(de, a)
		local hay = R.n > 0
		self.titulo:SetText(hay and "Acerté " .. R.bien .. " de " .. R.n or "")
		for _, x in ipairs({ self.menos, self.mas }) do x:SetShown(hay) end
		self.nada:SetText(hay and "" or "Todavía no hay nada que pesar.")
		self.nada2:SetText(hay and "" or "Cuando publiques algo que te aconsejo vender y cobres la venta, acá la comparo con lo que te dije.")
		self.adorno:SetShown(not hay)
		local van = self.baja.ajustar(R.n, FILAS)
		for k, r in ipairs(self.f) do
			local e = self.baja.Cabe(k) and R.L[van + k] or nil
			r:SetShown(e ~= nil)
			if e then
				r.id = e.id
				r.icono:SetTexture(C_Item.GetItemIconByID(e.id))
				r.n:SetTextColor(Z.hex(Z.CALIDAD[C_Item.GetItemQualityByID(e.id)] or Z.TINTA))
				Z.nombre(r.n, e.q .. " × " .. G.Con(e.nombre, e.id), 14, true, 11, 10)
				local dos = r.n.renglones and r.n:GetUnboundedStringWidth() > 196
				r.n:SetPoint("TOPLEFT", 42, dos and -1 or -3)
				r.d:SetPoint("TOPLEFT", 42, dos and -23 or -20)
				r.d:SetText("Te dije " .. redondo(e.dije))
				r.vara:Poner(e.dije > 0 and e.cobre / e.dije or 1)
				r.v:SetText(redondo(e.cobre))
				r.notas = { e.bien and "Acerté: quedó a menos del 15%." or e.cobre > e.dije and "Te pagaron más de lo que te dije." or "Te pagaron menos de lo que te dije.", "Son precios de venta, sin descontar la comisión.", "Clic para ver el objeto." }
			end
		end
		-- los platos: el que más pesa, lleno
		local tope = math.max(R.dije, R.cobre)
		local meta = hay and math.max(-TOPE, math.min(TOPE, (R.dije - R.cobre) / math.max(1, R.dije) * 0.8)) or 0
		local n = {}
		for k, c in ipairs({ R.dije, R.cobre }) do
			n[k] = c > 0 and math.max(3, math.floor(c / tope * (MONEDAS - 2) + 0.5)) or 0
			self.p[k].a:SetShown(hay)
			self.p[k].v:SetText(c > 0 and redondo(c) or "")
		end
		local nueva = table.concat({ de, a, R.dije, R.cobre }, ";")
		if nueva == firma and not estrena then
			if not A.Moviendo(self) then inclinar(meta) end
			return
		end
		local antes = estrena and 0 or va
		firma = nueva
		-- caen las monedas y la viga se acomoda, cada vez con menos vaivén
		A.Ir(self, 1.5, function(t)
			local cae = math.min(1, t / 0.4)
			for k, q in ipairs(self.p) do
				for j, m in ipairs(q.m) do
					local v = math.max(0, math.min(1, (cae * (n[k] + 5) - j + 1) / 5))
					m:SetPoint("CENTER", q, "TOP", m.x, m.y + 30 * (1 - v * v)) -- cae, cada vez más rápido, hasta su lugar en la pila
					m:SetShown(j <= n[k] and v > 0)
					m:SetAlpha(math.min(1, v * 2.5))
				end
			end
			local g = math.max(0, (t - 0.12) / 0.88)
			inclinar(t >= 1 and meta or antes + (meta - antes) * (1 - math.exp(-5.5 * g) * math.cos(11 * g)) )
		end, function(q) return q end, L.espera or 0)
	end
	f:HookScript("OnHide", function(self) A.Cortar(self) firma = nil end)
	inclinar(0)
	return f
end

-- ---- "Tus recibos": el precio viejo tachado, el nuevo escrito a mano, y las ventas tuyas que lo corrigieron
local PAPEL_W, PAPEL_H = 138, 109
local function haceCuanto(t)
	local function dia(x) local d = date("*t", x) return time({ year = d.year, month = d.month, day = d.day, hour = 12 }) end
	local n = math.floor((dia(time()) - dia(t)) / 86400 + 0.5)
	return n <= 0 and "hoy" or n == 1 and "ayer" or "hace " .. n .. " días"
end
-- lo que se sabe de un objeto que se vende en la subasta: sus recibos, y si alcanzan. Sin ninguno, nada
function B.De(o)
	if not o or o.act ~= "Subasta" or o.var or o.solo then return end
	local T = G.Ventas.Recibos(o.id)
	if #T == 0 then return end
	return { L = T, falta = math.max(0, G.Ventas.PIDE - #T), antes = o.antes, media = o.pq and o.pq.mias and o.pq.mias.media }
end
function B.Recibos(p, alVolver)
	local f = CreateFrame("Frame", nil, p)
	f:SetPoint("TOPLEFT", D, 0)
	f:SetSize(H + 24, p:GetHeight())
	f:EnableMouse(true)
	f.t = Z.titulo(f, 0, "")
	f.volver = Z.volver(f, H, "Volver a Hacer oro", alVolver)
	f.t.ancho = H - f.volver.ancho - 8
	f.t:SetWidth(f.t.ancho)
	f.sub = en(f, 0, 54, 12, Z.SUAVE, "CENTER", H)
	f.viejo = en(f, 0, 78, 21, "6A4A20", "CENTER", H)
	f.raya = Z.tachar(f, f.viejo)
	f.nuevo = en(f, 0, 106, 32, Z.TINTA, "CENTER", H)
	f.pluma = dibujo(f, "pluma", "ARTWORK")
	f.pluma:SetSize(38, 38)
	f.dice = en(f, 0, 164, 15, Z.TINTA, "CENTER", H)
	f.r = {}
	for k = 1, G.Ventas.PIDE do
		local r = CreateFrame("Frame", nil, f)
		r:SetSize(PAPEL_W, PAPEL_H)
		r.x, r.y = (k - 1) * (PAPEL_W + (H - 3 * PAPEL_W) / 2), 204 + ({ 3, 0, 2 })[k]
		r:SetPoint("TOPLEFT", r.x, -r.y)
		r.hueco = dibujo(r, "falta", "BACKGROUND")
		r.hueco:SetAllPoints()
		local q = CreateFrame("Frame", nil, r) -- el papel con lo escrito: es lo que cae
		q:SetSize(PAPEL_W, PAPEL_H)
		q.papel = dibujo(q, "papel", "BACKGROUND")
		q.papel:SetAllPoints()
		q.a = en(q, 4, 13, 14, Z.TINTA, "CENTER", PAPEL_W - 8)
		q.v = en(q, 4, 38, 20, Z.VERDE, "CENTER", PAPEL_W - 8)
		q.b = en(q, 4, 77, 13, "6A4A20", "CENTER", PAPEL_W - 8)
		q.lacre = Z.pieza(q, "gota", 24, "OVERLAY")
		q.lacre:ClearAllPoints()
		q.lacre:SetPoint("CENTER", q, "TOP", 0, -3)
		r.q, f.r[k] = q, r
		r.falta = en(r, 4, 45, 14, Z.SUAVE, "CENTER", PAPEL_W - 8)
		r.falta:SetText("falta una venta")
	end
	f.por = Z.pregunta(f, 0, 162, "Por qué este precio")
	f.ver = Z.boton(f, H / 2 - 80, 346, 160, 26, "Ver el objeto", nil, function() L.VerObjeto(f.id) end, 13)
	f.adorno = Z.adorno(f, H / 2, 446)
	local ultimo
	function f:Mostrar(o)
		local e = B.De(o)
		self:SetShown(e ~= nil)
		if not e then ultimo = nil return end
		self.id = o.id
		local n = #e.L
		self.t:SetTextColor(Z.hex(Z.CALIDAD[o.calidad] or Z.VINO))
		Z.nombre(self.t, o.nombre, 25, true, 18, 15)
		self.sub:SetText("Mi precio por cada uno")
		self.viejo:SetText(e.antes and G.Plata(e.antes) or "")
		self.nuevo:SetText(G.Plata(o.precio))
		self.pluma:SetShown(e.antes ~= nil)
		self.pluma:SetPoint("LEFT", self.nuevo, "CENTER", math.ceil(self.nuevo:GetUnboundedStringWidth()) / 2 + 14, 4)
		self.dice:SetText(e.antes and "Lo corregí por tus últimas tres ventas:" or e.falta > 0 and (e.falta == 1 and "Me falta 1 venta tuya para aprender:" or "Me faltan " .. e.falta .. " ventas tuyas para aprender:") or "Tus últimas tres ventas:")
		for k, r in ipairs(self.r) do
			local x = e.L[k]
			r.q:SetShown(x ~= nil)
			r.hueco:SetShown(x == nil)
			r.falta:SetShown(x == nil)
			if x then
				r.q.a:SetText(x[2] > 1 and x[2] .. " vendidos" or "Vendido")
				r.q.v:SetText(plata(math.floor(x[1] + 0.5)))
				r.q.b:SetText((x[2] > 1 and "cada uno, " or "") .. haceCuanto(x[3]))
			end
		end
		self.por:Mostrar(H / 2 + math.ceil(self.dice:GetUnboundedStringWidth()) / 2 + 8, e.antes and (e.media > e.antes and "A vos te pagan más de lo que dice la subasta." or o.precio >= (e.antes + e.media) / 2 + 0.01 and "Nunca te digo menos de lo que paga un vendedor." or "En la subasta piden más de lo que a vos te pagan.")
			or e.falta > 0 and "Por ahora, es el precio de la subasta." or G.AJUSTES.corrige and "Te pagan lo mismo que dice la subasta." or "No lo corrijo: lo apagaste en Opciones.")
		-- al abrirlos: se tacha el viejo, se escribe el nuevo y caen los recibos
		local clave = o.id .. ";" .. n .. ";" .. tostring(e.antes)
		self.raya:Ver(e.antes ~= nil)
		local w = self.raya:GetWidth()
		if clave == ultimo then return end
		ultimo = clave
		A.Ir(self, 0.95, function(t)
			local a, b = math.min(1, t / 0.25), math.max(0, math.min(1, (t - 0.2) / 0.25))
			if e.antes then
				self.raya:ClearAllPoints()
				self.raya:SetPoint("LEFT", self.viejo, "CENTER", -w / 2, -0.5)
				self.raya:SetWidth(math.max(1, w * a))
			end
			self.nuevo:SetAlpha(b)
			self.pluma:SetAlpha(b)
			for k, r in ipairs(self.r) do
				local v = math.max(0, math.min(1, (t - 0.3 - k * 0.12) / 0.28))
				r.q:SetPoint("TOPLEFT", 0, 16 * (1 - v) ^ 2)
				r.q:SetAlpha(v)
			end
		end, function(q) return q end, L.espera or 0)
	end
	f:HookScript("OnHide", function() ultimo = nil end)
	f:Hide()
	return f
end
