-- LoboRefugio (ModuleScript filho de LoboKit_Servidor) — 14/12/2026 lote "Refugio com portal" [PROVISORIO]
-- Decisoes do usuario (14/12): o ovo pego no ninho vai direto ao Refugio e choca la; o lobo nasce no Refugio e e chamado
-- pela mochila; Refugio = area propria de cada jogador (so ele entra), separada do mapa, no mesmo servidor; acesso por uma
-- arvore-portal ancestral na Floresta Ancestral e pela Pedra de chamado (item que so vira por missoes/materiais: M4/M5 ainda
-- nao existem, entao hoje so o gancho de teste da a pedra); ovos e animais ficam salvos entre sessoes (DataStore).
-- Feito SO para o Lobo (o modulo comum da mochila/refugio nao foi tocado). Numeros em ConfigKitLobo.RefugioPortal.
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local Rep = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SS = game:GetService("ServerStorage")

local M = {}
local C, RP, K
local dados = {}          -- uid -> {carregado, d = {v, ovo = {fim}?, lobo, pedra, ninhoVolta}, sujo}
local dentro = {}         -- uid -> {volta = CFrame}
local areas = {}          -- uid -> {modelo, slot, base, spawn, ovoCF, loboCF}
local slots = {}          -- slot -> uid
local pedraAte = {}       -- uid -> recarga da pedra (hora do servidor)
M.falhar = 0              -- TESTE: as proximas N chamadas ao DataStore falham
M.atraso = 0              -- TESTE: a proxima chamada ao DataStore espera N s (gravacao lenta)
local pendentes = {}      -- uid -> reg de quem saiu com a gravacao falhando (tenta de novo neste servidor)
M.memoria = nil           -- Studio sem acesso a API: guarda em memoria (mesmo caminho de codigo)
local store
local RE

local function agora() return workspace:GetServerTimeNow() end
local function log(s) C.log("[REFUGIO] " .. s) end

-- ------------------------------------------------------------------ dados (DataStore)
local function lojaMemoria()
	M.memoria = M.memoria or {}
	local mem = M.memoria
	local function copia(t) if type(t) ~= "table" then return t end local r = {} for k, v in pairs(t) do r[k] = copia(v) end return r end
	return {
		GetAsync = function(_, chave) return copia(mem[chave]) end,
		UpdateAsync = function(_, chave, fn) local novo = fn(copia(mem[chave])); if novo ~= nil then mem[chave] = copia(novo) end; return novo end,
	}
end
local function chamarDS(fn)
	if M.falhar > 0 then M.falhar -= 1; return false, "falha simulada (teste)" end
	if M.atraso > 0 then local a = M.atraso; M.atraso = 0; task.wait(a) end
	if not store then
		local ok, s = pcall(DSS.GetDataStore, DSS, RP.dataStore)
		if not ok then return false, s end
		store = s
	end
	local ok, r = pcall(fn)
	if not ok and RunService:IsStudio() and not M.memoria and tostring(r):find("API") then  -- Studio sem acesso a API
		log("Studio sem acesso ao DataStore (" .. tostring(r) .. "): usa memoria nesta sessao")
		store = lojaMemoria(); ok, r = pcall(fn)
	end
	return ok, r
end
local function vazio() return {v = 0, lobo = false, pedra = false, ninhoVolta = 0} end

local function atributosOvo(uid)                                          -- o atributo do jogador acompanha o ovo dos dados (inclusive vindo de outra sessao)
	local reg = dados[uid]; local plr = Players:GetPlayerByUserId(uid)
	if not plr or not reg or reg.d ~= (dados[uid] and dados[uid].d) then return end
	local ovo = reg.d.ovo
	plr:SetAttribute("OvoLoboCarregado", (ovo and ovo.carregando) and true or nil)
	plr:SetAttribute("OvoRefugioFim", (ovo and ovo.fim) or nil)
end
local function salvar(uid, motivo, regX)
	local reg = regX or dados[uid]
	if not reg or not reg.carregado then return false end
	while reg.gravando do task.wait(0.1) end                                -- uma gravacao por vez por jogador (em fila)
	reg.gravando = true
	local rev = reg.rev or 0                                                -- revisao local desta copia
	local base = reg.d.v or 0
	local copia = table.clone(reg.d); if copia.ovo then copia.ovo = table.clone(copia.ovo) end
	for tent = 1, 3 do
		local mesclou = false
		local ok, r = chamarDS(function()
			return store:UpdateAsync("u_" .. uid, function(velho)
				local novo = table.clone(copia)
				if type(velho) == "table" and (velho.v or 0) > base then          -- outra sessao gravou depois: MESCLA, nunca perde
					mesclou = true                                                -- lobo, pedra nem ovo (o ovo so some se virou lobo)
					novo.lobo = novo.lobo == true or velho.lobo == true
					novo.pedra = novo.pedra == true or velho.pedra == true
					novo.ninhoVolta = math.max(novo.ninhoVolta or 0, velho.ninhoVolta or 0)
					if novo.lobo then novo.ovo = nil elseif type(velho.ovo) == "table" and (not novo.ovo or (novo.ovo.carregando and velho.ovo.fim)) then novo.ovo = table.clone(velho.ovo) end
				end
				novo.v = math.max(base, type(velho) == "table" and velho.v or 0) + 1
				return novo
			end)
		end)
		if ok and r then
			reg.d.v = r.v
			if (reg.rev or 0) == rev then
				reg.d.lobo, reg.d.pedra, reg.d.ovo, reg.d.ninhoVolta = r.lobo, r.pedra, r.ovo, r.ninhoVolta
				reg.sujo = false
				if dados[uid] == reg then atributosOvo(uid) end
			else                                                                -- mudou durante a gravacao: o local e mais novo; junta e grava de novo
				reg.d.lobo = reg.d.lobo == true or r.lobo == true
				reg.d.pedra = reg.d.pedra == true or r.pedra == true
				reg.d.ninhoVolta = math.max(reg.d.ninhoVolta or 0, r.ninhoVolta or 0)
				if reg.d.lobo then reg.d.ovo = nil
				elseif type(r.ovo) == "table" and r.ovo.fim and (not reg.d.ovo or reg.d.ovo.carregando) then
					reg.d.ovo = table.clone(r.ovo)                                  -- conferencia do Codex 14/12: ovo ja colocado (outra sessao) vale mais que o carregado
				end
				if dados[uid] == reg then atributosOvo(uid) end
				reg.sujo = true
				log(string.format("salvar %d (%s): mudou durante a gravacao; grava de novo", uid, motivo))
				task.defer(salvar, uid, "mudou durante a gravacao", reg)
			end
			reg.gravando = false
			log(string.format("salvo %d (%s)%s: v%d ovo=%s lobo=%s pedra=%s", uid, motivo, mesclou and " MESCLADO com outra sessao" or "", r.v, tostring(r.ovo ~= nil), tostring(r.lobo), tostring(r.pedra)))
			return true
		end
		log(string.format("salvar %d (%s) falhou (%d/3): %s", uid, motivo, tent, tostring(r)))
		task.wait(tent)
	end
	reg.sujo = true                                                         -- tenta de novo no ciclo de 30 s e ao sair
	reg.gravando = false
	return false
end
local function mudou(uid, motivo) local reg = dados[uid]; if reg then reg.rev = (reg.rev or 0) + 1; reg.sujo = true; task.spawn(salvar, uid, motivo) end end

-- ------------------------------------------------------------------ visual (pecas do Studio, provisorio)
local function parte(pai, nome, tam, cf, cor, mat, colide)
	local q = Instance.new("Part"); q.Name = nome; q.Size = tam; q.CFrame = cf; q.Color = cor; q.Material = mat or Enum.Material.Wood
	q.Anchored = true; q.CanCollide = colide == true; q.CanQuery = colide == true; q.CanTouch = false; q.Parent = pai; return q
end
local function bola(pai, nome, d, pos, cor, mat)
	local q = parte(pai, nome, Vector3.new(d, d, d), CFrame.new(pos), cor, mat or Enum.Material.Grass); q.Shape = Enum.PartType.Ball; return q
end
local function vagalumes(p, cor, n)
	local e = Instance.new("ParticleEmitter"); e.Name = "Vagalumes"; e.Color = ColorSequence.new(cor)
	e.LightEmission = 1; e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.18), NumberSequenceKeypoint.new(1, 0)})
	e.Transparency = NumberSequence.new(0.15); e.Lifetime = NumberRange.new(2.5, 4); e.Rate = n or 6
	e.Speed = NumberRange.new(0.6, 1.4); e.SpreadAngle = Vector2.new(60, 60); e.Acceleration = Vector3.new(0, 0.4, 0)
	e.Parent = p; return e
end
local CASCA, ESCURO, VERDES = Color3.fromRGB(74, 58, 42), Color3.fromRGB(22, 19, 16), {Color3.fromRGB(58, 92, 46), Color3.fromRGB(70, 104, 52), Color3.fromRGB(48, 80, 40)}
local BRILHO = Color3.fromRGB(130, 225, 190)

