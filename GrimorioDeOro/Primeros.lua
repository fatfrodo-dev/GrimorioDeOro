-- Primeros pasos: con qué dos oficios arrancar y quién te los enseña más cerca. Se ve en Profesiones mientras no tenés ninguno de los principales.
local _, G = ...
local Z = G.Libro.piezas
local S = {}
G.Primeros = S
local en, M, D, H = Z.en, Z.MARGEN, Z.DERECHA, Z.HOJA
local K = G.Marcas
local I = "Interface\\Icons\\"

-- Quién enseña desde cero: mapa, nombre, x, y, facción, pueblo. ForeverDB del 2/1/2027 (nombres del cliente en español); los 55 que también están en la guía
-- de Warcraft Tavern, comparados con ella: coinciden. Ocho que ForeverDB no ubica salen solo de esa guía.
local INSTRUCTORES = {
	["Desuello"] = "1411,Kagil,40.8,67.9,H,1|1412,Nawka Cantosalvaje,44.5,76.7,H,1|1412,Yonn Llagaprofunda,45,61.5,H,2|1420,Margaret Weaver,32.6,65.8,H,1|1420,Rand Rhobart,65.6,60,H,0|1426,Brighid Desgarratormentas,29.2,67.7,A,1|1429,Helene Desollapelambres,46.3,62.2,A,2|1429,Riley Desollapelambres,47,39.9,A,1|1438,Terunne Moldaoso,59.4,38.6,A,1|1453,Maris Granger,72.2,62.3,A,0|1456,Mooranta,44.5,43.1,H,0|1458,Killian Hagey,70.3,59.4,H,0|2521,Ishlee Brisasusurro,59.6,76.1,AH,1|2521,Mendalass Coseandrajo,43.3,43.4,AH,2",
	["Encantamiento"] = "1411,Pa'zula,56.7,73.7,H,3|1420,Vance Bajopenumbra,61.7,51.6,H,2|1429,Kitta Vientofuego,65,70.6,A,0|1438,Alanna Cuervojo,36.8,34.2,A,0|1453,Betty Quin,53.1,73.8,A,0|1453,Lucan Cordell,53,74.1,A,0|1454,Godan,53.8,38.3,H,0|1454,Jhag,53.5,38.4,H,0|1455,Thonys Piedrapilar,60.3,44.9,A,0|1456,Mot Caminalba,45,38.9,H,0|1456,Teg Caminalba,45,38.2,H,0|1457,Lalina Luna de Verano,59.1,12.8,A,0|1457,Taladan,58.2,13.4,A,0|1458,Lavinia Crowe,62.2,61.7,H,0|1458,Malcomb Wynn,62.2,60.4,H,0|2521,Eaysaa Ráfagabrillante,59.2,76.4,AH,1|2521,Nasalanna Vientocantor,43.2,43.2,AH,2",
	["Herboristería"] = "1411,Zor'la,42.7,67.4,H,1|1412,Garan Caminante del Sol,44.1,78,H,1|1420,Faruza,59.8,52.1,H,2|1420,Florence Belladona,32.5,65.1,H,1|1426,Emrys Barbasílex,29,66.6,A,1|1429,Herborista Pomarrosa,39.9,48.4,A,0|1429,Nancy Cantoflor,52.4,43.9,A,1|1438,Eleyna Brisaocaso,59.9,41.3,A,1|1453,Tannysa,54.4,84.2,A,0|1456,Komin Pezuña Invernal,49.9,39.9,H,0|1458,Martha Alliestar,54.1,49.7,H,0|2521,Halassa Brisafronda,43,43.5,AH,2|2521,Syriel Nochelluvia,57.9,75.5,AH,1",
	["Herrería"] = "1411,Dwukk,52,40.7,H,2|1420,Angus Manomartillo,21.2,45.7,H,0|1426,Tognus Fuegosílex,45.3,52,A,2|1429,Herrero Argus,41.7,65.6,A,2|1453,Dane Lindgren,64.1,37.2,A,0|1453,Therum Forjahonda,63.5,36.8,A,0|1454,Gruños,79.7,22.9,H,0|1454,Saru Furiacerada,82.2,23.3,H,0|1454,Ug'thok,80.7,23.4,H,0|1455,Bengus Forjahonda,52.6,41.1,A,0|1455,Rotgath Barbapétrea,52.1,42.2,A,0|1456,Thrag Pezuñapétrea,39.9,56.5,H,0|1458,Basil Frye,60.1,28.7,H,0|1458,James Van Brunt,61.2,30,H,0|2521,Aedi Tripleforjado,44.9,44.4,AH,2|2521,Daeann Vientoférreo,65.5,80.3,AH,1",
	["Ingeniería"] = "1411,Mukdrak,52.2,40.8,H,2|1426,Bronk Comengranaje,50.3,50.4,A,2|1453,Duendy Ruedadentada,62,30.8,A,0|1453,Lilliam Chispeje,62.1,30.5,A,0|1454,Nogg,75.9,25.3,H,0|1454,Roxxik,76.1,25,H,0|1454,Thund,75.9,24.3,H,0|1455,Jemma Cambioveloz,68.1,44.3,A,0|1458,Franklin Lloyd,76.3,73.8,H,0|1458,Graham Van Talen,75.8,73.3,H,0",
	["Minería"] = "1411,Krunn,51.9,40.9,H,2|1411,Norzsh,40.5,68.1,H,1|1412,Vartha Melenapétrea,44.3,78.4,H,1|1420,Walter Mason,32.2,65.8,H,1|1426,Sally Llaveloz,28.9,67.7,A,1|1429,Kelsey Abisal,47.2,32.2,A,1|1438,Fanorran Mansorroble,58.2,41.4,A,1|1453,Gelman Petramano,59.2,37.8,A,0|1456,Brek Pezuñapétrea,34.7,57.3,H,0|1458,Brom Killian,56,37.2,H,0|2521,Halavuul Riscoviento,65.4,80.5,AH,1|2521,Messana Ventoblasón,44.8,44.6,AH,2",
	["Peletería"] = "1412,Chaw Pellejofuerte,44.9,61.5,H,2|1420,Shelene Rhobart,65.4,60.1,H,0|1429,Adele Fielder,46.4,62.1,A,2|1438,Nadyia Tejecrín,41.8,49.4,A,0|1453,Randal Valor,72.1,62.7,A,0|1453,Simon Peletero,71.6,62.6,A,0|1454,Kamari,63.1,44.5,H,0|1454,Karolek,62.7,44.4,H,0|1455,Gretta Bueneje,39.6,33.8,A,0|1456,Mak,42.4,43.1,H,0|1456,Una,41.7,42.7,H,0|1457,Darianna,64.3,20.8,A,0|1457,Faldron,64.7,21.9,A,0|1457,Telonis,64,21.3,A,0|1458,Arthur Moore,70.6,57.7,H,0|1458,Dan Golthas,70.7,59,H,0|2521,Emerii Ráfaga Imponente,63.7,80.7,AH,1|2521,Indari Vetasol,44.7,44.5,AH,2",
	["Sastrería"] = "1420,Bowen Brisboise,52.5,55.6,H,0|1429,Eldrin,79.3,69,A,3|1453,Georgio Bolero,53.1,81.2,A,0|1453,Lawrence Schneider,53.5,81.7,A,0|1453,Sellandus,52.2,83.4,A,0|1454,Magar,63.5,49.9,H,0|1454,Snang,62.9,49.4,H,0|1455,Uthrar Threx,43.9,28.9,A,0|1456,Tepa,44.2,45,H,0|1456,Vhan,44.3,44.9,H,0|1457,Me'lynn,63.3,22.5,A,0|1457,Trianna,63.7,21.4,A,0|1458,Josef Gregorian,70.6,30.5,H,0|1458,Rhiannon Davis,70.4,30.2,H,0|1458,Víctor Tutor,70.5,30.2,H,0|2521,Othesia Vendaval del Atardecer,64.4,81.2,AH,1|2521,Taleen Pañobrillante,44.9,44.2,AH,2",
}
local PUEBLOS = {
	[1429] = { "Villanorte", "Villadorada", "Aserradero de la Vega del Este" }, [1426] = { "Valle de Crestanevada", "Kharanos" }, [1438] = { "Cañada Umbría", "Dolanaar" },
	[2521] = { "Valanaar", "Aldea Shen'dar" }, [1411] = { "Valle de los Retos", "Cerrotajo", "Poblado Sen'jin" }, [1412] = { "Mesa de la Nube Roja", "Poblado Pezuña de Sangre" }, [1420] = { "Camposanto", "Rémol" },
}
local RECOGE = { ["Minería"] = true, ["Herboristería"] = true, ["Desuello"] = true } -- se aprenden desde el nivel 1; los demás, desde el 5 (ForeverDB y Warcraft Tavern)
function S.Desde(oficio) return RECOGE[oficio] and 1 or 5 end

