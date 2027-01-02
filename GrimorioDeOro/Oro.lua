-- Página "Hacer oro". A la izquierda, lo que tenés para vender. A la derecha, una tarjeta por cada otra forma de ganar, con lo mejor de cada una;
-- "Ver todo" pasa la hoja y la muestra entera ("Oro abierto"), con la misma hoja de vender a la izquierda.
local _, G = ...
local L = G.Libro
local Z = L.piezas
local en, renglon = Z.en, Z.renglon
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
local HOY, ABIERTO = "Hacer oro", "Oro abierto"

local ETIQUETA = {
	["Al vendedor"] = { "2A6CB8", "Lo compra cualquier vendedor, siempre." }, ["Fabricar"] = { "C06A10", "Vale más fabricado que en materiales." }, ["Sale rápido"] = { "2F8A36", "Se vende con frecuencia." }, ["De a poco"] = { "2A6CB8", "Se vende, pero tarda: publicá de a pocas." },
	["Probá con 1"] = { "C06A10", "Se vende poco o no tengo datos: probá con una. No la incluyo en el total de hoy." }, ["Te falta oro"] = { "6A6A6A", "Hoy no tenés oro suficiente para fabricar ni una." }, ["Ya no entra"] = { "6A6A6A", "Lo anterior ya usa el oro que decidiste invertir." },
}

L.ETIQUETA_ORO = ETIQUETA

-- cuando una parte no tiene nada: lo dice en el medio, con el adorno debajo
local function vacio(p, x, y, t)
	local a, b = en(p, x, y, 14, Z.SUAVE, "CENTER", H, 2), Z.adorno(p, x + H / 2, y + 40)
	a:SetText(t)
	-- solo: sin el adorno, cuando abajo sigue otra parte
	return function(si, otro, solo)
		a:SetText(otro or t)
		a:SetShown(si)
		b:SetShown(si and not solo)
	end
end
-- los totales cuentan hasta el número nuevo, como en el Diario; al abrir la hoja, desde cero. Al ir y venir entre las dos hojas no se repite.
local cuenta = {}
local function contar(p, k, t, valor, antes_)
	local function escribir(x) t:SetText((antes_ or "") .. G.Plata(x)) end
	local n, estrena = math.floor((valor or 0) * 100 + 0.5), L.estrena and not p.abierto
	local antes = cuenta[k]
	cuenta[k] = n
	if not estrena and n == antes then return G.Animar.Moviendo("hoy" .. k .. tostring(p.abierto)) or escribir(n / 100) end
	G.Animar.Contar("hoy" .. k .. tostring(p.abierto), estrena and 0 or antes, n, function(x) escribir(x / 100) end, L.espera or 0)
end

-- ---- la hoja de vender: la misma en las dos páginas, con la barra en el mismo lugar
local FILAS, ALTO, CHICAS = 11, 37, 15
local POCO, PISO, SIEMPRE = 0.01, 5, 3 -- poco valor: menos del 1% de tu oro, y siempre lo de menos de 5 de plata. Las tres primeras se ven igual
local recibo -- de qué objeto se están viendo tus recibos, en la hoja derecha
local desde, sueltas = 1, false -- por dónde va la barra; si las de poco valor están a la vista
local function hacerVender(p)
	Z.titulo(p, M, "Hacer oro")
	p.t1 = Z.tarjeta(p, M, 50, "INV_Misc_Coin_01", "Vendé lo que ya tenés", "Lo tuyo, primero lo que más se vende", "2F8A36")
	p.t1:EnableMouse(true)
	Z.ayuda(p.t1, "Vendé lo que ya tenés", "Lo que te sobra, ya descontado lo que te guardo para profesiones, misiones y las recetas que te digo de fabricar.")
	p.vender = {}
	for k = 1, FILAS + 1 do -- el último entra solo mientras la lista corre
		local f = renglon(p, k, M, 88 + (k - 1) * ALTO, H, ALTO)
		f.icono = Z.icono(f, 28, 5, 4.5)
		f.n = en(f, 42, 2, 13, Z.TINTA, "LEFT", 288)
		f.donde = Z.donde(f, 42, 19, 1) -- cuántos en las bolsas y cuántos en el banco
		f.d = en(f, 42, 20, 11, Z.SUAVE, "LEFT", 200)
		f.haz = en(f, 42, 2, 14, Z.VINO, "LEFT", 90)
		f.v = en(f, H - 156, 2, 14, Z.VERDE, "RIGHT", 150)
		f.co = en(f, H - 200, 5, 11, Z.SUAVE, "RIGHT", 60)
		f.co:SetText("Cobrás")
		f.c = Z.etiqueta(f, H - 114, 19, 108, 15, 11, nil, "RIGHT")
		f.c:EnableMouse(false)
		f.piso = Z.candado(f, H - 120, 19)
		-- el precio que corregí con tus ventas: con el viejo tachado debajo
		f.vm = en(f, H - 134, 1, 15, Z.VERDE, "RIGHT", 128)
		f.vv = en(f, H - 114, 20, 13, "6A4A20", "RIGHT", 108)
		f.tacha = Z.tachar(f, f.vv)
		f.dm = en(f, 42, 20, 11, Z.SUAVE, "LEFT", 200)
		-- el signo de abrir y cerrar del registro de misiones, para las de poco valor
		f.mas = Z.poner(Z.imagen(f, nil, "ARTWORK"), 41, 3, 15, 15)
		-- lo que hay adentro de ese renglón, en chiquito
		f.chicas = {}
		for n = 1, CHICAS do f.chicas[n] = Z.icono(f, 13, 60 + (n - 1) * 18, 20) end
		f:SetScript("OnClick", function(self)
			if not self.grupo then
				-- con ventas tuyas, primero los recibos a la derecha; otro clic, el objeto
				if not self.recibos or recibo == self.id then return L.VerObjeto(self.id) end
				Z.sonar("hoja")
				recibo = self.id
				return L.Refrescar()
			end
			sueltas = not sueltas
			-- al abrirlas, que se vean: el renglón sube hasta dejar lugar debajo
			if sueltas then p.bajaV.n = math.max(p.bajaV.n, self.grupo - 2) end
			desde = p.bajaV.n
			L.Refrescar()
		end)
		f:Explicar(function(self) G.Porque.Objeto(self.id, self.link) end)
		f.explica = f.porque
		p.vender[k] = f
	end
	p.bajaV = Z.bajar(p, M + H + 4, 88, FILAS * ALTO, function()
		desde = p.bajaV.n
		L.Refrescar()
	end)
	p.bajaV.Fluida(ALTO, p.vender)
	p.sinVender = vacio(p, M, 200, "Hoy no tenés nada que convenga vender.")
	p.pie = en(p, M, 499, 11, Z.SUAVE, "LEFT", H)
	p.recibos = G.Balanza.Recibos(p, function()
		recibo = nil
		L.Refrescar()
	end)
	p.AlIrse = function() recibo = nil end
	p:HookScript("OnHide", p.AlIrse)
