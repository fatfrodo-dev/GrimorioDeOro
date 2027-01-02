-- Los cajones arrebatados: cuánto Favor del mercader da cada uno si se entrega lleno, y si conviene entregarlo o venderlo.
-- Llegaron con el parche 1.60.1. Si resulta que era un evento y se termina, alcanza con poner PRENDIDO en false: no queda nada de esto en el libro
-- y los cajones vuelven a ser un objeto más.
local _, G = ...
local C = {}
G.Cajones = C
C.PRENDIDO = true
local L = G.Libro
local Z = L.piezas
local en, renglon = Z.en, Z.renglon
local H = Z.HOJA
local visible = G.Juego.visible

-- [cajón vacío] = { rango, Favor, los lotes: se llena con UNO solo }. La arma y la comprueba pruebas/0.15.0/cajones_gen.py:
-- los materiales, contra los datos del juego; las cantidades y el Favor, de guías de jugadores que coinciden (los de artesano, sin confirmar).
local CAJONES = {
	[248682] = { 1, 5, { { 2447, 20 }, { 765, 20 }, { 2449, 10 }, { 785, 10 }, { 2450, 10 } } }, -- Apprentice Herbs
	[248683] = { 1, 5, { { 2770, 20 }, { 2771, 20 } } }, -- Apprentice Ore
	[248684] = { 1, 5, { { 2589, 40 }, { 2318, 20 } } }, -- Apprentice Textiles
	[248685] = { 1, 5, { { 10940, 20 }, { 10939, 4 }, { 10978, 6 }, { 11084, 2 } } }, -- Apprentice Curiosities
	[248686] = { 2, 10, { { 3820, 10 }, { 2453, 10 }, { 3355, 10 }, { 3369, 10 }, { 3356, 10 } } }, -- Journeyman Herbs
	[248687] = { 2, 10, { { 2775, 10 }, { 2772, 20 } } }, -- Journeyman Ore
	[248688] = { 2, 10, { { 2592, 20 }, { 4306, 40 }, { 2319, 20 } } }, -- Journeyman Textiles
	[248689] = { 2, 10, { { 11083, 20 }, { 11082, 4 }, { 11138, 6 }, { 11139, 2 } } }, -- Journeyman Curiosities
	[248690] = { 3, 15, { { 3357, 20 }, { 3818, 10 }, { 3821, 10 }, { 3358, 10 } } }, -- Earthly Expert Herbs
	[248691] = { 3, 15, { { 3819, 10 }, { 4625, 10 }, { 8831, 20 }, { 8836, 10 } } }, -- Flowering Expert Herbs
	[248692] = { 3, 15, { { 2776, 10 }, { 3858, 20 } } }, -- Expert Ore
	[248693] = { 3, 15, { { 4338, 40 }, { 4234, 20 } } }, -- Expert Textiles
	[248694] = { 3, 15, { { 11137, 20 }, { 11135, 4 }, { 11177, 6 }, { 11178, 2 } } }, -- Expert Curiosities
	[248695] = { 4, 20, { { 13464, 10 }, { 8838, 20 }, { 8839, 10 }, { 8845, 10 }, { 8846, 10 } } }, -- Earthly Artisan Herbs
	[248696] = { 4, 20, { { 13463, 20 }, { 13465, 20 }, { 13466, 20 }, { 13467, 20 } } }, -- Flowering Artisan Herbs
	[248697] = { 4, 20, { { 7911, 10 }, { 10620, 20 }, { 11099, 20 } } }, -- Artisan Ore
	[248698] = { 4, 20, { { 14047, 40 }, { 4304, 20 }, { 8170, 20 } } }, -- Artisan Textiles
	[248699] = { 4, 20, { { 11176, 20 }, { 11175, 4 }, { 14343, 6 }, { 14344, 2 } } }, -- Artisan Curiosities
	[248702] = { 1, 10, { { 4231, 2 }, { 2996, 20 } } }, -- Apprentice Fabrics
	[248703] = { 1, 10, { { 2840, 20 }, { 3576, 20 }, { 2841, 10 } } }, -- Apprentice Ingots
	[248704] = { 1, 10, { { 4359, 16 }, { 4361, 16 }, { 4363, 4 } } }, -- Apprentice Parts
	[248705] = { 2, 20, { { 2997, 6 }, { 4305, 10 }, { 4233, 2 } } }, -- Journeyman Fabrics
	[248706] = { 2, 20, { { 2842, 10 }, { 3575, 20 } } }, -- Journeyman Ingots
	[248707] = { 2, 20, { { 4371, 8 }, { 4375, 7 }, { 4382, 4 }, { 10558, 45 } } }, -- Journeyman Parts
	[248708] = { 3, 30, { { 4339, 8 }, { 4236, 2 } } }, -- Expert Fabrics
	[248709] = { 3, 30, { { 3860, 20 }, { 3859, 15 }, { 3577, 10 } } }, -- Expert Ingots
	[248710] = { 3, 30, { { 4387, 8 }, { 10559, 5 }, { 10560, 12 }, { 10561, 5 } } }, -- Expert Parts
	[248711] = { 4, 40, { { 14048, 8 }, { 8172, 2 } } }, -- Artisan Fabrics
	[248712] = { 4, 40, { { 11371, 2 }, { 6037, 10 }, { 12359, 20 } } }, -- Artisan Ingots
	[248713] = { 4, 40, { { 15994, 5 }, { 18631, 5 }, { 16000, 2 } } }, -- Artisan Parts
}
-- ya llenos y ligados a vos: no hay nada que decidir. Los de élite y los de calidad azul, sin el Favor: ninguna guía lo dice
local LLENOS = { [248765] = 5, [248766] = 10, [248767] = 15, [248768] = 20, [248769] = 0, [248770] = 10, [248771] = 20, [248772] = 30, [248773] = 40, [248774] = 0, [248775] = 0, [248776] = 0, [248777] = 0, [248778] = 0, [248779] = 0 }
local NIVEL, PAGA = { 10, 10, 20, 35 }, { 250, 500, 750 } -- por rango: desde qué nivel, y cuánto pagan en cobre (el doble por lo fabricado; los de artesano, no se sabe)
local PRIMERO, EXTRA = 98247, 50 -- la misión que se hace una sola vez, con el primer cajón
local QUIEN = {
	A = { "Marcy Baker", "Tres Caminos", "Montañas Crestagrana (9.6, 71)" },
	H = { "Dokimi", "al oeste del Cruce", "Los Baldíos (50, 29.2)" },
}
function C.Es(id) return CAJONES[id] ~= nil end
local function quien() return QUIEN[G.esHorda and "H" or "A"] end

