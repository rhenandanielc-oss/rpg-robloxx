-- Bichos_Mundo/Base/Corpo (28/12; nasceu do corpo do Leao, ja testado): anda sobre o chao, nao atravessa nada (arvore, pedra, objeto, animal, jogador), nada com a cabeca de fora, salta,
-- investe e escolhe o clipe pela velocidade. O raiz fica ancorado. k = tamanho em relacao ao adulto (1). As medidas de cada especie estao em Config.corpo.
return function(X)
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local V = Vector3.new; local XZ = V(1, 0, 1)
local C = X.C; local B = C.corpo; local Com = require(script.Parent.Comum); local cx, hx, lx = B.comp or 1, B.alto or 1, B.larg or 1; local Obst = require(game:GetService("ServerScriptService"):WaitForChild("Obstaculos_Mapa")); local M = {}; M.__index = M
local CIRC = B.circ; M.CIRC = CIRC; M.FRENTE, M.TRAS = B.frente, B.tras      -- circulos do corpo do adulto: {para a frente do raiz, raio}
local proprios = Com.corpos                                               -- [modelo] = corpo: todos os animais desta base (nunca sao chao uns dos outros)
local fora, tFora = {}, -9                                                -- o que nao conta como parede nem chao
local function ignorar()
	if os.clock() - tFora > 0.7 then
		tFora = os.clock(); fora = {}; for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(fora, p.Character) end end
		for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(fora, x) end end
		for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do table.insert(fora, m) end; for m in pairs(proprios) do if m.Parent then table.insert(fora, m) end end
	end
	return fora
end
M.ignorar = ignorar
local rChao = RaycastParams.new(); rChao.FilterType = Enum.RaycastFilterType.Exclude; rChao.RespectCanCollide = true; rChao.IgnoreWater = true
local rAgua = RaycastParams.new(); rAgua.FilterType = Enum.RaycastFilterType.Include; rAgua.FilterDescendantsInstances = { workspace.Terrain }; rAgua.IgnoreWater = false
local rPar = RaycastParams.new(); rPar.FilterType = Enum.RaycastFilterType.Exclude; rPar.RespectCanCollide = true; rPar.IgnoreWater = true
function M.chao(p, sobe, desce) rChao.FilterDescendantsInstances = ignorar(); local r = workspace:Raycast(p + V(0, sobe or 5, 0), V(0, -((sobe or 5) + (desce or 16)), 0), rChao); return r and r.Position.Y, r and r.Normal, r and r.Instance end
function M.solo(p) rChao.FilterDescendantsInstances = ignorar(); local r = workspace:Raycast(p + V(0, 5, 0), V(0, -21, 0), rChao); return r and r.Material end      -- de que e feito o chao
function M.fundo(p, yc) local r = workspace:Raycast(V(p.X, yc + 40, p.Z), V(0, -80, 0), rAgua); return r and r.Material == Enum.Material.Water and r.Position.Y - yc or 0 end      -- profundidade da agua sobre o chao yc
local CALADO = B.calado; M.CALADO = CALADO                                       -- linha d'agua do clipe de nado (cabeca e lombo de fora)
local function vezes(L, k) local r = {}; for i, c in ipairs(L) do r[i] = { c[1] * k, c[2] * k, c[3] and c[3] * k } end return r end      -- c[3] = para a direita (corpo enrolado)
M.vezes = vezes; function M:tamanho(k) self.k = k; self.circ = vezes(CIRC, k) end
function M:na() return self.nada or self.boia end      -- boia: caiu no fundo sem querer; nada ate sair
function M:nivel(p, sobe, desce)
	if self:na() and not C.mar then local r = workspace:Raycast(p + V(0, 40, 0), V(0, -80, 0), rAgua); if r and r.Material == Enum.Material.Water and math.abs(r.Position.Y - p.Y) < 16 then local y = M.chao(p, sobe, 60); local f = y and r.Position.Y - y or 60; if f > CALADO * self.k then return r.Position.Y - CALADO * self.k, f end end end      -- 29/12: agua muito funda (sem chao ao alcance): apoia na superficie e nao trava na beira
	local y = M.chao(p, sobe, self:na() and 60 or desce); if not y then return nil, 0 end; local f = M.fundo(p, y); local cal = CALADO * self.k; if self:na() and f > cal then return y + f - cal, f end return y, f end
function M.livreEm(p, k) local y = M.chao(p, 12, 40); return y and M.fundo(p, y) <= C.aguaMax * (k or 1) and y, y end
local function dif(a, b) local d = (b - a) % (2 * math.pi); return d > math.pi and d - 2 * math.pi or d end; M.dif = dif

function M.novo(m, mods)
	local r = m.PrimaryPart; local s = setmetatable({ m = m, sufixo = "_" .. tostring(m:GetAttribute("Corpo")), miudo = m:GetAttribute("Corpo") == "Filhote", raiz = r, vel = 0, w = 0, pos = r.Position, yaw = 0, norm = V(0, 1, 0), alvoVel = 0, faixas = {}, lado = 1, tDesvio = 0, desvio = 0, preso = 0, mods = mods, caixas = {} }, M); proprios[m] = s
	local l = r.CFrame.LookVector; s.yaw = math.atan2(-l.X, -l.Z); s.anim = m:FindFirstChildWhichIsA("Animator", true); s:tamanho(1); for _, x in ipairs(m:GetChildren()) do if x.Name:match("^Corpo%d") then table.insert(s.caixas, x) end end; return s
end
function M:clipe(nome) return self.mods.clipes[nome .. self.sufixo] or self.mods.clipes[nome] end      -- corpos de outra idade (tronco curto) podem ter movimentos proprios: Deitar_Filhote, Morte_Jovem...
function M:faixa(nome)
	local f = self.faixas[nome]; if f then return f end; local a = self:clipe(nome); if not a or a.vazio or not self.anim then return nil end
	f = self.anim:LoadAnimation(a.obj); f.Looped = a.loop; f.Priority = a.loop and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action; if a.cabeca then f.Priority = Enum.AnimationPriority.Action2 end; self.faixas[nome] = f; return f
