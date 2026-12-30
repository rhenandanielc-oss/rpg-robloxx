-- Bufalo_Mundo/IA (27/12): a vida de cada bufalo da manada. Quem manda no grupo e a Manada (onde pastar, beber, deitar, quem avisa, quem defende); aqui ele obedece, avisa,
-- luta e foge. Carga: encara, bufa, raspa o casco e vem em linha reta; quase nao faz curva, passa direto, freia longe e volta em arco largo. Bater em arvore ou pedra o deixa tonto.
-- Regra 19: bufalos selvagens nao brigam entre si. Regra 20: dificil de matar.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local SS = game:GetService("ServerStorage")
local C = require(script.Parent.Config); local Corpo = require(script.Parent.Corpo); local Ef = require(script.Parent.Efeitos); local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new()
local M = {}; M.__index = M
local function agora() return workspace:GetServerTimeNow() end
local function entre(t) return rng:NextNumber(t[1], t[2]) end
local function dono(m) local d = m:GetAttribute("DonoUserId"); return type(d) == "number" and d ~= 0 and d or nil end
local function raizDe(a) return a and (a:FindFirstChild("HumanoidRootPart") or a.PrimaryPart) end
local function vivo(a)
	if not (a and a.Parent) then return false end; local h = a:FindFirstChildOfClass("Humanoid"); if h then return h.Health > 0 end
	return not a:GetAttribute("Incapacitado") and a:GetAttribute("Estado") ~= "Morto" and not a:GetAttribute("Abatida") and (a:GetAttribute("Vida") or 1) > 0
end
local function segura(p) for _, z in ipairs(CS:GetTagged("ZonaSegura")) do if z:IsA("BasePart") then local q, s = z.CFrame:PointToObjectSpace(p), z.Size / 2; if math.abs(q.X) <= s.X and math.abs(q.Y) <= s.Y and math.abs(q.Z) <= s.Z then return true end end end return false end
local function raioDe(a) if a:FindFirstChildOfClass("Humanoid") then return 1.2 end; local e = a:GetExtentsSize(); return math.clamp(math.min(e.X, e.Z) / 2, 1, 6) end
-- parte do corpo do bicho mais perto de p (animal comprido: focinho e quadril contam, nao so o meio)
local function ponto(a, p) local r = raizDe(a); if a:FindFirstChildOfClass("Humanoid") then return r.Position end; local e = a:GetExtentsSize(); local L = math.max(0, e.Z / 2 - math.clamp(math.min(e.X, e.Z) / 2, 1, 6)) * 0.85; local f = r.CFrame.LookVector * XZ; if f.Magnitude < 0.1 then return r.Position end; f = f.Unit; return r.Position + f * math.clamp((p - r.Position):Dot(f), -L, L) end
local rVe = RaycastParams.new(); rVe.FilterType = Enum.RaycastFilterType.Exclude; rVe.IgnoreWater = true; rVe.RespectCanCollide = true      -- capim e folhas nao escondem ninguem
local function enxerga(s, a) local r = raizDe(a); local f = { s.m, a }; for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(f, x) end end; rVe.FilterDescendantsInstances = f; local de = s.c:boca() + V(0, 2 * s.c.k, 0); local h = workspace:Raycast(de, r.Position + V(0, 0.6, 0) - de, rVe); return h == nil or h.Instance.Transparency > 0.6 end
local function desviou(a) local e = a:GetAttribute("EsquivaAte"); return e ~= nil and e > agora() end      -- no dash: a investida passa sem pegar

M.util = { agora = agora, dono = dono, raizDe = raizDe, vivo = vivo, segura = segura, raioDe = raioDe, ponto = ponto, enxerga = enxerga, entre = entre, desviou = desviou }
-- op: H (manada) ou nil, papel, k, vida, dano, res, mods, aoMorrer
function M.novo(m, op)
	local s = setmetatable({ m = m, c = Corpo.novo(m, op.mods), op = op, H = op.H, papel = op.papel, est = "rebanho", t = 0, raiva = {}, ultDano = -99, bateu = {}, tGolpe = 0 }, M); s.c:tamanho(op.k); s.dano, s.res = op.dano, op.res; s.fCarga, s.fRec = 1, 1; s.eMax, s.eSeg = C.energia, C.energiaSeg
	for k, v in pairs({ Criatura = true, Especie = C.especie, NomeExibicao = C.nome, VidaMax = op.vida, Vida = op.vida, DonoUserId = 0, Porte = op.k >= 0.87 and "grande" or "medio", Escala = op.k, CorpoRaio = 5 * op.k, Selvagem = true, Energia = s.eMax }) do m:SetAttribute(k, v) end
	local f = m:FindFirstChild("ReceberDano") or Instance.new("BindableFunction"); f.Name = "ReceberDano"; f.OnInvoke = function(v, el, fonte) return s:receber(v, el, fonte) end; f.Parent = m
	s.c.calmo = "Repouso"; s.rec = { carga = 0, pisoteio = 0, guarda = 0 }; s.energia = s.eMax; return s
