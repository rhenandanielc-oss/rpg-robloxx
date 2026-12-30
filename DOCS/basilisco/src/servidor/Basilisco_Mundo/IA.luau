-- Basilisco_Mundo/IA (26/12): a vida do Basilisco selvagem. Predador de tocaia: descansa em terra firme, muda de lugar devagar, enterra-se na lama e espera.
-- Quem chega de costas e seguido em silencio; quem chega de frente leva um aviso; quem insiste, encosta ou bate, e atacado. Morde andando, varre com a cauda
-- quem fica do lado ou atras, recua um passo, rodeia e volta. Nao sai muito do territorio. A mae do ninho nao se afasta e nao avisa duas vezes.
-- Regra 19: basiliscos selvagens nao brigam entre si; atacam outras especies e podem atacar o animal de um jogador. Regra 20: dificil de matar.
-- Poderes (Config): Olhar Petrificante em quem o encara de frente; Espiral Defensiva quando esta cercado ou apanhando muito; Emboscada (invisivel, so rastros) para espreitar e para sumir no meio da briga.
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
local function ponto(a, p) local r = raizDe(a); if a:FindFirstChildOfClass("Humanoid") then return r.Position end; local e = a:GetExtentsSize(); local L = math.max(0, e.Z / 2 - math.clamp(math.min(e.X, e.Z) / 2, 1, 6)) * 0.85; local f = r.CFrame.LookVector * V(1, 0, 1); if f.Magnitude < 0.1 then return r.Position end; f = f.Unit; return r.Position + f * math.clamp((p - r.Position):Dot(f), -L, L) end
local rVe = RaycastParams.new(); rVe.FilterType = Enum.RaycastFilterType.Exclude; rVe.IgnoreWater = true; rVe.RespectCanCollide = true      -- capim e folhas nao escondem ninguem
local function enxerga(s, a) local r = raizDe(a); local f = { s.m, a }; for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(f, x) end end; rVe.FilterDescendantsInstances = f; local de = s.c:boca() + V(0, 1.6, 0); local h = workspace:Raycast(de, r.Position + V(0, 0.6, 0) - de, rVe); return h == nil or h.Instance.Transparency > 0.6 end

M.util = { agora = agora, dono = dono, raizDe = raizDe, vivo = vivo, segura = segura, raioDe = raioDe, ponto = ponto, enxerga = enxerga, entre = entre }
-- op: centro, raio, descansos, lamas, ninho (modelo) ou nil, mods
function M.novo(m, op)
	local s = setmetatable({ m = m, c = Corpo.novo(m, op.mods), op = op, est = "pausa", t = 0, ate = 2, raiva = {}, ultDano = -99, bateu = {} }, M)
	local mae = op.ninho ~= nil; local K = C.ninho; s.mae = mae; local vm = C.vida * (mae and K.vidaMae or 1); s.dano = mae and K.danoMae or 1
	for k, v in pairs({ Criatura = true, Especie = C.especie, NomeExibicao = C.nome, VidaMax = vm, Vida = vm, DonoUserId = 0, Porte = "grande", Escala = 1, CorpoRaio = 5, Selvagem = true, Energia = C.energia, GuardiaoNinho = mae and op.ninho.Name or nil }) do m:SetAttribute(k, v) end
	local f = m:FindFirstChild("ReceberDano") or Instance.new("BindableFunction"); f.Name = "ReceberDano"; f.OnInvoke = function(v, el, fonte) return s:receber(v, el, fonte) end; f.Parent = m
	s.c.calmo = "Repouso"; s.rec = { olhar = 0, espiral = 0, emboscada = 0 }; s.energia = C.energia; s.golpesLev = {}; return s
end
function M:estado(e, dur) if self.est ~= e and not (self.some and (e == "luta" or e == "espreita")) then self:largarPoder() end; self.c.bravo = e == "luta"; if self.est ~= e then self.m:SetAttribute("Estado", e == "morto" and "Morto" or e) end; self.est = e; self.t = 0; self.ate = dur or 1e9; self.sub = nil end
function M:postura(p)                                                        -- "Deitado" | "Emboscado" | nil
	local c = self.c; if c.postura == p then return end; local ant = c.postura; c.postura = p
	if p then self.c:parar(); if p == "Deitado" then c:agir("Deitar", { trava = true, mistura = 0.3 }) end; c:locomover(p, 1, p == "Emboscado" and 0.9 or 0.6)
	elseif ant == "Deitado" and vivo(self.m) then c:agir("Levantar", { trava = true, mistura = 0.25, vel = self.est == "luta" and 1.9 or 1 }) end
	self.m:SetAttribute("Postura", p)
end

-- ------------------------------------------------------------------ poderes
function M:pronto(n) return C[n] and os.clock() >= self.rec[n] and self.energia >= C[n].gasto and vivo(self.m) end
function M:gasta(n) self.rec[n] = os.clock() + C[n].recarga; self.energia -= C[n].gasto; self.m:SetAttribute("Energia", self.energia) end
function M:largarPoder()                                                     -- volta ao normal (morreu, desistiu, trocou de estado)
	if self.some then self:aparecer() end
	if self.anel then self.anel = nil; self.c:enrolar(false); if self.c.postura == "Espiral" then self.c.postura = nil end; self.m:SetAttribute("Espiral", nil); if vivo(self.m) then self.c:agir("Desenrolar", { trava = true, mistura = 0.12 }) end end
	if self.m:GetAttribute("EmAtaque") == "OlharPetrificante" then self.m:SetAttribute("EmAtaque", nil) end
