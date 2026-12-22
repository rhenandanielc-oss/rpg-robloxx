-- CrocodiloFX_Cliente (LocalScript em StarterPlayer.StarterPlayerScripts do place de TESTE RBX Crocodilo) - P4 16/11
-- PREVIA DE TESTE dos efeitos do Crocodilo Primordial. So visual: o servidor (PoderesTeste) decide agua, alcance, alvo,
-- energia, dano, estados e soltura; aqui so se desenha o que ele anuncia (RemoteEvent Crocodilo_FX e atributos no modelo).
-- So reacao FISICA da agua e da lama (ondulacao, rastro, bolhas, respingos): elemento Agua, visual natural sem brilho (20/11). Tudo
-- temporario, limpo ao fim/cancelamento. Orcamento (ref. 5.10): so ate 150 studs; poucas pecas; metade no celular.
local RS = game:GetService("RunService"); local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService"); local Debris = game:GetService("Debris")
local T = workspace:FindFirstChild("Teste_Crocodilo") or workspace:WaitForChild("Teste_Crocodilo", 5)   -- 14/12 lote mapa: no jogo pode nao existir
local evTeste = T and game:GetService("ReplicatedStorage"):WaitForChild("Crocodilo_FX", 10)
local CELULAR = UIS.TouchEnabled and not UIS.KeyboardEnabled
local ESCALA = CELULAR and 0.5 or 1
local pasta = Instance.new("Folder"); pasta.Name = "FX_Cliente_Crocodilo"; pasta.Parent = workspace
local cam = workspace.CurrentCamera
local function perto(pos) return (cam.CFrame.Position - pos).Magnitude <= 150 end
local function ligar(croc, ev)                             -- 14/12 lote mapa: tudo abaixo vale para UM crocodilo
	-- 14/12 lote mapa: as ligacoes deste crocodilo caem quando ele sai do jogo (morte some no servidor, streaming)
	local _cons = {}
	local function _liga(sinal, f) local c = sinal:Connect(f); table.insert(_cons, c); return c end
	local function _fim() for _, c in ipairs(_cons) do c:Disconnect() end; table.clear(_cons) end
	croc.Destroying:Once(_fim)
	_liga(croc.AncestryChanged, function() if not croc:IsDescendantOf(game) then _fim() end end)
local function osso(n) return croc:FindFirstChild(n, true) end
-- 18/12 lote "Poderes da skin lendaria" (usuario): so com Skin = "lendario" a agua dos poderes fica AZUL e acesa, com correntes como
-- as da aura. Le a skin na hora de cada efeito (trocou de skin = volta ao natural). Nada muda em raio, tempo ou dano (servidor).
-- RETORNO: studio/versao_antes_poderes_lend_1812/CrocodiloFX_Cliente.luau
local function lend() return croc:GetAttribute("Skin") == "lendario" end
local AZ = {agua = Color3.fromRGB(52, 138, 222), funda = Color3.fromRGB(28, 88, 190), crista = Color3.fromRGB(186, 232, 255), luz = Color3.fromRGB(70, 170, 255)}
local function larguras(...) local t = {}; for i, p in ipairs({...}) do t[i] = NumberSequenceKeypoint.new(p[1], p[2]) end; return NumberSequence.new(t) end
-- corrente de agua: lamina translucida + fio de espuma que seguem caminho(t, u) por dur segundos e se desfazem
local function corrente(caminho, dur, larg)
	local s = Instance.new("Part"); s.Name = "FX_CorrenteLend"; s.Anchored = true; s.CanCollide = false; s.CanQuery = false; s.CanTouch = false
	s.CastShadow = false; s.Transparency = 1; s.Size = Vector3.one * 0.2; local p0 = caminho(0, 0); s.CFrame = CFrame.new(p0)
	local at, tr = {}, {}
	for i = 1, 4 do at[i] = Instance.new("Attachment"); at[i].Parent = s end
	local function por(p, t)
		local q = p + Vector3.yAxis * (0.3 * larg * math.sin(t * 17))
		at[1].WorldPosition = p; at[2].WorldPosition = p + Vector3.yAxis * larg; at[3].WorldPosition = q; at[4].WorldPosition = q + Vector3.yAxis * larg
	end
	por(p0, 0); s.Parent = pasta
	for i = 1, 2 do
		local r = Instance.new("Trail"); r.Attachment0 = at[i * 2 - 1]; r.Attachment1 = at[i * 2]; r.FaceCamera = true; r.MinLength = 0.05
		r.Color = i == 1 and ColorSequence.new(AZ.agua, AZ.funda) or ColorSequence.new(AZ.crista, AZ.agua)
		r.LightEmission = i == 1 and 0.15 or 0.35; r.LightInfluence = 0.4; r.Lifetime = i == 1 and 0.55 or 0.42
		r.WidthScale = i == 1 and larguras({0, 0.3}, {0.2, 1}, {0.5, 0.65}, {1, 0.05}) or larguras({0, 0.1}, {0.25, 0.3}, {0.6, 0.14}, {1, 0.02})
		r.Transparency = i == 1 and larguras({0, 0.4}, {0.6, 0.62}, {1, 1}) or larguras({0, 0.25}, {0.6, 0.55}, {1, 1}); r.Parent = s; tr[i] = r
	end
	local t = 0; local con; con = RS.RenderStepped:Connect(function(dt)
		t += dt
		if t >= dur or not s.Parent then con:Disconnect(); for _, r in ipairs(tr) do r.Enabled = false end; Debris:AddItem(s, 0.6); return end
		por(caminho(t, t / dur), t)
	end)
