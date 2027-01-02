-- Suma el consejo del Grimorio al cartel de cada objeto, en un solo renglón. Con Shift apretado, además, el porqué y qué cambia si te lo ponés.
local _, G = ...
local function linea(t, s, ...) t:AddLine(G.T(s), ...) end
local T = {}
G.Tooltip = T
local CLARO = { ["Subasta"] = "4fd45a", ["Fabricar"] = "ff9d3d", ["Para profesiones"] = "ff7ac6", ["Al vendedor"] = "6db3ff", ["Aprender"] = "c08bff", ["Usar"] = "5fd6d0", ["Guardar"] = "d9b877", ["No vale la pena"] = "b0b0b0" }

-- Qué hacer, en un renglón: { texto, color, cuánto dejan, de cuántas es ese monto }. Nada si no hay un consejo que sirva.
local function guardar(o)
	local n = o.tot > 1 and "Guardá " .. o.tot or "Guardalo"
	if G.PJ.nunca[o.id] then return "Lo marcaste para no vender" end
	if o.esMision and not o.misionHecha or o.guarda and o.libre <= 0 then return n .. ": es para una misión" end
	if o.unico then return n .. (G.R.dias and ": hoy nadie lo vende en la subasta" or ": no tengo su precio de subasta") end
	local w = o.why
	if w:find("^Es un encargo") then return n .. ": es para un encargo" end
	if w:find("^Tu mejor comida") then return n .. ": es tu mejor comida" end
	if w:find("^Es tu mejor escudo") then return n .. ": es tu mejor escudo" end
	if w:find("^Vas a poder aprenderla") or w:find("^Receta para") then return "Guardala: vas a poder aprenderla pronto" end
	local t = w:match("^(Te va a servir para subir [^.:]+)") or w:match("^(Te va a mejorar .-en el nivel %d+)")
	if t then return n .. ": " .. t:gsub("^%u", string.lower) end
	if w:find("misión", 1, true) and not w:find("Conservalo", 1, true) and not w:find("Si no es", 1, true) then return n .. ": es para una misión" end
end
function T.Consejo(id, link)
	local R = G.R
	if not R or not id then return end
	local o = R.De(id, link)
	if not o or o.act == "" then
		local q = R.pr(id)
		return q and q.ut ~= "" and { "Te sirve para subir " .. q.ut, CLARO["Para profesiones"] } or nil
	end
	local a, n, c = o.act, math.max(0, o.libre or 0), CLARO[o.act]
	local queda = o.tot - n
	if a == "Subasta" or a == "Al vendedor" then
		local uno = a == "Subasta" and n > 1 and (o.solo or G.Ventas.PorVez(o) == 1) -- se publica una sola por vez: se dice el monto de una
		local t = (n == 1 and queda == 0 and "Vendelo " or "Vendé " .. (uno and "de a una " or n .. " ")) .. (a == "Subasta" and "en la subasta" or "al vendedor") .. (a == "Subasta" and not uno and n > G.Ventas.PorVez(o) and ", de a " .. G.Ventas.PorVez(o) or "") .. (queda > 0 and " y guardá " .. queda or "")
		return { t, c, uno and (o.solo and o.real or o.neto) or o.val, uno and "cada una" or n > 1 and "por " .. n or nil }
	elseif a == "Fabricar" then
		local r = o.crf or o.hac
		local f = o.fabrica and o.fabrica[1]
		if f then return { "Usá " .. f.n .. " para " .. (f.r.es:find("^Fundir ") and "fundir " .. f.r.es:sub(8) or "fabricar " .. f.r.es), c } end
		if o.crf and o.crf.go then return { "Con esto " .. (o.crf.es:find("^Fundir ") and "fundí " .. o.crf.es:sub(8) or "fabricá " .. o.crf.es), c, o.crf.go, "ganás, cada vez" } end
		if r and o.plan > 0 then return { (r.es:find("^Fundir") and "Fundí " or "Usá ") .. o.plan .. " para subir " .. (o.mot and o.mot.p or r.p), c } end
	elseif a == "Para profesiones" then
		return { "Guardá " .. (o.plan > 0 and o.plan or o.tot) .. " para " .. (o.mot and o.mot.p or o.para), c }
	elseif a == "Aprender" then return { "Aprendela: ya podés", c }
	elseif a == "No vale la pena" then return { "No vale la pena venderlo", c }
	elseif a == "Usar" then
		local t = o.why:match("^(Equip[^:%.]+)")
		return t and { t, c } or nil
	elseif a == "Guardar" then
		local t = guardar(o)
		return t and { t, c } or nil
	end
