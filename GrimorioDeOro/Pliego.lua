-- La lámina del mapa: un papel doblado que ocupa la hoja derecha y se abre tirando de su punta. Se levanta el canto, junto al lomo, y dos paños se estiran en zigzag
-- sobre la otra hoja, siempre con el dibujo encima. El dibujo de la parte plegada no se mueve ni cambia de tamaño.
local _, G = ...
local Z, A, M = G.Piezas_, G.Animar, G.Atlas
local F = {}
G.Pliego = F
local ARTE, C, quieta = M.ARTE, M.CAJA, M.quieta
local LIBRO = "Interface\\ItemTextFrame\\Book"
local PU, PA, PV = 476.5 / 512, 17 / 512, 495.5 / 512 -- lo que ocupa el papel del libro dentro de su imagen (Libro.lua)
local raiz, base, punta
local abierta = false
local WH, HH = Z.ANCHO - 2 * Z.COSTADO, Z.ALTO - Z.ARRIBA - 63

local function X(x) return x - C.px2 end -- de la hoja a la raíz
local function Y(y) return C.y0 - y end
local function poner(t, x0, y0, x1, y1)
	t:ClearAllPoints()
	t:SetPoint("TOPLEFT", raiz, "TOPLEFT", X(x0), Y(y0))
	t:SetSize(math.max(0.1, x1 - x0), math.max(0.1, y1 - y0))
end

-- ---- la punta doblada. Un solo número, cuánto mide, mueve a la vez el papel, el recorte de la esquina y las dos sombras
local CHICA, GRANDE = 38, 56
local esquina = 0
local LOMO = { 0, 2, 5, 9, 14, 20, 28, 38, 60 } -- junto al lomo la hoja del libro se oscurece de a poco
local function penumbra(d) return 1 - 0.56 * math.exp(-d / 13) - 0.2 * math.exp(-d / 46) end
-- La sombra del papel sobre la hoja es una sola, en pedazos que coinciden donde se juntan (sombra19.py): filo, desde la punta doblada hasta que es pareja;
-- entra, el tramo que sigue; sombras, todo lo demás; esquina y costado. pie: cómo empieza cuando no hay punta doblada
local sombras, entra, filo, lado, rincon, pie, otraSombra, otroPie = {}, {}, nil, {}, nil, nil, {}, nil
local pieVa = 1
local function donde(c) return c * 1.1 end -- dónde termina el filo
local function ponerPunta(c)
	esquina = c
	local x0, y1 = abierta and C.x0 or C.px2, C.y1
	local si = c > 0.5
	punta:SetShown(si)
	-- la sombra del papel sobre la hoja: sigue el borde y no asoma por la esquina que falta
	local x, hay = x0 + donde(c), math.min(1, c / CHICA)
	for k = 1, 2 do
		local alto = k == 1 and 5 or 13
		poner(sombras[k], x + 20, y1, C.x1, y1 + alto)
		poner(entra[k], x, y1, x + 20, y1 + alto)
		entra[k]:SetAlpha(hay)
	end
	poner(pie, x - 8, y1, x + 20, y1 + 13)
	pie:SetAlpha((1 - hay) * pieVa)
	if not si then return end
	punta:ClearAllPoints()
	punta:SetPoint("TOPLEFT", raiz, "TOPLEFT", X(x0), Y(y1 - c))
	punta:SetSize(c, c)
	punta.corte:SetSize(c + 7, c + 7) -- pasa apenas por debajo de la punta: si no, en el doblez asoma la orla
	punta.hueco:SetSize(c, c)
	filo:SetSize(donde(c), 13)
	filo:SetAlpha(hay)
	punta.papel:SetSize(c, c)
	punta.sombra:SetSize(c * 1.5, c * 1.5)
	-- lo que asoma por la esquina es la hoja del libro, en su lugar exacto y con su luz
	local W = WH / 2
	for k, t in ipairs(punta.hoja) do
		local a, b
		if abierta then a, b = k == 1 and 0 or 1e3, k == 1 and c or 1e3 else a, b = LOMO[k], LOMO[k + 1] end
		local hay = a < c
		t:SetShown(hay)
		if hay then
			b = math.min(b, c)
			t:ClearAllPoints()
			local mas = k == 1 and 1 or 0 -- que no asome el borde del papel
			t:SetPoint("TOPLEFT", a - mas, 0)
			t:SetSize(b - a + mas, c + 1)
			local d0, d1 = abierta and W - x0 - a or a, abierta and W - x0 - b or b -- a cuánto del lomo
			t:SetTexCoord(d0 / W * PU, d1 / W * PU, PA + (PV - PA) * (y1 - c) / HH, PA + (PV - PA) * y1 / HH)
			local la, lb = penumbra(d0), penumbra(d1)
			t:SetGradient("HORIZONTAL", CreateColor(la, la, la, 1), CreateColor(lb, lb, lb, 1))
		end
	end
