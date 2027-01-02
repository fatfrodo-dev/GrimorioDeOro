-- Páginas "Inicio" y "Bolsas y banco".
local _, G = ...
local L = G.Libro
local Z = L.piezas
local en, texto, renglon, cartel, boton, raya = Z.en, Z.texto, Z.renglon, Z.cartel, Z.boton, Z.raya
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA

-- ---- Inicio: un tablero. A la izquierda, cuatro puertas y la mazmorra del día; a la derecha, lo que no conviene olvidar, tus profesiones y tu experiencia.
local AVISOS, ALTO_AVISO = 4, 48
local PUERTAS = {
	{ "Hacer oro", "INV_Ingot_03", "Las Minas de la Muerte", "Qué vender, qué fabricar y qué ofertas hay.", "Hacer oro" },
	{ "Profesiones", "Trade_BlackSmithing", "Profundidades de Roca Negra", "Cómo subirlas gastando menos.", "Profesiones" },
	{ "Mejorar equipo", "INV_Helmet_08", "Castillo de Colmillo Oscuro", "Las piezas que te mejoran y dónde están.", "Mi personaje" },
	{ "Objetos", "INV_Misc_Map_01", nil, "Buscá cualquier objeto: cuánto vale, para qué sirve y de dónde sale.", "Objetos" },
}
local function hacerInicio(p)
	Z.titulo(p, M, "¿Qué hacemos hoy?")
	p.puertas = {}
	for k, q in ipairs(PUERTAS) do
		local f = Z.lamina(p, M + (k - 1) % 2 * 230, 52 + math.floor((k - 1) / 2) * 95, 220, 88, 0.68)
		f:Arte(q[3] and G.Mazmorras.De(q[3]) or "mapa")
		f.icono = Z.medallon(f.g, 10, 36, 46, "Frame")
		f.icono:Poner("Interface\\Icons\\" .. q[2])
		f.t = Z.sombra(en(f.g, 63, 34, 17, "FFD860", "LEFT", 150, nil, true))
		f.t:SetText(q[1])
		f.d = Z.sombra(en(f.g, 63, 57, 12, "FFFFFF", "LEFT", 150))
		f:Explicar(q[1], q[4])
		f:SetScript("OnClick", function()
			Z.sonar("boton")
			L.Ir(q[5])
		end)
		p.puertas[k] = f
	end
	-- la mazmorra del día. Las piezas y las misiones que te esperan, al apuntar
	local m = Z.lamina(p, M, 242, H, 268, 0.62)
	m.aire = Z.aire(m)
	m.aire:Medir(3, 3, H - 6, 262)
	-- abajo, un poco de sombra: las etiquetas se leen también sobre un dibujo claro
	m.sombra = Z.poner(Z.imagen(m, "Interface\\Buttons\\WHITE8X8", "BORDER"), 3, 195, H - 6, 70)
	m.sombra:SetGradient("VERTICAL", CreateColor(0, 0, 0, 0.7), CreateColor(0, 0, 0, 0))
	local function letra(...) return Z.sombra(en(m.g, ...)) end
	m.t = letra(20, 16, 14, "FFD860", "LEFT", H - 40)
	m.n = letra(20, 37, 26, "FFFFFF", "LEFT", H - 40, nil, true)
	m.d = letra(20, 71, 13, "FFE9C0", "LEFT", H - 40)
	m.c = { Z.etiqueta(m.g, 20, 231, 96, 21, 11, true), Z.etiqueta(m.g, 122, 231, 134, 21, 11, true) }
	for _, c in ipairs(m.c) do c:EnableMouse(false) end
	local function entrar() L.VerMazmorra(m.maz, nil, "resumen") end
	m:SetScript("OnClick", function() Z.sonar("boton") entrar() end)
	m:HookScript("OnEnter", function(self)
		if not self.van or #self.van == 0 then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT("Qué te espera")
		for k, e in ipairs(self.van) do
			if k > 7 then break end
			G.CL("• " .. e.t .. (e.v and " (" .. e.v .. ")" or "") .. (e.id and "" or ", misión"), 1, 1, 1, true)
		end
		GameTooltip:Show()
	end)
	m.b = boton(m.g, H - 118, 228, 100, 26, "Entrar", nil, entrar, 13)
	-- la otra opción, cuando la que más conviene queda en territorio ajeno
	local o = CreateFrame("Frame", nil, p)
	Z.poner(o, M, 484, H, 26)
	o.t = en(o, 2, 5, 14, Z.TINTA, "LEFT", H - 84)
	o.b = boton(o, H - 78, 3, 78, 19, "Entrar", nil, function() L.VerMazmorra(o.maz, nil, "resumen") end, 12)
	m.otra = o
	p.maz = m

	-- página derecha
	Z.titulo(p, D, "Para tener en cuenta")
	p.leyendo = en(p, D, 58, 14, Z.SUAVE, "LEFT", H, 3)
	p.avisos = {}
	for k = 1, AVISOS + 1 do -- el último entra solo mientras la lista corre
		local f = renglon(p, k, D, 52 + (k - 1) * ALTO_AVISO, H, ALTO_AVISO - 1)
		f.icono = Z.icono(f, 32, 6, 7)
		f.t = en(f, 50, 7, 15, Z.VINO, "LEFT", H - 58)
		f.d = en(f, 50, 26, 12, Z.TINTA, "LEFT", H - 58)
		f:SetScript("OnClick", function(self) if self.hacer then self.hacer() elseif self.ir then L.Ir(self.ir) end end)
		-- lo que se ofrece y se puede rechazar: "Ahora no", y no vuelve
		f.no = CreateFrame("Button", nil, f)
		Z.poner(f.no, H - 74, 13, 68, 20)
		f.no.t = en(f.no, 0, 3, 12, Z.VINO, "RIGHT", 66)
		f.no.t:SetText("Ahora no")
		f.no.r = Z.raya(f.no, Z.VINO, 14, 18, 52)
		f.no.r:SetAlpha(1)
		Z.luz(f.no, true, 0.6)
		f.no:SetScript("OnClick", function() Z.sonar("boton") f.alNo() end)
		p.avisos[k] = f
	end
	p.barra = Z.bajar(p, D + H + 4, 52, AVISOS * ALTO_AVISO - 1, function() L.Refrescar() end)
	p.barra.Fluida(ALTO_AVISO, p.avisos)
	Z.rueda(p, nil, p.barra)
	Z.titulo(p, D, "Tus profesiones", 262, 16)
	p.prof = {}
	for k = 1, 5 do
		local f = Z.medallon(p, D, 299, 80)
		f.nom = en(f, -5, 86, 13, Z.TINTA, "CENTER", 90)
		f:SetScript("OnClick", function(self)
			Z.sonar("boton")
			L.VerProfesion(self.prof)
		end)
		f:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT(self.nombre)
			Z.notas(self.notas)
			GameTooltip:Show()
		end)
		f:SetScript("OnLeave", function() GameTooltip:Hide() end)
		p.prof[k] = f
	end
	p.sinProf = en(p, D, 306, 13, Z.SUAVE, "LEFT", H, 3)
	p.sinProf:SetText("Todavía no tenés. Se aprenden con un instructor, en cualquier ciudad: dos principales y todas las secundarias.")
	p.xp = Z.experiencia(p, D, 466, H)
	-- al llegar a la página, los aros se llenan uno detrás del otro
	function p.AlLlegar(espera) for k, f in ipairs(p.prof) do if f:IsShown() then f:Llenar(espera + (k - 1) * 0.12) end end end
