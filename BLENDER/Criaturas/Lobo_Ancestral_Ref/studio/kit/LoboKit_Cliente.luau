-- LoboKit_Cliente (LocalScript em StarterPlayer.StarterPlayerScripts) - entrada, HUD minima e efeitos do kit (v6.2; efeitos r3 17/11: so vento fora do corpo)
-- Natureza do Lobo Ancestral (prototipo, place isolado, 15/11/2026). Fonte: studio/kit/LoboKit_Cliente.luau.
-- O cliente so PEDE (PedidoKit) e mostra; dano, alvo, alcance, recarga e bonus sao decididos no servidor.
-- Teclas (prototipo): Z = Salto Predatorio (alvo sob o mouse; sem alvo = ponto do mouse no chao), X = Uivo Ancestral,
-- C = Investida (direcao do mouse no chao),
-- V = Mordida, B = Garra (basicos, fora dos slots). Sons: nao ha sons do lobo no projeto ainda (pendente).
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Rep = game:GetService("ReplicatedStorage")
local PASTA = Rep:WaitForChild("LoboAncestral")
local REM = PASTA:WaitForChild("Remotes")
local PEDIDO, EVENTO = REM:WaitForChild("PedidoKit"), REM:WaitForChild("EventoKit")
local eu = Players.LocalPlayer
local mouse = eu:GetMouse()
local AREA = workspace:WaitForChild("Fauna_LoboAncestral")   -- 12/12: pasta do jogo (antes Teste_LoboAncestral)

local function meuLobo()
	for _, m in ipairs(AREA:GetChildren()) do
		if m:IsA("Model") and m:GetAttribute("DonoUserId") == eu.UserId then return m end
	end
end
-- HUD minima: estado, energia, bonus e ultima resposta
local gui = Instance.new("ScreenGui"); gui.Name = "LoboKitHUD"; gui.ResetOnSpawn = false; gui.Parent = eu:WaitForChild("PlayerGui")
local txt = Instance.new("TextLabel"); txt.Size = UDim2.new(0, 360, 0, 92); txt.Position = UDim2.new(0, 12, 1, -104)
txt.BackgroundTransparency = 0.45; txt.BackgroundColor3 = Color3.fromRGB(20, 26, 20); txt.TextColor3 = Color3.fromRGB(225, 235, 215)
txt.TextXAlignment = Enum.TextXAlignment.Left; txt.TextYAlignment = Enum.TextYAlignment.Top; txt.Font = Enum.Font.Gotham; txt.TextSize = 13
txt.Text = "Lobo Ancestral"; txt.Visible = false; txt.Parent = gui
-- 02/12 (decisao do usuario): tela do celular [PROVISORIO]. No TOQUE: painel compacto no topo, FINALIZAR acima do bloco 2x2
-- da montaria (mesma conta do LoboMontaria_Cliente: acima do botao de pulo do Roblox), aviso com a largura da tela e ate
-- 2 linhas; o rotulo do botao mostra so a tecla do aparelho em uso. PC e controle: layout de antes.
local TextService = game:GetService("TextService")
local function ehToque()
	if eu:GetAttribute("TesteForcarPC") == true then return false end   -- 12/12 lote "HUD no PC": teste da tela do PC dentro do emulador
	return UIS.TouchEnabled and (not UIS.KeyboardEnabled or UIS.PreferredInput == Enum.PreferredInput.Touch)
end
local function baseToque(vp)   -- topo do botao de pulo do Roblox (px a partir de baixo) + 10
	local js = math.min(vp.X, vp.Y) <= 500 and 70 or 120
	return (js <= 70 and js + 20 or js * 1.75) + 10
end
-- 02/12 Lote A (decisao do usuario, padrao do Crocodilo): no TOQUE o canto direito e o botao de PULO do Roblox com Correr
-- e Passo redondos em arco em volta. Geometria do pulo = regra do TouchJump do Roblox. [PROVISORIO]
local function arcoToque(vp)
	local js = math.min(vp.X, vp.Y) <= 500 and 70 or 120
	local cx = js <= 70 and 60 or 110                        -- centro do pulo, px a partir da direita
	local cy = js <= 70 and 55 or 150                        -- centro do pulo, px a partir de baixo
	local r = js / 2 + 14 + 28                               -- raio do arco (botoes redondos de 56; folga 14: o pulo do Roblox e um quadrado)
	local topoArco = cy + r * math.sin(math.rad(120)) + 28   -- topo do botao mais alto (Passo a 120 graus)
	return cx, cy, r, topoArco
end
-- 02/12 r2 (decisao do usuario "mais organizacao": GRADE igual ao Crocodilo, so icone): colunas alinhadas a direita.
-- Coluna 0 = pulo do Roblox (centro cx); fileira de baixo = Correr | Passo | PULO; fileira 0 = Investida | Garra | MORDIDA (64);
-- fileira 1 = Uivo | Salto. Botoes quadrados arredondados de 52 (Mordida 64), vao >= 8. Mesma conta no LoboMontaria_Cliente.
local function gradeToque(vp)
	local js = math.min(vp.X, vp.Y) <= 500 and 70 or 120
	local cx = js <= 70 and 60 or 110                        -- centro do pulo, px a partir da direita
	local cy = js <= 70 and 55 or 150                        -- centro do pulo, px a partir de baixo
	local B, G, M = 52, 8, 64                                -- botao, vao, Mordida
	local c1 = cx + js / 2 + G + B / 2                       -- coluna 1 (Passo / Garra / Salto)
	local c2 = c1 + B + G                                    -- coluna 2 (Correr / Investida / Uivo)
	local base = cy + js / 2 + 10                            -- fundo da fileira 0 (acima do pulo)
	return {c0 = cx, c1 = c1, c2 = c2, rb = cy, r0 = base + M / 2, r1 = base + M + G + B / 2, B = B, M = M,
		topo = base + M + G + B, esq = c2 + B / 2}           -- topo da grade e borda esquerda (px a partir de baixo/direita)
end
local ultima = ""
-- 12/12 lote "Acabamento do HUD" (decisoes do usuario): Vida e Energia do lobo em BARRAS que diminuem, sem numero, no estilo
-- couro e madeira da mochila (moldura escura, aro de ferro; Vida vermelha, Energia dourada). Ao perder, a barra cai na hora e um
-- rastro claro desce devagar atras dela (mostra quanto foi perdido); ao ganhar, enche suave. So a tela: o servidor decide os valores.
local barras = Instance.new("Frame"); barras.Name = "BarrasLobo"; barras.Size = UDim2.fromOffset(220, 26)
barras.AnchorPoint = Vector2.new(0.5, 1); barras.Position = UDim2.new(0.5, 0, 1, -10)   -- 12/12 (usuario): embaixo, no centro, entre o andar e o pulo
barras.BackgroundColor3 = Color3.fromRGB(44, 30, 20); barras.BackgroundTransparency = 0.08; barras.Visible = false; barras.Parent = gui
do
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 7); c.Parent = barras
	local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(112, 104, 94); s.Thickness = 1.5; s.Parent = barras
end
local function novaBarra(nome, y, alt, cor, corRastro)
	local function redondo(o) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = o end
	local icone = Instance.new("Frame"); icone.Name = "Icone" .. nome; icone.Size = UDim2.fromOffset(8, 8); icone.Position = UDim2.fromOffset(7, y + alt / 2 - 4)
	icone.BackgroundColor3 = cor; icone.BorderSizePixel = 0; redondo(icone); icone.Parent = barras
	local fundo = Instance.new("Frame"); fundo.Name = "Barra" .. nome; fundo.Size = UDim2.new(1, -28, 0, alt); fundo.Position = UDim2.fromOffset(20, y)
	fundo.BackgroundColor3 = Color3.fromRGB(22, 16, 10); fundo.BorderSizePixel = 0; fundo.ClipsDescendants = true; redondo(fundo); fundo.Parent = barras
	local rastro = Instance.new("Frame"); rastro.Name = "Rastro"; rastro.Size = UDim2.fromScale(1, 1); rastro.BackgroundColor3 = corRastro
	rastro.BorderSizePixel = 0; redondo(rastro); rastro.Parent = fundo
	local cheio = Instance.new("Frame"); cheio.Name = "Cheio"; cheio.Size = UDim2.fromScale(1, 1); cheio.BackgroundColor3 = cor
	cheio.BorderSizePixel = 0; cheio.ZIndex = 2; redondo(cheio); cheio.Parent = fundo
	return {fundo = fundo, rastro = rastro, cheio = cheio, v = nil}
end
local bVida = novaBarra("Vida", 5, 8, Color3.fromRGB(178, 46, 40), Color3.fromRGB(242, 206, 168))
local bEnergia = novaBarra("Energia", 16, 5, Color3.fromRGB(214, 176, 104), Color3.fromRGB(250, 238, 206))
local function porBarra(b, f)
	f = math.clamp(f, 0, 1)
	if b.v == nil then b.cheio.Size = UDim2.fromScale(f, 1); b.rastro.Size = UDim2.fromScale(f, 1); b.v = f; return end
	if math.abs(f - b.v) < 0.0005 then return end
	if b.tc then b.tc:Cancel() end
	if f < b.v then                                                       -- perdeu: cai na hora, o rastro desce devagar depois
		b.cheio.Size = UDim2.fromScale(f, 1)
		if b.tr then b.tr:Cancel() end
		b.tr = TweenService:Create(b.rastro, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.35), {Size = UDim2.fromScale(f, 1)})
		b.tr:Play()
	else                                                                  -- ganhou: enche suave; o rastro acompanha
		if b.tr then b.tr:Cancel() end
		if b.rastro.Size.X.Scale < f then b.rastro.Size = UDim2.fromScale(f, 1)
		else                                                              -- rastro ainda acima: continua descendo ate a barra (nao fica parado)
			b.tr = TweenService:Create(b.rastro, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromScale(f, 1)})
			b.tr:Play()
		end
		b.tc = TweenService:Create(b.cheio, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromScale(f, 1)})
		b.tc:Play()
	end
	b.v = f
end
task.spawn(function()
	while true do
		local m = meuLobo()
		-- 26/12: a pe os 4 atalhos do jogador ficam no mesmo lugar: as barras sobem e so aparecem com o lobo ferido ou cansado (tela limpa)
		local th = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("TelasHud"); local at = th and th.Enabled and th:FindFirstChild("Atalhos"); local ape = at and at.Visible or false
		barras.Position = UDim2.new(0.5, 0, 1, ape and -78 or -10)
		barras.Visible = m ~= nil and (not ape or (m:GetAttribute("Vida") or 0) < (m:GetAttribute("VidaMax") or 1) - 0.5 or (m:GetAttribute("Energia") or 0) < (m:GetAttribute("EnergiaMax") or 100) * 0.6)
		txt.Visible = false                                                -- 12/12 lote "HUD no PC": sem o bloco de texto (celular e PC); PC usa icones com a tecla
		if m then
			porBarra(bVida, (m:GetAttribute("Vida") or 0) / math.max(m:GetAttribute("VidaMax") or 1, 1))
			porBarra(bEnergia, (m:GetAttribute("Energia") or 0) / math.max(m:GetAttribute("EnergiaMax") or 100, 1))
		end
		task.wait(0.1)
	end
end)

-- 07/12 (lote "mira do Salto em alvos reais", decisoes do usuario): o cliente aceita como alvo os MESMOS corpos que o servidor
-- aceita (alvoValido do kit): Model com Humanoid vivo (personagem) ou criatura com atributo Criatura/GuardiaoNinho, Vida > 0
-- e sem Incapacitado - nao so a pasta de teste. O cliente so ESCOLHE e MOSTRA; o servidor decide tudo de novo (alcance 8-50,
-- linha de visao, protecao, energia, recarga, dano). Escolha sempre explicita: toque/mouse = exatamente o corpo tocado;
-- T = lobo montado primeiro, T de novo = o cavaleiro dele, T de novo = destrava. Alvo que o servidor recusaria = contorno
-- CINZA + motivo (estimativa do cliente; a resposta real do servidor continua aparecendo). Destaque nao atravessa paredes.
local CS = game:GetService("CollectionService")
local MIRA_RAIO = 50                                   -- = SaltoPredatorio.alcanceMax (busca limitada) [PROVISORIO]
local MIRA_MIN = 8                                     -- = SaltoPredatorio.alcanceMin
local function ehCriaturaCli(m) return m:GetAttribute("Criatura") == true or m:GetAttribute("GuardiaoNinho") == true end
local function alvoValidoCli(m)
	if typeof(m) ~= "Instance" or not m:IsA("Model") or not m:IsDescendantOf(workspace) then return false end
	if m == eu.Character or m:GetAttribute("DonoUserId") == eu.UserId then return false end      -- eu e meus animais
	local h = m:FindFirstChildOfClass("Humanoid")
	if h then return h.Health > 0 and (m.PrimaryPart or m:FindFirstChild("HumanoidRootPart")) ~= nil end
	if ehCriaturaCli(m) then
		if m:GetAttribute("Incapacitado") or m:GetAttribute("Estado") == "Morto" then return false end
		return (m:GetAttribute("Vida") or 1) > 0
	end
	return false
end
local function modeloAlvoCli(inst)                     -- sobe da parte ao Model do alvo (personagem/criatura)
	local m = inst and inst:FindFirstAncestorOfClass("Model")
	while m do
		if m:FindFirstChildOfClass("Humanoid") or ehCriaturaCli(m) then return m end
		m = m:FindFirstAncestorOfClass("Model")
	end
end
-- 18/12: caixa do alvo sem pecas perdidas (o Lobo Artico guarda moldes a ~2000 studs: a caixa dava 606x1807x612, a Mordida
-- "encostava" a ~130 studs e a mira apontava para o vazio). Caixa normal (ate 90 studs) = igual a antes.
local function caixaReal(m)
	local cf, sz = m:GetBoundingBox(); if math.max(sz.X, sz.Y, sz.Z) <= 90 then return cf, sz end
	local p = m:GetPivot().Position; local a, b
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and (d.Position - p).Magnitude <= 45 then
			local r = d.Size.Magnitude / 2; if r <= 45 then
				local x, y, z = d.CFrame.XVector:Abs() * d.Size.X / 2, d.CFrame.YVector:Abs() * d.Size.Y / 2, d.CFrame.ZVector:Abs() * d.Size.Z / 2
				local e = x + y + z; a = a and a:Min(d.Position - e) or d.Position - e; b = b and b:Max(d.Position + e) or d.Position + e
			end
		end
	end
	if not a then return cf, sz end
	return CFrame.new((a + b) / 2), b - a
end
local function centroCli(m) local cf = caixaReal(m); return cf.Position end
local function montariaDeCli(m)                        -- personagem montado -> lobo dele (atributos replicados do kit)
	local plr = Players:GetPlayerFromCharacter(m); if not plr then return nil end
	for _, x in ipairs(AREA:GetChildren()) do
		if x:IsA("Model") and x:GetAttribute("CavaleiroUserId") == plr.UserId then
			local f = x:GetAttribute("FaseMontaria"); if f == "montado" or f == "subindo" then return x end
		end
	end
end
local function cavaleiroDeCli(lobo)                    -- lobo montado -> personagem do cavaleiro
	local f = lobo:GetAttribute("FaseMontaria")
	if not (f == "montado" or f == "subindo") then return nil end
	local plr = Players:GetPlayerByUserId(lobo:GetAttribute("CavaleiroUserId") or 0)
	return plr and plr.Character
end
local function emZonaSeguraCli(pos)
	for _, z in ipairs(CS:GetTagged("ZonaSegura")) do
		if z:IsA("BasePart") then
			local p = z.CFrame:PointToObjectSpace(pos); local s = z.Size / 2
			if math.abs(p.X) <= s.X and math.abs(p.Y) <= s.Y and math.abs(p.Z) <= s.Z then return true end
		end
	end
	return false
end
local function motivoMira(lobo, m)                     -- estimativa do cliente do que o servidor recusaria (nil = parece valido)
	local dono = m:GetAttribute("DonoUserId")
	if m:GetAttribute("AliadoDe") == eu.UserId then return "aliado" end
	if Players:GetPlayerFromCharacter(m) and workspace:GetAttribute("PvPAtivo") ~= true then return "PvP desligado" end
	if dono and dono ~= 0 and dono ~= eu.UserId and workspace:GetAttribute("PvPAtivo") ~= true then return "PvP desligado" end
	local c = centroCli(m)
	if emZonaSeguraCli(c) then return "zona segura" end
	local p = lobo:GetPivot().Position; local d = Vector3.new(c.X - p.X, 0, c.Z - p.Z).Magnitude
	if d > MIRA_RAIO then return string.format("longe (%.0f)", d) end
	if d < MIRA_MIN then return string.format("perto demais (%.0f)", d) end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = {lobo}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	rp.FilterDescendantsInstances = ex
	local a = p + Vector3.new(0, 4.5, 0)
	local hit = workspace:Raycast(a, c - a, rp)
	if hit and not hit.Instance:IsDescendantOf(m) then return "sem visao" end
	return nil
end
local function logMira(txt)                            -- registro curto (testes): atributo LoboMiraLog do jogador local
	local s = (eu:GetAttribute("LoboMiraLog") or "") .. string.format("%.2f %s\n", workspace:GetServerTimeNow(), txt)
	if #s > 3000 then s = string.sub(s, -3000) end
	eu:SetAttribute("LoboMiraLog", s)
