-- El tutorial de TradeSkillMaster: para qué sirve, cómo instalarlo paso por paso con el programa dibujado, y qué hacer si los datos se pierden.
local _, G = ...
local L = G.Libro
local Z, A, J = L.piezas, G.Animar, G.Juego
local en, poner = Z.en, Z.poner
local T = {}
G.Tsm = T
local FOTO = date("%d/%m", G.Ventas.FOTO) -- las ventas que trae el libro: sin TSM, siempre estas
local I = "Interface\\Icons\\"
local BLANCO = "Interface\\Buttons\\WHITE8X8"
local DIRECCION = "https://tradeskillmaster.com/download"
local W, H, X, CW = 540, 400, 16, 508 -- la hoja, y lo que se escribe adentro
local function fuerte(s) return "|cff" .. Z.VINO .. s .. "|r" end

-- ---- cómo está: "dia", "vieja" (el programa no se abre hace días), "sindatos" (está, pero sus datos se perdieron), "apagado" o "falta"
function T.Como()
	local V, a = G.Ventas, J.AddOn("TradeSkillMaster")
	if V.tsm then return V.Edad() > 3 and "vieja" or "dia" end
	return a == "apagado" and "apagado" or a == "activo" and "sindatos" or "falta"
end
-- cómo figura en el programa el reino de este personaje. El tipo, solo si el juego lo dice
local REGION = { "US", "KR", "EU", "TW", "CN" }
local function region()
	local ok, r = pcall(function() return GetCurrentRegion() end)
	return ok and REGION[J.visible(r) or 0] or "US"
end
local function letra() return UnitFactionGroup("player") == "Horde" and "H" or "A" end
local function reino()
	local ok, n = pcall(function() return J.visible(GetRealmName()) end)
	n = ok and type(n) == "string" and n:lower() or ""
	local rol, pvp = n:find("roleplay") or n:find("^rp"), n:find("pvp")
	local t = rol and pvp and "Roleplay PvP" or rol and "Roleplay" or pvp and "PvP" or n:find("normal") and "Normal" or nil
	return t and t .. " (" .. letra() .. ")" or nil
end

-- ---- con qué se dibuja
local function caja(p, x, y, w, h, c, borde)
	local f = CreateFrame("Frame", nil, p)
	poner(f, x, y, w, h)
	local function t(col, capa, m)
		local i = Z.imagen(f, BLANCO, capa)
		i:SetVertexColor(Z.hex(col))
		i:SetPoint("TOPLEFT", m, -m)
		i:SetPoint("BOTTOMRIGHT", -m, m)
	end
	if borde then t(borde, "BACKGROUND", 0) end
	t(c, "BORDER", borde and 1 or 0)
	return f
end
-- un círculo con su número; con tilde, hecho
local function globito(p, x, y, n, tam)
	local f = CreateFrame("Frame", nil, p)
	tam = tam or 18
	poner(f, x, y, tam, tam)
	f:SetFrameLevel(p:GetFrameLevel() + 6)
	f.b = Z.redonda(f, "BORDER")
	f.b:SetAllPoints()
	f.b:SetTexture(BLANCO)
	f.i = Z.redonda(f, "ARTWORK")
	f.i:SetTexture(BLANCO)
	poner(f.i, 1.5, 1.5, tam - 3, tam - 3)
	f.t = Z.sombra(Z.texto(f, tam > 20 and 13 or 11, "FFFFFF", "CENTER"))
	f.t:SetPoint("CENTER", 0, 0.5)
	f.ok = poner(Z.imagen(f, "Interface\\RaidFrame\\ReadyCheck-Ready", "OVERLAY"), 3, 3, tam - 6, tam - 6)
	function f:Poner(que, s)
		self.b:SetVertexColor(Z.hex(que == "ya" and "14501A" or que == "no" and "B09060" or "C79A5E"))
		self.i:SetVertexColor(Z.hex(que == "ya" and "1F6A1F" or que == "no" and "C4A878" or "6A1B10"))
		self.t:SetText(que == "ya" and "" or s)
		self.t:SetTextColor(Z.hex(que == "no" and "7A5A30" or "FFFFFF"))
		self.ok:SetShown(que == "ya")
	end
	f:Poner("hoy", n)
	return f
