-- Página "Diario de oro": el mismo oro visto de distintas maneras. Cada jugador elige la suya y queda guardada.
local _, G = ...
local L = G.Libro
local Z, A, DI = L.piezas, G.Animar, G.Diario
local en, renglon, hex = Z.en, Z.renglon, Z.hex
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
local ROJO = "8F1A0A"
local BARRA_V, BARRA_R = "2F8A36", "A83020"
-- cada motivo tiene su color, el mismo en Entró y en Salió, para reconocerlo sin leer. Se distinguen también con daltonismo.
local RESTO = "9A8C76" -- lo que se junta, y lo que no tiene motivo
local COLOR = {
	["Ventas en la subasta"] = "1E63B0", ["Compras en la subasta"] = "1E63B0", ["Depósitos de la subasta"] = "7FB2E6", ["Devoluciones de la subasta"] = "7FB2E6",
	["Ventas a NPC"] = "0B7A5E", ["Compras a NPC"] = "0B7A5E", ["Misiones"] = "CE930C", ["Botín"] = "6B2478", ["Entrenador"] = "B0480A", ["Vuelos"] = "E48FB0",
	["Reparaciones"] = "2E2A2C", ["Correo"] = "EBC3B4", ["Intercambio"] = "5C6410", ["Banco"] = "8478D0",
}
local CORTO = { ["Compras en la subasta"] = "Subasta", ["Depósitos de la subasta"] = "Depósitos", ["Compras a NPC"] = "Vendedores", ["Entrenador"] = "Instructor" }
local PERIODOS = { { "Hoy", "hoy" }, { "Ayer", "ayer" }, { "Últimos 7 días", "7" }, { "Últimos 14 días", "14" }, { "Últimos 30 días", "30" }, { "Este mes", "mes" }, { "Todo", "todo" }, { "Elegir fechas", "fechas" } }
-- quien tenía guardada otra forma de verlo (hasta la 0.13 había cuatro) pasa a la primera
local VISTAS = { { "torta", "Torta", 4 }, { "tabla", "Tabla", 5 } }
local VISTAS_I = { "dias", "oro", "consejos" }
local AYUDA = {
	torta = "Qué parte del total representa cada motivo.", tabla = "Los números: cantidad de veces, porcentaje y oro.",
	dias = "Arriba, los ingresos; abajo, los gastos.", oro = "Cuánto oro tenías, a lo largo del tiempo.",
	consejos = "Lo que te dije que valía, contra lo que cobraste al venderlo.",
}

local function cobre(c) return G.Plata(c / 100) end
local function conSigno(c) return (c < 0 and "-" or c > 0 and "+" or "") .. cobre(math.abs(c)) end
-- en los dibujos alcanza con oro y plata; los números justos están en la Tabla, en los carteles y en las cuentas de arriba
local function redondo(c) return c >= 10000 and cobre(math.floor(c / 100 + 0.5) * 100) or cobre(c) end
local function conSignoR(c) return (c < 0 and "-" or c > 0 and "+" or "") .. redondo(math.abs(c)) end
local function fecha(t) return date("%Y-%m-%d", t) end
local function T(d) return DI.sumarDias(fecha(time()), -d) end
local function gusto() -- lo que eligió el jugador
	G.DB.diario = G.DB.diario or {}
	return G.DB.diario
end
local function rango(p)
	local v, hoy = p.periodo, fecha(time())
	if v == "hoy" then return hoy, hoy elseif v == "ayer" then return T(1), T(1) elseif v == "mes" then return date("%Y-%m-01"), hoy elseif v == "todo" then return "0", "9" elseif v == "fechas" then return p.desde or T(4), p.hasta or hoy end
	return T((tonumber(v) or 14) - 1), hoy
end

-- ---- la escala: escalones redondos en plata del juego, para que cada raya diga un número lindo
local function escalon(tope, rayas)
	local b = 1
	while true do
		for _, k in ipairs({ 1, 2, 5 }) do if b * k * rayas >= tope then return b * k end end
		b = b * 10
	end
end

