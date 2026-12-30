-- Bichos_Mundo/Base/CorpoMar (28/12): o corpo dos animais do mar (Serpente e Leviata). E o corpo comum da base + profundidade: nada na superficie ou no fundo, sobe e desce devagar, inclina o corpo,
-- segue o relevo do fundo, nao entra na pedra e so sai da agua ate C.mar.terra studs da parte funda (regra dos dois: 20 studs da margem). Especies/<Id>/Corpo.luau devolve este modulo.
-- self.prof = quanto esta abaixo da linha d'agua normal; self.profQuer = quanto quer (IA); self.vert = -1/0/1 (montado). self.sup = altura da agua; self.funda = boiando (nao encosta no fundo); self.sub = todo submerso.
return function(X)
local M = require(script.Parent.Corpo)(X); local C = X.C; local B, S = C.corpo, C.mar; local V = Vector3.new; local CAL = M.CALADO; local fundo0, passo0, marcha0 = M.fundo, M.passo, M.marcha
local rA = RaycastParams.new(); rA.FilterType = Enum.RaycastFilterType.Include; rA.FilterDescendantsInstances = { workspace.Terrain }; rA.IgnoreWater = false
local rF = RaycastParams.new(); rF.FilterType = Enum.RaycastFilterType.Exclude; rF.RespectCanCollide = true; rF.IgnoreWater = true
function M:na() return true end
local BAT = require(game:GetService("ReplicatedStorage"):WaitForChild("Mar_Batidas"))[X.id] or {}; local agir0 = M.agir
function M:agir(nome, op) local d = agir0(self, nome, op); if BAT[nome] and self.funda and not self.sub then self.nMov = (self.nMov or 0) + 1; self.m:SetAttribute("MovMar", nome .. "#" .. (op and op.vel or 1) .. "#" .. (op and op.inicio or 0) .. "#" .. self.nMov) end; return d end      -- a tela espirra agua onde o corpo sai e bate
function M.piso(p, sobe) rF.FilterDescendantsInstances = M.ignorar(); local s = sobe or 8; local r = workspace:Raycast(p + V(0, s, 0), V(0, -(s + (S.alcance or 470)), 0), rF); return r and r.Position.Y end      -- o que ha embaixo; nada = p esta dentro da pedra
function M.fundo(p, yc) if yc < S.y - 0.3 then local r = workspace:Raycast(V(p.X, S.y + 8, p.Z), V(0, -12, 0), rA); if r and r.Material == Enum.Material.Water then return r.Position.Y - yc end end; return fundo0(p, yc) end
-- ha agua funda a ate S.terra studs daqui? (guardado por quadrado de 4 studs)
local beira = {}
function M.margem(p, extra)                                                   -- extra: folga para as pontas do corpo (o focinho pode passar um pouco)
	extra = extra or 0; if p.Y > S.y + (S.alto or 9) + extra * 0.5 then return false end      -- barranco alto: nao sobe
	local k = math.floor(p.X / 4) * 100003 + math.floor(p.Z / 4); local v = beira[k]
	if v == nil then v = 1e9; for _, r in ipairs({ S.terra * 0.35, S.terra * 0.7, S.terra, S.terra + 5, S.terra + 10 }) do for i = 0, 7 do local a = i / 8 * 6.2832; local q = p + V(math.cos(a) * r, 0, math.sin(a) * r); local y = M.piso(q, 14); if y and M.fundo(q, y) > CAL + 0.4 then v = r break end end; if v < 1e9 then break end end; beira[k] = v end
	return v <= S.terra + extra
end
function M.alcanca(p) local y = M.piso(p, 6); return y ~= nil and (M.fundo(p, y) > CAL or p.Y - y < 40 and M.margem(V(p.X, y, p.Z))) end      -- ele consegue chegar embaixo deste ponto?
function M:nivel(p, sobe)                                                     -- altura do corpo naquele ponto, e a profundidade da agua ali
	local K = self.k; local cal = CAL * K; local eu = self.pos; local y = M.piso(p, math.max(sobe or 5, 8))
	if not y then y = M.piso(V(p.X, S.y + 3, p.Z), 0); if not y or eu and y > eu.Y + 6 + 3 * K then return nil, 0 end end      -- ponto dentro da pedra: parede
	local f = M.fundo(p, y); if f <= cal then if not M.margem(V(p.X, y, p.Z), 10) then return nil, f end; return y, f end
	local teto, chao = y + f - cal, y + math.min(f - cal, S.folga * K); if self.medindo then return math.clamp(p.Y - 1, chao, teto), f end
	local alvo = math.max(chao, teto - (self.prof or 0)); if eu then alvo = eu.Y + math.clamp(alvo - eu.Y, -4, 4) end; return alvo, f      -- o corpo vai ate la aos poucos (passo)
