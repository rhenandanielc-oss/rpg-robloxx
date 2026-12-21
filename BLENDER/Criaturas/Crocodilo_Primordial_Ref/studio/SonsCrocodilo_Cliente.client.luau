-- SonsCrocodilo_Cliente (LocalScript em StarterPlayer.StarterPlayerScripts) - sons do Crocodilo Primordial (10/12/2026, lote "Sons e acertos").
-- Biblioteca e ajustes: ReplicatedStorage.CrocodiloSons.SonsCrocodilo. Cada jogador le as animacoes que ja chegam a ele, as patas, a
-- agua e a vida dos bonecos na tela dele, e toca o som em 3D no crocodilo. Nada passa pelo servidor nem muda regra.
-- Teste: workspace:SetAttribute("CrocSonsDebug", true) grava CrocSonsLog no jogador. RETORNO: apagar este script e a pasta CrocodiloSons.
local RS = game:GetService("RunService"); local Tw = game:GetService("TweenService"); local Debris = game:GetService("Debris")
local S = require(game:GetService("ReplicatedStorage"):WaitForChild("CrocodiloSons"):WaitForChild("SonsCrocodilo"))
if not S.ligado then return end
local TESTE = workspace:FindFirstChild("Teste_Crocodilo") or workspace:WaitForChild("Teste_Crocodilo", 5)   -- 14/12 lote mapa: no jogo pode nao existir
local eu = game:GetService("Players").LocalPlayer
local rng = Random.new()
local function id(n) return "rbxassetid://" .. n end
local function grupoNovo(nome, vol)
	local g = Instance.new("SoundGroup"); g.Name = nome; g.Volume = vol; g.Parent = game:GetService("SoundService"); return g
end
local normal = grupoNovo("Crocodilo", S.volume)
local eqGrupo = Instance.new("EqualizerSoundEffect"); eqGrupo.HighGain, eqGrupo.MidGain, eqGrupo.LowGain, eqGrupo.Priority = 0, 0, 0, 1; eqGrupo.Parent = normal
do local r = Instance.new("ReverbSoundEffect"); r.DecayTime = S.cauda.tempo; r.Density = 0.8; r.Diffusion = 1; r.DryLevel = 0; r.WetLevel = S.cauda.nivel; r.Priority = 0; r.Parent = normal end
local function submerge(ab)                                  -- entrar e sair da agua muda o som aos poucos, sem corte
	local A, t = S.abafado, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	Tw:Create(eqGrupo, t, {HighGain = ab and A.agudo or 0, MidGain = ab and A.medio or 0, LowGain = ab and A.grave or 0}):Play()
	Tw:Create(normal, t, {Volume = S.volume * (ab and A.volume or 1)}):Play()
end

local linhas, custo, quadros = {}, 0, 0
local CS_L = {}                                              -- 14/12 lote mapa: todos os crocodilos perto (modelo -> estado)
local function donoDe(pai) local m = pai:FindFirstAncestorOfClass("Model"); return m and CS_L[m] end
-- 21/12: tamanho deste crocodilo (Filhote 0,30 ... Adulto 1 ... Anciao 1,10; cresce aos poucos) e o som na proporcao dele
local function tamDe(m) local e = m and m:GetAttribute("Escala"); return type(e) == "number" and e > 0 and e or 1 end
local function porTam(m, q) return tamDe(m) ^ (S.idade and S.idade[q] or 0) end
local function registra(nome, extra)
	if not workspace:GetAttribute("CrocSonsDebug") then return end
	table.insert(linhas, string.format("%.3f %s %s", workspace:GetServerTimeNow() % 10000, nome, extra or ""))
	if #linhas > 150 then table.remove(linhas, 1) end
	eu:SetAttribute("CrocSonsLog", table.concat(linhas, "\n"))
end

-- ---- tocar
local vivos, ultimo = {}, {}
local abafado = false
local function sumir(s, t)
	if not s.Parent or s:GetAttribute("Sai") then return end
	s:SetAttribute("Sai", true)
	local w = Tw:Create(s, TweenInfo.new(t or 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Volume = 0}); w.Completed:Connect(function() s:Destroy() end); w:Play()
