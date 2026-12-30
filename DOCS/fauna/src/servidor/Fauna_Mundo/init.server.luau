-- Fauna_Mundo (servidor) - 27/12/2026: as 24 especies de fauna de recurso nos 8 biomas. Um bando so existe quando ha jogador por perto (o mapa inteiro nao pesa);
-- quem e abatido deixa o corpo, quem ajudou a abater coleta (coleta ativa, sem item caindo sozinho) e o lugar fica vazio por alguns minutos.
-- Habitats em Pontos, especies e numeros (PROVISORIOS) em Especies. Desligar: workspace:SetAttribute("Fauna", false). Teste com blocos: Fauna_Blocos = true.
local Players, CS, Run, RS, SS, SSS = game:GetService("Players"), game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local Especies, Pontos, Corpo, Bicho = require(script.Especies), require(script.Pontos), require(script.Corpo), require(script.Bicho)
local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new()
local PERTO, LONGE, POR_JOGADOR, TOTAL = 250, 330, 16, 72                -- studs para o bando aparecer e sumir; animais ao mesmo tempo
local RENASCE, CORPO_SEG = { 180, 360 }, 80
local pasta = workspace:FindFirstChild("Fauna_Mundo") or Instance.new("Folder"); pasta.Name = "Fauna_Mundo"; pasta.Parent = workspace
local Mat = require(RS:WaitForChild("Fauna_Materiais"))

-- ------------------------------------------------------------------ movimentos e pontos
local clipes = {}; do local L = require(RS:WaitForChild("Fauna_Clipes")); for nome, t in pairs(L) do clipes[nome] = {}; for n, c in pairs(t) do local a = Instance.new("Animation"); a.Name = nome .. "_" .. n; a.AnimationId = c.id; clipes[nome][n] = { obj = a, id = c.id, dur = c.dur, loop = c.loop, vel = c.vel, dano = c.dano } end end end
local lista = {}; for id, txt in pairs(Pontos) do local E = Especies[id]; for x, y, z in txt:gmatch("(-?%d+) (-?%d+) (-?%d+)") do table.insert(lista, { id = id, E = E, pos = V(tonumber(x), tonumber(y), tonumber(z)), vivos = {}, volta = {}, n = rng:NextInteger(E.bando[1], E.bando[2]) }) end end
local vivos, serie = {}, 0                                                -- [bicho] = true
local function pode(id) return Corpo.tem(id) and (not Especies[id].voo or Corpo.tem(Especies[id].voo)) or workspace:GetAttribute("Fauna_Blocos") == true end
local pernas = {}                                                         -- posicoes dos jogadores
local function maisPerto(p) local d = 1e9; for _, q in ipairs(pernas) do if math.abs(q.Y - p.Y) < 280 then d = math.min(d, ((q - p) * XZ).Magnitude) end end; return d end

-- ------------------------------------------------------------------ nascer
local function lugar(P)
	local E = P.E; for i = 1, E.aguaMin and 24 or 14 do
		local a = rng:NextNumber(0, 6.283); local q = P.pos + V(math.cos(a), 0, math.sin(a)) * (i == 1 and E.aguaMin and 0 or rng:NextNumber(0, math.min(E.raio * 0.6, 4 + i * 2.5))); local y, n = Corpo.chao(q, 16, 40)
		if y and n.Y > ((E.sobe or E.voo) and 0.6 or 0.75) then local f = Corpo.fundo(q, y); if f <= (E.aguaMax or 0.5) and f >= (i <= 14 and E.aguaMin or 0) and Corpo.Obst.livre(V(q.X, y + 1.5, q.Z), 1.6) then local ok = true; for _, o in ipairs(P.vivos) do if ((o.pos - q) * XZ).Magnitude < 5 then ok = false end end; if ok then return V(q.X, y, q.Z) end end end
	end