end
-- lo que hay que tocar en el programa: un filo dorado que late, y su número
local function senalar(p, x, y, w, h, n)
	local f = CreateFrame("Frame", nil, p)
	poner(f, x - 3, y - 3, w + 6, h + 6)
	f:SetFrameLevel(p:GetFrameLevel() + 5)
	for k, q in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
		local i = Z.imagen(f, BLANCO, "OVERLAY")
		i:SetVertexColor(Z.hex("FFD84A"))
		i:SetPoint(q[1])
		i:SetPoint(q[2])
		if k < 3 then i:SetHeight(2) else i:SetWidth(2) end
	end
	if n then globito(f, -9, -9, n) end
	p.senas = p.senas or {}
	table.insert(p.senas, f)
	return f
end
-- la ventana del programa, oscura como es
local function programa(c, y, h)
	local f = caja(c, X, y, CW, h, "242424", "101010")
	local b = caja(f, 1, 1, CW - 2, 21, "3E3E44")
	en(b, 9, 4, 12, "F0F0F0", "LEFT", 300):SetText("TradeSkillMaster")
	en(b, CW - 70, 4, 12, "D0D0D0", "RIGHT", 60):SetText("_    x")
	return f
end
local function campo(p, x, y, w, t, flecha)
	local f = caja(p, x, y, w, 22, "1A1A1E", "77777D")
	en(f, 8, 5, 12, "F0F0F0", "LEFT", w - 28):SetText(t)
	if flecha then poner(Z.imagen(f, "Interface\\ChatFrame\\ChatFrameExpandArrow", "ARTWORK"), w - 17, 5, 12, 12) end
	return f
end
local function tecla(p, x, y, w, t, c, ct)
	local f = caja(p, x, y, w, 23, c, nil)
	local s = en(f, 4, 5, 12, ct, "CENTER", w - 8)
	s:SetText(t)
	return f
end
-- lo que hay que hacer, numerado igual que en el dibujo. dos: en dos columnas
local function orden(c, y, L_, dos)
	for k, t in ipairs(L_) do
		local col, fila = dos and (k - 1) % 2 or 0, dos and math.floor((k - 1) / 2) or k - 1
		local x = X + col * 262
		globito(c, x, y + fila * 24, k)
		en(c, x + 26, y + 1 + fila * 24, 14, Z.TINTA, "LEFT", dos and 226 or CW - 28):SetText(t)
	end
end
local function nota(c, y, t, n) en(c, X, y, 12, Z.SUAVE, "LEFT", CW, n or 2):SetText(t) end

