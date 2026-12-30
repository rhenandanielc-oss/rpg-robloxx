-- Leao_Mundo/Bando (27/12): a vida do grupo. Leao de verdade passa quase o dia todo na sombra: dorme, lambe a pata, muda de lugar. O lider sobe ao mirante para vigiar; andam juntos,
-- bebem na beira. Com fome (mais no fim da tarde e a noite) os tres maiores saem para cacar: chegam abaixados por lados diferentes, arrancam juntos, comem a presa e voltam a dormir.
-- Alguem por perto: levantam a cabeca; mais perto, um rosna e ruge; quem insiste leva o ataque de dois, um de cada vez. Quem fere um leao ou leva o ovo enfrenta os tres maiores.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local Hora = require(game:GetService("ReplicatedStorage"):WaitForChild("HoraDoMundo"))
local C = require(script.Parent.Config); local Corpo = require(script.Parent.Corpo); local IA = require(script.Parent.IA); local U = IA.util; local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new()
local H = {}; H.__index = H
local function plano(a, b) return ((a - b) * XZ).Magnitude end
-- op: nome, centro, raio, mapa, sombra, mirante (listas de pontos), agua ({p, dir}), zona (ponto do ninho)
function H.novo(op) local h = setmetatable(op, H); h.membros = {}; h.est = "calma"; h.tEst = 0; h.dorme = true; h.vezes = {}; h.lugar = { p = op.sombra[1], tipo = "descansa" }; h.ate = 60; h.fome = rng:NextNumber(0, 60); h.tFome = U.entre(C.caca.tempo); h.tPessoa = os.clock() + 60; return h end
function H:entra(s) s.H = self; table.insert(self.membros, s); table.sort(self.membros, function(a, b) return a.op.k > b.op.k end) end
function H:sai(s) local i = table.find(self.membros, s); if i then table.remove(self.membros, i) end; self:solta(s); if self.quemAvisa == s then self.quemAvisa = nil end; if self.est == "andar" and #self.membros > 0 then self:chegou(true) end end
function H:lider() return self.membros[1] end
function H:meio() local p, n = V(), 0; for _, s in ipairs(self.membros) do p += s.c.pos; n += 1 end; return n > 0 and p / n or self.centro end
function H:grandes() local L = {}; for _, s in ipairs(self.membros) do if s.op.k >= C.luta then table.insert(L, s) end end; if #L == 0 then for _, s in ipairs(self.membros) do if s.op.k >= 0.6 then table.insert(L, s) break end end end; return L end
function H:muda(e) if self.est ~= e then self.est = e; self.tEst = 0 end end
function H:lutando() local n = 0; for _, s in ipairs(self.membros) do if s.est == "luta" then n += 1 end end; return n end

-- ------------------------------------------------------------------ lugares
local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude
function H:cabe(p, r, s)                                                     -- da para ficar aqui? chao firme e seco, sem arvore/pedra e longe dos outros
	local k = self.mapa:perto(p, 14); if not k then return false end; local y = Corpo.livreEm(V(p.X, self.mapa.y[k], p.Z), 0.07); if not y then return false end
	for _, o in ipairs(self.membros) do if o ~= s then local q = o.vagaP or o.c.pos; if plano(q, p) < r + 11 * o.op.k or plano(o.c.pos, p) < r + 8 * o.op.k then return false end end end
	if self.ninho and plano(self.ninho.c0, p) < 13 + r then return false end
	lv.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild(C.pasta) or workspace.Terrain }; if #workspace:GetPartBoundsInRadius(V(p.X, y + 6, p.Z), math.min(r, 7), lv) > 0 then return false end
	return V(p.X, y, p.Z)
end
function H:vaga(s, L)                                                       -- lugar dele no grupo: na sombra, uns perto dos outros (o filhote junto da femea)
	s.vagaP = nil; local k = s.op.k; local base, r0, r1 = L.p, 0, 30; if s.papel == "filhote" then local m = self.membros[2] or self.membros[1]; if m and m ~= s then base, r0, r1 = m.vagaP or m.c.pos, 12, 26 end end
	for i = 1, 70 do local a = rng:NextNumber(0, 6.2832); local r = r0 + (r1 - r0) * math.sqrt(rng:NextNumber()) * (0.5 + i / 70); local p = self:cabe(base + V(math.cos(a) * r, 0, math.sin(a) * r), 1.5 + 11 * k, s); if p then s.vagaP = p return p end end
	for _ = 1, 50 do local a = rng:NextNumber(0, 6.2832); local p = self:cabe(base + V(math.cos(a), 0, math.sin(a)) * rng:NextNumber(r1, r1 + 45), 1.5 + 11 * k, s); if p then s.vagaP = p return p end end
	local q = self.mapa:perto(base, 60); q = q and self.mapa:pos(q); s.vagaP = q; return q
