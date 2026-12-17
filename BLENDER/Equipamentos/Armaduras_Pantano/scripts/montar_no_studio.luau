-- Monta ReplicatedStorage.PelesArmaduras.Armaduras a partir das malhas do Blender (Armaduras_Pantano/export/r3), modo Edit.
-- Um Model por peca (<arm>_<peca>) com PrimaryPart "Origem" nos pes do R15 (frente -Z). Cor = cor do Blender convertida
-- de linear para sRGB; materiais lisos (SmoothPlastic/Metal/Neon) para ficar igual ao Blender (17/12: o usuario reprovou a
-- versao de blocos com materiais de textura do Roblox). A cabeca do crocodilo mantem a textura que veio no asset.
local IDS = {crocodilo = 134045886984141, basilisco = 88734288060613}   -- r3 (16/12, upload autorizado; rev 2 = export/r3b normais; croc rev 3 = export/r4 cabeca centrada + pescoco; croc rev 4 = export/r5 cabeca +0,45 acima da touca; basilisco rev 4 = export/r9 espinhos presos; r10 medieval: croc rev 7 + basilisco rev 5 = export/r10)
local IS = game:GetService("InsertService")
local RS = game.ReplicatedStorage
local C = function(r, g, b) return Color3.fromRGB(r, g, b) end
local TEMA = {   -- r10 medieval (17/12): placas de metal escuro, couro nas juntas, pontas de osso (Crocodilo) / roxas (Basilisco)
	crocodilo = {ferro = C(63, 70, 55), couro = C(69, 59, 45), osso = C(188, 179, 149), acento = C(149, 134, 97), brilho = C(45, 150, 115)},
	basilisco = {ferro = C(50, 63, 63), couro = C(58, 52, 56), osso = C(177, 173, 153), crista = C(111, 53, 124), acento = C(111, 53, 124), brilho = C(150, 170, 40)},
}
-- brilho mais baixo que a cor do Blender: o place tem Bloom (Intensity 1, Size 24) e o Neon forte vira uma nevoa azul por cima
-- da mascara; com este tom o brilho fica fino como no render do Blender (conferido 16/12 no teste com 2 jogadores)
local function estilo(q, arm)
	local T = TEMA[arm]; local c = q.Name:match("_E%d+_([%a%d]+)") or ""
	if c == "cabeca" then return end
	local chave = ({viseira = "ferro", faldas = "ferro", ombreira = "ferro", joelheira = "ferro", emblemaFundo = "ferro", cinto = "couro", friso = "acento", emblema = "acento", fivela = "acento"})[c] or c
	local cor = T[chave] or T.couro
	local mat, refl = Enum.Material.SmoothPlastic, 0
	if chave == "ferro" or chave == "acento" then mat, refl = Enum.Material.Metal, 0.05 elseif chave == "brilho" then mat = Enum.Material.Neon end
	q.Material = mat; q.Color = cor; q.Reflectance = refl; q.Transparency = 0
	for _, sa in ipairs(q:GetChildren()) do if sa:IsA("SurfaceAppearance") then sa:Destroy() end end
	q.TextureID = ""
end
local pasta = RS:FindFirstChild("PelesArmaduras") or Instance.new("Folder", RS); pasta.Name = "PelesArmaduras"
local antiga = pasta:FindFirstChild("Armaduras")
local dest = Instance.new("Folder"); dest.Name = "Armaduras"
local cont = {}
for arm, id in pairs(IDS) do
	local m = IS:LoadAsset(id)

	for _, q in ipairs(m:GetDescendants()) do
		if q:IsA("MeshPart") then
			local nome = q.Name:gsub("%.%d+$", "")
			local a2, peca = nome:match("^(%a+)_(%a+)_E")
			if a2 == arm then
				local mm = dest:FindFirstChild(arm .. "_" .. peca)
				if not mm then mm = Instance.new("Model"); mm.Name = arm .. "_" .. peca; mm.Parent = dest
					local o = Instance.new("Part"); o.Name = "Origem"; o.Size = Vector3.new(0.2, 0.2, 0.2); o.Transparency = 1; o.Anchored = true; o.CanCollide = false; o.CanQuery = false
					o.CFrame = CFrame.new((arm == "crocodilo" and 2.4 or -2.4), 0, 0); o.Parent = mm; mm.PrimaryPart = o end
				local c = q:Clone(); c.Name = nome; c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.CanTouch = false; c.CastShadow = true
				estilo(c, arm); c.Parent = mm; cont[mm.Name] = (cont[mm.Name] or 0) + 1
			end
		end
	end
	m:Destroy()
end
if antiga then local v = game.ServerStorage:FindFirstChild("Armaduras_anterior"); if v then v:Destroy() end; antiga.Name = "Armaduras_anterior"; antiga.Parent = game.ServerStorage end   -- copia para voltar
dest.Parent = pasta
local r = {} for k, v in pairs(cont) do table.insert(r, k .. " " .. v) end table.sort(r)
return table.concat(r, ", ")
