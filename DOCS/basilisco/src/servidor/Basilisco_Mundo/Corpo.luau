-- Basilisco_Mundo/Corpo (26/12): o corpo do Basilisco. Anda sobre o chao (4 raios), vira como bicho comprido, nao entra em agua funda, nao atravessa nada
-- (arvore, pedra, objeto, animal, jogador) e escolhe o clipe pela velocidade. O raiz fica ancorado; o resto e soldado nele.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local V = Vector3.new; local XZ = V(1, 0, 1)
local C = require(script.Parent.Config); local Obst = require(game:GetService("ServerScriptService"):WaitForChild("Obstaculos_Mapa")); local M = {}; M.__index = M
-- circulos do corpo do adulto: {para a frente do raiz, raio}
local CIRC = { { 11.6, 1.5 }, { 8.4, 2.1 }, { 5, 3.1 }, { 1.4, 2.7 }, { -2.2, 2.8 }, { -5, 2.9 }, { -9, 1.6 }, { -13, 1.0 }, { -17.5, 0.5 } }
M.CIRC = CIRC
-- enrolado (Espiral Defensiva): {para a frente, raio, para a direita}
local ANEL = { { 6.9, 1.6, 2.5 }, { 3.2, 2.8, 3.5 }, { 0.3, 2.9, 4.5 }, { -2.3, 2.7, 3.5 }, { -3, 2.6, 1.6 }, { 0.6, 1.5, -1.5 }, { 4.2, 1.2, -0.9 }, { 6.3, 0.8, 3.6 }, { 5.8, 1.0, 5 } }
M.ANEL = ANEL
local proprios = setmetatable({}, { __mode = "k" })                        -- todos os basiliscos: nunca sao chao uns dos outros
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
function M.lama(p) rAgua.FilterDescendantsInstances = { workspace.Terrain }; local r = workspace:Raycast(p + V(0, 5, 0), V(0, -9, 0), rAgua); return r ~= nil and (r.Material == Enum.Material.Mud or r.Material == Enum.Material.Water) end
function M.chao(p, sobe, desce) rChao.FilterDescendantsInstances = ignorar(); local r = workspace:Raycast(p + V(0, sobe or 5, 0), V(0, -((sobe or 5) + (desce or 16)), 0), rChao); return r and r.Position.Y, r and r.Normal, r and r.Instance end
function M.fundo(p, yc) local r = workspace:Raycast(V(p.X, yc + 40, p.Z), V(0, -80, 0), rAgua); return r and r.Material == Enum.Material.Water and r.Position.Y - yc or 0 end      -- profundidade da agua sobre o chao yc
-- nadando (so quando roubaram o ovo): o nivel dos pes e o fundo, ou a superficie menos o calado, o que for mais alto
local CALADO = 4.5; M.CALADO = CALADO
-- tamanho (27/12): o do jogador cresce de 0,2 a 1,07; o selvagem e sempre 1. Todas as medidas do corpo acompanham self.k
local function vezes(L, k) local r = {}; for i, c in ipairs(L) do r[i] = { c[1] * k, c[2] * k, c[3] and c[3] * k } end return r end
function M:tamanho(k) self.k = k; self.circ, self.roda = vezes(CIRC, k), vezes(ANEL, k); for i = 1, 9 do local p = self.m:FindFirstChild("Corpo" .. i); local w = p and p:FindFirstChildOfClass("Weld"); if w and not self.anel then w:SetAttribute("Reto", nil) end end end
function M:na() return self.nada or self.boia end      -- boia: caiu no fundo sem querer; nada ate sair
function M:nivel(p, sobe, desce)
	if self:na() and not C.mar then local r = workspace:Raycast(p + V(0, 40, 0), V(0, -80, 0), rAgua); if r and r.Material == Enum.Material.Water and math.abs(r.Position.Y - p.Y) < 16 then local y = M.chao(p, sobe, 60); local f = y and r.Position.Y - y or 60; if f > CALADO * self.k then return r.Position.Y - CALADO * self.k, f end end end      -- 29/12: agua muito funda (sem chao ao alcance): apoia na superficie e nao trava na beira
	local y = M.chao(p, sobe, self:na() and 60 or desce); if not y then return nil, 0 end; local f = M.fundo(p, y); local cal = CALADO * self.k; if self:na() and f > cal then return y + f - cal, f end return y, f end