end
function M:estado(e, dur) if self.est ~= e then self.c.recua = nil; self:largarPoder(); self.m:SetAttribute("Estado", e == "morto" and "Morto" or e) end; self.est = e; self.t = 0; self.ate = dur or 1e9; self.sub = nil end
function M:postura(p)                                                        -- "Deitado" ou nil
	local c = self.c; if c.postura == p then return end; local ant = c.postura; c.postura = p
	if p then c:parar(); c.passada = nil; c:agir("Deitar", { trava = true, mistura = 0.4, solta = 0.4 }); c:locomover(p, 1, 0.6)
	elseif ant == "Deitado" and vivo(self.m) then c:agir("Levantar", { trava = true, mistura = 0.3, solta = 0.3, vel = (self.est == "luta" or self.est == "foge") and 1.9 or 1.15 }) end
	self.m:SetAttribute("Postura", p)
end
function M:longe(p) return ((p - self.c.pos) * XZ).Magnitude end

-- ------------------------------------------------------------------ quem ele pode atacar
function M:pode(a)
	if a == self.m or not vivo(a) then return false end; local r = raizDe(a); if not r then return false end
	if Players:GetPlayerFromCharacter(a) then return not segura(r.Position) and not (a:GetAttribute("Protegido")) end
	if not a:FindFirstChild("ReceberDano") then return false end
	return not (a:GetAttribute("Especie") == C.especie and (not dono(a) or not self.raiva[a])) and not segura(r.Position)
end
function M:emVolta(r, todos)
	local L = {}; for _, q in ipairs(Players:GetPlayers()) do if q.Character and self:pode(q.Character) and self:longe(raizDe(q.Character).Position) < r then table.insert(L, q.Character) end end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and (todos or a == self.alvo or self.raiva[a]) and (a:GetPivot().Position - self.c.pos).Magnitude < r + 6 and self:pode(a) then table.insert(L, a) end end; return L
end
function M:comRaiva() local mel, md; for a in pairs(self.raiva) do if self:pode(a) then local d = self:longe(raizDe(a).Position); if d < 90 and (not md or d < md) then mel, md = a, d end end end; return mel end

-- ------------------------------------------------------------------ ferir e apanhar
function M:ferir(a, dano, origem, investe)
	if not self:pode(a) then return "nada" end; dano *= self.dano * (1 + (os.clock() < (self.impAte or 0) and self.imp or 0)); local h = a:FindFirstChildOfClass("Humanoid"); self.m:SetAttribute("UltimoCombate", agora()); if dano <= 0 then return "nada" end
	if h then
		local plr = Players:GetPlayerFromCharacter(a); local g = plr and SS:FindFirstChild("Armas_Guarda"); local res
		if investe and plr then local f = SS:FindFirstChild("Golpe_Especial"); local ok, x = pcall(function() return f:Invoke(plr, "investida", self.m, 0) end); x = ok and x or nil; if x == "esquivou" then return "nada" elseif x == "perfeito" then dano, res, g = 0, x, nil elseif x == "derrubou" then g = nil end end      -- a carga joga a pessoa para tras (regra de todas as investidas)
		if g then local ok, d, r = pcall(g.Invoke, g, plr, dano, origem, self.m); if ok and type(d) == "number" then dano, res = d, r end end
		if res == "perfeito" then self.aberto = os.clock() + 1.6; if vivo(self.m) and not self.ch then self.c:agir("ReacaoGolpe", { mistura = 0.08 }) end end
		if dano > 0 then h:TakeDamage(dano) end
		if plr then for _, n in ipairs({ "Lobo_DonoAtacado", "Dragao_DonoAtacado", "Crocodilo_DonoAtacado", "Basilisco_DonoAtacado", "Bufalo_DonoAtacado", "Leao_DonoAtacado", "Escorpiao_DonoAtacado" }) do local ev = SS:FindFirstChild(n); if ev and ev:IsA("BindableEvent") then ev:Fire(plr, self.m) end end end
		return res or "acertou"
	end
	local f = a:FindFirstChild("ReceberDano"); if not f then return "nada" end; local ok, v = pcall(f.Invoke, f, dano * C.contraAnimal, "fisico", self.m); return ok and type(v) == "number" and v > 0 and "acertou" or "nada"
