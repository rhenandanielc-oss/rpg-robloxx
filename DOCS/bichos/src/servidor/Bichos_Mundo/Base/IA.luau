-- Bichos_Mundo/Base/IA (28/12): a vida e a luta de cada animal desta base (nasceu da IA do Leao, do Escorpiao e do Bufalo, ja testadas). O que muda de uma especie para outra esta em
-- Config (medidas, golpes, rotina) e em Poderes (o que cada poder faz e quando o selvagem usa). Longe ele para e olha; perto avisa; quem insiste leva o ataque. Regra 19: da mesma especie
-- nao brigam. Ferramentas prontas para os poderes: M:pular, M:investir, M:atirar, M:prender/soltar, M:emArea, M:impulsionar.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local SS = game:GetService("ServerStorage"); local RS = game:GetService("ReplicatedStorage")
local Com = require(script.Parent.Comum); local Est = require(script.Parent.Estados); local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new()
local agora, dono, raizDe, vivo, segura, raioDe, ponto, desviou, velDe = Com.agora, Com.dono, Com.raizDe, Com.vivo, Com.segura, Com.raioDe, Com.ponto, Com.desviou, Com.velDe
return function(X)
local C = X.C; local Corpo = X.pega("Corpo"); local B = C.corpo; local M = {}; M.__index = M; local E = {}; M.E = E
local function entre(t) return rng:NextNumber(t[1], t[2]) end
local function caca(a) return CS:HasTag(a, "Presa") and not a:GetAttribute("Miudo") or C.miudas ~= nil and C.miudas[a:GetAttribute("FaunaId") or ""] == true end      -- bicho que ele come
local function igual(a) local e = a:GetAttribute("Especie"); return e == C.especie or C.parentes ~= nil and e ~= nil and C.parentes[e] == true end      -- mesma especie (os dois lobos contam como uma)
local function outra(a) return not dono(a) and a:GetAttribute("Especie") ~= nil and not igual(a) and not a:GetAttribute("Fauna") and not CS:HasTag(a, "Presa") and not CS:HasTag(a, "FaunaAnimal") end      -- selvagem grande de outra especie (regra 19)
local function enxerga(s, a) return Com.enxerga(s.m, s.c:boca() + V(0, 2 * s.c.k, 0), a) end
M.util = { caca = caca, outra = outra, agora = agora, dono = dono, raizDe = raizDe, vivo = vivo, segura = segura, raioDe = raioDe, ponto = ponto, enxerga = enxerga, entre = entre, desviou = desviou, velDe = velDe, rng = rng }
local RE = RS:WaitForChild("BichosEfeito"); function M.mostrar(tipo, t) RE:FireAllClients("mostra", tipo, t) end      -- desenho de um poder em todas as telas (tiro, onda, cupula...)

-- op: H (territorio) ou nil, papel, k, vida, dano, res, esq, mods, aoMorrer
function M.novo(m, op)
	local s = setmetatable({ m = m, c = Corpo.novo(m, op.mods), op = op, H = op.H, papel = op.papel, est = "vida", t = 0, raiva = {}, ultDano = -99, bateu = {}, tGolpe = 0, seguidos = 0, nSeg = 0, impulsos = {} }, M); Com.fichas[m] = s; s.c:tamanho(op.k); s.dano, s.res, s.esq = op.dano, op.res, op.esq or C.esquiva or 0; s.fRec = 1; s.eMax, s.eSeg = C.energia, C.energiaSeg
	for k, v in pairs({ Criatura = true, Especie = C.especie, Bicho = X.id, Elemento = C.elemento, NomeExibicao = C.nome, VidaMax = op.vida, Vida = op.vida, DonoUserId = 0, Porte = op.k * B.comprimento > 34 and "gigante" or op.k * B.comprimento > 13 and "grande" or "medio", Escala = op.k, CorpoRaio = B.raio * op.k, Selvagem = true, Energia = s.eMax }) do m:SetAttribute(k, v) end
	local f = m:FindFirstChild("ReceberDano") or Instance.new("BindableFunction"); f.Name = "ReceberDano"; f.OnInvoke = function(v, el, fonte) return s:receber(v, el, fonte) end; f.Parent = m
	s.c.calmo = "Repouso"; s.rec = {}; for n in pairs(C.poderes) do s.rec[n] = 0 end; s.energia = s.eMax; if X.Poderes.novo then X.Poderes.novo(s) end; return s
end
function M:estado(e, dur) if self.est ~= e then self:largarPoder(); self.m:SetAttribute("Estado", e == "morto" and "Morto" or e); self.c.modo = nil end; self.est = e; self.t = 0; self.ate = dur or 1e9; self.sub = nil end
local function segurarFim(c, nome, vale) local f = c:faixa(nome); local a = c:clipe(nome); if f and a and vale() then f:Play(0, 1, 0); f.TimePosition = math.max(0, a.dur - 0.04) end end      -- fica na ultima pose (quando nao ha um movimento proprio para isso)
function M:postura(p)                                                        -- "Deitado", "Sentado" (Config.posturas) ou nil (em pe)
	local c = self.c; if c.postura == p or self.est == "morto" then return end; local era = c.postura and C.posturas[c.postura]; if era and era.segura then local f = c:faixa(era.desce); if f then f:Stop(0.3) end end
	if p then local q = C.posturas[p]; c.postura = p; c:parar(); local vale = function() return c.postura == p end; c:agir(q.desce, { trava = true, mistura = 0.3, solta = q.segura and 0 or 0.1, vel = q.vel, fim = q.segura and function() segurarFim(c, q.desce, vale) end or nil }); if not q.segura then c:locomover(q.fica, 1, 0.5) end
	elseif era then
		c.postura = nil; local son = self.sono; if vivo(self.m) then local v = self.est == "vida" and 1.1 or 2; local function sobe() c:agir(era.sobe, { trava = true, mistura = 0.25, solta = 0.15, vel = v }) end
			if son and era.sono then c:agir(era.sono[3], { trava = true, mistura = 0.25, solta = 0.05, vel = v * 1.2, fim = function() if c.postura == nil and vivo(self.m) then sobe() end end }) else sobe() end end      -- estava dormindo: acorda e so depois levanta
	end; self.sono = nil
	self.m:SetAttribute("Postura", c.postura)
end
function M:longe(p) return ((p - self.c.pos) * XZ).Magnitude end
function M:impulsionar(chave, v, seg) self.impulsos[chave] = { v, os.clock() + seg }; self:animo() end      -- mais rapido (ou mais lento) por um tempo
function M:animo() local x, t = 1, os.clock(); for n, q in pairs(self.impulsos) do if t > q[2] then self.impulsos[n] = nil else x *= q[1] end end; self.c.animo = x ~= 1 and x or nil end

-- ------------------------------------------------------------------ quem ele pode atacar
function M:pode(a)
	if a == self.m or not vivo(a) then return false end; local r = raizDe(a); if not r then return false end
	if Players:GetPlayerFromCharacter(a) then return not segura(r.Position) and not a:GetAttribute("Protegido") end
	if not a:FindFirstChild("ReceberDano") or a:GetAttribute("Enterrado") then return false end
	return not (igual(a) and (not dono(a) or not self.raiva[a])) and not segura(r.Position)
end
function M:emVolta(r, todos)
	local L = {}; for _, q in ipairs(Players:GetPlayers()) do if q.Character and self:pode(q.Character) and self:longe(raizDe(q.Character).Position) < r then table.insert(L, q.Character) end end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and (todos and not a:GetAttribute("Fauna") or a == self.alvo or a == self.presa or self.raiva[a]) and (a:GetPivot().Position - self.c.pos).Magnitude < r + 6 + raioDe(a) and self:pode(a) then table.insert(L, a) end end; return L
