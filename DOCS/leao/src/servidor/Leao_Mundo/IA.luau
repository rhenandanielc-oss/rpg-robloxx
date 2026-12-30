-- Leao_Mundo/IA (27/12): a vida de cada leao. Quem manda no grupo e o Bando (onde descansar, vigiar, beber, cacar, quem avisa, quem ataca); aqui ele obedece.
-- Luta de felino: cerca, entra, golpeia andando e sai; um ataca de cada vez e os outros fecham a volta. Salto Solar para encurtar a distancia, Garra Solar de meia distancia, Rugido
-- quando ha companheiros. Caca: chega abaixado, arranca, salta em cima; se a presa escapa ele cansa e desiste. 15% de esquiva. Regra 19: do mesmo bando ou especie nao brigam.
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
local function enxerga(s, a) local r = raizDe(a); local f = { s.m, a }; for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(f, x) end end; rVe.FilterDescendantsInstances = f; local de = s.c:boca() + V(0, 1.5 * s.c.k, 0); local h = workspace:Raycast(de, r.Position + V(0, 0.6, 0) - de, rVe); return h == nil or h.Instance.Transparency > 0.6 end
local function desviou(a) local e = a:GetAttribute("EsquivaAte"); return e ~= nil and e > agora() end
local lvA = OverlapParams.new(); lvA.RespectCanCollide = true; lvA.FilterType = Enum.RaycastFilterType.Exclude

M.util = { agora = agora, dono = dono, raizDe = raizDe, vivo = vivo, segura = segura, raioDe = raioDe, ponto = ponto, enxerga = enxerga, entre = entre, desviou = desviou }
-- op: H (bando) ou nil, papel, k, vida, dano, res, mods, aoMorrer
function M.novo(m, op)
	local s = setmetatable({ m = m, c = Corpo.novo(m, op.mods), op = op, H = op.H, papel = op.papel, est = "bando", t = 0, raiva = {}, ultDano = -99, bateu = {}, tGolpe = 0, seguidos = 0 }, M); s.c:tamanho(op.k); s.dano, s.res = op.dano, op.res; s.fRec = 1; s.esq = C.esquiva; s.eMax, s.eSeg = C.energia, C.energiaSeg
	for k, v in pairs({ Criatura = true, Especie = C.especie, NomeExibicao = C.nome, VidaMax = op.vida, Vida = op.vida, DonoUserId = 0, Porte = op.k >= 0.85 and "grande" or "medio", Escala = op.k, CorpoRaio = 4 * op.k, Selvagem = true, Energia = s.eMax }) do m:SetAttribute(k, v) end
	local f = m:FindFirstChild("ReceberDano") or Instance.new("BindableFunction"); f.Name = "ReceberDano"; f.OnInvoke = function(v, el, fonte) return s:receber(v, el, fonte) end; f.Parent = m
	s.c.calmo = "Repouso"; s.rec = { salto = 0, rugido = 0, garra = 0 }; s.energia = s.eMax; return s
end
function M:estado(e, dur) if self.est ~= e then self.c.recua = nil; self:largarPoder(); self.m:SetAttribute("Estado", e == "morto" and "Morto" or e); self.m:SetAttribute("Espreita", nil) end; self.est = e; self.t = 0; self.ate = dur or 1e9; self.sub = nil end
local SOBE = { Deitado = "Levantar", Sentado = "LevantarSentado", Dormir = "Levantar" }
function M:postura(p)                                                        -- "Deitado", "Sentado", "Dormir" ou nil (em pe)
	local c = self.c; local ant = c.postura; if ant == p then return end; local perigo = self.est == "luta" or self.est == "foge" or self.est == "caca"
	if p then
		c.postura = p; c:parar(); c.passada = nil; local nome = p == "Dormir" and "DeitadoParaDormir" or p == "Deitado" and (ant == "Dormir" and "DormirParaDeitado" or "Deitar") or "Sentar"; if ant == "Sentado" and p == "Deitado" then c:agir("Deitar", { trava = true, mistura = 0.6, inicio = 1.2, solta = 0.4 }) else c:agir(nome, { trava = true, mistura = 0.35, solta = 0.4 }) end; c:locomover(p, 1, 0.6)
	elseif ant then c.postura = nil; if vivo(self.m) then c:agir(SOBE[ant] or "Levantar", { trava = true, mistura = ant == "Dormir" and 0.7 or 0.3, solta = 0.35, vel = perigo and 2 or 1.1 }) end end
	self.m:SetAttribute("Postura", c.postura)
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
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and (todos and not a:GetAttribute("Fauna") or a == self.alvo or a == self.presa or self.raiva[a]) and (a:GetPivot().Position - self.c.pos).Magnitude < r + 6 and self:pode(a) then table.insert(L, a) end end; return L
end
function M:comRaiva() local mel, md; for a in pairs(self.raiva) do if self:pode(a) then local d = self:longe(raizDe(a).Position); if d < 90 and (not md or d < md) then mel, md = a, d end end end; return mel end

-- ------------------------------------------------------------------ ferir e apanhar
function M:marcar(a) if not self.montada or not self.foco or self.foco == a or self.mirado == a then self:focar(a) end end      -- montado: a marca fica no primeiro, ate o dono mirar outro
function M:focar(a) if self.foco ~= a then self.foco = a; if self.aoFocar then self:aoFocar(a) end end; self.tFoco = os.clock() + 14 end      -- Foco do Predador
function M:ferir(a, dano, origem)
	if not self:pode(a) then return "nada" end; dano *= self.dano * (self.foco == a and 1 + C.foco or 1) * (os.clock() < (self.forte or 0) and 1 + C.rugido.dano or 1); local h = a:FindFirstChildOfClass("Humanoid"); self.m:SetAttribute("UltimoCombate", agora()); if dano <= 0 then return "nada" end
	if h then
		local plr = Players:GetPlayerFromCharacter(a); local g = plr and SS:FindFirstChild("Armas_Guarda"); local res
		if g then local ok, d, r = pcall(g.Invoke, g, plr, dano, origem, self.m); if ok and type(d) == "number" then dano, res = d, r end end
		if res == "perfeito" then self.aberto = os.clock() + 1.6; if vivo(self.m) and not self.c.salto then self.c:agir("ReacaoGolpe", { mistura = 0.08 }) end end
		if dano > 0 then h:TakeDamage(dano) end; self:marcar(a)
		if plr then for _, n in ipairs({ "Lobo_DonoAtacado", "Dragao_DonoAtacado", "Crocodilo_DonoAtacado", "Basilisco_DonoAtacado", "Bufalo_DonoAtacado", "Leao_DonoAtacado", "Escorpiao_DonoAtacado" }) do local ev = SS:FindFirstChild(n); if ev and ev:IsA("BindableEvent") then ev:Fire(plr, self.m) end end end
		return res or "acertou"
	end
	local f = a:FindFirstChild("ReceberDano"); if not f then return "nada" end; self:marcar(a); local ok, v = pcall(f.Invoke, f, dano * C.contraAnimal, "fisico", self.m); return ok and type(v) == "number" and v > 0 and "acertou" or "nada"
