-- LoboMontaria_Cliente (LocalScript em StarterPlayer.StarterPlayerScripts do place isolado Testes-loboancestral)
-- Fonte: BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/LoboMontaria_Cliente.luau.
-- r3 (26/11/2026, montaria reprovada pelo usuario: subida contorcida, flutuando, sem balanco na marcha, sem o salto).
-- CAUSA medida no Play: o cavaleiro seguia Coluna2.TransformedWorldCFrame, que no Roblox devolve SEMPRE a pose de repouso
-- (anim - repouso = 0,000 em todas as fases, ate no Salto, no servidor e no cliente). O dorso usado era "congelado".
-- Agora (todos os clientes, para qualquer cavaleiro; so VISUAL, o servidor continua dono da regra):
--  (1) DORSO ANIMADO calculado: faixas que tocam no Animator do lobo (id -> clipe por ReplicatedStorage.LoboAncestral.
--      MapaAnimacoes) + os dados dos clipes (AdaptadorLobo): Raiz->Pelve->Coluna1->Coluna2 com tempo, peso e prioridade
--      de cada faixa, como o Animator mistura. E a pose que o lobo mostra na tela.
--  (2) MONTADO: o quadril fica preso ao dorso animado (mesma relacao do cavaleiro de teste do Blender, M4 aprovado),
--      entao sobe/desce/inclina com a passada, a corrida e o salto. Tronco/cabeca/bracos reagem (mola suave) a aceleracao,
--      a curva, ao pouso e a marcha (repouso/trote/corrida/ataques).
--  (3) SUBIR/DESCER: caminho do Blender (CavaleiroLobo) no TEMPO DA FAIXA Montar/Desmontar do lobo (mesma fase), comecando
--      de onde o personagem esta e terminando de pe no chao real (mesmo calculo do servidor): sem teleporte nem estalo.
--  O personagem fica preso por uma Weld (MontariaSolda) ao RootPart do lobo; aqui so o C0 dela e as juntas R15 mudam.
--  Entrada do dono: WASD pela camera, Shift corre, Espaco pula, E desce; poderes no LoboKit_Cliente.
local Players = game:GetService("Players"); local RS = game:GetService("RunService"); local UIS = game:GetService("UserInputService")
local Rep = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer
local AREA = workspace:WaitForChild("Fauna_LoboAncestral")   -- 12/12: pasta do jogo (antes Teste_LoboAncestral)
local PASTA = Rep:WaitForChild("LoboAncestral")
local CFG = require(PASTA:WaitForChild("ConfigKitLobo"))
local MC = CFG.Montaria
local RAIZ = CFrame.new(MC.raiz)
local AJUSTE = CFrame.new(0, MC.cavaleiro_dy or 0, 0)
local LT_REF = 0.4                                               -- altura do LowerTorso (escala 1) com que o assento foi medido (26/11)
local Ad = require(PASTA:WaitForChild("AdaptadorLobo")); Ad.forcarConvencao = true
local pasta = PASTA:WaitForChild("Montaria", 30)
local Cmd, Ent = pasta and pasta:WaitForChild("Comando", 10), pasta and pasta:WaitForChild("Entrada", 10)
local Aviso = pasta and pasta:WaitForChild("Aviso", 10)
local CAV = PASTA:WaitForChild("CavaleiroLobo", 30); CAV = CAV and require(CAV)
-- 27/11 (piloto de clipes publicados, 2 clientes reais): o 1o uso de cada clipe publicado ficava ~0,3-0,7 s com Length 0 no
-- cliente (asset baixando) e a subida comecava atrasada. Pre-carrega os clipes publicados assim que o jogador entra.
task.spawn(function()
	local mod = PASTA:WaitForChild("ClipesPublicadosLobo", 10)
	local ok, pub = pcall(function() return mod and require(mod) end)
	if not (ok and type(pub) == "table") then return end
	local lista, nomeDe = {}, {}
	for nome, id in pairs(pub) do local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. tostring(id); table.insert(lista, a); nomeDe[a.AnimationId] = nome end
	-- roda em segundo plano (nao segura a entrada do jogador); falha de carregamento vai para o Output e para o atributo
	local falhas = {}
	local ok2, err = pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(lista, function(id, estado)
			if estado ~= Enum.AssetFetchStatus.Success then table.insert(falhas, tostring(nomeDe[id] or id) .. "=" .. estado.Name) end
		end)
	end)
	if not ok2 then table.insert(falhas, "PreloadAsync: " .. tostring(err)) end
	lp:SetAttribute("LoboClipesPreCarregados", #lista - #falhas)
	if #falhas > 0 then warn("[LoboMontaria] clipes publicados que nao carregaram: " .. table.concat(falhas, ", ")) end
end)

-- ------------------------------------------------------------------ (1) dorso animado
local mapa = {}
local function lerMapa()
	local f = PASTA:FindFirstChild("MapaAnimacoes")
	if f then for _, v in ipairs(f:GetChildren()) do mapa[v.Name] = v.Value end end
end
PASTA.ChildAdded:Connect(function(c) if c.Name == "MapaAnimacoes" then c.ChildAdded:Connect(function(v) mapa[v.Name] = v.Value end); lerMapa() end end)
if PASTA:FindFirstChild("MapaAnimacoes") then PASTA.MapaAnimacoes.ChildAdded:Connect(function(v) mapa[v.Name] = v.Value end) end
lerMapa()
local CADEIA = {"Raiz", "Pelve", "Coluna1", "Coluna2"}
local cav = {}                                                   -- [lobo] = {acao, desde, snap, ...}
local estadoLobo = {}                                            -- [lobo] = {ossos, an, rp, ...} (procurado ate chegar: streaming)
local function estadoDe(lobo)
	local st = estadoLobo[lobo]
	if st and st.ossos.Coluna2 and st.ossos.Coluna2.Parent then return st end
	local ossos = {}
	for _, d in ipairs(lobo:GetDescendants()) do if d:IsA("Bone") then for _, n in ipairs(CADEIA) do if d.Name == n then ossos[n] = d end end end end
	local ac = lobo:FindFirstChildOfClass("AnimationController"); local an = ac and ac:FindFirstChildOfClass("Animator")
	if not (ossos.Coluna2 and an and ossos.Raiz and ossos.Raiz.Parent:IsA("BasePart")) then return nil end
	st = {ossos = ossos, an = an, rp = ossos.Raiz.Parent, lean = Vector2.zero, base = "Repouso"}
	estadoLobo[lobo] = st
	return st
