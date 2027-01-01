-- Las recetas que se pagan solas: las que no sabés, dejan oro y se venden. Cuántas ventas pagan el diseño, y cuál elegiste como meta.
local _, G = ...
local X = {}
G.Metas = X
local ADELANTE = 25 -- cuántos puntos de oficio por delante se miran
local PARTE = 3 -- se propone cuando el diseño cuesta menos de esta parte de tu oro
local function redondo(x) return G.Plata(x >= 100 and math.floor(x + 0.5) or x) end

-- con otro nombre que la meta de Lo que viene (G.PJ.meta): son dos cosas, y elegir una no toca la otra
local function mia()
	local m = G.PJ.metaReceta
	if type(m) ~= "table" or type(m.rid) ~= "number" or type(m.precio) ~= "number" or type(m.desde) ~= "number" then G.PJ.metaReceta = nil return end
	return m
end
local function vendidas(r)
	local v = (r.id or 0) > 0 and G.Ventas.De(r.id)
	return v and v.u or 0
end
-- lo que hay para decir de una: { r, gana, cada, precio, ventas, van, dice, corto, fila, color, mia, propone }
local function ver(R, r, m)
	local e = { r = r, gana = redondo(r.gb), cada = math.max(1, math.floor(1 / math.max(0.05, r.sr) + 0.5)), mia = m ~= nil, puntaje = r.gb * math.min(1, r.sr) }
	local tiene = (r.scroll or 0) > 0 and R.hay(r.scroll) > 0
	local vende = r.viaje and r.viaje.modo ~= "Subasta" and r.viaje
	local precio = vende and vende.npc or (r.scroll or 0) > 0 and R.enSubasta(r.scroll) or 0
	if r.sabida or tiene then precio = m and m.precio or 0
	elseif m and precio > 0 then m.precio = precio -- hasta que la aprendas, el de hoy
	elseif m then precio = m.precio end
	e.precio, e.van = precio, m and math.max(0, math.floor((vendidas(r) - m.desde) / math.max(1, r.qty))) or 0
	if precio > 0 then e.ventas = math.max(1, math.ceil(precio / r.gb - 1e-6)) end
	e.propone = precio > 0 and precio * PARTE <= R.P.dinero
	local plata, falta = redondo(precio), r.learn > R.hab(r.p) and r.learn or nil
	if r.sabida then e.dice, e.color = "Ya la sabés: fabricala y vendela.", "17480C"
	elseif tiene then e.dice, e.color = "Ya tenés el diseño" .. (falta and ": pide " .. r.p .. " " .. falta or ": aprendelo") .. ".", "17480C"
	elseif not vende and not ((r.scroll or 0) > 0 and R.enSubasta(r.scroll) > 0) then
		e.dice, e.color = R.dias and "Hoy nadie vende el diseño." or "No tengo su precio de subasta.", R.dias and "8F1A0A" or "6A6A6A"
		if not m then e.ventas = nil end
	else
		local donde = vende and vende.lugar:gsub("%s*%(.-%)", "") or nil
		e.dice, e.corto = "Diseño: " .. plata .. (donde and ", " .. donde or ", en la subasta") .. ".", "Diseño: " .. plata .. (vende and ", de un vendedor." or ".")
		-- caro para hoy: no se propone, pero se dice desde cuándo
		if falta then e.dice, e.corto = "Pide " .. r.p .. " " .. falta .. ". Diseño: " .. plata .. ".", nil
		elseif not e.propone then e.dice, e.corto = "Diseño: " .. plata .. ". Esperá a tener " .. redondo(precio * PARTE) .. ".", nil end
	end
	-- en un renglón chico: el precio, o lo que falta, y en cuántas ventas se paga
	if e.ventas and not (r.sabida or tiene) then e.fila = (falta and "Pide " .. r.p .. " " .. falta or "Diseño: " .. plata) .. ". Se paga con " .. e.ventas .. (e.ventas == 1 and " venta." or " ventas.") end
	e.lista = falta == nil
	return e
end
-- la elegida primero; después las que conviene comprar hoy, las que se venden y son caras, y al final las que nadie vende
function X.Lista(R)
	local T, m = {}, mia()
	for _, r in ipairs(R.C) do
		local elegida = m and m.rid == r.rid
		if elegida or not r.sabida and r.src ~= "T" and R.P.prof[r.p] and r.ver == "Fabricar" and r.gb >= math.max(G.AJUSTES.minima, 0.01 * R.P.dinero) and r.learn <= R.hab(r.p) + ADELANTE then
			local e = ver(R, r, elegida and m or nil)
			e.orden = elegida and 1 or e.ventas and e.lista and e.propone and 2 or e.ventas and 3 or 4
			if r.gb > 0 then T[#T + 1] = e end
		end
	end
	return G.Motor.ordenar(T, function(a, b)
		if a.orden ~= b.orden then return a.orden < b.orden end
		if a.puntaje ~= b.puntaje then return a.puntaje > b.puntaje end
		return a.r.rid < b.r.rid
	end)
end
function X.Elegir(e)
	if not e then return end
	G.PJ.metaReceta = not e.mia and { rid = e.r.rid, precio = e.precio, desde = vendidas(e.r) } or nil
	G.Libro.Refrescar()
end
