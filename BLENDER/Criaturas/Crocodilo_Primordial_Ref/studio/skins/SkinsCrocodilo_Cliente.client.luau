-- SkinsCrocodilo_Cliente (StarterPlayerScripts) — 17/12/2026 lote "Skins do Crocodilo" [PROVISORIO]
-- Painel "Aparencias do Crocodilo": abre pela banca (RemoteEvent Abrir). Cada cartao: cores, nome, texto e um botao
-- (Missao n/alvo, Em breve, Usar ou Em uso; no place de teste, Liberar (teste)). 20/12: aparencias por missao.
-- Quem diz o que esta liberado e o servidor. Tudo e pedido ao servidor (RemoteFunction Pedido); o cliente so mostra.
-- RETORNO: apagar este script.

local RS = game:GetService("ReplicatedStorage")
local eu = game:GetService("Players").LocalPlayer
local pasta = RS:WaitForChild("SkinsCrocodilo")
local CFG = require(pasta:WaitForChild("Config"))
local Pedido, Abrir = pasta:WaitForChild("Pedido"), pasta:WaitForChild("Abrir")

local FUNDO, CARTAO, TEXTO, APAGADO = Color3.fromRGB(24, 22, 16), Color3.fromRGB(40, 36, 26), Color3.fromRGB(240, 228, 196), Color3.fromRGB(150, 140, 118)
local VERDE, OURO = Color3.fromRGB(62, 96, 52), Color3.fromRGB(150, 116, 52)
local OURO_CLARO = Color3.fromRGB(214, 178, 96)

local LARG = 42 + #CFG.skins * 148                          -- 18/12: cada cartao com ~138 px
local AZUL = Color3.fromRGB(90, 190, 255)
local gui = Instance.new("ScreenGui"); gui.Name = "SkinsCrocodilo"; gui.ResetOnSpawn = false; gui.Enabled = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = eu:WaitForChild("PlayerGui")

-- 17/12: embaixo e no maximo 70% da altura (no celular o crocodilo continua visivel em cima e o X nao fica sob a barra do Roblox)
local painel = Instance.new("Frame"); painel.Name = "Painel"; painel.AnchorPoint = Vector2.new(0.5, 1)
painel.Position = UDim2.new(0.5, 0, 1, -8); painel.Size = UDim2.new(0, LARG, 0, 330); painel.BackgroundColor3 = FUNDO
painel.BackgroundTransparency = 0.08; painel.Parent = gui
Instance.new("UICorner", painel).CornerRadius = UDim.new(0, 12)
local escala = Instance.new("UIScale", painel)
local function ajustar()                                       -- cabe no celular (tela pequena)
	local v = workspace.CurrentCamera.ViewportSize
	escala.Scale = math.min(1, (v.X - 24) / LARG, (v.Y * 0.7) / 330)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar); ajustar()

local titulo = Instance.new("TextLabel"); titulo.Size = UDim2.new(1, -60, 0, 40); titulo.Position = UDim2.new(0, 18, 0, 8)
titulo.BackgroundTransparency = 1; titulo.Text = "Aparências do Crocodilo"; titulo.TextColor3 = TEXTO; titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 22; titulo.TextXAlignment = Enum.TextXAlignment.Left; titulo.Parent = painel

local fechar = Instance.new("TextButton"); fechar.Name = "Fechar"; fechar.AnchorPoint = Vector2.new(1, 0); fechar.Position = UDim2.new(1, -10, 0, 10)
fechar.Size = UDim2.new(0, 36, 0, 36); fechar.BackgroundColor3 = CARTAO; fechar.Text = "X"; fechar.TextColor3 = TEXTO
fechar.Font = Enum.Font.GothamBold; fechar.TextSize = 18; fechar.Parent = painel
Instance.new("UICorner", fechar).CornerRadius = UDim.new(1, 0)

local aviso = Instance.new("TextLabel"); aviso.Name = "Aviso"; aviso.AnchorPoint = Vector2.new(0.5, 1); aviso.Position = UDim2.new(0.5, 0, 1, -10)
aviso.Size = UDim2.new(1, -36, 0, 22); aviso.BackgroundTransparency = 1; aviso.TextColor3 = APAGADO; aviso.Font = Enum.Font.Gotham
aviso.TextSize = 15; aviso.Text = "Só aparência: não muda vida, dano nem velocidade."; aviso.Parent = painel

