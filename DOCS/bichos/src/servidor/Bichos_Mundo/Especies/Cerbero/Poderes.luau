-- Poderes do Cerbero (28/12), iguais aos aprovados pelo usuario em novembro. Sol Infernal: as tres cabecas juntam uma bola de fogo gigante que persegue o alvo e explode. Investida Sombria: impulso; passa por cima dos pequenos, para e morde
-- com as tres cabecas os grandes; depois corre 40% mais rapido e deixa rastro de sombra. Furia: rugido que enfraquece quem esta perto e, por 8 s, cada cabeca morde sozinha quem estiver ao alcance.
-- Passivas: Vigilia (mostra ao dono quem se esconde; metade do atordoamento) e Pelagem Infernal (nao queima; couraca no Config).
local Run = game:GetService("RunService"); local V = Vector3.new; local XZ = V(1, 0, 1)
return function(X)
local C, Est = X.C, X.Est; local G = C.poderes; local IA = X.pega("IA"); local U = IA.util; local W = {}; local agora = U.agora
local CAB = { C = 0.3, E = -5.3, D = 6.5 }                                   -- lado de cada boca (studs, + = esquerda dele; medido no corpo final: a cabeca E fica a DIREITA dele)
local function lado(s, a) local r = U.raizDe(a); if not r then return 0 end; local f = s.c:frente(); return ((r.Position - s.c.pos) * XZ):Dot(V(-f.Z, 0, f.X)) end
local function cabeca(s, a, menos) local x = -lado(s, a) / s.c.k; local mel, md; for n, l in pairs(CAB) do local d = math.abs(l - x); if n ~= menos and (not md or d < md) then mel, md = n, d end end; return mel end
function W.basico(s, parado)                                                 -- morde a cabeca mais perto do alvo, revezando; alvo alto = mordida alta
	local a = s.alvo; if not a or not U.raizDe(a) then return nil end; local n = cabeca(s, a, s.seguidos % 3 == 0 and s.ultCab or nil); s.ultCab = n; if not parado then return "MordidaMov" .. n end
	if not a:FindFirstChildOfClass("Humanoid") and U.raioDe(a) > 3.4 or U.raizDe(a).Position.Y - s.c.pos.Y > 6.5 * s.c.k then return "Mordida" .. n end; return "Bote" .. n
end
local function sol(s, a, dir)
	local K, c, m = G.sol, s.c, s.m; s:impulsionar("sol", 1 - K.lento, K.carga + 0.1); m:SetAttribute("SolDe", agora()); s.sol = true; s.solAte = os.clock() + K.carga + 0.6
	s:lancar("sol", "SolInfernal", c:clipe("SolInfernalMov") ~= nil, { clipe = "SolInfernal", mov = "SolInfernalMov", bate = K.carga, bateMov = K.carga, solta = 0.35, fim = function() s.sol = nil; m:SetAttribute("SolDe", nil) end }, function()
		s.sol = nil; m:SetAttribute("SolDe", nil); m:SetAttribute("Sol", agora()); local o = c:lugar(K.sai[1]) + V(0, K.sai[2] * c.k, 0); local alvo = a and U.vivo(a) and a or nil; if not alvo and s.montada then dir, alvo = s:mira(s.miraDir or dir, K.ate + 8, 80) end
		local r = alvo and U.raizDe(alvo); local v = r and r.Position - o or (dir or c:frente()) * K.ate + V(0, -K.sai[2] * c.k, 0); local raio = K.raio * math.max(0.6, c.k); local certo
		s:atirar({ tipo = "sol", de = o, dir = v.Unit, alc = K.alc, vel = K.vel, giro = K.giro, alvo = alvo, raio = K.acerto * c.k * 0.75, alto = K.acerto * c.k * 0.75, ao = function(x) certo = x; if s:ferir(x, C.golpe * K.fator, o, { el = "fogo" }) ~= "nada" then Est.mal(x, { tipo = "queima", dano = C.golpe * K.queima, seg = K.seg, de = m, el = "fogo", leve = true }) end end,
			fim = function(p) for _, x in ipairs(s:emArea(p, raio, { alto = 9, baixo = 12 })) do if x[1] ~= certo and s:ferir(x[1], C.golpe * K.explode, p, { el = "fogo" }) ~= "nada" then Est.mal(x[1], { tipo = "queima", dano = C.golpe * K.queima, seg = K.seg, de = m, el = "fogo", leve = true }) end end end })
	end)