end
local function alvoSobMouse()
	local t = mouse.Target
	local m = modeloAlvoCli(t)
	if alvoValidoCli(m) then return m end
	return nil
end
-- mira (§1 do documento de poderes): ALVO TRAVADO -> MOUSE -> CAMERA. O servidor valida tudo de novo.
-- 07/12 r3 (lote "mira circular", decisoes do usuario): a selecao aparece SO como um anel fino branco (~28 px, ponto no meio)
-- no peito do alvo - sem contorno no corpo e sem texto sobre ele. Protegido (estimativa do cliente: zona segura, PvP desligado,
-- aliado, perto/longe) = anel cinza TRACEJADO. Sem visao (parede entre o lobo e o alvo, ou entre a camera e o ponto) = anel
-- escondido: nao revela corpo nem posicao. Sem alvo travado = anel menor semitransparente no CHAO, no ponto do Salto/Investida
-- (mouse no PC; camera no toque), sem escolher alvo. A recusa real continua vindo do servidor (aviso da Resposta).
local RunService = game:GetService("RunService")
local travado, miraAncora, miraMot = nil, nil, nil   -- miraAncora = {parte, off}: ponto do peito preso a parte-raiz (nao treme com os ossos)
local COR_MIRA, COR_PROT = Color3.fromRGB(250, 250, 245), Color3.fromRGB(165, 165, 165)
local function novoAnel(nome, px, transp)
	local f = Instance.new("Frame"); f.Name = nome; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Size = UDim2.fromOffset(px, px)
	f.BackgroundTransparency = 1; f.Visible = false
	local anel = Instance.new("Frame"); anel.Name = "Anel"; anel.Size = UDim2.fromScale(1, 1); anel.BackgroundTransparency = 1; anel.Parent = f
	Instance.new("UICorner", anel).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Name = "Traco"; st.Thickness = 2; st.Color = COR_MIRA; st.Transparency = transp; st.Parent = anel
	local pt = Instance.new("Frame"); pt.Name = "Ponto"; pt.AnchorPoint = Vector2.new(0.5, 0.5); pt.Position = UDim2.fromScale(0.5, 0.5)
	pt.Size = UDim2.fromOffset(4, 4); pt.BackgroundColor3 = COR_MIRA; pt.BackgroundTransparency = transp; pt.BorderSizePixel = 0; pt.Parent = f
	Instance.new("UICorner", pt).CornerRadius = UDim.new(0.5, 0)
	local tr = Instance.new("Folder"); tr.Name = "Tracejado"; tr.Parent = f               -- 8 tracos = anel tracejado (protegido)
	for i = 0, 7 do
		local a = i * math.pi / 4
		local s = Instance.new("Frame"); s.AnchorPoint = Vector2.new(0.5, 0.5); s.BorderSizePixel = 0; s.Visible = false
		s.Size = UDim2.fromOffset(math.floor(px * 0.22), 2); s.Rotation = math.deg(a) + 90; s.BackgroundColor3 = COR_PROT
		s.Position = UDim2.new(0.5, math.cos(a) * (px / 2 - 1), 0.5, math.sin(a) * (px / 2 - 1)); s.Parent = tr
	end
	f.Parent = gui
	return f
end
local anelAlvo = novoAnel("MiraAnelAlvo", 28, 0)          -- [PROVISORIO] 28 px, branco; protegido cinza tracejado
local anelChao = novoAnel("MiraAnelChao", 20, 0.45)       -- [PROVISORIO] 20 px, semitransparente
local function tracejar(sim)
	anelAlvo.Anel.Traco.Enabled = not sim; anelAlvo.Ponto.BackgroundColor3 = sim and COR_PROT or COR_MIRA
	for _, s in ipairs(anelAlvo.Tracejado:GetChildren()) do s.Visible = sim end
end
-- r4 (07/12, corretivo): so o anel sobre o alvo -> o nome padrao do Roblox do personagem SELECIONADO some so na tela de quem
-- mira (Humanoid.DisplayDistanceType local); volta exatamente como estava ao trocar, perder ou limpar o alvo.
local nomeOculto = nil                                  -- {h = Humanoid, antes = DisplayDistanceType}
local function restaurarNome()
	if nomeOculto and nomeOculto.h.Parent then nomeOculto.h.DisplayDistanceType = nomeOculto.antes end
	nomeOculto = nil
end
local function destravar(por)
	if travado and por then logMira("destravou: " .. por) end
	travado, miraAncora, miraMot = nil, nil, nil; anelAlvo.Visible = false          -- apaga NA HORA (nao espera o proximo quadro)
	restaurarNome()