end
function M:receber(v, el, fonte)
	if type(v) ~= "number" or v ~= v or v <= 0 or not vivo(self.m) then return 0, "invalido" end; if self.m:GetAttribute("Petrificado") then self.m:SetAttribute("Petrificado", nil); return 0, "pedra" end
	if fonte and typeof(fonte) == "Instance" and fonte:IsA("Model") then
		if fonte:GetAttribute("Especie") == C.especie and not dono(fonte) and not dono(self.m) then return 0, "mesma especie" end
		if Players:GetPlayerFromCharacter(fonte) then v *= self.papel == "filhote" and C.armaFilhote or C.arma end          -- as armas ja vem multiplicadas pela vida do animal: aqui volta ao numero de golpes desejado
	else fonte = nil end
	do local red = self.res + ((el == nil or el == "fisico") and C.couro or 0); if (self.m:GetAttribute("GuardaBufalo") or 0) > agora() then red += C.guarda.reducao end; v *= 1 - math.min(red, C.tetoReducao) end
	self.imp = math.min(C.impeto.max, (os.clock() < (self.impAte or 0) and self.imp or 0) + C.impeto.cada); self.impAte = os.clock() + C.impeto.dur      -- Impeto Selvagem
	local e = self.escudo; if e and os.clock() < e.ate and e.v > 0 then local u = math.min(e.v, v); e.v -= u; self.m:SetAttribute("Escudo", e.v > 0 and math.ceil(e.v) or nil); if u >= v then self.m:SetAttribute("UltimoDano", agora()); if fonte then self.raiva[fonte] = os.clock() + 40; if self.H then self.H:ferido(self, fonte) end end return v, "acertou" end; v -= u end
	local vida = math.max(0, self.m:GetAttribute("Vida") - v); self.m:SetAttribute("Vida", vida); self.m:SetAttribute("UltimoDano", agora()); self.m:SetAttribute("UltimoCombate", agora()); self.ultDano = os.clock()
	if fonte then self.bateu[fonte] = (self.bateu[fonte] or 0) + v; self.raiva[fonte] = os.clock() + 40; self.ultBateu = fonte end
	if vida <= 0 then self:morrer(); if self.H and fonte then self.H:ferido(self, fonte) end return v, "morreu" end
	if self.H then self.H:ferido(self, fonte) elseif self.est ~= "luta" and fonte and self:pode(fonte) then self:atacar(fonte) end
	if self.c:livre() and not self.ch and not self.c.postura and os.clock() > (self.tReac or 0) and v > 6 then self.tReac = os.clock() + 1.8; self.c:agir(math.abs(self.c.vel) > 1 and "ReacaoGolpeMov" or "ReacaoGolpe", { mistura = 0.1 }) end
	return v, "acertou"
end
function M:morrer()
	self:largarPoder(); local m = self.m; self.c.dest = nil; self:estado("morto"); m:SetAttribute("Incapacitado", true); m:SetAttribute("EmAtaque", nil); m:SetAttribute("Postura", nil); self.c.postura = "Morte"; self.c.morto = true; self.c:solido(true); self.c:parar(); self.c:locomover("Morto", 1, 0.5); self.c:agir("Morte", { mistura = 0.2 })      -- Morto = a ultima pose, em laco, por baixo
	local quem, mais = nil, 0; for a, d in pairs(self.bateu) do local p = Players:GetPlayerFromCharacter(a) or (a.Parent and dono(a) and Players:GetPlayerByUserId(dono(a))); if p and d > mais then quem, mais = p, d end end
	if self.op.aoMorrer then self.op.aoMorrer(self, quem) end
end

-- ------------------------------------------------------------------ poderes
function M:pronto(n) return os.clock() >= self.rec[n] and self.energia >= C[n].gasto and vivo(self.m) end
function M:gasta(n) self.rec[n] = os.clock() + C[n].recarga * self.fRec; self.energia -= C[n].gasto; self.m:SetAttribute("Energia", math.floor(self.energia)) end
function M:largarPoder()                                                     -- volta ao normal (morreu, desistiu, trocou de estado)
	if self.ch then self:fimCarga("parou") end; self.m:SetAttribute("Preparando", nil); if self.H and self.H.carrega == self then self.H.carrega = nil end
	local e = self.m:GetAttribute("EmAtaque"); if e then self.m:SetAttribute("EmAtaque", nil) end
end
function M:mirar(a)                                                          -- encara, bufa e raspa o casco: da tempo de sair da frente
	local c = self.c; self.sub = "mira"; self.tMira = os.clock(); if self.H then self.H.carrega = self end; c:parar(raizDe(a).Position); self.m:SetAttribute("Preparando", "CargaDeChifres"); c:agir("Ameaca", { vel = 1.75, trava = true, vira = true, mistura = 0.2 })
end
function M:carregar(a, dir, alcance)
	local c, K = self.c, C.carga; self:gasta("carga"); self.sub = "carga"; if self.H then self.H.carrega = self end; c:largar(0.2); c.emCarga = {}; c.trombou = nil; c:solido(false); c.direto = true; c.giroFixo = math.rad(K.giro); c.impulso = 4; c.vel = math.max(c.vel, 8)
	self.ch = { a = a, de = c.pos, t = os.clock(), dir = dir or c:frente(), fim = alcance or K.alcance, vel = self:cacando() and K.velFuga or K.vel * (0.7 + 0.3 * math.min(1, c.k)), preso = alcance ~= nil }
	self.m:SetAttribute("Preparando", nil); self.m:SetAttribute("EmAtaque", "CargaDeChifres"); c.cadaPasso = function() self:naCarga() end