local grade = Instance.new("Frame"); grade.BackgroundTransparency = 1; grade.Position = UDim2.new(0, 16, 0, 56)
grade.Size = UDim2.new(1, -32, 0, 236); grade.Parent = painel
local ll = Instance.new("UIListLayout", grade); ll.FillDirection = Enum.FillDirection.Horizontal; ll.Padding = UDim.new(0, 10)
ll.SortOrder = Enum.SortOrder.LayoutOrder

local cartoes, ocupado = {}, false
local estadoAtual = {posse = {base = true}, uso = "base"}

local function botaoDe(c, s)
	local tem, uso = estadoAtual.posse[s.id], estadoAtual.uso == s.id
	if uso then c.botao.Text = "Em uso"; c.botao.BackgroundColor3 = CARTAO; c.botao.TextColor3 = APAGADO; c.borda.Enabled = true
	elseif tem then c.botao.Text = "Usar"; c.botao.BackgroundColor3 = VERDE; c.botao.TextColor3 = TEXTO; c.borda.Enabled = false
	elseif estadoAtual.compra == "teste" then c.botao.Text = "Liberar (teste)"; c.botao.BackgroundColor3 = OURO; c.botao.TextColor3 = TEXTO; c.borda.Enabled = false
	else local p = (estadoAtual.progresso or {})[s.id]; c.botao.Text = p and p.feito and string.format("Missão %d/%d", p.feito, p.alvo) or "Em breve"
		c.botao.BackgroundColor3 = CARTAO; c.botao.TextColor3 = OURO_CLARO; c.borda.Enabled = false end
	-- 20/12: sem a aparencia, o texto do cartao vira a missao que a libera
	local p = not tem and (estadoAtual.progresso or {})[s.id]; c.desc.Text = p and p.feito and string.format("%s (%d/%d).", p.texto, p.feito, p.alvo) or s.desc
end
local function redesenhar() for i, s in ipairs(CFG.skins) do botaoDe(cartoes[i], s) end end

local ultAuto = -9                                           -- 22/12: hora do ultimo pedido automatico de estado
local function pedir(acao, id)
	if ocupado then return end; ocupado = true
	local ok, r = pcall(function() return Pedido:InvokeServer(acao, id) end)
	ocupado = false
	if ok and typeof(r) == "table" then
		estadoAtual = r; redesenhar()
		if r.msg then aviso.Text = r.msg; aviso.TextColor3 = r.ok and TEXTO or Color3.fromRGB(230, 150, 120) end
	end
end

