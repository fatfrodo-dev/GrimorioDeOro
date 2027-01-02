-- El idioma del libro. Los textos del código están escritos con voseo; acá se pasan al español neutro (tú), o quedan en argentino.
-- Todo lo que se muestra pasa por G.T: para sumar otro idioma alcanza con agregarlo en IDIOMAS, con su propia forma de pasar una frase.
local _, G = ...
local I = {}
G.Idioma = I
-- las etiquetas cortas, que adentro del código tienen otro nombre
local ETIQUETAS = {
	["Sale rápido"] = "Venta rápida", ["NPC acá"] = "Vendedor acá", ["Subila ya"] = "Subir ya", ["Esperá"] = "Esperar", ["Viajá"] = "Viajar", ["Pasá de rango"] = "Subir de rango",
	["Aprendé"] = "Aprender", ["Fundila vos"] = "Fundir", ["Fabricala vos"] = "Fabricar", ["Comprá en subasta"] = "Comprar en la subasta", ["Ya no entra"] = "Sin presupuesto", ["Te falta oro"] = "Falta oro",
	["Te falta nivel"] = "Falta nivel", ["Probá con 1"] = "Probar con 1", ["Vendedor NPC"] = "Vendedor", ["Jugando"] = "Al jugar", ["Torta"] = "Circular",
}
local NEUTRO = {
	["pedile"] = "pídele", ["recogés"] = "recoges", ["acercate"] = "acércate", ["arrastralo"] = "arrástralo", ["actualizá"] = "actualiza", ["bajás"] = "bajas", ["cambiás"] = "cambias",
	["vos"] = "tú", ["abrís"] = "abres", ["vendéselo"] = "véndeselo", ["cobrás"] = "cobras", ["hacela"] = "hazla", ["descargalo"] = "descárgalo", ["desinstalalo"] = "desinstálalo", ["copiá"] = "copia", ["pegala"] = "pégala", ["dejás"] = "dejas", ["salí"] = "sal", ["mostrame"] = "muéstrame", ["pedí"] = "pide", ["aguantás"] = "aguantas", ["juntás"] = "juntas", ["ponés"] = "pones", ["volvés"] = "vuelves", ["acá"] = "aquí", ["decidís"] = "decides", ["cumplís"] = "cumples", ["preferís"] = "prefieres", ["arrepentís"] = "arrepientes", ["conseguís"] = "consigues", ["seguís"] = "sigues", ["elegís"] = "eliges",
	["invertís"] = "inviertes", ["reunís"] = "reúnes", ["tenés"] = "tienes", ["pegás"] = "pegas", ["podés"] = "puedes", ["perdés"] = "pierdes", ["querés"] = "quieres", ["sabés"] = "sabes", ["leés"] = "lees", ["conocés"] = "conoces", ["aprendés"] = "aprendes",
	["ahorrás"] = "ahorras", ["comprás"] = "compras", ["confirmás"] = "confirmas", ["cerrás"] = "cierras", ["dudás"] = "dudas", ["encontrás"] = "encuentras", ["escaneás"] = "escaneas", ["fabricás"] = "fabricas", ["ganás"] = "ganas",
	["gastás"] = "gastas", ["jugás"] = "juegas", ["llegás"] = "llegas", ["llevás"] = "llevas", ["necesitás"] = "necesitas", ["pensás"] = "piensas", ["quitás"] = "quitas", ["recolectás"] = "recolectas", ["recuperás"] = "recuperas",
	["reservás"] = "reservas", ["retirás"] = "retiras", ["saturás"] = "saturas", ["usás"] = "usas",
	["abrí"] = "abre", ["definí"] = "define", ["elegí"] = "elige", ["escribí"] = "escribe", ["fundí"] = "funde", ["invertí"] = "invierte", ["recibí"] = "recibe", ["seguí"] = "sigue", ["subí"] = "sube",
	["activá"] = "activa", ["agregá"] = "agrega", ["andá"] = "ve", ["apretá"] = "pulsa", ["aprovechá"] = "aprovecha", ["arrastrá"] = "arrastra", ["asigná"] = "asigna", ["cerrá"] = "cierra", ["compará"] = "compara", ["comprobá"] = "comprueba",
	["comprá"] = "compra", ["buscá"] = "busca", ["buscás"] = "buscas", ["conservá"] = "conserva", ["consultá"] = "consulta", ["contá"] = "cuenta", ["dejá"] = "deja", ["desmarcá"] = "desmarca", ["desollá"] = "desuella", ["empezá"] = "empieza", ["entregá"] = "entrega",
	["enviá"] = "envía", ["equipá"] = "equipa", ["escaneá"] = "escanea", ["esperá"] = "espera", ["fabricá"] = "fabrica", ["guardá"] = "guarda", ["hablá"] = "habla", ["liberá"] = "libera", ["llevá"] = "lleva", ["mirá"] = "mira", ["miralo"] = "míralo",
	["pagá"] = "paga", ["pará"] = "detente", ["pagás"] = "pagas", ["pasá"] = "pasa", ["pescá"] = "pesca", ["probá"] = "prueba", ["publicá"] = "publica", ["recolectá"] = "recolecta", ["repará"] = "repara", ["reservá"] = "reserva", ["retirá"] = "retira", ["revisá"] = "revisa",
	["tocá"] = "toca", ["transformá"] = "transforma", ["usá"] = "usa", ["vaciá"] = "vacía", ["viajá"] = "viaja", ["visitá"] = "visita",
	["aprendé"] = "aprende", ["aprendela"] = "apréndela", ["aprendelo"] = "apréndelo", ["hacelas"] = "hazlas", ["pedísela"] = "pídesela", ["guardala"] = "guárdala", ["mostrás"] = "muestras", ["ocultás"] = "ocultas", ["entregala"] = "entrégala", ["tocala"] = "tócala", ["terminala"] = "termínala", ["hacés"]="haces", ["fundís"]="fundes", ["fundilas"] = "fúndelas", ["vendés"] = "vendes", ["frená"] = "frena", ["sacás"] = "sacas", ["vendelas"] = "véndelas", ["comé"] = "come", ["extraé"] = "extrae", ["hacé"] = "haz", ["mantené"] = "mantén", ["revendé"] = "revende", ["vendé"] = "vende", ["volvé"] = "vuelve",
	["abrilo"] = "ábrelo", ["aplicalo"] = "aplícalo", ["buscala"] = "búscala", ["buscalo"] = "búscalo", ["comela"] = "cómela", ["completala"] = "complétala", ["comprale"] = "cómprale", ["compralo"] = "cómpralo", ["conservala"] = "consérvala",
	["conservalo"] = "consérvalo", ["copialo"] = "cópialo", ["desactivala"] = "desactívala", ["desmarcalo"] = "desmárcalo", ["equipala"] = "equípala", ["equipalas"] = "equípalas", ["equipalo"] = "equípalo", ["extraela"] = "extráela",
	["fabricala"] = "fabrícala", ["fundila"] = "fúndela", ["alejate"] = "aléjate", ["tomá"] = "toma", ["guardalo"] = "guárdalo", ["guardalos"] = "guárdalos", ["marcá"] = "marca", ["marcás"] = "marcas", ["marcalo"] = "márcalo", ["usalas"] = "úsalas", ["entregalo"] = "entrégalo", ["hacelo"] = "hazlo", ["preguntale"] = "pregúntale", ["reservala"] = "resérvala", ["revisalo"] = "revísalo", ["seguila"] = "síguela", ["subila"] = "súbela",
	["apuntá"] = "apunta", ["atendé"] = "atiende", ["curá"] = "cura", ["cuidá"] = "cuida", ["quitá"] = "quita", ["salís"] = "sales", ["corrés"] = "corres", ["peleás"] = "peleas", ["ponete"] = "ponte", ["preparate"] = "prepárate", ["mantenete"] = "mantente", ["cortale"] = "córtale", ["tomala"] = "tómala", ["tomalas"] = "tómalas", ["tocalo"] = "tócalo", ["confirmá"] = "confirma", ["avanzá"] = "avanza", ["esperás"] = "esperas", ["guardás"] = "guardas", ["juntá"] = "recolecta",
	["activalo"] = "actívalo", ["instalalo"] = "instálalo", ["llevala"] = "llévala", ["llevale"] = "llévale", ["entrá"] = "entra", ["instalá"] = "instala", ["creá"] = "crea", ["desinstalala"] = "desinstálala", ["poné"] = "pon", ["mantenelo"] = "mantenlo", ["dejalas"] = "déjalas", ["dejala"] = "déjala", ["sos"] = "eres", ["tenelo"] = "tenlo", ["comparalo"] = "compáralo", ["usalo"] = "úsalo", ["usala"] = "úsala", ["vendela"] = "véndela", ["vendelo"] = "véndelo", ["vendelos"] = "véndelos", ["entregalos"] = "entrégalos", ["llenalo"] = "llénalo",
}
-- la edición argentina: el mismo texto, con algunas palabras más de acá
local ARGENTINO = {
	{ "Hacé clic en", "Tocá" }, { "hacé clic en", "tocá" }, { "Hacé clic derecho", "Dale clic derecho" }, { "hacé clic derecho", "dale clic derecho" }, { "Recolectá", "Juntá" }, { "recolectá", "juntá" }, { "recolectar", "juntar" }, { "Recolectar", "Juntar" },
	{ "con frecuencia", "seguido" }, { "La diferencia es mínima", "Es casi lo mismo" }, { "la diferencia es mínima", "es casi lo mismo" }, { "conservá lo que llevás", "quedate con lo que tenés" }, { "muy barato", "regalado" },
	{ "Poco a poco", "De a poco" }, { "La decisión final es tuya", "El que decide sos vos" }, { "La decisión es tuya", "Decidís vos" }, { "¿Por qué este consejo?", "¿Por qué me decís esto?" }, { "¿por qué este consejo?", "¿por qué me decís esto?" },
	{ "Para tu uso", "Para vos" }, { "Sin costo", "Gratis" }, { "¡Buena suerte!", "¡Éxitos, che!" }, { "Resolver un problema", "Algo no anda" }, { "funcionando otra vez", "andando otra vez" }, { "Circular", "Torta" }, { "circular", "torta" },
}
local function buscar(s, a, b)
	local i, r = 1, nil
	while true do
		local x, y = s:find(a, i, true)
		if not x then break end
		r = (r or "") .. s:sub(i, x - 1) .. b
		i = y + 1
	end
	return r and r .. s:sub(i) or s