end
-- n correntes que sobem girando em volta de um ponto (fixo ou funcao), abrindo de r0 a r1 e caindo no fim
local function redemoinho(centro, n, r0, r1, alt, dur, larg, voltas)
	local c = type(centro) == "function" and centro or function() return centro end
	if not perto(c()) then return end
	n = math.max(2, math.floor(n * ESCALA + 0.5)); local a0 = math.random() * 6.28
	for i = 1, n do
		local lado = i % 2 == 0 and 0.8 or 1
		corrente(function(_, u)
			local a = a0 + 6.28 * i / n + voltas * 6.28 * u; local r = (r0 + (r1 - r0) * u) * lado
			return c() + Vector3.new(math.cos(a) * r, alt * lado * math.sin(math.pi * math.min(1, u * 0.9 + 0.08)), math.sin(a) * r)
		end, dur, larg)
	end
end
local function clarao(pos, raio, forca, dur)                       -- luz azul curta (so no PC)
	if CELULAR or not perto(pos) then return end
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	local l = Instance.new("PointLight"); l.Color = AZ.luz; l.Range = raio; l.Brightness = forca * 0.6; l.Shadows = false; l.Parent = a
	TS:Create(l, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Brightness = 0}):Play(); Debris:AddItem(a, dur + 0.1)
end

-- anel fino na superficie (SurfaceGui com UIStroke = traco constante enquanto cresce)
local function anel(pos, r0, r1, dur, alfa, espessura, az)
	if not perto(pos) then return end
	local p = Instance.new("Part"); p.Name = "FX_Anel"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
	p.CastShadow = false; p.Transparency = 1; p.Size = Vector3.new(r0 * 2, 0.05, r0 * 2); p.CFrame = CFrame.new(pos + Vector3.new(0, 0.06, 0))
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Top; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 24; sg.LightInfluence = az and 0.2 or 1; sg.Parent = p
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundTransparency = 1; f.Parent = sg
	Instance.new("UICorner", f).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Color = az and AZ.luz or Color3.fromRGB(214, 226, 214); st.Thickness = espessura or 5; st.Transparency = alfa; st.Parent = f
	p.Parent = pasta
	local ti = TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TS:Create(p, ti, {Size = Vector3.new(r1 * 2, 0.05, r1 * 2)}):Play(); TS:Create(st, ti, {Transparency = 1}):Play()
	Debris:AddItem(p, dur + 0.1)
end
local function ondulacao(pos, forca)
	forca = forca or 1
	for k = 0, 2 do
		task.delay(k * 0.18, function() anel(pos, 1.5 + k, (7 + 4 * k) * forca, 1.3 + 0.2 * k, 0.25 + 0.15 * k, 6 - k) end)
	end
end
-- poucas bolhas: esferas pequenas que sobem e somem na superficie
local function bolha(pos, sup)
	if not perto(pos) then return end
	local b = Instance.new("Part"); b.Name = "FX_Bolha"; b.Shape = Enum.PartType.Ball; b.Anchored = true; b.CanCollide = false
	b.CanQuery = false; b.CanTouch = false; b.CastShadow = false; b.Material = Enum.Material.Glass; b.Color = Color3.fromRGB(230, 240, 235)
	b.Transparency = 0.45; local r = 0.18 + math.random() * 0.22; b.Size = Vector3.new(r, r, r); b.Position = pos; b.Parent = pasta
	local subida = math.max(0.2, sup - pos.Y); local dur = subida / 3.2
	TS:Create(b, TweenInfo.new(dur, Enum.EasingStyle.Linear), {Position = Vector3.new(pos.X + (math.random() - 0.5), sup, pos.Z + (math.random() - 0.5))}):Play()
	task.delay(dur, function() if b.Parent then anel(Vector3.new(b.Position.X, sup, b.Position.Z), 0.2, 1.2, 0.6, 0.5, 3); b:Destroy() end end)
end
-- 20/11 KIT OFICIAL (usuario): elemento AGUA com visual NATURAL, SEM BRILHO. Respingo = gotas de agua de verdade jogadas
-- para cima que caem pela gravidade (LightEmission 0, cor de agua turva do pantano); espuma = respingo claro e baixo.
local function respingo(pos, n, forca, cor, az)
	if not perto(pos) then return end
	forca = forca or 1
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	local e = Instance.new("ParticleEmitter"); e.Name = "FX_Respingo"; e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color = az and ColorSequence.new(AZ.crista, AZ.agua) or ColorSequence.new(cor or Color3.fromRGB(196, 210, 200)); e.LightEmission = az and 0.45 or 0; e.LightInfluence = az and 0.3 or 1
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.7, 0.5), NumberSequenceKeypoint.new(1, 1)})
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6 * forca), NumberSequenceKeypoint.new(1, 1.4 * forca)})   -- r2: 0,25-0,6 sumia na tela
	if az then n *= 2; e.Size = NumberSequence.new(0.5 * forca ^ 0.5, 0.75 * forca ^ 0.5) end   -- 18/12 r2: mais gotas e menores (grandes pareciam fumaca)
	e.Lifetime = NumberRange.new(0.6, 1.0); e.Speed = NumberRange.new(10 * forca, 18 * forca); e.SpreadAngle = Vector2.new(35, 35)
	e.EmissionDirection = Enum.NormalId.Top; e.Acceleration = Vector3.new(0, -workspace.Gravity * 0.35, 0); e.Drag = 0.6
	e.Rotation = NumberRange.new(0, 360); e.Enabled = false; e.Parent = a
	e:Emit(math.max(1, math.floor(n * ESCALA))); Debris:AddItem(a, 1.2)
