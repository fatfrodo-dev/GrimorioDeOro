-- Lo que el mapa muestra recién de cerca: barcos, zepelines, el tranvía, los maestros de vuelo y las entradas de las mazmorras. Dibujos a tinta (pedido del 2/1/2027).
-- Tocar un transporte lleva el mapa a su destino y deja por dónde volver. Tocar una entrada abre una ficha con sus jefes. Los datos están en Puertos_datos.lua.
local _, G = ...
local Z, A, M, CI, X, D = G.Piezas_, G.Animar, G.Atlas, G.Ciudades, G.Mazmorras, G.PuertosDatos
local Q = {}
G.Puertos = Q
local FELL = Z.ARTE .. "Fell.ttf"
local DESDE, LLENO = 1.35, 1.5 -- a esta distancia ya se leen los pueblos
local TAM, AIRE = 30, 31 -- cuánto mide cada dibujo y a cuánto queda del que tiene al lado, en píxeles
local CELDA = { barco = 0, zepelin = 1, tranvia = 2, entrada = 3, vuelo = 4 }
local COMO = { barco = "Barco a ", zepelin = "Zepelín a ", tranvia = "Tranvía a " }
local DE = { A = "Alianza", H = "Horda", AH = "las dos facciones" }

local function niveles(m) return m.niv[1] == m.niv[2] and "Nivel " .. m.niv[1] or "Niveles " .. m.niv[1] .. " a " .. m.niv[2] end

local capa, eje, mapa
local P = {} -- { que, x, y (en u), mapa, fac, ajeno, ... }
local juntos = {} -- los que de cerca se pisarían: { uno, otro }
local vistos = {}
local tam, aire = TAM, AIRE -- adentro de una ciudad, un poco más grandes: el dibujo de abajo tiene más detalle
Q.P, Q.vistos = P, vistos

local function lugar(id) -- el nombre que le da el juego, en su idioma
	local ok, t = pcall(C_Map.GetAreaInfo or error, id)
	return ok and t ~= "" and t or nil