end
local function encara(a, p) local r = raizDe(a); local v = (p - r.Position) * XZ; local l = r.CFrame.LookVector * XZ; return v.Magnitude < 1 or l.Magnitude > 0.05 and l.Unit:Dot(v.Unit) > 0 end      -- virado para ele ate 90 graus
function M:olharDePedra(a)                                                   -- Olhar Petrificante: 0,5 s encarando; pega todos os que olham para ele no cone
	self:gasta("olhar"); local c, O = self.c, C.olhar; self.m:SetAttribute("EmAtaque", "OlharPetrificante"); c:parar(raizDe(a).Position)
	c:agir("Encarar", { trava = true, mistura = 0.12, tAo = O.prepara, fim = function() if self.m:GetAttribute("EmAtaque") == "OlharPetrificante" then self.m:SetAttribute("EmAtaque", nil) end end, ao = function()
		if not vivo(self.m) then return end; local pegou = false
		for _, q in ipairs(Players:GetPlayers()) do local x = q.Character; local r = x and raizDe(x); if r and self:pode(x) then local b = c:boca(); local v = (r.Position - b) * XZ
			if v.Magnitude < O.alcance and math.abs(r.Position.Y - b.Y) < 12 and (v.Magnitude < 3 or ((r.Position - c.pos) * XZ).Unit:Dot(c:frente()) > O.cone) and encara(x, b) and enxerga(self, x) then
				if Ef.olhar(x, self.m, function() return vivo(self.m) and not self.anel and vivo(x) and (raizDe(x).Position - c:boca()).Magnitude < O.alcance + 10 and encara(x, c:boca()) and enxerga(self, x) end) then pegou = true end end end end
		if not pegou and c.acao and c.acao.nome == "Encarar" then c:largar(); self.m:SetAttribute("EmAtaque", nil) end
	end }); if c.acao then c.acao.vira = true end; self.tGolpe = os.clock() + O.prepara + O.sobe + 0.2
end
function M:espiralar()                                                       -- Espiral Defensiva: 4 s enrolado, 60% menos dano, contra-golpe em quem encosta
	self:gasta("espiral"); local c = self.c; self.m:SetAttribute("EmAtaque", nil); self.golpesLev = {}; c:parar(); self.anel = os.clock() + C.espiral.dura; self.tContra = os.clock() + 0.6; c.postura = "Espiral"; c:enrolar(true); self.m:SetAttribute("Espiral", agora() + C.espiral.dura); c:locomover("Espiral", 1, 0.35); c:agir("Enrolar", { trava = true, mistura = 0.1 })
end
function M:contragolpe()
	self.tContra = os.clock() + C.espiral.cada; local bateu = false; for _, a in ipairs(self:emVolta(26)) do local q = raizDe(a).Position; if math.abs(q.Y - self.c.pos.Y) < 9 and self.c:perto(q, C.espiral.alcance + raioDe(a) - 1.2) then bateu = true; self:ferir(a, C.mordida * C.espiral.fator, self.c.pos + V(0, 2, 0)) end end; if bateu then self.m:SetAttribute("Contragolpe", agora()) end
end
function M:cacando() return self.roubo ~= nil and self.roubo > os.clock() and self.ladrao ~= nil and vivo(self.ladrao) end                -- atras de quem levou o ovo
function M:sumir() local caca = self:cacando(); local du = caca and C.roubo.some or C.emboscada.dura; if caca then self.rec.emboscada = os.clock() + du + C.roubo.recarga else self:gasta("emboscada") end; self.some = os.clock() + du; self.m:SetAttribute("Invisivel", agora()); self.m:SetAttribute("PassoInvisivel", agora() + du) end      -- PassoInvisivel: a trava de mira dos dragoes ja respeita
function M:aparecer() if self.some then self.some = nil; self.m:SetAttribute("Invisivel", nil); self.m:SetAttribute("PassoInvisivel", nil); return true end return false end      -- devolve se estava invisivel (o primeiro golpe e mais forte)

-- ------------------------------------------------------------------ quem ele pode atacar
function M:pode(a)
	if a == self.m or not vivo(a) then return false end; local r = raizDe(a); if not r then return false end
	if Players:GetPlayerFromCharacter(a) then return not segura(r.Position) and not (a:GetAttribute("Protegido")) end
	if not a:FindFirstChild("ReceberDano") then return false end
	return not (a:GetAttribute("Especie") == C.especie and (not dono(a) or not self.raiva[a])) and not segura(r.Position)
end
function M:dentro(p, folga) return ((p - self.op.centro) * XZ).Magnitude < self.op.raio + (folga or 0) end
function M:procurar()                                                        -- a ameaca ou a presa mais importante a vista
	local c = self.c; local p, f = c.pos, c:frente(); local mel, nota
	local function ver(a, alc, peso)
		local r = raizDe(a); if not r then return end; local d = (r.Position - p) * XZ; local n = d.Magnitude; if n > alc or math.abs(r.Position.Y - p.Y) > 26 or not self:pode(a) then return end
		if not self:dentro(r.Position, C.folgaTerritorio * 0.8) then return end
		if n > C.veCostas and d.Unit:Dot(f) < C.fov and not self.mae then return end
		local h = a:FindFirstChildOfClass("Humanoid"); if h and c.postura and h.MoveDirection.Magnitude < 0.05 and n > alc * 0.6 then return end      -- deitado, so percebe de longe quem se mexe
		local v = n * peso; if (not nota or v < nota) and enxerga(self, a) then mel, nota = a, v end
	end
	local k = c.postura == "Deitado" and 0.72 or 1
	for _, q in ipairs(Players:GetPlayers()) do if q.Character then ver(q.Character, C.ve * k, 1) end end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and a ~= self.m and (not a:GetAttribute("Miudo") or self.raiva[a]) and (a:GetPivot().Position - p).Magnitude < C.veAnimal + 14 then ver(a, C.veAnimal * k, 1.35) end end
	return mel, mel and ((raizDe(mel).Position - p) * XZ).Magnitude
