-- Página "Objetos": a la izquierda se busca y se filtra; a la derecha, todo sobre el elegido en una sola ficha.
local _, G = ...
local L = G.Libro
local Z = L.piezas
local en, renglon, boton, cartel = Z.en, Z.renglon, Z.boton, Z.cartel
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA

-- Un solo botón: cómo ordenar todos los objetos o, más abajo, ver solo los tuyos y las recetas
local VER = { { "Más vendidos", "vendidos", "todos" }, { "Mayor rebaja hoy", "rebaja", "todos" }, { "Mayor precio", "precio", "todos" }, { "Nombre (A a Z)", "nombre", "todos" }, { "Lo que tengo", "tengo", "tengo" }, { "Lo que puedo fabricar", "fabricar", "fabricar" }, { "Recetas que me faltan", "faltan", "faltan" } }
local SENAL = {
	["Hoy barato"] = { "2F8A36", "Está más barato que lo normal: si lo necesitás, es buen momento para comprarlo." }, ["Normal"] = { "7A5A30", "Precio normal: si lo necesitás, podés comprarlo sin esperar." },
	["Hoy caro"] = { "C06A10", "Está más caro que lo normal: conviene vender y esperar para comprar." }, ["Inflado"] = { "A83020", "En las demás subastas del juego se paga mucho menos. Conviene vender y esperar para comprar." }, ["Sin oferta"] = { "6A6A6A", "Hoy nadie lo publica en tu subasta." },
}
local function senal(q)
	if not G.R.dias then
		local c = q.F > 0 and G.Vende(q.id) and G.CobraNPC(q.id)
		return "Sin escaneo", "6A6A6A", c and c < q.F * 0.95 and "Un vendedor lo vende a " .. G.Plata(c) .. ": no lo compres en la subasta." or q.F > 0 and "Es un precio de referencia: escaneá la subasta para saber cómo está hoy." or "No tengo su precio de subasta."
	end
	if q.sinref then return "Sin referencia", "6A6A6A", "Lo vi un solo día y no tengo datos de otros reinos: no puedo decirte si es caro o barato." end
	local d, c = SENAL[q.I][2], q.F > 0 and G.Vende(q.id) and G.CobraNPC(q.id)
	if c and c < q.F * 0.95 then d = "Un vendedor lo vende a " .. G.Plata(c) .. ": no lo compres en la subasta."
	elseif q.F > 0 and q.vp > q.F + 0.05 and G.Juego.Frescura() == "fresco" then d = "Hoy cuesta menos de lo que paga un vendedor (" .. G.Plata(q.vp) .. "): si lo comprás a ese precio, vendéselo y ganás la diferencia."
	elseif q.I == "Hoy barato" and q.otros > 0 and q.F > 1.2 * q.otros then d = "Está más barato que lo habitual en tu reino, pero en los demás se paga cerca de " .. G.Plata(q.otros) .. ": puede seguir bajando."
	elseif q.I == "Normal" and q.otros > 0 and (q.F > 1.5 * q.otros or q.F < q.otros / 2) then d = "Es lo habitual en tu reino. En los demás se paga cerca de " .. G.Plata(q.otros) .. "." end
	return q.I, SENAL[q.I][1], d
end
-- Dónde cae la aguja: en el medio, su precio normal; a la izquierda, la mitad o menos; a la derecha, el doble o más. Nada, si no sé cómo está hoy
local function aguja(q)
	if not q or not G.R.dias or q.sinref or q.F <= 0 or q.G <= 0 then return end
	local v = 0.5 + 0.5 * math.log(q.F / q.G) / math.log(2)
	if q.I == "Inflado" then v = math.max(v, 0.95) elseif q.I == "Hoy caro" then v = math.max(v, 0.8) end
	return math.max(0, math.min(1, v))
end
local VEREDICTO = {
	["Fabricar"] = { "Sí, da ganancia", "2F8A36" }, ["Al vendedor"] = { "Sí: vendela a un vendedor", "2A6CB8" }, ["Gana muy poco"] = { "No: la ganancia es mínima", "C06A10" }, ["Se vende poco"] = { "Sí, pero se vende poco", "C06A10" },
	["Sin dato de venta"] = { "Sin datos de venta", "6A6A6A" }, ["No da oro"] = { "No: cuesta más de lo que vale", "A83020" }, ["Precio inflado"] = { "No: el precio no es real", "A83020" }, ["Nadie la vende"] = { "Sin datos: nadie la vende", "6A6A6A" }, ["Falta un precio"] = { "Falta un precio", "6A6A6A" },
}
local TIPO = { ["Subasta"] = "INV_Misc_Coin_01", ["NPC"] = "INV_Misc_Bag_10_Blue", ["Fabricar"] = "Trade_BlackSmithing", ["Juntar"] = "INV_Pick_02", ["Botín"] = "INV_Sword_04", ["Misión"] = "INV_Misc_Book_09", ["Reputación"] = "INV_Shirt_GuildTabard_01", ["JcJ"] = "INV_BannerPVP_02", ["Botín al azar"] = "INV_Box_02", ["Ya la tenés"] = "INV_Misc_Bag_08", ["Cofre"] = "INV_Box_01", ["Todavía no"] = "INV_Misc_Key_03",
	["Pesca"] = "Trade_Fishing", ["Desuello"] = "INV_Misc_Pelt_Wolf_01", ["Desencantar"] = "INV_Enchant_Disenchant", ["Mercado negro"] = "INV_Misc_Bag_10_Black", ["Evento"] = "INV_Misc_Gift_01", ["Ajeno"] = "INV_Misc_QuestionMark", ["Visto"] = "INV_Misc_Bone_Skull_02" }
Z.TIPO = TIPO

-- la receta que lo hace, si es de tus profesiones
local function recetaDe(id, rid)
	local m
	for _, r in ipairs(G.R.C) do
		if rid and r.rid == rid then return r end
		if not rid and (r.id == id and id > 0 or -r.rid == id) and (not m or r.sabida and not m.sabida) then m = r end
	end
	return m
end
-- qué tan conveniente es una receta: primero lo que da oro, después lo que sube barato
local function clave(r)
	return (r.tag == "Oro y subir" or r.tag == "Hacer oro") and 2000000 + r.score or r.tag == "Subir" and 1000000 - math.min(r.nx, 900000) or r.gb
end

