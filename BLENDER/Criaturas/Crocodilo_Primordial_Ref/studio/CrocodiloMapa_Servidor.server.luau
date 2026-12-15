-- CrocodiloMapa_Servidor (Script em ServerScriptService) - 14/12/2026 lote "Crocodilo no mapa do jogo" (lista aprovada pelo usuario).
-- Crocodilos SELVAGENS nos territorios do mapa. Decisoes do usuario (14/12): 2 por territorio; o jogador NAO ganha crocodilo ao
-- entrar; o selvagem trata o jogador igual aos bonecos (em terra ameaca e so morde quem insiste; na agua embosca sem avisar);
-- brigas com outras especies (regra 19) ficam para um lote depois.
-- Como funciona:
--   * marcadores: pecas/modelos chamados "TerritorioCrocodilo" em qualquer lugar do workspace, ou os filhos de uma pasta
--     "Territorios" dentro de Habitats/Crocodilo_Primordial (mapa do jogo, Pantano_Nebuloso). Atributo opcional Raio (studs)
--     e Populacao (numero de crocodilos; padrao C.por_territorio).
--   * cada crocodilo tem a sua pasta em workspace.Fauna_CrocodiloPrimordial (o modelo + uma Arena vazia) e a sua COPIA dos
--     modulos (ServerStorage.CrocodiloMapa_Mods/<nome>, com o ObjectValue "Raiz"): nada e compartilhado entre eles.
--   * morto: o corpo fica 20 s e some (codigo do lote Morte); depois de C.renasce s ele volta curado no proprio territorio
--     (o MESMO crocodilo: sem criar copias novas).
--   * dorme longe dos jogadores (IA parada) e acorda quando alguem chega perto.
-- Numeros [PROVISORIO]. RETORNO: desligar este Script (Enabled = false) e apagar workspace.Fauna_CrocodiloPrimordial.
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")

local C = {
	por_territorio = 2,     -- decisao do usuario (14/12)
	raio = 46,              -- raio do territorio quando o marcador nao tem o atributo Raio
	renasce = 180,          -- s depois de cair ate voltar (inclui os 20 s do corpo)
	dormir = 220,           -- sem jogador a menos disto: dorme
	acordar = 180,          -- jogador a menos disto: acorda
	espalhar = 0.45,        -- fracao do raio para espalhar os crocodilos ao nascer
	checa = 1,              -- s entre checagens de sono e de morte
}
local PILOTO = SS:WaitForChild("Crocodilo_Piloto")
local MODELO = SS:WaitForChild("CrocodiloPrimordial_Modelo")
local MODULOS = {"PoderesTeste", "TestePlayCrocodilo", "ConfigPoderes_Teste", "EncaixeBoca", "IACrocodilo"}
local TAG = "CrocodiloPrimordial"

local fauna = workspace:FindFirstChild("Fauna_CrocodiloPrimordial") or Instance.new("Folder")
fauna.Name = "Fauna_CrocodiloPrimordial"; fauna.Parent = workspace
local mods = SS:FindFirstChild("CrocodiloMapa_Mods") or Instance.new("Folder")
mods.Name = "CrocodiloMapa_Mods"; mods.Parent = SS

local function posDe(m) return m:IsA("BasePart") and m.Position or m:GetPivot().Position end
local function marcadores()
	local l = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if (d:IsA("BasePart") or d:IsA("Model")) and not d:IsDescendantOf(fauna) then
			local ok = d.Name == "TerritorioCrocodilo"
			if not ok and d.Parent and d.Parent.Name == "Territorios" then
				local h = d:FindFirstAncestor("Crocodilo_Primordial"); ok = h ~= nil and h.Parent ~= nil and h.Parent.Name == "Habitats"
			end
			if ok then table.insert(l, d) end
		end
	end
	table.sort(l, function(a, b) return a:GetFullName() < b:GetFullName() end)
	return l
end

