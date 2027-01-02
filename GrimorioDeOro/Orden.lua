-- Qué le importa a cada clase y rama mientras sube de nivel, en orden: primero lo que más pesa.
-- El simulador público mide personajes de nivel 60 con equipo de banda, y ahí un punto de hechizos vale lo que no vale a nivel 30.
-- Orden: guías de subida de WoW Forever de Warcraft Tavern (warcrafttavern.com/forever/guides) e Icy Veins (icy-veins.com/wow-forever).
-- Dentro de cada grupo todo importa parecido. El número es cuánto vale cada punto, y respeta ese orden.
local _, G = ...
local function ord(s)
	local peso, rango, orden = {}, {}, {}
	local k = 0
	for g in s:gmatch("[^|]+") do
		k = k + 1
		orden[k] = {}
		for n, v in g:gmatch("(%a[%a%d]*)=([%d%.]+)") do
			peso[n], rango[n] = tonumber(v), k
			orden[k][#orden[k] + 1] = n
		end
	end
	return { peso = peso, rango = rango, orden = orden }
end
local MAGO = "sp=1 sd=1|int=0.7|hit=0.9 crit=0.6 mp5=0.6|sta=0.5 rdps=0.5|spi=0.35|arm=0.01"
local BRUJO = "sp=1 sd=1|int=0.45 spi=0.45|hit=0.9 crit=0.5 mp5=0.5 rdps=0.5|sta=0.6|arm=0.01"
-- Los que curan: el "poder con hechizos" de Forever da cura y daño a la vez, así que vale lo que los dos juntos (sp = heal + sd)
G.Orden = {
	WARRIOR = {
		ord("dps=14|str=2.2 ap=1|sta=1.6|agi=1.3 crit=1.8 hit=2.5 exp=1.6 haste=1|arm=0.03"),
		ord("dps=12|str=2.2 ap=1|sta=1.6|agi=1.3 crit=1.8 hit=1.7 exp=2 haste=1.3|arm=0.03"),
		ord("dps=6|sta=1.6 str=1.5 ap=0.7|agi=0.9 def=0.8 dodge=0.6 parry=0.6 block=0.4 bv=0.6 hit=1 exp=1.6 crit=0.8|arm=0.06"),
	},
	PALADIN = {
		ord("sp=1.3 heal=1 sd=0.3|int=0.8|mp5=1 crit=0.6 haste=0.4|sta=0.6 spi=0.3|str=0.2 dps=0.3|arm=0.02"),
		ord("sp=1.5|sta=1.4|int=0.8|str=0.8 ap=0.35 dps=2.5 hit=1 def=0.6 bv=0.6 dodge=0.4 parry=0.4 block=0.3 agi=0.4 crit=0.5|arm=0.05"),
		ord("dps=14|str=2.2 ap=1 hit=2 exp=2|sta=1.6|sp=1.5|int=0.7 agi=0.8 crit=1.2 haste=1 spi=0.2|arm=0.03"),
	},
	HUNTER = { -- el arco y el arma, medidos en el simulador disparando de lejos y con mascota: valen bastante más que en los pesos publicados, que son peleando de cerca
		ord("rdps=7|agi=1|ap=0.4 rap=0.4 hit=1.2|crit=0.8 haste=0.5|int=0.45|spi=0.35|sta=0.45|str=0.1 dps=0.2|arm=0.01"),
		ord("rdps=7|agi=1|ap=0.4 rap=0.4 hit=1.2|crit=0.8 haste=0.5|int=0.45|spi=0.35|sta=0.45|str=0.1 dps=0.2|arm=0.01"),
		ord("dps=6 rdps=0.8|agi=1|ap=0.45 hit=1.4 exp=1.2|crit=0.9 haste=0.6|str=0.45|int=0.45|spi=0.3 sta=0.5|arm=0.01"),
	},
	ROGUE = {
		ord("dps=8.5|agi=2.1 crit=2 hit=2.4 exp=2.2|ap=1|str=1|sta=0.95 haste=1.2|arm=0.03"),
		ord("dps=10.5|agi=2 crit=1.8 hit=2.4 exp=2.4|ap=1|str=1|sta=0.95 haste=1.4|arm=0.03"),
		ord("dps=10.5|agi=2 crit=1.8 hit=2 exp=2|ap=1|str=1|sta=0.95 haste=1.1|arm=0.03"),
	},
	PRIEST = {
		ord("sp=1 int=0.8 heal=0.7 sd=0.3|spi=0.6 sta=0.55 mp5=0.8 crit=0.5 rdps=0.5|arm=0.01"),
		ord("sp=1.2 heal=0.9 int=0.8 sd=0.3|spi=0.65 sta=0.55 mp5=0.9 crit=0.4 rdps=0.4|arm=0.01"),
		ord("sp=1 sd=1 int=0.75|spi=0.6 sta=0.55 mp5=0.5 hit=0.9 crit=0.5 rdps=0.5|arm=0.01"),
	},
	SHAMAN = {
		ord("sp=1 sd=1|crit=0.65 hit=0.9 haste=0.7|int=0.6|spi=0.45 mp5=0.6|sta=0.45|arm=0.01"),
		ord("dps=14|str=2.2 ap=1 hit=2 exp=2|int=1.4|crit=1.6 sp=0.9 sta=1.2 spi=0.8 mp5=1 haste=1|agi=1.1|arm=0.03"),
		ord("sp=1.3 heal=1 sd=0.3|int=0.7 crit=0.5|spi=0.55 mp5=0.9|sta=0.45|arm=0.01"),
	},
	MAGE = {
		ord("int=1 sp=1 sd=1|spi=0.55 hit=0.9 crit=0.5|mp5=0.6|sta=0.5 rdps=0.5|arm=0.01"),
		ord(MAGO), ord(MAGO),
	},
	WARLOCK = { ord(BRUJO), ord(BRUJO), ord("sp=1 sd=1|int=0.55 spi=0.4|hit=0.9 crit=0.6 mp5=0.5 rdps=0.5|sta=0.6|arm=0.01") },
	DRUID = {
		ord("sp=1 sd=1|int=0.7|spi=0.5 sta=0.5 hit=0.9 crit=0.6 haste=0.6 mp5=0.6|arm=0.01"),
		-- en WoW Forever las formas de felino y de oso pegan con el daño por segundo del arma (análisis de clases de Blizzard); 14 de poder de ataque = 1
		ord("dps=14|str=2.2 agi=2.2 ap=1 hit=1.8 exp=1.8 crit=1.8|sta=1.5 int=0.5 spi=0.4 haste=0.8|arm=0.04"),
		ord("sp=1.3 heal=1 sd=0.3|int=0.7|spi=0.6 sta=0.5 mp5=0.9 crit=0.4|arm=0.01"),
	},
}
-- hasta este nivel, la varita hace buena parte del daño de los que atacan con hechizos. Sacerdote: Sombras hasta 40, y Disciplina toda la subida
-- (icy-veins.com/wow-forever/shadow-priest-leveling y discipline-priest-leveling)
local VARITA = { PRIEST = { 60, 30, 40 }, MAGE = { 30, 30, 30 }, WARLOCK = { 30, 30, 30 } }
-- Supervivencia sube disparando, como las otras dos, hasta Patada de zancudo: nivel 30 y 21 puntos en la rama (icy-veins.com/wow-forever/survival-hunter-leveling)
local DE_CERCA = 21

-- Los pesos y el orden que valen para este nivel. A nivel 60 los números son los del simulador, con el mismo orden de importancia.
local LISTAS = {}
-- pts: cuántos puntos de talento lleva en cada rama. con: si tiene el talento que cambia los pesos de la suya (CLAVE, en Vestir.lua); nil, no se sabe
function G.PesoDe(clase, num, rama, nivel, pts, con)
	local mio = num
	if clase == "HUNTER" and num == 3 and nivel < 60 then
		local puestos = pts and pts[1] + pts[2] + pts[3] or 0
		if puestos > 0 and pts[3] < DE_CERCA or puestos == 0 and nivel < 30 then num = 2 end
	end
	local o = G.Orden[clase] and G.Orden[clase][num]
	if not o then
		rama.peso.num = mio
		return rama.peso, nil
	end
	local varita = (VARITA[clase] or {})[num] or 30
	local tramo = nivel >= 60 and 3 or nivel < varita and 1 or 2
	local k = clase .. mio .. num .. tramo .. tostring(con)
	if not LISTAS[k] then
		local p = {}
		for n, v in pairs(tramo == 3 and rama.peso or o.peso) do p[n] = v end
		p.arma, p.subiendo, p.num, p.con = rama.peso.arma, tramo < 3, num, con
		if tramo == 1 and VARITA[clase] then p.rdps = 1.6 end
		p.rango, p.orden = o.rango, o.orden
		LISTAS[k] = p
	end
	return LISTAS[k]
end