end
AREA.ChildRemoved:Connect(function(m) estadoLobo[m] = nil; cav[m] = nil end)   -- 24/12 revisao: nao guarda lobo que ja saiu
-- 24/12 revisao: prepara os clipes da marcha antes de montar, um por vez (eram abertos no quadro em que o jogador sentava: travadinha)
task.spawn(function()
	while true do
		task.wait(3)
		local tem = false
		for _, m in ipairs(AREA:GetChildren()) do if m:GetAttribute("DonoUserId") == lp.UserId and m:GetAttribute("PodeMontar") ~= false then tem = true; break end end
		if tem then break end
	end
	for _, n in ipairs({"Repouso", "Andar", "Trote", "Corrida"}) do pcall(Ad.clipe, n); task.wait(0.5) end
end)
local function amostra(c, osso, t)
	local n = c.quadros; local x = t * c.fps; local i0 = math.floor(x); local u = x - i0
	local i1
	if c.loop then i0 = i0 % n; i1 = (i0 + 1) % n else i0 = math.clamp(i0, 0, n - 1); i1 = math.min(i0 + 1, n - 1) end
	return Ad.cframe(c, osso, i0, true):Lerp(Ad.cframe(c, osso, i1, true), u)
end
local function faixasDe(st)
	local l = {}
	for _, tr in ipairs(st.an:GetPlayingAnimationTracks()) do
		local nome = mapa[tr.Animation.AnimationId]
		if nome and tr.WeightCurrent > 0.001 then
			local ok, c = pcall(Ad.clipe, nome)
			if ok and c then table.insert(l, {nome = nome, c = c, t = tr.TimePosition, w = tr.WeightCurrent, pr = tr.Priority.Value}) end
		end
	end
	table.sort(l, function(a, b) return a.pr < b.pr end)
	return l
end
-- transform de um osso como o Animator mistura: por prioridade (a maior cobre a menor pelo peso), media pelo peso no nivel
local function transformDe(osso, faixas)
	local res, i = CFrame.identity, 1
	while i <= #faixas do
		local pr = faixas[i].pr; local acc, sw = nil, 0
		while i <= #faixas and faixas[i].pr == pr do
			local f = faixas[i]; local c = f.c
			if c.ossos[osso] and not (c.parcial and not c.parcial[osso]) then
				local T = amostra(c, osso, f.t)
				if acc then acc = acc:Lerp(T, f.w / (sw + f.w)) else acc = T end
				sw += f.w
			end
			i += 1
		end
		if acc then res = res:Lerp(acc, math.min(1, sw)) end
	end
	return res
end
local function dorsoAnimado(st, faixas)
	local cf = st.rp.CFrame
	for _, n in ipairs(CADEIA) do local b = st.ossos[n]; cf = cf * b.CFrame * transformDe(n, faixas) end
	return cf
end
-- dorso em REPOUSO pela cadeia (bone.CFrame sem Transform). Medido 26/11: no cliente o WorldCFrame do osso ja vem animado,
-- entao ele NAO serve de referencia de repouso (o delta dava identidade e o cavaleiro nao acompanhava o balanco nem o salto)
local function dorsoRepouso(st)
	local cf = st.rp.CFrame
	for _, n in ipairs(CADEIA) do cf = cf * st.ossos[n].CFrame end
	return cf
end