-- ---- los pasos: { título, qué dice el botón, lo que se dibuja }
local function tablero(c, y, que)
	local f = programa(c, y, que == "elegir" and 190 or 168)
	en(f, 12, 29, 12, "FFD84A", "LEFT", 90):SetText("DASHBOARD")
	en(f, 110, 29, 12, "D0D0D0", "LEFT", 360):SetText("BACKUPS    DATA EXPORT    SETTINGS")
	local bien = que == "bien"
	local e = caja(f, 12, 50, CW - 24, 36, "3E3E44")
	if bien then
		poner(Z.imagen(e, "Interface\\RaidFrame\\ReadyCheck-Ready", "ARTWORK"), 9, 6, 24, 24)
		en(e, 42, 4, 12, "FFFFFF", "LEFT", 400):SetText("Auction House Data Online")
		en(e, 42, 19, 11, "D0D0D0", "LEFT", 400):SetText("All Realms and Region Data Up to Date")
		senalar(f, 12, 50, CW - 24, 36, 1)
	else en(e, 14, 11, 12, "FFFFFF", "LEFT", 400):SetText("TradeSkillMaster") end
	local t = caja(f, 12, 92, CW - 24, 26, "3A3A40")
	en(t, 10, 7, 12, "D0D0D0", "LEFT", 100):SetText("Realm")
	en(t, 170, 7, 12, "D0D0D0", "LEFT", 100):SetText("Status")
	campo(t, CW - 24 - 166, 2, 160, que == "elegir" and "Classic Era" or "Forever", true)
	if que == "elegir" then
		senalar(f, 12 + CW - 24 - 166, 94, 160, 22, 1)
		for k, s in ipairs({ "Anniversary", "Classic Era", "Forever" }) do
			local x = caja(f, 12 + CW - 24 - 166, 98 + k * 20 + (k == 3 and 4 or 0), 160, 20, k == 3 and "5A5A30" or "1A1A1E")
			x:SetFrameLevel(f:GetFrameLevel() + 4)
			en(x, 8, 4, 12, "F0F0F0", "LEFT", 140):SetText(s)
			if k == 3 then senalar(x, 0, 0, 160, 20, 2) end
		end
	end
	if que == "agregar" then
		campo(f, 36, 126, 66, region(), true)
		campo(f, 118, 126, 220, reino() or "Tu reino (" .. letra() .. ")", true)
		tecla(f, 372, 126, 108, "Add Realm", "FFD84A", "201A08"):SetHeight(22)
		senalar(f, 36, 126, 66, 22, 1)
		senalar(f, 118, 126, 220, 22, 2)
		senalar(f, 372, 126, 108, 22, 3)
	elseif bien then
		en(f, 22, 124, 12, "F0F0F0", "LEFT", 155):SetText(region() .. " - " .. (reino() or "Tu reino (" .. letra() .. ")"))
		en(f, 182, 124, 12, "F0F0F0", "LEFT", 90):SetText("Up to Date")
		senalar(f, 176, 121, 84, 20, 2)
		en(f, 22, 146, 12, "FFD84A", "LEFT", 150):SetText("+ Add Realm")
	else en(f, 22, 126, 12, "FFD84A", "LEFT", 150):SetText("+ Add Realm") end
end
local function instalador(c, x, t, d, tilde, b, n)
	local f = caja(c, x, 52, 248, 158, "F2F2F2", "3A3A66")
	en(caja(f, 1, 1, 246, 21, "0E1060"), 8, 4, 11, "FFFFFF", "LEFT", 232):SetText("Instalación de TradeSkillMaster")
	en(caja(f, 1, 22, 246, 28, "FFFFFF"), 10, 8, 12, "101010", "LEFT", 230):SetText(t)
	local q = caja(f, 14, 76, tilde and 14 or 218, tilde and 14 or 22, "FFFFFF", "8A8A8A")
	if tilde then poner(Z.imagen(q, "Interface\\Buttons\\UI-CheckBox-Check", "ARTWORK"), -2, -2, 18, 18) end
	en(q, tilde and 22 or 7, tilde and 0 or 5, 12, "101010", "LEFT", 200):SetText(d)
	tecla(f, 150, 124, 86, b, "FFFFFF", "101010")
	senalar(f, 150, 124, 86, 23, n)