-- arvore antiga e oca: o oco brilha de leve e e a porta (ProximityPrompt)
local function arvorePortal(pai, cf, nome, texto)
	local m = Instance.new("Model"); m.Name = nome
	local tr = parte(m, "Tronco", Vector3.new(26, 12, 12), cf * CFrame.new(0, 13, 0) * CFrame.Angles(0, 0, math.rad(90)), CASCA, Enum.Material.Wood, true)
	tr.Shape = Enum.PartType.Cylinder
	for i = 1, 5 do                                                         -- musgo no tronco
		local a = i * 1.3
		local mu = parte(m, "Musgo", Vector3.new(3, 5, 0.6), cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 3 + i * 2.6, -5.9), Color3.fromRGB(76, 98, 52), Enum.Material.Grass)
		if math.abs(math.sin(a)) < 0.35 and math.cos(a) > 0 then mu:Destroy() end   -- nao cobre o oco
	end
	for i = 1, 7 do                                                         -- raizes abertas
		local a = i / 7 * math.pi * 2 + 0.3
		local r = parte(m, "Raiz", Vector3.new(2.2, 1.6, 7), cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.6, -7.5) * CFrame.Angles(math.rad(-14), 0, 0), CASCA, Enum.Material.Wood)
		r.Color = CASCA:Lerp(ESCURO, 0.15)
	end
	for i = 1, 3 do                                                         -- galhos grossos
		local a = i * 2.1
		local g = parte(m, "Galho", Vector3.new(2, 2, 11), cf * CFrame.new(0, 21, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 1, -5) * CFrame.Angles(math.rad(35), 0, 0), CASCA)
	end
	local copa = {{0, 29, 0, 18}, {-9, 26, 3, 14}, {9, 27, -2, 14}, {3, 26, 9, 13}, {-3, 28, -9, 13}, {0, 35, 1, 12},
		{-12, 23, -6, 10}, {12, 23, 6, 10}, {6, 32, -7, 11}, {-7, 32, 6, 11}, {-14, 27, 7, 9}, {13, 28, -8, 9}}
	for i, c in ipairs(copa) do bola(m, "Folhas", c[4], (cf * CFrame.new(c[1], c[2], c[3])).Position, VERDES[i % 3 + 1]:Lerp(Color3.fromRGB(40, 66, 34), (i % 4) * 0.12)) end
	local oco = parte(m, "Oco", Vector3.new(4.6, 7.5, 0.6), cf * CFrame.new(0, 4.4, -6.05), ESCURO, Enum.Material.SmoothPlastic)
	local arco = parte(m, "OcoArco", Vector3.new(4.6, 4.6, 0.6), cf * CFrame.new(0, 8.1, -6.05), ESCURO, Enum.Material.SmoothPlastic)
	arco.Shape = Enum.PartType.Cylinder; arco.CFrame = cf * CFrame.new(0, 8.1, -6.05) * CFrame.Angles(0, math.rad(90), 0)
	local brilho = parte(m, "Brilho", Vector3.new(3.8, 6.6, 0.2), cf * CFrame.new(0, 4.3, -6.4), BRILHO, Enum.Material.Neon)
	brilho.Transparency = 0.55
	local luz = Instance.new("PointLight"); luz.Color = BRILHO; luz.Range = 14; luz.Brightness = 1.2; luz.Parent = brilho
	vagalumes(brilho, BRILHO, 5)
	local pr = Instance.new("ProximityPrompt"); pr.ActionText = texto; pr.ObjectText = "Árvore ancestral"; pr.HoldDuration = 0.6
	pr.MaxActivationDistance = 10; pr.RequiresLineOfSight = false; pr.Parent = oco
	m.PrimaryPart = tr; m.Parent = pai
	return m, pr
end

local function ovoModelo(pai, cf)
	local m = Instance.new("Model"); m.Name = "OvoRefugio"
	local o = parte(m, "Ovo", Vector3.new(2.4, 3.2, 2.4), cf, Color3.fromRGB(214, 206, 188), Enum.Material.Marble)
	local me = Instance.new("SpecialMesh"); me.MeshType = Enum.MeshType.Sphere; me.Parent = o
	for i = 1, 6 do
		local pt = parte(o, "Pinta", Vector3.new(0.5, 0.5, 0.18), cf * CFrame.Angles(0, i * 1.05, 0) * CFrame.new(0, (i % 3 - 1) * 0.7, -1.12), Color3.fromRGB(70, 66, 62), Enum.Material.SmoothPlastic)
		local mp = Instance.new("SpecialMesh"); mp.MeshType = Enum.MeshType.Sphere; mp.Parent = pt
	end
	local bb = Instance.new("BillboardGui"); bb.Name = "Tempo"; bb.Size = UDim2.fromOffset(150, 34); bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.MaxDistance = 40; bb.AlwaysOnTop = false; bb.Parent = o
	local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.TextColor3 = Color3.fromRGB(240, 232, 210)
	t.TextStrokeTransparency = 0.4; t.Font = Enum.Font.GothamBold; t.TextScaled = true; t.Text = ""; t.Parent = bb
	m.PrimaryPart = o; m.Parent = pai
	return m
end

-- clareira do Refugio (uma por jogador, longe do mapa): chao de grama, borda de arvores, pedras, vagalumes, arvore de saida
local function construirArea(uid)
	local slot = 1; while slots[slot] do slot += 1 end
	slots[slot] = uid
	local base = CFrame.new(RP.origem + Vector3.new(slot * RP.passo, 0, 0))
	if RP.colunas then local c, l = (slot - 1) % RP.colunas, (slot - 1) // RP.colunas; base = CFrame.new(RP.origem + Vector3.new(c * RP.passo, 0, l * RP.passo)) end
	if RP.pecasMapa and M.construirComMapa then
		local a = M.construirComMapa(uid, slot, base); if a then return a end
	end
	local pasta = workspace:FindFirstChild("Refugios") or Instance.new("Folder"); pasta.Name = "Refugios"; pasta.Parent = workspace
	local m = Instance.new("Model"); m.Name = "Refugio_" .. uid
	local R = RP.raio
	local chao = parte(m, "Chao", Vector3.new(4, R * 2, R * 2), base * CFrame.new(0, -2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(84, 112, 56), Enum.Material.Grass, true)
	chao.Shape = Enum.PartType.Cylinder
	local terra = parte(m, "Terra", Vector3.new(14, R * 2 + 6, R * 2 + 6), base * CFrame.new(0, -9, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(92, 72, 52), Enum.Material.Ground, false)
	terra.Shape = Enum.PartType.Cylinder
	local rnd = Random.new(uid % 100000 + 7)
	for anel = 1, 2 do                                                      -- borda de mata densa (dois aneis desencontrados)
		local n = anel == 1 and 22 or 18
		for i = 1, n do
			local a = (i + (anel - 1) * 0.5) / n * math.pi * 2 + rnd:NextNumber(-0.06, 0.06)
			local r = R - (anel == 1 and rnd:NextNumber(3, 6) or rnd:NextNumber(10, 14))
			local p = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r)
			local h = rnd:NextNumber(16, 26) + (anel == 1 and 4 or 0)
			local d = rnd:NextNumber(2.6, 3.8)
			local t = parte(m, "Tronco", Vector3.new(h, d, d), p * CFrame.new(0, h / 2, 0) * CFrame.Angles(rnd:NextNumber(-0.05, 0.05), 0, math.rad(90)), CASCA:Lerp(ESCURO, rnd:NextNumber(0, 0.25)), Enum.Material.Wood, true)
			t.Shape = Enum.PartType.Cylinder
			for j = 1, 4 do
				local o = Vector3.new(rnd:NextNumber(-4, 4), h - 3 + rnd:NextNumber(-2, 5), rnd:NextNumber(-4, 4))
				bola(m, "Folhas", rnd:NextNumber(10, 15), (p * CFrame.new(o)).Position, VERDES[(i + j) % 3 + 1]:Lerp(Color3.fromRGB(36, 60, 30), rnd:NextNumber(0, 0.35)))
			end
		end
	end
	for i = 1, 26 do                                                        -- arbustos no pe da mata
		local a = rnd:NextNumber(0, math.pi * 2); local r = R - rnd:NextNumber(8, 16)
		local d = rnd:NextNumber(4, 7)
		local q = bola(m, "Arbusto", d, (base * CFrame.Angles(0, a, 0) * CFrame.new(0, d * 0.25, -r)).Position, VERDES[i % 3 + 1]:Lerp(Color3.fromRGB(90, 110, 50), rnd:NextNumber(0, 0.3)))
	end
	local FLOR = {Color3.fromRGB(240, 236, 220), Color3.fromRGB(236, 206, 90), Color3.fromRGB(170, 140, 210)}
	for i = 1, 34 do                                                        -- flores miudas na grama
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(8, R - 18)
		local q = bola(m, "Flor", 0.6, (base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.3, -r)).Position, FLOR[i % 3 + 1], Enum.Material.SmoothPlastic)
	end
	for i = 1, 7 do                                                         -- pedras com musgo
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(18, R - 14)
		local s = rnd:NextNumber(2.5, 5)
		local q = parte(m, "Pedra", Vector3.new(s * 1.4, s, s * 1.1), base * CFrame.Angles(0, a, 0) * CFrame.new(0, s * 0.3, -r) * CFrame.Angles(rnd:NextNumber(-0.3, 0.3), a, 0), Color3.fromRGB(110, 112, 104), Enum.Material.Rock, true)
	end
	for i = 1, 24 do                                                        -- parede invisivel na borda
		local a = i / 24 * math.pi * 2
		local w = parte(m, "Limite", Vector3.new(2 * math.pi * R / 24 + 2, 40, 2), base * CFrame.Angles(0, a, 0) * CFrame.new(0, 18, -(R - 1)), Color3.new(), Enum.Material.SmoothPlastic, true)
		w.Transparency = 1
	end
	local centro = parte(m, "Centro", Vector3.new(1, 1, 1), base * CFrame.new(0, 4, 0), Color3.new(), Enum.Material.SmoothPlastic); centro.Transparency = 1
	vagalumes(centro, Color3.fromRGB(255, 226, 150), 4).SpreadAngle = Vector2.new(180, 180)
	local luz = Instance.new("PointLight"); luz.Color = Color3.fromRGB(255, 220, 170); luz.Range = 40; luz.Brightness = 0.6; luz.Parent = centro
	local saidaCF = base * CFrame.new(0, 0, -(R - 20)) * CFrame.Angles(0, math.pi, 0)  -- olhando o centro
	local _, prSaida = arvorePortal(m, saidaCF, "ArvoreSaida", "Voltar à floresta")
	prSaida.Triggered:Connect(function(plr) if plr.UserId == uid then M.sair(plr, "arvore de saida") end end)
	-- ninho do ovo e lugar de descanso do lobo
	local ninhoCF = base * CFrame.new(-12, 0, 6)
	local fundo = parte(m, "Ninho", Vector3.new(0.6, 6, 6), ninhoCF * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(78, 74, 46), Enum.Material.Grass)
	fundo.Shape = Enum.PartType.Cylinder
	for i = 1, 12 do parte(m, "Galho", Vector3.new(0.35, 0.35, 3.4), ninhoCF * CFrame.Angles(0, i / 12 * math.pi * 2, 0) * CFrame.new(2.6, 0.55 + (i % 2) * 0.3, 0) * CFrame.Angles(math.rad(8), math.rad(14), 0), Color3.fromRGB(92, 70, 48)) end
	local spawn = saidaCF * CFrame.new(0, 3, -24)                          -- na frente da arvore de saida (longe da copa)
	m.PrimaryPart = chao; m.Parent = pasta
	local a = {modelo = m, slot = slot, base = base, spawn = spawn, ovoCF = ninhoCF * CFrame.new(0, 1.9, 0), loboCF = ninhoCF * CFrame.new(7, 0, 3)}
	M.promptNinho(a, fundo, uid)
	areas[uid] = a
	log(string.format("area do %d criada (vaga %d)", uid, slot))
	return a
