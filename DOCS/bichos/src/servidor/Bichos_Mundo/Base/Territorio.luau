-- Bichos_Mundo/Base/Territorio (28/12; nasceu do territorio do Escorpiao): quem mora em cada pedaco do mapa, o que cada um faz na hora calma e quem percebe quem. Longe ele para e olha; perto
-- avisa; quem insiste leva o ataque. No ninho a mae fica ao lado do ovo. Quem mora, a rotina e as distancias estao em Config.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local Lighting = game:GetService("Lighting"); local Com = require(script.Parent.Comum)
local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new()
return function(X)
local C = X.C; local B = C.corpo; local Corpo = X.pega("Corpo"); local IA = X.pega("IA"); local U = IA.util; local H = {}; H.__index = H; local alguem = Com.alguem; H.alguem = alguem
local EIXO = C.mar and V(1, 1, 1) or XZ; local function plano(a, b) return ((a - b) * EIXO).Magnitude end      -- no mar a profundidade tambem conta
local Hora = require(game:GetService("ReplicatedStorage"):WaitForChild("HoraDoMundo")); local function noite() local h = Hora(); return h > 18.3 or h < 5.7 end
local function novo(s) return s.papel == "filhote" or s.papel == "jovem" or s.op.k < C.luta end
-- op: nome, centro, raio, mapa, descanso (lugares de dormir), toca (casa do dono), olha
function H.novo(op) local h = setmetatable(op, H); h.membros = {}; h.vezes = {}; h.dorme = true; h.tPessoa = 0; h.descanso = h.descanso or {}; return h end
function H:entra(s) s.H = self; s.dorme = true; table.insert(self.membros, s); table.sort(self.membros, function(a, b) return a.op.k > b.op.k end) end
function H:sai(s) local i = table.find(self.membros, s); if i then table.remove(self.membros, i) end; self:solta(s) end
function H:papel(n) for _, s in ipairs(self.membros) do if s.papel == n then return s end end end
function H:lider() return self:papel("mae") or self.membros[1] end
function H:adultos() local L = {}; for _, s in ipairs(self.membros) do if not novo(s) then table.insert(L, s) end end; return L end

-- ------------------------------------------------------------------ lugares
local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude
local function fora() lv.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild(C.pasta) or workspace.Terrain } end
function H:cabe(p, s, folga)                                                 -- cabe um corpo parado aqui, longe dos outros e do ninho?
	local k = s.c.k; local g = self.mapa:perto(p, 14); if not g then return nil end; local y = Corpo.livreEm(V(p.X, self.mapa.y[g], p.Z), 0.1); if not y then return nil end; p = V(p.X, y, p.Z)
	for _, o in ipairs(self.membros) do if o ~= s and (plano(o.c.pos, p) < folga or o.vaga and plano(o.vaga, p) < folga) then return nil end end
	if self.ninho and plano(self.ninho.c0, p) < 11 + B.frente * k then return nil end; fora(); if #workspace:GetPartBoundsInRadius(V(p.X, y + B.boca[2] * 0.7 * k + 0.6, p.Z), B.meia * 1.5 * k, lv) > 0 then return nil end; return p
end
local rx = RaycastParams.new(); rx.FilterType = Enum.RaycastFilterType.Exclude; rx.RespectCanCollide = true; rx.IgnoreWater = true
local LUGAR = {}
function LUGAR.agua(h, s, p)                                                 -- na beira, com o focinho sobre agua rasa
	for i = 0, 7 do local a = i / 8 * 6.2832; local d = V(math.cos(a), 0, math.sin(a)); local q = p + d * (B.boca[1] + 1) * s.c.k; local _, y = Corpo.livreEm(q, 0.1); if y then local f = Corpo.fundo(V(q.X, p.Y, q.Z), y); if f > 0.3 and f < 5 then return p, p + d * 60 end end end