end
function M:comRaiva() local mel, md; for a in pairs(self.raiva) do if self:pode(a) then local d = self:longe(raizDe(a).Position); if d < 90 and (not md or d < md) then mel, md = a, d end end end; return mel end
function M:emArea(o, raio, op)                                               -- todos em volta de um ponto. op: alto, baixo, cone = {direcao, meio angulo}. Devolve { {alvo, distancia da borda, ponto}, ... }
	op = op or {}; local L = {}; local alto, baixo = op.alto or 9 * self.c.k, op.baixo or 7
	for _, x in ipairs(self:emVolta(raio + self:longe(o) + 8, true)) do local q = ponto(x, o); local v = (q - o) * XZ; local rr = raioDe(x); local h = q.Y - (x:FindFirstChildOfClass("Humanoid") and 3 or 0) - o.Y
		if v.Magnitude - rr < raio and h < alto and h > -baixo and not desviou(x) and (not op.cone or v.Magnitude < rr + 2 or v.Unit:Dot(op.cone[1]) > math.cos(math.rad(op.cone[2]) + math.min(0.5, rr / math.max(4, v.Magnitude)))) then table.insert(L, { x, math.max(0, v.Magnitude - rr), q }) end end; return L
end

-- ------------------------------------------------------------------ ferir e apanhar
-- op: fura (parte da defesa que ignora), livre (ja esta preso: nao passa pelo bloqueio), investe (derruba), el (elemento)
function M:ferir(a, dano, origem, op)
	if not self:pode(a) then return "nada" end; op = op or {}; dano *= self.dano; local W = X.Poderes; if W.bater then dano = W.bater(self, a, dano, op) end; if a == self.presa and not dono(self.m) and a:GetAttribute("Miudo") then dano *= 2 end; dano *= Est.valeGolpe(self.m)
	local h = a:FindFirstChildOfClass("Humanoid"); self.m:SetAttribute("UltimoCombate", agora()); if dano <= 0 then return "nada" end
	if h then
		local plr = Players:GetPlayerFromCharacter(a); local g = plr and SS:FindFirstChild("Armas_Guarda"); local res
		if op.investe and plr then local f = SS:FindFirstChild("Golpe_Especial"); local ok, x = pcall(function() return f:Invoke(plr, "investida", self.m, 0) end); x = ok and x or nil; if x == "esquivou" then return "nada" elseif x == "perfeito" then dano, res, g = 0, x, nil elseif x == "derrubou" then res, g = x, nil end end      -- investida joga a pessoa para tras (regra de todas)
		if g and not op.livre then local ok, d, r = pcall(g.Invoke, g, plr, dano, origem, self.m); if ok and type(d) == "number" then if op.fura and r == "bloqueou" then d += (dano - d) * op.fura end; dano, res = d, r end end
		if res == "perfeito" then self.aberto = os.clock() + 1.6; if vivo(self.m) and not self.ch then self.c:agir("ReacaoGolpe", { mistura = 0.08 }) end end
		if dano > 0 then h:TakeDamage(dano); if W.acertou then W.acertou(self, a, dano, op) end end; if plr then Com.avisarDono(plr, self.m) end; return res or "acertou"
	end
	local f = a:FindFirstChild("ReceberDano"); if not f then return "nada" end; if op.fura then dano /= 1 - op.fura * math.clamp(a:GetAttribute("Resistencia") or 0.12, 0, 0.6) end; local ok, v = pcall(f.Invoke, f, dano * C.contraAnimal, op.el or "fisico", self.m); local foi = ok and type(v) == "number" and v > 0; if foi and W.acertou then W.acertou(self, a, dano, op) end; return foi and "acertou" or "nada"
end
function M:receber(v, el, fonte)
	if type(v) ~= "number" or v ~= v or v <= 0 or not vivo(self.m) then return 0, "invalido" end; if self.m:GetAttribute("Petrificado") then self.m:SetAttribute("Petrificado", nil); return 0, "pedra" end
	local W = X.Poderes; local fisico = el == nil or el == "fisico"
	if fonte and typeof(fonte) == "Instance" and fonte:IsA("Model") then
		if igual(fonte) and not dono(fonte) and not dono(self.m) then return 0, "mesma especie" end
		if fisico then v *= Est.valeGolpe(fonte); if v <= 0 then self.m:SetAttribute("Errou", agora()) return 0, "errou" end end
		if Players:GetPlayerFromCharacter(fonte) then v *= self.papel == "filhote" and C.armaFilhote or C.arma end          -- as armas ja vem multiplicadas pela vida do animal: aqui volta ao numero de golpes desejado
		local esq = math.min(C.tetoEsquiva or 1, self.esq + (self.esqMais or 0)); if fisico and esq > 0 and os.clock() > (self.tEsq or 0) and self.est ~= "caido" and not self.c.postura and not self.presoDe and not self.ch and rng:NextNumber() < esq then      -- esquiva: escorrega para o lado
			self.tEsq = os.clock() + 1.6; self.m:SetAttribute("Esquivou", agora()); local N = C.clipes and C.clipes.esquiva; local lado = rng:NextNumber() < 0.5 and 1 or -1; if N and self.c:livre() then self.c:agir(lado == 1 and N[2] or N[1], { mistura = 0.08, solta = 0.2, vel = 1.3 }); self.c.desliza = { t = 0, de = 0.05, ate = 0.45, lado = lado, dist = 4.5 * self.c.k } end
			if self.H then self.H:ferido(self, fonte) elseif self.est ~= "luta" and self:pode(fonte) then self.raiva[fonte] = os.clock() + 40; self:atacar(fonte) end; return 0, "errou" end
	else fonte = nil end
	do local red = self.res + (fisico and C.couraca or 0); if self.duro and os.clock() < self.duro[2] then red += self.duro[1] end; if (self.m:GetAttribute("GuardaAte") or 0) > agora() then red += self.m:GetAttribute("GuardaParte") or 0 end; v *= 1 - math.min(red, C.tetoReducao) end
	if W.receber then v = W.receber(self, v, el, fonte) or v; if v <= 0 then return 0, "defendeu" end end
	if self.escudo and os.clock() < self.escudo.ate then local d = math.min(v, self.escudo.v); self.escudo.v -= d; v -= d; if self.escudo.mudou then self.escudo.mudou(d) end; if v <= 0.01 then return d, "escudo" end end
	local vida = math.max(0, self.m:GetAttribute("Vida") - v); self.m:SetAttribute("Vida", vida); self.m:SetAttribute("UltimoDano", agora()); self.m:SetAttribute("UltimoCombate", agora()); self.ultDano = os.clock()
	if fonte then self.bateu[fonte] = (self.bateu[fonte] or 0) + v; self.raiva[fonte] = os.clock() + 40; self.ultBateu = fonte end
	if vida <= 0 then self:morrer(); if self.H and fonte then self.H:ferido(self, fonte) end return v, "morreu" end
	if self.H then self.H:ferido(self, fonte) elseif self.est ~= "luta" and self.est ~= "segura" and fonte and self:pode(fonte) then self:atacar(fonte) end
	if self.c:livre() and not self.ch and not self.c.postura and os.clock() > (self.tReac or 0) and v > C.golpe * 0.4 then self.tReac = os.clock() + 1.8; local mov = math.abs(self.c.vel) > 1 and self.c:clipe("ReacaoGolpeMov") ~= nil; if mov or math.abs(self.c.vel) < 1 then self.c:agir(mov and "ReacaoGolpeMov" or "ReacaoGolpe", { mistura = 0.1 }) end end
	return v, "acertou"
end
function M:morrer()
	local m, c = self.m, self.c; self:soltar("morreu"); self:largarPoder(); if c.salto then local z = c.salto; if z.f then z.f:Stop(0.2) end; c.salto = nil; c.acao = nil; m:SetAttribute("NoAr", nil); local y = Corpo.chao(c.pos, 6, 60); if y then c.pos = V(c.pos.X, y, c.pos.Z) end end
	c.dest = nil; self:estado("morto"); m:SetAttribute("Incapacitado", true); m:SetAttribute("EmAtaque", nil); m:SetAttribute("Postura", nil); c.postura = "Morte"; c.morto = true; c:parar(); local D = C.morte; if D.fica then c:locomover(D.fica, 1, 0.5) end; c:agir(D.clipe, { mistura = 0.2, vel = D.vel, solta = D.fica and 0.1 or 0, fim = not D.fica and function() segurarFim(c, D.clipe, function() return c.morto end) end or nil })
	local quem, mais = nil, 0; for a, d in pairs(self.bateu) do local p = Players:GetPlayerFromCharacter(a) or (a.Parent and dono(a) and Players:GetPlayerByUserId(dono(a))); if p and d > mais then quem, mais = p, d end end
	if self.op.aoMorrer then self.op.aoMorrer(self, quem) end
