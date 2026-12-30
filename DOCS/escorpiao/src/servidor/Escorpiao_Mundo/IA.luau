-- Escorpiao_Mundo/IA (27/12): a vida de cada escorpiao. Ele mora sozinho: enterra-se na areia e espera; quem passa perto leva o bote. A noite anda, limpa as pincas, troca de lugar.
-- Alguem por perto: vira de frente, abre as pincas, levanta a cauda e chia; quem insiste leva o ataque. Luta encarando sempre: anda de lado em volta, pinca, pinca, ferrao; de perto prende
-- com as duas pincas e aperta; na areia, enterra-se e sobe estourando. Os novos se escondem. Regra 19: da mesma especie nao brigam. O Territorio diz onde ir e junta mae e macho no ninho.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local SS = game:GetService("ServerStorage"); local RS = game:GetService("ReplicatedStorage")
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
local rVe = RaycastParams.new(); rVe.FilterType = Enum.RaycastFilterType.Exclude; rVe.IgnoreWater = true; rVe.RespectCanCollide = true
local function enxerga(s, a) local r = raizDe(a); local f = { s.m, a }; for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(f, x) end end; rVe.FilterDescendantsInstances = f; local de = s.c:boca() + V(0, 2 * s.c.k, 0); local h = workspace:Raycast(de, r.Position + V(0, 0.6, 0) - de, rVe); return h == nil or h.Instance.Transparency > 0.6 end
local function desviou(a) local e = a:GetAttribute("EsquivaAte"); return e ~= nil and e > agora() end
local function velDe(a) local r = raizDe(a); return r and r.AssemblyLinearVelocity * XZ or V() end
local function empurra(a, v) local p = Players:GetPlayerFromCharacter(a); local e = p and RS:FindFirstChild("EscorpiaoJogador"); if e then e:FireClient(p, "empurra", v) end end      -- so a tela da pessoa move o proprio corpo
local function caca(a) return CS:HasTag(a, "Presa") and not a:GetAttribute("Miudo") or C.miudas[a:GetAttribute("FaunaId") or ""] == true end      -- bicho que ele come
local function outra(a) return not dono(a) and a:GetAttribute("Especie") ~= nil and a:GetAttribute("Especie") ~= C.especie and not a:GetAttribute("Fauna") and not CS:HasTag(a, "Presa") and not CS:HasTag(a, "FaunaAnimal") end      -- selvagem grande de outra especie (regra 19)
M.util = { caca = caca, outra = outra, agora = agora, dono = dono, raizDe = raizDe, vivo = vivo, segura = segura, raioDe = raioDe, ponto = ponto, enxerga = enxerga, entre = entre, desviou = desviou }

-- op: H (territorio) ou nil, papel, k, vida, dano, res, mods, aoMorrer
function M.novo(m, op)
	local s = setmetatable({ m = m, c = Corpo.novo(m, op.mods), op = op, H = op.H, papel = op.papel, est = "vida", t = 0, raiva = {}, ultDano = -99, bateu = {}, tGolpe = 0, seguidos = 0, nSeg = 0 }, M); s.c:tamanho(op.k); s.dano, s.res = op.dano, op.res; s.fRec = 1; s.eMax, s.eSeg = C.energia, C.energiaSeg
	for k, v in pairs({ Criatura = true, Especie = C.especie, NomeExibicao = C.nome, VidaMax = op.vida, Vida = op.vida, DonoUserId = 0, Porte = op.k >= 0.8 and "grande" or "medio", Escala = op.k, CorpoRaio = 7 * op.k, Selvagem = true, Energia = s.eMax }) do m:SetAttribute(k, v) end
	local f = m:FindFirstChild("ReceberDano") or Instance.new("BindableFunction"); f.Name = "ReceberDano"; f.OnInvoke = function(v, el, fonte) return s:receber(v, el, fonte) end; f.Parent = m
	s.c.calmo = "Repouso"; s.rec = { ferrao = 0, pincas = 0, cava = 0 }; s.energia = s.eMax; return s
end
function M:estado(e, dur) if self.est ~= e then self.c.roda = nil; self:largarPoder(); self.m:SetAttribute("Estado", e == "morto" and "Morto" or e) end; self.est = e; self.t = 0; self.ate = dur or 1e9; self.sub = nil end
function M:postura(p)                                                        -- "Agachado" (barriga no chao) ou nil (em pe). Enterrado e com enterrar/emergir
	local c = self.c; if c.postura == p or c.enterrado then return end
	if p then c.postura = p; c:parar(); c:agir("Agachar", { trava = true, mistura = 0.3, solta = 0.1 }); c:locomover(p, 1, 0.5)
	elseif c.postura == "Agachado" then c.postura = nil; if vivo(self.m) then c:agir("Levantar", { trava = true, mistura = 0.25, solta = 0.15, vel = self.est == "vida" and 1.1 or 2 }) end end
	self.m:SetAttribute("Postura", c.postura)
end
function M:longe(p) return ((p - self.c.pos) * XZ).Magnitude end

-- ------------------------------------------------------------------ quem ele pode atacar
function M:pode(a)
	if a == self.m or not vivo(a) then return false end; local r = raizDe(a); if not r then return false end
	if Players:GetPlayerFromCharacter(a) then return not segura(r.Position) and not (a:GetAttribute("Protegido")) end
	if not a:FindFirstChild("ReceberDano") or a:GetAttribute("Enterrado") then return false end
	return not (a:GetAttribute("Especie") == C.especie and (not dono(a) or not self.raiva[a])) and not segura(r.Position)
end
function M:emVolta(r, todos)
	local L = {}; for _, q in ipairs(Players:GetPlayers()) do if q.Character and self:pode(q.Character) and self:longe(raizDe(q.Character).Position) < r then table.insert(L, q.Character) end end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and (todos and not a:GetAttribute("Fauna") or a == self.alvo or a == self.presa or self.raiva[a]) and (a:GetPivot().Position - self.c.pos).Magnitude < r + 6 and self:pode(a) then table.insert(L, a) end end; return L
end
function M:comRaiva() local mel, md; for a in pairs(self.raiva) do if self:pode(a) then local d = self:longe(raizDe(a).Position); if d < 90 and (not md or d < md) then mel, md = a, d end end end; return mel end

