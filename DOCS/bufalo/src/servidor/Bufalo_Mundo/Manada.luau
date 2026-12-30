-- Bufalo_Mundo/Manada (27/12): o grupo. Escolhe onde pastar, beber e deitar; o lider vai na frente e os outros seguem a trilha dele, com o filhote no meio.
-- Alguem por perto: a manada para e olha; os grandes ficam entre a pessoa e o filhote; o mais proximo avisa (bufa, raspa o casco, muge). Quem insiste leva a carga dele.
-- Quem fere um bufalo ou leva o ovo enfrenta os 2 ou 3 maiores juntos; os outros correm com o filhote (decisao do usuario, 27/12).
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService")
local C = require(script.Parent.Config); local Corpo = require(script.Parent.Corpo); local IA = require(script.Parent.IA); local U = IA.util; local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new()
local H = {}; H.__index = H
local function plano(a, b) return ((a - b) * XZ).Magnitude end
-- op: nome, centro, raio, mapa, pasto, descanso (listas de pontos), agua ({p, dir}), filhotes (ponto)
function H.novo(op) local h = setmetatable(op, H); h.membros = {}; h.est = "calma"; h.tEst = 0; h.t = 0; h.dorme = true; h.tCarga = 0; h.lugar = { p = op.filhotes, tipo = "pasta" }; h.ate = 40; return h end
function H:entra(s) s.H = self; table.insert(self.membros, s); table.sort(self.membros, function(a, b) return a.op.k > b.op.k end) end
function H:sai(s) local i = table.find(self.membros, s); if i then table.remove(self.membros, i) end; if self.carrega == s then self.carrega = nil end; if self.quemAvisa == s then self.quemAvisa = nil end; if self.est == "andar" and #self.membros > 0 then self:chegou(true) end end
function H:lider() return self.membros[1] end
function H:meio() local p, n = V(), 0; for _, s in ipairs(self.membros) do p += s.c.pos; n += 1 end; return n > 0 and p / n or self.centro end
function H:defensores() local L = {}; for _, s in ipairs(self.membros) do if #L < C.defensores and s.op.k >= C.defende then table.insert(L, s) end end; if #L == 0 then for _, s in ipairs(self.membros) do if s.op.k >= 0.6 then table.insert(L, s) break end end end; return L end
function H:muda(e) if self.est ~= e then self.est = e; self.tEst = 0 end end

-- ------------------------------------------------------------------ lugares
local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = { workspace.Terrain }
function H:cabe(p, r, s)                                                     -- da para ficar aqui? chao firme, sem arvore/pedra e longe dos outros
	local k = self.mapa:perto(p, 12); if not k then return false end; local y = Corpo.livreEm(V(p.X, self.mapa.y[k], p.Z), 0.07); if not y then return false end      -- pasta e deita no seco
	for _, o in ipairs(self.membros) do if o ~= s then local q = o.vagaP or o.c.pos; if plano(q, p) < r + 13 * o.op.k or plano(o.c.pos, p) < r + 9 * o.op.k then return false end end end
	if self.ninho and plano(self.ninho.c0, p) < 13 + r then return false end
	local q = V(p.X, y + 7, p.Z); lv.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild(C.pasta) or workspace.Terrain }; if #workspace:GetPartBoundsInRadius(q, math.min(r, 8), lv) > 0 then return false end
	return V(p.X, y, p.Z)
end
function H:vaga(s, L)                                                       -- lugar dele no grupo, espalhado (o filhote perto da mae)
	s.vagaP = nil; local k = s.op.k; local base, r0, r1 = L.p, 0, 46; if s.papel == "filhote" then local m = self.membros[2] or self.membros[1]; if m and m ~= s then base, r0, r1 = m.vagaP or m.c.pos, 15, 32 end end
	for i = 1, 70 do local a = rng:NextNumber(0, 6.2832); local r = r0 + (r1 - r0) * math.sqrt(rng:NextNumber()) * (0.5 + i / 70); local p = self:cabe(base + V(math.cos(a) * r, 0, math.sin(a) * r), 1.5 + 12.5 * k, s); if p then s.vagaP = p return p end end      -- corpo inteiro: 27 studs de comprimento no adulto
	for _ = 1, 50 do local a = rng:NextNumber(0, 6.2832); local p = self:cabe(base + V(math.cos(a), 0, math.sin(a)) * rng:NextNumber(r1, r1 + 45), 1.5 + 12.5 * k, s); if p then s.vagaP = p return p end end      -- lugar cheio: um pouco mais longe
	local q = self.mapa:perto(base, 60); q = q and self.mapa:pos(q); s.vagaP = q; return q