local crocs = {}
local function criar(marc, i, n, idx)
	local nome = string.format("Crocodilo_T%02d_%d", idx, i)            -- territorio idx (ordem dos marcadores), crocodilo i
	local k = 1; while fauna:FindFirstChild(nome) do k += 1; nome = string.format("Crocodilo_T%02d_%d_%d", idx, i, k) end
	local raiz = Instance.new("Folder"); raiz.Name = nome
	raiz:SetAttribute("IA", "selvagem"); raiz:SetAttribute("AlvoJogadores", true)
	local arena = Instance.new("Folder"); arena.Name = "Arena"; arena.Parent = raiz
	local m = MODELO:Clone(); m.Name = "Crocodilo_Primordial"
	m:SetAttribute("Especie", "CrocodiloPrimordial"); m:SetAttribute("DonoUserId", 0)
	local centro = posDe(marc); local raio = marc:GetAttribute("Raio") or C.raio
	raiz:SetAttribute("Territorio", centro); raiz:SetAttribute("TerritorioRaio", raio); raiz:SetAttribute("Marcador", marc:GetFullName())
	local ang = (i - 1) / n * 2 * math.pi + math.random() * 0.8
	local p = centro + Vector3.new(math.cos(ang), 0, math.sin(ang)) * raio * C.espalhar * (0.5 + math.random() * 0.5)
	m:PivotTo(CFrame.lookAt(p, centro * Vector3.new(1, 0, 1) + Vector3.new(0, p.Y, 0)))
	m.Parent = raiz; raiz.Parent = fauna
	CS:AddTag(m, TAG)
	local pasta = Instance.new("Folder"); pasta.Name = nome
	for _, nm in ipairs(MODULOS) do PILOTO[nm]:Clone().Parent = pasta end
	local rv = Instance.new("ObjectValue"); rv.Name = "Raiz"; rv.Value = raiz; rv.Parent = pasta
	pasta.Parent = mods
	local ok, e = pcall(function()
		require(pasta.ConfigPoderes_Teste).SoBonecos = false        -- no mapa os alvos sao os jogadores (nao ha bonecos)
		local M = require(pasta.PoderesTeste)
		M.posicionar(CFrame.lookAt(p, Vector3.new(centro.X, p.Y, centro.Z)))
		M.ligarVida(); M.ligarIA()
		if M.IA and M.IA.K then M.IA.K.centro = centro; M.IA.K.raio = raio; M.IA.K.agua = centro end
		crocs[m] = {M = M, raiz = raiz, pasta = pasta, marc = marc, centro = centro, raio = raio, dorme = false}
		-- golpe vindo de outro script do SERVIDOR (armas do jogo, testes): pasta.ReceberGolpe:Fire(dano, ponto, passiva, opcoes).
		-- Fica em ServerStorage: o cliente nao alcanca. Usa a mesma conta de dano/morte do crocodilo (receberGolpe).
		local golpe = Instance.new("BindableEvent"); golpe.Name = "ReceberGolpe"; golpe.Parent = pasta
		golpe.Event:Connect(function(dano, ponto, passiva, opcoes)
			if typeof(dano) ~= "number" or m:GetAttribute("Incapacitado") then return end
			M.receberGolpe(dano, typeof(ponto) == "Vector3" and ponto or m:GetPivot().Position, passiva == true, type(opcoes) == "table" and opcoes or {})
		end)
	end)
	if not ok then warn("[CrocodiloMapa] " .. nome .. ": " .. tostring(e)) end
end

local function iniciar()
	local l = marcadores()
	for idx, marc in ipairs(l) do
		local n = marc:GetAttribute("Populacao") or C.por_territorio
		for i = 1, n do criar(marc, i, n, idx) end
	end
	print(string.format("[CrocodiloMapa] %d territorios, %d crocodilos", #l, fauna and #fauna:GetChildren() or 0))
end

local function jogadorMaisPerto(p)
	local dm = math.huge
	for _, pl in ipairs(Players:GetPlayers()) do
		local c = pl.Character; local h = c and c:FindFirstChild("HumanoidRootPart")
		if h then dm = math.min(dm, (h.Position - p).Magnitude) end
	end
	return dm
end

local function passo()
	for m, c in pairs(crocs) do
		if not m.Parent then crocs[m] = nil; continue end
		-- renascer: o MESMO crocodilo volta curado num ponto do territorio
		if m:GetAttribute("Incapacitado") then
			c.caiuEm = c.caiuEm or os.clock()
			if os.clock() - c.caiuEm >= C.renasce then
				local ang = math.random() * 2 * math.pi
				local p = c.centro + Vector3.new(math.cos(ang), 0, math.sin(ang)) * c.raio * C.espalhar * math.random()
				local r = c.M.reviver("renasceu", CFrame.lookAt(p, Vector3.new(c.centro.X, p.Y, c.centro.Z)))
				c.caiuEm = nil; c.dorme = false; m:SetAttribute("Dormindo", nil)
				print(string.format("[CrocodiloMapa] %s renasceu (%s)", c.raiz.Name, tostring(r)))
			end
			continue
		end
		c.caiuEm = nil
		-- dormir longe dos jogadores (nada de IA); acordar quando alguem chega
		local d = jogadorMaisPerto(m:GetPivot().Position)
		if not c.dorme and d > C.dormir and not (c.M.estado().poder) then
			c.dorme = true; m:SetAttribute("Dormindo", true); c.M.IA.suspender(1e6, "dormindo")
		elseif c.dorme and d < C.acordar then
			c.dorme = false; m:SetAttribute("Dormindo", nil); c.M.IA.retomar()
		end
	end
end

iniciar()
task.spawn(function()
	while true do
		task.wait(C.checa)
		local ok, e = pcall(passo); if not ok then warn("[CrocodiloMapa] " .. tostring(e)) end
	end
end)
