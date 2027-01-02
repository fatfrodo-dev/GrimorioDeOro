-- /grimorio autoprueba: el libro se recorre solo, mide lo que se ve, anota lo que está mal y saca una foto de cada pantalla.
-- No vende, no compra y no gasta nada: solo pasa páginas, elige partes y pasa por arriba de las cosas para ver sus carteles.
-- /grimorio autoprueba corta: solo las hojas que cambiaron en esta versión (Ap.CAMBIO). Cada foto guarda además lo que dice, para revisar los consejos.
-- NO VA EN LA VERSIÓN FINAL: se borra este archivo y su renglón del .toc. El resto del libro anda igual sin él.
local _, G = ...
local Ap = {}
G.Autoprueba = Ap
local L, Z = G.Libro, G.Piezas_

local TOPE, TOPE_PANTALLA = 400, 25 -- cuántas cosas anota como mucho, en total y por pantalla
local caja, pantalla, marcha, antes, avisado, vistas, enMapa, retratados
-- Lo que cambió en ESTA versión, por página. true: la página entera. Una lista: solo esas pantallas, por un pedazo de su nombre; con "$" al final, las que terminan ahí; con un número, a lo sumo esa cantidad de fotos.
-- La portada de cada página va siempre. Además de las páginas: "Carteles" (comparar con el juego), "Mapa" y "Paso" (el cartel del paso terminado).
-- Se rehace con cada versión, para que saque entre 30 y 70 fotos: pruebas/consejos/cambio.py dice qué falta. Si CAMBIO_DE no es la versión instalada, la corta no se fía y hace la completa.
Ap.CAMBIO_DE = "0.21.0"
Ap.CAMBIO = {
	["Inicio"] = {},
	["Mi personaje"] = { "con luz$", "Más adelante$", { "Mi personaje, bajando", 1 }, ", por qué$", { ", hueco", 4 } },
	["Mazmorras"] = { "lista$", "bandas$", { ", resumen", 3 }, { ", botin", 3 }, { ", modelo", 1 }, { ", mapa", 1 }, { ", misiones", 1 } },
	["Hacer oro"] = { { ", por qué", 2 }, "fabricar$", ", boleta" },
	["Bolsas y banco"] = { ", por qué Subasta$" },
	["Profesiones"] = { "parte 2$", "parte 3$", { ", parte 2, Instructor", 2 }, { ", parte 2, Se compran", 2 }, { ", parte 3, ", 4 } },
	["Objetos"] = { { ", ficha de", 6 }, { ", receta de", 3 } },
	["Diario"] = { "Hoy, vCon$", "Últimos 30 días, vCon$" },
	["Opciones"] = {},
	["Lo que viene"] = {},
	["Guía"] = {},
	["Info"] = {},
	["Carteles"] = true,
	["Mapa"] = true,
	["Paso"] = true,
}
local soloEstas, van -- en la corta: qué vale en la página que se está mirando, y cuántas fotos lleva cada pedazo
-- ¿va esta pantalla? Con anota, la cuenta.
local function toca(n, anota)
	if not soloEstas then return true end
	for k, s in ipairs(soloEstas) do
		local tope = math.huge
		if type(s) == "table" then s, tope = s[1], s[2] end
		local fin = s:match("^(.*)%$$")
		if (van[k] or 0) < tope and (fin and n:sub(-#fin) == fin or not fin and n:find(s, 1, true)) then
			if anota then van[k] = (van[k] or 0) + 1 end
			return true
		end
	end
end

local function copiar(t)
	local c = {}
	for k, v in pairs(t or {}) do c[k] = type(v) == "table" and copiar(v) or v end
	return c
end

-- ---- anotar
local function anotar(tipo, que, ...)
	local t = tipo .. ": " .. tostring(que):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|", "||"):sub(1, 300)
	for k = 1, select("#", ...) do
		local v = select(k, ...)
		t = t .. " · " .. (type(v) == "number" and math.floor(v * 10 + 0.5) / 10 or tostring(v))
	end
	if avisado[t] then return end
	avisado[t] = true
	caja.total = caja.total + 1
	if caja.total <= TOPE and #pantalla.mal < TOPE_PANTALLA then pantalla.mal[#pantalla.mal + 1] = t end
end
local function intentar(que, f, ...)
	local ok, e = pcall(f, ...)
	if not ok then anotar("ERROR", que, tostring(e)) end
	return ok
end

-- ---- mirar todo lo que está a la vista
local function rect(o)
	local x, y, w, h = o:GetRect()
	if x and w then return x, y, w, h end
end
local function recorrer(f, ver)
	if not f:IsVisible() or f:GetEffectiveAlpha() < 0.05 then return end
	ver(f)
	for _, r in ipairs({ f:GetRegions() }) do if r:IsVisible() and r:GetAlpha() > 0.05 then ver(r, f) end end
	for _, h in ipairs({ f:GetChildren() }) do recorrer(h, ver) end
end
-- el lugar que ocupan de verdad las letras, no el renglón entero
local function tinta(t)
	local x, y, w, h = rect(t)
	if not x then return end
	local tw, th = math.min(t:GetStringWidth() or 0, w), math.min(t:GetStringHeight() or 0, h)
	local j, v = t:GetJustifyH(), t:GetJustifyV()
	x = j == "RIGHT" and x + w - tw or j == "CENTER" and x + (w - tw) / 2 or x
	y = v == "TOP" and y + h - th or v == "BOTTOM" and y or y + (h - th) / 2
	return x, y + th * 0.2, tw, th * 0.6
end
-- lo que se está mirando: el libro, o la ventana que se abrió encima
local function encima()
	for k = #Z.DIALOGOS, 1, -1 do
		local f = Z.DIALOGOS[k]
		if f ~= Ap.cartel and f:IsVisible() and f:GetEffectiveAlpha() > 0.5 then return f end
	end
end
local function raiz() return encima() or L.Ventana() end
local function textos()
	local T = {}
	recorrer(raiz(), function(o, padre)
		if o:GetObjectType() ~= "FontString" then return end
		local s = o:GetText()
		if s and s ~= "" then T[#T + 1] = { o = o, s = s, padre = padre } end
	end)
	return T
end
local function medir()
	local lx, ly, lw, lh = rect(raiz())
	local T = textos()
	pantalla.textos = #T
	for _, t in ipairs(T) do
		local o, s = t.o, t.s
		local _, tam = o:GetFont()
		if s:find("%f[%a]nil%f[%A]") or s:find("table: ") or s:find("%%[ds]") or s:find("%-nan") or s:find("%f[%a]inf%f[%A]") or s ~= "×" and (s:find("^%s*×") and not s:find("^×%d+$") or s:find("×%s*$")) then anotar("TEXTO RARO", s) end
		if o:IsTruncated() then anotar("CORTADO", s, tam, o:GetWidth())
		elseif not o:CanWordWrap() and o.ancho and o:GetUnboundedStringWidth() > o.ancho + 1 then anotar("NO ENTRA", s, tam, o:GetUnboundedStringWidth(), o.ancho) end
		if o.cuerpo and tam < o.cuerpo - 2.5 and tam < 9.5 then anotar("CHICO", s, tam, o.cuerpo) end
		t.x, t.y, t.w, t.h = tinta(o)
		if t.x and (t.x < lx or t.x + t.w > lx + lw or t.y < ly or t.y + t.h > ly + lh) then anotar("SALE DEL LIBRO", s) end
	end
	-- dos textos encimados
	for i = 1, #T do
		local a = T[i]
		for j = i + 1, #T do
			local b = T[j]
			if a.x and b.x and math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x) > 2 and math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y) > 2 then anotar("ENCIMADOS", a.s:sub(1, 80), b.s:sub(1, 80)) end
		end
	end
	-- nada de lo que va adentro de un botón puede pisar su marco
	local botones = 0
	recorrer(raiz(), function(b)
		if b:GetObjectType() ~= "Button" or not (b.tramos and b.t) then return end
		botones = botones + 1
		local x, y, w, h = rect(b)
		if not x then return end
		local tx, ty, tw, th = tinta(b.t)
		local s = b.t:GetText() or ""
		if tx and s ~= "" and (tx < x + 3.5 or tx + tw > x + w - 3.5) then anotar("PISA EL MARCO", s, tw, w) end
		if b.d and b.d:IsVisible() then
			local dx, dy, dw, dh = rect(b.d)
			if dx and (dx < x + 3.5 or dx + dw > x + w - 3.5 or dy < y + 3.5 or dy + dh > y + h - 3.5) then anotar("DIBUJO PISA EL MARCO", s, dh, h) end
		end
	end)
	pantalla.botones = botones
end
-- pasar por arriba de cada cosa: ahí también puede haber errores
local function pasarPorArriba()
	local n = 0
	recorrer(raiz(), function(f)
		if not (f.HasScript and f:HasScript("OnEnter")) then return end
		local entra, sale = f:GetScript("OnEnter"), f:GetScript("OnLeave")
		if not entra or n >= 150 then return end
		n = n + 1
		local que = "cartel de " .. tostring(f.t and type(f.t) == "table" and f.t.GetText and f.t:GetText() or f.nombre or f:GetObjectType())
		GameTooltip:Hide()
		intentar(que, entra, f, true)
		if GameTooltip:IsShown() then
			if GameTooltip:NumLines() == 0 then anotar("CARTEL VACÍO", que) end
			for k = 1, GameTooltip:NumLines() do
				local l = _G["GameTooltipTextLeft" .. k]
				local s = l and G.Juego.visible(l:GetText())
				if s and (s:find("%f[%a]nil%f[%A]") or s:find("table: ") or s:find("%%[ds]") or s:find("%-nan")) then anotar("CARTEL RARO", que, s) end
			end
			local x, y, w, h = rect(GameTooltip)
			if x and (x < -2 or y < -2 or (x + w) * GameTooltip:GetEffectiveScale() > UIParent:GetWidth() * UIParent:GetEffectiveScale() + 3) then anotar("CARTEL SALE DE LA PANTALLA", que) end
		end
		if sale then intentar(que, sale, f, true) end
	end)
	GameTooltip:Hide()
	pantalla.carteles = n
end

-- ---- la marcha: un solo hilo que se duerme entre una cosa y la otra
local function dormir(seg)
	local yo = marcha
	C_Timer.After(seg, function() if marcha == yo and yo then Ap.Seguir() end end)
	coroutine.yield()
end
-- con el libro quieto, nada tiene que cambiar solo
local function quieto()
	local T, r, veces, n = {}, G.R, 0, 0
	for _, t in ipairs(textos()) do T[t.o] = t.s end
	for _ = 1, 12 do
		dormir(0.5)
		if G.R ~= r then r, veces = G.R, veces + 1 end
	end
	for _, t in ipairs(textos()) do
		if T[t.o] ~= t.s then
			n = n + 1
			if n <= 6 then anotar("CAMBIÓ SOLO", tostring(T[t.o]):sub(1, 100), t.s:sub(1, 100)) end
		end
	end
	pantalla.cambios, pantalla.cuentas = n, veces
end

-- ---- cuánto tarda el cuadro más lento mientras pasa la hoja
local reloj = CreateFrame("Frame")
reloj:Hide()
reloj:SetScript("OnUpdate", function(self, dt)
	self.n, self.t, self.peor = self.n + 1, self.t + dt, math.max(self.peor, dt)
end)
local function medirCuadros(si)
	if si then reloj.n, reloj.t, reloj.peor = 0, 0, 0
	elseif reloj:IsShown() and reloj.t > 0 then pantalla.cuadros, pantalla.peor = math.floor(reloj.n / reloj.t + 0.5), math.floor(reloj.peor * 1000 + 0.5) end
	reloj:SetShown(si)
end


-- cómo se reconoce una pantalla que ya se miró: por todo lo que tiene escrito y dónde
-- La segunda no cuenta lo elegido en las listas desplegables: si solo cambia eso, la pantalla se mide igual, pero la foto no aporta nada.
local function huella()
	local t, u, elegido = {}, {}, {}
	for _, b in ipairs(Z.LISTAS) do elegido[b.t] = true end
	for _, x in ipairs(textos()) do
		local a, b = x.o:GetRect()
		local r, g = x.o:GetTextColor()
		t[#t + 1] = x.s .. math.floor((a or 0) + 0.5) .. "," .. math.floor((b or 0) + 0.5) .. "," .. math.floor((r or 0) * 9) .. math.floor((g or 0) * 9)
		if not elegido[x.o] then u[#u + 1] = t[#t] end
	end
	return table.concat(t, "|"), "sin listas|" .. table.concat(u, "|")
end
-- El juego le pone a la foto la hora en que termina de guardarla, no la del pedido. Dos en el mismo segundo se pisan:
-- se espera el aviso de que la guardó y, además, a que cambie el segundo.
local guardada
local oido = CreateFrame("Frame")
oido:RegisterEvent("SCREENSHOT_SUCCEEDED")
oido:RegisterEvent("SCREENSHOT_FAILED")
oido:SetScript("OnEvent", function(_, e) guardada = { hora = date("%m%d%y_%H%M%S"), bien = e == "SCREENSHOT_SUCCEEDED" } end)
local function disparar()
	guardada = nil
	local pedida = date("%m%d%y_%H%M%S")
	if Screenshot then Screenshot() end
	for _ = 1, 30 do
		if guardada then break end
		dormir(0.1)
	end
	pantalla.foto = guardada and guardada.hora or pedida
	if guardada and not guardada.bien then
		pantalla.foto = nil
		caja.perdidas = (caja.perdidas or 0) + 1
	else caja.fotos = caja.fotos + 1 end
	local ultima = guardada and guardada.hora or date("%m%d%y_%H%M%S")
	for _ = 1, 30 do
		if date("%m%d%y_%H%M%S") ~= ultima then break end
		dormir(0.05)
	end
	dormir(0.05)
end
-- lo que se lee en la pantalla, de cada hoja (1 izquierda, 2 derecha), de arriba para abajo: para revisar el consejo con los datos de verdad
local function loQueDice()
	local lx, _, lw = rect(raiz())
	local F, D = {}, {}
	for _, t in ipairs(textos()) do
		local x, y, _, h = rect(t.o)
		if x and #t.s > 1 then F[#F + 1] = { h = x >= lx + lw / 2 and 2 or 1, y = math.floor((y + h) / 8), x = x, s = t.s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "*"):gsub("\n", " ") } end
	end
	table.sort(F, function(a, b) if a.h ~= b.h then return a.h < b.h end if a.y ~= b.y then return a.y > b.y end if a.x ~= b.x then return a.x < b.x end return a.s < b.s end)
	for _, f in ipairs(F) do D[#D + 1] = f.h .. " " .. f.s:gsub("|", "||") end
	return D
end
-- Una pantalla: hacer algo, esperar, medir, foto y pasar por arriba. Si hacer devuelve true, no hay nada que mirar.
-- op: espera, quieto, sinFoto, igual (sacarla aunque ya se haya visto), sinPasar
local function ver(n, hacer, op)
	op = op or {}
	pantalla = { n = n, mal = {} }
	if not op.siempre and not toca(n, not op.sinFoto) then -- en la corta se pasa por acá sin mirar: solo para llegar a lo que sigue
		if hacer then intentar(n, hacer) end
		if #pantalla.mal > 0 then caja.pantallas[#caja.pantallas + 1] = pantalla end
		dormir(0.05)
		return false
	end
	medirCuadros(true)
	local ok, saltear = true, nil
	if hacer then
		ok, saltear = pcall(hacer)
		if not ok then anotar("ERROR", n, tostring(saltear)) end
	end
	if ok and saltear == true then return false end
	if op.listo then -- el dibujo del mapa tarda unos segundos la primera vez: hasta que carga se ven solo los íconos
		local van = 0
		while van < 60 and not op.listo() do van = van + 1 dormir(0.25) end
		caja.mapaTardo = van * 0.25
		if van >= 60 and not op.sinAviso then anotar("NO CARGÓ", n, "15 segundos") end
	end
	dormir(op.espera or 0.35)
	for _ = 1, 60 do -- que terminen de pasar las hojas: una foto a la mitad no sirve para medir
		if op.enPase or not L.PasandoHoja() then break end
		dormir(0.1)
	end
	medirCuadros(false)
	for _ = 1, 100 do -- la foto, recién con las cuentas terminadas, y hechas para el estilo elegido
		local E = G.R and G.R.equipo
		if not G.Calculando() and (not E or E.elegida == G.PJ.rama) then break end
		dormir(0.1)
	end
	local h, h2 = huella()
	if vistas[h] and not op.igual and #pantalla.mal == 0 then
		caja.repetidas = caja.repetidas + 1
		return false
	end
	local yaSalio = not op.igual and vistas[h2] or op.enPase and not L.PasandoHoja()
	vistas[h], vistas[h2] = true, true
	caja.miradas = caja.miradas + 1
	intentar("medir", medir)
	if op.quieto then quieto() end
	if yaSalio and #pantalla.mal == 0 then caja.sinFoto = (caja.sinFoto or 0) + 1 end
	if not op.sinFoto and not yaSalio or #pantalla.mal > 0 then
		caja.pantallas[#caja.pantallas + 1] = pantalla
		if caja.corta then pantalla.dice = loQueDice() end
		disparar()
	end
	if not op.sinPasar then intentar("carteles", pasarPorArriba) end
	return true
end
local function tocar(b, que, comprobar)
	if not (b and b:IsVisible()) then return true end
	if intentar("botón " .. que, b:GetScript("OnClick"), b, "LeftButton") and comprobar and not comprobar() then anotar("NO RESPONDE", que) end
end
-- baja cada lista que se vea, de a una pantalla por vez, hasta el final. Las mide todas. Hasta 12 pantallas, saca foto de cada una;
-- en las más largas con tope, de las primeras, de cuatro del medio al azar (otras en cada corrida), de la última y de cualquiera que tenga algo mal.
local LARGA, MEDIO = 12, 4
local function bajarTodo(n, tope, solo)
	if soloEstas and not toca(n .. ", bajando") then return end
	for q, h in ipairs(Z.BARRAS) do
		if h.f:IsVisible() and h.total > h.por and (not solo or h == solo) then
			local ultimo, fotos = h.total - h.por + 1, 0
			local paso = soloEstas and ultimo or math.max(1, h.por - 1) -- en la corta, directo al final
			local cuantas, medio = math.ceil((ultimo - h.n) / paso), {}
			if tope and cuantas > LARGA then for _ = 1, MEDIO do medio[math.random(tope + 1, cuantas - 1)] = true end end
			while h.n < ultimo and fotos < 150 do
				local era = h.n
				fotos = fotos + 1
				local va = math.min(ultimo, era + paso)
				local sin = tope ~= nil and cuantas > LARGA and fotos > tope and va < ultimo and not medio[fotos]
				ver(n .. ", bajando " .. fotos, function() h.ir(va) end, { sinFoto = sin, sinPasar = sin, espera = sin and 0.1 or nil })
				if h.n == era then anotar("LA LISTA NO BAJA", n) break end
			end
			h.ir(1)
		end
	end
end
-- cada lista desplegable de lo que se ve: abierta, y después con cada opción elegida
local function desplegables(n, cuales, sinElegir)
	for k, b in ipairs(Z.LISTAS) do
		if b:IsVisible() and (not cuales or cuales == b) then
			local r = n .. ", lista " .. (b.t:GetText() or k)
			if toca(r .. " abierta") then ver(r .. " abierta", function() tocar(b, r) end, { igual = true }) end
			Z.cerrarLista()
			if not sinElegir then
				local era = b.leer()
				for _, o in ipairs(b.opciones()) do
					if toca(n .. ", " .. tostring(o[1])) then ver(n .. ", " .. tostring(o[1]), function() b.ponerlo(o[2]) b:refrescar() end, { espera = 0.6 }) end
				end
				b.ponerlo(era)
				b:refrescar()
				dormir(0.3)
			end
		end
	end
end
-- los botones con la luz de apuntado y después apretados: ahí se ve si algo se corre o se sale. Los del marco del libro son los mismos en todas las páginas: si no hay ninguno nuevo, no se repiten.
local function estados(n)
	if not toca(n .. ", botones") then return end
	local B, nuevos = {}, 0
	recorrer(raiz(), function(b)
		if b:GetObjectType() ~= "Button" or not b.tramos then return end
		B[#B + 1] = b
		if not retratados[b] then retratados[b], nuevos = true, nuevos + 1 end
	end)
	if nuevos == 0 then return end
	ver(n .. ", botones con luz", function() for _, b in ipairs(B) do b:LockHighlight() end end, { igual = true, sinPasar = true })
	for _, b in ipairs(B) do b:UnlockHighlight() end
	ver(n .. ", botones apretados", function() for _, b in ipairs(B) do if b:IsEnabled() and b:GetScript("OnMouseDown") then b:GetScript("OnMouseDown")(b, "LeftButton") end end end, { igual = true, sinPasar = true })
	for _, b in ipairs(B) do if b:GetScript("OnMouseUp") then intentar("soltar", b:GetScript("OnMouseUp"), b, "LeftButton") end end
end
-- unos carteles de la página, para verlos y no solo contarlos. Los del marco, una sola vez.
local function carteles(n, cuantos)
	if not toca(n .. ", cartel") then return end
	local F, clase = {}, {}
	recorrer(raiz(), function(f)
		if f.HasScript and f:HasScript("OnEnter") and f:GetScript("OnEnter") then
			local _, _, w, h = rect(f)
			local c = math.floor((w or 0) + 0.5) .. "x" .. math.floor((h or 0) + 0.5) -- uno de cada tamaño: los renglones iguales se parecen
			if not clase[c] and not retratados.cartel[f] then clase[c], F[#F + 1] = true, f end
		end
	end)
	for k = 1, math.min(cuantos, #F) do
		local f = F[k]
		ver(n .. ", cartel " .. k, function()
			f:GetScript("OnEnter")(f, true)
			if not GameTooltip:IsShown() then return true end
			retratados.cartel[f] = true
		end, { igual = true, sinPasar = true, espera = 0.2 })
		if f:GetScript("OnLeave") then intentar("salir", f:GetScript("OnLeave"), f, true) end
		GameTooltip:Hide()
	end
end
-- las ventanas que se abren encima del libro: se miran, se bajan y se cierran. Nunca se toca su botón de hacer.
local function ventana(n, abrir)
	if not toca(n) then -- en la corta no se abre, y si ya estaba abierta se cierra
		for _, f in ipairs(Z.DIALOGOS) do if f ~= Ap.cartel and f:IsVisible() then f:Hide() end end
		return Z.cerrarLista()
	end
	pantalla = { n = n, mal = {} }
	intentar(n, abrir)
	-- aparecen de a poco: recién a los 0,3 s se puede decir si se abrió
	dormir(0.3)
	for _ = 1, 12 do if encima() then break end dormir(0.1) end -- con el juego cargado tarda más
	if encima() then
		local mal = pantalla.mal
		if ver(n, nil, { igual = true }) then
			for _, m in ipairs(mal) do pantalla.mal[#pantalla.mal + 1] = m end
			bajarTodo(n, 3)
		end
	else
		anotar("NO SE ABRIÓ", n)
		caja.pantallas[#caja.pantallas + 1] = pantalla
	end
	for _, f in ipairs(Z.DIALOGOS) do if f ~= Ap.cartel and f:IsVisible() then f:Hide() end end
	Z.cerrarLista()
end

-- ---- lo que el libro dice que cambia al ponerte algo, contra lo que dice el juego
local FIJOS = { armor = true, str = true, agi = true, sta = true, int = true, spi = true }
local function delJuego(suya, puesta)
	local C = C_TooltipComparison
	if not (C and C.GetItemComparisonDelta and suya and puesta) then return end
	local ok, d = pcall(C.GetItemComparisonDelta, { guid = suya }, { guid = puesta })
	if not ok then return nil, tostring(d) end
	local L_, N = {}, {}
	for _, s in ipairs(d or {}) do
		s = G.Juego.visible(s)
		if type(s) == "string" then
			s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
			L_[#L_ + 1] = s
			local signo, v, que = s:match("([%+%-])(%d[%d%.,]*) (.+)$")
			for c in pairs(FIJOS) do
				if que and (que:lower() == G.NombreNumero[c]:lower()) then N[c] = tonumber((v:gsub("[%.,]", ""))) * (signo == "-" and -1 or 1) end
			end
		end
	end
	return N, table.concat(L_, "; ")
end
-- lo que el libro sabe de cada pieza que recomienda, contra lo que dice el cartel del juego
local function numeros()
	local ids, visto, L_ = {}, {}, {}
	local E = G.R.equipo
	local function mas(id) if id and not visto[id] and #ids < 120 then visto[id], ids[#ids + 1] = true, id end end
	for _, m in ipairs(E and E.mejores or {}) do mas(m.p.id) end
	for _, c in ipairs({ "por", "luego" }) do for _, l in pairs(E and E[c] or {}) do for k = 1, math.min(4, #l) do mas(l[k].p.id) end end end
	for _, id in ipairs(ids) do G.Juego.Ficha(id) end
	dormir(3)
	local iguales = 0
	for k, id in ipairs(ids) do
		if k % 10 == 0 then dormir(0.05) end
		intentar("números de " .. id, function()
			if G.Juego.OtraClase(id) then anotar("DE OTRA CLASE", tostring(id)) end
			local z, t = G.Pieza(id), G.Juego.DeTexto(G.Juego.CartelDe("item:" .. id))
			if not z or z.numeros == "" or not next(t) then return end -- las que salen con números al azar no se pueden comparar
			local mal = {}
			for c in pairs(FIJOS) do if math.abs((z.st[c] or 0) - (t[c] or 0)) >= 1 then mal[#mal + 1] = G.NombreNumero[c] .. " libro " .. (z.st[c] or 0) .. ", juego " .. (t[c] or 0) end end
			if #mal == 0 then iguales = iguales + 1 else L_[#L_ + 1] = id .. " " .. z.nombre .. ": " .. table.concat(mal, "; ") end
		end)
	end
	caja.numeros = { miradas = #ids, iguales = iguales, distintas = L_ }
	if #L_ > 0 then anotar("NÚMEROS DISTINTOS AL JUEGO", #L_ .. " de " .. #ids, L_[1]) end
end
local function comparaciones()
	caja.comparar = {}
	G.Tooltip.siempre = true -- como si estuviera apretada la tecla: así el cartel se arma por el mismo camino que al jugar
	local hechas = 0
	local function una(link, guid, que)
		local id = C_Item.GetItemInfoInstant(link)
		local suma, r, _, st = G.ValorPieza(id, link)
		if not suma then return end
		local e = G.R.equipo.puesto[r]
		local nuestro, t = {}, {}
		for _, c in ipairs(G.Cambios(st, e and e.st)) do
			t[#t + 1] = c.t
			if FIJOS[c.n] then nuestro[c.n] = tonumber((c.t:match("^[%+%-]%d+"))) end
		end
		local okG, puesta = pcall(function() return C_Item.GetItemGUID(ItemLocation:CreateFromEquipmentSlot(r)) end)
		local N, dijo = delJuego(guid, okG and e and e.id and puesta or nil)
		caja.comparar[#caja.comparar + 1] = { que = que, link = link:gsub("|", "||"), contra = e and e.link and e.link:gsub("|", "||") or "", libro = table.concat(t, "; "), juego = dijo or "" }
		if N then
			hechas = hechas + 1
			for c in pairs(FIJOS) do if (N[c] or 0) ~= (nuestro[c] or 0) then anotar("NO COINCIDE CON EL JUEGO", (link:match("%[(.-)%]")), c, "libro", nuestro[c] or 0, "juego", N[c] or 0) end end
		end
		return true
	end
	local fotos = 0
	for b = 0, 5 do
		for h = 1, C_Container.GetContainerNumSlots(b) or 0 do
			local i = C_Container.GetContainerItemInfo(b, h)
			local link = i and G.Juego.visible(i.hyperlink)
			if type(link) == "string" and G.Pieza(i.itemID) and #caja.comparar < 80 then
				local ok, guid = pcall(function() return C_Item.GetItemGUID(ItemLocation:CreateFromBagAndSlot(b, h)) end)
				local va
				intentar("comparar", function() va = una(link, ok and guid or nil, "bolsa") end)
				if va and fotos < 12 then
					fotos = fotos + 1
					ver("Comparación con Mayús " .. fotos, function()
						GameTooltip:SetOwner(L.Ventana(), "ANCHOR_NONE")
						GameTooltip:SetPoint("CENTER", L.Ventana(), "CENTER")
						if GameTooltip.SetBagItem then GameTooltip:SetBagItem(b, h) else GameTooltip:SetHyperlink(link) end
						GameTooltip:Show()
					end, { igual = true, sinPasar = true })
					GameTooltip:Hide()
				end
			end
		end
		dormir(0.05)
	end
	-- sin equipo en las bolsas no hay con qué comparar: van las tres primeras mejoras que el libro recomienda
	if fotos == 0 then
		for k = 1, 3 do
			local m = G.R.equipo and G.R.equipo.mejores[k]
			if m then G.Juego.Ficha(m.p.id) dormir(0.5) end -- que el juego lo cargue antes de pedir su cartel
			local _, link = C_Item.GetItemInfo(m and m.p.id or 0)
			if link then
				ver("Comparación con una recomendada " .. k, function()
					GameTooltip:SetOwner(L.Ventana(), "ANCHOR_NONE")
					GameTooltip:SetPoint("CENTER", L.Ventana(), "CENTER")
					GameTooltip:SetHyperlink(link)
					GameTooltip:Show()
				end, { igual = true, sinPasar = true })
				GameTooltip:Hide()
			end
		end
	end
	caja.comparadas, G.Tooltip.siempre = hechas, nil
	numeros()
end
-- los números de lo que llevás puesto y todos los consejos, para repasarlos con tranquilidad
local function guardarConsejos()
	local T = {}
	for r, e in pairs(G.R.equipo and G.R.equipo.puesto or {}) do
		if e.link then
			local s = {}
			for _, c in ipairs(G.Cambios(e.st, nil)) do s[#s + 1] = c.t end
			T[#T + 1] = "puesto " .. r .. " · " .. e.nombre .. " · " .. table.concat(s, " ")
		end
	end
	for _, o in ipairs(G.R.items) do
		if o.act ~= "" then T[#T + 1] = table.concat({ o.id, (o.link or ""):match("item:[%-%d:]*") or "", o.libre, o.nombre, o.act, math.floor((o.val or 0) * 100 + 0.5), o.sale or 0, math.floor(o.rot or 0), o.sr or 0, o.why or "" }, " · ") end
	end
	for _, e in ipairs(G.R.fabricar) do T[#T + 1] = "fabricar · " .. e.n .. " · " .. e.r.es .. " · " .. e.cartel .. " · gasto " .. math.floor(e.gasto * 100) .. " · gana " .. math.floor(e.gana * 100) end
	for _, x in ipairs(G.R.plan) do T[#T + 1] = "plan · " .. x.t .. " · " .. (x.d or "") .. " · " .. math.floor((x.val or 0) * 100) end
	caja.propios = T
end

-- ---- el recorrido
local PAGINA = {}
local function inicioCorto(p, n)
	for k, f in ipairs(p.puertas) do
		ver(n .. ", puerta " .. k, function() f:GetScript("OnClick")(f) end, { espera = 1.5, igual = true })
		if L.Actual() == n then anotar("NO RESPONDE", "la puerta " .. k .. " de Inicio") end
		L.Ir(n)
		dormir(1)
	end
	if p.maz:IsVisible() then
		ver(n .. ", entrar a la mazmorra del día", function() p.maz.b:GetScript("OnClick")(p.maz.b) end, { espera = 1.5, igual = true })
		if L.Actual() ~= "Mazmorras" then anotar("NO RESPONDE", "entrar a la mazmorra del día") end
	end
end
PAGINA["Inicio"] = function(p, n)
	inicioCorto(p, n)
	L.Ir("Inicio")
	dormir(1)
	for k, f in ipairs(p.avisos) do
		if f:IsVisible() and f.hacer then ventana(n .. ", aviso " .. k, function() f.hacer() end) end
		if L.Actual() ~= n then L.Ir(n) dormir(1) end
	end
	ventana("Antes de salir", G.Extras.VerSalida)
	ventana("Comida para vos", G.Extras.VerComidas)
	ventana("Tu instructor", G.Extras.VerEntrenador)
end
PAGINA["Hacer oro"] = function(p, n)
	local function porQue(f, c) if f and f:IsVisible() and f.explica then ventana(n .. ", por qué " .. c, function() f.explica(f) end) end end
	porQue(p.vender[1], "vender")
	for _, c in ipairs(L.OrdenDeOro) do if L.PartesDeOro[c].hay == nil or G.R and L.PartesDeOro[c].hay(G.R) then
		ver(n .. ", " .. c, function() L.VerOro(c) end, { espera = 0.6 })
		local hoja = L.PaginaDe("Oro abierto").hojas[c]
		porQue((hoja.f or hoja.lista and hoja.lista.f or {})[1], c)
		local r = c == "fabricar" and G.R and G.R.fabricar and G.R.fabricar[1]
		if r and r.r then -- con una boleta desplegada
			ver(n .. ", boleta", function() L.Boleta.abierta = r.r.rid L.Refrescar() end, { espera = 1 })
			L.Boleta.abierta = nil
			L.Refrescar()
		end
	end end
	L.Ir(n)
	dormir(1)
end
PAGINA["Profesiones"] = function(p, n)
	for k = 1, #p.lista do
		if p.lista[k]:IsVisible() then
			local f = p.lista[k]
			ver(n .. ", renglón " .. k, function() tocar(f, "profesión " .. k, function() return p.elegida == f.prof end) end)
			for parte = 1, 3 do
				local r = n .. ", " .. tostring(f.prof) .. ", parte " .. parte
				if p.botones[parte]:IsVisible() then
					ver(r, function() tocar(p.botones[parte], "parte " .. parte, function() return p.parte == parte and p.partes[parte]:IsVisible() end) end, { espera = 0.6 })
					bajarTodo(r, 6)
					if parte == 2 then
						for x, b in pairs(p.partes[2].filtro) do
							if b:IsVisible() then
								ver(r .. ", " .. x, function() tocar(b, x) end)
								bajarTodo(r .. ", " .. x, 1)
							end
						end
					elseif parte == 3 then
						for _, m in ipairs({ "subasta", "mio" }) do
							local b = p.partes[3].modos
							if b:IsVisible() and b:IsMouseEnabled() then
								ver(r .. ", modo " .. m, function()
									if (G.PJ.modo[p.elegida] or "mio") ~= m then tocar(b, "usar lo que tengo") end
									if (G.PJ.modo[p.elegida] or "mio") ~= m then anotar("NO RESPONDE", "modo " .. m) end
								end, { espera = 0.6 })
								bajarTodo(r .. ", modo " .. m)
							end
						end
						local h = p.partes[3]
						if h.pocas:IsVisible() and h.pocas:IsMouseEnabled() then
							desplegables(r, h.pocas, true)
							ver(r .. ", gastar lo mínimo", function()
								h.pocas.ponerlo("gastar")
								if G.PJ.pocas[p.elegida] ~= "gastar" then anotar("NO RESPONDE", "gastar lo mínimo") end
							end, { espera = 0.6 })
							h.pocas.ponerlo("igual")
							if G.PJ.pocas[p.elegida] then anotar("NO RESPONDE", "evitar recetas en verde") end
						end
						do
							-- "Lo recolecto yo": tiene que quedar marcada y salir del gasto
							for _, f in ipairs(h.c) do
								if f:IsVisible() and f.b:IsVisible() and not f.tacha:IsShown() then
									local i = f.material
									ver(r .. ", lo recolecto yo", function()
										tocar(f.b, "lo recolecto yo")
										if G.PJ.fuente[i] ~= "juntar" then anotar("NO RESPONDE", "lo recolecto yo") end
									end, { espera = 0.6 })
									G.PJ.fuente[i] = nil
									break
								end
							end
							dormir(0.6)
						end
						-- elegir otro paso tiene que cambiar las compras de la izquierda
						for j = 2, #h.f do
							local f = h.f[j]
							if f:IsVisible() and f.r and f.paso and f.paso.r and f.paso ~= h.elegido then
								local era = h.queda:GetText()
								ver(r .. ", otro paso", function() tocar(f, "elegir un paso", function() return h.queda:GetText() ~= era end) end)
								break
							end
						end
						p.paso = nil
						if h.seguir:IsVisible() then
							ver(r .. ", ruta fija", function() tocar(h.seguir, "fijar la ruta", function() return G.PJ.sigo[p.elegida] ~= nil end) end, { espera = 0.6 })
							if G.PJ.sigo[p.elegida] then tocar(h.seguir, "soltar la ruta", function() return G.PJ.sigo[p.elegida] == nil end) end
							dormir(0.6)
						end
						if h.toda:IsVisible() then
							ver(r .. ", toda la ruta", function() tocar(h.toda, "toda la ruta", function() return G.PJ.listaToda == true end) end)
							if h.lista:IsVisible() and G.Juego.HayAuctionator() then
								intentar("lista para Auctionator", h.lista:GetScript("OnClick"), h.lista, "LeftButton")
								dormir(0.3)
								for _ = 1, 7 do if encima() then break end dormir(0.1) end
								if encima() then ventana(r .. ", lista para Auctionator", function() end) end -- si no hay nada para la subasta, solo lo dice
							end
							ver(r .. ", esta receta", function() tocar(h.parte, "esta receta", function() return not G.PJ.listaToda end) end)
						end
						local g = p.partes[3].f[1]
						if k <= 2 and g and g:IsVisible() and g.paso and g.paso.r then ventana(r .. ", por qué", function() G.Porque.Paso(g.paso) end) end
					end
				end
			end
		end
	end
end
-- Consejos al azar, para juzgarlos afuera del juego: qué aconseja el libro y con qué datos. Lo tuyo entero, y además objetos distintos en cada corrida.
local AL_AZAR, CON_FOTO = 600, 12
local function consejos()
	local R, L_, visto, todos = G.R, {}, {}, {}
	local function juntar(id) if type(id) == "number" and id > 0 and not visto[id] then visto[id] = true todos[#todos + 1] = id end end
	for id in pairs(G.Base.obj) do juntar(id) end
	for id in pairs(G.Fuentes) do juntar(id) end
	for _, s in ipairs(G.Piezas) do juntar(tonumber((strsplit(";", s, 2)))) end
	local elegidos = {}
	for _ = 1, math.min(AL_AZAR, #todos) do elegidos[#elegidos + 1] = table.remove(todos, math.random(#todos)) end
	for _, o in ipairs(R.items) do elegidos[#elegidos + 1] = o.id end
	for k, id in ipairs(elegidos) do -- primero se piden todos: lo que paga un vendedor lo dice el juego recién al cargarlos
		G.Juego.Ficha(id)
		if k % 50 == 0 then dormir(0.1) end
	end
	dormir(4)
	for k, id in ipairs(elegidos) do
		if k % 20 == 0 then dormir(0.05) end
		intentar("consejo de " .. id, function()
			local q = R.pr(id)
			local act, _, why = G.Decision(id, q)
			local c = {}
			for j, m in ipairs(G.Caminos(id)) do c[j] = m.tipo .. "/" .. (m.precio and string.format("%.2f", m.precio) or "-") .. "/" .. m.t .. (j == 1 and "/" .. (m.por or "") .. "/" .. m.d or "") end
			local otros = G.Base.region[id]
			L_[#L_ + 1] = table.concat({ id, act, why, q and q.I or "", string.format("%.2f", q and q.F or G.PrecioDe(id)), string.format("%.2f", q and q.G or 0), string.format("%.2f", G.CobraNPC(id) or 0), string.format("%.2f", q and q.vp or G.Juego.Suelto(id)), otros and tostring(otros[1]) or "", table.concat(c, "~") }, "|")
		end)
	end
	caja.consejos = { nivel = R.P.nivel, zona = R.P.zona, dinero = R.P.dinero, L = L_ }
	return elegidos
end
PAGINA["Objetos"] = function(p, n)
	for _, o in ipairs(p.fVer.opciones()) do
		ver(n .. ", " .. o[1], function() p.fVer.ponerlo(o[2]) end, { espera = 0.6 })
		bajarTodo(n .. ", " .. o[1], 3)
	end
	p.fVer.ponerlo("vendidos")
	desplegables(n, p.fVer)
	for k, b in ipairs(p.med) do
		if b:IsVisible() then
			ver(n .. ", profesión " .. k, function() tocar(b, "profesión " .. k, function() return p.prof == b.prof end) end)
			bajarTodo(n .. ", profesión " .. k, 2)
			tocar(b, "profesión " .. k, function() return p.prof == "" end)
		end
	end
	ver(n .. ", buscar", function() p.campo:SetFocus() p.campo:SetText("hierro") end, { igual = true })
	Z.cerrarLista()
	-- elegir una sugerencia con Intro: queda escrita, y la lista muestra solo ese objeto
	ver(n .. ", elegir una sugerencia", function()
		p.campo:SetFocus()
		p.campo:SetText("dije de fragmento")
	end, { igual = true, sinFoto = true, sinPasar = true })
	ver(n .. ", sugerencia elegida", function() p.campo:GetScript("OnEnterPressed")(p.campo) end, { igual = true })
	intentar("elegir una sugerencia", function()
		if not p.fijo or p.campo:GetText() == "" or not p.f[1]:IsShown() or p.f[2]:IsShown() then anotar("NO RESPONDE", "elegir una sugerencia") end
	end)
	Z.cerrarLista()
	p.campo:SetText("")
	p.campo:ClearFocus()
	-- la ficha de un objeto de cada consejo, de una pieza de cada clase y de una receta de cada profesión
	local ids, por = {}, {}
	local function mas(id, clave, cuantos)
		por[clave] = (por[clave] or 0) + 1
		if por[clave] <= cuantos then ids[#ids + 1] = id end
	end
	for _, o in ipairs(G.R.items) do if o.act ~= "" then mas(o.id, o.act, 3) end end
	local E = G.R.equipo
	for _, c in ipairs({ "por", "efecto", "luego" }) do for r, l in pairs(E and E[c] or {}) do if l[1] and (r == 6 or r == 13 or r == 16 or r == 18) then mas(l[1].p.id, c, 3) end end end
	for _, id in ipairs(ids) do
		local r = n .. ", ficha de " .. tostring(C_Item.GetItemInfo(id) or id)
		ver(r, function() L.VerObjeto(id) end, { espera = 0.6 })
		bajarTodo(r, 3, p.barra2)
		for k = 2, 3 do
			local b = p.ficha and p.ficha.partes and p.ficha.partes[k]
			if b and b:IsVisible() and b:IsMouseEnabled() then ver(r .. ", parte " .. k, function() tocar(b, "parte " .. k) end) bajarTodo(r .. ", parte " .. k, 3, p.barra2) end
		end
	end
	local azar = soloEstas and {} or consejos()
	for k = 1, math.min(CON_FOTO, #azar) do ver(n .. ", al azar " .. azar[k], function() L.VerObjeto(azar[k]) end, { espera = 0.6 }) end
	for _, e in ipairs(G.R.prof) do if e.receta then ver(n .. ", receta de " .. e.nombre, function() L.VerReceta(e.receta) end, { espera = 0.6 }) end end
end
PAGINA["Bolsas y banco"] = function(p, n)
	for k, b in ipairs(p.lugares) do ver(n .. ", lugar " .. k, function() tocar(b, "lugar " .. k) end) bajarTodo(n .. ", lugar " .. k) end
	ver(n .. ", todo", function() tocar(p.lugares[1], "todo") end)
	for _, b in ipairs(p.lados[1].mas) do
		if b:IsVisible() then
			ver(n .. ", y más", function() tocar(b, "y más") end)
			bajarTodo(n .. ", y más")
			break
		end
	end
	L.Refrescar()
	local hecho = {}
	for _, q in ipairs(p.lados) do for _, f in ipairs(q.filas) do
		if f:IsVisible() and f.o and not hecho[f.o.act] then
			local o = f.o
			hecho[o.act] = true
			ventana(n .. ", por qué " .. o.act, function() G.Porque.Objeto(o.id, o.link) end)
		end
	end end
end
PAGINA["Mi personaje"] = function(p, n)
	for _, o in ipairs(p.filtro.opciones()) do
		p.ranura = nil
		ver(n .. ", " .. o[1], function() p.filtro.ponerlo(o[2]) end)
		bajarTodo(n .. ", " .. o[1])
		for k = 1, #p.f do
			local r = n .. ", " .. o[1] .. ", hueco " .. tostring(p.f[k].nombre or k)
			ver(r, function()
				p.ranura = nil
				tocar(p.f[k], "hueco " .. k, function() return p.ranura == p.f[k].ranura end)
				-- cada hueco, solo con lo suyo
				for _, f in ipairs(p.m) do if f:IsVisible() and f.mejora and f.mejora.ranura ~= p.ranura then anotar("NO ES DE ESE HUECO", r, f.mejora.p.nombre) end end
			end)
			bajarTodo(r)
		end
	end
	p.filtro.ponerlo(1)
	p.ranura = nil
	ver(n .. ", Más adelante", function() tocar(p.luego, "Más adelante", function() return G.PJ.despues end) end)
	bajarTodo(n .. ", Más adelante")
	tocar(p.hoy, "Para hoy", function() return not G.PJ.despues end)
	if not L.EquipoAbierto() and not InCombatLockdown() then
		ver(n .. ", con la ventana del personaje", function() L.Equipo() end, { espera = 1.5, igual = true, sinPasar = true })
		if not L.EquipoAbierto() then anotar("NO RESPONDE", "abrir la ventana del personaje")
		else
			local k, e = CharacterFrame:GetEffectiveScale(), L.Ventana():GetEffectiveScale()
			if CharacterFrame:GetLeft() * k < L.Ventana():GetRight() * e - 1 and CharacterFrame:GetRight() * k > L.Ventana():GetLeft() * e + 1 then anotar("SE TAPAN", "el libro y la ventana del personaje") end
			L.Equipo()
		end
		dormir(1.5)
	end
	-- el personaje en 3D: que esté, que gire y que vuelva después de pasar la hoja
	local m3 = p.figura
	if not m3.f then anotar("SIN MODELO", "el juego no dejó crear el personaje en 3D")
	else
		dormir(1)
		local _, archivo = pcall(m3.f.GetModelFileID, m3.f)
		caja.modelo = { visible = m3.f:IsVisible(), archivo = tostring(archivo), giro = m3.giro }
		if not m3.f:IsVisible() then anotar("SIN MODELO", "el personaje no volvió después de pasar la hoja") end
		ver(n .. ", tu personaje girado", function() m3.giro = math.pi / 2 m3:Vestir() end, { espera = 1, igual = true, sinPasar = true })
		m3.giro = 0
		m3:Vestir()
	end
	desplegables(n, p.filtro, true)
	p.ranura = nil
	desplegables(n, p.rama)
	L.Refrescar()
	local m = p.m[1]
	if m:IsVisible() and m.mejora then ventana(n .. ", por qué", function() G.Porque.Pieza(m.mejora) end) end
end
PAGINA["Mazmorras"] = function(p, n)
	local X, V = G.Mazmorras, L.VistaMazmorras
	for _, bandas in ipairs({ false, true }) do
		V.m = nil
		ver(n .. (bandas and ", bandas" or ", lista"), function() L.VerMazmorras(bandas) end, { espera = 1 })
		bajarTodo(n .. (bandas and ", bandas" or ", lista"))
	end
	-- una vieja, una nueva y una banda: la portada y un jefe, con cada marca que tenga algo
	for _, cual in ipairs({ "Monasterio Escarlata", "Salón de los Feudales", "Guarida de Onyxia" }) do
		local m = X.De(cual)
		if not m then anotar("NO RESPONDE", "abrir " .. cual)
		else
			local J, p = X.Jefes(m), L.PaginaDe(m.banda and "Bandas" or "Mazmorras")
			for _, j in ipairs({ false, J[1], J[#J] ~= J[1] and J[#J] or nil }) do
				for k, h in ipairs({ "resumen", "botin", "habilidades", "modelo", "mapa", "misiones" }) do
					L.VerMazmorra(m, j or nil, "resumen")
					if X.Tiene(h) then ver(n .. ", " .. cual .. (j and ", " .. j.nombre or "") .. ", " .. h, function() tocar(p.marcas[k], "marca " .. k) end, { espera = 1, igual = true }) end
				end
			end
		end
	end
	-- el plano, acercado con la rueda
	local conPlano = X.De("Monasterio Escarlata")
	if conPlano and conPlano.mapa then
		L.VerMazmorra(conPlano, nil, "mapa")
		dormir(1)
		local f = L.PaginaDe("Mazmorras").aMapa
		for _ = 1, 3 do
			intentar("acercar el plano", f:GetScript("OnMouseWheel"), f, 1)
			dormir(0.1) -- dos giros en el mismo cuadro cuentan una vez; acá afuera, porque adentro de "ver" no se puede esperar
		end
		ver(n .. ", plano acercado", function()
			if f.cerca < 1.5 then anotar("NO RESPONDE", "acercar el plano") end
		end, { espera = 0.6, igual = true })
	end
	V.m, V.que = nil, "elegir"
	L.Refrescar()
	-- la lengüeta tiene que hacer girar la hoja, ida y vuelta
	for _, va in ipairs({ "Bandas", "Mazmorras" }) do
		ver(n .. ", lengüeta hacia " .. va, function()
			for _, t in ipairs(L.lenguetas) do if t:IsVisible() and L.Actual() ~= va then tocar(t.b, "lengüeta") end end
			if L.Actual() ~= va then anotar("NO RESPONDE", "la lengüeta " .. va) end
		end, { espera = 0.35, enPase = true, igual = true })
		dormir(1)
	end
end
PAGINA["Diario"] = function(p, n)
	desplegables(n, p.fPer, true)
	for _, o in ipairs(p.fPer.opciones()) do
		for _, v in ipairs({ "vDias", "vCon", "vOro" }) do
			ver(n .. ", " .. o[1] .. ", " .. v, function()
				p.fPer.ponerlo(o[2])
				tocar(p[v], v, function() return G.DB.diario.izq == ({ vDias = "dias", vOro = "oro", vCon = "consejos" })[v] end)
			end, { espera = 1.5 })
		end
		for k = 1, #p.bV do
			ver(n .. ", " .. o[1] .. ", vista " .. k, function() return tocar(p.bV[k], "vista " .. k) end, { espera = 1.3 })
			bajarTodo(n .. ", " .. o[1] .. ", vista " .. k)
			-- adentro de una visita o de un recorrido
			local f = p.f and p.f[1]
			if f and f:IsVisible() and f:IsMouseEnabled() and f:GetScript("OnClick") then
				ver(n .. ", " .. o[1] .. ", vista " .. k .. ", por dentro", function() f:GetScript("OnClick")(f, "LeftButton") end, { espera = 0.6 })
				if p.dentro and p.volver and p.volver:IsVisible() then p.volver:GetScript("OnClick")(p.volver, "LeftButton") end
			end
		end
	end
end
PAGINA["Guía"] = function(p, n)
	for k, f in ipairs(p.f) do ver(n .. ", " .. k, function() tocar(f, "capítulo " .. k, function() return p.n == k end) end) end
end
PAGINA["Opciones"] = function(p, n)
	desplegables(n, p.idioma, true)
	for k, b in ipairs({ p.atajo, p.teclas[1] }) do
		ver(n .. ", esperando teclas " .. k, function() tocar(b, "tecla " .. k, function() return b.espera end) end, { igual = true, sinPasar = true })
		b:GetScript("OnKeyDown")(b, "ESCAPE")
		if b.espera then anotar("NO RESPONDE", "Escape al esperar teclas") end
	end
	ventana("Reporte", G.Reporte.Abrir)
end

-- quién sos y qué tenés, con los números del juego: con esto el mismo personaje se vuelve a armar afuera y se revisan sus consejos. Sin el nombre.
local function quienSoy()
	local P, t = G.R.P, { bolsas = {}, banco = {}, puesto = {}, prof = {}, sabe = {}, cosas = {}, talentos = G.PJ.rama }
	t.clase, t.raza, t.faccion = select(2, UnitClass("player")), select(2, UnitRace("player")), UnitFactionGroup("player")
	t.nivel, t.zona, t.cobre, t.hora = UnitLevel("player"), P.zona, math.floor((P.dinero or 0) * 100 + 0.5), date("%d/%m %H:%M")
	for p, x in pairs(P.prof) do t.prof[p] = x[1] .. "/" .. x[2] end
	for rid in pairs(P.sabe or {}) do t.sabe[#t.sabe + 1] = rid end
	for _, o in ipairs(G.R.items) do
		local link = (o.link or ""):match("item:[%-%d:]*") or tostring(o.id)
		t.cosas[o.id] = (o.calidad or 1) .. "/" .. G.Juego.Suelto(o.id) .. "/" .. tostring(o.nombre) -- calidad, lo que paga un vendedor y nombre
		if (o.bolsas or 0) > 0 then t.bolsas[#t.bolsas + 1] = link .. " x" .. o.bolsas end
		if (o.banco or 0) > 0 then t.banco[#t.banco + 1] = link .. " x" .. o.banco end
	end
	for r = 1, 18 do local l = GetInventoryItemLink("player", r) if type(G.Juego.visible(l)) == "string" then t.puesto[r] = l:match("item:[%-%d:]*") end end
	caja.yo = t
end

local function recorrido(corta)
	local QUIETO = { ["Inicio"] = true, ["Hacer oro"] = true, ["Bolsas y banco"] = true, ["Mi personaje"] = true }
	guardarConsejos()
	intentar("quién soy", quienSoy)
	caja.estados = {}
	for k, e in ipairs(G.Juego.Estados(true)) do caja.estados[k] = e.n .. ": " .. G.T(e.t) end
	caja.tsm = { addon = G.Juego.AddOn("TradeSkillMaster"), medida = copiar(G.Ventas.medida), leido = G.Ventas.tsm or false, fecha = G.Ventas.Fecha() }
	caja.idioma = G.Idioma.Cual()
	dormir(2)
	for _, n in ipairs(L.ORDEN) do
		if not corta or Ap.CAMBIO[n] then
			soloEstas, van = corta and type(Ap.CAMBIO[n]) == "table" and Ap.CAMBIO[n] or nil, {}
			ver(n, function() L.Ir(n) end, { espera = corta and 1.2 or 2, quieto = not corta and QUIETO[n], igual = true, siempre = true })
			local p = L.PaginaDe(n)
			estados(n)
			carteles(n, 5)
			bajarTodo(n, n == "Objetos" and 3 or nil)
			if PAGINA[n] then PAGINA[n](p, n) end
			-- si algo lo llevó a otra página, vuelve
			if L.Actual() ~= n then L.Ir(n) dormir(1) end
		end
	end
	soloEstas = nil
	if not corta or Ap.CAMBIO["Carteles"] then
		L.Ir("Inicio")
		dormir(1.5)
		comparaciones()
	end
	-- lo que se apoya en el juego o en otro add-on y no se puede probar afuera: el mapa, el sonido de la lista y lo que Mazmorras le pide al juego
	if not corta then intentar("lugares", function()
		local vistos, sin, van = {}, {}, 0
		local function zona(z)
			if z and z ~= "" and not vistos[z] and not G.EsMazmorra[z] then -- adentro de una mazmorra no hay mapa que abrir
				vistos[z], van = true, van + 1
				if not G.MapaDe(z) then sin[#sin + 1] = z end
			end
		end
		for _, f in pairs(G.Fuentes) do for _, v in ipairs(f.v or {}) do if v[3] then zona(v[2]) end end end
		for _, r in ipairs(G.Base.rec) do local l = G.Lugar(r.txt) if l then zona(l.zona) end end
		caja.zonas = { vistas = van, sinMapa = sin }
		if #sin > 0 then pantalla = { n = "Zonas del mapa", mal = {} } anotar("ZONA SIN MAPA", #sin .. " de " .. van, table.concat(sin, ", ")) caja.pantallas[#caja.pantallas + 1] = pantalla end
		caja.mazmorras = {}
		for _, t in ipairs(G.Mazmorras.Comprobar()) do caja.mazmorras[t[1]] = (t[2] and "bien: " or "no: ") .. t[3] end
		caja.sonidoLista = PlaySound(11562, "Master") == true
	end) end
	-- el mapa del libro: cada cosa que muestra, la lámina a medio abrir (si el juego inclina bien los dibujos) y las distancias
	if not corta or Ap.CAMBIO["Mapa"] then
		local M, F, quieta = G.Atlas, G.Pliego, { espera = 1.2, igual = true }
		local abierta = G.PJ.lamina
		G.PJ.lamina = nil
		local function probar(n, lugar)
			L.Abrir("Profesiones")
			dormir(1)
			ver(n, function()
				if not lugar or not G.VerEnMapa(lugar) then anotar("NO RESPONDE", "abrir el mapa del libro") end
				if not L.Abierto() or L.Actual() ~= "Mis marcas" then anotar("NO RESPONDE", "llegar a la hoja del mapa") end
				if WorldMapFrame and WorldMapFrame:IsShown() then anotar("NO RESPONDE", "abrió el mapa del juego") end
			end, { espera = 3, igual = true })
		end
		ver("Mapa, mis marcas", function() G.Mapa.MisMarcas() L.Ir("Mis marcas") end, { espera = 3, igual = true })
		probar("Mapa con una persona", { quien = "Prueba", zona = "Los Humedales", x = 8.1, y = 58.4 })
		probar("Mapa, territorios para subir Minería", G.DondeSubir("Minería", 150, G.Recoleccion["Minería"][3][3]))
		probar("Mapa, territorios con hierro", G.DondeSeJunta(2772, "Minería", ""))
		-- un recorrido: la serie más larga que entra bien
		local larga, cuantas = nil, 1
		for id in pairs(G.SeriePaso) do
			local s = G.Misiones.De(id)
			if s and #s.pasos > cuantas and #s.pasos <= 8 then larga, cuantas = s, #s.pasos end
		end
		if larga then probar("Mapa, recorrido de una misión", G.Misiones.Recorrido(larga, "Prueba")) end
		probar("Mapa, de cerca", { quien = "Prueba", zona = "Los Humedales", x = 49.9, y = 39.4 })
		for k, t in ipairs({ 0.15, 0.3, 0.45, 0.6, 0.8 }) do -- quieta en ese momento, para la foto
			ver("Mapa, lámina a medio abrir " .. k, function() F.Congelar(t) end, { espera = 0.5, igual = true, sinPasar = true })
		end
		F.Congelar()
		ver("Mapa, lámina abierta", function() F.Poner(true, nil, true) end, quieta)
		ver("Mapa, lámina abierta, el continente", function() M.Ir(2430, 940, 0.62, true) end, quieta)
		ver("Mapa, lámina abierta, el mundo", function() M.Ir(1480, 950, 0.178, true) end, quieta)
		ver("Mapa, lámina abierta, bien cerca", function() local x, y = M.Lugar(1437, 49.9, 39.4) M.Ir(x, y, 6.4, true) end, quieta)
		F.Poner(false, nil, true)
		do -- barcos, entradas y maestros de vuelo: que estén, con su nombre en el idioma del juego
			local Q, hay = G.Puertos, {}
			for _, q in ipairs(Q.P) do hay[q.que] = (hay[q.que] or 0) + 1 end
			if not (hay.barco and hay.zepelin and hay.tranvia and hay.entrada and hay.vuelo) then anotar("NO RESPONDE", "los barcos, las entradas o los maestros de vuelo") end
			local barco, maz
			for _, q in ipairs(Q.P) do
				if q.que == "barco" and q.va[1].mapa > 0 and not G.Ciudades.D[q.mapa] then barco = barco or q end
				if q.que == "entrada" and not G.Ciudades.D[q.mapa] then maz = maz or q end
			end
			if barco then
				ver("Mapa, un barco de cerca", function() M.Ir(barco.x, barco.y, 2.4, true) end, quieta)
				ver("Mapa, a dónde va el barco", function() Q.Viajar(barco) end, { espera = 5, igual = true, sinPasar = true })
				if not (Q.volver and Q.volver:IsShown()) then anotar("NO RESPONDE", "el viaje del barco") end
				Q.Soltar()
			end
			if maz then ver("Mapa, la entrada de una mazmorra", function() M.Ir(maz.x, maz.y, 3, true) Q.Ficha(maz) end, { espera = 1.2, igual = true, sinPasar = true }) Q.Cerrar() end
		end
		for id, c in pairs(G.Ciudades.D) do -- las ciudades por dentro; una, con la lámina abierta
			local i = C_Map.GetMapInfo(id)
			local nombre = i and i.name or id
			if not corta or id < 1456 then ver("Mapa, ciudad " .. nombre, function() M.IrACiudad(id, c.barrios[1][1], c.barrios[1][2], true) end, quieta) end
			if id == 1453 then
				ver("Mapa, ciudad, el camino", function() G.VerEnMapa({ quien = "Gelman Petramano", zona = nombre, mapa = id, x = 59.2, y = 37.8 }) end, { espera = 5, igual = true })
				if c.p < 1 then anotar("NO RESPONDE", "abrir " .. nombre .. " por dentro") end
				ver("Mapa, ciudad, a medio pintar", function() M.Ir(c.cx, c.cy, 2, true) M.IrACiudad(id, 59, 38) end, { espera = 1.1, igual = true, sinPasar = true })
			end
		end
		G.PJ.lamina = abierta
		G.Mapa.MisMarcas()
		-- el mapa del juego, y la vuelta al libro
		if not InCombatLockdown() and WorldMapFrame and not WorldMapFrame:IsShown() then
			enMapa = true
			local carga = { listo = function() return not WorldMapFrame.AreDetailLayersLoaded or WorldMapFrame:AreDetailLayersLoaded() end, sinAviso = true, espera = 3, sinPasar = true, igual = true }
			ver("Mapa del juego", function()
				G.VerEnJuego({ quien = "Prueba", zona = "Los Humedales", x = 8.1, y = 58.4 })
				if L.Abierto() then anotar("NO RESPONDE", "cerrar el libro al abrir el mapa") end
			end, carga)
			if WorldMapFrame:IsShown() then intentar("cerrar el mapa", ToggleWorldMap) end
			dormir(1)
			if not L.Abierto() then
				pantalla = { n = "Mapa del juego, al cerrarlo", mal = {} }
				anotar("NO RESPONDE", "volver al libro donde estaba")
				caja.pantallas[#caja.pantallas + 1] = pantalla
			end
			enMapa = false
		end
		L.Abrir()
		dormir(0.5)
	end
	do -- el tutorial de TSM, hoja por hoja
		local v, hojas = G.Tsm.Hojas()
		for k, h in ipairs(hojas) do if not corta or k <= 3 then ver("TSM, " .. h[1], h[2], { espera = 0.8, igual = true, sinPasar = true }) end end
		v:Hide()
	end
	if not corta or Ap.CAMBIO["Paso"] then ver("Cartel de paso terminado", function()
		G.Pasos.Mostrar({ oficio = "Herrería", t = "Herrería: 125", a = "Terminaste este paso.", icono = "Interface\\Icons\\Trade_BlackSmithing", b = "Seguí con Leotardos de hierro verdes, hasta 145", c = "Te falta la receta: la enseña un instructor.", falta = true, lugar = { quien = "Prueba", zona = "Los Humedales", x = 8.1, y = 58.4 } })
	end, { igual = true, sinPasar = true })
	if G.Pasos.Cartel() then G.Pasos.Cartel():Hide() end end
	if corta then return end
	do
		G.Tutorial.Empezar()
		for k = 1, G.Tutorial.Cuantos() do
			-- a mitad del pase: la sombra tiene que tapar también las hojas que se dan vuelta
			ver("Tutorial, pase al paso " .. k, function() G.Tutorial.Ir(k) end, { espera = 0.3, sinPasar = true, enPase = true })
			ver("Tutorial, paso " .. k, function() G.Tutorial.Ir(k) end, { espera = 1.8, sinPasar = true, igual = true })
		end
		G.Tutorial.Ocultar()
		-- el otro idioma, en cada página
		local era = G.Idioma.Cual()
		for _, i in ipairs(G.Idioma.IDIOMAS) do
			if i[2] ~= era then
				G.Idioma.Poner(i[2])
				for _, n in ipairs(L.ORDEN) do ver("En " .. i[1] .. ", " .. n, function() L.Ir(n) end, { espera = 1.5, sinPasar = true }) end
			end
		end
		G.Idioma.Poner(era)
		-- más chico y más grande
		for _, e in ipairs({ 0.7, 1.25 }) do
			for _, n in ipairs({ "Inicio", "Hacer oro" }) do ver("Tamaño " .. e .. ", " .. n, function() L.Escala(e) L.Ir(n) end, { espera = 1.8, igual = true }) end
		end
		if antes.escala then L.Escala(antes.escala) end
		-- al lado de otra ventana, como la subasta, y de vuelta al centro
		local v = CreateFrame("Frame", nil, UIParent)
		v:SetSize(800, 538)
		v:SetPoint("TOPLEFT", 20, -104)
		local w0, entro = L.Ventana():GetEffectiveScale(), nil
		ver("Al lado de la subasta", function()
			L.Ir("Profesiones")
			entro = L.AlLado(v)
			local k = L.Ventana():GetScale()
			if entro and (L.Ventana():GetLeft() * k < v:GetRight() or L.Ventana():GetRight() * k > UIParent:GetWidth() + 1) then anotar("ENCIMADOS", "el libro y la subasta") end
		end, { espera = 1.5, igual = true, sinPasar = true })
		L.Volver()
		v:Hide()
		local k = L.Ventana():GetScale()
		-- si no entraba al lado no se movió: no hay de dónde volver
		if entro and (math.abs((L.Ventana():GetLeft() + L.Ventana():GetRight()) / 2 * k - UIParent:GetWidth() / 2) > 1 or math.abs(L.Ventana():GetEffectiveScale() - w0) > 0.001) then anotar("NO RESPONDE", "volver al centro") end
	end
	if not (AuctionHouseFrame and AuctionHouseFrame:IsShown()) and G.Juego.HayAuctionator() then ver("Aviso con la subasta cerrada", function() G.Extras.PasarLista("Herrería", {}) end, { espera = 1, igual = true, sinPasar = true }) end
	-- pasar muchas hojas rápido: tienen que sonar todas
	Z.mudos = 0
	for k = 1, 6 do
		L.Ir(L.ORDEN[k])
		dormir(0.25)
	end
	dormir(1)
	caja.mudos = Z.mudos
end

-- ---- principio y final
local GUARDA = { "despues", "marcas", "pocas", "fuente", "listaToda", "modo", "filtro", "rama", "orden", "ocultos", "nunca", "sigo", "hasta", "tinta", "lamina", "enElJuego" }
local function sueltas(p) -- lo que tenía elegido cada página
	local t = {}
	for k, v in pairs(p) do if type(k) == "string" and type(v) ~= "table" and type(v) ~= "function" and type(v) ~= "userdata" then t[k] = v end end
	return t
end
-- El cartel del final: grande, en el medio, y se queda hasta que lo cerrás.
local function cartelFinal(t, d, boton, alTocar)
	local f = Ap.cartel
	if not f then
		f = Z.dialogo(UIParent, 520, 250)
		f:SetPoint("CENTER", 0, 60)
		f:SetFrameStrata("FULLSCREEN_DIALOG")
		f:SetToplevel(true)
		f.i = Z.icono(f, 48, 28, 28)
		f.t = Z.sombra(Z.en(f, 92, 30, 21, Z.ORO, "LEFT", 396, nil, true))
		f.s = Z.sombra(Z.en(f, 92, 58, 12, "C8B890", "LEFT", 396))
		f.d = Z.sombra(Z.en(f, 28, 94, 15, "FFFFFF", "LEFT", 464, 5))
		f.si = Z.boton(f, 28, 200, 300, 30, "", nil, function() f.alTocar() end, 14)
		f.no = Z.boton(f, 372, 200, 120, 30, "Cerrar", nil, function() f:Hide() end, 14)
		Ap.cartel = f
	end
	f.i:SetTexture(t.icono)
	f.t:SetText(t[1])
	f.s:SetText(t[2])
	f.d:SetText(d)
	f.alTocar = alTocar
	f.si:SetShown(boton ~= nil)
	if boton then f.si:Poner(boton) end
	f:Show()
	Z.sonar("abrir")
	return f
end
local function recargar() if C_UI and C_UI.Reload then C_UI.Reload() else ReloadUI() end end
local function plural(n, uno, muchos) return n .. " " .. (n == 1 and uno or muchos) end
local function terminar(porque)
	if not marcha then return end
	marcha, soloEstas = nil, nil
	reloj:Hide()
	Ap.Corriendo = nil
	if caja.pantallas[#caja.pantallas] ~= pantalla then caja.pantallas[#caja.pantallas + 1] = pantalla end
	caja.corte, caja.termino = porque, date("%d/%m %H:%M:%S")
	-- todo queda como estaba
	GameTooltip:Hide()
	Z.cerrarLista()
	G.Tooltip.siempre = nil
	G.Tutorial.Ocultar()
	G.DB.tutorialVisto = antes.tutorial
	G.DB.tsmNo = antes.tsm
	for _, f in ipairs(Z.DIALOGOS) do if f ~= Ap.cartel and f:IsVisible() then f:Hide() end end
	if antes.idioma ~= G.Idioma.Cual() then G.Idioma.Poner(antes.idioma) end
	for _, k in ipairs(GUARDA) do
		local v = antes.pj[k]
		if type(v) == "table" and type(G.PJ[k]) == "table" then
			wipe(G.PJ[k])
			for a, b in pairs(v) do G.PJ[k][a] = b end
		else G.PJ[k] = v end
	end
	G.DB.diario = antes.diario
	for _, n in ipairs(L.ORDEN) do
		local p, a = L.PaginaDe(n), antes.paginas[n]
		for k in pairs(sueltas(p)) do if a[k] == nil then p[k] = nil end end
		for k, v in pairs(a) do p[k] = v end
	end
	if antes.escala and G.DB.escala ~= antes.escala then L.Escala(antes.escala) end
	G.DB.lugar = antes.lugar
	caja.fallas = {}
	for _, e in ipairs(G.DB.fallas or {}) do if e.version == caja.version then caja.fallas[#caja.fallas + 1] = copiar(e) end end
	caja.avisar = true
	G.Ya()
	if L.Abierto() then L.Ir(antes.pagina or "Inicio") end
	local hizo = "Miré " .. plural(caja.miradas, "pantalla", "pantallas") .. ", saqué " .. plural(caja.fotos, "foto", "fotos") .. " y anoté " .. (caja.total == 0 and "cero cosas" or plural(caja.total, "cosa", "cosas")) .. " para revisar."
	if porque then
		cartelFinal({ "La autoprueba se cortó", "A las " .. date("%H:%M") .. ": " .. porque, icono = "Interface\\Icons\\INV_Misc_PocketWatch_01" }, hizo .. " Lo hecho hasta acá sirve: tocá Guardar para no perderlo. Para hacerla entera, escribí /gri autoprueba.", "Guardar lo hecho", recargar)
	else
		cartelFinal({ "¡La autoprueba terminó!", "Empezó " .. caja.hora:match("%d+:%d+") .. " y terminó " .. date("%H:%M") .. ". Llegó hasta el final.", icono = "Interface\\Icons\\INV_Misc_Book_09" }, hizo .. "\n\nFalta un solo paso: tocá Guardar. La pantalla se recarga unos segundos y otro cartel te confirma que quedó todo guardado.", "Guardar", recargar)
	end
end
Ap.Terminar = terminar
function Ap.Seguir()
	if not marcha then return end
	if InCombatLockdown() then return terminar("entraste en combate.") end
	if not enMapa and not L.Abierto() then return terminar("se cerró el libro.") end
	local ok, e = coroutine.resume(marcha)
	if not ok then
		anotar("ERROR", "recorrido", tostring(e))
		return terminar("tuve un error y ya lo anoté.")
	end
	if marcha and coroutine.status(marcha) == "dead" then terminar() end
end
-- después de recargar: la confirmación de que quedó guardado
function Ap.Confirmar()
	local c = G.DB.autoprueba
	if type(c) ~= "table" or not c.avisar then return end
	c.avisar = nil
	cartelFinal({ "Quedó todo guardado", "Autoprueba de las " .. (tostring(c.hora):match("%d+:%d+") or "?"), icono = "Interface\\Icons\\INV_Misc_Book_09" }, "Se guardaron " .. plural(tonumber(c.miradas) or 0, "pantalla", "pantallas") .. " y " .. plural(c.fotos or 0, "foto", "fotos") .. (c.corte and ", hasta donde llegó." or ". La autoprueba está completa.") .. "\n\nYa podés seguir jugando o cerrar el juego.")
end

function Ap.Empezar(corta)
	if marcha then return terminar("la cortaste vos.") end
	if InCombatLockdown() then return G.Decir("Estás en combate: probá cuando termine.") end
	if not G.R then return G.Decir("Todavía estoy leyendo tus cosas. Probá de nuevo en unos segundos.") end
	local instalada = C_AddOns.GetAddOnMetadata("GrimorioDeOro", "Version")
	if corta and Ap.CAMBIO_DE ~= instalada then
		corta = nil
		G.Decir("No tengo anotado qué cambió en la versión " .. tostring(instalada) .. ": hago la completa.")
	end
	Ap.Corriendo = true
	if Ap.cartel then Ap.cartel:Hide() end
	G.Tutorial.Ocultar()
	L.Abrir()
	local ancho, alto = 0, 0
	if GetPhysicalScreenSize then ancho, alto = GetPhysicalScreenSize() end
	caja = { version = C_AddOns.GetAddOnMetadata("GrimorioDeOro", "Version"), corta = corta or nil, hora = date("%d/%m %H:%M:%S"), ancho = ancho, alto = alto, escala = L.Ventana():GetEffectiveScale(), total = 0, fotos = 0, repetidas = 0, miradas = 0, pantallas = {}, letras = {} }
	G.DB.autoprueba = caja
	avisado, vistas, retratados = {}, {}, { cartel = {} }
	soloEstas = nil
	antes = { idioma = G.Idioma.Cual(), pagina = L.Actual(), diario = G.DB.diario, escala = G.DB.escala or 1, lugar = G.DB.lugar, tutorial = G.DB.tutorialVisto, tsm = G.DB.tsmNo, pj = {}, paginas = {} }
	for _, k in ipairs(GUARDA) do antes.pj[k] = type(G.PJ[k]) == "table" and copiar(G.PJ[k]) or G.PJ[k] end
	for _, n in ipairs(L.ORDEN) do antes.paginas[n] = sueltas(L.PaginaDe(n)) end
	G.DB.diario = copiar(antes.diario)
	pantalla = { n = "armado", mal = {} }
	caja.pantallas[1] = pantalla
	-- el ancho real de la letra del juego, para comparar con el que uso al diseñar
	local t = Z.texto(UIParent, 12, Z.TINTA, "LEFT")
	t:SetPoint("BOTTOMLEFT", UIParent, "TOPRIGHT", 50, 50)
	for _, s in ipairs({ "abcdefghijklmnñopqrstuvwxyz", "ABCDEFGHIJKLMNÑOPQRSTUVWXYZ", "0123456789 .,:;()+-×%", "Lo que más te conviene hoy" }) do
		t:SetText(s)
		caja.letras[#caja.letras + 1] = { s, t:GetUnboundedStringWidth() }
	end
	t:SetText("")
	t:Hide()
	G.Decir("Empieza la autoprueba" .. (corta and " corta" or " completa") .. ". Tarda " .. (corta and "unos 3" or "unos 15 a 20") .. " minutos: no toques nada. No vendo, no compro y no gasto nada. Cuando termine te sale un cartel grande. Para cortarla, cerrá el libro: lo hecho queda.")
	marcha = coroutine.create(function() recorrido(corta) end)
	Ap.Seguir()
end

-- ---- mientras jugás: compara lo que dice el libro con lo que muestra el juego y anota las diferencias en G.DB.vigia. Solo mira: no toca nada ni guarda nombres de jugadores.
local visible = G.Juego.visible
local function apuntar(tipo, clave, dato)
	if type(G.DB.vigia) ~= "table" then G.DB.vigia = {} end
	local v = G.DB.vigia
	v.version = C_AddOns.GetAddOnMetadata("GrimorioDeOro", "Version")
	if type(v[tipo]) ~= "table" then v[tipo] = {} end
	local n = 0
	for _ in pairs(v[tipo]) do n = n + 1 end
	if n < 150 or v[tipo][clave] then v[tipo][clave] = date("%d/%m %H:%M") .. " " .. dato end
end
-- lo que cobra un vendedor contra lo que dice el libro. La reputación baja el precio: por eso va también cómo te trata (4: neutral)
local function mirarVendedor()
	local trato, bien = visible(UnitReaction and UnitReaction("npc", "player")), 0
	for k = 1, visible(GetMerchantNumItems()) or 0 do
		local id, precio, pila = visible(GetMerchantItemID and GetMerchantItemID(k)), nil, nil
		if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
			local i = C_MerchantFrame.GetItemInfo(k)
			if i then precio, pila = visible(i.price), visible(i.stackCount) end
		elseif GetMerchantItemInfo then
			local _, _, p, c = GetMerchantItemInfo(k)
			precio, pila = visible(p), visible(c)
		end
		local o = type(id) == "number" and G.Base.obj[id]
		if o and (o.v or 0) > 0 and type(precio) == "number" and precio > 0 then
			local uno = precio / math.max(1, type(pila) == "number" and pila or 1)
			if uno > o.v * 1.01 + 1 or uno < o.v * 0.79 - 1 then apuntar("vendedor", id, (o.n or "") .. ": cobra " .. math.floor(uno + 0.5) .. ", el libro dice " .. o.v .. ", trato " .. tostring(trato)) else bien = bien + 1 end
		end
	end
	if bien > 0 then apuntar("vendedorBien", tostring(visible(UnitName("npc"))), bien .. " precios coinciden, trato " .. tostring(trato)) end
end
-- las habilidades que la ventana del instructor deja aprender, contra las que cuenta Inicio
local function mirarInstructor()
	if IsTradeskillTrainer and IsTradeskillTrainer() then return end
	local n, cuesta = 0, 0
	for k = 1, visible(GetNumTrainerServices()) or 0 do
		local _, tipo = GetTrainerServiceInfo(k)
		if visible(tipo) == "available" then n, cuesta = n + 1, cuesta + (visible((GetTrainerServiceCost(k))) or 0) end
	end
	local T = G.Extras.Entrenador()
	if T.exacto then apuntar("instructor", (n == #T.ahora and cuesta == T.costo) and "igual" or "distinto", "ventana " .. n .. " por " .. cuesta .. ", libro " .. #T.ahora .. " por " .. T.costo) end
end
-- cuánto se queda de verdad la casa de subastas en cada venta
local function mirarCorreo()
	for k = 1, visible(GetInboxNumItems()) or 0 do
		local tipo, objeto, _, precio, _, deposito, comision = GetInboxInvoiceInfo(k)
		tipo, objeto, precio, deposito, comision = visible(tipo), visible(objeto), visible(precio), visible(deposito), visible(comision)
		if tipo == "seller" and objeto and type(precio) == "number" and precio > 0 and type(comision) == "number" then
			apuntar("ventas", objeto .. " " .. precio, "comisión " .. comision .. " (" .. string.format("%.1f", 100 * comision / precio) .. "%), depósito " .. tostring(deposito))
		end
	end
end
-- lo que el libro cree que hay en las bolsas contra lo que cuenta el juego, y el equipo del que no tengo números
local function mirarBolsas()
	if not G.R or G.Calculando() or InCombatLockdown() then return end
	local por = {}
	for _, o in ipairs(G.R.items) do
		por[o.id] = (por[o.id] or 0) + o.bolsas
		if o.sePone and (o.calidad or 1) >= 2 and not G.Pieza(o.id) then apuntar("sinNumeros", o.id, tostring(o.nombre)) end
	end
	for id, n in pairs(por) do
		local hay = visible(C_Item.GetItemCount(id, false))
		if type(hay) == "number" and hay ~= n then apuntar("bolsas", id, "libro " .. n .. ", juego " .. hay) end
	end
end
-- después de cerrar una ventana el libro vuelve a contar: se compara cuando ya terminó
local pedido
local function enRato(f, t) C_Timer.After(t, function() if not Ap.Corriendo then pcall(f) end end) end
local function bolsasEnRato()
	if pedido then return end
	pedido = true
	C_Timer.After(6, function()
		pedido = nil
		if not Ap.Corriendo and L.Abierto() then pcall(mirarBolsas) end
	end)
end
local function rectDe(f)
	local k = f:GetEffectiveScale()
	return f:GetLeft() * k, f:GetRight() * k, k
end
local alLado, volver, antesDe = L.AlLado, L.Volver, nil
function L.AlLado(v)
	local libro = L.Ventana()
	if not antesDe and libro and libro:IsShown() then local ok, a, b = pcall(rectDe, libro) if ok then antesDe = { a, b } end end
	local entro = alLado(v)
	if Ap.Corriendo or not entro then return entro end
	enRato(function()
		local a, b, k = rectDe(L.Ventana())
		local c, d = rectDe(v)
		apuntar("alLado", (a >= d - 1 or b <= c + 1) and "sin taparse" or "se tapan", string.format("libro %d a %d, subasta %d a %d, escala %.2f", a, b, c, d, k))
	end, 1)
	return entro
end
function L.Volver()
	volver()
	local era = antesDe
	antesDe = nil
	if Ap.Corriendo or not era then return end
	enRato(function()
		if not L.Abierto() or L.Suyo() then return end -- en ese segundo se puso otra vez al lado de una ventana: no es que no haya vuelto
		local a, b = rectDe(L.Ventana())
		apuntar("volver", math.abs(a - era[1]) < 2 and math.abs(b - era[2]) < 2 and "a su lugar" or "a otro lugar", string.format("antes %d a %d, después %d a %d", era[1], era[2], a, b))
	end, 1)
end
local VIGIA = {
	MERCHANT_SHOW = function() enRato(mirarVendedor, 0.8) end,
	TRAINER_SHOW = function() enRato(mirarInstructor, 1.5) end,
	MAIL_INBOX_UPDATE = function() enRato(mirarCorreo, 0.3) end,
	MAIL_CLOSED = bolsasEnRato, AUCTION_HOUSE_CLOSED = bolsasEnRato, MERCHANT_CLOSED = bolsasEnRato, BAG_UPDATE_DELAYED = bolsasEnRato,
}
local vf = CreateFrame("Frame")
vf:SetScript("OnEvent", function(_, e) pcall(VIGIA[e]) end)
for e in pairs(VIGIA) do pcall(vf.RegisterEvent, vf, e) end