-- ------------------------------------------------------------------ ferir e apanhar
function M:ferir(a, dano, origem, op)                                         -- op: fura (parte da defesa que ignora), livre (nao passa pelo bloqueio: ja esta preso)
	if not self:pode(a) then return "nada" end; op = op or {}; dano *= self.dano; if a == self.presa and not dono(self.m) and a:GetAttribute("Miudo") then dano *= C.miudaDano end; local h = a:FindFirstChildOfClass("Humanoid"); self.m:SetAttribute("UltimoCombate", agora()); if dano <= 0 then return "nada" end
	if h then
		local plr = Players:GetPlayerFromCharacter(a); local g = plr and SS:FindFirstChild("Armas_Guarda"); local res
		if g and not op.livre then local ok, d, r = pcall(g.Invoke, g, plr, dano, origem, self.m); if ok and type(d) == "number" then if op.fura and r == "bloqueou" then d += (dano - d) * op.fura end; dano, res = d, r end end
		if res == "perfeito" then self.aberto = os.clock() + 1.6; if vivo(self.m) then self.c:agir("ReacaoGolpe", { mistura = 0.08 }) end end
		if dano > 0 then h:TakeDamage(dano); self:calor(a) end
		if plr then for _, n in ipairs({ "Lobo_DonoAtacado", "Dragao_DonoAtacado", "Crocodilo_DonoAtacado", "Basilisco_DonoAtacado", "Bufalo_DonoAtacado", "Leao_DonoAtacado", "Escorpiao_DonoAtacado" }) do local ev = SS:FindFirstChild(n); if ev and ev:IsA("BindableEvent") then ev:Fire(plr, self.m) end end end
		return res or "acertou"
	end
	local f = a:FindFirstChild("ReceberDano"); if not f then return "nada" end; if op.fura then dano /= 1 - op.fura * math.clamp(a:GetAttribute("Resistencia") or 0.12, 0, 0.6) end; local ok, v = pcall(f.Invoke, f, dano * C.contraAnimal, "fisico", self.m); local foi = ok and type(v) == "number" and v > 0; if foi then self:calor(a) end; return foi and "acertou" or "nada"
end
function M:calor(a) if rng:NextNumber() < C.quente.chance and Ef.quente(self.c.pos) then Ef.queimar(a, C.golpe * self.dano * C.quente.dano, C.quente.seg, self.m, C.contraAnimal) end end      -- Carapaca do Deserto: pincas e ferrao quentes de sol
function M:receber(v, el, fonte)
	if type(v) ~= "number" or v ~= v or v <= 0 or not vivo(self.m) then return 0, "invalido" end; if self.m:GetAttribute("Petrificado") then self.m:SetAttribute("Petrificado", nil); return 0, "pedra" end
	if self.c.enterrado and self.intocavel then return 0, "enterrado" end
	if fonte and typeof(fonte) == "Instance" and fonte:IsA("Model") then
		if fonte:GetAttribute("Especie") == C.especie and not dono(fonte) and not dono(self.m) then return 0, "mesma especie" end
		if Players:GetPlayerFromCharacter(fonte) then v *= C.arma end          -- as armas ja vem multiplicadas pela vida do animal: aqui volta ao numero de golpes desejado
		if (el == nil or el == "fisico") and (fonte:GetAttribute("NaNuvemAte") or 0) > agora() and rng:NextNumber() < C.cava.nuvem.erra then self.m:SetAttribute("ErrouNuvem", agora()); return 0, "errou" end      -- dentro da Nuvem de Areia: 1 em 5 golpes passa ao lado
	else fonte = nil end
	do local red = self.res; if el == nil or el == "fisico" then red += C.carapaca end; v *= 1 - math.min(red, C.tetoReducao) end
	local vida = math.max(0, self.m:GetAttribute("Vida") - v); self.m:SetAttribute("Vida", vida); self.m:SetAttribute("UltimoDano", agora()); self.m:SetAttribute("UltimoCombate", agora()); self.ultDano = os.clock()
	if fonte then self.bateu[fonte] = (self.bateu[fonte] or 0) + v; self.raiva[fonte] = os.clock() + 40; self.ultBateu = fonte end
	if vida <= 0 then self:morrer(); if self.H and fonte then self.H:ferido(self, fonte) end return v, "morreu" end
	if self.H then self.H:ferido(self, fonte) elseif self.est ~= "luta" and self.est ~= "segura" and self.est ~= "cava" and fonte and self:pode(fonte) then self:atacar(fonte) end
	if self.c:livre() and not self.c.postura and os.clock() > (self.tReac or 0) and v > 6 then self.tReac = os.clock() + 1.8; self.c:agir(math.abs(self.c.vel) + math.abs(self.c.lat or 0) > 1 and "ReacaoGolpeMov" or "ReacaoGolpe", { mistura = 0.1 }) end
	return v, "acertou"
end
function M:morrer()
	local m = self.m; self.c:largarCauda(); self:soltar("morreu"); if self.c.enterrado then self:naSuperficie() end; self:largarPoder(); self.c.dest = nil; self:estado("morto"); m:SetAttribute("Incapacitado", true); m:SetAttribute("EmAtaque", nil); m:SetAttribute("Postura", nil); self.c.postura = "Morte"; self.c.morto = true; self.c:parar(); self.c:locomover("Morto", 1, 0.5); self.c:agir("Morte", { mistura = 0.2 })      -- Morto = a ultima pose, em laco, por baixo
	local quem, mais = nil, 0; for a, d in pairs(self.bateu) do local p = Players:GetPlayerFromCharacter(a) or (a.Parent and dono(a) and Players:GetPlayerByUserId(dono(a))); if p and d > mais then quem, mais = p, d end end
	if self.op.aoMorrer then self.op.aoMorrer(self, quem) end
end

-- ------------------------------------------------------------------ poderes
function M:pronto(n) return os.clock() >= self.rec[n] and self.energia >= C[n].gasto and vivo(self.m) end
function M:gasta(n) self.rec[n] = os.clock() + C[n].recarga * self.fRec; self.energia -= C[n].gasto; self.m:SetAttribute("Energia", math.floor(self.energia)) end
function M:largarPoder() self.m:SetAttribute("Preparando", nil); if self.H then self.H:solta(self) end; if self.m:GetAttribute("EmAtaque") then self.m:SetAttribute("EmAtaque", nil) end; self.c.giro = nil end
local function naFrente(self, a, alc, meia, o)                                -- 'a' esta dentro da faixa a frente?
	local c = self.c; local k, f = c.k, c:frente(); local lt = V(-f.Z, 0, f.X); local q = ponto(a, o); local rr = raioDe(a); local v = (q - c.pos) * XZ; local fr, alto = v:Dot(f), q.Y - c.pos.Y
	return fr > 3 * k and fr < alc * k + rr and math.abs(v:Dot(lt)) < meia * k + rr and alto < 9 * k + rr and alto > -6 and not desviou(a), fr - rr
