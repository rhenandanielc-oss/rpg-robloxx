-- ConquistaPelagem (ModuleScript filho de LoboKit_Servidor) — 18/12/2026 lote "Conquistar as skins do lobo" [PROVISORIO]
-- Decisoes do usuario (18/12): a skin e conquistada uma vez e trocada quando quiser, no Refugio; so visual (sem bonus).
--   cinza = derrotar lobos selvagens COM O SEU LOBO; neve = cruzar a Tundra com o lobo + derrotar Lobos Articos;
--   lendario = dungeons da Floresta + chefe (ainda nao existem): aparece trancada, "em breve".
-- Dados (no registro do Refugio, mesma gravacao e mesma juncao de sessoes): abates.loboSkin / abates.articoSkin (contadores),
-- tarefas.tundra = {<territorio> = true}, tarefas.skins = {<nome> = true} (nunca se perde), pelagem = a que esta em uso.
local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local Q = {}
local R, K, CFGP, log, loboDe, P                                           -- R = LoboRefugio, P = Pelagens
local locais = {}                                                          -- uid -> {modelo, itens = {nome = {...}}}

local function aviso(plr, t) local re = Rep:FindFirstChild("LoboRefugio"); if re then re:FireClient(plr, "aviso", t) end end
local function regDe(uid) local r = R.dados[uid]; return r and r.carregado and r or nil end
local function marcas(reg, t) local x = reg.d.tarefas and reg.d.tarefas[t]; return type(x) == "table" and x or {} end
local function cont(reg, k) return (reg.d.abates and reg.d.abates[k]) or 0 end
local function contarMarcas(reg, t, lista) local m, n = marcas(reg, t), 0; for _, k in ipairs(lista) do if m[k] then n += 1 end end return n end