end
function M:perigoNinho()                                                     -- quem chegou perto dos ovos
	local n = self.op.ninho; if not n or not n.PrimaryPart then return end; local p = n.PrimaryPart.Position; local mel, md
	for _, q in ipairs(Players:GetPlayers()) do local a = q.Character; local r = a and raizDe(a); if r and self:pode(a) then local d = (r.Position - p).Magnitude; if d < C.ninho.guarda and (not md or d < md) then mel, md = a, d end end end
	return mel, md
end

-- ------------------------------------------------------------------ ferir
function M:ferir(a, dano, origem)
	if not self:pode(a) then return "nada" end; dano *= self.dano; local h = a:FindFirstChildOfClass("Humanoid"); self.m:SetAttribute("UltimoCombate", agora())
	if h then
		local plr = Players:GetPlayerFromCharacter(a); local g = plr and SS:FindFirstChild("Armas_Guarda"); local res
		if g then local ok, d, r = pcall(g.Invoke, g, plr, dano, origem, self.m); if ok and type(d) == "number" then dano, res = d, r end end
		if res == "perfeito" then self.aberto = os.clock() + 1.6; self.golpes = 0; if vivo(self.m) then self.c:agir(rng:NextNumber() < 0.5 and "ReacaoE" or "ReacaoD", { junto = false }) end end
		if dano > 0 then h:TakeDamage(dano); if res ~= "bloqueou" then Ef.toxina(a, self.m) end end
		if plr then for _, n in ipairs({ "Lobo_DonoAtacado", "Dragao_DonoAtacado", "Crocodilo_DonoAtacado" }) do local ev = SS:FindFirstChild(n); if ev and ev:IsA("BindableEvent") then ev:Fire(plr, self.m) end end end
		return res or "acertou"
	end
	local f = a:FindFirstChild("ReceberDano"); if not f then return "nada" end; local ok, v = pcall(f.Invoke, f, dano * C.contraAnimal, "fisico", self.m); if ok and type(v) == "number" and v > 0 then Ef.toxina(a, self.m); return "acertou" end; return "nada"
end
function M:receber(v, el, fonte)
	if type(v) ~= "number" or v ~= v or v <= 0 or not vivo(self.m) then return 0, "invalido" end; if self.m:GetAttribute("Petrificado") then self.m:SetAttribute("Petrificado", nil); return 0, "pedra" end
	if fonte and typeof(fonte) == "Instance" and fonte:IsA("Model") then
		if fonte:GetAttribute("Especie") == C.especie and not dono(fonte) and not dono(self.m) then return 0, "mesma especie" end
		if Players:GetPlayerFromCharacter(fonte) then v *= C.arma end          -- as armas ja vem multiplicadas pela vida do animal: aqui volta ao numero de golpes desejado
	else fonte = nil end
	do local red = (el == nil or el == "fisico") and C.resistencia or 0; if self.anel then red += C.espiral.reducao end; v *= 1 - math.min(red, C.tetoReducao) end
	table.insert(self.golpesLev, os.clock()); if #self.golpesLev > 8 then table.remove(self.golpesLev, 1) end
	if self.abrigo and os.clock() < self.abrigo and self.est ~= "luta" then v *= 0.2 end      -- recuou para o abrigo: atirar de onde ele nao alcanca quase nao rende
	local vida = math.max(0, self.m:GetAttribute("Vida") - v); self.m:SetAttribute("Vida", vida); self.m:SetAttribute("UltimoDano", agora()); self.m:SetAttribute("UltimoCombate", agora()); self.ultDano = os.clock()
	if fonte then self.bateu[fonte] = (self.bateu[fonte] or 0) + v; self.raiva[fonte] = os.clock() + 40; self.ultBateu = fonte end
	if vida <= 0 then self:morrer(); return v, "morreu" end
	if self.est ~= "luta" and not (self.est == "recua" and self.t < 1.2) and fonte and self:pode(fonte) then if self.est ~= "volta" or self:dentro(raizDe(fonte).Position, C.folgaTerritorio) and self.t > 1.5 and (raizDe(fonte).Position - self.c.pos).Magnitude < 60 then self:atacar(fonte) end end
	if self.c:livre() and not self.anel and not self.some and os.clock() > (self.tReac or 0) and v > 6 then self.tReac = os.clock() + 1.4; local r = fonte and raizDe(fonte); local d = self.c:frente(); local lado = r and (r.Position - self.c.pos):Dot(V(-d.Z, 0, d.X)) or 0; self.c:agir(lado < 0 and "ReacaoE" or "ReacaoD", {}) end
	return v, "acertou"
