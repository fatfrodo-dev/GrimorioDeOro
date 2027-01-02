-- Las seis ciudades por dentro del mapa: cuando te acercás a una, su plano se pinta desde la puerta, primero la tinta y después el color.
-- El camino va por las calles: rodea las casas, las murallas y todo lo dibujado. Los dibujos y por dónde se camina están en Ciudades_datos.lua.
local _, G = ...
local D = G.CiudadesDatos
local X = { D = D }
G.Ciudades = X
local A = G.Animar
local ABRE, ANCHO = 3.7, 430 -- se abre desde este tamaño, y cuando su plano ya mide esto: con menos, los nombres de sus barrios se pisarían
local ENTRA, SALE, CAMINA = 1.25, 0.5, 1.5 -- segundos

X.ABRE = ABRE
for id, c in pairs(D) do
	c.id, c.p, c.q = id, 0, 0
	local u, m = c.u, c.m
	c.x0, c.y0, c.x1, c.y1 = u[1] + u[3] * m[1] / 100, u[2] + u[4] * m[2] / 100, u[1] + u[3] * m[3] / 100, u[2] + u[4] * m[4] / 100 -- lo pintado, en u
	c.abre = math.max(ABRE, ANCHO / (c.x1 - c.x0))
	c.cx, c.cy = (c.x0 + c.x1) / 2, (c.y0 + c.y1) / 2
	c.ex, c.ey = u[1] + u[3] * c.e[1] / 100, u[2] + u[4] * c.e[2] / 100
end
function X.AU(c, x, y) return c.u[1] + c.u[3] * x / 100, c.u[2] + c.u[4] * y / 100 end
function X.DeU(c, ux, uy) return (ux - c.u[1]) / c.u[3] * 100, (uy - c.u[2]) / c.u[4] * 100 end
-- la ciudad que está a menos de mx, my de ese punto del dibujo; si hay varias, la más cercana
function X.Cerca(ux, uy, mx, my)
	local cual, menos
	for _, c in pairs(D) do
		if ux > c.x0 - mx and ux < c.x1 + mx and uy > c.y0 - my and uy < c.y1 + my then
			local d = (ux - c.cx) ^ 2 + (uy - c.cy) ^ 2
			if not menos or d < menos then cual, menos = c, d end
		end
	end
	return cual
end
function X.Tope(c, ancho) return math.min(1.75 * ancho / c.u[3], 26) end
-- desde qué tamaño tapa toda la ventana: de ahí para arriba, del país no se ve nada
function X.Llena(c, ancho, alto) return math.min(X.Tope(c, ancho), math.max(ancho / (c.x1 - c.x0), alto / (c.y1 - c.y0))) end
-- para verla entera, con lo que buscás y la puerta adentro
function X.Encuadre(c, x, y, W, H)
	local s = math.min(W / (c.x1 - c.x0), H / (c.y1 - c.y0)) * 1.42
	local ux, uy = X.AU(c, x, y)
	return ux * 0.55 + c.ex * 0.45, uy * 0.55 + c.ey * 0.45, s
end
function X.Abierta(c) return c.p > 0 end
function X.Toda() for _, c in pairs(D) do if c.p > 0.4 then return c end end end -- la que se está mirando por dentro

-- ---- el dibujo
local piso -- el marco donde van, con las medidas del mapa
local ARTE
local function losa(f, c, d, capa)
	local t = f:CreateTexture(nil, "ARTWORK", nil, capa)
	t:SetSnapToPixelGrid(false)
	t:SetTexelSnappingBias(0)
	t:SetTexture(ARTE .. d[1] .. ".blp", "CLAMP", "CLAMP", "TRILINEAR")
	t:SetTexCoord(d[6], d[7], d[8], d[9])
	local x, y = X.AU(c, d[2], d[3])
	t:SetPoint("TOPLEFT", x, -y)
	t:SetSize(c.u[3] * d[4] / 100, c.u[4] * d[5] / 100)
	return t
