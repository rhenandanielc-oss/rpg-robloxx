-- NinhoCrocodilo_Servidor (ServerScriptService) - 20/12/2026 lote "Crocodilo completo para o jogo".
-- NINHO e OVO, igual ao do Lobo (decisao do usuario 20/12): ninho guardado, 1 ovo por jogador, volta para ele em 30-60 min, nasce ADULTO.
-- Lugar: peca "NinhoCrocodiloPrimordial" no workspace (a posicao dela) ou, sem ela, um dos marcadores da pasta Ninhos_Elegiveis do
-- Pantano, sorteado entre os que estao em terra firme (o que cair na agua e descartado). Um ninho por servidor.
-- O ovo fica com o jogador (botao "Chocar ovo" na tela) e vai para o Refugio quando o jogo definir J.aoReceberOvo (CrocodiloJogador).
-- Servidor confere tudo: distancia, guarda viva por perto, um ovo por vez, quem ja tem crocodilo. Numeros [PROVISORIO].
-- RETORNO: desligar este Script.
local SS = game:GetService("ServerStorage"); local Rep = game:GetService("ReplicatedStorage"); local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local J = require(SS:WaitForChild("CrocodiloJogador"))
local N = {marcador = "NinhoCrocodiloPrimordial", voltaSeg = {1800, 3600}, guardaRaio = 40, chocarSeg = 10, pegarDist = 10}
local RE = Rep:FindFirstChild("CrocodiloOvo") or Instance.new("RemoteEvent"); RE.Name = "CrocodiloOvo"; RE.Parent = Rep
local XZ = Vector3.new(1, 0, 1)
local function log(f, ...) print("[NinhoCrocodilo] " .. string.format(f, ...)) end
local LAMA, PALHA, CASCA = Color3.fromRGB(62, 50, 34), Color3.fromRGB(112, 98, 56), Color3.fromRGB(206, 198, 168)
local function parte(pai, nome, tam, cf, cor, mat)
	local q = Instance.new("Part"); q.Name = nome; q.Size = tam; q.CFrame = cf; q.Color = cor; q.Material = mat
	q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false; q.Parent = pai; return q
end
local function redondo(p) local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p; return p end
local function ovoParte(pai, nome, cf, k)                       -- ovo de reptil: comprido, deitado, casca creme com manchas de lama
	local o = redondo(parte(pai, nome, Vector3.new(1.35, 2.1, 1.35) * k, cf, CASCA, Enum.Material.Sandstone))
	for i = 1, 14 do                                            -- salpicos pequenos de lama, nada de manchas redondas grandes
		local y = (i / 15 - 0.5) * 1.7; local lado = 0.67 * k * math.sqrt(math.max(0.05, 1 - (y / 1.05) ^ 2)); local t = 0.12 + (i * 7 % 5) * 0.04
		redondo(parte(o, "Salpico", Vector3.new(t * 1.6, t, 0.06) * k, cf * CFrame.Angles(0, i * 2.4, 0) * CFrame.new(0, y * k, -lado), LAMA:Lerp(CASCA, 0.35 + (i % 3) * 0.12), Enum.Material.Sandstone))
	end
	return o
end
local soTer = RaycastParams.new(); soTer.FilterType = Enum.RaycastFilterType.Include; soTer.FilterDescendantsInstances = {workspace.Terrain}
local function chao(p)                                          -- terreno sob o ponto; nil = agua ou vazio
	local r = workspace:Raycast(p + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0), soTer)
	return r and r.Material ~= Enum.Material.Water and r.Position.Y or nil
end
local function chaoTudo(p)                                      -- chao para o ovo do jogador (terreno ou peca solida)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true
	local ex = {workspace:FindFirstChild("Fauna_CrocodiloPrimordial")}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	rp.FilterDescendantsInstances = ex
	local r = workspace:Raycast(p + Vector3.new(0, 4, 0), Vector3.new(0, -30, 0), rp); return r and r.Position.Y or p.Y - 3
end
local function pos(d) return d:IsA("BasePart") and d.Position or d:GetPivot().Position end
local function lugar()
	local l = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") or d:IsA("Model") then
			if d.Name == N.marcador then if d:IsA("BasePart") then d.Transparency = 1; d.CanCollide = false; d.CanQuery = false end
				local p = pos(d); return Vector3.new(p.X, chao(p) or p.Y, p.Z) end
			if d.Parent and d.Parent.Name == "Ninhos_Elegiveis" and d:FindFirstAncestor("Crocodilo_Primordial") then
				local p = pos(d); local y = chao(p); if y then table.insert(l, Vector3.new(p.X, y, p.Z)) end
			end
		end
	end
	local boa = {}                                              -- de preferencia com agua por perto (o crocodilo que guarda vive nela)
	for _, p in ipairs(l) do
		for i = 1, 60 do local a, r = i * 2.4, 15 + i * 1.4; local h = workspace:Raycast(p + Vector3.new(math.cos(a) * r, 40, math.sin(a) * r), Vector3.new(0, -100, 0), soTer)
			if h and h.Material == Enum.Material.Water then table.insert(boa, p); break end end
	end
	if #boa > 0 then l = boa end
	return #l > 0 and l[math.random(#l)] or nil
