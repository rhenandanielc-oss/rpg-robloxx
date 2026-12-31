-- Luta das missoes (servidor): inimigos mascarados, vigias, chefes, defesa e escolta. 24/12/2026. Numeros PROVISORIOS.
-- Todo golpe do inimigo e avisado antes (braco sobe / marca no chao): da para sair da frente. No maximo 2 atacam ao mesmo tempo.
-- A espada simples so existe durante a luta e so fere inimigos de missao. Animais do jogador tambem ferem (Humanoid).
local Players, SS, RS = game:GetService("Players"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local PFS = game:GetService("PathfindingService")
local E = SS.Missoes
local remoto = RS.Remotes.Missoes
local L = { enc = {} }
local T = {
	capanga = { vida = 70, vel = 17, alc = 7, dano = 11, prep = 0.6, espera = 1.5 },
	besteiro = { vida = 50, vel = 15, alc = 60, dano = 13, prep = 1.05, espera = 2.6, longe = true },
	bruto = { vida = 170, vel = 13, alc = 9, dano = 20, prep = 1.0, espera = 2.4, area = 10 },
	chefe = { vida = 420, vel = 16, alc = 10, dano = 18, prep = 0.75, espera = 1.3, area = 13, chefe = true },
}
local ESPADA = { dano = 20, forte = 34, alcance = 9, intervalo = 0.42 }
local pasta = workspace:FindFirstChild("Missoes_Inimigos") or Instance.new("Folder"); pasta.Name = "Missoes_Inimigos"; pasta.Parent = workspace
local PLANO = Vector3.new(1, 0, 1)
local function anim(id) local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. id; return a end
local PARADO, ANDA, CORRE = anim(507766388), anim(913402848), anim(913376220)
local rnd = Random.new()

-- ------------------------------------------------------------------ espada do jogador
local comEspada = {}
local function acertar(plr)
	local c = plr.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); local u = comEspada[plr]; if not (r and u) then return end
	local t = os.clock(); if t - u.ult < ESPADA.intervalo then return end
	u.n = t - u.ult < 1.2 and u.n + 1 or 1; u.ult = t; local forte = u.n % 3 == 0
	local alvos = {}
	for _, en in pairs(L.enc) do for _, e in ipairs(en.inim) do
		if e.vivo then
			local d = e.r.Position - r.Position; local p = d * PLANO
			if p.Magnitude < ESPADA.alcance + (e.T.chefe and 2 or 0) and math.abs(d.Y) < 9 and (p.Magnitude < 3 or p.Unit:Dot((r.CFrame.LookVector * PLANO).Unit) > 0.15) then table.insert(alvos, { e, p.Magnitude, en }) end
		end
	end end
	table.sort(alvos, function(a, b) return a[2] < b[2] end)
	for i = 1, math.min(#alvos, forte and 3 or 2) do
		local e, en = alvos[i][1], alvos[i][3]
		if en.estado == "furtivo" then L.alarme(en, plr) end
		e.h:TakeDamage(forte and ESPADA.forte or ESPADA.dano)
		remoto:FireAllClients("golpe", e.m)
		if forte and e.vivo and not e.T.chefe then e.tonto = t + 0.7; e.r.AssemblyLinearVelocity = ((e.r.Position - r.Position) * PLANO).Unit * 26 + Vector3.new(0, 8, 0) end
	end
end
-- 25/12/2026: golpe da arma propria do jogador (Armas_Servidor confere ritmo, alcance e parede; aqui so o efeito no inimigo de missao)
function L.ferirInimigo(m, plr, dano, forte, dir)
	for _, en in pairs(L.enc) do for _, e in ipairs(en.inim) do
		if e.m == m and e.vivo then
			if en.estado == "furtivo" then L.alarme(en, plr) end
			e.h:TakeDamage(dano); remoto:FireAllClients("golpe", e.m)
			if forte and e.vivo and not e.T.chefe then e.tonto = os.clock() + 0.7; e.r.AssemblyLinearVelocity = dir * 26 + Vector3.new(0, 8, 0) end
			return dano
		end
	end end
	return 0
end
local function criarEspada(plr)
	local t = Instance.new("Tool"); t.Name = "Espada Simples"; t.CanBeDropped = false; t.RequiresHandle = true; t.ToolTip = "Espada simples"
	local h = Instance.new("Part"); h.Name = "Handle"; h.Size = Vector3.new(0.3, 0.9, 0.3); h.Transparency = 1; h.CanCollide = false; h.CanQuery = false; h.Massless = true; h.Parent = t
	local ob = RS.Missoes_Modelos.Objetos.espada
	for _, x in ipairs(ob:GetChildren()) do if x:IsA("MeshPart") then
		local y = x:Clone(); y.Anchored = false; y.Massless = true; y.CanCollide = false; local w = Instance.new("Weld"); w.Part0 = h; w.Part1 = y; w.C0 = ob:GetPivot():ToObjectSpace(x.CFrame); w.Parent = y; y.Parent = t
	end end
	t.Activated:Connect(function()
		local s = Instance.new("StringValue"); s.Name = "toolanim"; s.Value = "Slash"; s.Parent = t
		task.delay(0.12, function() if t.Parent == plr.Character then acertar(plr) end end)
	end)
	return t
end
local function darEspada(plr)
	local c = plr.Character; if not c or c:FindFirstChild("Espada Simples") or c:GetAttribute("Arma_P") then return end                 -- 25/12: quem tem arma propria luta com ela
	local mo = plr:FindFirstChild("Backpack"); local velha = mo and mo:FindFirstChild("Espada Simples"); if velha then return end
	comEspada[plr] = comEspada[plr] or { ult = 0, n = 0 }; local t = criarEspada(plr); t.Parent = mo
	local h = c:FindFirstChildOfClass("Humanoid"); if h and h.Health > 0 then h:EquipTool(t) end
end
local function tirarEspada(plr)
	for _, en in pairs(L.enc) do if en.armados[plr] and en.estado == "luta" then return end end
	comEspada[plr] = nil
	for _, o in ipairs({ plr.Character or false, plr:FindFirstChild("Backpack") or false }) do local t = o and o:FindFirstChild("Espada Simples"); if t then t:Destroy() end end
end
Players.PlayerRemoving:Connect(function(p) comEspada[p] = nil end)

-- ------------------------------------------------------------------ inimigos
local function chao(p) local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; local fora = { pasta }                                 -- pessoas e animais nao sao chao (a marca do golpe subia na cabeca)
	for _ = 1, 8 do
		rp.FilterDescendantsInstances = fora; local a = workspace:Raycast(p + Vector3.new(0, 12, 0), Vector3.new(0, -60, 0), rp); if not a then return p end
		local m = a.Instance:FindFirstAncestorWhichIsA("Model"); while m and m ~= workspace and not (m:FindFirstChildOfClass("Humanoid") or m:FindFirstChildOfClass("AnimationController")) do m = m:FindFirstAncestorWhichIsA("Model") end
		if not m or m == workspace then return a.Position end
		table.insert(fora, m)
	end
	return p
end
local function criar(en, tipo, pos, extra)
	local base = E.Inimigos:FindFirstChild(tipo); local t = T[tipo]; local m = base:Clone(); local n = math.max(#en.jogs, 1)
	local e = { m = m, h = m.Humanoid, r = m.HumanoidRootPart, T = t, vivo = true, prox = os.clock() + rnd:NextNumber(0.6, 1.6), lado = rnd:NextInteger(0, 1) * 2 - 1, tonto = 0 }
	local vida = (extra and extra.vida or t.vida) * (1 + 0.5 * (n - 1)); e.h.MaxHealth = vida; e.h.Health = vida; e.h.WalkSpeed = t.vel
	if extra and extra.nome then m.Name = extra.nome; m:SetAttribute("Chefe", extra.nome) end
	for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then x.Anchored = false end end
	m:PivotTo(CFrame.new(chao(pos) + Vector3.new(0, e.h.HipHeight + e.r.Size.Y / 2 + 0.3, 0)) * CFrame.Angles(0, rnd:NextNumber(0, 6.28), 0)); m.Parent = pasta
	pcall(function() e.r:SetNetworkOwner(nil) end)
	local an = e.h:FindFirstChildOfClass("Animator") or Instance.new("Animator", e.h)
	pcall(function() e.aP, e.aA, e.aC = an:LoadAnimation(PARADO), an:LoadAnimation(ANDA), an:LoadAnimation(CORRE); for _, a in ipairs({ e.aP, e.aA, e.aC }) do a.Looped = true; a.Priority = Enum.AnimationPriority.Movement end; e.aP:Play() end)
	e.h.Running:Connect(function(v)
		local q = v < 1 and e.aP or v < 10 and e.aA or e.aC
		if q ~= e.aAt then if e.aAt then e.aAt:Stop(0.15) end; if q then q:Play(0.15) end; e.aAt = q end
		if q and v > 1 then q:AdjustSpeed(v / (q == e.aA and 9 or 17)) end
	end)
	if not t.chefe then
		local b = Instance.new("BillboardGui"); b.Name = "Vida"; b.Size = UDim2.fromOffset(54, 6); b.StudsOffset = Vector3.new(0, 3.6, 0); b.MaxDistance = 70; b.Enabled = false; b.Adornee = m.Head
		local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = Color3.fromRGB(30, 22, 18); f.BorderSizePixel = 0; f.Parent = b; local g = Instance.new("Frame"); g.Name = "G"; g.Size = UDim2.fromScale(1, 1); g.BackgroundColor3 = Color3.fromRGB(196, 74, 52); g.BorderSizePixel = 0; g.Parent = f; b.Parent = m
		e.h.HealthChanged:Connect(function(v) b.Enabled = v > 0 and v < vida; g.Size = UDim2.fromScale(math.clamp(v / vida, 0, 1), 1) end)
	end
	e.h.Died:Connect(function()
		e.vivo = false; e.ocup = false; m:SetAttribute("Caiu", true); task.delay(0.6, function() if e.r.Parent then e.r.Anchored = true end end); task.delay(2.6, function() m:Destroy() end)
	end)
	e.h.HealthChanged:Connect(function() if en.estado == "furtivo" and e.h.Health < vida then L.alarme(en) end end)
	table.insert(en.inim, e); return e
end

local function ferir(en, e, j, dano)
	if not (j.hum and j.hum.Health > 0) then return end
	-- 25/12/2026 (lote 3): a guarda do jogador responde antes (Armas_Servidor). Perfeito: nenhum dano e o inimigo fica aberto, jogado para tras
	local gu = SS:FindFirstChild("Armas_Guarda"); local de = e.r.Position
	if gu then
		local ok, resto, res = pcall(gu.Invoke, gu, j.plr, dano, de, e.m)
		if ok and res then
			if res == "perfeito" and e.vivo then
				local d = (de - j.hrp.Position) * PLANO; if d.Magnitude < 20 then e.tonto = os.clock() + (e.T.chefe and 0.8 or 1.1); e.r.AssemblyLinearVelocity = (d.Magnitude > 0.1 and d.Unit or Vector3.zAxis) * (e.T.chefe and 22 or 46) + Vector3.new(0, 8, 0) end
			end
			dano = resto; if dano <= 0 then return end
		end
	end
	j.hum:TakeDamage(dano); remoto:FireClient(j.plr, "ferido", dano)
	local ev = SS:FindFirstChild("Lobo_DonoAtacado"); if ev then ev:Fire(j.plr, e.m) end                       -- regra 19: o animal defende o dono
end
local function virar(e, p) local d = (p - e.r.Position) * PLANO; if d.Magnitude > 0.5 then e.r.CFrame = CFrame.lookAt(e.r.Position, e.r.Position + d) end end
local function aviso(en, d) for _, j in ipairs(en.jogs) do remoto:FireClient(j.plr, "aviso", d) end end

local function podeSeguir(en, e) return e.vivo and e.tonto < os.clock() and en.estado == "luta" and e.m.Parent ~= nil end
local function prepara(en, e, t, j) -- braco levantado durante t; false se foi interrompido
	e.h:MoveTo(e.r.Position); e.nP = (e.nP or 0) % 900 + 1; e.m:SetAttribute("Prep", e.nP + t / 10); local t0 = os.clock()
	while os.clock() - t0 < t do if not podeSeguir(en, e) then e.m:SetAttribute("Prep", nil); return false end; if j and os.clock() - t0 < t * 0.65 and j.hrp.Parent then virar(e, j.hrp.Position) end; task.wait(0.05) end
	e.m:SetAttribute("Prep", nil); return true
end
local G = {}
function G.corte(en, e, j)
	if not prepara(en, e, e.T.prep, j) then return end
	for _, k in ipairs(en.jogs) do local d = (k.hrp.Position - e.r.Position); local p = d * PLANO; if p.Magnitude < e.T.alc + 1.5 and math.abs(d.Y) < 10 and (p.Magnitude < 2 or p.Unit:Dot((e.r.CFrame.LookVector * PLANO).Unit) > 0.25) then ferir(en, e, k, e.T.dano) end end
end
function G.pancada(en, e, j)
	local ra = e.T.area; local c = chao(e.r.Position + e.r.CFrame.LookVector * 4); aviso(en, { "circulo", c, ra, e.T.prep + 0.35 })
	if not prepara(en, e, e.T.prep + 0.35, nil) then return end
	for _, k in ipairs(en.jogs) do local d = k.hrp.Position - c; if (d * PLANO).Magnitude < ra and math.abs(d.Y) < 9 then ferir(en, e, k, e.T.dano * 1.25) end end
	aviso(en, { "impacto", c, ra })
end
function G.tiro(en, e, j)
	local a = e.r.Position + Vector3.new(0, 1, 0); if not prepara(en, e, e.T.prep * 0.7, j) then return end
	local alvo = j.hrp.Position; virar(e, alvo); local dir = (alvo - a).Unit; aviso(en, { "linha", a, a + dir * 75, 1.2, e.T.prep * 0.3 })
	if not prepara(en, e, e.T.prep * 0.3, nil) then return end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = { pasta }; rp.RespectCanCollide = true
	local h = workspace:Raycast(a, dir * 75, rp); local fim = h and (h.Position - a).Magnitude or 75
	for _, k in ipairs(en.jogs) do local v = k.hrp.Position - a; local s = math.clamp(v:Dot(dir), 0, fim + 2); if s > 1 and (a + dir * s - k.hrp.Position).Magnitude < 2.6 then ferir(en, e, k, e.T.dano); fim = s end end
	aviso(en, { "virote", a, a + dir * fim })
end
function G.investida(en, e, j)
	local a = e.r.Position; local dir = ((j.hrp.Position - a) * PLANO).Unit; local b = a + dir * 38; aviso(en, { "linha", chao(a), chao(b), 6, 0.95 }); virar(e, b)
	if not prepara(en, e, 0.95, nil) then return end
	local levou = {}; local t0 = os.clock(); e.h.WalkSpeed = 62; e.h:MoveTo(b)
	while os.clock() - t0 < 0.75 and podeSeguir(en, e) do
		for _, k in ipairs(en.jogs) do if not levou[k.plr] and ((k.hrp.Position - e.r.Position) * PLANO).Magnitude < 5.5 then levou[k.plr] = true; ferir(en, e, k, e.T.dano * 1.2) end end
		task.wait(0.05)
	end
	e.h.WalkSpeed = e.T.vel
end

local function atacar(en, e, nome, j)
	e.ocup = true
	task.spawn(function() local ok, er = pcall(G[nome], en, e, j); if not ok then warn("[MISSOES] golpe " .. nome .. ": " .. tostring(er)) end; e.ocup = false; e.prox = os.clock() + (e.curto and 0.35 or e.T.espera * rnd:NextNumber(0.85, 1.25)); e.curto = nil end)
end
local function andar(e, p, agora)
	if e.dest and (e.dest - p).Magnitude < 2 and agora - (e.tDest or 0) < 0.9 then return end
	if e.ultP and agora - e.ultT > 1.1 then
		if (e.r.Position - e.ultP).Magnitude < 1.2 and ((p - e.r.Position) * PLANO).Magnitude > 7 and not e.rota then                                      -- preso: procura caminho
			e.rota = {}; task.spawn(function() local c = PFS:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true }); pcall(function() c:ComputeAsync(e.r.Position, p) end); e.rota = c.Status == Enum.PathStatus.Success and c:GetWaypoints() or nil; e.iR = 2 end)
		end
		e.ultP, e.ultT = e.r.Position, agora
	elseif not e.ultP then e.ultP, e.ultT = e.r.Position, agora end
	if e.rota and #e.rota > 0 then
		local w = e.rota[e.iR]; if not w then e.rota = nil else if ((w.Position - e.r.Position) * PLANO).Magnitude < 3.5 then e.iR += 1 end; if w.Action == Enum.PathWaypointAction.Jump then e.h.Jump = true end; e.h:MoveTo(w.Position); return end
	end
	e.dest, e.tDest = p, agora; e.h:MoveTo(p)
