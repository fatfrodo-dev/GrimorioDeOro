-- El aire de una mazmorra: bruma que pasa, chispas que suben o gotas que caen sobre su dibujo. Solo se mueve mientras se mira, y se apaga con los demás movimientos.
local _, G = ...
local Z = G.Piezas_
local AIRE = Z.ARTE .. "Aire.tga"
local CORTE = { bruma = { 0, 0.5, 0, 1 }, chispa = { 0.5, 0.75, 0, 0.5 }, gota = { 0.5, 0.75, 0.5, 1 }, onda = { 0.75, 1, 0.5, 1 } }

-- qué tiene el aire de cada una, y de qué color. Las que no están, bruma.
local FUEGO, AGUA, NIEBLA = { 1, 0.55, 0.16 }, { 0.72, 0.9, 1 }, { 0.92, 0.88, 0.78 }
local LUGAR = {
	["Sima Ígnea"] = { "chispa", FUEGO }, ["Bastión Krol'dok"] = { "chispa", FUEGO }, ["Profundidades de Roca Negra"] = { "chispa", FUEGO }, ["Cumbre de Roca Negra"] = { "chispa", FUEGO },
	["Guarida de Onyxia (banda)"] = { "chispa", FUEGO }, ["Stratholme"] = { "chispa", FUEGO }, ["Monasterio Escarlata"] = { "chispa", { 1, 0.72, 0.3 } }, ["Gnomeregan"] = { "chispa", { 0.62, 1, 0.4 } },
	["Cuevas de los Lamentos"] = { "gota", AGUA }, ["Cavernas de Brazanegra"] = { "gota", AGUA }, ["Las Minas de la Muerte"] = { "gota", AGUA }, ["Mazmorras de Ventormenta"] = { "gota", AGUA },
	["Ciudad Sumergida"] = { "gota", AGUA }, ["Templo Sumergido"] = { "gota", AGUA }, ["Maraudon"] = { "gota", AGUA }, ["Prisión de Alcaz"] = { "gota", AGUA },
	["Castillo de Colmillo Oscuro"] = { "bruma", { 0.75, 0.82, 0.95 } }, ["Ruinas de Lordaeron"] = { "bruma", { 0.75, 0.9, 0.78 } }, ["Scholomance"] = { "bruma", { 0.72, 0.95, 0.72 } }, ["Ciudad de Dalaran"] = { "bruma", { 0.85, 0.72, 1 } },
	["Zul'Farrak"] = { "bruma", { 1, 0.86, 0.6 } }, ["Uldaman"] = { "bruma", { 1, 0.86, 0.6 } }, ["Excavación de Whelgar"] = { "bruma", { 1, 0.88, 0.66 } }, ["Bancal del Creador"] = { "bruma", { 1, 0.88, 0.66 } },
}
local CUANTAS = { bruma = 5, chispa = 16, gota = 9 }
local function azar(a, b) return a + math.random() * (b - a) end
-- dónde nace cada una. Todo en partes del ancho y del alto; "va" es cuánto lleva de su vida, de 0 a 1.
local NACE = {
	bruma = function(q) q.x, q.y, q.dura, q.tam, q.lado = azar(0.05, 0.95), azar(0.45, 1), azar(14, 24), azar(0.7, 1.15), math.random() < 0.5 and -1 or 1 end,
	chispa = function(q) q.x, q.y, q.dura, q.tam, q.lado = azar(0.04, 0.96), azar(0.7, 1.05), azar(3.5, 7), azar(5, 11), azar(-1, 1) end,
	gota = function(q) q.x, q.y, q.dura, q.tam, q.lado = azar(0.06, 0.94), azar(0.72, 0.97), azar(1.5, 4.5), azar(12, 20), azar(0.35, 0.6) end,
}
local MUEVE = {
	bruma = function(q, t, va, w, h)
		local s = w * q.tam
		t:SetSize(s, s * 0.5)
		t:SetPoint("CENTER", t:GetParent(), "TOPLEFT", (q.x + q.lado * (va - 0.5) * 0.45) * w, -q.y * h)
		t:SetAlpha(0.46 * math.sin(math.pi * va))
	end,
	chispa = function(q, t, va, w, h)
		t:SetSize(q.tam, q.tam)
		t:SetPoint("CENTER", t:GetParent(), "TOPLEFT", (q.x + 0.03 * math.sin(va * 9 + q.lado * 6) + q.lado * 0.05 * va) * w, -(q.y - va * 0.75) * h)
		t:SetAlpha(math.min(1, va * 6, (1 - va) * 1.8) * (0.75 + 0.25 * math.sin(va * 40 + q.lado * 9)))
	end,
	-- espera, cae acelerando y deja su círculo en el piso
	gota = function(q, t, va, w, h)
		local cae = (va * q.dura - (q.dura - 1)) / q.lado
		if cae < 1 then
			Z.corte(t, CORTE.gota)
			t:SetSize(q.tam * 0.7, q.tam)
			t:SetPoint("CENTER", t:GetParent(), "TOPLEFT", q.x * w, -(q.y * math.max(0, cae) ^ 2) * h + q.tam / 2)
			t:SetAlpha(cae > 0 and 0.75 or 0)
		else
			local o = math.min(1, (cae - 1) * q.lado / (1 - q.lado))
			Z.corte(t, CORTE.onda)
			t:SetSize(6 + 22 * o, 6 + 22 * o)
			t:SetPoint("CENTER", t:GetParent(), "TOPLEFT", q.x * w, -q.y * h)
			t:SetAlpha(0.6 * (1 - o))
		end
	end,
}
function Z.corte(t, c) t:SetTexCoord(c[1], c[2], c[3], c[4]) end
-- El aire sobre un dibujo de p. mascara: lo que lo recorta; si no, su rectángulo. Medir(x, y, ancho, alto) y Poner(mazmorra).
function Z.aire(p, mascara)
	local f = CreateFrame("Frame", nil, p)
	f:EnableMouse(false)
	if not mascara then f:SetClipsChildren(true) end
	f.motas, f.reloj = {}, 0
	-- las motas van en un marco de adentro: el de afuera es el que recorta
	local d = CreateFrame("Frame", nil, f)
	d:SetAllPoints()
	d:EnableMouse(false)
	local function mover()
		for k = 1, CUANTAS[f.clase] do
			local q = f.motas[k]
			local va = (f.reloj - q.desde) / q.dura
			if va >= 1 then
				NACE[f.clase](q)
				q.desde, va = f.reloj, 0
			end
			q.t:ClearAllPoints()
			MUEVE[f.clase](q, q.t, va, f:GetWidth(), f:GetHeight())
		end
	end
	function f:Medir(x, y, w, h)
		self:ClearAllPoints()
		self:SetPoint("TOPLEFT", x, -y)
		self:SetSize(w, h)
	end
	function f:Poner(m)
		if m == self.maz then return end
		self.maz = m
		local l = LUGAR[m.z] or { "bruma", NIEBLA }
		self.clase = l[1]
		for k = 1, math.max(#self.motas, CUANTAS[l[1]]) do
			local q = self.motas[k]
			if not q then
				q = { t = Z.imagen(d, AIRE, "ARTWORK") }
				if mascara then pcall(q.t.AddMaskTexture, q.t, mascara) end
				self.motas[k] = q
			end
			q.t:SetShown(k <= CUANTAS[l[1]])
			if k <= CUANTAS[l[1]] then
				Z.corte(q.t, CORTE[l[1]])
				q.t:SetVertexColor(l[2][1], l[2][2], l[2][3])
				q.t:SetBlendMode(l[1] == "chispa" and "ADD" or "BLEND")
				NACE[l[1]](q)
				q.desde = self.reloj - math.random() * q.dura -- ya andando: no nacen todas juntas
			end
		end
		mover()
	end
	f:SetScript("OnUpdate", function(self, dt)
		if not self.clase or not G.Animar.Prendido() then return end
		self.reloj = self.reloj + math.min(dt, 0.1)
		mover()
	end)
	return f
end
