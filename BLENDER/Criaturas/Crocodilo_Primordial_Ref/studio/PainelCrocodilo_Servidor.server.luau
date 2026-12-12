-- 20/11 PAINEL DE TESTE do Crocodilo Primordial (usuario: "libere tudo, quero testar os poderes e a montaria, e deixe
-- uma criatura viva"). SO PARA O PLACE DE TESTE. O cliente so PEDE; o servidor valida (acao conhecida, recarga curta,
-- crocodilo sem cavaleiro) e chama o piloto PoderesTeste (mesma instancia do modulo que a montaria usa).
-- Cria tambem a Presa_Viva: criatura de teste que anda sozinha pela arena e renasce 6 s depois de morrer.
local SS, RepS, Players, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("Players"), game:GetService("RunService")
local M = require(SS:WaitForChild("Crocodilo_Piloto"):WaitForChild("PoderesTeste"))
local pasta = workspace:WaitForChild("Teste_Crocodilo")
local arena = pasta:WaitForChild("Arena")
local modelo = pasta:WaitForChild("Crocodilo_Primordial")
local MOLDE_CROC = modelo:Clone()                            -- 27/11 robustez: copia limpa para o teste "crocodilo novo" (sem reiniciar)
-- 07/12 P1 (usuario: "faltou arrumar a montaria"): a sela e um Model separado soldado ao corpo; o "crocodilo novo" nao a
-- trazia (a velha caia junto com o corpo removido). Guarda a sela e a posicao dela no corpo e recoloca a cada crocodilo novo.
local selaIni = pasta:FindFirstChild("Crocodilo_Sela")
local MOLDE_SELA = selaIni and selaIni:Clone()
local selaParte = selaIni and selaIni:FindFirstChildWhichIsA("BasePart")
local SELA_REL = selaParte and modelo.PrimaryPart and modelo.PrimaryPart.CFrame:ToObjectSpace(selaParte.CFrame)
local function selaNoCroc(n)
	if not (MOLDE_SELA and SELA_REL and n.PrimaryPart) then return "sem molde da sela" end
	local velha = pasta:FindFirstChild("Crocodilo_Sela"); if velha then velha:Destroy() end
	local s = MOLDE_SELA:Clone(); local p = s:FindFirstChildWhichIsA("BasePart")
	for _, d in ipairs(s:GetDescendants()) do if d:IsA("WeldConstraint") or d:IsA("JointInstance") then d:Destroy() end end
	p.CFrame = n.PrimaryPart.CFrame * SELA_REL
	local w = Instance.new("WeldConstraint"); w.Part0 = n.PrimaryPart; w.Part1 = p; w.Parent = p
	s.Parent = pasta
	return "sela recolocada"
end

local ev = RepS:FindFirstChild("PainelCrocodilo") or Instance.new("RemoteEvent")
ev.Name = "PainelCrocodilo"; ev.Parent = RepS
local function avisar(plr, t) ev:FireClient(plr, "msg", t); print("[PainelCrocodilo] " .. plr.Name .. ": " .. t) end

-- ===================================================================== Presa viva
local AREA, RAIO = Vector3.new(-338, 0, -236), 9           -- 26/11: terra firme a oeste da prainha (o crocodilo comeca em z -250; antes a presa andava para dentro dele)
local function chao(p)                                     -- altura do chao (terreno/placa) ignorando agua e criaturas
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {workspace.Terrain, workspace:FindFirstChild("Baseplate")}; rp.IgnoreWater = true
	local r = workspace:Raycast(Vector3.new(p.X, p.Y + 60, p.Z), Vector3.new(0, -120, 0), rp); return r and r.Position.Y or 0
end
local BLOQ = {"Agarrado", "Caido", "Derrubado", "Incapacitado"}
local presa
local function pontoAleatorio()
	local a, r = math.random() * math.pi * 2, math.sqrt(math.random()) * RAIO
	local p = AREA + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r); return Vector3.new(p.X, chao(p), p.Z)
end
local function parte(m, nome, tam, cor, cf, hrp)
	local p = Instance.new("Part"); p.Name = nome; p.Size = tam; p.Color = cor; p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false; p.Massless = true; p.CFrame = hrp.CFrame * cf; p.Parent = m
	local w = Instance.new("WeldConstraint"); w.Part0 = hrp; w.Part1 = p; w.Parent = p
	return p