-- partes da missao: {texto, feito, alvo}
function Q.progresso(reg, nome)
	local c = CFGP.skins[nome]; if not c then return {} end
	local r = {}
	if c.lobos then table.insert(r, {"Lobos derrotados", math.min(cont(reg, "loboSkin"), c.lobos), c.lobos}) end
	if c.tundra then table.insert(r, {"Territórios da Tundra", contarMarcas(reg, "tundra", CFGP.territorios), #CFGP.territorios}) end
	if c.articos then table.insert(r, {"Lobos Árticos", math.min(cont(reg, "articoSkin"), c.articos), c.articos}) end
	return r
end
function Q.tem(reg, nome)
	local c = CFGP.skins[nome]
	return c ~= nil and not c.breve and marcas(reg, "skins")[nome] == true
end
local function conferir(uid)                                               -- libera o que ja foi cumprido
	local reg = regDe(uid); if not reg then return end
	for _, nome in ipairs(CFGP.ordem) do
		local c = CFGP.skins[nome]
		if not c.breve and not marcas(reg, "skins")[nome] then
			local ok = true; for _, p in ipairs(Q.progresso(reg, nome)) do if p[2] < p[3] then ok = false end end
			if ok then
				local tf = table.clone(reg.d.tarefas or {}); local s = table.clone(marcas(reg, "skins")); s[nome] = true; tf.skins = s; reg.d.tarefas = tf
				log(string.format("[PELAGEM] %d conquistou %s", uid, nome)); R.mudou(uid, "conquistou a pelagem " .. nome)
				if K.idade then K.idade.ganhar(uid, "missao") end                    -- 20/12
			end
		end
	end
	Q.atualizar(uid)
end

-- L = lobo que deu o golpe final; alvo = Model derrotado. So conta selvagem, e so com dono dentro do jogo.
function Q.derrotou(L, alvo)
	local uid = L.dono and L.donoUid; local reg = uid and regDe(uid); if not reg then return end
	if (alvo:GetAttribute("DonoUserId") or 0) ~= 0 then return end            -- animal de outro jogador nunca conta
	local esp = alvo:GetAttribute("Especie"); local k
	if esp and K.idade and not Players:GetPlayerFromCharacter(alvo) then K.idade.ganhar(uid, "vencer") end   -- 20/12: adianta o crescimento
	if esp and K.cuidado and not Players:GetPlayerFromCharacter(alvo) then K.cuidado.ganhar(uid, "ven") end   -- 20/12: vencer juntos aumenta o vinculo
	if esp == "LoboAncestral" then k = "loboSkin"
	elseif esp == "LoboArtico" and alvo:GetAttribute("Selvagem") == true then k = "articoSkin" end
	if not k then return end
	local ab = table.clone(reg.d.abates or {}); ab[k] = (ab[k] or 0) + 1; reg.d.abates = ab
	R.sujar(uid)                                                             -- grava no ciclo de 30 s, ao sair ou ao conquistar
	log(string.format("[PELAGEM] %d: %s %d", uid, k, ab[k]))
	conferir(uid)
end

-- travessia da Tundra: passar pelos territorios dos Lobos Articos com o lobo junto (montado ou perto)
local centros
local function territorios()
	if centros then return centros end
	local raiz = workspace; for _, n in ipairs(CFGP.raizTerritorios) do raiz = raiz and raiz:FindFirstChild(n) end
	if not raiz then return {} end
	centros = {}
	for _, n in ipairs(CFGP.territorios) do
		local f = raiz:FindFirstChild(n); local t = f and (f:FindFirstChild("Descanso_Toca", true) or f:FindFirstChild("Entrada_Toca", true))   -- a toca do lobo
		if t and t:IsA("BasePart") then centros[n] = t.Position else log("[PELAGEM] territorio nao achado: " .. n) end
	end
	return centros
end
Q.territorios = territorios
function Q.checarTundra(plr)
	local uid = plr.UserId; local reg = regDe(uid); if not reg or R.dentro[uid] or marcas(reg, "skins").neve then return false end
	local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return false end
	local feitos = marcas(reg, "tundra")
	for n, c in pairs(territorios()) do
		if not feitos[n] and ((hrp.Position - c) * Vector3.new(1, 0, 1)).Magnitude <= CFGP.raioTerritorio then
			local L = loboDe(uid)
			if not (L and L.vida > 0 and L.estado ~= "Refugio" and L.estado ~= "Retirado") or (L.modelo:GetPivot().Position - hrp.Position).Magnitude > CFGP.loboPerto then return false, "sem o lobo" end
			local tf = table.clone(reg.d.tarefas or {}); local t = table.clone(feitos); t[n] = true; tf.tundra = t; reg.d.tarefas = tf
			R.mudou(uid, "tundra " .. n)
			conferir(uid)
			return true, n
		end
	end
	return false
end

-- pelagem em uso
function Q.emUso(reg) local n = reg and reg.d.pelagem; return (n and n ~= "padrao" and Q.tem(reg, n)) and n or "padrao" end
function Q.aplicar(uid)                                                    -- poe no lobo o que esta nos dados
	local reg, L = regDe(uid), loboDe(uid); if not (reg and L) then return false end
	local n = Q.emUso(reg); if (L.modelo:GetAttribute("Pelagem") or "padrao") == n then return true, n end
	P.aplicar(L.modelo, "lobo", n); return true, n
end
function Q.usar(plr, nome)                                                 -- o servidor confere tudo; so dentro do proprio Refugio
	local uid = plr.UserId; local reg = regDe(uid)
	if not reg then return false, "dados do refugio nao carregaram" end
	if not R.dentro[uid] then return false, "fora do refugio" end
	if nome ~= "padrao" and not CFGP.skins[nome] then return false, "pelagem invalida" end
	if nome ~= "padrao" and not Q.tem(reg, nome) then return false, "trancada" end
	if not reg.d.lobo and not loboDe(uid) then return false, "sem lobo" end
	if Q.emUso(reg) ~= nome then reg.d.pelagem = nome; R.mudou(uid, "pelagem " .. nome) end
	Q.aplicar(uid); Q.atualizar(uid)
	return true
end

-- ------------------------------------------------------------------ lugar das pelagens (pecas do Studio + o modelo do proprio lobo)
local MAD, MAD2, PAPEL = Color3.fromRGB(122, 88, 56), Color3.fromRGB(92, 64, 40), Color3.fromRGB(232, 220, 188)
local function pc(pai, nome, tam, cf, cor, mat, forma, colide)
	local q = Instance.new("Part"); q.Name = nome; q.Size = tam; q.CFrame = cf; q.Color = cor; q.Material = mat; if forma then q.Shape = forma end
	q.Anchored = true; q.CanCollide = colide == true; q.CanQuery = colide == true; q.CanTouch = false; q.Parent = pai; return q
end
local function estatua(pai, nome, cf)
	local base = SS:FindFirstChild("LoboAncestral_Modelo"); if not base then return nil end
	local m = base:Clone(); m.Name = "Pelagem_" .. nome
	for k in pairs(m:GetAttributes()) do if not k:find("^RBX") then m:SetAttribute(k, nil) end end
	for _, t in ipairs(m:GetTags()) do m:RemoveTag(t) end
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("LuaSourceContainer") or d:IsA("Seat") or d:IsA("ProximityPrompt") or d.Name == "Lobo_Ancestral_Sela" then d:Destroy() end end
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false end end
	local corpo = m:FindFirstChild("Lobo_Ancestral_LOW", true); if not corpo then m:Destroy(); return nil end
	m:ScaleTo(m:GetScale() * CFGP.escala)
	m:PivotTo(cf * CFrame.new(0, 20, 0))
	m:PivotTo(m:GetPivot() + Vector3.new(0, cf.Position.Y - (corpo.Position.Y - corpo.Size.Y / 2), 0))
	m.Parent = pai; P.aplicar(m, "lobo", nome)
	return m
end
local function rotulo(pai, nome, y, h, tam, cor)
	local t = Instance.new("TextLabel"); t.Name = nome; t.BackgroundTransparency = 1; t.Position = UDim2.fromScale(0.05, y); t.Size = UDim2.fromScale(0.9, h)
	t.FontFace = Font.new("rbxasset://fonts/families/Fondamento.json", Enum.FontWeight.Bold); t.TextColor3 = cor or Color3.fromRGB(58, 38, 22); t.TextScaled = true; t.TextWrapped = true; t.Text = ""
	local l = Instance.new("UITextSizeConstraint"); l.MaxTextSize = tam; l.Parent = t; t.Parent = pai; return t
end
function Q.construir(a, m, chao, L, olharPara)                             -- chamado pelo Refugio ao montar a area
	local X = Instance.new("Model"); X.Name = "Pelagens"; local E = {modelo = X, itens = {}}; locais[a.uid] = E
	local meio = chao(L(CFGP.x, CFGP.z)); local olha = (olharPara - meio) * Vector3.new(1, 0, 1)
	local eixo = CFrame.lookAt(meio, meio + (olha.Magnitude > 0.1 and olha.Unit or Vector3.zAxis))
	for k, nome in ipairs(CFGP.ordem) do
		local d = k - (#CFGP.ordem + 1) / 2
		local p = (eixo * CFrame.new(d * CFGP.passo, 0, math.abs(d) * -CFGP.arco)).Position; p = chao(p)
		local cf = CFrame.new(p) * eixo.Rotation * CFrame.Angles(0, math.rad(d * 14), 0)
		local g = Instance.new("Model"); g.Name = "Lugar_" .. nome; g.Parent = X
		pc(g, "Pedra", Vector3.new(3.6, 7.6, 7.6), cf * CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(112, 112, 106), Enum.Material.Slate, Enum.PartType.Cylinder, true)
		pc(g, "Musgo", Vector3.new(0.12, 7.2, 7.2), cf * CFrame.new(0, 2.94, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(86, 104, 62), Enum.Material.Grass, Enum.PartType.Cylinder)
		estatua(g, nome, cf * CFrame.new(0, 3, 0) * CFrame.Angles(0, math.rad(CFGP.giro), 0))
		local pl = cf * CFrame.new(0, 0, -5.2)                                  -- placa baixa na frente, inclinada para quem chega
		for _, x in ipairs({-1.9, 1.9}) do pc(g, "Pe", Vector3.new(0.3, 3.2, 0.3), pl * CFrame.new(x, 1.3, 0.25), MAD2, Enum.Material.Wood) end
		local quadro = pl * CFrame.new(0, 2.8, 0) * CFrame.Angles(math.rad(22), 0, 0)
		pc(g, "Tabua", Vector3.new(5.6, 3.3, 0.22), quadro, MAD, Enum.Material.WoodPlanks, nil, true)
		local papel = pc(g, "Papel", Vector3.new(5.1, 2.9, 0.05), quadro * CFrame.new(0, 0, -0.13), PAPEL, Enum.Material.SmoothPlastic)
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 90; sg.LightInfluence = 1; sg.Parent = papel
		local it = {papel = papel, titulo = rotulo(sg, "Titulo", 0.03, 0.26, 56), texto = rotulo(sg, "Missao", 0.31, 0.44, 40), estado = rotulo(sg, "Estado", 0.77, 0.2, 42)}
		it.titulo.Text = CFGP.skins[nome].nome
		local pr = Instance.new("ProximityPrompt"); pr.Name = "UsarPelagem"; pr.ObjectText = CFGP.skins[nome].nome; pr.ActionText = "Usar"; pr.HoldDuration = 0.5
		pr.MaxActivationDistance = 9; pr.RequiresLineOfSight = false; pr.Enabled = false; pr.Parent = papel; it.prompt = pr
		pr.Triggered:Connect(function(plr)
			if plr.UserId ~= a.uid then return end                               -- cada um mexe so no seu Refugio
			local reg = regDe(a.uid); if not reg then return end
			local ok, por = Q.usar(plr, Q.emUso(reg) == nome and "padrao" or nome)
			if not ok then aviso(plr, por == "sem lobo" and "Você ainda não tem um lobo" or "Não foi possível trocar: " .. tostring(por)) end
		end)
		E.itens[nome] = it
	end
	X.Parent = m
	Q.atualizar(a.uid)
end
function Q.atualizar(uid)
	local E, reg = locais[uid], regDe(uid); if not E then return end
	if not E.modelo.Parent then locais[uid] = nil; return end
	if not reg then return end
	local uso = Q.emUso(reg)
	for nome, it in pairs(E.itens) do
		local c, tem = CFGP.skins[nome], Q.tem(reg, nome); local ls = {}
		if c.breve then table.insert(ls, c.texto)
		elseif tem then table.insert(ls, "Conquistada")
		else table.insert(ls, c.texto); for _, p in ipairs(Q.progresso(reg, nome)) do table.insert(ls, string.format("%s: %d/%d", p[1], p[2], p[3])) end end
		it.texto.Text = table.concat(ls, "\n")
		it.estado.Text = c.breve and "Lendária · em breve" or uso == nome and "Em uso" or tem and "Pronta para usar" or "Trancada"
		it.estado.TextColor3 = (c.breve and Color3.fromRGB(20, 104, 110)) or (tem and Color3.fromRGB(44, 104, 44)) or Color3.fromRGB(140, 40, 34)
		it.papel.Color = tem and Color3.fromRGB(214, 226, 190) or PAPEL
		it.prompt.Enabled = tem; it.prompt.ActionText = uso == nome and "Voltar ao natural" or "Usar"
	end
end
function Q.aoCarregar(uid) conferir(uid); Q.aplicar(uid) end

function Q.iniciar(ctx)                                                    -- ctx = {R, K, cfg, log, loboDe, Pelagens}
	R, K, CFGP, log, loboDe, P = ctx.R, ctx.K, ctx.cfg, ctx.log, ctx.loboDe, ctx.Pelagens
	task.spawn(function()
		while true do
			task.wait(1)
			for _, plr in ipairs(Players:GetPlayers()) do local ok, e = pcall(Q.checarTundra, plr); if not ok then log("[PELAGEM] tundra: " .. tostring(e)) end end
		end
	end)
end
return Q
