-- Monta ReplicatedStorage.LoboAncestral.Armaduras a partir dos assets das malhas (rodar no Studio, modo Edit).
-- Um Model por peca (<cid>_<pid>) com PrimaryPart "Origem" nos pes do R15; material do Roblox por camada.
-- Copias com sufixo .001/.002 (botas por perna, elemento por ombro) ficam com o nome base.
local IDS = {lobo = 109700463458392, urso = 119928438345632}       -- r3 (16/12)
local IS = game:GetService("InsertService")
local LA = game.ReplicatedStorage.LoboAncestral
local antiga = LA:FindFirstChild("Armaduras")
local sas = {}                                                       -- texturas das cabecas da montagem anterior (se o asset novo vier sem)
if antiga then for _, m in ipairs(antiga:GetChildren()) do for _, q in ipairs(m:GetChildren()) do
	local sa = q:FindFirstChildWhichIsA("SurfaceAppearance"); if sa and q.Name:match("cabeca$") then sas[q.Name] = sa:Clone() end end end end
local C = function(r, g, b) return Color3.fromRGB(r, g, b) end
local TEMA = {
	lobo = {couro = C(64, 49, 38), duro = C(78, 58, 44), pelo = C(78, 80, 86), claro = C(196, 200, 206), metal = C(214, 220, 230), brilho = C(110, 235, 255)},
	urso = {couro = C(72, 43, 24), duro = C(104, 64, 34), pelo = C(98, 58, 28), claro = C(150, 104, 60), metal = C(196, 140, 64), brilho = C(245, 120, 20)},
}
local function estilo(q, cid)
	local T = TEMA[cid]; local c = q.Name:match("_E%d+_(.+)$") or ""
	local claro = c:sub(-5) == "Claro"; if claro then c = c:sub(1, -6) end
	if c == "cabeca" then
		if not q:FindFirstChildWhichIsA("SurfaceAppearance") and sas[q.Name] then sas[q.Name].Parent = q end
		return
	end
	local mat, cor, tr, refl = Enum.Material.Leather, T.couro, 0, 0
	if c == "couro" or c == "cano" or (c == "cinto" and cid == "lobo") then mat, cor = Enum.Material.Leather, T.couro
	elseif c == "placas" or c:match("^ombreira") or c == "tiras" then mat, cor = Enum.Material.Leather, T.duro
	elseif c == "pelagem" or c == "nuca" or c == "nuca2" or c == "gola" or c:match("^peloOmbro") then mat, cor = Enum.Material.Fabric, claro and T.claro or T.pelo
	elseif c == "bronze" then mat, cor, refl = Enum.Material.Metal, T.metal, 0.25
	elseif c == "gema" or c == "runas" then mat, cor = Enum.Material.Neon, T.brilho
	elseif c == "vento" then mat, cor, tr = Enum.Material.Neon, C(150, 235, 255), 0.25
	elseif c == "penas" then mat, cor, refl = Enum.Material.Metal, C(222, 230, 240), 0.35
	elseif c == "pedra" then mat, cor = Enum.Material.Slate, C(112, 100, 88)
	elseif c == "ambar" then mat, cor = Enum.Material.Neon, C(235, 105, 15)
	elseif c == "presa" or c == "garras" or c == "pingente" then mat, cor = Enum.Material.SmoothPlastic, C(232, 222, 192)
	elseif c == "corda" or c == "cinto" then mat, cor = Enum.Material.Fabric, C(84, 63, 40) end
	q.Material = mat; q.Color = cor; q.Transparency = tr; q.Reflectance = refl
	for _, sa in ipairs(q:GetChildren()) do if sa:IsA("SurfaceAppearance") then sa:Destroy() end end
	q.TextureID = ""
end
local dest = Instance.new("Folder"); dest.Name = "Armaduras"
local cont = {}
for cid, id in pairs(IDS) do
	local m = IS:LoadAsset(id)
	for _, q in ipairs(m:GetDescendants()) do
		if q:IsA("MeshPart") then
			local nome = q.Name:gsub("%.%d+$", "")
			local c2, pid = nome:match("^(%a+)_(%a+)_E")
			-- 16/12 (pedido do usuario): sem a touca de couro; a nuca de pelo cobre o pescoco
			local touca = pid == "capuz" and nome:match("_E1_couro$")
			if c2 == cid and not touca then
				local mm = dest:FindFirstChild(cid .. "_" .. pid)
				if not mm then mm = Instance.new("Model"); mm.Name = cid .. "_" .. pid; mm.Parent = dest
					local o = Instance.new("Part"); o.Name = "Origem"; o.Size = Vector3.new(0.2, 0.2, 0.2); o.Transparency = 1; o.Anchored = true; o.CanCollide = false; o.CanQuery = false
					o.CFrame = CFrame.new(cid == "lobo" and 2.4 or -2.4, 0, 0); o.Parent = mm; mm.PrimaryPart = o end
				local c = q:Clone(); c.Name = nome; c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.CanTouch = false
				-- 16/12 (pedido do usuario): cabeca do animal 1,05 mais baixa; depois cresce 25% e sobe 0,45 (rosto do jogador a mostra)
				if pid == "capuz" and (nome:match("_E2_cabeca$") or nome:match("_E2_nuca2$") or nome:match("_E2_nuca2Claro$") or nome:match("_E4_")) then c.CFrame = c.CFrame - Vector3.new(0, 1.05, 0) end
				estilo(c, cid); c.Parent = mm; cont[mm.Name] = (cont[mm.Name] or 0) + 1
			end
		end
	end
	m:Destroy()
end
if antiga then antiga:Destroy() end
for _, cm in ipairs(dest:GetChildren()) do                                -- 16/12: cabeca do animal 25% maior, rosto do jogador a mostra
	if cm.Name:match("_capuz$") then
		local cab; for _, p in ipairs(cm:GetChildren()) do if p.Name:match("_E2_cabeca$") then cab = p end end
		if cab then
			local base = Vector3.new(cab.Position.X, cab.Position.Y - cab.Size.Y / 2, cab.Position.Z)
			for _, p in ipairs(cm:GetChildren()) do
				if p:IsA("BasePart") and (p.Name:match("_E2_cabeca$") or p.Name:match("_E2_nuca2$") or p.Name:match("_E2_nuca2Claro$") or p.Name:match("_E4_")) then
					local rel = p.Position - base
					p.Size = p.Size * 1.25
					p.CFrame = (p.CFrame - p.Position) + base + Vector3.new(0, 0.45, 0) + rel * 1.25
				end
			end
		end
	end
end
dest.Parent = LA
return cont
