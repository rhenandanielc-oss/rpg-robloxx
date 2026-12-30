-- Escorpiao_Mundo/Corpo (27/12; mesma base do corpo do Bufalo e do Leao): oito patas sobre o chao, anda para a frente, de lado (sempre encarando) e de costas, vira no lugar, nao
-- atravessa nada (pedra, objeto, animal, jogador), entra so em agua rasa e escolhe o movimento pela velocidade. O raiz fica ancorado. k = tamanho (Adulto = 1).
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local V = Vector3.new; local XZ = V(1, 0, 1)
local C = require(script.Parent.Config); local Obst = require(game:GetService("ServerScriptService"):WaitForChild("Obstaculos_Mapa")); local M = {}; M.__index = M
-- circulos do corpo do adulto: {para a frente do raiz, raio}. Largos no meio por causa das patas (9,9 para cada lado; a ponta delas pode passar um pouco)
local CIRC = { { 13, 3.2 }, { 9, 5.4 }, { 3.6, 7.8 }, { -1.8, 7.6 }, { -6, 4.6 } }
M.CIRC = CIRC; M.FRENTE, M.TRAS = 15.9, -9.6
local proprios = setmetatable({}, { __mode = "k" })                        -- [modelo] = corpo: todos os escorpiaos (nunca sao chao uns dos outros)
local fora, tFora = {}, -9                                                -- o que nao conta como parede nem chao
local function ignorar()
	if os.clock() - tFora > 0.7 then
		tFora = os.clock(); fora = {}; for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(fora, p.Character) end end
		for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(fora, x) end end
		for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do table.insert(fora, m) end; for m in pairs(proprios) do if m.Parent then table.insert(fora, m) end end
	end
	return fora
end
local rChao = RaycastParams.new(); rChao.FilterType = Enum.RaycastFilterType.Exclude; rChao.RespectCanCollide = true; rChao.IgnoreWater = true
local rAgua = RaycastParams.new(); rAgua.FilterType = Enum.RaycastFilterType.Include; rAgua.FilterDescendantsInstances = { workspace.Terrain }; rAgua.IgnoreWater = false
local rPar = RaycastParams.new(); rPar.FilterType = Enum.RaycastFilterType.Exclude; rPar.RespectCanCollide = true; rPar.IgnoreWater = true
function M.chao(p, sobe, desce) rChao.FilterDescendantsInstances = ignorar(); local r = workspace:Raycast(p + V(0, sobe or 5, 0), V(0, -((sobe or 5) + (desce or 16)), 0), rChao); return r and r.Position.Y, r and r.Normal, r and r.Instance end
function M.fundo(p, yc) local r = workspace:Raycast(V(p.X, yc + 40, p.Z), V(0, -80, 0), rAgua); return r and r.Material == Enum.Material.Water and r.Position.Y - yc or 0 end      -- profundidade da agua sobre o chao yc
local CALADO = 9e3                                                        -- nao nada: agua funda e parede para ele
local function vezes(L, k) local r = {}; for i, c in ipairs(L) do r[i] = { c[1] * k, c[2] * k } end return r end
function M:tamanho(k) self.k = k; self.circ = vezes(CIRC, k) end
function M:na() return false end
function M:nivel(p, sobe, desce) local y = M.chao(p, sobe, self:na() and 60 or desce); if not y then return nil, 0 end; local f = M.fundo(p, y); local cal = CALADO * self.k; if self:na() and f > cal then return y + f - cal, f end return y, f end
function M.livreEm(p, k) local y = M.chao(p, 12, 40); return y and M.fundo(p, y) <= C.aguaMax * (k or 1) and y, y end
local function dif(a, b) local d = (b - a) % (2 * math.pi); return d > math.pi and d - 2 * math.pi or d end; M.dif = dif

function M.novo(m, mods)
	local r = m.PrimaryPart; local s = setmetatable({ m = m, raiz = r, vel = 0, w = 0, pos = r.Position, yaw = 0, norm = V(0, 1, 0), alvoVel = 0, faixas = {}, lado = 1, tDesvio = 0, desvio = 0, preso = 0, mods = mods, caixas = {} }, M); proprios[m] = s
	local l = r.CFrame.LookVector; s.yaw = math.atan2(-l.X, -l.Z); s.anim = m:FindFirstChildWhichIsA("Animator", true); s:tamanho(1); for _, x in ipairs(m:GetChildren()) do if x.Name:match("^Corpo%d") then table.insert(s.caixas, x) end end; return s
end
function M:clipe(nome) return self.mods.clipes[nome] end
function M:faixa(nome)
	local f = self.faixas[nome]; if f then return f end; local a = self:clipe(nome); if not a or a.vazio or not self.anim then return nil end
	f = self.anim:LoadAnimation(a.obj); f.Looped = a.loop; f.Priority = a.loop and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action; if a.cabeca then f.Priority = Enum.AnimationPriority.Action2 end; self.faixas[nome] = f; return f