-- Qué conviene a cada clase: coinciden las guías de Forever de Mobalytics, Expcarry y Mein-MMO (2/1/2027).
local PLACAS = { "Minería", "Herrería", "Tus armas y tu armadura, con tus manos." }
local CUERO = { "Desuello", "Peletería", "Tu armadura, con tus manos." }
local TELA = { "Sastrería", "Encantamiento", "Tu ropa y tus bolsas, con tus manos." }
local DE_CLASE = { WARRIOR = PLACAS, PALADIN = PLACAS, HUNTER = CUERO, ROGUE = CUERO, SHAMAN = CUERO, DRUID = CUERO, MAGE = TELA, WARLOCK = TELA, PRIEST = TELA }
function S.Pares()
	local _, clase = UnitClass("player")
	local c = DE_CLASE[clase] or PLACAS
	return {
		{ "Minería", "Herboristería", "Recogés y vendés. No gastás oro.", "Lo que más oro deja", true, "Lo que juntás se vende a otros jugadores, y no hay que comprar nada para subir." },
		{ c[1], c[2], c[3], "Lo mejor para tu clase", true, "Es el par que más recomiendan las guías de Forever para tu clase." },
		{ "Minería", "Ingeniería", "Bombas y aparatos. Pide más oro.", "Para más adelante", false, "Sirve sobre todo contra otros jugadores. Subirla gasta mucho material." },
	}
