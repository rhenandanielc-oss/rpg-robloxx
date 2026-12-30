-- CostasAnimal_Cliente (30/12): o jogador nao empurra nenhum animal; por isso, quem cai em cima das costas de um animal e que escorrega para o lado.
-- So move o PROPRIO personagem. Dragao de guarda (solto em Workspace) fica de fora: ele nunca cedeu. Montado, sentado, preso ou caido: nao age. Voltar: Disabled = true. Fonte: DOCS/empurrao/src/cliente
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local RS = game:GetService("RunService")
local eu = Players.LocalPlayer; local XZ = Vector3.new(1, 0, 1); local VEL, ACIMA = 22, 1.35      -- [PROVISORIO] studs/s; vezes o passo da pessoa
local par = RaycastParams.new(); par.FilterType = Enum.RaycastFilterType.Exclude; par.RespectCanCollide = true
local par2 = RaycastParams.new(); par2.FilterType = Enum.RaycastFilterType.Exclude; par2.RespectCanCollide = true
local function animalDe(p)
	while p and p ~= workspace do if p:IsA("Model") and CS:HasTag(p, "ArmasCriatura") then return p end; p = p.Parent end
	return nil
end
local ultimo, lado = nil, 1
RS.PreSimulation:Connect(function(dt)
	local ch = eu.Character; local h = ch and ch:FindFirstChildOfClass("Humanoid"); local r = ch and ch:FindFirstChild("HumanoidRootPart")
	if not h or not r or r.Anchored or h.Health <= 0 or h.Sit or h.PlatformStand then ultimo = nil return end
	par.FilterDescendantsInstances = { ch }; local alt = h.HipHeight + r.Size.Y / 2 + 1.2
	local hit; for _, d in ipairs({ Vector3.zero, Vector3.new(0.9, 0, 0), Vector3.new(-0.9, 0, 0), Vector3.new(0, 0, 0.9), Vector3.new(0, 0, -0.9) }) do hit = workspace:Raycast(r.Position + d, Vector3.new(0, -alt, 0), par); if hit and animalDe(hit.Instance) then break end; hit = nil end
	local m = hit and animalDe(hit.Instance)
	if not m or m.Parent == workspace or m:GetAttribute("Incapacitado") or m:GetAttribute("CavaleiroUserId") == eu.UserId then ultimo = nil return end
	local cf = m:GetPivot(); local rt = cf.RightVector * XZ; if rt.Magnitude < 0.05 then return end; rt = rt.Unit
	if ultimo ~= m then ultimo = m; lado = ((r.Position - cf.Position) * XZ):Dot(rt) >= 0 and 1 or -1 end
	par2.FilterDescendantsInstances = { ch, m }
	if workspace:Raycast(r.Position, rt * lado * 3, par2) then lado = -lado end      -- parede desse lado: sai pelo outro
	r.CFrame += rt * lado * math.max(VEL, h.WalkSpeed * ACIMA) * math.min(dt, 0.05)
end)
