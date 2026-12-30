-- Leao_Mundo/Companheiro (27/12): o Leao do jogador. O mesmo corpo e os mesmos golpes do selvagem (IA), com outra cabeca: segue o dono, defende (regra 19),
-- descansa, recebe carinho, carrega o dono e usa os poderes quando ele manda. Nunca comeca briga sozinho.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local V = Vector3.new; local XZ = V(1, 0, 1)
local C = require(script.Parent.Config); local K = require(script.Parent.CfgJogador); local IA = require(script.Parent.IA); local Ef = require(script.Parent.Efeitos); local Obst = require(game:GetService("ServerScriptService"):WaitForChild("Obstaculos_Mapa"))
local U = IA.util; local agora, dono, raizDe, vivo = U.agora, U.dono, U.raizDe, U.vivo; local Mira = require(game:GetService("ServerScriptService"):WaitForChild("MiraAnimais"))
local P = {}                                                                 -- o que o do jogador faz diferente
local E = {}
local function pvp() return workspace:GetAttribute("PvPAtivo") == true end
function P:raizDono() local c = self.plr.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); return h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") or nil end

-- ------------------------------------------------------------------ quem ele pode ferir
function P:pode(a)
	if a == self.m or not vivo(a) or a == self.plr.Character or dono(a) == self.plr.UserId then return false end; local r = raizDe(a); if not r or U.segura(r.Position) then return false end
	if Players:GetPlayerFromCharacter(a) then return not a:GetAttribute("Protegido") and (pvp() or self.raiva[a] ~= nil) end
	if not a:FindFirstChild("ReceberDano") then return false end; return dono(a) == nil or pvp() or self.raiva[a] ~= nil
end
function P:emVolta(r, todos)
	if not self.montada then return IA.emVolta(self, r, todos) end; local L = {}
	for _, q in ipairs(Players:GetPlayers()) do if q.Character and self:pode(q.Character) and (raizDe(q.Character).Position - self.c.pos).Magnitude < r then table.insert(L, q.Character) end end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and (a:GetPivot().Position - self.c.pos).Magnitude < r + 8 and self:pode(a) then table.insert(L, a) end end; return L
end
function P:pronto(n) return self.idade.poderes[n] == true and IA.pronto(self, n) end
function P:gasta(n) IA.gasta(self, n); self.m:SetAttribute("Pronto_" .. n, agora() + C[n].recarga * self.fRec) end
function P:ajudar()                                                          -- Rugido de Comando: o dono sempre; os outros por perto so quando a luta entre jogadores esta desligada
	local R = C.rugido; for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; local r = ch and ch:FindFirstChild("HumanoidRootPart"); if r and (q == self.plr or not pvp()) and (r.Position - self.c.pos).Magnitude < R.raio + 6 * self.c.k then Ef.animar(ch, R.dura, R.vel) end end
end
function P:aoFocar(a) self.m:SetAttribute("Foco", nil); local v = self.m:FindFirstChild("FocoAlvo") or Instance.new("ObjectValue"); v.Name = "FocoAlvo"; v.Value = a; v.Parent = self.m end      -- so a tela do dono desenha a marca

-- ------------------------------------------------------------------ defesa do dono
function P:atacar(a) if self.montada or not self.idade.luta or self.est == "caido" or self.est == "nasce" or os.clock() < (self.ignoraAte or 0) or not self:pode(a) then return end; IA.atacar(self, a); self.m:SetAttribute("Defendendo", true) end
function P:defender(a) if not a or a == self.m or not self.idade.luta or os.clock() < (self.ignoraAte or 0) then return end; self.raiva[a] = os.clock() + 25; if self:pode(a) and not (self.est == "luta" and self.alvo and self:pode(self.alvo)) then self:atacar(a) end end
function P:voltar() self.alvo = nil; self.sub = nil; self.sai0 = nil; if self.arrancando then self.arrancando = nil; self.m:SetAttribute("Arrancada", nil) end; self.m:SetAttribute("Defendendo", nil); if self.est ~= "caido" and not self.montada then self:estado("segue") end end
function P:parar(seg) self.raiva = {}; self.ignoraAte = os.clock() + (seg or 12); if self.est == "luta" then self:voltar() end end
function P:morrer()                                                          -- derrotado: fica caido; depois descansa no Refugio
	local m = self.m; if self.c.salto then local z = self.c.salto; if z.f then z.f:Stop(0.2) end; self.c.salto = nil; self.c.acao = nil; m:SetAttribute("NoAr", nil); local y = select(1, self.c:nivel(self.c.pos, 6, 40)); if y then self.c.pos = V(self.c.pos.X, y, self.c.pos.Z) end end; self.raiva = {}; m:SetAttribute("Vida", 1); m:SetAttribute("Defendendo", nil); if self.aoCair then self.aoCair(self) end
	self:estado("caido"); m:SetAttribute("EmAtaque", nil); self.c:parar(); m:SetAttribute("Incapacitado", true); self.c.postura = nil; self:postura("Deitado")