end
function H:beira(s, i, L)                                                   -- na beira da agua, lado a lado, com o focinho na agua
	local d = L.dir; local lt = V(-d.Z, 0, d.X); local k = s.op.k
	for _, t in ipairs({ 0, 1, 2 }) do local lado = (i % 2 == 0 and 1 or -1) * (math.ceil((i - 1) / 2) + t * 3) * 12; if i == 1 and t == 0 then lado = 0 end
		for f = -70, 40, 2 do local q = L.p + lt * lado + d * f; local y = Corpo.chao(V(q.X, L.p.Y, q.Z), 18, 34); if y then local a = Corpo.fundo(V(q.X, L.p.Y, q.Z), y); if a > 0.25 then local p = q - d * 13.4 * k; local y2 = Corpo.livreEm(V(p.X, y, p.Z), 0.16 * k); if a < 3.4 and y2 and math.abs(y2 - y) < 5 and Corpo.livreEm(V(p.X, y2, p.Z) - d * 8 * k, 0.1) then s.vagaP = V(p.X, y2, p.Z) return s.vagaP, V(q.X, y2, q.Z) + d * 20 end; break end end end
	end
end
function H:mesa(s, i, L)                                                     -- em volta da presa caida, focinho nela
	local k = s.op.k; for t = 0, 11 do local a = (L.giro or 0) + (i - 1) * 2.1 + t * 0.52; local n = V(math.cos(a), 0, math.sin(a)); local p = L.p + n * (13.6 * k + (L.meia or 1.5)); local y = Corpo.livreEm(p, 0.12); if y and math.abs(y - L.p.Y) < 4 then local ok = true
		for _, o in ipairs(self.membros) do if o ~= s and o.vagaP and plano(o.vagaP, p) < 9.5 * (k + o.op.k) * 0.62 then ok = false break end end; if ok then s.vagaP = V(p.X, y, p.Z) return s.vagaP, L.p end end end
end
function H:distribui(urgente)                                               -- manda cada um para a vaga dele no lugar da vez
	local L = self.lugar; for _, s in ipairs(self.membros) do s.vagaP = nil; s.c.come = L.tipo == "come" and L.presa or nil end
	for i, s in ipairs(self.membros) do if s.est == "bando" then
		local o = { faz = "descansa", urgente = urgente, vel = L.tipo == "come" and C.trotar or nil }
		if L.tipo == "bebe" then local p, olha = self:beira(s, i, L); if p then o.p, o.olha, o.faz = p, olha, "bebe" end
		elseif L.tipo == "come" and i <= 5 then local p, olha = self:mesa(s, i, L); if p then o.p, o.olha, o.faz = p, olha, "come" end
		elseif L.tipo == "vigia" and i == 1 then o.p, o.faz = self:cabe(L.p, 6, s) or L.p, "vigia"; o.olha = o.p + (L.olha and (L.olha - o.p) * XZ or V(1, 0, 0)).Unit * 80; s.vagaP = o.p end
		if self.ninho and i == 2 then o.p, o.faz, o.olha = self.ninho.posto, "vigia", self.ninho.postoOlha; s.vagaP = o.p end      -- com ninho: a femea fica de guarda ao lado dele
		if not o.p then o.p = self:vaga(s, L) or s.c.pos end; if o.faz == "descansa" then local v = (o.p - L.p) * XZ; o.olha = o.p + (v.Magnitude > 1 and v.Unit or V(1, 0, 0)) * 40 + V(rng:NextNumber(-14, 14), 0, rng:NextNumber(-14, 14)) end      -- deitados olhando para fora
		s.ordem = o; s.noLugar = false; s.faz = nil; s.rota = nil; s.t0olha = nil
	end end