end
function M:locomover(nome, k, mistura, fase)                                 -- clipe em laco da vez; fase = continua do mesmo ponto da passada (reto <-> curva)
	local f = self:faixa(nome); if not f then return end
	if self.loco ~= nome then local v = self.loco and self.faixas[self.loco]; local de = fase and v and v.IsPlaying and v.TimePosition / math.max(0.1, self:clipe(self.loco).dur); if v then v:Stop(mistura or 0.35) end; self.loco = nome; f:Play(mistura or 0.35, 1, k or 1); if de then f.TimePosition = de % 1 * self:clipe(nome).dur end end
	if k and math.abs(f.Speed - k) > 0.03 then f:AdjustSpeed(k) end
end
-- acao unica (chifrar, avisar, morrer...). op: vel, trava (nao anda), inicio (s do clipe), solta (s antes do fim em que ja devolve o corpo), ao/tAo = funcao no instante, fim
function M:agir(nome, op)
	op = op or {}; local f = self:faixa(nome); local a = self:clipe(nome); if not a then return 0 end; if self.acao and self.acao.f and not op.junto then self.acao.f:Stop(op.mistura or 0.15) end
	local k = op.vel or 1; local de = op.inicio or 0; if f then f:Play(op.mistura or 0.15, 1, k); if de > 0 then f.TimePosition = de end end
	local dur = (a.dur - de - (op.solta or 0)) / k; self.acao = { nome = nome, f = f, t = 0, dur = dur, trava = op.trava, vira = op.vira, ao = op.ao, tAo = op.tAo and math.min(math.max(0, op.tAo - de) / k, dur - 0.03), fim = op.fim }; return dur      -- o instante do golpe nunca passa do fim do movimento
end
function M:livre() return self.acao == nil end
function M:largar(mist) if self.acao then if self.acao.f then self.acao.f:Stop(mist or 0.2) end; self.acao = nil end end
function M:perto(p, r) local d = self:frente(); for _, c in ipairs(self.circ) do if ((self.pos + d * c[1] - p) * XZ).Magnitude - c[2] < r then return true end end return false end
function M:frente() return V(-math.sin(self.yaw), 0, -math.cos(self.yaw)) end
function M:boca() return self.pos + self:frente() * B.boca[1] * self.k + V(0, B.boca[2] * self.k, 0) end
function M:lugar(f, lado) local d = self:frente(); return self.pos + (d * f + V(-d.Z, 0, d.X) * (lado or 0)) * self.k end
-- vontade: destino (Vector3) ou nada; vel; olhar = ponto para onde virar parado
function M:ir(p, vel, modo) self.dest = p; self.alvoVel = vel or 0; self.modo = modo; self.olha = nil end
function M:parar(olha) self.dest = nil; self.alvoVel = 0; self.olha = olha; self.modo = nil end
function M:solido(sim) for _, p in ipairs(self.caixas) do p.CanCollide = sim end end      -- na investida ele passa pelas pessoas que joga para o lado
function M:segura(m) if m == self.come then return false end; if not self.emCarga then return true end; local p = m:GetAttribute("Porte"); return not self.emCarga[m] and (p == "grande" or p == "gigante" or p == "colossal") end                               -- come: a presa caida, em que ele encosta o focinho

local VP, VB = math.max(30, B.comprimento * 0.6 + 10), 40 + math.max(0, B.comprimento - 24)      -- ate onde ele olha em volta (o corpo comprido alcanca mais longe)
local LONGO = B.comprimento > 24                                            -- corpo comprido (Serpente, Leviata, Cerbero): pode cruzar outro corpo em X
local function outros(s)                                                    -- circulos de quem esta perto
	local L = {}; local G = LONGO and {} or nil; s.longos = G; local p = s.pos; local t = os.clock(); local FUNDO = C.mar and s.nadando and (C.mar.some * 1.7) * s.k + 4 or 1e9; local function nivel(y) return math.abs(y - p.Y) < FUNDO end      -- no mar, quem esta muito acima ou abaixo nao atrapalha
	for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; local h = ch and ch:FindFirstChild("HumanoidRootPart"); if h and ch ~= s.carona and ch ~= s.come and not s.emCarga and t > (s.passou or 0) and (h.Position - p).Magnitude < VP and nivel(h.Position.Y - 5 * s.k) then table.insert(L, { h.Position, 1.3, leve = true }) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do
		if m ~= s.m and m:IsDescendantOf(workspace) and not m:GetAttribute("CarregadoPor") and s:segura(m) then
			local b = proprios[m]; if b then
				if (b.pos - p).Magnitude < VB and nivel(b.pos.Y) then local d = b:frente(); local morto = b.morto; if not (morto and b.sumindo) then if G and not b.fica then table.insert(G, b) end; for _, c in ipairs(b.circ) do table.insert(L, { b.pos + d * c[1] + (c[3] and V(-d.Z, 0, d.X) * c[3] or V()), c[2] * (morto and 0.8 or 0.94), de = b, jog = m:GetAttribute("CavaleiroUserId") ~= nil }) end end end
			elseif not m:GetAttribute("Incapacitado") then local cf = m:GetPivot(); if (cf.Position - p).Magnitude < 46 and nivel(cf.Position.Y) then
				local e = m:GetExtentsSize(); local c, l = math.max(e.X, e.Z), math.min(e.X, e.Z); local lk = cf.LookVector * XZ; lk = lk.Magnitude > 0.05 and lk.Unit or V(0, 0, 1); local n = math.max(1, math.ceil(c / l)); local rr = math.min(l / 2, 3.4)
				for i = 0, n - 1 do table.insert(L, { cf.Position + lk * (n == 1 and 0 or (i / (n - 1) - 0.5) * (c - l)), rr, jog = m:GetAttribute("CavaleiroUserId") ~= nil }) end
			end end
		end
	end
	for _, n in ipairs(CS:GetTagged("Ninho" .. X.id)) do local q = n.PrimaryPart and n.PrimaryPart.Position; if q and (q - p).Magnitude < 50 and nivel(q.Y) then table.insert(L, { q, n:GetAttribute("Raio") or 9, fixo = true }) end end
	return L