end
function M:esquivar(fonte)                                                    -- sai de lado: o golpe passa
	local c = self.c; local f = c:frente(); local v = fonte and (fonte:GetPivot().Position - c.pos) * XZ or f; local lado = v:Dot(V(-f.Z, 0, f.X)) > 0 and -1 or 1; if math.abs(v:Dot(V(-f.Z, 0, f.X))) < 2 then lado = rng:NextNumber() < 0.5 and 1 or -1 end
	c:agir(lado > 0 and "EsquivaD" or "EsquivaE", { trava = true, vel = 1.35, mistura = 0.08, solta = 0.45 }); c.desliza = { t = 0, de = 0.22, ate = 0.55, dist = 4.5 * c.k, lado = lado }; self.tEsq = os.clock() + 2.2; self.m:SetAttribute("Esquivou", agora())
end
function M:receber(v, el, fonte)
	if type(v) ~= "number" or v ~= v or v <= 0 or not vivo(self.m) then return 0, "invalido" end; if self.m:GetAttribute("Petrificado") then self.m:SetAttribute("Petrificado", nil); return 0, "pedra" end
	if fonte and typeof(fonte) == "Instance" and fonte:IsA("Model") then
		if fonte:GetAttribute("Especie") == C.especie and not dono(fonte) and not dono(self.m) then return 0, "mesma especie" end
		if Players:GetPlayerFromCharacter(fonte) then v *= self.papel == "filhote" and C.armaFilhote or C.arma end          -- as armas ja vem multiplicadas pela vida do animal: aqui volta ao numero de golpes desejado
		if (fonte:GetAttribute("AcuadoAte") or 0) > agora() then v *= 1 - C.rugido.dano end
	else fonte = nil end
	if fonte and (el == nil or el == "fisico") and rng:NextNumber() < self.esq and self.c:livre() and not self.c.postura and not self.c.nadando and not self.carona and self.est ~= "bando" and os.clock() > (self.tEsq or 0) and not self.tonto then self:esquivar(fonte); self.raiva[fonte] = os.clock() + 40; if self.H then self.H:ferido(self, fonte) end return 0, "esquivou" end
	do local red = self.res; if (el == nil or el == "fisico") and os.clock() < (self.duro or 0) then red += C.rugido.res end; v *= 1 - math.min(red, C.tetoReducao) end
	local vida = math.max(0, self.m:GetAttribute("Vida") - v); self.m:SetAttribute("Vida", vida); self.m:SetAttribute("UltimoDano", agora()); self.m:SetAttribute("UltimoCombate", agora()); self.ultDano = os.clock()
	if fonte then self.bateu[fonte] = (self.bateu[fonte] or 0) + v; self.raiva[fonte] = os.clock() + 40; self.ultBateu = fonte end
	if vida <= 0 then self:morrer(); if self.H and fonte then self.H:ferido(self, fonte) end return v, "morreu" end
	if self.H then self.H:ferido(self, fonte) elseif self.est ~= "luta" and fonte and self:pode(fonte) then self:atacar(fonte) end
	if self.c:livre() and not self.c.postura and os.clock() > (self.tReac or 0) and v > 6 then self.tReac = os.clock() + 1.8; self.c:agir(math.abs(self.c.vel) > 1 and "ReacaoGolpeMov" or "ReacaoGolpe", { mistura = 0.1 }) end
	return v, "acertou"
end
function M:morrer()
	local m = self.m; if self.c.salto then local s = self.c.salto; if s.f then s.f:Stop(0.2) end; self.c.salto = nil; self.c.acao = nil; m:SetAttribute("NoAr", nil) end; self:largarPoder(); self.c.dest = nil; self:estado("morto"); m:SetAttribute("Incapacitado", true); m:SetAttribute("EmAtaque", nil); m:SetAttribute("Postura", nil); self.c.postura = "Morte"; self.c.morto = true; self.c:parar(); self.c:locomover("Morto", 1, 0.5); self.c:agir("Morte", { mistura = 0.2 })      -- Morto = a ultima pose, em laco, por baixo
	local y = Corpo.chao(self.c.pos, 6, 40); if y and self.c.pos.Y - y > 1 then local n = 12; for i = 1, n do task.delay(i * 0.03, function() if m.PrimaryPart then self.c.pos = V(self.c.pos.X, self.c.pos.Y + (y - self.c.pos.Y) * i / n, self.c.pos.Z); m.PrimaryPart.CFrame = CFrame.new(self.c.pos) * CFrame.Angles(0, self.c.yaw, 0) end end) end end      -- morreu no meio do salto: cai no chao
	local quem, mais = nil, 0; for a, d in pairs(self.bateu) do local p = Players:GetPlayerFromCharacter(a) or (a.Parent and dono(a) and Players:GetPlayerByUserId(dono(a))); if p and d > mais then quem, mais = p, d end end
	if self.op.aoMorrer then self.op.aoMorrer(self, quem) end
end