end
local function mas(que, id, x, y, fac, q)
	local ux, uy = M.Lugar(id, x, y)
	if not ux then return end
	q = q or {}
	q.que, q.mapa, q.x, q.y, q.px, q.py, q.fac = que, id, ux, uy, x, y, fac
	q.ajeno = fac == (G.esHorda and "A" or "H")
	P[#P + 1] = q
end
local function juntar()
	for _, d in ipairs(D.VIAJES) do
		local q = { lugar = lugar(d[6]), va = {} }
		for k = 7, #d do q.va[#q.va + 1] = { mapa = d[k][1], x = d[k][2], y = d[k][3], lugar = lugar(d[k][4]) } end
		if q.va[1] and q.va[1].lugar then mas(d[1], d[2], d[3], d[4], d[5], q) end
	end
	for _, d in ipairs(D.VUELOS) do mas("vuelo", d[1], d[2], d[3], d[4], { lugar = d[5] }) end
	for _, d in ipairs(D.ENTRADAS) do
		local m = X.De(d[1])
		for k = 2, m and #d or 0 do mas("entrada", d[k][1], d[k][2], d[k][3], nil, { maz = m, segunda = d[k][1] ~= d[2][1] }) end
	end
	for i = 1, #P do for j = i + 1, #P do
		if math.abs(P[i].x - P[j].x) < AIRE / DESDE and math.abs(P[i].y - P[j].y) < AIRE / DESDE then juntos[#juntos + 1] = { P[i], P[j] } end
	end end
end

-- ---- cada dibujo
local function cartel(q)
	if q.que == "entrada" then
		local m = q.maz
		G.CT(m.nombre)
		G.CL(niveles(m) .. ". " .. (q.segunda and "Otra entrada, en " .. ((C_Map.GetMapInfo(q.mapa) or {}).name or "otra zona") or X.Queda(m)) .. ".", 1, 1, 1)
		return G.CL("Clic: sus jefes.", 0.6, 0.9, 0.6)
	elseif q.que == "vuelo" then
		G.CT("Maestro de vuelo")
		return G.CL(q.lugar .. " · " .. (q.fac == "AH" and "Para " or "") .. DE[q.fac], 1, 1, 1)
	end
	G.CT(COMO[q.que] .. q.va[1].lugar)
	G.CL("Sale de " .. (q.lugar or "") .. " · " .. (q.fac == "AH" and "Para " or "") .. DE[q.fac], 1, 1, 1)
	for k = 2, #q.va do G.CL("Después sigue a " .. q.va[k].lugar .. ".", 1, 1, 1) end
	if q.va[1].mapa > 0 then G.CL("Clic: ver a dónde llega.", 0.6, 0.9, 0.6) else G.CL("Ese lugar no está en este mapa.", 0.7, 0.7, 0.7) end
end
local function armar(q)
	local f = CreateFrame("Button", nil, capa)
	f:SetSize(TAM, TAM)
	f.dib = M.quieta(Z.imagen(f, M.ARTE .. "Puertos.tga", "ARTWORK"))
	local c = CELDA[q.que] * 100
	f.dib:SetTexCoord(c / 512, (c + 96) / 512, 16 / 128, 112 / 128)
	f.dib:SetPoint("CENTER")
	f.dib:SetSize(TAM, TAM)
	if q.ajeno then -- los de la otra facción, apagados
		f.dib:SetDesaturated(true)
		f.dib:SetVertexColor(0.95, 0.86, 0.68)
		f.dib:SetAlpha(0.6)
	end
	f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	local va = 0
	local function medir() f.dib:SetSize(tam * (1 + 0.16 * va), tam * (1 + 0.16 * va)) end
	f.medir = medir
	local function crecer(a) -- se levanta un poco del papel al apuntarlo
		local desde = va
		A.Ir(f, A.CORTO, function(t)
			va = desde + (a - desde) * t
			medir()
		end)
	end
	f:SetScript("OnEnter", function(self)
		crecer(1)
		if Q.ficha and Q.ficha:IsShown() and Q.ficha.q == q then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		cartel(q)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() crecer(0) GameTooltip:Hide() end)
	f:SetScript("OnHide", function() A.Cortar(f) va = 0 medir() end)
	f:SetScript("OnClick", function(_, tecla)
		GameTooltip:Hide()
		if tecla == "RightButton" then return M.Salir() end
		if q.que == "entrada" then Z.sonar("elegir") Q.Ficha(q) elseif q.va then Q.Viajar(q) end
	end)
	q.f = f
	return f
end

-- ---- la ficha de una mazmorra: cómo se llama, para qué niveles, quiénes son los jefes y su página.
-- Los botones van en una lista: cuando se pueda ver por dentro, "Entrar" es uno más.
local JEFES = 6
local BOTONES = {
	{ "Ver en Mazmorras", function(q) G.Libro.VerMazmorra(q.maz) end },
}
local function papel(f, tinta)
	for k, q in ipairs({ { tinta or "4A2C12", 0 }, { "F1DFB0", 1.5 }, { tinta or "4A2C12", 3.5 }, { "F1DFB0", 4.3 } }) do
		local t = f:CreateTexture(nil, "BACKGROUND", nil, k)
		t:SetColorTexture(Z.hex(q[1]))
		t:SetPoint("TOPLEFT", q[2], -q[2])
		t:SetPoint("BOTTOMRIGHT", -q[2], q[2])
	end
end
local function letra(p, tam, h, x, y, ancho)
	local t = p:CreateFontString(nil, "OVERLAY")
	if not t:SetFont(FELL, tam, "") then t:SetFont(STANDARD_TEXT_FONT, tam, "") end
	t:SetTextColor(Z.hex(h))
	if x then t:SetPoint("TOPLEFT", x, -y) end
	if ancho then t:SetWidth(ancho) t:SetJustifyH("LEFT") t:SetWordWrap(false) end
	return t
end
local ANCHA = 214 -- lo menos que mide; se estira hasta 300 si el nombre o la zona lo piden
local function hacerFicha()
	local f = CreateFrame("Frame", nil, mapa)
	f:SetFrameLevel(capa:GetFrameLevel() + 9)
	f:SetWidth(ANCHA)
	f:EnableMouse(true)
	papel(f)
	f.t = letra(f, 18, "5A1408", 14, 11)
	f.d = letra(f, 13, "4A2C12", 14, 34)
	f.r = Z.pluma(f, 14, 53, ANCHA - 28, 1)
	f.j = {}
	for k = 1, JEFES do f.j[k] = letra(f, 14, "2E1A0A", 22, 60 + (k - 1) * 18, ANCHA - 36) end
	f.b = {}
	for k, b in ipairs(BOTONES) do f.b[k] = Z.boton(f, 14, 60, ANCHA - 28, 24, b[1], nil, function() b[2](f.q) end, 12) end
	f.x = CreateFrame("Button", nil, f)
	f.x:SetSize(22, 22)
	f.x:SetPoint("TOPRIGHT", -7, -7)
	f.x.t = letra(f.x, 17, "9C1C10")
	f.x.t:SetPoint("CENTER")
	f.x.t:SetText("×")
	f.x:SetScript("OnClick", function() Z.sonar("elegir") Q.Cerrar() end)
	f:Hide()
	Q.ficha = f
	return f
end
function Q.Cerrar()
	local f = Q.ficha
	if not (f and f:IsShown()) or f.sale then return end
	f.sale = true
	local desde = f:GetAlpha()
	A.Ir(f, A.CORTO, function(t) f:SetAlpha(desde * (1 - t)) end, nil, 0, function() f.sale = nil f:Hide() end)
end
-- dónde entra la ficha sin tapar su entrada: al costado, abajo o arriba. x, y: la entrada en la ventana. Devuelve la esquina y cuánto faltaría correr el mapa
local LADOS = { "der", "izq", "abajo", "arriba" }
local function lugarDe(f, lado, x, y, w, h)
	local a, b, d = f.ancha, f:GetHeight(), tam * 0.7
	if lado == "der" or lado == "izq" then
		local al = lado == "der" and x + d or x - d - a
		local bien = math.max(6, math.min(w - a - 6, al))
		return bien, math.max(6, math.min(h - b - 6, y - 40)), bien - al, 0
	end
	local ar = lado == "abajo" and y + d or y - d - b
	local bien = math.max(6, math.min(h - b - 6, ar))
	return math.max(6, math.min(w - a - 6, x - a / 2)), bien, 0, bien - ar
end
local function elegirLado(f, x, y, w, h) -- el primero que entra; si no, el que pide correr menos el mapa
	local mejor, falta
	for _, l in ipairs(LADOS) do
		local _, _, dx, dy = lugarDe(f, l, x, y, w, h)
		local d = math.abs(dx) + math.abs(dy)
		if d < 0.5 then return l, 0, 0 end
		if not falta or d < math.abs(falta[1]) + math.abs(falta[2]) then mejor, falta = l, { dx, dy } end
	end
	return mejor, falta[1], falta[2]
end
function Q.Ficha(q)
	local f = Q.ficha or hacerFicha()
	local desde = f:IsShown() and f.q == q and f:GetAlpha() or 0
	if f:IsShown() and f.q == q and not f.sale then return Q.Cerrar() end
	local m, J = q.maz, X.Jefes(q.maz)
	f.q, f.sale = q, nil
	f.t:SetText(m.nombre)
	local otra = q.segunda and C_Map.GetMapInfo(q.mapa) -- la que tiene otra boca en otra zona dice la de esa boca
	f.d:SetText(niveles(m) .. " · " .. (otra and otra.name or m.en))
	local N, ya = {}, {}
	for _, j in ipairs(J) do if not ya[j.nombre] then ya[j.nombre] = true N[#N + 1] = j.nombre end end
	local van = #N > JEFES and JEFES - 1 or #N
	for k, t in ipairs(f.j) do
		t:SetText(k <= van and N[k] or k == van + 1 and #N > JEFES and "y " .. #N - van .. " jefes más" or "")
		t:SetTextColor(Z.hex(k <= van and "2E1A0A" or "7A5A30"))
	end
	local largo = math.max(f.t:GetStringWidth() + 46, f.d:GetStringWidth() + 30)
	for _, t in ipairs(f.j) do t:SetWidth(0) largo = math.max(largo, t:GetStringWidth() + 46) end
	f.ancha = math.ceil(math.max(ANCHA, math.min(300, largo)))
	f:SetWidth(f.ancha)
	f.r:SetWidth(f.ancha - 28)
	for _, t in ipairs(f.j) do t:SetWidth(f.ancha - 36) end
	local y = 66 + math.min(JEFES, #N) * 18
	for k, b in ipairs(f.b) do
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", 14, -(y + (k - 1) * 28))
		b:SetWidth(f.ancha - 28)
	end
	f:SetHeight(y + #f.b * 28 + 8)
	f:SetAlpha(desde)
	f:Show()
	f.lado = nil
	M.Dibujar()
	local falta = f.falta
	if falta and (falta[1] ~= 0 or falta[2] ~= 0) then -- no entra a ningún lado: el mapa se corre lo justo
		local cx, cy, s = M.Centro()
		M.Ir(cx - falta[1] / s, cy - falta[2] / s, s, nil, true)
	end
	A.Ir(f, A.CORTO, function(t) f:SetAlpha(desde + (1 - desde) * t) end)
end

-- ---- el viaje: se aleja hasta ver las dos puntas, cruza una línea de puntos con el barco encima, y baja en el destino
local vuelta, cruce -- cómo estaba el mapa antes; lo que se está cruzando: { q, x1, y1, x2, y2, k }
local volver
local function arco(c, t) -- apenas curvo, como se dibuja un rumbo
	local mx, my = (c.x1 + c.x2) / 2, (c.y1 + c.y2) / 2 - math.abs(c.x2 - c.x1) * 0.12
	local a, b, d = (1 - t) ^ 2, 2 * t * (1 - t), t * t
	return a * c.x1 + b * mx + d * c.x2, a * c.y1 + b * my + d * c.y2
end
-- los puntos del rumbo, en píxeles, para que el mapa los dibuje con su línea de siempre
function Q.Rumbo()
	local c = cruce
	if not (c and c.k > 0) then return end
	local R, v = {}, M.v
	for j = 0, 24 do
		local x, y = arco(c, j / 24)
		R[j + 1] = { (x - v.x) * v.s, (y - v.y) * v.s }
	end
	return R, c.k
end
local function hacerVolver()
	local b = CreateFrame("Button", nil, mapa)
	b:SetFrameLevel(capa:GetFrameLevel() + 7)
	b:SetHeight(28)
	b:SetPoint("TOPLEFT", 10, -10)
	papel(b)
	b.i = Z.imagen(b, Z.ARTE .. "Flecha.tga", "ARTWORK")
	b.i:SetSize(15, 15)
	b.i:SetPoint("LEFT", 11, 0)
	b.i:SetRotation(math.pi / 2)
	b.i:SetVertexColor(Z.hex("9C1C10"))
	b.t = letra(b, 16, "5A1408")
	b.t:SetPoint("LEFT", 31, 0.5)
	b:SetScript("OnEnter", function(self) self.t:SetTextColor(Z.hex("B8281A")) end)
	b:SetScript("OnLeave", function(self) self.t:SetTextColor(Z.hex("5A1408")) end)
	b:SetScript("OnClick", function()
		local d = vuelta
		if not d then return end
		Z.sonar("elegir")
		Q.Soltar()
		M.Ir(d.x, d.y, d.s)
	end)
	b:Hide()
	volver = b
	Q.volver = b
end
local function mostrarVolver(si)
	if not volver then if not si then return end hacerVolver() end
	if si == (volver.si == true) then return end
	volver.si = si
	if si then
		volver.t:SetText("Volver a " .. vuelta.lugar)
		volver:SetWidth(math.ceil(volver.t:GetStringWidth()) + 46)
		volver:SetAlpha(0)
		volver:Show()
	end
	local desde = volver:GetAlpha()
	A.Ir(volver, A.MEDIO, function(t) volver:SetAlpha(desde + ((si and 1 or 0) - desde) * t) end, nil, 0, function() volver:SetShown(volver.si == true) end)
end
function Q.Soltar() -- moviste el mapa, o ya volviste: se olvida el viaje
	if cruce then A.Cortar("cruce del mapa") cruce = nil if Q.nave then Q.nave:Hide() end end
	vuelta = nil
	mostrarVolver(false)
end
local function llegar(q)
	local d = q.va[1]
	if CI.D[d.mapa] then M.IrACiudad(d.mapa, d.x, d.y) else
		local x, y = M.Lugar(d.mapa, d.x, d.y)
		M.Ir(x, y, 2.2)
	end
end
function Q.Viajar(q)
	local d = q.va[1]
	local x2, y2 = nil, nil
	if d.mapa > 0 then x2, y2 = M.Lugar(d.mapa, d.x, d.y) end
	if not x2 then return Z.sonar("no") end
	Z.sonar("elegir")
	Q.Cerrar()
	Q.Soltar()
	local x, y, s = M.Centro()
	vuelta = { x = x, y = y, s = s, lugar = q.lugar or "donde estabas" }
	M.suelto = nil
	if not A.Prendido() then
		llegar(q)
		M.suelto = nil
		return mostrarVolver(true)
	end
	local c = { q = q, x1 = q.x, y1 = q.y, x2 = x2, y2 = y2, k = 0 }
	cruce = c
	M.Encuadrar({ { q.x, q.y }, { x2, y2 } }, 1.3)
	M.suelto = nil
	A.Ir("cruce del mapa", 1.15, function(t)
		c.k = t
		M.Dibujar()
	end, A.suave, 0.75, function()
		if cruce ~= c then return end
		llegar(q)
		M.suelto = nil
		-- la línea se queda un momento mientras el mapa baja, y se va
		A.Ir("cruce del mapa", 0.5, function(t) c.sale = t end, nil, 0, function()
			if cruce == c then cruce = nil end
			if Q.nave then Q.nave:Hide() end
			M.Dibujar()
		end)
		mostrarVolver(true)
	end)
end
local function dibujarNave(v)
	local c = cruce
	if not c or c.k <= 0 then return end
	local n = Q.nave
	if not n then
		n = CreateFrame("Frame", nil, capa)
		n:SetFrameLevel(capa:GetFrameLevel() + 5)
		n:SetSize(TAM + 6, TAM + 6)
		n.t = M.quieta(Z.imagen(n, M.ARTE .. "Puertos.tga", "ARTWORK"))
		n.t:SetAllPoints()
		Q.nave = n
	end
	local celda = CELDA[c.q.que] * 100
	n.t:SetTexCoord(celda / 512, (celda + 96) / 512, 16 / 128, 112 / 128)
	local x, y = arco(c, c.k)
	n:SetPoint("CENTER", eje, "CENTER", (x - v.x) * v.s, -(y - v.y) * v.s)
	n:SetAlpha(math.min(1, c.k * 8) * (1 - (c.sale or 0)))
	n:Show()
end

-- ---- en cada cuadro en que el mapa se mueve. ven: la ventana; rx, ry: el punto fijo; asoma: lo de afuera del paño plegado aparece de a poco
function Q.Dibujar(v, ven, rx, ry, asoma)
	if not capa then return end
	if M.suelto and (vuelta or cruce) then Q.Soltar() end
	local s = v.s
	local a = M.paso(s, DESDE, LLENO)
	wipe(vistos)
	capa:SetShown(a > 0.02 or cruce ~= nil)
	dibujarNave(v)
	if a <= 0.02 then
		for _, q in ipairs(P) do if q.f then q.f:Hide() end end
		if Q.ficha and Q.ficha:IsShown() then Q.Cerrar() end
		return
	end
	local dentro
	for _, c in pairs(CI.D) do if c.p > 0 then dentro = c end end
	local mide = TAM * (1 + 0.2 * (dentro and dentro.p or 0))
	tam, aire = mide, mide * AIRE / TAM
	local x0, x1, y0, y1 = ven[1] - rx - TAM, ven[3] - rx + TAM, ven[2] - ry - TAM, ven[4] - ry + TAM
	for _, q in ipairs(P) do
		local x, y = (q.x - v.x) * s, (q.y - v.y) * s
		q.a = 0
		if x > x0 and x < x1 and y > y0 and y < y1 then
			q.sx, q.sy, q.a = x, y, a
			-- con una ciudad abierta se ven las suyas; lo que queda abajo del plano se va
			if dentro and q.mapa ~= dentro.id and q.x > dentro.x0 and q.x < dentro.x1 and q.y > dentro.y0 and q.y < dentro.y1 then q.a = a * (1 - M.paso(dentro.p, 0, 0.35)) end
		end
		if q.a <= 0.02 then if q.f then q.f:Hide() end else vistos[#vistos + 1] = q end
	end
	-- dos que se pisarían se corren lo justo, cada uno para su lado
	for _ = 1, 3 do
		for _, j in ipairs(juntos) do
			local p, q = j[1], j[2]
			if p.a > 0.02 and q.a > 0.02 then
				local dx, dy = q.sx - p.sx, q.sy - p.sy
				local d = math.sqrt(dx * dx + dy * dy)
				if d < aire then
					if d < 0.5 then dx, dy, d = 1, 0, 1 end
					local k = (aire - math.min(d, aire)) / 2 / d
					if d == 1 then k = aire / 2 end
					p.sx, p.sy, q.sx, q.sy = p.sx - dx * k, p.sy - dy * k, q.sx + dx * k, q.sy + dy * k
				end
			end
		end
	end
	for _, q in ipairs(vistos) do
		local f = q.f or armar(q)
		f:SetPoint("CENTER", eje, "CENTER", q.sx, -q.sy)
		if f.tam ~= tam then f.tam = tam f.medir() end
		f:SetAlpha(q.a * asoma(q.sx, q.sy) * (cruce and 0.35 or 1))
		f:Show()
	end
	local f = Q.ficha
	if f and f:IsShown() then
		local q = f.q
		local w, h = ven[3] - ven[1], ven[4] - ven[2]
		if q.a <= 0.02 or q.sx < x0 + TAM or q.sx > x1 - TAM or q.sy < y0 + TAM or q.sy > y1 - TAM then return Q.Cerrar() end
		-- donde estaba, mientras entre entera sin tapar la entrada
		local x, y = q.sx - (ven[1] - rx), q.sy - (ven[2] - ry)
		local al, ar, dx, dy
		if f.lado then al, ar, dx, dy = lugarDe(f, f.lado, x, y, w, h) end
		if not f.lado or dx ~= 0 or dy ~= 0 then
			local l, a, b = elegirLado(f, x, y, w, h)
			if not f.lado or a == 0 and b == 0 then f.lado = l end
			al, ar, dx, dy = lugarDe(f, f.lado, x, y, w, h)
		end
		f.falta = { dx, dy }
		f:ClearAllPoints()
		f:SetPoint("TOPLEFT", mapa, "TOPLEFT", al, -ar)
	end
end
-- un nombre no se escribe encima de un dibujo: cuánto correrlo
-- lado: -1 para arriba, 1 para abajo, o el que quede más cerca
function Q.Correr(x, y, n, lado_)
	local para = lado_ -- con dos dibujos seguidos, siempre para el mismo lado: si no, uno lo empuja encima del otro
	for _ = 1, 3 do
		local movio
		for _, q in ipairs(vistos) do
			local dy, hueco = y - q.sy, tam * 0.48 + n.tam / 2
			if math.abs(dy) < hueco - 0.5 then
				local lado = 1 - M.paso(math.abs(q.sx - x) - n.ancho / 2, tam * 0.35, tam * 0.35 + 14)
				if lado > 0 then
					local a = para or dy < 0 and -1 or 1
					if lado > 0.5 then para = a end
					y, movio = y + (a * hueco - dy) * lado, true
				end
			end
		end
		if not movio then break end
	end
	return y
end

function Q.Hacer(mapa_, eje_, nivel)
	mapa, eje = mapa_, eje_
	capa = CreateFrame("Frame", nil, mapa)
	capa:SetAllPoints(eje)
	capa:SetFrameLevel(nivel)
	Q.capa = capa
	juntar()
	capa:SetScript("OnHide", function() if Q.ficha and not mapa:IsVisible() then Q.ficha:Hide() Q.ficha.sale = nil end end)
end
