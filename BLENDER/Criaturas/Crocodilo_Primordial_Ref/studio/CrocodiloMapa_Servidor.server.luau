-- CrocodiloMapa_Servidor (Script em ServerScriptService) - 14/12/2026 lote "Crocodilo no mapa do jogo" (lista aprovada pelo usuario).
-- Crocodilos SELVAGENS nos territorios do mapa. Decisoes do usuario (14/12): 2 por territorio; o jogador NAO ganha crocodilo ao
-- entrar; o selvagem trata o jogador igual aos bonecos (em terra ameaca e so morde quem insiste; na agua embosca sem avisar);
-- brigas com outras especies (regra 19) ficam para um lote depois.
-- Como funciona:
--   * marcadores: pecas/modelos chamados "TerritorioCrocodilo" em qualquer lugar do workspace, ou os filhos de uma pasta
--     "Territorios" dentro de Habitats/Crocodilo_Primordial (mapa do jogo, Pantano_Nebuloso). Atributo opcional Raio (studs)
--     e Populacao (NUMERO de crocodilos; texto como "1-2", do mapa do jogo, nao conta: vale C.por_territorio).
--   * 20/12 lote "Crocodilo completo": nascem e renascem sempre em AGUA que os cobre (sorteio conferido no terreno), longe uns dos
--     outros e dos jogadores; usam o territorio todo e os marcadores Descanso_Margem, Tocas_Submersas e Emboscadas_Travessia.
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
	fundo_bom = 11.5,       -- profundidade procurada ao nascer (cobre o corpo todo); sem ela, a mais funda do territorio
	longe_croc = 40, longe_jogador = 60,
	raio_ninho = 110,
	guardas_ninho = 3,      -- 21/12: a mae + 2 guardas [PROVISORIO]
	reforco_min = 2, reforco = 2, reforco_perto = {28, 90}, reforco_fica = 100,   -- 26/12: menos de 2 vivos no alarme = 2 emergem da agua perto do ladrao e somem depois
	guarda_dano = 1.9,       -- 26/12 "Ninhos dificeis" [PROVISORIO]
	alarme = 200, alarme_seg = 90,   -- 21/12: raio do alarme do ovo e quanto tempo perseguem [PROVISORIO]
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
-- ponto de agua do territorio: sorteia, confere no terreno e fica com o primeiro bom (ou o melhor)
local soTerreno = RaycastParams.new(); soTerreno.FilterType = Enum.RaycastFilterType.Include; soTerreno.FilterDescendantsInstances = {workspace.Terrain}
local semAgua = RaycastParams.new(); semAgua.FilterType = Enum.RaycastFilterType.Include; semAgua.FilterDescendantsInstances = {workspace.Terrain}; semAgua.IgnoreWater = true
local function prof(x, z, y)
	local o, d = Vector3.new(x, y + 150, z), Vector3.new(0, -400, 0)
	local a = workspace:Raycast(o, d, soTerreno); if not a or a.Material ~= Enum.Material.Water then return 0 end
	local b = workspace:Raycast(o, d, semAgua); return a.Position.Y - (b and b.Position.Y or a.Position.Y - 100), a.Position.Y
end
local function pontoAgua(centro, raio, eu)
	local melhor, nota, sup
	for i = 1, 400 do
		local ang, r = math.random() * 2 * math.pi, math.sqrt(math.random()) * raio * 0.9
		local x, z = centro.X + math.cos(ang) * r, centro.Z + math.sin(ang) * r
		local h, s = prof(x, z, centro.Y)
		if h >= 6 then
			local borda = h; for _, v in ipairs({{7, 0}, {-7, 0}, {0, 7}, {0, -7}}) do borda = math.min(borda, (prof(x + v[1], z + v[2], centro.Y))) end
			local p = Vector3.new(x, s, z); local dc, dj = math.huge, math.huge
			for m in pairs(crocs) do if m ~= eu and m.Parent and not m:GetAttribute("Morto") then dc = math.min(dc, ((m:GetPivot().Position - p) * Vector3.new(1, 0, 1)).Magnitude) end end
			for _, pl in ipairs(Players:GetPlayers()) do local c = pl.Character; local q = c and c:FindFirstChild("HumanoidRootPart"); if q then dj = math.min(dj, (q.Position - p).Magnitude) end end
			local nt = math.min(h, C.fundo_bom) + math.min(borda, 6) + math.min(dc, C.longe_croc) / 4 + math.min(dj, C.longe_jogador) / 6
			if not nota or nt > nota then melhor, nota, sup = p, nt, s end
			if h >= C.fundo_bom and borda >= 6 and dc >= C.longe_croc and dj >= C.longe_jogador then break end
		end
	end
	return melhor, sup
end
local function marcasPerto(marc, nome, centro, raio)                -- Vector3 dos marcadores irmaos da pasta Territorios dentro do raio (+40)
	local l = {}; local h = marc.Parent and marc.Parent.Parent; local f = h and h:FindFirstChild(nome)
	for _, d in ipairs(f and f:GetChildren() or {}) do
		if d:IsA("BasePart") or d:IsA("Model") then local p = posDe(d); if ((p - centro) * Vector3.new(1, 0, 1)).Magnitude <= raio + 40 then table.insert(l, p) end end
	end
	return l