end
local function criarPresa()
	local m = Instance.new("Model"); m.Name = "Presa_Viva"
	local pos = pontoAleatorio()
	local hrp = Instance.new("Part"); hrp.Name = "HumanoidRootPart"; hrp.Size = Vector3.new(2, 2, 3); hrp.Transparency = 1
	hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2.5, 0)); hrp.Parent = m; m.PrimaryPart = hrp
	local marrom = Color3.fromRGB(122, 92, 62)
	parte(m, "Corpo", Vector3.new(2.2, 1.9, 3.6), marrom, CFrame.new(0, 0.2, 0), hrp)
	parte(m, "Head", Vector3.new(1.4, 1.3, 1.5), marrom, CFrame.new(0, 0.7, -2.2), hrp)
	for i, xz in ipairs({{-0.7, -1.2}, {0.7, -1.2}, {-0.7, 1.2}, {0.7, 1.2}}) do
		parte(m, "Pata" .. i, Vector3.new(0.5, 1.2, 0.5), Color3.fromRGB(90, 68, 46), CFrame.new(xz[1], -1.1, xz[2]), hrp)
	end
	local h = Instance.new("Humanoid"); h.RigType = Enum.HumanoidRigType.R15; h.HipHeight = 1.7; h.WalkSpeed = 8
	h.BreakJointsOnDeath = false; h.MaxHealth = 100; h.Health = 100
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer; h.Parent = m
	m:SetAttribute("BonecoTeste", true); m:SetAttribute("PosicaoInicial", pos)
	m.Parent = arena; hrp:SetNetworkOwner(nil)
	h.Died:Connect(function()
		print("[PainelCrocodilo] Presa_Viva morreu; renasce em 6 s")
		task.delay(6, function()
			-- 11/12 lote "Depois do agarrao": o corpo fica largado ate 60 s (IACrocodilo); a presa nova so nasce quando ele some ou e comido
			local lim = os.clock() + 80                               -- 10/12 IA: nao some enquanto o crocodilo come/leva o corpo
			while m.Parent and not m:GetAttribute("Comido") and os.clock() < lim do task.wait(0.3) end
			task.wait(2)                                              -- o clipe de engolir termina antes de a presa nova nascer
			if presa == m then m:Destroy(); presa = criarPresa() end end)
	end)
	print("[PainelCrocodilo] Presa_Viva criada em " .. tostring(pos))
	return m
end
presa = criarPresa()
-- 20/11: presa FIRME (sem fisica) enquanto o crocodilo ataca perto, presa na boca ou caida. Antes ela tinha fisica e o
-- corpo do crocodilo, ao se ajustar na mordida, a arremessava longe ("a presa sumiu, evaporou"). Solta 0,4 s depois.
task.spawn(function()
	local livreDesde = 0
	while true do
		task.wait(0.1)
		local m = presa; local hrp = m and m.Parent and m.PrimaryPart
		if hrp then
			local okP, pvC = pcall(function() return modelo:GetPivot() end)
			local perto = okP and modelo:IsDescendantOf(workspace) and (hrp.Position - pvC.Position).Magnitude < 30
			local preso = ((M.estado().poder ~= nil or modelo:GetAttribute("Virando")) and perto) or m:GetAttribute("Agarrado") or m:GetAttribute("Caido")
			if preso then
				livreDesde = os.clock()
				if not hrp.Anchored then hrp.AssemblyLinearVelocity = Vector3.zero; hrp.Anchored = true end
			elseif hrp.Anchored and os.clock() - livreDesde > 0.4 then
				local cf = m:GetPivot(); local _, ry = cf:ToOrientation()          -- volta de pe
				m:PivotTo(CFrame.new(cf.Position.X, math.max(cf.Position.Y, chao(cf.Position) + 2.7), cf.Position.Z) * CFrame.Angles(0, ry, 0))
				hrp.Anchored = false
			end
		end
	end
end)
task.spawn(function()                                      -- passeia: novo destino a cada 3-6 s (pausa quando presa/caida)
	while true do
		task.wait(3 + math.random() * 3)
		local m = presa; local h = m and m.Parent and m:FindFirstChildOfClass("Humanoid"); local hrp = m and m.PrimaryPart
		if h and hrp and h.Health > 0 and not hrp.Anchored then
			local livre = true
			for _, a in ipairs(BLOQ) do if m:GetAttribute(a) then livre = false end end
			if livre then h:MoveTo(pontoAleatorio()) end
		end
	end
end)

-- ===================================================================== Acoes do painel
local CORPO = require(SS.Crocodilo_Piloto:WaitForChild("ConfigPoderes_Teste")).Corpo
local function cabeca()                                     -- 26/11: cabeca REAL (pivo + Corpo.cabeca = 16; antes 7)
	local cf = modelo:GetPivot(); return cf.Position + cf.LookVector * CORPO.cabeca, cf
