-- Monta ReplicatedStorage.PelesArmaduras.Armaduras.aquatico_capacete (e a copia do PACOTE) a partir da malha do Blender, modo Edit.
-- 22/12/2026: asset 90285725189151 (export/aquatico_r3/Capacete_Aquatico.glb; envio autorizado pelo usuario: "qualquer permissao").
-- Origem nos pes do R15 em (0,0,0) (o capacete foi feito em x0 = 0). Cores no tom do Blender (materiais lisos, como as armaduras);
-- brilho baixo por causa do Bloom do place. O servidor pinta aro e rebites de roxo quando a armadura vestida e a de Basilisco.
-- ATENCAO: montar_no_studio.luau recria a pasta Armaduras inteira; rode este script depois dele.
local C = Color3.fromRGB
local METAL = {Enum.Material.Metal, C(50, 56, 46), 0.05, 0}
local COR = {ferro = METAL, placa = METAL, aro = METAL, gola = METAL, crista = METAL,
	couro = {Enum.Material.SmoothPlastic, C(58, 46, 34), 0, 0}, acento = {Enum.Material.Metal, C(149, 134, 97), 0.05, 0},
	vidro = {Enum.Material.Glass, C(89, 153, 124), 0.1, 0.45}, brilho = {Enum.Material.Neon, C(45, 150, 115), 0, 0}}
local m = game:GetService("InsertService"):LoadAsset(90285725189151)
local mm = Instance.new("Model"); mm.Name = "aquatico_capacete"
local o = Instance.new("Part"); o.Name = "Origem"; o.Size = Vector3.new(0.2, 0.2, 0.2); o.Transparency = 1; o.Anchored = true; o.CanCollide = false; o.CanQuery = false
o.CFrame = CFrame.new(0, 0, 0); o.Parent = mm; mm.PrimaryPart = o
for _, q in ipairs(m:GetDescendants()) do
	if q:IsA("MeshPart") then
		local nome = q.Name:gsub("%.%d+$", ""); local e = COR[nome:match("_E%d+_(%a+)$")]; assert(e, "sem estilo " .. nome)
		local p = q:Clone(); p.Name = nome; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = true
		p.Material, p.Color, p.Reflectance, p.Transparency = e[1], e[2], e[3], e[4]; p.TextureID = ""
		for _, sa in ipairs(p:GetChildren()) do if sa:IsA("SurfaceAppearance") then sa:Destroy() end end
		p.Parent = mm
	end
end
m:Destroy(); mm:SetAttribute("Asset", 90285725189151)
for _, dest in ipairs({game.ReplicatedStorage.PelesArmaduras.Armaduras, game.ServerStorage.PACOTE_CrocodiloPrimordial.ReplicatedStorage.PelesArmaduras.Armaduras}) do
	local v = dest:FindFirstChild("aquatico_capacete"); if v then v:Destroy() end
	mm:Clone().Parent = dest
end
mm:Destroy()