function M.livreEm(p) local y = M.chao(p, 12, 40); return y and M.fundo(p, y) <= C.aguaMax and y, y end
local function dif(a, b) local d = (b - a) % (2 * math.pi); return d > math.pi and d - 2 * math.pi or d end; M.dif = dif

function M.novo(m, mods)
	proprios[m] = true; local r = m.PrimaryPart; local s = setmetatable({ m = m, raiz = r, vel = 0, w = 0, pos = r.Position, yaw = 0, norm = V(0, 1, 0), alvoVel = 0, alvoYaw = nil, faixas = {}, loco = nil, acao = nil, lado = 1, tDesvio = 0, desvio = 0, preso = 0, mods = mods }, M)
	local l = r.CFrame.LookVector; s.yaw = math.atan2(-l.X, -l.Z); s.anim = m:FindFirstChildWhichIsA("Animator", true); s:tamanho(1); return s
end
function M:faixa(nome)
	local f = self.faixas[nome]; if f then return f end; local a = self.mods.clipes[nome]; if not a or a.vazio or not self.anim then return nil end
	f = self.anim:LoadAnimation(a.obj); f.Looped = a.loop; f.Priority = a.loop and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action; if a.cabeca then f.Priority = Enum.AnimationPriority.Action2 end; self.faixas[nome] = f; return f
end
function M:locomover(nome, k, mistura)                                       -- clipe em laco da vez
	local f = self:faixa(nome); if not f then return end
	if self.loco ~= nome then if self.loco and self.faixas[self.loco] then self.faixas[self.loco]:Stop(mistura or 0.3) end; self.loco = nome; f:Play(mistura or 0.3, 1, k or 1) end
	if k and math.abs(f.Speed - k) > 0.03 then f:AdjustSpeed(k) end
end
-- acao unica (morder, avisar, morrer...). op: vel, trava (nao anda), ao = {t = funcao}, fim
function M:agir(nome, op)
	op = op or {}; local f = self:faixa(nome); local a = self.mods.clipes[nome]; if not a then return 0 end; if self.acao and self.acao.f and not op.junto then self.acao.f:Stop(0.12) end
	local k = op.vel or 1; if f then f:Play(op.mistura or 0.1, 1, k) end
	self.acao = { nome = nome, f = f, t = 0, dur = a.dur / k, trava = op.trava, ao = op.ao, tAo = op.tAo and op.tAo / k, fim = op.fim }; return a.dur / k