end
local function garantirArea(uid) return areas[uid] or construirArea(uid) end
local function apagarArea(uid)
	local a = areas[uid]; if not a then return end
	areas[uid] = nil; slots[a.slot] = nil; a.modelo:Destroy()
	if a.terreno then workspace.Terrain:FillCylinder(a.base * CFrame.new(0, -4, 0), 80, RP.raio + 56, Enum.Material.Air) end   -- morro de fora vai ate R+50
end

-- ------------------------------------------------------------------ lobo no Refugio
local function alturaPivo() local b = SS:FindFirstChild("LoboAncestral_Modelo"); return b and b:GetAttribute("AlturaPivo") or 0 end
local function moverLobo(L, pos, olhar)
	C.noChao(L, pos, olhar, alturaPivo())
	if L.ia then L.ia.mov = nil; L.ia.andando = false end
end
local function exibirLobo(L, a, ficar)                                     -- guardado, mas visivel ao dono dentro da clareira
	if L.estado ~= "Refugio" or not L.refugioSalvo then return end
	if not ficar then moverLobo(L, a.loboCF.Position, (a.spawn.Position - a.loboCF.Position) * Vector3.new(1, 0, 1)) end
	for p, v in pairs(L.refugioSalvo) do
		if p.Parent and (p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture")) then p.Transparency = v[1] end
	end
	pcall(L.C.base, "Repouso", 0.3)
	L.exibidoRefugio = true
	if RP.vida and C.K.IA2 and C.K.IA2.vidaRefugio then C.K.IA2.vidaRefugio(L, a) end   -- 14/12: vive na clareira e vem ao dono
end
local function esconderLobo(L)
	if not L.exibidoRefugio then return end
	L.exibidoRefugio = nil
	if L.vidaRefugio and C.K.IA2 and C.K.IA2.vidaRefugio then C.K.IA2.vidaRefugio(L, nil) end
	if L.estado ~= "Refugio" or not L.refugioSalvo then return end           -- ja foi chamado: o Chamar restaurou tudo
	for p in pairs(L.refugioSalvo) do
		if p.Parent and (p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture")) then p.Transparency = 1 end
	end
end
function M.guardar(L, motivo)                                              -- lobo saudavel guardado: o Chamar libera na hora e volta cheio
	local uid = L.donoUid or 0
	L.estado = "Retirado"; C.K.irRefugio(L, motivo)
	C.K.refugioAte[uid] = agora(); L.modelo:SetAttribute("RefugioAte", agora())
	L.refugioCheio = true
end

-- ------------------------------------------------------------------ entrar / sair
local function emCombate(plr)
	local t = C.K.combateDono[plr.UserId] or 0
	local ch = plr.Character; if ch then t = math.max(t, ch:GetAttribute("UltimoCombate") or 0) end
	return agora() - t < RP.semCombateSeg
end
local function teleportar(plr, cf)
	RE:FireClient(plr, "fade")
	if workspace.StreamingEnabled then pcall(plr.RequestStreamAroundAsync, plr, cf.Position, 4) end   -- o cliente carrega o lugar antes
	task.wait(0.35)
	local ch = plr.Character; if ch then ch:PivotTo(cf) end
end
local function recusar(plr, por) log(plr.Name .. " nao entrou: " .. por); RE:FireClient(plr, "recusado", por); return false, por end
function M.entrar(plr, voltaCF, origem)
	local uid = plr.UserId
	local reg = dados[uid]
	if dentro[uid] then return recusar(plr, "ja esta no refugio") end
	if not reg or not reg.carregado then return recusar(plr, "dados do refugio nao carregaram") end
	local ch = plr.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart"); local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return recusar(plr, "sem personagem") end
	if hum.SeatPart then return recusar(plr, "montado: desca antes") end
	if emCombate(plr) then return recusar(plr, "em combate") end
	local a = garantirArea(uid)
	dentro[uid] = {volta = voltaCF}
	plr:SetAttribute("NoRefugioPessoal", true)
	log(plr.Name .. " entrou (" .. origem .. ")")
	teleportar(plr, a.spawn)
	local L = C.loboDe(uid)
	if L then
		if L.estado == "Refugio" then exibirLobo(L, a)
		elseif L.estado == "Livre" then moverLobo(L, (a.spawn * CFrame.new(5, 0, 2)).Position, a.spawn.LookVector) end   -- vem junto
	end
	M.atualizarOvo(uid)
	return true
end
function M.sair(plr, motivo)
	local uid = plr.UserId; local e = dentro[uid]
	if not e then return false end
	dentro[uid] = nil; plr:SetAttribute("NoRefugioPessoal", nil)
	log(plr.Name .. " saiu (" .. motivo .. ")")
	local L = C.loboDe(uid)
	if L then
		if L.exibidoRefugio then esconderLobo(L)
		elseif L.estado == "Livre" and plr.Character then moverLobo(L, (e.volta * CFrame.new(5, 0, 3)).Position, e.volta.LookVector) end
	end
	if plr.Character and motivo ~= "morreu" then teleportar(plr, e.volta) end
	if RP.apagarSeg then                                                    -- a clareira so existe com o dono dentro
		local a = areas[uid]
		task.delay(RP.apagarSeg, function() if a and areas[uid] == a and not dentro[uid] then apagarArea(uid) end end)
	end
	return true
end

-- ------------------------------------------------------------------ ovo: chega pelo ninho, choca no Refugio
function M.bloqueioOvo(plr)
	local reg = dados[plr.UserId]
	if not reg or not reg.carregado then return "dados do refugio nao carregaram" end
	if reg.d.ovo then return reg.d.ovo.carregando and "ja carrega um ovo" or "ja tem um ovo no refugio" end
	if reg.d.lobo or C.loboDe(plr.UserId) then return "ja tem lobo" end
end
function M.receberOvo(plr, ninhoVolta)
	local uid = plr.UserId; local reg = dados[uid]
	reg.d.ninhoVolta = ninhoVolta or reg.d.ninhoVolta
	if RP.colocarOvo then                                                   -- fica com o jogador ate ele colocar no ninho do Refugio
		reg.d.ovo = {carregando = true}
		plr:SetAttribute("OvoLoboCarregado", true)
		log(plr.Name .. ": pegou o ovo (coloque no ninho do Refugio)")
		mudou(uid, "pegou ovo")
		M.atualizarOvo(uid)
		return
	end
	reg.d.ovo = {fim = agora() + RP.chocarSeg}
	plr:SetAttribute("OvoRefugioFim", reg.d.ovo.fim)
	log(string.format("%s: ovo foi para o refugio (choca em %d s)", plr.Name, RP.chocarSeg))
	mudou(uid, "pegou ovo")
	M.atualizarOvo(uid)
end
function M.colocarOvo(plr)
	local uid = plr.UserId; local reg = dados[uid]
	if not dentro[uid] or not areas[uid] then return recusar(plr, "fora do refugio") end
	if not reg or not reg.carregado or not reg.d.ovo or not reg.d.ovo.carregando then return recusar(plr, "sem ovo para colocar") end
	reg.d.ovo = {fim = agora() + RP.chocarSeg}
	plr:SetAttribute("OvoLoboCarregado", nil); plr:SetAttribute("OvoRefugioFim", reg.d.ovo.fim)
	log(string.format("%s colocou o ovo no ninho (choca em %d s)", plr.Name, RP.chocarSeg))
	mudou(uid, "colocou o ovo")
	M.atualizarOvo(uid)
	return true
end
function M.promptNinho(a, parteNinho, uid)                                 -- "Colocar ovo": so aparece com o dono carregando um ovo
	local pr = Instance.new("ProximityPrompt"); pr.Name = "ColocarOvo"; pr.ActionText = "Colocar ovo"; pr.ObjectText = "Ninho"
	pr.HoldDuration = 0.8; pr.MaxActivationDistance = 11; pr.RequiresLineOfSight = false; pr.Enabled = false; pr.Parent = parteNinho
	pr.Triggered:Connect(function(plr) if plr.UserId == uid then M.colocarOvo(plr) end end)
	a.promptOvo = pr
end
function M.atualizarOvo(uid)
	local a = areas[uid]; if not a then return end
	local reg = dados[uid]; local ovo = reg and reg.d.ovo
	if a.promptOvo then a.promptOvo.Enabled = ovo ~= nil and ovo.carregando == true end
	local m = a.modelo:FindFirstChild("OvoRefugio")
	if ovo and ovo.carregando then ovo = nil end
	if not ovo then if m and not a.racha then m:Destroy() end return end
	if not m then m = ovoModelo(a.modelo, a.ovoCF) end
	local falta = math.max(0, ovo.fim - agora())
	local t = m.Ovo.Tempo.T; falta = math.ceil(falta); t.Text = falta > 0 and string.format("%d:%02d", falta // 60, falta % 60) or ""
end
local function rachar(a)                                                   -- treme forte e a casca racha
	local m = a.modelo:FindFirstChild("OvoRefugio"); if not m then return end
	a.racha = true
	local cf = a.ovoCF; local t0 = os.clock()
	while os.clock() - t0 < 2.2 and m.Parent do
		local k = (os.clock() - t0) / 2.2
		m:PivotTo(cf * CFrame.Angles(0, 0, math.sin(os.clock() * (14 + 26 * k)) * math.rad(6 + 16 * k))); task.wait(0.04)
	end
	for i = 1, 8 do
		local an = i / 8 * math.pi * 2
		local q = Instance.new("Part"); q.Name = "Casca"; q.Size = Vector3.new(1, 0.7, 0.2); q.Color = Color3.fromRGB(214, 206, 188); q.Material = Enum.Material.Marble
		q.CFrame = cf * CFrame.Angles(0, an, 0) * CFrame.new(0, (i % 3) * 0.6, -1.2); q.CanQuery = false; q.CanTouch = false
		q.AssemblyLinearVelocity = (cf * CFrame.Angles(0, an, 0)).LookVector * -10 + Vector3.new(0, 14, 0); q.Parent = a.modelo
		game:GetService("Debris"):AddItem(q, 3)
	end
	m:Destroy(); a.racha = nil
end
local function nascer(plr, reg)
	local uid = plr.UserId
	reg.nascendo = true
	reg.d.ovo = nil; reg.d.lobo = true                                      -- um so registro: o ovo vira lobo (nunca os dois, nunca nenhum)
	plr:SetAttribute("OvoRefugioFim", nil)
	C.K.chocado[uid] = true
	mudou(uid, "nasceu o lobo")
	local a = dentro[uid] and garantirArea(uid) or areas[uid]
	if a and dentro[uid] then rachar(a) elseif a then local m = a.modelo:FindFirstChild("OvoRefugio"); if m then m:Destroy() end end
	if not C.loboDe(uid) then
		local ch = plr.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hrp then
			C.darLobo(plr, hrp)
			local L = C.loboDe(uid)
			if L then
				if a then moverLobo(L, a.ovoCF.Position, (a.spawn.Position - a.ovoCF.Position) * Vector3.new(1, 0, 1)) end
				reg.jaCriado = true
				M.guardar(L, "nasceu no refugio")
				if a and dentro[uid] then exibirLobo(L, a, true) end
			end
		end
	end
	reg.nascendo = nil
	log("nasceu o lobo de " .. plr.Name .. " no refugio")
end

-- ------------------------------------------------------------------ pedra de chamado
local function portalPedra(plr, cf)
	local m = Instance.new("Model"); m.Name = "PortalPedra_" .. plr.UserId
	for i = 1, 9 do                                                         -- arco de pedras
		local a = math.rad(-100 + i * 20)
		local p = cf * CFrame.new(math.sin(a) * 4.2, 4 + math.cos(a) * 4.2, 0)
		parte(m, "Pedra", Vector3.new(1.4, 1.2, 1.1), p * CFrame.Angles(0, 0, -a), Color3.fromRGB(104, 108, 100), Enum.Material.Slate)
	end
	local v = parte(m, "Veu", Vector3.new(0.2, 7.4, 7.4), cf * CFrame.new(0, 4, 0) * CFrame.Angles(0, math.rad(90), 0), BRILHO, Enum.Material.Neon)
	v.Shape = Enum.PartType.Cylinder; v.Transparency = 0.5
	local luz = Instance.new("PointLight"); luz.Color = BRILHO; luz.Range = 12; luz.Brightness = 1.4; luz.Parent = v
	vagalumes(v, BRILHO, 10)
	local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Entrar no Refúgio"; pr.ObjectText = "Portal de chamado"
	pr.HoldDuration = 0.4; pr.MaxActivationDistance = 9; pr.RequiresLineOfSight = false; pr.Parent = v
	m.PrimaryPart = v; m.Parent = workspace
	return m, pr
end
function M.usarPedra(plr)
	local uid = plr.UserId; local reg = dados[uid]
	if not reg or not reg.carregado then return recusar(plr, "dados do refugio nao carregaram") end
	if not reg.d.pedra then return recusar(plr, "sem pedra de chamado") end
	if dentro[uid] then return recusar(plr, "ja esta no refugio") end
	if (pedraAte[uid] or 0) > agora() then return recusar(plr, string.format("pedra recarregando (%d s)", math.ceil(pedraAte[uid] - agora()))) end
	local ch = plr.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart"); local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return recusar(plr, "sem personagem") end
	if hum.SeatPart then return recusar(plr, "montado: desca antes") end
	if hum.FloorMaterial == Enum.Material.Air then return recusar(plr, "no ar") end
	if emCombate(plr) then return recusar(plr, "em combate") end
	local fr = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z); fr = fr.Magnitude > 0.01 and fr.Unit or Vector3.zAxis
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = {ch}
	local p = hrp.Position + fr * 7
	local r = workspace:Raycast(p + Vector3.new(0, 6, 0), Vector3.new(0, -20, 0), rp)
	local y = r and r.Position.Y or (hrp.Position.Y - 3)
	local cf = CFrame.lookAt(Vector3.new(p.X, y, p.Z), Vector3.new(hrp.Position.X, y, hrp.Position.Z))
	pedraAte[uid] = agora() + RP.pedraRecargaSeg; plr:SetAttribute("PedraRecargaAte", pedraAte[uid])
	local m, pr = portalPedra(plr, cf)
	log(plr.Name .. " abriu o portal da pedra")
	local volta = CFrame.lookAt(hrp.Position, hrp.Position + fr)
	pr.Triggered:Connect(function(quem)
		if quem ~= plr then log(quem.Name .. " tentou o portal de " .. plr.Name .. ": so o dono entra"); return end
		M.entrar(plr, volta, "pedra de chamado")
		m:Destroy()
	end)
	task.delay(RP.pedraPortalSeg, function() if m.Parent then m:Destroy() end end)
	return true
end
function M.darPedra(plr) local reg = dados[plr.UserId]; if not reg or not reg.carregado then return false end; reg.d.pedra = true; plr:SetAttribute("PedraChamado", true); mudou(plr.UserId, "ganhou pedra (teste)"); return true end

-- ------------------------------------------------------------------ jogadores
function M.temLobo(plr, espera)                                            -- espera os dados carregarem (o lobo do jogador vem deles)
	local t0 = os.clock()
	while plr.Parent == Players and os.clock() - t0 < (espera or 0) do
		local reg = dados[plr.UserId]; if reg and reg.pronto then break end
		task.wait(0.25)
	end
	local reg = dados[plr.UserId]
	return reg ~= nil and reg.carregado and reg.d.lobo == true
end
function M.aoCriarLobo(plr)                                                -- 1o lobo da sessao, vindo dos dados: comeca guardado no Refugio
	local reg = dados[plr.UserId]; if not reg or reg.jaCriado then return end
	reg.jaCriado = true
	local L = C.loboDe(plr.UserId)
	if L and reg.d.lobo and L.estado == "Livre" then
		M.guardar(L, "guardado no refugio (entrou no jogo)")
	end
end
local function carregar(plr)
	local uid = plr.UserId
	local reg = {carregado = false, d = vazio()}
	local pend = pendentes[uid]
	if pend then                                                            -- saiu com gravacao falhando e voltou a este servidor: usa o que ficou
		pendentes[uid] = nil; reg = pend; reg.pronto = nil
		log(plr.Name .. ": voltou com dados pendentes neste servidor (usa os da memoria e grava)")
		task.spawn(salvar, uid, "pendente (voltou)", reg)
	end
	dados[uid] = reg
	for tent = 1, (pend and 0 or 4) do
		local ok, r = chamarDS(function() return store:GetAsync("u_" .. uid) end)
		if ok then
			if type(r) == "table" then for k, v in pairs(r) do reg.d[k] = v end end
			reg.carregado = true; break
		end
		log(string.format("%s: leitura falhou (%d/4): %s", plr.Name, tent, tostring(r)))
		if plr.Parent ~= Players or dados[uid] ~= reg then return end
		task.wait(tent * 1.5)
	end
	if dados[uid] ~= reg then return end
	reg.pronto = true
	plr:SetAttribute("RefugioDados", reg.carregado and "ok" or "erro")
	if not reg.carregado then log(plr.Name .. ": dados NAO carregaram; nada sera salvo nem recebido (protege o que ja existe)"); return end
	if reg.d.pedra then plr:SetAttribute("PedraChamado", true) end
	if reg.d.ovo and reg.d.ovo.carregando then plr:SetAttribute("OvoLoboCarregado", true)
	elseif reg.d.ovo then plr:SetAttribute("OvoRefugioFim", reg.d.ovo.fim) end
	if (reg.d.ninhoVolta or 0) > agora() and C.K.ninhoVoltaDe then C.K.ninhoVoltaDe(uid, reg.d.ninhoVolta) end
	if reg.d.lobo then C.K.chocado[uid] = true end
	log(string.format("%s: dados carregados v%d (ovo=%s lobo=%s pedra=%s)", plr.Name, reg.d.v or 0, tostring(reg.d.ovo ~= nil), tostring(reg.d.lobo), tostring(reg.d.pedra)))
end
local function saiu(plr)
	local uid = plr.UserId
	dentro[uid] = nil
	local reg = dados[uid]
	if dados[uid] == reg then dados[uid] = nil end
	if reg and reg.carregado then
		pendentes[uid] = reg                                                -- ja fica disponivel: quem voltar durante a gravacao usa este registro
		local ok = salvar(uid, "saiu do jogo", reg)
		if dados[uid] == reg then return end                                -- voltou durante a gravacao: o registro e da sessao nova; nao mexe
		if ok then if pendentes[uid] == reg then pendentes[uid] = nil end
		else log(string.format("%d saiu com a gravacao falhando: dados ficam pendentes neste servidor", uid)) end   -- tenta a cada 30 s e ao fechar
	end
	if dados[uid] then return end                                           -- ja voltou (sessao nova): nao limpa nada dela
	C.K.chocado[uid] = nil                                                -- volta dos dados na proxima entrada
	apagarArea(uid); pedraAte[uid] = nil
end

-- ------------------------------------------------------------------ 14/12 rpg_roblox: portal no oco da arvore do mapa
local function acharCaminho(lista)
	local x = workspace
	for _, n in ipairs(lista or {}) do x = x and x:FindFirstChild(n); if not x then return nil end end
	return x
end
local function portalNaArvoreDoMapa()
	local arv = acharCaminho(RP.arvoreMapa); local oco = arv and arv:FindFirstChild(RP.ocoParte or "", true)
	if not oco or not oco:IsA("BasePart") then return nil end
	local tronco = arv:FindFirstChild(RP.troncoParte or "", true)
	local centro = (tronco and tronco:IsA("BasePart")) and tronco.Position or arv:GetPivot().Position
	local dir = (oco.Position - centro) * Vector3.new(1, 0, 1); dir = dir.Magnitude > 0.1 and dir.Unit or Vector3.xAxis
	local V = RP.veu or {}
	if V.olharGraus then local a = math.rad(V.olharGraus); dir = Vector3.new(math.cos(a), 0, math.sin(a)) end
	local m = Instance.new("Model"); m.Name = "PortalRefugio_Arvore"
	local pv = V.centro or (oco.Position + dir * (V.avanco or 14) + Vector3.new(0, V.subir or 0, 0))
	local veu = parte(m, "Veu", Vector3.new(V.largura or 24, V.altura or 46, 1), CFrame.lookAt(pv, pv + dir), BRILHO, Enum.Material.Neon)
	veu.Transparency = V.transparencia or 0.45; veu.CastShadow = false
	local me = Instance.new("SpecialMesh"); me.MeshType = Enum.MeshType.Sphere; me.Parent = veu
	local luz = Instance.new("PointLight"); luz.Color = BRILHO; luz.Range = 30; luz.Brightness = 1.3; luz.Parent = veu
	local vg = vagalumes(veu, BRILHO, 10); vg.SpreadAngle = Vector2.new(70, 70)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = {m}; rp.RespectCanCollide = true
	local pe
	for d = (RP.peDist or {22})[1], (RP.peDist or {22, 70})[2], 2 do        -- primeiro chao de terreno fora do colisor do tronco
		local o = pv + dir * d
		local r = workspace:Raycast(Vector3.new(o.X, pv.Y + 120, o.Z), Vector3.new(0, -320, 0), rp)
		if r and r.Instance == workspace.Terrain then
			local o2 = pv + dir * (d + (RP.peMargem or 0))
			local r2 = workspace:Raycast(Vector3.new(o2.X, pv.Y + 120, o2.Z), Vector3.new(0, -320, 0), rp)
			pe = (r2 and r2.Instance == workspace.Terrain) and r2.Position or r.Position; break
		end
	end
	pe = pe or (oco.Position + dir * 30)
	local base = parte(m, "Pe", Vector3.new(8, 1, 8), CFrame.lookAt(pe + Vector3.new(0, 1, 0), pe + Vector3.new(0, 1, 0) + dir), Color3.new(), Enum.Material.SmoothPlastic)
	base.Transparency = 1
	-- o oco fica alto e escondido pelas raizes: no pe, uma luz verde-agua e vagalumes subindo para o oco marcam a entrada
	local lp = Instance.new("PointLight"); lp.Color = BRILHO; lp.Range = 24; lp.Brightness = 2.2; lp.Parent = base
	local sobe = vagalumes(base, BRILHO, 14); sobe.Name = "VagalumesSubindo"
	sobe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.15, 0.28), NumberSequenceKeypoint.new(0.85, 0.22), NumberSequenceKeypoint.new(1, 0)})
	sobe.Lifetime = NumberRange.new(5, 9); sobe.Speed = NumberRange.new(2, 4); sobe.SpreadAngle = Vector2.new(25, 25)
	sobe.Acceleration = Vector3.new(0, 0.6, 0); sobe.EmissionDirection = Enum.NormalId.Top
	local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Entrar no Refúgio"; pr.ObjectText = "Árvore Ancestral"; pr.HoldDuration = 0.6
	pr.MaxActivationDistance = 12; pr.RequiresLineOfSight = false; pr.Parent = base
	m.PrimaryPart = base; m.Parent = workspace
	local volta = CFrame.lookAt(pe + dir * 4 + Vector3.new(0, 3, 0), pe + dir * 20 + Vector3.new(0, 3, 0))   -- de costas para a arvore
	return m, pr, volta