end
-- ponto do PEITO do alvo, em coordenadas da parte-raiz: personagem = tronco; criatura = 22% do comprimento a frente do meio
-- da silhueta visivel e a 55% da altura (frente = LookVector do pivo, como no servidor). Calculado uma vez, na selecao.
local function ancoraPeito(alvo)
	local raiz = alvo:FindFirstChild("HumanoidRootPart") or alvo.PrimaryPart or alvo:FindFirstChildWhichIsA("BasePart", true)
	if not raiz then return nil end
	if alvo:FindFirstChildOfClass("Humanoid") then return {parte = raiz, off = CFrame.new(0, 0.6, 0)} end
	local piv = alvo:GetPivot(); local mn, mx
	for _, p in ipairs(alvo:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 0.95 then
			local h = p.Size / 2
			for _, s in ipairs({Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(1, -1, -1),
				Vector3.new(-1, 1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, -1, -1)}) do
				local q = piv:PointToObjectSpace(p.CFrame:PointToWorldSpace(h * s))
				mn = mn and mn:Min(q) or q; mx = mx and mx:Max(q) or q
			end
		end
	end
	if not mn then return {parte = raiz, off = CFrame.new()} end
	local meio = (mn + mx) / 2; local comp = mx.Z - mn.Z
	local peito = Vector3.new(meio.X, mn.Y + 0.55 * (mx.Y - mn.Y), meio.Z - 0.22 * comp)    -- frente = -Z do pivo
	return {parte = raiz, off = raiz.CFrame:ToObjectSpace(piv * CFrame.new(peito))}
end
local function selecionar(alvo, origem)
	destravar()
	travado = alvo; miraAncora = ancoraPeito(alvo)
	local hum = alvo:FindFirstChildOfClass("Humanoid")
	if hum then nomeOculto = {h = hum, antes = hum.DisplayDistanceType}; hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	local lobo = meuLobo(); miraMot = lobo and motivoMira(lobo, alvo) or nil
	tracejar(miraMot ~= nil and miraMot ~= "sem visao")
	ultima = "Alvo: " .. alvo.Name
	logMira("selecionou " .. alvo.Name .. " por " .. origem)
end
local function atualizarMarcaMira()                    -- estado do alvo travado (5x/s); solta o alvo invalido ou muito longe
	if not travado then return end
	local lobo = meuLobo()
	if not lobo or not alvoValidoCli(travado) then destravar("alvo invalido"); return end
	local c = centroCli(travado); local p = lobo:GetPivot().Position
	if (Vector3.new(c.X - p.X, 0, c.Z - p.Z)).Magnitude > MIRA_RAIO * 1.6 then destravar("alvo muito longe"); return end
	miraMot = motivoMira(lobo, travado)
	tracejar(miraMot ~= nil and miraMot ~= "sem visao")
	eu:SetAttribute("LoboMiraAlvo", travado.Name .. "|" .. (miraMot or "ok"))
end
task.spawn(function() while true do pcall(atualizarMarcaMira); task.wait(0.2) end end)
-- desenho do anel a cada quadro (posicao suavizada) + checagens de visao/chao a 10x/s. Custo medido em LoboMiraCusto (ms/quadro).
local visCam, chaoPt, tCheque, telaAlvo = false, nil, 0, nil
local custoAc, custoN = 0, 0
local function camVe(w, alvo)                          -- a camera ve o ponto? (so obstaculos: personagens e lobos nao contam)
	local cam = workspace.CurrentCamera
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = {alvo}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	local lb = meuLobo(); if lb then table.insert(ex, lb) end
	local mt = montariaDeCli(alvo); if mt then table.insert(ex, mt) end
	rp.FilterDescendantsInstances = ex
	return workspace:Raycast(cam.CFrame.Position, w - cam.CFrame.Position, rp) == nil
end
local function pontoChao(m)                            -- ponto do Salto/Investida sem alvo, no chao
	local p = m:GetPivot().Position + m:GetPivot().LookVector * Vector3.new(1, 0, 1) * 30   -- 29/12: sem alvo travado = a frente do lobo
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = {m}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	rp.FilterDescendantsInstances = ex
	local hit = workspace:Raycast(p + Vector3.new(0, 25, 0), Vector3.new(0, -80, 0), rp)
	return hit and hit.Position + Vector3.new(0, 0.2, 0) or p
end
RunService:BindToRenderStep("LoboMiraAnel", Enum.RenderPriority.Camera.Value + 5, function()
	local t0 = os.clock()
	local cam = workspace.CurrentCamera; local m = meuLobo()
	local cheque = t0 - tCheque > 0.1; if cheque then tCheque = t0 end
	if travado and miraAncora and miraAncora.parte.Parent then
		local w = (miraAncora.parte.CFrame * miraAncora.off).Position
		if cheque then visCam = camVe(w, travado) end
		local v, na = cam:WorldToScreenPoint(w)
		if na and visCam and miraMot ~= "sem visao" then
			local alvoP = Vector2.new(v.X, v.Y)
			telaAlvo = (telaAlvo and (telaAlvo - alvoP).Magnitude < 60) and telaAlvo:Lerp(alvoP, 0.6) or alvoP   -- suaviza sem arrastar
			anelAlvo.Position = UDim2.fromOffset(telaAlvo.X, telaAlvo.Y); anelAlvo.Visible = true
		else anelAlvo.Visible = false; telaAlvo = nil end
	else anelAlvo.Visible = false; telaAlvo = nil end
	if m and not travado then
		if cheque or not chaoPt then chaoPt = pontoChao(m) end
		local v, na = cam:WorldToScreenPoint(chaoPt)
		anelChao.Visible = na; anelChao.Position = UDim2.fromOffset(v.X, v.Y)
	else anelChao.Visible = false end
	custoAc += os.clock() - t0; custoN += 1
	if custoN >= 120 then eu:SetAttribute("LoboMiraCusto", string.format("%.4f", custoAc / custoN * 1000)); custoAc, custoN = 0, 0 end
end)
-- lista LIMITADA de corpos candidatos (personagens + criaturas da area de teste e do workspace raiz), so ao travar/tocar
local function candidatosMira()
	local lista, vistos = {}, {}
	local function add(m) if m and not vistos[m] and alvoValidoCli(m) then vistos[m] = true; table.insert(lista, m) end end
	for _, pl in ipairs(Players:GetPlayers()) do add(pl.Character) end
	for _, x in ipairs(AREA:GetChildren()) do if x:IsA("Model") then add(x) end end
	local pa = AREA:FindFirstChild("Alvos"); if pa then for _, x in ipairs(pa:GetChildren()) do add(x) end end
	for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Model") and ehCriaturaCli(x) then add(x) end end
	for _, x in ipairs(game:GetService("CollectionService"):GetTagged("ArmasCriatura")) do if x:IsA("Model") and x:IsDescendantOf(workspace) and (x:GetPivot().Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 160 then add(x) end end   -- 29/12: todos os animais
	return lista
end
local function quemAFrente(m)                          -- 29/12: sem alvo travado, o primeiro corpo na frente do lobo (cone de 20 graus)
	local pv = m:GetPivot(); local f = pv.LookVector * Vector3.new(1, 0, 1); local mel, md
	for _, a in ipairs(candidatosMira()) do
		local d = (centroCli(a) - pv.Position) * Vector3.new(1, 0, 1)
		if d.Magnitude > 0.1 and d.Magnitude <= MIRA_RAIO and d.Unit:Dot(f.Unit) > 0.94 and (not md or d.Magnitude < md) then mel, md = a, d.Magnitude end
	end
	return mel
end
-- T: lobo montado primeiro; T de novo no mesmo lobo = o cavaleiro dele; T de novo = destrava
local function travar(m)
	if travado then
		local cav = cavaleiroDeCli(travado)
		if cav and alvoValidoCli(cav) then selecionar(cav, "T (cavaleiro do lobo travado)"); return end
		destravar("T"); ultima = "Alvo destravado"; return
	end
	local cam = workspace.CurrentCamera; local frente = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z).Unit
	local p = m:GetPivot().Position; local melhor, md = nil, math.huge
	for _, a in ipairs(candidatosMira()) do
		local c = centroCli(a); local dh = Vector3.new(c.X - p.X, 0, c.Z - p.Z)
		if dh.Magnitude <= MIRA_RAIO and dh.Magnitude > 0.1 and math.deg(math.acos(math.clamp(dh.Unit:Dot(frente), -1, 1))) <= 30 and dh.Magnitude < md then
			melhor, md = a, dh.Magnitude
		end
	end
	if not melhor then ultima = "Trava: nenhum alvo a frente (50 studs, 60 graus)"; logMira("T: nenhum alvo"); return end
	local mont = montariaDeCli(melhor); if mont and alvoValidoCli(mont) then melhor = mont end   -- lobo montado primeiro
	selecionar(melhor, "T")
end
-- TOQUE: toque curto num corpo da cena seleciona EXATAMENTE esse corpo; toque no vazio limpa. Toques em botoes nao contam.
UIS.TouchTapInWorld:Connect(function(pos, processado)
	if processado then return end
	local m = meuLobo(); if not m then return end
	local cam = workspace.CurrentCamera; local raio = cam:ViewportPointToRay(pos.X, pos.Y)   -- TouchTapInWorld entrega coordenadas de VIEWPORT (com a faixa do topo; medido 07/12)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = {m, eu.Character}
	local hit = workspace:Raycast(raio.Origin, raio.Direction * 300, rp)
	local alvo = hit and modeloAlvoCli(hit.Instance)
	if alvo and alvoValidoCli(alvo) then selecionar(alvo, "toque")
	elseif travado then destravar("toque no vazio") end
end)
local function pontoMira(m, semMouse)   -- 02/12: semMouse = pedido pelo BOTAO de toque (o ponto do toque e o proprio botao)
	if travado and alvoValidoCli(travado) then return travado end
	if travado then destravar("alvo invalido") end
	return quemAFrente(m) or m:GetPivot().Position + m:GetPivot().LookVector * Vector3.new(1, 0, 1) * 30   -- 29/12 (regra do usuario): sem mira = a frente
end
-- ------------------------------------------------------------------ 01/12 FINALIZAR por comando do dono (decisoes 30/11)
-- O cliente so MOSTRA e PEDE: contorno no caido mais a frente do lobo; botao "Finalizar" quando o alvo parece elegivel;
-- PedidoKit(lobo, "Finalizar", alvo). O servidor confere tudo de novo e responde com o motivo (aviso curto).
-- Teclado G, controle Y, toque/clique no botao. T alterna entre caidos quando houver caidos perto.
-- Cores: cinza = caido mas nao finalizavel (motivo no rotulo); laranja = pode finalizar. Nao agir = poupar.
local FIN_ALCANCE = 15                     -- dica no cliente (pivo a pivo); o servidor mede ate a superficie (ordemAlcance 10)
local FIN_VIDA_PVP = 0.35                  -- = finalizar.vidaAlvoMax (o servidor decide; aqui so esconde o botao)
local FIN_COR_OK, FIN_COR_NAO = Color3.fromRGB(255, 120, 40), Color3.fromRGB(200, 200, 200)
local finSel, finLista, finAguarda, finMotivo = nil, {}, 0, nil
shared.LoboFinLog = shared.LoboFinLog or {}          -- registro curto (testes): pedidos e respostas com a hora do servidor
local finMarca = Instance.new("Highlight"); finMarca.Name = "FinalizarMarca"; finMarca.FillTransparency = 1; finMarca.OutlineTransparency = 0.1
local finBotao = Instance.new("TextButton"); finBotao.Name = "BotaoFinalizar"; finBotao.Size = UDim2.new(0, 176, 0, 64)
finBotao.Position = UDim2.new(1, -196, 1, -278); finBotao.BackgroundColor3 = FIN_COR_OK; finBotao.BackgroundTransparency = 0.08
finBotao.TextColor3 = Color3.new(1, 1, 1); finBotao.Font = Enum.Font.GothamBold; finBotao.TextSize = 20; finBotao.RichText = true
finBotao.Text = "FINALIZAR <font size=\"13\">[G / Y]</font>"; finBotao.Visible = false; finBotao.AutoButtonColor = true
Instance.new("UICorner", finBotao).CornerRadius = UDim.new(0, 14); finBotao.Parent = gui
local finRotulo = Instance.new("TextLabel"); finRotulo.Name = "RotuloFinalizar"; finRotulo.Size = UDim2.new(0, 260, 0, 26)
finRotulo.Position = UDim2.new(1, -280, 1, -306); finRotulo.BackgroundTransparency = 0.35; finRotulo.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
finRotulo.TextColor3 = Color3.fromRGB(230, 230, 230); finRotulo.Font = Enum.Font.GothamMedium; finRotulo.TextSize = 14; finRotulo.Visible = false
Instance.new("UICorner", finRotulo).CornerRadius = UDim.new(0, 8); finRotulo.Parent = gui
local finAviso = Instance.new("TextLabel"); finAviso.Name = "AvisoFinalizar"; finAviso.Size = UDim2.new(0, 460, 0, 34)
finAviso.Position = UDim2.new(0.5, -230, 0, 92); finAviso.BackgroundTransparency = 0.25; finAviso.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
finAviso.TextColor3 = Color3.new(1, 1, 1); finAviso.Font = Enum.Font.GothamBold; finAviso.TextSize = 17; finAviso.Visible = false
Instance.new("UICorner", finAviso).CornerRadius = UDim.new(0, 10); finAviso.Parent = gui
local finAvisoId = 0
local function finToast(t, cor)
	finAvisoId += 1; local id = finAvisoId
	local cam = workspace.CurrentCamera; local vp = cam and cam.ViewportSize or Vector2.new(1000, 600)
	local w = math.min(460, vp.X - 24)   -- 02/12: nunca mais largo que a tela; quebra em ate 2 linhas
	if ehToque() and vp.X > vp.Y then w = math.min(w, 2 * (vp.X / 2 - 200)) end   -- deitado: nao cobre a coluna da direita (FINALIZAR/montaria)
	local h = math.max(34, TextService:GetTextSize(t, 17, Enum.Font.GothamBold, Vector2.new(w - 16, 200)).Y + 12)
	finAviso.TextWrapped = true; finAviso.Size = UDim2.new(0, w, 0, h); finAviso.Position = UDim2.new(0.5, -w / 2, 0, 92)
	finAviso.Text = t; finAviso.TextColor3 = cor or Color3.new(1, 1, 1); finAviso.Visible = true
	task.delay(2.6, function() if finAvisoId == id then finAviso.Visible = false end end)
end
local function finCandidato(m, lobo)
	if m == lobo or not m:IsA("Model") or not m:GetAttribute("Caido") then return false end
	if (m:GetAttribute("CaidoAte") or 0) <= workspace:GetServerTimeNow() then return false end
	if Players:GetPlayerFromCharacter(m) then return false end
	return (m:GetAttribute("Vida") or 0) > 0 and not m:GetAttribute("Incapacitado")
end
local function finMotivoNao(m, lobo)
	local dono = m:GetAttribute("DonoUserId") or 0
	if dono == eu.UserId then return "seu próprio animal" end
	if m:GetAttribute("AliadoDe") == eu.UserId then return "aliado" end
	if dono ~= 0 then
		if workspace:GetAttribute("PvPAtivo") ~= true then return "PvP desligado" end
		local v = (m:GetAttribute("Vida") or 0) / math.max(m:GetAttribute("VidaMax") or 1, 1)
		if v > FIN_VIDA_PVP then return string.format("forte demais (vida %d%% > 35%%)", math.floor(v * 100 + 0.5)) end
	end
	local fase = lobo:GetAttribute("FaseMontaria")
	if fase and fase ~= "montado" and fase ~= "livre" then return "montaria em transição" end
	return nil
end
local function finAtualizar()
	local lobo = meuLobo()
	local lista = {}
	if lobo then
		local p = lobo:GetPivot(); local fr = Vector3.new(p.LookVector.X, 0, p.LookVector.Z).Unit
		local function ver(m)
			if finCandidato(m, lobo) then
				local d = m:GetPivot().Position - p.Position; local dh = Vector3.new(d.X, 0, d.Z)
				if dh.Magnitude <= FIN_ALCANCE then
					local ang = dh.Magnitude > 0.1 and math.acos(math.clamp(dh.Unit:Dot(fr), -1, 1)) or 0
					table.insert(lista, {m = m, nota = ang * 6 + dh.Magnitude})
				end
			end
		end
		for _, m in ipairs(AREA:GetChildren()) do ver(m) end
		local pa = AREA:FindFirstChild("Alvos"); if pa then for _, m in ipairs(pa:GetChildren()) do ver(m) end end
		table.sort(lista, function(x, y) return x.nota < y.nota end)
	end
	finLista = {}; for _, x in ipairs(lista) do table.insert(finLista, x.m) end
	if not (finSel and table.find(finLista, finSel)) then finSel = finLista[1] end
	local emCurso = lobo and (lobo:GetAttribute("OrdemFinalizar") ~= nil or (finSel and finSel:GetAttribute("FinalizacaoDe") == lobo.Name))
	finMotivo = (finSel and lobo) and finMotivoNao(finSel, lobo) or nil
	if finSel and lobo then
		finMarca.OutlineColor = finMotivo and FIN_COR_NAO or FIN_COR_OK; finMarca.Adornee = finSel; 
		if finMarca.Parent ~= finSel and not pcall(function() finMarca.Parent = finSel end) then finMarca = finMarca:Clone(); finMarca.Adornee = finSel; finMarca.Parent = finSel end   -- 24/12 revisao: o alvo sumiu e levou a marca junto
		finRotulo.Visible = true
		finRotulo.Text = emCurso and "Finalizando…" or (finMotivo and ("Caído — não pode: " .. finMotivo) or ("Caído: " .. finSel.Name .. (#finLista > 1 and "  (T troca)" or "")))
		finBotao.Visible = not emCurso and finMotivo == nil
	else
		finRotulo.Visible = false; finBotao.Visible = false
		pcall(function() finMarca.Adornee = nil; finMarca.Parent = nil end)
	end
end
local telaChave = nil
local function finTela()   -- 02/12: posicoes por aparelho (so refaz quando tela/aparelho mudam)
	local cam = workspace.CurrentCamera; if not cam then return end
	local vp = cam.ViewportSize; local toque = ehToque()
	local pad = (not toque) and UIS.PreferredInput == Enum.PreferredInput.Gamepad
	local chave = string.format("%d,%d,%s,%s", vp.X, vp.Y, tostring(toque), tostring(pad))
	if chave == telaChave then return end
	telaChave = chave
	if toque then
		-- 02/12 r2 (grade): em pe, FINALIZAR acima da grade dos poderes; deitado (altura ~380) acima nao cabe (o rotulo bate no
		-- Descer), entao vai a ESQUERDA da grade, embaixo, fora da area do analogico (40% esquerdos da tela).
		local g = gradeToque(vp)
		local x, topo
		if vp.X > vp.Y then
			x = -(g.esq + 8 + 176); topo = 12 + 56
		else
			x = -192; topo = g.topo + 12 + 56
		end
		finBotao.Size = UDim2.new(0, 176, 0, 56); finBotao.Position = UDim2.new(1, x, 1, -topo); finBotao.Text = "FINALIZAR"
		finRotulo.Size = UDim2.new(0, 176, 0, 40); finRotulo.TextWrapped = true; finRotulo.Position = UDim2.new(1, x, 1, -(topo + 44))
		txt.Size = UDim2.new(0, 220, 0, 24); txt.Position = UDim2.new(0, 12, 0, 6)   -- canto superior esquerdo: deitado, o centro encosta no rotulo do FINALIZAR
		txt.TextXAlignment = Enum.TextXAlignment.Center; txt.TextYAlignment = Enum.TextYAlignment.Center
	else
		finBotao.Size = UDim2.new(0, 176, 0, 64); finBotao.Position = UDim2.new(1, -196, 1, -278)
		finBotao.Text = "FINALIZAR <font size=\"13\">[" .. (pad and "Y" or "G") .. "]</font>"
		finRotulo.Size = UDim2.new(0, 260, 0, 26); finRotulo.TextWrapped = false; finRotulo.Position = UDim2.new(1, -280, 1, -306)
		txt.Size = UDim2.new(0, 360, 0, 92); txt.Position = UDim2.new(0, 12, 1, -104)
		txt.TextXAlignment = Enum.TextXAlignment.Left; txt.TextYAlignment = Enum.TextYAlignment.Top
	end
end
task.spawn(function() while true do pcall(finTela); pcall(finAtualizar); task.wait(0.1) end end)
local function finPedir(origem)
	local lobo = meuLobo(); if not lobo then return end
	if not finSel then finToast("Nenhum alvo caído perto"); return end
	if finMotivo then finToast("Não pode finalizar: " .. finMotivo, Color3.fromRGB(255, 200, 120)); return end
	if os.clock() < finAguarda then return end
	finAguarda = os.clock() + 1.0
	if #shared.LoboFinLog > 60 then table.clear(shared.LoboFinLog) end         -- 24/12 revisao: nao cresce sem fim
	table.insert(shared.LoboFinLog, {t = workspace:GetServerTimeNow(), tipo = "pedido", origem = origem, alvo = finSel.Name})
	PEDIDO:FireServer(lobo, "Finalizar", finSel)
end
local function finCiclar()
	if #finLista < 2 then return false end
	local i = table.find(finLista, finSel) or 0
	finSel = finLista[i % #finLista + 1]; finToast("Alvo: " .. finSel.Name); return true
end
finBotao.Activated:Connect(function(inp) finPedir((inp and inp.UserInputType == Enum.UserInputType.Touch) and "toque" or "botao") end)
EVENTO.OnClientEvent:Connect(function(tipo, m, a, b, c)
	if tipo == "Resposta" and a == "Finalizar" then
		table.insert(shared.LoboFinLog, {t = workspace:GetServerTimeNow(), tipo = "resposta", ok = b, motivo = c})
		if b then finToast("Finalizar: " .. tostring(c), Color3.fromRGB(255, 170, 90)) else finAguarda = 0; finToast("Recusado: " .. tostring(c), Color3.fromRGB(255, 120, 120)) end
	end
end)
-- ------------------------------------------------------------------ 02/12 botoes dos PODERES no toque (lote aprovado 02/12)
-- Decisoes do usuario: icones desenhados por codigo (IconesLobo, sem asset), segundo arco em volta do pulo do Roblox, a pe e
-- montado, sem botao Travar. So o DONO e so no TOQUE. Cada botao envia o MESMO pedido da tecla (pedirPoder; Salto e Investida
-- com a mesma mira). Retorno SO por sinais do servidor: atributo Energia (apaga sem energia), atributo Recarga_<nome>
-- (escurece + contagem a partir de quando o servidor grava a recarga), Resposta ok/recusa (brilho verde / vermelho + motivo).
-- Arco de dentro (raio do Correr/Passo): Mordida a 70 graus. Arco de fora: Garra 80, Investida 108, Salto 136, Uivo 164.
-- Nada aqui muda regra, dano, energia, recarga, alcance ou validacao (o servidor decide tudo). [PROVISORIO: icones e posicoes]
local CFG = require(PASTA:WaitForChild("ConfigKitLobo"))
shared.LoboBtnLog = shared.LoboBtnLog or {}           -- registro curto (testes): pedido (origem tecla/toque) e resposta
local btnLinhas = {}                                   -- copia em texto no atributo LoboBtnLog do jogador local (legivel pelo teste)
local function logBtn(x)
	x.t = workspace:GetServerTimeNow(); table.insert(shared.LoboBtnLog, x); if #shared.LoboBtnLog > 300 then table.remove(shared.LoboBtnLog, 1) end
	table.insert(btnLinhas, string.format("%.2f %s %s %s %s", x.t, x.tipo, x.acao, tostring(x.origem), tostring(x.ok == nil and (x.seg or "") or (tostring(x.ok) .. " " .. tostring(x.motivo or "")))))
	if #btnLinhas > 60 then table.remove(btnLinhas, 1) end
	eu:SetAttribute("LoboBtnLog", table.concat(btnLinhas, "\n"))
end
local ultimaOrigem = {}
local function pedirPoder(m, acao, origem)
	local dados
	local semMouse = origem == "toque" or origem == "botao"   -- botao: mira = alvo travado ou camera (igual ao celular sem mouse)
	if acao == "SaltoPredatorio" then dados = pontoMira(m, semMouse)
	elseif acao == "Mordida" or acao == "Garra" then   -- r3: com alvo travado o lobo vira ate 45 graus para ele (o servidor decide); sem alvo = a frente
		if travado and alvoValidoCli(travado) then dados = travado end
	elseif acao == "Investida" then
		local alvo = pontoMira(m, semMouse)
		local pt = typeof(alvo) == "Instance" and alvo:GetPivot().Position or alvo
		local d = pt - m:GetPivot().Position
		dados = Vector3.new(d.X, 0, d.Z)
	end
	ultimaOrigem[acao] = origem
	logBtn({tipo = "pedido", acao = acao, origem = origem})
	PEDIDO:FireServer(m, acao, dados)
end
local okIc, ICONES = pcall(function() return require(script:WaitForChild("IconesLobo", 5)) end)
if not okIc then ICONES = nil end
local PODERES = {
	{acao = "Mordida", tecla = "V", icone = "mordida", rot = "Morder", col = "c0", fil = "r0", grande = true, cfg = CFG.Basico.Mordida},
	{acao = "Garra", tecla = "B", icone = "garra", rot = "Garra", col = "c1", fil = "r0", cfg = CFG.Basico.Garra},
	{acao = "Investida", tecla = "C", icone = "investida", rot = "Invest.", col = "c2", fil = "r0", cfg = CFG.Investida},
	{acao = "SaltoPredatorio", tecla = "Z", icone = "salto", rot = "Salto", col = "c0", fil = "r1", cfg = CFG.SaltoPredatorio, energiaMin = CFG.SaltoPredatorio.energiaSemAlvo},
	{acao = "UivoAncestral", tecla = "X", icone = "uivo", rot = "Uivo", col = "c1", fil = "r1", cfg = CFG.UivoAncestral},
}
local PB_DESL, PB_APERTO, PB_OK, PB_NAO = Color3.fromRGB(30, 40, 34), Color3.fromRGB(70, 110, 78), Color3.fromRGB(60, 150, 75), Color3.fromRGB(170, 45, 40)
local PB_ICONE, PB_TRACO = Color3.fromRGB(235, 240, 215), Color3.fromRGB(150, 230, 150)
local pbQuadro = Instance.new("Frame"); pbQuadro.Name = "PoderesToque"; pbQuadro.BackgroundTransparency = 1; pbQuadro.Size = UDim2.fromScale(1, 1)
pbQuadro.Visible = false; pbQuadro.Parent = gui
for _, p in ipairs(PODERES) do
	local t = p.grande and 64 or 52; local cant = UDim.new(0, p.grande and 14 or 12)   -- r2: quadrado arredondado (grade)
	local b = Instance.new("TextButton"); b.Name = "Btn_" .. p.acao; b.Size = UDim2.new(0, t, 0, t); b.Text = ""; b.AutoButtonColor = false
	b.BackgroundColor3 = PB_DESL; b.BackgroundTransparency = 0.15
	Instance.new("UICorner", b).CornerRadius = cant
	local st = Instance.new("UIStroke"); st.Thickness = 2; st.Color = PB_TRACO; st.Transparency = 0.6; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.Parent = b
	local c = ICONES and ICONES.conteudo(p.icone)
	local ic
	if c then
		ic = Instance.new("ImageLabel"); ic.ImageContent = c; ic.ImageColor3 = PB_ICONE
	else                                                                   -- sem EditableImage: nome curto
		ic = Instance.new("TextLabel"); ic.Text = p.rot; ic.TextColor3 = PB_ICONE; ic.Font = Enum.Font.GothamBold; ic.TextSize = 12
	end
	ic.Name = "Icone"; ic.BackgroundTransparency = 1; ic.AnchorPoint = Vector2.new(0.5, 0.5); ic.Position = UDim2.fromScale(0.5, 0.5)
	ic.Size = UDim2.fromScale(0.68, 0.68); ic.Parent = b
	local esc = Instance.new("Frame"); esc.Name = "Recarga"; esc.BackgroundColor3 = Color3.new(0, 0, 0); esc.BackgroundTransparency = 0.4
	esc.Size = UDim2.fromScale(1, 1); esc.Visible = false; esc.ZIndex = 2; Instance.new("UICorner", esc).CornerRadius = cant; esc.Parent = b
	local cont = Instance.new("TextLabel"); cont.Name = "Contagem"; cont.BackgroundTransparency = 1; cont.Size = UDim2.fromScale(1, 1); cont.ZIndex = 3
	cont.TextColor3 = Color3.new(1, 1, 1); cont.Font = Enum.Font.GothamBold; cont.TextSize = 20; cont.Text = ""; cont.TextStrokeTransparency = 0.4; cont.Parent = b
	local tk = Instance.new("TextLabel"); tk.Name = "Tecla"; tk.Text = p.tecla; tk.Size = UDim2.fromOffset(16, 14); tk.AnchorPoint = Vector2.new(1, 1)
	tk.Position = UDim2.new(1, -2, 1, -2); tk.BackgroundColor3 = Color3.fromRGB(44, 30, 20); tk.BackgroundTransparency = 0.1; tk.TextColor3 = PB_ICONE
	tk.Font = Enum.Font.GothamBold; tk.TextSize = 11; tk.ZIndex = 4; tk.Visible = false; Instance.new("UICorner", tk).CornerRadius = UDim.new(0, 4); tk.Parent = b   -- PC: tecla no canto
	p.btn, p.st, p.ic, p.esc, p.cont, p.tk, p.t = b, st, ic, esc, cont, tk, t
	p.flashAte, p.flashCor, p.apertado = 0, nil, false
	b.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then p.apertado = true end
	end)
	b.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then p.apertado = false end
	end)
	b.Activated:Connect(function(inp)
		local m = meuLobo(); if not m then return end
		pedirPoder(m, p.acao, (inp and inp.UserInputType == Enum.UserInputType.Touch) and "toque" or "botao")
	end)
	b.Parent = pbQuadro
end
local function posPoderes(vp)
	local g = gradeToque(vp)
	for _, p in ipairs(PODERES) do
		local m = p.grande and g.M / 2 or g.B / 2
		p.btn.Size = UDim2.fromOffset(p.t, p.t); p.tk.Visible = false
		p.btn.Position = UDim2.new(1, -g[p.col] - m, 1, -g[p.fil] - m)
	end
end
-- 12/12 lote "HUD no PC" (decisao do usuario: icones com a letra): no PC os mesmos botoes numa FILEIRA embaixo a direita, na
-- ordem do teclado (Z X C V B), 48 px, com a tecla no canto; clicar tambem usa o poder. Sobe se a tela for estreita e
-- a fileira encostar nas barras do lobo (embaixo, no centro). Mesma conta no LoboMontaria_Cliente (Correr/Passo acima). [PROVISORIO]
local PC_B, PC_G, PC_MARGEM = 48, 8, 16
local function fileiraPC(vp)
	local larg = 5 * PC_B + 4 * PC_G
	local esq = vp.X - PC_MARGEM - larg
	local fundo = (vp.X / 2 + 110 + 8 > esq) and 46 or PC_MARGEM
	return esq, fundo
end
local ORDEM_PC = {SaltoPredatorio = 0, UivoAncestral = 1, Investida = 2, Mordida = 3, Garra = 4}
local function posPoderesPC(vp)
	local esq, fundo = fileiraPC(vp)
	for _, p in ipairs(PODERES) do
		p.btn.Size = UDim2.fromOffset(PC_B, PC_B); p.tk.Visible = true
		p.btn.Position = UDim2.new(0, esq + ORDEM_PC[p.acao] * (PC_B + PC_G), 1, -fundo - PC_B)
	end
end
-- recarga estimada SO de sinais do servidor: quando Recarga_<nome> muda, o servidor acabou de gastar (fim = agora + recarga
-- da config); a diferenca entre os relogios sai dai e vale para os outros poderes. Recusa "recarga N s" corrige.
local recFim, offRel = {}, nil
local function porAcao(a) for _, p in ipairs(PODERES) do if p.acao == a then return p end end end
local ligado, ligacoes = nil, {}
local function ligarLobo(m)
	if ligado == m then return end
	for _, c in ipairs(ligacoes) do c:Disconnect() end; ligacoes = {}; ligado = m; recFim = {}
	if not m then return end
	for _, p in ipairs(PODERES) do
		table.insert(ligacoes, m:GetAttributeChangedSignal("Recarga_" .. p.acao):Connect(function()
			local R = m:GetAttribute("Recarga_" .. p.acao); if type(R) ~= "number" then return end
			offRel = R - (p.cfg.recarga or 0) - os.clock()
			recFim[p.acao] = os.clock() + (p.cfg.recarga or 0)
			logBtn({tipo = "recarga", acao = p.acao, seg = p.cfg.recarga})
		end))
	end
end
-- Salto ENCADEADO (servidor: 2o salto ate cadeiaJanela s, sem recarga e com metade da energia). 03/12 r2: o servidor so
-- fica LIVRE e abre a janela em t0 + golpe + planeio + 0,49 (t0 = inicio do salto, quando ele responde "ok"); o pouso
-- (SaltoPouso) vem ~0,5 s antes e um toque ali recebia "ocupado". Agora: a resposta ok do 1o salto marca t0 no cliente, o
-- SaltoPouso (cadeia=false) confirma que o salto terminou, e o botao so acende "encadeado" de t0 + FIM ate o fim da janela
-- (menos 0,15 s de margem para a latencia). SALTO_FIM_EXTRA espelha o 0,49 do servidor (ate(L, t0, golpe + planeio + 0.49)).
local SP_CFG = CFG.SaltoPredatorio
local SALTO_FIM_EXTRA = 0.49
local cadeiaDe, cadeiaAte, saltoT0 = 0, 0, nil
EVENTO.OnClientEvent:Connect(function(tipo, m, a)
	if tipo == "SaltoPouso" and m == meuLobo() and type(a) == "table" and not a.cadeia and saltoT0 then
		cadeiaDe = saltoT0 + (SP_CFG.golpe or 0.86) + (SP_CFG.planeio or 0.6) + SALTO_FIM_EXTRA
		cadeiaAte = cadeiaDe + (SP_CFG.cadeiaJanela or 2) - 0.15; saltoT0 = nil
		logBtn({tipo = "janela", acao = "SaltoPredatorio", seg = string.format("de +%.2f s", cadeiaDe - os.clock())})
	end
end)
EVENTO.OnClientEvent:Connect(function(tipo, m, a, b, c)
	if tipo ~= "Resposta" then return end
	local p = porAcao(a); if not p then return end
	if a == "SaltoPredatorio" and b then
		local agora = os.clock()
		saltoT0 = not (agora >= cadeiaDe and agora < cadeiaAte) and agora or nil   -- salto encadeado nao abre outra janela
		cadeiaDe, cadeiaAte = 0, 0
	end
	logBtn({tipo = "resposta", acao = a, ok = b, motivo = c, origem = ultimaOrigem[a]})
	p.flashAte = os.clock() + (b and 0.3 or 0.6); p.flashCor = b and PB_OK or PB_NAO
	if not b then
		local n = tonumber(string.match(tostring(c or ""), "recarga%s+([%d%.]+)"))
		if n then
			recFim[a] = os.clock() + n
			local R = m and m:GetAttribute("Recarga_" .. a); if type(R) == "number" then offRel = R - recFim[a] end
		end
		if pbQuadro.Visible then finToast("Recusado: " .. tostring(c), Color3.fromRGB(255, 140, 120)) end
	end
end)
-- 10/12 (decisao do usuario): botao DESCANSAR no toque, a pe, no lugar do "Descer" (que so existe montado)
local dsBtn = Instance.new("TextButton"); dsBtn.Name = "Btn_Descansar"; dsBtn.Size = UDim2.new(0, 112, 0, 44); dsBtn.Position = UDim2.new(1, -124, 0, 8)
dsBtn.BackgroundColor3 = PB_DESL; dsBtn.BackgroundTransparency = 0.15; dsBtn.TextColor3 = Color3.new(1, 1, 1); dsBtn.Font = Enum.Font.GothamBold
dsBtn.TextSize = 14; dsBtn.Text = "DESCANSAR"; dsBtn.Visible = false; Instance.new("UICorner", dsBtn).CornerRadius = UDim.new(1, 0); dsBtn.Parent = gui
dsBtn.Activated:Connect(function() local m = meuLobo(); if m then pedirPoder(m, "Descansar", "toque") end end)
EVENTO.OnClientEvent:Connect(function(tipo, _, a, ok, por) if tipo == "Resposta" and a == "Descansar" and not ok then finToast("Recusado: " .. tostring(por), Color3.fromRGB(255, 140, 120)) end end)
-- 12/12 lote "Meus animais" (decisoes do usuario): sem botao CHAMAR LOBO nem contagem na tela. O lobo tem um cartao no painel
-- comum ReplicatedStorage.Comum.PainelMeusAnimais (icone de pata no canto): lugar (Com voce / No mundo / No refugio) e estado
-- (Caido / Descansando); no refugio, o Chamar fica no cartao, apagado com o anel enchendo ate o fim da espera (sem texto).
-- O servidor continua decidindo (K.chamar recusa antes do tempo); a tecla R chama quando a espera acabou, sem mensagem.
local CHAMAR_SEG = (CFG.Refugio and CFG.Refugio.chamarSeg) or 60
local function faltaChamar(m) return (m:GetAttribute("RefugioAte") or 0) - workspace:GetServerTimeNow() end
local function textoIdade(m)                                                  -- 20/12 lote "Finalizar o Lobo Ancestral": idade no cartao do animal
	local n = m:GetAttribute("IdadeNome"); if not n then return nil end
	local p = m:GetAttribute("ProximaIdadeEm"); if not p or n == "Adulto" then return n end   -- Adulto -> Anciao demora dias: sem contagem
	local s = math.max(0, p - workspace:GetServerTimeNow())
	return (n == "Pré-adulto" and "Pré-ad." or n) .. " " .. ((s > 86400 or n == "Pré-adulto") and string.format("%dd", math.max(1, math.ceil(s / 86400))) or string.format("%dh", math.max(1, math.ceil(s / 3600))))   -- curto: cabe no cartao (124 px): tempo ate crescer; cabe no cartao do celular
end
local PainelAnimais = require(game:GetService("ReplicatedStorage"):WaitForChild("Comum"):WaitForChild("PainelMeusAnimais"))
local cartaoLobo = PainelAnimais.registrar({
	id = "LoboAncestral", nome = "Lobo Ancestral", ordem = 1,
	espaco = "guardiao",                                -- mochila: o lobo e o animal que luta (Guardiao); fica la ate no refugio
	modelo = meuLobo,
	lugar = function(m)
		if m:GetAttribute("NoRefugio") then return "refugio" end
		if m:GetAttribute("CavaleiroUserId") == eu.UserId then return "comigo" end
		local hrp = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart")
		return (hrp and (hrp.Position - m:GetPivot().Position).Magnitude <= 40) and "comigo" or "mundo"   -- 40 studs [PROVISORIO]
	end,
	estado = function(m)
		if m:GetAttribute("NoRefugio") then return textoIdade(m) end
		if m:GetAttribute("Incapacitado") then return "Caído" end
		if m:GetAttribute("Descansando") then return "Descansando" end
		return textoIdade(m)                                                      -- 20/12: "Filhote (1h)"
	end,
	chamar = {
		visivel = function(m) return m:GetAttribute("NoRefugio") == true end,
		progresso = function(m) return 1 - math.max(0, faltaChamar(m)) / CHAMAR_SEG end,
		acao = function(m) pedirPoder(m, "ChamarLobo", "painel") end,
	},
})
-- 11/12 lote "Tocar no lobo" (decisoes do usuario; principio do Adopt Me, visual do nosso jogo): o dono A PE toca/clica no
-- proprio lobo (ate menuDist studs; E = atalho no PC) e abre uma LISTA DE ACOES presa ao lado do lobo na tela, conforme o estado:
-- de pe = Montar / Descansar (Levantar) / Fechar; caido = Voltar ao refugio / Pocao de reviver (apagada "sem poção") / Fechar;
-- no refugio nao abre (o Chamar fica no painel Meus animais). Substitui, na tela do dono, o aviso "Montar" (E). O servidor decide tudo.
local MENU_DIST = math.min((CFG.Refugio and CFG.Refugio.menuDist) or 12, (CFG.Montaria and CFG.Montaria.raio) or 12)   -- abre so onde o Montar tambem aceita
local MONT_PASTA = PASTA:WaitForChild("Montaria", 30); local MONT_CMD = MONT_PASTA and MONT_PASTA:WaitForChild("Comando", 10)
-- 11/12 lote "Menu do lobo em roda" + "Roda comum dos animais" (decisoes do usuario): a roda de medalhoes (madeira entalhada + aro
-- de ferro) vem do modulo comum ReplicatedStorage.Comum.MenuRodaAnimal; aqui ficam so as acoes do lobo, os icones e o tema.
-- Imagens: kit/icones_menu (ASSETS.txt).
local ICONE = {sela = "rbxassetid://96244341557107", lua = "rbxassetid://106640856805354", fogueira = "rbxassetid://76678839457807",
	frasco = "rbxassetid://105018534762120", fechar = "rbxassetid://135508056567540", placa = "rbxassetid://130519625903218"}
local Roda = require(game:GetService("ReplicatedStorage"):WaitForChild("Comum"):WaitForChild("MenuRodaAnimal"))
finAviso.ZIndex = 10                                                            -- o aviso de recusa (finToast) aparece por cima da roda
local function estadoLobo(m)
	if m:GetAttribute("NoRefugio") then return nil end                          -- no refugio a roda nao abre (Chamar no painel Meus animais)
	if m:GetAttribute("Incapacitado") then return "caido" end
	return "pe"
end
local function aPe() local m = meuLobo(); return not (m and m:GetAttribute("CavaleiroUserId") == eu.UserId and m:GetAttribute("FaseMontaria") ~= "livre" and m:GetAttribute("FaseMontaria") ~= nil) end
local function pertoDe(m)
	local hrp = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart")
	return hrp and ((hrp.Position - m:GetPivot().Position) * Vector3.new(1, 0, 1)).Magnitude <= MENU_DIST
end
-- 20/12 lote "Cuidar do lobo": a mesma roda tem 3 paginas (principal, cuidar, gestos). Simbolos novos desenhados na hora, por cima do
-- medalhao que ja existe (nenhuma imagem enviada).
local pagina = "principal"
local function indo(p) return function() pagina = p end end
local function cuidarDe(acao) return function(m) pedirPoder(m, acao, "menu") end end
local function contatoDe(m)                                                    -- 20/12: o atributo Idade e a chave ("Pre-adulto"); a tabela usa o nome ("PreAdulto")
	local Q, v = CFG.Cuidado.carinho, m:GetAttribute("Idade")
	for _, e in ipairs(CFG.Idade.estagios) do if e.chave == v then v = e.nome; break end end
	return Q.contato[v or "Adulto"] or Q.contato.Adulto
end
local function irFazerCarinho(m)                                               -- encosta no ombro do lobo e so entao pede o carinho (20/12: colado nele)
	local ch = eu.Character; local h, r = ch and ch:FindFirstChildOfClass("Humanoid"), ch and ch:FindFirstChild("HumanoidRootPart")
	local a, b = m:FindFirstChild("Peito", true), m:FindFirstChild("Pescoco1", true); if not (h and r and a and b and a:IsA("Attachment") and b:IsA("Attachment")) then return end
	local Q = CFG.Cuidado.carinho; local k = contatoDe(m)
	local dir = m:GetPivot().RightVector; dir = (dir * Vector3.new(1, 0, 1)).Unit; if (r.Position - m:GetPivot().Position):Dot(dir) < 0 then dir = -dir end
	local dirJ = (-dir):Cross(Vector3.yAxis)                                     -- direita do jogador virado para o lobo: o ombro direito fica na frente do pelo
	local function onde() local p = (a.WorldPosition + b.WorldPosition) / 2 + dir * (k.meia * m:GetScale() + (k.corpo or Q.corpo)) - dirJ * Q.ombro; return Vector3.new(p.X, r.Position.Y, p.Z) end
	local function falta() return ((r.Position - onde()) * Vector3.new(1, 0, 1)).Magnitude end
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < 2.5 and falta() > 0.7 do h:MoveTo(onde()); task.wait(0.05) end
		h:MoveTo(r.Position)
		if falta() > 1.3 then return finToast("Chegue mais perto dele", Color3.fromRGB(255, 190, 130)) end   -- caminho bloqueado
		local c0, t1 = r.CFrame, os.clock()                                       -- ultimo passo: vira e encosta no lugar exato
		while os.clock() - t1 < 0.25 do
			local p = onde(); r.CFrame = c0:Lerp(CFrame.lookAt(p, p - dir), math.min(1, (os.clock() - t1) / 0.25)); game:GetService("RunService").Heartbeat:Wait()
			if not (r.Parent and m.Parent) then return end
		end
		r.AssemblyLinearVelocity = Vector3.zero; task.wait(0.15); if m.Parent then cuidarDe("Carinho")(m) end
	end)
end
local function na(p) return function(_, e) return e == "pe" and pagina == p end end
local rodaLobo; rodaLobo = Roda.novo({
	gui = gui, nome = "MenuLobo", atributoAberto = "MenuLoboAberto", teclaAtalho = Enum.KeyCode.E,
	tema = {placa = ICONE.placa},
	modelo = meuLobo,
	estado = estadoLobo,
	podeAbrir = function(m) return aPe() and pertoDe(m) and estadoLobo(m) ~= nil end,
	aoAbrir = function(_, e) pagina = "principal"; logBtn({tipo = "menu", acao = "abrir", origem = e}) end,
	porQuadro = function(m)                                                     -- o aviso "Montar" (E) da sela fica desligado na tela do dono
		local sela = m and m:FindFirstChild("Assento_Sela", true); local sp = sela and sela:FindFirstChildOfClass("ProximityPrompt")
		if sp and sp.Enabled then sp.Enabled = false end
		if rodaLobo and rodaLobo.pintar then rodaLobo.pintar(m) end
	end,
	acoes = {
		{nome = "Btn_Montar", icone = ICONE.sela, rotulo = "Montar",
			visivel = function(m, e) return e == "pe" and pagina == "principal" and not m:GetAttribute("Nadando") and m:GetAttribute("PodeMontar") ~= false end,   -- 20/12: so Adulto/Anciao
			acao = function() if MONT_CMD then logBtn({tipo = "pedido", acao = "Montar", origem = "menu"}); MONT_CMD:FireServer("montar") end end},
		{nome = "Btn_Cuidar", icone = ICONE.fechar, rotulo = "Cuidar", manterAberta = true,
			visivel = function(m, e) return e == "pe" and pagina == "principal" and m:GetAttribute("VinculoNivel") ~= nil end, acao = indo("cuidar")},
		{nome = "Btn_Carinho", icone = ICONE.fechar, rotulo = "Carinho", visivel = na("cuidar"), acao = irFazerCarinho},
		{nome = "Btn_Carne", icone = ICONE.fechar, rotulo = function(m) return "Carne " .. tostring(m and m:GetAttribute("Carnes") or 0) end, visivel = na("cuidar"),
			apagado = function(m) return (m:GetAttribute("Carnes") or 0) < 1 end, acao = cuidarDe("DarCarne")},
		{nome = "Btn_Gestos", icone = ICONE.fechar, rotulo = "Gestos", manterAberta = true, visivel = na("cuidar"),
			apagado = function(m) return (m:GetAttribute("VinculoNivel") or 1) < CFG.Cuidado.gestos.SentarJunto.nivel end, acao = indo("gestos")},
		{nome = "Btn_Sentar", icone = ICONE.fechar, rotulo = "Sentar", visivel = na("gestos"), acao = cuidarDe("SentarJunto")},
		{nome = "Btn_Uivar", icone = ICONE.fechar, rotulo = "Uivar", visivel = na("gestos"),
			apagado = function(m) return (m:GetAttribute("VinculoNivel") or 1) < CFG.Cuidado.gestos.UivarJunto.nivel end, acao = cuidarDe("UivarJunto")},
		{nome = "Btn_Voltar", icone = ICONE.fechar, rotulo = "Voltar", manterAberta = true,
			visivel = function(_, e) return e == "pe" and pagina ~= "principal" end, acao = function() pagina = pagina == "gestos" and "cuidar" or "principal" end},
		{nome = "Btn_Descansar", icone = ICONE.lua, rotulo = function(m) return m and m:GetAttribute("Descansando") and "Levantar" or "Descansar" end,
			visivel = na("principal"),
			acao = function(m) pedirPoder(m, "Descansar", "menu") end},
		{nome = "Btn_VoltarRefugio", icone = ICONE.fogueira, rotulo = "Refúgio",
			visivel = function(_, e) return e == "caido" end,
			acao = function(m) pedirPoder(m, "VoltarRefugio", "menu") end},
		{nome = "Btn_PocaoReviver", icone = ICONE.frasco, rotulo = "Poção", manterAberta = true,
			visivel = function(_, e) return e == "caido" end, apagado = function() return true end,     -- 12/12: apagada e sem reacao ate existir pocao (inventario futuro)
			acao = function(m) pedirPoder(m, "PocaoReviver", "menu") end},
		{nome = "Btn_Fechar", icone = ICONE.fechar, rotulo = "Fechar",
			visivel = function(_, e) return e ~= "pe" or pagina == "principal" end, acao = function() end},
	},
})
do
	local OSSO, APAG = Color3.fromRGB(222, 196, 150), Color3.fromRGB(112, 104, 92)
	local CREME, MAD, MAD2, FERRO = Color3.fromRGB(240, 224, 190), Color3.fromRGB(58, 39, 25), Color3.fromRGB(34, 23, 15), Color3.fromRGB(92, 88, 84)
	local function redondo(f, n) local c = Instance.new("UICorner"); c.CornerRadius = n or UDim.new(1, 0); c.Parent = f end
	local simbolos = {}                                                         -- nome do botao -> pecas pintadas
	local function desenho(nome, pecas, texto)
		local b = rodaLobo.frame:FindFirstChild(nome); if not b then return end
		local d = Instance.new("Frame"); d.Name = "Simbolo"; d.AnchorPoint = Vector2.new(0.5, 0.5); d.Position = UDim2.fromScale(0.5, 0.5); d.Size = UDim2.fromScale(0.78, 0.78); d.BackgroundColor3 = Color3.new(1, 1, 1); d.BorderSizePixel = 0; d.ZIndex = 2; d.Active = false
		redondo(d); local g = Instance.new("UIGradient"); g.Color = ColorSequence.new(Color3.fromRGB(84, 56, 34), Color3.fromRGB(40, 26, 17)); g.Rotation = 70; g.Parent = d; d.Parent = b
		local lista = {}
		for _, p in ipairs(pecas) do                                             -- {x, y, largura, altura, giro, canto, cor fixa}
			local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(p[1], p[2]); f.Size = UDim2.fromScale(p[3], p[4]); f.Rotation = p[5] or 0; f.BorderSizePixel = 0; f.ZIndex = 3
			f.BackgroundColor3 = p[7] or OSSO; redondo(f, UDim.new(p[6] or 0.5, 0)); f.Parent = d; if not p[7] then table.insert(lista, f) end
		end
		if texto then
			local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Font = Enum.Font.Fantasy; t.TextSize = 22; t.Text = texto; t.TextColor3 = OSSO; t.ZIndex = 3; t.Parent = d; table.insert(lista, t)
		end
		simbolos[nome] = lista
	end
	local PATA = {{0.5, 0.63, 0.4, 0.34}, {0.25, 0.45, 0.15, 0.22, -20}, {0.41, 0.28, 0.15, 0.23, -6}, {0.59, 0.28, 0.15, 0.23, 6}, {0.75, 0.45, 0.15, 0.22, 20}}
	local CORACAO = {{0.37, 0.4, 0.31, 0.31}, {0.63, 0.4, 0.31, 0.31}, {0.5, 0.52, 0.36, 0.36, 45, 0.08}}
	desenho("Btn_Cuidar", CORACAO); desenho("Btn_Carinho", PATA)
	desenho("Btn_Carne", {{0.6, 0.42, 0.46, 0.4, -35, 0.45}, {0.34, 0.68, 0.34, 0.11, -42}, {0.2, 0.74, 0.15, 0.15}, {0.27, 0.83, 0.15, 0.15}, {0.62, 0.4, 0.2, 0.15, -35, 0.5, Color3.fromRGB(96, 62, 38)}})
	desenho("Btn_Gestos", {{0.5, 0.36, 0.1, 0.26, 0}, {0.3, 0.45, 0.1, 0.24, -38}, {0.7, 0.45, 0.1, 0.24, 38}, {0.5, 0.7, 0.2, 0.2}})
	desenho("Btn_Sentar", {{0.5, 0.36, 0.13, 0.34, 0, 0.2}, {0.42, 0.53, 0.11, 0.27, -45, 0.2}, {0.58, 0.53, 0.11, 0.27, 45, 0.2}, {0.5, 0.75, 0.52, 0.09, 0, 0.3}})
	desenho("Btn_Uivar", {{0.28, 0.5, 0.2, 0.26}, {0.46, 0.5, 0.07, 0.24}, {0.6, 0.5, 0.07, 0.4}, {0.74, 0.5, 0.07, 0.56}})
	desenho("Btn_Voltar", {{0.56, 0.5, 0.44, 0.12, 0, 0.3}, {0.37, 0.4, 0.3, 0.12, -45, 0.3}, {0.37, 0.6, 0.3, 0.12, 45, 0.3}})

	-- ficha do lobo no alto da tela enquanto a pagina de cuidar esta aberta: nome (tocar troca), jeito, fome e vinculo
	local q = Instance.new("Frame"); q.Name = "FichaLobo"; q.AnchorPoint = Vector2.new(0.5, 0); q.Position = UDim2.new(0.5, 0, 0, 8); q.Size = UDim2.fromOffset(190, 68); q.BackgroundColor3 = MAD2; q.BackgroundTransparency = 0.12; q.Visible = false; q.Active = true
	redondo(q, UDim.new(0, 8)); local st = Instance.new("UIStroke"); st.Color = FERRO; st.Thickness = 1.5; st.Parent = q; q.Parent = gui
	local function letra(pai, nome, tam, cor) local t = Instance.new("TextLabel"); t.Name = nome; t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamMedium; t.TextSize = tam; t.TextColor3 = cor; t.TextXAlignment = Enum.TextXAlignment.Left; t.ZIndex = 3; t.Parent = pai; return t end
	local bn = Instance.new("TextButton"); bn.Name = "Btn_Nome"; bn.Size = UDim2.new(1, -12, 0, 24); bn.Position = UDim2.fromOffset(6, 3); bn.BackgroundColor3 = MAD; bn.AutoButtonColor = false; bn.Font = Enum.Font.Fantasy; bn.TextSize = 15; bn.TextColor3 = CREME; bn.TextTruncate = Enum.TextTruncate.AtEnd; bn.ZIndex = 3; redondo(bn, UDim.new(0, 6)); bn.Parent = q
	local jt = letra(q, "Jeito", 11, Color3.fromRGB(186, 176, 160)); jt.Size = UDim2.new(1, -16, 0, 13); jt.Position = UDim2.fromOffset(8, 28)
	local function barra(nome, x, cor)
		local t = letra(q, nome, 10, Color3.fromRGB(186, 176, 160)); t.Size = UDim2.fromOffset(84, 12); t.Position = UDim2.fromOffset(x, 42)
		local f = Instance.new("Frame"); f.Size = UDim2.fromOffset(84, 6); f.Position = UDim2.fromOffset(x, 56); f.BackgroundColor3 = Color3.fromRGB(20, 14, 10); f.BorderSizePixel = 0; f.ZIndex = 3; redondo(f); f.Parent = q
		local c = Instance.new("Frame"); c.Name = "Cheio"; c.Size = UDim2.fromScale(0, 1); c.BackgroundColor3 = cor; c.BorderSizePixel = 0; c.ZIndex = 4; redondo(c); c.Parent = f; return t, c
	end
	local tf, cf = barra("Fome", 8, Color3.fromRGB(196, 120, 62)); local tv, cv = barra("Vinculo", 98, Color3.fromRGB(150, 206, 134))

	-- caixa do nome
	local cx = Instance.new("Frame"); cx.Name = "CaixaNomeLobo"; cx.AnchorPoint = Vector2.new(0.5, 0); cx.Position = UDim2.new(0.5, 0, 0, 4); cx.Size = UDim2.fromOffset(290, 104); cx.BackgroundColor3 = MAD2; cx.Visible = false; cx.Active = true; cx.ZIndex = 20
	redondo(cx, UDim.new(0, 10)); local s2 = st:Clone(); s2.Parent = cx; cx.Parent = gui
	local tt = letra(cx, "Titulo", 14, CREME); tt.Font = Enum.Font.Fantasy; tt.Text = "Nome do lobo"; tt.Size = UDim2.new(1, -20, 0, 18); tt.Position = UDim2.fromOffset(10, 6); tt.ZIndex = 21
	local tb = Instance.new("TextBox"); tb.Name = "Texto"; tb.Size = UDim2.new(1, -20, 0, 32); tb.Position = UDim2.fromOffset(10, 27); tb.BackgroundColor3 = MAD; tb.TextColor3 = CREME; tb.PlaceholderText = "2 a 16 letras"; tb.PlaceholderColor3 = Color3.fromRGB(150, 138, 120); tb.Text = ""; tb.Font = Enum.Font.GothamMedium; tb.TextSize = 16; tb.ClearTextOnFocus = false; tb.ZIndex = 21; redondo(tb, UDim.new(0, 6)); tb.Parent = cx
	local function botao(nome, txt, x, cor) local b = Instance.new("TextButton"); b.Name = nome; b.Text = txt; b.Size = UDim2.fromOffset(130, 32); b.Position = UDim2.fromOffset(x, 65); b.BackgroundColor3 = cor; b.TextColor3 = CREME; b.Font = Enum.Font.Fantasy; b.TextSize = 15; b.ZIndex = 21; redondo(b, UDim.new(0, 6)); b.Parent = cx; return b end
	local bs, bc = botao("Btn_SalvarNome", "Salvar", 10, Color3.fromRGB(112, 84, 36)), botao("Btn_CancelarNome", "Cancelar", 150, MAD)
	tb:GetPropertyChangedSignal("Text"):Connect(function() local n = utf8.len(tb.Text); if n and n > 16 then tb.Text = string.sub(tb.Text, 1, utf8.offset(tb.Text, 17) - 1) end end)
	bn.Activated:Connect(function() local m = meuLobo(); if not m then return end; tb.Text = m:GetAttribute("NomeLobo") or ""; rodaLobo:fechar(); cx.Visible = true; tb:CaptureFocus(); tb.SelectionStart = 1; tb.CursorPosition = #tb.Text + 1 end)
	local function salvarNome() local m = meuLobo(); if m and cx.Visible and #tb.Text > 0 then PEDIDO:FireServer(m, "Nome", tb.Text) end end
	bs.Activated:Connect(salvarNome); bc.Activated:Connect(function() tb:ReleaseFocus(); cx.Visible = false end)
	tb.FocusLost:Connect(function(enter) if enter then salvarNome() end end)

	function rodaLobo.pintar(m)
		if m and cartaoLobo and cartaoLobo.frame then local t = cartaoLobo.frame:FindFirstChild("Nome"); local n = m:GetAttribute("NomeLobo") or "Lobo Ancestral"; if t and t.Text ~= n then t.Text = n; t.TextTruncate = Enum.TextTruncate.AtEnd end end
		if not rodaLobo:aberta() then q.Visible = false; return end
		local vis = {} for _, it in ipairs(rodaLobo.botoes) do if it.b.Visible then table.insert(vis, it.b) end end
		if #vis >= 4 then                                                          -- 4 botoes: roda um pouco maior, para as plaquinhas nao se cobrirem
			for k, b in ipairs(vis) do local an = math.rad(205 + 130 * (k - 1) / (#vis - 1)); b.Position = UDim2.fromOffset(math.cos(an) * rodaLobo.raio * 1.27, math.sin(an) * rodaLobo.raio * 1.27) end
		end
		for _, it in ipairs(rodaLobo.botoes) do
			local l = simbolos[it.ac.nome]; local cor = it.apagado and APAG or OSSO
			if l and l.cor ~= cor then l.cor = cor; for _, f in ipairs(l) do if f:IsA("TextLabel") then f.TextColor3 = cor else f.BackgroundColor3 = cor end end end
		end
		q.Visible = m ~= nil and pagina ~= "principal" and m:GetAttribute("VinculoNivel") ~= nil
		if not q.Visible then return end
		local rp, r = rodaLobo.frame.AbsolutePosition, rodaLobo.raio * 1.27          -- roda alta na tela: a ficha desvia para o lado livre
		q.Position = UDim2.new((rp.Y - gui.AbsolutePosition.Y - r - 30 < 84) and (rp.X > gui.AbsoluteSize.X / 2 and 0.22 or 0.78) or 0.5, 0, 0, 8)
		bn.Text = m:GetAttribute("NomeLobo") or "Dar um nome"; jt.Text = "Jeito: " .. (m:GetAttribute("Jeito") or "?")
		tf.Text = m:GetAttribute("Fome") or ""; cf.Size = UDim2.fromScale(math.clamp((m:GetAttribute("Saciedade") or 0) / 100, 0, 1), 1)
		tv.Text = m:GetAttribute("VinculoNome") or ""; cv.Size = UDim2.fromScale(m:GetAttribute("VinculoFracao") or 0, 1)
	end

	-- balaozinho sobre o lobo (so o dono ve): coracao no carinho, carne quando pede comida
	local function balao(m, tipo, seg)
		local raiz = m and m.PrimaryPart; if not raiz then return end
		local bb = Instance.new("BillboardGui"); bb.Name = "BalaoLobo"; bb.Size = UDim2.fromOffset(34, 34); bb.StudsOffsetWorldSpace = Vector3.new(0, 8.6 * m:GetScale() + 2.4, 0); bb.AlwaysOnTop = true; bb.MaxDistance = 80; bb.Adornee = raiz; bb.Parent = gui
		local s = rodaLobo.frame:FindFirstChild(tipo):FindFirstChild("Simbolo"):Clone(); s.Size = UDim2.fromScale(1, 1); s.Parent = bb
		for _, f in ipairs(s:GetChildren()) do if f:IsA("Frame") and f.ZIndex == 3 and f.BackgroundColor3 == APAG then f.BackgroundColor3 = OSSO end end
		TweenService:Create(bb, TweenInfo.new(seg, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {StudsOffsetWorldSpace = bb.StudsOffsetWorldSpace + Vector3.new(0, 1.2, 0)}):Play()
		task.delay(seg, function() bb:Destroy() end)
	end
	local CUIDAR = {Carinho = true, DarCarne = true, SentarJunto = true, UivarJunto = true}
	local VERDE, AMAR = Color3.fromRGB(170, 226, 150), Color3.fromRGB(240, 214, 150)
	EVENTO.OnClientEvent:Connect(function(tipo, m, a, b, c)
		if tipo == "Cuidado" then
			if a == "carinho" then balao(m, "Btn_Cuidar", 1.6)
			elseif a == "fome" then balao(m, "Btn_Carne", 4); if b == "Faminto" then finToast(m and m:GetAttribute("PodeMontar") == true and "Seu lobo está faminto: mais lento e fraco até comer" or "Seu lobo está faminto", AMAR) end
			elseif a == "carne" then finToast("+" .. tostring(b) .. " Carne no Inventário", VERDE)
			elseif a == "vinculo" then finToast("Vínculo: " .. tostring(b) .. (c and (". Liberou: " .. c) or ""), VERDE)
			elseif a == "jeito" then finToast("Seu lobo está ficando " .. string.lower(tostring(b)), VERDE) end
		elseif tipo == "Resposta" and a == "Nome" then
			if b then cx.Visible = false else finToast(tostring(c), Color3.fromRGB(255, 140, 120)) end
		elseif tipo == "Resposta" and CUIDAR[a] then
			if not b then finToast(tostring(c), Color3.fromRGB(255, 190, 130))
			elseif a == "SentarJunto" then                                        -- o jogador senta junto e levanta quando quiser andar
				local h = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid")
				if h then h.Sit = true; task.spawn(function() task.wait(0.4); while h.Parent and h.Sit and h.MoveDirection.Magnitude < 0.1 do task.wait(0.1) end; if h.Parent then h.Sit = false end end) end
			end
		end
	end)
	game:GetService("ProximityPromptService").PromptShown:Connect(function(p) local d = p:GetAttribute("SoPara"); if d and d ~= eu.UserId then p.Enabled = false end end)   -- carne so de quem derrotou
end
EVENTO.OnClientEvent:Connect(function(tipo, _, a, ok, por)
	if tipo == "Resposta" and a == "VoltarRefugio" and not ok then finToast("Recusado: " .. tostring(por), Color3.fromRGB(255, 140, 120)) end
end)
local function atualizarDescanso(m, vis)
	local fase = m and m:GetAttribute("FaseMontaria")
	dsBtn.Visible = false      -- 26/12: ficava em cima das moedas; Descansar esta na roda do lobo (e na tecla H)
	if m then dsBtn.Text = (m:GetAttribute("Descansando") and "LEVANTAR" or "DESCANSAR") .. (ehToque() and "" or "  H") end   -- PC: com a tecla
end
local pbChave = nil
-- 18/12 (decisao do usuario): os 5 poderes (botoes E teclas) so existem com o dono MONTADO; a pe ficam barras, Descansar e Finalizar
local function montadoNo(m) return m:GetAttribute("CavaleiroUserId") == eu.UserId and m:GetAttribute("FaseMontaria") == "montado" end
local function atualizarPoderes()
	local m = meuLobo(); local vis = m ~= nil and not m:GetAttribute("Incapacitado") and not m:GetAttribute("NoRefugio") and not gui:GetAttribute("MenuLoboAberto")   -- 11/12: caido/refugio/menu aberto sem poderes
	ligarLobo(m); atualizarDescanso(m, vis)
	vis = vis and montadoNo(m); pbQuadro.Visible = vis
	if not vis then return end
	local vp = workspace.CurrentCamera.ViewportSize; local toque = ehToque(); local ch = vp.X .. "," .. vp.Y .. tostring(toque)
	if ch ~= pbChave then pbChave = ch; if toque then posPoderes(vp) else posPoderesPC(vp) end end
	local en = m:GetAttribute("Energia") or 0; local agora = os.clock()
	for _, p in ipairs(PODERES) do
		local fim = recFim[p.acao]
		if not fim and offRel then local R = m:GetAttribute("Recarga_" .. p.acao); if type(R) == "number" then fim = R - offRel end end
		local resta = fim and (fim - agora) or 0
		local emCadeia = p.acao == "SaltoPredatorio" and agora >= cadeiaDe and agora < cadeiaAte
		local semEn = en < (p.energiaMin or p.cfg.energia or 0) * (emCadeia and (SP_CFG.cadeiaFatorEnergia or 0.5) or 1)
		if emCadeia then resta = 0 end
		p.esc.Visible = resta > 0.05
		p.cont.Text = resta >= 1 and tostring(math.ceil(resta)) or ""
		if p.ic:IsA("ImageLabel") then p.ic.ImageTransparency = semEn and 0.65 or 0 else p.ic.TextTransparency = semEn and 0.65 or 0 end
		local cor = p.apertado and PB_APERTO or PB_DESL
		if agora < p.flashAte and p.flashCor then cor = p.flashCor end
		p.btn.BackgroundColor3 = cor
		p.st.Color = semEn and Color3.fromRGB(150, 150, 150) or PB_TRACO
		p.st.Transparency = (p.apertado or agora < p.flashAte or emCadeia) and 0 or 0.6
		p.btn:SetAttribute("Estado", (resta > 0.05 and "recarga") or (semEn and "semEnergia") or (emCadeia and "encadeado") or "pronto")
	end
end
task.spawn(function() while true do pcall(atualizarPoderes); task.wait(0.05) end end)
UIS.InputBegan:Connect(function(inp, gp)
	if gp then return end
	local m = meuLobo(); if not m then return end
	local k = inp.KeyCode
	if (k == Enum.KeyCode.Z or k == Enum.KeyCode.X or k == Enum.KeyCode.C or k == Enum.KeyCode.V or k == Enum.KeyCode.B) and not montadoNo(m) then return end
	if k == Enum.KeyCode.G or k == Enum.KeyCode.ButtonY then finPedir(k == Enum.KeyCode.G and "G" or "Y")
	elseif k == Enum.KeyCode.T and finCiclar() then -- 01/12: com caidos perto, T alterna entre eles
	elseif k == Enum.KeyCode.T then travar(m)   -- 07/12: lobo montado -> cavaleiro -> destrava
	elseif k == Enum.KeyCode.Z then pedirPoder(m, "SaltoPredatorio", "Z")
	elseif k == Enum.KeyCode.X then pedirPoder(m, "UivoAncestral", "X")
	elseif k == Enum.KeyCode.C then pedirPoder(m, "Investida", "C")
	elseif k == Enum.KeyCode.V then pedirPoder(m, "Mordida", "V")
	elseif k == Enum.KeyCode.B then pedirPoder(m, "Garra", "B")
	elseif k == Enum.KeyCode.H then pedirPoder(m, "Descansar", "H")
	elseif k == Enum.KeyCode.R and m:GetAttribute("NoRefugio") and faltaChamar(m) <= 0 then pedirPoder(m, "ChamarLobo", "R") end   -- 12/12: so quando pode, sem mensagem
end)

-- ------------------------------------------------------------------ efeitos r3 (17/11/2026) [PROPOSTA] [A TESTAR]
-- REFERENCIAS_PODERES_E_EFEITOS v6.2 §5.1/§5.2/§5.6 + pedido do usuario de 17/11 (efeitos fracos no video v6.2):
--  * tudo NO CORPO: mascara emissiva fixa da propria pele (linhas, runas, olhos; rosto limpo) + luz verde curta presa aos
--    ossos do pescoco e das escapulas (destaque de ombros/pescoco no pico, sem halo); fora do corpo SO vento (Trails finas).
--  * cada habilidade tem preparacao, pico e dissipacao sincronizados aos marcadores do clipe:
--    Uivo (UivoInicio 0,55 / BuffInicio 0,6 / UivoFim 1,85), Salto (Mira 0,30 / Impulso 0,36 / Decolagem 0,42 / planeio /
--    Aterrissagem), Investida (Carga 0 / Arranque 0,22 / Contato 0,86 / Freia 0,96 / Fim 1,2).
--  * um RenderStepped para TODOS os lobos (mixer de brilho por camadas + vento); fora de 150 studs da camera nada e criado
--    (§5.10); celular = metade das faixas. Custo medido em atributos do jogador: LoboFxMs (ms/quadro) e LoboFxN (faixas+luzes).
-- O LocalScript nao troca a mascara (medido 16/11): so forca (EmissiveStrength) e tinta (EmissiveTint) sao animadas.
local Lighting = game:GetService("Lighting")
local VENTO = Color3.fromRGB(150, 235, 125)            -- 18/11 (referencia do usuario): ventania VERDE em volta do corpo (aura)
local VENTO_TEX = "rbxasset://textures/particles/smoke_main.dds"   -- textura macia do proprio Roblox (nenhum asset novo)
local VENTO_LARG = 3.0                                  -- faixas 3x mais largas e macias (antes 0,2-0,3 stud)
local VENTO_NUCLEO = Color3.fromRGB(205, 255, 185)      -- nucleo claro de cada rajada (brilho das faixas da referencia)
local IC_RASTRO = 8                                     -- = InstintoCaca.rastroSeg (pegadas somem em 8 s)
local TINTA_NAT = Color3.fromRGB(60, 210, 70)          -- verde (mascara r2 aprovada no pedido de 16/11)
local TINTA_AR = Color3.fromRGB(150, 245, 215)         -- salto encadeado: verde-agua claro (sinal proprio, sem mudar o dano)
local FORCA_MAX = 6.0                                  -- EmissiveStrength no pico (repouso do efeito ~ 40% disso) [A TESTAR]
local LUZ_MAX = 1.8                                    -- brilho das luzes do pescoco/ombros no pico (Range curto) [A TESTAR]
local CELULAR = UIS.TouchEnabled and not UIS.KeyboardEnabled
if workspace:GetAttribute("TesteCelular") ~= nil then CELULAR = workspace:GetAttribute("TesteCelular") == true end   -- 11/12: teste no Studio
local function sm(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local function gauss(t, c, l) return math.exp(-((t - c) / l) ^ 2) end
local RAIO_FX = CELULAR and math.min(150, (CFG.Desempenho or {}).celularPerto or 150) or 150      -- 11/12: celular so perto
local function perto(m) local cam = workspace.CurrentCamera; return cam and (m:GetPivot().Position - cam.CFrame.Position).Magnitude <= RAIO_FX end

-- ----- mixer: camadas de brilho por lobo -----
local fx = {}                                          -- [modelo] = {sa, luzes, camadas = {}, fitas = {}}
local function estadoFx(m)
	local e = fx[m]
	if e then                                                                  -- 24/12 revisao: cresceu ou trocou de pelagem = textura nova (o brilho dos poderes sumia)
		if not (e.sa and e.sa.Parent and e.sa.Parent.Name == "Lobo_Ancestral_LOW" and e.sa.Parent.Parent) then
			local l2 = m:FindFirstChild("Lobo_Ancestral_LOW"); e.sa = l2 and l2:FindFirstChildOfClass("SurfaceAppearance")
		end
		return e
	end
	local low = m:FindFirstChild("Lobo_Ancestral_LOW"); local sa = low and low:FindFirstChildOfClass("SurfaceAppearance")
	e = {sa = sa, camadas = {}, fitas = {}, luzes = {}}
	for _, n in ipairs({"Pescoco1", "EscapulaE", "EscapulaD"}) do
		local b = m:FindFirstChild(n, true)
		if b and b:IsA("Attachment") then
			local l = Instance.new("PointLight"); l.Name = "LuzFx_Lobo"; l.Color = Color3.fromRGB(90, 230, 110); l.Range = (n == "Pescoco1") and 3 or 2.6
			l.Brightness = 0; l.Shadows = false; l.Enabled = false; l.Parent = b; table.insert(e.luzes, l)
		end
	end
	local au = Instance.new("Highlight"); au.Name = "AuraLobo"; au.FillColor = Color3.fromRGB(120, 230, 100); au.OutlineColor = Color3.fromRGB(170, 255, 140)
	au.DepthMode = Enum.HighlightDepthMode.Occluded; au.FillTransparency = 1; au.OutlineTransparency = 1; au.Enabled = false; au.Adornee = m; au.Parent = m
	e.aura = au                                      -- 18/11: aura verde da referencia (contorno + tinta leve; nao esconde o lobo)
	fx[m] = e; return e
end
-- f(t) devolve forca (0..1), luz (0..1) e mistura de tinta Ar (0..1); dur = vida da camada
local function camada(m, nome, dur, f)
	if not perto(m) then return end
	local e = estadoFx(m); e.camadas[nome] = {t0 = os.clock(), dur = dur, f = f}
end
local function cortar(m, nome) local e = fx[m]; if e then e.camadas[nome] = nil end end

-- ----- vento: fitas (Trail) com trajetoria por funcao no espaco do RootPart (frente = -Z) -----
local function fita(m, dur, larg, transp, vida, pos)
	if CELULAR and not perto(m) then return end                      -- 11/12: celular longe da camera
	local e = estadoFx(m); local root = m:FindFirstChild("RootPart"); if not root then return end
	local a0 = Instance.new("Attachment"); local a1 = Instance.new("Attachment")
	local tr = Instance.new("Trail"); tr.Attachment0 = a0; tr.Attachment1 = a1; tr.Lifetime = vida or 0.45; tr.MinLength = 0
	tr.Color = ColorSequence.new(VENTO); tr.LightEmission = 1; tr.LightInfluence = 0.15; tr.FaceCamera = true
	tr.Texture = VENTO_TEX; tr.TextureMode = Enum.TextureMode.Stretch; pcall(function() tr.Brightness = 2.5 end)
	local nucleo = Instance.new("Trail"); nucleo.Attachment0 = a0; nucleo.Attachment1 = a1; nucleo.Lifetime = (vida or 0.45) * 0.8; nucleo.MinLength = 0
	nucleo.Color = ColorSequence.new(VENTO_NUCLEO); nucleo.LightEmission = 1; nucleo.LightInfluence = 0; nucleo.FaceCamera = true
	nucleo.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.22), NumberSequenceKeypoint.new(1, 0.04)})
	tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.15)})
	a0.Parent = root; a1.Parent = root; tr.Parent = root; nucleo.Parent = root
	local f = {a0 = a0, a1 = a1, tr = tr, nucleo = nucleo, t0 = os.clock(), dur = dur, larg = (larg or 0.32) * VENTO_LARG, transp = transp or 0.45, pos = pos, root = root}
	table.insert(e.fitas, f); return f
end
local function soltarFita(f) f.tr.Enabled = false; f.nucleo.Enabled = false; Debris:AddItem(f.nucleo, 0.7); Debris:AddItem(f.tr, 0.7); Debris:AddItem(f.a0, 0.7); Debris:AddItem(f.a1, 0.7) end
local function nFaixas(n) return CELULAR and math.max(1, math.floor(n / 2)) or n end
-- orbita em espiral (passa na frente e atras do corpo): raio/velocidade/visibilidade controlados por funcoes do tempo
local function orbita(m, dur, n, raioF, velF, visF, sobeF)
	local ang0 = {}
	for i = 1, nFaixas(n) do
		local fase = (i - 1) / n * math.pi * 2; local sentido = (i % 2 == 0) and 1 or -1; local alt = 1.4 + (i % 4) * 1.05
		local acum = 0; local ult = 0
		fita(m, dur, 0.2, 0.55, 0.55, function(t)
			local dt = t - ult; ult = t; acum += (velF and velF(t) or 2.6) * dt
			local r = raioF and raioF(t) or 1
			local a = fase + sentido * acum
			local y = alt + 0.45 * math.sin(t * 1.7 + fase) + (sobeF and sobeF(t) or 0)
			return Vector3.new(math.cos(a) * 3.0 * r, y, -2.2 + math.sin(a) * 6.2 * r), visF and visF(t) or 1
		end)
	end
end

-- 18/11 TESTE (pedido do usuario): giros de vento ESPONTANEOS - arcos curtos com raio, inclinacao, sentido, volta,
-- duracao e intervalo sorteados, surgindo e sumindo soltos em volta do corpo (em vez de orbitas seguidas).
-- r2 (18/11, "mais denso"): ~3x mais giros e inclinacao menor (arcos de lado viravam tracos retos).
-- VENTO_ESPONTANEO = false volta ao vento r4 (orbita + rajadas em sequencia).
local VENTO_ESPONTANEO = true
local function espontaneo(m, durTotal, densidade, visF, rente)
	task.spawn(function()
		local t0 = os.clock()
		while m.Parent and os.clock() - t0 < durTotal do
			local tg = os.clock() - t0
			local vg = visF and visF(tg) or 1
			if vg > 0.05 and not (CELULAR and not perto(m)) then          -- 11/12: celular longe nao cria faixa
				local cz = -2.2 + (math.random() * 2 - 1) * 4.5
				local cy = 1.6 + math.random() * 3.8
				local r = (rente and 1.6 or 2.2) + math.random() * (rente and 1.2 or 2.0)
				local incl = CFrame.Angles(math.rad(math.random(-18, 18)), math.random() * 6.28, math.rad(math.random(-12, 12)))
				local a0 = math.random() * 6.28; local giro = math.rad(math.random(140, 320)) * (math.random() < 0.5 and -1 or 1)
				local d = 0.55 + math.random() * 0.6
				local alonga = 1.2 + math.random() * 0.9
				local sobe = (math.random() - 0.3) * 1.5
				fita(m, d, 0.24 + math.random() * 0.12, 0.45, 0.45, function(t)
					local u = t / d; local a = a0 + giro * u
					local q = incl:VectorToWorldSpace(Vector3.new(math.cos(a) * r, 0, math.sin(a) * r * alonga))
					return Vector3.new(q.X, cy + q.Y + sobe * u, cz + q.Z), math.sin(u * math.pi) * vg
				end)
			end
			local dens = type(densidade) == "function" and densidade(tg) or (densidade or 1)
			task.wait((0.06 + math.random() * 0.2) / (dens * (CELULAR and 0.5 or 1)))
		end
	end)
end

-- ----- laco unico -----
local custoAcum, quadros, ultimoRel = 0, 0, os.clock()
RunService.RenderStepped:Connect(function()
	local c0 = os.clock()
	local claro = Lighting.ClockTime >= 6 and Lighting.ClockTime < 18.5
	local fatorLuz = claro and 1.0 or 0.62                     -- noite: menos forca para nao estourar (mesma leitura) [A TESTAR]
	local nAtivos = 0
	for m, e in pairs(fx) do
		if not m.Parent then
			for _, f in ipairs(e.fitas) do soltarFita(f) end
			for _, l in ipairs(e.luzes) do l:Destroy() end
			if e.aura then e.aura:Destroy() end
			fx[m] = nil
		elseif CELULAR and not perto(m) then                         -- 11/12: celular, longe da camera: apaga e nao atualiza
			if e.sa and e.sa.EmissiveStrength ~= 0 then e.sa.EmissiveStrength = 0 end
			for _, l in ipairs(e.luzes) do l.Enabled = false end
			if e.aura then e.aura.Enabled = false end
			for _, f in ipairs(e.fitas) do soltarFita(f) end; table.clear(e.fitas)
		else
			local agora = os.clock()
			local forca, luz, ar = 0, 0, 0
			for nome, c in pairs(e.camadas) do
				local t = agora - c.t0
				if t > c.dur then e.camadas[nome] = nil
				else
					local f, l, a = c.f(t)
					if f > forca then forca = f; ar = a or 0 end
					luz = math.max(luz, l or 0)
				end
			end
			if e.sa then
				local s = FORCA_MAX * fatorLuz * forca
				if math.abs(e.sa.EmissiveStrength - s) > 0.01 then e.sa.EmissiveStrength = s end
				local tinta = TINTA_NAT:Lerp(TINTA_AR, ar)
				if e.sa.EmissiveTint ~= tinta then e.sa.EmissiveTint = tinta end
			end
			for _, l in ipairs(e.luzes) do
				local b = LUZ_MAX * luz * (claro and 1 or 0.7)
				l.Enabled = b > 0.02; l.Brightness = b; l.Color = Color3.fromRGB(90, 230, 110):Lerp(TINTA_AR, ar)
				if l.Enabled then nAtivos += 1 end
			end
			if e.aura then
				local a = math.min(1, forca * 1.4)
				e.aura.Enabled = a > 0.03
				if e.aura.Enabled then
					e.aura.OutlineTransparency = 1 - 0.55 * a; e.aura.FillTransparency = 1 - 0.05 * a   -- so contorno: o pelo continua o mesmo
					e.aura.OutlineColor = Color3.fromRGB(170, 255, 140):Lerp(TINTA_AR, ar)
				end
			end
			local i = 1
			while i <= #e.fitas do
				local f = e.fitas[i]; local t = agora - f.t0
				if t > f.dur or not f.root.Parent then soltarFita(f); table.remove(e.fitas, i)
				else
					local p, vis = f.pos(t)
					f.a0.Position = p; f.a1.Position = p + Vector3.new(0, f.larg, 0)
					local tv = 1 - (1 - f.transp) * math.clamp(vis or 1, 0, 1)
					if f.ultT ~= tv then f.ultT = tv; f.tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, tv), NumberSequenceKeypoint.new(1, 1)})
						f.nucleo.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, math.min(1, tv + 0.1)), NumberSequenceKeypoint.new(1, 1)}) end
					i += 1; nAtivos += 1
				end
			end
		end
	end
	custoAcum += os.clock() - c0; quadros += 1
	if os.clock() - ultimoRel >= 1 then
		eu:SetAttribute("LoboFxMs", math.floor(custoAcum / math.max(quadros, 1) * 1e5) / 100); eu:SetAttribute("LoboFxN", nAtivos)
		custoAcum, quadros, ultimoRel = 0, 0, os.clock()
	end
