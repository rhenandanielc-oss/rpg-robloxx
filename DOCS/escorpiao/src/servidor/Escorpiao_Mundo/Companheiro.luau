-- Escorpiao_Mundo/Companheiro (27/12): o Escorpiao do jogador. O mesmo corpo e os mesmos golpes do selvagem (IA), com outra cabeca: segue o dono, defende (regra 19),
-- descansa de barriga no chao, recebe carinho, carrega o dono e usa os poderes quando ele manda. Nunca comeca briga sozinho.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local V = Vector3.new; local XZ = V(1, 0, 1)
local C = require(script.Parent.Config); local K = require(script.Parent.CfgJogador); local IA = require(script.Parent.IA); local Ef = require(script.Parent.Efeitos); local Obst = require(game:GetService("ServerScriptService"):WaitForChild("Obstaculos_Mapa"))
local Corpo = require(script.Parent.Corpo); local U = IA.util; local agora, dono, raizDe, vivo = U.agora, U.dono, U.raizDe, U.vivo; local Mira = require(game:GetService("ServerScriptService"):WaitForChild("MiraAnimais"))
local P = {}                                                                 -- o que o do jogador faz diferente
local E = {}
local function pvp() return workspace:GetAttribute("PvPAtivo") == true end
function P:raizDono() local c = self.plr.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); return h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") or nil end

-- ------------------------------------------------------------------ quem ele pode ferir
function P:pode(a)
	if a == self.m or not vivo(a) or a == self.plr.Character or dono(a) == self.plr.UserId then return false end; local r = raizDe(a); if not r or U.segura(r.Position) then return false end
	if Players:GetPlayerFromCharacter(a) then return not a:GetAttribute("Protegido") and (pvp() or self.raiva[a] ~= nil) end
	if not a:FindFirstChild("ReceberDano") or a:GetAttribute("Enterrado") then return false end; return dono(a) == nil or pvp() or self.raiva[a] ~= nil
end
function P:emVolta(r, todos)
	if not self.montada then return IA.emVolta(self, r, todos) end; local L = {}
	for _, q in ipairs(Players:GetPlayers()) do if q.Character and self:pode(q.Character) and (raizDe(q.Character).Position - self.c.pos).Magnitude < r then table.insert(L, q.Character) end end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and (a:GetPivot().Position - self.c.pos).Magnitude < r + 8 and self:pode(a) then table.insert(L, a) end end; return L
end
function P:pronto(n) return self.idade.poderes[n] == true and IA.pronto(self, n) end
function P:gasta(n) IA.gasta(self, n); self.m:SetAttribute("Pronto_" .. n, agora() + C[n].recarga * self.fRec) end
-- ------------------------------------------------------------------ defesa do dono
function P:atacar(a) if self.montada or not self.idade.luta or self.est == "caido" or self.est == "nasce" or self.presoDe or os.clock() < (self.ignoraAte or 0) or not self:pode(a) then return end; IA.atacar(self, a); self.m:SetAttribute("Defendendo", true) end
function P:defender(a) if not a or a == self.m or not self.idade.luta or os.clock() < (self.ignoraAte or 0) then return end; self.raiva[a] = os.clock() + 25; if self:pode(a) and not (self.est == "luta" and self.alvo and self:pode(self.alvo)) then self:atacar(a) end end
function P:voltar() if self.presoDe then self:soltar("fim") end; self.alvo = nil; self.sub = nil; self.sai0 = nil; self.m:SetAttribute("Defendendo", nil); if self.est ~= "caido" and not self.montada then self:estado("segue") end end
function P:parar(seg) self.raiva = {}; self.ignoraAte = os.clock() + (seg or 12); if self.est == "luta" or self.est == "segura" then self:voltar() end end
function P:morrer()                                                          -- derrotado: fica caido; depois descansa no Refugio
	local m = self.m; self:soltar("morreu"); if self.c.enterrado then self:naSuperficie() end; self:semProteger(); self.raiva = {}; m:SetAttribute("Vida", 1); m:SetAttribute("Defendendo", nil); if self.aoCair then self.aoCair(self) end
	self:estado("caido"); m:SetAttribute("EmAtaque", nil); self.c:parar(); m:SetAttribute("Incapacitado", true); self.c.postura = nil; self:postura("Agachado")
end