end
function M.livreEm(p, k) k = k or 1; local y = M.piso(p, 12); if not y then return nil, nil end; local f = M.fundo(p, y); if f > CAL * k * 1.1 then return y + f - CAL * k, y end; return M.margem(V(p.X, y, p.Z)) and y or nil, y end
function M:linhaLivre(p)
	rF.FilterDescendantsInstances = M.ignorar(); local K = self.k; local v = p - self.pos; if v.Magnitude < 1 then return true end; local o = self.pos + V(0, B.boca[2] * K, 0); local d = v.Unit
	local h = workspace:Spherecast(o + d * 4 * K, math.min(6, 1.5 * (B.larg or 1) * K), v - d * 4 * K, rF); if h and h.Normal.Y < 0.6 then return false end; for t = 14, v.Magnitude, 14 do if not M.alcanca(self.pos + d * t) then return false end end; return true
end
function M:escala() return not self.funda and os.clock() - (self.tMolhado or 0) < 2.5 end      -- o barranco so deixa de ser parede na hora de sair da agua
local function medir(self)                                                    -- agua, chao e ate onde pode descer aqui
	local K = self.k; local y = M.piso(self.pos, 6) or self.chaoY; if not y then self.funda = false; self.sup = nil return end; local f = M.fundo(self.pos, y); self.chaoY = y; self.sup = f > 0.3 and y + f or nil; self.funda = f > CAL * K + 0.05
	if not self.funda then return end; local q = self.pos + self:frente() * (B.ff * K + (self.vert and 0 or math.max(4, self.vel * 0.9))); local z = M.piso(q, 8) or M.piso(V(q.X, self.sup - 5, q.Z), 0) or self.sup; self.limite = math.max(0, self.sup - CAL * K - math.max(y, math.min(z, self.sup)) - S.folga * K)      -- olha a frente: comeca a subir antes de encostar
end
function M:profDe(y) return self.sup and math.max(0, self.sup - CAL * self.k - (y - B.boca[2] * 0.6 * self.k)) or 0 end      -- que profundidade poe a boca na altura y do mundo
local function inclina(self, dt)
	local vy = self.funda and self.vy or 0; local i = math.rad(S.inclina or 35); self.pit = (self.pit or 0) + (math.clamp(math.atan2(vy, math.max(8, math.abs(self.vel))), -i, i) - (self.pit or 0)) * math.min(1, 3.2 * dt)
	self.rol = (self.rol or 0) + ((self.funda and math.clamp(self.w * 0.35, -0.32, 0.32) * math.min(1, math.abs(self.vel) / 14) or 0) - (self.rol or 0)) * math.min(1, 3 * dt); if math.abs(self.pit) > 0.003 or math.abs(self.rol) > 0.003 then self.raiz.CFrame *= CFrame.Angles(self.pit, 0, self.rol) end
end
-- enrolado em volta de um ponto (o ninho, ou ele mesmo dormindo na praia): o corpo e um anel; girar em volta do ponto e a serpente deslizando por cima dela mesma. S.anel = raio ate a espinha
function M:anel(c0, nor, para)                                               -- comeca a se enrolar para a DIREITA dele; para = angulo em que deve terminar olhando (nil = fica)
	local K = self.k; local d = self:frente(); local R = S.anel * K; c0 = c0 or self.pos + V(-d.Z, 0, d.X) * R; self.fica = { c0 = c0, n = nor or V(0, 1, 0), R = R, para = para, falta = self.pos - (c0 - V(-d.Z, 0, d.X) * R), t = 0 }; self:solido(false); self.vel, self.w, self.vy = 0, 0, 0
end
function M:solta()
	local F = self.fica; if not F then return end; self.fica = nil; if F.L then for _, p in ipairs(F.L) do p:Destroy() end end; self.circ = M.vezes(B.circ, self.k); for _, p in ipairs(self.caixas) do p.CanQuery = true end; if not self.morto then self:solido(true) end
