-- PelesArmaduras_Cliente (StarterPlayerScripts) — 16/12/2026 lote "Peles e armaduras do Pantano" [PROVISORIO]
-- So visual: aviso curto no meio-alto da tela e um contador pequeno de peles/pecas no canto (aparece quando ha algo).
-- Os dados vem do servidor (RemoteEvent PelesArmaduras.Aviso); o cliente nao decide nada.
-- RETORNO: apagar este script.

local RS = game:GetService("ReplicatedStorage")
local Tw = game:GetService("TweenService")
local eu = game:GetService("Players").LocalPlayer
local pasta = RS:WaitForChild("PelesArmaduras")
local CFG = require(pasta:WaitForChild("Config"))
local ev = pasta:WaitForChild("Aviso")

local gui = Instance.new("ScreenGui"); gui.Name = "PelesArmaduras"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = false
gui.Parent = eu:WaitForChild("PlayerGui")

local aviso = Instance.new("TextLabel"); aviso.Text = ""; aviso.Name = "Aviso"; aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0.16, 0); aviso.Size = UDim2.new(0, 360, 0, 34); aviso.BackgroundColor3 = Color3.fromRGB(24, 22, 16)
aviso.BackgroundTransparency = 1; aviso.TextTransparency = 1; aviso.TextColor3 = Color3.fromRGB(240, 228, 196)
aviso.Font = Enum.Font.GothamMedium; aviso.TextScaled = true; aviso.Parent = gui
Instance.new("UICorner", aviso).CornerRadius = UDim.new(0, 8)
local pad = Instance.new("UIPadding", aviso); pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10); pad.PaddingTop = UDim.new(0, 5); pad.PaddingBottom = UDim.new(0, 5)

local caixa = Instance.new("Frame"); caixa.Name = "Contador"; caixa.AnchorPoint = Vector2.new(1, 0)
caixa.Position = UDim2.new(1, -12, 0.3, 0); caixa.Size = UDim2.new(0, 190, 0, 0); caixa.AutomaticSize = Enum.AutomaticSize.Y
caixa.BackgroundColor3 = Color3.fromRGB(24, 22, 16); caixa.BackgroundTransparency = 0.35; caixa.Visible = false; caixa.Parent = gui
Instance.new("UICorner", caixa).CornerRadius = UDim.new(0, 8)
local lista = Instance.new("UIListLayout", caixa); lista.Padding = UDim.new(0, 3); lista.SortOrder = Enum.SortOrder.LayoutOrder
local p2 = Instance.new("UIPadding", caixa); p2.PaddingLeft = UDim.new(0, 8); p2.PaddingRight = UDim.new(0, 8); p2.PaddingTop = UDim.new(0, 6); p2.PaddingBottom = UDim.new(0, 6)

local function linha(ordem, texto, cor)
	local l = Instance.new("TextLabel"); l.LayoutOrder = ordem; l.Size = UDim2.new(1, 0, 0, 18); l.BackgroundTransparency = 1
	l.Text = texto; l.TextColor3 = cor or Color3.fromRGB(232, 222, 196); l.Font = Enum.Font.Gotham; l.TextSize = 14
	l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = caixa
end

-- 21/12 lote "Acabamento e sons": no celular, montado, a lista ficava em cima do botao Correr: some enquanto o jogador esta montado
local temItens = false
local function mostrarLista()
	local hum = eu.Character and eu.Character:FindFirstChildOfClass("Humanoid")
	caixa.Visible = temItens and not (hum and hum.SeatPart ~= nil and game:GetService("UserInputService").TouchEnabled)
end
task.spawn(function() while true do task.wait(0.3); mostrarLista() end end)

local idAviso = 0
local function mostrarAviso(t)
	idAviso += 1; local id = idAviso
	aviso.Text = t
	Tw:Create(aviso, TweenInfo.new(0.2), {BackgroundTransparency = 0.25, TextTransparency = 0}):Play()
	task.delay(3, function() if id == idAviso then Tw:Create(aviso, TweenInfo.new(0.5), {BackgroundTransparency = 1, TextTransparency = 1}):Play() end end)
end

