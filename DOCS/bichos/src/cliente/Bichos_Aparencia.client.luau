-- Bichos_Aparencia (28/12): troca a aparencia do animal do jogador (todos os da base Bichos_Mundo), so no Refugio (botao "Aparencia" da roda). Duas: a cor de nascenca e a lendaria.
-- A tela so mostra e pede; o servidor (Bichos_Mundo/Base/Jogador) confere lugar e posse. So visual: nada muda na luta. A lendaria fica "Em breve" ate o usuario decidir como se conquista.
local Players, RS, Http, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("HttpService"), game:GetService("RunService")
local eu = Players.LocalPlayer; local Dados = table.clone(require(RS:WaitForChild("Bichos_Dados"))); for id, d in pairs(require(RS:WaitForChild("Dragoes_Aparencia"))) do Dados[id] = d end      -- 28/12: dragoes e Wyvern
local COURO, BORDA, CLARO, FRACO, OURO = Color3.fromRGB(38, 28, 20), Color3.fromRGB(120, 88, 52), Color3.fromRGB(236, 224, 200), Color3.fromRGB(178, 160, 132), Color3.fromRGB(236, 190, 96)
local function peca(c, pai, t) local x = Instance.new(c); if x:IsA("GuiObject") then x.BorderSizePixel = 0 end; for k, v in pairs(t) do x[k] = v end; x.Parent = pai; return x end
local function ligar(ID, D)
	local RE = RS:WaitForChild(ID .. "Jogador", 90); local retrato = RS:WaitForChild(ID .. "_Retrato", 90); if not (RE and retrato) then return end
	local gui = peca("ScreenGui", eu:WaitForChild("PlayerGui"), { Name = "Aparencia" .. ID, ResetOnSpawn = false, Enabled = false, DisplayOrder = 8, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	local W, H = 520, 262; local painel = peca("Frame", gui, { Name = "Painel", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(W, H), BackgroundColor3 = COURO, BackgroundTransparency = 0.12 }); peca("UICorner", painel, { CornerRadius = UDim.new(0, 12) }); peca("UIStroke", painel, { Color = BORDA, Thickness = 2 })
	local esc = peca("UIScale", painel, {}); local function cabe() local v = workspace.CurrentCamera.ViewportSize; esc.Scale = math.min(1, (v.X - 20) / W, v.Y * 0.62 / H) end; workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(cabe); cabe()
	local fx = peca("TextButton", painel, { Name = "Fechar", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Color3.fromRGB(58, 42, 28), Text = "X", Font = Enum.Font.Fantasy, TextSize = 18, TextColor3 = CLARO, ZIndex = 3 }); peca("UICorner", fx, { CornerRadius = UDim.new(1, 0) })
	local C = {}; local giro
	local function cartao(i, id)
		local f = peca("Frame", painel, { Name = id, Position = UDim2.fromOffset(12 + (i - 1) * 252, 12), Size = UDim2.fromOffset(244, H - 24), BackgroundColor3 = Color3.fromRGB(26, 19, 13), BackgroundTransparency = 0.15 }); peca("UICorner", f, { CornerRadius = UDim.new(0, 10) }); local b = peca("UIStroke", f, { Color = BORDA, Thickness = 1.5 })
		local v = peca("ViewportFrame", f, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 142), BackgroundTransparency = 1, Ambient = Color3.fromRGB(150, 150, 140), LightColor = Color3.fromRGB(255, 246, 226), LightDirection = Vector3.new(0.6, -0.8, 0.5) }); local cam = peca("Camera", v, { FieldOfView = 26 }); v.CurrentCamera = cam
		local n = peca("TextLabel", f, { Position = UDim2.fromOffset(8, 150), Size = UDim2.new(1, -16, 0, 26), BackgroundTransparency = 1, Font = Enum.Font.Fantasy, TextSize = 19, TextColor3 = id == "lendario" and OURO or CLARO, Text = "" })
		local u = peca("TextButton", f, { Name = "Usar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, -28, 0, 38), BackgroundColor3 = Color3.fromRGB(74, 54, 34), Font = Enum.Font.Fantasy, TextSize = 18, TextColor3 = CLARO, Text = "", AutoButtonColor = true }); peca("UICorner", u, { CornerRadius = UDim.new(0, 8) }); C[id] = { f = f, b = b, v = v, cam = cam, n = n, u = u }
		u.Activated:Connect(function() if C[id].pode then RE:FireServer("pele_" .. id) end end)
	end
	cartao(1, "base"); cartao(2, "lendario")
	local function info() local t = eu:GetAttribute("Meu" .. ID); local ok, r = pcall(function() return t and Http:JSONDecode(t) end); return ok and r or nil end
	local function mostrar()
		local d = info(); if not d then gui.Enabled = false return end; local uso = d.pele == "lendario" and "lendario" or "base"
		for id, c in pairs(C) do
			local tem = id == "base" or d.len == true; c.pode = tem and uso ~= id; c.n.Text = id == "lendario" and D.lendaria or d.pad or "Cor de nascença"; c.u.Text = uso == id and "Em uso" or tem and "Usar" or "Em breve"; c.u.TextColor3 = c.pode and CLARO or FRACO; c.u.BackgroundTransparency = c.pode and 0 or 0.55; c.u.AutoButtonColor = c.pode; c.b.Color = uso == id and Color3.fromRGB(214, 178, 96) or BORDA
			local qual = id == "lendario" and "lendario" or retrato:GetAttribute((tostring(d.pad):gsub("[^%w]", ""))) or D.base; if c.qual ~= qual then c.qual = qual; if c.m then c.m:Destroy() end; local q = retrato:FindFirstChild(qual); if q then c.m = q:Clone(); c.m:PivotTo(CFrame.new()); c.m.Parent = c.v end end
			if c.m and id == "lendario" then for _, s in ipairs(c.m:GetDescendants()) do if s:IsA("SurfaceAppearance") then s.EmissiveStrength = 1.6 end end end
		end
	end
	local function fechar() gui.Enabled = false; if giro then giro:Disconnect(); giro = nil end end
	local function abrir()
		mostrar(); if not info() then return end; gui.Enabled = true; if giro then return end; local a = 0
		giro = Run.RenderStepped:Connect(function(dt) a += dt * 0.35; local ang = -0.95 + 0.4 * math.sin(a); for _, c in pairs(C) do c.cam.CFrame = CFrame.lookAt(Vector3.new(math.sin(ang) * D.foto[1], D.foto[2], -math.cos(ang) * D.foto[1]), Vector3.new(0, D.foto[3], 0)) end; if not eu:GetAttribute("NoRefugioPessoal") then fechar() end end)
	end
	fx.Activated:Connect(fechar); eu:GetAttributeChangedSignal("Meu" .. ID):Connect(function() if gui.Enabled then mostrar() end end)
	eu:GetAttributeChangedSignal("AbrirAparencia" .. ID):Connect(function() if eu:GetAttribute("AbrirAparencia" .. ID) then eu:SetAttribute("AbrirAparencia" .. ID, nil); abrir() end end)
end
for ID, D in pairs(Dados) do if D.jogador ~= false then task.spawn(ligar, ID, D) end end