end

-- ------------------------------------------------------------------ poderes: gasto, golpe basico
function M:pronto(n) return os.clock() >= self.rec[n] and self.energia >= C.poderes[n].gasto and vivo(self.m) end
function M:gasta(n) self.rec[n] = os.clock() + C.poderes[n].recarga * self.fRec; self.energia -= C.poderes[n].gasto; self.m:SetAttribute("Energia", math.floor(self.energia)) end
function M:largarPoder() self.m:SetAttribute("Preparando", nil); if self.ch then self:fimInvestida("parou") end; if self.H then self.H:solta(self) end; if self.m:GetAttribute("EmAtaque") then self.m:SetAttribute("EmAtaque", nil) end; self.c.giro = nil; if X.Poderes.largar then X.Poderes.largar(self) end end
function M:naFrente(a, alc, meia, o, alto)                                   -- 'a' esta dentro da faixa a frente? (medidas do adulto)
	local c = self.c; local k, f = c.k, c:frente(); local lt = V(-f.Z, 0, f.X); local q = ponto(a, o); local rr = raioDe(a); local v = (q - c.pos) * XZ; local fr, h = v:Dot(f), q.Y - c.pos.Y
	return fr > (B.dentro or 0.2) * B.pega * k and fr < alc * k + rr and math.abs(v:Dot(lt)) < meia * k + rr and h < (alto or B.sobe or B.boca[2] * 1.3) * k + rr and h > -6 and not desviou(a), fr - rr
