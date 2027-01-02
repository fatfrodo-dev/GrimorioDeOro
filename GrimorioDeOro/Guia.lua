-- Páginas "Guía" y "Aprendé", las dos dentro de "Ayuda".
local _, G = ...
local L = G.Libro
local Z = L.piezas
local en, renglon = Z.en, Z.renglon
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA
local I = "Interface\\Icons\\"

-- {ícono, título, cuándo, pasos = { {ícono, título, texto} }, recompensa}
local CAPITULOS = {
	{ "INV_Misc_PocketWatch_01", "Mantener todo al día", "Bolsas, equipo, talentos y profesiones se leen solos.", {
		{ "INV_Misc_Coin_02", "Escaneá la subasta", "Casa de subastas, pestaña Auctionator, escaneo completo. Al terminar, los precios se actualizan solos." },
		{ "INV_Misc_Bag_10_Blue", "El banco, una sola vez", "Después me acuerdo de lo que hay, aunque cierres el juego. Si alguna vez pierdo esos datos, te aviso en Inicio." },
		{ "INV_Scroll_03", "Una profesión, solo si hace falta", "Si no reconozco tus recetas, te aviso en Inicio. Alcanza con abrir su ventana una vez." },
		{ "INV_Misc_Note_01", "Ventas al día con TSM", "Es opcional y gratis. Trae cuánto se vende por día cada objeto. Tocá \"Ventas\", al pie del libro, y te muestro cómo." } }, "Qué vender, qué fabricar y tus rutas, siempre al día." },
	{ "INV_Misc_Coin_01", "Vender lo que tengo", "Antes, escaneá la subasta.", {
		{ "INV_Misc_Coin_02", "Mirá la hoja izquierda de Hacer oro", "Arriba, lo que más se vende. Publicá apenas por debajo del más barato, o al mismo precio si ya está en el del candado." },
		{ "INV_Misc_Bag_08", "Revisá tus bolsas", "En Mi personaje, la lengüeta Bolsas. A la izquierda, qué vender; a la derecha, lo que es para vos. Apuntá a uno y te digo por qué." },
		{ "INV_Misc_Bag_10_Blue", "Vaciá las bolsas en un vendedor", "Hablá con cualquier vendedor: un botón vende todo lo marcado \"Al vendedor\". Antes te muestro la lista y confirmás." },
		{ "INV_Misc_Eye_01", "Revisá las ofertas", "En Hacer oro, \"Ofertas para revender\". Te dice si mis consejos vienen acertando y hasta cuánto pagar." } }, "Oro en el correo y espacio en las bolsas." },
	{ "Trade_BlackSmithing", "Fabricar para ganar oro", "Solo muestro lo que deja más que vender los materiales.", {
		{ "INV_Misc_Coin_01", "Definí cuánto oro invertir", "En Hacer oro, \"Fabricá para vender\", tocá el monto y escribí cuánto. Para empezar, 1 o 2 de oro." },
		{ "Trade_BlackSmithing", "Abrí la boleta", "Tocá una receta y se despliega: lo que ya es tuyo, lo que hay que comprar y cuánto te queda. Si hacés más, el precio baja." },
		{ "INV_Misc_Spyglass_03", "Confirmá el precio", "\"Pasar a Auctionator\" arma una sola lista con lo que te falta. Antes de comprar, mirá que el precio no haya cambiado." },
		{ "INV_Scroll_03", "Elegí una meta", "Hay recetas que cuestan un diseño y se pagan solas. Con \"Mi meta\" llevo la cuenta de cuántas ventas te faltan." } }, "Ganancia con la comisión y el depósito ya descontados." },
	{ "INV_Misc_Book_09", "Subir una profesión", "Con \"Subir ya\", 10 puntos cuestan hasta el 5% de tu oro.", {
		{ "INV_Scroll_03", "Elegí cómo conseguir los materiales", "En Profesiones, parte 3: \"Usar lo que tengo\" descuenta lo de tus bolsas y tu banco. Con \"Lo junto\", recolectar no cuenta como gasto." },
		{ "INV_Misc_Note_01", "Elegí el nivel", "En \"Llegar a\", escribí el número o usá los botones. La ruta indica qué hacer en cada paso y cuándo subir de rango." },
		{ "Trade_BlackSmithing", "Avanzá un paso a la vez", "Hacé clic en un paso: a la izquierda ves qué comprar para ese. \"Pasar a Auctionator\" arma la lista y \"Mapa\" te muestra quién enseña la receta." },
		{ "INV_Misc_Map_01", "Elegí dónde recolectar", "En el mapa del libro, las tres mejores zonas para vos. La mancha señala por dónde sale, y los números, los rincones con más." } }, "Más puntos por menos oro." },
	{ "INV_Misc_Book_11", "Subir de rango", "Aprendiz, Oficial, Experto y Artesano. Cada uno sube el límite.", {
		{ "INV_Misc_Book_09", "Revisá los requisitos", "En Profesiones, parte 1: puntos y nivel. En verde, lo que ya cumplís." },
		{ "INV_Misc_Map_01", "Seguí los tres pasos", "Indican a dónde ir, con quién hablar y qué hacer: instructor, libro o misión." },
		{ "INV_Misc_Coin_01", "Si es un libro, compará", "Comparo el precio de la subasta con el del vendedor más el vuelo, y marco lo que conviene." },
		{ "INV_Misc_PocketWatch_01", "Mirá lo que viene", "En Inicio, la lengüeta Próximo: qué llega en cada nivel, cuánto cuesta y a dónde ir." } }, "75 puntos más de límite." },
	{ "INV_Misc_Spyglass_03", "Buscar un objeto", "Toda la información de un objeto, en la pestaña Objetos.", {
		{ "INV_Misc_Spyglass_03", "Escribí el nombre", "Con dos letras aparecen sugerencias. En la lista, la aguja dice si hoy está barato o caro." },
		{ "INV_Misc_Map_01", "Consultá dónde se consigue", "Vendedor, monstruo, misión, subasta o fabricación. Primero, la forma que más te conviene hoy." },
		{ "INV_Misc_Bag_08", "O buscalo desde las bolsas", "@ATAJO@ sobre un objeto de tus bolsas abre su ficha. Podés cambiarlo en Opciones." },
		{ "INV_Misc_Note_01", "Marcá los lugares a los que querés ir", "Tocá la chinche al lado de \"Mapa\". La del pie abre \"Mis marcas\", con una flecha que te guía. En las ciudades, el camino va por las calles." } }, "Información completa antes de comprar o vender." },
	{ "INV_Chest_Plate05", "Mejorar mi equipo", "Según tus talentos, en la pestaña Mi personaje.", {
		{ "INV_Sword_04", "Revisá las mejoras", "Marrón es la tuya; verde, lo que suma la nueva. Si conviene esperar, arriba te digo cuál. Lo que todavía no podés usar está en \"Más adelante\"." },
		{ "INV_Misc_Eye_01", "Compará con Mayús", "Pasá el cursor sobre una pieza de tus bolsas y mantené Mayús: qué gana y qué pierde. En el libro, el signo \"?\" te dice por qué." },
		{ "INV_Misc_Book_09", "Recompensas de misión", "Cuando hay que elegir una, te indico al lado cuál elegiría y por qué." },
		{ "INV_Misc_Bone_Skull_02", "Mirá qué suelta cada jefe", "En la pestaña Mazmorras: qué piezas te mejoran en cada una, qué misiones tomar y por dónde empezar." } }, "Un personaje más fuerte, sin gastar de más." },
	{ "INV_Hammer_20", "Cómo decide el libro", "Los criterios que hay detrás de cada consejo.", {
		{ "INV_Misc_Bag_08", "Primero, lo que ya tenés", "Solo te sugiero vender un material tuyo y comprar otro si ganás 50 de plata o más." },
		{ "Trade_BlackSmithing", "Fabricar tiene que rendir", "Exijo un 10% de ganancia con la comisión ya descontada, o un 20% si se vende poco. Nunca más de 1 de cada 10 que se venden por día." },
		{ "INV_Misc_Coin_02", "El precio más prudente", "Al vender, uso el más bajo entre el de hoy y el normal. Para fabricar, lo que cuestan hoy los materiales. Y aprendo de tus ventas." },
		{ "INV_Misc_Book_09", "Subir profesiones según tu oro", "Subila ya: 10 puntos cuestan hasta el 5% de tu oro. De a poco: hasta el 25%. Esperá: más que eso." } }, "Consejos claros, que podés comprobar." },
	{ "INV_Misc_QuestionMark", "Resolver un problema", "Los casos más comunes.", {
		{ "INV_Misc_Coin_02", "No hay precios", "Revisá que Auctionator esté activado y hacé un escaneo completo." },
		{ "INV_Misc_Bag_10_Blue", "Falta algo del banco", "Abrí el banco una vez con el libro instalado." },
		{ "INV_Scroll_03", "Una receta figura como pendiente", "Abrí la ventana de esa profesión una vez." },
		{ "INV_Misc_Note_01", "Otro problema", "En Opciones, hacé clic en \"Reportar un problema\": preparo un texto para copiar, sin tu nombre ni tu cuenta. No envío nada por mi cuenta." } }, "El libro, funcionando otra vez." },
}

