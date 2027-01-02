-- "Resumen del día": una hoja del Diario con lo que hiciste cada día. El oro ya lo anota Diario.lua;
-- acá se anotan los niveles, los puntos de profesión, lo fabricado y las piezas que te pusiste por primera vez.
local _, G = ...
local DIA = {}
G.Dia = DIA
local DI, L = G.Diario, G.Libro
local Z = L.piezas
local en, renglon, hex = Z.en, Z.renglon, Z.hex
local D, H = Z.DERECHA, Z.HOJA
local ROJO = "8F1A0A"
local MESES = { "enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre" }
local visible = G.Juego.visible

-- ---- lo que se anota. En el día: x.r = { nv = { de, a }, prof = { [nombre] = { de, a } }, hecho = { [receta] = cuántos }, piezas = { { id, enlace } } }
local nivel, puntos = nil, {} -- lo último que se vio: un día nuevo empieza desde ahí
local function hoy()
	if not G.PJ.diario then return end
	local x = DI.Dia()
	x.r = x.r or {}
	G.PJ.diario.desdeR = G.PJ.diario.desdeR or date("%Y-%m-%d")
	return x.r
end
local function anotar(t, k, antes, v)
	if t[k] then t[k][2] = v elseif antes ~= v then t[k] = { antes, v } end
end
function DIA.Mirar(sube)
	local r = hoy()
	if not r then return end
	local n = tonumber(sube) or visible(UnitLevel("player"))
	if type(n) == "number" and n > 0 then
		if nivel and n > nivel then anotar(r, "nv", nivel, n) end
		nivel = math.max(nivel or n, n)
	end
	for p, v in pairs(G.Juego.Profesiones()) do -- recién entrado puede venir vacío: no se toma como un cero
		local s = visible(v[1])
		if type(s) == "number" then
			if puntos[p] and s ~= puntos[p] then
				r.prof = r.prof or {}
				anotar(r.prof, p, puntos[p], s)
			end
			puntos[p] = s
		end
	end
end
local recetas
local function fabricado(hechizo)
	hechizo = visible(hechizo)
	if not hechizo then return end
	if not recetas then
		recetas = {}
		for _, r in ipairs(G.Base.rec) do recetas[r.rid] = r end
	end
	local q, r = recetas[hechizo], nil
	if q then r = hoy() G.HiceUna(hechizo) end
	if not r then return end
	r.hecho = r.hecho or {}
	r.hecho[hechizo] = (r.hecho[hechizo] or 0) + math.max(1, q.qty or 1)
end
-- Las piezas que ya tenías no cuentan como nuevas: la primera vez se anota todo lo puesto y lo guardado.
local function puestas(ver)
	for k = 1, 18 do
		local link = visible(GetInventoryItemLink("player", k))
		local id = link and tonumber(link:match("item:(%d+)"))
		if id then ver(id, link) end
	end