end
function M:locomover(nome, k, mistura)                                       -- clipe em laco da vez
	local f = self:faixa(nome); if not f then return end
	if self.loco ~= nome then if self.loco and self.faixas[self.loco] then self.faixas[self.loco]:Stop(mistura or 0.35) end; self.loco = nome; f:Play(mistura or 0.35, 1, k or 1) end
	if k and math.abs(f.Speed - k) > 0.03 then f:AdjustSpeed(k) end
end
-- acao unica (chifrar, avisar, morrer...). op: vel, trava (nao anda), inicio (s do clipe), solta (s antes do fim em que ja devolve o corpo), ao/tAo = funcao no instante, fim
function M:agir(nome, op)
	op = op or {}; local f = self:faixa(nome); local a = self:clipe(nome); if not a then return 0 end; if self.acao and self.acao.f and not op.junto then self.acao.f:Stop(op.mistura or 0.15) end
	local k = op.vel or 1; local de = op.inicio or 0; if f then f:Play(op.mistura or 0.15, 1, k); if de > 0 then f.TimePosition = de end end
	self.acao = { nome = nome, f = f, t = 0, dur = (a.dur - de - (op.solta or 0)) / k, trava = op.trava, vira = op.vira, ao = op.ao, tAo = op.tAo and op.tAo / k, fim = op.fim }; return self.acao.dur
end
function M:livre() return self.acao == nil end
-- 28/12, pedido do usuario ("enquanto a cauda ataca os projeteis, ele pode bater com as garras tambem"): a cauda tem a propria acao, ao mesmo tempo que as pincas (movimentos que mexem em ossos diferentes)
function M:agirCauda(nome, op) local f = self:faixa(nome); local a = self:clipe(nome); if not a then return 0 end; local k = op.vel or 1; if f then f:Play(op.mistura or 0.12, 1, k) end; self.cauda = { f = f, t = 0, dur = (a.dur - (op.solta or 0)) / k, ao = op.ao, tAo = op.tAo / k, fim = op.fim }; return self.cauda.dur end
function M:caudaLivre() return self.cauda == nil end
function M:largarCauda() local a = self.cauda; if a then self.cauda = nil; if a.f then a.f:Stop(0.15) end; if a.fim then a.fim() end end end
function M:largar(mist) if self.acao then if self.acao.f then self.acao.f:Stop(mist or 0.2) end; self.acao = nil end end
function M:perto(p, r) local d = self:frente(); for _, c in ipairs(self.circ) do if ((self.pos + d * c[1] - p) * XZ).Magnitude - c[2] < r then return true end end return false end
function M:frente() return V(-math.sin(self.yaw), 0, -math.cos(self.yaw)) end
function M:boca() return self.pos + self:frente() * 7 * self.k + V(0, 5.2 * self.k, 0) end
function M:lugar(f, lado) local d = self:frente(); return self.pos + (d * f + V(-d.Z, 0, d.X) * (lado or 0)) * self.k end
-- vontade: destino (Vector3) ou nada; vel; olhar = ponto para onde virar parado
function M:ir(p, vel) self.dest = p; self.alvoVel = vel or 0; self.olha = nil; self.roda = nil; self.guia = nil end
function M:parar(olha) self.dest = nil; self.alvoVel = 0; self.olha = olha; self.roda = nil; self.guia = nil end
function M:guiar(d, vf, vl) self.dest = nil; self.alvoVel = 0; self.roda = nil; self.olha = self.pos + d * 30; self.guia = { vf, vl } end      -- montado: o corpo aponta para d; vf = para a frente (negativo = de costas), vl = de lado
function M:rodear(p, lado, raio, vel) self.dest = nil; self.alvoVel = 0; self.guia = nil; self.olha = p; self.roda = { p = p, lado = lado, raio = raio, vel = vel or C.velLado * self.k } end      -- anda de lado em volta de p, encarando, a essa distancia
function M:segura(m) return m ~= self.come end                               -- come: a presa caida, em que ele encosta o focinho

local function outros(s)                                                    -- circulos de quem esta perto
	local L = {}; local p = s.pos; local t = os.clock()
	for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; local h = ch and ch:FindFirstChild("HumanoidRootPart"); if h and ch ~= s.carona and ch ~= s.come and (h.Position - p).Magnitude < 30 then table.insert(L, { h.Position, 1.3, leve = true }) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do
		if m ~= s.m and m:IsDescendantOf(workspace) and not m:GetAttribute("CarregadoPor") and s:segura(m) then
			local b = proprios[m]; if b and b.enterrado then continue end; if b then
				if (b.pos - p).Magnitude < 40 then local d = b:frente(); local morto = b.morto; if not (morto and b.sumindo) then for _, c in ipairs(b.circ) do table.insert(L, { b.pos + d * c[1], c[2] * (morto and 0.8 or 0.94), jog = m:GetAttribute("CavaleiroUserId") ~= nil }) end end end
			elseif not m:GetAttribute("Incapacitado") then local cf = m:GetPivot(); if (cf.Position - p).Magnitude < 46 then
				local e = m:GetExtentsSize(); local c, l = math.max(e.X, e.Z), math.min(e.X, e.Z); local lk = cf.LookVector * XZ; lk = lk.Magnitude > 0.05 and lk.Unit or V(0, 0, 1); local n = math.max(1, math.ceil(c / l)); local rr = math.min(l / 2, 3.4)
				for i = 0, n - 1 do table.insert(L, { cf.Position + lk * (n == 1 and 0 or (i / (n - 1) - 0.5) * (c - l)), rr, jog = m:GetAttribute("CavaleiroUserId") ~= nil }) end
			end end
		end
	end
	for _, n in ipairs(CS:GetTagged("NinhoEscorpiao")) do local q = n.PrimaryPart and n.PrimaryPart.Position; if q and (q - p).Magnitude < 50 then table.insert(L, { q, n:GetAttribute("Raio") or 9 }) end end
	return L
