-- LoboRefugio_Cliente (LocalScript em StarterPlayerScripts) — 14/12/2026 lote "Refugio com portal" [PROVISORIO]
-- Tela escurece rapido ao passar pelo portal; botao redondo da Pedra de chamado (so aparece com a pedra; o servidor valida tudo).
local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local eu = Players.LocalPlayer
local RE = Rep:WaitForChild("LoboRefugio", 60)
if not RE then return end
shared.LoboRefugioLog = shared.LoboRefugioLog or {}

local gui = Instance.new("ScreenGui"); gui.Name = "LoboRefugioGui"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 40
gui.Parent = eu:WaitForChild("PlayerGui")
local guiB = Instance.new("ScreenGui"); guiB.Name = "LoboRefugioBotoes"; guiB.ResetOnSpawn = false; guiB.IgnoreGuiInset = true; guiB.DisplayOrder = 3   -- 18/12: pedra e ovos por baixo do menu da pata (4)
guiB.Parent = gui.Parent
local veu = Instance.new("Frame"); veu.Name = "Veu"; veu.Size = UDim2.fromScale(1, 1); veu.BackgroundColor3 = Color3.fromRGB(8, 14, 12)
veu.BackgroundTransparency = 1; veu.BorderSizePixel = 0; veu.ZIndex = 50; veu.Parent = gui

-- botao da pedra: pedra cinza com anel verde-agua (sem texto); escurece e mostra a volta enquanto recarrega
local b = Instance.new("ImageButton"); b.Name = "Pedra"; b.AnchorPoint = Vector2.new(0, 0); b.Position = UDim2.new(0, 18, 0, 118)
b.Size = UDim2.fromOffset(54, 54); b.BackgroundColor3 = Color3.fromRGB(96, 102, 96); b.AutoButtonColor = true; b.Visible = false; b.Parent = guiB
Instance.new("UICorner", b).CornerRadius = UDim.new(0.5, 0)
local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(130, 225, 190); st.Thickness = 2.5; st.Parent = b
local g = Instance.new("UIGradient"); g.Color = ColorSequence.new(Color3.fromRGB(150, 156, 148), Color3.fromRGB(70, 76, 72)); g.Rotation = 60; g.Parent = b
local runa = Instance.new("Frame"); runa.AnchorPoint = Vector2.new(0.5, 0.5); runa.Position = UDim2.fromScale(0.5, 0.5); runa.Size = UDim2.fromScale(0.42, 0.42)
runa.BackgroundTransparency = 1; runa.Parent = b
Instance.new("UICorner", runa).CornerRadius = UDim.new(0.5, 0)
local st2 = Instance.new("UIStroke"); st2.Color = Color3.fromRGB(150, 240, 205); st2.Thickness = 2; st2.Parent = runa
local sombra = Instance.new("Frame"); sombra.Size = UDim2.fromScale(1, 1); sombra.BackgroundColor3 = Color3.new(0, 0, 0); sombra.BackgroundTransparency = 0.45
sombra.Visible = false; sombra.ZIndex = 3; sombra.Parent = b
Instance.new("UICorner", sombra).CornerRadius = UDim.new(0.5, 0)
local seg = Instance.new("TextLabel"); seg.Size = UDim2.fromScale(1, 1); seg.BackgroundTransparency = 1; seg.TextColor3 = Color3.new(1, 1, 1)
seg.Font = Enum.Font.GothamBold; seg.TextScaled = true; seg.ZIndex = 4; seg.Text = ""; seg.Parent = sombra
local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0.3, 0); pad.PaddingBottom = UDim.new(0.3, 0); pad.Parent = seg