end
function M:naCarga()                                                         -- todo quadro, enquanto corre
	local c, x = self.c, self.ch; if not x then return end; local k, f, K = c.k, c:frente(), C.carga; local andou = self:longe(x.de); local r = x.a and vivo(x.a) and raizDe(x.a)
	if r and not x.passou then local v = (r.Position - c.pos) * XZ; if v:Dot(f) < 3 * k or v.Magnitude < 5 * k then x.passou = true; x.dir = f; if not x.preso then x.fim = math.min(x.fim, andou + K.passa) end elseif v:Dot(f) > 0 then x.dir = v.Unit end end
	c:ir(c.pos + x.dir * 40, x.vel); local lt = V(-f.Z, 0, f.X)
	for _, a in ipairs(self:emVolta(20 * k + 6, true)) do if c.emCarga and not c.emCarga[a] and not desviou(a) then
		local q = ponto(a, c:lugar(10)); local v = (q - c.pos) * XZ; local rr = raioDe(a); local fr = v:Dot(f)
		if fr > 2 * k and fr < 13.6 * k + rr and math.abs(v:Dot(lt)) < 5 * k + rr * 0.8 and q.Y - c.pos.Y < 11 * k + rr and q.Y - c.pos.Y > -5 then
			c.emCarga[a] = true; local res = self:ferir(a, C.golpe * K.fator * self.fCarga, c:boca(), true); if res ~= "nada" then self.m:SetAttribute("Impacto", agora()) end; if res == "perfeito" then self:fimCarga("perfeito") return end
			if not a:FindFirstChildOfClass("Humanoid") then local p = a:GetAttribute("Porte"); if p == "grande" or p == "gigante" or p == "colossal" then self:fimCarga("impacto") return end end
		end
	end end
	if c.trombou and c.vel > 0 and os.clock() - x.t > 0.15 then self:fimCarga("trombou") elseif andou > x.fim or os.clock() - x.t > 3.8 or c.nadando then self:fimCarga("fim") end
end
function M:fimCarga(por)
	local c, t = self.c, os.clock(); self.ch = nil; c.emCarga = nil; c.cadaPasso = nil; c.trombou = nil; c.giroFixo = nil; c.impulso = nil; c.direto = self.montada and true or nil; c.passou = t + 0.8; task.delay(0.8, function() if not c.emCarga then c:solido(true) end end)
	if self.m:GetAttribute("EmAtaque") == "CargaDeChifres" then self.m:SetAttribute("EmAtaque", nil) end; if self.H then if self.H.carrega == self then self.H.carrega = nil end; self.H.tCarga = t end
	if por == "trombou" then c.vel = 0; c:agir("ImpactoCarga", { trava = true, mistura = 0.06 }); self.tonto = t + C.carga.tonto + 0.3; self.m:SetAttribute("Tonto", agora() + C.carga.tonto) elseif por == "impacto" then c.vel = math.min(c.vel, 3); c:agir("ImpactoCarga", { trava = true, mistura = 0.06, solta = 0.3 }) elseif por == "perfeito" then c.vel *= 0.3; self.aberto = t + 1.8; c:agir("ReacaoGolpe", { mistura = 0.08 }) end
	self.sub = "curva"; self.tCurva = t + 2.4; self.tGolpe = t + 0.4; self.m:SetAttribute("FimCarga", por .. "#" .. math.floor(agora() * 10))
end
function M:pisotear(mov)                                                     -- Pisoteio Sismico: ergue as patas da frente e cai com o peso todo
	local c, P = self.c, C.pisoteio; self:gasta("pisoteio"); self.m:SetAttribute("EmAtaque", "PisoteioSismico")
	local dur = c:agir(mov and "PisoteioMov" or "Pisoteio", { trava = not mov, mistura = 0.14, vel = mov and 1 or 1.12, tAo = mov and P.bateMov or P.bate, ao = function()
		if not vivo(self.m) then return end; self.m:SetAttribute("Pisou", agora()); local o = c:lugar(5); local R = P.raio * math.max(c.k, 0.6)
		for _, a in ipairs(self:emVolta(R + 14, true)) do local q = ponto(a, o); local ch = a:FindFirstChildOfClass("Humanoid"); local pe = q.Y - (ch and 3 or 0) - c.pos.Y; if ((q - o) * XZ).Magnitude - raioDe(a) < R and pe < P.alto and pe > -7 and not desviou(a) then local res = self:ferir(a, C.golpe * P.fator, o + V(0, 2, 0)); if res ~= "nada" and res ~= "perfeito" and res ~= "esquivou" and vivo(a) then Ef.lento(a, P.lento, P.dur) end end end
	end, fim = function() if self.m:GetAttribute("EmAtaque") == "PisoteioSismico" then self.m:SetAttribute("EmAtaque", nil) end end }); self.tGolpe = os.clock() + dur + 0.2
