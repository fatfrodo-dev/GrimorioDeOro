-- Los movimientos del libro: un solo reloj para todos, que se apaga cuando no queda nada moviéndose.
-- Ningún movimiento hace esperar: lo que se toca responde al instante y el dibujo lo alcanza. Se apagan en Opciones.
local _, G = ...
local A = {}
G.Animar = A

local vivos, llaves, cuantos = {}, {}, 0
local reloj = CreateFrame("Frame")
reloj:Hide()

-- cómo se mueve: rápido al principio y suave al llegar
function A.frena(t) return 1 - (1 - t) ^ 3 end
function A.suave(t) return t * t * (3 - 2 * t) end
-- se pasa apenas y vuelve, como algo que se apoya
function A.rebota(t)
	t = t - 1
	return 1 + 2.7 * t * t * t + 1.7 * t * t
end

function A.Prendido() return not (G.DB and G.DB.sinEfectos) end
local function paso(v, t)
	local ok, e = pcall(v.fn, t)
	if not ok then
		G.falla = "Movimiento: " .. tostring(e)
		G.Reporte.Falla("Movimiento", e)
	end
	return ok
end
local function sacar(clave)
	if vivos[clave] then
		vivos[clave] = nil
		cuantos = cuantos - 1
	end
end
-- Va de 0 a 1 en "dura" segundos. La clave dice qué se mueve: uno nuevo con la misma clave reemplaza al anterior.
function A.Ir(clave, dura, fn, curva, espera, fin)
	sacar(clave)
	local v = { fn = fn, fin = fin, dura = dura, t = -(espera or 0), curva = curva or A.frena }
	if not A.Prendido() or dura <= 0 then
		paso(v, 1)
		if fin then fin() end
		return
	end
	vivos[clave] = v
	cuantos = cuantos + 1
	paso(v, v.curva(0))
	reloj:Show()
end
function A.Cortar(clave) sacar(clave) end
function A.Moviendo(clave) return vivos[clave] ~= nil end
-- todo a su lugar, ya
function A.Terminar()
	local T = {}
	for clave, v in pairs(vivos) do T[#T + 1] = { clave, v } end
	for _, x in ipairs(T) do
		if vivos[x[1]] == x[2] then
			sacar(x[1])
			paso(x[2], 1)
			if x[2].fin then x[2].fin() end
		end
	end
end
reloj:SetScript("OnUpdate", function(self, dt)
	if cuantos <= 0 then return self:Hide() end
	dt = math.min(dt, 0.05) -- si el juego se traba un instante, no salta
	local n = 0
	for clave in pairs(vivos) do
		n = n + 1
		llaves[n] = clave
	end
	for k = 1, n do
		local clave = llaves[k]
		local v = vivos[clave]
		llaves[k] = nil
		if v then
			v.t = v.t + dt
			if v.t >= v.dura then
				sacar(clave)
				paso(v, 1)
				if v.fin then v.fin() end
			elseif v.t > 0 and not paso(v, v.curva(v.t / v.dura)) then sacar(clave) end
		end
	end
end)

-- ---- los movimientos que se repiten en todo el libro
function A.Aparecer(o, dura, desde)
	A.Ir(o, dura or 0.15, function(t) o:SetAlpha((desde or 0) + (1 - (desde or 0)) * t) end)
end
-- Un cartel que se abre: aparece y baja unos píxeles hasta su lugar. No mueve lo que el jugador haya arrastrado.
function A.AlMostrar(f, dura)
	f:HookScript("OnShow", function(self) A.Aparecer(self, dura) end)
end
-- un número de plata que sube o baja hasta el nuevo. escribir(valor)
function A.Contar(clave, desde, hasta, escribir, espera)
	if desde == hasta or not desde then
		A.Cortar(clave)
		return escribir(hasta)
	end
	A.Ir(clave, 0.6, function(t) escribir(t >= 1 and hasta or math.floor(desde + (hasta - desde) * t + 0.5)) end, nil, espera)
end

-- ---- figuras: un cuadrilátero con sus cuatro puntas (x hacia la derecha, y hacia abajo): arriba izq., abajo izq., arriba der., abajo der.
function A.Cuadro(t, x1, y1, x2, y2, x3, y3, x4, y4)
	local a, b, c, d = math.min(x1, x2, x3, x4), math.max(x1, x2, x3, x4), math.min(y1, y2, y3, y4), math.max(y1, y2, y3, y4)
	if b - a < 0.5 then b = a + 0.5 end
	if d - c < 0.5 then d = c + 0.5 end
	t:ClearAllPoints()
	t:SetPoint("TOPLEFT", a, -c)
	t:SetSize(b - a, d - c)
	t:SetVertexOffset(1, x1 - a, c - y1)
	t:SetVertexOffset(2, x2 - a, d - y2)
	t:SetVertexOffset(3, x3 - b, c - y3)
	t:SetVertexOffset(4, x4 - b, d - y4)
	t:Show()
end
-- una línea de punta a punta, con los bordes suaves
function A.Linea(t, x1, y1, x2, y2, grosor)
	local dx, dy = x2 - x1, y2 - y1
	local l = math.sqrt(dx * dx + dy * dy)
	if l < 0.1 then return t:Hide() end
	local nx, ny = -dy / l * grosor / 2, dx / l * grosor / 2
	A.Cuadro(t, x1 - nx, y1 - ny, x1 + nx, y1 + ny, x2 - nx, y2 - ny, x2 + nx, y2 + ny)
end