-- 14/12 rpg_roblox: ovo que o jogador carrega (pegou no ninho selvagem, ainda nao colocou no ninho do Refugio); so mostra, sem texto
local ovo = Instance.new("Frame"); ovo.Name = "OvoCarregado"; ovo.Position = UDim2.new(0, 31, 0, 182); ovo.Size = UDim2.fromOffset(28, 36)
ovo.BackgroundColor3 = Color3.fromRGB(226, 218, 198); ovo.Visible = false; ovo.Parent = guiB
Instance.new("UICorner", ovo).CornerRadius = UDim.new(0.5, 0)
local so = Instance.new("UIStroke"); so.Color = Color3.fromRGB(130, 225, 190); so.Thickness = 2; so.Parent = ovo
local go = Instance.new("UIGradient"); go.Color = ColorSequence.new(Color3.fromRGB(240, 234, 220), Color3.fromRGB(176, 166, 146)); go.Rotation = 70; go.Parent = ovo
for i, p in ipairs({{0.3, 0.3}, {0.62, 0.48}, {0.4, 0.7}}) do
	local pt = Instance.new("Frame"); pt.Size = UDim2.fromOffset(5, 5); pt.Position = UDim2.fromScale(p[1], p[2]); pt.BackgroundColor3 = Color3.fromRGB(96, 88, 80)
	pt.BorderSizePixel = 0; pt.Parent = ovo; Instance.new("UICorner", pt).CornerRadius = UDim.new(0.5, 0)
end

-- 15/12 lote 2: ovo guardado (regiao trancada): ovo escuro com cadeado; aviso curto no alto (some sozinho)
local guard = ovo:Clone(); guard.Name = "OvoGuardado"; guard.BackgroundColor3 = Color3.fromRGB(120, 116, 106); guard.Parent = guiB
guard:FindFirstChildOfClass("UIStroke").Color = Color3.fromRGB(150, 150, 150)
local cad = Instance.new("Frame"); cad.Name = "Cadeado"; cad.AnchorPoint = Vector2.new(0.5, 0.5); cad.Position = UDim2.fromScale(0.78, 0.82); cad.Size = UDim2.fromOffset(13, 11)
cad.BackgroundColor3 = Color3.fromRGB(214, 178, 96); cad.BorderSizePixel = 0; cad.ZIndex = 3; cad.Parent = guard
Instance.new("UICorner", cad).CornerRadius = UDim.new(0, 2)
local arc = Instance.new("Frame"); arc.AnchorPoint = Vector2.new(0.5, 1); arc.Position = UDim2.fromScale(0.5, 0.1); arc.Size = UDim2.fromOffset(8, 7); arc.BackgroundTransparency = 1; arc.ZIndex = 3; arc.Parent = cad
Instance.new("UICorner", arc).CornerRadius = UDim.new(0.5, 0)
local sa = Instance.new("UIStroke"); sa.Color = Color3.fromRGB(214, 178, 96); sa.Thickness = 2; sa.Parent = arc
local nG = Instance.new("TextLabel"); nG.Name = "N"; nG.BackgroundTransparency = 1; nG.Position = UDim2.new(1, 2, 0, -4); nG.Size = UDim2.fromOffset(18, 16)
nG.Font = Enum.Font.GothamBold; nG.TextScaled = true; nG.TextColor3 = Color3.new(1, 1, 1); nG.TextStrokeTransparency = 0.4; nG.Text = ""; nG.Parent = guard
local aviso = Instance.new("TextLabel"); aviso.Name = "Aviso"; aviso.AnchorPoint = Vector2.new(0.5, 0); aviso.Position = UDim2.new(0.5, 0, 0, 64)
aviso.Size = UDim2.fromOffset(420, 30); aviso.BackgroundColor3 = Color3.fromRGB(14, 26, 20); aviso.BackgroundTransparency = 1; aviso.TextTransparency = 1
aviso.Font = Enum.Font.GothamMedium; aviso.TextScaled = true; aviso.TextColor3 = Color3.fromRGB(226, 240, 228); aviso.Text = ""; aviso.Parent = gui
Instance.new("UICorner", aviso).CornerRadius = UDim.new(0, 10)
local ap = Instance.new("UIPadding"); ap.PaddingTop = UDim.new(0, 5); ap.PaddingBottom = UDim.new(0, 5); ap.PaddingLeft = UDim.new(0, 12); ap.PaddingRight = UDim.new(0, 12); ap.Parent = aviso
local avisoN = 0
local function mostrarAviso(txt)
	avisoN += 1; local n = avisoN
	aviso.Text = txt
	TS:Create(aviso, TweenInfo.new(0.25), {BackgroundTransparency = 0.35, TextTransparency = 0}):Play()
	task.delay(3.2, function() if avisoN == n then TS:Create(aviso, TweenInfo.new(0.6), {BackgroundTransparency = 1, TextTransparency = 1}):Play() end end)
