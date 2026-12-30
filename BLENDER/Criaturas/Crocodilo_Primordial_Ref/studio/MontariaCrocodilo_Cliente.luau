-- MontariaCrocodilo_Cliente (LocalScript em StarterPlayer.StarterPlayerScripts do place de TESTE Crocodilo-testes) - 20/11
-- 1a entrega da montaria (usuario: botao Montar [E], controle pela direcao da camera, Shift corre, nada na superficie).
-- So VISUAL e INTENCAO: (1) a sela (Model separado, soldada ao corpo) tem os PROPRIOS ossos com os mesmos nomes do
-- crocodilo; a cada quadro cada osso da sela copia o osso animado do crocodilo (mesmo metodo da sela do Urso: ossos de
-- mesmo nome no MESMO Model fariam a pele do crocodilo usar os da sela). (2) Se o jogador local e o cavaleiro, manda ao
-- servidor a direcao pedida (Humanoid.MoveDirection, ja relativa a camera) e se quer correr, ~15 Hz; E/botao = descer.
-- O servidor decide tudo (velocidade, giro, chao, agua, montar/descer). HUD responsivo (27/11): ver secao (2).
local Players = game:GetService("Players"); local RS = game:GetService("RunService"); local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer
-- 20/12 um crocodilo por jogador: a copia com o ObjectValue "Raiz" cuida SO daquele crocodilo (CrocodilosJogador_Cliente cria uma por
-- crocodilo); sem "Raiz" = o de teste, como antes. SUF = nomes unicos de tela e de quadro. RETORNO: studio/versao_antes_completo_2012.
local RAIZ_V = script:FindFirstChild("Raiz")
local lab = RAIZ_V and RAIZ_V.Value or workspace:WaitForChild("Teste_Crocodilo")
local SUF = RAIZ_V and "_" .. lab.Name or ""
local croc = lab:WaitForChild("Crocodilo_Primordial", RAIZ_V and 1e6 or nil)
local pasta = (RAIZ_V and lab or game:GetService("ReplicatedStorage")):WaitForChild("Crocodilo_Montaria", 30)
local Cmd, Ent = pasta and pasta:WaitForChild("Comando", 10), pasta and pasta:WaitForChild("Entrada", 10)

-- (1) sela segue os ossos do crocodilo ------------------------------------------------------------------------------
local selaM = lab:WaitForChild("Crocodilo_Sela", 30)
local sela = selaM and selaM:FindFirstChildWhichIsA("MeshPart")
local par = {}
-- os ossos podem chegar ao cliente DEPOIS do script comecar: monta os pares (e acha a Coluna2) ate encontrar
local coluna2
-- 10/12 (usuario: "a sela fica parada"): com streaming a malha e os ossos da sela podem chegar DEPOIS do Model; antes a
-- malha so era procurada ao iniciar e a sela ficava parada para sempre. Agora procura ate TODOS os ossos chegarem.
-- RETORNO: studio/versao_antes_sela_agua_1012.
local selaPronta = false
local function montarPares()
	if croc:GetAttribute("PodeMontar") == false then par = {}; return true end   -- 20/12: antes do Adulto nao ha sela
	local oc = {}
	for _, d in ipairs(croc:GetDescendants()) do if d:IsA("Bone") then oc[d.Name] = d end end
	coluna2 = oc.Coluna2
	if not (sela and sela:IsDescendantOf(workspace)) then
		selaM = lab:FindFirstChild("Crocodilo_Sela"); sela = selaM and selaM:FindFirstChildWhichIsA("MeshPart")
	end
	local novo, total = {}, 0
	local function coletar(inst) for _, c in ipairs(inst:GetChildren()) do if c:IsA("Bone") then
		total += 1
		local u = oc[c.Name]; if u then table.insert(novo, {b = c, u = u, rel = u.WorldCFrame:Inverse() * c.WorldCFrame}) end
		coletar(c) end end end
	if sela then coletar(sela) end                                  -- ordem: pai antes do filho
	par = novo; selaPronta = coluna2 ~= nil and total >= 10 and #novo == total
	return selaPronta
end
local tentar = 0
RS:BindToRenderStep("SelaCrocodilo" .. SUF, Enum.RenderPriority.Last.Value + 1, function(dt)
	if not selaPronta or not par[1] or not par[1].b:IsDescendantOf(workspace) then tentar += dt; if tentar >= 0.5 then tentar = 0; montarPares() end end
	for _, p in ipairs(par) do
		local desejado = p.u.TransformedWorldCFrame * p.rel
		local pai = p.b.Parent:IsA("Bone") and p.b.Parent.TransformedWorldCFrame or p.b.Parent.CFrame
		p.b.Transform = (pai * p.b.CFrame):Inverse() * desejado
	end
end)

-- (1b) r2 20/11 "igual ao Blender": pose do cavaleiro (TODOS os clientes, para quem estiver montando/montado) ---------------
-- CavaleiroCrocodilo traz, por quadro, a rotacao delta de cada parte R15 (eixos do crocodilo). Depois do Animator, cada
-- Motor6D recebe Transform = C0^-1 * Pai^-1 * Filho * C1 (so rotacao) para as partes ficarem como no Blender. Montado
-- ("Sentado"), o LowerTorso segue a Coluna2 do crocodilo (o Root ganha o desvio da coluna), como o cavaleiro no Blender.
local CAV = game:GetService("ReplicatedStorage"):WaitForChild("CavaleiroCrocodilo", 30)
CAV = CAV and require(CAV)
local function quat(arr, k) return CFrame.new(0, 0, 0, arr[4 * k + 1], arr[4 * k + 2], arr[4 * k + 3], arr[4 * k + 4]) end
local function rotParte(a, parte, t)
	local r = a.r[parte]; if not r then return nil end
	local x = math.clamp(t * CAV.fps, 0, a.n - 1); local i = math.floor(x); local j = math.min(i + 1, a.n - 1)
	return quat(r, i):Lerp(quat(r, j), x - i)
end
-- 20/12 lote "Idades no jogo": no Anciao o caminho do cavaleiro acompanha o corpo maior (mesma conta do PoderesTeste)
local function cavP(v)
	v += croc:GetAttribute("CavDesvio") or Vector3.zero
	local e = croc:GetAttribute("CavEscala"); if typeof(e) ~= "Vector3" then return v end
	local u = math.clamp((v.Y + 0.69) / 4.36, 0, 1); local chao = -2.89 * (e.Z - 1)
	return Vector3.new(v.X * e.X, v.Y + chao + (e.Y - chao) * u, v.Z * e.Z)
end
local function ltLocal(a, t)
	local x = math.clamp(t * CAV.fps, 0, a.n - 1); local i = math.floor(x); local j = math.min(i + 1, a.n - 1); local u = x - i
	local function p(k) return Vector3.new(a.lt[3 * k + 1], a.lt[3 * k + 2], a.lt[3 * k + 3]) end
	return CFrame.new(p(i):Lerp(p(j), u)) * rotParte(a, "LowerTorso", t)
end
-- 08/12 lote "Montar e descer com realismo": AJUSTE AO CHAO REAL. A coreografia do Blender supoe chao plano no y do pivo
-- (eixos do crocodilo); com o crocodilo inclinado na duna (medido 20 graus, terreno 0,45 acima) o cavaleiro em pe ficava
-- inclinado junto, com os pes na areia, e era endireitado de uma vez ao soltar. Nas fases com os pes no chao o SERVIDOR
-- leva a HRP ao terreno real e gira em torno do ponto dos pes (PoderesTeste: ajusteChaoSrv); aqui o corpo recebe o MESMO
-- giro (peso wR) para ficar na vertical do mundo. Sobre o crocodilo o peso e 0. Mesmos pesos do servidor (pesosChao).
-- RETORNO: apagar este bloco e as linhas marcadas "giroChao".
local function suaveC(a, b, t) local u = math.clamp((t - a) / (b - a), 0, 1); return u * u * (3 - 2 * u) end
local function giroChao(acao, t, piv)
	local wR
	if acao == "Montar" or acao == "MontarDireita" then wR = 1 - suaveC(0.05, 0.38, t)
	elseif acao == "Desmontar" or acao == "DesmontarDireita" then wR = suaveC(2.85, 3.45, t) end
	if not wR or wR <= 0 then return nil end
	return CFrame.identity:Lerp(CFrame.fromRotationBetweenVectors(piv.UpVector, Vector3.yAxis), wR)
end
local juntas = {}                                                   -- [character] = lista {parte, motor} (pai antes do filho)
local ORDEM = {"LowerTorso", "UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"}
local function juntasDe(ch)
	if juntas[ch] then return juntas[ch] end
	local l = {}
	for _, nm in ipairs(ORDEM) do
		local part = ch:FindFirstChild(nm)
		if part then for _, m in ipairs(part:GetChildren()) do
			-- avatar classico = Motor6D (Part0/Part1, C0/C1); avatar novo = AnimationConstraint (Attachment0/Attachment1)
			if m:IsA("Motor6D") and m.Part1 == part then table.insert(l, {nm, m, m.Part0, m.C0, m.C1}); break end
			if m.ClassName == "AnimationConstraint" and m.Attachment1 and m.Attachment1.Parent == part and m.Attachment0 then
				table.insert(l, {nm, m, m.Attachment0.Parent, m.Attachment0.CFrame, m.Attachment1.CFrame}); break end
		end end
	end
	juntas[ch] = l; ch.AncestryChanged:Connect(function() if not ch.Parent then juntas[ch] = nil end end)
	return l
end
-- a pose animada da Coluna2 so esta atualizada na renderizacao (no PreSimulation ainda vale o repouso): guarda o desvio
-- (animada x repouso, em coordenadas do crocodilo) aqui e usa no proximo quadro (1 quadro de atraso, imperceptivel)
local colunaDesvioLocal
RS.RenderStepped:Connect(function()
	if coluna2 then local piv = croc:GetPivot(); colunaDesvioLocal = piv:Inverse() * (coluna2.TransformedWorldCFrame * coluna2.WorldCFrame:Inverse()) * piv end
end)
local colunaDesvio
-- 08/12 lote realismo: MISTURA NAS PONTAS (B media 1 quadro de tranco: entrada da subida quadril 0,13-0,22 e pes ate
-- 0,39; saida da descida um pe 0,34 = postura do Animate x postura do Blender). Nos primeiros MIST s do Montar a pose
-- do Blender entra misturada sobre a do Animate (m.Transform ja animado neste quadro); ao soltar da descida, a ultima
-- pose do Blender sai misturada em MIST s. So visual. RETORNO: apagar este bloco e as linhas marcadas "misturaPonta".
local MIST = 0.3                                                    -- saida da descida
local MIST_ENT = 0.3                                                -- entrada da subida (parte de uma FOTO fixa da pose do Animate)
local ultAcao, ultimosT, fimDesc, entradaT = nil, {}, nil, {}
-- 08/12 refacao r2 (BRACOS NA SUBIDA): o pico de 31-40 graus/quadro nas maos e antebraços vinha da SOMA de dois movimentos:
-- o alcance do Blender (quadros 1-8, ate 24 graus/quadro) e a troca cruzada de 0,3 s a partir da pose do Animate, que
-- caia em cima do alcance. Agora, ate a mao assentar no apoio (TP_BRACO), cada junta do braco vai DIRETO da pose real do
-- jogador (foto do 1o quadro) para a pose do apoio do Blender em TP_BRACO (curva suave, sem somar o alcance do Blender);
-- depois segue o Blender. O resto do corpo continua com MIST_ENT. RETORNO: apagar este bloco e as linhas "bracoSubida".
local TP_BRACO = 0.6
local BRACOS = {LeftUpperArm = true, LeftLowerArm = true, LeftHand = true, RightUpperArm = true, RightLowerArm = true, RightHand = true}
-- 10/12 NA AGUA (pedido do usuario): ao entrar na agua o cavaleiro abaixa o corpo, deita sobre o dorso e segura as placas
-- do pescoco, na frente e em cima; em terra volta a sentar. So visual (todos os clientes), por cima da pose "Sentado".
-- Estado: EstadoChao = "agua" (servidor) ou Submerso. RETORNO: apagar este bloco e as linhas marcadas "poseAgua".
local function membro(x, y, z)                                      -- parte cujo eixo -Y aponta para (x,y,z)
	local cima = -Vector3.new(x, y, z).Unit; local lado = Vector3.xAxis; lado = (lado - cima * lado:Dot(cima)).Unit
	return CFrame.fromMatrix(Vector3.zero, lado, cima, lado:Cross(cima))