end
local morreu
local function criar(P)
	local p = lugar(P); if not p then return nil end; serie += 1; local s = Bicho.novo(P.id, P.E, P, p, rng:NextNumber(0, 6.283), clipes); s.serie = serie; s.passoDt = 0.066; s.fase = rng:NextNumber(0, 0.2); s.aoMorrer = morreu; table.insert(P.vivos, s); vivos[s] = true
	CS:AddTag(s.m, "FaunaAnimal"); if P.E.presa then CS:AddTag(s.m, "Presa") end; s.m.Parent = pasta; s:passo(0.01)
	if P.E.voaSempre and rng:NextNumber() < P.E.voaSempre then s:voar("circula", rng:NextNumber(10, 26)); s.pos += V(0, P.E.alt * 0.8, 0) end; if P.E.galho and not s.voa and rng:NextNumber() < 0.8 then local g = s:poleiro(nil, true); if g then s:empoleirar(g); s:por() end end; return s
end
local function tirar(s) vivos[s] = nil; local i = table.find(s.P.vivos, s); if i then table.remove(s.P.vivos, i) end; if s.m.Parent then s.m:Destroy() end end

-- ------------------------------------------------------------------ corpo e coleta
local Perfis, Valid, Inventario, remoto
task.spawn(function() Perfis = require(SSS:WaitForChild("Services"):WaitForChild("Perfis")); Valid = require(RS:WaitForChild("Shared"):WaitForChild("Validators")); Inventario = require(SSS.Services:WaitForChild("InventoryService")); remoto = RS:WaitForChild("Remotes"):WaitForChild("Exploracao") end)
local function guardar(staged, config, itens)                              -- tudo ou nada
	local inv, items, prox = Valid.deepCopy(staged.inventory), Valid.deepCopy(staged.items), staged.nextInstanceId
	for _, it in ipairs(itens) do local ok, e = Inventario.addItem(staged, config, it[1], it[2]); if not ok then staged.inventory, staged.items, staged.nextInstanceId = inv, items, prox; return false, e end end; return true
end
local function sumir(s, espera)
	if s.sumindo then return end; s.sumindo = true; local pr = s.prompt; if pr then pr.Enabled = false end
	task.delay(espera or 0, function() s.m:SetAttribute("Sumindo", true); task.wait(1.3); tirar(s) end)
end
local function coletar(s, plr)
	local uid = plr.UserId; local ch = plr.Character; local r = ch and ch:FindFirstChild("HumanoidRootPart"); local h = ch and ch:FindFirstChildOfClass("Humanoid"); if not (r and h and h.Health > 0 and Perfis and Perfis.fila and remoto) or s.sumindo then return end
	if not s.feriu[uid] or s.colhido[uid] or (r.Position - s.pos).Magnitude > 15 then return end; local hd = Perfis.handle(uid); if not hd then return end
	local itens = {}; for _, d in ipairs(s.E.da) do if rng:NextNumber() < d[2] then table.insert(itens, { d[1], rng:NextInteger(d[3], d[4]) }) end end
	local copia = Valid.deepCopy(Perfis.ds:Read(hd)); if not guardar(copia, Perfis.config, itens) then remoto:FireClient(plr, "premio", { ok = false, tipo = "coleta", id = "fauna", itens = {}, cheia = true, motivo = "InventoryFull" }) return end
	s.colhido[uid] = true
	local op = { tipo = "fauna", id = s.id, ponto = "fauna:" .. s.serie .. ":" .. uid, t = os.time(), itens = itens, aplicar = function(st, cfg) return guardar(st, cfg, itens) end, fim = function(ok, motivo) if not ok and plr.Parent then remoto:FireClient(plr, "premio", { ok = false, tipo = "coleta", id = "fauna", itens = {}, cheia = motivo == "InventoryFull" or nil, motivo = motivo }) end end }
	if not Perfis.fila:pedir(uid, hd, op) then s.colhido[uid] = nil return end; local mostra = table.clone(itens)
	if s.E.carne then local ok, deu = pcall(function() return require(SSS.LoboAncestral_Kit.LoboKit_Servidor.LoboRefugio).darItem(uid, "carne", s.E.carne, "carne de " .. s.id) end); if ok and deu then table.insert(mostra, { "carne", s.E.carne }) end end      -- a carne fica junto dos dados dos animais do jogador
	remoto:FireClient(plr, "pegou", { itens = mostra })
	local falta = false; for u in pairs(s.feriu) do if not s.colhido[u] and Players:GetPlayerByUserId(u) then falta = true end end; s.m:SetAttribute("Coletores", nil); local L = {}; for u in pairs(s.feriu) do if not s.colhido[u] then table.insert(L, tostring(u)) end end; s.m:SetAttribute("Coletores", table.concat(L, ",")); if not falta then sumir(s, 0.2) end
