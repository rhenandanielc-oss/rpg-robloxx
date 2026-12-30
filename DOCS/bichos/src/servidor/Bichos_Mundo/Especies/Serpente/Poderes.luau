-- Poderes da Serpente Marinha (28/12). Espiral Aquatica: enrola e aperta 3 s, com uma descarga por segundo; o ultimo aperto atordoa. Investida Submersa: some debaixo da agua (ou rasteja pela praia), persegue e sai com uma descarga em volta.
-- Correnteza: a agua corre para onde ela aponta, arrasta os inimigos e empurra os amigos. Passivas: Mordida Profunda (sangra) e Anfibia Eletrica (percebe quem se mexe perto). A mae dorme enrolada em volta do ninho.
local V = Vector3.new; local XZ, UP = V(1, 0, 1), V(0, 1, 0)
return function(X)
local C, Est = X.C, X.Est; local G = C.poderes; local IA = X.pega("IA"); local U = IA.util; local Corpo = X.pega("Corpo"); local Mar = require(script.Parent.Parent.Parent.Base.Mar)(X); local W = {}; local agora = U.agora
local function porte(a) return a:FindFirstChildOfClass("Humanoid") and "pequeno" or ({ gigante = "colossal" })[a:GetAttribute("Porte") or ""] or a:GetAttribute("Porte") or "pequeno" end
-- descarga: dano de raio (+25% em quem esta na agua) e, no maximo uma vez a cada 4 s no mesmo alvo, atordoa pelo tamanho
local function choque(s, a, fator, op)
	op = op or {}; local m = Mar.molhado(a); local r = s:ferir(a, C.golpe * fator * (m and C.choque.molhado or 1), s.c.pos, { livre = op.livre, el = "raio", choque = true }); if r == "nada" or r == "perfeito" then return r end
	IA.mostrar("choque", { m = s.m, r = U.raizDe(a), k = s.c.k, forte = op.tonto }); if op.tonto then s.tCh = s.tCh or {}; local t = os.clock(); if t > (s.tCh[a] or 0) then s.tCh[a] = t + C.choque.cada; Est.tonto(a, C.choque.tonto[porte(a)] or 0.2, s.m) end end; return r
end
function W.acertou(s, a, _, op) if not op.choque then Est.mal(a, { tipo = "sangra", dano = C.sangra.dano * math.max(0.4, s.dano), seg = C.sangra.seg, max = C.sangra.max, de = s.m }) end end      -- Mordida Profunda: este sangramento pode matar
local function noMar(s, n) return s.c.funda and n or n .. "T" end      -- 28/12: no mar ela se ergue da agua e se joga; na praia, os movimentos rentes ao chao
-- ------------------------------------------------------------------ Espiral Aquatica
local function espiral(s, a)
	local K, c = G.espiral, s.c; s:lancar("espiral", "EspiralAquatica", false, { clipe = noMar(s, "EspiralEntra"), bate = 0.62, vel = 1.15, mistura = 0.1, solta = 0.05, preso = true, depois = 0.2 }, function()
		local x = a; if not (x and U.vivo(x) and s:naFrente(x, K.alcance, K.meia, c:lugar(9), 9)) then x = nil; local f = c:frente(); for _, y in ipairs(s:emVolta(K.alcance * c.k + 4)) do if not x and s:naFrente(y, K.alcance, K.meia, c:lugar(9), 9) and (U.raizDe(y).Position - c.pos):Dot(f) > 0 then x = y end end end
		if not x then s:fimPoder("EspiralAquatica") return end; local L = K.passos; local ok = s:prender(x, { nome = "EspiralAquatica", passos = L, lugar = CFrame.new(0, 3.2, -11), clipe = noMar(s, "EspiralAperta"), solta = noMar(s, "EspiralSolta"), alcance = K.alcance, larga = K.larga, fecha = 0.3, el = "agua",
			aperto = function(y, n) local fim = s.presoDe and n >= s.presoDe.n; choque(s, y, K.raio, { livre = true, tonto = fim }); if fim then s.m:SetAttribute("ApertoFinal", agora()) end end }); if not ok then s:fimPoder("EspiralAquatica") end
	end)
