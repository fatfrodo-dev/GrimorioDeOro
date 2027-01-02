-- Página "Lo que viene": un camino con una parada por nivel y lo que se habilita en cada una; la montura, en grande. A la derecha, la meta: qué pide, qué ya cumplís y dónde ir.
local _, G = ...
local L = G.Libro
local Z = L.piezas
local V = {}
G.Viene = V
local en, renglon = Z.en, Z.renglon
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
local I = "Interface\\Icons\\"
local RANGO = { "Aprendiz", "Oficial", "Experto", "Artesano" }

-- ---- montar. Quién enseña, por raza: ForeverDB del 27/12/2026 (nombres del cliente en español), comparado con Raiddex y WoW Forever Builds.
-- { quién, zona, x, y, facción que hace el descuento }
local EQUITACION = {
	Human = { "Randal Predatio", "Bosque de Elwynn", 84.3, 64.9, 72 }, Dwarf = { "Ulthaan Ferrocorno", "Dun Morogh", 63.9, 50.1, 47 }, NightElf = { "Jartsam", "Darnassus", 38.3, 16.3, 69 }, Gnome = { "Binjy Plumasilba", "Dun Morogh", 49.1, 48.1, 54 },
	Orc = { "Kildar", "Orgrimmar", 69.4, 13.1, 76 }, Scourge = { "Velma Warnam", "Claros de Tirisfal", 60.1, 52.6, 68 }, Tauren = { "Kar Tormensón", "Mulgore", 46.8, 62.0, 81 }, Troll = { "Xar'Ti", "Durotar", 55.2, 75.6, 530 },
}
local CIELONATO = { "Genn Buentiempo", "Isla Zephras", 53.8, 81.3 } -- el mismo para las dos facciones
-- La montura de clase: la misión también enseña a montar (Raiddex y Forever Briefing).
local DE_CLASE = {
	PALADIN = { A = { "Duthorian Rall", "Ciudad de Ventormenta", 50.4, 47.7, "Libro de la nobleza" }, H = { "Danitha Morr", "Claros de Tirisfal", 22.1, 44.7, "Informar a Danitha", "La misión empieza en Entrañas, con Alodan el Esperanzado o Garen Largo." } },
	WARLOCK = { A = { "Strahad Farsan", "Los Baldíos", 62.6, 35.5, "Invoca un malignoecus", "En su torre, cerca de Trinquete, que es un pueblo neutral." } },
}
DE_CLASE.WARLOCK.H = DE_CLASE.WARLOCK.A
local PRECIO = { [40] = 100, [60] = 1000 } -- en oro; con Honorable, 10% menos
local visible = G.Juego.visible

local function sabe(...)
	for _, id in ipairs({ ... }) do
		for _, f in ipairs({ C_SpellBook and C_SpellBook.IsSpellKnown or false, IsSpellKnown or false }) do
			local ok, si = pcall(f or error, id)
			if ok and visible(si) == true then return true end
		end
	end
	return false
end
-- hasta dónde sabe montar: 0, 40 o 60
function V.Monta()
	local ok, s = pcall(C_SkillInfo.GetSkillLineInfoByID, 762)
	local n = ok and s and visible(s.rank) or 0
	if n >= 150 or sabe(33391, 23214, 23161) then return 60 end
	return (n >= 75 or sabe(33388, 13819, 5784)) and 40 or 0
end
local function instructor()
	local _, raza, n = UnitRace("player")
	n = visible(n)
	return EQUITACION[raza] or (n == 95 or n == 96) and CIELONATO or nil
end
local function honorable(f)
	local ok, d = pcall(C_Reputation.GetFactionDataByID, f or 0)
	return f ~= nil and ok and d ~= nil and (visible(d.reaction) or 0) >= 6
end
local function faltan(n, uno, varios) return n .. " " .. (n == 1 and uno or varios) end
local function sitio(zona) return ({ ["Bosque de Elwynn"] = "el Bosque de Elwynn", ["Claros de Tirisfal"] = "los Claros de Tirisfal", ["Isla Zephras"] = "la Isla Zephras" })[zona] or zona end