end
local function longeDe(L, p, min) local R = {}; for _, x in ipairs(L) do if plano(x, p) > min then table.insert(R, x) end end; return R end
function H:escolhe()
	local N = self.ninho; local m = self:meio()
	if N then for _ = 1, 20 do local a = rng:NextNumber(0, 6.28); local p = self.mapa:perto(N.c0 + V(math.cos(a), 0, math.sin(a)) * rng:NextNumber(26, 44), 14); if p then return { p = self.mapa:pos(p), tipo = "descansa" } end end; return { p = N.c0, tipo = "descansa" } end
	local r = rng:NextNumber(); if self.ultimo ~= "bebe" and #self.agua > 0 and (r < 0.24 or (self.semAgua or 0) >= 3) then self.semAgua = 0; local a = self.agua[rng:NextInteger(1, #self.agua)]; return { p = a.p, dir = a.dir, tipo = "bebe" } end
	self.semAgua = (self.semAgua or 0) + 1; if r > 0.74 and self.ultimo ~= "vigia" and #self.mirante > 0 then local a = self.mirante[rng:NextInteger(1, #self.mirante)]; return { p = a.p, olha = a.olha, tipo = "vigia" } end
	local L = longeDe(self.sombra, m, 40); if #L == 0 then L = self.sombra end; return { p = L[rng:NextInteger(1, #L)], tipo = "descansa" }
end
function H:partir(L)                                                        -- vai todo mundo para outro lugar, atras do lider
	self.ultimo = self.lugar.tipo; self.lugar = L; local l = self:lider(); if not l then return end; if plano(l.c.pos, L.p) < 34 then self:chegou() return end
	local function costas(s) local o = s.ordem; return (self.ultimo == "bebe" or self.ultimo == "come") and s.noLugar and o and (o.faz == "bebe" or o.faz == "come") and 22 * s.c.k or nil end; local fila = 0
	self:muda("andar"); self.trilha = { l.c.pos }; l:rumar(L.p); l.ordem = { tipo = "guia", p = L.p, vel = C.andar, recua = costas(l) }
	for i, s in ipairs(self.membros) do s.vagaP = nil; s.c.come = nil; if s ~= l and s.est == "bando" then local n = i - 2; s.ordem = { tipo = "segue", p = s.c.pos, vel = C.andar, tras = s.papel == "filhote" and 34 or 23 + n * 13, lado = s.papel == "filhote" and 3 or (n % 2 == 0 and 1 or -1) * rng:NextNumber(5, 9), recua = costas(s) }; if s.ordem.recua then fila += 1; s.ordem.espera = fila * 5 else s.ordem.espera = rng:NextNumber(0.5, 5) end end end