-- ------------------------------------------------------------------ poderes
function M:pronto(n) return os.clock() >= self.rec[n] and self.energia >= C[n].gasto and vivo(self.m) end
function M:gasta(n) self.rec[n] = os.clock() + C[n].recarga * self.fRec; self.energia -= C[n].gasto; self.m:SetAttribute("Energia", math.floor(self.energia)) end
function M:largarPoder() self.m:SetAttribute("Preparando", nil); if self.H then self.H:solta(self) end; if self.m:GetAttribute("EmAtaque") and not self.c.salto then self.m:SetAttribute("EmAtaque", nil) end end
function M:pousoEm(a)                                                         -- onde cair para acertar 'a': ele fica na frente, ao alcance das patas
	local c = self.c; local r = raizDe(a); if not r then return nil end; local v = (r.Position - c.pos) * XZ; if v.Magnitude < 1 then return nil end; local T = math.clamp(v.Magnitude / C.salto.vel, 0.45, 0.95); local p = r.Position + (a:FindFirstChildOfClass("Humanoid") and r.AssemblyLinearVelocity or V()) * XZ * T * 0.7
	v = (p - c.pos) * XZ; local falta = 12.6 * c.k + raioDe(a); return c.pos + v.Unit * math.clamp(v.Magnitude - falta, C.salto.de * 0.5, C.salto.ate) + V(0, p.Y - (a:FindFirstChildOfClass("Humanoid") and 3 or 0) - c.pos.Y, 0), p
end
function M:saltar(p, a)                                                       -- p = ponto do chao ja conferido (Corpo:podeSaltar); a = alvo ou nada
	local c, S = self.c, C.salto; self:gasta("salto"); self.m:SetAttribute("Preparando", "SaltoSolar"); self.saltando = true; local d = self:longe(p)
	c:saltar(p, { prep = S.prepara, ar = math.clamp(d / S.vel, 0.45, 0.95), acaba = self.carona and 2.3 or nil, mira = a and function() if not vivo(a) then return nil end; local q = self:pousoEm(a); return q and self:longe(q) <= S.ate + 3 and c:podeSaltar(q, raizDe(a).Position) or nil end or nil,
		sai = function() self.m:SetAttribute("Preparando", nil); self.m:SetAttribute("EmAtaque", "SaltoSolar"); self.m:SetAttribute("Saltou", agora()) end,
		pousa = function()
			self.m:SetAttribute("EmAtaque", nil); self.m:SetAttribute("Pousou", agora()); if not vivo(self.m) then return end; local k = c.k; local o = c:lugar(9); local f = c:frente()
			for _, x in ipairs(self:emVolta(30 * k + 6, true)) do local q = ponto(x, o); local rr = raioDe(x); local v = (q - o) * XZ; local alto = q.Y - c.pos.Y; if v.Magnitude < S.raio * k + rr and alto < 14 * k and alto > -8 and not desviou(x) then self:ferir(x, C.golpe * S.fator, o + V(0, 3, 0)) end end
			for _, x in ipairs(self:emVolta(S.clarao * k + 8, true)) do if (ponto(x, o) - o).Magnitude < S.clarao * k + raioDe(x) and vivo(x) and not desviou(x) then Ef.ofuscar(x, S.ofusca) end end; local _ = f
		end, fim = function() self.saltando = nil; self.tGolpe = os.clock() + 0.1 end })
end
function M:rugir(mov)
	local c, R = self.c, C.rugido; self:gasta("rugido"); self.m:SetAttribute("EmAtaque", "RugidoDeComando"); local dur = c:agir(mov and "RugidoMov" or "Rugido", { trava = not mov, mistura = 0.2, solta = 0.4, vel = mov and 1 or 1.1, tAo = mov and R.saiMov or R.sai, ao = function()
		if not vivo(self.m) then return end; local t = os.clock(); self.m:SetAttribute("Rugiu", agora()); self.forte = t + R.dura; self.duro = t + R.dura; self.m:SetAttribute("RugidoAte", agora() + R.dura); self.c.animo = 1 + R.vel; task.delay(R.dura, function() if os.clock() >= (self.forte or 0) - 0.1 then self.c.animo = nil; self.m:SetAttribute("RugidoAte", nil) end end)
		if self.ajudar then self:ajudar() elseif self.H then for _, s in ipairs(self.H.membros) do if s ~= self and vivo(s.m) and self:longe(s.c.pos) < R.raio + 10 then s:animar() end end end
		for _, x in ipairs(self:emVolta(R.raio + 4 * c.k, true)) do Ef.acuar(x, R.dura) end
	end, fim = function() if self.m:GetAttribute("EmAtaque") == "RugidoDeComando" then self.m:SetAttribute("EmAtaque", nil) end end }); self.tGolpe = os.clock() + (mov and 1.2 or dur * 0.9)
end
function M:animar() local R = C.rugido; self.forte = os.clock() + R.dura; self.c.animo = 1 + R.vel; self.m:SetAttribute("RugidoAte", agora() + R.dura); task.delay(R.dura, function() if os.clock() >= (self.forte or 0) - 0.1 and self.m.Parent then self.c.animo = nil; self.m:SetAttribute("RugidoAte", nil) end end) end
local rOnda = RaycastParams.new(); rOnda.FilterType = Enum.RaycastFilterType.Exclude; rOnda.RespectCanCollide = true; rOnda.IgnoreWater = true
function M:garrar(mov, a, dir)                                                -- Garra Solar: a pata direita rasga o ar e a meia-lua de luz sai para a frente
	local c, G = self.c, C.garra; self:gasta("garra"); self.m:SetAttribute("EmAtaque", "GarraSolar"); self.m:SetAttribute("Garrando", agora()); local vel = mov and 1.05 or 1.2
	c:agir(mov and "GarraSolarMov" or "GarraSolar", { trava = not mov, vira = true, mistura = 0.12, vel = vel, solta = 0.2, tAo = mov and G.soltaMov or G.solta, ao = function()
		self.m:SetAttribute("EmAtaque", nil); if not vivo(self.m) then return end; local k = c.k; local f = c:frente(); local d = f; if a and vivo(a) then d = (raizDe(a).Position - c.pos) * XZ elseif dir then d = dir * XZ end; d = d.Magnitude > 0.1 and d.Unit or f; local g = math.clamp(math.atan2(f:Cross(d).Y, f:Dot(d)), -0.7, 0.7); d = CFrame.Angles(0, g, 0):VectorToWorldSpace(f)
		local o = c.pos + d * 11 * k + V(0, 4 * k, 0); local L = { self.m }; for _, x in ipairs(CS:GetTagged("ArmasCriatura")) do table.insert(L, x) end; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(L, q.Character) end end; rOnda.FilterDescendantsInstances = L
		local alc = G.alcance + 3 * k; local h = workspace:Raycast(o, d * alc, rOnda); if h then alc = math.max(3, (h.Position - o).Magnitude) end; self.m:SetAttribute("GarraDir", d); self.m:SetAttribute("GarraAlc", alc); self.m:SetAttribute("Garrou", agora()); local pegou = {}; local lt = V(-d.Z, 0, d.X)
		task.spawn(function() local x = 0; while x < alc do local dt = task.wait(); x = math.min(alc, x + G.vel * dt); if not vivo(self.m) then return end
			for _, y in ipairs(self:emVolta(alc + 20 * k, true)) do if not pegou[y] then local q = ponto(y, o); local v = (q - o) * XZ; local rr = raioDe(y); local fr = v:Dot(d); local alto = q.Y - c.pos.Y; if fr > -5 * k - rr and fr < x + rr + 0.5 and math.abs(v:Dot(lt)) < G.meia * k + rr and alto < 11 * k + rr and alto > -7 and not desviou(y) then
				pegou[y] = true; local res = self:ferir(y, C.golpe * G.fator, o); if res ~= "nada" and res ~= "perfeito" and vivo(y) then Ef.queimar(y, C.golpe * self.dano * G.brasa, G.queima, self.m, C.contraAnimal) end end end end end end)
	end, fim = function() if self.m:GetAttribute("EmAtaque") == "GarraSolar" then self.m:SetAttribute("EmAtaque", nil) end end }); self.tGolpe = os.clock() + (mov and 0.85 or 1.45)
