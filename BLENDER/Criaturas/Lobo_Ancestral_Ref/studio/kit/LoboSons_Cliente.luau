-- LoboSons_Cliente (LocalScript em StarterPlayer.StarterPlayerScripts) - sons de TODOS os lobos ancestrais (10/12/2026).
-- Fonte: BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/LoboSons_Cliente.luau. Biblioteca e ajustes: ReplicatedStorage.LoboAncestral.SonsLobo.
-- Cada cliente le as animacoes que ja chegam a ele (nome pelo MapaAnimacoes) e as patas na tela dele, e toca o som em 3D no lobo.
-- Nada passa pelo servidor nem muda regra. Teste: workspace:SetAttribute("LoboSonsDebug", true) grava LoboSonsLog no jogador.
local RS = game:GetService("RunService"); local Tw = game:GetService("TweenService")
local PASTA = game:GetService("ReplicatedStorage"):WaitForChild("LoboAncestral")
local S = require(PASTA:WaitForChild("SonsLobo"))
local DES = require(PASTA:WaitForChild("ConfigKitLobo")).Desempenho or {}   -- 11/12 lote desempenho
if not S.ligado then return end
local AREA = workspace:WaitForChild("Fauna_LoboAncestral")   -- 12/12: pasta do jogo (antes Teste_LoboAncestral)
local EVENTO = PASTA:WaitForChild("Remotes"):WaitForChild("EventoKit")
local eu = game:GetService("Players").LocalPlayer
local rng = Random.new()
local grupo = Instance.new("SoundGroup"); grupo.Name = "LoboAncestral"; grupo.Volume = S.volume; grupo.Parent = game:GetService("SoundService")
local function id(n) return "rbxassetid://" .. n end

-- ---- teste: ultimos sons em texto
local linhas, custo, quadros = {}, 0, 0
local function registra(L, nome, osso)
	if not workspace:GetAttribute("LoboSonsDebug") then return end
	table.insert(linhas, string.format("%.3f %s %s %s", workspace:GetServerTimeNow() % 10000, L.m.Name, nome, osso or ""))
	if #linhas > 150 then table.remove(linhas, 1) end
	eu:SetAttribute("LoboSonsLog", table.concat(linhas, "\n"))
end

-- ---- nomes dos clipes (id -> nome)
local nomeDe = {}
do
	local pub = require(PASTA:WaitForChild("ClipesPublicadosLobo"))
	for n, i in pairs(pub) do nomeDe[id(i)] = n end
	local mapa = PASTA:WaitForChild("MapaAnimacoes", 30)
	if mapa then
		for _, v in ipairs(mapa:GetChildren()) do nomeDe[v.Name] = v.Value end
		mapa.ChildAdded:Connect(function(v) nomeDe[v.Name] = v.Value end)
	end
end