end
local function guarda(p)
	for _, m in ipairs(CS:GetTagged("CrocodiloPrimordial")) do
		if m:IsDescendantOf(workspace) and (m:GetAttribute("DonoUserId") or 0) == 0 and not m:GetAttribute("Incapacitado") and ((m:GetPivot().Position - p) * XZ).Magnitude <= N.guardaRaio then return m end
	end
end
task.spawn(function()
	local p; for _ = 1, 30 do p = lugar(); if p then break end; task.wait(2) end
	if not p then log("sem marcador de ninho: sem ninho"); return end
	local base = CFrame.new(p); local m = Instance.new("Model"); m.Name = "Ninho_CrocodiloPrimordial"
	local monte = redondo(parte(m, "Monte", Vector3.new(10, 2.6, 10), base, LAMA, Enum.Material.Mud))      -- monte de lama e folhas, como o de um crocodilo de verdade
	parte(m, "Cova", Vector3.new(0.3, 4.6, 4.6), base * CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0, math.rad(90)), PALHA:Lerp(LAMA, 0.45), Enum.Material.Grass).Shape = Enum.PartType.Cylinder
	local rng = Random.new(7)
	for i = 1, 46 do                                           -- juncos e folhas secas deitados em volta da cova
		local a = i / 46 * math.pi * 2 * 3; local r = 2.3 + (i % 3) * 0.75
		local alt = 1.3 * math.sqrt(math.max(0.03, 1 - (r / 5) ^ 2))
		parte(m, "Junco", Vector3.new(0.14, 0.1, rng:NextNumber(1.6, 3)), base * CFrame.Angles(0, a, 0) * CFrame.new(r, alt + 0.06, 0) * CFrame.Angles(rng:NextNumber(-0.15, 0.15), rng:NextNumber(-0.7, 0.7), -r / 5 * 0.6), PALHA:Lerp(LAMA, rng:NextNumber(0, 0.6)), Enum.Material.Wood)
	end
	local ovo = ovoParte(m, "OvoDoNinho", base * CFrame.new(0, 1.75, 0) * CFrame.Angles(math.rad(72), 0, math.rad(12)), 1)
	local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Pegar ovo"; pr.ObjectText = "Ovo de Crocodilo Primordial"
	pr.HoldDuration = 1.5; pr.MaxActivationDistance = N.pegarDist; pr.RequiresLineOfSight = false; pr.Parent = ovo
	m.PrimaryPart = monte; m.Parent = workspace; workspace:SetAttribute("NinhoCrocodiloPos", p)      -- os selvagens do territorio passam a descansar aqui (guarda)
	log("criado em %.0f, %.0f, %.0f", p.X, p.Y, p.Z)
	task.spawn(function()
		while m.Parent do
			local g = guarda(p) ~= nil
			if m:GetAttribute("Guardado") ~= g then m:SetAttribute("Guardado", g); pr.ActionText = g and "O crocodilo protege o ovo" or "Pegar ovo" end
			task.wait(1)
		end
	end)
	pr.Triggered:Connect(function(plr)
		local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); local g = guarda(p)
		local por = g and "guardado por " .. g.Parent.Name or (not hrp or (hrp.Position - ovo.Position).Magnitude > N.pegarDist + 3) and "longe" or J.bloqueioOvo(plr)
		if por then log("%s nao pegou: %s", plr.Name, por); return end
		local volta = os.time() + math.floor(N.voltaSeg[1] + math.random() * (N.voltaSeg[2] - N.voltaSeg[1]))
		if J.receberOvo(plr, volta) then
			log("%s pegou o ovo (o ninho volta para ele em %.0f min)", plr.Name, (volta - os.time()) / 60)
			local al = SS:FindFirstChild("CrocodiloOvoAlarme"); if al and plr.Character then al:Fire(plr.Character, p) end   -- 21/12: os crocodilos perto acordam e perseguem
		end
	end)
