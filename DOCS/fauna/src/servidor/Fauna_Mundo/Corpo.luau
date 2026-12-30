-- Fauna_Mundo/Corpo (27/12): o corpo de um animal da fauna. Anda no chao (acompanha a ladeira), voa, desvia de tudo (terreno, objetos, arvores, animais, pessoas),
-- nao entra em agua funda e escolhe o movimento pela velocidade. O raiz fica ancorado; a tela de cada jogador suaviza (Fauna_Cliente).
local Players, CS, SS, SSS = game:GetService("Players"), game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("ServerScriptService")
local V = Vector3.new; local XZ = V(1, 0, 1); local PI2 = 2 * math.pi
local Fichas = require(script.Parent.Fichas); local Obst = require(SSS:WaitForChild("Obstaculos_Mapa"))
local M = {}; M.__index = M

-- ------------------------------------------------------------------ mundo
local fora, tFora = {}, -9                                                -- o que nao e parede nem chao: pessoas e animais (o espaco deles e tratado a parte)
local function ignorar()
	if os.clock() - tFora > 0.8 then
		tFora = os.clock(); fora = {}; for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(fora, p.Character) end end
		for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(fora, x) end end
		for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if not m:GetAttribute("Fauna") then table.insert(fora, m) end end
	end; return fora
end
local rChao = RaycastParams.new(); rChao.FilterType = Enum.RaycastFilterType.Exclude; rChao.RespectCanCollide = true; rChao.IgnoreWater = true
local rAgua = RaycastParams.new(); rAgua.FilterType = Enum.RaycastFilterType.Include; rAgua.FilterDescendantsInstances = { workspace.Terrain }; rAgua.IgnoreWater = false
local AGUA = Enum.Material.Water
function M.chao(p, sobe, desce) rChao.FilterDescendantsInstances = ignorar(); local r = workspace:Raycast(p + V(0, sobe or 5, 0), V(0, -((sobe or 5) + (desce or 14)), 0), rChao); if r then return r.Position.Y, r.Normal, r.Instance end end
local rTerra = RaycastParams.new(); rTerra.FilterType = Enum.RaycastFilterType.Include; rTerra.FilterDescendantsInstances = { workspace.Terrain }; rTerra.IgnoreWater = true
function M.terra(p, sobe, desce) local r = workspace:Raycast(p + V(0, sobe or 5, 0), V(0, -((sobe or 5) + (desce or 14)), 0), rTerra); if r then return r.Position.Y, r.Normal, r.Instance end end      -- so o terreno: quem pousa em galho nao pode ter o tronco como chao
function M.fundo(p, y) local r = workspace:Raycast(V(p.X, y + 30, p.Z), V(0, -31, 0), rAgua); return r and r.Material == AGUA and r.Position.Y - y or 0 end
local function dif(a, b) local d = (b - a) % PI2; return d > math.pi and d - PI2 or d end; M.dif = dif
local function yawDe(d) return math.atan2(-d.X, -d.Z) end; M.yawDe = yawDe
local function dirDe(y) return V(-math.sin(y), 0, -math.cos(y)) end; M.dirDe = dirDe

-- ------------------------------------------------------------------ modelo: a malha do pacote (ou um bloco, so em teste)
local pacote = SS:WaitForChild("Fauna_Pacote", 5)
function M.tem(nome) return pacote ~= nil and pacote:FindFirstChild(nome) ~= nil end
local function malha(nome)
	local x = pacote and pacote:FindFirstChild(nome); if x then x = x:Clone(); x.Name = "Corpo_" .. nome; return x end
	local F = Fichas[nome]; local m = Instance.new("Model"); m.Name = "Corpo_" .. nome; local r = Instance.new("Part"); r.Name = "RootPart"; r.Size = V(0.2, 0.2, 0.2); r.Transparency = 1; r.Parent = m; m.PrimaryPart = r
	local p = Instance.new("Part"); p.Name = "Corpo"; p.Size = V(math.max(0.5, math.min(F.la, F.raio * 2.6)), math.max(0.4, F.al - F.barriga * 0.6), F.co); p.Color = Color3.fromRGB(150, 120, 90); p.CFrame = CFrame.new(0, F.al - p.Size.Y / 2, 0); p.Parent = m; local w = Instance.new("Weld"); w.Part0 = r; w.Part1 = p; w.C0 = p.CFrame; w.Parent = p; return m
