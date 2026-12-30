-- Basilisco_Mundo/Companheiro (27/12): o Basilisco do jogador. O mesmo corpo e os mesmos golpes do selvagem (IA), com outra cabeca: segue o dono, defende (regra 19),
-- descansa, recebe carinho, carrega o dono e usa os poderes quando ele manda. Nunca comeca briga sozinho.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local V = Vector3.new; local XZ = V(1, 0, 1)
local C = require(script.Parent.Config); local K = require(script.Parent.CfgJogador); local IA = require(script.Parent.IA); local Corpo = require(script.Parent.Corpo); local Ef = require(script.Parent.Efeitos); local Obst = require(game:GetService("ServerScriptService"):WaitForChild("Obstaculos_Mapa"))
local U = IA.util; local agora, dono, raizDe, vivo = U.agora, U.dono, U.raizDe, U.vivo; local Mira = require(game:GetService("ServerScriptService"):WaitForChild("MiraAnimais"))
local P = {}                                                                 -- o que o do jogador faz diferente
local E = {}
local function pvp() return workspace:GetAttribute("PvPAtivo") == true end
local function encara(a, p) local r = raizDe(a); local v = (p - r.Position) * XZ; local l = r.CFrame.LookVector * XZ; return v.Magnitude < 1 or l.Magnitude > 0.05 and l.Unit:Dot(v.Unit) > 0 end
function P:raizDono() local c = self.plr.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); return h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") or nil end

-- ------------------------------------------------------------------ quem ele pode ferir
function P:pode(a)
	if a == self.m or not vivo(a) or a == self.plr.Character or dono(a) == self.plr.UserId then return false end; local r = raizDe(a); if not r or U.segura(r.Position) then return false end
	if Players:GetPlayerFromCharacter(a) then return not a:GetAttribute("Protegido") and (pvp() or self.raiva[a] ~= nil) end
	if not a:FindFirstChild("ReceberDano") then return false end; return dono(a) == nil or pvp() or self.raiva[a] ~= nil
end
function P:dentro(p) local r = self:raizDono(); return r ~= nil and ((p - r.Position) * XZ).Magnitude < 105 end
function P:procurar() local r = self:raizDono(); local mel, nota; if r then for a in pairs(self.raiva) do local q = a.Parent and raizDe(a); local d = q and (q.Position - r.Position).Magnitude; if d and d < 80 and self:pode(a) and (not nota or d < nota) then mel, nota = a, d end end end; return mel, nota end
function P:emVolta(r)
	if not self.montada then return IA.emVolta(self, r) end; local L = {}
	for _, q in ipairs(Players:GetPlayers()) do if q.Character and self:pode(q.Character) and (raizDe(q.Character).Position - self.c.pos).Magnitude < r then table.insert(L, q.Character) end end
	for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:IsDescendantOf(workspace) and (a:GetPivot().Position - self.c.pos).Magnitude < r + 8 and self:pode(a) then table.insert(L, a) end end; return L
end
function P:pronto(n) return self.idade.poderes[n] == true and IA.pronto(self, n) end
function P:gasta(n) IA.gasta(self, n); self.m:SetAttribute("Pronto_" .. n, agora() + C[n].recarga) end

-- ------------------------------------------------------------------ defesa do dono
function P:atacar(a) if self.montada or not self.idade.luta or self.est == "caido" or self.est == "nasce" or os.clock() < (self.ignoraAte or 0) or not self:pode(a) then return end; if self.est ~= "luta" then self:postura(nil) end; IA.atacar(self, a); self.m:SetAttribute("Defendendo", true) end
function P:defender(a) if not a or a == self.m or not self.idade.luta or os.clock() < (self.ignoraAte or 0) then return end; self.raiva[a] = os.clock() + 25; if self:pode(a) and not (self.est == "luta" and self.alvo and self:pode(self.alvo)) then self:atacar(a) end end
function P:voltar() self.alvo = nil; self.sub = nil; self.m:SetAttribute("Defendendo", nil); self.m:SetAttribute("EmAtaque", nil); if self.est ~= "caido" and not self.montada then self:estado("segue") end end
function P:parar(seg) self.raiva = {}; self.ignoraAte = os.clock() + (seg or 12); if self.est == "luta" then self:voltar() end end
function P:morrer()                                                          -- derrotado: fica caido; depois descansa no Refugio
	self:largarPoder(); local m = self.m; self.raiva = {}; self.c:parar(); m:SetAttribute("Vida", 1); m:SetAttribute("EmAtaque", nil); m:SetAttribute("Defendendo", nil); if self.aoCair then self.aoCair(self) end
	self:estado("caido"); m:SetAttribute("Incapacitado", true); self.c.postura = nil; self:postura("Deitado")