end
local rSem = RaycastParams.new(); rSem.FilterType = Enum.RaycastFilterType.Exclude; rSem.RespectCanCollide = true; rSem.IgnoreWater = true
-- sai da agua (ou caca o ovo): barranco de terra nao conta como parede; arvore, pedra e construcao continuam contando
function M:escala() if not self:na() then return false end; if (self.fundoAtual or 0) > 0.6 then self.tMolhado = os.clock() end; return self.caca == true or os.clock() - (self.tMolhado or 0) < 2.5 end
local function semTerra() local L = table.clone(ignorar()); table.insert(L, workspace.Terrain); rSem.FilterDescendantsInstances = L end
local function bate(a, b, r, solta)                                          -- esfera de a ate b encosta em algo solido?
	local d = b - a; if d.Magnitude < 1e-3 then return nil end; local h = workspace:Spherecast(a, r, d, solta and rSem or rPar); if h and h.Instance ~= workspace.Terrain then return h end; if h and h.Normal.Y < 0.45 then return h end; return Obst.varre(a, b, r)
end
function M:linhaLivre(p)                                                    -- a reta ate p esta livre para a carga? (arvore, pedra, barranco, agua funda)
	rPar.FilterDescendantsInstances = ignorar(); local K = self.k; local v = (p - self.pos) * XZ; if v.Magnitude < 1 then return true end; local d = v.Unit; local o = self.pos + V(0, 7.5 * hx * K, 0); if bate(o + d * 4 * cx * K, o + v, 3.2 * lx * K) then return false end
	local y0 = self.pos.Y; for t = 10, v.Magnitude, 8 do local q = self.pos + d * t; local y = M.chao(V(q.X, y0, q.Z), 9, 14); if not y or math.abs(y - y0) > 5 or M.fundo(V(q.X, y0, q.Z), y) > C.aguaMax * K then return false end; y0 = y end; return true
end
local function cruza(s, d, alc)                                              -- outro animal (ou o ninho) no caminho desse lado? o destino em si nao conta
	local r = 3.6 * lx * s.k; for _, o in ipairs(s.viz or {}) do if not o.leve and math.abs(s.pos.Y - o[1].Y) < 14 and not (s.dest and ((o[1] - s.dest) * XZ).Magnitude < 13) then local v = (o[1] - s.pos) * XZ; local t = v:Dot(d); if t > 0 and t < alc + 7 * cx * s.k + o[2] and (v - d * t).Magnitude < o[2] + r then return true end end end; return false
end
local function fixo(s, d, n)                                                    -- o ninho esta logo a frente do focinho?
	for _, o in ipairs(s.viz or {}) do if o.fixo and math.abs(s.pos.Y - o[1].Y) < 14 then local v = (o[1] - s.pos) * XZ; local t = v:Dot(d); if t > 0 and t < n * s.k + o[2] and (v - d * t).Magnitude < o[2] + 2.6 * s.k then return true end end end; return false
end
function M:rumo(dir, alcance)                                                -- desvia: devolve o angulo livre mais perto do desejado
	if os.clock() < self.tDesvio then return self.desvio end
	self.tDesvio = os.clock() + 0.2; rPar.FilterDescendantsInstances = ignorar(); local solta = self:escala(); if solta then semTerra() end; local base = math.atan2(-dir.X, -dir.Z); local K = self.k; local o = self.pos + self:frente() * 3 * cx * K + V(0, math.max(2, 7 * hx * K), 0); local y0 = self.pos.Y
	local melhor, quase
	for _, g in ipairs({ 0, 22, 45, 70, 100, 135 }) do for _, s in ipairs(g == 0 and { 1 } or { self.lado, -self.lado }) do
		local y = base + math.rad(g * s); local d = V(-math.sin(y), 0, -math.cos(y)); local ok = not bate(o, o + d * alcance, 3.4 * lx * K, solta)
		if ok then for _, k in ipairs({ 0.45, 1 }) do local q = self.pos + d * (6 * cx * K + alcance * k); local yc, fu = self:nivel(q, 9, 14); if not yc or math.abs(yc - y0) > C.degrau + (solta and 8 or self:na() and 3 or 0) + 5 * k or not self:na() and fu > C.aguaMax * K then ok = false; break end end end
		if ok and cruza(self, d, alcance) then quase = quase or { math.rad(g * s) }; ok = false end
		if ok then melhor = math.rad(g * s); if g > 0 then self.lado = s end; break end
	end; if melhor then break end end; melhor = melhor or quase and quase[1]
	self.cercado = melhor == nil; self.desvio = melhor or math.rad(150 * self.lado); return self.desvio
