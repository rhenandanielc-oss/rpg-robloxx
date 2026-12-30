-- Dragoes_Combate/Alvos (servidor) - 26/12: quem um dragao pode ferir no jogo, sem varrer o mapa inteiro.
-- Junta as pessoas e os animais que tem a tag "ArmasCriatura" (posta pelo sistema de armas em todo modelo com ReceberDano).
-- Regra 19: selvagem nao ataca a propria especie (os tres dragoes contam como uma); especies diferentes se atacam; animal de
-- jogador nunca fere o dono, e so fere outra pessoa ou o animal dela com workspace.PvPAtivo.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local SS = game:GetService("ServerStorage")
local A = {}
-- tamanho do corpo para os golpes em area (o centro do animal fica longe da pele)
local RAIO = { CrocodiloPrimordial = 9, LoboAncestral = 4, LoboArtico = 4, Urso = 6, UrsoSilvestre = 6 }
-- cada especie tem a sua escala de vida (lobo selvagem 40, crocodilo 950): quanto do dano do dragao vale nela. PROVISORIO
local ESCALA = { CrocodiloPrimordial = 2.6 }
function A.raiz(m) return m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")) end
function A.ehDragao(m) return m:GetAttribute("FormaRegional") ~= nil end
-- 28/12 (regra 19): os tres dragoes contam como uma especie; a Wyvern nao conta como dragao, e e outra especie
function A.mesma(a, b) return A.ehDragao(a) and A.ehDragao(b) and (a:GetAttribute("FormaRegional") == "Wyvern") == (b:GetAttribute("FormaRegional") == "Wyvern") end
function A.corpo(m) if m:FindFirstChildOfClass("Humanoid") then return 0 end; return m:GetAttribute("CorpoRaio") or RAIO[m:GetAttribute("Especie") or ""] or (A.ehDragao(m) and 8) or 3 end
function A.escala(m) return ESCALA[m:GetAttribute("Especie") or ""] or 1 end
function A.vivo(m)
	if typeof(m) ~= "Instance" or not m.Parent then return false end
	local h = m:FindFirstChildOfClass("Humanoid"); if h then return h.Health > 0 end
	return not m:GetAttribute("Incapacitado") and m:GetAttribute("Estado") ~= "Morto" and not m:GetAttribute("Abatida") and (m:GetAttribute("Vida") or 1) > 0
end
local function dono(m) local d = m:GetAttribute("DonoUserId"); return type(d) == "number" and d ~= 0 and d or nil end
A.dono = dono
function A.pvp() return workspace:GetAttribute("PvPAtivo") == true end
-- de = quem ataca (modelo do dragao); m = alvo
function A.pode(de, m)
	if m == de or not A.vivo(m) then return false end
	local dd = dono(de); local plr = Players:GetPlayerFromCharacter(m)
	if plr and m:GetAttribute("Protegido") then return false end             -- 28/12: igual aos outros animais (ex.: enterrado junto com o escorpiao)
	if plr then return not dd or (plr.UserId ~= dd and A.pvp()) end
	if dd and m:GetAttribute("AliadoDe") == dd then return false end
	local dm = dono(m)
	if dd then return dm == nil or (dm ~= dd and A.pvp()) end
	return not (dm == nil and A.mesma(de, m))                                 -- dois selvagens: dragao nao ataca dragao, Wyvern nao ataca Wyvern
end
-- todos os modelos que podem ser alvo de 'de' (perto = distancia maxima, opcional)
function A.lista(de, perto)
	local L = {}; local o = de:GetPivot().Position
	local function por(m) local r = A.raiz(m); if r and (not perto or (r.Position - o).Magnitude <= perto) and A.pode(de, m) then table.insert(L, m) end end
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then por(p.Character) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:IsDescendantOf(workspace) then por(m) end end
	local pasta = dono(de) and workspace:FindFirstChild("Missoes_Inimigos")          -- inimigos de missao: so o dragao de jogador
	if pasta then for _, m in ipairs(pasta:GetChildren()) do if m:IsA("Model") then por(m) end end end
	return L
end
-- modelos que os raios de chao, parede e tiro devem ignorar (corpos vivos)
local cacheCorpos, tCorpos = {}, -1
function A.corpos(de, semNinho)
	if os.clock() - tCorpos > 0.25 then
		tCorpos = os.clock(); cacheCorpos = {}
		for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(cacheCorpos, p.Character) end end
		for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:IsDescendantOf(workspace) then table.insert(cacheCorpos, m) end end
		local fx = workspace:FindFirstChild("VFX_Temporarios"); if fx then table.insert(cacheCorpos, fx) end
	end
	local L = table.clone(cacheCorpos); table.insert(L, de)
	-- o proprio ninho nao protege quem se esconde nele: os golpes do dono passam pelos galhos
	local ref = not semNinho and de and de:FindFirstChild("NinhoRef"); local n = ref and ref.Value
	if n then table.insert(L, n); local v = n:FindFirstChild("Visual"); if v and v:IsA("ObjectValue") and v.Value then table.insert(L, v.Value) end end
	return L
end
-- Sistema de armas do jogador (bloqueio, bloqueio perfeito, dash e queda). Sem ele, o golpe entra inteiro.
local function fn(n) local f = SS:FindFirstChild(n); return f and f:IsA("BindableFunction") and f or nil end
-- agarrao/congelar: "esquivou" ou "perfeito" = nao prende
function A.escapaDePrender(alvo, de, desde)
	local plr = Players:GetPlayerFromCharacter(alvo); local f = plr and fn("Golpe_Especial"); if not f then return false end
	local ok, r = pcall(f.Invoke, f, plr, "prende", de, desde or 0); return ok and (r == "esquivou" or r == "perfeito"), r
end
-- investida: derruba; "esquivou"/"perfeito" = nem dano leva
function A.investida(alvo, de)
	local plr = Players:GetPlayerFromCharacter(alvo); local f = plr and fn("Golpe_Especial"); if not f then return nil end
	local ok, r = pcall(f.Invoke, f, plr, "investida", de, 0); return ok and r or nil
end
-- golpe comum em pessoa: quanto do dano ainda entra (dash = nada, bloqueio = parte, bloqueio perfeito = nada)
function A.guarda(alvo, de, dano, origem)
	local plr = Players:GetPlayerFromCharacter(alvo); local f = plr and fn("Armas_Guarda"); if not f then return dano end
	local ok, r, res = pcall(f.Invoke, f, plr, dano, origem, de); if ok and type(r) == "number" then return r, res end; return dano
end
-- inimigo de missao (Humanoid proprio, vida cuidada pelo sistema das missoes)
local Luta
function A.inimigo(m, plr, dano, dir)
	if not (m.Parent and m.Parent.Name == "Missoes_Inimigos") then return nil end
	if Luta == nil then
		local M = SS:FindFirstChild("Missoes"); local l = M and M:FindFirstChild("Luta"); local ok, r = pcall(function() return l and require(l) end); Luta = ok and type(r) == "table" and r.ferirInimigo and r or false
	end
	return Luta and plr and Luta.ferirInimigo(m, plr, dano, false, dir) or nil
end
return A