end
function M:guardar()                                                         -- Guarda da Manada: muge e protege quem esta perto
	local G, c = C.guarda, self.c; self:gasta("guarda"); self.escudo = { v = self.m:GetAttribute("VidaMax") * G.escudo, ate = os.clock() + G.dura }; self.m:SetAttribute("Escudo", math.ceil(self.escudo.v)); self.m:SetAttribute("GuardaBufalo", agora() + G.dura); self.m:SetAttribute("Guardou", agora()); if c:livre() then c:agir("BramidoMov", { mistura = 0.2 }) end
	if self.H then for _, s in ipairs(self.H.membros) do if s ~= self and vivo(s.m) and self:longe(s.c.pos) < G.raio + 8 then s.m:SetAttribute("GuardaBufalo", agora() + G.dura) end end elseif self.protege then self:protege() end
	task.delay(G.dura, function() if self.m.Parent and self.escudo and os.clock() >= self.escudo.ate then self.m:SetAttribute("Escudo", nil) end end)
end
function M:chifrar(parado)
	local c = self.c; self.m:SetAttribute("EmAtaque", "Chifrada"); local dur = c:agir(parado and "Chifrada" or "ChifradaMov", { trava = parado, vira = true, vel = 1.25, mistura = 0.12, tAo = 0.6, ao = function()
		self.m:SetAttribute("EmAtaque", nil); if not vivo(self.m) then return end; local b = c:boca(); local f = c:frente(); for _, a in ipairs(self:emVolta(22 * c.k + 4)) do local q = ponto(a, b); local rr = raioDe(a); local v = (q - c.pos) * XZ; if ((q - b) * XZ).Magnitude < C.alcBoca * math.max(c.k, 0.6) + rr and math.abs(q.Y - b.Y) < 8 + rr and v.Magnitude > 0.1 and v.Unit:Dot(f) > 0.35 then self:ferir(a, C.golpe, b) end end
	end }); self.tGolpe = os.clock() + dur * 0.8 + entre(C.intervalo)
end

-- ------------------------------------------------------------------ comecos de estado
function M:cacando() return self.roubo ~= nil and self.roubo > os.clock() and self.ladrao ~= nil and vivo(self.ladrao) end                -- atras de quem levou o ovo
function M:atacar(a, so) self:postura(nil); self:estado("luta"); self:postura(nil); self.alvo = a; self.solo = so or nil; self.sumiu = 0; self.sub = "vai"; self.tLuta = os.clock(); self.perto, self.tPerto = 1e9, os.clock(); self.ordem = nil; self.c.calmo = "Repouso"; if not self.c:livre() and not self.c.acao.trava then self.c:largar() end end
function M:voltar() self.roubo, self.ladrao, self.solo, self.alvo = nil, nil, nil, nil; self.raiva = {}; self.c.caca = nil; self:estado("rebanho"); self.ordem = nil; if self.H then self.H:recebeu(self) end end
function M:avisar(a) self:postura(nil); self:estado("aviso"); self.alvo = a; self.avisou = nil; self.nAviso = 0 end
function M:fugir(p, vel) self:postura(nil); self:estado("foge"); self:postura(nil); self.ordem = nil; self.c.calmo = "Repouso"; self:rumar(p); self.vFuga = vel end
function M:rumar(d) self.destino = d; local L = self.H and self.H.mapa:rota(self.c.pos, d); self.rota = L or { d } end
function M:seguir(vel, modo) local L = self.rota; while #L > 1 and self:longe(L[1]) < 10 do table.remove(L, 1) end; self.c:ir(L[1], vel, modo); return self:longe(self.destino) end      -- anda pela rota; devolve a distancia ate o fim