ev.OnClientEvent:Connect(function(d)
	if d.texto then mostrarAviso(d.texto) end
	for _, c in ipairs(caixa:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
	local tem = false; local o = 0
	for item, info in pairs(CFG.itens) do
		local n = d.itens and d.itens[item] or 0
		if n > 0 then tem = true; o += 1; linha(o, info.nome .. ": " .. n, info.cor2:Lerp(Color3.new(1, 1, 1), 0.5)) end
	end
	for arm, A in pairs(CFG.armaduras) do
		local feitas = 0; local total = 0
		for peca in pairs(A.pecas) do total += 1; if d.pecas and d.pecas[arm .. "_" .. peca] then feitas += 1 end end
		if feitas > 0 then tem = true; o += 1; linha(100 + o, "Armadura de " .. A.nome .. ": " .. feitas .. "/" .. total, Color3.fromRGB(210, 200, 150)) end
	end
	for _, e in ipairs(CFG.extras or {}) do                       -- 22/12 capacete aquatico
		if d.pecas and d.pecas[e.arm .. "_" .. e.peca] then tem = true; o += 1; linha(200 + o, e.nome, Color3.fromRGB(150, 220, 190)) end
	end
	temItens = tem; mostrarLista()
end)

-- Bancada e expositor (r2, 16/12): o texto do aviso vem do servidor (atributos do jogador); cada jogador ve as SUAS pecas
-- nos manequins do expositor (montadas so neste cliente). Quando o conjunto esta vestido, o manequim mostra so a sombra dele.
-- So visual; o servidor confere distancia, material e pecas.
local pastaMoldes = pasta:WaitForChild("Armaduras", 30)
local mostrado = {}                                  -- [arm] = "pecas|vestida" ja montado
local function montarExpositor(mq, arm)
	local pecas = eu:GetAttribute("PelesPecas") or ""; local vest = eu:GetAttribute("PelesVestida") or ""
	local chave = pecas .. "|" .. vest
	if mostrado[arm] == chave and mq:FindFirstChild("PecasLocais") then return end
	mostrado[arm] = chave
	local velho = mq:FindFirstChild("PecasLocais"); if velho then velho:Destroy() end
	local pe = mq:GetAttribute("Pes"); if typeof(pe) ~= "CFrame" or not pastaMoldes then return end
	local f = Instance.new("Folder"); f.Name = "PecasLocais"
	for _, peca in ipairs(CFG.ordem) do
		if table.find(string.split(pecas, ","), arm .. "_" .. peca) then
			local mo = pastaMoldes:FindFirstChild(arm .. "_" .. peca)
			if mo and mo.PrimaryPart then
				local c = mo:Clone(); c:PivotTo(pe)
				for _, q in ipairs(c:GetDescendants()) do
					if q:IsA("BasePart") and q.Name ~= "Origem" and vest == arm then q.Transparency = 0.8; q.CastShadow = false end
				end
				c.Parent = f
			end
		end
	end
	f.Parent = mq
end
task.spawn(function()
	while true do
		task.wait(0.25)
		local b = workspace:FindFirstChild("Bancada_Peles")
		if b then
			local topo = b:FindFirstChild("Tampo"); local pp = topo and topo:FindFirstChild("Aviso") and topo.Aviso:FindFirstChild("ColocarPele")
			if pp then
				local de = eu:GetAttribute("PelesBancadaDe") or ""
				pp.ActionText = (de ~= "" and de ~= eu.Name) and ("Em uso por " .. de) or (eu:GetAttribute("PelesBancada") or "Colocar pele")
			end
			local minhas = "," .. (eu:GetAttribute("PelesPecas") or "") .. ","
			for _, av in ipairs(topo and topo:GetChildren() or {}) do   -- 22/12 pontas soltas: peca avulsa ja feita some da bancada para quem a tem
				local nome = av.Name:match("^Aviso_(.+)$"); local pf = nome and av:FindFirstChild("Fazer_" .. nome)
				if pf then pf.Enabled = string.find(minhas, "," .. nome .. ",", 1, true) == nil end
			end
			for _, mq in ipairs(b:GetChildren()) do
				local arm = mq:GetAttribute("Armadura")
				if arm then
					montarExpositor(mq, arm)
					local ap = mq:FindFirstChild("Tronco") and mq.Tronco:FindFirstChild("Vestir")
					if ap then
						local tem = string.find("," .. (eu:GetAttribute("PelesPecas") or "") .. ",", "," .. arm .. "_", 1, true) ~= nil
						ap.Enabled = tem
						ap.ActionText = (eu:GetAttribute("PelesVestida") == arm) and "Tirar" or "Vestir"
					end
				end
			end
		end
	end
end)