-- ------------------------------------------------------------------ lugar livre perto do dono
function P:lugar(hrp)
	local k = self.c.k; local tr = -hrp.CFrame.LookVector * XZ; tr = tr.Magnitude > 0.05 and tr.Unit or V(0, 0, 1); local fora = { workspace.Terrain, self.m }; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(fora, q.Character) end end
	local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = fora; local mel
	for _, raio in ipairs({ 5 + 15 * k, 9 + 20 * k, 14 + 28 * k }) do
		for i = 0, 11 do
			local a = (i % 2 == 0 and 1 or -1) * math.ceil(i / 2) * math.pi / 6; local q = hrp.Position + CFrame.Angles(0, a, 0):VectorToWorldSpace(tr) * raio; local y = self.c:nivel(V(q.X, hrp.Position.Y, q.Z), 9, 30)
			if y and math.abs(y - hrp.Position.Y) < 24 then
				local p = V(q.X, y, q.Z); local d = ((hrp.Position - p) * XZ).Unit; local ok = true
				for _, f in ipairs({ 9, -8 }) do local g, fu = self.c:nivel(p + d * f * k, 6, 12); if not g or math.abs(g - y) > 1.5 + 3 * k or fu > C.aguaMax * k then ok = false; break end end
				for _, f in ipairs({ { 12, 0 }, { 4, 5 }, { 4, -5 }, { -4, 4 }, { -4, -4 } }) do ok = ok and Obst.livre(p + d * f[1] * k + V(-d.Z * f[2] * k, 1.2 + 4.6 * k, d.X * f[2] * k), 4 * k) end
				if ok and #workspace:GetPartBoundsInBox(CFrame.lookAt(p, p + d) * CFrame.new(0, 1.6 + 5.5 * k, -3 * k), V(17 * k, 9 * k, 25 * k), lv) == 0 then mel = { p, d }; break end
			end
		end; if mel then break end
	end; return mel
end
function P:por(p, d) local c = self.c; c.pos = p; c.vel = 0; c.lat = 0; c.w = 0; c.preso = 0; c.assentou = nil; c.yaw = math.atan2(-d.X, -d.Z); c:parar() end
function P:junto() local h = self:raizDono(); if not h or os.clock() < (self.tJunto or 0) then return false end; self.tJunto = os.clock() + 1.5; local q = self:lugar(h); if not q then return false end; self:por(q[1], q[2]); return true end

-- ------------------------------------------------------------------ o que ele esta fazendo
function E.segue(s, dt)
	local c = s.c; local k = c.k; local h = s:raizDono(); c.direto = nil; c.giro = 1.25; if not h then c:parar() return end
	local v = (h.Position - c.pos) * XZ; local d = v.Magnitude; if d > 150 or math.abs(h.Position.Y - c.pos.Y) > 60 then s:junto() return end
	local perto = 6 + 14 * k; local folga = 3 + 5 * k; local vo = (h.AssemblyLinearVelocity * XZ).Magnitude
	if d > perto + folga or s.andando and d > perto + 1 then
		s.quieto = 0; if c.postura then s:postura(nil) end; if not c:livre() and c.acao.trava then return end; s.andando = true; c.calmo = "Repouso"
		c:ir(h.Position - v.Unit * perto * 0.92, d > perto + 16 and s.idade.vel or math.clamp(vo + (d - perto) * 0.6, C.andar * math.max(k, 0.5), s.idade.vel)); if c.preso > 3.2 then c.preso = 0; s.falhas = (s.falhas or 0) + 1; if s.falhas > 1 then s.falhas = 0; s:junto() end end
	else
		s.andando = false; s.quieto = vo > 1 and 0 or (s.quieto or 0) + dt; local f = d > 1 and v.Unit:Dot(c:frente()) or 1; if c.postura then return end
		if d < perto - 3 * k and vo > 2 and f > 0.2 then c:parar(h.Position) return end; c:parar(f < 0.35 and h.Position or nil); c.calmo = "Repouso"; if not c:livre() then return end      -- parado: limpa as pincas; depois encosta a barriga no chao
		if s.quieto > 32 then s:postura("Agachado") elseif s.quieto > 9 and os.clock() > (s.tMania or 0) then s.tMania = os.clock() + 11; c:agir("LimparPinca", { trava = false, mistura = 0.35, solta = 0.4 }) end
	end
end
function E.descanso(s) s.c:parar(); local h = s:raizDono(); if h and (h.Position - s.c.pos).Magnitude > 95 then s:postura(nil); s:estado("segue") end end
function E.caido(s) s.c:parar() end
function E.carinho(s)                                                        -- vira para o dono, abaixa e fica quieto recebendo o carinho
	local h = s:raizDono(); if not h then s:estado("segue") return end; local c = s.c; local v = (h.Position - c.pos) * XZ
	if not s.sub then c.calmo = "Repouso"; c:parar(h.Position); if v.Magnitude < 1 or v.Unit:Dot(c:frente()) > 0.85 or s.t > 2.5 then s.sub = "abaixa"; c:parar(); s:postura("Agachado"); s.tSenta = os.clock() + 8 end
	elseif os.clock() > s.tSenta then s.quieto = 20; s.est = "segue"; s.m:SetAttribute("Estado", "segue"); s.sub = nil end