end
local rc = RaycastParams.new(); rc.FilterType = Enum.RaycastFilterType.Include; rc.IgnoreWater = true
local function gira(p, k)                                                   -- da para dar a volta inteira aqui sem esbarrar?
	local alt = 5 * k + 1.2; for i = 0, 15 do local a = i / 16 * 6.2832; if workspace:Spherecast(p + V(0, alt, 0), 2.6 * k, V(math.cos(a), 0, math.sin(a)) * (B.frente * k + 0.5), rx) then return false end end; return true
end
local function casca(m, p, d)                                                -- quanto a casca que se ve avanca em direcao ao bicho: em baixo (raizes) e na altura da anca
	rc.FilterDescendantsInstances = { m }; local lado = V(-d.Z, 0, d.X); local pe, costas; for _, h in ipairs({ 1.2, 2.6, 4, 5.5, 7 }) do for _, l in ipairs({ -2.6, 0, 2.6 }) do local o = p + V(0, h, 0) + lado * l; local r = workspace:Raycast(o - d * 6, d * 34, rc); if r then local x = r.Distance - 6; if h < 2 then pe = math.min(pe or 99, x) else costas = math.min(costas or 99, x) end end end end; return pe, costas
end
function LUGAR.arvore(h, s, p)                                               -- de costas para um tronco, encostado na casca que se ve (o bloco de colisao e mais fino que ela)
	fora(); rx.FilterDescendantsInstances = lv.FilterDescendantsInstances; local k = s.c.k; local lon, bai = (C.rotina.costas or 6) * k, (C.rotina.costasPe or 5.3) * k; for i = 0, 11 do local a = i / 12 * 6.2832; local d = V(math.cos(a), 0, math.sin(a)); local r = workspace:Raycast(p + V(0, 4, 0), d * 22, rx); local x = r and r.Instance; local m = x and x:FindFirstAncestorWhichIsA("Model")
		if m and x.Size.Magnitude > 13 and r.Normal.Y < 0.35 then local pe, alto = casca(m, p, d); if alto then local ate = math.min(alto - lon, (pe or 99) - bai); if alto - lon - ate < 1.3 and alto > 5 then local q = p + d * ate; local y = Corpo.chao(q, 5, 10); local z = q - d * 12 * k; local y0 = y and math.abs(y - p.Y) < 1.6 and Corpo.livreEm(V(z.X, y, z.Z), 0.1); if y0 and math.abs(y0 - y) < 3 and gira(V(z.X, y0, z.Z), k) then return V(z.X, y0, z.Z), V(q.X, y, q.Z) - d * 60, V(q.X, y, q.Z) end end end end end      -- para antes, vira de costas (virar colado no tronco esbarra) e encosta de re
end
function LUGAR.arbusto(h, s, p)                                              -- com um arbusto na frente do focinho
	local op = OverlapParams.new(); op.MaxParts = 160; for _, x in ipairs(workspace:GetPartBoundsInRadius(p + V(0, 3, 0), 26, op)) do local m = x:FindFirstAncestorWhichIsA("Model"); if (x.Name:find("Arbusto") or m and m.Name:find("Arbusto")) and x.Size.Y < 12 then local d = (x.Position - p) * XZ; if d.Magnitude > 3 then local e = x.Position - d.Unit * (B.boca[1] + 1.4) * s.c.k; local y = Corpo.livreEm(V(e.X, p.Y, e.Z), 0.1); if y and math.abs(y - p.Y) < 3 then return V(e.X, y, e.Z), V(x.Position.X, y, x.Position.Z) + d.Unit * 30 end end end end
