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
local veu = Instance.new("Frame"); veu.Name = "Veu"; veu.Size = UDim2.fromScale(1, 1); veu.BackgroundColor3 = Color3.fromRGB(8, 14, 12)
veu.BackgroundTransparency = 1; veu.BorderSizePixel = 0; veu.ZIndex = 50; veu.Parent = gui

-- botao da pedra: pedra cinza com anel verde-agua (sem texto); escurece e mostra a volta enquanto recarrega
local b = Instance.new("ImageButton"); b.Name = "Pedra"; b.AnchorPoint = Vector2.new(0, 0); b.Position = UDim2.new(0, 18, 0, 118)
b.Size = UDim2.fromOffset(54, 54); b.BackgroundColor3 = Color3.fromRGB(96, 102, 96); b.AutoButtonColor = true; b.Visible = false; b.Parent = gui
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
ovo.BackgroundColor3 = Color3.fromRGB(226, 218, 198); ovo.Visible = false; ovo.Parent = gui
Instance.new("UICorner", ovo).CornerRadius = UDim.new(0.5, 0)
local so = Instance.new("UIStroke"); so.Color = Color3.fromRGB(130, 225, 190); so.Thickness = 2; so.Parent = ovo
local go = Instance.new("UIGradient"); go.Color = ColorSequence.new(Color3.fromRGB(240, 234, 220), Color3.fromRGB(176, 166, 146)); go.Rotation = 70; go.Parent = ovo
for i, p in ipairs({{0.3, 0.3}, {0.62, 0.48}, {0.4, 0.7}}) do
	local pt = Instance.new("Frame"); pt.Size = UDim2.fromOffset(5, 5); pt.Position = UDim2.fromScale(p[1], p[2]); pt.BackgroundColor3 = Color3.fromRGB(96, 88, 80)
	pt.BorderSizePixel = 0; pt.Parent = ovo; Instance.new("UICorner", pt).CornerRadius = UDim.new(0.5, 0)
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
		local falta = (eu:GetAttribute("PedraRecargaAte") or 0) - workspace:GetServerTimeNow()
		sombra.Visible = falta > 0; seg.Text = falta > 0 and tostring(math.ceil(falta)) or ""
		task.wait(0.25)
	end
end)