local function hacerGuia(p)
	Z.titulo(p, M, "Ayuda")
	L.Partes(p, "Guía")
	p.f, p.n = {}, 1
	for k, c in ipairs(CAPITULOS) do
		local f = renglon(p, k, M, 48 + (k - 1) * 47, H, 46)
		f.icono = Z.icono(f, 32, 8, 7)
		f.icono:SetTexture(I .. c[1])
		f.t = en(f, 52, 6, 14, Z.TINTA, "LEFT", 380)
		f.t:SetText(c[2])
		f.d = en(f, 52, 26, 11, Z.SUAVE, "LEFT", 388)
		f.d:SetText(c[3])
		f:SetScript("OnClick", function()
			p.n = k
			L.Refrescar()
		end)
		p.f[k] = f
	end
	p.icono = Z.icono(p, 46, D, 10)
	p.t = en(p, D + 58, 10, 19, Z.VINO, "LEFT", H - 58)
	p.d = en(p, D + 58, 36, 12, Z.SUAVE, "LEFT", H - 58)
	Z.raya(p, "6A4418", D, 62, H)
	p.p = {}
	for k = 1, 4 do
		local f = Z.marco(p, D, 74 + (k - 1) * 94, H, 88)
		f.nro = en(f, 10, 24, 30, Z.VINO, "CENTER", 34, nil, true)
		f.nro:SetText(k)
		f.t = en(f, 56, 9, 15, Z.VINO, "LEFT", 330)
		f.d = en(f, 56, 31, 12, Z.TINTA, "LEFT", 338, 4)
		f.i = Z.icono(f, 34, H - 44, 10)
		p.p[k] = f
	end
	local r = Z.marco(p, D, 452, H, 46, "BFD890", 0.5, "5E8A3A")
	p.gana = r
	en(r, 12, 6, 11, Z.VERDE, "LEFT", 300):SetText("Qué ganás")
	p.r = en(r, 12, 21, 13, Z.TINTA, "LEFT", H - 24)
	p.tuto = Z.boton(p, M, 474, 210, 25, "Ver el tutorial de nuevo", nil, function() G.Tutorial.Empezar() end, 12)