end
local function rx(g) return CFrame.Angles(math.rad(g), 0, 0) end
local AGUA = {lt = Vector3.new(0, 3.05, -6.3), r = {LowerTorso = rx(-82), UpperTorso = rx(-89), Head = rx(-48)}}
-- inicio e fim (0 a 1) de cada grupo: primeiro os bracos buscam o pescoco, depois o tronco desce e as pernas esticam
local FASE = {LowerTorso = {0.15, 0.9}, UpperTorso = {0.1, 0.85}, Head = {0.2, 1}, Braco = {0, 0.75}, Perna = {0.25, 1}}
local function poseLado(s, n)                                       -- s = -1 esquerda, 1 direita
	local r = AGUA.r
	r[n .. "UpperArm"] = membro(s * -0.1, -0.25, -0.96); r[n .. "LowerArm"] = membro(s * -0.75, -0.35, -0.55); r[n .. "Hand"] = membro(s * -0.5, -0.7, -0.5)
	r[n .. "UpperLeg"] = membro(s * 0.45, -0.25, 0.85); r[n .. "LowerLeg"] = membro(s * 0.2, -0.35, 0.9); r[n .. "Foot"] = r[n .. "LowerLeg"] * rx(-50)
end
poseLado(-1, "Left"); poseLado(1, "Right")
local wAgua, wAguaEm = 0, os.clock()                                -- 0 = sentado, 1 = deitado na agua
local TEMPO_AGUA = {deita = 1.0, senta = 0.9}                       -- s [PROVISORIO]
local function pesoAgua(nm)
	local f = FASE[nm] or (nm:find("Arm") or nm:find("Hand")) and FASE.Braco or FASE.Perna
	return suaveC(f[1], f[2], wAgua)
end
local function passoAgua(acao)
	local dt = math.min(os.clock() - wAguaEm, 0.2); wAguaEm = os.clock()
	local deita = acao == "Sentado" and (croc:GetAttribute("EstadoChao") == "agua" or croc:GetAttribute("Submerso") == true)
	wAgua = math.clamp(wAgua + (deita and dt / TEMPO_AGUA.deita or -dt / TEMPO_AGUA.senta), 0, 1)
	if acao == "Montar" or acao == "MontarDireita" then wAgua = 0 end   -- na descida o corpo se ergue (sem tranco)
end
-- PreSimulation: DEPOIS das animacoes do avatar (Animate/Animator) e antes da fisica; no RenderStepped o Animator sobrescrevia
RS.PreSimulation:Connect(function()
	if not CAV then return end
	local uid = croc:GetAttribute("CavaleiroUserId"); local acao = croc:GetAttribute("CavAcao")
	if not uid or not acao or not CAV.acoes[acao] then                -- 08/12 misturaPonta (saida da descida)
		if ultAcao == "Desmontar" or ultAcao == "DesmontarDireita" then fimDesc = {t0 = os.clock(), T = ultimosT} end
		ultAcao = nil; ultimosT = {}
		if fimDesc then
			local e = os.clock() - fimDesc.t0
			if e < MIST then local u = suaveC(0, MIST, e); for m, T in pairs(fimDesc.T) do if m.Parent then m.Transform = T:Lerp(m.Transform, u) end end
			else fimDesc = nil end
		end
		return
	end
	if acao ~= ultAcao then ultimosT = {}; fimDesc = nil; entradaT = {} end; ultAcao = acao   -- 08/12 misturaPonta
	local pl = Players:GetPlayerByUserId(uid); local ch = pl and pl.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart"); if not hrp or not ch:FindFirstChild("LowerTorso") then return end
	local a = CAV.acoes[acao]
	local t = (acao == "Sentado") and 0 or (workspace:GetServerTimeNow() - (croc:GetAttribute("CavT0") or 0))
	local piv = croc:GetPivot(); local R = piv - piv.Position
	colunaDesvio = colunaDesvioLocal and (piv * colunaDesvioLocal * piv:Inverse()) or nil
	local desvio = CFrame.identity                                  -- montado: desvio da Coluna2 (animada x repouso)
	if acao == "Sentado" and colunaDesvio then desvio = colunaDesvio end
	local mundo = {}                                                -- rotacao desejada de cada parte no mundo
	local Gr = giroChao(acao, t, piv) or CFrame.identity                   -- 08/12 giroChao
	passoAgua(acao)                             -- poseAgua
	for _, nm in ipairs(ORDEM) do local q = rotParte(a, nm, t); if q and wAgua > 0 and AGUA.r[nm] then q = q:Lerp(AGUA.r[nm], pesoAgua(nm)) end   -- poseAgua
		if q then mundo[nm] = Gr * (desvio - desvio.Position) * R * q end end   -- 08/12 giroChao
	mundo.HumanoidRootPart = hrp.CFrame - hrp.CFrame.Position
	local uEnt = ((acao == "Montar" or acao == "MontarDireita") and t < MIST_ENT) and suaveC(0, MIST_ENT, t) or nil   -- 08/12 misturaPonta
	local guardar = (acao == "Desmontar" or acao == "DesmontarDireita")
	local uBr, mundoP = nil, nil                                                                   -- bracoSubida
	if (acao == "Montar" or acao == "MontarDireita") and t < TP_BRACO then
		uBr = suaveC(0, TP_BRACO, t); mundoP = {UpperTorso = rotParte(a, "UpperTorso", TP_BRACO)}
		for nm in pairs(BRACOS) do mundoP[nm] = rotParte(a, nm, TP_BRACO) end
	end
	local function por(m, T) if uEnt then entradaT[m] = entradaT[m] or m.Transform; T = entradaT[m]:Lerp(T, uEnt) end; m.Transform = T; if guardar then ultimosT[m] = T end end
	for _, jm in ipairs(juntasDe(ch)) do
		local nm, m, part0, C0, C1 = jm[1], jm[2], jm[3], jm[4], jm[5]
		local filho = mundo[nm]
		if filho then
			if nm == "LowerTorso" then
				if acao == "Sentado" then                               -- o quadril segue a coluna (posicao + rotacao)
					-- sentado, o Humanoid zera o Root a cada quadro: o cavaleiro inteiro segue a coluna pela SOLDA do assento
					-- (so neste cliente, visual; o servidor continua dono da regra)
					local lt = desvio * (piv * CFrame.new(cavP(ltLocal(a, 0).Position)) * ltLocal(a, 0).Rotation)   -- 07/12 P1: sela andou
					if wAgua > 0 then                                       -- poseAgua: o quadril desce e recua um pouco, deitado
						local s0 = ltLocal(a, 0); local u = pesoAgua("LowerTorso")
						lt = desvio * (piv * CFrame.new(cavP(s0.Position:Lerp(AGUA.lt, u))) * s0.Rotation:Lerp(AGUA.r.LowerTorso, u))
					end
					local seat = croc:FindFirstChild("Assento_Sela"); local w = seat and seat:FindFirstChild("SeatWeld")
					if w and w.Part1 == hrp then w.C0 = seat.CFrame:Inverse() * (lt * C1 * C0:Inverse()); w.C1 = CFrame.identity end
					m.Transform = CFrame.identity
				else
					local paiR = mundo.HumanoidRootPart
					por(m, (C0 - C0.Position):Inverse() * paiR:Inverse() * filho * (C1 - C1.Position))   -- 08/12 misturaPonta
				end
			else
				local pai = part0 and mundo[part0.Name]
				local paiP = uBr and BRACOS[nm] and part0 and mundoP[part0.Name]                    -- bracoSubida
				if paiP and mundoP[nm] then
					entradaT[m] = entradaT[m] or m.Transform
					m.Transform = entradaT[m]:Lerp((C0 - C0.Position):Inverse() * paiP:Inverse() * mundoP[nm] * (C1 - C1.Position), uBr)
				elseif pai then por(m, (C0 - C0.Position):Inverse() * pai:Inverse() * filho * (C1 - C1.Position)) end   -- 08/12 misturaPonta
			end
		end
	end
end)

-- (2) cavaleiro: intencao -> servidor + HUD da montaria -------------------------------------------------------------
-- 27/11 INTERFACE responsiva: layout pela AREA SEGURA (ScreenInsets = CoreUISafeInsets) e pelo tamanho real dela;
-- recalcula ao mudar tamanho/orientacao/entrada. Celular: Mordida grande no canto inferior direito + arco (Emboscada,
-- Submersao/Emergir, Cauda); Correr ao lado; Descer no alto a direita. PC: barra compacta com teclas 1-4, Shift e E.
-- 28/11 INTERFACE VIBRANTE (pedido do usuario: "mais vibrante, mais emocao, bonito de se ver"): fantasia aquatica com
-- esmeralda, turquesa/ciano e ambar dourado; cada poder com sua cor (linguagem de interface, nao muda elemento/dano);
-- botoes com gradiente, relevo (brilho em cima), borda trabalhada, sombra curta e ICONES desenhados (mascaras do
-- ModuleScript IconesCrocodilo -> EditableImage; se nao houver, cai nos tracos simples). Feedback: aperto imediato,
-- anel girando so no poder que o SERVIDOR confirma em andamento (PoderAtivo), acendimento ao voltar ao pronto, tremida
-- curta + cor no botao recusado (sem tremer camera nem piscar a tela). Sem recarga no servidor = sem anel de recarga.
-- "Reduzir movimento" do Roblox (GuiService.ReducedMotionEnabled) desliga tremida e giro.
-- 28/11 HUD COMPACTO (usuario jogou no celular fisico: tela poluida): arte dos poderes -25% (area de toque >= 48 mantida,
-- folga transparente pequena), base escura leve + icone colorido (cor cheia so apertado/em uso), nomes como etiqueta
-- (ajuda aberta ou breve ao acionar), Correr redondo acima do analogico, Descer/? menores, indicador fino so quando
-- importa (agua/submerso/energia), presa ao alcance some sozinha. Mecanica intocada.
local TS = game:GetService("TweenService")
local GS = game:GetService("GuiService")
local okIc, ICONES = pcall(function() return require(script:WaitForChild("IconesCrocodilo", 5)) end)
if not okIc then ICONES = nil end
local function ehCelular()
	if not UIS.TouchEnabled then return false end
	if not UIS.KeyboardEnabled then return true end
	local ok, pi = pcall(function() return UIS.PreferredInput end)
	return ok and pi == Enum.PreferredInput.Touch
end
local function menosMovimento() local ok, v = pcall(function() return GS.ReducedMotionEnabled end); return ok and v == true end
local C3 = Color3.fromRGB
local COR = {
	fundo = C3(10, 22, 26), fundo2 = C3(16, 40, 46), creme = C3(255, 248, 232), sec = C3(186, 214, 210),
	ouro = C3(255, 200, 84), ouro2 = C3(214, 140, 36), esmeralda = C3(62, 214, 128), turquesa = C3(56, 214, 208),
	ciano = C3(84, 196, 255), terra = C3(214, 160, 70), alerta = C3(255, 104, 72), sombra = C3(0, 0, 0),
}
-- cor de cada poder: topo, base, borda (gradiente vertical + borda clara)
local PALETA = {
	agarrao = {C3(255, 196, 88), C3(206, 82, 22), C3(255, 232, 160)},     -- ambar/laranja (acao principal)
	emboscada = {C3(84, 232, 140), C3(12, 120, 78), C3(176, 255, 206)},   -- esmeralda
	submersao = {C3(70, 222, 216), C3(10, 104, 134), C3(166, 252, 246)},  -- turquesa
	cauda = {C3(96, 194, 255), C3(22, 78, 172), C3(178, 224, 255)},       -- ciano/azul
}
local PODERES = {
	{id = "agarrao", nome = "Mordida", icone = "mordida", tecla = "1"},
	{id = "emboscada", nome = "Emboscada", icone = "bote", tecla = "2"},
	{id = "submersao", nome = "Submersão", icone = "mergulho", tecla = "3"},
	{id = "cauda", nome = "Cauda", icone = "cauda", tecla = "4"},
}
local DO_SERVIDOR = {Agarrao = "agarrao", Emboscada = "emboscada", Submersao = "submersao", CaudaDeMare = "cauda", Giro = "agarrao"}
local TECLA_PODER = {[Enum.KeyCode.One] = "agarrao", [Enum.KeyCode.Two] = "emboscada", [Enum.KeyCode.Three] = "submersao", [Enum.KeyCode.Four] = "cauda"}
local correrToque = false
local CELULAR = false
local gui, ui = nil, nil                  -- ui: elementos e conexoes do HUD atual (limpos juntos ao desmontar)
local ajudaVista = false
local function souCavaleiro() return croc:GetAttribute("CavaleiroUserId") == lp.UserId end
local function montado() return souCavaleiro() and croc:GetAttribute("FaseMontaria") == "montado" end

-- pecas basicas ----------------------------------------------------------------------------------------------------------
local function novo(classe, props, pai)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	if pai then o.Parent = pai end
	return o