end
-- "De a 20. Guardá 80 para una misión.": cuántas publicar ya lo dice el número al lado del nombre
local function cuanto(o)
	local n, para = (o.plan or 0) + (o.guarda or 0), {}
	if (o.plan or 0) > 0 then para[1] = o.mot and o.mot.p or "tus profesiones" end
	if (o.guarda or 0) > 0 then para[#para + 1] = "una misión" end
	for _, f in ipairs(o.fabrica or {}) do
		n = n + f.n
		para[#para + 1] = G.ParaHacer(f.r)
	end
	if o.cajon then
		n = n + o.cajon
		para[#para + 1] = "un cajón"
	end
	local vez = G.Ventas.PorVez(o)
	local pone = vez < o.libre and (vez == 1 and "Publicá de a uno" or "Publicá de a " .. vez) or nil
	if n == 0 then return pone and pone .. "." or "" end
	local guarda = pone and pone .. ", guardá " .. n or "Guardá " .. n
	return #para == 1 and guarda .. " para " .. para[1] .. "." or nil, guarda .. "."
end
-- "Vendé 84 Barra de bronce": qué hacer y cuántas, en vino; después, el nombre
local function verbo(f, que, n, nombre, x, y, hasta)
	f.haz:SetText(que .. " " .. n)
	local dx = x + math.ceil(f.haz:GetUnboundedStringWidth()) + 6
	Z.poner(f.n, dx, y + 1, hasta - dx, 17)
	f.n.ancho = hasta - dx
	Z.nombre(f.n, nombre, 13)
end
L.VerboOro = verbo
-- "Cobrás" en chico, pegado al monto; devuelve dónde empieza, para que el nombre use todo lo que queda
local function cobras(f, v)
	f.v:SetText(G.Plata(v))
	local x = H - 6 - math.ceil(f.v:GetUnboundedStringWidth()) - 4
	f.co:SetPoint("TOPLEFT", x - 60, -5)
	return x - math.ceil(f.co:GetUnboundedStringWidth()) - 6
end
local function ponerVenta(f, o, R)
	f.id, f.link = o.id, o.link
	f.icono:SetTexture(o.icono)
	f.co:SetText("Cobrás")
	local h, w, mias = o.hac or o.crf, o.why, o.pq and o.pq.mias
	local cartel = o.act == "Subasta" and G.Ventas.CARTEL[o.sale] or o.act == "Fabricar" and "Fabricar" or "Al vendedor"
	f.c:Poner(cartel, ETIQUETA[cartel][1])
	local bolsas, banco = 0, 0
	for _, x in ipairs(R.items) do if x.id == o.id and x.var == o.var then bolsas, banco = bolsas + x.bolsas, banco + x.banco end end
	local ocupa = f.donde.Poner(bolsas, banco)
	verbo(f, o.act == "Fabricar" and "Usá" or "Vendé", o.libre, G.Con(o.nombre, o.id), 42, 2, cobras(f, o.val))
	if select(2, f.n:GetFont()) < 11 then -- un nombre muy largo: antes que achicarlo, se va la palabra "Cobrás"
		f.co:SetText("")
		verbo(f, o.act == "Fabricar" and "Usá" or "Vendé", o.libre, G.Con(o.nombre, o.id), 42, 2, cobras(f, o.val))
	end
	Z.calidad(f.n, o.id, o.calidad)
	local placa = f.piso:Poner(o.act == "Subasta" and o.piso and o or nil)
	Z.poner(f.d, 42 + ocupa, 21, 1, 14)
	f.d.ancho = H - 120 - 42 - ocupa - placa - 6
	f.d:SetWidth(f.d.ancho)
	f.notas = { banco == 0 and "Está en tus bolsas." or bolsas == 0 and "Está en el banco." or bolsas .. " en tus bolsas y " .. banco .. " en el banco.", cartel .. ": " .. ETIQUETA[cartel][2], w }
	local deja = w:match("ganás .- más")
	if o.act == "Fabricar" and h and deja then Z.mejor(f.d, "Hacé " .. h.es .. ": " .. deja .. ".", h.es .. ": " .. deja .. ".", "Fabricá: " .. deja .. " que vendiéndolo.", deja:gsub("^g", "G") .. ".")
	elseif o.act == "Fabricar" then Z.mejor(f.d, (w:match("^(.-):") or "Vale más fabricado") .. ".", "Vale más fabricado.")
	elseif o.act == "Subasta" then
		local vez, largo, corto = G.Ventas.PorVez(o), nil, nil
		if o.solo then largo, corto = "Hoy no hay ninguno a la venta.", "Hoy no hay ninguno."
		elseif o.sale == 3 then
			largo, corto = cuanto(o)
			if not largo then largo, corto = corto, nil end
		elseif o.sale == 2 then largo = vez >= o.libre and "Puede tardar." or vez == 1 and "Publicá de a uno." or "Publicá de a " .. vez .. "."
		else largo = (o.rot or 0) == 0 and (o.sr or 0) == 0 and "No tengo datos de venta." or "Casi no se vende." end
		if mias and mias.n > 0 then Z.mejor(f.d, "Ya vendiste " .. mias.u .. (mias.horas and ", en " .. G.Ventas.Tiempo(mias.horas) or "") .. ".", largo, corto) else Z.mejor(f.d, largo, corto) end
	else Z.mejor(f.d, w, w:match("^.-[^%d]%.%f[%s]"), w:match("ligado a tu personaje") and "Ligado a vos: solo a un vendedor." or nil, "Mejor a un vendedor.") end
	-- lo que aprendí de tus ventas
	local e = G.Balanza.De(o)
	f.recibos = e ~= nil
	f:marcar(e ~= nil and recibo == o.id)
	local corrige = e and e.antes and o.masAntes
	for _, x in ipairs({ f.vm, f.vv }) do x:SetShown(corrige and true or false) end
	f.v:SetShown(not corrige)
	f.co:SetShown(not corrige)
	f.c:SetShown(not corrige)
	if corrige then
		f.vm:SetText(G.Plata(o.val))
		f.vv:SetText(G.Plata(o.val * o.masAntes))
	end
	f.tacha:Ver(corrige and true or false)
	f.dm:SetShown(e ~= nil)
	f.d:SetShown(e == nil)
	if e then
		Z.poner(f.dm, 42 + ocupa, 20, f.d.ancho, 15)
		f.dm.ancho = f.d.ancho
		local te = e.media and (o.libre > 1 and "Vos los vendés a " or "Vos lo vendés a ") .. G.Plata(e.media)
		if e.falta > 0 then Z.mejor(f.dm, e.falta == 1 and "Me falta 1 venta tuya" or "Me faltan " .. e.falta .. " ventas tuyas", "Aprendiendo")
		else Z.mejor(f.dm, te .. (o.libre > 1 and " cada uno" or ""), te, "A " .. G.Plata(e.media)) end
		f.notas[#f.notas + 1] = "Clic: tus recibos, y por qué " .. (corrige and "corregí el precio." or "este precio.")
	end
end
local function ponerGrupo(f, g, lugar)
	f.id, f.link, f.nombre = nil, nil, "Cosas de poco valor"
	f.grupo = lugar
	f.notas = { "Cada una te deja menos de " .. G.Plata(g.tope) .. ", el 1% de tu oro o menos.", sueltas and "Clic para guardarlas." or "Clic para verlas." }
	if g.tope <= PISO then f.notas[1] = "Cada una te deja menos de " .. G.Plata(g.tope) .. "." end
	f.icono:SetTexture("Interface\\Icons\\INV_Misc_Bag_10")
	f.mas:SetTexture("Interface\\Buttons\\UI-" .. (sueltas and "Minus" or "Plus") .. "Button-Up")
	f.haz:SetText("")
	Z.poner(f.n, 60, 2, 250, 17)
	f.n.ancho = 250
	Z.nombre(f.n, "Otras " .. g.n .. " cosas de poco valor", 13)
	f.n:SetTextColor(Z.hex(Z.TINTA))
	f.d:SetText("")
	for n, i in ipairs(f.chicas) do if g.L[n] then i:SetTexture(g.L[n].icono) end end
	f.co:SetText("Cobrás")
	cobras(f, g.val > 0 and g.val or g.lentas)
	f.co:Show()
end
-- las que valen poco van juntas en un solo renglón, al final, que se abre ahí mismo
local function paraVender(R)
	local v, F = {}, {}
	for _, o in ipairs(R.items) do if o.val > 0 and o.act ~= "Aprender" then v[#v + 1] = o end end
	-- primero lo que sale seguido o tiene comprador seguro; lo que casi no se vende, al final
	G.Motor.ordenar(v, function(a, b)
		if (a.sale == 1) ~= (b.sale == 1) then return b.sale == 1 end
		return a.val > b.val
	end)
	if #v <= FILAS then return v end -- si entran todas en la hoja, no hay nada que juntar
	local g = { n = 0, val = 0, lentas = 0, tope = math.max(PISO, POCO * R.P.dinero), L = {} }
	for k, o in ipairs(v) do
		if k > SIEMPRE and o.val < g.tope then
			g.n, g.L[g.n + 1] = g.n + 1, o
			-- lo que casi no se vende tampoco acá entra en el total: así la columna suma lo que dice arriba
			if o.sale == 1 then g.lentas = g.lentas + o.val else g.val = g.val + o.val end
		else F[#F + 1] = o end
	end
	if g.n < 2 then return v end
	g.tope = math.floor(g.tope)
	F[#F + 1] = g
	if sueltas then for _, o in ipairs(g.L) do F[#F + 1] = o end end
	return F
end
local function verVender(p, R)
	contar(p, 1, p.t1.v, R.total, "Cobrás ")
	local v = paraVender(R)
	p.bajaV.n = desde
	local van = p.bajaV.ajustar(#v, FILAS)
	desde = p.bajaV.n
	for k, f in ipairs(p.vender) do
		local o = p.bajaV.Cabe(k) and v[van + k] or nil
		f:SetShown(o ~= nil)
		if o then
			local grupo = o.L ~= nil
			f.grupo, f.nombre = nil, nil
			f.porque = not grupo and f.explica or nil
			f.mas:SetShown(grupo)
			f.donde.Mostrar(not grupo)
			f.c:SetShown(not grupo)
			for n, i in ipairs(f.chicas) do i:SetShown(grupo and o.L[n] ~= nil) end
			if grupo then
				for _, x in ipairs({ f.vm, f.vv, f.dm, f.tacha }) do x:Hide() end
				f.v:Show()
				f.d:Show()
				f.recibos = nil
				f:marcar(false)
				f.piso:Poner()
				ponerGrupo(f, o, van + k)
			else ponerVenta(f, o, R) end
		end
	end
	-- los recibos tapan lo demás de la hoja derecha mientras se miran
	local o = recibo and G.Balanza.De(R.porId[recibo]) and R.porId[recibo]
	if not o then recibo = nil end
	p.recibos:Mostrar(o)
	if p.tD then p.tD:SetShown(not o) end -- los recibos traen su título; las rayas caen en el mismo lugar
	p.sinVender(#v == 0)
	p.pie:SetText((R.lentas or 0) > 0 and "Lo que casi no se vende, unos " .. G.Plata(R.aparte) .. ", queda fuera del total." or "")
end

-- ---- las otras formas de ganar. Cada una dice qué hay hoy, cómo es un renglón y cómo se llena; de eso salen su tarjeta y su hoja.
local PARTES = {}
PARTES.fabricar = {
	icono = "Trade_BlackSmithing", t = "Fabricá para vender", d = "Comprás materiales, fabricás y vendés", color = "C06A10", alto = 49,
	ayuda = "Lo que te queda después de pagar los materiales que faltan. Si una receta usa algo tuyo, no lo cuento también en lo que te digo de vender. Solo van las que dejan un 10% o más, y nunca más de las que se venden.",
	lista = function(R)
		local S = {}
		for _, e in ipairs(R.fabricar) do if e.n > 0 then S[#S + 1] = e end end
		return S
	end,
	vacio = function(R)
		if #R.fabricar > 0 then return "Hoy no te alcanza para fabricar ninguna." end
		if next(R.P.prof) == nil then return "Todavía no tenés profesiones." end
		return "Hoy no conviene: los materiales rinden más como están."
	end,
	mas = function(n) return n == 1 and "Y otra receta" or "Y " .. n .. " recetas más" end,
	suma = function(R)
		if not R.fijo then return R.gana, "Te queda +" end
		local s = 0
		for _, e in ipairs(R.fabricar) do s = s + e.cobra end
		return s, "Cobrás "
	end,
	detalle = function(R) return R.fijo and (L.Boleta.Lista_(R) and "Listo para fabricar" or "Ya elegiste: falta comprar lo que sigue") or nil end,
	boletas = true, -- sus renglones y su pie son los de Boleta.lua
}
-- La hoja de Fabricar: arriba, cuánto gastar y lo seguro, resumido; abajo, las recetas que se pagan solas, con la meta en grande.
local FILAS_SEGURAS, ALTO_META = 3, 134
PARTES.fabricar.armar = function(h, y)
	-- la única regla que cambia el plan de hoy; las demás están en Opciones
	local m = Z.marco(h, 0, y, H, 48, "FFF3D0", 0.55)
	h.oro = Z.monto(m, 10, 6, "¿Cuánto querés gastar?", "En materiales, como máximo. Para empezar, 1 o 2 de oro. Hacé clic en un campo y escribí la cantidad: oro, plata y cobre. Las demás reglas están en Opciones.", H - 20, function() return G.AJUSTES.oro end, function(v) G.Ajustar("oro", v) end)
	h.suma = en(m, 10, 30, 11, Z.VERDE, "LEFT", H - 20)
	y = y + 52
	h.y = y
	local todo = h
	h.lista = L.Boleta.Lista(h, 0, H, 8, function() todo.colocar() end)
	h.pie = L.Boleta.Pie(h, 0, H)
	h.pie.entera = true -- el oro ya se elige arriba
	h.baja = Z.bajar(h, H + 4, y, FILAS_SEGURAS * L.Boleta.ALTO, function() L.Refrescar() end)
	h.baja.Fluida(L.Boleta.ALTO, h.lista.f)
	h.nada = vacio(h, 0, y + 24, "")
	h = CreateFrame("Frame", nil, todo) -- lo de abajo va junto: baja y se apaga mientras hay una boleta abierta
	h:SetSize(H, 1)
	todo.metas = h
	function todo.colocar()
		local y1, pl = todo.y + todo.lista.Acomodar(todo.y), todo.lista.Cuanto()
		if todo.pie:IsShown() then todo.pie:SetPoint("TOPLEFT", 0, -y1) end
		h:SetPoint("TOPLEFT", 0, -(y1 - todo.base))
		h:SetAlpha(1 - pl)
		h:SetShown(pl < 1)
	end
	-- las que se pagan solas
	h.m = Z.tarjeta(h, 0, 0, "INV_Scroll_03", "Recetas que se pagan solas", "El diseño cuesta, y vendiendo unas pocas lo recuperás", "2F6A78")
	h.m:EnableMouse(true)
	Z.ayuda(h.m, "Recetas que se pagan solas", "Recetas de botín o de vendedor que no sabés y que hoy dejarían oro. Te digo cuántas ventas pagan el diseño. Te la propongo como meta cuando el diseño cuesta menos de un tercio de tu oro.")
	local f = renglon(h, 1, 0, 0, H, ALTO_META)
	f.fondo:Hide()
	f.linea:Hide()
	local caja = Z.marco(f, 0, 0, H, ALTO_META, "FFEFB4", 0.55, "8A5A10")
	caja:EnableMouse(false)
	f.icono = Z.icono(caja, 42, 11, 11)
	f.n = en(caja, 64, 11, 17, Z.TINTA, "LEFT", 256)
	f.d = en(caja, 64, 35, 12, Z.SUAVE, "LEFT", 270)
	f.v = en(caja, H - 126, 11, 17, Z.VERDE, "RIGHT", 116)
	f.p = en(caja, H - 126, 35, 12, Z.SUAVE, "RIGHT", 116)
	f.barra = Z.avance(caja, 11, 64, H - 22, 13)
	f.barra.barra:SetVertexColor(0.3, 0.72, 0.26)
	f.a = en(caja, 11, 81, 12, Z.VERDE, "LEFT", 200)
	f.b = en(caja, 211, 81, 12, Z.SUAVE, "RIGHT", H - 222)
	f.q = en(caja, 11, 108, 12, Z.TINTA, "LEFT", 316)
	f.boton = Z.boton(caja, H - 111, 103, 100, 24, "Mi meta", nil, function() G.Metas.Elegir(f.e) end, 12)
	Z.ayuda(f.boton, "Mi meta", "La deja fija acá y cuenta tus ventas hasta que el diseño quede pagado. Un clic más la suelta.")
	f:SetScript("OnClick", function(self) L.VerReceta(self.r) end)
	h.meta, h.s = f, {}
	for k = 1, 4 do
		local g = renglon(h, k, 0, 0, H, 44)
		g.icono = Z.icono(g, 30, 7, 6)
		g.n = en(g, 48, 4, 14, Z.TINTA, "LEFT", 266)
		g.d = en(g, 48, 24, 11, Z.SUAVE, "LEFT", 256)
		g.v = en(g, H - 126, 4, 14, Z.VERDE, "RIGHT", 118)
		g.c = en(g, H - 146, 24, 11, Z.SUAVE, "RIGHT", 138)
		g:SetScript("OnClick", function(self) L.VerReceta(self.r) end)
		h.s[k] = g
	end
	todo.m, todo.meta, todo.s = h.m, h.meta, h.s
end
local function notasMeta(e)
	local r, m = e.r, {}
	for _, z in ipairs(r.M) do m[#m + 1] = z[2] .. " × " .. z[1].nombre end
	return { "Cada una lleva " .. table.concat(m, " + ") .. ".", "Lo que ganás ya descuenta los materiales y la comisión. Las veces que se vende son el promedio de todas las casas de subastas (datos del @VENTAS@): puede tardar.", "Clic para ver la receta y cómo conseguirla." }
end
PARTES.fabricar.mostrar = function(h, R, l)
	PARTES.fabricar.verGasto(h, R)
	local S, ALTO, T = l, L.Boleta.ALTO, G.Metas.Lista(R)
	local lugar = 494 - h.y - L.Boleta.PIE
	local abre = h.lista.Abierta(S, lugar - ALTO)
	local entran = abre > 0 and math.max(1, math.floor((lugar - abre) / ALTO)) or #T > 0 and math.min(FILAS_SEGURAS, #S) or math.min(8, math.floor(lugar / ALTO))
	h.lista.Ver(h.baja, S, entran)
	local van = h.baja.ajustar(#S, entran)
	h.lista.Llenar(S, van, entran, abre > 0 and lugar - ALTO or nil)
	local filas = math.min(#S, entran)
	h.pie:SetShown(#S > 0)
	local y = h.y + (#S == 0 and 74 or math.min(#S, abre > 0 and FILAS_SEGURAS or entran) * ALTO + L.Boleta.PIE) + 8
	h.base = h.y + (#S == 0 and 0 or y - 8 - h.y - L.Boleta.PIE)
	h.pie:Poner(h.y + filas * ALTO, R)
	h.colocar()
	h.nada(#S == 0, PARTES.fabricar.vacio(R), #T > 0)
	h.m:SetShown(#T > 0)
	h.m:SetPoint("TOPLEFT", 0, -y)
	y = y + 41
	-- en grande, la elegida o la que propongo: tiene que haber un diseño a la venta para poder decir en cuántas ventas se paga
	local g, e = h.meta, T[1]
	local grande = e and e.ventas and e or nil
	g:SetShown(grande ~= nil)
	if grande then
		local r = e.r
		g.e, g.r, g.id, g.hechizo, g.notas = e, r, r.id, r.rid, notasMeta(e)
		g:SetPoint("TOPLEFT", 0, -y)
		g.icono:SetTexture(Z.iconoReceta(r))
		Z.nombre(g.n, r.es, 17)
		Z.calidad(g.n, r.id)
		g.d:SetText(e.cada == 1 and "Se vende casi siempre" or "Se vende 1 de cada " .. e.cada .. " que se publican")
		g.v:SetText("+" .. e.gana)
		g.p:SetText(r.qty > 1 and "cada " .. r.qty or "por pieza")
		g.barra:Poner(e.van / e.ventas, "", r.rid)
		g.a:SetText(e.van >= e.ventas and "¡Ya se pagó sola!" or "Vendiste " .. e.van)
		g.b:SetText(e.ventas == 1 and "Con 1 pagás el diseño" or "Con " .. e.ventas .. " pagás el diseño")
		g.q:SetTextColor(Z.hex(e.color or Z.TINTA))
		Z.mejor(g.q, e.dice, e.corto)
		g.boton:Poner(e.mia and "Soltar" or "Mi meta")
		y = y + ALTO_META + 4
	end
	local entran = math.min(#h.s, math.floor((494 - y) / 45))
	for k, f in ipairs(h.s) do
		local x = k <= entran and T[k + (grande and 1 or 0)] or nil
		f:SetShown(x ~= nil)
		if x then
			local r = x.r
			f.r, f.id, f.hechizo, f.notas = r, r.id, r.rid, notasMeta(x)
			f:SetPoint("TOPLEFT", 0, -(y + (k - 1) * 45))
			f.icono:SetTexture(Z.iconoReceta(r))
			Z.nombre(f.n, r.es, 14)
			Z.calidad(f.n, r.id)
			f.d:SetTextColor(Z.hex(x.color or Z.SUAVE))
			Z.mejor(f.d, x.fila or x.dice, x.corto)
			f.v:SetText("+" .. x.gana)
			f.c:SetText(x.cada == 1 and "Se vende casi siempre" or "Se vende 1 de cada " .. x.cada)
		end
	end
end
-- las que podés pagar, de mejor a peor. Lo segundo: hay otras, pero ninguna te alcanza
local function ofertas(R)
	local of, caras = {}, false
	for _, q in ipairs(R.Q) do if q.of > 0 then if q.hasta >= 1 then of[#of + 1] = q else caras = true end end end
	return G.Motor.ordenar(of, function(a, b) return a.of > b.of end), caras
end
PARTES.ofertas = {
	icono = "INV_Misc_Spyglass_02", t = "Ofertas para revender", d = "Hoy están mucho más baratas que lo normal", color = "1F8080", alto = 49,
	ayuda = "Comprar barato hoy y venderlo a su precio normal. Tiene riesgo: el precio puede no volver a subir.",
	lista = function(R) return (ofertas(R)) end,
	vacio = function(R) return not R.dias and "Para encontrarlas, primero escaneá la subasta." or select(2, ofertas(R)) and "Hay, pero son caras para el oro que tenés hoy." or "Hoy no encontré ofertas que valgan la pena." end,
	mas = function(n) return n == 1 and "Y otra oferta" or "Y " .. n .. " ofertas más" end,
	-- siempre se puede entrar a ver cómo vienen saliendo
	siempre = function()
		local A = G.Ventas.Acierto()
		return A.probando and "En prueba: " .. A.n .. " de " .. A.faltan or "Acerté " .. A.bien .. " de " .. A.n
	end,
	hacer = function(p, k, x, y, w)
		local f = renglon(p, k, x, y, w, 49)
		f.icono = Z.icono(f, 32, 5, 8)
		f.haz = en(f, 46, 6, 14, Z.VINO, "LEFT", 90)
		f.n = en(f, 90, 7, 13, Z.TINTA, "LEFT", 100)
		f.d = en(f, 46, 27, 11, Z.SUAVE, "LEFT", 190)
		f.v = en(f, w - 130, 5, 14, Z.VERDE, "RIGHT", 124)
		f.a = en(f, w - 156, 27, 11, Z.SUAVE, "RIGHT", 150)
		f.c = Z.etiqueta(f, w - 114, 26, 108, 15, 11, nil, "RIGHT")
		f.c:EnableMouse(false)
		f:SetScript("OnClick", function(self) L.VerObjeto(self.id) end)
		f:Explicar(function(self) G.Porque.Oferta(self.q) end)
		return f
	end,
	poner = function(f, q, R, w)
		f.q, f.id = q, q.id
		f.icono:SetTexture(C_Item.GetItemIconByID(q.id))
		-- mientras no sepa si acierto, la muestro sin pedirte que la compres
		local confio = G.Ventas.Acierto().confio
		local n = math.max(1, q.hasta)
		f.v:SetText(confio and "+" .. G.Plata(q.gn * n) or "")
		L.VerboOro(f, confio and "Comprá" or "Hoy barato:", confio and n or "", G.Con(q.nombre, q.id), 46, 6, w - (confio and 130 or 8))
		Z.calidad(f.n, q.id)
		f.d:SetText(confio and "Gastás |cff8F1A0A" .. G.Plata(q.F * n) .. "|r" or G.Plata(q.F) .. ", lo normal " .. G.Plata(q.G))
		local c = G.Ventas.CARTEL[G.Ventas.Salida(q.sr, q.J, q.mias)]
		f.c:SetShown(confio)
		f.c:Poner(c, ETIQUETA[c][1])
		f.a:SetText(confio and "" or "En prueba: todavía no")
		f.notas = { "Hoy " .. G.Plata(q.F) .. ", lo normal " .. G.Plata(q.G) .. ".", confio and "Solo a " .. G.Plata(q.mx) .. " o menos cada una." or "Estoy probando si acierto: todavía no la compres." }
	end,
}
-- La hoja de Ofertas: arriba, cómo salieron mis últimos consejos; abajo, las de hoy, con la barra que dice hasta dónde pagar.
local ULTIMOS, ALTO_CASO, ALTO_OFERTA = 10, 108, 92
local QUE_ES = "Anoto cada oferta que te muestro y miro si después el precio subió. Es una prueba: no gastaste nada."
-- en un lugar chico, una sola moneda: 1 de oro y 34 de plata es 1,3 de oro
local function corta(v)
	local a = math.abs(v)
	local s = a >= 100 and ("%.1f"):format(a / 100):gsub("%.0$", ""):gsub("%.", ",") .. "|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t" or G.Plata(a >= 1 and math.floor(a + 0.5) or a)
	return (v < 0 and "−" or "+") .. s
end
local VERDE_, ROJO_, AMBAR = "3F9A3A", "A8301C", "D9A520"
local function conColor(t, c) local r, g, b = Z.hex(c) t:SetVertexColor(r, g, b) end
-- hasta dónde pagar: verde hasta el tope, rojo de ahí en más, y dónde está el precio de hoy y el normal. Las paradas van siempre en el mismo lugar: se leen los precios
local PARADAS = { { "Hoy ", 0.12, Z.VERDE }, { "Pará en ", 0.44, Z.TINTA }, { "Lo normal ", 0.84, Z.TINTA } }
local function regla(p, x, y, w)
	local f = Z.avance(p, x, y, w, 13)
	f.barra:Hide()
	local L, x0 = {}, 1.7
	for k, c in ipairs({ { 0.44, VERDE_ }, { 0.06, AMBAR }, { 0.5, ROJO_ } }) do
		local t = Z.imagen(f, "Interface\\TargetingFrame\\UI-StatusBar", "BORDER")
		t:SetPoint("TOPLEFT", x0, -1.7)
		t:SetSize((w - 3.4) * c[1], 9.6)
		conColor(t, c[2])
		x0, L[k] = x0 + (w - 3.4) * c[1], t
	end
	local T = {}
	for k, c in ipairs(PARADAS) do
		local raya = Z.imagen(f, "Interface\\Buttons\\WHITE8X8", "OVERLAY")
		raya:SetPoint("TOP", f, "TOPLEFT", w * c[2], 3)
		raya:SetSize(2, 19)
		conColor(raya, "2A1608")
		local t = Z.texto(p, 12, c[3], "CENTER")
		t:SetPoint("TOP", f, "TOPLEFT", w * c[2], -18)
		T[k] = { raya = raya, t = t }
	end
	-- sin el tope, la barra no dice hasta dónde: va apagada
	function f:Precios(...)
		for k, c in ipairs(PARADAS) do
			local v = select(k, ...)
			T[k].raya:SetShown(v)
			T[k].t:SetText(v and c[1] .. G.Plata(v) or "")
		end
		for _, t in ipairs(L) do
			t:SetDesaturated(not select(2, ...))
			t:SetAlpha(select(2, ...) and 1 or 0.45)
		end
	end
	return f
end
PARTES.ofertas.armar = function(h, y)
	local c = Z.marco(h, 0, y, H, ALTO_CASO, "FFEFB4", 0.55, "8A5A10")
	c.t = en(c, 11, 9, 16, Z.TINTA, "LEFT", 280)
	c.d = en(c, 11, 31, 12, Z.SUAVE, "LEFT", H - 22)
	c.v = en(c, H - 151, 8, 20, Z.VERDE, "RIGHT", 140)
	c:EnableMouse(true)
	Z.ayuda(c, "Si me hubieras hecho caso", QUE_ES .. " Borde verde: hubieras ganado. Rojo: hubieras perdido.")
	h.caso, c.f = c, {}
	for k = 1, ULTIMOS do
		local x = 13 + (k - 1) * 43.3
		local f = CreateFrame("Button", nil, c)
		f:SetPoint("TOPLEFT", x, -50)
		f:SetSize(35, 35)
		f.aro = Z.imagen(f, "Interface\\Buttons\\WHITE8X8", "BACKGROUND")
		f.aro:SetAllPoints()
		f.hueco = Z.imagen(f, "Interface\\Buttons\\WHITE8X8", "BORDER")
		f.hueco:SetPoint("TOPLEFT", 2, -2)
		f.hueco:SetPoint("BOTTOMRIGHT", -2, 2)
		f.i = f:CreateTexture(nil, "ARTWORK")
		f.i:SetPoint("TOPLEFT", 2.5, -2.5)
		f.i:SetPoint("BOTTOMRIGHT", -2.5, 2.5)
		f.i:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		f.v = en(c, x - 5, 88, 11, Z.VERDE, "CENTER", 45)
		f:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			local e = self.e
			G.CT(e and G.Con(G.R.pr(e.id).nombre, e.id) or "Si me hubieras hecho caso")
			if e and e.sale then G.CL("Estaba a " .. G.Plata(e.F) .. " y después a " .. G.Plata(e.sale) .. ". Comprando " .. e.q .. ", " .. (e.gana > 0 and "ganabas " or "perdías ") .. G.Plata(math.abs(e.gana)) .. ".", 1, 1, 1, true)
			elseif e then G.CL("Estaba a " .. G.Plata(e.F) .. ". Todavía espero para ver si sube.", 1, 1, 1, true) end
			G.CL(QUE_ES, 1, 0.82, 0, true)
			GameTooltip:Show()
		end)
		f:SetScript("OnLeave", function() GameTooltip:Hide() end)
		f:SetScript("OnClick", function(self) if self.e then L.VerObjeto(self.e.id) end end)
		c.f[k] = f
	end
	y = y + ALTO_CASO + 7
	h.f = {}
	h.entran = math.floor((496 - y) / ALTO_OFERTA)
	for k = 1, h.entran + 1 do
		local f = renglon(h, 1, 0, y + (k - 1) * ALTO_OFERTA, H, ALTO_OFERTA - 5)
		f.fondo:Hide()
		f.linea:Hide()
		local m = Z.marco(f, 0, 0, H, ALTO_OFERTA - 5, "FFF3D0", 0.5)
		m:EnableMouse(false)
		f.icono = Z.icono(m, 32, 9, 8)
		f.n = en(m, 50, 7, 16, Z.TINTA, "LEFT", 250)
		f.d = en(m, 50, 26, 12, Z.SUAVE, "LEFT", 230)
		f.v = en(m, H - 146, 8, 14, Z.VERDE, "RIGHT", 136)
		f.c = Z.etiqueta(m, H - 146, 27, 136, 15, 11, nil, "RIGHT")
		f.c:EnableMouse(false)
		f.regla = regla(m, 11, 50, H - 22)
		f.regla:EnableMouse(false)
		f:SetScript("OnClick", function(self) L.VerObjeto(self.id) end)
		f:Explicar(function(self) G.Porque.Oferta(self.q) end)
		f.explica = f.porque
		h.f[k] = f
	end
	h.baja = Z.bajar(h, H + 4, y, h.entran * ALTO_OFERTA - 5, function() L.Refrescar() end)
	h.baja.Fluida(ALTO_OFERTA, h.f)
	h.nada = vacio(h, 0, y + 90, "")
end
PARTES.ofertas.mostrar = function(h, R, l)
	local A, c, T = G.Ventas.Acierto(), h.caso, {}
	-- los últimos, del más nuevo al más viejo; mientras pruebo, al lado van los que todavía no se sabe cómo terminan
	for k = A.n, math.max(1, A.n - ULTIMOS + 1), -1 do T[#T + 1] = A.hechas[k] end
	local van, total = #T, 0
	for k = #A.esperan, 1, -1 do if #T < ULTIMOS then T[#T + 1] = A.esperan[k] end end
	for k, f in ipairs(c.f) do
		local e = T[k]
		f.e = e
		conColor(f.aro, e and e.gana and (e.gana > 0 and VERDE_ or ROJO_) or "8A6A3A")
		f.aro:SetAlpha(e and 1 or 0.45)
		conColor(f.hueco, e and "2A1608" or "D8BE8C")
		f.i:SetShown(e ~= nil)
		if e then
			f.i:SetTexture(C_Item.GetItemIconByID(e.id))
			f.i:SetDesaturated(not e.gana)
			f.i:SetAlpha(e.gana and 1 or 0.6)
		end
		f.v:SetTextColor(Z.hex(e and e.gana and (e.gana > 0 and Z.VERDE or Z.ROJO) or Z.SUAVE))
		f.v:SetText(e and (e.gana and corta(e.gana) or "espero") or "")
		if e and e.gana then total = total + e.gana end
	end
	if A.probando then
		c.t:SetText("Todavía estoy probando")
		c.d:SetText("Con " .. A.faltan .. " terminados te digo si conviene hacerme caso.")
		c.v:SetTextColor(Z.hex(Z.TINTA))
		c.v:SetText(A.n .. " de " .. A.faltan)
	else
		c.t:SetText("Si me hubieras hecho caso")
		c.d:SetText(A.confio and "Mis últimos " .. van .. " consejos. No gastaste nada: es una prueba." or "Acierto poco: " .. A.bien .. " de " .. A.n .. ". Por ahora, no compres para revender.")
		c.v:SetTextColor(Z.hex(total >= 0 and Z.VERDE or Z.ROJO))
		local signo = total >= 0 and "+" or "−"
		local meta = math.floor(math.abs(total) * 100 + 0.5)
		-- cuenta hasta el total al abrir la hoja, y cuando cambia
		if c.meta ~= meta or L.estrena then
			local desde_ = c.meta and c.meta ~= meta and c.meta or 0
			G.Animar.Contar("caso", desde_, meta, function(x) c.v:SetText(signo .. G.Plata(x / 100)) end, L.espera or 0)
		elseif not G.Animar.Moviendo("caso") then c.v:SetText(signo .. G.Plata(meta / 100)) end
		c.meta = meta
	end
	local desde_ = h.baja.ajustar(#l, h.entran)
	for k, f in ipairs(h.f) do
		local q = h.baja.Cabe(k) and l[desde_ + k] or nil
		f:SetShown(q ~= nil)
		if q then
			f.q, f.id = q, q.id
			f.icono:SetTexture(C_Item.GetItemIconByID(q.id))
			Z.nombre(f.n, G.Con(q.nombre, q.id), 16)
			Z.calidad(f.n, q.id)
			f.d:SetText(A.confio and "Comprá hasta " .. q.hasta or "Un " .. math.floor(100 - 100 * q.F / q.G + 0.5) .. "% más barato que siempre")
			f.v:SetText(A.confio and "+" .. G.Plata(q.gn) .. " cada una" or "")
			local s = G.Ventas.CARTEL[G.Ventas.Salida(q.sr, q.J, q.mias)]
			f.c:Poner(s, ETIQUETA[s][1])
			f.regla:Precios(q.F, A.confio and q.mx or nil, q.G)
		end
	end
	h.nada(#l == 0, PARTES.ofertas.vacio(R))
end
local ORDEN = { "fabricar", "ofertas" }
L.PartesDeOro, L.OrdenDeOro = PARTES, ORDEN -- Cajones.lua suma la suya

-- ---- la hoja derecha: una tarjeta por sección, con lo mejor de cada una
local ARRIBA, FONDO, SEPARA, TITULO, PIE = 50, 518, 12, 38, 26
local TAPA = TITULO - 6 -- el papel empieza un poco debajo del título
local function hacerTarjeta(p, cual)
	local q = PARTES[cual]
	local c = CreateFrame("Frame", nil, p)
	c:SetPoint("TOPLEFT", D, -ARRIBA)
	c:SetSize(H, TITULO)
	-- lo de adentro va recortado: al abrir una boleta, las otras tarjetas se pliegan
	local d = CreateFrame("Frame", nil, c)
	d:SetPoint("TOPLEFT", 0, -TAPA)
	d:SetSize(H, 1)
	d:SetClipsChildren(true)
	c.dentro = d
	c.papel = Z.marco(d, 0, 0, H, 60, "FFF3D0", 0.42, "A8844C")
	c.t = Z.tarjeta(c, 0, 0, q.icono, q.t, q.d, q.color)
	c.t:SetFrameLevel(c.papel:GetFrameLevel() + 2)
	-- el título también abre: es lo primero que uno toca
	local b = CreateFrame("Button", nil, c.t)
	b:SetPoint("TOPLEFT", 2, -2)
	b:SetPoint("BOTTOMRIGHT", -2, 2)
	b:SetFrameLevel(c.t:GetFrameLevel() + 3)
	Z.luz(b, true, 0.7)
	Z.ayuda(b, q.t, q.ayuda)
	b:SetScript("OnClick", function() if c.abre then L.VerOro(cual) end end)
	c.boton, c.f = b, {}
	if q.boletas then
		c.lista = L.Boleta.Lista(d, 4, H - 8, 8, function() p.colocar() end)
		for _, f in ipairs(c.lista.f) do f:SetFrameLevel(c.papel:GetFrameLevel() + 2) end
		c.pie = L.Boleta.Pie(d, 4, H - 8)
		c.pie:SetFrameLevel(c.papel:GetFrameLevel() + 2)
		return c
	end
	for k = 1, math.floor((FONDO - ARRIBA - TITULO) / q.alto) do
		c.f[k] = q.hacer(d, k, 4, TITULO - TAPA + (k - 1) * q.alto, H - 8)
		c.f[k]:SetFrameLevel(c.papel:GetFrameLevel() + 2)
		c.f[k].explica = c.f[k].porque
	end
	c.pie = Z.pasar(d, 4, TITULO - TAPA, H - 8, "Ver todo", false, function() L.VerOro(cual) end)
	c.pie:SetFrameLevel(c.papel:GetFrameLevel() + 2)
	return c
end
local TOPE = 17 -- la hoja derecha no lleva título: empieza directo con las tarjetas
local colocar
local function hacer(p)
	hacerVender(p)
	p.orden = {}
	p.colocar = function() colocar(p) end
	p.tarjetas = {}
	for _, n in ipairs(ORDEN) do p.tarjetas[n] = hacerTarjeta(p, n) end
	Z.rueda(p, { pasar = function(d) p.bajaV.pasar(d) end })
end
-- qué tarjetas hay hoy
local function hoyHay(R)
	local T = {}
	for _, n in ipairs(ORDEN) do if not PARTES[n].hay or PARTES[n].hay(R) then T[#T + 1] = n end end
	return T
end
local function refrescar(p)
	local R = G.R
	if not R then return end
	verVender(p, R)
	-- cada una muestra por lo menos su mejor renglón; con el lugar que sobra se suma otro a cada una, de a vuelta, hasta llenar la hoja
	local T, listas, ven, libre = hoyHay(R), {}, {}, FONDO - TOPE + SEPARA
	local function pie(n, van) return PARTES[n].boletas and van > 0 and L.Boleta.PIE or #listas[n] > van and PIE or van > 0 and 4 or 0 end
	for _, n in ipairs(T) do
		listas[n] = PARTES[n].lista(R)
		ven[n] = math.min(1, #listas[n])
		libre = libre - SEPARA - TITULO - ven[n] * PARTES[n].alto - pie(n, ven[n])
	end
	-- primero, todas las recetas que entren; después, de a una a las demás
	local sigue = true
	while sigue do
		sigue = false
		for k, n in ipairs(T) do
			if k > 1 and sigue and PARTES[T[1]].boletas then break end
			local q, va, c = PARTES[n], ven[n], p.tarjetas[n]
			if va < #listas[n] and va < #(c.lista or c).f and not q.una then
				local pide = q.alto + pie(n, va + 1) - pie(n, va)
				if pide <= libre then ven[n], libre, sigue = va + 1, libre - pide, true end
			end
		end
	end
	for _, c in pairs(p.tarjetas) do c:Hide() end
	p.cuantas, p.orden = #T, T
	if recibo then return end
	for _, n in ipairs(T) do
		local c, q, van = p.tarjetas[n], PARTES[n], ven[n]
		c:Show()
		c.t.d:SetText(van == 0 and q.vacio(R) or q.detalle and q.detalle(R) or q.d)
		if q.suma and van > 0 then contar(p, n, c.t.v, q.suma(R)) else c.t.v:SetText(q.valor and q.valor(R) or "") end
		c.abre = van > 0 or q.siempre ~= nil
		if q.boletas then
			-- con una abierta, las otras tarjetas son solo su título: la boleta usa ese lugar
			local lugar = FONDO - TOPE - TITULO - L.Boleta.PIE - (#T - 1) * (TITULO + SEPARA)
			local abre, cual = c.lista.Abierta(listas[n], lugar - q.alto)
			local desde_ = 0
			if abre > 0 then
				van = math.max(1, math.min(van, math.floor((lugar - abre) / q.alto)))
				desde_ = math.max(0, cual - van)
			end
			c.van = van
			c.lista.Llenar(listas[n], desde_, van, lugar - q.alto)
			c.pie:SetShown(van > 0)
			c.pie:Poner(0, R, #listas[n] - van)
		else
			for k, f in ipairs(c.f) do
				f:SetShown(k <= van)
				if k <= van then q.poner(f, listas[n][k], R, H - 8) end
			end
			local quedan = #listas[n] - van
			c.pie:SetShown(quedan > 0)
			if quedan > 0 then
				c.pie:ClearAllPoints()
				c.pie:SetPoint("TOPLEFT", 4, -(TITULO - TAPA + van * q.alto))
				c.pie:Poner("Ver todo", q.mas(quedan))
			end
			c.alto = van * q.alto + pie(n, van)
		end
	end
	p.colocar()
end
-- cada tarjeta en su lugar, también a mitad de camino mientras una boleta se abre
function colocar(p)
	local y, c = TOPE, p.tarjetas.fabricar
	local pl = c:IsShown() and c.lista.Cuanto() or 0
	for _, n in ipairs(p.orden) do
		c = p.tarjetas[n]
		local alto
		if c.lista then
			alto = c.lista.Acomodar(TITULO - TAPA)
			c.pie:ClearAllPoints()
			c.pie:SetPoint("TOPLEFT", 4, -(TITULO - TAPA + alto))
			alto = alto + (c.van > 0 and L.Boleta.PIE or 0)
		else alto = c.alto * (1 - pl) end
		c:ClearAllPoints()
		c:SetPoint("TOPLEFT", D, -y)
		c:SetHeight(TITULO + alto)
		c.dentro:SetShown(alto > 0.5)
		c.dentro:SetHeight(alto + TITULO - TAPA)
		c.papel:SetHeight((c.lista and alto or c.alto) + TITULO - TAPA)
		y = y + TITULO + alto + SEPARA
	end
end
L.Pagina(HOY, hacer, refrescar)

-- ---- una sección a hoja entera
local abierta = "fabricar"
function L.VerOro(cual)
	abierta = cual
	L.Ir(ABIERTO)
end
local function hacerAbierta(p)
	p.abierto = true
	hacerVender(p)
	p.hojas = {}
	for _, n in ipairs(ORDEN) do
		local q = PARTES[n]
		local h = CreateFrame("Frame", nil, p)
		h:SetPoint("TOPLEFT", D, 0)
		h:SetSize(H + 24, p:GetHeight())
		h.t = Z.tarjeta(h, 0, ARRIBA, q.icono, q.t, q.d, q.color)
		h.t:EnableMouse(true)
		Z.ayuda(h.t, q.t, q.ayuda)
		local y = ARRIBA + TITULO + 4
		if q.armar then q.armar(h, y) else
			h.f = {}
			local alto = q.altoHoja or q.alto
			h.entran = math.floor((492 - (q.abajo or 0) - y) / alto)
			for k = 1, h.entran + 1 do
				h.f[k] = (q.hacerHoja or q.hacer)(h, k, 0, y + (k - 1) * alto, H)
				h.f[k].explica = h.f[k].porque
			end
			h.baja = Z.bajar(h, H + 4, y, h.entran * alto, function() L.Refrescar() end)
			h.baja.Fluida(alto, h.f)
			if q.abajo then q.hacerAbajo(h, 494 - q.abajo) end
			h.nada = vacio(h, 0, y + 110, "")
		end
		p.hojas[n] = h
	end
	p.tD = Z.titulo(p, D, "Más formas de ganar")
	p.volver = Z.volver(p, D + H, "Ver todas", function() L.Ir(HOY) end)
	Z.rueda(p, { pasar = function(d) p.bajaV.pasar(d) end }, { pasar = function(d) p.hojas[abierta].baja.pasar(d) end })
end
-- qué hace ese oro hoy, y si poner más sumaría
local function verGasto(h, R)
	h.oro.refrescar()
	local mas, puso, sin = R.conMas, G.AJUSTES.oro, true
	for _, e in ipairs(R.fabricar) do sin = sin and e.gasto < 0.005 end
	local gana = R.gana >= 100 and math.floor(R.gana + 0.5) or R.gana
	local con = R.gana < 0.005 and "Con esto no alcanza para fabricar." or (sin and "Sin gastar, ganás unos " or "Con esto ganás unos ") .. G.Plata(gana) .. "."
	if R.oro ~= puso then h.suma:SetText("Calculando con " .. G.Plata(puso) .. "…") -- las cuentas todavía son del monto anterior
	elseif #R.fabricar == 0 then h.suma:SetText("Aunque pongas más, hoy no cambia.")
	elseif mas and R.P.dinero >= 1 then
		local pone, gan = G.Plata(math.floor(mas.oro)), G.Plata(math.floor(mas.gana + 0.5))
		Z.mejor(h.suma, con .. " Si ponés " .. pone .. ", ganás unos " .. gan .. " más.", con .. " Con " .. pone .. ", " .. gan .. " más.")
	elseif R.completo then Z.mejor(h.suma, con .. " Poner más no suma: no se vendería en un día.", con .. " Más no se vendería en un día.", con .. " Más oro no suma.")
	else h.suma:SetText(con .. (R.P.dinero < puso - 0.5 and " Tenés " .. G.Plata(R.P.dinero) .. "." or R.P.dinero <= puso and " Es todo el oro que tenés." or " Poner más oro hoy casi no suma.")) end
end
PARTES.fabricar.verGasto = verGasto
local function refrescarAbierta(p)
	local R = G.R
	if not R then return end
	verVender(p, R)
	for n, h in pairs(p.hojas) do h:SetShown(n == abierta and not recibo) end
	p.volver:SetShown(not recibo)
	if recibo then return end
	local h, q = p.hojas[abierta], PARTES[abierta]
	local l = q.lista(R)
	h.t.d:SetText(#l > 0 and q.detalle and q.detalle(R) or q.d)
	if q.suma and #l > 0 then contar(p, abierta, h.t.v, q.suma(R)) else h.t.v:SetText(q.valor and q.valor(R) or "") end -- vacía, sin total
	if q.mostrar then q.mostrar(h, R, l) else
		local van = h.baja.ajustar(#l, h.entran)
		for k, f in ipairs(h.f) do
			local e = h.baja.Cabe(k) and l[van + k] or nil
			f:SetShown(e ~= nil)
			if e then (q.ponerHoja or q.poner)(f, e, R, H) end
		end
		if q.abajo then q.verAbajo(h, R) end
		h.nada(#l == 0, q.vacio(R))
	end
end
L.Pagina(ABIERTO, hacerAbierta, refrescarAbierta)
