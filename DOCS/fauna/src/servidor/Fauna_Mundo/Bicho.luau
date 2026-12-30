-- Fauna_Mundo/Bicho (27/12): a cabeca de um animal da fauna. Vive no bando (come, anda, descansa), percebe pessoas e feras, foge do jeito da especie
-- (corre, voa, enterra, enrola, entra na agua) ou se defende, volta ao habitat e, morto, deixa o corpo para a coleta. Regra 19: presas so fogem; mesma especie nao briga.
local Players, SS = game:GetService("Players"), game:GetService("ServerStorage")
local Corpo = require(script.Parent.Corpo); local Galhos = require(script.Parent.Galhos); local dif, yawDe, dirDe = Corpo.dif, Corpo.yawDe, Corpo.dirDe
local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new(); local function R(a, b) return rng:NextNumber(a, b) end
local B = setmetatable({}, { __index = Corpo }); B.__index = B
B.ameacas, B.porModelo = {}, {}                                           -- pessoas e feras por perto (o gerente atualiza 5 vezes por segundo): { m, p, v, r, plr, fera, vida }
local ESPADA = 187 / 23                                                   -- as armas mandam dano x vida / 187; o golpe medio da espada e 23
local function agora() return workspace:GetServerTimeNow() end

function B.novo(id, E, P, pos, yaw, clipes)
	local s = Corpo.novo(id, E, pos, yaw, clipes); setmetatable(s, B); s.id, s.P = id, P; s.vida, s.est, s.t0, s.prox, s.susto, s.feriu, s.sorte, s.reage, s.tGolpe, s.tInv, s.tReac, s.tEric = E.vida, "vive", os.clock(), 0, 0, {}, R(0, 1), 0, 0, 0, 0, 0
	local m = s.m; for k, v in pairs({ Criatura = true, Fauna = true, Especie = E.especie or id, FaunaId = id, NomeExibicao = E.nome, Vida = E.vida, VidaMax = E.vida, DonoUserId = 0, Selvagem = true, Escala = 1, CorpoRaio = s.raio, Porte = E.miudo and "pequeno" or "medio", Presa = E.soFoge or E.miudo or nil, Miudo = E.miudo or nil }) do m:SetAttribute(k, v) end
	if E.caca and s.sorte < 0.28 then m:SetAttribute("Fraco", true) end      -- velho ou doente: corre menos quando cacado. E quem a alcateia quase sempre pega; o sadio quase sempre escapa
	local f = Instance.new("BindableFunction"); f.Name = "ReceberDano"; f.OnInvoke = function(v, el, fonte) return s:receber(v, el, fonte) end; f.Parent = m
	m:GetAttributeChangedSignal("Abatida"):Connect(function() if m:GetAttribute("Abatida") then s:morrer(nil) end end)      -- o dragao pegou
	return s
end
function B:efeito(n) self.nEf = (self.nEf or 0) + 1; self.m:SetAttribute("Efeito", n .. "#" .. self.nEf) end
function B:estado(e) if self.est == e then return end; self.est = e; self.t0 = os.clock(); self.m:SetAttribute("Fugindo", e == "foge" or nil) end
function B:tempo() return os.clock() - self.t0 end
function B:dist(a) return ((a.p - self.pos) * XZ).Magnitude - a.r end

-- ------------------------------------------------------------------ perceber
function B:perceber()
	local E = self.E; local mel, nota, md; local f = self:frente()
	for _, a in ipairs(B.ameacas) do
		local v = (a.p - self.pos) * XZ; local d = v.Magnitude - a.r
		if d < 120 and math.abs(a.p.Y - self.pos.Y) < 70 then
			local alc = E.ve * (a.fera and (a.v < 4.5 and 0.48 or 0.9) or a.v < 1 and 0.6 or a.v < 14 and 0.85 or a.v < 18 and 1 or 1.25); if self.pose == "Comer" then alc *= 0.85 end; if v.Magnitude > 1 and v.Unit:Dot(f) < -0.4 and a.v < 18 then alc *= 0.72 end; if self.voa or self.galho then alc *= 0.55 end
			local g = d / alc; if g < 1 and (not nota or g < nota) then mel, nota, md = a, g, d end
		end
	end
	return mel, md, nota
end
-- um lugar bom para ir: dentro do habitat, chao firme, sem agua funda (a garca quer agua rasa)
function B:lugar(c, r1, r2, longeDe)
	local E, P = self.E, self.P
	for i = 1, E.aguaMin and 16 or 8 do                                      -- quem vive no raso tem uma faixa estreita: tenta mais e, se nao der, aceita a margem seca
		local a = R(0, 6.283); local q = c + V(math.cos(a), 0, math.sin(a)) * R(r1, r2)
		if ((q - P.pos) * XZ).Magnitude < E.raio * 1.15 then
			local y, n = Corpo.chao(V(q.X, c.Y, q.Z), 14, 34)
			if y and n.Y > (E.sobe and 0.6 or 0.78) then local f = Corpo.fundo(q, y); local z = V(q.X, y, q.Z)
				if f <= (E.aguaMax or 0.5) and f >= (i <= 10 and E.aguaMin or 0) and not (longeDe and ((z - longeDe.p) * XZ).Magnitude < E.ve) and Corpo.Obst.livre(z + V(0, 1.5, 0), self.raio + 0.6) then return z end end
		end
	end