end
local function apto(s) return U.vivo(s.m) and not s.tonto and s.est ~= "caido" and not s.m:GetAttribute("Incapacitado") and not s.m:GetAttribute("Petrificado") end      -- tonto, caido ou petrificado: a mordida marcada nao sai
local function mordeGrande(s, a)                                             -- parou no grande: C, E e D mordem em seguida
	local K = G.investida; for i, t in ipairs({ 0.6, 1.13, 1.7 }) do task.delay(t, function() if apto(s) and a.Parent and U.vivo(a) and s:naFrente(a, C.corpo.pega * 1.5, 7, s.c:lugar(C.corpo.pega * 0.8) + V(0, 5, 0), 18) then s:ferir(a, C.golpe * K.morde, s.c:boca(), {}); s.m:SetAttribute("Acertou", agora()); s.m:SetAttribute("Bateu", "Mordida" .. ({ "C", "E", "D" })[i] .. "#" .. math.floor(agora() * 10)) end end) end
end
local function investida(s, a, dir)
	local K, c, m = G.investida, s.c, s.m; m:SetAttribute("Preparando", "InvestidaSombria"); if a then c:parar(U.raizDe(a).Position) else c:parar(c.pos + (dir or c:frente()) * 40) end; local grande
	c:agir("InvestidaInicio", { trava = true, vira = true, vel = s.montada and 1.4 or 1, mistura = 0.1, solta = 0.1, tAo = K.impulso, ao = function()
		m:SetAttribute("Preparando", nil); if not U.vivo(m) or s.presoDe or not (s.est == "luta" or s.est == "montado") then return end; local alvo = a and U.vivo(a) and a or nil; local d = alvo and (U.raizDe(alvo).Position - c.pos) * XZ or dir or c:frente(); d = d.Magnitude > 0.5 and d.Unit or c:frente()
		s:investir("investida", alvo, d, { nome = "InvestidaSombria", alcance = s.montada and 26 or K.alcance, el = "fogo", impacto = function(x) local p = x:GetAttribute("Porte"); if p == "grande" or p == "gigante" or p == "colossal" then grande = x end end, fim = function(por)
			if por == "impacto" and grande then mordeGrande(s, grande) end; if por ~= "trombou" and U.vivo(m) then s:impulsionar("investida", 1.4, K.seg); s.rastroAte = os.clock() + K.seg; m:SetAttribute("SombraAte", agora() + K.seg) end end })
	end })
end
local function furia(s)
	local K, m = G.furia, s.m; s:lancar("furia", "FuriaTresCabecas", false, { clipe = "FuriaRugido", bate = 0.27, vel = 1.3, solta = 0.3 }, function()
		m:SetAttribute("Rugiu", agora()); for _, x in ipairs(s:emArea(s.c.pos, K.raio * math.max(0.6, s.c.k), { alto = 30, baixo = 14 })) do Est.devagar(x[1], "sombra", K.lento, K.seg); Est.fraco(x[1], K.seg, K.fraco) end
		s.furia = os.clock() + K.dura + 1.6; m:SetAttribute("FuriaAte", agora() + K.dura + 1.6); s.velAtaque = 1 + K.ataque
	end)