end

-- ------------------------------------------------------------------ lugar livre perto do dono
function P:lugar(hrp)
	local k = self.c.k; local tr = -hrp.CFrame.LookVector * XZ; tr = tr.Magnitude > 0.05 and tr.Unit or V(0, 0, 1); local fora = { workspace.Terrain, self.m }; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(fora, q.Character) end end
	local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = fora; local antes = self.c.nada; self.c.nada = true; local mel
	for _, raio in ipairs({ 5 + 13 * k, 9 + 18 * k, 14 + 26 * k }) do
		for i = 0, 11 do
			local a = (i % 2 == 0 and 1 or -1) * math.ceil(i / 2) * math.pi / 6; local q = hrp.Position + CFrame.Angles(0, a, 0):VectorToWorldSpace(tr) * raio; local y = self.c:nivel(V(q.X, hrp.Position.Y, q.Z), 9, 30)
			if y and math.abs(y - hrp.Position.Y) < 24 then
				local p = V(q.X, y, q.Z); local d = ((hrp.Position - p) * XZ).Unit; local ok = true
				for _, f in ipairs({ 9, -8 }) do local g = self.c:nivel(p + d * f * k, 6, 12); if not g or math.abs(g - y) > 1.5 + 3 * k then ok = false; break end end
				for _, f in ipairs({ 11, 5, -1, -7 }) do ok = ok and Obst.livre(p + d * f * k + V(0, 1.4 + 6 * k, 0), 4 * k) end
				if ok and #workspace:GetPartBoundsInBox(CFrame.lookAt(p, p + d) * CFrame.new(0, 1.4 + 6.6 * k, 0), V(9 * k, 10 * k, 28 * k), lv) == 0 then mel = { p, d }; break end
			end
		end; if mel then break end
	end; self.c.nada = antes; return mel
end
function P:por(p, d) local c = self.c; c.pos = p; c.vel = 0; c.w = 0; c.preso = 0; c.assentou = nil; c.yaw = math.atan2(-d.X, -d.Z); c:parar() end
function P:junto() local h = self:raizDono(); if not h or os.clock() < (self.tJunto or 0) then return false end; self.tJunto = os.clock() + 1.5; local q = self:lugar(h); if not q then return false end; self:por(q[1], q[2]); return true end

-- ------------------------------------------------------------------ o que ele esta fazendo
function E.segue(s, dt)
	local c = s.c; local k = c.k; local h = s:raizDono(); c.nada = true; c.direto = nil; c.giro = 1.25; if not h then c:parar() return end
	local v = (h.Position - c.pos) * XZ; local d = v.Magnitude; if d > 150 or math.abs(h.Position.Y - c.pos.Y) > 60 then s:junto() return end
	local perto = 5 + 13 * k; local folga = 3 + 5 * k; local vo = (h.AssemblyLinearVelocity * XZ).Magnitude
	if c.postura == "Sentado" and s.quieto > 70 and c:livre() then s:postura("Deitado") end
	if d > perto + folga or s.andando and d > perto + 1 then
		s.quieto = 0; if c.postura then s:postura(nil) end; if not c:livre() and c.acao.trava then return end; s.andando = true; c.calmo = "Repouso"
		c:ir(h.Position - v.Unit * perto * 0.92, d > perto + 16 and s.idade.vel or math.clamp(vo + (d - perto) * 0.6, C.andar * math.max(k, 0.5), s.idade.vel)); if c.preso > 3.2 then c.preso = 0; s.falhas = (s.falhas or 0) + 1; if s.falhas > 1 then s.falhas = 0; s:junto() end end
	else
		s.andando = false; s.quieto = vo > 1 and 0 or (s.quieto or 0) + dt; local f = d > 1 and v.Unit:Dot(c:frente()) or 1; if c.postura then return end
		if d < perto - 3 * k and vo > 2 and f > 0.2 then c:parar(h.Position) return end; c:parar(f < 0.35 and h.Position or nil); c.calmo = s.quieto > 6 and not c.nadando and "RepousoRelaxado" or "Repouso"; if c.nadando or not c:livre() then return end      -- parado: olha em volta, senta; depois deita
		if s.quieto > 70 then s:postura("Deitado") elseif s.quieto > 26 then s:postura("Sentado") elseif s.quieto > 9 and os.clock() > (s.tMania or 0) then s.tMania = os.clock() + 9; c:agir(math.random() < 0.5 and "OlharEmVolta" or "Farejar", { trava = false, mistura = 0.35, solta = 0.4 }) end
	end