end
-- aviso de recusa (raso / sem agua): texto curto sobre a cabeca por 1,8 s
local function noToque()                                  -- 27/11 toque: mesma regra do HUD da montaria
	if not UIS.TouchEnabled then return false end
	if not UIS.KeyboardEnabled then return true end
	local ok, pi = pcall(function() return UIS.PreferredInput end)
	return ok and pi == Enum.PreferredInput.Touch
end
local function recusa(pos, texto)
	local cab = osso("Cabeca"); if not cab then return end
	if croc:GetAttribute("CavaleiroUserId") == game:GetService("Players").LocalPlayer.UserId then return end   -- 27/11: o cavaleiro ve no HUD
	if noToque() then texto = string.gsub(tostring(texto), "aperte 3", "toque em Submersão") end
	local bb = Instance.new("BillboardGui"); bb.Name = "FX_Recusa"; bb.Size = UDim2.fromOffset(260, 40); bb.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
	bb.Adornee = croc.PrimaryPart or croc:FindFirstChildWhichIsA("BasePart", true); bb.AlwaysOnTop = true
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(120, 30, 20); t.BackgroundTransparency = 0.2
	t.TextColor3 = Color3.new(1, 1, 1); t.Font = Enum.Font.GothamBold; t.TextScaled = true; t.Text = "✕ " .. texto; t.Parent = bb
	Instance.new("UICorner", t).CornerRadius = UDim.new(0, 8); bb.Parent = pasta
	Debris:AddItem(bb, 1.8)
end

-- 12/12 lote "Pistas da aproximacao" (decisoes do usuario): pistas DISCRETAS, so de perto. Submerso andando = esteira fraca em V
-- na superficie + poucas bolhas; submerso parado (so acontece montado) = uma bolha a cada 3-6 s, sem esteira. Tudo so ate
-- PISTA studs da camera, sumindo aos poucos depois de PISTA_CHEIA (25) [PROVISORIO]. Antes: aneis + 5 bolhas/s ate 150 studs.
-- RETORNO: studio/versao_antes_pistas_1212/CrocodiloFX_Cliente.luau
local PISTA, PISTA_CHEIA = 40, 25
local function distCam(pos) return (cam.CFrame.Position - pos).Magnitude end
local function risco(pos, dir, comp, alfa, fora)                    -- um braco do V: faixa clara (desenhada na superficie, como os aneis) que se abre e some
	local p = Instance.new("Part"); p.Name = "FX_Esteira"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
	p.CastShadow = false; p.Transparency = 1; p.Size = Vector3.new(0.8, 0.05, comp); p.CFrame = CFrame.lookAt(pos, pos + dir); p.Parent = pasta
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Top; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 24; sg.LightInfluence = 1; sg.Parent = p
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BorderSizePixel = 0; f.BackgroundColor3 = Color3.fromRGB(226, 234, 228)
	f.BackgroundTransparency = alfa; f.Parent = sg
	local g = Instance.new("UIGradient"); g.Rotation = 90                      -- mais forte perto da cabeca, apagando na ponta
	g.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.15), NumberSequenceKeypoint.new(1, 0.8)}); g.Parent = f
	Instance.new("UICorner", f).CornerRadius = UDim.new(0.5, 0)
	local ti = TweenInfo.new(2.2, Enum.EasingStyle.Linear)   -- o braco se afasta para FORA do V (fora = vetor lateral do seu lado)
	TS:Create(f, ti, {BackgroundTransparency = 1}):Play()
	TS:Create(p, ti, {Size = Vector3.new(1.3, 0.05, comp * 1.6), CFrame = CFrame.lookAt(pos + fora * 2.5, pos + fora * 2.5 + dir)}):Play()
	Debris:AddItem(p, 2.3)
end
local function esteiraV(cabeca, frente, sup, fade, soAnel)
	local f = Vector3.new(frente.X, 0, frente.Z); if f.Magnitude < 0.1 then return end; f = f.Unit
	local base = Vector3.new(cabeca.X, sup + 0.14, cabeca.Z) + f * 2.5   -- ponta do focinho; acima da crista das ondas do terreno
	local alfa = 0.2 + 0.55 * fade                              -- de perto se ve; de 25 a 40 studs vai sumindo
	for _, s in ipairs(soAnel and {} or {-1, 1}) do
		local dir = (CFrame.Angles(0, math.rad(145 * s), 0):VectorToWorldSpace(f))   -- para tras, abrindo 35 graus
		local fora = Vector3.new(dir.Z, 0, -dir.X); if fora:Dot(dir - (-f)) < 0 then fora = -fora end   -- lateral do proprio braco, para fora do V
		risco(base + dir * 3, dir, 5, alfa, fora)
	end
	anel(base, 0.5, 2.6, 0.9, alfa, 4)                         -- marola curta onde esta a cabeca