for i, s in ipairs(CFG.skins) do
	local c = Instance.new("Frame"); c.Name = "Cartao_" .. s.id; c.LayoutOrder = i; c.Size = UDim2.new(1 / #CFG.skins, -8, 1, 0)
	c.BackgroundColor3 = CARTAO; c.Parent = grade
	Instance.new("UICorner", c).CornerRadius = UDim.new(0, 10)
	local borda = Instance.new("UIStroke", c); borda.Color = Color3.fromRGB(200, 170, 100); borda.Thickness = 2; borda.Enabled = false
	-- amostra: as duas cores da aparencia em faixas, como couro
	local am = Instance.new("Frame"); am.Size = UDim2.new(1, -16, 0, 92); am.Position = UDim2.new(0, 8, 0, 8); am.BackgroundColor3 = s.cores[1]
	am.ClipsDescendants = true; am.Parent = c
	Instance.new("UICorner", am).CornerRadius = UDim.new(0, 8)
	for k = 0, 3 do
		local f = Instance.new("Frame"); f.BorderSizePixel = 0; f.BackgroundColor3 = s.cores[2]; f.Size = UDim2.new(1.4, 0, 0, 7)
		f.Position = UDim2.new(-0.2, 0, 0, 14 + k * 22); f.Rotation = -12; f.Parent = am
	end
	if s.lendaria then                                          -- 18/12: destaque da lendaria
		c.BackgroundColor3 = Color3.fromRGB(22, 34, 48)
		local g = Instance.new("UIStroke", am); g.Color = AZUL; g.Thickness = 1.5
		local l = Instance.new("TextLabel"); l.AnchorPoint = Vector2.new(0.5, 1); l.Position = UDim2.new(0.5, 0, 1, -6); l.Size = UDim2.new(0, 92, 0, 20)
		l.BackgroundColor3 = Color3.fromRGB(10, 22, 36); l.Text = "LENDÁRIA"; l.TextColor3 = AZUL; l.Font = Enum.Font.GothamBold; l.TextSize = 13; l.Parent = am
		Instance.new("UICorner", l).CornerRadius = UDim.new(0, 6)
	end
	local nome = Instance.new("TextLabel"); nome.Size = UDim2.new(1, -12, 0, 24); nome.Position = UDim2.new(0, 6, 0, 106)
	nome.BackgroundTransparency = 1; nome.Text = s.nome; nome.TextColor3 = s.lendaria and AZUL or TEXTO; nome.Font = Enum.Font.GothamBold; nome.TextSize = 15; nome.Parent = c
	local d = Instance.new("TextLabel"); d.Size = UDim2.new(1, -14, 0, 52); d.Position = UDim2.new(0, 7, 0, 130); d.BackgroundTransparency = 1
	d.Text = s.desc; d.TextWrapped = true; d.TextColor3 = APAGADO; d.Font = Enum.Font.Gotham; d.TextSize = 13
	d.TextYAlignment = Enum.TextYAlignment.Top; d.Parent = c
	local b = Instance.new("TextButton"); b.Name = "Botao"; b.AnchorPoint = Vector2.new(0.5, 1); b.Position = UDim2.new(0.5, 0, 1, -8)
	b.Size = UDim2.new(1, -16, 0, 38); b.Font = Enum.Font.GothamBold; b.TextSize = 16; b.AutoButtonColor = true; b.Parent = c
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	b.Activated:Connect(function()
		if estadoAtual.uso == s.id then return end
		local falta = 0.3 - (os.clock() - ultAuto); if falta > 0 then task.wait(falta) end   -- 22/12: o servidor recusa 2 pedidos em 0,25 s
		pedir(estadoAtual.posse[s.id] and "usar" or "comprar", s.id)
	end)
	cartoes[i] = {botao = b, borda = borda, desc = d}
end
redesenhar()

fechar.Activated:Connect(function() gui.Enabled = false end)
Abrir.OnClientEvent:Connect(function()
	aviso.Text = "Só aparência: não muda vida, dano nem velocidade."; aviso.TextColor3 = APAGADO
	gui.Enabled = true; pedir("estado")
end)
-- 22/12 lote "Acertos do Crocodilo": com a bancada aberta o progresso das missoes se atualiza sozinho (antes so ao reabrir).
task.spawn(function()
	while true do task.wait(2); if gui.Enabled and not ocupado then ultAuto = os.clock(); pedir("estado") end end
end)
-- 18/12: aquecimento. Na 1a troca o corpo ficava branco ~0,8 s (o Roblox so monta a textura quando ela aparece numa peca).
-- Perto da banca (60 studs), amostras minusculas do corpo com cada aparencia ficam dentro do balcao; longe, sao apagadas.
task.spawn(function()
	local apar, amostras = pasta:WaitForChild("Aparencias"), nil
	while true do
		task.wait(1)
		local cam = workspace.CurrentCamera
		local banca = workspace:FindFirstChild("Banca_AparenciasCrocodilo"); local pp = banca and banca.PrimaryPart   -- 18/12: o lugar real da banca
		local b = pp and pp.Position
		local perto = cam and b and (Vector3.new(cam.CFrame.X, 0, cam.CFrame.Z) - Vector3.new(b.X, 0, b.Z)).Magnitude < 60
		if perto and not amostras then
			local corpo = pasta:FindFirstChild("CorpoAmostra")
			if corpo then
				amostras = Instance.new("Folder"); amostras.Name = "AmostrasAparencias"
				for i, sa in ipairs(apar:GetChildren()) do
					local p = corpo:Clone(); p:ClearAllChildren(); p.Name = "Amostra_" .. sa.Name; p.Anchored = true; p.Transparency = 0
					p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Size = corpo.Size * 0.02
					p.CFrame = pp.CFrame * CFrame.new(-2 + i * 0.6, -1, 0); sa:Clone().Parent = p; p.Parent = amostras
				end
				amostras.Parent = workspace
			end
		elseif amostras and not perto then amostras:Destroy(); amostras = nil end
	end
end)
-- fecha sozinho se o jogador se afastar da banca
task.spawn(function()
	while true do
		task.wait(0.5)
		if gui.Enabled then
			local b = workspace:FindFirstChild("Banca_AparenciasCrocodilo"); local hrp = eu.Character and eu.Character:FindFirstChild("HumanoidRootPart")
			if not (b and b.PrimaryPart and hrp) or (hrp.Position - b.PrimaryPart.Position).Magnitude > CFG.banca.dist + 8 then gui.Enabled = false end
		end
	end
end)