end
function H:cenario(s, q)                                                     -- onde fazer essa cena; nil = nao achou
	if not q.em then return s.c.pos, nil, true end; local L = self.mapa.lista; local alc = q.alcance or C.rotina.longe[2]
	for _ = 1, q.em == "agua" and 60 or 26 do local p = self.mapa:pos(L[rng:NextInteger(1, #L)]); if plano(p, s.c.pos) < alc and not alguem(p, 20) then local a, b, re = (LUGAR[q.em] or X.Poderes.lugar[q.em])(self, s, p); if a then return a, b, nil, re end end end
end
function H:cena(s)                                                           -- sorteia uma cena da rotina (Config.rotina.cenas) que caiba na hora e no lugar
	local T, soma = {}, 0; for _, q in ipairs(C.rotina.cenas or {}) do if (not q.hora or (q.hora == "noite") == noite()) and (s.op.k > 0.6 or q.novo) and q.clipe ~= s.ultCena then soma += q.peso; table.insert(T, q) end end
	for _ = 1, 3 do if soma == 0 then return nil end; local r = rng:NextNumber(0, soma); for _, q in ipairs(T) do r -= q.peso; if r <= 0 then local p, olha, aqui, re = self:cenario(s, q); if p then s.ultCena = q.clipe; local c = { tipo = "cena", clipe = q.clipe, laco = q.laco, entra = q.entra, sai = q.sai, dura = q.dura, olha = olha, faz = q.faz, re = re }; if aqui then return c end; return { tipo = "anda", p = p, perto = q.perto or 2.6, vel = q.vel, depois = c } end; break end end end
end
function H:passeio(s)
	local l = C.matilha and s.papel ~= "mae" and self:lider(); if l and l ~= s and U.vivo(l.m) then local q = l.plano and l.plano.p or l.c.pos; for _ = 1, 40 do local g = rng:NextNumber(0, 6.28); local k0 = self.mapa:perto(q + V(math.cos(g), 0, math.sin(g)) * rng:NextNumber(14, 44), 12); local p = k0 and self.mapa:pos(k0); if p and plano(p, q) > 13 and Corpo.livreEm(p, 0.1) and not alguem(p, 20) then local ok = true; for _, o in ipairs(self.membros) do if o ~= s and plano(o.c.pos, p) < 14 then ok = false end end; if ok then return p end end end end      -- a matilha anda junto do lider
	for _ = 1, 40 do local p = self.mapa:sorteio(rng); local d = plano(p, s.c.pos); if d > C.rotina.longe[1] and d < C.rotina.longe[2] and Corpo.livreEm(p, 0.1) and not alguem(p, 20) then local ok = true; for _, o in ipairs(self.membros) do if o ~= s and not novo(o) and plano(o.c.pos, p) < (C.rotina.espaco or 40) then ok = false end end; if ok then return p end end end end
function H:cama(s)                                                           -- onde este aqui dorme
	if X.Poderes.cama then return X.Poderes.cama(self, s) end; local l = C.matilha and s.papel ~= "mae" and self:lider(); if l and l ~= s and U.vivo(l.m) then for _ = 1, 16 do local g = rng:NextNumber(0, 6.28); local p = self:cabe(l.c.pos + V(math.cos(g), 0, math.sin(g)) * rng:NextNumber(13, 34), s, 2.2 * B.frente * s.c.k + 2); if p then s.vaga = p return p end end end; for _ = 1, 6 do local L = self.descanso; if #L == 0 then break end; local q = L[rng:NextInteger(1, #L)]; if plano(q, s.c.pos) < 420 then local p = self:cabe(q + V(rng:NextNumber(-6, 6), 0, rng:NextNumber(-6, 6)), s, 2.2 * B.frente * s.c.k + 4); if p then s.vaga = p return p end end end; return self:cabe(s.c.pos, s, 2 * B.frente * s.c.k)
end
function H:planeja(s)                                                        -- o que fazer agora
	if X.Poderes.planeja then local p = X.Poderes.planeja(self, s); if p then return p end end
	local t = os.clock(); local N = self.ninho; local R = C.rotina; if s.solto then s.solto = nil return { tipo = "olha", ate = t + rng:NextNumber(4, 9) } end; local x = s.antes; local r = rng:NextNumber()
	if s.papel == "filhote" then local mae = self:papel("mae"); if mae and U.vivo(mae.m) then if mae.c.postura then local p = plano(s.c.pos, mae.c.pos) > 34 * s.c.k + 16 and self:cabe(mae.c.pos + (mae.m:GetPivot().RightVector * XZ) * (s.lado or 1) * B.meia * 2.6, s, 5); if p then return { tipo = "anda", p = p, perto = 2, depois = { tipo = "dorme", dura = { 30, 60 } } } end; return { tipo = "dorme", dura = { 30, 60 } } end; return { tipo = "segue", de = mae, lado = s.lado or 1, ate = t + 40 } end end
	if N and s.papel == "mae" then local g = { tipo = "guarda", ate = t + rng:NextNumber(50, 110), olha = N.postoOlha, fora = N.postoOlha }; if plano(s.c.pos, N.posto) > 4 then return { tipo = "anda", p = N.posto, perto = 2.4, depois = g } end; if x == "guarda" and r < 0.5 then s.antes = "deita"; return { tipo = "dorme", dura = { 40, 80 }, postura = C.posturas.Vigia and "Vigia" or "Deitado" } end; s.antes = "guarda"; return g end
	if C.matilha and s.papel ~= "mae" then local l = self:lider(); if l and l ~= s and U.vivo(l.m) and plano(l.c.pos, s.c.pos) > 60 then local p = self:passeio(s); if p then s.antes = "anda"; return { tipo = "anda", p = p, vel = C.trotar } end end end      -- ficou para tras: alcanca o lider
	local sono = (C.rotina.noturno and not noite() or not C.rotina.noturno and noite()) and (R.sonoForte or 0.6) or (R.sonoFraco or 0.12)
	if x ~= "dorme" and r < sono then local p = self:cama(s); if p then s.antes = "dorme"; return { tipo = "anda", p = p, perto = 3, depois = { tipo = "dorme", olha = self.olha } } end end
	if x ~= "olha" and x ~= nil and r > 0.72 then s.antes = "olha" return { tipo = "olha", ate = t + U.entre(R.olha) } end
	if x ~= "cena" then local c = self:cena(s); if c then s.antes = "cena" return c end end
	local p = self:passeio(s); s.antes = "anda"; if p then return { tipo = "anda", p = p, vel = (rng:NextNumber() < 0.3 or C.matilha and plano(p, s.c.pos) > 60) and C.trotar or C.andar } end; return { tipo = "olha", ate = t + 12 }
end
function H:assenta(s)                                                        -- ninguem por perto: ja aparece no lugar, fazendo o que faria
	if s.est == "morto" then return end; if s.est ~= "vida" then s:voltar() end; s.c.postura = nil; s.m:SetAttribute("Postura", nil); s.c:largar(0); s.plano = nil; s.presa = nil; local N = self.ninho; local p, olha; local mae = s.papel == "filhote" and self:papel("mae")
	if N and s.papel == "mae" then p, olha = N.posto, N.postoOlha elseif mae and mae ~= s then for i = 0, 9 do local a = i * 0.7; p = p or self:cabe(mae.c.pos + V(math.cos(a), 0, math.sin(a)) * (B.frente * (mae.c.k + s.c.k) + 3), s, B.frente * s.c.k + 3) end else p = self.toca and (s.papel == "mae" or s.papel == "solitario") and rng:NextNumber() < 0.6 and self:cama(s) or nil end
	if not p then for _ = 1, 25 do local q = self:passeio(s); if q and not alguem(q, C.acorda) then p = q break end end end; if not p then return end
	local c = s.c; if c.parede then c.parede = nil; s.m:SetAttribute("NaParede", nil) end; c.pos = p; c.vel = 0; c.w = 0; c.assentou = nil; local v = olha and (olha - p) * XZ or V(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)); if v.Magnitude > 0.1 then c.yaw = math.atan2(-v.X, -v.Z) end; c:passo(0.01)
end

-- ------------------------------------------------------------------ alguem por perto
function H:limites(s, gente) if not gente then return C.veAnimal, 30, 25, 18 end; if self.ninho and s.papel == "mae" then return math.max(C.ve, C.ninho.guarda + 20), C.ninho.guarda, C.ninho.ataca + 6, C.ninho.ataca end; return C.ve * (s.c.postura == "Deitado" and 0.6 or 1), C.avisa, C.insiste, C.ataca end
function H:distancia(s, a)                                                   -- a mae conta tambem a distancia ate o ovo e ate os filhotes
	local r = U.raizDe(a).Position; local d = plano(s.c.pos, r) - B.raio * s.c.k; if s.papel ~= "mae" then return d end; if self.ninho then d = math.min(d, plano(self.ninho.c0, r)) end
	for _, o in ipairs(self.membros) do if o.papel == "filhote" and plano(o.c.pos, s.c.pos) < 70 then d = math.min(d, plano(o.c.pos, r)) end end; return d
end
function H:risco(s, a, d) if C.soNinho and (a:FindFirstChildOfClass("Humanoid") or U.dono(a)) then return self.ninho and s.papel == "mae" and plano(self.ninho.c0, U.raizDe(a).Position) or 1e9 end; return d end      -- 29/12 (usuario): so ataca perto do ninho ou se apanhar; longe dele so olha
function H:intruso(s)                                                        -- pessoa, animal de alguem ou selvagem grande de outra especie (regra 19). Bicho de caca so quando vira comida
	local mel, md; local function ve(a, gente) local d = self:distancia(s, a); if d < self:limites(s, gente) * (a:GetAttribute("AlcanceNotarMult") or 1) and d < (md or 1e9) and s:pode(a) and (d < 24 or U.enxerga(s, a)) then mel, md = a, d end end
	for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; if ch and U.vivo(ch) and U.raizDe(ch) and plano(U.raizDe(ch).Position, s.c.pos) < 150 then ve(ch, true) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if (U.dono(m) or U.outra(m)) and m:IsDescendantOf(workspace) and m.PrimaryPart and plano(m.PrimaryPart.Position, s.c.pos) < 90 and not m:GetAttribute("Escondido") and not m:GetAttribute("Enterrado") then ve(m, false) end end
	return mel, md
end
function H:olhos(s)                                                          -- 4x por s, cada um por si
	local e = s.est; if e ~= "vida" and e ~= "aviso" or not s.c:livre() and s.c.acao.trava and e == "vida" and not s.c.acao.cena then return end; local a, d = self:intruso(s); local t = os.clock()
	if e == "aviso" then
		if a and a ~= s.alvo and s.papel == "mae" and self.ninho and self:risco(s, a, d) < C.ninho.ataca and not s.c.acao then self.tPessoa = t; s:atacar(a, true); self:chama(a, s) return end      -- encarava uma pessoa e outra chegou perto do ovo
		local x = s.alvo; if not (x and s:pode(x)) then s:voltar() return end; local gente = x:FindFirstChildOfClass("Humanoid") ~= nil; d = self:risco(s, x, self:distancia(s, x)); local _, av, ins, at = self:limites(s, gente); if d > (gente and C.calma or 38) + (self.ninho and s.papel == "mae" and 12 or 0) then s:voltar(); s.solto = true return end
		local fez = s.avisou and t - s.avisou or -1; if d < at and s.t > 0.6 or fez > 0 and d < ins or fez > C.espera and d < av and d < s.dAviso + 4 then self.tPessoa = t; s:atacar(x, true); self:chama(x, s) elseif fez > 11 and d > av then s:voltar(); s.solto = true end return
	end
	if not a then s.visto = nil; self:cacaPerto(s) return end; if t < (s.tCalma or 0) and d > 24 then return end; local gente = a:FindFirstChildOfClass("Humanoid") ~= nil; local _, av = self:limites(s, gente)
	if novo(s) then if d < av * 0.9 then s.alvo = a; s:desperta(); s:postura(nil); s:estado("esconde"); s.plano = nil end return end
	if self:risco(s, a, d) < av then s:avisar(a) return end
	if s.papel == "filhote" then return end; if s.visto ~= a then s.visto = a; s.tVisto = t; s:desperta(); s:postura(nil) end; if t - s.tVisto < 11 then s.plano = { tipo = "olha", olha = U.raizDe(a).Position, ate = t + 2.5, tMexe = t + 9, alerta = true } end      -- longe: para e olha; se a pessoa fica quieta, volta ao que fazia
end
function H:cacaPerto(s)                                                      -- com fome: bicho de caca por perto vira comida
	local t = os.clock(); local K = C.caca; if not K or novo(s) or s.c.postura or t < (s.tFome or 0) or self.ninho and s.papel == "mae" then return end; if not s.tFome then s.tFome = t + rng:NextNumber(20, 90) return end; if K.hora and (K.hora == "noite") ~= noite() then return end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:GetAttribute("Fauna") and a:IsDescendantOf(workspace) and a.PrimaryPart and U.caca(a) and U.vivo(a) and not a:GetAttribute("Voando") then local d = plano(a.PrimaryPart.Position, s.c.pos); if d < K.acha and (d < 30 or U.enxerga(s, a)) and self.mapa:perto(a.PrimaryPart.Position, 30) then s.tFome = t + 120; s:desperta(); s:postura(nil); s:estado("caca"); s.plano = nil; s.presa = a; s.dispara = nil; s.tCorre = t
		if C.matilha then for _, o in ipairs(self:adultos()) do if o ~= s and o.est == "vida" and not (self.ninho and o.papel == "mae") and plano(o.c.pos, s.c.pos) < 110 and o:pode(a) then o.tFome = t + 120; o:desperta(); o:postura(nil); o:estado("caca"); o.plano = nil; o.presa = a; o.dispara = nil; o.tCorre = t end end end return end end end
end

-- ------------------------------------------------------------------ briga: contra uma pessoa, um golpeia de cada vez
function H:vez(s, a)
	local t = os.clock(); local L = self.vezes; local n, m = 0, 0; for i = #L, 1, -1 do local x = L[i]; if not (x.s.m.Parent and U.vivo(x.s.m) and (x.s.est == "luta" or x.s.est == "segura") and x.s.alvo == x.a and t < x.ate) then table.remove(L, i); x.s.tVez = t + 1.2 elseif x.a == a then n += 1 end end
	for _, x in ipairs(L) do if x.s == s then return true end end; for _, o in ipairs(self.membros) do if (o.est == "luta" or o.est == "segura") and o.alvo == a then m += 1 end end; if n >= (a:FindFirstChildOfClass("Humanoid") and not C.matilha and 1 or 2) or t < (s.tVez or 0) and m > 1 then return false end
	local r = U.raizDe(a); local d = r and plano(s.c.pos, r.Position) or 0; for _, o in ipairs(self.membros) do if o ~= s and o.est == "luta" and o.alvo == a and t >= (o.tVez or 0) and r and plano(o.c.pos, r.Position) < d - 6 then return false end end
	table.insert(L, { s = s, a = a, ate = t + 9 }); return true
end
-- 29/12 (usuario: "atacar em bando", como na vida real). Config.matilha: vivem juntos, cercam e dois golpeiam (um pela frente, outro da a volta)
function H:cerco(s, a, R)
	local r = U.raizDe(a); if not r then return nil end; local o0; for _, x in ipairs(self.vezes) do if x.a == a and x.s.est == "luta" and x.s.alvo == a and x.s.m.Parent then o0 = x.s break end end
	local L = {}; for _, o in ipairs(self.membros) do if o.est == "luta" and o.alvo == a then table.insert(L, o) end end; if #L < 2 then return nil end; o0 = o0 or L[1]
	local function ang(o) local q = o.c.pos - r.Position; return math.atan2(q.X, q.Z) end; local a0 = ang(o0); local rel = {}; for _, o in ipairs(L) do rel[o] = o == o0 and 0 or (ang(o) - a0) % (2 * math.pi) end
	table.sort(L, function(x, y) return rel[x] < rel[y] end); local j = table.find(L, s); if not j then return nil end; local g = ((j - 1) / #L * 2 * math.pi - rel[s] + math.pi) % (2 * math.pi) - math.pi; local y = ang(s) + math.clamp(g, -0.8, 0.8)
	return r.Position + V(math.sin(y), 0, math.cos(y)) * R, math.abs(g), s == o0
end
function H:chama(a, s) if not C.matilha then return end; for _, o in ipairs(self:adultos()) do if o ~= s and o.est ~= "luta" and o.est ~= "segura" and o.est ~= "morto" and plano(o.c.pos, s.c.pos) < 130 and o:pode(a) then o.raiva[a] = os.clock() + 30; o:atacar(a) end end end      -- um foi, vao todos
function H:solta(s) for i = #self.vezes, 1, -1 do if self.vezes[i].s == s then table.remove(self.vezes, i); s.tVez = os.clock() + 1.4 end end end
local function ocupado(o) return o.est == "luta" or o.est == "segura" or o.est == "morto" end
function H:ferido(s, fonte)                                                  -- feriram: ele revida; os novos correm; a mae vem defender o filhote e o ovo (Config.unidos: todos os adultos de perto)
	if not fonte or s.est == "recua" and s.t < 1.2 then return end; if U.vivo(s.m) then if novo(s) then if s.est ~= "esconde" then s.alvo = fonte; s:desperta(); s:postura(nil); s:estado("esconde"); s.plano = nil end elseif not ocupado(s) and s:pode(fonte) then s:atacar(fonte) elseif s.est == "luta" then s.solo = nil end end
	for _, o in ipairs(self:adultos()) do if o ~= s and not ocupado(o) and plano(o.c.pos, s.c.pos) < (C.matilha and 170 or 110) and (C.unidos or novo(s) and o.papel == "mae" or (o.papel == "mae" or o.papel == "macho") and s.papel ~= "comum") and o:pode(fonte) then o.raiva[fonte] = os.clock() + 40; o:atacar(fonte) end end
end
function H:alarme(a) for _, s in ipairs(self:adultos()) do if s.papel ~= "comum" and not ocupado(s) and s:pode(a) and (C.mar and s.papel == "mae" or plano(s.c.pos, self.ninho.c0) < 110) then s:atacar(a, true) end end end      -- segurou o ovo: a mae ja vem
function H:roubado(a) self.roubando = true; self.ladrao = a; self.tRoubo = os.clock(); self.semVer = 0; for _, s in ipairs(self:adultos()) do if C.mar and s.papel == "mae" or plano(s.c.pos, self.ninho.c0) < 240 then s.dorme = nil; s.raiva[a] = os.clock() + 60; s.roubo = os.clock() + C.roubo.dura; s.ladrao = a; s.solo = nil; if not ocupado(s) and s:pode(a) then s:atacar(a) end end end end
function H:recuperou() self.roubando = nil; for _, s in ipairs(self.membros) do s.roubo, s.ladrao = nil, nil; if s.est == "luta" then s:voltar() end end end
function H:procura(dt)                                                       -- perderam o ladrao de vista, mas ele ainda esta por ali com o ovo
	local a = self.ladrao; self.semVer += dt; if not (a and U.vivo(a)) or self.semVer > 16 or os.clock() - self.tRoubo > C.roubo.dura then self.roubando = nil; for _, s in ipairs(self.membros) do s.roubo, s.ladrao = nil, nil end return end
	for _, s in ipairs(self.membros) do if s.ladrao == a then if s.est == "luta" or s.est == "segura" then self.semVer = 0 elseif s.c:livre() and s:pode(a) and plano(s.c.pos, U.raizDe(a).Position) < 130 and U.enxerga(s, a) then s.roubo = os.clock() + 60; s:atacar(a) end end end
end
function H:pensar(dt) if self.roubando then self:procura(dt) end; for _, s in ipairs(table.clone(self.membros)) do if not s.dorme then self:olhos(s) end end end      -- ~4x por segundo
return H
end