end
function E.descanso(s) s.c:parar(); local h = s:raizDono(); if h and (h.Position - s.c.pos).Magnitude > 95 then s:postura(nil); s:estado("segue") end end
function E.caido(s) s.c:parar() end
function E.carinho(s)                                                        -- vira para o dono, cheira a mao dele e senta ali do lado
	local h = s:raizDono(); if not h then s:estado("segue") return end; local c = s.c; local v = (h.Position - c.pos) * XZ
	if not s.sub then c.calmo = "Repouso"; c:parar(h.Position); if v.Magnitude < 1 or v.Unit:Dot(c:frente()) > 0.85 or s.t > 2.5 then s.sub = "cheira"; c:parar(); c:agir("Farejar", { trava = true, mistura = 0.4, solta = 0.4 }) end
	elseif s.sub == "cheira" and c:livre() then s.sub = "senta"; s:postura("Sentado"); s.tSenta = os.clock() + 7 elseif s.sub == "senta" and os.clock() > s.tSenta then s.quieto = 30; s.est = "segue"; s.m:SetAttribute("Estado", "segue"); s.sub = nil end
end
function E.nasce(s)                                                          -- deitado na casca, levanta, olha para o dono e da o primeiro rosnado
	local c = s.c; local h = s:raizDono(); if not s.sub then s.sub = "dorme"; s:postura("Deitado") elseif s.sub == "dorme" and s.t > 2.4 then s.sub = "levanta"; s:postura(nil)
	elseif s.sub == "levanta" and c:livre() then c:parar(h and h.Position); if s.t > 6 then s.sub = "ruge"; c:agir("Ameaca", { trava = true, vel = 1.1, mistura = 0.4 }) end
	elseif s.sub == "ruge" and c:livre() then s:estado("segue") end
end
function E.sobe(s) s.c:parar() end                                           -- o dono esta subindo ou descendo
function E.montado(s, dt)
	local c, e, t = s.c, s.entrada, os.clock(); c.nada = true; c.direto = true; s.m:SetAttribute("Nadando", c.nadando or nil); if s.ch then return end
	if s.tonto then c:parar(); if t < s.tonto then return end; s.tonto = nil; s.m:SetAttribute("Tonto", nil) end
	local M = K.montado; local d = e and t - e.t < 0.7 and e.dir or Vector3.zero; d = Mira.guiar(s, d)
	if d.Magnitude > 0.1 then
		local f = d.Unit:Dot(c:frente()); local reto = e.corre and not c.nadando and f > 0.86; s.emb = math.clamp((s.emb or 0) + (reto and c.vel > M.corre * c.k * 0.7 and dt / M.embala or -dt * (f < 0.6 and 2 or 0.6)), 0, 1)
		local v = c.nadando and (e.corre and M.nadaCorre or M.nada) or (e.corre and M.corre or M.anda); if e.corre and not c.nadando then v = s:corrida(v, reto and s.emb >= 1, dt) elseif s.arrancando then s:corrida(v, false, dt) end      -- Arrancada: correndo reto em campo aberto, enquanto houver energia
		c.giro = s.arrancando and 1.25 or 1.6; c:ir(c.pos + d.Unit * 40, v * (c.nadando and 1 or c.k))
	else s.emb = 0; if s.arrancando then s:corrida(0, false, dt) end; if t < (s.viraAte or 0) and s.viraPara then c.giro = 2.2; c:parar(s.viraPara) else c:parar() end end
end
E.luta = IA.E.luta

function P:pensar(dt)
	self.t += dt; if self:pedra() then return end; local t, m = os.clock(), self.m
	self:folego(dt)
	for a, ate in pairs(self.raiva) do if t > ate and not (self.est == "luta" and a == self.alvo) or not a.Parent or not vivo(a) then self.raiva[a] = nil end end      -- no meio da luta nao esquece quem atacou o dono
	local lt = m:GetAttribute("LentidaoAte"); self.c.fatorVel = lt and lt > agora() and 1 - math.clamp(m:GetAttribute("LentidaoControle") or 0, 0, 0.6) or 1
	if t - self.ultDano > K.regenApos and self.est ~= "luta" and self.est ~= "caido" then local v, x = m:GetAttribute("Vida"), m:GetAttribute("VidaMax"); if v < x then m:SetAttribute("Vida", math.min(x, v + x * K.regenParte * dt)) end end
	if self.arrancando and self.est ~= "luta" and self.est ~= "montado" then self.arrancando = nil; m:SetAttribute("Arrancada", nil) end; if self.est == "luta" then self.c.direto = self.ch and true or nil; self.c.giro = nil; local h = self:raizDono(); local x = self.alvo and raizDe(self.alvo); if not h or x and (x.Position - self.c.pos).Magnitude > 260 then self:voltar() end end      -- regra 19: defende ate morrer ou o dono mandar parar (260 = o outro sumiu de vez)
	local f = E[self.est]; if f then f(self, dt) else self:estado("segue") end