-- Cada cosa: { clave, icono, corto, t, d, costo (en plata; 0 es gratis; nada, no se sabe), nv, puntos, lugar, pide = { { se cumple, qué, cómo vas } }, donde = { título, detalle }, nota, viaje }
local function delOficio(R, d)
	local n, s, tope = d.nombre, d.nivel, d.tope
	local sig = math.floor(tope / 75 + 0.5) + 1
	local r = tope < 300 and (G.Base.rangos[n] or {})[sig]
	if not r or r[4] - R.P.nivel > 15 then return end
	local nv, pide = R.P.nivel, {}
	if r[4] > 0 then pide[1] = { nv >= r[4], "Nivel " .. r[4], nv >= r[4] and "Tu nivel: " .. nv or "Te faltan " .. r[4] - nv } end
	if r[3] > 0 then pide[#pide + 1] = { s >= r[3], r[3] .. " puntos de " .. n, s >= r[3] and "Tenés " .. s or "Te faltan " .. r[3] - s } end
	local x = { clave = n, icono = I .. G.IconoProf[n], corto = RANGO[sig] .. " de " .. n, nv = r[4], pide = pide, prof = n, rango = RANGO[sig], puntos = { s, r[3] }, sube = "Sube tu límite a " .. r[2], costo = r[10] / 100 * (r[5] == "M" and 1 or R.fama(r[11])) }
	local via = R.viaje(r[12])
	local viaje = r[12] == R.aca and 0 or via.total
	x.lugar = G.Lugar(r[7] .. ", " .. r[8] .. " (" .. r[9] .. ")")
	x.mazmorra = G.Mazmorras.De(r[8]) and r[8] or nil
	local maz = r[9]:find("mazmorra", 1, true) and G.Mazmorras.De(r[8])
	local adentro = maz and " Está adentro de la mazmorra " .. (maz.z or r[8]) .. ", para niveles " .. maz.niv[1] .. " a " .. maz.niv[2] .. "." or ""
	local pueblo = (r[8]:match("^([^,]+)") or r[8])
	x.sitio = { r[7], pueblo .. (maz and ", adentro de la mazmorra " .. (maz.z or r[8]) .. ", para niveles " .. maz.niv[1] .. " a " .. maz.niv[2] or "") }
	if r[5] == "M" then
		x.costo = 0
		x.sitio = { "Misión \"" .. r[6] .. "\"", r[7] .. ", en " .. pueblo, r[14] ~= "" and r[14] or nil }
		x.junta = r[14] ~= "" and not r[14]:find("pacientes", 1, true) -- hay que llevarle cosas: no es gratis del todo
		x.donde = { "Misión \"" .. r[6] .. "\"", r[14] }
	elseif r[5] == "L" then
		-- el mismo libro puede estar en la subasta: vale lo que salga menos, contando el vuelo
		local libro = (r[13] or 0) > 0 and R.enSubasta(r[13], ({ [16084] = 9980, [16072] = 9775, [16083] = 9995 })[r[13]]) or 0
		if libro > 0 and (viaje < 0 or libro <= x.costo + viaje + (viaje == 0 and 0 or R.aj.viaje)) then
			x.costo, viaje, x.lugar = libro, 0, nil
			x.sitio = { "En la subasta", "\"" .. r[6] .. "\"" }
			x.donde = { "Comprá el libro en la subasta", "\"" .. r[6] .. "\". Con el vuelo, el vendedor sale más caro." }
		else
			x.sitio[3] = "Vende el libro \"" .. r[6] .. "\"."
			x.donde = { "Comprale el libro a " .. r[7], "\"" .. r[6] .. "\"." }
		end
	else x.donde = { "Hablá con " .. r[7], "Te enseña " .. RANGO[sig] .. " y sube el límite a " .. r[2] .. "." .. adentro } end
	x.viaje, x.aca, x.barco = viaje, r[12] == R.aca, via.barco > 0
	G.Marcas.Que(x.lugar, "p:" .. n .. ":" .. tope, r[5] == "L" and "comprar" or "aprender", x.corto, x.costo)
	return x
end
local function montura(R)
	local nv, hay = R.P.nivel, V.Monta()
	if hay == 60 or hay == 40 and nv < 40 then return end
	local _, clase = UnitClass("player")
	local pedir = hay == 0 and 40 or 60
	local x = { clave = "montura", lejos = nv < 20, nv = pedir, pide = { { nv >= pedir, "Nivel " .. pedir, nv >= pedir and "Tu nivel: " .. nv or "Te faltan " .. pedir - nv } } }
	local c = hay == 0 and DE_CLASE[clase] and DE_CLASE[clase][G.esHorda and "H" or "A"]
	if c then
		x.icono, x.corto, x.costo, x.meta = I .. (clase == "PALADIN" and "Ability_Mount_RidingHorse" or "Ability_Mount_NightmareHorse"), "tu montura", 0, "tu montura"
		x.quien = "Misión de " .. (clase == "PALADIN" and "paladín" or "brujo") .. ". También te enseña a montar"
		x.lugar = G.Marcas.Que({ quien = c[1], zona = c[2], x = c[3], y = c[4] }, "montar:" .. hay, "aprender", "Tu montura")
		x.donde = { "Misión \"" .. c[5] .. "\"", c[6] or "Pedísela a tu instructor de paladín, en Ventormenta o Forjaz." }
		x.sube = "También te enseña a montar"
		x.sitio = { x.donde[1], c[1] .. ", en " .. sitio(c[2]), x.donde[2] }
		x.nota = "Según guías de jugadores, no cuesta oro y también enseña a montar: no reserves para eso."
	else
		local i = instructor()
		local menos = i and honorable(i[5])
		x.icono, x.corto = I .. "Ability_Mount_RidingHorse", pedir == 40 and "aprender a montar" or "montura veloz"
		x.costo = PRECIO[pedir] * 100 * (menos and 0.9 or 1)
		x.quien = pedir == 40 and "Incluye la primera montura" or "Vas al doble de velocidad"
		x.meta = pedir == 40 and "la montura" or "la montura veloz"
		x.donde = i and { "Hablá con " .. i[1], "Es el instructor de equitación de tu raza." } or { "Instructor de equitación de tu raza", "No tengo su lugar: preguntale a un guardia de tu capital." }
		x.sube = x.quien
		x.sitio = i and { i[1], i[2] } or x.donde
		if i then x.lugar = G.Marcas.Que({ quien = i[1], zona = i[2], x = i[3], y = i[4] }, "montar:" .. hay, "aprender", pedir == 40 and "Montar" or "Montura veloz", x.costo) end
		x.nota = "El precio sale de guías de jugadores. " .. (not (i and i[5]) and "" or menos and "Ya incluye el 10% menos por ser Honorable. " or "Con reputación Honorable, 10% menos. ")
			.. (pedir == 60 and "Una guía dice que la montura se paga aparte, unos 200 de oro." or "")
		if pedir == 60 and (clase == "PALADIN" or clase == "WARLOCK") then x.nota = x.nota .. " Tu clase también tiene una misión propia, que pide materiales." end
	end
	if x.lugar then
		local z = G.Base.viajes.zonas[x.lugar.zona]
		local via = z and R.viaje(z) or { total = -1, barco = 0 }
		x.aca = R.P.zona == x.lugar.zona
		x.viaje, x.barco = x.aca and 0 or via.total, via.barco > 0
	end
	if x.lugar then x.lugar.icono = x.icono end
	return x
end
local function deClase(R)
	local p = G.Extras.Entrenador().proximo
	if not p then return end
	local n = p.L and #p.L
	return { clave = "clase", sube = n and (n == 1 and "Una habilidad nueva" or n .. " habilidades nuevas") or "El precio lo dice tu instructor", sin = not n, sitio = { "Tu instructor de clase", n and "El precio es el que te mostró la última vez." or "Hablá una vez con él: ahí anoto cada habilidad y su precio." }, icono = I .. "INV_Misc_Book_11", corto = "habilidades de tu clase", nv = p.nv, costo = p.costo and p.costo / 100, meta = "las habilidades del nivel " .. p.nv,
		pide = { { false, "Nivel " .. p.nv, "Te faltan " .. p.nv - R.P.nivel } },
		donde = { "Hablá con tu instructor de clase", n and "El precio es el que te mostró la última vez." or "Hablá una vez con él para registrar cada habilidad y su precio." }, ver = G.Extras.VerEntrenador }
end
-- ---- el que recién empieza: los dos oficios, el primer talento y la primera mazmorra. "dice": cómo vas, cuando no es cuestión de oro ni de puntos
local function quedan(n) return (n == 1 and "Te falta " or "Te faltan ") .. n end
local function losOficios(R)
	local nv = R.P.nivel
	if not G.Primeros.Falta(R) then return end
	return { clave = "oficios", icono = I .. "Trade_Mining", corto = "tus dos oficios", nv = 5, costo = 0.2, sube = "Elegí cuáles, con su instructor en el mapa", pide = { { nv >= 5, "Nivel 5", nv >= 5 and "Tu nivel: " .. nv or quedan(5 - nv) } },
		dice = nv >= 5 and "Ya podés aprenderlos" or "Los de recolectar, desde ahora", bien = true, boton = "Ver los oficios", sitio = { "Dos oficios principales", "Te los enseña un instructor de cada uno." },
		donde = { "Dos oficios principales", "Minería, Herboristería y Desuello se aprenden desde el nivel 1. Los demás, desde el 5." },
		ver = function()
			L.PaginaDe("Profesiones").elige = true
			L.Ir("Profesiones")
		end }
end
local function elTalento(R)
	local nv = R.P.nivel
	if nv >= 10 then return end
	return { clave = "talento", lejos = true, icono = I .. "Ability_Marksmanship", corto = "tu primer talento", nv = 10, sube = "Un punto por nivel desde acá", dice = "Un punto por nivel desde acá", pide = { { false, "Nivel 10", quedan(10 - nv) } },
		sitio = { "En la ventana de talentos", "Se abre con la tecla N." }, donde = { "En la ventana de talentos", "Cada punto mejora una habilidad. Mi personaje ya los tiene en cuenta." } }
end
local function laMazmorra(R)
	local nv, m = R.P.nivel, nil
	for _, o in ipairs(G.Maz) do
		if not G.Mazmorras.Lejana(o) and not o.z:find("(banda)", 1, true) and (not m or o.niv[1] < m.niv[1]) then m = o end
	end
	if not m or nv >= m.niv[1] then return end
	return { clave = "mazmorra", lejos = true, icono = I .. "INV_Misc_Bone_Skull_02", corto = m.nombre, nv = m.niv[1], sube = "Tu primera mazmorra, en " .. m.en, dice = "Tu primera mazmorra, en " .. m.en, pide = { { false, "Nivel " .. m.niv[1], quedan(m.niv[1] - nv) } },
		mazmorra = m.nombre, sitio = { m.nombre, "En " .. m.en }, donde = { m.nombre, "Para niveles " .. m.niv[1] .. " a " .. m.niv[2] .. ", en grupo de cinco." } }
end
function V.Lista(R)
	local T, nv = {}, R.P.nivel
	local function mas(x) if x then T[#T + 1] = x end end
	mas(losOficios(R))
	for _, d in ipairs(R.prof) do mas(delOficio(R, d)) end
	mas(montura(R))
	mas(deClase(R))
	-- el camino entra entero en la hoja: con muchos oficios a la vez, primero ellos
	if #T <= 5 then mas(elTalento(R)) end
	if #T <= 5 then mas(laMazmorra(R)) end
	for k, x in ipairs(T) do
		x.listo, x.falta, x.k = true, 0, k
		for _, q in ipairs(x.pide) do if not q[1] then x.listo = false end end
		x.oro = 0
		-- lo que falta, en una frase: "3 niveles y 20 puntos"
		local F = {}
		if nv < x.nv then F[1] = faltan(x.nv - nv, "nivel", "niveles") end
		for _, q in ipairs(x.pide) do
			local p = not q[1] and q[2]:find("puntos") and tonumber(q[3]:match("%d+"))
			if p then
				F[#F + 1] = faltan(p, "punto", "puntos")
				x.falta = p
			end
		end
		x.queFalta = table.concat(F, " y ")
		x.solo1 = #F == 1 and x.queFalta:find("^1 ") ~= nil
		x.total = x.costo and x.costo + math.max(0, x.costo > 0 and x.viaje or 0)
		x.oro = x.total and math.max(0, x.total - R.P.dinero) or 0
	end
	table.sort(T, function(a, b)
		if a.listo ~= b.listo then return a.listo end
		local x, y = math.max(nv, a.nv), math.max(nv, b.nv)
		if x ~= y then return x < y end
		if a.falta ~= b.falta and x == nv then return a.falta < b.falta end
		return a.k < b.k
	end)
	return T
end
-- La meta: la que elegiste; si no, lo primero que todavía no podés pagar, o lo primero que cuesta oro.
function V.Meta(R, T)
	for _, x in ipairs(T) do if x.clave == G.PJ.meta then return x end end
	for _, x in ipairs(T) do if x.clave == "oficios" then return x end end -- sin oficios, nada rinde más que aprenderlos
	for _, x in ipairs(T) do if x.total and x.total > R.P.dinero and not x.lejos then return x end end
	for _, x in ipairs(T) do if (x.total or 0) > 0 and not x.lejos then return x end end
	return T[1]
end
-- A cuántos días está ese oro, según el diario. Con menos de dos semanas sería inventar: no lo dice.
function V.Dias(falta)
	local d = G.PJ.diario
	if not d or time() - (d.desde or time()) < 14 * 86400 then return nil, "corto" end
	local hoy = date("%Y-%m-%d")
	local R = G.Diario.Resumen(G.Diario.sumarDias(hoy, -13), hoy)
	local porDia = (R.entro - R.salio) / 100 / 14
	if porDia <= 0 then return nil, "gasta" end
	return math.max(1, math.ceil(falta / porDia))
end
-- el renglón de Inicio: lo más cercano
function V.Aviso(R)
	local T = V.Lista(R)
	for _, x in ipairs(T) do if x.clave ~= "clase" and not x.lejos then return x, #T end end -- las habilidades de clase ya tienen su propio renglón
end

-- ---- la página
local EJE, SANGRIA = 28, 72 -- dónde va la línea del camino, y dónde empieza lo que cuelga de cada parada
local ANCHO = H - SANGRIA
local ARRIBA, ABAJO = 56, 512
-- cuánto mide cada cosa: de la forma más cómoda a la más apretada, para que el camino entre siempre entero en la hoja
local MEDIDAS = { { fila = 66, juntas = 120, montura = 138, med = 96 }, { fila = 60, juntas = 112, montura = 112, med = 80 }, { fila = 56, juntas = 108, montura = 88, med = 62 } }
local CUANTAS = { "un oficio", "dos oficios", "tres oficios", "cuatro oficios", "cinco oficios" }
local CORTO = { ["Primeros auxilios"] = "P. auxilios" }
-- la montura, con el continente de tu facción: se sabe recién con el personaje adentro del juego
local ESTE, OESTE = Z.carga("EasternKingdom", 0.35), Z.carga("Kalimdor", 0.6)
local function fondoMontura() return G.esHorda and OESTE or ESTE end
local FONDO = { oficios = Z.carga("OldIronforge", 0.5), clase = Z.carga("Dalaran", 0.45), prof = Z.carga("OldIronforge", 0.5) }

local function grande(s) return (s:gsub("^%l", string.upper)) end
local function teFalta(x, que) return "Te falta" .. (x.solo1 and " " or "n ") .. que end
-- cómo vas con eso, en pocas palabras. El nivel ya lo dice la parada
local function comoVa(x)
	if x.dice then return x.dice, x.bien end
	if x.listo then return x.oro > 0 and "Te faltan " .. G.Plata(x.oro) or x.junta and "Ya podés hacer la misión" or x.clave == "montura" and "Ya podés ir a buscarla" or "Ya podés aprenderlo", x.oro <= 0 end
	if x.falta > 0 then return "Te falta" .. (x.falta == 1 and " " or "n ") .. faltan(x.falta, "punto", "puntos") end
	if x.costo == 0 then return x.junta and "Se aprende con una misión" or "Gratis", true end
	return x.costo and (x.clave == "clase" and not x.sin and x.sube .. ", " or "Cuesta ") .. G.Plata(x.costo) or "El precio lo dice tu instructor"
end
-- cuánto se llena su aro: los puntos del oficio, o el oro que ya juntaste
local function parte(x, tengo)
	if x.puntos then return x.puntos[2] > 0 and x.puntos[1] / x.puntos[2] or 1 end
	if (x.total or 0) > 0 then return tengo / x.total end
end
-- El camino: una parada por nivel. Los oficios que piden el mismo nivel van juntos; la montura, última en su parada.
function V.Camino(T, nv)
	local B, de = {}, {}
	for _, x in ipairs(T) do
		local n = math.max(nv, x.nv)
		if not de[n] then
			de[n] = { n = n, prof = {}, otras = {} }
			B[#B + 1] = de[n]
		end
		if x.prof then table.insert(de[n].prof, x) elseif x.clave == "montura" then de[n].montura = x else table.insert(de[n].otras, x) end
	end
	local C = {}
	if B[1] and B[1].n > nv then C[1] = { que = "aca", n = nv } end
	for _, b in ipairs(B) do
		local primero = #C + 1
		if #b.prof > 1 then C[#C + 1] = { que = "juntas", L = b.prof } elseif b.prof[1] then C[#C + 1] = { que = "fila", x = b.prof[1] } end
		for _, x in ipairs(b.otras) do C[#C + 1] = { que = "fila", x = x } end
		if b.montura then C[#C + 1] = { que = "montura", x = b.montura } end
		C[primero].n = b.n
	end
	return C
end

local function hacer(p)
	local titulo = Z.titulo(p, M, "Próximo")
	p.que = Z.pregunta(p, M + math.ceil(titulo:GetUnboundedStringWidth()) + 8, 17)
	local function elegir(self)
		G.PJ.meta = self.clave
		L.Refrescar()
	end
	p.camino = Z.camino(p, M + EJE)
	p.paradas = {}
	for k = 1, 9 do p.paradas[k] = Z.parada(p, M + EJE, 80, 46) end
	p.aca = en(p, M + SANGRIA, 60, 14, Z.SUAVE, "LEFT", ANCHO)
	p.aca:SetText("Estás acá")
	-- lo que va solo en su parada
	p.f = {}
	for k = 1, 6 do
		local f = renglon(p, 1, M + SANGRIA, ARRIBA, ANCHO, 66)
		f.fondo:Hide()
		f.linea:Hide()
		f.med = Z.medallon(f, 7, 7, 52, "Frame")
		f.t = en(f, 70, 12, 17, Z.TINTA, "LEFT", ANCHO - 80)
		f.d = en(f, 70, 35, 13, Z.SUAVE, "LEFT", ANCHO - 80)
		f:SetScript("OnClick", elegir)
		p.f[k] = f
	end
	-- los oficios que piden el mismo nivel, juntos. Como mucho hay cinco oficios: dos grupos
	p.juntas = {}
	for k = 1, 2 do p.juntas[k] = en(p, M + SANGRIA, 60, 16, Z.TINTA, "LEFT", ANCHO) end
	p.meds = {}
	for k = 1, 5 do
		local f = Z.medallon(p, M + SANGRIA, 80, 66)
		f.sol = Z.dibujoSuelto(f, "luz", "BACKGROUND")
		f.sol:SetPoint("CENTER")
		f.sol:SetSize(100, 100)
		f.sol:SetBlendMode("ADD")
		f.sol:SetAlpha(0.7)
		f.nom = en(f, -12, 70, 13, Z.TINTA, "CENTER", 90)
		f:SetScript("OnClick", function(self)
			Z.sonar("elegir")
			elegir(self)
		end)
		f:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT(self.nombre)
			Z.notas(self.notas)
			GameTooltip:Show()
		end)
		f:SetScript("OnLeave", function() GameTooltip:Hide() end)
		p.meds[k] = f
	end
	-- la montura: es la meta que da ganas
	local f = renglon(p, 1, M + SANGRIA, ARRIBA, ANCHO, 138)
	f.fondo:Hide()
	f.linea:Hide()
	local a = Z.lamina(f, 4, 4, ANCHO - 8, 130, 0.8)
	a:EnableMouse(false)
	f:HookScript("OnEnter", function() a:GetScript("OnEnter")(a) end)
	f:HookScript("OnLeave", function() a:GetScript("OnLeave")(a) end)
	f.lamina, f.med = a, {}
	for k, q in ipairs(MEDIDAS) do f.med[k] = Z.medallon(a.g, 14, (q.montura - 8 - q.med) / 2, q.med, "Frame") end
	f.t = en(a.g, 130, 24, 25, "FFD100", "LEFT", ANCHO - 150)
	f.v = en(a.g, 130, 60, 18, "7CFF6A", "LEFT", ANCHO - 150)
	f.d = en(a.g, 130, 86, 14, "FFFFFF", "LEFT", ANCHO - 150)
	f:SetScript("OnClick", elegir)
	p.montura = f
	p.nada = en(p, M, 120, 14, Z.SUAVE, "CENTER", H, 4)
	p.pie = en(p, M, 484, 12, Z.SUAVE, "LEFT", H, 2)

	-- la meta. Cada parte en su propio marco, para esconderse junta
	local m = CreateFrame("Frame", nil, p)
	m:SetSize(H, 40)
	m:SetPoint("TOPLEFT", D, 0)
	local tm = Z.titulo(m, 0, "Tu meta")
	p.tMeta = m
	m.que = Z.pregunta(m, 0, 17)
	m.que.x = math.ceil(tm:GetUnboundedStringWidth()) + 8
	local c = Z.lamina(p, D, 60, H, 134, 0.8)
	c.med = Z.medallon(c.g, 18, 15, 104, "Frame")
	c.t = en(c.g, 142, 30, 23, "FFFFFF", "LEFT", H - 158)
	c.a = en(c.g, 142, 62, 17, "FFD35A", "LEFT", H - 158)
	c.d = en(c.g, 142, 88, 14, "FFFFFF", "LEFT", H - 158)
	p.c = c
	p.q = {}
	for k = 1, 3 do
		local f = renglon(p, k, D, 206 + (k - 1) * 37, H, 36)
		f.s = Z.tilde(f, 7, 5, 26)
		f.a = en(f, 44, 9, 15, Z.TINTA, "LEFT", 240)
		f.b = en(f, H - 160, 9, 15, Z.TINTA, "RIGHT", 150)
		p.q[k] = f
	end
	local w = Z.marco(p, D, 330, H, 64, "FFEFB4", 0.55, "8A5A10")
	w.i = Z.icono(w, 40, 11, 12)
	w.t = en(w, 63, 11, 17, Z.TINTA, "LEFT", H - 63 - 102)
	w.d = en(w, 63, 35, 13, Z.SUAVE, "LEFT", H - 63 - 102)
	w.d1 = en(w, 14, 62, 13, Z.TINTA, "LEFT", H - 28, 3)
	w:EnableMouse(true)
	w:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		G.CT(self.nombre)
		Z.notas(self.notas)
		GameTooltip:Show()
	end)
	w:SetScript("OnLeave", function() GameTooltip:Hide() end)
	p.w = w
	p.mapa = Z.botonIr(w, H - 88, 22)
	p.mas = Z.boton(p, D + (H - 176) / 2, 410, 176, 28, "", nil, function()
		local x = p.meta
		if x.prof then L.VerProfesion(x.prof, x.listo and 1 or 3) elseif x.ver then x.ver() end
	end, 14)
	-- al llegar, el camino se dibuja de arriba para abajo y los aros se llenan
	function p.AlLlegar(espera)
		if not p.linea then return end
		G.Animar.Ir(p.camino, 0.6, function(q) p.camino.Poner(p.linea[1], p.linea[1] + (p.linea[2] - p.linea[1]) * q, p.linea[3]) end, G.Animar.suave, espera)
		local n = 0
		for _, F in ipairs({ p.f, p.meds, { p.montura } }) do
			for _, f in ipairs(F) do
				if f:IsShown() then
					(f.Llenar and f or f.med.Llenar and f.med or f.med[p.talla]):Llenar(espera + n * 0.1)
					n = n + 1
				end
			end
		end
		c.med:Llenar(espera + 0.1)
	end
end
local function ir(b, x) b:Llevar(x and x.lugar, x and x.mazmorra and function() L.VerMazmorra(x.mazmorra) end or nil, x and x.icono) end
local function baja(o, x, y)
	o:ClearAllPoints()
	o:SetPoint("TOPLEFT", x, -y)
end
-- la hoja izquierda
local function ponerCamino(p, T, m, R)
	local C, tengo = V.Camino(T, R.P.nivel), R.P.dinero
	-- la medida más cómoda con la que entra todo
	local talla, alto, saltos
	for k, q in ipairs(MEDIDAS) do
		talla, alto, saltos = k, 0, 0
		for j, b in ipairs(C) do
			alto = alto + (b.que == "aca" and 46 or q[b.que])
			if j > 1 and b.n then saltos = saltos + 1 end
		end
		if alto + saltos * 5 + (#C - 1 - saltos) * 2 <= ABAJO - ARRIBA then break end
	end
	local q = MEDIDAS[talla]
	local aire = saltos > 0 and math.min(20, (ABAJO - ARRIBA - alto - (#C - 1 - saltos) * 2) / saltos) or 0
	p.talla = talla
	local function notas(x)
		local N = { x.queFalta ~= "" and teFalta(x, x.queFalta) .. "." or "Ya cumplís lo que pide." }
		if x.costo then N[2] = x.costo > 0 and "Cuesta " .. G.Plata(x.costo) .. "." or x.junta and "No cuesta oro, pero es una misión que pide objetos." or "No cuesta oro." end
		if x.dice then N = { x.dice .. "." } end
		N[#N + 1] = x == m and "Es tu meta." or "Clic: ponerlo como meta."
		return N
	end
	local y, nf, nm, nj, np, y0, y1 = ARRIBA, 0, 0, 0, 0, nil, nil
	local PARADAS = {} -- altura y tamaño de cada una: la línea se corta ahí
	p.montura:Hide()
	p.aca:Hide()
	for j, b in ipairs(C) do
		if j > 1 then y = y + (b.n and aire or 2) end
		local h, medio = b.que == "aca" and 46 or q[b.que], nil
		medio = y + h / 2
		local x = b.x
		if b.que == "aca" then
			p.aca:Show()
			baja(p.aca, M + SANGRIA, y + 14)
		elseif b.que == "fila" then
			nf = nf + 1
			local f = p.f[nf]
			f.clave, f.nombre, f.notas = x.clave, grande(x.corto), notas(x)
			baja(f, M + SANGRIA, y)
			f:SetHeight(h)
			f:Alto(h, ANCHO)
			f:marcar(x == m)
			baja(f.med, 7, (h - 52) / 2)
			f.med:Poner(x.icono, parte(x, tengo), nil, x.clave)
			f.t:SetText(grande(x.corto))
			baja(f.t, 70, h / 2 - 22)
			local s, bien = comoVa(x)
			f.d:SetText(s)
			f.d:SetTextColor(Z.hex(bien and Z.VERDE or Z.SUAVE))
			baja(f.d, 70, h / 2 + 2)
		elseif b.que == "juntas" then
			nj = nj + 1
			local mismo = true
			for _, z in ipairs(b.L) do mismo = mismo and z.rango == b.L[1].rango end
			p.juntas[nj]:SetText((mismo and b.L[1].rango .. ", " or "Subir de rango, ") .. CUANTAS[#b.L])
			baja(p.juntas[nj], M + SANGRIA, y)
			medio = y + 24 + 33
			local paso = ANCHO / #b.L
			for k, z in ipairs(b.L) do
				nm = nm + 1
				local f = p.meds[nm]
				f.clave, f.nombre, f.notas = z.clave, grande(z.corto), notas(z)
				baja(f, M + SANGRIA + paso * (k - 0.5) - 33, y + 24)
				f:Poner(z.icono, parte(z, tengo), z.puntos[1], z.clave)
				f.sol:SetShown(z == m)
				f.nom:SetText(CORTO[z.prof] or z.prof)
				f.nom:SetTextColor(Z.hex(z.listo and Z.VERDE or z == m and Z.VINO or Z.TINTA))
			end
		else
			local f = p.montura
			f.clave, f.nombre, f.notas = x.clave, grande(x.corto), notas(x)
			baja(f, M + SANGRIA, y)
			f:SetHeight(h)
			f:Alto(h, ANCHO)
			f:marcar(x == m)
			f.lamina:Medir(ANCHO - 8, h - 8)
			f.lamina:Arte(fondoMontura())
			for k, o in ipairs(f.med) do o:SetShown(k == talla) end
			f.med[talla]:Poner(x.icono, parte(x, tengo), nil, x.clave)
			local tx, ty = q.med + 30, (h - 8) / 2
			f.t:SetText(grande(x.corto))
			f.v:SetText(x.costo == 0 and "Gratis" or x.listo and x.oro <= 0 and "Ya te alcanza" or G.Plata(x.costo))
			f.v:SetTextColor(Z.hex((x.costo == 0 or x.oro <= 0) and "7CFF6A" or "FFFFFF"))
			f.d:SetText(x.costo == 0 and x.quien:match("^[^.]+") or x.sube)
			local corre = talla == 3 and 32 or 40
			baja(f.t, tx, ty - corre)
			baja(f.v, tx, ty - corre + 32)
			baja(f.d, tx, ty - corre + 57)
			f:Show()
		end
		if b.n then
			np = np + 1
			local s = p.paradas[np]
			s:ClearAllPoints()
			s:SetPoint("CENTER", p, "TOPLEFT", M + EJE, -medio)
			s:Poner(b.n, b.n == R.P.nivel and "hoy" or "papel")
			y0, y1 = y0 or medio, medio
			PARADAS[np] = { medio, 46 }
		end
		y = y + h
	end
	for k, s in ipairs(p.paradas) do s:SetShown(k <= np) end
	for k, f in ipairs(p.f) do f:SetShown(k <= nf) end
	for k, f in ipairs(p.meds) do f:SetShown(k <= nm) end
	for k, t in ipairs(p.juntas) do t:SetShown(k <= nj) end
	p.linea = np > 1 and { y0, y1, PARADAS } or nil
	G.Animar.Cortar(p.camino)
	if p.linea then p.camino.Poner(p.linea[1], p.linea[2], p.linea[3]) else p.camino.Poner(0, 0) end
	return y
end
local function refrescar(p)
	local R = G.R
	if not R then return end
	local T = V.Lista(R)
	local m = V.Meta(R, T)
	p.meta = m
	local fin = ponerCamino(p, T, m, R)
	-- solo al nivel máximo es un logro: al que recién empieza todavía no le llegó nada
	p.nada:SetText(#T > 0 and "" or R.P.nivel >= 60 and "Llegaste a todo lo que este libro sabe anticipar. ¡Felicitaciones!" or "Todavía no hay nada cerca: seguí subiendo de nivel.")
	-- lo de la clase se sabe recién cuando el instructor lo muestra: si hay lugar, se dice; si no, espera en el signo de pregunta
	local clase = false
	for _, x in ipairs(T) do clase = clase or x.clave == "clase" end
	local aviso = not clase and not G.PJ.entrenador and R.P.nivel < 60 and "Las habilidades de tu clase van a salir acá cuando hables una vez con tu instructor: ahí anoto cada una y su precio." or nil
	local entra = aviso and fin < 474
	p.pie:SetText(entra and aviso or "")
	p.que:Mostrar(select(4, p.que:GetPoint(1)), not entra and aviso or nil)
	local hay = m ~= nil
	for _, o in ipairs({ p.tMeta, p.c, p.w }) do o:SetShown(hay) end
	if not hay then
		for _, q in ipairs(p.q) do q:Hide() end
		p.mas:Hide()
		return ir(p.mapa)
	end
	-- la lámina: qué es, cuánto te falta y qué te da
	local c, tengo = p.c, R.P.dinero
	local falta = m.total and math.max(0, m.total - tengo)
	local n, por
	if (falta or 0) > 0 then n, por = V.Dias(falta) end
	c:Arte(FONDO[m.prof and "prof" or m.clave] or fondoMontura())
	c.med:Poner(m.icono, parte(m, tengo), m.puntos and m.puntos[1] or nil, m.clave)
	c.t:SetText(grande(m.corto))
	if m.listo then
		local s, bien = comoVa(m)
		c.a:SetText(s)
		c.a:SetTextColor(Z.hex(bien and "7CFF6A" or "FFD35A"))
	else
		c.a:SetTextColor(Z.hex("FFD35A"))
		Z.mejor(c.a, teFalta(m, m.queFalta), (comoVa(m)))
	end
	c.d:SetText(n and "A tu ritmo, juntás el oro en " .. (n == 1 and "un día" or n .. " días") or m.sube or "")
	-- lo que pide: el nivel, el oro y los puntos
	local F = {}
	for _, q in ipairs(m.pide) do F[#F + 1] = { q[1], q[2], q[2]:find("^Nivel") and R.P.nivel or m.puntos and m.puntos[1] or "" } end
	if m.total and not (m.costo == 0 and m.junta) then
		local vuelo = (m.viaje or 0) > 0
		local o = m.total > 0 and { falta <= 0, "Cuesta " .. G.Plata(m.total) .. (vuelo and ", con el vuelo" or ""), falta <= 0 and "Te alcanza" or "Te faltan " .. G.Plata(falta) } or { true, "Gratis", vuelo and "El vuelo, " .. G.Plata(m.viaje) or "" }
		o[4] = { "Tenés " .. G.Plata(tengo) .. "." }
		if vuelo and m.costo > 0 then table.insert(o[4], 1, "Cuesta " .. G.Plata(m.costo) .. " y el vuelo, unos " .. G.Plata(m.viaje) .. ".") end
		if por == "corto" then table.insert(o[4], "Cuando tu diario de oro tenga dos semanas, acá te digo en cuántos días lo juntás.") elseif por == "gasta" then table.insert(o[4], "En las últimas dos semanas gastaste tanto como lo que entró: a este ritmo, no lo juntás.") end
		table.insert(F, F[1] and F[1][2]:find("^Nivel") and 2 or 1, o)
	end
	for k, f in ipairs(p.q) do
		local q = F[k]
		f:SetShown(q ~= nil)
		if q then
			f.s:Poner(q[1])
			f.a:SetText(q[2])
			f.b:SetText(q[3])
			f.b:SetTextColor(Z.hex(q[1] and Z.VERDE or "8F1A0A"))
			f.nombre, f.notas = q[2], q[4] or { q[1] and "Ya lo cumplís." or "Todavía no." }
		end
	end
	-- con quién y dónde
	local y = 206 + #F * 37 + 12
	local w, l, s = p.w, m.lugar, m.sitio
	baja(w, D, y)
	w.i:SetTexture(m.clave == "montura" and m.icono or I .. (m.junta and "INV_Misc_Note_01" or "INV_Misc_Book_11"))
	for _, t in ipairs({ w.t, w.d }) do
		t.ancho = H - 63 - ((l or m.mazmorra) and 102 or 14) -- sin botón al lado, usa todo el ancho
		t:SetWidth(t.ancho)
	end
	w.t:SetText(s[1])
	w.d:SetText(s[2] or "")
	w.d1:SetText(s[3] or "")
	local alto = 64 + (s[3] and math.ceil(w.d1:GetStringHeight()) + 8 or 0)
	w:SetHeight(alto)
	local cerca = m.aca and "Ya estás en la zona." or m.viaje == 0 and "Se llega sin pagar vuelo" .. (m.barco and ", en barco." or ".") or (m.viaje or 0) > 0 and (m.barco and "El vuelo, con un tramo en barco, desde " or "El vuelo desde ") .. R.zona .. " sale unos " .. G.Plata(m.viaje) .. (R.aj.vuelta and ", ida y vuelta." or ".") or (m.viaje or 0) < 0 and (G.esHorda and "No tengo el precio de los vuelos de la Horda: el maestro de vuelo te lo dice." or "No sé cuánto sale el vuelo desde acá.") or ""
	w.nombre, w.notas = m.donde[1], { m.donde[2] }
	if l then w.notas[#w.notas + 1] = "Está en " .. sitio(l.zona) .. string.format(" (%.1f, %.1f). ", l.x, l.y) .. cerca end
	ir(p.mapa, m)
	p.mas:SetShown(m.prof ~= nil or m.ver ~= nil)
	p.mas:Poner(m.prof and (m.listo and "Ver el rango" or "Ver la ruta") or m.boton or "Ver las habilidades")
	baja(p.mas, D + (H - 176) / 2, y + alto + 16)
	p.tMeta.que:Mostrar(p.tMeta.que.x, m.nota)
end
L.Pagina("Lo que viene", hacer, refrescar)