end
function M.novo(nome, E, pos, yaw, clipes)
	local F = Fichas[nome]; local m = Instance.new("Model"); m.Name = E.nome; m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local r = Instance.new("Part"); r.Name = "Raiz"; r.Size = V(1, 1, 1); r.Transparency = 1; r.Anchored = true; r.CanCollide = false; r.CanTouch = false; r.CanQuery = false; r.CFrame = CFrame.new(pos) * CFrame.Angles(0, yaw or 0, 0); r.Parent = m; m.PrimaryPart = r      -- ja nasce no lugar: a malha e presa com tudo junto
	local s = setmetatable({ nome = nome, E = E, F = F, m = m, raiz = r, pos = pos, yaw = yaw, vis = 0, inc = 0, rola = 0, vel = 0, alvoVel = 0, norm = V(0, 1, 0), clipes = clipes, faixas = {}, dt = 0, tPilot = 0, alt = 0, voa = false, raio = math.max(0.6, math.min(F.la, F.co) * 0.42), esp = (math.min(F.la, F.co) + F.co) / 4 }, M)
	local c = Instance.new("Part"); c.Name = "Colisao"; c.Size = V(math.max(0.6, math.min(F.la, F.raio * 2.4)), not E.miudo and F.al > 2.9 and math.max(3.7, F.al * 0.9) or math.max(0.6, F.al * 0.72), math.max(0.8, F.meio * 2.5)); c.Transparency = 1; c.CanTouch = false; c.CanQuery = true; c.Massless = true; c.CanCollide = not E.soVoa      -- CanQuery: e por aqui que o lobo enxerga a caca
	local w = Instance.new("Weld"); w.Part0 = r; w.Part1 = c; w.C0 = CFrame.new(0, c.Size.Y / 2 + 0.05, -F.cz * 0.5); w.Parent = c; c.Parent = m; s.col = c
	s:vestir(nome); if M.tem(nome .. "_bola") then s:criarBola() end; s:por(); return s
