-- De dónde sale cada objeto. Lo arma origenes/genera.py. Datos de WoW Forever: ForeverDB y Drop Tables (26/12/2026), SkillUp Forever (habilidad de cada nodo).
-- Lo que ninguna fuente de Forever trae sale de la base de WoW Classic (CMaNGOS): pesca (p), desencantar (x) y parte de los botines.
-- v y vh vendedores {quién, zona, x, y}; d botín {zona, desde, hasta, quién, cuántos de cada 100 (0: no se sabe), 1 si está contado en Forever}; m y mh misiones; j profesión que lo junta y puntos
-- p pesca {zona, lugar, puntos para tirar, puntos para que no se escape, de cada 100}; ps cuándo (i otoño e invierno, v primavera y verano, n noche, d día); pb bancos {nombre, zonas}
-- s desuello {zona, desde, hasta, quién, de cada 100, 1 si está contado en Forever}; c viene adentro de {qué, de cada 100, de dónde sale}; o cofre u objeto que se abre {qué, zona, de cada 100}
-- x desencantar {qué, calidad, nivel de objeto desde, hasta, de cada 100}; g sale a veces al juntar {profesión, puntos, de qué, de cada 100}; n mercado negro; w lo suelta cualquier criatura {nivel desde, hasta}; e vendedor de un evento {evento, quién}
-- f se paga con Favor del mercader {cuánto, rango con los mercaderes: 3 neutral, 4 amistoso, 5 honorable}; r reputación que pide el vendedor {con quién, rango: 4 amistoso, 5 honorable, 6 venerado, 7 exaltado}
local _, G = ...
G.Fuentes = {}
do local t = G.Fuentes
t[118]={d={{"Durotar",6,7,"Pinzador makrura y Caparapiel makrura",4,1},{"Teldrassil",7,10,"Bruja del viento Sangrepluma y Chamán Tuercepinos",3,1},{"Isla de Zephras",7,10,"Guerrera Al'Aketh y Elementalista Formavientos",6,1},{"Mulgore",8,11,"Matriarca Viento Furioso y Trabajador de Ventura y Cía.",4,1}},m={{"La fuga","Bosque de Elwynn",7},{"Mi primer juego de alquimia","Páramos de Poniente",10}},mh={{"El medallón del Filo Ardiente","Valle de los Retos",5},{"Combate de entrenamiento","Mulgore",6}},o={{"Cofre maltrecho","Durotar",30},{"Caja fuerte oculta","Montañas de Alterac",5}}}
t[159]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Elly Langston","Ciudad de Ventormenta",76.5,54.3}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Asoran","Orgrimmar",46.1,40.9}},d={{"Isla de Zephras",4,4,"Neófita Al'Aketh y Bruta Al'Aketh",23,1},{"Dun Morogh",6,9,"Wendigo y Aplastacráneos Comepiedras",5,1},{"Teldrassil",9,10,"Azotador floreciente y Vengador Tuercepinos",7,1},{"Mulgore",9,11,"Controlador de Ventura y Cía. y Matriarca Viento Furioso",7,1}},m={{"Descanso y relajación","Bosque de Elwynn",5},{"Paquete de Dolanaar","Teldrassil",5}},mh={{"La Cruzada Escarlata","Camposanto",4},{"Un trato de pícaro","Camposanto",5}},o={{"Barrica de agua","Durotar",100},{"Cofre maltrecho","Durotar",36}}}
t[723]={d={{"Páramos de Poniente",12,15,"Dentosangre joven y Dentosangre",31,1},{"Montañas Crestagrana",16,17,"Gran dentosangre",36,1}}}
t[724]={m={{"Pastel de hígado de dentosangre","Páramos de Poniente",12}},mh={}}
t[728]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"Estofado de los Páramos de Poniente","Páramos de Poniente",13}},mh={}}
t[729]={d={{"Las Mil Agujas",30,34,"Buitre del Desierto de Sal y Carroñero del Desierto de Sal",47,1},{"Páramos de Poniente",10,14,"Desgarrador y Desgarrador joven",31,1}}}
t[730]={d={{"Páramos de Poniente",14,18,"Oráculo múrloc y Enredador múrloc",48,1},{"Montañas Crestagrana",19,20,"Clamamareas múrloc y Explorador múrloc",40,1},{"Los Humedales",20,29,"Asaltante Branquiazul y Múrloc Branquiazul",39,1},{"Bosque de Argénteos",12,19,"Acechalagos Anca Vil y Machacador Anca Vil",31,1}}}
t[731]={d={{"Páramos de Poniente",12,15,"Dentosangre y Dentosangre joven",40,1}}}
t[732]={d={{"Páramos de Poniente",14,18,"Segador de la cosecha y Vigía de la cosecha",7,1},{"Bosque del Ocaso",17,18,"Segador de la cosecha",24}}}
t[733]={m={{"Estofado de los Páramos de Poniente","Páramos de Poniente",13}},mh={}}
t[765]={v={{"Maria Lumere","Ciudad de Ventormenta",55.9,85.6}},vh={{"Selina Weston","Claros de Tirisfal",61.8,50},{"Hula'mahi","Los Baldíos",51.4,30.2}},d={{"Vallefresno",19,19,"Cultor de la Facción Oscura",80}},j={"Herboristería",1},c={{"Bolsa babosa",6,"c|Moco del pantano ácido|Marjal Revolcafango"},{"Bolsa cubierta de suciedad",2,"c|Lodo verde|Tierras del Interior"}},o={{"Cofre maltrecho","Durotar",7},{"Cofre de la Alianza","Bosque de Argénteos",5}}}
t[769]={d={{"Loch Modan",10,15,"Jabalí montés sarnoso y Jabalí montés",71,1},{"Páramos de Poniente",12,15,"Dentosangre joven y Dentosangre",64,1},{"Durotar",6,9,"Jabalí jaspeado temible y Jabalí jaspeado mayor",84,1},{"Bosque de Elwynn",5,8,"Jabalí Pielroca y Jabalí Colmipétreo",70,1}}}
t[774]={d={{"Bosque de Elwynn",9,10,"Batidor múrloc y Avanzado Zarparrío",3,1}},c={{"Saco de monedas pequeño",8,"o|Arca de reliquias|Profundidades de Roca Negra"}},g={{"Minería",1,"Filón de cobre",3}}}
t[783]={j={"Desuello",1},s={{"Los Baldíos",13,15,"Galopador zhebra y Estridador Solescama",6,1},{"Costa Oscura",11,14,"Oso cardo rabioso y Volantón zancudo del bosque",5,1},{"Vallefresno",18,20,"Ciervo salvaje y Corredor Garraespectro",6,1},{"Laderas de Trabalomas",25,26,"Oso gris viejo",7,1}},o={{"Cofre macizo grande","Mazmorras de Ventormenta",25},{"Cofre macizo","Bosque del Ocaso",12}}}
t[785]={v={{"Maria Lumere","Ciudad de Ventormenta",55.9,85.6},{"Antonio Perelli","Bosque de Elwynn",78.1,73}},vh={{"Selina Weston","Claros de Tirisfal",61.8,50},{"Hula'mahi","Los Baldíos",51.4,30.2}},d={{"Maraudon",43,46,"Vapuleador Raizonda y Rondador de la Caverna",4,1},{"Teldrassil",7,9,"Pisoteador Brezomadera y Desgarrador Brezomadera",3,1}},m={{"Elixires para Filohoja","Alquimia",8}},mh={},j={"Herboristería",50},o={{"Cofre macizo grande","Mazmorras de Ventormenta",25},{"Cofre maltrecho","Durotar",8}}}
t[787]={v={{"Talaelar","Darnassus",47.5,57.5},{"Khara Aguahonda","Loch Modan",40.3,39.3}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62,39.4}},d={{"Costa Oscura",17,17,"Delmanis el Odiado",4}},o={{"Cajón de comida","Los Baldíos",18}}}
t[814]={d={{"Páramos de Poniente",11,15,"Vigía de la cosecha y Gólem de la cosecha",32,1},{"Los Humedales",20,24,"Moco negro y Babosa negra",21,1},{"Los Baldíos",15,18,"Sobrestante de Ventura y Cía.",23,1},{"Minas de la Muerte",18,19,"Artesano goblin",24,1}}}
t[818]={d={{"Sima Ígnea",13,15,"Elemental fundido y Déspota Hoja Abrasadora",9,1},{"Loch Modan",10,12,"Explorador Ratatúnel y Explorador Rompecantos",3,1}},c={{"Saco de monedas pequeño",15,"o|Arca de reliquias|Profundidades de Roca Negra"}},g={{"Minería",1,"Filón de cobre",1}}}
t[858]={v={{"Keldric Señalo","Ciudad de Ventormenta",62.8,75},{"Soolie Burbubaya","Forjaz",66.2,54.5}},vh={{"Selina Weston","Claros de Tirisfal",61.8,50},{"Lizzarik","Los Baldíos",61.8,38.3}},d={{"Loch Modan",10,16,"Chamán Rompecantos y Explorador Ratatúnel",5,1},{"Costa Oscura",12,14,"Lechúcico lunar enfurecido y Correcostas Brumagris",3,1},{"Montañas Crestagrana",19,21,"Clamamareas múrloc y Avanzado Roca Negra",2,1},{"Los Baldíos",12,18,"Retador Kolkar y Cazador Erizapúas",2,1}},m={{"Proteger la frontera","Bosque de Elwynn",10},{"En defensa de las tierras del rey","Loch Modan",15}},mh={},c={{"Valija bien sellada",18,"p||Frondavil"}},o={{"Cofre de la Alianza","Laderas de Trabalomas",100},{"Cofre maltrecho","Los Baldíos",38}}}
t[929]={v={{"Charys Yserian","Ciudad de Ventormenta",44.6,86.3},{"Bliztik","Bosque del Ocaso",18,54.4}},vh={{"Wallace el Ciego","Bosque de Argénteos",43.9,84.6},{"Jeeda","Sierra Espolón",47.6,61.6}},d={{"Vallefresno",20,24,"Sacerdotisa Colafuria y Vengador Piel de Cardo",3,1},{"Sierra Espolón",23,25,"Arpía Furia Sangrienta y Clamavientos Furia Sangrienta",4,1},{"Los Humedales",29,30,"Vinculador de almas Faucedraco y Reivindicador Faucedraco",4,1},{"Horado Rajacieno",25,27,"Geomántico Rajacieno y Sangre de Agamaggan",7,1}},m={{"Recuperación de bienes","Los Humedales",25}},mh={{"La prisa de Whuut","Orgrimmar",15},{"Elixir de agonía","Laderas de Trabalomas",28}},c={{"Valija hermética",100,"p||Los Humedales"},{"Caja de trastos maltrecha",10,"c|Avizor Escarlata|Claros de Tirisfal"}},o={{"Cofre de la Alianza","Laderas de Trabalomas",100},{"Cofre maltrecho","Los Baldíos",25}}}
t[1015]={d={{"Bosque del Ocaso",19,24,"Devastador negro joven y Lobo temible famélico",44,1},{"Vallefresno",19,28,"Corredor Garraespectro y Alfa Garraespectro",35,1},{"Castillo de Colmillo Oscuro",18,19,"Lupo esclavizante y Lupo lóbrego",36,1}}}
t[1017]={m={{"Kebab de lobo sazonado","Bosque del Ocaso",25}},mh={}}
t[1080]={d={{"Montañas Crestagrana",18,19,"Cóndor temible",34,1}}}
t[1081]={d={{"Sierra Espolón",17,20,"Escupetósigo Musgondo y Tejerred Musgondo",37,1},{"Vallefresno",20,29,"Acechador Espina Salvaje y Rondador Espina Salvaje",36,1},{"Montañas Crestagrana",15,19,"Tarántula superior y Tarántula",32,1},{"Tierras Altas de Arathi",32,36,"Trepador de las llanuras y Trepador de las llanuras gigante",53,1}}}
t[1082]={m={{"Estofado Crestagrana","Montañas Crestagrana",18}},mh={}}
t[1179]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Elly Langston","Ciudad de Ventormenta",76.5,54.3}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Posadero Morag","Orgrimmar",54.6,67.7}},d={{"Páramos de Poniente",13,14,"Bastardo Zarparrío y Despojador Defias",4,1},{"Sierra Espolón",15,19,"Maderero de Ventura y Cía. y Hechicero Tótem Siniestro",5,1},{"Bosque de Argénteos",13,19,"Acechalagos Anca Vil y Aprendiz de Dalaran",3,1},{"Sima Ígnea",13,15,"Trogg Furia Ardiente y Cultor Hoja Abrasadora",3,1}},m={{"La reliquia olvidada","Páramos de Poniente",12},{"Directo del estante","Ciudad de Ventormenta",18}},mh={},o={{"Barrica de leche","Los Baldíos",100},{"Cajón de armas","Los Baldíos",25}}}
t[1205]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Elly Langston","Ciudad de Ventormenta",76.5,54.3}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Asoran","Orgrimmar",46.1,40.9}},d={{"Montañas Crestagrana",21,25,"Renegado Roca Negra y Campeón Roca Negra",5,1},{"Vallefresno",23,27,"Desgarracortezas Sombramatorral y Guerrero Maderiza",4,1},{"Castillo de Colmillo Oscuro",20,21,"Servidor encantado y Caminalunas Colmillo Oscuro",5,1},{"Bosque del Ocaso",27,29,"Sombracechador Penumbría y Propagador de peste",4,1}},m={{"Una defensa agresiva","Vallefresno",24}},mh={},o={{"Barrica de zumo de melón","Los Humedales",100},{"Cofre de la Alianza","Laderas de Trabalomas",100}}}
t[1206]={c={{"Saco de monedas pequeño",15,"o|Arca de reliquias|Profundidades de Roca Negra"},{"Arcón de bronce ornamentado",2,"c|Muevepiedras Sombramatorral|Vallefresno"}},g={{"Minería",65,"Filón de estaño",4},{"Minería",75,"Filón de plata",2}},w={16,32}}
t[1210]={d={{"Loch Modan",18,19,"Déspota Mo'grosh y Chamán Mo'grosh",4,1},{"Cuevas de los Lamentos",19,20,"Druida del Colmillo y Arrastrapiés descarriado",3,1},{"Costa Oscura",15,22,"Guerrero Brumagris y Tiburón de arrecife",4,1}},c={{"Saco de monedas pequeño",8,"o|Arca de reliquias|Profundidades de Roca Negra"}},o={{"Cofre grande abollado","Cuevas de los Lamentos",12},{"Cofre maltrecho","Los Baldíos",0.5}},g={{"Minería",75,"Filón de plata",1},{"Minería",1,"Filón de cobre",1}}}
t[1251]={mh={{"Combate de entrenamiento","Mulgore",4}}}
t[1274]={d={{"Páramos de Poniente",14,18,"Segador de la cosecha y Vigía de la cosecha",7,1},{"Bosque del Ocaso",17,18,"Segador de la cosecha",25}}}
t[1288]={d={{"Vallefresno",20,29,"Acechador Espina Salvaje y Rondador Espina Salvaje",7,1},{"Las Mil Agujas",31,34,"Atracador escórpido y Terror escórpido",12,1},{"Los Humedales",21,22,"Acechador sanguijuela y Acechador de cuevas",10,1},{"Desolace",30,31,"Sacudidor Scorpashi",19,1}}}
t[1468]={d={{"Montañas Crestagrana",17,19,"Comecarnes múrloc y Clamamareas menor múrloc",33,1},{"Los Humedales",20,29,"Asaltante Branquiazul y Múrloc Branquiazul",31,1},{"Vallefresno",19,20,"Saltacharco Gapo Salino y Guerrero Gapo Salino",32,1},{"Páramos de Poniente",12,16,"Oráculo menor múrloc y Guerrero múrloc",18,1}}}
t[1475]={d={{"Sierra Espolón",17,20,"Escupetósigo Musgondo y Tejerred Musgondo",11,1},{"Mulgore",28,29,"Soldado del Alto Penumbroso y Tejedora del Alto Penumbroso",15,1},{"Montañas Crestagrana",15,20,"Tarántula y Tarántula superior",10,1},{"Bosque del Ocaso",18,20,"Telarácnida venenosa y Telarácnida venenosa pigmea",8,1}}}
t[1478]={v={{"Adair Gilroy","Ciudad de Ventormenta",51.8,75.1},{"Deneb Camino","Tierras Altas de Arathi",27,58.8}},vh={{"Salazar Bloch","Entrañas",77.4,39.3}},d={{"Vallefresno",23,30,"Guardia vil y Totémico Maderiza",4,1}},o={{"Cajón de armaduras","Los Baldíos",25},{"Botella semienterrada","Vega de Tuercespina",2}}}
t[1529]={d={{"Zahúrda Rajacieno",35,38,"Atracador marchito y Alma gélida",3,1}},m={{"Encontrar a Agmond","Tierras Inhóspitas",38}},mh={},c={{"Trucha cabeza de mitril hinchada",47,"p||Vega de Tuercespina"},{"Saco de monedas pequeño",15,"o|Arca de reliquias|Profundidades de Roca Negra"}},o={{"Cofre macizo grande","Monasterio Escarlata",50},{"Cofre macizo","Vega de Tuercespina",25}},g={{"Minería",125,"Depósito de hierro",2},{"Minería",155,"Filón de oro",1}}}
t[1645]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Elly Langston","Ciudad de Ventormenta",76.5,54.3}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Asoran","Orgrimmar",46.1,40.9}},d={{"Templo Sumergido",46,49,"Rondador de lo profundo y Esclavo Atal'ai",6,1},{"Tanaris",45,47,"Déspota Machacaduna y Ogro Machacaduna",5,1},{"Maraudon",42,44,"Duende venenoso y Vapuleador Raizonda",5,1},{"Feralas",42,43,"Sirena Crestafuria y Atracador Zarpaleña",4,1}},o={{"Cofre macizo","Vega de Tuercespina",44},{"Baúl abollado","La Garganta de Fuego",20}}}
t[1705]={d={{"Gnomeregan",28,31,"Argos mecanizado y Caminallamas mecanizado",3,1}},c={{"Trucha cabeza de mitril hinchada",15,"p||Vega de Tuercespina"},{"Saco de monedas pequeño",8,"o|Arca de reliquias|Profundidades de Roca Negra"}},o={{"Cofre macizo","Vega de Tuercespina",12},{"Cofre maltrecho","Costa Oscura",0.5}},g={{"Minería",125,"Depósito de hierro",2},{"Minería",65,"Filón de estaño",2}}}
t[1707]={v={{"Elaine Trias","Ciudad de Ventormenta",66.6,73.4},{"Ben Trias","Ciudad de Ventormenta",66.4,73.5}},vh={{"Tabernera Pala","Cima del Trueno",45.8,64.7},{"Tabernero Karkul","Pantano de las Penas",45.2,56.7}},d={{"Montañas de Alterac",35,39,"Espía de la Hermandad y Asesino de la Hermandad",6,1},{"Tierras Altas de Arathi",30,37,"Bandolero de la Hermandad y Merodeador de la Hermandad",7,1},{"Monasterio Escarlata",37,38,"Mirmidón Escarlata y Defensor Escarlata",6,1},{"Claros de Tirisfal",29,30,"Magiera Escarlata y Valedor Escarlata",5}},o={{"Cofre reforzado con hierro grande","Monasterio Escarlata",100},{"Cajón de comida","Los Humedales",50}}}
t[1708]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Elly Langston","Ciudad de Ventormenta",76.5,54.3}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Asoran","Orgrimmar",46.1,40.9}},d={{"Pantano de las Penas",34,38,"Resguardo de sanación V y Rondafango Perdido",21,1},{"Vega de Tuercespina",34,40,"Explorador Sangrapellejo y Guerrero Machacacráneos",4,1},{"Desolace",31,33,"Traidor Odio Feroz y Cazavientos Kolkar",3,1},{"Monasterio Escarlata",31,36,"Monje Escarlata y Espíritu sin grilletes",4,1}},o={{"Barrica de néctar dulce","Vega de Tuercespina",100},{"Cofre macizo","Vega de Tuercespina",38}}}
t[1710]={v={{"Glyx Buenamezcla","Vega de Tuercespina",28.1,78.1},{"Nandar Branson","Laderas de Trabalomas",50.9,57.1}},vh={{"Glyx Buenamezcla","Vega de Tuercespina",28.1,78.1},{"Bro'kin","Montañas de Alterac",38.2,38.9}},d={{"Pantano de las Penas",38,41,"Horror enredado y Resguardo de sanación V",11,1},{"Tierras Inhóspitas",36,39,"Cazador de las cuevas Grutacanto y Corista de Forjatiniebla",5,1},{"Montañas de Alterac",34,36,"Ogro Aplastacresta y Barton",3,1},{"Tierras Altas de Arathi",32,35,"Rebanacabezas Secacorteza y Ogro Puño de Roca",4,1}},c={{"Bolsa de mocos",40,"c|Moco devorador|Tierras de la Peste del Oeste"},{"Valija reforzada con hierro",17,"p||Montañas de Alterac"}},o={{"Cofre macizo","Vega de Tuercespina",25},{"Baúl mohoso","Pantano de las Penas",25}}}
t[2251]={d={{"Tierras Altas de Arathi",32,36,"Trepador de las llanuras y Trepador de las llanuras gigante",47,1},{"Los Humedales",21,29,"Acechador sanguijuela y Rondador de las Tierras Altas",29,1},{"Vallefresno",20,29,"Acechador Espina Salvaje y Rondador Espina Salvaje",36,1},{"Bosque del Ocaso",18,25,"Prole de viuda negra y Telarácnida venenosa pigmea",26,1}}}
t[2289]={v={{"Profesor Thaddeus Paleo","Bosque de Elwynn",41.2,70},{"Supervendedor 680","Desolace",40.5,79.3}},vh={{"Supervendedor 680","Desolace",40.5,79.3},{"Profesor Thaddeus Paleo","Bosque de Elwynn",41.2,70}},w={31,41}}
t[2313]={m={{"Las herramientas perdidas","Montañas Crestagrana",16}},mh={{"Preséntate ante Hadrec","Bosque de Argénteos",16}}}
t[2318]={j={"Desuello",1},s={{"Los Baldíos",12,15,"Estridador Solescama y Zancudo veloz de llanura",62,1},{"Costa Oscura",11,14,"Oso cardo rabioso y Oso cardo",71,1},{"Claros de Tirisfal",7,9,"Murciumbrío vampírico y Can oscuro maldito",40,1},{"Mulgore",5,8,"Lobo de pradera y Acechador de pradera",45,1}},c={{"Valija bien sellada",36,"p||Frondavil"},{"Cofre maltrecho",34,"p||Durotar"}},o={{"Cofre maltrecho","Durotar",19},{"Cajón de armaduras","Costa Oscura",13}}}
t[2319]={v={{"Lhara","Bosque de Elwynn",41.2,69.9}},j={"Desuello",100},s={{"Los Humedales",21,26,"Garrapútrea enajenado y Crocolisco joven de Los Humedales",60,1},{"Vallefresno",21,27,"Venado Necraste viejo y Oso de Vallefresno",56,1},{"Tierras Altas de Arathi",30,34,"Zancudo de las Tierras Altas y Descarnador de las Tierras Altas",65,1},{"Desolace",31,34,"Truenagarto enfurecido y Basilisco Faucegrava",45,1}},c={{"Valija hermética",50,"p||Los Humedales"},{"Valija bien sellada",18,"p||Frondavil"}},o={{"Cofre macizo grande","Monasterio Escarlata",33},{"Cofre reforzado con hierro grande","Monasterio Escarlata",6}}}
t[2320]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[2321]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[2324]={v={{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8},{"Fillius Maleje","Forjaz",38.1,73.7}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Shimra","Orgrimmar",47.9,80.3}}}
t[2325]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[2406]={w={7,20}}
t[2407]={w={7,20}}
t[2408]={w={7,20}}
t[2409]={w={12,26}}
t[2447]={v={{"Maria Lumere","Ciudad de Ventormenta",55.9,85.6}},vh={{"Selina Weston","Claros de Tirisfal",61.8,50},{"Hula'mahi","Los Baldíos",51.4,30.2}},d={{"Vallefresno",22,24,"Formadera Sombramatorral y Clamalluvias Sombramatorral",3,1},{"Maraudon",44,45,"Azotador espinoso y Enmarañador Raizonda",3,1},{"Teldrassil",9,10,"Azotador floreciente",6,1},{"Pantano de las Penas",39,41,"Horror enredado y Viejo caminalodo",3,1}},j={"Herboristería",1},c={{"Bolsa cubierta de suciedad",11,"c|Lodo verde|Tierras del Interior"},{"Bolsa babosa",1,"c|Moco del pantano ácido|Marjal Revolcafango"}},o={{"Cofre maltrecho","Durotar",10},{"Cofre grande abollado","Cuevas de los Lamentos",12}}}
t[2449]={v={{"Maria Lumere","Ciudad de Ventormenta",55.9,85.6},{"Antonio Perelli","Bosque de Elwynn",78.1,73}},vh={{"Hula'mahi","Los Baldíos",51.4,30.2},{"Jeeda","Sierra Espolón",47.6,61.6}},d={{"Vallefresno",26,27,"Desgarracortezas Sombramatorral y Anciano marchito",5,1},{"Maraudon",43,46,"Vapuleador Raizonda y Parra constrictora",3,1},{"Pantano de las Penas",38,40,"Caminalodo y Viejo caminalodo",4,1}},m={{"Elixires para Filohoja","Alquimia",8}},mh={},j={"Herboristería",15},o={{"Cofre maltrecho","Durotar",7},{"Cofre de la Alianza","Bosque de Argénteos",5}}}
t[2450]={d={{"Páramos de Poniente",11,15,"Reptador y Herborista Zarparrío",3,1},{"Tierras de la Peste del Oeste",55,56,"Behemoth en podredumbre",4}},j={"Herboristería",70},c={{"Bolsa cubierta de suciedad",11,"c|Lodo verde|Tierras del Interior"},{"Bolsa babosa",5,"c|Moco del pantano ácido|Marjal Revolcafango"}},o={{"Cofre macizo grande","Mazmorras de Ventormenta",25},{"Cofre grande abollado","Cuevas de los Lamentos",12}}}
t[2452]={d={{"Vallefresno",21,26,"Muevepiedras Sombramatorral y Déspota de la Facción Oscura",5,1},{"Páramos de Poniente",11,22,"Reptador y Zángano Defias",4}},j={"Herboristería",50},o={{"Cofre macizo","Bosque del Ocaso",12},{"Cofre maltrecho","Los Baldíos",6}}}
t[2453]={v={{"Maria Lumere","Ciudad de Ventormenta",55.9,85.6},{"Antonio Perelli","Bosque de Elwynn",78.1,73}},vh={{"Hula'mahi","Los Baldíos",51.4,30.2},{"Jeeda","Sierra Espolón",47.6,61.6}},d={{"Los Baldíos",20,20,"Huevo de trepador silítido",40},{"Tierras de la Peste del Oeste",55,56,"Behemoth en podredumbre",4}},j={"Herboristería",100},o={{"Cajón de armaduras","Los Baldíos",33},{"Cofre macizo","Bosque del Ocaso",12}}}
t[2454]={m={{"Un agravio mágico","Isla de Zephras",6},{"Un envío para Ventormenta","Bosque de Elwynn",7}},mh={}}
t[2455]={v={{"Alba Estrellaclara","Bosque de Elwynn",64.9,69.2},{"Lizzarik","Los Baldíos",61.8,38.3}},vh={{"Lizzarik","Los Baldíos",61.8,38.3}},d={{"Costa Oscura",11,13,"Grell salvaje y Lechúcico lunar",4,1},{"Loch Modan",10,12,"Alimaña Ratatúnel y Batidor Ratatúnel",2,1},{"Bosque de Argénteos",18,20,"Acechalagos Anca Vil y Zahorí de Dalaran",3,1},{"Minas de la Muerte",18,20,"Formarrasca Defias y Minero Defias",2,1}},m={{"Polvo de alabatiente","Isla de Zephras",9},{"Guardián de la Llama","Páramos de Poniente",16}},c={{"Valija bien sellada",20,"p||Frondavil"}},o={{"Cofre maltrecho","Los Baldíos",25},{"Cofre de la Alianza","Laderas de Trabalomas",25}}}
t[2456]={mh={{"Boticaria Zamah","Los Baldíos",15}}}
t[2457]={mh={{"Boticaria Zamah","Los Baldíos",15}}}
t[2458]={mh={{"Boticaria Zamah","Los Baldíos",15},{"Una fórmula mortal","Bosque de Argénteos",18}}}
t[2459]={m={{"... y la nota que encontraste","Páramos de Poniente",14}},mh={{"Boticaria Zamah","Los Baldíos",15},{"Una fórmula mortal","Bosque de Argénteos",18}}}
t[2553]={o={{"Cofre grande abollado","Cuevas de los Lamentos",12},{"Cofre maltrecho","Los Baldíos",0.5}},w={7,21}}
t[2555]={w={7,20}}
t[2575]={m={{"Artículos rojos de lino","Bosque de Elwynn",9}},mh={}}
t[2589]={d={{"Sierra Espolón",14,15,"Rufián Tótem Siniestro y Mercenario Tótem Siniestro",41,1},{"Páramos de Poniente",12,14,"Despojador Defias y Trampera Defias",36,1},{"Los Baldíos",12,14,"Retador Kolkar y Agitadora Kolkar",37,1},{"Bosque de Argénteos",13,15,"Aprendiz de Dalaran y Protector de Dalaran",35,1}},o={{"Caja fuerte oculta","Montañas de Alterac",59},{"Cofre maltrecho","Durotar",25}}}
t[2592]={d={{"Laderas de Trabalomas",20,22,"Velador de la Hermandad y Mago oscuro de la Hermandad",26,1},{"Sierra Espolón",18,20,"Deforestador de Ventura y Cía. y Maderero de Ventura y Cía.",24,1},{"Vallefresno",23,24,"Totémico Maderiza y Chamán Piel de Cardo",26,1},{"Montañas Crestagrana",20,22,"Avanzado Roca Negra y Avizor Roca Negra",21,1}},o={{"Cofre reforzado con hierro grande","Castillo de Colmillo Oscuro",50},{"Cofre oxidado","Vallefresno",25}}}
t[2594]={v={{"Roberto Pupellyverbos","Ciudad de Ventormenta",60,76.9},{"Julia Galina","Ciudad de Ventormenta",59.9,77.7}},vh={{"Posadero Morag","Orgrimmar",54.6,67.7},{"Nixxrax Vasolleno","Vega de Tuercespina",27,77.2}}}
t[2596]={v={{"Roberto Pupellyverbos","Ciudad de Ventormenta",60,76.9},{"Julia Galina","Ciudad de Ventormenta",59.9,77.7}},vh={{"Posadero Morag","Orgrimmar",54.6,67.7},{"Nixxrax Vasolleno","Vega de Tuercespina",27,77.2}}}
t[2598]={w={6,16}}
t[2601]={d={{"Los Baldíos",20,21,"Trotador zhebra",3,1}}}
t[2604]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[2605]={v={{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8},{"Jillian Peletero","Ciudad de Ventormenta",71.6,62.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[2672]={d={{"Bosque de Argénteos",10,12,"Huargo jaspeado y Huargo",80,1},{"Bosque de Elwynn",7,10,"Merodeador y Lobo grisáceo del bosque",85,1},{"Mulgore",5,8,"Acechador de pradera y Lobo de pradera",72,1},{"Claros de Tirisfal",5,8,"Can oscuro maldito y Can oscuro decrépito",69,1}}}
t[2673]={d={{"Páramos de Poniente",10,12,"Coyote y Coyote líder",40,1}}}
t[2674]={d={{"Costa Oscura",9,11,"Reptador de marea pigmeo y Reptador de arrecife joven",34,1},{"Páramos de Poniente",13,18,"Reptador de arena y Reptador de costas",37},{"Cavernas de Brazanegra",22,24,"Crustarácnido y Crustáceo mordedor",48},{"Vallefresno",19,21,"Reptador espinado y Reptador castañeteante",36,1}}}
t[2675]={d={{"Páramos de Poniente",13,18,"Reptador de costas y Reptador de arena",44},{"Costa Oscura",9,20,"Reptador de marea pigmeo y Reptador de arrecife enfurecido",37,1},{"Cavernas de Brazanegra",22,24,"Crustarácnido y Crustáceo mordedor",45},{"Vallefresno",19,21,"Reptador espinado y Reptador castañeteante",41,1}}}
t[2677]={d={{"Loch Modan",14,17,"Jabalí montés sarnoso y Jabalí montés mayor",30,1},{"Páramos de Poniente",12,15,"Dentosangre y Dentosangre joven",26,1},{"Horado Rajacieno",24,26,"Agam'ar enfurecido y Agam'ar",37,1},{"Montañas Crestagrana",16,17,"Gran dentosangre",27,1}}}
t[2678]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Erika Tate","Ciudad de Ventormenta",78.5,52.9}},vh={{"Felika","Orgrimmar",60.6,48.9},{"Xen'to","Orgrimmar",57.6,52.9}}}
t[2686]={v={{"Yanni Cuoreforte","Loch Modan",34.8,48.6},{"Tabernero Thulfram","Tierras del Interior",14.2,41.6}},vh={}}
t[2692]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Erika Tate","Ciudad de Ventormenta",78.5,52.9}},vh={{"Felika","Orgrimmar",60.6,48.9},{"Xen'to","Orgrimmar",57.6,52.9}}}
t[2697]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"Pastel de hígado de dentosangre","Páramos de Poniente",12}},mh={}}
t[2698]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},w={11,20}}
t[2699]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"Estofado Crestagrana","Montañas Crestagrana",18}},mh={}}
t[2700]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},w={11,25}}
t[2701]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"Kebab de lobo sazonado","Bosque del Ocaso",25}},mh={}}
t[2723]={v={{"Roberto Pupellyverbos","Ciudad de Ventormenta",60,76.9},{"Julia Galina","Ciudad de Ventormenta",59.9,77.7}},vh={{"Posadero Morag","Orgrimmar",54.6,67.7},{"Nixxrax Vasolleno","Vega de Tuercespina",27,77.2}},m={{"Publicidad de la bodega","Ciudad de Ventormenta",2}},mh={}}
t[2770]={d={{"Minas de la Muerte",18,19,"Artesano goblin",23,1},{"Bosque de Elwynn",5,6,"Tunelador kóbold y Nimsy",3,1},{"Loch Modan",19,20,"Trogg rabioso",4}},j={"Minería",1},o={{"Cajón de armaduras","Costa Oscura",13},{"Cofre maltrecho","Durotar",10}}}
t[2771]={d={{"Minas de la Muerte",19,20,"Formarrasca Defias",22,1},{"Las Mil Agujas",28,30,"Supervisor Gravamorro y Cavador Gravamorro",3,1}},j={"Minería",65},o={{"Cofre reforzado con hierro grande","Monasterio Escarlata",50},{"Cajón de armaduras","Los Baldíos",33}}}
t[2772]={d={{"Sierra Espolón",41,41,"Segador de la cosecha compacto",5}},j={"Minería",125},o={{"Cajón de armas","Los Baldíos",75},{"Cofre macizo","Vega de Tuercespina",40}}}
t[2775]={j={"Minería",75},o={{"Cofre maltrecho","Durotar",8},{"Cofre grande abollado","Cuevas de los Lamentos",8}},w={14,44}}
t[2776]={m={{"Encontrar a Agmond","Tierras Inhóspitas",38}},mh={},j={"Minería",155},o={{"Cofre reforzado con hierro grande","Monasterio Escarlata",6},{"Cofre macizo grande","Monasterio Escarlata",6}},w={28,58}}
t[2835]={d={{"Páramos de Poniente",11,12,"Reptador",18},{"Bosque de Elwynn",5,6,"Tunelador kóbold y Nimsy",5,1},{"Minas de la Muerte",18,19,"Artesano goblin",11,1}},j={"Minería",1},o={{"Cofre maltrecho","Durotar",9},{"Cofre de la Alianza","Bosque de Argénteos",5}}}
t[2836]={d={{"Sima Ígnea",13,15,"Elemental fundido",30,1},{"Costa Oscura",18,20,"Gólem agrietado y Behemoth de piedra",23},{"Minas de la Muerte",19,20,"Formarrasca Defias",10,1},{"Sierra Espolón",24,27,"Espíritu de piedra iracundo y Espíritu de piedra furioso",33}},j={"Minería",65},o={{"Cofre maltrecho","Los Baldíos",12},{"Cofre macizo","Bosque del Ocaso",12}}}
t[2838]={d={{"Las Mil Agujas",28,29,"Rocoso tronador",36,1},{"Montañas de Alterac",32,34,"Esclavo elemental",29,1},{"Vallefresno",29,30,"Infernal abrasador",28},{"Los Baldíos",29,30,"Infernal abrasador",28}},j={"Minería",125},o={{"Cofre macizo","Bosque del Ocaso",14},{"Cofre reforzado con hierro grande","Monasterio Escarlata",6}}}
t[2842]={m={{"El tesoro escondido del capitán Sanders","Páramos de Poniente",16}},o={{"Cofre maltrecho","Durotar",9},{"Cofre de la Alianza","Bosque de Argénteos",5}}}
t[2863]={m={{"En defensa de las tierras del rey","Loch Modan",15}},mh={{"Preséntate ante Hadrec","Bosque de Argénteos",16}}}
t[2880]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Kaita Forjahonda","Ciudad de Ventormenta",63.3,37.7}},vh={{"Sumi","Orgrimmar",82.6,24},{"Gorina","Orgrimmar",73.3,26.6}}}
t[2881]={w={12,25}}
t[2882]={w={17,30}}
t[2883]={w={17,31}}
t[2886]={d={{"Dun Morogh",5,8,"Jabalí del risco anciano y Jabalí del risco",37,1}}}
t[2888]={m={{"Costillas de jabalí a la cerveza","Cocina",7}},mh={}}
t[2889]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"Costillas de jabalí a la cerveza","Cocina",7}},mh={}}
t[2894]={v={{"Yanni Cuoreforte","Loch Modan",34.8,48.6},{"Tabernero Thulfram","Tierras del Interior",14.2,41.6}},vh={}}
t[2901]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Sumi","Orgrimmar",82.6,24}},m={{"Tesoros rocosos","Los Baldíos",14}}}
t[2924]={d={{"Loch Modan",14,15,"Dagacolmillo y Crocolisco del lago",21,1},{"Cuevas de los Lamentos",18,19,"Crocolisco descarriado",26,1},{"Vega de Tuercespina",35,38,"Crocolisco marino y Crocolisco marino mayor",17,1},{"Los Baldíos",9,11,"Crocolisco Fauzatroz",11,1}}}
t[2934]={j={"Desuello",1},s={{"Isla de Zephras",5,6,"Zancavientos y Leozarpa",73,1},{"Mulgore",1,8,"Zancudo de llanura y Acechador de pradera",76,1},{"Claros de Tirisfal",7,9,"Can oscuro maldito y Murciumbrío vampírico",60,1},{"Dun Morogh",1,8,"Conejo y Jabalí del risco anciano",81,1}}}
t[2996]={c={{"Cofre maltrecho",100,"p||Durotar"},{"Valija bien sellada",36,"p||Frondavil"}},o={{"Cofre grande abollado","Cuevas de los Lamentos",25},{"Cajón de armaduras","Costa Oscura",13}},w={11,26}}
t[2997]={c={{"Valija hermética",41,"p||Los Humedales"},{"Valija bien sellada",27,"p||Frondavil"}},o={{"Cofre macizo","Bosque del Ocaso",38},{"Cofre reforzado con hierro grande","Monasterio Escarlata",6}},w={21,36}}
t[3013]={v={{"Adair Gilroy","Ciudad de Ventormenta",51.8,75.1},{"Alba Estrellaclara","Bosque de Elwynn",64.9,69.2}},vh={{"Salazar Bloch","Entrañas",77.4,39.3},{"Profesor Thaddeus Paleo","Bosque de Elwynn",41.2,70}},d={{"Isla de Zephras",8,11,"Guardián Al'Aketh y Saqueador Al'Aketh",5,1},{"Claros de Tirisfal",9,11,"Vidente Anca Vil y Zelote mancillada",4,1},{"Mulgore",9,10,"Controlador de Ventura y Cía. y Intruso Erizapúas",3,1},{"Dun Morogh",6,9,"Aplastacráneos Comepiedras y Wendigo",1,1}}}
t[3030]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Marda Weller","Ciudad de Ventormenta",64.1,68.4}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Asoran","Orgrimmar",46.1,40.9}}}
t[3172]={d={{"Páramos de Poniente",12,15,"Dentosangre y Dentosangre joven",28,1},{"Horado Rajacieno",24,26,"Agam'ar enfurecido y Agam'ar",41,1},{"Loch Modan",10,15,"Jabalí montés sarnoso y Jabalí montés",27,1},{"Montañas Crestagrana",16,17,"Gran dentosangre",33,1}}}
t[3173]={d={{"Loch Modan",13,17,"Patriarca oso negro y Oso negro grisáceo",36,1},{"Bosque de Argénteos",11,13,"Oso grisáceo feroz y Oso grisáceo gigante",39,1},{"Costa Oscura",11,14,"Oso cardo y Oso cardo rabioso",30,1},{"Vallefresno",25,30,"Oso viejo de Vallefresno y Oso gigante de Vallefresno",22,1}}}
t[3174]={d={{"Sierra Espolón",17,20,"Escupetósigo Musgondo y Tejerred Musgondo",48,1},{"Bosque del Ocaso",19,25,"Prole de viuda negra y Telarácnida venenosa",40,1},{"Montañas Crestagrana",15,19,"Tarántula y Tarántula superior",34,1},{"Vallefresno",20,29,"Acechador Espina Salvaje y Rondador Espina Salvaje",47,1}}}
t[3182]={d={{"Los Humedales",27,29,"Rondador de las Tierras Altas y Araña de las Tierras Altas",13,1},{"Tierras Altas de Arathi",32,36,"Trepador de las llanuras y Trepador de las llanuras gigante",12,1},{"Vallefresno",20,29,"Acechador Espina Salvaje y Rondador Espina Salvaje",7,1},{"Sierra Espolón",17,20,"Tejerred Musgondo y Escupetósigo Musgondo",8,1}}}
t[3220]={m={{"Morcillas de Thelsamar","Loch Modan",11}},mh={}}
t[3240]={mh={{"Preséntate ante Hadrec","Bosque de Argénteos",16}}}
t[3355]={v={{"Maria Lumere","Ciudad de Ventormenta",55.9,85.6},{"Antonio Perelli","Bosque de Elwynn",78.1,73}},vh={{"Kixxle","Los Humedales",50.2,37.7},{"Lhara","Bosque de Elwynn",41.2,69.9}},j={"Herboristería",115},o={{"Cofre reforzado con hierro grande","Monasterio Escarlata",6},{"Cofre macizo grande","Monasterio Escarlata",6}},w={20,42}}
t[3356]={v={{"Maria Lumere","Ciudad de Ventormenta",55.9,85.6},{"Antonio Perelli","Bosque de Elwynn",78.1,73}},vh={{"Jeeda","Sierra Espolón",47.6,61.6},{"Montarr","Las Mil Agujas",45.1,50.8}},d={{"Vega de Tuercespina",32,33,"Auxiliador de Kurzen",4,1},{"Horado Rajacieno",27,27,"Sangre de Agamaggan",3}},j={"Herboristería",125},c={{"Bolsa babosa",5,"c|Moco del pantano ácido|Marjal Revolcafango"}},o={{"Cofre macizo","Bosque del Ocaso",12},{"Cofre macizo grande","Monasterio Escarlata",6}}}
t[3357]={v={{"Maria Lumere","Ciudad de Ventormenta",55.9,85.6},{"Antonio Perelli","Bosque de Elwynn",78.1,73}},vh={{"Montarr","Las Mil Agujas",45.1,50.8},{"Kixxle","Los Humedales",50.2,37.7}},d={{"Vega de Tuercespina",32,33,"Auxiliador de Kurzen",6,1},{"Zul'Farrak",43,43,"Weegli Plomofundido",67}},j={"Herboristería",150},o={{"Cofre reforzado con hierro grande","Monasterio Escarlata",50},{"Cofre macizo","Vega de Tuercespina",14}}}
t[3358]={v={{"Lhara","Bosque de Elwynn",41.2,69.9}},d={{"Vega de Tuercespina",32,35,"Tigre Sangrapellejo y Auxiliador de Kurzen",10,1},{"Maraudon",44,46,"Azotador espinoso y Parra constrictora",3,1},{"La Masacre",54,58,"Fustigador y Látigo de la Muerte",4,1},{"Pantano de las Penas",39,41,"Horror enredado y Viejo caminalodo",3,1}},j={"Herboristería",185},o={{"Cofre macizo","Vega de Tuercespina",5},{"Cofre de la Alianza","Tierras Altas de Arathi",7}}}
t[3369]={j={"Herboristería",120},w={23,40}}
t[3371]={v={{"Keldric Señalo","Ciudad de Ventormenta",62.8,75},{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3}},vh={{"Rekkul","Orgrimmar",42.1,49.5},{"Kor'geld","Orgrimmar",56,34.1}}}
t[3372]={v={{"Keldric Señalo","Ciudad de Ventormenta",62.8,75},{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3}},vh={{"Rekkul","Orgrimmar",42.1,49.5},{"Kor'geld","Orgrimmar",56,34.1}}}
t[3382]={m={{"Vientos combativos","Isla de Zephras",11}},mh={{"Una nueva Peste","Claros de Tirisfal",6}}}
t[3384]={o={{"Caja fuerte oculta","Montañas de Alterac",1}}}
t[3385]={v={{"Charys Yserian","Ciudad de Ventormenta",44.6,86.3},{"Soolie Burbubaya","Forjaz",66.2,54.5}},vh={{"Jeeda","Sierra Espolón",47.6,61.6},{"Bro'kin","Montañas de Alterac",38.2,38.9}},d={{"Vallefresno",23,27,"Guardia vil inferior y Desgarracortezas Sombramatorral",3,1},{"Los Baldíos",22,28,"Teniente qiraji Jo-rel y Acechador Crines de Acero",4,1}},mh={{"La prisa de Whuut","Orgrimmar",9}},c={{"Valija hermética",18,"p||Los Humedales"},{"Bolsa babosa",6,"c|Moco del pantano ácido|Marjal Revolcafango"}},o={{"Cofre reforzado con hierro grande","Castillo de Colmillo Oscuro",50},{"Cofre maltrecho","Los Baldíos",25}}}
t[3388]={m={{"... y la nota que encontraste","Páramos de Poniente",14}},mh={{"... y la nota que encontraste","Los Baldíos",14}}}
t[3393]={o={{"Cofre grande abollado","Cuevas de los Lamentos",12},{"Cofre maltrecho","Los Baldíos",0.5}},w={17,30}}
t[3394]={w={17,30}}
t[3395]={d={{"Tierras Altas de Arathi",37,38,"Magus de la Hermandad",3}}}
t[3396]={d={{"Vallefresno",29,30,"Infernal abrasador",3},{"Los Baldíos",29,30,"Infernal abrasador",3}}}
t[3404]={d={{"Tanaris",43,49,"Roc de fuego y Roc abrasador",40,1},{"Tierras Altas de Arathi",31,35,"Águila ratonera de meseta y Águila ratonera de meseta joven",31,1},{"Desolace",32,37,"Aguilón aterrador y Volador aterrador",38,1},{"Tierras Inhóspitas",35,41,"Águila ratonera gigante y Águila ratonera famélica",33,1}}}
t[3466]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Kaita Forjahonda","Ciudad de Ventormenta",63.3,37.7}},vh={{"Sumi","Orgrimmar",82.6,24},{"Gorina","Orgrimmar",73.3,26.6}}}
t[3471]={d={{"Bosque de Elwynn",1,1,"Lobo joven",0}}}
t[3576]={m={{"Ingredientes para la forja","Loch Modan",15}},mh={}}
t[3577]={o={{"Cofre macizo","Vega de Tuercespina",7},{"Cofre de la Alianza","Laderas de Trabalomas",7}}}
t[3608]={w={21,35}}
t[3609]={m={{"Abastecer al frente","Herrería",12}},mh={},w={6,16}}
t[3610]={d={{"Bosque de Elwynn",7,7,"Geoescultor Yip",5}}}
t[3611]={w={21,35}}
t[3612]={d={{"Horado Rajacieno",25,25,"Geomántico Rajacieno",3}}}
t[3663]={m={{"Pescado a la venta","Montañas Crestagrana",21}},mh={}}
t[3667]={d={{"Pantano de las Penas",38,42,"Sacudidor Denteserra y Crocolisco Denteserra",60,1},{"Marjal Revolcafango",37,41,"Sacudidor secorrón y Faucedaga secorrón",54,1},{"Vega de Tuercespina",35,36,"Crocolisco Quijaforte y Crocolisco marino",46,1},{"Los Humedales",21,24,"Crocolisco joven de Los Humedales y Crocolisco de Los Humedales",35,1}}}
t[3678]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"La caza de crocoliscos","Loch Modan",15}},mh={}}
t[3679]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"Morcillas de Thelsamar","Loch Modan",11}},mh={}}
t[3680]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"Pescado a la venta","Montañas Crestagrana",21}},mh={}}
t[3681]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"Deberes de aprendiz","Los Humedales",26}},mh={}}
t[3682]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={{"Nerrist","Vega de Tuercespina",32.7,29.2},{"Keena","Tierras Altas de Arathi",74.1,32.7}},m={{"La venganza de Ormer","Los Humedales",29}},mh={}}
t[3683]={v={{"Kendor Kabonka","Ciudad de Ventormenta",77.5,52.7}},vh={},m={{"Los pasteles de cangrejo oscuro","Bosque del Ocaso",20}},mh={}}
t[3685]={d={{"Los Humedales",24,28,"Tajobuche de las Tierras Altas y Colazote de las Tierras Altas",35,1},{"Tierras Altas de Arathi",30,34,"Zancudo de las Tierras Altas y Descarnador de las Tierras Altas",49,1},{"Vega de Tuercespina",33,36,"Raptor colazote y Raptor de Tuercespina",47,1}}}
t[3712]={d={{"Marjal Revolcafango",36,38,"Tortuga Fangorroca y Caparapico Fangorroca",44,1},{"Tanaris",42,50,"Planoleador y Sacudidor Quijacero",39,1},{"Las Mil Agujas",30,35,"Tortuga brillavalva y Mordedor brillavalva",21,1},{"Tierras del Interior",49,50,"Quijaforte marino",40,1}}}
t[3713]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Erika Tate","Ciudad de Ventormenta",78.5,52.9}},vh={{"Felika","Orgrimmar",60.6,48.9},{"Xen'to","Orgrimmar",57.6,52.9}}}
t[3728]={m={{"Una amenaza costosa","Laderas de Trabalomas",34}},mh={}}
t[3729]={m={{"Sopa de tortuga reconfortante","Laderas de Trabalomas",31}},mh={{"Sopa de tortuga reconfortante","Cocina",31}}}
t[3730]={d={{"Laderas de Trabalomas",22,26,"Oso gris viejo y Oso gris sañoso",42,1},{"Cuna del Invierno",55,58,"Aplastador Dentoesquirla y Dentoesquirla anciano",27,1},{"Vallefresno",21,26,"Oso de Vallefresno y Oso viejo de Vallefresno",33,1},{"Montañas de Alterac",21,26,"Oso gris viejo y Oso gris",40,1}}}
t[3731]={d={{"Laderas de Trabalomas",23,33,"León de montaña famélico y León de montaña",46,1},{"Montañas de Alterac",32,34,"León de montaña descomunal y León de montaña",57,1},{"Los Baldíos",23,60,"Humar el Señor Orgulloso y Echeyakee",29}}}
t[3734]={v={{"Ulthaan","Vallefresno",50,66.6},{"Supervendedor 680","Desolace",40.5,79.3}},vh={{"Supervendedor 680","Desolace",40.5,79.3}},mh={{"El rescate","Laderas de Trabalomas",22}}}
t[3735]={v={{"Vende-Tron 1000","Desolace",60.3,38.1}},vh={{"Zargh","Los Baldíos",52.6,29.8},{"Vende-Tron 1000","Desolace",60.3,38.1}},mh={{"Elixir de dolor","Laderas de Trabalomas",24}}}
t[3736]={m={{"Una amenaza costosa","Laderas de Trabalomas",34}},mh={}}
t[3737]={m={{"Sopa de tortuga reconfortante","Laderas de Trabalomas",31}},mh={{"Sopa de tortuga reconfortante","Cocina",31}}}
t[3770]={v={{"Tabernero Brebefuego","Forjaz",18.1,51.5},{"Sognar Barbarrisco","Forjaz",56.6,82.2}},vh={{"Olvia","Orgrimmar",44.7,70},{"Borstan","Orgrimmar",57.2,53.3}},d={{"Montañas Crestagrana",23,25,"Guerrero Pielsombra y Rastreador Roca Negra",7,1},{"Vallefresno",25,29,"Jurapenas Putredor y Jurapenas Xavian",8,1},{"Las Mil Agujas",24,26,"Cazavientos Galak y Retador Galak",6,1},{"Sierra Espolón",23,27,"Bruja de la Tormenta Furia Sangrienta y Emboscadora Furia Sangrienta",6,1}},o={{"Cofre de la Alianza","Laderas de Trabalomas",100},{"Cofre macizo","Bosque del Ocaso",38}}}
t[3818]={d={{"Vega de Tuercespina",32,35,"Tigre Sangrapellejo y Auxiliador de Kurzen",12,1},{"Pantano de las Penas",38,41,"Resguardo de sanación V y Horror enredado",7,1},{"Tierras de la Peste del Oeste",55,56,"Behemoth en podredumbre",4}},j={"Herboristería",160},c={{"Bolsa babosa",5,"c|Moco del pantano ácido|Marjal Revolcafango"},{"Bolsa cubierta de suciedad",2,"c|Lodo verde|Tierras del Interior"}},o={{"Cofre macizo","Vega de Tuercespina",6},{"Cofre de la Alianza","Tierras Altas de Arathi",7}}}
t[3819]={d={{"Maraudon",45,47,"Arrastrapiés de la Caverna y Parra constrictora",2,1},{"Cráter de Un'Goro",49,52,"Trillador Sangrepétalo y Despellejador Sangrepétalo",1,1},{"La Masacre",54,59,"Fustigador y Guardián petrificado",0.6,1},{"Tanaris",47,50,"Enraizador Cardizal y Colector de rocío Cardizal",1,1}},j={"Herboristería",195},c={{"Bolsa cubierta de suciedad",11,"c|Lodo verde|Tierras del Interior"},{"Bolsa de mocos",2,"c|Moco devorador|Tierras de la Peste del Oeste"}}}
t[3820]={d={{"Páramos de Poniente",11,12,"Reptador",5}},j={"Herboristería",85}}
t[3821]={d={{"Vega de Tuercespina",34,35,"Tigre Sangrapellejo",17},{"La Masacre",56,59,"Triturador Combadera y Guardián petrificado",3}},j={"Herboristería",170},o={{"Cofre macizo","Vega de Tuercespina",14},{"Cofre de la Alianza","Laderas de Trabalomas",5}}}
t[3825]={m={{"La fuga de Apestoso","Marjal Revolcafango",37}}}
t[3827]={v={{"Glyx Buenamezcla","Vega de Tuercespina",28.1,78.1},{"Nandar Branson","Laderas de Trabalomas",50.9,57.1}},vh={{"Glyx Buenamezcla","Vega de Tuercespina",28.1,78.1},{"Bro'kin","Montañas de Alterac",38.2,38.9}},d={{"Las Mil Agujas",27,40,"Aplastador Galak y Capitán qiraji Ka'ark",3,1},{"Tierras Altas de Arathi",30,40,"Bandolero de la Hermandad y Hechicera Espinadaga",3,1},{"Zahúrda Rajacieno",34,38,"Guerrero Astillóseo y Guerrero marchito",3,1},{"Montañas de Alterac",32,40,"Déspota de la Hermandad y Teúrgo de Dalaran",3,1}},c={{"Bolsa de mocos",20,"c|Moco devorador|Tierras de la Peste del Oeste"},{"Valija reforzada con hierro",17,"p||Montañas de Alterac"}},o={{"Cofre macizo","Vega de Tuercespina",25},{"Cofre de la Alianza","Tierras Altas de Arathi",25}}}
t[3829]={d={{"Cráter de Un'Goro",51,52,"Trepador de alquitrán",0},{"Tierras del Interior",46,47,"Médico brujo Vilrama",0},{"Frondavil",48,49,"Jardinero Muertobosque",0}}}
t[3830]={w={27,40}}
t[3831]={o={{"Cofre reforzado con hierro grande","Zahúrda Rajacieno",100},{"Cofre macizo","Vega de Tuercespina",0.5}},w={32,46}}
t[3832]={d={{"Los Humedales",32,32,"Neru",6}}}
t[3857]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Kaita Forjahonda","Ciudad de Ventormenta",63.3,37.7}},vh={{"Sumi","Orgrimmar",82.6,24},{"Gorina","Orgrimmar",73.3,26.6}},d={{"La Garganta de Fuego",45,48,"Elemental de magma y Elemental llameante",22,1},{"Frondavil",51,53,"Bestia entrópica y Horror entrópico",18,1},{"Cráter de Un'Goro",53,55,"Elemental agostador y Llamarada viviente",16,1},{"Profundidades de Roca Negra",52,56,"Destructor guardia de fuego y Guardia de fuego llameante",15,1}}}
t[3858]={mh={{"La pesca del día","Desolace",37}},j={"Minería",175},o={{"Cofre macizo","Vega de Tuercespina",7},{"Cofre de la Alianza","Tierras Altas de Arathi",7}},w={33,58}}
t[3864]={c={{"Trucha cabeza de mitril hinchada",25,"p||Vega de Tuercespina"},{"Arcón de hierro fuerte",25,"c|Moco del pantano ácido|Marjal Revolcafango"}},o={{"Fuego","Cumbre de Roca Negra",20},{"Cofre macizo","Vega de Tuercespina",0.5}},g={{"Minería",230,"Depósito de veraplata",4},{"Minería",155,"Filón de oro",1}},w={31,56}}
t[3866]={d={{"Los Humedales",27,27,"Crocolisco anciano",6,1}}}
t[3867]={w={26,41}}
t[3868]={o={{"Cofre reforzado con mitril grande","Uldaman",100},{"Cofre macizo","Vega de Tuercespina",0.5}},w={32,50}}
t[3869]={w={32,50}}
t[3870]={d={{"Horado Rajacieno",28,29,"Acólito Caramuerte",3}}}
t[3871]={w={26,39}}
t[3872]={w={26,40}}
t[3873]={w={31,46}}
t[3874]={w={32,46}}
t[3875]={w={34,53}}
t[3928]={v={{"Profesor Thaddeus Paleo","Bosque de Elwynn",41.2,70},{"Logannas","Feralas",32.7,44}},vh={{"Thultazor","Pantano de las Penas",45.8,52.8},{"Bronk","Feralas",76.1,43.3}},d={{"Los Humedales",59,60,"Horrocrusto rojo",58},{"Feralas",42,44,"Hechicera Crestafuria y Sirena Crestafuria",4,1},{"Las Tierras Devastadas",46,47,"Tosco Machacamiedo y Ogro mago Machacamiedo",5,1},{"Stratholme",56,57,"Aparición vengativa",40}},m={{"Las verdes colinas de Tuercespina","Vega de Tuercespina",40},{"Los discos de platino","Forjaz",47}},mh={{"Las verdes colinas de Tuercespina","Vega de Tuercespina",40},{"Los discos de platino","Cima del Trueno",47}},c={{"Valija reforzada con mitril",20,"p||Vega de Tuercespina"},{"Bolsa de mocos",9,"c|Moco devorador|Tierras de la Peste del Oeste"}},o={{"Cajón de suministros","Stratholme",61},{"Cofre macizo","Vega de Tuercespina",29}}}
t[4096]={d={{"Vega de Tuercespina",37,41,"Tronador de la selva y Gorila Velo de Bruma anciano",40,1},{"Feralas",42,50,"Simio Groddoc y Tronador Groddoc",20,1},{"Cráter de Un'Goro",50,51,"Gorila de Un'Goro",15,1}}}
t[4232]={j={"Desuello",100},s={{"Laderas de Trabalomas",23,26,"Oso gris viejo y León de montaña famélico",7,1},{"Los Humedales",25,28,"Garrapútrea enajenado y Tajobuche de las Tierras Altas",4,1},{"Desolace",31,34,"Basilisco Faucegrava y Truenagarto enfurecido",6,1},{"Los Baldíos",16,20,"Larva silítida y Segador Solescama",6,1}},o={{"Cofre reforzado con hierro grande","Monasterio Escarlata",6},{"Cofre macizo grande","Monasterio Escarlata",6}}}
t[4234]={v={{"Lhara","Bosque de Elwynn",41.2,69.9}},j={"Desuello",150},s={{"Marjal Revolcafango",37,41,"Sacudidor secorrón y Faucedaga secorrón",86,1},{"Claros del Río",37,39,"Crocolisco de agua dulce y Zancaalta errante",70,1},{"Tanaris",44,46,"Hiena Llagapata y Observador Cristaldermo",42,1},{"Vega de Tuercespina",37,38,"Tigresa de Tuercespina y Pantera Faucesombría",65,1}},c={{"Valija reforzada con hierro",50,"p||Montañas de Alterac"},{"Valija hermética",29,"p||Los Humedales"}},o={{"Cofre macizo","Vega de Tuercespina",10},{"Cofre de la Alianza","Laderas de Trabalomas",7}}}
t[4235]={j={"Desuello",150},s={{"Claros del Río",36,39,"Reptador de arena y Palidente maduro",7,1},{"Marjal Revolcafango",35,39,"Crocolisco secorrón jaspeado y Raptor Cienorrojo",7,1},{"Tanaris",43,45,"Colazote escórpido y Hiena Llagapata",4,1},{"Desolace",30,34,"Truenagarto enfurecido y Sacudidor Scorpashi",5,1}},o={{"Cofre macizo","Vega de Tuercespina",20},{"Cofre de la Alianza","Laderas de Trabalomas",7}}}
t[4265]={mh={{"Jinete del viento","Las Mil Agujas",29}}}
t[4289]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Jillian Peletero","Ciudad de Ventormenta",71.6,62.8}},vh={{"Tamar","Orgrimmar",63,45.5},{"Felika","Orgrimmar",60.6,48.9}}}
t[4291]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[4292]={w={12,26}}
t[4293]={w={12,26}}
t[4294]={w={17,30}}
t[4296]={w={21,35}}
t[4297]={w={21,35}}
t[4298]={w={27,40}}
t[4299]={w={26,40}}
t[4300]={w={32,46}}
t[4301]={w={33,53}}
t[4304]={v={{"Lhara","Bosque de Elwynn",41.2,69.9}},mh={{"La pesca del día","Desolace",37}},j={"Desuello",200},s={{"Tanaris",45,48,"Observador Cristaldermo y Llagapata rabiosa",64,1},{"Tierras de la Peste del Este",53,55,"Murcipeste y Cachorro de can de peste",46,1},{"Azshara",51,53,"Asaltacielo Tronatesta y Trotador Pezuñamusgo",52,1},{"Cráter de Un'Goro",48,50,"Corredor ravasaurio y Ravasaurio",76,1}},c={{"Valija reforzada con mitril",33,"p||Vega de Tuercespina"},{"Valija reforzada con hierro",30,"p||Montañas de Alterac"}},o={{"Cofre macizo","Vega de Tuercespina",14},{"Cofre de la Alianza","Tierras Altas de Arathi",5}}}
t[4305]={d={{"Tierras Inhóspitas",60,60,"Diente partido",3}},c={{"Valija hermética",50,"p||Los Humedales"},{"Valija reforzada con hierro",41,"p||Montañas de Alterac"}},o={{"Cofre de la Alianza","Tierras Altas de Arathi",7},{"Cofre macizo","Vega de Tuercespina",5}}}
t[4306]={d={{"Montañas de Alterac",34,36,"Ogro Aplastacresta y Espía de la Hermandad",34,1},{"Los Baldíos",33,34,"Guardia de batalla de Rajacieno y Tejespina de Rajacieno",29,1},{"Desolace",32,34,"Cazavientos Gelkis y Clamainferno Odio Feroz",34,1},{"Vega de Tuercespina",34,35,"Explorador Sangrapellejo y Místico Sangrapellejo",31,1}},o={{"Tumba poco profunda","Zul'Farrak",50},{"Cajón de armaduras","Los Baldíos",33}}}
t[4337]={d={{"Tierras de la Peste del Oeste",50,55,"Rondador de peste y Rondador Brumatósigo",19,1},{"La Garganta de Fuego",45,49,"Araña de lava abrasadora",17,1},{"Tierras de la Peste del Este",57,59,"Destripador de la cripta y Horror de la cripta",16,1},{"Silithus",55,59,"Arácnido de arena y Acecharrocas",15,1}}}
t[4338]={d={{"Azshara",50,51,"Chamán Fauces de Madera y Chamán Faucenegra",35},{"Frondavil",49,51,"Jurapenas Fuego de Jade y Sátiro Fuego de Jade",36,1},{"Las Tierras Devastadas",45,47,"Ogro Machacamiedo y Ogro mago Machacamiedo",36,1},{"Tanaris",46,48,"Déspota Machacaduna y Brujo Machacaduna",33,1}},mh={{"La pesca del día","Desolace",37}},o={{"Tumba poco profunda","Zul'Farrak",50},{"Cofre macizo","Vega de Tuercespina",14}}}
t[4339]={c={{"Valija reforzada con mitril",33,"p||Vega de Tuercespina"},{"Valija reforzada con hierro",17,"p||Montañas de Alterac"}},o={{"Cofre macizo grande","Cumbre de Roca Negra",17},{"Fuego","Cumbre de Roca Negra",17}},w={36,60}}
t[4340]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[4341]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[4342]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[4345]={w={12,26}}
t[4346]={w={12,26}}
t[4347]={w={17,30}}
t[4348]={w={16,30}}
t[4349]={w={17,30}}
t[4350]={w={21,36}}
t[4351]={w={27,39}}
t[4352]={w={26,40}}
t[4353]={d={{"Pantano de las Penas",40,41,"Reptador de cieno",3}}}
t[4354]={w={34,49}}
t[4355]={v={{"Micha Yance","Laderas de Trabalomas",48.9,55}},vh={{"Ghok'kah","Marjal Revolcafango",35.1,30.8}},d={{"Tierras Inhóspitas",35,36,"Perito de Forjatiniebla",0.6,1},{"Loch Modan",35,36,"Perito de Forjatiniebla",0.6,1}}}
t[4356]={w={35,53}}
t[4357]={v={{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9},{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Elizabeth Van Talen","Entrañas",75.5,74.3}}}
t[4359]={d={{"Páramos de Poniente",11,15,"Reptador y Vigía de la cosecha",7,1},{"Minas de la Muerte",18,19,"Artesano goblin y Ingeniero goblin",4,1},{"Sierra Espolón",20,21,"Constructor de Ventura y Cía.",7},{"Los Baldíos",16,19,"Manitas el Risitas y Ingeniero Giralesín",2,1}},o={{"Caja de colección de piezas","Los Baldíos",30}}}
t[4361]={v={{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9},{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Elizabeth Van Talen","Entrañas",75.5,74.3}},d={{"Páramos de Poniente",11,15,"Vigía de la cosecha y Reptador",6,1},{"Sierra Espolón",20,21,"Ingeniera de Ventura y Cía. y Constructor de Ventura y Cía.",2,1},{"Minas de la Muerte",18,19,"Artesano goblin",1,1},{"Los Baldíos",19,19,"Ingeniero Giralesín",3}},o={{"Caja de colección de piezas","Los Baldíos",30}}}
t[4363]={v={{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9},{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Elizabeth Van Talen","Entrañas",75.5,74.3}},d={{"Gnomeregan",28,33,"Nulificador X21 Arcano y Argos mecanizado",8,1},{"Páramos de Poniente",11,15,"Reptador y Vigía de la cosecha",5,1},{"Sierra Espolón",20,22,"Maquinista de Ventura y Cía. y Constructor de Ventura y Cía.",2,1},{"Minas de la Muerte",18,19,"Ingeniero goblin",0.8,1}},o={{"Caja de colección de piezas","Los Baldíos",100}}}
t[4364]={v={{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9},{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Elizabeth Van Talen","Entrañas",75.5,74.3}},d={{"Páramos de Poniente",11,12,"Reptador",30},{"Gnomeregan",31,33,"Nulificador X21 Arcano y Guardián mecanizado",7,1},{"Minas de la Muerte",18,19,"Artesano goblin y Ingeniero goblin",4,1},{"Sierra Espolón",20,21,"Constructor de Ventura y Cía. y Ingeniera de Ventura y Cía.",5,1}},o={{"Caja de colección de piezas","Los Baldíos",100}}}
t[4371]={v={{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9},{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Elizabeth Van Talen","Entrañas",75.5,74.3}},d={{"Gnomeregan",31,33,"Caminaescarcha mecanizado y Nulificador X21 Arcano",3,1},{"Sierra Espolón",23,23,"XT:9 y XT:4",1},{"Dun Morogh",26,26,"Tecnobot",1}},o={{"Caja de colección de piezas","Los Baldíos",100}}}
t[4375]={d={{"Tierras Altas de Arathi",38,39,"Asaltante Espinadaga",0},{"Tierras de la Peste del Oeste",55,56,"Paladín Escarlata",0},{"Montañas Crestagrana",23,24,"Rastreador Roca Negra",0}}}
t[4377]={d={{"Gnomeregan",31,33,"Nulificador X21 Arcano y Guardián mecanizado",7,1},{"Vega de Tuercespina",34,37,"Machacador de Ventura y Cía. y Mecánico de Ventura y Cía.",7,1},{"Sierra Espolón",21,23,"XT:9 y Maquinista de Ventura y Cía.",4,1},{"Dun Morogh",26,26,"Tecnobot",3}},o={{"Caja de colección de piezas","Los Baldíos",31}}}
t[4378]={v={{"Emprendedor Hierro Negro","Los Humedales",46.5,18.4}}}
t[4382]={v={{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9},{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Elizabeth Van Talen","Entrañas",75.5,74.3}},d={{"Gnomeregan",30,33,"Nulificador X21 Arcano y Traje de seguridad de Pacificador",2,1},{"Sierra Espolón",23,41,"Segador de la cosecha compacto y XT:9",2},{"Vega de Tuercespina",37,41,"Machacador de Ventura y Cía. y Segador de la cosecha compacto",1},{"Los Baldíos",41,41,"Segador de la cosecha compacto",2}},o={{"Caja de colección de piezas","Los Baldíos",31}}}
t[4384]={v={{"Kimberly Hiett","Montañas Crestagrana",22,45.5}},vh={}}
t[4387]={d={{"Vega de Tuercespina",34,41,"Mecánico de Ventura y Cía. y Manitas de Ventura y Cía.",1,1},{"Sierra Espolón",41,41,"Segador de la cosecha compacto",4},{"Los Baldíos",41,41,"Segador de la cosecha compacto",4}}}
t[4388]={d={{"Silithus",55,58,"Druida torturado y Zángano Colmen'Ashi",0},{"Cumbre de Roca Negra",54,55,"Ogro Magus Cumbrerroca",0},{"Azshara",42,42,"Tripulante Explorador del horizonte",0}}}
t[4389]={v={{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9},{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Elizabeth Van Talen","Entrañas",75.5,74.3}},d={{"Sierra Espolón",41,41,"Segador de la cosecha compacto",0.8},{"Vega de Tuercespina",41,41,"Segador de la cosecha compacto",0.8},{"Los Baldíos",41,41,"Segador de la cosecha compacto",0.8}}}
t[4399]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9}},vh={{"Felika","Orgrimmar",60.6,48.9},{"Sovik","Orgrimmar",75.5,25.4}}}
t[4400]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9}},vh={{"Felika","Orgrimmar",60.6,48.9},{"Sovik","Orgrimmar",75.5,25.4}}}
t[4402]={d={{"Marjal Revolcafango",41,43,"Prole abrasadora y Cría abrasadora",14,1},{"Tierras Inhóspitas",41,45,"Cría hirviente y Guardián agostado",8,1},{"Claros del Río",39,40,"Cría ceniescama",11,1},{"Los Humedales",23,26,"Cría carmesí y Cría roja",4,1}}}
t[4404]={v={{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9},{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Elizabeth Van Talen","Entrañas",75.5,74.3}}}
t[4405]={o={{"Caja de colección de piezas","Los Baldíos",33}}}
t[4406]={o={{"Caja de colección de piezas","Los Baldíos",6}}}
t[4408]={w={7,21}}
t[4409]={w={11,26}}
t[4410]={w={17,30}}
t[4411]={d={{"Gnomeregan",34,34,"Mekigeniero Termochufe",1}}}
t[4412]={w={21,36}}
t[4413]={d={{"Gnomeregan",34,34,"Mekigeniero Termochufe",1}}}
t[4414]={w={27,40}}
t[4415]={w={32,50}}
t[4416]={w={31,46}}
t[4417]={w={32,50}}
t[4457]={m={{"Alas de águila ratonera a la parrilla","Tierras Inhóspitas",40}}}
t[4461]={d={{"Marjal Revolcafango",35,38,"Segador Cienorrojo y Raptor Cienorrojo",45.79},{"Tierras Altas de Arathi",30,34,"Zancudo de las Tierras Altas y Descarnador de las Tierras Altas",39.11},{"Vega de Tuercespina",35,41,"Acechador de la selva y Raptor colazote",38.69}}}
t[4470]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Kithas","Orgrimmar",53.9,38}},m={{"Tesoros rocosos","Los Baldíos",14}}}
t[4471]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Erika Tate","Ciudad de Ventormenta",78.5,52.9}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Asoran","Orgrimmar",46.1,40.9}},m={{"Reavivar","Sierra Espolón",1},{"Tesoros rocosos","Los Baldíos",14}}}
t[4536]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Erika Tate","Ciudad de Ventormenta",78.5,52.9}},vh={{"Shan'ti","Orgrimmar",37.4,52.3},{"Felika","Orgrimmar",60.6,48.9}},d={{"Bosque de Elwynn",1,3,"Trabajador kóbold y Alimaña kóbold",13,1},{"Mulgore",3,10,"Jabaespín Erizapúas y Intruso Erizapúas",10,1},{"Durotar",7,10,"Guardia de batalla Crines de Acero y Explorador Crines de Acero",9,1},{"Claros de Tirisfal",6,7,"Granjero de Tirisfal",30,1}},m={{"Dale de beber a Gerard","Bosque de Elwynn",1}},mh={},o={{"Cajón de comida","Los Baldíos",28},{"Cofre maltrecho","Durotar",19}}}
t[4589]={d={{"Azshara",46,48,"Hipogrifo Tronatesta",35,1},{"Feralas",43,44,"Hipogrifo Plumavieja",24,1},{"Laderas de Trabalomas",40,40,"Grifo salvaje",33},{"Tierras del Interior",42,43,"Desollador Secacorteza",10,1}}}
t[4592]={v={{"Talaelar","Darnassus",47.5,57.5},{"Khara Aguahonda","Loch Modan",40.3,39.3}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62,39.4}},d={{"Los Baldíos",22,23,"Supervisor Silixiz y Oteador de Ventura y Cía.",10},{"Costa Oscura",17,20,"El Trillomajareitor 4100 y Delmanis el Odiado",15},{"Páramos de Poniente",22,24,"Zángano Defias y Avizor de torre Defias",5},{"Bosque del Ocaso",22,22,"Zángano Defias",5}},o={{"Cajón de comida","Los Baldíos",55}}}
t[4593]={v={{"Talaelar","Darnassus",47.5,57.5},{"Khara Aguahonda","Loch Modan",40.3,39.3}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62,39.4}},d={{"Costa Oscura",17,17,"Delmanis el Odiado",3}},o={{"Cajón de comida","Los Baldíos",50}}}
t[4594]={v={{"Talaelar","Darnassus",47.5,57.5},{"Khara Aguahonda","Loch Modan",40.3,39.3}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62,39.4}},o={{"Pescado de festín","Ciudad de Ventormenta",100}}}
t[4596]={m={{"Mi primera poción real","Páramos de Poniente",10}},mh={{"Corazones salvajes","Bosque de Argénteos",11},{"Mirada salvaje","Bosque de Argénteos",11}}}
t[4597]={m={{"Mi primera poción real","Páramos de Poniente",10}},mh={{"Corazones salvajes","Bosque de Argénteos",11},{"Mirada salvaje","Bosque de Argénteos",11}}}
t[4603]={v={{"Khara Aguahonda","Loch Modan",40.3,39.3},{"Kriggon Talsone","Páramos de Poniente",36.2,90.2}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62.1,39.4}},d={{"Tanaris",48,52,"Gran tiburón y Planoleador",23,1},{"Feralas",42,52,"Sirena Crestafuria y Gran tiburón",13,1},{"Marjal Revolcafango",42,47,"Tiburón coralino y Escarbador Valvafango",8},{"Tierras del Interior",49,52,"Quijaforte marino y Gran tiburón",12,1}},j={"Pesca",0},p={{"Tanaris","la costa",201,300,25},{"Azshara","la costa",201,300,25},{"Vega de Tuercespina","la costa",126,225,20},{"Tierras Altas de Arathi","la costa",126,225,20},{"Marjal Revolcafango","la costa",126,225,20},{"Pantano de las Penas","la costa",126,225,20}}}
t[4605]={v={{"Scott Carevin","Bosque del Ocaso",75.8,48.7},{"Malygen","Frondavil",62.3,25.6}},vh={{"Kor'jus","Orgrimmar",49,54.2},{"Tawny Grisette","Entrañas",65.2,49.8}},d={{"Cuevas de los Lamentos",19,20,"Latigador descarriado",25,1},{"Costa Oscura",10,13,"Altonato maldito y Altonato gemebunda",10,1},{"Bosque de Argénteos",16,18,"Siembrapestes Putrepellejo y Tosco Putrepellejo",5,1},{"Páramos de Poniente",17,18,"Excavador no-muerto y Dinamitador no-muerto",5,1}},m={{"La cueva de las setas","Costa Oscura",17}},mh={},o={{"Cofre de la Alianza","Bosque de Argénteos",12},{"Cajón de armaduras","Costa Oscura",12}}}
t[4609]={v={{"Narj Tajofondo","Tierras Altas de Arathi",45.5,47.6},{"Supervendedor 680","Desolace",40.5,79.3}},vh={{"Supervendedor 680","Desolace",40.5,79.3}},m={{"Alas de águila ratonera a la parrilla","Tierras Inhóspitas",40}}}
t[4611]={o={{"Almeja gigante","Vega de Tuercespina",100}}}
t[4623]={m={{"Piedra líquida","Tierras Inhóspitas",37}}}
t[4624]={m={{"Piedra líquida","Tierras Inhóspitas",37}}}
t[4625]={j={"Herboristería",205},c={{"Bolsa de mocos",20,"c|Moco devorador|Tierras de la Peste del Oeste"},{"Bolsa cubierta de suciedad",2,"c|Lodo verde|Tierras del Interior"}},o={{"Cofre macizo","Vega de Tuercespina",7},{"Cofre de la Alianza","Tierras Altas de Arathi",5}},w={40,59}}
t[4655]={d={{"Tierras Inhóspitas",40,40,"Comandante de Forjatiniebla",19}},o={{"Almeja gigante","Vega de Tuercespina",35}}}
t[4852]={m={{"La pesca de perlas","Tierras Inhóspitas",37}}}
t[5051]={d={{"Los Baldíos",1,1,"Rata de madriguera",13,1}}}
t[5082]={d={{"Mulgore",10,12,"Matriarca kodo y Kodo dominante",50.7},{"Los Baldíos",14,20,"Kodo de Los Baldíos perdido y Kodo de Los Baldíos",42.72}}}
t[5083]={mh={{"Bolsa de pellejo de kodo","Cima del Trueno",10}}}
t[5095]={m={{"Hora de la pesca","Ciudad de Ventormenta",7}},mh={}}
t[5116]={d={{"Tierras Altas de Arathi",34,38,"Águila ratonera de meseta y Águila ratonera de meseta anciana",30,1},{"Tierras Inhóspitas",37,41,"Águila ratonera gigante y Águila ratonera",25,1},{"Desolace",32,37,"Aguilón aterrador y Volador aterrador",9,1},{"Sierra Espolón",23,27,"Bruja de la Tormenta Furia Sangrienta y Emboscadora Furia Sangrienta",14,1}}}
t[5373]={d={{"Los Baldíos",23,23,"Oteador de Ventura y Cía.",12}}}
t[5465]={d={{"Loch Modan",10,14,"Rondadora del bosque y Rondador del risco",49,1},{"Bosque de Argénteos",12,14,"Trepador de la niebla y Acechamusgo",65,1},{"Teldrassil",7,11,"Tejemadera contaminada y Venolmillo Tejemadera",44,1},{"Durotar",5,6,"Trepador sombrarrisco y Rondador sombrarrisco",44,1}}}
t[5466]={d={{"Durotar",5,8,"Escórpido castañeteante y Escórpido acorazado",64,1}}}
t[5467]={d={{"Mulgore",10,12,"Kodo dominante y Matriarca kodo",42},{"Los Baldíos",14,20,"Kodo de Los Baldíos perdido y Kodo de Los Baldíos",37,1}}}
t[5468]={d={{"Bosque de Argénteos",14,16,"Furia de lago y Furia de arrecife",48},{"Montañas de Alterac",15,16,"Furia de lago",54},{"Costa Oscura",16,16,"Furia de costa",44},{"Los Baldíos",14,15,"Furia de fango",49}}}
t[5469]={d={{"Los Baldíos",11,13,"Zancudo veloz de llanura y Zancudo de llanura superior",36,1},{"Costa Oscura",11,16,"Volantón zancudo del bosque y Zancudo del bosque",37,1},{"Isla de Zephras",5,6,"Zancavientos",52,1}}}
t[5470]={d={{"Los Baldíos",18,21,"Morrotormenta y Tronatesta",46,1},{"Sierra Espolón",15,19,"Agitador de precipicio enfurecido y Agitador de precipicio",57},{"Cuevas de los Lamentos",21,21,"Skum",14,1}}}
t[5471]={d={{"Vallefresno",18,27,"Venado Necraste viejo y Ciervo salvaje",34,1},{"Monte Hyjal",56,58,"Venado de Hyjal y Venado de Hyjal depredador",48,1},{"Azshara",45,53,"Trotador Pezuñamusgo y Corredor Pezuñamusgo",40,1},{"Sierra Espolón",22,23,"Trotador cornamentado",27,1}}}
t[5472]={m={{"La receta de los kaldorei","Cocina",7}},mh={}}
t[5477]={m={{"Guiso de zancudo","Cocina",12}},mh={}}
t[5478]={mh={{"Estofado de ratas de madriguera","Cocina",23}}}
t[5482]={m={{"La receta de los kaldorei","Cocina",7}},mh={}}
t[5483]={vh={{"Grimtak","Durotar",51.1,42.6},{"Naluk","Claros del Río",57.9,45.8}}}
t[5484]={vh={{"Wunna Crinoscura","Mulgore",45.6,61.7}}}
t[5485]={v={{"Laird","Costa Oscura",36.8,44.3}},vh={}}
t[5486]={vh={{"Tari'qa","Los Baldíos",51.7,30}},m={{"Guiso de zancudo","Cocina",12}},mh={}}
t[5487]={mh={{"Estofado de ratas de madriguera","Cocina",23}}}
t[5488]={vh={{"Tari'qa","Los Baldíos",51.7,30}}}
t[5489]={v={{"Ulthaan","Vallefresno",50,66.6},{"Vende-Tron 1000","Desolace",60.3,38.1}},vh={{"Vende-Tron 1000","Desolace",60.3,38.1}}}
t[5498]={d={{"Páramos de Poniente",11,12,"Reptador",10},{"Los Baldíos",13,15,"Cañonera de los Mares del Sur y Degollador de los Mares del Sur",4,1}},c={{"Percebe pequeño",11,"c|Reptador espinado|Vallefresno"},{"Almeja gruesa",8,"c|Correcostas Rompeanca|Laderas de Trabalomas"}},o={{"Almeja gigante","Costa Oscura",5},{"Cofre maltrecho","Durotar",0.9}}}
t[5500]={c={{"Saco de monedas pequeño",15,"o|Arca de reliquias|Profundidades de Roca Negra"},{"Almeja gruesa",4,"c|Correcostas Rompeanca|Laderas de Trabalomas"}},w={21,55}}
t[5503]={d={{"Páramos de Poniente",11,12,"Reptador",100},{"Vallefresno",21,22,"Despellejador Brumazote y Tiburón de arrecife",4},{"Bosque de Argénteos",21,22,"Tiburón de arrecife",4}},c={{"Percebe pequeño",100,"c|Reptador espinado|Vallefresno"},{"Cerradura de prácticas",3,"o|Cofre oxidado|Vallefresno"}},o={{"Almeja gigante","Costa Oscura",100},{"Cajón de armas","Los Baldíos",50}}}
t[5504]={d={{"Montañas de Alterac",32,32,"Cascarrabias Ben",55},{"Costa Oscura",25,25,"Trillanodonte de las profundidades",4}},c={{"Almeja gruesa",96,"c|Correcostas Rompeanca|Laderas de Trabalomas"}},o={{"Almeja gigante","Cavernas de Brazanegra",100},{"Cajón de armas","Los Baldíos",50}}}
t[5526]={d={{"Azshara",42,42,"Tripulante Explorador del horizonte",0}}}
t[5528]={v={{"Kriggon Talsone","Páramos de Poniente",36.2,90.2},{"Heldan Sonmistral","Costa Oscura",37,56.4}},vh={}}
t[5543]={w={21,36}}
t[5578]={w={17,30}}
t[5635]={d={{"Sierra Espolón",25,27,"Bruja de la Tormenta Furia Sangrienta y Malapluma Furia Sangrienta",9,1},{"Las Mil Agujas",26,28,"Puma de las Agujas y Hiena Pestillejo",8,1},{"Bosque del Ocaso",23,29,"Devastador negro joven y Sombracechador Penumbría",7,1},{"Laderas de Trabalomas",23,26,"Oso gris viejo y León de montaña famélico",6,1}}}
t[5637]={d={{"Vega de Tuercespina",37,38,"Pantera Faucesombría y Tronador de la selva",6,1},{"Claros del Río",37,39,"Escupidor venerácnido y Cazadora llanagreste",11,1},{"Pantano de las Penas",36,37,"Jaguar del pantano y Hilapenas",11,1},{"Marjal Revolcafango",37,38,"Escupetósigo Colmiumbrío y Segador Cienorrojo",7,1}}}
t[5640]={v={{"Xandar Bonbarba","Loch Modan",82.5,63.4},{"Especulador Defias","Páramos de Poniente",43.5,66.8}},vh={{"Hagrus","Orgrimmar",46,45.7},{"Ranik","Los Baldíos",61.9,38.7}}}
t[5642]={v={{"Soolie Burbubaya","Forjaz",66.2,54.5},{"Ulthir","Darnassus",55.8,24.5}},vh={{"Kor'geld","Orgrimmar",56,34.1}}}
t[5643]={v={{"Ulthir","Darnassus",55.8,24.5}},vh={{"Hagrus","Orgrimmar",46,45.7}}}
t[5763]={d={{"Durotar",1,2,"Jabalí jaspeado",1,1}}}
t[5771]={v={{"Gina MacGregor","Páramos de Poniente",57.6,54},{"Valdaron","Costa Oscura",38.1,40.6}},vh={{"Mahu","Cima del Trueno",43.8,45.1},{"Andrew Hilbert","Bosque de Argénteos",43.2,40.7}},d={{"Páramos de Poniente",13,14,"Despojador Defias",1,1}}}
t[5772]={v={{"Rann Flamejes","Loch Modan",36,45.9},{"Amy Davenport","Montañas Crestagrana",24,47.3}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Millie Gregorian","Entrañas",70.6,30.1}},d={{"Páramos de Poniente",18,19,"Maga renegada Defias",2}}}
t[5773]={d={{"Costa Oscura",28,29,"Clamavacío de la Facción Oscura",2},{"Bosque del Ocaso",26,27,"Encantador Defias",0.9,1}}}
t[5774]={d={{"Los Humedales",30,31,"Demoledor Hierro Negro",3,1},{"Horado Rajacieno",28,29,"Acechador Rajacieno",3}}}
t[5775]={d={{"Montañas de Alterac",35,36,"Espía de la Hermandad",2}}}
t[5784]={d={{"Montañas Crestagrana",18,20,"Comecarnes múrloc y Explorador múrloc",19.9},{"Páramos de Poniente",15,18,"Oráculo múrloc y Guerrero múrloc",15.66},{"Bosque de Argénteos",17,19,"Acechalagos Anca Vil y Clamamareas Anca Vil",16.74}}}
t[5785]={d={{"Marjal Revolcafango",36,37,"Correcostas Ancalodo y Habitabosta Ancalodo",12.1},{"Vega de Tuercespina",35,36,"Guerrero Ancaniebla y Batidor Ancaniebla",9.89},{"Laderas de Trabalomas",29,31,"Correcostas Rompeanca y Oráculo Rompeanca",5.47}}}
t[5786]={v={{"Gina MacGregor","Páramos de Poniente",57.6,54},{"Mavralyn","Costa Oscura",37,41.2}},vh={{"Andrew Hilbert","Bosque de Argénteos",43.2,40.7}},d={{"Minas de la Muerte",19,20,"Formarrasca Defias",5,1}}}
t[5787]={v={{"Gina MacGregor","Páramos de Poniente",57.6,54},{"Mavralyn","Costa Oscura",37,41.2}},vh={{"Andrew Hilbert","Bosque de Argénteos",43.2,40.7}},d={{"Minas de la Muerte",19,20,"Pirata Defias",2}}}
t[5788]={v={{"Blixrez Cortefino","Vega de Tuercespina",28.2,77.5},{"Micha Yance","Laderas de Trabalomas",48.9,55}},vh={{"Christoph Jeffcoat","Laderas de Trabalomas",62.3,19},{"Blixrez Cortefino","Vega de Tuercespina",28.2,77.5}},d={{"Vega de Tuercespina",33,35,"Comando Kurzen",0.9,1},{"Los Humedales",30,30,"Capitán Halyndor",0.6}}}
t[5789]={v={{"Blixrez Cortefino","Vega de Tuercespina",28.2,77.5},{"Helenia Olden","Marjal Revolcafango",66.4,51.5}},vh={{"Blixrez Cortefino","Vega de Tuercespina",28.2,77.5}},d={{"Vega de Tuercespina",40,41,"Asaltante Velasangre",2,1},{"Tierras Altas de Arathi",38,39,"Marinero de cubierta Aguasnegras",2}}}
t[5956]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Kaita Forjahonda","Ciudad de Ventormenta",63.3,37.7}},vh={{"Sumi","Orgrimmar",82.6,24},{"Felika","Orgrimmar",60.6,48.9}}}
t[5972]={d={{"Castillo de Colmillo Oscuro",19,20,"Corcel nefasto",3}}}
t[5973]={v={{"Hammon Karwn","Tierras Altas de Arathi",46.5,47.4},{"Lardan","Vallefresno",34.8,49.8}},vh={{"Keena","Tierras Altas de Arathi",74.1,32.7},{"Jandia","Las Mil Agujas",46.2,51.5}}}
t[5974]={w={31,46}}
t[5996]={m={{"La venganza de Gyromast","Costa Oscura",20},{"Buceador Sagrado","Costa Oscura",20}},mh={}}
t[6037]={o={{"Cofre macizo","Vega de Tuercespina",40},{"Cofre de la Alianza","Laderas de Trabalomas",4}}}
t[6039]={v={{"Kelsey Yance","Vega de Tuercespina",28.2,74.3}}}
t[6044]={w={21,36}}
t[6045]={w={26,40}}
t[6046]={w={32,49}}
t[6047]={v={{"Krinkle Buenacero","Tanaris",51.5,28.8}}}
t[6053]={v={{"Xandar Bonbarba","Loch Modan",82.5,63.4},{"Kzixx","Bosque del Ocaso",81.8,19.8}},vh={{"Hula'mahi","Los Baldíos",51.4,30.2},{"Kzixx","Bosque del Ocaso",81.8,19.8}}}
t[6054]={v={{"Harklan Arboluna","Vallefresno",50.8,67}},vh={{"Christoph Jeffcoat","Laderas de Trabalomas",62.3,19}}}
t[6055]={v={{"Nandar Branson","Laderas de Trabalomas",50.9,57.1}},vh={{"Jeeda","Sierra Espolón",47.6,61.6}}}
t[6056]={v={{"Glyx Buenamezcla","Vega de Tuercespina",28.1,78.1},{"Drovanar Brevaforte","Tierras Altas de Arathi",46.3,47}},vh={{"Glyx Buenamezcla","Vega de Tuercespina",28.1,78.1}}}
t[6057]={v={{"Glyx Buenamezcla","Vega de Tuercespina",28.1,78.1},{"Alquimista Morterozugg","Tanaris",50.9,27}}}
t[6068]={v={{"Bliztik","Bosque del Ocaso",18,54.4}},vh={{"Bliztik","Bosque del Ocaso",18,54.4},{"Montarr","Las Mil Agujas",45.1,50.8}}}
t[6149]={v={{"Logannas","Feralas",32.7,44},{"Nina Burbuluz","Las Tierras Devastadas",66.9,18.2}},vh={{"Thultazor","Pantano de las Penas",45.8,52.8},{"Bronk","Feralas",76.1,43.3}},d={{"Tierras de la Peste del Este",54,55,"Mago maldito",24,1},{"La Garganta de Fuego",45,47,"Arqueólogo esclavizado y Esclavista Hierro Negro",4,1},{"Azshara",46,51,"Chamán Faucenegra y Abrecaminos Faucenegra",4,1},{"Stratholme",56,57,"Aparición vengativa",40}},m={{"Los discos de platino","Forjaz",47},{"Las casas de lo sagrado","Stratholme",60}},mh={{"Los discos de platino","Cima del Trueno",47},{"La receta de Cebatruenos perdida","Profundidades de Roca Negra",55}},c={{"Valija reforzada con mitril",20,"p||Vega de Tuercespina"},{"Bolsa de mocos",20,"c|Moco devorador|Tierras de la Peste del Oeste"}},o={{"Cofre macizo grande","Cumbre de Roca Negra",100},{"Cajón de suministros","Stratholme",83}}}
t[6211]={d={{"Bosque del Ocaso",26,29,"Pirófilo Puñastilla y Tejefuego Puñastilla",4,1},{"Laderas de Trabalomas",27,28,"Chamán Morrobarro",9,1}}}
t[6217]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3}},vh={{"Kithas","Orgrimmar",53.9,38},{"Felika","Orgrimmar",60.6,48.9}}}
t[6260]={v={{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8},{"Jillian Peletero","Ciudad de Ventormenta",71.6,62.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[6261]={v={{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8},{"Jillian Peletero","Ciudad de Ventormenta",71.6,62.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[6270]={v={{"Tharynn Bouden","Bosque de Elwynn",41.8,67.2},{"Valdaron","Costa Oscura",38.1,40.6}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Constanza Brisboise","Claros de Tirisfal",52.6,55.8}}}
t[6271]={w={7,20}}
t[6272]={v={{"Elynna","Darnassus",64.6,21.6},{"Draco Lindgren","Bosque de Elwynn",83.3,66.7}},vh={{"Wrahk","Los Baldíos",52.2,31.7},{"Ranik","Los Baldíos",61.9,38.7}}}
t[6274]={v={{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8},{"Gina MacGregor","Páramos de Poniente",57.6,54}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Mallen Swain","Laderas de Trabalomas",61.9,21}}}
t[6275]={v={{"Elynna","Darnassus",64.6,21.6},{"Rann Flamejes","Loch Modan",36,45.9}},vh={{"Millie Gregorian","Entrañas",70.6,30.1}}}
t[6289]={v={{"Khara Aguahonda","Loch Modan",40.3,39.3},{"Kriggon Talsone","Páramos de Poniente",36.2,90.2}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62.1,39.4}},d={{"Costa Oscura",13,19,"Vidente Brumagris y Mirmidón Escama Tormentosa",7,1},{"Páramos de Poniente",16,18,"Oráculo múrloc y Cazador múrloc",6,1},{"Montañas Crestagrana",17,20,"Clamamareas múrloc y Clamamareas menor múrloc",5,1},{"Bosque de Argénteos",12,14,"Cazamareas Anca Vil y Machacador Anca Vil",5,1}},j={"Pesca",0},p={{"Páramos de Poniente","",1,25,50},{"Los Baldíos","",1,25,50},{"Ciudad de Ventormenta","",1,25,50},{"Forjaz","",1,25,50},{"Orgrimmar","",1,25,50},{"Cima del Trueno","",1,25,50}}}
t[6290]={m={{"Hora de la pesca","Ciudad de Ventormenta",7}},mh={}}
t[6291]={j={"Pesca",0},p={{"Dun Morogh","",1,25,59},{"Bosque de Elwynn","",1,25,59},{"Teldrassil","",1,25,59},{"Mulgore","",1,25,59},{"Durotar","",1,25,59},{"Páramos de Poniente","",1,25,18}}}
t[6303]={v={{"Khara Aguahonda","Loch Modan",40.3,39.3},{"Kriggon Talsone","Páramos de Poniente",36.2,90.2}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62.1,39.4}},d={{"Claros de Tirisfal",9,11,"Habitabosta Anca Vil y Atacante Anca Vil",7,1},{"Bosque de Elwynn",9,10,"Batidor múrloc y Rondador múrloc",8,1},{"Durotar",6,7,"Pinzador makrura y Caparapiel makrura",8,1},{"Bosque del Ocaso",9,10,"Batidor múrloc y Rondador múrloc",8,1}},j={"Pesca",0},p={{"Durotar","la costa",1,25,98},{"Claros de Tirisfal","la costa",1,25,98},{"Teldrassil","Aldea Rut'theran",1,25,98},{"Los Baldíos","la costa",1,25,34},{"Páramos de Poniente","la costa",1,25,34},{"Bosque de Argénteos","la costa",1,25,34}}}
t[6308]={v={{"Khara Aguahonda","Loch Modan",40.3,39.3},{"Kriggon Talsone","Páramos de Poniente",36.2,90.2}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62.1,39.4}},d={{"Laderas de Trabalomas",29,31,"Correcostas Rompeanca y Quijaforte",6,1},{"Los Humedales",28,32,"Asaltante Branquiazul y Tiburón Martillo",9,1},{"Las Mil Agujas",30,31,"Tortuga brillavalva",15,1},{"Vallefresno",18,21,"Sacerdotisa Colafuria y Jinete de olas Colafuria",5,1}},j={"Pesca",0},p={{"Los Humedales","",51,150,63},{"Montañas Crestagrana","",51,150,63},{"Laderas de Trabalomas","",51,150,63},{"Vallefresno","",51,150,63},{"Sierra Espolón","",51,150,63},{"Bosque del Ocaso","",51,150,63}}}
t[6317]={d={{"Loch Modan",12,13,"Furia del Loch Modan",48}},j={"Pesca",0},p={{"Loch Modan","",1,25,25}}}
t[6325]={v={{"Catherine Leland","Ciudad de Ventormenta",55.1,69.8},{"Tharynn Bouden","Bosque de Elwynn",41.8,67.2}},vh={{"Lizbeth Cromwell","Entrañas",81,30.8},{"Seua Correbruma","Cima del Trueno",55.8,47}}}
t[6326]={v={{"Tansy Burbajea","Forjaz",48.2,6.5},{"Kriggon Talsone","Páramos de Poniente",36.2,90.2}},vh={{"Zansoa","Durotar",56.1,73.4},{"Martine Tramblay","Claros de Tirisfal",65.9,59.6}}}
t[6328]={v={{"Tansy Burbajea","Forjaz",48.2,6.5},{"Tharynn Bouden","Bosque de Elwynn",41.8,67.2}},vh={{"Lizbeth Cromwell","Entrañas",81,30.8},{"Naal Correbruma","Cima del Trueno",51,52.5}}}
t[6329]={v={{"Khara Aguahonda","Loch Modan",40.3,39.3}},vh={}}
t[6330]={v={{"Catherine Leland","Ciudad de Ventormenta",55.1,69.8},{"Lindea Rabonne","Laderas de Trabalomas",50,62.7}},vh={{"Ronald Burch","Entrañas",62.3,43.1},{"Naal Correbruma","Cima del Trueno",51,52.5}}}
t[6342]={v={{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3},{"Tilli Cardopelusa","Forjaz",61,44}},vh={{"Kithas","Orgrimmar",53.9,38},{"Thaddeus Webb","Entrañas",62.4,61}},w={7,20}}
t[6344]={w={12,26}}
t[6346]={vh={{"Kithas","Orgrimmar",53.9,38},{"Lilly","Bosque de Argénteos",43,50.8}},d={{"Vallefresno",19,20,"Bruja de mar Colafuria",2,1}}}
t[6347]={w={11,26}}
t[6348]={d={{"Dun Morogh",8,9,"Vidente Peloescarcha",4,1}}}
t[6349]={v={{"Tilli Cardopelusa","Forjaz",61,44}},vh={{"Kithas","Orgrimmar",53.9,38},{"Nata Caminalba","Cima del Trueno",45,38.8}}}
t[6358]={j={"Pesca",0},p={{"Los Humedales","la costa",51,150,25},{"Laderas de Trabalomas","la costa",51,150,25},{"Vallefresno","La Ensenada de Zoram",51,150,25},{"Los Baldíos","la costa",1,25,15},{"Páramos de Poniente","la costa",1,25,15},{"Bosque de Argénteos","la costa",1,25,15}},pb={"Banco de bocanegras grasos inferior","Frondavil","Páramos de Poniente","Bosque de Argénteos"}}
t[6359]={j={"Pesca",0},p={{"Los Humedales","la costa",51,150,15},{"Laderas de Trabalomas","la costa",51,150,15},{"Vallefresno","La Ensenada de Zoram",51,150,15},{"Vega de Tuercespina","la costa",126,225,12},{"Tierras Altas de Arathi","la costa",126,225,12},{"Marjal Revolcafango","la costa",126,225,12}},pb={"Banco de pargos de fuego","Vega de Tuercespina","Marjal Revolcafango","Desolace"}}
t[6361]={d={{"Costa Oscura",12,16,"Furia de costa y Trillador de Costa Oscura",13,1},{"Loch Modan",12,20,"Furia del Loch Modan y Joven trillanodonte",20},{"Bosque de Argénteos",14,16,"Furia de lago y Furia de arrecife",15},{"Durotar",14,14,"Tiburón de arena",23}},j={"Pesca",0},p={{"Los Humedales","la costa",51,150,59},{"Laderas de Trabalomas","la costa",51,150,59},{"Vallefresno","La Ensenada de Zoram",51,150,59},{"Los Baldíos","la costa",1,25,50},{"Páramos de Poniente","la costa",1,25,50},{"Bosque de Argénteos","la costa",1,25,50}}}
t[6362]={v={{"Khara Aguahonda","Loch Modan",40.3,39.3},{"Kriggon Talsone","Páramos de Poniente",36.2,90.2}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62.1,39.4}},d={{"Marjal Revolcafango",37,41,"Trillador de la oscuridad joven y Caparapico Fangorroca",15,1},{"Vega de Tuercespina",35,36,"Cazador Ancaniebla y Batidor Ancaniebla",10,1},{"Desolace",33,35,"Tenazario Golpeseco y Reptador Golpeseco",6,1},{"Tranvía Subterráneo",41,41,"Tiburón Peregrino",33}},j={"Pesca",0},p={{"Vega de Tuercespina","la costa",126,225,55},{"Tierras Altas de Arathi","la costa",126,225,55},{"Marjal Revolcafango","la costa",126,225,55},{"Pantano de las Penas","la costa",126,225,55},{"Desolace","la costa",126,225,55},{"Tanaris","la costa",201,300,10}}}
t[6365]={v={{"Catherine Leland","Ciudad de Ventormenta",55.1,69.8},{"Tansy Burbajea","Forjaz",48.2,6.5}},vh={{"Shankys","Orgrimmar",70,29.8},{"Lizbeth Cromwell","Entrañas",81,30.8}}}
t[6368]={v={{"Catherine Leland","Ciudad de Ventormenta",55.1,69.8},{"Kriggon Talsone","Páramos de Poniente",36.2,90.2}},vh={{"Shankys","Orgrimmar",70,29.8},{"Ronald Burch","Entrañas",62.3,43.1}}}
t[6369]={v={{"Tansy Burbajea","Forjaz",48.2,6.5},{"Stuart Fleming","Los Humedales",8,58.4}},vh={{"Shankys","Orgrimmar",70,29.8},{"Lizbeth Cromwell","Entrañas",81,30.8}}}
t[6375]={w={17,30}}
t[6377]={v={{"Zixil","Laderas de Trabalomas",55.4,34.7}},vh={{"Nata Caminalba","Cima del Trueno",45,38.8},{"Zixil","Laderas de Trabalomas",55.4,34.7}}}
t[6390]={w={17,31}}
t[6391]={w={17,30}}
t[6401]={v={{"Sheri Puntillas","Bosque del Ocaso",75.7,45.6}},vh={{"Mallen Swain","Laderas de Trabalomas",61.9,21}}}
t[6453]={mh={{"Reabastecimiento médico","Tierras Altas de Arathi",30}}}
t[6454]={w={21,35}}
t[6470]={s={{"Cuevas de los Lamentos",18,21,"Devastador descarriado y Colminferno descarriado",10,1},{"Los Baldíos",15,17,"Trepador descarriado y Destripador descarriado",9,1}}}
t[6471]={s={{"Cuevas de los Lamentos",18,21,"Venala descarriada y Guardián descarriado",5,1},{"Los Baldíos",15,17,"Rondador descarriado y Trepador descarriado",4,1}}}
t[6474]={v={{"Kalldan Lunavil","Los Baldíos",45.9,35.7}}}
t[6475]={v={{"Kalldan Lunavil","Los Baldíos",45.9,35.7}}}
t[6476]={m={{"Erradicación de descarriados","Cuevas de los Lamentos",21}}}
t[6522]={j={"Pesca",0},p={{"Los Baldíos","",1,25,30}},pb={"Banco de peces descarriados","Los Baldíos"}}
t[6530]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Catherine Leland","Ciudad de Ventormenta",55.1,69.8}},vh={{"Shankys","Orgrimmar",70,29.8},{"Felika","Orgrimmar",60.6,48.9}},d={{"Bosque del Ocaso",27,29,"Comesesos y Propagador de peste",23,1},{"Tierras de la Peste del Oeste",54,56,"Necrófago abrasador y Necrófago desalmado",21,1},{"Stratholme",55,58,"Cadáver destrozado y Necrófago de peste",18,1},{"Vega de Tuercespina",43,44,"Cazador Zanzil y Zombi Zanzil",25,1}}}
t[6532]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Catherine Leland","Ciudad de Ventormenta",55.1,69.8}},vh={{"Shankys","Orgrimmar",70,29.8},{"Felika","Orgrimmar",60.6,48.9}}}
t[6533]={v={{"Catherine Leland","Ciudad de Ventormenta",55.1,69.8},{"Tansy Burbajea","Forjaz",48.2,6.5}},vh={{"Shankys","Orgrimmar",70,29.8},{"Lizbeth Cromwell","Entrañas",81,30.8}}}
t[6657]={d={{"Durotar",1,2,"Jabalí jaspeado",0.22}}}
t[6661]={w={12,25}}
t[6663]={w={12,24}}
t[6672]={m={{"Receta de bomba cegadora","Ingeniería",37}}}
t[6710]={m={{"El jubón resplandor lunar","Peletería",18}},mh={}}
t[6712]={o={{"Cofre oxidado","Vallefresno",5}}}
t[6716]={d={{"Claros de Tirisfal",10,11,"Neófita Escarlata",4}}}
t[6735]={m={{"Equipar Crestagrana","Herrería",16}},mh={}}
t[6887]={v={{"Talaelar","Darnassus",47.5,57.5},{"Khara Aguahonda","Loch Modan",40.3,39.3}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Myizz Buenapieza","Vega de Tuercespina",27.5,77.1}},d={{"Costa Oscura",17,17,"Delmanis el Odiado",0.7}},o={{"Cajón de comida","Vega de Tuercespina",15}}}
t[6889]={d={{"Páramos de Poniente",10,14,"Desgarrador y Desgarrador joven",52,1},{"Mulgore",7,10,"Aguilón y Aguilón garrudo",49,1},{"Costa Oscura",12,14,"Lechúcico lunar y Lechúcico lunar enfurecido",53,1},{"Teldrassil",5,8,"Estridador estrígido y Lechuza estrígida",40,1}}}
t[6892]={v={{"Drac Corteseco","Loch Modan",35.6,49.1}},vh={{"Andrew Hilbert","Bosque de Argénteos",43.2,40.7}}}
t[7067]={d={{"Tierras Inhóspitas",37,40,"Elemental de roca y Elemental de roca inferior",8,1},{"Silithus",56,63,"Estruendor del desierto y Barón Kazum",10,1},{"Tierras Altas de Arathi",38,39,"Exiliado resonador",12,1},{"Las Estepas Ardientes",51,57,"Elemental obsidiana y Elemental obsidiano superior",11,1}}}
t[7068]={d={{"Frondavil",51,53,"Bestia entrópica y Horror entrópico",10,1},{"Profundidades de Roca Negra",52,56,"Destructor guardia de fuego y Guardia de fuego llameante",10,1},{"Cráter de Un'Goro",53,55,"Elemental agostador y Llamarada viviente",9,1},{"Tierras Altas de Arathi",38,39,"Exiliado ardiente",13,1}}}
t[7069]={d={{"Desolace",32,37,"Machacador espirálico y Caminatormentas espirálico",8,1},{"Tanaris",43,48,"Tormenta viviente y Vórtice ráfaga",17},{"Tierras Altas de Arathi",38,39,"Exiliado tronador",16,1},{"Silithus",55,57,"Agitador sirocoso",11,1}}}
t[7070]={d={{"Tierras de la Peste del Este",54,56,"Devastador de peste y Marea contagiada",11,1},{"Feralas",47,49,"Rocío del mar y Elemental de mar",9,1},{"Gnomeregan",28,29,"Horror irradiado",15},{"Tierras Altas de Arathi",38,39,"Exiliado acuoso",14,1}}}
t[7072]={d={{"Tierras Altas de Arathi",38,39,"Asaltante Espinadaga",85,1},{"Desolace",34,36,"Mirmidón Filozante y Bruja de mar Filozante",9,1},{"Laderas de Trabalomas",30,32,"Sirena Espinadaga y Cazacostas Espinadaga",6,1},{"Cavernas de Brazanegra",25,25,"Lady Sarevess",1,1}}}
t[7075]={d={{"Silithus",56,63,"Barón Kazum y Estruendor del desierto",11,1},{"Las Estepas Ardientes",51,57,"Elemental obsidiano superior y Elemental obsidiana",7,1},{"Maraudon",46,48,"Guardián Theradrim y Fragmentizo Theradrim",5,1},{"Frondavil",53,54,"Guardaespaldas Infernal y Avizor infernal",9}}}
t[7076]={d={{"Silithus",63,63,"Barón Kazum",55},{"Cráter de Un'Goro",60,61,"Guardián de piedra",11,1},{"Las Estepas Ardientes",55,57,"Elemental obsidiano superior",12,1},{"Frondavil",53,54,"Guardaespaldas Infernal y Avizor infernal",3}}}
t[7077]={d={{"Cráter de Un'Goro",53,55,"Llamarada viviente y Elemental agostador",13,1},{"Frondavil",51,53,"Bestia entrópica y Horror entrópico",10,1},{"Profundidades de Roca Negra",52,56,"Destructor guardia de fuego y Guardia de fuego llameante",7,1},{"Silithus",62,63,"Príncipe Skaldrenox y Duque de las Brasas",27}}}
t[7078]={d={{"Profundidades de Roca Negra",54,56,"Destructor guardia de fuego",21,1},{"Silithus",63,63,"Príncipe Skaldrenox",59},{"Cráter de Un'Goro",53,55,"Llamarada viviente y Elemental agostador",3,1},{"Frondavil",51,53,"Horror entrópico y Bestia entrópica",2,1}}}
t[7079]={d={{"Tierras de la Peste del Este",54,56,"Devastador de peste y Marea contagiada",18,1},{"Feralas",47,49,"Rocío del mar y Elemental de mar",7,1},{"Silithus",62,63,"Lord Skwol y Duque de las Profundidades",30},{"La Garganta de Fuego",47,49,"Salpicadura de mugre",15}}}
t[7080]={d={{"Tierras de la Peste del Este",54,58,"Marea contagiada y Monstruosidad de peste",9,1},{"Silithus",63,63,"Lord Skwol",53},{"Frondavil",53,54,"Horror tóxico",7,1},{"La Masacre",57,57,"Hidromilecio",18,1}}}
t[7081]={d={{"Tanaris",43,48,"Vórtice ráfaga y Tormenta viviente",73},{"Silithus",55,57,"Agitador sirocoso",9,1},{"Montañas de Alterac",40,40,"Ciclonio",18}}}
t[7082]={d={{"Silithus",55,63,"Agitador sirocoso y Alto mariscal Eje Torbellino",9,1}}}
t[7084]={d={{"Tierras Altas de Arathi",36,37,"Rabioso Secacorteza",3},{"Gnomeregan",32,32,"Golpeamasa 9-60",3}}}
t[7085]={w={32,46}}
t[7086]={w={31,46}}
t[7087]={v={{"Xizk Cortefino","Vega de Tuercespina",28.7,76.9}}}
t[7088]={v={{"Vizzklick","Tanaris",51,27.4},{"Hilario Zumbaguja","Claros del Río",77.3,51.4}}}
t[7089]={v={{"Brienna Brillaestrella","Feralas",89,46}},vh={{"Jun'ha","Tierras Altas de Arathi",72.7,36.5}}}
t[7090]={w={26,40}}
t[7091]={w={21,35}}
t[7092]={w={22,36}}
t[7114]={v={{"Wenna Barbasedosa","Los Humedales",25.6,25.8}},vh={{"Kireena","Desolace",51,53.5}}}
t[7191]={d={{"Gnomeregan",31,33,"Nulificador X21 Arcano y Caminaescarcha mecanizado",7,1},{"Vega de Tuercespina",37,37,"Machacador de Ventura y Cía.",12},{"Tierras Inhóspitas",41,41,"7:XT",18},{"La Garganta de Fuego",48,48,"Clonk",10}}}
t[7192]={d={{"Gnomeregan",34,34,"Mekigeniero Termochufe",0}}}
t[7280]={d={{"Bosque de Elwynn",1,1,"Lobo joven",0}}}
t[7286]={s={{"Montañas Crestagrana",17,18,"Cría de dragón Negro",33,1}}}
t[7287]={s={{"Los Humedales",24,26,"Cría carmesí y Cría perdida",9,1}}}
t[7288]={w={7,21}}
t[7289]={v={{"Clyde Ranthal","Montañas Crestagrana",83.9,70.9}},vh={},d={{"Montañas Crestagrana",15,16,"Bastardo de Crestagrana",1,1}}}
t[7290]={v={{"Wenna Barbasedosa","Los Humedales",25.6,25.8}},vh={}}
t[7360]={w={21,36}}
t[7361]={v={{"Harlown Tejeoscuro","Vallefresno",18.2,60}},vh={}}
t[7362]={v={{"Zixil","Laderas de Trabalomas",55.4,34.7}}}
t[7363]={w={21,35}}
t[7364]={w={21,35}}
t[7371]={v={{"Marda Weller","Ciudad de Ventormenta",64.1,68.4},{"Thalgus Tronapuño","Forjaz",61.5,89.4}},vh={{"Benijah Fenner","Entrañas",58.8,32.8}}}
t[7392]={s={{"Pantano de las Penas",34,36,"Cría soñadora y Cría adolescente",16,1}}}
t[7428]={s={{"Vega de Tuercespina",37,38,"Pantera Faucesombría",16,1},{"Pantano de las Penas",39,40,"Pantera sombría",23}}}
t[7449]={o={{"Cofre macizo","Vega de Tuercespina",12},{"Cofre de la Alianza","Laderas de Trabalomas",0.5}},w={26,40}}
t[7450]={w={26,40}}
t[7451]={v={{"Saenorion","Darnassus",63.7,22.3},{"Pratt McGrubben","Feralas",30.6,42.7}},vh={{"Jangdor Zanco Veloz","Feralas",74.4,42.9}}}
t[7452]={w={32,53}}
t[7453]={w={32,50}}
t[7560]={v={{"Cortallave Volopiñón","Forjaz",67.8,42.5},{"Jinky Arreglatodo","Las Mil Agujas",77.7,77.9}},vh={{"Jinky Arreglatodo","Las Mil Agujas",77.7,77.9}}}
t[7561]={v={{"Kzixx","Bosque del Ocaso",81.8,19.8},{"Zixil","Laderas de Trabalomas",55.4,34.7}},vh={{"Zixil","Laderas de Trabalomas",55.4,34.7},{"Veenix","Sierra Espolón",58.2,51.7}}}
t[7613]={v={{"Wenna Barbasedosa","Los Humedales",25.6,25.8}},vh={{"George Candarte","Laderas de Trabalomas",92,38.2}}}
t[7676]={m={{"Cuernos de Nez'ra","Pícaro",22}},mh={{"Saquear a los saqueadores","Pícaro",18}}}
t[7742]={v={{"Zan Chafadento","Montañas de Alterac",86,80}},d={{"Gnomeregan",34,34,"Mekigeniero Termochufe",1}}}
t[7909]={d={{"La Masacre",57,59,"Despojos de maná y Protector Cortezaférrea",4,1},{"Las Tierras Devastadas",61,62,"Comandante guardia apocalíptico y Señor del Terror",6},{"Maraudon",43,48,"Guardián Theradrim y Vapuleador Raizonda",3,1},{"Shen'dralas",42,43,"Protector del pilar neonato y Protector del pilar decrépito",5,1}},c={{"Trucha cabeza de mitril hinchada",10,"p||Vega de Tuercespina"},{"Bolsa cubierta de suciedad",2,"c|Lodo verde|Tierras del Interior"}},o={{"Cofre macizo","Vega de Tuercespina",5},{"Cofre macizo grande","Cumbre de Roca Negra",0.5}},g={{"Minería",230,"Depósito de veraplata",2},{"Minería",175,"Depósito de mitril",1}}}
t[7910]={d={{"Las Tierras Devastadas",60,61,"Can de maná y Comandante guardia apocalíptico",6},{"Scholomance",57,59,"Estudiante de Scholomance y Acólito de Scholomance",5,1},{"Cumbre de Roca Negra",54,59,"Brujo Escudo del Estigma y Dragauro Garra de Furia",3,1},{"La Masacre",57,59,"Antárbol petrificado y Despojos de maná",3,1}},g={{"Minería",230,"Depósito de veraplata",4},{"Minería",175,"Depósito de mitril",1}}}
t[7911]={j={"Minería",230},o={{"Cofre macizo","Vega de Tuercespina",7},{"Cofre de la Alianza","Tierras Altas de Arathi",5}},w={38,60}}
t[7912]={d={{"Tierras Inhóspitas",39,44,"Elemental de roca y Elemental de roca superior",30,1},{"Azshara",53,55,"Rompedor del risco y Tronarisco",27,1},{"Feralas",48,50,"Caminatierras y Gigante del risco",30,1},{"Maraudon",47,49,"Behemoth primario y Guardián Theradrim",26,1}},m={{"La bendición de Elune","Festival Lunar",60}},j={"Minería",175},o={{"Cofre macizo","Vega de Tuercespina",14},{"Cofre de la Alianza","Tierras Altas de Arathi",7}}}
t[7971]={o={{"Cofre macizo","Vega de Tuercespina",12},{"Cofre de la Alianza","Tierras Altas de Arathi",0.5}},w={25,55}}
t[7972]={d={{"Tierras de la Peste del Este",54,59,"Necrófago caníbal y Despellejador malsano",9,1},{"La Masacre",57,59,"Altonato en podredumbre y Altonato esquelético",8,1},{"Monte Hyjal",57,58,"Cuervero desgarracarne y Soldado olvidado",7,1},{"Tierras de la Peste del Oeste",53,56,"Necrófago abrasador y Verdugo esquelético",7,1}}}
t[7974]={c={{"Almeja de boca grande",100,"c|Sirena Látigo de Ira|Azshara"},{"Caja de trastos robusta",1,"c|Vigía del cubil Faucenegra|Azshara"}}}
t[7975]={w={36,51}}
t[7976]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4}}}
t[7978]={mh={{"Espaldares de hierro","Herrería",32}}}
t[7979]={mh={{"Almenas barbáricas","Herrería",32}}}
t[7980]={mh={{"Cuernos de frenesí","Herrería",36}}}
t[7981]={mh={{"¡Aplástalos!","Herrería",36}}}
t[7982]={mh={{"Las alegrías de los Omosh","Herrería",36}}}
t[7983]={m={{"Funde o no funde","Herrería",45}}}
t[7984]={m={{"La veraplata no es verídica","Herrería",45}}}
t[7985]={m={{"El arte de imbuir","Herrería",45}}}
t[7989]={w={42,56}}
t[7990]={w={43,56}}
t[7991]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4}}}
t[7992]={w={37,51}}
t[7993]={w={43,56}}
t[7995]={v={{"Harggan","Tierras del Interior",13.4,44.1}},vh={{"Gharash","Pantano de las Penas",45.5,51.4}}}
t[8028]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4}}}
t[8029]={w={36,51}}
t[8030]={v={{"Magnus Vespescarcha","Tierras de la Peste del Oeste",68.1,77.6}}}
t[8146]={d={{"Las Tierras Devastadas",49,60,"Matriarca hiena risitas y Hiena risitas",6},{"Cráter de Un'Goro",49,54,"Pterrordáctilo demenciado y Cazador ravasaurio",6,1},{"Valle de Alterac",50,61,"Yeti de Alterac y Lobo Gélido",9},{"Tierras de la Peste del Oeste",51,56,"Oso pardo malsano y Oso negro malsano",8,1}},o={{"Cofre macizo","Vega de Tuercespina",9},{"Cofre de la Alianza","Tierras Altas de Arathi",5}}}
t[8150]={d={{"Azshara",53,55,"Rompedor del risco y Tronarisco",23,1},{"Tierras Inhóspitas",37,44,"Elemental de roca superior y Elemental de roca inferior",22,1},{"Feralas",48,50,"Gigante del risco y Caminatierras",16,1},{"Las Estepas Ardientes",53,57,"Atracador de guerra y Elemental obsidiano superior",19,1}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[8151]={d={{"Tanaris",42,44,"Desollador Furiarena y Clamafuegos Furiarena",20,1},{"Tierras del Interior",44,47,"Sádico Secacorteza y Arrancacabelleras Vilrama",14,1},{"Vega de Tuercespina",39,40,"Lanzahachas Machacacráneos y Guerrero Machacacráneos",12,1},{"Zul'Farrak",44,45,"Médico brujo Furiarena y Bebesangre Furiarena",8,1}},o={{"Cofre del médico brujo","Zul'Farrak",11}}}
t[8152]={d={{"Tierras del Interior",49,51,"Guardia Aman'zasi Vilrama y Comealmas Vilrama",12,1},{"Templo Sumergido",48,50,"Médico brujo Atal'ai y Atal'ai sin vida",11,1},{"Pantano de las Penas",46,47,"Sacerdote Atal'ai y Atal'ai momificada",12,1},{"Vega de Tuercespina",44,44,"Médico brujo Zanzil",12,1}}}
t[8153]={d={{"Tierras del Interior",46,50,"Arrancacabelleras Vilrama y Bebesangre Vilrama",9,1},{"Vega de Tuercespina",39,40,"Guerrero Machacacráneos y Lanzahachas Machacacráneos",5,1}},j={"Herboristería",210},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[8154]={s={{"Tanaris",43,47,"Acechadunas escórpido y Colazote escórpido",37,1},{"Las Tierras Devastadas",50,51,"Aguijonero Scorpok",34,1},{"Las Estepas Ardientes",52,55,"Escórpido Venopunta y Escórpido Latimorte",20},{"Uldaman",42,43,"Escórpido del Risco Mortal",46,1}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[8165]={s={{"Azshara",51,53,"Horrocrusto azul y Tejemagia dracónico",15},{"Marjal Revolcafango",42,44,"Cría abrasadora y Horrocrusto Pirocabello",9,1},{"Cuna del Invierno",55,58,"Tejemagia de cobalto y Verminte de cobalto",13},{"Feralas",60,62,"Guardarrama Fuego de Jade y Depositario arbóreo Jademir",13}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[8167]={s={{"Tanaris",42,50,"Planoleador y Sacudidor Quijacero",58,1},{"Marjal Revolcafango",36,38,"Caparapico Fangorroca y Tortuga Fangorroca",23,1},{"Tierras del Interior",49,50,"Quijaforte marino",47,1},{"Azshara",53,54,"Rondador Corazacoral",47}}}
t[8168]={d={{"Las Tierras Devastadas",46,50,"Destripador negro y Escarbueso",70,1}}}
t[8169]={j={"Desuello",200},s={{"Tierras de la Peste del Este",53,55,"Cachorro de can de peste y Murcipeste",5,1},{"Silithus",56,58,"Despellejador Latipiedra y Tenazario Latipiedra",5,1},{"Zul'Farrak",44,46,"Escarabajo",20},{"Tanaris",45,50,"Observador Cristaldermo y Planoleador",3,1}},o={{"Cofre macizo","Vega de Tuercespina",11},{"Cofre de la Alianza","Tierras Altas de Arathi",5}}}
t[8170]={v={{"Lhara","Bosque de Elwynn",41.2,69.9}},j={"Desuello",250},s={{"Tierras de la Peste del Este",56,58,"Can de peste demenciado y Murcipeste monstruoso",78,1},{"Monte Hyjal",55,59,"Oso de Hyjal y Quimerok alientosalvaje",42,1},{"Silithus",54,58,"Escórpido Latipiedra y Despellejador Latipiedra",43,1},{"Azshara",52,54,"Trotador Pezuñamusgo y Consorte Tronatesta",55,1}},c={{"Valija reforzada con mitril",29,"p||Vega de Tuercespina"}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[8171]={j={"Desuello",250},s={{"Tierras de la Peste del Este",56,58,"Murcipeste monstruoso y Can de peste demenciado",9,1},{"Silithus",55,56,"Asediador deslizante",20},{"Azshara",50,53,"Dragauro azul y Trotador Pezuñamusgo",6,1},{"Feralas",60,62,"Depositario arbóreo Jademir y Guardarrama Fuego de Jade",15}}}
t[8173]={m={{"Las verdes colinas de Tuercespina","Vega de Tuercespina",40}}}
t[8343]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[8364]={d={{"Costa Oscura",17,17,"Delmanis el Odiado",5}},o={{"Cajón de comida","Los Humedales",15}}}
t[8365]={d={{"Los Humedales",26,26,"Tortuga de las Tierras Altas",4,1}},j={"Pesca",0},p={{"Pantano de las Penas","",126,225,58},{"Marjal Revolcafango","",126,225,58},{"Vega de Tuercespina","",126,225,58},{"Tierras Altas de Arathi","",126,225,58},{"Desolace","",126,225,58},{"Montañas de Alterac","",126,225,58}},c={{"Trucha cabeza de mitril hinchada",100,"p||Vega de Tuercespina"}}}
t[8368]={s={{"Feralas",40,48,"Dientelargo rabioso y Corredor Dientelargo",4,1},{"Las Tierras Devastadas",45,60,"Can de maná y Hiena risitas famélica",6,1},{"Tierras del Interior",47,51,"Acechador melenargenta y Lobo de asalto Vilrama",3,1},{"La Masacre",57,59,"Mastín Gordok",4,1}}}
t[8384]={w={34,53}}
t[8385]={v={{"Pratt McGrubben","Feralas",30.6,42.7}},vh={{"Jangdor Zanco Veloz","Feralas",74.4,42.9}},w={37,51}}
t[8386]={w={36,51}}
t[8387]={w={36,51}}
t[8388]={d={{"Shen'dralas",42,43,"Nómada Erizapúas y Trituracráneos Erizapúas",4,1}}}
t[8389]={d={{"Vega de Tuercespina",43,44,"Creaconjuros Mosh'Ogg",4},{"Maraudon",46,46,"Espíritu de Maraudos",4}}}
t[8390]={d={{"Zul'Farrak",44,44,"Murta Tripuriosa",4}}}
t[8395]={d={{"Tanaris",41,42,"Bandido Vagayermo",2,1}}}
t[8397]={d={{"Tanaris",41,43,"Mago oscuro Vagayermo",4,1}}}
t[8398]={d={{"Tanaris",40,41,"Ladrón Vagayermo",6,1}}}
t[8399]={d={{"Tanaris",43,44,"Pícaro Vagayermo",3,1}}}
t[8400]={d={{"Tanaris",44,45,"Asesino Vagayermo",4,1}}}
t[8401]={d={{"Tanaris",43,44,"Pícaro Vagayermo",3,1}}}
t[8402]={d={{"Tanaris",44,45,"Asesino Vagayermo",3,1}}}
t[8403]={m={{"Sobrehombros de cuero salvaje","Peletería",45}}}
t[8404]={m={{"El Jubón de cuero salvaje","Peletería",45}}}
t[8405]={m={{"Casco de cuero salvaje","Peletería",45}}}
t[8406]={m={{"Botas de cuero salvaje","Peletería",45}}}
t[8407]={m={{"Leotardos de cuero salvaje","Peletería",45}}}
t[8408]={m={{"Maestro de cuero salvaje","Peletería",45}}}
t[8409]={v={{"Nioma","Tierras del Interior",13.3,43.4}},vh={{"Jangdor Zanco Veloz","Feralas",74.4,42.9}}}
t[8766]={v={{"Elly Langston","Ciudad de Ventormenta",76.5,54.3},{"Ben Trias","Ciudad de Ventormenta",66.4,73.5}},vh={{"Posadero Morag","Orgrimmar",54.6,67.7},{"Tabernera Gryshka","Orgrimmar",54.1,68.4}},d={{"Stratholme",56,57,"Aparición vengativa y Rabioso esquelético",8,1},{"Tierras del Interior",60,62,"Guardarrama Verdantine y Depositario de árbol Verdantine",7},{"Tierras de la Peste del Oeste",55,58,"Ánima hambrienta y Acólito esquelético",5,1},{"Paso de la Muerte",58,60,"Espectro de los Lamentos y Sombra inquieta",5}},o={{"Cajón de suministros","Stratholme",94},{"Cofre macizo","Azshara",25}}}
t[8831]={j={"Herboristería",210},o={{"Fuego","Cumbre de Roca Negra",20},{"Cofre macizo","Vega de Tuercespina",7}},w={35,60}}
t[8836]={d={{"Maraudon",43,47,"Vapuleador Raizonda y Arrastrapiés de la Caverna",4,1}},j={"Herboristería",220}}
t[8838]={j={"Herboristería",230},o={{"Cofre macizo grande","Cumbre de Roca Negra",17},{"Fuego","Cumbre de Roca Negra",17}},w={43,60}}
t[8839]={j={"Herboristería",235},o={{"Cofre macizo grande","Cumbre de Roca Negra",17},{"Fuego","Cumbre de Roca Negra",17}},w={37,60}}
t[8845]={v={{"Lhara","Bosque de Elwynn",41.2,69.9}},d={{"Maraudon",45,47,"Larva vomitada y Arrastrapiés de la Caverna",4}},j={"Herboristería",245}}
t[8846]={v={{"Vi'el","Cuna del Invierno",58.9,78.4}},j={"Herboristería",250},w={38,61}}
t[8925]={v={{"Keldric Señalo","Ciudad de Ventormenta",62.8,75},{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3}},vh={{"Rekkul","Orgrimmar",42.1,49.5},{"Kor'geld","Orgrimmar",56,34.1}}}
t[8956]={d={{"Silithus",55,56,"Arácnido de arena",0},{"Tierras de la Peste del Este",57,58,"Can de peste demenciado",0},{"Cráter de Un'Goro",51,52,"Despellejador Sangrepétalo",0}}}
t[8957]={v={{"Talaelar","Darnassus",47.5,57.5},{"Khara Aguahonda","Loch Modan",40.3,39.3}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62,39.4}},o={{"Cajón de comida","Tierras de la Peste del Oeste",20}}}
t[8959]={v={{"Khara Aguahonda","Loch Modan",40.3,39.3},{"Kriggon Talsone","Páramos de Poniente",36.2,90.2}},vh={{"Kilxx","Los Baldíos",62.8,38.2},{"Tabernero Wiley","Los Baldíos",62.1,39.4}},d={{"Azshara",51,54,"Sirena Látigo de Ira y Habitabosta Arkkoran",6,1},{"Marjal Revolcafango",47,50,"Hidra Strashaz",12},{"Monte Hyjal",57,58,"Hijo de Tortolla",5,1},{"Pantano de las Penas",50,50,"Voz del pantano",3}}}
t[9030]={m={{"Componentes de Uldaman","Uldaman",42}},mh={{"Componentes de Uldaman","Uldaman",42}}}
t[9036]={d={{"Frondavil",47,48,"Oso Zarpira",0},{"Montañas de Alterac",39,40,"Belicista Aplastacresta",0},{"Profundidades de Roca Negra",50,51,"Torturador del Martillo Crepuscular",0}}}
t[9060]={d={{"Tierras Inhóspitas",41,41,"7:XT",3},{"La Garganta de Fuego",48,48,"Clonk",0.6}}}
t[9061]={d={{"Tierras Inhóspitas",41,41,"7:XT",2},{"Maraudon",50,50,"Manitas Gizlock",2,1},{"La Garganta de Fuego",48,48,"Clonk",1}}}
t[9144]={d={{"Las Tierras Devastadas",50,51,"Aguijonero Scorpok",0},{"Frondavil",47,48,"Oso Zarpira",0},{"Montañas de Alterac",39,40,"Belicista Aplastacresta",0}}}
t[9154]={d={{"Silithus",55,56,"Arácnido de arena",0},{"Frondavil",48,54,"Machacador Alabeo y Guerrero Muertobosque",0},{"Las Tierras Devastadas",52,52,"Escupetripas",0.32}}}
t[9155]={d={{"Tierras de la Peste del Este",57,58,"Can de peste demenciado",0},{"Frondavil",48,49,"Guerrero Muertobosque",0},{"La Masacre",54,55,"Antárbol Combadera",0}}}
t[9179]={d={{"Azshara",53,54,"Pinzador Arkkoran",0.02},{"Frondavil",48,53,"Traidor Fuego de Jade y Guerrero Muertobosque",0},{"Montañas de Alterac",39,40,"Belicista Aplastacresta",0}}}
t[9187]={d={{"Cuna del Invierno",57,58,"Ursa Nevada",0},{"Cumbre de Roca Negra",53,54,"Huargo del Escudo del Estigma",0}}}
t[9197]={d={{"Cráter de Un'Goro",50,52,"Trepador de alquitrán y Gorila de Un'Goro",0},{"La Masacre",54,56,"Acechasombras Mala Hierba y Antárbol Combadera",0},{"Horado Rajacieno",27,28,"Defensor de Rajacieno",0}}}
t[9206]={d={{"Las Tierras Devastadas",50,51,"Aguijonero Scorpok",0},{"Tanaris",44,45,"Filibustera de los Mares del Sur",0},{"Valle de Alterac",52,53,"Harpía veloneve",0.02}}}
t[9224]={m={{"La forja demoníaca","Cumbre de Roca Negra",60}}}
t[9260]={d={{"Tanaris",44,45,"Filibustera de los Mares del Sur y Pirata de los Mares del Sur",7,1},{"Vega de Tuercespina",41,45,"Espadachín Velasangre y Magus viejo Velasangre",7,1},{"Claros del Río",45,45,"Almirante Lamora",3,1}}}
t[9262]={g={{"Minería",175,"Depósito de mitril",1},{"Minería",245,"Filón pequeño de torio",2}}}
t[9293]={w={36,51}}
t[9294]={d={{"Tierras del Interior",42,50,"Bebesangre Vilrama y Desollador Secacorteza",2,1},{"Vega de Tuercespina",36,42,"Maestro de bestias Machacacráneos y Rebanacabezas Sangrapellejo",1,1},{"Tierras Altas de Arathi",40,40,"Zalas Secacorteza",2}}}
t[9295]={w={42,56}}
t[9296]={d={{"Tierras de la Peste del Oeste",50,52,"Despellejador esquelético y Necrófago esclavizante",0.8,1}}}
t[9297]={w={44,57}}
t[9298]={w={42,56}}
t[9300]={v={{"Nina Burbuluz","Las Tierras Devastadas",66.9,18.2}},vh={{"Rartar","Pantano de las Penas",45.4,56.9}}}
t[9301]={v={{"Maria Lumere","Ciudad de Ventormenta",55.9,85.6}},vh={{"Algernon","Entrañas",51.7,74.7}}}
t[9302]={v={{"Logannas","Feralas",32.7,44}},vh={{"Bronk","Feralas",76.1,43.3}}}
t[9303]={v={{"Alquimista Morterozugg","Tanaris",50.9,27}}}
t[9304]={v={{"Alquimista Morterozugg","Tanaris",50.9,27}}}
t[9305]={v={{"Alquimista Morterozugg","Tanaris",50.9,27}}}
t[9312]={vh={{"Javnir Nashak","Durotar",46.1,13.8}}}
t[9313]={vh={{"Javnir Nashak","Durotar",46.1,13.8}}}
t[9318]={vh={{"Javnir Nashak","Durotar",46.1,13.8}}}
t[9367]={m={{"El origen de la herrería","Herrería",40}},mh={}}
t[9832]={w={28,33}}
t[10284]={v={{"Erika Tate","Ciudad de Ventormenta",78.5,52.9},{"Emrul Riknussun","Forjaz",59.9,37.4}},vh={{"Xen'to","Orgrimmar",57.6,52.9},{"Ronald Burch","Entrañas",62.3,43.1}}}
t[10285]={d={{"Tierras de la Peste del Oeste",52,55,"Rondador de peste y Rondador carroñero",19,1},{"Tierras de la Peste del Este",57,59,"Destripador de la cripta y Horror de la cripta",22,1},{"Silithus",55,59,"Acecharrocas y Arácnido de arena",22,1},{"La Garganta de Fuego",43,47,"Araña de lava abrasadora y Araña Cristalderma",13,1}}}
t[10286]={d={{"Cráter de Un'Goro",49,52,"Despellejador Sangrepétalo y Trillador Sangrepétalo",15,1},{"Frondavil",52,53,"Vapuleador Troncoferro y Arrancamusgo Alabeo",18,1},{"La Masacre",54,54,"Fustigador",28,1},{"Tierras de la Peste del Oeste",55,57,"Behemoth en podredumbre y Horror en descomposición",14}}}
t[10290]={v={{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8},{"Jillian Peletero","Ciudad de Ventormenta",71.6,62.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[10300]={w={36,51}}
t[10301]={w={36,51}}
t[10302]={w={37,51}}
t[10308]={v={{"Profesor Thaddeus Paleo","Bosque de Elwynn",41.2,70}},d={{"Tierras de la Peste del Este",57,58,"Vigía sin ojos",4,1},{"Marjal Revolcafango",59,61,"Guardia serpiente Strashaz",4}},o={{"Cajón de suministros","Stratholme",6}}}
t[10311]={v={{"Elynna","Darnassus",64.6,21.6}},vh={{"Mahu","Cima del Trueno",43.8,45.1}}}
t[10312]={w={37,51}}
t[10314]={v={{"Proveedor Eric","Forjaz",43.4,29.3}},vh={{"Borya","Orgrimmar",63.1,51.5}}}
t[10315]={w={42,56}}
t[10316]={w={16,30}}
t[10317]={v={{"Proveedor Eric","Forjaz",43.4,29.3}},vh={{"Borya","Orgrimmar",63.1,51.5}}}
t[10318]={v={{"Blandengue Crosby","Vega de Tuercespina",27,82.5}}}
t[10320]={w={42,56}}
t[10321]={v={{"Proveedor Eric","Forjaz",43.4,29.3}},vh={{"Millie Gregorian","Entrañas",70.6,30.1}}}
t[10323]={v={{"Proveedor Eric","Forjaz",43.4,29.3}},vh={{"Millie Gregorian","Entrañas",70.6,30.1}}}
t[10325]={v={{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Mahu","Cima del Trueno",43.8,45.1}}}
t[10326]={v={{"Proveedor Eric","Forjaz",43.4,29.3}},vh={{"Millie Gregorian","Entrañas",70.6,30.1}}}
t[10424]={w={21,36}}
t[10463]={m={{"El Mercado Negro","Sastrería",50}}}
t[10505]={d={{"Tierras Inhóspitas",41,41,"7:XT",9},{"La Garganta de Fuego",48,48,"Clonk",6}}}
t[10561]={d={{"Tierras Inhóspitas",41,41,"7:XT",12},{"La Garganta de Fuego",48,48,"Clonk",4}}}
t[10592]={d={{"Silithus",55,56,"Arácnido de arena",0},{"Stratholme",55,58,"Guardián esquelético y Conjurador carmesí",0},{"Tanaris",44,45,"Filibustera de los Mares del Sur",0}}}
t[10601]={w={27,40}}
t[10602]={v={{"Knaz Flamerrada","Vega de Tuercespina",51,35.2},{"Yuka Llavenrosca","Las Estepas Ardientes",66.1,21.9}}}
t[10603]={w={37,51}}
t[10604]={w={37,51}}
t[10605]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4}}}
t[10606]={w={36,51}}
t[10607]={v={{"Jubie Cacharretio","Azshara",45.3,91}}}
t[10608]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4}}}
t[10609]={v={{"Rupo Retramuelle","Tierras del Interior",34.3,37.8}}}
t[10620]={j={"Minería",245},w={48,60}}
t[10647]={v={{"Adair Gilroy","Ciudad de Ventormenta",51.8,75.1},{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Salazar Bloch","Entrañas",77.4,39.3}}}
t[10648]={v={{"Adair Gilroy","Ciudad de Ventormenta",51.8,75.1},{"Billibub Volopiñón","Ciudad de Ventormenta",62.4,29.9}},vh={{"Sovik","Orgrimmar",75.5,25.4},{"Salazar Bloch","Entrañas",77.4,39.3}}}
t[10728]={v={{"Narkk","Vega de Tuercespina",28.1,74.4}}}
t[10858]={v={{"Jannos Dolocerado","Tierras Altas de Arathi",46,47.7},{"Jazzrik","Tierras Inhóspitas",42.5,52.5}},vh={{"Muuran","Desolace",55.6,56.5},{"Jazzrik","Tierras Inhóspitas",42.5,52.5}}}
t[10938]={v={{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3},{"Tilli Cardopelusa","Forjaz",61,44}},vh={{"Kithas","Orgrimmar",53.9,38},{"Thaddeus Webb","Entrañas",62.4,61}},x={{"armas y armaduras",2,10,15,80,0}}}
t[10939]={x={{"armas y armaduras",2,16,20,75,0}}}
t[10940]={v={{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3},{"Tilli Cardopelusa","Forjaz",61,44}},vh={{"Kithas","Orgrimmar",53.9,38},{"Thaddeus Webb","Entrañas",62.4,61}},x={{"armaduras",2,5,25,80,0}}}
t[10978]={x={{"armas y armaduras",3,20,25,100,0}}}
t[10998]={x={{"armas y armaduras",2,21,25,75,0}}}
t[11038]={w={17,30}}
t[11039]={v={{"Dalria","Vallefresno",35.1,52.1}},vh={{"Kulwia","Sierra Espolón",45.4,59.3}},w={17,30}}
t[11081]={w={17,30}}
t[11082]={x={{"armas y armaduras",2,26,30,75,0}}}
t[11083]={x={{"armaduras",2,26,35,75,0}}}
t[11084]={x={{"armas y armaduras",3,26,30,100,0}}}
t[11098]={w={22,36}}
t[11101]={v={{"Dalria","Vallefresno",35.1,52.1}},vh={{"Kulwia","Sierra Espolón",45.4,59.3}}}
t[11134]={x={{"armas y armaduras",2,31,35,75,0}}}
t[11135]={x={{"armas y armaduras",2,36,40,75,0}}}
t[11137]={x={{"armaduras",2,36,45,75,0}}}
t[11138]={x={{"armas y armaduras",3,31,35,100,0}}}
t[11139]={x={{"armas y armaduras",3,36,40,100,0}}}
t[11150]={d={{"Los Humedales",28,30,"Tunelador Hierro Negro y Saboteador Hierro Negro",3,1}}}
t[11151]={d={{"Vallefresno",26,28,"Anciano marchito y Anciano enloquecido",2},{"Sierra Espolón",25,28,"Anciano carbonizado y Anciano ennegrecido",3}}}
t[11152]={d={{"Laderas de Trabalomas",28,32,"Habitabosta Rompeanca y Cazamareas Rompeanca",3,1}}}
t[11163]={v={{"Micha Yance","Laderas de Trabalomas",48.9,55}},vh={{"Keena","Tierras Altas de Arathi",74.1,32.7}}}
t[11164]={d={{"Costa Oscura",20,21,"Guerrero Escama Tormentosa",10,1},{"Desolace",34,35,"Azotador Scorpashi",3,1}}}
t[11165]={w={26,40}}
t[11166]={d={{"Tierras Altas de Arathi",34,37,"Rebanacabezas Secacorteza y Rabioso Secacorteza",1,1}}}
t[11167]={w={31,46}}
t[11168]={w={32,50}}
t[11174]={x={{"armas y armaduras",2,41,45,75,0}}}
t[11175]={x={{"armas y armaduras",2,46,50,75,0}}}
t[11176]={x={{"armaduras",2,46,55,75,0}}}
t[11177]={x={{"armas y armaduras",3,41,45,100,0}}}
t[11178]={x={{"armas y armaduras",3,46,50,100,0}}}
t[11184]={o={{"Cristal de poder azul","Cráter de Un'Goro",100}}}
t[11185]={o={{"Cristal de poder verde","Cráter de Un'Goro",100}}}
t[11186]={o={{"Cristal de poder rojo","Cráter de Un'Goro",100}}}
t[11188]={d={{"Cráter de Un'Goro",57,57,"Gruff",0.6}},o={{"Cristal de poder amarillo","Cráter de Un'Goro",100}}}
t[11202]={w={37,51}}
t[11203]={d={{"Vega de Tuercespina",40,41,"Cantero de Ventura y Cía.",3,1}}}
t[11204]={d={{"Montañas de Alterac",37,38,"Mago Aplastacresta",3}}}
t[11205]={d={{"Pantano de las Penas",38,41,"Caminalodo y Horror enredado",2,1}}}
t[11206]={d={{"Tanaris",44,45,"Asesino Vagayermo",1,1},{"Montañas de Alterac",38,39,"Asesino de la Hermandad",0.5,1}}}
t[11208]={w={42,56}}
t[11223]={v={{"Mythrin'dir","Darnassus",61,17.7}},vh={{"Banalash","Pantano de las Penas",44.8,56.6}}}
t[11224]={w={44,57}}
t[11225]={d={{"La Garganta de Fuego",47,47,"Arqueólogo esclavizado",8},{"Desolace",41,42,"Gusano de piedra",3}}}
t[11226]={w={45,62}}
t[11291]={v={{"Thurman Mullby","Ciudad de Ventormenta",64.8,72.2},{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3}},vh={{"Trak'gen","Orgrimmar",48.1,80.5},{"Kithas","Orgrimmar",53.9,38}}}
t[11370]={d={{"Profundidades de Roca Negra",53,55,"Constructo Belisario y Gólem Furiatracador",21,1}},j={"Minería",230}}
t[11382]={g={{"Minería",230,"Depósito de hierro negro",0.5}}}
t[11610]={d={{"Profundidades de Roca Negra",54,54,"Grisez",100}}}
t[11611]={d={{"Profundidades de Roca Negra",48,52,"Parroquiano beodo",5}}}
t[11614]={o={{"Diseños de herrería","Profundidades de Roca Negra",39}}}
t[11615]={o={{"Diseños de herrería","Profundidades de Roca Negra",18}}}
t[11754]={d={{"Profundidades de Roca Negra",48,55,"Herrero arcano de la Forja Maldita y Parroquiano lúgubre",1,1},{"La Garganta de Fuego",48,49,"Sobrestante Yunque Colérico",0.9,1},{"Las Estepas Ardientes",48,50,"Sobrestante Yunque Colérico y El Behemoth",1,1}},g={{"Minería",230,"Depósito de hierro negro",0.4}}}
t[11813]={d={{"Profundidades de Roca Negra",51,51,"Lord Roccor",20,1}}}
t[11827]={d={{"Gnomeregan",32,32,"Golpeamasa 9-60",1}}}
t[11828]={d={{"Gnomeregan",34,34,"Mekigeniero Termochufe",8}}}
t[12037]={d={{"Tanaris",44,47,"Hiena Llagapata y Acechadunas escórpido",46,1},{"Las Estepas Ardientes",52,55,"Escórpido Venopunta y Escórpido Latimorte",59,1},{"Silithus",56,58,"Despellejador Latipiedra y Tenazario Latipiedra",46,1},{"Desolace",30,33,"Aguilón aterrador y Sacudidor Scorpashi",33,1}}}
t[12162]={v={{"Kaita Forjahonda","Ciudad de Ventormenta",63.3,37.7},{"Jutak","Vega de Tuercespina",27.5,77.5}},vh={{"Sumi","Orgrimmar",82.6,24},{"Jutak","Vega de Tuercespina",27.5,77.5}}}
t[12163]={v={{"Zarena Cromvento","Vega de Tuercespina",28.3,75.5}}}
t[12164]={v={{"Jaquilina Dramet","Vega de Tuercespina",35.8,10.7}},vh={{"Vharr","Vega de Tuercespina",32.4,27.9},{"Jaquilina Dramet","Vega de Tuercespina",35.8,10.7}}}
t[12184]={d={{"Cráter de Un'Goro",48,50,"Ravasaurio y Corredor ravasaurio",45,1},{"Marjal Revolcafango",35,38,"Segador Cienorrojo y Raptor Cienorrojo",41,1},{"Vega de Tuercespina",35,41,"Acechador de la selva y Raptor colazote",43,1},{"Tierras Altas de Arathi",30,34,"Zancudo de las Tierras Altas y Descarnador de las Tierras Altas",32,1}}}
t[12202]={d={{"Vega de Tuercespina",32,38,"Tigresa de Tuercespina y Tigre de Tuercespina",58,1},{"Tierras Inhóspitas",36,39,"Cazadora de la cresta y Acechador de la cresta",43,1},{"Cuna del Invierno",58,60,"Acechador sable de hielo y Cazadora sable de hielo",40,1},{"Shen'dralas",41,43,"Merodeador",12}}}
t[12203]={d={{"Tierras del Interior",43,48,"Acechador melenargenta y Lobo melenargenta",53,1},{"Tierras de la Peste del Este",53,58,"Cachorro de can de peste y Can de peste demenciado",48,1},{"Tierras Inhóspitas",37,40,"Coyote del risco mayor y Coyote del risco feral",46,1},{"Frondavil",47,50,"Lobo Zarpayel y Carroñero Zarpayel",45,1}}}
t[12204]={d={{"Desolace",34,36,"Kodo moribundo y Kodo envejecido",41,1}}}
t[12205]={d={{"Tierras de la Peste del Oeste",52,55,"Rondador de peste y Rondador carroñero",52,1},{"La Garganta de Fuego",45,49,"Araña de lava abrasadora",54,1},{"Marjal Revolcafango",37,39,"Escupetósigo Colmiumbrío y Trepador Colmiumbrío",43,1},{"Silithus",55,59,"Acecharrocas y Arácnido de arena",45,1}}}
t[12206]={d={{"Claros del Río",36,40,"Reptador de arena y Reptador de costas",32,1},{"Pantano de las Penas",40,44,"Reptador monstruoso y Reptador de cieno",31,1},{"Vega de Tuercespina",40,41,"Reptador de las arenas del sur",43}}}
t[12207]={d={{"Frondavil",48,51,"Cazador Cortezaférrea y Lechuza Cortezaférrea",49},{"Tanaris",43,49,"Roc de fuego y Roc abrasador",43,1},{"Cuna del Invierno",56,58,"Lechubestia enloquecida y Lechubestia lunadón",38,1},{"Tierras del Interior",42,45,"Lechubestia primitiva y Lechubestia sañosa",31,1}}}
t[12208]={d={{"Tierras de la Peste del Este",53,58,"Can de peste demenciado y Cachorro de can de peste",49,1},{"Tierras del Interior",43,48,"Acechador melenargenta y Lobo melenargenta",52,1},{"Frondavil",47,50,"Lobo Zarpayel y Carroñero Zarpayel",45,1},{"Tanaris",44,48,"Hiena Llagapata y Llagapata rabiosa",35,1}}}
t[12223]={d={{"Tierras de la Peste del Este",53,60,"Murcipeste y Murcipeste colosal",40,1},{"Claros de Tirisfal",6,9,"Murciumbrío vampírico y Murciumbrío superior",39,1},{"Castillo de Colmillo Oscuro",22,24,"Murciovil y Rastreasangre",41,1},{"Tierras de la Peste del Oeste",60,60,"Murcipeste colosal",55}}}
t[12226]={vh={{"Abigail Shiel","Claros de Tirisfal",61,52.4}}}
t[12227]={v={{"Supervendedor 680","Desolace",40.5,79.3}}}
t[12228]={v={{"Cabo Bluth","Vega de Tuercespina",38,3},{"Hammon Karwn","Tierras Altas de Arathi",46.5,47.4}},vh={{"Nerrist","Vega de Tuercespina",32.7,29.2},{"Keena","Tierras Altas de Arathi",74.1,32.7}}}
t[12229]={v={{"Vivianna","Feralas",31.3,43.5},{"Supervendedor 680","Desolace",40.5,79.3}},vh={{"Sheendra Pastoalto","Feralas",74.5,42.7},{"Supervendedor 680","Desolace",40.5,79.3}}}
t[12231]={v={{"Cabo Bluth","Vega de Tuercespina",38,3},{"Vende-Tron 1000","Desolace",60.3,38.1}},vh={{"Nerrist","Vega de Tuercespina",32.7,29.2},{"Vende-Tron 1000","Desolace",60.3,38.1}}}
t[12232]={v={{"Vende-Tron 1000","Desolace",60.3,38.1}},vh={{"Banalash","Pantano de las Penas",44.8,56.6},{"Ogg'marr","Marjal Revolcafango",36.7,31}}}
t[12233]={v={{"Helenia Olden","Marjal Revolcafango",66.4,51.5},{"Janet Hommers","Desolace",66.2,6.6}},vh={{"Supervendedor 680","Desolace",40.5,79.3}}}
t[12239]={v={{"Helenia Olden","Marjal Revolcafango",66.4,51.5},{"Supervendedor 680","Desolace",40.5,79.3}},vh={{"Ogg'marr","Marjal Revolcafango",36.7,31},{"Supervendedor 680","Desolace",40.5,79.3}}}
t[12240]={v={{"Janet Hommers","Desolace",66.2,6.6},{"Vende-Tron 1000","Desolace",60.3,38.1}},vh={{"Kireena","Desolace",51,53.5},{"Vende-Tron 1000","Desolace",60.3,38.1}}}
t[12261]={d={{"Templo Sumergido",45,48,"Cresa de baba y Gusano de la oscuridad",0},{"Tanaris",43,45,"Hiena Llagapata y Roc de fuego",0},{"Desolace",31,32,"Basilisco Faucegrava y Pícaro Odio Feroz",0}}}
t[12361]={g={{"Minería",245,"Filón pequeño de torio",0.7},{"Minería",275,"Filón de torio enriquecido",0.8}},w={47,60}}
t[12363]={g={{"Minería",245,"Filón pequeño de torio",3},{"Minería",275,"Filón de torio enriquecido",3}},n={"Señor Grafo","Claros del Río",78,52}}
t[12364]={g={{"Minería",275,"Filón de torio enriquecido",3},{"Minería",245,"Filón pequeño de torio",0.7}},w={51,61}}
t[12365]={j={"Minería",245},w={48,60}}
t[12607]={d={{"Cumbre de Roca Negra",59,60,"Guardia de élite cromático",12}}}
t[12631]={m={{"Guanteletes de placas ígneas","Cuna del Invierno",60}}}
t[12662]={d={{"Azshara",52,54,"Clamainferno Legashi y Desatainferno Legashi",13,1},{"La Masacre",55,56,"Acechasombras Mala Hierba y Sátiro Mala Hierba",17,1},{"Cuna del Invierno",59,60,"Iniciado Hederine y Destripador Hederine",19},{"Frondavil",50,52,"Jurapenas Fuego de Jade y Acechasombras Fuego de Jade",10,1}}}
t[12682]={w={47,60}}
t[12683]={w={47,60}}
t[12684]={d={{"Tierras del Interior",47,48,"Taumaturga oscura Vilrama",3,1}}}
t[12685]={w={47,61}}
t[12687]={m={{"Sobrehombros de placas imperiales","Herrería",60}}}
t[12688]={m={{"Cinturón de placas imperiales","Herrería",60}}}
t[12689]={d={{"Pantano de las Penas",46,47,"Escupidor de la oscuridad",3}},c={{"Bolsa de mocos",20,"c|Moco devorador|Tierras de la Peste del Oeste"},{"Caja de trastos pesada",2,"c|Trogg Ferrohondo|Valle de Alterac"}}}
t[12690]={m={{"Brazales de placas imperiales","Herrería",60}}}
t[12691]={w={47,60}}
t[12692]={w={47,60}}
t[12693]={w={52,62}}
t[12694]={w={52,61}}
t[12695]={w={52,61}}
t[12696]={m={{"La forja demoníaca","Cumbre de Roca Negra",60}}}
t[12697]={w={52,61}}
t[12698]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4},{"Guarida de Onyxia",63,63,"Onyxia",2}}}
t[12699]={m={{"Guanteletes de placas ígneas","Cuna del Invierno",60}}}
t[12700]={m={{"Botas de placas imperiales","Herrería",60}}}
t[12701]={m={{"Yelmo de placas imperiales","Herrería",60}}}
t[12702]={w={53,62}}
t[12703]={v={{"Magnus Vespescarcha","Tierras de la Peste del Oeste",68.1,77.6}},w={53,61}}
t[12704]={w={51,61}}
t[12705]={m={{"Peto de placas imperiales","Herrería",60}}}
t[12706]={d={{"Marjal Revolcafango",59,61,"Guardia serpiente Strashaz",7}}}
t[12707]={d={{"Tierras de la Peste del Oeste",56,58,"Hidalgo Escarlata",9}}}
t[12711]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4}}}
t[12713]={w={56,62}}
t[12714]={d={{"Marjal Revolcafango",59,60,"Guerrero Strashaz",4}}}
t[12715]={m={{"Leotardos de placas imperiales","Herrería",60}}}
t[12716]={d={{"Tierras de la Peste del Este",55,57,"Archimago Escarlata",0},{"Stratholme",60,61,"Eructaveneno",0},{"Las Tierras Devastadas",63,63,"Lord Kazzak",0}}}
t[12717]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4},{"Guarida de Onyxia",63,63,"Onyxia",2}}}
t[12718]={d={{"Marjal Revolcafango",60,61,"Mirmidón Strashaz",9}}}
t[12719]={d={{"Tierras de la Peste del Oeste",59,59,"Herrero Escarlata",100}}}
t[12720]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4},{"Guarida de Onyxia",63,63,"Onyxia",2}}}
t[12725]={m={{"Las mallas de placas en torio encantado: volumen III","Herrería",60}}}
t[12726]={m={{"Las mallas de placas en torio encantado: volumen II","Herrería",60}}}
t[12727]={m={{"Las mallas de placas en torio encantado: volumen I","Herrería",60}}}
t[12728]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4},{"Cumbre de Roca Negra",61,61,"Goraluk Yunquegrieta",7,1},{"Guarida de Onyxia",63,63,"Onyxia",2}}}
t[12735]={d={{"Stratholme",57,61,"Horror de retazos y Eructaveneno",3,1}}}
t[12753]={d={{"Scholomance",58,61,"Constructo resucitado",3,1}}}
t[12799]={g={{"Minería",245,"Filón pequeño de torio",0.7},{"Minería",275,"Filón de torio enriquecido",0.8}}}
t[12800]={d={{"Azshara",54,55,"Rompedor del risco",0}},g={{"Minería",275,"Filón de torio enriquecido",3},{"Minería",245,"Filón pequeño de torio",0.7}}}
t[12803]={d={{"La Masacre",57,59,"Antárbol petrificado y Látigo de la Muerte",21},{"Tierras de la Peste del Oeste",55,62,"La Cáscara y Behemoth en podredumbre",4},{"Cráter de Un'Goro",52,54,"Señor de alquitrán y Rondador de alquitrán",5,1},{"Frondavil",52,54,"Machacador Alabeo y Arrancamusgo Alabeo",4,1}}}
t[12804]={d={{"Tierras de la Peste del Este",57,59,"Cazasombras Fustamusgo y Caníbal Fustamusgo",5,1},{"Valle de Alterac",57,58,"Trol Hacha Invernal y Místico Hacha Invernal",16},{"Cumbre de Roca Negra",55,58,"Rabioso Espina Ahumada y Místico Espina Ahumada",6,1},{"Vega de Tuercespina",54,56,"Guerrero Gurubashi y Oráculo Hakkari",3}}}
t[12808]={d={{"Tierras de la Peste del Este",55,60,"Héroe caído y Depositario de la Plaga",13,1},{"Stratholme",55,58,"Necrófago de peste y Cadáver destrozado",9,1},{"La Masacre",57,59,"Espectrasma Eldreth y Espíritu Eldreth",6,1},{"Scholomance",57,61,"Constructo resucitado y Guarda resucitado",9,1}}}
t[12809]={d={{"Cráter de Un'Goro",60,61,"Guardián de piedra",37,1}}}
t[12810]={v={{"Lhara","Bosque de Elwynn",41.2,69.9}}}
t[12811]={d={{"Stratholme",57,59,"Conjurador carmesí y Hechicero carmesí",11,1},{"Tierras de la Peste del Oeste",60,60,"Élite Carmesí",1},{"Tierras de la Peste del Este",60,61,"Demetria y Mensajera Carmesí",2}}}
t[12819]={v={{"Magnus Vespescarcha","Tierras de la Peste del Oeste",68.1,77.6}}}
t[12821]={m={{"Piedra culebra de la cazadora de las Sombras","Herrería",60}}}
t[12823]={v={{"Magnus Vespescarcha","Tierras de la Peste del Oeste",68.1,77.6}}}
t[12824]={m={{"Dulce serenidad","Herrería",60},{"Dulce serenidad","Herrería",60}}}
t[12825]={m={{"Corrupción","Herrería",60}}}
t[12827]={o={{"Diseños de herrería","Stratholme",32}}}
t[12828]={d={{"Las Estepas Ardientes",60,60,"Volchan",100}}}
t[12830]={o={{"Diseños de herrería","Stratholme",11}}}
t[12833]={d={{"Stratholme",61,61,"Maleki el Pálido",6,1}}}
t[12834]={d={{"Cumbre de Roca Negra",61,61,"Goraluk Yunquegrieta",10,1}}}
t[12835]={d={{"Cumbre de Roca Negra",59,59,"Intendente Zigris",11,1}}}
t[12836]={d={{"Tierras de la Peste del Oeste",58,58,"Supervisor Marcrid",100}}}
t[12837]={d={{"Cumbre de Roca Negra",61,61,"Goraluk Yunquegrieta",10,1}}}
t[12838]={d={{"Cumbre de Roca Negra",59,59,"Bannok Hacha Macabra",5}}}
t[12839]={d={{"Stratholme",60,60,"Maestro cañonero Willey",2,1}}}
t[12938]={o={{"Sangre de héroes","Tierras de la Peste del Este",100}}}
t[12958]={v={{"Alquimista Morterozugg","Tanaris",50.9,27}}}
t[13180]={o={{"Cajón de suministros","Stratholme",94},{"Cajón de suministros de Stratholme","Stratholme",100}}}
t[13287]={vh={{"Tunkk","Tierras Altas de Arathi",74.8,34.6}}}
t[13288]={v={{"Androd Fadran","Tierras Altas de Arathi",45.1,46.8}},vh={}}
t[13308]={v={{"Rizz Tornillosuelto","Montañas de Alterac",47.3,35.2},{"Supervendedor 680","Desolace",40.5,79.3}}}
t[13309]={v={{"Fradd Cambioveloz","Los Humedales",26.4,25.8},{"Jinky Arreglatodo","Las Mil Agujas",77.7,77.9}},vh={{"Jinky Arreglatodo","Las Mil Agujas",77.7,77.9}}}
t[13310]={v={{"Mazk Tirocertero","Vega de Tuercespina",28.5,75.1}}}
t[13311]={v={{"Gnaz Flamerrada","Vega de Tuercespina",51,35.2}}}
t[13422]={j={"Pesca",0},p={{"Azshara","la costa",326,425,18},{"Tanaris","la costa",201,300,15},{"Azshara","la costa",201,300,15}},pb={"Banco de anguilas escama pétrea","Vega de Tuercespina","Tanaris","Feralas"}}
t[13443]={v={{"Profesor Thaddeus Paleo","Bosque de Elwynn",41.2,70}},d={{"Frondavil",53,55,"Vigía del cubil Muertobosque y Vengador Muertobosque",3,1},{"Las Estepas Ardientes",50,56,"Ogro Pirontraña y Furibundo flamante",2,1},{"Tierras de la Peste del Este",53,55,"Necrófago caníbal y Gritona desgarrada",2,1},{"Profundidades de Roca Negra",51,53,"Lacayo Yunque Colérico y Emisario Crepuscular",2,1}},mh={{"Arena del Arconte de sangre","Claros del Río",36}}}
t[13444]={d={{"Tierras de la Peste del Este",58,60,"Héroe caído y Espíritu del Valle del Terror",3,1},{"Valle de Alterac",59,61,"Yeti de Alterac y Custodio veterano",4},{"La Masacre",57,58,"Tosco Gordok y Vapuleador Combadera",3,1},{"Cumbre de Roca Negra",56,59,"Intendente Zigris y Tejeoscuro Pirotigma",5,1}},m={{"El tótem de ritual Muertobosque","Frondavil",55},{"Tótem de ritual Nevada","Cuna del Invierno",56}},o={{"Tributo a Gordok","La Masacre",100}}}
t[13446]={d={{"Monte Hyjal",56,58,"Totémico Muertobosque y Emboscadora Alagusano",7,1},{"Feralas",52,62,"Ogro mago Gordok y Guardarrama Fuego de Jade",5,1},{"Las Estepas Ardientes",51,58,"Verminte Flamaescama y Ogro mago Pirontraña",3,1},{"La Masacre",57,59,"Antárbol petrificado y Señor de la magia Gordok",4,1}},m={{"Veneno Sangrepétalo","Druida",52},{"El tótem de ritual Muertobosque","Frondavil",55}},c={{"Caja de trastos pesada",10,"c|Trogg Ferrohondo|Valle de Alterac"}},o={{"Baúl abollado","La Garganta de Fuego",25},{"Baúl mohoso","Azshara",25}}}
t[13447]={m={{"La cartera perdida de Noggle","Silithus",58}}}
t[13452]={m={{"La cartera perdida de Noggle","Silithus",58}}}
t[13463]={v={{"Lhara","Bosque de Elwynn",41.2,69.9}},j={"Herboristería",270},o={{"Cofre macizo grande","Cumbre de Roca Negra",33},{"Cofre macizo","Azshara",25}},w={48,60}}
t[13464]={v={{"Lhara","Bosque de Elwynn",41.2,69.9}},j={"Herboristería",260},c={{"Bolsa de mocos",20,"c|Moco devorador|Tierras de la Peste del Oeste"}},o={{"Cofre macizo grande","Cumbre de Roca Negra",33},{"Cofre macizo","Azshara",25}},w={44,60}}
t[13465]={j={"Herboristería",280},o={{"Cofre macizo grande","Cumbre de Roca Negra",33},{"Cofre macizo","Tierras de la Peste del Este",25}},w={50,60}}
t[13466]={d={{"La Masacre",54,59,"Latigador de fase y Protector Cortezaférrea",3,1}},j={"Herboristería",285}}
t[13467]={d={{"Cuna del Invierno",56,57,"Emboscador Nevada",18}},j={"Herboristería",290}}
t[13468]={j={"Herboristería",300},n={"Señor Grafo","Claros del Río",78,52}}
t[13476]={d={{"Las Estepas Ardientes",56,57,"Destripador Roca Negra",3,1}}}
t[13477]={v={{"Ulthir","Darnassus",55.8,24.5}},vh={{"Algernon","Entrañas",51.7,74.7}}}
t[13478]={v={{"Soolie Burbubaya","Forjaz",66.2,54.5}},vh={{"Kor'geld","Orgrimmar",56,34.1}}}
t[13479]={d={{"Tierras de la Peste del Este",53,55,"Encantador Escarlata y Clérigo Escarlata",2,1}}}
t[13481]={m={{"¡Dadanga tiene hambre!","Cráter de Un'Goro",47}}}
t[13482]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",5}}
t[13483]={v={{"Plugger Aropatoso","Profundidades de Roca Negra"}}}
t[13484]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",4}}
t[13485]={v={{"Magnus Vespescarcha","Tierras de la Peste del Oeste",68.1,77.6}}}
t[13486]={w={48,61}}
t[13487]={w={47,61}}
t[13488]={w={48,61}}
t[13489]={d={{"Guarida de Onyxia",63,63,"Onyxia",4}}}
t[13490]={w={52,61}}
t[13491]={d={{"Azshara",51,54,"Pícaro Legashi y Guardanegro Legashi",2,1},{"Frondavil",50,51,"Pícaro Fuego de Jade",1,1}}}
t[13492]={w={52,61}}
t[13493]={w={53,62}}
t[13494]={d={{"Cumbre de Roca Negra",56,58,"Conjurador Pirotigma y Pirómano Pirotigma",2,1}}}
t[13495]={d={{"Cuna del Invierno",60,60,"Gigante Machacahielo",3,1}}}
t[13496]={d={{"Tierras de la Peste del Oeste",55,57,"Behemoth en podredumbre y Horror en descomposición",1}}}
t[13497]={d={{"Cuna del Invierno",57,58,"Tejemagia de cobalto",2}}}
t[13499]={d={{"Tierras de la Peste del Este",58,60,"Mago oscuro y Adepto oscuro",1,1}}}
t[13501]={v={{"Magnus Vespescarcha","Tierras de la Peste del Oeste",68.1,77.6}},d={{"Scholomance",61,61,"Maestro oscuro Gandling",10}}}
t[13518]={w={53,61}}
t[13519]={d={{"Cumbre de Roca Negra",62,62,"General Drakkisath",2,1}}}
t[13520]={d={{"Stratholme",62,62,"Gran Cruzado Dathrohan",4,1}}}
t[13521]={d={{"Scholomance",62,62,"Ras Murmuhielo",3,1}}}
t[13522]={d={{"Cumbre de Roca Negra",62,62,"Gyth",3}}}
t[13754]={j={"Pesca",0},p={{"Tanaris","la costa",201,300,15},{"Azshara","la costa",201,300,15}}}
t[13755]={j={"Pesca",0},p={{"Azshara","la costa",201,300,10},{"Vega de Tuercespina","Isla Jaguero",201,300,10},{"Tierras del Interior","la costa",201,300,10},{"Tanaris","la costa",201,300,10},{"Feralas","la costa",201,300,10},{"Azshara","la costa",326,425,10}},ps="i"}
t[13756]={j={"Pesca",0},p={{"Azshara","la costa",326,425,30},{"Tanaris","la costa",201,300,25},{"Azshara","la costa",201,300,15},{"Vega de Tuercespina","Isla Jaguero",201,300,10},{"Tierras del Interior","la costa",201,300,10},{"Feralas","la costa",201,300,10}},ps="v"}
t[13758]={j={"Pesca",0},p={{"Azshara","",201,300,35},{"Tierras de la Peste del Oeste","",201,300,35},{"Tierras del Interior","",201,300,35},{"Frondavil","",201,300,35},{"Cráter de Un'Goro","",201,300,35},{"Claro de la Luna","",201,300,35}}}
t[13759]={j={"Pesca",0},p={{"Azshara","",201,300,18},{"Tierras de la Peste del Oeste","",201,300,18},{"Tierras del Interior","",201,300,18},{"Frondavil","",201,300,18},{"Cráter de Un'Goro","",201,300,18},{"Claro de la Luna","",201,300,18}},ps="n"}
t[13760]={j={"Pesca",0},p={{"Azshara","",201,300,18},{"Tierras de la Peste del Oeste","",201,300,18},{"Tierras del Interior","",201,300,18},{"Frondavil","",201,300,18},{"Cráter de Un'Goro","",201,300,18},{"Claro de la Luna","",201,300,18}},ps="d"}
t[13888]={j={"Pesca",0},p={{"Azshara","Bahía de la Tempestad",326,425,40}}}
t[13889]={j={"Pesca",0},p={{"Tierras de la Peste del Este","",326,425,30},{"Cuna del Invierno","",326,425,30},{"Las Estepas Ardientes","",326,425,30},{"Feralas","Lago Jademir",326,425,30},{"Silithus","",326,425,30}}}
t[13890]={j={"Pesca",0},p={{"Tierras de la Peste del Este","",326,425,17},{"Cuna del Invierno","",326,425,17},{"Las Estepas Ardientes","",326,425,17},{"Feralas","Lago Jademir",326,425,17},{"Silithus","",326,425,17}}}
t[13893]={j={"Pesca",0},p={{"Azshara","Bahía de la Tempestad",326,425,5}}}
t[13926]={w={42,55}}
t[13939]={v={{"Gikkix","Tanaris",66.6,22.1}}}
t[13940]={v={{"Kelsey Yance","Vega de Tuercespina",28.2,74.3}}}
t[13941]={v={{"Kelsey Yance","Vega de Tuercespina",28.2,74.3}}}
t[13942]={v={{"Gikkix","Tanaris",66.6,22.1}}}
t[13943]={v={{"Kelsey Yance","Vega de Tuercespina",28.2,74.3}}}
t[13945]={v={{"Gikkix","Tanaris",66.6,22.1}}}
t[13946]={v={{"Gikkix","Tanaris",66.6,22.1}}}
t[13947]={v={{"Vivianna","Feralas",31.3,43.5}},vh={{"Sheendra Pastoalto","Feralas",74.5,42.7}}}
t[13948]={v={{"Vivianna","Feralas",31.3,43.5}},vh={{"Sheendra Pastoalto","Feralas",74.5,42.7}}}
t[13949]={v={{"Vivianna","Feralas",31.3,43.5}},vh={{"Sheendra Pastoalto","Feralas",74.5,42.7}}}
t[14047]={d={{"Valle de Alterac",52,58,"Trogg Ferrohondo y Minero Minafría",58},{"Cuna del Invierno",55,57,"Truhán de Vista Eterna y Altonato angustiada",40,1},{"Tierras de la Peste del Este",57,60,"Héroe caído y Despellejador malsano",34,1},{"Frondavil",53,54,"Bruja Jaedenar y Vigía del cubil Muertobosque",33,1}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[14048]={c={{"Valija reforzada con mitril",67,"p||Vega de Tuercespina"}}}
t[14146]={d={{"Costa Oscura",16,16,"Lord Sesgapecados",0.03}}}
t[14227]={d={{"Tierras de la Peste del Oeste",52,55,"Rondador de peste y Rondador carroñero",13,1},{"Silithus",55,59,"Acecharrocas y Arácnido de arena",13,1},{"La Garganta de Fuego",45,49,"Araña de lava abrasadora",9,1},{"Cumbre de Roca Negra",55,58,"Arañita de la cumbre y Araña de la cumbre",12,1}}}
t[14256]={v={{"Vi'el","Cuna del Invierno",58.9,78.4}},d={{"Azshara",51,54,"Robaalmas Legashi y Sátiro Legashi",8,1},{"Las Tierras Devastadas",61,61,"Élite guardia vil y Comandante guardia apocalíptico",5},{"Frondavil",50,53,"Tramposo Fuego de Jade y Jurapenas Fuego de Jade",5,1},{"La Masacre",55,56,"Sátiro Mala Hierba y Jurapenas Mala Hierba",7,1}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[14341]={v={{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3},{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Tamar","Orgrimmar",63,45.5}}}
t[14343]={x={{"armaduras",4,51,55,100,0},{"armas y armaduras",3,51,55,100,0}}}
t[14344]={x={{"armas",3,56,68,100,0},{"armaduras",3,57,70,100,0}}}
t[14466]={w={47,60}}
t[14467]={w={47,60}}
t[14468]={v={{"Qia","Cuna del Invierno",61.2,37.2}}}
t[14469]={v={{"Darnall","Claro de la Luna",51.5,33.2}}}
t[14470]={w={47,60}}
t[14471]={d={{"La Garganta de Fuego",48,49,"Guardia de Fuego Crepuscular",2,1}}}
t[14472]={v={{"Darnall","Claro de la Luna",51.5,33.2}}}
t[14473]={d={{"Azshara",48,49,"Altonato persistente",3,1}}}
t[14474]={w={47,60}}
t[14476]={d={{"La Garganta de Fuego",48,49,"Guardia de Fuego Crepuscular",2}}}
t[14477]={d={{"Tierras de la Peste del Este",55,56,"Sirviente oculto",1},{"Azshara",48,49,"Altonato persistente",1,1}}}
t[14478]={w={47,60}}
t[14479]={w={47,60}}
t[14480]={d={{"Tierras de la Peste del Este",55,56,"Sirviente oculto",3,1}}}
t[14481]={v={{"Qia","Cuna del Invierno",61.2,37.2}}}
t[14482]={d={{"Las Estepas Ardientes",53,55,"Caminafuego Thaurissan",1}}}
t[14483]={v={{"Lorelae Cantinvernal","Claro de la Luna",48.2,40.1}}}
t[14484]={w={47,60}}
t[14485]={d={{"Tierras de la Peste del Este",55,56,"Invocador oscuro",0.5,1}}}
t[14486]={d={{"La Garganta de Fuego",52,52,"Maestro Supremo Pyron",31}}}
t[14488]={v={{"Darnall","Claro de la Luna",51.5,33.2}}}
t[14489]={w={51,61}}
t[14490]={d={{"Las Estepas Ardientes",53,55,"Caminafuego Thaurissan",1}}}
t[14491]={w={51,61}}
t[14492]={w={52,61}}
t[14493]={d={{"Cuna del Invierno",57,58,"Tejemagia de cobalto",2}}}
t[14494]={w={52,61}}
t[14495]={d={{"Stratholme",55,56,"Ciudadano espectral",2}}}
t[14496]={d={{"Azshara",55,57,"Rabioso Faucenegra",3,1}}}
t[14497]={w={52,61}}
t[14498]={w={52,61}}
t[14499]={w={51,61}}
t[14500]={d={{"Tierras de la Peste del Este",56,57,"Taumaturgo oscuro",0.5,1}}}
t[14501]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4}}}
t[14504]={w={56,62}}
t[14505]={d={{"Tierras de la Peste del Este",56,57,"Taumaturgo oscuro",3,1}}}
t[14506]={w={56,62}}
t[14507]={w={51,61}}
t[14508]={w={56,62}}
t[14509]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4},{"Guarida de Onyxia",63,63,"Onyxia",2}}}
t[14510]={d={{"Silithus",59,61,"Señor Colmen'Regal",0.01},{"Cumbre de Roca Negra",60,61,"Guarda de hierro Puño Negro",0},{"Tierras de la Peste del Este",55,57,"Archimago Escarlata",0}}}
t[14511]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4},{"Guarida de Onyxia",63,63,"Onyxia",2}}}
t[14512]={d={{"Stratholme",62,62,"Gran Cruzado Dathrohan",9,1}}}
t[14513]={d={{"Cumbre de Roca Negra",57,58,"Pirómano Pirotigma",15}}}
t[14514]={d={{"Scholomance",61,61,"Maestro oscuro Gandling",7}}}
t[14526]={v={{"Qia","Cuna del Invierno",61.2,37.2}}}
t[14530]={m={{"Curación de corteza","Monte Hyjal",54}}}
t[14627]={v={{"Danielle Puntillas","Bosque del Ocaso",75.9,45.6}},vh={}}
t[14630]={v={{"Xizk Cortefino","Vega de Tuercespina",28.7,76.9}}}
t[14634]={v={{"Bro'kin","Montañas de Alterac",38.2,38.9}}}
t[14635]={v={{"Rikqiz","Vega de Tuercespina",28.5,76}}}
t[14639]={v={{"Fradd Cambioveloz","Los Humedales",26.4,25.8},{"Dentolio","Los Baldíos",62.6,36.3}},vh={{"Dentolio","Los Baldíos",62.6,36.3}},d={{"Los Humedales",23,24,"Moco negro",0.9,1}}}
t[15408]={s={{"Silithus",54,58,"Escórpido Latipiedra y Despellejador Latipiedra",43,1},{"Las Estepas Ardientes",52,55,"Escórpido Venopunta y Escórpido Latimorte",33},{"Cumbre de Roca Negra",58,58,"Escórpido de la cumbre",19,1},{"Las Tierras Devastadas",53,53,"Clack el Atracador",23}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[15410]={s={{"Guarida de Onyxia",63,63,"Onyxia",100}}}
t[15412]={s={{"Feralas",61,62,"Oráculo Jademir y Guardarrama Fuego de Jade",50},{"Tierras del Interior",61,62,"Oráculo Verdantine y Guardarrama Verdantine",42},{"Templo Sumergido",49,51,"Errante pesadilla y Horrocrusto pesadilla",24,1},{"Vallefresno",60,62,"Depositario de árbol Emeraldon y Guardarrama Emeraldón",37}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[15414]={s={{"Los Humedales",61,62,"Guardia Real Horrocrusto y Verminte Pirotigma",27},{"Cumbre de Roca Negra",59,60,"Guardia de élite cromático",7}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[15415]={s={{"Cuna del Invierno",56,58,"Tejemagia de cobalto y Horrocrusto de cobalto",22},{"Azshara",50,52,"Dragauro azul y Tejemagia dracónico",14},{"Cumbre de Roca Negra",59,60,"Guardia de élite cromático",7},{"Monte Hyjal",54,55,"Cría de cobalto",2}}}
t[15416]={s={{"Las Estepas Ardientes",56,58,"Dragauro Flamaescama y Verminte Flamaescama",24},{"Cumbre de Roca Negra",58,61,"Dragauro Garra de Furia y Lenguáfoga Garra de Furia",27,1}},o={{"Alijo de Knot Thimblejack","La Masacre",8}}}
t[15417]={s={{"Cráter de Un'Goro",54,55,"Demosaurio y Demosaurio Tirano",100,1}}}
t[15419]={s={{"Cuna del Invierno",55,58,"Aplastador Dentoesquirla y Dentoesquirla anciano",18,1},{"Tierras de la Peste del Oeste",55,56,"Oso pardo malsano",16},{"Frondavil",51,51,"Pardo Zarpira",14,1}}}
t[15420]={d={{"Azshara",52,54,"Patriarca Tronatesta y Consorte Tronatesta",60,1},{"Cuna del Invierno",57,59,"Lechubestia rabiosa y Lechubestia lunadón",54,1},{"Frondavil",50,53,"Cazador Cortezaférrea y Estridador Cortezaférrea",48},{"Monte Hyjal",56,59,"Búho de Hyjal y Treparráfagas montés",31,1}}}
t[15422]={s={{"Cuna del Invierno",58,60,"Acechador sable de hielo y Cazadora sable de hielo",35}}}
t[15423]={s={{"Cuna del Invierno",55,58,"Devastador Viento Gélido y Quimera Viento Gélido",40,1},{"Azshara",49,53,"Devastador Brumala y Pícaro Brumala",24}}}
t[15564]={d={{"Tanaris",47,48,"Llagapata rabiosa",0},{"Cráter de Un'Goro",53,54,"Elemental agostador",0}}}
t[15724]={v={{"Zannok Perforapieles","Silithus",82,17.7}}}
t[15725]={v={{"Leonard Porter","Tierras de la Peste del Oeste",43.1,84.3}},vh={{"Werg Filo Grueso","Claros de Tirisfal",83.3,69.7}}}
t[15726]={v={{"Masat T'andr","Pantano de las Penas",26.5,31.5}},d={{"Templo Sumergido",48,50,"Médico brujo Atal'ai",0.6,1}}}
t[15727]={d={{"Las Tierras Devastadas",51,52,"Buscador de portales",5,1}}}
t[15728]={d={{"Azshara",51,53,"Pícaro Legashi",3,1}}}
t[15729]={v={{"Blimo Cacharretio","Azshara",45.2,90.8}}}
t[15730]={d={{"Cumbre de Roca Negra",62,62,"General Drakkisath",3,1}}}
t[15731]={w={47,60}}
t[15732]={d={{"Las Estepas Ardientes",52,53,"Tosco Pirontraña",2,1}}}
t[15733]={d={{"Templo Sumergido",47,48,"Gusano de la oscuridad",2,1}}}
end
do local t = G.Fuentes
t[15734]={v={{"Pratt McGrubben","Feralas",30.6,42.7}},vh={{"Jangdor Zanco Veloz","Feralas",74.4,42.9}}}
t[15735]={v={{"Gigget Retramuelle","Tierras del Interior",34.5,38.6}},d={{"Tierras del Interior",48,49,"Desollador Vilrama",1,1}}}
t[15737]={w={47,60}}
t[15738]={d={{"Las Estepas Ardientes",55,56,"Soldado Roca Negra",1,1}}}
t[15739]={d={{"Frondavil",51,52,"Cultor Jaedenar",2,1}}}
t[15740]={v={{"Qia","Cuna del Invierno",61.2,37.2}}}
t[15741]={v={{"Leonard Porter","Tierras de la Peste del Oeste",43.1,84.3}},vh={{"Werg Filo Grueso","Claros de Tirisfal",83.3,69.7}}}
t[15743]={w={52,62}}
t[15744]={d={{"Frondavil",53,53,"Tramposo Fuego de Jade",0.9,1}}}
t[15745]={w={52,61}}
t[15746]={d={{"Stratholme",57,58,"Gárgola Ventorroca",4,1}}}
t[15747]={d={{"Cuna del Invierno",55,56,"Vigía del cubil Nevada",2,1}}}
t[15748]={d={{"Las Estepas Ardientes",56,57,"Destripador Roca Negra",3,1}}}
t[15749]={d={{"Cumbre de Roca Negra",56,57,"Bruto Pirotigma",5,1}}}
t[15751]={v={{"Blimo Cacharretio","Azshara",45.2,90.8}},d={{"Azshara",52,53,"Caminarrisco",2,1}}}
t[15752]={d={{"Frondavil",53,54,"Chamán Muertobosque",3,1}}}
t[15753]={d={{"Azshara",54,55,"Oráculo Arkkoran",2}}}
t[15755]={c={{"Caja de trastos pesada",5,"c|Trogg Ferrohondo|Valle de Alterac"}},w={52,61}}
t[15756]={v={{"Jase Farlane","Tierras de la Peste del Este",70.9,48.1}}}
t[15757]={d={{"Silithus",59,61,"Señor Colmen'Regal",4,1}}}
t[15758]={v={{"Nergal","Cráter de Un'Goro",43.3,7.7}}}
t[15759]={v={{"Plugger Aropatoso","Profundidades de Roca Negra"}}}
t[15760]={d={{"Tierras del Interior",48,49,"Desollador Vilrama",10,1}}}
t[15761]={d={{"Cuna del Invierno",54,55,"Totémico Nevada",3,1}}}
t[15762]={v={{"Zannok Perforapieles","Silithus",82,17.7}}}
t[15763]={d={{"Azshara",54,55,"Rompedor del risco",10}}}
t[15764]={d={{"Azshara",54,55,"Hijo de Arkkoroc",5}}}
t[15765]={w={56,62}}
t[15768]={d={{"Stratholme",58,59,"Cuervoso necrófago",0.8,1}}}
t[15770]={d={{"Profundidades de Roca Negra",54,55,"Alguacil Yunque Colérico",3,1}}}
t[15771]={d={{"Tierras de la Peste del Oeste",56,57,"Horror en descomposición",1}}}
t[15772]={d={{"Cráter de Un'Goro",50,52,"Moco primigenio y Moco clonado",1,1}}}
t[15773]={d={{"Scholomance",58,60,"Investigador espectral",3,1}}}
t[15774]={d={{"Las Estepas Ardientes",57,58,"Maestro de batalla Roca Negra",1}}}
t[15775]={d={{"Cumbre de Roca Negra",57,58,"Legionario Pirotigma",19}}}
t[15776]={d={{"Scholomance",58,59,"Invocador Oscuro de Scholomance",5,1}}}
t[15777]={d={{"Stratholme",59,60,"Mago de batalla carmesí",1}}}
t[15779]={d={{"Cuna del Invierno",57,58,"Ursa Nevada",2,1}}}
t[15781]={d={{"Profundidades de Roca Negra",55,56,"Capitán de Yunque Colérico",3,1}}}
t[15994]={d={{"Cumbre de Roca Negra",58,61,"Guarda de hierro Puño Negro y Dragauro Garra de Furia",0},{"La Masacre",56,60,"Acechasombras Mala Hierba y Brujo Gordok",0},{"Profundidades de Roca Negra",54,55,"Alguacil Yunque Colérico",0}}}
t[16041]={v={{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4}}}
t[16042]={v={{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={{"Sovik","Orgrimmar",75.5,25.4}}}
t[16043]={d={{"Feralas",53,54,"Aplastador Gordok",3,1}}}
t[16044]={w={48,61}}
t[16045]={d={{"Azshara",50,52,"Sirena Látigo de Ira",1}}}
t[16046]={v={{"Xizzer Raybuja","Cuna del Invierno",60.8,38.6},{"Kor'gar","Claros del Río",77.6,50.9}},vh={{"Xizzer Raybuja","Cuna del Invierno",60.8,38.6}}}
t[16047]={v={{"Xizzer Raybuja","Cuna del Invierno",60.8,38.6},{"Kor'gar","Claros del Río",77.6,50.9}},vh={{"Xizzer Raybuja","Cuna del Invierno",60.8,38.6}}}
t[16048]={d={{"Profundidades de Roca Negra",52,54,"Artesano de la Forja Maldita",2,1}}}
t[16049]={d={{"Profundidades de Roca Negra",55,56,"Técnico de armas",0.19}}}
t[16050]={v={{"Xizzer Raybuja","Cuna del Invierno",60.8,38.6}}}
t[16051]={w={52,61}}
t[16052]={d={{"Stratholme",59,60,"Inquisidor carmesí",4,1}}}
t[16053]={d={{"Profundidades de Roca Negra",54,55,"Herrero arcano de la Forja Maldita",0.24}}}
t[16054]={d={{"Cuna del Invierno",57,58,"Tejemagia de cobalto",0.6}}}
t[16055]={w={52,62}}
t[16056]={d={{"Tierras de la Peste del Este",58,59,"Cazasombras Fustamusgo",0.5,1}}}
t[16110]={v={{"Malygen","Frondavil",62.3,25.6},{"Himmik","Cuna del Invierno",61.3,39.2}},vh={{"Fardo","Frondavil",34.8,53.2},{"Himmik","Cuna del Invierno",61.3,39.2}}}
t[16111]={v={{"Kriggon Talsone","Páramos de Poniente",36.2,90.2}},vh={{"Uthok","Vega de Tuercespina",31.6,27.9},{"Banalash","Pantano de las Penas",44.8,56.6}}}
t[16112]={v={{"Deneb Camino","Tierras Altas de Arathi",27,58.8}},vh={{"Balai Lok'Wein","Marjal Revolcafango",36.5,30.4}}}
t[16113]={v={{"Deneb Camino","Tierras Altas de Arathi",27,58.8}},vh={{"Balai Lok'Wein","Marjal Revolcafango",36.5,30.4}}}
t[16202]={x={{"armas y armaduras",2,51,55,75,0}}}
t[16203]={x={{"armas y armaduras",2,56,60,75,0},{"armas y armaduras",2,61,65,75,0}}}
t[16204]={x={{"armaduras",2,56,65,75,0}}}
t[16214]={d={{"Tierras del Interior",47,48,"Taumaturga oscura Vilrama",1,1}}}
t[16215]={w={47,60}}
t[16216]={d={{"Templo Sumergido",48,50,"Médico brujo Atal'ai",1,1}}}
t[16217]={v={{"Mythrin'dir","Darnassus",61,17.7}},vh={{"Daniel Bartlett","Entrañas",64,37.4}}}
t[16218]={w={47,60}}
t[16219]={d={{"Azshara",51,53,"Pícaro Legashi",1}}}
t[16220]={w={47,60}}
t[16221]={v={{"Qia","Cuna del Invierno",61.2,37.2}}}
t[16222]={d={{"Tierras de la Peste del Este",53,54,"Depositario Escarlata",0.05}}}
t[16223]={d={{"Cuna del Invierno",55,56,"Altonato angustiada",2,1}}}
t[16224]={v={{"Lorelae Cantinvernal","Claro de la Luna",48.2,40.1}}}
t[16242]={d={{"Tierras de la Peste del Este",53,55,"Encantador Escarlata",1,1}}}
t[16243]={v={{"Lorelae Cantinvernal","Claro de la Luna",48.2,40.1}}}
t[16244]={d={{"Cumbre de Roca Negra",55,56,"Místico Cumbrerroca",13,1}}}
t[16245]={w={51,61}}
t[16246]={d={{"Paso de la Muerte",57,58,"Brujo Vientomuerto",1}}}
t[16247]={d={{"Cumbre de Roca Negra",60,61,"Élite Puño Negro",3,1}}}
t[16248]={d={{"Stratholme",58,59,"Nigromante Thuzadin",0.9,1}}}
t[16249]={d={{"Stratholme",58,59,"Hechicero carmesí",2,1}}}
t[16250]={d={{"Cumbre de Roca Negra",56,58,"Cazador de las Sombras Espina Ahumada y Tejedor de tienblas Pirotigma",0.6,1}}}
t[16251]={d={{"Monte Hyjal",55,56,"Volantón Alagusano",5},{"La Masacre",59,60,"Reactivo Arcano",3}}}
t[16252]={d={{"Tierras de la Peste del Oeste",57,58,"Vinculahechizos escarlata",1}}}
t[16253]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",2},{"Azshara",63,63,"Azuregos",2},{"Guarida de Onyxia",63,63,"Onyxia",0.6}}}
t[16254]={d={{"Scholomance",58,60,"Investigador espectral",5,1}}}
t[16255]={d={{"Scholomance",58,59,"Adepto de Scholomance",2,1}}}
t[16583]={v={{"Keldric Señalo","Ciudad de Ventormenta",62.8,75},{"Kyra Señalo","Ciudad de Ventormenta",63.1,74.9}},vh={{"Horthus","Orgrimmar",45.4,56.5},{"Hagrus","Orgrimmar",46,45.7}}}
t[16766]={m={{"SE BUSCA: Pinzatrampa","Claros del Río",36}}}
t[16767]={v={{"Jabbey","Tanaris",67,22},{"Grizzek","Claros del Río",76.7,53.2}}}
t[17010]={d={{"Núcleo de Magma",60,63,"",0}}}
t[17011]={d={{"Núcleo de Magma",60,63,"",0}}}
t[17012]={d={{"Núcleo de Magma",60,63,"",0}}}
t[17017]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",5}}
t[17018]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",4}}
t[17022]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",4}}
t[17023]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",4}}
t[17025]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",5}}
t[17034]={v={{"Keldric Señalo","Ciudad de Ventormenta",62.8,75},{"Kyra Señalo","Ciudad de Ventormenta",63.1,74.9}},vh={{"Horthus","Orgrimmar",45.4,56.5},{"Hagrus","Orgrimmar",46,45.7}}}
t[17035]={v={{"Keldric Señalo","Ciudad de Ventormenta",62.8,75},{"Kyra Señalo","Ciudad de Ventormenta",63.1,74.9}},vh={{"Horthus","Orgrimmar",45.4,56.5},{"Hagrus","Orgrimmar",46,45.7}}}
t[17049]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",5}}
t[17051]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",4}}
t[17052]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[17053]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[17056]={d={{"Los Baldíos",11,13,"Zancudo veloz de llanura y Zancudo de llanura superior",33,1},{"Costa Oscura",11,19,"Volantón zancudo del bosque y Zancudo del bosque gigante",35,1},{"Las Mil Agujas",27,30,"Serpiente nubosa anciana y Malapluma estridente",33,1},{"Sierra Espolón",23,24,"Emboscadora Furia Sangrienta y Arpía Furia Sangrienta",31,1}}}
t[17059]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",5}}
t[17060]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",5}}
t[17062]={v={{"Tansy Burbajea","Forjaz",48.2,6.5},{"Stuart Fleming","Los Humedales",8,58.4}},vh={{"Shankys","Orgrimmar",70,29.8},{"Lizbeth Cromwell","Entrañas",81,30.8}}}
t[17194]={v={{"Khole Calderilla","Ciudad de Ventormenta",62.2,70.3},{"Wulmort Calderilla","Forjaz",33.7,67.2}},vh={{"Penney Cobrellizco","Orgrimmar",53.2,65.9},{"Nardstrum Cobrellizco","Entrañas",68.2,38.9}}}
t[17196]={v={{"Khole Calderilla","Ciudad de Ventormenta",62.2,70.3},{"Wulmort Calderilla","Forjaz",33.7,67.2}},vh={{"Penney Cobrellizco","Orgrimmar",53.2,65.9},{"Nardstrum Cobrellizco","Entrañas",68.2,38.9}}}
t[17200]={v={{"Khole Calderilla","Ciudad de Ventormenta",62.2,70.3},{"Wulmort Calderilla","Forjaz",33.7,67.2}},vh={{"Penney Cobrellizco","Orgrimmar",53.2,65.9},{"Nardstrum Cobrellizco","Entrañas",68.2,38.9}}}
t[17201]={v={{"Khole Calderilla","Ciudad de Ventormenta",62.2,70.3},{"Wulmort Calderilla","Forjaz",33.7,67.2}},vh={{"Penney Cobrellizco","Orgrimmar",53.2,65.9},{"Nardstrum Cobrellizco","Entrañas",68.2,38.9}}}
t[17202]={v={{"Khole Calderilla","Ciudad de Ventormenta",62.2,70.3},{"Wulmort Calderilla","Forjaz",33.7,67.2}},vh={{"Penney Cobrellizco","Orgrimmar",53.2,65.9},{"Nardstrum Cobrellizco","Entrañas",68.2,38.9}},o={{"Nieve de Vacaciones","Montañas de Alterac",100}}}
t[17203]={d={{"Núcleo de Magma",60,63,"",0}}}
t[17706]={m={{"Un presente que hace tic tac","Forjaz",40}}}
t[17709]={m={{"Un presente que hace tic tac","Forjaz",40}}}
t[17720]={m={{"Un presente que hace tic tac","Forjaz",40}}}
t[17722]={m={{"Un presente que hace tic tac","Forjaz",40}}}
t[17724]={m={{"Un presente que hace tic tac","Forjaz",40}}}
t[17725]={m={{"Un presente que hace tic tac","Forjaz",40}}}
t[18046]={v={{"Truk Barbaje","Tierras del Interior",14.4,42.3},{"Tabernero Fizzgrimble","Tanaris",52.5,27.9}},vh={{"Tabernero Fizzgrimble","Tanaris",52.5,27.9},{"Dirge Hojágil","Tanaris",52.6,28.1}}}
t[18160]={v={{"Borrón Truenedera","Montañas de Alterac",86.1,79.6}},m={{"La torre de Klaven","Pícaro",24}},mh={{"Misión: Posible, pero no probable","Pícaro",24}}}
t[18239]={v={{"Rikqiz","Vega de Tuercespina",28.5,76}}}
t[18240]={o={{"Cesta de tanino de ogro","La Masacre",100},{"Alijo de Knot Thimblejack","La Masacre",35}}}
t[18252]={d={{"Núcleo de Magma",60,63,"",0}}}
t[18253]={m={{"¿Unas gafas? ¡Sin problemas!","Núcleo de Magma",60}}}
t[18255]={o={{"Capullo de Alabeo","La Masacre",51}}}
t[18256]={v={{"Keldric Señalo","Ciudad de Ventormenta",62.8,75},{"Edna Mullby","Ciudad de Ventormenta",64.7,71.3}},vh={{"Kor'geld","Orgrimmar",56,34.1},{"Felika","Orgrimmar",60.6,48.9}}}
t[18257]={d={{"Núcleo de Magma",60,63,"",0}}}
t[18258]={m={{"El disfraz de ogro Gordok","La Masacre",60},{"El disfraz de ogro Gordok","La Masacre",60}}}
t[18259]={d={{"Núcleo de Magma",60,63,"",0}}}
t[18260]={d={{"Núcleo de Magma",60,63,"",0}}}
t[18264]={d={{"Núcleo de Magma",60,63,"",0}}}
t[18265]={d={{"Núcleo de Magma",60,63,"",0}}}
t[18290]={d={{"Núcleo de Magma",60,63,"",0}}}
t[18291]={d={{"Núcleo de Magma",60,63,"",0}}}
t[18292]={d={{"Núcleo de Magma",60,63,"",0}}}
t[18414]={o={{"Alijo de Knot Thimblejack","La Masacre",2}}}
t[18415]={d={{"La Masacre",58,59,"Atracador Gordok",0}}}
t[18416]={d={{"La Masacre",58,60,"Atracador Gordok y Brujo Gordok",0}}}
t[18418]={d={{"La Masacre",58,60,"Atracador Gordok y Brujo Gordok",0}}}
t[18487]={v={{"Proveedor Shen'dralar","La Masacre"}}}
t[18512]={d={{"Tierras de la Peste del Este",54,57,"Larva carroñera y Devorador carroñero",10,1}}}
t[18514]={d={{"La Masacre",59,60,"Brujo Gordok",0}}}
t[18516]={d={{"La Masacre",58,60,"Atracador Gordok y Brujo Gordok",0}}}
t[18517]={o={{"Alijo de Knot Thimblejack","La Masacre",2}}}
t[18518]={o={{"Alijo de Knot Thimblejack","La Masacre",2}}}
t[18519]={o={{"Alijo de Knot Thimblejack","La Masacre",2}}}
t[18562]={d={{"Guarida Alanegra",60,63,"",0}}}
t[18567]={v={{"Kaita Forjahonda","Ciudad de Ventormenta",63.3,37.7},{"Thurgrum Forjahonda","Forjaz",51.7,42.8}},vh={{"Sumi","Orgrimmar",82.6,24},{"Samuel Van Brunt","Entrañas",61.4,30.1}}}
t[18588]={d={{"Silithus",55,58,"Druida torturado y Zángano Colmen'Ashi",0}}}
t[18592]={m={{"Un contrato vinculante","Profundidades de Roca Negra",60}}}
t[18631]={d={{"Cumbre de Roca Negra",58,61,"Guarda de hierro Puño Negro y Dragauro Garra de Furia",0},{"La Masacre",56,60,"Acechasombras Mala Hierba y Brujo Gordok",0},{"Stratholme",57,59,"Conjurador carmesí y Nigromante Thuzadin",0}}}
t[18647]={vh={{"Sovik","Orgrimmar",75.5,25.4}}}
t[18648]={v={{"Craz Chispaz","Vega de Tuercespina",28.4,76.7},{"Dentolio","Los Baldíos",62.6,36.3}},vh={{"Dentolio","Los Baldíos",62.6,36.3},{"Craz Chispaz","Vega de Tuercespina",28.4,76.7}}}
t[18649]={v={{"Darian Singh","Ciudad de Ventormenta",42.4,76.9},{"Cortallave Volopiñón","Forjaz",67.8,42.5}},vh={}}
t[18650]={v={{"Blizrik Machobala","Tanaris",50.7,27.5},{"Fizzix Bombatiro","Claros del Río",78.6,53.6}}}
t[18651]={v={{"Mazk Tirocertero","Vega de Tuercespina",28.5,75.1}}}
t[18652]={v={{"Xizzer Raybuja","Cuna del Invierno",60.8,38.6}}}
t[18654]={d={{"Profundidades de Roca Negra",55,56,"Técnico de armas",7,1}}}
t[18655]={o={{"Tributo a Gordok","La Masacre",20}}}
t[18656]={v={{"Xizzer Raybuja","Cuna del Invierno",60.8,38.6}}}
t[18657]={d={{"Cumbre de Roca Negra",60,60,"Solakar Corona de Fuego",6}}}
t[18658]={d={{"Stratholme",59,60,"Inquisidor carmesí",6,1}}}
t[18661]={d={{"Profundidades de Roca Negra",55,56,"Técnico de armas",4,1}}}
t[18662]={v={{"Flik","Bosque de Elwynn",41.8,68.1}}}
t[18731]={v={{"Bombus Bueneje","Forjaz",39.6,34.5}},vh={{"Tamar","Orgrimmar",63,45.5}}}
t[18949]={v={{"Saenorion","Darnassus",63.7,22.3}},vh={{"Joseph Moore","Entrañas",70.1,58.4}}}
t[19027]={v={{"Zorbin Hipnoviento","Feralas",44.8,43.4}}}
t[19202]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",5}}
t[19203]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",5}}
t[19204]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",6}}
t[19205]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",6}}
t[19206]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",5}}
t[19207]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[19208]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[19209]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[19210]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",7}}
t[19211]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",7}}
t[19212]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",7}}
t[19215]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",5}}
t[19216]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",5}}
t[19217]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",6}}
t[19218]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",6}}
t[19219]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",5}}
t[19220]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[19326]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",5}}
t[19327]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",6}}
t[19328]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",5}}
t[19329]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",6}}
t[19330]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",5}}
t[19331]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[19332]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[19333]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[19441]={d={{"Silithus",55,58,"Despellejador Latipiedra y Arácnido de arena",4,1},{"Las Estepas Ardientes",56,57,"Escórpido Colafuego",7},{"Tierras de la Peste del Este",57,59,"Destripador de la cripta y Horror de la cripta",2,1},{"Cumbre de Roca Negra",57,58,"Escórpido de la cumbre y Araña de la cumbre",3,1}}}
t[19442]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",5}}
t[19444]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",4}}
t[19445]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",5}}
t[19446]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",5}}
t[19447]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}},r={"el Alba Argenta",6}}
t[19448]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",5}}
t[19449]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",6}}
t[19726]={j={"Herboristería",210}}
t[19764]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",6}}
t[19765]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",5}}
t[19766]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",4}}
t[19767]={d={{"Zul'Gurub",60,63,"",0}}}
t[19768]={d={{"Zul'Gurub",60,63,"",0}}}
t[19769]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",6}}
t[19770]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",5}}
t[19771]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",4}}
t[19772]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",6}}
t[19773]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",5}}
t[19774]={g={{"Minería",275,"Filón de torio de Hakkari",35}}}
t[19776]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",6}}
t[19777]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",5}}
t[19778]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",4}}
t[19779]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",6}}
t[19780]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",5}}
t[19781]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",4}}
t[19943]={d={{"Zul'Gurub",60,63,"",0}}}
t[20000]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",5}}
t[20001]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",4}}
t[20011]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",6}}
t[20012]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",4}}
t[20013]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",7}}
t[20014]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",5}}
t[20040]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",7}}
t[20075]={vh={{"Ogg'marr","Marjal Revolcafango",36.7,31}}}
t[20253]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",4}}
t[20254]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",4}}
t[20424]={d={{"Silithus",55,56,"Asediador deslizante",28,1}}}
t[20498]={s={{"Silithus",57,60,"Zángano Colmen'Ashi y Perforador Colmen'Regal",17,1}}}
t[20500]={s={{"Silithus",57,58,"Zángano Colmen'Ashi",6,1}}}
t[20501]={s={{"Silithus",59,61,"Señor Colmen'Regal",6}}}
t[20520]={d={{"Scholomance",58,59,"Necromántico de Scholomance y Invocador Oscuro de Scholomance",31,1}}}
t[20546]={d={{"Silithus",58,60,"Geoseñor Crepuscular",0}}}
t[20576]={v={{"Amy Davenport","Montañas Crestagrana",24,47.3}},vh={}}
t[20725]={x={{"armas",4,56,60,100,0},{"armaduras",4,57,60,100,0}}}
t[20726]={d={{"Ahn'Qiraj",60,63,"",0}}}
t[20727]={d={{"Silithus",63,63,"General Rajaxx",29}}}
t[20728]={d={{"Silithus",63,63,"General Rajaxx",29}}}
t[20729]={d={{"Silithus",63,63,"General Rajaxx",29}}}
t[20730]={d={{"Silithus",63,63,"General Rajaxx",29}}}
t[20731]={d={{"Silithus",63,63,"General Rajaxx",29}}}
t[20732]={v={{"Kania","Silithus",52,39.7}},r={"el Círculo Cenarion",4}}
t[20733]={v={{"Kania","Silithus",52,39.7}},r={"el Círculo Cenarion",5}}
t[20734]={d={{"Silithus",63,63,"General Rajaxx",29}}}
t[20735]={d={{"Ahn'Qiraj",60,63,"",0}}}
t[20736]={d={{"Silithus",63,63,"General Rajaxx",29}}}
t[20752]={v={{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3},{"Tilli Cardopelusa","Forjaz",61,44}},vh={{"Kithas","Orgrimmar",53.9,38},{"Thaddeus Webb","Entrañas",62.4,61}}}
t[20753]={v={{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3},{"Tilli Cardopelusa","Forjaz",61,44}},vh={{"Kithas","Orgrimmar",53.9,38},{"Thaddeus Webb","Entrañas",62.4,61}}}
t[20754]={v={{"Kania","Silithus",52,39.7}}}
t[20755]={v={{"Kania","Silithus",52,39.7}}}
t[20756]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",5}}
t[20757]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",4}}
t[20758]={v={{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3},{"Tilli Cardopelusa","Forjaz",61,44}},vh={{"Kithas","Orgrimmar",53.9,38},{"Thaddeus Webb","Entrañas",62.4,61}}}
t[20761]={v={{"Lokhtos Tratoscuro","Profundidades de Roca Negra"}},r={"la Hermandad del Torio",4}}
t[21023]={m={{"Fabulosas chuletillas de quimerok de Dirge","Tanaris",60}}}
t[21024]={d={{"Feralas",60,62,"Quimerok Arcano y Devorador quimerok",48}}}
t[21025]={m={{"Fabulosas chuletillas de quimerok de Dirge","Tanaris",60}}}
t[21071]={j={"Pesca",0},pb={"Banco de sabiolas","Vallefresno","Laderas de Trabalomas","Sierra Espolón"}}
t[21099]={v={{"Erika Tate","Ciudad de Ventormenta",78.5,52.9},{"Emrul Riknussun","Forjaz",59.9,37.4}},vh={{"Xen'to","Orgrimmar",57.6,52.9},{"Ronald Burch","Entrañas",62.3,43.1}}}
t[21153]={j={"Pesca",0},pb={"Banco de sabiolas superior","Vega de Tuercespina","Montañas de Alterac"}}
t[21219]={v={{"Erika Tate","Ciudad de Ventormenta",78.5,52.9},{"Emrul Riknussun","Forjaz",59.9,37.4}},vh={{"Xen'to","Orgrimmar",57.6,52.9},{"Ronald Burch","Entrañas",62.3,43.1}}}
t[21358]={v={{"Vizzklick","Tanaris",51,27.4},{"Hilario Zumbaguja","Claros del Río",77.3,51.4}}}
t[21371]={d={{"Núcleo de Magma",60,63,"",0}}}
t[21547]={d={{"La Garganta de Fuego",45,48,"Esclavista Hierro Negro y Capataz Hierro Negro",1,1}}}
t[21548]={d={{"Silithus",60,60,"El Atracavientos",31},{"Cuna del Invierno",60,60,"Princesa Tempestria",20}}}
t[21557]={v={{"Mercader del Festival Lunar","Claro de la Luna",36.6,58.1}},d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21558]={v={{"Mercader del Festival Lunar","Claro de la Luna",36.6,58.1}},d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21559]={v={{"Mercader del Festival Lunar","Claro de la Luna",36.6,58.1}},d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21561]={d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21562]={d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21571]={v={{"Mercader del Festival Lunar","Claro de la Luna",36.6,58.1}}}
t[21574]={v={{"Mercader del Festival Lunar","Claro de la Luna",36.6,58.1}}}
t[21576]={v={{"Mercader del Festival Lunar","Claro de la Luna",36.6,58.1}}}
t[21589]={d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21590]={d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21592]={d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21593]={d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21595]={d={{"Silithus",60,60,"Abominación de Colmen'Zora",0.9}}}
t[21722]={m={{"Patrones para las fiestas","Festival Lunar",60}}}
t[21723]={m={{"Patrones para las fiestas","Festival Lunar",60}}}
t[21737]={m={{"Lanzatracas","Festival Lunar",60}}}
t[21738]={m={{"Lanzador de fuegos artificiales","Festival Lunar",60}}}
t[22202]={d={{"Ruinas de Ahn'Qiraj",60,63,"",0}}}
t[22203]={d={{"Ahn'Qiraj",60,63,"",0}}}
t[22220]={d={{"Ruinas de Ahn'Qiraj",60,63,"",0}}}
t[22222]={d={{"Ahn'Qiraj",60,63,"",0}}}
t[22307]={v={{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3},{"Tilli Cardopelusa","Forjaz",61,44}},vh={{"Kithas","Orgrimmar",53.9,38},{"Thaddeus Webb","Entrañas",62.4,61}}}
t[22308]={v={{"Kania","Silithus",52,39.7}}}
t[22309]={d={{"La Masacre",60,60,"Magister Kalendris",18}}}
t[22310]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",4}}
t[22312]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",6}}
t[22388]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4},{"Guarida de Onyxia",63,63,"Onyxia",2}}}
t[22389]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4},{"Guarida de Onyxia",63,63,"Onyxia",2}}}
t[22390]={d={{"Las Tierras Devastadas",63,63,"Lord Kazzak",4},{"Azshara",63,63,"Azuregos",4},{"Guarida de Onyxia",63,63,"Onyxia",2}}}
t[22392]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",4}}
t[22652]={m={{"El jubón glacial","Naxxramas",60}}}
t[22654]={m={{"Los guantes glaciales","Naxxramas",60}}}
t[22655]={m={{"Las muñequeras glaciales","Naxxramas",60}}}
t[22658]={m={{"La capa glacial","Naxxramas",60}}}
t[22661]={m={{"La guerrera polar","Naxxramas",60}}}
t[22662]={m={{"Los guantes polares","Naxxramas",60}}}
t[22663]={m={{"Los brazales polares","Naxxramas",60}}}
t[22664]={m={{"La coraza de escamas heladas","Naxxramas",60}}}
t[22665]={m={{"Los brazales de escamas heladas","Naxxramas",60}}}
t[22666]={m={{"Los guanteletes de escamas heladas","Naxxramas",60}}}
t[22669]={m={{"La coraza Deliriohelado","Naxxramas",60}}}
t[22670]={m={{"Los guanteletes Deliriohelado","Naxxramas",60}}}
t[22671]={m={{"Los brazales Deliriohelado","Naxxramas",60}}}
t[22683]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",6}}
t[22729]={e={4,"Gelvas Roñoso"}}
t[22772]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",4}}
t[22773]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",5}}
t[22774]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",6}}
t[34261]={e={2,"Penney Cobrellizco"}}
t[34262]={e={2,"Khole Calderilla"}}
t[34319]={e={2,"Khole Calderilla"}}
t[210709]={v={{"Kzixx","Bosque del Ocaso",81.8,19.8},{"Zixil","Laderas de Trabalomas",55.4,34.7}},vh={{"Zixil","Laderas de Trabalomas",55.4,34.7},{"Kzixx","Bosque del Ocaso",81.8,19.8}}}
t[211247]={v={{"Tamelyn Aldridge","Forjaz",24.4,67.4},{"Marcy Baker","Darnassus",59.2,56.6}},vh={{"Jornah","Orgrimmar",51.4,63.8},{"Gishah","Entrañas",64.4,38.4}}}
t[212230]={v={{"Tamelyn Aldridge","Forjaz",24.4,67.4},{"Marcy Baker","Darnassus",59.2,56.6}},vh={{"Jornah","Orgrimmar",51.4,63.8},{"Gishah","Entrañas",64.4,38.4}}}
t[215369]={v={{"Elynna","Darnassus",64.6,21.6}},vh={{"Borya","Orgrimmar",63.1,51.5}},d={{"Bosque del Ocaso",24,25,"Maligno esquelético",0.6,1}}}
t[215370]={v={{"Elynna","Darnassus",64.6,21.6}},vh={{"Borya","Orgrimmar",63.1,51.5}},d={{"Montañas Crestagrana",25,26,"Tejeoscuro Pielsombra",1,1}}}
t[215430]={d={{"Gnomeregan",25,27,"Hurgador Cueva Honda y Saqueador irradiado",0}}}
t[217271]={v={{"Pratt McGrubben","Feralas",30.6,42.7}},vh={{"Jangdor Zanco Veloz","Feralas",74.4,42.9}}}
t[217399]={v={{"Tamelyn Aldridge","Forjaz",24.4,67.4},{"Marcy Baker","Darnassus",59.2,56.6}},vh={{"Jornah","Orgrimmar",51.4,63.8},{"Gishah","Entrañas",64.4,38.4}}}
t[221336]={v={{"Maximillian \"The Greaser\"","Las Mil Agujas",79.8,77.2}}}
t[223163]={d={{"Los Baldíos",15,18,"Fel Interloper",0},{"Páramos de Poniente",15,18,"Fel Interloper",0},{"Pantano de las Penas",35,38,"Fel Interloper",0}}}
t[227813]={v={{"Intendente Argenta Hasana","Claros de Tirisfal",83.3,68.1},{"Intendente Argenta Chispillo","Tierras de la Peste del Oeste",42.8,83.7}}}
t[228121]={v={{"Pix Xizzix","Vega de Tuercespina",28.5,75.9}}}
t[228175]={v={{"Pix Xizzix","Vega de Tuercespina",28.5,75.9}}}
t[228176]={v={{"Pix Xizzix","Vega de Tuercespina",28.5,75.9}}}
t[228979]={v={{"Duque Hydraxis","Azshara",79.3,73.7}},r={"los Señores del Agua de Hydraxis",6}}
t[228982]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",6}}
t[232434]={v={{"Jefe de requisas de expedición Enkles","Silithus",33.3,51.1}},vh={{"Boticario Quinard","Silithus",50.8,69.7}}}
t[232437]={v={{"Jefe de requisas de expedición Enkles","Silithus",33.3,51.1}},vh={{"Boticario Quinard","Silithus",50.8,69.7}}}
t[232443]={v={{"Jefe de requisas de expedición Enkles","Silithus",33.3,51.1}},vh={{"Boticario Quinard","Silithus",50.8,69.7}}}
t[232610]={v={{"Rin'wosho el Comerciante","Vega de Tuercespina",15.1,16}},r={"la tribu Zandalar",5}}
t[236754]={m={{"Con el aguardiente al cuello","Azshara",47}}}
t[247786]={v={{"Jessara Cordell","Ciudad de Ventormenta",52.8,74.3},{"Tilli Cardopelusa","Forjaz",61,44}},vh={{"Kithas","Orgrimmar",53.9,38},{"Thaddeus Webb","Entrañas",62.4,61}}}
t[248685]={d={{"Bosque de Argénteos",14,20,"Oráculo Anca Vil y Protector de Dalaran",1,1},{"Los Baldíos",15,22,"Hiena Dentecenado y Enjambrista silítido",1,1},{"Montañas Crestagrana",18,20,"Clamamareas múrloc y Místico de Crestagrana",1,1},{"Minas de la Muerte",18,20,"Formarrasca Defias y Zahorí Defias",1,1}}}
t[248689]={d={{"Los Humedales",27,29,"Rondador de las Tierras Altas y Crocolisco anciano",3,1},{"Cavernas de Brazanegra",24,26,"Acólito Crepuscular y Aquamántivo Crepuscular",1,1},{"Laderas de Trabalomas",24,27,"Trepamusgo gigante y Trepamusgo anciano",0.8,1},{"Gnomeregan",30,31,"Caminallamas mecanizado",3}}}
t[248704]={d={{"Los Baldíos",20,21,"Trotador zhebra y Tronatesta",1,1},{"Sierra Espolón",21,22,"Señor supremo Cortaviento",2,1},{"Minas de la Muerte",17,19,"Cantero Defias y Sobrestante Defias",0.8,1},{"Cuevas de los Lamentos",18,20,"Guardián descarriado y Víbora descarriada",0.6,1}}}
t[248707]={d={{"Cavernas de Brazanegra",22,27,"Múrloc Cegaluz y Elementalista Crepuscular",1,1},{"Bosque del Ocaso",24,26,"Filonocturno Defias y Devastador negro",1,1},{"Horado Rajacieno",27,31,"Defensor de Rajacieno y Campeón Jabaguardia",1,1},{"Mazmorras de Ventormenta",24,25,"Recluso Defias",1,1}}}
t[248815]={g={{"Minería",0,"Filón abundante de torio",100}}}
t[248819]={g={{"Minería",0,"Filón abundante de torio",0}},n={"Señor Grafo","Claros del Río",78,52}}
t[248820]={g={{"Minería",0,"Filón abundante de torio",0}},n={"Señor Grafo","Claros del Río",78,52}}
t[248821]={j={"Herboristería",300}}
t[248822]={g={{"Herboristería",270,"Hojasueño",0.6},{"Herboristería",280,"Salviargenta de montaña",0}},n={"Señor Grafo","Claros del Río",78,52}}
t[248823]={g={{"Herboristería",0,"Hojapesadilla",0}}}
t[248824]={s={{"Monte Hyjal",56,57,"Zorro tallóxido",8,1},{"Cuna del Invierno",56,57,"Zorro tallóxido",8,1}}}
t[248825]={s={{"Monte Hyjal",55,57,"Venado de Hyjal y Oso de Hyjal",41,1},{"Cuna del Invierno",56,57,"Zorro tallóxido",28,1}}}
t[249274]={g={{"Herboristería",230,"Solea",100},{"Herboristería",280,"Salviargenta de montaña",50}},n={"Señor Grafo","Claros del Río",78,52}}
t[249391]={g={{"Minería",1,"Filón de cobre",1},{"Minería",65,"Filón de incendicita",0}},n={"Señor Grafo","Claros del Río",78,52}}
t[249399]={j={"Herboristería",50},n={"Señor Grafo","Claros del Río",78,52}}
t[249424]={g={{"Herboristería",170,"Espina de oro",16},{"Herboristería",185,"Mostacho de Khadgar",9}},n={"Señor Grafo","Claros del Río",78,52}}
t[249425]={g={{"Minería",155,"Filón de oro",3},{"Minería",175,"Depósito de mitril",3}},n={"Señor Grafo","Claros del Río",78,52}}
t[249426]={g={{"Minería",275,"Filón de torio enriquecido",9},{"Minería",245,"Filón pequeño de torio",4}},n={"Señor Grafo","Claros del Río",78,52}}
t[249427]={s={{"Los Baldíos",13,16,"Hiena Dentecenado y Estridador Solescama",2,1},{"Costa Oscura",12,14,"Oso cardo rabioso y Trillador de Costa Oscura",3,1},{"Vallefresno",21,23,"Oso de Vallefresno y Venado Necraste",3,1},{"Cuevas de los Lamentos",18,19,"Guardián descarriado y Devastador descarriado",2,1}},n={"Señor Grafo","Claros del Río",78,52}}
t[249428]={s={{"Tierras de la Peste del Este",53,58,"Cachorro de can de peste y Can de peste demenciado",6,1},{"Monte Hyjal",55,57,"Oso de Hyjal y Venado de Hyjal",3,1},{"Marjal Revolcafango",36,38,"Malafauce secorrón y Caparapico Fangorroca",6,1},{"Tanaris",43,48,"Llagapata rabiosa y Colazote escórpido",4,1}},n={"Señor Grafo","Claros del Río",78,52}}
t[249429]={s={{"Tanaris",48,50,"Planoleador",4,1},{"Cuna del Invierno",55,56,"Estirpe de cobalto",9},{"Las Tierras Devastadas",50,51,"Aguijonero Scorpok",3,1},{"Cumbre de Roca Negra",58,59,"Escórpido de la cumbre y Flamascala Garra de Furia",6,1}},n={"Señor Grafo","Claros del Río",78,52}}
t[249474]={d={{"Costa Oscura",16,16,"Furia de costa",0},{"Bosque de Argénteos",13,14,"Cazamareas Anca Vil",0}}}
t[249475]={d={{"Vallefresno",19,19,"Cultor de la Facción Oscura",0}}}
t[249476]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249477]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249478]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249479]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249480]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249481]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249482]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249483]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249484]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249485]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={45,3}}
t[249486]={v={{"Gorhak","Desolace",66.2,79.4},{"Molkar","Desolace",35.7,92.2}},m={{"Misticismo enigmático","Desolace",30}}}
t[249487]={d={{"Tierras Altas de Arathi",36,37,"Magus Puño de Roca",0}}}
t[249488]={d={{"Desolace",38,39,"Cazador de magos",0}}}
t[249489]={v={{"Molkar","Desolace",35.7,92.2}},m={{"Misticismo enigmático","Desolace",35}}}
t[249493]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249494]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249495]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249496]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249502]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249503]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249504]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249505]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249506]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249507]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249508]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249509]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249510]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={120,4}}
t[249511]={d={{"Marjal Revolcafango",41,42,"Explorador Pirocabello",2,1}}}
t[249512]={d={{"Tierras Inhóspitas",43,44,"Ogro mago Rotapolvo",0}}}
t[249513]={d={{"Feralas",43,44,"Hechicera Crestafuria",2,1}}}
t[249514]={d={{"Frondavil",48,49,"Jardinero Muertobosque",2,1}}}
t[249515]={d={{"Cráter de Un'Goro",48,50,"Moco muculento",2,1}}}
t[249516]={d={{"Azshara",50,51,"Mirmidón Látigo de Ira",0}}}
t[249519]={d={{"Cumbre de Roca Negra",60,60,"Mor Pezuña Gris",4}}}
t[249520]={d={{"Cumbre de Roca Negra",60,60,"Piroguardia Brasadivino",14,1}}}
t[249521]={d={{"Cumbre de Roca Negra",59,59,"Madre Telabrasada",9,1}}}
t[249522]={d={{"Las Estepas Ardientes",54,56,"Incendiario flamante",0}}}
t[249523]={d={{"Scholomance",58,60,"Tutor espectral",4,1}}}
t[249524]={d={{"Stratholme",59,60,"Acólito Thuzadin",3,1}}}
t[249525]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249526]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249529]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249530]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249532]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249534]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249535]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249536]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249537]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={180,5}}
t[249538]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249539]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[249796]={d={{"Monte Hyjal",55,56,"Oso de Hyjal",4,1}}}
t[249865]={d={{"Mulgore",7,8,"Arpía Viento Furioso",4,1}}}
t[249879]={d={{"Dun Morogh",8,9,"Vidente Peloescarcha",6,1}}}
t[249880]={d={{"Sierra Espolón",20,21,"Geomántico Cortaviento",3,1}}}
t[249881]={d={{"Laderas de Trabalomas",30,31,"Oráculo Rompeanca",2,1}}}
t[249882]={d={{"Feralas",42,43,"Místico Zarpaleña",4,1}}}
t[249883]={d={{"Pantano de las Penas",44,45,"Oráculo de marisma",3,1},{"Las Tierras Devastadas",44,45,"Oráculo de marisma",3,1}}}
t[249884]={d={{"Paso de la Muerte",55,57,"Ogro mago Vientomuerto",5,1}}}
t[249885]={v={{"Kalsey Sanden","Montañas Crestagrana",10.8,72.7}},vh={{"Aza'bek","Los Baldíos",49.7,29.4}}}
t[249886]={v={{"Kalsey Sanden","Montañas Crestagrana",10.8,72.7}},vh={{"Aza'bek","Los Baldíos",49.7,29.4}}}
t[249887]={v={{"Kalsey Sanden","Montañas Crestagrana",10.8,72.7}},vh={{"Aza'bek","Los Baldíos",49.7,29.4}}}
t[249888]={v={{"Kalsey Sanden","Montañas Crestagrana",10.8,72.7}},vh={{"Aza'bek","Los Baldíos",49.7,29.4}}}
t[249889]={v={{"Kalsey Sanden","Montañas Crestagrana",10.8,72.7}},vh={{"Aza'bek","Los Baldíos",49.7,29.4}}}
t[249890]={v={{"Kalsey Sanden","Montañas Crestagrana",10.8,72.7}},vh={{"Aza'bek","Los Baldíos",49.7,29.4}}}
t[250077]={mh={{"Gustos variados","Orgrimmar",24}}}
t[250173]={v={{"Qia","Cuna del Invierno",61.2,37.2}}}
t[250175]={d={{"Tierras de la Peste del Este",56,58,"Murcipeste monstruoso",4,1}}}
t[250176]={d={{"Monte Hyjal",57,58,"Hijo de Tortolla",3,1}}}
t[250177]={d={{"Monte Hyjal",56,57,"Alfa colmillo fantasmal",7}}}
t[250178]={d={{"Cuna del Invierno",59,60,"Dentoesquirla rabioso",5,1}}}
t[250179]={m={{"Algo huele bien","Monte Hyjal",54}}}
t[250180]={d={{"Cuna del Invierno",59,60,"Vigía de la manada sable de hielo",6,1}}}
t[250181]={d={{"Cráter de Un'Goro",50,51,"Ravasaurio Pellejo Venenoso",7,1}}}
t[250182]={d={{"Vallefresno",21,22,"Oso de Vallefresno",7,1},{"Sierra Espolón",21,22,"Oso de Vallefresno",7,1},{"Los Baldíos",21,22,"Oso de Vallefresno",7,1}}}
t[250184]={d={{"Marjal Revolcafango",40,41,"Colazote Cienorrojo",2,1}}}
t[250185]={d={{"Vega de Tuercespina",30,31,"Raptor joven de Tuercespina",6,1}},mh={{"Gustos variados","Orgrimmar",24}}}
t[250186]={d={{"Pantano de las Penas",37,37,"Cocinero Perdido",0}}}
t[250187]={d={{"Los Baldíos",13,15,"Estridador Solescama",5,1},{"Los Humedales",22,23,"Raptor jaspeado",5,1}}}
t[250188]={d={{"Montañas Crestagrana",18,19,"Cóndor temible",6,1}}}
t[250189]={d={{"Azshara",54,55,"Encantadora Látigo de Ira",6,1}}}
t[250339]={mh={{"Una respuesta firme","Isla de Zephras",9}}}
t[250344]={m={{"Ramas al viento","Mago",10}},mh={}}
t[250363]={d={{"Desolace",39,40,"Hechicera abisal",0}}}
t[250364]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250365]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250366]={d={{"Claros de Tirisfal",9,11,"Habitabosta Anca Vil y Atacante Anca Vil",1,1}}}
t[250367]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={45,3}}
t[250368]={d={{"Vallefresno",29,30,"Clamainferno Xavian",0}}}
t[250369]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={120,4}}
t[250370]={d={{"Desolace",30,31,"Centauro Kolkar",1,1}}}
t[250371]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={120,4}}
t[250372]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250373]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250374]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250375]={d={{"Mulgore",5,6,"Contratista de Ventura y Cía.",0},{"Dun Morogh",5,6,"Wendigo joven",0}}}
t[250376]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={45,3}}
t[250377]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={120,4}}
t[250378]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={45,3}}
t[250379]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250380]={d={{"Teldrassil",5,6,"Jardinero Tuercepinos",0}}}
t[250381]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={45,3}}
t[250382]={d={{"Sierra Espolón",23,24,"Arpía Furia Sangrienta",2,1}}}
t[250383]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={120,4}}
t[250384]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250385]={d={{"Vallefresno",30,30,"Oráculo Sombramatorral",0}}}
t[250386]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250387]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={240,5}}
t[250388]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={45,3}}
t[250389]={d={{"Las Mil Agujas",27,28,"Aplastador Galak",0.9,1},{"Los Baldíos",27,28,"Aplastador Galak",0.9,1}}}
t[250947]={m={{"Componentes de Uldaman","Loch Modan",38}},mh={}}
t[250955]={mh={{"Un trago para avispar el espíritu","Azshara",45}}}
t[250976]={d={{"Durotar",7,8,"Arpía Viento Seco",0},{"Bosque de Elwynn",7,8,"Geomántico kóbold",0}}}
t[250977]={d={{"Los Baldíos",17,18,"Clamavientos Alabruja",0.6,1}}}
t[250978]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={45,3}}
t[250979]={v={{"Gorhak","Desolace",66.2,79.4},{"Molkar","Desolace",35.7,92.2}},m={{"Una nueva necesidad de protección contra las Sombras","Desolace",30}}}
t[250980]={d={{"Azshara",47,48,"Vociferadora Látigo de Ira",1,1}}}
t[250981]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250982]={d={{"Mulgore",8,9,"Ventobruja Viento Furioso",2,1}}}
t[250983]={d={{"Bosque de Argénteos",18,19,"Putrepellejo enfurecido",0}}}
t[250984]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={45,3}}
t[250985]={v={{"Gorhak","Desolace",66.2,79.4},{"Molkar","Desolace",35.7,92.2}},m={{"Una nueva necesidad de protección contra las Sombras","Desolace",30}}}
t[250986]={d={{"Feralas",48,49,"Malapluma Nortearroyo",0}}}
t[250987]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={240,5}}
t[250988]={d={{"Claros de Tirisfal",6,7,"Granjero de Tirisfal",0},{"Teldrassil",6,7,"Místico Tuercepinos",0}}}
t[250989]={d={{"Costa Oscura",16,17,"Sirena Escama Tormentosa",0}}}
t[250990]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={45,3}}
t[250992]={d={{"Tierras del Interior",46,47,"Médico brujo Vilrama",2,1}}}
t[250993]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250994]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250995]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250997]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={120,4}}
t[250998]={v={{"Nina Fuegocertero","Montañas Crestagrana",10.8,72.5}},vh={{"Boticaria Durelle","Los Baldíos",49.9,29.5}},f={180,5}}
t[250999]={m={{"Un trago para avispar el espíritu","Azshara",45}}}
t[251335]={d={{"Laderas de Trabalomas",20,21,"Velador de la Hermandad",1,1}}}
t[251336]={d={{"Bosque del Ocaso",21,22,"Guerrero esquelético",0.8,1}}}
t[251337]={d={{"Vallefresno",20,21,"Mirmidón Colafuria",0}}}
t[251338]={d={{"Montañas Crestagrana",22,23,"Gnoll Pielsombra",0}}}
t[251339]={d={{"Las Mil Agujas",25,26,"Bandida Tótem Siniestro",2,1}}}
t[251340]={d={{"Cuevas de los Lamentos",20,20,"Lady Anacondra y Dragón feérico descarriado",2,1},{"Castillo de Colmillo Oscuro",20,20,"Rethilgore",2,1}}}
t[251341]={d={{"Minas de la Muerte",20,20,"Capitán Verdetez y Don Mamporro",3,1},{"Sima Ígnea",16,16,"Jergosh el Convocador",2,1}}}
t[251342]={d={{"Minas de la Muerte",19,19,"Rhahk'Zor",3},{"Sima Ígnea",16,16,"Taragaman el Hambriento",2,1},{"Cuevas de los Lamentos",20,20,"Kresh",2,1}}}
t[251343]={d={{"Minas de la Muerte",20,20,"Capitán Verdetez y Don Mamporro",3,1},{"Sima Ígnea",16,16,"Ogglesílex",2,1},{"Castillo de Colmillo Oscuro",20,20,"Rethilgore",2,1}}}
t[251344]={d={{"Cuevas de los Lamentos",20,20,"Kresh",3,1},{"Minas de la Muerte",20,20,"Cocinitas",3}}}
t[251345]={d={{"Castillo de Colmillo Oscuro",24,24,"Odo el Cegato y Barón Filargenta",2,1}}}
t[251346]={d={{"Cavernas de Brazanegra",25,25,"Lady Sarevess",2,1},{"Cuevas de los Lamentos",21,21,"Lord Pythas",2,1}}}
t[251347]={d={{"Castillo de Colmillo Oscuro",24,26,"Archimago Arugal y Comandante Vallefont",2,1},{"Cuevas de los Lamentos",21,21,"Skum",2,1}}}
t[251348]={d={{"Castillo de Colmillo Oscuro",22,22,"Zarpador el Carnicero",2,1},{"Cuevas de los Lamentos",21,21,"Verdan el Eterno",2,1},{"Cavernas de Brazanegra",25,25,"Ghamoo-ra",2,1}}}
t[251349]={d={{"Cavernas de Brazanegra",25,25,"Lady Sarevess y Ghamoo-ra",2,1},{"Cuevas de los Lamentos",21,21,"Verdan el Eterno y Lord Serpentis",2,1},{"Minas de la Muerte",21,21,"Edwin VanCleef",3},{"Castillo de Colmillo Oscuro",22,22,"Zarpador el Carnicero",2,1}}}
t[251350]={d={{"Cavernas de Brazanegra",26,27,"Viejo Serra'kis y Señor Crepuscular Kelris",2,1},{"Monasterio Escarlata",34,34,"Maestro de canes Loksey",3,1},{"Mazmorras de Ventormenta",28,28,"Hamhock",3},{"Horado Rajacieno",32,32,"Señor Supremo Colmicarnero",2,1}}}
t[251351]={d={{"Cavernas de Brazanegra",26,26,"Lorgus Jett",3},{"Horado Rajacieno",32,33,"Señor Supremo Colmicarnero y Charlga Filonavaja",2,1},{"Gnomeregan",30,30,"Radiactivo viscoso",3}}}
t[251352]={d={{"Cavernas de Brazanegra",26,26,"Lorgus Jett",5},{"Mazmorras de Ventormenta",26,27,"Dextren Tutor y Kam Furiahonda",2,1},{"Monasterio Escarlata",32,34,"Mago sangriento Thalnos y Interrogador Vishas",2,1}}}
t[251353]={d={{"Horado Rajacieno",30,30,"Aggem Malaespina",3}}}
t[251354]={d={{"Cavernas de Brazanegra",26,26,"Lorgus Jett",3},{"Mazmorras de Ventormenta",26,26,"Dextren Tutor",2,1},{"Horado Rajacieno",30,33,"Médium Jargba y Agathelos el Furioso",3,1},{"Monasterio Escarlata",32,34,"Interrogador Vishas y Maestro de canes Loksey",2,1}}}
t[251355]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251356]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251357]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251358]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251359]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251360]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251361]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251362]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251363]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251364]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251365]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251366]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251367]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251368]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251369]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251370]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251371]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251372]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251373]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251374]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251375]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251376]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251377]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251378]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251379]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251380]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251381]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251382]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251383]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251384]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[251385]={d={{"Las Mil Agujas",29,30,"Malapluma estridente",2,1}}}
t[251386]={d={{"Tierras Altas de Arathi",30,31,"Bandolero de la Hermandad",1,1}}}
t[251387]={d={{"Desolace",32,33,"Naga Filozante",0.9,1}}}
t[251388]={d={{"Vega de Tuercespina",32,33,"Jíbaro de Kurzen",0.8,1}}}
t[251389]={d={{"Tierras Inhóspitas",35,35,"Guerrero Rotapolvo",0}}}
t[251390]={v={{"Gorhak","Desolace",66.2,79.4},{"Molkar","Desolace",35.7,92.2}},m={{"Hachas de hierro grandes... No, gigantes","Desolace",30}}}
t[251391]={d={{"Montañas de Alterac",34,35,"Ogro Aplastacresta",2,1}}}
t[251392]={d={{"Shen'dralas",39,40,"Nigromante marginada",2,1},{"Desolace",39,40,"Nigromante marginada",2,1}}}
t[251393]={d={{"Tierras Altas de Arathi",39,40,"Hechicera Espinadaga",0}}}
t[251394]={d={{"Tierras Inhóspitas",40,41,"Chamán Grutacanto",0}}}
t[251395]={d={{"Vega de Tuercespina",43,44,"Expedicionario naga",2,1}}}
t[251396]={d={{"Tierras del Interior",44,45,"Sádico Secacorteza",0}}}
t[251397]={d={{"Tanaris",44,45,"Pirata de los Mares del Sur",1,1}}}
t[251398]={d={{"Zahúrda Rajacieno",40,41,"Glotón y Amnennar el Gélido",2,1},{"Zul'Farrak",45,46,"Theka el Mártir y Zerillis",2,1},{"Monasterio Escarlata",42,42,"Alta inquisidora Melenablanca",2,1}}}
t[251399]={d={{"Uldaman",40,40,"Hierraya",3},{"Zahúrda Rajacieno",40,40,"Glotón",3},{"Monasterio Escarlata",40,40,"Alto inquisidor Ribalimpia",2,1}}}
t[251400]={d={{"Monasterio Escarlata",37,42,"Arcanista Doan y Comandante Escarlata Mograine",3,1}}}
t[251401]={d={{"Uldaman",40,40,"Hierraya",8},{"Zul'Farrak",46,46,"Theka el Mártir",0.9,1}}}
t[251402]={d={{"Zul'Farrak",45,46,"Ánima de polvo y Theka el Mártir",3,1},{"Monasterio Escarlata",40,40,"Alto inquisidor Ribalimpia",3,1},{"Uldaman",44,44,"Vigilante pétreo anciano",3}}}
t[251403]={d={{"Templo Sumergido",52,53,"Morphaz y Guadañasueños",2,1},{"Zul'Farrak",46,48,"Jefe Ukorz Cabellarena y Ruuzlu",2,1},{"Maraudon",51,51,"Princesa Theradras",4,1}}}
t[251404]={d={{"Maraudon",49,49,"Celebras el Maldito",5},{"Zul'Farrak",46,48,"Jefe Ukorz Cabellarena y Ruuzlu",1,1},{"Profundidades de Roca Negra",55,55,"Falange",2,1},{"Templo Sumergido",54,54,"Jammal'an el Profeta",2,1}}}
t[251405]={d={{"Profundidades de Roca Negra",51,55,"Lord Roccor y Falange",2,1},{"Templo Sumergido",50,52,"Hukku y Atal'alarion",2,1},{"Maraudon",50,50,"Manitas Gizlock",4,1},{"Zul'Farrak",46,48,"Jefe Ukorz Cabellarena y Médico brujo Zum'rah",1,1}}}
t[251406]={d={{"Templo Sumergido",52,52,"Morphaz y Hukku",3,1},{"Zul'Farrak",46,48,"Jefe Ukorz Cabellarena y Médico brujo Zum'rah",2,1}}}
t[251407]={d={{"Maraudon",49,51,"Celebras el Maldito y Princesa Theradras",2,1},{"Zul'Farrak",46,46,"Médico brujo Zum'rah y Ruuzlu",0.9,1}}}
t[251413]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251414]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251415]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251416]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251417]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251418]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251419]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251420]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251421]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251422]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251423]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251424]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251425]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251426]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251427]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251428]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251429]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251430]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251431]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251432]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,4}}
t[251433]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251434]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251435]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251436]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251437]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251438]={d={{"Azshara",46,47,"Exanimato Altonato",3,1}}}
t[251439]={d={{"La Garganta de Fuego",47,48,"Capataz Hierro Negro",2,1}}}
t[251440]={d={{"Frondavil",48,49,"Guerrero Muertobosque y Jardinero Muertobosque",2,1}}}
t[251441]={d={{"Azshara",52,53,"Reivindicador elfo de sangre",1,1}}}
t[251442]={d={{"Frondavil",52,53,"Traidor Fuego de Jade y Tramposo Fuego de Jade",1,1}}}
t[251443]={d={{"Cuna del Invierno",56,59,"Lechubestia rabiosa y Lechubestia enloquecida",2,1}}}
t[251444]={d={{"Tierras de la Peste del Este",53,56,"Cachorro de can de peste y Murcipeste nocivo",2,1}}}
t[251445]={d={{"Tierras de la Peste del Oeste",55,56,"Paladín Escarlata y Centinela Escarlata",0}}}
t[251446]={d={{"Monte Hyjal",57,59,"Ventobruja Alagusano",2,1}}}
t[251447]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={120,5}}
t[251448]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={120,5}}
t[251449]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={120,5}}
t[251451]={d={{"Cumbre de Roca Negra",58,59,"Veterano Hacha de Sangre",2,1}}}
t[251452]={d={{"La Masacre",57,58,"Tosco Gordok",1,1}}}
t[251454]={d={{"Sierra Espolón",16,17,"Vigilapiedras Gogger",2,1},{"Mulgore",16,17,"Vigilapiedras Gogger",2,1}}}
t[251455]={d={{"Vallefresno",21,21,"Déspota de la Facción Oscura",0}}}
t[251456]={d={{"Vallefresno",26,27,"Clamainferno Almaumbría",0}}}
t[251457]={d={{"Las Mil Agujas",32,33,"Vitropiel Piedra de sal",2,1}}}
t[251458]={v={{"Gorhak","Desolace",66.2,79.4},{"Molkar","Desolace",35.7,92.2}},m={{"Hachas de hierro grandes... No, gigantes","Desolace",30}}}
t[251459]={d={{"Marjal Revolcafango",36,37,"Correcostas Ancalodo",0}}}
t[251460]={v={{"Martha Wellsworth","Claros del Río",64.2,84.1}},vh={},mh={{"Paso dos: más roca","Claros del Río",38}}}
t[251461]={d={{"Tierras Inhóspitas",39,40,"Cascahuesos Grutacanto",0.7,1}}}
t[251462]={d={{"Feralas",40,41,"Bastardo Zarpaleña",0.6,1}}}
t[251463]={d={{"Pantano de las Penas",36,37,"Cazador Perdido",2,1}}}
t[251464]={d={{"Feralas",42,43,"Tosco Gordunni",2,1}}}
t[251465]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251466]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,5}}
t[251467]={d={{"Profundidades de Roca Negra",52,53,"Soldado Yunque Colérico",0.9,1}}}
t[251468]={v={{"Pexmit","Monte Hyjal",58.8,34}},m={{"Manos a la forja","Monte Hyjal",54}},mh={}}
t[251469]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",6}}
t[251470]={v={{"Meilosh","Frondavil",65.7,2.8}},r={"los Fauces de Madera",6}}
t[251471]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={120,5}}
t[251524]={j={"Pesca",0},p={{"Montañas Crestagrana","Cascadas Petravista",51,150,0}}}
t[251526]={d={{"Montañas Crestagrana",17,21,"Avanzado Roca Negra y Cría de dragón Negro",0},{"Páramos de Poniente",16,17,"Gran dentosangre",0}}}
t[252452]={m={{"Borceguí","Vega de Tuercespina",31}}}
t[252761]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252762]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252763]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252764]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252765]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252766]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252767]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252768]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252769]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252770]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252771]={d={{"Cuevas de los Lamentos",20,20,"Lady Anacondra y Kresh",0},{"Minas de la Muerte",19,20,"Rhahk'Zor y Cocinitas",0},{"Castillo de Colmillo Oscuro",19,21,"Corcel nefasto y Cargador de las Sombras",0}}}
t[252772]={d={{"Castillo de Colmillo Oscuro",19,20,"Corcel nefasto",3}}}
t[252773]={d={{"Minas de la Muerte",19,19,"Rhahk'Zor",3},{"Sima Ígnea",16,16,"Jergosh el Convocador",2,1}}}
t[252774]={d={{"Cuevas de los Lamentos",20,20,"Lady Anacondra",2,1},{"Castillo de Colmillo Oscuro",20,20,"Rethilgore",2,1}}}
t[252775]={d={{"Minas de la Muerte",19,20,"Cocinitas y Rhahk'Zor",3,1},{"Cuevas de los Lamentos",20,20,"Lord Cobrahn y Kresh",2,1},{"Sima Ígnea",16,16,"Ogglesílex",2,1}}}
t[252776]={d={{"Sima Ígnea",16,16,"Ogglesílex",2,1},{"Castillo de Colmillo Oscuro",20,20,"Rethilgore",2,1}}}
t[252777]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252778]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252779]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252780]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252781]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252782]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252783]={v={{"Jillian Peletero","Ciudad de Ventormenta",71.6,62.8},{"Bombus Bueneje","Forjaz",39.6,34.5}},vh={{"Tamar","Orgrimmar",63,45.5},{"Joseph Moore","Entrañas",70.1,58.4}}}
t[252784]={v={{"Jillian Peletero","Ciudad de Ventormenta",71.6,62.8},{"Bombus Bueneje","Forjaz",39.6,34.5}},vh={{"Tamar","Orgrimmar",63,45.5},{"Joseph Moore","Entrañas",70.1,58.4}}}
t[252786]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252787]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252788]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252789]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252790]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252791]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252792]={d={{"Cuevas de los Lamentos",21,21,"Lord Pythas y Lord Serpentis",3,1},{"Minas de la Muerte",21,21,"Edwin VanCleef",3},{"Cavernas de Brazanegra",25,25,"Lady Sarevess",2,1},{"Castillo de Colmillo Oscuro",24,24,"Barón Filargenta",2,1}}}
t[252793]={d={{"Castillo de Colmillo Oscuro",20,21,"Cargador de las Sombras",4},{"Cavernas de Brazanegra",25,25,"Ghamoo-ra",2,1}}}
t[252794]={d={{"Castillo de Colmillo Oscuro",24,25,"Capitán Juramorte y Barón Filargenta",3,1},{"Minas de la Muerte",21,21,"Edwin VanCleef",3},{"Cuevas de los Lamentos",21,21,"Lord Pythas",2,1}}}
t[252795]={d={{"Mazmorras de Ventormenta",24,24,"Targor el Pavoroso",2,1},{"Castillo de Colmillo Oscuro",24,24,"Odo el Cegato",3},{"Cavernas de Brazanegra",25,25,"Lady Sarevess",2,1},{"Cuevas de los Lamentos",21,21,"Lord Pythas",2,1}}}
t[252796]={d={{"Castillo de Colmillo Oscuro",25,25,"Fenrus el Devorador y Maestro de lobos Nandos",3,1},{"Cavernas de Brazanegra",25,25,"Lady Sarevess y Ghamoo-ra",2,1},{"Cuevas de los Lamentos",21,21,"Lord Serpentis",2,1}}}
t[252797]={d={{"Mazmorras de Ventormenta",24,24,"Targor el Pavoroso",2,1},{"Cuevas de los Lamentos",21,21,"Verdan el Eterno y Skum",3,1},{"Castillo de Colmillo Oscuro",25,25,"Fenrus el Devorador y Maestro de lobos Nandos",3,1},{"Cavernas de Brazanegra",25,25,"Ghamoo-ra",2,1}}}
t[252798]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252799]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252800]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252801]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252802]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252803]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252804]={d={{"Vallefresno",22,23,"Venado Necraste",0}}}
t[252805]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252806]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252807]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252808]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252809]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252810]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252811]={v={{"Saenorion","Darnassus",63.7,22.3}},vh={{"Mahu","Cima del Trueno",43.8,45.1},{"Jangdor Zanco Veloz","Feralas",74.4,42.9}}}
t[252812]={v={{"Saenorion","Darnassus",63.7,22.3}},vh={{"Mahu","Cima del Trueno",43.8,45.1},{"Jangdor Zanco Veloz","Feralas",74.4,42.9}}}
t[252814]={d={{"Horado Rajacieno",33,33,"Agathelos el Furioso",5,1},{"Monasterio Escarlata",32,34,"Mago sangriento Thalnos y Interrogador Vishas",2,1},{"Gnomeregan",32,32,"Golpeamasa 9-60",3}}}
t[252815]={d={{"Monasterio Escarlata",32,34,"Interrogador Vishas y Maestro de canes Loksey",2,1},{"Horado Rajacieno",33,33,"Charlga Filonavaja",2,1}}}
t[252816]={d={{"Horado Rajacieno",28,33,"Roogug y Charlga Filonavaja",3,1},{"Monasterio Escarlata",34,34,"Maestro de canes Loksey",3,1},{"Cavernas de Brazanegra",26,28,"Aku'mai y Gelihast",2,1}}}
t[252817]={d={{"Mazmorras de Ventormenta",27,28,"Hamhock y Kam Furiahonda",3,1},{"Cavernas de Brazanegra",26,26,"Gelihast",4,1},{"Monasterio Escarlata",32,32,"Interrogador Vishas",2,1}}}
t[252818]={d={{"Gnomeregan",30,32,"Golpeamasa 9-60 y Radiactivo viscoso",3,1},{"Cavernas de Brazanegra",26,26,"Gelihast",2,1},{"Horado Rajacieno",33,33,"Charlga Filonavaja",2,1},{"Monasterio Escarlata",34,34,"Mago sangriento Thalnos",2,1}}}
t[252819]={d={{"Cavernas de Brazanegra",26,28,"Viejo Serra'kis y Aku'mai",2,1},{"Gnomeregan",32,34,"Mekigeniero Termochufe y Electrocutor 6000",3,1}}}
t[252820]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252821]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252822]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252823]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252824]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252825]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={30,3}}
t[252826]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252827]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252828]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252829]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252830]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252831]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252832]={v={{"Abuela Bueneje","Forjaz",39.2,33.6}},vh={}}
t[252833]={v={{"Gorhak","Desolace",66.2,79.4},{"Molkar","Desolace",35.7,92.2}},m={{"Técnica de cuero","Desolace",30}}}
t[252834]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252836]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252837]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252838]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252839]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252840]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252841]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252842]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252843]={d={{"Uldaman",44,45,"Vigilante pétreo anciano y Grimlok",3,1},{"Zul'Farrak",45,46,"Ánima de polvo y Theka el Mártir",2,1},{"Monasterio Escarlata",42,42,"Comandante Escarlata Mograine",2,1}}}
t[252844]={d={{"Zul'Farrak",45,45,"Ánima de polvo y Sargento Bly",2,1}}}
t[252845]={d={{"Uldaman",44,45,"Vigilante pétreo anciano y Galgann Flamartillo",3,1}}}
t[252846]={d={{"Zul'Farrak",45,45,"Sandarr Asaltadunas y Zerillis",4,1},{"Uldaman",44,45,"Vigilante pétreo anciano y Grimlok",3,1}}}
t[252847]={d={{"Uldaman",44,44,"Vigilante pétreo anciano",3},{"Zahúrda Rajacieno",40,40,"Glotón",3},{"Monasterio Escarlata",42,42,"Alta inquisidora Melenablanca",2,1}}}
t[252848]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252849]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252850]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252851]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252852]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252853]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252854]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252855]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252856]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252857]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252858]={d={{"Azshara",45,46,"Aparecida Altonato",1,1}}}
t[252859]={d={{"La Garganta de Fuego",47,48,"Capataz Hierro Negro",0.8,1}}}
t[252860]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252861]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252862]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252863]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252864]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252865]={d={{"Frondavil",53,54,"Chamán Muertobosque",0}}}
t[252866]={d={{"Frondavil",48,49,"Guerrero Muertobosque",1,1}}}
t[252867]={d={{"Maraudon",49,51,"Celebras el Maldito y Princesa Theradras",2,1},{"Templo Sumergido",53,53,"Guadañasueños",2,1},{"Zul'Farrak",46,46,"Theka el Mártir",0.9,1}}}
t[252868]={d={{"Templo Sumergido",50,55,"Sombra de Eranikus y Atal'alarion",3,1},{"Maraudon",48,51,"Latisable y Princesa Theradras",2,1},{"Zul'Farrak",46,48,"Antu'sul y Theka el Mártir",1,1}}}
t[252869]={d={{"Maraudon",48,50,"Latisable y Escamapodrida",2,1},{"Templo Sumergido",53,54,"Guadañasueños y Jammal'an el Profeta",2,1},{"Zul'Farrak",46,48,"Ruuzlu y Antu'sul",1,1},{"Profundidades de Roca Negra",52,52,"Alto Interrogador Gerstahn",2,1}}}
t[252870]={d={{"Maraudon",48,50,"Latisable y Escamapodrida",4,1},{"Templo Sumergido",52,52,"Hukku",3},{"Profundidades de Roca Negra",54,54,"Finoso Virunegro",2,1}}}
t[252871]={d={{"Templo Sumergido",52,52,"Hukku",5},{"Profundidades de Roca Negra",52,52,"Alto Interrogador Gerstahn",2,1},{"Maraudon",51,51,"Princesa Theradras",2,1},{"Zul'Farrak",46,46,"Médico brujo Zum'rah",0.9,1}}}
t[252872]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252873]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252874]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252875]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252876]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252877]={v={{"Pexmit","Monte Hyjal",58.8,34}},mh={{"Pieles para días crueles","Monte Hyjal",54}}}
t[252878]={d={{"Cráter de Un'Goro",50,52,"Moco primigenio",3,1}}}
t[252879]={d={{"Frondavil",51,52,"Bestia entrópica",0.8,1}}}
t[252880]={d={{"Tierras de la Peste del Oeste",50,52,"Buitre carroñero",4}}}
t[252881]={d={{"Tierras de la Peste del Oeste",52,53,"Cazador Escarlata",0}}}
t[252882]={d={{"Cráter de Un'Goro",53,54,"Elemental agostador",0.6,1}}}
t[252883]={d={{"Las Tierras Devastadas",52,53,"Matón Sombra Jurada",0.7,1}},m={{"Técnica de cuero","Desolace",30}}}
t[252884]={d={{"Tierras de la Peste del Este",53,54,"Soldado de la Plaga",1,1}}}
t[252885]={d={{"Tierras de la Peste del Este",54,56,"Gárgola pútrida",3,1}}}
t[252886]={d={{"Azshara",53,54,"Maestro de batalla Látigo de Ira",0}}}
t[252887]={d={{"Las Estepas Ardientes",52,53,"Duente flamante",0}}}
t[252888]={d={{"Las Estepas Ardientes",55,56,"Soldado Roca Negra",1,1}}}
t[252889]={d={{"Paso de la Muerte",55,56,"Sombra de los cielos",0}}}
t[252890]={d={{"Cuna del Invierno",55,56,"Vigía del cubil Nevada",2,1}}}
t[252891]={d={{"La Masacre",54,55,"Antárbol Combadera",4,1}}}
t[252892]={d={{"Feralas",52,53,"Ogro mago Gordok",3,1}}}
t[252894]={d={{"La Masacre",58,59,"Bullidor Eldreth",0}}}
t[252895]={d={{"Cumbre de Roca Negra",56,57,"Conjurador Pirotigma",0}}}
t[252896]={d={{"Uldaman",45,45,"Grimlok",3},{"Monasterio Escarlata",40,40,"Herod",2,1}}}
t[252897]={d={{"Monasterio Escarlata",40,42,"Herod y Alta inquisidora Melenablanca",2,1},{"Uldaman",44,45,"Vigilante pétreo anciano y Galgann Flamartillo",3,1},{"Zahúrda Rajacieno",40,40,"Glotón",3}}}
t[252898]={d={{"Zul'Farrak",45,45,"Sargento Bly",2,1}}}
t[252899]={d={{"Zahúrda Rajacieno",40,41,"Morrandrajos y Amnennar el Gélido",4,1},{"Monasterio Escarlata",42,42,"Alta inquisidora Melenablanca",2,1}}}
t[252900]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252901]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252902]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252903]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={60,4}}
t[252904]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252905]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252906]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252907]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252908]={d={{"Tanaris",45,46,"Ogro Machacaduna",0}}}
t[252909]={d={{"Feralas",46,47,"Yeti Cicatriz de Rabia",4,1}}}
t[252910]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252911]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252912]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252913]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252914]={d={{"Cráter de Un'Goro",48,49,"Ravasaurio",2,1}}}
t[252915]={d={{"La Garganta de Fuego",47,49,"Incendosaurio",2,1}}}
t[252916]={d={{"Feralas",49,50,"Tronador Groddoc",0}}}
t[252917]={d={{"Pantano de las Penas",50,50,"Voz del pantano",0},{"Las Tierras Devastadas",50,50,"Voz del pantano",0}}}
t[252918]={d={{"Templo Sumergido",52,55,"Sombra de Eranikus y Hukku",3,1},{"Zul'Farrak",46,46,"Theka el Mártir y Médico brujo Zum'rah",1,1},{"Uldaman",47,47,"Archaedas",2,1},{"Profundidades de Roca Negra",54,54,"Finoso Virunegro",2,1}}}
t[252919]={d={{"Maraudon",49,51,"Celebras el Maldito y Princesa Theradras",4,1},{"Profundidades de Roca Negra",52,52,"Alto Interrogador Gerstahn",2,1},{"Templo Sumergido",55,55,"Sombra de Eranikus",2,1},{"Zul'Farrak",46,48,"Theka el Mártir y Jefe Ukorz Cabellarena",0.9,1}}}
t[252920]={d={{"Profundidades de Roca Negra",52,52,"Alto Interrogador Gerstahn",2,1},{"Maraudon",51,51,"Princesa Theradras",2,1},{"Zul'Farrak",46,46,"Ruuzlu",0.8,1}}}
t[252921]={d={{"Templo Sumergido",50,52,"Morphaz y Atal'alarion",2,1},{"Maraudon",48,48,"Latisable y Noxxion",2,1},{"Zul'Farrak",48,48,"Jefe Ukorz Cabellarena y Antu'sul",1,1},{"Profundidades de Roca Negra",52,52,"Maestro de canes Grebmar",3}}}
t[252922]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252923]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252924]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252925]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252926]={d={{"Frondavil",51,52,"Adepto Jaedenar",2,1}}}
t[252927]={d={{"Cráter de Un'Goro",51,52,"Trepador de alquitrán",0.8,1}}}
t[252928]={d={{"Las Tierras Devastadas",51,52,"Cultor Sombra Jurada",0.6,1}}}
t[252929]={d={{"Azshara",51,53,"Perito elfo de sangre y Defensor elfo de sangre",1,1}}}
t[252930]={d={{"Tierras de la Peste del Oeste",51,52,"Hechicero esquelético",0}}}
t[252931]={d={{"Las Tierras Devastadas",52,53,"Adepta Sombra Jurada",4,1}}}
t[252932]={d={{"Azshara",51,52,"Sirena Látigo de Ira",1,1}}}
t[252933]={v={{"Pexmit","Monte Hyjal",58.8,34}},mh={{"Pieles para días crueles","Monte Hyjal",54}}}
t[252934]={d={{"Tierras de la Peste del Este",53,55,"Fustamusgo sin vida",0}}}
t[252935]={d={{"Tierras de la Peste del Este",55,56,"Can de peste",0.9,1}}}
t[252936]={d={{"Paso de la Muerte",55,57,"Ogro mago Vientomuerto",0}}}
t[252937]={d={{"Stratholme",59,60,"Mago de batalla carmesí",8,1}}}
t[252939]={d={{"Cumbre de Roca Negra",60,61,"Asesino Puño Negro",4,1}}}
t[252940]={d={{"Scholomance",58,60,"Investigador espectral",2,1}}}
t[252941]={v={{"Daniel Hilvanante","Montañas Crestagrana",10,72.6}},vh={{"Patani","Los Baldíos",49.6,29.7}},f={90,5}}
t[252942]={vh={{"Jangdor Zanco Veloz","Feralas",74.4,42.9}}}
t[253665]={v={{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8},{"Antonio Bolero","Ciudad de Ventormenta",53.5,81.9}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Darah","Orgrimmar",63.5,50.5}}}
t[253668]={v={{"Alexandra Bolero","Ciudad de Ventormenta",53.1,81.8},{"Antonio Bolero","Ciudad de Ventormenta",53.5,81.9}},vh={{"Borya","Orgrimmar",63.1,51.5},{"Darah","Orgrimmar",63.5,50.5}}}
t[253890]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253892]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253894]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253896]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253898]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253900]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253902]={d={{"Minas de la Muerte",20,20,"Capitán Verdetez",3}}}
t[253904]={d={{"Cuevas de los Lamentos",20,20,"Lady Anacondra",2,1},{"Minas de la Muerte",19,20,"Don Mamporro y Rhahk'Zor",3,1},{"Sima Ígnea",16,16,"Jergosh el Convocador y Taragaman el Hambriento",2,1}}}
t[253906]={d={{"Cuevas de los Lamentos",20,20,"Lady Anacondra y Kresh",0},{"Minas de la Muerte",19,20,"Cocinitas y Rhahk'Zor",0},{"Castillo de Colmillo Oscuro",19,21,"Corcel nefasto y Cargador de las Sombras",0}}}
t[253908]={d={{"Cuevas de los Lamentos",20,20,"Dragón feérico descarriado y Lord Cobrahn",3,1},{"Castillo de Colmillo Oscuro",19,20,"Corcel nefasto",3},{"Minas de la Muerte",19,19,"Rhahk'Zor",3}}}
t[253910]={d={{"Minas de la Muerte",20,20,"Gilnid",3},{"Sima Ígnea",16,16,"Ogglesílex",2,1},{"Cuevas de los Lamentos",20,20,"Lord Cobrahn",2,1}}}
t[253912]={d={{"Cuevas de los Lamentos",20,20,"Lady Anacondra",2,1},{"Minas de la Muerte",19,19,"Rhahk'Zor",3}}}
t[253914]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253916]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253918]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253920]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253922]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253924]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253926]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253928]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253930]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253932]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253934]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253936]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253938]={d={{"Castillo de Colmillo Oscuro",25,25,"Maestro de lobos Nandos",2,1},{"Cavernas de Brazanegra",25,25,"Ghamoo-ra",2,1}}}
t[253940]={d={{"Castillo de Colmillo Oscuro",24,24,"Barón Filargenta y Comandante Vallefont",2,1}}}
t[253942]={d={{"Mazmorras de Ventormenta",24,24,"Targor el Pavoroso",2,1},{"Cavernas de Brazanegra",25,25,"Lady Sarevess y Ghamoo-ra",2,1},{"Cuevas de los Lamentos",21,21,"Lord Serpentis",2,1}}}
t[253944]={d={{"Castillo de Colmillo Oscuro",24,24,"Odo el Cegato y Barón Filargenta",2,1}}}
t[253946]={d={{"Mazmorras de Ventormenta",24,24,"Targor el Pavoroso",2,1},{"Castillo de Colmillo Oscuro",22,24,"Barón Filargenta y Zarpador el Carnicero",2,1},{"Cuevas de los Lamentos",21,21,"Verdan el Eterno",2,1}}}
t[253948]={d={{"Castillo de Colmillo Oscuro",22,22,"Zarpador el Carnicero",2,1}}}
t[253950]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253952]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253954]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253956]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253958]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253960]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253962]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253964]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253966]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253968]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253970]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253972]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253974]={v={{"Gorhak","Desolace",66.2,79.4},{"Molkar","Desolace",35.7,92.2}},m={{"Necesito un sastre","Desolace",30}}}
t[253976]={d={{"Gnomeregan",32,32,"Electrocutor 6000",5,1},{"Horado Rajacieno",32,32,"Señor Supremo Colmicarnero",2,1}}}
t[253978]={d={{"Gnomeregan",34,34,"Mekigeniero Termochufe",3},{"Monasterio Escarlata",32,32,"Interrogador Vishas",2,1}}}
t[253980]={d={{"Monasterio Escarlata",34,34,"Maestro de canes Loksey",2,1}}}
t[253982]={d={{"Horado Rajacieno",32,32,"Señor Supremo Colmicarnero",2,1},{"Cavernas de Brazanegra",28,28,"Aku'mai",2,1},{"Monasterio Escarlata",34,34,"Maestro de canes Loksey",2,1}}}
t[253984]={d={{"Gnomeregan",32,32,"Golpeamasa 9-60",3},{"Mazmorras de Ventormenta",27,27,"Kam Furiahonda",3},{"Cavernas de Brazanegra",26,26,"Gelihast",2,1}}}
t[253986]={d={{"Horado Rajacieno",28,30,"Roogug y Aggem Malaespina",3,1},{"Mazmorras de Ventormenta",28,28,"Hamhock",3},{"Cavernas de Brazanegra",26,26,"Gelihast",2,1},{"Monasterio Escarlata",32,32,"Interrogador Vishas",2,1}}}
t[253988]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253990]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253992]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253994]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253996]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[253998]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={30,3}}
t[254000]={d={{"Las Mil Agujas",29,30,"Supervisor Gravamorro",0}}}
t[254014]={d={{"Tierras Altas de Arathi",30,31,"Trol Secacorteza",0}}}
t[254016]={d={{"Desolace",35,36,"Bruja de mar Filozante",2,1}}}
t[254018]={d={{"Vega de Tuercespina",34,35,"Místico Sangrapellejo",2,1}}}
t[254020]={d={{"Marjal Revolcafango",35,35,"Múrloc Ancalodo",3}}}
t[254022]={d={{"Vega de Tuercespina",36,37,"Oráculo Escama de Sal",3}}}
t[254024]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254026]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254028]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254030]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254032]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254034]={d={{"Tierras Inhóspitas",36,37,"Místico Rotapolvo",0}}}
t[254036]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254038]={d={{"Zul'Farrak",45,45,"Zerillis",5,1},{"Monasterio Escarlata",40,42,"Comandante Escarlata Mograine y Alto inquisidor Ribalimpia",2,1},{"Zahúrda Rajacieno",40,40,"Glotón",3}}}
t[254040]={d={{"Uldaman",42,45,"Centinela Obsidiano y Grimlok",3,1},{"Zahúrda Rajacieno",41,41,"Amnennar el Gélido",2,1},{"Zul'Farrak",46,46,"Theka el Mártir",0.9,1}}}
t[254042]={d={{"Zul'Farrak",45,45,"Sandarr Asaltadunas y Zerillis",3,1},{"Monasterio Escarlata",42,42,"Alta inquisidora Melenablanca y Comandante Escarlata Mograine",2,1}}}
t[254044]={d={{"Uldaman",45,45,"Grimlok",3},{"Monasterio Escarlata",40,40,"Alto inquisidor Ribalimpia",2,1},{"Zul'Farrak",46,46,"Theka el Mártir",0.9,1}}}
t[254046]={d={{"Zul'Farrak",45,45,"Ánima de polvo y Zerillis",3,1}}}
t[254048]={d={{"Uldaman",44,44,"Vigilante pétreo anciano",3},{"Zahúrda Rajacieno",39,39,"Mordresh Ojo de Fuego",2,1}}}
t[254050]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254052]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254054]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254056]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254058]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254060]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254062]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254064]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254066]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254068]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254070]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254072]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254074]={d={{"Azshara",45,47,"Tramposo Haldarr",0}}}
t[254076]={d={{"La Garganta de Fuego",47,49,"Elemental del infierno",2,1}}}
t[254078]={d={{"Tierras del Interior",46,47,"Veritas Vilrama",0.9,1}}}
end
do local t = G.Fuentes
t[254080]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254082]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254084]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254086]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254088]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254090]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254092]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={60,4}}
t[254094]={d={{"Feralas",48,49,"Ancestro Cicatriz de Rabia",0}}}
t[254096]={d={{"Templo Sumergido",52,53,"Morphaz y Guadañasueños",2,1},{"Zul'Farrak",46,48,"Antu'sul y Médico brujo Zum'rah",2,1}}}
t[254098]={d={{"Templo Sumergido",50,53,"Atal'alarion y Guadañasueños",2,1},{"Profundidades de Roca Negra",52,52,"Maestro de canes Grebmar",3},{"Zul'Farrak",46,48,"Ruuzlu y Jefe Ukorz Cabellarena",1,1},{"Maraudon",50,50,"Manitas Gizlock",2,1}}}
t[254100]={d={{"Zul'Farrak",46,48,"Antu'sul y Médico brujo Zum'rah",1,1},{"Profundidades de Roca Negra",55,55,"Falange",2,1}}}
t[254102]={d={{"Zul'Farrak",48,48,"Jefe Ukorz Cabellarena",0.8,1}}}
t[254104]={d={{"Zul'Farrak",46,46,"Médico brujo Zum'rah y Ruuzlu",3,1},{"Templo Sumergido",50,53,"Atal'alarion y Guadañasueños",2,1},{"Profundidades de Roca Negra",52,55,"Maestro de canes Grebmar y Falange",3,1},{"Maraudon",49,49,"Celebras el Maldito",3}}}
t[254106]={d={{"Maraudon",50,51,"Manitas Gizlock y Princesa Theradras",2,1},{"Zul'Farrak",46,46,"Theka el Mártir y Médico brujo Zum'rah",1,1}}}
t[254108]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={90,5}}
t[254110]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={90,5}}
t[254112]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={90,5}}
t[254114]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={90,5}}
t[254116]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={90,5}}
t[254118]={v={{"Mivin Tejesombra","Montañas Crestagrana",10,72.8}},vh={{"Jim'bek","Los Baldíos",49.6,29.5}},f={90,5}}
t[254120]={d={{"Tierras de la Peste del Oeste",52,54,"Terror esquelético",0}}}
t[254122]={d={{"Cuna del Invierno",54,55,"Altonato sufrido",0}}}
t[254124]={v={{"Pexmit","Monte Hyjal",58.8,34}},mh={{"Remendar el tejido social","Monte Hyjal",57}}}
t[254126]={d={{"Frondavil",52,53,"Vapuleador Troncoferro",0}}}
t[254128]={d={{"Las Tierras Devastadas",54,55,"Brujo Machacamiedo",1,1}}}
t[254130]={d={{"Tierras de la Peste del Este",55,56,"Devastador de peste",0}}}
t[254132]={d={{"Silithus",55,56,"Druida torturado",0}}}
t[254134]={v={{"Dala Faucejusta","Monte Hyjal",21.1,78.5}}}
t[254136]={d={{"Frondavil",55,55,"Protector marchito",0}}}
t[254138]={d={{"Tierras de la Peste del Oeste",55,56,"Necrófago abrasador",1,1}}}
t[254140]={d={{"Stratholme",60,61,"Eructaveneno",2,1}}}
t[254681]={d={{"Desolace",39,40,"Agitadora Maraudine",0}}}
t[254682]={v={{"Gorhak","Desolace",66.2,79.4},{"Molkar","Desolace",35.7,92.2}},m={{"Necesito un sastre","Desolace",30}}}
t[254684]={d={{"Marjal Revolcafango",43,44,"Clamallamas Pirocabello",0}}}
t[254685]={d={{"La Garganta de Fuego",43,45,"Araña Cristalderma",1,1}}}
t[254686]={d={{"Feralas",44,45,"Guardia serpiente Crestafuria",3,1}}}
t[255007]={d={{"Páramos de Poniente",11,15,"Vigía de la cosecha y Gólem de la cosecha",28,1},{"Bosque del Ocaso",17,18,"Segador de la cosecha",7}}}
t[255645]={d={{"Tanaris",40,47,"Acechadunas escórpido y Cazador escórpido",1,1},{"Las Tierras Devastadas",50,51,"Aguijonero Scorpok",1,1}}}
t[255721]={mh={{"Reabastecimiento médico","Tierras Altas de Arathi",30}}}
t[255723]={d={{"Tierras Altas de Arathi",31,32,"Mercenario de la Hermandad",14,1}}}
t[255724]={d={{"Bosque del Ocaso",26,27,"Encantador Defias",2,1}}}
t[255725]={d={{"Feralas",44,45,"Chamán Gordunni",11,1}}}
t[255726]={d={{"Tierras Inhóspitas",35,36,"Tunelador de Forjatiniebla",8,1}}}
t[255727]={d={{"Montañas de Alterac",36,37,"Avizor de la Hermandad",11,1}}}
t[255728]={d={{"Pantano de las Penas",36,37,"Habitabosta Perdido",8,1}}}
t[255729]={v={{"Pexmit","Monte Hyjal",58.8,34}},mh={{"Descanso sin dolor","Elderwild",57}}}
t[255731]={m={{"Tintura transmutada","Azshara",47}}}
t[263509]={m={{"Reponer de alacenas","Isla de Zephras",6}}}
t[263511]={m={{"Reponer de alacenas","Isla de Zephras",6}}}
t[263512]={m={{"Temporada de cangrejos","Isla de Zephras",9}}}
t[263513]={m={{"Temporada de cangrejos","Isla de Zephras",9}}}
t[264201]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={45,3}}
t[264202]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={45,3}}
t[264203]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={45,3}}
t[264204]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={45,3}}
t[264205]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={45,3}}
t[264206]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={45,3}}
t[264207]={d={{"Claros de Tirisfal",29,30,"Explorador Escarlata",0}}}
t[264208]={d={{"Los Humedales",30,31,"Demoledor Hierro Negro",0}}}
t[264209]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[264210]={d={{"Vega de Tuercespina",34,35,"Minero de Ventura y Cía.",0}}}
t[264211]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[264212]={d={{"Tierras Altas de Arathi",38,39,"Chamán Puño de Roca",0}}}
t[264213]={d={{"Uldaman",40,41,"Geólogo Forjatiniebla",0}}}
t[264214]={d={{"La Garganta de Fuego",43,44,"Geólogo Hierro Negro",0}}}
t[264215]={d={{"Tanaris",40,41,"Ladrón Vagayermo",0.36}}}
t[264216]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={270,5}}
t[264217]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={270,5}}
t[264218]={d={{"Tierras del Interior",47,48,"Moco de jade",0.43}}}
t[264219]={d={{"Tanaris",46,48,"Tosco Machacaduna",3,1}}}
t[264220]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={270,5}}
t[264221]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={270,5}}
t[264222]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={270,5}}
t[264223]={d={{"Las Estepas Ardientes",53,55,"Caminafuego Thaurissan",0}}}
t[264224]={d={{"Las Estepas Ardientes",50,51,"Ogro Pirontraña",0}}}
t[264225]={d={{"Las Tierras Devastadas",57,58,"Brujo Vientomuerto",3,1},{"Paso de la Muerte",57,58,"Brujo Vientomuerto",3,1}}}
t[264226]={d={{"Tierras de la Peste del Este",57,58,"Guardia de la Plaga",2,1}}}
t[264227]={d={{"Tierras de la Peste del Este",59,60,"Abominación",6,1}}}
t[264228]={d={{"Frondavil",55,55,"Legionario Jaedenar",0}}}
t[264229]={d={{"Scholomance",58,60,"Tutor espectral",0}}}
t[264230]={d={{"Stratholme",59,60,"Inquisidor carmesí",0}}}
t[264231]={d={{"Azshara",55,57,"Rebanacabezas Faucenegra",0}}}
t[264232]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={360,5}}
t[264233]={v={{"Pexmit","Monte Hyjal",58.8,34}},m={{"Itching for a Fixing","Monte Hyjal",57}},mh={}}
t[264234]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={360,5}}
t[264235]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={360,5}}
t[264237]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={360,5}}
t[267341]={m={{"Mermelada de patadulce","Monte Hyjal",54}}}
t[269901]={v={{"Gorhak","Desolace",66.2,79.4},{"Molkar","Desolace",35.7,92.2}},m={{"Un cacharro para Warug","Desolace",30}}}
t[269903]={v={{"Molkar","Desolace",35.7,92.2}},m={{"Un cacharro para Warug","Desolace",35}}}
t[272941]={v={{"Erika Tate","Ciudad de Ventormenta",78.5,52.9},{"Emrul Riknussun","Forjaz",59.9,37.4}},vh={{"Xen'to","Orgrimmar",57.6,52.9},{"Ronald Burch","Entrañas",62.3,43.1}}}
t[273086]={d={{"Minas de la Muerte",20,20,"Gilnid",6}}}
t[273087]={d={{"Cuevas de los Lamentos",21,21,"Lord Serpentis",5,1}}}
t[273096]={d={{"Castillo de Colmillo Oscuro",22,22,"Zarpador el Carnicero",0}}}
t[273102]={d={{"Minas de la Muerte",20,20,"Cocinitas",6}}}
t[273103]={d={{"Horado Rajacieno",33,33,"Charlga Filonavaja",2,1}}}
t[273105]={d={{"Castillo de Colmillo Oscuro",24,24,"Comandante Vallefont",2,1}}}
t[273112]={d={{"Scholomance",62,62,"Ras Murmuhielo",5,1}}}
t[273113]={d={{"Profundidades de Roca Negra",57,57,"Señor Gólem Argelmach",2,1}}}
t[273115]={d={{"Cumbre de Roca Negra",59,59,"Intendente Zigris",2,1}}}
t[273121]={d={{"Scholomance",60,60,"Vectus",8,1}}}
t[273122]={d={{"Profundidades de Roca Negra",57,57,"Embajador Latifuego",2,1}}}
t[273124]={d={{"Stratholme",59,59,"Baronesa Anastari",6,1}}}
t[273125]={d={{"Scholomance",62,62,"Ras Murmuhielo",65,1}}}
t[273127]={d={{"Profundidades de Roca Negra",57,57,"Señor Gólem Argelmach",45,1}}}
t[273130]={d={{"Scholomance",60,60,"Vectus",48,1}}}
t[273131]={d={{"Stratholme",59,59,"Baronesa Anastari",51,1}}}
t[273952]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273953]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273954]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273955]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273956]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273957]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273958]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273959]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273960]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273961]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273962]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273963]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273964]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273965]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273966]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273967]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273968]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273969]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273970]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273971]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273972]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273973]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273974]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273975]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273976]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273977]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273978]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273979]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273980]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273981]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273982]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273983]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273984]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273985]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273986]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273987]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273988]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273989]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273990]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273991]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273992]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273993]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273994]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273995]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273996]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273997]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273998]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[273999]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274000]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274001]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274002]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274003]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274004]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274005]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274006]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274007]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274008]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274009]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274010]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274011]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274012]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274013]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274014]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274015]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274016]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274017]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274018]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274019]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[274049]={d={{"Gnomeregan",32,32,"Golpeamasa 9-60",11}}}
t[274277]={m={{"A Useful Concoction","Monte Hyjal",60}}}
t[274278]={m={{"A Useful Concoction","Monte Hyjal",60}}}
t[274279]={m={{"A Useful Concoction","Monte Hyjal",60}}}
t[274280]={m={{"A Useful Concoction","Monte Hyjal",60}}}
t[274389]={m={{"Choice Ammunition","Monte Hyjal",60}}}
t[274390]={m={{"Choice Ammunition","Monte Hyjal",60}}}
t[274391]={m={{"Dust to Dust","Monte Hyjal",60}}}
t[274392]={m={{"Dust to Dust","Monte Hyjal",60}}}
t[274393]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[274394]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[274395]={m={{"Dust to Dust","Monte Hyjal",60}}}
t[274398]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[274399]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[274400]={m={{"Dust to Dust","Monte Hyjal",60}}}
t[274401]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={240,5}}
t[274415]={v={{"Dala Faucejusta","Monte Hyjal",21.1,78.5}}}
t[274424]={v={{"Dala Faucejusta","Monte Hyjal",21.1,78.5}}}
t[274491]={v={{"Molkar","Desolace",35.7,92.2}}}
t[274972]={v={{"Fimbo Grasapuños","Claros del Río",79,54.2}},m={{"Sabores de mar","Claros del Río",40}}}
t[274977]={v={{"Martha Wellsworth","Claros del Río",64.2,84.1}},vh={},mh={{"Arrea a los palidentes","Claros del Río",38}}}
t[275580]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",4}}
t[275581]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",5}}
t[275582]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",5}}
t[275583]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",4}}
t[275584]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",5}}
t[275585]={v={{"Mishta","Silithus",49.9,36.3}},r={"el Círculo Cenarion",5}}
t[275586]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",4}}
t[275587]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",5}}
t[275588]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",5}}
t[275589]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",4}}
t[275590]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",5}}
t[275591]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",5}}
t[275592]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",4}}
t[275593]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",5}}
t[275594]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",5}}
t[275595]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",4}}
t[275596]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",5}}
t[275597]={v={{"Aendel Lanzavento","Silithus",62.6,49.8}},r={"el Círculo Cenarion",5}}
t[275598]={v={{"Vargus","Silithus",51.2,38.9}},r={"el Círculo Cenarion",4}}
t[275599]={v={{"Vargus","Silithus",51.2,38.9}},r={"el Círculo Cenarion",5}}
t[275600]={v={{"Vargus","Silithus",51.2,38.9}},r={"el Círculo Cenarion",5}}
t[275601]={v={{"Vargus","Silithus",51.2,38.9}},r={"el Círculo Cenarion",4}}
t[275602]={v={{"Vargus","Silithus",51.2,38.9}},r={"el Círculo Cenarion",5}}
t[275603]={v={{"Vargus","Silithus",51.2,38.9}},r={"el Círculo Cenarion",5}}
t[276542]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[276543]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[276544]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[276545]={v={{"Aisarra Noctuprado","Monte Hyjal",71,51.2}}}
t[276928]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276929]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276930]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276931]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276932]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276933]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276934]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276935]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276936]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276937]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276938]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276939]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276940]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276941]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276942]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276943]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276944]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276945]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276946]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276947]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276948]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276949]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276950]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276951]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276952]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276953]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276954]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276955]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276956]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276957]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276958]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276959]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276960]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276961]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276962]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276963]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276964]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276965]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276966]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276967]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276968]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276969]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276970]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276971]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276972]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276973]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276974]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",5}}
t[276975]={v={{"Vayn Ojolunar","Isla de Zephras",63.8,36}},r={"los Druidas Garra Nocturna",4}}
t[276976]={vh={{"Sutara Acechallanos","Mulgore",34.6,23}},r={"el Anillo de la Tierra",4}}
t[276977]={vh={{"Sutara Acechallanos","Mulgore",34.6,23}},r={"el Anillo de la Tierra",4}}
t[276978]={vh={{"Sutara Acechallanos","Mulgore",34.6,23}},r={"el Anillo de la Tierra",4}}
t[276979]={vh={{"Sutara Acechallanos","Mulgore",34.6,23}},r={"el Anillo de la Tierra",4}}
t[276980]={vh={{"Sutara Acechallanos","Mulgore",34.6,23}},r={"el Anillo de la Tierra",4}}
t[276981]={vh={{"Sutara Acechallanos","Mulgore",34.6,23}},r={"el Anillo de la Tierra",4}}
t[276982]={vh={{"Sutara Acechallanos","Mulgore",34.6,23}},r={"el Anillo de la Tierra",4}}
t[276983]={vh={{"Sutara Acechallanos","Mulgore",34.6,23}},r={"el Anillo de la Tierra",4}}
t[276984]={v={{"Archimago Alvareaux","Montañas de Alterac",14,63.3}},vh={},r={"el Kirin Tor",4}}
t[276985]={v={{"Archimago Alvareaux","Montañas de Alterac",14,63.3}},vh={},r={"el Kirin Tor",4}}
t[276986]={v={{"Archimago Alvareaux","Montañas de Alterac",14,63.3}},vh={},r={"el Kirin Tor",4}}
t[276987]={v={{"Archimago Alvareaux","Montañas de Alterac",14,63.3}},vh={},r={"el Kirin Tor",4}}
t[276988]={v={{"Archimago Alvareaux","Montañas de Alterac",14,63.3}},vh={},r={"el Kirin Tor",4}}
t[276989]={v={{"Archimago Alvareaux","Montañas de Alterac",14,63.3}},vh={},r={"el Kirin Tor",4}}
t[276990]={v={{"Archimago Alvareaux","Montañas de Alterac",14,63.3}},vh={},r={"el Kirin Tor",4}}
t[276991]={v={{"Archimago Alvareaux","Montañas de Alterac",14,63.3}},vh={},r={"el Kirin Tor",4}}
t[277132]={m={{"Cosechar a los cosechadores","Páramos de Poniente",15}},mh={}}
t[277470]={d={{"Claros de Tirisfal",8,8,"Cosechador decrépito",21}},m={{"Cosechar a los cosechadores","Páramos de Poniente",15}},mh={}}
t[277673]={m={{"El herrero de la cantera","Dun Morogh",10}},mh={{"Un hacha espinosa","Durotar",10}}}
t[277716]={v={{"Saenorion","Darnassus",63.7,22.3}},vh={{"Flakk","Durotar",53,42}},mh={{"Las bestias de Monte del Trueno","Durotar",10}}}
t[280321]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[280322]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[280323]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[280325]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[280326]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[280327]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[280328]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[284870]={d={{"Montañas de Alterac",39,40,"Belicista Aplastacresta",0}}}
t[284871]={d={{"Monte Hyjal",58,59,"Centinela guardia vil",0.6,1}}}
t[285285]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={45,3}}
t[285286]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={180,4}}
t[285287]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={270,5}}
t[285288]={v={{"Fritz Fizzle","Montañas Crestagrana",10.4,74.3}},vh={{"Fundefusibles","Los Baldíos",49.8,29.7}},f={270,5}}
t[285289]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={30,3}}
t[285290]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={60,3}}
t[285291]={v={{"Stondry Martilloscuro","Montañas Crestagrana",10.4,74.7}},vh={{"Gor'mak","Los Baldíos",49.8,29.7}},f={90,3}}
t[289560]={v={{"Alynsia","Montañas Crestagrana",11.2,71.6}},vh={{"Beneris","Los Baldíos",49.7,29.8}},f={180,5}}
end
-- ---- lo que cobra un vendedor, en cobre y por unidad (prueba/cobra.py). Negativo: suele tener pocas.
-- Dato del juego: precio de compra de cada objeto en el cliente de WoW Forever, tomado de ForeverDB.
G.Cobra = { [85] = 62, [159] = 5, [193] = 48, [194] = 49, [195] = 36, [200] = 2270, [201] = 2278, [202] = 1714, [203] = 1147, [209] = 60, [210] = 45, [236] = 2795, [237] = 2805, [238] = 2112, [239] = 1413, [285] = 3555, [286] = 3229, [287] = 2441, [711] = 25, [714] = 32, [718] = 1614, [728] = 200, [765] = -40, [785] = -80, [787] = 5, [792] = 207, [793] = 139, [794] = 279, [795] = 280, [796] = 264, [797] = 176, [798] = 354, [799] = 355, [837] = 1124, [838] = 1128, [839] = 566, [840] = 853, [843] = 1077, [844] = 720, [845] = 1447, [846] = 1452, [847] = 1749, [848] = 1755, [849] = 1326, [850] = 883, [851] = 2023, [852] = 1739, [853] = 2409, [854] = 3022, [858] = -100, [922] = 12038, [923] = 8743, [924] = 10972, [925] = 7797, [926] = 9784, [927] = 6953, [928] = 9860, [929] = -300, [1179] = 25, [1194] = 104, [1196] = 2214, [1197] = 2666, [1198] = 2676, [1200] = 82, [1201] = 473, [1202] = 1839, [1205] = 100, [1478] = -250, [1645] = 400, [1707] = 200, [1708] = 200, [1710] = -500, [1835] = 31, [1836] = 31, [1839] = 184, [1840] = 185, [1843] = 725, [1844] = 728, [1845] = 877, [1846] = 880, [1849] = 1388, [1850] = 1393, [1852] = 1684, [1853] = 1690, [2024] = 6078, [2025] = 5304, [2026] = 6286, [2027] = 3815, [2028] = 5065, [2029] = 4419, [2030] = 5544, [2117] = 36, [2119] = 24, [2120] = 50, [2121] = 50, [2122] = 32, [2123] = 48, [2124] = 32, [2125] = 32, [2126] = 59, [2127] = 60, [2129] = 77, [2130] = 54, [2131] = 54, [2132] = 102, [2134] = 82, [2139] = 57, [2141] = 5223, [2142] = 2620, [2143] = 3944, [2144] = 2639, [2145] = 2648, [2146] = 4809, [2148] = 2907, [2149] = 4397, [2150] = 2930, [2151] = 2941, [2152] = 5906, [2153] = 5927, [2156] = 3077, [2158] = 2066, [2159] = 4148, [2160] = 4163, [2207] = 2390, [2208] = 3650, [2209] = 7115, [2289] = -350, [2319] = -200, [2320] = 10, [2321] = 100, [2324] = 25, [2325] = 1000, [2364] = 296, [2366] = 298, [2367] = 223, [2369] = 150, [2370] = 377, [2371] = 189, [2372] = 343, [2373] = 259, [2374] = 173, [2375] = 173, [2376] = 447, [2379] = 75, [2380] = 37, [2381] = 75, [2383] = 57, [2384] = 37, [2385] = 37, [2386] = 77, [2387] = 38, [2388] = 77, [2389] = 59, [2390] = 38, [2391] = 38, [2392] = 413, [2393] = 206, [2394] = 416, [2395] = 322, [2396] = 215, [2397] = 215, [2398] = 434, [2399] = 217, [2400] = 437, [2401] = 330, [2402] = 219, [2403] = 220, [2417] = 15673, [2418] = 15731, [2419] = 7894, [2420] = 11937, [2421] = 7952, [2422] = 7981, [2423] = 42770, [2424] = 21461, [2425] = 43077, [2426] = 32568, [2427] = 20146, [2428] = 20222, [2429] = 10138, [2431] = 10215, [2432] = 7690, [2434] = 5165, [2435] = 27683, [2437] = 27890, [2438] = 20996, [2440] = 14099, [2445] = 3433, [2446] = 6182, [2447] = -40, [2448] = 16158, [2449] = -80, [2451] = 43629, [2453] = -100, [2455] = -40, [2463] = 13695, [2464] = 6871, [2465] = 12477, [2467] = 9430, [2468] = 6310, [2469] = 6334, [2470] = 33952, [2471] = 17040, [2472] = 34211, [2473] = 25753, [2474] = 17233, [2475] = 17298, [2479] = 107, [2480] = 72, [2488] = 536, [2489] = 342, [2490] = 540, [2491] = 484, [2492] = 284, [2493] = 701, [2494] = 401, [2495] = 504, [2504] = 29, [2505] = 60, [2506] = 285, [2507] = 1751, [2509] = 414, [2510] = 41, [2511] = 1324, [2520] = 24628, [2521] = 30896, [2522] = 22548, [2523] = 28285, [2524] = 19192, [2525] = 26489, [2526] = 19336, [2527] = 29356, [2528] = 51836, [2529] = 65031, [2530] = 52219, [2531] = 56169, [2532] = 52608, [2533] = 61107, [2534] = 45431, [2535] = 61556, [2594] = -1500, [2596] = 120, [2604] = 50, [2605] = 100, [2612] = 163, [2613] = 607, [2614] = 1161, [2615] = 5091, [2616] = 2659, [2617] = 10991, [2618] = 26639, [2678] = 2, [2686] = -50, [2692] = 40, [2697] = 400, [2698] = 400, [2699] = 800, [2700] = 400, [2701] = 1600, [2723] = -50, [2880] = 100, [2889] = 240, [2894] = 50, [2901] = 10, [2946] = 299, [3013] = -100, [3023] = 3771, [3024] = 7098, [3025] = 18478, [3026] = 3812, [3027] = 6349, [3107] = 1830, [3111] = 42, [3131] = 299, [3135] = 1830, [3137] = 7593, [3277] = 150, [3355] = -200, [3356] = -120, [3357] = -300, [3358] = -700, [3371] = 4, [3372] = 40, [3385] = -120, [3466] = 2000, [3587] = 14314, [3588] = 14365, [3589] = 576, [3590] = 578, [3591] = 2097, [3592] = 2104, [3593] = 5477, [3594] = 5497, [3595] = 23, [3596] = 23, [3597] = 1081, [3598] = 1085, [3599] = 24, [3600] = 24, [3602] = 145, [3603] = 145, [3606] = 147, [3607] = 148, [3678] = 400, [3679] = 400, [3680] = 1600, [3681] = 1600, [3682] = 1600, [3683] = 1600, [3713] = 160, [3734] = 1600, [3735] = 1800, [3770] = 100, [3827] = -480, [3857] = 500, [3889] = 7922, [3890] = 10201, [3891] = 12284, [3892] = 21940, [3893] = 27523, [3894] = 29986, [3928] = -1000, [4234] = -600, [4289] = 50, [4291] = 500, [4304] = -1200, [4340] = 350, [4341] = 500, [4342] = 2500, [4355] = 1500, [4357] = -16, [4361] = -480, [4363] = -200, [4364] = -48, [4371] = -800, [4378] = 1400, [4382] = -2400, [4384] = 4000, [4389] = -3000, [4399] = -200, [4400] = 2000, [4404] = -100, [4470] = 38, [4471] = 135, [4536] = 5, [4592] = 4, [4605] = 25, [4609] = 1000, [4765] = 2877, [4766] = 2407, [4777] = 7040, [4778] = 7350, [4781] = 2735, [4782] = 2076, [4786] = 1393, [4788] = 2633, [4789] = 1998, [4790] = 4158, [4792] = 3279, [4793] = 3720, [4794] = 3515, [4795] = 3528, [4796] = 3540, [4797] = 4262, [4798] = 5832, [4799] = 3042, [4800] = 6109, [4816] = 7518, [4817] = 12311, [4818] = 14273, [4820] = 8320, [4821] = 6541, [4822] = 6746, [4824] = 16856, [4825] = 20472, [4826] = 15436, [4827] = 3748, [4828] = 3420, [4829] = 4153, [4830] = 9474, [4831] = 7858, [4832] = 10497, [4833] = 8658, [4835] = 10550, [4836] = 8002, [4837] = 8002, [4838] = 8002, [5208] = 3340, [5209] = 3855, [5210] = 5808, [5211] = 5830, [5236] = 14394, [5238] = 35727, [5239] = 38731, [5347] = 15713, [5483] = 140, [5484] = 240, [5485] = 400, [5486] = 440, [5488] = 400, [5489] = 1200, [5528] = 800, [5640] = 100, [5642] = 1800, [5643] = 2000, [5771] = 200, [5772] = 500, [5786] = 550, [5787] = 600, [5788] = 650, [5789] = 2800, [5956] = 18, [5973] = 650, [6039] = 5000, [6047] = 4400, [6053] = 800, [6054] = 900, [6055] = 1500, [6056] = 2000, [6057] = 2000, [6068] = 1500, [6149] = -480, [6217] = 124, [6260] = 50, [6261] = 1000, [6270] = 200, [6272] = 300, [6274] = 400, [6275] = 800, [6325] = 40, [6326] = 40, [6328] = 400, [6329] = 400, [6330] = 1200, [6342] = 300, [6346] = 400, [6349] = 500, [6365] = 901, [6368] = 400, [6369] = 2200, [6377] = 1000, [6401] = 1100, [6474] = 550, [6475] = 1500, [6523] = 1422, [6524] = 2870, [6525] = 5167, [6526] = 12487, [6530] = 100, [6532] = 250, [6533] = 250, [6892] = 250, [7005] = 10, [7087] = 1200, [7088] = 5000, [7089] = 1500, [7114] = 1000, [7289] = 650, [7290] = 1600, [7361] = 1800, [7362] = 2000, [7371] = 2000, [7451] = 2800, [7560] = 1200, [7561] = 2000, [7613] = 2000, [7742] = 2400, [7995] = 6000, [8030] = 10000, [8088] = 13335, [8089] = 20081, [8090] = 13439, [8091] = 13489, [8092] = 20312, [8093] = 27186, [8094] = 27290, [8170] = -2000, [8343] = 2000, [8385] = 3500, [8409] = 4000, [8766] = 800, [8845] = -1500, [8846] = -1000, [8925] = 500, [8957] = 800, [9300] = 10000, [9301] = 10000, [9302] = 9000, [9303] = 8000, [9304] = 8000, [9305] = 8000, [9312] = -20, [9313] = -20, [9318] = -20, [10284] = -200, [10290] = 2500, [10308] = -600, [10311] = 3000, [10314] = 4000, [10317] = 4000, [10318] = 7000, [10321] = 4500, [10323] = 4500, [10325] = 10000, [10326] = 5000, [10602] = 3000, [10607] = 3600, [10609] = 4000, [10647] = 2000, [10648] = 500, [10728] = 1500, [10858] = 3000, [11039] = 800, [11101] = 2500, [11163] = 3000, [11223] = 5800, [11291] = 4500, [11303] = 3184, [11304] = 4861, [11305] = 25814, [11306] = 19467, [11307] = 67952, [11308] = 78828, [12162] = 3000, [12163] = 4400, [12164] = 4400, [12226] = 25, [12227] = 1600, [12228] = 5000, [12229] = 5000, [12231] = 3000, [12232] = 5000, [12233] = 3000, [12239] = 7000, [12240] = 7000, [12247] = 28372, [12248] = 32029, [12249] = 30195, [12250] = 40341, [12251] = 53896, [12252] = 63095, [12253] = 17728, [12254] = 22416, [12255] = 34987, [12256] = 43828, [12703] = 40000, [12810] = -2000, [12819] = 16000, [12823] = 20000, [12958] = 50000, [13287] = 2500, [13288] = 2500, [13308] = 1800, [13309] = 1000, [13310] = 2000, [13311] = 10000, [13443] = -1600, [13463] = -400, [13464] = -400, [13477] = 12000, [13478] = 13000, [13482] = 15000, [13483] = 15000, [13485] = 15000, [13501] = 30000, [13939] = 16000, [13940] = 16000, [13941] = 16000, [13942] = 16000, [13943] = 16000, [13945] = 20000, [13946] = 20000, [13947] = 20000, [13948] = 20000, [13949] = 20000, [14256] = -8000, [14341] = 5000, [14468] = 12000, [14469] = 12000, [14472] = 12000, [14481] = 16000, [14483] = 16000, [14488] = 20000, [14526] = 20000, [14627] = 800, [14630] = 1000, [14634] = 2500, [14635] = 3000, [14639] = 1500, [15326] = 24811, [15724] = 12000, [15725] = 12000, [15726] = 12000, [15729] = 12000, [15734] = 14000, [15735] = 14000, [15740] = 16000, [15741] = 16000, [15751] = 20000, [15756] = 22000, [15758] = 22000, [15759] = 22000, [15762] = 25000, [15807] = 294, [15808] = 3640, [15809] = 14691, [15810] = 10145, [15811] = 27132, [15903] = 8117, [15904] = 21708, [15905] = 2130, [15906] = 2138, [15907] = 8237, [15909] = 22107, [16041] = 12000, [16042] = 12000, [16046] = 16000, [16047] = 16000, [16050] = 20000, [16110] = 12000, [16111] = 12000, [16112] = 2200, [16113] = 5000, [16217] = 12000, [16221] = 16000, [16224] = 20000, [16243] = 22000, [16583] = -10000, [16767] = 3000, [16768] = 150000, [16769] = 133081, [17017] = 180000, [17018] = 80000, [17022] = 150000, [17023] = 160000, [17025] = 160000, [17034] = 200, [17035] = 400, [17049] = 90000, [17051] = 70000, [17052] = 180000, [17053] = 200000, [17059] = 220000, [17060] = 220000, [17062] = 2200, [17183] = 34, [17184] = 34, [17185] = 243, [17186] = 243, [17187] = 1078, [17188] = 2265, [17189] = 12043, [17190] = 34609, [17192] = 4399, [17196] = -50, [17200] = 25, [17201] = 240, [18046] = 12000, [18160] = 200, [18239] = 3500, [18256] = 6000, [18487] = 40000, [18567] = 150000, [18647] = 1800, [18648] = 1800, [18649] = 1800, [18650] = 5000, [18651] = 12000, [18652] = 12000, [18656] = 16000, [18662] = -20, [18731] = 2000, [18949] = 2000, [19027] = 5000, [19203] = 22000, [19205] = 40000, [19206] = 60000, [19207] = 80000, [19208] = 70000, [19209] = 70000, [19210] = 120000, [19211] = 120000, [19212] = 120000, [19216] = 22000, [19217] = 40000, [19219] = 60000, [19220] = 90000, [19328] = 22000, [19329] = 40000, [19330] = 60000, [19331] = 90000, [19332] = 90000, [19333] = 90000, [19442] = 100000, [19444] = 30000, [19446] = 30000, [19447] = 60000, [19448] = 80000, [19449] = 100000, [19764] = 50000, [19765] = 50000, [19766] = 50000, [19769] = 50000, [19770] = 50000, [19771] = 50000, [19772] = 50000, [19773] = 50000, [19776] = 50000, [19777] = 50000, [19778] = 50000, [19779] = 50000, [19780] = 50000, [19781] = 50000, [20000] = 120000, [20001] = 50000, [20011] = 50000, [20012] = 50000, [20013] = 50000, [20014] = 50000, [20040] = 80000, [20075] = 2000, [20576] = 1400, [20732] = 100000, [20733] = 100000, [20752] = 3000, [20753] = 4000, [20754] = 10000, [20755] = 20000, [20756] = 40000, [20757] = 40000, [20758] = 500, [20761] = 120000, [21099] = 500, [21219] = 5000, [21358] = 12000, [21557] = -25, [21558] = -25, [21559] = -25, [21571] = -100, [21574] = -100, [21576] = -100, [22307] = 6000, [22308] = 20000, [22310] = 20000, [22312] = 50000, [22683] = 90000, [22772] = 50000, [22773] = 50000, [22774] = 50000, [210709] = 100, [211247] = 75000, [212230] = 20000, [215369] = 700, [215370] = 700, [217271] = 3500, [217399] = 20000, [228979] = 100000, [232434] = 110000, [232437] = 20000, [232443] = 16000, [232610] = 40000, [248820] = -60000, [248822] = -6000, [249399] = -120, [249427] = -500, [249476] = 3250, [249477] = 3250, [249478] = 3250, [249479] = 3500, [249480] = 3500, [249481] = 3500, [249482] = 3500, [249483] = 3500, [249484] = 3500, [249485] = 3500, [249489] = 10000, [249493] = 5250, [249494] = 5250, [249495] = 5250, [249496] = 5250, [249502] = 5250, [249503] = 5250, [249504] = 5250, [249505] = 5250, [249506] = 5500, [249507] = 5500, [249508] = 5500, [249509] = 5500, [249510] = 5500, [249525] = 7500, [249526] = 7500, [249529] = 7500, [249530] = 7500, [249532] = 7500, [249534] = 7500, [249535] = 7500, [249536] = 7500, [249537] = 6875, [249538] = 7500, [249539] = 7500, [249885] = 625, [249886] = 2500, [249887] = 3125, [249888] = 4500, [249889] = 5000, [249890] = 6250, [250364] = 6875, [250365] = 6250, [250367] = 2375, [250369] = 4875, [250371] = 5000, [250372] = 7125, [250373] = 7000, [250374] = 6875, [250376] = 1875, [250377] = 4375, [250378] = 3000, [250379] = 7125, [250381] = 1625, [250383] = 4125, [250384] = 6875, [250386] = 6875, [250387] = 7500, [250388] = 2375, [250978] = 3375, [250981] = 7125, [250984] = 3500, [250987] = 7250, [250990] = 3250, [250993] = 7000, [250994] = 6875, [250995] = 6625, [250997] = 6125, [250998] = 7000, [251355] = 2125, [251356] = 2125, [251357] = 2125, [251358] = 2125, [251359] = 2125, [251360] = 2000, [251361] = 2000, [251362] = 2000, [251363] = 2000, [251364] = 2000, [251365] = 1125, [251366] = 1125, [251367] = 1125, [251368] = 1125, [251369] = 1125, [251370] = 2750, [251371] = 2750, [251372] = 2750, [251373] = 2750, [251374] = 2750, [251375] = 3125, [251376] = 3125, [251377] = 3125, [251378] = 3125, [251379] = 3125, [251380] = 2375, [251381] = 2375, [251382] = 2375, [251383] = 2375, [251384] = 2375, [251413] = 6000, [251414] = 6000, [251415] = 6000, [251416] = 6000, [251417] = 6000, [251418] = 4375, [251419] = 4375, [251420] = 4375, [251421] = 4375, [251422] = 4375, [251423] = 6250, [251424] = 6250, [251425] = 6250, [251426] = 6250, [251427] = 6250, [251428] = 5250, [251429] = 5250, [251430] = 5250, [251431] = 5250, [251432] = 5250, [251433] = 5625, [251434] = 5625, [251435] = 5625, [251436] = 5625, [251437] = 5625, [251447] = 7500, [251448] = 7500, [251449] = 7500, [251460] = 7500, [251465] = 6250, [251466] = 6250, [251468] = 100000, [251471] = 7500, [252761] = 500, [252762] = 500, [252763] = 500, [252764] = 500, [252765] = 1500, [252766] = 1500, [252767] = 1500, [252768] = 1500, [252769] = 1500, [252770] = 1500, [252777] = 1875, [252778] = 1875, [252779] = 1875, [252780] = 1875, [252781] = 1875, [252782] = 1875, [252783] = 500, [252784] = 500, [252786] = 2125, [252787] = 2125, [252788] = 2125, [252789] = 2125, [252790] = 2125, [252791] = 2125, [252798] = 2500, [252799] = 2500, [252800] = 2500, [252801] = 2500, [252802] = 2500, [252803] = 2500, [252805] = 2750, [252806] = 2750, [252807] = 2750, [252808] = 2750, [252809] = 2750, [252810] = 2750, [252811] = 2000, [252812] = 2000, [252820] = 3125, [252821] = 3125, [252822] = 3125, [252823] = 3125, [252824] = 3125, [252825] = 3125, [252826] = 2000, [252827] = 2000, [252828] = 2000, [252829] = 2000, [252830] = 2000, [252831] = 2000, [252832] = 2000, [252834] = 4625, [252836] = 4375, [252837] = 4375, [252838] = 4375, [252839] = 4375, [252840] = 4375, [252841] = 4375, [252842] = 4375, [252848] = 5250, [252849] = 5250, [252850] = 5250, [252851] = 5250, [252852] = 5250, [252853] = 5625, [252854] = 5625, [252855] = 5625, [252856] = 5625, [252857] = 5625, [252860] = 5875, [252861] = 5875, [252862] = 5875, [252863] = 5875, [252864] = 5875, [252872] = 6250, [252873] = 6250, [252874] = 6250, [252875] = 6250, [252876] = 6250, [252877] = 100000, [252900] = 5250, [252901] = 5250, [252902] = 5250, [252903] = 5250, [252904] = 5625, [252905] = 5625, [252906] = 5625, [252907] = 5625, [252910] = 5875, [252911] = 5875, [252912] = 5875, [252913] = 5875, [252922] = 6250, [252923] = 6250, [252924] = 6250, [252925] = 6250, [252933] = 100000, [252941] = 5875, [252942] = 5500, [253665] = 150, [253668] = 250, [253890] = 1500, [253892] = 1500, [253894] = 1500, [253896] = 1500, [253898] = 1500, [253900] = 1500, [253914] = 1875, [253916] = 1875, [253918] = 1875, [253920] = 1875, [253922] = 1875, [253924] = 1875, [253926] = 2125, [253928] = 2125, [253930] = 2125, [253932] = 2125, [253934] = 2125, [253936] = 2125, [253950] = 2500, [253952] = 2500, [253954] = 2500, [253956] = 2500, [253958] = 2500, [253960] = 2500, [253962] = 2750, [253964] = 2750, [253966] = 2750, [253968] = 2750, [253970] = 2750, [253972] = 2750, [253988] = 3125, [253990] = 3125, [253992] = 3125, [253994] = 3125, [253996] = 3125, [253998] = 3125, [254024] = 4125, [254026] = 4125, [254028] = 4125, [254030] = 4125, [254032] = 4125, [254036] = 4750, [254050] = 4875, [254052] = 4875, [254054] = 4875, [254056] = 4875, [254058] = 4875, [254060] = 4875, [254062] = 5125, [254064] = 5125, [254066] = 5125, [254068] = 5125, [254070] = 5125, [254072] = 5125, [254080] = 5375, [254082] = 5375, [254084] = 5375, [254086] = 5375, [254088] = 5375, [254090] = 5375, [254092] = 5375, [254108] = 5875, [254110] = 5875, [254112] = 5875, [254114] = 5875, [254116] = 5875, [254118] = 5875, [254124] = 100000, [255729] = 80000, [264201] = 625, [264202] = 625, [264203] = 1375, [264204] = 2500, [264205] = 3250, [264206] = 3625, [264209] = 4375, [264211] = 4750, [264216] = 5625, [264217] = 5625, [264220] = 6250, [264221] = 6250, [264222] = 6875, [264232] = 7500, [264233] = 100000, [264234] = 7500, [264235] = 7500, [264237] = 7500, [269903] = 3000, [272941] = -200000, [274393] = 7500, [274394] = 7500, [274398] = 7500, [274399] = 7500, [274401] = 7500, [274491] = 5000, [274750] = 27439, [274751] = 29423, [274752] = 23565, [274755] = 30955, [274756] = 58416, [274757] = 46779, [274758] = 109560, [274977] = 2000, [275580] = 75000, [275581] = 75000, [275582] = 75000, [275583] = 75000, [275584] = 75000, [275585] = 75000, [275598] = 75000, [275599] = 75000, [275600] = 75000, [275601] = 75000, [275602] = 75000, [275603] = 75000, [276200] = 27439, [276201] = 29423, [276202] = 23565, [276976] = 100000, [276977] = 100000, [276978] = 100000, [276979] = 100000, [276980] = 100000, [276981] = 100000, [276982] = 100000, [276983] = 100000, [276984] = 100000, [276985] = 100000, [276986] = 100000, [276987] = 100000, [276988] = 100000, [276989] = 100000, [276990] = 100000, [276991] = 100000, [277716] = 150, [280321] = 4375, [280322] = 4375, [280323] = 4375, [280325] = 5000, [280326] = 5000, [280327] = 5000, [280328] = 5000, [285285] = 5000, [285286] = 5000, [285287] = 5000, [285288] = 5000, [285289] = 5000, [289560] = 6200 }

-- Cuántas vienen juntas al comprarle a un vendedor los materiales que no se venden de a uno (viales, hilos...). Datos: cmangos classic-db. Si el juego dice otra cosa al abrir un vendedor, se corrige solo.
G.Pila = { [159] = 5, [1179] = 5, [1205] = 5, [1645] = 5, [1708] = 5, [2678] = 5, [3371] = 5, [3372] = 5, [4536] = 5, [4605] = 5, [8766] = 5, [8925] = 5, [18256] = 5 }