end)

-- ----- Uivo Ancestral: inspiracao -> nota (pico) -> bonus respirando -> termino -----
local function fxUivo(m, dur, buffIni)
	if not perto(m) then return end
	local fimB = buffIni + dur                                -- fim do bonus no relogio do clipe
	camada(m, "Uivo", fimB + 0.1, function(t)
		local f, l
		if t < 0.55 then f = 0.06 + 0.24 * sm(t / 0.55); l = 0                       -- inspiracao: as linhas acendem com o ar entrando
		elseif t < 1.85 then
			local g = gauss(t, 1.0, 0.38)                                               -- nota mais forte do uivo
			f = 0.36 + 0.64 * g; l = g
		else f = 0.62 * (0.88 + 0.12 * math.sin((t - 1.85) * math.pi * 2 / 2.2)); l = 0 -- bonus: discreto, respira com o lobo
		end
		local rest = fimB - t
		if rest < 1.5 then                                                            -- termino: um ultimo pulso e apaga em 1,5 s
			f = (0.62 + 0.3 * gauss(rest, 1.3, 0.15)) * sm(rest / 1.5); l = 0.35 * gauss(rest, 1.3, 0.15)
		end
		return f, l, 0
	end)
	if VENTO_ESPONTANEO then                                  -- TESTE 18/11: giros soltos; mais densos na nota do uivo
		espontaneo(m, fimB, function(t) return (t > 0.55 and t < 1.85) and 3.0 or 1.6 end,
			function(t) local rest = fimB - t; return sm(t / 0.4) * sm((rest + 0.2) / 1.6) end, false)
		return
	end
	-- vento: junta-se ao corpo na inspiracao, expande e acelera na nota, circula legivel durante o bonus e sobe ao terminar
	orbita(m, fimB + 0.4, 8,
		function(t) if t < 0.55 then return 1.55 - 0.55 * sm(t / 0.55) elseif t < 1.85 then return 1.0 + 0.3 * gauss(t, 1.05, 0.45) end return 1.0 end,
		function(t) if t < 0.55 then return 1.6 elseif t < 1.85 then return 2.6 + 3.2 * gauss(t, 1.0, 0.4) end return 2.4 end,
		function(t) local rest = fimB - t; return sm(t / 0.4) * (t < 0.55 and 0.6 or 1) * sm((rest + 0.4) / 1.9) end,
		function(t) local rest = fimB - t; return rest < 1.5 and (1.5 - rest) * 1.4 or 0 end)
	-- rajadas que correm da cabeca para a cauda, uma nova a cada 0,35 s enquanto dura o bonus (cada uma vive 1,1 s)
	task.spawn(function()
		local t0 = os.clock(); local k = 0
		while m.Parent and os.clock() - t0 < fimB - 1.2 do
			k += 1
			local lado = (k % 2 == 0) and 1 or -1; local alt = 3.0 + (k % 3) * 0.9
			fita(m, 1.1, 0.24, 0.5, 0.5, function(t)
				local u = t / 1.1
				return Vector3.new(lado * (1.7 + 1.1 * math.sin(u * math.pi)), alt + 0.7 * math.sin(u * 6.28 + k), -7 + u * 15), math.sin(u * math.pi)
			end)
			task.wait(0.35)
		end
	end)