end
local function presaMaisPerto(raio, doCorpo)                -- doCorpo: mede do pivo (o crocodilo ainda vai virar)
	local cab = cabeca(); if doCorpo then cab = modelo:GetPivot().Position end; local melhor, dm = nil, raio
	for _, a in ipairs(arena:GetChildren()) do
		local h = a:FindFirstChildOfClass("Humanoid"); local p = a.PrimaryPart or a:FindFirstChild("HumanoidRootPart")
		if a:GetAttribute("BonecoTeste") and h and h.Health > 0 and p then
			local d = (Vector3.new(p.Position.X, 0, p.Position.Z) - Vector3.new(cab.X, 0, cab.Z)).Magnitude
			if d < dm then melhor, dm = a, d end
		end
	end
	return melhor, dm
end
local CFG = require(SS.Crocodilo_Piloto:WaitForChild("ConfigPoderes_Teste"))
local function angulo(a)                                    -- graus da presa em relacao a frente do crocodilo
	local p = (a.PrimaryPart or a:FindFirstChild("HumanoidRootPart")).Position
	local l = modelo:GetPivot():PointToObjectSpace(p); return math.deg(math.atan2(-l.X, -l.Z))
end
-- 26/11: "Bonecos de pe" volta cada boneco para onde ele estava quando o teste comecou (o atributo PosicaoInicial dos
-- bonecos do Canal estava errado e o botao os mandava para o fundo do lago)
local ORIG = {}
local MOLDE = {}                                              -- 27/11 revisao: boneco MORTO (Humanoid Dead nao revive) volta como copia nova
for _, a in ipairs(arena:GetChildren()) do if a:IsA("Model") and a:GetAttribute("BonecoTeste") then ORIG[a] = a:GetPivot(); MOLDE[a.Name] = a:Clone() end end
local function bonecosDePe()
	for _, a in ipairs(arena:GetChildren()) do
		local h = a:FindFirstChildOfClass("Humanoid"); local orig = ORIG[a] or a:GetAttribute("PosicaoInicial")
		if a:GetAttribute("BonecoTeste") and h and a ~= presa and not a:GetAttribute("Agarrado") and (h.Health <= 0 or h:GetState() == Enum.HumanoidStateType.Dead) and MOLDE[a.Name] then
			local n = MOLDE[a.Name]:Clone(); n:PivotTo(ORIG[a] or n:GetPivot()); ORIG[n] = ORIG[a]; ORIG[a] = nil; a:Destroy(); n.Parent = arena
			print("[PainelCrocodilo] " .. n.Name .. " estava morto: recolocado como copia nova no lugar de entrega")
		elseif a:GetAttribute("BonecoTeste") and h and a ~= presa and not a:GetAttribute("Agarrado") then
			for _, n in ipairs({"Caido", "CaidoAte", "Derrubado", "Incapacitado", "LentidaoAte", "Mancando", "ImuneAgarraoAte"}) do a:SetAttribute(n, nil) end
			h.Health = h.MaxHealth
			if typeof(orig) == "CFrame" then a:PivotTo(orig) elseif typeof(orig) == "Vector3" then a:PivotTo(CFrame.new(orig)) end
		end
	end
	if presa and presa.Parent then local h = presa:FindFirstChildOfClass("Humanoid"); if h and h.Health > 0 then h.Health = h.MaxHealth end end
end

local ACOES = {}
local CROC_INICIO = modelo:GetPivot()                         -- 26/11: posicao inicial do crocodilo (prainha) para resetar o teste
local SEM_PODER = function() return M.estado().poder == nil end
ACOES.golpe = function(plr)                                   -- 26/11 teste da passiva Escamas Grossas: 20 fisico x 20 nao fisico
	local cf = modelo:GetPivot(); local ponto = cf.Position + cf.LookVector * 8
	local v0 = modelo:GetAttribute("VidaTeste") or CFG.Escamas.vida; M.receberGolpe(20, ponto, true)
	local v1 = modelo:GetAttribute("VidaTeste") or 0; M.receberGolpe(20, ponto, false)
	local v2 = modelo:GetAttribute("VidaTeste") or 0
	return string.format("Escamas: golpe fisico 20 -> perdeu %.1f | nao fisico 20 -> perdeu %.1f | vida de teste %.1f", v0 - v1, v1 - v2, v2)
