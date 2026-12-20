-- CrocodilosJogador_Cliente (StarterPlayerScripts) - 20/12/2026 lote "Crocodilo completo para o jogo".
-- Para cada crocodilo de JOGADOR no mapa (pasta com DonoUserId em Fauna_CrocodiloPrimordial) liga uma copia do script da montaria
-- (sela que acompanha os ossos, pose do cavaleiro e, so para quem monta, os botoes). O crocodilo saiu = desliga tudo e devolve o personagem.
-- Molde: ReplicatedStorage.CrocodiloMontaria.MontariaCrocodilo_Cliente (no place de teste, o de StarterPlayerScripts).
-- Botao "Chocar ovo de crocodilo" para quem esta com o ovo (OvoCrocodilo). Esconde tambem o ovo do ninho na tela de quem ja pegou o seu (atributo NinhoCrocodiloVolta do jogador). RETORNO: apagar este script.
local Players = game:GetService("Players"); local RunS = game:GetService("RunService")
local eu = Players.LocalPlayer; local ps = eu:WaitForChild("PlayerScripts"); local pg = eu:WaitForChild("PlayerGui")
local Rep = game:GetService("ReplicatedStorage")
local function molde()
	local p = Rep:FindFirstChild("CrocodiloMontaria"); local m = p and p:FindFirstChild("MontariaCrocodilo_Cliente")
	return m or game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("MontariaCrocodilo_Cliente")
end
local ligados = {}
task.spawn(function()                                           -- ovo na mao: botao no alto da tela (fica abaixo do botao do ovo de lobo)
	local RE = Rep:WaitForChild("CrocodiloOvo", 120); if not RE then return end
	local g = Instance.new("ScreenGui"); g.Name = "OvoCrocodiloGui"; g.ResetOnSpawn = false; g.Parent = pg
	local b = Instance.new("TextButton"); b.Name = "Chocar"; b.AnchorPoint = Vector2.new(0.5, 0); b.Position = UDim2.new(0.5, 0, 0, 68)
	b.Size = UDim2.fromOffset(250, 48); b.BackgroundColor3 = Color3.fromRGB(28, 30, 20); b.BackgroundTransparency = 0.2; b.Visible = false
	b.TextColor3 = Color3.fromRGB(236, 228, 204); b.Font = Enum.Font.GothamBold; b.TextSize = 17; b.Parent = g
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	local st = Instance.new("UIStroke", b); st.Color = Color3.fromRGB(150, 150, 90); st.Thickness = 1.5; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local secoAte = 0
	b.Activated:Connect(function() if eu:GetAttribute("OvoCrocodilo") then RE:FireServer("chocar") end end)
	RE.OnClientEvent:Connect(function(x) if x == "agua" then secoAte = os.clock() + 3 end end)
	while true do
		local ate, agora = eu:GetAttribute("OvoCrocodiloAte"), workspace:GetServerTimeNow()
		if ate and ate > agora then b.Visible = true; b.Active = false; b.Text = string.format("Chocando... %d", math.ceil(ate - agora))
		else b.Active = true; b.Visible = eu:GetAttribute("OvoCrocodilo") == true; b.Text = os.clock() < secoAte and "Choque o ovo em terra firme" or "Chocar ovo de crocodilo" end
		task.wait(0.25)
	end
end)
-- o aviso "Montar" do crocodilo de OUTRO jogador nao aparece nesta tela (o servidor ja recusa; a tecla E e tambem a de descer)
local function soDoDono(raiz)
	if raiz:GetAttribute("DonoUserId") == eu.UserId then return end
	local function some(d) if d:IsA("ProximityPrompt") then d.Enabled = false; d:GetPropertyChangedSignal("Enabled"):Connect(function() if d.Enabled then d.Enabled = false end end) end end
	raiz.DescendantAdded:Connect(some); for _, d in ipairs(raiz:GetDescendants()) do some(d) end
end
local function ligar(raiz)
	if ligados[raiz] or not raiz:GetAttribute("DonoUserId") then return end
	local src = molde(); if not src then warn("[CrocodilosJogador] sem o molde da montaria"); return end
	local s = src:Clone(); s.Name = "Montaria_" .. raiz.Name
	local rv = Instance.new("ObjectValue"); rv.Name = "Raiz"; rv.Value = raiz; rv.Parent = s
	s.Enabled = true; ligados[raiz] = s; s.Parent = ps; soDoDono(raiz)
end
local function desligar(raiz)
	local s = ligados[raiz]; if not s then return end; ligados[raiz] = nil
	local suf = "_" .. raiz.Name; local montava = s:GetAttribute("Montando")
	s:Destroy()
	for _, n in ipairs({"SelaCrocodilo", "CrocAproximar"}) do pcall(function() RunS:UnbindFromRenderStep(n .. suf) end) end
	for _, g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Name:sub(-#suf) == suf then g:Destroy() end end
	local hum = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid")
	if montava and hum then
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true); hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true); hum.Sit = false
		local cam = workspace.CurrentCamera; if cam then cam.CameraSubject = hum end
	end
end
local fauna = workspace:WaitForChild("Fauna_CrocodiloPrimordial", 120); if not fauna then return end
fauna.ChildAdded:Connect(function(r) task.defer(ligar, r) end); fauna.ChildRemoved:Connect(desligar)
for _, r in ipairs(fauna:GetChildren()) do ligar(r) end
task.spawn(function()                                           -- ninho: quem ja pegou nao ve o ovo ate ele voltar
	while true do
		local n = workspace:FindFirstChild("Ninho_CrocodiloPrimordial"); local o = n and n:FindFirstChild("OvoDoNinho")
		if o then
			local some = (eu:GetAttribute("NinhoCrocodiloVolta") or 0) > workspace:GetServerTimeNow()
			for _, x in ipairs({o, table.unpack(o:GetChildren())}) do if x:IsA("BasePart") then x.LocalTransparencyModifier = some and 1 or 0 end end
			local pr = o:FindFirstChildOfClass("ProximityPrompt"); if pr and pr.Enabled == some then pr.Enabled = not some end
		end
		task.wait(1)
	end
end)
