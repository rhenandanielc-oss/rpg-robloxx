-- NinhoCrocodilo_Servidor (ServerScriptService) - 20/12/2026 lote "Crocodilo completo para o jogo".
-- NINHO e OVO, igual ao do Lobo (decisao do usuario 20/12): ninho guardado, 1 ovo por jogador, volta para ele em 30-60 min, nasce ADULTO.
-- Lugar: peca "NinhoCrocodiloPrimordial" no workspace (a posicao dela) ou, sem ela, um dos marcadores da pasta Ninhos_Elegiveis do
-- Pantano, sorteado entre os que estao em terra firme (o que cair na agua e descartado). Um ninho por servidor.
-- 26/12 lote "Ninhos dificeis": o ovo vai nas costas; quem cai antes de se afastar N.salvoDist studs perde o ovo.
-- Ele so choca no ninho de lama do Refugio, que aparece quando a regiao do Pantano abre (historia do Pantano terminada). O antigo botao "Chocar" saiu.
-- Servidor confere tudo: distancia, guarda viva por perto, um ovo por vez, quem ja tem crocodilo. Numeros [PROVISORIO].
-- RETORNO: desligar este Script.
local SS = game:GetService("ServerStorage"); local Rep = game:GetService("ReplicatedStorage"); local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local J = require(SS:WaitForChild("CrocodiloJogador"))
local N = {marcador = "NinhoCrocodiloPrimordial", voltaSeg = {1800, 3600}, guardaRaio = 45, pegarDist = 10, pegarSeg = 3, salvoDist = 270, chocarSeg = 600}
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
	local o = redondo(parte(pai, nome, Vector3.new(1.35, 2.1, 1.35) * k, cf, CASCA, Enum.Material.SmoothPlastic))
	for i = 1, 14 do                                            -- salpicos pequenos de lama, nada de manchas redondas grandes
		local y = (i / 15 - 0.5) * 1.7; local lado = 0.67 * k * math.sqrt(math.max(0.05, 1 - (y / 1.05) ^ 2)); local t = 0.12 + (i * 7 % 5) * 0.04
		redondo(parte(o, "Salpico", Vector3.new(t * 1.6, t, 0.06) * k, cf * CFrame.Angles(0, i * 2.4, 0) * CFrame.new(0, y * k, -lado), LAMA:Lerp(CASCA, 0.35 + (i % 3) * 0.12), Enum.Material.SmoothPlastic))
	end
	return o
end
local fuga = {}                                                 -- [uid] = fugindo com o ovo (ainda nao e dele)
local function costas(plr)                                      -- o ovo vai preso as costas
	local ch = plr.Character; if not ch then return end; local v = ch:FindFirstChild("OvoCrocNasCostas"); if v then v:Destroy() end
	local t = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"); if not (t and plr:GetAttribute("OvoCrocodilo")) then return end
	local o = ovoParte(ch, "OvoCrocNasCostas", CFrame.new(t.Position), 1.05)
	for _, x in ipairs({o, table.unpack(o:GetChildren())}) do if x:IsA("BasePart") then x.Massless = true; if x ~= o then local w = Instance.new("WeldConstraint"); w.Part0 = o; w.Part1 = x; w.Parent = x end end end
	local w = Instance.new("Weld"); w.Part0 = t; w.Part1 = o; w.C0 = CFrame.new(0, 0, 1.25) * CFrame.Angles(math.rad(-8), 0, math.rad(20)); w.Parent = o
	for _, x in ipairs({o, table.unpack(o:GetChildren())}) do if x:IsA("BasePart") then x.Anchored = false end end
end
local function ligarCostas(plr)
	plr.CharacterAdded:Connect(function(ch) ch:WaitForChild("UpperTorso", 10); task.wait(0.5); costas(plr) end)
	plr:GetAttributeChangedSignal("OvoCrocodilo"):Connect(function() costas(plr) end); costas(plr)