-- el Favor, en palabras: para la ficha de un cajón que no tenés
function C.Texto(id)
	local c, lleno = CAJONES[id], LLENOS[id]
	if not C.PRENDIDO then return end
	if c then return "Entregado lleno, da " .. (c[1] == 4 and "unos " or "") .. c[2] .. " de Favor del mercader." end
	if lleno then return "Entregalo a " .. quien()[1] .. ": da " .. (lleno > 0 and lleno .. " de " or "") .. "Favor del mercader." end
end

-- cuántos tenés encima o en el banco, llenos o vacíos
function C.Cuantos()
	local n = 0
	for _, T in ipairs({ CAJONES, LLENOS }) do for id in pairs(T) do n = n + (G.R and G.R.hay(id) or 0) end end
	return n
end

local VENDE = { ["Subasta"] = true, ["Al vendedor"] = true, ["Fabricar"] = true, ["No vale la pena"] = true } -- lo que queda libre para llenar un cajón
-- lo que sale comprar uno: lo más barato entre la subasta y un vendedor. Nada, si no se sabe
local function precio(R, id)
	local q = R.pr(id)
	local v = q and q.cp or 0
	if v <= 0 then v = G.PrecioDe(id) end
	if v <= 0 then v = (tonumber((G.Base.region[id] or {})[1]) or 0) / 100 end
	local npc = G.Vende(id) and G.CobraNPC(id)
	if npc and (v <= 0 or npc < v) then v = npc end
	return v > 0 and v or nil