end
local copia
local P = {
	bajar = { "Descargalo", "Ya lo descargué", function(c)
		local m = caja(c, X, 48, CW, 32, "17100A", "8A6A3A")
		copia = CreateFrame("EditBox", nil, m)
		copia:SetPoint("TOPLEFT", 12, -7)
		copia:SetSize(CW - 90, 18)
		copia:SetFont(Z.letra(), 14, "")
		copia:SetTextColor(Z.hex("FFF0D0"))
		copia:SetAutoFocus(false)
		copia:SetText(DIRECCION)
		copia:SetScript("OnTextChanged", function(self, suya) if suya then self:SetText(DIRECCION) self:HighlightText() end end)
		copia:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
		copia:SetScript("OnMouseUp", function(self) self:SetFocus() self:HighlightText() end)
		copia:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
		en(m, CW - 84, 9, 12, "FFD84A", "RIGHT", 72):SetText("Ctrl + C")
		en(c, X, 87, 14, Z.TINTA, "LEFT", CW):SetText("Copiá la dirección y pegala en tu navegador.")
		local f = caja(c, X, 114, CW, 150, "151A2C", "101010")
		en(caja(f, 1, 1, CW - 2, 21, "E9EDF2"), 10, 4, 12, "303030", "LEFT", 300):SetText("tradeskillmaster.com/download")
		en(f, 0, 38, 20, "FFFFFF", "CENTER", CW):SetText("Download TSM")
		tecla(f, CW / 2 - 105, 88, 210, "Download for Windows", "2F4FE0", "FFFFFF"):SetHeight(26)
		senalar(f, CW / 2 - 105, 88, 210, 26, 1)
		orden(c, 278, { "Tocá " .. fuerte("Download for Windows") .. ". Es gratis: no elijas ningún plan." })
	end },
	instalar = { "Instalalo", "Ya se abrió", function(c)
		instalador(c, X, "Elegir lugar de instalación", "C:\\...\\TradeSkillMaster", false, "Siguiente >", 1)
		instalador(c, X + 260, "Finalizando", "Ejecutar TradeSkillMaster", true, "Terminar", 2)
		orden(c, 226, { "Abrí lo que descargaste y tocá " .. fuerte("Siguiente") .. ".", "Tocá " .. fuerte("Terminar") .. ": el programa se abre solo." })
		nota(c, 284, "¿Tenías un TSM viejo? Desinstalalo antes.")
	end },
	carpeta = { "Entrá y buscá tu WoW", "Ya está", function(c)
		local f = programa(c, 52, 190)
		poner(Z.imagen(f, I .. "INV_Misc_Bag_08", "ARTWORK", 0.07, 0.93, 0.07, 0.93), CW / 2 - 18, 36, 36, 36)
		en(f, 0, 82, 13, "FFFFFF", "CENTER", CW):SetText("Step 1: Select your WoW directory")
		campo(f, 94, 110, 320, "C:\\...\\World of Warcraft")
		tecla(f, 94, 146, 320, "Next", "FFD84A", "201A08")
		senalar(f, 94, 110, 320, 22, 2)
		senalar(f, 94, 146, 320, 23, 3)
		orden(c, 258, { "Entrá con tu cuenta de TSM, gratis, o con Discord.", "Mirá que diga la carpeta de tu WoW.", "Tocá " .. fuerte("Next") .. "." })
	end },
	reino = { "Elegí tu reino", "Ya lo elegí", function(c)
		local f, r, l = programa(c, 52, 190), reino(), letra()
		en(f, 0, 36, 13, "FFFFFF", "CENTER", CW):SetText("Select Primary Region & Realm for")
		en(f, CW / 2 - 40, 62, 14, "FFD84A", "CENTER", 80):SetText("Forever")
		campo(f, 104, 100, 70, region(), true)
		campo(f, 192, 100, 212, r or "Tu reino (" .. l .. ")", true)
		tecla(f, 169, 146, 170, "Next", "FFD84A", "201A08")
		senalar(f, CW / 2 - 40, 60, 80, 20, 1)
		senalar(f, 104, 100, 70, 22, 2)
		senalar(f, 192, 100, 212, 22, 3)
		senalar(f, 169, 146, 170, 23, 4)
		orden(c, 258, { "Esperá a que diga " .. fuerte("Forever") .. ".", "La región de tu cuenta.", r and fuerte(r) .. ": " .. (l == "H" and "Horda." or "Alianza.") or "Tu reino, con " .. fuerte("(" .. l .. ")") .. ".", "Tocá " .. fuerte("Next") .. "." }, true)
		nota(c, 314, (r and "" or "Hay cuatro: Normal, PvP, Roleplay y Roleplay PvP. (" .. l .. ") es " .. (l == "H" and "Horda" or "Alianza") .. ". ") .. "¿Dice otra versión de WoW? Dejala vacía y tocá Next.")
	end },
	elegir = { "Elegí Forever", "Ya dice Forever", function(c)
		tablero(c, 52, "elegir")
		orden(c, 258, { "Abrí la lista de la derecha.", "Tocá " .. fuerte("Forever") .. "." })
	end },
	agregar = { "Agregá tu reino", "Ya lo agregué", function(c)
		local r, l = reino(), letra()
		tablero(c, 52, "agregar")
		en(c, X, 230, 14, Z.TINTA, "LEFT", CW):SetText("Tocá " .. fuerte("+ Add Realm") .. " y se abre este renglón.")
		orden(c, 256, { fuerte("Region") .. ": la de tu cuenta.", r and fuerte("Realm") .. ": " .. r .. ". La " .. l .. " es de " .. (l == "H" and "Horda" or "Alianza") .. "." or fuerte("Realm") .. ": Normal, PvP, Roleplay o Roleplay PvP, con (" .. l .. ").", "Tocá " .. fuerte("Add Realm") .. "." })
	end },
	verde = { "Esperá el tilde verde", "Ya está verde", function(c)
		tablero(c, 52, "bien")
		orden(c, 236, { "El círculo está verde.", "Tu reino dice " .. fuerte("Up to Date") .. ": al día." })
		c.antes = en(c, X, 288, 12, Z.SUAVE, "LEFT", CW, 2)
	end },
	volver = { "Volvé a entrar al juego", "Entendido", function(c)
		Z.icono(c, 46, X + 4, 62):SetTexture(I .. "INV_Misc_Book_09")
		en(c, X + 66, 66, 16, Z.TINTA, "LEFT", CW - 70):SetText("Cerrá el juego y abrilo de nuevo.")
		en(c, X + 66, 88, 16, Z.TINTA, "LEFT", CW - 70):SetText("Yo leo las ventas solo.")
		nota(c, 134, "Dejá el programa abierto mientras jugás: así las ventas siguen al día.")
	end },
}
local CAMINOS = { nuevo = { "bajar", "instalar", "carpeta", "reino", "verde", "volver" }, tengo = { "elegir", "agregar", "verde", "volver" } }