end
local rSem = RaycastParams.new(); rSem.FilterType = Enum.RaycastFilterType.Exclude; rSem.RespectCanCollide = true; rSem.IgnoreWater = true
-- sai da agua (ou caca o ovo): barranco de terra nao conta como parede; arvore, pedra e construcao continuam contando
function M:escala() if not self:na() then return false end; if (self.fundoAtual or 0) > 0.6 then self.tMolhado = os.clock() end; return self.caca == true or os.clock() - (self.tMolhado or 0) < 2.5 end
local function semTerra() local L = table.clone(ignorar()); table.insert(L, workspace.Terrain); rSem.FilterDescendantsInstances = L end
local function bate(a, b, r, solta)                                          -- esfera de a ate b encosta em algo solido?
	local d = b - a; if d.Magnitude < 1e-3 then return nil end; local h = workspace:Spherecast(a, r, d, solta and rSem or rPar); if h and h.Instance ~= workspace.Terrain then return h end; if h and h.Normal.Y < 0.45 then local u = V(0, 3.4, 0); local w = workspace:Spherecast(a + u, r, d, solta and rSem or rPar); if w and (w.Instance ~= workspace.Terrain or w.Normal.Y < 0.45) then return w end end; return Obst.varre(a, b, r)      -- degrau baixo de areia ou terra: passa por cima; barranco: para
end
function M:linhaLivre(p)                                                    -- a reta ate p esta livre para a carga? (arvore, pedra, barranco, agua funda)
	rPar.FilterDescendantsInstances = ignorar(); local K = self.k; local v = (p - self.pos) * XZ; if v.Magnitude < 1 then return true end; local d = v.Unit; local o = self.pos + V(0, 7.5 * K, 0); if bate(o + d * 4 * K, o + v, 3.2 * K) then return false end
	local y0 = self.pos.Y; for t = 10, v.Magnitude, 8 do local q = self.pos + d * t; local y = M.chao(V(q.X, y0, q.Z), 9, 14); if not y or math.abs(y - y0) > 5 or M.fundo(V(q.X, y0, q.Z), y) > C.aguaMax * K then return false end; y0 = y end; return true
end
local function cruza(s, d, alc)                                              -- outro animal (ou o ninho) no caminho desse lado? o destino em si nao conta
	local r = 3.6 * s.k; for _, o in ipairs(s.viz or {}) do if not o.leve and math.abs(s.pos.Y - o[1].Y) < 14 and not (s.dest and ((o[1] - s.dest) * XZ).Magnitude < 13) then local v = (o[1] - s.pos) * XZ; local t = v:Dot(d); if t > 0 and t < alc + 7 * s.k + o[2] and (v - d * t).Magnitude < o[2] + r then return true end end end; return false
end
function M:rumo(dir, alcance)                                                -- desvia: devolve o angulo livre mais perto do desejado
	if os.clock() < self.tDesvio then return self.desvio end
	self.tDesvio = os.clock() + 0.2; rPar.FilterDescendantsInstances = ignorar(); local solta = self:escala(); if solta then semTerra() end; local base = math.atan2(-dir.X, -dir.Z); local K = self.k; local o = self.pos + self:frente() * 3 * K + V(0, math.max(2, 7 * K), 0); local y0 = self.pos.Y
	local melhor, quase
	for _, g in ipairs({ 0, 22, 45, 70, 100, 135 }) do for _, s in ipairs(g == 0 and { 1 } or { self.lado, -self.lado }) do
		local y = base + math.rad(g * s); local d = V(-math.sin(y), 0, -math.cos(y)); local sb = self:nivel(self.pos + d * alcance, 12, 14); local ok = not bate(o, o + d * alcance + V(0, sb and math.clamp(sb - y0, -8, 12) or 0, 0), 5.2 * K, solta)      -- a varredura sobe e desce com a duna
		if ok then for _, k in ipairs({ 0.45, 1 }) do local q = self.pos + d * (6 * K + alcance * k); local yc, fu = self:nivel(q, 9, 14); if not yc or math.abs(yc - y0) > C.degrau + (solta and 8 or self:na() and 3 or 0) + 5 * k or not self:na() and fu > C.aguaMax * K then ok = false; break end end end
		if ok and cruza(self, d, alcance) then quase = quase or { math.rad(g * s) }; ok = false end
		if ok then melhor = math.rad(g * s); if g > 0 then self.lado = s end; break end
	end; if melhor then break end end; melhor = melhor or quase and quase[1]
	self.cercado = melhor == nil; self.desvio = melhor or math.rad(150 * self.lado); return self.desvio