end
function M:golpear(parado)                                                   -- uma pinca, depois a outra
	local c = self.c; self.seguidos += 1; local nome = self.seguidos % 2 == 0 and (parado and "PincaD" or "PincaMov") or (parado and "PincaE" or "PincaMovE"); local G = C.golpes[nome]; self.m:SetAttribute("EmAtaque", "Pinca"); self.m:SetAttribute("Golpe", nome); if parado and self.alvo and raizDe(self.alvo) then c.olha = raizDe(self.alvo).Position end
	local dur = c:agir(nome, { trava = parado, vira = true, vel = parado and 1.25 or 1.15, mistura = 0.08, solta = 0.12, tAo = G[1], ao = function()
		if self.m:GetAttribute("EmAtaque") == "Pinca" then self.m:SetAttribute("EmAtaque", nil) end; if not vivo(self.m) then return end; local o = c:lugar(12) + V(0, 2 * c.k, 0); local fez
		for _, a in ipairs(self:emVolta(26 * c.k + 5, self.carona ~= nil)) do if naFrente(self, a, G[2], G[3], o) and self:ferir(a, C.golpe, o) ~= "nada" then fez = true end end
		if fez then self.m:SetAttribute("Acertou", agora()) end
	end }); self.tGolpe = os.clock() + dur * 0.92 + entre(C.intervalo); return dur
end
local rDardo = RaycastParams.new(); rDardo.FilterType = Enum.RaycastFilterType.Exclude; rDardo.RespectCanCollide = true; rDardo.IgnoreWater = true
-- Ferrao Perfurante: a cauda bate a frente. De perto e o proprio ferrao que entra; ate 14 studs adiante das pincas, um jato fino de peconha sai da ponta e persegue o alvo (180 graus/s, para na 1a criatura)
function M:ferroar(mov, a, dir)
	local c, F = self.c, C.ferrao; self:gasta("ferrao"); if self:cacando() then self.rec.ferrao = os.clock() + C.roubo.ferrao end; if not mov or c:livre() then self.m:SetAttribute("EmAtaque", "FerraoPerfurante") end; self.m:SetAttribute("Ferroando", agora()); if not mov then c.giro = 1.7 end; if a and not mov then c.olha = raizDe(a).Position end; local vel = mov and 1.1 or 1.15
	local function pegou(x, o) self.m:SetAttribute("FerraoEm", (ponto(x, o) + (o - ponto(x, o)).Unit * raioDe(x) * 0.7)); if self:ferir(x, C.golpe * F.fator, o, { fura = F.fura }) == "acertou" and vivo(x) then Ef.peconha(x, self.m, F.pilhas) end; self.m:SetAttribute("Ferroou", agora()) end
	local function vai(n, op) if mov then return c:agirCauda(n, op) end return c:agir(n, op) end; vai(mov and "FerraoMov" or "Ferrao", { trava = not mov, vira = true, mistura = 0.1, vel = vel, solta = 0.15, tAo = mov and F.bateMov or F.bate, ao = function()
		if not mov then c.giro = nil end; if self.m:GetAttribute("EmAtaque") == "FerraoPerfurante" then self.m:SetAttribute("EmAtaque", nil) end; if not vivo(self.m) or c.enterrado then return end; local k, f = c.k, c:frente(); local mel, md
		if not mov then local o = c:lugar(13) + V(0, 4 * k, 0); for _, x in ipairs(self:emVolta(26 * k + 5, true)) do local ok, d = naFrente(self, x, 17.6, 2.6, o); if ok and d < (md or 1e9) then mel, md = x, d end end; if mel then self.m:SetAttribute("FerraoDardo", nil); return pegou(mel, o) end end
		local o = c.pos + f * (mov and 5.5 or 12) * k + V(0, (mov and 8 or 4.6) * k, 0); local d = f; if a and vivo(a) then d = (raizDe(a).Position - o) * XZ elseif dir then d = dir * XZ end; d = d.Magnitude > 0.1 and d.Unit or f; local g = math.clamp(math.atan2(f:Cross(d).Y, f:Dot(d)), -0.9, 0.9); d = CFrame.Angles(0, g, 0):VectorToWorldSpace(f)
		local alc = 15.8 * k + F.alcance - (mov and 5.5 or 12) * k; local alvoY = a and vivo(a) and raizDe(a).Position.Y or c.pos.Y + 2.5; self.m:SetAttribute("FerraoDe", o); self.m:SetAttribute("FerraoDir", d); self.m:SetAttribute("FerraoAlc", alc); local v = self.m:FindFirstChild("FerraoAlvo") or Instance.new("ObjectValue"); v.Name = "FerraoAlvo"; v.Value = a and raizDe(a) or nil; v.Parent = self.m; self.m:SetAttribute("FerraoDardo", agora())
		local L = { self.m }; for _, x in ipairs(CS:GetTagged("ArmasCriatura")) do table.insert(L, x) end; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(L, q.Character) end end; rDardo.FilterDescendantsInstances = L
		task.spawn(function()
			local p, x = o, 0; local quem = self:emVolta(alc + 24 * k, true)
			while x < alc and vivo(self.m) do
				local dt = task.wait(); if a and vivo(a) then local q = (raizDe(a).Position - p) * XZ; if q.Magnitude > 0.5 then local h = math.atan2(d:Cross(q.Unit).Y, d:Dot(q.Unit)); d = CFrame.Angles(0, math.clamp(h, -math.rad(F.giro) * dt, math.rad(F.giro) * dt), 0):VectorToWorldSpace(d) end; alvoY = raizDe(a).Position.Y end
				local passo = math.min(F.vel * dt, alc - x); x += passo; local y = p.Y + (alvoY - p.Y) * math.min(1, passo / math.max(2, (alc - x) * 0.6)); local n = V(p.X + d.X * passo, y, p.Z + d.Z * passo); if workspace:Raycast(p, n - p, rDardo) then return end; local meio = (p + n) / 2
				for _, w in ipairs(quem) do if vivo(w) and not desviou(w) then local q = ponto(w, meio); if ((q - meio) * XZ).Magnitude < raioDe(w) + 1.2 + passo / 2 and math.abs(q.Y - meio.Y) < raioDe(w) + 3.4 and self:pode(w) then pegou(w, meio) return end end end; p = n
			end
		end)
	end, fim = function() if not mov then c.giro = nil end; if self.m:GetAttribute("EmAtaque") == "FerraoPerfurante" then self.m:SetAttribute("EmAtaque", nil) end end }); if not mov then self.tGolpe = os.clock() + 1.15 end