-- ------------------------------------------------------------------ o que ele faz parado no lugar dele: pastar, beber, deitar, olhar
local FAZ = {}
function FAZ.pasta(s, o, t)
	local c, f = s.c, s.faz; if f and t < f.ate then if f.p then if s:longe(f.p) < 1 or c.preso > 1 then f.ate = 0 else c:ir(f.p, f.v, f.modo) end end return end; if not c:livre() then return end
	local r = rng:NextNumber(); c:parar(); s.faz = { ate = t + 5 }; f = s.faz
	if s.papel == "filhote" then                                             -- o filhote come menos, descansa e brinca de correr em volta da mae
		if r < 0.34 then c.calmo = "Pastar"; f.ate = t + rng:NextNumber(6, 12) elseif r < 0.62 then c.calmo = "Repouso"; f.ate = t + rng:NextNumber(4, 9) elseif r < 0.7 then c.calmo = "Repouso"; c:agir("Sacudir", { trava = true, mistura = 0.25 })
		else c.calmo = "Repouso"; local a = rng:NextNumber(0, 6.28); f.p = o.p + V(math.cos(a), 0, math.sin(a)) * rng:NextNumber(4, 11); f.v = rng:NextNumber() < 0.5 and 9 or 4; f.ate = t + 5; if not s.H:cabe(f.p, 3, s) then f.p = nil end end return
	end
	if r < 0.52 then c.calmo = "Pastar"; f.ate = t + rng:NextNumber(10, 24) elseif r < 0.8 then c.calmo = "Pastar"; local p = c:lugar(rng:NextNumber(12, 19), rng:NextNumber(-7, 7)); local q = c.pos + (p - c.pos) * XZ * 0.45; if ((q - o.p) * XZ).Magnitude < 14 then f.p = q; f.v = 0.85 * math.max(c.k, 0.7); f.modo = "pasta"; f.ate = t + 14 else c.calmo = "Repouso"; f.p = o.p + V(rng:NextNumber(-6, 6), 0, rng:NextNumber(-6, 6)); f.v = 2.6; f.ate = t + 9 end
	elseif r < 0.89 then c.calmo = "Repouso"; f.ate = t + rng:NextNumber(5, 10) elseif r < 0.94 then c.calmo = "Repouso"; c:agir("Sacudir", { trava = true, mistura = 0.25 }) elseif r < 0.965 then c.calmo = "Repouso"; c:agir("CocarChifres", { trava = true, mistura = 0.3 })
	elseif r < 0.985 and t > (s.H.tEspoja or 0) and s.H:cabe(c.pos, 9 * c.k, s) then s.H.tEspoja = t + 150; c.calmo = "Repouso"; c:agir("Espojar", { trava = true, mistura = 0.4, solta = 0.5 }); f.ate = t + 16
	elseif s.papel == "lider" then c.calmo = "Repouso"; c:agir("Bramido", { trava = true, mistura = 0.3, vel = 0.9 }) else f.ate = t + 3 end
end
function FAZ.bebe(s, o, t) local c = s.c; c:parar(o.olha); c.calmo = "Repouso"; if c:livre() and t > (s.tBebe or 0) and math.abs(c.w) < 0.05 then s.tBebe = t + 6 + rng:NextNumber(1, 5); c:agir("Beber", { trava = true, mistura = 0.4, solta = 0.3 }) end end
function FAZ.deita(s, o, t) local c = s.c; c:parar(not c.postura and o.olha or nil); c.calmo = "Repouso"; o.deita = o.deita or t + rng:NextNumber(1, 9); if t > o.deita and not c.postura and c:livre() and math.abs(c.w) < 0.05 then s:postura("Deitado") end end
function FAZ.olha(s, o) s.c.calmo = "Repouso"; s.c:parar(o.olha) end
function FAZ.posto(s, o, t) local c = s.c; if t > (s.tPosto or 0) then s.tPosto = t + rng:NextNumber(9, 22); c.calmo = rng:NextNumber() < 0.6 and "Pastar" or "Repouso" end; c:parar(o.olha) end

local E = {}; M.E = E
function E.rebanho(s)
	local o, c, t = s.ordem, s.c, os.clock(); if not o then c:parar(); return end; if not c:livre() and c.acao.trava and not o.urgente then return end; local d = s:longe(o.p)
	if o.recua and (o.espera or 0) <= 0 then c.recua = { resta = o.recua }; o.recua = nil end; if c.recua then return end
	if o.tipo == "guia" then c.calmo = "Repouso"; if o.espera then c:parar() return end; if s:seguir(o.vel) < 9 then s.H:chegou() end; if c.preso > 3 then c.preso = 0; s.H:chegou(true) end return end      -- o lider leva a manada
	if o.tipo == "segue" then c.calmo = "Pastar"; if o.p0 and d > 5 then s:postura(nil); c:ir(o.p, o.vel) else c:parar() end return end
	if s.noLugar and d < 11 + (o.solto or 0) or d < 2.4 then
		s.noLugar = true; if c.nada then c.nada = nil end; FAZ[o.faz or "pasta"](s, o, t)
	else
		s.noLugar = false; s.faz = nil; if c.postura then s:postura(nil) return end; c.calmo = "Repouso"; local v = o.vel or d > 60 and C.trotar or C.andar
		if d > 50 then if s.destino ~= o.p or not s.rota then if s.c:na() then s.destino = o.p; s.rota = { o.p } else s:rumar(o.p) end end; s:seguir(v) else c:ir(o.p, math.min(v, 1.2 + d * 0.8)) end
		if c.preso > 3.2 then c.preso = 0; s.presoN = (s.presoN or 0) + 1; o.p = s.H:vaga(s, s.H.lugar) or c.pos; s.rota = nil; if s.presoN > 3 then s.presoN = 0; o.p = c.pos end end
	end