end
function M:vestir(nome)                                                     -- troca a malha (pousado <-> voando)
	if self.pele and self.usa == nome then return end; if self.pele then self.pele:Destroy() end; table.clear(self.faixas); self.loco = nil; self.acao = nil
	local x = malha(nome); local rp = x.PrimaryPart or x:FindFirstChild("RootPart"); x:PivotTo(self.raiz.CFrame)
	for _, p in ipairs(x:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = false; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.Massless = true end end
	local w = Instance.new("Weld"); w.Name = "PrendeRaiz"; w.Part0 = self.raiz; w.Part1 = rp; w.Parent = rp; x.Parent = self.m; self.pele, self.usa = x, nome
	self.anim = x:FindFirstChildWhichIsA("Animator", true); self.C = self.clipes[nome] or {}
end
-- tatu: fechado, a malha de andar some e entra a bola (a mesma casca dobrada em volta). As duas ficam prontas no modelo: a troca e so de transparencia, sem piscar
local function ver(x, on) for _, p in ipairs(x:GetDescendants()) do if p:IsA("MeshPart") then p.Transparency = on and 0 or 1 end end end
function M:criarBola()
	local x = malha(self.nome .. "_bola"); x:PivotTo(self.raiz.CFrame); for _, p in ipairs(x:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = false; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.Massless = true end end; ver(x, false)
	local rp = x.PrimaryPart; local w = Instance.new("Weld"); w.Name = "PrendeRaiz"; w.Part0 = self.raiz; w.Part1 = rp; w.Parent = rp; x.Parent = self.m; self.bolaM = x
end
function M:bola(on) if self.bolaM and self.bolaOn ~= on then self.bolaOn = on; ver(self.bolaM, on); ver(self.pele, not on); self.m:SetAttribute("Bola", on or nil) end end
function M:faixa(n)
	local f = self.faixas[n]; if f then return f end; local c = self.C[n]; if not c or c.id == "" or not self.anim or not self.m:IsDescendantOf(workspace) then return nil end
	f = self.anim:LoadAnimation(c.obj); f.Looped = c.loop; f.Priority = c.loop and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action; self.faixas[n] = f; return f
end
function M:laco(n, k, mist)                                                -- movimento continuo da vez
	if self.loco ~= n then local a = self.loco and self.faixas[self.loco]; if a then a:Stop(mist or 0.25) end; self.loco = n; local f = self:faixa(n); if f then f:Play(mist or 0.25, 1, k or 1); if self.C[n].dur > 1.5 and not self.acao then f.TimePosition = math.random() * self.C[n].dur * 0.8 end end end
	local f = self.faixas[n]; if f and k and math.abs(f.Speed - k) > 0.04 then f:AdjustSpeed(k) end
end
function M:agir(n, op)                                                     -- movimento unico: op.trava, op.ao (no instante tAo), op.fim, op.vel, op.volta (de tras para a frente), op.depois (laco que fica)
	op = op or {}; local c = self.C[n]; local dur = (c and c.dur or op.dur or 0.8) / (op.vel or 1); if self.acao and self.acao.f then self.acao.f:Stop(0.1) end
	local f = self:faixa(n); if f then f:Play(op.mist or 0.1, 1, (op.volta and -1 or 1) * (op.vel or 1)); if op.volta then f.TimePosition = c.dur - 0.03 end end
	self.acao = { n = n, f = f, t = 0, dur = dur, trava = op.trava, ao = op.ao, tAo = op.ao and ((c and c.dano or op.tAo or dur * 0.45) / (op.vel or 1)), fim = op.fim, depois = op.depois }; return dur
end
function M:livre() return self.acao == nil end
function M:soltar() if self.acao then if self.acao.f then self.acao.f:Stop(0.15) end; self.acao = nil end end
function M:frente() return dirDe(self.yaw) end
function M:boca() return self.pos + self:frente() * self.F.bf + V(0, self.F.ba, 0) end

-- ------------------------------------------------------------------ vontade
function M:ir(p, vel) self.dest = p; self.alvoVel = vel; self.dir = nil; self.olha = nil end
function M:rumar(d, vel) self.dir = d; self.alvoVel = vel; self.dest = nil; self.olha = nil end
function M:parar(olha) self.dest = nil; self.dir = nil; self.alvoVel = 0; self.olha = olha; self.rumo = nil end
function M:chegou(r) return self.dest == nil or ((self.dest - self.pos) * XZ).Magnitude < (r or 1.6) end

-- caminho livre naquela direcao? (parede, arvore, degrau, agua funda, buraco)
function M:cabe(d, L)
	local E = self.E; local r = math.max(0.5, self.raio * 0.8)
	if self.voa then
		local a = self.pos + V(0, 0.8, 0); rChao.FilterDescendantsInstances = ignorar(); if workspace:Spherecast(a, 1.2, d * L, rChao) then return false end; return Obst.varre(a, a + d * L, 1.6) == nil
	end
	local h = math.max(r + 0.5, self.F.al * 0.45); local a = self.pos + V(0, h, 0); rChao.FilterDescendantsInstances = ignorar()
	local y1, n1 = M.chao(self.pos + d * (L * 0.45), 4 + L * 0.5, 9 + L); if not y1 then return false end; local y2, n2 = M.chao(self.pos + d * L, 4 + L, 9 + L); if not y2 then return false end
	local sobe = self.nada and 2.6 or E.sobe or 0.95;      -- nadando sobe a margem submersa sem prender
	 if math.abs(y1 - self.pos.Y) > L * 0.45 * sobe + 0.8 or math.abs(y2 - y1) > L * 0.55 * sobe + 0.8 then return false end
	if not self.nada then local mx = E.aguaMax or 0.7; if M.fundo(self.pos + d * (L * 0.45), y1) > mx or M.fundo(self.pos + d * L, y2) > mx then return false end end
	local b = V(self.pos.X + d.X * L, y2 + h, self.pos.Z + d.Z * L); local q = workspace:Spherecast(a, r, b - a, rChao); if q and q.Normal.Y < 0.55 and not (self.nada and q.Instance:IsA("Terrain")) then return false end
	return Obst.varre(a, b, r) == nil
end
local GIROS = { 0, 0.42, -0.42, 0.85, -0.85, 1.35, -1.35, 1.95, -1.95, 2.7 }
function M:pilotar()
	local d; if self.dest then d = (self.dest - self.pos) * XZ; if d.Magnitude < 0.3 then self.rumo = nil return end; d = d.Unit elseif self.dir then d = self.dir * XZ; d = d.Magnitude > 0.01 and d.Unit or self:frente() else self.rumo = nil return end
	-- espaco dos outros corpos
	local e = V(0, 0, 0); for _, o in ipairs(self.outros or {}) do local v = (self.pos - o.p) * XZ; local n = v.Magnitude; local f = o.r + self.esp + 1.2; if n < f and n > 0.05 and not (o.m and o.m == self.alvoCorpo) then e += v.Unit * (1 - n / f) end end
	if e.Magnitude > 0.05 then d = d + e * 1.3; d = d.Magnitude > 0.05 and d.Unit or self:frente() end
	local L = math.clamp(self.vel * 0.5 + self.raio + self.F.bf * 0.7, 2.5, self.voa and 20 or 15); if self.dest then L = math.min(L, math.max(1.5, ((self.dest - self.pos) * XZ).Magnitude)) end
	local y0 = yawDe(d); local s = self.ladoPref or 1; local mel
	for i, g in ipairs(GIROS) do local q = dirDe(y0 + g * s); if self:cabe(q, L) then mel = q; if i > 1 then self.ladoPref = g * s > 0 and 1 or -1 end; break end end
	self.preso = mel and 0 or (self.preso or 0) + 1; if not mel and self.preso > 2 then mel = self:cabe(-self:frente(), 2) and -self:frente() or nil end
	self.rumo = mel and yawDe(mel) or nil; self.bloqueado = mel == nil
end

-- ------------------------------------------------------------------ passo
function M:por()
	local cf
	if self.voa then cf = CFrame.new(self.pos) * CFrame.Angles(0, self.yaw, 0) * CFrame.Angles(self.inc, 0, self.rola)
	else
		local f = dirDe(self.yaw + self.vis); local up = self.norm; local lado = f:Cross(up); lado = lado.Magnitude > 0.01 and lado.Unit or V(1, 0, 0); local fr = up:Cross(lado).Unit; cf = CFrame.fromMatrix(self.pos, lado, up, -fr)
	end
	if cf ~= self.cf then self.cf = cf; self.raiz.CFrame = cf end
end
function M:passo(dt)
	local E = self.E; local a = self.acao; if self.bolaM then self:bola(self.casco == true and not (a and a.n == "Enrolar" and a.t < a.dur * 0.93)) end
	if a then
		a.t += dt; if a.ao and a.t >= a.tAo then local fn = a.ao; a.ao = nil; fn(self) end
		if a.depois and a.t > a.dur * 0.5 then local d = a.depois; a.depois = nil; self:laco(d, 1, 0.1) end      -- o laco seguinte ja entra por baixo: sem salto quando o movimento acaba
		if self.acao == a and a.t >= a.dur - 0.02 then self.acao = nil; if a.fim then a.fim(self) end end
	end
	self.tPilot -= dt; if self.tPilot <= 0 then self.tPilot = self.vel > 12 and 0.13 or 0.2; if self.reto and os.clock() < self.tReto then self.rumo = yawDe(self.reto - self.pos); self.bloqueado = nil else self.reto = nil; self:pilotar() end end      -- reto: os ultimos metros ate o galho (e a saida dele) sem desviar da propria arvore
	if self.voa then self:passoVoo(dt) else self:passoChao(dt) end; self:por()
end
function M:passoChao(dt)
	local E = self.E; local av = self.alvoVel; if self.acao and self.acao.trava then av = 0 end; if (self.dest or self.dir) and not self.rumo then av = 0 end
	local ln = self.m:GetAttribute("LentidaoAte"); if ln and ln > workspace:GetServerTimeNow() then av *= 1 - math.clamp(self.m:GetAttribute("LentidaoControle") or 0, 0, 1) end      -- preso, tonto ou envenenado por outro animal: anda menos (1 = nao sai do lugar)
	local giro = self.vel > 8 and (E.giro or 4.2) or 3.4; local w = 0
	if self.rumo and av > 0 then local dy = dif(self.yaw, self.rumo); if math.abs(dy) > 1 then av *= 0.4 elseif math.abs(dy) > 0.5 then av *= 0.75 end; w = math.clamp(dy, -giro * dt, giro * dt)
	elseif self.olha and not (self.acao and self.acao.trava and not self.acao.gira) then local d = (self.olha - self.pos) * XZ; if d.Magnitude > 0.5 then local dy = dif(self.yaw, yawDe(d)); if math.abs(dy) > 0.12 then w = math.clamp(dy, -2.6 * dt, 2.6 * dt) end end end
	self.yaw += w; self.vel += math.clamp(av - self.vel, -(self.vel > 12 and 34 or 22) * dt, (self.carga and 60 or E.acel or 26) * dt)
	if self.vel > 0.05 then
		local d = dirDe(self.yaw); local np = self.pos + d * (self.vel * dt); local y, n = M.chao(np, 4, 9)
		local prof = y and M.fundo(np, y) or 0
		if not y or y - self.pos.Y > (self.nada and 3 or 1.4) + self.vel * dt * 2 or self.pos.Y - y > 3 + self.vel * dt * 2 or (prof > (E.aguaMax or 0.7) + 0.4 and not self.nada and prof > (self.prof or 0) + 0.02) then self.vel = 0; self.rumo = nil; self.tPilot = 0
		else
			for _, o in ipairs(self.outros or {}) do local v = (np - o.p) * XZ; local q = v.Magnitude; local f = o.r + self.esp * 0.85; if q < f and q > 0.02 and math.abs(o.p.Y - y) < 5 then np += v.Unit * math.min(f - q, 6 * dt) end end      -- nunca um dentro do outro
			self.prof = prof; self.pos = V(np.X, y, np.Z); local al = n.Y > 0.5 and n or V(0, 1, 0); self.norm = self.norm:Lerp((V(0, 1, 0)):Lerp(al, self.F.co > 3 and 0.8 or 0.9).Unit, math.min(1, dt * 7)).Unit
		end
	elseif not self.assentou then self.assentou = true; local y, n = M.chao(self.pos, 4, 9); if y then self.pos = V(self.pos.X, y, self.pos.Z); self.norm = V(0, 1, 0):Lerp(n, 0.85).Unit end end
	local C = self.C; local v = self.vel
	if E.deLado then local alvo = v > 0.6 and -math.pi / 2 or 0; self.vis += math.clamp(alvo - self.vis, -5 * dt, 5 * dt) end
	if self.acao and (self.acao.trava or self.acao.n == "Morte") then return end
	if v > 0.25 then local va, vc = C.Andar and C.Andar.vel or 2, C.Correr and C.Correr.vel or 9; if v > va * 2.3 or not C.Andar then self:laco(C.Correr and "Correr" or "Andar", math.clamp(v / vc, 0.55, 2.5), 0.18) else self:laco("Andar", math.clamp(v / va, 0.6, 2.4)) end
	elseif self.pose and C[self.pose] then self:laco(self.pose) else self:laco(math.abs(w) > 0.02 and C.Andar and "Andar" or "Parado") end
end
-- voo: self.altAlvo = altura sobre o chao; sobe e desce aos poucos, inclina na curva, alterna bater e planar
function M:passoVoo(dt)
	local E = self.E; local av = self.alvoVel; local mer = (self.desce or 0) > 20; self.vel += math.clamp(av - self.vel, (mer and -40 or -14) * dt, (mer and 36 or 16) * dt); local w = 0      -- mer = mergulhando: freia, vira e desce mais rapido
	if self.rumo then local g = (mer and 3.4 or 2.3) * dt; w = math.clamp(dif(self.yaw, self.rumo), -g, g) end; self.yaw += w; self.rola += (math.clamp(w / dt * 0.32, -0.7, 0.7) - self.rola) * math.min(1, dt * 5)
	local np = self.pos + dirDe(self.yaw) * (self.vel * dt); self.tChao = (self.tChao or 0) - dt
	if self.tChao <= 0 or not self.yChao then self.tChao = 0.15; local y = (E.galho and M.terra or M.chao)(np, 6, 160); if y then local f = M.fundo(np, y); self.yChao = y + math.max(0, f) end end
	local alvoY = self.alvoY or (self.yChao or np.Y) + (self.altAlvo or 10); if self.bloqueado then alvoY = np.Y + 12 end
	local vs = math.clamp((alvoY - np.Y) * (mer and 3 or 1.6), -(self.desce or 9), self.sobe or 11); local av2 = (mer and 90 or 40) * dt; self.vs = (self.vs or 0) + math.clamp(vs - (self.vs or 0), -av2, av2); local y = np.Y + self.vs * dt; if self.yChao and y < self.yChao + 0.05 then y = self.yChao + 0.05; self.vs = math.max(0, self.vs) end
	self.pos = V(np.X, y, np.Z); self.alt = y - (self.yChao or y); self.inc += (math.clamp(self.vs / math.max(6, self.vel) * 0.7, -0.75, 0.6) - self.inc) * math.min(1, dt * 5)
	if self.acao and self.acao.trava then return end; local t = os.clock(); if t > (self.tAsa or 0) then self.planando = not self.planando; self.tAsa = t + (self.planando and 1.5 + math.random() * 2.5 or 1.2 + math.random() * 1.8) end
	local bate = self.vs > 2 or not self.planando or self.vel < 5 or E.soVoa; self:laco(bate and "Voar" or "Planar", bate and math.clamp(1 + self.vs * 0.04, 0.85, 1.5) or 1, 0.3)
end
function M:decolar()
	if self.voa then return end; self.voa = true; self.assentou = nil; self.norm = V(0, 1, 0); self.col.CanCollide = false; self.vs = 5; self.yChao = self.pos.Y; self.pose = nil; if self.E.voo then self:vestir(self.E.voo) end; self.tPilot = 0; self.alvoY = nil; self.m:SetAttribute("Voando", true)
end
function M:pousar()
	if not self.voa then return end; self.voa = false; self.inc, self.rola, self.vs = 0, 0, 0; self.assentou = nil; self.alvoY = nil; self.vel = math.min(self.vel, 3); self.col.CanCollide = not self.E.soVoa; if self.E.voo then self:vestir(self.nome) end; self:parar(); self.m:SetAttribute("Voando", nil)
end
require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).envolver(M)      -- 29/12: preso por outro animal nao sai do lugar
M.Obst = Obst; return M
