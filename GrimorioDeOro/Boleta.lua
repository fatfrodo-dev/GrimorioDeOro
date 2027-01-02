-- La boleta de "Fabricá para vender": un renglón por receta que se despliega y muestra la cuenta, con lo que ya tenés descontado. Se abre una por vez.
-- La usan la tarjeta de "Hacer oro" y su hoja entera. Las cuentas las hace Plan.lua (boletas): acá solo se escriben.
local _, G = ...
local L = G.Libro
local Z, A = L.piezas, G.Animar
local en, renglon = Z.en, Z.renglon
local ROJO = "8F1A0A"
local ALTO, TITULOS, MATERIAL, NOTA, TOTALES, CANTIDAD, MAXIMO = 49, 17, 20, 11, 60, 26, 8
local PIE, SANGRIA = 29, 26
local B = { ALTO = ALTO, PIE = PIE }
L.Boleta = B
B.abierta = nil -- la receta que está desplegada

-- "Hacé 15 Elixir…": lo que sale, no cuántas veces. Fundir bronce son barras.
function B.Que(e)
	local r = e.r
	local n = e.n * math.max(1, r.qty or 1)
	if (r.qty or 1) > 1 or r.es:find("^Fundir ") then return n, r.q and G.Con(r.q.nombre, r.id) or r.es end
	return n, r.es
end
local function nota(x) -- lo que hay que saber de un material, en un renglón corto
	if x.guarda then return "Guardás " .. x.guarda[1] .. " para " .. x.guarda[2] end
	if x.compra > 0 and x.q.L == "Fundila vos" and x.q.ra < x.q.F then return "Comprá la mena y fundila" end
	if x.compra > 0 and x.q.L == "Fabricala vos" and (x.q.F <= 0 or x.q.ra < x.q.F - 1e-9) then return "Comprá los materiales y hacela vos" end
end
local function altoHoja(e, sinNotas)
	local h = 14 + TITULOS + TOTALES + CANTIDAD
	for _, x in ipairs(e.mats) do h = h + MATERIAL + (not sinNotas and nota(x) and NOTA or 0) end
	if e.fijo and e.gasto < 0.005 then h = h - 18 end
	return h
