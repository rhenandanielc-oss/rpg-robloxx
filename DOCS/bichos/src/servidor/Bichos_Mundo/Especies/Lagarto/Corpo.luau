-- Corpo do Lagarto Cristalino (28/12): o corpo comum da base + agarrar e escalar paredes de rocha (poder Escalada e rotina). self.escalando = pode subir; self.subir = quer subir (selvagem);
-- self.parede = esta na parede: { n = para fora da rocha, f = para onde o focinho aponta, v = velocidade }. No alto ele passa para cima da pedra; no pe, volta ao chao; se o tempo acaba, pula para o chao.
return function(X)
local M = require(script.Parent.Parent.Parent.Base.Corpo)(X); local V = Vector3.new; local XZ, UP = V(1, 0, 1), V(0, 1, 0); local B, E = X.C.corpo, X.C.escala; local passo, boca = M.passo, M.boca
local rw = RaycastParams.new(); rw.FilterType = Enum.RaycastFilterType.Exclude; rw.RespectCanCollide = true; rw.IgnoreWater = true
local function raio(o, d) rw.FilterDescendantsInstances = M.ignorar(); return workspace:Raycast(o, d, rw) end
local NAO = {}; for _, n in ipairs({ "Ice", "Glacier", "Snow", "Water", "Grass", "LeafyGrass", "Mud", "Wood", "WoodPlanks", "Fabric", "ForceField", "Leather" }) do NAO[Enum.Material[n]] = true end
local function crava(h)                                                      -- da para cravar as garras aqui? rocha, penhasco e cristal; nao em gelo, madeira, arvore, porta ou coisa solta
	if not h or NAO[h.Material] then return false end; local x = h.Instance; if x == workspace.Terrain then return true end; if not x.Anchored or math.max(x.Size.X, x.Size.Y, x.Size.Z) < 8 then return false end; local n = x.Name; return not (n:find("Tronco") or n:find("Galho") or n:find("Arvore") or n:find("Folha") or n:find("Porta") or n:find("Barreira") or n:find("Limite"))
end
M.crava = crava
function M.paredeEm(o, d, k, alto)                                            -- ha uma parede boa de escalar naquela direcao? o = ponto na altura do peito
	local h = raio(o, d); if not crava(h) or h.Normal.Y > 0.5 or h.Normal.Y < -0.35 then return nil end; local g = raio(o + UP * (alto or 5) * k, d.Unit * (d.Magnitude + 5 * k)); if not crava(g) or g.Normal.Y > 0.62 or g.Normal.Y < -0.35 then return nil end; return h
end
local function liso(u) return u * u * (3 - 2 * u) end
local function pose(p, f, n) f = (f - n * f:Dot(n)).Unit; local r = f:Cross(n).Unit; return CFrame.fromMatrix(p, r, n, r:Cross(n).Unit) end
function M:boca() local w = self.parede; if w and w.f then return self.pos + w.f * B.boca[1] * self.k + w.n * B.boca[2] * self.k end; return boca(self) end
function M:agarra(h)
	local k = self.k; local n = h.Normal; local alvo = V(h.Position.X, self.pos.Y + 6.8 * k, h.Position.Z); local g = raio(alvo + n * 5 * k, -n * 11 * k); if g and crava(g) then alvo, n = g.Position, g.Normal else alvo = h.Position + UP * 3 * k end
	self.parede = { n = n, f = (UP - n * n.Y).Unit, v = 0, de = self.raiz.CFrame, mist = 0, t = 0, base = self.pos.Y }; self.pos = alvo; self.vel = 0; self.w = 0; self.desliza = nil; self.leva = nil; self.nadando = nil; self.passada = nil; self.m:SetAttribute("NaParede", true)
end
function M:largaParede() local w = self.parede; if w and not w.sai and not w.cai then w.cai = 0; w.f0 = w.f end end      -- solta a pedra e pula para o chao
local function chega(self, p, dir, seg, alto) local w = self.parede; dir = dir * XZ; dir = dir.Magnitude > 0.05 and dir.Unit or self:frente(); w.sai = { de = self.raiz.CFrame, p = p, dir = dir, t = 0, seg = seg, alto = alto } end
local function pousa(self) local w = self.parede; local s = w.sai; self.parede = nil; self.pos = s.p; self.yaw = math.atan2(-s.dir.X, -s.dir.Z); self.norm = UP; self.vel = math.max(2, w.v or 0) * (w.cai and 0 or 1); self.w = 0; self.assentou = nil; self.preso = 0; self.tDesvio = 0; self.passou = os.clock() + 0.3; self.m:SetAttribute("NaParede", nil) end
local function barra(self, f, folga)                                           -- ha alguem no caminho, na parede?
	local w, k = self.parede, self.k; local l = f:Cross(w.n); for _, o in ipairs(self.viz or {}) do local v = o[1] - self.pos; local p, s, a = v:Dot(f), v:Dot(l), v:Dot(w.n); if p > 0 and p < B.frente * k + o[2] + (folga or 1.6) and math.abs(s) < 3.2 * k + o[2] and a > -7 * k and a < 9 * k + 3 then return true, s end end; return false