end

-- ------------------------------------------------------------------ lugar livre perto do dono
function P:lugar(hrp)
	local k = self.c.k; local tr = -hrp.CFrame.LookVector * XZ; tr = tr.Magnitude > 0.05 and tr.Unit or V(0, 0, 1); local fora = { workspace.Terrain, self.m }; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(fora, q.Character) end end
	local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = fora; local antes = self.c.nada; self.c.nada = true; local mel
	for _, raio in ipairs({ 6 + 13 * k, 10 + 18 * k, 16 + 26 * k }) do
		for i = 0, 11 do
			local a = (i % 2 == 0 and 1 or -1) * math.ceil(i / 2) * math.pi / 6; local q = hrp.Position + CFrame.Angles(0, a, 0):VectorToWorldSpace(tr) * raio; local y = self.c:nivel(V(q.X, hrp.Position.Y, q.Z), 9, 30)
			if y and math.abs(y - hrp.Position.Y) < 24 then
				local p = V(q.X, y, q.Z); local d = ((hrp.Position - p) * XZ).Unit; local ok = true
				for _, f in ipairs({ 11, -13 }) do local g = self.c:nivel(p + d * f * k, 6, 12); if not g or math.abs(g - y) > 1.5 + 4 * k then ok = false; break end end
				for _, f in ipairs({ 11, 5, -1, -7, -13 }) do ok = ok and Obst.livre(p + d * f * k + V(0, 1.2 + 3 * k, 0), 2.7 * k) end
				if ok and #workspace:GetPartBoundsInBox(CFrame.lookAt(p, p + d) * CFrame.new(0, 1.2 + 3.4 * k, 1.5 * k), V(5.6 * k, 4 * k, 28 * k), lv) == 0 then mel = { p, d }; break end
			end
		end; if mel then break end
	end; self.c.nada = antes; return mel
end
function P:por(p, d) local c = self.c; c.pos = p; c.vel = 0; c.w = 0; c.preso = 0; c.yaw = math.atan2(-d.X, -d.Z); c:parar() end
function P:junto() local h = self:raizDono(); if not h or os.clock() < (self.tJunto or 0) then return false end; self.tJunto = os.clock() + 1.5; local q = self:lugar(h); if not q then return false end; self:por(q[1], q[2]); return true end

-- ------------------------------------------------------------------ o que ele esta fazendo
function E.segue(s, dt)
	local c = s.c; local k = c.k; local h = s:raizDono(); c.nada = true; c.direto = nil; c.giro = 1.25; if not h then c:parar() return end
	local v = (h.Position - c.pos) * XZ; local d = v.Magnitude; if d > 150 or math.abs(h.Position.Y - c.pos.Y) > 60 then s:junto() return end
	local perto = 4.5 + 12.5 * k; local folga = 3 + 5 * k; local vo = (h.AssemblyLinearVelocity * XZ).Magnitude
	if d > perto + folga or s.andando and d > perto + 1 then
		s.quieto = 0; if c.postura then s:postura(nil) end; if not c:livre() and c.acao.trava then return end; s.andando = true
		c:ir(h.Position - v.Unit * perto * 0.92, d > perto + 16 and s.idade.vel or math.clamp(vo + (d - perto) * 0.6, C.andar * math.max(k, 0.5), s.idade.vel)); if c.preso > 3.2 then c.preso = 0; s.falhas = (s.falhas or 0) + 1; if s.falhas > 1 then s.falhas = 0; s:junto() end end
	else
		s.andando = false; s.quieto = vo > 1 and 0 or (s.quieto or 0) + dt; local f = d > 1 and v.Unit:Dot(c:frente()) or 1; if c.postura then return end
		if d < perto - 3 * k and vo > 2 and f > 0.2 then c:parar(h.Position) return end; c:parar(f < 0.35 and h.Position or nil); c.calmo = s.quieto > 9 and s.quieto % 17 > 9 and "Olhar" or "Repouso"; if s.quieto > 48 then s:postura("Deitado") end
	end