end
local function esperaBolha() return 3 + math.random() * 3 end   -- 12/12: 1 bolha a cada 3-6 s parado submerso [PROVISORIO]
local accB, accE, proxBolha = 0, 0, esperaBolha()
_liga(RS.Heartbeat, function(dt)
	if not croc:GetAttribute("Submerso") then proxBolha = esperaBolha(); return end
	local sup = croc:GetAttribute("Superficie"); if not sup then return end
	local cab = osso("Cabeca"); local cauda = osso("Cauda5"); if not cab then return end
	local pc = cab.TransformedWorldCFrame.Position
	local pv = croc:GetPivot().Position                              -- distancia ate a parte mais perto (cabeca ou meio do corpo): o cavaleiro, atras, tambem ve a sua
	local d = math.min(distCam(Vector3.new(pc.X, sup, pc.Z)), distCam(Vector3.new(pv.X, sup, pv.Z))); if d > PISTA then return end
	local fade = math.clamp((d - PISTA_CHEIA) / (PISTA - PISTA_CHEIA), 0, 1)
	if croc:GetAttribute("Movendo") then
		accB += dt * 2.5 * ESCALA * (1 - 0.6 * fade)
		while accB >= 1 do
			accB -= 1
			local fonte = (math.random() < 0.6 or not cauda) and cab or cauda
			bolha(fonte.TransformedWorldCFrame.Position + Vector3.new(0, 1, 0), sup)
		end
		accE += dt; proxBolha = esperaBolha()                    -- andando: a espera recomeca; a 1a bolha parado so sai 3-6 s depois de parar
		-- 22/12 lote "Acertos do Crocodilo": montado no mergulho a camera do cavaleiro fica rente a agua, atras da cabeca, e os
		-- bracos claros do V viravam faixas brancas enormes por cima da montaria. Para o proprio cavaleiro (ou camera rente a
		-- agua) fica so a marola da cabeca, sem os bracos; quem esta de fora ve o V inteiro. RETORNO: tirar o "semV".
		local semV = croc:GetAttribute("CavaleiroUserId") == game:GetService("Players").LocalPlayer.UserId or cam.CFrame.Position.Y < sup + 3
		if accE >= 0.25 / ESCALA then accE = 0; esteiraV(pc, croc:GetPivot().LookVector, sup, fade, semV) end
	else
		proxBolha -= dt
		if proxBolha <= 0 then
			bolha(pc + Vector3.new(0, 1, 0), sup)
			proxBolha = esperaBolha()
		end
	end
end)

-- 12/12 item 3: camuflagem em terra - ao deitar e ao levantar (o momento em que ele se mexe), o capim/folhas por cima balancam
-- e sai um pouco de lama das patas. Deitado e parado, nada. Mesmo limite de 40 studs.
local MAT_LAMA = {[Enum.Material.Mud] = Color3.fromRGB(78, 62, 44), [Enum.Material.Ground] = Color3.fromRGB(96, 80, 58),
	[Enum.Material.Grass] = Color3.fromRGB(88, 76, 52), [Enum.Material.LeafyGrass] = Color3.fromRGB(84, 72, 50)}
local function matChao(pos)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = {croc, pasta}; rp.IgnoreWater = false
	local r = workspace:Raycast(pos + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0), rp); return r and r.Material, r and r.Position
