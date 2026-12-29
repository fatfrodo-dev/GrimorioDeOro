-- El aviso al terminar un paso de la ruta: un cartel al lado de la ventana del oficio, que dice qué sigue.
-- Sale solo en las profesiones con "Fijar esta ruta" marcado, una vez por paso, y queda hasta cerrarlo.
local _, G = ...
local PA = {}
G.Pasos = PA
local Z, L = G.Piezas_, G.Libro
local en = Z.en
local RANGO = { "Aprendiz", "Oficial", "Experto", "Artesano" }
PA.RANGO = RANGO
local ROJO, CLARO = "FF8A70", "FFFFFF"
local ANCHO, TEXTO = 340, 264

local cartel
local lugar -- dónde estaba la ventana del oficio la última vez, por si ya se cerró
local function ventana()
	local f = ProfessionsFrame
	return f and f:IsShown() and f:GetRight() and f or nil
end
local function recordar()
	local f = ventana()
	if not f then return end
	local e = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
	-- entre la ventana y el cartel quedan las pestañas del costado: las de Blizzard ocupan unos 54
	lugar = { f:GetRight() * e + 62, f:GetTop() * e - 40 }
end
local function hacer()
	local f = Z.dialogo(UIParent, ANCHO, 150, true)
	f:SetFrameStrata("DIALOG")
	f:SetClampedToScreen(true)
	f.t = Z.sombra(en(f, 14, 12, 16, Z.ORO, "LEFT", ANCHO - 48, nil, true))
	f.a = Z.sombra(en(f, 14, 34, 12, CLARO, "LEFT", ANCHO - 28))
	f.icono = Z.icono(f, 34, 16, 60)
	f.b = Z.sombra(en(f, 62, 56, 13, CLARO, "LEFT", TEXTO, 2))
	f.c = Z.sombra(en(f, 62, 88, 12, ROJO, "LEFT", TEXTO, 2))
	f.mapa = Z.boton(f, 14, 0, 84, 24, "Mapa", nil, function() if f.lugar then G.VerEnMapa(f.lugar) end end, 12)
	Z.ayuda(f.mapa, "Ver en el mapa", "Marca el lugar. Este cartel sigue acá.")
	f.ruta = Z.boton(f, 106, 0, 100, 24, "Ver la ruta", nil, function()
		L.Abrir()
		L.VerProfesion(f.oficio, 3)
	end, 12)
	Z.ayuda(f.ruta, "Ver la ruta", "Abre el libro en la ruta de esta profesión, con lo que hace falta comprar.")
	f.s = Z.sombra(en(f, 14, 0, 12, "B8E8A0", "LEFT", ANCHO - 28, 2))
	f.bs = Z.boton(f, 214, 0, ANCHO - 228, 24, "Lo que sobró", nil, function() if f.ids then L.VerSobrante(f.ids) end end, 12)
	Z.ayuda(f.bs, "Lo que sobró", "Abre tus bolsas y tu banco solo con lo que te quedó de este paso, y qué hacer con cada cosa.")
	f.x = Z.botonImagen(f, ANCHO - 30, 4, 26, "Interface\\Buttons\\UI-Panel-MinimizeButton", function() f:Hide() end, "Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
	f:SetScript("OnHide", function() Z.sonar("cerrar") end)
	f:Hide()
	return f
end
-- Lo que quedó del paso que terminó: sus materiales y lo fabricado, sin contar lo que la ruta todavía va a usar.
-- Devuelve la frase y los objetos; nada si no sobró nada.
local function largo(t) return strlenutf8((t:gsub("|T.-|t", "o"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))) end
function PA.Sobrante(r)
	if not (G.R and r) then return end
	local de = { [r.id] = true }
	for _, m in ipairs(r.mats) do de[m[1]] = true end
	local S, ids, sub, ven = {}, {}, 0, 0
	for _, o in ipairs(G.R.items) do
		if de[o.id] and o.act ~= "" and (o.libre or 0) > 0 then
			S[#S + 1] = o
			ids[o.id] = true
			if o.act == "Subasta" then sub = sub + o.val elseif o.act == "Al vendedor" then ven = ven + o.val
			elseif o.act == "Fabricar" then -- lo que no llega a usarse se vende: lo mismo que dicen las bolsas
				for _, x in ipairs(G.Reparto(o) or {}) do
					if x[3] == "Subasta" then sub = sub + x[2] * (o.real or o.neto) elseif x[3] == "Al vendedor" then ven = ven + x[2] * o.npc end
				end
			end
		end
	end
	if #S == 0 then return end
	G.Motor.ordenar(S, function(a, b) return a.val > b.val end)
	local N = {}
	for k, o in ipairs(S) do N[k] = o.libre .. " × " .. G.Con(o.nombre, o.id) end
	local plata = sub > 0 and ven > 0 and "En la subasta, unos " .. G.Plata(sub) .. "; al vendedor, " .. G.Plata(ven) .. "."
		or sub > 0 and "En la subasta, unos " .. G.Plata(sub) .. (#S > 1 and " por todo." or S[1].libre > 1 and " por " .. S[1].libre .. "." or ".")
		or ven > 0 and "Al vendedor, " .. G.Plata(ven) .. (#S > 1 and " por todo." or S[1].libre > 1 and " por " .. S[1].libre .. "." or ".")
		or "No es para vender ahora."
	local t
	for k = #N, 1, -1 do -- los nombres que entren en dos renglones; los demás, contados
		local faltan = #N - k
		local lista = faltan > 0 and table.concat(N, ", ", 1, k) .. " y " .. (faltan == 1 and "una cosa" or faltan .. " cosas") .. " más"
			or k > 1 and table.concat(N, ", ", 1, k - 1) .. " y " .. N[k] or N[1]
		t = "Te quedaron " .. lista .. ". " .. plata
		if #N == 1 and S[1].libre == 1 then t = t:gsub("^Te quedaron", "Te quedó") end
		if largo(t) <= 92 then break end
	end
	return t, ids
end
local acomodar
-- la cuenta se rehace sola cuando cambian las bolsas: mientras el cartel está a la vista, se mira si hay una nueva
local function vigilar(f)
	f.reloj = 0
	f:SetScript("OnUpdate", function(self, dt)
		self.reloj = self.reloj + dt
		if self.reloj < 0.5 then return end
		self.reloj = 0
		if not self.D.receta or not G.R or G.R == self.de then return end
		self.de = G.R
		local ok, t, ids = pcall(PA.Sobrante, self.D.receta)
		if not ok then self.D.receta = nil return G.Reporte.Falla("Lo que sobró", t) end
		self.D.sobra, self.ids = t, ids
		acomodar(self, self.D)
	end)
end
-- D: { oficio, t, a, icono, b, c, falta (si "c" va en rojo), lugar, receta (la que terminó) }
function PA.Mostrar(D)
	cartel = cartel or hacer()
	local f = cartel
	-- lo que hay en las bolsas todavía es de antes de la última vez: lo que sobró se dice con la próxima cuenta
	f.D, f.ids, f.de = D, nil, G.R
	acomodar(f, D)
	recordar()
	f:ClearAllPoints()
	if lugar then f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", lugar[1], lugar[2]) else f:SetPoint("CENTER", UIParent, "CENTER", 260, 140) end
	vigilar(f)
	f:Show()
	Z.sonar("listo")
end
function acomodar(f, D)
	f.oficio, f.lugar = D.oficio, D.lugar
	f.t:SetText(D.t)
	f.a:SetText(D.a)
	f.icono:SetTexture(D.icono)
	f.b:SetText(D.b)
	f.c:SetText(D.c or "")
	f.c:SetTextColor(Z.hex(D.falta and ROJO or "B8E8A0"))
	-- el alto sale de lo que diga
	local y = 56 + f.b:GetStringHeight() + 3
	f.c:SetPoint("TOPLEFT", 62, -y)
	if D.c then y = y + f.c:GetStringHeight() end
	y = math.max(y, 98) + 9
	f.s:SetText(D.sobra or "")
	f.bs:SetShown(D.sobra ~= nil)
	if D.sobra then
		f.s:SetPoint("TOPLEFT", 14, -y)
		y = y + f.s:GetStringHeight() + 8
		f.bs:SetPoint("TOPLEFT", 214, -y)
	end
	f.mapa:SetShown(D.lugar ~= nil)
	f.mapa:SetPoint("TOPLEFT", 14, -y)
	f.ruta:SetPoint("TOPLEFT", D.lugar and 106 or 14, -y)
	f:SetHeight(y + 36)
end
function PA.Cartel() return cartel end

-- quién enseña el rango que sigue, y dónde
local function delRango(n, sig)
	local r = (G.Base.rangos[n] or {})[sig]
	if not r then return end
	local l = G.Lugar(r[7] .. ", " .. r[8] .. " (" .. r[9] .. ")")
	if l then l.icono = "Interface\\Icons\\" .. (r[5] == "L" and "INV_Misc_Book_09" or G.IconoProf[n]) end
	return r, l, (r[5] == "L" and "Es un libro. Lo vende " or r[5] == "M" and "Es una misión de " or "Lo enseña ") .. r[7] .. ", " .. r[8] .. "."
end
local function avisar(n, fin, s, tope, sigo)
	local R = G.R
	local D = { oficio = n, t = n .. " " .. fin[2] .. ": frená", icono = "Interface\\Icons\\" .. G.IconoProf[n] }
	local hecha
	for _, r in ipairs(R.deProf[n] or {}) do if r.rid == fin[3] then hecha = r end end
	D.receta = hecha
	D.a = hecha and "Terminaste con " .. hecha.es .. "." or "Terminaste este paso."
	local sig = math.floor(tope / 75 + 0.5) + 1
	local r, l, quien = delRango(n, sig)
	local puede = r and s >= r[3] and UnitLevel("player") >= r[4]
	local function subir()
		D.lugar = l
		D.b = "Sigue: subir a " .. RANGO[sig] .. ", hasta " .. r[2] .. "."
		if UnitLevel("player") < r[4] then D.c, D.falta = "Pide nivel " .. r[4] .. ". " .. quien, true else D.c = quien end
	end
	-- lo que viene después del paso que terminó
	local e
	if s < sigo.hasta and R.P.prof[n] then for _, x in ipairs(R.Ruta(n, sigo.hasta, sigo.modo, sigo.pasos).pasos) do if not e and x.b > s then e = x end end end
	if s >= tope and tope < 300 and r then
		subir()
		if not e then D.t, D.a = n .. " " .. fin[2] .. ": llegaste", "Terminaste la ruta que fijaste." end
	elseif not e then
		D.t, D.a = n .. " " .. fin[2] .. ": llegaste", "Terminaste la ruta que fijaste."
		D.b = s >= 300 and "Es el máximo. ¡Felicitaciones!" or "Para seguir, elegí en el libro hasta dónde querés llegar."
	elseif e.r and e.r.rid == fin[3] then -- la misma receta sigue en el rango nuevo: solo vale la pena avisar si falta subir
		if not (puede and r[2] > s) then return end
		D.t, D.a = n .. " " .. fin[2] .. ": ya podés ser " .. RANGO[sig], "Seguí con " .. e.r.es .. " hasta " .. math.min(tope, e.b) .. "."
		subir()
	elseif e.r then
		local q = e.r
		D.icono = Z.iconoReceta(q)
		D.b = "Sigue: " .. (e.suerte and "unas " or "") .. e.n .. " × " .. q.es .. (G.Gemela(q) and " (con " .. q.M[1][1].nombre .. ")" or "") .. ", hasta " .. e.b .. "."
		if q.sabida then D.c = "Ya sabés la receta."
		elseif (q.scroll or 0) > 0 and R.hay(q.scroll) > 0 then D.c = "La receta está en tus bolsas o en el banco: aprendela."
		else
			local d = G.Lugar(q.texto)
			if d and d.quien then d.quien = d.quien:gsub("^[Pp]robá con ", "") end
			if d then d.icono = "Interface\\Icons\\" .. (q.src == "T" and G.IconoProf[n] or "INV_Scroll_03") end
			D.lugar, D.falta = d, true
			local sub = q.viaje and q.viaje.modo == "Subasta"
			D.c = "Te falta la receta: " .. (sub and "está en la subasta." or d and (d.quien and d.quien .. ", " or "") .. d.zona .. "." or q.texto:sub(1, 1):lower() .. q.texto:sub(2) .. ".")
		end
	else
		local t = n == "Minería" and G.Tramo(n, e.a)
		D.b = t and "Sigue: extraer mineral hasta " .. e.b .. "." or "Sigue: no encontré una receta para este tramo, hasta " .. e.b .. "."
		if t then D.c, D.lugar = "Dónde: " .. t[3] .. ".", G.DondeSubir(n, e.a, t[3]) end
	end
	PA.Mostrar(D)
end

-- Se compara con los puntos de la vez anterior: solo cuenta cruzar el final de un paso mientras se juega.
local antes, pendiente = {}, {}
function PA.Mirar()
	recordar()
	for n, v in pairs(G.Juego.Profesiones()) do
		local a, s, sigo = antes[n], v[1], G.PJ.sigo and G.PJ.sigo[n]
		antes[n] = s
		if a and s > a and sigo then
			local fin
			for _, e in ipairs(sigo.pasos or {}) do if type(e) == "table" and e[2] > a and e[2] <= s and e[2] > (sigo.aviso or 0) then fin = e end end
			if fin then
				sigo.aviso = fin[2]
				if not G.DB.sinPasos then pendiente[n] = { fin, s, v[2], sigo } end
			end
		end
	end
	if G.R then
		for n, x in pairs(pendiente) do
			pendiente[n] = nil
			local ok, e = pcall(avisar, n, unpack(x))
			if not ok then G.Reporte.Falla("Aviso de paso", e) end
		end
	elseif next(pendiente) then C_Timer.After(1, PA.Mirar) end
end
function PA.Conectar()
	for n, v in pairs(G.Juego.Profesiones()) do antes[n] = v[1] end
	local f = CreateFrame("Frame")
	for _, e in ipairs({ "SKILL_LINES_CHANGED", "TRADE_SKILL_LIST_UPDATE", "CHAT_MSG_SKILL" }) do pcall(f.RegisterEvent, f, e) end
	f:SetScript("OnEvent", PA.Mirar)
end
