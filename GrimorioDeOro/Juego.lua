-- Lee del juego: bolsas, banco, profesiones, recetas, dinero y los precios de Auctionator.
local NOMBRE, G = ...
local J = {}
G.Juego = J

local PROFESIONES = {
	[129] = "Primeros auxilios", [185] = "Cocina", [171] = "Alquimia", [333] = "Encantamiento", [164] = "Herrería", [202] = "Ingeniería",
	[165] = "Peletería", [197] = "Sastrería", [186] = "Minería", [182] = "Herboristería", [393] = "Desuello", [356] = "Pesca",
}
local contarBanco
local BANCO_PRIMERA, BANCO_ULTIMA = 6, 23 -- pestañas del banco propio (6 a 14) y del compartido (15 a 23)

-- Algunos datos el juego los esconde a los add-ons: esos cuentan como que no están.
local function visible(v)
	if v ~= nil and issecretvalue and issecretvalue(v) then return nil end
	return v
end
J.visible = visible

-- La variante de una pieza con sufijo o con números propios ("del Oso"), sacada de su enlace. Sin variante, nil.
local function variante(link)
	local d = link and link:match("item:([%-%d:]+)")
	if not d then return end
	local c = { strsplit(":", d) }
	local v = (c[7] or "") ~= "" and c[7] ~= "0" and "s" .. c[7] or ""
	for k = 1, tonumber(c[13] or "") or 0 do v = v .. "b" .. (c[13 + k] or "") end
	return v ~= "" and v or nil
end
J.Variante = variante

-- El juego suelta el nombre, el precio y la calidad de un objeto recién cuando los carga, y a veces los vuelve a olvidar.
-- Lo que ya dijo una vez queda anotado: así nada cambia solo en la pantalla, y las cuentas se rehacen una vez por dato nuevo.
local FICHAS, ESPERO = {}, {}
local function preguntar(clave, que)
	local nombre, _, calidad, _, _, _, _, _, _, _, precio = C_Item.GetItemInfo(que)
	nombre = visible(nombre)
	if type(nombre) ~= "string" or nombre == "" then return end
	FICHAS[clave] = { nombre = nombre, calidad = visible(calidad), precio = visible(precio) or 0 }
	return FICHAS[clave]
end
-- nombre, precio de vendedor en cobre y calidad. Lo que todavía no se sabe sale de los datos del libro, y se pide una sola vez.
function J.Ficha(id, link)
	local clave = link and link:match("item:[%-%d:]+") or id
	local f = FICHAS[clave] or preguntar(clave, link or id)
	if f then return f.nombre, f.precio, f.calidad end
	if not id then return end
	local E = ESPERO[id]
	if not E then
		E = {}
		ESPERO[id] = E
		C_Item.RequestLoadItemDataByID(id)
	end
	E[clave] = link or id
	local o, dice = G.Base.obj[id], link and link:match("%[(.-)%]")
	local p = not o and G.Pieza and G.Pieza(id)
	return dice and dice ~= "" and dice or o and o.n or p and p.nombre or nil, o and o.s or 0, p and p.calidad or nil
end
-- Que el juego traiga este objeto, si todavía no se le pidió: así su nombre sale en tu idioma y no en el de mis datos
function J.QueVenga(id)
	if ESPERO[id] or FICHAS[id] then return end
	ESPERO[id] = { [id] = id }
	C_Item.RequestLoadItemDataByID(id)
end
-- El juego avisa que cargó un objeto: ¿trajo algo que no sabíamos? Si no pudo, se le vuelve a pedir un par de veces, cada vez más tarde.
local FALLO = {}
function J.Llego(id, bien)
	local E, nuevo = ESPERO[id], false
	if E and bien == false then
		FALLO[id] = (FALLO[id] or 0) + 1
		if FALLO[id] <= 3 then C_Timer.After(5 * FALLO[id], function() C_Item.RequestLoadItemDataByID(id) end) end
		return false
	end
	for clave, que in pairs(E or {}) do
		if preguntar(clave, que) then
			E[clave], nuevo = nil, true
		end
	end
	if E and not next(E) then ESPERO[id] = nil end
	return nuevo
end