end
local CORES_FOLHA = {Color3.fromRGB(176, 160, 96), Color3.fromRGB(150, 128, 72), Color3.fromRGB(124, 140, 70), Color3.fromRGB(190, 176, 118)}   -- capim seco/palha: destaca sobre a grama viva
local function folhas(pos, n)                                   -- folhas/talos de capim: pecas finas que pulam e caem girando
	for _ = 1, math.max(1, math.floor(n * ESCALA)) do
		local p = Instance.new("Part"); p.Name = "FX_Folha"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
		p.CastShadow = false; p.Material = Enum.Material.SmoothPlastic; p.Color = CORES_FOLHA[math.random(#CORES_FOLHA)]
		p.Size = Vector3.new(0.35 + math.random() * 0.15, 0.05, 1.4 + math.random() * 0.8)
		local o = pos + Vector3.new(math.random() * 3 - 1.5, 0, math.random() * 3 - 1.5)
		p.CFrame = CFrame.new(o) * CFrame.Angles(math.random() * 6.28, math.random() * 6.28, 0); p.Parent = pasta
		local alto = 2.4 + math.random() * 1.4; local lado = Vector3.new(math.random() * 2 - 1, 0, math.random() * 2 - 1)   -- alto: acima da grama decorativa do terreno (~2 studs), senao some nela
		local giro = CFrame.Angles(math.random() * 3, math.random() * 3, math.random() * 3)
		TS:Create(p, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CFrame = CFrame.new(o + lado * 0.8 + Vector3.new(0, alto, 0)) * giro}):Play()
		task.delay(0.35, function() if p.Parent then
			TS:Create(p, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {CFrame = CFrame.new(o + lado * 1.6 + Vector3.new(0, -0.3, 0)) * giro * giro, Transparency = 0.5}):Play()
		end end)
		Debris:AddItem(p, 1.25)
	end
end
local function lamaPata(pos, cor)
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	local e = Instance.new("ParticleEmitter"); e.Name = "FX_LamaPata"; e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(cor:Lerp(Color3.new(1, 1, 1), 0.3))   -- lama molhada brilha um pouco: destaca do chao escuro
	e.LightEmission = 0; e.LightInfluence = 1; e.Transparency = NumberSequence.new(0, 1); e.Size = NumberSequence.new(1, 2)
	e.Lifetime = NumberRange.new(0.5, 0.9); e.Speed = NumberRange.new(4, 7); e.SpreadAngle = Vector2.new(45, 45)
	e.Acceleration = Vector3.new(0, -workspace.Gravity * 0.4, 0); e.Drag = 1; e.Enabled = false; e.Parent = a
	e:Emit(math.max(1, math.floor(6 * ESCALA))); Debris:AddItem(a, 1.1)
end
local CAPIM = {[Enum.Material.Grass] = true, [Enum.Material.LeafyGrass] = true}
local function camuflagem(fase)                                          -- capim: folhas + um pouco de terra; lama/terra: so lama; areia/pedra: nada
	for k = 0, 2 do task.delay(k * 0.45, function()
		if not croc.Parent then return end
		local cf = croc:GetPivot(); if distCam(cf.Position) > PISTA then return end
		local m, chao = matChao(cf.Position); local y = chao and chao.Y or cf.Y - 2.5
		for _, z in ipairs({-6, 0, 6}) do                                    -- capim/folhas ao longo do corpo
			local p = cf.Position + cf.LookVector * z; local mm = matChao(p)
			if CAPIM[mm] then folhas(Vector3.new(p.X, y + 0.6, p.Z), fase == "entra" and 9 or 6) end
		end
		for _, n in ipairs({"MaoD", "MaoE", "PeD", "PeE"}) do                  -- lama das patas (so em chao de lama/terra/capim)
			local b = osso(n); if b then
				local pp = b.TransformedWorldCFrame.Position; local mm = matChao(pp)
				local fora = (pp - cf.Position) * Vector3.new(1, 0, 1); fora = fora - cf.LookVector * fora:Dot(cf.LookVector)
				if fora.Magnitude > 0.05 then pp += fora.Unit * 1.2 end   -- respingo do lado de fora do corpo, nao embaixo da barriga
				local cor = MAT_LAMA[mm or m]; if cor then lamaPata(Vector3.new(pp.X, y + (CAPIM[mm or m] and 1.6 or 0.3), pp.Z), cor) end   -- no capim sai acima da grama
			end
		end
	end) end
end

-- ---------------------------------------------------------------- ONDA 3D (20/11, usuario: "onda 3D + espuma")
-- Parede de agua REAL em anel: segmentos 3D (vidro esverdeado do pantano; em terra, lama) que nascem abaixo da superficie,
-- sobem rapido, avancam ate o raio e desabam para a frente, com crista de espuma branca e borrifos saindo da crista.
-- Sem aneis desenhados e sem brilho (LightEmission 0). O raio/duracao vem do servidor (mesma frente que da o dano).
local function onda3D(c0, R, dur, naAgua, dirS, meio, az)                      -- az (18/12): so as cores/materiais; altura, raio e tempo iguais
	if not perto(c0) then return end
	local N = CELULAR and 14 or 26
	local ang0 = dirS and math.atan2(dirS.Z, dirS.X) or 0                         -- 27/11: setor na direcao da varredura
	if meio then N = math.max(6, math.floor(N * meio / math.pi + 0.5)) end
	local corA = naAgua and Color3.fromRGB(104, 146, 140) or Color3.fromRGB(92, 72, 50)   -- r2: agua turva clara (o vidro sumia na agua)
	local corE = naAgua and Color3.fromRGB(232, 238, 234) or Color3.fromRGB(128, 106, 78)
	local hMax = naAgua and math.clamp(R * 0.22, 1.2, 4.6) or math.clamp(R * 0.14, 0.6, 1.6)   -- r2 usuario: 'a agua subir mais'
	local transpA = naAgua and 0.35 or 0.02
	local transpE = naAgua and 0.25 or 0.05
	local liquido = naAgua or az
	if az then corA = AZ.agua; corE = AZ.crista; transpA = 0.36; transpE = 0.4 end
	local segs = {}
	for i = 1, N do
		local a = Instance.new("Part"); a.Name = "FX_Onda"; a.Anchored = true; a.CanCollide = false; a.CanQuery = false; a.CanTouch = false
		a.CastShadow = false; a.Material = liquido and Enum.Material.SmoothPlastic or Enum.Material.Mud; a.Color = corA
		a.Transparency = transpA; a.Reflectance = liquido and 0.12 or 0; a.Size = Vector3.new(0.2, 0.2, 0.2); a.CFrame = CFrame.new(c0)
		local e = Instance.new("Part"); e.Name = "FX_Espuma"; e.Anchored = true; e.CanCollide = false; e.CanQuery = false; e.CanTouch = false
		e.CastShadow = false; e.Material = liquido and Enum.Material.SmoothPlastic or Enum.Material.Mud; e.Color = corE   -- 18/12 r2: crista sem Neon (parecia tubo de luz); o brilho vem das gotas
		e.Transparency = transpE; e.Size = Vector3.new(0.2, 0.2, 0.2); e.CFrame = CFrame.new(c0)
		a.Parent = pasta; e.Parent = pasta
		local em
		if i % (CELULAR and (az and 2 or 4) or (az and 1 or 3)) == 0 then                                        -- borrifo da crista (gotas que caem)
			em = Instance.new("ParticleEmitter"); em.Texture = "rbxasset://textures/particles/smoke_main.dds"; em.Color = ColorSequence.new(corE)
			em.LightEmission = az and 0.45 or 0; em.LightInfluence = az and 0.3 or 1; em.Transparency = NumberSequence.new(0.3, 1)
			em.Size = NumberSequence.new(naAgua and 0.35 or 0.25, naAgua and 0.9 or 0.5); em.Lifetime = NumberRange.new(0.35, 0.65)
			em.Speed = NumberRange.new(3, 7); em.SpreadAngle = Vector2.new(30, 30); em.EmissionDirection = Enum.NormalId.Front
			em.Acceleration = Vector3.new(0, -workspace.Gravity * 0.35, 0); em.Rate = (naAgua and 30 or 14) * ESCALA; em.Parent = e
		end
		segs[i] = {a, e, meio and (ang0 - meio + 2 * meio * (i - 0.5) / N) or (2 * math.pi * (i - 0.5) / N), em}
	end
	if az then                                                              -- correntes que surfam logo atras da crista, na mesma frente
		for i = 1, math.max(2, math.floor(5 * ESCALA + 0.5)) do
			local k = 2 * math.random() - 1; local vai = (i % 2 == 0 and 1 or -1) * (meio and 0.55 or 0.9)
			corrente(function(tt, u)
				local rr = math.max(0.8, (0.8 + (R - 0.8) * (1 - (1 - u) * (1 - u))) - 1.2)
				local an = meio and ang0 + meio * math.clamp(k + vai * u, -0.95, 0.95) or k * math.pi + vai * u
				return c0 + Vector3.new(math.cos(an) * rr, 0.3 + hMax * math.sin(math.pi * math.min(1, u * 1.05)) * (0.75 + 0.35 * math.sin(tt * 9 + i)), math.sin(an) * rr)
			end, dur * 0.95, 0.9)
		end
	end
	local t = 0
	local con; con = RS.RenderStepped:Connect(function(dt)
		t += dt; local u = math.min(1, t / dur)
		local r = 0.8 + (R - 0.8) * (1 - (1 - u) * (1 - u))                         -- mesma frente que o servidor usa
		local sobe = math.sin(math.pi * math.min(1, u * 1.1)) ^ 0.7 * (1 - 0.3 * u)   -- sobe rapido, desaba no fim
		local h = math.max(0.05, hMax * sobe)
		local arco = (meio and 2 * meio or 2 * math.pi) * r / N * 1.14; local esp = 0.6 + 0.7 * (1 - u)
		local inc = math.rad(18 + 32 * u)                                            -- a crista tomba para a frente
		local fade = u > 0.7 and (u - 0.7) / 0.3 or 0
		for _, sg in ipairs(segs) do
			local dir = Vector3.new(math.cos(sg[3]), 0, math.sin(sg[3])); local base = c0 + dir * r - Vector3.new(0, 0.35, 0)
			local cf = CFrame.lookAt(base, base + dir) * CFrame.Angles(-inc, 0, 0)
			sg[1].Size = Vector3.new(arco, h, esp); sg[1].CFrame = cf * CFrame.new(0, h / 2, 0)
			sg[1].Transparency = transpA + (1 - transpA) * fade
			sg[2].Size = Vector3.new(arco * 1.02, 0.12 + 0.14 * (1 - u), esp * 0.55); sg[2].CFrame = cf * CFrame.new(0, h, -esp * 0.2)   -- r2: espuma fina so na crista
			sg[2].Transparency = transpE + (1 - transpE) * fade
			if sg[4] then sg[4].Enabled = u < 0.65 end
		end
		if u >= 1 then
			con:Disconnect()
			for _, sg in ipairs(segs) do sg[1]:Destroy(); sg[2]:Destroy() end
		end
	end)
end
local function lamaBaixa(pos, n, forca)                                              -- po/lama baixa (pouso em terra)
	if not perto(pos) then return end
	local a = Instance.new("Attachment"); a.WorldPosition = pos; a.Parent = workspace.Terrain
	local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(Color3.fromRGB(120, 104, 78))
	e.LightEmission = 0; e.Transparency = NumberSequence.new(0.4, 1); e.Size = NumberSequence.new(1.5 * forca, 4 * forca); e.Lifetime = NumberRange.new(0.6, 1.0)
	e.Speed = NumberRange.new(5 * forca, 10 * forca); e.SpreadAngle = Vector2.new(80, 10); e.Rotation = NumberRange.new(0, 360)
	e.Acceleration = Vector3.new(0, -4, 0); e.Drag = 3; e.Enabled = false; e.Parent = a
	e:Emit(math.floor(n * ESCALA)); Debris:AddItem(a, 1.3)
end

-- ---------------------------------------------------------------- EMBOSCADA (sem giro, 20/11)
-- antes: agua escurece em volta e poucas bolhas sobem (silencioso); saida: a agua EXPLODE (respingo alto + onda pequena);
-- no ar: agua escorrendo do corpo; pouso: na agua respingo + onda, em terra lama baixa. Nada brilha.
local function discoEscuro(pos, raio, dur)
	if not perto(pos) then return end
	local p = Instance.new("Part"); p.Name = "FX_AguaEscura"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
	p.CastShadow = false; p.Shape = Enum.PartType.Cylinder; p.Material = Enum.Material.SmoothPlastic; p.Color = Color3.fromRGB(18, 26, 18)
	p.Transparency = 1; p.Size = Vector3.new(0.05, raio * 2, raio * 2); p.CFrame = CFrame.new(pos + Vector3.new(0, 0.04, 0)) * CFrame.Angles(0, 0, math.rad(90)); p.Parent = pasta
	TS:Create(p, TweenInfo.new(dur * 0.4), {Transparency = 0.55}):Play()
	task.delay(dur * 0.5, function() if p.Parent then TS:Create(p, TweenInfo.new(dur * 0.5), {Transparency = 1}):Play() end end)
	Debris:AddItem(p, dur + 0.1)
end
local escorreFX = {}
local function escorrer(on)                                                          -- agua escorrendo do corpo no ar
	for _, o in ipairs(escorreFX) do if o.Parent then o.Enabled = false; Debris:AddItem(o, 1.2) end end
	escorreFX = {}
	if not on then return end
	local az = lend()
	if az then                                                              -- duas correntes acompanham o corpo no salto
		for i, n in ipairs({"Coluna2", "Pelve"}) do local b = osso(n); if b then
			redemoinho(function() return b.TransformedWorldCFrame.Position - Vector3.yAxis end, 2, 4.2, 3.2, 3.4, 0.7, 0.8, i == 1 and 1 or -1)
		end end
	end
	for _, n in ipairs({"Coluna1", "Coluna2", "Pelve", "Cauda3", "Pescoco", "Cabeca"}) do
		local b = osso(n); if b then
			local e = Instance.new("ParticleEmitter"); e.Name = "FX_Escorre"; e.Texture = "rbxasset://textures/particles/smoke_main.dds"
			e.Color = az and ColorSequence.new(AZ.crista, AZ.agua) or ColorSequence.new(Color3.fromRGB(196, 210, 200)); e.LightEmission = az and 0.45 or 0; e.LightInfluence = az and 0.3 or 1; e.Transparency = NumberSequence.new(0.3, 1)
			e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0.15)})
			e.Lifetime = NumberRange.new(0.4, 0.7); e.Rate = 30 * ESCALA; e.Speed = NumberRange.new(1, 3); e.SpreadAngle = Vector2.new(180, 180)
			e.Acceleration = Vector3.new(0, -60, 0); e.Drag = 1; e.Parent = b; table.insert(escorreFX, e)
		end
	end