end
function M:golpear(parado, nome)                                              -- patada de um lado, do outro, mordida
	local c = self.c; self.seguidos += 1; if not nome then local n = self.seguidos % 3; if rng:NextNumber() < 0.25 then n = rng:NextInteger(0, 2) end; nome = n == 0 and "Mordida" or n == 1 and "PatadaE" or "PatadaD"; if not parado then nome ..= "Mov" end end; local G = C.golpes[nome]; self.m:SetAttribute("EmAtaque", "Mordida"); self.m:SetAttribute("Golpe", nome)
	local vel = parado and 1.35 or 1.15; local dur = c:agir(nome, { trava = parado, vira = true, vel = vel, mistura = 0.1, solta = 0.15, tAo = G[1], ao = function()
		if self.m:GetAttribute("EmAtaque") == "Mordida" then self.m:SetAttribute("EmAtaque", nil) end; if not vivo(self.m) then return end; local k, f = c.k, c:frente(); local lt = V(-f.Z, 0, f.X); local o = c.pos + f * 13 * k + V(0, 4 * k, 0); local fez
		for _, a in ipairs(self:emVolta(26 * k + 5, self.carona ~= nil)) do local q = ponto(a, o); local rr = raioDe(a); local v = (q - c.pos) * XZ; local fr = v:Dot(f); local alto = q.Y - c.pos.Y; if fr > 3 * k and fr < G[2] * k + rr and math.abs(v:Dot(lt)) < G[3] * k + rr and alto < 15 * k + rr and alto > -6 and not desviou(a) then if self:ferir(a, C.golpe, o) ~= "nada" then fez = true end end end
		if fez then self.m:SetAttribute("Acertou", agora()) end
	end }); self.tGolpe = os.clock() + dur * 0.92 + entre(C.intervalo); return dur
end

-- ------------------------------------------------------------------ Arrancada de Campo Aberto
function M:campoAberto()                                                      -- sem arvore, construcao, pedra ou barranco em 15 studs (conferido 2 vezes por s)
	if os.clock() < (self.tCampo or 0) then return self.campo end; self.tCampo = os.clock() + 0.5; local p = self.c.pos; local R = C.arranca.raio
	local L = { workspace.Terrain }; for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(L, x) end end; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(L, q.Character) end end; for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do table.insert(L, m) end; lvA.FilterDescendantsInstances = L
	local ok = #workspace:GetPartBoundsInRadius(p + V(0, 5, 0), R, lvA) == 0; if ok then local f = self.c:frente(); for _, d in ipairs({ f * R, CFrame.Angles(0, 0.7, 0):VectorToWorldSpace(f) * R, CFrame.Angles(0, -0.7, 0):VectorToWorldSpace(f) * R }) do local y = Corpo.chao(p + d, 9, 18); if not y or math.abs(y - p.Y) > 7 then ok = false break end end end
	self.campo = ok; return ok
end
function M:rumoAoFoco() local a = self.foco; if not a then return false end; if not self.montada then return a == (self.alvo or self.presa) end; local r = raizDe(a); local v = r and (r.Position - self.c.pos) * XZ; return v ~= nil and v.Magnitude < 160 and v.Magnitude > 1 and v.Unit:Dot(self.c:frente()) > 0.7 end
function M:corrida(base, quer, dt)                                            -- velocidade agora: base, ou a arrancada enquanto houver campo e folego
	local A = C.arranca; local pode = quer and not self.c.nadando and self.c.k >= 0.6 and self:campoAberto() and self.energia > (self.arrancando and 2 or A.min); if pode ~= (self.arrancando or false) then self.arrancando = pode or nil; self.m:SetAttribute("Arrancada", pode or nil); if pode and self.est ~= "montado" and self.c:livre() and self.c.vel < 6 then self.tArr = os.clock() end end
	if pode then self.energia = math.max(0, self.energia - A.gasto * (self:rumoAoFoco() and A.foco or 1) * dt); return base * A.vezes end; return base
end