end
function M:morrer()
	self:largarPoder(); local m = self.m; self.c.dest = nil; self:estado("morto"); m:SetAttribute("Incapacitado", true); m:SetAttribute("EmAtaque", nil); m:SetAttribute("Postura", nil); self.c.postura = "Morte"; self.c.morto = true; self.c:parar(); self.c:locomover("Morto", 1, 0.5); self.c:agir("Morte", { mistura = 0.15 })      -- Morto = a ultima pose, em laco, por baixo
	local quem, mais = nil, 0; for a, d in pairs(self.bateu) do local p = Players:GetPlayerFromCharacter(a) or (a.Parent and dono(a) and Players:GetPlayerByUserId(dono(a))); if p and d > mais then quem, mais = p, d end end
	if self.op.aoMorrer then self.op.aoMorrer(self, quem) end
end

-- ------------------------------------------------------------------ comecos de estado
function M:atacar(a)
	self.alvo = a; self:estado("luta"); self:postura(nil); self.perto, self.tPerto = 1e9, os.clock(); self.golpes = rng:NextInteger(C.golpes[1], C.golpes[2]); self.tGolpe = 0; self.sumiu = 0; self.sub = "vai"; self.tLuta = os.clock()
end
function M:voltar() self.longeCasa = (self.nadou or self.mae and self:cacando()) and true or nil; self.nadou = nil; self.roubo = nil; self.ladrao = nil; self.abrigo = os.clock() + 12; self.rota0 = nil; self.alvo = nil; self.raiva = {}; self:estado("volta", 40); self.casa = self:lugarCalmo(self.mae and "posto" or "descanso") end
function M:lugarCalmo(tipo)
	local L = tipo == "lama" and self.op.lamas or self.op.descansos; if tipo == "posto" then return self.op.posto end
	if #L > 0 then local o; for _ = 1, 6 do o = L[rng:NextInteger(1, #L)]; if ((o - self.c.pos) * XZ).Magnitude > 30 then return o end end; return o end
	return self.op.mapa:sorteio(rng, self.c.pos, 40)
end
function M:patrulhar()                                                       -- segue de pausa em pausa por pontos do proprio territorio
	local r = rng:NextNumber(); self.tipoDest = r < 0.42 and #self.op.lamas > 0 and "lama" or r < 0.74 and "descanso" or "passeio"
	local d; if self.tipoDest == "passeio" then d = self.op.mapa:sorteio(rng, self.c.pos, 40) else d = self:lugarCalmo(self.tipoDest) end
	self:postura(nil); self:estado("patrulha", 110); self:rumar(d, C.andar)
end
function M:rumar(d) self.destino = d; self.rota = self.op.mapa:rota(self.c.pos, d) or { d } end
function M:seguir(vel)                                                       -- anda pela rota; devolve a distancia ate o fim
	local L = self.rota; while #L > 1 and ((L[1] - self.c.pos) * XZ).Magnitude < 8 do table.remove(L, 1) end; self.c:ir(L[1], vel); return ((self.destino - self.c.pos) * XZ).Magnitude
end

-- ------------------------------------------------------------------ golpes
function M:morder(parado)
	local forte = self:aparecer()
	local c, a = self.c, self.alvo; local r = raizDe(a); if not r then return end; local d = c:frente(); local lado = (r.Position - c.pos):Dot(V(-d.Z, 0, d.X)); local L = lado < 0 and "E" or "D"
	self.m:SetAttribute("EmAtaque", "Mordida"); self.golpes -= 1
	local function ao()
		self.m:SetAttribute("EmAtaque", nil); if not (vivo(self.m) and vivo(a) and raizDe(a)) then return end; local q = raizDe(a).Position; local b = c:boca(); local v = (ponto(a, b) - b) * XZ; local rr = raioDe(a)
		if v.Magnitude < C.alcBoca + rr and math.abs(q.Y - b.Y) < 6 + rr and ((q - c.pos) * XZ).Unit:Dot(c:frente()) > 0.35 then self:golpeDeTocaia(a, C.mordida, b, forte) end
	end
	local nome = parado and "Mordida" .. L or "MordidaMov" .. L; local cl = self.op.mods.clipes; if not cl[nome] then nome = "Mordida" .. L end
	local dur = c:agir(nome, { trava = parado, ao = ao, tAo = 0.40, vel = 1.1 }); self.tGolpe = os.clock() + dur + entre(C.intervalo)
end
-- primeiro golpe depois de invisivel: +50% e atordoa 1,5 s (se a pessoa nao bloqueou nem desviou)
function M:golpeDeTocaia(a, dano, b, forte) local res = self:ferir(a, dano * (forte and C.emboscada.fator or 1), b); if forte and res == "acertou" and a:FindFirstChildOfClass("Humanoid") then Ef.atordoar(a, C.emboscada.atordoa, self.m) end; return res end
function M:varrer(L)
	self:aparecer()
	local c = self.c; self.m:SetAttribute("EmAtaque", "Caudada"); self.golpes -= 1
	local dur = c:agir("Caudada" .. L, { trava = true, tAo = 0.52, ao = function()
		self.m:SetAttribute("EmAtaque", nil); if not vivo(self.m) then return end; local d = c:frente(); local t = V(-d.Z, 0, d.X) * (L == "E" and -1 or 1)
		for _, a in ipairs(self:emVolta(24)) do local q = raizDe(a).Position; local v = (q - c.pos) * XZ; if v:Dot(d) < 4 and v:Dot(t) > -3 - 0.3 * v.Magnitude and ((q - c:lugar(-7)) * XZ).Magnitude < 14 + raioDe(a) then self:ferir(a, C.cauda, c:lugar(-9)) end end
	end }); self.tGolpe = os.clock() + dur + entre(C.intervalo)