end
-- ---- la parte que se despliega
local function hacerHoja(f, w)
	local c = CreateFrame("Frame", nil, f)
	c:SetPoint("TOPLEFT", 0, -ALTO)
	c:SetSize(w, 1)
	c:SetClipsChildren(true)
	local W = w - SANGRIA - 6
	local m = Z.marco(c, SANGRIA, 0, W, 100, "FFFBEC", 0.85, "B08A48")
	c.m, c.L = m, {}
	c.t1 = en(m, 150, 7, 11, Z.SUAVE, "RIGHT", 62)
	c.t1:SetText("Tuyas")
	c.t2 = en(m, 244, 7, 11, Z.SUAVE, "RIGHT", 62)
	c.t2:SetText("Comprás")
	c.raya = Z.raya(m, "8A6A3A", 8, 22, W - 16, 1)
	for k = 1, MAXIMO do
		local b = CreateFrame("Button", nil, m)
		b:SetSize(W - 12, MATERIAL)
		b.luz = Z.imagen(b, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "HIGHLIGHT")
		b.luz:SetBlendMode("ADD")
		b.luz:SetAllPoints()
		b.luz:SetAlpha(0.5)
		b.i = Z.icono(b, 16, 3, 2)
		b.n = en(b, 25, 3, 12, Z.TINTA, "LEFT", 140)
		b.d = en(b, 25, MATERIAL - 3, 10, Z.VINO, "LEFT", 200)
		b.tuyas = en(b, 150, 3, 13, Z.VERDE, "RIGHT", 56)
		-- lo que hay que ir a buscar al banco
		b.cofre = Z.poner(Z.imagen(b, "Interface\\Icons\\INV_Box_02", "ARTWORK"), 209, 2, 15, 15)
		b.banco = en(b, 226, 4, 11, Z.VINO, "LEFT", 24)
		b.compra = en(b, 244, 3, 13, Z.TINTA, "RIGHT", 56)
		b.tilde = Z.poner(Z.imagen(b, "Interface\\RaidFrame\\ReadyCheck-Ready", "ARTWORK"), 285, 3, 14, 14)
		b.paq = en(b, 303, 4, 11, Z.SUAVE, "LEFT", 34)
		b.v = en(b, W - 114, 3, 12, Z.TINTA, "RIGHT", 98)
		b:SetScript("OnEnter", function(self)
			local x = self.x
			if not x then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetItemByID(x.q.id)
			G.CL("Cada una lleva " .. x.por .. ".", 1, 1, 1)
			if x.banco > 0 then G.CL("Buscá " .. x.banco .. " en tu banco.", 1, 1, 1) end
			local v = x.compra > 0 and x.q.vb > 0 and x.q.ra >= x.q.vb - 1e-9 and G.Vende(x.q.id)
			if v then G.CL("Lo vende " .. v[1] .. ", en " .. v[2] .. (x.pila > 1 and ", de a " .. x.pila or "") .. ".", 1, 1, 1, true)
			elseif x.compra > 0 and x.q.I == "Hoy barato" then G.CL("Hoy está muy barato: revisá cuántos quedan a ese precio.", 1, 1, 1, true) end
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:SetScript("OnClick", function(self)
			Z.sonar("elegir")
			L.VerObjeto(self.x.q.id)
		end)
		c.L[k] = b
	end
	local function total(t, tam, h)
		local o = CreateFrame("Frame", nil, m)
		o:SetSize(W - 12, 18)
		o.t = en(o, 3, 2, tam, Z.TINTA, "LEFT", 220)
		o.t:SetText(t)
		o.v = en(o, W - 134, 2, tam, h, "RIGHT", 118)
		return o
	end
	c.gastas, c.cobras, c.queda = total("Gastás", 12, ROJO), total("Cobrás al vender todo", 12, Z.TINTA), total("Te queda", 14, Z.VERDE)
	c.r1, c.r2 = Z.raya(m, "6A4418", 8, 0, W - 16, 1), Z.raya(m, "6A4418", 8, 0, W - 16, 2)
	local q = CreateFrame("Frame", nil, m)
	q:SetSize(W - 12, 22)
	c.q = q
	q.menos = Z.botonImagen(q, 1, 1, 20, "Interface\\Buttons\\UI-MinusButton", nil, "Interface\\Buttons\\UI-PlusButton-Hilight")
	q.n = en(q, 22, 3, 14, Z.VINO, "CENTER", 40)
	q.mas = Z.botonImagen(q, 63, 1, 20, "Interface\\Buttons\\UI-PlusButton", nil, "Interface\\Buttons\\UI-PlusButton-Hilight")
	q.t = en(q, 90, 5, 11, Z.SUAVE, "RIGHT", W - 90 - 16)
	local function cambiar(d)
		local e = f.e
		if not e or e.fijo then return end
		Z.sonar("elegir")
		G.R.Cambiar(e, e.n + d)
	end
	q.menos:SetScript("OnClick", function() cambiar(-1) end)
	q.mas:SetScript("OnClick", function() cambiar(1) end)
	return c
end
local function llenarHoja(f, e, lugar)
	local c, y = f.hoja, 7 + TITULOS
	local sin = lugar and altoHoja(e) > lugar
	c.alto = altoHoja(e, sin)
	c.m:SetHeight(c.alto - 6)
	c.cerca = c.alto
	for k, b in ipairs(c.L) do
		local x = e.mats[k]
		b:SetShown(x ~= nil)
		if x then
			b.x = x
			local s = not sin and nota(x) or nil
			b:SetPoint("TOPLEFT", 6, -y)
			b:SetHeight(MATERIAL + (s and NOTA or 0))
			b.i:SetTexture(C_Item.GetItemIconByID(x.q.id))
			Z.nombre(b.n, G.Con(x.q.nombre, x.q.id), 12)
			b.d:SetText(s or "")
			b.tuyas:SetText(x.tuyas > 0 and x.tuyas or "·")
			b.tuyas:SetTextColor(Z.hex(x.tuyas > 0 and Z.VERDE or Z.SUAVE))
			b.cofre:SetShown(x.banco > 0)
			b.banco:SetText(x.banco > 0 and x.banco or "")
			b.compra:SetText(x.compra > 0 and x.compra or "")
			b.tilde:SetShown(x.compra <= 0)
			b.paq:SetText(x.compra > 0 and x.pila > 1 and x.compra / x.pila .. " × " .. x.pila or "")
			b.v:SetText(x.compra > 0 and G.Plata(x.cuesta) or "")
			y = y + MATERIAL + (s and NOTA or 0)
		end
	end
	local lista = e.fijo and e.gasto < 0.005
	c.r1:SetPoint("TOPLEFT", 8, -(y + 1))
	c.gastas:SetShown(not lista)
	if not lista then
		c.gastas:SetPoint("TOPLEFT", 6, -(y + 2))
		y = y + 18
	end
	c.cobras:SetPoint("TOPLEFT", 6, -(y + 2))
	c.r2:SetPoint("TOPLEFT", 8, -(y + 20))
	c.queda:SetPoint("TOPLEFT", 6, -(y + 22))
	c.q:SetPoint("TOPLEFT", 6, -(y + 41))
	c.gastas.v:SetText(G.Plata(e.gasto))
	c.cobras.v:SetText(G.Plata(e.cobra))
	c.queda.v:SetText("+" .. G.Plata(e.gana))
	local veces = (e.r.qty or 1) > 1 and " · " .. e.n .. (e.n == 1 and " vez" or " veces") or ""
	c.q.n:SetText(e.n)
	for _, b in ipairs({ c.q.menos, c.q.n, c.q.mas }) do b:SetShown(not e.fijo) end
	c.q.menos:Activar(not e.fijo and e.n > 1)
	c.q.mas:Activar(e.mas == true)
	c.q.t:SetText((e.fijo and "es lo que elegiste" or e.porque or "") .. veces)
end

-- ---- una lista de boletas. max: cuántos renglones como mucho. alMover: lo llama mientras se abre o se cierra, para correr lo demás
local veces = 0
local ultima
function B.Moviendo() return ultima ~= nil and A.Moviendo(ultima) end
function B.Lista(p, x, w, max, alMover)
	veces = veces + 1
	local T, clave = { f = {} }, "boletas" .. veces
	for k = 1, max do
		local f = renglon(p, k, x, 0, w, ALTO)
		f.mas = Z.poner(Z.imagen(f, nil, "ARTWORK"), 6, 17, 15, 15)
		f.icono = Z.icono(f, 32, 27, 8)
		f.haz = en(f, 68, 6, 14, Z.VINO, "LEFT", 90)
		f.n = en(f, 110, 7, 13, Z.TINTA, "LEFT", 100)
		f.g = en(f, 68, 27, 11, Z.SUAVE, "LEFT", 130)
		f.c = Z.etiqueta(f, 190, 27, 120, 15, 11)
		f.c:EnableMouse(false)
		f.q = en(f, w - 116, 6, 11, Z.SUAVE, "RIGHT", 110)
		f.v = en(f, w - 136, 22, 15, Z.VERDE, "RIGHT", 130)
		f.va = 0
		f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		f:SetScript("OnClick", function(self, tecla)
			if tecla == "RightButton" then return L.VerReceta(self.r) end
			local rid = self.e.r.rid
			B.abierta = B.abierta ~= rid and rid or nil
			Z.sonar(B.abierta and "boton" or "soltar")
			L.Refrescar(true)
		end)
		f:Explicar(function(self) G.Porque.Fabricar(self.e) end)
		f.explica = f.porque
		T.f[k] = f
	end
	local function verHoja(f)
		if not f.hoja then return end
		f.hoja:SetShown(f.va > 0)
		f.hoja:SetHeight(math.max(1, f.hoja.alto * f.va))
	end
	-- pone los renglones desde y; devuelve cuánto ocupan ahora
	function T.Acomodar(y)
		local y0 = y
		for _, f in ipairs(T.f) do
			if f:IsShown() then
				f:ClearAllPoints()
				f:SetPoint("TOPLEFT", x, -y)
				verHoja(f)
				y = y + ALTO + (f.hoja and f.va > 0 and f.hoja.alto * f.va or 0)
			end
		end
		return y - y0
	end
	function T.Cuanto() -- de 0 (todo plegado) a 1
		local s = 0
		for _, f in ipairs(T.f) do if f:IsShown() then s = s + f.va end end
		return math.min(1, s)
	end
	-- que la abierta quede a la vista
	function T.Ver(baja, S, entran)
		if B.abierta == T.vista then return end
		T.vista = B.abierta
		for k, e in ipairs(S) do if e.r.rid == B.abierta then baja.n = math.max(k - entran + 1, math.min(baja.n, k)) end end
	end
	-- cuánto va a ocupar la que está abierta, para saber cuántas entran
	function T.Abierta(S, lugar)
		for k, e in ipairs(S) do if e.r.rid == B.abierta then return math.min(altoHoja(e), math.max(altoHoja(e, true), lugar or 9e9)), k end end
		return 0
	end
	-- S: las recetas; van: desde cuál; n: cuántas se ven
	function T.Llenar(S, van, n, lugar)
		local mueve = false
		for k, f in ipairs(T.f) do
			local e = k <= n and S[van + k] or nil
			local misma = f:IsShown() and e and f.r and f.r.rid == e.r.rid
			f:SetShown(e ~= nil)
			if e then
				local r, m = e.r, {}
				for _, z in ipairs(r.M) do m[#m + 1] = z[2] .. " × " .. z[1].nombre end
				local meta = r.rid == B.abierta and 1 or 0
				f.e, f.r, f.id, f.hechizo = e, r, r.id, r.rid
				f.mas:SetTexture("Interface\\Buttons\\UI-" .. (meta == 1 and "Minus" or "Plus") .. "Button-Up")
				f.icono:SetTexture(Z.iconoReceta(r))
				local cu, que = B.Que(e)
				f.haz:SetText("Hacé " .. cu)
				local dx = 68 + math.ceil(f.haz:GetUnboundedStringWidth()) + 6
				Z.poner(f.n, dx, 7, w - 112 - dx, 17)
				f.n.ancho = w - 112 - dx
				Z.nombre(f.n, que, 13)
				Z.calidad(f.n, r.id)
				local nada = e.gasto < 0.005
				f.g:SetTextColor(Z.hex(nada and Z.VERDE or Z.SUAVE))
				f.g:SetText(nada and "Ya tenés todo" or "Gastás |cff" .. ROJO .. G.Plata(e.gasto) .. "|r")
				Z.poner(f.c, 68 + math.ceil(f.g:GetUnboundedStringWidth()) + 14, 26, 120, 15)
				f.c:Poner(e.cartel, L.ETIQUETA_ORO[e.cartel][1])
				f.q:SetText(e.fijo and "Cobrás" or "Te queda")
				f.v:SetText((e.fijo and "" or "+") .. G.Plata(e.fijo and e.cobra or e.gana))
				f.notas = { "Cada vez lleva " .. table.concat(m, " + ") .. (r.qty > 1 and ", y salen " .. r.qty or "") .. ".", e.cartel .. ": " .. L.ETIQUETA_ORO[e.cartel][2], "Lo que te queda ya descuenta la comisión del 5%. El depósito va aparte: vuelve si se vende.", "Clic: la cuenta. Clic derecho: la receta." }
				if meta == 1 or f.va > 0 then
					f.hoja = f.hoja or hacerHoja(f, w)
					llenarHoja(f, e, lugar)
				end
				if misma and f.va ~= meta and f:IsVisible() then mueve = true else f.va = meta end
				f.desde, f.meta = f.va, meta
			else f.va, f.desde, f.meta = 0, 0, 0 end
		end
		if not mueve then return A.Cortar(clave) end
		ultima = clave
		A.Ir(clave, 0.24, function(t)
			for _, f in ipairs(T.f) do f.va = f.desde + (f.meta - f.desde) * t end
			if t > 0 then alMover() end
		end, A.suave, 0, L.Adornar)
	end
	return T
end

function B.Lista_(R) -- ¿ya está todo lo del plan?
	for _, e in ipairs(R.fabricar) do if e.gasto > 0.005 then return false end end
	return true
end

-- ---- el pie: con cuánto oro, cuánto se va en total y la lista para la subasta
local function paraComprar(R)
	local F, por = {}, {}
	for _, e in ipairs(R.fabricar) do
		for _, x in ipairs(e.n > 0 and e.mats or {}) do
			if x.compra > 0 then
				if por[x.q.id] then por[x.q.id].falta = por[x.q.id].falta + x.compra
				else
					por[x.q.id] = { q = x.q, falta = x.compra, para = "Para " .. e.r.es .. "." }
					F[#F + 1] = por[x.q.id]
				end
			end
		end
	end
	return F
end
B.ParaComprar = paraComprar
function B.Pie(p, x, w)
	local f = CreateFrame("Frame", nil, p)
	f:SetSize(w, PIE)
	local b = CreateFrame("Button", nil, f)
	b:SetPoint("TOPLEFT", 6, -5)
	b:SetSize(150, 20)
	b.t = en(b, 2, 3, 12, Z.TINTA, "LEFT", 215)
	b.raya = Z.raya(b, "8A1410", 2, 18, 10, 1)
	b:SetScript("OnClick", function(self)
		Z.sonar("elegir")
		self.hacer()
	end)
	b:SetScript("OnEnter", function(self)
		self.raya:SetAlpha(1)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(self.titulo)
		G.CL(self.detalle, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function(self)
		self.raya:SetAlpha(0.6)
		GameTooltip:Hide()
	end)
	f.b = b
	local z = CreateFrame("Button", nil, f) -- cuántas no entraron: también lleva a todas
	z:SetSize(160, 20)
	f.g = en(z, 0, 4, 11, Z.SUAVE, "RIGHT", 160)
	z:SetScript("OnClick", function() L.VerOro("fabricar") end)
	Z.ayuda(z, "Ver todas las recetas", "Con cuánto gastás, cuánto te queda y las recetas que se pagan solas.")
	f.z = z
	f.boton = Z.boton(f, w - 136, 5, 130, 19, "Pasar a Auctionator", nil, function()
		G.ListaAuctionator("Fabricar para vender", paraComprar(G.R), {}, nil, nil, G.FijarPlan)
	end, 11)
	Z.ayuda(f.boton, "Pasar a Auctionator", "Arma una lista con todo lo que te falta. Desde ahí, estas cantidades quedan quietas hasta que lo fabriques.")
	function f:Poner(y, R, quedan) -- quedan: las que no se ven
		self:ClearAllPoints()
		self:SetPoint("TOPLEFT", x, -y)
		local gasto, n = 0, 0
		for _, e in ipairs(R.fabricar) do if e.n > 0 then gasto, n = gasto + e.gasto, n + 1 end end
		local como, hace = G.Juego.Frescura()
		local viejas = G.Ventas.Edad() > 3
		if R.fijo then b.hacer, b.titulo, b.detalle = G.SoltarPlan, "Calcular de nuevo", "Suelta estas cantidades y vuelve a calcular qué conviene con los precios de hoy."
		else b.hacer, b.titulo, b.detalle = function() L.VerOro("fabricar") end, "¿Cuánto querés gastar?", "Clic para cambiarlo y ver todas las recetas." end
		local t = R.fijo and "Calcular de nuevo" or como == "viejo" and "Precios de " .. hace .. ": escaneá antes" or G.AJUSTES.oro > 0 and G.Plata(math.min(G.AJUSTES.oro, R.P.dinero)) .. " para gastar" or "Sin poner oro"
		if not R.fijo and como ~= "viejo" and viejas and not self.entera then
			t, b.titulo, b.detalle = "Poner las ventas al día", "Poner las ventas al día", "Los datos de qué se vende rápido tienen " .. G.Ventas.Edad() .. " días."
			b.hacer = function() G.Juego.Estados(true)[4].hacer() end
		end
		b:SetShown(R.fijo or not self.entera)
		b.t:SetText(t)
		local an = math.min(215, math.ceil(b.t:GetUnboundedStringWidth()))
		b:SetWidth(an + 4)
		b.raya:SetWidth(an)
		b.raya:SetAlpha(0.6)
		local hay = Auctionator ~= nil and gasto > 0.005
		self.boton:SetShown(hay)
		quedan = quedan or 0
		local mas, va = quedan > 0 and "Y " .. quedan .. " más" or "", n > 1 and gasto > 0.005 and "Gastás |cff" .. ROJO .. G.Plata(gasto) .. "|r" or ""
		self.g.ancho = w - (hay and 144 or 8) - an - 22
		self.z:SetWidth(self.g.ancho)
		self.g:SetWidth(self.g.ancho)
		Z.mejor(self.g, mas .. (mas ~= "" and va ~= "" and ". " or "") .. va, mas ~= "" and mas or va)
		self.z:SetPoint("TOPLEFT", an + 18, -5)
		self.z:EnableMouse(quedan > 0)
	end
	return f
end
