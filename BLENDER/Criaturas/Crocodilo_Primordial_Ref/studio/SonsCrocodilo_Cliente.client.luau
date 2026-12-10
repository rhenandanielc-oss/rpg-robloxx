-- SonsCrocodilo_Cliente (LocalScript em StarterPlayer.StarterPlayerScripts) - sons do Crocodilo Primordial (10/12/2026, lote "Sons e acertos").
-- Biblioteca e ajustes: ReplicatedStorage.CrocodiloSons.SonsCrocodilo. Cada jogador le as animacoes que ja chegam a ele, as patas, a
-- agua e a vida dos bonecos na tela dele, e toca o som em 3D no crocodilo. Nada passa pelo servidor nem muda regra.
-- Teste: workspace:SetAttribute("CrocSonsDebug", true) grava CrocSonsLog no jogador. RETORNO: apagar este script e a pasta CrocodiloSons.
local RS = game:GetService("RunService"); local Tw = game:GetService("TweenService"); local Debris = game:GetService("Debris")
local S = require(game:GetService("ReplicatedStorage"):WaitForChild("CrocodiloSons"):WaitForChild("SonsCrocodilo"))
if not S.ligado then return end
local TESTE = workspace:WaitForChild("Teste_Crocodilo")
local eu = game:GetService("Players").LocalPlayer
local rng = Random.new()
local function id(n) return "rbxassetid://" .. n end
local function grupoNovo(nome, vol)
	local g = Instance.new("SoundGroup"); g.Name = nome; g.Volume = vol; g.Parent = game:GetService("SoundService"); return g
end
local normal, fundo = grupoNovo("Crocodilo", S.volume), grupoNovo("CrocodiloSubmerso", S.volume * S.abafado.volume)
do local q = Instance.new("EqualizerSoundEffect"); q.HighGain = S.abafado.agudo; q.MidGain = S.abafado.medio; q.LowGain = S.abafado.grave; q.Parent = fundo end

local linhas, custo, quadros = {}, 0, 0
local C                                                      -- o crocodilo atual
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
	local w = Tw:Create(s, TweenInfo.new(t or 0.2), {Volume = 0}); w.Completed:Connect(function() s:Destroy() end); w:Play()
end
local function tocar(nome, pai, forca)
	local d = S.som[nome]; local agora = os.clock()
	if not d or not pai or not pai.Parent then return end
	local onde = pai:IsA("Bone") and pai.WorldPosition or pai.Position
	if (onde - workspace.CurrentCamera.CFrame.Position).Magnitude > d.max then return end
	if d.cada and agora - (ultimo[nome] or -99) < d.cada then return end
	ultimo[nome] = agora
	if d.canal and C and C.voz then sumir(C.voz, 0.15) end
	local i = rng:NextInteger(1, #d.ids)
	if #d.ids > 2 and d.antes == i then i = i % #d.ids + 1 end; d.antes = i                  -- nao repete o mesmo em seguida
	local x = d.ids[i]
	local s = Instance.new("Sound"); s.Name = "Croc_" .. nome; s.SoundId = id(x[1]); s.TimePosition = x[2]
	local vol = d.vol * math.clamp(S.altura / x[3], 0.2, d.ganho or S.ganhoMax) * (forca or 1)
	s.PlaybackSpeed = (d.tom or 1) * (1 + rng:NextNumber(-1, 1) * (d.varia or 0))
	s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = d.min; s.RollOffMaxDistance = d.max
	s.SoundGroup = abafado and fundo or normal
	if d.abafa then local q = Instance.new("EqualizerSoundEffect"); q.HighGain = d.abafa; q.MidGain = d.medio or 0; q.LowGain = 0; q.Parent = s end
	s.Volume = d.entra and 0 or vol; s.Parent = pai
	if d.entra then Tw:Create(s, TweenInfo.new(d.entra), {Volume = vol}):Play() end
	if d.canal and C then C.voz = s end
	vivos[s] = true; s.Destroying:Once(function() vivos[s] = nil end)
	s.Ended:Once(function() if not s:GetAttribute("Sai") then s:Destroy() end end)
	s:Play(); registra(nome, abafado and "(submerso)" or "")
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
		local L = {m = m, an = an, cab = cab, meio = m:FindFirstChild("Coluna1", true) or cab, cauda = m:FindFirstChild("Cauda6", true) or cab,
			vistos = {}, patas = {}, respiraT = 0, aguaT = 0, v = 0, prof = 0, calmaAte = os.clock() + 2}
		for _, n in ipairs(PATAS) do
			local b = m:FindFirstChild(n, true)
			if b and b:IsA("Bone") then
				local cf, x = CFrame.new(), b
				while x:IsA("Bone") do cf = x.CFrame * cf; x = x.Parent end
				table.insert(L.patas, {b = b, h0 = m:GetPivot():PointToObjectSpace((x.CFrame * cf).Position).Y, no = false})
			end
		end
		C = L
	end)
