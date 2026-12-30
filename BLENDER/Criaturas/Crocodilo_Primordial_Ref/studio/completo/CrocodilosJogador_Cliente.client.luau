-- CrocodilosJogador_Cliente (StarterPlayerScripts) - 20/12/2026 lote "Crocodilo completo para o jogo".
-- Para cada crocodilo de JOGADOR no mapa (pasta com DonoUserId em Fauna_CrocodiloPrimordial) liga uma copia do script da montaria
-- (sela que acompanha os ossos, pose do cavaleiro e, so para quem monta, os botoes). O crocodilo saiu = desliga tudo e devolve o personagem.
-- Molde: ReplicatedStorage.CrocodiloMontaria.MontariaCrocodilo_Cliente (no place de teste, o de StarterPlayerScripts).
-- 26/12: o ovo choca no ninho do Refugio (sem botao). Esconde tambem o ovo do ninho na tela de quem ja pegou o seu (atributo NinhoCrocodiloVolta do jogador). RETORNO: apagar este script.
local Players = game:GetService("Players"); local RunS = game:GetService("RunService")
local eu = Players.LocalPlayer; local ps = eu:WaitForChild("PlayerScripts"); local pg = eu:WaitForChild("PlayerGui")
local Rep = game:GetService("ReplicatedStorage")
local function molde()
	local p = Rep:FindFirstChild("CrocodiloMontaria"); local m = p and p:FindFirstChild("MontariaCrocodilo_Cliente")
	return m or game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("MontariaCrocodilo_Cliente")
end
local ligados = {}
task.spawn(function()                                           -- 26/12: o ovo vai nas costas e choca no Refugio; aqui so um aviso curto
	local RE = Rep:WaitForChild("CrocodiloOvo", 120); if not RE then return end
	local g = Instance.new("ScreenGui"); g.Name = "OvoCrocodiloGui"; g.ResetOnSpawn = false; g.Parent = pg
	local t = Instance.new("TextLabel"); t.Name = "Aviso"; t.AnchorPoint = Vector2.new(0.5, 0); t.Position = UDim2.new(0.5, 0, 0, 64); t.Size = UDim2.fromOffset(420, 24); t.BackgroundTransparency = 1
	t.Font = Enum.Font.Fantasy; t.TextSize = 17; t.Text = ""; t.TextColor3 = Color3.fromRGB(240, 224, 190); t.TextStrokeTransparency = 0.35; t.Parent = g
	local n = 0
	RE.OnClientEvent:Connect(function(tipo, x) if tipo ~= "aviso" then return end; n += 1; local eu_ = n; t.Text = tostring(x); task.delay(3, function() if n == eu_ then t.Text = "" end end) end)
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
			o.CanCollide = not some; local pr = o:FindFirstChildOfClass("ProximityPrompt"); if pr and pr.Enabled == some then pr.Enabled = not some end
		end
		task.wait(1)
	end
end)