end
Players.PlayerAdded:Connect(ligarCostas); for _, pl in ipairs(Players:GetPlayers()) do task.spawn(ligarCostas, pl) end
local soTer = RaycastParams.new(); soTer.FilterType = Enum.RaycastFilterType.Include; soTer.FilterDescendantsInstances = {workspace.Terrain}
local function chao(p)                                          -- terreno sob o ponto; nil = agua ou vazio
	local r = workspace:Raycast(p + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0), soTer)
	return r and r.Material ~= Enum.Material.Water and r.Position.Y or nil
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
local Bi                                                        -- 26/12: Refugio_Biomas: o Pantano do Refugio, o ninho de lama e o ovo que choca
local function biomas() if not Bi then Bi = require(game:GetService("ServerScriptService"):WaitForChild("Refugio_Biomas")) end; return Bi end
task.spawn(function()
	local p; for _ = 1, 30 do p = lugar(); if p then break end; task.wait(2) end
	if not p then log("sem marcador de ninho: sem ninho"); return end
	local B = biomas(); local m, c = B.Ninhos.lama(workspace, p); m.Name = "Ninho_CrocodiloPrimordial"      -- 26/12: monte de lama no proprio terreno, coroa de juncos e o ovo do Refugio
	local ovo = B.Ovo.parado(m, "OvoDoNinho", c, "crocodilo", 1.1)
	local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Pegar ovo"; pr.ObjectText = "Ovo de Crocodilo Primordial"
	pr.HoldDuration = N.pegarSeg; pr.MaxActivationDistance = N.pegarDist; pr.RequiresLineOfSight = false; pr.Parent = ovo
	workspace:SetAttribute("NinhoCrocodiloPos", p)      -- os selvagens do territorio passam a descansar aqui (guarda)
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
		local uid = plr.UserId; if fuga[uid] then return end
		local volta = os.time() + math.floor(N.voltaSeg[1] + math.random() * (N.voltaSeg[2] - N.voltaSeg[1])); fuga[uid] = {volta = volta}
		plr:SetAttribute("NinhoCrocodiloVolta", volta); plr:SetAttribute("OvoCrocodilo", true); plr:SetAttribute("OvoFugaCroc", true); costas(plr)      -- em fuga o Refugio nao abre
		log("%s pegou o ovo", plr.Name); RE:FireClient(plr, "aviso", "Fuja com o ovo!")
		local al = SS:FindFirstChild("CrocodiloOvoAlarme"); if al then al:Fire(plr.Character, p) end   -- 21/12: os crocodilos perto acordam e perseguem
		task.spawn(function()
			local ch = plr.Character; local hum = ch and ch:FindFirstChildOfClass("Humanoid"); local r = ch and ch:FindFirstChild("HumanoidRootPart"); local ok = false
			while plr.Parent == Players and hum and r and r.Parent and hum.Health > 0 do
				if ((r.Position - p) * XZ).Magnitude > N.salvoDist then ok = true; break end; task.wait(0.25)
			end
			fuga[uid] = nil; plr:SetAttribute("OvoFugaCroc", nil)
			if ok and J.receberOvo(plr, volta) then log("%s escapou com o ovo (o ninho volta para ele em %.0f min)", plr.Name, (volta - os.time()) / 60)
				if not plr:GetAttribute("Regiao_pantano") then RE:FireClient(plr, "aviso", "Este ovo só choca no Pântano do seu Refúgio") end
			else local d = J.dados(uid); plr:SetAttribute("OvoCrocodilo", nil); plr:SetAttribute("NinhoCrocodiloVolta", d and d.ninhoVolta or 0); costas(plr); log("%s caiu na fuga: o ovo voltou para o ninho", plr.Name) end
		end)
	end)
end)
-- ------------------------------------------------------------ 26/12: o ninho de lama no Refugio de cada jogador (so com o Pantano aberto)
local areas = {}                                                -- [uid] = {R, m, centro, ovo}
local function atualizar(uid)
	local a = areas[uid]; if not a or not a.m.Parent then return end
	local d = J.dados(uid); local plr = Players:GetPlayerByUserId(uid); if not (d and plr) then return end
	a.colocar.Enabled = d.ovo and not d.ovoFim and true or false
	if d.ovo and d.ovoFim then
		if not a.ovo then a.ovo = biomas().Ovo.novo(a.m, a.centro, "crocodilo", uid, 0.6) end; Bi.Ovo.tempo(a.ovo, d.ovoFim, N.chocarSeg)
	elseif a.ovo and not a.nascendo then a.ovo:Destroy(); a.ovo = nil end