end

-- ------------------------------------------------------------------ Pincas Esmagadoras: agarra e aperta por 3 s (0,4 / 0,7 / 1,0 e o ultimo de 1,3). So bloqueio perfeito ou dash livram
local function classe(self, a) if a:FindFirstChildOfClass("Humanoid") then return "pessoa" end; local r = math.max(a:GetExtentsSize().X, a:GetExtentsSize().Z) / (23 * self.c.k); return r <= 1 and "medio" or r <= 2.5 and "grande" or "colossal" end
function M:agarrar(a, dir)
	local c, P = self.c, C.pincas; self:gasta("pincas"); self.m:SetAttribute("EmAtaque", "PincasEsmagadoras"); self.m:SetAttribute("Agarrando", agora()); c.giro = 1.5; if a then c.olha = raizDe(a).Position end
	c:agir("PincasAgarra", { trava = true, vira = true, vel = 1, mistura = 0.1, tAo = P.fecha, ao = function()
		c.giro = nil; if not vivo(self.m) then return end; local mel, md; local f, k = c:frente(), c.k; local o = c:lugar(12)
		for _, x in ipairs(self:emVolta(26 * k + 5, true)) do local h = x:FindFirstChildOfClass("Humanoid"); if not (h and h.Sit) and not desviou(x) and not x:GetAttribute("CarregadoPor") then
			local q = ponto(x, o); local v = (q - c.pos) * XZ; local d = v.Magnitude - raioDe(x); local alto = q.Y - c.pos.Y; if d < P.alcance * k and v.Magnitude > 2 and v.Unit:Dot(f) > math.cos(math.rad(P.cone / 2 + (h and 0 or 8))) and alto < 10 + raioDe(x) and alto > -6 then local n = x == a and -1 or d; if n < (md or 1e9) then mel, md = x, n end end end end
		if not (mel and self:prender(mel)) then self.m:SetAttribute("EmAtaque", nil); c:agir("PincasSolta", { trava = true, mistura = 0.15, vel = 1.2 }); self.tGolpe = os.clock() + 0.9 end
	end }); self.tGolpe = os.clock() + 1
end
function M:prender(a)
	if self.presoDe then return false end
	local c, P = self.c, C.pincas; local plr = Players:GetPlayerFromCharacter(a); local tipo = classe(self, a); local n = (plr and dono(self.m)) and P.pvp or #P.passos
	if plr then
		local g = SS:FindFirstChild("Golpe_Especial"); if g then local ok, r = pcall(g.Invoke, g, plr, "prende", self.m, P.fecha); if ok and (r == "esquivou" or r == "perfeito") then self.aberto = os.clock() + 1.5; return false end end
		local r, h = raizDe(a), a:FindFirstChildOfClass("Humanoid"); if not r or r.Anchored or h.Health <= 0 then return false end; if g then pcall(g.Invoke, g, plr, "atordoa", self.m, n) end
		a:SetAttribute("CarregadoPor", "Escorpiao"); a:SetAttribute("PresoNaPinca", agora() + n); h.PlatformStand = true; r.Anchored = true; local w = Instance.new("Weld"); w.Name = "NaPinca"; w.Part0 = self.m.PrimaryPart; w.Part1 = r; w.C0 = CFrame.new(0, 3.1, -16.9 * c.k) * CFrame.Angles(0, math.pi, 0); w.Parent = r; r.Anchored = false
		self.presoDe = { a = a, h = h, w = w, r = r, plr = plr, vida = h.Health }; c.come = a
	else
		local AG = require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")); local cl, seg = AG.prender(self.m, a, "pinca", n + 0.3)      -- 29/12: regra unica de tamanho
		if seg == 0 then self:ferir(a, C.golpe * P.passos[1], c:lugar(12), { livre = true }); return false end
		if cl == "parecido" then n = math.max(1, math.ceil(n * AG.efeito.parecido.parte)) end
		local ate = agora() + n; local fn = cl ~= "maior" and a:FindFirstChild("SerPreso"); if fn and fn:IsA("BindableFunction") then pcall(fn.Invoke, fn, self.m, n) end; a:SetAttribute("PresoNaPinca", ate); self.presoDe = { a = a, vida = a:GetAttribute("Vida") or 0 }
	end
	local x = self.presoDe; x.n, x.passo, x.prox, x.antes = n, 0, os.clock() + 0.02, self.est; self.m:SetAttribute("Segurando", true); c:parar(); c.postura = "Segura"; c:locomover("PincasAperta", 1, 0.12); self.est = "segura"; self.t = 0; return true
end
function M:soltar(por)
	local x = self.presoDe; if not x then return end; self.presoDe = nil; local c = self.c; local a = x.a; self.m:SetAttribute("Segurando", nil); self.m:SetAttribute("EmAtaque", nil); if a.Parent then a:SetAttribute("PresoNaPinca", nil) end
	if x.w then x.w:Destroy(); c.come = nil; if a.Parent then a:SetAttribute("CarregadoPor", nil); if x.h.Parent then x.h.PlatformStand = false end; if x.r.Parent and x.h.Health > 0 then local f = c:frente(); local p = c.pos + f * (17.6 * c.k + 1.6); local y = Corpo.chao(p, 6, 12); if y then x.r.CFrame = CFrame.lookAt(V(p.X, y + 3.05, p.Z), V(c.pos.X, y + 3.05, c.pos.Z)) end; empurra(a, f * 24 + V(0, 10, 0)) end end
	else require(game:GetService("ServerScriptService"):WaitForChild("AgarraoPorTamanho")).soltar(a, "pinca"); local fn = a.Parent and a:FindFirstChild("SerPreso"); if fn and fn:IsA("BindableFunction") then pcall(fn.Invoke, fn, self.m, 0) end end
	if c.postura == "Segura" then c.postura = nil end; self.est = x.antes == "segura" and "luta" or x.antes; if por ~= "morreu" and vivo(self.m) then c:agir("PincasSolta", { trava = true, mistura = 0.12, vel = 1.3 }); self.tGolpe = os.clock() + 0.7 end