end

local function pensar(en, e, agora)
	if e.ocup or e.tonto > agora then return end
	local j, d = nil, 1e9; for _, k in ipairs(en.jogs) do local q = ((k.hrp.Position - e.r.Position) * PLANO).Magnitude; if q < d then j, d = k, q end end
	if not j then return end
	if e.T.chefe then
		local fr = e.h.Health / e.h.MaxHealth
		for i, lim in ipairs({ 0.65, 0.35 }) do if fr < lim and not e["chamou" .. i] then e["chamou" .. i] = true; aviso(en, { "grito", e.r.Position }); local l = en.cfg.ajuda or {}; for k = 1, i == 1 and math.min(2, #l) or #l do criar(en, l[k], en.s[rnd:NextInteger(1, #en.s)]) end end end
		if agora > e.prox then
			if d < e.T.alc + 1 then e.gol = (e.gol or 0) + 1; e.curto = e.gol % 3 == 1; atacar(en, e, e.gol % 3 == 0 and "pancada" or "corte", j); return      -- dois cortes rapidos e uma pancada
			elseif d > 18 and d < 44 then atacar(en, e, "investida", j); return end
		end
		andar(e, j.hrp.Position, agora); return
	end
	if e.T.longe then
		if d < 14 then local f = (e.r.Position - j.hrp.Position) * PLANO; andar(e, e.r.Position + f.Unit * 12, agora) elseif d > 48 then andar(e, j.hrp.Position, agora) else e.h:MoveTo(e.r.Position); virar(e, j.hrp.Position) end
		if agora > e.prox and d < 58 then
			local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; rp.FilterDescendantsInstances = { pasta, j.char }
			local a = e.r.Position + Vector3.new(0, 1, 0); if workspace:Raycast(a, j.hrp.Position - a, rp) then andar(e, j.hrp.Position, agora); e.prox = agora + 0.6 else atacar(en, e, "tiro", j) end
		end
		return
	end
	local n = 0; for _, o in ipairs(en.inim) do if o.vivo and o ~= e and not o.T.longe and (o.ocup or o.vez) then n += 1 end end
	e.vez = n < 2 and agora > e.prox - 0.8
	if e.vez then if d < e.T.alc then if agora > e.prox then atacar(en, e, e.T.area and "pancada" or "corte", j) else virar(e, j.hrp.Position) end else andar(e, j.hrp.Position, agora) end
	else local f = ((e.r.Position - j.hrp.Position) * PLANO); f = f.Magnitude > 0.1 and f.Unit or Vector3.xAxis; local g = CFrame.Angles(0, 0.35 * e.lado, 0) * f; andar(e, j.hrp.Position + g * 13, agora) end
end

-- ------------------------------------------------------------------ vigias (furtivo)
local function vigiar(en, e, i, agora, dt)
	if not e.volta then e.volta = {}; for k = 1, 3 do local p = en.s[(i - 1) * 3 + k] or en.s[rnd:NextInteger(1, #en.s)]; table.insert(e.volta, p) end; e.k = 1; e.h.WalkSpeed = 7; e.susto = 0; e.m:SetAttribute("Vigia", true) end
	local p = e.volta[e.k]; if ((p - e.r.Position) * PLANO).Magnitude < 3 or agora > (e.lim or 0) then
		if not e.pausa then e.pausa = agora + rnd:NextNumber(1.2, 2.6) elseif agora > e.pausa then e.pausa = nil; e.k = e.k % 3 + 1; e.lim = agora + 11; e.h:MoveTo(e.volta[e.k]) end
	elseif agora - (e.tM or 0) > 2 then e.tM = agora; e.h:MoveTo(p) end
	local viu = false
	for _, j in ipairs(en.jogs) do
		local d = j.hrp.Position - e.r.Position; local q = d * PLANO
		if q.Magnitude < 5 or (q.Magnitude < 20 and math.abs(d.Y) < 12 and q.Unit:Dot((e.r.CFrame.LookVector * PLANO).Unit) > 0.82) then
			local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true; rp.FilterDescendantsInstances = { pasta, j.char }
			if not workspace:Raycast(e.r.Position + Vector3.new(0, 1.2, 0), d, rp) then viu = true end
		end
	end
	e.susto = math.clamp(e.susto + (viu and dt / 0.9 or -dt / 1.6), 0, 1); e.m:SetAttribute("Susto", math.floor(e.susto * 10) / 10)
	if e.susto >= 1 then L.alarme(en) end
end
function L.alarme(en)
	if en.estado ~= "furtivo" then return end
	en.estado = "luta"; for _, e in ipairs(en.inim) do e.m:SetAttribute("Vigia", nil); e.m:SetAttribute("Susto", nil); e.h.WalkSpeed = e.T.vel; e.prox = os.clock() + rnd:NextNumber(0.9, 1.8) end
	for _, j in ipairs(en.jogs) do remoto:FireClient(j.plr, "recado", "Viram você!") end
end

-- ------------------------------------------------------------------ encontro
local function vivos(en) local n = 0; for _, e in ipairs(en.inim) do if e.vivo and e.m.Parent then n += 1 end end return n end
local function fim(en, ganhou)
	if en.estado == "fim" then return end
	en.estado = "fim"; L.enc[en.chave] = nil; local jogs = en.jogs
	for _, e in ipairs(en.inim) do if e.vivo then e.vivo = false; e.m:SetAttribute("Some", true); task.delay(1.2, function() e.m:Destroy() end) end end
	if en.obj then for _, o in ipairs(en.obj) do task.delay(ganhou and 25 or 0, function() o:Destroy() end) end end
	for plr in pairs(en.armados) do if plr.Parent then tirarEspada(plr) end end
	if ganhou then en.cfg.aoFim(jogs) end
end
function L.sumir(chave) local en = L.enc[chave]; if en then fim(en, false) end end
local function onda(en) en.onda += 1; for _, t in ipairs(en.cfg.ondas[en.onda] or {}) do criar(en, t, en.s[rnd:NextInteger(1, #en.s)]) end end

-- escolta: carroca que anda pela trilha, com paradas
local function escolta(en, dt)
	local cfg = en.cfg; local P = cfg.trilha
	if not en.car then
		en.car = E.Carroca:Clone(); en.guia = RS.Missoes_Modelos.Pessoas.tino:Clone(); en.obj = { en.car, en.guia }; en.D = { 0 }; for i = 2, #P do en.D[i] = en.D[i - 1] + (P[i] - P[i - 1]).Magnitude end
		en.s0 = 12; en.ev = 1; en.car.Parent = pasta; en.guia.Parent = pasta; en.car:SetAttribute("Escolta", true); en.guia.HumanoidRootPart.Anchored = true
		local an = en.guia:FindFirstChildWhichIsA("Animator", true); pcall(function() en.aG = an:LoadAnimation(ANDA); en.aG.Looped = true end)
	end
	local tot = en.D[#en.D]
	local function em(s) s = math.clamp(s, 0, tot); local i = 1; while i < #P - 1 and en.D[i + 1] < s do i += 1 end; local f = (s - en.D[i]) / math.max(en.D[i + 1] - en.D[i], 0.01); return P[i]:Lerp(P[i + 1], f) end
	local perto = false; for _, j in ipairs(en.jogs) do if ((j.hrp.Position - em(en.s0)) * PLANO).Magnitude < 48 then perto = true end end
	local ev = cfg.eventos[en.ev]
	if en.trava then perto = false; if en.trava == "luta" and vivos(en) == 0 then en.trava = nil end
	elseif ev and en.s0 / tot >= ev[1] then
		en.ev += 1; local p = em(en.s0 + 13)
		if ev[2] == "luta" then
			local l = table.clone(ev[3]); if cfg.ajuda == 2 and #l > 1 then table.remove(l) end                                    -- lanternas: menos gente se arrisca
			en.trava = "luta"; for i, t in ipairs(l) do local a = i * 2.4; criar(en, t, p + Vector3.new(math.cos(a) * 20, 0, math.sin(a) * 20)) end
			for _, j in ipairs(en.jogs) do remoto:FireClient(j.plr, "recado", "Emboscada! Proteja a carroça!") end
		elseif ev[2] == "roda" and cfg.ajuda == 1 then for _, j in ipairs(en.jogs) do remoto:FireClient(j.plr, "recado", "A roda reserva salvou a viagem!") end
		else
			local roda = ev[2] == "roda"; en.trava = "obra"; local o = RS.Missoes_Modelos.Objetos[roda and "roda" or "entulho"]:Clone(); o:PivotTo(CFrame.new(chao(roda and em(en.s0) + Vector3.new(4.5, 0, 0) or p))); if not roda then o:ScaleTo(1.7) end; o.Parent = pasta; table.insert(en.obj, o)
			local pp = Instance.new("ProximityPrompt"); pp.ActionText = roda and "Trocar a roda" or "Tirar as pedras"; pp.HoldDuration = 2.2; pp.MaxActivationDistance = 13; pp.RequiresLineOfSight = false; pp.Parent = o.PrimaryPart
			pp.Triggered:Connect(function(plr) if en.trava == "obra" then en.trava = nil; o:Destroy() end end)
			for _, j in ipairs(en.jogs) do remoto:FireClient(j.plr, "recado", roda and "A roda quebrou! Ajude a trocar." or "Pedras na estrada! Tire do caminho.") end
		end
	end
	if perto then en.s0 += (cfg.ajuda == 3 and 14 or 10.5) * dt end
	if (en.aG and en.aG.IsPlaying or false) ~= perto and en.aG then if perto then en.aG:Play(0.2) else en.aG:Stop(0.2) end end
	local a, b, c, d = em(en.s0), em(en.s0 + 5), em(en.s0 + 11), em(en.s0 + 15); if (b - a).Magnitude > 0.5 then en.car:PivotTo(CFrame.lookAt(a, b)) end
	if ((d - c) * PLANO).Magnitude > 0.5 then local o = c + Vector3.new(0, 3.2, 0); en.guia:PivotTo(CFrame.lookAt(o, o + (d - c) * PLANO)) end
	en.prog = en.s0 / tot; if en.s0 >= tot - 16 then fim(en, true) end
end

-- cfg = {modo, c = centro, s = {onde nascem}, ondas, guardas, tempo, nome, vida, ajuda, trilha, eventos, jogadores = fn() -> {{plr, char, hrp, hum}}, aoFim = fn(jogs)}
function L.abrir(chave, cfg)
	if L.enc[chave] then return L.enc[chave] end
	local en = { chave = chave, cfg = cfg, c = cfg.c, s = cfg.s, inim = {}, onda = 0, jogs = cfg.jogadores(), armados = {}, estado = cfg.modo == "furtivo" and "furtivo" or "luta", prog = 0, vazio = 0 }
	if #en.s == 0 then en.s = { cfg.c } end
	L.enc[chave] = en
	if cfg.modo == "furtivo" then for i, t in ipairs(cfg.guardas) do criar(en, t, en.s[(i - 1) * 3 + 1] or en.c) end
	elseif cfg.modo == "chefe" then criar(en, "chefe", en.s[1], { nome = cfg.nome, vida = cfg.vida })
	elseif cfg.modo == "luta" then onda(en) end
	task.spawn(function()
		local ult = os.clock()
		while en.estado ~= "fim" do
			task.wait(cfg.modo == "escolta" and 0.03 or 0.12); local agora = os.clock(); local dt = math.min(agora - ult, 0.5); ult = agora
			local ok, er = pcall(function()
				en.jogs = cfg.jogadores()
				if #en.jogs == 0 then en.vazio += dt; if en.vazio > 25 then fim(en, false) end; return end
				en.vazio = 0
				if en.estado == "luta" and (cfg.modo ~= "escolta" or vivos(en) > 0) then for _, j in ipairs(en.jogs) do en.armados[j.plr] = true; darEspada(j.plr) end end
				for i, e in ipairs(en.inim) do
					if e.vivo then
						if not e.m.Parent or e.r.Position.Y < en.c.Y - 90 then e.vivo = false; e.m:Destroy()                              -- caiu do mapa: nao trava a missao
						elseif en.estado == "furtivo" then vigiar(en, e, i, agora, dt) else pensar(en, e, agora) end
					end
				end
				if en.estado ~= "luta" then return end
				if cfg.modo == "escolta" then escolta(en, dt)
				elseif cfg.modo == "proteger" then
					local perto, amea = false, false
					for _, j in ipairs(en.jogs) do if ((j.hrp.Position - en.c) * PLANO).Magnitude < 52 then perto = true end end
					for _, e in ipairs(en.inim) do if e.vivo and ((e.r.Position - en.c) * PLANO).Magnitude < 7 then amea = true end end
					if perto and not amea then en.prog = math.min(1, en.prog + dt / cfg.tempo) end
					if en.onda < #cfg.ondas and en.prog >= 0.03 + en.onda / #cfg.ondas * 0.8 then onda(en) end
					if agora - (en.tP or 0) > 0.4 then en.tP = agora; for _, j in ipairs(en.jogs) do remoto:FireClient(j.plr, "progresso", en.prog, amea) end end
					if en.prog >= 1 and vivos(en) == 0 then fim(en, true) end
				elseif vivos(en) == 0 then
					if cfg.modo == "luta" and en.onda < #cfg.ondas then if not en.pausa then en.pausa = agora + 2.2 elseif agora > en.pausa then en.pausa = nil; onda(en) end
					elseif not en.pausa then en.pausa = agora + 1.1 elseif agora > en.pausa then fim(en, true) end
				end
			end)
			if not ok then warn("[MISSOES] encontro " .. chave .. ": " .. tostring(er)); en.erros = (en.erros or 0) + 1; if en.erros > 40 then fim(en, true) end end
		end
	end)
	return en
end
return L