end
local function cantos(o, r) novo("UICorner", {CornerRadius = r}, o) end
local function contorno(o, cor, esp, transp) return novo("UIStroke", {Color = cor, Thickness = esp, Transparency = transp or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end
local function gradiente(o, a, b, rot) return novo("UIGradient", {Color = ColorSequence.new(a, b), Rotation = rot or 90}, o) end
local function texto(pai, props)
	local t = novo("TextLabel", {BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextColor3 = COR.creme, TextSize = 14}, pai)
	for k, v in pairs(props) do t[k] = v end
	return t
end
-- 02/12 (usuario: "coloque icones nos botoes de poderes ... envie como imagem"): os 14 icones (mesmas mascaras de
-- ui/gerar_icones.py, PNG 128x128 branco + alfa) ENVIADOS como imagens da conta 4975569556 (ids da IMAGEM, resolvidos do
-- decal). Ordem: desenho (EditableImage ou traco) ate a imagem enviada CARREGAR. RETORNO: esvaziar IMAGENS.
local IMAGENS = {
	mordida = "rbxassetid://101951907624274", bote = "rbxassetid://136299150335246", mergulho = "rbxassetid://140513979673058",
	emergir = "rbxassetid://90843475623475", cauda = "rbxassetid://75885164153942", correr = "rbxassetid://106439300482766",
	descer = "rbxassetid://108718570240126", emblema = "rbxassetid://73034310311022", energia = "rbxassetid://93262438982790",
	alvo = "rbxassetid://73644091922643", alerta = "rbxassetid://105717279839686", info = "rbxassetid://120587590877633",
	espera = "rbxassetid://123535037421763", ajuda = "rbxassetid://131077296236879",
}
-- 02/12 RESERVA (revisao: a imagem cadastrada era usada sem conferir se carregou): o icone nasce com o DESENHO de antes
-- (EditableImage; se faltar, traco simples) e so troca para a imagem enviada quando ela CARREGA (PreloadAsync = Success);
-- se falhar, o desenho fica. Vale tambem para Submersao <-> Emergir (so aplica se o icone ainda pedir o mesmo nome).
local CP = game:GetService("ContentProvider")
local function aplicarEnviada(q, nome)
	local id = IMAGENS[nome]; if not id then return end
	task.spawn(function()
		local ok = false
		local teste = Instance.new("ImageLabel"); teste.Image = id   -- pela imagem (o id em texto puro e buscado como outro tipo e falha)
		pcall(function() CP:PreloadAsync({teste}, function(_, st) ok = (st == Enum.AssetFetchStatus.Success) end) end)
		teste:Destroy()
		if not (ok and q.Parent and q:GetAttribute("Nome") == nome) then
			if q.Parent then q:SetAttribute("Fonte", "desenho (imagem " .. (ok and "trocada" or "falhou") .. ")") end
			return
		end
		local im = q:FindFirstChild("Img")
		if im and not im:IsA("ImageLabel") then                     -- reserva era o traco simples: vira imagem na mesma cor
			local cor = im.BackgroundColor3; im:Destroy()
			im = novo("ImageLabel", {Name = "Img", BackgroundTransparency = 1, ImageColor3 = cor, Size = UDim2.fromScale(1, 1), ZIndex = 3}, q)
		end
		for _, o in ipairs(q:GetChildren()) do if o:IsA("ImageLabel") then o.Image = id end end
		q:SetAttribute("Fonte", "enviada")
	end)
end
-- icone desenhado com sombra curta; se o recurso faltar, um traco simples; depois, a imagem enviada (se carregar)
local function icone(nome, pai, cor, sombra)
	local q = novo("Frame", {Name = "Icone", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5)}, pai)
	novo("UIAspectRatioConstraint", {AspectRatio = 1}, q)
	q:SetAttribute("Nome", nome); q:SetAttribute("Fonte", "desenho")
	local c = ICONES and ICONES.conteudo(nome)
	if c then
		if sombra ~= false then
			novo("ImageLabel", {Name = "Sombra", BackgroundTransparency = 1, ImageContent = c, ImageColor3 = COR.sombra, ImageTransparency = 0.45,
				Size = UDim2.fromScale(1, 1), Position = UDim2.new(0, 0, 0.045, 0), ZIndex = 2}, q)
		end
		novo("ImageLabel", {Name = "Img", BackgroundTransparency = 1, ImageContent = c, ImageColor3 = cor or COR.creme, Size = UDim2.fromScale(1, 1), ZIndex = 3}, q)
	else
		local f = novo("Frame", {Name = "Img", BackgroundColor3 = cor or COR.creme, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.6, 0.6), ZIndex = 3}, q)
		cantos(f, UDim.new(0.3, 0))
	end
	aplicarEnviada(q, nome)
	return q
end
local function trocarIcone(q, nome, cor)                       -- Submersao <-> Emergir
	q:SetAttribute("Nome", nome); q:SetAttribute("Fonte", "desenho")
	local c = ICONES and ICONES.conteudo(nome)
	if c then for _, o in ipairs(q:GetChildren()) do if o:IsA("ImageLabel") then o.ImageContent = c end end end
	if cor and q:FindFirstChild("Img") and q.Img:IsA("ImageLabel") then q.Img.ImageColor3 = cor end
	aplicarEnviada(q, nome)
end

-- botao com resposta imediata ao toque; o envio e pelo Activated (um por gesto, toque ou clique)
local function botaoBase(props, aoAtivar, aoApertar)
	local b = novo("TextButton", {AutoButtonColor = false, Text = "", BackgroundColor3 = C3(255, 255, 255), BackgroundTransparency = 1, BorderSizePixel = 0, Selectable = true}, nil)
	for k, v in pairs(props) do b[k] = v end
	-- 28/11: o "afundar" encolhe so a ARTE; encolher o botao inteiro tirava a borda de baixo do dedo e o toque na borda se perdia
	local function aperta(v)
		local a = b:FindFirstChild("Arte")
		local esc = a and (a:FindFirstChild("Aperto") or novo("UIScale", {Name = "Aperto", Scale = 1}, a))
		if esc then TS:Create(esc, TweenInfo.new(v and 0.06 or 0.12, Enum.EasingStyle.Quad), {Scale = v and 0.92 or 1}):Play() end
		if aoApertar then aoApertar(v) end
	end
	table.insert(ui.cons, b.InputBegan:Connect(function(io)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then aperta(true) end
	end))
	table.insert(ui.cons, b.InputEnded:Connect(function() aperta(false) end))
	table.insert(ui.cons, b.Activated:Connect(function() aperta(false); aoAtivar(b) end))
	return b
end
-- 28/11 HUD COMPACTO: a area de toque (o botao, transparente) pode passar um pouco da ARTE visivel (filha "Arte")
local function arte(b, raio)
	local a = novo("Frame", {Name = "Arte", BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.3, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1)}, b)
	cantos(a, raio)
	return a
end