-- ---- las hojas que no son un paso
local function paraQue(c)
	en(c, X, 44, 14, Z.TINTA, "LEFT", CW):SetText("Un programa gratis que trae cuánto se vende cada cosa.")
	for k, q in ipairs({ { "Sin TSM", "Ventas del " .. FOTO, "siempre las mismas", Z.TINTA, "D9BE86" }, { "Con TSM", "Ventas de hoy", "se ponen al día solas", Z.VERDE, "FFF3C8" } }) do
		local f = Z.marco(c, X + (k - 1) * 260, 80, 248, 156, q[5], 1, k == 2 and "3F8A3F" or "B09060")
		en(f, 0, 14, 16, Z.VINO, "CENTER", 248):SetText(q[1])
		local i = Z.icono(f, 46, 101, 40)
		i:SetTexture(I .. "INV_Potion_61")
		i:SetDesaturated(k == 1)
		en(f, 4, 98, 15, q[4], "CENTER", 240):SetText(q[2])
		en(f, 4, 120, 13, Z.SUAVE, "CENTER", 240):SetText(q[3])
	end
	nota(c, 256, "Así acierto más en qué se vende rápido. Los precios siguen saliendo de Auctionator.")
end
local function alDia(c)
	en(c, X, 44, 14, Z.TINTA, "LEFT", CW):SetText("Datos de " .. (G.Ventas.Edad() == 0 and "hoy" or G.Ventas.Edad() == 1 and "ayer" or "hace " .. G.Ventas.Edad() .. " días") .. ".")
	for k, t in ipairs({ "Programa instalado", "Reino agregado", "Datos recibidos", "Leídos en el juego" }) do
		local f = Z.renglon(c, k, X, 74 + (k - 1) * 44, CW, 43)
		f:EnableMouse(false)
		globito(f, 10, 9, "", 24):Poner("ya")
		en(f, 48, 13, 15, Z.VINO, "LEFT", 400):SetText(t)
	end