end

-- el más cercano de los tuyos; si estás donde no hay ninguno, el de tu capital
function S.Instructor(oficio)
	local yo, mia, mejor, dist = K.MiLugar(), G.esHorda and "H" or "A", nil, nil
	for m, n, x, y, f, p in (INSTRUCTORES[oficio] or ""):gmatch("(%d+),([^,]+),([%d%.]+),([%d%.]+),(%a+),(%d)") do
		if f:find(mia, 1, true) then
			local l = { mapa = tonumber(m), quien = n, x = tonumber(x), y = tonumber(y) }
			local d = K.Hasta(l, yo)
			if d and (not dist or d < dist) then mejor, dist, l.pueblo = l, d, (PUEBLOS[l.mapa] or {})[tonumber(p)] end
		end
	end
	local r = not mejor and (G.Base.rangos[oficio] or {})[1]
	if r then mejor = G.Lugar(r[7] .. ", " .. r[8] .. " (" .. r[9] .. ")") end
	if not mejor then return end
	mejor.zona = mejor.zona or G.NombreMapa(mejor.mapa)
	mejor.icono = I .. G.IconoProf[oficio]
	return K.Que(mejor, "p:" .. oficio .. ":0", "aprender", oficio, 0.1)
end
function S.Donde(l) return (l.pueblo and l.pueblo .. ", " or "") .. (l.zona:gsub("^Ciudad de ", "")) end
-- ¿todavía no tiene ninguno de los dos principales?
local SECUNDARIA = { ["Cocina"] = true, ["Primeros auxilios"] = true, ["Pesca"] = true }
function S.Falta(R)
	for n in pairs(R and R.P.prof or {}) do if not SECUNDARIA[n] then return false end end
	return R ~= nil
end