end
local function invade(viz, L, p, d)                                         -- quanto o corpo, naquela direcao, entra em outro animal
	local pior = 0; for _, o in ipairs(viz) do if not o.leve and math.abs(p.Y - o[1].Y) < 14 then for _, c in ipairs(L) do local v = (p + d * c[1] - o[1]) * XZ; local x = c[2] + o[2] + 0.25 - v.Magnitude; if x > pior then pior = x end end end end; return pior
end
local ESFERAS = { { 5, 3.7, 4.6, 0 }, { 11.6, 3.1, 3.9, 0 }, { -4.6, 3.5, 4.8, 0 }, { 1.5, 2.3, 3.4, 6.6 }, { 1.5, 2.3, 3.4, -6.6 } }      -- {frente, raio, altura, lado}: tronco, pincas, fim do corpo e as patas de cada lado
local lvE = OverlapParams.new(); lvE.RespectCanCollide = true; lvE.FilterType = Enum.RaycastFilterType.Exclude
local function cabeAqui(self, p, d)                                           -- o corpo inteiro cabe aqui, em chao firme e sem ninguem?
	rPar.FilterDescendantsInstances = ignorar(); local K = self.k; local y = M.chao(p, 12, 34); if not y or M.fundo(p, y) > 1.6 * K then return nil end; local q = V(p.X, y, p.Z); local lt = V(-d.Z, 0, d.X)
	for _, s in ipairs({ 5, -5 }) do local g = M.chao(q + d * s * K, 7, 14); if not g or math.abs(g - y) > 4.4 * K + 0.6 then return nil end end
	local L = table.clone(ignorar()); table.insert(L, workspace.Terrain); lvE.FilterDescendantsInstances = L
	for _, c in ipairs(ESFERAS) do local o = q + d * c[1] * K + lt * (c[4] or 0) * K + V(0, c[3] * K + 0.8, 0); if bate(o, o + V(0, 0.4, 0), c[2] * K) or #workspace:GetPartBoundsInRadius(o, c[2] * K * 0.9, lvE) > 0 then return nil end end
	for _, o in ipairs(outros(self)) do if o.leve ~= true and math.abs(q.Y - o[1].Y) < 14 then for _, c in ipairs(self.circ) do if ((q + d * c[1] - o[1]) * XZ).Magnitude < c[2] + o[2] - 0.6 then return nil end end end end
	return q
end
function M:escapa()                                                          -- procura em volta uma posicao em que o corpo inteiro cabe, da para andar alguns passos e de la o caminho segue livre
	local K, t = self.k, os.clock(); local vezes = t - (self.tEscapa or -99) < 40 and (self.nEscapa or 0) + 1 or 1; self.tEscapa, self.nEscapa = t, vezes; if vezes > 2 then self.preso = 9 end
	local alt = V(0, 5 * K, 0); local alvo = self.dest; local melhor, nota; for _, r in ipairs({ 2, 5, 9, 13, 18 }) do
		for i = 0, 11 do local a = i / 12 * 6.2832; local p = self.pos + V(math.cos(a), 0, math.sin(a)) * r * K; rPar.FilterDescendantsInstances = ignorar(); if not bate(self.pos + alt, p + alt, 1.4 * K) then
			for j = 0, 7 do local yw = self.yaw + j / 8 * 6.2832; local d = V(-math.sin(yw), 0, -math.cos(yw)); local dy = math.abs(dif(self.yaw, yw)); local n = r * 0.15 + dy * 1.2 + (vezes > 1 and math.random() * 3 or 0); if not nota or n < nota then local q = cabeAqui(self, p, d); local q2 = q and cabeAqui(self, p + d * 7 * K, d); if q2 then
				local v = alvo and (alvo - q2) * XZ; if v and v.Magnitude > 4 then rPar.FilterDescendantsInstances = ignorar(); if bate(q2 + alt, q2 + alt + v.Unit * math.min(v.Magnitude, 16 * K), 2.4 * K) then n += 6 end end; if not nota or n < nota then melhor, nota = { p1 = q, p2 = q2, yaw = yw }, n end end end end end end
		if melhor and nota < 6 then break end end
	if not melhor then self.preso = 9 return end
	local dy = dif(self.yaw, melhor.yaw); local v = (melhor.p1 - self.pos) * XZ; local dur = math.max(0.9, v.Magnitude / (4.5 * K), math.abs(dy) / 1.1); self.livra = { p0 = self.pos, p1 = melhor.p1, p2 = melhor.p2, y0 = self.yaw, dy = dy, t = 0, dur = dur, v = (v:Dot(self:frente()) < 0 and -1 or 1) * math.max(1.5, v.Magnitude / dur) }
