-- MissoesJogador_Cliente (LocalScript em StarterPlayerScripts) — 18/12/2026 lote "Menu com abas e missoes"
-- Liga as abas Missoes/Inventario no menu da pata (modulo comum PainelMeusAnimais). O servidor (MissoesMenu) manda a lista e confere a fixada.
local Rep = game:GetService("ReplicatedStorage")
local RE = Rep:WaitForChild("MissoesJogador", 120)
if not RE then return end
local Painel = require(Rep:WaitForChild("Comum"):WaitForChild("PainelMeusAnimais"))
Painel.missoes(function(id) RE:FireServer("fixar", id) end)
RE.OnClientEvent:Connect(function(acao, d) if acao == "lista" then Painel.receber(d) end end)
RE:FireServer("pedir")
-- 20/12 lote "Cuidar do lobo": desenho da carne no Inventario (o modulo comum nao conhece este item e nao foi alterado)
local function carne(c)
	if c.Name ~= "Item_carne" then return end
	local g = c.Parent and c.Parent:FindFirstChildOfClass("UIGridLayout"); if g then g.CellSize = UDim2.fromOffset(71, 92) end   -- 5 itens na mesma linha
	for _, i in ipairs(c.Parent and c.Parent:GetChildren() or {}) do local n = i:FindFirstChild("Nome"); if n then n.TextSize = 10 end end
	local ic = c:WaitForChild("Icone", 5); if not ic or ic:FindFirstChild("Carne") then return end
	for _, p in ipairs({{0.6, 0.42, 0.5, 0.42, -35, Color3.fromRGB(150, 60, 48)}, {0.62, 0.4, 0.26, 0.2, -35, Color3.fromRGB(206, 122, 100)}, {0.32, 0.7, 0.34, 0.1, -42, Color3.fromRGB(226, 214, 190)},
		{0.18, 0.76, 0.14, 0.14, 0, Color3.fromRGB(226, 214, 190)}, {0.25, 0.85, 0.14, 0.14, 0, Color3.fromRGB(226, 214, 190)}}) do
		local f = Instance.new("Frame"); f.Name = "Carne"; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(p[1], p[2]); f.Size = UDim2.fromScale(p[3], p[4]); f.Rotation = p[5]; f.BackgroundColor3 = p[6]; f.BorderSizePixel = 0; f.ZIndex = 10
		local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0.5, 0); u.Parent = f; f.Parent = ic
	end
end
local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
pg.DescendantAdded:Connect(function(c) if c.Name == "Item_carne" then task.defer(carne, c) end end)
for _, c in ipairs(pg:GetDescendants()) do carne(c) end