end
-- el porqué, con Mayús
function T.PorQue(id, link)
	local o = G.R and G.R.De(id, link)
	if not o or o.act == "" then return end
	return o.why, (o.banco or 0) > 0 and "Tenés " .. o.bolsas .. " en las bolsas y " .. o.banco .. " en el banco." or nil
end
local RAYA = "|TInterface\\AddOns\\GrimorioDeOro\\Arte\\RayaFina.tga:4:180:0:0:256:8:0:256:0:8:190:146:60|t"
local LIBRO = "|TInterface\\Icons\\INV_Misc_Book_09:18:18:0:0:64:64:5:59:5:59|t "
local SUAVE = "|cffdecaa0"

-- ---- el cartel de una pieza: la barra contra la que llevás, lo que gana, lo que pierde y un solo aviso. El mismo en el libro y en las bolsas
local ARTE = "|TInterface\\AddOns\\GrimorioDeOro\\Arte\\"
local ANCHO = 130 -- lo que mide la barra entera: la mejor de las dos
local CORTO = { dps = "daño/s", pro = "efecto", ap = "P. de ataque", rap = "P. a distancia", sp = "P. con hechizos", sd = "Daño de hechizos", sar = "D. Arcano", sfu = "D. de Fuego", sfr = "D. de Escarcha", ssa = "D. Sagrado", sna = "D. de Naturaleza", sso = "D. de Sombras", mp5 = "Maná cada 5 s", barm = "Armadura extra" }
local RELOJ, CANDADO, LLAMA = "|TInterface\\Icons\\INV_Misc_PocketWatch_01:15:15:0:0:64:64:5:59:5:59|t ", ARTE .. "Candado.tga:15:15|t ", "|TInterface\\GossipFrame\\AvailableQuestIcon:15:15|t "
T.ICONOS = { reloj = RELOJ, candado = CANDADO, ojo = LLAMA }
local function tramo(w, color) return w > 0 and ARTE .. "Medida.tga:12:" .. w .. ":0:0:16:16:0:16:0:16:" .. color .. "|t" or "" end
-- de la tuya a la nueva: marrón lo que se queda, verde lo que agrega, rojo lo que se pierde
function T.Barra(base, suma)
	local tope = math.max(base, base + suma, 0.01)
	local queda = math.floor(ANCHO * math.max(0, math.min(base, base + suma)) / tope + 0.5)
	return tramo(queda, "199:140:80") .. tramo(ANCHO - queda, suma >= 0 and "104:214:64" or "214:70:52")
end
-- con la comparación del juego al lado, los números ya están ahí
local function juegoCompara()
	return IsModifiedClick and IsModifiedClick("COMPAREITEMS") or C_CVar.GetCVar("alwaysCompareItems") == "1"
end
-- q: { m = la mejora, C = G.Cambios, aviso = { ícono, texto } }
function T.Pintar(tooltip, q)
	local m, C = q.m, q.C or {}
	tooltip:AddLine(RAYA)
	if not m.efecto then
		local base, rinde = G.Contra(m)
		local t, color = G.CuantoDe(m), "7CFF6A"
		if m.suma < -0.5 then
			if rinde and rinde > -G.CASI then t, color = "Casi igual", "D8D0C0" else t, color = rinde and "-" .. math.floor(math.min(1, -rinde) * 100 + 0.5) .. "%" or "Te resta", "FF6A5A" end
		elseif m.suma <= 0.5 then t, color = base > 0 and "Casi igual" or "No te suma", "D8D0C0"
		elseif not rinde then t = G.SinTuya(m)
		elseif t == "Casi igual" then color = "D8D0C0" end
		if base > 0 or m.suma > 0.5 then t = T.Barra(base, m.suma) .. "  |cff" .. color .. G.T(t) .. "|r" else t = "|cff" .. color .. G.T(t) .. "|r" end
		tooltip:AddLine(t)
		-- en las armas, aparte y más chico: cuánto cambia el daño entero. El número de arriba es contra la otra arma
		local d = m.pega and not (m.vacio and m.ranura ~= 17) and math.floor(math.abs(m.pega) * 100 + 0.5) or 0
		if d > 0 then tooltip:AddLine(SUAVE .. G.T("Tu daño " .. (m.pega > 0 and "sube" or "baja") .. " cerca de " .. d .. "%") .. "|r") end
	end
	local solo = not m.vacio and juegoCompara()
	for _, sube in ipairs({ true, false }) do
		local L = {}
		for _, c in ipairs(C) do
			if c.sube == sube and not (solo and c.n ~= "pro") and #L < 6 then L[#L + 1] = ARTE .. "Signos.tga:10:10:0:0:64:32:" .. (sube and "0:32:0:32:92:255:74" or "32:64:0:32:255:106:90") .. "|t " .. G.T(c.t:sub(2):match("^%S+") .. " " .. (CORTO[c.n] or G.NombreNumero[c.n] or c.n)) end
		end
		for k = 1, #L, 3 do tooltip:AddLine(table.concat(L, "   ", k, math.min(#L, k + 2)), sube and 0.36 or 1, sube and 1 or 0.42, sube and 0.29 or 0.35) end
	end
	if q.aviso then tooltip:AddLine((T.ICONOS[q.aviso[1]] or "") .. G.T(q.aviso[2]), 1, 0.82, 0.3, true) end