end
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
	local q = self.cauda; if q then q.t += dt; if q.ao and q.t >= q.tAo then local fn = q.ao; q.ao = nil; fn() end; if q.t >= q.dur and self.cauda == q then self.cauda = nil; if q.f then q.f:Stop(0.3) end; if q.fim then q.fim() end end end
	local a = self.acao; if a then
		a.t += dt; if a.ao and a.t >= math.min(a.tAo, a.dur - 0.05) then local fn = a.ao; a.ao = nil; fn() end
		if a.t >= a.dur - 0.05 then if self.acao == a then self.acao = nil; if a.f then a.f:Stop(0.3) end; if a.fim then a.fim() end end end
	end
	if not self.jaAndou then self.jaAndou = true; tFora = 0 end      -- primeiro passo: refaz a lista do que os raios ignoram (senao ele sobe no proprio corpo)
	if self.enterrado and not self.morto then local q = self.cama; if q then local u = 1 - math.exp(-7 * dt); self.pos = V(self.pos.X, self.pos.Y + (q.y - self.pos.Y) * u, self.pos.Z); self.norm = self.norm:Lerp(q.n, u).Unit; self:poe(); if math.abs(q.y - self.pos.Y) < 0.03 and (self.norm - q.n).Magnitude < 0.004 then self.cama = nil end end return end      -- enterrado: deita acompanhando a duna, para nenhuma pata ficar de fora
	if self.morto then return end; local p0, K = self.pos, self.k; self.boia = (self.fundoAtual or 0) > (self.boia and 1 or C.aguaMax + 1.6) * K or nil
	local trava = self.acao and self.acao.trava; local quer, vq = nil, 0
	if self.dest and not trava then
		local d = (self.dest - self.pos) * XZ; if d.Magnitude > 1 then quer = math.atan2(-d.X, -d.Z) + (self.direto and 0 or self:rumo(d.Unit, math.min(math.clamp(self.vel * 0.7 + 6, 8, 24), d.Magnitude + 1))); vq = self.alvoVel * (self.fatorVel or 1) * (self.animo or 1); local e = math.abs(dif(self.yaw, quer)); vq *= e > 1.9 and 0.2 or e > 1.1 and 0.5 or e > 0.6 and 0.8 or 1 end
	elseif self.olha and not (trava and not self.acao.vira) then local d = (self.olha - self.pos) * XZ; if d.Magnitude > 1 then quer = math.atan2(-d.X, -d.Z) end end
	-- 28/12: encaixado de verdade, nem a frente nem a re passam: escorrega para o lugar livre mais perto (sem atravessar tronco). Mais de duas vezes seguidas: quem manda desiste do caminho
	local lz = self.livra; if lz then
		lz.t += dt; local q = math.min(1, lz.t / lz.dur); local e = q * q * (3 - 2 * q); local p = lz.p0:Lerp(lz.p1, e); local y = M.chao(p, 5, 13); self.pos = V(p.X, y and self.pos.Y + (y - self.pos.Y) * math.min(1, 12 * dt) or p.Y, p.Z); self.yaw = lz.y0 + lz.dy * e; self.vel, self.w, self.assentou = lz.v, 0, nil; if q >= 1 and lz.p2 and not trava then self.livra = { p0 = lz.p1, p1 = lz.p2, y0 = self.yaw, dy = 0, t = 0, dur = 1.5, v = 4.7 * K } elseif q >= 1 or trava then self.livra, self.marco, self.vel, self.tRe = nil, nil, 0, 0 end
		local f, n = self:frente(), self.norm; local rt = f:Cross(n).Unit; self.raiz.CFrame = CFrame.fromMatrix(self.pos, rt, n, rt:Cross(n).Unit); self:marcha(K) return
	end
	if self.dest and not trava and not self.direto and not self.salto and not self.nadando and ((self.dest - self.pos) * XZ).Magnitude > 3 then local mk = self.marco
		if not mk or ((self.pos - mk.p) * XZ).Magnitude > 3 * math.max(K, 0.6) then self.marco = { p = self.pos, t = 0, bateu = 0 } else mk.t += dt; if mk.t > 5 then if mk.bateu > 1.2 then self:escapa() end; self.marco = nil end end
	else self.marco = nil end
	-- encaixado entre troncos: da uns passos para tras e tenta de novo
	self.tRe = (self.tRe or 0) - dt; if self.preso > 1.2 and self.tRe < -1.5 and self.dest and not trava and not self.direto then self.tRe = 1.6; self.preso = 0; self.lado = -self.lado; self.tDesvio = 0 end
	local re = self.tRe > 0 and self.dest and not trava and not self.direto; if re then vq = -3.2 end
	local z0 = self.roda; if z0 and not trava then local d = (z0.p - self.pos) * XZ; vq = math.clamp((d.Magnitude - z0.raio) * 1.6, -C.velTras * K, C.andar * 1.3) end
	local gz = self.guia; if gz and not trava then vq = gz[1] * (self.fatorVel or 1) end; local lq = not trava and (z0 and z0.lado * z0.vel or gz and gz[2]) or 0; lq *= self.fatorVel or 1; self.lat = (self.lat or 0) + math.clamp(lq - (self.lat or 0), -26 * dt, 26 * dt); if lq == 0 and math.abs(self.lat) < 0.05 then self.lat = 0 end
	local rc = self.recua; if rc and not trava then quer = nil; vq = -4.8 * math.max(K, 0.5); rc.t = (rc.t or 0) + dt; rc.resta += math.min(self.vel, 0) * dt; if rc.resta <= 0 or rc.t > 11 then self.recua = nil end end      -- sai da beira da agua de costas, reto, para nao varrer quem bebe ao lado
	self.vel += math.clamp(vq - self.vel, -(self.freia or C.freia) * dt, C.acel * (self.impulso or 1) * dt); if math.abs(self.vel) < 0.05 and vq == 0 then self.vel = 0 end
	local av = math.abs(self.vel); local wmax = self.giroFixo or math.rad(av < 0.8 and C.giroParado or av < 9 * K and C.giroAnda or av < 19 * K and C.giroTrota or C.giroCorre) * (self.giro or 1) * (K < 0.7 and 1.6 or 1); local e = quer and dif(self.yaw, quer) or 0; local wq = math.abs(e) < 0.03 and 0 or math.clamp(e * 2.6, -wmax, wmax); self.w += math.clamp(wq - self.w, -5.4 * dt, 5.4 * dt); if not quer then self.w *= math.max(0, 1 - 8 * dt); if math.abs(self.w) < 0.004 then self.w = 0 end end
	self.tOut = (self.tOut or 0) - dt; if self.tOut <= 0 then self.tOut = self.vel == 0 and 0.2 or 0.1; self.viz = outros(self) end
	local L = self.circ; local yaw = self.yaw + self.w * dt; local dir = V(-math.sin(yaw), 0, -math.cos(yaw))
	if self.w ~= 0 and #self.viz > 0 then local d1 = invade(self.viz, L, self.pos, dir); if d1 > 0.2 and d1 > invade(self.viz, L, self.pos, self:frente()) then yaw = self.yaw + self.w * dt * 0.28; dir = V(-math.sin(yaw), 0, -math.cos(yaw)) end end      -- a cabeca ou a garupa iria varrer o vizinho: gira devagar enquanto se afasta
	local novo = self.pos + (dir * self.vel + V(-dir.Z, 0, dir.X) * self.lat) * dt; local parou = false
	-- nao sobe em ninguem: afasta os circulos
	for _, o in ipairs(self.viz) do if o.leve or o.jog then novo = firme(self, o, novo, dir, L) continue end; local mp, pen; if math.abs(novo.Y - o[1].Y) < 14 then for _, c in ipairs(L) do local v = (novo + dir * c[1] - o[1]) * XZ; local p = c[2] + o[2] + 0.25 - v.Magnitude; if p > 0 and (not pen or p > pen) then local ad = v:Dot(dir); if c[1] > 4 * K and ad > 0 then v -= dir * ad * 2 end; pen, mp = p, v end end end      -- da metade da frente ele sempre recua: nunca empurra a pessoa adiante
		if pen then novo += (mp.Magnitude > 0.05 and mp.Unit or V(dir.Z, 0, -dir.X)) * math.min(pen, (math.max(self.vel, 0) + 5 + pen * 4) * dt) end end
	local mexe = (novo - self.pos).Magnitude > 0.002 or math.abs(yaw - self.yaw) > 1e-4
	if not mexe and self.assentou and not self:na() then self:marcha(K) return end      -- parado e ja assentado: nada a medir (a manada pastando quase nao pesa)
	-- nao atravessa nada solido: peito, cabeca e quadril
	rPar.FilterDescendantsInstances = ignorar(); local solta = self:escala(); if solta then semTerra() end; local d0 = self:frente()
	if mexe then
		local alt = math.max(0, 2.2 - 1.6 * K)      -- corpo pequeno: sobe um pouco as esferas para nao raspar em degrau baixo
		local up = self.norm; local function deita(v) return (v - up * v:Dot(up)).Unit end; local e0, e1 = deita(d0), deita(dir); local l0, l9 = deita(V(-d0.Z, 0, d0.X)), deita(V(-dir.Z, 0, dir.X))      -- as esferas acompanham a inclinacao do corpo: em duna ingreme elas nao entram na areia
		for _, c in ipairs(ESFERAS) do local f1, y1, l1 = c[1] * K, c[3] * K + alt, c[4] * K; local h = bate(self.pos + e0 * f1 + l0 * l1 + up * y1, novo + e1 * f1 + l9 * l1 + up * y1, c[2] * K, solta)
			if h then parou = true; if self.marco then self.marco.bateu += dt end; local n = h.Normal * XZ; if c[1] > 0 and n.Magnitude > 0.1 then n = n.Unit; local mv = (novo - self.pos) * XZ; novo = self.pos + mv - n * math.min(0, mv:Dot(n)) elseif c[1] < 0 and self.vel > 0 and not bate(self.pos + e0 * 11.6 * K + up * (3.9 * K + alt), self.pos + e0 * (11.9 * K + self.vel * dt) + up * (3.9 * K + alt), 3.1 * K) then novo = self.pos + d0 * self.vel * dt; parou = self.vel < 0.8 else novo = self.pos end; local gira = c[1] > 0 and self.w ~= 0; if gira then for _, c in ipairs(ESFERAS) do local f1, y1, l1 = c[1] * K, c[3] * K + alt, c[4] * K; local h = bate(self.pos + e0 * f1 + l0 * l1 + up * y1, novo + e1 * f1 + l9 * l1 + up * y1, c[2] * K, solta); if h then gira = false break end end end; if not gira then yaw = self.yaw; dir = d0; self.w = 0 end; break end end      -- o quadril encostou: segue reto ate ele passar, sem girar
	end
	local FF, FT = 7, -6; local lt = V(-dir.Z, 0, dir.X); local nm = self.norm; local function cai(v) return V(0, math.clamp(-(nm.X * v.X + nm.Z * v.Z) / math.max(nm.Y, 0.5), -5, 5), 0) end; local pF, pT, pE, pD = dir * FF * K, dir * FT * K, lt * 5.5 * K, -lt * 5.5 * K      -- procura o chao na altura da ladeira em que ele esta
	local yF, yT = self:nivel(novo + pF + cai(pF), solta and 14 or self:na() and 8 or 5, 13), self:nivel(novo + pT + cai(pT), solta and 9 or 5, 13); local yE, yD = self:nivel(novo + pE + cai(pE), 5, 12), self:nivel(novo + pD + cai(pD), 5, 12); local ym = yF and yT and yT + (yF - yT) * (-FT / (FF - FT))
	local sobeAgua = ym and self:na() and ym > self.pos.Y and M.fundo(self.pos, self.pos.Y) > CALADO * K      -- esta no fundo: sobe ate boiar
	local fr6 = ym and not self:na() and M.fundo(novo + dir * (self.vel < 0 and -11 or 8) * K, self.vel < 0 and yT or yF) or 0      -- profundidade adiante: sem motivo, nunca segue para o fundo
	if ym and (sobeAgua or math.abs(ym - self.pos.Y) < C.degrau + (self:na() and 2 or 0)) and (self:na() or av < 0.1 or fr6 <= C.aguaMax * K + 0.6 or fr6 <= (self.fundoAtual or 0) + 0.1) and (self.lat == 0 or M.fundo(novo, ym) <= math.max(C.aguaMax * K + 0.6, (self.fundoAtual or 0) + 0.1)) then
		local _, fd = self:nivel(novo, 5, 14); self.fundoAtual = self:na() and fd or M.fundo(novo, ym); self.nadando = self:na() and fd > (CALADO - 1.2) * K or nil; if self.nadando ~= self.nadDito then self.nadDito = self.nadando; self.m:SetAttribute("Nadando", self.nadando) end; local fr = (dir * (FF - FT) * K + V(0, math.clamp(yF - yT, -6 * K, 6 * K), 0)).Unit; local ld = lt * 11 * K + V(0, yE and yD and math.clamp(yE - yD, -4 * K, 4 * K) or 0, 0); local n = ld:Cross(fr); n = n.Y < 0 and -n or n
		self.norm = self.norm:Lerp(n.Unit, math.min(1, 6 * dt)).Unit; self.assentou = not mexe and (self.norm - n.Unit).Magnitude < 0.004 and math.abs(ym - self.pos.Y) < 0.02; self.pos = V(novo.X, self.pos.Y + (sobeAgua and math.min(ym - self.pos.Y, 9 * dt) or (ym - self.pos.Y) * math.min(1, 12 * dt)), novo.Z); self.yaw = yaw; self.semChao = 0
	else
		self.yaw = yaw; self.vel *= math.max(0, 1 - 6 * dt); self.lat *= math.max(0, 1 - 9 * dt); parou = true; self.semChao = (self.semChao or 0) + dt
		if self.semChao > 1.5 then self.semChao = 0; local y = M.chao(self.pos, 14, 40); if y and math.abs(y - self.pos.Y) > 0.5 then self.pos = V(self.pos.X, y, self.pos.Z) end end      -- perdeu o chao: assenta de novo
	end
	if self.dest and self.vel > 2 and ((self.pos - p0) * XZ).Magnitude < self.vel * dt * 0.3 then parou = true end      -- empurrado de volta por um circulo (ninho, animal): tambem conta como preso
	self.preso = parou and (self.dest or self.roda) and self.preso + dt or math.max(0, self.preso - dt * 2)
	if self.vel > 4 then local real = ((self.pos - p0) * XZ).Magnitude / math.max(dt, 1e-3); if real < self.vel * 0.55 then self.vel = math.max(real, 2, self.vel - 45 * dt) end end      -- encostou em algo: perde a velocidade (nao galopa no mesmo lugar)
	local f = self:frente(); local n = self.norm; local rt = f:Cross(n).Unit; self.raiz.CFrame = CFrame.fromMatrix(self.pos, rt, n, rt:Cross(n).Unit)
	self:marcha(K); if self.cadaPasso then self.cadaPasso(dt) end