-- aviso unico no alto (substitui o anterior; tipo pela cor E pelo icone; texto simples) ------------------------------------
local TIPOS = {recusa = {COR.alerta, "alerta"}, alcance = {COR.ouro, "alvo"}, espera = {COR.ouro, "espera"}, info = {COR.turquesa, "info"}}
local function classificar(txt)
	local t = string.lower(tostring(txt))
	if t:find("recusado: so o cavaleiro") then return "Só o cavaleiro controla", "recusa" end
	if t:find("aguarde") then return "Aguarde um instante", "espera" end
	if t:find("ocupado") then return "Aguarde: um poder já está em andamento", "espera" end
	if t:find("obst") then return "Obstáculo à frente", "recusa" end
	if t:find("raso demais") then return "Água rasa demais para submergir", "recusa" end
	if t:find("raso à frente") or t:find("raso a frente") then return "Água rasa à frente — use Emergir", "info" end
	if t:find("sem água") or t:find("sem agua") or t:find("fora_da_agua") or t:find("precisa sair da") then return "Precisa estar na água", "recusa" end
	if t:find("fora_da_janela") or t:find("só até") then return "Emboscada: no raso ou logo após emergir", "recusa" end
	if t:find("sem_energia") or t:find("energia") and t:find("sem") then return "Sem energia", "recusa" end
	if t:find("no vazio") and t:find("da boca") then
		local nome = tostring(txt):match("vazio: ([%w_]+) a") or "a presa"
		return "Fora de alcance: " .. string.gsub(nome, "_", " "), "alcance"
	end
	if t:find("nenhuma presa") or t:find("sem_alvo") or t:find("sem alvo") then return "Nenhuma presa à frente", "recusa" end
	if t:find("a boca não alcança") or t:find("a boca nao alcanca") then return "Fora de alcance", "alcance" end
	if t:find("iniciado") or t:find("emergindo") or t:find("bote") or t:find("mordida andando") then return nil end   -- confirmado pelo servidor
	if t:find("cancelado") then return nil end
	return (#tostring(txt) > 60) and (string.sub(tostring(txt), 1, 57) .. "...") or tostring(txt), "info"
end
local function recusaNoBotao(id)                                  -- tremida curta + borda vermelha so no botao pedido
	local r = ui and ui.poderes[id]; if not r then return end
	r.st.Color = COR.alerta; r.st.Thickness = 2.5; r.st.Transparency = 0
	if not menosMovimento() then
		local p0 = UDim2.fromScale(0.5, 0.5); local dx = math.max(3, math.floor(r.arte.AbsoluteSize.X * 0.05))
		task.spawn(function()
			for _, k in ipairs({1, -1, 0.6, -0.6, 0}) do
				if not (ui and ui.poderes[id] == r) then return end
				r.arte.Position = p0 + UDim2.fromOffset(dx * k, 0); task.wait(0.045)
			end
		end)
	end
	task.delay(0.45, function() if ui and ui.poderes[id] == r then ui.reatualizar() end end)
end
local function abaTestes()                                         -- aba do painel de teste (so existe no place de teste)
	local pc = lp.PlayerGui:FindFirstChild("PainelCrocodilo"); local ab = pc and pc:FindFirstChild("Aba")
	return (ab and ab.Visible and pc.Enabled) and ab or nil
end
local function aviso(txt, tipo)
	if not ui or not txt then return end
	local a = ui.aviso; local agora = os.clock()
	if ui.ultAviso == txt and agora - (ui.tAviso or 0) < 1.2 then return end      -- mesma mensagem (resposta + efeito) = uma so
	ui.ultAviso = txt; ui.tAviso = agora; ui.nAviso += 1; local meu = ui.nAviso
	local t = TIPOS[tipo] or TIPOS.info
	a.Faixa.BackgroundColor3 = t[1]; a.Texto.Text = txt; a.Contorno.Color = t[1]
	if a.Selo:FindFirstChild("Icone") then a.Selo.Icone:Destroy() end
	local ic = icone(t[2], a.Selo, t[1], false); ic.Position = UDim2.fromScale(0.5, 0.5); ic.Size = UDim2.fromScale(1, 1)
	-- no alto, entre o status (se visivel) e o grupo do alto a direita; se nao couber, logo abaixo
	local A, base = gui.AbsoluteSize, gui.AbsolutePosition
	local esq = ui.status.Visible and (ui.status.AbsolutePosition.X + ui.status.AbsoluteSize.X - base.X) or (ui.margem or 12)
	local dir = ui.btnAjuda.AbsolutePosition.X - base.X
	local ab = abaTestes(); if ab then dir = math.min(dir, ab.AbsolutePosition.X - base.X) end
	local larg = math.min(esq, A.X - dir) * 2
	local livre = A.X - larg - 16
	local e = ui.escala or 1
	local y
	if livre >= 200 then
		y = ui.margem and ui.margem * 0.6 or 8; a.Texto.UISizeConstraint.MaxSize = Vector2.new((math.min(380 * e, livre) - 44 * e) / e, 200)
	else
		y = (ui.status.Visible and (ui.status.AbsolutePosition.Y + ui.status.AbsoluteSize.Y - base.Y) or (ui.btnAjuda.AbsolutePosition.Y + ui.btnAjuda.AbsoluteSize.Y - base.Y)) + 6
		a.Texto.UISizeConstraint.MaxSize = Vector2.new((math.min(380 * e, A.X - 32) - 44 * e) / e, 200)
	end
	local ap = a:FindFirstChild("Aparecer")
	if menosMovimento() or not ap then a.Position = UDim2.new(0.5, 0, 0, y); ap = nil
	else a.Position = UDim2.new(0.5, 0, 0, y - 6); TS:Create(a, TweenInfo.new(0.14, Enum.EasingStyle.Quad), {Position = UDim2.new(0.5, 0, 0, y)}):Play() end
	a.Visible = true
	task.delay(math.clamp(1.6 + #txt * 0.04, 2.2, 3.6), function() if ui and ui.nAviso == meu then a.Visible = false end end)
	if tipo == "recusa" or tipo == "alcance" then if ui.pedido and os.clock() - (ui.tPedido or 0) < 1.5 then recusaNoBotao(ui.pedido) end end
end

-- aparencia dos poderes: base escura leve + icone colorido; cor cheia SO apertado ou em uso -------------------------------
local function pintar(r)
	local cheio = r.apertado or r.destaque
	r.arte.BackgroundColor3 = cheio and C3(255, 255, 255) or COR.fundo
	r.arte.BackgroundTransparency = cheio and 0 or 0.3
	r.cor.Enabled = cheio == true
	local im = r.ic:FindFirstChild("Img"); if im and im:IsA("ImageLabel") then im.ImageColor3 = cheio and COR.fundo or r.pal[1] end
end
local function mostrarNome(r)                                      -- celular: nome breve num rotulo unico ACIMA do bloco (nunca sobre outro botao)
	if not CELULAR or not ui or not ui.rotulo then return end
	ui.nRot = (ui.nRot or 0) + 1; local n = ui.nRot
	ui.rotulo.Text = r.nome.Text; ui.rotulo.TextColor3 = r.pal[1]; ui.rotulo.Visible = true
	task.delay(1.1, function() if ui and ui.nRot == n then ui.rotulo.Visible = false end end)
end

-- montagem ---------------------------------------------------------------------------------------------------------------
local function construir()
	CELULAR = ehCelular()
	ui = {cons = {}, poderes = {}, nAviso = 0}
	gui = novo("ScreenGui", {Name = "HUD_MontariaCrocodilo" .. SUF, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, DisplayOrder = 5})
	-- indicador fino (alto a esquerda): so aparece na agua/submerso/energia gasta, ou alguns segundos quando surge presa
	local st = novo("Frame", {Name = "Status", BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.3, AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(0, 0), Visible = false}, gui)
	cantos(st, UDim.new(0, 10)); contorno(st, COR.turquesa, 1, 0.55)
	novo("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 9)}, st)
	novo("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, st)
	local l1 = novo("Frame", {Name = "Estado", BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0), LayoutOrder = 1}, st)
	novo("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, l1)
	local chIc = icone("mergulho", l1, COR.turquesa, false); chIc.Size = UDim2.fromOffset(16, 16); chIc.LayoutOrder = 1
	texto(l1, {Name = "Texto", Text = "", TextSize = 12, Font = Enum.Font.GothamBlack, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 16), LayoutOrder = 2,
		TextStrokeTransparency = 0.6})
	local trilho = novo("Frame", {Name = "Trilho", BackgroundColor3 = C3(4, 12, 14), BorderSizePixel = 0, Size = UDim2.fromOffset(64, 6), LayoutOrder = 3, Visible = false}, l1)
	cantos(trilho, UDim.new(0.5, 0)); contorno(trilho, C3(60, 120, 120), 1, 0.4)
	local barra = novo("Frame", {Name = "Barra", BackgroundColor3 = COR.turquesa, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1)}, trilho); cantos(barra, UDim.new(0.5, 0))
	texto(l1, {Name = "Valor", Text = "", TextSize = 12, Font = Enum.Font.GothamBlack, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 16), LayoutOrder = 4, Visible = false})
	local presa = novo("Frame", {Name = "Presa", BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.fromOffset(0, 0), LayoutOrder = 2, Visible = false}, st)
	novo("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, presa)
	local pa = icone("alvo", presa, COR.ouro, false); pa.Size = UDim2.fromOffset(15, 15); pa.LayoutOrder = 1
	local pt = texto(presa, {Name = "Texto", Text = "", TextSize = 12, Font = Enum.Font.GothamBold, TextColor3 = COR.ouro, AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 16), LayoutOrder = 2, TextTruncate = Enum.TextTruncate.AtEnd, TextStrokeTransparency = 0.6})
	novo("UISizeConstraint", {MaxSize = Vector2.new(190, 16)}, pt)
	ui.status = st
	-- aviso unico (alto, centro): faixa colorida + icone + texto
	local av = novo("Frame", {Name = "Aviso", BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.12, AutomaticSize = Enum.AutomaticSize.XY,
		AnchorPoint = Vector2.new(0.5, 0), Visible = false, ZIndex = 8}, gui)
	cantos(av, UDim.new(0, 10))
	local ac = contorno(av, COR.alerta, 1.5, 0.1); ac.Name = "Contorno"
	novo("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12)}, av)
	novo("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, av)
	local fx = novo("Frame", {Name = "Faixa", BackgroundColor3 = COR.alerta, Size = UDim2.fromOffset(3, 18), LayoutOrder = 0, ZIndex = 8}, av); cantos(fx, UDim.new(0.5, 0))
	novo("Frame", {Name = "Selo", BackgroundTransparency = 1, Size = UDim2.fromOffset(18, 18), LayoutOrder = 1, ZIndex = 8}, av)
	texto(av, {Name = "Texto", Text = "", TextSize = 13, Font = Enum.Font.GothamBold, AutomaticSize = Enum.AutomaticSize.XY, TextWrapped = true, LayoutOrder = 2, ZIndex = 8})
	novo("BoolValue", {Name = "Aparecer"}, av)
	ui.aviso = av
	-- poderes: area de toque transparente + arte escura leve, contorno fino e icone na cor do poder
	for _, p in ipairs(PODERES) do
		local cor = PALETA[p.id]
		local r
		local b = botaoBase({Name = "Poder_" .. p.id}, function()
			if Cmd then ui.pedido = p.id; ui.tPedido = os.clock(); Cmd:FireServer("poder", p.id) end
			if r then mostrarNome(r) end
		end, function(v) if r then r.apertado = v; pintar(r) end end)
		local a = arte(b, UDim.new(0.3, 0))
		local g = gradiente(a, cor[1], cor[2], 90); g.Name = "Cor"; g.Enabled = false
		local stroke = contorno(a, cor[1], 1.5, 0.2)
		local sg = gradiente(stroke, COR.ouro, C3(255, 255, 255), 90); sg.Name = "Brilho"; sg.Enabled = false
		local ic = icone(p.icone, a, cor[1], false)
		local nome = texto(b, {Name = "Nome", Text = p.nome, Font = Enum.Font.GothamBlack, TextSize = 12, AnchorPoint = Vector2.new(0.5, 1), ZIndex = 7,
			TextStrokeTransparency = 0.45, TextStrokeColor3 = C3(0, 0, 0)})
		if CELULAR then                                               -- etiqueta sobre o botao (ajuda aberta ou breve ao acionar)
			nome.BackgroundColor3 = COR.fundo; nome.BackgroundTransparency = 0.2; nome.AutomaticSize = Enum.AutomaticSize.X; nome.Visible = false
			cantos(nome, UDim.new(0, 6)); novo("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, nome)
		end
		local tecla = novo("Frame", {Name = "Tecla", BackgroundColor3 = COR.fundo, Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(4, 4), Visible = false, ZIndex = 5}, a)
		cantos(tecla, UDim.new(0, 5)); contorno(tecla, COR.ouro, 1, 0.2)
		texto(tecla, {Name = "T", Text = p.tecla, TextSize = 11, Font = Enum.Font.GothamBlack, TextColor3 = COR.ouro, Size = UDim2.fromScale(1, 1), ZIndex = 5})
		local selo = novo("Frame", {Name = "Ativo", BackgroundColor3 = COR.ouro, AnchorPoint = Vector2.new(0.5, 0.5), AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 15), Visible = false, ZIndex = 6}, b)
		cantos(selo, UDim.new(0.5, 0)); contorno(selo, COR.fundo, 1, 0)
		novo("UIPadding", {PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, selo)
		texto(selo, {Name = "Texto", Text = "ATIVO", TextSize = 10, Font = Enum.Font.GothamBlack, TextColor3 = COR.fundo, AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1), ZIndex = 6})
		local veu = novo("Frame", {Name = "Veu", BackgroundColor3 = COR.fundo, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5}, a)
		cantos(veu, UDim.new(0.3, 0))
		r = {b = b, arte = a, st = stroke, stg = sg, cor = g, ic = ic, nome = nome, tecla = tecla, ativo = selo, veu = veu, def = p, pal = cor}
		ui.poderes[p.id] = r
		b.Parent = gui
	end
	-- Correr: botao redondo pequeno perto do analogico (celular) ou depois da barra (PC); estado por realce + texto ao lado
	local bc = botaoBase({Name = "Btn_Correr"}, function() correrToque = not correrToque; ui.reatualizar() end)
	local acr = arte(bc, UDim.new(0.5, 0))
	local gcr = gradiente(acr, C3(255, 222, 130), COR.ouro2, 90); gcr.Name = "Cor"; gcr.Enabled = false
	local scr = contorno(acr, COR.ouro, 1.5, 0.2)
	local icr = icone("correr", acr, COR.ouro, false); icr.Position = UDim2.fromScale(0.5, 0.5); icr.Size = UDim2.fromScale(0.6, 0.6)
	local tcr = texto(bc, {Name = "Nome", Text = "Correr", TextSize = 12, Font = Enum.Font.GothamBlack, TextColor3 = COR.sec, AnchorPoint = Vector2.new(1, 0.5),
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 16), TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.4})
	bc.Parent = gui
	ui.correr = {b = bc, arte = acr, g = gcr, st = scr, ic = icr, t = tcr}
	-- Descer (pilula curta) e ajuda "?" no alto a direita, longe dos ataques
	local bd = botaoBase({Name = "Btn_Descer"}, function() if Cmd then Cmd:FireServer("desmontar") end end)
	local ad = arte(bd, UDim.new(0.5, 0)); contorno(ad, COR.turquesa, 1.5, 0.3)
	icone("descer", ad, COR.turquesa, false)
	texto(ad, {Name = "Nome", Text = "Descer", TextSize = 13, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left})
	bd.Parent = gui; ui.descer = bd
	local bq = botaoBase({Name = "Btn_Ajuda"}, function() ui.ajuda.Visible = not ui.ajuda.Visible end)
	local aq = arte(bq, UDim.new(0.5, 0)); contorno(aq, COR.turquesa, 1.5, 0.3)
	local iq = icone("ajuda", aq, COR.turquesa, false); iq.Position = UDim2.fromScale(0.5, 0.5); iq.Size = UDim2.fromScale(0.58, 0.58)
	bq.Parent = gui; ui.btnAjuda = bq
	local aj = novo("TextButton", {Name = "Ajuda", Text = "", AutoButtonColor = false, BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.08, AutomaticSize = Enum.AutomaticSize.Y,
		AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 10}, gui)
	cantos(aj, UDim.new(0, 12)); contorno(aj, COR.turquesa, 1.5, 0.3)
	novo("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14)}, aj)
	novo("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, aj)
	local linhas = CELULAR and {
		{"Montaria do Crocodilo Primordial", COR.ouro},
		{"Mover: analógico · Câmera: arraste a tela"},
		{"Correr: botão redondo acima dos poderes · Descer: no alto à direita"},
		{"Submersão: toque de novo para Emergir · toque aqui ou em ? para fechar", COR.sec},
	} or {
		{"Montaria do Crocodilo Primordial", COR.ouro},
		{"Mover: W A S D · Câmera: mouse"},
		{"1 Mordida · 2 Emboscada · 3 Submersão (de novo = Emergir) · 4 Cauda de Maré"},
		{"Shift: correr · E: descer"},
		{"Clique aqui ou em ? para fechar esta ajuda", COR.sec},
	}
	for i, l in ipairs(linhas) do
		texto(aj, {Text = l[1], TextColor3 = l[2] or COR.creme, Font = i == 1 and Enum.Font.GothamBlack or Enum.Font.GothamMedium, TextSize = i == 1 and 15 or 13,
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i, ZIndex = 10})
	end
	if CELULAR then                                               -- 29/11: legenda icone + nome (identifica os poderes sem etiquetas sobre os botoes)
		local lg = novo("Frame", {Name = "Legenda", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), LayoutOrder = 2, ZIndex = 10}, aj)
		novo("UIGridLayout", {CellSize = UDim2.new(0.5, -4, 0, 24), CellPadding = UDim2.fromOffset(8, 4), SortOrder = Enum.SortOrder.LayoutOrder}, lg)
		for i, p in ipairs(PODERES) do
			local it = novo("Frame", {Name = p.id, BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 10}, lg)
			local ic = icone(p.icone, it, PALETA[p.id][1], false); ic.Size = UDim2.fromOffset(22, 22); ic.Position = UDim2.new(0, 11, 0.5, 0); ic.ZIndex = 10
			for _, o in ipairs(ic:GetDescendants()) do if o:IsA("GuiObject") then o.ZIndex = 10 end end
			texto(it, {Text = p.nome, TextSize = 13, Font = Enum.Font.GothamBold, TextColor3 = COR.creme, Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -28, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10})
		end
	end
	-- o proprio cartao e um botao: tocar nele fecha e o toque NAO passa para tras
	table.insert(ui.cons, aj.Activated:Connect(function() aj.Visible = false end))
	ui.ajuda = aj
	-- rotulo unico do poder tocado (celular): acima do bloco de poderes
	ui.rotulo = texto(gui, {Name = "Rotulo", Text = "", TextSize = 13, Font = Enum.Font.GothamBlack, BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.25,
		AnchorPoint = Vector2.new(1, 1), AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), Visible = false, ZIndex = 9, TextStrokeTransparency = 0.5})
	cantos(ui.rotulo, UDim.new(0, 6)); novo("UIPadding", {PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)}, ui.rotulo)
	gui.Parent = lp:WaitForChild("PlayerGui")
	-- 02/12 (usuario: "nao quero um tutorial ao montar"): a ajuda NAO abre sozinha; so pelo "?". RETORNO: Crocodilo_ANTES_ChaoBotoes.
end

-- disposicao pela area segura real (gui.AbsoluteSize ja desconta entalhe/barras/barra do Roblox) -------------------------
local function caixaDe(o) return {o.AbsolutePosition.X, o.AbsolutePosition.Y, o.AbsolutePosition.X + o.AbsoluteSize.X, o.AbsolutePosition.Y + o.AbsoluteSize.Y} end
local function dispor()
	if not gui or not ui then return end
	local A = gui.AbsoluteSize; local W, H = A.X, A.Y
	if W < 50 or H < 50 then return end
	local menor = math.min(W, H)
	local s = math.clamp(menor / 390, 0.95, 1.3)                   -- escala pelo lado menor (alvo minimo nunca abaixo de 48)
	local M = math.floor((menor <= 420 and 12 or 22) * s)          -- margem da borda segura (entalhe ja descontado pela area segura)
	local gap = math.floor(6 * s)
	local P = math.max(2, math.floor(3 * s))                        -- folga da area de toque em volta da arte
	local function escala(o) local u = o:FindFirstChild("Escala") or novo("UIScale", {Name = "Escala"}, o); u.Scale = s end
	escala(ui.status); escala(ui.aviso); escala(ui.ajuda); ui.escala = s; ui.margem = M
	ui.status.Position = UDim2.fromOffset(M, math.floor(M * 0.6))
	do                                                          -- 20/12: abaixo da pata dos animais (a missao fixada fica ao lado dela)
		local ma = gui.Parent and gui.Parent:FindFirstChild("MeusAnimais"); local pata = ma and ma:FindFirstChild("Btn_MeusAnimais", true)
		if pata and pata.Visible then local q = pata.AbsolutePosition - gui.AbsolutePosition; ui.status.Position = UDim2.fromOffset(math.floor(q.X), math.floor(q.Y + pata.AbsoluteSize.Y + 8)) end
	end
	-- Descer/"?" no alto a direita; em telas altas descem abaixo da faixa onde o Roblox mostra notificacoes
	local q = math.max(48, math.floor(44 * s))
	local dW, dH = math.floor(100 * s), math.max(48, math.floor(44 * s))
	local yDir = math.floor(M * 0.6)
	if H >= 600 then yDir = yDir + math.floor(84 * s) end
	ui.descer.Size = UDim2.fromOffset(dW, dH); ui.descer.Position = UDim2.fromOffset(W - M - dW, yDir)
	local ad = ui.descer.Arte; ad.Size = UDim2.new(1, -2 * P, 1, -2 * P)
	ad.Icone.Size = UDim2.fromOffset(math.floor(18 * s), math.floor(18 * s)); ad.Icone.Position = UDim2.new(0, math.floor(17 * s), 0.5, 0)
	ad.Nome.TextSize = math.floor(13 * s); ad.Nome.Position = UDim2.fromOffset(math.floor(31 * s), 0); ad.Nome.Size = UDim2.new(1, -math.floor(33 * s), 1, 0)
	ui.btnAjuda.Size = UDim2.fromOffset(q, q); ui.btnAjuda.Position = UDim2.fromOffset(W - M - dW - gap - q, yDir + (dH - q) / 2)
	ui.btnAjuda.Arte.Size = UDim2.new(1, -2 * P - 4, 1, -2 * P - 4)
	ui.aviso.Texto.TextWrapped = true; ui.aviso.Texto.Size = UDim2.fromOffset(0, 0); ui.aviso.Texto.AutomaticSize = Enum.AutomaticSize.XY
	if not ui.aviso.Texto:FindFirstChild("UISizeConstraint") then novo("UISizeConstraint", {MaxSize = Vector2.new(340, 200)}, ui.aviso.Texto) end
	ui.ajuda.Size = UDim2.fromOffset(math.floor(math.min(440 * s, W - 2 * M) / s), 0); ui.ajuda.Position = UDim2.fromScale(0.5, 0.45)
	-- analogico do Roblox: canto inferior esquerdo (zona reservada, nada nosso entra nela)
	ui.zonaAnalogico = {0, H - math.min(H * 0.5, 240 * s), math.min(W * 0.42, 250 * s), H}
	do                                                             -- area REAL onde o analogico dinamico do Roblox pode nascer (se existir)
		local tg = lp.PlayerGui:FindFirstChild("TouchGui"); local f = tg and tg:FindFirstChild("DynamicThumbstickFrame", true)
		if f and f.Visible and f.AbsoluteSize.Y > 10 then
			local z = ui.zonaAnalogico; local o = gui.AbsolutePosition
			z[2] = math.min(z[2], f.AbsolutePosition.Y - o.Y); z[3] = math.max(z[3], math.min(f.AbsolutePosition.X + f.AbsoluteSize.X - o.X, W * 0.5))   -- no retrato o Roblox estende a area pela largura toda: vale a metade do anel
		end
	end
	for _, r in pairs(ui.poderes) do r.tecla.Visible = not CELULAR end
	local function poe(r, cx, cy, toque, desenho)
		r.b.Size = UDim2.fromOffset(toque, toque); r.b.Position = UDim2.fromOffset(cx - toque / 2, cy - toque / 2); r.base = r.b.Position
		local pad = (toque - desenho) / 2
		r.arte.Size = UDim2.new(1, -2 * pad, 1, -2 * pad)
		r.tecla.Size = UDim2.fromOffset(math.floor(15 * s), math.floor(15 * s)); r.tecla.T.TextSize = math.floor(10 * s)
		r.ativo.Size = UDim2.fromOffset(0, math.floor(15 * s)); r.ativo.Texto.TextSize = math.floor(10 * s)
		if CELULAR then
			r.ic.Position = UDim2.fromScale(0.5, 0.5); r.ic.Size = UDim2.fromScale(0.66, 0.66)
			r.nome.Visible = false                                       -- nome: rotulo unico ao tocar + legenda na ajuda
			r.ativo.Position = UDim2.new(0.5, 0, 1, -pad)              -- selo embaixo
		else
			r.ic.Position = UDim2.fromScale(0.5, 0.42); r.ic.Size = UDim2.fromScale(0.58, 0.58)
			r.nome.TextSize = math.floor(11 * s); r.nome.Size = UDim2.new(1, -2 * pad - 2, 0, r.nome.TextSize + 2); r.nome.Position = UDim2.new(0.5, 0, 1, -pad - math.floor(3 * s))
			r.nome.Visible = true
			r.ativo.Position = UDim2.new(0.5, 0, 0, pad)
		end
	end
	local cr = ui.correr
	if CELULAR then
		-- 28/11 compacto: arte 72*s (Mordida) e 56*s (antes 96*s e 74*s = -25%/-24%); toque = arte + folga, nunca < 48
		local A1, A2 = math.floor(72 * s), math.floor(56 * s)
		local T1, T2 = A1 + 2 * P, math.max(48, A2 + 2 * P)
		local cx, cy = W - M - T1 / 2, H - M - T1 / 2                   -- centro da Mordida
		local R = math.max(T1 / 2 + T2 / 2 + gap, (T2 + gap) / (2 * math.sin(math.rad(22.5))))
		local pos = {agarrao = {cx, cy, T1, A1}}
		local Rd = math.max(R, (T1 / 2 + T2 / 2 + gap) / math.cos(math.rad(45)))   -- diagonal: caixas nao se cruzam no canto
		for id, ang in pairs({emboscada = 180, submersao = 135, cauda = 90}) do
			local a = math.rad(ang); local r = ang == 135 and Rd or R
			pos[id] = {cx + math.cos(a) * r, cy - math.sin(a) * r, T2, A2}
		end
		for id, v in pairs(pos) do poe(ui.poderes[id], v[1], v[2], v[3], v[4]) end
		-- 02/12 (usuario: "botao de correr na parte direita; os botoes devem ficar na parte direita"): Correr ACIMA do arco de
		-- poderes, alinhado a Cauda (polegar direito), com folga; o anel do analogico so e lido para a autoverificacao.
		local cT = math.max(48, math.floor(46 * s)); local cA = cT - 2 * P
		local chave = W .. "x" .. H
		if not (ui.anel and ui.anel.chave == chave and ui.anel.real) then
			local z = ui.zonaAnalogico
			local anel = {chave = chave, x = z[3] * 0.25, y = H - (H - z[2]) * 0.265, r = 37 * s}
			local tg = lp.PlayerGui:FindFirstChild("TouchGui"); local st = tg and tg:FindFirstChild("ThumbstickStart", true)
			if st and st.AbsoluteSize.X > 10 then
				local o = gui.AbsolutePosition
				anel.x = st.AbsolutePosition.X - o.X + st.AbsoluteSize.X / 2; anel.y = st.AbsolutePosition.Y - o.Y + st.AbsoluteSize.Y / 2; anel.r = st.AbsoluteSize.X / 2
				anel.real = true
			end
			ui.anel = anel
		end
		local x = math.floor(pos.cauda[1] - cT / 2)
		local y = math.floor(pos.cauda[2] - T2 / 2 - gap * 2 - cT)
		cr.b.Size = UDim2.fromOffset(cT, cT); cr.b.Position = UDim2.fromOffset(x, y)
		cr.arte.Size = UDim2.fromOffset(cA, cA)
		-- ajuda: no vao entre o Correr (com o texto) e o bloco de poderes, sem cobrir os botoes nem as etiquetas
		local xl = M + math.floor(20 * s); local xr = pos.emboscada[1] - T2 / 2 - gap
		-- rotulo do poder tocado: acima do bloco, alinhado a direita (nunca sobre outro botao)
		local topo = math.min(y, pos.submersao[2] - T2 / 2)
		ui.rotulo.TextSize = math.floor(13 * s); ui.rotulo.Size = UDim2.fromOffset(0, math.floor(20 * s)); ui.rotulo.Position = UDim2.fromOffset(W - M, topo - gap)
		local larg = math.min(400 * s, xr - xl)
		if larg >= 220 * s then
			ui.ajuda.Size = UDim2.fromOffset(math.floor(larg / s), 0); ui.ajuda.Position = UDim2.fromOffset((xl + xr) / 2, H * 0.42)
		else                                                       -- retrato/estreito: largura toda, no terco de cima
			ui.ajuda.Size = UDim2.fromOffset(math.floor((W - 2 * M) / s), 0); ui.ajuda.Position = UDim2.fromOffset(W / 2, H * 0.32)
		end
	else
		local Ad = math.floor(64 * s); local T = Ad + 2 * P; local larg = 4 * T + 3 * gap   -- PC: antes 80*s
		local x0 = W - M - larg; local y0 = H - M - T                  -- 02/12: canto inferior DIREITO (antes centro)
		for i, p in ipairs(PODERES) do poe(ui.poderes[p.id], x0 + (i - 1) * (T + gap) + T / 2, y0 + T / 2, T, Ad) end
		local cT = math.max(48, math.floor(44 * s)); local cA = cT - 2 * P
		cr.b.Size = UDim2.fromOffset(cT, cT); cr.b.Position = UDim2.fromOffset(W - M - cT - math.floor((T - cT) / 2), y0 - gap * 2 - cT)   -- 02/12: acima da Cauda
		cr.arte.Size = UDim2.fromOffset(cA, cA)
	end
	cr.t.TextSize = math.floor(12 * s); cr.t.Size = UDim2.new(0, 0, 0, math.floor(16 * s)); cr.t.Position = UDim2.new(0, -math.floor(4 * s), 0.5, 0)
	-- autoverificacao: nada fora da area segura nem sobre o analogico/outro controle (aviso no Output) + medidas
	task.defer(function()
		if not ui then return end
		local itens = {descer = ui.descer, ajuda = ui.btnAjuda, correr = ui.correr.b}
		if ui.status.Visible then itens.status = ui.status end
		local ab = abaTestes(); if ab then itens.testes = ab end
		for id, r in pairs(ui.poderes) do itens[id] = r.b end
		local cx = {}; for n, o in pairs(itens) do cx[n] = caixaDe(o) end
		local base = gui.AbsolutePosition; local fora = {}
		for n, c in pairs(cx) do
			if c[1] < base.X - 1 or c[2] < base.Y - 1 or c[3] > base.X + W + 1 or c[4] > base.Y + H + 1 then table.insert(fora, n .. " fora da area segura") end
			if CELULAR and n == "correr" and ui.anel then                -- Correr mora junto do analogico: so nao pode encostar no anel
				local an = ui.anel; local ax, ay = base.X + an.x, base.Y + an.y
				local px, py = math.clamp(ax, c[1], c[3]), math.clamp(ay, c[2], c[4])
				if (Vector2.new(px, py) - Vector2.new(ax, ay)).Magnitude < an.r + 4 then table.insert(fora, "correr encosta no anel do analogico") end
			elseif CELULAR and n ~= "status" then
				local z = ui.zonaAnalogico
				if c[1] < base.X + z[3] and c[4] > base.Y + z[2] then table.insert(fora, n .. " na zona do analogico") end
			end
			local w, h = c[3] - c[1], c[4] - c[2]
			if n ~= "status" and n ~= "testes" and (w < 47.5 or h < 47.5) then table.insert(fora, n .. string.format(" toque %dx%d < 48", w, h)) end
		end
		local nomes = {}; for n in pairs(cx) do table.insert(nomes, n) end; table.sort(nomes)
		for i = 1, #nomes do for j = i + 1, #nomes do
			local a, b = cx[nomes[i]], cx[nomes[j]]
			if a[1] < b[3] and b[1] < a[3] and a[2] < b[4] and b[2] < a[4] then table.insert(fora, nomes[i] .. " x " .. nomes[j]) end
		end end
		-- bloco de poderes: caixa da ARTE visivel (o que tapa a cena) e da area de toque
		local ax, at = {1e9, 1e9, -1e9, -1e9}, {1e9, 1e9, -1e9, -1e9}
		for _, r in pairs(ui.poderes) do
			local c1, c2 = caixaDe(r.arte), caixaDe(r.b)
			for k = 1, 2 do ax[k] = math.min(ax[k], c1[k]); at[k] = math.min(at[k], c2[k]) end
			for k = 3, 4 do ax[k] = math.max(ax[k], c1[k]); at[k] = math.max(at[k], c2[k]) end
		end
		local areaArte = 0; for _, r in pairs(ui.poderes) do areaArte += r.arte.AbsoluteSize.X * r.arte.AbsoluteSize.Y end
		gui:SetAttribute("Medidas", string.format("bloco arte %dx%d, toque %dx%d, soma arte poderes %.1f%% da tela", ax[3] - ax[1], ax[4] - ax[2], at[3] - at[1], at[4] - at[2],
			100 * areaArte / (W * H)) .. ((CELULAR and ui.anel) and string.format("; correr a %d px do centro do anel (%s)",
			math.floor((Vector2.new(ui.correr.b.AbsolutePosition.X - base.X + ui.correr.b.AbsoluteSize.X / 2, ui.correr.b.AbsolutePosition.Y - base.Y + ui.correr.b.AbsoluteSize.Y / 2)
				- Vector2.new(ui.anel.x, ui.anel.y)).Magnitude), ui.anel.real and "anel real" or "anel estimado") or ""))
		gui:SetAttribute("Layout", string.format("%s %dx%d s=%.2f%s", CELULAR and "celular" or "pc", W, H, s, ICONES and " icones" or " sem-icones"))
		gui:SetAttribute("Problemas", #fora > 0 and table.concat(fora, "; ") or "nenhum")
		if #fora > 0 then warn("[HUD Crocodilo] " .. table.concat(fora, "; ")) end
	end)
end

-- estados vindos do servidor ---------------------------------------------------------------------------------------------
local giro                                                       -- anel girando no poder em andamento (so ele)
local function pararGiro() if giro then giro:Disconnect(); giro = nil end end
local function acender(r)                                          -- volta ao pronto: acendimento breve da borda
	r.st.Thickness = 3; r.st.Transparency = 0
	TS:Create(r.st, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {Thickness = 1.5, Transparency = 0.2}):Play()
end
local function atualizar()
	if not ui then return end
	local sub = croc:GetAttribute("Submerso") == true
	local chao = croc:GetAttribute("EstadoChao")
	local agua = chao == "agua"
	local ativoSrv = croc:GetAttribute("PoderAtivo")
	local ativo = ativoSrv and DO_SERVIDOR[ativoSrv]
	-- indicador fino: estado so quando importa (agua/submerso) + energia quando submerso ou gasta
	local en = croc:GetAttribute("EnergiaSubmersao")
	local temEn = typeof(en) == "number" and (sub or en < 99.5)
	local l1 = ui.status.Estado
	local mostra1 = sub or agua or temEn
	l1.Visible = mostra1
	if mostra1 then
		l1.Texto.Text = sub and "SUBMERSO" or (agua and "NA ÁGUA" or "EM TERRA")
		l1.Texto.TextColor3 = sub and COR.turquesa or (agua and COR.ciano or COR.terra)
		l1.Icone.Visible = sub
		l1.Trilho.Visible = temEn; l1.Valor.Visible = temEn
		if temEn then
			local f = math.clamp(en / 100, 0, 1)
			l1.Trilho.Barra.Size = UDim2.fromScale(math.max(f, 0.04), 1)
			l1.Trilho.Barra.BackgroundColor3 = f < 0.3 and COR.ouro or COR.turquesa
			l1.Valor.Text = tostring(math.floor(en)); l1.Valor.TextColor3 = f < 0.3 and COR.ouro or COR.creme
		end
	end
	local pr = croc:GetAttribute("PresaAoAlcance")
	if pr ~= ui.ultPresa then
		ui.ultPresa = pr; ui.tPresa = os.clock()
		if pr then local n = ui.tPresa; task.delay(3.05, function() if ui and ui.tPresa == n then atualizar() end end) end
	end
	local presaVis = pr ~= nil and os.clock() - (ui.tPresa or 0) < 3                   -- surge quando aparece e some depois
	ui.status.Presa.Visible = presaVis
	if presaVis then ui.status.Presa.Texto.Text = "Ao alcance: " .. string.gsub(tostring(pr), "_", " ") end
	ui.status.Visible = mostra1 or presaVis
	-- botoes: ativo (servidor), Submersao vira Emergir, ocupado = outro poder em andamento (o servidor recusaria)
	local modoSub = sub and ativoSrv == "Submersao"
	for id, r in pairs(ui.poderes) do
		local emUso = ativo == id and not (id == "submersao" and modoSub)
		local liberado = not ativoSrv or ativo == id or (modoSub and (id == "agarrao" or id == "emboscada" or id == "submersao"))
		if id == "submersao" then
			local quer = modoSub and "emergir" or "mergulho"
			if r.tipoIc ~= quer then trocarIcone(r.ic, quer); r.tipoIc = quer end
			r.nome.Text = modoSub and "Emergir" or "Submersão"
			r.cor.Color = modoSub and ColorSequence.new(C3(140, 255, 250), C3(14, 140, 170)) or ColorSequence.new(r.pal[1], r.pal[2])
		end
		local destaque = emUso or (id == "submersao" and modoSub)
		r.destaque = destaque
		r.ativo.Visible = destaque
		r.ativo.Texto.Text = (id == "submersao" and modoSub) and "EMERGIR" or "ATIVO"
		r.st.Color = destaque and COR.ouro or r.pal[1]
		r.st.Thickness = destaque and 2.5 or 1.5; r.st.Transparency = destaque and 0 or 0.2
		pintar(r)
		r.veu.BackgroundTransparency = liberado and 1 or 0.5
		r.nome.TextTransparency = liberado and 0 or 0.35
		if r.foiAtivo and not emUso then acender(r) end             -- terminou no servidor: volta ao pronto com acendimento
		r.foiAtivo = emUso
	end
	-- anel girando so no poder em andamento (sincronizado com PoderAtivo / modo submerso)
	local girando = ativo and ui.poderes[ativo] and (ativo ~= "submersao" or modoSub) and not menosMovimento()
	if girando and not giro then
		local r = ui.poderes[ativo]
		r.st.Color = C3(255, 255, 255); r.stg.Enabled = true
		r.stg.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, COR.ouro), ColorSequenceKeypoint.new(0.5, C3(255, 255, 255)), ColorSequenceKeypoint.new(1, COR.ouro)})
		giro = RS.RenderStepped:Connect(function(dt) if r.stg.Parent then r.stg.Rotation = (r.stg.Rotation + dt * 240) % 360 end end)
		ui.girando = ativo
	elseif (not girando or ui.girando ~= ativo) and giro then
		pararGiro()
		for _, r in pairs(ui.poderes) do r.stg.Enabled = false; r.stg.Rotation = 90 end
		ui.girando = nil
	end
	-- Correr: estado com realce E texto
	local corre = correrToque or (not CELULAR and (UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)))
	do                                                            -- gaveta de testes aberta (so no place de teste): Correr sai da frente
		local pc = lp.PlayerGui:FindFirstChild("PainelCrocodilo"); local gv = pc and pc:FindFirstChild("Gaveta")
		ui.correr.b.Visible = not (gv and gv.Visible)
	end
	local c = ui.correr
	c.t.Text = CELULAR and (corre and "CORRENDO" or "Correr") or (corre and "Shift · CORRENDO" or "Shift · Correr")
	c.t.TextColor3 = corre and COR.ouro or COR.sec
	c.arte.BackgroundColor3 = corre and C3(255, 255, 255) or COR.fundo; c.arte.BackgroundTransparency = corre and 0 or 0.3; c.g.Enabled = corre
	local im = c.ic:FindFirstChild("Img"); if im and im:IsA("ImageLabel") then im.ImageColor3 = corre and COR.fundo or COR.ouro end
	c.st.Color = corre and C3(255, 240, 190) or COR.ouro; c.st.Thickness = corre and 2.5 or 1.5
	ui.descer.Arte.Nome.Text = CELULAR and "Descer" or "E · Descer"