-- ------------------------------------------------------------------ comecos de estado
function M:cacando() return self.roubo ~= nil and self.roubo > os.clock() and self.ladrao ~= nil and vivo(self.ladrao) end                -- atras de quem levou o ovo
local CALMAS = { OlharEmVolta = true, LamberPata = true, Bocejar = true, Espreguicar = true, Sacudir = true, Cocar = true, Farejar = true, Rosnar = true, RugidoCalmo = true }
function M:desperta() local x = self.c.acao; if x and CALMAS[x.nome:gsub("_Filhote", "")] then self.c:largar(0.12) end end      -- susto: larga na hora o que fazia com calma
function M:atacar(a, so) self:desperta(); self:estado("luta"); self:postura(nil); self.presa = nil; self.c.come = nil; self.alvo = a; self.solo = so or nil; self.sumiu = 0; self.sub = "vai"; self.tLuta = os.clock(); self.perto, self.tPerto = 1e9, os.clock(); self.longeD = nil; self.nSeg = 0; self.ordem = nil; self.c.calmo = "Repouso"; self:focar(a); if not self.c:livre() and not self.c.acao.trava then self.c:largar() end end
function M:voltar() self.roubo, self.ladrao, self.solo, self.alvo, self.presa = nil, nil, nil, nil, nil; self.raiva = {}; self.c.caca, self.c.come, self.foco = nil, nil, nil; if self.arrancando then self.arrancando = nil; self.m:SetAttribute("Arrancada", nil) end; self:estado("bando"); self.ordem = nil; if self.H then self.H:recebeu(self) end end
function M:avisar(a) self:desperta(); self:postura(nil); self:estado("aviso"); self.alvo = a; self.avisou = nil; self.nAviso = 0 end
function M:fugir(p, vel) self:desperta(); self:estado("foge"); self:postura(nil); self.ordem = nil; self.c.calmo = "Repouso"; self:rumar(p); self.vFuga = vel end
function M:cacar(a, ang) self:desperta(); self:estado("caca"); self:postura(nil); self.presa = a; self.ordem = nil; self.sub = "chega"; self.ang = ang; self.c.calmo = "Repouso"; self.tCaca = os.clock(); self.rota = nil; self.viu = nil end
function M:rumar(d) self.destino = d; local L = self.H and self.H.mapa:rota(self.c.pos, d); self.rota = L or { d } end
function M:seguir(vel, modo) local L = self.rota; while #L > 1 and self:longe(L[1]) < 10 do table.remove(L, 1) end; self.c:ir(L[1], vel, modo); return self:longe(self.destino) end      -- anda pela rota; devolve a distancia ate o fim

-- ------------------------------------------------------------------ o que ele faz parado no lugar dele: dormir, lamber a pata, vigiar, beber, brincar, comer
local FAZ = {}
function FAZ.descansa(s, o, t)
	local c, f = s.c, s.faz; if not f and o.olha and not c.postura then c:parar(o.olha); s.faz = { ate = t + 2.6 } return end      -- chegou: vira para fora do grupo antes de deitar
	if f and t < f.ate then if f.p then if s:longe(f.p) < 1.5 or c.preso > 1 then f.ate = 0; c:parar() else c:ir(f.p, f.v) end end return end; if not c:livre() then return end
	local r = rng:NextNumber(); s.faz = { ate = t + 5 }; f = s.faz; local P = c.postura; c.calmo = "Repouso"
	if P == "Dormir" then if r < 0.75 then f.ate = t + rng:NextNumber(14, 34) else s:postura("Deitado"); f.ate = t + rng:NextNumber(6, 12) end return end
	if P == "Deitado" then
		if r < 0.36 then f.ate = t + rng:NextNumber(8, 18) elseif r < 0.58 then c:agir("LamberPata", { trava = true, mistura = 0.4, solta = 0.4 }); f.ate = t + 7 elseif r < 0.86 and s.papel ~= "lider" then s:postura("Dormir"); f.ate = t + rng:NextNumber(20, 44) else s.preguica = true; s:postura(nil); f.ate = t + 3.4 end return
	end
	if P == "Sentado" then if r < 0.5 then f.ate = t + rng:NextNumber(8, 18) else s:postura(r < 0.8 and "Deitado" or nil); f.ate = t + rng:NextNumber(6, 12) end return end
	c:parar(); if s.preguica then s.preguica = nil; c:agir(r < 0.6 and "Espreguicar" or "Bocejar", { trava = true, mistura = 0.35, solta = 0.4 }); f.ate = t + 6 return end
	if (s.papel == "filhote" or s.papel == "jovem") and r < 0.62 then           -- os novos brincam: correm em volta, pulam e param de repente
		if r < 0.14 then c:agir("Pulo", { trava = true, mistura = 0.2, solta = 0.4, vel = 1.15 }); f.ate = t + 3 return end; local a = rng:NextNumber(0, 6.28); f.p = o.p + V(math.cos(a), 0, math.sin(a)) * rng:NextNumber(5, 14); f.v = (rng:NextNumber() < 0.6 and 13 or 5) * math.max(0.7, c.k); f.ate = t + 5; if not s.H:cabe(f.p, 3, s) then f.p = nil; f.ate = t + 0.5 end return
	end
	if r < 0.24 then c.calmo = "RepousoRelaxado"; f.ate = t + rng:NextNumber(6, 12) elseif r < 0.36 then c:agir("OlharEmVolta", { trava = true, mistura = 0.35, solta = 0.4 }) elseif r < 0.44 then c:agir("Farejar", { trava = true, mistura = 0.35, solta = 0.4 }) elseif r < 0.5 then c:agir("Sacudir", { trava = true, mistura = 0.2, solta = 0.3 })
	elseif r < 0.55 and s.papel == "lider" and t > (s.H.tRuge or 0) then s.H.tRuge = t + 160; c:agir("Rugido", { trava = true, mistura = 0.35, solta = 0.4, vel = 0.9 }) elseif r < 0.72 then s:postura("Sentado"); f.ate = t + rng:NextNumber(9, 18) else s:postura("Deitado"); f.ate = t + rng:NextNumber(9, 20) end
end
function FAZ.vigia(s, o, t)                                                   -- no alto ou ao lado do ninho: olha longe, quase sempre sentado
	local c, f = s.c, s.faz; if f and t < f.ate or not c:livre() then return end; local r = rng:NextNumber(); s.faz = { ate = t + rng:NextNumber(8, 18) }; if c.postura then if r < 0.3 then s:postura(nil); s.faz.ate = t + 3 end return end
	if o.olha and s.t0olha ~= o then c:parar(o.olha); if math.abs(c.w) > 0.05 or s:longe(o.olha) > 1 and ((o.olha - c.pos) * XZ).Unit:Dot(c:frente()) < 0.93 then s.faz.ate = t + 0.4 return end; s.t0olha = o end; c:parar(); if r < 0.6 then s:postura("Sentado") elseif r < 0.8 then c:agir("OlharEmVolta", { trava = true, mistura = 0.35, solta = 0.4 }) else c.calmo = "Repouso" end
