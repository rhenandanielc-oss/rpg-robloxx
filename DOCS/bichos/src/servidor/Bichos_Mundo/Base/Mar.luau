-- Bichos_Mundo/Base/Mar (28/12): o que os animais do mar tem em comum na cabeca: a que profundidade ir (passeia em cima e no fundo, luta na altura do alvo, acompanha o dono, obedece a Espaco/C montado),
-- esperar o dono na beira, descansar boiando, e saber quem esta na agua. Poderes de cada especie chamam Mar.pensar, Mar.segue e usam Mar.molhado.
local V = Vector3.new; local XZ = V(1, 0, 1)
return function(X)
local C = X.C; local S, B = C.mar, C.corpo; local Corpo, IA = X.pega("Corpo"), X.pega("IA"); local U = IA.util; local R = {}
local postura = IA.postura; function IA.postura(s, p) if p == "Deitado" and s.c.funda and C.posturas.Boiando then p = "Boiando" end; return postura(s, p) end      -- na agua ele descansa boiando
function R.molhado(a) local r = U.raizDe(a); if not r then return false end; local p = r.Position; local y = Corpo.piso(p, 2); if not y then return false end; local f = Corpo.fundo(p, y); return f > 0.8 and y + f > p.Y - (a:FindFirstChildOfClass("Humanoid") and 1.6 or 0) end
function R.voa(a, sobre) local r = U.raizDe(a); return r ~= nil and r.Position.Y - (a:FindFirstChildOfClass("Humanoid") and 3 or 0) > S.y + (sobre or 10) end      -- alto demais para a agua alcancar
function R.pensar(s)                                                         -- ~10x por s: escolhe a profundidade
	local c, t, e = s.c, os.clock(), s.est; if s.controla then return end; c.vert = nil      -- s.controla = um poder esta mandando na profundidade
	if e == "montado" then local n = s.entrada; c.vert = n and t - n.t < 0.7 and n.vert or 0; c.taxa = nil; if c.vert > 0 then R.pula(s) end return end; if e == "sobe" then c.vert = 0 return end
	local a = s.alvo; if (e == "luta" or e == "aviso" or e == "segura" or e == "caca") and (a or s.presa) and U.vivo(a or s.presa) then local r = U.raizDe(a or s.presa); c.profQuer = e == "aviso" and 0 or c:profDe(r.Position.Y); c.taxa = S.sobe.luta return end
	c.taxa = S.sobe.calma; if s.comp then local h = e ~= "caido" and s:raizDono(); c.profQuer = h and h.Position.Y < (c.sup or S.y) - 4 and c:profDe(h.Position.Y) or 0; c.taxa = S.sobe.montado return end
	if e == "esconde" then c.profQuer = S.mergulho[2]; c.taxa = S.sobe.luta return end; local p = s.plano; if p and p.fundo then c.profQuer = p.fundo == true and 1e4 or p.fundo; c.taxa = p.taxa or S.sobe.calma return end
	if p and p.tipo == "segue" and p.de and p.de.c and p.de.c.prof then c.profQuer = p.de.c.prof; c.taxa = S.sobe.luta return end      -- filhote: na fundura da mae
	if p and (p.tipo == "cena" or p.tipo == "dorme" or p.tipo == "come") then c.profQuer = 0 return end; if t > (s.tFundo or 0) then s.tFundo = t + U.entre({ 18, 45 }); s.fundoQ = U.rng:NextNumber() < (S.vaiFundo or 0.45) and U.entre(S.mergulho) or 0 end; c.profQuer = s.fundoQ
end
-- ------------------------------------------------------------------ 28/12, pedido do usuario ("animacoes especiais deles no mar"): saltos, giros, cauda e corpo erguido. So imagem: nao ferem nem empurram ninguem
local Players = game:GetService("Players"); local function gente(p, r, menos) for _, q in ipairs(Players:GetPlayers()) do local h = q ~= menos and q.Character and q.Character:FindFirstChild("HumanoidRootPart"); if h and ((h.Position - p) * XZ).Magnitude < r then return true end end return false end
local function aberto(s, d, dist, funda) local o = s.c.pos; for x = 0, dist, 14 do local p = o + d * x; local y = Corpo.piso(p, 8); if not y or Corpo.fundo(p, y) < funda then return false end end; return true end      -- agua funda e sem pedra ate la?
function R.pula(s)                                                           -- montado, nadando depressa em cima da agua: Espaco faz ele saltar
	local J, c, t = S.salto, s.c, os.clock(); if not J or t < (s.tSalto or 0) or not c:livre() or not c.funda or c.sub or (c.prof or 0) > 0.8 or c.vel < J.vel * 0.62 or s.ch or s.controla then return end; s.tSalto = t + 0.4; if not aberto(s, c:frente(), J.dist * c.k, J.funda * c.k) then return end
	s.tSalto = t + c:agir(J.clipe, { mistura = 0.22, solta = 0.35, vel = math.clamp(c.vel / J.vel, 1, 1.25) }) + 1