end
local function cabecas(s, t)                                                 -- na Furia as cabecas livres mordem outros inimigos ao alcance
	if t < (s.tCab or 0) or s.ch or s.presoDe or s.c.acao and s.c.acao.trava then return end; s.tCab = t + G.furia.cada; local usadas = { [s.ultCab or ""] = true }; local n = 0
	for _, a in ipairs(s:emVolta(C.corpo.pega * 1.6 * s.c.k + 4)) do if n < 2 and (a ~= s.alvo or n == 0) and s:naFrente(a, C.corpo.pega * 1.35, 9, s.c:lugar(C.corpo.pega * 0.8) + V(0, 4, 0), 16) then
		local h = cabeca(s, a, s.ultCab); if h and not usadas[h] then usadas[h] = true; n += 1; local f = s.c:faixa("MordidaMov" .. h); if f then f:Play(0.08, 1, 1.25) end
			task.delay(0.24, function() if apto(s) and a.Parent and s:naFrente(a, C.corpo.pega * 1.4, 9, s.c:lugar(C.corpo.pega * 0.8) + V(0, 4, 0), 16) and s:ferir(a, C.golpe * G.furia.cabeca, s.c:boca(), {}) ~= "nada" then s.m:SetAttribute("Acertou", agora()) end; s.m:SetAttribute("Bateu", "MordidaMov" .. h .. "#" .. math.floor(agora() * 10)) end) end end end
end
function W.bater(s, a, dano, op)
	if s.furia and os.clock() < s.furia then dano *= 1 + G.furia.forca end; if op.investe then local p = a:GetAttribute("Porte"); if p == "grande" or p == "gigante" or p == "colossal" then dano *= G.investida.grande end end; return dano
end
function W.largar(s) if s.sol then s.sol = nil; s.m:SetAttribute("SolDe", nil); s.rec.sol = math.min(s.rec.sol, os.clock() + G.sol.recarga * 0.5) end end      -- carga interrompida: a bola se desfaz e a recarga cai pela metade
function W.pensar(s)
	local t, m = os.clock(), s.m; if s.furia then if t > s.furia then s.furia = nil; s.velAtaque = nil; m:SetAttribute("FuriaAte", nil) elseif t > s.furia - G.furia.dura and (s.est == "luta" or s.est == "montado") then cabecas(s, t) end end
	if s.sol and t > (s.solAte or 0) then W.largar(s) end                       -- a carga foi cortada por outra acao
	s:trilhar(G.investida, "sombra", s.ch ~= nil or (s.rastroAte or 0) > t and math.abs(s.c.vel) > 6); s:farejar(C.vigilia)
	if not s.imune then s.imune = true; m:SetAttribute("Imune_queima", true); m:SetAttribute("ResisteTonto", C.vigilia.tonto) end
end
function W.luta(s, q)                                                        -- o que o selvagem (e o companheiro defendendo) escolhe
	local k = q.k; local r = U.rng:NextNumber(); if q.caca then if q.ve and q.d > 16 * k and q.d < G.investida.ate and s:pronto("investida") and q.f > 0.6 and s.c:linhaLivre(q.r.Position) then investida(s, q.a) return true end return false end
	if s:pronto("furia") and q.db < 20 and (q.vida < 0.7 and r < 0.25 or r < 0.05) then furia(s) return true end
	if not q.ve or q.t < (s.tLinha or 0) then return false end
	if q.d > G.sol.de * k and q.d < G.sol.ate and s:pronto("sol") and q.f > 0.3 and r < 0.35 then s.tLinha = q.t + 0.5; sol(s, q.a) return true end
	if q.d > G.investida.de * k + 3 and q.d < G.investida.ate and s:pronto("investida") and q.f > 0.55 then s.tLinha = q.t + 0.35; if s.c:linhaLivre(q.r.Position) then investida(s, q.a) return true end end
	return false
end
function W.poder(s, n, dir)
	if s.sol then return false end; s.miraDir = dir
	if n == "furia" then furia(s) elseif n == "sol" then local d, a = s:mira(dir, G.sol.ate + 8, 80); sol(s, a, d) elseif n == "investida" then local d, a = s:mira(dir, G.investida.ate, 80); investida(s, a, d) else return false end; return true
end
local _ = Run; return W
end