end
local function refrescarGuia(p)
	local c = CAPITULOS[p.n]
	for k, f in ipairs(p.f) do f:marcar(k == p.n) end
	p.icono:SetTexture(I .. c[1])
	p.t:SetText(c[2])
	p.d:SetText(c[3])
	for k, f in ipairs(p.p) do
		local s = c[4][k]
		f:SetShown(s ~= nil)
		if s then
			f.i:SetTexture(I .. s[1])
			f.t:SetText(s[2])
			f.d:SetText(s[3])
		end
	end
	p.gana:SetPoint("TOPLEFT", D, -(76 + #c[4] * 94))
	p.r:SetText(c[5])
end
L.Pagina("Guía", hacerGuia, refrescarGuia)

local IDEAS = {
	{ "INV_Scroll_03", "El color de la receta importa", "Naranja sube siempre; amarilla, casi siempre; verde, a veces; gris, nunca. Conviene la naranja más barata." },
	{ "INV_Misc_Coin_01", "Calcular la ganancia", "Venta × 0,95 menos materiales. Si da cero o menos, conviene vender los materiales." },
	{ "INV_Misc_Eye_01", "Un precio puede engañar", "La Maza de cobre estuvo tres días a 6 de plata y un día apareció una a 4 de oro. Eso es lo que alguien pide, no lo que vale." },
	{ "INV_Misc_PocketWatch_01", "Vender rápido antes que ganar más", "Rinde más ganar 5 de plata en algo que se vende 60 veces por día que 30 en algo que tarda una semana." },
	{ "Trade_BlackSmithing", "Transformá antes de vender", "Una mena de cobre y una de estaño hacen 2 barras de bronce. Comprobá si valen más que las menas sueltas." },
	{ "Spell_Holy_SealOfSacrifice", "Subir puede ser gratis", "Un vendedor te paga las vendas de seda casi lo mismo que cuesta el paño." },
	{ "INV_Misc_Bag_08", "Cantidades que se venden bien", "Materiales en grupos de 20, consumibles en grupos de 5 o 10 y equipo de a uno." },
	{ "INV_Misc_Food_15", "Preparar cada salida", "Comé algo cocinado antes de salir: mejora tus estadísticas y da 5% más de experiencia por matar. Asigná una tecla a las vendas." },
}
local function hacerAprende(p)
	Z.titulo(p, M, "Ayuda")
	L.Partes(p, "Aprendé")
	Z.titulo(p, D, "Ocho ideas para decidir mejor")
	for k, a in ipairs(IDEAS) do
		local f = Z.marco(p, k <= 4 and M or D, 50 + (k - 1) % 4 * 111, H, 105)
		Z.icono(f, 48, 14, 14):SetTexture(I .. a[1])
		en(f, 78, 12, 16, Z.VINO, "LEFT", H - 90):SetText(a[2])
		en(f, 78, 36, 13, Z.TINTA, "LEFT", H - 92, 4):SetText(a[3])
	end
	en(p, M, 495, 11, Z.SUAVE, "LEFT", H):SetText("Son los criterios que usa todo el libro.")
end
L.Pagina("Aprendé", hacerAprende, function() end)