end

local EXPLICA = {
	["Subila ya"] = "Subir 10 puntos te cuesta hasta el 5% de tu oro.",
	["De a poco"] = "Subir 10 puntos te cuesta hasta el 25% de tu oro.",
	["Esperá"] = "Hoy subir 10 puntos te cuesta más del 25% de tu oro.",
	["Jugando"] = "Se sube recolectando o pescando mientras jugás.",
	["Pasá de rango"] = "Llegaste al límite: aprendé el rango siguiente para seguir subiendo.",
	["Te falta nivel"] = "Llegaste al límite y tu personaje todavía no tiene el nivel que pide el rango siguiente.",
	["Sin receta"] = "No encontré una receta a tu alcance que dé puntos.",
}
-- lo que espera detrás de la puerta Profesiones, en pocas palabras: primero lo que te frena, después lo que sale barato
local CORTO = { ["Primeros auxilios"] = "P. auxilios" }
local function quePasaCon(prof)
	if #prof == 0 then return "Todavía no tenés" end
	local por, barata, tope = {}, nil, true
	for _, d in ipairs(prof) do
		por[d.cartel] = por[d.cartel] or d
		if d.cartel ~= "Al máximo" then tope = false end
		if d.diez and (not barata or d.diez < barata.diez) then barata = d end
	end
	local function de(d, que) return (CORTO[d.nombre] or d.nombre) .. ": " .. que end
	return por["Pasá de rango"] and de(por["Pasá de rango"], "subí de rango") or barata and barata.cartel == "Subila ya" and de(barata, "subila ya") or barata and barata.cartel == "De a poco" and de(barata, "de a poco")
		or tope and "Todas al máximo" or por["Te falta nivel"] and de(por["Te falta nivel"], "te falta nivel") or barata and "Hoy están caras" or "Se suben jugando"
