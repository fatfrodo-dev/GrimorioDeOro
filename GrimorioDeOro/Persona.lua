-- Página "Mi personaje": lo que llevás puesto y qué te conviene cambiar según tu clase y tus talentos.
local _, G = ...
local L = G.Libro
local Z = L.piezas
local en, renglon = Z.en, Z.renglon
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
-- Los espacios, en el lugar donde los pone la ventana del personaje. La camisa y el tabardo están para que se reconozca: no llevan consejo.
local IZQUIERDA, DERECHA_, ABAJO = { 1, 2, 3, 15, 5, 4, 19, 9 }, { 10, 6, 7, 8, 11, 12, 13, 14 }, { 16, 17, 18 }
local VACIO = { "Head", "Neck", "Shoulder", "Shirt", "Chest", "Waist", "Legs", "Feet", "Wrists", "Hands", "Finger", "Finger", "Trinket", "Trinket", "Chest", "MainHand", "SecondaryHand", "Relic", "Tabard" }
local LADO = 36

local NOMBRE = { dps = "el daño del arma", rdps = "el daño del arma a distancia", hit = "Golpe", crit = "Crítico", ap = "Poder de ataque" }

local FILTROS = { { "Todo", 1 }, { "Lo que puedo pagar", 2 }, { "Sin ir en grupo", 3 } }

-- por dónde conviene conseguirla; con el filtro "Sin ir en grupo", el primer camino que se hace sin compañía
local function grupal(c) return (c.d or ""):find("andá en grupo", 1, true) or (c.d or ""):find("banda", 1, true) end
local function camino(m)
	if G.PJ.filtro ~= 3 then return m.camino end
	for _, c in ipairs(m.caminos) do if c.peso < 86 and not grupal(c) then return c end end