end
local function palabra(p)
	local v = NEUTRO[p]
	if v then return v end
	local baja = p:gsub("^%u", string.lower)
	v = baja ~= p and NEUTRO[baja]
	if not v then return end
	-- la mayúscula de una letra con tilde ocupa dos bytes
	local c = v:sub(1, 2)
	local alta = ({ ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú" })[c]
	return alta and alta .. v:sub(3) or (v:gsub("^%l", string.upper))
end
I.IDIOMAS = {
	{ "Español", "es", function(s)
		s = buscar(buscar(buscar(s, " a vos", " a ti"), "ara vos", "ara ti"), "De a poco", "Poco a poco")
		-- los códigos de color van pegados a la palabra: se separan mientras tanto. Una palabra: letras, y las que llevan tilde o eñe (195 y otro byte)
		return (s:gsub("(|c%x%x%x%x%x%x%x%x)", "%1\1"):gsub("[%a\195][%a\128-\191\195]*", palabra):gsub("\1", ""))
	end },
	{ "Español (Argentina)", "ar", function(s)
		for _, c in ipairs(ARGENTINO) do s = buscar(s, c[1], c[2]) end
		return s
	end },
}
I.ATAJO = "mayalt" -- el de fábrica. Ctrl + clic abre el probador del juego; Alt + clic lo usan Bagnon y Molinari
function I.Atajo(v)
	local t = (v:find("ctrl") and "Ctrl + " or "") .. (v:find("may") and "Mayús + " or "") .. (v:find("alt") and "Alt + " or "")
	return t ~= "" and t .. "clic" or nil
end
local hecho, cuantos, uso = {}, 0, nil
local function actual()
	if not uso then
		local q = G.DB and G.DB.idioma
		for _, i in ipairs(I.IDIOMAS) do if i[2] == q then uso = i end end
		if not uso then
			if not G.DB then return I.IDIOMAS[1] end
			uso = I.IDIOMAS[1]
		end
	end
	return uso
end
function I.Cual() return actual()[2] end
-- una frase, en el idioma elegido
function G.T(s)
	if type(s) ~= "string" or s == "" then return s end
	local r = hecho[s]
	if r then return r end
	r = ETIQUETAS[s] or s
	if r:find("@ATAJO@", 1, true) then
		local t = I.Atajo(G.DB and G.DB.atajo or I.ATAJO)
		r = buscar(r, "@ATAJO@", t or "la tecla que elijas en Opciones")
	end
	if r:find("@VENTAS@", 1, true) then r = buscar(r, "@VENTAS@", G.Ventas.Fecha()) end
	r = actual()[3](r)
	cuantos = cuantos + 1
	if cuantos > 4000 then hecho, cuantos = {}, 0 end
	hecho[s] = r
	return r
end
-- cada texto en pantalla se acuerda de su frase, para poder cambiar de idioma sin recargar
local TEXTOS = setmetatable({}, { __mode = "k" })
function I.Anotar(t, s) TEXTOS[t] = s end
function I.Olvidar()
	hecho, cuantos, uso = {}, 0, nil
end
function I.Poner(q)
	G.DB.idioma = q
	I.Olvidar()
	local L = {}
	for t, s in pairs(TEXTOS) do L[#L + 1] = { t, s } end
	for _, x in ipairs(L) do x[1]:SetText(x[2]) end
end
-- los carteles del juego
function G.CT(s, ...) GameTooltip:SetText(G.T(s), ...) end
function G.CL(s, ...) GameTooltip:AddLine(G.T(s), ...) end
function G.CD(a, b, ...) GameTooltip:AddDoubleLine(G.T(a), G.T(b), ...) end