end
local E = {}; M.E = E
function E.segura(s)
	local x = s.presoDe; if not x then s.est = "luta" return end; local a, c, t = x.a, s.c, os.clock(); c:parar(); if not vivo(a) or x.w and not x.w.Parent then s:soltar("fim") return end
	local agoraV = x.h and x.h.Health or a:GetAttribute("Vida") or 0; if x.passo > 0 and x.vida - agoraV > C.pincas.larga * (x.h and 1 or 3) then s:soltar("golpe pesado") return end      -- levou um golpe pesado de outro: ele perde a pegada
	if not x.h and s:longe(ponto(a, c.pos)) - raioDe(a) > (C.pincas.alcance + 5) * c.k then s:soltar("escapou") return end
	if t >= x.prox then x.passo += 1; x.prox += 1; local f = C.pincas.passos[x.n < 4 and x.passo or x.passo]; s.m:SetAttribute("Aperto", x.passo); s.m:SetAttribute("Apertou", agora()); s:ferir(a, C.golpe * f, c:lugar(12), { livre = true }); s.m:SetAttribute("Acertou", agora()); x.vida = x.h and x.h.Health or a:GetAttribute("Vida") or 0; if x.passo >= x.n or not vivo(a) then x.fim = t + (x.n == 4 and 0.35 or 0.25); x.prox = 1e9 end end
	if x.fim and t > x.fim then s:soltar("fim") end
end

-- ------------------------------------------------------------------ Escavacao de Areia: some na areia no proprio lugar e sobe estourando, com a Nuvem de Areia
local function solidos(s, sim) for _, x in ipairs(s.c.caixas) do x.CanCollide = sim; x.CanQuery = sim end end
function M:podeCavar() return self.c:podeCavar() end
function M:enterrar(vel, poder)
	local c, m = self.c, self.m; c:largarCauda(); c:parar(); c.passada = nil; c.postura = "Enterrado"; m:SetAttribute("Cavou", agora()); m:SetAttribute("CavaVel", vel); self.intocavel = poder or nil
	local dur = c:agir("Enterrar", { trava = true, vel = vel, mistura = 0.15, tAo = 1.45, ao = function() c.enterrado = true; c:deitar(); m:SetAttribute("Enterrado", true); m:SetAttribute("Escondido", true); m:SetAttribute("CarregadoPor", "areia"); solidos(self, false) end }); c:locomover("Enterrado", 1, 0.2); m:SetAttribute("Postura", "Enterrado"); return dur
end
function M:jaEnterrado() local c, m = self.c, self.m; c:parar(); c.passada = nil; c.postura = "Enterrado"; c.enterrado = true; c:deitar(true); self.intocavel = nil; for k, v in pairs({ Enterrado = true, Escondido = true, CarregadoPor = "areia", Postura = "Enterrado" }) do m:SetAttribute(k, v) end; solidos(self, false); c:locomover("Enterrado", 1, 0); self.plano = { tipo = "tocaia", t0 = os.clock(), ate = os.clock() + entre(C.rotina.tocaia) } end      -- longe dos jogadores: ja aparece enterrado
function M:naSuperficie() local c, m = self.c, self.m; c.enterrado = nil; c.cama = nil; if c.postura == "Enterrado" then c.postura = nil end; self.intocavel = nil; c.assentou = nil; for _, n in ipairs({ "Enterrado", "Escondido", "CarregadoPor", "Postura" }) do m:SetAttribute(n, nil) end; task.delay(0.7, function() if m.Parent and not c.enterrado then solidos(self, true) end end) end
function M:emergir(ataca, pasta)                                             -- ataca: estoura (1,3x em 8 studs, quem esta em cima fica tonto 1 s) e levanta a nuvem
	local c, m, A = self.c, self.m, C.cava; self:naSuperficie(); m:SetAttribute("Emergiu", agora()); m:SetAttribute("Estourou", ataca and agora() or nil); if ataca then m:SetAttribute("EmAtaque", "Emergir") end
	c:agir("Emergir", { trava = true, vel = ataca and 1.05 or 0.8, mistura = 0.02, solta = 0.15, tAo = 0.3, ao = function()
		m:SetAttribute("EmAtaque", nil); if not ataca or not vivo(m) then return end; local k = c.k; local fez; local f = c:frente()
		for _, x in ipairs(self:emVolta(A.raio * k + 16 * k, true)) do local q = ponto(x, c.pos); local v = (q - c.pos) * XZ; local dentro = c:perto(q, raioDe(x) + 1); if (v.Magnitude < (A.raio + 3) * k + raioDe(x) or dentro) and math.abs(q.Y - c.pos.Y) < 9 * k + raioDe(x) and not desviou(x) then
			local r = self:ferir(x, C.golpe * A.fator, c.pos + V(0, 1, 0)); if r ~= "nada" then fez = true; if r ~= "perfeito" then Ef.tonto(x, A.tonto, m) end; local d = v.Magnitude > 0.5 and v.Unit or f; empurra(x, d * 42 + V(0, 26, 0)) end end end
		if fez then m:SetAttribute("Acertou", agora()) end; Ef.nuvem(c.pos, m, m.Parent == workspace and workspace.Terrain or m.Parent, k)
	end }); self.tGolpe = os.clock() + 0.9
end
function E.cava(s)                                                           -- enterrado no meio da luta: espera o alvo chegar em cima, no maximo 3 s
	local c, t = s.c, os.clock(); if not c.enterrado then if c:livre() and s.t > 2.5 then s:estado("luta") end return end; s.tCava = s.tCava or t; local a = s.alvo
	local perto = a and s:pode(a) and c:perto(raizDe(a).Position, 3); if perto and t - s.tCava > 0.5 or t - s.tCava > C.cava.max then s.tCava = nil; s:emergir(true); s.est = "luta"; s.sub = "vai"; s.t = 0; s.m:SetAttribute("Estado", "luta") end
end
function M:cavar() self:gasta("cava"); self:estado("cava"); self.tCava = nil; self:enterrar(C.cava.vel, true) end