end

-- ----- Salto Predatorio: impulso, voo/planeio e pouso distinguiveis; encadeado com sinal proprio -----
local function fxSalto(m, info, vooTotal)
	if not perto(m) then return end
	local dec = info.decolagem or 0.42
	local pouso = dec + (vooTotal or 1.04)
	local ar = info.cadeia and 1 or 0
	camada(m, "Salto", pouso + 0.6, function(t)
		local f, l
		if t < dec then f = 0.15 + 0.75 * sm((t - 0.18) / (dec - 0.18)); l = 0.5 * sm((t - 0.25) / (dec - 0.25))   -- impulso (Mira->Decolagem)
			if info.cadeia then f = math.max(f, 0.55 * gauss(t, 0.12, 0.06), 0.7 * gauss(t, 0.3, 0.06)) end           -- encadeado: duplo lampejo
		elseif t < pouso then f = 0.34 + 0.12 * math.sin((t - dec) / (pouso - dec) * math.pi); l = 0.15             -- voo/planeio: brilho firme
		else local u = (t - pouso); f = 0.95 * math.exp(-u / 0.18); l = 0.8 * math.exp(-u / 0.2) end              -- pouso: lampejo curto
		return f, l, ar
	end)
	-- impulso: 3 faixas rente as patas, apertando (o ar puxado para o salto)
	for i = 1, nFaixas(3) do
		local fase = i * 2.1
		fita(m, dec + 0.1, 0.22, 0.4, 0.3, function(t)
			local r = 1.6 - 1.0 * sm(t / dec); local a = fase + t * 9
			return Vector3.new(math.cos(a) * 2.6 * r, 0.6 + 0.3 * i, -2.2 + math.sin(a) * 4.6 * r), sm(t / 0.12)
		end)
	end
	task.delay(dec, function()
		if not m.Parent then return end
		local dur = (vooTotal or 1.04) + 0.05
		if info.cadeia then                                      -- encadeado: helice girando em volta do corpo (sinal proprio)
			for i = 1, nFaixas(4) do
				local fase = (i - 1) * math.pi / 2
				fita(m, dur, 0.3, 0.38, 0.4, function(t)
					local a = fase + t * 11
					return Vector3.new(math.cos(a) * 2.4, 3.4 + math.sin(a) * 2.0, -2.2 + (i - 2.5) * 1.6), 1
				end)
			end
		elseif VENTO_ESPONTANEO then espontaneo(m, dur, 3.2, nil, true)   -- TESTE 18/11: giros soltos durante o voo
		else                                                     -- normal: vento rente ao corpo que fica para tras (rastro do movimento)
			local pontos = {Vector3.new(-1.9, 3.6, -4.5), Vector3.new(1.9, 3.6, -4.5), Vector3.new(-1.7, 4.2, 1.2), Vector3.new(1.7, 4.2, 1.2)}
			for i = 1, nFaixas(4) do
				local p0 = pontos[i]
				fita(m, dur, 0.28, 0.4, 0.32, function(t) return p0 + Vector3.new(0, 0.25 * math.sin(t * 7 + i), 0), sm(t / 0.1) end)
			end
		end
	end)