end
local function equipo()
	local U = G.PJ.usadas
	if not U then
		U = {}
		G.PJ.usadas = U
		for _, o in ipairs(G.PJ.banco and G.PJ.banco.items or {}) do U[o.id] = true end
		for b = 0, NUM_BAG_SLOTS or 4 do
			for h = 1, C_Container.GetContainerNumSlots(b) or 0 do
				local i = C_Container.GetContainerItemInfo(b, h)
				local id = i and visible(i.itemID) or i and tonumber((visible(i.hyperlink) or ""):match("item:(%d+)"))
				if id and C_Item.IsEquippableItem and C_Item.IsEquippableItem(id) then U[id] = true end
			end
		end
		return puestas(function(id) U[id] = true end)
	end
	puestas(function(id, link)
		if U[id] then return end
		U[id] = true
		local _, _, calidad = G.Juego.Ficha(id, link)
		local r = (calidad or 2) >= 2 and hoy() -- las blancas y las grises no son una "pieza nueva"
		if r then
			r.piezas = r.piezas or {}
			r.piezas[#r.piezas + 1] = { id, link }
		end
	end)
end
local f = CreateFrame("Frame")
local QUE = {
	PLAYER_LEVEL_UP = DIA.Mirar, SKILL_LINES_CHANGED = function() DIA.Mirar() end, PLAYER_EQUIPMENT_CHANGED = function() equipo() end,
	UNIT_SPELLCAST_SUCCEEDED = function(quien, _, hechizo) if visible(quien) == "player" then fabricado(hechizo) end end,
}
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(_, e, ...)
	if QUE[e] then return QUE[e](...) end
	f:UnregisterEvent(e)
	C_Timer.After(3, function() -- el oro, las profesiones y las bolsas ya llegaron
		DIA.Mirar()
		equipo()
		for k in pairs(QUE) do f:RegisterEvent(k) end
	end)
end)
-- si el archivo guardado quedó dañado, se descarta solo la parte rota
function DIA.Sanar(x)
	local r = x.r
	if r == nil then return end
	if type(r) ~= "table" then x.r = nil return end
	local function par(v) return type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number" end
	if not par(r.nv) then r.nv = nil end
	for _, k in ipairs({ "prof", "hecho", "piezas" }) do if type(r[k]) ~= "table" then r[k] = nil end end
	for n, v in pairs(r.prof or {}) do if type(n) ~= "string" or not par(v) then r.prof[n] = nil end end
	for n, v in pairs(r.hecho or {}) do if type(n) ~= "number" or type(v) ~= "number" then r.hecho[n] = nil end end
	for k = #(r.piezas or {}), 1, -1 do local v = r.piezas[k] if type(v) ~= "table" or type(v[1]) ~= "number" then table.remove(r.piezas, k) end end
end