end
local function sair(m) if C and C.m == m then if C.voz then C.voz:Destroy() end; C = nil end end

-- som de clipe: "agua:x" / "seco:x" escolhem pelo que ha embaixo
local DE_ONDE = {esguicho = "meio", caudaTerra = "cauda", pouso = "meio", pousoLeve = "meio", mergulha = "meio", saiAgua = "meio", entraAgua = "meio",
	bolhas = "cab", treme = "meio", sela = "meio", arrasta = "meio", bracada = "cauda"}
local function tocarDoClipe(L, nome, clipe)
	local onde, x = nome:match("^(%a+):(%a+)$")
	if onde then
		local molhado = L.sup ~= nil and L.prof > 0.8
		if (onde == "agua") ~= molhado then return end
		nome = x
	end
	if nome == "rosna" then                                  -- so com presa na boca
		local preso = false
		for _, a in ipairs(TESTE.Arena:GetChildren()) do if a:GetAttribute("Agarrado") then preso = true end end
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
		if c.em ~= agora then L.vistos[f] = nil; if not c.fim then for _, s in ipairs(c.sons) do sumir(s, 0.3) end end end   -- gesto interrompido: a voz para junto
	end
	if parado > 0.8 and not acao and not L.funda and L.v < 0.3 then
		if L.respiraT == 0 then L.respiraT = agora + 2 elseif agora >= L.respiraT then L.respiraT = agora + S.respiraCada + rng:NextNumber(0, 1.5); tocar("respira", L.cab) end
	else L.respiraT = 0 end
end

-- solo embaixo da pata (pisada): "agua" ou um dos S.material; ignora o crocodilo, os bonecos e os jogadores
local chao, chaoT = RaycastParams.new(), 0; chao.FilterType = Enum.RaycastFilterType.Exclude; chao.IgnoreWater = true; chao.RespectCanCollide = true
local function soloDe(L, b, agora)
	if agora - chaoT > 1 then
		chaoT = agora
		local fora = {L.m, TESTE:FindFirstChild("Arena"), workspace.CurrentCamera}
		for _, j in ipairs(game:GetService("Players"):GetPlayers()) do if j.Character then table.insert(fora, j.Character) end end
		chao.FilterDescendantsInstances = fora
	end
	local p = b.TransformedWorldCFrame.Position
	if L.prof > 0.8 then return "agua" end
	local _, fundo = agua(p); if fundo > 0.3 then return "agua" end
	local h = workspace:Raycast(p + Vector3.new(0, 3, 0), Vector3.new(0, -9, 0), chao)
	if not h then return S.soloPadrao end
	local n = h.Material.Name
	return h.Instance:IsA("Terrain") and S.materialTerreno[n] or S.material[n] or S.soloPadrao
end