end
local function fxSaltoPouso(m, r)
	if not perto(m) then return end
	-- pouso: anel de ar saindo das patas rente ao chao (6 faixas curtas); acerto = mais forte
	for i = 1, nFaixas(6) do
		local a = (i - 1) / 6 * math.pi * 2
		fita(m, 0.4, 0.2, r.acertou and 0.3 or 0.45, 0.25, function(t)
			local raio = 1.5 + 9 * sm(t / 0.35)
			return Vector3.new(math.cos(a) * raio * 0.6, 0.4 + t * 0.8, -2.2 + math.sin(a) * raio), 1 - sm((t - 0.15) / 0.25)
		end)
	end
end

-- ----- Investida: carga -> aceleracao (linhas acompanham a velocidade) -> contato ou interrupcao -----
local VEL_G = 21.43
local function velI(t)
	if t < 0.22 then return 0 elseif t < 0.36 then return sm((t - 0.22) / 0.14) elseif t < 0.78 then return 1 elseif t < 0.96 then return 1 - sm((t - 0.78) / 0.18) end
	return 0
end
local function fxInvestida(m, E)                         -- 22/12: E = segundos extras de galope (Investida mais longa)
	if not perto(m) then return end
	E = tonumber(E) or 0
	local velI0 = velI
	local function velI(t) if E > 0 then if t >= 0.6 + E then t -= E elseif t >= 0.6 then return 1 end end return velI0(t) end
	camada(m, "Investida", 1.3 + E, function(t)
		if t < 0.22 then return 0.12 + 0.4 * sm(t / 0.22), 0.25 * sm(t / 0.22), 0 end   -- carga: tensao nas linhas
		return 0.32 + 0.4 * velI(t), 0.3 * velI(t), 0                                  -- arranque/galope: acompanha a velocidade
	end)
	-- carga: 2 faixas apertando nos flancos; depois 4 faixas RENTES ao corpo (patas/flancos) que ficam para tras na corrida
	for i = 1, nFaixas(2) do
		local s = i == 1 and -1 or 1
		fita(m, 0.24, 0.24, 0.42, 0.25, function(t) return Vector3.new(s * (2.6 - 1.0 * sm(t / 0.22)), 2.2, -3.5 + t * 6), sm(t / 0.08) end)
	end
	if VENTO_ESPONTANEO then task.delay(0.22, function() if m.Parent then espontaneo(m, 0.74 + E, 3.6, function(t) return velI(t + 0.22) end, true) end end) return end
	task.delay(0.22, function()
		if not m.Parent then return end
		local pontos = {Vector3.new(-1.5, 1.3, -3.6), Vector3.new(1.5, 1.3, -3.6), Vector3.new(-1.6, 3.4, -1.0), Vector3.new(1.6, 3.4, -1.0)}
		for i = 1, nFaixas(4) do
			local p0 = pontos[i]
			fita(m, 0.78 + E, 0.26, 0.38, 0.28, function(t) return p0, velI(t + 0.22) end)
		end
	end)