end
function E.aviso(s)                                                          -- para de frente, bufa, abaixa a cabeca e raspa o casco
	local a, c = s.alvo, s.c; if not s:pode(a) then s:voltar() return end; local r = raizDe(a); local v = (r.Position - c.pos) * XZ; c:parar(r.Position); c.calmo = "Repouso"
	if c:livre() and (s.nAviso == 0 or os.clock() > (s.tAv or 0)) and (v.Unit:Dot(c:frente()) > 0.9 or s.t > 2.2) then
		s.nAviso += 1; local n = s.nAviso; local nome = n == 1 and "Ameaca" or n % 2 == 0 and "RasparCasco" or "Bramido"; s.m:SetAttribute("Avisou", agora()); local dur = c:agir(nome, { trava = true, vira = true, mistura = 0.3 }); s.tAv = os.clock() + dur + 1.2; if n == 1 then task.delay(dur * 0.8, function() s.avisou = s.avisou or os.clock() end) end
	end
end
function E.foge(s)
	if s.papel == "comum" and s.H and s.H.est == "defesa" and s.H.alvo and s:pode(s.H.alvo) and s:longe(raizDe(s.H.alvo).Position) < 27 then s:atacar(s.H.alvo, true) return end      -- 29/12: chegaram perto dos filhotes
	local d = s:seguir(s.vFuga or 17); local c = s.c; if d < 14 or c.preso > 4 then c.preso = 0; c:parar(s.H and s.H.alvo and vivo(s.H.alvo) and raizDe(s.H.alvo).Position or nil); s.rota = { c.pos }; s.destino = c.pos end