end

b.Activated:Connect(function()
	table.insert(shared.LoboRefugioLog, {t = os.clock(), acao = "pedra"})
	RE:FireServer("pedra")
end)
RE.OnClientEvent:Connect(function(tipo, por)
	table.insert(shared.LoboRefugioLog, {t = os.clock(), tipo = tipo, por = por})
	if tipo == "fade" then
		TS:Create(veu, TweenInfo.new(0.3), {BackgroundTransparency = 0}):Play()
		task.delay(0.55, function() TS:Create(veu, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play() end)
	elseif tipo == "aviso" and type(por) == "string" then mostrarAviso(por)
	elseif tipo == "recusado" and b.Visible then                           -- pedra treme de leve
		local p0 = b.Position
		for i = 1, 6 do b.Position = p0 + UDim2.fromOffset(i % 2 == 0 and 3 or -3, 0); task.wait(0.03) end
		b.Position = p0
	end
end)
task.spawn(function()
	while gui.Parent do
		b.Visible = eu:GetAttribute("PedraChamado") == true and not eu:GetAttribute("NoRefugioPessoal")
		ovo.Visible = eu:GetAttribute("OvoLoboCarregado") == true
		ovo.Position = UDim2.new(0, 31, 0, b.Visible and 182 or 124)
		local ng = eu:GetAttribute("OvosGuardados") or 0
		guard.Visible = ng > 0; nG.Text = ng > 1 and tostring(ng) or ""
		guard.Position = ovo.Position + UDim2.fromOffset(0, ovo.Visible and 46 or 0)
		local falta = (eu:GetAttribute("PedraRecargaAte") or 0) - workspace:GetServerTimeNow()
		sombra.Visible = falta > 0; seg.Text = falta > 0 and tostring(math.ceil(falta)) or ""
		task.wait(0.25)
	end
end)

-- 16/12 lote E: efeitos das armaduras (manequins e armadura vestida) por distancia da camera. [PROVISORIO: distancias]
-- Particulas e luzes longe nao aparecem na tela, mas custam no celular. Nunca religa o que o servidor desligou (atributo Ligado).
local CS = game:GetService("CollectionService")
local UIS = game:GetService("UserInputService")
local celular = UIS.TouchEnabled and not UIS.KeyboardEnabled
local LONGE_PART, LONGE_LUZ = celular and 45 or 70, celular and 30 or 45
shared.LoboRefugioLOD = {part = LONGE_PART, luz = LONGE_LUZ, ativos = 0, total = 0}
task.spawn(function()
	while gui.Parent do
		local cam = workspace.CurrentCamera; local pc = cam and cam.CFrame.Position
		local ativos, total = 0, 0
		if pc then
			for _, e in ipairs(CS:GetTagged("EfeitoArmadura")) do
				local p = e.Parent
				if p and p:IsA("BasePart") and e:IsDescendantOf(workspace) then
					total += 1
					local quer = e:GetAttribute("Ligado") ~= false
					local perto = (p.Position - pc).Magnitude < (e:IsA("Light") and LONGE_LUZ or LONGE_PART)
					local liga = quer and perto
					if e.Enabled ~= liga then e.Enabled = liga end
					if liga then ativos += 1 end
				end
			end
		end
		shared.LoboRefugioLOD.ativos, shared.LoboRefugioLOD.total = ativos, total
		task.wait(0.5)
	end
end)

-- 16/12: capuz vestido. Esconde (so na tela deste jogador) o chapeu e o cabelo de quem esta com o capuz, que atravessariam
-- a cabeca do animal, mas so depois que as malhas do capuz chegaram aqui.
local CABECA_AC = {[Enum.AccessoryType.Hat] = true, [Enum.AccessoryType.Hair] = true, [Enum.AccessoryType.Unknown] = true}
local ROSTO_AC = {[Enum.AccessoryType.Face] = true, [Enum.AccessoryType.Eyebrow] = true, [Enum.AccessoryType.Eyelash] = true}   -- 16/12 capuz novo: rosto a mostra na boca do lobo; oculos e afins ficam
local escondida = {}                                                       -- [character] = true
local CP = game:GetService("ContentProvider")
local pedindo = {}
local pronta = {}                                                          -- [character] = quando o capuz ficou pronto na tela
local ESPERA = 0.35                                                        -- folga para a malha aparecer antes de sumir a cabeca
local esperaDe = {}                                                        -- [character] = folga usada (0 com o elmo fechado)
local soChapeu = {}                                                        -- [character] = chapeu/cabelo escondidos antes do casco carregar
task.spawn(function()                                                      -- malhas das armaduras carregadas antes de alguem vestir
	local A = game:GetService("ReplicatedStorage"):FindFirstChild("LoboAncestral"); A = A and A:FindFirstChild("Armaduras")
	if not A then return end
	local ids, visto = {}, {}                                              -- 16/12: texturas novas (SurfaceAppearance) pedidas uma a uma; so a pasta deixava a peca branca por segundos
	for _, x in ipairs(A:GetDescendants()) do
		pcall(function()
			local lista = x:IsA("MeshPart") and {x.TextureID} or {}      -- 26/12: a malha em texto era pedida como imagem e falhava; ela vem com PreloadAsync({A})
			local tex = x:GetAttribute("TexIds")                           -- o cliente nao le os mapas da SurfaceAppearance: a lista vem gravada na peca
			if type(tex) == "string" then for id in tex:gmatch("[^,]+") do table.insert(lista, id) end end
			for _, id in ipairs(lista) do if id ~= "" and not visto[id] then visto[id] = true; table.insert(ids, id) end end
		end)
	end
	pcall(function() game:GetService("ContentProvider"):PreloadAsync(ids) end)
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({A}) end)
end)
local function mudar(ch, valor)
	local cab = ch:FindFirstChild("Head")
	-- 16/12 (pedido do usuario): capuz de pele com o rosto a mostra na boca do animal. Somem so chapeu e cabelo.
	-- 17/12: elmo arredondado de mascara: somem tambem a cabeca quadrada (fica dentro do casco), oculos e o resto preso nela.
	-- Ao tirar (valor 0) volta TUDO, mesmo se a armadura ja sumiu antes deste quadro (senao os oculos ficavam escondidos).
	local cobre = valor == 0
	if not cobre then
		local v = ch:FindFirstChild("ArmaduraVestida")
		if v then for _, q in ipairs(v:GetDescendants()) do if q.Name:match("_capuz_E3_mascara_placa$") then cobre = true; break end end end
	end
	if cab then cab.LocalTransparencyModifier = (valor == 1 and cobre) and 1 or 0 end
	for _, ac in ipairs(ch:GetChildren()) do
		local h = ac:IsA("Accessory") and ac:FindFirstChild("Handle")
		if h and h:IsA("BasePart") then
			local w = h:FindFirstChildWhichIsA("JointInstance")                -- tambem o que esta preso na cabeca (mecha de cabelo de outro tipo)
			if CABECA_AC[ac.AccessoryType] or ((cobre or not ROSTO_AC[ac.AccessoryType]) and w and cab and (w.Part0 == cab or w.Part1 == cab)) then h.LocalTransparencyModifier = valor end
		end
	end
