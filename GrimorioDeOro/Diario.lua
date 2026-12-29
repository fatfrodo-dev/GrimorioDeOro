-- Diario de oro: anota cada moneda que entra o sale, de dónde vino y en qué se fue.
-- Regla de oro: lo anotado siempre suma igual que el oro real. Lo que no se pudo reconocer queda en "Sin clasificar".
local _, G = ...
local DI = {}
G.Diario = DI
local L = G.Libro
-- Movimientos por día; días con cada movimiento por separado, y días en que quedan juntados los iguales. Los totales quedan para siempre.
local MAX_MOV, FINO, GUARDA = 400, 30, 60
-- Un movimiento: { hora, categoría, cobre, detalle, veces, q = cuántos objetos, i = número de objeto, v = en qué visita }.
-- Las visitas a un vendedor de ese día, en x.v: { hora, quién, dónde }.

DI.ICONO = { ["Ventas en la subasta"] = "INV_Misc_Coin_01", ["Ventas a NPC"] = "INV_Misc_Bag_10_Blue", ["Misiones"] = "Interface\\AddOns\\GrimorioDeOro\\Arte\\MisionIcono.tga", ["Botín"] = "INV_Sword_04", ["Correo"] = "INV_Letter_15", ["Intercambio"] = "INV_Misc_Coin_05", ["Devoluciones de la subasta"] = "INV_Misc_Coin_03",
	["Compras en la subasta"] = "INV_Misc_Coin_02", ["Depósitos de la subasta"] = "INV_Misc_Coin_04", ["Compras a NPC"] = "INV_Crate_01", ["Reparaciones"] = "Trade_BlackSmithing", ["Entrenador"] = "INV_Misc_Book_11", ["Vuelos"] = "Ability_Mount_Gryphon_01", ["Banco"] = "INV_Misc_Bag_08", ["Sin clasificar"] = "INV_Misc_QuestionMark" }

-- cómo se leen los motivos cuyo nombre guardado es otro
local NOMBRE = { ["Ventas a NPC"] = "Ventas a vendedores", ["Compras a NPC"] = "Compras a vendedores", ["Entrenador"] = "Instructor" }
function DI.Leer(c) return NOMBRE[c] or c end

local visible = G.Juego.visible
local esperados, acciones, abierto, ultimo = {}, {}, {}, {} -- lo que sabemos que está por entrar o salir
local inferidos = {} -- lo anotado hace un momento sin el aviso del juego: si el aviso llega tarde, se corrige
local function fecha(t) return date("%Y-%m-%d", t) end
local function ahora() return GetTime() end

-- cuántas veces y a qué hora, sacado del detalle: para los días anotados antes de que se guardara aparte
local function veces(x)
	local n = {}
	for _, m in ipairs(x.m) do
		local k = (m[3] > 0 and "+" or "-") .. m[2]
		n[k] = (n[k] or 0) + (m[5] or 1)
	end
	return n
end
local function horas(x)
	local h = {}
	for _, m in ipairs(x.m) do
		local k = tonumber(date("%H", m[1]))
		h[k] = h[k] or { 0, 0 }
		local c = m[3] > 0 and 1 or 2
		h[k][c] = h[k][c] + math.abs(m[3])
	end
	return h
end
local function dia()
	local d = G.PJ.diario
	local f = fecha()
	if not d.dias[f] then
		d.dias[f] = { ini = d.saldo, fin = d.saldo, e = {}, s = {}, m = {}, n = {}, h = {} }
		-- lo viejo queda resumido
		local limite, medio = fecha(time() - GUARDA * 86400), fecha(time() - FINO * 86400)
		for k, x in pairs(d.dias) do if k < limite then x.m, x.h, x.v = {}, nil, nil elseif k < medio and not x.junto then DI.Juntar(x) end end
	end
	return d.dias[f]
