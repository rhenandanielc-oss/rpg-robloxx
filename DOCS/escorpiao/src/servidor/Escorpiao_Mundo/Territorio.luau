-- Escorpiao_Mundo/Territorio (27/12): quem mora em cada pedaco do deserto. Escorpiao de verdade vive sozinho: cada um no seu canto, longe dos outros. De dia passa quase o tempo todo enterrado,
-- esperando; de noite anda, para, limpa as pincas e se enterra em outro lugar. Ninguem ajuda ninguem, menos no ninho: a mae fica ao lado do ovo e o macho espera enterrado por perto.
-- Aqui tambem se decide quem percebe quem: longe ele para e olha; perto abre as pincas e chia; quem insiste leva o ataque. Os novos se enterram.
local Players = game:GetService("Players"); local CS = game:GetService("CollectionService"); local Lighting = game:GetService("Lighting")
local C = require(script.Parent.Config); local Corpo = require(script.Parent.Corpo); local IA = require(script.Parent.IA); local U = IA.util; local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new()
local H = {}; H.__index = H
local function plano(a, b) return ((a - b) * XZ).Magnitude end
local Hora = require(game:GetService("ReplicatedStorage"):WaitForChild("HoraDoMundo")); local function noite() local h = Hora(); return h > 18.3 or h < 5.7 end
local function alguem(p, d) for _, q in ipairs(Players:GetPlayers()) do local r = q.Character and q.Character:FindFirstChild("HumanoidRootPart"); if r and (r.Position - p).Magnitude < d then return true end end return false end
H.alguem = alguem
-- op: nome, centro, raio, mapa, pontos (tocaias marcadas)
function H.novo(op) local h = setmetatable(op, H); h.membros = {}; h.vezes = {}; h.dorme = true; h.tPessoa = 0; return h end
function H:entra(s) s.H = self; s.dorme = true; table.insert(self.membros, s); table.sort(self.membros, function(a, b) return a.op.k > b.op.k end) end
function H:sai(s) local i = table.find(self.membros, s); if i then table.remove(self.membros, i) end; self:solta(s) end
function H:papel(n) for _, s in ipairs(self.membros) do if s.papel == n then return s end end end
function H:lider() return self:papel("mae") or self.membros[1] end
function H:adultos() local L = {}; for _, s in ipairs(self.membros) do if s.op.k >= C.luta then table.insert(L, s) end end; return L end

-- ------------------------------------------------------------------ lugares
local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude
function H:cabe(p, s, folga)                                                 -- da para se enterrar aqui? areia plana, sem pedra por cima e longe dos outros
	local k = s.c.k; local g = self.mapa:perto(p, 14); if not g then return nil end; local y = Corpo.livreEm(V(p.X, self.mapa.y[g], p.Z), 0.1); if not y then return nil end; p = V(p.X, y, p.Z)
	for _, o in ipairs(self.membros) do if o ~= s and (plano(o.c.pos, p) < folga or o.vaga and plano(o.vaga, p) < folga) then return nil end end
	if self.ninho and plano(self.ninho.c0, p) < 11 + 15 * k then return nil end; local a = rng:NextNumber(0, 6.2832); if not Corpo.areia(p, V(math.cos(a), 0, math.sin(a)), k) then return nil end
	lv.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild(C.pasta) or workspace.Terrain }; if #workspace:GetPartBoundsInRadius(V(p.X, y + 7 * k, p.Z), 8.5 * k, lv) > 0 then return nil end; return p