end
local function vago(self, q, dir)                                              -- cabe o corpo inteiro ali sem entrar em ninguem?
	for _, o in ipairs(self.viz or {}) do if math.abs(o[1].Y - q.Y) < 12 then for _, c in ipairs(B.circ) do if ((q + dir * c[1] * self.k - o[1]) * XZ).Magnitude < c[2] * self.k + o[2] + 0.4 then return false end end end end; return true
end
local function topo(self, hn, sobra)                                           -- ha chao em cima, logo depois da borda?
	local k = self.k; for _, d in ipairs({ 3.5, 6, 8.5, 11 }) do local q = self.pos - hn * d * k; local y, n = M.chao(V(q.X, self.pos.Y + (sobra or 9) * k, q.Z), 3, (sobra or 9) * k + 5 * k); if y and n.Y > 0.7 and y > self.pos.Y - 4 * k and M.fundo(V(q.X, y, q.Z), y) < 1 then
		local a = M.chao(V(q.X, y, q.Z) - hn * 4 * k, 5, 9); if a and math.abs(a - y) < 4 * k + 1 and not raio(V(q.X, y + 2.4 * k + 0.5, q.Z), UP * 7 * k) and not raio(V(q.X, y + 3.5 * k + 0.5, q.Z), -hn * 7 * k) and (sobra or vago(self, V(q.X, y, q.Z), -hn)) then return V(q.X, y, q.Z) end end end