end
-- ------------------------------------------------------------------ Investida Submersa
local function emerge(s, por)
	local K, c = G.investida, s.c; s.controla = nil; s.sumida = nil; s.m:SetAttribute("Sumida", nil); c.profQuer = 0; if not U.vivo(s.m) or por == "parou" then return end; if c.funda then c.taxa = 26; c.vy = math.max(c.vy or 0, 16) end
	if por ~= "trombou" then c:agir(noMar(s, "InvestidaFim"), { trava = not s.montada, vira = true, mistura = 0.08, solta = 0.3, vel = 1.2 }) end
	if por == "trombou" then return end                                          -- bateu na pedra: fica tonta, sem descarga
	task.delay(0.26, function() if not U.vivo(s.m) then return end; local p = c:lugar(C.corpo.pega * 0.8) + UP * 1.6 * c.k; local r = K.explode * math.max(0.7, c.k); s.m:SetAttribute("Descarga", agora()); IA.mostrar("descarga", { m = s.m, p = p, raio = r, k = c.k, agua = c.funda }); for _, x in ipairs(s:emArea(p, r, { alto = 7, baixo = 8 })) do choque(s, x[1], K.choque, { tonto = true }) end end)
end
local function investida(s, a, d)
	local K, c = G.investida, s.c; local agua = c.funda
	local function vai()
		if not U.vivo(s.m) or s.presoDe or not (s.est == "luta" or s.est == "montado" or s.est == "caca") then return end; local r = a and U.vivo(a) and U.raizDe(a); local v = r and (r.Position - c.pos) * XZ or d or c:frente(); v = v.Magnitude > 0.5 and v.Unit or c:frente()
		if agua then s.controla = true; c.vert = nil; c.taxa = 34; c.profQuer = math.max(K.fundo * c.k, r and c:profDe(r.Position.Y) - 1 or (c.prof or 0) + 1); s.sumida = true; s.m:SetAttribute("Sumida", true) end
		s:investir("investida", r and a or nil, v, { nome = "InvestidaSubmersa", alcance = (agua and K.alcance or K.alcTerra) * math.max(0.75, c.k), vel = agua and K.vel or K.velTerra, agua = true, giro = K.giro, el = "agua", umSo = true, meia = 3.4, fim = function(por) emerge(s, por) end })
	end
	if s.montada or s.est == "caca" then vai() else s.m:SetAttribute("Preparando", "InvestidaSubmersa"); c:parar(a and U.raizDe(a) and U.raizDe(a).Position); c:agir(agua and "Mergulhar" or "Ameaca", { trava = true, vira = true, vel = 2.2, mistura = 0.12, solta = agua and 0.3 or 0.9, fim = function() s.m:SetAttribute("Preparando", nil); vai() end }) end
end
-- ------------------------------------------------------------------ Correnteza
local function correnteza(s, dir)
	local K = G.correnteza; s:lancar("correnteza", "Correnteza", false, { clipe = noMar(s, "Correnteza"), bate = 0.9, vel = 1.1, trava = not s.montada, solta = 0.35 }, function()
		local c = s.c; local k = math.max(0.7, c.k); local agua = c.funda; local d = (dir and dir * XZ or V()); d = d.Magnitude > 0.1 and d.Unit or c:frente(); local comp, larg = (agua and K.comp or K.compTerra) * k, K.larg * k; local o = c.pos + d * 6 * k; o = V(o.X, agua and c.sup or c.pos.Y, o.Z); local lt = V(-d.Z, 0, d.X)
		IA.mostrar("corrente", { m = s.m, o = o, dir = d, comp = comp, larg = larg, seg = K.dura, agua = agua, k = k }); s.m:SetAttribute("CorrentezaAte", agora() + K.dura)
		task.spawn(function()
			local fim, levou, tR = os.clock() + K.dura, {}, 0; local quanto = { pequeno = 1, medio = 0.6, grande = 0.3, colossal = 0 }
			while os.clock() < fim and s.m.Parent and U.vivo(s.m) do
				local t = os.clock(); local raio = t > tR; if raio then tR = t + 1 end
				local function dentro(p, rr) local v = p - o; local x = v:Dot(d); return x > -3 - rr and x < comp + rr and math.abs(v:Dot(lt)) < larg / 2 + rr and p.Y - o.Y < 10 + rr and p.Y - o.Y > -14 - rr end
				for _, a in ipairs(s:emVolta(comp + 30, true)) do local r = U.raizDe(a); if r and dentro(r.Position, U.raioDe(a) * 0.7) and not U.desviou(a) then
					local lim = K.arrasta * (quanto[porte(a)] or 1); Est.devagar(a, "agua", K.lento, 0.6); if (levou[a] or 0) < lim then levou[a] = (levou[a] or 0) + K.vel * 0.28; Est.empurra(a, d * K.vel) end; if raio then choque(s, a, K.choque, { livre = true }) end end end
				if dentro(c.pos, 6 * k) and c.nadando then s:impulsionar("corrente", 1 + K.aliado, 0.6); s.m:SetAttribute("Impulso_corrente", agora() + 0.6) end
				local ch = s.plr and s.plr.Character; local h = ch and U.raizDe(ch); if h and not s.carona and dentro(h.Position, 1.5) and Mar.molhado(ch) then Est.animar(ch, "corrente", K.aliado, 0.6) end
				if s.H then for _, q in ipairs(s.H.membros) do if q ~= s and U.vivo(q.m) and dentro(q.c.pos, 5 * q.c.k) and q.c.nadando then Est.animar(q.m, "corrente", K.aliado, 0.6) end end end; task.wait(0.28)
			end
		end)
	end)