end
function H:beira(s, i, L)                                                   -- na beira da agua, lado a lado, com o focinho na agua
	local d = L.dir; local lt = V(-d.Z, 0, d.X); local k = s.op.k
	for _, t in ipairs({ 0, 1, 2 }) do local lado = (i % 2 == 0 and 1 or -1) * (math.ceil((i - 1) / 2) + t * 3) * 13; if i == 1 and t == 0 then lado = 0 end
		for f = -70, 40, 2 do local q = L.p + lt * lado + d * f; local y = Corpo.chao(V(q.X, L.p.Y, q.Z), 18, 34); if y then local a = Corpo.fundo(V(q.X, L.p.Y, q.Z), y); if a > 0.25 then local p = q - d * 11.4 * k; local y2 = Corpo.livreEm(V(p.X, y, p.Z), 0.18 * k); if a < 3.4 and y2 and math.abs(y2 - y) < 5 and Corpo.livreEm(V(p.X, y2, p.Z) - d * 9 * k, 0.1) then s.vagaP = V(p.X, y2, p.Z) return s.vagaP, V(q.X, y2, q.Z) + d * 20 end; break end end end      -- a primeira agua que ele encontra vindo do seco: corpo na margem, focinho na agua
	end
end
function H:distribui(urgente)                                               -- manda cada um para a vaga dele no lugar da vez
	local L = self.lugar; self.tLugar = 0; for _, s in ipairs(self.membros) do s.vagaP = nil end
	for i, s in ipairs(self.membros) do if s.est == "rebanho" then
		local o = { faz = L.tipo, urgente = urgente }; if L.tipo == "bebe" then local p, olha = self:beira(s, i, L); if p then o.p, o.olha = p, olha end end
		if self.ninho and i == 2 then o.p, o.faz, o.olha = self.ninho.posto, "posto", self.ninho.postoOlha; s.vagaP = o.p end      -- com ninho: uma das grandes fica de guarda ao lado dele
		if not o.p then o.p = self:vaga(s, L) or s.c.pos; if L.tipo == "bebe" then o.faz = "pasta" end end
		if L.tipo == "deita" then o.olha = o.p + (o.p - L.p) * XZ * 3 + V(rng:NextNumber(-9, 9), 0, rng:NextNumber(-9, 9)) end
		s.ordem = o; s.noLugar = false; s.faz = nil; s.rota = nil
	end end
end
local function longeDe(L, p, min) local R = {}; for _, x in ipairs(L) do if plano(x, p) > min then table.insert(R, x) end end; return R end
function H:escolhe()
	local N = self.ninho; local m = self:meio()
	if N then local t = rng:NextNumber() < 0.7 and "pasta" or "deita"; for _ = 1, 20 do local a = rng:NextNumber(0, 6.28); local p = self.mapa:perto(N.c0 + V(math.cos(a), 0, math.sin(a)) * rng:NextNumber(26, 46), 14); if p then return { p = self.mapa:pos(p), tipo = t } end end; return { p = N.c0, tipo = t } end
	local r = rng:NextNumber(); if self.ultimo ~= "bebe" and #self.agua > 0 and (r < 0.24 or (self.semAgua or 0) >= 3) then self.semAgua = 0; local a = self.agua[rng:NextInteger(1, #self.agua)]; return { p = a.p, dir = a.dir, tipo = "bebe" } end
	self.semAgua = (self.semAgua or 0) + 1; local tipo = r > 0.7 and self.ultimo ~= "deita" and #self.descanso > 0 and "deita" or "pasta"; local L = longeDe(tipo == "deita" and self.descanso or self.pasto, m, 45); if #L == 0 then L = self.pasto end; return { p = L[rng:NextInteger(1, #L)], tipo = tipo }