end

local function destruir()
	pararGiro()
	if ui then for _, c in ipairs(ui.cons) do c:Disconnect() end end
	if gui then gui:Destroy() end
	gui, ui = nil, nil; correrToque = false
end
local function hud(on)
	if on and not gui then
		construir()
		ui.reatualizar = atualizar
		table.insert(ui.cons, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(dispor))
		dispor(); atualizar()
		task.delay(1, function() if gui then dispor() end end)       -- o analogico do Roblox pode surgir depois: refaz com a area real dele
	elseif not on and gui then destruir() end
end
pcall(function()
	UIS:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		if gui and ehCelular() ~= CELULAR then destruir() end      -- refeito no proximo quadro no outro layout (uma copia so)
	end)
end)
-- 10/12 DESCANSAR (decisao do usuario, igual ao Lobo Ancestral): H no PC, botao no celular, com o dono a pe. Fora de briga o crocodilo
-- deita (de novo = levanta); em briga larga, recua e vai com o dono. O servidor decide (IACrocodilo: M.IA.descansar).
local function possoDescansar()
	local f = croc:GetAttribute("FaseMontaria")
	return croc:GetAttribute("DonoUserId") == lp.UserId and croc:GetAttribute("ModoIA") == "dono" and (f == nil or f == "livre")