end
-- 27/11: porte de jogo das presas pequenas (a anatomia continua cabendo na boca): pequeno 3,5 s / medio escapa 2,5 / grande 1,5
local PORTES = {{nil, "pequeno (fica 3,5 s)"}, {5, "medio (escapa em 2,5 s)"}, {12, "grande (escapa em 1,5 s)"}}
local iPorte = 1
ACOES.porte = function()
	iPorte = iPorte % #PORTES + 1
	for _, n in ipairs({"Presa_Pequena_Terra", "Presa_Pequena_Agua"}) do
		local a = arena:FindFirstChild(n); if a then a:SetAttribute("PorteOmbro", PORTES[iPorte][1]); a:SetAttribute("ImuneAgarraoAte", nil) end
	end
	return "Presas pequenas agora com porte " .. PORTES[iPorte][2]
end
ACOES.croc_encosta = function()                               -- inicio da pista de encostas (rampa 20, crista, descida 34, degrau; faixa B: beira)
	if not SEM_PODER() then return "Espere o poder terminar (ou X para cancelar)" end
	return "Crocodilo na pista de encostas: " .. tostring(M.posicionar(CFrame.lookAt(Vector3.new(-240, CROC_INICIO.Y, -256), Vector3.new(-200, CROC_INICIO.Y, -256))))
end
ACOES.croc_margem = function()
	if not SEM_PODER() then return "Espere o poder terminar (ou X para cancelar)" end
	return "Crocodilo na prainha: " .. tostring(M.posicionar(CROC_INICIO))
end
-- 27/11 auditoria: pontos de partida DIANTE das presas pequenas (as presas nao se movem; so o crocodilo e posicionado),
-- para testar a captura pelo fluxo real com todos os alvos nos lugares de entrega
local function dianteDe(nome, dist)
	if not SEM_PODER() then return "Espere o poder terminar (ou X para cancelar)" end
	local a = arena:FindFirstChild(nome); local p = a and (a.PrimaryPart or a:FindFirstChild("HumanoidRootPart")); if not p then return "sem " .. nome end
	local orig = ORIG[a] and ORIG[a].Position or p.Position
	local dir = (Vector3.new(-300, 0, -305) - Vector3.new(orig.X, 0, orig.Z)).Unit   -- do lado do lago
	if nome == "Presa_Pequena_Terra" then dir = (Vector3.new(-300, 0, -250) - Vector3.new(orig.X, 0, orig.Z)).Unit end   -- do lado da prainha
	local pos = Vector3.new(orig.X, CROC_INICIO.Y, orig.Z) + dir * dist
	do                                                         -- lado em que ESTA presa e a mais perto do corpo (regra real do Agarrao)
		local melhor, folga = nil, -math.huge
		for ang = 0, 345, 15 do
			local d2 = CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(Vector3.new(0, 0, -1))
			local c = Vector3.new(orig.X, CROC_INICIO.Y, orig.Z) + d2 * dist
			local s2, f2 = M.medir(c); local prof = s2 and (s2 - f2) or 0
			local serve = (nome == "Presa_Pequena_Agua" and prof >= 10.8) or (nome ~= "Presa_Pequena_Agua" and prof < 0.5)
			if serve then
				local outro = math.huge
				for _, b in ipairs(arena:GetChildren()) do
					local q = b ~= a and b:GetAttribute("BonecoTeste") and (b.PrimaryPart or b:FindFirstChild("HumanoidRootPart"))
					if q then outro = math.min(outro, (Vector3.new(q.Position.X, 0, q.Position.Z) - Vector3.new(c.X, 0, c.Z)).Magnitude) end
				end
				if outro - dist > folga then melhor, folga = c, outro - dist end
			end
		end
		if melhor then pos = melhor end
	end
	return "Crocodilo diante de " .. nome .. ": " .. tostring(M.posicionar(CFrame.lookAt(pos, Vector3.new(orig.X, CROC_INICIO.Y, orig.Z))))
end
ACOES.croc_presa_terra = function() return dianteDe("Presa_Pequena_Terra", 24) end
ACOES.croc_presa_agua = function() return dianteDe("Presa_Pequena_Agua", 24) end
ACOES.croc_obstaculo = function()                             -- 27/11 revisao: pedra de terreno entre o focinho e o Boneco_Obstaculo (oeste do lago)
	if not SEM_PODER() then return "Espere o poder terminar (ou X para cancelar)" end
	return "Crocodilo no teste de obstaculo: " .. tostring(M.posicionar(CFrame.lookAt(Vector3.new(-305, CROC_INICIO.Y, -302), Vector3.new(-340, CROC_INICIO.Y, -302))))
