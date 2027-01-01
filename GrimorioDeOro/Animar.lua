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
-- Lo que se cierra con la misma suavidad con que se abrió: se va apagando y recién después se esconde.
-- f.yendo: se está cerrando (ya no cuenta como abierto). f.SeVa(f), al empezar. f.Cerrando(f, t), para algo más que apagarse.
function A.AlCerrar(f, dura)
	local esconder, mostrar, clave, tapa = f.Hide, f.Show, {}, nil
	local function listo(self)
		self.yendo = nil
		tapa:Hide()
		esconder(self)
		self:SetAlpha(1)
	end
	function f.Hide(self)
		if self.yendo and self:IsVisible() then return end
		if self.yendo then
			A.Cortar(clave)
			return listo(self)
		end
		if self.Quieto then self:Quieto() end
		if not self:IsShown() then return end
		if self.SeVa then self:SeVa() end
		if not A.Prendido() or not self:IsVisible() then return esconder(self) end
		A.Cortar(self)
		self.yendo = true
		-- mientras se apaga no recibe clics: dos seguidos en "Aceptar" serían dos pedidos
		tapa = tapa or CreateFrame("Frame", nil, self)
		tapa:SetAllPoints()
		tapa:SetFrameLevel(math.min(9000, self:GetFrameLevel() + 2000))
		tapa:EnableMouse(true)
		tapa:Show()
		if self.suena then
			G.Piezas_.sonar(self.suena)
			self.sono = true
		end
		local desde = self:GetAlpha()
		A.Ir(clave, dura or 0.14, function(t)
			self:SetAlpha(desde * (1 - t))
			if self.Cerrando then self:Cerrando(t) end
		end, A.suave, nil, function() listo(self) end)
	end
	function f.Show(self) -- si se estaba yendo, termina de irse y vuelve a empezar
		if self.yendo then
			A.Cortar(clave)
			listo(self)
		end
		mostrar(self)
	end
end
-- el sonido de cerrar va cuando empieza a irse, no cuando termina
function A.Suena(f, cual)
	f.suena = cual
	f:SetScript("OnHide", function(self)
		if not self.sono then G.Piezas_.sonar(cual) end
		self.sono = nil
	end)
end
-- Un cartel que se abre: aparece y baja unos píxeles hasta su lugar. Si mientras tanto lo arrastran o lo acomodan, se queda donde lo pusieron.
function A.AlMostrar(f, dura)
	local a, de, b, x, y, mia
	local function poner(self, yy)
		if not a then return end
		local _, _, _, _, hoy = self:GetPoint(1)
		if mia and math.abs((hoy or 0) - mia) > 0.6 then a = nil return end
		mia = yy
		self:SetPoint(a, de, b, x, yy)
	end
	f:HookScript("OnShow", function(self)
		a, mia = nil, nil
		if self:GetNumPoints() == 1 and not self.sinCaer then a, de, b, x, y = self:GetPoint(1) end
		A.Ir(self, dura or 0.22, function(t)
			self:SetAlpha(t)
			poner(self, y and y + 14 * (1 - t))
		end, A.suave, nil, function() a = nil end)
	end)
	function f.Quieto(self) -- a su lugar ya, si todavía estaba bajando
		poner(self, y)
		a = nil
	end
	A.AlCerrar(f)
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
