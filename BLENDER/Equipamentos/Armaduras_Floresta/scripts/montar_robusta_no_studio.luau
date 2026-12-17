-- montar_robusta_no_studio.luau — recria os moldes da armadura do jogador APROVADA pelo usuario em 17/12/2026
-- (elmo fechado com viseira de presas, simples; versao Blender r6 = construir_armadura_robusta.py).
-- Rodar no Studio (execute/Command Bar, modo Edit) no place rpg_roblox. Substitui
-- ReplicatedStorage.LoboAncestral.Armaduras.<lobo|urso>_<capuz|peitoral|botas>; guarda os atuais em ServerStorage antes.
-- As malhas vem dos modelos da conta do usuario (InsertService), revisao 5 = r6:
--   ArmaduraRobusta_Lobo = 123438958000609 · ArmaduraRobusta_Urso = 103984707230435
-- Regras de montagem (o servidor LoboRefugio solda cada peca pelo atributo Membro):
--   nome do objeto Blender "<cj>_<peca>_E<n>_<camada>__<MembroR15>" -> MeshPart "<cj>_<peca>_E<n>_<camada>" + atributo Membro;
--   a viseira vira "<cj>_capuz_E3_mascara_placa" (o cliente LoboRefugio_Cliente esconde a cabeca e os acessorios do rosto);
--   cor = cor linear do Blender em sRGB; ferro = aco escuro Metal; prata/bronze Metal; brilho Neon escurecido; resto SmoothPlastic.
-- Devolve as contagens (esperado: capuz 10, peitoral 30, botas 16 por conjunto).

local IS = game:GetService("InsertService")
local SS = game:GetService("ServerStorage")
local A = game.ReplicatedStorage.LoboAncestral.Armaduras

local IDS = {lobo = 123438958000609, urso = 103984707230435}
local VERSAO = "simples_r6"

-- camada -> material (igual a export/robusta_r6/resumo.json)
local CAMADA = {
	bota = "couro", calca = "couro", pe = "tira", bico = "ferro", caneleira = "ferro", joelheira = "ferro",
	espinhoBota = "prata", espinhoJoelho = "prata",
	couro = "couro", cabeca = "ferro", focinho = "ferro", mascaraPlaca = "ferro", orelhas = "ferro",
	espinhos = "prata", orelhasPelo = "pelo2", pelo = "pelo", presas = "prata", brilho = "brilho",
	couroBaixo = "couro", manga = "couro", bracadeira = "couro", ferro = "ferro", ferroBaixo = "ferro", luva = "tira",
	placaBraco = "ferro", cinto = "tira", ombreira = "ferro", placaMao = "ferro", prata = "prata",
	espinhoCotovelo = "prata", fivela = "prata", garrasBraco = "osso", insignia = "prata", insigniaFundo = "ferro",
	gola = "pelo", golaPelo = "pelo",
}
local function lin(t) return Color3.new(t[1] ^ (1 / 2.2), t[2] ^ (1 / 2.2), t[3] ^ (1 / 2.2)) end
local TEMA = {
	lobo = {couro = {0.055, 0.032, 0.020}, tira = {0.13, 0.075, 0.040}, prata = {0.42, 0.43, 0.45}, pelo = {0.20, 0.20, 0.21}, pelo2 = {0.55, 0.53, 0.50}, osso = {0.62, 0.58, 0.48}, brilho = {0.35, 0.85, 1.0}},
	urso = {couro = {0.080, 0.040, 0.018}, tira = {0.17, 0.090, 0.040}, prata = {0.50, 0.30, 0.10}, pelo = {0.090, 0.048, 0.022}, pelo2 = {0.26, 0.15, 0.07}, osso = {0.62, 0.56, 0.44}, brilho = {1.0, 0.55, 0.08}},
}
local FERRO = {lobo = Color3.fromRGB(70, 73, 80), urso = Color3.fromRGB(74, 65, 58)}

-- copia de seguranca dos moldes atuais
local bk = Instance.new("Folder"); bk.Name = "Armaduras_AntesDeMontarR6_" .. os.date("!%Y%m%d_%H%M%S")
for _, c in ipairs(A:GetChildren()) do if c.Name:match("^%a+_%a+$") then c:Clone().Parent = bk end end
bk.Parent = SS

local r = {}
for cid, id in pairs(IDS) do
	local src = IS:LoadAsset(id)
	local modelos = {}
	for _, pid in ipairs({"capuz", "peitoral", "botas"}) do
		local m = Instance.new("Model"); m.Name = cid .. "_" .. pid
		local o = Instance.new("Part"); o.Name = "Origem"; o.Size = Vector3.new(0.2, 0.2, 0.2); o.Transparency = 1
		o.Anchored = true; o.CanCollide = false; o.CanQuery = false; o.CanTouch = false
		o.CFrame = CFrame.new(cid == "lobo" and 2.4 or -2.4, 0, 0)                  -- o import inverte X: lobo em +2,4, urso em -2,4
		o.Parent = m; m.PrimaryPart = o
		m:SetAttribute("Versao", VERSAO); modelos[pid] = m
	end
	local n, falta = {capuz = 0, peitoral = 0, botas = 0}, {}
	for _, q in ipairs(src:GetDescendants()) do
		if q:IsA("MeshPart") then
			local nome = q.Name:gsub("%.%d+$", "")
			local base, membro = nome:match("^(.-)__(%a+)$")
			local c2, pid, cam = (base or ""):match("^(%a+)_(%a+)_E%d+_(%a+)$")
			if c2 == cid and modelos[pid] then
				local k = CAMADA[cam]; if not k then table.insert(falta, base); k = "couro" end
				local c = q:Clone()
				c.Name = (cam == "mascaraPlaca") and (cid .. "_capuz_E3_mascara_placa") or base
				c.Anchored = true; c.CanCollide = false; c.CanQuery = false; c.CanTouch = false; c.Massless = true
				c:SetAttribute("Membro", membro)
				for _, sa in ipairs(c:GetChildren()) do if sa:IsA("SurfaceAppearance") then sa:Destroy() end end
				c.TextureID = ""
				c.Color = k == "ferro" and FERRO[cid] or lin(TEMA[cid][k])
				c.Material = (k == "ferro" or k == "prata") and Enum.Material.Metal or (k == "brilho" and Enum.Material.Neon or Enum.Material.SmoothPlastic)
				c.Reflectance = k == "prata" and 0.2 or (k == "ferro" and 0.12 or 0)
				if k == "brilho" then c.Color = c.Color:Lerp(Color3.new(0, 0, 0), 0.35) end
				c.Parent = modelos[pid]; n[pid] += 1
			end
		end
	end
	src:Destroy()
	for _, m in pairs(modelos) do local old = A:FindFirstChild(m.Name); if old then old:Destroy() end; m.Parent = A end
	table.insert(r, string.format("%s capuz %d peitoral %d botas %d sem material [%s]", cid, n.capuz, n.peitoral, n.botas, table.concat(falta, ",")))
end
return table.concat(r, " | ") .. " | copia em ServerStorage." .. bk.Name