end
-- de lo de más adelante, con "Lo que puedo pagar": lo que está en la subasta a un precio que ya tenés
local function alcanza(m) return G.PJ.filtro ~= 2 or (m.precio or 0) > 0 and m.precio <= G.R.P.dinero end
-- ¿Conviene esperar? En una pieza de hoy: si dentro de pocos niveles hay otra mucho mejor para el mismo espacio. En una de más adelante: qué usar hasta entonces.
local function niveles(n) return n == 1 and "un nivel" or n .. " niveles" end
function G.Espera(m)
	local E, P = G.R.equipo, G.R.P
	if not E or m.efecto then return end
	if m.luego then
		if G.NivelDe(m) - P.nivel > 10 then return end
		-- primero lo que puedas conseguir hoy; una misión muy por encima de tu nivel, solo si no hay otra cosa
		local T = {}
		for _, x in ipairs(E.mejores) do T[#T + 1] = x end
		for _, x in ipairs(E.por[m.ranura] or {}) do if x.facil >= 0.5 then T[#T + 1] = x end end
		for vuelta = 1, 2 do for _, x in ipairs(T) do
			if x.ranura == m.ranura and (vuelta == 2 or not G.MuyArriba(x)) and not x.casi and not x.efecto and x.p.id ~= m.p.id then return "Hasta entonces te sirve " .. G.Con(x.p.nombre, x.p.id) .. "." end
		end end
		return
	end
	if m.tuya then return end
	-- las mismas piezas (también con el filtro puesto), los mismos niveles y el mismo orden que "Más adelante": si no, el aviso y la lista nombran piezas distintas
	local x
	for _, o in ipairs(E.luego[m.ranura] or {}) do
		local n = G.NivelDe(o) - P.nivel
		if not o.azar and (n > 5 or x and G.NivelDe(o) > G.NivelDe(x)) then break end
		if not o.efecto and camino(o) and alcanza(o) and o.suma >= 1.5 * m.suma and o.suma - m.suma >= G.CASI * (G.Contra(m) + m.suma) and ((o.precio or 0) == 0 or o.precio <= P.dinero) and n <= 5 and (not x or G.NivelDe(o) == G.NivelDe(x) and o.suma > x.suma) then x = o end
	end
	if not x then return end
	local n, otra = G.NivelDe(x) - P.nivel, G.Con(x.p.nombre, x.p.id)
	local antes = G.Contra(m) + m.suma
	local mas = (G.Contra(x) + x.suma) / math.max(1, antes) - 1
	local rinde = mas >= 2 and "rinde el triple" or mas >= 1 and "rinde el doble" or "rinde un " .. math.floor(mas * 100 + 0.5) .. "% más"
	return "En " .. niveles(n) .. " podés " .. (x.desde and "conseguir " or "usar ") .. otra .. ", que " .. rinde .. " que esta. Si esta te cuesta conseguirla, esperá.", "En " .. niveles(n) .. ", " .. otra .. " " .. rinde .. " que esta.", x
end

local DICE = { ["Fuerza"] = "Tus golpes pegan más fuerte.", ["Agilidad"] = "Más daño y más golpes críticos.", ["Intelecto"] = "Más maná y más hechizos críticos.", ["Aguante"] = "Más salud: aguantás más golpes.", ["Armadura"] = "Reduce el daño de los golpes físicos. No sirve contra la magia.",
	["P. de ataque"] = "Suma daño a cada golpe de tu arma.", ["P. a distancia"] = "Suma daño a cada disparo.", ["Hechizos"] = "Suma daño a tus hechizos.", ["Sanación"] = "Suma sanación a tus hechizos.", ["Crítico"] = "La probabilidad de que un ataque haga mucho más daño." }
-- ---- un espacio del equipo: el ícono con el marco del color de su calidad, como en la ventana del personaje
local function espacio(p, r, x, y)
	local f = renglon(p, 1, x, y, LADO, LADO)
	f.ranura = r
	f.fondo:Hide()
	f.linea:Hide()
	f.borde = Z.imagen(f, "Interface\\Buttons\\WHITE8X8", "BACKGROUND")
	Z.poner(f.borde, -3, -3, LADO + 6, LADO + 6)
	f.icono = Z.imagen(f, nil, "ARTWORK", 0.07, 0.93, 0.07, 0.93)
	f.icono:SetAllPoints()
	f.brillo:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
	f.brillo:SetDrawLayer("OVERLAY", 1)
	f.destello:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
	f.destello:SetDrawLayer("OVERLAY", 2)
	f.flecha = Z.imagen(f, "Interface\\Buttons\\UI-MicroStream-Green", "OVERLAY", 0, 1, 1, 0)
	f.flecha:SetDrawLayer("OVERLAY", 3)
	Z.poner(f.flecha, LADO - 15, LADO - 17, 20, 20)
	f.flecha:Hide()
	function f:marcar(si)
		self.borde:SetVertexColor(Z.hex(si and "FFD860" or self.calidad and (Z.CALIDAD[self.calidad] or "8A6A3A") or "8A6A3A"))
		self.borde:SetAlpha((si or self.calidad) and 0.9 or 0.5)
	end
	function f:Mostrar(id, calidad)
		self.calidad = id and (calidad or 1)
		self.icono:SetTexture(id and C_Item.GetItemIconByID(id) or "Interface\\PaperDoll\\UI-PaperDoll-Slot-" .. VACIO[self.ranura])
	end
	return f
end
-- ---- tu personaje en 3D, sobre el fondo de su raza. Un modelo no acompaña a la hoja cuando se da vuelta: aparece al apoyarse.
local function figura(p, x, y, ancho, alto)
	local m = Z.marco(p, x, y, ancho, alto, "2A1808", 1, "B08A48")
	-- el fondo son cuatro dibujos que juntos miden 318 × 332, guardados más angostos de lo que son (una rueda es redonda a 1,25 de ancho). Crecen parejo hasta cubrir el recuadro, y lo que sobra se recorta a los dos lados
	local W, H_ = ancho - 8, alto - 8
	local e = math.max(W / 318 / 1.25, H_ / 332)
	local ex = e * 1.25
	local u, v = (318 - W / ex) / 2, (332 - H_ / e) / 2
	local a, b = (256 - u) * ex, (256 - v) * e
	local raza = select(2, UnitRace("player")) or "Orc"
	for k, q in ipairs({ { 4, 4, a, b, u / 256, 1, v / 256, 1 }, { 4 + a, 4, W - a, b, 0, (62 - u) / 64, v / 256, 1 }, { 4, 4 + b, a, H_ - b, u / 256, 1, 0, (76 - v) / 128 }, { 4 + a, 4 + b, W - a, H_ - b, 0, (62 - u) / 64, 0, (76 - v) / 128 } }) do
		local t = Z.imagen(m, "Interface\\DressUpFrame\\DressUpBackground-" .. raza .. k, "BORDER", q[5], q[6], q[7], q[8])
		Z.poner(t, q[1], q[2], q[3], q[4])
		t:SetVertexColor(0.9, 0.72, 0.5)
	end
	local anda, f = pcall(CreateFrame, "PlayerModel", nil, m)
	if not anda or not f then -- sin modelo, el escudo de tu clase
		local t = Z.imagen(m, "Interface\\TargetingFrame\\UI-Classes-Circles", "ARTWORK", unpack(CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[select(2, UnitClass("player"))] or { 0, 1, 0, 1 }))
		Z.poner(t, ancho / 2 - 60, alto / 2 - 60, 120, 120)
		return m
	end
	m.f, m.giro = f, 0
	f:SetPoint("TOPLEFT", 5, -5)
	f:SetPoint("BOTTOMRIGHT", -5, 5)
	local function girar(cuanto)
		m.giro = (m.giro + cuanto) % (2 * math.pi)
		f:SetRotation(m.giro)
	end
	-- se vuelve a pedir cada vez que aparece y cuando cambiás algo de lo que llevás
	function m:Vestir()
		f:SetUnit("player")
		f:SetRotation(self.giro)
	end
	f:SetScript("OnShow", function() m:Vestir() end)
	L.Modelo3D(f, p, x, x + ancho)
	f:EnableMouse(true)
	f:SetScript("OnMouseDown", function(self)
		local antes = GetCursorPosition()
		self:SetScript("OnUpdate", function()
			local ya = GetCursorPosition()
			girar((ya - antes) / 90)
			antes = ya
		end)
	end)
	f:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
	f:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
	for k, q in ipairs({ { "Left", 8, 1 }, { "Right", ancho - 34, -1 } }) do
		local b2 = Z.botonImagen(m, q[2], 8, 26, "Interface\\Buttons\\UI-Rotation" .. q[1] .. "-Button")
		b2:SetFrameLevel(f:GetFrameLevel() + 5)
		b2:HookScript("OnMouseDown", function(self) self:SetScript("OnUpdate", function(_, dt) girar(q[3] * math.min(dt, 0.05) * 2.5) end) end)
		b2:HookScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
		b2:HookScript("OnHide", function(self) self:SetScript("OnUpdate", nil) self:Apretar(false) end)
		Z.ayuda(b2, "Girar", "Mantenelo apretado. También podés arrastrar a tu personaje.")
		m["gira" .. k] = b2
	end
	return m
end
-- la hoja derecha: la primera va en grande (ALTO_MEJOR) y las demás en un renglón cada una
local ARRIBA, ALTO_MEJOR, ALTO_FILA, ALTO_ESPERA = 76, 156, 52, 22
-- los colores de calidad, para leerse sobre el dibujo
local CLARO = { [0] = "B8B8B8", [1] = "FFFFFF", [2] = "5CFF4A", [3] = "6FB8FF", [4] = "D59BFF", [5] = "FFB054" }
local function hacer(p)
	p.nombre = Z.titulo(p, M, "")
	p.rama = Z.lista(p, M, 47, 304, function()
		local O = { { "Según mis talentos", 0 } }
		local _, C = G.MiRama()
		for k, r in ipairs(C and C.ramas or {}) do O[k + 1] = { r.nombre, k } end
		return O
	end, function() return G.PJ.rama or 0 end, function(v)
		G.PJ.rama = v > 0 and v or nil
		G.Ya()
	end, "Tu estilo de juego", "Define qué piezas son mejores para tu personaje. En automático, sigue a tus talentos.")
	-- solo o en grupo: la llave la mueve el jugador, así los números no saltan al entrar y salir de un grupo
	p.modo = Z.indice(p, M + 312, 46, H - 312, 27, { { "Solo", "Los consejos son para pelear sin compañía: el aguante cuenta entero." }, { "En grupo", "Los consejos son para mazmorras y grupos: si hacés daño, el aguante cuenta la mitad y un arma lenta puede rendir más. Para tanquear o curar, el aguante cuenta igual." } }, function(k)
		if (G.PJ.grupo and 2 or 1) == k then return end
		G.PJ.grupo = k == 2 or nil
		p.modo:Poner(k)
		G.Ya()
	end, nil, 13)
	p.f = {}
	p.figura = figura(p, M + 58, 82, H - 116, 294)
	p.sinConsejo = {}
	local function sumar(r, x, y)
		local f = espacio(p, r, x, y)
		if r == 4 or r == 19 then
			f:SetAlpha(0.45)
			p.sinConsejo[#p.sinConsejo + 1] = f
			return
		end
		f:SetScript("OnClick", function(self)
			p.ranura = p.ranura ~= self.ranura and self.ranura or nil
			p.barra.n = 1
			L.Refrescar()
		end)
		p.f[#p.f + 1] = f
	end
	for k, r in ipairs(IZQUIERDA) do sumar(r, M + 6, 86 + (k - 1) * 42.5) end
	for k, r in ipairs(DERECHA_) do sumar(r, M + H - 42, 86 + (k - 1) * 42.5) end
	for k, r in ipairs(ABAJO) do sumar(r, M + H / 2 - 76 + (k - 1) * 58, 386) end
	p.bolsas = Z.boton(p, M + H - 140, 484, 140, 24, "Cambiar equipo", nil, function() L.Equipo() end, 12)
	Z.ayuda(p.bolsas, "Cambiar equipo", "Abre la ventana de tu personaje, la de la tecla C, y acomoda el libro al lado. También se acomoda si la abrís con la tecla.")
	p.num = {}
	for k, n in ipairs({ "Fuerza", "Aguante", "Armadura", "P. de ataque", "Crítico" }) do p.num[k] = Z.caja(p, M + (k - 1) * 91, 434, 86, n) end
	for k = 1, 5 do
		p.num[k]:EnableMouse(true)
		p.num[k]:SetScript("OnEnter", function(self)
			if not DICE[self.rotulo] then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT(self.rotulo)
			G.CL(DICE[self.rotulo], 1, 1, 1, true)
			GameTooltip:Show()
		end)
		p.num[k]:SetScript("OnLeave", function() GameTooltip:Hide() end)
	end
	p.pie = Z.pregunta(p, M + H - 21, 17, "Espacios con mejora")
	p.pie:Mostrar(M + H - 21, "Tocá uno de los marcados: a la derecha ves cuánto suma cada pieza, en número y en barra.")

	p.t = Z.titulo(p, D, "")
	p.todo = Z.volver(p, D + H, "Todo el equipo", function()
		p.ranura = nil
		p.barra.n = 1
		L.Refrescar()
	end)
	local function cual(k)
		G.PJ.despues = k == 2 or nil
		p.barra.n = 1
		L.Refrescar()
	end
	p.cuando = Z.indice(p, D, 46, 216, 27, { { "Para hoy", "Lo que ya podés usar con tu nivel." }, { "Más adelante", "Lo que vas a poder usar o conseguir al subir de nivel, y si conviene esperarlo." } }, cual, nil, 13)
	p.hoy, p.luego = p.cuando.b[1], p.cuando.b[2]
	p.filtro = Z.lista(p, D + 222, 47, H - 250, function() return FILTROS end, function() return G.PJ.filtro or 1 end, function(v)
		G.PJ.filtro = v > 1 and v or nil
		p.barra.n = 1
		L.Refrescar()
	end, "Qué mostrar", "Filtra la lista según cómo se consigue.")
	p.dice = en(p, D + 250, 20, 11, Z.SUAVE, "RIGHT", H - 250)
	p.mido = Z.pregunta(p, D + H - 21, 48, "Cómo se calcula")
	p.m = {}
	local function tocada(self)
		if IsModifiedClick() then
			local _, link = C_Item.GetItemInfo(self.id)
			if link then return HandleModifiedItemClick(link) end
		end
		L.VerObjeto(self.id)
	end
	-- la mejor, en grande, con el dibujo del lugar donde se consigue
	local f = renglon(p, 1, D, ARRIBA, H, ALTO_MEJOR)
	f.fondo:Hide()
	f.linea:Hide()
	local a = Z.lamina(f, 0, 0, H, ALTO_MEJOR, 0.82)
	a:Medir(H, ALTO_MEJOR)
	a:EnableMouse(false)
	f:HookScript("OnEnter", function() a:GetScript("OnEnter")(a) end)
	f:HookScript("OnLeave", function() a:GetScript("OnLeave")(a) end)
	f.lamina = a
	f.med = Z.objeto(a.g, 16, 28, 98)
	f.t = en(a.g, 126, 13, 12, "FFD100", "LEFT", 200)
	f.n = en(a.g, 126, 28, 20, "FFFFFF", "LEFT", H - 126 - 122)
	f.raya = Z.medida(a.g, 126, 57, 170, 12)
	f.cu = en(a.g, 126, 57, 17, "7CFF6A", "LEFT", H - 126 - 20)
	f.gana = en(a.g, 126, 72, 12, "7CFF6A", "LEFT", H - 126 - 16)
	f.d = en(a.g, 126, 82, 14, "FFFFFF", "LEFT", H - 126 - 16)
	f.d1 = en(a.g, 126, 101, 12, "E8D8B0", "LEFT", H - 126 - 140, 3)
	f.vieja, f.de, f.nueva = Z.icono(a.g, 30, H - 112, 18), Z.deEsta(a.g, H - 78, 24, 20), Z.icono(a.g, 36, H - 54, 15)
	f.boton = Z.boton(a.g, H - 126, 118, 112, 24, "", nil, function() f.lleva() end, 12)
	f:SetScript("OnClick", tocada)
	f:Explicar(function(self) G.Porque.Pieza(self.mejora) end)
	p.m[1] = f
	local y = ARRIBA + ALTO_MEJOR + 6
	for k = 2, 7 do -- el último entra solo mientras la lista corre
		local f = renglon(p, k + 1, D, y + (k - 2) * ALTO_FILA, H, ALTO_FILA - 2)
		f.vieja, f.de, f.nueva = Z.icono(f, 26, 7, 12), Z.deEsta(f, 38, 16, 18), Z.icono(f, 36, 61, 7)
		f.n = en(f, 106, 6, 15, Z.TINTA, "LEFT", H - 106 - 70)
		-- de dónde sale: con su signo si es una misión o una mazmorra; si no, en palabras
		f.placas = { Z.placa(f), Z.placa(f) }
		f.d = en(f, 106, 28, 12, Z.SUAVE, "LEFT", H - 106 - 20)
		-- cuánto más rinde que la tuya, en número y en barra
		f.mas = en(f, H - 108, 7, 15, Z.VERDE, "RIGHT", 100)
		f.raya = Z.medida(f, H - 82, 31, 74, 7)
		f.c = Z.etiqueta(f, H - 126, 27, 120, 17, 11, nil, "RIGHT")
		f.c:EnableMouse(false)
		-- solo una indicación: el arma es la que es, y aprender a usarla cuesta poco
		f.sabe = en(f, H - 212, 28, 11, "8A5A00", "RIGHT", 122)
		-- una misión que te queda grande: cuál podés conseguir hoy. Se toca
		f.ayuda = en(f, 106, 22, 12, Z.SUAVE, "LEFT", 140)
		f.hoy = CreateFrame("Button", nil, f)
		Z.poner(f.hoy, 102, 34, H - 106 - 92, 15)
		f.hoy.t = en(f.hoy, 4, 1, 12, Z.TINTA, "LEFT", H - 106 - 96)
		Z.luz(f.hoy, true, 0.5)
		f.hoy:SetScript("OnClick", function(self)
			Z.sonar("elegir")
			L.VerObjeto(self.m.p.id)
		end)
		f.hoy:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			local v = G.R.equipo.puesto[self.m.ranura]
			G.Tooltip.Pieza(self, self.m.p.id, { m = self.m, C = G.Cambios(self.m.p.st, v and v.st, G.R.equipo.rama.peso) })
			GameTooltip:Show()
		end)
		f.hoy:SetScript("OnLeave", function()
			G.Tooltip.Soltar()
			GameTooltip:Hide()
		end)
		f:SetScript("OnClick", tocada)
		f:Explicar(function(self) G.Porque.Pieza(self.mejora) end)
		p.m[k] = f
	end
	p.barra = Z.bajar(p, D + H + 4, y, 5 * ALTO_FILA - 2, function() L.Refrescar() end)
	p.barra.Fluida(ALTO_FILA, { select(2, unpack(p.m)) })
	Z.rueda(p, nil, p.barra)
	-- conviene esperar: una sola vez, arriba de todo y con el nombre de la que viene. Cuando está, lo demás baja
	local w = Z.marco(p, D, ARRIBA - 2, H, ALTO_ESPERA, "FFE9A0", 0.6, "8A5A10", "Button")
	w.i = Z.redonda(w, "ARTWORK")
	w.i:SetTexture("Interface\\Icons\\INV_Misc_PocketWatch_01")
	Z.poner(w.i, 5, 3, 16, 16)
	w.n = Z.medio(en(w, 27, 4, 13, Z.TINTA, "LEFT", 270), 27)
	w.v = en(w, H - 188, 4, 12, Z.VERDE, "RIGHT", 180)
	w.v:ClearAllPoints()
	w.v:SetPoint("RIGHT", -9, 1)
	w.n:SetPoint("LEFT", 27, 1)
	Z.luz(w, true, 0.6)
	w:SetScript("OnClick", tocada)
	w:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT("Conviene esperar")
		G.CL(self.dice, 1, 1, 1, true)
		G.CL("Clic para ver todo sobre este objeto.", 0.65, 0.65, 0.65)
		GameTooltip:Show()
	end)
	w:SetScript("OnLeave", function() GameTooltip:Hide() end)
	p.espera = w
	p.nada = en(p, D + 20, 110, 14, Z.SUAVE, "CENTER", H - 40, 6)
	p.extra = en(p, D, 100, 12, Z.SUAVE, "LEFT", H, 3)
end

local MEJOR_EN = { [11] = "Mejor en anillo 1", [12] = "Mejor en anillo 2", [13] = "Mejor en abalorio 1", [14] = "Mejor en abalorio 2", [16] = "Mejor a la derecha", [17] = "Mejor a la izquierda" }
-- La lista de un hueco: solo lo que va en ese hueco. Primero lo que mejora hoy; después lo que vale por su efecto. "Más adelante" tiene su propia lista.
local function delHueco(E, r)
	local F, hoy, casi, cuantas = {}, 0, {}, G.PJ.despues and 4 or G.PJ.filtro or 1
	local efectos, luego = 0, 0
	if cuantas ~= 4 then
		for _, m in ipairs(E.por[r] or {}) do
			if (cuantas ~= 2 or m.tuya or m.paga) and camino(m) then
				if m.casi and not m.tuya then casi[#casi + 1] = m else F[#F + 1], hoy = m, hoy + 1 end
			end
		end
		for _, m in ipairs(E.efecto[r] or {}) do if (cuantas ~= 2 or m.tuya or m.paga) and camino(m) then F[#F + 1], efectos = m, efectos + 1 end end
	end
	-- en un espacio vacío todo suma: primero lo que más ayuda, y al final lo que hoy no se puede pagar
	if #F > 1 and F[1].vacio and cuantas ~= 4 then
		local e = {}
		for k, m in ipairs(F) do e[m] = k end
		G.Motor.ordenar(F, function(a, b)
			if (a.efecto or false) ~= (b.efecto or false) then return not a.efecto end
			if a.efecto then return e[a] < e[b] end
			return G.Rinde(a) > G.Rinde(b)
		end)
	end
	for _, m in ipairs(E.luego[r] or {}) do if camino(m) and alcanza(m) then luego = luego + 1 if cuantas == 4 then F[#F + 1] = m end end end
	for k, m in ipairs(casi) do if k <= 5 then F[#F + 1] = m end end
	if cuantas ~= 4 then G.QuePuedas(F) end
	return F, hoy, efectos, luego
end
-- "en 3 niveles": cuándo la vas a poder usar
local function cuando(m, nivel) local n = G.NivelDe(m) - nivel return n == 1 and "el próximo" or "en " .. n .. " niveles" end
-- las placas de un camino: { que, nombre, alTocar }, y el renglón que las acompaña. Lo que no es misión ni mazmorra no lleva.
local function origen(m, a, nivel)
	local P, d = {}, nil
	if a.mision or a.nombre then -- de algunas misiones se conoce el nombre y no el número: sin sus pasos
		local s = G.Misiones.De(a.mision)
		P[1] = { "mision", a.nombre, function() L.VerPasos(m.p.id, a.mision) end }
		local maz = a.maz or a.mision and G.Misiones.Mazmorra(a.mision)
		if maz then P[2] = { maz.banda and "banda" or "mazmorra", maz.nombre, function() L.VerMazmorra(maz, nil, "misiones", nil, a.mision) end } end
		d = ((a.nivel or 0) > 0 and "Nivel " .. a.nivel .. ". " or "") .. (s and G.Misiones.Cuantas(s) or "No la hiciste todavía.") .. ((a.desde or 0) > nivel and " Se toma desde el nivel " .. a.desde .. "." or (a.nivel or 0) > nivel + 2 and (a.grupo and "" or " Vas a necesitar ayuda.") or "") .. (a.grupo and " Andá en grupo." or "")
	elseif a.maz and a.quien then
		local j = G.Mazmorras.JefeDe(m.p.id)
		P[1] = { a.maz.banda and "banda" or "mazmorra", a.maz.nombre, function() if j and j.maz == a.maz then G.AbrirJefe(m.p.id) else L.VerMazmorra(a.maz) end end }
		local por = a.por100 or 0
		d = (a.cofre and "Sale de \"" .. a.quien .. "\"" or a.quien) .. (a.raro and ", que es raro." or ".") .. (por >= 100 and " Sale siempre." or por > 0 and " Sale " .. (por >= 1 and math.floor(por + 0.5) or "menos de 1") .. " de cada 100." or "") .. (a.dificil and " Todavía es difícil para tu nivel." or "")
	end
	return P, d
end

local function refrescar(p)
	local R = G.R
	if not R then return end
	p.rama:refrescar()
	p.modo:Poner(G.PJ.grupo and 2 or 1)
	p.filtro:refrescar()
	p.cuando:Poner(G.PJ.despues and 2 or 1)
	p.bolsas:Poner(L.EquipoAbierto() and "Cerrar equipo" or "Cambiar equipo")
	p.nombre:SetText(R.P.nombre)
	local E = R.equipo
	for k, x in ipairs(G.Juego.Numeros(E and E.rama.peso)) do
		p.num[k].a:SetText(x[1])
		p.num[k].rotulo = x[1]
		p.num[k].v:SetText(x[2] or "no sé")
	end
	if not E then return p.nada:SetText("Todavía no conozco tu clase.") end
	local atrasado = E.elegida ~= G.PJ.rama -- recién elegiste otro estilo: la lista todavía es la anterior
	if G.PJ.rama == nil then p.rama.t:SetText("Según mis talentos: " .. (atrasado and G.MiRama() or E.rama).nombre .. (E.talentos and "" or " (todavía no pusiste)")) end
	local puesto = ""
	for _, f in ipairs(p.sinConsejo) do
		f.link = G.Juego.visible(GetInventoryItemLink("player", f.ranura))
		f.nombre = f.ranura == 4 and "Camisa" or "Tabardo"
		local id = f.link and C_Item.GetItemInfoInstant(f.link)
		f:Mostrar(id, id and C_Item.GetItemQualityByID(id))
		f:marcar(false)
		puesto = puesto .. (f.link or "") .. ";"
	end
	for _, f in ipairs(p.f) do
		local r = f.ranura
		local e = E.puesto[r]
		f.link = e and e.link
		f.nombre = e and e.hueco
		puesto = puesto .. (f.link or "") .. ";"
		local ocupada = r == 17 and not (e and e.link) and E.puesto[16] and E.puesto[16].pieza and E.puesto[16].pieza.hueco == 16
		f:Mostrar(e and e.link and e.id, e and e.calidad)
		-- con un arma de dos manos, la otra mano muestra la misma arma apagada, como en el juego
		if ocupada then f.icono:SetTexture(C_Item.GetItemIconByID(E.puesto[16].id)) end
		f.icono:SetDesaturated(ocupada or false)
		f.icono:SetAlpha(ocupada and 0.5 or 1)
		local L_, hay = E.por[r] or {}, false
		for _, m in ipairs(L_) do if m.facil >= 1 then hay = true end end
		f.flecha:SetShown(hay)
		local mejoran, sig = 0, nil
		for _, m in ipairs(E.luego[r] or {}) do if (m.precio or 0) <= G.R.P.dinero then sig = m break end end -- lo próximo que hoy podrías pagar
		for _, m in ipairs(L_) do if not m.casi or m.tuya then mejoran = mejoran + 1 end end
		f.notas = { mejoran > 0 and "Clic: ver " .. (mejoran == 1 and "la que te mejora." or "las " .. mejoran .. " que te mejoran.") or "Hoy no encontré nada mejor para tu nivel." .. (sig and " Lo próximo, en el nivel " .. G.NivelDe(sig) .. ": " .. sig.p.nombre .. "." or "") }
		if p.ranura == r then f.notas = { "Clic otra vez: volver a todo el equipo." } end
		if ocupada then f.notas = { "Ocupada por tu arma de dos manos." } elseif not f.link then table.insert(f.notas, 1, "Vacío.") end
		f:marcar(p.ranura == r)
	end
	if p.figura.f and p.figura.puesto ~= puesto then
		p.figura.puesto = puesto
		p.figura:Vestir()
	end
	p.todo:SetShown(p.ranura ~= nil)
	local que, F, hoy, efectos, luego = G.PJ.despues and 4 or G.PJ.filtro or 1, {}, 0, 0, 0
	p.t:SetText(p.ranura and "Para " .. (E.puesto[p.ranura] and E.puesto[p.ranura].hueco or ""):lower() or atrasado and "Recalculando..." or que == 4 and "Lo que viene después" or "Lo que más te conviene")
	local e = p.ranura and E.puesto[p.ranura]
	local vacio = p.ranura and not (e and e.id)
	if p.ranura then F, hoy, efectos, luego = delHueco(E, p.ranura)
	elseif que == 1 then F = E.mejores
	else
		local vistas = {}
		local function sumar(m)
			if not vistas[m.p.id] then vistas[m.p.id], F[#F + 1] = true, m end
			return true
		end
		for _, r in ipairs(G.RANURAS) do -- de cada hueco, la primera que pasa el filtro
			local top -- la misma cuenta que en Todo: cuánto mejora y qué tan a mano está
			for _, m in ipairs(que == 4 and E.luego[r] or que ~= 4 and E.por[r] or {}) do
				if (que == 4 and not m.efecto and alcanza(m) or que == 2 and (m.tuya or m.paga) and not m.casi or que == 3 and not m.casi and m.facil >= 0.5) and camino(m) and not vistas[m.p.id] then
					if not top or que ~= 4 and G.Rinde(m) > G.Rinde(top) then top = m end
				end
			end
			if top then sumar(top) end
		end
		G.Motor.ordenar(F, function(x, y) if que == 4 and x.azar ~= y.azar then return y.azar == true end if que == 4 and G.NivelDe(x) ~= G.NivelDe(y) then return G.NivelDe(x) < G.NivelDe(y) end if que == 4 then return x.suma > y.suma end return G.Prioridad(x) > G.Prioridad(y) end)
		if que ~= 4 then G.QuePuedas(F) end
	end
	p.cuando:Nombre(2, "Más adelante" .. (p.ranura and luego > 0 and " (" .. luego .. ")" or ""))
	p.cuando:Poner(G.PJ.despues and 2 or 1)
	-- entre el título y el borde, o el botón que lo comparte
	local ocupa = math.ceil(p.t:GetUnboundedStringWidth()) + 14
	Z.poner(p.dice, D + ocupa, 20, H - ocupa - (p.ranura and p.todo.ancho + 10 or 0), 14)
	p.dice:SetText(not p.ranura and "" or atrasado and "Recalculando..." or que == 4 and ""
		or hoy > 0 and (hoy == 1 and "Una mejora" or hoy .. " mejoras")
		or efectos > 0 and "Valen por su efecto" or vacio and "" or #F > 0 and "Casi igual a lo tuyo" or "")
	-- hay una para tu nivel, pero solo la puede usar quien la fabrica
	local ajena = p.ranura and #(E.efecto[p.ranura] or {}) == 0 and hoy == 0 and E.ajena[p.ranura]
	local dicho = ajena and G.SoloSuya(ajena) or ""
	local seco = p.ranura == 17 and E.puesto[16] and E.puesto[16].pieza and E.puesto[16].pieza.hueco == 16 and "Con un arma de dos manos, este espacio queda vacío."
		or que == 2 and "No hay nada en la subasta para esto que te mejore y puedas pagar. Con \"Todo\" ves misiones, monstruos y vendedores."
		or que == 3 and "Sin ir en grupo no encontré nada. Con \"Todo\" ves también las mazmorras."
		or que == 4 and "No encontré mejoras para más adelante."
		or vacio and (luego > 0 and "Todavía no hay nada para este espacio con tu nivel." or "No encontré nada para este espacio, ni ahora ni más adelante.") or "Con tu nivel, no encontré nada mejor que lo que llevás."
	if que ~= 4 and luego > 0 and p.ranura then
		local s = E.luego[p.ranura][1]
		seco = seco .. "\n\nLo próximo llega en el nivel " .. G.NivelDe(s) .. ". Miralo en \"Más adelante\"."
	end
	p.nada:SetText(#F > 0 and "" or seco .. (dicho ~= "" and "\n\n" .. dicho or ""))
	p.extra:SetText(#F > 0 and #F <= 5 and dicho or "")
	local dice, _, viene
	if F[1] and not F[1].luego then dice, _, viene = G.Espera(F[1]) end -- la de arriba es la que se aconseja: si ella no pide esperar, no se dice
	p.espera:SetShown(viene ~= nil)
	if viene then
		local w, x = p.espera, viene.p
		w.id, w.dice = x.id, dice
		-- si el nombre es largo, se queda con el lugar: cuánto mejora se lee al abrirla
		local nivel = "Nivel " .. G.NivelDe(viene)
		for _, v in ipairs({ nivel .. ", " .. (G.CuantoDe(viene):gsub("^%u", string.lower)), nivel }) do
			w.v:SetText(v)
			w.n.ancho = H - 46 - math.ceil(w.v:GetUnboundedStringWidth())
			w.n:SetWidth(w.n.ancho)
			w.n:SetText("Esperá: |cff" .. (Z.CALIDAD[x.calidad] or Z.TINTA) .. G.Con(x.nombre, x.id) .. "|r")
			if select(2, w.n:GetFont()) >= 12 then break end
		end
	end
	local baja = viene and ALTO_ESPERA or 0
	for k, f in ipairs(p.m) do f:SetPoint("TOPLEFT", D, -(ARRIBA + baja + (k > 1 and ALTO_MEJOR + 6 + (k - 2) * ALTO_FILA or 0))) end
	p.barra.Mover(ARRIBA + baja + ALTO_MEJOR + 6, 5 * ALTO_FILA - 2)
	Z.poner(p.extra, D, ARRIBA + baja + ALTO_MEJOR + 14 + (#F - 1) * ALTO_FILA, H, 46)
	-- la primera no se mueve: la barra pasa las demás
	local desde = p.barra.ajustar(math.max(0, #F - 1), 5)
	-- la barra más larga de la lista. En un espacio, todas contra la misma; entre espacios distintos, cada una contra la suya, hasta el triple
	local tope = 0.01
	for _, m in ipairs(F) do
		local base, rinde = G.Contra(m)
		if not m.efecto then tope = math.max(tope, p.ranura and base + m.suma or 1 + math.min(2, rinde or 0)) end
	end
	for k, f in ipairs(p.m) do
		local lugar = k == 1 and 1 or desde + k
		local m = p.barra.Cabe(k - 1) and F[lugar] or nil
		f:SetShown(m ~= nil)
		if m then
			local x, grande = m.p, k == 1
			f.mejora, f.id = m, x.id
			local v = E.puesto[m.ranura]
			local lleva = v and v.id and C_Item.GetItemIconByID(v.id)
			f.nueva:SetTexture(C_Item.GetItemIconByID(x.id))
			-- lo que llevás hoy; vacío, el dibujo del espacio como en la ventana del personaje
			f.vieja:SetTexture(lleva or "Interface\\PaperDoll\\UI-PaperDoll-Slot-" .. VACIO[m.ranura])
			f.vieja:SetAlpha(lleva and 1 or 0.6)
			Z.nombre(f.n, G.Con(x.nombre, x.id), grande and 20 or 15, grande, 14, 13)
			f.n:SetTextColor(Z.hex((grande and CLARO or Z.CALIDAD)[x.calidad] or grande and "FFFFFF" or Z.TINTA))
			local cuanto, c = G.CuantoDe(m)
			local base, rinde = G.Contra(m)
			-- un anillo, un abalorio o un arma va en dos espacios: si en el otro suma más, se dice, en vez de otra medida para la misma pieza
			local mejor, aca = p.ranura and not m.efecto and not m.luego and G.Mazmorras.Mejora(x.id) or nil, cuanto
			if mejor and mejor.ranura ~= m.ranura and mejor.suma > m.suma and MEJOR_EN[mejor.ranura] and G.CuantoDe(mejor) ~= G.CuantoDe(m) then
				for _, o in ipairs(E.mejores) do if o == m then mejor = nil end end -- la que se aconseja justo para acá
				if mejor then cuanto, c = MEJOR_EN[mejor.ranura], m.casi and "6A6A6A" or "2A6CB8" end
			else mejor = nil end
			local sube = not m.efecto and aca ~= "Casi igual"
			f.cuanto, f.sube, f.rinde = aca, sube, rinde
			-- los números, al pasar el cursor: lo que ganás en verde y lo que perdés en rojo
			local C = G.Cambios(x.st, v and v.st, E.rama.peso)
			for j = #C, 1, -1 do if C[j].n == "rap" and x.st.ap then table.remove(C, j) end end
			local noSabe = not m.efecto and G.NoSabeUsar(x)
			local a = camino(m)
			local espera, corta = G.Espera(m)
			local nivel = m.luego and "Nivel " .. G.NivelDe(m) or nil
			local sale = a.t .. (a.precio and " a " .. G.Plata(a.precio) or "")
			local P, det = origen(m, a, R.P.nivel)
			if m.luego and m.precio > R.P.dinero then sale = sale .. ": te faltan " .. G.Plata(math.ceil((m.precio - R.P.dinero) / 100) * 100) end
			local falta = m.falta and not m.luego and "Te faltan " .. G.Plata(m.falta) .. "." or nil
			if grande then
				local maz = a.maz or a.mision and G.Misiones.Mazmorra(a.mision)
				f.lamina:Arte(maz or "mapa")
				f.med:Poner(C_Item.GetItemIconByID(x.id))
				f.t:SetText((nivel and nivel .. ", " .. cuando(m, R.P.nivel) or "La mejor para vos") .. (p.ranura and "" or " · " .. G.NombreRanura[m.ranura]))
				f.cu:SetTextColor(Z.hex(m.efecto and "7FE0E0" or sube and "7CFF6A" or "D8D0C0"))
				f.raya:Hide()
				local gana = {}
				if not m.efecto then
					f.raya:Poner(base, m.suma, base + m.suma)
					-- lo que ganás y lo que perdés, lo que más pesa primero
					if m.pega and not (m.vacio and m.ranura ~= 17) and math.floor(m.pega * 100 + 0.5) > 0 then gana[1] = "+" .. math.floor(m.pega * 100 + 0.5) .. "% de tu daño total" end
					for j, d in ipairs(C) do if j <= (gana[1] and 2 or 4) then gana[#gana + 1] = "|cff" .. (d.sube and "7CFF6A" or "FF8A7A") .. d.t .. "|r" end end
				end
				Z.mejor(f.gana, table.concat(gana, "  "), table.concat(gana, "  ", 1, math.max(0, #gana - 1)))
				-- un nombre largo va en dos renglones: lo de abajo baja, y nada se tapa
				local dos = f.n.renglones == 2 and f.n:GetStringHeight() > 20
				local b = dos and 3 or 0
				f.t:SetPoint("TOPLEFT", 126, dos and -12 or -13)
				f.n:SetPoint("TOPLEFT", 126, dos and -26 or f.n.renglones and -33 or -28)
				f.raya:SetPoint("TOPLEFT", 126, -58 - b)
				f.gana:SetPoint("TOPLEFT", 126, -73 - (dos and 2 or 0))
				local x1 = m.efecto and 126 or 304
				f.cu.ancho = H - x1 - 10
				f.cu:SetWidth(f.cu.ancho)
				f.cu:SetPoint("TOPLEFT", x1, (m.efecto and -57 or -51) - b) -- centrado con la barra, sin tocar el renglón de abajo
				f.d:SetPoint("TOPLEFT", 126, (m.efecto and -82 or -88) - (dos and 2 or 0))
				f.d1:SetPoint("TOPLEFT", 126, (m.efecto and -101 or -105) - (dos and 1 or 0))
				if not m.efecto and not rinde then cuanto = G.SinTuya(m) end
				f.cu:SetText(cuanto .. (noSabe and "  |cffFFC23A(no sabés usarla)|r" or ""))
				local u = P[#P]
				Z.mejor(f.d, u and u[2] or sale, u and u[2] or a.t)
				local dice = m.casi and not m.tuya and (mejor and "Acá la diferencia es mínima." or "La diferencia es mínima: conservá lo que llevás.") or det or a.d or ""
				if falta then dice = falta .. " " .. dice end
				if not m.luego then espera, corta = nil, nil end -- ya lo dice la franja de arriba
				Z.mejor(f.d1, dice .. (espera and " " .. espera or ""), dice .. (corta and " " .. corta or ""), dice, a.cortos and a.cortos[1], dice:match("^.-[^%d]%.%f[%s]"), "")
				-- el botón lleva a donde se consigue
				f.lleva = u and u[3] or function() L.VerObjeto(x.id) end
				f.boton:SetShown(not m.tuya) -- la que ya está en las bolsas no hay que ir a buscarla
				f.boton:Poner(u and (u[1] == "mision" and "Ver misión" or "Entrar") or "Cómo lograrlo")
			else
				f.c:Poner(cuanto, c)
				f.c:SetShown(m.efecto == true)
				f.raya:Hide()
				if not m.efecto then
					if p.ranura then f.raya:Poner(base, m.suma, tope) elseif rinde then f.raya:Poner(1, math.min(2, rinde), tope) else f.raya:Poner(0, 1, 1) end
				end
				f.mas:SetText(m.efecto and "" or rinde and aca or G.SinTuya(m))
				f.mas:SetTextColor(Z.hex(sube and Z.VERDE or "6A6A6A"))
				f.sabe:SetText(m.efecto and "" or noSabe and "No sabés usarla" or mejor and cuanto or "")
				local function nombrar()
					f.n.ancho = H - 106 - 20 - (f.mas:GetText() ~= "" and math.ceil(f.mas:GetUnboundedStringWidth()) or 0)
					f.n:SetWidth(f.n.ancho)
					Z.nombre(f.n, G.Con(x.nombre, x.id), 15, false, 14, 13)
				end
				nombrar()
				if not rinde and select(2, f.n:GetFont()) < 12 then -- un nombre muy largo: alcanza la barra llena
					f.mas:SetText("")
					nombrar()
				end
				local x0, libre = 106, H - 106 - 8 - (m.efecto and 122 or 84 + (f.sabe:GetText() ~= "" and math.ceil(f.sabe:GetUnboundedStringWidth()) + 8 or 0))
				f.d.ancho = libre
				f.d:SetWidth(libre)
				local antes = nivel and "|cff5E2C94" .. nivel .. "|r   " or ""
				if #P > 0 then
					f.d:SetText(antes)
					if nivel then x0 = x0 + math.ceil(f.d:GetUnboundedStringWidth()) + 4 end
				else Z.mejor(f.d, antes .. sale .. (falta and ". " .. falta or ""), antes .. a.t .. (falta and ". " .. falta or ""), antes .. sale, antes .. a.t, antes .. (a.t:gsub("^(Lo vende %S+) .+", "%1"):gsub("de jugador contra jugador", "JcJ"))) end
				local fin = 106 + libre
				-- con algo para hoy, el renglón se aprieta y entra una línea más
				local hoy, donde
				if not p.ranura and que ~= 4 then hoy, donde = G.HoyPodes(m, function(o) return camino(o) and (que ~= 2 or o.tuya or o.paga) end) end
				f.hoy:SetShown(hoy ~= nil)
				local sube_ = hoy and 8 or 0
				f.n:SetPoint("TOPLEFT", 106, hoy and -1 or -6)
				if hoy and select(2, f.n:GetFont()) > 14 then Z.nombre(f.n, G.Con(x.nombre, x.id), 14, false, 14, 13) end
				f.d:SetPoint("TOPLEFT", 106, -28 + sube_)
				if hoy then
					f.hoy.m = hoy
					local n = "Hoy: |cff" .. (Z.CALIDAD[hoy.p.calidad] or Z.TINTA) .. G.Con(hoy.p.nombre, hoy.p.id) .. "|r"
					Z.mejor(f.hoy.t, n .. (donde ~= "" and ", " .. donde or ""), n)
				end
				-- si las dos no entran con una letra que se lea, queda escrita la misión y el lugar es solo su dibujo
				local a1, a2 = P[1] and f.placas[1]:Mide(P[1][2]), P[2] and f.placas[2]:Mide(P[2][2])
				local entra = fin - x0 - 6
				local sobra = a2 and (a1 + a2 - 50) * 0.92 > entra - 50 and (P[1][1] == "mision" and 2 or 1)
				for j, b in ipairs(f.placas) do
					local q = P[j]
					if q then
						Z.poner(b, x0, 27 - sube_, 100, 16)
						x0 = x0 + b:Poner(q[1], q[2], sobra == j and 20 or sobra == 2 and entra - 20 or P[j + 1] and entra * a1 / (a1 + a2) or fin - x0, q[3]) + 6
					else b:Hide() end
				end
				f.ayuda:SetShown(#P > 0 and G.MuyArriba(m) and fin - x0 > 64)
				if f.ayuda:IsShown() then
					Z.poner(f.ayuda, x0 + 2, 29 - sube_, fin - x0 - 2, 14)
					f.ayuda.ancho = fin - x0 - 2
					Z.mejor(f.ayuda, "Nivel difícil, pedí ayuda", "Pedí ayuda")
				end
			end
			-- al apuntarla: la barra, lo que cambia y un solo aviso, el que más importa
			local arriba, aviso = not p.ranura and que ~= 4 and F[lugar - 1], nil
			local _, _, viene = G.Espera(m)
			if m.luego then aviso = { "candado", "Desde el nivel " .. G.NivelDe(m) }
			elseif noSabe then aviso = { "candado", "No sabés usarla: te la enseña un maestro de armas" }
			elseif viene then aviso = { "reloj", viene.p.nombre .. ", en " .. niveles(G.NivelDe(viene) - R.P.nivel) .. ", es mucho mejor" }
			elseif mejor then aviso = { "ojo", "Rinde más en " .. G.NombreRanura[mejor.ranura]:lower() .. ": " .. G.CuantoDe(mejor):lower() }
			elseif G.MuyArriba(m) then aviso = { "ojo", "Su misión es difícil para tu nivel: pedí ayuda" }
			elseif arriba and arriba.tuya and not m.tuya and m.suma > 1.2 * arriba.suma then aviso = { "ojo", "La de arriba va primero porque ya la tenés" }
			elseif m.efecto then aviso = { "ojo", "Vale por su efecto especial, que no se puede medir" }
			else
				for _, d in ipairs(C) do if d.tope and not aviso then aviso = { "ojo", "Ya llegaste al tope de " .. G.NombreNumero[d.n] .. ": casi no te suma" } end end
				if not aviso and x.efecto == 1 and not x.st.pro then aviso = { "ojo", "Tiene un efecto que no puedo medir: puede ser mejor" } end
				if not aviso and m.pega and G.AvisoHabilidad(x) then aviso = { "ojo", (G.AvisoHabilidad(x):gsub("%.$", "")) } end
			end
			f.pieza = { m = m, C = C, aviso = aviso }
		end
	end
	-- el orden de importancia, para que se entienda con qué se decidió
	local peso, O = E.rama.peso, {}
	for _, g in ipairs(peso.orden or {}) do
		local n = NOMBRE[g[1]] or G.NombreNumero[g[1]]
		if g[2] and (g[2] == "agi" or g[2] == "sta" or g[2] == "int" or g[2] == "spi" or g[2] == "str") then local z = G.NombreNumero[g[2]] n = n .. (z:find("^[Ii]") and " e " or " y ") .. z end
		if g[1] ~= "arm" and #O < 5 then O[#O + 1] = n end
	end
	if not peso.subiendo then -- a nivel 60 los números son otros: el orden sale de ellos
		local N = {}
		for n, v in pairs(peso) do if type(v) == "number" and n ~= "arm" and n ~= "num" and n ~= "sd" and (NOMBRE[n] or G.NombreNumero[n]) then N[#N + 1] = { n, v } end end
		G.Motor.ordenar(N, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
		O = {}
		for k = 1, math.min(5, #N) do O[k] = (NOMBRE[N[k][1]] or G.NombreNumero[N[k][1]]) .. (N[k][1] == "hit" and " (hasta su tope)" or "") end
	end
	if p.ranura and G.PegaCon(peso, p.ranura) then return p.mido:Mostrar(D + H - 21, "Sumo el daño del arma, su velocidad, los atributos y el efecto especial, si se pudo medir, y lo comparo con el arma que llevás. Es una estimación. Marrón es lo que da la tuya; verde, lo que agrega la nueva. Menos de un 10% es casi igual.") end
	p.mido:Mostrar(D + H - 21, (peso.subiendo and "Subiendo de nivel con " or "Con ") .. E.rama.nombre .. ": primero " .. table.concat(O, ", después ", 1, 2) .. (O[3] and ", " .. table.concat(O, ", ", 3) or "") .. ". Si perdés algo importante, las demás mejoras cuentan la mitad. Los efectos especiales no se calculan.\n\nCada pieza se compara con la que llevás en ese espacio. Marrón es lo que da la tuya; verde, lo que agrega la nueva. Menos de un 10% es casi igual.")
end
L.Pagina("Mi personaje", hacer, refrescar)