-- ------------------------------------------------------------------ comecos de estado
function M:cacando() return self.roubo ~= nil and self.roubo > os.clock() and self.ladrao ~= nil and vivo(self.ladrao) end                -- atras de quem levou o ovo
function M:desperta() local c = self.c; if c.enterrado then self:emergir(self.alvo ~= nil and self:longe(raizDe(self.alvo).Position) < 14 * c.k) elseif c.acao and (c.acao.nome == "LimparPinca" or c.acao.nome == "Enterrar") then if c.acao.nome == "Enterrar" then c.postura = nil; self.m:SetAttribute("Postura", nil) end; c:largar(0.12) end end
function M:atacar(a, so) self.alvo = a; self:desperta(); if self.presoDe then return end; self:estado("luta"); self:postura(nil); self.presa = nil; self.alvo = a; self.solo = so or nil; self.sumiu = 0; self.sub = "vai"; self.tLuta = os.clock(); self.perto, self.tPerto = 1e9, os.clock(); self.longeD = nil; self.nSeg = 0; self.plano = nil; self.c.calmo = "RepousoAlerta"; if not self.c:livre() and not self.c.acao.trava then self.c:largar() end end
function M:voltar() if self.presoDe then self:soltar("fim") end; self.roubo, self.ladrao, self.solo, self.alvo, self.presa = nil, nil, nil, nil, nil; self.raiva = {}; self.c.come = nil; self:estado("vida"); self.plano = nil; self.c.calmo = "Repouso"; self.tCalma = os.clock() + 4 end
function M:avisar(a) self:desperta(); self:postura(nil); self:estado("aviso"); self.alvo = a; self.avisou = nil; self.nAviso = 0; self.dAviso = self:longe(raizDe(a).Position); self.plano = nil end
function M:rumar(d) self.destino = d; local L = self.H and self.H.mapa:rota(self.c.pos, d); self.rota = L or { d } end
function M:seguir(vel) local L = self.rota; while #L > 1 and self:longe(L[1]) < 9 do table.remove(L, 1) end; self.c:ir(L[1], vel); return self:longe(self.destino) end      -- anda pela rota; devolve a distancia ate o fim

-- ------------------------------------------------------------------ rotina: cada um tem o seu plano (o Territorio sugere)
function M:emboscada()                                                        -- enterrado: quem passa por cima? pessoa, animal de alguem ou presa
	local c = self.c; local mel, md; local lim = C.bote * math.max(0.7, c.k)
	local function ve(a) if self:pode(a) then local d = (ponto(a, c.pos) - c.pos) * XZ; local x = d.Magnitude - raioDe(a); if x < (caca(a) and not dono(a) and C.botePresa * c.k or lim) and math.abs(raizDe(a).Position.Y - c.pos.Y) < 10 and x < (md or 1e9) then mel, md = a, x end end end
	for _, q in ipairs(Players:GetPlayers()) do if q.Character then ve(q.Character) end end; for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and (dono(a) or outra(a) or caca(a)) and self:longe(a:GetPivot().Position) < lim + 14 then ve(a) end end; return mel
end
function M:bote(a) local gente = a:FindFirstChildOfClass("Humanoid") or dono(a) or outra(a); self.alvo = a; if self.H then self.H.tPessoa = os.clock() end; if self.energia >= C.cava.gasto then self:gasta("cava") end; self:emergir(true); if gente then self:estado("luta"); self:postura(nil); self.solo = nil; self.sumiu = 0; self.sub = "vai"; self.tLuta = os.clock(); self.perto, self.tPerto = 1e9, os.clock(); self.nSeg = 0; self.plano = nil; self.c.calmo = "RepousoAlerta" else self:estado("caca"); self.presa = a; self.tCorre = os.clock() end end
function E.vida(s)
	local H, c, t = s.H, s.c, os.clock(); if not c:livre() and c.acao.trava then return end; local p = s.plano; if not p then p = H and H:planeja(s) or { tipo = "olha", ate = t + 10 }; s.plano = p end
	if p.tipo ~= "tocaia" and c.enterrado then s:emergir(false) return end
	if p.tipo == "anda" then
		if c.postura then s:postura(nil) return end; c.calmo = "Repouso"; if not p.rumo then p.rumo = true; s:rumar(p.p) end; local d = s:seguir(math.min(p.vel or C.andar, 1.5 + s:longe(p.p) * 0.9) * (c.k < 0.7 and 0.85 or 1)); if d < (p.perto or 4) or c.preso > 4 then c.preso = 0; c:parar(); s.plano = p.depois end
	elseif p.tipo == "tocaia" then
		if not p.t0 then if p.olha and s:longe(p.olha) > 1 and ((p.olha - c.pos) * XZ).Unit:Dot(c:frente()) < 0.9 then c:parar(p.olha) return end; if math.abs(c.w) > 0.05 then return end; if not s:podeCavar() then s.plano = { tipo = "olha", ate = t + entre(C.rotina.olha) } return end; p.t0 = t; p.ate = t + entre(C.rotina.tocaia); s:enterrar(0.85)
		elseif c.enterrado then local a = s.papel ~= "jovem" and s:emboscada(); if a then s:bote(a) elseif t > p.ate then s:emergir(false); s.plano = nil end end
	elseif p.tipo == "come" then local a = p.a; if not (a and a.Parent) or t > p.ate then if a and a.Parent then a:SetAttribute("Consumida", true) end; c.come = nil; c.calmo = "Repouso"; s.plano = nil return end
		c.come = a; local q = ponto(a, c.pos); local d = s:longe(q); if not p.perto and d > 13.5 * c.k and s.t < 14 then c:ir(q, math.min(C.andar, 1.2 + d * 0.5)) else p.perto = true; c:parar(q); if math.abs(c.w) < 0.1 then c.calmo = "Comer" end end
	else                                                                  -- olha (parado, limpa as pincas) ou guarda (ao lado do ninho)
		local g = p.tipo == "guarda"; if p.olha and not p.virou then c:parar(p.olha); if s:longe(p.olha) < 1 or ((p.olha - c.pos) * XZ).Unit:Dot(c:frente()) > 0.93 then p.virou = true; c:parar() end return end; c:parar(); if c.postura == "Agachado" then if t > (p.tMexe or 0) then p.tMexe = t + entre({ 7, 16 }); if rng:NextNumber() < 0.5 then s:postura(nil) end end return end
		c.calmo = (g or p.alerta) and "RepousoAlerta" or "Repouso"; if t > (p.tMexe or 0) then p.tMexe = t + entre({ 6, 13 }); local r = rng:NextNumber(); if r < 0.4 then c:agir("LimparPinca", { trava = true, mistura = 0.3, solta = 0.2 }) elseif r < 0.75 then local a = rng:NextNumber(0, 6.28); p.olha = g and s:longe(H and H.ninho and H.ninho.c0 or c.pos) < 40 and p.fora or c.pos + V(math.cos(a), 0, math.sin(a)) * 30; p.virou = nil elseif r < 0.9 and s.papel ~= "mae" then s:postura("Agachado") end end
		if p.ate and t > p.ate then s.plano = nil end
	end