end
function E.nasce(s)                                                          -- encolhido na casca, levanta, olha para o dono e abre as pincas pela primeira vez
	local c = s.c; local h = s:raizDono(); if not s.sub then s.sub = "dorme"; s:postura("Agachado") elseif s.sub == "dorme" and s.t > 2.4 then s.sub = "levanta"; s:postura(nil)
	elseif s.sub == "levanta" and c:livre() then c:parar(h and h.Position); if s.t > 5 then s.sub = "ruge"; c:agir("Ameaca", { trava = true, vel = 1.1, mistura = 0.4 }) end
	elseif s.sub == "ruge" and c:livre() then s:estado("segue") end
end
function E.sobe(s) s.c:parar() end                                           -- o dono esta subindo ou descendo
function E.montado(s, dt)                                                   -- devagar: o corpo aponta para onde a camera olha e ele anda para qualquer lado sem virar (encara o alvo). Correndo: vira e vai reto
	local c, e, t = s.c, s.entrada, os.clock(); c.direto = true; local T = os.clock() < (s.miraAte or 0) and Mira.alvo(s) or nil; if T and s.mirando then s.mirando = raizDe(T).Position end; if s.tonto then c:parar(); if t < s.tonto then return end; s.tonto = nil; s.m:SetAttribute("Tonto", nil) end
	if c.acao and c.acao.vira and c.acao.trava and s.mirando then c.dest, c.guia = nil, nil; c.olha = s.mirando return end; local M = K.montado; local d = e and t - e.t < 0.7 and e.dir or Vector3.zero; if T then Mira.guiar(s, d) end; if d.Magnitude < 0.1 then s.emb = 0; c:parar(T and raizDe(T).Position) return end; local o = e.olha or c:frente(); if T then local v = (raizDe(T).Position - c.pos) * XZ; if v.Magnitude > 2 then o = v.Unit end end      -- mira travada: durante o golpe ele encara o alvo
	; local u = d.Unit; local f = u:Dot(o); c.giro = 1.7
	if e.corre and f > -0.25 then s.emb = math.min(1, (s.emb or 0) + dt / M.embala); c:ir(c.pos + u * 40, (M.anda + (M.corre - M.anda) * s.emb) * c.k)
	else s.emb = 0; local l = u:Dot(V(-o.Z, 0, o.X)); c:guiar(o, (f > 0 and M.anda or M.tras) * f * c.k, M.lado * l * c.k) end
end
E.luta = IA.E.luta; E.segura = IA.E.segura
function E.cava(s)                                                           -- montado: o dono decide quando sair (no maximo 3 s). Solto, defendendo: como o selvagem
	if not s.montada then IA.E.cava(s) return end; local c, t = s.c, os.clock(); if not c.enterrado then if c:livre() and s.t > 2.5 then s:semProteger(); s:estado("montado") end return end
	s.tCava = s.tCava or t; if (s.querSair and t - s.tCava > 0.25) or t - s.tCava > C.cava.max then s.tCava, s.querSair = nil, nil; s:semProteger(); s:emergir(true); s.est = "montado"; s.t = 0; s.m:SetAttribute("Estado", "montado") end
end
function P:semProteger() local x = self.protege; if x then self.protege = nil; if x.Parent then x:SetAttribute("Protegido", nil) end end end      -- embaixo da terra ninguem fere o cavaleiro
function P:cavar() IA.cavar(self); self.querSair = nil; local ch = self.montada and self.plr.Character; if ch and ch:GetAttribute("Protegido") == nil then task.delay(1.45 / C.cava.vel, function() if self.est == "cava" and self.c.enterrado and self.montada and ch.Parent and not self.protege then self.protege = ch; ch:SetAttribute("Protegido", true) end end) end end