end
function M:emVolta(r)
	local L = {}; for _, q in ipairs(Players:GetPlayers()) do if q.Character and self:pode(q.Character) and (raizDe(q.Character).Position - self.c.pos).Magnitude < r then table.insert(L, q.Character) end end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and (a == self.alvo or self.raiva[a]) and self:pode(a) and (a:GetPivot().Position - self.c.pos).Magnitude < r + 6 then table.insert(L, a) end end; return L
end
-- bote: sai da lama (ou da tocaia) de uma vez. Nao e o poder Emboscada: so o primeiro golpe mais forte
function M:bote(a)
	local forte = self:aparecer(); self:atacar(a); local c = self.c; self.m:SetAttribute("EmAtaque", "Bote"); local r = raizDe(a); c.olha = r.Position
	local d = ((r.Position - c.pos) * XZ); if d.Magnitude > 1 then c.vel = math.min(24, d.Magnitude * 1.6) end; c:ir(r.Position, C.correr)
	local dur = c:agir("Emergir", { tAo = 0.52, mistura = 0.08, ao = function()
		self.m:SetAttribute("EmAtaque", nil); if not (vivo(self.m) and vivo(a) and raizDe(a)) then return end; local q = raizDe(a).Position; local b = c:boca(); if ((ponto(a, b) - b) * XZ).Magnitude < C.alcBoca + 2 + raioDe(a) and math.abs(q.Y - b.Y) < 8 then self:golpeDeTocaia(a, C.mordida * (forte and 1 or C.fatorBote), b, forte) end
	end }); self.tGolpe = os.clock() + dur + 0.1
end
local E = {}; M.E = E
function E.pausa(s)
	s.c:parar(); s.c.calmo = s.t < 1 and "Repouso" or s.c.calmo; if s.c.calmo == "Repouso" and s.t > 2.5 and rng:NextNumber() < 0.05 then s.c.calmo = "Olhar" end
	if s.t > s.ate then s.c.calmo = "Repouso"; if s.mae then s:estado("guarda", rng:NextNumber(20, 45)) else s:patrulhar() end end
end
function E.descanso(s) s.c:parar(); if s.t > s.ate then s:postura(nil); s:estado("pausa", 2.6) end end
function E.emboscada(s)                                                      -- enterrado na lama, imovel
	s.c:parar(); local a = s.visto; if a and s:pode(a) then local r = raizDe(a); local d = ((r.Position - s.c.pos) * XZ); if d.Magnitude < 40 then s.c.olha = nil; if d.Magnitude < C.bote + 11 * math.max(0, d.Unit:Dot(s.c:frente())) then s:bote(a); return end; s.ate = math.max(s.ate, s.t + 6) end end
	if s.t > s.ate then s:postura(nil); s:estado("pausa", 1.8) end
end
function E.patrulha(s)
	local d = s:seguir(C.andar)
	if d < 5 then if s.tipoDest == "lama" then s:estado("emboscada", rng:NextNumber(35, 80)); s:postura("Emboscado") elseif s.tipoDest == "descanso" and rng:NextNumber() < 0.7 then s:estado("descanso", rng:NextNumber(25, 60)); s:postura("Deitado") else s:estado("pausa", rng:NextNumber(3, 7)) end
	elseif s.t > s.ate or s.c.preso > 2.5 then s.c.preso = 0; s:estado("pausa", rng:NextNumber(1, 3)) end
end
function E.espreita(s)                                                       -- segue em silencio quem esta de costas
	local a = s.alvo; if not (a and s:pode(a)) then s:estado("pausa", 2); return end; local r = raizDe(a); local v = (s.c.pos - r.Position) * XZ; local d = v.Magnitude
	local olhando = d > 1 and (r.CFrame.LookVector * XZ).Magnitude > 0.05 and (r.CFrame.LookVector * XZ).Unit:Dot(v.Unit) > 0.45
	if d < C.bote + 4 then s:bote(a) return end
	if d > C.ve + 16 or not s:dentro(r.Position, C.folgaTerritorio) then s:estado("pausa", 3) return end
	if not s.some and d > 24 and d < 62 and s.t > 0.8 and s:pronto("emboscada") then s:sumir() end      -- some e vai chegando: so os rastros no chao entregam
	if olhando and d < C.avisa + 6 and not s.some then s:estado("avisa", 6) return end
	if s.some and d < 30 and olhando then local n = v.Unit; local lado = s.ladoRod or 1; s.c:ir(r.Position + CFrame.Angles(0, 0.8 * lado, 0):VectorToWorldSpace(n) * 24, 9); if s.t > 16 then s:atacar(a) end return end      -- invisivel e a pessoa de frente: da a volta para chegar pelas costas
	s.c:ir(r.Position, d > 34 and 10.4 or s.some and 8 or 5.2, d <= 34 and not s.some and "espreita" or nil); if s.t > (s.some and 18 or 12) then s:atacar(a) end