end
ACOES.croc_margem_sul = function()                            -- 27/11 revisao: no raso, de frente para o Boneco_Margem_Sul (presa mais alta, na praia)
	if not SEM_PODER() then return "Espere o poder terminar (ou X para cancelar)" end
	return "Crocodilo no teste da margem: " .. tostring(M.posicionar(CFrame.lookAt(Vector3.new(-313, CROC_INICIO.Y, -329), Vector3.new(-300, CROC_INICIO.Y, -351))))
end
-- 27/11 robustez (TESTE): remover o crocodilo (como despawn) e trazer um NOVO sem reiniciar o servidor
ACOES.remover_croc = function()
	if not modelo:IsDescendantOf(workspace) then return "ja removido" end
	local estado = M.estado(); local fase = modelo:GetAttribute("FaseMontaria")
	modelo:Destroy()
	return string.format("Crocodilo REMOVIDO (poder %s, montaria %s)", tostring(estado.poder), tostring(fase))
end
ACOES.novo_croc = function()
	if modelo:IsDescendantOf(workspace) then return "ja existe um crocodilo (remova antes)" end
	local n = MOLDE_CROC:Clone(); n:PivotTo(CROC_INICIO)
	local rs = selaNoCroc(n)                                  -- 07/12 P1: sela soldada antes de entrar no mundo
	n.Parent = pasta
	modelo = n
	return "Crocodilo NOVO: " .. tostring(M.vincular(n)) .. " | " .. tostring(M.posicionar(CROC_INICIO)) .. " | " .. rs
end
ACOES.croc_agua = function()                                  -- no lago, de frente para o centro, nadando na superficie
	if not SEM_PODER() then return "Espere o poder terminar (ou X para cancelar)" end
	return "Crocodilo na agua: " .. tostring(M.posicionar(CFrame.lookAt(Vector3.new(-300, CROC_INICIO.Y, -296), Vector3.new(-300, CROC_INICIO.Y, -340))))   -- centro do lago (12 de fundo: cabe a Submersao completa)
end
local preparando = false                                      -- 27/11 auditoria: 2o toque durante o giro/aproximacao roubava a vez do 1o (nenhuma mordida)
ACOES.agarrao = function(plr)
	if preparando then return "Agarrao: aguarde (girando/andando ate a presa)" end
	preparando = true
	local ok, r = pcall(function()
	local m0 = modelo                                         -- 09/12: pedido deste crocodilo; removido/trocado durante a aproximacao = termina aqui
	local function sumiu() return modelo ~= m0 or not m0:IsDescendantOf(workspace) end
	if sumiu() then return "Agarrao: sem crocodilo no mundo" end
	local a, d = presaMaisPerto(CORPO.cabeca + 18, true)
	if not a then return "Nenhuma presa a ate 18 studs da cabeca (contando o giro). Leve o crocodilo para perto (montado) e desca." end
	local virou = ""                                          -- 20/11: fora da frente, vira com as patas antes (sem estalo)
	-- 26/11: modo de teste sem cavaleiro = alinha a boca com a presa (giro com as patas) antes de andar e dar o bote; a presa
	-- longe a poucos graus do pivo fica varios studs ao lado da boca e a pegada nao encaixa
	if math.abs(angulo(a)) > 3 then virou = " | " .. tostring(M.virarPara(a, 2)) end
	if sumiu() then return "Agarrao interrompido: crocodilo removido" end
	virou = virou .. " | " .. tostring(M.aproximarPara(a, 14))   -- 26/11: anda ate os dentes chegarem perto (patas)
	if sumiu() then return "Agarrao interrompido: crocodilo removido" end
	local cena = M.estado().naAgua and "agua" or "terra"
	return string.format("Mordida de Agarrao em %s (%.0f studs, %.0f graus, %s): %s%s", a.Name, d, angulo(a), cena, tostring(M.agarrao(a, cena)), virou)
	end)
	preparando = false
	if not ok then error(r) end
	return r
end
ACOES.emboscada = function() return "Emboscada: " .. tostring(M.emboscada()) end
ACOES.submersao = function() return "Submersao: " .. tostring(M.submersao((not M.estado().naAgua) and "terra" or nil)) end
ACOES.cauda = function() return "Cauda de Mare: " .. tostring(M.caudaDeMare()) end
ACOES.virar = function()
	local a = presaMaisPerto(60); if not a then return "Nenhuma presa a ate 60 studs" end
	return a.Name .. ": " .. tostring(M.virarPara(a, 3))