end
function M:golpear(parado)                                                   -- um golpe basico, depois o outro
	local c = self.c; self.seguidos += 1; local L = C.basicos[parado and "parado" or "mov"]; local nome = X.Poderes.basico and X.Poderes.basico(self, parado) or L[(self.seguidos - 1) % #L + 1]; local G = C.golpes[nome]; self.m:SetAttribute("EmAtaque", G.tipo or "Golpe"); self.m:SetAttribute("Golpe", nome); if parado and self.alvo and raizDe(self.alvo) then c.olha = raizDe(self.alvo).Position end
	local vel = (G.vel or 1.2) * (self.velAtaque or 1); local dur = c:agir(nome, { trava = parado, vira = true, vel = vel, mistura = 0.08, solta = 0.12, tAo = G[1], ao = function()
		if self.m:GetAttribute("EmAtaque") == (G.tipo or "Golpe") then self.m:SetAttribute("EmAtaque", nil) end; if not vivo(self.m) then return end; local o = c:lugar(B.pega * 0.8) + V(0, B.boca[2] * 0.4 * c.k, 0); local fez
		for _, a in ipairs(self:emVolta(G[2] * 1.3 * c.k + 5, self.carona ~= nil)) do if self:naFrente(a, G[2], G[3], o) and self:ferir(a, C.golpe * (G.f or 1), o, G) ~= "nada" then fez = true end end
		self.m:SetAttribute("Bateu", nome .. "#" .. math.floor(agora() * 10)); if fez then self.m:SetAttribute("Acertou", agora()) end
	end }); self.tGolpe = os.clock() + dur * (G.repete or 0.9) + entre(C.intervalo); return dur
end
-- poder com um so instante: gasta, liga EmAtaque, toca o movimento e chama fn no instante. op: clipe, mov (clipe andando), bate, bateMov, vel, trava, solta, preso (nao desliga EmAtaque no instante)
function M:lancar(id, nome, mov, op, fn)
	local c = self.c; self:gasta(id); self.m:SetAttribute("EmAtaque", nome); self.m:SetAttribute("Poder", nome .. "#" .. math.floor(agora() * 10)); local clipe = mov and op.mov or op.clipe; local vel = mov and op.velMov or op.vel or 1
	local dur = c:agir(clipe, { trava = not (mov and op.mov) and op.trava ~= false, vira = true, vel = vel, mistura = op.mistura or 0.12, solta = op.solta or 0.2, inicio = op.inicio, tAo = mov and op.mov and op.bateMov or op.bate, ao = function() if not op.preso then self:fimPoder(nome) end; if vivo(self.m) then fn() end end, fim = function() self:fimPoder(nome); if op.fim then op.fim() end end })
	self.tGolpe = os.clock() + dur + (op.depois or 0.15); return dur
end
function M:fimPoder(nome) if self.m:GetAttribute("EmAtaque") == nome then self.m:SetAttribute("EmAtaque", nil) end end

-- ------------------------------------------------------------------ pular: sai do chao e cai no ponto. op: nome, prep, impacto = fn(ponto), acaba
function M:pousoEm(id, a)                                                     -- onde cair para acertar 'a': ele fica na frente, ao alcance
	local S, c = C.poderes[id], self.c; local r = raizDe(a); if not r then return nil end; local v = (r.Position - c.pos) * XZ; if v.Magnitude < 1 then return nil end; local gente = a:FindFirstChildOfClass("Humanoid"); local T = math.clamp(v.Magnitude / S.vel, 0.45, S.arMax or 0.95); local p = r.Position + (gente and r.AssemblyLinearVelocity or V()) * XZ * T * 0.7
	v = (p - c.pos) * XZ; local falta = B.pega * 0.85 * c.k + raioDe(a); return c.pos + v.Unit * math.clamp(v.Magnitude - falta, S.de * 0.5, S.ate) + V(0, p.Y - (gente and 3 or 0) - c.pos.Y, 0), p
end
function M:pular(id, p, a, op)                                               -- p = ponto ja conferido (Corpo:podeSaltar)
	local c, S = self.c, C.poderes[id]; self:gasta(id); self.m:SetAttribute("Preparando", op.nome); self.m:SetAttribute("Poder", op.nome .. "#" .. math.floor(agora() * 10)); self.saltando = true
	c:saltar(p, { segue = a and S.segue or nil, prep = S.prepara or 1.4, ar = math.clamp(self:longe(p) / S.vel, 0.45, S.arMax or 0.95), alto = S.alto and math.min(S.alto, 0.32 * self:longe(p)) or nil, acaba = self.carona and op.acabaMontado or op.acaba, mira = a and function() if not vivo(a) then return nil end; local q = self:pousoEm(id, a); return q and self:longe(q) <= S.ate + 3 and c:podeSaltar(q, raizDe(a).Position) or nil end or nil,
		sai = function() self.m:SetAttribute("Preparando", nil); self.m:SetAttribute("EmAtaque", op.nome); self.m:SetAttribute("Saltou", agora()) end,
		pousa = function() self.m:SetAttribute("EmAtaque", nil); self.m:SetAttribute("Pousou", agora()); if vivo(self.m) then op.impacto(c:lugar(B.pega * 0.6)) end end, fim = function() self.saltando = nil; self.tGolpe = os.clock() + 0.1 end })
end
function M:pularMirado(id, dir, a, op)                                       -- montado: cai no alvo, no ponto da mira ou no ponto livre mais longe naquela direcao
	local c, S = self.c, C.poderes[id]; if a then local q = self:pousoEm(id, a); q = q and self:longe(q) <= S.ate and c:podeSaltar(q, raizDe(a).Position); if q then self:pular(id, q, a, op) return true end end; local quer = math.clamp(self.quer or S.ate * 0.7, S.de, S.ate)
	for _, f in ipairs({ 1, 0.85, 0.7, 0.55, 0.4 }) do local x = math.max(S.de, quer * f); local q = c:podeSaltar(c.pos + dir * x + V(0, 2, 0)); if q then self:pular(id, q, nil, op) return true end end; return false
end

-- ------------------------------------------------------------------ investir: corre reto, joga quem estiver no caminho e para no que e grande. op: nome, fator, vel, alcance, impacto = fn(alvo, resultado), fim = fn(motivo)
function M:investir(id, a, dir, op)
	local c, K = self.c, C.poderes[id]; self:gasta(id); self.m:SetAttribute("Poder", op.nome .. "#" .. math.floor(agora() * 10)); c:largar(0.2); c.emCarga = {}; c.trombou = nil; c:solido(false); c.direto = true; c.giroFixo = math.rad(op.giro or K.giro or 45); c.impulso = 4; c.vel = math.max(c.vel, 8)
	self.ch = { id = id, op = op, a = a, de = c.pos, t = os.clock(), dir = dir or c:frente(), fim = op.alcance or K.alcance, vel = (op.vel or K.vel) * (0.7 + 0.3 * math.min(1, c.k)), preso = self.montada == true, dura = op.dura or K.dura or 3.8 }
	self.sub = "investe"; self.m:SetAttribute("Preparando", nil); self.m:SetAttribute("EmAtaque", op.nome); c.cadaPasso = function() self:naInvestida() end; if op.clipe then c:agir(op.clipe, { mistura = 0.1, solta = 0.15, vel = op.velClipe }) end
end
function M:naInvestida()                                                     -- todo quadro, enquanto corre
	local c, x = self.c, self.ch; if not x then return end; local k, f, K, op = c.k, c:frente(), C.poderes[x.id], x.op; local andou = self:longe(x.de); local r = x.a and vivo(x.a) and raizDe(x.a)
	if r and not x.passou then local v = (r.Position - c.pos) * XZ; if v:Dot(f) < 3 * k or v.Magnitude < 5 * k then x.passou = true; x.dir = f; if not x.preso then x.fim = math.min(x.fim, andou + (K.passa or 14)) end elseif v:Dot(f) > 0 then x.dir = v.Unit end end
	c:ir(c.pos + x.dir * 40, x.vel); local lt = V(-f.Z, 0, f.X)
	for _, a in ipairs(self:emVolta(B.pega * 1.5 * k + 6, true)) do if c.emCarga and not c.emCarga[a] and not desviou(a) then
		local q = ponto(a, c:lugar(B.pega * 0.7)); local v = (q - c.pos) * XZ; local rr = raioDe(a); local fr = v:Dot(f)
		if fr > 0.1 * B.pega * k and fr < (B.pega + 0.6) * k + rr and math.abs(v:Dot(lt)) < (op.meia or B.meia + 1.2) * k + rr * 0.8 and q.Y - c.pos.Y < B.boca[2] * 1.2 * k + rr and q.Y - c.pos.Y > -5 then
			c.emCarga[a] = true; local res = self:ferir(a, C.golpe * (op.fator or K.fator), c:boca(), { investe = op.derruba ~= false, el = op.el }); if res ~= "nada" then self.m:SetAttribute("Impacto", agora()); if op.impacto then op.impacto(a, res) end end; if res == "perfeito" then self:fimInvestida("perfeito") return end
			if not a:FindFirstChildOfClass("Humanoid") then local p = a:GetAttribute("Porte"); if p == "grande" or p == "gigante" or p == "colossal" then self:fimInvestida("impacto") return end elseif op.umSo and res ~= "nada" then self:fimInvestida("impacto") return end end end end
	local tt = os.clock(); if not x.tP or tt - x.tP > 0.3 then if x.tP and tt - x.t > 0.5 and c.vel > 6 and self:longe(x.pP) < 0.25 * c.vel * (tt - x.tP) then self:fimInvestida("fim") return end; x.tP, x.pP = tt, c.pos end      -- corre sem sair do lugar (ninho, pedra): para
	if c.trombou and c.vel > 0 and os.clock() - x.t > 0.15 then self:fimInvestida("trombou") elseif andou > x.fim or os.clock() - x.t > x.dura or c.nadando and not op.agua then self:fimInvestida("fim") end
end
function M:fimInvestida(por)
	local c, t, x = self.c, os.clock(), self.ch; if not x then return end; self.ch = nil; c.emCarga = nil; c.cadaPasso = nil; c.trombou = nil; c.giroFixo = nil; c.impulso = nil; c.direto = self.montada and true or nil; c.passou = t + 0.8; task.delay(0.8, function() if not c.emCarga and c.m.Parent and not c.morto then c:solido(true) end end)
	self:fimPoder(x.op.nome); local I = C.clipes and C.clipes.impacto; if por == "trombou" then c.vel = 0; if I then c:agir(I, { trava = true, mistura = 0.06 }) end; Est.tonto(self.m, 1, self.m) elseif por == "impacto" then c.vel = math.min(c.vel, 3); if I then c:agir(I, { trava = true, mistura = 0.06, solta = 0.4 }) end elseif por == "perfeito" then c.vel *= 0.3; self.aberto = t + 1.8; c:agir("ReacaoGolpe", { mistura = 0.08 }) end
	if self.est == "luta" then self.sub = "vai" end; self.tGolpe = t + 0.35; self.m:SetAttribute("FimInvestida", por .. "#" .. math.floor(agora() * 10)); if x.op.fim then x.op.fim(por) end
end

-- ------------------------------------------------------------------ atirar: um tiro que voa rente e pode perseguir. op: tipo (desenho), de, dir, alc, vel, giro (graus/s), alvo, raio, fator/ao = fn(alvo, ponto, dir), fim = fn(ponto), fura (atravessa), sobe (rente ao chao = false)
local rTiro = RaycastParams.new(); rTiro.FilterType = Enum.RaycastFilterType.Exclude; rTiro.RespectCanCollide = true; rTiro.IgnoreWater = true
function M:atirar(op)
	local L = { self.m }; for _, x in ipairs(CS:GetTagged("ArmasCriatura")) do table.insert(L, x) end; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(L, q.Character) end end; rTiro.FilterDescendantsInstances = L
	local id = math.floor(agora() * 1000) % 1e7 + rng:NextInteger(0, 99) / 100; M.mostrar("tiro", { m = self.m, id = id, tipo = op.tipo, de = op.de, dir = op.dir, alc = op.alc, vel = op.vel, giro = op.giro, alvo = op.alvo and raizDe(op.alvo), k = self.c.k, n = op.n })
	task.spawn(function()
		local p, x, d = op.de, 0, op.dir.Unit; local a = op.alvo; local quem = self:emVolta(op.alc + 30, true); local ja = {}; local bateu
		while x < op.alc and self.m.Parent do
			local dt = math.min(0.1, task.wait()); local passo = math.min(op.vel * dt, op.alc - x); x += passo
			if a and vivo(a) then local q = raizDe(a).Position - p; if q.Magnitude > 0.5 then local h = math.acos(math.clamp(d:Dot(q.Unit), -1, 1)); local g = math.rad(op.giro or 0) * dt; d = h < 1e-3 and d or d:Lerp(q.Unit, math.min(1, g / h)).Unit end end
			local n = p + d * passo; local h = workspace:Raycast(p, n - p, rTiro); if h then bateu = h.Position; break end; local meio = (p + n) / 2
			for _, w in ipairs(quem) do if not ja[w] and vivo(w) and not desviou(w) then local q = ponto(w, meio); local rr = raioDe(w); if ((q - meio) * XZ).Magnitude < rr + (op.raio or 1.2) + passo / 2 and math.abs(q.Y - meio.Y) < rr + (op.alto or 3.2) and self:pode(w) then ja[w] = true; op.ao(w, meio, d); if not op.fura then bateu = meio; break end end end end; if bateu then break end; p = n
		end; M.mostrar("bateu", { id = id, tipo = op.tipo, pos = bateu or p, k = self.c.k }); if op.fim then op.fim(bateu or p) end
	end)
end

-- rastro no chao que deixa mais devagar quem pisa. s.trilha = { {p, ate} }. K: trilha (raio), fica (s), lento. anda = esta deixando rastro agora
function M:trilhar(K, chave, anda)
	local L, t, c = self.trilha, os.clock(), self.c; if not L then if not anda then return end; L = {}; self.trilha = L end
	if anda then local u = L[#L]; if not u or ((u.p - c.pos) * XZ).Magnitude > 2 * math.max(1, c.k) then table.insert(L, { p = c.pos, ate = t + K.fica }) end end
	for i = #L, 1, -1 do if t > L[i].ate then table.remove(L, i) end end; if #L == 0 then if not anda then self.trilha = nil end return end; if t < (self.tTrilha or 0) then return end; self.tTrilha = t + 0.25
	for _, a in ipairs(self:emVolta(110)) do local r, rr = raizDe(a), raioDe(a); if r then for _, x in ipairs(L) do if ((r.Position - x.p) * XZ).Magnitude < K.trilha * c.k + rr and math.abs(r.Position.Y - x.p.Y) < 5 + rr then Est.devagar(a, chave, K.lento, 0.7) break end end end end
end
-- mostra ao dono quem esta escondido perto (faro, vigilia, instinto). raio, marca (s), recarga; todos = tambem aponta quem nao esta escondido (a 'todos' do raio)
function M:farejar(K, todos)
	local t = os.clock(); if not self.comp or t < (self.tFaro or 0) or self.est == "caido" or (self.idade and self.idade.S < 0.6) then return end; self.tFaro = t + 1; local mel, md
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a ~= self.m and a:IsDescendantOf(workspace) and a.PrimaryPart and vivo(a) and dono(a) ~= self.plr.UserId then local d = self:longe(a.PrimaryPart.Position); local some = a:GetAttribute("Invisivel") or a:GetAttribute("Escondido") or a:GetAttribute("Enterrado"); if (some and d < K.raio + 4 or todos and not dono(a) and d < K.raio * todos) and (not md or d - (some and 60 or 0) < md) then mel, md = a, d - (some and 60 or 0) end end end
	if mel then self.tFaro = t + K.recarga; local v = self.m:FindFirstChild("FaroAlvo") or Instance.new("ObjectValue"); v.Name = "FaroAlvo"; v.Value = mel; v.Parent = self.m; self.m:SetAttribute("FaroAte", agora() + K.marca) end
end

-- ------------------------------------------------------------------ prender: segura o alvo e aperta por segundos. So bloqueio perfeito ou dash livram (regra de todos os agarroes)
-- op: nome, passos = {fator por segundo}, lugar = CFrame (medidas do adulto) onde a pessoa fica, clipe (laco), solta (clipe do fim), larga (dano que faz soltar), aperto = fn(alvo, n), alcance, prendePessoa
function M:prender(a, op)
	if self.presoDe then return false end
	local c = self.c; local plr = Players:GetPlayerFromCharacter(a); local n = (plr and dono(self.m)) and math.min(2, #op.passos) or #op.passos
	if plr then
		local g = SS:FindFirstChild("Golpe_Especial"); if g then local ok, r = pcall(g.Invoke, g, plr, "prende", self.m, op.fecha or 0.3); if ok and (r == "esquivou" or r == "perfeito") then self.aberto = os.clock() + 1.5; return false end end
		local r, h = raizDe(a), a:FindFirstChildOfClass("Humanoid"); if not r or r.Anchored or h.Health <= 0 or h.Sit then return false end; if g then pcall(g.Invoke, g, plr, "atordoa", self.m, n) end
		a:SetAttribute("CarregadoPor", X.id); a:SetAttribute("PresoPorBicho", agora() + n); h.PlatformStand = true; r.Anchored = true; local w = Instance.new("Weld"); w.Name = "NoBicho"; w.Part0 = self.m.PrimaryPart; w.Part1 = r; w.C0 = CFrame.new(op.lugar.Position * c.k) * op.lugar.Rotation; w.Parent = r; r.Anchored = false; self.presoDe = { a = a, h = h, w = w, r = r, plr = plr, vida = h.Health }; c.come = a
	else
		local AG = require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")); local P, seg = AG.prender(self.m, a, "bicho", n + 0.3)      -- 29/12: regra unica de tamanho
		if seg == 0 then self:ferir(a, C.golpe * op.passos[1], c:lugar(B.pega * 0.8), { livre = true, el = op.el }); return false end
		if P == "parecido" then n = math.max(1, math.ceil(n * AG.efeito.parecido.parte)) end
		local fn = P ~= "maior" and a:FindFirstChild("SerPreso"); if fn and fn:IsA("BindableFunction") then pcall(fn.Invoke, fn, self.m, n) end; a:SetAttribute("PresoPorBicho", agora() + n); self.presoDe = { a = a, vida = a:GetAttribute("Vida") or 0 }
	end
	local x = self.presoDe; x.op, x.n, x.passo, x.prox, x.antes = op, n, 0, os.clock() + 0.02, self.est; self.m:SetAttribute("Segurando", op.nome); self.m:SetAttribute("EmAtaque", op.nome); c:parar(); c.postura = "Segura"; c:locomover(op.clipe, 1, 0.12); self.est = "segura"; self.t = 0; return true
end
function M:soltar(por)
	local x = self.presoDe; if not x then return end; self.presoDe = nil; local c = self.c; local a = x.a; self.m:SetAttribute("Segurando", nil); self.m:SetAttribute("EmAtaque", nil); if a.Parent then a:SetAttribute("PresoPorBicho", nil) end
	if x.w then x.w:Destroy(); c.come = nil; if a.Parent then a:SetAttribute("CarregadoPor", nil); if x.h.Parent then x.h.PlatformStand = false end; if x.r.Parent and x.h.Health > 0 then local f = c:frente(); local p = c.pos + f * ((B.frente + 1) * c.k + 1.6); local y = Corpo.chao(p, 6, 12); if y then x.r.CFrame = CFrame.lookAt(V(p.X, y + 3.05, p.Z), V(c.pos.X, y + 3.05, c.pos.Z)) end; Est.empurra(a, f * 24 + V(0, 10, 0)) end end
	else require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).soltar(a, "bicho"); local fn = a.Parent and a:FindFirstChild("SerPreso"); if fn and fn:IsA("BindableFunction") then pcall(fn.Invoke, fn, self.m, 0) end end
	if c.postura == "Segura" then c.postura = nil end; self.est = x.antes == "segura" and "luta" or x.antes; if por ~= "morreu" and vivo(self.m) then if x.op.solta then c:agir(x.op.solta, { trava = true, mistura = 0.12, vel = 1.2 }) end; self.tGolpe = os.clock() + 0.7 end; if x.op.acabou then x.op.acabou(a, por) end
end
function E.segura(s)
	local x = s.presoDe; if not x then s.est = "luta" return end; local a, c, t, op = x.a, s.c, os.clock(), x.op; c:parar(); if not vivo(a) or x.w and not x.w.Parent then s:soltar("fim") return end
	local agoraV = x.h and x.h.Health or a:GetAttribute("Vida") or 0; if x.passo > 0 and x.vida - agoraV > (op.larga or 45) * (x.h and 1 or 3) then s:soltar("golpe pesado") return end      -- levou um golpe pesado de outro: ele perde a pegada
	if not x.h and s:longe(ponto(a, c.pos)) - raioDe(a) > (op.alcance + 5) * c.k then s:soltar("escapou") return end
	if t >= x.prox then x.passo += 1; x.prox += 1; s.m:SetAttribute("Apertou", agora()); s:ferir(a, C.golpe * op.passos[x.passo], c:lugar(B.pega * 0.8), { livre = true, el = op.el }); if op.aperto then op.aperto(a, x.passo) end; s.m:SetAttribute("Acertou", agora()); x.vida = x.h and x.h.Health or a:GetAttribute("Vida") or 0; if x.passo >= x.n or not vivo(a) then x.fim = t + 0.3; x.prox = 1e9 end end
	if x.fim and t > x.fim then s:soltar("fim") end
end

-- ------------------------------------------------------------------ comecos de estado
function M:cacando() return self.roubo ~= nil and self.roubo > os.clock() and self.ladrao ~= nil and vivo(self.ladrao) end                -- atras de quem levou o ovo
function M:desperta() local c = self.c; if c.recua and c.recua.cena then c.recua = nil end; if c.acao and c.acao.cena then c:largar(0.2) end; if self.est == "vida" and self.plano and self.plano.tipo == "cena" then self.plano = nil end end
function M:atacar(a, so) self.alvo = a; self:desperta(); if self.presoDe then return end; self:estado("luta"); self:postura(nil); self.presa = nil; self.alvo = a; self.solo = so or nil; self.sumiu = 0; self.sub = "vai"; self.tLuta = os.clock(); self.perto, self.tPerto = 1e9, os.clock(); self.longeD = nil; self.nSeg = 0; self.plano = nil; self.c.calmo = C.clipes and C.clipes.alerta or "Repouso"; if not self.c:livre() and not self.c.acao.trava then self.c:largar() end end
function M:voltar() self.c.sobreNinho = nil; if self.presoDe then self:soltar("fim") end; if self.ch then self:fimInvestida("parou") end; self.roubo, self.ladrao, self.solo, self.alvo, self.presa = nil, nil, nil, nil, nil; self.raiva = {}; self.c.come = nil; self.c.nada = self.nadou or nil; self.tNada = self.nadou and os.clock() + 45 or nil; self.nadou = nil; self.c.caca = nil; self:estado("vida"); self.plano = nil; self.c.calmo = "Repouso"; self.tCalma = os.clock() + 4 end
function M:avisar(a) self:desperta(); self:postura(nil); self:estado("aviso"); self.alvo = a; self.avisou = nil; self.nAviso = 0; self.dAviso = self:longe(raizDe(a).Position); self.plano = nil end
function M:rumar(d) self.destino = d; local L = self.H and self.H.mapa:rota(self.c.pos, d); self.rota = L or { d } end
function M:seguir(vel, modo) local L = self.rota; while #L > 1 and self:longe(L[1]) < 9 do table.remove(L, 1) end; self.c:ir(L[1], vel, modo); return self:longe(self.destino) end      -- anda pela rota; devolve a distancia ate o fim

-- ------------------------------------------------------------------ rotina: cada um tem o seu plano (o Territorio sugere)
local function virado(s, p, f) return s:longe(p) < 1 or ((p - s.c.pos) * XZ).Unit:Dot(s.c:frente()) > (f or 0.93) end
function E.vida(s)
	local H, c, t = s.H, s.c, os.clock(); if s.tNada and t > s.tNada and not c.nadando then s.tNada = nil; c.nada = nil end; if not c:livre() and c.acao.trava and not c.acao.cena then return end; local p = s.plano; if not p then p = H and H:planeja(s) or { tipo = "olha", ate = t + 10 }; s.plano = p end
	if p.tipo ~= "dorme" and c.postura then s:postura(nil) return end
	if p.tipo == "anda" then
		c.calmo = "Repouso"; if not p.rumo then p.rumo = true; s:rumar(p.p) end; local d = s:seguir(math.min(p.vel or C.andar, 1.5 + s:longe(p.p) * 0.9) * (c.k < 0.7 and 0.85 or 1), p.modo); if d < (p.perto or 4) or c.preso > 4 then local travou = c.preso > 4; c.preso = 0; c:parar(); s.plano = not travou and p.depois or nil end
	elseif p.tipo == "segue" then                                            -- filhote: perto da mae, no passo dela
		local q = p.de; if not vivo(q.m) or q.dorme then s.plano = { tipo = "olha", ate = t + 6 } return end; local v = (q.c.pos - c.pos) * XZ; local d = v.Magnitude; local perto = (q.c.k + c.k) * B.frente + 1; if d > perto + (p.anda and 1 or 7) then p.anda = true; c.calmo = "Repouso"; c:ir(q.c.pos + (q.m:GetPivot().RightVector * XZ) * (p.lado or 1) * perto * 0.8, math.clamp(math.abs(q.c.vel) + (d - perto) * 0.5, 3, C.correr * 0.9)) else p.anda = false; c:parar(); if t > (p.tMexe or t + 1) and c:livre() then p.tMexe = t + entre({ 6, 15 }); local L = C.manias; if L and #L > 0 then local a = c:agir(L[rng:NextInteger(1, #L)], { trava = true, mistura = 0.35, solta = 0.35 }); if c.acao then c.acao.cena = true end; local _ = a end elseif not p.tMexe then p.tMexe = t + entre({ 3, 8 }) end end; if t > (p.ate or 1e9) then s.plano = nil end
	elseif p.tipo == "cena" and p.faz then X.Poderes[p.faz](s, p)               -- cena propria da especie (escalar uma parede...)
	elseif p.tipo == "cena" then                                             -- para e faz uma coisa: come frutos, vira pedra, bebe, coca as costas...
		if p.olha and not p.virou then c:parar(p.olha); if p.re and s.t > (p.tV or 1e9) then s.plano = nil return end; if virado(s, p.olha, p.re and 0.996 or 0.95) or s.t > (p.tV or 1e9) then p.virou = true; c:parar() elseif not p.tV then p.tV = s.t + (p.re and 8 or 5) end return end; c:parar(); if math.abs(c.w) > 0.06 then return end
		if p.re and not p.encostou then p.encostou = true; c.recua = { resta = s:longe(p.re), v = 2.6, cena = true } end; if p.re and (c.recua or math.abs(c.vel) > 0.1) then return end; if p.re and not p.tocou then p.tocou = true; if s:longe(p.re) > 1.8 then s.plano = nil return end end      -- encosta de re (arvore)
		if not p.fez then p.fez = true; if p.laco then c.calmo = p.clipe; p.ate = t + entre(p.dura) + (p.entra and c:agir(p.entra, { trava = true, mistura = 0.35, solta = 0.06 }) or 0); if p.entra and c.acao then c.acao.cena = true end else p.ate = t + c:agir(p.clipe, { trava = true, mistura = 0.4, solta = 0.35 }) + 0.3; if c.acao then c.acao.cena = true end end elseif t > p.ate then if p.sai and not p.saiu then p.saiu = true; p.ate = t + c:agir(p.sai, { trava = true, mistura = 0.12, solta = 0.3 }) + 0.1; if c.acao then c.acao.cena = true end; c.calmo = "Repouso" else c.calmo = "Repouso"; s.plano = p.depois end end
	elseif p.tipo == "dorme" then
		if not c.postura then if p.deitou then s.plano = nil return end; p.deitou = true; p.ate = t + entre(p.dura or C.sono or { 40, 100 }); s:postura(p.postura or "Deitado"); p.tSono = t + entre({ 8, 14 }) elseif not s.sono and t > p.tSono and c:livre() and C.posturas[c.postura].sono and t < p.ate - 12 then local z = C.posturas[c.postura].sono; s.sono = true; c:agir(z[1], { trava = true, mistura = 0.4, solta = 0.1 }); c:locomover(z[2], 1, 0.6) elseif t > p.ate then s:postura(nil); s.plano = nil end
	elseif p.tipo == "come" then local a = p.a; if not (a and a.Parent) or t > p.ate then if a and a.Parent then a:SetAttribute("Consumida", true) end; c.come = nil; c.calmo = "Repouso"; s.plano = nil return end
		c.come = a; local q = ponto(a, c.pos); local d = s:longe(q); if not p.perto and d > B.pega * 0.95 * c.k and s.t < 14 then c:ir(q, math.min(C.andar, 1.2 + d * 0.5)) else p.perto = true; c:parar(q); if math.abs(c.w) < 0.1 then c.calmo = "Comer" end end
	else                                                                  -- olha (parado, faz um gesto) ou guarda (ao lado do ninho)
		local g = p.tipo == "guarda"; if p.olha and not p.virou then c:parar(p.olha); if virado(s, p.olha) then p.virou = true; c:parar() end return end; c:parar()
		c.calmo = "Repouso"; if t > (p.tMexe or 0) then if p.tMexe then local r = rng:NextNumber(); local L = C.manias; if r < 0.5 and L and #L > 0 and c.k > 0.5 then c:agir(L[rng:NextInteger(1, #L)], { trava = true, mistura = 0.35, solta = 0.35 }); if c.acao then c.acao.cena = true end elseif r < 0.85 then local a = rng:NextNumber(0, 6.28); p.olha = g and p.fora or c.pos + V(math.cos(a), 0, math.sin(a)) * 30; p.virou = nil end end; p.tMexe = t + entre({ 6, 14 }) end
		if p.ate and t > p.ate then s.plano = p.depois end
	end
end
function E.aviso(s)                                                          -- de frente, ameaca de verdade: rosna, ergue-se, falsa investida (Config.avisos)
	local a, c = s.alvo, s.c; if not s:pode(a) then s:voltar() return end; local r = raizDe(a); local v = (r.Position - c.pos) * XZ; if c:livre() then c:parar(r.Position) end; c.calmo = C.clipes and C.clipes.alerta or "Repouso"
	if c:livre() and (s.nAviso == 0 or os.clock() > (s.tAv or 0)) and v.Magnitude > 1 and (v.Unit:Dot(c:frente()) > 0.9 or s.t > 2.2) then
		s.nAviso += 1; s.m:SetAttribute("Avisou", agora()); local L = C.avisos; local n = L[(s.nAviso - 1) % #L + 1]; local dur = c:agir(n, { trava = true, vira = true, mistura = 0.2, solta = 0.2 }); s.tAv = os.clock() + dur + 1.1; if s.nAviso == 1 then task.delay(dur * 0.8, function() s.avisou = s.avisou or os.clock() end) end
	end
end
function M:podeRecuar() local H = self.H; if self.papel ~= "mae" then return true end; if H.ninho and self:longe(H.ninho.c0) < 130 then return false end; for _, o in ipairs(H.membros) do if o.papel == "filhote" and vivo(o.m) then return false end end; return true end
function E.recua(s)                                                          -- 29/12: ferido, afasta-se para se recuperar; seguido, vira e luta
	local a, c = s.alvo, s.c; if not c:livre() and c.acao.trava then s.t = 0 return end; if not s:pode(a) or s.t > 22 then s:voltar(); s.tCalma = os.clock() + 25 return end
	local v = (c.pos - raizDe(a).Position) * XZ; local d = v.Magnitude; if s.t > 3 and d < 24 then s:atacar(a) return end; if d > 95 then s:voltar(); s.tCalma = os.clock() + 25 return end
	if c.preso > 1.2 then c.preso = 0; s.gRec = s.gRec > 0 and -1.1 or 1.1 end; v = d > 0.5 and v.Unit or c:frente(); c:ir(c.pos + CFrame.Angles(0, s.gRec or 0, 0):VectorToWorldSpace(v) * 34, C.correr * 0.9)
end
function E.esconde(s)                                                        -- os novos nao brigam: correm para tras da mae, ou para longe
	local c = s.c; local a = s.alvo; if not c:livre() then return end; local d = a and vivo(a) and s:longe(raizDe(a).Position) or 99; local mae = s.H and s.H:papel("mae"); local de = a and vivo(a) and raizDe(a).Position or c.pos - c:frente() * 20
	if mae and mae ~= s and vivo(mae.m) and mae:longe(c.pos) < 160 then local f = (mae.c.pos - de) * XZ; f = f.Magnitude > 1 and f.Unit or c:frente(); local p = mae.c.pos + f * (mae.c.k + c.k) * B.frente * 1.1; if s:longe(p) > 5 then c:ir(p, C.correr * 0.95) else c:parar(de) end
	else local v = (c.pos - de) * XZ; v = v.Magnitude > 0.5 and v.Unit or c:frente(); if d < 60 then c:ir(c.pos + v * 34, C.correr * 0.95) else c:parar(de) end end
	if s.t > 16 and d > 40 or s.t > 40 then s:voltar() end
end
function E.caca(s, dt)                                                       -- espreita, dispara e tenta por poucos segundos (presa de verdade corre mais que ele)
	local a, c, t, K = s.presa, s.c, os.clock(), C.caca; if c.salto or s.ch then return end; if not c:livre() and c.acao.trava then return end
	if not (a and s:pode(a)) then if a and a.Parent and not vivo(a) then a:SetAttribute("Abatida", true); s.tFome = t + entre(K.fome or { 200, 400 }); s:estado("vida"); s.presa = nil; s.plano = { tipo = "come", a = a, ate = t + entre(K.come) } else s:voltar() end return end
	local r = raizDe(a); local v = (r.Position - c.pos) * XZ; local d = v.Magnitude; local n = d > 0.5 and v.Unit or c:frente(); local f = n:Dot(c:frente()); local db = d - raioDe(a) - B.pega * c.k; if s.H and ((r.Position - s.H.centro) * XZ).Magnitude > s.H.raio + 60 or c.preso > 3 then c.preso = 0; s:voltar(); s.tFome = t + 60 return end
	if not s.dispara then local foge = a:GetAttribute("Fugindo") or velDe(a).Magnitude > 17; if d < K.dispara + 8 * c.k or foge and d < K.acha * 0.6 then s.dispara = t; c.modo = nil elseif t - s.tCorre > 60 or d > K.acha + 40 then s:voltar(); s.tFome = t + 60 return else c:ir(r.Position, d > 55 and C.andar * 1.5 or C.espreitar or C.andar, C.clipes and C.clipes.furtivo and d < 70 and "furtivo" or nil) return end end
	if t - s.dispara > K.corre or d > K.longe then s.dispara = nil; s:voltar(); s.tFome = t + entre(K.fome or { 200, 400 }) * 0.4 return end; local q = { a = a, r = r, d = d, db = db, f = f, n = n, k = c.k, t = t, caca = true, presa = true, mov = true, solto = c:livre() and t > s.tGolpe }
	if q.solto and X.Poderes.caca and X.Poderes.caca(s, q) then return end; if q.solto and db < 2.6 * c.k + 1 and f > 0.55 then s:golpear(false) return end; if db < 3 * c.k and f < 0.8 and velDe(a).Magnitude < 9 then c.giro = 2; c:parar(r.Position) return end; c.giro = nil; c:ir(r.Position + velDe(a) * math.min(0.4, d / 60), db < 1 and math.max(5, velDe(a):Dot(n)) or (K.vel or C.correr))
end
-- alvo montado: o animal embaixo dele e quem esta ao alcance; quem monta fica na lista de raiva para quando descer
local function leva(m, a) local p = m and a and m:GetAttribute("CavaleiroUserId") and Players:GetPlayerFromCharacter(a); return p ~= nil and p ~= false and m:GetAttribute("CavaleiroUserId") == p.UserId end
local function montaria(a) local h = a:FindFirstChildOfClass("Humanoid"); if not (h and h.Sit) then return nil end; for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:IsDescendantOf(workspace) and leva(m, a) then return m end end; return nil end
function E.luta(s, dt)
	local a, c, t = s.alvo, s.c, os.clock(); local k = c.k; local H = s.H; if c.salto or s.ch then return end
	if s.tonto then c:parar(); if t < s.tonto then return end; s.tonto = nil; s.m:SetAttribute("Tonto", nil) end
	local fuga = s:cacando(); if fuga and a ~= s.ladrao and not leva(a, s.ladrao) and s:pode(s.ladrao) then s.alvo = s.ladrao; a = s.alvo end; if H then local sabe = C.nadaAtras ~= false; c.nada = sabe and (fuga or not C.mar) or nil; c.caca = sabe and fuga or nil; if c.nadando and not C.mar then s.nadou = true end end
	if t > (s.tTroca or 0) and not fuga then s.tTroca = t + 1; local b = s.ultBateu; if b and b ~= a and t - s.ultDano < 2 and s:pode(b) and s:longe(raizDe(b).Position) < 34 and rng:NextNumber() < 0.45 then s.alvo = b; a = b end end
	if not (a and s:pode(a)) then local n = s:comRaiva(); if n then s.alvo = n return end; s:voltar() return end
	if t > (s.tMont or 0) then s.tMont = t + 0.5; local mt = montaria(a); if mt and mt ~= s.m then s.raiva[mt], s.raiva[a] = t + 20, math.max(s.raiva[a] or 0, t + 20); if s:pode(mt) then s.alvo = mt; a = mt end end end
	local r = raizDe(a); local v = (r.Position - c.pos) * XZ; local d = v.Magnitude; local n = d > 0.5 and v.Unit or c:frente(); local f = n:Dot(c:frente())
	if H and not fuga and (((r.Position - H.centro) * XZ).Magnitude > H.raio + C.folga or s.solo and math.min(d, s.papel == "mae" and H.ninho and ((r.Position - H.ninho.c0) * XZ).Magnitude or d) > C.calma or c.boia and not c.nada) then s:voltar() return end; if H and fuga and H.ninho and ((r.Position - H.ninho.c0) * XZ).Magnitude > C.ninho.salvo + 8 then s:voltar() return end
	if enxerga(s, a) then s.sumiu = 0 else s.sumiu += dt; if s.sumiu > (fuga and C.roubo.perde or C.perde) and not s.comp then local l = fuga and s.ladrao or nil; s:voltar(); s.ladrao = l return end end
	if not fuga and not s.comp and not c.nada then local _, y = Corpo.livreEm(r.Position, k); if y and Corpo.fundo(r.Position, y) > C.aguaMax * k then s.naAgua = (s.naAgua or 0) + dt; if s.naAgua > 5 and d > 20 then s.naAgua = 0; s:voltar() return end else s.naAgua = 0 end end      -- foi para a agua funda: ele nao entra
	s.m:SetAttribute("UltimoCombate", agora()); local pt = ponto(a, c:lugar(B.pega * 0.8)); local db = ((pt - c.pos) * XZ).Magnitude - raioDe(a) - B.pega * k      -- quanto falta para o golpe alcancar
	if s.aberto and t < s.aberto then c:parar(r.Position) return end; if a:GetAttribute("Petrificado") then s.tPerto = t end
	if not fuga and not s.comp then if d > 40 then s.longeD = (s.longeD or 0) + dt; if s.longeD > C.corridaMax then s.longeD = nil; s:voltar() return end else s.longeD = math.max(0, (s.longeD or 0) - dt * 2) end end
	if C.recuo and H and not fuga and not s.comp and s.m:GetAttribute("Vida") < s.m:GetAttribute("VidaMax") * C.recuo and t > (s.tRecuo or 0) and s:podeRecuar() then s.tRecuo = t + 90; s:estado("recua"); s.alvo = a; s.gRec = 0 return end      -- 29/12: cacador sozinho muito ferido, longe do ninho
	if not c:livre() and c.acao.trava then return end; local mov = math.abs(c.vel) > 3; local vez = not H or H:vez(s, a); local gente = a:FindFirstChildOfClass("Humanoid"); local solto = c:livre() and t > s.tGolpe
	local q = { a = a, r = r, d = d, db = db, f = f, n = n, k = k, t = t, dt = dt, caca = fuga, gente = gente ~= nil, sentado = gente and gente.Sit, mov = mov, solto = solto, vez = vez, vida = s.m:GetAttribute("Vida") / s.m:GetAttribute("VidaMax"), vel = velDe(a).Magnitude, ve = s.sumiu == 0 }
	local noNinho = H and H.ninho and not C.mar and not fuga and ((r.Position - H.ninho.c0) * XZ).Magnitude < 13 * k + 4; c.sobreNinho = noNinho or nil      -- alvo em cima do ninho: a cabeca passa por cima da beirada e ele vai pelo lado mais curto
	if s.sub == "sai" and (t > s.tSai or d > (B.pega * 2 + 6) * k + 8) then s.sub = "vai"; s.nSeg = 0 end; if X.Poderes.sempre and X.Poderes.sempre(s, q) then return end
	local junto = C.matilha and H; if junto and vez and not fuga and s.sub == "vai" and d < 46 and t > (s.tFlanco or 0) then local p, g, frente = H:cerco(s, a, (B.pega * 1.7) * k + raioDe(a) + 2); if p and not frente and g > 0.7 then s.iniFl = s.iniFl or t; if t - s.iniFl < 3 then s.tPerto = t; c:ir(p, C.trotar * 1.4) return end; s.tFlanco = t + 4 end; s.iniFl = nil end
	if vez and s.sub ~= "sai" and solto and (not junto or H.quemBote == s or t > (H.tBote or 0)) then
		if X.Poderes.luta(s, q) then s.tPerto = t; if junto then H.quemBote, H.tBote = s, t + 1.6 end return end
		if db < (noNinho and 2.7 or 1.8) * k + math.max(0, c.vel) * 0.12 and f > 0.66 then s.nSeg += 1; if junto then H.quemBote, H.tBote = s, t + 0.9 end; s:golpear(not mov and db < 1 and rng:NextNumber() < 0.6); if s.nSeg >= (C.emenda or 3) and not fuga then s.sai0 = true end return end
	end
	if s.sai0 and c:livre() then s.sai0 = nil; s.sub = "sai"; s.tSai = t + rng:NextNumber(1, 1.9); s.ladoRod = rng:NextNumber() < 0.5 and 1 or -1; if H then H:solta(s) end end
	if (s.sub == "sai" or not vez) and not fuga and d < 50 then s.tPerto = t; s.ladoRod = s.ladoRod or (rng:NextNumber() < 0.5 and 1 or -1); if c.preso > 0.7 then c.preso = 0; s.ladoRod = -s.ladoRod end; local raio = (B.pega * (vez and 1.5 or 2)) * k + raioDe(a) + 3; if junto and s.sub ~= "sai" then local p, g = H:cerco(s, a, raio + 3); if p then if g < 0.3 and math.abs(d - raio - 3) < 4 then c:parar(r.Position) else c:ir(p, g > 0.6 and C.trotar or C.velRonda or C.andar * 1.8) end return end end; local ang = math.atan2(-n.X, -n.Z) + s.ladoRod * 0.75; c:ir(r.Position + V(math.sin(ang), 0, math.cos(ang)) * raio, C.velRonda or C.andar * 1.8) return end      -- rodeia o alvo antes de voltar
	if db < s.perto - 2 or db < 6 then s.perto, s.tPerto = db, t elseif t - s.tPerto > (fuga and 40 or 10) and not s.comp then s:voltar() return end
	if noNinho and db > 2.6 * k then      -- do outro lado do ninho: da a volta trotando pela beirada, sem se esfregar nele
		local c0 = H.ninho.c0; local u, w = (c.pos - c0) * XZ, (r.Position - c0) * XZ; if u.Magnitude > 1 and w.Magnitude > 1.5 then local a0 = math.atan2(u.X, u.Z); local da = (math.atan2(w.X, w.Z) - a0 + math.pi) % (2 * math.pi) - math.pi
			if math.abs(da) > 0.5 then local R = (H.ninho.m:GetAttribute("Raio") or 9) + (B.meia + 2.2) * k; local an = a0 + math.sign(da) * math.min(0.8, math.abs(da)); c:ir(V(c0.X, c.pos.Y, c0.Z) + V(math.sin(an), 0, math.cos(an)) * R, C.trotar * 1.2) return end end
	end
	if db < 0.4 and f > 0.3 or noNinho and db < 2.6 * k then c:parar(r.Position) else
		local vm = fuga and C.roubo.correr or s.comp and s.idade.vel or C.correr; if c.nadando and (fuga or H and not C.mar) then vm = C.roubo.nadar or C.velNada * 1.6 end; local p = r.Position; if fuga and db > 8 then p += velDe(a) * math.min(C.roubo.corta, db / vm) end      -- corta a frente do ladrao
		c:ir(p, fuga and db > 8 and vm or math.min(vm, math.max(4, velDe(a):Dot(n)) + math.sqrt(40 * math.max(0, db - 0.3))))
	end
	if c.preso > 5 then c.preso = 0; if not fuga and not s.comp then s:voltar() end end
end
function E.morto() end

function M:pedra() local p = self.m:GetAttribute("Petrificado"); if not p then return false end; if agora() > p then self.m:SetAttribute("Petrificado", nil) return false end; if self.presoDe then self:soltar("morreu") end; if self.ch then self:fimInvestida("parou") end; self.c:parar(); self.c.vel = 0; return true end      -- virou pedra (Olhar do Basilisco): nao se mexe
function M:folego(dt) if self.energia < self.eMax then self.energia = math.min(self.eMax, self.energia + self.eSeg * dt) end; local e = math.floor(self.energia); if e ~= self.eDito then self.eDito = e; self.m:SetAttribute("Energia", e) end end
function M:relogio(dt)                                                       -- parte comum do selvagem e do companheiro
	local lt = self.m:GetAttribute("LentidaoAte"); self.c.fatorVel = lt and lt > agora() and 1 - math.clamp(self.m:GetAttribute("LentidaoControle") or 0, 0, 0.9) or 1; self:animo(); if X.Poderes.pensar then X.Poderes.pensar(self, dt) end
end
function M:pensar(dt)                                                        -- chamado ~10x por s
	self.t += dt; if self.est == "morto" or self:pedra() then return end; self:folego(dt)
	local t = os.clock(); for a, ate in pairs(self.raiva) do if t > ate or not a.Parent then self.raiva[a] = nil end end; self:relogio(dt)
	if t - self.ultDano > C.regenEspera and self.est ~= "luta" then local v, m = self.m:GetAttribute("Vida"), self.m:GetAttribute("VidaMax"); if v < m then v = math.min(m, v + m * C.regen * dt); self.m:SetAttribute("Vida", v); if v >= m then self.bateu = {} end end end
	E[self.est](self, dt)
end
return M
end
