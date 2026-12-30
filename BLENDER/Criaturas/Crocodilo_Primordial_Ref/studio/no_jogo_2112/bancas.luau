-- Marcadores das bancas no rpg_roblox (Edit): clareira na entrada do Pantano, frente para oeste (quem chega da Floresta)
local f = Instance.new("Folder"); f.Name = "Bancas_Crocodilo"
for _, m in ipairs({{"BancaSkinsCrocodilo", 4200, -78}, {"BancadaPelesPantano", 4200, -32}}) do
	local r = workspace:Raycast(Vector3.new(m[2], 200, m[3]), Vector3.new(0, -300, 0)); assert(r and r.Instance == workspace.Terrain)
	local p = Instance.new("Part"); p.Name = m[1]; p.Size = Vector3.new(6, 1, 2); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1
	p.CFrame = CFrame.lookAt(r.Position, r.Position - Vector3.xAxis); p.Parent = f
end
f.Parent = workspace.Pantano_Nebuloso