end)
-- chocar: o ovo aparece na frente do jogador, treme cada vez mais e racha; nasce o crocodilo adulto. O ovo so e gasto quando nasce.
local chocando = {}
RE.OnServerEvent:Connect(function(plr, acao)
	local uid = plr.UserId; local d = J.dados(uid)
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
	if acao ~= "chocar" or not d or not d.ovo or d.tem or chocando[uid] or not hrp or not hum or hum.Health <= 0 or hum.Sit then return end
	local f = hrp.CFrame.LookVector * XZ; f = f.Magnitude > 0.05 and f.Unit or Vector3.zAxis; local p = hrp.Position + f * 10
	-- 22/12 lote "Acertos do Crocodilo": na beira do ninho o ponto a frente caia no barranco e o filhote nascia empinado.
	-- Procura, a 10 studs do jogador (frente primeiro, depois os lados), o chao mais plano fora da agua. RETORNO: apagar o bloco.
	-- 22/12 lote "Acertos finos": o filhote (~10 studs de comprimento) nao nasce em cima do ninho nem de outro objeto:
	-- so vale ponto com a caixa do corpo livre (fora terreno e personagens); 10 studs primeiro, depois 14. RETORNO: tirar livre() e o laco de distancia.
	local function livre(q)
		local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.RespectCanCollide = true
		local ex = {workspace.Terrain}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
		op.FilterDescendantsInstances = ex
		for _, n in ipairs(workspace:GetChildren()) do                -- o ninho e decoracao sem colisao/consulta: longe da borda dele pela metade do corpo
			if n:IsA("Model") and n.Name == "Ninho_CrocodiloPrimordial" then
				local cn, sz = n:GetBoundingBox(); if ((q - cn.Position) * XZ).Magnitude < math.max(sz.X, sz.Z) / 2 + 5 then return false end
			end
		end
		return #workspace:GetPartBoundsInBox(CFrame.new(q.X, chaoTudo(q) + 1.8, q.Z), Vector3.new(10, 2.8, 10), op) == 0
	end
	do local melhor, mInc
		for i = 0, 15 do
			local ang = (i % 8 % 2 == 0 and 1 or -1) * math.ceil(i % 8 / 2) * math.rad(45)
			local q = hrp.Position + CFrame.Angles(0, ang, 0):VectorToWorldSpace(f) * (i < 8 and 10 or 14)
			local sq = workspace:Raycast(q + Vector3.new(0, 20, 0), Vector3.new(0, -60, 0), soTer)
			if not (sq and sq.Material == Enum.Material.Water) and livre(q) then
				local hs = {chaoTudo(q + Vector3.new(2.5, 0, 0)), chaoTudo(q - Vector3.new(2.5, 0, 0)), chaoTudo(q + Vector3.new(0, 0, 2.5)), chaoTudo(q - Vector3.new(0, 0, 2.5))}
				local inc = math.max(math.abs(hs[1] - hs[2]), math.abs(hs[3] - hs[4])) / 5
				if not mInc or inc < mInc - 0.02 then melhor, mInc = q, inc end
				if inc <= math.tan(math.rad(10)) then break end
			end
		end
		if melhor then p = melhor end
	end
	local s = workspace:Raycast(p + Vector3.new(0, 20, 0), Vector3.new(0, -60, 0), soTer)
	if s and s.Material == Enum.Material.Water then RE:FireClient(plr, "agua"); return end      -- choca em terra
	chocando[uid] = true; plr:SetAttribute("OvoCrocodilo", nil); plr:SetAttribute("OvoCrocodiloAte", workspace:GetServerTimeNow() + N.chocarSeg)
	local y = chaoTudo(p); local cf = CFrame.lookAt(Vector3.new(p.X, y + 1.1, p.Z), Vector3.new(hrp.Position.X, y + 1.1, hrp.Position.Z))
	local m = Instance.new("Model"); m.Name = "OvoCrocodiloChocando_" .. uid; m.PrimaryPart = ovoParte(m, "Ovo", cf * CFrame.Angles(math.rad(76), 0, 0), 1.6); m.Parent = workspace
	local pv = m:GetPivot(); local t0 = os.clock()
	while os.clock() - t0 < N.chocarSeg and plr.Parent == Players do
		local k = (os.clock() - t0) / N.chocarSeg
		m:PivotTo(pv * CFrame.Angles(0, math.sin(os.clock() * (10 + 20 * k)) * math.rad(3 + 14 * k), 0)); task.wait(0.05)
	end
	m:Destroy(); chocando[uid] = nil
	if plr.Parent ~= Players then return end                    -- saiu no meio: o ovo continua nos dados dele
	plr:SetAttribute("OvoCrocodiloAte", nil)
	if not (hrp.Parent and hum.Health > 0) then plr:SetAttribute("OvoCrocodilo", true); return end
	for i = 1, 8 do                                             -- a casca cai em pedacos
		local a = cf * CFrame.Angles(0, i / 8 * math.pi * 2, 0)
		local q = parte(workspace, "Casca", Vector3.new(0.8, 0.55, 0.14), a * CFrame.new(0, (i % 3) * 0.4, -0.9), CASCA, Enum.Material.Sandstone)
		q.Anchored = false; q.CanCollide = true; q.AssemblyLinearVelocity = a.LookVector * 9 + Vector3.new(0, 13, 0); game:GetService("Debris"):AddItem(q, 3)
	end
	local olha = (hrp.Position - cf.Position) * XZ; local g = Vector3.new(cf.X, y, cf.Z)
	J.nascer(plr, CFrame.lookAt(g, g + (olha.Magnitude > 0.1 and olha.Unit:Cross(Vector3.yAxis) or Vector3.zAxis)))   -- de lado para o dono: nao nasce em cima dele
	log("nasceu o crocodilo de %s", plr.Name)
end)