end
croc:GetAttributeChangedSignal("NoAr"):Connect(function() escorrer(croc:GetAttribute("NoAr") == true) end)
local function embAntes(pos)
	discoEscuro(pos, 10, 1.0)
	for k = 1, math.floor(6 * ESCALA) do task.delay(k * 0.06, function() bolha(pos + Vector3.new(math.random() * 6 - 3, -3 - math.random() * 2, math.random() * 6 - 3), pos.Y) end) end
end
local function embSaida(pos, look, naAgua)
	if not naAgua then return end
	local az = lend()
	respingo(pos, 60, 1.8, nil, az); onda3D(pos, 7, 0.8, true, nil, nil, az)
	if az then redemoinho(pos, 5, 2, 5.5, 8, 0.75, 1.1, 0.8); clarao(pos + Vector3.yAxis * 3, 26, 2.5, 0.7) end
end
local function embPouso(pos, raio, naAgua)
	if lend() then                                                          -- 18/12: queda em agua azul (tambem em terra, no tamanho de sempre)
		respingo(pos, naAgua and 44 or 26, naAgua and 1.6 or 1.1, nil, true); onda3D(pos, naAgua and 6 or 3.5, naAgua and 0.6 or 0.45, naAgua, nil, nil, true)
		redemoinho(pos, 4, 2, naAgua and 6 or 4, naAgua and 4 or 2.5, 0.6, 0.9, 0.6); clarao(pos + Vector3.yAxis * 2, 20, 2, 0.5)
	elseif naAgua then respingo(pos, 44, 1.6); onda3D(pos, 6, 0.6, true)
	else lamaBaixa(pos, 22, 1.0); onda3D(pos, 3.5, 0.45, false) end