-- ---- tocar
local lobos = {}                                                 -- [modelo] = L
local function nivel(d, x) return d.vol * math.clamp(S.altura / x[3], 0.2, S.ganhoMax) end
local function novo(L, nome, d, pai, i)
	local x = d.ids[i or rng:NextInteger(1, #d.ids)]
	local s = Instance.new("Sound"); s.Name = "Lobo_" .. nome; s.SoundId = id(x[1]); s.Volume = nivel(d, x); s.TimePosition = x[2]
	s.PlaybackSpeed = d.tom or 1; s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = d.min; s.RollOffMaxDistance = d.max
	s.SoundGroup = grupo; s.Parent = pai or L.cab
	local fim = x[4] or d.fim
	if fim then s.PlaybackRegionsEnabled = true; s.PlaybackRegion = NumberRange.new(x[2], fim); s.LoopRegion = NumberRange.new(x[2], fim) end
	if d.agudo then local q = Instance.new("EqualizerSoundEffect"); q.HighGain = d.agudo; q.MidGain = d.medio or 0; q.LowGain = 0; q.Parent = s end
	return s, x
end
local function tomDe(d) return (d.tom or 1) * (1 + rng:NextNumber(-1, 1) * (d.varia or 0)) end
local function sumir(s, t)
	t = t or 0.2; local fim = os.clock() + t
	if not s.Parent or (s:GetAttribute("Sai") or math.huge) <= fim then return end   -- 21/12: ja saindo, so encurta a saida
	s:SetAttribute("Sai", fim)
	local w = Tw:Create(s, TweenInfo.new(t), {Volume = 0}); w.Completed:Connect(function(e) if e == Enum.PlaybackState.Completed then s:Destroy() end end); w:Play()
end
local function longe(L, d) return (L.m:GetPivot().Position - workspace.CurrentCamera.CFrame.Position).Magnitude > d.max end
local function tocar(L, nome, pai, dur, sai)                         -- 29/12: dur/sai do clipe (voz do tamanho da boca aberta)
	local d = S.som[nome]; if not d or longe(L, d) then return end
	if nome == "pouso" then                                          -- o pouso vem das patas e do evento do Salto: um so
		if os.clock() - (L.pousoT or 0) < 0.5 then return end
		L.pousoT = os.clock()
	end
	if d.canal and L.voz then sumir(L.voz, 0.15) end
	local s = novo(L, nome, d, pai); s.PlaybackSpeed = tomDe(d) * math.clamp(L.m:GetScale(), 0.3, 1.2) ^ -0.4   -- 20/12: filhote = voz mais fina
	if d.canal then L.voz = s end
	if d.entra then local v = s.Volume; s.Volume = 0; Tw:Create(s, TweenInfo.new(d.entra), {Volume = v}):Play() end
	s.Ended:Once(function() if not s:GetAttribute("Sai") then s:Destroy() end end)
	s:Play(); registra(L, nome)
	dur = dur or d.dur; if dur then task.delay(dur, function() sumir(s, sai or d.sai) end) end
	game:GetService("Debris"):AddItem(s, 12)                        -- garantia: nenhum som fica preso
	return s
end

-- ---- lobos
local entrar; entrar = function(m)
	if not m:IsA("Model") or lobos[m] then return end
	task.spawn(function()
		while m.Parent and not m:FindFirstChild("Lobo_Ancestral_LOW") do task.wait(1) end   -- 24/12 revisao: longe, o corpo pode chegar bem depois (desistia em 20 s e o lobo ficava mudo)
		if not m.Parent or lobos[m] then return end
		local an = m:FindFirstChildWhichIsA("Animator", true)
		local ate = os.clock() + 20
		while not an and os.clock() < ate do task.wait(0.5); an = m:FindFirstChildWhichIsA("Animator", true) end
		local cab, root = m:FindFirstChild("Cabeca", true), m.PrimaryPart or m:FindFirstChild("RootPart")
		if lobos[m] or not m.Parent then return end
		if not (an and cab and root) then task.wait(3); if m.Parent and not lobos[m] then entrar(m) end; return end   -- 24/12 revisao: tenta de novo
		local L = {peito = m:FindFirstChild("Peito", true), esc0 = m:GetScale(), m = m, an = an, cab = cab, root = root, vistos = {}, patas = {}, respiraT = 0}
		for i, n in ipairs(S.patas) do
			local b = m:FindFirstChild(n, true)
			if b and b:IsA("Bone") then
				local cf, x = CFrame.new(), b                       -- apoio pela cadeia dos ossos (vale mesmo com o lobo correndo)
				while x:IsA("Bone") do cf = x.CFrame * cf; x = x.Parent end
				table.insert(L.patas, {b = b, i = i, h0 = m:GetPivot():PointToObjectSpace((x.CFrame * cf).Position).Y, no = false, sons = {}})
			end
		end
		L.baixo = novo(L, "ofego", S.som.ofego, cab); L.baixo.Looped = true; L.baixo.Volume = 0; L.ofegoVol = nivel(S.som.ofego, S.som.ofego.ids[1])
		lobos[m] = L
	end)
end
local function sair(m)
	local L = lobos[m]; if not L then return end
	lobos[m] = nil
	for _, p in ipairs(L.patas) do for _, s in pairs(p.sons) do s.som:Destroy() end; if p.at then p.at:Destroy() end end
	if L.gotas then L.gotas:Destroy() end
	if L.agua then L.agua:Destroy() end
	L.baixo:Destroy(); if L.voz then L.voz:Destroy() end
end

-- ---- passos: o som depende do solo embaixo da pata
for _, d in pairs(S.solo) do d.min, d.max = S.passo.min, S.passo.max end
local raio = RaycastParams.new(); raio.IgnoreWater = false; raio.FilterType = Enum.RaycastFilterType.Exclude
local raioT = 0
-- agua em cima do fundo (10/12): o raio comeca acima do lobo, porque de dentro da agua ele nao ve a superficie
local raioA = RaycastParams.new(); raioA.IgnoreWater = false; raioA.FilterType = Enum.RaycastFilterType.Include; raioA.FilterDescendantsInstances = {workspace.Terrain}
local function aguaEm(pos)
	local h = workspace:Raycast(pos + Vector3.new(0, 14, 0), Vector3.new(0, -14.2, 0), raioA)
	return h and h.Material == Enum.Material.Water and h or nil
end
local function soloDe(p, agora)
	if agora - raioT > 1 then                                        -- o chao nao inclui lobos nem jogadores
		raioT = agora
		local fora = {workspace.CurrentCamera}
		for m in pairs(lobos) do table.insert(fora, m) end
		for _, j in ipairs(game:GetService("Players"):GetPlayers()) do if j.Character then table.insert(fora, j.Character) end end
		raio.FilterDescendantsInstances = fora
	end
	local ha = aguaEm(p.b.TransformedWorldCFrame.Position); if ha then return "agua", ha end
	local h = workspace:Raycast(p.b.TransformedWorldCFrame.Position + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0), raio)
	if not h then return nil end                                     -- sem chao embaixo: nem som nem rastro
	local n = h.Material.Name
	return h.Instance:IsA("Terrain") and S.materialTerreno[n] or S.material[n] or S.soloPadrao, h
end
-- rastro: um pouco de poeira, neve, respingo ou grama no ponto da pisada
local R = S.rastro
local UISs = game:GetService("UserInputService")
local celular = UISs.TouchEnabled and not UISs.KeyboardEnabled        -- 11/12: mesmo criterio do LoboKit_Cliente (toque sem teclado)
if workspace:GetAttribute("TesteCelular") ~= nil then celular = workspace:GetAttribute("TesteCelular") == true end   -- teste no Studio
local alcRastro = celular and math.min(R.alcance, DES.celularPerto or R.alcance) or R.alcance              -- 11/12: celular so perto
local alcPassos = celular and math.min(S.alcancePassos, DES.celularPerto or S.alcancePassos) or S.alcancePassos
local function rastro(L, p, solo, h, f)
	local d = R.ligado and R.solo[solo]; if not d then return end
	local n = math.floor((d.n[1] + (d.n[2] - d.n[1]) * f) * (celular and R.toque or 1) + 0.5)
	if n < 1 or (h.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > alcRastro then return end
	if not p.at then p.at = Instance.new("Attachment"); p.at.Name = "Lobo_Rastro"; p.at.Parent = workspace.Terrain; p.pos = {} end
	local e = p.pos[solo]
	if not e then
		e = Instance.new("ParticleEmitter"); e.Name = solo; e.Enabled = false; e.Texture = R.textura; e.LightInfluence = 1
		e.Lifetime = NumberRange.new(d.vida * 0.7, d.vida); e.Speed = NumberRange.new(d.vel[1], d.vel[2])
		e.SpreadAngle = Vector2.new(d.abre, d.abre); e.Acceleration = Vector3.new(0, -d.peso, 0); e.Rotation = NumberRange.new(0, 360)
		e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, d.transp), NumberSequenceKeypoint.new(0.5, d.transp + (1 - d.transp) * 0.3), NumberSequenceKeypoint.new(1, 1)})
		e.Parent = p.at; p.pos[solo] = e
	end
	local kt = math.clamp(L.m:GetScale(), 0.3, 1)                    -- 20/12: lobo novo = poeira e respingo menores
	if p.kt ~= kt or p.ktDe ~= e then p.kt, p.ktDe = kt, e; e.Size = NumberSequence.new(d.tam[1] * kt, d.tam[2] * kt) end
	local cor = d.cor
	if not cor then
		local ok, c = pcall(function() return h.Instance:IsA("Terrain") and h.Instance:GetMaterialColor(h.Material) or h.Instance.Color end)
		cor = ok and c or Color3.fromRGB(120, 105, 85)
		local q = d.clareia or 0; cor = cor:Lerp(q > 0 and Color3.new(1, 1, 1) or Color3.new(), math.abs(q))
	end
	if p.cor ~= cor or p.corDe ~= e then p.cor, p.corDe = cor, e; e.Color = ColorSequence.new(cor) end
	p.at.WorldPosition = h.Position + Vector3.new(0, 0.35, 0)
	e:Emit(n)