end
-- ------------------------------------------------------------------ cabeca
W.segue, W.sempre, W.saltos, W.mostra = Mar.segue, Mar.sempre, Mar.saltos, Mar.mostra
function W.pensar(s)
	local c, m = s.c, s.m; Mar.pensar(s); if not s.pronta1 then s.pronta1 = true; m:SetAttribute("SemEmboscada", true) end; s:farejar(C.vibra, 1)
	if s.sumida and not s.ch then s.controla = nil; s.sumida = nil; m:SetAttribute("Sumida", nil) end
	local p = c.postura; if (p == "Vigia" or p == "Deitado") and not c.fica then local N = p == "Vigia" and s.H and s.H.ninho; c:anel(N and N.c0 - UP * 0.1 or nil, N and N.nor or c.norm) end
	-- saiu da volta do ninho: escorrega de re para a agua antes de virar, senao o corpo varreria o ninho
	local N0 = s.H and s.H.ninho; if N0 and not c.fica and not p and c.dest and not c.recua and c:livre() and (c.pos - N0.posto).Magnitude < 5 and ((c.dest - N0.posto) * XZ).Magnitude > 5 then c.recua = { resta = 19 * c.k, v = 13 } end
	local F = c.fica; if F and p == "Vigia" then local N = s.H and s.H.ninho; local pl = s.plano; local x = s.H and select(1, s.H:intruso(s)); local r = x and U.raizDe(x); if r then local v = (r.Position - F.c0) * XZ; F.para = math.atan2(-v.X, -v.Z) elseif N and pl and pl.ate and pl.ate - os.clock() < 9 then local v = N.posto - N.postoOlha; F.para = math.atan2(-v.X, -v.Z) end end      -- vira a cabeca para quem chega; antes de sair, aponta para a agua
end
function W.largar(s) if s.sumida and not s.ch then s.sumida = nil; s.controla = nil; s.m:SetAttribute("Sumida", nil) end end
function W.luta(s, q)
	if s.dano < 0.6 or q.t < (s.tLinha or 0) then return false end; local k, r = q.k, U.rng:NextNumber()
	if q.d > G.espiral.de * k and q.d < G.espiral.ate * k + U.raioDe(q.a) and q.f > 0.8 and s:pronto("espiral") and not q.sentado then s.tLinha = q.t + 0.6; if r < 0.7 then espiral(s, q.a) return true end end
	if q.ve and q.d > G.investida.de * k and q.d < G.investida.ate and q.f > 0.6 and s:pronto("investida") then s.tLinha = q.t + 0.4; if r < 0.75 and s.c:linhaLivre(q.r.Position) then investida(s, q.a) return true end end
	if not q.caca and q.d < 24 and q.f > 0.7 and s:pronto("correnteza") and r < (q.vida < 0.6 and 0.4 or 0.12) then s.tLinha = q.t + 0.6; correnteza(s, q.n) return true end
	return false
end
function W.caca(s, q) if q.d > 16 * q.k and q.d < 30 and q.f > 0.8 and s:pronto("investida") and s.c:linhaLivre(q.r.Position) then investida(s, q.a) return true end return false end
function W.poder(s, n, dir)
	if n == "espiral" then local _, a = s:mira(dir, G.espiral.alcance * s.c.k + 6, 90); espiral(s, a) elseif n == "investida" then local d, a = s:mira(dir, G.investida.alcance + 6, 80); investida(s, a, d) elseif n == "correnteza" then local d = s:mira(dir, 40, 60); correnteza(s, d) else return false end; return true
end
-- ------------------------------------------------------------------ rotina: ronda por baixo; de noite dorme enrolada na praia ou boiando
function W.ronda(s, p)
	local c, t, H = s.c, os.clock(), s.H; if not p.ini then p.ini = t; p.n = 0; p.fundo = U.entre(C.mar.mergulho) end; if p.p and not (s:longe(p.p) < 9 or c.preso > 3) and t - p.ini < 60 then s:seguir(p.v) return end
	c.preso = 0; if p.n >= 3 or t - p.ini > 60 then c:parar(); s.plano = nil return end; p.n += 1; p.p = H:passeio(s); p.v = U.rng:NextNumber() < 0.3 and C.trotar or C.andar; if p.p then s:rumar(p.p) else p.n = 3 end
