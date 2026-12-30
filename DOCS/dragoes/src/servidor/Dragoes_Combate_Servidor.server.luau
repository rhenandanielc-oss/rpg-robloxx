-- Combate_Dragao_Servidor (Script, ServerScriptService): registra dragoes no Nucleo de combate, atende a IA
-- (IA_Eventos.AtaqueSolicitado) e pedidos de DONOS pelo RemoteEvent Pedido (sempre validados no servidor).
local Players = game:GetService("Players")
local SSS = game:GetService("ServerScriptService"); local SS = game:GetService("ServerStorage"); local RS = game:GetService("ReplicatedStorage")
local pasta = SSS:WaitForChild("Dragoes_Combate")
local N = require(pasta.Nucleo); local Alvos = require(pasta.Alvos); local Cfg = require(pasta.ConfigCombate)
local rede = RS:WaitForChild("Combate_Dragoes")
local Pedido = rede:FindFirstChild("Pedido") or Instance.new("RemoteEvent"); Pedido.Name = "Pedido"; Pedido.Parent = rede

local function dragao(m) return m:IsA("Model") and m:FindFirstChildOfClass("AnimationController") and m:GetAttribute("FormaRegional") end
for _, m in ipairs(workspace:GetChildren()) do if dragao(m) then N.registrar(m) end end
workspace.ChildAdded:Connect(function(m) task.defer(function() if dragao(m) then N.registrar(m) end end) end)