end
local function pisar(L, p, agora)
	local solo, h = soloDe(p, agora); if not solo then return end
	local f = math.clamp(L.v / 25, 0, 1)                             -- andar baixinho; correndo um pouco mais forte e grave
	if solo == "agua" then                                           -- na agua nao ha "ploc": so a onda da agua continua
		L.onda = math.max(L.onda or 0, S.agua.ondaPasso * (0.6 + 0.8 * f))
		rastro(L, p, solo, h, f); registra(L, "passo_agua", p.b.Name)
		return
	end
	local d = S.solo[solo]
	local c = p.sons[solo]
	if not c then
		local i = (p.i - 1) % #d.ids + 1
		c = {som = novo(L, "passo", d, p.b, i), vol = nivel(d, d.ids[i]), ini = d.ids[i][2]}; p.sons[solo] = c
	end
	c.som.Volume = c.vol * (0.55 + 0.8 * f) * (L.mudo or 1); c.som.PlaybackSpeed = d.tom * (1 - 0.1 * f) * (1 + rng:NextNumber(-1, 1) * S.passo.varia)
	c.som.TimePosition = c.ini; c.som:Play()
	rastro(L, p, solo, h, f)
	registra(L, "passo_" .. solo, p.b.Name)
end
-- nadando (atributo Nadando, do servidor): sem passo; remada calma na superficie, uma pata dianteira de cada vez
local function nadar(L, agora)
	local N = S.nado
	if L.m:GetAttribute("Estado") == "Morto" or agora < (L.remaEm or 0) then return end
	local anda = (L.v or 0) > 1
	L.remaEm = agora + (anda and N.cada or N.cadaParado) * rng:NextNumber(0.9, 1.1)
	L.lado = L.lado == 1 and 2 or 1
	local p = L.patas[L.lado]; if not p then return end
	local ha = aguaEm(p.b.TransformedWorldCFrame.Position); if not ha then return end
	L.onda = math.max(L.onda or 0, anda and S.agua.ondaNado or S.agua.ondaBoia)
	rastro(L, p, "agua", ha, anda and 0.2 or 0)
	registra(L, anda and "nado" or "nado_parado", p.b.Name)