end
-- Antes de repartir los materiales: los cajones que conviene entregar dejan de contar como oro para hoy.
-- Conviene si entregarlo deja más que venderlo, o si lo que se pierde es poco valor: la misma medida que usa Hacer oro, el 1% de tu oro.
-- Con "Estoy juntando Favor", se entregan todos los que tu oro permite, empezando por los que dan cada punto más barato.
function C.Reservar(R)
	R.cajones = nil
	if not C.PRENDIDO then return end
	local T, mio = {}, {}
	for _, o in ipairs(R.items) do
		if LLENOS[o.id] and o.act ~= "" then o.act, o.val, o.sort, o.why = "Usar", 0, 0, C.Texto(o.id) end
		if not o.atado and not o.var and VENDE[o.act] and (o.libre or 0) > 0 and not CAJONES[o.id] then
			mio[o.id] = mio[o.id] or { n = 0, L = {} }
			mio[o.id].n = mio[o.id].n + o.libre
			table.insert(mio[o.id].L, o)
		end
	end
	local junta, queda = G.PJ.favor, R.P.dinero
	local poco = junta and math.huge or math.max(5, 0.01 * queda)
	-- cada lote: lo tuyo vale lo que te darían por él; lo que falta, lo que sale comprarlo. Primero, el más barato
	local function lotes(d)
		local Q = {}
		for _, l in ipairs(d[3]) do
			local id, n = l[1], l[2]
			local uso = math.min(n, mio[id] and mio[id].n or 0)
			local q, x = precio(R, id), { id = id, n = n, uso = uso, falta = n - uso }
			local suelto = uso > 0 and mio[id].L[1].val / math.max(1, mio[id].L[1].libre) or 0
			if x.falta == 0 or q then x.compra = x.falta * (q or 0) x.cuesta = uso * suelto + x.compra end
			Q[#Q + 1] = x
		end
		return G.Motor.ordenar(Q, function(a, b)
			if (a.cuesta == nil) ~= (b.cuesta == nil) then return b.cuesta == nil end
			if a.cuesta ~= b.cuesta then return a.cuesta < b.cuesta end
			return a.id < b.id
		end)
	end
	-- lo que cuesta entregar uno en vez de venderlo; nada, si falta algún precio
	local function costoDe(e, l) return l.cuesta and e.venta + l.cuesta - (e.paga or 0) end
	for _, o in ipairs(R.items) do
		local d = CAJONES[o.id]
		if d and o.primero and (o.libre or 0) > 0 and not G.PJ.nunca[o.id] then
			local rango, favor, fabricado = d[1], d[2], o.id >= 248702
			local e = { o = o, id = o.id, n = o.libre, favor = favor, rango = rango, nivel = NIVEL[rango], paga = PAGA[rango] and PAGA[rango] * (fabricado and 2 or 1) / 100, entrega = 0 }
			e.venta = VENDE[o.act] and o.val / o.libre or 0
			e.lotes = lotes(d)
			e.lote = e.lotes[1]
			e.costo = costoDe(e, e.lote)
			T[#T + 1] = e
		end
	end
	local function porPunto(a, b)
		if (a.costo == nil) ~= (b.costo == nil) then return b.costo == nil end
		local x, y = (a.costo or 0) / a.favor, (b.costo or 0) / b.favor
		if x ~= y then return x < y end
		return a.id < b.id
	end
	if junta then G.Motor.ordenar(T, porPunto) end
	for _, e in ipairs(T) do
		local o, d, favor = e.o, CAJONES[e.id], e.favor
		for k = 1, e.n do
			local Q = lotes(d)
			local l = Q[1]
			local costo = costoDe(e, l)
			if k == 1 then e.lotes, e.lote, e.costo = Q, l, costo end
			if not costo or costo > poco or R.P.nivel < e.nivel or l.compra > queda then break end
			e.entrega = k
			if junta then queda = queda - l.compra end
			-- lo que va adentro ya no se vende por separado
			local x = l.uso
			if x > 0 then
				mio[l.id].n = mio[l.id].n - x
				R.libre[l.id] = math.max(0, (R.libre[l.id] or 0) - x)
			end
			for _, m in ipairs(x > 0 and mio[l.id].L or {}) do
				local y = math.min(x, m.libre)
				if y > 0 then
					local va = m.val * y / m.libre
					m.val, m.sort, m.libre, x, m.cajon = m.val - va, m.sort - va, m.libre - y, x - y, (m.cajon or 0) + y
				end
			end
		end
		-- el consejo de ese cajón, el mismo en todo el libro
		if e.entrega > 0 then
			local van = e.entrega
			e.motivo = e.costo <= 0 and "Deja más que venderlo." or junta and "Cada punto de Favor te cuesta " .. G.Plata(e.costo / favor) .. "." or "Casi no cuesta: unos " .. G.Plata(e.costo) .. "."
			local dice = "Llenalo y entregalo a " .. quien()[1] .. ": da " .. favor .. " de Favor del mercader."
			if van == e.n then o.act, o.val, o.sort, o.libre, o.why = "Usar", 0, 0, 0, dice
			elseif junta then o.act, o.val, o.sort, o.libre, o.why = "Usar", 0, 0, 0, "Tu oro alcanza para " .. van .. ". " .. dice
			else
				local resto = e.n - van
				o.val, o.sort, o.libre, o.cajon = o.val * resto / e.n, o.sort * resto / e.n, resto, van
				o.why = "Entregá " .. van .. " y vendé el resto. " .. dice
			end
		else
			e.motivo = R.P.nivel < e.nivel and "Se entrega desde el nivel " .. e.nivel .. "." or not e.costo and "No tengo el precio para llenarlo." or junta and "Te falta oro para llenarlo." or "Entregarlo te costaría " .. G.Plata(e.costo) .. "."
			if junta then o.act, o.val, o.sort, o.libre, o.why = "Usar", 0, 0, 0, "Guardalo. " .. e.motivo .. " " .. C.Texto(o.id) else o.why = o.why .. " " .. C.Texto(o.id) end
		end
		e.vende = VENDE[o.act] and o.act ~= "No vale la pena" and o.libre > 0 -- si nadie lo compra, no se dice que lo vendas
	end
	for _, o in ipairs(R.items) do if o.cajon and not CAJONES[o.id] then
		local n = "Guardá " .. o.cajon .. " para llenar un cajón arrebatado. "
		if o.libre <= 0 then o.act, o.val, o.sort, o.why = "Guardar", 0, 0, n else o.why = n .. o.why end
	end end
	G.Motor.ordenar(T, function(a, b)
		if (a.entrega > 0) ~= (b.entrega > 0) then return a.entrega > 0 end
		if junta then return porPunto(a, b) end
		if a.favor ~= b.favor then return a.favor > b.favor end
		return a.id < b.id
	end)
	if junta then for k, e in ipairs(T) do e.puesto = e.entrega > 0 and k or nil end end
	R.cajones = T
end

-- ---- su tarjeta y su hoja en Hacer oro
local function cartel(e)
	if e.puesto and e.entrega < e.n then return "Entregá " .. e.entrega .. " de " .. e.n, "2F8A36" end
	if e.puesto then return e.puesto > 1 and "Después" or e.n == 1 and "Este primero" or "Estos primero", e.puesto > 1 and "2A6CB8" or "2F8A36" end
	if e.entrega == e.n then return e.n == 1 and "Entregalo" or "Entregalos", "2F8A36" end
	if e.entrega > 0 then return "Entregá " .. e.entrega .. ", vendé " .. e.n - e.entrega, "2F8A36" end
	if e.vende then return e.n == 1 and "Vendelo" or "Vendelos", "2A6CB8" end
	return "Guardalo", "6A6A6A"
end
local function hacer(p, k, x, y, w, alto)
	local f = renglon(p, k, x, y, w, alto)
	f.icono = Z.icono(f, 32, 5, 8)
	f.haz = en(f, 46, 5, 14, Z.VINO, "LEFT", 90)
	f.n = en(f, 90, 6, 13, Z.TINTA, "LEFT", w - 150)
	f.a = en(f, w - 136, 25, 11, Z.SUAVE, "RIGHT", 130)
	f.ancho = w
	f.d = en(f, 46, 25, 11, Z.SUAVE, "LEFT", w - 168)
	f.v = en(f, w - 100, 3, 14, Z.VERDE, "RIGHT", 94)
	f.c = Z.etiqueta(f, w - 114, 24, 108, 15, 11, nil, "RIGHT")
	f.c:EnableMouse(false)
	f:SetScript("OnClick", function(self) L.VerObjeto(self.id) end)
	f:Explicar(function(self) C.PorQue(self.e) end)
	return f
end
local function poner(f, e)
	f.e, f.id, f.link = e, e.id, e.o.link
	f.icono:SetTexture(e.o.icono)
	local parte = e.entrega > 0 and e.entrega < e.n
	local nombre = G.Con(e.o.nombre, e.id):gsub("^Cajón arrebatado: ", "Cajón: ")
	L.VerboOro(f, e.entrega > 0 and "Entregá" or e.vende and "Vendé" or "Guardá", parte and e.entrega or e.n, nombre, 46, 5, f.ancho - 104)
	Z.calidad(f.n, e.id, e.o.calidad)
	f.v:SetText("+" .. e.favor .. (e.n > 1 and " cada uno" or " Favor"))
	f.d:SetText(e.motivo)
	-- el verbo ya dice qué hacer: la etiqueta va solo cuando agrega el orden o que se reparten
	f.c:SetShown(e.puesto ~= nil or parte)
	f.c:Poner(cartel(e))
	local llena = not (e.puesto or parte) and e.lote and (e.lote.cuesta or 0) > 0
	f.a:SetText(llena and "Llenarlo |cff8F1A0A" .. G.Plata(e.lote.cuesta) .. "|r" or "")
	f.notas = { "Cada uno, lleno, da " .. e.favor .. " de Favor del mercader" .. (e.paga and " y " .. G.Plata(e.paga) or "") .. "." }
end
local ABAJO = 84
L.PartesDeOro.cajones = {
	icono = "INV_Crate_01", t = "Cajones arrebatados", d = "Llenos, se cambian por Favor del mercader", color = "7A4A1C", alto = 49, altoHoja = 78,
	ayuda = "El Favor del mercader compra recetas y otras cosas. Un cajón se llena con uno solo de los materiales que pide, y se entrega. Te digo entregarlo cuando deja más que venderlo o cuando lo que perdés es muy poco: menos del 1% de tu oro. Si estás juntando Favor, marcá la casilla de abajo en su hoja: te digo cuáles entregar primero para gastar menos.",
	hay = function(R) return R.cajones ~= nil and #R.cajones > 0 end,
	lista = function(R) return R.cajones or {} end,
	vacio = function() return "No tenés ninguno." end,
	mas = function(n) return n == 1 and "Y otro cajón" or "Y otros " .. n .. " cajones" end,
	valor = function(R)
		local n = 0
		for _, e in ipairs(R.cajones or {}) do n = n + e.n * e.favor end
		return n > 0 and n .. " Favor" or ""
	end,
	hacer = function(p, k, x, y, w) return hacer(p, k, x, y, w, 49) end,
	poner = poner,
	-- en su hoja, además, con qué se llena
	hacerHoja = function(p, k, x, y, w)
		local f = hacer(p, k, x, y, w, 78)
		f.con = en(f, 46, 51, 11, Z.VINO, "LEFT", 92)
		f.lleva = Z.materiales(f, 142, 48, 5, 60)
		return f
	end,
	ponerHoja = function(f, e, R)
		poner(f, e)
		f.con:SetText(#e.lotes == 1 and "Se llena con:" or "Con uno de estos:")
		local m = {}
		for _, l in ipairs(e.lotes) do m[#m + 1] = { { id = l.id }, l.n } end
		f.lleva(m, R.hay)
	end,
	abajo = ABAJO,
	hacerAbajo = function(h, y)
		h.junta = Z.casilla(h, 4, y, "Estoy juntando Favor", function() return G.PJ.favor end, function(v)
			G.PJ.favor = v or nil
			G.Ya()
		end, 220, "Te digo cuál entregar primero para gastar menos por cada punto de Favor, y dejo de mandarte a venderlos.")
		local q = Z.marco(h, 0, y + 32, H, 46, "FFF3D0", 0.45)
		h.quien = en(q, 10, 6, 13, Z.TINTA, "LEFT", H - 110)
		h.nota = en(q, 10, 25, 11, Z.SUAVE, "LEFT", H - 110)
		h.mapa = Z.botonIr(q, H - 88, 13)
	end,
	verAbajo = function(h)
		h.junta:refrescar()
		local q = quien()
		h.quien:SetText("Se entregan a " .. q[1])
		local hecho = visible(C_QuestLog.IsQuestFlaggedCompleted(PRIMERO))
		h.nota:SetText(q[2]:gsub("^%l", string.upper) .. (hecho and "." or ". El primero da " .. EXTRA .. " de Favor más."))
		h.mapa:Llevar(G.Marcas.Que(G.Lugar(q[1] .. ", " .. q[3]), "cajon:1", "entregar", "Cajones arrebatados", nil, C.Cuantos()), nil, "Interface\\Icons\\INV_Crate_01")
	end,
}
table.insert(L.OrdenDeOro, "cajones")

-- "¿Por qué este consejo?": la cuenta entera
function C.PorQue(e)
	local I, l = {}, e.lote
	local function mas(icono, t, d, val, id) I[#I + 1] = { icono = icono, t = t, d = d, largo = d, val = val, id = id } end
	mas("INV_Crate_01", "Entregarlo", "Lo que da cada uno, lleno." .. (e.rango == 4 and " Dato de jugadores, sin confirmar." or ""), "+" .. e.favor .. " Favor")
	mas("INV_Misc_Coin_01", "Venderlo", "Lo que te deja cada uno sin entregarlo.", e.venta > 0 and G.Plata(e.venta) or "no sé")
	local nombre = C_Item.GetItemInfo(l.id) or (G.Base.obj[l.id] or {}).n or "el material"
	mas(C_Item.GetItemIconByID(l.id), "Llenarlo con " .. l.n .. " × " .. nombre, l.falta <= 0 and "Ya los tenés: cuento lo que te darían por ellos." or l.uso > 0 and "Tenés " .. l.uso .. ": falta comprar " .. l.falta .. "." or "Es lo más barato de la lista.", l.cuesta and G.Plata(l.cuesta) or "no sé", l.id)
	mas("INV_Misc_Coin_03", "Te pagan", e.paga and "Además del Favor." or "Además del Favor. No sé cuánto pagan por los de artesano.", e.paga and G.Plata(e.paga) or "no sé")
	if e.costo then mas("INV_Misc_Coin_02", e.costo > 0 and "Entregarlo te cuesta" or "Entregarlo te deja", "Venderlo, más llenarlo, menos lo que te pagan.", G.Plata(math.abs(e.costo))) end
	if e.puesto and e.costo > 0 then mas("INV_Misc_Coin_01", "Cada punto de Favor", "Los ordeno por esto: primero, el más barato.", G.Plata(e.costo / e.favor)) end
	G.Extras.Hoja({ t = "¿Por qué este consejo?", d = G.Con(e.o.nombre, e.id) .. ": " .. cartel(e), filas = I })
end