end
function M:marcha(K)                                                         -- movimento da vez. As patas sao curtas e muitas: o passo acelera junto com a velocidade
	if self.postura then return end; local v, av, l = self.vel, math.abs(self.vel), self.lat or 0; local lim = K < 0.95 and 1 / math.sqrt(K) or 1; local corre = self.passada == "c"
	if math.abs(l) > 0.6 and math.abs(l) > av * 0.8 then self.passada = nil; self:locomover(l > 0 and "AndarDeLadoD" or "AndarDeLadoE", math.clamp(math.abs(l) / (C.velLado * K), 0.4, 1.5 * lim), 0.25) return end
	if v < -0.3 then self.passada = nil; self:locomover("AndarTras", math.clamp(av / (C.velTras * K), 0.4, 1.4 * lim), 0.25) return end
	if av > 0.3 and (self.fundoAtual or 0) > 1.1 * K and av < 12 * K then self.passada = nil; self:locomover("Vadear", math.clamp(av / (C.velVadeia * K), 0.5, 1.7 * lim), 0.35) return end
	if av > (corre and 11.6 or 13) * K then self.passada = "c"; self:locomover("Corrida", math.clamp(av / (C.velCorre * K), 0.6, 1.35 * lim), 0.25)
	elseif av > 0.3 then self.passada = "a"; self:locomover("Andar", math.clamp(av / (C.velAnda * K), 0.35, 1.6 * lim), 0.3)
	elseif math.abs(self.w) > 0.12 then self.passada = nil; self:locomover(self.w > 0 and "VirarE" or "VirarD", math.clamp(math.abs(self.w) / math.rad(50), 0.5, 1.6), 0.25)
	else self.passada = nil; self:locomover(self.calmo or "Repouso", 1, 0.5) end