end
-- agua continua: o volume segue devagar o movimento (fundo do nado + onda de cada remada ou passo no raso)
local function aguaSom(L, dt)
	local A = S.agua
	L.onda = (L.onda or 0) * math.exp(-dt / A.cai); if L.onda < 0.004 then L.onda = 0 end
	local morto = L.m:GetAttribute("Estado") == "Morto"; if morto then L.onda = 0 end
	local alvo = (not morto and L.m:GetAttribute("Nadando") and ((L.v or 0) > 1 and A.fundoNado or A.fundoBoia) or 0) + L.onda
	if alvo == 0 and not L.agua then return end
	if not L.agua then
		L.agua = novo(L, "agua", A); L.agua.Looped = true; L.agua.Volume = 0; L.aguaV = 0
		L.agua.TimePosition = rng:NextNumber(A.ids[1][2], A.ids[1][4] - 2)
	end
	local s = L.agua
	if alvo > 0 and not s.IsPlaying then s:Play() end
	L.aguaV += (alvo - L.aguaV) * (1 - math.exp(-dt / (alvo > L.aguaV and A.sobe or A.cai)))
	s.Volume = L.aguaV * nivel(A, A.ids[1])
	if alvo == 0 and L.aguaV < 0.003 then s:Destroy(); L.agua = nil end