end
local function fxInvestidaFim(m, tipo, pos)
	if not perto(m) then return end
	local root = m:FindFirstChild("RootPart"); if not root or not pos then return end
	local loc = root.CFrame:PointToObjectSpace(pos)
	if tipo == "alvo" then
		camada(m, "InvestidaFim", 0.5, function(t) return 1.0 * math.exp(-t / 0.14), 1.0 * math.exp(-t / 0.16), 0 end)   -- contato: lampejo
		for i = 1, nFaixas(6) do                                -- ar empurrado para a frente no ponto do contato
			local a = (i - 1) / 6 * math.pi * 2
			fita(m, 0.35, 0.22, 0.32, 0.22, function(t)
				local r = 0.5 + 4.5 * sm(t / 0.3)
				return loc + Vector3.new(math.cos(a) * r, 0.6 + math.sin(a) * r * 0.6, -t * 4), 1 - sm((t - 0.15) / 0.2)
			end)
		end
	elseif tipo == "obstaculo" then
		camada(m, "InvestidaFim", 0.6, function(t) return 0.3 * (1 - gauss(t, 0.12, 0.05)) * (1 - gauss(t, 0.32, 0.05)) * math.exp(-t / 0.4), 0, 0 end)  -- linhas falham 2x e apagam
		for i = 1, nFaixas(3) do                                -- ar desviado para cima e para os lados na parede
			local s = (i - 2)
			fita(m, 0.45, 0.22, 0.4, 0.3, function(t)
				return loc + Vector3.new(s * 3 * sm(t / 0.35), 1 + 4 * sm(t / 0.4), 1.5 * sm(t / 0.35)), 1 - sm((t - 0.2) / 0.25)
			end)
		end
	end
end

-- ----- Instinto de Caca: marca e pegadas faceis de seguir, nunca atraves de paredes (§5.6) -----
local function vegetacao(inst) return inst:GetAttribute("Vegetacao") == true end
local function visivelDaCamera(alvo)                           -- parede entre a camera e o alvo = esconde (vegetacao nao conta)
	local cam = workspace.CurrentCamera; local r = alvo.PrimaryPart or alvo:FindFirstChild("HumanoidRootPart"); if not r then return false end
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude
	local ign = {alvo}; if eu.Character then table.insert(ign, eu.Character) end
	for m in pairs(fx) do table.insert(ign, m) end
	local ml = meuLobo(); if ml then table.insert(ign, ml) end
	for _ = 1, 4 do
		p.FilterDescendantsInstances = ign
		local h = workspace:Raycast(cam.CFrame.Position, r.Position - cam.CFrame.Position, p)
		if not h then return true end
		if vegetacao(h.Instance) or h.Instance:IsDescendantOf(alvo) then table.insert(ign, h.Instance) else return false end
	end
	return true
end
local vigiados = {}                                             -- [Highlight/Billboard] = alvo; checados a cada 0,1 s
task.spawn(function()
	while true do
		task.wait(0.1)
		for obj, alvo in pairs(vigiados) do
			if not obj.Parent then vigiados[obj] = nil
			else
				local ok = alvo.Parent and visivelDaCamera(alvo)
				if obj:IsA("Highlight") then obj.Enabled = ok else obj.Enabled = ok end
			end
		end
	end
end)
local function marcarPresa(alvo, dur)
	local old = alvo:FindFirstChild("MarcaPresa_Lobo"); if old then old:Destroy() end
	local oldb = alvo:FindFirstChild("SetaPresa_Lobo"); if oldb then oldb:Destroy() end
	local h = Instance.new("Highlight"); h.Name = "MarcaPresa_Lobo"; h.FillColor = Color3.fromRGB(120, 210, 90); h.FillTransparency = 0.88
	h.OutlineColor = Color3.fromRGB(140, 230, 100); h.OutlineTransparency = 0.1; h.DepthMode = Enum.HighlightDepthMode.Occluded; h.Parent = alvo
	local r = alvo.PrimaryPart or alvo:FindFirstChild("HumanoidRootPart")
	local bb, seta
	if r then
		bb = Instance.new("BillboardGui"); bb.Name = "SetaPresa_Lobo"; bb.Size = UDim2.new(0, 34, 0, 34); bb.StudsOffset = Vector3.new(0, 4.4, 0)
		bb.Adornee = r; bb.AlwaysOnTop = false; bb.LightInfluence = 0
		seta = Instance.new("TextLabel", bb); seta.Size = UDim2.fromScale(1, 1); seta.BackgroundTransparency = 1; seta.Text = "▼"; seta.Font = Enum.Font.GothamBold
		seta.TextScaled = true; seta.TextColor3 = Color3.fromRGB(150, 235, 105); seta.TextStrokeTransparency = 0.4; seta.TextStrokeColor3 = Color3.fromRGB(20, 50, 15)
		bb.Parent = alvo
	end
	vigiados[h] = alvo; if bb then vigiados[bb] = alvo end
	local t0 = os.clock()
	local con; con = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t > dur or not h.Parent then con:Disconnect(); h:Destroy(); if bb then bb:Destroy() end return end
		local fade = sm((dur - t) / 1.5)
		local pulso = t < 1.2 and (0.5 + 0.5 * math.cos(t * math.pi * 2 / 0.4)) or 0       -- 3 pulsos ao marcar
		h.OutlineTransparency = 1 - (0.75 + 0.25 * pulso) * fade
		if bb then bb.StudsOffset = Vector3.new(0, 4.4 + 0.35 * math.sin(t * 4), 0); seta.TextTransparency = 1 - fade end
	end)