-- ---- bolsas y banco
local function leerBolsa(bolsa, L)
	local n = C_Container.GetContainerNumSlots(bolsa) or 0
	for hueco = 1, n do
		local i = C_Container.GetContainerItemInfo(bolsa, hueco)
		if i and i.itemID then
			local m = C_Container.GetContainerItemQuestInfo(bolsa, hueco)
			L[#L + 1] = { id = i.itemID, q = i.stackCount or 1, atado = i.isBound or nil, link = i.hyperlink, calidad = i.quality, icono = i.iconFileID, mision = m and m.questID or nil, esMision = m and m.isQuestItem or nil }
		end
	end
	return n
end

function J.LeerBanco()
	local L, huecos = {}, 0
	for bolsa = BANCO_PRIMERA, BANCO_ULTIMA do huecos = huecos + leerBolsa(bolsa, L) end
	if huecos == 0 then return false end -- todavía no llegó: no borrar lo que ya sabíamos
	G.PJ.banco = { hora = time(), items = L }
	return true
end

-- Precio al que lo compra un vendedor, en monedas de plata, con su nombre y su calidad
local function precioNPC(link, id)
	local nombre, precio, calidad = J.Ficha(id, link)
	return precio / 100, nombre or "Objeto " .. id, calidad
end

-- El juego sabe cuántos hay en el banco sin abrirlo. Sirve para corregir lo que recordamos y para descubrir lo que falta.
-- Si no reconoce nada de lo que recordamos, todavía no lo cargó: no se toca nada.
local function enBanco(id)
	local ok, todo = pcall(C_Item.GetItemCount, id, true, false, true, true)
	local ok2, encima = pcall(C_Item.GetItemCount, id)
	return ok and ok2 and type(todo) == "number" and type(encima) == "number" and math.max(0, todo - encima) or 0
end
-- las bolsas puestas en el banco también cuentan, y no están para vender
local function esBolsa(id) return select(6, C_Item.GetItemInfoInstant(id)) == Enum.ItemClass.Container end
function contarBanco(L, por)
	local suma, anda = {}, false
	for _, e in ipairs(L) do if e.banco > 0 and not e.var and not esBolsa(e.id) then suma[e.id] = (suma[e.id] or 0) + e.banco end end
	for id in pairs(suma) do if enBanco(id) > 0 then anda = true break end end
	if not anda and next(suma) then return end
	J.bancoVivo = anda
	for id, habia in pairs(suma) do
		local hay = enBanco(id)
		if hay ~= habia then
			local falta = hay - habia
			for _, e in ipairs(L) do
				if e.id == id and e.banco > 0 and not e.var and falta ~= 0 then
					local d = falta > 0 and falta or -math.min(e.banco, -falta)
					e.banco, e.q, falta = e.banco + d, e.q + d, falta - d
				end
			end
		end
	end
	for id, o in pairs(G.Base.obj) do
		if not suma[id] and not esBolsa(id) then
			local hay = enBanco(id)
			if hay > 0 then
				J.bancoVivo = true
				local e = por[tostring(id)] or por[id .. "a"]
				if e then e.banco, e.q = e.banco + hay, e.q + hay
				else
					local npc, nombre = precioNPC(nil, id)
					e = { id = id, q = hay, bolsas = 0, banco = hay, atado = false, npc = npc, clase = G.Base.clase[id], nombre = nombre, icono = C_Item.GetItemIconByID(id), calidad = C_Item.GetItemQualityByID(id) }
					por[tostring(id)] = e
					L[#L + 1] = e
				end
			end
		end
	end
	for k = #L, 1, -1 do if L[k].q <= 0 then table.remove(L, k) end end
	-- se guarda ya corregido: al cerrar el juego queda lo último, y al volver a entrar se arranca de ahí
	if J.bancoVivo then
		local B = {}
		for _, e in ipairs(L) do
			if e.banco > 0 then B[#B + 1] = { id = e.id, q = e.banco, atado = e.atado or nil, link = e.link, calidad = e.calidad, icono = e.icono, esMision = e.esMision } end
		end
		G.PJ.banco = { hora = time(), items = B }
	end
end

-- Lo que Bagnon (BagBrother) recuerda del banco, por si nunca lo abriste con el Grimorio.
function J.BancoDeBagnon()
	if G.PJ.banco or type(BrotherBags) ~= "table" then return end
	local n, a = UnitName("player")
	n, a = visible(n) or "", visible(a) or ""
	local yo, L = a ~= "" and n .. " " .. a or n, {}
	for reino, gente in pairs(BrotherBags) do
		local p = reino ~= "account" and type(gente) == "table" and gente[yo]
		for bolsa = BANCO_PRIMERA, BANCO_ULTIMA do
			local b = type(p) == "table" and p[bolsa]
			for _, t in pairs(type(b) == "table" and type(b.items) == "table" and b.items or {}) do
				if type(t) == "string" then
					local id = tonumber(t:match("^(%d+)"))
					local link = t:find(":", 1, true) and "item:" .. t:gsub(";.*", "") or nil
					if id then L[#L + 1] = { id = id, q = tonumber(t:match(";(%d+)$")) or 1, link = link, icono = C_Item.GetItemIconByID(id), calidad = C_Item.GetItemQualityByID(id) } end
				end
			end
		end
	end
	if #L > 0 then G.PJ.banco = { hora = time(), items = L, deBagnon = true } end
end

function J.Objetos()
	local crudo, por, L = {}, {}, {}
	for bolsa = 0, 5 do leerBolsa(bolsa, crudo) end
	local enBolsas = #crudo
	if G.PJ.banco then for _, o in ipairs(G.PJ.banco.items) do if o.link or not esBolsa(o.id) then crudo[#crudo + 1] = o end end end
	for k, o in ipairs(crudo) do
		local var = variante(o.link)
		local clave = o.id .. (var and ":" .. var or "") .. (o.atado and "a" or "")
		local e = por[clave]
		if not e then
			local npc, nombre, calidad = precioNPC(o.link, o.id)
			local clase = G.Base.clase[o.id]
			local tipo = select(6, C_Item.GetItemInfoInstant(o.id))
			if G.Cajones.Es(o.id) then clase = nil -- un cajón vacío se entrega o se vende: no se usa, diga lo que diga el juego
			elseif not clase and not G.Base.obj[o.id] and tipo == Enum.ItemClass.Consumable then clase = "C" end
			e = { id = o.id, var = var, q = 0, bolsas = 0, banco = 0, atado = o.atado or false, link = o.link, calidad = calidad or o.calidad, icono = o.icono, npc = npc, clase = clase,
				nombre = nombre,
				sePone = tipo == Enum.ItemClass.Weapon or tipo == Enum.ItemClass.Armor or nil, esMision = o.esMision or tipo == Enum.ItemClass.Questitem or nil, misionHecha = o.mision and C_QuestLog.IsQuestFlaggedCompleted(o.mision) or nil }
			por[clave] = e
			L[#L + 1] = e
		end
		e.q = e.q + o.q
		local d = k <= enBolsas and "bolsas" or "banco"
		e[d] = e[d] + o.q
	end
	contarBanco(L, por)
	return L
end

-- ---- ¿te lo pide una misión? Las que tenés tomadas, siempre; las que todavía no, solo si son para vos, de tu nivel, y no las hiciste.
local CLASES = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
function J.Mision(id, P)
	local lista = G.Pide[id]
	if not lista then return end
	local mejor
	local suma, tomadas = 0, 0 -- las que ya tenés piden cada una lo suyo: se guarda para todas
	local mascara = CLASES[select(2, UnitClass("player"))] or 0
	for s in lista:gmatch("[^|]+") do
		local mision, n, minimo, nivel, lado, clases, prof, soloActiva, antes, nombre, zona = strsplit(";", s)
		mision, n, minimo, nivel, clases, antes = tonumber(mision), tonumber(n) or 1, tonumber(minimo) or 0, tonumber(nivel) or 0, tonumber(clases) or 0, tonumber(antes)
		local activa = visible(C_QuestLog.IsOnQuest(mision))
		local vale = activa
		if activa then suma, tomadas = suma + n, tomadas + 1 end
		if not activa and soloActiva == "" and not G.Cerrada(zona) and not nombre:find("Naxxramas", 1, true) and (lado == "" or (lado == "H") == P.horda) and (clases == 0 or bit.band(clases, mascara) > 0) and (prof == "" or P.prof[prof]) then
			vale = minimo <= P.nivel + 2 and nivel >= P.nivel - 5 and nivel <= P.nivel + 6 and not visible(C_QuestLog.IsQuestFlaggedCompleted(mision))
				and (not antes or visible(C_QuestLog.IsQuestFlaggedCompleted(antes)) or visible(C_QuestLog.IsOnQuest(antes)) or false)
		end
		if vale and (not mejor or activa and not mejor.activa or (activa and true or false) == mejor.activa and n > mejor.n) then
			nombre = nombre ~= "" and nombre or visible(C_QuestLog.GetTitleForQuestID(mision)) or "una misión"
			mejor = { id = mision, n = n, activa = activa and true or false, nombre = nombre, nivel = nivel,
				corto = activa and "te pide " .. n .. " la misión " .. nombre or "la misión " .. nombre .. " pide " .. n .. (zona ~= "" and " (" .. zona .. ", nivel " .. nivel .. ")" or "") }
			mejor.texto = activa and "No lo vendas: " .. mejor.corto .. ", que ya tenés." or "Guardalo: " .. mejor.corto .. " y todavía no la hiciste."
		end
	end
	if tomadas > 1 then
		mejor.n = suma
		mejor.corto = "te piden " .. suma .. " entre la misión " .. mejor.nombre .. " y " .. (tomadas == 2 and "otra más" or "otras " .. tomadas - 1)
		mejor.texto = "No lo vendas: " .. mejor.corto .. ", que ya tenés."
	end
	return mejor
end

-- ---- ¿este consumible te sirve a vos, hoy? Devuelve por qué no, y si alcanza con esperar unos niveles.
local SINMANA = { WARRIOR = true, ROGUE = true }
local LANZA = { MAGE = true, PRIEST = true, WARLOCK = true }
local FILO = { [0] = true, [1] = true, [6] = true, [7] = true, [8] = true, [15] = true }
local ROMO = { [4] = true, [5] = true, [10] = true }
function J.Consumo(id, P)
	local s = G.Consumo[id]
	if not s then return end
	local tipo, pide, cura, prof, puntos, clases, bien = strsplit(";", s)
	pide, cura, puntos, clases = tonumber(pide) or 0, tonumber(cura) or 0, tonumber(puntos) or 0, tonumber(clases) or 0
	local _, clase = UnitClass("player")
	if clases > 0 and bit.band(clases, CLASES[clase] or 0) == 0 then return "No es para tu clase." end
	if tipo == "m" and SINMANA[clase] then return "Da maná y tu clase no lo usa." end
	if pide > P.nivel + 5 then return "Todavía te falta mucho para usarlo: pide nivel " .. pide .. "." end
	if pide > P.nivel then return "Lo vas a poder usar en el nivel " .. pide .. ".", true end
	if prof ~= "" and puntos > (P.prof[prof] and P.prof[prof][1] or 0) then
		if not P.prof[prof] then return "Para usarlo hay que tener " .. prof .. "." end
		return "Para usarlo te falta " .. prof .. " " .. puntos .. ".", puntos <= P.prof[prof][1] + 25
	end
	if tipo == "p" and not P.prof["Pesca"] then return "Es para pescar y no conocés Pesca." end
	if tipo == "f" or tipo == "k" then
		if LANZA[clase] then return "Es para atacar con el arma y tu personaje usa hechizos." end
		local link = visible(GetInventoryItemLink("player", 16))
		local arma = link and select(7, C_Item.GetItemInfoInstant(link))
		if tipo == "f" and ROMO[arma] then return "Es para armas de filo y la tuya no tiene." end
		if tipo == "k" and FILO[arma] then return "Es para mazas y bastones, y tu arma es de filo." end
	end
	if tipo == "e" then
		if SINMANA[clase] then return "Mejora hechizos y tu clase no los usa." end
		local rama = G.MiRama()
		local R = rama and rama.peso.rango or {}
		if math.min(R.sp or 99, R.sd or 99) > math.min(R.str or 99, R.agi or 99, R.ap or 99) then return "Mejora hechizos y tu personaje pelea con el arma." end
	end
	if tipo == "h" and SINMANA[clase] then return "Mejora hechizos y tu clase no los usa." end
	if tipo == "b" and cura < P.nivel * 4 then return "A tu nivel cura muy poco." end
	if cura > 0 and tipo ~= "b" then -- pociones: flojas cuando dan menos de un sorbo de tu vida
		if cura < P.nivel * 5 then return tipo == "m" and "A tu nivel recupera muy poco maná." or "A tu nivel cura muy poco." end
		return
	end
	if (tipo == "v" or tipo == "m" or tipo == "c") and bien == "" and math.max(1, pide) <= P.nivel - 20 then return tipo == "m" and "A tu nivel recupera muy poco maná." or "A tu nivel cura muy poco." end
end

-- cuándo conviene usar algo que sí te sirve
local LLAVES = { [15869] = true, [15870] = true, [15871] = true, [15872] = true } -- las llaves esqueleto
function J.ParaQue(id)
	if LLAVES[id] then return "Usala para abrir cerraduras: se gasta." end
	local s = G.Consumo[id]
	if not s then return end
	local tipo, _, cura, _, _, _, bien = strsplit(";", s)
	if bien == "w" or tipo == "e" then return "Usalo antes de combatir: mejora tus estadísticas por un rato." end
	if tipo == "b" then return "Para curarte al terminar un combate." end
	if tipo == "p" then return "Usalo cuando vayas a pescar." end
	if tipo == "f" or tipo == "k" or tipo == "h" then return "Aplicalo a tu arma antes de combatir." end
	if cura ~= "" then return "Reservala para un combate difícil." end
	if tipo == "v" then return "Para recuperar vida entre combates." end
	if tipo == "m" then return "Para recuperar maná entre combates." end
	if tipo == "c" then return "Para recuperar vida y maná." end
end

-- ---- personaje
function J.Profesiones()
	local t = {}
	for id, nombre in pairs(PROFESIONES) do
		local s = C_SkillInfo.GetSkillLineInfoByID(id)
		if s and (s.maxRank or 0) > 0 then t[nombre] = { s.rank, s.maxRank } end
	end
	return t
end

-- Lo que se ve con la ventana de una profesión abierta se guarda: es lo más seguro.
function J.AnotarRecetas()
	if C_TradeSkillUI.IsTradeSkillLinked() or C_TradeSkillUI.IsTradeSkillGuild() then return false end
	local cambio = false
	for _, id in ipairs(C_TradeSkillUI.GetAllRecipeIDs() or {}) do
		local r = C_TradeSkillUI.GetRecipeInfo(id)
		local sabe = r and r.learned or nil
		if r and G.PJ.recetas[id] ~= sabe then
			G.PJ.recetas[id] = sabe
			cambio = true
		end
	end
	return cambio
end

-- El banco se pide recién cuando ya pisaste una ciudad: antes no hay banco ni nada guardado. Con nivel 12 se da por hecho.
function J.PisaCiudad()
	local m = C_Map.GetBestMapForUnit("player")
	if m and G.CiudadesDatos[m] then G.PJ.ciudad = true end
end
local function pideBanco() return not G.PJ.banco and not J.bancoVivo and (G.PJ.ciudad or (UnitLevel("player") or 1) >= 12) end
J.PideBanco = pideBanco
-- ¿hay algo que convenga vender en la subasta? Hasta entonces, saber qué se vende rápido no sirve de nada
function J.HayParaVender()
	for _, o in ipairs(G.R and G.R.items or {}) do if o.act == "Subasta" then return true end end
	return false
end
-- Lo que de verdad falta mostrarme. Casi todo se lee solo: esto pide abrir algo nada más que cuando no hay otra forma.
function J.Falta()
	local R, F = G.R, { precios = G.R ~= nil and G.R.dias == nil, banco = pideBanco(), prof = {} }
	for p, s in pairs(R and R.P.prof or {}) do
		if not G.Motor.RECOLECTAR[p] and s[1] > 1 and not R.P.conoce[p] then F.prof[#F.prof + 1] = p end
	end
	table.sort(F.prof)
	return F
end

-- un add-on: "falta", "apagado" o "activo"
function J.AddOn(n)
	if C_AddOns.IsAddOnLoaded(n) then return "activo" end
	return C_AddOns.DoesAddOnExist and C_AddOns.DoesAddOnExist(n) and "apagado" or "falta"
end
-- Lo que el libro necesita que hagas vos, uno por uno: si está al día, qué decir y qué hace el clic.
local OFICIO = { ["Alquimia"] = 171, ["Herrería"] = 164, ["Encantamiento"] = 333, ["Ingeniería"] = 202, ["Peletería"] = 165, ["Sastrería"] = 197, ["Minería"] = 186, ["Cocina"] = 185, ["Primeros auxilios"] = 129 }
-- Los precios cambian en horas: verde hasta TIBIO, amarillo hasta PASADO, naranja hasta VIEJO y después rojo.
-- Las ofertas para revender se siguen mostrando hasta DEJA. Todo en horas.
J.TIBIO, J.PASADO, J.VIEJO, J.DEJA = 3, 5, 8, 24
-- Tu último escaneo: "fresco", "tibio", "pasado" o "viejo", hace cuánto fue, y lo mismo en horas. Nada si no hay escaneo.
function J.Frescura(dias)
	dias = dias or G.R and G.R.dias
	if not dias then return end
	local h = J.HoraEscaneo()
	local pasaron = h and math.max(0, (time() - h) / 3600) or dias * 24
	if dias >= 2 then pasaron = math.max(pasaron, dias * 24) end
	local t = not h and (dias == 0 and "hoy" or dias == 1 and "ayer") or pasaron < 1 and "hace menos de una hora" or pasaron < 2 and "hace una hora"
		or pasaron < 48 and "hace " .. math.floor(pasaron) .. " horas" or "hace " .. math.floor(pasaron / 24) .. " días"
	return pasaron >= J.VIEJO and "viejo" or pasaron >= J.PASADO and "pasado" or pasaron >= J.TIBIO and "tibio" or "fresco", t, pasaron
end
-- Qué datos necesita el libro y cómo están. El banco y las recetas solo figuran cuando faltan: si no, no hay nada que hacer con ellos. todo: los cuatro.
function J.Estados(todo)
	local R, F, E = G.R, J.Falta(), {}
	if not R then return E end
	local d, b = R.dias, G.PJ.banco
	local como, hace = J.Frescura()
	local function hoja(t, detalle, filas) return function() G.Extras.Hoja({ t = t, d = detalle, filas = filas }) end end
	local esc = {
		{ icono = "INV_Misc_Map_01", t = "1. Hablá con un subastador", d = "Hay casas de subastas en las capitales de tu facción." },
		{ icono = "INV_Misc_Coin_01", t = "2. Abrí la pestaña Auctionator", d = "Está abajo, en la ventana de la subasta." },
		{ icono = "INV_Misc_Spyglass_03", t = "3. Hacé un escaneo completo", d = "Al terminar, los precios del libro se actualizan solos." },
	}
	local hay, au = J.HayAuctionator(), J.AddOn("Auctionator")
	if not hay then esc = {
		{ icono = "INV_Misc_Note_01", t = "1. " .. (au == "falta" and "Instalá Auctionator" or "Activá Auctionator"), d = au == "falta" and "Es gratuito: está en CurseForge." or "Está instalado pero apagado: botón AddOns, en la pantalla de personajes." },
		{ icono = "INV_Misc_Book_09", t = "2. Entrá al juego", d = "Lo reconozco solo." },
		{ icono = "INV_Misc_Spyglass_03", t = "3. Escaneá la subasta", d = "En la subasta, pestaña Auctionator, escaneo completo." } } end
	E[1] = { n = "Precios", ok = hay and como == "fresco", opcional = hay and (como == "tibio" or como == "pasado") or nil, naranja = como == "pasado" or nil,
		hacer = hoja("Actualizar los precios", hay and "Los precios cambian en pocas horas. Escaneá la subasta antes de vender o comprar." or "Los precios de tu subasta salen del add-on Auctionator.", esc),
		t = not hay and (au == "falta" and "Falta instalar Auctionator" or "Auctionator está desactivado") or not d and "Falta escanear la subasta"
			or como == "fresco" and "Al día, escaneo de " .. hace or como == "tibio" and "Escaneo de " .. hace .. ", conviene hacer otro" or como == "pasado" and "Escaneo de " .. hace .. ", hacé otro pronto" or "Vencidos, escaneo de " .. hace .. ": hacé otro" }
	local vivo = J.bancoVivo
	E[2] = { n = "Banco", ok = vivo or b ~= nil or not pideBanco(), hacer = hoja("Leer el banco", "No tengo los datos de tu banco. Se recuperan al abrirlo una vez, y después los recuerdo aunque cierres el juego.", {
		{ icono = "INV_Misc_Map_01", t = "1. Hablá con un banquero", d = "Hay bancos en las capitales y en algunos puertos neutrales." },
		{ icono = "INV_Box_02", t = "2. Esperá un segundo con el banco abierto", d = "Se lee solo. No hace falta mover nada." } }),
		t = vivo and "Al día" or b and "Al día, visto " .. G.Libro.piezas.hora(b.hora) or "No tengo sus datos, abrilo una vez", titulo = "Falta leer tu banco" }
	local p = F.prof[1]
	E[3] = { n = "Recetas", ok = p == nil, titulo = p and "Faltan tus recetas de " .. table.concat(F.prof, ", "), t = p and "Faltan las de " .. table.concat(F.prof, ", ") .. ", abrí su ventana una vez" or "Al día, conocés " .. R.P.cuantas .. " recetas", hacer = function()
		-- abre la ventana de la profesión; si el juego no deja, explica cómo
		local ok, abrio = pcall(function() return p and OFICIO[p] and C_TradeSkillUI.OpenTradeSkill(OFICIO[p]) end)
		if not (ok and abrio) then hoja("Leer tus recetas", "No tengo las recetas de " .. (p or "tu profesión") .. ". Se recuperan al abrir su ventana una vez, y después las recuerdo.", { { icono = G.IconoProf[p] or "INV_Scroll_03", t = "Abrí " .. (p or "tu profesión"), d = "Desde tu libro de hechizos, o desde la barra donde la tengas." } })() end
	end }
	-- TradeSkillMaster suma, pero no es obligatorio: si falta va en ámbar, nunca en rojo
	local V, e, ts = G.Ventas, G.Ventas.Edad(), J.AddOn("TradeSkillMaster")
	local viejo = V.tsm and e > 3
	E[4] = { n = "Ventas", ok = V.tsm and not viejo or nil, opcional = true,
		t = viejo and "Sin cambios hace " .. e .. " días, abrí la aplicación de TSM" or V.tsm and "Al día, datos de TradeSkillMaster " .. (e == 0 and "de hoy" or e == 1 and "de ayer" or "de hace " .. e .. " días")
			or "Del @VENTAS@. " .. (ts == "falta" and "Recomendado: TradeSkillMaster" or ts == "apagado" and "TradeSkillMaster está apagado" or "TSM perdió sus datos"),
		hacer = function() G.Tsm.Abrir() end }
	if todo then return E end
	local V_ = {}
	for k, e_ in ipairs(E) do if not e_.ok and (k ~= 4 or ts ~= "falta" or J.HayParaVender()) or e_.ok and k ~= 2 and k ~= 3 then V_[#V_ + 1] = e_ end end
	-- lo que no es un dato: otro jugador tiene una versión más nueva de este libro
	local nueva = G.Aviso.Nueva()
	if nueva then V_[#V_ + 1] = { n = "Versión nueva", opcional = true, t = "La " .. nueva, hacer = hoja("Hay una versión nueva del libro", "Otro jugador ya usa la " .. nueva .. ". La tuya es la " .. G.Aviso.version .. ".", {
		{ icono = "INV_Misc_Note_01", t = "1. Salí del juego y abrí WowUp", d = "O el programa con el que bajás tus add-ons." },
		{ icono = "INV_Misc_Book_09", t = "2. Actualizá el Grimorio", d = "Tus datos y tus marcas quedan como están." } }), clic = "Clic para ver cómo actualizarlo." } end
	return V_
end

function J.Personaje(pausa)
	local prof, sabe, fama, facciones, cuantas = J.Profesiones(), {}, {}, {}, 0
	local conoce, solas = {}, 0
	-- con menos puntos que la última vez, dejó la profesión y la aprendió de nuevo: las recetas anotadas ya no valen
	G.PJ.puntos = G.PJ.puntos or {}
	for n, d in pairs(prof) do
		if d[1] < (G.PJ.puntos[n] or 0) then for _, r in ipairs(G.Base.rec) do if r.p == n then G.PJ.recetas[r.rid] = nil end end end
		G.PJ.puntos[n] = d[1]
	end
	for k, r in ipairs(G.Base.rec) do
		if prof[r.p] then
			local sola = C_SpellBook.IsSpellKnown(r.rid)
			if sola then solas = solas + 1 end
			if G.PJ.recetas[r.rid] or sola then
				sabe[r.rid], conoce[r.p] = true, true
				cuantas = cuantas + 1
			end
			if r.fac then facciones[r.fac] = true end
			for _, c in ipairs(G.Base.viajes.V[r.rid] or {}) do if c.fac then facciones[c.fac] = true end end
		end
		if k % 200 == 0 then pausa() end
	end
	for _, f in pairs(G.FamaDeZona) do facciones[f] = true end
	for f in pairs(facciones) do
		local d = C_Reputation.GetFactionDataByID(f)
		if d then fama[f] = visible(d.reaction) end
	end
	-- dónde está parado, para elegir el vendedor más cercano
	local lugar
	pcall(function()
		local m = C_Map.GetBestMapForUnit("player")
		local p = m and C_Map.GetPlayerMapPosition(m, "player")
		if not p then return end
		lugar = { visible(p.x) * 100, visible(p.y) * 100 }
		local cont, q = C_Map.GetWorldPosFromMapPos(m, p)
		if (cont == 0 or cont == 1) and q then J.mundo = { cont, visible(q.x), visible(q.y) } end -- en una mazmorra queda la entrada
	end)
	local nombre, apellido = UnitName("player")
	nombre, apellido = visible(nombre) or "", visible(apellido) or ""
	return { lugar = lugar, mundo = J.mundo, dinero = (visible(GetMoney()) or 0) / 100, nivel = visible(UnitLevel("player")) or 1, zona = GetRealZoneText() or "", horda = UnitFactionGroup("player") == "Horde",
		nombre = apellido ~= "" and nombre .. " " .. apellido or nombre, clase = UnitClass("player"), raza = UnitRace("player"), xp = visible(UnitXP("player")) or 0, xpMax = (visible(UnitLevel("player")) or 1) < 60 and visible(UnitXPMax("player")) or 0,
		prof = prof, sabe = sabe, cuantas = cuantas, conoce = conoce, solas = solas, fama = fama, items = J.Objetos() }
end

-- ---- lo que lleva puesto
local MOD = { STRENGTH = "str", AGILITY = "agi", STAMINA = "sta", INTELLECT = "int", SPIRIT = "spi", ATTACK_POWER = "ap", RANGED_ATTACK_POWER = "rap", SPELL_POWER = "sp", SPELL_DAMAGE_DONE = "sd", SPELL_HEALING_DONE = "heal",
	CRIT_RATING = "crit", CRIT_MELEE_RATING = "crit", CRIT_SPELL_RATING = "crit", HIT_RATING = "hit", HIT_MELEE_RATING = "hit", HIT_SPELL_RATING = "hit", HASTE_RATING = "haste", EXPERTISE_RATING = "exp", DEFENSE_SKILL_RATING = "def",
	DODGE_RATING = "dodge", PARRY_RATING = "parry", BLOCK_RATING = "block", BLOCK_VALUE = "bv", MANA_REGENERATION = "mp5", POWER_REGEN0 = "mp5", DAMAGE_PER_SECOND = "dps", EXTRA_ARMOR = "barm" }
-- Los números de un enlace, con los nombres cortos que usa Equipo.lua
-- Los números tal como los escribe el juego en el cartel del objeto: "+3 Fuerza", "108 p. de armadura". Es lo único que siempre trae
-- lo del sufijo ("de la bestia", "del oso"): la función de números del juego puede devolver la pieza pelada.
local NOMBRES
-- Las piezas de números al azar traen algunos en una frase verde: "Equipar: Aumenta hasta 2 p. el daño y la sanación de los hechizos y
-- efectos mágicos". Solo las que suman siempre: las que valen contra algo, por un rato o en algún lugar no son un número de la pieza.
local ESCUELAS = { { "arcan", "sar" }, { "fuego", "sfu" }, { "escarcha", "sfr" }, { "sagrad", "ssa" }, { "naturaleza", "sna" }, { "sombras", "sso" } }
local function deFrase(s)
	s = s:match("^Equipar: (.+)$")
	if not s then return end
	s = s:lower():gsub("sanaci\195\147n", "sanación"):gsub("%.%s*$", "") .. " "
	for _, no in ipairs({ "contra ", "durante ", "cuando", "cada vez", "probabilidad", "área", " tu hechizo", "diablillo", "mascota", "%. " }) do
		if s:gsub(" p%.", ""):find(no) then return end
	end
	if s:find("maná cada 5 s", 1, true) then return "mp5", tonumber(s:match("(%d+)[^%d]- de maná cada 5")) end
	local n = tonumber(s:match("%d+"))
	if not n or s:find("%d+[^%d]+%d") or s:find("%", 1, true) then return end
	if s:find("poder de ataque", 1, true) then return s:find("a distancia", 1, true) and not s:find("cuerpo a cuerpo", 1, true) and "rap" or "ap", n end
	if not (s:find("hechizos", 1, true) or s:find("efectos", 1, true)) then return end
	if s:find("daño", 1, true) and s:find("sanación", 1, true) then return "sp", n end
	if s:find("sanación", 1, true) then return "heal", n end
	if not s:find("daño", 1, true) then return end
	local cual, cuantas = "sd", 0
	for _, e in ipairs(ESCUELAS) do if s:find(e[1], 1, true) then cual, cuantas = e[2], cuantas + 1 end end
	if cuantas < 2 then return cual, n end
end
local MAGIA = { sp = true, sd = true, heal = true, sar = true, sfu = true, sfr = true, ssa = true, sna = true, sso = true }
local function deTexto(lineas, frases)
	if not NOMBRES then
		NOMBRES = {}
		for n, c in pairs(MOD) do
			local s = _G["ITEM_MOD_" .. n .. "_SHORT"]
			if type(s) == "string" then NOMBRES[s:lower()] = c end
		end
		for _, c in ipairs({ "str", "agi", "sta", "int", "spi" }) do NOMBRES[G.NombreNumero[c]:lower()] = c end
	end
	local t = {}
	for _, l in ipairs(lineas or {}) do
		local s = visible(l.leftText)
		-- los encantamientos también cuentan: si cambiás la pieza, los perdés
		if type(s) == "string" then
			s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
			local signo, v, n = s:match("^([%+%-])(%d[%d%.]*) (.+)$")
			local c = n and NOMBRES[(n:gsub("^p%. ", ""):gsub("^de ", ""):gsub("%.$", "")):lower()]
			if c then t[c] = (t[c] or 0) + tonumber((v:gsub("%.", ""))) * (signo == "-" and -1 or 1) end
			if frases then
				local c2, v2 = deFrase(s)
				if c2 and v2 then frases[c2] = (frases[c2] or 0) + v2 end
			end
			local arm = s:match("^(%d[%d%.]*) p%. de armadura$") or s:match("^(%d[%d%.]*) armadura$")
			if arm then t.armor = tonumber((arm:gsub("%.", ""))) end
			local dps = s:match("^%((%d+[%.,]?%d*) .-daño por segundo%)$")
			if dps then t.dps = tonumber((dps:gsub(",", "."))) end
		end
	end
	return t
end
J.DeTexto = deTexto
local function delJuego(link)
	local ok, s = pcall(C_Item.GetItemStats, link)
	local t = {}
	for k, v in pairs(ok and type(s) == "table" and s or {}) do
		v = visible(v)
		if type(v) == "number" then
			local n = k:match("^ITEM_MOD_(.-)_SHORT$") or k:match("^ITEM_MOD_(.+)$")
			local c = n and MOD[n] or (k == "RESISTANCE0_NAME" or n == "ARMOR") and "armor"
			if c then t[c] = math.max(t[c] or 0, v) end
		end
	end
	return t
end
local function cartelDe(link)
	local ok, d = pcall(function() return C_TooltipInfo.GetHyperlink(link) end)
	return ok and type(d) == "table" and d.lines or nil
end
J.CartelDe = cartelDe
-- "Clases: Guerrero": el juego lo dice en el cartel del objeto, y mis datos no siempre lo traen.
-- true: es de otra clase. false: la podés usar. nil: el juego todavía no cargó el objeto. Segundo valor: es una suposición, falta que el juego lo confirme. pedir: que lo cargue.
local CLASES, PEDIDAS = {}, {}
-- que el juego la cargue, una sola vez; cuando llega, el libro vuelve a calcular
local function cargar(id)
	J.Ficha(id)
	if PEDIDAS[id] or ESPERO[id] then return end
	PEDIDAS[id], ESPERO[id] = true, { [id] = id }
	C_Item.RequestLoadItemDataByID(id)
end
function J.OtraClase(id, pedir)
	if CLASES[id] ~= nil then return CLASES[id] end
	if not C_Item.IsItemDataCachedByID or not C_Item.IsItemDataCachedByID(id) then
		local de = G.ClaseSupuesta[id]
		if de and not (" " .. de .. " "):find(" " .. select(2, UnitClass("player")) .. " ", 1, true) then
			cargar(id)
			return true, true
		end
		if pedir then cargar(id) end
		return
	end
	local L = cartelDe("item:" .. id)
	if not L or #L < 2 then return end
	local molde = "^" .. (ITEM_CLASSES_ALLOWED or "Clases: %s"):gsub("[%(%)%.%+%-%*%?%[%]%^%$]", "%%%0"):gsub("%%s", "(.+)") .. "$"
	local nombre, clase = UnitClass("player")
	local mias = { [nombre or ""] = true, [LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[clase] or ""] = true, [LOCALIZED_CLASS_NAMES_FEMALE and LOCALIZED_CLASS_NAMES_FEMALE[clase] or ""] = true }
	local otra = false
	for _, l in ipairs(L) do
		local s = visible(l.leftText)
		local dice = type(s) == "string" and s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match(molde)
		if dice then
			otra = true
			for c in dice:gmatch("[^,]+") do if mias[strtrim(c)] then otra = false end end
		end
	end
	CLASES[id] = otra
	return otra
end
function J.YaSeQueEsDeOtra(id) return CLASES[id] == true end
-- Los números de verdad de esa pieza en particular. lineas: las del cartel que se está mirando, si ya están a mano.
local NUMEROS = {}
function J.Numeros_(link, lineas)
	if NUMEROS[link] and not lineas then return NUMEROS[link] end
	-- las frases se leen solo en las de números al azar: de las demás, mis datos ya las traen
	local p = G.Pieza(tonumber(link:match("item:(%d+)")) or 0)
	local frases = (not p or p.numeros == "") and {} or nil
	local t, x = delJuego(link), deTexto(lineas or cartelDe(link), frases)
	for c, v in pairs(x) do t[c] = v end -- donde el cartel dice un número, manda el cartel
	local magia = false
	for c in pairs(MAGIA) do magia = magia or t[c] ~= nil end
	for c, v in pairs(frases or {}) do if not t[c] and not (magia and MAGIA[c]) then t[c] = v end end -- el juego ya lo dijo: es el mismo número
	t.enc, t.salta = G.Talento.Encanto(link) -- lo que suma a cada golpe el encantamiento del arma
	if next(t) and next(x) then NUMEROS[link] = t end -- sin cartel puede ser que todavía no lo cargó
	return t
end
local HUECOS = { { 1, "Cabeza" }, { 10, "Manos" }, { 2, "Cuello" }, { 6, "Cintura" }, { 3, "Hombros" }, { 7, "Piernas" }, { 15, "Espalda" }, { 8, "Pies" }, { 5, "Pecho" }, { 11, "Anillo 1" }, { 9, "Muñecas" }, { 12, "Anillo 2" }, { 16, "Mano derecha" }, { 13, "Abalorio 1" }, { 18, "A distancia" }, { 14, "Abalorio 2" }, { 17, "Mano izquierda" } }
function J.Equipo()
	local L, _, clase = {}, UnitClass("player")
	for k, h in ipairs(HUECOS) do
		local e = { ranura = h[1], hueco = h[1] == 18 and (clase == "PALADIN" or clase == "DRUID" or clase == "SHAMAN") and "Reliquia" or h[2] }
		local link = visible(GetInventoryItemLink("player", h[1]))
		if link then
			e.id = tonumber(link:match("item:(%d+)"))
			local nombre, _, calidad = J.Ficha(e.id, link)
			e.link, e.nombre, e.calidad = link, nombre or "Objeto " .. (e.id or ""), calidad
			e.nivel = C_Item.GetDetailedItemLevelInfo(link)
			local ok, d = pcall(function() return C_TooltipInfo.GetInventoryItem("player", h[1]) end)
			e.st = J.Numeros_(link, ok and type(d) == "table" and d.lines or nil)
		end
		L[k] = e
	end
	return L
end
-- el árbol de talentos que estás usando
local function arbol() return C_SpecializationInfo.GetCombatConfigIDForSpecGroup(C_SpecializationInfo.GetActiveSpecGroup()) or C_ClassTalents.GetActiveConfigID() end
-- ¿pusiste puntos en ese talento? nil si el juego no lo dice
function J.Tiene(nodo)
	local v = J.Rango(nodo)
	return v and v > 0
end
-- cuántos puntos pusiste en él; nil si el juego no lo dice
function J.Rango(nodo)
	local ok, v = pcall(function()
		local n = C_Traits.GetNodeInfo(arbol(), nodo)
		return n and visible(n.ID) ~= 0 and visible(n.ranksPurchased) or nil -- el juego contesta con ID 0 cuando no conoce el talento
	end)
	return ok and type(v) == "number" and v or nil
end
-- Tu rama según los talentos que pusiste: devuelve número de rama y puntos en cada una. Sin talentos todavía, nil.
function J.Rama()
	local _, clase = UnitClass("player")
	local C = G.Clases[clase]
	if not C then return end
	local pts, total = { 0, 0, 0 }, 0
	pcall(function()
		local conf = arbol()
		for k, r in ipairs(C.ramas) do
			for _, id in ipairs(r.nodos) do
				local n = C_Traits.GetNodeInfo(conf, id)
				local v = n and visible(n.ranksPurchased) or 0
				pts[k], total = pts[k] + v, total + v
			end
		end
	end)
	if total == 0 then return nil, pts end
	local m = 1
	for k = 2, 3 do if pts[k] > pts[m] then m = k end end
	return m, pts
end

-- tu poder de ataque, cuerpo a cuerpo y a distancia; nil si el juego no lo dice
-- Golpe que ya te dan los talentos (de cada 100) y cuántos puntos de equipo hacen falta para 1 más. La hoja del personaje de WoW Forever los suma igual
function J.Golpe(forma)
	local function de(f, ...)
		if not f then return end
		local ok, v = pcall(f, ...)
		v = ok and visible(v)
		return type(v) == "number" and v or nil
	end
	local cual = forma == "b" and 8 or forma == "c" and 7 or 6 -- hechizos, a distancia, cuerpo a cuerpo
	local puntos, da = de(GetCombatRating, cual), de(GetCombatRatingBonus, cual)
	return de(cual == 8 and GetSpellHitModifier or cual == 7 and GetRangedHitModifier or GetHitModifier) or 0, puntos and da and puntos > 0 and da > 0 and puntos / da or nil
end
function J.Poder()
	local function de(f)
		if not f then return end
		local a, b, c = f("player")
		a, b, c = visible(a), visible(b), visible(c)
		return type(a) == "number" and a + (b or 0) + (c or 0) or nil
	end
	return de(UnitAttackPower), de(UnitRangedAttackPower)
end
-- los cinco números que le importan a tu forma de pelear: { nombre, valor }
function J.Numeros(peso)
	peso = peso or {}
	local function n(f, k, ...)
		if not f then return end
		local v = visible((select(k, f(...))))
		return type(v) == "number" and v or nil
	end
	local function fuerza(f)
		local a, b, c = n(f, 1, "player"), n(f, 2, "player"), n(f, 3, "player")
		return a and a + (b or 0) + (c or 0)
	end
	local function hechizos(f)
		local m
		for escuela = 2, 7 do
			local v = n(f, 1, escuela)
			if v and (not m or v > m) then m = v end
		end
		return m
	end
	local L, critico = {}, nil
	local function mas(t, v) L[#L + 1] = { t, v } end
	local cura, magia, lejos = peso.heal, peso.sd or peso.heal, peso.rap or (peso.rdps or 0) > 0
	if magia then mas("Intelecto", n(UnitStat, 2, "player", 4))
	elseif (peso.agi or 0) > (peso.str or 0) then mas("Agilidad", n(UnitStat, 2, "player", 2))
	else mas("Fuerza", n(UnitStat, 2, "player", 1)) end
	mas("Aguante", n(UnitStat, 2, "player", 3))
	mas("Armadura", n(UnitArmor, 2, "player"))
	if cura then mas("Sanación", n(GetSpellBonusHealing, 1))
	elseif magia then mas("Hechizos", hechizos(GetSpellBonusDamage))
	elseif lejos then mas("P. a distancia", fuerza(UnitRangedAttackPower))
	else mas("P. de ataque", fuerza(UnitAttackPower)) end
	if magia then critico = hechizos(GetSpellCritChance) elseif lejos then critico = n(GetRangedCritChance, 1) else critico = n(GetCritChance, 1) end
	mas("Crítico", critico and (string.format("%.2f%%", critico):gsub("%.", ",")))
	return L
end

-- ---- precios de Auctionator
local function API() return Auctionator and Auctionator.API and Auctionator.API.v1 end
function J.HayAuctionator()
	local a = API()
	return a ~= nil and a.GetAuctionPriceByItemID ~= nil
end
local function pedir(f, ...)
	if not f then return nil end
	local ok, v = pcall(f, NOMBRE, ...)
	return ok and type(v) == "number" and v or nil
end

-- Precio exacto, en cobre y sin tocar: el mismo que muestra Auctionator. De una pieza con sufijo es el de la variante más barata.
-- Auctionator guarda precios de hace semanas: si no estaba en tu último escaneo, hoy no hay ninguno a la venta. Lo segundo es de hace cuántos días.
local guardado -- solo se vuelve a leer todo cuando Auctionator avisa que cambió algo o aparece un objeto nuevo
function J.PrecioPieza(id)
	if not J.HayAuctionator() then return end
	local p, dias = pedir(API().GetAuctionPriceByItemID, id), pedir(API().GetAuctionAgeByItemID, id)
	if not p or p <= 0 or not dias or dias > (guardado and guardado.ultimo or 0) then return end
	return p, dias
end
-- A qué hora empezó tu último escaneo. Lo anota Auctionator; si no, la hora en que nos avisó de precios nuevos.
function J.HoraEscaneo()
	local s, h = Auctionator and Auctionator.SavedState, 0
	for _, k in ipairs({ "TimeOfLastBrowseScan", "TimeOfLastReplicateScan", "TimeOfLastGetAllScan" }) do
		local v = type(s) == "table" and s[k]
		if type(v) == "number" and v > h then h = v end
	end
	return h > 0 and h or G.DB.escaneo
end

-- con qué clave guarda Auctionator lo que dice este enlace
local function claveDe(id, link)
	local c
	if link then pcall(function() Auctionator.Utilities.DBKeyFromLink(link, function(L) c = L[1] end) end) end
	return type(c) == "string" and c or tostring(id)
end
-- Lo típico: la mediana de lo visto en los últimos 8 días; con uno o dos días, el más bajo. Lo segundo dice si el precio es firme: 3 días o más,
-- y por lo común 20 o más a la venta. Lo tercero, a cuánto estaba la última vez antes de hoy: si ya venía bajando, no es una oferta.
local function tipico(id, hoy, link)
	local d = Auctionator.Database
	local ok, h = pcall(function() return d and d.GetPriceHistory and d:GetPriceHistory(claveDe(id, link)) end)
	if not ok or type(h) ~= "table" then return hoy end
	local ultimo, v, hay, antes = 0, {}, {}, nil
	for _, e in ipairs(h) do if type(e.rawDay) == "number" and e.rawDay > ultimo then ultimo = e.rawDay end end
	for _, e in ipairs(h) do
		local p = e.maxSeen or e.minSeen
		if type(e.rawDay) == "number" and e.rawDay > ultimo - 8 and type(p) == "number" then
			v[#v + 1] = p
			hay[#hay + 1] = type(e.available) == "number" and e.available or 0
			if e.rawDay < ultimo and (not antes or e.rawDay > antes.d) then antes = { d = e.rawDay, p = p } end
		end
	end
	if #v == 0 then return hoy end
	table.sort(v)
	table.sort(hay)
	local m = math.floor(#v / 2)
	return #v < 3 and v[1] or #v % 2 == 1 and v[m + 1] or (v[m] + v[m + 1]) / 2, #v >= 3 and hay[math.ceil(#hay / 2)] >= 20, antes and antes.p
end

-- Cuántos lugares tiene una bolsa común, según su propio cartel ("Bolsa de 14 casillas"). Nada si no es una bolsa o no se sabe.
local LUGARES = {}
function J.LugaresDe(id)
	if LUGARES[id] ~= nil then return LUGARES[id] or nil end
	local _, _, tipo, _, _, clase, sub = C_Item.GetItemInfoInstant(id)
	if clase ~= Enum.ItemClass.Container or sub ~= 0 then LUGARES[id] = false return end
	local ok, t = pcall(C_TooltipInfo.GetItemByID, id)
	for k, l in ipairs(ok and t and t.lines or {}) do
		local s = k > 1 and visible(l.leftText)
		local n = type(s) == "string" and s:lower():find((tipo or ""):lower(), 1, true) and tonumber(s:match("%d+"))
		if n and n >= 2 and n <= 40 then LUGARES[id] = n return n end
	end
end
-- lugares de las cuatro bolsas que llevás, de la más chica a la más grande (0 si el hueco está vacío)
function J.BolsasPuestas()
	local L = {}
	for b = 1, 4 do L[b] = C_Container.GetContainerNumSlots(b) or 0 end
	table.sort(L)
	return L
end

-- lo mismo para un objeto que no entra en tus cuentas: lo que paga un vendedor y lo típico, en platas (0 si no se sabe)
function J.Suelto(id)
	local npc = precioNPC(nil, id)
	local hoy = J.PrecioPieza(id)
	return npc or 0, hoy and (tipico(id, hoy) or 0) / 100 or 0, FICHAS[id] ~= nil or G.Base.obj[id] ~= nil -- lo tercero: si ya se sabe de verdad lo que paga
end

-- ¿Se liga al agarrarlo, o es de misión? Eso no pasa por la subasta. Si el juego todavía no lo sabe, no.
function J.SeLiga(id)
	local liga = visible((select(14, C_Item.GetItemInfo(id))))
	return liga == 1 or liga == 4
end

-- Devuelve la tabla {[id] = {precio, típico, días}} y de hace cuántos días es el último escaneo.
-- Cuentan como "en venta" solo los del último escaneo: buscar un objeto suelto no lo renueva entero.
function J.PreciosCambiaron() guardado = nil end
function J.Precios(objetos, pausa)
	if guardado then
		local nuevo = false
		for _, o in ipairs(objetos) do if (o.var or not G.Base.obj[o.id]) and not guardado.mirados[o.var and o.id .. ":" .. o.var or o.id] then nuevo = true end end
		if not nuevo then return guardado.vigentes, guardado.ultimo end
	end
	local a, todos, porDia, n, mirados = API(), {}, {}, 0, {}
	J.vistos = todos
	if not J.HayAuctionator() then return {}, nil end
	local function mirar(id, link, var)
		local clave = var and id .. ":" .. var or id
		if todos[clave] then return end
		local p = link and pedir(a.GetAuctionPriceByItemLink, link) or not var and pedir(a.GetAuctionPriceByItemID, id)
		if not p or p <= 0 then return end
		local dias = link and pedir(a.GetAuctionAgeByItemLink, link) or pedir(a.GetAuctionAgeByItemID, id) or 0
		todos[clave] = { p, 0, dias, link = link, id = id }
		porDia[dias] = (porDia[dias] or 0) + 1
		n = n + 1
	end
	for _, o in ipairs(objetos) do
		mirar(o.id, o.link, o.var)
		mirados[o.var and o.id .. ":" .. o.var or o.id] = true
	end
	local k = 0
	for id in pairs(G.Base.obj) do
		mirar(id)
		k = k + 1
		if k % 50 == 0 then pausa() end
	end
	local dias = {}
	for d in pairs(porDia) do dias[#dias + 1] = d end
	table.sort(dias)
	local ultimo = dias[#dias]
	for _, d in ipairs(dias) do if porDia[d] >= math.min(100, n / 4) then ultimo = d break end end
	local vigentes, cuantos = {}, 0
	k = 0
	for id, e in pairs(todos) do
		if e[3] <= ultimo then
			e[2], e[4], e[5] = tipico(e.id, e[1], e.link)
			vigentes[id] = e
			cuantos = cuantos + 1
		end
		k = k + 1
		if k % 50 == 0 then pausa() end
	end
	if n > 0 then guardado = { vigentes = vigentes, ultimo = ultimo, mirados = mirados } end
	J.escaneoEntero = cuantos >= 500 -- con unas búsquedas sueltas no se puede decir que algo no está a la venta
	return vigentes, ultimo
end