end
function E.aviso(s)                                                          -- de frente, pincas abertas, cauda no alto, chiado seco
	local a, c = s.alvo, s.c; if not s:pode(a) then s:voltar() return end; local r = raizDe(a); local v = (r.Position - c.pos) * XZ; c:parar(r.Position); c.calmo = "RepousoAlerta"; if c.enterrado then s:emergir(false) return end
	if c:livre() and (s.nAviso == 0 or os.clock() > (s.tAv or 0)) and v.Magnitude > 1 and (v.Unit:Dot(c:frente()) > 0.9 or s.t > 2.2) then
		s.nAviso += 1; s.m:SetAttribute("Avisou", agora()); local dur = c:agir("Ameaca", { trava = true, vira = true, mistura = 0.2, solta = 0.2 }); s.tAv = os.clock() + dur + 1.1; if s.nAviso == 1 then task.delay(dur * 0.8, function() s.avisou = s.avisou or os.clock() end) end
	end
end
function E.esconde(s)                                                        -- os novos nao brigam: correm para a areia e somem nela
	local c, t = s.c, os.clock(); local a = s.alvo; if c.enterrado then if t > (s.tSome or 0) and not (a and vivo(a) and s:longe(raizDe(a).Position) < 60) then s:emergir(false); s:voltar() end return end; if not c:livre() then return end
	local d = a and vivo(a) and s:longe(raizDe(a).Position) or 99; if s:podeCavar() and (d > 20 or s.t > 5) then s.tSome = t + 18; s:enterrar(1.7) return end
	local v = a and vivo(a) and (c.pos - raizDe(a).Position) * XZ or c:frente(); v = v.Magnitude > 0.5 and v.Unit or c:frente(); c:ir(c.pos + v * 34, 18.5 * math.max(0.7, c.k)); if s.t > 16 then s:voltar() end
end
function E.caca(s)                                                          -- a presa escapou do bote: ele tenta por poucos segundos
	local a, c, t = s.presa, s.c, os.clock(); if not c:livre() and c.acao.trava then return end; if not (a and s:pode(a)) then if a and a.Parent and not vivo(a) then a:SetAttribute("Abatida", true); s.tFome = t + 300; s:estado("vida"); s.presa = nil; s.plano = { tipo = "come", a = a, ate = t + entre(C.rotina.come) } else s:voltar() end return end
	local r = raizDe(a); local v = (r.Position - c.pos) * XZ; local d = v.Magnitude; if t - s.tCorre > C.rotina.corre or d > 62 or c.preso > 3 then c.preso = 0; c.giro = nil; s:voltar() return end; local n = d > 0.5 and v.Unit or c:frente(); local db = d - raioDe(a) - 15.8 * c.k
	c.giro = nil; if c:livre() and t > s.tGolpe - 0.5 and db < 3 * c.k and db > -10 * c.k and n:Dot(c:frente()) > 0.86 and s:pronto("pincas") then s:agarrar(a) return end; if db < 3 * c.k and n:Dot(c:frente()) < 0.86 and velDe(a).Magnitude < 9 then c.giro = 2.2; c:parar(r.Position) return end; if c:livre() and t > s.tGolpe and db < 3 * c.k and n:Dot(c:frente()) > 0.6 then s:golpear(false) return end; c:ir(r.Position + velDe(a) * 0.25, db < 1 and math.max(5, velDe(a):Dot(n)) or C.correr)