end
DI.Dia = dia
-- A los 30 días, los iguales pasan a un solo renglón, sin la visita
function DI.Juntar(x)
	local M, N = {}, {}
	for _, m in ipairs(x.m) do
		local k = m[2] .. (m[3] > 0 and "+" or "-") .. (m[4] or "")
		local j = N[k]
		if j then j[1], j[3], j[5], j.q = math.max(j[1], m[1]), j[3] + m[3], (j[5] or 1) + (m[5] or 1), j.q and m.q and j.q + m.q or nil else
			N[k] = { m[1], m[2], m[3], m[4], m[5] or 1, q = m.q, i = m.i }
			M[#M + 1] = N[k]
		end
	end
	x.m, x.v, x.junto = M, nil, true
end
-- Cada movimiento va por separado. Se juntan solo el botín de una misma zona y lo mismo comprado o vendido en una misma visita.
local function renglon(x, cat, monto, detalle, cuando, mas)
	mas = mas or {}
	cuando = cuando or time()
	local visita = mas.visita
	if visita and visita.x ~= x then
		x.v = x.v or {}
		x.v[#x.v + 1] = { visita.hora or cuando, visita.quien or "", visita.lugar or "" }
		visita.x, visita.k = x, #x.v
	end
	if visita and visita.quien and x.v[visita.k][2] == "" then x.v[visita.k][2] = visita.quien end
	local v = visita and visita.k
	if v or cat == "Botín" then
		for _, m in ipairs(x.m) do
			if m[2] == cat and m[4] == detalle and m.v == v and (m.q == nil) == (mas.q == nil) and (m[3] > 0) == (monto > 0) then
				m[1], m[3], m[5] = math.max(m[1], cuando), m[3] + monto, (m[5] or 1) + 1
				if m.q then m.q = m.q + mas.q end
				return m
			end
		end
	end
	local m = { cuando, cat, monto, detalle, 1, q = mas.q, i = mas.i, v = v }
	x.m[#x.m + 1] = m
	if #x.m > MAX_MOV then table.remove(x.m, 1) end
	return m
end
local function aca() local z = visible(GetRealZoneText and GetRealZoneText()) or "" return z ~= "" and "En " .. z or "" end
local function anotar(cat, monto, detalle, mas)
	if monto == 0 then return end
	local d, x = G.PJ.diario, dia()
	if not x.n then x.n, x.nFalta = veces(x), #x.m >= MAX_MOV or nil end
	x.h = x.h or horas(x)
	local signo, hora = (monto > 0 and "+" or "-") .. cat, tonumber(date("%H"))
	x.n[signo] = (x.n[signo] or 0) + 1
	x.h[hora] = x.h[hora] or { 0, 0 }
	local lado = monto > 0 and 1 or 2
	x.h[hora][lado] = x.h[hora][lado] + math.abs(monto)
	local t = monto > 0 and x.e or x.s
	t[cat] = (t[cat] or 0) + math.abs(monto)
	d.saldo = d.saldo + monto
	x.fin = d.saldo
	return x, renglon(x, cat, monto, detalle or cat == "Botín" and aca() or "", nil, mas)
end
-- El aviso llegó después de anotar: el mismo oro pasa a su lugar. Ni el total ni la hora cambian.
local function corregir(i, cat, detalle, mas)
	local x, signo, t = i.x, i.monto > 0 and "+" or "-", i.monto > 0 and i.x.e or i.x.s
	local plata = math.abs(i.monto)
	t[i.cat] = (t[i.cat] or 0) - plata
	if t[i.cat] <= 0 then t[i.cat] = nil end
	t[cat] = (t[cat] or 0) + plata
	if x.n then
		x.n[signo .. i.cat] = (x.n[signo .. i.cat] or 1) - 1
		if x.n[signo .. i.cat] <= 0 then x.n[signo .. i.cat] = nil end
		x.n[signo .. cat] = (x.n[signo .. cat] or 0) + 1
	end
	for k, m in ipairs(x.m) do
		if m == i.fila then
			m[3], m[5] = m[3] - i.monto, (m[5] or 1) - 1
			if m[5] <= 0 or m[3] == 0 then table.remove(x.m, k) end
			break
		end
	end
	renglon(x, cat, i.monto, detalle or cat == "Botín" and aca() or "", i.hora, mas)
	local R = G.PJ.diario.raros or {}
	for k = #R, 1, -1 do if R[k] == i.raro then table.remove(R, k) end end
end
DI.Anotar = anotar

-- un aviso que ya explicó su plata no sirve para explicar la que venga después; los que llegaron más tarde, sí
local function usado(e)
	local function gastar(que) if ultimo[que] and ultimo[que] <= e[4] + 0.01 then ultimo[que] = nil return true end end
	if e[1] == "Misiones" then gastar("mision") elseif e[1] == "Botín" then
		gastar("botin")
		if gastar("saqueo") then abierto.saqueo = nil end
	end
end
-- un aviso que quedó sin plata que explicar: ¿es el de algo que ya se anotó sin saber qué era?
local function repasar(ya)
	local n = ahora()
	for k = #inferidos, 1, -1 do if n - inferidos[k].t > 12 then table.remove(inferidos, k) end end
	local hubo
	for k = #esperados, 1, -1 do
		local e = esperados[k]
		for j, i in ipairs(inferidos) do
			if (ya == true or n - e[4] >= 0.9) and i.monto == e[2] and i.t <= e[4] then
				if i.cat ~= e[1] or i.detalle ~= (e[3] or "") then corregir(i, e[1], e[3], e[5]) end
				usado(e)
				table.remove(inferidos, j)
				table.remove(esperados, k)
				hubo = true
				break
			end
		end
	end
	if hubo and L.Abierto() and L.Actual() == "Diario" then L.Refrescar(true) end
end
local function espero(cat, monto, detalle, mas)
	if not monto or monto == 0 then return end
	esperados[#esperados + 1] = { cat, monto, detalle, ahora(), mas }
	if #inferidos > 0 then C_Timer.After(1, repasar) end -- primero se deja pasar la plata nueva: puede ser el aviso de algo que todavía no entró
end
local function accion(cat, detalle, mas) acciones[#acciones + 1] = { cat, detalle, ahora(), mas } end
local function hace(que, seg) return ultimo[que] and ahora() - ultimo[que] < seg end

-- Qué puede haber sido, según qué ventana estaba abierta
local function adivinar(monto, x)
	if monto < 0 then
		if x.vuelo then return "Vuelos", ultimo.queVuelo end
		if x.arreglo then return "Reparaciones" end
		if x.entrenador then return "Entrenador", ultimo.leccion end
		if x.subasta or #acciones > 0 then
			while acciones[1] and ahora() - acciones[1][3] > 20 do table.remove(acciones, 1) end
			local a = table.remove(acciones, 1)
			return a and a[1] or "Compras en la subasta", a and a[2], a and a[4]
		end
		if x.npc then return "Compras a NPC", x.compra end
		if x.correo then return "Correo", x.envio end
		if x.trato then return "Intercambio" end
		if x.banco then return "Banco" end
	else
		-- Solo si hay una única explicación. Con dos posibles no se elige: una categoría equivocada es peor que "Sin clasificar".
		local C, cuantas, cual, detalle = {}, 0, nil, nil
		local function puede(si, cat, d)
			if not si then return end
			if not C[cat] then C[cat], cuantas, cual = true, cuantas + 1, cat end
			detalle = d or detalle
		end
		local function cerca(que, antes, despues) return ultimo[que] and x.t - ultimo[que] < antes and ultimo[que] - x.t < despues end
		-- otro add-on puede vender en el instante en que se abre el vendedor, o con la ventana ya cerrándose
		puede(x.venta or cerca("venta", 3, 0.5), "Ventas a NPC", x.venta or ultimo.queVendo)
		puede(x.npc or cerca("abrio", 0, 0.15) or cerca("npc", 0.5, 0), "Ventas a NPC")
		puede(x.correoAbierto or cerca("correo", 0.5, 0), "Correo")
		puede(x.tratoAbierto or cerca("trato", 1, 0), "Intercambio")
		puede(cerca("mision", 4, 3), "Misiones")
		-- el aviso del botín puede no llegar o no entenderse: también vale la ventana del botín, si es del mismo momento
		puede(cerca("botin", 1.5, 3) or x.saqueo, "Botín")
		if cuantas == 1 then return cual, detalle end
	end
end
-- Lo que no se reconoce queda con el lugar, y aparte lo último que avisó el juego: con eso se puede saber qué era.
local function pista(monto, x)
	local zona = visible(GetRealZoneText and GetRealZoneText()) or ""
	local d = G.PJ.diario
	d.raros = d.raros or {}
	local A = {}
	for que, t in pairs(ultimo) do if type(t) == "number" and x.t - t < 60 then A[#A + 1] = que .. " " .. math.floor((x.t - t) * 10 + 0.5) / 10 end end
	for que in pairs(abierto) do A[#A + 1] = que .. " abierto" end
	table.sort(A)
	d.raros[#d.raros + 1] = { time(), monto, zona, table.concat(A, ", "), ultimo.textoBotin and x.t - (ultimo.botin or 0) < 60 and ultimo.textoBotin or nil }
	if #d.raros > 20 then table.remove(d.raros, 1) end
	return zona ~= "" and "En " .. zona or nil, d.raros[#d.raros]
end
-- Cada cambio espera un momento, porque el aviso de qué fue puede llegar después que la plata.
local cambios, contando = {}, false
-- Cuáles de los movimientos esperados suman exactamente ese total. Primero los más nuevos; con un límite de vueltas.
local function justo(total)
	if #esperados == 0 then return nil end
	local vueltas, usar = 0, {}
	local function probar(k, falta)
		if falta == 0 and #usar > 0 then return true end
		vueltas = vueltas + 1
		if k < 1 or vueltas > 3000 then return false end
		usar[#usar + 1] = k
		if probar(k - 1, falta - esperados[k][2]) then return true end
		usar[#usar] = nil
		return probar(k - 1, falta)
	end
	return probar(#esperados, total) and usar or nil
end
local function procesar(ya)
	contando = false
	local n = ahora()
	for k = #esperados, 1, -1 do if n - esperados[k][4] > 15 then table.remove(esperados, k) end end
	local C = cambios
	cambios = {}
	-- Lo más común es que todo lo que se esperaba explique justo todo lo que cambió. Si no, se busca qué parte lo explica.
	local total = 0
	for _, c in ipairs(C) do total = total + c.monto end
	local usar = justo(total)
	if usar then
		for _, k in ipairs(usar) do
			anotar(esperados[k][1], esperados[k][2], esperados[k][3], esperados[k][5])
			usado(esperados[k])
		end
		table.sort(usar)
		for k = #usar, 1, -1 do table.remove(esperados, usar[k]) end
		C = {}
	end
	for _, c in ipairs(C) do
		local falta = c.monto
		-- primero, uno que coincida justo
		for k, e in ipairs(esperados) do
			if e[2] == falta then
				anotar(e[1], e[2], e[3], e[5])
				usado(e)
				table.remove(esperados, k)
				falta = 0
				break
			end
		end
		-- si no, varios que entren juntos
		local listo = ya == true or falta < 0 or n - c.t >= 1.9 -- lo que entra espera un poco más: el aviso puede venir atrasado
		if falta ~= 0 and listo then
			repasar(true) -- un aviso atrasado es de lo que ya se anotó, no una parte de esto
			local suma, usar = 0, {}
			for k, e in ipairs(esperados) do
				if e[2] * falta > 0 and math.abs(e[4] - c.t) < 2 and math.abs(suma + e[2]) <= math.abs(falta) then
					suma = suma + e[2]
					usar[#usar + 1] = k
				end
			end
			if suma ~= 0 then
				for _, k in ipairs(usar) do
					anotar(esperados[k][1], esperados[k][2], esperados[k][3], esperados[k][5])
					usado(esperados[k])
				end
				for k = #usar, 1, -1 do table.remove(esperados, usar[k]) end
				falta = falta - suma
			end
		end
		if falta ~= 0 then
			local cat, detalle, mas, raro
			if listo then cat, detalle, mas = adivinar(falta, c) end
			if c.visita and (cat == "Ventas a NPC" or cat == "Compras a NPC" or cat == "Reparaciones") then mas = { visita = c.visita } end
			if cat or ya == true or n - c.t >= 1.9 then
				if not cat then detalle, raro = pista(falta, c) end
				cat = cat or "Sin clasificar"
				local x, fila = anotar(cat, falta, detalle, mas)
				if falta > 0 or cat == "Sin clasificar" then inferidos[#inferidos + 1] = { t = c.t, hora = time(), x = x, cat = cat, monto = falta, detalle = detalle or "", raro = raro, fila = fila } end
			else -- nada lo explica todavía: se espera una vez más, por si el aviso viene atrasado
				c.monto = falta
				cambios[#cambios + 1] = c
			end
		end
	end
	if #cambios > 0 and not contando then
		contando = true
		C_Timer.After(1.5, procesar)
	end
	if L.Abierto() and L.Actual() == "Diario" then L.Refrescar(true) end
end

-- La visita al vendedor: quién, dónde y a qué hora. Volver a abrir al mismo antes de un minuto es la misma.
local visita
local CIUDADES = { [1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true }
local function donde()
	local zona, sitio = visible(GetRealZoneText and GetRealZoneText()) or "", visible(GetSubZoneText and GetSubZoneText()) or ""
	local ok, mapa = pcall(function() return visible(C_Map.GetBestMapForUnit("player")) end)
	-- en una ciudad, su nombre; afuera, el del pueblo
	return (sitio == "" or ok and CIUDADES[mapa]) and zona or sitio
end
local function visitar(abre)
	local quien, n = visible(UnitName and UnitName("npc")), ahora()
	if type(quien) ~= "string" or quien == "" then quien = nil end
	local v = visita
	if v and (not v.cerro or not abre and n - v.cerro < 2.5 or abre and quien and v.quien == quien and n - v.cerro < 60) and (not quien or not v.quien or v.quien == quien) then
		v.quien, v.lugar = v.quien or quien, v.lugar ~= "" and v.lugar or donde()
		if abre then v.cerro = nil end
		return v
	end
	visita = { hora = time(), quien = quien, lugar = donde() }
	return visita
end
local function cambio()
	local d, hay = G.PJ.diario, visible(GetMoney())
	if not d or not hay then return end
	local anotado = d.saldo
	for _, c in ipairs(cambios) do anotado = anotado + c.monto end
	if hay == anotado then return end
	cambios[#cambios + 1] = { t = ahora(), monto = hay - anotado, vuelo = hace("vuelo", 6), arreglo = hace("arreglo", 3) or InRepairMode and InRepairMode(), compra = hace("compra", 3) and ultimo.queCompra, venta = hace("venta", 3) and ultimo.queVendo, envio = hace("envio", 3) and ultimo.aQuien, entrenador = abierto.entrenador or hace("entrenador", 2), subasta = abierto.subasta or hace("subasta", 2), npc = abierto.npc or hace("npc", 2), visita = (abierto.npc or hace("npc", 2) or hace("venta", 3) or hace("compra", 3)) and visita or nil,
		correo = abierto.correo or hace("correo", 2), trato = abierto.trato or hace("trato", 3), correoAbierto = abierto.correo, tratoAbierto = abierto.trato, banco = abierto.banco, saqueo = hace("saqueo", abierto.saqueo and 30 or 1) }
	if not contando then
		contando = true
		C_Timer.After(0.5, procesar)
	end
end

local function nombreDe(id) return id and (G.Juego.Ficha(id)) or "" end
local function correo(k)
	local _, _, quien, asunto, plata, contra, _, _, _, _, _, responde = GetInboxHeaderInfo(k)
	plata = visible(plata)
	if not plata or plata <= 0 then return end
	local tipo, objeto, _, _, _, _, _, _, _, _, cuantos = GetInboxInvoiceInfo(k)
	tipo, objeto, cuantos = visible(tipo), visible(objeto), visible(cuantos)
	if tipo == "seller" then espero("Ventas en la subasta", plata, objeto, { q = type(cuantos) == "number" and cuantos > 0 and cuantos or nil })
	elseif not visible(responde) then espero("Devoluciones de la subasta", plata, visible(asunto))
	else espero("Correo", plata, visible(quien) and "De " .. visible(quien) or nil) end
end
-- lo que se compra y se vende en un NPC, con su nombre y su precio
local function compra(k, cuantos)
	local nombre, precio, pila
	if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
		local i = C_MerchantFrame.GetItemInfo(k)
		if i then nombre, precio, pila = i.name, i.price, i.stackCount end
	elseif GetMerchantItemInfo then
		local n, _, p, c = GetMerchantItemInfo(k)
		nombre, precio, pila = n, p, c
	end
	nombre, precio, pila = visible(nombre), visible(precio) or 0, visible(pila) or 1
	ultimo.compra, ultimo.queCompra = ahora(), nombre
	local id = GetMerchantItemID and visible(GetMerchantItemID(k))
	espero("Compras a NPC", -math.floor(precio / math.max(1, pila) * (visible(cuantos) or pila) + 0.5), nombre, { q = visible(cuantos) or pila, i = id, visita = visitar() })
end
local function recompra(k)
	local nombre, _, precio, cuantos = GetBuybackItemInfo(k)
	ultimo.compra, ultimo.queCompra = ahora(), visible(nombre)
	espero("Compras a NPC", -(visible(precio) or 0), visible(nombre), { q = visible(cuantos) or 1, visita = visitar() })
end
-- otros add-ons venden la basura en el mismo instante en que se abre el vendedor, antes de que a este le llegue el aviso
local function conVendedor()
	if abierto.npc or MerchantFrame and MerchantFrame:IsShown() then return true end
	local I, tipo = C_PlayerInteractionManager, Enum.PlayerInteractionType and Enum.PlayerInteractionType.Merchant
	local ok, si = pcall(function() return I and tipo and I.IsInteractingWithNpcOfType(tipo) end)
	return ok and visible(si) or false
end
-- Lo que hay en las bolsas mientras el vendedor está abierto: vender puede vaciar el casillero antes de que se lo pueda leer,
-- y el botón que vende toda la basura junta no avisa objeto por objeto.
local bolsas = {}
local function mirarBolsas()
	if not abierto.npc then return end
	wipe(bolsas)
	for b = 0, NUM_BAG_SLOTS or 4 do
		for h = 1, C_Container.GetContainerNumSlots(b) or 0 do
			local i = C_Container.GetContainerItemInfo(b, h)
			local link = i and visible(i.hyperlink)
			if link then bolsas[b * 100 + h] = { link = link, q = visible(i.stackCount) or 1, calidad = visible(i.quality), sinPrecio = visible(i.hasNoValue), bolsa = b } end
		end
	end
end
local function vendi(o)
	local id = tonumber(o.link:match("item:(%d+)"))
	local nombre, precio = G.Juego.Ficha(id, o.link)
	ultimo.venta, ultimo.queVendo = ahora(), nombre
	espero("Ventas a NPC", (visible(precio) or 0) * o.q, nombre, { q = o.q, i = id, visita = visitar() })
end
local function venta(bolsa, hueco)
	if not conVendedor() then return end
	local i = C_Container.GetContainerItemInfo(bolsa, hueco)
	local link = i and visible(i.hyperlink)
	local o = link and { link = link, q = visible(i.stackCount) or 1 } or bolsas[bolsa * 100 + hueco]
	bolsas[bolsa * 100 + hueco] = nil -- cada casillero se cuenta una vez
	if o then vendi(o) end
end
-- el botón del vendedor: vende todo lo gris, salvo las bolsas que el jugador dejó afuera
local function basura()
	local afuera = Enum.BagSlotFlags and Enum.BagSlotFlags.ExcludeJunkSell
	for k, o in pairs(bolsas) do
		local ok, no = pcall(function() return afuera and (o.bolsa == 0 and C_Container.GetBackpackSellJunkDisabled and C_Container.GetBackpackSellJunkDisabled() or o.bolsa > 0 and C_Container.GetBagSlotFlag(o.bolsa, afuera)) end)
		if o.calidad == 0 and not o.sinPrecio and not (ok and visible(no)) then
			vendi(o)
			bolsas[k] = nil
		end
	end
	ultimo.venta, ultimo.queVendo = ahora(), "Basura de las bolsas"
end
-- Vuelos: al abrir el mapa del maestro de vuelo se anotan los nombres, porque al salir ya no están.
local vuelos = {}
local function sinZona(n) n = visible(n) return type(n) == "string" and n ~= "" and n:match("^([^,]+)") or nil end
local function mirarVuelos()
	wipe(vuelos)
	if not (NumTaxiNodes and TaxiNodeName and TaxiNodeGetType) then return end
	for k = 1, visible(NumTaxiNodes()) or 0 do
		vuelos[k] = sinZona(TaxiNodeName(k))
		if visible(TaxiNodeGetType(k)) == "CURRENT" then vuelos.desde = vuelos[k] end
	end
end
local function volar(k)
	local a = vuelos[k] or TaxiNodeName and sinZona(TaxiNodeName(k))
	ultimo.vuelo, ultimo.queVuelo = ahora(), a and (vuelos.desde and "De " .. vuelos.desde .. " a " .. a or "A " .. a) or nil
end
local function platas(texto) -- "5 de plata, 3 de cobre" en cobre
	local t = 0
	for f, v in pairs({ [GOLD_AMOUNT or "%d de oro"] = 10000, [SILVER_AMOUNT or "%d de plata"] = 100, [COPPER_AMOUNT or "%d de cobre"] = 1 }) do
		local n = texto:match((f:gsub("([%-%.%+%(%)])", "%%%1"):gsub("%%d", "(%%d+)")))
		t = t + (tonumber(n) or 0) * v
	end
	return t
end

local function abrir(n) return function() abierto[n] = true end end
local function cerrar(n) return function()
	abierto[n] = nil
	ultimo[n] = ahora()
end end
-- la ventana del botín; vale también para la plata que entró un instante antes
local function saqueo()
	abierto.saqueo, ultimo.saqueo = true, ahora()
	for _, c in ipairs(cambios) do if ahora() - c.t < 1 then c.saqueo = true end end
end
DI.AVISOS = {
	PLAYER_MONEY = cambio,
	MERCHANT_SHOW = function()
		abierto.npc, abierto.saqueo, ultimo.abrio = true, nil, ahora()
		visitar(true)
		mirarBolsas()
	end,
	MERCHANT_CLOSED = function()
		abierto.npc, ultimo.npc = nil, ahora()
		if visita then visita.cerro = ahora() end
		wipe(bolsas)
	end,
	BAG_UPDATE_DELAYED = mirarBolsas, TAXIMAP_OPENED = mirarVuelos,
	 TRAINER_SHOW = abrir("entrenador"), TRAINER_CLOSED = cerrar("entrenador"), AUCTION_HOUSE_SHOW = abrir("subasta"), AUCTION_HOUSE_CLOSED = cerrar("subasta"),
	MAIL_SHOW = abrir("correo"), MAIL_CLOSED = cerrar("correo"), TRADE_SHOW = abrir("trato"), TRADE_CLOSED = cerrar("trato"), BANKFRAME_OPENED = abrir("banco"), BANKFRAME_CLOSED = cerrar("banco"),
	QUEST_TURNED_IN = function(id, _, plata)
		ultimo.mision = ahora()
		local ok, t = pcall(C_QuestLog.GetTitleForQuestID, id)
		espero("Misiones", visible(plata), ok and visible(t) or nil)
	end,
	CHAT_MSG_MONEY = function(texto)
		ultimo.botin = ahora()
		texto = visible(texto)
		ultimo.textoBotin = texto
		if texto then espero("Botín", platas(texto)) end
	end,
	LOOT_READY = saqueo, LOOT_OPENED = saqueo, LOOT_CLOSED = function() if abierto.saqueo then abierto.saqueo, ultimo.saqueo = nil, ahora() end end,
	PLAYER_LOGOUT = function() if #cambios > 0 then procesar(true) end end,
}
local function enganchar(t, n, f)
	if type(t) == "string" then t, n, f = _G, t, n end
	if type(t) == "table" and type(t[n]) == "function" then hooksecurefunc(t, n, f) end
end
function DI.Empezar()
	local hay = visible(GetMoney())
	if not hay then return end
	local d = G.PJ.diario
	-- recién entrado, el juego a veces todavía dice 0: se vuelve a mirar antes de anotar una pérdida que no existe
	if d and (type(d.saldo) ~= "number" or d.saldo ~= d.saldo) then d.saldo = hay end -- se dañó lo guardado: sigo desde el oro que tenés ahora
	if hay == 0 and d and d.saldo > 0 and not DI.espero then
		DI.espero = true
		C_Timer.After(5, function() DI.Empezar() end)
		return
	end
	if not d then
		G.PJ.diario = { saldo = hay, desde = time(), dias = {} }
	elseif not DI.empezo and d.saldo ~= hay then anotar("Sin clasificar", hay - d.saldo, "Cambio sin registrar") end
	if DI.empezo then return end
	DI.empezo = true
	dia()
	enganchar("TakeInboxMoney", correo)
	enganchar("AutoLootMailItem", correo)
	enganchar("TakeTaxiNode", volar)
	enganchar("RepairAllItems", function() ultimo.arreglo = ahora() end)
	enganchar("BuyTrainerService", function(k) ultimo.leccion = visible((GetTrainerServiceInfo(k))) end)
	enganchar("BuyMerchantItem", compra)
	enganchar("BuybackItem", recompra)
	enganchar(C_Container, "UseContainerItem", venta)
	-- el botón del vendedor que vende toda la basura junta: no pasa por cada objeto
	enganchar(C_MerchantFrame, "SellAllJunkItems", basura)
	enganchar("SendMail", function(quien)
		quien = visible(quien)
		ultimo.envio, ultimo.aQuien = ahora(), type(quien) == "string" and "Para " .. quien or nil
	end)
	if C_AuctionHouse then
		local function pone(lugar, _, cuantos)
			local hay = lugar and C_Item.DoesItemExist and C_Item.DoesItemExist(lugar)
			accion("Depósitos de la subasta", hay and visible(C_Item.GetItemName(lugar)) or nil, { q = visible(cuantos), i = hay and C_Item.GetItemID and visible(C_Item.GetItemID(lugar)) or nil })
		end
		enganchar(C_AuctionHouse, "PostItem", pone)
		enganchar(C_AuctionHouse, "PostCommodity", pone)
		enganchar(C_AuctionHouse, "PlaceBid", function(cual, monto)
			local ok, a = pcall(C_AuctionHouse.GetAuctionInfoByID, cual)
			local id = ok and a and a.itemKey and visible(a.itemKey.itemID)
			espero("Compras en la subasta", visible(monto) and -monto or nil, id and nombreDe(id) or nil, id and { i = id, q = visible(a.quantity) } or nil)
		end)
		enganchar(C_AuctionHouse, "ConfirmCommoditiesPurchase", function(id, cuantos) accion("Compras en la subasta", nombreDe(id), { i = visible(id), q = visible(cuantos) }) end)
	end
end

-- ---- resumen entre dos días (incluidos): lo que entró, lo que salió, cuántas veces y si cuadra
function DI.Resumen(desde, hasta)
	local R = { entro = 0, salio = 0, e = {}, s = {}, ne = {}, ns = {}, faltan = {}, dias = {}, m = {}, de = {} }
	local F = {}
	for f in pairs(G.PJ.diario and G.PJ.diario.dias or {}) do if f >= desde and f <= hasta then F[#F + 1] = f end end
	table.sort(F)
	for _, f in ipairs(F) do
		local x = G.PJ.diario.dias[f]
		R.ini, R.fin = R.ini or x.ini, x.fin
		local a, b = 0, 0
		for c, v in pairs(x.e) do R.e[c], a = (R.e[c] or 0) + v, a + v end
		for c, v in pairs(x.s) do R.s[c], b = (R.s[c] or 0) + v, b + v end
		for _, m in ipairs(x.m) do R.m[#R.m + 1], R.de[m] = m, f end
		-- cuántas veces: de los días viejos puede quedar el total sin la cuenta
		for k, n in pairs(x.n or veces(x)) do
			local N, c = k:sub(1, 1) == "+" and R.ne or R.ns, k:sub(2)
			N[c] = (N[c] or 0) + n
		end
		for signo, t in pairs({ ["+"] = x.e, ["-"] = x.s }) do for c in pairs(t) do if not (x.n or veces(x))[signo .. c] or x.nFalta then R.faltan[signo .. c] = true end end end
		R.entro, R.salio = R.entro + a, R.salio + b
		R.dias[#R.dias + 1] = { f = f, entro = a, salio = b, fin = x.fin }
	end
	R.cuadra = not R.ini or R.ini + R.entro - R.salio == R.fin
	return R
end
-- Las compras o ventas a vendedores, visita por visita. Lo anotado sin saber en cuál fue, un renglón por día.
function DI.Visitas(R, cat, signo)
	local V, N = {}, {}
	for _, m in ipairs(R.m) do
		if m[2] == cat and (m[3] > 0) == (signo == 1) then
			local f = R.de[m]
			local x = m.v and (G.PJ.diario.dias[f].v or {})[m.v]
			local k = f .. ":" .. (x and m.v or 0)
			local v = N[k]
			if not v then
				v = { k = k, f = f, t = x and x[1] or m[1], quien = x and x[2] ~= "" and x[2] or nil, lugar = x and x[3] ~= "" and x[3] or nil, sabe = x ~= nil, v = 0, q = 0, m = {} }
				N[k], V[#V + 1] = v, v
			end
			v.v, v.m[#v.m + 1] = v.v + m[3], m
			v.q = v.q and m.q and v.q + m.q or nil
		end
	end
	G.Motor.ordenar(V, function(a, b) return a.t > b.t end)
	return V
end
-- Los vuelos, juntos por recorrido
function DI.Recorridos(R)
	local V, N = {}, {}
	for _, m in ipairs(R.m) do
		if m[2] == "Vuelos" and m[3] < 0 then
			local k = m[4] ~= "" and m[4] or "Recorrido sin registrar"
			if not N[k] then
				N[k] = { k = k, v = 0, veces = 0, m = {} }
				V[#V + 1] = N[k]
			end
			local v = N[k]
			v.v, v.veces, v.m[#v.m + 1] = v.v + m[3], v.veces + (m[5] or 1), m
		end
	end
	G.Motor.ordenar(V, function(a, b) return a.v < b.v end)
	return V
end

-- ---- los tramos del gráfico: horas si es un solo día; días, semanas o meses según cuánto abarque. Los que no tuvieron nada también van: el tiempo no se saltea.
local function mediodia(f) return time({ year = tonumber(f:sub(1, 4)), month = tonumber(f:sub(6, 7)), day = tonumber(f:sub(9, 10)), hour = 12 }) end
local function sumarDias(f, n) return fecha(mediodia(f) + n * 86400) end
DI.sumarDias = sumarDias
local MESES = { "enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre" }
local function corta(f) return f:sub(9, 10) .. "/" .. f:sub(6, 7) end
DI.corta = corta
function DI.Tramos(desde, hasta)
	local dias = G.PJ.diario and G.PJ.diario.dias or {}
	local T = {}
	if desde == hasta then
		local x = dias[desde]
		if not x then return T, "hora" end
		local h = x.h or horas(x)
		local a, b, e, s = 24, -1, 0, 0
		for k, v in pairs(h) do a, b, e, s = math.min(a, k), math.max(b, k), e + v[1], s + v[2] end
		if b < 0 then a, b = 12, 12 end
		local ahora = desde == fecha() and tonumber(date("%H")) or nil
		if ahora then b = math.max(b, ahora) end
		-- seis horas como mínimo. Hoy se completa hacia atrás; de madrugada quedan a la derecha horas que todavía no llegaron, sin oro
		while b - a < 5 do if a > 0 then a = a - 1 end if b < 23 and (not ahora or a == 0 and b - a < 5) then b = b + 1 end end
		local ultima = ahora or 23
		for k in pairs(h) do ultima = math.max(ultima, k) end
		local te, ts = 0, 0
		for _, v in pairs(x.e) do te = te + v end
		for _, v in pairs(x.s) do ts = ts + v end
		local tengo = x.ini + (te - e) - (ts - s)
		for k = a, b do
			local v = h[k] or { 0, 0 }
			tengo = tengo + v[1] - v[2]
			T[#T + 1] = { corto = k .. " h", largo = "De " .. k .. " a " .. k + 1 .. " h", entro = v[1], salio = v[2], fin = k <= ultima and tengo or nil, falta = k > ultima }
		end
		T.ini, T.sinHora = x.ini + (te - e) - (ts - s), (te - e) + (ts - s)
		return T, "hora"
	end
	local primero, ultimo_
	for f in pairs(dias) do
		if f >= desde and f <= hasta then
			if not primero or f < primero then primero = f end
			if not ultimo_ or f > ultimo_ then ultimo_ = f end
		end
	end
	if not primero then return T, "dia" end
	if #desde < 10 then desde, hasta = primero, fecha() end
	local n = math.floor((mediodia(hasta) - mediodia(desde)) / 86400 + 0.5) + 1
	if n < 2 then desde, n = sumarDias(hasta, -1), 2 end
	local modo = n <= 31 and "dia" or n <= 7 * 26 and "semana" or "mes"
	local actual
	T.ini = dias[primero].ini
	for k = 0, n - 1 do
		local f = sumarDias(desde, k)
		local clave = modo == "dia" and f or modo == "semana" and math.floor(k / 7) or f:sub(1, 7)
		if not actual or actual.clave ~= clave then
			actual = { clave = clave, desde = f, entro = 0, salio = 0 }
			T[#T + 1] = actual
		end
		actual.hasta = f
		local x = dias[f]
		if x then
			for _, v in pairs(x.e) do actual.entro = actual.entro + v end
			for _, v in pairs(x.s) do actual.salio = actual.salio + v end
			actual.fin = x.fin
		end
	end
	local antes
	for _, t in ipairs(T) do
		-- un día sin jugar tenías lo mismo que el anterior
		t.fin = t.fin or antes
		antes = t.fin
		t.corto = modo == "mes" and MESES[tonumber(t.clave:sub(6, 7))]:sub(1, 3) or corta(t.desde)
		t.largo = modo == "dia" and corta(t.desde) or modo == "semana" and "Del " .. corta(t.desde) .. " al " .. corta(t.hasta) or MESES[tonumber(t.clave:sub(6, 7))] .. " de " .. t.clave:sub(1, 4)
	end
	return T, modo
end

local f = CreateFrame("Frame")
f:SetScript("OnEvent", function(_, e, ...) DI.AVISOS[e](...) end)
local empezar = DI.Empezar
function DI.Empezar()
	local antes = DI.empezo
	empezar()
	if DI.empezo and not antes then for e in pairs(DI.AVISOS) do f:RegisterEvent(e) end end
end
