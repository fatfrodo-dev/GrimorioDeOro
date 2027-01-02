-- La página "Mazmorras": elegir una, y adentro los jefes a la izquierda y, a la derecha, la portada, el botín, el resumen, las habilidades, el modelo, el mapa o las misiones.
-- Los dibujos son los del diario de aventuras de Blizzard, que vienen con el juego; los planos van con el add-on, en Arte\Planos.
local _, G = ...
local L, X = G.Libro, G.Mazmorras
local Z = L.piezas
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
local imagen, poner, en, sombra = Z.imagen, Z.poner, Z.en, Z.sombra
local EJ, AT = "Interface\\EncounterJournal\\UI-", "Interface\\EncounterJournal\\UI-EncounterJournalTextures"
local TIRA, BLANCO, OBJETIVO = "Interface\\EncounterJournal\\UI-EncounterJournalTextures_Tile", "Interface\\Buttons\\WHITE8X8", "Interface\\TargetingFrame\\UI-TargetingFrame"
local CLARO = "FFD8A0"
local FILAS, PIEZAS_, HECHIZOS_, MISIONES_, FICHAS = 7, 7, 9, 8, 8

-- ---- piezas de dibujo
local function trozo(f, capa, x, y, w, h) return imagen(f, AT, capa, x / 512, (x + w) / 512, y / 1024, (y + h) / 1024) end
local function recorte(t, x, y, w, h) t:SetTexCoord(x / 512, (x + w) / 512, y / 1024, (y + h) / 1024) end
local function grupo(p, nivel)
	local f = CreateFrame("Frame", nil, p)
	f:SetAllPoints(p)
	if nivel then f:SetFrameLevel(p:GetFrameLevel() + nivel) end
	return f
end
local function caja(p, x, y, w, h, tipo)
	local f = CreateFrame(tipo or "Frame", nil, p)
	f:SetPoint("TOPLEFT", x, -y)
	f:SetSize(w, h)
	return f
end
-- una barra del diario en tres trozos: las puntas no se deforman
local function barra(f, w, h, capa, x, y, pw, ph, iz, de)
	local e = h / ph
	local a, b = iz * e, de * e
	return { poner(trozo(f, capa, x, y, iz, ph), 0, 0, a, h), poner(trozo(f, capa, x + iz, y, pw - iz - de, ph), a, 0, w - a - b, h), poner(trozo(f, capa, x + pw - de, y, de, ph), w - b, 0, b, h) }
end
local function verTodos(T, si) for _, t in ipairs(T) do t:SetShown(si) end end
-- encabezado de papel, abierto o cerrado
local ABIERTO = { { 0.8145, 0.9395, 0.3945, 0.4229 }, { 0.3457, 0.4707, 0.4932, 0.5215 }, { 0, 1, 0.2227, 0.2793 } }
local CERRADO = { { 0.8496, 0.9746, 0.4902, 0.5186 }, { 0.7266, 0.8516, 0.5244, 0.5527 }, { 0, 1, 0.3438, 0.4004 } }
local function papel(f, w, h)
	local l = 64 * h / 29
	local c, a, b = imagen(f, TIRA, "BACKGROUND"), imagen(f, AT, "BORDER"), imagen(f, AT, "BORDER")
	function f:Abrir(si)
		local q = si and ABIERTO or CERRADO
		a:SetTexCoord(unpack(q[1]))
		b:SetTexCoord(unpack(q[2]))
		c:SetTexCoord(unpack(q[3]))
	end
	function f:Medir(w2)
		self:SetWidth(w2)
		local l2 = math.min(l, w2 / 2)
		poner(c, l2 / 2, 0, w2 - l2, h)
		poner(a, 0, 0, l2, h)
		poner(b, w2 - l2, 0, l2, h)
	end
	f:Medir(w)
	f:Abrir(false)
end
-- las señales del diario, por lugar en su dibujo
local SENAL = { Tanque = 0, ["Daño"] = 1, Sanador = 2, mortal = 4, importante = 5, i = 6, m = 7, c = 8, v = 9, e = 10, f = 11, b = 13 }
local DICE_SENAL = { i = "Se puede cortar", m = "Es magia", c = "Es una maldición", v = "Es veneno", e = "Es una enfermedad", f = "Se enfurece", b = "Deja sangrando" }
local function ponerSenal(t, cual)
	local k = SENAL[cual]
	local c, r = k % 8, math.floor(k / 8)
	t:SetTexCoord(c / 8, (c + 1) / 8, r / 2, (r + 1) / 2)
end
-- un renglón de papel que se abre: signo, ícono, nombre y hasta cuatro señales
local function doblez(p, x, w, tocar)
	local f = caja(p, x, 0, w, 29, "Button")
	papel(f, w, 29)
	f.signo = en(f, 3, 3, 17, "FFE0A0", "CENTER", 22) -- entero: si no entra, la letra se achica y quedan tres puntos
	f.i = imagen(f, nil, "ARTWORK", 0.07, 0.93, 0.07, 0.93)
	poner(f.i, 26, 4, 20, 20)
	f.t = en(f, 54, 4, 14, CLARO, "LEFT", w - 64)
	f.s = {}
	for k = 1, 4 do f.s[k] = poner(imagen(f, EJ .. "EJ-Icons", "OVERLAY"), w - 8 - k * 26, 2, 25, 25) end
	local luz = imagen(f, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "HIGHLIGHT")
	luz:SetBlendMode("ADD")
	luz:SetAllPoints()
	function f:Poner(y, abierto, icono, t, senas)
		self:ClearAllPoints()
		self:SetPoint("TOPLEFT", x, -y)
		self:Abrir(abierto)
		self.signo:SetText(Z.signo(abierto))
		self.i:SetShown(icono ~= nil)
		if icono then self.i:SetTexture(icono) end
		local q = icono and 54 or 26
		poner(self.t, q, 4, w - q - 10 - #(senas or {}) * 26, 18)
		self.t.ancho = w - q - 10 - #(senas or {}) * 26
		self.t:SetTextColor(Z.hex(abierto and "FFFFFF" or CLARO))
		self.t:SetText(t)
		for k = 1, 4 do
			local s = senas and senas[k]
			self.s[k]:SetShown(s ~= nil)
			if s then ponerSenal(self.s[k], s) end
		end
		self:Show()
	end
	f:SetScript("OnClick", function(self, tecla)
		Z.sonar("elegir")
		tocar(self, tecla)
	end)
	return f
end
-- una pastilla con texto claro que se achica para que entre
local function claro(f, x, y, tam, h, al, w, lineas, titulo) return sombra(en(f, x, y, tam, h, al, w, lineas, titulo)) end

-- ---- la cara de un jefe: la dibuja el juego con el número de su aspecto. Si no lo sabe, el dibujo del diario; si tampoco hay, uno cualquiera.
local function cara(t, j)
	if j.retrato then -- si el juego no conoce ese aspecto, que no quede la cara del que estaba antes
		t:SetTexture(EJ .. "EJ-BOSS-Default")
		t:SetTexCoord(0, 1, 0, 1)
	end
	if j.retrato and SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, t, j.retrato) then return end
	t:SetTexture(EJ .. "EJ-BOSS-" .. (j.foto or "Default"))
	t:SetTexCoord(0.25, 0.75, 0, 1) -- esos dibujos miden 128 por 64, con la cabeza al medio
end
local redonda = Z.redonda
-- el marco de objetivo del juego, según lo duro que es. Va en tres bandas para no traer la barra de vida.
local MARCO = { [0] = "", [1] = "-Elite", [2] = "-Rare-Elite", [3] = "-Elite", [4] = "-Rare" }
local BANDAS_ = { { 0, 22, 137 }, { 22, 68, 147.5 }, { 68, 100, 137 } }
local function retrato(p, x, y, e)
	local f = caja(p, x, y, 104 * e, 100 * e)
	local l = 58 * e
	f.cara = redonda(f, "BACKGROUND")
	poner(f.cara, 55 * e - l / 2, 44.5 * e - l / 2, l, l)
	f.b = {}
	for k, b in ipairs(BANDAS_) do f.b[k] = poner(imagen(f, OBJETIVO, "ARTWORK", 1, b[3] / 256, b[1] / 128, b[2] / 128), -20 * e, b[1] * e, (256 - b[3]) * e, (b[2] - b[1]) * e) end
	f.n = en(f, 35 * e - 15, 65 * e - 7.5, e > 0.8 and 12 or 11, "FFD860", "CENTER", 30)
	f.cal = poner(imagen(f, OBJETIVO .. "-Skull", "OVERLAY"), 35 * e - 8, 65 * e - 8, 16, 16)
	function f:Poner(j)
		cara(self.cara, j)
		for _, t in ipairs(self.b) do t:SetTexture(OBJETIVO .. MARCO[j.rango]) end
		self.cal:SetShown(j.rango == 3)
		self.n:SetText(j.rango == 3 and "" or (j.nivel or 0) == 0 and "" or j.nivel) -- lo que no se sabe no ocupa lugar
	end
	return f
end
local RANGO = { [0] = "", [1] = "", -- élite son casi todos, y ya lo dice el marco de dragón
	 [2] = "Raro de élite", [3] = "Jefe de banda", [4] = "Raro" }
local function comoEs(j)
	local t = RANGO[j.rango]
	if j.parte then t = t .. (t ~= "" and ". " or "") .. j.parte end
	return t ~= "" and t .. "." or ""
end

-- ---- la lámina de cada mazmorra. Las viejas usan las del diario; las nuevas, su pantalla de carga; si no hay ninguna, la de todos.
local ONYXIA = { DUNGEONBUTTON = "Onyxia", LOREBG = "OnxyiasLair", BACKGROUND = "OnyxiasLair" }
local function marco9(p, w, h)
	local f = caja(p, 0, 0, w, h)
	local X9, Y9 = { { 1, 48 }, { 49, 78 }, { 127, 48 } }, { { 439, 47 }, { 486, 2 }, { 488, 47 } }
	local PX, PY = { { 0, 62 }, { 62, w - 124 }, { w - 62, 62 } }, { { 0, 62 }, { 62, h - 124 }, { h - 62, 62 } }
	for a = 1, 3 do
		for b = 1, 3 do poner(trozo(f, "ARTWORK", X9[a][1], Y9[b][1], X9[a][2], Y9[b][2]), PX[a][1], PY[b][1], PX[a][2], PY[b][2]) end
	end
	return f
end
-- las que todavía no tienen dibujo propio comparten uno: un color las separa. No salen del juego: los elegimos nosotros
local TINTES = { ["Ciudad Sumergida"] = { 0.38, 0.88, 1 }, ["Bastión Krol'dok"] = { 1, 0.6, 0.3 }, ["Prisión de Alcaz"] = { 0.86, 0.95, 0.5 }, ["Cavernas del Túmulo (banda)"] = { 0.78, 0.6, 1 },
	["Bastión Faucenegra"] = { 0.5, 0.95, 0.5 }, ["Bancal del Creador"] = { 1, 0.86, 0.5 } }
-- y detrás de sus criaturas, el dibujo de una parecida
local PRESTADO = { ["Ciudad Sumergida"] = "SunkenTemple", ["Bastión Krol'dok"] = "BlackrockDepths", ["Prisión de Alcaz"] = "TheStockade", ["Cavernas del Túmulo (banda)"] = "WailingCaverns",
	["Bastión Faucenegra"] = "Maraudon", ["Bancal del Creador"] = "Uldaman" }
-- ese dibujo es muy oscuro para teñirlo: va dos veces más encima de sí mismo, sumando luz
local function aclarar(t, c, archivo)
	if not t.luces then
		if not c then return end
		local capa, sub = t:GetDrawLayer()
		t.luces = {}
		for k = 1, 2 do
			local l = t:GetParent():CreateTexture(nil, capa, nil, (sub or 0) + k)
			l:SetBlendMode("ADD")
			l:SetAllPoints(t)
			l:SetDesaturated(true)
			t.luces[k] = l
		end
	end
	for k, l in ipairs(t.luces) do
		l:SetShown(c ~= nil)
		if c then
			l:SetTexture(archivo)
			l:SetVertexColor(c[1], c[2], c[3], k == 1 and 0.8 or 0.35)
		end
	end
end
local function recorte(t, a, b, c, d)
	t.uv = { a, b, c, d }
	t:SetTexCoord(a, b, c, d)
	for _, l in ipairs(t.luces or {}) do l:SetTexCoord(a, b, c, d) end
end
-- el mismo dibujo, visto un poco más de cerca y sin salirse de su lugar
local function acercar(t, e)
	local q = t.uv
	if not q then return end
	local x, y, w, h = (q[1] + q[2]) / 2, (q[3] + q[4]) / 2, (q[2] - q[1]) / 2 / e, (q[4] - q[3]) / 2 / e
	for _, l in ipairs({ t, unpack(t.luces or {}) }) do l:SetTexCoord(x - w, x + w, y - h, y + h) end
end
local function lamina(t, m, cual, w, h)
	local c = not (m.carga or m.arte) and TINTES[m.z]
	t:SetDesaturated(c and true or false)
	if c then t:SetVertexColor(c[1], c[2], c[3]) else t:SetVertexColor(1, 1, 1) end
	if m.carga then
		aclarar(t)
		t:SetTexture(m.carga[1])
		local u0, u1, v0, v1 = m.carga[3], m.carga[4], m.carga[5], m.carga[6]
		-- se recorta alrededor de lo más lindo, sin deformar
		local ancho = (v1 - v0) * w / h / m.carga[7]
		if ancho > u1 - u0 then -- muy apaisado: entra todo el ancho y se recorta el alto
			local medio, alto = (v0 + v1) / 2, (v1 - v0) * (u1 - u0) / ancho
			ancho, v0, v1 = u1 - u0, medio - alto / 2, medio + alto / 2
		end
		local a = math.max(u0, math.min(u1 - ancho, m.carga[2] - ancho / 2))
		return recorte(t, a, a + ancho, v0, v1)
	end
	local arte = m.arte == "Onyxia" and ONYXIA[cual] or m.arte or "Default"
	-- la lámina grande sin dibujo propio es un signo de pregunta rojo del juego: va la de una parecida, con su color
	if arte == "Default" and cual == "LOREBG" and PRESTADO[m.z] then arte = PRESTADO[m.z] c = nil end
	t:SetTexture(EJ .. "EJ-" .. cual .. "-" .. arte)
	aclarar(t, w > 40 and c or nil, EJ .. "EJ-" .. cual .. "-" .. arte)
	if cual == "DUNGEONBUTTON" then recorte(t, 0, 0.6836, 0.03, 0.66)
	elseif cual == "LOREBG" then recorte(t, 0, 0.7617, 0, 0.6445)
	else recorte(t, 0, 0.7695, 0, 0.8301) end