end
local DURA = { descansa = { 90, 200 }, vigia = { 60, 120 }, bebe = { 30, 48 } }
function H:chegou(desiste) local L = self.lugar; if desiste then local l = self:lider(); if l then L.p = l.c.pos; L.tipo = "descansa" end end; self:muda(L.tipo); self.ate = L.tipo == "come" and U.entre(C.caca.come) or U.entre(DURA[L.tipo] or DURA.descansa); self:distribui() end
function H:seguindo(dt)
	local l = self:lider(); local T = self.trilha; if not (l and T) then return end; if plano(T[#T], l.c.pos) > 3 then table.insert(T, l.c.pos); if #T > 60 then table.remove(T, 1) end end
	local atras = 0
	for _, s in ipairs(self.membros) do local o = s.ordem; if o and o.tipo == "segue" and s.est == "bando" then
		o.espera -= dt; local falta = o.tras; local p, dir = l.c.pos, l.c:frente(); for i = #T, 1, -1 do local d = plano(T[i], p); if d > 0.5 then dir = ((p - T[i]) * XZ).Unit end; if d >= falta then p = p + (T[i] - p) * (falta / d); falta = 0; break end; falta -= d; p = T[i] end
		local d0 = plano(s.c.pos, l.c.pos); atras = math.max(atras, d0 - o.tras)
		if o.espera <= 0 then local q = p + V(-dir.Z, 0, dir.X) * o.lado; if falta > 0 then q = s.c.pos + (q - s.c.pos) * 0.001 end; o.p0 = falta <= 0 or nil; o.p = q + dir * 5; local d = plano(s.c.pos, q); o.vel = d > 36 and C.trotar or math.clamp(l.c.vel + (d - 6) * 0.3, 2.4, C.andar * 1.7) end
	end end
	if l.ordem and l.ordem.tipo == "guia" then l.ordem.espera = atras > (l.ordem.espera and 24 or 50) or nil end
end

-- ------------------------------------------------------------------ caca
function H:procuraPresa()                                                     -- presa de verdade por perto; sem ela, um bufalo novo longe do meio da manada; e, as vezes, uma pessoa sozinha
	local m = self:meio(); local mel, md; local function ve(a, p, custo) local d = plano(p, m) + custo; if d < C.caca.acha and d > 40 and plano(p, self.centro) < self.raio + 50 and (not md or d < md) then mel, md = a, d end end
	for _, a in ipairs(CS:GetTagged("Presa")) do if a:IsDescendantOf(workspace) and a.PrimaryPart and U.vivo(a) and not a:GetAttribute("Miudo") and (not U.dono(a)) then ve(a, a.PrimaryPart.Position, a:GetAttribute("Fraco") and -20 or 0) end end
	if not mel then for _, a in ipairs(CS:GetTagged("BufaloSelvagem")) do if a.PrimaryPart and a:IsDescendantOf(workspace) and U.vivo(a) and (a:GetAttribute("Escala") or 1) < 0.72 then local p = a.PrimaryPart.Position; for _, q in ipairs(Players:GetPlayers()) do local r = q.Character and q.Character:FindFirstChild("HumanoidRootPart"); if r and plano(r.Position, p) < 210 then ve(a, p, 60) break end end end end end
	if os.clock() > self.tPessoa and rng:NextNumber() < C.caca.pessoa then for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; local r = ch and U.vivo(ch) and U.raizDe(ch); local l = self:lider(); if r and l:pode(ch) and not (ch:FindFirstChildOfClass("Humanoid").Sit) and plano(r.Position, m) > C.ve + 20 then local so = true; for _, o in ipairs(Players:GetPlayers()) do local x = o ~= q and o.Character and o.Character:FindFirstChild("HumanoidRootPart"); if x and plano(x.Position, r.Position) < 60 then so = false end end; if so and plano(r.Position, m) < C.caca.acha and plano(r.Position, self.centro) < self.raio then self.tPessoa = os.clock() + C.caca.pessoaEspera; return ch, true end end end end
	return mel
end
function H:cacada(a, gente)
	local L = self:grandes(); if gente and #L > 2 then L = { L[1], L[2] } end; if self.ninho then table.remove(L, 2) end; if #L == 0 then return end; self.presa, self.arranca, self.tCacada = a, nil, os.clock(); self:muda("caca")
	for i, s in ipairs(L) do s.noLugar = nil; s:cacar(a, i == 1 and 0 or i == 2 and 0.95 or -0.95) end
end
function H:cacaFim()                                                         -- escapou, ou nao deu
	if self.est ~= "caca" then return end; self.presa, self.arranca = nil, nil; self.fome = self.tFome * 0.45; self:muda("descansa"); for _, s in ipairs(self.membros) do if s.est == "caca" then s:voltar() end end; self.lugar = { p = self:sombraPerto(), tipo = "descansa" }; self.ate = U.entre(DURA.descansa); self:distribui()
end
function H:sombraPerto() local l = self:lider(); if self.ninho then return self:escolhe().p end; local mel, md; for _, p in ipairs(self.sombra) do local d = plano(p, l.c.pos); if not md or d < md then mel, md = p, d end end; return mel end
function H:abateu(a, s)                                                      -- a presa caiu: todos comem, os novos tambem
	if self.est ~= "caca" then return end; self.presa, self.arranca = nil, nil; self.fome = 0; self.tFome = U.entre(C.caca.tempo) * 1.6; local p = a:GetPivot().Position; local y = Corpo.chao(p, 8, 20) or p.Y; local e = a:GetExtentsSize(); for _, x in ipairs(self.membros) do if x.est == "caca" then x:voltar() end end
	self.lugar = { p = V(p.X, y, p.Z), tipo = "come", presa = a, meia = math.clamp(math.min(e.X, e.Z) * 0.35, 0.8, 4), giro = math.atan2(s.c.pos.Z - p.Z, s.c.pos.X - p.X) }; self:muda("come"); self.ate = U.entre(C.caca.come); a:SetAttribute("Abatida", true); self:distribui()
end
function H:deuBote(a) self.presa, self.arranca = nil, nil; for _, s in ipairs(self.membros) do if s.est == "caca" then s:atacar(a, true) end end; self.alvo = a; self:muda("ataque") end

-- ------------------------------------------------------------------ alguem por perto
function H:limites(a) if not Players:GetPlayerFromCharacter(a) then return C.veAnimal, 30, 26, 19 end; if self.ninho then return math.max(C.ve, C.ninho.guarda + 30), C.ninho.guarda, C.ninho.ataca + 6, C.ninho.ataca end; return C.ve, C.avisa, C.insiste, C.ataca end
function H:distancia(a)                                                      -- ate o leao mais perto (ou o ninho)
	local r = U.raizDe(a); if not r then return 1e9 end; local md, mel = 1e9, nil; for _, s in ipairs(self.membros) do local d = plano(s.c.pos, r.Position) - 6 * s.op.k; if d < md then md, mel = d, s end end; if self.ninho then md = math.min(md, plano(self.ninho.c0, r.Position)) end; return md, mel
end
function H:intruso()                                                         -- pessoa ou animal de alguem. Outros selvagens so entram na conta quando mexem com eles (ou quando viram caca)
	local l = self:lider(); if not l then return nil end; local mel, md, perto = nil, 1e9, nil
	local function ve(a) local lim = self:limites(a); local d, s = self:distancia(a); if d < lim and d < md and s and l:pode(a) and (d < 30 or U.enxerga(s, a) or U.enxerga(l, a)) then mel, md, perto = a, d, s end end
	for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; if ch and U.vivo(ch) and U.raizDe(ch) and plano(U.raizDe(ch).Position, self:meio()) < 190 then ve(ch) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if U.dono(m) and m:IsDescendantOf(workspace) and m.PrimaryPart and plano(m.PrimaryPart.Position, self:meio()) < 120 and not m:GetAttribute("Escondido") then ve(m) end end
	return mel, md, perto
end
function H:encara(a)                                                        -- longe: so levantam a cabeca. Perto: os grandes levantam e ficam na frente; os novos recuam
	local q = U.raizDe(a).Position; local m = self:meio(); local v = (q - m) * XZ; v = v.Magnitude > 1 and v.Unit or V(0, 0, 1); local lt = V(-v.Z, 0, v.X); local D = self:grandes(); local n = 0; local av = self.est == "aviso"
	for _, s in ipairs(self.membros) do if s.est == "bando" then local i = table.find(D, s); local o = { p = s.c.pos, faz = "olha", olha = q, solto = 6, urgente = av or nil, levanta = av }; if s.c.postura == "Dormir" then s:postura("Deitado") end
		if av then if i then if s ~= self.quemAvisa and not (self.ninho and i == 2) then local p = self:cabe(m + v * 13 + lt * (i % 2 == 0 and 1 or -1) * 15, 6, s); if p then o.p = p; o.vel = C.trotar * 0.7; s.vagaP = p end end else n += 1; local p = self:cabe(m - v * (15 + n * 6) + lt * (n - 2) * 12, 5 * s.op.k + 2, s); if p then o.p = p; o.vel = C.trotar; o.solto = nil; s.vagaP = p end end end
		s.ordem = o; s.noLugar = o.p == s.c.pos; s.rota = nil; s.faz = nil end end
end
function H:olhos(dt)                                                        -- 4x por s: decide entre calma, alerta e aviso
	local a, d = self:intruso(); local e = self.est; if self.acost then self.acost.t -= dt; if self.acost.t < 0 or a ~= self.acost.a or d < self.acost.d - 14 then self.acost = nil end end
	local cal = a and Players:GetPlayerFromCharacter(a) and C.calma or 36
	if e == "alerta" or e == "aviso" then
		if not a or e == "aviso" and d > cal + (self.ninho and 14 or 0) then self:acalma() return end; local _, av, ins, at = self:limites(a)
		if a ~= self.visto then self.visto = a; self:encara(a) end; for _, s in ipairs(self.membros) do if s.est == "bando" and s.ordem and s.ordem.faz == "olha" then s.ordem.olha = U.raizDe(a).Position end end
		if e == "alerta" then
			if d < av then self:muda("aviso"); self:encara(a) elseif self.tEst > 11 and d > av + 6 then self.acost = { a = a, d = d, t = 60 }; self:acalma() end      -- quem fica longe e quieto: eles voltam a dormir
		else
			local w = self.quemAvisa; if not (w and U.vivo(w.m) and w.est == "aviso") then local md; w = nil; for _, s in ipairs(self:grandes()) do if s.est == "bando" then local x = plano(s.c.pos, U.raizDe(a).Position); if not md or x < md then w, md = s, x end end end; if w then self.quemAvisa = w; w:avisar(a); self.tAviso = 0; self.dAviso = d end return end
			self.tAviso += dt; local fez = w.avisou and os.clock() - w.avisou or -1; w.alvo = a
			if d < at and self.tAviso > 0.6 or fez > 0 and d < ins or fez > C.espera and d < av and d < self.dAviso + 4 then self:investir(a, 9, w) end      -- insistiu: 29/12 vai o bando todo (cercam; dois golpeiam de cada vez)
		end
	elseif e ~= "defesa" and e ~= "ataque" and a and not self.acost and (e ~= "caca" or a ~= self.presa and d < 30) then
		if e == "caca" then for _, s in ipairs(self.membros) do if s.est == "caca" then s:voltar() end end; self.presa = nil end; self.visto = a; self:muda(d < select(2, self:limites(a)) and "aviso" or "alerta"); self:encara(a) end
end
function H:acalma()                                                         -- passou: volta ao que fazia
	for _, s in ipairs(self.membros) do if s.est == "aviso" then s:voltar() end end; self.visto, self.quemAvisa, self.alvo = nil, nil, nil; if self.lugar.tipo ~= "come" or not (self.lugar.presa and self.lugar.presa.Parent) then self.lugar = { p = plano(self:meio(), self.lugar.p) > 55 and self:sombraPerto() or self.lugar.p, tipo = "descansa" } end
	self:muda(self.lugar.tipo); self.ate = rng:NextNumber(40, 90)
	for _, s in ipairs(self.membros) do if s.est == "bando" and s.c.postura and plano(s.c.pos, self.lugar.p) < 60 and self.lugar.tipo == "descansa" then s.vagaP = s.c.pos; s.ordem = { p = s.c.pos, faz = "descansa" }; s.noLugar = true; s.faz = { ate = os.clock() + rng:NextNumber(4, 12) }; s.quieto = true else s.quieto = nil end end      -- quem nem se levantou continua deitado onde esta
	for _, s in ipairs(self.membros) do if s.est == "bando" and not s.quieto then local p = self:vaga(s, self.lugar) or s.c.pos; s.ordem = { p = p, faz = "descansa", olha = p + (p - self.lugar.p) * XZ * 3 + V(1, 0, 0) }; s.noLugar, s.faz, s.rota = false, nil, nil end end
	if self.lugar.tipo == "come" or self.ninho then self:distribui() end
end

-- ------------------------------------------------------------------ briga: um golpeia de cada vez (dois, contra animal), os outros rodam em volta
function H:vez(s, a)
	local t = os.clock(); local L = self.vezes; local n, m = 0, 0; for i = #L, 1, -1 do local x = L[i]; if not (x.s.m.Parent and U.vivo(x.s.m) and x.s.est == "luta" and x.s.alvo == x.a and t < x.ate) then table.remove(L, i); x.s.tVez = t + 1.4 elseif x.a == a then n += 1 end end; for _, o in ipairs(self.membros) do if o.est == "luta" and o.alvo == a then m += 1 end end      -- cada alvo tem a fila dele
	for _, x in ipairs(L) do if x.s == s then return true end end; do local r = U.raizDe(a); if r and plano(s.c.pos, r.Position) < 22 * s.c.k + 4 then for i = #L, 1, -1 do local x = L[i]; if x.a == a and plano(x.s.c.pos, r.Position) > 34 and not x.s.c.salto then table.remove(L, i); x.s.tVez = t + 1; n -= 1 end end end end      -- quem ficou para tras passa a vez a quem ja encostou
	 if n >= 2 or t < (s.tVez or 0) and m > 1 then return false end
	local r = U.raizDe(a); local d = r and plano(s.c.pos, r.Position) or 0; for _, o in ipairs(self.membros) do if o ~= s and o.est == "luta" and o.alvo == a and t >= (o.tVez or 0) and r and plano(o.c.pos, r.Position) < d - 6 then local ja = false; for _, x in ipairs(L) do if x.s == o then ja = true end end; if not ja then return false end end end
	table.insert(L, { s = s, a = a, ate = t + 9 }); return true
end
-- 29/12 (usuario: "atacar em bando", como na vida real): espalha quem luta em volta do alvo. Devolve para onde ir, quanto falta girar e se este e o da frente
function H:cerco(s, a, R)
	local r = U.raizDe(a); if not r then return nil end; local o0; for _, x in ipairs(self.vezes) do if x.a == a and x.s.est == "luta" and x.s.alvo == a and x.s.m.Parent then o0 = x.s break end end
	local L = {}; for _, o in ipairs(self.membros) do if o.est == "luta" and o.alvo == a then table.insert(L, o) end end; if #L < 2 then return nil end; o0 = o0 or L[1]
	local function ang(o) local q = o.c.pos - r.Position; return math.atan2(q.X, q.Z) end; local a0 = ang(o0); local rel = {}; for _, o in ipairs(L) do rel[o] = o == o0 and 0 or (ang(o) - a0) % (2 * math.pi) end
	table.sort(L, function(x, y) return rel[x] < rel[y] end); local j = table.find(L, s); if not j then return nil end; local g = ((j - 1) / #L * 2 * math.pi - rel[s] + math.pi) % (2 * math.pi) - math.pi; local y = ang(s) + math.clamp(g, -0.8, 0.8)
	return r.Position + V(math.sin(y), 0, math.cos(y)) * R, math.abs(g), s == o0
end
function H:solta(s) for i = #self.vezes, 1, -1 do if self.vezes[i].s == s then table.remove(self.vezes, i); s.tVez = os.clock() + 1.6 end end end
function H:investir(a, n, primeiro) self.alvo = a; self.visto, self.quemAvisa = nil, nil; self:muda("ataque"); local L = self:grandes(); local r = U.raizDe(a); table.sort(L, function(x, y) if x == primeiro or y == primeiro then return x == primeiro and y ~= primeiro end return plano(x.c.pos, r.Position) < plano(y.c.pos, r.Position) end); for i = 1, math.min(n, #L) do if L[i]:pode(a) then L[i]:atacar(a, true) end end; if n > 2 then self:correm(a) end end
function H:correm(a)                                                        -- quem nao luta corre para longe
	local r = U.raizDe(a); local m = self:meio(); local v = r and (m - r.Position) * XZ or V(1, 0, 0); v = v.Magnitude > 1 and v.Unit or V(1, 0, 0); local p; local max = self.ninho and { 60, 45 } or { 110, 85, 60, 45 }
	for _, d in ipairs(max) do for _, g in ipairs({ 0, 0.5, -0.5, 1, -1, 1.5, -1.5 }) do local q = m + CFrame.Angles(0, g, 0):VectorToWorldSpace(v) * d; local k = self.mapa:perto(q, 16); if k and plano(q, self.centro) < self.raio + 40 then p = self.mapa:pos(k) break end end; if p then break end end
	p = p or m; for _, s in ipairs(self.membros) do if s.op.k < C.luta and s.est ~= "luta" then local q = self:cabe(p + V(rng:NextNumber(-14, 14), 0, rng:NextNumber(-14, 14)), 5, s) or p; s:fugir(q, 13 + 9 * s.op.k) end end
end
function H:defender(a, roubo)
	if not (a and a.Parent) then return end; self.alvo = a; self.visto = nil; self.quemAvisa = nil; self.presa, self.arranca = nil, nil; local nova = self.est ~= "defesa"; self:muda("defesa")
	for _, s in ipairs(self:grandes()) do s.raiva[a] = os.clock() + 40; if roubo then s.roubo = os.clock() + C.roubo.dura; s.ladrao = a end; if s.est ~= "luta" and s:pode(a) then s:atacar(a) end; s.solo = nil end
	if nova then self:correm(a) end
end
function H:ferido(s, fonte)                                                 -- feriram um deles
	if not fonte or not self:lider() then return end; if self.roubando then for _, x in ipairs(self.membros) do if x.est == "luta" then return end end end
	if self.est == "caca" and fonte:GetAttribute("Selvagem") then if s.est == "caca" then for _, x in ipairs(self.membros) do if x.est == "caca" then x.levou = (x.levou or 0) + 1 end end; if s.m:GetAttribute("Vida") < s.m:GetAttribute("VidaMax") * 0.72 then self:cacaFim() end end return end      -- a manada defendeu a cria: com a pele em jogo eles largam
	if self.est ~= "defesa" or self.alvo ~= fonte then local t = os.clock(); if self.est ~= "defesa" or t > (self.tNovo or 0) then self.tNovo = t + 3; self:defender(fonte) end end
end
function H:recebeu(s) if self.est == "andar" then s.ordem = { p = self:vaga(s, { p = self:meio() }) or s.c.pos, faz = "descansa" } else local p = self:vaga(s, self.lugar) or s.c.pos; s.ordem = { p = p, faz = "descansa", olha = p + (p - self.lugar.p) * XZ * 3 + V(1, 0, 0), vel = C.trotar } end; s.noLugar = false; s.rota = nil; if self.ninho and s == self.membros[2] then s.ordem = { p = self.ninho.posto, faz = "vigia", olha = self.ninho.postoOlha, vel = C.trotar } end end
function H:alarme(a) if self.est == "defesa" then return end; self:investir(a, 2) end      -- segurou o ovo: os dois mais perto ja vem
function H:roubado(a) self.roubando = true; self.ladrao = a; self.tRoubo = os.clock(); self.semVer = 0; for _, s in ipairs(self:grandes()) do s.solo = nil end; self:defender(a, true) end
function H:recuperou() self.roubando = nil; for _, s in ipairs(self.membros) do s.roubo, s.ladrao = nil, nil; if s.est == "luta" then s:voltar() end end end
function H:procura(dt)                                                       -- perderam o ladrao de vista, mas ele ainda esta por ali com o ovo (true = ainda procurando)
	local a = self.ladrao; self.semVer = (self.semVer or 0) + dt
	if a and U.vivo(a) and self.semVer < 14 and os.clock() - (self.tRoubo or 0) < C.roubo.dura then local t = os.clock(); if t > (self.tVe or 0) then self.tVe = t + 2; for _, s in ipairs(self:grandes()) do if s:pode(a) and plano(s.c.pos, U.raizDe(a).Position) < 130 and U.enxerga(s, a) then self.semVer = 0; self:defender(a, true) break end end end return true end
	self.roubando = nil; for _, s in ipairs(self.membros) do s.roubo, s.ladrao = nil, nil end; return false
end

-- ------------------------------------------------------------------ relogio do grupo
function H:pensar(dt)                                                       -- ~4x por segundo
	if #self.membros == 0 then return end; self.tEst += dt; local e = self.est; local h = Hora(); self.fome += dt * ((h > 16.5 or h < 7.5) and 1.7 or 1)
	if e == "defesa" or e == "ataque" then
		if self:lutando() == 0 then if self.roubando and self:procura(dt) then return end; for _, s in ipairs(self.membros) do if s.est == "foge" or s.est == "aviso" or s.est == "caca" then s:voltar() end end; self.acost = nil; self.lugar = { p = self:sombraPerto(), tipo = "descansa" }; self.alvo = nil; self:muda("descansa"); self.ate = rng:NextNumber(50, 110); self:distribui() end return
	end
	self:olhos(dt); e = self.est; if e == "alerta" or e == "aviso" or e == "ataque" or e == "defesa" then return end
	if e == "caca" then local n = 0; for _, s in ipairs(self.membros) do if s.est == "caca" then n += 1 end end; if n == 0 or os.clock() - self.tCacada > 95 then self:cacaFim() end return end
	if e == "andar" then self:seguindo(dt); if self.tEst > 150 then self:chegou(true) end return end
	if e == "come" then local L = self.lugar; local foi = not (L.presa and L.presa.Parent); if self.tEst > self.ate or foi then if not foi then L.presa:SetAttribute("Consumida", true) end; self:partir({ p = self:sombraPerto(), tipo = "descansa" }) end return end      -- comeram: sobra pouco, e a carcaca some
	if self.fome > self.tFome and self.tEst > 14 then self.fome = self.tFome * 0.75; local a, gente = self:procuraPresa(); if a then self:cacada(a, gente) return end end
	if self.tEst > self.ate then
		local ocup = false; for _, s in ipairs(self.membros) do if s.c.acao and s.c.acao.trava then ocup = true end end; if ocup and self.tEst < self.ate + 25 then return end
		local alguem = false; for _, s in ipairs(self.membros) do if s.c.postura then alguem = true; if not s.tSobe then s.tSobe = os.clock() + rng:NextNumber(0, 6) elseif os.clock() > s.tSobe then s.tSobe = nil; s.ordem = { p = s.c.pos, faz = "olha", olha = s.c:lugar(20), levanta = true }; s:postura(nil) end end end; if alguem then return end; self:partir(self:escolhe())      -- levantam um de cada vez e so entao o bando sai
	end
end
function H:assentar()                                                        -- sem ninguem por perto: coloca todos ja no lugar, a maioria deitada
	for _, s in ipairs(self.membros) do if s.est ~= "morto" then if s.est ~= "bando" then s:voltar() end; s.c.postura = nil; s.m:SetAttribute("Postura", nil) end end; self.presa = nil; if self.lugar.tipo == "come" then self.lugar.tipo = "descansa" end; self:muda(self.lugar.tipo); self.ate = rng:NextNumber(50, 160); self:distribui()
	for _, s in ipairs(self.membros) do local o = s.ordem; if o and o.p then s.c.pos = o.p; s.c.vel = 0; s.c.assentou = nil; s.noLugar = true; s.faz = { ate = os.clock() + rng:NextNumber(3, 16) }; local v = o.olha and (o.olha - o.p) * XZ; if v and v.Magnitude > 1 then s.c.yaw = math.atan2(-v.X, -v.Z) end; s.c:passo(0.01); if o.faz == "descansa" and rng:NextNumber() < 0.7 then s:postura(rng:NextNumber() < 0.45 and s.papel ~= "lider" and "Dormir" or "Deitado") end end end
end
return H
