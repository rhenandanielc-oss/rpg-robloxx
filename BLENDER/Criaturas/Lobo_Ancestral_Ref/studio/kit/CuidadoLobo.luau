-- CuidadoLobo (ModuleScript filho de LoboKit_Servidor) - 20/12/2026 lote "Cuidar do lobo" [PROVISORIO]
-- Decisoes do usuario (20/12): nome escolhido pelo jogador (filtro do Roblox); carinho na roda; carne da caca vai para o Inventario e e dada
-- pela roda; fome leve, o lobo nunca morre, so conta com o jogador no jogo; vinculo libera gestos e um bonus pequeno que nao vale contra
-- jogadores; cada lobo nasce com um jeito, e o cuidado muda aos poucos. Numeros em CFG.Cuidado.
-- Dados (registro do Refugio): d.cuida = {nome, nomeEm, sac = saciedade 0-100, vin = pontos de vinculo, dias = {["dia"] = {fonte = pontos}}
-- (teto por dia e fonte), jeito = {Brincalhao, Calmo, Corajoso, Desconfiado}}. Nunca mude a tabela no lugar: sempre troque por uma copia.
local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local Deb = game:GetService("Debris")
local U = {}
local C, R, K, log, loboDe, aviseCliente
local JEITOS = {"Brincalhao", "Calmo", "Corajoso", "Desconfiado"}
local ROTULO = {Brincalhao = "Brincalhão", Calmo = "Calmo", Corajoso = "Corajoso", Desconfiado = "Desconfiado"}

function U.config(cfg) C = cfg end
local function dia() return math.floor(workspace:GetServerTimeNow() / 86400) end
local function copia(c)
	local r = table.clone(c); r.jeito = table.clone(c.jeito or {}); r.dias = {}
	for d, t in pairs(c.dias or {}) do r.dias[d] = table.clone(t) end
	return r