end
-- 10/12 lote "Quem ataca quem" (TESTE): o place continua selvagem; o botao troca para "com dono" (quem apertou) e volta
if pasta:GetAttribute("IA") == nil then pasta:SetAttribute("IA", "selvagem") end
ACOES.dono = function(plr)
	if pasta:GetAttribute("IA") == "selvagem" then
		modelo:SetAttribute("DonoUserId", plr.UserId); pasta:SetAttribute("IA", "auto"); return "Crocodilo COM DONO: " .. plr.Name .. " (H = Descansar)"
	end
	pasta:SetAttribute("IA", "selvagem"); return "Crocodilo SELVAGEM"
end
ACOES.dono_atacado = function(plr)
	local a = presaMaisPerto(80, true); if not a then return "Nenhum boneco por perto" end
	return "Boneco " .. a.Name .. " atacou voce: " .. tostring(M.IA and M.IA.donoAtacado(plr, a))
end
ACOES.cancelar = function() return "Cancelar: " .. tostring(M.cancelar("painel")) end
ACOES.bonecos = function() bonecosDePe(); return "Bonecos de pe e curados" end
-- 11/12 lote "Morte do crocodilo" (teste): zera a vida por um golpe de verdade (mesmo caminho dos ataques) e traz de volta curado
ACOES.zerar_vida = function(plr)
	local cf = modelo:GetPivot(); local v = modelo:GetAttribute("VidaTeste") or CFG.Escamas.vida
	if v <= 0 then return "Ja esta sem vida" end
	M.receberGolpe(v + 1, cf.Position + cf.LookVector * 8, false, {de = plr.Name})
	return "Vida zerada: " .. tostring(modelo:GetAttribute("Queda") or "?")