end
do
	local pg = lp:WaitForChild("PlayerGui"); local velho = pg:FindFirstChild("HUD_DescansarCrocodilo" .. SUF); if velho then velho:Destroy() end
	local g = novo("ScreenGui", {Name = "HUD_DescansarCrocodilo" .. SUF, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, DisplayOrder = 5}, pg)
	local b = novo("TextButton", {Name = "Btn_Descansar", Size = UDim2.fromOffset(112, 44), Position = UDim2.new(1, -124, 0, 8), BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.15,
		TextColor3 = COR.creme, Font = Enum.Font.GothamBold, TextSize = 14, Text = "DESCANSAR", Visible = false}, g)
	cantos(b, UDim.new(1, 0)); contorno(b, COR.turquesa, 1.5, 0.35)
	local t = texto(g, {Name = "Aviso", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 56), Size = UDim2.fromOffset(240, 22), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.4, Text = ""})
	b.Activated:Connect(function() if Cmd and possoDescansar() then Cmd:FireServer("descansar") end end)
	local n = 0
	local con = Cmd and Cmd.OnClientEvent:Connect(function(tipo, r)
		if tipo ~= "descanso" then return end
		n += 1; local meu = n; t.Text = tostring(r):gsub("^recusado: ", ""):gsub("^%l", string.upper)
		task.delay(2, function() if n == meu then t.Text = "" end end)
	end)
	RS.Heartbeat:Connect(function()
		if not g.Parent then return end
		b.Visible = false   -- 12/12 roda: Descansar/Levantar foi para a roda do crocodilo (RodaCrocodilo_Cliente); H continua no PC
		local quer = croc:GetAttribute("AcaoVida") == "Descansando" and "LEVANTAR" or "DESCANSAR"; if b.Text ~= quer then b.Text = quer end
	end)
	script.Destroying:Connect(function() g:Destroy() end)