end

-- ------------------------------------------------------------------ montado: o dono manda
function P:mira(dir, alc, aberto)                                            -- a mira da tela, no maximo 'aberto' graus fora da frente; se houver alguem ali perto da mira, corrige ate ele
	local T = Mira.alvo(self); if T then dir = raizDe(T).Position - self.c.pos end; local c = self.c; local f = c:frente(); local d = typeof(dir) == "Vector3" and dir * XZ or f; d = d.Magnitude > 0.1 and d.Unit or f; local a = math.atan2(f:Cross(d).Y, f:Dot(d)); d = CFrame.Angles(0, math.clamp(a, -math.rad(aberto), math.rad(aberto)), 0):VectorToWorldSpace(f)
	local mel, nota; for _, x in ipairs(self:emVolta(alc + 14 * c.k)) do local v = (raizDe(x).Position - c.pos) * XZ; if v.Magnitude > 3 then local g = v.Unit:Dot(d) + (x == self.foco and 0.03 or 0); if g > 0.94 and (not nota or g - v.Magnitude * 0.002 > nota) then mel, nota = x, g - v.Magnitude * 0.002 end end end; mel = T or mel; self.mirado = mel; return d, mel
end
function P:pulo(dir)                                                         -- Salto Solar mandado: cai no alvo, no ponto da mira ou no ponto livre mais longe naquela direcao
	local c, S = self.c, C.salto; local quer = typeof(dir) == "Vector3" and math.clamp((dir * XZ).Magnitude, S.de, S.ate) or S.ate * 0.7; local d, a = self:mira(dir, S.ate, 95)
	if a then local q = self:pousoEm(a); q = q and self:longe(q) <= S.ate and c:podeSaltar(q, raizDe(a).Position); if q then self:saltar(q, a) return true end end
	for _, f in ipairs({ 1, 0.85, 0.7, 0.55, 0.4 }) do local x = math.max(S.de, quer * f); local q = c:podeSaltar(c.pos + d * x + V(0, 2, 0)); if q then self:saltar(q) return true end end; return false
end
function P:poder(n, dir)
	if not self.montada or not vivo(self.m) or self:pedra() or self.est ~= "montado" or self.ch or self.tonto or not self.c:livre() then return false end; local c = self.c; local mov = math.abs(c.vel) > 4
	if n == "basico" or (n == "salto" or n == "garra") and self:pronto(n) then local a, espera = Mira.pedir(self, n, n == "basico"); if espera then return true end; dir = a and raizDe(a).Position - c.pos or nil end      -- 29/12: com a mira travada, segue a mira; sem ela, ataca a frente
	if n == "basico" then if os.clock() < (self.tGolpe or 0) or c.nadando then return false end; self:golpear(false); self.tGolpe -= 0.25; return true
	elseif n == "salto" then if not self:pronto("salto") or c.nadando then return false end; return self:pulo(dir)
	elseif n == "garra" then if not self:pronto("garra") or c.nadando then return false end; local d, a = self:mira(dir, C.garra.alcance + 6, 50); self:garrar(true, a, d); return true
	elseif n == "rugido" then if not self:pronto("rugido") then return false end; self:rugir(mov or c.nadando); return true end; return false
end
-- descansar, carinho
function P:descansar() if self.montada or self.est == "caido" or self.est == "nasce" then return end; if self.est == "descanso" then self:postura(nil); self:estado("segue") else self:parar(8); self:estado("descanso"); self:postura("Deitado") end end
function P:carinho() local h = self:raizDono(); if not h or self.montada or self.est ~= "segue" and self.est ~= "descanso" or not self.c:perto(h.Position, 9) then return false end; self:postura(nil); self:estado("carinho"); return true end

local M = { P = P }
function M.vestir(s, plr, e)
	s.comp, s.plr, s.idade, s.dano, s.res, s.fRec, s.esq, s.eMax, s.eSeg = true, plr, e, e.dano, e.res, e.rec, e.esq, e.energia, e.energiaSeg; s.energia = e.energia; for n, f in pairs(P) do s[n] = f end; s.c.nada = true; s.est = "segue"; s.m:SetAttribute("Estado", "segue"); s.m:SetAttribute("Energia", e.energia); s.m:SetAttribute("EnergiaMax", e.energia); return s
end
return M