end

-- El juego tarda un instante en leer un dibujo la primera vez, y mientras tanto el cuadro se ve vacío. Se le piden todos antes de llegar a la hoja.
local pedidas
function X.Precargar()
	if pedidas then return end
	pedidas = CreateFrame("Frame", nil, UIParent)
	pedidas:SetSize(1, 1)
	pedidas:SetPoint("BOTTOMLEFT")
	pedidas:SetAlpha(0.01)
	for _, m in ipairs(G.Maz) do lamina(poner(pedidas:CreateTexture(), 0, 0, 1, 1), m, "DUNGEONBUTTON", 1, 1) end
end

X.Acercar = acercar
-- una tira apaisada de esa lámina, para Inicio y para las láminas de otras hojas
function X.Tira(t, m, w, h)
	lamina(t, m, "LOREBG", w, h)
	if m.carga then return end
	-- solo la pintura, sin su borde: entre 0.062 y 0.702 a lo ancho, y entre 0.08 y 0.572 a lo alto
	local ancho, alto = 0.64, 0.64 * 1.1 * h / w
	if alto > 0.492 then ancho, alto = 0.64 * 0.492 / alto, 0.492 end
	local y = math.min(0.2, 0.572 - alto)
	recorte(t, 0.382 - ancho / 2, 0.382 + ancho / 2, y, y + alto)
end