end
-- el cartel de una pieza del libro: lo del juego y, debajo, lo nuestro
function T.Pieza(f, id, q)
	T.de, T.hecho = { f = f, id = id, q = q }, nil
	GameTooltip:SetItemByID(id)
	if not T.hecho and T.de then T.Pintar(GameTooltip, q) end
end
function T.Soltar() T.de = nil end
-- en las bolsas, con Mayús
function T.Comparar(tooltip, id, link, lineas)
	local suma, r, pieza, st, _, nota, pega, no = G.ValorPieza(id, link, lineas)
	if not suma then return end
	local e = G.R.equipo
	local antes = e.puesto[r]
	if antes and antes.id == id and G.Juego.Variante(antes.link) == G.Juego.Variante(link) then return end
	local m, L = { suma = suma, pega = pega, ranura = r, p = pieza, vacio = not (antes and antes.id) }, G.Cambios(st, antes and antes.st, e.rama.peso)
	local tope
	for _, c in ipairs(L) do if c.tope then tope = tope or "Ya llegaste al tope de " .. G.NombreNumero[c.n] .. ": casi no te suma" end end
	local nivel = math.max(pieza.req or 0, 0)
	T.Pintar(tooltip, { m = m, C = L, aviso = no and { "ojo", no } or nivel > (G.Juego.visible(UnitLevel("player")) or 60) and { "candado", "Desde el nivel " .. nivel } or nota and { "ojo", (nota:gsub("%.$", "")) } or tope and { "ojo", tope } or nil })
end

local function agregar(tooltip, data)
	if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
	local visible = G.Juego.visible
	local id = data and visible(data.id)
	if not id then return end
	local d = tooltip == GameTooltip and T.de
	if d and d.id == id and (not tooltip.GetOwner or tooltip:GetOwner() == d.f) then
		T.hecho = true
		return T.Pintar(tooltip, d.q)
	end
	local link = visible(data.hyperlink)
	local mayus = T.siempre or IsShiftKeyDown()
	local c = not G.DB.sinConsejo and T.Consejo(id, link)
	if c then
		tooltip:AddLine(RAYA)
		local r, g, b = G.Piezas_.hex(c[2])
		tooltip:AddDoubleLine(LIBRO .. G.T(c[1]), (c[3] or 0) > 0 and (c[4] and SUAVE .. G.T(c[4]) .. ":|r " or "") .. G.Plata(c[3]) or " ", r, g, b, 1, 1, 1)
		if mayus then
			local por, hay = T.PorQue(id, link)
			if por then linea(tooltip, por, 0.87, 0.79, 0.63, true) end
			if hay then linea(tooltip, hay, 0.87, 0.79, 0.63, true) end
		end
	end
	if T.siempre or not G.DB.sinComparar and mayus then T.Comparar(tooltip, id, link, data.lines) end
end

-- El juego compara solo, sin apretar nada, si está prendido "alwaysCompareItems". Acá va solo con Shift.
function T.Reglas()
	if G.DB.sinComparar then
		if G.DB.comparabaAntes then C_CVar.SetCVar("alwaysCompareItems", G.DB.comparabaAntes) end
		G.DB.comparabaAntes = nil
	elseif not G.DB.comparabaAntes then
		G.DB.comparabaAntes = C_CVar.GetCVar("alwaysCompareItems") or "0"
		C_CVar.SetCVar("alwaysCompareItems", "0")
	end
end
function T.Conectar()
	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, agregar)
	pcall(T.Reglas)
	local f = CreateFrame("Frame")
	f:RegisterEvent("MODIFIER_STATE_CHANGED")
	f:SetScript("OnEvent", function(_, _, tecla)
		if G.DB.sinComparar and G.DB.sinConsejo or not (tecla == "LSHIFT" or tecla == "RSHIFT") then return end
		if GameTooltip:IsShown() and GameTooltip.RefreshData and GameTooltip.GetItem and (select(2, GameTooltip:GetItem())) then pcall(GameTooltip.RefreshData, GameTooltip) end
	end)
end