end

-- ---------------------------------------------------------------- Cauda de Mare e Escamas Grossas
-- cauda: durante a varrida a ponta da cauda levanta agua (ou lama) de verdade; no impacto o servidor manda a ONDA REAL
-- (mesmo raio/duracao do dano): onda 3D + respingo alto no centro. Escamas: borrifo curto de agua no ponto do golpe.
local caudaCon
croc:GetAttributeChangedSignal("CaudaVarre"):Connect(function()
	local modo = croc:GetAttribute("CaudaVarre")
	if caudaCon then caudaCon:Disconnect(); caudaCon = nil end
	if not modo then return end
	local nivel = croc:GetAttribute("Nivel") or 0; local acc = 0
	local az = lend()
	if az then                                                              -- correntes presas a cauda, do comeco ao fim da varrida
		for i, n in ipairs(CELULAR and {"Cauda8", "Cauda5"} or {"Cauda8", "Cauda7", "Cauda5", "Cauda3"}) do local b = osso(n); if b then
			corrente(function(tt) return b.TransformedWorldCFrame.Position + Vector3.new(0, 0.4 + 0.9 * math.sin(tt * 12 + i * 1.7), 0) end, 1.0, i == 1 and 1.3 or 0.9)
		end end
	end
	caudaCon = RS.Heartbeat:Connect(function(dt)
		acc += dt; if acc < 0.07 / ESCALA then return end; acc = 0
		local b = osso("Cauda8"); if not b then return end
		local p = b.TransformedWorldCFrame.Position
		if modo == "agua" or az then respingo(Vector3.new(p.X, nivel, p.Z), 5, 0.7, nil, az)
		else respingo(Vector3.new(p.X, nivel, p.Z), 3, 0.5, Color3.fromRGB(120, 100, 72)) end
	end)
end)
local function ondaCauda(pos, raio, dur, naAgua, dirS, meio)
	local az = lend()
	onda3D(pos, raio, dur, naAgua, dirS, meio, az)
	if az then
		respingo(pos, naAgua and 70 or 34, naAgua and 2.3 or 1.3, nil, true); redemoinho(pos, 4, 1.5, 5, naAgua and 6 or 3.5, 0.7, 1, 0.7)
		clarao(pos + Vector3.yAxis * 3, 28, 2.5, dur)
	elseif naAgua then respingo(pos, 70, 2.3) else respingo(pos, 18, 0.9, Color3.fromRGB(110, 90, 64)); lamaBaixa(pos, 10, 0.7) end