end
local function num(x, p) return type(x) == "number" and x == x and x or p end
local function valido(c) return type(c) == "table" and type(c.jeito) == "table" and num(c.sac) ~= nil end
U.valido = valido
function U.novo(rng)
	local s = rng or math.random; local j = {}
	for _, n in ipairs(JEITOS) do j[n] = s(0, 10) end
	j[JEITOS[s(1, #JEITOS)]] = C.jeito.inicio
	return {sac = C.fome.inicio, vin = 0, dias = {}, jeito = j}
end
local function cortarDias(dias)                                            -- guarda so os 3 ultimos dias
	local m = 0; for d in pairs(dias) do m = math.max(m, tonumber(d) or 0) end
	for d in pairs(dias) do if (tonumber(d) or 0) < m - 2 then dias[d] = nil end end
end
-- duas sessoes: a = a outra copia (banco), b = a minha, base = a ultima comum. Soma o que cada uma ganhou, com o teto do dia valendo para as
-- duas juntas; o nome mais novo vale; a fome soma o que cada uma gastou e comeu.
function U.juntar(a, b, base)
	if not valido(a) then return valido(b) and copia(b) or nil end
	if not valido(b) then return copia(a) end
	local r = copia(a); local bs = valido(base) and base or nil
	if num(b.nomeEm, 0) > num(a.nomeEm, 0) then r.nome, r.nomeEm = b.nome, b.nomeEm end
	if bs then
		r.sac = math.clamp(a.sac + b.sac - bs.sac, 0, 100)
		for _, j in ipairs(JEITOS) do r.jeito[j] = math.clamp(num(a.jeito[j], 0) + num(b.jeito[j], 0) - num(bs.jeito[j], 0), 0, C.jeito.max) end
	end
	local soma = 0
	for d, t in pairs(b.dias or {}) do
		local ta = r.dias[d] or {}; local tb = bs and bs.dias and bs.dias[d] or {}; r.dias[d] = ta
		for f, v in pairs(t) do
			local ganho = math.max(0, num(v, 0) - num(tb[f], 0)); local antes = num(ta[f], 0)
			ta[f] = math.max(antes, math.min(C.vinculo.teto[f] or 0, antes + ganho)); soma += ta[f] - antes
		end
	end
	r.vin = math.min(C.vinculo.max, num(a.vin, 0) + soma); cortarDias(r.dias)
	return r
end

-- ------------------------------------------------------------------ leitura
local function regDe(uid) local r = R and R.dados[uid]; return r and r.carregado and r or nil end
local function cuida(uid) local reg = regDe(uid); return reg and valido(reg.d.cuida) and reg.d.cuida or nil, reg end
function U.nivel(vin) local n = 1; for i, e in ipairs(C.vinculo.niveis) do if vin >= e.desde then n = i end end return n, C.vinculo.niveis[n] end
function U.jeito(c) local m, v = "Calmo", -1; for _, j in ipairs(JEITOS) do if num(c.jeito[j], 0) > v then m, v = j, num(c.jeito[j], 0) end end return m end
function U.fome(sac) return sac <= C.fome.faminto and "Faminto" or sac <= C.fome.pede and "Com fome" or "Satisfeito" end

-- nome visto pelos outros: plaquinha pequena sobre o lobo, so de perto
local function plaquinha(L, nome)
	local m = L.modelo; local raiz = m.PrimaryPart; if not raiz then return end
	local bb = raiz:FindFirstChild("NomeLobo")
	if not nome then if bb then bb:Destroy() end return end
	if not bb then
		bb = Instance.new("BillboardGui"); bb.Name = "NomeLobo"; bb.Size = UDim2.fromOffset(140, 20); bb.MaxDistance = C.nome.verDe; bb.LightInfluence = 0
		local t = Instance.new("TextLabel"); t.Name = "T"; t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Font = Enum.Font.Fantasy; t.TextSize = 16
		t.TextColor3 = Color3.fromRGB(240, 224, 190); t.TextStrokeColor3 = Color3.fromRGB(20, 12, 6); t.TextStrokeTransparency = 0.3; t.Parent = bb; bb.Parent = raiz
	end
	bb.StudsOffsetWorldSpace = Vector3.new(0, C.nome.altura * m:GetScale() + 1.2, 0); bb.T.Text = nome
	bb.Enabled = L.estado ~= "Refugio" and not L.montada
end
local visivel = {}                                                         -- uid -> {bruto, limpo}: nome salvo passa de novo no filtro ao entrar
local function nomeLimpo(uid, c)
	if not c.nome then return nil end
	local v = visivel[uid]; if v and v.bruto == c.nome and (v.limpo or os.clock() < v.ate) then return v.limpo end
	visivel[uid] = {bruto = c.nome, ate = os.clock() + 30}
	local ok, r = U.filtrar(uid, c.nome)
	if visivel[uid] and visivel[uid].bruto == c.nome then visivel[uid].limpo = ok and r or nil end
	return ok and r or nil
end
function U.mostrar(uid)                                                    -- poe no lobo o que esta nos dados
	local c, reg = cuida(uid); local L = loboDe(uid); if not (c and L) then return end
	local m = L.modelo; local n, e = U.nivel(c.vin); local prox = C.vinculo.niveis[n + 1]; local j = U.jeito(c)
	local nome = nomeLimpo(uid, c); if not L.modelo.Parent then return end
	m:SetAttribute("NomeLobo", nome); plaquinha(L, nome)
	m:SetAttribute("Saciedade", math.floor(c.sac + 0.5)); m:SetAttribute("Fome", U.fome(c.sac))
	m:SetAttribute("VinculoNivel", n); m:SetAttribute("VinculoNome", e.nome)
	m:SetAttribute("VinculoFracao", prox and math.clamp((c.vin - e.desde) / (prox.desde - e.desde), 0, 1) or 1)
	m:SetAttribute("Jeito", ROTULO[j]); m:SetAttribute("Carnes", R.tem(reg.d, "carne"))
	L.jeito = j; L.vinNivel = n
	local fraco = c.sac <= C.fome.faminto and L.modelo:GetAttribute("PodeMontar") == true   -- filhote e jovem nao cacam: pedem comida, sem perder forca
	if fraco ~= (L.mods.Fome ~= nil) then K.setMod(L, "Fome", fraco and {vel = C.fome.vel, dano = C.fome.dano} or nil) end
end
local function mudar(uid, f, forte, motivo)                                -- troca os dados por uma copia alterada
	local c, reg = cuida(uid); if not c then return false end
	c = copia(c); f(c); reg.d.cuida = c
	if forte then R.mudou(uid, motivo) else R.sujar(uid) end
	U.mostrar(uid); return true
end
-- vinculo: pontos por fonte (car, com, pas, ven), ate o teto do dia; cada fonte puxa o jeito para um lado
function U.ganhar(uid, fonte)
	local c = cuida(uid); local L = loboDe(uid); if not (c and L) then return 0 end
	local d = tostring(dia()); local g = math.min(C.vinculo.ganho[fonte], C.vinculo.teto[fonte] - num((c.dias[d] or {})[fonte], 0)); if g <= 0 then return 0 end
	local antes, jA = U.nivel(c.vin), U.jeito(c)
	mudar(uid, function(x)
		x.dias[d] = x.dias[d] or {}; x.dias[d][fonte] = num(x.dias[d][fonte], 0) + g; cortarDias(x.dias)
		x.vin = math.min(C.vinculo.max, x.vin + g)
		local puxa = C.jeito.puxa[fonte]; if puxa then x.jeito[puxa] = math.min(C.jeito.max, num(x.jeito[puxa], 0) + C.jeito.passo) end
		if fonte == "car" or fonte == "com" then x.jeito.Desconfiado = math.max(0, num(x.jeito.Desconfiado, 0) - C.jeito.passo) end
	end)
	local n = cuida(uid); local dep, e = U.nivel(n.vin); local j = U.jeito(n)
	log(string.format("[CUIDADO] %d: vinculo +%d (%s) = %d, nivel %d, jeito %s", uid, g, fonte, n.vin, dep, j))
	if dep > antes and L.dono then aviseCliente(L.dono, L.modelo, "vinculo", e.nome, e.libera) end
	if j ~= jA and L.dono then aviseCliente(L.dono, L.modelo, "jeito", ROTULO[j]) end
	return g
end

-- ------------------------------------------------------------------ nome
function U.filtrar(uid, texto)                                             -- filtro do Roblox; falhou = recusa (nunca mostra texto sem filtro)
	local ok, r = pcall(function() return TextService:FilterStringAsync(texto, uid):GetNonChatStringForBroadcastAsync() end)
	if not ok then return false, "o filtro de texto não respondeu" end
	if string.find(r, "#", 1, true) then return false, "esse nome não é permitido" end
	return true, r
end
function U.limpar(texto)
	if type(texto) ~= "string" or #texto > 200 or not utf8.len(texto) then return nil, "nome inválido" end
	texto = texto:gsub("[%c#<>]", ""):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
	local n = utf8.len(texto) or 0
	if n < C.nome.min or n > C.nome.max then return nil, string.format("use de %d a %d letras", C.nome.min, C.nome.max) end
	return texto
end
local nomeando = {}
local function Nome(L, texto)
	local uid = L.donoUid; if not cuida(uid) then return false, "dados ainda carregando" end
	if nomeando[uid] and os.clock() < nomeando[uid] then return false, "espere um instante" end
	local t, por = U.limpar(texto); if not t then return false, por end
	nomeando[uid] = os.clock() + C.nome.espera
	local ok, r = U.filtrar(uid, t); if not ok then return false, r end
	visivel[uid] = {bruto = r, limpo = r}
	if not mudar(uid, function(c) c.nome = r; c.nomeEm = workspace:GetServerTimeNow() end, true, "nome do lobo") then return false, "dados ainda carregando" end
	log(string.format("[CUIDADO] %d: nome do lobo trocado", uid)); return true, r
end

-- ------------------------------------------------------------------ carinho, comida e gestos
local function plano(v) return Vector3.new(v.X, 0, v.Z) end
local function perto(L, raio)
	local h = L.dono and L.dono.Character and L.dono.Character.PrimaryPart
	return h and plano(h.Position - L.modelo:GetPivot().Position).Magnitude <= raio and h or nil
end
local function calmo(L)                                                    -- pode parar para o gesto?
	if L.montada or L.modelo:GetAttribute("FaseMontaria") == "montado" then return false, "desça do lobo primeiro" end
	if L.estado ~= "Livre" or L.virando or L.dashando or L.ordemFin then return false, "o lobo está ocupado" end
	if L.nadando then return false, "o lobo está nadando" end
	if L.ia and L.ia.descanso then return false, "o lobo está descansando" end
	if L.ia or L.medoDe or workspace:GetServerTimeNow() - (L.modelo:GetAttribute("UltimoCombate") or -99) < C.semCombate then return false, "o lobo está em alerta" end
	local h = perto(L, C.alcance); if not h then return false, "chegue mais perto" end
	if plano(h.AssemblyLinearVelocity).Magnitude > 2 or L.seguindo then return false, "fique parado ao lado dele" end
	return true, h
end
local function pedirGesto(L, g)                                            -- LoboKit_Servidor (gestos) toca no proximo quadro
	if K.pararGesto then K.pararGesto(L) end
	L.gestoPedido = {nome = g.nome, dur = g.dur, senta = g.senta, ate = os.clock() + 3}
end
-- 20/12 (pedido do usuario): carinho colado no lobo. Ponto do pelo na lateral do ombro, do lado em que o jogador esta.
function U.contato(L, de)
	local m = L.modelo; local pt, pe = m:FindFirstChild("Peito", true), m:FindFirstChild("Pescoco1", true)
	if not (pt and pe and pt:IsA("Attachment") and pe:IsA("Attachment")) then return nil end
	local k = C.carinho.contato[L.idade or "Adulto"] or C.carinho.contato.Adulto; local e = m:GetScale(); local pv = m:GetPivot()
	local lado = (de - pv.Position):Dot(pv.RightVector) < 0 and -1 or 1
	return (pt.WorldPosition + pe.WorldPosition) / 2 + Vector3.new(0, k.sobe * e, 0) + pv.RightVector * lado * k.meia * e, pt, pv.RightVector * lado
end
-- a mao do jogador encosta no pelo e alisa (IK; nenhum clipe novo). O alvo fica preso ao osso: acompanha o lobo em cada cliente.
local function bracoNoLobo(L, hrp, seg, aoFim)
	local ch = hrp.Parent; local hum = ch and ch:FindFirstChildOfClass("Humanoid"); if not hum then return end
	local p, osso, fora = U.contato(L, hrp.Position); if not p then return end
	local e = L.modelo:GetScale(); local u = osso.WorldCFrame:VectorToObjectSpace(plano(L.modelo:GetPivot().LookVector).Unit)
	local base = osso.WorldCFrame:PointToObjectSpace(p + fora * 0.12)         -- meia espessura da mao
	local lixo, iks = {}, {}
	local function alvo(nome, pai, cf) local a = Instance.new("Attachment"); a.Name = nome; a.CFrame = cf; a.Parent = pai; table.insert(lixo, a); return a end
	local function ik(nome, tipo, raiz, ponta, alv, polo)
		local r, f = ch:FindFirstChild(raiz), ch:FindFirstChild(ponta); if not (r and f) then return end
		local k = Instance.new("IKControl"); k.Name = nome; k.Type = tipo; k.ChainRoot = r; k.EndEffector = f; k.Target = alv; k.Pole = polo; k.Weight = 0; k.SmoothTime = 0.08; k.Parent = hum
		TweenService:Create(k, TweenInfo.new(0.45), {Weight = 1}):Play(); table.insert(iks, k); table.insert(lixo, k)
	end
	local T = Enum.IKControlType; local a = alvo("AlvoCarinho", osso, CFrame.new(base))
	ik("Carinho", T.Position, "RightUpperArm", "RightHand", a, e >= C.carinho.ajoelha and alvo("PoloCotovelo", hrp, CFrame.new(2.5, -4, 1)) or nil)   -- cotovelo para baixo
	ik("CarinhoOlhar", T.LookAt, "Head", "Head", a)
	local h0 = hum.HipHeight
	if e < C.carinho.ajoelha then                                             -- filhote: o jogador se ajoelha ao lado dele
		local s = h0 / 2
		ik("CarinhoTronco", T.Rotation, "UpperTorso", "UpperTorso", alvo("AlvoTronco", hrp, CFrame.Angles(math.rad(-36), 0, 0)))
		ik("CarinhoPeE", T.Position, "LeftUpperLeg", "LeftFoot", alvo("AlvoPeE", hrp, CFrame.new(-0.5 * s, -1.75 * s, -0.7 * s)), alvo("PoloE", hrp, CFrame.new(-0.5 * s, 0, -5 * s)))
		ik("CarinhoPeD", T.Position, "RightUpperLeg", "RightFoot", alvo("AlvoPeD", hrp, CFrame.new(0.5 * s, -1.6 * s, 1.15 * s)), alvo("PoloD", hrp, CFrame.new(0.5 * s, -2 * s, -5 * s)))
		TweenService:Create(hum, TweenInfo.new(0.45), {HipHeight = h0 * 0.48}):Play()
	end
	local function solta()
		for _, k in ipairs(iks) do TweenService:Create(k, TweenInfo.new(0.35), {Weight = 0}):Play() end
		if e < C.carinho.ajoelha then TweenService:Create(hum, TweenInfo.new(0.35), {HipHeight = h0}):Play() end
		for _, x in ipairs(lixo) do Deb:AddItem(x, 0.45) end
	end
	task.spawn(function()
		local t0 = os.clock(); local inteiro = true
		while os.clock() - t0 < seg do                                         -- a mao vai e volta no pelo
			if hum.MoveDirection.Magnitude > 0.1 or hum.Sit or hum.Health <= 0 or not L.modelo.Parent or L.estado ~= "Livre" then inteiro = false; break end
			a.Position = base - u * (math.sin((os.clock() - t0) * 4) * 0.4 * math.min(1, e + 0.2)); task.wait(0.05)
		end
		solta(); if inteiro then aoFim() end
	end)
end
local function Carinho(L)
	local uid = L.donoUid; local c = cuida(uid); if not c then return false, "dados ainda carregando" end
	local ok, h = calmo(L); if not ok then return false, h end
	if os.clock() < (L.carinhoEm or 0) then return false, "ele acabou de ganhar carinho" end
	local pt = U.contato(L, h.Position); if not pt then return false, "o lobo está ocupado" end
	if plano(h.Position - pt).Magnitude > C.carinho.mao then return false, "chegue mais perto dele" end   -- a mao tem de alcancar
	L.carinhoEm = os.clock() + C.carinho.espera
	local g = C.carinho.reacao[L.idade or "Adulto"] or C.carinho.reacao.Adulto
	if U.jeito(c) == "Desconfiado" and U.nivel(c.vin) == 1 then g = C.carinho.desconfiado end   -- ainda arisco: so observa
	if K.pararGesto then K.pararGesto(L) end; L.calmoDesde = os.clock(); L.gestoEm = os.clock() + C.carinho.seg + 1.5   -- quieto enquanto recebe; reage no fim
	L.carinhoAte = os.clock() + C.carinho.seg + (g.dur or g.senta or 3) + 1; L.licT = nil                                  -- nao se afasta do dono enquanto isso
	if L.licenca then L.licenca = nil; L.segV = nil; L.ritmoApl = nil; L.assenta = true; L.chao = nil; L.C.base("Repouso", 0.35) end
	bracoNoLobo(L, h, C.carinho.seg, function() pedirGesto(L, g) end)
	aviseCliente(L.dono, L.modelo, "carinho"); U.ganhar(uid, "car"); return true
end
local function Comer(L)
	local uid = L.donoUid; local c, reg = cuida(uid); if not c then return false, "dados ainda carregando" end
	if R.tem(reg.d, "carne") < 1 then return false, "você não tem carne" end
	if c.sac >= C.comer.cheio then return false, "ele não está com fome" end
	local ok, por = calmo(L); if not ok then return false, por end
	if os.clock() < (L.comerEm or 0) then return false, "ele ainda está comendo" end
	L.comerEm = os.clock() + C.comer.espera
	-- gasta a carne e enche a barriga na mesma gravacao
	local it = table.clone(reg.d.itens or {}); local x = it.carne; it.carne = {rec = x.rec, gasto = (x.gasto or 0) + 1}; reg.d.itens = it
	mudar(uid, function(n) n.sac = math.min(100, n.sac + C.comer.enche) end, true, "lobo comeu carne")
	pedirGesto(L, {nome = "Comer", dur = C.comer.seg})
	local esc = L.modelo:GetScale(); local pv = L.modelo:GetPivot(); local p = pv.Position + plano(pv.LookVector).Unit * C.comer.frente * esc
	local pr = RaycastParams.new(); pr.FilterType = Enum.RaycastFilterType.Exclude; pr.FilterDescendantsInstances = {L.modelo, L.dono.Character}
	local hit = workspace:Raycast(p + Vector3.new(0, 4, 0), Vector3.new(0, -10, 0), pr)
	local q = U.carne(hit and hit.Position or p, math.max(0.45, esc)); q.Parent = workspace; Deb:AddItem(q, C.comer.seg)
	U.ganhar(uid, "com"); if K.idade then K.idade.ganhar(uid, "comer") end
	return true
end
-- uivar junto: o jogador leva as maos a boca e olha para cima (IK; nenhum clipe novo)
local function uivoJogador(plr, seg)
	local ch = plr and plr.Character; local hum = ch and ch:FindFirstChildOfClass("Humanoid"); local cab = ch and ch:FindFirstChild("Head"); if not (hum and cab) then return end
	local lixo = {}
	for _, s in ipairs({{"Right", 0.28}, {"Left", -0.28}}) do
		local mao, ombro = ch:FindFirstChild(s[1] .. "Hand"), ch:FindFirstChild(s[1] .. "UpperArm")
		if mao and ombro then
			local a = Instance.new("Attachment"); a.Name = "AlvoUivo"; a.Position = Vector3.new(s[2], -0.15, -cab.Size.Z / 2 - 0.35); a.Parent = cab
			local ik = Instance.new("IKControl"); ik.Name = "UivoJunto" .. s[1]; ik.Type = Enum.IKControlType.Position; ik.ChainRoot = ombro; ik.EndEffector = mao; ik.Target = a; ik.Weight = 0; ik.SmoothTime = 0.1; ik.Parent = hum
			TweenService:Create(ik, TweenInfo.new(0.5), {Weight = 1}):Play(); table.insert(lixo, ik); table.insert(lixo, a)
		end
	end
	local raiz, tronco = ch:FindFirstChild("HumanoidRootPart"), ch:FindFirstChild("UpperTorso")
	if raiz and tronco then
		local a = Instance.new("Attachment"); a.Name = "AlvoOlharUivo"; a.Position = Vector3.new(0, 9, -7); a.Parent = raiz
		local ik = Instance.new("IKControl"); ik.Name = "UivoJuntoOlhar"; ik.Type = Enum.IKControlType.LookAt; ik.ChainRoot = cab; ik.EndEffector = cab; ik.Target = a; ik.Weight = 0; ik.SmoothTime = 0.1; ik.Parent = hum
		TweenService:Create(ik, TweenInfo.new(0.5), {Weight = 1}):Play(); table.insert(lixo, ik); table.insert(lixo, a)
	end
	task.delay(seg, function() for _, x in ipairs(lixo) do if x:IsA("IKControl") then TweenService:Create(x, TweenInfo.new(0.4), {Weight = 0}):Play() end; Deb:AddItem(x, 0.5) end end)
end
local function gesto(nome)
	return function(L)
		local c = cuida(L.donoUid); if not c then return false, "dados ainda carregando" end
		local g = C.gestos[nome]; if U.nivel(c.vin) < g.nivel then return false, "precisa de mais vínculo" end
		if nome == "UivarJunto" and os.clock() < (L.uivoJuntoAte or 0) then return false, "o lobo está ocupado" end   -- 24/12 revisao: pedidos seguidos empilhavam gestos no personagem
		local ok, por = calmo(L); if not ok then return false, por end
		if nome == "UivarJunto" then L.uivoJuntoAte = os.clock() + g.dur + 0.5 end
		pedirGesto(L, g); if nome == "UivarJunto" then uivoJogador(L.dono, g.dur) end
		return true
	end
end
U.acoes = {Nome = Nome, Carinho = Carinho, DarCarne = Comer, SentarJunto = gesto("SentarJunto"), UivarJunto = gesto("UivarJunto")}

-- gestos espontaneos: o jeito coloca os preferidos na lista e muda o ritmo; com fome, gane de vez em quando
function U.lista(L, base) local g = L.jeito and C.jeito.gestos[L.jeito]; if not g or L.idade == "Filhote" then return base end
	local r = table.clone(base); for _ = 1, 2 do for _, x in ipairs(g) do table.insert(r, x) end end return r end
function U.ritmo(L) return L.jeito and C.jeito.ritmo[L.jeito] or 1 end
function U.comFome(L) return (L.modelo:GetAttribute("Saciedade") or 100) <= C.fome.pede end
-- bonus do vinculo: so contra animais sem dono e guardioes; nunca contra jogador nem animal de jogador
function U.bonusDano(L, alvo)
	if not L.dono or Players:GetPlayerFromCharacter(alvo) or (alvo:GetAttribute("DonoUserId") or 0) ~= 0 then return 0 end
	return C.vinculo.niveis[L.vinNivel or 1].dano or 0
end

-- ------------------------------------------------------------------ caca: cervo e javali da Floresta
-- Os animais sao do piloto da Fauna (Workspace.Fauna_Floresta_Piloto). Nada la e editado: este modulo da vida a eles durante o jogo, para a IA
-- quando caem (Controlador.parar) e religa depois (Controlador.iniciar). Regra oficial: derrota, depois interage para coletar.
function U.carne(pos, esc)
	local m = Instance.new("Model"); m.Name = "CarneLobo"
	local function p(tam, cor, cf, forma)
		local q = Instance.new("Part"); q.Size = tam * esc; q.Color = cor; q.Material = Enum.Material.SmoothPlastic; q.Shape = forma or Enum.PartType.Ball; q.Anchored = true
		q.CanCollide = false; q.CanQuery = false; q.CanTouch = false; q.CFrame = CFrame.new(pos) * CFrame.new(cf.Position * esc) * cf.Rotation; q.Parent = m; return q
	end
	local a = p(Vector3.new(1, 1, 1), Color3.fromRGB(122, 38, 34), CFrame.new(0, 0.25, 0)); local me = Instance.new("SpecialMesh"); me.MeshType = Enum.MeshType.Sphere; me.Scale = Vector3.new(1.5, 0.6, 1.05); me.Parent = a
	local b = p(Vector3.new(1, 1, 1), Color3.fromRGB(176, 92, 80), CFrame.new(0.1, 0.36, 0)); me = me:Clone(); me.Scale = Vector3.new(1.05, 0.5, 0.7); me.Parent = b
	p(Vector3.new(1.1, 0.2, 0.2), Color3.fromRGB(226, 214, 190), CFrame.new(-0.85, 0.28, 0) * CFrame.Angles(0, 0.2, 0.1), Enum.PartType.Cylinder)
	p(Vector3.new(0.32, 0.32, 0.32), Color3.fromRGB(226, 214, 190), CFrame.new(-1.4, 0.24, 0.1))
	return m
end
U.presas = {}                                                              -- modelo -> {ctrl, esp, quem}
local function cair(m, P)
	if P.caido then return end; P.caido = true
	m:SetAttribute("Estado", "Morto"); m:SetAttribute("Derrotado", workspace:GetServerTimeNow())
	P.c:parar(); local e = C.caca.especies[P.esp]
	m:SetAttribute("Estado", "Morto")
	pcall(function() P.c.anim:acao(e.cai, 0.1) end)
	task.delay(e.caiSeg, function() if P.caido then pcall(function() P.c.anim:base(e.caido, 0.2) end) end end)
	local quem = P.quem; local plr = quem and Players:GetPlayerByUserId(quem); local n = e.carne
	log(string.format("[CACA] %s caiu; quem derrotou: %s", m.Name, tostring(quem)))
	local pr
	if plr then
		pr = Instance.new("ProximityPrompt"); pr.Name = "PegarCarne"; pr.ActionText = "Pegar carne"; pr.ObjectText = e.nome; pr.HoldDuration = 0.6; pr.MaxActivationDistance = 12; pr.RequiresLineOfSight = false
		pr:SetAttribute("SoPara", quem); pr.Parent = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
		pr.Triggered:Connect(function(p)
			if p.UserId ~= quem or P.pego or not P.caido then return end
			if not R.darItem(quem, "carne", n, "carne de " .. P.esp) then return end   -- dados ainda nao carregaram: a carne continua la
			P.pego = true; pr.Enabled = false; U.mostrar(quem); aviseCliente(p, m, "carne", n)
		end)
	end
	local ate = os.clock() + (plr and C.caca.corpoSeg or C.caca.corpoSemDono)
	while os.clock() < ate and not P.pego do task.wait(0.5) end
	if P.pego then task.wait(1.5) end
	if pr then pr:Destroy() end
	local pai = m.Parent; m.Parent = nil
	task.wait(C.caca.volta)
	if not pai or not pai.Parent then return end
	m:PivotTo(P.casa); m:SetAttribute("Vida", e.vida); m:SetAttribute("Derrotado", nil); m:SetAttribute("Estado", nil); m:SetAttribute("UltimoCombate", nil); m.Parent = pai
	P.quem = nil; P.pego = nil; P.caido = nil
	P.c.ativo = true; P.c.anim:pararTudo(0); P.c:iniciar(); log("[CACA] " .. m.Name .. " voltou ao habitat")
end
function U.ferirPresa(m, valor, fonte)
	local P = U.presas[m]; if not P or P.caido or type(valor) ~= "number" or valor ~= valor or valor <= 0 then return 0 end
	local L = typeof(fonte) == "Instance" and K.lobos[fonte]
	local plr = typeof(fonte) == "Instance" and (Players:GetPlayerFromCharacter(fonte) or Players:GetPlayerFromCharacter(fonte.Parent)) or nil
	P.quem = L and (L.dono and L.donoUid or nil) or plr and plr.UserId or nil   -- quem deu o golpe que derrubou
	local v = math.max(0, (m:GetAttribute("Vida") or 0) - valor); m:SetAttribute("Vida", v)
	if v <= 0 then task.spawn(cair, m, P) end
	return valor
end
local function prepararPresas()
	local raiz = workspace; for _, n in ipairs(C.caca.pasta) do raiz = raiz and raiz:WaitForChild(n, 20) end
	local pastaIA = raiz and raiz:FindFirstChild("IA"); local ctl = pastaIA and pastaIA:FindFirstChild("Controlador"); if not ctl then log("[CACA] piloto da fauna nao achado"); return end
	local t0 = os.clock(); while not pastaIA:GetAttribute("Pronto") and os.clock() - t0 < 60 do task.wait(0.5) end
	local n = 0
	for _, c in ipairs(require(ctl).todos) do
		local m, e = c.m, C.caca.especies[c.especie]
		if e and m.Parent and m:IsDescendantOf(raiz) and not U.presas[m] then
			U.presas[m] = {c = c, esp = c.especie, casa = c.casa}
			m:SetAttribute("VidaMax", e.vida); m:SetAttribute("Vida", e.vida)
			local fn = Instance.new("BindableFunction"); fn.Name = "ReceberDano"; fn.OnInvoke = function(valor, _, fonte) return U.ferirPresa(m, valor, fonte) end; fn.Parent = m
			m:SetAttribute("Criatura", true); n += 1
		end
	end
	log("[CACA] presas com vida: " .. n)
end

-- ------------------------------------------------------------------ ciclo
local passeio, fomeSalva = {}, {}
function U.passo(dt)
	for _, plr in ipairs(Players:GetPlayers()) do
		local uid = plr.UserId; local reg, L = regDe(uid), loboDe(uid)
		if reg and L then
			if not valido(reg.d.cuida) then reg.d.cuida = U.novo(); R.mudou(uid, "cuidado do lobo") end
			local c = reg.d.cuida; local fora = L.estado ~= "Refugio" and L.estado ~= "Retirado"
			if fora then                                                          -- fome: so com o jogador no jogo e o lobo com ele
				local antes = U.fome(c.sac)
				c = copia(c); c.sac = math.max(0, c.sac - 100 * dt / C.fome.duraSeg)
				if c.sac <= 0 then c.jeito.Desconfiado = math.min(C.jeito.max, num(c.jeito.Desconfiado, 0) + C.jeito.passo * dt / C.jeito.abandonoSeg) end
				reg.d.cuida = c
				fomeSalva[uid] = (fomeSalva[uid] or 0) + dt; if fomeSalva[uid] >= C.fome.gravaSeg then fomeSalva[uid] = 0; R.sujar(uid) end
				if U.fome(c.sac) ~= antes and U.fome(c.sac) ~= "Satisfeito" then aviseCliente(plr, L.modelo, "fome", U.fome(c.sac)) end
			end
			local h = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); local p = passeio[uid]
			if h then
				if p and fora and L.vida > 0 and (h.Position - L.modelo:GetPivot().Position).Magnitude <= 60 then
					local d = plano(h.Position - p.pos).Magnitude; if d > 2 and d <= 200 then p.soma += d end
					if p.soma >= C.vinculo.passeioStuds then p.soma -= C.vinculo.passeioStuds; U.ganhar(uid, "pas") end
				end
				passeio[uid] = {pos = h.Position, soma = p and p.soma or 0}
			end
			U.mostrar(uid)
		end
	end
end
function U.iniciar(ctx)
	R, K, log, loboDe, aviseCliente = ctx.R, ctx.K, ctx.log, ctx.loboDe, ctx.avise
	Players.PlayerRemoving:Connect(function(p)
		local uid = p.UserId; passeio[uid] = nil; visivel[uid] = nil; nomeando[uid] = nil
		if fomeSalva[uid] then fomeSalva[uid] = nil; R.sujar(uid) end
	end)
	task.spawn(function() while true do local t = os.clock(); task.wait(C.passo); local ok, e = pcall(U.passo, os.clock() - t); if not ok then log("[CUIDADO] passo: " .. tostring(e)) end end end)
	task.spawn(function() local ok, e = pcall(prepararPresas); if not ok then log("[CACA] erro: " .. tostring(e)) end end)
end
function U.abaixar(pts)                                                    -- golpe em presa baixa: os mesmos pontos, tambem 2 e 4 studs mais embaixo
	local r = table.clone(pts); for _, p in ipairs(pts) do table.insert(r, p - Vector3.new(0, 2, 0)); table.insert(r, p - Vector3.new(0, 4, 0)) end
	return r
end
function U.teste(plr, a, b, c, d)                                          -- so o gancho de teste do Studio chama
	local uid = plr.UserId; local L = loboDe(uid)
	if a == "dados" then local x, reg = cuida(uid); return x, reg and reg.d.itens and reg.d.itens.carne
	elseif a == "por" then return mudar(uid, function(x) for k, v in pairs(b) do x[k] = v end end, c == true, "teste")
	elseif a == "passo" then U.passo(b) return true
	elseif a == "ganhar" then return U.ganhar(uid, b)
	elseif a == "juntar" then return U.juntar(b, c, d)
	elseif a == "limpar" then return U.limpar(b)
	elseif a == "ferir" then return U.ferirPresa(b, c, d)
	elseif a == "bonus" then return L and U.bonusDano(L, b)
	elseif a == "lobo" then return L and {modelo = L.modelo, vel = L.velMult, dano = L.danoMult, gesto = L.gesto and L.gesto.nome, fase = L.gesto and L.gesto.fase, jeito = L.jeito, seguindo = L.seguindo, estado = L.estado}
	elseif a == "presas" then local r = {}; for m, P in pairs(U.presas) do table.insert(r, {m = m, vida = m:GetAttribute("Vida"), caido = P.caido, quem = P.quem, estado = m:GetAttribute("Estado"), noMapa = m.Parent ~= nil}) end return r
	elseif a == "volta" then C.caca.volta = b; return true end
end
return U