end
function FAZ.bebe(s, o, t) local c = s.c; c:parar(o.olha); c.calmo = "Repouso"; if c:livre() and t > (s.tBebe or 0) and math.abs(c.w) < 0.05 then s.tBebe = t + 6 + rng:NextNumber(1, 5); c:agir("Beber", { trava = true, mistura = 0.4, solta = 0.3 }) end end
function FAZ.come(s, o, t) local c = s.c; c:parar(o.olha); c.calmo = "Repouso"; if c:livre() and t > (s.tBebe or 0) and math.abs(c.w) < 0.06 then s.tBebe = t + 6.6 + rng:NextNumber(0, 2); c:agir("Comer", { trava = true, mistura = 0.35, solta = 0.3 }) end end
function FAZ.olha(s, o) if s.c.postura and o.levanta then s:postura(nil) return end; s.c.calmo = "Repouso"; s.c:parar(not s.c.postura and o.olha or nil) end

local E = {}; M.E = E
function E.bando(s)
	local o, c, t = s.ordem, s.c, os.clock(); if not o then c:parar(); return end; if not c:livre() and c.acao.trava and not o.urgente then return end; local d = s:longe(o.p)
	if o.recua and (o.espera or 0) <= 0 then c.recua = { resta = o.recua }; o.recua = nil end; if c.recua then return end
	if o.tipo == "guia" then c.calmo = "Repouso"; if c.postura then s:postura(nil) return end; if o.espera then c:parar() return end; if s:seguir(o.vel) < 9 then s.H:chegou() end; if c.preso > 3 then c.preso = 0; s.H:chegou(true) end return end      -- o lider leva o bando
	if o.tipo == "segue" then c.calmo = "Repouso"; if o.p0 and d > 5 then if c.postura then s:postura(nil) return end; c:ir(o.p, o.vel) else c:parar() end return end
	if s.noLugar and d < 11 + (o.solto or 0) or d < 2.4 then
		if not s.noLugar then s.noLugar = true; s.faz = nil; c:parar() end; if c.nada then c.nada = nil end; FAZ[o.faz or "descansa"](s, o, t)
	else
		s.noLugar = false; s.faz = nil; if c.postura then s:postura(nil) return end; c.calmo = "Repouso"; local v = o.vel or d > 60 and C.trotar or C.andar; v *= c.k < 0.7 and 0.85 or 1
		if d > 50 then if s.destino ~= o.p or not s.rota then if s.c:na() then s.destino = o.p; s.rota = { o.p } else s:rumar(o.p) end end; s:seguir(v) else c:ir(o.p, math.min(v, 1.2 + d * 0.9)) end
		if c.preso > 3.2 then c.preso = 0; s.presoN = (s.presoN or 0) + 1; o.p = s.H:vaga(s, s.H.lugar) or c.pos; s.rota = nil; if s.presoN > 3 then s.presoN = 0; o.p = c.pos end end
	end
end
function E.aviso(s)                                                          -- encara, rosna baixo, mostra os dentes; quem insiste ouve o rugido
	local a, c = s.alvo, s.c; if not s:pode(a) then s:voltar() return end; local r = raizDe(a); local v = (r.Position - c.pos) * XZ; c:parar(r.Position); c.calmo = "Rosnado"
	if c:livre() and (s.nAviso == 0 or os.clock() > (s.tAv or 0)) and (v.Unit:Dot(c:frente()) > 0.9 or s.t > 2.2) then
		s.nAviso += 1; local n = s.nAviso; local nome = n % 2 == 1 and "Ameaca" or "Alerta"; s.m:SetAttribute("Avisou", agora()); local dur = c:agir(nome, { trava = true, vira = true, mistura = 0.3, solta = 0.3 }); s.tAv = os.clock() + dur + 1.4; if n == 1 then task.delay(dur * 0.8, function() s.avisou = s.avisou or os.clock() end) end
	end
end
function E.foge(s)
	local d = s:seguir(s.vFuga or 17); local c = s.c; if d < 14 or c.preso > 4 then c.preso = 0; c:parar(s.H and s.H.alvo and vivo(s.H.alvo) and raizDe(s.H.alvo).Position or nil); s.rota = { c.pos }; s.destino = c.pos end
end

