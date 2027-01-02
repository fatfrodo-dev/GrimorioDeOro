-- Página "Info": quién lo hizo, qué versión es, de dónde salen los datos y los avisos de uso.
local _, G = ...
local L = G.Libro
local Z = L.piezas
local en = Z.en
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
local I = "Interface\\Icons\\"

G.PROBADO = "1.60.1" -- la versión del juego con la que se probó este libro: cambiarla después de probarlo con otra
local FECHA = "2 de enero de 2027" -- la de esta versión: cambiarla con cada una
local NUEVO = {
	"Las seis ciudades por dentro del mapa, con el camino por las calles.",
	"Fabricá para vender con su boleta: qué tenés y qué te falta comprar.",
	"Todos los jefes de mazmorra, con su retrato y lo que sueltan.",
	"Los consejos de equipo, con números nuevos hechos para Forever.",
	"Cómo poner las ventas al día, paso a paso: tocá \"Ventas\", al pie.",
}
-- {ícono, título, texto, alto}. Lo que suelen avisar otros add-ons (sin relación con Blizzard, marcas, sin garantía) y las normas de uso de marcas de Blizzard.
local AVISOS = {
	{ "INV_Misc_Map_01", "La decisión final es tuya", "Lo que leés acá son sugerencias para jugar con más información. No es obligatorio seguirlas.", 68 },
	{ "INV_Gizmo_02", "Hecho con inteligencia artificial", "Lo diseñó y programó una inteligencia artificial, con las decisiones y las pruebas de Fat Frodø. Puede tener errores.", 68 },
	{ "INV_Misc_Coin_02", "Los precios cambian", "Salen de tu último escaneo de la subasta. Las ganancias son un cálculo, no una promesa.", 68 },
	{ "INV_Shield_06", "Lo usás bajo tu propio riesgo", "Antes de vender, comprar o fabricar algo valioso, revisalo dos veces. El autor no se hace responsable del oro ni de los objetos que pierdas. Se ofrece tal como está, sin garantías.", 84 },
	{ "INV_Box_02", "Tus datos quedan en tu PC", "No envío información a ningún lado. Tampoco vendo ni compro por mi cuenta: siempre pido tu confirmación.", 68 },
	{ "INV_Misc_Note_01", "Sin relación con Blizzard", "Es el proyecto gratuito de un jugador. Blizzard Entertainment no lo hizo, no lo avala ni lo patrocina. World of Warcraft® y Blizzard® son marcas registradas de Blizzard Entertainment, Inc. en EE. UU. y otros países. El arte y los sonidos del juego son suyos.", 100 },
}
-- Los lugares para hablar con el autor. Cuando existan: poner la dirección en "va" y el botón la muestra para copiar.
-- Donaciones no: las normas de Blizzard no dejan pedirlas dentro del juego (van en la página de descarga).
local CONTACTO = {
	{ "INV_Misc_GroupLooking", "Discord", "Próximamente", nil },
	{ "INV_Letter_15", "Correo", "Próximamente", nil },
}

local function hacer(p)
	Z.titulo(p, M, "Ayuda")
	L.Partes(p, "Info")
	local c = Z.marco(p, M, 50, H, 76, "FFF3D0", 0.5)
	Z.icono(c, 54, 13, 13):SetTexture(I .. "INV_Misc_Book_09")
	en(c, 84, 11, 20, Z.VINO, "LEFT", H - 98, nil, true):SetText("Grimorio del Aventurero")
	p.version = en(c, 84, 38, 13, Z.TINTA, "LEFT", H - 98)
	local autor = en(c, 84, 56, 12, Z.SUAVE, "LEFT", 130)
	autor:SetText("Creado por Fat Frodø")
	local b = c:CreateTexture(nil, "ARTWORK") -- la bandera argentina, pegada a la firma
	b:SetTexture("Interface\\AddOns\\GrimorioDeOro\\Arte\\Bandera.tga")
	b:SetSize(22, 14)
	b:SetPoint("TOPLEFT", 84 + math.ceil(autor:GetStringWidth()) + 7, -56)
	p.juego = en(p, M, 132, 12, Z.TINTA, "LEFT", H, 2)

	Z.titulo(p, M, "Datos y agradecimientos", 164, 16)
	local y = 189
	for _, f in ipairs({
		{ "Tus datos", "Tu personaje, tus bolsas, tu banco y tus ventas." },
		{ "Precios", "Auctionator, de plusmouse y borjamacare." },
		{ "Recetas, objetos y misiones", "ForeverDB, SkillUp Forever y LibForeverProfessions." },
		{ "Vetas, plantas y peces", "GatherLite, ForeverNodes y ForeverDB." },
		{ "Qué equipo es mejor", "WoWSims, Icy Veins y Warcraft Tavern." },
		{ "Jefes de mazmorra", "Efficient Games, AllTheThings y otros." },
		{ "Qué se vende más", "TradeSkillMaster, de Sapu94 (@VENTAS@)." },
		{ "Dibujos y mapa", "Lorc (game-icons.net, CC BY 3.0) y OpenMap." },
	}) do
		en(p, M, y, 12, Z.VINO, "LEFT", 148, 2):SetText(f[1])
		en(p, M + 156, y, 12, Z.TINTA, "LEFT", H - 156, 2):SetText(f[2])
		y = y + (f[1]:len() > 24 and 30 or 16)
	end

	Z.titulo(p, M, "Qué cambió en esta versión", 335, 16)
	for k, t in ipairs(NUEVO) do
		en(p, M + 2, 359 + (k - 1) * 15, 12, Z.VINO, "LEFT", 12):SetText("•")
		en(p, M + 16, 359 + (k - 1) * 15, 12, Z.TINTA, "LEFT", H - 16):SetText(t)
	end

	Z.titulo(p, M, "Contacto con el autor", 435, 16)
	for k, c in ipairs(CONTACTO) do
		local f = Z.marco(p, M + (k - 1) * 232, 459, 218, 35, "FFF3D0", c[4] and 0.5 or 0.25)
		local i = Z.icono(f, 24, 5.5, 6)
		i:SetTexture(I .. c[1])
		i:SetDesaturated(not c[4])
		en(f, 38, 3, 12, c[4] and Z.VINO or Z.SUAVE, "LEFT", 168):SetText(c[2])
		en(f, 38, 17, 11, Z.SUAVE, "LEFT", 168):SetText(c[4] or c[3])
	end
	Z.boton(p, M, 497, 218, 24, "Reportar un problema", nil, function() G.Reporte.Abrir() end, 12)

	Z.titulo(p, D, "Antes de empezar")
	y = 48
	for _, a in ipairs(AVISOS) do
		local f = Z.marco(p, D, y, H, a[4])
		Z.icono(f, 38, 12, a[4] / 2 - 19):SetTexture(I .. a[1])
		en(f, 62, 7, 14, Z.VINO, "LEFT", H - 74):SetText(a[2])
		en(f, 62, 26, a[4] > 90 and 11 or 12, Z.TINTA, "LEFT", H - 74, a[4] > 90 and 5 or a[4] > 80 and 3 or 2):SetText(a[3])
		y = y + a[4] + 3
	end
end
local function refrescar(p)
	p.version:SetText("Versión " .. (C_AddOns.GetAddOnMetadata("GrimorioDeOro", "Version") or "") .. ", del " .. FECHA)
	p.juego:SetText("Probado con World of Warcraft Forever " .. G.PROBADO .. ". Necesita Auctionator para ver tus precios. Para mayor precisión, te recomiendo sumar TradeSkillMaster.")
end
L.Pagina("Info", hacer, refrescar)