end
-- alvo montado: o animal embaixo dele e quem esta ao alcance; quem monta fica na lista de raiva para quando descer
local function leva(m, a) local p = m and a and m:GetAttribute("CavaleiroUserId") and Players:GetPlayerFromCharacter(a); return p ~= nil and p ~= false and m:GetAttribute("CavaleiroUserId") == p.UserId end
local function montaria(a) local h = a:FindFirstChildOfClass("Humanoid"); if not (h and h.Sit) then return nil end; for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:IsDescendantOf(workspace) and leva(m, a) then return m end end; return nil end
function E.luta(s, dt)
	local a, c, t = s.alvo, s.c, os.clock(); local k = c.k; if s.sub == "carga" then if not s.ch then s.sub = "vai" end return end
	if s.tonto then c:parar(); if t < s.tonto then return end; s.tonto = nil; s.m:SetAttribute("Tonto", nil) end
	local caca = s:cacando(); c.nada = true; c.caca = caca or nil; if caca and a ~= s.ladrao and not leva(a, s.ladrao) and s:pode(s.ladrao) then s.alvo = s.ladrao; a = s.alvo end
	if t > (s.tTroca or 0) and not caca and s.sub ~= "mira" then s.tTroca = t + 1; local b = s.ultBateu; if b and b ~= a and t - s.ultDano < 2 and s:pode(b) and s:longe(raizDe(b).Position) < 34 and rng:NextNumber() < 0.45 then s.alvo = b; a = b end end
	if not (a and s:pode(a)) then local n = s:comRaiva(); if n then s.alvo = n return end; s:voltar() return end
	if t > (s.tMont or 0) and s.sub ~= "mira" then s.tMont = t + 0.5; local mt = montaria(a); if mt and mt ~= s.m then s.raiva[mt], s.raiva[a] = t + 20, math.max(s.raiva[a] or 0, t + 20); if s:pode(mt) then s.alvo = mt; a = mt end end end
	local r = raizDe(a); local v = (r.Position - c.pos) * XZ; local d = v.Magnitude; local f = d > 0.5 and v.Unit:Dot(c:frente()) or 1; local H = s.H
	if H and not caca then if ((r.Position - H.centro) * XZ).Magnitude > H.raio + C.folga or s.solo and math.min(d, H.ninho and ((r.Position - H.ninho.c0) * XZ).Magnitude or d) > C.calma or c.boia and not c.nada then s:voltar() return end end; if H and caca and H.ninho and ((r.Position - H.ninho.c0) * XZ).Magnitude > C.ninho.salvo + 8 then s:voltar() return end
	if enxerga(s, a) then s.sumiu = 0 else s.sumiu += dt; if s.sumiu > (caca and C.roubo.perde or C.perde) and not s.comp then s:voltar() return end end
	if not c.nada then local _, y = Corpo.livreEm(r.Position, k); if y and Corpo.fundo(r.Position, y) > C.aguaMax * k then s.naAgua = (s.naAgua or 0) + dt; if s.naAgua > 5 and d > 20 then s.naAgua = 0; s:voltar() return end else s.naAgua = 0 end end      -- foi para a agua funda: ele nao entra
	s.m:SetAttribute("UltimoCombate", agora()); local b = c:boca(); local db = ((ponto(a, b) - b) * XZ).Magnitude - raioDe(a)
	if s.aberto and t < s.aberto then c:parar(r.Position) return end; if a:GetAttribute("Petrificado") then s.tPerto = t end
	if s.sub == "mira" then c.olha = r.Position; s.tPerto = t; local q = t - s.tMira; if d > C.carga.ate + 16 then c:largar(0.25); s.m:SetAttribute("Preparando", nil); if H and H.carrega == s then H.carrega = nil end; s.sub = "vai" elseif q > C.carga.prepara and (f > 0.93 or q > 2.1) then s:carregar(a) end return end
	local seco = not c.nadando; local solto = c:livre() and t > s.tGolpe
	if solto and seco then
		if s:pronto("guarda") and s.m:GetAttribute("Vida") < s.m:GetAttribute("VidaMax") * C.guarda.vida then s:guardar() return end
		s.flanco = d < 13 * k + 2 and f < 0.4 and (s.flanco or 0) + dt or 0; if s:pronto("pisoteio") and (s.flanco > 0.7 or d < 9 * k + 1 and f < 0.75 or #s:emVolta(C.pisoteio.raio * k + 6) >= 2) then s.flanco = 0; s:pisotear(math.abs(c.vel) > 4) return end
	end
	if solto and db < 2 * k + c.vel * 0.14 and f > 0.5 then s:chifrar(c.vel < 4 and db < 1.6) return end
	local naFila = H and H.carrega and H.carrega ~= s and H.carrega.est == "luta" or H and t - (H.tCarga or 0) < 0.8
	if solto and seco and not naFila and s:pronto("carga") and d > C.carga.de * k and d < C.carga.ate and s.sumiu == 0 and t > (s.tLinha or 0) then s.tLinha = t + 0.5; if c:linhaLivre(r.Position) then if caca and f > 0.95 and c.vel > 14 then s.tPerto = t; s:carregar(a) else s:mirar(a) end return end end      -- atras do ovo, ja correndo e na mira: vai direto
	if s.sub == "curva" then s.tPerto = t; c:ir(r.Position, f > 0.3 and C.trotar * 1.3 or C.trotar); if f > 0.9 or t > s.tCurva then s.sub = "vai" end return end      -- volta em arco largo
	if s.sub == "abre" then s.tPerto = t; if t > s.tAbre or d > 34 then s.sub = "vai" else c:ir(s.saida, C.correr * 0.8) return end end
	if solto and not caca and seco and d < 17 * k and s.energia >= C.carga.gasto and s.rec.carga - t < 1.2 and t > (s.tAbriu or 0) and not naFila then s.tAbriu = t + 9; s.sub = "abre"; s.tAbre = t + 2.6; local lado = rng:NextNumber() < 0.5 and 1 or -1; s.saida = c:lugar(36, 15 * lado) return end      -- ganha espaco para a proxima carga
	if H and not caca and H:naBriga(s) > 2 then s.tPerto = t; s.ladoRod = s.ladoRod or (rng:NextNumber() < 0.5 and 1 or -1); local n = d > 0.5 and v.Unit or c:frente(); if d < 40 then c:ir(r.Position + CFrame.Angles(0, 0.8 * s.ladoRod, 0):VectorToWorldSpace(-n) * 30, C.trotar * 0.9) return end end      -- o terceiro fecha a volta e espera a vez
	if db < s.perto - 2 or db < 6 then s.perto, s.tPerto = db, t elseif t - s.tPerto > (caca and 40 or 10) and not s.comp then s:voltar() return end      -- nao consegue chegar: desiste
	if db < 1.5 and f > 0.3 then c:parar(r.Position) else
		local vm = c.nadando and C.roubo.nadar or caca and C.roubo.correr or C.correr; local q = r.Position; if caca and db > 8 then q += r.AssemblyLinearVelocity * XZ * math.min(C.roubo.corta, db / vm) end      -- corta a frente do ladrao
		c:ir(q, caca and db > 8 and vm or math.min(vm, math.sqrt(30 * math.max(0, db - 1.2)) + 4))
	end
	if c.preso > 5 then c.preso = 0; if not caca and not s.comp then s:voltar() end end
end
function E.morto() end

function M:pedra() local p = self.m:GetAttribute("Petrificado"); if not p then return false end; if agora() > p then self.m:SetAttribute("Petrificado", nil) return false end; self.c:parar(); self.c.vel = 0; return true end      -- virou pedra (Olhar do Basilisco): nao se mexe
function M:pensar(dt)                                                        -- chamado ~10x por s
	self.t += dt; if self.est == "morto" or self:pedra() then return end
	if self.energia < self.eMax then self.energia = math.min(self.eMax, self.energia + self.eSeg * dt); self.m:SetAttribute("Energia", math.floor(self.energia)) end
	local t = os.clock(); for a, ate in pairs(self.raiva) do if t > ate or not a.Parent then self.raiva[a] = nil end end
	if t - self.ultDano > C.regenEspera and self.est ~= "luta" then local v, m = self.m:GetAttribute("Vida"), self.m:GetAttribute("VidaMax"); if v < m then v = math.min(m, v + m * C.regen * dt); self.m:SetAttribute("Vida", v); if v >= m then self.bateu = {} end end end
	E[self.est](self, dt)
end
return M