-- ---- la hoja
local function cobre(c) return G.Plata(c / 100) end
local function conSigno(c) return (c < 0 and "-" or c > 0 and "+" or "") .. cobre(math.abs(c)) end
local function minuscula(t) return t:sub(1, 1):lower() .. t:sub(2) end
local function Titulo(f1) return f1 == date("%Y-%m-%d") and "Tu día de hoy" or "Tu " .. tonumber(f1:sub(9, 10)) .. " de " .. MESES[tonumber(f1:sub(6, 7))] end
local function dias()
	local F = {}
	for k in pairs(G.PJ.diario and G.PJ.diario.dias or {}) do F[#F + 1] = k end
	table.sort(F)
	return F
end
local function mayor(T)
	local cual
	for c, v in pairs(T) do if v > 0 and (not cual or v > T[cual] or v == T[cual] and c < cual) then cual = c end end
	return cual
end
local ORO = "Interface\\Icons\\INV_Misc_Coin_01"
function DIA.Filas(f1)
	local R, x, F = DI.Resumen(f1, f1), G.PJ.diario.dias[f1], {}
	local r = x and x.r or {}
	local function fila(t, d, v, h, icono, mas)
		F[#F + 1] = { t = t, d = d, v = v, h = h, icono = icono, link = mas and mas.link, id = mas and mas.id, notas = mas and mas.notas }
	end
	local va = R.entro - R.salio
	local movio = R.entro + R.salio > 0
	fila("Oro", movio and "Entraron " .. cobre(R.entro) .. " y salieron " .. cobre(R.salio) or "Sin movimientos.", movio and (va == 0 and "Igual" or conSigno(va)) or "", va < 0 and ROJO or Z.VERDE, ORO)
	if r.nv then fila("Nivel", "Del " .. r.nv[1] .. " al " .. r.nv[2], "+" .. r.nv[2] - r.nv[1], Z.VERDE, "Interface\\Icons\\Spell_ChargePositive") end
	-- las dos que más subieron, y el resto junto
	local P = {}
	for n, v in pairs(r.prof or {}) do if v[2] > v[1] then P[#P + 1] = { n, v[1], v[2] } end end
	table.sort(P, function(a, b)
		if a[3] - a[2] ~= b[3] - b[2] then return a[3] - a[2] > b[3] - b[2] end
		return a[1] < b[1]
	end)
	for k = 1, #P <= 3 and #P or 2 do fila(P[k][1], "De " .. P[k][2] .. " a " .. P[k][3], "+" .. P[k][3] - P[k][2], Z.VERDE, "Interface\\Icons\\" .. (G.IconoProf[P[k][1]] or "INV_Misc_Book_09")) end
	if #P > 3 then
		local T, N, suma = {}, {}, 0
		for k = 3, #P do
			T[#T + 1], suma = P[k][1], suma + P[k][3] - P[k][2]
			N[#N + 1] = P[k][1] .. ": de " .. P[k][2] .. " a " .. P[k][3]
		end
		fila("Otras profesiones", table.concat(T, ", "), "+" .. suma, Z.VERDE, "Interface\\Icons\\INV_Misc_Book_09", { notas = N })
	end
	local rid = mayor(r.hecho or {})
	if rid then
		local cual
		for _, q in ipairs(G.Base.rec) do if q.rid == rid then cual = q end end
		if cual then
			local N, suma = {}, 0
			for k, v in pairs(r.hecho) do for _, q in ipairs(G.Base.rec) do if q.rid == k then N[#N + 1], suma = { v, q.es }, suma + 1 end end end
			table.sort(N, function(a, b)
				if a[1] ~= b[1] then return a[1] > b[1] end
				return a[2] < b[2]
			end)
			local T = {}
			for k = 1, suma > 1 and math.min(#N, 10) or 0 do T[k] = N[k][1] .. " × " .. N[k][2] end
			fila("Lo que más fabricaste", cual.es, tostring(r.hecho[rid]), Z.TINTA, Z.iconoReceta(cual), { notas = T })
		end
	end
	local M = r.piezas or {}
	if M[1] then
		-- la mejor va adelante; las demás, en el cartel
		local O = {}
		for k, m in ipairs(M) do
			local nombre, _, calidad = G.Juego.Ficha(m[1], type(m[2]) == "string" and m[2] or nil)
			O[k] = { k = k, id = m[1], link = type(m[2]) == "string" and m[2]:match("item:[%-%d:]+") or nil, n = nombre or "Objeto " .. m[1], c = calidad or 1 }
		end
		table.sort(O, function(a, b)
			if a.c ~= b.c then return a.c > b.c end
			return a.k > b.k
		end)
		local T = {}
		for k = 2, #O do T[#T + 1] = "También te pusiste: " .. O[k].n end
		fila(#O == 1 and "Pieza nueva" or "Piezas nuevas", O[1].n .. (#O > 1 and " y " .. #O - 1 .. " más" or ""), #O > 1 and tostring(#O) or "", Z.TINTA, C_Item.GetItemIconByID(O[1].id) or "Interface\\Icons\\INV_Chest_Chain", { link = O[1].link, id = O[1].id, notas = T })
	end
	local gasto, deja = mayor(R.s), mayor(R.e)
	if gasto then fila("En qué se fue más", DI.Leer(gasto), conSigno(-R.s[gasto]), ROJO, DI.ICONO[gasto]) end
	if deja then fila("Lo que más te dejó", DI.Leer(deja), conSigno(R.e[deja]), Z.VERDE, DI.ICONO[deja]) end
	-- una sola frase, que diga por qué cerró así
	local esHoy, cierre = f1 == date("%Y-%m-%d"), nil
	if va < 0 then cierre = (esHoy and "Hasta ahora gastaste más de lo que entró." or "Gastaste más de lo que entró.") .. " Lo que más pesó: " .. minuscula(DI.Leer(gasto)) .. "."
	elseif va > 0 then cierre = (esHoy and "Hasta ahora entró más de lo que gastaste." or "Entró más de lo que gastaste.") .. " Lo que más ayudó: " .. minuscula(DI.Leer(deja)) .. "." end
	local desde = G.PJ.diario.desdeR
	local nota = (not desde or f1 < desde) and "De ese día tengo solo el oro. Los niveles, las profesiones, lo que fabricaste y las piezas nuevas se anotan desde el " .. (desde and DI.corta(desde) or "próximo día") .. "."
		or f1 == desde and (esHoy and "Este es" or "Este fue") .. " el primer día con resumen: puede faltar lo que hiciste antes de instalar esta versión." or nil
	return F, cierre, nota
end
local ALTO = 44
local function hacer(p)
	local h = CreateFrame("Frame", nil, p)
	h:SetAllPoints()
	h.t = Z.titulo(h, D, "")
	local function ir(paso) return function()
		p.dia = h[paso]
		L.Refrescar()
	end end
	local function flecha(x, cual, paso, t)
		local b = Z.botonImagen(h, x, 12, 28, "Interface\\Buttons\\UI-SpellbookIcon-" .. cual .. "Page", ir(paso))
		Z.ayuda(b, t, "Pasa a otro día con anotaciones.")
		return b
	end
	local volver = Z.volver(h, D + H, "Volver al diario", function()
		p.dia = nil
		L.Refrescar()
	end)
	local x = D + H - volver.ancho - 72
	h.menos, h.mas = flecha(x, "Prev", "antes", "Día anterior"), flecha(x + 30, "Next", "despues", "Día siguiente")
	h.t.ancho = x - D - 6
	h.t:SetWidth(h.t.ancho)
	h.f = {}
	for k = 1, 9 do
		local g = renglon(h, k, D, 50 + (k - 1) * ALTO, H, ALTO - 2)
		g.icono = Z.icono(g, 28, 7, 6)
		g.t = en(g, 46, 5, 14, Z.TINTA, "LEFT", 270)
		g.d = en(g, 46, 23, 12, Z.SUAVE, "LEFT", H - 54)
		g.v = en(g, H - 148, 5, 14, Z.TINTA, "RIGHT", 140)
		h.f[k] = g
	end
	h.cierre = en(h, D + 4, 0, 13, Z.TINTA, "LEFT", H - 8, 2)
	h.nota = en(h, D + 4, 0, 12, Z.SUAVE, "LEFT", H - 8, 3)
	h:Hide()
	return h
end
-- El botón que abre la hoja, en el lugar donde después está "Volver"
function DIA.Boton(p)
	p.bDia = Z.boton(p, D + H - 130, 14, 130, 23, "Resumen del día", nil, function()
		local F = dias()
		p.dia = p.unDia and p.diaVisto and G.PJ.diario.dias[p.diaVisto] and p.diaVisto or F[#F]
		p.cat, p.dentro, p.desdeOtros, p.barra.n = nil, nil, nil, 1
		L.Refrescar()
	end, 11)
	Z.ayuda(p.bDia, "Resumen del día", "Lo que hiciste en un día: oro, niveles, profesiones, lo que fabricaste y las piezas nuevas.")
end
-- Dibuja la hoja si está elegida. a y b: el período de la izquierda; tocar un día en el gráfico cambia también el resumen.
function DIA.Dibujar(p, a, b)
	local X = G.PJ.diario and G.PJ.diario.dias or {}
	p.diaVisto = a == b and a or nil
	if p.dia and p.diaDe and p.diaDe ~= a .. b then p.dia = a == b and X[a] and a or nil end
	p.diaDe = a .. b
	if p.cat or not X[p.dia or ""] then p.dia = nil end
	p.bDia:SetShown(not p.dia and not p.cat and next(X) ~= nil)
	if p.hojaDia then p.hojaDia:SetShown(p.dia ~= nil) end
	if not p.dia then return false end
	p.hojaDia = p.hojaDia or hacer(p)
	local h, T = p.hojaDia, dias()
	h:Show()
	h.antes, h.despues = nil, nil
	for k, d in ipairs(T) do if d == p.dia then h.antes, h.despues = T[k - 1], T[k + 1] end end
	h.menos:Activar(h.antes ~= nil)
	h.mas:Activar(h.despues ~= nil)
	h.t:SetText(Titulo(p.dia))
	local F, cierre, nota = DIA.Filas(p.dia)
	for k, g in ipairs(h.f) do
		local d = F[k]
		g:SetShown(d ~= nil)
		if d then
			Z.dibujar(g.icono, d.icono)
			g.t:SetText(d.t)
			g.d:SetText(d.d)
			g.v:SetText(d.v)
			g.v:SetTextColor(hex(d.h))
			g.link, g.id, g.notas, g.nombre = d.link, d.id, d.notas, d.t
		end
	end
	local y = 50 + math.min(#F, #h.f) * ALTO + 8
	h.cierre:SetText(cierre or "")
	h.cierre:SetPoint("TOPLEFT", D + 4, -y)
	if cierre then y = y + h.cierre:GetStringHeight() + 8 end
	h.nota:SetText(nota or "")
	h.nota:SetPoint("TOPLEFT", D + 4, -y)
	return true
end