end
-- pegadas: pares de almofadas orientadas no sentido do movimento; a mais nova e a mais forte; somem pela idade (8 s)
local pegadas, nPeg = {}, 0
local ultimaPeg = {}
local PEG_MAX = CELULAR and 24 or 60                                           -- 24/12 revisao: pares de pegadas ao mesmo tempo [PROVISORIO]
local function pegada(pp, idade, id)
	local p = pp
	local k = string.format("%s_%d_%d", id or "", math.floor(p.X / 1.6), math.floor(p.Z / 1.6))
	if pegadas[k] then return end
	local resta = (IC_RASTRO or 8) - (idade or 1)
	if resta <= 0.2 or nPeg >= PEG_MAX then return end
	do                                                                         -- 24/12 revisao: no chao de verdade (antes ficava na altura 0, debaixo do mapa)
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true
		local ex = {AREA}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
		rp.FilterDescendantsInstances = ex
		local h = workspace:Raycast(p + Vector3.new(0, 4, 0), Vector3.new(0, -30, 0), rp); if not h then return end
		p = h.Position
	end
	local ant = ultimaPeg[id or ""]; ultimaPeg[id or ""] = p
	local dh = ant and Vector3.new(p.X - ant.X, 0, p.Z - ant.Z)
	local dir = (dh and dh.Magnitude > 0.3) and dh.Unit or Vector3.new(0, 0, -1)
	local cf = CFrame.lookAt(p, p + dir)
	local grupo = {}
	for _, lado in ipairs({-0.45, 0.45}) do
		local d = Instance.new("Part"); d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.CastShadow = false
		d.Shape = Enum.PartType.Cylinder; d.Size = Vector3.new(0.05, 0.62, 0.62); d.Material = Enum.Material.Neon; d.Color = Color3.fromRGB(120, 200, 85)
		d.CFrame = cf * CFrame.new(lado, 0.04, lado * 0.5) * CFrame.Angles(0, 0, math.rad(90))
		d.Transparency = 0.25 + 0.5 * math.clamp((idade or 1) / 8, 0, 1); d.Name = "PegadaInstinto"; d.Parent = workspace.Terrain
		table.insert(grupo, d)
		TweenService:Create(d, TweenInfo.new(resta, Enum.EasingStyle.Linear), {Transparency = 1}):Play()
	end
	pegadas[k] = true; nPeg += 1
	task.delay(resta, function() pegadas[k] = nil; nPeg -= 1; for _, d in ipairs(grupo) do d:Destroy() end end)
end
local function revelar(alvo, dur)
	if not alvo.Parent then return end
	local h = alvo:FindFirstChild("RevelaInstinto")
	if not h then
		h = Instance.new("Highlight"); h.Name = "RevelaInstinto"; h.FillColor = Color3.fromRGB(120, 200, 90)
		h.FillTransparency = 0.8; h.OutlineColor = Color3.fromRGB(150, 220, 110); h.OutlineTransparency = 0.3
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; h.Parent = alvo   -- atravessa so a vegetacao: parede esconde (vigiados)
		vigiados[h] = alvo; h.Enabled = visivelDaCamera(alvo)
	end
	h:SetAttribute("Ate", os.clock() + dur)
	task.delay(dur + 0.05, function() if h.Parent and os.clock() >= (h:GetAttribute("Ate") or 0) then h:Destroy() end end)
end
-- rajada de vento curta numa direcao (pista de ninho): faixas saindo do corpo, sem particulas
local function rajada(m, dir)
	local root = m:FindFirstChild("RootPart"); if not root then return end
	local loc = root.CFrame:VectorToObjectSpace(dir)
	for i = 1, nFaixas(3) do
		local base = Vector3.new((i - 2) * 0.8, 3 + i * 0.6, -2)
		fita(m, 0.8, 0.26, 0.42, 0.5, function(t) local u = t / 0.8; return base + loc * (u * 9) + Vector3.new(0, math.sin(u * math.pi) * 0.8, 0), 1 - sm((u - 0.7) / 0.3) end)
	end
end

-- 19/11 ESQUIVA VISIVEL [PROPOSTA]: o servidor ja deslocou (ou recusou) o lobo; aqui so a leitura visual.
--  * silhueta residual na SAIDA: copia local do lobo na pose do instante (ossos copiados), material ForceField verde,
--    some em ~0,35 s (nao cobre o lobo real; fica onde ele estava);
--  * faixas verdes de ar no TRAJETO: fitas presas ao corpo (mesmo vento aprovado) que desenham o caminho e somem rapido;
--  * deslocamento recusado (parede/borda/corpo/zona): reacao curta no lugar (rajada curta em volta, sem silhueta).
local SILH_VIDA, FAIXA_VIDA = 0.35, 0.3
local function silhueta(m, cf)
	local ok, copia = pcall(function()
		local arq = m.Archivable; m.Archivable = true; local c = m:Clone(); m.Archivable = arq; return c
	end)
	if not ok or not copia then return end
	local orig, cop = m:GetDescendants(), copia:GetDescendants()
	for i, d in ipairs(cop) do
		local o = orig[i]
		if d:IsA("Bone") and o and o:IsA("Bone") then pcall(function() d.Transform = o.Transform end) end
	end
	for _, tg in ipairs(copia:GetTags()) do copia:RemoveTag(tg) end               -- 24/12 revisao: a copia nao ganha aura nem conta como lobo
	local pecasS = {}
	for _, d in ipairs(cop) do
		if d:IsA("Sound") or d:IsA("ProximityPrompt") or d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("AnimationController") or d:IsA("Highlight")
			or d:IsA("Light") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("ParticleEmitter") or d:IsA("SurfaceAppearance") or d:IsA("BindableFunction") then d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false; d.CastShadow = false
			if d:IsA("MeshPart") and d.Transparency < 1 then d.Material = Enum.Material.ForceField; d.Color = VENTO; d.Transparency = 0.15; table.insert(pecasS, d)
			else d.Transparency = 1 end
		end
	end
	copia.Name = "SilhuetaEsquiva"; copia:PivotTo(cf); copia.Parent = workspace.CurrentCamera
	local t0 = os.clock()
	local con; con = RunService.RenderStepped:Connect(function()
		local u = (os.clock() - t0) / SILH_VIDA
		if u >= 1 or not copia.Parent then con:Disconnect(); copia:Destroy(); return end
		for _, d in ipairs(pecasS) do d.Transparency = 0.15 + 0.85 * sm(u) end    -- 24/12 revisao: lista pronta (varria a copia toda a cada quadro)
	end)
end
local function fxEsquiva(m, de, para, dur, bloqueio)
	if not (m and m.Parent) or not perto(m) then return end
	if bloqueio then
		-- reacao no lugar: duas rajadas curtas rentes ao corpo (le como "esquivou, mas sem espaco")
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			fita(m, 0.3, 0.22, 0.4, 0.25, function(t) local u = t / 0.3; local a = s * u * math.pi * 1.1
				return Vector3.new(math.cos(a) * 2.6, 2.2 + i * 0.9, -2.2 + math.sin(a) * 5.2), 1 - sm((u - 0.6) / 0.4) end)
		end
		return
	end
	silhueta(m, CFrame.lookAt(de, de + m:GetPivot().LookVector * Vector3.new(1, 0, 1)))
	-- faixas no trajeto: pontos fixos do corpo (frente = -Z do RootPart); o proprio deslocamento desenha a faixa
	local n = CELULAR and 2 or 4
	local pontos = {Vector3.new(0, 3.6, -0.6), Vector3.new(0, 2.4, -3.0), Vector3.new(0, 4.3, -4.6), Vector3.new(0, 1.5, -1.8)}
	for i = 1, n do
		local p = pontos[i]
		fita(m, (dur or 0.12) + 0.05, 0.3, 0.35, FAIXA_VIDA, function() return p, 1 end)
	end
end

local uivoClipe = {}                                             -- lobos cujo Uivo ja veio pelo UivoInicio (evita efeito dobrado)
EVENTO.OnClientEvent:Connect(function(tipo, m, a, b, c, d)
	if tipo == "Resposta" then ultima = string.format("%s: %s %s", tostring(a), b and "ok" or "recusado", c or "")
	elseif tipo == "Pegadas" then for _, x in ipairs(a) do if typeof(x) == "table" then pegada(x.p, x.idade, x.id) else pegada(x, 1, "") end end
	elseif tipo == "PistaNinho" then rajada(m, a)
	elseif tipo == "Marca" then if a and a.Parent then marcarPresa(a, b or 8) end
	elseif tipo == "Revelar" then for _, alvo in ipairs(a or {}) do revelar(alvo, b or 1.3) end
	elseif tipo == "UivoInicio" then uivoClipe[m] = os.clock(); fxUivo(m, a or 8, b or 0.6)
	elseif tipo == "Uivo" then if not (uivoClipe[m] and os.clock() - uivoClipe[m] < 2) then fxUivo(m, a or 8, 0) end
	elseif tipo == "UivoFim" then uivoClipe[m] = nil
	elseif tipo == "Salto" then fxSalto(m, d or {}, c)
	elseif tipo == "SaltoPouso" then fxSaltoPouso(m, a or {})
	elseif tipo == "Investida" then fxInvestida(m, b)
	elseif tipo == "InvestidaFim" then fxInvestidaFim(m, a, b)
	elseif tipo == "Esquiva" then fxEsquiva(m, a, b, c, d)
	elseif tipo == "Noite" then ultima = a and "Cacador Noturno ativo (noite)" or "Cacador Noturno inativo (dia)" end
end)

-- ------------------------------------------------------------------ 14/12 lote "Lobos vivos na floresta e ovo" [PROVISORIO]
-- Ninho: quem ja pegou o ovo nao ve o ovo nem o botao de pegar ate o ninho voltar para ele (NinhoLoboVolta).
-- Ovo na mao (OvoLobo): botao "Chocar ovo de lobo"; chocando (OvoChocaAte): mostra os segundos ate nascer.
task.spawn(function()
	local RE = Rep:WaitForChild("LoboOvo", 60); if not RE then return end
	local g = Instance.new("ScreenGui"); g.Name = "OvoLoboGui"; g.ResetOnSpawn = false; g.Parent = eu:WaitForChild("PlayerGui")
	local b = Instance.new("TextButton"); b.Name = "Chocar"; b.AnchorPoint = Vector2.new(0.5, 0); b.Position = UDim2.new(0.5, 0, 0, 14)   -- no alto: o ovo fica livre na tela
	b.Size = UDim2.new(0, 230, 0, 48); b.BackgroundColor3 = Color3.fromRGB(28, 26, 22); b.BackgroundTransparency = 0.2
	b.TextColor3 = Color3.fromRGB(236, 228, 210); b.Font = Enum.Font.GothamBold; b.TextSize = 18; b.AutoButtonColor = true
	b.Text = "Chocar ovo de lobo"; b.Visible = false; b.Parent = g
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	local st = Instance.new("UIStroke", b); st.Color = Color3.fromRGB(214, 206, 188); st.Thickness = 1.5; st.Transparency = 0.3
	b.Activated:Connect(function() if eu:GetAttribute("OvoLobo") then RE:FireServer("chocar") end end)
	while true do
		local agora = workspace:GetServerTimeNow()
		local ate = eu:GetAttribute("OvoChocaAte")
		if ate and ate > agora then b.Visible = true; b.Active = false; b.Text = string.format("Chocando... %d", math.ceil(ate - agora))
		else b.Active = true; b.Visible = eu:GetAttribute("OvoLobo") ~= nil; b.Text = "Chocar ovo de lobo" end
		local n = workspace:FindFirstChild("Ninho_LoboAncestral")
		local ovo = n and n:FindFirstChild("Ovo")
		if ovo then
			local pegou = (eu:GetAttribute("NinhoLoboVolta") or 0) > agora
			for _, x in ipairs({ovo, table.unpack(ovo:GetChildren())}) do if x:IsA("BasePart") then x.LocalTransparencyModifier = pegou and 1 or 0 end end
			ovo.CanCollide = not pegou; local pr = ovo:FindFirstChildOfClass("ProximityPrompt"); if pr then pr.Enabled = not pegou end
		end
		task.wait(0.4)
	end
end)

-- 20/12 (pedido do usuario: "deixe colisao, sem entrar dentro do lobo"): o lobo tem corpo para o jogador. O lobo e ancorado e
-- sem colisao (para nao empurrar o mundo nem o cavaleiro); aqui cada cliente empurra o PROPRIO personagem para fora do tronco
-- (Pelve -> ombro) e do pescoco (Pescoco1 -> Cabeca), pela pose animada dos ossos neste cliente (deitado/sentado acompanha).
-- Raio do tronco = meia largura medida no ombro de cada idade (Cuidado.carinho.contato); folga do jogador menor que a do carinho.
do
	local Q = CFG.Cuidado.carinho
	local FOLGA = 0.9                                            -- meia largura do jogador (o carinho encosta a 1,0)
	local lista, proxBusca = {}, 0
	local function seg(p, a, b)                                  -- ponto do segmento a-b mais perto de p, so no plano
		local ab = (b - a) * Vector3.new(1, 0, 1); local l2 = ab:Dot(ab)
		local t = l2 > 1e-4 and math.clamp(((p - a) * Vector3.new(1, 0, 1)):Dot(ab) / l2, 0, 1) or 0
		return a:Lerp(b, t)
	end
	local function osso(m, n) local o = m:FindFirstChild(n, true); return o and o:IsA("Bone") and o or nil end
	local function empurrar()
		local ch = eu.Character; local r = ch and ch:FindFirstChild("HumanoidRootPart"); local h = ch and ch:FindFirstChildOfClass("Humanoid")
		if not (r and h) or r.Anchored or h.Sit or h.PlatformStand or r:FindFirstChild("MontariaSolda") or h.Health <= 0 then return end
		if os.clock() > proxBusca then                           -- lobos perto (todas as idades, selvagens e de jogadores)
			proxBusca = os.clock() + 0.5; table.clear(lista)
			for _, m in ipairs(AREA:GetChildren()) do
				if m:IsA("Model") and m:GetAttribute("Especie") == "LoboAncestral" and not m:GetAttribute("NoRefugio") and m:GetAttribute("CavaleiroUserId") ~= eu.UserId then
					local pv = m:GetPivot().Position; if ((pv - r.Position) * Vector3.new(1, 0, 1)).Magnitude < 20 * math.max(m:GetScale(), 0.3) then
						local pe, ps, p1, cb = osso(m, "Pelve"), osso(m, "Peito"), osso(m, "Pescoco1"), osso(m, "Cabeca")
						if pe and ps and p1 and cb then table.insert(lista, {m = m, pe = pe, ps = ps, p1 = p1, cb = cb}) end
					end
				end
			end
		end
		local folga = h:FindFirstChild("Carinho") and 0.6 or FOLGA     -- com a mao no lobo: a respiracao dele nao empurra o jogador
		local pos = r.Position; local alto = pos.Y + 1.6; local baixo = pos.Y - h.HipHeight - r.Size.Y / 2
		for _, w in ipairs(lista) do
			local m = w.m; if m.Parent then
				local k = contatoDe(m); local rt = k.meia * m:GetScale()
				local ombro = (w.ps.WorldPosition + w.p1.WorldPosition) / 2; local pe = w.pe.WorldPosition
				local fr = (ombro - pe) * Vector3.new(1, 0, 1); local peito = fr.Magnitude > 0.05 and ombro + fr.Unit * 0.9 * m:GetScale() or ombro   -- ate a frente do peito
				for _, s in ipairs({{pe, peito, rt}, {w.p1.WorldPosition, w.cb.WorldPosition, rt * 0.55}}) do
					local c = seg(pos, s[1], s[2]); local raio = s[3]
					if alto > c.Y - raio * 1.15 and baixo < c.Y + raio then    -- o jogador esta na altura do corpo (pode pular por cima do filhote)
						local d = (pos - c) * Vector3.new(1, 0, 1); local dist = d.Magnitude; local min = raio + folga
						if dist < min then
							local n = dist > 0.05 and d / dist or (m:GetPivot().RightVector * Vector3.new(1, 0, 1)).Unit
							pos += n * (min - dist); r.CFrame = r.CFrame + n * (min - dist)
							local v = r.AssemblyLinearVelocity; local vn = v:Dot(n); if vn < 0 then r.AssemblyLinearVelocity = v - n * vn end
						end
					end
				end
			end
		end
	end
	RunService.PreSimulation:Connect(empurrar)
	RunService.PostSimulation:Connect(empurrar)                  -- de novo depois da fisica: com FPS baixo o passo do quadro e longo e entrava ~1 stud
end