-- ------------------------------------------------------------------ caca: chega abaixado, arranca, salta. Presa que escapa cansa o leao
function E.caca(s, dt)
	local a, c, t, K, H = s.presa, s.c, os.clock(), C.caca, s.H; if c.salto then return end; local gente = a and a:FindFirstChildOfClass("Humanoid") ~= nil
	if not (a and s:pode(a)) then if a and a.Parent and not gente and not vivo(a) then H:abateu(a, s) else H:cacaFim(false) end return end
	local r = raizDe(a); local v = (r.Position - c.pos) * XZ; local d = v.Magnitude; local n = d > 0.5 and v.Unit or c:frente(); local f = n:Dot(c:frente()); local k = c.k; local db = d - 13 * k - raioDe(a); if not c:livre() and c.acao.trava then return end
	if ((r.Position - H.centro) * XZ).Magnitude > H.raio + 90 or c.preso > 4 then c.preso = 0; H:cacaFim(false) return end
	if s.sub == "cansa" then c:parar(); if t > s.tCansa then H:cacaFim(false) end return end
	if s.sub == "chega" then
		s.m:SetAttribute("Espreita", d < K.espreita + 20 or nil); local foge = a:GetAttribute("Fugindo") or (r.AssemblyLinearVelocity * XZ).Magnitude > 17 or a:GetAttribute("Estado") == "foge"
		if H.arranca or d < K.dispara + 10 * k or foge and d < K.espreita * 0.8 then if gente then H:deuBote(a) return end; H.arranca = true; s.sub = "corre"; s.tCorre = t; c.modo = nil; s:focar(a) return end; if t - s.tCaca > 75 or d > K.acha + 40 or foge and d > K.espreita and t - s.tCaca > 8 and s.viu then H:cacaFim(false) return end; if d < K.espreita then s.viu = true end      -- presa que ja corria de outra coisa nao estraga a cacada; a que fugiu do leao, sim
		local alvo = r.Position - CFrame.Angles(0, s.ang or 0, 0):VectorToWorldSpace(n) * (K.dispara * 0.8); if d > K.espreita then if s.destino == nil or not s.rota or (s.destino - r.Position).Magnitude > 40 then s:rumar(r.Position) end; s:seguir(d > K.espreita + 30 and C.trotar or C.andar * 1.2) else s.rota = nil; c:ir(alvo, C.espreitar * (d > 48 and 1 or 0.8), "furtivo") end return
	end
	-- corre
	if t - s.tCorre > K.corre or d > K.longe or s.energia < 3 and d > 40 then s.sub = "cansa"; s.arrancando = nil; s.m:SetAttribute("Arrancada", nil); c:parar(); local dur = c:agir("Cansado", { mistura = 0.6, trava = true, solta = 0.4 }); s.tCansa = t + dur + 0.5 return end
	if c:livre() and t > s.tGolpe then
		if s:pronto("salto") and d > 17 * k and d < C.salto.ate + 8 and f > 0.9 and t > (s.tLinha or 0) then s.tLinha = t + 0.25; local q = s:pousoEm(a); q = q and c:podeSaltar(q, r.Position); if q then s:saltar(q, a) return end end
		if db < 4 * k and f > 0.5 then s:golpear(false) return end
	end
	local vm = s:corrida(C.correr, true, dt); c:ir(r.Position + (a.PrimaryPart and a.PrimaryPart.AssemblyLinearVelocity or V()) * XZ * math.min(0.4, d / 60), db < 1 and math.max(6, (a.PrimaryPart and a.PrimaryPart.AssemblyLinearVelocity or V()):Dot(n)) or vm)
