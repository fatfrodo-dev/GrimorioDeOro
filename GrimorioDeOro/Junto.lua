-- El libro al lado de las ventanas del juego, como una más: personaje, vendedor, banco, correo, subasta, oficios, instructor y las demás.
-- No hay una lista de ventanas: el juego lleva la suya (UIPanelWindows) y acá solo se la mira. Nunca se mueve ni se toca ninguna, solo el libro.
-- Quedan afuera las de otros add-ons, que tienen su propio lugar, y estas:
local _, G = ...
local J = {}
G.Junto = J
local L = G.Libro
local visible = G.Juego.visible
local AFUERA = {
	FlightMapFrame = true, -- el de los vuelos
	LootFrame = true, -- el botín se abre a cada rato y sale donde está el mouse
}
local CENTRO = { center = true, full = true } -- las del medio de la pantalla y las que la ocupan entera: menú, opciones, ayuda

-- Las dos más grandes: el mapa con las misiones (en Forever son una sola ventana, teclas M y L) y la de talentos y hechizos.
-- Si al lado no entra el libro, se aparta y vuelve al cerrarlas, igual que con el mapa que abre él.
local GRANDES = { "WorldMapFrame", "PlayerSpellsFrame" }

-- lo que ocupa una ventana, con las pestañas que tenga pegadas a la derecha: izquierda, derecha, abajo y arriba, en la medida de la pantalla
function J.Caja(v)
	local izq, der, abajo, arriba = visible(v:GetLeft()), visible(v:GetRight()), visible(v:GetBottom()), visible(v:GetTop())
	if not (izq and der and abajo and arriba) then return end
	local borde = der
	for _, h in ipairs({ v:GetChildren() }) do
		if not (h.IsForbidden and h:IsForbidden()) and h:IsShown() then
			local a, b = visible(h:GetLeft()), visible(h:GetRight())
			if a and b and a > borde - 12 and b > der and b - a < 90 then der = b end
		end
	end
	local e = v:GetEffectiveScale() / UIParent:GetEffectiveScale()
	return izq * e, der * e, abajo * e, arriba * e