end

-- ------------------------------------------------------------------ areia
local MOLE = { [Enum.Material.Sand] = true, [Enum.Material.Ground] = true, [Enum.Material.Mud] = true }
local rTer = RaycastParams.new(); rTer.FilterType = Enum.RaycastFilterType.Include; rTer.FilterDescendantsInstances = { workspace.Terrain }; rTer.IgnoreWater = false
function M.solo(p) local h = workspace:Raycast(p + V(0, 4, 0), V(0, -12, 0), rTer); return h and h.Material, h and h.Normal.Y or 0 end
local PEGADA = { { 0, 0 }, { 6, 0 }, { 12, 5 }, { 12, -5 }, { 5, 8.5 }, { 5, -8.5 }, { -1, 9.5 }, { -1, -9.5 }, { -8, 8 }, { -8, -8 }, { -12, 0 } }      -- {frente, lado}: pincas, patas e cauda
function M.leito(p, f, k)                                                    -- a duna embaixo do corpo inteiro: altura no centro, inclinacao e quanto a areia falta no ponto mais fundo
	f = (f * XZ).Unit; local lt = V(-f.Z, 0, f.X); local Y, sy, sf = {}, 0, 0; for i, o in ipairs(PEGADA) do local h = workspace:Raycast(p + (f * o[1] + lt * o[2]) * k + V(0, 9 * k + 2, 0), V(0, -22 * k - 6, 0), rTer); if not h or h.Material == Enum.Material.Water then return nil end; Y[i] = h.Position.Y; sy += Y[i]; sf += o[1] * k end
	local n = #PEGADA; local my, mf = sy / n, sf / n; local a, b, c, d = 0, 0, 0, 0; for i, o in ipairs(PEGADA) do local x, s = o[1] * k - mf, o[2] * k; a += x * (Y[i] - my); b += x * x; c += s * (Y[i] - my); d += s * s end
	local df, ds = a / b, c / d; local y0 = my - df * mf; local sobra = 0; for i, o in ipairs(PEGADA) do sobra = math.max(sobra, y0 + df * o[1] * k + ds * o[2] * k - Y[i]) end
	local nn = (lt + V(0, ds, 0)):Cross(f + V(0, df, 0)); nn = nn.Y < 0 and -nn or nn; return { y = y0 - math.max(0, sobra - 0.3 * k), n = nn.Unit, sobra = sobra }