-- ------------------------------------------------------------------ cavaleiro (dados do Blender)
local ORDEM = {"LowerTorso", "UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"}
local TRONCO = {UpperTorso = 1, Head = 0.5, LeftUpperArm = 1, LeftLowerArm = 1, LeftHand = 1, RightUpperArm = 1, RightLowerArm = 1, RightHand = 1}
-- r6 (27/11, usuario: cavaleiro rigido no pulo; "reacao por fase"): curvas em graus pelo tempo do clipe Salto (marcadores
-- Impulso 0,3; Decolagem 0,42; Aterrissagem 0,9; compressao ate ~1,1; Recuperado 1,45). [PROPOSTA]
--  tronco: + = para a frente (preparo acompanha o agachar, impulso inclina, voo alivia, contato comprime, recupera)
--  perna: joelho fecha (canela para tras, pernas firmam no flanco); braco: para a frente (maos para o pescoco); abre: para fora
local SALTO_CLIPE = MC.pulo_clipe or "Salto"
local R6_TRONCO = {{0, 0}, {0.3, 9}, {0.42, 16}, {0.72, 7}, {0.9, 3}, {1.02, 17}, {1.18, 9}, {1.45, 0}}
local R6_PERNA = {{0, 0}, {0.3, 8}, {0.42, 14}, {0.9, 12}, {1.02, 20}, {1.2, 8}, {1.45, 0}}
local R6_BRACO = {{0, 0}, {0.3, 6}, {0.42, 16}, {0.72, 9}, {0.9, 12}, {1.02, 22}, {1.2, 10}, {1.45, 0}}
local R6_ABRE = {{0, 0}, {0.42, 4}, {0.65, 12}, {0.9, 9}, {1.05, 7}, {1.45, 0}}
local BRACO = {LeftUpperArm = -1, LeftLowerArm = -1, LeftHand = -1, RightUpperArm = 1, RightLowerArm = 1, RightHand = 1}   -- sinal: eixo "frente" do codigo = +Z (para tras)
local REACAO_CAV = {{0, 0}, {0.03, 0}, {0.12, 1}, {0.28, -0.3}, {0.50, 0}}   -- 28/11: balanco do cavaleiro na reacao (fracao do pico)
local function curva(k, t)                                       -- interpolacao suave entre os pontos (cosseno)
	if t <= k[1][1] then return k[1][2] end
	for i = 2, #k do
		if t <= k[i][1] then
			local a, b = k[i - 1], k[i]; local u = (t - a[1]) / (b[1] - a[1]); u = (1 - math.cos(u * math.pi)) / 2
			return a[2] + (b[2] - a[2]) * u
		end
	end
	return k[#k][2]
end
local function quat(arr, k) return CFrame.new(0, 0, 0, arr[4 * k + 1], arr[4 * k + 2], arr[4 * k + 3], arr[4 * k + 4]) end
local function idx(a, t) local x = math.clamp(t * CAV.fps, 0, a.n - 1); local i = math.floor(x); return i, math.min(i + 1, a.n - 1), x - i end
local function rotParte(a, parte, t) local r = a.r[parte]; if not r then return nil end; local i, j, u = idx(a, t); return quat(r, i):Lerp(quat(r, j), u) end
local function ltPivo(a, t)                                     -- LowerTorso no espaco do pivo do lobo (repouso)
	local i, j, u = idx(a, t)
	local function p(k) return Vector3.new(a.lt[3 * k + 1], a.lt[3 * k + 2], a.lt[3 * k + 3]) end
	return RAIZ * CFrame.new(p(i):Lerp(p(j), u)) * rotParte(a, "LowerTorso", t)
end
local juntas = {}
local function juntasDe(ch)
	if juntas[ch] then return juntas[ch] end
	local l = {}
	for _, nm in ipairs(ORDEM) do
		local part = ch:FindFirstChild(nm)
		if part then for _, mo in ipairs(part:GetChildren()) do
			if mo:IsA("Motor6D") and mo.Part1 == part then table.insert(l, {nm, mo, mo.Part0}); break end
			if mo.ClassName == "AnimationConstraint" and mo.Attachment1 and mo.Attachment1.Parent == part and mo.Attachment0 then
				table.insert(l, {nm, mo, mo.Attachment0.Parent}); break end
		end end
	end
	juntas[ch] = l; ch.AncestryChanged:Connect(function() if not ch.Parent then juntas[ch] = nil end end)
	return l
end
local function raizDe(ch) local lt = ch:FindFirstChild("LowerTorso"); return lt and lt:FindFirstChild("Root") end
local function hrpParaLT(ch, lt)                                 -- HRP tal que o LowerTorso caia em lt (mesmo calculo do servidor)
	local root = raizDe(ch)
	if root and root:IsA("Motor6D") then return lt * root.C1 * root.C0:Inverse() end
	if root and root.ClassName == "AnimationConstraint" and root.Attachment0 and root.Attachment1 then return lt * root.Attachment1.CFrame * root.Attachment0.CFrame:Inverse() end
	return lt * CFrame.new(0, 0.8, 0)
end
local function ltDeHRP(ch, hrp)
	local root = raizDe(ch)
	if root and root:IsA("Motor6D") then return hrp * root.C0 * root.C1:Inverse() end
	if root and root.ClassName == "AnimationConstraint" and root.Attachment0 and root.Attachment1 then return hrp * root.Attachment0.CFrame * root.Attachment1.CFrame:Inverse() end
	return hrp * CFrame.new(0, -0.8, 0)
end
local filtroChao = RaycastParams.new(); filtroChao.FilterType = Enum.RaycastFilterType.Exclude; filtroChao.RespectCanCollide = true
local function chaoY(pos, lobo)
	local l = {lobo}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(l, pl.Character) end end
	local a = AREA:FindFirstChild("Alvos"); if a then table.insert(l, a) end
	filtroChao.FilterDescendantsInstances = l
	local h = workspace:Raycast(pos + Vector3.new(0, 30, 0), Vector3.new(0, -120, 0), filtroChao)
	return h and h.Position.Y
end
local function suave(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
-- r6: subida (Montar_E/D, 3 s, mesmo relogio da faixa do lobo). Tempo real -> tempo do caminho do Blender: aproximacao e
-- agachar um pouco mais rapidos, IMPULSO + perna por cima do dorso (clipe 1,53-2,0) em ~0,8 s em vez de ~0,45 s. [PROPOSTA]
local MONTAR_T = {{0, 0}, {1.2, 1.4}, {2.3, 2.05}, {3.0, 3.0}}
local MONTAR_CHAO = {1.45, 2.0}                                  -- no tempo do clipe: correcao do chao desfeita durante a subida
local MONTAR_SELA = {1.85, 2.45}                                 -- no tempo do clipe: vai ao ponto do Sentado ao chegar no dorso
local function remapMontar(t)
	for i = 2, #MONTAR_T do
		local a, b = MONTAR_T[i - 1], MONTAR_T[i]
		if t <= b[1] then return a[2] + (b[2] - a[2]) * (t - a[1]) / (b[1] - a[1]) end
	end
	return t
end

-- pose alvo do cavaleiro: LowerTorso no mundo + rotacao no mundo de cada parte
local function tempoAcao(lobo, st, acao)
	for _, tr in ipairs(st.an:GetPlayingAnimationTracks()) do
		if mapa[tr.Animation.AnimationId] == acao then return tr.TimePosition end
	end
	return workspace:GetServerTimeNow() - (lobo:GetAttribute("CavT0") or 0)
end
local function poseAlvo(lobo, st, ch, acao, dt)
	local piv = lobo:GetPivot(); local R = piv - piv.Position
	local a = CAV.acoes[acao]; if not a then return nil end
	local mundo = {}
	if acao == "Sentado" then
		local faixas = faixasDe(st)
		local anim = dorsoAnimado(st, faixas)
		local delta = anim * dorsoRepouso(st):Inverse()                   -- repouso -> animado (mundo)
		local ltRep = piv * AJUSTE * ltPivo(a, 0)
		local ltP = ch:FindFirstChild("LowerTorso")
		local lt = delta * ltRep * CFrame.new(0, ltP and (ltP.Size.Y - LT_REF) / 2 or 0, 0)   -- escala R15: base do quadril na sela
		local dR = delta - delta.Position
		-- reacao do tronco (mola suave): inercia da aceleracao do assento, curva, pouso e postura da marcha
		local p = lt.Position
		local v = st.pAnt and dt > 0 and (p - st.pAnt) / dt or Vector3.zero
		local ac = st.vAnt and dt > 0 and (v - st.vAnt) / dt or Vector3.zero
		st.pAnt, st.vAnt = p, v
		st.acF = (st.acF or Vector3.zero):Lerp(ac, math.min(1, dt * 10))
		local acL = (R:Inverse() * st.acF)                                    -- eixos do lobo (frente = -Z)
		local _, yaw = piv:ToOrientation(); local wy = st.yawAnt and dt > 0 and math.atan2(math.sin(yaw - st.yawAnt), math.cos(yaw - st.yawAnt)) / dt or 0
		st.yawAnt = yaw
		local base, pesoBase, acaoNome = "Repouso", 0, nil
		local salto
		for _, f in ipairs(faixas) do
			if (f.nome == "Andar" or f.nome == "Trote" or f.nome == "Corrida" or f.nome == "Repouso") and f.w > pesoBase then base, pesoBase = f.nome, f.w end
			if f.pr >= Enum.AnimationPriority.Action.Value and f.w > 0.3 then acaoNome = f.nome end
			if f.nome == SALTO_CLIPE and (not salto or f.w > salto.w) then salto = f end
		end
		local wS = salto and math.min(1, salto.w) or 0
		local postura = ({Repouso = 0, Andar = 3, Trote = 6, Corrida = 11})[base] or 0
		if acaoNome and acaoNome ~= "Salto" then postura += 6 end                -- ataque/uivo: firma o corpo para a frente
		-- no pulo a reacao por fase (abaixo) substitui a mola das aceleracoes verticais (o arco real daria um tranco dobrado)
		local pitch = math.clamp(postura + acL.Z * 0.9 + math.max(0, acL.Y) * 0.25 * (1 - 0.85 * wS), -14, 22)   -- graus; + = tronco para a frente
		local roll = math.clamp(-wy * 5 + acL.X * 0.6, -12, 12)
		st.lean = st.lean:Lerp(Vector2.new(pitch, roll), math.min(1, dt * 7))
		local direita = (dR * R).RightVector; local frente = -(dR * R).LookVector
		-- r6: reacao do cavaleiro no PULO, guiada pelo tempo do clipe Salto (quadril continua preso a sela)
		local jT, jP, jB, jA = 0, 0, 0, 0
		if wS > 0.01 then
			local tt = salto.t
			jT = curva(R6_TRONCO, tt) * wS; jP = curva(R6_PERNA, tt) * wS; jB = curva(R6_BRACO, tt) * wS; jA = curva(R6_ABRE, tt) * wS
		end
		st.reacaoPulo = jT
		-- 28/11 reacao do alvo r1: o lobo montado levou golpe (direcao e hora CONFIRMADAS pelo servidor no atributo ReacaoGolpe);
		-- o tronco do cavaleiro balanca como no video aprovado (quadril continua preso a sela): frente = recua 8 graus;
		-- lado E/D = tomba 9 graus para longe do golpe; atraso 0,03 s, pico 0,12, rebote -30% em 0,28, zero em 0,50.
		local rP, rR = 0, 0
		local rg = lobo:GetAttribute("ReacaoGolpe")
		if type(rg) == "string" then
			local dirG, t0 = string.match(rg, "^(%a+)|([%d%.]+)$")
			local k = t0 and curva(REACAO_CAV, workspace:GetServerTimeNow() - tonumber(t0)) or 0
			if dirG == "Frente" then rP = -8 * k elseif dirG == "E" then rR = 9 * k elseif dirG == "D" then rR = -9 * k end
		end
		st.reacaoGolpe = rP ~= 0 and rP or rR
		local inclina = CFrame.fromAxisAngle(direita, -math.rad(st.lean.X + jT + rP)) * CFrame.fromAxisAngle(frente, math.rad(st.lean.Y + rR))
		local joelho = CFrame.fromAxisAngle(direita, -math.rad(jP))                -- canela/pe vao para tras (pernas firmam no flanco)
		local cabeca = CFrame.fromAxisAngle(direita, math.rad(jT * 0.45))          -- cabeca compensa: olhar segue a frente
		for _, nm in ipairs(ORDEM) do
			local q = rotParte(a, nm, 0)
			if q then
				local w = dR * R * q
				local k = TRONCO[nm]
				if k then w = CFrame.identity:Lerp(inclina, k) * w end
				if wS > 0.01 then
					if nm == "LeftLowerLeg" or nm == "LeftFoot" or nm == "RightLowerLeg" or nm == "RightFoot" then w = joelho * w
					elseif nm == "Head" then w = cabeca * w
					elseif BRACO[nm] then w = CFrame.fromAxisAngle(direita, math.rad(jB)) * CFrame.fromAxisAngle(frente, math.rad(jA * BRACO[nm])) * w end
				end
				mundo[nm] = w
			end
		end
		mundo.LowerTorso = lt - lt.Position
		return lt, mundo
	end
	-- subir / descer: caminho do Blender no tempo da faixa do lobo
	local t = math.clamp(tempoAcao(lobo, st, acao), 0, a.dur)
	local montar = string.sub(acao, 1, 6) == "Montar"
	if montar then t = remapMontar(t) end
	local lt = piv * ltPivo(a, t)
	for _, nm in ipairs(ORDEM) do local q = rotParte(a, nm, t); if q then mundo[nm] = R * q end end
	local ltP = ch:FindFirstChild("LowerTorso")
	local sentado = piv * AJUSTE * ltPivo(CAV.acoes.Sentado, 0) * CFrame.new(0, ltP and (ltP.Size.Y - LT_REF) / 2 or 0, 0)
	if montar then
		-- r6 (27/11, medido no Play): o caminho do Blender poe o chao ~1,9 abaixo do chao real; o quadril descia a 0,2 do chao
		-- (cavaleiro "sentado no chao" ao lado do lobo) e depois subia 5 studs em ~0,4 s. Agora: (1) de pe no chao REAL ate o
		-- impulso, correcao desfeita durante a subida; (2) chega no ponto exato do Sentado (antes passava 1,2 da sela e pairava
		-- 0,55 acima dela por ~1 s ate a troca); (3) subida mais lenta (remapMontar).
		local ini = hrpParaLT(ch, piv * ltPivo(a, 0))
		local y = chaoY(ini.Position, lobo)
		if y then
			local hum = ch:FindFirstChildOfClass("Humanoid"); local hrp = ch:FindFirstChild("HumanoidRootPart")
			local dy = (y + (hum and hum.HipHeight or 2) + (hrp and hrp.Size.Y / 2 or 1)) - ini.Y
			lt = lt + Vector3.new(0, dy * (1 - suave((t - MONTAR_CHAO[1]) / (MONTAR_CHAO[2] - MONTAR_CHAO[1]))), 0)
		end
		local fim = piv * ltPivo(a, a.dur)
		lt = lt + (sentado.Position - fim.Position) * suave((t - MONTAR_SELA[1]) / (MONTAR_SELA[2] - MONTAR_SELA[1]))
		local sobra = lt.Y - sentado.Y                                           -- perna por cima: so 45% do que passa da sela
		if sobra > 0 then lt = lt - Vector3.new(0, sobra * 0.55, 0) end
	elseif string.sub(acao, 1, 9) == "Desmontar" then                          -- r6: comeca no ponto exato do Sentado
		local ini = piv * ltPivo(a, 0)
		lt = lt + (sentado.Position - ini.Position) * (1 - suave(t / 0.6))
	end
	if string.sub(acao, 1, 9) == "Desmontar" then                            -- termina de pe no chao REAL (mesmo do servidor)
		local fim = piv * ltPivo(a, a.dur)
		local hrpFim = hrpParaLT(ch, fim)
		local y = chaoY(hrpFim.Position, lobo)
		if y then
			local hum = ch:FindFirstChildOfClass("Humanoid"); local hrp = ch:FindFirstChild("HumanoidRootPart")
			local alt = (hum and hum.HipHeight or 2) + (hrp and hrp.Size.Y / 2 or 1)
			local dy = (y + alt) - hrpFim.Y
			lt = lt + Vector3.new(0, dy * suave((t - (a.dur - 0.6)) / 0.6), 0)
		end
	end
	return lt, mundo
end

-- aplica: Weld (posicao do HRP) e juntas R15 (rotacoes), depois do Animator do avatar e antes da fisica
local function aplicar(ch, lt, mundo)
	local hrp = ch:FindFirstChild("HumanoidRootPart"); if not hrp then return end
	local w = hrp:FindFirstChild("MontariaSolda")
	local hrpCF = hrpParaLT(ch, lt)
	if w and w.Part0 then w.C0 = w.Part0.CFrame:Inverse() * hrpCF; w.C1 = CFrame.identity end
	mundo.HumanoidRootPart = hrpCF - hrpCF.Position
	for _, jm in ipairs(juntasDe(ch)) do
		local nm, mo, part0 = jm[1], jm[2], jm[3]                         -- C0/C1 lidos na hora: a escala R15 muda as juntas
		local C0, C1
		if mo:IsA("Motor6D") then C0, C1 = mo.C0, mo.C1 else C0, C1 = mo.Attachment0.CFrame, mo.Attachment1.CFrame end
		local filho = mundo[nm]
		if nm == "LowerTorso" then mo.Transform = CFrame.identity
		elseif filho then
			local pai = part0 and mundo[part0.Name]
			if pai then mo.Transform = (C0 - C0.Position):Inverse() * pai:Inverse() * filho * (C1 - C1.Position) end
		end
	end
end
-- pose que o personagem esta mostrando agora (para comecar a subida de onde ele esta e trocar de fase sem estalo)
local function poseAtual(ch)
	local lt = ch:FindFirstChild("LowerTorso"); if not lt then return nil end
	local m = {}
	for _, nm in ipairs(ORDEM) do local p = ch:FindFirstChild(nm); if p then m[nm] = p.CFrame - p.Position end end
	return {lt = lt.CFrame, mundo = m}
end
local function misturar(de, lt, mundo, u)
	if not de or u >= 1 then return lt, mundo end
	local r = {}
	for nm, w in pairs(mundo) do r[nm] = de.mundo[nm] and de.mundo[nm]:Lerp(w, u) or w end
	return de.lt:Lerp(lt, u), r
end
local MISTURA = {Montar_E = 0.55, Montar_D = 0.55, Desmontar_E = 0.2, Desmontar_D = 0.2, Sentado = 0.3}

RS.PreSimulation:Connect(function(dt)
	if not CAV then return end
	for _, lobo in ipairs(AREA:GetChildren()) do
		local uid = lobo:IsA("Model") and lobo:GetAttribute("CavaleiroUserId")
		local c = cav[lobo]
		if not uid then if c then cav[lobo] = nil end
		else
			local acao = lobo:GetAttribute("CavAcao")
			local pl = Players:GetPlayerByUserId(uid); local ch = pl and pl.Character
			-- 24/12 revisao (celular): cavaleiro de OUTRO jogador a mais de 200 studs da camera fica na pose da solda do servidor
			local camA = workspace.CurrentCamera
			if uid ~= lp.UserId and camA and (lobo:GetPivot().Position - camA.CFrame.Position).Magnitude > 200 then cav[lobo] = nil; continue end
			local st = estadoDe(lobo)
			if acao and ch and st and ch:FindFirstChild("LowerTorso") and CAV.acoes[acao] then
				if not c or c.acao ~= acao or c.ch ~= ch then
					c = {acao = acao, desde = os.clock(), snap = (c and c.ultimo) or poseAtual(ch), ch = ch}
					cav[lobo] = c
				end
				local lt, mundo = poseAlvo(lobo, st, ch, acao, dt)
				if lt then
					local u = suave((os.clock() - c.desde) / (MISTURA[acao] or 0.25))
					lt, mundo = misturar(c.snap, lt, mundo, u)
					aplicar(ch, lt, mundo)
					c.ultimo = {lt = lt, mundo = mundo}
					if lp:GetAttribute("TESTE_MedirCavaleiro") and acao == "Sentado" then      -- so teste: dorso calculado
						lobo:SetAttribute("_DorsoCalc", dorsoAnimado(st, faixasDe(st)))
					elseif lobo:GetAttribute("_DorsoCalc") then lobo:SetAttribute("_DorsoCalc", nil) end
				end
			end
		end
	end
end)

-- ------------------------------------------------------------------ (2) cavaleiro local: intencao -> servidor
local CELULAR = UIS.TouchEnabled and not UIS.KeyboardEnabled
-- 02/12 (decisao do usuario): no TOQUE, botoes em bloco 2x2 no canto inferior direito, acima do botao de pulo do Roblox
-- (padrao aprovado no Crocodilo), sem a legenda; avisos com a largura da tela. PC: como antes. [PROVISORIO]
local TextService = game:GetService("TextService")
local function ehToque()
	if lp:GetAttribute("TesteForcarPC") == true then return false end   -- 12/12 lote "HUD no PC": teste da tela do PC dentro do emulador
	return UIS.TouchEnabled and (not UIS.KeyboardEnabled or UIS.PreferredInput == Enum.PreferredInput.Touch)
end
-- 02/12 Lote A (decisao do usuario, padrao do Crocodilo): no TOQUE o canto direito e o botao de PULO do Roblox com Correr
-- e Passo redondos em arco em volta. Geometria do pulo = regra do TouchJump do Roblox. [PROVISORIO]
local function arcoToque(vp)
	local js = math.min(vp.X, vp.Y) <= 500 and 70 or 120
	local cx = js <= 70 and 60 or 110                        -- centro do pulo, px a partir da direita
	local cy = js <= 70 and 55 or 150                        -- centro do pulo, px a partir de baixo
	local r = js / 2 + 14 + 28                               -- raio do arco (botoes redondos de 56; folga 14: o pulo do Roblox e um quadrado)
	local topoArco = cy + r * math.sin(math.rad(120)) + 28   -- topo do botao mais alto (Passo a 120 graus)
	return cx, cy, r, topoArco
end
-- 02/12 r2 (decisao do usuario "mais organizacao": GRADE igual ao Crocodilo, so icone): colunas alinhadas a direita.
-- Coluna 0 = pulo do Roblox (centro cx); fileira de baixo = Correr | Passo | PULO; fileira 0 = Investida | Garra | MORDIDA (64);
-- fileira 1 = Uivo | Salto. Botoes quadrados arredondados de 52 (Mordida 64), vao >= 8. Mesma conta no LoboMontaria_Cliente.
local function gradeToque(vp)
	local js = math.min(vp.X, vp.Y) <= 500 and 70 or 120
	local cx = js <= 70 and 60 or 110                        -- centro do pulo, px a partir da direita
	local cy = js <= 70 and 55 or 150                        -- centro do pulo, px a partir de baixo
	local B, G, M = 52, 8, 64                                -- botao, vao, Mordida
	local c1 = cx + js / 2 + G + B / 2                       -- coluna 1 (Passo / Garra / Salto)
	local c2 = c1 + B + G                                    -- coluna 2 (Correr / Investida / Uivo)
	local base = cy + js / 2 + 10                            -- fundo da fileira 0 (acima do pulo)
	return {c0 = cx, c1 = c1, c2 = c2, rb = cy, r0 = base + M / 2, r1 = base + M + G + B / 2, B = B, M = M,
		topo = base + M + G + B, esq = c2 + B / 2}           -- topo da grade e borda esquerda (px a partir de baixo/direita)
end
local correrToque = false
local marcarPasso = nil                                         -- 24/12 revisao: o Ctrl acende o botao Passo como o clique
local passoLigado = false                                         -- r4: PASSO montado (Ctrl alterna; botao no celular)
local gui, aviso
local function meuLobo() for _, m in ipairs(AREA:GetChildren()) do if m:IsA("Model") and m:GetAttribute("CavaleiroUserId") == lp.UserId then return m end end end
local function montado() local m = meuLobo(); return m and m:GetAttribute("FaseMontaria") == "montado" end
local function hud(on)
	if on and not gui then
		gui = Instance.new("ScreenGui"); gui.Name = "HUD_MontariaLobo"; gui.ResetOnSpawn = false
		local toque = ehToque()
		-- 12/12 lote "HUD no PC" (decisao do usuario: icones com a letra): sem a faixa de texto; no PC os mesmos botoes do
		-- celular com a tecla no canto (Shift, Ctrl, E), Correr e Passo logo acima da fileira de poderes. Clicar tambem funciona.
		do
			-- 02/12 Lote A (padrao do Crocodilo, decisao do usuario): Correr e Passo redondos em arco em volta do botao de PULO
			-- do Roblox (que pula o LOBO, ver JumpRequest); Descer em pilula no alto a direita. [PROVISORIO]
			local COR_DESL, COR_LIG = Color3.fromRGB(30, 40, 34), Color3.fromRGB(60, 140, 75)
			-- 12/12 lote "HUD montado" (decisoes do usuario): Correr e Passo com DESENHO, iguais aos botoes de poder (sem texto);
			-- Descer no mesmo lugar, em couro e madeira, com seta para baixo. Desenhos por codigo (IconesLobo), nenhum asset.
			local okIc, ICONES = pcall(function()
				local kc = script.Parent and script.Parent:WaitForChild("LoboKit_Cliente", 5)
				return require(kc:WaitForChild("IconesLobo", 5))
			end)
			if not okIc then ICONES = nil end
			local COR_ICONE = Color3.fromRGB(235, 240, 215)
			local function desenho(b, nome, txt, tam)
				local c = ICONES and ICONES.conteudo(nome)
				if c then
					local ic = Instance.new("ImageLabel"); ic.Name = "Icone"; ic.ImageContent = c; ic.ImageColor3 = COR_ICONE
					ic.BackgroundTransparency = 1; ic.AnchorPoint = Vector2.new(0.5, 0.5); ic.Position = UDim2.fromScale(0.5, 0.5)
					ic.Size = tam; ic.Parent = b; if b:IsA("TextButton") then b.Text = "" end
				elseif b:IsA("TextButton") then b.Text = txt end            -- sem EditableImage: nome curto
			end
			local function tecla(b, t)                                      -- PC: tecla no canto do botao
				local tk = Instance.new("TextLabel"); tk.Name = "Tecla"; tk.Text = t; tk.Size = UDim2.fromOffset(#t > 1 and 30 or 16, 14)
				tk.AnchorPoint = Vector2.new(1, 1); tk.Position = UDim2.new(1, -2, 1, -2); tk.BackgroundColor3 = Color3.fromRGB(44, 30, 20)
				tk.BackgroundTransparency = 0.1; tk.TextColor3 = COR_ICONE; tk.Font = Enum.Font.GothamBold; tk.TextSize = 10; tk.ZIndex = 4
				Instance.new("UICorner", tk).CornerRadius = UDim.new(0, 4); tk.Parent = b
			end
			local function redondo(nome, icone, txt, fn)
				local b = Instance.new("TextButton"); b.Name = nome; b.Size = UDim2.new(0, 52, 0, 52)   -- r2: quadrado da grade
				b.BackgroundColor3 = COR_DESL; b.BackgroundTransparency = 0.15; b.TextColor3 = Color3.new(1, 1, 1)
				b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.AutoButtonColor = false
				desenho(b, icone, txt, UDim2.fromScale(0.68, 0.68))
				Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
				if not toque then tecla(b, nome == "Btn_Correr" and "Shift" or "Ctrl") end
				local st = Instance.new("UIStroke"); st.Thickness = 2; st.Color = Color3.fromRGB(150, 230, 150); st.Transparency = 0.6; st.Parent = b
				b.Activated:Connect(function() fn(b, st) end); b.Parent = gui; return b
			end
			local function marcar(b, st, on) b.BackgroundColor3 = on and COR_LIG or COR_DESL; st.Transparency = on and 0 or 0.6 end
			local bCorrer = redondo("Btn_Correr", "correr", "Correr", function(b, st) correrToque = not correrToque; marcar(b, st, correrToque) end)
			local bPasso = redondo("Btn_Passo", "passo", "Passo", function(b, st) passoLigado = not passoLigado; marcar(b, st, passoLigado) end)
			marcarPasso = function() local st = bPasso:FindFirstChildOfClass("UIStroke"); if bPasso.Parent and st then marcar(bPasso, st, passoLigado) end end
			local bDescer = Instance.new("TextButton"); bDescer.Name = "Btn_Descer"; bDescer.Size = UDim2.new(0, 64, 0, 48)
			bDescer.BackgroundColor3 = Color3.fromRGB(74, 50, 32); bDescer.BackgroundTransparency = 0.08; bDescer.TextColor3 = COR_ICONE   -- moldura de couro (mochila)
			bDescer.Font = Enum.Font.GothamBold; bDescer.TextSize = 15; bDescer.AutoButtonColor = false; bDescer.Text = ""
			local tabua = Instance.new("Frame"); tabua.Name = "Madeira"; tabua.BackgroundColor3 = Color3.fromRGB(58, 42, 28)   -- placa de madeira por dentro, como os espacos da mochila
			tabua.BorderSizePixel = 0; tabua.Size = UDim2.new(1, -10, 1, -10); tabua.Position = UDim2.fromOffset(5, 5); tabua.Active = false; tabua.Parent = bDescer
			Instance.new("UICorner", tabua).CornerRadius = UDim.new(0, 8)
			local veio = Instance.new("UIStroke"); veio.Thickness = 1; veio.Color = Color3.fromRGB(110, 84, 56); veio.Transparency = 0.3; veio.Parent = tabua
			desenho(tabua, "descer", "Descer", UDim2.fromOffset(28, 28))
			if not tabua:FindFirstChild("Icone") then tabua:Destroy(); bDescer.Text = "Descer" end   -- sem EditableImage: so o nome
			if not toque then tecla(bDescer, "E") end
			Instance.new("UICorner", bDescer).CornerRadius = UDim.new(0, 12)
			local stD = Instance.new("UIStroke"); stD.Thickness = 1.5; stD.Color = Color3.fromRGB(112, 104, 94); stD.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; stD.Parent = bDescer   -- aro de ferro
			bDescer.Activated:Connect(function() if Cmd then Cmd:FireServer("desmontar") end end); bDescer.Parent = gui
			local function posicionar()
				local vp = workspace.CurrentCamera.ViewportSize
				bDescer.Position = UDim2.new(1, -80, 0, 8)                -- mesma borda direita de antes (16 px)
				if toque then
					local g = gradeToque(vp)                              -- r2: fileira de baixo = Correr | Passo | PULO
					bPasso.Position = UDim2.new(1, -g.c1 - g.B / 2, 1, -g.rb - g.B / 2)
					bCorrer.Position = UDim2.new(1, -g.c2 - g.B / 2, 1, -g.rb - g.B / 2)
				else                                                      -- PC: mesma conta da fileira do LoboKit_Cliente (48 px, vao 8, margem 16)
					local B, G, MG = 48, 8, 16
					local esq = vp.X - MG - (5 * B + 4 * G)
					local fundo = ((vp.X / 2 + 118 > esq) and 46 or MG) + B + G
					bPasso.Size = UDim2.fromOffset(B, B); bCorrer.Size = UDim2.fromOffset(B, B)
					bPasso.Position = UDim2.new(1, -MG - B, 1, -fundo - B)
					bCorrer.Position = UDim2.new(1, -MG - 2 * B - G, 1, -fundo - B)
				end
			end
			posicionar()
			local cx = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(posicionar)
			gui.Destroying:Connect(function() cx:Disconnect() end)
		end
		gui.Parent = lp:WaitForChild("PlayerGui")
	elseif not on and gui then gui:Destroy(); gui = nil; correrToque = false; passoLigado = false; marcarPasso = nil end
end
if Aviso then
	Aviso.OnClientEvent:Connect(function(txt)
		if not aviso then
			local g = Instance.new("ScreenGui"); g.Name = "AvisoMontariaLobo"; g.ResetOnSpawn = false; g.Parent = lp:WaitForChild("PlayerGui")
			aviso = Instance.new("TextLabel"); aviso.Size = UDim2.new(0, 420, 0, 34); aviso.Position = UDim2.new(0.5, -210, 0.62, 0)
			aviso.BackgroundColor3 = Color3.fromRGB(60, 20, 10); aviso.BackgroundTransparency = 0.25; aviso.TextColor3 = Color3.new(1, 0.9, 0.8)
			aviso.Font = Enum.Font.GothamBold; aviso.TextSize = 18; Instance.new("UICorner", aviso).CornerRadius = UDim.new(0, 8); aviso.Parent = g
		end
		local vp = workspace.CurrentCamera.ViewportSize; local w = math.min(420, vp.X - 24)   -- 02/12: cabe na tela
		local toque = ehToque()
		if toque and vp.X > vp.Y then w = math.min(w, 2 * (vp.X / 2 - 200)) end   -- deitado: nao cobre a coluna da direita
		local h = math.max(34, TextService:GetTextSize(tostring(txt), 18, Enum.Font.GothamBold, Vector2.new(w - 16, 200)).Y + 12)
		aviso.TextWrapped = true; aviso.Size = UDim2.new(0, w, 0, h)
		aviso.Position = toque and UDim2.new(0.5, -w / 2, 0, 144) or UDim2.new(0.5, -w / 2, 0.62, 0)   -- toque: no alto, abaixo do aviso do Finalizar
		aviso.Text = tostring(txt); aviso.Visible = true
		local marca = os.clock(); aviso:SetAttribute("Marca", marca)
		task.delay(2.2, function() if aviso:GetAttribute("Marca") == marca then aviso.Visible = false end end)
	end)
end
-- 02/12 Lote B: o servidor manda o ARREMESSO quando o lobo montado tomba. O cliente do cavaleiro (dono da fisica do
-- personagem) solta a solda, deixa o corpo mole (PlatformStand), aplica a velocidade e levanta sozinho depois de
-- ~tChao no chao. Sem dano (nada aqui mexe na vida). [PROVISORIO]
local Arremesso = pasta and pasta:WaitForChild("Arremesso", 10)
if Arremesso then
	-- r2: voo em ARCO ate o ponto de pouso calculado pelo servidor (distancia sempre igual), tombando no ar ate deitar;
	-- no chao fica de corpo mole (PlatformStand) e levanta sozinho depois de tChao. Sem dano.
	Arremesso.OnClientEvent:Connect(function(alvo, tChao, tVoo)
		local c = lp.Character; local hrp = c and c:FindFirstChild("HumanoidRootPart"); local hum = c and c:FindFirstChildOfClass("Humanoid")
		if not (hrp and hum) or typeof(alvo) ~= "Vector3" then return end
		local w = hrp:FindFirstChild("MontariaSolda"); if w then w:Destroy() end
		hrp.Anchored = false; hum.PlatformStand = true
		local p0 = hrp.Position; local voo = math.clamp(tonumber(tVoo) or 0.5, 0.2, 1.5); local tempo = math.clamp(tonumber(tChao) or 1, 0.3, 3)
		local h = Vector3.new(alvo.X - p0.X, 0, alvo.Z - p0.Z)
		local eixo = h.Magnitude > 0.1 and Vector3.yAxis:Cross(h.Unit) or Vector3.xAxis   -- tomba para o lado do voo
		local _, ry = hrp.CFrame:ToOrientation(); local rot0 = CFrame.Angles(0, ry, 0)
		local t0 = os.clock(); local con
		con = RS.Heartbeat:Connect(function()
			if not hrp.Parent then con:Disconnect(); return end
			local u = math.clamp((os.clock() - t0) / voo, 0, 1)
			local pos = p0:Lerp(alvo, u) + Vector3.new(0, 3 * 4 * u * (1 - u), 0)
			hrp.CFrame = CFrame.fromAxisAngle(eixo, math.rad(85) * u) * rot0 + pos
			hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero
			if u >= 1 then con:Disconnect() end
		end)
		task.delay(voo + tempo, function()
			if hum.Parent and not (meuLobo() and montado()) then hum.PlatformStand = false; hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
		end)
	end)
end
local ultPulo = 0
UIS.JumpRequest:Connect(function()   -- 02/12 Lote A: botao de pulo do Roblox (toque) pula o LOBO montado
	if not (Cmd and ehToque() and montado()) then return end
	if os.clock() - ultPulo < 0.35 then return end
	ultPulo = os.clock(); Cmd:FireServer("pular")
end)
UIS.InputBegan:Connect(function(io, gp)
	if gp or not Cmd or not meuLobo() then return end
	if io.KeyCode == Enum.KeyCode.E then Cmd:FireServer("desmontar")
	elseif io.KeyCode == Enum.KeyCode.Space and montado() then Cmd:FireServer("pular")
	elseif (io.KeyCode == Enum.KeyCode.LeftControl or io.KeyCode == Enum.KeyCode.RightControl) and montado() then passoLigado = not passoLigado; if marcarPasso then marcarPasso() end end
end)
local KC = Enum.KeyCode
local function dirTeclado()
	if UIS:GetFocusedTextBox() then return nil end                                -- 24/12 revisao: escrevendo no chat, o lobo nao anda
	local f = (UIS:IsKeyDown(KC.W) and 1 or 0) - (UIS:IsKeyDown(KC.S) and 1 or 0)
	local r = (UIS:IsKeyDown(KC.D) and 1 or 0) - (UIS:IsKeyDown(KC.A) and 1 or 0)
	if f == 0 and r == 0 then return nil end
	local cam = workspace.CurrentCamera.CFrame
	local lk = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z); local rt = Vector3.new(cam.RightVector.X, 0, cam.RightVector.Z)
	if lk.Magnitude < 0.01 then return nil end
	local v = lk.Unit * f + rt.Unit * r; return v.Magnitude > 0.01 and v.Unit or nil
end
local acc = 0
local travouPulo = nil                                                         -- Humanoid em que o LOBO desligou o pulo
RS.Heartbeat:Connect(function(dt)
	local on = montado(); hud(on)
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	-- 02/12 Lote A: no TOQUE o pulo fica ligado para o Roblox mostrar o botao de pulo; montado o cavaleiro esta em PlatformStand
	-- (nao pula) e o toque no botao vira pulo do LOBO (JumpRequest abaixo). PC: como antes (Espaco pula o LOBO).
	-- 24/12 revisao: so mexe enquanto o cavaleiro e do LOBO e devolve uma vez ao sair (antes religava o pulo a cada quadro e desfazia
	-- a trava das montarias dos outros animais: dragao, crocodilo, Cerbero)
	local trava = hum ~= nil and meuLobo() ~= nil and not ehToque()
	if trava then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false); travouPulo = hum
	elseif travouPulo then if travouPulo.Parent then travouPulo:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end; travouPulo = nil end
	if not on or not Ent then return end
	acc += dt; if acc < 1 / 15 then return end; acc = 0
	local dir = hum and hum.MoveDirection or Vector3.zero
	if dir.Magnitude < 0.1 then dir = dirTeclado() or Vector3.zero end
	local correr = correrToque or UIS:IsKeyDown(KC.LeftShift) or UIS:IsKeyDown(KC.RightShift)
	local td = lp:GetAttribute("TESTE_MontariaDir")                  -- SO TESTE (ensaio automatico no Studio)
	local passo = passoLigado
	if typeof(td) == "Vector3" then dir = td; correr = lp:GetAttribute("TESTE_MontariaCorrer") == true; passo = lp:GetAttribute("TESTE_MontariaPasso") == true end
	Ent:FireServer(dir, correr, passo)
end)