end
local function aguaPerto(q)                                       -- 26/12: agua funda mais perto do ladrao, longe dos outros crocodilos
	for d = C.reforco_perto[1], C.reforco_perto[2], 5 do
		local a0 = math.random() * 6.28
		for k = 0, 15 do
			local x, z = q.X + math.cos(a0 + k * 0.3927) * d, q.Z + math.sin(a0 + k * 0.3927) * d; local h, s = prof(x, z, q.Y)
			if h >= 6 and math.abs(s - q.Y) < 30 then
				local p, livre = Vector3.new(x, s, z), true
				for m in pairs(crocs) do if m.Parent and ((m:GetPivot().Position - p) * Vector3.new(1, 0, 1)).Magnitude < 18 then livre = false; break end end
				if livre then return p, s end
			end
		end
	end
end
local function criar(marc, i, n, idx, guarda, mae, onde, supOnde)
	local nome = guarda and (i == 1 and "Crocodilo_Ninho" or "Crocodilo_Ninho_" .. i) or string.format("Crocodilo_T%02d_%d", idx, i)   -- territorio idx (ordem dos marcadores), crocodilo i
	local k = 1; while fauna:FindFirstChild(nome) do k += 1; nome = string.format("Crocodilo_T%02d_%d_%d", idx, i, k) end
	local centro = posDe(marc); local raio = marc:GetAttribute("Raio") or C.raio
	local p, sup = onde, supOnde; if not p then p, sup = pontoAgua(centro, raio) end
	if not p then warn("[CrocodiloMapa] territorio sem agua funda: " .. marc:GetFullName()); return end
	local raiz = Instance.new("Folder"); raiz.Name = nome
	raiz:SetAttribute("IA", "selvagem"); raiz:SetAttribute("AlvoJogadores", true)
	local arena = Instance.new("Folder"); arena.Name = "Arena"; arena.Parent = raiz
	local m = MODELO:Clone(); m.Name = "Crocodilo_Primordial"
	m:SetAttribute("Especie", "CrocodiloPrimordial"); m:SetAttribute("DonoUserId", 0)
	raiz:SetAttribute("Territorio", centro); raiz:SetAttribute("TerritorioRaio", raio); raiz:SetAttribute("Marcador", marc:GetFullName())
	if guarda then raiz:SetAttribute("Guarda", true) end
	if mae then raiz:SetAttribute("MaeDoNinho", true) end
	local rumo = CFrame.new(p) * CFrame.Angles(0, math.random() * 2 * math.pi, 0)
	m:PivotTo(rumo)
	m.Parent = raiz; raiz.Parent = fauna
	CS:AddTag(m, TAG)
	local pasta = Instance.new("Folder"); pasta.Name = nome
	for _, nm in ipairs(MODULOS) do PILOTO[nm]:Clone().Parent = pasta end
	local rv = Instance.new("ObjectValue"); rv.Name = "Raiz"; rv.Value = raiz; rv.Parent = pasta
	pasta.Parent = mods
	local ok, e = pcall(function()
		require(pasta.ConfigPoderes_Teste).SoBonecos = false        -- no mapa os alvos sao os jogadores (nao ha bonecos)
		if guarda then require(pasta.ConfigPoderes_Teste).Guarda = C.guarda_dano end
		local M = require(pasta.PoderesTeste)
		M.posicionar(rumo)
		M.ligarVida(); M.ligarIA(); M.contrato()                     -- 20/12: contrato comum dos animais (regra 19)
		if M.IA and M.IA.K then M.IA.K.centro = centro; M.IA.K.raio = raio; M.IA.K.agua = p * Vector3.new(1, 0, 1)
			M.IA.K.mapa = true; M.IA.K.superficie = sup
			M.IA.K.descanso = marcasPerto(marc, "Descanso_Margem", centro, raio); M.IA.K.tocas = marcasPerto(marc, "Tocas_Submersas", centro, raio)
			M.IA.K.travessias = marcasPerto(marc, "Emboscadas_Travessia", centro, raio); M.IA.K.guarda = guarda; M.IA.K.mae = mae
		end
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
	return m
end

local function iniciar()
	local l = marcadores()
	for idx, marc in ipairs(l) do
		local pop = marc:GetAttribute("Populacao"); local n = type(pop) == "number" and pop or C.por_territorio   -- 20/12: no mapa vem texto ("1-2") e nada nascia
		for i = 1, n do criar(marc, i, n, idx) end; task.wait()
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

-- 29/12 (usuario: como na vida real): briga na agua atrai ate 2 crocodilos de perto
local function atrai(m)
	local nome = m:GetAttribute("IAAlvo"); local ch; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character and pl.Character:GetFullName() == nome then ch = pl.Character end end; local h = ch and ch:FindFirstChild("HumanoidRootPart"); if not h or ch:GetAttribute("Protegido") then return end
	local n = 0; for x in pairs(crocs) do if x ~= m and x:GetAttribute("IAAlvo") == nome then n += 1 end end
	for x, o in pairs(crocs) do
		if n >= 2 then return end
		if x ~= m and x.Parent and not o.dorme and not x:GetAttribute("Incapacitado") and not x:GetAttribute("IAAlvo") and x:GetAttribute("EstadoChao") == "agua" and not o.raiz.Name:find("Ninho") and os.clock() > (o.tAjuda or 0) and ((x:GetPivot().Position - h.Position) * Vector3.new(1, 0, 1)).Magnitude < 160 and o.M.IA and o.M.IA.alarme then
			o.tAjuda = os.clock() + 40; if o.M.IA.alarme(ch, h.Position, 14) == "ok" then n += 1 end
		end
	end
end
local function passo()
	for m, c in pairs(crocs) do
		if not m.Parent then crocs[m] = nil; continue end
		-- renascer: o MESMO crocodilo volta curado num ponto do territorio
		if c.reforco and (os.clock() > c.reforco and jogadorMaisPerto(m:GetPivot().Position) > 90 or m:GetAttribute("Incapacitado") and os.clock() - (c.caiuEm or os.clock()) > 25) then
			crocs[m] = nil; pcall(c.M.encerrar); c.raiz:Destroy(); c.pasta:Destroy(); continue                     -- 26/12: o reforco nao fica no mapa
		end
		if m:GetAttribute("Incapacitado") then
			c.caiuEm = c.caiuEm or os.clock()
			if os.clock() - c.caiuEm >= C.renasce then
				local p = pontoAgua(c.centro, c.raio, m); if p and c.M.IA then c.M.IA.K.agua = p * Vector3.new(1, 0, 1) end
				local r = c.M.reviver("renasceu", p and CFrame.new(p) * CFrame.Angles(0, math.random() * 2 * math.pi, 0))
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
		if not c.dorme and m:GetAttribute("IAAlvo") and m:GetAttribute("EstadoChao") == "agua" then atrai(m) end
	end
end

iniciar()
-- 20/12: o ninho (NinhoCrocodilo_Servidor) tem guarda. 21/12 lote "Crocodilo mais perigoso" (usuario: "Guarda e ninho perigoso"):
-- sempre nascem C.guardas_ninho guardas so do ninho, na agua mais perto (raio C.raio_ninho), alem dos do territorio; o primeiro e a MAE,
-- que fica no ninho. Pegar o ovo = alarme (CrocodiloOvoAlarme): todos a menos de C.alarme do ninho acordam e perseguem o ladrao.
-- [PROVISORIO]. RETORNO: C.guardas_ninho = 1 e apagar o alarme (ou studio/versao_antes_perigoso_2112).
local function guardaDoNinho()
	local p, n = workspace:GetAttribute("NinhoCrocodiloPos"), workspace:FindFirstChild("Ninho_CrocodiloPrimordial"); local pt = n and n.PrimaryPart
	if not p or not pt or fauna:FindFirstChild("Crocodilo_Ninho") then return end
	pt:SetAttribute("Raio", C.raio_ninho)
	for i = 1, C.guardas_ninho do criar(pt, i, C.guardas_ninho, 0, true, i == 1) end
end
local alarme = SS:FindFirstChild("CrocodiloOvoAlarme") or Instance.new("BindableEvent"); alarme.Name = "CrocodiloOvoAlarme"; alarme.Parent = SS
alarme.Event:Connect(function(personagem, ninho)
	if typeof(personagem) ~= "Instance" or typeof(ninho) ~= "Vector3" then return end
	local n = 0
	for m, c in pairs(crocs) do
		if m.Parent and not m:GetAttribute("Incapacitado") and ((m:GetPivot().Position - ninho) * Vector3.new(1, 0, 1)).Magnitude <= C.alarme and c.M.IA and c.M.IA.alarme then
			if c.dorme then c.dorme = false; m:SetAttribute("Dormindo", nil); c.M.IA.retomar() end
			if c.M.IA.alarme(personagem, ninho, C.alarme_seg) == "ok" then n += 1 end
		end
	end
	local h, nn = personagem:FindFirstChild("HumanoidRootPart"), workspace:FindFirstChild("Ninho_CrocodiloPrimordial")
	if n < C.reforco_min and h and nn and nn.PrimaryPart then
		for i = 1, C.reforco do
			local p, s = aguaPerto(h.Position); if not p then break end
			local m = criar(nn.PrimaryPart, 10 + i, 0, 0, true, false, p, s); local c = m and crocs[m]
			if c then c.reforco = os.clock() + C.reforco_fica; m:SetAttribute("Reforco", true); if c.M.IA.alarme(personagem, ninho, C.alarme_seg) == "ok" then n += 1 end end
		end
	end
	print(string.format("[CrocodiloMapa] ALARME do ovo: %d crocodilos perseguem %s", n, personagem.Name))
end)
workspace:GetAttributeChangedSignal("NinhoCrocodiloPos"):Connect(guardaDoNinho); guardaDoNinho()
task.spawn(function()
	while true do
		task.wait(C.checa)
		local ok, e = pcall(passo); if not ok then warn("[CrocodiloMapa] " .. tostring(e)) end
	end
end)