end
local function montarRefugio(R)
	local uid = tonumber(R.Name:match("^Refugio_(%d+)$")); local plr = uid and Players:GetPlayerByUserId(uid); if not plr then return end
	local B = biomas(); local p; repeat task.wait(1); p = B.lugar(R, "pantano") until p or not R.Parent or not plr.Parent      -- so na regiao do Pantano, depois de aberta
	if not p or R:FindFirstChild("NinhoDoCrocodilo") then return end
	local m, c = B.Ninhos.lama(R, p); m.Name = "NinhoDoCrocodilo"; if B.recem(R, "pantano") then B.Ninhos.crescer(m) end
	local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Colocar o ovo"; pr.ObjectText = "Ninho de crocodilo"; pr.HoldDuration = 1; pr.MaxActivationDistance = 14; pr.RequiresLineOfSight = false; pr.Enabled = false; pr.Parent = m.PrimaryPart
	areas[uid] = {R = R, m = m, centro = c, colocar = pr}; m.Parent = R
	pr.Triggered:Connect(function(p2)
		local d = J.dados(uid); if p2 ~= plr or not d or not d.ovo or d.ovoFim or d.tem then return end
		d.ovoFim = os.time() + N.chocarSeg; plr:SetAttribute("OvoCrocodilo", nil); plr:SetAttribute("OvoCrocodiloFim", d.ovoFim); J.mudou(uid); atualizar(uid); log("%s colocou o ovo no Refugio", plr.Name)
	end)
	atualizar(uid)
end
local function nascerNoNinho(uid, a, plr, hrp)
	a.nascendo = true; local o = a.ovo
	biomas().Ovo.nascer(o, function()                              -- a casca abre e o filhote ja esta deitado dentro dela, virado para o dono
		if not hrp.Parent then return end; local dir = (hrp.Position - a.centro) * XZ; dir = dir.Magnitude > 0.1 and dir.Unit or Vector3.zAxis
		J.nascer(plr, CFrame.lookAt(a.centro, a.centro + dir)); log("nasceu no Refugio o crocodilo de %s", plr.Name)
	end)
	a.ovo = nil; a.nascendo = nil; atualizar(uid)
end
task.spawn(function()
	local pasta = workspace:WaitForChild("Refugios", 600); if not pasta then return end
	pasta.ChildAdded:Connect(function(R) task.spawn(montarRefugio, R) end); for _, R in ipairs(pasta:GetChildren()) do task.spawn(montarRefugio, R) end
	while true do
		task.wait(1)
		for uid, a in pairs(areas) do
			if not a.m.Parent then areas[uid] = nil
			elseif not a.nascendo then
				atualizar(uid); local d = J.dados(uid); local plr = Players:GetPlayerByUserId(uid); local hrp = plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if a.ovo and d and d.ovoFim and os.time() >= d.ovoFim and hrp and (hrp.Position - a.centro).Magnitude < 45 then task.spawn(nascerNoNinho, uid, a, plr, hrp) end
			end
		end
	end
end)
-- ------------------------------------------------------------ teste (so no Studio): estado, limpar, ovo pronto
if game:GetService("RunService"):IsStudio() then
	local bf = SS:FindFirstChild("NinhoCroc_Teste") or Instance.new("BindableFunction"); bf.Name = "NinhoCroc_Teste"; bf.Parent = SS
	bf.OnInvoke = function(cmd, plr, x)
		local uid = plr.UserId; local d = J.dados(uid); if not d then return "sem dados" end
		if cmd == "limpar" then if J.tirar then J.tirar(uid) end; d.tem = false; d.ovo = false; d.ovoFim = nil; d.ninhoVolta = 0; d.cresc = nil; fuga[uid] = nil; plr:SetAttribute("OvoCrocodilo", nil); plr:SetAttribute("OvoCrocodiloFim", nil); plr:SetAttribute("NinhoCrocodiloVolta", 0); J.mudou(uid); atualizar(uid)
		elseif cmd == "dar" then if not d.tem then J.nascer(plr) end; return tostring(J.porIdade(uid, x or "Adulto"))
		elseif cmd == "ovo" then d.ovo = true; d.ovoFim = nil; plr:SetAttribute("OvoCrocodilo", true); J.mudou(uid); atualizar(uid)
		elseif cmd == "fim" then d.ovoFim = os.time() + (x or 5); plr:SetAttribute("OvoCrocodiloFim", d.ovoFim); J.mudou(uid); atualizar(uid) end
		return string.format("tem=%s ovo=%s fim=%s volta=%d fugindo=%s ninhoRefugio=%s", tostring(d.tem), tostring(d.ovo), tostring(d.ovoFim and d.ovoFim - os.time()), (d.ninhoVolta or 0) - os.time(), tostring(fuga[uid] ~= nil), areas[uid] and tostring(areas[uid].centro) or "nao")
	end
end