end
function M.cruza(p, d, L, b)                                               -- a linha do meu corpo cruza a dele? devolve quanto falta para sair e se a saida mais curta e para tras
	if math.abs(p.Y - b.pos.Y) > (L[1][2] + b.circ[1][2]) * 1.6 + 1 then return end; local e = b:frente(); local w = (b.pos - p) * XZ; local cr = d.X * e.Z - d.Z * e.X; if math.abs(cr) < 0.08 then return end
	local a = (w.X * e.Z - w.Z * e.X) / cr; local c = (w.X * d.Z - w.Z * d.X) / cr; local f, t = L[1][1], L[#L][1]; local bf, bt = b.circ[1][1], b.circ[#b.circ][1]      -- a: ponto do cruzamento no meu corpo; c: no dele
	if a > f or a < t or c > bf or c < bt then return end; return math.min(f - a, a - t), f - a <= a - t
end
local function invade(viz, L, p, d)                                         -- quanto o corpo, naquela direcao, entra em outro animal
	local pior = 0; for _, o in ipairs(viz) do if not o.leve and math.abs(p.Y - o[1].Y) < 14 then for _, c in ipairs(L) do local v = (p + d * c[1] - o[1]) * XZ; local x = c[2] + o[2] + 0.25 - v.Magnitude; if x > pior then pior = x end end end end; return pior
end
local ESFERAS = B.esferas; local PB = 1e9; for _, e in ipairs(ESFERAS) do PB = math.min(PB, e[3] - e[2]) end; PB -= 0.5        -- {frente, raio, altura}; PB = o ponto mais baixo delas
M.outros = outros
-- 30/12 (usuario: "um jogador nao deve empurrar nenhum animal"): encostado em jogador, ou no animal que ele monta, o corpo nao cede; so nao avanca para dentro dele.
-- Devolve o passo sem a parte que entraria na pessoa. [voltar: DOCS/empurrao/antes_3012]
local function firme(self, o, novo, dir, L)
	if math.abs(novo.Y - o[1].Y) >= 14 then return novo end
	for _, c in ipairs(L) do
		local v = (novo + dir * c[1] + V(-dir.Z, 0, dir.X) * (c[3] or 0) - o[1]) * XZ
		if v.Magnitude > 0.05 and c[2] + o[2] + 0.25 > v.Magnitude then local u = v.Unit; local entra = ((novo - self.pos) * XZ):Dot(u); if entra < 0 then novo -= u * entra end end
	end
	return novo
end
function M:passo(dt)
	local a = self.acao; if a then
		a.t += dt; if a.ao and a.t >= math.min(a.tAo, a.dur - 0.05) then local fn = a.ao; a.ao = nil; fn() end
		if a.t >= a.dur - 0.05 then if self.acao == a then self.acao = nil; if a.f then a.f:Stop(0.3) end; if a.fim then a.fim() end end end
	end
	if not self.jaAndou then self.jaAndou = true; tFora = 0 end      -- primeiro passo: refaz a lista do que os raios ignoram (senao ele sobe no proprio corpo)
	if self.morto then return end; if self.fica then self.vel, self.w = 0, 0; self:marcha(self.k) return end; if self.salto then return self:noAr(dt) end; local p0, K = self.pos, self.k; self.boia = (self.fundoAtual or 0) > (self.boia and 1 or C.aguaMax + 1.6) * K or nil
	local trava = self.acao and self.acao.trava; local quer, vq = nil, 0
	if self.dest and not trava then
		local d = (self.dest - self.pos) * XZ; if d.Magnitude > 1 then quer = math.atan2(-d.X, -d.Z) + (self.direto and 0 or self:rumo(d.Unit, math.min(math.clamp(self.vel * 0.7 + 6, 8, 24), d.Magnitude + 1))); vq = self.alvoVel * (self.fatorVel or 1) * (self.animo or 1) * (self.fatorTerra or 1); local e = math.abs(dif(self.yaw, quer)); if not self.emCarga then vq *= e > 1.9 and 0.2 or e > 1.1 and 0.5 or e > 0.6 and 0.8 or 1 end
			if e > 0.3 and not self.direto and self.vel < 16 * K then local fr = self:frente(); local n0 = self.pos + fr * 9 * cx * K + V(0, 8 * hx * K + math.max(0, 2.2 - PB * K), 0); rPar.FilterDescendantsInstances = ignorar(); if bate(n0, n0 + fr * 4.5 * cx * K, 2.7 * lx * K) then vq = math.min(vq, -4.5 * math.max(K, 0.6)) elseif bate(n0, n0 + fr * 8 * cx * K, 2.6 * lx * K) or fixo(self, fr, 17 * cx) then vq = math.min(vq, 0.6) end end end      -- tronco ou pedra logo a frente do focinho: colado nele, recua girando; perto, gira quase parado antes de seguir
	elseif self.olha and not (trava and not self.acao.vira) then local d = (self.olha - self.pos) * XZ; if d.Magnitude > 1 then quer = math.atan2(-d.X, -d.Z) end end
	-- 28/12: encaixado de verdade, nem a frente nem a re passam: escorrega para o lugar livre mais perto (sem atravessar tronco). Duas vezes seguidas: quem manda desiste do caminho
	local lz = self.livra; if lz then
		lz.t += dt; local q = math.min(1, lz.t / lz.dur); local e = q * q * (3 - 2 * q); local p = lz.p0:Lerp(lz.p1, e); local y = self:nivel(p, 5, 13); self.pos = V(p.X, y and self.pos.Y + (y - self.pos.Y) * math.min(1, 12 * dt) or p.Y, p.Z); self.yaw = lz.y0 + lz.dy * e; self.vel, self.w, self.assentou = lz.v, 0, nil; if q >= 1 and lz.p2 and not trava then self.livra = { p0 = lz.p1, p1 = lz.p2, y0 = self.yaw, dy = 0, t = 0, dur = 1.5, v = 4.7 * K } elseif q >= 1 or trava then self.livra, self.marco, self.vel, self.tRe = nil, nil, 0, 0 end
		local f, n = self:frente(), self.norm; local rt = f:Cross(n).Unit; self.raiz.CFrame = CFrame.fromMatrix(self.pos, rt, n, rt:Cross(n).Unit); self:marcha(K) return
	end
	if self.dest and not trava and not self.direto and not self.salto and not C.mar and not self.nadando and ((self.dest - self.pos) * XZ).Magnitude > 3 then local mk = self.marco
		if not mk or ((self.pos - mk.p) * XZ).Magnitude > 3 * math.max(K, 0.6) then self.marco = { p = self.pos, t = 0, bateu = 0 } else mk.t += dt; if mk.t > 5 then if mk.bateu > 1.2 then self:escapa() end; self.marco = nil end end
	else self.marco = nil end
	-- encaixado entre troncos: da uns passos para tras e tenta de novo
	self.tRe = (self.tRe or 0) - dt; if self.preso > 0.6 and self.tRe < -1 and self.dest and not trava and not self.direto then self.tRe = 1.1; self.preso = 0; self.lado = -self.lado; self.tDesvio = 0 end
	local re = self.tRe > 0 and self.dest and not trava and not self.direto; if re then vq = -5.5 * math.max(K, 0.6) end
	local rc = self.recua; if rc and not trava then quer = nil; vq = -(rc.v or 4.8) * math.max(K, 0.5); rc.t = (rc.t or 0) + dt; rc.resta += math.min(self.vel, 0) * dt; if rc.resta <= 0 or rc.t > 11 then self.recua = nil end end      -- sai da beira da agua de costas, reto, para nao varrer quem bebe ao lado
	self.vel += math.clamp(vq - self.vel, -(self.freia or C.freia) * dt, C.acel * (self.impulso or 1) * dt); if math.abs(self.vel) < 0.05 and vq == 0 then self.vel = 0 end
	local av = math.abs(self.vel); local wmax = self.giroFixo or math.rad(av < 0.8 and C.giroParado or av < 9 * K and C.giroAnda or av < 19 * K and C.giroTrota or C.giroCorre) * (self.giro or 1) * (K < 0.7 and 1.6 or 1); local e = quer and dif(self.yaw, quer) or 0; local wq = math.abs(e) < 0.03 and 0 or math.clamp(e * 2.6, -wmax, wmax); self.w += math.clamp(wq - self.w, -5.4 * dt, 5.4 * dt); if not quer then self.w *= math.max(0, 1 - 8 * dt); if math.abs(self.w) < 0.004 then self.w = 0 end end
	self.tOut = (self.tOut or 0) - dt; if self.tOut <= 0 then self.tOut = LONGO and self.longos and #self.longos > 0 and 0.03 or self.vel == 0 and 0.2 or 0.1; self.viz = outros(self) end
	local L = self.circ; local yaw = self.yaw + self.w * dt; local dir = V(-math.sin(yaw), 0, -math.cos(yaw))
	if self.w ~= 0 and #self.viz > 0 and not self.emCarga then local d1 = invade(self.viz, L, self.pos, dir); if d1 > 0.2 and d1 > invade(self.viz, L, self.pos, self:frente()) then yaw = self.yaw + self.w * dt * (LONGO and d1 > 0.6 and 0 or 0.28); dir = V(-math.sin(yaw), 0, -math.cos(yaw)) end end      -- a cabeca ou a garupa iria varrer o vizinho: gira devagar enquanto se afasta
	local novo = self.pos + dir * self.vel * dt; local parou = false
	local z = self.desliza; if z then z.t += dt; if z.t > z.ate then self.desliza = nil elseif z.t > z.de then novo += V(-dir.Z, 0, dir.X) * (z.lado * z.dist / (z.ate - z.de) * dt) end end      -- esquiva: escorrega para o lado
	local lv = self.leva; if lv then lv.t -= dt; if lv.t <= 0 then self.leva = nil else novo += lv.v * dt; self.assentou = nil end end      -- empurrado ou puxado por um poder
	-- dois corpos compridos em X: os circulos empurram para os dois lados e ninguem sai. Cada um sai pela ponta mais perto do cruzamento (28/12)
	local X0; if self.longos and #self.longos > 0 and not self.emCarga and not self.fica then
		for _, b in ipairs(self.longos) do local s, atras = M.cruza(novo, dir, L, b); if s then X0 = X0 or {}; X0[b] = true; local q = self.sai; if not q or q.b ~= b or os.clock() - q.t > 0.4 then q = { b = b, v = atras and -1 or 1 }; self.sai = q end; q.t = os.clock(); novo += dir * (q.v * 13 - self.vel) * dt end end
	end
	-- nao sobe em ninguem: afasta os circulos
	for _, o in ipairs(self.viz) do if o.leve or o.jog then novo = firme(self, o, novo, dir, L) continue end; local mp, pen; if math.abs(novo.Y - o[1].Y) < 14 and not (X0 and o.de and X0[o.de]) then for _, c in ipairs(L) do local v = (novo + dir * c[1] - o[1]) * XZ; local p = o.fixo and self.sobreNinho and c[1] > B.ff * K and -1 or c[2] + o[2] + 0.25 - v.Magnitude; if p > 0 and (not pen or p > pen) then local ad = v:Dot(dir); if c[1] > 4 * K and ad > 0 then v -= dir * ad * 2 end; pen, mp = p, v end end end      -- da metade da frente ele sempre recua: nunca empurra a pessoa adiante
		if pen then novo += (mp.Magnitude > 0.05 and mp.Unit or V(dir.Z, 0, -dir.X)) * math.min(pen, (LONGO and math.max(self.vel, 0) + 5 + pen * 4 or math.max(pen > 1.5 and 10 or 6, self.vel * 1.05)) * dt) end end
	local mexe = (novo - self.pos).Magnitude > 0.002 or math.abs(yaw - self.yaw) > 1e-4
	if not mexe and self.assentou and not self:na() then self:marcha(K) return end      -- parado e ja assentado: nada a medir (a manada pastando quase nao pesa)
	-- nao atravessa nada solido: peito, cabeca e quadril
	rPar.FilterDescendantsInstances = ignorar(); local solta = self:escala(); if solta then semTerra() end; local d0 = self:frente()
	if mexe then
		local alt = math.max(0, 2.2 - PB * K)      -- corpo pequeno: sobe um pouco as esferas para nao raspar em degrau baixo
		for _, c in ipairs(ESFERAS) do local f1, y1 = c[1] * K, c[3] * K + alt; local h = bate(self.pos + d0 * f1 + V(0, y1, 0), novo + dir * f1 + V(0, y1, 0), c[2] * K, solta)
			if h then parou = true; if self.marco then self.marco.bateu += dt end; if self.emCarga and c[1] > 0 then self.trombou = true end; local n = h.Normal * XZ; if c[1] > 0 and n.Magnitude > 0.1 then n = n.Unit; local mv = (novo - self.pos) * XZ; novo = self.pos + mv - n * math.min(0, mv:Dot(n)) elseif c[1] < 0 and self.vel > 0 and not bate(self.pos + d0 * 11.4 * cx * K + V(0, 9 * hx * K + alt, 0), self.pos + d0 * (11.7 * cx * K + self.vel * dt) + V(0, 9 * hx * K + alt, 0), 2.5 * lx * K) then novo = self.pos + d0 * self.vel * dt; parou = self.vel < 0.8 else novo = self.pos end; local gira = c[1] > 0 and self.w ~= 0; if gira then for _, c in ipairs(ESFERAS) do local f1, y1 = c[1] * K, c[3] * K + alt; local h = bate(self.pos + d0 * f1 + V(0, y1, 0), novo + dir * f1 + V(0, y1, 0), c[2] * K, solta); if h then gira = false break end end end; if not gira then yaw = self.yaw; dir = d0; self.w = 0 end; break end end      -- o quadril encostou: segue reto ate ele passar, sem girar
	end
	local FF, FT = B.ff, B.ft; local yF, yT = self:nivel(novo + dir * FF * K, solta and 14 or self:na() and 8 or 5, 13), self:nivel(novo + dir * FT * K, solta and 9 or 5, 13); local lt = V(-dir.Z, 0, dir.X); local yE, yD = self:nivel(novo + lt * B.lado * K, 5, 12), self:nivel(novo - lt * B.lado * K, 5, 12); local ym = yF and yT and yT + (yF - yT) * (-FT / (FF - FT))
	local sobeAgua = ym and self:na() and ym > self.pos.Y and M.fundo(self.pos, self.pos.Y) > CALADO * K      -- esta no fundo: sobe ate boiar
	local fr6 = ym and not self:na() and M.fundo(novo + dir * (self.vel < 0 and -11 or 8) * cx * K, self.vel < 0 and yT or yF) or 0      -- profundidade adiante: sem motivo, nunca segue para o fundo
	if ym and (sobeAgua or math.abs(ym - self.pos.Y) < C.degrau + (self:na() and 2 or 0)) and (self:na() or av < 0.1 or fr6 <= C.aguaMax * K + 0.6 or fr6 <= (self.fundoAtual or 0) + 0.1) then
		local _, fd = self:nivel(novo, 5, 14); self.fundoAtual = self:na() and fd or M.fundo(novo, ym); self.nadando = self:na() and fd > (CALADO - 1.2) * K or nil; if self.nadando ~= self.nadDito then self.nadDito = self.nadando; self.m:SetAttribute("Nadando", self.nadando) end; local fr = (dir * (FF - FT) * K + V(0, math.clamp(yF - yT, -6 * K, 6 * K), 0)).Unit; local ld = lt * 2 * B.lado * K + V(0, yE and yD and math.clamp(yE - yD, -1.5 * K, 1.5 * K) or 0, 0); local n = ld:Cross(fr); n = n.Y < 0 and -n or n
		self.norm = self.norm:Lerp(n.Unit, math.min(1, 6 * dt)).Unit; self.assentou = not mexe and (self.norm - n.Unit).Magnitude < 0.004 and math.abs(ym - self.pos.Y) < 0.02; self.pos = V(novo.X, self.pos.Y + (sobeAgua and math.min(ym - self.pos.Y, (self.subida or 9) * dt) or (ym - self.pos.Y) * math.min(1, 12 * dt)), novo.Z); self.yaw = yaw; self.semChao = 0
	else
		self.yaw = yaw; self.vel *= math.max(0, 1 - 6 * dt); parou = true; if self.emCarga then self.trombou = true end; self.semChao = (self.semChao or 0) + dt
		if self.semChao > 1.5 then self.semChao = 0; local y = C.mar and self:nivel(self.pos, 14, 40) or not C.mar and M.chao(self.pos, 14, 40); if y and math.abs(y - self.pos.Y) > 0.5 then self.pos = V(self.pos.X, y, self.pos.Z) end end      -- perdeu o chao: assenta de novo
	end
	if self.dest and self.vel > 2 and ((self.pos - p0) * XZ).Magnitude < self.vel * dt * 0.3 then parou = true end      -- empurrado de volta por um circulo (ninho, animal): tambem conta como preso
	self.preso = parou and self.dest and self.preso + dt or math.max(0, self.preso - dt * 2)
	if self.vel > 4 and not self.emCarga then local real = ((self.pos - p0) * XZ).Magnitude / math.max(dt, 1e-3); if real < self.vel * 0.55 then self.vel = math.max(real, 2, self.vel - 45 * dt) end end      -- encostou em algo: perde a velocidade (nao galopa no mesmo lugar)
	local f = self:frente(); local n = self.norm; local rt = f:Cross(n).Unit; self.raiz.CFrame = CFrame.fromMatrix(self.pos, rt, n, rt:Cross(n).Unit)
	self:marcha(K); if self.cadaPasso then self.cadaPasso(dt) end
end
function M:marcha(K)                                                         -- clipe da vez (C.passos: do mais lento ao mais rapido), com uma folga entre um e outro para nao ficar trocando
	if self.postura then return end; local v, av = self.vel, math.abs(self.vel); local lim = K < 0.95 and 1 / math.sqrt(K) or 1; local N = C.clipes or {}; local L = C.passos
	if self.nadando then if av < 0.7 then self:locomover(N.nadoParado or "NadoParado", 1, 0.45) else self:locomover(N.nado or "Nado", math.clamp(av / (C.velNada * K), 0.7, 2.4 * lim), 0.4) end self.passada = nil return end
	if self.emCarga and N.carga then self.passada = #L; self:locomover(N.carga, math.clamp(av / ((C.velCarga or 29) * K), 0.55, 1.5 * lim), 0.2) return end
	if self.presa and N.arrasta then self:locomover(N.arrasta, av > 0.3 and math.clamp(av / (C.velAnda * K), 0.4, 1.4) or 0.02, 0.3) return end
	if v < -0.3 then self:locomover(L[1].clipe, math.clamp(v / (L[1].v * K), -1.3 * lim, -0.4)); self.passada = nil return end
	if self.modo == "furtivo" and N.furtivo and av < 11 * K then if av > 0.25 then self:locomover(N.furtivo, math.clamp(av / (C.velFurtivo * K), 0.5, 2 * lim), 0.45) else self:locomover(N.furtivo, 0.02, 0.45) end; self.passada = nil return end      -- parado no meio do bote: fica abaixado
	if self.forte and N.fortaleza then self:locomover(av > 0.3 and N.fortaleza[2] or N.fortaleza[1], av > 0.3 and math.clamp(av / (C.velFortaleza * K), 0.6, 1.8) or 1, 0.3); self.passada = nil return end
	local q = self.passada or 0; local n = 0; for i, p in ipairs(L) do if av > (q >= i and p.sai or p.entra) * (i == 1 and 1 or K) then n = i end end
	if n > 0 then
		local fase = self.passada == n; self.passada = n; local p = L[n]; local nome = p.clipe; local g, qual = math.abs(math.deg(self.w)), 0; for i, q in ipairs(p.curvas or {}) do if g > q[1] * ((self.curva or 0) >= i and 0.7 or 1) then qual = i; nome = self.w > 0 and q[2] or q[3] end end; self.curva = qual      -- virando: passos de curva (p.curvas = { {graus/s, esquerda, direita}, ... })
		self:locomover(nome, math.clamp(av / (p.v * K), p.min or 0.55, (p.max or 1.45) * lim), fase and 0.25 or p.mistura or 0.32, fase)
	elseif math.abs(self.w) > 0.12 then self.passada = nil; self:locomover(self.w > 0 and "VirarE" or "VirarD", math.clamp(math.abs(self.w) / math.rad(C.velVira or 50), 0.5, 1.7), 0.3)
	else self.passada = nil; self:locomover(self.calmo or "Repouso", 1, 0.6) end
end

-- ------------------------------------------------------------------ Salto: a altura ja esta no movimento (ou em B.salto.alto); aqui vai o avanco. sai/cai/acaba = s do movimento
local PULO = B.salto or { sai = 0.66, cai = 1.65, acaba = 2.6, clipe = "Salto" }; local SAI, CAI, ACABA = PULO.sai, PULO.cai, PULO.acaba
function M:cabeEm(p, dir, sem)                                               -- da para pousar aqui? chao firme, quase plano, sem agua funda, sem obstaculo e sem ninguem embaixo
	rPar.FilterDescendantsInstances = ignorar(); local K = self.k; local y, n = M.chao(V(p.X, math.max(p.Y, self.pos.Y), p.Z), 12, 34); if not y or n.Y < 0.72 or M.fundo(p, y) > 1.6 * K then return nil end; local q = V(p.X, y, p.Z)
	for _, f in ipairs({ B.ff, B.ft }) do local g = M.chao(q + dir * f * K, 7, 14); if not g or math.abs(g - y) > 4.4 * K + 0.6 or M.fundo(q + dir * f * K, g) > 2.4 * K then return nil end end
	for _, c in ipairs(ESFERAS) do local o = q + dir * c[1] * K + V(0, c[3] * K + 0.8, 0); if bate(o, o + V(0, 0.4, 0), c[2] * K) or #workspace:GetPartBoundsInRadius(o, c[2] * K * 0.9, self.lvS()) > 0 then return nil end end
	for _, o in ipairs(outros(self)) do if o.leve ~= true and math.abs(q.Y - o[1].Y) < 14 and not (sem and ((o[1] - sem) * XZ).Magnitude < 3) then for _, c in ipairs(self.circ) do if ((q + dir * c[1] - o[1]) * XZ).Magnitude < c[2] + o[2] - 0.6 then return nil end end end end
	return q
end
function M:escapa()                                                          -- procura em volta uma posicao em que o corpo inteiro cabe, da para andar alguns passos e de la o caminho segue livre
	local K, t = self.k, os.clock(); local vezes = t - (self.tEscapa or -99) < 40 and (self.nEscapa or 0) + 1 or 1; self.tEscapa, self.nEscapa = t, vezes; if vezes > 2 then self.preso = 9 end
	local alt = V(0, 5 * K, 0); local alvo = self.dest; local melhor, nota; for _, r in ipairs({ 2, 5, 9, 13, 18 }) do
		for i = 0, 11 do local a = i / 12 * 6.2832; local p = self.pos + V(math.cos(a), 0, math.sin(a)) * r * K; rPar.FilterDescendantsInstances = ignorar(); if not bate(self.pos + alt, p + alt, 1.4 * K) then
			for j = 0, 7 do local yw = self.yaw + j / 8 * 6.2832; local d = V(-math.sin(yw), 0, -math.cos(yw)); local dy = math.abs(dif(self.yaw, yw)); local n = r * 0.15 + dy * 1.2 + (vezes > 1 and math.random() * 3 or 0); if not nota or n < nota then local q = self:cabeEm(p, d); local q2 = q and self:cabeEm(p + d * 7 * K, d); if q2 then
				local v = alvo and (alvo - q2) * XZ; if v and v.Magnitude > 4 then rPar.FilterDescendantsInstances = ignorar(); if bate(q2 + alt, q2 + alt + v.Unit * math.min(v.Magnitude, 16 * K), 2.4 * K) then n += 6 end end; if not nota or n < nota then melhor, nota = { p1 = q, p2 = q2, yaw = yw }, n end end end end end end
		if melhor and nota < 6 then break end end
	if not melhor then self.preso = 9 return end
	local dy = dif(self.yaw, melhor.yaw); local v = (melhor.p1 - self.pos) * XZ; local dur = math.max(0.9, v.Magnitude / (4.5 * K), math.abs(dy) / 1.1); self.livra = { p0 = self.pos, p1 = melhor.p1, p2 = melhor.p2, y0 = self.yaw, dy = dy, t = 0, dur = dur, v = (v:Dot(self:frente()) < 0 and -1 or 1) * math.max(1.5, v.Magnitude / dur) }
end
local lvs = OverlapParams.new(); lvs.RespectCanCollide = true; lvs.FilterType = Enum.RaycastFilterType.Exclude
function M.lvS() local L = table.clone(ignorar()); table.insert(L, workspace.Terrain); lvs.FilterDescendantsInstances = L; return lvs end
function M:podeSaltar(p, sem)                                               -- devolve o ponto do chao, ou nada
	local v = (p - self.pos) * XZ; local d = v.Magnitude; if d < 3 then return nil end; local dir = v.Unit; local q = self:cabeEm(p, dir, sem); if not q or math.abs(q.Y - self.pos.Y) > 9 + d * 0.25 then return nil end
	local K = self.k; local a, b = self.pos + V(0, 9 * hx * K, 0), q + V(0, 9 * hx * K, 0); local m = a:Lerp(b, 0.5) + V(0, 6 * K, 0); if bate(a, m, 3 * lx * K) or bate(m, b, 3 * lx * K) then return nil end; return q
end
function M:saltar(p, op)                                                     -- op: prep (velocidade do preparo), ar (s no ar), mira = funcao que corrige o ponto ate sair do chao, sai, pousa, fim
	self:largar(0.12); local f = self:faixa(PULO.clipe or "Salto"); if f then f:Play(0.14, 1, op.prep) end; self.salto = { p = p, t = 0, f = f, v = op.prep, op = op }; self.acao = { nome = "Salto", f = f, t = 0, dur = 1e9, trava = true }; self:locomover("Repouso", 1, 0.3); self.passada = nil; self.desliza = nil
end
function M:trocaPulo(s, nome, v) if s.f then s.f:Stop(0.08) end; s.f = self:faixa(nome); if s.f then s.f.Priority = Enum.AnimationPriority.Action; s.f:Play(0.08, 1, v) end; if self.acao then self.acao.f = s.f end end      -- salto feito de tres movimentos: preparo, voo e pouso
function M:noAr(dt)
	local s = self.salto; s.t += dt * s.v; local K = self.k; local alvoN = V(0, 1, 0)
	if not s.fase then
		if s.op.mira then local q = s.op.mira(); if q then s.p = q end end; local v = (s.p - self.pos) * XZ; if v.Magnitude > 1 then self.yaw += math.clamp(dif(self.yaw, math.atan2(-v.X, -v.Z)), -6 * dt, 6 * dt) end; self.vel *= math.max(0, 1 - 7 * dt); local q = self.pos + self:frente() * self.vel * dt; local y = M.chao(q, 5, 12); if y and math.abs(y - self.pos.Y) < 2 and self.vel > 1 and not bate(self.pos + V(0, 8 * hx * K, 0), q + self:frente() * 13 * cx * K + V(0, 8 * hx * K, 0), 2.4 * lx * K) then self.pos = V(q.X, y, q.Z) end; alvoN = self.norm
		if s.t >= SAI then s.fase = "ar"; s.de = self.pos; s.v = (CAI - SAI) / s.op.ar; if PULO.voo then self:trocaPulo(s, PULO.voo, 1) elseif s.f then s.f:AdjustSpeed(s.v) end; self.m:SetAttribute("NoAr", true); if s.op.sai then s.op.sai() end end
	elseif s.fase == "ar" then
		if s.op.segue and s.op.mira and s.t < CAI - (CAI - SAI) * 0.2 then s.tMira = (s.tMira or 0) - dt; if s.tMira < 0 then s.tMira = 0.1; s.quer = s.op.mira() end; if s.quer then local v = (s.quer - s.p) * XZ; local m = s.op.segue * dt; if v.Magnitude > 0.05 then s.p += v.Unit * math.min(m, v.Magnitude); s.p = V(s.p.X, s.p.Y + (s.quer.Y - s.p.Y) * math.min(1, 6 * dt), s.p.Z) end end end      -- voo que acompanha o alvo
		local u = math.clamp((s.t - SAI) / (CAI - SAI), 0, 1); self.pos = s.de:Lerp(s.p, u) + V(0, (s.op.alto or (PULO.alto or 0) * K) * 4 * u * (1 - u), 0); local v = (s.p - s.de) * XZ; if v.Magnitude > 1 then self.yaw += dif(self.yaw, math.atan2(-v.X, -v.Z)) * math.min(1, 9 * dt) end
		if u >= 1 then s.fase = "chao"; s.v = 1.3; if PULO.pouso then self:trocaPulo(s, PULO.pouso, 1.3) elseif s.f then s.f:AdjustSpeed(1.3) end; self.m:SetAttribute("NoAr", nil); self.vel = 0; if s.op.pousa then s.op.pousa() end end
	else
		local d = self:frente(); local a, b = M.chao(self.pos + d * B.ff * K, 6, 13), M.chao(self.pos + d * B.ft * K, 6, 13); local e, g = M.chao(self.pos + V(-d.Z, 0, d.X) * B.lado * K, 5, 12), M.chao(self.pos - V(-d.Z, 0, d.X) * B.lado * K, 5, 12)
		if a and b then local fr = d * (B.ff - B.ft) * K + V(0, math.clamp(a - b, -6 * K, 6 * K), 0); local ld = V(-d.Z, 0, d.X) * 2 * B.lado * K + V(0, e and g and math.clamp(e - g, -1.5 * K, 1.5 * K) or 0, 0); local n = ld:Cross(fr); alvoN = (n.Y < 0 and -n or n).Unit; local y = b + (a - b) * (-B.ft / (B.ff - B.ft)); self.pos = V(self.pos.X, self.pos.Y + (y - self.pos.Y) * math.min(1, 10 * dt), self.pos.Z) end
		if s.t >= (s.op.acaba or ACABA) then self.salto = nil; self.acao = nil; self.assentou = nil; if s.f then s.f:Stop(0.35) end; if s.op.fim then s.op.fim() end end
	end
	self.w = 0; self.norm = self.norm:Lerp(alvoN, math.min(1, 7 * dt)).Unit; local f, n = self:frente(), self.norm; local rt = f:Cross(n).Unit; self.raiz.CFrame = CFrame.fromMatrix(self.pos, rt, n, rt:Cross(n).Unit)
end
require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).envolver(M)      -- 29/12: preso por outro animal nao sai do lugar
return M
end