end
ACOES.reviver = function() return "Trazer de volta: " .. tostring(M.reviver("painel")) end
-- 11/12 lote "Depois do agarrao": LADRAO DE TESTE (outra especie, come carne; so neste place). Vai ao corpo largado mais perto,
-- pega, leva para longe do crocodilo e come em 6 s. Apanhou = larga o corpo e briga (morde o crocodilo a cada 1,3 s, ate 9 studs);
-- o crocodilo foi embora (mais de 30 studs) = volta para o corpo. Forte = mais vida e mordida maior (para ver o crocodilo perdendo).
local ladrao
local XZ = Vector3.new(1, 0, 1)
local function centroDe(a) local p = a.PrimaryPart or a:FindFirstChild("HumanoidRootPart") or a:FindFirstChildWhichIsA("BasePart"); return p and p.Position end
local function criarLadrao(forte)
	if ladrao and ladrao.Parent then ladrao:Destroy() end
	local croc = pasta:FindFirstChild("Crocodilo_Primordial")
	local m = Instance.new("Model"); m.Name = "Ladrao_Teste"
	local base = croc and croc:GetPivot().Position or AREA
	local p0 = Vector3.new(base.X - 30, 0, base.Z + 12); p0 = Vector3.new(p0.X, chao(p0), p0.Z)
	local hrp = Instance.new("Part"); hrp.Name = "HumanoidRootPart"; hrp.Size = Vector3.new(2, 2, 3); hrp.Transparency = 1   -- porte da Presa_Viva: cabe na boca
	hrp.CFrame = CFrame.new(p0 + Vector3.new(0, 2.5, 0)); hrp.Parent = m; m.PrimaryPart = hrp
	local cinza, esc = Color3.fromRGB(70, 74, 80), Color3.fromRGB(45, 47, 52)
	parte(m, "Corpo", Vector3.new(2.2, 1.9, 3.6), cinza, CFrame.new(0, 0.2, 0), hrp)
	parte(m, "Head", Vector3.new(1.4, 1.3, 1.5), cinza, CFrame.new(0, 0.7, -2.2), hrp)
	for i, xz in ipairs({{-0.7, -1.2}, {0.7, -1.2}, {-0.7, 1.2}, {0.7, 1.2}}) do
		parte(m, "Pata" .. i, Vector3.new(0.5, 1.2, 0.5), esc, CFrame.new(xz[1], -1.1, xz[2]), hrp)
	end
	local h = Instance.new("Humanoid"); h.RigType = Enum.HumanoidRigType.R15; h.HipHeight = 1.7; h.WalkSpeed = 9
	h.BreakJointsOnDeath = false; h.MaxHealth = forte and 900 or 40; h.Health = h.MaxHealth   -- vida do BONECO de teste (fraco = o crocodilo vence)
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer; h.Parent = m
	m:SetAttribute("BonecoTeste", true); m:SetAttribute("ComeCarne", true); m:SetAttribute("Especie", "LadraoTeste")
	m:SetAttribute("DanoMordida", forte and 150 or 30)
	m.Parent = arena; hrp:SetNetworkOwner(nil); ladrao = m
	local carregando, con, briga, ultMord, vidaAnt, satisfeito = nil, nil, 0, 0, h.Health, false
	local okE, EB = pcall(require, game:GetService("ServerStorage").Crocodilo_Piloto.EncaixeBoca)
	local function bocaDe(cr) return okE and (cr:GetPivot() * EB.CENTRO_LOCAL) or cr:GetPivot().Position end
	local function largar()
		if con then con:Disconnect(); con = nil end
		local a = carregando; carregando = nil
		if a and a.Parent and not a:GetAttribute("Comido") then
			local cB, tam = a:GetBoundingBox(); local y = chao(cB.Position)
			a:PivotTo(a:GetPivot() + Vector3.new(0, y - (cB.Y - tam.Y / 2), 0)); a:SetAttribute("CarregadoPor", nil)
			print("[Ladrao] largou " .. a.Name)
		end
	end
	h.HealthChanged:Connect(function(v)
		if v < vidaAnt and not satisfeito then briga = os.clock() + 6; if carregando then largar() end end
		vidaAnt = v
	end)
	h.Died:Connect(function() largar(); print("[Ladrao] morreu") end)
	task.spawn(function()
		while m.Parent and h.Health > 0 do
			task.wait(0.15)
			local cr = pasta:FindFirstChild("Crocodilo_Primordial")
			if m:GetAttribute("Agarrado") or m:GetAttribute("Caido") or not cr then h:MoveTo(hrp.Position)
			else
				local cp = cr:GetPivot().Position; local dc = ((cp - hrp.Position) * XZ).Magnitude
				local bp = bocaDe(cr); local db = math.min(dc, ((bp - hrp.Position) * XZ).Magnitude)   -- perto = da boca ou do corpo
				local ie = cr:GetAttribute("IAEstado")                -- o crocodilo partiu para cima dele: larga o corpo e encara
				if satisfeito then h:MoveTo(hrp.Position + ((hrp.Position - cp) * XZ).Unit * 10)   -- comeu: vai embora, sem briga
				elseif db < 12 and (ie == "ataca" or ie == "persegue" or ie == "emboscada" or ie == "defende a comida") then briga = math.max(briga, os.clock() + 3); if carregando then largar() end end
				if satisfeito then -- (ja tratado acima)
				elseif os.clock() < briga and not cr:GetAttribute("Incapacitado") then
					if dc > 30 then briga = 0
					else
						if db > 6 then h:MoveTo(bp) else h:MoveTo(hrp.Position); hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(bp.X, hrp.Position.Y, bp.Z)) end   -- encara a boca, sem empurrar
						if db < 8 and os.clock() - ultMord > 1.3 then
							ultMord = os.clock(); M.receberGolpe(m:GetAttribute("DanoMordida") or 30, hrp.Position, true, {agressor = m, de = m.Name})
							print(string.format("[Ladrao] mordeu o crocodilo (vida %s)", tostring(cr:GetAttribute("VidaTeste"))))
						end
					end
				elseif carregando then
					if not carregando.Parent or carregando:GetAttribute("Comido") then largar()
					elseif dc < 30 then h:MoveTo(hrp.Position + ((hrp.Position - cp) * XZ).Unit * 8)
					else
						h:MoveTo(hrp.Position); print("[Ladrao] comendo " .. carregando.Name)
						local t0, ok = os.clock(), true
						while os.clock() - t0 < 6 do
							task.wait(0.15); if not carregando or os.clock() < briga or h.Health <= 0 then ok = false; break end
							local c2 = cr.Parent and cr:GetPivot().Position
							local b2 = cr.Parent and bocaDe(cr)
							if c2 and math.min(((c2 - hrp.Position) * XZ).Magnitude, ((b2 - hrp.Position) * XZ).Magnitude) < 14 and not cr:GetAttribute("Incapacitado") then   -- o dono da comida chegou: larga e encara
								ok = false; briga = os.clock() + 3; largar(); break
							end
						end
						if ok and carregando then
							local a = carregando; if con then con:Disconnect(); con = nil end; carregando = nil
							a:SetAttribute("Comido", true); a:SetAttribute("CarregadoPor", nil)
							for _, d in ipairs(a:GetDescendants()) do if d:IsA("BasePart") or d:IsA("Decal") then d.Transparency = 1 elseif d:IsA("BillboardGui") then d.Enabled = false end end
							print("[Ladrao] comeu " .. a.Name); satisfeito = true; briga = 0
						end
					end
				else
					local melhor, dm
					for _, a in ipairs(arena:GetChildren()) do
						local h2 = a:FindFirstChildOfClass("Humanoid")   -- livre, ou o crocodilo comendo (vai roubar)
						local comendo = h2 and h2.Health <= 0 and a:GetAttribute("SendoComida") and not a:GetAttribute("CarregadoPor") and not a:GetAttribute("Comido") and not a:GetAttribute("Sumindo")
						if a ~= m and M.IA and M.IA.corpoDisponivel and (M.IA.corpoDisponivel(a) or comendo) then
							local c = centroDe(a); local d = c and ((c - hrp.Position) * XZ).Magnitude
							if d and d < 150 and (not dm or d < dm) then melhor, dm = a, d end
						end
					end
					if not melhor then h:MoveTo(hrp.Position)
					elseif not M.IA.corpoDisponivel(melhor) then             -- o crocodilo come: chega pela frente da boca e espera ele largar
						local c = centroDe(melhor); local fr = ((c - cp) * XZ); fr = fr.Magnitude > 0.1 and fr.Unit or Vector3.xAxis
						local alvo = c + fr * 5; if ((alvo - hrp.Position) * XZ).Magnitude > 2 then h:MoveTo(alvo) else h:MoveTo(hrp.Position) end
					elseif dm > 4.5 then h:MoveTo(centroDe(melhor))
					else
						carregando = melhor; melhor:SetAttribute("CarregadoPor", m.Name); print("[Ladrao] pegou " .. melhor.Name)
						for _, d in ipairs(melhor:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end end
						local a = melhor
						con = RS.Heartbeat:Connect(function() if a.Parent and hrp.Parent then a:PivotTo(hrp.CFrame * CFrame.new(0, 0.2, -4.2)) end end)
					end
				end
			end
		end
	end)
	return "Ladrao de teste solto" .. (forte and " (forte)" or "")