end
-- a quien ya lo tiene: qué pasó y cómo se arregla
local ARREGLO = {
	sindatos = { "TSM perdió sus datos", "El add-on está, pero sin datos. Suele pasar al actualizar todos los add-ons juntos: se borra lo que había guardado el programa.",
		{ "Cerrá el programa de TSM y abrilo de nuevo.", "Esperá el círculo verde.", "Tocá " .. fuerte("Ya está verde") .. ": el juego recarga y leo las ventas." }, "Para que no se repita: en WowUp, marcá los add-ons de TSM como ignorados. El programa los actualiza solo.", "Ya está verde" },
	vieja = { "El programa de TSM está cerrado", nil,
		{ "Abrí el programa de TSM.", "Esperá el círculo verde.", "Tocá " .. fuerte("Ya está verde") .. ": el juego recarga y leo las ventas." }, "Si lo dejás abierto mientras jugás, las ventas siguen al día solas.", "Ya está verde" },
	apagado = { "TSM está apagado", "Lo tenés instalado, pero el juego no lo carga.",
		{ "Salí a la pantalla de personajes.", "Abajo a la izquierda, tocá " .. fuerte("AddOns") .. ".", "Marcá los que empiezan con " .. fuerte("TradeSkillMaster") .. " y volvé a entrar." }, nil, nil },
}
local function arreglo(c, que)
	local q = ARREGLO[que]
	en(c, X, 46, 14, Z.TINTA, "LEFT", CW, 3):SetText(q[2] or "Las ventas que uso son de hace " .. G.Ventas.Edad() .. " días.")
	local m = Z.marco(c, X, 112, CW, 104, "FFF3C8", 0.7, "B09060")
	for k, t in ipairs(q[3]) do
		globito(m, 14, 14 + (k - 1) * 28, k)
		en(m, 42, 15 + (k - 1) * 28, 14, Z.TINTA, "LEFT", CW - 56):SetText(t)
	end
	if q[4] then nota(c, 234, q[4]) end
end

-- ---- la ventana
local v
local function hacer()
	v = Z.dialogo(UIParent, W + 40, H + 88)
	v:SetPoint("CENTER", 0, 20)
	v:SetFrameStrata("DIALOG")
	v:SetToplevel(true)
	v.papel = Z.marco(v, 20, 20, W, H, "EAD3A0", 1, "8A6A3A")
	v.t = en(v.papel, X, 13, 20, Z.VINO, "LEFT", 320, nil, true)
	v.g = {}
	for k = 1, 6 do v.g[k] = globito(v.papel, 0, 11, k, 24) end
	v.hojas = {}
	local y = H + 31
	v.bot = { Z.boton(v, 20, y, 270, 28, "", nil, function(self) self.hacer() end, 13), Z.boton(v, 306, y, 130, 28, "", nil, function(self) self.hacer() end, 13), Z.boton(v, W - 90, y, 110, 28, "", nil, function(self) self.hacer() end, 13) }
	v:SetScript("OnUpdate", function(self)
		local c = self.c
		if not (c and A.Prendido()) then return end
		local a = 0.72 + 0.28 * math.cos(GetTime() * 3.2)
		for _, s in ipairs(c.todas) do s:SetAlpha(a) end
	end)
	v:HookScript("OnHide", function() if copia then copia:ClearFocus() end end)
	A.Suena(v, "cerrar")
	_G.GrimorioDeOroTSM = v
	table.insert(UISpecialFrames, "GrimorioDeOroTSM")
	v:Hide()