end
function E.avisa(s)                                                          -- para, encara, abre a boca e mostra o corpo
	local a = s.alvo; if not (a and s:pode(a)) then s:estado("pausa", 2); return end; local r = raizDe(a); local d = ((r.Position - s.c.pos) * XZ).Magnitude; s.c:parar(r.Position); s:postura(nil)
	if not s.sub and s.c:livre() and s.t > 0.35 then s.sub = "fez"; s.dAviso = d; s.c:agir("Ameaca", { trava = true, tAo = 0.4, ao = function() s.m:SetAttribute("Rugiu", agora()) end }); if s.c.acao then s.c.acao.vira = true end end
	if d < 21 and s:pronto("olhar") and a:FindFirstChildOfClass("Humanoid") and not Ef.imune(a) and encara(a, s.c:boca()) and (s.c:livre() or s.c.acao.nome == "Ameaca" and s.t > 0.9) and ((r.Position - s.c.pos) * XZ).Unit:Dot(s.c:frente()) > 0.85 then s:atacar(a); s:olharDePedra(a) return end      -- quem encara o Basilisco de perto vira pedra
	if d < 20 or (s.sub and s.t > 2.6 and d < (s.dAviso or d) - 5) then s:atacar(a) return end
	if s.t > (s.mae and 3 or 4.6) then if d < C.avisa then s:atacar(a) elseif s.mae then s:estado("guarda", 25) elseif d > C.ve then s:estado("pausa", 3) else s:estado("espreita") end end
end
function E.guarda(s)                                                         -- a mae: do posto ao lado do ninho, as vezes deita, as vezes da a volta
	local p = s.op.posto; local d = ((p - s.c.pos) * XZ).Magnitude; if d > 5 then s:postura(nil); local ol = ((s.op.postoOlha - p) * XZ).Unit; local e = (s.c.pos - p) * XZ; local at = e:Dot(ol); if at < -5 and (e - ol * at).Magnitude < 5 then s.entra = true end; local q = s.entra and p or p - ol * 14; if s.destino ~= q or not s.rota then s:rumar(q) end      -- entra no posto por tras, ao longo da beira: de frente a cabeca trava na coroa do ninho
		if s:seguir(C.andar) < 6 then s.entra = true end; if s.c.preso > 3 then s.c.preso = 0; s:estado("pausa", 2) end; return end
	s.entra = nil; local z = s.visto; z = z and s:pode(z) and raizDe(z).Position; if z and s.c.postura then s:postura(nil) end; s.c:parar(z or s.c.postura == nil and s.op.postoOlha or nil); if s.t > 9 and not z and not s.c.postura and s.t < s.ate - 8 then s:postura("Deitado") end; if s.t > s.ate then s:postura(nil); s:estado("pausa", rng:NextNumber(3, 6)) end
end
function E.volta(s)
	if s.rota0 ~= s.casa then s.rota0 = s.casa; if s.longeCasa then s.rota = { s.casa }; s.destino = s.casa else s:rumar(s.casa) end end; s.c.nada = s.longeCasa; local d = s:seguir(((s.casa - s.c.pos) * XZ).Magnitude > 60 and (s.c.nadando and 16 or 20) or C.andar); if d < 7 or s.t > s.ate or s.c.preso > 4 then s.c.preso = 0; if d >= 7 and s.longeCasa and s.ate < 200 then s.ate = s.t + 40; s.c.lado = -s.c.lado; return end; s.longeCasa = nil; s.c.nada = nil; if s.mae then s:estado("guarda", 25) else s:estado("pausa", 2) end end
end
function E.recua(s)                                                          -- 29/12: ferido, afasta-se para se recuperar; seguido, vira e luta
	local a, c = s.alvo, s.c; if not c:livre() and c.acao.trava then s.t = 0 return end; if not (a and s:pode(a)) or s.t > 22 then s:voltar() return end
	local v = (c.pos - raizDe(a).Position) * XZ; local d = v.Magnitude; if s.t > 3 and d < 20 then s:atacar(a) return end; if d > 85 then s:voltar() return end
	if c.preso > 1.2 then c.preso = 0; s.gRec = s.gRec > 0 and -1.1 or 1.1 end; v = d > 0.5 and v.Unit or c:frente(); c:ir(c.pos + CFrame.Angles(0, s.gRec or 0, 0):VectorToWorldSpace(v) * 30, 20)
