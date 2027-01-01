-- "Tu paso, a la vista": con la ventana del oficio abierta, un cartel chico al lado dice en qué paso de la ruta estás.
-- Sale solo en las profesiones con "Fijar esta ruta" marcado. Al terminar el paso, le deja el lugar al aviso de Pasos.lua.
local _, G = ...
local PV = {}
G.PasoVista = PV
local Z, L, PA = G.Piezas_, G.Libro, G.Pasos
local en, visible = Z.en, G.Juego.visible
local ANCHO, ALTO, X = 300, 98, 58
local ROJO, CLARO = "FF8A70", "FFFFFF"
local OFICIO = { [171] = "Alquimia", [164] = "Herrería", [333] = "Encantamiento", [202] = "Ingeniería", [165] = "Peletería", [197] = "Sastrería", [186] = "Minería", [185] = "Cocina", [129] = "Primeros auxilios" }

local cartel
local cerrado = false -- lo cerró el jugador: no vuelve hasta que abra otra vez la ventana
local function hacer()
	local f = Z.dialogo(UIParent, ANCHO, ALTO, true)
	f:SetFrameStrata("HIGH") -- por debajo del aviso de paso terminado
	f:SetClampedToScreen(true)
	f.icono = Z.icono(f, 34, 14, 14)
	f.t = Z.sombra(en(f, X, 11, 16, Z.ORO, "LEFT", ANCHO - X - 32, nil, true))
	f.a = Z.sombra(en(f, X, 31, 13, CLARO, "LEFT", ANCHO - X - 12))
	f.barra = Z.avance(f, 14, 52, ANCHO - 28, 14)
	f.b = Z.sombra(en(f, 14, 70, 12, CLARO, "LEFT", ANCHO - 28))
	f.x = Z.botonImagen(f, ANCHO - 28, 4, 24, "Interface\\Buttons\\UI-Panel-MinimizeButton", function()
		cerrado = true
		f:Hide()
	end, "Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
	Z.ayuda(f.x, "Cerrar", "Vuelve a salir cuando abras de nuevo esta ventana. Para que no salga más: Opciones, \"Mostrar en qué paso de la ruta estás\".")
	f:HookScript("OnUpdate", function() PV.Seguir() end)
	f:Hide()
	return f
end
-- qué profesión está abierta; la de otro jugador o la de la hermandad no cuentan
local function abierta()
	local v = ProfessionsFrame
	if not (v and v:IsShown() and v:GetRight()) then return end
	if C_TradeSkillUI.IsTradeSkillLinked() or C_TradeSkillUI.IsTradeSkillGuild() then return end
	local i = C_TradeSkillUI.GetBaseProfessionInfo and C_TradeSkillUI.GetBaseProfessionInfo()
	return i and OFICIO[visible(i.professionID) or 0], v
end
-- En qué paso está: { t, a, icono, parte (0 a 1), b, falta }. Nada si la ruta no está fijada o ya terminó.
function PV.Paso(n)
	local R, sigo, v = G.R, G.PJ.sigo and G.PJ.sigo[n], G.Juego.Profesiones()[n]
	if not (R and sigo and v and R.P.prof[n]) then return end
	local s, tope = v[1], v[2]
	if s >= sigo.hasta then return end
	local e
	for _, x in ipairs(R.Ruta(n, sigo.hasta, sigo.modo, sigo.pasos).pasos) do if not e and x.b > s then e = x end end
	if not e then return end
	local desde = e.a -- la ruta se cuenta desde donde estás: el comienzo del paso es el que se fijó
	for _, x in ipairs(sigo.pasos or {}) do if e.r and x[3] == e.r.rid and x[1] <= s and x[2] > s then desde = math.min(desde, x[1]) end end
	local D = { t = "Hasta " .. e.b, parte = (s - desde) / math.max(1, e.b - desde), faltan = e.b - s, icono = "Interface\\Icons\\" .. G.IconoProf[n], falta = false }
	D.b = ""
	if e.r then
		D.a, D.icono = e.r.es, Z.iconoReceta(e.r)
		-- las cuentas del libro tardan unos segundos: mientras, se descuenta lo que ya subió
		local veces = math.max(e.b - s, (e.n or 0) - math.max(0, s - math.max(e.a, R.P.prof[n][1])))
		D.b = "Vas " .. s .. " de " .. e.b .. "." .. (veces == 1 and " Falta hacerla 1 vez." or " Falta hacerla " .. (e.suerte and "unas " or "") .. veces .. " veces.")
		if not e.r.sabida then D.b, D.falta = "Vas " .. s .. " de " .. e.b .. ". Todavía no sabés la receta.", true end
	else D.b, D.a = "Vas " .. s .. " de " .. e.b .. ".", n == "Minería" and "Extraer mineral" or "Sin receta para este tramo" end
	-- en el límite del rango ninguna receta da puntos: el paso es subir de rango
	if s >= tope and tope < 300 then
		local sig = math.floor(tope / 75 + 0.5) + 1
		local r = (G.Base.rangos[n] or {})[sig]
		D.icono, D.t, D.a = "Interface\\Icons\\" .. G.IconoProf[n], "Subí a " .. G.Pasos.RANGO[sig], "Llegaste a " .. tope .. ", el máximo de tu rango."
		D.falta = r ~= nil and UnitLevel("player") < r[4]
		D.b = D.falta and "Pide nivel " .. r[4] .. ". Tu nivel es " .. UnitLevel("player") .. "." or r and (r[5] == "L" and "Es un libro de " or r[5] == "M" and "Es una misión de " or "Lo enseña ") .. r[7] .. "." or ""
		D.parte, D.faltan = 1, nil
	end
	return D
end
function PV.Ver()
	local n, v = abierta()
	if not n then cerrado = false end
	local aviso = PA.Cartel()
	local D = n and not cerrado and not G.DB.sinPasoVista and not (aviso and aviso:IsShown()) and PV.Paso(n)
	if not D then
		if cartel then cartel:Hide() end
		return
	end
	cartel = cartel or hacer()
	local f = cartel
	f.icono:SetTexture(D.icono)
	f.t:SetText(D.t)
	f.a:SetText(D.a)
	f.barra:Poner(D.parte, D.faltan and Z.faltan(D.faltan) or "", n .. D.t)
	f.b:SetText(D.b)
	f.b:SetTextColor(Z.hex(D.falta and ROJO or CLARO))
	PV.Ubicar(f)
	if not f:IsShown() or f.yendo then f:Show() end
end
function PV.Cartel() return cartel end

-- ---- los carteles al lado de la ventana del oficio, sin tapar el libro ni otra ventana del juego
function PV.Ventana()
	local v = ProfessionsFrame
	return v and v:IsShown() and v:GetRight() and v or nil
end
-- Un cartel: a la derecha de la ventana; si ahí está el libro, abajo, arriba o a la izquierda. El primero donde entra sin tapar nada.
function PV.Ubicar(f)
	local v = PV.Ventana()
	if not v then return end
	local a, b, d, c = G.Junto.Caja(v)
	if not a then return end
	local W, H, w, h = UIParent:GetWidth(), UIParent:GetHeight(), f:GetWidth(), f:GetHeight()
	local T = G.Junto.Abiertas()
	T[#T + 1] = G.Junto.Libro()
	local x, y
	for _, q in ipairs({ { b + 6, c - 40 }, { a, d - 8 }, { a, c + 8 + h }, { a - 6 - w, c - 40 } }) do
		local sirve = q[1] >= 0 and q[1] + w <= W and q[2] <= H and q[2] - h >= 0
		for _, o in ipairs(T) do sirve = sirve and not G.Junto.Tapan({ q[1], q[1] + w, q[2] - h, q[2] }, o) end
		if sirve then
			x, y = q[1], q[2]
			break
		end
	end
	if not x then x, y = a, math.max(h, d - 8) end -- pantalla muy chica: abajo, sobre el borde de la ventana del oficio
	f:ClearAllPoints()
	f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
end
-- el libro se abrió, se cerró o cambió de lugar: los carteles lo siguen
function PV.Reubicar()
	for _, f in ipairs({ cartel or false, PA.Cartel() or false }) do if f and f:IsShown() then PV.Ubicar(f) end end
end
-- Mientras hay un cartel a la vista, va pegado a la ventana del oficio: al arrastrarla el juego no avisa, así que se mira dónde está en cada cuadro.
-- Se mira también el libro, que puede correrse después.
local antes = ""
local function donde(v)
	if not v then return "" end
	return string.format("%.1f %.1f %.1f %.1f ", visible(v:GetLeft()) or 0, visible(v:GetTop()) or 0, visible(v:GetRight()) or 0, visible(v:GetEffectiveScale()) or 0)
end
function PV.Seguir()
	local v = PV.Ventana()
	if not v then return end
	local l = L.Ventana()
	local d = donde(v) .. donde(l and l:IsShown() and l:GetLeft() and l)
	if d == antes then return end
	antes = d
	PV.Reubicar()
end
local function ver()
	local ok, e = pcall(PV.Ver)
	if not ok then G.Reporte.Falla("Tu paso", e) end
end

local f = CreateFrame("Frame")
for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_CLOSE", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_DATA_SOURCE_CHANGED", "SKILL_LINES_CHANGED" }) do pcall(f.RegisterEvent, f, e) end
local puesto
f:SetScript("OnEvent", function(_, evento)
	if not G.PJ then return end
	if evento == "TRADE_SKILL_SHOW" then cerrado = false end
	if ProfessionsFrame and not puesto then
		puesto = true
		-- un momento después: recién ahí la ventana tiene su lugar
		local function junto() C_Timer.After(0.1, function()
			PV.Reubicar()
			ver()
		end) end
		ProfessionsFrame:HookScript("OnShow", junto)
		ProfessionsFrame:HookScript("OnSizeChanged", junto) -- cambia de ancho según la hoja que muestre
		ProfessionsFrame:HookScript("OnHide", ver)
		junto()
	end
	C_Timer.After(0, ver) -- la ventana se acomoda después de avisar
end)
-- el aviso de paso terminado ocupa este lugar; al cerrarlo, vuelve el paso que sigue
local enganchado
hooksecurefunc(PA, "Mostrar", function()
	if cartel then cartel:Hide() end
	PV.Ubicar(PA.Cartel())
	if not enganchado then
		enganchado = true
		PA.Cartel():HookScript("OnHide", ver)
		local reloj = CreateFrame("Frame", nil, PA.Cartel()) -- aparte: el cartel cambia el suyo en cada aviso
		reloj:SetScript("OnUpdate", PV.Seguir)
	end
end)
-- con cuentas nuevas, o al marcar o quitar "Fijar esta ruta"
local seguido
hooksecurefunc(L, "Refrescar", function()
	if L.Ventana() and not seguido then
		seguido = true
		L.Ventana():HookScript("OnShow", PV.Reubicar)
		L.Ventana():HookScript("OnHide", PV.Reubicar)
	end
	if G.PJ and PV.Ventana() then
		ver()
		PV.Reubicar()
	end
end)