-- ---- la moneda cortada en porciones
local PASO = 5 -- grados de cada pedacito
local function torta(p, x, y, r)
	local f = CreateFrame("Button", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(196, 196)
	f:SetHitRectInsets(12, 12, 12, 12)
	f.gajos, f.cortes = {}, {}
	local arriba = CreateFrame("Frame", nil, f)
	arriba:SetAllPoints()
	for k = 1, 4 do
		local t = Z.imagen(arriba, Z.ARTE .. "Moneda.tga", "ARTWORK", (k % 2 == 1) and 0 or 1, (k % 2 == 1) and 1 or 0, k <= 2 and 0 or 1, k <= 2 and 1 or 0)
		Z.poner(t, k % 2 == 1 and 0 or 98, k <= 2 and 0 or 98, 98, 98)
	end
	f.a, f.b = Z.texto(arriba, 11, Z.SUAVE, "CENTER", 64), Z.texto(arriba, 12, Z.TINTA, "CENTER", 64)
	f.a:SetPoint("CENTER", 0, 9)
	f.b:SetPoint("CENTER", 0, -6)
	f.luz = {}
	-- P: { {color, parte de 0 a 1}, ... }; t: cuánto ya se abrió
	function f:Dibujar(P, t)
		self.P = P
		local n, c, a = 0, 0, 0
		for k, q in ipairs(P) do
			local b = a + q[2] * 360 * t
			local r0, g0, b0 = hex(q[1])
			local v = self.luz[k] or 1
			-- las que no se miran se apagan hacia el color del papel
			r0, g0, b0 = r0 * v + 0.86 * (1 - v), g0 * v + 0.76 * (1 - v), b0 * v + 0.56 * (1 - v)
			local partes = math.max(1, math.ceil((b - a) / PASO))
			for i = 1, b - a > 0.05 and partes or 0 do
				n = n + 1
				local g = self.gajos[n]
				if not g then
					g = self:CreateTexture(nil, "ARTWORK")
					self.gajos[n] = g
				end
				local a1, a2 = math.rad(a + (b - a) * (i - 1) / partes), math.rad(a + (b - a) * i / partes)
				local s1, c1, s2, c2 = math.sin(a1), math.cos(a1), math.sin(a2), math.cos(a2)
				g:SetColorTexture(r0, g0, b0, 1)
				A.Cuadro(g, 98 + s1 * 34, 98 - c1 * 34, 98 + s1 * r, 98 - c1 * r, 98 + s2 * 34, 98 - c2 * 34, 98 + s2 * r, 98 - c2 * r)
			end
			if #P > 1 then
				for _, g in ipairs(k == #P and t < 1 and { a, b } or { a }) do
					c = c + 1
					local l = self.cortes[c]
					if not l then
						l = Z.imagen(self, Z.ARTE .. "Linea.tga", "OVERLAY")
						l:SetVertexColor(0.95, 0.87, 0.68)
						self.cortes[c] = l
					end
					local q2 = math.rad(g)
					A.Linea(l, 98 + math.sin(q2) * 34, 98 - math.cos(q2) * 34, 98 + math.sin(q2) * r, 98 - math.cos(q2) * r, 2.6)
				end
			end
			a = b
		end
		for k = n + 1, #self.gajos do self.gajos[k]:Hide() end
		for k = c + 1, #self.cortes do self.cortes[k]:Hide() end
	end
	-- en qué porción está el mouse
	function f:Cual()
		local cx, cy = GetCursorPosition()
		local e = self:GetEffectiveScale()
		local x1, y1 = cx / e - self:GetLeft() - 98, cy / e - self:GetTop() + 98
		local d = math.sqrt(x1 * x1 + y1 * y1)
		if d < 34 or d > r + 4 or not self.P then return nil end
		local g, s = math.deg(math.atan2(x1, y1)) % 360 / 360, 0
		for k, q in ipairs(self.P) do
			s = s + q[2]
			if g <= s then return k end
		end
		return #self.P > 0 and #self.P or nil
	end
	return f
end

-- ---- la página
local ALTO_G = 250
local function elegirDias(p, desde, hasta)
	Z.sonar("elegir")
	p.periodo, p.desde, p.hasta, p.cat = "fechas", desde, hasta, nil
	L.Refrescar()
end
local function hacerIzquierda(p)
	Z.titulo(p, M, "Diario de oro")
	p.fPer = Z.lista(p, M, 51, 142, function() return PERIODOS end, function() return p.periodo end, function(v)
		p.periodo, p.cat = v, nil
		gusto().periodo = v ~= "fechas" and v or nil
		p.barra.n = 1
		L.Refrescar()
	end, "Período", "Un día, una semana, o las fechas que elijas.")
	local function dias()
		local O = {}
		for k = 0, 60 do O[k + 1] = { k == 0 and "Hoy" or k == 1 and "Ayer" or DI.corta(T(k)) .. "/" .. T(k):sub(1, 4), T(k) } end
		return O
	end
	p.fDesde = Z.lista(p, M + 156, 51, 98, dias, function() return p.desde or T(4) end, function(v)
		p.desde = v
		if v > (p.hasta or T(0)) then p.hasta = v end
		L.Refrescar()
	end, "Desde", "El primer día que se cuenta.")
	p.tHasta = en(p, M + 254, 54, 11, Z.VINO, "CENTER", 14)
	p.tHasta:SetText("a")
	p.fHasta = Z.lista(p, M + 268, 51, 98, dias, function() return p.hasta or T(0) end, function(v)
		p.hasta = v
		if v < (p.desde or T(4)) then p.desde = v end
		L.Refrescar()
	end, "Hasta", "El último día que se cuenta.")
	p.iIzq = Z.indice(p, M + 150, 49, H - 150, 28, { { "Día por día", AYUDA.dias, 0, "Lo que entró y salió" }, { "Tu oro", AYUDA.oro, 1 }, { "Mis consejos", AYUDA.consejos, 6 } }, function(k)
		gusto().izq = VISTAS_I[k]
		L.Refrescar()
	end, nil, 13)
	p.vDias, p.vOro, p.vCon = p.iIzq.b[1], p.iIzq.b[2], p.iIzq.b[3]
	p.balanza = G.Balanza.Hacer(p)
	p.caja = { Z.caja(p, M, 80, 146, "Entró"), Z.caja(p, M + 152, 80, 146, "Salió"), Z.caja(p, M + 304, 80, 146, "Diferencia") }

	local g = Z.marco(p, M, 130, H, ALTO_G, "FFF3D0", 0.35)
	p.graf = g
	p.rayas, p.nums = {}, {}
	for k = 1, 12 do
		p.rayas[k] = Z.raya(g, "6A4418", 44, 0, H - 54, 1)
		p.rayas[k]:SetAlpha(0.35)
		p.nums[k] = Z.texto(g, 10, Z.SUAVE, "RIGHT", 40)
	end
	-- las columnas, con su cara iluminada como las barras del juego
	p.gBarras = CreateFrame("Frame", nil, g)
	p.gBarras:SetAllPoints()
	p.barras = {}
	for k = 1, 31 do
		local b = CreateFrame("Button", nil, g)
		b.luz = Z.color(b, "BACKGROUND", "FFD860", 0.28)
		b.luz:SetAllPoints()
		b.luz:SetAlpha(0)
		b.t = Z.texto(g, 10, Z.SUAVE, "CENTER", 60)
		local function columna(h)
			local r1, g1, b1 = hex(h)
			local c = Z.imagen(p.gBarras, "Interface\\Buttons\\WHITE8X8", "ARTWORK")
			c:SetGradient("HORIZONTAL", CreateColor(math.min(1, r1 * 1.3), math.min(1, g1 * 1.3), math.min(1, b1 * 1.3), 1), CreateColor(r1 * 0.72, g1 * 0.72, b1 * 0.72, 1))
			c.punta = Z.color(p.gBarras, "OVERLAY", "FFF3C8", 0.55)
			return c
		end
		b.a, b.b = columna(BARRA_V), columna(BARRA_R)
		b:SetScript("OnEnter", function(self)
			local d = self.d
			A.Ir(self.luz, 0.1, function(t) self.luz:SetAlpha(t) end)
			if p.vista == "oro" then p.punto(self.k) end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT((d.largo:gsub("^%l", string.upper)))
			if p.vista == "oro" then
				if d.fin then G.CL("Tenías " .. cobre(d.fin), 1, 1, 1) end
			end
			if d.falta then G.CL("Todavía no llegó.", 0.8, 0.8, 0.8) elseif d.entro + d.salio == 0 then G.CL("Sin movimientos.", 0.8, 0.8, 0.8) else
				G.CL("Entró " .. cobre(d.entro), 0.4, 0.9, 0.4)
				G.CL("Salió " .. cobre(d.salio), 1, 0.5, 0.4)
				G.CL("Diferencia: " .. conSigno(d.entro - d.salio), 1, 1, 1)
			end
			if d.desde then G.CL(d.desde == d.hasta and "Clic: ver solo ese día." or "Clic: ver solo esos días.", 0.6, 0.9, 0.6) end
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function(self)
			A.Ir(self.luz, A.MEDIO, function(t) self.luz:SetAlpha(1 - t) end)
			p.punto(nil)
			GameTooltip:Hide()
		end)
		b:SetScript("OnClick", function(self)
			if not self.d.desde then return end
			GameTooltip:Hide()
			elegirDias(p, self.d.desde, self.d.hasta)
		end)
		p.barras[k] = b
	end
	p.eje = Z.raya(p.gBarras, "4A3014", 40, 0, H - 48, 1)
	p.eje:SetAlpha(1)
	p.ley = { Z.color(p.gBarras, "ARTWORK", BARRA_V), Z.color(p.gBarras, "ARTWORK", BARRA_R) }
	Z.poner(p.ley[1], 10, 9, 9, 9)
	Z.poner(p.ley[2], 62, 9, 9, 9)
	en(p.gBarras, 23, 7, 10, Z.SUAVE, "LEFT", 36):SetText("Entró")
	en(p.gBarras, 75, 7, 10, Z.SUAVE, "LEFT", 36):SetText("Salió")
	-- la línea de cuánto oro tenías
	p.gLinea = CreateFrame("Frame", nil, g)
	p.gLinea:SetAllPoints()
	p.trazos, p.areas = {}, {}
	for k = 1, 31 do
		p.areas[k] = Z.imagen(p.gLinea, "Interface\\Buttons\\WHITE8X8", "BORDER")
		p.areas[k]:SetGradient("VERTICAL", CreateColor(0.8, 0.56, 0.1, 0.04), CreateColor(0.8, 0.56, 0.1, 0.34))
		p.trazos[k] = Z.imagen(p.gLinea, Z.ARTE .. "Linea.tga", "ARTWORK")
		p.trazos[k]:SetVertexColor(0.5, 0.31, 0.02)
	end
	p.guia = Z.color(p.gLinea, "ARTWORK", "4A3014", 0.5)
	p.monedas = {}
	for k = 1, 2 do -- una moneda en la punta y otra donde apuntás
		p.monedas[k] = Z.imagen(p.gLinea, "Interface\\MoneyFrame\\UI-GoldIcon", "OVERLAY")
		p.monedas[k]:SetSize(15, 15)
	end
	p.tengo = Z.texto(p.gLinea, 13, Z.VERDE, "RIGHT", 120)
	p.nadaG = en(g, 20, 96, 13, Z.SUAVE, "CENTER", H - 40, 4)

	p.datos = {}
	for k = 1, 3 do
		local f = Z.marco(p, M + (k - 1) * 152, 386, 146, 60, "FFF3D0", 0.6)
		f.a, f.b, f.c = en(f, 8, 6, 11, Z.SUAVE, "LEFT", 132), en(f, 8, 21, 13, Z.VINO, "LEFT", 132), en(f, 8, 38, 13, Z.TINTA, "LEFT", 132)
		p.datos[k] = f
	end
	p.control = Z.marco(p, M, 452, H, 34, "BFD890", 0.5, "5E8A3A")
	p.control:EnableMouse(true)
	p.tControl = en(p.control, 10, 10, 12, Z.VERDE, "LEFT", H - 20)
	p.control:SetScript("OnEnter", function(self)
		if not self.cuenta then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(self.titulo)
		for _, l in ipairs(self.cuenta) do G.CD(l[1], l[2], 1, 1, 1, 1, 1, 1) end
		if self.nota then G.CL(self.nota, 1, 0.82, 0, true) end
		GameTooltip:Show()
	end)
	p.control:SetScript("OnLeave", function() GameTooltip:Hide() end)
	p.pie = Z.pregunta(p, M + H - 21, 17, "Qué registro")
	p.pie:Mostrar(M + H - 21, "Lo que pasa mientras jugás. Una venta cuenta el día en que retirás el oro del correo.")
end

local function hacerDerecha(p)
	p.t = Z.titulo(p, D, "")
	p.volver = Z.volver(p, D + H, "Volver al diario", function()
		if p.dentro then
			p.dentro, p.barra.n = nil, p.antes or 1
			return L.Refrescar()
		end
		p.cat = p.desdeOtros and "otros" or nil
		p.desdeOtros = nil
		p.barra.n = 1
		L.Refrescar()
	end)
	G.Dia.Boton(p)
	local T_ = {}
	for k, v in ipairs(VISTAS) do T_[k] = { v[2], AYUDA[v[1]], v[3] } end
	p.iDer = Z.indice(p, D, 49, H, 28, T_, function(k)
		gusto().der = VISTAS[k][1]
		L.Refrescar()
	end, nil, 13, 120)
	p.bV = p.iDer.b
	p.lados = {}
	local function ver(e) return function()
		if not e.dato then return end
		p.cat, p.signo, p.barra.n, p.dentro = e.dato.cat or "otros", e.lado, 1, nil
		GameTooltip:Hide()
		L.Refrescar()
	end end
	for lado = 1, 2 do
		local l = { filas = {} }
		p.lados[lado] = l
		l.marco = Z.marco(p, D, 0, H, 198, "FFF3D0", 0.35)
		-- los títulos van por encima del recuadro
		local capa = CreateFrame("Frame", nil, p)
		Z.poner(capa, D, 82 + (lado - 1) * 208, H, 200)
		capa:SetFrameLevel(l.marco:GetFrameLevel() + 6)
		l.t = Z.texto(capa, 14, Z.VINO, "LEFT", 140, true)
		l.t:SetText(lado == 1 and "Entró" or "Salió")
		l.nada = Z.texto(capa, 13, Z.SUAVE, "CENTER", H - 40)
		-- las columnas de la tabla
		l.cab = { Z.texto(p, 11, Z.SUAVE, "RIGHT", 60), Z.texto(p, 11, Z.SUAVE, "RIGHT", 60), Z.texto(p, 11, Z.SUAVE, "RIGHT", 90) }
		for k, n in ipairs({ "Veces", "Parte", "Oro" }) do l.cab[k]:SetText(n) end
		l.r1, l.r2 = Z.raya(p, "6A4418", 0, 0, H, 1), Z.raya(p, "6A4418", 0, 0, H, 1)
		l.tot = { Z.texto(p, 13, Z.VINO, "LEFT", 120), Z.texto(p, 13, Z.VINO, "RIGHT", 60), Z.texto(p, 13, lado == 1 and Z.VERDE or ROJO, "RIGHT", 120) }
		l.tot[1]:SetText("Total")
		l.torta = torta(p, D + 6, 0, 78)
		for k = 1, 5 do
			local f = renglon(p, k, D, 0, H, 36)
			f.chip = Z.color(f, "ARTWORK", RESTO)
			f.icono = Z.icono(f, 26, 6, 5)
			f.n, f.d, f.p, f.v = Z.texto(f, 13, Z.TINTA, "LEFT", 200), Z.texto(f, 11, Z.SUAVE, "LEFT", 60), Z.texto(f, 11, Z.SUAVE, "RIGHT", 60), Z.texto(f, 13, lado == 1 and Z.VERDE or ROJO, "RIGHT", 130)
			f.lado, f.k = lado, k
			f:SetScript("OnClick", ver(f))
			f:HookScript("OnEnter", function() p.mirar(lado, k) end)
			f:HookScript("OnLeave", function() p.mirar(lado, nil) end)
			l.filas[k] = f
		end
		local function cartel(self, d)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT(d.n)
			G.CL(conSigno(lado == 1 and d.v or -d.v) .. ", el " .. d.pct .. " de lo que " .. (lado == 1 and "entró" or "salió"), 1, 1, 1)
			G.CL("Clic: ver el detalle.", 0.6, 0.9, 0.6)
			GameTooltip:Show()
		end
		-- en la moneda, la porción la dice el ángulo del mouse
		local function seguir(self)
			local k = self:Cual()
			if k == self.va then return end
			self.va = k
			p.mirar(lado, k)
			if k and l.filas[k].dato then cartel(self, l.filas[k].dato) else GameTooltip:Hide() end
		end
		l.torta:SetScript("OnEnter", function(self) self:SetScript("OnUpdate", seguir) end)
		local function dejar(self)
			self:SetScript("OnUpdate", nil)
			if self.va then
				self.va = nil
				p.mirar(lado, nil)
				GameTooltip:Hide()
			end
		end
		l.torta:SetScript("OnLeave", dejar)
		l.torta:SetScript("OnHide", dejar)
		l.torta:SetScript("OnClick", function(self)
			local k = self:Cual()
			if not k then return end
			Z.sonar("elegir")
			ver(l.filas[k])()
		end)
	end
	-- lo que mirás queda; lo demás se apaga un poco
	function p.mirar(lado, k)
		local l = p.lados[lado]
		if k == l.mira then return end
		l.mira = k
		if p.vistaD ~= "torta" then return end
		local desde = {}
		for i = 1, 5 do desde[i] = l.torta.luz[i] or 1 end
		A.Ir("mirar" .. lado, A.CORTO, function(t)
			for i = 1, 5 do
				local v = desde[i] + ((k == nil or i == k) and 1 - desde[i] or 0.4 - desde[i]) * t
				l.torta.luz[i] = v
			end
			if l.torta.P and not A.Moviendo("derecha") then l.torta:Dibujar(l.torta.P, 1) end
		end)
	end

	p.f = {}
	for k = 1, 13 do -- el último entra solo mientras la lista corre
		local f = renglon(p, k, D, 48 + (k - 1) * 37, H, 36)
		f.icono = Z.icono(f, 26, 6, 5)
		f.n = en(f, 40, 5, 13, Z.TINTA, "LEFT", 270)
		f.d = en(f, 40, 21, 10, Z.SUAVE, "LEFT", 270)
		f.v = en(f, H - 134, 5, 13, Z.VERDE, "RIGHT", 128)
		f.p = Z.color(f, "ARTWORK", "2F8A36", 0.8)
		f.p:SetPoint("TOPRIGHT", -6, -23)
		f.p:SetHeight(6)
		f:SetScript("OnClick", function(self)
			if self.entra then
				Z.sonar("elegir")
				p.dentro, p.antes, p.barra.n = self.entra, p.barra.n, 1
				GameTooltip:Hide()
				L.Refrescar()
			elseif self.cat then
				p.cat, p.desdeOtros, p.barra.n, p.dentro = self.cat, true, 1, nil
				L.Refrescar()
			end
		end)
		p.f[k] = f
	end
	p.barra = Z.bajar(p, D + H + 4, 48, 443, function() L.Refrescar() end)
	p.barra.Fluida(37, p.f)
	Z.rueda(p, nil, p.barra)
	p.nada = en(p, D, 150, 14, Z.SUAVE, "CENTER", H, 4)
	p.pieD = en(p, D, 150, 12, Z.SUAVE, "LEFT", H - 8, 3)
	p.vacio = Z.adorno(p, D + H / 2, 198)
end

-- ---- el gráfico de la izquierda
local X0, ANCHO_G, PISO_G = 46, H - 58, 226 -- dónde empiezan las columnas, cuánto ocupan y hasta dónde bajan
local function rayas(p, V) -- V: { {y, valor}, ... }
	for k, r in ipairs(p.rayas) do
		local v = V[k]
		r:SetShown(v ~= nil)
		p.nums[k]:SetShown(v ~= nil)
		if v then
			Z.poner(r, X0 - 2, v[1], ANCHO_G + 4, 1)
			p.nums[k]:ClearAllPoints()
			p.nums[k]:SetPoint("TOPRIGHT", p.graf, "TOPLEFT", X0 - 6, -(v[1] - 6))
			-- al costado entra un solo número con su moneda: "11,6 oro" en vez de "11 oro 60 platas"
			local n = math.abs(v[2])
			p.nums[k]:SetText(v[2] == 0 and "0" or (v[2] < 0 and "-" or "") .. (n >= 10000 and n % 10000 ~= 0 and (string.format("%.1f", n / 10000):gsub("%.", ",")) .. cobre(10000):gsub("^1", "") or cobre(n)))
		end
	end
end
local function dibujarBarras(p, S, mueve)
	local e, s = 1, 1
	for _, d in ipairs(S) do e, s = math.max(e, d.entro), math.max(s, d.salio) end
	local paso = escalon(e + s, 5)
	local ne, ns = math.max(1, math.ceil(e / paso)), math.max(1, math.ceil(s / paso))
	local arriba, abajo = 26, PISO_G - 6
	local u = (abajo - arriba) / ((ne + ns) * paso)
	local cero = math.floor(arriba + ne * paso * u + 0.5)
	local V = {}
	for k = 1, ne do V[#V + 1] = { cero - k * paso * u, k * paso } end
	for k = 1, ns do V[#V + 1] = { cero + k * paso * u, -k * paso } end
	rayas(p, V)
	Z.poner(p.eje, X0 - 4, cero, ANCHO_G + 8, 1)
	local n = #S
	local w = ANCHO_G / math.max(1, n)
	local bw = math.max(6, math.min(26, w - 4))
	-- desde lo que se veía hasta lo nuevo; si cambió cuántas columnas hay, desde el piso
	local de = {}
	for k, d in ipairs(S) do
		local b = p.barras[k]
		de[k] = p.altos and #p.altos == n and mueve ~= "cero" and p.altos[k] or { 0, 0 }
		b.meta = { d.entro * u, d.salio * u }
	end
	p.altos = {}
	for k = n + 1, #p.barras do
		local b = p.barras[k]
		for _, t in ipairs({ b.a, b.b, b.a.punta, b.b.punta }) do t:Hide() end
	end
	local function poner(t)
		for k, d in ipairs(S) do
			local b = p.barras[k]
			-- de izquierda a derecha, una apenas después de la otra
			local q = mueve and A.frena(math.max(0, math.min(1, t * 1.5 - 0.5 * (k - 1) / math.max(1, n - 1)))) or 1
			local a, c = de[k][1] + (b.meta[1] - de[k][1]) * q, de[k][2] + (b.meta[2] - de[k][2]) * q
			p.altos[k] = { a, c }
			local x = X0 + (k - 1) * w + (w - bw) / 2
			b.a:SetShown(a > 0.3)
			b.a.punta:SetShown(a > 3)
			if a > 0.3 then
				Z.poner(b.a, x, cero - math.max(1, a), bw, math.max(1, a))
				Z.poner(b.a.punta, x, cero - math.max(1, a), bw, 1)
			end
			b.b:SetShown(c > 0.3)
			b.b.punta:SetShown(false)
			if c > 0.3 then Z.poner(b.b, x, cero + 1, bw, math.max(1, c)) end
		end
	end
	if mueve then A.Ir("izquierda", 0.45, poner, function(t) return t end, p.espera) else
		A.Cortar("izquierda")
		poner(1)
	end
end
local function dibujarOro(p, S, mueve)
	local lo, hi
	local P = {}
	if S.ini and (S.modo == "hora" or S[1] and S[1].fin) then P[1] = { 0, S.ini } end
	for k, d in ipairs(S) do if d.fin then P[#P + 1] = { k, d.fin } end end
	if not P[1] then return rayas(p, {}) end
	if P[1][1] > 0 then table.insert(P, 1, { P[1][1] - 1, S.ini or P[1][2] }) end
	for _, q in ipairs(P) do lo, hi = math.min(lo or q[2], q[2]), math.max(hi or q[2], q[2]) end
	-- si el oro cambia poco frente a lo que hay, el eje no arranca en cero: si no, la línea sería una raya lisa
	-- y las rayas saltan de a plata o de a oro según cuánto haya, así el número siempre entra al costado
	local base, minimo = 0, hi >= 1000000 and 40000 or hi >= 10000 and 4000 or 4 -- a partir de 1 de oro el número lleva un decimal: rayas más juntas dirían lo mismo
	if hi - lo < hi * 0.35 then
		local paso = escalon(math.max(minimo, (hi - lo) * 1.2), 4)
		base = math.max(0, math.floor((lo - (hi - lo) * 0.1) / paso) * paso)
	end
	local paso = escalon(math.max(minimo, hi - base), 5)
	local n = math.max(1, math.ceil((hi - base) / paso))
	local arriba, abajo = 42, PISO_G - 4 -- arriba queda lugar para el número del final
	local u = (abajo - arriba) / (n * paso)
	local V = {}
	for k = 0, n do V[#V + 1] = { abajo - k * paso * u, base + k * paso } end
	rayas(p, V)
	local w = ANCHO_G / math.max(1, #S)
	local function xy(q) return X0 + math.max(2, math.min(ANCHO_G - 4, (q[1] - 0.5) * w)), abajo - (q[2] - base) * u end
	p.sitios = {}
	for _, q in ipairs(P) do if q[1] > 0 then p.sitios[q[1]] = { xy(q) } end end
	p.piso = abajo
	local m = #P
	local xf, yf = xy(P[m])
	p.tengo:ClearAllPoints()
	-- el número va arriba de la línea; si ahí no hay lugar, abajo
	p.tengo:SetText(redondo(P[m][2]))
	local tw = p.tengo:GetStringWidth()
	if xf + tw + 16 < H - 10 then
		-- quedan horas por venir: el número va al costado de la moneda, donde no hay línea
		p.tengo:SetPoint("TOPRIGHT", p.graf, "TOPLEFT", xf + tw + 14, -math.max(4, yf - 7))
	else
		-- por dónde pasa la línea entre dos puntos del ancho: lo más alto y lo más bajo
		local function pasa(x1, x2)
			local alto_, bajo_ = 1000, -1000
			for k = 1, m - 1 do
				local xa, ya = xy(P[k])
				local xb, yb = xy(P[k + 1])
				if xb > x1 and xa < x2 and xb > xa then
					for _, x in ipairs({ math.max(x1, xa), math.min(x2, xb) }) do
						local y = ya + (yb - ya) * (x - xa) / (xb - xa)
						alto_, bajo_ = math.min(alto_, y), math.max(bajo_, y)
					end
				end
			end
			return alto_, bajo_
		end
		local der = math.min(H - 10, xf + 10)
		local alto_, bajo_ = pasa(der - tw - 4, der)
		alto_, bajo_ = math.min(alto_, yf), math.max(bajo_, yf)
		local yt = alto_ - 26
		local a, b = pasa(xf - 16 - tw, xf - 12)
		-- si la línea llega muy empinada, el número entra pegado a la moneda, del lado de adentro
		local baja = m > 1 and P[m - 1][2] > P[m][2]
		if baja and yf + 9 < abajo - 16 and bajo_ <= yf + 6 then yt = yf + 9 -- si la línea termina bajando, el número va pegado abajo de la moneda
		elseif yf - yt > 45 and (b < yf - 11 or a > yf + 11) then der, yt = xf - 13, math.max(4, math.min(abajo - 16, yf - 7))
		elseif yt < 4 then yt = math.min(abajo - 18, bajo_ + 10) end
		p.tengo:SetPoint("TOPRIGHT", p.graf, "TOPLEFT", der, -yt)
	end
	-- la línea se escribe de izquierda a derecha, con la moneda en la punta
	local function poner(t)
		local hasta = (m - 1) * t
		local cx, cy
		for k = 1, 31 do
			local a, b = P[k], P[k + 1]
			local q = b and math.min(1, hasta - (k - 1)) or 0
			if q > 0 then
				local x1, y1 = xy(a)
				local x2, y2 = xy(b)
				x2, y2 = x1 + (x2 - x1) * q, y1 + (y2 - y1) * q
				A.Linea(p.trazos[k], x1, y1, x2, y2, 3.4)
				A.Cuadro(p.areas[k], x1, y1, x1, abajo, x2, y2, x2, abajo)
				cx, cy = x2, y2
			else
				p.trazos[k]:Hide()
				p.areas[k]:Hide()
			end
		end
		if not cx then cx, cy = xy(P[1]) end
		p.monedas[1]:ClearAllPoints()
		p.monedas[1]:SetPoint("CENTER", p.graf, "TOPLEFT", cx, -cy)
		p.tengo:SetAlpha(math.max(0, t * 4 - 3))
	end
	if mueve then A.Ir("izquierda", 0.45, poner, A.suave, p.espera) else
		A.Cortar("izquierda")
		poner(1)
	end
end
-- ---- la derecha: los mismos diez renglones, acomodados según la vista
local function pct(v, total)
	local c = math.floor(v / math.max(1, total) * 100 + 0.5)
	return (c < 1 and "menos del 1" or c) .. "%"
end
local function motivos(R, lado) -- los cuatro que más pesan y el resto junto
	local E, N, total = lado == 1 and R.e or R.s, lado == 1 and R.ne or R.ns, lado == 1 and R.entro or R.salio
	local F = {}
	for c, v in pairs(E) do F[#F + 1] = { cat = c, n = DI.Leer(c), v = v, icono = DI.ICONO[c], veces = N[c] or 0, falta = R.faltan[(lado == 1 and "+" or "-") .. c] } end
	table.sort(F, function(a, b)
		if a.v ~= b.v then return a.v > b.v end
		return a.n < b.n
	end)
	if #F > 5 then
		local o = { n = "Otros (" .. #F - 4 .. ")", v = 0, veces = 0, icono = "INV_Misc_Bag_08", color = RESTO }
		for k = #F, 5, -1 do
			o.v, o.veces, o.falta = o.v + F[k].v, o.veces + F[k].veces, o.falta or F[k].falta
			F[k] = nil
		end
		F[5] = o
	end
	for _, f in ipairs(F) do f.color = f.color or COLOR[f.cat] or RESTO end
	-- las partes suman 100 justo: lo que se pierde al redondear va a las que quedaron más cerca del siguiente
	local suma, O = 0, {}
	for k, f in ipairs(F) do
		local c = f.v / math.max(1, total) * 100
		f.cien = math.floor(c)
		suma, O[k] = suma + f.cien, { f = f, r = c - f.cien }
	end
	G.Motor.ordenar(O, function(a, b) return a.r > b.r end)
	for k = 1, math.min(#O, total > 0 and 100 - suma or 0) do O[k].f.cien = O[k].f.cien + 1 end
	for _, f in ipairs(F) do f.pct = (f.cien < 1 and "menos del 1" or f.cien) .. "%" end
	return F, total
end
-- dónde va cada cosa en cada vista: renglón x, y, ancho y alto; ícono x, y y lado; nombre x, y y ancho
local function sitio(vista, k, y)
	if vista == "torta" then return { D + 206, y + 8 + (k - 1) * 37, H - 214, 36, 12, 5, 26, 46, 4, H - 264 } end
	return { D, y + 22 + (k - 1) * 27, H, 27, 6, 4, 19, 34, 6, 200 }
end
local function ponerFila(f, q)
	Z.poner(f, q[1], q[2], q[3], q[4])
	f:Alto(q[4], q[3])
	Z.poner(f.icono, q[5], q[6], q[7], q[7])
	Z.poner(f.icono.borde, q[5] - 2, q[6] - 2, q[7] + 4, q[7] + 4)
	f.n:ClearAllPoints()
	f.n:SetPoint("TOPLEFT", q[8], -q[9])
	f.n.ancho = q[10]
	f.n:SetWidth(q[10])
end
local function acomodar(p, vista)
	local enTorta = vista == "torta"
	for lado, l in ipairs(p.lados) do
		local y = 82 + (lado - 1) * 208
		Z.poner(l.marco, D, y, H, 200)
		l.t:ClearAllPoints()
		l.t:SetPoint("TOPLEFT", p.der, "TOPLEFT", D + 4, -(y + 1))
		l.nada:ClearAllPoints()
		l.nada:SetPoint("TOPLEFT", p.der, "TOPLEFT", D + 20, -(y + 90))
		Z.poner(l.torta, D + 4, y + 2, 196, 196)
		for k, c in ipairs(l.cab) do
			c:ClearAllPoints()
			c:SetPoint("TOPRIGHT", p.der, "TOPLEFT", D + ({ 262, 316, H - 8 })[k], -(y + 4))
		end
		Z.poner(l.r1, D, y + 21, H, 1)
		l.marco:SetShown(enTorta)
		l.torta:SetShown(enTorta)
		for _, o in ipairs({ l.t, l.r1, l.cab[1], l.cab[2], l.cab[3] }) do o:SetShown(not enTorta) end
		for k, f in ipairs(l.filas) do
			for _, o in ipairs({ f.d, f.p, f.v }) do o:ClearAllPoints() end
			f.chip:SetShown(enTorta)
			f.p:SetShown(not enTorta)
			if enTorta then
				Z.poner(f.chip, 2, 4, 5, 28)
				f.d:SetPoint("TOPLEFT", 46, -20)
				f.v:SetPoint("TOPRIGHT", -4, -19)
				f.v.ancho = 124
			else
				f.d:SetPoint("TOPRIGHT", p.der, "TOPLEFT", D + 262, -(y + 28 + (k - 1) * 27))
				f.p:SetPoint("TOPRIGHT", -(H - 316), -7)
				f.v:SetPoint("TOPRIGHT", -8, -6)
				f.v.ancho = 118
			end
			f.d:SetJustifyH(enTorta and "LEFT" or "RIGHT")
			f.v:SetWidth(f.v.ancho)
			f.sitio = sitio(vista, k, y)
			ponerFila(f, f.sitio)
		end
	end
end
-- Las porciones: las de menos del 2% se dibujan como 2%, para que se vean y se puedan tocar. El número que dicen es el de verdad.
local function porciones(F, total)
	if #F == 0 then return { { "CDB98C", 1 } } end
	local chicas, grandes, Q = 0, 0, {}
	for _, d in ipairs(F) do if d.v / math.max(1, total) < 0.02 then chicas = chicas + 1 else grandes = grandes + d.v end end
	for k, d in ipairs(F) do Q[k] = { d.color, d.v / math.max(1, total) < 0.02 and 0.02 or d.v / math.max(1, grandes) * (1 - 0.02 * chicas) } end
	return Q
end
local function dibujarDerecha(p, R, vista, dura) -- dura: lo que tarda en abrirse la moneda; nada, si ya está abierta
	local P = {}
	local enTorta = vista == "torta"
	for lado, l in ipairs(p.lados) do
		local F, total = motivos(R, lado)
		local y = 82 + (lado - 1) * 208
		l.mira, l.torta.luz = nil, {}
		l.nada:SetText((#F > 0 or enTorta) and "" or lado == 1 and "Sin ingresos todavía." or "Sin gastos.")
		local veces, falta = 0, false
		for k, f in ipairs(l.filas) do
			local d = F[k]
			f.dato = d
			f:SetShown(d ~= nil)
			if d then
				veces, falta = veces + d.veces, falta or d.falta
				Z.dibujar(f.icono, d.icono)
				f.n:SetText(d.n)
				f.v:SetText((enTorta and conSignoR or conSigno)(lado == 1 and d.v or -d.v))
				f.p:SetText((d.pct:gsub("menos del ", "<")))
				f.d:SetText(enTorta and d.pct or d.falta and d.veces == 0 and "?" or d.veces .. (d.falta and "+" or ""))
				Z.pintar(f.chip, d.color)
				f.nombre = d.n
				f.notas = { d.pct:gsub("^%l", string.upper) .. " de lo que " .. (lado == 1 and "entró" or "salió") .. (d.veces > 0 and ", en " .. d.veces .. (d.veces == 1 and " vez" or " veces") or ""), d.falta and "De lo más antiguo se conserva el total, no la cantidad de veces." or nil, }
				f.notas[#f.notas + 1] = "Clic: ver el detalle."
			end
		end
		local tabla = not enTorta and #F > 0
		l.r2:SetShown(tabla)
		Z.poner(l.r2, D, y + 23 + #F * 27, H, 1)
		for k, t in ipairs(l.tot) do
			t:SetShown(tabla)
			t:ClearAllPoints()
		end
		l.tot[1]:SetPoint("TOPLEFT", D + 34, -(y + 30 + #F * 27))
		l.tot[2]:SetPoint("TOPRIGHT", p.der, "TOPLEFT", D + 262, -(y + 30 + #F * 27))
		l.tot[3]:SetPoint("TOPRIGHT", p.der, "TOPLEFT", D + H - 8, -(y + 30 + #F * 27))
		l.tot[2]:SetText(veces .. (falta and "+" or ""))
		l.tot[3]:SetText(conSigno(lado == 1 and total or -total))
		l.torta.a:SetText(lado == 1 and "Entró" or "Salió")
		l.torta.b:SetText(#F > 0 and redondo(total) or "Nada")
		P[lado] = porciones(F, total)
	end
	if not enTorta then return A.Cortar("derecha") end
	local function poner(t) for lado, l in ipairs(p.lados) do l.torta:Dibujar(P[lado], t) end end
	if dura then A.Ir("derecha", dura, poner, A.suave, p.espera) else
		A.Cortar("derecha")
		poner(1)
	end
end
-- De una vista a la otra sin saltos: lo viejo se va, los renglones se deslizan hasta su lugar y recién ahí aparece lo nuevo.
local function pasarDerecha(p, vista, de)
	local sale, entra = {}, {}
	for lado, l in ipairs(p.lados) do
		local deTorta, deTabla = { l.torta, l.marco }, { l.t, l.r1, l.cab[1], l.cab[2], l.cab[3] }
		if l.filas[1].dato then for _, o in ipairs({ l.r2, l.tot[1], l.tot[2], l.tot[3] }) do deTabla[#deTabla + 1] = o end end
		for _, o in ipairs(vista == "torta" and deTabla or deTorta) do sale[#sale + 1] = o end
		for _, o in ipairs(vista == "torta" and deTorta or deTabla) do entra[#entra + 1] = o end
		for _, f in ipairs(l.filas) do for _, o in ipairs({ f.d, f.p, f.v, f.chip }) do entra[#entra + 1] = o end end
	end
	for _, o in ipairs(sale) do o:Show() end
	local function mover(t)
		local viejo, nuevo = math.max(0, 1 - t * 0.35 / 0.16), math.max(0, (t - 0.45) / 0.55)
		for _, o in ipairs(sale) do o:SetAlpha(viejo) end
		for _, o in ipairs(entra) do o:SetAlpha(nuevo) end
		local q = A.suave(t)
		for lado, l in ipairs(p.lados) do
			for k, f in ipairs(l.filas) do
				local a, b, c = de[lado][k], f.sitio, {}
				for i = 1, #b do c[i] = a[i] + (b[i] - a[i]) * q end
				ponerFila(f, c)
			end
		end
	end
	local function fin()
		p.asentar = nil
		for _, o in ipairs(sale) do
			o:Hide()
			o:SetAlpha(1)
		end
	end
	p.asentar = function()
		A.Cortar("vistas")
		mover(1)
		fin()
	end
	A.Ir("vistas", 0.35, mover, function(t) return t end, nil, fin)
end
local function mostrarVistas(p, si)
	p.iDer:SetShown(si)
	if si then return end
	for _, l in ipairs(p.lados) do
		for _, o in ipairs({ l.marco, l.t, l.nada, l.torta, l.r1, l.r2, l.cab[1], l.cab[2], l.cab[3], l.tot[1], l.tot[2], l.tot[3] }) do o:Hide() end
		for _, f in ipairs(l.filas) do f:Hide() end
	end
end
-- El detalle de un motivo. Los vendedores van visita por visita y los vuelos por recorrido; tocándolos se ve lo de adentro.
local VISITA = { ["Ventas a NPC"] = { "Vendiste", "qué vendiste", "Vendido a " }, ["Compras a NPC"] = { "Compraste", "qué compraste", "Comprado a " } }
local function cuando(p, t) return p.unDia and date("%H:%M", t) or date("%d/%m a las %H:%M", t) end
local function objetos(n) return n .. (n == 1 and " objeto" or " objetos") end
local function deObjeto(p, m, sinHora) -- un renglón: "8 x Colmillo grande", lo que salió cada uno y el total
	local n, q = m[4] ~= "" and m[4] or DI.Leer(m[2]), m.q
	local d = q and q > 1 and cobre(math.floor(math.abs(m[3]) / q + 0.5)) .. " cada uno" or nil
	local veces = (m[5] or 1) > 1 and not (q and m.v) and m[5] .. " veces" or nil
	local h = not sinHora and cuando(p, m[1]) or nil
	return { n = (q and q > 1 and q .. " × " or "") .. n, v = m[3], d = table.concat({ h or d or veces or "", h and (d or veces) or not h and d and veces or nil }, ", "), icono = m.i and C_Item.GetItemIconByID(m.i) or DI.ICONO[m[2]] }
end
local function detalle(p, R)
	local F, pie = {}, nil
	local mas = p.signo == 1
	local E = mas and R.e or R.s
	local V = VISITA[p.cat]
	local dentro
	if p.dentro and (V or p.cat == "Vuelos") then
		for _, v in ipairs(V and DI.Visitas(R, p.cat, p.signo) or DI.Recorridos(R)) do if v.k == p.dentro then dentro = v end end
	end
	if not dentro then p.dentro = nil end
	p.volver:Poner("Volver " .. (dentro and "a " .. (V and (mas and "Ventas" or "Compras") or "Vuelos") or p.desdeOtros and "a Otros " .. (mas and "ingresos" or "gastos") or "al diario"))
	p.t.ancho = H - p.volver.ancho - 8
	p.t:SetWidth(p.t.ancho)
	if p.cat == "otros" then
		local M = {}
		for _, d in ipairs((motivos(R, p.signo))) do if d.cat then M[d.cat] = true end end
		for c, v in pairs(E) do if not M[c] then F[#F + 1] = { cat = c, n = DI.Leer(c), v = mas and v or -v, icono = DI.ICONO[c], d = (pct(v, mas and R.entro or R.salio) .. " de lo que " .. (mas and "entró" or "salió")):gsub("^%l", string.upper) } end end
		p.t:SetText(mas and "Otros ingresos" or "Otros gastos")
		G.Motor.ordenar(F, function(x, y) return math.abs(x.v) > math.abs(y.v) end)
	elseif dentro and V then
		for _, m in ipairs(dentro.m) do 
			local e = deObjeto(p, m, true)
			if m[4] == "" then e.n = "Objetos sin identificar" end
			F[#F + 1] = e
		end
		G.Motor.ordenar(F, function(x, y) return math.abs(x.v) > math.abs(y.v) end)
		p.t:SetText(dentro.lugar or mas and "Ventas" or "Compras")
		pie = dentro.sabe and V[3] .. (dentro.quien or "un vendedor") .. ", el " .. date("%d/%m a las %H:%M", dentro.t) .. "." or "Es del " .. DI.corta(dentro.f) .. ". De ese día no quedó en qué visita fue cada cosa."
	elseif dentro then
		for _, m in ipairs(dentro.m) do F[#F + 1] = { n = date("%d/%m a las %H:%M", m[1]), v = m[3], d = (m[5] or 1) > 1 and m[5] .. " vuelos, el último a esa hora" or "", icono = DI.ICONO.Vuelos, t = m[1] } end
		G.Motor.ordenar(F, function(x, y) return x.t > y.t end)
		p.t:SetText("Vuelos")
		pie = dentro.k == "Recorrido sin registrar" and "Son vuelos de antes de que el libro anotara el recorrido." or dentro.k .. "."
	elseif V then
		local W = DI.Visitas(R, p.cat, p.signo)
		for _, v in ipairs(W) do
			local d
			if v.sabe then d = cuando(p, v.t) .. (v.q and ", " .. objetos(v.q) or "") else d = DI.corta(v.f) .. ", sin el detalle de la visita" end
			F[#F + 1] = { entra = v.k, n = v.sabe and (v.lugar and v.quien and v.lugar .. ": " .. v.quien or v.quien or v.lugar) or DI.Leer(p.cat), v = v.v, d = d, icono = DI.ICONO[p.cat], sabe = v.sabe }
		end
		p.t:SetText(mas and "Ventas" or "Compras")
		pie = #W > 0 and (#W == 1 and "Tocá la visita para ver " or "Son " .. #W .. " visitas. Tocá una para ver ") .. V[2] .. "."
	elseif p.cat == "Vuelos" then
		for _, v in ipairs(DI.Recorridos(R)) do F[#F + 1] = { entra = v.k, n = v.k, v = v.v, d = v.veces .. (v.veces == 1 and " vez" or " veces"), icono = DI.ICONO.Vuelos } end
		p.t:SetText("Vuelos")
		pie = #F > 0 and "Tocá un recorrido para ver cada vuelo con su hora."
	else
		for _, m in ipairs(R.m) do
			if m[2] == p.cat and (m[3] > 0) == mas then
				local e = deObjeto(p, m)
				local x = m.v and (G.PJ.diario.dias[R.de[m]].v or {})[m.v]
				if x and x[2] ~= "" then e.n = (x[3] ~= "" and x[3] .. ": " or "") .. x[2] end
				e.t = m[1]
				F[#F + 1] = e
			end
		end
		G.Motor.ordenar(F, function(x, y) return x.t > y.t end)
		p.t:SetText(DI.Leer(p.cat))
	end
	if p.cat ~= "otros" and not dentro then
		-- lo que ya no tiene detalle se muestra igual, así la lista siempre suma lo mismo que el total
		local falta = E[p.cat] or 0
		for _, f in ipairs(F) do falta = falta - math.abs(f.v) end
		if #F > 0 and falta > 0 then F[#F + 1] = { n = "Movimientos más antiguos", v = mas and falta or -falta, d = "Se conserva el total, no el detalle", icono = DI.ICONO[p.cat] } end
	end
	local mayor = 1
	for _, f in ipairs(F) do mayor = math.max(mayor, math.abs(f.v)) end
	local d2 = p.barra.ajustar(#F, 12)
	for k, f in ipairs(p.f) do
		local e = p.barra.Cabe(k) and F[d2 + k] or nil
		f:SetShown(e ~= nil)
		if e then
			f.cat, f.entra, f.nombre = e.cat, e.entra, e.n
			f.notas = { e.d ~= "" and e.d or nil }
			if e.cat or e.entra then f.notas[#f.notas + 1] = "Clic: ver el detalle." end
			Z.dibujar(f.icono, e.icono)
			f.n:SetText(e.n)
			f.d:SetText(e.d)
			f.v:SetText(conSigno(e.v))
			f.v:SetTextColor(hex(e.v > 0 and Z.VERDE or ROJO))
			-- la barrita compara un motivo con otro; adentro de uno solo, el número va en el medio
			f.p:SetShown(e.cat ~= nil)
			f.n:SetPoint("TOPLEFT", 40, e.d == "" and -11 or -5)
			f.v:SetPoint("TOPLEFT", H - 134, e.cat and -5 or -11)
			Z.pintar(f.p, e.v > 0 and "2F8A36" or "A83020")
			f.p:SetWidth(math.max(2, 126 * math.abs(e.v) / mayor))
		end
	end
	-- la explicación va debajo de lo anotado, si queda lugar
	if p.cat == "Sin clasificar" and #F > 0 then pie = "Es oro que entró o salió sin que el juego avisara el motivo. Está contado en tu total: no falta ni sobra nada." end
	local entra = pie and #F > 0 and #F <= 10
	p.nada:SetText(#F > 0 and "" or "El detalle de esos días ya no se conserva: quedan los totales.")
	p.pieD:SetText(entra and pie or "")
	p.pieD:ClearAllPoints()
	if entra then p.pieD:SetPoint("TOPLEFT", p.f[#F], "BOTTOMLEFT", 6, -10) end
end

local function hacer(p)
	p.periodo = gusto().periodo or "14"
	hacerIzquierda(p)
	hacerDerecha(p)
	function p.punto(k)
		local q = k and p.sitios and p.sitios[k]
		p.guia:SetShown(q ~= nil)
		p.monedas[2]:SetShown(q ~= nil)
		if q then
			Z.poner(p.guia, q[1], 22, 1, p.piso - 22)
			p.monedas[2]:ClearAllPoints()
			p.monedas[2]:SetPoint("CENTER", p.graf, "TOPLEFT", q[1], -q[2])
		end
	end
	p.punto(nil)
end

local function refrescar(p)
	local elige, g = p.periodo == "fechas", gusto()
	p.espera = L.espera or 0
	if p.asentar then p.asentar() end -- si justo estaba cambiando de vista, se termina ya
	if A.Moviendo("izquierda vieja") then
		A.Cortar("izquierda vieja")
		p.gBarras:SetAlpha(1)
		p.gLinea:SetAlpha(1)
	end
	p.fPer:refrescar()
	for _, x in ipairs({ p.tHasta, p.fDesde, p.fHasta }) do x:SetShown(elige) end
	p.fDesde:refrescar()
	p.fHasta:refrescar()
	local a, b = rango(p)
	local R = DI.Resumen(a, b)
	local S, modo = DI.Tramos(a, b)
	S.modo = modo
	-- ¿cambió algo desde la última vez que se dibujó?
	local llega = 0 -- hasta qué tramo hay oro: con el libro abierto, la hora avanza
	for k, d in ipairs(S) do if d.fin then llega = k end end
	local firma = table.concat({ p.periodo, a, b, R.entro, R.salio, #S, #R.m, llega, S[1] and S[1].corto or "" }, ";")
	local nuevo, estrena = firma ~= p.firma, L.estrena
	p.firma = firma
	-- las tres cuentas
	local viejo = p.cuenta or {}
	p.cuenta = { R.entro, R.salio, R.entro - R.salio }
	for k, v in ipairs(p.cuenta) do
		local c = p.caja[k].v
		c:SetTextColor(hex((k == 2 or v < 0) and ROJO or Z.VERDE))
		if nuevo or estrena then A.Contar("caja" .. k, estrena and 0 or viejo[k], v, function(x) c:SetText(k == 3 and conSigno(x) or cobre(x)) end, p.espera) end
	end
	-- la izquierda
	local vista = (g.izq == "oro" or g.izq == "consejos") and g.izq or "dias"
	local otra = vista ~= p.vista
	p.vista = vista
	p.iIzq:Nombre(1, ({ hora = "Hora por hora", dia = "Día por día", semana = "Por semana", mes = "Por mes" })[modo])
	-- con las fechas a la vista queda poco lugar: solo los dibujitos
	if p.iIzq.medida ~= (elige and 76 .. "c" or tostring(H - 150)) then
		p.iIzq:SetPoint("TOPLEFT", elige and M + H - 76 or M + 150, -49)
		p.iIzq:Medir(elige and 76 or H - 150, elige)
	end
	p.iIzq:Poner(vista == "consejos" and 3 or vista == "oro" and 2 or 1)
	-- "Mis consejos" ocupa toda la hoja: la balanza en lugar del gráfico y sus cuentas
	local pesa = vista == "consejos"
	for _, x in ipairs({ p.graf, p.control, p.pie, p.caja[1], p.caja[2], p.caja[3], p.datos[1], p.datos[2], p.datos[3] }) do x:SetShown(not pesa) end
	p.balanza:SetShown(pesa)
	if pesa then p.balanza:Ver(a, b, estrena or otra) end
	local hay = not pesa and #S > 0 and (R.entro + R.salio > 0 or vista == "oro")
	p.gBarras:SetShown(hay and vista == "dias")
	p.gLinea:SetShown(hay and vista == "oro")
	if otra and hay and not estrena and p.dibujado then -- el gráfico viejo se va de a poco, mientras se dibuja el nuevo
		local va = vista == "oro" and p.gBarras or p.gLinea
		va:Show()
		A.Ir("izquierda vieja", A.CORTO, function(t) va:SetAlpha(1 - t) end, nil, nil, function()
			va:SetAlpha(1)
			va:SetShown(p.vista == (va == p.gLinea and "oro" or "dias"))
		end)
	end
	p.dibujado = hay
	p.nadaG:SetText(hay and "" or "No hay movimientos en estas fechas. Se registran solos mientras jugás.")
	local paso = ANCHO_G / math.max(1, #S)
	local cada = math.max(1, math.ceil(#S / 7))
	for k, c in ipairs(p.barras) do
		local d = hay and S[k] or nil
		c:SetShown(d ~= nil)
		c.t:SetShown(d ~= nil)
		if d then
			c.d, c.k = d, k
			Z.poner(c, X0 + (k - 1) * paso, 5, paso, ALTO_G - 10)
			c.t:ClearAllPoints()
			c.t:SetPoint("TOP", p.graf, "TOPLEFT", X0 + (k - 0.5) * paso, -(PISO_G + 2))
			c.t:SetText((k - 1) % cada == 0 and d.corto or "")
		end
	end
	if not hay then rayas(p, {})
	elseif nuevo or otra or estrena then
		local mueve = (estrena or otra) and "cero" or "sigue"
		if vista == "oro" then dibujarOro(p, S, mueve) else dibujarBarras(p, S, mueve) end
	end
	if vista == "oro" then p.punto(nil) end
	-- lo que conviene saber de un vistazo
	local mejor, con, gasto, peor = nil, 0, nil, 0
	for _, d in ipairs(S) do
		if d.entro + d.salio > 0 then con = con + 1 end
		if d.entro - d.salio > 0 and (not mejor or d.entro - d.salio > mejor.entro - mejor.salio) then mejor = d end
	end
	for c, v in pairs(R.s) do if v > peor or v == peor and gasto and c < gasto then gasto, peor = c, v end end
	local uno, varios = unpack(({ hora = { "hora", "horas" }, dia = { "día", "días" }, semana = { "semana", "semanas" }, mes = { "mes", "meses" } })[modo])
	local function dato(k, t, n, v)
		local f = p.datos[k]
		f.a:SetText(t)
		f.b:SetText(n)
		f.c:SetText(v and conSignoR(v) or "")
		f.c:SetTextColor(hex((v or 0) < 0 and ROJO or Z.VERDE))
	end
	dato(1, "Tu mejor " .. uno, mejor and mejor.largo:gsub("^%l", string.upper) or "Todavía ninguno", mejor and mejor.entro - mejor.salio)
	if modo == "hora" or modo == "semana" then if not mejor then p.datos[1].b:SetText("Todavía ninguna") end end
	dato(2, "Por " .. uno .. " jugad" .. ((modo == "hora" or modo == "semana") and "a" or "o"), con .. " " .. (con == 1 and uno or varios), con > 0 and math.floor((R.entro - R.salio) / con + 0.5) or nil)
	dato(3, "Mayor gasto", gasto and (CORTO[gasto] or DI.Leer(gasto)) or "Ninguno", gasto and -peor)
	-- si cuadra
	p.control:Tenir(R.cuadra and "BFD890" or "F2B050", 0.5, R.cuadra and "5E8A3A" or "A8560F")
	p.tControl:SetTextColor(hex(R.cuadra and Z.VERDE or ROJO))
	p.control.cuenta = nil
	if R.ini then
		p.tControl:SetText(R.cuadra and (b >= T(0) and "Todo coincide: lo registrado es igual al oro que tenés." or "Todo coincide: lo registrado es igual al oro que tenías.") or "No coincide: lo registrado y tu oro son distintos.")
		p.control.titulo = "Balance"
		p.control.cuenta = { { "Empezaste con", cobre(R.ini) }, { "Entró", conSigno(R.entro) }, { "Salió", conSigno(-R.salio) }, { "Terminaste con", cobre(R.fin) } }
		p.control.nota = (S.sinHora or 0) > 0 and "De " .. cobre(S.sinHora) .. " no guardé la hora: están en los totales, no en el gráfico." or nil
	else p.tControl:SetText("Sin datos en estas fechas.") end
	-- la derecha
	p.unDia = a == b
	local dia = G.Dia.Dibujar(p, a, b)
	p.volver:SetShown(p.cat ~= nil)
	p.t.ancho = H
	p.t:SetWidth(H)
	mostrarVistas(p, p.cat == nil and not dia)
	p.vacio:SetShown(not p.cat and not dia and R.entro + R.salio == 0)
	if p.cat then
		p.vistaD = nil
		return detalle(p, R)
	end
	for _, f in ipairs(p.f) do f:Hide() end
	p.pieD:SetText("")
	p.barra.ver(false)
	if dia then
		p.vistaD = nil
		p.t:SetText("")
		p.nada:SetText("")
		return
	end
	local der = g.der == "tabla" and "tabla" or "torta"
	p.t:SetText("Entradas y salidas")
	p.iDer:Poner(der == "tabla" and 2 or 1)
	if R.entro + R.salio == 0 then
		p.vistaD = nil
		mostrarVistas(p, false)
		p.nada:ClearAllPoints()
		p.nada:SetPoint("TOPLEFT", D, -150)
		p.nada:SetText("Acá vas a ver en qué ganaste y en qué gastaste tu oro.")
		return
	end
	p.nada:SetText("")
	local cambia, de = der ~= p.vistaD, nil
	if cambia and p.vistaD and not estrena and A.Prendido() then
		de = {}
		for lado, l in ipairs(p.lados) do
			de[lado] = {}
			for k, f in ipairs(l.filas) do de[lado][k] = f.sitio end
		end
	end
	if cambia then acomodar(p, der) end
	p.vistaD = der
	if cambia or nuevo or estrena then dibujarDerecha(p, R, der, 0.7) end
	if de then pasarDerecha(p, der, de) end
end
L.Pagina("Diario", hacer, refrescar)