end

-- um galho de verdade para pousar (coruja): do lado de fora da arvore em que ela esta chegando, sem outra em cima e sem gente embaixo
function B:poleiro(a, nasce)
	local E, P = self.E, self.P
	if not P.galhos then P.galhos = {}
		for _, x in ipairs(workspace:GetPartBoundsInRadius(P.pos, E.raio * 1.5)) do local g = x:IsA("MeshPart") and Galhos[string.match(x.MeshId, "%d+") or ""]; if g then for _, f in ipairs(g) do
			local p = x.CFrame * (V(f[1], f[2], f[3]) * x.Size); local y = Corpo.terra(p, 0, 40); if y and p.Y - y > 5.5 and p.Y - y < 24 then table.insert(P.galhos, { p = p, fora = ((p - x.Position) * XZ).Unit }) end end end end
	end
	for _ = 1, 14 do local g = P.galhos[rng:NextInteger(1, math.max(1, #P.galhos))]; if not g then return nil end; local v = (self.pos - g.p) * XZ
		local ok = nasce or v.Magnitude > 9 and v.Unit:Dot(g.fora) > 0.25; if ok and a and ((a.p - g.p) * XZ).Magnitude < E.ve * 0.6 then ok = false end
		if ok then for _, o in ipairs(P.vivos) do if o ~= self and o.galho and (o.galho.p - g.p).Magnitude < 3 then ok = false end end end; if ok then return g end end
end
function B:empoleirar(g) self.galho = g; self.pos = g.p; self.vel = 0; self.assentou = true; self.norm = V(0, 1, 0); self.reto = nil; self:parar(); self.pose = "Parado"; self.prox = os.clock() + R(5, 11); self.m:SetAttribute("Voando", true) end

-- ------------------------------------------------------------------ rotina
function B:rotina(t)
	local E, P = self.E, self.P
	if self.galho then                                                      -- observa do alto; de vez em quando troca de arvore
		if t < self.prox then return end; if rng:NextNumber() < 0.24 then self:voar("circula", R(7, 14)) return end
		self.pose = rng:NextNumber() < 0.6 and "Parado" or "Alerta"; self.prox = t + R(5, 11); local g = self.yaw + R(-0.9, 0.9); self.olha = self.pos + dirDe(g) * 20 return
	end
	if self.dest and not self:chegou(self.raio + 0.8) and t < self.prox and not self.bloqueado then return end; if self.dest then self:parar(); self.prox = t + R(0.2, 0.8); self.pose = "Parado" return end
	if t < self.prox then return end
	if t > (P.tFoco or 0) then P.tFoco = t + R(24, 50); P.foco = self:lugar(P.pos, 0, E.raio * 0.8) or P.foco or P.pos end      -- o bando muda de lugar junto
	if E.voo and rng:NextNumber() < (E.voaSempre or 0.12) then self:voar("circula", R(14, 30)) return end
	local s = rng:NextNumber(); local foco = P.foco or P.pos; local longe = ((foco - self.pos) * XZ).Magnitude
	if longe > 20 or s < 0.34 then local q = self:lugar(foco, 2, 13); if q then self:ir(q, math.min(9, (self.C.Andar and self.C.Andar.vel or 2) * (longe > 24 and 1.75 or 1.3))); self.prox = t + 18; self.pose = "Parado" else self.pose = "Parado"; self.prox = t + 2 end
	elseif E.camufla and s < 0.75 then if self.pose ~= "Escondido" then self:agir("Esconder", { trava = true, depois = "Escondido" }) end; self.pose = "Escondido"; self.prox = t + R(9, 18)
	elseif s < 0.72 then self.pose = "Comer"; self.prox = t + R(4, 9) elseif s < 0.88 then self.pose = "Parado"; self.prox = t + R(3, 6) else self.pose = "Alerta"; self.prox = t + R(2, 3.2) end
end
function B:vive(t)
	local E = self.E; local br = E.briga; if E.soVoa and not self.voa then if t > self.prox then self:voar("passeia", R(10, 22)) return end end
	local a, d, g = self:perceber(); local al = self.P.alarme
	if al and t < al.ate and t > self.reage and al.quem ~= self and self.ouviu ~= al then self.ouviu = al; local x = B.porModelo[al.m]; if x and self:dist(x) < E.ve * 1.6 then if al.luta and br and br.bando then self:atacar(al.m) else self:fugir(x) end return end end
	if not a then self.susto = math.max(0, self.susto - 0.1); self:rotina(t) return end
	if br and br.quando == "fraco" and a.plr and a.vida < 0.35 and d < br.perto then self:atacar(a.m) return end
	if br and br.quando == "perto" then if d < br.perto then self:avisar(a) elseif self.est == "vive" and g < 0.8 and self:tempo() > 1 then self:estado("alerta") else self:rotina(t) end return end
	if br and br.quando == "ferido" and not E.soFoge and (E.camufla or br.bando) then if E.camufla and self.pose == "Escondido" and d > 3 then return end; if d < (br.perto or 6) then self:avisar(a) elseif g < 0.5 and not E.camufla then self:fugir(a) else self:estado("alerta") end return end      -- cabra e besouro rochoso: encaram quem encosta
	if g < 0.5 or a.v > 18 and g < 0.8 then self:fugir(a) else self:estado("alerta") end
end
function B:alerta(t)
	local a, d, g = self:perceber(); if not a then if self:tempo() > 2.2 then self:estado("vive"); self.prox = t + R(0.5, 2) end return end
	self.pose = "Alerta"; self:parar(a.p); self.susto += (1.25 - g) * 0.2 * (a.fera and 1.5 or 1); local br = self.E.briga
	if br and (br.quando == "perto" or not self.E.soFoge and (br.bando or self.E.camufla)) then if d < (br.perto or 6) then self:avisar(a) elseif self:tempo() > 6 then self:estado("vive"); self.prox = t + 3 end return end
	if g < 0.5 or self.susto > (self.E.observa and 4 or 1.5) then self.susto = 0; self:fugir(a) end
end
function B:avisar(a)                                                        -- "saia daqui": encara por um instante antes de atacar
	self:estado("aviso"); self.quem = a.m; self:soltar(); self:parar(a.p); self.pose = "Alerta"; self:efeito("aviso")
end
function B:aviso(t)
	local a = B.porModelo[self.quem]; if not a then self:estado("vive") return end; self.olha = a.p; local d = self:dist(a); local br = self.E.briga
	if d > br.perto * 1.5 then self:estado("vive"); self.prox = t + 1 elseif self:tempo() > (d < br.perto * 0.5 and 0.45 or 1.1) then self:atacar(a.m) end
end

-- ------------------------------------------------------------------ fugir
function B:alarmar(m, luta) local P = self.P; if not P.alarme or os.clock() > P.alarme.ate or luta and not P.alarme.luta then P.alarme = { m = m, ate = os.clock() + 4, quem = self, luta = luta }; for _, o in ipairs(P.vivos) do o.reage = os.clock() + R(0.08, 0.45) end end end
function B:fugir(a)
	local E = self.E; if self.morto then return end; self.medo = a.m; self.prox = 0; self.etapa = nil; self:soltar(); self:alarmar(a.m)
	if E.clarao then self:efeito("clarao") elseif E.poeira then self:efeito("poeira") elseif E.brilho then self:efeito("brilho") elseif E.frio then self:efeito("frio") end
	if E.jeito == "voa" then self:voar("foge", 4) return end
	self:estado("foge"); self.pose = "Parado"; self.fim = nil
end
function B:rumoFuga(a, t)
	local P, E = self.P, self.E; local f = (self.pos - a.p) * XZ; f = f.Magnitude > 0.1 and f.Unit or self:frente(); local c = (P.pos - self.pos) * XZ; local n = c.Magnitude
	if n > E.raio * 2 then c = c.Unit; if f:Dot(c) > -0.35 then f = (f + c * math.min(1.4, n / (E.raio * 2) * 0.8)).Unit else local l = V(-c.Z, 0, c.X); f = (f * 0.5 + l * (l:Dot(f) > 0 and 1 or -1)).Unit end end      -- longe demais de casa: da a volta em vez de sumir do habitat
	if E.zigue then                                                          -- perseguida de perto: corre reto e de repente quebra para o lado, como a lebre de verdade
		if self:dist(a) < 24 then if t > (self.tVira or 0) then self.tVira = t + R(0.45, 0.95); self.vira = R(0.6, 1.15) * ((self.vira or 1) > 0 and -1 or 1) end; f = dirDe(yawDe(f) + self.vira) else f = dirDe(yawDe(f) + math.sin(t * 1.5 + self.sorte * 6) * 0.22) end
	end; return f
end
-- quanto da velocidade maxima ainda tem: arranca, sustenta, cansa aos poucos e, na perseguicao longa, esgota (e assim que o lobo pega um cervo mais rapido que ele).
-- O cansaco fica: parar um instante nao devolve o folego (volta 0,8 s por segundo parado). Cacado por fera, o fraco demora a reagir e a mordida tira velocidade.
function B:folego(t, cacada)
	local E = self.E; local dt = t - (self.tCansa or t); self.tCansa = t; self.cansa = math.max(0, (self.cansa or 0) + (dt < 1 and dt or -0.8 * dt)); local c = self.cansa
	local fraco = cacada and self.m:GetAttribute("Fraco") == true; local F = cacada and E.caca * (fraco and 0.4 or 1) or E.folego or 9; local r = cacada and (fraco and 0.5 or 0.78) or E.resto or 0.74
	if cacada and self:tempo() < (fraco and 1.1 or 0.5) then return 0.35 end      -- o susto antes de arrancar
	local k = math.max(r, (fraco and 0.88 or 1) - math.max(0, c - F) * (fraco and 0.14 or 0.08)); local L = E.longo or 22; if c > L then k = math.max(r * 0.72, k - (c - L) * 0.04) end
	if cacada then k *= 1 - 0.5 * (1 - math.clamp(self.vida / E.vida, 0, 1)) end; return k * (0.96 + self.sorte * 0.08)
end
function B:foge(t)
	local E = self.E; local a = B.porModelo[self.medo]; local d = a and self:dist(a) or 1e3; local x = self:perceber(); if x and self:dist(x) < d - 6 then self.medo = x.m; a, d = x, self:dist(x) end
	local jeito = E.jeito; local passou = self:tempo()
	if jeito == "enrola" then
		if self.casco then if (d > 17 and t > self.solta) or t > self.maxCasco then self.casco = nil; self.etapa = "corre"; self:soltar(); self.pose = "Parado"; self:agir("Desenrolar", { trava = true, depois = "Parado" }); self.t0 = t end return end
		if d < 13 and self.etapa ~= "corre" and self:livre() then self.casco = true; self.solta = t + 3; self.maxCasco = t + 10; self:parar(); self.pose = "Enrolado"; self:agir("Enrolar", { trava = true, depois = "Enrolado" }); self:efeito("casco") return end
	elseif jeito == "esconde" then
		if self.enterrado then if d < 22 then self.solta = math.max(self.solta, t + 2.5) end; if t > self.solta or t > self.maxCasco then self.enterrado = nil; self:soltar(); self.pose = "Parado"; self:agir("Esconder", { trava = true, volta = true, depois = "Parado", fim = function(s) s:estado("vive") end }) end return end
		if (passou > 1.8 or self.bloqueado) and self:livre() and self.etapa ~= "corre" then self.enterrado = true; self.solta = t + 6; self.maxCasco = t + 16; self:parar(); self.pose = "Escondido"; self:agir("Esconder", { trava = true, depois = "Escondido" }); self:efeito("enterra") return end
		if self.etapa == "corre" and passou > 4 then self.etapa = nil; self.t0 = t end
	elseif jeito == "agua" then
		if self.fim then if self.submerso then if t > self.fim then self.submerso = nil; self.m:SetAttribute("Submerso", nil); self:estado("volta") end return end
			if Corpo.fundo(self.pos, self.pos.Y) > 2.3 then self.submerso = true; self:parar(); self.pose = "Parado"; self.fim = t + R(9, 15); self.m:SetAttribute("Submerso", true) elseif passou > 9 then self.fim = nil; self.semAgua = true end; if self.fim then if self:chegou(3) and not self.submerso then self:rumar(self:frente(), E.foge) end return end
		elseif not self.semAgua then local q = self:agua(a); if q then self.nada = true; self.fim = t + 60; self:ir(q, E.foge) return else self.semAgua = true end end
	end
	if not a or d > E.seg or passou > 14 and d > E.ve then self.nada = nil; self:parar(a and a.p); self.susto = 0; self.pose = "Alerta"; self.semAgua = nil; self:estado(((self.pos - self.P.pos) * XZ).Magnitude > E.raio * 1.3 and passou > 3 and "volta" or "alerta") return end
	if E.espinho and d < E.espinho.raio and t > self.tEric then self:ericar(t) end
	if E.briga and E.briga.quando == "ferido" and (self.preso or 0) > 3 and d < 9 then self:atacar(a.m) return end      -- encurralado
	local cacada = a.fera and not a.plr and E.caca      -- fera cacando: a presa leva um susto antes de arrancar e cansa antes (a alcateia as vezes pega)
	self:rumar(self:rumoFuga(a, t), E.foge * self:folego(t, cacada))
end
function B:agua(a)                                                          -- a agua mais perto para mergulhar (longe da ameaca)
	local mel, nota; for i = 0, 15 do local g = i / 16 * 6.283; local d = V(math.cos(g), 0, math.sin(g)); for _, r in ipairs({ 18, 36, 60, 90 }) do local q = self.pos + d * r; local y = Corpo.chao(q, 14, 40); if y and Corpo.fundo(q, y) > 2.6 then local n = r + (a and math.max(0, 40 - ((q - a.p) * XZ).Magnitude) or 0); if not nota or n < nota then mel, nota = V(q.X, y, q.Z), n end; break end end end; return mel
end
function B:ericar(t)                                                        -- espinhos em pe: machuca quem esta encostado
	local e = self.E.espinho; self.tEric = t + 3.2; self:agir("Ericar", { dur = 2, tAo = 0.3, ao = function(s) for _, x in ipairs(B.ameacas) do if s:dist(x) < e.raio and math.abs(x.p.Y - s.pos.Y) < 7 and (s.raiva and s.raiva[x.m] or not x.fera) then s:ferir(x, e.dano) end end end }); self:efeito("espinho")
end
function B:volta(t)
	local a, d, g = self:perceber(); if a and g < 0.6 and not self.submerso then if self.E.briga and self.E.briga.quando == "perto" and d < self.E.briga.perto * 0.7 then self:avisar(a) else self:fugir(a) end return end
	local c = (self.P.pos - self.pos) * XZ; if c.Magnitude < self.E.raio * 0.7 or self:tempo() > 40 then if (self.prof or 0) <= (self.E.aguaMax or 0.7) then self.nada = nil end; self:estado("vive"); self:parar(); self.prox = 0 return end
	if not self.dest or self:chegou(4) or self.bloqueado then local q = self:lugar(self.P.pos, 0, self.E.raio * 0.5); self:ir(q or self.P.pos, math.min(self.E.foge * 0.55, 12)) end
end

-- ------------------------------------------------------------------ voar
function B:voar(modo, seg)
	local g = self.galho; self.galho, self.reto = nil, nil; if g then self.reto = g.p + g.fora * 40; self.tReto = os.clock() + 1.1 end
	if not self.voa then self:efeito("decola"); self:soltar(); self:decolar() end; self:estado("voa"); self.voo = { modo = modo, ate = os.clock() + (seg or 10), s = rng:NextNumber() < 0.5 and 1 or -1, alt = R(0.8, 1.2) }; self.desce, self.sobe, self.alvoY = nil, nil, nil
end
function B:voaPensa(t)
	local E, P, o = self.E, self.P, self.voo; local a, d, g = self:perceber(); local vel = E.voaVel; self.m:SetAttribute("Fugindo", o.modo == "foge" or nil)
	if o.modo == "foge" then
		local x = B.porModelo[self.medo] or a; self.altAlvo = E.altFoge or E.alt * 1.15; if x then self:rumar(self:rumoFuga(x, t), E.voaFoge or vel * 1.15) else self:rumar(self:frente(), vel) end; if t > o.ate then self:voar(E.soVoa and "passeia" or "circula", R(9, 20)) end
	elseif o.modo == "circula" then
		if E.briga and E.briga.quando == "fraco" and a and a.plr and a.vida < 0.35 then self:atacar(a.m) return end
		local c = P.pos; local v = (self.pos - c) * XZ; local r = math.max(24, E.raio * 0.8); local q = math.atan2(v.Z, v.X) + 0.65 * o.s; self.altAlvo = E.alt * o.alt; self:ir(V(c.X + math.cos(q) * r, self.pos.Y, c.Z + math.sin(q) * r), vel)
		if t > o.ate then local g = E.galho and rng:NextNumber() < 0.72 and self:poleiro(a) or nil; local l = g and g.p or self:lugar(P.foco or P.pos, 0, 18, a); if l then o.modo = "pousa"; o.l = l; o.g = g; o.ate = t + 16 else o.ate = t + 6 end end
	elseif o.modo == "passeia" then                                         -- mariposa
		if not o.t or t > o.t or self:chegou(3) then o.t = t + R(2, 4.5); local a1 = R(0, 6.283); self:ir(P.pos + V(math.cos(a1), 0, math.sin(a1)) * R(4, E.raio), vel); self.altAlvo = E.alt * R(0.6, 1.4) end
		if a and g < 0.6 then self:fugir(a) elseif t > o.ate then local l = self:lugar(P.pos, 0, E.raio * 0.8, a); if l then o.modo = "pousa"; o.l = l; o.ate = t + 14 else o.ate = t + 5 end end
	elseif o.modo == "pousa" then
		if a and ((a.p - o.l) * XZ).Magnitude < E.ve * (o.g and 0.4 or 0.75) or t > o.ate then self:voar(E.soVoa and "passeia" or "circula", R(8, 14)) return end
		local h = ((o.l - self.pos) * XZ).Magnitude; self:ir(o.l, math.clamp(h * 0.9, 3.5, vel)); self.alvoY = o.l.Y + math.clamp((h - 3) * 0.42, 0, E.alt); self.desce = 12
		if o.g then
			if h < 17 then self.reto = o.l; self.tReto = t + 2; self.alvoVel = math.clamp(h * 0.9, 2.6, vel) end; if h < 0.75 and math.abs(self.pos.Y - o.l.Y) < 0.9 then self:pousar(); self:empoleirar(o.g); self:efeito("pousa"); self:estado("vive"); self.desce = nil; self.m:SetAttribute("Fugindo", nil) end return
		end
		if h < 2.2 and self.pos.Y - o.l.Y < 1.6 then self.pos = V(self.pos.X, o.l.Y, self.pos.Z); self:pousar(); self:efeito("pousa"); self:estado("vive"); self.pose = "Parado"; self.prox = t + (E.soVoa and R(5, 10) or R(0.6, 2)); self.desce = nil; self.m:SetAttribute("Fugindo", nil) end
	elseif o.modo == "mergulha" then
		local x = B.porModelo[self.alvo]; if not x or t > o.ate then self:sobeDeNovo(t) return end
		local v = x.p - self.pos; local h = (v * XZ).Magnitude; self.alvoY = x.p.Y + 1.5; self.desce = E.mergulho and 34 or 24; if not o.bateu then o.v = math.clamp(h / (math.max(0, self.pos.Y - self.alvoY) / self.desce + 0.35), 15, E.mergulho or math.min(vel * 1.35, 38)) end; self:ir(x.p, o.v)      -- avanca no ritmo da descida: rapido demais, passava por cima de quem estava parado
		if h < self.vel * (self.C.Ataque and self.C.Ataque.dano or 0.45) + x.r + 1.5 and self:livre() and not o.bateu then o.bateu = true; self:agir("Ataque", { dur = 1.1, ao = function(s) local y = B.porModelo[s.alvo]; if y and s:dist(y) < s.E.briga.alc and math.abs(y.p.Y - s.pos.Y) < 7 then s:ferir(y, s.E.briga.dano) end; s.passa = os.clock() + 0.25 end }) end
		if o.bateu and self.passa and t > self.passa then self.passa = nil; self:sobeDeNovo(t) end
	elseif o.modo == "sobe" then
		self.altAlvo = E.alt; self.desce = nil; self.alvoY = nil; local x = B.porModelo[self.alvo]; if x and (self:dist(x) > 26 or t > o.ate - 2) then local c = x.p; local v = (self.pos - c) * XZ; local q = math.atan2(v.Z, v.X) + 0.6 * o.s; self:ir(V(c.X + math.cos(q) * 30, 0, c.Z + math.sin(q) * 30), vel) end
		if t > o.ate then if x and self.mergulhos < 3 and ((x.p - P.pos) * XZ).Magnitude < E.briga.persegue and not (E.briga.quando == "fraco" and (x.vida or 1) > 0.5) then self.voo = { modo = "mergulha", ate = t + 5, s = o.s, alt = 1 } else self.alvo, self.alvoCorpo = nil, nil; self:voar("circula", R(10, 20)) end end
	end
end
function B:sobeDeNovo(t) self.mergulhos = (self.mergulhos or 0) + 1; self:rumar(self:frente(), self.E.voaVel); self.voo = { modo = "sobe", ate = t + self.E.briga.cad * R(0.8, 1.2), s = rng:NextNumber() < 0.5 and 1 or -1, alt = 1 }; self.desce, self.alvoY = nil, nil end

-- ------------------------------------------------------------------ brigar
function B:atacar(m)
	if self.morto or not m then return end; local x = B.porModelo[m]; if not x then return end; local br = self.E.briga; self.alvo, self.alvoCorpo = m, m; self.golpes = 0; self.enterrado, self.casco = nil, nil
	if br.mergulha then self.mergulhos = 0; self:voar("circula", 4); self.voo = { modo = "sobe", ate = os.clock() + 1.6, s = self.voo.s, alt = 1 } return end
	if br.bando then self:alarmar(m, true) end; self:soltar(); self:estado("luta"); self.pose = "Alerta"
end
function B:desiste(t) self.alvo, self.alvoCorpo, self.carga = nil, nil, nil; self.m:SetAttribute("EmAtaque", nil); self:estado("volta"); self:parar() end
function B:luta(t)
	local E = self.E; local br = E.briga; local x = B.porModelo[self.alvo]; if not x or self:tempo() > (br.seg or 14) and not (self.ultGolpe and t - self.ultGolpe < 3) or ((x.p - self.P.pos) * XZ).Magnitude > E.raio + br.persegue then self:desiste(t) return end
	if br.uma and self.golpes >= 1 then self.alvo, self.alvoCorpo = nil, nil; self:fugir(x) return end
	if self.carga or not self:livre() then return end; local v = (x.p - self.pos) * XZ; local n = v.Magnitude; local u = n > 0.1 and v.Unit or self:frente(); local vao = n - x.r - self.F.bf * 0.85; local dy = math.abs(dif(self.yaw, yawDe(u))); local iv = br.investe
	if iv and t > self.tInv and vao > iv.de * 0.75 and vao < iv.ate and dy < 0.7 and self:cabe(u, math.min(vao, 18)) then      -- raspa o chao e dispara em linha reta
		self.tInv = t + iv.espera * R(0.85, 1.25); self:parar(x.p); self.carga = { t = t, solta = t + 0.6 }; self:efeito("raspa"); return
	end
	if vao < br.alc * 0.6 and t > self.tGolpe then
		if dy > 0.5 then self:parar(x.p) return end; self.tGolpe = t + br.cad * R(0.85, 1.2); self.golpes += 1; self:parar(x.p); self:efeito("golpe")
		self:agir("Ataque", { trava = true, dur = 0.9, ao = function(s) local y = B.porModelo[s.alvo]; if not y then return end; local w = (y.p - s.pos) * XZ; if w.Magnitude - y.r - s.F.bf * 0.85 < br.alc and math.abs(y.p.Y - s.pos.Y) < 6 and math.abs(dif(s.yaw, yawDe(w))) < 0.85 then s:ferir(y, br.dano) end end }); return
	end
	if t < self.tGolpe and E.miudo and vao < br.alc then self:parar(x.p) return end      -- os pequenos esperam de frente
	if t < self.tGolpe and vao < 7 then local q = dirDe(yawDe(-u) + (self.sorte > 0.5 and 0.8 or -0.8)); self:ir(x.p + q * (x.r + self.F.bf + 4.5), br.vel * 0.55) else self:ir(x.p - u * (x.r + self.F.bf * 0.7), br.vel) end
end
function B:quadro(dt)                                                       -- a cada passo: a carga em linha reta
	local c = self.carga; if not c or self.morto then return end; local t = os.clock(); local iv = self.E.briga.investe; local x = B.porModelo[self.alvo]
	if not c.dir then if t >= c.solta then if not x then self.carga = nil return end; local v = (x.p + (x.vel or V(0, 0, 0)) * 0.3 - self.pos) * XZ; c.dir = v.Magnitude > 0.1 and v.Unit or self:frente(); c.fim = t + math.min(2, (v.Magnitude + 9) / iv.vel + 0.25); self.bloqueado = false; self.m:SetAttribute("EmAtaque", "Investida") end return end
	self:rumar(c.dir, iv.vel); local acaba = t > c.fim or self.bloqueado
	if x and not c.bateu then local b = self.pos + self:frente() * self.F.bf * 0.7; if ((x.p - b) * XZ).Magnitude < x.r + 2.1 and math.abs(x.p.Y - self.pos.Y) < 5 then c.bateu = true; self:ferir(x, iv.dano, true); c.fim = math.min(c.fim, t + 0.25) end end
	if acaba then self.carga = nil; self:parar(x and x.p); self.tGolpe = t + 0.9; self.m:SetAttribute("EmAtaque", nil) end
end
function B:ferir(x, dano, investida)
	local a = x.m; self.ultGolpe = os.clock(); self.m:SetAttribute("UltimoCombate", agora()); local h = a:FindFirstChildOfClass("Humanoid")
	if h then
		if h.Health <= 0 then return end; local plr = Players:GetPlayerFromCharacter(a); local g = plr and SS:FindFirstChild("Armas_Guarda"); local gi = plr and investida and SS:FindFirstChild("Golpe_Especial"); local res
		if gi then local ok, r = pcall(gi.Invoke, gi, plr, "investida", self.m, 0); res = ok and r or nil; if res == "esquivou" or res == "perfeito" then dano = 0 end      -- derruba; so o dash ou o bloqueio perfeito salvam
		elseif g then local ok, d, r = pcall(g.Invoke, g, plr, dano, self.pos + V(0, 1.5, 0), self.m); if ok and type(d) == "number" then dano, res = d, r end end
		if res == "perfeito" then self.tGolpe = os.clock() + 1.8; if not self.voa then self.carga = nil; self:agir("Dano", { trava = true }) end end; if dano > 0 then h:TakeDamage(dano) end
		if plr then for _, n in ipairs({ "Lobo_DonoAtacado", "Dragao_DonoAtacado", "Crocodilo_DonoAtacado", "Basilisco_DonoAtacado", "Bufalo_DonoAtacado", "Leao_DonoAtacado", "Escorpiao_DonoAtacado" }) do local ev = SS:FindFirstChild(n); if ev and ev:IsA("BindableEvent") then ev:Fire(plr, self.m) end end end
	else local f = a:FindFirstChild("ReceberDano"); if f then task.spawn(pcall, f.Invoke, f, dano, "fisico", self.m) end end
end

-- ------------------------------------------------------------------ apanhar e morrer
function B:receber(v, el, fonte)
	if type(v) ~= "number" or v ~= v or v <= 0 or self.morto then return 0, "invalido" end; local E, t = self.E, os.clock(); local plr, uid
	if typeof(fonte) == "Instance" and fonte:IsA("Model") then
		if fonte:GetAttribute("Fauna") then return 0, "fauna" end; plr = Players:GetPlayerFromCharacter(fonte); uid = plr and plr.UserId or fonte:GetAttribute("CavaleiroUserId") or fonte:GetAttribute("DonoUserId"); if uid == 0 then uid = nil end; if plr then v *= ESPADA / E.golpes elseif not uid and E.caca then v *= E.vida / 60 end      -- fera selvagem cacando: umas 5 mordidas de lobo
	else fonte = nil end
	if self.enterrado then v *= 0.5 end; if self.casco then v *= E.casco; self:efeito("casco"); self.maxCasco = math.max(self.maxCasco, t + 3) end
	if E.frente and fonte and not self.enterrado then local w = (fonte:GetPivot().Position - self.pos) * XZ; if w.Magnitude > 0.1 and w.Unit:Dot(self:frente()) > 0.45 then v *= E.frente; self:efeito("casco") end end
	self.vida = math.max(0, self.vida - v); local m = self.m; m:SetAttribute("Vida", self.vida); m:SetAttribute("UltimoDano", agora()); m:SetAttribute("UltimoCombate", agora()); if uid then self.feriu[uid] = (self.feriu[uid] or 0) + v end; self.raiva = self.raiva or setmetatable({}, { __mode = "k" }); if fonte then self.raiva[fonte] = t + 30 end
	if self.vida <= 0 then self:morrer(uid) return v, "morreu" end
	if self:livre() and not self.casco and not self.enterrado and not self.voa and not self.carga and t > self.tReac then self.tReac = t + 1.3; self:agir("Dano", {}) end
	if E.espinho and fonte and t > self.tEric and (fonte:GetPivot().Position - self.pos).Magnitude < 10 then self:ericar(t) end
	if not fonte then return v, "acertou" end; local alvo = fonte; if plr then for x in pairs(B.porModelo) do if x:GetAttribute("CavaleiroUserId") == plr.UserId then alvo = x end end end; local x = B.porModelo[alvo] or { m = alvo, p = fonte:GetPivot().Position, v = 0, r = 1.2, vida = 1 }
	if E.briga and (not E.soFoge or self.vida > E.vida * 0.35 and self:dist(x) < 7 and rng:NextNumber() < 0.5) and B.porModelo[alvo] then if self.est ~= "luta" and not (self.est == "voa" and self.alvo) then self:atacar(alvo) end
	elseif self.enterrado and rng:NextNumber() < 0.7 then self.enterrado = nil; self.medo = alvo; self:soltar(); self.pose = "Parado"; self.etapa = "corre"; self.t0 = t
	elseif self.est ~= "foge" and not (self.est == "voa" and self.voo.modo == "foge") then self:fugir(x) else self.medo = alvo end
	return v, "acertou"
end
function B:morrer(uid)
	if self.morto then return end; self.morto = true; local m = self.m; self.vida = 0; m:SetAttribute("Vida", 0); m:SetAttribute("Estado", "Morto"); m:SetAttribute("EmAtaque", nil); m:SetAttribute("Fugindo", nil); self.carga, self.casco, self.enterrado = nil, nil, nil; self.nada = nil; self:parar(); self:soltar(); self.vel = 0; self.col.CanCollide = false; self.est = "morto"
	if self.voa or self.galho or not self.C.Morte then self.caindo = { v = self.vs or 0 }; self.rola = 0; self:laco("Morto", 1, 0.15) else self:bola(false); self:agir("Morte", { trava = true, depois = "Morto", fim = function(s) s.quieto = true end }) end
	self.m:SetAttribute("Voando", nil); if self.aoMorrer then task.spawn(self.aoMorrer, self, uid) end
end
function B:cair(dt)                                                         -- abatido no ar: cai ate o chao
	local c = self.caindo; c.v -= 70 * dt; local np = self.pos + self:frente() * (self.vel * dt) + V(0, c.v * dt, 0); local y, n = (self.E.galho and Corpo.terra or Corpo.chao)(self.pos, 3, 200); local f = y and Corpo.fundo(np, y) or 0; if f > 1.5 then y += f - 0.4 end
	if y and np.Y <= y + 0.05 then np = V(np.X, y, np.Z); self.caindo = nil; self.voa = false; self.inc, self.rola = 0, 0; self.norm = n and V(0, 1, 0):Lerp(n, 0.9).Unit or V(0, 1, 0); self.quieto = true; self:efeito("tomba") end; self.pos = np; self.inc = self.caindo and math.max(-0.9, self.inc - dt * 2) or 0; self:por()
end
local PASSO = { vive = "vive", alerta = "alerta", aviso = "aviso", foge = "foge", volta = "volta", voa = "voaPensa", luta = "luta" }
function B:pensar(t) if self.morto then return end; local f = PASSO[self.est]; if f then self[f](self, t) end end
function B:andar(dt)
	if self.quieto then return end; if self.caindo then self:cair(dt) return end; if self.morto then local a = self.acao; if a then a.t += dt; if a.depois and a.t > a.dur * 0.6 then a.depois = nil; self:laco("Morto", 1, 0.1) end; if a.t >= a.dur - 0.02 then self.acao = nil; if a.fim then a.fim(self) end end else self.quieto = true end return end
	self:quadro(dt); self:passo(dt)
end
return B