-- ---- la hoja
function S.Hacer(p)
	local g = CreateFrame("Frame", nil, p)
	g:SetAllPoints(p)
	g:Hide()
	Z.titulo(g, M, "Elegí tus dos primeros oficios", 56, 16)
	g.c = {}
	for k = 1, 3 do
		local f = Z.renglon(g, 1, M, 96 + (k - 1) * 94, H, 84)
		f.linea:Hide()
		f.borde = Z.marco(f, 0, 0, H, 84, "FFF3D0", 0)
		f.borde:EnableMouse(false)
		Z.enMarco(f)
		f.a, f.b = Z.icono(f, 42, 15, 21), Z.icono(f, 42, 64, 21)
		f.t = en(f, 124, 12, 18, Z.TINTA, "LEFT", H - 136)
		f.d = en(f, 124, 37, 13, Z.SUAVE, "LEFT", H - 136)
		f.luz = Z.pieza(f, "disco", 11)
		f.luz:ClearAllPoints()
		f.luz:SetPoint("TOPLEFT", 125, -60)
		f.tag = en(f, 141, 59, 12, Z.VERDE, "LEFT", H - 153)
		f:SetScript("OnClick", function()
			if g.elegida == k then return end
			g.elegida = k
			Z.sonar("elegir")
			G.Libro.Refrescar()
		end)
		g.c[k] = f
	end
	g.todas = en(g, M, 384, 13, Z.SUAVE, "LEFT", H, 2)
	g.todas:SetText("Cocina, Primeros auxilios y Pesca: aprendé las tres.")
	g.vuelve = Z.boton(g, M, 420, 176, 28, "Volver a tus oficios", nil, function()
		p.elige = nil
		G.Libro.Refrescar()
	end, 14)
	Z.titulo(g, D, "Dónde se aprenden", 56, 16)
	g.q = {}
	for k = 1, 2 do
		local w = Z.marco(g, D, 96 + (k - 1) * 76, H, 66, "FFEFB4", 0.55, "8A5A10")
		w.i = Z.icono(w, 42, 12, 12)
		w.t = en(w, 66, 11, 17, Z.TINTA, "LEFT", H - 66 - 102)
		w.d = en(w, 66, 36, 13, Z.SUAVE, "LEFT", H - 66 - 102)
		w.mapa = Z.botonIr(w, H - 88, 23)
		w:EnableMouse(true)
		w:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			G.CT(self.nombre)
			Z.notas(self.notas)
			GameTooltip:Show()
		end)
		w:SetScript("OnLeave", function() GameTooltip:Hide() end)
		g.q[k] = w
	end
	g.nota = en(g, D, 252, 13, Z.SUAVE, "LEFT", H, 3)
	return g
end
local function par(d) return d[1] .. (d[2]:find("^I") and " e " or " y ") .. d[2] end
function S.Refrescar(g, p)
	local R = G.R
	local T = S.Pares()
	g.elegida = g.elegida or 1
	for k, f in ipairs(g.c) do
		local d = T[k]
		f.a:SetTexture(I .. G.IconoProf[d[1]])
		f.b:SetTexture(I .. G.IconoProf[d[2]])
		f.t:SetText(par(d))
		f.d:SetText(d[3])
		f.tag:SetText(d[4])
		local c = d[5] and Z.VERDE or "7A6038"
		f.tag:SetTextColor(Z.hex(c))
		f.luz:SetVertexColor(Z.hex(c))
		f.nombre, f.notas = par(d), { d[6], k ~= g.elegida and "Clic para ver dónde se aprenden." or nil }
		f:marcar(k == g.elegida)
		f.borde:Tenir("FFF3D0", 0, k == g.elegida and "C8912A" or nil)
	end
	local d, nv = T[g.elegida], R.P.nivel
	for k, w in ipairs(g.q) do
		local o = d[k]
		local l = S.Instructor(o)
		w.i:SetTexture(I .. G.IconoProf[o])
		w.t:SetText("Instructor de " .. o)
		w.d:SetText(l and S.Donde(l) or "No tengo su lugar")
		w.nombre = l and l.quien or "Instructor de " .. o
		w.notas = { l and "Es el más cercano que conozco: " .. S.Donde(l) .. string.format(" (%.1f, %.1f).", l.x, l.y) or "Preguntale a un guardia de tu capital.", nv < S.Desde(o) and "Te lo enseña desde el nivel " .. S.Desde(o) .. "." or nil }
		w.mapa:Llevar(l)
	end
	local a, b = S.Desde(d[1]), S.Desde(d[2])
	g.nota:SetText((a == b and "Desde el nivel " .. a .. "." or d[1] .. ", desde el nivel " .. a .. "; " .. d[2] .. ", desde el " .. b .. ".") .. " Cuesta unos " .. G.Plata(0.1) .. " cada uno.")
	g.vuelve:SetShown(#R.profs > 0)
end