end
-- gotas ao sacudir o pelo molhado (atributo Molhado)
local function gotas(L)
	if (L.m:GetPivot().Position - workspace.CurrentCamera.CFrame.Position).Magnitude > alcRastro then return end
	if not L.gotas then
		local a = Instance.new("Attachment"); a.Name = "Lobo_Gotas"; a.Position = Vector3.new(0, 0, 0); a.Parent = workspace.Terrain; L.gotas = a
		local e = Instance.new("ParticleEmitter"); e.Name = "gotas"; e.Enabled = false; e.Texture = R.textura; e.LightInfluence = 1
		e.Color = ColorSequence.new(R.solo.agua.cor); e.Size = NumberSequence.new(0.32, 0.12); e.Lifetime = NumberRange.new(0.35, 0.6); e.Speed = NumberRange.new(14, 22)
		e.Orientation = Enum.ParticleOrientation.VelocityParallel; e.Squash = NumberSequence.new(1.6); e.ZOffset = -0.6
		e.SpreadAngle = Vector2.new(85, 85); e.Acceleration = Vector3.new(0, -45, 0); e.Transparency = NumberSequence.new(0.15, 0.7); e.Parent = a
	end
	L.gotas.WorldPosition = (L.m:GetPivot() * CFrame.new(0, 4.6, -2.2)).Position
	L.gotas.gotas:Emit(math.floor(S.nado.gotasSacudir * (celular and R.toque or 1)))
end
local function passos(L, agora, dt)
	local piv = L.m:GetPivot()
	local v = L.pAnt and dt > 0 and (piv.Position - L.pAnt).Magnitude / dt or 0
	L.pAnt = piv.Position; L.v = (L.v or 0) + ((v < 80 and v or 0) - (L.v or 0)) * math.min(1, dt * 8)
	if L.m:GetAttribute("Nadando") then
		L.saltou = nil; for _, p in ipairs(L.patas) do p.no = false end
		return nadar(L, agora)
	end
	local noAr = 0
	for _, p in ipairs(L.patas) do
		local h = piv:PointToObjectSpace(p.b.TransformedWorldCFrame.Position).Y - p.h0 * L.m:GetScale() / L.esc0
		if h > S.pataSobe then
			p.no = true
			if h > S.pataAr then noAr += 1 end
		elseif p.no and h < S.pataBate then
			p.no = false
			if agora - (p.ult or 0) >= S.passoMin then
				p.ult = agora
				if L.saltou and agora - L.saltou > 0.25 then
					tocar(L, "pouso", p.b)
				else
					pisar(L, p, agora)
				end
			end
			L.saltou = nil
		end
	end
	if noAr == 4 then L.saltou = L.saltou or agora end
end