end
function E.descanso(s) s.c:parar(); local h = s:raizDono(); if h and (h.Position - s.c.pos).Magnitude > 95 then s:postura(nil); s:estado("segue") end end
function E.caido(s) s.c:parar() end
function E.carinho(s)                                                        -- vira para o dono, abaixa a cabeca e fecha os olhos
	local h = s:raizDono(); if not h then s:estado("segue") return end; local c = s.c; local v = (h.Position - c.pos) * XZ
	if not s.sub then c:parar(h.Position); if v.Magnitude < 1 or v.Unit:Dot(c:frente()) > 0.8 or s.t > 2.5 then s.sub = "fez"; c:parar(); c:agir("Carinho", { trava = true, mistura = 0.4 }) end elseif c:livre() then s:estado("segue") end
end
function E.nasce(s)                                                          -- deitado na casca, levanta, olha para o dono e solta o primeiro rugido
	local c = s.c; local h = s:raizDono(); if not s.sub then s.sub = "dorme"; s:postura("Deitado") elseif s.sub == "dorme" and s.t > 2 then s.sub = "levanta"; s:postura(nil)
	elseif s.sub == "levanta" and c:livre() then c:parar(h and h.Position); if s.t > 5 then s.sub = "ruge"; c:agir("Ameaca", { trava = true, vel = 1.25, tAo = 0.4, ao = function() s.m:SetAttribute("Rugiu", agora()) end }) end
	elseif s.sub == "ruge" and c:livre() then s:estado("segue") end
end
function E.sobe(s) s.c:parar() end                                           -- o dono esta subindo
function E.montado(s)
	local c, e, t = s.c, s.entrada, os.clock(); c.nada = true; c.direto = true; c.giro = K.montado.giro; s.m:SetAttribute("Nadando", c.nadando or nil)
	if s.anel then c:parar(); s.m:SetAttribute("UltimoCombate", agora()); if t > s.tContra then s:contragolpe() end; if t > s.anel then s:largarPoder() end return end
	if s.some and t > s.some then s:aparecer() end; local d = e and t - e.t < 0.7 and e.dir or Vector3.zero; d = Mira.guiar(s, d)
	if d.Magnitude > 0.1 then local M = K.montado; local v = c.nadando and (e.corre and M.nadaCorre or M.nada) or e.corre and M.corre or M.anda; if s.some then v = math.min(v, M.some) end; c:ir(c.pos + d.Unit * 40, v * (c.nadando and 1 or c.k)) else c:parar(t < (s.viraAte or 0) and s.viraPara or nil) end
end
E.luta = IA.E.luta

function P:pensar(dt)
	self.t += dt; if self:pedra() then return end; local t, m = os.clock(), self.m
	if self.energia < C.energia then self.energia = math.min(C.energia, self.energia + C.energiaSeg * dt); m:SetAttribute("Energia", math.floor(self.energia)) end
	if self.some and t > self.some and self.est ~= "luta" then self:aparecer() end
	if t > (self.tLama or 0) then self.tLama = t + 0.6; self.c.fatorVel = Corpo.lama(self.c.pos) and C.camuflagem or 1 end
	for a, ate in pairs(self.raiva) do if t > ate or not a.Parent or not vivo(a) then self.raiva[a] = nil end end
	if t - self.ultDano > K.regenApos and self.est ~= "luta" and self.est ~= "caido" then local v, x = m:GetAttribute("Vida"), m:GetAttribute("VidaMax"); if v < x then m:SetAttribute("Vida", math.min(x, v + x * K.regenParte * dt)) end end
	if self.est == "luta" then self.c.direto = nil; self.c.giro = nil; if not self:raizDono() then self:voltar() end; local h = self:raizDono(); if h and (h.Position - self.c.pos).Magnitude > 170 then self:voltar() end end
	local f = E[self.est]; if f then f(self, dt) else self:estado("segue") end
end