-- escolha da IA (ofensiva): Coracao Infernal com alvos ao redor (solo ou ar; intervalo extra entre usos alem da
-- recarga, para nao ficar repetitiva), Tempestade contra grupos, cauda atras, mordida/garra perto, sopro a media
-- distancia, arremetida a longa distancia. So entram habilidades da forma (temHabilidade). Ruptura/Dominio so para
-- formas que as tenham (o Montanhas nao tem mais, oficial 30/10).
local ultimaRuptura = {}
local ultimoCoracao = {}
local ultimoRugidoIA = {}                                           -- PATCH_RUGIDOS_FOGO
local raiz = Alvos.raiz
local function escolher_antigo(c, alvo)          -- substituida pela escolha tatica abaixo
	local r = raiz(alvo); if not r then return nil end
	local p = c.m:GetPivot().Position; local v = Vector3.new(r.Position.X - p.X, 0, r.Position.Z - p.Z); local d = v.Magnitude
	local f = c:frente(); local atras = d > 1 and f:Dot(v.Unit) < -0.2
	local perto = 0; for _, a in ipairs(c:alvosValidos()) do if (raiz(a).Position - p).Magnitude < Cfg.habilidades.Tempestade.raio then perto += 1 end end
	local ordem = {}
	local R = Cfg.habilidades.Ruptura
	if c:temHabilidade("Ruptura") and d > 10 and d < R.aneis[#R.aneis] + 4 and not atras and os.clock() - (ultimaRuptura[c.m] or -99) > R.recarga * 1.6 then
		table.insert(ordem, "Ruptura")
	end
	if c:temHabilidade("Dominio") and not c.m:GetAttribute("DominioAtivo") then table.insert(ordem, "Dominio") end
	if perto >= 2 then table.insert(ordem, "Tempestade") end
	local dBoca = (c:boca() - r.Position).Magnitude                   -- alcance real da mordida e a partir da boca
	if dBoca < 26 then table.insert(ordem, math.random() < 0.6 and "Mordida" or "Garra")
	elseif d < 45 then                                                -- embaixo/ao lado do corpo (fora do alcance da boca)
		table.insert(ordem, atras and "Cauda" or "Garra"); table.insert(ordem, "Tempestade"); table.insert(ordem, "Cauda")
	elseif d < 95 then table.insert(ordem, "Sopro")
	elseif d < 170 then table.insert(ordem, "Arremetida"); table.insert(ordem, "Sopro") end
	for _, h in ipairs(ordem) do
		if c:temHabilidade(h) and c:podeUsar(h) then
			if h == "Ruptura" then ultimaRuptura[c.m] = os.clock() end
			return h
		end
	end
	return nil
end
-- PATCH_IA_SELVAGEM: escolha TATICA (distancia, altura, linha de visao, espaco acima, grupo de verdade, trajeto livre,
-- recarga/energia) com pequena variacao; grava IA_Habilidade (escolha) e IA_Bloqueio (por que as outras nao) no modelo.
local gpMundo = RaycastParams.new(); gpMundo.FilterType = Enum.RaycastFilterType.Exclude
local function mundo(c)
	gpMundo.FilterDescendantsInstances = Alvos.corpos(c.m); return gpMundo
end
local function alcSopro(c)
	if c.forma == "Wyvern" then return Cfg.habilidades.SoproPredatorio.porElemento.Ar.alcance end      -- 28/12: jato curto
	if c:real("Coracao") == "Eclipse" then                             -- PATCH_IA_KIT_SOMBRA: Sopro Umbral tem alcance proprio
		local e = Cfg.habilidades.SoproUmbral.porElemento.Sombra; return e and e.alcance or 95
	end
	local e = Cfg.habilidades.Sopro.porElemento[c.m:GetAttribute("ElementoAtivo") or ""]; return e and e.alcance or 100
end
-- 26/12: nao se joga por cima do proprio ninho
local function noNinho(c, p)
	local ref = c.m:FindFirstChild("NinhoRef"); local n = ref and ref.Value; if not (n and n.Parent) then return false end
	return ((p - n:GetPivot().Position) * Vector3.new(1, 0, 1)).Magnitude < (n:GetAttribute("Raio") or 12) + 6
end
local ultimoBasico = setmetatable({}, { __mode = "k" })
local seguidos = setmetatable({}, { __mode = "k" })                           -- 26/12: golpes basicos em sequencia (por dragao)
-- 28/12: a Wyvern tem jeito proprio. No chao morde e ferroa (a cauda vai ate quem esta do lado ou atras); de perto sopra; de longe, no ar
-- ou atras de quem foge, solta a Lamina de Vento. O Rasante dela e o mergulho da IA_Dragao/Luta. Pesos PROVISORIOS
local function escolherWyvern(c, alvo, r)
	local m = c.m; local k = m:GetAttribute("Escala") or 1; local p = m:GetPivot().Position; local v = (r.Position - p) * Vector3.new(1, 0, 1); local d = v.Magnitude
	local f = c:frente(); local cos = d < 1 and 1 or f:Dot(v.Unit); local b = c:boca(); local corpo = Alvos.corpo(alvo); local dB = (N.pontoAlvo(alvo) - b).Magnitude - corpo
	local noAr = m:GetAttribute("NoAr") == true; local dy = r.Position.Y - p.Y; local nivel = dy > -10 and dy < 16; local caca, fase = m:GetAttribute("IA_Caca") == true, m:GetAttribute("IA_Fase") or 1
	local L, bloq = {}, {}; local function add(h, peso) if ultimoBasico[m] == h then peso -= 0.4 end; table.insert(L, { h, peso + math.random() * 0.25 }) end
	if not noAr and nivel then
		if dB < 20 * k and cos > 0.35 then add("Mordida", 1.05) end
		if d < 23 * k + corpo then add("Garra", cos > 0.35 and 0.98 or 1.35) end
	end
	local ve = c:visivel(b, alvo)
	local bh = ((N.pontoAlvo(alvo) - b) * Vector3.new(1, 0, 1)).Magnitude; local desce = b.Y - N.pontoAlvo(alvo).Y      -- jato estreito: nao serve para quem esta debaixo do queixo
	if dB < alcSopro(c) * 0.92 and cos > 0.5 and bh > 8 and desce < bh * 1.25 then if ve then add("Sopro", (noAr and 1.15 or 0.85) + fase * 0.08) else table.insert(bloq, "Sopro: sem visao") end end
	if d > 22 and d < Cfg.habilidades.LaminaVento.alcance * 0.95 and cos > 0.2 then if ve then add("Tempestade", ((noAr or caca or d > 40) and 1.12 or 0.82) + fase * 0.08) else table.insert(bloq, "Lamina: sem visao") end end
	table.sort(L, function(x, y) return x[2] > y[2] end)
	for _, o in ipairs(L) do
		local h = o[1]; local ok, por = c:temHabilidade(h), "idade"; if ok then ok, por = c:podeUsar(h) end
		if ok then if Cfg.basicos[h] then ultimoBasico[m] = h end; m:SetAttribute("IA_Habilidade", h); m:SetAttribute("IA_Bloqueio", #bloq > 0 and table.concat(bloq, "; ") or nil); return h end
		table.insert(bloq, h .. ": " .. tostring(por))
	end
	m:SetAttribute("IA_Bloqueio", #bloq > 0 and table.concat(bloq, "; ") or "nada ao alcance"); return nil
end
local function escolher(c, alvo)
	local r = raiz(alvo); if not r then return nil end
	if N.emZonaSegura(r.Position) then c.m:SetAttribute("IA_Bloqueio", "alvo em zona segura"); return nil end
	if c.forma == "Wyvern" then return escolherWyvern(c, alvo, r) end
	local p = c.m:GetPivot().Position; local v = Vector3.new(r.Position.X - p.X, 0, r.Position.Z - p.Z); local d = v.Magnitude
	local f = c:frente(); local atras = d > 1 and f:Dot(v.Unit) < -0.2; local frente = d < 1 or f:Dot(v.Unit) > 0.5
	local b = c:boca(); local dBoca = (b - r.Position).Magnitude
	local acima = r.Position.Y - p.Y
	local pePos = c.peE and c.peE.TransformedWorldCFrame.Position.Y or (p.Y - 10)
	local dyPe = r.Position.Y - pePos; local mesmoNivel = dyPe > -12 and dyPe < 20       -- garras/cauda/ruptura: alvo no chao do dragao
	local noAr = c.m:GetAttribute("NoAr") == true
	local kitS = c:real("Coracao") == "Eclipse"                             -- PATCH_IA_KIT_SOMBRA
	local perto, atrasN = 0, 0
	for _, a in ipairs(c:alvosValidos()) do
		local ra = raiz(a).Position
		if (ra - p).Magnitude < Cfg.habilidades.Tempestade.raio * 0.85 then
			perto += 1
			local va = Vector3.new(ra.X - p.X, 0, ra.Z - p.Z); if va.Magnitude > 1 and f:Dot(va.Unit) < -0.2 then atrasN += 1 end
		end
	end
	local bloqueio, ordem = {}, {}
	-- 26/12: fase da luta (1 calmo, 2 bravo, 3 furia) e cacada (IA_Dragao/Luta): mais poderes, e os que alcancam quem foge
	local fase, caca = c.m:GetAttribute("IA_Fase") or 1, c.m:GetAttribute("IA_Caca") == true
	local basico = { Mordida = true, Garra = true, Cauda = true }
	local function add(h, peso)
		if basico[h] then if ultimoBasico[c.m] == h then peso -= 0.4 end else peso += (fase - 1) * 0.12 end      -- nao repete o mesmo golpe
		table.insert(ordem, {h, peso + math.random() * 0.25})
	end
	-- colado: mordida/garras (nunca sopro); atras: cauda
	if d < 16 * (c.m:GetAttribute("Escala") or 1) and not noAr and mesmoNivel then add("Garra", 1.25)      -- embaixo do corpo: a boca nao alcanca, a pata sim
	elseif dBoca < 26 then add("Mordida", 1.0); add("Garra", 0.9)
	elseif d < 45 and not noAr and mesmoNivel then add(atras and "Cauda" or "Garra", 0.95)
	elseif d < 45 then table.insert(bloqueio, "corpo a corpo: desnivel") end
	if atras and d < 62 and mesmoNivel then add("Cauda", 1.0)
	elseif d < 24 and not noAr and mesmoNivel and c.quadril then             -- 26/12: escondido debaixo da barriga: o rabo varre
		local q = c.quadril.TransformedWorldCFrame.Position; local vq = Vector3.new(r.Position.X - q.X, 0, r.Position.Z - q.Z)
		if vq.Magnitude < 1 or f:Dot(vq.Unit) < 0.3 then add("Cauda", 1.15) end
	end
	-- Ruptura (outras formas): so no solo (o Nucleo confirma), alvo no leque a frente, intervalo extra entre usos
	local R = Cfg.habilidades.Ruptura
	if c:temHabilidade("Ruptura") and not noAr and mesmoNivel and d > 10 and d < R.aneis[#R.aneis] + 4 and not atras and os.clock() - (ultimaRuptura[c.m] or -99) > R.recarga * 1.6 then
		add("Ruptura", perto >= 2 and 1.05 or 0.85)
	end
	-- Coracao Infernal: alvo(s) dentro do raio da lamina e na faixa de altura do plano dela (solo ou ar)
	local CI = Cfg.habilidades.Coracao
	if not kitS and c:temHabilidade("Coracao") and os.clock() - (ultimoCoracao[c.m] or -99) > CI.recarga * (fase >= 3 and 0.8 or 1.3) then
		local naLamina = 0
		for _, a in ipairs(c:alvosValidos()) do
			local ra = raiz(a).Position
			if Vector3.new(ra.X - p.X, 0, ra.Z - p.Z).Magnitude < CI.raioExterno * 0.9 and math.abs(ra.Y - b.Y) < CI.alturaFaixa + 6 then naLamina += 1 end
		end
		if caca and d > CI.raioExterno then table.insert(bloqueio, "Coracao: o ladrao esta longe")
		elseif naLamina >= 2 then add("Coracao", 1.15)
		elseif naLamina == 1 and d > 18 then add("Coracao", 0.86)
		elseif naLamina == 0 and d < CI.raioExterno then table.insert(bloqueio, "Coracao: alvo fora do plano da lamina") end
	end
	-- Tempestade: grupo de verdade (3+, ou 2 cercando/aleatorio), espaco livre acima para o impulso
	if not kitS and not (caca and d > 60) and (perto >= 3 or (perto >= 2 and (atrasN >= 1 or math.random() < 0.35))) then
		if not noAr and workspace:Raycast(p + Vector3.new(0, 10, 0), Vector3.new(0, 45, 0), mundo(c)) then table.insert(bloqueio, "Tempestade: teto baixo")
		else add("Tempestade", 1.1) end
	end
	-- Sopro: media distancia, alvo a frente e visivel
	if d >= 30 and d < alcSopro(c) then
		if not c:visivel(b, alvo) then table.insert(bloqueio, "Sopro: sem linha de visao")
		elseif not frente then table.insert(bloqueio, "Sopro: fora do cone")
		else add("Sopro", caca and d < 60 and 0.7 or 0.9) end
	end
	-- Arremetida: trajeto livre ate o alvo e sem desnivel grande (no solo)
	local Ar = Cfg.habilidades.Arremetida
	if not kitS and d >= (caca and 34 or 42) and d < 170 then
		if workspace:Spherecast(p + Vector3.new(0, 20, 0), 14, v.Unit * math.min(d, Ar.distancia), mundo(c)) then table.insert(bloqueio, "Arremetida: obstaculo")
		elseif math.abs(acima) > 30 and not noAr then table.insert(bloqueio, "Arremetida: desnivel")
		elseif noNinho(c, r.Position) then table.insert(bloqueio, "Arremetida: o alvo esta no ninho")
		else add("Arremetida", caca and 1.25 or d > alcSopro(c) and 1.05 or 0.85) end
	end
	-- PATCH_IA_KIT_SOMBRA (04/11): kit do Sombrio com tatica propria (slots: Arremetida = Correntes, Tempestade = Passo,
	-- Coracao = Eclipse). NAO_APROVADO
	if kitS then
		local CO, EC = Cfg.habilidades.Correntes, Cfg.habilidades.Eclipse
		-- Correntes: media/longa distancia, com linha de visao; vem do chao, entao serve contra alvo no ar (prioridade
		-- maior se ele voa acima ou esta alem do sopro)
		if d >= 22 and d < CO.alcance then
			if not c:visivel(b, alvo) then table.insert(bloqueio, "Correntes: sem linha de visao")
			else add("Arremetida", (caca or acima > 15 or d > alcSopro(c)) and 1.2 or 0.85) end
		end
		-- Eclipse: alvos dentro da area; grupo (2+) ou um alvo com 3+ marcas desta origem (mais marcas, mais vontade)
		if os.clock() - (ultimoCoracao[c.m] or -99) > EC.recarga * (fase >= 3 and 0.8 or 1.3) then
			local naArea, marcas = 0, 0
			for _, a in ipairs(c:alvosValidos()) do
				if (raiz(a).Position - p).Magnitude < EC.raio * 0.8 then naArea += 1; marcas += a:GetAttribute("MarcaSombria_" .. c.m.Name) or 0 end
			end
			if caca and d > 45 then table.insert(bloqueio, "Eclipse: o ladrao esta longe")      -- cacando: nao para para gastar o poder em quem ficou
			elseif naArea >= 2 or (naArea == 1 and marcas >= 3) then add("Coracao", 1.15 + math.min(marcas, 5) * 0.03)
			elseif naArea == 1 then table.insert(bloqueio, "Eclipse: poucas marcas (" .. marcas .. ")") end
		end
		-- Passo Sombrio: some e acelera para escapar ferido ou para encurtar a distancia de um alvo longe
		local vida, vmax = c.m:GetAttribute("Vida"), c.m:GetAttribute("VidaMax")
		local ferido = vida and vmax and vmax > 0 and vida / vmax < 0.35
		if not c.m:GetAttribute("PassoInvisivel") and (ferido or caca or d > 80) then add("Tempestade", (ferido or caca) and 1.15 or 0.8) end
	end
	-- PATCH_RUGIDOS_FOGO: rugido de combate ocasional a media distancia (forma com rugido proprio), nunca colado
	local RG = Cfg.basicos.Rugido
	if RG.porForma and RG.porForma[c.forma] and d >= 40 and d < 150 and frente and os.clock() - (ultimoRugidoIA[c.m] or -99) > 18 and math.random() < 0.3 then
		add("Rugido", 0.7)
	end
	-- 26/12 (regra 20): quem fica colado nao escapa dos poderes. Depois de 2 a 3 golpes basicos seguidos, um poder de perto:
	-- Tempestade/Zero Absoluto (abre espaco), Coracao/Nevasca/Eclipse, ou Correntes no Sombrio
	if d < 45 and (seguidos[c.m] or 0) >= math.max(1, 3 - fase) + (math.random() < 0.5 and 1 or 0) then
		if kitS then add("Coracao", 1.3); add("Arremetida", 1.28)
		else
			if noAr or not workspace:Raycast(p + Vector3.new(0, 10, 0), Vector3.new(0, 45, 0), mundo(c)) then add("Tempestade", 1.3) end
			if d < CI.raioExterno then add("Coracao", 1.22) end
		end
	end
	table.sort(ordem, function(x, y) return x[2] > y[2] end)
	for _, o in ipairs(ordem) do
		local h = o[1]
		if c:temHabilidade(h) then
			local ok, motivo = c:podeUsar(h)
			if ok then
				if h == "Ruptura" then ultimaRuptura[c.m] = os.clock() end
				if h == "Coracao" then ultimoCoracao[c.m] = os.clock() end
				if h == "Rugido" then ultimoRugidoIA[c.m] = os.clock() end
				seguidos[c.m] = basico[h] and (seguidos[c.m] or 0) + 1 or 0; if basico[h] then ultimoBasico[c.m] = h end
				c.m:SetAttribute("IA_Habilidade", h); c.m:SetAttribute("IA_Bloqueio", #bloqueio > 0 and table.concat(bloqueio, "; ") or nil)
				return h
			end
			table.insert(bloqueio, h .. ": " .. tostring(motivo))
		end
	end
	c.m:SetAttribute("IA_Bloqueio", #bloqueio > 0 and table.concat(bloqueio, "; ") or "nada ao alcance")
	return nil
end

-- IA_Eventos: o mesmo par de pastas/eventos que o Territorio cria (busca ou cria; sem esperar)
local IA_Ev = SS:FindFirstChild("IA_Eventos") or Instance.new("Folder"); IA_Ev.Name = "IA_Eventos"; IA_Ev.Parent = SS
for _, n in ipairs({"OvoColetado", "AtaqueSolicitado", "GuardiaoAtacado"}) do if not IA_Ev:FindFirstChild(n) then local e = Instance.new("BindableEvent"); e.Name = n; e.Parent = IA_Ev end end
do
	IA_Ev.AtaqueSolicitado.Event:Connect(function(m, alvo)
		local c = N.registro[m] or (dragao(m) and N.registrar(m)); if not c then return end
		local h = escolher(c, alvo); if not h then return end
		if h ~= "Sopro" then c:usar(h, {alvo = alvo}); return end
		-- SOPRO CONTINUO DA IA: segura enquanto o alvo estiver vivo, ao alcance, visivel e no cone do pescoco (o Nucleo
		-- valida o cone, consome energia e limita em emissaoMax); solta num tempo variado (nao mecanico)
		c.segurando = true; c.miraDir = (raiz(alvo).Position - c:boca()).Unit
		if not c:usar("Sopro", {alvo = alvo, segurar = true}) then c.segurando = nil; c.miraDir = nil; return end
		local limite = os.clock() + 2.2 + math.random() * 2.3
		task.spawn(function()
			task.wait(0.05)
			while m.Parent and m:GetAttribute("EmAtaque") == "Sopro" do
				local r = raiz(alvo); local b = c:boca()
				if not (r and Alvos.vivo(alvo)) or os.clock() > limite or m:GetAttribute("Incapacitado")
					or (r.Position - b).Magnitude > alcSopro(c) or not c:visivel(b, alvo) or N.emZonaSegura(r.Position) then
					c.segurando = false; break
				end
				c.miraDir = (r.Position - b).Unit
				task.wait(0.1)
			end
		end)
	end)
end

-- pedidos de jogadores: so o dono, com intervalo minimo; o cliente manda SO a habilidade/elemento/direcao
local ultimo = {}
Pedido.OnServerEvent:Connect(function(plr, m, acao, arg, dir, alvo)
	if typeof(m) ~= "Instance" or not N.registro[m] then return end
	if m:GetAttribute("DonoUserId") ~= plr.UserId then return end
	local c0 = N.registro[m]
	if acao == "mira" then                                                -- direcao da mira (so usada pelo sopro segurado)
		if typeof(dir) == "Vector3" and dir.Magnitude > 0.5 and dir.Magnitude < 2 and os.clock() - (c0.miraT or 0) > 0.05 then c0.miraDir = dir.Unit; c0.miraT = os.clock() end
		return
	end
	if acao == "soltar" then c0.segurando = false; return end
	if m:GetAttribute("EmAtaque") == "MordidaAerea" then return end        -- ataque da montaria em curso (sem sobrepor)
	if os.clock() - (ultimo[plr] or 0) < Cfg.pedidoIntervaloMin then return end
	ultimo[plr] = os.clock()
	local c = N.registro[m]
	if acao == "elemento" and typeof(arg) == "string" then c:trocarElemento(arg); return end
	if acao == "usar" and typeof(arg) == "string" and (Cfg.habilidades[arg] or Cfg.basicos[arg]) then
		if arg == "Sopro" and not c.ocupado then c.segurando = true; c.miraDir = typeof(dir) == "Vector3" and dir.Unit or nil end
		-- PATCH_TRAVA_ALVO (04/11): alvo travado pelo cavaleiro so vale se for alvo VALIDO deste dragao e estiver no alcance
		local alvoOk
		if typeof(alvo) == "Instance" and alvo:IsA("Model") and alvo:IsDescendantOf(workspace) then
			local rr = alvo:FindFirstChild("HumanoidRootPart") or alvo.PrimaryPart
			local inv = alvo:GetAttribute("PassoInvisivel")                   -- PATCH_PASSO_SOMBRIO_V2: invisivel nao vira alvo
			if rr and (rr.Position - m:GetPivot().Position).Magnitude <= 420 and not (typeof(inv) == "number" and inv > workspace:GetServerTimeNow()) then
				for _, a in ipairs(c:alvosValidos()) do if a == alvo then alvoOk = alvo; break end end
			end
		end
		local usou = c:usar(arg, {direcao = typeof(dir) == "Vector3" and dir or nil, segurar = arg == "Sopro", alvo = alvoOk})
		-- habilidade usada perto de um guardiao selvagem (ou mirando nele): ele reage ao agressor (direcao aproximada).
		-- Sem dano no guardiao: vida/incapacitacao de dragao selvagem ainda sem regra aprovada.
		if usou and plr.Character and arg ~= "Rugido" then                -- rugir nao e agressao (PATCH_RUGIDOS_FOGO)
			local pd = m:GetPivot().Position; local fr = c:frente()
			for g in pairs(N.registro) do
				if g ~= m and g.Parent and g:GetAttribute("GuardiaoNinho") and g.PrimaryPart then
					local v = g:GetPivot().Position - pd; local vp = Vector3.new(v.X, 0, v.Z)
					if v.Magnitude < 60 or (v.Magnitude < 170 and vp.Magnitude > 1 and fr:Dot(vp.Unit) > 0.5) then IA_Ev.GuardiaoAtacado:Fire(g, plr.Character) end
				end
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p) ultimo[p] = nil end)

-- depuracao (somente servidor)
local dbg = SS:FindFirstChild("Combate_Debug") or Instance.new("BindableFunction"); dbg.Name = "Combate_Debug"; dbg.Parent = SS
dbg.OnInvoke = function(cmd, nome, a, b)
	local m = workspace:FindFirstChild(nome or "Dragao_V14"); local c = m and (N.registro[m] or N.registrar(m)); if not c then return "sem dragao" end
	if cmd == "usar" then return c:usar(a, b) end
	if cmd == "trocar" then return c:trocarElemento(a) end
	if cmd == "pode" then return c:podeUsar(a) end
	if cmd == "auditar" then return table.concat(c:auditarDados(), "; ") end
	if cmd == "lista" then return table.concat(Cfg.habilidadesForma[c.forma] or {}, ",") .. " | passivas=" .. table.concat(Cfg.passivasForma[c.forma] or {}, ",") .. " | elementos=" .. table.concat(c:elementos(), ",") end
	-- teste das passivas: dano direto vindo do modelo 'b' (nome) e estado das queimaduras / Sangue de Magma
	if cmd == "ferir" then local fonte = workspace:FindFirstChild(b or ""); return N.ferir(fonte, m, a, "Fogo", "Teste", "leve") end
	if cmd == "passivas" then
		local q = {}
		for alvo, porFonte in pairs(N.Passivas.queimas) do for fonte, x in pairs(porFonte) do
			table.insert(q, ("%s<-%s fim=%.1fs renov=%d"):format(alvo.Name, fonte.Name, x.fim - workspace:GetServerTimeNow(), x.renov)) end end
		local sf = m:GetAttribute("SangueMagmaFim")
		return ("sangue=%s mult=%.2f vida=%s | queimas: %s"):format(sf and ("%.1fs"):format(sf - workspace:GetServerTimeNow()) or "-",
			N.Passivas.multiplicadorOfensivo(m), tostring(m:GetAttribute("Vida")), table.concat(q, "; "))
	end
	if cmd == "escolher" then return escolher(c, b) end
	if cmd == "info" then
		local rec = {}; for h, t in pairs(c.recargas) do if t > os.clock() then table.insert(rec, ("%s %.1fs"):format(h, t - os.clock())) end end
		return ("elemento=%s equipados=[%s] energia=%d ocupado=%s dominio=%s recargas=[%s]"):format(tostring(m:GetAttribute("ElementoAtivo")), table.concat(c:elementos(), ","), c.energia, tostring(c.ocupado), tostring(m:GetAttribute("DominioAtivo")), table.concat(rec, ", "))
	end
end

-- 26/12 (regra 20): as costas de um dragao selvagem nao sao abrigo: em 1,2 s ele se sacode e joga longe quem subiu (bloqueio perfeito ou dash livram da queda)
task.spawn(function()
	local desde = {}; local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	while true do
		task.wait(0.3)
		for _, plr in ipairs(Players:GetPlayers()) do
			local ch = plr.Character; local h = ch and ch:FindFirstChildOfClass("Humanoid"); local r = ch and ch:FindFirstChild("HumanoidRootPart"); local em
			if h and r and h.Health > 0 and not h.Sit and not h.PlatformStand and not r.Anchored then
				rp.FilterDescendantsInstances = { ch }; local hit = workspace:Raycast(r.Position, Vector3.new(0, -7, 0), rp)
				if hit then for m, c in pairs(N.registro) do if hit.Instance:IsDescendantOf(m) then em = (m:GetAttribute("DonoUserId") or 0) == 0 and not m:GetAttribute("Incapacitado") and c or nil; break end end end
			end
			if not em then desde[plr] = nil
			elseif not desde[plr] then desde[plr] = os.clock()
			elseif os.clock() - desde[plr] > 1.2 then
				desde[plr] = nil; local m = em.m
				if not m:GetAttribute("EmAtaque") then local t = em:clipe("Dano_Forte", false); if t then t.Looped = false; t:Play(0.12) end end
				local G = SS:FindFirstChild("Golpe_Especial"); local res; if G then local ok, x = pcall(function() return G:Invoke(plr, "investida", m, 0) end); res = ok and x end
				if res ~= "perfeito" and res ~= "esquivou" then N.ferir(m, ch, 14, em.m:GetAttribute("ElementoAtivo"), "Sacudida", "forte") end
				IA_Ev.GuardiaoAtacado:Fire(m, ch)
			end
		end
	end
end)