end
function H:tocaia(s, r0, r1, livre)                                          -- um lugar para se enterrar, a essa distancia dele. livre = nenhum jogador por perto
	local L = self.mapa.areia; local de = s.c.pos; if s.papel ~= "jovem" and rng:NextNumber() < 0.45 then for _ = 1, 6 do local q = self.pontos[rng:NextInteger(1, math.max(1, #self.pontos))]; if q and plano(q, de) > 25 and plano(q, de) < r1 * 1.5 and not alguem(q, livre or 26) then local p = self:cabe(q + V(rng:NextNumber(-12, 12), 0, rng:NextNumber(-12, 12)), s, 60); if p then s.vaga = p return p end end end end
	for i = 1, 90 do if #L == 0 then break end; local p = self.mapa:pos(L[rng:NextInteger(1, #L)]); local d = plano(p, de); if d > r0 and d < r1 * (1 + i / 60) and not alguem(p, livre or 26) then p = self:cabe(p + V(rng:NextNumber(-6, 6), 0, rng:NextNumber(-6, 6)), s, i < 60 and 60 or 34); if p then s.vaga = p return p end end end
end
function H:passeio(s) for _ = 1, 40 do local p = self.mapa:sorteio(rng); local d = plano(p, s.c.pos); if d > C.rotina.longe[1] and d < C.rotina.longe[2] and Corpo.livreEm(p, 0.1) and not alguem(p, 20) then local ok = true; for _, o in ipairs(self.membros) do if o ~= s and plano(o.c.pos, p) < 40 then ok = false end end; if ok then return p end end end end
function H:planeja(s)                                                        -- o que fazer agora
	local t = os.clock(); local N = self.ninho; if s.solto then s.solto = nil return { tipo = "olha", ate = t + rng:NextNumber(4, 9) } end
	if N and s.papel == "mae" then local g = { tipo = "guarda", ate = t + rng:NextNumber(50, 110), olha = N.postoOlha, fora = N.postoOlha }; if plano(s.c.pos, N.posto) > 4 then return { tipo = "anda", p = N.posto, perto = 2.4, depois = g } end; return g end
	local es = N and (s.papel == "macho" and N.esconde or s.papel == "comum" and N.esconde2); if es then local e = { tipo = "tocaia", olha = N.c0 }; if plano(s.c.pos, es) > 4 then return { tipo = "anda", p = es, perto = 3, depois = e } end; return e end      -- 28/12: sao dois enterrados, um de cada lado do ninho
	local x = s.antes; local r = rng:NextNumber(); if x ~= "olha" and x ~= nil and r < 0.8 then s.antes = "olha" return { tipo = "olha", ate = t + U.entre(C.rotina.olha) } end
	if r < (noite() and 0.42 or 0.86) then local p = self:tocaia(s, C.rotina.longe[1] * 0.4, C.rotina.longe[2]); if p then s.antes = "tocaia" return { tipo = "anda", p = p, perto = 3, depois = { tipo = "tocaia" } } end end
	local p = self:passeio(s); s.antes = "anda"; if p then return { tipo = "anda", p = p, vel = noite() and C.andar * 1.2 or C.andar } end; return { tipo = "olha", ate = t + 12 }
end
function H:assenta(s)                                                        -- ninguem por perto: ja aparece no lugar, de dia quase sempre enterrado
	if s.est == "morto" then return end; if s.est ~= "vida" then s:voltar() end; if s.c.enterrado then s:naSuperficie() end; s.c.postura = nil; s.m:SetAttribute("Postura", nil); s.c:largar(0); s.plano = nil; s.presa = nil; local N = self.ninho; local p, olha, enterra
	if N and s.papel == "mae" then p, olha = N.posto, N.postoOlha elseif N and s.papel == "macho" and N.esconde then p, olha, enterra = N.esconde, N.c0, true elseif N and s.papel == "comum" and N.esconde2 then p, olha, enterra = N.esconde2, N.c0, true elseif rng:NextNumber() < (noite() and 0.4 or 0.85) then p = self:tocaia(s, 0, 260, C.acorda); enterra = p ~= nil end
	if not p then for _ = 1, 25 do local q = self:passeio(s); if q and not alguem(q, C.acorda) then p = q break end end end; if not p then return end
	local c = s.c; c.pos = p; c.vel = 0; c.lat = 0; c.w = 0; c.assentou = nil; local v = olha and (olha - p) * XZ or V(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)); if v.Magnitude > 0.1 then c.yaw = math.atan2(-v.X, -v.Z) end; c:passo(0.01); if enterra and s:podeCavar() then s:jaEnterrado() end
end

-- ------------------------------------------------------------------ alguem por perto
function H:limites(s, gente) if not gente then return C.veAnimal, 30, 25, 18 end; if self.ninho and s.papel == "mae" then return math.max(C.ve, C.ninho.guarda + 20), C.ninho.guarda, C.ninho.ataca + 6, C.ninho.ataca end; return C.ve, C.avisa, C.insiste, C.ataca end
function H:distancia(s, a) local r = U.raizDe(a).Position; local d = plano(s.c.pos, r) - 7 * s.c.k; if self.ninho and s.papel == "mae" then d = math.min(d, plano(self.ninho.c0, r)) end; return d end
function H:intruso(s)                                                        -- pessoa, animal de alguem ou selvagem grande de outra especie (regra 19). Bicho de caca so quando vira comida
	local mel, md; local function ve(a, gente) local d = self:distancia(s, a); if d < self:limites(s, gente) and d < (md or 1e9) and s:pode(a) and (d < 24 or U.enxerga(s, a)) then mel, md = a, d end end
	for _, q in ipairs(Players:GetPlayers()) do local ch = q.Character; if ch and U.vivo(ch) and U.raizDe(ch) and plano(U.raizDe(ch).Position, s.c.pos) < 150 then ve(ch, true) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if (U.dono(m) or U.outra(m)) and m:IsDescendantOf(workspace) and m.PrimaryPart and plano(m.PrimaryPart.Position, s.c.pos) < 90 and not m:GetAttribute("Escondido") then ve(m, false) end end
	return mel, md
end
function H:olhos(s)                                                          -- 4x por s, cada um por si
	local e = s.est; if s.c.enterrado or e ~= "vida" and e ~= "aviso" or not s.c:livre() and s.c.acao.trava and e == "vida" and s.c.acao.nome ~= "LimparPinca" then return end; local a, d = self:intruso(s); local t = os.clock()
	if e == "aviso" then
		if a and a ~= s.alvo and s.papel == "mae" and self.ninho and d < C.ninho.ataca and not s.c.acao then self.tPessoa = t; s:atacar(a, true) return end      -- encarava uma pessoa e outra chegou perto do ovo
		local x = s.alvo; if not (x and s:pode(x)) then s:voltar() return end; local gente = x:FindFirstChildOfClass("Humanoid") ~= nil; d = self:distancia(s, x); local _, av, ins, at = self:limites(s, gente); if d > (gente and C.calma or 38) + (self.ninho and s.papel == "mae" and 12 or 0) then s:voltar(); s.solto = true return end
		local fez = s.avisou and t - s.avisou or -1; if d < at and s.t > 0.6 or fez > 0 and d < ins or fez > C.espera and d < av and d < s.dAviso + 4 then self.tPessoa = t; s:atacar(x, true) elseif fez > 11 and d > av then s:voltar(); s.solto = true end return
	end
	if not a then s.visto = nil; self:cacaPerto(s) return end; if t < (s.tCalma or 0) and d > 24 then return end; local gente = a:FindFirstChildOfClass("Humanoid") ~= nil; local _, av = self:limites(s, gente)
	if s.op.k < C.luta then if d < av * 0.9 then s.alvo = a; s:desperta(); s:postura(nil); s:estado("esconde"); s.plano = nil end return end
	if d < av then s:avisar(a) return end
	if s.visto ~= a then s.visto = a; s.tVisto = t; s:desperta(); s:postura(nil) end; if t - s.tVisto < 11 then s.plano = { tipo = "olha", olha = U.raizDe(a).Position, ate = t + 2.5, tMexe = t + 9, alerta = true } end      -- longe: para e olha; se a pessoa fica quieta, volta ao que fazia
end
function H:cacaPerto(s)                                                      -- a noite, andando: bicho de caca bem perto vira comida
	local t = os.clock(); if s.papel == "jovem" or t < (s.tFome or 0) or self.ninho and s.papel == "mae" then return end; for _, a in ipairs(CS:GetTagged("ArmasCriatura")) do if a:GetAttribute("Fauna") and a:IsDescendantOf(workspace) and a.PrimaryPart and U.caca(a) and U.vivo(a) and plano(a.PrimaryPart.Position, s.c.pos) < C.rotina.presa + 15 * s.c.k then s.tFome = t + 120; s:desperta(); s:postura(nil); s:estado("caca"); s.plano = nil; s.presa = a; s.tCorre = t return end end
end

-- ------------------------------------------------------------------ briga: contra uma pessoa, um golpeia de cada vez
function H:vez(s, a)
	local t = os.clock(); local L = self.vezes; local n, m = 0, 0; for i = #L, 1, -1 do local x = L[i]; if not (x.s.m.Parent and U.vivo(x.s.m) and (x.s.est == "luta" or x.s.est == "segura") and x.s.alvo == x.a and t < x.ate) then table.remove(L, i); x.s.tVez = t + 1.2 elseif x.a == a then n += 1 end end
	for _, x in ipairs(L) do if x.s == s then return true end end; for _, o in ipairs(self.membros) do if (o.est == "luta" or o.est == "segura") and o.alvo == a then m += 1 end end; if n >= (a:FindFirstChildOfClass("Humanoid") and 1 or 2) or t < (s.tVez or 0) and m > 1 then return false end
	local r = U.raizDe(a); local d = r and plano(s.c.pos, r.Position) or 0; for _, o in ipairs(self.membros) do if o ~= s and o.est == "luta" and o.alvo == a and t >= (o.tVez or 0) and r and plano(o.c.pos, r.Position) < d - 6 then return false end end
	table.insert(L, { s = s, a = a, ate = t + 9 }); return true
end
function H:solta(s) for i = #self.vezes, 1, -1 do if self.vezes[i].s == s then table.remove(self.vezes, i); s.tVez = os.clock() + 1.4 end end end
function H:ferido(s, fonte)                                                  -- feriram: ele revida. Na beira do ninho, o par vem junto
	if not fonte then return end; if U.vivo(s.m) then if s.op.k < C.luta then if s.est ~= "esconde" then s.alvo = fonte; s:desperta(); s:postura(nil); s:estado("esconde"); s.plano = nil end elseif s.est ~= "luta" and s.est ~= "segura" and s.est ~= "cava" and s:pode(fonte) then s:atacar(fonte) elseif s.est == "luta" then s.solo = nil end end
	if s.papel == "mae" or s.papel == "macho" then for _, o in ipairs(self.membros) do if o ~= s and (o.papel == "mae" or o.papel == "macho") and U.vivo(o.m) and o.est ~= "luta" and o.est ~= "segura" and o.est ~= "cava" and plano(o.c.pos, s.c.pos) < 110 and o:pode(fonte) then o.raiva[fonte] = os.clock() + 40; o:atacar(fonte) end end end
end
function H:alarme(a) for _, s in ipairs(self:adultos()) do if s.est ~= "luta" and s.est ~= "segura" and s:pode(a) and plano(s.c.pos, self.ninho.c0) < 110 then s:atacar(a, true) end end end      -- segurou o ovo: a mae ja vem, e o macho sai da areia
function H:roubado(a) self.roubando = true; self.ladrao = a; self.tRoubo = os.clock(); self.semVer = 0; for _, s in ipairs(self:adultos()) do if plano(s.c.pos, self.ninho.c0) < 240 then s.dorme = nil; s.raiva[a] = os.clock() + 60; s.roubo = os.clock() + C.roubo.dura; s.ladrao = a; s.solo = nil; if s.est ~= "luta" and s.est ~= "segura" and s:pode(a) then s:atacar(a) end end end end
function H:recuperou() self.roubando = nil; for _, s in ipairs(self.membros) do s.roubo, s.ladrao = nil, nil; if s.est == "luta" then s:voltar() end end end
function H:procura(dt)                                                       -- perderam o ladrao de vista, mas ele ainda esta por ali com o ovo
	local a = self.ladrao; self.semVer += dt; if not (a and U.vivo(a)) or self.semVer > 16 or os.clock() - self.tRoubo > C.roubo.dura then self.roubando = nil; for _, s in ipairs(self.membros) do s.roubo, s.ladrao = nil, nil end return end
	for _, s in ipairs(self.membros) do if s.ladrao == a then if s.est == "luta" or s.est == "segura" then self.semVer = 0 elseif s.c:livre() and s:pode(a) and plano(s.c.pos, U.raizDe(a).Position) < 130 and U.enxerga(s, a) then s.roubo = os.clock() + 60; s:atacar(a) end end end
end
function H:pensar(dt) if self.roubando then self:procura(dt) end; local mae = self.ninho and self:papel("mae"); if mae and mae.est == "luta" and mae.alvo and U.raizDe(mae.alvo) and plano(U.raizDe(mae.alvo).Position, self.ninho.c0) < C.ninho.ataca + 8 then self.tMae = (self.tMae or 0) + dt; if self.tMae > C.ninho.junta then self.tMae = -6; self:alarme(mae.alvo) end else self.tMae = 0 end;      -- a mae luta na beira do ninho: os dois enterrados saem da areia
 for _, s in ipairs(table.clone(self.membros)) do if not s.dorme then self:olhos(s) end end end      -- ~4x por segundo
return H