end
local function fecha(self)                                                    -- acabou de se enrolar: agora ninguem atravessa o anel
	local F, K = self.fica, self.k; F.L = {}; local r = S.grosso * K; for i = 0, 7 do local a = i / 8 * 6.2832; local p = Instance.new("Part"); p.Name = "Anel"; p.Anchored = true; p.Transparency = 1; p.CastShadow = false; p.CanTouch = false; p.Size = V(r * 1.9, r * 1.9, F.R * 0.86); p.CFrame = CFrame.lookAt(F.c0, F.c0 + V(0, 0, 1)) * CFrame.Angles(0, a, 0) * CFrame.new(F.R, r * 0.95, 0); p.Parent = self.m; F.L[i + 1] = p end
	local L = {}; for i = 0, 7 do local a = i / 8 * 6.2832; L[i + 1] = { math.cos(a) * F.R, r * 1.1, F.R + math.sin(a) * F.R } end; self.circ = L; for _, p in ipairs(self.caixas) do p.CanQuery = false end
end
local function noAnel(self, dt)
	local F, a = self.fica, self.acao; F.t += dt; local abre = a and a.nome == "Desenrolar"; if not abre and self.postura ~= "Vigia" and self.postura ~= "Deitado" then self:solta() return false end
	if not F.L and not a and not abre then fecha(self) elseif abre and F.L then for _, p in ipairs(F.L) do p:Destroy() end; F.L = nil; self.circ = M.vezes(B.circ, self.k) end
	if F.L and F.para then local e = M.dif(self.yaw, F.para); if math.abs(e) > 0.03 then self.yaw += math.clamp(e, -0.5 * dt, 0.5 * dt) end end; F.falta *= math.max(0, 1 - 2.2 * dt)
	local d = self:frente(); local rt = V(-d.Z, 0, d.X); local n = F.n; self.norm = n; local p = F.c0 - rt * F.R + F.falta; p = V(p.X, F.c0.Y - ((p.X - F.c0.X) * n.X + (p.Z - F.c0.Z) * n.Z) / n.Y, p.Z); self.pos = p; rt = (rt - n * rt:Dot(n)).Unit; self.raiz.CFrame = CFrame.fromMatrix(p, rt, n, rt:Cross(n).Unit); return true
end
function M:boiar(dt)                                                          -- sem vida: sobe devagar e fica boiando (em terra, fica onde caiu)
	local t = os.clock(); if t > (self.tMede or 0) then self.tMede = t + 0.4; medir(self) end; local a = self.acao; if a then a.t += dt; if a.t >= a.dur - 0.05 then self.acao = nil; if a.f then a.f:Stop(0.3) end; if a.fim then a.fim() end end end
	if not self.funda then return end; local y = self.sup - (S.morto or CAL) * self.k; self.pos = V(self.pos.X, self.pos.Y + math.clamp(y - self.pos.Y, -6 * dt, math.clamp((y - self.pos.Y) * 0.3, 6, 18) * dt), self.pos.Z); self.pit = (self.pit or 0) * math.max(0, 1 - 2 * dt); self.raiz.CFrame = CFrame.new(self.pos) * CFrame.Angles(0, self.yaw, 0) * CFrame.Angles(self.pit, 0, 0)