end

-- ------------------------------------------------------------------ 14/12 rpg_roblox: clareira com pecas do proprio mapa
local fontes                                                               -- modelos de referencia (clonados; o mapa nao muda)
local function acharFontes()
	if fontes ~= nil then return fontes end
	local fl = workspace:FindFirstChild("Floresta_Blender")
	local bib = SS:FindFirstChild("Biblioteca")
	if not fl or not bib then fontes = false; return false end
	local f = {arvores = {}, mata = {}, chao = {}, flores = {}}
	f.arvoreMae = acharCaminho(RP.arvoreMapa)                             -- 15/12: a mesma Arvore Ancestral do mundo vira a saida
	local quer = {                                                           -- copias do mapa (ja na escala do mapa e com as tags do vento)
		arvores = {"Carvalho_A", "Carvalho_B", "Carvalho_C", "Freixo_A", "Freixo_B", "Freixo_C"},
		mata = {"Arbusto_Largo_A", "Arbusto_Largo_B", "Samambaia_R_A", "Samambaia_R_B", "Capim_Alto_A", "Capim_Alto_B", "Samambaia_B"},
		chao = {"Planta_Larga_A", "Planta_Larga_B", "Samambaia_R_C"},
	}
	local achado = {}
	for _, pasta in ipairs({"Arvores", "Sotobosque", "Margens_Exp"}) do
		local x = fl:FindFirstChild(pasta)
		for _, d in ipairs(x and x:GetChildren() or {}) do
			if d:IsA("Model") then local b = d.Name:gsub("_%d+$", ""); if not achado[b] then achado[b] = d end end
		end
	end
	for grupo, nomes in pairs(quer) do for _, n in ipairs(nomes) do if achado[n] then table.insert(f[grupo], achado[n]) end end end
	local veg = SS:FindFirstChild("Vegetacao")                              -- flores e cogumelos (modelos do mapa, maiores: vao reduzidos)
	for _, n in ipairs({"Flor_Branca_A", "Flor_Amarela_A", "Flor_Roxa_A", "Flor_Vermelha_A", "Cogumelos_C", "Cogumelos_D"}) do
		local x = veg and veg:FindFirstChild(n); if x then table.insert(f.flores, x) end
	end
	for _, n in ipairs({"Pedra_Grande_A", "Pedra_Grande_B", "Pedra_Media_A", "Tronco_Caido_A", "Toco_A", "Raiz_Arco_A", "Ninho_Elevado_B"}) do f[n] = bib:FindFirstChild(n) end
	if #f.arvores == 0 or #f.mata == 0 or not f.Raiz_Arco_A or not f.Ninho_Elevado_B then fontes = false; return false end
	fontes = f
	return f