end
-- 11/12 lote "Depois do agarrao" (decisao do usuario): montado, com um corpo perto da boca aparecem COMER e LEVAR; levando, COMER e
-- SOLTAR. F e G no PC. O servidor decide (IACrocodilo: M.IA.comida) e diz quando mostrar (atributos CorpoPerto e Carregando).
local function pedirComida(k) if Cmd and montado() then Cmd:FireServer("comida", k) end end
local function comidaVisivel() return montado() and (croc:GetAttribute("CorpoPerto") == true or croc:GetAttribute("Carregando") == true) end
do
	local pg = lp:WaitForChild("PlayerGui"); local velho = pg:FindFirstChild("HUD_ComidaCrocodilo" .. SUF); if velho then velho:Destroy() end
	local g = novo("ScreenGui", {Name = "HUD_ComidaCrocodilo" .. SUF, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, DisplayOrder = 5}, pg)
	local function botao(nome, x)
		local b = novo("TextButton", {Name = nome, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(120, 44), Position = UDim2.new(0.5, x, 0, 8), BackgroundColor3 = COR.fundo,
			BackgroundTransparency = 0.15, TextColor3 = COR.creme, Font = Enum.Font.GothamBold, TextSize = 14, Text = "", Visible = false}, g)
		cantos(b, UDim.new(1, 0)); contorno(b, COR.turquesa, 1.5, 0.35); return b
	end
	local bC, bL = botao("Btn_Comer", -66), botao("Btn_Levar", 66)
	local t = texto(g, {Name = "Aviso", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 56), Size = UDim2.fromOffset(300, 22), TextSize = 13, TextStrokeTransparency = 0.4, Text = ""})
	bC.Activated:Connect(function() pedirComida("comer") end)
	bL.Activated:Connect(function() pedirComida(croc:GetAttribute("Carregando") and "soltar" or "levar") end)
	local n = 0
	task.spawn(function()
		while not Cmd do task.wait(0.5) end
		Cmd.OnClientEvent:Connect(function(tipo, r)
			if tipo ~= "comida" then return end
			n += 1; local meu = n; t.Text = tostring(r):gsub("^recusado: ", ""):gsub("^%l", string.upper)
			task.delay(2, function() if n == meu then t.Text = "" end end)
		end)
	end)
	RS.Heartbeat:Connect(function()
		if not g.Parent then return end
		local vis = comidaVisivel(); local cel = ehCelular(); local lev = croc:GetAttribute("Carregando") == true
		bC.Visible = vis; bL.Visible = vis
		local tc = cel and "COMER" or "COMER [F]"; if bC.Text ~= tc then bC.Text = tc end
		local tl = lev and (cel and "SOLTAR" or "SOLTAR [G]") or (cel and "LEVAR" or "LEVAR [G]"); if bL.Text ~= tl then bL.Text = tl end
	end)
	script.Destroying:Connect(function() g:Destroy() end)
end
UIS.InputBegan:Connect(function(io, gp)
	if gp then return end
	if io.KeyCode == Enum.KeyCode.F and comidaVisivel() then pedirComida("comer") end   -- 11/12
	if io.KeyCode == Enum.KeyCode.G and comidaVisivel() then pedirComida(croc:GetAttribute("Carregando") and "soltar" or "levar") end
	if io.KeyCode == Enum.KeyCode.H and possoDescansar() and Cmd then Cmd:FireServer("descansar") end   -- 10/12
	if io.KeyCode == Enum.KeyCode.E and souCavaleiro() and Cmd then Cmd:FireServer("desmontar") end
	if TECLA_PODER[io.KeyCode] and montado() and Cmd then
		if ui then ui.pedido = TECLA_PODER[io.KeyCode]; ui.tPedido = os.clock() end
		Cmd:FireServer("poder", TECLA_PODER[io.KeyCode])
	end
end)
local function confirmar(id)                                      -- execucao confirmada pelo servidor: borda dourada breve
	local r = ui and ui.poderes[id]; if not r then return end
	r.st.Color = COR.ouro; r.st.Thickness = 2.5
	task.delay(0.4, function() if ui and ui.poderes[id] == r then atualizar() end end)
end
task.spawn(function()
	while not Cmd do task.wait(0.5) end
	Cmd.OnClientEvent:Connect(function(tipo, txt)
		if tipo ~= "msg" or not ui then return end
		local t, k = classificar(txt)
		if t then aviso(t, k) elseif ui.pedido then confirmar(ui.pedido) end
	end)
end)
-- 08/12 refacao r2 (APROXIMACAO ANDANDO, decisao do usuario): o servidor manda o ponto de partida da subida e para onde
-- olhar; o personagem ANDA ate la com o Animate (Humanoid:Move, controles pausados), vira no lugar e avisa "pronto_montar".
-- Antes: o servidor arrastava o jogador de pe em 0,35 s. RETORNO: apagar este bloco e a linha "pronto_montar" do servidor.
task.spawn(function()
	while not Cmd do task.wait(0.5) end
	local function plano(v) return Vector3.new(v.X, 0, v.Z) end
	local pedido = 0                                          -- 09/12: o servidor cancela a subida se nao chegar em 2,4 s (para de andar e volta o controle)
	Cmd.OnClientEvent:Connect(function(tipo, alvo, olhar)
		if tipo == "cancelar_aproximacao" then pedido += 1; return end
		if tipo ~= "aproximar" or typeof(alvo) ~= "Vector3" or typeof(olhar) ~= "Vector3" then return end
		local ch = lp.Character; local hum = ch and ch:FindFirstChildOfClass("Humanoid"); local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if not (hum and hrp) then return end
		pedido += 1; local meu = pedido
		local ctl; pcall(function() local ps = lp:FindFirstChild("PlayerScripts"); local pm = ps and ps:FindFirstChild("PlayerModule"); if pm then ctl = require(pm):GetControls() end end)
		if ctl then pcall(function() ctl:Disable() end) end
		-- a caixa de colisao do crocodilo (Crocodilo_Corpo, 10,8 de largura, ancorada) cobre o ponto de partida (o flanco
		-- real e mais estreito): o jogador parava 0,6-0,9 antes e o resto virava deslize. Medido: NoCollisionConstraint nao
		-- resolve; CanCollide falso SO NESTE CLIENTE (fisica do proprio personagem) resolve. Volta quando o servidor ancora
		-- (ou em 4 s). O MoveTo do Humanoid para ~0,5 antes do alvo (tolerancia de chegada): anda com Humanoid:Move ate 0,1.
		local caixas = {}
		for _, cp in ipairs(croc:GetDescendants()) do if cp:IsA("BasePart") and cp.CanCollide and cp.Anchored then cp.CanCollide = false; table.insert(caixas, cp) end end
		-- 18/12: outro jogador parado no ponto de subida (acabou de descer) barrava a caminhada e a subida era cancelada: so nesta
		-- aproximacao e so neste cliente, o personagem passa por ele.
		local passa = {}
		for _, o in ipairs(game:GetService("Players"):GetPlayers()) do
			local oc = o ~= lp and o.Character; local oh = oc and oc:FindFirstChild("HumanoidRootPart")
			if oh and (oh.Position - alvo).Magnitude < 15 then
				for _, x in ipairs(ch:GetChildren()) do if x:IsA("BasePart") then for _, y in ipairs(oc:GetChildren()) do if y:IsA("BasePart") and (x.CanCollide or y.CanCollide) then
					local n = Instance.new("NoCollisionConstraint"); n.Part0, n.Part1 = x, y; n.Parent = hrp; table.insert(passa, n)
				end end end end
			end
		end
		task.spawn(function()
			local tl = os.clock(); repeat RS.Heartbeat:Wait() until hrp.Anchored or not hrp.Parent or pedido ~= meu or os.clock() - tl > 4
			task.wait(0.1); for _, cp in ipairs(caixas) do cp.CanCollide = true end; for _, n in ipairs(passa) do n:Destroy() end
		end)
		-- 18/12 Studio 0.751: o PlayerModule saiu de PlayerScripts (agora em StarterPlayer), ctl fica nil e o controle padrao zerava o
		-- Move a cada quadro (andava 0). A ordem de andar agora vem DEPOIS dele no mesmo quadro. RETORNO: hum:Move(d.Unit) no laco.
		local t0, dir = os.clock(), Vector3.zero; local melhor, tMelhor = math.huge, t0
		RS:BindToRenderStep("CrocAproximar" .. SUF, Enum.RenderPriority.Character.Value + 1, function() if hum.Parent then hum:Move(dir) end end)
		while pedido == meu and os.clock() - t0 < 2.5 and hrp.Parent and not hrp.Anchored and hum.Health > 0 do
			local d = plano(alvo) - plano(hrp.Position); if d.Magnitude < 0.1 then break end
			if d.Magnitude < melhor - 0.01 then melhor, tMelhor = d.Magnitude, os.clock() elseif d.Magnitude < 0.35 and os.clock() - tMelhor > 0.12 then break end   -- colado no ponto e sem avancar: chegou
			dir = d.Unit * math.clamp(d.Magnitude * 10 / math.max(hum.WalkSpeed, 1), 0.2, 1); RS.Heartbeat:Wait()   -- freia na chegada (com FPS baixo passava do ponto e oscilava)
		end
		RS:UnbindFromRenderStep("CrocAproximar" .. SUF)
		hum:Move(Vector3.zero)
		if pedido ~= meu then if ctl then pcall(function() ctl:Enable() end) end return end
		local look = plano(olhar)
		if look.Magnitude > 0.1 and hrp.Parent and not hrp.Anchored then             -- vira no lugar (passo curto)
			hum.AutoRotate = false
			local c0 = hrp.CFrame - hrp.Position; local c1 = CFrame.lookAt(Vector3.zero, look.Unit)
			local _, ang = (c0:Inverse() * c1):ToAxisAngle(); local dur = math.clamp(math.abs(ang) / math.rad(450), 0.06, 0.35)
			local ts = os.clock()
			while pedido == meu and os.clock() - ts < dur and hrp.Parent and not hrp.Anchored do
				hrp.CFrame = CFrame.new(hrp.Position) * c0:Lerp(c1, suaveC(0, dur, os.clock() - ts)); RS.Heartbeat:Wait()
			end
			if hrp.Parent and not hrp.Anchored then hrp.CFrame = CFrame.new(hrp.Position) * c1 end
			hum.AutoRotate = true
		end
		if pedido == meu then Cmd:FireServer("pronto_montar", hrp.CFrame) end                -- posicao final (o servidor ve ~0,1 s atrasado)
		if ctl then pcall(function() ctl:Enable() end) end
	end)
end)
-- 11/12 lote "Morte do crocodilo": vida zerada com o jogador montado = desce na hora, em pe ao lado. O personagem e deste cliente
-- (o servidor sozinho nao o move): o servidor manda o ponto e este cliente se poe nele. RETORNO: apagar este bloco.
task.spawn(function()
	while not Cmd do task.wait(0.5) end
	Cmd.OnClientEvent:Connect(function(tipo, alvo)
		if tipo ~= "descer_ja" or typeof(alvo) ~= "CFrame" then return end
		local ch = lp.Character; local hum = ch and ch:FindFirstChildOfClass("Humanoid"); local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if not (hum and hrp) then return end
		hum.Sit = false
		for _ = 1, 3 do                                           -- 3 quadros: a solda do assento pode sumir neste cliente 1 quadro depois
			if hrp.Anchored or not hrp.Parent then break end
			hrp.AssemblyLinearVelocity = Vector3.zero; ch:PivotTo(alvo); RS.Heartbeat:Wait()
		end
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end)
end)
do                                                               -- recusas que o servidor manda como efeito (ex.: "raso a frente")
	local fxEv = (RAIZ_V and lab or game:GetService("ReplicatedStorage")):FindFirstChild("Crocodilo_FX")
	if fxEv then fxEv.OnClientEvent:Connect(function(tipo, _, txt)
		if tipo == "recusa" and ui then local t, k = classificar(txt); if t then aviso(t, k) end end
	end) end
end
local consAtr = {}
local function ligarAtr()
	for _, c in ipairs(consAtr) do c:Disconnect() end
	consAtr = {}
	for _, at in ipairs({"Submerso", "EnergiaSubmersao", "PresaAoAlcance", "PoderAtivo", "EstadoChao"}) do
		table.insert(consAtr, croc:GetAttributeChangedSignal(at):Connect(atualizar))
	end