-- ---- buscar: objetos con precio, recetas y todo el equipo del juego
local nombres
local function indice()
	if nombres and nombres.de == G.R then return nombres end
	local T, ya = { de = G.R }, {}
	local function mas(id, n, icono, rid)
		if ya[id] or n == "" or G.DeOtraFaccion(id) and not G.R.porId[id] then return end
		ya[id], n = true, G.Con(n, id)
		T[#T + 1] = { id = id, n = n, s = Z.sinTildes(n), icono = icono, rid = rid }
	end
	for _, q in ipairs(G.R.Q) do mas(q.id, q.nombre) end
	for _, o in ipairs(G.R.items) do mas(o.id, o.nombre) end
	for _, r in ipairs(G.R.C) do if r.id <= 0 then mas(-r.rid, r.es, nil, r.rid) end end
	for _, s in ipairs(G.Piezas) do
		local id, n = s:match("^(%d+);([^;]*)")
		mas(tonumber(id), n)
	end
	nombres = T
	return T
end
local function buscar(s, max)
	local A, B = {}, {}
	for _, e in ipairs(indice()) do
		local k = e.s:find(s, 1, true)
		if k == 1 then A[#A + 1] = e elseif k then B[#B + 1] = e end
	end
	local function az(a, b) return a.s < b.s end
	table.sort(A, az)
	table.sort(B, az)
	for _, e in ipairs(B) do A[#A + 1] = e end
	for k = #A, max + 1, -1 do A[k] = nil end
	return A
end
L.BuscarObjeto = buscar
local function icono(id, rid)
	if id > 0 then return C_Item.GetItemIconByID(id) end
	return C_Spell.GetSpellTexture(rid or -id) or "Interface\\Icons\\INV_Scroll_03"
end

local ALTO_USO, ALTO_PARA = 70, 118 -- la lámina de lo que hace, y las dos cajas de para quién sirve
local function hacer(p)
	Z.titulo(p, M, "Objetos")
	p.cuantas = en(p, M + 250, 20, 12, Z.SUAVE, "RIGHT", H - 250)
	p.ver, p.prof, p.busca, p.parte = "vendidos", "", "", 1
	local function volver()
		p.barra.n = 1
		L.Refrescar()
	end
	p.campo = Z.buscador(p, M, 51, H, function(t, elegido)
		if t == p.busca and not elegido and not p.fijo then return end
		p.busca, p.fijo = t, elegido -- al elegir una sugerencia, la lista queda en ese objeto
		if elegido then return end
		if L.Abierto() then volver() end
	end, function(s)
		local T = {}
		for _, e in ipairs(buscar(s, 8)) do T[#T + 1] = { e.n, e.id, icono(e.id, e.rid) } end
		return T
	end, function(id)
		p.elegido, p.receta, p.mostrar = id, nil, true
		L.Refrescar()
	end, 32, "¿Qué buscás?")
	-- tus profesiones: con una elegida, solo lo que esa profesión usa o fabrica
	p.med = {}
	for k = 1, 6 do
		local f = Z.medallon(p, M + (k - 1) * 45, 91, 40)
		f:SetScript("OnClick", function(self)
			Z.sonar("boton")
			p.prof = p.prof ~= self.prof and self.prof or ""
			volver()
		end)
		f:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT(self.prof)
			G.CL(p.prof == self.prof and "Clic otra vez: volver a todos." or "Clic: ver solo lo que usa o fabrica.", 1, 1, 1, true)
			GameTooltip:Show()
		end)
		f:SetScript("OnLeave", function() GameTooltip:Hide() end)
		p.med[k] = f
	end
	p.fVer = Z.lista(p, M + H - 172, 100, 172, function() return VER end, function() return p.ver end, function(v)
		p.ver = v
		volver()
	end, "Qué mostrar", "Cómo ordenar la lista, o ver solo lo que tenés o las recetas.")
	p.c1 = en(p, M + 34, 136, 12, Z.SUAVE, "LEFT", 200)
	p.c2 = en(p, M + 246, 136, 12, Z.SUAVE, "CENTER", 90)
	p.c3 = en(p, M + 340, 136, 12, Z.SUAVE, "RIGHT", 104)
	Z.raya(p, "6A4418", M, 152, H)
	p.f = {}
	for k = 1, 14 do -- el último entra solo mientras la lista corre
		local f = renglon(p, k, M, 154 + (k - 1) * 27, H, 26)
		f.icono = Z.icono(f, 20, 6, 3)
		f.n = Z.medio(Z.texto(f, 13, Z.TINTA, "LEFT", 208), 34)
		f.c = Z.etiqueta(f, 246, 4, 90, 18, 11)
		f.c:EnableMouse(false)
		f.aguja = Z.aguja(f, 247, 8.5, 88, 9)
		f.v = en(f, 340, 6, 13, Z.TINTA, "RIGHT", 104)
		f:SetScript("OnClick", function(self)
			if IsModifiedClick() and self.id > 0 then
				local _, link = C_Item.GetItemInfo(self.id)
				if link then return HandleModifiedItemClick(link) end
			end
			p.elegido, p.receta = self.cual, self.rid
			L.Refrescar()
		end)
		p.f[k] = f
	end
	p.barra = Z.bajar(p, M + H + 4, 154, 351, function() L.Refrescar() end)
	p.barra.Fluida(27, p.f)
	p.nada = en(p, M, 220, 14, Z.SUAVE, "CENTER", H, 3)

	-- ---- la ficha
	local g = CreateFrame("Frame", nil, p)
	g:SetAllPoints()
	p.ficha = g
	g.marco = renglon(g, 1, D, 10, 46, 46)
	g.icono = Z.icono(g.marco, 40, 3, 3)
	g.nombre = en(g, D + 56, 9, 19, Z.VINO, "LEFT", H - 86, nil, true)
	g.porque = Z.pregunta(g, D + H - 21, 12, "¿Por qué este consejo?", function() G.Porque.Objeto(g.id) end)
	g.porque:Mostrar(D + H - 21, "Clic para ver los datos que usé, su fecha y qué tan confiables son.")
	g.act = Z.etiqueta(g, D + 56, 35, 128, 20, 12)
	g.act:EnableMouse(false)
	g.donde = Z.donde(g, D + 196, 38)
	g.no = en(g, D + 57, 38, 12, Z.SUAVE, "LEFT", 200)
	g.no:SetText("No tenés")
	g.nunca = Z.casilla(g, D + 300, 33, "Proteger: no vender", function() return g.id and G.PJ.nunca[g.id] end, function(v)
		G.PJ.nunca[g.id] = v or nil
		G.Ya()
	end, 150, "Con esta opción marcada, no te voy a aconsejar venderlo.")
	-- lo que hace al usarlo, en grande: sale del juego. Si no hace nada, no está
	local a = Z.lamina(g, D, 62, H, ALTO_USO, 0.35)
	a:Medir(H, ALTO_USO)
	a.i:SetTexture("Interface\\Buttons\\WHITE8X8")
	a.i:SetVertexColor(0.03, 0.09, 0.06)
	a.med = Z.objeto(a.g, 11, 8, ALTO_USO - 16)
	a.t = en(a.g, 78, 12, 12, "FFD100", "LEFT", 200)
	a.v = en(a.g, 78, 29, 21, "7CFF6A", "LEFT", H - 180)
	a.l = en(a.g, 78, 28, 13, "7CFF6A", "LEFT", H - 180, 2)
	a.reloj = Z.icono(a.g, 26, H - 96, 22)
	a.reloj:SetTexture("Interface\\Icons\\INV_Misc_PocketWatch_01")
	a.dura = en(a.g, H - 64, 27, 17, "FFFFFF", "LEFT", 56)
	g.usar = a
	-- para vos y para los demás, uno al lado del otro
	local w = (H - 8) / 2
	local v = Z.marco(g, D, 62, w, ALTO_PARA, "FFE9A0", 0.6, "8A5A10", "Button")
	v.t = en(v, 10, 7, 15, Z.VINO, "LEFT", w - 20)
	v.t:SetText("Para vos")
	v.med = Z.objeto(v, 9, 28, 42)
	v.act = en(v, 58, 31, 16, Z.TINTA, "LEFT", w - 66, 2)
	v.d = en(v, 10, 72, 11, Z.TINTA, "LEFT", w - 20, 3)
	v:SetScript("OnClick", function(self)
		if not self.prof then return end
		Z.sonar("elegir")
		L.VerProfesion(self.prof, 3)
	end)
	v:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(self.act:GetText())
		G.CL(self.largo, 1, 1, 1, true)
		if self.ruta then G.CL(self.ruta, 1, 1, 1, true) G.CL("Clic para ver la ruta de " .. self.prof .. ".", 0.3, 1, 0.3, true) end
		GameTooltip:Show()
	end)
	v:SetScript("OnLeave", function() GameTooltip:Hide() end)
	g.vos = v
	local o = Z.marco(g, D + w + 8, 62, w, ALTO_PARA, "FFF3D0", 0.5, nil, "Button")
	o.t = en(o, 10, 7, 15, Z.VINO, "LEFT", w - 20)
	o.med = {}
	for k = 1, 4 do o.med[k] = Z.medallon(o, 9 + (k - 1) * 49, 28, 42, "Frame") end
	o.n = en(o, 58, 31, 15, Z.TINTA, "LEFT", w - 66)
	o.r = en(o, 58, 50, 11, Z.SUAVE, "LEFT", w - 66, 2)
	o.d = en(o, 10, 80, 11, Z.SUAVE, "LEFT", w - 20, 2)
	local function parte(k)
		return function()
			if p.parte == k then return end
			Z.sonar("hoja")
			p.parte = k
			p.barra2.n = 1
			L.Refrescar()
		end
	end
	o:SetScript("OnClick", function(self) if self.hay then parte(3)() end end)
	Z.ayuda(o, "Para qué sirve", "Las recetas que lo llevan, de todas las profesiones. Clic para verlas.")
	-- los dos se tocan: se encienden al apuntarlos, sin tapar su borde
	for _, q in ipairs({ v, o }) do
		local l = Z.luz(q, true, 0.45)
		l:ClearAllPoints()
		l:SetPoint("TOPLEFT", 4, -4)
		l:SetPoint("BOTTOMRIGHT", -4, 4)
	end
	g.otros = o
	g.cajas = { Z.caja(g, D, 110, 145, "Comprarlo"), Z.caja(g, D + 152.5, 110, 145, "Venderlo"), Z.caja(g, D + 305, 110, 145, "Al vendedor") }
	for k, t in ipairs({ { "Comprarlo hoy", "El precio de tu último escaneo, exactamente el mismo que muestra Auctionator. Si todavía no escaneaste, uno de referencia." }, { "Venderlo en la subasta", "Lo que te queda por cada uno, ya sin la comisión de la subasta ni el depósito. Uso el precio más prudente." }, { "Un vendedor te paga", "Lo que paga cualquier vendedor del juego, siempre igual." } }) do
		g.cajas[k]:EnableMouse(true)
		g.cajas[k]:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			G.CT(t[1])
			G.CL(t[2], 1, 1, 1, true)
			if self.dice then G.CL(self.dice, 1, 0.82, 0, true) end
			GameTooltip:Show()
		end)
		g.cajas[k]:SetScript("OnLeave", function() GameTooltip:Hide() end)
	end
	-- lo que se liga al agarrarlo no pasa por la subasta: una frase, en vez de dos casilleros vacíos
	g.liga = Z.caja(g, D, 110, 297.5, "Se liga a vos")
	g.liga.v:SetText("No se compra ni se vende en la subasta.")
	g.tit = en(g, D, 0, 16, Z.VINO, "LEFT", 270)
	g.raya = Z.raya(g, "6A4418", D, 0, H)
	-- las otras hojas de la ficha: fabricarlo y las recetas que lo llevan
	g.partes = { Z.pasar(g, D + H - 150, 0, 150, "Volver a la ficha", true, parte(1)), boton(g, D + H - 110, 0, 110, 22, "Fabricarlo", nil, parte(2), 12), o }
	Z.ayuda(g.partes[2], "Fabricarlo", "Qué materiales lleva y si conviene fabricarlo.")
	g.r = {}
	for k = 1, 8 do
		local f = renglon(g, k, D, 190 + (k - 1) * 47, H, 46)
		f.icono = Z.icono(f, 30, 6, 6)
		f.n = en(f, 44, 3, 13, Z.TINTA, "LEFT", 296)
		f.d = en(f, 44, 18, 11, Z.SUAVE, "LEFT", 296, 2)
		f.v = en(f, 344, 5, 13, Z.TINTA, "RIGHT", 98)
		f.c = Z.etiqueta(f, 342, 22, 100, 17, 11, nil, "RIGHT")
		f.c:EnableMouse(false)
		f.ir = Z.botonIr(f, 262, 22)
		-- en los pasos de una misión, los botones van a la derecha
		f.ir2, f.ir3 = Z.botonIr(f, 362, 14), Z.botonIr(f, 276, 14)
		f.signo = Z.poner(Z.imagen(f, nil, "ARTWORK"), 10, 8, 22, 22)
		f:SetScript("OnClick", function(self)
			if self.serie then
				p.serie = self.serie
				L.Refrescar()
			elseif self.rec then
				p.elegido, p.receta = self.rec.id > 0 and self.rec.id or -self.rec.rid, self.rec.rid
				L.Refrescar()
			elseif self.va then
				parte(2)()
			end
		end)
		g.r[k] = f
	end
	p.barra2 = Z.bajar(p, D + H + 4, 190, 328, function() L.Refrescar() end)
	-- fabricarlo
	local h = CreateFrame("Frame", nil, g)
	h:SetPoint("TOPLEFT", D, -190)
	h:SetSize(H, 311)
	g.hacer = h
	h.ver = Z.etiqueta(h, 0, 0, 222, 22, 12)
	h.sube = Z.etiqueta(h, 228, 0, 100, 22, 12)
	h.punto = en(h, 334, 0, 11, Z.TINTA, "LEFT", 116, 2)
	h.como = en(h, 0, 29, 12, Z.TINTA, "LEFT", H, 2)
	h.quien = Z.instructor(h, 0, 28, H, 46)
	-- la tabla baja cuando arriba está la placa de quien lo enseña
	h.cab = CreateFrame("Frame", nil, h)
	h.cab:SetSize(H, 20)
	for _, c in ipairs({ { "Material", 34, 200, "LEFT" }, { "Lleva", 240, 60, "CENTER" }, { "Tenés", 304, 60, "CENTER" }, { "Te faltan", 372, 74, "CENTER" } }) do en(h.cab, c[2], 0, 12, Z.VINO, c[4], c[3]):SetText(c[1]) end
	Z.raya(h.cab, "6A4418", 0, 15, H)
	h.m = {}
	for k = 1, 7 do
		local f = renglon(h, k, 0, 80 + (k - 1) * 23, H, 22)
		f.icono = Z.icono(f, 17, 6, 2)
		f.n = en(f, 30, 4, 12, Z.TINTA, "LEFT", 206)
		f.a, f.b, f.c = en(f, 240, 4, 13, Z.TINTA, "CENTER", 60), en(f, 304, 4, 13, Z.TINTA, "CENTER", 60), en(f, 372, 4, 13, Z.TINTA, "CENTER", 74)
		f:SetScript("OnClick", function(self)
			p.elegido, p.receta = self.id, nil
			L.Refrescar()
		end)
		h.m[k] = f
	end
	h.cuenta = Z.marco(h, 0, 244, H, 66, "BFD890", 0.5, "5E8A3A")
	h.t1 = en(h.cuenta, 10, 7, 13, Z.VERDE, "LEFT", H - 20)
	h.t2 = en(h.cuenta, 10, 25, 12, Z.TINTA, "LEFT", H - 20, 2)
	p.sinFicha = en(p, D, 200, 15, Z.SUAVE, "CENTER", H, 3)
	p.sinFicha:SetText("Elegí un objeto de la lista o escribí su nombre arriba.")
	Z.rueda(p, p.barra, p.barra2)
end

-- Todo lo que se sabe de un objeto, en una sola frase: lo mismo que dice Bolsas y banco y el cartel del juego.
-- qué hacer si te toca uno que no te sirve
local function sobra(id, hoy, npc)
	local c = G.Vende(id) and G.CobraNPC(id)
	if c and c < hoy * 0.95 then return "Un vendedor lo vende a " .. G.Plata(c) .. ": no lo compres en la subasta." end
	return hoy * 0.95 > npc + 0.5 and "Si conseguís uno, vendelo en la subasta." or npc > 0 and "Si conseguís uno, vendelo a un vendedor." or hoy > 0 and "En la subasta casi no vale nada." or ""
end
-- "Es para anillo 2." Una pieza que va en dos espacios puede sumar distinto en cada uno, porque reemplaza a otra: se dicen los dos, como los muestra Mi personaje
local function esPara(id, v, cuanto)
	local E, vacio = G.R.equipo, v.vacio and ", que tenés vacío" or ""
	for _, r in ipairs(G.RANURAS) do
		for _, x in ipairs(r ~= v.ranura and E.por[r] or {}) do
			local otro = x.p.id == id and G.CuantoDe(x)
			if otro and otro ~= cuanto then return "Para " .. G.NombreRanura[v.ranura]:lower() .. vacio .. ": " .. cuanto:lower() .. ". Para " .. G.NombreRanura[r]:lower() .. ": " .. otro:lower() .. ". Mirá la comparación en Mi personaje." end
		end
	end
	return "Es para " .. G.NombreRanura[v.ranura]:lower() .. vacio .. ". Mirá la comparación en Mi personaje."
end
local function decision(id, q, r)
	local R = G.R
	local o = R.porId[id]
	if o then return o.act, Z.COLOR[o.act], o.why, o end
	local cajon = G.Cajones.Texto(id)
	if cajon then return "No tenés", "6A6A6A", cajon end
	if not q then
		local z = id > 0 and G.Pieza(id)
		if r then return r.sabida and "Ya la sabés" or "Te falta", r.sabida and "2F8A36" or "B0241A", VEREDICTO[r.ver][1] .. "." end
		if z then
			local m -- un anillo o un abalorio va en dos huecos: vale donde más mejora
			for _, r_ in ipairs(G.RANURAS) do
				for _, x in ipairs(R.equipo and R.equipo.por[r_] or {}) do if x.p.id == id and (not m or x.suma > m.suma) then m = x end end
			end
			-- la cuenta de Mazmorras y del cartel del juego, con el hueco donde más mejora
			local v = z.req <= R.P.nivel and G.Mazmorras.Mejora(id) or nil
			if v and (v.ranura ~= (m and m.ranura) or not v.chica) then
				local m_ = v
				for _, x in ipairs(R.equipo and R.equipo.por[v.ranura] or {}) do if x.p.id == id then m_ = x end end
				if m or m_ ~= v then
					local cuanto, color = G.CuantoDe(v)
					if cuanto == "Casi igual" then return cuanto, color, "Para " .. G.NombreRanura[v.ranura]:lower() .. " la diferencia es mínima: conservá lo que llevás." end
					return cuanto, color, esPara(id, v, cuanto)
				end
			end
			if m and m.casi and not m.tuya then return "Casi igual", "6A6A6A", "Para " .. G.NombreRanura[m.ranura]:lower() .. " la diferencia es mínima: conservá lo que llevás." end
			if m then -- con las mismas palabras que en Mi personaje
				local cuanto, color = G.CuantoDe(m)
				return cuanto, color, esPara(id, m, cuanto)
			end
			for _, L_ in pairs(R.equipo and R.equipo.efecto or {}) do
				for _, m in ipairs(L_) do if m.p.id == id then return "Efecto especial", "2A6CB8", "Vale por su efecto. " .. (G.Efecto[id] or "") end end
			end
			for _, r_ in ipairs(G.RANURAS) do
				for _, m in ipairs(R.equipo and R.equipo.luego[r_] or {}) do
					if m.p.id == id and m.desde then return "Más adelante", "7E44B8", (z.req > R.P.nivel and "Pide nivel " .. z.req or "Ya la podés usar") .. ", pero conseguirla es para el nivel " .. m.desde .. ". Para " .. G.NombreRanura[r_]:lower() .. ": " .. G.FraseDe(m, "la que llevás"):lower() .. ". Miralo en Mi personaje." end
					if m.p.id == id then return "Más adelante", "7E44B8", "Pide nivel " .. z.req .. " y tenés " .. R.P.nivel .. ". Para " .. G.NombreRanura[r_]:lower() .. ": " .. G.FraseDe(m, "la que llevás"):lower() .. ". Miralo en Mi personaje." end
				end
			end
			if G.ParaQuien[id] then return "Efecto especial", "6A6A6A", (z.req > R.P.nivel and "Pide nivel " .. z.req .. ". " or "") .. (G.Efecto[id] or "") end
			local _, clase = UnitClass("player")
			local hoy, npc, _, sabe = z.liga ~= "P" and G.PrecioDe(id) or 0, G.Juego.Suelto(id)
			local usa = not G.Juego.OtraClase(id) and (not G.Clases[clase] or G.PuedeUsar(z, G.Clases[clase], clase, math.max(z.req, R.P.nivel)))
			-- no está entre lo que aconseja Mi personaje: se dice igual cuánto cambia, contra lo que llevás hoy
			local suma, hueco = G.ValorPieza(id, nil, nil, true)
			if usa and suma and (z.req > R.P.nivel or suma > 0.5) then
				local antes, pide = R.equipo.puesto[hueco], z.req > R.P.nivel and "Pide nivel " .. z.req .. " y tenés " .. R.P.nivel .. ". " or ""
				local cuanto, color = G.CuantoDe({ suma = suma, ranura = hueco, p = z, vacio = not (antes and antes.id) })
				local para = "ara " .. G.NombreRanura[hueco]:lower()
				if suma <= 0.5 then return "Más adelante", "7E44B8", pide .. "P" .. para .. ", no mejora lo que llevás hoy." end
				if cuanto == "Casi igual" then cuanto = "la diferencia es mínima" end
				if pide ~= "" then return "Más adelante", "7E44B8", pide .. "P" .. para .. ", contra lo que llevás hoy: " .. cuanto:lower() .. "." end
				if cuanto == "la diferencia es mínima" then return "Casi igual", "6A6A6A", "P" .. para .. " la diferencia es mínima: conservá lo que llevás." .. (hoy + npc > 0 and sabe and " " .. sobra(id, hoy, npc) or "") end
				local desde = R.equipo.desde[id]
				if desde then return "Más adelante", "7E44B8", "Ya la podés usar, pero conseguirla es para el nivel " .. desde .. ". P" .. para .. ": " .. cuanto:lower() .. "." end
				return cuanto, color, "Es p" .. para .. ". No está en Mi personaje porque hay otras que te mejoran más o porque es difícil de conseguir."
			end
			local arma = R.equipo and R.equipo.puesto[16]
			if usa and not suma and z.req > R.P.nivel and arma and arma.pieza and arma.pieza.hueco == 16 then return "Más adelante", "7E44B8", "Pide nivel " .. z.req .. " y tenés " .. R.P.nivel .. ". Hoy usás un arma de dos manos: con esta tendrías que cambiar de forma de pelear." end
			return "Equipo", "6A6A6A", (not usa and "Tu clase no lo puede usar." or z.req > R.P.nivel and "Pide nivel " .. z.req .. "." or "No mejora lo que llevás equipado.")
				.. ((not usa or z.req <= R.P.nivel) and sabe and hoy + npc > 0 and " " .. sobra(id, hoy, npc) or "")
		end
		if id > 0 then
			local hoy, npc, _, sabe = G.PrecioDe(id), G.Juego.Suelto(id)
			if not sabe then return "No tenés", "6A6A6A", "Tus profesiones no lo usan. El juego todavía está cargando sus datos." end
			if hoy > 0 or npc > 0 then return "No tenés", "6A6A6A", "Tus profesiones no lo usan. " .. sobra(id, hoy, npc) end
		end
		return "Sin datos", "6A6A6A", "No tengo información de este objeto."
	end
	if q.of > 0 then return "Oferta", "1F8080", "Hoy está mucho más barato que lo normal. " .. (G.Ventas.Acierto().confio and "Comprado a este precio y revendido, ganás unos " .. G.Plata(q.gn) .. " por cada uno. No pagues más de " .. G.Plata(q.mx) .. "." or "Estoy probando si estas ofertas vuelven a su precio: todavía no lo compres para revender.") end
	if (q.poco or 0) > 0 and q.ut == "" then return "No tenés", "6A6A6A", "Hoy está más barato que lo normal, pero revenderlo deja muy poco: unos " .. G.Plata(q.poco) .. " por cada uno. No vale la pena comprarlo para eso." end
	if q.ut ~= "" then return "Para profesiones", Z.COLOR["Para profesiones"], "No tenés. Te sirve para subir " .. q.ut .. ". " .. select(3, senal(q)) end
	return "No tenés", "6A6A6A", (select(3, senal(q)))
end

G.Decision = decision

-- ---- para qué sirve: qué da lo que se fabrica con un objeto
local COMIDA
local SINTILDE = { str = "Fuerza", agi = "Agilidad", sta = "Aguante", int = "Intelecto", spi = "Espíritu" }
-- lo que dice el juego en "Uso:", si ya lo cargó
local function delJuego(hechizo)
	local t = hechizo and C_Spell and C_Spell.GetSpellDescription and G.Juego.visible(C_Spell.GetSpellDescription(hechizo))
	if type(t) == "string" and t:gsub("%s", "") ~= "" then return (t:gsub("%s+", " ")) end
	if hechizo and C_Spell and C_Spell.RequestLoadSpellData then pcall(C_Spell.RequestLoadSpellData, hechizo) end
end
-- devuelve lo corto, para el renglón, y lo largo, para el cartel
function G.QueDa(r)
	if r.id <= 0 then local t = delJuego(r.rid) return t or "Es un encantamiento.", t end
	if not COMIDA then
		COMIDA = {}
		for _, s in ipairs(G.Comidas) do
			local id, _, _, da, min, bebe = strsplit(";", s)
			local t = {}
			for k, v in da:gmatch("(%a[%a]*5?)(%d+)") do t[#t + 1] = "+" .. v .. " " .. (SINTILDE[k] or G.NombreNumero[k == "mp" and "mp5" or k] or k) end
			if #t > 0 then COMIDA[tonumber(id)] = (bebe == "B" and "Bebida: " or "Comida: ") .. table.concat(t, " y ") .. ", " .. min .. " min." end
		end
	end
	if COMIDA[r.id] then return COMIDA[r.id] end
	local p = G.Pieza(r.id)
	if p then
		local c = G.Mazmorras.ComoSeUsa(p)
		return (c ~= "" and c or "Equipo") .. ". Pide nivel " .. p.req .. "."
	end
	local ok, _, hechizo = pcall(C_Item.GetItemSpell or function() end, r.id)
	local t = ok and delJuego(G.Juego.visible(hechizo)) or nil
	if t then return t, t end
	local s = G.Consumo[r.id]
	if s then
		local tipo, _, cura = strsplit(";", s)
		if tipo == "v" or tipo == "m" or tipo == "c" then return (cura ~= "" and "Devuelve cerca de " .. cura or "Devuelve") .. (tipo == "v" and (cura ~= "" and " de" or "") .. " vida." or tipo == "m" and (cura ~= "" and " de" or "") .. " maná." or (cura ~= "" and " de" or "") .. " vida y maná.") end
		if tipo == "b" then return "Venda" .. (cura ~= "" and ": cura cerca de " .. cura or "") .. "." end
		if tipo == "f" or tipo == "k" or tipo == "h" then return "Mejora tu arma por un rato." end
		if tipo == "p" then return "Ayuda a pescar." end
		if tipo == "e" then return "Mejora tus números por un rato." end
	end
	if r.hace == 1 then return "Es material para otras recetas." end
	return ""
end
-- ---- lo que hace un objeto al usarlo, para ponerlo en grande: { corto, largo, tiempo, icono, dato }. Nada, si no se usa.
-- El texto sale del juego; si dice una sola cosa con un solo número ("Aumenta la Fuerza 8 p. durante 2 min."), queda "+8 de Fuerza".
local DATOS = { { "fuerza", "str", "Fuerza", "Spell_Nature_Strength" }, { "agilidad", "agi", "Agilidad", "Spell_Holy_BlessingOfAgility" }, { "aguante", "sta", "Aguante", "Spell_Nature_UnyeildingStamina" }, { "intelecto", "int", "Intelecto", "Spell_Holy_MagicalSentry" },
	{ "espíritu", "spi", "Espíritu", "Spell_Holy_DivineSpirit" }, { "poder de ataque", "ap", "Poder de ataque", "Ability_Warrior_BattleShout" }, { "armadura", "armor", "Armadura", "Spell_Holy_DevotionAura" } }
local UNIDAD = { min = " min", h = " h", s = " s" }
local function achicar(t)
	t = t:gsub("\194\160", " ")
	local n, u = t:match("durante (%d+) ?(%a+)")
	u = u and (UNIDAD[u] or UNIDAD[u:sub(1, 3)] or UNIDAD[u:sub(1, 1)])
	local tiempo = u and n .. u or nil
	local solo = t:gsub(" ?durante %d+ ?%a+", "")
	local b, dato, cuantos = solo:lower(), nil, 0
	for _, d in ipairs(DATOS) do if b:find(d[1], 1, true) then dato, cuantos = d, cuantos + 1 end end
	local num, otro = b:match("(%d[%d%.]*)"), select(2, b:gsub("%d[%d%.]*", ""))
	num = num and num:gsub("%.$", "")
	if cuantos == 1 and otro == 1 and b:find("aument") then return "+" .. num .. " de " .. dato[3], tiempo, dato end
	local x, y = b:match("(%d+) a (%d+)")
	local cura = b:find("^%s*restaura") or b:find("^%s*cura") or b:find("^%s*devuelve") or b:find("^%s*recupera")
	local vida, mana = b:find("salud", 1, true) or b:find("vida", 1, true), b:find("maná", 1, true)
	if cura and (x and otro == 2 or otro == 1) and (vida ~= nil) ~= (mana ~= nil) then return "+" .. (x and x .. " a " .. y or num) .. (mana and " de maná" or " de vida"), tiempo, nil, mana and "Spell_Magic_ManaGain" or "Spell_Holy_Heal" end
	return nil, tiempo, cuantos == 1 and dato or nil
end
function G.AlUsar(id)
	if id < 0 then
		local t = delJuego(-id)
		if t then return { largo = t, tiempo = nil } end
		return
	end
	G.QueDa({ id = id, hace = 0 }) -- arma la tabla de comidas la primera vez
	local ok, _, hechizo = pcall(C_Item.GetItemSpell or function() end, id)
	hechizo = ok and G.Juego.visible(hechizo) or nil
	local c, t = COMIDA[id], delJuego(hechizo)
	if c then
		local que, n = c:match("^%a+: (.-), (%d+) min%.$")
		for _, d in ipairs(DATOS) do if que and que:find(d[3], 1, true) then return { corto = que:gsub("(%d) ", "%1 de "), largo = t or c, tiempo = n .. " min", icono = d[4], dato = d } end end
		return { corto = que, largo = t or c, tiempo = n and n .. " min" }
	end
	if t then
		local corto, tiempo, dato, icono = achicar(t)
		return { corto = corto, largo = t, tiempo = tiempo, dato = dato, icono = icono or dato and dato[4], hechizo = hechizo }
	end
	-- mientras el juego no lo cargó: lo que sé de los consumibles
	local s = G.Consumo[id] and G.Consumo[id]:sub(1, 1) ~= ";" and G.QueDa({ id = id })
	if s and s ~= "" then return { largo = s, corto = #s < 26 and s:gsub("%.$", "") or nil } end
end
-- Para vos, de algo que no tenés: si te sirve usarlo y por qué. Con las mismas cuentas que Bolsas y banco usa para lo que sí tenés
local function meSirve(id, a)
	local J, P = G.Juego, G.R.P
	local no = J.Consumo(id, P)
	local pide = tonumber((select(2, strsplit(";", G.Consumo[id] or ";;")))) or 0
	if no then return pide > P.nivel and "Más adelante" or "No te hace falta", pide > P.nivel and "7E44B8" or "6A6A6A", no end
	local dato = a and a.dato
	if dato then
		local rama = G.MiRama()
		local vale = rama and (rama.peso[dato[2]] or 0) or 0
		if vale <= 0 then return "No te hace falta", "6A6A6A", "Da " .. dato[3] .. ", y a tu personaje casi no le suma." end
		return "Te sirve", "2F8A36", "Tu personaje aprovecha " .. dato[3] .. ". " .. (J.ParaQue(id) or "Guardalo para un combate difícil."), dato[4]
	end
	local s = J.ParaQue(id)
	if s then return "Te sirve", "2F8A36", s end
end

-- Todas las recetas que llevan un objeto: primero las que sabés, después las de tus profesiones y al final las demás.
local LLEVAN
local function usosDe(id)
	local L, ya = {}, {}
	for _, x in ipairs(G.R.C) do
		for _, m in ipairs(x.mats) do if m[1] == id then L[#L + 1], ya[x.rid] = { r = x, n = m[2], mia = true }, true break end end
	end
	if not LLEVAN then
		LLEVAN = {}
		for _, r in ipairs(G.Base.rec) do
			for _, m in ipairs(r.mats) do
				LLEVAN[m[1]] = LLEVAN[m[1]] or {}
				table.insert(LLEVAN[m[1]], { r = r, n = m[2] })
			end
		end
	end
	for _, u in ipairs(LLEVAN[id] or {}) do
		if not ya[u.r.rid] then L[#L + 1], ya[u.r.rid] = u, true end
	end
	return G.Motor.ordenar(L, function(a, b)
		local x, y = a.mia and (a.r.sabida and 1 or 2) or 3, b.mia and (b.r.sabida and 1 or 2) or 3
		if x ~= y then return x < y end
		if a.r.p ~= b.r.p then return Z.antes(a.r.p, b.r.p) end
		if a.r.learn ~= b.r.learn then return a.r.learn < b.r.learn end
		return a.r.rid < b.r.rid
	end)
end
G.UsosDe = usosDe

local function ficha(p)
	local g, R, id = p.ficha, G.R, p.elegido
	g:SetShown(id ~= nil)
	p.sinFicha:SetShown(id == nil)
	if not id then return p.barra2.ajustar(0, 1) end
	g.id = id
	local q, z = id > 0 and R.pr(id) or nil, id > 0 and G.Pieza(id) or nil
	local r = recetaDe(id, p.receta)
	if r and r.id > 0 then q = q or R.pr(r.id) end
	local act, col, why, o = decision(id, q, r)
	g.marco.id, g.marco.hechizo, g.marco.nombre = id > 0 and id or nil, id < 0 and -id or nil, nil
	g.icono:SetTexture(icono(id, r and r.rid))
	Z.nombre(g.nombre, id < 0 and r and r.es or G.Con(o and o.nombre or q and q.nombre or z and z.nombre or G.Juego.Ficha(id) or "Objeto " .. id, id), 19, true, 12, 11)
	Z.calidad(g.nombre, id, o and o.calidad, Z.VINO)
	g.porque:SetShown(id > 0 and (o ~= nil or q ~= nil))
	local bolsas, banco = 0, 0
	for _, x in ipairs(R.items) do if x.id == id then bolsas, banco = bolsas + x.bolsas, banco + x.banco end end
	for k, n in ipairs({ bolsas, banco }) do
		g.donde[k].i:SetShown(bolsas + banco > 0)
		g.donde[k].t:SetShown(bolsas + banco > 0)
	end
	g.donde.Poner(bolsas, banco)
	g.nunca:SetShown(id > 0 and bolsas + banco > 0)
	g.nunca:refrescar()
	local hoy = o and o.exacto or q and q.F or id > 0 and not (z and z.liga == "P") and G.PrecioDe(id) or 0
	local liga = z and z.liga == "P" or not z and id > 0 and hoy <= 0 and G.Juego.SeLiga(id) or false
	g.liga:SetShown(liga)
	local npcSuelto, normal, sabe = 0, q and q.G or 0, true
	if id > 0 and not q then npcSuelto, normal, sabe = G.Juego.Suelto(id) end
	local neto = o and o.neto or q and q.ne or hoy * 0.95
	g.cajas[1].a:SetText(R.dias and "Comprarlo" or "Comprarlo, de referencia")
	g.cajas[1].v:SetText(hoy > 0 and G.Plata(hoy) or R.dias and "no hay" or "no sé")
	g.cajas[1].dice = normal > 0 and "Lo normal: " .. G.Plata(normal) .. "." .. (q and " " .. (select(3, senal(q))) or "") or nil
	g.cajas[2].v:SetText(hoy > 0 and neto > 0 and G.Plata(neto) or "no sé")
	local npc = o and o.npc or q and q.vp or npcSuelto
	g.cajas[3].v:SetText(npc > 0 and G.Plata(npc) or sabe and "nada" or "cargando")
	-- la piedra de hogar y lo que se le parece: no se compra, no se vende y nadie lo suelta. Los casilleros vacíos no dicen nada
	local propio = id == 6948
	-- las tres partes
	local usos = id > 0 and usosDe(id) or {}
	local caminos = id > 0 and G.Caminos(id) or {}
	for k = #caminos, 1, -1 do -- debajo del botín al azar, de qué criaturas la vieron salir
		if caminos[k].tipo == "Botín al azar" then
			local vistos, otros = G.Origenes.QuienSolto(id)
			local c = caminos[k]
			local niv = c.d:match("nivel %d+ a %d+") or c.d:match("nivel %d+")
			c.d = "Es pura suerte, de criaturas de " .. (niv or "nivel parecido") .. ". " .. (#vistos == 0 and "Nadie anotó todavía de quién salió." or "Salió de estas (veces, de cuántas contadas)" .. (otros > 0 and " y " .. otros .. " más:" or ":"))
			for j, x in ipairs(vistos) do table.insert(caminos, k + j, x) end
			break
		end
	end
	-- la misión que se abre con todos sus pasos: la que se tocó o, si no, la primera. Las otras quedan en un renglón.
	local abierta
	for k, c in ipairs(caminos) do if c.mision and c.tipo == "Misión" and (c.mision == p.serie or not abierta) then abierta = k end end
	for k = #caminos, 1, -1 do
		local c = caminos[k]
		local s = c.mision and c.tipo == "Misión" and G.Misiones.De(c.mision)
		if s and #s.pasos == 1 then c.paso = s.pasos[1]
		elseif s then
			c.s = s
			if k == abierta then
				c.abierta = true
				for j, x in ipairs(s.pasos) do table.insert(caminos, k + j, { tipo = "Paso", paso = x, t = x.n .. ". " .. x.p.nombre, d = "" }) end
			end
		end
	end
	local parte = p.parte
	if parte == 2 and not r then parte = 1 end
	if id < 0 and parte == 1 then parte = 2 end
	-- de arriba abajo: qué hace, para quién, cuánto vale y cómo se consigue. En las otras dos hojas quedan los precios y la lista entera.
	-- Un encantamiento no tiene precio ni se consigue: qué hace y cómo se hace
	local usa, y = G.AlUsar(id), 62
	if parte ~= 1 and id > 0 then usa = nil end
	local a = g.usar
	a:SetShown(usa ~= nil)
	if usa then
		local corto = usa.corto
		a.t:SetText(id < 0 and "Qué hace" or "Al usarlo")
		a.v:SetText(corto or "")
		a.l:SetText(not corto and usa.largo or "")
		for _, t in ipairs({ a.v, a.l }) do
			t.ancho = usa.tiempo and H - 180 or H - 92
			t:SetWidth(t.ancho)
		end
		if not corto then Z.mejor(a.l, usa.largo, usa.largo:match("^(.-%.) "), (usa.largo:sub(1, 90):match("^(.*) ") or usa.largo:sub(1, 90)) .. "…") end
		a.reloj:SetShown(usa.tiempo ~= nil)
		a.dura:SetText(usa.tiempo or "")
		a.med:Poner(usa.icono and "Interface\\Icons\\" .. usa.icono or usa.hechizo and C_Spell.GetSpellTexture(usa.hechizo) or icono(id, r and r.rid))
		a:Explicar(id < 0 and "Qué hace" or "Al usarlo", usa.largo)
		y = y + ALTO_USO + 6
	end
	-- para vos: el mismo consejo de Bolsas y banco; de lo que no tenés, si te serviría
	local cara, v = parte == 1, g.vos
	local ruta = id > 0 and G.EnRuta(id)
	local uso = ruta and not ruta.hace and ruta or nil
	v:SetShown(cara)
	g.otros:SetShown(cara)
	g.act:SetShown(not cara)
	g.act:Poner(act, col)
	g.no:SetShown(cara and bolsas + banco == 0)
	v.prof, v.ruta = uso and uso.p, nil
	if uso then
		local e, z = uso.paso, uso.r
		local donde = z.sabida and " Ya sabés la receta." or (z.scroll or 0) > 0 and R.hay(z.scroll) > 0 and " Tenés la receta: aprendela." or " Te falta la receta."
		v.ruta = z.es .. ", de " .. e.a .. " a " .. e.b .. ": pide unos " .. uso.pide .. (uso.falta <= 0 and ((uso.funde or 0) > 0 and ". Fundí " .. uso.funde .. " con tu mena." or " y ya los tenés.") or " y te faltan " .. uso.falta .. ".") .. donde
	end
	if cara then
		local dibujo
		if not o and uso and (act == "No tenés" or act == "Para profesiones") then act, col, why, dibujo = "Para subir " .. uso.p, Z.COLOR["Para profesiones"], v.ruta, G.IconoProf[uso.p]
		elseif act == "No tenés" then
			local a1, c1, w1, d1 = meSirve(id, usa)
			if a1 then act, col, why, dibujo = a1, c1, w1, d1
			elseif q and q.F > 0 then
				local n, c = senal(q)
				act, col = (n == "Normal" or n == "Inflado") and "Precio " .. n:lower() or n, c
			else act = "No te hace falta" end
		elseif uso then dibujo = G.IconoProf[uso.p] end
		v.med:Poner(dibujo and "Interface\\Icons\\" .. dibujo or icono(id, r and r.rid))
		v.act:SetText(act)
		v.act:SetTextColor(Z.hex(col))
		v.largo = why
		-- si nadie lo usa para fabricar, la tuya ocupa todo el ancho
		local w, alto = #usos > 0 and (H - 8) / 2 or H, #usos > 0 and ALTO_PARA or ALTO_PARA - 13
		v:SetSize(w, alto)
		for t, resta in pairs({ [v.act] = 66, [v.d] = 20 }) do
			t.ancho = w - resta
			t:SetWidth(w - resta)
		end
		v.act:ClearAllPoints()
		v.act:SetPoint("LEFT", v, "TOPLEFT", 58, -49)
		-- lo que no entra queda en el cartel, con la primera frase entera si se puede
		local corta = why:sub(1, #usos > 0 and 96 or 190)
		Z.mejor(v.d, why, why:match("^(.-[^%d]%.) .*$"), (corta:match("^(.*) ") or corta):gsub("[%.;:,]$", "") .. "…")
		-- para los demás: una profesión en grande, o hasta cuatro en medallones con los puntos que piden
		local x, P_, por, ajenas, mias = g.otros, {}, {}, 0, 0
		for _, u in ipairs(usos) do
			if R.P.prof[u.r.p] then mias = mias + 1 else ajenas = ajenas + 1 end
		end
		for _, u in ipairs(usos) do
			local n = u.r.p
			if ajenas == 0 or not R.P.prof[n] then
				if not por[n] then
					por[n] = { p = n, n = 0, pide = u.r.learn, r = u.r }
					P_[#P_ + 1] = por[n]
				end
				local e = por[n]
				e.n = e.n + 1
				if u.r.learn < e.pide then e.pide, e.r = u.r.learn, u.r end
			end
		end
		table.sort(P_, function(m, n) if m.n ~= n.n then return m.n > n.n end return m.p < n.p end)
		x.t:SetText(ajenas == 0 and mias > 0 and "Para tus profesiones" or "Para otras profesiones")
		x.hay = #usos > 0
		for k, m in ipairs(x.med) do
			local e = P_[k]
			m:SetShown(e ~= nil)
			if e then m:Poner("Interface\\Icons\\" .. (G.IconoProf[e.p] or "INV_Misc_Book_09"), nil, e.pide > 0 and e.pide or nil) end
		end
		local uno = #P_ == 1 and P_[1] or nil
		x.n:SetText(uno and uno.p or "")
		x.r:SetText(uno and (uno.n == 1 and uno.r.es or uno.n .. " recetas") or "")
		x:SetShown(#P_ > 0)
		if uno then x.d:SetText(mias > 0 and ajenas > 0 and "Y " .. mias .. (mias == 1 and " receta de las tuyas." or " recetas de las tuyas.") or "")
		else
			local n = ajenas > 0 and ajenas or mias
			x.d:SetText(n .. " recetas" .. (#P_ > 4 and ", de " .. #P_ .. " profesiones." or ".") .. (mias > 0 and ajenas > 0 and "\nY " .. mias .. (mias == 1 and " de las tuyas." or " de las tuyas.") or ""))
		end
		v:SetPoint("TOPLEFT", D, -y)
		x:SetPoint("TOPLEFT", D + H / 2 + 4, -y)
		y = y + alto + 6
	end
	for k, c in ipairs(g.cajas) do
		c:SetShown(id > 0 and not propio and (k == 3 or not liga))
		c:SetPoint("TOPLEFT", D + (k - 1) * 152.5, -y)
	end
	g.liga:SetShown(id > 0 and liga and not propio)
	g.liga:SetPoint("TOPLEFT", D, -y)
	if id > 0 and not propio then y = y + 50 end
	g.tit:SetText(cara and "Cómo conseguirlo" or parte == 2 and "Fabricarlo" or #usos == 1 and "La receta que lo lleva" or "Las " .. #usos .. " recetas que lo llevan")
	g.tit:SetPoint("TOPLEFT", D, -(y + 1))
	g.raya:SetPoint("TOPLEFT", D, -(y + 22))
	g.partes[1]:SetShown(not cara and id > 0)
	g.partes[1]:SetPoint("TOPLEFT", D + H - 150, -(y - 3))
	g.partes[2]:SetShown(cara and r ~= nil)
	g.partes[2]:SetPoint("TOPLEFT", D + H - 110, -(y - 2))
	y = y + 26
	g.hacer:SetShown(parte == 2)
	g.hacer:SetPoint("TOPLEFT", D, -y)
	local T = parte == 1 and caminos or parte == 3 and usos or {}
	local entran = math.min(#g.r, math.floor((520 - y) / 47))
	p.barra2.Mover(y, entran * 47 - 1)
	for k, f in ipairs(g.r) do f:SetPoint("TOPLEFT", D, -(y + (k - 1) * 47)) end
	local desde = p.barra2.ajustar(#T, entran)
	for k, f in ipairs(g.r) do
		local e = k <= entran and T[desde + k] or nil
		f:SetShown(e ~= nil or (k == 1 and #T == 0 and parte ~= 2))
		-- en el mapa se marca con el mismo dibujo que en este renglón; una criatura, con el objeto que se le busca. Si falta la receta, el lugar es de quien la vende o la enseña
		local dibujo = e and parte == 1 and (e.tipo == "Fabricar" and e.ir and e.ir.src ~= "T" and "INV_Scroll_03" or e.tipo == "Fabricar" and G.IconoProf[e.ir and e.ir.p or ""] or e.tipo == "Juntar" and G.IconoProf[e.oficio or ""] or e.tipo ~= "Botín" and e.tipo ~= "Visto" and TIPO[e.tipo])
		local paso = e and parte == 1 and e.paso and G.Misiones.Paso(e.paso)
		local s = e and parte == 1 and e.s
		if s and e.abierta then e.lugar = G.Misiones.Recorrido(s, g.nombre:GetText()) end
		local maz = paso and paso.mazmorra and G.Mazmorras.De(paso.mazmorra)
		f.ir2:Llevar(paso and paso.lugar or nil)
		f.ir3:Llevar(nil, maz and function() L.VerMazmorra(maz, nil, "misiones", nil, e.paso.p.id) end or nil)
		f.signo:Hide()
		f.serie = nil
		f.ir:Llevar(e and parte == 1 and not paso and e.lugar or nil, e and parte == 1 and e.jefe and id or nil, dibujo and "Interface\\Icons\\" .. dibujo or e and C_Item.GetItemIconByID(id))
		f.d.ancho = f.ir:IsShown() and (e.jefe and 200 or 214) or 296 -- el botón va al lado del texto
		f.d:SetWidth(f.d.ancho)
		f.rec, f.va, f.id, f.hechizo, f.nombre, f.notas = nil, nil, nil, nil, nil, nil
		f:marcar(false)
		f.icono:SetShown(e ~= nil)
		f.n.ancho = paso and (maz and 206 or 300) or 296
		f.n:SetWidth(f.n.ancho)
		f.n:SetTextColor(Z.hex(paso and e.paso.estado == 5 and Z.SUAVE or Z.TINTA))
		if paso or s then
			f.icono:Hide()
			f.signo:Show()
			local est = paso and e.paso.estado or 3
			f.signo:SetTexture(est == 5 and "Interface\\RaidFrame\\ReadyCheck-Ready" or "Interface\\AddOns\\GrimorioDeOro\\Arte\\" .. (est == 2 and "MisionEntrega.tga" or est == 1 and "MisionFalta.tga" or "Mision.tga"))
			f.v:SetText(paso and "" or "gratis")
			f.c:SetShown(s and e.elegida or false)
			f.c:Poner("Te recomiendo", "2F8A36")
			f:marcar(s and e.elegida)
			if paso then
				f.d.ancho = maz and 206 or 310
				f.d:SetWidth(f.d.ancho)
				f.n:SetText(e.t)
				Z.cortar(f.n)
				Z.mejor(f.d, unpack(paso.textos))
				Z.cortar(f.d)
				f.nombre, f.notas = e.t, paso.notas
			else
				local n, en_ = #s.pasos, 0
				for _, x in ipairs(s.pasos) do if G.Misiones.Paso(x).mazmorra then en_ = en_ + 1 end end
				Z.mejor(f.n, "La conseguís con " .. n .. " misiones" .. (en_ == 0 and " seguidas" or en_ == 1 and ", una en mazmorra" or ", " .. en_ .. " en mazmorras"), "La conseguís con " .. n .. " misiones")
				local va = G.Misiones.Para(s) .. (s.hechas > 0 and "Hiciste " .. s.hechas .. " de " .. n .. "." or "No hiciste ninguna.")
				f.d.ancho = f.ir:IsShown() and 194 or 296
				f.d:SetWidth(f.d.ancho)
				Z.mejor(f.d, va .. (e.abierta and " Tocá Mapa para ver adónde ir." or " Tocala para ver los pasos."), va)
				f.nombre, f.notas = e.t, { e.d }
				if not e.abierta then f.serie = e.mision end
			end
		elseif e and parte == 1 then
			f.nombre, f.notas = e.t, { e.d, e.nota or e.elegida and (e.sobra and "" or "Te recomiendo esta. ") .. e.por or nil, e.tipo == "Fabricar" and r ~= nil and "Clic para ver los materiales." or nil }
			f.va = e.tipo == "Fabricar" and r ~= nil
			f.icono:SetTexture("Interface\\Icons\\" .. (e.tipo == "Fabricar" and G.IconoProf[e.ir and e.ir.p or e.t:match(" con (.+)$") or e.t:match("^Lo fabrica (.+)$") or ""] or e.tipo == "Juntar" and G.IconoProf[e.oficio or ""] or TIPO[e.tipo]))
			Z.mejor(f.n, e.t, (e.t:gsub('^Recompensa de "', 'Misión "')))
			Z.cortar(f.n)
			if e.cortos then Z.mejor(f.d, (e.elegida and e.por .. " " or "") .. e.d, e.d, unpack(e.cortos))
			else Z.mejor(f.d, (e.elegida and e.por .. " " or "") .. e.d, e.elegida and e.por .. " " .. (e.d:match("^.-[^%d]%.%f[%s]") or e.d) or nil, e.d, f.ir:IsShown() and (e.d:gsub(" %(%d[%d%., ]*%)", "")) or nil, f.ir:IsShown() and (e.d:gsub("^Te falta la receta: ", ""):gsub(" %(%d[%d%., ]*%)", "")) or nil, f.ir:IsShown() and (e.d:gsub(" cuando aparece: es raro%.", ". Es raro.")) or nil, f.ir:IsShown() and (e.d:gsub(" cuando aparece: es raro%.", ". Es raro."):gsub("Es una mazmorra: andá en grupo", "Andá en grupo")) or nil, G.Origenes.Corto(e.d)) end
			Z.cortar(f.d)
			f.v:SetText(e.precio and G.Plata(e.precio) or e.tipo == "Subasta" and "no hay" or e.tipo == "Visto" and e.n or "gratis")
			if e.tipo == "NPC" and not e.precio or e.tipo == "Todavía no" or e.tipo == "JcJ" or e.tipo == "Desencantar" or e.tipo == "Mercado negro" or e.tipo == "Evento" or e.tipo == "Ajeno" or e.tipo == "Botín al azar" or e.tipo == "Reputación" or e.tipo == "Fabricar" and not e.precio then f.v:SetText("") end
			f.c:SetShown(e.elegida or false)
			f.c:Poner(e.sobra and "Si querés más" or "Te recomiendo", e.sobra and "7A5A30" or "2F8A36")
			f:marcar(e.elegida)
		elseif e then
			local r, mia = e.r, e.mia
			f.rec, f.id, f.hechizo = (mia or r.id > 0) and r or nil, r.id, r.rid
			local da, largo = G.QueDa(r)
			local tengo = R.P.prof[r.p]
			f.notas = { mia and "Para vender: " .. VEREDICTO[r.ver][1]:lower() .. "." or nil, not r.sabida and (tengo and "Pide " .. r.p .. " " .. r.learn .. " y tenés " .. tengo[1] .. "." or "Para hacerlo hay que tener " .. r.p .. ".") or nil, f.rec and "Clic para ver más." or nil }
			for k = 3, 1, -1 do if f.notas[k] == nil then table.remove(f.notas, k) end end
			if largo and largo ~= "" and r.id <= 0 then table.insert(f.notas, 1, largo) end
			f.icono:SetTexture(Z.iconoReceta(r))
			f.n:SetText(r.es)
			Z.calidad(f.n, r.id)
			local a = r.p .. " " .. r.learn .. ". Lleva " .. e.n .. ". "
			Z.mejor(f.d, a .. da, #da > 60 and a .. (da:sub(1, 60):match("^(.*) ") or "") .. "..." or nil, a)
			f.v:SetText(not mia and "" or r.cost > 0 and G.Plata(r.ko > 0 and r.go or r.gb) or "no sé") -- la misma cuenta que decide si conviene
			f.c:Show()
			f.c:Poner(r.sabida and "Ya la sabés" or tengo and (r.learn > tengo[1] and "Falta nivel" or "Te falta") or "Otra profesión", r.sabida and "2F8A36" or tengo and "B0241A" or "6A6A6A")
		elseif k == 1 then
			f.icono:SetTexture("Interface\\Icons\\" .. (parte == 1 and propio and TIPO.NPC or TIPO.Ajeno))
			f.n:SetText(parte == 1 and (propio and "Te la da cualquier posadero" or "Origen desconocido") or "Ninguna receta lo lleva")
			f.d:SetText(parte == 1 and propio and "Hablá con uno y pedile que esa posada sea tu hogar: si la perdiste, te da otra gratis." or parte == 1 and "No figura en las bases de datos de WoW Forever que uso." or "No se usa para fabricar. El consejo de arriba tiene en cuenta lo demás.")
			f.v:SetText("")
			f.c:Hide()
		end
	end
	if parte ~= 2 then return end
	-- fabricarlo
	local h = g.hacer
	-- lo que la ruta usa para subir no se juzga por la ganancia
	local subir = r.enRuta and r.chance > 0 and r.ver ~= "Fabricar" and r.ver ~= "Al vendedor"
	h.ver:Poner(subir and "Sí, para subir " .. r.p or VEREDICTO[r.ver][1], subir and Z.COLOR["Para profesiones"] or VEREDICTO[r.ver][2])
	h.sube:Poner(Z.SUBE[r.color][1], Z.SUBE[r.color][2])
	h.punto:SetText(r.learn > r.s and "Todavía no podés aprenderla." or r.chance == 0 and "Ya no te da puntos." or "Sube " .. math.floor(r.chance * 100 + 0.5) .. "% de las veces.")
	local t = r.src == "D" and not r.favor and not r.sabida and G.Origenes.Receta(r) or r.texto
	-- quien la enseña o la vende, si se sabe dónde está, va en su placa; lo demás, en palabras
	local l = not (r.viaje and r.viaje.modo == "Subasta") and G.Marcas.Receta(r)
	if l and not l.quien then l = nil end
	h.quien:SetShown(l ~= nil and l ~= false)
	h.como:SetShown(not l)
	if l then
		local plata = (l.precio or 0) > 0 and "   " .. G.Plata(l.precio) or r.favor and "   Pide Favor" or ""
		h.quien.notas = { l.duda and "No estoy seguro de que la enseñe: es quien más sabe de esa profesión que conozco." or r.src == "T" and "Es quien enseña la receta." or r.viaje and r.viaje.porque or r.favor and "Vende la receta por Favor del mercader: te lo dan por entregar cajones arrebatados." or "Es quien vende la receta.", "Pide " .. r.p .. " " .. r.learn .. " y tenés " .. r.s .. "." }
		h.quien:Poner(r.src == "T" and G.IconoProf[r.p] or "INV_Scroll_03", G.AQuien(l), l.zona .. plata .. "   " .. Z.pideOficio(r.p, r.learn, r.s), l)
	end
	local baja, cada = l and 79 or 63, l and #r.M > 6 and 20 or 23
	h.cab:SetPoint("TOPLEFT", 0, -baja)
	for k, f in ipairs(h.m) do
		f:SetPoint("TOPLEFT", 0, -(baja + 17 + (k - 1) * cada))
		f:SetHeight(cada - 1)
		f:Alto(cada - 1, H)
	end
	h.como:SetText(r.sabida and "Ya sabés hacerlo (" .. r.p .. ")." or (r.viaje and r.viaje.porque or t:sub(1, 1):upper() .. t:sub(2) .. "." .. (r.src == "T" and r.precio > 0 and " Cuesta " .. G.Plata(r.precio) .. "." or "")):gsub("([^%.])$", "%1.") .. " Pide " .. r.p .. " " .. r.learn .. " y tenés " .. r.s .. ".")
	local tengo, faltaPlata, puede, fundir = true, 0, 99999, false
	for k, f in ipairs(h.m) do
		local m = r.M[k]
		f:SetShown(m ~= nil)
		if m then
			local x = m[1]
			f.id = x.id
			f.icono:SetTexture(C_Item.GetItemIconByID(x.id))
			f.n:SetText(x.nombre)
			Z.calidad(f.n, x.id)
			f.a:SetText(m[2])
			local hay = R.hay(x.id) -- lo que hay hecho; lo que se puede fundir se dice aparte
			f.b:SetText(hay)
			local falta = math.max(0, m[2] - x.tn)
			local funde = math.max(0, m[2] - hay) - falta
			puede = math.min(puede, math.floor(hay / m[2]))
			if funde > 0 then fundir = true end
			if falta > 0 then
				tengo = false
				faltaPlata = x.K > 0 and faltaPlata and faltaPlata + falta * x.K or nil
			end
			f.c:SetText(falta + funde > 0 and falta + funde or "nada")
			f.c:SetTextColor(Z.hex(falta + funde > 0 and "8F1A0A" or Z.VERDE))
			f.notas = { x.K > 0 and "Cada uno te cuesta " .. G.Plata(x.K) .. ". " .. (x.L == "Vendedor NPC" and "Te lo vende un vendedor" or x.L) .. "." or (R.dias and "Hoy no se puede comprar." or "No tengo su precio."), funde > 0 and "Con tu mena podés fundir " .. funde .. "." or "Clic para ver dónde conseguirlo." }
		end
	end
	h.t1:SetText(tengo and fundir and "Tenés mena para lo que falta: fundila primero." or tengo and "Tenés todo para hacer " .. (puede > 1 and "hasta " .. puede or "uno") .. "." or faltaPlata and "Te faltan materiales por " .. G.Plata(faltaPlata) .. "." or (R.dias and "Te faltan materiales, y alguno hoy no está a la venta." or "Te faltan materiales, y de alguno no tengo el precio."))
	-- ¿comprar los materiales o comprarlo hecho?
	local hecho, porUno = q and q.F or 0, r.ch > 0 and r.ch / r.qty or 0
	local s
	if hecho <= 0 then s = r.ch > 0 and (R.dias and "Hoy nadie lo vende fabricado." or "No tengo el precio de comprarlo fabricado.") .. " Los materiales cuestan " .. G.Plata(r.ch) .. "." or "Hoy no puedo calcularlo: falta el precio de algún material."
	elseif porUno <= 0 then s = "Fabricado cuesta " .. G.Plata(hecho) .. "; no tengo el precio de los materiales."
	elseif math.abs(porUno - hecho) < 0.05 * hecho then s = "Cuesta casi lo mismo comprarlo fabricado (" .. G.Plata(hecho) .. ") que comprar los materiales (" .. G.Plata(porUno) .. ")."
	elseif porUno < hecho then s = "Para tu uso, comprá los materiales: cuestan " .. G.Plata(porUno) .. " y fabricado, " .. G.Plata(hecho) .. "."
	else s = "Para tu uso, compralo fabricado: cuesta " .. G.Plata(hecho) .. " y los materiales " .. G.Plata(porUno) .. "." end
	local pieza = id > 0 and G.Pieza(id)
	local ligado = pieza and pieza.liga == "P"
	if ligado then
		s = "Se liga a tu personaje al fabricarlo: no se puede comprar ni vender en la subasta." .. (r.ch > 0 and " Los materiales cuestan " .. G.Plata(r.ch) .. "." or "")
	elseif r.ch > 0 and math.max(r.sale, r.npc) > 0 then 
		local da = r.ko > 0 and r.go or r.gb -- con los materiales que ya tenés, la cuenta es otra
		local yo = r.ko > 0 and " Para vender, con tus materiales," or " Para vender,"
		s = s .. yo .. (math.abs(da) < 0.01 and " no ganás ni perdés." or (da >= 0 and " te quedan " or " perdés ") .. G.Plata(math.abs(da)) .. " cada vez.")
	end
	if subir and not ligado then
		local e
		for _, x in ipairs(R.Ruta(r.p, G.Objetivo(r.p, R.P.prof[r.p][1], R.P.prof[r.p][2])).pasos) do if not e and x.r and x.r.rid == r.rid then e = x end end
		if e then
			local paga = e.r.subasta and "en la subasta" or "con un vendedor"
			s = "Tu ruta pide " .. (e.suerte and "unas " or "") .. e.n .. ", de " .. e.a .. " a " .. e.b .. ". " .. (e.r.rec > 0 and "Después vendelas " .. paga .. ": " .. G.Plata(e.r.rec) .. " cada una." or "")
		end
	end
	h.t2:SetText(s)
end

local function refrescar(p)
	local R = G.R
	if not R then return end
	p.fVer:refrescar()
	local ver
	for _, o in ipairs(VER) do if o[2] == p.ver then ver = o[3] end end
	local buscando = p.busca ~= ""
	local recetas = not buscando and (ver == "fabricar" or ver == "faltan")
	for k, f in ipairs(p.med) do
		local n = R.PRO[k]
		f:SetShown(n ~= nil)
		if n then
			f.prof = n
			f:Poner("Interface\\Icons\\" .. (G.IconoProf[n] or "INV_Misc_Book_09"))
			f:SetAlpha((p.prof == "" or p.prof == n) and 1 or 0.45)
		end
	end
	p.c1:SetText(recetas and "Receta" or "")
	p.c2:SetText(recetas and "¿Te sube?" or "Precio hoy")
	p.c3:SetText(recetas and "Te deja" or R.dias and "Subasta" or "De referencia")
	local F = {}
	if buscando then
		for _, e in ipairs(buscar(p.busca, 150)) do if not p.fijo or e.id == p.fijo then F[#F + 1] = { id = e.id, rid = e.rid, n = e.n, q = e.id > 0 and R.pr(e.id) or nil } end end
	elseif recetas then
		for _, r in ipairs(R.C) do
			if (r.sabida == (ver == "fabricar")) and (p.prof == "" or r.p == p.prof) then
				F[#F + 1] = { id = r.id > 0 and r.id or -r.rid, rid = r.rid, n = r.es, r = r, k = clave(r) }
			end
		end
	else
		local de
		if p.prof ~= "" then
			de = {}
			for _, r in ipairs(R.deProf[p.prof] or {}) do
				de[r.id] = true
				for _, m in ipairs(r.mats) do de[m[1]] = true end
			end
		end
		for _, q in ipairs(R.Q) do
			-- lo que hoy nadie publica está solo entre lo que tenés, o al buscarlo
			if (ver == "tengo" and R.hay(q.id) > 0 or ver == "todos" and q.I ~= "Sin oferta") and (not de or de[q.id]) then
				F[#F + 1] = { id = q.id, n = G.Con(q.nombre, q.id), q = q, k = (p.ver == "vendidos" or p.ver == "tengo") and (q.J or 0) or p.ver == "rebaja" and (q.F > 0 and q.G > 0 and q.G / q.F * (q.infla and 0.001 or 1) or 0) or q.F }
			end
		end
	end
	if not buscando then
		if p.ver == "nombre" then G.Motor.ordenar(F, function(a, b) return Z.antes(a.n, b.n) end)
		else G.Motor.ordenar(F, function(a, b) return a.k > b.k end) end
	end
	if not p.elegido and F[1] then p.elegido, p.receta = F[1].id, F[1].rid end
	if p.mostrar then -- llegaste desde otra página: la lista se acomoda para que se vea
		p.mostrar = nil
		if p.receta then p.parte = 2 elseif p.parte == 2 then p.parte = 1 end
		for k, e in ipairs(F) do if e.id == p.elegido then p.barra.n = math.max(1, k - 6) end end
	end
	p.cuantas:SetText(#F == 1 and "1 resultado" or #F .. (buscando and #F >= 150 and " o más" or "") .. " resultados")
	p.nada:SetText(#F > 0 and "" or buscando and "No encontré nada con ese nombre." or ver == "tengo" and "No tenés nada de esto." or recetas and "No hay ninguna receta para mostrar." or "No hay ningún objeto para mostrar.")
	local desde = p.barra.ajustar(#F, 13)
	for k, f in ipairs(p.f) do
		local e = p.barra.Cabe(k) and F[desde + k] or nil
		f:SetShown(e ~= nil)
		if e then
			f.cual, f.rid, f.id, f.hechizo = e.id, e.rid, e.id, e.id < 0 and -e.id or nil
			f:marcar(e.id == p.elegido and (not e.rid or not p.receta or e.rid == p.receta))
			f.icono:SetTexture(icono(e.id, e.rid))
			Z.nombre(f.n, e.n, 13, true)
			Z.calidad(f.n, e.id)
			local r, q = e.r, e.q
			-- un objeto con precio lleva la aguja; una receta o una pieza, su cartel
			f.aguja:SetShown(not r and q ~= nil)
			f.c:SetShown(r ~= nil)
			f.notas = nil
			if r then
				f.c:Poner(Z.SUBE[r.color][1], Z.SUBE[r.color][2])
				f.v:SetText(r.cost > 0 and G.Plata(r.gb) or "no sé")
				f.v:SetTextColor(Z.hex(r.cost <= 0 and Z.SUAVE or r.gb < 0 and "8F1A0A" or Z.VERDE))
			else
				local v, z = q and q.F or 0, not q and e.id > 0 and G.Pieza(e.id)
				if q then
					local n, _, d = senal(q)
					f.aguja:Poner(aguja(q), e.id)
					f.notas = { n .. ": " .. d }
				else -- al buscar aparecen también el equipo y las recetas que no son un objeto
					f.c:SetShown(true)
					local que, tono
					if z then que, tono = decision(e.id) end -- lo mismo que dice la ficha
					f.c:Poner(que or e.id < 0 and "Receta" or "Tuyo", tono or e.id < 0 and "7E44B8" or "6A6A6A")
					if z and z.liga ~= "P" then v = G.PrecioDe(e.id) end
				end
				f.v:SetText(v > 0 and G.Plata(v) or (q or z and z.liga ~= "P") and "no hay" or z and "se liga" or "")
				f.v:SetTextColor(Z.hex(Z.TINTA))
			end
		end
	end
	ficha(p)
end
L.Pagina("Objetos", hacer, refrescar)
