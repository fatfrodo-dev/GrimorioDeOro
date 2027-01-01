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

-- Con Shift: lo que suma, lo que resta y contra qué pieza tuya se compara
function T.Comparar(tooltip, id, link, lineas)
	local suma, r, pieza, st, _, nota, _, no = G.ValorPieza(id, link, lineas)
	if not suma then return end
	local e = G.R.equipo
	local antes = e.puesto[r]
	if antes and antes.id == id and G.Juego.Variante(antes.link) == G.Juego.Variante(link) then return end
	tooltip:AddLine(" ")
	linea(tooltip, antes and antes.nombre and "En lugar de " .. antes.nombre or "Al equiparlo (espacio libre: " .. (G.NombreRanura[r] or "") .. ")", 1, 0.82, 0, true)
	local L = G.Cambios(st, antes and antes.st, e.rama.peso)
	for k = 1, math.min(8, #L) do
		local c = L[k]
		if c.sube then linea(tooltip, "Suma  " .. c.t:sub(2) .. (c.tope and " (ya llegaste al tope)" or ""), 0.3, 1, 0.35) else linea(tooltip, "Resta  " .. c.t:sub(2), 1, 0.4, 0.35) end
	end
	if #L == 0 then linea(tooltip, "No cambia nada.", 0.8, 0.8, 0.8) end
	if no then linea(tooltip, no .. ".", 0.8, 0.8, 0.8, true) elseif antes and antes.id and #L > 0 and G.EsCasi({ suma = suma, ranura = r, p = pieza }, e) then linea(tooltip, G.PorQueCasi(suma, L, e.rama.nombre), 0.8, 0.8, 0.8, true) elseif suma > 0.5 then linea(tooltip, G.FraseDe({ suma = suma, vacio = not (antes and antes.id), ranura = r, p = pieza }, "la que llevás") .. ". Para " .. e.rama.nombre .. ".", 0.3, 1, 0.35) elseif suma < -0.5 then linea(tooltip, "Para " .. e.rama.nombre .. " es peor que lo que llevás.", 1, 0.4, 0.35) else linea(tooltip, "Para " .. e.rama.nombre .. " es casi lo mismo.", 0.8, 0.8, 0.8) end
	if nota then linea(tooltip, nota, 0.9, 0.9, 0.9, true) end
end

local function agregar(tooltip, data)
	if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
	local visible = G.Juego.visible
	local id = data and visible(data.id)
	if not id then return end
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
