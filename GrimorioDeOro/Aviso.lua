-- Aviso de versión nueva entre libros: cada uno le dice su número de versión, y nada más, a los de tu grupo y tu hermandad que también lo tengan.
-- Son mensajes invisibles entre add-ons (nunca SendChatMessage). Si alguien tiene una más nueva, aparece un renglón al pie del libro.
local _, G = ...
local A = {}
G.Aviso = A
A.PREFIJO = "GrimorioOro"
function A.Prendido() return G.DB ~= nil and not G.DB.sinAviso end
function A.Guardado() return G.DB.aviso end
function A.AlSaber() if G.Libro.Abierto() then G.Libro.Refrescar(true) end end

local ESPERA, VENCE, REINTENTO = 300, 7 * 86400, 60
local pendiente, ultimo = {}, {}
local function secreto(v) return issecretvalue and issecretvalue(v) or false end

-- "0.21.0" -> tabla; cualquier otra cosa, nil. Lo que venga después de un espacio se ignora (para el futuro).
function A.Leer(t)
	if type(t) ~= "string" or #t > 40 then return end
	local a, b, c = (t .. " "):match("^(%d%d?)%.(%d%d?%d?)%.(%d%d?%d?)%s")
	if a then return { tonumber(a), tonumber(b), tonumber(c) } end
end

function A.Mayor(x, y)
	for i = 1, 3 do if x[i] ~= y[i] then return x[i] > y[i] end end
	return false
end

-- una versión disparatada es mentira o error: no se cree
local function creible(x, mia)
	return x[1] == mia[1] and x[2] <= mia[2] + 30 or x[1] == mia[1] + 1
end

local function hayCanal(c)
	if c == "GUILD" then return IsInGuild() end
	if c == "RAID" then return IsInRaid(LE_PARTY_CATEGORY_HOME) end
	return IsInGroup(LE_PARTY_CATEGORY_HOME) and not IsInRaid(LE_PARTY_CATEGORY_HOME)
end

-- nunca en combate, en mazmorra, banda o campo de batalla, ni con el chat restringido
local function sePuede()
	if InCombatLockdown() then return false end
	if IsInInstance() then return false end
	if C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return false end
	return true
end

local function mandar(c)
	local p = pendiente[c]
	if not p then return end
	if not A.Prendido() or not hayCanal(c) then pendiente[c] = nil return end
	if not sePuede() then
		C_Timer.After(REINTENTO, function() if pendiente[c] == p then mandar(c) end end)
		return
	end
	pendiente[c], ultimo[c] = nil, GetTime()
	pcall(C_ChatInfo.SendAddonMessage, A.PREFIJO, A.version, c)
end

-- pide mandar mi versión: con un azar, para que no hablen todos juntos, y como mucho una vez cada 5 minutos por canal
function A.Pedir(c)
	if not A.mia or A.muda or not A.Prendido() or pendiente[c] or not hayCanal(c) then return end
	local p = {}
	pendiente[c] = p
	local falta = ultimo[c] and ESPERA - (GetTime() - ultimo[c]) or 0
	C_Timer.After(math.max(falta, 0) + 2 + math.random() * 6, function() if pendiente[c] == p then mandar(c) end end)
end

local VALE = { GUILD = true, PARTY = true, RAID = true }
function A.Oir(prefijo, texto, canal)
	if secreto(prefijo) or prefijo ~= A.PREFIJO or secreto(texto) or secreto(canal) or not VALE[canal] then return end
	if not A.mia or not A.Prendido() then return end
	local suya = A.Leer(texto)
	if not suya or not creible(suya, A.mia) then return end
	if A.Mayor(A.mia, suya) then return A.Pedir(canal) end -- tiene una más vieja: le aviso
	pendiente[canal] = nil -- otro ya dijo la mía o una más nueva: no hace falta repetirla
	if not A.Mayor(suya, A.mia) then return end
	local db = A.Guardado()
	local sabida = A.Leer(db.v)
	if not sabida or not A.Mayor(sabida, suya) then
		local nueva = not sabida or A.Mayor(suya, sabida)
		db.v, db.hora = ("%d.%d.%d"):format(suya[1], suya[2], suya[3]), time()
		if nueva and A.AlSaber then A.AlSaber(db.v) end
	end
end

-- la versión más nueva que se oyó, o nil. Se olvida sola al actualizar o a los 7 días sin volver a oírla.
function A.Nueva()
	if not A.mia or not A.Prendido() then return end
	local db = A.Guardado()
	local v, h = A.Leer(db.v), tonumber(db.hora)
	if v and h and creible(v, A.mia) and A.Mayor(v, A.mia) and h <= time() + 86400 and time() - h < VENCE then return db.v end
	db.v, db.hora = nil, nil
end

local eran = 0
local function grupo()
	local n = GetNumGroupMembers()
	if n > eran then A.Pedir(IsInRaid(LE_PARTY_CATEGORY_HOME) and "RAID" or "PARTY") end
	eran = n
end

-- version: la del .toc. muda: copia de prueba sin publicar; oye pero no anuncia, para no avisar de algo que nadie puede bajar
function A.Empezar(version, muda)
	A.version, A.mia, A.muda = version, A.Leer(version), muda
	if not A.mia or not (C_ChatInfo and C_ChatInfo.SendAddonMessage and C_ChatInfo.RegisterAddonMessagePrefix) then return end
	C_ChatInfo.RegisterAddonMessagePrefix(A.PREFIJO)
	local f = CreateFrame("Frame")
	f:SetScript("OnEvent", function(_, e, ...) if e == "CHAT_MSG_ADDON" then A.Oir(...) else grupo() end end)
	f:RegisterEvent("CHAT_MSG_ADDON")
	f:RegisterEvent("GROUP_ROSTER_UPDATE")
	C_Timer.After(15, function() A.Pedir("GUILD") grupo() end)
end