end
-- para qué ir: primero las piezas que más te mejoran; después, las misiones que se toman antes de entrar
local function paraQue(W)
	local V, P = {}, {}
	for k, b in ipairs(W.ajena and {} or W.piezas) do P[k] = b end
	G.Motor.ordenar(P, function(a, b)
		if a.vale ~= b.vale then return a.vale > b.vale end
		return a.id < b.id
	end)
	for _, b in ipairs(P) do
		local n = G.Juego.visible((G.Juego.Ficha(b.id))) or (G.Pieza(b.id) or {}).nombre
		if n then V[#V + 1] = { id = b.id, t = G.Con(n, b.id), v = b.por >= 1 and math.floor(b.por + 0.5) .. "%" or nil } end
	end
	for _, q in ipairs(W.tomar) do V[#V + 1] = { t = q.nombre } end
	return V
end
-- la lámina de abajo: qué mazmorra y por qué
local function refrescarDelDia(m)
	local X = G.Mazmorras
	-- mientras se rehace la cuenta queda la de antes
	if X.Preparar(function() if L.Actual() == "Inicio" then L.Refrescar(true) end end) then m.maz, m.motivo, m.otra.maz = X.DelDia() end -- "que" es del cartelito de la lámina
	local maz, que = m.maz, m.motivo
	m:SetShown(maz ~= nil)
	local otra = maz and m.otra.maz
	m.otra:SetShown(otra ~= nil)
	local sube = otra and 30 or 0
	if m.sube ~= sube then
		m.sube = sube
		m:Medir(H, 268 - sube)
		m.aire:Medir(3, 3, H - 6, 262 - sube)
		Z.poner(m.sombra, 3, 195 - sube, H - 6, 70)
		m.b:SetPoint("TOPLEFT", H - 118, -(228 - sube))
	end
	if otra then
		local n = "También: |cff" .. Z.VINO .. otra.nombre .. "|r"
		Z.mejor(m.otra.t, n .. ", territorio de " .. X.Lejana(otra), n)
	end
	if not maz then return end
	local W = X.Visita(maz)
	m.van = paraQue(W)
	if m.cual ~= maz then m:Arte(maz) end
	m.aire:Poner(maz)
	m.t:SetText(que == 1 and "La mazmorra que más te conviene hoy" or que == 2 and "Una mazmorra de tu nivel" or "Tu próxima mazmorra, desde el nivel " .. maz.niv[1])
	m.n:SetText(maz.nombre)
	local e
	for _, r in ipairs(X.Consejos(W)) do if r[1]:find("^Empezá") then e = r[1] end end
	-- el territorio de la otra facción se avisa siempre; no cambia cuál te conviene
	local rival, niveles = X.Lejana(maz), maz.niv[1] .. " a " .. maz.niv[2] .. "."
	if e then Z.mejor(m.d, e .. (rival and ". Queda en territorio de " .. rival .. "." or G.ZonaPropia(maz.en) and ". Queda en " .. maz.en .. ", tu territorio." or ", que es de tu nivel."))
	else Z.mejor(m.d, X.Queda(maz) .. ". Es para niveles " .. niveles, X.Queda(maz) .. ". Niveles " .. niveles, X.Queda(maz) .. ".") end
	local n, t, c = X.Cuantas(maz), #W.tomar, #W.curso
	local C = {}
	if n > 0 then C[1] = { n == 1 and "1 mejora" or n .. " mejoras", "2F8A36", 96 } end
	if t > 0 then C[#C + 1] = { t == 1 and "1 misión para tomar" or t .. " misiones para tomar", "2A6CB8", 150 }
	elseif c > 0 then C[#C + 1] = { c == 1 and "1 misión en curso" or c .. " misiones en curso", "2A6CB8", 150 } end
	local x = 20
	for k, f in ipairs(m.c) do
		f:SetShown(C[k] ~= nil)
		if C[k] then
			f:SetWidth(C[k][3])
			f.t:SetWidth(C[k][3] - 12)
			f.t.ancho = C[k][3] - 12
			f:Poner(C[k][1], C[k][2])
			f:ClearAllPoints()
			f:SetPoint("TOPLEFT", x, -(231 - sube))
			x = x + C[k][3] + 6
		end
	end
end
local ICONO_DATO = { ["Precios"] = "INV_Misc_Coin_01", ["Banco"] = "INV_Box_02", ["Recetas"] = "INV_Scroll_03", ["Ventas"] = "INV_Misc_Note_01" }
local function refrescarInicio(p)
	local R = G.R
	p.leyendo:SetText((not R or G.error) and Z.aviso() or "")
	if not R then return end
	p.leyendo:SetShown(G.error ~= nil)
	-- qué espera detrás de cada puerta, en un renglón. El cobre no cambia nada: con una de oro ya no se dice
	local n, oro = 0, R.total >= 100 and math.floor(R.total) or R.total
	for _, m in ipairs(R.equipo and R.equipo.mejores or {}) do if not m.casi then n = n + 1 end end
	p.puertas[1].d:SetText(oro > 0 and G.Plata(oro) .. " para vender" or "Hoy, nada para vender")
	p.puertas[2].d:SetText(quePasaCon(R.prof))
	p.puertas[3].d:SetText(n == 0 and "Hoy, nada mejor" or n == 1 and "1 pieza te mejora" or n .. " piezas te mejoran")
	p.puertas[4].d:SetText("¿Qué buscás?")
	refrescarDelDia(p.maz)
	-- lo que ya está al día se ve en el pie: acá, solo lo que falta, y adelante de todo porque los consejos salen de ahí
	local A = {}
	for _, e in ipairs(G.Juego.Estados()) do
		if not e.ok and (e.naranja or not e.opcional) then A[#A + 1] = { icono = ICONO_DATO[e.n], t = e.titulo or e.t, d = e.n .. ": clic para ver cómo.", hacer = e.hacer, color = e.naranja and "B24A00" or "A01408" } end
	end
	local tsm = G.Tsm.Aviso()
	if tsm then table.insert(A, 1, tsm) end
	for _, a in ipairs(G.Avisos and G.Avisos(R) or {}) do A[#A + 1] = a end
	local desde = p.barra.ajustar(#A, AVISOS)
	for k, f in ipairs(p.avisos) do
		local a = not G.error and p.barra.Cabe(k) and A[desde + k]
		f:SetShown(a and true or false)
		if a then
			f.nombre, f.notas, f.hacer, f.ir = a.t, { a.largo or a.d, (a.hacer or a.ir) and "Clic para verlo." or nil }, a.hacer, a.ir
			f.icono:SetTexture("Interface\\Icons\\" .. a.icono)
			f.t:SetTextColor(Z.hex(a.color or Z.VINO))
			f.alNo = a.no
			f.no:SetShown(a.no ~= nil)
			for _, t in ipairs({ f.t, f.d }) do
				t.ancho = H - 58 - (a.no and 76 or 0)
				t:SetWidth(t.ancho)
			end
			Z.nombre(f.t, a.t, 15)
			Z.mejor(f.d, a.d, a.d:match("^.-[^%d]%.%f[%s]") or a.d)
		end
	end
	local x0, paso = D + (H - 90 * #R.prof) / 2, 90
	for k, f in ipairs(p.prof) do
		local d = R.prof[k]
		f:SetShown(d ~= nil)
		if d then
			f.prof, f.nombre = d.nombre, d.nombre .. ": " .. d.cartel
			f.notas = { d.nivel .. " de " .. d.tope .. ". " .. (EXPLICA[d.cartel] or "Ya no se puede subir más."), "Clic para ver cómo subirla." }
			if d.receta then table.insert(f.notas, 2, "Lo más barato ahora: " .. d.receta.es .. ".") end
			f:SetPoint("TOPLEFT", x0 + (k - 1) * paso + 5, -299)
			f:Poner("Interface\\Icons\\" .. G.IconoProf[d.nombre], d.nivel / math.max(1, d.tope), d.nivel, d.nombre)
			f.nom:SetText(CORTO[d.nombre] or d.nombre)
		end
	end
	p.sinProf:SetShown(#R.prof == 0)
	p.xp:SetShown((R.P.xpMax or 0) > 0) -- en el nivel máximo no queda nada que llenar
	if p.xp:IsShown() then p.xp:Poner(R.P.nivel, R.P.xp, R.P.xpMax) end
end
L.Pagina("Inicio", hacerInicio, refrescarInicio)

-- ---- Bolsas y banco. A la izquierda, lo que es para vender, en una lista con lo que deja cada cosa; a la derecha, lo que es para vos, en casilleros como los de tus bolsas.
-- El motivo de cada consejo se lee en la caja de abajo al apuntar.
local VENDER, TUYO = { "Subasta", "Al vendedor", "No vale la pena" }, { "Aprender", "Fabricar", "Para profesiones", "Usar", "Guardar" }
local ROTULO = { ["Para profesiones"] = "Profesión" }
local FILAS, ALTO_FILA, Y_LISTA = 14, 30, 84
local POCAS = { ["Al vendedor"] = 3, ["No vale la pena"] = 1 } -- cuántas se ven de cada una cuando no entra todo: el resto es de la subasta
local LADO_DE = {}
for _, a in ipairs(VENDER) do LADO_DE[a] = 1 end
for _, a in ipairs(TUYO) do LADO_DE[a] = 2 end
-- los casilleros: van del tamaño más grande con el que entran todos
local TAMANOS, Y_CASILLAS, FONDO_CASILLAS, CASILLAS = { 45, 37.5, 30 }, 50, 436, 170
-- Qué se mira: todo, lo que llevás encima o lo del banco. Cambia lo que se ve y las cantidades, nunca el consejo.
local LUGARES = {
	{ "Todo", nil, nil, "Lo que llevás encima y lo que tenés en el banco." },
	{ "Bolsas", "bolsas", "INV_Misc_Bag_08", "Solo lo que llevás encima. El consejo tiene en cuenta también lo del banco." },
	{ "Banco", "banco", "INV_Box_02", "Solo lo que tenés en el banco, como estaba la última vez que lo abriste." },
}
local mira, solo -- lo elegido, y los objetos de "Lo que sobró" si se llegó desde ese botón
local entera = {} -- las partes de la lista que se abrieron enteras
local BAJA = 36 -- cuánto se corre la hoja izquierda si hay un aviso
-- lo que hacen igual los renglones y los casilleros
local function tocar(self, tecla)
	if not self.o then return end
	if tecla == "RightButton" then
		G.PJ.nunca[self.o.id] = not G.PJ.nunca[self.o.id] or nil
		GameTooltip:Hide()
		G.Ya()
	elseif IsModifiedClick() and self.o.link then HandleModifiedItemClick(self.o.link)
	else L.VerObjeto(self.o.id) end
end
local function notas(o)
	return { "En las bolsas: " .. o.bolsas .. ". En el banco: " .. o.banco .. ".", "Clic para ver todo sobre este objeto.", G.PJ.nunca[o.id] and "Clic derecho: quitar la protección." or "Clic derecho: protegerlo para no venderlo." }
end
-- la franja de color de cada parte: el nombre y, a la derecha, cuánto suma o cuántos son
local function banda(p, x, y, w, h)
	local f = cartel(p, x, y, w, h, 12)
	f:Poner("", "6A6A6A")
	f.n = Z.sombra(Z.texto(f, 13, "FFFFFF", "LEFT", w - 20))
	f.n:SetPoint("LEFT", 9, 0.5)
	f.v = Z.sombra(Z.texto(f, 13, "FFFFFF", "RIGHT", 150))
	f.v:SetPoint("RIGHT", -9, 0.5)
	f:SetScript("OnEnter", function(self)
		if not self.dice then return end
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		G.CT(self.que)
		G.CL(self.dice, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return f
end
local DICE = {
	["Subasta"] = "Lo que te queda vendiendo todo esto en la subasta, sin la comisión.", ["Al vendedor"] = "Lo que te paga cualquier vendedor por todo esto.", ["No vale la pena"] = "Ni la subasta ni un vendedor te dan algo por esto.",
	["Aprender"] = "Recetas que tu personaje puede aprender.", ["Fabricar"] = "Vale más fabricado que como está.", ["Para profesiones"] = "Lo que pide la ruta de una profesión tuya.", ["Usar"] = "Te sirve gastarlo vos.", ["Guardar"] = "Todavía no: te hace falta, o lo protegiste.",
}
local function hacerBolsas(p)
	p.titulo = Z.titulo(p, M, "Para vender")
	p.franja = Z.franja(p, M, 48, H)
	p.bajan = {} -- lo que se corre cuando arriba va un aviso
	local function baja(f, x, y) p.bajan[#p.bajan + 1] = { f, x, y } return f end
	local T = {}
	for k, e in ipairs(LUGARES) do T[k] = { e[1], e[4], e[3] } end
	p.indice = baja(Z.indice(p, M, 48, H, 28, T, function(k)
		mira, solo = LUGARES[k][2], nil
		for _, l in ipairs(p.lados) do l.barra.n = 1 end
		L.Refrescar()
	end), M, 48)
	p.lugares = p.indice.b
	p.lados = {}
	-- la lista: cada lugar puede ser una franja, un objeto o "y 5 más"
	local q = { filas = {}, bandas = {}, mas = {}, datos = {}, n = FILAS }
	p.lados[1] = q
	for k = 1, FILAS + 1 do
		local y = Y_LISTA + (k - 1) * ALTO_FILA
		local f = baja(renglon(p, k, M, y, H, ALTO_FILA - 1), M, y)
		f.icono = Z.icono(f, 23, 5, 3)
		f.n = Z.medio(Z.texto(f, 14, Z.TINTA, "LEFT", 230), 38)
		f.donde = Z.donde(f, H - 110, 5, -1)
		f.parte = Z.medio(Z.texto(f, 12, Z.SUAVE, "RIGHT", 70), H - 180)
		f.v = Z.medio(Z.texto(f, 13, Z.VERDE, "RIGHT", 98), H - 106)
		f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		f:SetScript("OnClick", tocar)
		f:HookScript("OnEnter", function(self) p.caja:Mostrar(self.o) end)
		q.filas[k] = f
		q.bandas[k] = baja(banda(p, M, y + 3, H, ALTO_FILA - 6), M, y + 3)
		local b = baja(CreateFrame("Button", nil, p), M, y)
		b:SetSize(H, ALTO_FILA - 2)
		b.t = Z.texto(b, 13, Z.SUAVE, "CENTER", H)
		b.t:SetPoint("CENTER")
		b:SetScript("OnEnter", function(self) self.t:SetTextColor(Z.hex(Z.VINO)) end)
		b:SetScript("OnLeave", function(self) self.t:SetTextColor(Z.hex(Z.SUAVE)) end)
		b:SetScript("OnClick", function(self)
			Z.sonar("boton")
			entera[self.cual] = not entera[self.cual] or nil
			q.barra.n = 1
			L.Refrescar()
		end)
		q.mas[k] = b
	end
	q.barra = Z.bajar(p, M + H + 4, Y_LISTA, FILAS * ALTO_FILA, function() L.Refrescar() end)
	q.barra.Fluida(ALTO_FILA, q.filas, q.bandas, q.mas)
	q.nada = baja(en(p, M, Y_LISTA + 90, 14, Z.SUAVE, "CENTER", H), M, Y_LISTA + 90)
	baja(q.barra.f, M + H + 4, Y_LISTA)

	-- los casilleros
	Z.titulo(p, D, "Para vos")
	p.cuantos = en(p, D + 200, 19, 11, Z.SUAVE, "RIGHT", H - 200)
	q = { filas = {}, bandas = {}, datos = {} }
	p.lados[2] = q
	for _, a in ipairs(TUYO) do q.bandas[a] = banda(p, D, Y_CASILLAS, H, 22) end
	for k = 1, CASILLAS do
		local f = CreateFrame("Button", nil, p)
		f:SetPoint("TOPLEFT", D, -Y_CASILLAS)
		f:SetSize(42, 42)
		f.i = f:CreateTexture(nil, "ARTWORK")
		f.i:SetPoint("TOPLEFT", 3, -3) -- adentro del marco: sus puntas son redondeadas
		f.i:SetPoint("BOTTOMRIGHT", -3, 3)
		f.i:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		f.b = Z.imagen(f, "Interface\\Buttons\\UI-Quickslot2", "OVERLAY", 0.17, 0.83, 0.17, 0.83)
		f.b:SetAllPoints()
		f.c = Z.sombra(Z.texto(f, 13, "FFFFFF", "RIGHT", 40))
		f.c:SetPoint("BOTTOMRIGHT", -3, 3)
		local luz = Z.imagen(f, "Interface\\Buttons\\ButtonHilight-Square", "HIGHLIGHT")
		luz:SetAllPoints()
		luz:SetBlendMode("ADD")
		f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		f:SetScript("OnClick", tocar)
		f:SetScript("OnEnter", function(self)
			p.caja:Mostrar(self.o)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			if self.o.link then GameTooltip:SetHyperlink(self.o.link) else GameTooltip:SetItemByID(self.o.id) end
			Z.notas(notas(self.o))
			GameTooltip:Show()
		end)
		f:SetScript("OnLeave", function() GameTooltip:Hide() end)
		q.filas[k] = f
	end
	q.barra = Z.bajar(p, D + H + 4, Y_CASILLAS, FONDO_CASILLAS - Y_CASILLAS, function() L.Refrescar() end)
	q.nada = en(p, D, Y_CASILLAS + 124, 14, Z.SUAVE, "CENTER", H)

	-- lo que se apunta, de cualquiera de las dos hojas: por qué ese consejo
	local c = Z.marco(p, D, 442, H, 74, "FFEFB4", 0.55, "8A5A10")
	p.caja = c
	c.icono = Z.icono(c, 40, 11, 11)
	c.n = en(c, 62, 8, 16, Z.VINO, "LEFT", H - 62 - 164)
	c.d = en(c, 62, 30, 12, Z.TINTA, "LEFT", H - 74, 3)
	c.r = {}
	for i = 1, 5 do
		c.r[i] = Z.etiqueta(c, 62, 50, 84, 18, 11)
		c.r[i]:EnableMouse(false)
	end
	c.accion = Z.etiqueta(c, H - 158, 9, 120, 20, 12, nil, "RIGHT")
	c.accion:EnableMouse(false)
	c.porque = Z.pregunta(c, H - 31, 9, "¿Por qué este consejo?", function() if c.o then G.Porque.Objeto(c.o.id, c.o.link) end end)
	c.porque:Mostrar(H - 31, "Clic para ver los datos que usé, su fecha y qué tan confiables son.")
	function p.AlIrse()
		solo = nil
		wipe(entera)
	end
	Z.rueda(p, p.lados[1].barra, p.lados[2].barra)
end

-- los cartelitos del reparto, uno al lado del otro. Si no entran, se juntan los que van a lo mismo
local function ponerReparto(f, T)
	local ancho = H - 74
	local function medir()
		local x = 0
		for k, c in ipairs(f.r) do
			local q = T and T[k]
			c:SetShown(q ~= nil)
			if q then
				c.t.ancho = 400
				c.t:SetWidth(400)
				c:Poner(q[1] .. " " .. q[2], Z.COLOR[q[3]])
				local w = math.ceil(c.t:GetUnboundedStringWidth()) + 13 -- con lugar para el punto
				c.t.ancho = w - 12
				c.t:SetWidth(w - 12)
				c:SetWidth(w)
				c:ClearAllPoints()
				c:SetPoint("TOPLEFT", 62 + x, -50)
				x = x + w + 12
			end
		end
		return x - 12
	end
	local function juntar(color, rotulo)
		local N, uno = {}, nil
		for _, q in ipairs(T) do
			if color[q[3]] then
				if uno then uno[2] = uno[2] + q[2] uno[1] = rotulo
				else uno = { q[1], q[2], color[q[3]] } N[#N + 1] = uno end
			else N[#N + 1] = q end
		end
		T = N
	end
	if not T then medir() return false end
	if medir() > ancho or #T > #f.r then juntar({ ["Para profesiones"] = "Para profesiones", ["Guardar"] = "Para profesiones" }, "Guardar") end
	if medir() > ancho then juntar({ ["Fabricar"] = "Fabricar" }, "Fabricar") end
	return medir() <= ancho
end
local function mostrarEnCaja(c, o)
	c.o = o or nil
	c:SetShown(o ~= nil)
	if not o then return end
	c.icono:SetTexture(o.icono)
	Z.nombre(c.n, G.Con(o.nombre, o.id), 16)
	c.n:SetTextColor(Z.hex(Z.CALIDAD[o.calidad] or Z.VINO))
	c.accion:Poner(o.act, Z.COLOR[o.act])
	local T = G.Reparto(o.de or o)
	if not ponerReparto(c, T) then
		if T then ponerReparto(c) end
		T = nil
	end
	c.d:SetMaxLines(T and 1 or 3)
	c.d.renglones = T and 1 or 3
	local w = o.why
	Z.mejor(c.d, w, (w:gsub(" %([^%)]-aprend[^%)]-%)", "")), w:match("^(.-[^%d]%.) %S.*$"), (w:sub(1, T and 58 or 170):match("^(.*) ") or w) .. "…")
end
-- con un aviso de verdad, la hoja izquierda le hace lugar arriba y la lista pierde un renglón
local function acomodar(p, aviso)
	if p.aviso == aviso then return end
	p.aviso = aviso
	local dy = aviso and BAJA or 0
	for _, b in ipairs(p.bajan) do b[1]:SetPoint("TOPLEFT", b[2], -(b[3] + dy)) end
	local q = p.lados[1]
	q.n = FILAS - (aviso and 1 or 0)
	q.barra.Alto(q.n * ALTO_FILA)
	p.franja:SetShown(aviso)
end
-- el mismo objeto, con lo que hay en un solo lugar: cambian la cantidad y la plata, el consejo es el de todo
local function enLugar(o)
	if not mira then return o end
	local n = o[mira] or 0
	local parte = n / math.max(1, o.bolsas + o.banco)
	return setmetatable({ de = o, bolsas = mira == "bolsas" and n or 0, banco = mira == "banco" and n or 0, tot = n, val = o.val * parte, sort = o.act == "Aprender" and o.sort or o.sort * parte }, { __index = o })
end
-- Las bolsas, solo con estos objetos: { [número] = true }
function L.VerSobrante(ids)
	L.Abrir()
	mira, solo = nil, nil
	for _, q in ipairs(L.PaginaDe("Bolsas y banco").lados or {}) do q.barra.n = 1 end
	solo = ids
	L.Ir("Bolsas y banco")
	solo = ids
	L.Refrescar(true)
end
-- la lista, renglón por renglón. Si no entra toda, cada parte muestra lo que más deja y dice cuántas faltan
local function renglonesDe(por, entran)
	local T, hay, justo = {}, {}, 0
	for _, a in ipairs(VENDER) do if por[a] then hay[#hay + 1] = a justo = justo + 1 + #por[a] end end
	local van, libre = {}, entran
	for _, a in ipairs(hay) do van[a] = #por[a] end
	if justo > entran then
		for k = #hay, 1, -1 do
			local a = hay[k]
			local n = k == 1 and libre - 1 or math.min(#por[a], POCAS[a] or 4)
			if n < #por[a] then n = math.max(1, k == 1 and n - 1 or n) end -- el renglón de "y 5 más"
			if #por[a] - n == 1 and k > 1 then n = #por[a] end -- uno solo no se esconde: ocuparía lo mismo decirlo
			van[a] = math.min(n, #por[a])
			libre = libre - 1 - van[a] - (van[a] < #por[a] and 1 or 0)
		end
	end
	for _, a in ipairs(hay) do
		T[#T + 1] = { banda = a }
		local n = entera[a] and #por[a] or van[a]
		for k = 1, n do T[#T + 1] = { o = por[a][k] } end
		if van[a] < #por[a] then T[#T + 1] = { mas = a, n = #por[a] - van[a] } end
	end
	return T
end
-- los casilleros, en renglones: las partes chicas van una al lado de la otra. Devuelve { alto, bandas = {...}, casillas = {...} }
local function casillasDe(por, paso)
	local entran, R_, x, fila = math.floor((H + 3) / paso + 0.001), {}, 0, nil
	for _, a in ipairs(TUYO) do
		local n = por[a] and #por[a] or 0
		if n > 0 then
			local w = math.max(96, n * paso - 3)
			if n > entran or not fila or x + w > H then
				fila = { banda = {}, alto = 26 }
				R_[#R_ + 1] = fila
				R_[#R_ + 1] = { alto = paso + 8, van = {} }
				x = 0
			end
			local dentro = R_[#R_]
			fila.banda[#fila.banda + 1] = { a = a, n = n, x = x, w = w }
			for k = 1, n do
				local c = (k - 1) % entran
				if k > 1 and c == 0 then
					dentro.alto = paso
					dentro = { alto = paso + 8, van = {} }
					R_[#R_ + 1] = dentro
				end
				dentro.van[#dentro.van + 1] = { o = por[a][k], x = x + c * paso }
			end
			x = x + w + 14
			if n > entran then fila = nil end
			-- la que quedó sola hasta el borde se estira
		end
	end
	local alto = 0
	for _, f in ipairs(R_) do
		alto = alto + f.alto
		if f.banda then
			local u = f.banda[#f.banda]
			if #f.banda == 1 then u.w = H end
		end
	end
	return R_, alto
end
local function refrescarBolsas(p)
	local _, aviso = Z.aviso()
	acomodar(p, aviso and true or false)
	p.franja:Refrescar()
	p.titulo:SetText(solo and "Lo que sobró" or "Para vender")
	p.indice:Poner(not solo and (mira == "bolsas" and 2 or mira == "banco" and 3 or 1) or nil)
	local por, atados, izq, der = {}, 0, p.lados[1], p.lados[2]
	izq.datos, der.datos = {}, {}
	for _, o in ipairs(G.R and G.R.items or {}) do
		o = enLugar(o)
		if solo and not solo[o.id] or mira and o.tot <= 0 then -- hoy no se mira
		elseif o.act ~= "" then
			por[o.act] = por[o.act] or {}
			table.insert(por[o.act], o)
			table.insert(p.lados[LADO_DE[o.act] or 2].datos, o)
		elseif o.atado then atados = atados + 1 end
	end
	-- primero lo que más deja; lo que casi no se vende, al final
	for _, T in pairs(por) do
		G.Motor.ordenar(T, function(a, b)
			if (a.sale == 1) ~= (b.sale == 1) and LADO_DE[a.act] == 1 then return b.sale == 1 end
			if a.sort ~= b.sort then return a.sort > b.sort end
			return Z.antes(a.nombre, b.nombre)
		end)
	end
	p.cuantos:SetText(atados > 0 and "Además, " .. atados .. (atados == 1 and " ligado" or " ligados") .. " a tu personaje" or "")

	local T = renglonesDe(por, izq.n)
	local desde = izq.barra.ajustar(#T, izq.n)
	for k = 1, FILAS + 1 do
		local e = izq.barra.Cabe(k) and T[desde + k] or nil
		local f, b, m = izq.filas[k], izq.bandas[k], izq.mas[k]
		f:SetShown(e ~= nil and e.o ~= nil)
		b:SetShown(e ~= nil and e.banda ~= nil)
		m:SetShown(e ~= nil and e.mas ~= nil)
		if e and e.banda then
			-- la misma cuenta que Inicio y Hacer oro: lo que casi no se vende no suma
			local a, suma, lentas, n = e.banda, 0, 0, 0
			for _, o in ipairs(por[a]) do if o.sale == 1 and a == "Subasta" then lentas, n = lentas + o.val, n + 1 else suma = suma + o.val end end
			b:Poner("", Z.COLOR[a])
			b.n:SetText(a)
			b.v:SetText(a == "No vale la pena" and #por[a] or suma > 0 and G.Plata(suma) or "")
			b.que, b.dice = a, DICE[a] .. (n > 0 and " No cuento " .. n .. (n == 1 and " que casi no se vende: " or " que casi no se venden: ") .. G.Plata(lentas) .. "." or "")
		elseif e and e.mas then
			m.cual = e.mas
			m.t:SetText(Z.signo(entera[e.mas], 19) .. " " .. (entera[e.mas] and "Mostrar menos" or "Otros " .. e.n))
		elseif e then
			local o = e.o
			f.o, f.id, f.link, f.notas = o, o.id, o.link, notas(o)
			f.icono:SetTexture(o.icono)
			-- si solo se vende una parte, cuánto: el resto lo explica la caja de al lado
			local parte
			for _, r in ipairs(G.Reparto(o.de or o) or {}) do if r[3] == o.act then parte = r[2] end end
			f.parte:SetText(parte and not mira and parte .. " de " .. o.tot or "")
			local usa = f.donde.Poner(parte and not mira and 0 or o.bolsas, parte and not mira and 0 or o.banco)
			f.n.ancho = H - 110 - 38 - (parte and not mira and 72 or usa) - 6
			f.n:SetWidth(f.n.ancho)
			Z.nombre(f.n, G.Con(o.nombre, o.id), 14)
			f.n:SetTextColor(Z.hex(Z.CALIDAD[o.calidad] or Z.TINTA))
			f.v:SetTextColor(Z.hex(o.sale == 1 and Z.SUAVE or Z.VERDE))
			f.v:SetText(o.val > 0 and G.Plata(o.val) or "")
			if o.sale == 1 then table.insert(f.notas, 1, "Casi no se vende: no lo cuento en el total.") end
		end
	end
	izq.nada:SetText(#T > 0 and "" or solo and "De lo que sobró, nada es para vender." or mira and "Acá no hay nada para vender." or "No tenés nada para vender.")

	local C, alto, paso
	for _, t in ipairs(TAMANOS) do
		C, alto = casillasDe(por, t)
		paso = t
		if alto <= FONDO_CASILLAS - Y_CASILLAS then break end
	end
	-- si ni chicos entran, la barra los pasa de a un renglón
	local entran, y = #C, 0
	if alto > FONDO_CASILLAS - Y_CASILLAS then
		entran = 0
		for k = #C, 1, -1 do -- los que entran al final, que es donde termina la barra
			y = y + C[k].alto
			if y > FONDO_CASILLAS - Y_CASILLAS then break end
			entran = entran + 1
		end
	end
	local corre, n = der.barra.ajustar(#C, entran), 0
	for _, b in pairs(der.bandas) do b:Hide() end
	y = Y_CASILLAS
	for k = corre + 1, #C do
		local r = C[k]
		if y + r.alto - 8 > FONDO_CASILLAS + 0.5 then break end
		for _, g in ipairs(r.banda or {}) do
			local b = der.bandas[g.a]
			b:SetPoint("TOPLEFT", D + g.x, -y)
			b:SetWidth(g.w)
			b:Poner("", Z.COLOR[g.a])
			b.n:SetText(ROTULO[g.a] or g.a)
			b.v:SetText(g.w > 110 and g.n or "")
			b.que, b.dice = g.a .. " (" .. g.n .. ")", DICE[g.a]
			b:Show()
		end
		for _, c in ipairs(r.van or {}) do
			n = n + 1
			local f = der.filas[n]
			if f then
				f:SetPoint("TOPLEFT", D + c.x, -y)
				f:SetSize(paso - 3, paso - 3)
				f.o, f.id = c.o, c.o.id
				f.i:SetTexture(c.o.icono)
				f.c:SetText(c.o.tot > 1 and c.o.tot or "")
				f:Show()
			end
		end
		y = y + r.alto
	end
	for k = n + 1, CASILLAS do
		local f = der.filas[k]
		f:Hide()
		f.o = nil
	end
	der.nada:SetText(#der.datos > 0 and "" or solo and "De lo que sobró, nada es para guardar." or mira and "Acá no hay nada para vos." or "No tenés nada para guardar o usar.")
	-- la caja sigue con lo último que se apuntó, si todavía está; si no, con lo primero
	local va
	for _, q in ipairs(p.lados) do for _, o in ipairs(q.datos) do if p.caja.o and o.id == p.caja.o.id then va = va or o end end end
	p.caja.Mostrar = mostrarEnCaja
	p.caja:Mostrar(va or der.filas[1].o or izq.filas[2].o)
end
L.Pagina("Bolsas y banco", hacerBolsas, refrescarBolsas)
