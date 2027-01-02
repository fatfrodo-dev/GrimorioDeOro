-- Lo que acompaña mientras jugás: avisos, próximo entrenador, recompensas de misión, vender a un NPC, comida, encargos, marcas en las bolsas y atajos.
local _, G = ...
local E = {}
G.Extras = E
local Z, A = G.Piezas_, G.Animar
local en, renglon = Z.en, Z.renglon
local visible = G.Juego.visible
local I = "Interface\\Icons\\"

-- ---- una hoja suelta con una lista: { t, d, filas = { {icono, t, d, val, id, link, hacer} }, boton, alTocar }
local hoja
local FILAS = 8
local function hacerHoja()
	local f = Z.dialogo(UIParent, 500, 470)
	f:SetPoint("CENTER", 0, 20)
	f:SetFrameStrata("DIALOG")
	f:SetToplevel(true)
	local h = Z.marco(f, 20, 20, 460, 390, "EAD3A0", 1, "8A6A3A")
	f.t = en(h, 16, 12, 20, Z.VINO, "LEFT", 380, nil, true)
	f.d = en(h, 16, 40, 12, Z.TINTA, "LEFT", 428, 2)
	f.f = {}
	for k = 1, FILAS + 1 do -- el último entra solo mientras la lista corre
		local r = renglon(h, k, 12, 74 + (k - 1) * 38, 418, 37)
		r.icono = Z.icono(r, 26, 6, 5)
		r.caja = CreateFrame("Frame", nil, r)
		r.caja:SetPoint("TOPLEFT", 4, -6)
		r.caja:SetSize(26, 26)
		Z.imagen(r.caja, "Interface\\Buttons\\UI-CheckBox-Up", "ARTWORK"):SetAllPoints()
		r.tilde = Z.imagen(r.caja, "Interface\\Buttons\\UI-CheckBox-Check", "OVERLAY")
		r.tilde:SetAllPoints()
		r.t = en(r, 40, 4, 13, Z.TINTA, "LEFT", 270)
		r.d = en(r, 40, 20, 11, Z.SUAVE, "LEFT", 372)
		r.v = en(r, 312, 4, 13, Z.VERDE, "RIGHT", 100)
		r:SetScript("OnClick", function(self)
			if self.marca then return self.marca() end
			if not self.hacer then return end
			f:Hide()
			self.hacer()
		end)
		f.f[k] = r
	end
	f.barra = Z.bajar(h, 434, 74, 304, function() f:Refrescar() end)
	f.barra.Fluida(38, f.f)
	Z.rueda(h, f.barra, f.barra)
	f.si = Z.boton(f, 20, 420, 300, 28, "", nil, function()
		if f.datos.nada then return end
		local hacer = f.datos.alTocar
		f:Hide()
		if hacer then hacer() end
	end, 13)
	f.no = Z.boton(f, 380, 420, 100, 28, "Cerrar", nil, function() f:Hide() end, 13)
	function f:Refrescar()
		local D = self.datos
		local alto = 86 + 38 * math.max(0, math.min(FILAS, #D.filas))
		h:SetHeight(alto)
		self:SetHeight(alto + 80)
		for _, b in ipairs({ self.si, self.no }) do b:SetPoint("TOPLEFT", b == self.si and 20 or 380, -(alto + 31)) end
		self.t:SetText(D.t)
		self.d:SetText(D.d or "")
		self.si:SetShown(D.boton ~= nil)
		if D.boton then
			self.si:Poner(D.boton, D.nada and "B9A67C" or nil)
		end
		self.no:Poner(D.no or "Cerrar")
		local desde = self.barra.ajustar(#D.filas, FILAS)
		for k, r in ipairs(self.f) do
			local e = self.barra.Cabe(k) and D.filas[desde + k] or nil
			r:SetShown(e ~= nil)
			if e then
				r.id, r.link, r.hacer, r.marca = e.id, e.link, e.hacer, e.marca
				-- las listas con casilla corren todo a la derecha y apagan lo que no va
				local x = e.marca and 28 or 0
				r.caja:SetShown(e.marca ~= nil)
				r.tilde:SetShown(e.va and true or false)
				r.icono:SetPoint("TOPLEFT", 6 + x, -5)
				r.icono.borde:SetPoint("TOPLEFT", 4 + x, -3)
				r.t:SetPoint("TOPLEFT", 40 + x, -4)
				r.d:SetPoint("TOPLEFT", 40 + x, -20)
				r.d:SetWidth(372 - x)
				r.d.ancho = 372 - x
				r.t:SetWidth(290 - x)
				r.t.ancho = 290 - x
				for _, o in ipairs({ r.icono, r.icono.borde, r.t, r.d, r.v }) do o:SetAlpha(e.marca and not e.va and 0.45 or 1) end
				r.nombre, r.notas = e.t, { e.id and not e.largo and e.d or e.largo or e.d, e.marca and (e.va and (e.quitar or "Clic para no venderlo.") or not e.va and (e.poner or "Clic para venderlo.")) or e.hacer and "Clic para verlo." or nil }
				r.icono:SetTexture(type(e.icono) == "string" and not e.icono:find("\\", 1, true) and I .. e.icono or e.icono or I .. "INV_Misc_QuestionMark")
				Z.nombre(r.t, e.t, 13)
				local d = e.d or ""
				local corta = d:gsub("^Hoy piden .-, pero lo normal es menos: a ese precio, el vendedor", "Lo normal es menos: el vendedor")
				Z.mejor(r.d, d, corta, corta:match("^(.-[^%d]%.) ") or corta) -- entera en el cartel
				r.v:SetText(e.val or "")
				r.v:SetTextColor(Z.hex(e.tono or Z.VERDE))
			end
		end
	end
	G.Animar.Suena(f, "cerrar")
	_G.GrimorioDeOroHoja = f
	table.insert(UISpecialFrames, "GrimorioDeOroHoja")
	f:Hide()
	return f
end
function E.Hoja(D)
	hoja = hoja or hacerHoja()
	Z.cerrarLista()
	hoja.datos, hoja.delLibro = D, G.Libro.Abierto()
	hoja.barra.n = 1
	hoja:Refrescar()
	hoja:Show()
	Z.sonar("abrir")
	return hoja
end

-- al cerrar el libro se va también lo que abriste desde él
function E.CerrarHoja() if hoja and hoja.delLibro then hoja:Hide() end end

-- ---- cartelito que aparece arriba y se va solo
local cartelito
function E.Cartelito(icono, t, d, son)
	if not cartelito then
		cartelito = Z.dialogo(UIParent, 380, 84)
		cartelito:SetPoint("TOP", 0, -150)
		cartelito:SetFrameStrata("FULLSCREEN_DIALOG")
		cartelito.i = Z.icono(cartelito, 40, 22, 22)
		cartelito.t = Z.sombra(en(cartelito, 74, 20, 15, Z.ORO, "LEFT", 284, nil, true))
		cartelito.d = Z.sombra(en(cartelito, 74, 40, 12, "FFFFFF", "LEFT", 284, 2))
		cartelito.luz = Z.imagen(cartelito, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "OVERLAY")
		cartelito.luz:SetBlendMode("ADD")
		cartelito.luz:SetPoint("TOPLEFT", 14, -14)
		cartelito.luz:SetPoint("BOTTOMRIGHT", -14, 14)
		cartelito.luz:SetAlpha(0)
		cartelito.sinCaer = true -- tiene su propio movimiento
		cartelito:SetScript("OnMouseUp", function(self) self:Hide() end)
		cartelito:SetScript("OnUpdate", function(self, dt)
			if self.yendo then return end
			self.falta = self.falta - dt
			-- baja desde arriba al aparecer, brilla una vez y se va apagándose
			local va = 12 - self.falta
			local q = A.Prendido() and math.min(1, va / 0.35) or 1
			self:SetPoint("TOP", 0, -150 + 26 * (1 - A.frena(q)))
			self:SetAlpha(math.max(0, math.min(1, q, self.falta / 0.6)))
			self.luz:SetAlpha(A.Prendido() and va < 0.9 and math.max(0, 0.75 * (1 - math.abs(va - 0.4) / 0.5)) or 0)
			if self.falta <= 0 then self:Hide() end
		end)
	end
	cartelito.falta = 12
	cartelito.i:SetTexture(I .. icono)
	cartelito.t:SetText(t)
	cartelito.t:SetTextColor(Z.hex(son == "no" and "FF7A50" or Z.ORO))
	cartelito.d:SetText(d)
	cartelito:Show()
	A.Cortar(cartelito) -- se mueve solo
	Z.sonar(son or "listo")
end

-- ---- próximo entrenador. La lista exacta, con precios, se anota sola al hablar con él.
-- Niveles con habilidades nuevas, de las tablas de WoW Forever (ForeverDB). Sin precio: eso lo dice el entrenador.
local NIVELES = { PALADIN = { 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 30, 32, 38, 42, 44, 46, 52, 54, 60 } }
local function enRangos(s) return (s:gsub("%(Rank (%d+)%)", "(Rango %1)")) end -- el juego a veces lo deja en inglés
local function leerEntrenador()
	if IsTradeskillTrainer and IsTradeskillTrainer() then return end
	local n = visible(GetNumTrainerServices()) or 0
	if n == 0 then return end
	local L, todos = {}, {}
	for k = 1, n do
		local nombre, tipo, icono, nivel, rango = GetTrainerServiceInfo(k)
		local costo, oficio = GetTrainerServiceCost(k)
		nombre, tipo, nivel, costo = visible(nombre), visible(tipo), visible(nivel), visible(costo)
		if oficio then return end
		if nombre and tipo ~= "header" then todos[#todos + 1] = enRangos(nombre .. (visible(rango) and visible(rango) ~= "" and " (" .. visible(rango) .. ")" or "")) end
		if nombre and tipo ~= "header" and tipo ~= "used" and type(costo) == "number" then
			rango = visible(rango)
			L[#L + 1] = { n = enRangos(nombre .. (rango and rango ~= "" and " (" .. rango .. ")" or "")), nv = nivel or 0, c = costo, i = visible(icono) }
		end
	end
	-- el maestro de armas y el de equitación enseñan poco y nada de lo que ya estaba: no pisan la lista de tu clase
	local antes, sirve = {}, false
	for _, s in ipairs(G.PJ.entrenador and G.PJ.entrenador.L or {}) do antes[enRangos(s.n)] = true end
	for _, s in ipairs(todos) do if antes[s] or not next(antes) and s:find("%(.+%)$") then sirve = true end end
	if not sirve then return end
	local todo = not GetTrainerServiceTypeFilter or visible(GetTrainerServiceTypeFilter("unavailable")) ~= false
	G.PJ.entrenador = { hora = time(), L = L, todo = todo }
	if G.Libro.Abierto() then G.Libro.Refrescar(true) end
end
-- { ahora = {...}, costo, proximo = {nv, costo, L}, exacto }
function E.Entrenador(nivel)
	local _, clase = UnitClass("player")
	nivel = nivel or UnitLevel("player") or 1
	local T, e = { ahora = {}, costo = 0, exacto = false }, G.PJ.entrenador
	if e then
		T.exacto = true
		local p
		for _, s in ipairs(e.L) do
			if s.nv <= nivel then
				T.ahora[#T.ahora + 1] = { n = enRangos(s.n), i = s.i, c = s.c, nv = s.nv }
				T.costo = T.costo + s.c
			elseif not p or s.nv < p.nv then p = { nv = s.nv, costo = s.c, L = { s } }
			elseif s.nv == p.nv then
				p.costo = p.costo + s.c
				p.L[#p.L + 1] = s
			end
		end
		T.proximo = p
	end
	if not T.proximo and not (e and e.todo and #e.L > 0) then
		for _, n in ipairs(NIVELES[clase] or {}) do
			if n > nivel then
				T.proximo = { nv = n }
				break
			end
		end
	end
	return T
end
local function verEntrenador()
	local T, F = E.Entrenador(), {}
	for _, s in ipairs(T.ahora) do F[#F + 1] = { icono = s.i, t = s.n, d = "Ya la podés aprender.", val = G.Plata(s.c / 100) } end
	local L = {}
	for _, s in ipairs(G.PJ.entrenador and G.PJ.entrenador.L or {}) do if s.nv > UnitLevel("player") then L[#L + 1] = s end end
	table.sort(L, function(a, b)
		if a.nv ~= b.nv then return a.nv < b.nv end
		return a.n < b.n
	end)
	for _, s in ipairs(L) do F[#F + 1] = { icono = s.i, t = enRangos(s.n), d = "Nivel " .. s.nv .. ".", val = G.Plata(s.c / 100) } end
	local p = T.proximo
	E.Hoja({ t = "Tu próximo instructor", filas = F, d = (T.exacto and "Precios de tu última visita, " .. Z.hora(G.PJ.entrenador.hora) .. ". " or "Hablá una vez con tu instructor de clase para registrar cada habilidad y su precio. ")
		.. (p and (p.costo and "Guardá " .. G.Plata(p.costo / 100) .. " para el nivel " .. p.nv .. "." or "Tu clase aprende cosas nuevas en el nivel " .. p.nv .. ".") or "") })
end
E.VerEntrenador = verEntrenador

-- ---- comida que te deja bien alimentado, ordenada por lo que le sirve a tu rama
local COMIDAS
function E.Comidas(R)
	if not COMIDAS then
		COMIDAS = {}
		for _, s in ipairs(G.Comidas) do
			local id, n, req, da, min, bebe = strsplit(";", s)
			local st, t = {}, {}
			for k, v in da:gmatch("(%a[%a]*5?)(%d+)") do
				if k == "mp" then k = "mp5" end
				st[k] = tonumber(v)
				t[#t + 1] = "+" .. v .. " " .. (G.NombreNumero[k] or k)
			end
			COMIDAS[#COMIDAS + 1] = { id = tonumber(id), n = n, req = tonumber(req), st = st, da = table.concat(t, " y "), min = min, bebe = bebe == "B" }
		end
	end
	local rama = G.MiRama()
	if not rama then return {} end
	local receta, L = {}, {}
	for _, r in ipairs(G.Base.rec or {}) do if r.p == "Cocina" then receta[r.id] = r end end
	for _, c in ipairs(COMIDAS) do
		if c.req <= R.P.nivel then
			local o = R.porId[c.id]
			local e = { c = c, v = G.Puntaje(c.st, rama.peso), hay = o and o.tot or 0, precio = 0 }
			local r = receta[c.id]
			e.receta = r
			e.cocina = r and R.P.sabe[r.rid] or false
			local q = R.pr(c.id)
			e.precio = q and q.F or 0
			if e.v > 0 then L[#L + 1] = e end
		end
	end
	return G.Motor.ordenar(L, function(a, b)
		if a.v ~= b.v then return a.v > b.v end
		local x, y = a.hay > 0 and 3 or a.cocina and 2 or a.precio > 0 and 1 or 0, b.hay > 0 and 3 or b.cocina and 2 or b.precio > 0 and 1 or 0
		if x ~= y then return x > y end
		return a.precio < b.precio
	end)
end
local function comoLaTengo(e)
	return e.hay > 0 and "Tenés " .. e.hay .. "." or e.cocina and "Sabés cocinarla." or e.precio > 0 and "En la subasta." or e.receta and "Se cocina, pero todavía no sabés la receta." or "Se consigue jugando."
end
-- la mejor que tenés a mano, y la mejor de todas las que podés conseguir hoy
function E.MejorComida(R)
	local mia, facil
	for _, e in ipairs(E.Comidas(R)) do
		if e.hay > 0 and not mia then mia = e end
		if (e.hay > 0 or e.cocina or e.precio > 0 and e.precio <= 0.02 * R.P.dinero) and not facil then facil = e end
	end
	return mia, facil
end
local function verComidas()
	local F = {}
	for _, e in ipairs(E.Comidas(G.R)) do
		if #F < 24 and (e.hay > 0 or e.cocina or e.precio > 0 or e.receta) then
			F[#F + 1] = { icono = C_Item.GetItemIconByID(e.c.id), id = e.c.id, t = e.c.n, d = e.c.da .. " durante " .. e.c.min .. " minutos. " .. comoLaTengo(e), val = e.precio > 0 and G.Plata(e.precio) or nil, hacer = function() G.Libro.Abrir() G.Libro.VerObjeto(e.c.id) end }
		end
	end
	E.Hoja({ t = "Comida recomendada", d = "Comé durante 10 segundos antes de salir. Primero, las que más le sirven a tu estilo de juego. Según las guías, además dan 5% más de experiencia por matar.", filas = F })
end
E.VerComidas = verComidas
-- Ajusta la decisión de lo que sirve para otra cosa: libranzas que te convienen, y 10 de tu mejor comida.
-- lo que tenés en las bolsas y es mejor que lo que llevás puesto: primero ponételo
-- de dos piezas iguales con distinto sufijo, la que de verdad conviene
local function esa(R, t)
	local m
	for _, o in ipairs(R.items) do if o.id == t.id and o.link == t.link and (not m or o.atado and not m.atado) then m = o end end -- de dos iguales, la ligada: la otra se puede vender
	return m or R.porId[t.id]
end
local function ponete(R)
	local ya = {} -- un anillo puede mejorar dos huecos: se aconseja una sola vez
	local llena = {} -- la ranura que ya tiene su consejo
	for r, L in pairs(R.equipo and R.equipo.por or {}) do
		local par = R.equipo.pareja[r]
		if par then -- primero la que va en esta mano según la mejor pareja
			local L2 = { par }
			for _, m in ipairs(L) do if m ~= par then L2[#L2 + 1] = m end end
			L = L2
		end
		if (r == 16 or r == 17) and R.equipo.pareja.hay and not par then L = {} end -- la mejor combinación con lo tuyo no usa nada para esta mano
		for _, m in ipairs(L) do
			local o = m.tuya and not ya[m.p.id] and esa(R, m.tuya)
			if o then
				ya[m.p.id] = true
				local donde, resto, vende = G.NombreRanura[r]:lower(), o.libre - 1, false
				if o.act == "Subasta" and o.real >= math.max(20, 0.1 * R.P.dinero) then
					vende = true
					o.why = "Te mejora (" .. donde .. "), pero en la subasta se paga mucho: unos " .. G.Plata(o.real) .. (o.tot > 1 and " por unidad. " or ". ") .. o.why
					-- la página de equipo dice lo mismo, en cada hueco donde aparece
					for _, L2 in pairs(R.equipo.por) do for _, m2 in ipairs(L2) do
						local c = m2.p.id == m.p.id and m2.tuya and m2.caminos[1]
						if c and c.tipo == "Ya la tenés" then c.d = (R.dias and "Hoy vale " or "Vale unos ") .. G.Plata(o.real) .. " en la subasta: podés venderla o ponértela." end
					end end
				elseif o.act ~= "Usar" and o.act ~= "Fabricar" and o.act ~= "Para profesiones" and not (o.esMision or G.PJ.nunca[o.id]) then
					if resto > 0 and o.act ~= "Guardar" then
						o.val, o.libre, o.why = o.val * resto / o.libre, resto, "Equipá uno (" .. donde .. "): te mejora. El resto: " .. o.why:gsub("^%u", string.lower)
					else o.act, o.val, o.sort, o.libre, o.why = "Usar", 0, 0, 0, "Equipalo (" .. donde .. ")" .. (m.pasa and " y pasá " .. m.pasa .. (r == 16 and " a la izquierda." or " a la derecha.") or ": es mejor que lo que llevás.") end
				end
				if not vende then
					llena[r] = o.act == "Usar" or resto > 0
					break
				end -- si esa conviene venderla, la siguiente también cuenta
			end
		end
	end
	-- con una mano vacía y la mejor pieza para vender: mientras tanto, la mejor de las que quedan
	local E_, tapa = R.equipo, false -- tapa: la que quedó es de dos manos
	for r = 16, E_ and 17 or 15 do
		local L = r == 16 and E_.armas or E_.izquierdas or {}
		-- en la izquierda también cuenta la derecha: si la que iba ahí se vende, la que llevás no cambia de mano
		local elegida = E_.pareja[r] or r == 17 and E_.pareja[16] or nil
		local o = elegida and elegida.tuya and #L > 0 and not tapa and not llena[r] and esa(R, elegida.tuya)
		if o and o.act == "Subasta" then
			for _, m in ipairs(L) do
				local otra = E_.pareja[33 - r]
				local q = m.p.id ~= elegida.p.id and not (otra and otra.p.id == m.p.id) and esa(R, m.tuya)
				if q and (q.act == "Al vendedor" or q.act == "Subasta" and q.real < math.max(20, 0.1 * R.P.dinero) or q.act == "Guardar") and not (q.esMision or G.PJ.nunca[q.id] or q.why:find("Es una herramienta", 1, true)) then
					q.act, q.val, q.sort, q.libre, q.why = "Usar", 0, 0, 0, "Equipalo (" .. G.NombreRanura[r]:lower() .. ") mientras vendés " .. G.Con(elegida.p.nombre, elegida.p.id) .. " en la subasta" .. (r == 16 and ": no te quedes sin arma." or ".")
					tapa = r == 16 and m.p.hueco == 16
					o = nil
					break
				end
			end
			-- la única arma, con la mano vacía: primero no quedarse sin arma
			if o and r == 16 then
				o.act, o.val, o.sort, o.libre, o.why = "Usar", 0, 0, 0, "Equipalo (" .. G.NombreRanura[r]:lower() .. "): " .. (R.dias and "hoy vale " or "vale unos ") .. G.Plata(o.real) .. " en la subasta, pero no te quedes sin arma. Vendelo ahí cuando tengas otra."
				tapa = elegida.p.hueco == 16
			end
		end
	end
end
-- bolsas que tenés guardadas y son más grandes que las que llevás puestas: van una por una en la más chica
local function ponerBolsas(R)
	local puestas, L = G.Juego.BolsasPuestas(), {}
	for id, o in pairs(R.porId) do
		local n = id > 0 and G.Juego.LugaresDe(id)
		if n and not (o.esMision or G.PJ.nunca[id]) and o.act ~= "Fabricar" and o.act ~= "Para profesiones" then L[#L + 1] = { o = o, n = n } end
	end
	G.Motor.ordenar(L, function(a, b)
		if a.n ~= b.n then return a.n > b.n end
		return a.o.id < b.o.id
	end)
	for _, x in ipairs(L) do
		local o, van, chica = x.o, 0, nil
		while van < o.tot and #puestas > 0 and x.n > puestas[1] do
			chica = chica or puestas[1]
			table.remove(puestas, 1)
			van = van + 1
		end
		if van > 0 then
			local por, resto = (van == 1 and "tiene " or "tienen ") .. x.n .. " lugares" .. (van == 1 and "" or " cada una") .. " y " .. (chica == 0 and "te queda un espacio para una bolsa." or "la más chica que llevás tiene " .. chica .. "."), o.libre - van
			if o.act == "Subasta" and o.real >= math.max(20, 0.1 * R.P.dinero) then o.why = "Te sirve (" .. por:sub(1, -2) .. "), pero en la subasta se paga mucho: unos " .. G.Plata(o.real) .. (o.tot > 1 and " por unidad. " or ". ") .. o.why
			elseif resto > 0 and o.act ~= "Guardar" and o.act ~= "Usar" then o.val, o.libre, o.why = o.val * resto / o.libre, resto, "Equipá " .. (van == 1 and "una" or van) .. ": " .. por .. " El resto: " .. o.why:gsub("^%u", string.lower)
			else o.act, o.val, o.sort, o.libre, o.why = "Usar", 0, 0, 0, (van == 1 and "Equipala: " or "Equipalas: ") .. por end
		end
	end
end
-- lo que ya tenés, te va a mejorar y todavía pide más nivel
local function guardaPronto(R)
	for _, m in ipairs(R.equipo and R.equipo.pronto or {}) do
		local o = R.porId[m.p.id]
		if o and (o.act == "Al vendedor" or o.act == "No vale la pena" or o.act == "Subasta" and o.real < math.max(20, 0.1 * R.P.dinero)) then
			o.act, o.val, o.sort, o.libre, o.why = "Guardar", 0, 0, 0, "Te va a mejorar (" .. G.NombreRanura[m.ranura]:lower() .. ") en el nivel " .. m.p.req .. "."
		end
	end
end
-- guerreros y paladines: conviene tener un escudo a mano para cuando toca aguantar los golpes en una mazmorra
local function guardaEscudo(R)
	local _, clase = UnitClass("player")
	if clase ~= "WARRIOR" and clase ~= "PALADIN" then return end
	local puesto = R.equipo and R.equipo.puesto and R.equipo.puesto[17]
	if puesto and puesto.pieza and puesto.pieza.tipo == "6" then return end
	local mejor, arm
	for id, o in pairs(R.porId) do
		local z = id > 0 and o.sePone and G.Pieza(id)
		if z and z.tipo == "6" and z.req <= R.P.nivel then
			if o.act == "Usar" then return end
			if not mejor or z.armadura > arm or z.armadura == arm and id < mejor.id then mejor, arm = o, z.armadura end
		end
	end
	if mejor and mejor.act == "Al vendedor" and mejor.libre == 1 then
		mejor.act, mejor.val, mejor.sort, mejor.libre, mejor.why = "Guardar", 0, 0, 0, "Es tu mejor escudo: conservalo por si te toca ser tanque en una mazmorra."
	end
end
function E.Reservar(R)
	R.porId = {}
	for _, o in ipairs(R.items) do if o.act ~= "" then R.porId[o.id] = R.porId[o.id] or o end end
	ponete(R)
	for _, o in ipairs(R.items) do -- el motivo de verdad, igual que en el cartel
		if o.act == "Al vendedor" and o.why:find("^No te mejora y ") then
			local no = G.SigueConEscudo(G.Pieza(o.id), R.equipo)
			local suma, r, p_ = G.ValorPieza(o.id, o.link)
			local antes = suma and R.equipo.puesto[r]
			if no then o.why = o.why:gsub("^No te mejora y ", no .. ", y ")
			elseif antes and antes.id and G.EsCasi({ suma = suma, ranura = r, p = p_ }, R.equipo) then o.why = o.why:gsub("^No te mejora y ", "Es casi igual a lo que llevás y ") end
		end
	end
	guardaPronto(R)
	guardaEscudo(R)
	ponerBolsas(R)
	if G.DB.sinComida then return end
	for _, e in ipairs(E.Encargos(R)) do
		if e.tengo > 0 then
			local o = R.porId[e.lib]
			if o and o.act ~= "Guardar" then o.act, o.val, o.sort, o.libre, o.why = "Usar", 0, 0, 0, "Encargo: te piden " .. e.n .. " × " .. e.nombre .. " y te pagan hasta " .. G.Plata(e.premio) .. "." end
		end
	end
	local mia = E.MejorComida(R)
	local o = mia and R.porId[mia.c.id]
	if not o then return end
	if o.act == "Usar" then o.why = "Tu mejor comida: " .. mia.c.da .. ". Comela antes de salir."
	elseif (o.act == "Subasta" or o.act == "Al vendedor" or o.act == "No vale la pena") and o.libre > 0 then
		if o.libre <= 10 then
			o.act, o.val, o.sort, o.libre, o.why = "Guardar", 0, 0, 0, "Tu mejor comida: " .. mia.c.da .. ". Comela antes de salir."
		else
			o.val = o.val * (o.libre - 10) / o.libre
			o.libre = o.libre - 10
			o.why = "Reservá 10 para tu uso (" .. mia.c.da .. "). " .. o.why
		end
	end
end

-- ---- encargos de artesano: libranzas que tenés o que conviene comprar
local PREMIO = { [10] = 100, [20] = 250, [35] = 600 } -- hasta cuánto pagan, en platas, según las guías
-- una libranza no es basura: se entrega una sola vez, junto con lo que pide, y pagan mucho más que un vendedor
function G.DeEncargo(id, P)
	local s = G.Encargos[id]
	if not s then return end
	local mision, pide, n, nivel = strsplit(";", s)
	if visible(C_QuestLog.IsQuestFlaggedCompleted(tonumber(mision))) then return end
	nivel, n = tonumber(nivel), tonumber(n)
	local q = C_Item.GetItemInfo(tonumber(pide)) or (G.Pieza(tonumber(pide)) or {}).nombre or "lo que pide"
	return "Es un encargo: entregalo con " .. (n > 1 and n .. " × " or "") .. q .. " y pagan hasta " .. G.Plata(PREMIO[nivel] or 0) .. "." .. (nivel > P.nivel and " Desde el nivel " .. nivel .. "." or "")
end
function E.Encargos(R)
	local L, a = {}, Auctionator and Auctionator.API and Auctionator.API.v1
	local porProducto = {}
	for _, r in ipairs(G.Base.rec or {}) do if r.id > 0 and R.P.sabe[r.rid] then porProducto[r.id] = r end end
	for lib, s in pairs(G.Encargos) do
		local mision, id, n, nivel = strsplit(";", s)
		mision, id, n, nivel = tonumber(mision), tonumber(id), tonumber(n), tonumber(nivel)
		if nivel <= R.P.nivel and not visible(C_QuestLog.IsQuestFlaggedCompleted(mision)) then
			local tengo = 0
			for _, o in ipairs(R.items) do if o.id == lib then tengo = tengo + o.q end end
			local precio = 0
			if tengo == 0 and a and a.GetAuctionPriceByItemID then
				local ok, v = pcall(a.GetAuctionPriceByItemID, "GrimorioDeOro", lib)
				precio = ok and type(v) == "number" and v / 100 or 0
			end
			if tengo > 0 or precio > 0 then
				local q, o = R.pr(id), R.porId[id]
				local hay = o and o.tot or 0
				local cuesta = hay >= n and 0 or q and (q.F or 0) * n or 0
				local gana = (PREMIO[nivel] or 0) - cuesta - precio
				if (hay >= n or porProducto[id] or cuesta > 0) and gana > 0 then
					L[#L + 1] = { lib = lib, id = id, n = n, tengo = tengo, hay = hay, receta = porProducto[id], cuesta = cuesta, precio = precio, gana = gana, premio = PREMIO[nivel], nombre = q and q.nombre or C_Item.GetItemInfo(id) or "" }
				end
			end
		end
	end
	return G.Motor.ordenar(L, function(x, y)
		if (x.tengo > 0) ~= (y.tengo > 0) then return x.tengo > 0 end
		return x.gana > y.gana
	end)
end
local function verEncargos()
	local F = {}
	for _, e in ipairs(E.Encargos(G.R)) do
		F[#F + 1] = { icono = C_Item.GetItemIconByID(e.id), id = e.lib, t = e.nombre, val = "hasta " .. G.Plata(e.gana),
			d = (e.tengo > 0 and "Ya tenés la libranza. " or "La libranza está a " .. G.Plata(e.precio) .. ". ") .. (e.hay >= e.n and "El objeto ya lo tenés." or e.receta and "Lo sabés fabricar." or "El objeto cuesta " .. G.Plata(e.cuesta) .. "."), hacer = function() G.Libro.Abrir() G.Libro.VerObjeto(e.id) end }
	end
	E.Hoja({ t = "Encargos de artesano", d = "Entregá la libranza junto con lo que pide y recibí el pago. Cada una se hace una sola vez. Al aceptarla, el mapa indica a quién entregarla.", filas = F })
end

-- ---- vender a un NPC lo que el libro marca "Al vendedor". Siempre pregunta antes, y de a 12 para poder recomprar todo.
local function paraNPC()
	local L, usado, R = {}, {}, G.R
	if not R then return L end
	for bolsa = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5 do
		for hueco = 1, C_Container.GetContainerNumSlots(bolsa) or 0 do
			local i = C_Container.GetContainerItemInfo(bolsa, hueco)
			local o = i and i.itemID and not i.isLocked and not i.hasNoValue and R.De(i.itemID, i.hyperlink)
			if o and o.act == "Al vendedor" and not G.PJ.nunca[o.id] and (i.quality or 1) <= 2 and (o.npc or 0) > 0 then
				local n = i.stackCount or 1
				usado[o] = usado[o] or 0
				if usado[o] + n <= o.libre then
					usado[o] = usado[o] + n
					L[#L + 1] = { bolsa = bolsa, hueco = hueco, id = o.id, n = n, link = i.hyperlink, nombre = o.nombre, icono = i.iconFileID, val = n * o.npc, why = o.why, dudo = i.isBound and (i.quality or 1) > 0 }
				end
			end
		end
	end
	return G.Motor.ordenar(L, function(a, b) return a.val > b.val end)
end
E.ParaNPC = paraNPC
local vender
local MAXIMO = 12 -- lo que entra en la pestaña de recompra
local fuera = {} -- lo que tildaste o destildaste: queda así hasta que salgas del juego
local function clave(x) return x.link or x.id end
-- el equipo ligado a vos arranca sin tildar: capaz lo usás para otra cosa
local function afuera(x)
	if fuera[clave(x)] == nil then return x.dudo or false end
	return fuera[clave(x)]
end
-- lo que se vendería ahora mismo: lo tildado, hasta 12
local function tildado()
	local L, suma, quedan, T = {}, 0, 0, paraNPC()
	for _, x in ipairs(T) do
		if not afuera(x) then
			if #L < MAXIMO then
				L[#L + 1] = x
				suma = suma + x.val
				x.va = true
			else quedan = quedan + 1 end
		end
	end
	return L, suma, quedan, T
end
local function cosas(n) return n .. (n == 1 and " cosa" or " cosas") end
local function preguntarVenta(seguir)
	local L, suma, quedan, T = tildado()
	if #T == 0 then return G.Decir("No hay nada para llevar al vendedor.") end
	local F = {}
	for k, x in ipairs(T) do
		F[k] = { icono = x.icono, link = x.link, id = x.id, t = x.n .. " × " .. x.nombre, d = x.why, val = G.Plata(x.val), va = x.va, marca = function()
			if not x.va and not afuera(x) then return G.Decir("Vendo hasta " .. MAXIMO .. " por vez, para que puedas recuperar todo. Este va en la próxima.") end
			fuera[clave(x)] = not afuera(x)
			Z.sonar(afuera(x) and "soltar" or "boton")
			preguntarVenta(true)
			E.BotonVender()
		end }
	end
	local D = { t = "Elegí qué vender", d = "Desmarcá lo que quieras conservar. Si te arrepentís, podés recuperarlo en la pestaña de recompra." .. (quedan > 0 and " Vendo de a " .. MAXIMO .. ": " .. (quedan == 1 and "queda 1" or "quedan " .. quedan) .. " para la próxima." or ""), filas = F, nada = #L == 0,
		boton = #L == 0 and "Nada seleccionado" or "Vender " .. cosas(#L) .. " por " .. G.Plata(suma), no = "No",
		alTocar = function()
			if not (MerchantFrame and MerchantFrame:IsShown()) then return G.Decir("Se cerró el vendedor: no vendí nada.") end
			local n, total = 0, 0
			for _, x in ipairs(L) do
				local i = C_Container.GetContainerItemInfo(x.bolsa, x.hueco)
				if i and i.itemID == x.id and i.stackCount == x.n and i.hyperlink == x.link and not i.isLocked then
					C_Container.UseContainerItem(x.bolsa, x.hueco)
					n, total = n + 1, total + x.val
				end
			end
			G.Decir("Vendí " .. cosas(n) .. " por " .. G.Plata(total) .. ".")
			C_Timer.After(1.5, E.BotonVender)
		end }
	if seguir and hoja and hoja:IsShown() then
		hoja.datos = D
		hoja:Refrescar()
	else E.Hoja(D) end
end
function E.BotonVender()
	if not (MerchantFrame and MerchantFrame:IsShown()) or G.DB.sinVender then
		if vender then vender:Hide() end
		return
	end
	if not vender then
		vender = Z.boton(MerchantFrame, 0, 0, 210, 26, "", nil, function() preguntarVenta() end, 12)
		vender:ClearAllPoints()
		vender:SetPoint("BOTTOM", MerchantFrame, "TOP", 10, 2)
		Z.ayuda(vender, "Vender con el Grimorio", "Te muestro la lista, elegís qué incluir y vendo solo cuando confirmás. Los objetos protegidos nunca aparecen.")
	end
	local L, suma, _, T = tildado()
	vender:SetShown(#T > 0)
	vender:Poner(#L == 0 and "Elegir qué vender" or "Vender " .. cosas(#L) .. " por " .. G.Plata(suma))
end

-- ---- bolsas llenas: lo que menos vale por lugar
local function libres() return visible(C_Container.CalculateTotalNumberOfFreeBagSlots()) or 99 end
local PUEDE = { ["Al vendedor"] = "Llevala al vendedor.", ["Subasta"] = "Va a la subasta.", ["No vale la pena"] = "No tiene valor: podés destruirla." }
local function verBolsas()
	local huecos, F = {}, {}
	for bolsa = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5 do
		for hueco = 1, C_Container.GetContainerNumSlots(bolsa) or 0 do
			local i = C_Container.GetContainerItemInfo(bolsa, hueco)
			local o = i and i.itemID and G.R.De(i.itemID, i.hyperlink)
			if o then huecos[o] = (huecos[o] or 0) + 1 end
		end
	end
	local L = {}
	for o, n in pairs(huecos) do if PUEDE[o.act] and o.libre > 0 then L[#L + 1] = { o = o, n = n, v = o.val / n } end end
	table.sort(L, function(a, b)
		if a.v ~= b.v then return a.v < b.v end
		return a.o.id < b.o.id
	end)
	for k = 1, math.min(20, #L) do
		local x = L[k]
		F[k] = { icono = x.o.icono, link = x.o.link, id = x.o.id, t = x.o.bolsas .. " × " .. x.o.nombre, d = (x.n == 1 and "Ocupa 1 espacio. " or "Ocupa " .. x.n .. " lugares. ") .. PUEDE[x.o.act], val = G.Plata(x.o.val), hacer = function() G.Libro.Abrir() G.Libro.VerObjeto(x.o.id) end }
	end
	E.Hoja({ t = "Liberar espacio en las bolsas", d = "Te quedan " .. libres() .. " espacios. Primero, lo que menos vale por espacio ocupado. No aparecen los objetos de misión ni los que reservás para tus profesiones.", filas = F })
end

-- ---- antes de salir de la ciudad
local CAPITALES = { ["Ciudad de Ventormenta"] = true, ["Forjaz"] = true, ["Darnassus"] = true, ["Orgrimmar"] = true, ["Cima del Trueno"] = true, ["Entrañas"] = true }
local function desgaste()
	local peor = 1
	for k = 1, 18 do
		local a, b = GetInventoryItemDurability(k)
		a, b = visible(a), visible(b)
		if a and b and b > 0 then peor = math.min(peor, a / b) end
	end
	return peor
end
function E.Salida(R)
	local F = {}
	local function mas(icono, t, d, val, hacer) F[#F + 1] = { icono = icono, t = t, d = d, val = val and val > 0 and G.Plata(val) or nil, hacer = hacer } end
	local function ir(n) return function() G.Libro.Abrir(n) end end
	local banco = 0
	for _, o in ipairs(R.items) do if o.act == "Subasta" and o.banco > 0 and o.tot > 0 then banco = banco + 1 end end
	if banco > 0 then mas("INV_Box_02", "Retirá del banco", banco == 1 and "Un objeto que conviene vender en la subasta." or banco .. " objetos que conviene vender en la subasta.", nil, ir("Bolsas y banco")) end
	if (R.plan[1].val or 0) > 0 then mas("INV_Misc_Coin_01", "Vendé en la subasta", R.plan[1].d, R.plan[1].val, ir("Bolsas y banco")) end
	if (R.suma["Al vendedor"] or 0) > 0 then mas("INV_Misc_Bag_10_Blue", "Llevá al vendedor", "Sobre su ventana hay un botón que vende todo junto, con tu confirmación.", R.suma["Al vendedor"], ir("Bolsas y banco")) end
	if HasNewMail() then mas("INV_Letter_15", "Pasá por el correo", "Tenés correo sin leer: puede ser el oro de una venta.") end
	local T = E.Entrenador()
	if T.exacto and #T.ahora > 0 then mas("INV_Misc_Book_11", "Visitá a tu instructor", #T.ahora == 1 and "Tenés una habilidad para aprender." or "Tenés " .. #T.ahora .. " habilidades para aprender.", T.costo / 100, verEntrenador) end
	for _, o in ipairs(R.items) do if o.act == "Aprender" then mas("INV_Scroll_03", "Aprendé " .. o.nombre, "Está en tus bolsas: hacé clic derecho para aprenderla.") break end end
	for n, s in pairs(G.PJ.sigo) do mas(G.IconoProf[n], "Comprá para " .. n, "Consultá la lista de compras de tu plan.", nil, function() G.Libro.Abrir() G.Libro.VerProfesion(n, 3) end) end
	local d = desgaste()
	if d < 0.7 then mas("Trade_BlackSmithing", "Repará tu equipo", "Tu pieza más gastada está al " .. math.floor(d * 100) .. "%. Si se rompe, pierde sus estadísticas.") end
	local mia, facil = E.MejorComida(R)
	if facil then mas("INV_Misc_Food_15", "Llevá comida", (mia or facil).c.n .. ": " .. (mia or facil).c.da .. ". " .. comoLaTengo(mia or facil), nil, verComidas) end
	if libres() <= 6 then mas("INV_Misc_Bag_08", "Liberá espacio", "Te quedan " .. libres() .. " espacios en las bolsas.", nil, verBolsas) end
	return F
end
local function verSalida() E.Hoja({ t = "Antes de salir de la ciudad", d = "Lo que te conviene hacer ahora, en este orden. Hacé clic en una línea para ver el detalle.", filas = E.Salida(G.R) }) end
E.VerSalida = verSalida

-- ---- "Para tener en cuenta", en Inicio
function G.Avisos(R)
	local A, nv = {}, R.P.nivel
	local function mas(peso, icono, t, d, hacer, largo) A[#A + 1] = { peso = peso + #A / 100, icono = icono, t = t, d = d, hacer = hacer, largo = largo } end
	local T = E.Entrenador()
	local p = T.proximo
	if #T.ahora > 0 then mas(1, "INV_Misc_Book_11", #T.ahora == 1 and "Tenés una habilidad para aprender" or "Tenés " .. #T.ahora .. " habilidades para aprender", "Con tu instructor, por " .. G.Plata(T.costo / 100) .. (T.costo / 100 > R.P.dinero and ". Hoy no tenés oro para todas." or "."), verEntrenador)
	elseif p then mas(p.nv - nv <= 1 and 1.5 or 3, "INV_Misc_Book_11", "Próximo instructor: nivel " .. p.nv, p.costo and (p.costo / 100 <= R.P.dinero and "Guardá " .. G.Plata(p.costo / 100) .. ": ya los tenés." or "Guardá " .. G.Plata(p.costo / 100) .. ". Te faltan " .. G.Plata(p.costo / 100 - R.P.dinero) .. ".") or "Hablá con tu instructor una vez para saber cuánto oro reservar.", verEntrenador)
	elseif not G.PJ.entrenador and nv < 60 then mas(3, "INV_Misc_Book_11", "Pasá por tu instructor de clase", "Hablá con él una vez para registrar cada habilidad, su nivel y su precio.", verEntrenador) end
	local S = CAPITALES[R.P.zona] and #E.Salida(R) or 0
	if S > 0 then mas(2, "INV_Misc_Map_01", "Antes de salir de " .. R.P.zona, S == 1 and "Tenés una tarea pendiente acá. Clic para verla." or "Tenés " .. S .. " tareas pendientes acá. Clic para ver la lista.", verSalida) end
	local l = libres()
	if l <= 4 then mas(0, "INV_Misc_Bag_08", l == 0 and "Tenés las bolsas llenas" or l == 1 and "Te queda 1 espacio en las bolsas" or "Te quedan " .. l .. " espacios en las bolsas", "Clic para ver qué conviene quitar primero.", verBolsas) end
	local mia, facil = E.MejorComida(R)
	if facil then mas(4, "INV_Misc_Food_15", mia and mia.v >= facil.v and "Comé antes de salir: " .. mia.c.n or "Comida recomendada: " .. facil.c.n, facil.c.da .. ". " .. comoLaTengo(facil), verComidas) end
	local L = E.Encargos(R)
	if #L > 0 then mas(L[1].tengo > 0 and 2.5 or 5, "INV_Scroll_03", #L == 1 and "Un encargo que te conviene" or #L .. " encargos que te convienen", L[1].nombre .. ": ganás hasta " .. G.Plata(L[1].gana) .. ".", verEncargos) end
	local mejor
	for _, d in ipairs(R.prof) do
		local meta = d.nivel < 150 and 150 or d.nivel < 225 and 225 or d.nivel < 300 and 300
		if meta and meta <= d.tope and (not mejor or meta - d.nivel < mejor[2]) then mejor = { d.nombre, meta - d.nivel, meta } end
	end
	if mejor and mejor[2] <= 15 then mas(6, G.IconoProf[mejor[1]], mejor[1] .. ": " .. (mejor[2] == 1 and "te falta 1 punto" or "te faltan " .. mejor[2] .. " puntos"), "Al llegar a " .. mejor[3] .. " ganás un punto de legado para toda tu cuenta.", function() G.Libro.VerProfesion(mejor[1], 3) end) end
	-- los rangos y la montura, juntos en su página
	local x = G.Viene.Aviso(R)
	if x then mas(x.listo and x.oro <= 0 and 2.7 or x.nv - nv <= 3 and 3.5 or 7, "INV_Misc_PocketWatch_01", "Próximo: " .. x.corto, x.listo and (x.oro > 0 and "Solo te falta el oro: " .. G.Plata(x.oro) .. ". Clic para ver dónde." or x.junta and "Ya podés hacer la misión. Clic para ver qué llevar y dónde." or "Ya podés aprenderlo. Clic para ver cuánto cuesta y dónde.") or "Te falta" .. (x.solo1 and " " or "n ") .. x.queFalta .. ". Clic para ver cuánto cuesta y dónde.", function() G.Libro.Ir("Lo que viene") end) end
	-- solo para quien mantiene el libro (/grimorio autor): el resto ve en Info con qué versión se probó
	local juego = G.DB.autor and G.Juego.visible((GetBuildInfo()))
	if juego and juego ~= G.PROBADO then mas(0.5, "INV_Gizmo_02", "El juego se actualizó a la " .. juego, "Este libro se probó con la " .. G.PROBADO .. ". Puede haber precios o recetas cambiados.", function() G.Libro.Ir("Info") end) end
	table.sort(A, function(a, b) return a.peso < b.peso end)
	return A
end

-- ---- lista de compras en Auctionator. Nunca usa el nombre de una lista tuya: siempre empieza con "Grimorio: ".
-- Antes de crear la lista: cuánto sale, qué conviene comprarle a un vendedor y qué querés llevar.
local sinLlevar = {}
local vuelveElLibro
-- la solapa de compras de Auctionator, con la lista recién creada a la vista. Devuelve si pudo.
local function abrirCompras(nombre)
	local b = _G.AuctionatorTabs_Shopping
	if not (b and b.IsShown and b:IsShown()) then return false end
	return (pcall(b.Click, b))
end
local function crearLista(prof, F)
	local a = Auctionator and Auctionator.API and Auctionator.API.v1
	if not (AuctionHouseFrame and AuctionHouseFrame:IsShown()) then return E.Cartelito("INV_Misc_Coin_02", "Primero abrí la casa de subastas", "Hablá con un subastador. Con su ventana abierta, tocá otra vez \"Pasar a Auctionator\" en este libro.", "no") end
	local L, nombre = {}, "Grimorio: " .. prof
	for _, x in ipairs(F) do
		local ok, s = pcall(a.ConvertToSearchString, "GrimorioDeOro", { searchString = x.nombre, isExact = true, quantity = x.n })
		if ok and s then L[#L + 1] = s end
	end
	local ok, e = pcall(a.CreateShoppingList, "GrimorioDeOro", nombre, L)
	if ok then
		local abierta = abrirCompras(nombre)
		local tapa = G.Libro.AlLado(AuctionHouseFrame) == false
		E.Cartelito("INV_Misc_Coin_02", "La lista ya está en Auctionator", (abierta and "Se llama \"" or "Tocá la solapa Compras, abajo: se llama \"") .. nombre .. "\"." .. (tapa and " El libro vuelve al cerrar la subasta." or ""), "aprender")
		-- en una pantalla donde no entran los dos, el libro deja lugar y vuelve solo, como con el mapa
		if tapa then
			G.Libro.Ventana():Hide()
			vuelveElLibro = true
		end
		return true
	else G.Decir("Auctionator no aceptó la lista: " .. tostring(e)) end
end
E.PasarLista = crearLista
-- { nombre, id, n, sub (cada uno en la subasta), npc = { precio, vendedor }, receta }
local function paraComprar(faltan, aprender)
	local F = {}
	local function mas(nombre, id, n, para)
		n = math.max(1, math.ceil(n - 1e-9))
		local q, v = id and G.R.pr(id), id and G.Vende(id)
		F[#F + 1] = { nombre = nombre, id = id, n = n, para = para, sub = q and q.F or 0, npc = v and G.CobraNPC(id) and { G.CobraNPC(id), v, pocas = select(2, G.CobraNPC(id)) } or nil }
	end
	for _, r in ipairs(aprender) do
		local z = r.receta
		local nombre = (z.scroll or 0) > 0 and visible((C_Item.GetItemInfo(z.scroll)))
		-- la receta va a la lista solo si conviene comprarla en la subasta
		if nombre and z.viaje and z.viaje.modo == "Subasta" then F[#F + 1] = { nombre = nombre, id = z.scroll, n = 1, sub = z.viaje.sub, receta = true } end
	end
	for _, m in ipairs(faltan) do
		local q = m.q
		if m.partes then for _, z in ipairs(m.partes) do if z.falta > 1e-9 then mas(z.q.nombre, z.id, z.falta, m.para) end end
		elseif q.L and q.L:sub(-3) == "vos" and q.c1 then -- esto lo hacés vos: se compra con qué hacerlo
			mas(q.c1, q.i1, m.falta * q.r1, m.para)
			if q.c2 then mas(q.c2, q.i2, m.falta * q.r2, m.para) end
		else mas(q.nombre, q.id, m.falta, m.para) end
	end
	return F
end
function G.HayParaAuctionator(faltan, aprender) return #paraComprar(faltan, aprender) > 0 end
function G.ListaAuctionator(prof, faltan, aprender, toda, seguir, alPasar) -- alPasar: qué hacer cuando la lista ya quedó en Auctionator
	local a = Auctionator and Auctionator.API and Auctionator.API.v1
	if not (a and a.CreateShoppingList and a.ConvertToSearchString) then return G.Decir("No encuentro Auctionator.") end
	if not seguir then sinLlevar = {} end
	local F, filas, van, subasta, npc, sin = paraComprar(faltan, aprender or {}), {}, {}, 0, 0, 0
	if #F == 0 then return G.Decir("No necesitás comprar nada en la subasta.") end
	for k, x in ipairs(F) do
		local c = x.npc and x.npc[1]
		local pocas = c and x.npc.pocas and x.n > 1 and x.sub > 0 and c <= x.sub -- más barato, pero el vendedor no llega a la cantidad: va a la lista igual
		local mejorNPC = c and (x.sub <= 0 or c <= x.sub) and not pocas
		if sinLlevar[x.nombre] == nil then sinLlevar[x.nombre] = mejorNPC or false end
		local va = not sinLlevar[x.nombre]
		if va then
			van[#van + 1] = x
			subasta = subasta + x.n * x.sub
			if x.sub <= 0 then sin = sin + 1 end
		elseif c then npc = npc + x.n * c end
		local v = x.npc and x.npc[2]
		local d = mejorNPC and "Lo vende " .. v[1] .. " a " .. G.Plata(c) .. (x.sub > 0 and ". En la subasta, a " .. G.Plata(x.sub) or "") .. "."
			or x.sub > 0 and (x.n == 1 and "En la subasta, desde " .. G.Plata(x.sub) .. "." or "En la subasta, desde " .. G.Plata(x.sub) .. " cada uno.") or (G.R.dias and "Hoy no lo vi en la subasta: no sé cuánto cuesta." or "No tengo su precio de subasta.")
		local todo = d -- entero, para el cartel
		if pocas then
			d = "En la subasta, desde " .. G.Plata(x.sub) .. ". Un vendedor tiene pocas, a " .. G.Plata(c) .. "."
			todo = d .. " Es " .. v[1] .. ", en " .. v[2] .. "."
		end
		filas[k] = { icono = x.id and C_Item.GetItemIconByID(x.id) or "INV_Misc_QuestionMark", id = x.id, t = x.n .. " × " .. x.nombre, d = d, largo = x.para and todo .. "\n" .. x.para or mejorNPC and d .. " " .. v[1] .. " está en " .. v[2] .. "." or todo, val = va and (x.sub > 0 and G.Plata(x.n * x.sub) or "") or c and G.Plata(x.n * c) or "",
			tono = mejorNPC and va and "8F1A0A" or nil, va = va, quitar = "Clic para no llevarlo a la lista.", poner = "Clic para llevarlo a la lista.", marca = function()
				sinLlevar[x.nombre] = va
				Z.sonar(va and "soltar" or "boton")
				G.ListaAuctionator(prof, faltan, aprender, toda, true, alPasar)
			end }
	end
	-- con el oro que tenés
	local t = "Subasta: desde " .. G.Plata(subasta) .. (npc > 0 and ". Vendedores: " .. G.Plata(npc) or "") .. ". " .. (subasta + npc > G.R.P.dinero and "Hoy no te alcanza. " or "")
		.. (sin > 0 and "Falta el precio de " .. sin .. ". " or "") .. "Si llevás muchos, el precio va subiendo." .. (toda and " Para la ruta entera pueden sobrarte." or "")
	local D = { t = "Lista de compras: " .. prof, d = t, filas = filas, nada = #van == 0, boton = #van == 0 and "Nada seleccionado" or "Pasar " .. (#van == 1 and "1 compra" or #van .. " compras") .. " a Auctionator", no = "Cancelar",
		alTocar = function() if crearLista(prof, van) and alPasar then alPasar() end end }
	if seguir and hoja and hoja:IsShown() then
		hoja.datos = D
		return hoja:Refrescar()
	end
	return E.Hoja(D)
end

-- de a cuántas vende cada cosa un vendedor: si el juego dice otra cosa que mis datos, vale la del juego
function E.Pilas()
	for k = 1, visible(GetMerchantNumItems()) or 0 do
		local id, n = visible(GetMerchantItemID and GetMerchantItemID(k)), nil
		if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
			local i = C_MerchantFrame.GetItemInfo(k)
			n = i and visible(i.stackCount)
		elseif GetMerchantItemInfo then n = visible((select(4, GetMerchantItemInfo(k)))) end
		if type(id) == "number" and type(n) == "number" and n >= 1 and G.Base.obj[id] then
			if n ~= (G.Pila[id] or 1) then
				G.DB.pila = G.DB.pila or {}
				G.DB.pila[id] = n
			elseif G.DB.pila then G.DB.pila[id] = nil end
		end
	end
end

-- ---- recompensas de misión: cuál elegir y por qué
local premio
local function opciones()
	local L, faltan = {}, false
	for k = 1, GetNumQuestChoices() or 0 do
		local nombre, icono, n, calidad = GetQuestItemInfo("choice", k)
		local link = visible(GetQuestItemLink("choice", k))
		nombre = visible(nombre)
		if not link or not nombre or nombre == "" then faltan = true else
			local id = tonumber(link:match("item:(%d+)"))
			local v, r, p, _, _, _, sube = G.ValorPieza(id, link)
			local npc = visible((select(11, C_Item.GetItemInfo(link))))
			if not npc then faltan = true end
			local venta = (npc or 0) / 100 * (visible(n) or 1)
			local q = p and p.liga ~= "P" and G.PrecioDe(id) * 0.95 or not p and G.R and G.R.pr(id) and (G.R.pr(id).F or 0) * 0.95 * (visible(n) or 1) or 0
			L[#L + 1] = { k = k, id = id, nombre = nombre, icono = visible(icono), n = visible(n) or 1, calidad = visible(calidad) or 1, suma = v, pega = sube, ranura = r, p = p, venta = math.max(venta, q), subasta = q > venta }
		end
	end
	return L, faltan
end
-- devuelve la elegida, y un texto con el porqué
function E.ElegirPremio(L)
	local m
	for _, o in ipairs(L) do if (o.suma or 0) > 0.5 and (not m or o.suma > m.suma) then m = o end end
	if m then
		local e = G.R and G.R.equipo
		local antes = e and e.puesto[m.ranura]
		local espera = m.p.req > (UnitLevel("player") or 1)
		return m, G.FraseDe({ suma = m.suma, ranura = m.ranura, p = m.p, vacio = not (antes and antes.id) }, antes and antes.nombre and antes.nombre ~= "" and antes.nombre or "la que llevás") .. (espera and ". La vas a poder usar en el nivel " .. m.p.req .. "." or "."), true
	end
	for _, o in ipairs(L) do if o.venta > 0 and (not m or o.venta > m.venta) then m = o end end
	if m then return m, "Ninguna mejora tu equipo. Esta es la que más vale: unos " .. G.Plata(m.venta) .. (m.subasta and " en la subasta." or " con un vendedor.") end
	return nil, "Ninguna mejora tu equipo ni tiene valor: elegí la que prefieras."
end
local intentos = 0
local function mostrarPremio()
	if premio then premio:Hide() end
	if G.DB.sinRecompensas or not (QuestFrame and QuestFrame:IsShown()) then return end
	if (GetNumQuestChoices() or 0) < 2 then return end
	local L, faltan = opciones()
	if faltan and intentos < 8 then
		intentos = intentos + 1
		return C_Timer.After(0.4, mostrarPremio)
	end
	if #L == 0 then return end
	if not premio then
		premio = Z.dialogo(UIParent, 280, 142)
		premio.i = Z.icono(premio, 36, 22, 42)
		premio.a = Z.sombra(en(premio, 22, 18, 13, Z.ORO, "LEFT", 236, nil, true))
		premio.a:SetText("El Grimorio recomienda")
		premio.t = Z.sombra(en(premio, 68, 42, 13, "FFFFFF", "LEFT", 192, 2))
		premio.d = Z.sombra(en(premio, 22, 84, 11, "F0E0B8", "LEFT", 238, 4))
		premio.tilde = premio:CreateTexture(nil, "OVERLAY")
		premio.tilde:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
		premio.tilde:SetSize(24, 24)
	end
	local m, por = E.ElegirPremio(L)
	premio:SetParent(QuestFrame)
	premio:ClearAllPoints()
	premio:SetPoint("TOPLEFT", QuestFrame, "TOPRIGHT", 0, -30)
	premio.t:SetText(m and m.nombre or "Cualquiera")
	premio.i:SetTexture(m and m.icono or I .. "INV_Misc_QuestionMark")
	premio.d:SetText(por)
	premio.tilde:Hide()
	local botones = m and QuestInfoFrame and QuestInfoFrame.rewardsFrame and QuestInfoFrame.rewardsFrame.RewardButtons
	for _, b in ipairs(type(botones) == "table" and botones or {}) do
		if b.type == "choice" and b:IsShown() and b:GetID() == m.k then
			premio.tilde:SetParent(b)
			premio.tilde:ClearAllPoints()
			premio.tilde:SetPoint("TOPLEFT", b, "TOPLEFT", -8, 8)
			premio.tilde:Show()
		end
	end
	premio:Show()
end
local function esconderPremio()
	if premio then
		premio:Hide()
		premio.tilde:Hide()
	end
end

-- ---- marca de color en los objetos de las bolsas (apagada hasta que la prendas en Opciones)
-- El cuadrito se anota acá y nunca adentro del botón: lo que escribe un add-on en algo del juego queda a su nombre, y el juego puede bloquearlo.
local botones, cuadritos = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local function marcar(b, id, link)
	botones[b] = { id, link }
	local o = G.DB.marcas and id and G.R and G.R.De(id, link)
	local h = o and Z.COLOR[o.act]
	local m = cuadritos[b]
	if not h then
		if m then m:Hide() end
		return
	end
	if not m then
		m = CreateFrame("Frame", nil, b)
		m:SetSize(11, 11)
		m:SetPoint("TOPLEFT", 2, -2)
		m:SetFrameLevel(b:GetFrameLevel() + 5)
		Z.color(m, "BACKGROUND", "000000", 0.9):SetAllPoints()
		m.c = Z.color(m, "ARTWORK", h)
		m.c:SetPoint("TOPLEFT", 2, -2)
		m.c:SetPoint("BOTTOMRIGHT", -2, 2)
		cuadritos[b] = m
	end
	Z.pintar(m.c, h)
	m:Show()
end
-- Se conecta recién cuando prendés la opción: apagada, el libro no toca las bolsas.
-- No usar ContainerFrameUtil_EnumerateContainerFrames: el juego arma su lista de bolsas la primera vez que alguien la pide. Si la pide un add-on, la lista
-- queda a su nombre; al abrir el banco eso pasa a BankPanel.bankType, y desde ahí el juego bloquea usar objetos de las bolsas hasta recargar.
local conectadas
local function conectarMarcas()
	conectadas = true
	local B = _G.Bagnon and (_G.Bagnon.ContainerItem or _G.Bagnon.Item)
	if type(B) == "table" and type(B.Update) == "function" then hooksecurefunc(B, "Update", function(b)
		local i = b.hasItem and b.info
		marcar(b, i and visible(i.itemID), i and visible(i.hyperlink))
	end) end
	local function bolsa(f)
		if f and f.UpdateItems and f.EnumerateValidItems then hooksecurefunc(f, "UpdateItems", function(self)
			for _, b in self:EnumerateValidItems() do
				local i = C_Container.GetContainerItemInfo(b:GetBagID(), b:GetID())
				marcar(b, i and visible(i.itemID), i and visible(i.hyperlink))
			end
		end) end
	end
	bolsa(ContainerFrameCombinedBags)
	for k = 1, NUM_CONTAINER_FRAMES or 0 do bolsa(_G["ContainerFrame" .. k]) end
end
function E.RepasarMarcas()
	if G.DB.marcas and not conectadas then pcall(conectarMarcas) end
	for b, d in pairs(botones) do marcar(b, d[1], d[2]) end
end

-- ---- si el juego bloquea algo a nombre del libro, queda anotado qué fue y cuándo, para poder corregirlo. No guarda nombres.
local bancoAbierto
local function bloqueo(evento, quien, que)
	if visible(quien) ~= "GrimorioDeOro" then return end
	que = tostring(visible(que) or "?")
	local L = type(G.DB.bloqueos) == "table" and G.DB.bloqueos or {}
	G.DB.bloqueos = L
	local v, u = C_AddOns.GetAddOnMetadata("GrimorioDeOro", "Version") or "?", L[#L]
	if u and u.que == que and u.version == v then
		u.n, u.hora = (u.n or 1) + 1, date("%d/%m %H:%M")
		return
	end
	L[#L + 1] = { hora = date("%d/%m %H:%M"), version = v, que = que, evento = evento, n = 1, banco = bancoAbierto, combate = InCombatLockdown() or nil, desde = math.floor(GetTime()) }
	while #L > 20 do table.remove(L, 1) end
end

-- ---- atajo: tecla + clic en un objeto de las bolsas abre el libro ahí
-- G.DB.atajo: las teclas en este orden, "ctrl", "may", "alt" (por ejemplo "mayalt"), o "no"
local AVISA = { -- lo que ya hace el juego, u otros add-ons, con esas teclas
	ctrl = "Con Ctrl, el juego abre además el probador de equipo.",
	may = "Con Mayús sola, el juego separa montones y enlaza en el chat.",
	alt = "Con Alt sola, Bagnon y otros add-ons hacen otra cosa.",
}
function E.PonerAtajo(v)
	local function guardar()
		G.DB.atajo = v or "no"
		G.Idioma.Poner(G.Idioma.Cual())
		G.Libro.Refrescar()
	end
	local a = v and (v:find("ctrl") and AVISA.ctrl or AVISA[v])
	if not a then return guardar() end
	E.Hoja({ t = "Esas teclas ya hacen otra cosa", d = a, filas = {}, boton = "Usarlas igual", no = "Cancelar", alTocar = guardar })
end
local function atajo(link, lugar)
	local v = G.DB.atajo or G.Idioma.ATAJO
	if v == "no" or not lugar or not link then return end
	if (IsControlKeyDown() and "ctrl" or "") .. (IsShiftKeyDown() and "may" or "") .. (IsAltKeyDown() and "alt" or "") ~= v then return end
	if AuctionHouseFrame and AuctionHouseFrame:IsShown() then return end -- ahí Auctionator usa la misma tecla
	local id = tonumber(link:match("item:(%d+)"))
	if id then
		G.Libro.Abrir()
		G.Libro.VerObjeto(id)
		-- con Mayús, el juego abre además la ventanita de separar un montón: acá no hace falta
		if v:find("may") then C_Timer.After(0, function() if StackSplitFrame and StackSplitFrame:IsShown() then StackSplitFrame:Hide() end end) end
	end
end

-- ---- depósito real de la subasta: solo el juego lo sabe, y solo con la subasta abierta
local function depositos()
	if not (G.R and C_AuctionHouse and AuctionHouseFrame and AuctionHouseFrame:IsShown()) then return end
	local D, hubo = G.DB.deposito or {}, false
	for bolsa = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5 do
		for hueco = 1, C_Container.GetContainerNumSlots(bolsa) or 0 do
			local i = C_Container.GetContainerItemInfo(bolsa, hueco)
			if i and i.itemID and not i.isBound then
				local lugar = ItemLocation:CreateFromBagAndSlot(bolsa, hueco)
				local ok, v = pcall(function()
					if C_AuctionHouse.GetItemCommodityStatus(lugar) == Enum.ItemCommodityStatus.Commodity then return C_AuctionHouse.CalculateCommodityDeposit(i.itemID, 3, 1) end
					return C_AuctionHouse.CalculateItemDeposit(lugar, 3, 1)
				end)
				v = ok and visible(v)
				if type(v) == "number" and D[i.itemID] ~= v / 100 then D[i.itemID], hubo = v / 100, true end
			end
		end
	end
	G.DB.deposito = D
	if hubo then G.Pedir() end
end

local function subirDeNivel(nivel)
	nivel = visible(nivel)
	if G.DB.sinNivel or not nivel then return end
	local T = E.Entrenador(nivel)
	local nuevas, costo = 0, 0
	for _, s in ipairs(T.ahora) do if s.nv == nivel then nuevas, costo = nuevas + 1, costo + s.c end end
	local toca = nuevas > 0
	if not T.exacto then
		local _, clase = UnitClass("player")
		for _, n in ipairs(NIVELES[clase] or {}) do if n == nivel then toca = true end end
	end
	if toca then return E.Cartelito("INV_Misc_Book_11", "Nivel " .. nivel .. ": visitá a tu instructor", nuevas > 0 and (nuevas == 1 and "Tenés una habilidad nueva por " or "Tenés " .. nuevas .. " habilidades nuevas por ") .. G.Plata(costo / 100) .. "." or "Hay habilidades nuevas para tu clase.") end
	if nivel == 35 then return E.Cartelito("INV_Misc_PocketWatch_01", "Nivel 35", "Ya podés subir tus profesiones a Artesano y superar 225.") end
end

E.AVISOS = {
	TRAINER_SHOW = function() C_Timer.After(0.5, leerEntrenador) end,
	TRAINER_UPDATE = function() C_Timer.After(0.2, leerEntrenador) end,
	MERCHANT_SHOW = function() C_Timer.After(0.2, function() E.BotonVender() E.Pilas() end) end,
	MERCHANT_CLOSED = function() if hoja and hoja.datos and hoja.datos.no == "No" then hoja:Hide() end end,
	BAG_UPDATE_DELAYED = function() if vender and vender:IsVisible() then C_Timer.After(1, E.BotonVender) end end,
	QUEST_COMPLETE = function()
		intentos = 0
		C_Timer.After(0.1, mostrarPremio)
	end,
	QUEST_DETAIL = function()
		intentos = 0
		C_Timer.After(0.1, mostrarPremio)
	end,
	QUEST_FINISHED = esconderPremio, QUEST_PROGRESS = esconderPremio, QUEST_GREETING = esconderPremio,
	AUCTION_HOUSE_CLOSED = function()
		if vuelveElLibro then G.Junto.Regresar() end
		vuelveElLibro = nil
	end,
	AUCTION_HOUSE_SHOW = function()
		C_Timer.After(1.5, depositos)
	end,
	PLAYER_LEVEL_UP = subirDeNivel,
	BANKFRAME_OPENED = function() bancoAbierto = true end,
	ADDON_ACTION_FORBIDDEN = function(...) bloqueo("FORBIDDEN", ...) end,
	ADDON_ACTION_BLOCKED = function(...) bloqueo("BLOCKED", ...) end,
}
function E.Conectar()
	local f = CreateFrame("Frame")
	for e in pairs(E.AVISOS) do f:RegisterEvent(e) end
	f:SetScript("OnEvent", function(_, e, ...) E.AVISOS[e](...) end)
	if HandleModifiedItemClick then hooksecurefunc("HandleModifiedItemClick", atajo) end
	if G.DB.marcas then pcall(conectarMarcas) end
end
BINDING_NAME_GRIMORIODEORO_ABRIR = "Abrir o cerrar el libro"
BINDING_NAME_GRIMORIODEORO_BUSCAR = "Buscar en el libro el objeto apuntado"
-- la segunda tecla: el objeto que esté mostrando su cartel, en las bolsas, en la subasta o en un enlace
function GrimorioDeOro_Buscar()
	local _, link = GameTooltip:GetItem()
	local id = link and tonumber(link:match("item:(%d+)"))
	if not id then return G.Decir("Apuntá a un objeto y volvé a apretar la tecla.") end
	G.Libro.Abrir()
	G.Libro.VerObjeto(id)
end

-- ---- teclas elegidas desde Opciones: quedan guardadas en el juego, en Atajos de teclado
E.MANDOS = { { "GRIMORIODEORO_ABRIR", "Abrir o cerrar el libro" }, { "GRIMORIODEORO_BUSCAR", "Buscar el objeto apuntado" } }
function E.Tecla(mando)
	local t = GetBindingKey(mando)
	return t and (GetBindingText and GetBindingText(t) or t) or nil
end
local function guardarTecla(mando, t)
	if InCombatLockdown() then return G.Decir("En combate no se pueden cambiar las teclas.") end
	for _, vieja in ipairs({ GetBindingKey(mando) }) do SetBinding(vieja) end
	if t then SetBinding(t, mando) end
	SaveBindings(GetCurrentBindingSet())
	G.Libro.Refrescar()
end
function E.PonerTecla(mando, t)
	local de = t and GetBindingAction(t) or ""
	if de == "" or de == mando then return guardarTecla(mando, t) end
	E.Hoja({ t = "Esa tecla ya está en uso", d = (GetBindingText and GetBindingText(t) or t) .. " ahora sirve para: " .. (_G["BINDING_NAME_" .. de] or de) .. ".", filas = {}, boton = "Usarla para el libro", no = "Cancelar", alTocar = function() guardarTecla(mando, t) end })
end