end
ligarAtr()
-- 07/12 P1 (usuario: "faltou arrumar a montaria"): o "crocodilo novo" (painel/respawn) e OUTRO Model, e a sela tambem; o
-- cliente seguia o Model destruido (sela sem ossos animados, cavaleiro preso na coluna velha). Religa tudo ao novo.
lab.ChildAdded:Connect(function(c)
	if c.Name == "Crocodilo_Primordial" and c ~= croc then
		croc = c; par = {}; coluna2 = nil; colunaDesvioLocal = nil; ligarAtr()
	elseif c.Name == "Crocodilo_Sela" and c ~= selaM then
		selaM = c; sela = c:FindFirstChildWhichIsA("MeshPart") or c:WaitForChild("CR_Croc_Sela", 5); par = {}
	end
end)
-- 22/12 lote "Mergulho fundo e capacete aquatico" (decisoes do usuario): com o Capacete Aquatico, montado na agua, SUBIR e DESCER
-- (segurando; Espaco e C no PC) afundam o crocodilo inteiro com o cavaleiro; barra de AR no alto (o servidor conta e decide).
-- Sem o capacete os botoes nao aparecem (C so recebe o aviso do servidor). So visual e intencao. RETORNO: apagar este bloco.
do
	local pg = lp:WaitForChild("PlayerGui"); local velho = pg:FindFirstChild("HUD_FundoCrocodilo" .. SUF); if velho then velho:Destroy() end
	local g = novo("ScreenGui", {Name = "HUD_FundoCrocodilo" .. SUF, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, DisplayOrder = 5}, pg)
	local segura = {subir = false, descer = false}; local teclaSub, teclaDes = false, false
	local function botao(nome, rotulo)
		local b = novo("TextButton", {Name = nome, Size = UDim2.fromOffset(104, 48), BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.15, AutoButtonColor = false,
			TextColor3 = COR.creme, Font = Enum.Font.GothamBold, TextSize = 14, Text = rotulo, Visible = false}, g)
		cantos(b, UDim.new(1, 0)); local st = contorno(b, COR.turquesa, 1.5, 0.35)
		b.InputBegan:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then segura[nome] = true; st.Transparency = 0 end
		end)
		b.InputEnded:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then segura[nome] = false; st.Transparency = 0.35 end
		end)
		return b
	end
	local bS, bD = botao("subir", "SUBIR"), botao("descer", "AFUNDAR")
	-- 22/12 lanterna do capacete: botao (L no PC) so no fundo; o servidor decide. Acesa, a agua "abre" so na tela deste jogador: sai a
	-- nuvem de particulas, o desfoque e o escuro que o Ambiente_Biomas poe na camera submersa (ele continua rodando e volta ao apagar).
	local bL = botao("lanterna", "LANTERNA"); local aberta = false
	local Luz = game:GetService("Lighting"); local tirados = {}
	local BREU = {Ambient = Color3.fromRGB(104, 118, 100), OutdoorAmbient = Color3.fromRGB(104, 118, 100), Brightness = 1, ExposureCompensation = 0.45, EnvironmentDiffuseScale = 0.45, EnvironmentSpecularScale = 0.2}
	local antes, alvo, vigias, ySup = {}, {}, {}, nil
	local function escurecer()                                 -- raso: quase nada; a partir de ~14 studs: penumbra (r4: o breu total nao deixava ver nada)
		local k = math.clamp(((ySup or croc:GetPivot().Position.Y) - croc:GetPivot().Position.Y - 2) / 12, 0, 1)
		for p, v in pairs(BREU) do local a = antes[p]; if a ~= nil then alvo[p] = typeof(v) == "Color3" and a:Lerp(v, k) or a + (v - a) * k; Luz[p] = alvo[p] end end
	end
	local function pedirLuz() if Cmd and lp:GetAttribute("NoFundo") == true then Cmd:FireServer("lanterna") end end
	bL.InputBegan:Connect(function(io)                          -- encostou = pede (Activated nao dispara no toque; igual a SUBIR/AFUNDAR)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then pedirLuz() end
	end)
	local function abrirAgua(sim)
		if sim == aberta then return end; aberta = sim
		for _, n in ipairs({"Turbidez_Submersa", "Turbidez_Perto"}) do
			local q = workspace.CurrentCamera and workspace.CurrentCamera:FindFirstChild(n); local e = q and q:FindFirstChildOfClass("ParticleEmitter")
			if e then e.Enabled = not sim; if sim then e:Clear() else e:Emit(120) end end
		end
		if sim then
			for _, e in ipairs({Luz:FindFirstChildOfClass("DepthOfFieldEffect"), Luz:FindFirstChild("Submerso_Blur")}) do if e then table.insert(tirados, e); e.Parent = nil end end
			-- r3 (pedido do usuario: terror): a luz do ambiente some conforme desce, so nesta tela; sobra o facho. O mapa reescreve essas
			-- propriedades ~19x/s: a resposta e na hora em que mudam (senao piscava).
			for p in pairs(BREU) do antes[p] = Luz[p] end; escurecer()
			for p in pairs(BREU) do table.insert(vigias, Luz:GetPropertyChangedSignal(p):Connect(function() if alvo[p] ~= nil and Luz[p] ~= alvo[p] then Luz[p] = alvo[p] end end)) end
		else
			for _, e in ipairs(tirados) do e.Parent = Luz end; table.clear(tirados)
			for _, v in ipairs(vigias) do v:Disconnect() end; table.clear(vigias); table.clear(alvo); for p, v in pairs(antes) do Luz[p] = v end; table.clear(antes)
		end
	end
	-- barra de ar (alto, no meio) + aviso curto embaixo dela
	local barra = novo("Frame", {Name = "Ar", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(220, 14),
		BackgroundColor3 = COR.fundo, BackgroundTransparency = 0.25, BorderSizePixel = 0, Visible = false}, g)
	cantos(barra, UDim.new(1, 0)); contorno(barra, COR.turquesa, 1.2, 0.4)
	local enche = novo("Frame", {Name = "Enche", Size = UDim2.fromScale(1, 1), BackgroundColor3 = COR.turquesa, BorderSizePixel = 0}, barra)
	cantos(enche, UDim.new(1, 0))
	texto(barra, {Name = "Rotulo", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, -6, 0.5, 0), Size = UDim2.fromOffset(30, 16), TextSize = 12,
		Font = Enum.Font.GothamBlack, Text = "AR", TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.4})
	local aviso = texto(g, {Name = "Aviso", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 30), Size = UDim2.fromOffset(360, 22), TextSize = 14,
		TextStrokeTransparency = 0.4, Text = ""})
	local nAv = 0
	croc:GetAttributeChangedSignal("AvisoFundo"):Connect(function()
		if not souCavaleiro() then return end
		local txt = tostring(croc:GetAttribute("AvisoFundo") or ""):match("^(.-)|") or ""
		nAv += 1; local meu = nAv; aviso.Text = txt
		task.delay(2.5, function() if nAv == meu then aviso.Text = "" end end)
	end)
	UIS.InputBegan:Connect(function(io, gp)
		if UIS:GetFocusedTextBox() then return end   -- Espaco vem como 'processado' (o pulo e do PlayerModule): so ignora digitando
		if io.KeyCode == Enum.KeyCode.Space then teclaSub = true elseif io.KeyCode == Enum.KeyCode.C then teclaDes = true
		elseif io.KeyCode == Enum.KeyCode.L and not gp then pedirLuz() end
	end)
	UIS.InputEnded:Connect(function(io)
		if io.KeyCode == Enum.KeyCode.Space then teclaSub = false elseif io.KeyCode == Enum.KeyCode.C then teclaDes = false end
	end)
	local ultN, ultEnvio = 0, 0
	RS.Heartbeat:Connect(function()
		if not g.Parent then return end
		local sou = montado() and souCavaleiro(); local agua = croc:GetAttribute("EstadoChao") == "agua"
		local tem = lp:GetAttribute("CapaceteAquatico") == true
		local vis = sou and agua and tem
		bS.Visible = vis; bD.Visible = vis
		local noFundo = vis and lp:GetAttribute("NoFundo") == true; local acesa = noFundo and lp:GetAttribute("LanternaAcesa") == true
		bL.Visible = noFundo; bL.BackgroundColor3 = acesa and Color3.fromRGB(214, 190, 96) or COR.fundo; bL.TextColor3 = acesa and Color3.fromRGB(30, 28, 18) or COR.creme
		if not noFundo then ySup = croc:GetPivot().Position.Y end
		abrirAgua(acesa and _G.CAM_SUBMERSA ~= false); if aberta then escurecer() end
		if vis then
			local cel = ehCelular()
			local ts, td = cel and "SUBIR" or "SUBIR [Espaço]", cel and "AFUNDAR" or "AFUNDAR [C]"   -- "Descer" ja e o botao de sair da sela
			if bS.Text ~= ts then bS.Text = ts end; if bD.Text ~= td then bD.Text = td end
			local w = cel and 104 or 140; bS.Size = UDim2.fromOffset(w, 48); bD.Size = UDim2.fromOffset(w, 48)
			-- acima do Correr (lado direito), lado a lado; sem o HUD, no meio da direita
			local cr = ui and ui.correr and ui.correr.b
			local o = g.AbsolutePosition; local W = g.AbsoluteSize.X
			local xr, y = W - 12, g.AbsoluteSize.Y * 0.4
			if cr and cr.AbsoluteSize.X > 0 then xr = cr.AbsolutePosition.X - o.X + cr.AbsoluteSize.X; y = cr.AbsolutePosition.Y - o.Y - 10 - 48 end
			bD.Position = UDim2.fromOffset(xr - w, y); bS.Position = UDim2.fromOffset(xr - 2 * w - 8, y)
			local tl = cel and "LANTERNA" or "LANTERNA [L]"; if bL.Text ~= tl then bL.Text = tl end
			bL.Size = UDim2.fromOffset(w, 48); bL.Position = UDim2.fromOffset(xr - 3 * w - 16, y)
		end
		-- comando: -1 descer, 1 subir, 0 parado; repete enquanto segura (o servidor solta sozinho em 0,6 s)
		local n = 0
		if sou and agua then
			if segura.subir or teclaSub then n = 1 elseif segura.descer or teclaDes then n = -1 end
		end
		if Cmd and sou and (n ~= ultN or (n ~= 0 and os.clock() - ultEnvio > 0.3)) then Cmd:FireServer("fundo", n); ultN = n; ultEnvio = os.clock() end
		if not sou then ultN = 0 end
		-- ar
		local ar, mx = croc:GetAttribute("ArCavaleiro"), croc:GetAttribute("ArMax") or 60
		barra.Visible = sou and ar ~= nil
		if barra.Visible then
			local f = math.clamp(ar / mx, 0, 1); enche.Size = UDim2.fromScale(f, 1)
			enche.BackgroundColor3 = f < 0.25 and Color3.fromRGB(235, 90, 70) or COR.turquesa
		end
	end)
	script.Destroying:Connect(function() abrirAgua(false); g:Destroy() end)
end
-- direcao pelo teclado relativa a camera (quando o Humanoid sentado nao da MoveDirection, ex.: place sem PlayerModule)
local K = Enum.KeyCode
local function dirTeclado()
	local f = (UIS:IsKeyDown(K.W) and 1 or 0) - (UIS:IsKeyDown(K.S) and 1 or 0)
	local r = (UIS:IsKeyDown(K.D) and 1 or 0) - (UIS:IsKeyDown(K.A) and 1 or 0)
	if f == 0 and r == 0 then return nil end
	local cam = workspace.CurrentCamera.CFrame
	local lk = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z); local rt = Vector3.new(cam.RightVector.X, 0, cam.RightVector.Z)
	if lk.Magnitude < 0.01 then return nil end
	local v = lk.Unit * f + rt.Unit * r; return v.Magnitude > 0.01 and v.Unit or nil
end
local acc, accHud = 0, 0
RS.Heartbeat:Connect(function(dt)
	local on = montado(); hud(on)
	if ui then accHud += dt; if accHud > 0.15 then accHud = 0; atualizar() end end   -- Correr/Shift e estados (barato)
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	local sou = souCavaleiro(); local mexe = sou or script:GetAttribute("Montando") == true   -- 20/12: so a copia do crocodilo que EU monto mexe no meu personagem
	if script:GetAttribute("Montando") ~= sou then script:SetAttribute("Montando", sou) end
	if hum and mexe then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, not sou) end   -- montado: pular nao derruba
	-- 08/12 refacao r2: na DESCIDA (HRP ancorada e inclinada pelo servidor) o Humanoid entrava em FallingDown em ~1,5 s
	-- (medido no cliente A: Running->FallingDown t=1,47; GettingUp so em t=4,47) e, ao ser solto em pe, TOMBAVA e
	-- escorregava ~4,7 na duna. Enquanto eu sou o cavaleiro (subida, sela e descida) o tombo fica desligado; volta ao soltar.
	-- RETORNO: apagar a linha abaixo.
	if hum and mexe then hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not sou) end
	if not on or not Ent then return end
	acc += dt; if acc < 1 / 15 then return end; acc = 0
	local dir = hum and hum.MoveDirection or Vector3.zero
	if dir.Magnitude < 0.1 then dir = dirTeclado() or Vector3.zero end
	local correr = correrToque or UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)
	local td = lp:GetAttribute("TESTE_MontariaDir")                    -- SO TESTE (ensaio automatico no Studio): direcao e correr
	if typeof(td) == "Vector3" then dir = td; correr = lp:GetAttribute("TESTE_MontariaCorrer") == true end
	local cl = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.LookVector or Vector3.zero   -- 28/11: rumo da camera (Submersao guiada)
	local tc = lp:GetAttribute("TESTE_MontariaCamera"); if typeof(tc) == "Vector3" then cl = tc end    -- SO TESTE
	Ent:FireServer(dir, correr, Vector3.new(cl.X, 0, cl.Z))
end)