end
local function escamasPulso(pos)
	if not perto(pos) then return end
	respingo(pos, 18, 0.8)                                                           -- borrifo da couraca molhada
end

-- 18/12: Agarrao da lendaria - os dentes fecham e a agua azul espirra e gira em volta da boca (segue a cabeca). Nas outras, nada.
local function agarraoPega(p)
	if not lend() or not perto(p) then return end
	local sup = croc:GetAttribute("EstadoChao") == "agua" and croc:GetAttribute("Superficie")
	if sup and p.Y < sup + 0.8 and sup - p.Y < 6 then p = Vector3.new(p.X, sup + 0.8, p.Z) end   -- boca dentro da agua: aparece na superficie
	respingo(p, 26, 1, nil, true); clarao(p, 14, 2, 0.45)
	local cab = osso("Cabeca"); local rel = cab and cab.TransformedWorldCFrame:PointToObjectSpace(p)
	redemoinho(function() return (cab and cab.Parent and cab.TransformedWorldCFrame:PointToWorldSpace(rel) or p) - Vector3.yAxis * 0.8 end, 4, 1.6, 3.2, 2.4, 0.8, 0.6, 1.1)
end
-- 18/12: emergir da Submersao - anel de agua azul na superficie. O mergulho segue discreto; a saida pela Emboscada (NoAr) ja tem a explosao.
local estava = croc:GetAttribute("Submerso") == true
_liga(croc:GetAttributeChangedSignal("Submerso"), function()
	local agora = croc:GetAttribute("Submerso") == true; local saiu = estava and not agora; estava = agora
	if not saiu then return end
	task.wait(0.1)                                                          -- a Emboscada desliga o Submerso um instante antes de trocar o poder
	local pa = croc:GetAttribute("PoderAtivo"); if pa and pa ~= "Submersao" then return end
	if croc:GetAttribute("Submerso") or not lend() or croc:GetAttribute("NoAr") or croc:GetAttribute("Incapacitado") or croc:GetAttribute("RefugioDesde") then return end
	local pv = croc:GetPivot(); local pos = Vector3.new(pv.X, croc:GetAttribute("Superficie") or pv.Y, pv.Z) + pv.LookVector * Vector3.new(6, 0, 6)
	if not perto(pos) then return end
	for k = 0, 1 do task.delay(k * 0.2, anel, pos, 3 + k, 13 + 3 * k, 1.3, 0.1 + 0.2 * k, 9 - 3 * k, true) end
	redemoinho(pos, 5, 5, 9, 2.2, 1.1, 0.9, 0.5); respingo(pos, 24, 1, nil, true); clarao(pos + Vector3.yAxis * 2, 22, 1.8, 0.9)
end)

ev.OnClientEvent:Connect(function(tipo, a, b, c, d, e, f)
	if tipo == "ondulacao" then ondulacao(a, b)
	elseif tipo == "recusa" then recusa(a, b)
	elseif tipo == "giro_antes" then embAntes(a)
	elseif tipo == "emb_saida" then embSaida(a, b, c)
	elseif tipo == "giro_pouso" then embPouso(a, b, c)
	elseif tipo == "onda" then ondaCauda(a, b, c, d, e, f)
	elseif tipo == "escamas_pulso" then escamasPulso(a)
	elseif tipo == "agarrao_pega" then agarraoPega(a)   -- 18/12
	elseif tipo == "camuflagem" then camuflagem(a)   -- 12/12
	elseif tipo == "limpar" then pasta:ClearAllChildren()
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
if T and evTeste then
	local function teste(m) if m.Name == "Crocodilo_Primordial" then ligarSe_(m, evTeste) end end
	for _, m in ipairs(T:GetChildren()) do teste(m) end
	T.ChildAdded:Connect(teste)
end
local function doMapa(m)
	local ev = m.Parent and m.Parent:WaitForChild("Crocodilo_FX", 30)
	if ev and m.Parent then ligarSe_(m, ev) end
end
for _, m in ipairs(CS_:GetTagged("CrocodiloPrimordial")) do task.spawn(doMapa, m) end
CS_:GetInstanceAddedSignal("CrocodiloPrimordial"):Connect(function(m) task.spawn(doMapa, m) end)