function P:pensar(dt)
	self.t += dt; if self:pedra() then return end; local t, m = os.clock(), self.m
	self:folego(dt)
	for a, ate in pairs(self.raiva) do if t > ate and not (self.est == "luta" and a == self.alvo) or not a.Parent or not vivo(a) then self.raiva[a] = nil end end      -- no meio da luta nao esquece quem atacou o dono
	local lt = m:GetAttribute("LentidaoAte"); self.c.fatorVel = lt and lt > agora() and 1 - math.clamp(m:GetAttribute("LentidaoControle") or 0, 0, 0.6) or 1
	if t - self.ultDano > K.regenApos and self.est ~= "luta" and self.est ~= "caido" then local v, x = m:GetAttribute("Vida"), m:GetAttribute("VidaMax"); if v < x then m:SetAttribute("Vida", math.min(x, v + x * K.regenParte * dt)) end end
	if self.protege and self.est ~= "cava" then self:semProteger() end; if self.est == "luta" then self.c.direto = nil; self.c.giro = nil; local h = self:raizDono(); local x = self.alvo and raizDe(self.alvo); if not h or x and (x.Position - self.c.pos).Magnitude > 260 then self:voltar() end end      -- regra 19: defende ate morrer ou o dono mandar parar (260 = o outro sumiu de vez)
	local f = E[self.est]; if f then f(self, dt) else self:estado("segue") end
end

-- ------------------------------------------------------------------ montado: o dono manda
function P:mira(dir, alc, aberto)                                            -- a mira da tela, no maximo 'aberto' graus fora da frente; se houver alguem ali perto da mira, corrige ate ele
	local T = Mira.alvo(self); if T then dir = raizDe(T).Position - self.c.pos end; local c = self.c; local f = c:frente(); local d = typeof(dir) == "Vector3" and dir * XZ or f; d = d.Magnitude > 0.1 and d.Unit or f; local a = math.atan2(f:Cross(d).Y, f:Dot(d)); d = CFrame.Angles(0, math.clamp(a, -math.rad(aberto), math.rad(aberto)), 0):VectorToWorldSpace(f)
	local mel, nota; for _, x in ipairs(self:emVolta(alc + 14 * c.k)) do local v = (raizDe(x).Position - c.pos) * XZ; if v.Magnitude > 3 then local g = v.Unit:Dot(d) + (x == self.foco and 0.03 or 0); if g > 0.94 and (not nota or g - v.Magnitude * 0.002 > nota) then mel, nota = x, g - v.Magnitude * 0.002 end end end; return d, T or mel
end
function P:poder(n, dir)
	if n == "cava" and self.montada and self.est == "cava" then self.querSair = true; return true end      -- apertou de novo: sobe antes da hora
	if not self.montada or not vivo(self.m) or self:pedra() or self.est ~= "montado" or self.tonto or not self.c:livre() and not (n == "ferrao" and (self.c.acao.nome or ""):match("^PincaMov")) then return false end; local c = self.c; local mov = math.abs(c.vel) + math.abs(c.lat or 0) > 3
	if n == "basico" or (n == "ferrao" or n == "pincas") and self:pronto(n) then local a, espera = Mira.pedir(self, n, n == "basico"); if espera then return true end; dir = a and raizDe(a).Position - c.pos or nil end      -- 29/12: com a mira travada, segue a mira; sem ela, ataca a frente
	if n == "basico" then if os.clock() < (self.tGolpe or 0) then return false end; self:golpear(false); self.tGolpe -= 0.25; return true
	elseif n == "ferrao" then if not self:pronto("ferrao") then return false end; local d, a = self:mira(dir, C.ferrao.alcance + 6, 60); if not c:caudaLivre() then return false end; self:ferroar(true, a, d); return true      -- a cauda atira e o corpo continua livre: da para andar, correr e bater com as pincas ao mesmo tempo
	elseif n == "pincas" then if not self:pronto("pincas") then return false end; local d, a = self:mira(dir, C.pincas.alcance, 60); self.mirando = c.pos + d * 30; self:agarrar(a, d); return true
	elseif n == "cava" then if not self:pronto("cava") then return false end; if not c:podeCavar() then return false, "Só dá para cavar na areia ou na terra" end; self:cavar(); return true end; return false
end
-- descansar, carinho
function P:descansar() if self.montada or self.est == "caido" or self.est == "nasce" then return end; if self.est == "descanso" then self:postura(nil); self:estado("segue") else self:parar(8); self:estado("descanso"); self:postura("Agachado") end end
function P:carinho() local h = self:raizDono(); if not h or self.montada or self.est ~= "segue" and self.est ~= "descanso" or not self.c:perto(h.Position, 9) then return false end; self:postura(nil); self:estado("carinho"); return true end

local M = { P = P }
function M.vestir(s, plr, e)
	s.comp, s.plr, s.idade, s.dano, s.res, s.fRec, s.eMax, s.eSeg = true, plr, e, e.dano, e.res, e.rec, e.energia, e.energiaSeg; s.energia = e.energia; for n, f in pairs(P) do s[n] = f end; s.est = "segue"; s.m:SetAttribute("Estado", "segue"); s.m:SetAttribute("Energia", e.energia); s.m:SetAttribute("EnergiaMax", e.energia); return s
end
return M