local function clipes(L, agora)
	local parado, correndo, acao = 0, 0, false
	L.mudo = nil
	for _, f in ipairs(L.an:GetPlayingAnimationTracks()) do
		local nome = f.Animation and nomeDe[f.Animation.AnimationId]
		if nome then
			local w = f.WeightCurrent
			if S.repouso[nome] then parado = math.max(parado, w) elseif nome == "Corrida" then correndo = w end
			if nome == "SacudirAgua" and L.m:GetAttribute("Molhado") and f.TimePosition > 0.25 and f.TimePosition < 1.7 and agora > (L.gotaT or 0) then
				L.gotaT = agora + 0.12; gotas(L)
			end
			local ev = S.clipe[nome]
			if S.laco[nome] and (w < S.laco[nome] or f.WeightTarget < 0.1) then ev = nil end   -- 21/12: acordou ou parou de espreitar
			if nome == "Saudacao" and agora - (L.maoEm or -99) < 6 then ev = nil end   -- 21/12: o cheirinho depois do carinho tambem fica mudo
			if ev then
				acao = true
				if S.mudo[nome] then L.mudo = S.mudo[nome] end
				local c = L.vistos[f]; local t = f.TimePosition
				if not c then
					c = {i = 1, t = -1}; L.vistos[f] = c
					if t > ev[#ev][1] + 0.3 then c.i = #ev + 1 end             -- ja estava no meio quando o jogador chegou
				elseif t < c.t - 0.15 then c.i = 1 end                        -- recomecou (laco ou novo uso)
				c.t = t; c.em = agora
				while ev[c.i] and t >= ev[c.i][1] do
					local x = ev[c.i]; local v = math.clamp(math.abs(f.Speed), 0.5, 2); local s = tocar(L, x[2], nil, x[3] and x[3] / v, x[4] and x[4] / v); if s and S.som[ev[c.i][2]].preso then c.som = s end
					c.i += 1
				end
			end
		end
	end
	for f, c in pairs(L.vistos) do if c.em ~= agora then L.vistos[f] = nil; if c.som then sumir(c.som, 0.35) end end end   -- clipe parou: o som dele tambem
	local ok = not L.m:GetAttribute("Caido") and L.m:GetAttribute("Estado") ~= "Morto"
	-- respiracao leve
	local mao = L.peito and L.peito:FindFirstChild("AlvoCarinho"); if mao then L.maoEm = agora end
	if L.folego and (mao or L.m:GetAttribute("Dormindo")) then sumir(L.folego, 0.2); L.folego = nil end
	if parado > 0.8 and not acao and ok and not mao and not L.m:GetAttribute("Dormindo") then   -- 21/12 (usuario): dormindo e no carinho, sem som
		if L.respiraT == 0 then L.respiraT = agora + 1 elseif agora >= L.respiraT then L.respiraT = agora + S.respiraCada; L.folego = tocar(L, "respira") end
	else L.respiraT = 0 end
	-- ofego ao correr
	if correndo > 0.5 and ok then L.corre = L.corre or agora; if agora - L.corre > S.ofegaApos then L.ofegaAte = agora + S.ofegaResto end
	else L.corre = nil end
	local alvo = (ok and not (L.voz and L.voz.Parent) and agora < (L.ofegaAte or 0)) and L.ofegoVol or 0
	if alvo ~= L.ofegaVol then
		L.ofegaVol = alvo
		if alvo > 0 then if not L.baixo.IsPlaying then L.baixo:Play() end; registra(L, "ofego+") else registra(L, "ofego-") end
		Tw:Create(L.baixo, TweenInfo.new(alvo > 0 and 0.8 or 1.2), {Volume = alvo}):Play()
	elseif alvo == 0 and L.baixo.IsPlaying and L.baixo.Volume < 0.005 then L.baixo:Stop() end
end

for _, m in ipairs(AREA:GetChildren()) do entrar(m) end
AREA.ChildAdded:Connect(entrar); AREA.ChildRemoved:Connect(sair)
EVENTO.OnClientEvent:Connect(function(tipo, m, a)
	local L = lobos[m]; if not L then return end
	if tipo == "SaltoPouso" then tocar(L, "pouso", L.root)
	elseif tipo == "InvestidaFim" then if a == "alvo" or a == "obstaculo" then tocar(L, "baque", L.root) end
	elseif tipo == "Esquiva" then tocar(L, "esquiva") end
end)
task.spawn(function()
	local lista = {}
	for _, t in ipairs({S.som, S.solo, {S.agua}}) do for _, d in pairs(t) do for _, n in ipairs(d.ids) do local s = Instance.new("Sound"); s.SoundId = id(n[1]); table.insert(lista, s) end end end   -- so o id em texto falha
	local falhas = 0
	game:GetService("ContentProvider"):PreloadAsync(lista, function(x, estado)
		if estado ~= Enum.AssetFetchStatus.Success then falhas += 1; warn("[LoboSons] nao carregou: " .. tostring(x)) end
	end)
	eu:SetAttribute("LoboSonsCarregados", #lista - falhas)
end)
local alcOutros = 0; for n, d in pairs(S.som) do if n ~= "uivo" then alcOutros = math.max(alcOutros, d.max or 0) end end   -- 24/12 revisao
RS.Heartbeat:Connect(function(dt)
	local c0 = os.clock()
	local cam = workspace.CurrentCamera.CFrame.Position
	for m, L in pairs(lobos) do
		if m.Parent and L.root.Parent then
			local d = (m:GetPivot().Position - cam).Magnitude
			-- 24/12 revisao: longe demais para os outros sons (so o uivo chega): 8 vezes por segundo em vez de todo quadro
			if d <= S.som.uivo.max and (d <= alcOutros or c0 >= (L.longeEm or 0)) then L.longeEm = c0 + 0.12; clipes(L, c0) end
			if d <= alcPassos then passos(L, c0, dt); aguaSom(L, dt) else L.pAnt = nil; L.saltou = nil; if L.agua then L.agua:Destroy(); L.agua = nil; L.onda = 0 end end
		elseif m.Parent and m:FindFirstChild("RootPart") then sair(m); task.defer(entrar, m)      -- 24/12 revisao: o corpo saiu de perto e voltou como peca nova
		end
	end
	custo += os.clock() - c0; quadros += 1
	if quadros >= 120 then eu:SetAttribute("LoboSonsMs", custo / quadros * 1000); custo, quadros = 0, 0 end
end)
