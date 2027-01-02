-- Página "Opciones": todo lo que se puede prender, apagar o elegir.
local _, G = ...
local L = G.Libro
local Z = L.piezas
local en = Z.en
local M, D, H = Z.MARGEN, Z.DERECHA, Z.HOJA

local function si(k) return function() return not G.DB[k] end end
local function ponerSi(k, despues) return function(v)
	G.DB[k] = not v or nil
	if despues then despues(v) end
end end

local function preguntar(t, d, boton, hacer) G.Extras.Hoja({ t = t, d = d, filas = {}, boton = boton, no = "No", alTocar = hacer }) end
local function hacer(p)
	p.r = {}
	local y, paso = nil, 27
	local function casilla(x, t, k, detalle, despues)
		p.r[#p.r + 1] = Z.casilla(p, x, y, t, si(k), ponerSi(k, despues), H, detalle)
		y = y + paso
	end
	Z.titulo(p, M, "Opciones")
	Z.titulo(p, M, "El libro", 49, 16)
	y = 77
	casilla(M, "Sonidos", "sinSonido", "Los sonidos del juego al tocar botones, pasar hojas, abrir y cerrar.")
	casilla(M, "Animación al pasar las hojas", "sinAnimacion", "Si tu equipo es modesto, desactivala: las páginas cambian al instante.")
	casilla(M, "Efectos y movimientos", "sinEfectos", "Los gráficos que se dibujan, las barras que se llenan, los brillos, la punta de la hoja que se levanta y la luz de vela. Ninguno te hace esperar.", function() L.Vela() end)
	casilla(M, "Botón en el minimapa", "sinMinimapa", "También podés abrir el libro con /grimorio, o con la tecla que elijas en Opciones del juego, Atajos de teclado.", function(v) G.minimapa:SetShown(v) end)
	en(p, M, y + 7, 12, Z.VINO, "LEFT", 80):SetText("Tamaño")
	p.escala = Z.contador(p, M + 84, y, 104, function() return math.floor((G.DB.escala or L.Ventana() and L.Ventana():GetScale() or 1) * 100 + 0.5) end, function(v) L.Escala(v / 100) end, 1, 70, 150, "Tamaño del libro", "En porcentaje. También lo podés cambiar arrastrando la esquina inferior derecha.")
	Z.boton(p, M + 270, y, 180, 23, "Centrar y tamaño normal", nil, function()
		L.Escala(L.BASE)
		L.Centrar()
		L.Refrescar()
	end, 11)

	en(p, M, 219, 12, Z.VINO, "LEFT", 80):SetText("Idioma")
	p.idioma = Z.lista(p, M + 84, 212, H - 84, function()
		local t = {}
		for k, i in ipairs(G.Idioma.IDIOMAS) do t[k] = { i[1], i[2] } end
		return t
	end, G.Idioma.Cual, function(v)
		G.Idioma.Poner(v)
		L.Refrescar()
	end, "Idioma del libro", "El español es neutro, para cualquier país. La versión argentina usa el voseo. Los nombres de los objetos los da el juego.")

	Z.titulo(p, M, "En las bolsas", 250, 16)
	y = 278
	en(p, M, y + 7, 12, Z.VINO, "LEFT", 210):SetText("Abrir el libro en un objeto con")
	p.atajo = Z.tecla(p, M + 216, y, H - 216, function() return G.Idioma.Atajo(G.DB.atajo or G.Idioma.ATAJO) end, G.Extras.PonerAtajo, "Atajo desde las bolsas", true, en(p, M + 126, 257, 11, Z.SUAVE, "RIGHT", H - 126))
	y = 307
	p.marcas = Z.casilla(p, M, y, "Marca de color en cada objeto", function() return G.DB.marcas end, function(v)
		G.DB.marcas = v or nil
		G.Extras.RepasarMarcas()
	end, H, "Una marca en la esquina con el color del consejo: verde, subasta; azul, vendedor; rosa, profesiones. Funciona con las bolsas del juego y con Bagnon. Se ve al volver a abrir las bolsas.")
	y = 334
	casilla(M, "Reservar 10 de mi mejor comida", "sinComida", "No te voy a aconsejar vender esas 10.", function() G.Ya() end)

	Z.titulo(p, M, "Tus datos", 372, 16)
	local reiniciar = Z.boton(p, M, 400, 218, 25, "Reiniciar el diario", nil, function()
		preguntar("¿Borrar el diario de oro?", "Se borran todos los movimientos anotados y no se pueden recuperar. Tu oro no se toca.", "Sí, borrar", function()
			G.PJ.diario = nil
			G.Diario.Empezar()
			L.Refrescar()
		end)
	end, 12)
	Z.ayuda(reiniciar, "Reiniciar el diario", "Borra los movimientos de oro anotados. Antes te pido confirmación.")
	local reglas = Z.boton(p, M + 232, 400, 218, 25, "Restablecer las reglas", nil, function()
		preguntar("¿Restablecer las reglas?", "Las reglas de Hacer oro y de esta página vuelven a sus valores iniciales. No se borra nada más.", "Sí, restablecer", function()
			G.Reglas()
			L.Refrescar()
		end)
	end, 12)
	Z.ayuda(reglas, "Restablecer las reglas", "Vuelve a los límites de fábrica: oro para invertir, ganancia mínima y los demás.")
	p.nunca = Z.boton(p, M, 430, 218, 25, "", nil, function()
		preguntar("¿Quitar las protecciones?", "Vuelvo a darte consejos sobre todos los objetos que marcaste para no vender.", "Sí, quitar", function()
			wipe(G.PJ.nunca)
			G.Ya()
		end)
	end, 12)
	Z.ayuda(p.nunca, "Quitar protecciones", "Los objetos protegidos son los que marcaste para que nunca te aconseje venderlos. Acá se les quita la marca a todos.")
	Z.boton(p, M + 232, 430, 218, 25, "Reportar un problema", nil, function() G.Reporte.Abrir() end, 12)
	Z.boton(p, M, 460, 218, 25, "Información y avisos", nil, function() L.Ir("Info") end, 12)

	y = 490
	casilla(M, "Avisar al pie si hay una versión nueva", "sinAviso", "Los libros de tu grupo y de tu hermandad se dicen qué versión tienen, y nada más. Si alguien tiene una más nueva, te aviso abajo del libro. Apagado, ni pregunta ni responde.", function() L.Refrescar() end)

	Z.titulo(p, D, "Tus reglas")
	y = 52
	p.r[#p.r + 1] = Z.casilla(p, D, y, "No contar como ganancia un precio inflado", function() return G.AJUSTES.prudente end, function(v) G.Ajustar("prudente", v and true or false) end, H, "Si un precio está muy por encima de lo normal, calculo con el normal.")
	y = y + 24
	p.r[#p.r + 1] = Z.casilla(p, D, y, "Corregir mis precios con tus ventas", function() return G.AJUSTES.corrige end, function(v) G.Ajustar("corrige", v and true or false) end, H, "Con tres ventas tuyas de un objeto en el último mes, acerco mi precio a lo que de verdad te pagan: hasta la mitad de la diferencia, y nunca menos que un vendedor. El precio viejo queda tachado al lado.")
	local function regla(n, k, factor, desde, hasta, detalle, x)
		y = y + 24
		en(p, D, y + 6, 12, Z.TINTA, "LEFT", 300):SetText(n)
		p.r[#p.r + 1] = Z.contador(p, D + 330, y, 118, function() return math.floor(G.AJUSTES[k] * factor + 0.5) end, function(v) G.Ajustar(k, v / factor) end, 1, desde, hasta, n, detalle)
	end
	y = 74
	regla("Es un precio inflado si supera lo normal (%)", "tope", 100, 110, 500, "Con 160, un objeto que siempre vale 10 de plata se considera inflado desde los 16.")
	regla("Fabricar si ganás al menos (%)", "margen", 100, 0, 100, "Sobre el costo de los materiales. En lo que se vende poco, exijo el doble.")
	regla("No sugerir si ganás menos de (plata)", "minima", 1, 0, 1000, "La ganancia mínima para que valga la pena fabricar algo.")
	regla("Avisar si un material supera (plata)", "avisar", 1, 0, 10000, "Si un material que reservás para tus profesiones está caro, te aviso por si preferís venderlo.")
	regla("Cuánto vale tu viaje (plata)", "viaje", 1, 0, 1000, "Si viajar hasta un vendedor te ahorra menos que esto, te sugiero comprar en la subasta.")

	Z.titulo(p, D, "Mientras jugás", 222, 16)
	y, paso = 249, 24
	p.r[#p.r + 1] = Z.casilla(p, D, y, "Agregar mi consejo a la descripción de los objetos", function() return not G.DB.sinConsejo end, function(v) G.DB.sinConsejo = not v or nil end, H, "Al apuntar a un objeto, en las bolsas o donde sea, te digo en un renglón qué conviene hacer con él. Con Mayús, también por qué.")
	y = y + paso
	casilla(D, "Comparar con lo que llevo, solo con Mayús", "sinComparar", "Normalmente ves solo el objeto. Con Mayús, ves qué suma y qué resta. Para eso desactivo la comparación automática del juego; si quitás la marca, queda como estaba.", function() pcall(G.Tooltip.Reglas) end)
	casilla(D, "Aconsejar qué recompensa de misión elegir", "sinRecompensas", "Cuando hay que elegir entre varias, te indico al lado cuál elegiría y por qué.")
	casilla(D, "Botón para vender todo junto", "sinVender", "Aparece arriba de la ventana del vendedor. Antes de vender te muestro la lista y te pregunto.")
	casilla(D, "Avisar al subir de nivel si hay algo para aprender", "sinNivel", "Un aviso en la parte superior de la pantalla, que desaparece en unos segundos.")
	casilla(D, "Mostrar en qué paso de la ruta estás", "sinPasoVista", "Un cartel chico al lado de la ventana del oficio, con la receta del paso y cuánto falta. Sale solo en las profesiones donde marcaste \"Fijar esta ruta\".", function() G.PasoVista.Ver() end)
	casilla(D, "Avisar al terminar un paso de la ruta", "sinPasos", "Un cartel al lado de la ventana del oficio, que dice qué sigue. Sale solo en las profesiones donde marcaste \"Fijar esta ruta\".")

	Z.titulo(p, D, "Teclas", 422, 16)
	p.teclas = {}
	local guia = en(p, D + 90, 429, 11, Z.SUAVE, "RIGHT", H - 92)
	for k, m in ipairs(G.Extras.MANDOS) do
		y = 422 + k * 29
		en(p, D, y + 6, 12, Z.TINTA, "LEFT", 250):SetText(m[2])
		p.teclas[k] = Z.tecla(p, D + 270, y, 178, function() return G.Extras.Tecla(m[1]) end, function(t) G.Extras.PonerTecla(m[1], t) end, m[2], nil, guia)
	end
end
local function refrescar(p)
	for _, x in ipairs(p.r) do x:refrescar() end
	p.escala:refrescar()
	p.atajo:refrescar()
	p.marcas:refrescar()
	p.idioma:refrescar()
	for _, t in ipairs(p.teclas) do t:refrescar() end
	local n = 0
	for _ in pairs(G.PJ.nunca) do n = n + 1 end
	p.nunca:Poner(n == 0 and "Sin objetos protegidos" or "Quitar protecciones (" .. n .. ")", n == 0 and "B9A67C" or nil)
end
L.Pagina("Opciones", hacer, refrescar)