local function corpo(L, agora, dt)
	local piv = L.m:GetPivot()
	local v = L.pAnt and dt > 0 and ((piv.Position - L.pAnt) * Vector3.new(1, 0, 1)).Magnitude / dt or 0
	L.pAnt = piv.Position; L.v += ((v < 60 and v or 0) - L.v) * math.min(1, dt * 8)
	local lk = piv.LookVector; local g = L.lk and dt > 0 and math.deg(math.acos(math.clamp(lk:Dot(L.lk), -1, 1))) / dt or 0
	L.lk = lk; L.giro = (L.giro or 0) + ((g < 400 and g or 0) - (L.giro or 0)) * math.min(1, dt * 8)
	if agora >= L.aguaT then
		L.aguaT = agora + 0.12
		local s, p = agua(piv.Position); if s and piv.Position.Y - s > 5 then s, p = nil, 0 end   -- no ar, acima da agua
		L.sup, L.prof = s, p
		local funda = s ~= nil and p >= (L.funda and S.funda - 0.6 or S.funda)
		if funda ~= L.funda then
			if L.funda ~= nil and agora > L.calmaAte and not L.m:GetAttribute("NoAr") then tocar(funda and "entraAgua" or "saiAgua", L.meio) end
			L.funda = funda
		end
	end
	local sub = L.m:GetAttribute("Submerso") == true
	if L.sub ~= nil and sub ~= L.sub and not sub and not L.m:GetAttribute("NoAr") then tocar("saiAgua", L.meio, 0.7) end
	L.sub = sub
	-- bracadas (a espreita parada e silenciosa)
	if L.funda and not L.m:GetAttribute("NoAr") and L.v > 1.2 then
		L.braca = (L.braca or 0) + dt * math.clamp(L.v / 7, 0.5, 1.3)
		if L.braca >= S.bracadaCada then L.braca = 0; tocar("bracada", L.cauda, math.clamp(L.v / 7, 0.4, 1)) end
	else L.braca = S.bracadaCada * 0.6 end
	-- patas
	local anda = not L.funda and not L.m:GetAttribute("NoAr") and (L.v > 0.25 or L.giro > 4)   -- so quando ele anda ou vira de verdade
	for _, p in ipairs(L.patas) do
		local h = piv:PointToObjectSpace(p.b.TransformedWorldCFrame.Position).Y - p.h0
		if h > S.pataSobe then p.no = true
		elseif p.no and h < S.pataBate then
			p.no = false
			if anda and agora - (p.ult or 0) >= S.passoMin then
				p.ult = agora
				local f = 0.5 + 0.5 * math.clamp(L.v / 9, 0, 1)                    -- andar baixinho, corrida mais forte
				local solo = soloDe(L, p.b, agora)
				if solo == "agua" then tocar("passoAgua", p.b, f) else tocar("passo", p.b, f * (S.pesoSolo[solo] or 1)); tocar("solo_" .. solo, p.b, f) end
			end
		end
	end
end

-- ---- acertou: o boneco perdeu vida (o golpe que erra so tem o estalo)
local function boneco(a)
	local h = a:FindFirstChildOfClass("Humanoid") or a:WaitForChild("Humanoid", 5); if not h then return end
	local antes = h.Health
	h.HealthChanged:Connect(function(v)
		local perdeu = antes - v; antes = v
		if perdeu < 3 or not C then return end
		local r = a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart or a:FindFirstChildWhichIsA("BasePart")
		if not r or (r.Position - C.m:GetPivot().Position).Magnitude > 45 then return end
		task.defer(function()
			local p = a:GetAttribute("UltimoDanoPoder") or ""
			tocar(p:find("Cauda") and "baque" or "carne", r)
		end)
	end)
end
task.spawn(function()
	local arena = TESTE:WaitForChild("Arena")
	for _, a in ipairs(arena:GetChildren()) do if a:IsA("Model") then task.spawn(boneco, a) end end
	arena.ChildAdded:Connect(function(a) if a:IsA("Model") then boneco(a) end end)
end)

for _, m in ipairs(TESTE:GetChildren()) do entrar(m) end
TESTE.ChildAdded:Connect(entrar); TESTE.ChildRemoved:Connect(sair)
task.spawn(function()
	local lista = {}
	for _, d in pairs(S.som) do for _, n in ipairs(d.ids) do local s = Instance.new("Sound"); s.SoundId = id(n[1]); table.insert(lista, s) end end
	local falhas = 0
	game:GetService("ContentProvider"):PreloadAsync(lista, function(x, estado)
		if estado ~= Enum.AssetFetchStatus.Success then falhas += 1; warn("[SonsCrocodilo] nao carregou: " .. tostring(x)) end
	end)
	eu:SetAttribute("CrocSonsCarregados", (#lista - falhas) .. "/" .. #lista)
end)

local camT, camAgua = 0, false
RS.Heartbeat:Connect(function(dt)
	local L = C; if not L or not L.m.Parent or not L.cab.Parent then return end
	local c0 = os.clock()
	local d = (L.m:GetPivot().Position - workspace.CurrentCamera.CFrame.Position).Magnitude
	if d <= S.som.bramido.max then
		if c0 >= camT then camT = c0 + 0.2; camAgua = cameraNaAgua() end
		local ab = camAgua or L.m:GetAttribute("Submerso") == true
		if ab ~= abafado then abafado = ab; for s in pairs(vivos) do s.SoundGroup = ab and fundo or normal end end
		clipes(L, c0)
		if d <= S.alcancePassos then corpo(L, c0, dt) else L.pAnt = nil end
	end
	custo += os.clock() - c0; quadros += 1
	if quadros >= 120 then eu:SetAttribute("CrocSonsMs", custo / quadros * 1000); custo, quadros = 0, 0 end
end)