end
function R.saltos(s, p)                                                      -- ganha velocidade e salta uma, duas ou tres vezes. J.gira: as vezes desce antes, rodopiando, e sai saltando
	local J, c, t = S.salto, s.c, os.clock(); local k = c.k; if not p.ini then p.ini = t; p.n = 0; p.max = U.rng:NextInteger(1, J.max); p.fundo = 0; p.taxa = S.sobe.luta; if J.gira and U.rng:NextNumber() < 0.5 then p.gira = 2; p.fundo = 13 * k end end
	if t - p.ini > 40 or p.n >= p.max and c:livre() then c:parar(); s.plano = nil return end; if not c:livre() then c:ir(c.pos + c:frente() * 60, J.vel) return end
	if not p.d or t > p.tD then p.tD = t + 1.2; local f = p.d or c:frente(); p.d = nil; for i = 0, 11 do local a = math.ceil(i / 2) * (i % 2 == 0 and 1 or -1) * 0.524; local d = CFrame.Angles(0, a, 0):VectorToWorldSpace(f); if aberto(s, d, J.dist * 1.5 * k, J.funda * k) and not gente(c.pos + d * J.dist * 0.5 * k, J.dist * 0.55 * k) then p.d = d break end end; if not p.d then c:parar(); s.plano = nil return end end
	c:ir(c.pos + p.d * 60, J.vel); if c.vel < J.vel * 0.7 or c:frente():Dot(p.d) < 0.95 then return end
	if p.gira then if (c.prof or 0) > 9 * k then p.gira -= 1; c:agir(J.gira, { mistura = 0.25 }); c.acao.cena = true; if p.gira <= 0 then p.gira = nil; p.fundo = 0 end elseif t - p.ini > 9 then p.gira = nil; p.fundo = 0 end return end
	if (c.prof or 0) < 0.6 and t > (p.tS or 0) then local nome = J.outro and s.op.k > 0.6 and U.rng:NextNumber() < 0.4 and J.outro or J.clipe; p.n += 1; p.tS = t + c:agir(nome, { mistura = 0.25, solta = 0.35 }) + U.entre({ 0.7, 2 }); c.acao.cena = true end
end
function R.mostra(s, p)                                                      -- parado em cima da agua: ergue o corpo, olha em volta, bate a cauda, rola
	local L, c, t = S.mostra, s.c, os.clock(); if not p.ini then p.ini = t; p.fundo = 0; p.taxa = S.sobe.luta; p.n = U.rng:NextInteger(1, 2); p.q = L[U.rng:NextInteger(1, #L)] end; c:parar()
	if p.fez then if c:livre() and t - p.fez > 1.2 then p.n -= 1; p.fez = nil; p.ini = t; p.q = L[U.rng:NextInteger(1, #L)]; if p.n <= 0 then s.plano = nil end end return end
	if t - p.ini > 26 then s.plano = nil return end; if (c.prof or 0) < 0.6 and c.funda and c.vel < 2 and c:livre() then if (c.limite or 0) < p.q[2] * c.k or gente(c.pos, 26 * c.k) then s.plano = nil return end; p.fez = t; c:agir(p.q[1], { trava = true, mistura = 0.4, solta = 0.45 }); c.acao.cena = true end
end
function R.segue(s, h, dt)                                                   -- companheiro: o dono foi para longe da agua, ele espera na beira
	local t = os.clock(); if t > (s.tAlc or 0) then s.tAlc = t + 0.5; s.alc = Corpo.alcanca(h.Position) end; if s.alc then local L = S.mostra; if L and s.c.funda and not s.andando and (s.quieto or 0) > 14 and t > (s.tMostra or 0) and s.c:livre() and not s.c.postura then s.tMostra = t + U.entre({ 24, 50 }); local q = L[1]; if (s.c.limite or 0) > q[2] * s.c.k then s.c:agir(q[1], { trava = true, mistura = 0.4, solta = 0.45 }) end end; return false end; local c = s.c; local v = (h.Position - c.pos) * XZ; if v.Magnitude > 46 and v.Magnitude < 150 and c.preso < 0.6 and not s.beira then c:ir(h.Position, C.andar) else s.beira = v.Magnitude < 200; c:parar(v.Magnitude < 200 and v.Magnitude > 2 and h.Position or nil) end
	if v.Magnitude > 60 then s.beira = nil end; c.preso = math.min(c.preso, 1); s.andando = false; s.quieto = 0; c.calmo = "Repouso"; return true
end
-- a presa ou o inimigo saiu para onde ele nao chega: vai ate a beira, espera um pouco e desiste por alguns segundos
local pode = IA.pode; function IA.pode(s, a) return pode(s, a) and not (s.semAlc and (s.semAlc[a] or 0) > os.clock()) end
function R.sempre(s, q)
	local t, c = q.t, s.c; if c.funda and q.db < 14 * q.k then local dy = q.r.Position.Y - (c.pos.Y + B.boca[2] * 0.7 * q.k); if math.abs(dy) > 5 * q.k + 4 and not R.voa(q.a, 14) then s.tPerto = t; c:ir(q.r.Position, C.velRonda or C.andar) return true end end      -- esta por cima ou por baixo dele: muda de altura antes de morder
	if t > (s.tAlc2 or 0) then s.tAlc2 = t + 0.4; s.longeAgua = q.db > 2 and not Corpo.alcanca(q.r.Position) or R.voa(q.a, 14) end; if not s.longeAgua then s.nAlc = 0 return false end
	s.nAlc = (s.nAlc or 0) + q.dt; s.tPerto = t; if s.nAlc > (q.caca and 12 or 5) then s.nAlc = 0; s.semAlc = s.semAlc or {}; s.semAlc[q.a] = t + 9; return true end
	if c.preso > 0.5 or q.d < 12 then c.preso = math.min(c.preso, 0.6); c:parar(q.r.Position) else c:ir(q.r.Position, C.correr * 0.75) end; return true
end
return R
end