end
local function crecer(meta, dura, curva)
	local desde = esquina
	A.Ir("punta del mapa", dura, function(t) ponerPunta(desde + (meta - desde) * t) end, curva or A.suave)
end
local function hacerPunta()
	punta = CreateFrame("Button", nil, raiz)
	F.punta = punta
	punta:SetFrameLevel(raiz:GetFrameLevel() + 21)
	punta.corte = punta:CreateMaskTexture()
	punta.corte:SetTexture(ARTE .. "PuntaCorte.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	punta.corte:SetPoint("BOTTOMLEFT", -3, -3)
	punta.hoja = {}
	for k = 1, #LOMO - 1 do
		local t = quieta(Z.imagen(punta, LIBRO, "BACKGROUND"))
		t:AddMaskTexture(punta.corte)
		punta.hoja[k] = t
	end
	punta.hueco = quieta(Z.imagen(punta, ARTE .. "PuntaHueco.tga", "BORDER"))
	punta.hueco:SetPoint("BOTTOMLEFT")
	filo = quieta(Z.imagen(punta, ARTE .. "PuntaFilo.tga", "BORDER")) -- encima de la hoja que asoma: si no, ella le pisa un renglón y queda una luz
	filo:SetPoint("TOPLEFT", punta, "BOTTOMLEFT")
	punta.sombra = quieta(Z.imagen(punta, ARTE .. "PuntaSombra.tga", "BORDER"))
	punta.sombra:SetPoint("BOTTOMLEFT")
	punta.papel = quieta(Z.imagen(punta, ARTE .. "Punta.tga", "ARTWORK"))
	punta.papel:SetPoint("BOTTOMLEFT")
	punta:SetScript("OnEnter", function(self)
		if M.doblando then return end
		crecer(GRANDE, 0.2)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(abierta and "Plegar el mapa" or "Desplegar el mapa")
		GameTooltip:Show()
	end)
	punta:SetScript("OnLeave", function()
		GameTooltip:Hide()
		if not M.doblando then crecer(CHICA, 0.2) end
	end)
	punta:SetScript("OnClick", function()
		GameTooltip:Hide()
		F.Tirar()
	end)
end

-- ---- el papel quieto: fondo, orla y dobleces
local quieto = {}
local function hacerPapel()
	base = CreateFrame("Frame", nil, raiz)
	base:SetFrameLevel(raiz:GetFrameLevel())
	base:EnableMouse(true) -- lo que queda debajo del papel no se toca
	base:EnableMouseWheel(true)
	base:SetScript("OnMouseWheel", function() end)
	local function pareja()
		local T = {}
		for k = 1, 2 do
			T[k] = quieta(base:CreateTexture(nil, "BACKGROUND", nil, -8))
			T[k]:SetTexture("Interface\\Buttons\\WHITE8X8")
			T[k]:SetGradient("VERTICAL", CreateColor(0.1, 0.05, 0.02, 0), CreateColor(0.1, 0.05, 0.02, k == 1 and 0.45 or 0.3))
		end
		return T
	end
	local function dibujo(n, ...)
		local t = quieta(Z.imagen(base, ARTE .. n, "BACKGROUND", ...))
		t:SetDrawLayer("BACKGROUND", -8)
		return t
	end
	sombras, entra, otraSombra = pareja(), pareja(), pareja() -- la otra: la de los paños mientras se abren; al apoyar quedan donde van las de siempre
	pie, otroPie = dibujo("PuntaPie.tga", 0, 0.875, 0, 0.8125), dibujo("PuntaPie.tga", 0, 0.875, 0, 0.8125)
	for _, t in ipairs({ otraSombra[1], otraSombra[2], otroPie }) do t:Hide() end
	-- el costado y la esquina de abajo no se mueven nunca
	lado[1], lado[2], rincon = dibujo("SombraLado.tga", 0, 1, 0, 0.5), dibujo("SombraLado.tga", 0, 1, 0.5, 0.9), dibujo("SombraEsquina.tga")
	poner(lado[1], C.x1, C.y0 + 2, C.x1 + 9, C.y0 + 42)
	poner(lado[2], C.x1, C.y0 + 42, C.x1 + 9, C.y1)
	poner(rincon, C.x1, C.y1, C.x1 + 13, C.y1 + 13)
	quieto.papel = base:CreateTexture(nil, "BACKGROUND", nil, -4)
	quieto.papel:SetTexture(ARTE .. "papel.blp")
	quieto.grano = base:CreateTexture(nil, "BACKGROUND", nil, -3)
	quieto.grano:SetTexture(ARTE .. "grano.tga")
	quieto.grano:SetBlendMode("MOD")
	quieto.borde = {}
	for k = 1, 4 do quieto.borde[k] = Z.color(base, "BACKGROUND", "7A5526", 0.9) end
	-- la orla y los dobleces, encima del dibujo
	local o = CreateFrame("Frame", nil, raiz)
	o:SetFrameLevel(raiz:GetFrameLevel() + 18)
	o:EnableMouse(false)
	quieto.orla = {}
	for k = 1, 4 do
		local t = quieta(o:CreateTexture(nil, "ARTWORK"))
		t:SetTexture(ARTE .. (k < 3 and "Orla.tga" or "OrlaV.tga"), "REPEAT", "REPEAT")
		quieto.orla[k] = t
	end
	quieto.pliegue = {}
	for k = 1, 2 do -- los dos dobleces del papel abierto
		local t = quieta(o:CreateTexture(nil, "OVERLAY"))
		t:SetTexture(ARTE .. "Pliegue.tga")
		quieto.pliegue[k] = t
	end
	-- plegada, junto al lomo: la hoja que se hunde y la sombra del canto sobre el dibujo
	quieto.lomo = o:CreateTexture(nil, "OVERLAY", nil, 1)
	quieto.lomo:SetTexture("Interface\\Buttons\\WHITE8X8")
	quieto.lomo:SetGradient("HORIZONTAL", CreateColor(0.23, 0.11, 0.02, 0.4), CreateColor(0.23, 0.11, 0.02, 0))
	quieto.sombra = o:CreateTexture(nil, "OVERLAY", nil, 2)
	quieto.sombra:SetTexture("Interface\\Buttons\\WHITE8X8")
	quieto.sombra:SetGradient("HORIZONTAL", CreateColor(0.1, 0.05, 0.02, 0.45), CreateColor(0.1, 0.05, 0.02, 0))
end
local ORLA = 5
-- cada lado lleva tramos enteros y medio, así las cuatro esquinas cierran en oscuro
local function tramo(largo) return largo / (math.floor(largo / 44) + 0.5) end
local TRAMO_X, TRAMO_Y = tramo(M.ABIERTA[3] - M.ABIERTA[1] + 2 * ORLA), tramo(M.ABIERTA[4] - M.ABIERTA[2])
-- los cuatro lados de la orla, en la hoja: x0, y0, x1, y1 y si va de costado
local function lados()
	local v = M.ABIERTA
	return { { v[1] - ORLA, v[2] - ORLA, v[3] + ORLA, v[2] }, { v[1] - ORLA, v[4], v[3] + ORLA, v[4] + ORLA }, { v[1] - ORLA, v[2], v[1], v[4], true }, { v[3], v[2], v[3] + ORLA, v[4], true } }
end
-- qué parte del dibujo repetido le toca a ese pedazo de orla
local function corte(q, x0, y0, x1, y1)
	if q[5] then return 0, 1, (y0 - q[2]) / TRAMO_Y + 0.5, (y1 - q[2]) / TRAMO_Y + 0.5 end
	return (x0 - q[1]) / TRAMO_X, (x1 - q[1]) / TRAMO_X, 0, 1
end
-- el canto: el borde de los paños doblados, que asoma junto al lomo con su pedazo de orla. Es el borde derecho del papel, dado vuelta
local canto, piezasCanto = nil, {}
local LISA = "Interface\\Buttons\\WHITE8X8"
local function hacerCanto()
	canto = CreateFrame("Frame", nil, raiz)
	canto:SetFrameLevel(raiz:GetFrameLevel() + 19)
	canto:SetAllPoints()
	canto:EnableMouse(false)
	local v, x0, x1 = M.ABIERTA, C.px2, C.px2 + C.canto
	local function suma(archivo, a, b, c, d, u0, u1, v0, v1, sub, color, mezcla)
		local t = quieta(canto:CreateTexture(nil, "ARTWORK", nil, sub))
		local sigue = (u1 > 1 or v1 > 1) and "REPEAT" or "CLAMP"
		t:SetTexture(archivo, sigue, sigue)
		t:SetTexCoord(u0, u1, v0, v1)
		t:SetBlendMode(mezcla or "BLEND")
		t:SetAlpha(color and color[4] or 1)
		poner(t, a, b, c, d)
		piezasCanto[#piezasCanto + 1] = { t = t, x0 = a, y0 = b, x1 = c, y1 = d, color = color or { 1, 1, 1 }, claro = mezcla == "MOD" }
		return t
	end
	local w = C.canto / (C.x1 - C.x0)
	suma(ARTE .. "papel.blp", x0, C.y0, x1, C.y1, 1, 1 - w, 0, 1, 0)
	local a = x0 + C.x1 - v[3] - ORLA -- a la misma distancia del borde que del otro lado
	suma(ARTE .. "OrlaV.tga", a, v[2], a + ORLA, v[4], 1, 0, 0.5, (v[4] - v[2]) / TRAMO_Y + 0.5, 1)
	suma(ARTE .. "Orla.tga", a, v[2] - ORLA, x1, v[2], 0, (x1 - a) / TRAMO_X, 0, 1, 1)
	suma(ARTE .. "Orla.tga", a, v[4], x1, v[4] + ORLA, 0, (x1 - a) / TRAMO_X, 0, 1, 1)
	suma(ARTE .. "grano.tga", x0, C.y0, x1, C.y1, 1, 1 - w, 0, 1, 2, nil, "MOD")
	local cuero = { 122 / 255, 85 / 255, 38 / 255, 0.9 }
	suma(LISA, x0, C.y0, x1, C.y0 + 1, 0, 1, 0, 1, 3, cuero)
	suma(LISA, x0, C.y1 - 1, x1, C.y1, 0, 1, 0, 1, 3, cuero)
	suma(LISA, x1 - 1, C.y0, x1, C.y1, 0, 1, 0, 1, 3, cuero)
	-- donde dobla, contra el lomo, las hojas se hunden
	suma(LISA, x0 - 1, C.y0, x0 + 8, C.y1, 0, 1, 0, 1, 4):SetGradient("HORIZONTAL", CreateColor(0.35, 0.21, 0.06, 0.63), CreateColor(0.35, 0.21, 0.06, 0))
	piezasCanto[#piezasCanto].propia = true -- con su color puesto
end
local DE_CANTO = math.pi / 2 - 0.002
local ponerCanto
-- el borde izquierdo del papel plegado: quieto, dos píxeles más adentro, que los cubre el canto y nada asoma contra el lomo; en movimiento, justo donde empiezan los paños
local function arrimar(xp)
	local y1, b = C.y1, quieto.borde
	poner(quieto.papel, xp, C.y0, C.x1, y1)
	poner(quieto.grano, xp, C.y0, C.x1, y1)
	quieto.grano:SetTexCoord((xp - C.x0) / (C.x1 - C.x0), 1, 0, (y1 - C.y0) / (C.y1 - C.y0))
	poner(b[1], xp, C.y0, C.x1, C.y0 + 1)
	poner(b[2], xp, y1 - 1, C.x1, y1)
	poner(b[3], xp, C.y0, xp + 1, y1)
end
local function ponerPapel()
	local x0, y1 = abierta and C.x0 or C.px2, C.y1
	poner(base, x0, C.y0, C.x1, y1)
	arrimar(abierta and x0 or x0 + 2)
	local b = quieto.borde
	b[2]:SetAlpha(1)
	b[3]:SetAlpha(1)
	poner(b[4], C.x1 - 1, C.y0, C.x1, y1)
	for k, q in ipairs(lados()) do
		local a, c, d, e = math.max(q[1], x0), q[2], q[3], math.min(q[4], y1)
		local si = d - a > 0.5 and e - c > 0.5
		quieto.orla[k]:SetShown(si)
		if si then
			poner(quieto.orla[k], a, c, d, e)
			quieto.orla[k]:SetTexCoord(corte(q, a, c, d, e))
		end
	end
	local p = quieto.pliegue
	poner(p[1], C.px1 - 9, C.y0, C.px1 + 9, C.y1)
	poner(p[2], C.px2 - 9, C.y0, C.px2 + 9, C.y1)
	for _, t in ipairs(p) do
		t:SetShown(abierta)
		t:SetAlpha(1)
	end
	poner(quieto.lomo, C.px2, C.y0, C.px2 + 45, C.y1)
	quieto.lomo:SetShown(not abierta)
	quieto.lomo:SetAlpha(1)
	ponerCanto(abierta and math.pi or 0)
end

-- ---- el movimiento. Cada paño son tiras finas, y a cada una se le corren las cuatro puntas para que se vea inclinada
local CX, CY, LEJOS = C.x0 + (C.x1 - C.x0) * 0.55, C.y0 + (C.y1 - C.y0) * 0.42, 1124 -- desde dónde se mira
local LUZ = { canto = 0.42, medio = 0.16, punta = 0.42 }
local PISO = { medio = 19, punta = 20 }
local grupos, tiras = {}, {}
-- dónde cae en la hoja un punto del papel (en radianes): ac, cuánto se levantó el canto; ap, cuánto falta abrir de los paños
local function punto(grupo, x, y, ac, ap)
	local z
	-- al nacer, cada paño se mira justo de canto: así arranca de un hilo y no de golpe
	local cx, cy = C.px2 + (CX - C.px2) * math.cos(ap), CY
	if grupo == "canto" then -- gira sobre el lomo hasta quedar de filo
		cx = C.px2 + (CX - C.px2) * math.cos(ac)
		local r = x - C.px2
		x, z = C.px2 + r * math.cos(ac), r * math.sin(ac)
	elseif grupo == "medio" then
		local r = C.px2 - x
		x, z = C.px2 - r * math.cos(ap), r * math.sin(ap)
	else
		local r, w = C.px1 - x, C.px2 - C.px1
		x, z = C.px2 - (w + r) * math.cos(ap), (w - r) * math.sin(ap)
	end
	local k = LEJOS / (LEJOS - z)
	return cx + (x - cx) * k, cy + (y - cy) * k
end
-- todo lo dibujado en el mapa, tal como está: { archivo, x0, y0, x1, y1 (en la hoja), u0, u1, v0, v1, color, alfa, capa, sub, mezcla, mascara }
local CX0, CY0 = (M.PLEGADA[1] + M.PLEGADA[3]) / 2, (M.PLEGADA[2] + M.PLEGADA[4]) / 2
local function aHoja(x, y) return CX0 + (x - M.v.x) * M.v.s, CY0 + (y - M.v.y) * M.v.s end
local NIVELES = { "lejos", "medio_kali", "medio_este", "kali", "este", "lapiz_kali", "lapiz_este", "fino_lapiz_kali", "fino_lapiz_este" }
local BLANCO = { 1, 1, 1 }
local function dibujos()
	local T, v = {}, M.ABIERTA
	local function suma(q)
		-- recortado a la ventana
		local x0, y0, x1, y1 = math.max(q[2], v[1]), math.max(q[3], v[2]), math.min(q[4], v[3]), math.min(q[5], v[4])
		if x1 - x0 < 0.05 or y1 - y0 < 0.05 then return end
		local ku, kv = (q[7] - q[6]) / (q[4] - q[2]), (q[9] - q[8]) / (q[5] - q[3])
		T[#T + 1] = { q[1], x0, y0, x1, y1, q[6] + (x0 - q[2]) * ku, q[6] + (x1 - q[2]) * ku, q[8] + (y0 - q[3]) * kv, q[8] + (y1 - q[3]) * kv, q[10], q[11], q[12], q[13], nil, q[15] }
	end
	T[1] = { ARTE .. "papel.blp", v[1], v[2], v[3], v[4], 0, 1, 0, 1, BLANCO, 1, "BACKGROUND", 1 }
	for k, n in ipairs(NIVELES) do
		local f = M.niveles[n]
		if f:IsShown() then for _, t in ipairs(f.piezas) do if t:IsShown() then
			local d = t.d
			local x0, y0 = aHoja(d[2], d[3])
			local x1, y1 = aHoja(d[2] + d[4], d[3] + d[5])
			suma({ ARTE .. d[1] .. ".blp", x0, y0, x1, y1, 0, d[6], 0, d[7], BLANCO, f:GetAlpha(), "BORDER", k - 4 })
		end end end
	end
	local f = M.niveles.tinta
	local function partes(q, L, sub) for _, p in ipairs(L) do if p.t:IsShown() then
		local x0, y0 = aHoja(p.x0, p.y0)
		local x1, y1 = aHoja(p.x1, p.y1)
		local d, mx, my = p.d, aHoja(p.x, p.y)
		suma({ ARTE .. d[1] .. ".blp", x0, y0, x1, y1, (p.x0 - d[2]) / d[4] * d[6], (p.x1 - d[2]) / d[4] * d[6], (p.y0 - d[3]) / d[5] * d[7], (p.y1 - d[3]) / d[5] * d[7], BLANCO, f:GetAlpha() * (sub > 0 and p.t:GetAlpha() or 1), "ARTWORK", sub, nil, { p.mascara, mx, my, p.w * M.v.s, p.h * M.v.s } })
	end end end
	if f:IsShown() then for _, H in pairs(M.partes) do for _, q in pairs(H) do
		partes(q, q.piezas, 0)
		if q.finas then partes(q, q.finas, 1) end
	end end end
	for k = 1, M.aguada.n do
		local q = M.manchas[k].q
		local x0, y0 = aHoja(q.x - q.ancho / 2, q.y - q.alto / 2)
		local x1, y1 = aHoja(q.x + q.ancho / 2, q.y + q.alto / 2)
		suma({ Z.ARTE .. "Mancha.tga", x0, y0, x1, y1, 0, 1, 0, 1, { 0.80, 0.33, 0.06 }, q.a, "ARTWORK", 3 })
	end
	for _, q in ipairs(lados()) do
		local a, b, c, d = corte(q, q[1], q[2], q[3], q[4])
		T[#T + 1] = { ARTE .. (q[5] and "OrlaV.tga" or "Orla.tga"), q[1], q[2], q[3], q[4], a, b, c, d, BLANCO, 1, "OVERLAY", 1, nil, nil, true }
	end
	-- el borde del papel, que viaja con cada paño
	for _, q in ipairs({ { C.x0, C.y0, C.x1, C.y0 + 1 }, { C.x0, C.y1 - 1, C.x1, C.y1 }, { C.x0, C.y0, C.x0 + 1, C.y1 }, { C.x1 - 1, C.y0, C.x1, C.y1 } }) do
		T[#T + 1] = { "Interface\\Buttons\\WHITE8X8", q[1], q[2], q[3], q[4], 0, 1, 0, 1, { 122 / 255, 85 / 255, 38 / 255 }, 0.9, "OVERLAY", 6 }
	end
	return T
end
local function sacarTira(g, con) -- una tira guardada, o una nueva. con: lleva la forma de una parte pisada
	local P = g[con and "conForma" or "lisas"]
	P.n = P.n + 1
	local t = P[P.n]
	if not t then
		t = quieta(g:CreateTexture(nil, "ARTWORK"))
		if con then
			t.forma = g:CreateMaskTexture()
			t:AddMaskTexture(t.forma)
		end
		P[P.n] = t
	end
	return t
end
local function tira(grupo, T, a, b, c, d) -- el pedazo de papel de a, b a c, d, con todo lo que tenga encima
	local g = grupos[grupo]
	local function pieza(q, x0, y0, x1, y1, u0, u1, v0, v1)
		local m = q[15]
		local t = sacarTira(g, m ~= nil)
		t:SetTexture(q[1], q[16] and "REPEAT" or "CLAMP", q[16] and "REPEAT" or "CLAMP", "TRILINEAR")
		t:SetTexCoord(u0, u1, v0, v1)
		t:SetDrawLayer(q[12], q[13])
		t:SetBlendMode(q[14] or "BLEND")
		t:SetAlpha(q[11])
		poner(t, x0, y0, x1, y1)
		if m then t.forma:SetTexture(m[1], "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE") end
		tiras[#tiras + 1] = { t = t, grupo = grupo, x0 = x0, y0 = y0, x1 = x1, y1 = y1, color = q[10], m = m, claro = q[14] == "MOD" }
	end
	local function entera(archivo, mezcla, capa, sub)
		local w, h = C.x1 - C.x0, C.y1 - C.y0
		pieza({ archivo, [10] = BLANCO, [11] = 1, [12] = capa, [13] = sub, [14] = mezcla }, a, b, c, d, (a - C.x0) / w, (c - C.x0) / w, (b - C.y0) / h, (d - C.y0) / h)
	end
	entera(ARTE .. "papel.blp", nil, "BACKGROUND", 0)
	for _, q in ipairs(T) do
		local x0, y0, x1, y1 = math.max(a, q[2]), math.max(b, q[3]), math.min(c, q[4]), math.min(d, q[5])
		if x1 - x0 > 0.05 and y1 - y0 > 0.05 then
			local ku, kv = (q[7] - q[6]) / (q[4] - q[2]), (q[9] - q[8]) / (q[5] - q[3])
			pieza(q, x0, y0, x1, y1, q[6] + (x0 - q[2]) * ku, q[6] + (x1 - q[2]) * ku, q[8] + (y0 - q[3]) * kv, q[8] + (y1 - q[3]) * kv)
		end
	end
	entera(ARTE .. "grano.tga", "MOD", "OVERLAY", 5)
end
local function armar()
	wipe(tiras)
	for n, g in pairs(grupos) do
		g.lisas.n, g.conForma.n = 0, 0
		g:Show()
	end
	local T = dibujos()
	for i = 0, 7 do
		local w1, w2 = (C.px1 - C.x0) / 8, (C.px2 - C.px1) / 8
		tira("punta", T, C.x0 + w1 * i, C.y0, C.x0 + w1 * (i + 1), C.y1)
		tira("medio", T, C.px1 + w2 * i, C.y0, C.px1 + w2 * (i + 1), C.y1)
	end
	for _, g in pairs(grupos) do for _, P in ipairs({ g.lisas, g.conForma }) do for k = P.n + 1, #P do P[k]:Hide() end end end
end
local function guardar()
	for _, g in pairs(grupos) do g:Hide() end
	for _, t in ipairs(F.bajo) do t:Hide() end
	for _, t in ipairs(otraSombra) do t:Hide() end
	otroPie:Hide()
	pieVa = 1
end
-- las sombras del papel sobre la hoja van con cada borde que se mueve, hasta quedar donde van las de siempre
local function sombrear(ap)
	local xl = punto("punta", C.x0, C.y1, 0, ap)
	local abre = math.min(1, math.max(0, math.cos(ap))) ^ 3
	for _, t in ipairs(entra) do t:SetAlpha(math.max(abre, math.min(1, esquina / CHICA))) end -- la de siempre no se mueve: su comienzo se completa a medida que llega la de los paños
	pieVa = 1 - abre
	pie:SetAlpha((1 - math.min(1, esquina / CHICA)) * pieVa)
	for k, t in ipairs(otraSombra) do
		t:SetShown(abre > 0.01)
		t:SetAlpha(abre)
		poner(t, xl + 20, C.y1, C.px2, C.y1 + (k == 1 and 5 or 13))
	end
	otroPie:SetShown(abre > 0.01)
	otroPie:SetAlpha(abre)
	poner(otroPie, xl - 8, C.y1, xl + 20, C.y1 + 13)
end
-- las cuatro puntas de una tira, en el orden del juego: arriba izquierda, abajo izquierda, arriba derecha, abajo derecha
local function inclinar(q, grupo, ac, ap)
	local ax, ay = punto(grupo, q.x0, q.y0, ac, ap)
	local bx, by = punto(grupo, q.x0, q.y1, ac, ap)
	local cx, cy = punto(grupo, q.x1, q.y0, ac, ap)
	local dx, dy = punto(grupo, q.x1, q.y1, ac, ap)
	q.t:SetVertexOffset(1, ax - q.x0, q.y0 - ay)
	q.t:SetVertexOffset(2, bx - q.x0, q.y1 - by)
	q.t:SetVertexOffset(3, cx - q.x1, q.y0 - cy)
	q.t:SetVertexOffset(4, dx - q.x1, q.y1 - dy)
	local luz = q.claro and 1 or 1 - LUZ[grupo] * math.abs(math.sin(grupo == "canto" and ac or ap))
	if not q.propia then q.t:SetVertexColor(q.color[1] * luz, q.color[2] * luz, q.color[3] * luz) end
	return ax, ay, bx, by, cx, cy, dx, dy
end
-- a: cuánto se levantó el canto; 0, apoyado. Su sombra sobre el dibujo se alarga y se va
function ponerCanto(a)
	local si = a < DE_CANTO
	canto:SetShown(si)
	quieto.sombra:SetShown(si)
	if not si then return end
	for _, q in ipairs(piezasCanto) do inclinar(q, "canto", a, 0) end
	local x = punto("canto", C.px2 + C.canto, C.y0, a, 0)
	poner(quieto.sombra, x, C.y0 + 1, x + 6 + 22 * math.sin(a), C.y1)
	quieto.sombra:SetAlpha(math.cos(a))
end
-- t: 0 plegada, 1 abierta
local function cuadro(t)
	local function falta(k) -- se apoya: se pasa apenas y vuelve
		local e = A.suave(k)
		if k > 0.82 then e = e + math.sin((k - 0.82) / 0.18 * math.pi) * 0.012 end
		return (1 - e) * math.pi / 2
	end
	local ac, ap = A.suave(math.min(1, t / 0.26)) * math.pi, falta(math.min(1, math.max(0, (t - 0.14) / 0.86)))
	for _, g in pairs(grupos) do g:SetShown(ap < DE_CANTO) end
	if not abierta then arrimar(ap < DE_CANTO and C.px2 or C.px2 + 2) end
	ponerCanto(ac)
	quieto.lomo:SetShown(t < 0.3)
	quieto.lomo:SetAlpha(math.max(0, 1 - t / 0.3))
	quieto.borde[3]:SetAlpha(math.max(0, math.sin(ap)))
	sombrear(ap)
	-- lo escrito en el libro se ve solo hasta donde llega el papel: lo va tapando al abrirse y lo descubre al plegarse
	if F.alBorde then
		local x = C.px2
		if ap < DE_CANTO then for _, q in ipairs({ { "punta", C.x0 }, { "medio", C.px1 } }) do for _, y in ipairs({ C.y0, C.y1 }) do x = math.min(x, (punto(q[1], q[2], y, 0, ap))) end end end
		F.alBorde(x)
	end
	for _, q in ipairs(tiras) do
		if ap < DE_CANTO then
			local ax, ay, bx, by, cx, cy, dx, dy = inclinar(q, q.grupo, 0, ap)
			if q.m then -- la forma acompaña a la tira: mismo corrimiento y mismo achique
				local m, x0, x1 = q.m, (ax + bx) / 2, (cx + dx) / 2
				local y0, y1 = (ay + cy) / 2, (by + dy) / 2
				local ex, ey = (x1 - x0) / (q.x1 - q.x0), (y1 - y0) / (q.y1 - q.y0)
				if F.formaQuieta then x0, y0, ex, ey = q.x0, q.y0, 1, 1 end
				local f = q.t.forma
				f:ClearAllPoints()
				f:SetPoint("TOPLEFT", raiz, "TOPLEFT", X(x0 + (m[2] - q.x0) * ex), Y(y0 + (m[3] - q.y0) * ey))
				f:SetSize(math.max(0.1, m[4] * ex), math.max(0.1, m[5] * ey))
			end
			q.t:Show()
		end
	end
	-- la sombra que los paños en el aire hacen sobre el libro
	local s = F.bajo[1]
	s:SetShown(ap < DE_CANTO)
	if ap < DE_CANTO then
		poner(s, C.px2 - (C.px2 - C.x0) * (0.2 + 0.8 * math.cos(ap)) - 16 * math.sin(ap), C.y0, C.px2, C.y1 + 8)
		s:SetAlpha(0.6 * math.min(1, 5 * (1 - math.sin(ap))) * M.paso(math.sin(ap), 0, 0.45))
	end
end
F.Cuadro = cuadro

-- Tirar de la punta: abre o pliega. fin: qué hacer al terminar. ya: sin movimiento
local ABRE, CIERRA = 1.1, 0.52 -- plegar, apenas más rápido que en la 0.18 (pedido del 1/1/2027)
function F.Abierta() return abierta end
local function terminar(si, fin)
	abierta = si
	guardar()
	ponerPapel()
	M.Ventana(si)
	M.doblando = nil
	M.Afuera(si and 0 or 1)
	if F.alCambiar then F.alCambiar(si) end
	M.Dibujar()
	ponerPunta(0)
	crecer(punta:IsMouseOver() and GRANDE or CHICA, 0.22, A.frena)
	-- lo escrito y las marcas aparecen cuando el papel ya se apoyó
	if si then A.Ir("lo escrito del mapa", A.MEDIO, function(t)
		M.Afuera(t)
		for k = 1, 2 do quieto.pliegue[k]:SetAlpha(t) end
		if F.escrito then F.escrito(t) end
		M.Dibujar()
	end) end
	M.Acomodar()
	if fin then fin() end
end
function F.Poner(si, fin, ya)
	if M.doblando or si == abierta then if fin and si == abierta and not M.doblando then fin() end return end
	if ya or not A.Prendido() or not raiz:IsVisible() then return terminar(si, fin) end
	A.Cortar("lo escrito del mapa")
	M.Parar()
	M.doblando, F.va = true, { si, fin }
	A.Cortar("punta del mapa")
	local era = esquina
	local function doblar()
		Z.sonar("hoja")
		if F.alDoblar then F.alDoblar() end
		armar()
		if si then
			M.Afuera(0) -- lo escrito debajo del canto aparece al final, con lo demás
			M.Ventana(nil, true)
			M.Dibujar()
		else -- el papel quieto queda debajo de las tiras, ya chico
			abierta = false
			ponerPapel()
			ponerPunta(0)
			cuadro(1)
			M.Ventana(nil, true)
			M.Dibujar()
			if F.alPlegar then F.alPlegar() end
		end
		A.Ir("lámina", si and ABRE or CIERRA, function(t)
			if si then ponerPunta(era * math.max(0, 1 - t / 0.06)) end
			cuadro(si and t or 1 - t)
		end, function(t) return t end, 0, function() terminar(si, fin) end)
	end
	if si then return doblar() end
	-- al plegar, primero se va lo escrito y se alisa la punta; recién ahí se mueve el papel
	A.Ir("lámina", 0.1, function(t)
		M.Afuera(1 - t)
		for k = 1, 2 do quieto.pliegue[k]:SetAlpha(1 - t) end
		if F.escrito then F.escrito(1 - t) end
		ponerPunta(era * (1 - t))
		M.Dibujar()
	end, function(t) return t end, 0, doblar)
end
function F.Tirar()
	if M.doblando then return end
	G.PJ.lamina = not abierta or nil
	F.Poner(not abierta)
end
function F.Ya() -- termina ya lo que se estaba moviendo
	local q = F.va
	if not (M.doblando and q) then return end
	A.Cortar("lámina")
	terminar(q[1], q[2])
end
-- para la autoprueba: la lámina quieta a medio abrir; sin número, la guarda
function F.Congelar(t)
	if abierta or not t then
		guardar()
		if not abierta then
			M.Afuera(1)
			M.Ventana(false)
			ponerPapel()
			ponerPunta(esquina)
			if F.alBorde then F.alBorde() end
			M.Dibujar()
		end
		M.doblando = nil
		return
	end
	if not M.doblando then
		M.Parar()
		if F.alDoblar then F.alDoblar() end
		armar()
		M.doblando = true
		M.Afuera(0)
		M.Ventana(nil, true)
		M.Dibujar()
	end
	cuadro(t)
end
function F.Hacer(padre)
	raiz = padre
	hacerPapel()
	hacerCanto()
	hacerPunta()
	F.bajo = {}
	local t = base:CreateTexture(nil, "BACKGROUND", nil, -6)
	t:SetTexture(ARTE .. "SombraPano.tga")
	t:Hide()
	F.bajo[1] = t
	for n, k in pairs(PISO) do
		local g = CreateFrame("Frame", nil, raiz)
		g:SetFrameLevel(raiz:GetFrameLevel() + k)
		g:EnableMouse(false)
		g:SetAllPoints()
		g.lisas, g.conForma = { n = 0 }, { n = 0 }
		g:Hide()
		grupos[n] = g
	end
	ponerPapel()
	ponerPunta(CHICA)
end