end
local function colocar(pai, fonte, pos, giro, escala, afundar)             -- clona, gira, escala e assenta a base no chao
	local c = fonte:Clone()
	for _, d in ipairs(c:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
	if escala and escala ~= 1 then pcall(c.ScaleTo, c, c:GetScale() * escala) end
	c:PivotTo(CFrame.new(pos) * CFrame.Angles(0, giro or 0, 0))
	local cf, tam = c:GetBoundingBox()
	c:PivotTo(c:GetPivot() + Vector3.new(0, pos.Y - (cf.Position.Y - tam.Y / 2) - (afundar or 0), 0))
	c.Parent = pai
	return c
end
-- 14/12 lote "Refugio da Floresta r160" (decisoes do usuario): maior (raio 160), campo aberto no meio, arvores em grupos nas
-- bordas e na margem, rio de agua de verdade (rasos para beber e cruzar, um trecho fundo), passagens fechadas na borda para as
-- regioes futuras. Pecas clonadas do proprio mapa (tags do vento vem junto). Tudo em coordenadas da base (-Z = lado da saida).
function M.construirComMapa(uid, slot, base)
	local f = acharFontes(); if not f then return nil end
	local pasta = workspace:FindFirstChild("Refugios") or Instance.new("Folder"); pasta.Name = "Refugios"; pasta.Parent = workspace
	local m = Instance.new("Model"); m.Name = "Refugio_" .. uid
	local R = RP.raio; local RI = RP.rio
	local T = workspace.Terrain
	local rnd = Random.new(uid % 100000 + 11)
	local function L(x, z, y) return (base * CFrame.new(x, y or 0, z)).Position end
	local function zRio(x) return RI.desvio + RI.amplitude * math.sin(x / RI.onda + RI.fase) end
	local function noRio(x, z, folga) return math.abs(z - zRio(x)) < (RI.fundoMeia + (folga or 0)) end
	-- chao: grama igual a da floresta, terra embaixo; barranco baixo atras da parede (sem calombos no campo)
	-- celular: o capim do terreno pesa por area; sob a mata da borda fica chao de mata (sem capim), o campo segue com grama
	T:FillCylinder(base * CFrame.new(0, -5, 0), 10, R + 30, Enum.Material.Ground)
	T:FillCylinder(base * CFrame.new(0, -14, 0), 8, R + 26, Enum.Material.Ground)
	T:FillCylinder(base * CFrame.new(0, -5, 0), 10, R - 14, Enum.Material.Grass)
	for i = 1, 30 do                                                        -- barranco suave na borda (sob a mata)
		local a = i / 30 * math.pi * 2
		T:FillBall(L(math.sin(a) * (R + 20), -math.cos(a) * (R + 20), -13), rnd:NextNumber(16, 18), Enum.Material.Ground)
	end
	for i = 1, 40 do                                                        -- morro de fora atras das passagens: fecha o vazio (so ali, pelo celular)
		local a = i / 40 * math.pi * 2
		local perto = false
		for j = 1, RP.passagens or 0 do local d = math.abs(a - (math.pi / 2 + (j - 1) * math.pi / 2)); if d < 0.5 then perto = true end end
		if perto then T:FillBall(L(math.sin(a) * (R + 34), -math.cos(a) * (R + 34), -3), rnd:NextNumber(14, 16), Enum.Material.Grass) end
	end
	-- rio: cava uma calha (bola de ar) a cada 3 studs e enche de agua ate 1,5 abaixo do chao (agua so em blocos de 4)
	local yAgua = base.Position.Y - 1.5
	local margens = {}
	for x = -(R + 16), R + 16, 3 do
		local fundo = x >= RI.fundoX[1] and x <= RI.fundoX[2]
		local h, d = fundo and RI.fundoMeia or RI.rasoMeia, fundo and RI.fundoFundo or RI.rasoFundo
		local r = (h * h + d * d) / (2 * d)
		local c = L(x, zRio(x), -d + r)
		T:FillBall(c, r, Enum.Material.Air)
		local w = h + RI.beira                                                  -- beira de terra (o capim alto da grama escondia o rio)
		T:ReplaceMaterial(Region3.new(Vector3.new(c.X - 2, yAgua - 8, c.Z - w), Vector3.new(c.X + 2, yAgua + 6, c.Z + w)):ExpandToGrid(4), 4, Enum.Material.Grass, Enum.Material.Mud)
		if not fundo and math.abs(x) < R - 25 and (x // 3) % 8 == 0 then              -- margens para beber (dos dois lados, nos rasos)
			for _, lado in ipairs({-1, 1}) do table.insert(margens, L(x, zRio(x) + lado * (h + 5))) end
		end
		if (x // 3) % 12 == 0 then task.wait() end
	end
	do                                                                      -- agua: todo voxel de ar da calha (abaixo de yAgua) vira agua cheia
		local b = base.Position
		local reg = Region3.new(Vector3.new(b.X - R - 34, yAgua - 12, b.Z + RI.desvio - RI.amplitude - RI.fundoMeia - 16),
			Vector3.new(b.X + R + 34, yAgua, b.Z + RI.desvio + RI.amplitude + RI.fundoMeia + 16)):ExpandToGrid(4)
		local mats, occ = T:ReadVoxels(reg, 4)
		local sx, sy, sz = mats.Size.X, mats.Size.Y, mats.Size.Z
		local x0, z0 = reg.CFrame.Position.X - reg.Size.X / 2, reg.CFrame.Position.Z - reg.Size.Z / 2
		for ix = 1, sx do for iz = 1, sz do
			if Vector2.new(x0 + (ix - 0.5) * 4 - b.X, z0 + (iz - 0.5) * 4 - b.Z).Magnitude <= R + 22 then   -- so dentro do chao da clareira
				for iy = 1, sy do
					if mats[ix][iy][iz] == Enum.Material.Air or occ[ix][iy][iz] < 0.5 then mats[ix][iy][iz] = Enum.Material.Water; occ[ix][iy][iz] = 1 end
				end
			end
		end end
		T:WriteVoxels(reg, 4, mats, occ)
	end
	local function chao(p)                                                  -- altura do terreno no ponto (sem agua)
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {T}; rp.IgnoreWater = true
		local h = workspace:Raycast(p + Vector3.new(0, 40, 0), Vector3.new(0, -80, 0), rp)
		return h and Vector3.new(p.X, h.Position.Y, p.Z) or p
	end
	-- 15/12 (conferencia dos 10 agentes): assentar pela altura do centro deixava a peca flutuando no lado baixo do barranco
	-- e da beira do rio; agora desce ate o chao mais baixo sob o contorno (limite de 25% da altura)
	local function por(fonte, x, z, escala, afundar, giro, contorno)
		local g0 = chao(L(x, z))
		local c = colocar(m, fonte, g0, giro or rnd:NextNumber(0, 6.28), escala, afundar)
		local cf, tam = c:GetBoundingBox(); local r = math.min(tam.X, tam.Z) * (contorno or 0.3)
		local menor = g0.Y
		for k = 1, 8 do
			local a = k * math.pi / 4
			menor = math.min(menor, chao(Vector3.new(cf.Position.X + math.cos(a) * r, g0.Y, cf.Position.Z + math.sin(a) * r)).Y)
		end
		local desce = math.min(g0.Y - menor, tam.Y * 0.25)
		if desce > 0.05 then c:PivotTo(c:GetPivot() - Vector3.new(0, desce, 0)) end
		return c
	end
	local arvoresPostas, pedrasPostas = {}, {}
	local function arvore(x, z, esc)                                       -- sem tronco dentro de tronco (distancia minima)
		for _, q in ipairs(arvoresPostas) do if (Vector2.new(x, z) - q).Magnitude < (RP.arvoreDistMin or 17) then return nil end end
		table.insert(arvoresPostas, Vector2.new(x, z))
		return por(f.arvores[rnd:NextInteger(1, #f.arvores)], x, z, esc, 1.5, nil, 0.12)
	end
	local function pedra(fonte, x, z, esc, afundar)
		if RP.semPedras and fonte.Name:find("^Pedra") then return nil end   -- 15/12 (pedido do usuario): o Refugio fica sem pedras
		local c = por(fonte, x, z, esc, afundar, nil, 0.4)
		local cf, tam = c:GetBoundingBox()
		c:PivotTo(c:GetPivot() - Vector3.new(0, tam.Y * (RP.pedraAfundar or 0.15), 0))   -- o fundo e arredondado: sem isso a pedra parece solta
		table.insert(pedrasPostas, {Vector2.new(cf.Position.X, cf.Position.Z), math.max(tam.X, tam.Z) * 0.45 + 1})
		return c
	end
	-- lugares fixos: saida (borda -Z), ninho perto do rio, passagens fechadas (regioes futuras)
	local saidaZ = -(R - 30)
	local ninhoX, ninhoZ = -28, zRio(-28) - 26
	local passagens = {}
	for i = 1, RP.passagens or 0 do                                         -- E, S e O (a saida fica ao N)
		local a = math.pi / 2 + (i - 1) * math.pi / 2
		table.insert(passagens, {x = math.sin(a) * (R - 6), z = -math.cos(a) * (R - 6), a = a})
	end
	-- 15/12 (pedido do usuario): a saida e a mesma Arvore Ancestral do mundo, menor, com o oco virado para o centro
	local mae, maeVeu, maePe, maeX, maeZ, maeRaio
	if f.arvoreMae then
		local A = RP.arvoreRefugio or {}
		mae = f.arvoreMae:Clone(); mae.Name = "ArvoreAncestral_Saida"
		for _, d in ipairs(mae:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
		pcall(mae.ScaleTo, mae, mae:GetScale() * (A.escala or 0.3))
		if RP.semPedras then for _, d in ipairs(mae:GetDescendants()) do if d.Name:find("^Pedras") then d:Destroy() end end end   -- sem as pedras do pe da arvore
		local tr = mae:FindFirstChild(RP.troncoParte or "", true); local oco = mae:FindFirstChild(RP.ocoParte or "", true)
		if tr and oco then
			local v = (oco.Position - tr.Position) * Vector3.new(1, 0, 1)
			local pe = chao(L(0, saidaZ)); local centro = L(0, 0)
			local d = ((centro - pe) * Vector3.new(1, 0, 1)).Unit
			local afast = v.Magnitude + math.max(oco.Size.X, oco.Size.Z) / 2 + (A.peFolga or 3)
			local alvo = pe - d * afast
			maeX, maeZ = 0, saidaZ - afast; maeRaio = A.raioLivre or 72
			-- so tira o barranco colado ao tronco (o resto do barranco fica e esconde o vazio atras da arvore)
			local cAlvo = CFrame.new(alvo.X, base.Position.Y, alvo.Z) * (base - base.Position)
			T:FillCylinder(cAlvo * CFrame.new(0, 16, 0), 28, A.raioTronco or 34, Enum.Material.Air)
			T:FillCylinder(cAlvo * CFrame.new(0, -5, 0), 10, maeRaio + 8, Enum.Material.Ground)   -- chao sob as raizes de tras (sem ele, pontas sobre o vazio)
			local g1, g2 = L(-(maeRaio + 8), -(R - 14)), L(maeRaio + 8, maeZ + maeRaio + 8)   -- o campo volta a ter grama ate R-14
			T:ReplaceMaterial(Region3.new(Vector3.new(math.min(g1.X, g2.X), base.Position.Y - 8, math.min(g1.Z, g2.Z)), Vector3.new(math.max(g1.X, g2.X), base.Position.Y + 4, math.max(g1.Z, g2.Z))):ExpandToGrid(4), 4, Enum.Material.Ground, Enum.Material.Grass)
			local trP = tr.Position * Vector3.new(1, 0, 1)
			local agora = CFrame.lookAt(trP, trP + v.Unit)
			local quer = CFrame.lookAt(Vector3.new(alvo.X, 0, alvo.Z), Vector3.new(alvo.X, 0, alvo.Z) + d)
			local pv = mae:GetPivot()
			local novo = quer * agora:Inverse() * pv
			mae:PivotTo(novo + Vector3.new(0, base.Position.Y - novo.Position.Y - (A.afundar or 0.4), 0))
			mae.Parent = m
			-- veu no oco (como no mundo) e o botao no pe, de frente para o centro
			local op = oco.Position + d * (math.max(oco.Size.X, oco.Size.Z) * 0.35)
			maeVeu = parte(m, "VeuSaida", Vector3.new(oco.Size.X * 0.75, oco.Size.Y * 0.7, 0.6), CFrame.lookAt(op, op + d), BRILHO, Enum.Material.Neon)
			maeVeu.Transparency = 0.5; maeVeu.CastShadow = false
			local mv = Instance.new("SpecialMesh"); mv.MeshType = Enum.MeshType.Sphere; mv.Parent = maeVeu
			local lz = Instance.new("PointLight"); lz.Color = BRILHO; lz.Range = 22; lz.Brightness = 1.2; lz.Parent = maeVeu
			vagalumes(maeVeu, BRILHO, 6)
			maePe = parte(m, "PeSaida", Vector3.new(8, 1, 8), CFrame.lookAt(pe + Vector3.new(0, 1, 0), pe + Vector3.new(0, 1, 0) + d), Color3.new(), Enum.Material.SmoothPlastic)
			maePe.Transparency = 1; maePe.CanCollide = false
			local lp = Instance.new("PointLight"); lp.Color = BRILHO; lp.Range = 20; lp.Brightness = 2; lp.Parent = maePe
			local sobe = vagalumes(maePe, BRILHO, 10); sobe.Name = "VagalumesSubindo"
			sobe.Lifetime = NumberRange.new(4, 7); sobe.Speed = NumberRange.new(2, 4); sobe.SpreadAngle = Vector2.new(25, 25)
			sobe.Acceleration = Vector3.new(0, 0.6, 0); sobe.EmissionDirection = Enum.NormalId.Top
		else
			mae:Destroy(); mae = nil
		end
	end
	local function livre(x, z, raio)                                        -- longe do rio, da saida, do ninho e das passagens
		if noRio(x, z, 6) then return false end
		if mae then
			if (Vector2.new(x, z) - Vector2.new(maeX, maeZ)).Magnitude < raio + maeRaio + 6 then return false end
		elseif math.abs(x) < raio + 22 and math.abs(z - saidaZ) < raio + 30 then return false end
		if (Vector2.new(x, z) - Vector2.new(ninhoX, ninhoZ)).Magnitude < raio + 18 then return false end
		for _, p in ipairs(passagens) do if (Vector2.new(x, z) - Vector2.new(p.x, p.z)).Magnitude < raio + 30 then return false end end
		return true
	end
	-- arvores em grupos (3 a 4) na borda, sub-bosque junto; um anel de fundo atras da parede
	local grupos = 0
	for i = 1, 40 do
		if grupos >= 8 then break end
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(R - 26, R - 10)
		local cx, cz = math.sin(a) * r, -math.cos(a) * r
		if livre(cx, cz, 12) then
			grupos += 1
			for _ = 1, 3 do
				local x, z = cx + rnd:NextNumber(-11, 11), cz + rnd:NextNumber(-11, 11)
				if not noRio(x, z, 4) then arvore(x, z, rnd:NextNumber(0.85, 1.15)) end
			end
			for _ = 1, 4 do
				local x, z = cx + rnd:NextNumber(-16, 16), cz + rnd:NextNumber(-16, 16)
				if not noRio(x, z, 2) then por(f.mata[rnd:NextInteger(1, #f.mata)], x, z, rnd:NextNumber(0.8, 1.2), 0.3) end
			end
		end
		if i % 8 == 0 then task.wait() end
	end
	for i = 1, 10 do                                                        -- fundo: mata atras da parede (nao entra no campo)
		local a = (i + rnd:NextNumber(-0.3, 0.3)) / 10 * math.pi * 2; local r = R + rnd:NextNumber(8, 22)
		local x, z = math.sin(a) * r, -math.cos(a) * r
		local perto = false; for _, p in ipairs(passagens) do if (Vector2.new(x, z) - Vector2.new(p.x, p.z)).Magnitude < 40 then perto = true end end
		if mae and (Vector2.new(x, z) - Vector2.new(maeX, maeZ)).Magnitude < maeRaio + 34 then perto = true end   -- a copa da Arvore Ancestral ocupa este lado
		if not perto and not noRio(x, z, 4) then arvore(x, z, rnd:NextNumber(0.95, 1.2)) end
	end
	-- margem do rio: dois bosquetes e capim/samambaia na beira
	for _, bx in ipairs({-95, 105}) do
		for k = 1, 2 do local x = bx + k * 9; arvore(x, zRio(x) + (k == 1 and -1 or 1) * (RI.fundoMeia + 9), rnd:NextNumber(0.85, 1)) end
	end
	for _ = 1, 22 do
		local x = rnd:NextNumber(-R + 20, R - 20); local lado = rnd:NextNumber() < 0.5 and -1 or 1
		local z = zRio(x) + lado * rnd:NextNumber(RI.fundoMeia + 2, RI.fundoMeia + 7)
		if (Vector2.new(x, z) - Vector2.new(ninhoX, ninhoZ)).Magnitude > 16 then por(f.mata[rnd:NextInteger(1, #f.mata)], x, z, rnd:NextNumber(0.6, 0.95), 0.4) end
	end
	task.wait()
	-- campo: folhagem baixa e flores espalhadas (sem bloquear o caminho)
	for _ = 1, 18 do
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(20, R - 30); local x, z = math.sin(a) * r, -math.cos(a) * r
		if #f.chao > 0 and livre(x, z, 0) then por(f.chao[rnd:NextInteger(1, #f.chao)], x, z, rnd:NextNumber(0.7, 1), 0.2) end
	end
	for _ = 1, 44 do
		local a = rnd:NextNumber(0, math.pi * 2); local r = rnd:NextNumber(8, R - 20); local x, z = math.sin(a) * r, -math.cos(a) * r
		if #f.flores > 0 and not noRio(x, z, 3) and (Vector2.new(x, z) - Vector2.new(ninhoX, ninhoZ)).Magnitude > 14 then por(f.flores[rnd:NextInteger(1, #f.flores)], x, z, rnd:NextNumber(0.3, 0.45), 0.1) end
	end
	-- pedras naturais (beira do rio e borda), tronco caido e toco
	-- (15/12) as da beira ficam fora da calha e da lama: meia largura + beira + metade da pedra
	local pedras = {{f.Pedra_Media_A, 0.7, -60, zRio(-60) + RI.rasoMeia + RI.beira + 7}, {f.Pedra_Grande_A, 0.5, 40, zRio(40) - RI.fundoMeia - RI.beira - 9},
		{f.Pedra_Media_A, 0.55, 75, zRio(75) + RI.fundoMeia + RI.beira + 5}, {f.Pedra_Grande_B, 0.45, -125, -40}, {f.Pedra_Grande_A, 0.5, 120, -70},
		{f.Tronco_Caido_A, 0.6, 60, -90}, {f.Toco_A, 0.5, -70, -95}, {f.Pedra_Media_A, 0.6, -34, 114}}
	for _, p in ipairs(pedras) do if p[1] then pedra(p[1], p[3], p[4], p[2], 1) end end
	-- passagens fechadas: pedras e mata (as paredes invisiveis tambem fecham); o lugar fica marcado para a regiao futura
	for i, p in ipairs(passagens) do
		local mk = parte(m, "Passagem_Regiao" .. i, Vector3.new(30, 1, 6), base * CFrame.Angles(0, -p.a, 0) * CFrame.new(0, 0.5, -(R - 6)), Color3.new(), Enum.Material.SmoothPlastic)
		mk.Transparency = 1; mk:SetAttribute("RegiaoFutura", i)
		local tx, tz = math.cos(p.a), math.sin(p.a)                             -- tangente da borda
		if noRio(p.x, p.z, 8) then
			-- o rio atravessa a passagem: pedras nas duas margens (sem nada sobre a agua), mato so em chao seco
			local sR = (zRio(p.x) - p.z) / (math.abs(tz) > 0.5 and tz or 1)          -- posicao do rio ao longo da tangente
			local folga = RI.rasoMeia + RI.beira
			for _, q in ipairs({{-1, f.Pedra_Grande_A, 0.6, 11}, {1, f.Pedra_Grande_A, 0.55, 10}, {-1, f.Pedra_Media_A, 0.8, 27}, {1, f.Pedra_Media_A, 0.8, 25}}) do
				local sq = sR + q[1] * (folga + q[4])
				if q[2] then pedra(q[2], p.x + tx * sq, p.z + tz * sq, q[3], 1.2) end
			end
			for _, lado in ipairs({-1, 1}) do
				local sq = sR + lado * (folga + 4)
				local x, z = p.x + tx * sq - math.sin(p.a) * 5, p.z + tz * sq + math.cos(p.a) * 5
				if not noRio(x, z, 2) then por(f.mata[rnd:NextInteger(1, #f.mata)], x, z, 1.0, 0.3) end
			end
		else
			for k = -1, 1 do
				if f.Pedra_Grande_A then pedra(k == 0 and f.Pedra_Grande_A or f.Pedra_Media_A, p.x + tx * k * 9, p.z + tz * k * 9, k == 0 and 0.75 or 0.8, 1.2) end
				por(f.mata[rnd:NextInteger(1, #f.mata)], p.x + tx * k * 13 - math.sin(p.a) * 4, p.z + tz * k * 13 + math.cos(p.a) * 4, 1.1, 0.3)
			end
		end
		for k = -2, 2 do                                                    -- mata atras da passagem (a borda nao mostra o vazio)
			local ak = p.a + k * 0.06; local r = R + rnd:NextNumber(16, 26)
			local x, z = math.sin(ak) * r, -math.cos(ak) * r
			if not noRio(x, z, 1) then arvore(x, z, rnd:NextNumber(1, 1.2)) end
		end
	end
	for _, c in ipairs(m:GetChildren()) do                                  -- nenhuma planta pequena dentro de pedra
		if c:IsA("Model") and (c.Name:find("^Arbusto") or c.Name:find("^Samambaia") or c.Name:find("^Capim") or c.Name:find("^Planta") or c.Name:find("^Flor") or c.Name:find("^Cogumelo")) then
			local pv = c:GetPivot().Position; local q2 = Vector2.new(pv.X, pv.Z)
			for _, pd in ipairs(pedrasPostas) do if (q2 - pd[1]).Magnitude < pd[2] then c:Destroy(); break end end
		end
	end
	local nParede = 48
	for i = 1, nParede do                                                   -- parede invisivel na borda
		local a = i / nParede * math.pi * 2
		local w = parte(m, "Limite", Vector3.new(2 * math.pi * R / nParede + 2, 60, 2), base * CFrame.Angles(0, a, 0) * CFrame.new(0, 26, -(R - 1)), Color3.new(), Enum.Material.SmoothPlastic, true)
		w.Transparency = 1
	end
	local centro = parte(m, "Centro", Vector3.new(1, 1, 1), base * CFrame.new(0, 5, 0), Color3.new(), Enum.Material.SmoothPlastic); centro.Transparency = 1
	vagalumes(centro, Color3.fromRGB(255, 226, 150), 5).SpreadAngle = Vector2.new(180, 180)
	-- saida: a Arvore Ancestral (15/12); sem ela, o arco de raizes com veu de luz, virado para o centro
	local saidaCF = CFrame.new(chao(L(0, saidaZ))) * (base - base.Position) * CFrame.Angles(0, math.pi, 0)
	local alvoPr
	if mae then
		alvoPr = maePe
	else
		local arco = colocar(m, f.Raiz_Arco_A, saidaCF.Position, math.atan2(-saidaCF.LookVector.X, -saidaCF.LookVector.Z) + math.pi / 2, 0.7, 1)
		local _, tamA = arco:GetBoundingBox()
		local veu = parte(m, "VeuSaida", Vector3.new(tamA.X * 0.45, tamA.Y * 0.85, 0.6), saidaCF * CFrame.new(0, tamA.Y * 0.42, 0), BRILHO, Enum.Material.Neon)
		veu.Transparency = 0.5; veu.CastShadow = false
		local mv = Instance.new("SpecialMesh"); mv.MeshType = Enum.MeshType.Sphere; mv.Parent = veu
		local lz = Instance.new("PointLight"); lz.Color = BRILHO; lz.Range = 18; lz.Brightness = 1.1; lz.Parent = veu
		vagalumes(veu, BRILHO, 6)
		alvoPr = veu
	end
	local prSaida = Instance.new("ProximityPrompt"); prSaida.ActionText = "Voltar à floresta"; prSaida.ObjectText = "Árvore Ancestral"; prSaida.HoldDuration = 0.6
	prSaida.MaxActivationDistance = 12; prSaida.RequiresLineOfSight = false; prSaida.Parent = alvoPr
	prSaida.Triggered:Connect(function(plr) if plr.UserId == uid then M.sair(plr, "arvore de saida") end end)
	-- ninho (vazio no comeco) perto do rio: o ovo e colocado aqui
	local ninhoCF = CFrame.new(chao(L(ninhoX, ninhoZ))) * (base - base.Position)
	do                                                                      -- terra batida sem mudar a altura: a grama alta nao esconde o ninho
		local np = ninhoCF.Position
		T:ReplaceMaterial(Region3.new(np - Vector3.new(10, 6, 10), np + Vector3.new(10, 2, 10)):ExpandToGrid(4), 4, Enum.Material.Grass, Enum.Material.Ground)
	end
	local ninho = colocar(m, f.Ninho_Elevado_B, ninhoCF.Position, 0, 0.85, 0.2)
	for _, d in ipairs(ninho:GetDescendants()) do if d.Name:find("Ovos") then d:Destroy() end end   -- a peca da Biblioteca traz ovos: o ninho comeca vazio
	local pn = ninho:FindFirstChildWhichIsA("BasePart", true)
	local _, tamN = ninho:GetBoundingBox()
	local spawn = saidaCF * CFrame.new(0, 3, mae and -(RP.arvoreRefugio and RP.arvoreRefugio.spawnDist or 34) or -22)
	m.PrimaryPart = centro; m.Parent = pasta
	local a = {modelo = m, slot = slot, base = base, spawn = spawn, terreno = true, centro = base.Position, raioCampo = R - 34, margens = margens,
		ovoCF = ninhoCF * CFrame.new(0, tamN.Y + 1.2, 0), loboCF = CFrame.new(chao(L(22, saidaZ + 55))) * (base - base.Position)}
	M.promptNinho(a, pn, uid)
	areas[uid] = a
	log(string.format("area do %d criada (r%d, rio, %d grupos de arvores, %d margens; vaga %d, %d pecas)", uid, R, grupos, #margens, slot, #m:GetDescendants()))
	return a
end

function M.iniciar(ctx)
	C = ctx; K = ctx.K; RP = ctx.CFG.RefugioPortal
	RE = Rep:FindFirstChild("LoboRefugio") or Instance.new("RemoteEvent"); RE.Name = "LoboRefugio"; RE.Parent = Rep
	RE.OnServerEvent:Connect(function(plr, acao)
		if acao == "pedra" then M.usarPedra(plr) end
	end)
	-- arvore-portal da Floresta: na parte "PortalRefugio" (marcador) ou, sem ela, perto do SpawnLocation
	task.spawn(function()
		local mp, prM, voltaM = portalNaArvoreDoMapa()
		if mp then
			prM.Triggered:Connect(function(plr)
				local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if not hrp or (hrp.Position - prM.Parent.Position).Magnitude > 18 then return recusar(plr, "longe da arvore") end
				M.entrar(plr, voltaM, "arvore ancestral")
			end)
			K.arvorePortal = mp
			log(string.format("portal no oco da arvore do mapa (pe em %.0f, %.0f, %.0f)", prM.Parent.Position.X, prM.Parent.Position.Y, prM.Parent.Position.Z))
			return
		end
		local cf
		for _, d in ipairs(workspace:GetDescendants()) do
			if d.Name == RP.marcador and d:IsA("BasePart") then d.Transparency = 1; d.CanCollide = false; d.CanQuery = false; cf = d.CFrame * CFrame.new(0, -d.Size.Y / 2, 0); break end
		end
		if not cf then
			local sp = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
			if sp then
				local p = sp.Position + RP.semMarcador
				local r = workspace:Raycast(p + Vector3.new(0, 40, 0), Vector3.new(0, -120, 0))
				local y = r and r.Position.Y or sp.Position.Y
				cf = CFrame.lookAt(Vector3.new(p.X, y, p.Z), Vector3.new(sp.Position.X, y, sp.Position.Z))
			end
		end
		if not cf then log("sem marcador PortalRefugio nem SpawnLocation: sem arvore-portal"); return end
		local _, pr = arvorePortal(workspace, cf, "ArvorePortal_Refugio", "Entrar no Refúgio")
		local volta = cf * CFrame.new(0, 3, -12)                                  -- sai na frente do oco, de costas para a arvore (a frente e -Z)
		pr.Triggered:Connect(function(plr)
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (hrp.Position - pr.Parent.Position).Magnitude > 16 then return recusar(plr, "longe da arvore") end
			M.entrar(plr, volta, "arvore-portal")
		end)
		K.arvorePortal = pr.Parent.Parent
		log(string.format("arvore-portal em %.0f, %.0f, %.0f", cf.X, cf.Y, cf.Z))
	end)
	Players.PlayerAdded:Connect(function(plr)
		task.spawn(carregar, plr)
		plr.CharacterAdded:Connect(function()                               -- morreu/renasceu: nao esta mais no Refugio
			if dentro[plr.UserId] then M.sair(plr, "morreu") end
		end)
	end)
	for _, plr in ipairs(Players:GetPlayers()) do
		task.spawn(carregar, plr)
		plr.CharacterAdded:Connect(function() if dentro[plr.UserId] then M.sair(plr, "morreu") end end)
	end
	Players.PlayerRemoving:Connect(saiu)
	game:BindToClose(function()                                            -- servidor fechando: salva todos (em paralelo)
		local n = 0
		for uid, reg in pairs(dados) do if reg.carregado then n += 1; task.spawn(function() salvar(uid, "servidor fechando", reg); n -= 1 end) end end
		for uid, reg in pairs(pendentes) do n += 1; task.spawn(function() if salvar(uid, "servidor fechando (pendente)", reg) then pendentes[uid] = nil end; n -= 1 end) end
		local t0 = os.clock(); while n > 0 and os.clock() - t0 < 20 do task.wait(0.2) end
	end)
	task.spawn(function()                                                  -- relogio: chocar, contagem, intrusos, salvar pendentes
		local ciclo = 0
		while true do
			task.wait(1); ciclo += 1
			if ciclo % 30 == 0 then
				for uid, reg in pairs(pendentes) do
					if not reg.gravando then task.spawn(function() if salvar(uid, "pendente (saiu)", reg) and pendentes[uid] == reg then pendentes[uid] = nil end end) end
				end
			end
			for uid, reg in pairs(dados) do
				if reg.carregado and reg.d.ovo and reg.d.ovo.fim and not reg.nascendo and agora() >= reg.d.ovo.fim then
					local plr = Players:GetPlayerByUserId(uid)
					if plr then task.spawn(nascer, plr, reg) end
				end
				if areas[uid] then M.atualizarOvo(uid) end
				if ciclo % 30 == 0 and reg.sujo then task.spawn(salvar, uid, "pendente") end
				if ciclo % 60 == 0 and reg.pronto and not reg.carregado then        -- leitura falhou: tenta de novo a cada minuto
					local plr = Players:GetPlayerByUserId(uid); if plr then log(plr.Name .. ": tenta ler os dados de novo"); task.spawn(carregar, plr) end
				end
				local L = C.loboDe(uid)
				if L and L.exibidoRefugio and L.estado ~= "Refugio" then L.exibidoRefugio = nil end   -- chamado pela mochila la dentro
			end
			for uid, a in pairs(areas) do                                   -- so o dono fica na clareira
				for _, pl in ipairs(Players:GetPlayers()) do
					local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
					if h and pl.UserId ~= uid and (h.Position - a.base.Position).Magnitude < RP.raio + 30 then
						log(pl.Name .. " estava no refugio de " .. uid .. ": volta ao inicio"); pl:LoadCharacter()
					end
				end
			end
		end
	end)
end
M.pendentes = pendentes; M.dados = dados; M.dentro = dentro; M.areas = areas; M.salvar = salvar; M.carregar = carregar; M.pedraAte = pedraAte; M.saiu = saiu
return M
