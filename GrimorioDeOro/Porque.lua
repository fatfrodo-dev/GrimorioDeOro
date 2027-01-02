-- "¿Por qué me decís esto?": los números que usé para cada consejo, de cuándo son y qué tan seguro estoy.
local _, G = ...
local Q = {}
G.Porque = Q
local Z = G.Piezas_
local FOTO = "@VENTAS@" -- de cuándo son los datos de todos los reinos

-- ---- partes que se repiten
local function escaneo()
	local R, h = G.R, G.Juego.HoraEscaneo()
	if not R.dias then return "No tengo tu escaneo: es un precio de referencia del " .. FOTO .. "." end
	return "Tu escaneo de Auctionator, " .. (h and Z.hora(h) or R.dias == 0 and "de hoy" or R.dias == 1 and "de ayer" or "de hace " .. R.dias .. " días") .. "."
end
local function seguro(L, cuanto, por)
	L[#L + 1] = { icono = cuanto == "Poco" and "INV_Misc_QuestionMark" or "INV_Misc_Note_01", t = "Qué tan confiable es", d = por, val = cuanto, tono = cuanto == "Poco" and "8F1A0A" or cuanto == "Bastante" and "8A5A00" or Z.VERDE }
end
local function precios(L, q, o)
	local F = o and o.exacto or q and q.F or 0
	L[#L + 1] = { icono = "INV_Misc_Coin_01", t = G.R.dias and "Hoy en la subasta" or "En la subasta", d = escaneo(), val = F > 0 and G.Plata(F) or "no hay" }
	if q and q.G > 0 then L[#L + 1] = { icono = "INV_Misc_PocketWatch_01", t = "Lo normal", d = "El valor del medio de tus últimos 8 días. Con uno o dos escaneos, el más bajo.", val = G.Plata(q.G) } end
	local ext = q and G.Base.region[q.id] and (tonumber(G.Base.region[q.id][1]) or 0) / 100 or 0
	if ext > 0 then L[#L + 1] = { icono = "INV_Misc_Map_01", t = "En las demás subastas", d = q.firme and "Al " .. FOTO .. ". Tu precio se mantiene hace días: uso el tuyo." or "Promedio de todas, al " .. FOTO .. ". Lo uso como límite.", val = G.Plata(ext) } end
end
-- qué tan rápido sale, primero por lo que vendiste vos
local function salida(L, q)
	if not q then return end
	local m = q.mias
	if m then
		L[#L + 1] = { icono = "INV_Letter_15", t = "Tus ventas", d = (m.vencidas > 0 and "Volvió sin venderse " .. m.vencidas .. (m.vencidas == 1 and " vez. " or " veces. ") or "Nunca volvió sin venderse. ") .. (m.horas and "Tarda unas " .. G.Ventas.Tiempo(m.horas) .. ". " or "") .. (m.precio and "Te pagaron " .. G.Plata(m.precio) .. "." or ""), val = m.u .. (m.u == 1 and " vendido" or " vendidos") }
	end
	if q.antes then L[#L + 1] = { icono = "INV_Feather_01", t = "Lo corregí con tus ventas", d = "Antes te decía " .. G.Plata(q.antes) .. ". Tus tres últimas ventas fueron a " .. G.Plata(m.media) .. ", en promedio.", val = G.Plata(q.pv) } end
	local sr, J = m and m.srGral or not m and q.sr or 0, G.Base.region[q.id] and tonumber(G.Base.region[q.id][3])
	if sr > 0 or J then
		L[#L + 1] = { icono = "INV_Misc_StoneTablet_05", t = "Qué tan rápido se vende", d = (sr > 0 and "De cada 10 publicados se venden " .. math.max(1, math.floor(sr * 10 + 0.5)) .. ". " or "") .. "Promedio de los reinos, al " .. FOTO .. ".",
			val = J and (J >= 1 and math.floor(J + 0.5) .. " por día" or "menos de 1 por día") or "" }
	elseif not m then L[#L + 1] = { icono = "INV_Misc_StoneTablet_05", t = "Qué tan rápido se vende", d = "Sin datos todavía. Los voy a tener cuando vendas alguno.", val = "no sé" } end
end
-- cuánto creerle a un consejo de vender en la subasta
local function confianza(L, q)
	local d = G.R.dias
	local J = q and G.Base.region[q.id] and tonumber(G.Base.region[q.id][3]) or 0
	if not d then return seguro(L, "Poco", "Son precios de referencia. Escaneá la subasta con Auctionator.") end
	local como, hace = G.Juego.Frescura()
	if como == "viejo" then return seguro(L, "Poco", "Tu escaneo es de " .. hace .. ". Hacé uno nuevo antes de decidir.") end
	if q and q.mias and q.mias.n >= 3 then return seguro(L, "Mucho", "Me baso en tus propias ventas.") end
	if q and (q.firme or J >= 100 and q.sr >= 0.3) then return seguro(L, "Bastante", q.firme and "El precio se mantiene hace días y hay muchos a la venta." or "Se vende con frecuencia. De todos modos, revisá el precio antes de publicar.") end
	seguro(L, "Poco", "Se vende poco o tengo pocos datos. Probá con uno.")
end
local function mostrar(t, d, L)
	for _, f in ipairs(L) do
		f.largo = f.largo or f.d
		f.tono = f.tono or not (f.val or ""):find("^%+") and Z.TINTA or nil -- el verde es solo para lo que ganás
	end
	G.Extras.Hoja({ t = "¿Por qué este consejo?", d = t .. (d and d ~= "" and ": " .. d or ""), filas = L })
end

-- ---- un objeto tuyo, o uno que estás mirando
local ICONO_PROF = function(p) return G.IconoProf[p] or "INV_Misc_Book_09" end
function Q.Objeto(id, link)
	local R = G.R
	local o, q, L = R.De(id, link) or R.porId[id], R.pr(id), {}
	q = q or o and o.pq
	if o and (o.guarda or o.ojo) then
		local m = o.mision or o.ojo
		L[#L + 1] = { icono = "INV_Misc_Book_09", t = "Misión: " .. m.nombre, d = m.activa and "La tenés en curso. Pide " .. m.n .. "." or "Es de nivel " .. m.nivel .. " y todavía no la hiciste. Pide " .. m.n .. ".", val = "tenés " .. o.tot }
	end
	if o and o.mot and o.plan > 0 then
		local m = o.mot
		L[#L + 1] = { icono = ICONO_PROF(m.p), t = "Para subir " .. m.p, d = (m.con and "Se usa para " or "Lo pide ") .. m.r.es .. (m.n and "" or ", de " .. m.a .. " a " .. m.b) .. ". " .. (m.r.sabida and "Ya la sabés." or "Te falta aprenderla."), val = "guardás " .. o.plan .. " de " .. o.tot }
	elseif q and (q.uso or "") ~= "" and (q.ut or "") == "" then
		local mejor = R.proximo[q.uso] -- la misma que muestran Inicio y Profesiones
		for _, e in ipairs(R.prof) do if e.nombre == q.uso and e.receta then mejor = e.receta end end
		L[#L + 1] = { icono = ICONO_PROF(q.uso), t = "Para subir " .. q.uso, d = mejor and "Hoy es más barato subir con " .. mejor.es .. "." or "No entra en tu ruta.", val = "no conviene" }
	end
	if o and o.crf then
		local c = o.crf
		L[#L + 1] = { icono = C_Item.GetItemIconByID(c.id) or "Trade_BlackSmithing", t = (c.es:find("^Fundir") and "" or "Haciendo ") .. c.es, d = "Lo que ganás cada vez, comparado con vender los materiales.", val = "+" .. G.Plata(c.go) }
	end
	local flojo = o and o.clase == "C" and G.Juego.Consumo(id, R.P)
	if flojo then L[#L + 1] = { icono = "INV_Potion_51", t = "Para tu uso", d = flojo, val = "" } end
	if not (o and o.atado) then precios(L, q, o) end
	if o and (o.neto or 0) > 0 then L[#L + 1] = { icono = "INV_Misc_Coin_03", t = "Te queda por cada uno", d = "Con la comisión del 5% y las republicaciones ya descontadas.", val = G.Plata(o.neto) } end
	local npc = o and o.npc or q and q.vp or 0
	L[#L + 1] = { icono = "INV_Misc_Bag_10_Blue", t = "Un vendedor te paga", d = "Lo mismo en cualquier vendedor, siempre.", val = npc > 0 and G.Plata(npc) or "nada" }
	if not (o and o.atado) then salida(L, q) end
	local a = o and o.act
	if o and o.atado then seguro(L, "Mucho", "Está ligado a tu personaje y no se puede publicar: no depende de los precios.")
	elseif not a then confianza(L, q)
	elseif a == "Al vendedor" and (o.sinTope == 0 or o.real <= npc) then seguro(L, R.dias and "Mucho" or "Bastante", o.sinTope == 0 and "No está en la subasta, y el vendedor paga siempre lo mismo." or (R.dias and "Hoy la" or "La") .. " subasta no paga más que el vendedor.")
	elseif a == "Subasta" or a == "Al vendedor" or a == "No vale la pena" then confianza(L, q)
	elseif a == "Fabricar" and o.crf then confianza(L, o.crf.q)
	elseif a == "Para profesiones" or a == "Fabricar" then seguro(L, "Bastante", R.dias and "La ruta depende de los precios de hoy: puede cambiar." or "La ruta depende de los precios, y son de referencia: puede cambiar.")
	else seguro(L, "Mucho", "No depende de los precios.") end
	mostrar(G.Con(o and o.nombre or q and q.nombre or G.Juego.Ficha(id) or "", id), o and o.act or nil, L)
end

-- ---- fabricar para vender
function Q.Fabricar(e)
	local r, L = e and e.r, {}
	if not r then return end -- los pasos de cambiar de rango no llevan materiales
	for k, m in ipairs(r.M) do
		local x, q = e.mats and e.n > 0 and e.mats[k], m[1]
		local tuyo = x and x.compra <= 0 or not x and q.own >= m[2]
		local de = q.L == "Comprá en subasta" and "En la subasta" or q.vb > 0 and q.ra >= q.vb - 1e-9 and "Te lo vende un vendedor" or q.ra >= q.F and q.F > 0 and "En la subasta" or "Haciéndolo vos"
		L[#L + 1] = { id = q.id, icono = C_Item.GetItemIconByID(q.id), t = m[2] .. " × " .. q.nombre, d = tuyo and "Usás los tuyos: calculo lo que te darían al venderlos." or de .. ". Es lo más barato hoy.", val = G.Plata(m[2] * (tuyo and math.min(q.op, q.ra) or q.ra)) }
	end
	local npc = r.npc >= r.net
	if npc then L[#L + 1] = { icono = "INV_Misc_Bag_10_Blue", t = "Un vendedor te paga", d = "Siempre, sin límite de cantidad.", val = G.Plata(r.npc) }
	else
		precios(L, r.q)
		L[#L + 1] = { icono = "INV_Misc_Coin_03", t = "Te queda", d = "Con la comisión del 5% y las republicaciones ya descontadas." .. (r.qty > 1 and " Salen " .. r.qty .. "." or ""), val = G.Plata(r.net) }
		salida(L, r.q)
	end
	L[#L + 1] = { icono = "INV_Misc_Coin_02", t = "Ganás cada vez", d = "Lo que te queda, menos los materiales.", val = G.Plata(e.mio > 0 and r.go or r.gb) }
	if (e.deja or 0) > 0.005 then L[#L + 1] = { icono = "INV_Misc_Bag_08", t = "Más tus materiales", d = "Lo que valen los que ponés vos. Ya no los cuento en lo que te digo de vender.", val = G.Plata(e.deja) } end
	if npc then seguro(L, G.R.dias and "Mucho" or "Bastante", "El vendedor paga siempre lo mismo. Revisá cuánto gastás.") else confianza(L, r.q) end
	mostrar(r.es, e.cartel, L)
end

-- ---- ofertas para revender
function Q.Oferta(q)
	local L = {}
	precios(L, q)
	-- mientras no sepa si mis ofertas aciertan, no te pido que la compres
	local A = G.Ventas.Acierto()
	if A.confio then L[#L + 1] = { icono = "INV_Misc_Coin_03", t = "Comprá solo hasta", d = "Más caro que eso, al revenderlo ganarías menos del 25%.", val = G.Plata(q.mx) }
	else L[#L + 1] = { icono = "INV_Misc_Spyglass_02", t = "Todavía no la compres", d = A.probando and "Estoy probando si estas ofertas vuelven a su precio." or "Mis ofertas aciertan poco: " .. A.bien .. " de " .. A.n .. ".", val = "" } end
	salida(L, q)
	L[#L + 1] = { icono = "INV_Misc_Coin_02", t = A.confio and "Ganás por cada uno" or "Si vuelve a su precio", d = "Al revenderlo a su precio normal, sin la comisión.", val = G.Plata(q.gn) }
	confianza(L, q)
	mostrar(G.Con(q.nombre, q.id), "está muy por debajo de lo normal", L)
end

-- ---- una pieza que te mejora
function Q.Pieza(m)
	local R, L = G.R, {}
	local E, x = R.equipo, m.p
	local v = E.puesto[m.ranura]
	if m.desde then L[1] = { icono = "INV_Misc_PocketWatch_01", t = "Para el nivel " .. m.desde, d = (x.req > R.P.nivel and "Pide nivel " .. x.req or "Ya la podés usar") .. ", pero conseguirla hoy es muy difícil: tenés nivel " .. R.P.nivel .. ".", val = "" }
	elseif m.luego then L[1] = { icono = "INV_Misc_PocketWatch_01", t = "Pide nivel " .. x.req, d = "Tu nivel es " .. R.P.nivel .. "." .. (x.estimado and " El que pide es un cálculo mío: puede variar un poco." or ""), val = "" } end
	local _, espera = G.Espera(m)
	if espera then L[#L + 1] = { icono = "INV_Misc_PocketWatch_02", t = m.luego and "Mientras tanto" or "Antes de gastar", d = espera, val = "" } end
	if m.efecto then
		L[#L + 1] = { icono = "INV_Enchant_EssenceMagicLarge", t = "Qué hace", d = G.Efecto[x.id] or "Tiene un efecto especial.", val = "", largo = true }
		local a = m.camino
		if a then L[#L + 1] = { icono = a.oficio and G.IconoProf[a.oficio] or Z.TIPO[a.tipo] or "INV_Misc_QuestionMark", t = a.t, d = a.d ~= "" and (a.d:gsub(" cuando aparece: es raro%.", ". Es raro."):gsub(" Es una mazmorra: andá en grupo", " Andá en grupo")) or "Es la forma más fácil de conseguirla.", val = a.precio and G.Plata(a.precio) or "" } end
		seguro(L, "Regular", "Vale por su efecto, no por sus números: no lo puedo comparar. Comprobá si sirve para tu forma de jugar.")
		return mostrar(G.Con(x.nombre, x.id), m.luego and "te va a servir" or "te puede servir", L)
	end
	L[#L + 1] = { icono = "INV_Misc_Bag_08", t = "La comparo con", d = v and v.link and "Es lo que llevás equipado." or "Ese espacio está vacío.", val = "", largo = nil }
	L[#L].d = (v and v.link and v.nombre or "Nada") .. ". " .. L[#L].d
	local _, rinde = G.Contra(m)
	if rinde then L[#L + 1] = { icono = "INV_Misc_Spyglass_03", t = "Contra la tuya", d = m.p.hueco == 16 and m.ranura == 16 and E.puesto[17] and E.puesto[17].id and "Reemplaza lo que llevás en las dos manos." or "Cuánto más rinde esta para vos.", val = (G.CuantoDe(m)) } end
	if m.pega and not (m.vacio and m.ranura ~= 17) then
		L[#L + 1] = { icono = "INV_Sword_27", t = "Tu daño", d = "Cuánto sube contando todo lo que hacés, no solo el arma.", val = "cerca de " .. math.floor(m.pega * 100 + 0.5) .. "%" }
		local a, b = x.vel, v and v.pieza and v.pieza.vel
		if a and b and b > 0 and math.abs(a - b) >= 0.2 then L[#L + 1] = { icono = "INV_Misc_PocketWatch_01", t = "Velocidad", d = a > b and "Es más lenta: pega más fuerte, pero menos seguido." or "Es más rápida: pega más suave, pero más seguido.", val = (string.format("%.1f", a):gsub("%.", ",")) } end
	end
	-- el talento tuyo que más cambia esta comparación, si hay uno
	L[#L + 1] = G.RenglonTalento(m, v, E.rama.peso)
	if v and v.st and (v.st.enc or v.st.salta) then
		L[#L + 1] = { icono = "INV_Enchant_ShardBrilliantSmall", t = "El encantamiento de la tuya", d = v.st.enc and "Lo conté: si cambiás de arma, lo perdés." or "Salta al pegar y el juego no dice cada cuánto: no lo conté.", val = v.st.enc and "+" .. v.st.enc .. " de daño" or "", tono = Z.TINTA }
	end
	for k, c in ipairs(G.Cambios(x.st, v and v.st, E.rama.peso)) do
		if k <= 5 then L[#L + 1] = { icono = c.sube and "Spell_ChargePositive" or "Spell_ChargeNegative", t = c.t, d = c.tope and "Ya llegaste al tope: casi no te suma." or c.sube and "Lo ganás." or "Lo perdés.", val = "" } end
	end
	L[#L + 1] = { icono = "INV_Misc_Book_11", t = "Tu estilo de juego", d = "Vale más lo que le sirve a " .. E.rama.nombre .. (E.rama.peso.subiendo and " al subir de nivel." or "."), val = "" }
	if m.pierde and G.NombreNumero[m.pierde] then L[#L + 1] = { icono = "Spell_ChargeNegative", t = "Lo que perdés pesa", d = G.NombreNumero[m.pierde] .. " es importante: las mejoras menores cuentan la mitad.", val = "" } end
	if x.estimado and not m.luego then L[#L + 1] = { icono = "INV_Misc_PocketWatch_01", t = "Nivel que pide", d = "Es un cálculo mío: puede variar un poco. Miralo en el objeto.", val = "cerca de " .. x.req } end
	local a = m.camino
	if a then L[#L + 1] = { icono = a.oficio and G.IconoProf[a.oficio] or Z.TIPO[a.tipo] or "INV_Misc_QuestionMark", t = a.t, d = a.d ~= "" and (a.d:gsub(" cuando aparece: es raro%.", ". Es raro."):gsub(" Es una mazmorra: andá en grupo", " Andá en grupo")) or "Es la forma más fácil de conseguirla.", val = a.precio and G.Plata(a.precio) or "" } end
	local aviso = (m.pega or G.NoSabeUsar(x)) and G.AvisoHabilidad(x)
	if aviso then L[#L + 1] = { icono = "INV_Sword_04", t = "Habilidad con el arma", d = aviso, val = "" } end
	if x.st.pro then seguro(L, "Regular", "Cuento su efecto según cada cuánto salta, medido por jugadores de WoW Forever.")
	elseif m.pega and x.efecto ~= 1 then seguro(L, "Bastante", "Es una estimación, con tus armas y tu poder de ataque.")
	elseif x.efecto == 1 then seguro(L, "Poco", "Tiene un efecto especial que no puedo medir.")
	else seguro(L, E.rama.peso.sim and "Bastante" or "Regular", E.rama.peso.sim and "Uso los valores del simulador público WoWSims Forever." or "Uso el orden de importancia de las guías de WoW Forever.") end
	mostrar(G.Con(x.nombre, x.id), m.luego and "te va a mejorar" or "te mejora", L)
end

-- ---- un paso de la ruta de una profesión
function Q.Paso(e)
	local r, L = e.r, {}
	for _, m in ipairs(r.M) do L[#L + 1] = { id = m[1].id, icono = C_Item.GetItemIconByID(m[1].id), t = m[2] .. " × " .. m[1].nombre, d = (m[1].L == "Vendedor NPC" and "Te lo vende un vendedor" or m[1].L) .. "." .. (m[1].puede and " También se puede recolectar." or "") .. " Tenés " .. m[1].tn .. ".", val = m[1].K > 0 and G.Plata(m[2] * m[1].K) or "sin precio" } end
	local costo = 0
	for _, m in ipairs(r.M) do costo = costo + m[2] * m[1].K end
	L[#L + 1] = { icono = "INV_Misc_Coin_03", t = "Recuperás por cada una", d = r.subasta and "Al venderla en la subasta, con un precio prudente." or G.PorQueVendedor(r, true), val = G.Plata(r.rec) }
	L[#L + 1] = { icono = ICONO_PROF(r.p), t = "Cuántas hacen falta", d = "Da puntos siempre hasta " .. r.y .. ", y cada vez menos hasta " .. r.z .. ".", val = e.n == 1 and "una" or (e.suerte and "unas " or "") .. e.n }
	L[#L + 1] = { icono = "INV_Misc_Coin_02", t = "Costo total", d = "Comprando todo y descontando lo que recuperás.", val = costo <= r.rec and "nada" or G.Plata(e.n * (costo - r.rec)) }
	seguro(L, (not G.R.dias or G.Juego.Frescura() == "viejo") and "Poco" or "Bastante", not G.R.dias and "Son precios de referencia. Escaneá la subasta." or G.Juego.Frescura() == "viejo" and "Tu escaneo es de " .. select(2, G.Juego.Frescura()) .. ". Hacé uno nuevo antes de decidir." or "Los precios cambian, y ganar puntos depende en parte del azar.")
	mostrar(r.es, "de " .. e.a .. " a " .. e.b, L)
end