end
function W.cama(H, s)
	local L = #H.mapa.praia > 0 and U.rng:NextNumber() < 0.5 and H.mapa.praia or H.mapa.agua; if #L == 0 then return nil end
	for _ = 1, 14 do local p = H.mapa:pos(L[U.rng:NextInteger(1, #L)]); if (p - s.c.pos).Magnitude < 260 then local q = H:cabe(p, s, 26); if q then local ok = true; if L == H.mapa.praia then for i = 0, 5 do local a = i * 1.047; local y = Corpo.piso(q + V(math.cos(a), 0, math.sin(a)) * 8, 6); if not y or math.abs(y - q.Y) > 1.8 then ok = false end end end; if ok then s.vaga = q return q end end end end
end
-- ------------------------------------------------------------------ ninho: a mae chega da agua, enrola-se em volta dele, e de tempos em tempos sai para nadar (e a hora de tentar)
local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude
function W.lugarNinho(H, pasta)
	local mae = H:papel("mae"); local k = mae and mae.c.k or 1; local R = C.mar.anel * k; lv.FilterDescendantsInstances = { workspace.Terrain, pasta }; local mel, nota
	for _, p in ipairs(H.casa) do local y = Corpo.piso(p, 12); if y then local c0 = V(p.X, y, p.Z); local h, pior, sx, sz = {}, 0, 0, 0
		for i = 0, 11 do local a = i / 12 * 6.2832; h[i] = (Corpo.piso(c0 + V(math.cos(a), 0, math.sin(a)) * (R + 0.6), 10) or y - 50) - y; sx += h[i] * math.cos(a); sz += h[i] * math.sin(a) end; local nor = V(-sx / 6 / R, 1, -sz / 6 / R).Unit; for i = 0, 11 do local a = i / 12 * 6.2832; pior = math.max(pior, math.abs(h[i] - (math.cos(a) * sx + math.sin(a) * sz) / 6)) end
		if pior < 1.8 and #workspace:GetPartBoundsInBox(CFrame.new(c0 + UP * 4.5), V(R * 2 + 4, 6, R * 2 + 4), lv) == 0 then for i = 0, 23 do
			local a = i / 24 * 6.2832; local d = V(math.cos(a), 0, math.sin(a)); local rt = V(-d.Z, 0, d.X); local q = c0 - rt * R; local yq = Corpo.piso(q, 10); local n = pior * 2
			if yq and Corpo.margem(V(q.X, yq, q.Z)) and Corpo.margem(V(q.X, yq, q.Z) + d * 9, 8) then
				for x = 6, 30, 6 do local w = q - d * x; local z = Corpo.piso(w, 12); if not z or z > yq + 1.6 then n += 6 else n += math.max(0, z - yq) end; if x < 27 then local g = q + d * x; z = Corpo.piso(g, 14); if not z or math.abs(z - yq) > 3 then n += x < 13 and 5 or 2 end end end
				local e = q - d * 26; local z = Corpo.piso(e, 14); if not z or Corpo.fundo(e, z) < C.mar.raso * 0.8 then n += 4 end; if not nota or n < nota then nota = n; mel = { c0, V(q.X, yq, q.Z), d, nor } end
			end end end end; task.wait() end
	if not mel or nota > 14 then return nil end; H.norNinho = mel[4]; H.preNinho = mel[2] - mel[3] * 24; return mel[1], mel[2], mel[3], nota
end
function W.fazNinho(n, c0, BI) return BI.Ninhos.selvagem(n, c0, X.id, 0.42, "palha") end
function W.planeja(H, s)
	local N = H.ninho; if s.papel ~= "mae" or not N then return nil end; N.nor = N.nor or H.norNinho; local t = os.clock(); local d = (s.c.pos - N.posto).Magnitude
	if s.saiu then if s.saiu == 1 then s.saiu = 2; local L = H.mapa.agua; for _ = 1, 30 do local p = H.mapa:pos(L[U.rng:NextInteger(1, #L)]); local x = ((p - N.c0) * XZ).Magnitude; if x > 34 and x < 150 then return { tipo = "anda", p = p, vel = C.andar, fundo = 8, perto = 8, depois = { tipo = "olha", ate = t + 30, fundo = 6 } } end end end; s.saiu = nil end
	local fica = { tipo = "dorme", postura = "Vigia", dura = { 60, 120 } }; s.saiu = 1; if d < 2.5 and s.c:frente():Dot(((N.postoOlha - N.posto) * XZ).Unit) > 0.95 then return fica end
	return { tipo = "anda", p = H.preNinho, perto = 5, depois = { tipo = "olha", olha = N.postoOlha, ate = 0, depois = { tipo = "anda", p = N.posto, perto = 1.4, vel = C.andar * 0.6, depois = fica } } }
end
return W
end