end
local function tocar(nome, pai, forca)
	local d = S.som[nome]; local agora = os.clock()
	if not d or not pai or not pai.Parent then return end
	local dono = donoDe(pai); local mT = dono and dono.m; local kAlc = porTam(mT, "alcance")
	local C = d.canal and dono or nil                   -- 14/12 lote mapa: a voz e de cada crocodilo
	local onde = pai:IsA("Bone") and pai.WorldPosition or pai.Position
	if (onde - workspace.CurrentCamera.CFrame.Position).Magnitude > d.max * kAlc then return end
	if d.cada and agora - (ultimo[nome] or -99) < d.cada then return end
	ultimo[nome] = agora
	if d.canal and C and C.voz then sumir(C.voz, 0.5) end
	local i = rng:NextInteger(1, #d.ids)
	if #d.ids > 2 and d.antes == i then i = i % #d.ids + 1 end; d.antes = i                  -- nao repete o mesmo em seguida
	local x = d.ids[i]
	local s = Instance.new("Sound"); s.Name = "Croc_" .. nome; s.SoundId = id(x[1]); s.TimePosition = x[2]
	local vol = d.vol * math.clamp(S.altura / x[3], 0.2, d.ganho or S.ganhoMax) * (forca or 1) * porTam(mT, "vol")
	s.PlaybackSpeed = (d.tom or 1) * porTam(mT, "tom") * (1 + rng:NextNumber(-1, 1) * (d.varia or 0))
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = d.min * kAlc; s.RollOffMaxDistance = d.max * kAlc
	s.SoundGroup = normal
	if d.abafa then local q = Instance.new("EqualizerSoundEffect"); q.HighGain = d.abafa; q.MidGain = d.medio or 0; q.LowGain = 0; q.Parent = s end
	s.Volume = d.entra and 0 or vol; s.Parent = pai
	if d.entra then Tw:Create(s, TweenInfo.new(d.entra, Enum.EasingStyle.Sine, d.entra > 0.4 and Enum.EasingDirection.In or Enum.EasingDirection.Out), {Volume = vol}):Play() end
	if d.canal and C then C.voz = s end
	vivos[s] = true; s.Destroying:Once(function() vivos[s] = nil end)
	s.Ended:Once(function() if not s:GetAttribute("Sai") then s:Destroy() end end)
	s:Play(); registra(nome, (abafado and "(submerso)" or "") .. (mT and string.format(" tam %.2f tom %.2f vol %.2f", tamDe(mT), s.PlaybackSpeed, vol) or ""))
	if d.dur then task.delay(d.dur, sumir, s, d.sai) end
	Debris:AddItem(s, 8)                                    -- garantia: nenhum som fica preso
	return s
end

-- ---- agua embaixo do crocodilo (terreno): superficie e profundidade
local terra = RaycastParams.new(); terra.FilterType = Enum.RaycastFilterType.Include; terra.FilterDescendantsInstances = {workspace.Terrain}; terra.IgnoreWater = true
local comAgua = RaycastParams.new(); comAgua.FilterType = Enum.RaycastFilterType.Include; comAgua.FilterDescendantsInstances = {workspace.Terrain}; comAgua.IgnoreWater = false
local function agua(p)
	local o = p + Vector3.new(0, 20, 0); local a = workspace:Raycast(o, Vector3.new(0, -60, 0), comAgua)
	if not a or a.Material ~= Enum.Material.Water then return nil, 0 end
	local c = workspace:Raycast(o, Vector3.new(0, -60, 0), terra)
	return a.Position.Y, a.Position.Y - (c and c.Position.Y or a.Position.Y - 30)
end
local function cameraNaAgua()
	local p = workspace.CurrentCamera.CFrame.Position
	local s = agua(p); return s ~= nil and p.Y < s
end

-- ---- o crocodilo
local PATAS = {"MaoD", "MaoE", "PeD", "PeE"}
local function entrar(m)
	if m.Name ~= "Crocodilo_Primordial" or not m:IsA("Model") then return end
	task.spawn(function()
		local ate = os.clock() + 20
		while os.clock() < ate and not (m:FindFirstChildWhichIsA("Animator", true) and m:FindFirstChild("Cabeca", true) and m:FindFirstChild("PeE", true)) do task.wait(0.3) end
		local an, cab = m:FindFirstChildWhichIsA("Animator", true), m:FindFirstChild("Cabeca", true)
		if not an or not cab or not m:IsDescendantOf(workspace) then return end
		local L = {m = m, tam0 = tamDe(m), an = an, cab = cab, meio = m:FindFirstChild("Coluna1", true) or cab, cauda = m:FindFirstChild("Cauda6", true) or cab,
			vistos = {}, patas = {}, respiraT = 0, aguaT = 0, v = 0, prof = 0, calmaAte = os.clock() + 2}
		for _, n in ipairs(PATAS) do
			local b = m:FindFirstChild(n, true)
			if b and b:IsA("Bone") then
				local cf, x = CFrame.new(), b
				while x:IsA("Bone") do cf = x.CFrame * cf; x = x.Parent end
				table.insert(L.patas, {b = b, h0 = m:GetPivot():PointToObjectSpace((x.CFrame * cf).Position).Y, no = false})
			end
		end
		CS_L[m] = L
		do                                                        -- 15/12 lote "Jogador fere o crocodilo": cada acerto tem som de dor, tambem
			local v0 = m:GetAttribute("VidaTeste")              -- quando a reacao (clipe) nao toca (na agua, andando, atacando). RETORNO: apagar o bloco
			m:GetAttributeChangedSignal("VidaTeste"):Connect(function()
				local v = m:GetAttribute("VidaTeste")
				if v0 and v and v < v0 - 1 and v > 0 and CS_L[m] == L then tocar("golpeado", L.meio); tocar("dor", L.cab) end
				v0 = v
			end)
		end
	end)
end
local function sair(m) local C = CS_L[m]; if C then if C.voz then sumir(C.voz, 0.8) end; CS_L[m] = nil end end

-- som de clipe: "agua:x" / "seco:x" escolhem pelo que ha embaixo
local DE_ONDE = {esguicho = "meio", caudaTerra = "cauda", pouso = "meio", pousoLeve = "meio", mergulha = "meio", saiAgua = "meio", entraAgua = "meio",
	bolhas = "cab", treme = "meio", sela = "meio", arrasta = "meio", bracada = "cauda"}
local function tocarDoClipe(L, nome, clipe)
	local onde, x = nome:match("^(%a+):([%a_]+)$")
	if onde then
		local molhado = L.sup ~= nil and L.prof > 0.8 * tamDe(L.m)
		if (onde == "agua") ~= molhado then return end
		nome = x
	end
	local onda = nome:match("^onda_(%a+)$")                      -- nao toca som novo: sobe a agua continua
	if onda then L.onda = math.max(L.onda or 0, S.agua.onda[onda]); registra("agua", onda); return end
	if nome == "rosna" then                                  -- so com presa na boca
		local preso = false
		local ar = L.m.Parent and L.m.Parent:FindFirstChild("Arena")   -- 14/12 lote mapa: bonecos da pasta deste crocodilo ou um jogador preso
		if ar then for _, a in ipairs(ar:GetChildren()) do if a:GetAttribute("Agarrado") then preso = true end end end
		for _, j in ipairs(game:GetService("Players"):GetPlayers()) do if j.Character and j.Character:GetAttribute("Agarrado") then preso = true end end
		if not preso then return end
	end
	local alvo = DE_ONDE[nome] or "cab"
	if clipe:find("^Cauda") then alvo = "cauda" end
	return tocar(nome, L[alvo])
end

local function clipes(L, agora)
	local parado, acao = 0, false
	for _, f in ipairs(L.an:GetPlayingAnimationTracks()) do
		local nome = f.Animation and S.nomes[(f.Animation.AnimationId:match("%d+"))]
		if nome then
			if S.respiraEm[nome] then parado = math.max(parado, f.WeightCurrent) end
			local ev = S.clipe[nome]
			if ev then
				acao = true
				local c, t = L.vistos[f], f.TimePosition
				if not c then
					c = {i = 1, t = -1, sons = {}, deu = {}}; L.vistos[f] = c
					if t > ev[#ev][1] + 0.3 then c.i = #ev + 1 end                 -- ja estava no meio quando o jogador chegou
				elseif t < c.t - 0.15 then c.i = 1 end                            -- recomecou (laco ou novo uso)
				c.t = t; c.em = agora; c.fim = f.Length > 0 and t >= f.Length - 0.6
				while ev[c.i] and t >= ev[c.i][1] do
					local s = not (ev[c.i][3] and c.deu[c.i]) and tocarDoClipe(L, ev[c.i][2], nome); c.deu[c.i] = true
					if s and S.som[s.Name:sub(6)].preso then table.insert(c.sons, s) end
					c.i += 1
				end
			end
		end
	end
	for f, c in pairs(L.vistos) do
		if c.em ~= agora then L.vistos[f] = nil; if not c.fim then for _, s in ipairs(c.sons) do sumir(s, 0.9) end end end   -- gesto interrompido: a voz para junto
	end
	if parado > 0.8 and not acao and not L.funda and L.v < 0.3 then
		if L.respiraT == 0 then L.respiraT = agora + 2 elseif agora >= L.respiraT then L.respiraT = agora + S.respiraCada + rng:NextNumber(0, 1.5); tocar("respira", L.cab) end
	else L.respiraT = 0 end
end

-- solo embaixo da pata (pisada): "agua" ou um dos S.material; ignora o crocodilo, os bonecos e os jogadores
local function soloDe(L, b, agora)                         -- 14/12 lote mapa: filtro do chao por crocodilo
	local chao = L.chao
	if not chao then chao = RaycastParams.new(); chao.FilterType = Enum.RaycastFilterType.Exclude; chao.IgnoreWater = true; chao.RespectCanCollide = true; L.chao = chao; L.chaoT = -99 end
	if agora - L.chaoT > 1 then
		L.chaoT = agora
		local fora = {L.m, workspace.CurrentCamera}
		local ar = L.m.Parent and L.m.Parent:FindFirstChild("Arena"); if ar then table.insert(fora, ar) end
		for _, j in ipairs(game:GetService("Players"):GetPlayers()) do if j.Character then table.insert(fora, j.Character) end end
		chao.FilterDescendantsInstances = fora
	end
	local p = b.TransformedWorldCFrame.Position
	if L.prof > 0.8 * tamDe(L.m) then return "agua" end
	local _, fundo = agua(p); if fundo > 0.3 * tamDe(L.m) then return "agua" end
	local h = workspace:Raycast(p + Vector3.new(0, 3, 0), Vector3.new(0, -9, 0), chao)
	if not h then return S.soloPadrao end
	local n = h.Material.Name
	return h.Instance:IsA("Terrain") and S.materialTerreno[n] or S.material[n] or S.soloPadrao
end

-- agua continua (a do Lobo): um laco so, cujo volume segue devagar o nado e cada movimento na agua
local function soltaAgua(L) if L.agua then for _, s in ipairs(L.agua) do s:Destroy() end; L.agua = nil end; L.onda, L.aguaV = 0, 0 end
local function aguaSom(L, dt)
	local A = S.agua; local x = A.ids[1]
	L.onda = (L.onda or 0) * math.exp(-dt / A.cai); if L.onda < 0.004 then L.onda = 0 end
	local alvo = (L.funda and (L.v > 1.2 and A.fundoNado or A.fundoBoia) or 0) + L.onda
	if alvo == 0 and not L.agua then return end
	if not L.agua then                                       -- dois lacos desencontrados: um some enquanto o outro sobe (a volta do laco nao aparece)
		L.agua, L.aguaV = {}, 0; local ini = rng:NextNumber()
		for k = 1, 2 do
		local s = Instance.new("Sound"); s.Name = "Croc_agua"; s.SoundId = id(x[1]); s.Volume = 0; s.PlaybackSpeed = A.tom * porTam(L.m, "tom"); s.Looped = true
		s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = A.min * porTam(L.m, "alcance"); s.RollOffMaxDistance = A.max * porTam(L.m, "alcance"); s.SoundGroup = normal
		s.PlaybackRegionsEnabled = true; s.PlaybackRegion = NumberRange.new(x[2], x[4]); s.LoopRegion = NumberRange.new(x[2], x[4]); s.TimePosition = x[2] + (x[4] - x[2]) * ((ini + k * 0.5) % 1)
		local q = Instance.new("EqualizerSoundEffect"); q.HighGain = A.abafa; q.MidGain = A.medio; q.LowGain = 0; q.Parent = s
		vivos[s] = true; s.Destroying:Once(function() vivos[s] = nil end)
		s.Parent = L.meio; s:Play(); L.agua[k] = s
		end
	end
	L.aguaV += (alvo - L.aguaV) * (1 - math.exp(-dt / (alvo > L.aguaV and A.sobe or A.cai)))
	local vT = porTam(L.m, "vol")
	for _, s in ipairs(L.agua) do s.Volume = L.aguaV * A.vol * vT * math.clamp(S.altura / x[3], 0.2, S.ganhoMax) * math.abs(math.sin(math.pi * math.clamp((s.TimePosition - x[2]) / (x[4] - x[2]), 0, 1))) end
	if alvo == 0 and L.aguaV < 0.003 then soltaAgua(L) end
end

local function corpo(L, agora, dt)
	local piv = L.m:GetPivot(); local tam = tamDe(L.m)          -- 21/12: alturas e profundidades na medida deste corpo
	local v = L.pAnt and dt > 0 and ((piv.Position - L.pAnt) * Vector3.new(1, 0, 1)).Magnitude / dt or 0
	L.pAnt = piv.Position; L.v += ((v < 60 and v or 0) - L.v) * math.min(1, dt * 8)
	local lk = piv.LookVector; local g = L.lk and dt > 0 and math.deg(math.acos(math.clamp(lk:Dot(L.lk), -1, 1))) / dt or 0
	L.lk = lk; L.giro = (L.giro or 0) + ((g < 400 and g or 0) - (L.giro or 0)) * math.min(1, dt * 8)
	if agora >= L.aguaT then
		L.aguaT = agora + 0.12
		local s, p = agua(piv.Position); if s and piv.Position.Y - s > 5 then s, p = nil, 0 end   -- no ar, acima da agua
		L.sup, L.prof = s, p
		local funda = s ~= nil and p >= (L.funda and S.funda - 0.6 or S.funda) * tam
		if funda ~= L.funda then
			if L.funda ~= nil and agora > L.calmaAte and not L.m:GetAttribute("NoAr") then L.onda = math.max(L.onda or 0, funda and S.agua.onda.entra or S.agua.onda.sai) end
			L.funda = funda
		end
	end
	local sub = L.m:GetAttribute("Submerso") == true
	if L.sub ~= nil and sub ~= L.sub and not sub and not L.m:GetAttribute("NoAr") then L.onda = math.max(L.onda or 0, S.agua.onda.sai) end
	L.sub = sub
	-- bracadas (a espreita parada e silenciosa)
	if L.funda and not L.m:GetAttribute("NoAr") and L.v > 1.2 then
		L.braca = (L.braca or 0) + dt * math.clamp(L.v / 7, 0.5, 1.3)
		if L.braca >= S.bracadaCada then L.braca = 0; L.onda = math.max(L.onda or 0, S.agua.onda.bracada * math.clamp(L.v / 7, 0.4, 1)) end
	else L.braca = S.bracadaCada * 0.6 end
	-- patas
	local anda = not L.funda and not L.m:GetAttribute("NoAr") and (L.v > 0.25 or L.giro > 4)   -- so quando ele anda ou vira de verdade
	L.andaT = math.clamp((L.andaT or 0) + (anda and dt or -dt * 2), 0, 1)                      -- os primeiros passos crescem
	for _, p in ipairs(L.patas) do
		local h = piv:PointToObjectSpace(p.b.TransformedWorldCFrame.Position).Y / tam - p.h0 / L.tam0
		if h > S.pataSobe then p.no = true
		elseif p.no and h < S.pataBate then
			p.no = false
			if anda and agora - (p.ult or 0) >= S.passoMin then
				p.ult = agora
				local f = (0.5 + 0.5 * math.clamp(L.v / 9, 0, 1)) * (0.55 + 0.45 * L.andaT)                    -- andar baixinho, corrida mais forte
				local solo = soloDe(L, p.b, agora)
				if agora - (L.passoT or 0) < 0.09 then solo = nil else L.passoT = agora end                -- duas patas juntas = um som so
				if solo == nil then elseif solo == "agua" then L.onda = math.max(L.onda or 0, S.agua.onda.passo * f) else tocar("solo_" .. solo, p.b, f) end
			end
		end
	end
end

-- ---- acertou: o boneco perdeu vida (o golpe que erra so tem o estalo)
local function boneco(a, jogador)
	local h = a:FindFirstChildOfClass("Humanoid") or a:WaitForChild("Humanoid", 5); if not h then return end
	local antes = h.Health
	h.HealthChanged:Connect(function(v)
		local perdeu = antes - v; antes = v
		if perdeu < 3 or not next(CS_L) then return end
		local r = a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart or a:FindFirstChildWhichIsA("BasePart")
		if not r then return end
		local perto = false; for _, L in pairs(CS_L) do if L.m.Parent and (r.Position - L.m:GetPivot().Position).Magnitude <= 45 then perto = true end end
		if not perto or (jogador and not a:GetAttribute("UltimoDanoPoder")) then return end   -- 14/12 lote mapa: jogador so com golpe do crocodilo
		task.defer(function()
			local p = a:GetAttribute("UltimoDanoPoder") or ""
			tocar(p:find("Cauda") and "baque" or "carne", r)
		end)
	end)
end
-- 14/12 lote mapa: no mapa quem leva a mordida e o jogador
local function personagem(c) task.spawn(boneco, c, true) end
for _, j in ipairs(game:GetService("Players"):GetPlayers()) do if j.Character then personagem(j.Character) end; j.CharacterAdded:Connect(personagem) end
game:GetService("Players").PlayerAdded:Connect(function(j) j.CharacterAdded:Connect(personagem) end)
if TESTE then task.spawn(function()
	local arena = TESTE:WaitForChild("Arena")
	for _, a in ipairs(arena:GetChildren()) do if a:IsA("Model") then task.spawn(boneco, a) end end
	arena.ChildAdded:Connect(function(a) if a:IsA("Model") then boneco(a) end end)
end) end

if TESTE then for _, m in ipairs(TESTE:GetChildren()) do entrar(m) end; TESTE.ChildAdded:Connect(entrar); TESTE.ChildRemoved:Connect(sair) end
do                                                           -- 14/12 lote mapa: crocodilos do mapa (etiqueta)
	local CS_ = game:GetService("CollectionService")
	local function mapa(m) if m:IsA("Model") and not CS_L[m] then entrar(m); m.AncestryChanged:Connect(function() if not m:IsDescendantOf(game) then sair(m) end end) end end
	for _, m in ipairs(CS_:GetTagged("CrocodiloPrimordial")) do mapa(m) end
	CS_:GetInstanceAddedSignal("CrocodiloPrimordial"):Connect(mapa); CS_:GetInstanceRemovedSignal("CrocodiloPrimordial"):Connect(sair)
end
task.spawn(function()
	local lista = {}
	for _, t in ipairs({S.som, {S.agua}}) do for _, d in pairs(t) do for _, n in ipairs(d.ids) do local s = Instance.new("Sound"); s.SoundId = id(n[1]); table.insert(lista, s) end end end
	local falhas = 0
	game:GetService("ContentProvider"):PreloadAsync(lista, function(x, estado)
		if estado ~= Enum.AssetFetchStatus.Success then falhas += 1; warn("[SonsCrocodilo] nao carregou: " .. tostring(x)) end
	end)
	eu:SetAttribute("CrocSonsCarregados", (#lista - falhas) .. "/" .. #lista)
end)

local camT, camAgua = 0, false
local ouvidos = {}                                           -- 14/12 lote mapa: crocodilos ao alcance neste quadro
RS.Heartbeat:Connect(function(dt)
	if not next(CS_L) then return end
	local c0 = os.clock()
	local camP = workspace.CurrentCamera.CFrame.Position
	table.clear(ouvidos); local perto, dPerto = nil, math.huge
	for _, L in pairs(CS_L) do
		if L.m.Parent and L.cab.Parent then
			local d = (L.m:GetPivot().Position - camP).Magnitude
			if d <= S.som.bramido.max then ouvidos[L] = d; if d < dPerto then perto, dPerto = L, d end end
		end
	end
	if perto then                                            -- o abafado debaixo d'agua segue o crocodilo mais perto
		if c0 >= camT then camT = c0 + 0.2; camAgua = cameraNaAgua() end
		local ab = camAgua or perto.m:GetAttribute("Submerso") == true
		if ab ~= abafado then abafado = ab; submerge(ab) end
	end
	for L, d in pairs(ouvidos) do
		clipes(L, c0)
		if d <= S.alcancePassos then corpo(L, c0, dt); aguaSom(L, dt) else L.pAnt = nil; soltaAgua(L) end
	end
	custo += os.clock() - c0; quadros += 1
	if quadros >= 120 then eu:SetAttribute("CrocSonsMs", custo / quadros * 1000); custo, quadros = 0, 0 end
end)