end
function M:livre() return self.acao == nil end
-- caixas invisiveis de colisao (Corpo1..9 no modelo): seguem o corpo reto ou o anel
function M:enrolar(sim)
	self.anel = sim or nil; for i = 1, 9 do local p = self.m:FindFirstChild("Corpo" .. i); local w = p and p:FindFirstChildOfClass("Weld"); if w then if not w:GetAttribute("Reto") then w:SetAttribute("Reto", w.C0) end; local a = sim and self.roda[math.min(i, #ANEL)]; local c0 = w:GetAttribute("Reto"); w.C0 = a and CFrame.new(a[3] or 0, math.max(1.2 * self.k, a[2] * 0.9), -a[1]) or c0 end end
end
function M:perto(p, r) local d = self:frente(); local lt = V(-d.Z, 0, d.X); for _, c in ipairs(self.anel and self.roda or self.circ) do if ((self.pos + d * c[1] + lt * (c[3] or 0) - p) * XZ).Magnitude - c[2] < r then return true end end return false end
function M:largar() if self.acao then if self.acao.f then self.acao.f:Stop(0.2) end; self.acao = nil end end
function M:frente() return V(-math.sin(self.yaw), 0, -math.cos(self.yaw)) end
function M:boca() return self.pos + self:frente() * 11.8 * self.k + V(0, 3.4 * self.k, 0) end
function M:lugar(f, lado) local d = self:frente(); return self.pos + (d * f + V(-d.Z, 0, d.X) * (lado or 0)) * self.k end
-- vontade: destino (Vector3) ou nada; vel; olhar = ponto para onde virar parado
function M:ir(p, vel, modo) self.dest = p; self.alvoVel = vel or 0; self.modo = modo; self.olha = nil end
function M:parar(olha) self.dest = nil; self.alvoVel = 0; self.olha = olha; self.modo = nil end

local function outros(s)                                                    -- circulos de quem esta perto
	local L = {}; local p = s.pos
	for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; local h = ch and ch:FindFirstChild("HumanoidRootPart"); if h and ch ~= s.carona and (h.Position - p).Magnitude < 26 then table.insert(L, { h.Position, 1.3, leve = true }) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do
		if m ~= s.m and m:IsDescendantOf(workspace) and not m:GetAttribute("Incapacitado") and not m:GetAttribute("CarregadoPor") then
			local cf = m:GetPivot(); if (cf.Position - p).Magnitude < 44 then
				local e = m:GetExtentsSize(); local c, l = math.max(e.X, e.Z), math.min(e.X, e.Z); local lk = cf.LookVector * XZ; lk = lk.Magnitude > 0.05 and lk.Unit or V(0, 0, 1); local n = math.max(1, math.ceil(c / l)); local rr = math.min(l / 2, 3.4)
				for i = 0, n - 1 do table.insert(L, { cf.Position + lk * (n == 1 and 0 or (i / (n - 1) - 0.5) * (c - l)), rr, jog = m:GetAttribute("CavaleiroUserId") ~= nil }) end
			end
		end
	end
	for _, n in ipairs(CS:GetTagged("NinhoBasilisco")) do local q = n.PrimaryPart and n.PrimaryPart.Position; if q and (q - p).Magnitude < 50 then table.insert(L, { q, n:GetAttribute("Raio") or 9, cab = s.bravo and 4.5 or nil }) end end      -- briga: so a cabeca passa por cima da beira
	return L
end
local rSem = RaycastParams.new(); rSem.FilterType = Enum.RaycastFilterType.Exclude; rSem.RespectCanCollide = true; rSem.IgnoreWater = true
-- sai da agua (ou caca o ovo): barranco de terra nao conta como parede; arvore, pedra e construcao continuam contando
function M:escala() if not self:na() then return false end; if (self.fundoAtual or 0) > 0.6 then self.tMolhado = os.clock() end; return self.caca == true or os.clock() - (self.tMolhado or 0) < 2.5 end
local function semTerra() local L = table.clone(ignorar()); table.insert(L, workspace.Terrain); rSem.FilterDescendantsInstances = L end
local function bate(a, b, r, solta)                                          -- esfera de a ate b encosta em algo solido?
	local d = b - a; if d.Magnitude < 1e-3 then return nil end; local h = workspace:Spherecast(a, r, d, solta and rSem or rPar); if h and h.Instance ~= workspace.Terrain then return h end; if h and h.Normal.Y < 0.45 then return h end; return Obst.varre(a, b, r)
end
function M:rumo(dir, alcance)                                                -- desvia: devolve o angulo livre mais perto do desejado
	if os.clock() < self.tDesvio then return self.desvio end
	self.tDesvio = os.clock() + 0.16; rPar.FilterDescendantsInstances = ignorar(); local solta = self:escala(); if solta then semTerra() end; local base = math.atan2(-dir.X, -dir.Z); local K = self.k; local o = self.pos + self:frente() * 5 * K + V(0, math.max(1.3, 4.6 * K), 0); local y0 = self.pos.Y
	local melhor
	for _, g in ipairs({ 0, 22, 45, 70, 100, 135 }) do for _, s in ipairs(g == 0 and { 1 } or { self.lado, -self.lado }) do
		local y = base + math.rad(g * s); local d = V(-math.sin(y), 0, -math.cos(y)); local ok = not bate(o, o + d * alcance, 2.5 * K, solta)
		if ok then for _, k in ipairs({ 0.45, 1 }) do local q = self.pos + d * (6 * K + alcance * k); local yc, fu = self:nivel(q, 9, 14); if not yc or math.abs(yc - y0) > C.degrau + (solta and 8 or self:na() and 3 or 0) + 5 * k or not self:na() and fu > C.aguaMax * K then ok = false; break end end end
		if ok then melhor = math.rad(g * s); if g > 0 then self.lado = s end; break end
	end; if melhor then break end end
	self.cercado = melhor == nil; self.desvio = melhor or math.rad(150 * self.lado); return self.desvio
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
	local a = self.acao; if a then
		a.t += dt; if a.ao and a.t >= a.tAo then local fn = a.ao; a.ao = nil; fn() end
		if a.t >= a.dur - 0.05 then if self.acao == a then self.acao = nil; if a.f then a.f:Stop(0.22) end; if a.fim then a.fim() end end end
	end
	if not self.jaAndou then self.jaAndou = true; tFora = 0 end      -- primeiro passo: refaz a lista do que os raios ignoram (senao ele sobe no proprio corpo)
	if self.morto then return end; local p0, K = self.pos, self.k; self.boia = (self.fundoAtual or 0) > (self.boia and 1 or C.aguaMax + 1.6) * K or nil
	local trava = self.acao and self.acao.trava; local quer, vq = nil, 0
	if self.dest and not trava then
		local d = (self.dest - self.pos) * XZ; if d.Magnitude > 1 then quer = math.atan2(-d.X, -d.Z) + (self.direto and 0 or self:rumo(d.Unit, math.min(math.clamp(self.vel * 0.55 + 5, 6, 17), d.Magnitude + 1))); vq = self.alvoVel * (self.fatorVel or 1); local e = math.abs(dif(self.yaw, quer)); vq *= e > 1.9 and 0.12 or e > 1.1 and 0.4 or e > 0.6 and 0.72 or 1 end
	elseif self.olha and not (trava and not self.acao.vira) then local d = (self.olha - self.pos) * XZ; if d.Magnitude > 1 then quer = math.atan2(-d.X, -d.Z) end end
	-- encaixado (cabeca e cauda entre troncos): da uns passos para tras e tenta de novo
	self.tRe = (self.tRe or 0) - dt; if self.preso > 1.1 and self.tRe < -1.5 and self.dest and not trava and not self.direto then self.tRe = 1.5; self.preso = 0; self.lado = -self.lado; self.tDesvio = 0 end
	local re = self.tRe > 0 and self.dest and not trava; if re then vq = -4.2 end
	self.vel += math.clamp(vq - self.vel, -C.freia * dt, C.acel * dt); if math.abs(self.vel) < 0.05 and vq == 0 then self.vel = 0 end
	local wmax = math.rad(self.vel < 1 and C.giroParado or self.vel < 9 and C.giroAnda or C.giroCorre) * (self.giro or 1); local e = quer and dif(self.yaw, quer) or 0; local wq = math.abs(e) < 0.03 and 0 or math.clamp(e * 3.2, -wmax, wmax); self.w += math.clamp(wq - self.w, -5 * dt, 5 * dt); if not quer then self.w *= math.max(0, 1 - 8 * dt) end
	local L = self.anel and self.roda or self.circ; local yaw = self.yaw + self.w * dt; local dir = V(-math.sin(yaw), 0, -math.cos(yaw)); local novo = self.pos + dir * self.vel * dt
	-- nao sobe em ninguem: afasta os circulos
	self.tOut = (self.tOut or 0) - dt; if self.tOut <= 0 then self.tOut = 0.1; self.viz = outros(self) end
	for _, o in ipairs(self.viz) do if o.leve or o.jog then novo = firme(self, o, novo, dir, L) continue end; local mp, pen; for _, c in ipairs(L) do local v = (novo + dir * c[1] + V(-dir.Z, 0, dir.X) * (c[3] or 0) - o[1]) * XZ; local p = c[2] + (o.cab and c[1] > 8 * K and o.cab or o[2]) + 0.25 - v.Magnitude; if p > 0 and (not pen or p > pen) and math.abs(novo.Y - o[1].Y) < 12 then local av = v:Dot(dir); if c[1] > 4 * K and av > 0 then v -= dir * av * 2 end; pen, mp = p, v end end      -- da metade da frente ele sempre recua: nunca empurra a pessoa adiante
		if pen then novo += (mp.Magnitude > 0.05 and mp.Unit or V(dir.Z, 0, -dir.X)) * math.min(pen, math.max(7, self.vel * 1.05) * dt) end end
	-- nao atravessa nada solido: peito, cabeca, quadril e cauda
	rPar.FilterDescendantsInstances = ignorar(); local solta = self:escala(); if solta then semTerra() end; local d0 = self:frente(); local parou = false
	if (novo - self.pos).Magnitude > 0.002 or math.abs(yaw - self.yaw) > 1e-4 then
		local alt = math.max(0, 1.6 - 2.3 * K)      -- corpo pequeno: sobe um pouco as esferas para nao raspar em degrau baixo
		for _, c in ipairs({ { 5, 2.3, 4.6 }, { 11, 1.3, 5 }, { 0.01, 2.1, 4.4 }, { -5, 2.2, 4.4 }, { -13, 0.7, 3.6 } }) do local f1, y1 = c[1] * K, c[3] * K + alt; local h = bate(self.pos + d0 * f1 + V(0, y1, 0), novo + dir * f1 + V(0, y1, 0), c[2] * K, solta)
			if h then parou = true; local n = h.Normal * XZ; if c[1] > 0 and n.Magnitude > 0.1 then n = n.Unit; local mv = (novo - self.pos) * XZ; novo = self.pos + mv - n * math.min(0, mv:Dot(n)); elseif c[1] < 0 and self.vel > 0 and not bate(self.pos + d0 * 11 * K + V(0, 5 * K + alt, 0), self.pos + d0 * (11.3 * K + self.vel * dt) + V(0, 5 * K + alt, 0), 1.3 * K) then novo = self.pos + d0 * self.vel * dt; parou = self.vel < 0.8 else novo = self.pos end; local gira = c[1] > 0 and self.w ~= 0; if gira then for _, c in ipairs({ { 5, 2.3, 4.6 }, { 11, 1.3, 5 }, { 0.01, 2.1, 4.4 }, { -5, 2.2, 4.4 }, { -13, 0.7, 3.6 } }) do local f1, y1 = c[1] * K, c[3] * K + alt; local h = bate(self.pos + d0 * f1 + V(0, y1, 0), novo + dir * f1 + V(0, y1, 0), c[2] * K, solta); if h then gira = false break end end end; if not gira then yaw = self.yaw; dir = d0; self.w = 0 end; break end end      -- a cauda encostou: segue reto ate ela passar, sem girar
	end
	local yF, yT = self:nivel(novo + dir * 5 * K, solta and 14 or self:na() and 8 or 5, 12), self:nivel(novo - dir * 4.5 * K, solta and 9 or 5, 12); local lt = V(-dir.Z, 0, dir.X); local yE, yD = self:nivel(novo + lt * 2.8 * K, 5, 12), self:nivel(novo - lt * 2.8 * K, 5, 12)
	local sobeAgua = yF and yT and self:na() and (yF + yT) / 2 > self.pos.Y and M.fundo(self.pos, self.pos.Y) > CALADO * K      -- esta no fundo: sobe ate boiar
	local fr6 = yF and yT and not self:na() and M.fundo(novo + dir * (self.vel < 0 and -9 or 6) * K, self.vel < 0 and yT or yF) or 0      -- profundidade adiante: sem motivo, nunca segue para o fundo
	if yF and yT and (sobeAgua or math.abs((yF + yT) / 2 - self.pos.Y) < C.degrau + (self:na() and 2 or 0)) and (self:na() or math.abs(self.vel) < 0.1 or fr6 <= C.aguaMax * K + 0.6 or fr6 <= (self.fundoAtual or 0) + 0.1) then
		local y = (yF + yT) / 2; local _, fd = self:nivel(novo, 5, 14); self.fundoAtual = self:na() and fd or M.fundo(novo, y); self.nadando = self:na() and fd > (CALADO - 0.9) * K or nil; local fr = (dir * 9.5 * K + V(0, math.clamp(yF - yT, -5 * K, 5 * K), 0)).Unit; local ld = lt * 5.6 * K + V(0, yE and yD and math.clamp(yE - yD, -2.4 * K, 2.4 * K) or 0, 0); local n = ld:Cross(fr); n = n.Y < 0 and -n or n
		self.norm = self.norm:Lerp(n.Unit, math.min(1, 7 * dt)).Unit; novo = V(novo.X, self.pos.Y + (sobeAgua and math.min(y - self.pos.Y, 9 * dt) or (y - self.pos.Y) * math.min(1, 14 * dt)), novo.Z); self.pos = novo; self.yaw = yaw
	self.semChao = 0
	else
		self.yaw = yaw; self.vel *= math.max(0, 1 - 6 * dt); parou = true; self.semChao = (self.semChao or 0) + dt
		if self.semChao > 1.5 then self.semChao = 0; local y = M.chao(self.pos, 14, 40); if y and math.abs(y - self.pos.Y) > 0.5 then self.pos = V(self.pos.X, y, self.pos.Z) end end      -- perdeu o chao: assenta de novo
	end
	if self.dest and self.vel > 2 and ((self.pos - p0) * XZ).Magnitude < self.vel * dt * 0.3 then parou = true end      -- empurrado de volta por um circulo (ninho, animal): tambem conta como preso
	self.preso = parou and self.dest and self.preso + dt or math.max(0, self.preso - dt * 2)
	local f = self:frente(); local n = self.norm; local rt = f:Cross(n).Unit; self.raiz.CFrame = CFrame.fromMatrix(self.pos, rt, n, rt:Cross(n).Unit)
	-- clipe da vez
	if not self.postura then
		local v = self.vel; local lim = K < 0.95 and 1 / math.sqrt(K) or 1; if self.nadando then self:locomover("Nadar", math.clamp(math.abs(v) / (10 * K), 0.7, 2.2 * lim), 0.3) elseif self.modo == "espreita" and v > 0.3 then self:locomover("Espreita", math.clamp(v / (C.velEspreita * K), 0.5, 1.6 * lim))
		elseif v < -0.3 then self:locomover("Andar", math.clamp(v / (C.velAnda * K), -1.2 * lim, -0.4)) elseif v > 11 * K then self:locomover("Corrida", math.clamp(v / (C.velCorre * K), 0.6, 1.3 * lim), 0.25) elseif v > 0.5 then self:locomover("Andar", math.clamp(v / (C.velAnda * K), 0.45, 1.75 * lim))
		elseif math.abs(self.w) > 0.14 then self:locomover(self.w > 0 and "VirarE" or "VirarD", math.clamp(math.abs(self.w) / math.rad(31), 0.6, 1.7)) else self:locomover(self.calmo or "Repouso", 1, 0.45) end
	end
end
require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).envolver(M)      -- 29/12: preso por outro animal nao sai do lugar
return M