end
local function cabecaDoAnimal(ch)
	local v = ch:FindFirstChild("ArmaduraVestida"); if not v then return false end
	for _, m in ipairs(v:GetChildren()) do
		if m.Name:match("_capuz$") then
			-- as pecas chegam antes das malhas: so conta quando todas as malhas do capuz ja carregaram (senao aparece sem cabeca nenhuma)
			local tem, faltou, casco, viseira = false, false, false, false
			for _, q in ipairs(m:GetChildren()) do
				if q:IsA("MeshPart") then
					local st = CP:GetAssetFetchStatus(q.MeshId)
					local pronto = st == Enum.AssetFetchStatus.Success
					if not pronto then
						if st == Enum.AssetFetchStatus.None and not pedindo[q.MeshId] then pedindo[q.MeshId] = true; task.spawn(function() pcall(CP.PreloadAsync, CP, {q}) end) end
						faltou = true
					end
					if q.Name:match("_E2_cabeca$") then tem = true; casco = pronto end
					if q.Name:match("_capuz_E3_mascara_placa$") then viseira = pronto end
				end
			end
			-- 17/12: elmo fechado: casco + viseira na tela ja cobrem a cabeca toda; nao espera pelos/espinhos (o chapeu ficava ate 1,5 s)
			if casco and viseira then return true end
			return tem and not faltou
		end
	end
	return false
