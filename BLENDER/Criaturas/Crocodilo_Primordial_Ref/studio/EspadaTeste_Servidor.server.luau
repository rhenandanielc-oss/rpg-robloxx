-- EspadaTeste_Servidor (ServerScriptService) — 15/12/2026 lote "Jogador fere o crocodilo" [PROVISORIO]
-- Decisao do usuario: espada de TESTE so no place do Crocodilo, ate o jogo ter as armas oficiais. Clique = golpe curto.
-- Tudo no SERVIDOR: Tool.Activated chega aqui; o servidor confere o intervalo e o alcance (raios a partir do peito do
-- personagem, so contra o corpo dos crocodilos) e entrega o golpe pela entrada oficial do crocodilo do mapa
-- (CrocodiloMapa_Mods.<nome>.ReceberGolpe:Fire(dano, ponto, passiva, opcoes)). As armas oficiais usam a mesma entrada.
-- Numeros PROVISORIOS: dano 75 (com Escamas -15% = ~64 de 950 = 15 golpes), alcance 8, intervalo 0,8 s.
-- RETORNO: apagar este script (a espada some dos jogadores no proximo nascimento).
-- 16/12: tambem acerta alvos de teste com a etiqueta AlvoEspadaTeste (Basilisco_Teste do lote "Peles e armaduras").

local Players = game:GetService("Players")
local SS = game:GetService("ServerStorage")

local C = {dano = 75, alcance = 8, intervalo = 0.8, atraso = 0.15}

local function criarEspada()
	local t = Instance.new("Tool"); t.Name = "Espada de Teste"; t.ToolTip = "Espada de teste (provisória)"
	t.CanBeDropped = false; t.RequiresHandle = true
	t.GripPos = Vector3.new(0, -1.6, 0)
	local h = Instance.new("Part"); h.Name = "Handle"; h.Size = Vector3.new(0.25, 4, 0.5)
	h.Material = Enum.Material.Metal; h.Color = Color3.fromRGB(165, 168, 172); h.CanCollide = false; h.Massless = true
	h.Parent = t
	local cabo = Instance.new("Part"); cabo.Name = "Cabo"; cabo.Size = Vector3.new(0.35, 0.9, 0.35)
	cabo.Material = Enum.Material.Wood; cabo.Color = Color3.fromRGB(92, 64, 40); cabo.CanCollide = false; cabo.Massless = true
	cabo.CFrame = h.CFrame * CFrame.new(0, -2.4, 0); cabo.Parent = t
	local w = Instance.new("WeldConstraint"); w.Part0 = h; w.Part1 = cabo; w.Parent = cabo
	return t
end

local function crocodilos()                                     -- {modelo, pasta} dos crocodilos do mapa vivos
	local l = {}
	local mods = SS:FindFirstChild("CrocodiloMapa_Mods")
	if not mods then return l end
	for _, pasta in ipairs(mods:GetChildren()) do
		local raiz = pasta:FindFirstChild("Raiz"); local ev = pasta:FindFirstChild("ReceberGolpe")
		local m = raiz and raiz.Value and raiz.Value:FindFirstChild("Crocodilo_Primordial")
		if m and ev and m:IsDescendantOf(workspace) and not m:GetAttribute("Incapacitado") then table.insert(l, {m = m, ev = ev}) end
	end
	-- 16/12 lote "Peles e armaduras": outros alvos de teste (ex.: Basilisco_Teste) com a etiqueta AlvoEspadaTeste e um
	-- BindableEvent ReceberGolpe proprio. RETORNO: apagar este laco.
	for _, m in ipairs(game:GetService("CollectionService"):GetTagged("AlvoEspadaTeste")) do
		local ev = m:FindFirstChild("ReceberGolpe")
		if ev and m:IsDescendantOf(workspace) and not m:GetAttribute("Incapacitado") then table.insert(l, {m = m, ev = ev}) end
	end
	return l
end

local function golpe(pl, ch)
	local hrp = ch:FindFirstChild("HumanoidRootPart"); local hum = ch:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end
	local lista = crocodilos(); if #lista == 0 then return end
	local inc = {}; local de = {}
	for _, c in ipairs(lista) do table.insert(inc, c.m); de[c.m] = c end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = inc
	local o = hrp.Position + Vector3.new(0, 0.5, 0)
	local base = CFrame.lookAt(o, o + hrp.CFrame.LookVector * Vector3.new(1, 0, 1))
	local melhor
	for _, pitch in ipairs({0, -20, -40, -60}) do               -- leque: na frente e para baixo (crocodilo baixo ou na agua)
		for _, yaw in ipairs({0, -15, 15, -30, 30, -45, 45}) do
			local dir = (base * CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch), 0, 0)).LookVector
			local r = workspace:Raycast(o, dir * C.alcance, rp)
			if r and (not melhor or r.Distance < melhor.Distance) then melhor = r end
		end
	end
	if not melhor then
		pl:SetAttribute("EspadaErros", (pl:GetAttribute("EspadaErros") or 0) + 1)
		return
	end
	local m, c
	for mm, cc in pairs(de) do if melhor.Instance:IsDescendantOf(mm) then m, c = mm, cc end end   -- 16/12: qualquer alvo da lista
	if not c then return end
	local v0 = m:GetAttribute("VidaTeste")
	c.ev:Fire(C.dano, melhor.Position, true, {de = pl.Name, agressor = ch})
	pl:SetAttribute("EspadaAcertos", (pl:GetAttribute("EspadaAcertos") or 0) + 1)
	print(string.format("[EspadaTeste] %s acertou %s a %.1f studs (vida %s -> %s)", pl.Name, m.Parent and m.Parent.Name or "?", melhor.Distance,
		tostring(v0 and math.floor(v0)), tostring(m:GetAttribute("VidaTeste") and math.floor(m:GetAttribute("VidaTeste")))))
end

local function equipar(pl, ch)
	local t = criarEspada()
	local ult = -99
	t.Activated:Connect(function()
		local agora = os.clock()
		if agora - ult < C.intervalo then                       -- clique rapido demais: nao conta
			pl:SetAttribute("EspadaRecusas", (pl:GetAttribute("EspadaRecusas") or 0) + 1); return
		end
		ult = agora
		local anim = Instance.new("StringValue"); anim.Name = "toolanim"; anim.Value = "Slash"; anim.Parent = t   -- Animate padrao: golpe
		task.delay(C.atraso, function() if t.Parent == ch then golpe(pl, ch) end end)
	end)
	t.Parent = pl:WaitForChild("Backpack")
end

local function personagem(pl, ch) task.defer(equipar, pl, ch) end
for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then personagem(pl, pl.Character) end; pl.CharacterAdded:Connect(function(ch) personagem(pl, ch) end) end
Players.PlayerAdded:Connect(function(pl) pl.CharacterAdded:Connect(function(ch) personagem(pl, ch) end) end)
