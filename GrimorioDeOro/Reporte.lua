-- "Reportar un problema": arma un texto para copiar. No manda nada a ningún lado, y no lleva nombre de cuenta, de personaje ni de reino.
local _, G = ...
local Rp = {}
G.Reporte = Rp
local Z = G.Piezas_
local en = Z.en
local MAX = 10

-- saca el nombre y el reino por si aparecen dentro de un error
local function limpio(s)
	s = tostring(s)
	local nombre, apellido = UnitName("player")
	for _, n in pairs({ nombre, apellido, GetRealmName and GetRealmName() }) do
		n = G.Juego.visible(n)
		if type(n) == "string" and #n > 1 then s = s:gsub(n:gsub("(%W)", "%%%1"), "(oculto)") end
	end
	return (s:gsub("[Aa]ccount[\\/][^\\/]+", "Account/(oculto)"):gsub("|", "||"))
end
-- los últimos errores del libro quedan guardados, así se pueden contar otro día
function Rp.Falla(donde, e)
	local F = G.DB.fallas or {}
	G.DB.fallas = F
	local t = donde .. ": " .. limpio(e):sub(1, 400)
	if F[#F] and F[#F].t == t then F[#F].n = F[#F].n + 1 return end
	F[#F + 1] = { t = t, n = 1, hora = date("%d/%m %H:%M"), version = C_AddOns.GetAddOnMetadata("GrimorioDeOro", "Version") or "?" }
	while #F > MAX do table.remove(F, 1) end
end

local function hay(n) return C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(n) and n .. " " .. (C_AddOns.GetAddOnMetadata(n, "Version") or "") or nil end
function Rp.Texto()
	local R, T = G.R, {}
	local function l(t) T[#T + 1] = t end
	local version, build = GetBuildInfo()
	l("Grimorio del Aventurero " .. (C_AddOns.GetAddOnMetadata("GrimorioDeOro", "Version") or "?") .. ", juego " .. tostring(version) .. (build and " (" .. build .. ")" or "") .. ", " .. (GetLocale and GetLocale() or "?"))
	if R then
		l(R.P.clase .. " " .. R.P.raza .. ", nivel " .. R.P.nivel .. ", " .. (R.P.horda and "Horda" or "Alianza"))
		local p = {}
		for _, n in ipairs(R.profs) do p[#p + 1] = n .. " " .. R.P.prof[n][1] .. "/" .. R.P.prof[n][2] end
		l("Profesiones: " .. (p[1] and table.concat(p, ", ") or "ninguna"))
		l("Objetos: " .. #R.items .. ". Recetas: " .. R.P.cuantas .. ". Precios: " .. (R.dias and "de hace " .. R.dias .. " días" or "sin escaneo") .. ". Banco: " .. (G.Juego.bancoVivo and "a distancia" or G.PJ.banco and "guardado" or "sin ver") .. ".")
	else l("Todavía no había terminado de leer.") end
	l("Página: " .. (G.Libro.Actual() or "?") .. ". Tamaño: " .. math.floor((G.DB.escala or G.Libro.Ventana():GetScale()) * 100 + 0.5) .. "%.")
	local o = {}
	for _, n in ipairs({ "Auctionator", "TradeSkillMaster", "Bagnon", "Journalator", "Scrap" }) do o[#o + 1] = hay(n) end
	l("Otros add-ons: " .. (o[1] and table.concat(o, ", ") or "ninguno de los que uso") .. ".")
	if G.error then l("Error en las cuentas: " .. limpio(G.error):sub(1, 160)) end
	if G.falla then l("Falló una página: " .. limpio(G.falla):sub(1, 160)) end
	-- solo los de esta versión: los de antes ya se corrigieron
	local F, esta = {}, C_AddOns.GetAddOnMetadata("GrimorioDeOro", "Version") or "?"
	for _, e in ipairs(G.DB.fallas or {}) do if e.version == esta then F[#F + 1] = e end end
	l(F[1] and "Últimos errores:" or "Errores anotados: ninguno.")
	-- se guardan más, pero acá van los tres últimos y cortos, para que el texto entre en la hoja
	for k = math.max(1, #F - 2), #F do
		local e = F[k]
		l("- " .. e.hora .. " (" .. e.version .. (e.n > 1 and ", " .. e.n .. " veces" or "") .. ") " .. e.t:sub(1, 160))
	end
	local B = G.DB.bloqueos or {}
	local b = B[#B]
	if type(b) == "table" and b.version == esta then l("El juego bloqueó: " .. tostring(b.que) .. " (" .. tostring(b.hora) .. ", " .. tostring(b.n) .. (b.n == 1 and " vez" or " veces") .. (b.banco and ", después de abrir el banco" or "") .. ").") end
	return table.concat(T, "\n")
end

local v
function Rp.Abrir()
	if not v then
		v = Z.dialogo(UIParent, 500, 470)
		v:SetPoint("CENTER", 0, 20)
		v:SetFrameStrata("DIALOG")
		v:SetToplevel(true)
		local h = Z.marco(v, 20, 20, 460, 390, "EAD3A0", 1, "8A6A3A")
		en(h, 16, 12, 20, Z.VINO, "LEFT", 420, nil, true):SetText("Reportar un problema")
		en(h, 16, 40, 12, Z.TINTA, "LEFT", 428, 3):SetText("Contá qué pasó al principio del texto, elegí \"Seleccionar todo\" y copialo con Ctrl + C. No se envía solo, y no incluye tu nombre, tu cuenta ni tu reino.")
		local m = Z.marco(h, 16, 88, 428, 286, "FFF6DC", 0.8, "8A6A3A")
		m:EnableMouse(true)
		local e = CreateFrame("EditBox", nil, m)
		e:SetPoint("TOPLEFT", 10, -8)
		e:SetPoint("BOTTOMRIGHT", -10, 8)
		e:SetMultiLine(true)
		e:SetAutoFocus(false)
		e:SetFont(Z.letra(), 11, "")
		e:SetTextColor(Z.hex(Z.TINTA))
		e:SetMaxLetters(4000)
		e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
		m:SetScript("OnMouseUp", function() e:SetFocus() end)
		v.e = e
		Z.boton(v, 20, 420, 220, 28, "Seleccionar todo", nil, function()
			e:SetFocus()
			e:HighlightText()
		end, 13)
		Z.boton(v, 380, 420, 100, 28, "Cerrar", nil, function() v:Hide() end, 13)
		v:SetScript("OnHide", function() Z.sonar("cerrar") end)
		_G.GrimorioDeOroReporte = v
		table.insert(UISpecialFrames, "GrimorioDeOroReporte")
	end
	v.e:SetText(G.T("Qué estaba haciendo: \nQué esperaba y qué pasó: \n\n" .. Rp.Texto()))
	v:Show()
	v:Raise()
	v.e:SetFocus()
	v.e:SetCursorPosition(#"Qué estaba haciendo: ")
	Z.sonar("abrir")
end