-- ---- el mapa de un piso: 1002 por 668, en dos dibujos. Van con el add-on (Arte\Planos) porque el juego en español no trae los suyos.
local PLANOS = "Interface\\AddOns\\GrimorioDeOro\\Arte\\Planos\\"
local MAXIMO = 4
-- los "+" y "−" del modelo 3D (los mapas y planos se acercan solo con la rueda). alTocar(1) acerca, alTocar(-1) aleja.
local function masYMenos(f, alTocar, que, arrastrar)
	local function redondo(cual, d)
		local b = Z.botonImagen(f, 0, 0, 28, "Interface\\Minimap\\UI-Minimap-Zoom" .. cual .. "Button", function()
			Z.sonar("boton")
			alTocar(d)
		end, "Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
		b:SetFrameLevel(f:GetFrameLevel() + 8)
		-- este juego no trae el "+" apretado ni el apagado: se hunde un poco, y apagado va en gris
		function b:Activar(si)
			self.i:SetDesaturated(not si)
			self.i:SetAlpha(si and 1 or 0.55)
			self:EnableMouse(si)
			if not si then self:Apretar(false) end
		end
		function b:Apretar(si)
			self.i:ClearAllPoints()
			self.i:SetPoint("TOPLEFT", si and 1 or 0, si and -1 or 0)
			self.i:SetPoint("BOTTOMRIGHT", si and 1 or 0, si and -1 or 0)
		end
		Z.ayuda(b, (d > 0 and "Acercar " or "Alejar ") .. que, "También con la rueda del ratón. " .. arrastrar)
		return b
	end
	return redondo("In", 1), redondo("Out", -1)
end
local function mapa(p, x, y, w)
	local e = w / 1002
	local f = caja(p, x, y, w, 668 * e)
	f.c, f.p, f.cerca, f.mx, f.my = {}, {}, 1, 0, 0
	-- el dibujo va en su propio marco, que crece y se corre; lo que se sale del plano se recorta
	f:SetClipsChildren(true)
	local d = CreateFrame("Frame", nil, f)
	d:SetFrameLevel(f:GetFrameLevel() + 1)
	f.d = d
	f.c[1] = imagen(d, nil, "BACKGROUND", 0, 1002 / 1024, 0, 1)
	f.c[2] = imagen(d, nil, "BACKGROUND", 0, 1002 / 1024, 0, 156 / 256)
	-- si el juego no pudo abrir el dibujo, se dice acá en vez de dejar la hoja vacía
	f.sin = en(d, 20, 200 * e, 15, Z.TINTA, "CENTER", w - 40, 4)
	f.sin:SetText("No pude mostrar el plano de esta parte. Las caras de los jefes están en su lugar. Probá cerrar el juego del todo y volver a abrirlo.")
	-- la rueda acerca hacia donde está el mouse, hasta cuatro veces; arrastrando se mueve. Igual que el modelo.
	function f:Acomodar()
		local z, A = self.cerca, 668 * e
		self.mx = math.max(0, math.min(w * (z - 1), self.mx))
		self.my = math.max(0, math.min(A * (z - 1), self.my))
		d:ClearAllPoints()
		d:SetPoint("TOPLEFT", -self.mx, self.my)
		d:SetSize(w * z, A * z)
		poner(self.c[1], 0, 0, w * z, 512 * e * z)
		poner(self.c[2], 0, 512 * e * z, w * z, 156 * e * z)
	end
	local function cursor()
		local cx, cy = GetCursorPosition()
		local s = f:GetEffectiveScale()
		return cx / s, cy / s
	end
	f:EnableMouse(true)
	f:EnableMouseWheel(true)
	-- cx, cy: el lugar que queda quieto. Sin eso, el medio. "meta" es adonde va; "cerca", por dónde anda.
	function f:Acercar(k, cx, cy)
		local z = math.max(1, math.min(MAXIMO, self.meta * (k > 0 and 1.25 or 0.8)))
		if z < 1.05 then z = 1 end
		if z == self.meta then return end
		self.meta = z
		cx, cy = cx or w / 2, cy or 334 * e
		local de = self.cerca
		local px, py = (self.mx + cx) / de, (self.my + cy) / de
		G.Animar.Ir(self, 0.35, function(t)
			self.cerca = de * (z / de) ^ t
			if t == 1 then self.cerca = z end
			self.mx, self.my = px * self.cerca - cx, py * self.cerca - cy
			self:Acomodar()
			if self.m then self:Ubicar() end
		end)
	end
	-- un mismo giro puede llegar por el plano y por la página: cuenta una vez
	function f:Rueda(k)
		if not self:GetLeft() or self.giro == GetTime() then return end
		self.giro = GetTime()
		local cx, cy = cursor()
		self:Acercar(k, cx - self:GetLeft(), self:GetTop() - cy)
	end
	f:SetScript("OnMouseWheel", f.Rueda)
	function f:Soltar() self:SetScript("OnUpdate", nil) end
	function f:Agarrar()
		G.Animar.Cortar(self) -- si se estaba acercando, queda donde lo agarraste
		self.meta = self.cerca
		local ax, ay = cursor()
		local ix, iy = ax, ay
		self.movido = nil
		self:SetScript("OnUpdate", function(s)
			local x, y = cursor()
			-- hasta que no se corre un poco, es un clic
			if not s.movido and math.abs(x - ix) + math.abs(y - iy) < 5 then return end
			s.movido = true
			s.mx, s.my = s.mx - (x - ax), s.my + (y - ay)
			ax, ay = x, y
			s:Acomodar()
			if s.m then s:Ubicar() end
		end)
	end
	f:SetScript("OnMouseDown", f.Agarrar)
	f:SetScript("OnMouseUp", f.Soltar)
	f:SetScript("OnHide", f.Soltar)
	f.meta = 1
	f:Acomodar()
	function f:Poner(m, piso)
		-- otro plano empieza entero
		if m ~= self.m or piso ~= self.piso then
			G.Animar.Cortar(self)
			self.m, self.piso, self.cerca, self.meta, self.mx, self.my = m, piso, 1, 1, 0, 0
			self:Acomodar()
		end
		local bien = true
		for k, t in ipairs(self.c) do if t:SetTexture(PLANOS .. m.mapa[1] .. piso .. "_" .. k .. ".blp") == false then bien = false end end
		self.sin:SetShown(not bien)
		return bien
	end
	return f
end
-- los jefes de ese piso, cada uno con su cara en un aro
local function alfileres(f, lado, tocar)
	for k = 1, 16 do
		local b = CreateFrame("Button", nil, f.d)
		b:SetSize(lado, lado)
		b:SetFrameLevel(f:GetFrameLevel() + 3)
		b.cara = redonda(b, "BACKGROUND")
		poner(b.cara, lado * 0.19, lado * 0.19, lado * 0.62, lado * 0.62)
		trozo(b, "ARTWORK", 328, 162, 50, 50):SetAllPoints()
		b.sel = trozo(b, "OVERLAY", 432, 105, 50, 50)
		b.sel:SetAllPoints()
		b.sel:SetBlendMode("ADD")
		local luz = trozo(b, "HIGHLIGHT", 432, 105, 50, 50)
		luz:SetAllPoints()
		luz:SetBlendMode("ADD")
		local e = CreateFrame("Frame", nil, f.d)
		e:SetFrameLevel(f:GetFrameLevel() + 5)
		Z.tresTramos(e, "Interface\\AddOns\\GrimorioDeOro\\Arte\\FondoNombre.tga", "BACKGROUND", 0, 1, 0, 1, 0.094, 6)
		e.t = Z.sombra(Z.texto(e, 11, "FFF3D8", "CENTER", 200))
		e.t:SetPoint("CENTER", 0, 0.5)
		function e:Poner(t)
			self.t:SetWidth(200)
			self.t:SetText(t)
			self.ancho = math.ceil(self.t:GetUnboundedStringWidth()) + 14
			self.t:SetWidth(self.ancho - 4)
			self:SetSize(self.ancho, 16)
		end
		e:Hide()
		b.nombre = e
		b:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT(self.jefe.nombre)
			G.CL((comoEs(self.jefe) .. " Clic: verlo."):gsub("^ ", ""), 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:SetScript("OnMouseDown", function() f:Agarrar() end)
		b:SetScript("OnMouseUp", function() f:Soltar() end)
		b:SetScript("OnClick", function(self) if not f.movido then tocar(self.jefe) end end)
		f.p[k] = b
	end
	-- dónde va cada cara, y su nombre: aparece de a poco al acercarse, abajo de la cara o arriba si no entra
	function f:Ubicar()
		local W, A = self:GetWidth() * self.cerca, self:GetHeight() * self.cerca
		local nombres = math.max(0, math.min(1, (self.cerca - 1.3) / 0.4))
		local puestos, N = {}, {}
		for n, b in ipairs(self.p) do
			local j = b:IsShown() and b.jefe
			if not j then break end
			-- los que están pegados se separan para poder tocarlos
			local x, y = j.x * W, j.y * A
			for _ = 1, 12 do
				local choca
				for _, q in ipairs(puestos) do
					local dx, dy = x - q[1], y - q[2]
					local d = math.sqrt(dx * dx + dy * dy)
					local quiero = lado * 0.8
					if d < quiero then
						if d < 1 then dx, dy, d = 1, 0.3, 1.05 end
						x, y, choca = q[1] + dx / d * quiero * 1.02, q[2] + dy / d * quiero * 1.02, true
					end
				end
				if not choca then break end
			end
			x, y = math.max(lado / 2, math.min(W - lado / 2, x)), math.max(lado / 2, math.min(A - lado / 2, y))
			puestos[n] = { x, y }
			b:ClearAllPoints()
			b:SetPoint("CENTER", self.d, "TOPLEFT", x, -y)
		end
		local w, alto = self:GetWidth(), self:GetHeight()
		for n, q in ipairs(puestos) do
			local e = self.p[n].nombre
			local w2, entra = e.ancho / 2, nil
			local px, py = q[1] - self.mx, q[2] - self.my
			-- solo los de las caras a la vista, y siempre enteros: no los corta el borde
			if nombres > 0 and px > 0 and px < w and py > 0 and py < alto then
				local x = self.mx + math.max(w2 + 2, math.min(w - w2 - 2, px))
				for _, y in ipairs({ q[2] + lado * 0.42 + 8, q[2] - lado * 0.42 - 8 }) do
					local bien = y - self.my > 9 and y - self.my < alto - 9
					for k, o in ipairs(puestos) do if k ~= n and math.abs(x - o[1]) < w2 + lado * 0.3 and math.abs(y - o[2]) < 8 + lado * 0.3 then bien = false end end
					for _, o in ipairs(N) do if math.abs(x - o[1]) < w2 + o[3] and math.abs(y - o[2]) < 16 then bien = false end end
					if bien then
						entra = true
						N[#N + 1] = { x, y, w2 }
						e:ClearAllPoints()
						e:SetPoint("CENTER", self.d, "TOPLEFT", x, -y)
						break
					end
				end
			end
			e:SetShown(entra or false)
			e:SetAlpha(nombres)
		end
		for n = #puestos + 1, #self.p do self.p[n].nombre:Hide() end
	end
	function f:Jefes(m, piso, elegido)
		local n = 0
		self.elegido = elegido
		for _, j in ipairs(X.Jefes(m)) do
			if j.piso == piso and n < #self.p then
				n = n + 1
				local b = self.p[n]
				b.jefe = j
				cara(b.cara, j)
				b.sel:SetShown(j == elegido)
				b.nombre:Poner(j.nombre)
				b:Show()
			end
		end
		for k = n + 1, #self.p do self.p[k]:Hide() end
		self:Ubicar()
		return n
	end
end

-- ---- lo que se está mirando
local V = { que = "elegir" } -- que: elegir, resultados o adentro; bandas; m mazmorra; j jefe; hoja: portada, botin, resumen, habilidades, modelo, mapa, misiones
L.VistaMazmorras = V
local VISTAS = { "resumen", "botin", "habilidades", "modelo", "mapa", "misiones" }
local hayModelo = true -- si el juego no sabe dibujar a un jefe, esa marca se apaga para él
local sinModelo = {}
local function tiene(v)
	local m, j = V.m, V.j
	if v == "resumen" then return j == nil or #X.Hechizos(j) > 0 end
	if v == "botin" then
		if not j then return #X.Botin(m) > 0 end
		for _, b in ipairs(X.Botin(m)) do if b.jefe == j then return true end end
		return false
	end
	if v == "habilidades" then return j ~= nil and #X.Hechizos(j) > 0 end
	if v == "modelo" then return j ~= nil and hayModelo and not sinModelo[j] end
	if v == "mapa" then return m.mapa ~= nil end
	return #X.Misiones(m) > 0
end
X.Tiene = tiene -- para la autoprueba
-- Si la marca elegida no tiene nada para esto, se pasa a la primera que sí
local function acomodarVista()
	if not tiene(V.hoja or "resumen") then
		V.hoja = nil
		for _, v in ipairs(VISTAS) do if tiene(v) then V.hoja = v break end end
	end
	V.hoja = V.hoja or "resumen"
end
local function recordar() if G.PJ then G.PJ.mazmorra = V.m and { z = V.m.z, j = V.j and V.j.k } or nil end end
-- Mazmorras y Bandas son dos hojas del libro, armadas igual. Cada una se acuerda de lo que estabas mirando; V es siempre lo de la que está abierta.
local pag
local HOJAS, guardado = {}, { [false] = { que = "elegir" }, [true] = { que = "elegir" } }
local function nombreDe(bandas) return bandas and "Bandas" or "Mazmorras" end
local function seccion(bandas)
	bandas = bandas and true or false
	local antes = V.bandas and true or false
	if antes ~= bandas then
		local clase, papel = V.clase, V.papel -- los filtros valen para las dos
		local T = {}
		for k, v in pairs(V) do T[k] = v end
		guardado[antes] = T
		wipe(V)
		for k, v in pairs(guardado[bandas]) do V[k] = v end
		V.clase, V.papel, V.bandas = clase, papel, bandas or nil
	end
	pag = HOJAS[bandas]
end
-- en cuál se abre la pestaña: donde estabas, o la banda en la que estás parado
function L.HojaDeMazmorras()
	local aca = not (V.visto or guardado[true].visto) and X.Aca()
	return nombreDe(V.bandas or aca and aca.banda)
end
local function alEmpezar(que) -- las listas vuelven arriba
	if not pag then return end
	if que ~= "botin" then pag.bBotin.n = 1 end
	if que ~= "hechizos" then pag.bHechizos.n = 1 end
	pag.bMisiones.n = 1
end
local function abrirMazmorra(m, j, hoja)
	V.que, V.m, V.j, V.hoja, V.piso, V.marcada, V.mision = "adentro", m, j, hoja or V.hoja or "resumen", nil, nil, nil
	if j and j.piso then V.piso = j.piso end
	acomodarVista()
	recordar()
	alEmpezar()
	if pag then
		-- que el jefe elegido se vea en la lista
		local n = j and j.k or 1
		if n < pag.bJefes.n or n > pag.bJefes.n + FILAS - 1 then pag.bJefes.n = math.max(1, n - 3) end
	end
end
local function verJefe(j)
	if V.j == j then return end
	if not G.DB.sinSonido then Z.sonar("hoja") end
	abrirMazmorra(j.maz, j, V.j and V.hoja or (V.hoja == "botin" or V.hoja == "mapa") and V.hoja or "resumen")
	L.Refrescar()
end
local function verPortada()
	if V.j == nil and V.hoja == "resumen" then return end
	Z.sonar("hoja")
	abrirMazmorra(V.m, nil, "resumen")
	L.Refrescar()
end
local function verLista()
	V.que = "elegir"
	Z.sonar("hoja")
	L.Refrescar()
end
-- si estabas mirando una mazmorra, se vuelve ahí. lista: se va derecho a la lista
function L.VerMazmorras(bandas, lista)
	seccion(bandas)
	if lista and pag and pag.bA then pag.bA.n, pag.bB.n = 1, 1 end
	if lista or not (V.m and V.que == "adentro" and (V.m.banda or false) == (bandas or false)) then V.que = "elegir" end
	L.Ir(nombreDe(bandas))
end
-- desde otra parte del libro o del juego. id: la pieza que se resalta
function L.VerMazmorra(m, j, hoja, id, mision)
	m = type(m) == "string" and X.De(m) or m
	if not m then return false end
	seccion(m.banda)
	abrirMazmorra(m, j, hoja or "resumen")
	if mision then V.mision = mision end
	if id then
		V.marcada, V.parte = id, nil
		local p = G.Pieza(id)
		V.clase = (not p or not X.Sirve(p, select(2, UnitClass("player")))) and "todas" or nil
	end
	if L.Abierto() then L.Ir(nombreDe(m.banda)) else L.Abrir(nombreDe(m.banda)) end
	return true
end

-- ---- el botín que se muestra
local ORDENCLASES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local CLASE = { WARRIOR = "Guerrero", PALADIN = "Paladín", HUNTER = "Cazador", ROGUE = "Pícaro", PRIEST = "Sacerdote", SHAMAN = "Chamán", MAGE = "Mago", WARLOCK = "Brujo", DRUID = "Druida" }
local PARTES = { { "Cualquier parte" }, { "Cabeza", 1 }, { "Cuello", 2 }, { "Hombros", 3 }, { "Capa", 15 }, { "Pecho", 5 }, { "Muñecas", 9 }, { "Manos", 10 }, { "Cintura", 6 }, { "Piernas", 7 }, { "Pies", 8 }, { "Anillos", 11 }, { "Abalorios", 12 }, { "Armas", "armas" }, { "Escudos y mano izquierda", "izquierda" }, { "Recetas", "recetas" } }
-- de qué parte es una pieza, con los mismos números de arriba
local function parteDe(p)
	local h = p.hueco
	if h == 16 or h == 161 or h == 162 or h == 18 then return "armas" end
	if h == 172 or h == 171 or h == 17 or h == 14 or h == 23 then return "izquierda" end
	return h
end
-- ¿la puede usar esa clase, ahora o más adelante?
function X.Sirve(p, clase)
	local C = G.Clases[clase]
	if not C then return true end
	-- piezas de una sola clase: para la tuya manda el juego; para las demás, lo que se sabe de Classic
	local de = G.ClaseSupuesta[p.id]
	if clase == select(2, UnitClass("player")) then
		if G.Juego.OtraClase(p.id) then return false end
	elseif de and not (" " .. de .. " "):find(" " .. clase .. " ", 1, true) then return false end
	local si, desde = G.PuedeUsar(p, C, clase, 60)
	return si or desde ~= nil and desde <= 60
end
local NOMBRE_HUECO
local function comoSeUsa(p)
	NOMBRE_HUECO = NOMBRE_HUECO or { [1] = "Cabeza", [2] = "Cuello", [3] = "Hombros", [15] = "Capa", [5] = "Pecho", [9] = "Muñecas", [10] = "Manos", [6] = "Cintura", [7] = "Piernas", [8] = "Pies", [11] = "Anillo", [12] = "Abalorio", [13] = "Abalorio", [16] = "Dos manos", [161] = "Una mano", [162] = "Una mano", [18] = "A distancia", [172] = "Mano izquierda", [171] = "Mano izquierda", [17] = "Mano izquierda", [181] = "Reliquia" }
	local arma = { e1 = "Espada de una mano", h1 = "Hacha de una mano", m1 = "Maza de una mano", da = "Daga", pu = "Arma de puño", e2 = "Espada de dos manos", h2 = "Hacha de dos manos", m2 = "Maza de dos manos", ba = "Bastón", as = "Arma de asta", ar = "Arco", fu = "Arma de fuego", bl = "Ballesta", va = "Varita", ro = "Arrojadiza" }
	local armadura = { ["1"] = "Tela", ["2"] = "Cuero", ["3"] = "Malla", ["4"] = "Placas", ["6"] = "Escudo" }
	local h, t = NOMBRE_HUECO[p.hueco], armadura[tostring(p.tipo)]
	if arma[p.tipo] then return arma[p.tipo] end
	if t == "Escudo" then return t end
	return (h or "") .. (t and h and p.hueco ~= 15 and ". " .. t or "")
end
X.ComoSeUsa = comoSeUsa
local function botin()
	local E, nivel = G.R and G.R.equipo, UnitLevel("player") or 1
	local clase = V.clase or select(2, UnitClass("player"))
	local mia = clase == select(2, UnitClass("player"))
	local T, vista = {}, {}
	for _, b in ipairs(X.Botin(V.m)) do
		if (not V.j or b.jefe == V.j) and not vista[b.id] then
			local p = not b.receta and G.Pieza(b.id) or nil
			local va
			if b.receta then va = V.parte == nil or V.parte == "recetas"
			elseif p then va = (clase == "todas" or X.Sirve(p, clase)) and (V.parte == nil or parteDe(p) == V.parte or V.parte == 12 and p.hueco == 13) end
			if va then
				vista[b.id] = true
				local o = { b = b, p = p, id = b.id }
				local m, l = nil, nil
				if p and mia then m, l = X.Mejora(b.id, V.m) end
				if m and E then
					o.dice, o.color = G.CuantoDe(m, E)
					o.orden, o.vale, o.m = 1, m.suma or 0, m -- la que más suma, primero: el mismo orden que en el Resumen
					if m.tuya then o.dice, o.color, o.orden, o.m = "Ya la tenés", "6A6A6A", 4, nil
					else o.mide = m end
					if m.tuya then -- ya está dicho
					elseif m.chica then o.orden, o.m, o.poco = 3.5, nil, true end
				elseif l then o.dice, o.color, o.orden, o.vale = "Te mejora al " .. l.nivel, "2A6CB8", 4.5, -l.nivel
				elseif p and p.req > nivel then o.dice, o.color, o.orden, o.vale = "Pide nivel " .. p.req, "8F2A1A", 5, -p.req
				else o.orden, o.vale = b.receta and 6 or 4, p and p.ilvl or 0 end
				if b.comun then o.orden, o.comun = o.orden + 10, true end
				T[#T + 1] = o
			end
		end
	end
	G.Motor.ordenar(T, function(a, b)
		if a.orden ~= b.orden then return a.orden < b.orden end
		if a.vale ~= b.vale then return a.vale > b.vale end
		return a.id < b.id
	end)
	for k, o in ipairs(T) do
		if o.comun then table.insert(T, k, { titulo = k == 1 and "Botín común: lo sueltan muchas criaturas" or "También puede soltar botín común" }) break end
	end
	return T
end

-- ---- armar la página
local function ficha(p, x0, k)
	local f = caja(p, x0 + ((k - 1) % 2) * 228, 72 + math.floor((k - 1) / 2) * 109, 222, 106, "Button")
	f.i = poner(f:CreateTexture(nil, "BACKGROUND"), 4, 4, 214, 98)
	f.velo = poner(imagen(f, BLANCO, "BORDER"), 4, 4, 214, 98)
	f.velo:SetVertexColor(0, 0, 0, 0.4)
	poner(trozo(f, "ARTWORK", 1, 439, 174, 96), 0, 0, 222, 106)
	-- al apuntarla, el dibujo se acerca apenas y el marco se pone dorado
	local luz = imagen(f, Z.ARTE .. "LuzTarjeta.tga", "OVERLAY")
	luz:SetPoint("CENTER")
	luz:SetSize(222 * 1.085, 106 * 1.223)
	luz:SetBlendMode("ADD")
	luz:SetAlpha(0)
	local cerca = 0
	local function mirar(v)
		cerca = v
		acercar(f.i, 1 + 0.07 * v)
		luz:SetAlpha(v)
	end
	local function ir(meta)
		local desde = cerca
		if desde ~= meta then G.Animar.Ir(f, 0.25, function(q) mirar(desde + (meta - desde) * q) end, G.Animar.suave) end
	end
	f:SetScript("OnEnter", function(self)
		ir(1)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(self.maz.nombre)
		G.CL(self.que, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function()
		ir(0)
		GameTooltip:Hide()
	end)
	f:HookScript("OnHide", function()
		G.Animar.Cortar(f)
		mirar(0)
	end)
	f.t = claro(f, 8, 13, 15, "FFFFFF", "CENTER", 206, 2)
	f.n = claro(f, 12, 84, 12, "FFD860", "LEFT", 100)
	f.c = Z.etiqueta(f, 122, 78, 90, 21, 11, true)
	f.c:EnableMouse(false)
	f:SetScript("OnClick", function(self)
		abrirMazmorra(self.maz, nil, "resumen")
		Z.sonar("hoja")
		L.Refrescar()
	end)
	function f:Poner(m, nivel)
		self:SetShown(m ~= nil)
		if not m then return end
		self.maz = m
		lamina(self.i, m, "DUNGEONBUTTON", 214, 98)
		acercar(self.i, 1 + 0.07 * cerca)
		local dif, ajena = not m.banda and m.niv[1] > nivel, X.Ajena(m)
		self.velo:SetShown(dif or ajena ~= nil)
		self.t:SetText(m.nombre)
		self.n:SetText(m.banda and "Nivel 60" or m.niv[1] .. " a " .. m.niv[2])
		self.n:SetTextColor(Z.hex(ajena and "B8B8B8" or dif and "FF9A70" or "FFD860"))
		local n = X.Cuantas(m)
		self.c:SetShown(n > 0 or ajena ~= nil)
		if ajena then self.c:Poner("De " .. ajena, "6A6A6A") elseif n > 0 then self.c:Poner(n == 1 and "1 mejora" or n .. " mejoras", "2F8A36") end
		self.que = m.en .. ". " .. (ajena and "Está dentro de una ciudad de " .. ajena .. ": te van a atacar al llegar. No la cuento entre tus mejoras." or n > 0 and "Acá podés mejorar " .. (n == 1 and "un espacio" or n .. " espacios") .. " de tu equipo." or "Hoy ninguna pieza de acá te mejora de forma clara.")
	end
	return f
end
local function hacerElegir(p)
	local g = grupo(p)
	p.gElegir = g
	p.tElegir = Z.titulo(g, M, "Mazmorras")
	p.dA, p.dB = en(g, M, 50, 12, Z.SUAVE, "LEFT", H), en(g, D, 50, 12, Z.SUAVE, "LEFT", H)
	p.fA, p.fB = {}, {}
	for k = 1, FICHAS + 2 do p.fA[k] = ficha(g, M, k) end
	p.bA = Z.bajar(g, M + H + 4, 72, 433, function() L.Refrescar() end)
	p.bA.ancho = 2
	p.bA.Fluida(109, p.fA)
	p.gB = grupo(g)
	p.tB = Z.titulo(p.gB, D, "Más adelante")
	p.cerradas = {}
	for k = 1, 8 do p.cerradas[k] = en(p.gB, D + 6, 78 + (k - 1) * 26, 15, Z.TINTA, "LEFT", H - 12) end
	for k = 1, FICHAS + 2 do p.fB[k] = ficha(p.gB, D, k) end
	p.bB = Z.bajar(p.gB, D + H + 4, 72, 433, function() L.Refrescar() end)
	p.bB.ancho = 2
	p.bB.Fluida(109, p.fB)
end
-- los resultados de la búsqueda, en la hoja derecha
local function hacerResultados(p)
	local g = grupo(p)
	p.gResultados = g
	Z.titulo(g, D, "Resultados")
	p.dR = en(g, D, 50, 12, Z.SUAVE, "LEFT", H)
	p.r = {}
	for k = 1, FILAS + 1 do -- el último entra solo mientras la lista corre
		local f = caja(g, D, 74 + (k - 1) * 58, H, 54, "Button")
		barra(f, H, 54, "BORDER", 1, 633, 321, 45, 46, 70)
		f.i = poner(redonda(f, "BACKGROUND"), 3, 3, 48, 48)
		f.i2 = poner(imagen(f, nil, "BACKGROUND", 0.05, 0.95, 0.05, 0.95), 3, 3, 48, 48)
		f.t = claro(f, 62, 8, 14, "FFD860", "LEFT", 290)
		f.d = en(f, 62, 31, 12, "3F2605", "LEFT", 290)
		f.q = en(f, H - 90, 19, 12, "3F2605", "RIGHT", 80)
		f:SetScript("OnClick", function(self) p.abrir(self.que) end)
		f:SetScript("OnEnter", function(self)
			if not self.que.id then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetItemByID(self.que.id)
			GameTooltip:Show()
		end)
		f:SetScript("OnLeave", function() GameTooltip:Hide() end)
		p.r[k] = f
	end
	p.bR = Z.bajar(g, D + H + 4, 74, 402, function() L.Refrescar() end)
	p.bR.Fluida(58, p.r)
end
local ICONO_TIPO = { ["Misión"] = "Interface\\AddOns\\GrimorioDeOro\\Arte\\Mision.tga", Mazmorra = "Interface\\Icons\\INV_Misc_Rune_01" }
local function hacerBuscador(p)
	-- como en el diario: desde la segunda letra, con una pausa corta, los cuatro mejores y "Ver los N resultados"
	local vuelta = 0
	local function abrir(r)
		V.busca = nil
		if V.que == "resultados" then V.que = "elegir" end
		seccion(r.maz.banda)
		if r.tipo == "Misión" then
			abrirMazmorra(r.maz, nil, "misiones")
			V.mision = r.mision
		elseif r.id then
			abrirMazmorra(r.maz, r.jefe, "botin")
			V.marcada, V.parte = r.id, nil
			local pz = G.Pieza(r.id)
			V.clase = pz and not X.Sirve(pz, select(2, UnitClass("player"))) and "todas" or nil
		else abrirMazmorra(r.maz, r.jefe, "resumen") end
		p.campo.puesto = ""
		p.campo:SetText("")
		p.campo:ClearFocus()
		Z.cerrarLista()
		if L.Actual() ~= nombreDe(r.maz.banda) then return L.Ir(nombreDe(r.maz.banda)) end -- está en la otra hoja
		Z.sonar("hoja")
		L.Refrescar()
	end
	p.abrir = abrir
	local function verTodos_(s)
		V.que, V.busca = "resultados", s
		p.bR.n = 1
		p.campo:ClearFocus()
		L.Refrescar()
	end
	local C
	local function elegir(v)
		if v == 0 then return verTodos_(Z.sinTildes(strtrim(p.campo:GetText() or ""))) end
		if C and C[v] then abrir(C[v]) end
	end
	p.campo = Z.buscador(p, D + H - 206, 12, 206, function(s)
		vuelta = vuelta + 1
		local esta = vuelta
		if strlenutf8(s) < 2 then return end
		C_Timer.After(0.4, function()
			if esta ~= vuelta or not p.campo:HasFocus() then return end
			C = X.Buscar(s)
			local O = {}
			for k = 1, math.min(4, #C) do
				local r = C[k]
				O[k] = { r.nombre, k, r.id and C_Item.GetItemIconByID(r.id) or ICONO_TIPO[r.tipo] or "Interface\\Icons\\INV_Misc_Head_Human_01", d = r.tipo .. ". " .. r.detalle }
			end
			if #C > 4 then O[5] = { "Ver los " .. #C .. " resultados", 0, "Interface\\Common\\UI-Searchbox-Icon", d = "" } end
			if #C == 0 then O[1] = { "No encontré nada", -1, "Interface\\Icons\\INV_Misc_QuestionMark", d = "Probá con menos letras." } end
			Z.cerrarLista()
			p.lista = Z.desplegar(p.campo, 300, O, nil, elegir, 5)
		end)
	end)
	p.campo.guia:SetText("Buscar jefe, objeto o misión")
	local function mover(d)
		local l = p.lista
		if not (l and l:IsShown() and l.ancla == p.campo) then return end
		l.marcado = ((l.marcado or (d > 0 and 0 or 1)) + d - 1) % #l.op + 1
		l:Pintar()
		for k, b in ipairs(l.b) do if k == l.marcado then b:LockHighlight() else b:UnlockHighlight() end end
	end
	p.campo:SetScript("OnArrowPressed", function(_, k) mover(k == "DOWN" and 1 or k == "UP" and -1 or 0) end)
	p.campo:SetScript("OnEnterPressed", function(self)
		local l = p.lista
		if l and l:IsShown() and l.ancla == self then
			local o = l.op[l.marcado or 1]
			if o[2] ~= -1 then elegir(o[2]) end
			return Z.cerrarLista()
		end
		local s = Z.sinTildes(strtrim(self:GetText() or ""))
		if strlenutf8(s) >= 2 then verTodos_(s) end
	end)
	p.campo:SetScript("OnEscapePressed", function(self)
		if p.lista and p.lista:IsShown() then return Z.cerrarLista() end
		self:SetText("")
		self:ClearFocus()
	end)
end
-- la hoja izquierda de una mazmorra: el camino, el título y los jefes
local function hacerJefes(p)
	local g = grupo(p)
	p.gJefes = g
	p.camino = {}
	for k = 1, 3 do
		local b = caja(g, M, 4, 100, 25, "Button")
		b:SetFrameLevel(g:GetFrameLevel() + 6 - k)
		papel(b, 100, 25)
		b.t = en(b, k == 1 and 10 or 20, 4, 12, "FFD860", "LEFT", 80)
		b.punta = caja(b, 0, 3, 18, 18, "Button")
		b.punta:SetFrameLevel(g:GetFrameLevel() + 8)
		b.punta.i = imagen(b.punta, "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up", "OVERLAY", 0.15, 0.85, 0.15, 0.85)
		b.punta.i:SetAllPoints()
		Z.luz(b.punta)
		local luz = imagen(b, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "HIGHLIGHT")
		luz:SetBlendMode("ADD")
		luz:SetAllPoints()
		b:SetScript("OnClick", function() if k == 1 then verLista() elseif k == 2 then verPortada() end end)
		p.camino[k] = b
	end
	-- como en el diario, la punta de cada tramo despliega lo que hay al lado
	Z.ayuda(p.camino[1].punta, "Otra mazmorra", "Muestra la lista para cambiar sin volver atrás.")
	p.camino[1].punta:SetScript("OnClick", function(self)
		local O = {}
		for _, m in ipairs(G.Maz) do if (m.banda or false) == (V.m.banda or false) then O[#O + 1] = { m.nombre, m.k } end end
		Z.desplegar(self, 220, O, V.m.k, function(k)
			abrirMazmorra(G.Maz[k], nil, "resumen")
			Z.sonar("hoja")
			L.Refrescar()
		end)
	end)
	Z.ayuda(p.camino[2].punta, "Ir a un jefe", "Muestra los jefes de esta mazmorra.")
	p.camino[2].punta:SetScript("OnClick", function(self)
		local O = {}
		for k, j in ipairs(X.Jefes(V.m)) do O[k] = { j.nombre, k } end
		Z.desplegar(self, 220, O, V.j and V.j.k, function(k) verJefe(X.Jefes(V.m)[k]) end)
	end)
	local c = caja(g, M - 6, 34, 52, 50, "Button")
	Z.luz(c, nil, 0.7)
	p.redondel = redonda(c, "BACKGROUND")
	poner(p.redondel, 9.5, 8, 33, 33)
	poner(trozo(c, "ARTWORK", 328, 162, 50, 50), 0, -1.5, 52, 52)
	c:SetScript("OnClick", verPortada)
	Z.ayuda(c, "Portada", "Vuelve a la primera hoja de esta mazmorra.")
	p.nombre = en(g, M + 52, 41, 22, Z.VINO, "LEFT", H - 60, nil, true)
	Z.pluma(g, M + 52, 70, H - 60, 2)
	p.j = {}
	for k = 1, FILAS + 1 do
		local f = caja(g, M, 94 + (k - 1) * 60, 428, 55, "Button")
		f.a, f.b, f.c = barra(f, 428, 55, "BACKGROUND", 1, 219, 325, 55, 68, 20), barra(f, 428, 55, "BACKGROUND", 1, 105, 325, 55, 68, 20), barra(f, 428, 55, "BORDER", 1, 162, 325, 55, 68, 20)
		for _, t in ipairs(barra(f, 428, 55, "HIGHLIGHT", 1, 162, 325, 55, 68, 20)) do t:SetBlendMode("ADD") end
		f.r = retrato(f, -5, -6, 0.76)
		f.t = claro(f, 80, 9, 14, CLARO, "LEFT", 250)
		f.d = en(f, 80, 30, 11, "E8C8A0", "LEFT", 250)
		f.m = Z.etiqueta(f, 338, 17, 78, 21, 11, true)
		f.m:EnableMouse(false)
		f:SetScript("OnClick", function(self) verJefe(self.jefe) end)
		p.j[k] = f
	end
	p.bJefes = Z.bajar(g, M + 432, 94, 415, function() L.Refrescar() end)
	p.bJefes.Fluida(60, p.j)
end
-- el índice de arriba, para pasar entre las hojas de una mazmorra o de un jefe. Van siempre en el mismo lugar; lo que hoy no tiene nada queda apagado.
local MARCAS = { { "Resumen", "La portada, con lo que te conviene hacer hoy. Con un jefe elegido, cómo pelea." }, { "Botín", "Lo que suelta, y qué te mejora." }, { "Habilidades", "Lo que hace el jefe en la pelea." }, { "Modelo", "El jefe en tres dimensiones." }, { "Mapa", "Dónde está cada jefe." }, { "Misiones", "Las que se hacen acá." } }
local function porQueNo(v) -- por qué está apagado
	if (v == "habilidades" or v == "modelo") and not V.j then return "Primero elegí un jefe de la lista." end
	if v == "habilidades" or v == "resumen" then return "No conozco las habilidades de este jefe." end
	if v == "modelo" then return "El juego no me deja dibujarlo." end
	if v == "botin" then return "No conozco botín para mostrar acá." end
	if v == "mapa" then return "Esta mazmorra todavía no tiene mapa." end
	return "No conozco misiones de acá para tu personaje."
end
local function hacerMarcas(p)
	local g = grupo(p, 4)
	p.gMarcas = g
	p.indice = Z.indice(g, D, 28, H, 28, MARCAS, function(k)
		V.hoja = VISTAS[k]
		alEmpezar()
		L.Refrescar()
	end, function(k) return porQueNo(VISTAS[k]) end)
	p.marcas = p.indice.b
end
local function irA(hoja)
	V.hoja = hoja
	alEmpezar()
	L.Refrescar()
end
-- la portada: la lámina, de qué se trata y, abajo, el plan de la visita para tu personaje
local LW, LH = 216, 156
local function hacerPortada(p)
	local g = grupo(p)
	p.gPortada = g
	local f = caja(g, D, 62, LW, LH)
	p.lamina = f:CreateTexture(nil, "BACKGROUND")
	p.pMarco = marco9(f, LW, LH)
	f = grupo(f, 3)
	p.pNombre = claro(f, 14, 16, 15, "FFE0A0", "CENTER", LW - 28, 2, true)
	p.pTexto = en(g, D + LW + 12, 62, 12, Z.TINTA, "LEFT", H - LW - 12, 8)
	p.pp = {}
	for k = 1, 4 do p.pp[k] = { en(g, D + LW + 12, 142 + (k - 1) * 18, 13, Z.VINO, "LEFT", 100), en(g, D + LW + 118, 142 + (k - 1) * 18, 13, Z.TINTA, "LEFT", 100) } end
	local c = Z.marco(g, D, 228, H, 276, "FFF0C8", 0.4, "7A5A30")
	en(c, 14, 9, 19, Z.VINO, "LEFT", 300, nil, true):SetText("Para vos, hoy")
	Z.pluma(c, 14, 35, H - 28, 2)
	p.pPlan, p.v = c, {}
	for k = 1, 4 do
		local y = 47 + (k - 1) * 56
		local v = { t = en(c, 14, y, 15, Z.VINO, "LEFT", 310), d = en(c, 14, y + 20, 11, Z.TINTA, "LEFT", 310, 2) }
		v.b = Z.boton(c, H - 114, y + 5, 102, 24, "", nil, function(self)
			if self.jefe and self.jefe.piso then V.piso = self.jefe.piso end
			irA(self.hoja)
		end, 11)
		p.v[k] = v
	end
end
local function hacerCabeza(p)
	local g = grupo(p)
	p.gCabeza = g
	p.cRetrato = retrato(g, D + 14, 62, 0.72)
	p.cNombre = en(g, D + 90, 60, 23, Z.VINO, "LEFT", H - 90, nil, true)
	Z.pluma(g, D + 90, 90, H - 90, 2)
	p.cComo = en(g, D + 90, 98, 12, Z.SUAVE, "LEFT", 92, 2)
end
local function renglonPieza(p, g, k)
	local f = caja(g, D, 104, H, 51, "Button")
	f.i = poner(imagen(f, nil, "BACKGROUND", 0.05, 0.95, 0.05, 0.95), 2, 2, 46, 46)
	f.fondo = barra(f, H - 72, 51, "BORDER", 1, 633, 321, 45, 46, 70) -- termina antes de la medida, que va en tinta sobre el papel
	f.marca = poner(imagen(f, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "ARTWORK"), 48, 0, H - 48, 50)
	f.marca:SetBlendMode("ADD")
	local luz = poner(imagen(f, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "HIGHLIGHT"), 48, 0, H - 48, 50)
	luz:SetBlendMode("ADD")
	f.t = claro(f, 58, 7, 14, "6FB4FF", "LEFT", H - 180)
	f.d = en(f, 58, 29, 12, "3F2605", "LEFT", 270)
	f.q = en(f, H - 120, 29, 11, "3F2605", "RIGHT", 112)
	f.c = Z.etiqueta(f, H - 118, 5, 110, 21, 11, true, "RIGHT")
	-- cuánto más rinde que la tuya: igual que en Mi personaje
	f.mas = en(f, H - 118, 3, 14, Z.VERDE, "RIGHT", 110)
	f.raya = Z.medida(f, H - 82, 22, 74, 6)
	f.c:EnableMouse(false)
	f.sep = en(f, 0, 26, 14, Z.VINO, "LEFT", H, nil, true)
	function f:Titulo(t) -- un renglón que separa
		f.sep:SetText(t or "")
		for _, e in ipairs({ f.i, f.t, f.d, f.q }) do e:SetShown(t == nil) end
		verTodos(f.fondo, t == nil)
		f:EnableMouse(t == nil)
		if t then f.c:Hide() f.marca:Hide() end
	end
	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetItemByID(self.id)
		if self.nota then G.CL(self.nota, 0.6, 0.9, 0.6, true) end
		GameTooltip:Show()
		if GameTooltip_ShowCompareItem then pcall(GameTooltip_ShowCompareItem, GameTooltip) end -- al lado, lo que llevás puesto
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	f:SetScript("OnClick", function(self)
		if IsModifiedClick() then -- Mayús: al chat. Ctrl: el probador
			local _, link = C_Item.GetItemInfo(self.id)
			if link then return HandleModifiedItemClick(link) end
		end
		Z.sonar("elegir")
		if not V.j and self.jefe then
			local id = self.id
			abrirMazmorra(V.m, self.jefe, "botin")
			V.marcada = id
			return L.Refrescar()
		end
		L.VerObjeto(self.id)
	end)
	return f
end
local function hacerBotin(p)
	local g = grupo(p)
	p.gBotin = g
	p.oTitulo = en(g, D, 62, 20, Z.VINO, "LEFT", 150, nil, true)
	p.oClase = Z.lista(g, D + H - 294, 38, 130, function()
		local yo = select(2, UnitClass("player"))
		local O = { { CLASE[yo] or "Tu clase", yo } }
		for _, c in ipairs(ORDENCLASES) do if c ~= yo then O[#O + 1] = { CLASE[c], c } end end
		O[#O + 1] = { "Todas las clases", "todas" }
		return O
	end, function() return V.clase or select(2, UnitClass("player")) end, function(v)
		V.clase = v ~= select(2, UnitClass("player")) and v or nil
		alEmpezar()
		L.Refrescar()
	end, "Para qué clase", "Muestra solo lo que puede usar esa clase.")
	p.oParte = Z.lista(g, D + H - 156, 38, 156, function()
		local O = {}
		for k, q in ipairs(PARTES) do O[k] = { q[1], q[2] or 0 } end
		return O
	end, function() return V.parte or 0 end, function(v)
		V.parte = v ~= 0 and v or nil
		alEmpezar()
		L.Refrescar()
	end, "Qué parte", "Muestra solo lo que va en esa parte del cuerpo.")
	local f = caja(g, D, 72, H, 28)
	trozo(f, "BACKGROUND", 1, 603, 320, 28):SetAllPoints()
	p.oDice = en(f, 14, 3, 12, "FFE0A0", "LEFT", 385)
	p.oCruz = caja(f, H - 26, 3, 16, 16, "Button")
	Z.luz(p.oCruz)
	imagen(p.oCruz, "Interface\\FriendsFrame\\ClearBroadcastIcon", "ARTWORK"):SetAllPoints()
	p.oCruz:SetScript("OnClick", function()
		Z.sonar("boton")
		V.clase, V.parte = "todas", nil
		alEmpezar()
		L.Refrescar()
	end)
	Z.ayuda(p.oCruz, "Quitar el filtro", "Muestra todo lo que sale acá, de cualquier clase.")
	p.oBarra = f
	p.o = {}
	for k = 1, PIEZAS_ do p.o[k] = renglonPieza(p, g, k) end
	p.bBotin = Z.bajar(g, D + H + 4, 126, 376, function() L.Refrescar() end)
	p.oPie = en(g, D, 486, 11, Z.SUAVE, "LEFT", H, 2)
	p.oNada = en(g, D + 20, 200, 14, Z.SUAVE, "CENTER", H - 40, 4)
end
local function vineta(g, x, w, tam)
	local v = { p = en(g, x, 0, tam, Z.VINO, "LEFT", 10), t = en(g, x + 15, 0, tam, Z.TINTA, "LEFT", w - 15, 2) }
	v.p:SetText("•")
	-- escribe el punto y devuelve dónde termina
	function v:Poner(y, t)
		self.p:SetShown(t ~= nil)
		self.t:SetShown(t ~= nil)
		if not t then return y end
		self.p:ClearAllPoints()
		self.p:SetPoint("TOPLEFT", x, -y)
		self.t:ClearAllPoints()
		self.t:SetPoint("TOPLEFT", x + 15, -y)
		self.t:SetText(t)
		return y + math.max(tam + 2, math.ceil(self.t:GetStringHeight())) + 7
	end
	return v
end
local DE_DONDE = { "Los hechizos que tenía en WoW Classic: en WoW Forever puede cambiar algo.", "Los hechizos que usa en WoW Forever, vistos en peleas de jugadores." }
local function hacerResumen(p)
	local g = grupo(p)
	p.gResumen = g
	local h = caja(g, D, 144, H, 30)
	trozo(h, "BACKGROUND", 184, 873, 326, 29):SetAllPoints()
	en(h, 8, 7, 15, "FFE0A0", "LEFT", 300):SetText("Resumen")
	p.sP, p.sC, p.sD = {}, {}, {}
	for k = 1, 3 do p.sP[k] = vineta(g, D + 6, H - 10, 13) end
	for q = 1, 3 do
		p.sD[q] = doblez(g, D, H, function(self) V.papel = V.papel ~= self.papel and self.papel or "ninguno" L.Refrescar() end)
	end
	for k = 1, 3 do p.sC[k] = vineta(g, D + 20, H - 24, 13) end
	p.sPie = Z.pregunta(g, D + H - 21, 66, "De dónde sale")
	p.sPie:Mostrar(D + H - 21, DE_DONDE[1])
end
local function alChat(id)
	local link = C_Spell and C_Spell.GetSpellLink and C_Spell.GetSpellLink(id)
	if link and ChatEdit_InsertLink then ChatEdit_InsertLink(link) end
end
local function hacerHabilidades(p)
	local g = grupo(p)
	p.gHabilidades, p.hab = g, {}
	for k = 1, HECHIZOS_ do
		local f = doblez(g, D, H, function(self)
			if IsShiftKeyDown() then return alChat(self.id) end
			V.abiertos = V.abiertos or {}
			V.abiertos[self.clave] = not self.abierta
			L.Refrescar()
		end)
		f.que = en(g, D + 15, 0, 13, Z.TINTA, "LEFT", H - 34, 4)
		f.cuando = en(g, D + 15, 0, 12, Z.SUAVE, "LEFT", H - 34, 2)
		f:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			if self.id then GameTooltip:SetSpellByID(self.id) end
			local t = {}
			for _, s in ipairs(self.senas) do if DICE_SENAL[s] then t[#t + 1] = DICE_SENAL[s] end end
			if #t > 0 then G.CL(table.concat(t, ". ") .. ".", 0.6, 0.9, 0.6, true) end
			GameTooltip:Show()
		end)
		f:SetScript("OnLeave", function() GameTooltip:Hide() end)
		p.hab[k] = f
	end
	p.bHechizos = Z.bajar(g, D + H + 4, 144, 328, function() L.Refrescar() end)
	p.hPie = Z.pregunta(g, D + H - 21, 66, "De dónde sale")
	p.hPie:Mostrar(D + H - 21, DE_DONDE[1])
end
local AX, AY, AW, AH = 65, 4, 300, 330 -- el arco adentro de la hoja
local function hacerModelo(p)
	local g = grupo(p)
	p.gModelo = g
	local f = caja(g, D + 10, 60, 430, 424)
	-- una ventana a la mazmorra: el arco recorta su dibujo y el aire que se mueve; la criatura se para adelante, con los pies fuera
	local arco = caja(f, AX, AY, AW, AH)
	p.mFondo = arco:CreateTexture(nil, "BACKGROUND")
	local mascara
	if arco.CreateMaskTexture then
		local ok, q = pcall(arco.CreateMaskTexture, arco)
		if ok and q then
			mascara = q
			q:SetTexture(Z.ARTE .. "Arco.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
			q:SetAllPoints(arco)
			pcall(p.mFondo.AddMaskTexture, p.mFondo, q)
		end
	end
	p.mAire = Z.aire(arco, mascara)
	p.mAire:Medir(0, 0, AW, AH)
	local filo = grupo(f, 4)
	poner(imagen(filo, Z.ARTE .. "ArcoFilo.tga", "ARTWORK"), AX - 22, AY - 22, AW + 44, AH + 56)
	p.mSombra = poner(imagen(filo, Z.ARTE .. "Mancha.tga", "OVERLAY"), 90, AY + AH + 6, 250, 40)
	p.mSombra:SetVertexColor(0, 0, 0, 0.6)
	local t = CreateFrame("Frame", nil, f)
	t:SetAllPoints()
	t:SetFrameLevel(f:GetFrameLevel() + 8)
	p.mNombre = en(t, 0, 376, 21, Z.VINO, "CENTER", 430, nil, true)
	p.mDonde = en(t, 0, 408, 12, Z.SUAVE, "CENTER", 430)
	p.mVelo = poner(imagen(t, BLANCO, "BACKGROUND"), AX + 4, 158, AW - 8, 72)
	p.mVelo:SetVertexColor(0, 0, 0, 0.6)
	p.mVelo:Hide()
	p.mNada = claro(t, AX + 15, 170, 14, "FFE0A0", "CENTER", AW - 30, 4)
	-- el fondo es más grande que el arco y acompaña apenas el giro: se siente lejos
	p.mCorrer = function(giro) poner(p.mFondo, -10 + 9 * math.sin(giro), -10, AW + 20, AH + 20) end
	p.mCorrer(0)
	local m = { giro = 0, cerca = 1, meta = 1 }
	p.modelo = m
	local anda, z = pcall(CreateFrame, "PlayerModel", nil, f)
	if not anda or not z then
		hayModelo = false
		function m:Acomodar() end
		function m:Poner() end
		return
	end
	z:SetPoint("TOPLEFT", 35, -14)
	z:SetSize(360, 360)
	z:SetFrameLevel(f:GetFrameLevel() + 6)
	L.Modelo3D(z, p, D + 35, D + 395)
	z:EnableMouse(true)
	z:EnableMouseWheel(true)
	z:Hide()
	local function girar(cuanto)
		m.giro = (m.giro + cuanto) % (2 * math.pi)
		pcall(z.SetRotation, z, m.giro)
		p.mCorrer(m.giro)
	end
	local function dibujar()
		if not m.id then return end
		pcall(z.ClearModel, z)
		-- por su aspecto, que no depende de haberlo visto; si no se sabe, por su número
		local ok = m.aspecto and pcall(z.SetDisplayInfo, z, m.aspecto) or pcall(z.SetCreature, z, m.id)
		pcall(z.SetPortraitZoom, z, 0)
		if z.SetCamDistanceScale then pcall(z.SetCamDistanceScale, z, m.cerca) end
		pcall(z.SetRotation, z, m.giro)
		if not ok then sinModelo[V.j] = true end
		-- el juego puede tardar en traerlo. Si no lo trae, se dice y se apaga la marca: no queda un hueco.
		local id = m.id
		p.mNada:SetText("")
		p.mVelo:Hide()
		p.mSombra:Show()
		C_Timer.After(2, function()
			if m.id ~= id or not z:IsVisible() or not z.GetModelFileID then return end
			local ok2, hay = pcall(z.GetModelFileID, z)
			hay = ok2 and G.Juego.visible(hay)
			if ok2 and (hay == nil or hay == 0) then
				p.mNada:SetText("El juego todavía no me deja dibujar a este jefe. Suele poder después de verlo una vez.")
				p.mVelo:Show()
				p.mSombra:Hide()
			end
		end)
	end
	z:SetScript("OnShow", dibujar)
	z:SetScript("OnMouseDown", function(self)
		local antes = GetCursorPosition()
		self:SetScript("OnUpdate", function()
			local ya = GetCursorPosition()
			girar((ya - antes) / 90)
			antes = ya
		end)
	end)
	z:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
	z:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
	-- "cerca" es la distancia: con 0.5 se ve el doble de grande. "meta" es adonde va.
	local CERCA, LEJOS = 0.4, 1.6
	function m:Acercar(d)
		local meta = math.max(CERCA, math.min(LEJOS, self.meta * (d > 0 and 0.85 or 1 / 0.85)))
		if math.abs(meta - 1) < 0.04 then meta = 1 end
		if meta == self.meta then return end
		self.meta = meta
		local de = self.cerca
		G.Animar.Ir(z, 0.25, function(t)
			self.cerca = de + (meta - de) * t
			if z.SetCamDistanceScale then pcall(z.SetCamDistanceScale, z, self.cerca) end
		end)
		self:Prender()
	end
	-- un mismo giro puede llegar por el modelo y por la página: cuenta una vez
	function m:Rueda(d)
		if self.vuelta == GetTime() then return end
		self.vuelta = GetTime()
		self:Acercar(d)
	end
	z:SetScript("OnMouseWheel", function(_, d) m:Rueda(d) end)
	m.mas, m.menos = masYMenos(t, function(d) m:Acercar(d) end, "el modelo", "Arrastrá para girarlo.")
	m.mas:SetPoint("TOPLEFT", t, "TOPLEFT", 384, -14)
	m.menos:SetPoint("TOPLEFT", t, "TOPLEFT", 384, -44)
	function m:Prender()
		self.mas:Activar(self.meta > CERCA)
		self.menos:Activar(self.meta < LEJOS)
	end
	m:Prender()
	function m:Acomodar() z:SetShown(V.que == "adentro" and V.hoja == "modelo") end
	function m:Poner(id, aspecto)
		if id ~= self.id then
			G.Animar.Cortar(z)
			self.id, self.aspecto, self.giro, self.cerca, self.meta = id, aspecto, 0, 1, 1
			p.mCorrer(0)
			self:Prender()
			if z:IsShown() then dibujar() end
		end
		self:Acomodar()
	end
	m.f = z
	-- los que pelean juntos, uno por redondel
	p.mc = {}
	for k = 1, 6 do
		local b = caja(t, 4, 8 + (k - 1) * 58, 60, 57, "Button")
		b.cara = redonda(b, "BACKGROUND")
		poner(b.cara, 11, 9.5, 38, 38)
		poner(trozo(b, "ARTWORK", 328, 162, 50, 50), 0, -1.5, 60, 60)
		b:SetScript("OnClick", function(self)
			Z.sonar("elegir")
			V.criatura = k
			L.Refrescar()
		end)
		p.mc[k] = b
	end
	p.mPie = Z.pregunta(g, D + H - 21, 66, "El modelo")
	p.mPie:Mostrar(D + H - 21, "Arrastrá para girarlo. La rueda del ratón lo acerca.")
end
local function hacerMapa(p)
	local g = grupo(p)
	p.gMapa = g
	p.aTitulo = en(g, D, 62, 20, Z.VINO, "LEFT", 340, nil, true)
	-- las partes, en el mismo índice de tinta que el de arriba: uno por cantidad de partes, que se hace al necesitarlo
	p.aI = {}
	p.aIndice = function(n)
		if n > 1 and not p.aI[n] then
			local T = {}
			for k = 1, n do T[k] = { "", "Ver esta parte en el plano." } end
			p.aI[n] = Z.indice(g, D, 91, H, 26, T, function(k)
				V.piso = k
				L.Refrescar()
			end)
		end
		for k, i in pairs(p.aI) do i:SetShown(k == n) end
		return p.aI[n]
	end
	p.aMapa = mapa(g, D + 4, 126, H - 8)
	local marco = marco9(g, H, (H - 8) * 668 / 1002 + 8) -- el plano, con el mismo marco que las láminas
	marco:SetPoint("TOPLEFT", D, -122)
	marco:SetFrameLevel(p.aMapa:GetFrameLevel() + 12)
	alfileres(p.aMapa, 42, verJefe)
	p.aPie = Z.pregunta(g, D + H - 21, 66, "El plano")
	p.aDice = en(g, D, 428, 13, Z.TINTA, "LEFT", H)
	p.aRaros = en(g, D, 449, 12, Z.SUAVE, "LEFT", H, 3)
end
local ESTADO = { "En curso", "Lista para entregar", "Disponible", "", "Hecha" }
local function hacerMisiones(p)
	local g = grupo(p)
	p.gMisiones = g
	p.qTitulo = en(g, D, 62, 20, Z.VINO, "LEFT", 300, nil, true)
	p.qTitulo:SetText("Misiones de acá")
	p.qDice = en(g, D, 90, 12, Z.SUAVE, "LEFT", H)
	p.q = {}
	for k = 1, MISIONES_ do
		local f = doblez(g, D, H, function(self)
			if IsShiftKeyDown() and self.que then
				local link = GetQuestLink and GetQuestLink(self.que.id)
				if link and ChatEdit_InsertLink then return ChatEdit_InsertLink(link) end
			end
			if self.que.plega then V.previas = not V.previas return L.Refrescar() end
			V.mision = V.mision ~= self.que.id and self.que.id or 0
			L.Refrescar()
		end)
		f.n = en(f, H - 160, 7, 12, "FFE0A0", "RIGHT", 150)
		f.ok = poner(imagen(f, "Interface\\RaidFrame\\ReadyCheck-Ready", "OVERLAY"), H - 30, 5, 20, 20)
		p.q[k] = f
	end
	p.qa = {}
	for k = 1, 6 do p.qa[k] = { en(g, D + 15, 0, 13, Z.VINO, "LEFT", 88), en(g, D + 106, 0, 13, Z.TINTA, "LEFT", H - 110, 7) } end
	p.qp = {}
	p.qpT = en(g, D + 15, 0, 13, Z.VINO, "LEFT", 300)
	for k = 1, 6 do
		local b = caja(g, D + 15, 0, 212, 36, "Button")
		b.i = Z.icono(b, 30, 2, 3)
		Z.luz(b, true, 0.8)
		b.t = en(b, 42, 2, 12, "0B4590", "LEFT", 168, 2)
		b:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetItemByID(self.id)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		b:SetScript("OnClick", function(self)
			if IsModifiedClick() then
				local _, link = C_Item.GetItemInfo(self.id)
				if link then return HandleModifiedItemClick(link) end
			end
			L.VerObjeto(self.id)
		end)
		p.qp[k] = b
	end
	p.qMapa = Z.botonIr(g, D + 15, 0)
	p.bMisiones = Z.bajar(g, D + H + 4, 114, 370, function() L.Refrescar() end)
end

local function hacer(p, bandas)
	HOJAS[bandas] = p
	hacerElegir(p)
	hacerResultados(p)
	hacerJefes(p)
	hacerPortada(p)
	hacerCabeza(p)
	hacerBotin(p)
	hacerResumen(p)
	hacerHabilidades(p)
	hacerModelo(p)
	hacerMapa(p)
	hacerMisiones(p)
	hacerBuscador(p)
	hacerMarcas(p)
	p:EnableMouseWheel(true)
	p:SetScript("OnMouseWheel", function(self, d)
		local cx = GetCursorPosition()
		local medio = self:GetLeft() and self:GetLeft() + self:GetWidth() / 2 or 0
		local der = cx / self:GetEffectiveScale() > medio
		local h
		-- en el juego la rueda le llega a la página, no al plano ni al modelo
		if V.que == "adentro" and der then
			if V.hoja == "mapa" and p.aMapa:IsMouseOver() then return p.aMapa:Rueda(d) end
			if V.hoja == "modelo" and p.modelo.f and p.modelo.f:IsMouseOver() then return p.modelo:Rueda(d) end
		end
		if V.que == "adentro" then h = not der and p.bJefes or V.hoja == "botin" and p.bBotin or V.hoja == "habilidades" and p.bHechizos or V.hoja == "misiones" and p.bMisiones or nil
		elseif der then h = V.que == "resultados" and p.bR or p.bB
		else h = p.bA end
		if h then h.pasar(-d) end
	end)
end

-- ---- escribir cada vista
local function refrescarElegir(p, solo)
	local nivel = UnitLevel("player") or 1
	local A, B = {}, {}
	if V.bandas then for _, m in ipairs(G.Maz) do if m.banda and not G.Cerrada(m.z) then A[#A + 1] = m end end
	else
		for _, m in ipairs(G.Maz) do
			if not m.banda then
				if m.niv[1] <= nivel and nivel <= m.niv[2] and not X.Ajena(m) then A[#A + 1] = m else B[#B + 1] = m end
			end
		end
		if #A == 0 then -- todavía no hay ninguna de su nivel: a la izquierda van las primeras
			A, B = {}, {}
			for _, m in ipairs(G.Maz) do if not m.banda then table.insert(#A < 4 and m.niv[1] > nivel and not X.Ajena(m) and A or B, m) end end
			p.primera = A[1]
		else p.primera = nil end
	end
	local function rinde(m) return (X.Rinde(m)) end
	if not V.bandas and not p.primera then A = X.PorConveniencia(A) -- el mismo orden con que Inicio elige la del día
	else G.Motor.ordenar(A, function(a, b)
		local x, y = rinde(a), rinde(b)
		if x ~= y then return x > y end
		if a.niv[1] ~= b.niv[1] then return a.niv[1] > b.niv[1] end
		return a.k < b.k
	end) end
	local luego = 0
	local ajenas = 0
	for _, m in ipairs(B) do if X.Ajena(m) then ajenas = ajenas + 1 elseif m.niv[1] > nivel then luego = luego + 1 end end
	G.Motor.ordenar(B, function(a, b) -- primero las que vienen; después, las que ya pasaste, de la más cercana a la más vieja; al final, las de la otra facción
		local o, q = X.Ajena(a) ~= nil, X.Ajena(b) ~= nil
		if o ~= q then return q end
		local x, y = a.niv[1] > nivel, b.niv[1] > nivel
		if x ~= y then return x end
		if a.niv[1] ~= b.niv[1] then if x then return a.niv[1] < b.niv[1] end return a.niv[1] > b.niv[1] end
		return a.k < b.k
	end)
	p.tElegir:SetText(V.bandas and "Bandas" or "Mazmorras")
	p.dA:SetText(V.bandas and "Las que están abiertas hoy en WoW Forever. Piden nivel 60 y un grupo grande." or p.primera and "La primera se abre en el nivel " .. p.primera.niv[1] .. "." or "Para tu nivel. Primero, las que más te mejoran.")
	local va = p.bA.ajustar(math.ceil(#A / 2), FICHAS / 2) * 2
	for k, f in ipairs(p.fA) do f:Poner(p.bA.Cabe(k) and A[k + va] or nil, nivel) end
	p.gB:SetShown(not solo)
	p.dB:SetShown(not solo)
	if solo then return end
	for _, e in ipairs(p.cerradas) do e:SetText("") end
	if V.bandas then
		p.tB:SetText("Todavía cerradas")
		p.dB:SetText("WoW Forever todavía no las abrió: el libro no recomienda nada de ahí.")
		p.bB.ajustar(0, 1)
		for k, f in ipairs(p.fB) do f:Poner(nil) end
		local n = 0
		for _, z in ipairs({ "Núcleo de Magma", "Zul'Gurub", "Guarida Alanegra", "Ruinas de Ahn'Qiraj", "Ahn'Qiraj", "Naxxramas" }) do
			if G.Cerradas[z] then
				n = n + 1
				p.cerradas[n]:SetText("•  " .. z)
			end
		end
		return
	end
	p.tB:SetText(luego > 0 and "Más adelante" or "Las que ya pasaste")
	p.dB:SetText(luego > 0 and "Todavía son difíciles: tenés nivel " .. nivel .. "." .. (luego < #B - ajenas and " Al final, las que ya pasaste." or "") or "Te quedan fáciles, pero sus misiones y su botín siguen ahí.")
	local vb = p.bB.ajustar(math.ceil(#B / 2), FICHAS / 2) * 2
	for k, f in ipairs(p.fB) do f:Poner(p.bB.Cabe(k) and B[k + vb] or nil, nivel) end
end
local function refrescarResultados(p)
	local R = X.Buscar(V.busca or "")
	p.dR:SetText(#R == 0 and "No encontré nada. Probá con menos letras." or #R == 1 and "Un resultado. Tocalo para abrir su página." or #R .. " resultados. Tocá uno para abrir su página.")
	local va = p.bR.ajustar(#R, FILAS)
	for k, f in ipairs(p.r) do
		local r = p.bR.Cabe(k) and R[k + va] or nil
		f:SetShown(r ~= nil)
		if r then
			f.que = r
			f.i:SetShown(r.jefe ~= nil and not r.id)
			f.i2:SetShown(not (r.jefe and not r.id))
			if r.jefe and not r.id then cara(f.i, r.jefe) else f.i2:SetTexture(r.id and C_Item.GetItemIconByID(r.id) or ICONO_TIPO[r.tipo]) end
			f.t:SetText(r.nombre)
			f.t:SetTextColor(Z.hex(r.calidad == 4 and "C78BFF" or r.calidad == 3 and "6FB4FF" or r.calidad == 2 and "5FE05A" or "FFD860"))
			f.d:SetText(r.detalle)
			f.q:SetText(r.tipo)
		end
	end
end
local function refrescarJefes(p)
	local m = V.m
	local tramos = { m.banda and "Bandas" or "Mazmorras", m.nombre, V.j and V.j.nombre }
	-- si no entra todo, el nombre de la mazmorra se acorta: está abajo, en grande
	local largo = 0
	for k, b in ipairs(p.camino) do
		b.t.ancho = 400
		b.t:SetWidth(400)
		b.t:SetText(tramos[k] or "")
		largo = largo + (tramos[k] and math.ceil(b.t:GetUnboundedStringWidth()) + (k == 1 and 34 or 44) - 2 or 0)
	end
	if largo > H and tramos[3] then tramos[2] = "..." end
	local x = 0
	for k, b in ipairs(p.camino) do
		local t = tramos[k]
		b:SetShown(t ~= nil)
		if t then
			local ultimo = tramos[k + 1] == nil
			b.t.ancho = 400
			b.t:SetWidth(400)
			b.t:SetText(t)
			local w = math.ceil(b.t:GetUnboundedStringWidth()) + (k == 1 and 34 or 44)
			w = math.min(w, k == 3 and H - x or 190)
			b.t.ancho = w - (k == 1 and 14 or 26)
			b.t:SetWidth(b.t.ancho)
			b.t:SetText(t)
			b.t:SetTextColor(Z.hex(ultimo and "FFFFFF" or "FFD860"))
			b:ClearAllPoints()
			b:SetPoint("TOPLEFT", M + x, -4)
			b:Medir(w)
			b:Abrir(ultimo)
			b.punta:SetShown(k < 3)
			b.punta:ClearAllPoints()
			b.punta:SetPoint("TOPLEFT", w - 17, -3)
			x = x + w - 2
		end
	end
	lamina(p.redondel, m, "DUNGEONBUTTON", 40, 40)
	if not m.carga then p.redondel:SetTexCoord(0.18, 0.51, 0.03, 0.66) end
	p.nombre:SetText(m.nombre)
	local J = X.Jefes(m)
	local va = p.bJefes.ajustar(#J, FILAS)
	for k, f in ipairs(p.j) do
		local j = p.bJefes.Cabe(k) and J[k + va] or nil
		f:SetShown(j ~= nil)
		if j then
			local si = j == V.j
			f.jefe = j
			verTodos(f.a, not si)
			verTodos(f.b, si)
			verTodos(f.c, si)
			f.r:Poner(j)
			local n = X.Cuantas(m, j)
			f.t.ancho = n > 0 and 250 or 335
			f.t:SetWidth(f.t.ancho)
			f.t:SetText(j.nombre)
			f.t:SetTextColor(Z.hex(si and "FFFFFF" or CLARO))
			f.d:SetText((comoEs(j) .. (j.raro and (j.rango ~= 2 and j.rango ~= 4) and " No siempre está." or "")):gsub("^ ", ""), nil)
			f.t:SetPoint("TOPLEFT", 80, f.d:GetText() and f.d:GetText() ~= "" and -9 or -18) -- solo, el nombre va al medio de la placa
			f.m:SetShown(n > 0)
			if n > 0 then f.m:Poner(n == 1 and "1 mejora" or n .. " mejoras", "2F8A36") end
		end
	end
end
local function refrescarPortada(p)
	local m = V.m
	local q = m.carga and 3 or 0 -- con marco, la imagen no asoma por afuera
	poner(p.lamina, q, q, LW - 2 * q, LH - 2 * q)
	lamina(p.lamina, m, "LOREBG", LW, LH)
	p.pMarco:SetShown(m.carga ~= nil)
	p.pNombre:SetText(m.nombre)
	p.pTexto:SetText(m.txt .. " " .. X.Queda(m) .. (m.p and "." or m.banda and ". Es para nivel 60." or ". Es para niveles " .. m.niv[1] .. " a " .. m.niv[2] .. "."))
	for k, q in ipairs(p.pp) do
		local x = m.p and m.p[k]
		q[1]:SetText(x and x[1] or "")
		q[2]:SetText(x and x[2] .. " a " .. x[3] or "")
	end
	local T = X.Consejos(X.Visita(m))
	for k, v in ipairs(p.v) do
		local r = T[k]
		v.t:SetText(r and r[1] or "")
		v.d:SetText(r and r[2] or "")
		local si = r ~= nil and r[3] ~= nil and tiene(r[4])
		v.b:SetShown(si)
		if si then v.b.t:SetText(r[3]) v.b.hoja, v.b.jefe = r[4], r[5] end
		for _, t in ipairs({ v.t, v.d }) do
			t.ancho = si and 310 or H - 28
			t:SetWidth(t.ancho)
		end
	end
	p.pPlan:SetHeight(#T == 0 and 1 or 50 + #T * 56)
	p.pPlan:SetShown(#T > 0)
end
local COLOR = { [0] = "C8C8C8", [1] = "FFFFFF", [2] = "5FE05A", [3] = "6FB4FF", [4] = "C78BFF", [5] = "FF9A40" }
local function refrescarBotin(p)
	local conJefe = V.j ~= nil
	local T = botin()
	local y0 = conJefe and 96 or 60
	p.oTitulo:SetShown(not conJefe)
	p.oTitulo:SetText("Todo el botín")
	for b, x in pairs({ [p.oClase] = conJefe and D + H - 264 or D + H - 294, [p.oParte] = D + H - 156 }) do
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", x, -y0)
	end
	p.oClase:refrescar()
	p.oParte:refrescar()
	-- los filtros son hijos de la hoja: con un jefe elegido, el primero se angosta para no pisar su cara
	p.oClase:SetWidth(conJefe and 104 or 130)
	p.oClase.t.ancho = conJefe and 68 or 94
	p.oClase.t:SetWidth(p.oClase.t.ancho)
	p.oClase:refrescar()
	local todas, clase = V.clase == "todas", V.clase or select(2, UnitClass("player"))
	local hayFiltro = not todas or V.parte ~= nil
	p.oBarra:SetShown(hayFiltro)
	poner(p.oBarra, D, conJefe and 136 or 92, H, 28)
	local parte
	for _, q in ipairs(PARTES) do if q[2] and q[2] == V.parte then parte = q[1]:lower() end end
	p.oDice:SetText((todas and "De todas las clases" or "Solo lo que puede usar un " .. (CLASE[clase] or ""):lower()) .. (parte and ", en " .. parte or "") .. "." .. (not V.clase and not conJefe and " Lo que te mejora, primero." or ""))
	local paso, alto, por = conJefe and 60 or 54, conJefe and 57 or 51, conJefe and 5 or PIEZAS_
	local y = (conJefe and 140 or 94) + (hayFiltro and 30 or 0)
	-- la pieza pedida desde otra parte del libro queda a la vista
	if V.marcada and V.buscar ~= V.marcada then
		for k, o in ipairs(T) do if o.id == V.marcada and (k < p.bBotin.n or k > p.bBotin.n + por - 1) then p.bBotin.n = math.max(1, k - 2) end end
		V.buscar = V.marcada
	end
	local va = p.bBotin.ajustar(#T, por)
	for k, f in ipairs(p.o) do
		local o = k <= por and T[k + va] or nil
		f:SetShown(o ~= nil)
		if o then
			poner(f, D, y + (k - 1) * paso, H, alto)
			f:Titulo(o.titulo)
		end
		if o and not o.titulo then
			f.id, f.jefe = o.id, o.b.jefe
			f.i:SetTexture(C_Item.GetItemIconByID(o.id))
			local nombre = G.Con((G.Juego.Ficha(o.id)) or o.p and o.p.nombre, o.id) or "Cargando..."
			f.t.ancho = o.dice and H - 186 or H - 70
			f.t:SetWidth(f.t.ancho)
			f.t:SetText(nombre)
			f.t:SetTextColor(Z.hex(COLOR[o.p and o.p.calidad or select(3, G.Juego.Ficha(o.id)) or 1] or "FFFFFF"))
			local como = o.p and comoSeUsa(o.p) or o.b.receta and "Receta" or ""
			local cualquiera = o.b.quien == "Varios enemigos"
			local de = conJefe and "" or cualquiera and ". Lo sueltan varios enemigos" or ". Lo suelta " .. G.Quien(o.b.quien)
			f.q:SetText(o.b.por > 0 and "Sale " .. (o.b.por < 1 and "menos de 1" or math.floor(o.b.por + 0.5)) .. " de cada 100" or o.b.salio and "Salió " .. o.b.salio[1] .. " de " .. o.b.salio[2] or "")
			f.d.ancho = f.q:GetText() ~= "" and H - 185 or H - 70
			f.d:SetWidth(f.d.ancho)
			f.d:SetText(not conJefe and strlenutf8(como .. de) > 40 and como .. ". " .. o.b.quien or como .. de)
			f.c:SetShown(o.dice ~= nil)
			if o.dice then f.c:Poner(o.dice, o.color) end
			f.mas:SetText("")
			f.raya:Hide()
			if o.mide then
				local _, rinde = G.Contra(o.mide)
				f.c:Hide()
				f.mas:SetText(rinde and o.dice or G.SinTuya(o.mide))
				f.mas:SetTextColor(Z.hex(o.mide.chica and "55504A" or Z.VERDE))
				if rinde then f.raya:Poner(1, math.min(2, rinde), 3) else f.raya:Poner(0, 1, 1) end
			end
			f.marca:SetShown(V.marcada == o.id)
			f.nota = not conJefe and o.b.jefe and "Clic: ver al jefe que lo suelta." or "Clic: todo sobre este objeto."
		end
	end
	p.oNada:SetText(#T == 0 and "Con este filtro no hay nada acá. Tocá la cruz para ver todo." or "")
	local mejoran, poco = 0, 0
	for _, o in ipairs(T) do if o.m then mejoran = mejoran + 1 elseif o.poco then poco = poco + 1 end end
	p.oPie:SetText(conJefe and #T > 0 and (mejoran == 0 and not V.clase and (poco > 0 and "Nada de esto te mejora de forma clara. " or "Nada de esto te mejora hoy. ") or "") .. "Pasá el cursor por una pieza para compararla con la tuya." or "")
	p.oPie:ClearAllPoints()
	p.oPie:SetPoint("TOPLEFT", D, -math.min(488, y + math.min(#T, por) * paso + 6))
end
local PAPELES = { "Tanque", "Sanador", "Daño" }
local function refrescarResumen(p)
	local R = X.Resumen(V.j)
	if not R then return end
	local y = 184
	for k, v in ipairs(p.sP) do y = v:Poner(y, R.puntos[k]) end
	local mio = X.Papel()
	local orden = {} -- solo los papeles que tienen algo propio que hacer
	if #R[mio] > 0 then orden[1] = mio end
	for _, q in ipairs(PAPELES) do if q ~= mio and #R[q] > 0 then orden[#orden + 1] = q end end
	local abierto = V.papel or mio
	if abierto ~= "ninguno" and #R[abierto] == 0 then abierto = orden[1] or "ninguno" end
	y = y + 8
	for k, f in ipairs(p.sD) do if not orden[k] then f:Hide() end end
	for k, q in ipairs(orden) do
		local f = p.sD[k]
		f.papel = q
		f:Poner(y, q == abierto, nil, q == mio and q .. " (tu papel)" or q, { q })
		y = y + 34
		if q == abierto then
			for i, v in ipairs(p.sC) do y = v:Poner(y + (i == 1 and 2 or 0), R[q][i]) end
			y = y + 4
		end
	end
	if abierto == "ninguno" then for _, v in ipairs(p.sC) do v:Poner(0) end end
end
local function refrescarHabilidades(p)
	local T = X.Hechizos(V.j)
	V.abiertos = V.abiertos or {}
	local y, puestos, va = 144, 0, p.bHechizos.n - 1
	if va >= #T then va = 0 end
	for k, f in ipairs(p.hab) do
		local h = T[k + va]
		local entra = h ~= nil and y < 440
		if entra then
			f.id, f.clave = h.id, V.j.nombre .. h.id
			f.senas = {}
			for c in h.senas:gmatch(".") do if SENAL[c] and #f.senas < 4 then f.senas[#f.senas + 1] = c end end
			local abierta = V.abiertos[f.clave]
			if abierta == nil then abierta = k + va <= 3 end -- las tres primeras, abiertas; después, como las dejes
			f.abierta = abierta
			f:Poner(y, abierta, h.icono, h.nombre, f.senas)
			y = y + 33
			f.que:SetShown(abierta)
			f.cuando:SetShown(abierta)
			if abierta then
				local t = h.texto or X.EnPalabras(h)
				f.que:ClearAllPoints()
				f.que:SetPoint("TOPLEFT", D + 15, -(y + 1))
				f.que:SetText(t)
				if t ~= "" then y = y + 3 + math.ceil(f.que:GetStringHeight()) + 3 end
				f.cuando:ClearAllPoints()
				f.cuando:SetPoint("TOPLEFT", D + 15, -y)
				f.cuando:SetText(X.Cuando(h))
				y = y + math.ceil(f.cuando:GetStringHeight()) + 10
			end
			puestos = puestos + 1
		else
			f:Hide()
			f.que:Hide()
			f.cuando:Hide()
		end
	end
	p.bHechizos.ajustar(#T, puestos)
end
local function refrescarModelo(p)
	local j = V.j
	lamina(p.mFondo, PRESTADO[V.m.z] and { arte = PRESTADO[V.m.z] } or V.m, "BACKGROUND", AW + 20, AH + 20)
	p.mAire:Poner(V.m)
	Z.nombre(p.mNombre, j.nombre, 21)
	p.mDonde:SetText((V.m.nombre) .. ((j.nivel or 0) > 0 and " · nivel " .. j.nivel or ""))
	if not p.mc then return end
	local cual = V.criatura and j.ids[V.criatura] and V.criatura or 1
	for k, b in ipairs(p.mc) do
		b:SetShown(#j.ids > 1 and j.ids[k] ~= nil)
		if b:IsShown() then
			cara(b.cara, k == 1 and j or { foto = nil })
			b:SetAlpha(k == cual and 1 or 0.65)
		end
	end
	p.modelo:Poner(j.ids[cual], cual == 1 and j.retrato or nil)
end
local function refrescarMapa(p)
	local m = V.m
	local pisos = m.pisos
	local n = #pisos
	V.piso = V.piso and V.piso <= n and V.piso or 1
	p.aTitulo:SetText("Mapa") -- cuál parte es, lo dice el índice de abajo
	local i = p.aIndice(n)
	if i then
		for k, t in ipairs(pisos) do i:Nombre(k, tonumber(t) and n <= 4 and "Parte " .. t or t) end
		if not i.medida then i:Medir(H) end
		i:Poner(V.piso)
	end
	p.aMapa:Poner(m, V.piso)
	local cuantos = p.aMapa:Jefes(m, V.piso, V.j)
	p.aPie:Mostrar(D + H - 21, cuantos > 0 and "Tocá una cara para ver a ese jefe. Con la rueda del ratón, el plano se acerca." or "Con la rueda del ratón, el plano se acerca.")
	p.aDice:SetText(cuantos > 0 and "" or "En esta parte no hay jefes.")
	p.aRaros:SetPoint("TOPLEFT", D, cuantos > 0 and -428 or -449)
	local sin, esParte = {}, {} -- de los que no tienen lugar, solo los de la parte que se mira
	for _, t in ipairs(pisos) do esParte[t] = true end
	for _, j in ipairs(X.Jefes(m)) do if not j.piso and not (j.parte and esParte[j.parte] and j.parte ~= pisos[V.piso]) then sin[#sin + 1] = j.nombre end end
	p.aRaros:SetText(#sin == 0 and "" or #sin == 1 and sin[1] .. " no está siempre en el mismo lugar, o no sé dónde aparece." or "No sé dónde aparecen, o cambian de lugar: " .. table.concat(sin, ", ") .. ".")
end
local function refrescarMisiones(p)
	local nivel = UnitLevel("player") or 1
	local T, previas = {}, {}
	local faltan, toma, enCurso, alta, otra, adentro = 0, 0, 0, 0, 0, 0
	for _, q in ipairs(X.Misiones(V.m)) do
		if q.previa and q.estado > 2 then if q.estado ~= 5 then previas[#previas + 1] = q end
		else
			T[#T + 1] = q
			if q.estado ~= 5 and not q.previa then
				faltan = faltan + 1
				if q.estado < 3 then enCurso = enCurso + 1 elseif q.estado == 4 then alta = alta + 1 elseif q.falta then otra = otra + 1 elseif q.dentro then adentro = adentro + 1 else toma = toma + 1 end
			end
		end
	end
	if #previas > 0 then -- lo que se hace en otro lado, plegado
		T[#T + 1] = { id = -1, plega = true, nombre = "Pasos previos, en otro lado (" .. #previas .. ")", estado = 3 }
		if V.previas then for _, q in ipairs(previas) do T[#T + 1] = q end end
	end
	local L_ = {}
	local function parte(n, uno, varios) if n > 0 then L_[#L_ + 1] = n == 1 and uno or n .. varios end end
	parte(enCurso, "una ya la tenés", " ya las tenés")
	parte(alta, "una pide más nivel", " piden más nivel")
	parte(otra, "una pide otra antes", " piden otra antes")
	parte(adentro, "una se toma adentro", " se toman adentro")
	local resto = #L_ > 1 and table.concat(L_, ", ", 1, #L_ - 1) .. " y " .. L_[#L_] or L_[1]
	if resto then resto = resto:gsub("^%l", string.upper) .. "." end
	p.qDice:SetText(faltan == 0 and "Ya hiciste todas las de tu facción y tu clase." or (toma == 0 and "" or toma == 1 and "Tomá una antes de entrar. " or "Tomá " .. toma .. " antes de entrar. ") .. (resto or toma > 1 and "Hacelas en la misma visita." or ""))
	if V.mision == nil then for _, q in ipairs(T) do if q.estado < 5 and not q.falta and not q.plega then V.mision = q.id break end end V.mision = V.mision or 0 end
	-- la abierta, siempre a la vista
	if V.mision ~= V.misionVista then
		for k, q in ipairs(T) do if q.id == V.mision and (k < p.bMisiones.n or k > p.bMisiones.n + 3) then p.bMisiones.n = math.max(1, k) end end
		V.misionVista = V.mision
	end
	local va, y, puestos = math.min(p.bMisiones.n, math.max(1, #T)) - 1, 114, 0
	for _, a in ipairs(p.qa) do a[1]:SetText("") a[2]:SetText("") end
	p.qpT:SetText("")
	for _, b in ipairs(p.qp) do b:Hide() end
	p.qMapa:Hide()
	for k, f in ipairs(p.q) do
		local q = T[k + va]
		if q and y < 462 then
			f.que = q
			local si = q.id == V.mision and not q.plega or q.plega and V.previas or false
			f:Poner(y, si, "Interface\\AddOns\\GrimorioDeOro\\Arte\\" .. (q.estado == 2 and "MisionEntrega.tga" or q.estado == 1 and "MisionFalta.tga" or "Mision.tga"), q.nombre)
			f.t.ancho = H - 54 - (q.plega and 0 or 130)
			f.t:SetWidth(f.t.ancho)
			f.t:SetText(q.nombre)
			f.i:SetAlpha(q.estado >= 4 and 0.45 or 1)
			f.ok:SetShown(q.estado == 5)
			f.n:SetText(q.estado == 4 and "Desde nivel " .. q.desde or q.estado == 5 and "" or q.plega and "" or q.falta and "Pide otra antes" or q.estado == 3 and q.dentro and "Se toma adentro" or ESTADO[q.estado])
			y = y + 33
			puestos = puestos + 1
			if si and not q.plega then
				local n = 0
				local function dato(t, v)
					if not v or v == "" or n >= #p.qa then return end
					n = n + 1
					local a = p.qa[n]
					for i, e in ipairs(a) do
						e:ClearAllPoints()
						e:SetPoint("TOPLEFT", D + (i == 1 and 15 or 106), -(y + 3))
					end
					a[1]:SetText(t)
					a[2]:SetText(v)
					y = y + math.max(15, math.ceil(a[2]:GetStringHeight())) + 6
				end
				local function donde(s) return s and ", en " .. s.zona or "" end
				if q.estado ~= 5 and (q.da or "") ~= "" then dato("La da", G.Quien(q.da) .. donde(q.daEn or X.DondeLaDan(q))) end
				dato("Se entrega", q.recibe and q.recibe ~= "" and G.Quien(q.recibe) .. donde(q.recibeEn) or "A quien te la dio")
				dato("Nivel", q.nivel .. (q.desde > 0 and ". La podés tomar desde el " .. q.desde .. (q.desde > nivel and ": te faltan " .. q.desde - nivel or "") or "") .. ".")
				dato("Qué pide", q.pide)
				if q.entrada then dato("Dónde", "En la entrada, antes de pasar a la mazmorra.") end
				if q.falta then dato("Antes", q.antesNombre ~= "" and q.antesNombre or "Tenés que hacer otra misión.") end
				if #q.premios > 0 and y < 420 then
					p.qpT:ClearAllPoints()
					p.qpT:SetPoint("TOPLEFT", D + 15, -(y + 2))
					p.qpT:SetText(q.alFinal and "Al terminar la serie:" or #q.premios == 1 and "Te da:" or "Premios:")
					y = y + 21
					local filas = 0
					for i, b in ipairs(p.qp) do
						local id = q.premios[i]
						local r = math.floor((i - 1) / 2)
						if id and y + r * 38 < 448 then
							filas = r + 1
							b.id = id
							poner(b, D + 15 + ((i - 1) % 2) * 218, y + r * 38, 212, 36)
							b.i:SetTexture(C_Item.GetItemIconByID(id))
							local pz = G.Pieza(id)
							b.t:SetText(G.Con((G.Juego.Ficha(id)) or pz and pz.nombre or nil, id) or "Cargando...")
							b.t:ClearAllPoints()
							b.t:SetPoint("TOPLEFT", 42, b.t:GetStringHeight() > 20 and -2 or -10)
							b.t:SetTextColor(Z.hex(Z.CALIDAD[pz and pz.calidad or select(3, G.Juego.Ficha(id)) or 1] or Z.TINTA))
							b:Show()
						end
					end
					y = y + filas * 38 + 2
				end
				local s = q.estado == 2 and (q.recibeEn or not q.recibe and q.daEn) or q.estado == 3 and q.daEn or q.estado == 4 and q.daEn
				if s and y < 455 then
					local sitio = { mapa = s.mapa, zona = s.zona, x = s.x, y = s.y, quien = G.Quien(q.estado == 2 and q.recibe or q.da), icono = "Interface\\AddOns\\GrimorioDeOro\\Arte\\" .. (q.estado == 2 and "MisionEntrega.tga" or "Mision.tga") }
					p.qMapa.y = y + 4
					p.qMapa:Llevar(G.Marcas.Que(sitio, "q:" .. q.id .. ":" .. q.estado, q.estado == 2 and "entregar" or "tomar", q.nombre))
					y = y + 30
				end
				y = y + 4
			end
		else f:Hide() end
	end
	p.bMisiones.ajustar(#T, puestos)
end

local function refrescar(p, bandas)
	seccion(bandas)
	if not V.m and V.que == "adentro" then V.que = "elegir" end
	-- la primera vez, la mazmorra donde estás; si no estás en ninguna, la última que miraste
	if not V.visto then
		V.visto = true
		local aca = X.Aca()
		if aca and V.que == "elegir" and (aca.banda or false) == bandas then
			abrirMazmorra(aca, nil, "resumen")
		elseif V.que == "elegir" then
			local g = type(G.PJ.mazmorra) == "table" and G.PJ.mazmorra
			local m = g and X.De(g.z)
			if m and (m.banda or false) == (V.bandas or false) then abrirMazmorra(m, g.j and X.Jefes(m)[g.j], "resumen") end
		end
	end
	local que = V.que
	local adentro = que == "adentro"
	if adentro then acomodarVista() end
	p.gElegir:SetShown(not adentro)
	p.gResultados:SetShown(que == "resultados")
	p.campo:SetPoint("TOPLEFT", D + H - 206, adentro and -5 or -12) -- a la altura del título; adentro, a la del camino
	p.gJefes:SetShown(adentro)
	local h = adentro and V.hoja
	p.gPortada:SetShown(h == "resumen" and not V.j)
	p.gCabeza:SetShown(adentro and V.j ~= nil and (h == "resumen" or h == "botin" or h == "habilidades"))
	p.gBotin:SetShown(h == "botin")
	p.gResumen:SetShown(h == "resumen" and V.j ~= nil)
	p.gHabilidades:SetShown(h == "habilidades")
	for _, pie in ipairs({ p.sPie, p.hPie }) do pie:Mostrar(D + H - 21, DE_DONDE[V.j and V.j.forever and 2 or 1]) end
	p.gModelo:SetShown(h == "modelo")
	p.gMapa:SetShown(h == "mapa")
	p.gMisiones:SetShown(h == "misiones")
	p.modelo:Acomodar()
	p.gMarcas:SetShown(adentro)
	if not adentro then
		refrescarElegir(p, que == "resultados")
		if que == "resultados" then refrescarResultados(p) end
		return
	end
	refrescarJefes(p)
	local cual
	for k, v in ipairs(VISTAS) do if v == h then cual = k end end
	p.indice:Poner(cual, function(k) return tiene(VISTAS[k]) end)
	if p.gCabeza:IsShown() then
		p.cRetrato:Poner(V.j)
		p.cNombre:SetText(V.j.nombre)
		p.cComo.ancho = h == "botin" and 92 or H - 90
		p.cComo:SetWidth(p.cComo.ancho)
		p.cComo:SetText(comoEs(V.j))
	end
	if h == "resumen" then if V.j then refrescarResumen(p) else refrescarPortada(p) end
	elseif h == "botin" then refrescarBotin(p)
	elseif h == "habilidades" then refrescarHabilidades(p)
	elseif h == "modelo" then refrescarModelo(p)
	elseif h == "mapa" then refrescarMapa(p)
	else refrescarMisiones(p) end
end
-- /grimorio mazmorras: abre el modelo de Herod y cuenta en el chat qué partes del diario de Blizzard se pueden usar en este juego
function X.Probar()
	local m = X.De("Monasterio Escarlata")
	local j
	for _, x in ipairs(X.Jefes(m)) do if x.ids[1] == 3975 then j = x end end
	L.VerMazmorra(m, j, "modelo")
	if C_QuestLog and C_QuestLog.RequestLoadQuestByID then pcall(C_QuestLog.RequestLoadQuestByID, 1053) end -- el juego tarda en dar el nombre de una misión que no viste
	C_Timer.After(3, function()
		local T = X.Comprobar()
		local f = pag and pag.modelo and pag.modelo.f
		local ok, hay = pcall(function() return G.Juego.visible(f:GetModelFileID()) end)
		T[#T + 1] = { "Jefes en tres dimensiones", ok and hay ~= nil and hay ~= 0, tostring(hay) }
		G.DB.pruebaMazmorras = { cuando = time() }
		-- en el chat, un solo mensaje corto: cuántas andan y cuáles no. El detalle queda guardado
		local bien, mal = 0, {}
		for _, t in ipairs(T) do
			G.DB.pruebaMazmorras[t[1]] = (t[2] and "bien: " or "no: ") .. t[3]
			if t[2] then bien = bien + 1 elseif not t[4] then mal[#mal + 1] = t[1] .. " (" .. t[3]:sub(1, 40):gsub("[\195-\244][\128-\191]*$", "") .. ")" end
		end
		G.Decir("Mazmorras: |cff5fe05a" .. bien .. " cosas andan bien|r. " .. (#mal == 0 and "No encontré fallas." or "|cffff9a40Fallan " .. #mal .. ":|r " .. table.concat(mal, "; ") .. "."))
	end)
end
for _, b in ipairs({ false, true }) do L.Pagina(nombreDe(b), function(p) hacer(p, b) end, function(p) refrescar(p, b) end) end