end
function M:poe() local f, n = self:frente(), self.norm; local rt = f:Cross(n).Unit; self.raiz.CFrame = CFrame.fromMatrix(self.pos, rt, n, rt:Cross(n).Unit) end
function M:deitar(ja) self.cama = M.leito(self.pos, self:frente(), self.k); local q = self.cama; if ja and q then self.pos = V(self.pos.X, q.y, self.pos.Z); self.norm = q.n; self.cama = nil; self:poe() end end
function M.areia(p, f, k)                                                    -- areia ou terra, quase plano, sem laje nem ponte entre ele e o chao
	local lt = V(-f.Z, 0, f.X); local n = 0; for i, o in ipairs({ V(), f * 8, f * -6, lt * 6, lt * -6 }) do local mt, ny = M.solo(p + o * k); if mt and MOLE[mt] and ny > 0.72 then n += 1 elseif i == 1 then return false end end
	local _, _, x = M.chao(p, 5, 8); if n < 4 or x ~= workspace.Terrain then return false end; local q = M.leito(p, f, k); return q ~= nil and q.n.Y > 0.8 and q.sobra <= 1.5 * k      -- duna torta demais deixaria patas e cauda para fora
end
function M:podeCavar() return (self.fundoAtual or 0) <= 0.4 and M.areia(self.pos, self:frente(), self.k) end
require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).envolver(M)      -- 29/12: preso por outro animal nao sai do lugar
return M