end
function E.luta(s, dt)
	local a, c = s.alvo, s.c; local t = os.clock()
	if s.anel then                                                               -- enrolado: so gira de frente para quem ataca e devolve o golpe
		local r = a and vivo(a) and raizDe(a); c:parar(r and r.Position); s.m:SetAttribute("UltimoCombate", agora()); if t > s.tContra then s:contragolpe() end
		if t > s.anel then s:largarPoder(); s.sub = "vai"; s.golpes = rng:NextInteger(C.golpes[1], C.golpes[2]); s.tGolpe = t + 0.6; s.perto, s.tPerto = 1e9, t end return
	end
	local caca = s:cacando(); c.nada = true; if c.nadando and not s.comp then s.nadou = true end; c.caca = caca or nil; if not s.comp then c.giro = caca and 1.8 or nil end; if caca and s.alvo ~= s.ladrao and s:pode(s.ladrao) then s.alvo = s.ladrao; a = s.alvo end
	if t > (s.tTroca or 0) and not caca then s.tTroca = t + 0.8; local b = s.ultBateu; if b and b ~= a and t - s.ultDano < 2 and s:pode(b) and raizDe(b) and (raizDe(b).Position - c.pos).Magnitude < 26 and rng:NextNumber() < 0.45 then s.alvo = b; a = b end end
	if not (a and s:pode(a)) then local prox = s:procurar(); if prox and (s.raiva[prox] or s.mae) then s.alvo = prox; return end; s:voltar() return end
	local r = raizDe(a); local v = (r.Position - c.pos) * XZ; local d = v.Magnitude; local lim = s.mae and C.ninho.guarda + 62 or C.folgaTerritorio; local longe = s.mae and ((r.Position - s.op.ninho.PrimaryPart.Position) * XZ).Magnitude > (caca and C.ninho.salvo + 6 or lim) or not s.mae and not s:dentro(r.Position, lim)
	if not s.mae and not caca and not s.comp and not s.some and s.m:GetAttribute("Vida") < s.m:GetAttribute("VidaMax") * 0.25 and t > (s.tRecuo or 0) then s.tRecuo = t + 90; s:estado("recua"); s.alvo = a; s.gRec = 0 return end      -- 29/12: muito ferido, afasta-se
	if longe or c.boia and not c.nada then s:voltar() return end; if enxerga(s, a) then s.sumiu = 0 else s.sumiu += dt; if s.sumiu > (caca and C.roubo.perde or C.perde) then s:voltar() return end end
	local ok, fundo = Corpo.livreEm(r.Position); if ok == false and fundo and not c.nada then s.naAgua = (s.naAgua or 0) + dt; if s.naAgua > 5 and d > 16 then s.naAgua = 0; s:voltar() return end else s.naAgua = 0 end      -- foi para a agua funda: ela e do crocodilo
	s.m:SetAttribute("UltimoCombate", agora()); local b = c:boca(); local db = ((ponto(a, b) - b) * XZ).Magnitude - raioDe(a); local f = v.Magnitude > 0.5 and v.Unit:Dot(c:frente()) or 1
	if s.aberto and t < s.aberto then c:parar(r.Position) return end
	local pedra = a:GetAttribute("Petrificado"); if pedra then s.tGolpe = math.max(s.tGolpe, t + pedra - agora() + 0.15); s.sub = "vai"; s.tPerto = t end      -- a pessoa virou pedra: chega perto e morde quando a pedra solta (o golpe que quebra a pedra nao fere)
	if caca and not s.some and c:livre() and db > 9 and t >= s.rec.emboscada and not pedra then s:sumir() end      -- some e corre atras do ovo
	if caca and db > 7 then                                                      -- corta a frente do ladrao: mira onde ele vai estar
		s.tPerto = t; if s.some and t > s.some then s:aparecer() end; local va = r.AssemblyLinearVelocity * XZ; local vm = c.nadando and C.roubo.nadar or C.roubo.correr; local q = r.Position + va * math.min(C.roubo.corta, db / vm)
		if s.sub == "rodeia" or s.sub == "abre" then s.sub = "vai" end; c:ir(q, vm); if c.preso > 6 then c.preso = 0 end; return
	end
	if s.some then                                                              -- invisivel no meio da briga: da a volta e chega pelas costas
		s.tPerto = t; if t > s.some then s:aparecer(); s.sub = "vai"; s.tGolpe = t + 0.4 else
			local rapido = caca and (c.nadando and C.roubo.nadar or C.roubo.correr) or C.emboscada.vel; local costas = (r.CFrame.LookVector * XZ).Magnitude > 0.05 and (r.CFrame.LookVector * XZ).Unit or V(0, 0, 1); local n = v.Magnitude > 0.5 and -v.Unit or c:frente(); local atras = n:Dot(costas) < 0.2      -- n = da pessoa para ele
			if atras or caca or s.some - t < 3.5 then if db < 2.8 + c.vel * 0.12 and f > 0.5 and c:livre() then s:morder(false); s.sub = "vai"; return end; c:ir(r.Position, rapido)
			else local g = math.sign((costas:Cross(n)).Y); c:ir(r.Position + CFrame.Angles(0, 1.0 * (g == 0 and 1 or g), 0):VectorToWorldSpace(n) * 19, C.emboscada.vel) end; return
		end
	end
	if c:livre() and not pedra then
		while s.golpesLev[1] and t - s.golpesLev[1] > 4 do table.remove(s.golpesLev, 1) end
		if s:pronto("espiral") and d < 15 and (#s.golpesLev >= 4 or #s.golpesLev >= 2 and #s:emVolta(16) >= 2) then s:espiralar() return end
		if s:pronto("olhar") and t - s.tLuta > 2.5 and d > 8 and db < C.olhar.alcance - 3 and f > 0.86 and a:FindFirstChildOfClass("Humanoid") and not Ef.imune(a) and encara(a, b) and s.sumiu == 0 and not (caca and (r.AssemblyLinearVelocity * XZ).Magnitude > 6) then s:olharDePedra(a) return end
	end
	if s.sub == "rodeia" then                                                -- folego: anda em volta, de olho nele
		s.tPerto = t; if t > s.tRod then s.sub = "vai"; s.golpes = rng:NextInteger(C.golpes[1], C.golpes[2]) else local n = v.Magnitude > 0.5 and v.Unit or c:frente(); c:ir(r.Position + CFrame.Angles(0, 0.95 * s.ladoRod, 0):VectorToWorldSpace(-n) * 17, C.andar * 1.55); return end
	elseif s.sub == "abre" then                                              -- a pessoa colou no flanco: passa adiante, ganha espaco e vira de frente
		s.tPerto = t; if t > s.tRod or d > 21 then s.sub = "vai" else c:ir(s.saida, 17); return end
	end
	s.flanco = d < 11 and f < 0.45 and (s.flanco or 0) + dt or 0
	if c:livre() and t > s.tGolpe then
		if s.flanco > 0.9 and (f > 0.3 or s.varreu) then s.varreu = nil; s.flanco = 0; s.sub = "abre"; s.tRod = t + 2.2; local dr = c:frente(); s.saida = c:lugar(26, (r.Position - c.pos):Dot(V(-dr.Z, 0, dr.X)) < 0 and 9 or -9); return end
		if f < 0.3 and d < 17 and t > (s.tVarre or 0) and v:Dot(c:frente()) < 3.5 and ((r.Position - c:lugar(-7)) * XZ).Magnitude < 13.5 + raioDe(a) then s.tVarre = t + 2.6; s.varreu = true; s.tPerto = t; local dr = c:frente(); s:varrer((r.Position - c.pos):Dot(V(-dr.Z, 0, dr.X)) < 0 and "E" or "D"); return end
		if db < 2.6 + c.vel * 0.16 and f > 0.5 then s:morder(c.vel < 4 and db < 1.5); if s.golpes <= 0 then if s:pronto("emboscada") and rng:NextNumber() < 0.7 then task.delay(0.75, function() if s.est == "luta" and vivo(s.m) and not s.anel then s:sumir() end end) end; s.sub = "rodeia"; s.perto, s.tPerto = 1e9, t; s.tRod = t + 1 + entre(C.folego); s.ladoRod = rng:NextNumber() < 0.5 and 1 or -1; if caca then s.sub = "vai"; s.golpes = rng:NextInteger(C.golpes[1], C.golpes[2]) end end; return end
	end
	if db < s.perto - 2 or db < 6 then s.perto, s.tPerto = db, t elseif t - s.tPerto > (caca and 30 or 7) and d < C.ve then s:voltar() return end      -- 7 s sem chegar mais perto: a presa esta num lugar que ele nao alcanca
	if db < 1.8 and f > 0.3 then c:parar(r.Position) else c:ir(r.Position, math.min(c.nadando and C.roubo.nadar or caca and C.roubo.correr or C.correr, math.sqrt(56 * math.max(0, db - 1.6)) + (caca and 9 or 4))) end      -- para com o focinho encostando, sem entrar na pessoa
	if c.preso > 5 then c.preso = 0; if not caca then s:voltar() end end
end
function E.morto() end

function M:pedra() local p = self.m:GetAttribute("Petrificado"); if not p then return false end; if agora() > p then self.m:SetAttribute("Petrificado", nil) return false end; self.c:parar(); self.c.vel = 0; return true end      -- virou pedra: nao se mexe
function M:pensar(dt)                                                        -- chamado ~10x por s
	self.t += dt; local e = self.est; if e == "morto" or self:pedra() then return end
	if self.energia < C.energia then self.energia = math.min(C.energia, self.energia + C.energiaSeg * dt); self.m:SetAttribute("Energia", math.floor(self.energia)) end
	if self.some and os.clock() > self.some and e ~= "luta" then self:aparecer() end
	if os.clock() > (self.tLama or 0) then self.tLama = os.clock() + 0.6; self.c.fatorVel = Corpo.lama(self.c.pos) and C.camuflagem or 1 end
	local t = os.clock(); for a, ate in pairs(self.raiva) do if t > ate or not a.Parent then self.raiva[a] = nil end end
	if t - self.ultDano > C.regenEspera and e ~= "luta" then local v, m = self.m:GetAttribute("Vida"), self.m:GetAttribute("VidaMax"); if v < m then v = math.min(m, v + m * C.regen * dt); self.m:SetAttribute("Vida", v); if v >= m then self.bateu = {} end end end
	if e ~= "luta" and e ~= "recua" and t > (self.tVe or 0) then
		self.tVe = t + 0.35
		if self.mae and (e ~= "volta" or self.t > 4) then local a, d = self:perigoNinho(); if a then if d < C.ninho.ataca or self.raiva[a] then self:atacar(a); return elseif e ~= "avisa" and t > (self.tAvisou or 0) then self.tAvisou = t + 9; self.alvo = a; self:postura(nil); self:estado("avisa", 6) end end end
		if e ~= "volta" or self.t > 6 then
			local a, d = self:procurar(); self.visto = a
			if a and not self.mae and e ~= "avisa" and e ~= "espreita" and e ~= "emboscada" then
				if self.raiva[a] or d < 17 then self:postura(nil); self:atacar(a) else self.alvo = a; self:postura(nil); self:estado("espreita") end
			elseif a and self.mae and self.raiva[a] then self:atacar(a) end
		end
	end
	E[self.est](self, dt)
end
function M:alarme(a) if vivo(self.m) then self.raiva[a] = os.clock() + 60; if self.est ~= "luta" or self.alvo ~= a then self:postura(nil); self:atacar(a) end end end      -- mexeram no ninho
function M:roubado(a) if vivo(self.m) then self:alarme(a); self.raiva[a] = os.clock() + C.roubo.dura; self.roubo = os.clock() + C.roubo.dura; self.ladrao = a; self.rec.emboscada = 0; if self.anel then self:largarPoder() end end end      -- levaram o ovo: caca ate recuperar
function M:recuperou() self.roubo = nil; self.ladrao = nil; if vivo(self.m) and self.est == "luta" then self:voltar() end end
return M