end
game:GetService("RunService").Heartbeat:Connect(function()
	for ch in pairs(escondida) do if not ch.Parent then escondida[ch] = nil end end
	for ch in pairs(pronta) do if not ch.Parent then pronta[ch] = nil; esperaDe[ch] = nil end end
	for ch in pairs(soChapeu) do if not ch.Parent then soChapeu[ch] = nil end end
	for _, p in ipairs(Players:GetPlayers()) do
		local ch = p.Character
		if ch then
			local quer = ch:GetAttribute("CapuzVestido") == true and cabecaDoAnimal(ch)
			if quer and not pronta[ch] then
				pronta[ch] = os.clock()
				-- 17/12: elmo fechado (viseira _capuz_E3_mascara_placa) cobre a cabeca inteira: esconde ja no 1o quadro pronto (o chapeu piscava na folga)
				local fechado = false
				for _, q in ipairs(ch.ArmaduraVestida:GetDescendants()) do if q.Name:match("_capuz_E3_mascara_placa$") then fechado = true; break end end
				esperaDe[ch] = fechado and 0 or ESPERA
			elseif not quer then pronta[ch] = nil; esperaDe[ch] = nil end
			if quer and os.clock() - pronta[ch] >= (esperaDe[ch] or ESPERA) then mudar(ch, 1); escondida[ch] = true; soChapeu[ch] = nil   -- todo quadro: chapeu que chega depois tambem some
			elseif not quer and escondida[ch] then mudar(ch, 0); escondida[ch] = nil end
			-- 17/12 (Codex): elmo fechado com a viseira ja na tela e o casco ainda baixando: some so chapeu/cabelo (nao atravessam a viseira);
			-- a cabeca continua ate o casco aparecer (senao ficava vazio em cima)
			if not quer and not escondida[ch] then
				local vis = false
				local v = ch:GetAttribute("CapuzVestido") == true and ch:FindFirstChild("ArmaduraVestida")
				if v then for _, q in ipairs(v:GetDescendants()) do
					if q:IsA("MeshPart") and q.Name:match("_capuz_E3_mascara_placa$") then vis = CP:GetAssetFetchStatus(q.MeshId) == Enum.AssetFetchStatus.Success; break end
				end end
				if vis or soChapeu[ch] then
					for _, ac in ipairs(ch:GetChildren()) do
						local h = ac:IsA("Accessory") and CABECA_AC[ac.AccessoryType] and ac:FindFirstChild("Handle")
						if h and h:IsA("BasePart") then h.LocalTransparencyModifier = vis and 1 or 0 end
					end
					soChapeu[ch] = vis or nil
				end
			end
		end
	end
end)