end
function H:partir(L)                                                        -- vai todo mundo para outro lugar, atras do lider
	self.ultimo = self.lugar.tipo; self.lugar = L; local l = self:lider(); if not l then return end; if plano(l.c.pos, L.p) < 40 then self:chegou() return end
	local function costas(s) local o = s.ordem; return self.ultimo == "bebe" and s.noLugar and o and o.faz == "bebe" and 27 * s.c.k or nil end; local fila = 0      -- da agua sai um de cada vez
	self:muda("andar"); self.trilha = { l.c.pos }; l:rumar(L.p); l.ordem = { tipo = "guia", p = L.p, vel = C.andar, recua = costas(l) }; for i, s in ipairs(self.membros) do s.vagaP = nil; if s ~= l and s.est == "rebanho" then local n = i - 2; s.ordem = { tipo = "segue", p = s.c.pos, vel = C.andar, tras = s.papel == "filhote" and 40 or 26 + n * 13, lado = s.papel == "filhote" and 3 or (n % 2 == 0 and 1 or -1) * rng:NextNumber(8, 13), recua = costas(s) }; if s.ordem.recua then fila += 1; s.ordem.espera = fila * 6.5 else s.ordem.espera = rng:NextNumber(0.5, 5) end end end
end
function H:chegou(desiste) local L = self.lugar; if desiste then local l = self:lider(); if l then L.p = l.c.pos; if L.tipo == "bebe" and l then L.tipo = "pasta" end end end; self:muda(L.tipo); self.ate = L.tipo == "deita" and rng:NextNumber(70, 150) or L.tipo == "bebe" and rng:NextNumber(35, 55) or rng:NextNumber(60, 140); self:distribui() end
function H:seguindo(dt)
	local l = self:lider(); local T = self.trilha; if not (l and T) then return end; if plano(T[#T], l.c.pos) > 3 then table.insert(T, l.c.pos); if #T > 60 then table.remove(T, 1) end end
	local atras = 0
	for _, s in ipairs(self.membros) do local o = s.ordem; if o and o.tipo == "segue" and s.est == "rebanho" then
		o.espera -= dt; local falta = o.tras; local p, dir = l.c.pos, l.c:frente(); for i = #T, 1, -1 do local d = plano(T[i], p); if d > 0.5 then dir = ((p - T[i]) * XZ).Unit end; if d >= falta then p = p + (T[i] - p) * (falta / d); falta = 0; break end; falta -= d; p = T[i] end
		local d0 = plano(s.c.pos, l.c.pos); atras = math.max(atras, d0 - o.tras)
		if o.espera <= 0 then local q = p + V(-dir.Z, 0, dir.X) * o.lado; if falta > 0 then q = s.c.pos + (q - s.c.pos) * 0.001 end; o.p0 = falta <= 0 or nil; o.p = q + dir * 5; local d = plano(s.c.pos, q); o.vel = d > 40 and C.trotar or math.clamp(l.c.vel + (d - 6) * 0.3, 2.4, C.andar * 1.6) end
	end end
	if l.ordem and l.ordem.tipo == "guia" then l.ordem.espera = atras > (l.ordem.espera and 24 or 52) or nil end
end

-- ------------------------------------------------------------------ alguem por perto
function H:limites(a) if not Players:GetPlayerFromCharacter(a) then return C.veAnimal, 28, 24, 17 end; if self.ninho then return math.max(C.ve, C.ninho.guarda + 30), C.ninho.guarda, C.ninho.ataca + 6, C.ninho.ataca end; return C.ve, C.avisa, C.insiste, C.ataca end
function H:distancia(a)                                                      -- ate o bufalo mais perto (ou o ninho)
	local r = U.raizDe(a); if not r then return 1e9 end; local md, mel = 1e9, nil; for _, s in ipairs(self.membros) do local d = plano(s.c.pos, r.Position) - 6 * s.op.k; if d < md then md, mel = d, s end end; if self.ninho then md = math.min(md, plano(self.ninho.c0, r.Position)) end; return md, mel
end
function H:intruso()
	local l = self:lider(); if not l then return nil end; local mel, md, perto = nil, 1e9, nil
	local function ve(a) local lim = self:limites(a); local d, s = self:distancia(a); if d < lim and d < md and s and l:pode(a) and (d < 30 or U.enxerga(s, a) or U.enxerga(l, a)) then mel, md, perto = a, d, s end end
	for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; if ch and U.vivo(ch) and U.raizDe(ch) and plano(U.raizDe(ch).Position, self:meio()) < 190 then ve(ch) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:GetAttribute("Especie") ~= C.especie and not CS:HasTag(m, "Presa") and not CS:HasTag(m, "FaunaAnimal") and m:IsDescendantOf(workspace) and m.PrimaryPart and plano(m.PrimaryPart.Position, self:meio()) < 120 and not m:GetAttribute("Escondido") then ve(m) end end
	return mel, md, perto
end
function H:encara(a)                                                        -- grandes entre a pessoa e o resto; os menores recuam para tras deles
	local q = U.raizDe(a).Position; local m = self:meio(); local v = (q - m) * XZ; v = v.Magnitude > 1 and v.Unit or V(0, 0, 1); local lt = V(-v.Z, 0, v.X); local D = self:defensores(); local n = 0
	for _, s in ipairs(self.membros) do if s.est == "rebanho" then local i = table.find(D, s)
		if i then local o = { p = s.c.pos, faz = "olha", olha = q, solto = 6, urgente = true }; if self.est == "aviso" and s ~= self.quemAvisa and not (self.ninho and i == 2) then local p = self:cabe(m + v * 15 + lt * (i % 2 == 0 and 1 or -1) * 17, 7, s); if p then o.p = p; o.vel = C.trotar * 0.7; s.vagaP = p end end; s.ordem = o; s.noLugar = o.p == s.c.pos
		else n += 1; local o = { p = s.c.pos, faz = "olha", olha = q, urgente = true, solto = 6 }; if self.est == "aviso" then local p = self:cabe(m - v * (17 + n * 6) + lt * (n - 2) * 13, 6 * s.op.k + 2, s); if p then o.p = p; o.vel = C.trotar; o.solto = nil; s.vagaP = p end end; s.ordem = o; s.noLugar = o.p == s.c.pos; s.rota = nil end
		s.faz = nil
	end end; self.tEncara = 0
end
function H:risco(a, d) if C.soNinho and (Players:GetPlayerFromCharacter(a) or (a:GetAttribute("DonoUserId") or 0) ~= 0) then return self.ninho and plano(self.ninho.c0, U.raizDe(a).Position) or 1e9 end; return d end      -- 29/12 (usuario): so ataca perto do ninho ou se apanhar; longe dele so olha
function H:olhos(dt)                                                        -- 4x por s: decide entre calma, alerta e aviso
	local a, d, perto = self:intruso(); local e = self.est; if self.acost then self.acost.t -= dt; if self.acost.t < 0 or a ~= self.acost.a or d < self.acost.d - 14 then self.acost = nil end end
	if a then d = self:risco(a, d) end; local cal = a and Players:GetPlayerFromCharacter(a) and C.calma or 34
	if e == "alerta" or e == "aviso" then
		if not a or e == "aviso" and d > cal + (self.ninho and 14 or 0) then self.foiVisto = nil; self:acalma() return end; local _, av, ins, at = self:limites(a)
		self.tEncara += dt; if a ~= self.visto then self.visto = a; self:encara(a) end; for _, s in ipairs(self.membros) do if s.est == "rebanho" and s.ordem and s.ordem.faz == "olha" then s.ordem.olha = U.raizDe(a).Position end end
		if e == "alerta" then
			if d < av then self:muda("aviso"); self:encara(a) elseif self.tEst > 13 and d > av + 6 then self.acost = { a = a, d = d, t = 60 }; self:acalma() end      -- quem fica longe e quieto: eles voltam a pastar
		else
			local w = self.quemAvisa; if not (w and U.vivo(w.m) and w.est == "aviso") then local md; w = nil; for _, s in ipairs(self:defensores()) do if s.est == "rebanho" then local x = plano(s.c.pos, U.raizDe(a).Position); if not md or x < md then w, md = s, x end end end; if w then self.quemAvisa = w; w:avisar(a); self.tAviso = 0; self.dAviso = d end return end
			self.tAviso += dt; local fez = w.avisou and os.clock() - w.avisou or -1; w.alvo = a
			if d < at and self.tAviso > 0.5 or fez > 0 and d < ins or fez > C.espera and d < av and d < self.dAviso + 4 then w:atacar(a, true); self:muda("ataque"); self.alvo = a end      -- insistiu: so este vai
		end
	elseif e ~= "defesa" and e ~= "ataque" and e ~= "fuga" and a and not self.acost then self.visto = a; self:muda(d < select(2, self:limites(a)) and "aviso" or "alerta"); self:encara(a) end
end
function H:acalma()                                                         -- passou: volta ao que fazia, ali perto
	for _, s in ipairs(self.membros) do if s.est == "aviso" then s:voltar() end end; self.visto, self.quemAvisa, self.alvo = nil, nil, nil; self.lugar.tipo = self.lugar.tipo == "deita" and "pasta" or self.lugar.tipo; if plano(self:meio(), self.lugar.p) > 55 then local k = self.mapa:perto(self:meio(), 40); self.lugar = { p = k and self.mapa:pos(k) or self.lugar.p, tipo = "pasta" } end
	self:muda(self.lugar.tipo); self.ate = rng:NextNumber(35, 80); self:distribui()
end

-- ------------------------------------------------------------------ briga
function H:naBriga(s) local n = 1; local r = s.alvo and U.raizDe(s.alvo); if not r then return 1 end; local d = plano(s.c.pos, r.Position); if self.carrega == s then return 1 end; for _, o in ipairs(self.membros) do if o ~= s and o.est == "luta" and o.alvo and (o == self.carrega or plano(o.c.pos, r.Position) < d) then n += 1 end end; return n end
function H:correm(a)                                                        -- quem nao luta corre para longe com o filhote
	local r = U.raizDe(a); local m = self:meio(); local v = r and (m - r.Position) * XZ or V(1, 0, 0); v = v.Magnitude > 1 and v.Unit or V(1, 0, 0); 	do      -- 29/12 (usuario: como na vida real): os novos vao para tras e o adulto que sobra fica entre eles e a ameaca, de frente
		local D = self:defensores(); local guarda; for _, s in ipairs(self.membros) do if s.papel == "comum" and s.est ~= "luta" and not table.find(D, s) then guarda = s end end
		if guarda then
			local function lugar(d) for _, g in ipairs({ 0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2 }) do local q = m + CFrame.Angles(0, g, 0):VectorToWorldSpace(v) * d; local k = self.mapa:perto(q, 12); if k then return self.mapa:pos(k), CFrame.Angles(0, g, 0):VectorToWorldSpace(v) end end end
			local p, u = lugar(46); if p then local i = 0; for _, s in ipairs(self.membros) do if s.est ~= "luta" and not table.find(D, s) then if s == guarda then s:fugir(self:cabe(p - u * 21, 6, s) or p - u * 21, 17) else i += 1; local q = p + V(-u.Z, 0, u.X) * (i % 2 == 0 and 7 or -7); s:fugir(self:cabe(q, 4, s) or q, 16 + 5 * s.op.k) end end end return end
		end
	end
	local p; local max = self.ninho and { 70, 50 } or { 135, 105, 75, 50 }
	for _, d in ipairs(max) do for _, g in ipairs({ 0, 0.5, -0.5, 1, -1, 1.5, -1.5 }) do local q = m + CFrame.Angles(0, g, 0):VectorToWorldSpace(v) * d; local k = self.mapa:perto(q, 16); if k and plano(q, self.centro) < self.raio + 40 then p = self.mapa:pos(k) break end end; if p then break end end
	p = p or m; local D = self:defensores(); local i = 0; for _, s in ipairs(self.membros) do if not table.find(D, s) and s.est ~= "luta" then i += 1; local q = self:cabe(p + V(rng:NextNumber(-14, 14), 0, rng:NextNumber(-14, 14)), 5, s) or p; s:fugir(q, 15 + 5 * s.op.k) end end
end
function H:defender(a, roubo)
	if not (a and a.Parent) then return end; self.alvo = a; self.visto = nil; self.quemAvisa = nil; local nova = self.est ~= "defesa"; self:muda("defesa"); self.tBriga = 0
	for _, s in ipairs(self:defensores()) do s.raiva[a] = os.clock() + 40; if roubo then s.roubo = os.clock() + C.roubo.dura; s.ladrao = a end; if s.est ~= "luta" and s:pode(a) then s:atacar(a) end; s.solo = nil end
	if nova then self:correm(a) end
end
function H:ferido(s, fonte)                                                 -- feriram um deles
	if self.roubando then for _, x in ipairs(self.membros) do if x.est == "luta" then return end end end; if not fonte then return end; if not self:lider() then return end; if self.est ~= "defesa" or self.alvo ~= fonte then local t = os.clock(); if self.est ~= "defesa" or t > (self.tNovo or 0) then self.tNovo = t + 3; self:defender(fonte) end end
end
function H:recebeu(s) if self.est == "andar" then s.ordem = { p = self:vaga(s, { p = self:meio() }) or s.c.pos, faz = "pasta" } else s.ordem = { p = self:vaga(s, self.lugar) or s.c.pos, faz = "pasta", vel = C.trotar } end; s.noLugar = false; s.rota = nil; if self.ninho and s == self.membros[2] then s.ordem = { p = self.ninho.posto, faz = "posto", olha = self.ninho.postoOlha, vel = C.trotar } end end
function H:alarme(a) local d, s = self:distancia(a); if self.est == "defesa" then return end; local D = self:defensores(); local mel, md; for _, x in ipairs(D) do local q = plano(x.c.pos, U.raizDe(a).Position); if not md or q < md then mel, md = x, q end end; if mel and mel:pode(a) then self.alvo = a; self:muda("ataque"); mel:atacar(a, true) end end      -- segurou o ovo: o que estiver mais perto ja vem
function H:roubado(a) self.roubando = true; self.ladrao = a; self.tRoubo = os.clock(); self.semVer = 0; for _, s in ipairs(self:defensores()) do s.solo = nil end; self:defender(a, true) end
function H:recuperou() self.roubando = nil; for _, s in ipairs(self.membros) do s.roubo, s.ladrao = nil, nil; if s.est == "luta" then s:voltar() end end end

function H:procura(dt)                                                       -- perderam o ladrao de vista, mas ele ainda esta por ali com o ovo: procuram um pouco; se nao o acham, voltam a pastar (true = ainda procurando)
	local a = self.ladrao; self.semVer = (self.semVer or 0) + dt
	if a and U.vivo(a) and self.semVer < 14 and os.clock() - (self.tRoubo or 0) < C.roubo.dura then local t = os.clock(); if t > (self.tVe or 0) then self.tVe = t + 2; for _, s in ipairs(self:defensores()) do if s:pode(a) and plano(s.c.pos, U.raizDe(a).Position) < 120 and U.enxerga(s, a) then self.semVer = 0; self:defender(a, true) break end end end return true end
	self.roubando = nil; for _, s in ipairs(self.membros) do s.roubo, s.ladrao = nil, nil end; return false
end

-- ------------------------------------------------------------------ relogio do grupo
function H:pensar(dt)                                                       -- ~4x por segundo
	if #self.membros == 0 then return end; self.tEst += dt; self.t += dt; local e = self.est
	if e == "defesa" or e == "ataque" then
		local luta = false; for _, s in ipairs(self.membros) do if s.est == "luta" then luta = true end end
		if not luta then if self.roubando and self:procura(dt) then return end; for _, s in ipairs(self.membros) do if s.est == "foge" or s.est == "aviso" then s:voltar() end end; self.acost = nil; local m = self:lider().c.pos; local k = self.mapa:perto(self.ninho and self.ninho.c0 + V(30, 0, 0) or m, 60); self.lugar = { p = k and self.mapa:pos(k) or self.lugar.p, tipo = "pasta" }; self.alvo = nil; self:muda("pasta"); self.ate = rng:NextNumber(40, 80); self:distribui()
		elseif e == "ataque" and self.quemAvisa and self.quemAvisa.est ~= "luta" then self.quemAvisa = nil end return
	end
	self:olhos(dt); e = self.est; if e == "alerta" or e == "aviso" or e == "ataque" or e == "defesa" then return end
	if e == "andar" then self:seguindo(dt); if self.tEst > 150 then self:chegou(true) end
	elseif self.tEst > self.ate then
		local ocup = false; for _, s in ipairs(self.membros) do if s.c.acao and s.c.acao.trava then ocup = true end end; if ocup and self.tEst < self.ate + 25 then return end
		local alguem = false; for _, s in ipairs(self.membros) do if s.c.postura then alguem = true; if not s.tSobe then s.tSobe = os.clock() + rng:NextNumber(0, 5) elseif os.clock() > s.tSobe then s.tSobe = nil; s.ordem = { p = s.c.pos, faz = "olha", olha = s.c:lugar(20) }; s:postura(nil) end end end; if alguem then return end; self:partir(self:escolhe())      -- levantam um de cada vez e so entao a manada sai
	end
end
function H:assentar()                                                        -- sem ninguem por perto: coloca todos ja no lugar
	for _, s in ipairs(self.membros) do if s.est ~= "morto" then if s.est ~= "rebanho" then s:voltar() end; s.c.postura = nil; s.m:SetAttribute("Postura", nil) end end; self:muda(self.lugar.tipo); self.ate = rng:NextNumber(30, 100); self:distribui()
	for _, s in ipairs(self.membros) do local o = s.ordem; if o and o.p then s.c.pos = o.p; s.c.vel = 0; s.c.assentou = nil; s.noLugar = true; local v = o.olha and (o.olha - o.p) * XZ; if v and v.Magnitude > 1 then s.c.yaw = math.atan2(-v.X, -v.Z) end; s.c:passo(0.01) end end
end
return H
