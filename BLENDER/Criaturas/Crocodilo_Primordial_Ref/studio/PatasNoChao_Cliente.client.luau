-- 27/11 PATAS NO CHAO (cliente): adaptacao visual dos membros ao terreno (usuario: "ao descer montanhas o crocodilo
-- flutua em vez de acompanhar o chao com os pes"). O servidor ja poe o CORPO na altura/inclinacao do plano das 4 patas
-- (PoderesTeste.apoioTerreno). Corpo rigido nao toca chao concavo/convexo (patas de tras na encosta e da frente no plano),
-- entao aqui, DEPOIS do Animator (PreSimulation, como a pose do cavaleiro), cada perna sobe/desce pela diferenca entre
-- o chao REAL sob a pata e o chao que o corpo rigido supoe ali. O ciclo da passada (pata levantada) e preservado porque
-- a correcao vem do TERRENO, nao da altura atual do pe. Limite +-1,6 stud por perna; so perto da camera (custo baixo).
local RS, Players = game:GetService("RunService"), game:GetService("Players")
local T = workspace:FindFirstChild("Teste_Crocodilo") or workspace:WaitForChild("Teste_Crocodilo", 5)   -- 14/12 lote mapa: no jogo pode nao existir
local function ligar(croc)                                 -- 14/12 lote mapa: tudo abaixo vale para UM crocodilo
	-- 14/12 lote mapa: as ligacoes deste crocodilo caem quando ele sai do jogo (morte some no servidor, streaming)
	local _cons = {}
	local function _liga(sinal, f) local c = sinal:Connect(f); table.insert(_cons, c); return c end
	local function _fim() for _, c in ipairs(_cons) do c:Disconnect() end; table.clear(_cons) end
	croc.Destroying:Once(_fim)
	_liga(croc.AncestryChanged, function() if not croc:IsDescendantOf(game) then _fim() end end)
local PERNAS = {                                             -- osso que desloca a perna, osso do pe, altura do pe em repouso no pivo
	{"BracoD", "MaoD", -2.085}, {"BracoE", "MaoE", -2.090}, {"CoxaD", "PeD", -2.100}, {"CoxaE", "PeE", -2.120},   -- 07/12 P1 (Repouso P1 medido)
}
local PE_SOLO = 0.80                                         -- no plano, o osso do pe fica 0,80 acima do chao (Repouso medido)
local LIM, DIST_MAX = 2.2, 160
local S_ATUAL = 1                                             -- 20/12 lote "Idades no jogo": medidas do tamanho da idade
local function escalar()                                     -- 20/12 lote "Crescer devagar": o tamanho muda aos poucos; acompanha
	local S = croc:GetAttribute("Escala") or 1; local k = S / S_ATUAL; if math.abs(k - 1) < 1e-5 then return end
	PE_SOLO *= k; LIM *= k; for _, p in ipairs(PERNAS) do p[3] *= k end; S_ATUAL = S
end
escalar(); _liga(croc:GetAttributeChangedSignal("Escala"), escalar)
local ossos, pes, suav = {}, {}, {0, 0, 0, 0}
local function achar()
	for i, p in ipairs(PERNAS) do ossos[i] = croc:FindFirstChild(p[1], true); pes[i] = croc:FindFirstChild(p[2], true) end
	return ossos[1] and ossos[2] and ossos[3] and ossos[4] and pes[1] and pes[2] and pes[3] and pes[4]
end
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.IgnoreWater = true
local function ignorar()
	local pai = croc.Parent                                  -- 14/12 lote mapa: a pasta deste crocodilo (Teste_Crocodilo ou a do mapa)
	local l = {croc}
	for _, n in ipairs({"Arena", "Crocodilo_Sela"}) do local x = pai and pai:FindFirstChild(n); if x then table.insert(l, x) end end
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(l, pl.Character) end end
	return l
end
-- 27/11 REVISAO (deformacao ao montar: patas da frente esticadas ate o ceu): a correcao era MULTIPLICADA sobre o Transform
-- do quadro supondo que o Animator o reescreve sempre. Montado parado so a camada da cabeca toca; nenhum clipe reescreve
-- BracoD/BracoE e a correcao ACUMULAVA quadro a quadro (Transform chegou a ~14 studs). Agora o script lembra o que escreveu:
-- se o Animator nao reescreveu, parte da pose de animacao guardada (nao da propria escrita), mede o pe sem o proprio
-- deslocamento e, ao desligar, devolve o osso a pose de animacao.
local escrito, anim0, offW = {}, {}, {}
local function intacto(i, b)
	local e = escrito[i]; if not e then return false end
	local tr = b.Transform
	return (tr.Position - e.Position).Magnitude < 1e-4 and tr.LookVector:Dot(e.LookVector) > 0.99999 and tr.UpVector:Dot(e.UpVector) > 0.99999
end
local function restaurar()
	for i = 1, 4 do
		local b = ossos[i]
		if b and b.Parent and intacto(i, b) then b.Transform = anim0[i] end
		escrito[i], anim0[i], offW[i] = nil, nil, nil; suav[i] = 0
	end
end
local quadro = 0
_liga(RS.PreSimulation, function(dt)
	if not croc.Parent then return end
	if not ossos[1] or not ossos[1].Parent then if not achar() then return end end
	local cam = workspace.CurrentCamera; local cf = croc:GetPivot()
	if cam and (cam.CFrame.Position - cf.Position).Magnitude > DIST_MAX then restaurar(); return end
	if croc:GetAttribute("EstadoChao") == "agua" or croc:GetAttribute("Submerso") or croc:GetAttribute("NoAr") then restaurar(); return end
	quadro += 1; if quadro % 30 == 1 then rp.FilterDescendantsInstances = ignorar() end
	local k = math.min(1, dt * 12)
	for i, p in ipairs(PERNAS) do
		local b = ossos[i]; if not b.Parent then continue end
		local ok = intacto(i, b)
		local baseT = ok and anim0[i] or b.Transform                -- pose da ANIMACAO deste quadro (sem a nossa escrita)
		-- pe REAL desta passada sem o nosso deslocamento: chao sob ele + 0,80 + o quanto a animacao levanta a pata
		local bp = pes[i].TransformedWorldCFrame.Position - (ok and offW[i] or Vector3.zero)
		local lift = math.max(0, cf:PointToObjectSpace(bp).Y - p[3])
		local hit = workspace:Raycast(bp + Vector3.new(0, 4, 0), Vector3.new(0, -9, 0), rp)
		local alvo = 0
		if hit then alvo = math.clamp(hit.Position.Y + PE_SOLO + lift - bp.Y, -LIM, LIM) end
		suav[i] += (alvo - suav[i]) * k
		local pai = b.Parent:IsA("Bone") and b.Parent.TransformedWorldCFrame or (b.Parent:IsA("BasePart") and b.Parent.CFrame)
		if not pai then continue end
		local base = pai * b.CFrame
		local novo = CFrame.new(base:VectorToObjectSpace(Vector3.new(0, suav[i], 0))) * baseT
		b.Transform = novo; escrito[i] = novo; anim0[i] = baseT; offW[i] = Vector3.new(0, suav[i], 0)
	end
end)
end

-- 14/12/2026 lote "Crocodilo no mapa do jogo": um por crocodilo - o de teste (Teste_Crocodilo) e os do mapa
-- (etiqueta CrocodiloPrimordial, criados pelo CrocodiloMapa_Servidor). RETORNO: versao_antes_mapa_1412/.
local CS_ = game:GetService("CollectionService")
local ligados_ = {}
local function ligarSe_(m, ...)
	if ligados_[m] or not m:IsA("Model") or not m:IsDescendantOf(workspace) then return end
	ligados_[m] = true
	local function solta() ligados_[m] = nil end
	m.Destroying:Once(solta)
	local con; con = m.AncestryChanged:Connect(function() if not m:IsDescendantOf(game) then solta(); con:Disconnect() end end)
	task.spawn(ligar, m, ...)
end
if T then
	local function teste(m) if m.Name == "Crocodilo_Primordial" then ligarSe_(m) end end
	for _, m in ipairs(T:GetChildren()) do teste(m) end
	T.ChildAdded:Connect(teste)
end
local function doMapa(m)
	ligarSe_(m)
end
for _, m in ipairs(CS_:GetTagged("CrocodiloPrimordial")) do task.spawn(doMapa, m) end
CS_:GetInstanceAddedSignal("CrocodiloPrimordial"):Connect(function(m) task.spawn(doMapa, m) end)