-- ------------------------------------------------------------------ montado: o dono manda
function P:mordida()
	local c = self.c; local t = os.clock(); if t < (self.tGolpe or 0) or not c:livre() or self.anel then return false end; local b = c:boca(); local mel, nota
	for _, a in ipairs(self:emVolta(26 * c.k)) do local d = ((U.ponto(a, b) - b) * XZ).Magnitude - U.raioDe(a); if not nota or d < nota then mel, nota = a, d end end
	local T = Mira.alvo(self); if T and (raizDe(T).Position - c.pos).Magnitude < 26 * c.k + U.raioDe(T) then mel, nota = T, ((U.ponto(T, b) - b) * XZ).Magnitude - U.raioDe(T) end      -- 29/12: a mira manda
	local d0 = c:frente(); if mel then
		local v = (raizDe(mel).Position - c.pos) * XZ; if v.Magnitude > 1 and v.Unit:Dot(d0) < 0.1 and nota > 5 and ((raizDe(mel).Position - c:lugar(-7)) * XZ).Magnitude < 14 * c.k + U.raioDe(mel) then self.golpes = 9; self.alvo = mel; self:varrer(v:Dot(V(-d0.Z, 0, d0.X)) < 0 and "E" or "D"); return true end      -- atras: a cauda
	end
	local forte = self:aparecer(); local lado = mel and (raizDe(mel).Position - c.pos):Dot(V(-d0.Z, 0, d0.X)) or (self.ladoM and -1 or 1); self.ladoM = not self.ladoM; self.m:SetAttribute("EmAtaque", "Mordida")
	local dur = c:agir("MordidaMov" .. (lado < 0 and "E" or "D"), { tAo = 0.40, vel = 1.15, ao = function()
		self.m:SetAttribute("EmAtaque", nil); if not vivo(self.m) then return end; local bo = c:boca(); local alvo, n
		for _, a in ipairs(self:emVolta(26 * c.k)) do local q = raizDe(a).Position; local rr = U.raioDe(a); local v = ((U.ponto(a, bo) - bo) * XZ).Magnitude - rr; local f = ((q - c.pos) * XZ); if v < (C.alcBoca + 1) * c.k and math.abs(q.Y - bo.Y) < 6 + rr and f.Magnitude > 0.1 and f.Unit:Dot(c:frente()) > 0.3 and (not n or a == T or alvo ~= T and v < n) then alvo, n = a, v end end
		if alvo then self:golpeDeTocaia(alvo, C.mordida, bo, forte) end
	end }); self.tGolpe = t + dur * 0.92; return true
end
function P:olharMontado()
	local c, O = self.c, C.olhar; if not self:pronto("olhar") or self.anel or not c:livre() then return false end; self:aparecer(); self:gasta("olhar"); self.m:SetAttribute("EmAtaque", "OlharPetrificante")
	local function solta() if self.m:GetAttribute("EmAtaque") == "OlharPetrificante" then self.m:SetAttribute("EmAtaque", nil) end end
	c:agir("EncararMov", { mistura = 0.12, tAo = O.prepara, fim = solta, ao = function()
		if not vivo(self.m) then return end; for _, x in ipairs(self:emVolta(O.alcance + 14)) do local r = raizDe(x); local b = c:boca(); local v = (U.ponto(x, b) - b) * XZ; local f = (r.Position - c.pos) * XZ
			local function vale() return vivo(self.m) and vivo(x) and (raizDe(x).Position - c:boca()).Magnitude < O.alcance + 10 + U.raioDe(x) and encara(x, c:boca()) and U.enxerga(self, x) end
			if v.Magnitude - U.raioDe(x) < O.alcance and math.abs(r.Position.Y - b.Y) < 14 and f.Magnitude > 0.1 and f.Unit:Dot(c:frente()) > O.cone and vale() then if x:FindFirstChildOfClass("Humanoid") then Ef.olhar(x, self.m, vale) else Ef.olharAnimal(x, self.m, vale) end end end
	end }); return true
end
function P:poder(n)
	if not self.montada or not vivo(self.m) or self:pedra() then return false end
	if (n == "mordida" or n == "olhar" and self:pronto("olhar")) and not self.anel and self.c:livre() then local _, espera = Mira.pedir(self, n, n == "mordida"); if espera then return true end end      -- 29/12: com a mira travada vira para o alvo antes; sem ela, a frente
	if n == "mordida" then return self:mordida() elseif n == "olhar" then return self:olharMontado()
	elseif n == "espiral" then if self:pronto("espiral") and self.c:livre() and not self.c.nadando and not self.anel then self:aparecer(); self:espiralar(); return true end
	elseif n == "emboscada" then if self:pronto("emboscada") and not self.some and not self.anel then self:sumir(); return true end end; return false
end
-- descansar, carinho
function P:descansar() if self.montada or self.est == "caido" or self.est == "nasce" then return end; if self.est == "descanso" then self:postura(nil); self:estado("segue") else self:parar(8); self:estado("descanso"); self:postura("Deitado") end end
function P:carinho() local h = self:raizDono(); if not h or self.montada or self.est ~= "segue" and self.est ~= "descanso" or not self.c:perto(h.Position, 9) then return false end; self:postura(nil); self:estado("carinho"); return true end

local M = { P = P }
function M.vestir(s, plr, idade)
	s.comp, s.plr, s.idade, s.dano = true, plr, idade, idade.dano * K.dano; for n, f in pairs(P) do s[n] = f end; s.c.nada = true; s.dorme = false; s.est = "segue"; s.m:SetAttribute("Estado", "segue"); return s
end
return M