end
local function juntar(f, S)
	for _, s in ipairs(f.senas or {}) do S[#S + 1] = s end
	for _, h in ipairs({ f:GetChildren() }) do juntar(h, S) end
	return S
end
-- clave: la hoja; fija: se arma una sola vez
local function hoja(clave, titulo, armar, paso, pasos, B)
	if v.c then v.c:Hide() end
	local c = v.hojas[clave]
	if not c then
		c = CreateFrame("Frame", nil, v.papel)
		c:SetAllPoints()
		armar(c)
		c.todas = juntar(c, {})
		v.hojas[clave] = c
	end
	v.c = c
	v.t.ancho = pasos > 0 and W - 2 * X - pasos * 30 or CW
	v.t:SetWidth(v.t.ancho)
	v.t:SetText(titulo)
	for k, g in ipairs(v.g) do
		g:SetShown(k <= pasos)
		if k <= pasos then
			g:ClearAllPoints()
			g:SetPoint("TOPLEFT", W - X - (pasos - k + 1) * 30 + 6, -11)
			g:Poner(k < paso and "ya" or k == paso and "hoy" or "no", k)
		end
	end
	for k, b in ipairs(v.bot) do
		b:SetShown(B[k] ~= nil and B[k] ~= false)
		if B[k] then
			b:Poner(B[k][1])
			b.hacer = B[k][2]
		end
	end
	c:Show()
	A.Ir(c, 0.2, function(t) c:SetAlpha(t) end, A.suave)
	if clave == "bajar" then
		copia:SetFocus()
		copia:HighlightText()
	elseif copia then copia:ClearFocus() end
end
local function cerrar() v:Hide() end
local camino, lugar
local function ir(n)
	local C = CAMINOS[camino]
	lugar = n
	if n < 1 then return T.ParaQue() end
	if n > #C then return cerrar() end
	local q = P[C[n]]
	hoja(C[n], q[1], q[3], n, #C, { { q[2], function() ir(n + 1) end }, false, { "Atrás", function() ir(n - 1) end } })
	local a = v.c.antes
	if a then a:SetText((camino == "nuevo" and "Al final tocá Go to Dashboard y vas a ver esto. " or "") .. "¿Dice \"not installed\"? Cerrá el programa y abrilo de nuevo.") end
end
function T.ParaQue()
	hoja("para", "Para qué sirve TSM", paraQue, 0, 0, { { "Instalarlo", function() camino = "nuevo" ir(1) end }, { "Ya lo tengo", function() camino = "tengo" ir(1) end }, { "Ahora no", cerrar } })
end
function T.Abrir()
	if not v then hacer() end
	Z.cerrarLista()
	v:Show()
	v:Raise()
	Z.sonar("abrir")
	G.DB.tsmVisto = true -- ya sabe que existe: el cartel no hace falta
	local como = T.Como()
	if como == "falta" then return T.ParaQue() end
	local agregar = { "Agregar mi reino", function() camino = "tengo" ir(1) end }
	if como == "dia" then
		if v.hojas.dia then v.hojas.dia:Hide() v.hojas.dia = nil end -- la fecha cambia
		return hoja("dia", "Las ventas están al día", alDia, 0, 0, { { "Cerrar", cerrar }, { "Para qué sirve", T.ParaQue } })
	end
	if v.hojas[como] then v.hojas[como]:Hide() v.hojas[como] = nil end
	local q = ARREGLO[como]
	hoja(como, q[1], function(c) arreglo(c, como) end, 0, 0, { q[5] and { q[5], function() ReloadUI() end } or { "Entendido", cerrar }, como ~= "apagado" and agregar, { "Ahora no", cerrar } })
end
function T.Ventana() return v end
-- para la autoprueba y las pruebas: todas las hojas, de a una
function T.Hojas()
	if not v then hacer() end
	local F = { { "para", T.ParaQue } }
	for _, c in ipairs({ "nuevo", "tengo" }) do for n, k in ipairs(CAMINOS[c]) do F[#F + 1] = { c .. " " .. k, function() camino = c ir(n) end } end end
	for k in pairs(ARREGLO) do F[#F + 1] = { k, function() hoja(k, ARREGLO[k][1], function(c) arreglo(c, k) end, 0, 0, { { ARREGLO[k][5] or "Entendido", cerrar }, { "Agregar mi reino", cerrar }, { "Ahora no", cerrar } }) end } end
	F[#F + 1] = { "dia", function() hoja("dia", "Las ventas están al día", alDia, 0, 0, { { "Cerrar", cerrar }, { "Para qué sirve", T.ParaQue } }) end }
	return v, F
end

-- ---- el aviso: una sola vez al abrir el libro, y un renglón en Inicio hasta que diga que no
function T.Aviso()
	if G.DB.tsmNo then return end
	local como = T.Como()
	if como == "dia" or como == "vieja" or como == "sindatos" and not G.Ventas.probado then return end
	local si = como == "falta"
	return { icono = "INV_Misc_Note_01", t = si and "Poné las ventas al día con TSM" or como == "apagado" and "TSM está apagado" or "TSM perdió sus datos", d = si and "Gratis, una sola vez. Te muestro cómo." or "Uso ventas del @VENTAS@. Te muestro cómo arreglarlo.", hacer = T.Abrir, no = function()
		G.DB.tsmNo = true
		L.Refrescar()
	end }
end
local cartel
local function mostrarCartel()
	if not cartel then
		-- el libro se oscurece detrás, para que se lea una sola cosa
		cartel = CreateFrame("Button", nil, _G.GrimorioDeOroLibro or UIParent)
		cartel:SetAllPoints()
		cartel:SetFrameLevel(L.Encima() + 20)
		local negro = Z.imagen(cartel, BLANCO, "BACKGROUND")
		negro:SetPoint("TOPLEFT", 8, -8)
		negro:SetPoint("BOTTOMRIGHT", -8, 8)
		negro:SetVertexColor(0, 0, 0)
		negro:SetAlpha(0.55)
		local d = Z.dialogo(cartel, 510, 148)
		d:SetPoint("CENTER", 0, 10)
		cartel.d = d
		local h = Z.marco(d, 20, 20, 470, 70, "EAD3A0", 1, "8A6A3A")
		en(h, 16, 13, 20, Z.VINO, "LEFT", 390, nil, true):SetText("¿Ponemos las ventas al día?")
		en(h, 16, 42, 13, Z.TINTA, "LEFT", 440):SetText("Con TSM, gratis, sé qué se vende hoy. Sin él uso ventas del @VENTAS@.")
		Z.boton(d, 20, 101, 300, 28, "Mostrame cómo", nil, function()
			cartel:Hide()
			T.Abrir()
		end, 13)
		Z.boton(d, 380, 101, 110, 28, "Ahora no", nil, function() cartel:Hide() end, 13)
		cartel:SetScript("OnShow", function(self) A.Ir(self, 0.22, function(t) self:SetAlpha(t) end, A.suave) end)
		A.AlCerrar(cartel)
		cartel:Hide()
	end
	cartel:Show()
	cartel.d:Show()
	Z.sonar("abrir")
end
T.Cartel = mostrarCartel
function T.CartelAbierto() return cartel and cartel:IsShown() and not cartel.yendo and cartel or nil end
local function puede()
	return not G.DB.tsmVisto and not G.DB.tsmNo and L.Abierto() and G.R and T.Como() == "falta" and not (G.Tutorial and G.Tutorial.Falta()) and not (G.Autoprueba and G.Autoprueba.Corriendo) and not InCombatLockdown()
end
function T.AlAbrir()
	if G.DB.tsmVisto or G.DB.tsmNo then return end
	C_Timer.After(1.4, function() -- cuando el libro ya se acomodó, y TSM tuvo tiempo de dar sus datos
		if not puede() then return end
		G.DB.tsmVisto = true
		mostrarCartel()
	end)
end