end
local function naParede(self, dt)
	local a = self.acao; if a then a.t += dt; if a.ao and a.t >= math.min(a.tAo, a.dur - 0.05) then local fn = a.ao; a.ao = nil; fn() end; if a.t >= a.dur - 0.05 and self.acao == a then self.acao = nil; if a.f then a.f:Stop(0.3) end; if a.fim then a.fim() end end end
	local w, k = self.parede, self.k; if not w then return end; w.t += dt; local s = w.sai
	if s then                                                                -- passando para o chao (em cima ou embaixo)
		s.t += dt; local u = liso(math.min(1, s.t / s.seg)); local fim = pose(s.p, s.dir, UP); local cf = s.de:Lerp(fim, u); cf += UP * (s.alto or 0) * 4 * u * (1 - u); self.raiz.CFrame = cf; self.pos = cf.Position; self:locomover(w.cai and "Repouso" or "Escalar", 1.6, 0.25); if s.t >= s.seg then pousa(self) end return
	end
	local n = w.n; local hn = n * XZ; hn = hn.Magnitude > 0.05 and hn.Unit or -self:frente(); self.yaw = math.atan2(hn.X, hn.Z)      -- "frente" na parede = para dentro da rocha
	if w.cai then                                                             -- pulo de volta ao chao: sai da pedra e assenta de pe
		local fora = w.f.Y < -0.3 and hn or -hn; for _, d in ipairs({ 12.5, 10, 15, 8 }) do local q = self.pos + hn * d * k; local y, no = M.chao(V(q.X, self.pos.Y, q.Z), 3, 320); if y and no.Y > 0.6 then local h = math.max(0, self.pos.Y - y); w.cai = true; chega(self, V(q.X, y, q.Z), fora, math.clamp(math.sqrt(2 * h / 90) + 0.25, 0.4, 2.2), 0.06 * h + 1) return end end
		local q = self.pos + hn * 9 * k; w.cai = true; chega(self, V(q.X, w.base, q.Z), fora, 0.6, 2) return
	end
	if self.morto then w.cai = 0 return end
	local t = UP - n * n.Y; t = t.Magnitude > 0.05 and t.Unit or w.f; local l = t:Cross(n); local quer = Vector3.zero; local trava = self.acao and self.acao.trava
	if self.dest and not trava then
		local d = self.dest - self.pos; local h = d * XZ; local u = h.Magnitude > 0.3 and h.Unit or Vector3.zero; local sobe = -u:Dot(hn); if self.subir then sobe = d.Y > 2 * k and 1 or d.Y < -3 * k and -1 or sobe * 0.6 end; quer = t * sobe + l * u:Dot(l); quer = quer.Magnitude > 0.25 and quer.Unit or Vector3.zero
	end
	w.tv = (w.tv or 0) - dt; if w.tv < 0 then w.tv = 0.15; self.viz = M.outros(self) end      -- quem esta em volta: nunca entra em ninguem, nem na parede
	if not self.escalando then w.resta = (w.resta or 4) - dt; if w.resta < 0 or not topo(self, hn, 22) then w.cai = 0 return end; quer = t end      -- o tempo acabou: se o alto esta perto, termina; senao pula
	if (w.desvia or 0) > w.t then quer = l * w.lado elseif quer.Magnitude > 0 then local b, s = barra(self, quer); if b then w.desvia = w.t + 0.9; w.lado = s > 0 and -1 or 1; quer = l * w.lado end end; if quer.Magnitude > 0 and barra(self, w.f, 0.4) and w.f:Dot(quer) > 0.3 then w.v = 0 end
	local vq = quer.Magnitude > 0 and math.min(E.vel * k, math.max(3, self.alvoVel)) * (self.fatorVel or 1) or 0; w.v += math.clamp(vq - w.v, -34 * dt, 24 * dt)
	if vq > 0 then local ang = w.f:Angle(quer); if ang > 0.01 then local e = ang > 3 and l or quer; w.f = w.f:Lerp(e, math.min(1, 4.2 * dt / ang)).Unit end; if ang > 1.2 then w.v = math.min(w.v, 3 * k) end end; w.f = (w.f - n * w.f:Dot(n)).Unit
	local f = w.f; local anda = w.v * dt; local o = self.pos + n * 3.4 * k; local h1 = raio(o, f * (B.frente * k * 0.92 + anda + 0.4)); local novo = self.pos + f * anda
	if h1 and w.v > 0 then if h1.Normal.Y > 0.6 and f.Y < 0 then local q = h1.Position + hn * 3 * k; local y = M.chao(q, 4, 10) or h1.Position.Y; chega(self, V(q.X, y, q.Z), hn, 0.45, 1) return elseif not crava(h1) or h1.Normal.Y < -0.3 or h1.Normal:Dot(n) < -0.2 then novo = self.pos; w.v = 0 end end      -- chegou ao pe da parede, ou bateu num teto
	local c = raio(novo + n * 5 * k, -n * 12 * k); if not crava(c) then if f.Y > 0.2 then local p = topo(self, hn); if p then chega(self, p, -hn, 0.55, 2.4 * k) return end; if topo(self, hn, 9) and (w.desvia or 0) < w.t then w.desvia = w.t + 0.9; w.lado = w.lado or 1 end end; novo = self.pos; w.v = 0; c = raio(novo + n * 5 * k, -n * 12 * k); if not c then w.cai = 0 return end end
	local fr, tr = raio(novo + f * 4.2 * k + n * 5 * k, -n * 13 * k), raio(novo - f * 4.2 * k + n * 5 * k, -n * 13 * k); local m = c.Normal; if fr then m += fr.Normal end; if tr then m += tr.Normal end
	if not fr and f.Y > 0.3 and w.v > 0 then local p = topo(self, hn); if p then chega(self, p, -hn, 0.55, 2.4 * k) return end; if topo(self, hn, 9) and (w.desvia or 0) < w.t then w.desvia = w.t + 0.9; w.lado = w.lado or 1 end end; m = m.Unit; if m.Y > 0.72 and w.t > 0.6 then local y = M.chao(c.Position, 4, 10); chega(self, V(c.Position.X, y or c.Position.Y, c.Position.Z), f, 0.35, 0) return end      -- a parede deitou: ja e chao
	w.n = n:Lerp(m, math.min(1, 6 * dt)).Unit; local alvo = c.Position; if fr and tr then alvo = alvo:Lerp((fr.Position + tr.Position) / 2, 0.4) end; self.pos = w.mist < 1 and alvo or novo + n * (alvo - novo):Dot(n) * math.min(1, 14 * dt)
	w.mist = math.min(1, w.mist + dt / 0.45); local cf = pose(self.pos, f, w.n); if w.mist < 1 then cf = w.de:Lerp(cf, liso(w.mist)) end; self.raiz.CFrame = cf; self.vel = 0
	if w.v > 0.35 then self:locomover("Escalar", math.clamp(w.v / (E.clipe * k), 0.6, 2.6), 0.2) else self:locomover("EscalarParado", 1, 0.35) end; self.preso = 0; if self.cadaPasso then self.cadaPasso(dt) end
end
function M:passo(dt)
	if self.parede then return naParede(self, dt) end
	if self.escalando and self.dest and not self.salto and not self.morto and not self.emCarga and not (self.acao and self.acao.trava) and not self.nadando and (self.subir or self.direto) then
		local d = (self.dest - self.pos) * XZ; if d.Magnitude > 1 then d = d.Unit; if d:Dot(self:frente()) > 0.8 then local k = self.k; local h = M.paredeEm(self.pos + V(0, 3.4 * k + 0.4, 0), self:frente() * (B.frente * k + 2.6), k); if h and h.Normal:Dot(d) < -0.45 then self:agarra(h) return end end end
	end
	return passo(self, dt)
end
require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).envolver(M)      -- 29/12: preso por outro animal nao sai do lugar
return M
end