end
-- las ventanas del juego a la vista
function J.Abiertas()
	local T, W, H = {}, UIParent:GetWidth(), UIParent:GetHeight()
	for n, x in pairs(UIPanelWindows or {}) do
		local v = not AFUERA[n] and type(x) == "table" and not CENTRO[x.area or ""] and _G[n]
		-- Bagnon y TradeSkillMaster esconden la del juego sin cerrarla: transparente, diminuta o fuera de la pantalla
		if type(v) == "table" and v.IsVisible and not (v.IsForbidden and v:IsForbidden()) and v:IsVisible() and (visible(v:GetEffectiveAlpha()) or 1) > 0.1 then
			local a, b, c, d = J.Caja(v)
			if a and b - a >= 150 and d - c >= 150 and b > 20 and a < W - 20 and d > 20 and c < H - 20 then T[#T + 1] = { n = n, v = v, a, b, c, d } end
		end
	end
	table.sort(T, function(p, q) return p.n < q.n end)
	return T
end
function J.Tapan(p, q) return p[1] < q[2] - 0.5 and p[2] > q[1] + 0.5 and p[3] < q[4] - 0.5 and p[4] > q[3] + 0.5 end
function J.Libro()
	local l = L.Ventana()
	if not (l and l:IsShown() and l:GetLeft()) then return end
	local e = l:GetEffectiveScale() / UIParent:GetEffectiveScale()
	return { l:GetLeft() * e, l:GetRight() * e, l:GetBottom() * e, l:GetTop() * e }
end

local mano = false -- lo moviste o le cambiaste el tamaño con estas ventanas abiertas: queda donde lo dejaste hasta que se cierren, y después vuelve a su lugar
local avisada, equipo = false, nil
local function puesta(n) -- abierta, aunque esté escondida toda la interfaz
	local v = _G[n]
	return type(v) == "table" and v.IsShown and visible(v:IsShown()) == true
end
-- la grande que está a la vista, con su ancho y su alto; nada si no hay
local function hayGrande(T)
	for _, x in ipairs(T) do for _, n in ipairs(GRANDES) do if x.n == n then return { n = n, w = x[2] - x[1], h = x[4] - x[3] } end end end
end
local grande -- la que había la última vez que se miró
local function crecio(hay) return hay and (not grande or grande.n ~= hay.n or hay.w > grande.w + 2 or hay.h > grande.h + 2) end -- apareció, o se agrandó (el mapa a pantalla completa)
-- El libro se apartó: se mira cada tanto si la ventana sigue abierta. Se mira y no se engancha nada, para no meterse en ventanas del juego.
local espera = CreateFrame("Frame")
espera:Hide()
local resta = 0
espera:SetScript("OnUpdate", function(self, dt)
	resta = resta - dt
	if resta > 0 then return end
	resta = 0.1
	if InCombatLockdown() then return end -- en combate no aparece solo: vuelve al terminar
	for _, n in ipairs(GRANDES) do if puesta(n) then return end end
	self:Hide()
	if not L.Abierto() then L.Abrir() end
end)
-- El libro se había cerrado para dejar lugar y ya puede volver: ahora mismo o, si hay una grande a la vista o un combate, cuando terminen.
function J.Regresar()
	if L.Abierto() then return end
	local ya = not InCombatLockdown()
	for _, n in ipairs(GRANDES) do ya = ya and not puesta(n) end
	if ya then L.Abrir() else espera:Show() end
end
local function apartar()
	resta = 0.1
	espera:Show()
	L.Ventana():Hide()
end
-- pedido: el libro lo acaba de abrir el jugador, con esas ventanas ya a la vista
local function acomodar(T, pedido)
	if not T[1] then
		mano = false
		L.Volver()
	elseif not mano then
		local u, tapa, mio = { T[1][1], T[1][2], T[1][3], T[1][4] }, false, J.Libro()
		for _, x in ipairs(T) do
			u[1], u[2], u[3], u[4] = math.min(u[1], x[1]), math.max(u[2], x[2]), math.min(u[3], x[3]), math.max(u[4], x[4])
			tapa = tapa or mio and J.Tapan(x, mio)
		end
		-- si no se tapan, no salta: ni desde el lugar que le elegiste, ni cuando ya está al lado con su tamaño
		local suyo = L.Suyo()
		if tapa or suyo and L.Ventana():GetScale() < suyo - 0.001 or not suyo and not G.DB.lugar then
			local entro = L.AlLado({ GetLeft = function() return u[1] end, GetRight = function() return u[2] end, GetTop = function() return u[4] end, GetEffectiveScale = function() return UIParent:GetEffectiveScale() end })
			if entro == false and tapa and hayGrande(T) then
				if not pedido then return apartar() end
				mano = true -- lo pidió con el mapa abierto: se queda encima
			elseif entro == false and tapa and not avisada then
				avisada = true
				G.Decir("En tu pantalla no entran a la vez el libro y " .. (#T > 1 and "esas ventanas" or T[1].n == "CharacterFrame" and "la ventana del personaje" or "esa ventana") .. ", así que una queda tapada. Podés achicar el libro desde Opciones o arrastrando su esquina.")
			end
		end
	end
	G.PasoVista.Reubicar()
end
local function firma(T)
	local F = {}
	for k, x in ipairs(T) do F[k] = string.format("%s %.0f %.0f %.0f %.0f", x.n, x[1], x[2], x[3], x[4]) end
	return table.concat(F, ";")
end
-- Se mira varias veces por segundo mientras el libro está abierto, y se acomoda recién cuando todo se queda quieto: al abrirse,
-- las ventanas cambian de lugar y de ancho, y al hablar con alguien se cierra una y se abre otra. Así el libro no salta.
-- No alcanza con engancharse a cuando se abren: otro add-on puede cambiarle eso a la ventana del juego.
local vista, hecha, quieta, falta = "", "", 0, 0
local function mirar(_, dt)
	falta, quieta = falta - dt, quieta + dt
	if falta > 0 then return end
	falta = 0.1
	if InCombatLockdown() or not L.Abierto() then return end -- al salir del combate, lo que haya cambiado
	local T = J.Abiertas()
	local f = firma(T)
	if f ~= vista then
		vista, quieta = f, 0
	elseif f ~= hecha and quieta >= (f == "" and 0.4 or 0.2) then
		hecha = f
		local hay = hayGrande(T)
		if crecio(hay) then mano = false end -- aunque lo hayas movido vos: estas tapan todo
		grande = hay
		acomodar(T)
	end
	-- "Mi personaje" cambia su botón según esté o no la ventana del juego
	local hay = L.EquipoAbierto()
	if hay ~= equipo then
		equipo = hay
		if L.Actual() == "Mi personaje" then L.Refrescar(true) end
	end
end
-- al abrir el libro con ventanas a la vista, sale directo en su lugar
function J.AlAbrir()
	mano, equipo = false, L.EquipoAbierto()
	espera:Hide()
	local T = J.Abiertas()
	grande = hayGrande(T)
	if InCombatLockdown() then
		vista, hecha, mano = "", "", grande ~= nil
		return
	end
	vista = firma(T)
	hecha = vista
	if T[1] then acomodar(T, true) end
end
function J.Vigilar(libro)
	CreateFrame("Frame", nil, libro):SetScript("OnUpdate", mirar)
	libro:HookScript("OnDragStop", function()
		if hecha == "" then return end
		mano = true
		G.PasoVista.Reubicar()
	end)
	-- La de talentos va al medio de la pantalla, y para eso el juego cierra todo lo que se cierra con Escape, también el libro.
	-- Si el libro se cerró y en ese mismo momento apareció esa ventana, no lo cerró el jugador: vuelve cuando ella se cierre.
	local habia -- se mira cuando empieza a cerrarse: al terminar de irse, la de talentos ya está
	function libro.SeVa() habia = puesta("PlayerSpellsFrame") end
	libro:HookScript("OnHide", function(self)
		local antes = habia
		habia = nil
		if antes == nil then antes = puesta("PlayerSpellsFrame") end
		if self:IsShown() or antes then return end
		C_Timer.After(0, function() if puesta("PlayerSpellsFrame") and not self:IsShown() then espera:Show() end end)
	end)
	hooksecurefunc(L, "Escala", function() if hecha ~= "" then mano = true end end)
end