end
ACOES.ladrao = function() return criarLadrao(false) end
ACOES.ladrao_forte = function() return criarLadrao(true) end
ACOES.matar_presa = function()                                -- teste: a presa viva morre na hora (vira corpo largado)
	if presa and presa.Parent then local h = presa:FindFirstChildOfClass("Humanoid"); if h and h.Health > 0 then h.Health = 0; return "Presa morta: corpo largado" end end
	return "sem presa viva"
end
ACOES.ir = function(plr)
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return "sem personagem" end
	local cf = modelo:GetPivot(); hrp.CFrame = CFrame.lookAt(cf.Position - cf.RightVector * 9 + Vector3.new(0, 3, 0), cf.Position)
	return "Levado para o lado do crocodilo"
end
local SEM_MONTARIA = {agarrao = true, emboscada = true, submersao = true, cauda = true, virar = true, croc_margem = true, croc_agua = true, croc_encosta = true, croc_presa_terra = true, croc_presa_agua = true, croc_obstaculo = true, croc_margem_sul = true}
local recarga = {}
ev.OnServerEvent:Connect(function(plr, acao)
	if type(acao) ~= "string" or not ACOES[acao] then return end
	local t = os.clock(); if recarga[plr] and t - recarga[plr] < 0.4 then return end; recarga[plr] = t
	local fase = modelo:GetAttribute("FaseMontaria")
	if SEM_MONTARIA[acao] and fase and fase ~= "livre" then
		avisar(plr, "Montado, use a barra de poderes embaixo da tela (teclas 1-4). Este painel e para o crocodilo sem cavaleiro."); return
	end
	if M.IA and (SEM_MONTARIA[acao] or acao == "cancelar") then M.IA.suspender(20, "painel") end   -- 10/12 IA: comando do painel manda na hora
	local ok, r = pcall(ACOES[acao], plr)
	avisar(plr, ok and tostring(r) or ("erro: " .. tostring(r)))
end)

local function entrou(plr)
	if not modelo:GetAttribute("DonoUserId") then modelo:SetAttribute("DonoUserId", plr.UserId) end   -- Sentido de Vibracao mostra ao dono
	local function nasceu(ch)                                  -- nasce ao lado do crocodilo (o SpawnLocation fica longe, nos dragoes)
		local hrp = ch:WaitForChild("HumanoidRootPart", 10); task.wait(0.3)
		if hrp then ACOES.ir(plr) end
	end
	plr.CharacterAdded:Connect(nasceu)
	if plr.Character then task.spawn(nasceu, plr.Character) end
end
Players.PlayerAdded:Connect(entrou)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end
print("[PainelCrocodilo] pronto: teclas 1-4 poderes, R virar, X cancelar; Presa_Viva na arena")