end
-- alvo montado: o animal embaixo dele e quem esta ao alcance; quem monta fica na lista de raiva para quando descer
local function leva(m, a) local p = m and a and m:GetAttribute("CavaleiroUserId") and Players:GetPlayerFromCharacter(a); return p ~= nil and p ~= false and m:GetAttribute("CavaleiroUserId") == p.UserId end
local function montaria(a) local h = a:FindFirstChildOfClass("Humanoid"); if not (h and h.Sit) then return nil end; for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:IsDescendantOf(workspace) and leva(m, a) then return m end end; return nil end
function E.luta(s, dt)
	local a, c, t = s.alvo, s.c, os.clock(); local k = c.k; if c.salto then return end; local H = s.H
	if s.tonto then c:parar(); if t < s.tonto then return end; s.tonto = nil; s.m:SetAttribute("Tonto", nil) end
	local caca = s:cacando(); c.nada = true; c.caca = caca or nil; if caca and a ~= s.ladrao and not leva(a, s.ladrao) and s:pode(s.ladrao) then s.alvo = s.ladrao; a = s.alvo end
	if t > (s.tTroca or 0) and not caca then s.tTroca = t + 1; local b = s.ultBateu; if b and b ~= a and t - s.ultDano < 2 and s:pode(b) and s:longe(raizDe(b).Position) < 34 and rng:NextNumber() < 0.45 then s.alvo = b; a = b end end
	if not (a and s:pode(a)) then local n = s:comRaiva(); if n then s.alvo = n return end; s:voltar() return end
	if t > (s.tMont or 0) then s.tMont = t + 0.5; local mt = montaria(a); if mt and mt ~= s.m then s.raiva[mt], s.raiva[a] = t + 20, math.max(s.raiva[a] or 0, t + 20); if s:pode(mt) then s.alvo = mt; a = mt end end end
	local r = raizDe(a); local v = (r.Position - c.pos) * XZ; local d = v.Magnitude; local n = d > 0.5 and v.Unit or c:frente(); local f = n:Dot(c:frente())
	if H and not caca and (((r.Position - H.centro) * XZ).Magnitude > H.raio + C.folga or s.solo and os.clock() - s.tLuta > 5 and math.min(d, H.ninho and ((r.Position - H.ninho.c0) * XZ).Magnitude or d) > C.calma or c.boia and not c.nada) then s:voltar() return end; if H and caca and H.ninho and ((r.Position - H.ninho.c0) * XZ).Magnitude > C.ninho.salvo + 8 then s:voltar() return end
	if enxerga(s, a) then s.sumiu = 0 else s.sumiu += dt; if s.sumiu > (caca and C.roubo.perde or C.perde) and not s.comp then s:voltar() return end end
	if not c.nada then local _, y = Corpo.livreEm(r.Position, k); if y and Corpo.fundo(r.Position, y) > C.aguaMax * k then s.naAgua = (s.naAgua or 0) + dt; if s.naAgua > 5 and d > 20 then s.naAgua = 0; s:voltar() return end else s.naAgua = 0 end end      -- foi para a agua funda: ele nao entra
	s.m:SetAttribute("UltimoCombate", agora()); local rr = raioDe(a); local q = ponto(a, c:lugar(12)); local db = ((q - c.pos) * XZ).Magnitude - rr - 13.5 * k      -- quanto falta para as patas alcancarem
	if s.aberto and t < s.aberto then c:parar(r.Position) return end; if a:GetAttribute("Petrificado") then s.tPerto = t end
	-- correu demais atras de alguem: leao cansa e desiste (menos atras do ovo ou defendendo o dono)
	if not caca and not s.comp then if d > 34 then s.longeD = (s.longeD or 0) + dt; if s.longeD > C.corridaMax then s.longeD = nil; s:voltar() return end else s.longeD = math.max(0, (s.longeD or 0) - dt * 2) end end
	local solto = c:livre() and t > s.tGolpe; local seco = not c.nadando; if not c:livre() and c.acao.trava then return end; local mov = math.abs(c.vel) > 4
	if solto and seco and not caca and s:pronto("rugido") and t - s.tLuta > 1 and d > 17 * k and d < 60 and f > 0.4 and t > (s.H and s.H.tRugiu or 0) and ((s.H and s.H:lutando() >= 2) or s.m:GetAttribute("Vida") < s.m:GetAttribute("VidaMax") * 0.7) then if s.H then s.H.tRugiu = t + 14 end; s:rugir(mov or d < 26) return end
	local vez = not H or H:vez(s, a); if s.sub == "sai" and (t > s.tSai or d > 32 * k + 6) then s.sub = "vai"; s.nSeg = 0 end
	if H and vez and not caca and s.sub == "vai" and d < 46 and t > (s.tFlanco or 0) then      -- 29/12: um vem pela frente, o outro da a volta
		local p, g, frente = H:cerco(s, a, 20 * k + 6); if p and not frente and g > 0.7 then s.iniFl = s.iniFl or t; if t - s.iniFl < 3 then s.tPerto = t; c:ir(p, C.trotar * 1.25) return end; s.tFlanco = t + 4 end; s.iniFl = nil
	end
	if vez and s.sub ~= "sai" and solto and (not H or H.quemBote == s or t > (H.tBote or 0)) then      -- nunca dois golpes juntos: da tempo de escapar
		if seco and d > 19 * k and d < C.salto.ate + 13 * k and f > 0.8 and s:pronto("salto") and s.sumiu == 0 and t > (s.tLinha or 0) then s.tLinha = t + 0.35; local p = s:pousoEm(a); p = p and c:podeSaltar(p, r.Position); if p then s.tPerto = t; if s.comp and s.aoSaltar then s.aoSaltar() end; if H then H.quemBote, H.tBote = s, t + 1.6 end; s:saltar(p, a) return end end
		if seco and db > 1.5 and db < C.garra.alcance - 1 and f > 0.86 and s:pronto("garra") and s.sumiu == 0 then s.tPerto = t; if H then H.quemBote, H.tBote = s, t + 1.2 end; s:garrar(mov, a) return end
		if db < 3.2 * k + c.vel * 0.12 and f > 0.6 then s.nSeg += 1; if H then H.quemBote, H.tBote = s, t + 0.9 end; s:golpear(c.vel < 4 and db < 2 and rng:NextNumber() < 0.45); if s.nSeg >= 3 and not caca then s.sai0 = true end return end
	end
	if s.sai0 and c:livre() then s.sai0 = nil; s.sub = "sai"; s.tSai = t + rng:NextNumber(1.1, 1.9); s.ladoRod = rng:NextNumber() < 0.5 and 1 or -1; if H then H:solta(s) end end
	if s.sub == "sai" then s.tPerto = t; c:ir(r.Position + CFrame.Angles(0, 0.75 * s.ladoRod, 0):VectorToWorldSpace(-n) * (30 * k + 6), C.trotar * 1.2) return end      -- golpeou: sai em arco, sem dar as costas parado
	if not vez and not caca then s.tPerto = t; s.ladoRod = s.ladoRod or (rng:NextNumber() < 0.5 and 1 or -1); if c.preso > 0.8 then c.preso = 0; s.ladoRod = -s.ladoRod end; if d < 44 then local R = 25 * k + 5; local p, g; if H then p, g = H:cerco(s, a, R) end; if p and g < 0.3 and math.abs(d - R) < 6 then c:parar(r.Position) else c:ir(p or r.Position + CFrame.Angles(0, 0.7 * s.ladoRod, 0):VectorToWorldSpace(-n) * R, (p and g > 0.6 or d < R * 0.75) and C.trotar or 9.5) end return end end      -- espera a vez rodando em volta
	if db < s.perto - 2 or db < 6 then s.perto, s.tPerto = db, t elseif t - s.tPerto > (caca and 40 or 10) and not s.comp then s:voltar() return end      -- nao consegue chegar: desiste
	if db < 0.8 and f > 0.3 then c:parar(r.Position) else
		local base = caca and (c.nadando and C.roubo.nadar or C.roubo.correr) or s.comp and s.idade.vel or C.correr; local vm = c.nadando and math.min(base, C.roubo.nadar) or s:corrida(base, d > 26, dt); local p = r.Position; if caca and db > 8 then p += r.AssemblyLinearVelocity * XZ * math.min(C.roubo.corta, db / vm) end      -- corta a frente do ladrao
		c:ir(p, caca and db > 8 and vm or math.min(vm, math.max(5, (r.AssemblyLinearVelocity * XZ):Dot(n)) + math.sqrt(40 * math.max(0, db - 0.6))))      -- encosta mesmo em quem esta correndo
	end
	if c.preso > 5 then c.preso = 0; if not caca and not s.comp then s:voltar() end end
end
function E.morto() end

function M:pedra() local p = self.m:GetAttribute("Petrificado"); if not p then return false end; if agora() > p then self.m:SetAttribute("Petrificado", nil) return false end; self.c:parar(); self.c.vel = 0; return true end      -- virou pedra (Olhar do Basilisco): nao se mexe
function M:folego(dt) if self.energia < self.eMax and not self.arrancando then self.energia = math.min(self.eMax, self.energia + self.eSeg * dt) end; local e = math.floor(self.energia); if e ~= self.eDito then self.eDito = e; self.m:SetAttribute("Energia", e) end; if self.foco and (os.clock() > (self.tFoco or 0) or not vivo(self.foco)) then self.foco = nil; if self.aoFocar then self:aoFocar(nil) end end end
function M:pensar(dt)                                                        -- chamado ~10x por s
	self.t += dt; if self.est == "morto" or self:pedra() then return end; self:folego(dt); if self.arrancando and self.est ~= "luta" and self.est ~= "caca" then self.arrancando = nil; self.m:SetAttribute("Arrancada", nil) end
	local t = os.clock(); for a, ate in pairs(self.raiva) do if t > ate or not a.Parent then self.raiva[a] = nil end end; local lt = self.m:GetAttribute("LentidaoAte"); self.c.fatorVel = lt and lt > agora() and 1 - math.clamp(self.m:GetAttribute("LentidaoControle") or 0, 0, 0.6) or 1
	if t - self.ultDano > C.regenEspera and self.est ~= "luta" then local v, m = self.m:GetAttribute("Vida"), self.m:GetAttribute("VidaMax"); if v < m then v = math.min(m, v + m * C.regen * dt); self.m:SetAttribute("Vida", v); if v >= m then self.bateu = {} end end end
	E[self.est](self, dt)
end
return M