end
function M:passo(dt)
	if self.morto then if self.fica then self:solta() end; return self:boiar(dt) end; if self.fica and noAnel(self, dt) then passo0(self, dt) return end; local K, t = self.k, os.clock(); if t > (self.tMede or 0) then self.tMede = t + 0.12; medir(self) end; self.subida = 60
	if self.funda then
		self.tMolhado = t; local lim = self.limite or 0; if not self.prof then self.prof = math.clamp(self.sup - CAL * K - self.pos.Y, 0, lim) end; local vq
		if self.vert then vq = self.vert * S.sobe.montado else local quer = self.profQuer or 0; if self.preso > 0.3 then quer = math.min(quer, self.prof - 12) end; local tx = self.taxa or S.sobe.calma; vq = math.clamp((self.prof - math.clamp(quer, 0, lim)) * 1.6, -tx, tx) end      -- preso numa pedra do fundo: passa por cima
		local ac = (self.taxa or 0) > 30 and 90 or 24; self.vy = (self.vy or 0) + math.clamp(vq - (self.vy or 0), -ac * dt, ac * dt); local n = self.prof - self.vy * dt; if n < 0 and self.vy > 0 or n > lim and self.vy < 0 then self.vy *= math.max(0, 1 - 10 * dt) end; self.prof = math.clamp(n, 0, lim)
	else self.prof = nil; self.vy = 0 end
	if not self.fica and t > (self.tBom or 0) then self.tBom = t + 0.5; if self:nivel(self.pos) then self.bom = self.pos; self.tRuim = nil else self.tRuim = self.tRuim or t; if t - self.tRuim > 2.5 and self.bom then self.pos = self.bom; self.tRuim = nil; self.assentou = nil end end end      -- parou onde nao consegue ficar (agua rasa longe do fundo): volta ao ultimo lugar bom
	self.fatorTerra = not self.funda and S.naTerra or nil; local sub = self.funda and (self.prof or 0) > S.some * K * (self.sub and 0.8 or 1) or false; if sub ~= self.sub then self.sub = sub; self.m:SetAttribute("NoFundo", sub or nil) end
	local gira = S.curva and self.funda and not self.vert and not self.dest and not self.olha and not self.postura and self.preso < 0.3 and self:livre() and math.abs((self.prof or 0) - math.clamp(self.profQuer or 0, 0, self.limite or 0)) > 12      -- sozinho, para mudar muito de fundura ele nada em espiral larga (nao desce parado)
	if gira then local d = self:frente(); self.dest = self.pos + CFrame.Angles(0, 0.5, 0):VectorToWorldSpace(d) * 44 * K; self.alvoVel = (S.cima[2][2] or 10) * 0.7 end; passo0(self, dt); if gira then self.dest = nil; self.alvoVel = 0 end; inclina(self, dt)
	if S.curva and self.funda and self:livre() and not self.emCarga then local e = self.emCima; if e == nil then self.emCima = not self.sub elseif e and self.vy < -2.4 and self.prof > 0.3 then self.emCima = false; self:agir("Mergulhar", { mistura = 0.3, solta = 0.35 }) elseif not e and self.vy > 2 and self.prof < 2.6 * K then self.emCima = true; self:agir(self:clipe("EmergirCalmo") and "EmergirCalmo" or "Emergir", { mistura = 0.25, solta = 0.35 }) end end      -- a curva do corpo ao entrar e ao sair do fundo
end
function M:marcha(K)                                                         -- na agua: parado, nado calmo ou rapido, em cima ou no fundo. Na terra: os passos comuns da base
	if self.postura then return end; if not self.nadando then self.rapido = nil; return marcha0(self, K) end; local lim = K < 0.95 and 1 / math.sqrt(K) or 1; local N = self.sub and S.baixo or S.cima
	if self.emCarga and C.clipes.carga then self:locomover(C.clipes.carga, math.clamp(math.abs(self.vel) / (C.velCarga * K), 0.7, 1.6 * lim), 0.15) return end
	local v = math.sqrt(self.vel * self.vel + (self.vy or 0) ^ 2); if v < 1 and math.abs(self.w) < 0.12 then local c = self.calmo; self:locomover(c and c ~= "Repouso" and self:clipe(c) and c or N[1], 1, 0.5); self.rapido = nil return end
	if v < 3 and S.vira and math.abs(self.w) > 0.12 then self:locomover(self.w > 0 and S.vira[1] or S.vira[2], math.clamp(math.abs(self.w) / math.rad(S.vira[3]), 0.5, 1.7), 0.4) return end
	self.rapido = v > (self.rapido and N.sai or N.entra) * K; local A = S.arcos; if A and not self.sub and self.vert == nil and not self.rapido and v > (self.loco == A[1] and A[4] or A[5]) * K then self:locomover(A[1], math.clamp(v / (A[2] * K), 0.6, A[3] * lim), 0.6) return end      -- a serpente solta nada fazendo arcos fora da agua (com alguem em cima, nao: o dorso encostaria na pessoa)
	local q = self.rapido and N[3] or N[2]; self:locomover(q[1], math.clamp(v / (q[2] * K), 0.5, (q[3] or 1.8) * lim), 0.4)
end
require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).envolver(M)      -- 29/12: preso por outro animal nao sai do lugar
return M
end