end
function morreu(s)
	local P = s.P; s.colhido = {}; table.insert(P.volta, os.clock() + rng:NextNumber(RENASCE[1], RENASCE[2])); local i = table.find(P.vivos, s); if i then table.remove(P.vivos, i) end
	local L = {}; for u in pairs(s.feriu) do table.insert(L, tostring(u)) end; s.m:SetAttribute("Coletores", table.concat(L, ","))
	if #L > 0 then task.wait(1.2); local pr = Instance.new("ProximityPrompt"); pr.Name = "Coletar"; pr.ObjectText = s.E.nome; pr.ActionText = "Coletar"; pr.HoldDuration = 1.2; pr.MaxActivationDistance = 10; pr.RequiresLineOfSight = false; pr.Parent = s.raiz; s.prompt = pr; pr.Triggered:Connect(function(plr) coletar(s, plr) end) end
	s.m:GetAttributeChangedSignal("Consumida"):Connect(function() if s.m:GetAttribute("Consumida") then sumir(s, 0.5) end end); task.wait(CORPO_SEG); sumir(s)
end

-- ------------------------------------------------------------------ gerente: quem aparece e quem some
local function contar() local n = 0; for _ in pairs(vivos) do n += 1 end; return n end
local function gerir()
	pernas = {}; for _, p in ipairs(Players:GetPlayers()) do local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart"); if r then table.insert(pernas, r.Position) end end
	local on = workspace:GetAttribute("Fauna") ~= false; local n = contar(); local teto = math.min(TOTAL, #pernas * POR_JOGADOR); local t = os.clock(); local perto = {}
	for _, P in ipairs(lista) do
		local d = maisPerto(P.pos); for i = #P.volta, 1, -1 do if t > P.volta[i] and d > 110 then table.remove(P.volta, i) end end
		if P.ativo and (not on or d > LONGE) then local livre = true; for _, s in ipairs(P.vivos) do if on and s.est == "luta" and maisPerto(s.pos) < LONGE then livre = false end end; if livre then P.ativo = nil; for i = #P.vivos, 1, -1 do tirar(P.vivos[i]) end end
		elseif on and d < PERTO and (P.ativo and #P.vivos + #P.volta < P.n and d > 90 or not P.ativo) and pode(P.id) then table.insert(perto, { P, d }) end
	end
	table.sort(perto, function(a, b) return a[2] < b[2] end)
	for _, x in ipairs(perto) do local P = x[1]; if n >= teto then break end; P.ativo = true; while #P.vivos + #P.volta < P.n and n < teto do if not criar(P) then P.falhou = (P.falhou or 0) + 1; if P.falhou > 3 then P.n = #P.vivos + #P.volta end break end; n += 1; task.wait(0.05) end end
end
task.spawn(function() while true do task.wait(1.5); local ok, e = pcall(gerir); if not ok then warn("[Fauna] " .. tostring(e)) end end end)

-- pessoas e feras perto (5 vezes por segundo) e o espaco dos corpos
local antes = setmetatable({}, { __mode = "k" })
local function olhar(dt)
	local L, por, monta = {}, {}, {}; if next(vivos) == nil then Bicho.ameacas, Bicho.porModelo = L, por return end
	local function ver(m, p, r, plr, fera, vida) local a = antes[m]; local vel = a and (p - a) * XZ / dt or V(0, 0, 0); if vel.Magnitude > 90 then vel = V(0, 0, 0) end; antes[m] = p; local x = { m = m, p = p, vel = vel, v = vel.Magnitude, r = r, plr = plr, fera = fera, vida = vida }; table.insert(L, x); por[m] = x end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if not m:GetAttribute("Fauna") and not m:GetAttribute("Enterrado") and m:IsDescendantOf(workspace) and (m:GetAttribute("Vida") or 1) > 0 and m:GetAttribute("Estado") ~= "Morto" and not m:GetAttribute("Incapacitado") then local p = m:GetPivot().Position; if maisPerto(p) < 420 then local cv = m:GetAttribute("CavaleiroUserId"); local plr = cv and Players:GetPlayerByUserId(cv); if plr then monta[plr] = true end; ver(m, p, math.clamp(m:GetAttribute("CorpoRaio") or 3, 1, 9), plr, true, (m:GetAttribute("Vida") or 1) / math.max(1, m:GetAttribute("VidaMax") or 1)) end end end
	for _, plr in ipairs(Players:GetPlayers()) do local c = plr.Character; local h, r = c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart"); if h and r and h.Health > 0 and not monta[plr] and not c:GetAttribute("Protegido") then ver(c, r.Position - V(0, 3, 0), 1.2, plr, false, h.Health / math.max(1, h.MaxHealth)) end end
	Bicho.ameacas, Bicho.porModelo = L, por
	for s in pairs(vivos) do local o = {}; if not s.quieto then for _, x in ipairs(L) do local v = x.p - s.pos; if math.abs(v.X) < 22 and math.abs(v.Z) < 22 and math.abs(v.Y) < 12 then table.insert(o, { p = x.p, r = x.r, m = x.m }) end end; for q in pairs(vivos) do if q ~= s and not q.morto and q.voa == s.voa then local v = q.pos - s.pos; if math.abs(v.X) < 12 and math.abs(v.Z) < 12 and math.abs(v.Y) < 8 then table.insert(o, { p = q.pos, r = q.esp }) end end end end; s.outros = o end
end
local tOlhar, custo = 0, 0
Run.Heartbeat:Connect(function(dt)
	local t = os.clock(); tOlhar += dt; if tOlhar > 0.2 then local q = tOlhar; tOlhar = 0; olhar(q) end
	for s in pairs(vivos) do
		s.dt += dt; if s.dt >= s.passoDt then local q = math.min(s.dt, 0.25); s.dt = 0; local ok, e = pcall(s.andar, s, q); if not ok then s.erros = (s.erros or 0) + 1; if s.erros < 3 then warn("[Fauna] " .. s.id .. ": " .. tostring(e)) end end end
		s.fase += dt; if s.fase > 0.2 then s.fase = 0; local d = maisPerto(s.pos); s.passoDt = d < 130 and 0.066 or d < 220 and 0.12 or 0.25; local ok, e = pcall(s.pensar, s, t); if not ok then s.erros = (s.erros or 0) + 1; if s.erros < 3 then warn("[Fauna] " .. s.id .. " pensa: " .. tostring(e)) end end end
	end
	custo += ((os.clock() - t) * 1000 - custo) * 0.03
end)

-- ------------------------------------------------------------------ teste (so no Studio)
if Run:IsStudio() then
	local f = Instance.new("BindableFunction"); f.Name = "Fauna_Teste"; f.Parent = SS
	f.OnInvoke = function(cmd, a, b, c)
		if cmd == "lista" then local r = {}; for s in pairs(vivos) do table.insert(r, { m = s.m, id = s.id, est = s.est, vida = s.vida, d = maisPerto(s.pos), v = s.vel, alt = s.alt, voa = s.voa, modo = s.voo and s.voo.modo, pose = s.pose, preso = s.preso, erros = s.erros, usa = s.usa }) end; return r, custo
		elseif cmd == "criar" then local P = { id = a, E = Especies[a], pos = b, vivos = {}, volta = {}, n = c or 1, ativo = true }; local r = {}; for _ = 1, c or 1 do local s = criar(P); if s then table.insert(r, s.m) end end; return r
		elseif cmd == "pontos" then local r = {}; for _, P in ipairs(lista) do if P.id == a then table.insert(r, P.pos) end end; return r
		elseif cmd == "limpar" then for s in pairs(vivos) do tirar(s) end
		elseif cmd == "atacar" or cmd == "fugir" then for s in pairs(vivos) do if s.m == a then local x = Bicho.porModelo[b]; if cmd == "atacar" then s:atacar(b) elseif x then s:fugir(x) end; return s.est end end
		elseif cmd == "renascer" then for _, P in ipairs(lista) do for i in ipairs(P.volta) do P.volta[i] = 0 end end end
	end
end
do local n, q = 0, 0; for id in pairs(Especies) do q += 1; if pode(id) then n += 1 end end; print(("[Fauna] %d de %d especies com modelo; %d habitats; %d materiais"):format(n, q, #lista, #Mat.ordem)) end