end
-- tres manchas: la de la puerta termina cubriendo todo; las otras dos salpican más adentro y se adelantan
local MANCHAS = { { 0, 0, 1, 1 }, { 0.42, 0.25, 0.5, 2 }, { 0.78, 0.42, 0.46, 1 } } -- qué tan lejos de la puerta, cuándo empieza, hasta dónde llega, cuál dibujo
local function hacer(c)
	c.f = CreateFrame("Frame", nil, piso)
	c.f:SetAllPoints()
	c.tinta, c.color = CreateFrame("Frame", nil, c.f), CreateFrame("Frame", nil, c.f)
	c.tinta:SetAllPoints()
	c.color:SetAllPoints()
	c.tinta:SetFrameLevel(piso:GetFrameLevel())
	c.color:SetFrameLevel(piso:GetFrameLevel())
	c.entera, c.manchas = {}, {}
	for _, d in ipairs(c.losas) do c.entera[#c.entera + 1] = losa(c.f, c, d, 0) end
	local lejos = math.max(c.ex - c.x0, c.x1 - c.ex) ^ 2 + math.max(c.ey - c.y0, c.y1 - c.ey) ^ 2
	c.r = math.sqrt(lejos)
	for k, q in ipairs(MANCHAS) do
		for j, f in ipairs({ c.tinta, c.color }) do
			local g = f:CreateMaskTexture()
			g:SetTexture(ARTE .. "Derrame" .. q[4] .. ".tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
			g:SetPoint("CENTER", f, "TOPLEFT", c.ex + (c.cx - c.ex) * 2 * q[1] * 0.8, -(c.ey + (c.cy - c.ey) * 2 * q[1] * 0.8 + (k == 2 and c.r * 0.2 or 0)))
			g:SetSize(0.5, 0.5)
			local n = { g = g, q = q, fase = j, t = {} }
			for _, d in ipairs(c.losas) do
				local t = losa(f, c, d, (j - 1) * 3 + k)
				if j == 1 then
					t:SetDesaturated(true)
					t:SetVertexColor(0.957, 0.824, 0.643)
				end
				t:AddMaskTexture(g)
				n.t[#n.t + 1] = t
			end
			c.manchas[#c.manchas + 1] = n
		end
	end
end
local function lim(t) return t < 0 and 0 or t > 1 and 1 or t end
local function pintar(c)
	if c.p > 0 and not c.f then hacer(c) end
	if not c.f then return end
	c.f:SetShown(c.p > 0)
	if c.p <= 0 then return end
	local toda = c.p >= 1
	for _, t in ipairs(c.entera) do t:SetShown(toda) end
	c.tinta:SetShown(not toda)
	c.color:SetShown(not toda)
	if toda then return end
	for _, n in ipairs(c.manchas) do
		local k = n.fase == 1 and c.p / 0.72 or (c.p - 0.28) / 0.72
		local t = A.suave(lim((k - n.q[2]) / (1 - n.q[2])))
		local r = math.max(0.5, c.r * 2 / 0.56 * n.q[3] * t)
		n.g:SetSize(r, r)
		for _, q in ipairs(n.t) do q:SetShown(t > 0) end
	end
	c.tinta:SetAlpha(1 - A.suave(lim((c.p - 0.72) / 0.28))) -- la tinta se apaga mientras entra el color
end
function X.Hacer(marco, arte) piso, ARTE = marco, arte end

-- ---- por dónde se camina
local LETRA = { a = 10, b = 12, c = 13, d = 14, e = 15, f = 18, g = 22, h = 25, z = 300 }
local NADA = 300
local function leer(c) -- una sola vez, la primera que hace falta
	local K, n = {}, 0
	for l, veces in c.camina:gmatch("(%a)(%d*)") do
		local v = LETRA[l]
		for _ = 1, veces == "" and 1 or tonumber(veces) do n = n + 1 K[n] = v end
	end
	c.K, c.camina = K, nil
end
local function cuadro(c, x, y)
	local a = math.min(c.ancho - 1, math.max(0, math.floor((x - c.m[1]) * 2)))
	local b = math.min(c.alto - 1, math.max(0, math.floor((y - c.m[2]) * 2)))
	return b * c.ancho + a + 1
end
-- De un lugar hacia afuera, lo más corto a cada cuadro. Va de a poco, entre cuadro y cuadro de la pantalla: nunca frena el juego
local campos, turno = {}, {}
local reloj = debugprofilestop or function() return 0 end
local hasta = 0
local function respiro() if reloj() > hasta then coroutine.yield() end end
local function buscar(F)
	local c = F.c
	if not c.K then leer(c) respiro() end
	local K, W, N = c.K, c.ancho, c.ancho * c.alto
	local d, de, listo = {}, F.de, F.listo
	local B = { [0] = { F.fin } }
	d[F.fin] = 0
	local queda, v, cuenta = 1, 0, 0
	while queda > 0 do
		local L = B[v]
		if L then
			local k = 1
			while L[k] do
				local i = L[k]
				k, queda = k + 1, queda - 1
				if not listo[i] and d[i] == v then
					listo[i] = true
					local col = (i - 1) % W
					for dy = -W, W, W do
						for dx = -1, 1 do
							local j = i + dy + dx
							if (dx ~= 0 or dy ~= 0) and j > 0 and j <= N and not listo[j] and not (dx < 0 and col == 0) and not (dx > 0 and col == W - 1) then
								local n = v + math.floor(K[j] * ((dx ~= 0 and dy ~= 0) and 1.414 or 1))
								if not d[j] or n < d[j] then
									d[j], de[j] = n, i
									local M = B[n]
									if not M then M = {} B[n] = M end
									M[#M + 1] = j
									queda = queda + 1
								end
							end
						end
					end
					cuenta = cuenta + 1
					if cuenta % 60 == 0 then respiro() end
				end
			end
			B[v] = nil
		end
		v = v + 1
		if F.quiere and listo[F.quiere] then -- ya se sabe lo que hacía falta: el resto, solo si te movés a otro lado
			F.quiere = nil
			coroutine.yield(true)
		end
	end
end
local function campo(c, x, y)
	local clave = c.id .. ":" .. cuadro(c, x, y)
	for k, F in ipairs(campos) do
		if F.clave == clave then
			if k > 1 then table.remove(campos, k) table.insert(campos, 1, F) end
			return F
		end
	end
	local F = { clave = clave, c = c, fin = cuadro(c, x, y), de = {}, listo = {}, rutas = {} }
	F.va = coroutine.create(function() buscar(F) end)
	table.insert(campos, 1, F)
	campos[9] = nil
	return F
end
function X.Pensar(ms) -- un rato de cuentas
	local F = turno[1]
	if not F then return end
	hasta = reloj() + ms
	while F do
		local ok, fin = coroutine.resume(F.va)
		if not ok then geterrorhandler()(fin) end
		if fin or not ok or coroutine.status(F.va) == "dead" then
			F.turno = nil
			table.remove(turno, 1)
			F = turno[1]
			X.llego = true
		end
		if reloj() >= hasta then return end
	end
end
-- El camino por las calles de un lugar a otro de la misma ciudad, en % de su plano: { { x, y }, ... }. Nada, si todavía se está pensando
function X.Camino(c, x1, y1, x2, y2)
	local F = campo(c, x2, y2)
	local i = cuadro(c, x1, y1)
	local R = F.rutas[i]
	if not R then
		if not F.listo[i] then
			if coroutine.status(F.va) == "dead" then return end
			F.quiere = i
			if not F.turno then F.turno = true turno[#turno + 1] = F end
			return
		end
		R = {}
		local W = c.ancho
		while i do
			R[#R + 1] = { ((i - 1) % W) / 2 + c.m[1] + 0.25, math.floor((i - 1) / W) / 2 + c.m[2] + 0.25 }
			i = F.de[i]
		end
		-- la mano no hace escalones: se redondea, sin salirse nunca de la calle
		for _ = 1, 10 do
			for k = 2, #R - 1 do
				local a, b, q = R[k - 1], R[k + 1], R[k]
				local x, y = (a[1] + 2 * q[1] + b[1]) / 4, (a[2] + 2 * q[2] + b[2]) / 4
				if c.K[cuadro(c, x, y)] <= c.K[cuadro(c, q[1], q[2])] + 4 then q[1], q[2] = x, y end
			end
		end
		F.rutas = { [cuadro(c, x1, y1)] = R } -- de cada lugar se guarda la última
		if #R == 1 then R[2] = { x2, y2 } end
	end
	R[1][1], R[1][2] = x1, y1
	R[#R][1], R[#R][2] = x2, y2
	return R
end

-- ---- lo que pasa con el tiempo. s: el tamaño del dibujo; cual: la ciudad que se mira. Devuelve si algo cambió
function X.Andar(dt, s, cual)
	local cambio = X.llego
	X.llego = nil
	for _, c in pairs(D) do
		local si = c == cual and s > c.abre * (c.p > 0 and 0.95 or 1)
		local p, q = c.p, c.q
		if not A.Prendido() then c.p = si and 1 or 0
		else c.p = lim(p + (si and dt / ENTRA or -dt / SALE)) end
		if c.p < 0.8 then c.q = 0 if c.p <= 0 then c.lista = nil end
		elseif c.lista then c.q = A.Prendido() and lim(q + dt / CAMINA) or 1 end
		if c.p ~= p then pintar(c) cambio = true end
		if c.q ~= q then cambio = true end
	end
	X.Pensar(4)
	return cambio
end
function X.Ya(s, cual) -- sin animación, para cuando la página recién aparece
	for _, c in pairs(D) do
		local p = c == cual and s > c.abre and 1 or 0
		if p ~= c.p then c.p, c.q = p, p pintar(c) end
	end
end