end
-- alvo montado: o animal embaixo dele e quem esta ao alcance; quem monta fica na lista de raiva para quando descer
local function leva(m, a) local p = m and a and m:GetAttribute("CavaleiroUserId") and Players:GetPlayerFromCharacter(a); return p ~= nil and p ~= false and m:GetAttribute("CavaleiroUserId") == p.UserId end
local function montaria(a) local h = a:FindFirstChildOfClass("Humanoid"); if not (h and h.Sit) then return nil end; for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:IsDescendantOf(workspace) and leva(m, a) then return m end end; return nil end
function E.luta(s, dt)
	local a, c, t = s.alvo, s.c, os.clock(); local k = c.k; local H = s.H
	if s.tonto then c:parar(); c.calmo = "Atordoado"; if t < s.tonto then return end; s.tonto = nil; c.calmo = "RepousoAlerta"; s.m:SetAttribute("Tonto", nil) end; c.calmo = "RepousoAlerta"
	local caca = s:cacando(); if caca and a ~= s.ladrao and not leva(a, s.ladrao) and s:pode(s.ladrao) then s.alvo = s.ladrao; a = s.alvo end
	if t > (s.tTroca or 0) and not caca then s.tTroca = t + 1; local b = s.ultBateu; if b and b ~= a and t - s.ultDano < 2 and s:pode(b) and s:longe(raizDe(b).Position) < 34 and rng:NextNumber() < 0.45 then s.alvo = b; a = b end end
	if not (a and s:pode(a)) then local n = s:comRaiva(); if n then s.alvo = n return end; s:voltar() return end
	if t > (s.tMont or 0) then s.tMont = t + 0.5; local mt = montaria(a); if mt and mt ~= s.m then s.raiva[mt], s.raiva[a] = t + 20, math.max(s.raiva[a] or 0, t + 20); if s:pode(mt) then s.alvo = mt; a = mt end end end
	local r = raizDe(a); local v = (r.Position - c.pos) * XZ; local d = v.Magnitude; local n = d > 0.5 and v.Unit or c:frente(); local f = n:Dot(c:frente())
	if H and not caca and (((r.Position - H.centro) * XZ).Magnitude > H.raio + C.folga or s.solo and d > C.calma or c.boia) then s:voltar() return end; if H and caca and H.ninho and ((r.Position - H.ninho.c0) * XZ).Magnitude > C.ninho.salvo + 8 then s:voltar() return end
	if enxerga(s, a) then s.sumiu = 0 else s.sumiu += dt; if s.sumiu > (caca and C.roubo.perde or C.perde) and not s.comp then local l = caca and s.ladrao or nil; s:voltar(); s.ladrao = l return end end
	if not caca and not s.comp then local _, y = Corpo.livreEm(r.Position, k); if y and Corpo.fundo(r.Position, y) > C.aguaMax * k then s.naAgua = (s.naAgua or 0) + dt; if s.naAgua > 5 and d > 20 then s.naAgua = 0; s:voltar() return end else s.naAgua = 0 end end      -- foi para a agua funda: ele nao entra
	s.m:SetAttribute("UltimoCombate", agora()); local q = ponto(a, c:lugar(12)); local db = ((q - c.pos) * XZ).Magnitude - raioDe(a) - 15.8 * k      -- quanto falta para as pincas alcancarem
	if s.aberto and t < s.aberto then c:parar(r.Position) return end; if a:GetAttribute("Petrificado") then s.tPerto = t end
	if not caca and not s.comp then if d > 36 then s.longeD = (s.longeD or 0) + dt; if s.longeD > C.corridaMax then s.longeD = nil; s:voltar() return end else s.longeD = math.max(0, (s.longeD or 0) - dt * 2) end end
	local solto = c:livre() and t > s.tGolpe; local mov = math.abs(c.vel) > 3 or math.abs(c.lat or 0) > 2; local presa = not c:livre() and c.acao.trava; if presa and not c.acao.nome:match("^Pinca[EDM]") then return end; local N = H and H.ninho; local noN = N and not caca and not s.comp and ((r.Position - N.c0) * XZ).Magnitude < 14; local vez = not H or noN or H:vez(s, a)      -- noN: alguem mexendo no ninho; ai ninguem espera a vez
	-- a cauda ataca por conta propria: atira enquanto as pincas batem, enquanto ele anda ou corre. No ninho, atira ate de quem esta esperando a vez
	if c:caudaLivre() and db < C.ferrao.alcance - 1 and db > -9 * k and f > 0.72 and s.sumiu == 0 and s:pronto("ferrao") and (vez or caca or H and H.ninho and s.solo == nil) and t - s.tLuta > 0.5 then s.tPerto = t; s:ferroar(true, a); if noN then s.rec.ferrao = t + C.roubo.ferrao end end
	if presa then return end; local gente = a:FindFirstChildOfClass("Humanoid"); local sentado = gente and gente.Sit
	if s.sub == "sai" and (t > s.tSai or d > 34 * k + 6) then s.sub = "vai"; s.nSeg = 0 end
	-- 28/12: o ninho servia de escudo (ele ia reto e parava na borda). Agora da a volta no ninho ate o lado da pessoa e so entao avanca
	if noN and s.sub ~= "sai" then
		local w = (c.pos - N.c0) * XZ; w = w.Magnitude > 1 and w.Unit or V(1, 0, 0); local u = (r.Position - N.c0) * XZ; u = u.Magnitude > 2.5 and u.Unit or w; local ang = math.atan2(w.Z * u.X - w.X * u.Z, w:Dot(u))
		if math.abs(ang) > 0.5 then local l = s.ladoN or (ang > 0 and 1 or -1); if c.preso > 0.8 then c.preso = 0; l = -l; s.ladoN = l; s.tLadoN = t end; if s.ladoN and t - (s.tLadoN or 0) > 6 then s.ladoN = nil end; s.tPerto = t; c:ir(N.c0 + CFrame.Angles(0, l * math.min(math.abs(ang), 0.85), 0):VectorToWorldSpace(w) * 27.5 * math.max(k, 0.9), C.correr) return end
		s.ladoN = nil
	end
	-- enterra-se: ferido, cercado ou sem conseguir chegar perto
	if solto and not caca and not noN and s:pronto("cava") and t - s.tLuta > 5 and d < 30 and (s.m:GetAttribute("Vida") < s.m:GetAttribute("VidaMax") * 0.7 or #s:emVolta(30) >= 2 or db > 6 and t - s.tPerto > 3) and s:podeCavar() then s:cavar() return end
	if vez and s.sub ~= "sai" and solto then
		if db < 2.6 * k and db > -9 * k and f > 0.92 and not sentado and s:pronto("pincas") and (caca or s.nSeg >= 1 and not (velDe(a).Magnitude > 9)) then s.tPerto = t; s:agarrar(a) return end
		if db < 2.8 * k + math.max(0, c.vel) * 0.12 and f > 0.66 then s.nSeg += 1; s:golpear(not mov and db < 1.5 and rng:NextNumber() < 0.6); if s.nSeg >= 3 and not caca and not noN then s.sai0 = true end return end
	end
	if s.sai0 and c:livre() then s.sai0 = nil; s.sub = "sai"; s.tSai = t + rng:NextNumber(1, 1.8); s.ladoRod = rng:NextNumber() < 0.5 and 1 or -1; if H then H:solta(s) end end
	if (s.sub == "sai" or not vez) and not caca and d < 46 then s.tPerto = t; s.ladoRod = s.ladoRod or (rng:NextNumber() < 0.5 and 1 or -1); if c.preso > 0.7 then c.preso = 0; s.ladoRod = -s.ladoRod end; c:rodear(r.Position, s.ladoRod, (vez and 21 or 27) * k + raioDe(a) + 2, C.velLado * k * 1.25) return end      -- anda de lado em volta, sem dar as costas
	if db < s.perto - 2 or db < 6 then s.perto, s.tPerto = db, t elseif t - s.tPerto > (caca and 40 or 10) and not s.comp then s:voltar() return end
	if db < 0.6 and f > 0.3 then c:parar(r.Position) else
		local vm = caca and C.roubo.correr or s.comp and s.idade.vel or C.correr; local p = r.Position; if caca and db > 8 then p += velDe(a) * math.min(C.roubo.corta, db / vm) end      -- corta a frente do ladrao
		c:ir(p, caca and db > 8 and vm or math.min(vm, math.max(4.5, velDe(a):Dot(n)) + math.sqrt(40 * math.max(0, db - 0.5))))
	end
	if c.preso > 5 then c.preso = 0; if not caca and not s.comp then s:voltar() end end
end
function E.morto() end

function M:pedra() local p = self.m:GetAttribute("Petrificado"); if not p then return false end; if agora() > p then self.m:SetAttribute("Petrificado", nil) return false end; if self.presoDe then self:soltar("morreu") end; self.c:parar(); self.c.vel = 0; self.c.lat = 0; return true end      -- virou pedra (Olhar do Basilisco): nao se mexe
function M:folego(dt) if self.energia < self.eMax then self.energia = math.min(self.eMax, self.energia + self.eSeg * dt) end; local e = math.floor(self.energia); if e ~= self.eDito then self.eDito = e; self.m:SetAttribute("Energia", e) end end
function M:pensar(dt)                                                        -- chamado ~10x por s
	self.t += dt; if self.est == "morto" or self:pedra() then return end; self:folego(dt)
	local t = os.clock(); for a, ate in pairs(self.raiva) do if t > ate or not a.Parent then self.raiva[a] = nil end end; local lt = self.m:GetAttribute("LentidaoAte"); self.c.fatorVel = lt and lt > agora() and 1 - math.clamp(self.m:GetAttribute("LentidaoControle") or 0, 0, 0.6) or 1
	if t - self.ultDano > C.regenEspera and self.est ~= "luta" then local v, m = self.m:GetAttribute("Vida"), self.m:GetAttribute("VidaMax"); if v < m then v = math.min(m, v + m * C.regen * dt); self.m:SetAttribute("Vida", v); if v >= m then self.bateu = {} end end end
	E[self.est](self, dt)
end
return M
