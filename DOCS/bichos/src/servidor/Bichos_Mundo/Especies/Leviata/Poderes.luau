-- Poderes do Leviata Jovem (28/12). Onda Titanica: uma onda que corre 60 studs a frente e empurra pelo tamanho. Mergulho Abissal: some no fundo por ate 4 s (tiro de longe nao pega), passa por baixo e sai com um salto que derruba,
-- mais o Rugido Oceanico. Ruptura das Mares: redemoinho em volta dele. Passivas: Porte Colossal (mar aberto rapido, canal estreito lento) e Pele Abissal. A mae guarda o ninho no fundo e sobe longe para respirar: e a hora de tentar.
local V = Vector3.new; local XZ, UP = V(1, 0, 1), V(0, 1, 0)
return function(X)
local C, Est = X.C, X.Est; local G = C.poderes; local IA = X.pega("IA"); local U = IA.util; local Corpo = X.pega("Corpo"); local Mar = require(script.Parent.Parent.Parent.Base.Mar)(X); local W = {}; local agora = U.agora; local B = C.corpo
local function porte(a) return a:FindFirstChildOfClass("Humanoid") and "pequeno" or ({ gigante = "colossal" })[a:GetAttribute("Porte") or ""] or a:GetAttribute("Porte") or "pequeno" end
local function pesa(x) return x ~= "nada" and x ~= "perfeito" and x ~= "esquivou" end
local function leva(a, d, quanto, vel) task.spawn(function() local r = quanto; while r > 0.5 and a.Parent and U.vivo(a) do Est.empurra(a, d * vel); r -= vel * 0.28; task.wait(0.28) end end) end
-- ------------------------------------------------------------------ Onda Titanica
local function onda(s, a, d)
	local K, c = G.onda, s.c; if not c.nadando then return false end
	s:lancar("onda", "OndaTitanica", false, { clipe = "OndaTitanica", bate = 1.42, vel = 1.2, trava = not s.montada, mistura = 0.2, solta = 0.4 }, function()
		local r = a and U.vivo(a) and U.raizDe(a); local v = r and (r.Position - c.pos) * XZ or d or c:frente(); v = v.Magnitude > 0.5 and v.Unit or c:frente(); local k = math.max(0.7, c.k); local o = c.pos + c:frente() * 10 * k; local y = c.sub and c.pos.Y + 4 * k or c.sup or c.pos.Y; o = V(o.X, y, o.Z); local ate = K.ate * k
		IA.mostrar("lev_onda", { m = s.m, o = o, dir = v, ate = ate, vel = K.vel, ang = K.angulo, k = k, fundo = c.sub or false }); local ja = {}; local t0 = os.clock()
		task.spawn(function() while s.m.Parent and U.vivo(s.m) do local x = (os.clock() - t0) * K.vel; for _, q in ipairs(s:emArea(o, math.min(x + 5, ate), { alto = 10, baixo = c.sub and 16 or 14, cone = { v, K.angulo } })) do local e = q[1]; if not ja[e] then ja[e] = true
				local res = s:ferir(e, C.golpe * K.fator, o, { el = "agua" }); if pesa(res) then Est.devagar(e, "agua", K.lento, K.lentoSeg); local n = K.empurra[porte(e)] or 0; local w = (U.raizDe(e).Position - o) * XZ; if n > 0 then leva(e, w.Magnitude > 1 and (w.Unit + v).Unit or v, n * (res == "acertou" and 1 or 0.5), 34) end end end end
			if x > ate then break end; task.wait(0.07) end end)
	end); return true
end
-- ------------------------------------------------------------------ Mergulho Abissal + Rugido Oceanico
local function rugido(s, p)
	local K, c = G.abissal, s.c; local R = K.rugido * math.max(0.7, c.k); IA.mostrar("lev_rugido", { m = s.m, raio = R, seg = K.seg, k = c.k }); s.m:SetAttribute("Rugiu", agora()); for _, x in ipairs(s:emVolta(R, true)) do if ((U.raizDe(x).Position - p) * XZ).Magnitude < R + U.raioDe(x) then Est.devagar(x, "mar", K.lento, K.seg); Est.fraco(x, K.seg, K.fraco) end end
	local ch = s.plr and s.plr.Character; if ch and U.raizDe(ch) and (U.raizDe(ch).Position - p).Magnitude < R then Est.animar(ch, "mar", K.aliado, K.seg) end; s:impulsionar("mar", 1 + K.aliado, K.seg); if s.H then for _, q in ipairs(s.H.membros) do if q ~= s and U.vivo(q.m) and s:longe(q.c.pos) < R + 20 then Est.animar(q.m, "mar", K.aliado, K.seg) end end end
end
local function acaba(s) s.abis = nil; s.controla = nil; s.c.giro = nil; s.m:SetAttribute("Abissal", nil); s:fimPoder("MergulhoAbissal") end
local function sobe(s)                                                        -- salta para fora: quem esta em cima tem pouco mais de 1 s para sair
	local K, c, A = G.abissal, s.c, s.abis; if not A or A.sobe then return end; A.sobe = true; local r = A.a and U.vivo(A.a) and U.raizDe(A.a); local ate = r and c:profDe(r.Position.Y) or A.de or 0; if ate < 12 * c.k then ate = 0 end; A.fundo = ate > 0; c.emCima = not A.fundo; c.taxa = 62; c.profQuer = ate; c.vert = nil;      -- na superficie salta para fora; no fundo, sobe ate a altura de quem esta la
	 local k = math.max(0.7, c.k); IA.mostrar("lev_aviso", { m = s.m, p = c:lugar(K.frente), raio = K.raio * k, seg = 1.2, fundo = A.fundo })
	c:agir("Emergir", { trava = true, vira = false, vel = 1.38, mistura = 0.12, solta = 0.5, tAo = 1.72, ao = function()
		if not U.vivo(s.m) then return end; local p = c:lugar(K.frente); p = V(p.X, A.fundo and p.Y + 5 * k or c.sup or p.Y, p.Z); s.m:SetAttribute("Caiu", agora()); IA.mostrar("lev_salto", { m = s.m, p = p, raio = K.raio * k, k = k, fundo = A.fundo })
		for _, q in ipairs(s:emArea(p, K.raio * k, { alto = 15 * k, baixo = 12 * k })) do local x = q[1]; local res = s:ferir(x, C.golpe * K.fator, p, { investe = true, el = "agua" }); if pesa(res) then local v = (U.raizDe(x).Position - p) * XZ; local n = G.onda.empurra[porte(x)] or 0; if n > 0 and not x:FindFirstChildOfClass("Humanoid") then leva(x, v.Magnitude > 0.5 and v.Unit or c:frente(), n * 0.6, 30) end end end
		task.delay(0.35, function() if U.vivo(s.m) then rugido(s, c.pos) end end)
	end, fim = function() acaba(s) end }); s.tGolpe = os.clock() + 2.2
end
local function abissal(s, a)
	local K, c, m = G.abissal, s.c, s.m; if not c.funda or (c.limite or 0) < K.min then return false end; s:gasta("abissal"); m:SetAttribute("EmAtaque", "MergulhoAbissal"); m:SetAttribute("Poder", "MergulhoAbissal#" .. math.floor(agora() * 10)); m:SetAttribute("Abissal", true)
	s.abis = { t = os.clock(), a = a, de = c.prof or 0, ate = os.clock() + K.dura + 0.9 }; s.controla = true; c.vert = nil; c.giro = 2.2; c.taxa = 36; c.profQuer = math.max(K.fundo * c.k, a and U.raizDe(a) and c:profDe(U.raizDe(a).Position.Y) + 14 or (c.prof or 0) + 14); c:agir("Mergulhar", { mistura = 0.2, solta = 0.5, vel = 1.9 }); s.tGolpe = os.clock() + 0.5; return true
end
function W.repete(s, n) if n == "abissal" and s.abis then if os.clock() - s.abis.t > 1 then sobe(s) end return true end return false end      -- apertar de novo: sobe antes dos 4 s
-- ------------------------------------------------------------------ Ruptura das Mares
local function ruptura(s)
	local K, c = G.ruptura, s.c; if not c.funda then return false end
	s:lancar("ruptura", "RupturaDasMares", false, { clipe = "RupturaMares", bate = 0.8, vel = 1, trava = true, mistura = 0.3, solta = 0.3, preso = true, depois = 0.3 }, function()
		local k = math.max(0.7, c.k); local o = V(c.pos.X, c.sub and c.pos.Y + 5 * k or c.sup or c.pos.Y, c.pos.Z); local R = K.raio * k; IA.mostrar("lev_ruptura", { m = s.m, o = o, raio = R, seg = K.dura, k = k, fundo = c.sub or false })
		task.spawn(function() local fim, tR = os.clock() + K.dura, 0; while os.clock() < fim and s.m.Parent and U.vivo(s.m) and s.m:GetAttribute("EmAtaque") == "RupturaDasMares" do local t = os.clock(); local bate = t > tR; if bate then tR = t + 1 end
			for _, q in ipairs(s:emArea(o, R, { alto = K.alto, baixo = 30 })) do local x = q[1]; local r = U.raizDe(x); if bate then local res = s:ferir(x, C.golpe * K.fator, o, { livre = true, el = "raio" }); if pesa(res) then IA.mostrar("choque", { m = s.m, r = r, k = c.k }) end end
				local v = (o - r.Position) * XZ; local n = K.quanto[porte(x)] or 0; if n > 0 and v.Magnitude > 3 then Est.empurra(x, (v.Unit + V(-v.Unit.Z, 0, v.Unit.X) * 0.55) * K.puxa * n) end end; task.wait(0.25) end end)
	end); return true
end
local function cauda(s) s:lancar("cauda", "GolpeDeCauda", false, { clipe = "CaudaGolpe", bate = G.cauda.bate, vel = 1.15, trava = not s.montada, solta = 0.3 }, function() local c = s.c; local p = c:lugar(-27) + UP * 4 * c.k; IA.mostrar("lev_cauda", { m = s.m, p = p, k = c.k }); for _, q in ipairs(s:emArea(p, G.cauda.raio * c.k, { alto = 12, baixo = 12 })) do s:ferir(q[1], C.golpe * G.cauda.fator, p, { el = "fisico" }) end end); return true end
-- ------------------------------------------------------------------ passivas
local function largura(s)                                                     -- quanto de agua funda ha de um lado a outro dele
	local c = s.c; local d = c:frente(); local l = V(-d.Z, 0, d.X); local tot = 0; for _, z in ipairs({ 1, -1 }) do for r = 12, 48, 12 do local p = c.pos + l * z * r * c.k; local y = Corpo.piso(p, 8); if not y or Corpo.fundo(p, y) < B.calado * c.k + 0.5 then break end; tot += 12 * c.k end end; return tot
end
function W.receber(s, v, _, fonte)                                            -- no fundo, no Mergulho Abissal: o que vem de longe nao pega
	if s.abis and not s.abis.sobe and typeof(fonte) == "Instance" and fonte:IsA("Model") then local r = U.raizDe(fonte); if r and (r.Position - s.c.pos).Magnitude > G.abissal.longe * math.max(0.7, s.c.k) then s.m:SetAttribute("Imune", agora()) return 0 end end; return v
end
W.segue, W.saltos, W.mostra = Mar.segue, Mar.saltos, Mar.mostra
function W.pensar(s)
	local c, m, t = s.c, s.m, os.clock(); Mar.pensar(s); if not s.pronta1 then s.pronta1 = true; m:SetAttribute("SemEmboscada", true); m:SetAttribute("Imune_gelo", true); m:SetAttribute("Imune_congela", true) end
	if t > (s.tLarg or 0) then s.tLarg = t + 0.8; local e; if c.funda then local w = largura(s); e = w < B.comprimento * c.k and "estreito" or w > 90 * c.k and "aberto" or nil end; if e ~= s.canal then if s.canal == "estreito" and c.giro == 1 - C.porteColossal.estreito then c.giro = nil end; s.canal = e; m:SetAttribute("Canal", e); m:SetAttribute("ImuneEmpurrao", e == "aberto" or nil) end end
	if s.canal == "estreito" then s:impulsionar("porte", 1 - C.porteColossal.estreito, 1); c.giro = 1 - C.porteColossal.estreito elseif s.canal == "aberto" then s:impulsionar("porte", 1 + C.porteColossal.aberto, 1); if c.giro == 1 - C.porteColossal.estreito then c.giro = nil end end
	local A = s.abis; if A and not A.sobe then
		if not (s.est == "luta" or s.est == "montado") or m:GetAttribute("Incapacitado") then acaba(s) return end; if t > A.ate then sobe(s) return end
		if s.est == "luta" then local a = A.a; local r = a and U.vivo(a) and U.raizDe(a); if not r then A.ate = math.min(A.ate, t + 0.5) return end; local p = r.Position + U.velDe(a) * XZ * 0.7; local v = (p - c:lugar(G.abissal.frente)) * XZ; if t - A.t > 1.1 and v.Magnitude < 7 * c.k then sobe(s) end end
	end
end
function W.largar(s) if s.abis then acaba(s) end end
-- ------------------------------------------------------------------ luta: gigante contra gente pequena. Abre distancia para a boca alcancar, bate com a cauda em quem fica atras
function W.sempre(s, q)
	local c, k, t = s.c, q.k, q.t; local A = s.abis; if A then if not A.sobe then local r = U.raizDe(q.a); c:ir(r.Position - ((r.Position - c.pos) * XZ).Unit * G.abissal.frente * 0.6 * k, G.abissal.vel) end return true end
	if Mar.sempre(s, q) then return true end; if not c.funda or q.caca then return false end
	if q.solto and q.f < -0.25 and ((q.r.Position - c:lugar(-27)) * XZ).Magnitude < 10 * k and s:pronto("cauda") then return cauda(s) end
	if q.d < 19 * k and t > (s.tAfasta or 0) and c:livre() then s.tAfasta = t + 5; c.recua = { resta = 27 * k - q.d, v = 11 } return true end
	if c.recua then return true end; if q.db < 5 and q.f < 0.6 then s.tPerto = t; c:parar(q.r.Position) return true end; return false
end
function W.luta(s, q)
	if s.dano < 0.6 or q.t < (s.tLinha or 0) or not s.c.funda then return false end; local k, r, c = q.k, U.rng:NextNumber(), s.c; if Mar.voa(q.a, 10) then return false end
	if q.d < G.ruptura.raio * k and s:pronto("ruptura") then s.tLinha = q.t + 1; if r < (q.vida < 0.6 and 0.7 or 0.3) then return ruptura(s) end end
	if q.ve and q.d < 95 and s:pronto("abissal") and (c.limite or 0) > G.abissal.min + 4 then s.tLinha = q.t + 0.8; if r < 0.5 then return abissal(s, q.a) end end
	if q.ve and q.d > 22 * k and q.d < G.onda.ate * 0.9 * k and q.f > 0.82 and s:pronto("onda") and c.nadando then s.tLinha = q.t + 0.6; if r < 0.75 then return onda(s, q.a) end end
	return false
end
function W.poder(s, n, dir)
	if n == "onda" then local d, a = s:mira(dir, G.onda.ate, 70); return onda(s, a, d) elseif n == "abissal" then local a = s:alvoMira(); if a then s.miraAte = os.clock() + G.abissal.dura + 0.6 end; return abissal(s, a) elseif n == "ruptura" then return ruptura(s) end; return false
end
-- ------------------------------------------------------------------ rotina: ronda no fundo, sobe para respirar, pasta no leito, dorme boiando
function W.ronda(s, p)
	local c, t, H = s.c, os.clock(), s.H; if not p.ini then p.ini = t; p.n = 0; p.fundo = U.entre(C.mar.mergulho) end; if p.p and not (s:longe(p.p) < 22 or c.preso > 3) and t - p.ini < 110 then s:seguir(p.v) return end
	c.preso = 0; if p.n >= 3 or t - p.ini > 110 then c:parar(); s.plano = nil return end; p.n += 1; p.p = H:passeio(s); p.v = U.rng:NextNumber() < 0.3 and C.trotar or C.andar; if p.p then s:rumar(p.p) else p.n = 3 end
end
function W.respira(s, p)                                                      -- sobe, solta o ar pelo alto da cabeca e fica um pouco na superficie
	local c, t = s.c, os.clock(); if not p.ini then p.ini = t; p.fundo = 0; p.taxa = 14 end; c:parar(); if not p.fez then if (c.prof or 0) < 1 and c:livre() then p.fez = t; p.n = (p.n or 0) + 1; c:agir("Respirar", { trava = true, mistura = 0.4, solta = 0.4 }); if c.acao then c.acao.cena = true end; task.delay(0.72, function() if U.vivo(s.m) and not c.sub then s.m:SetAttribute("Respirou", agora()) end end) elseif t - p.ini > 50 then s.plano = p.depois end return end
	if t - p.fez > 6.5 then p.fez = nil; if p.n >= (p.vezes or 2) then s.plano = p.depois end end
end
function W.pasta(s, p) local c, t = s.c, os.clock(); if not p.ini then p.ini = t; p.fundo = true; p.taxa = 13 end; c:parar(); if (c.limite or 0) - (c.prof or 0) < 3 then p.fez = p.fez or t; c.calmo = "Comer" end; if p.fez and t - p.fez > 14 or t - p.ini > 70 then c.calmo = "Repouso"; s.plano = p.depois end end      -- come no leito do mar
function W.cama(H, s) local L = H.mapa.agua; if #L == 0 then return nil end; for _ = 1, 14 do local p = H.mapa:pos(L[U.rng:NextInteger(1, #L)]); if (p - s.c.pos).Magnitude < 420 then local q = H:cabe(p, s, 80); if q then s.vaga = q return q end end end end
-- ------------------------------------------------------------------ ninho no fundo: a mae fica de frente para ele e, de tempos em tempos, vai respirar longe
function W.lugarNinho(H)
	local mae = H:papel("mae"); local k = mae and mae.c.k or 1; local mel, nota
	for _, p in ipairs(H.casa) do for dx = -12, 12, 12 do for dz = -12, 12, 12 do local y = Corpo.piso(V(p.X + dx, p.Y + 6, p.Z + dz), 14); if y then local c0 = V(p.X + dx, y, p.Z + dz); local pior = 0; for i = 0, 11 do local a = i / 12 * 6.2832; local h = Corpo.piso(c0 + V(math.cos(a), 0, math.sin(a)) * 8, 14); pior = math.max(pior, h and math.abs(h - y) or 9) end
		if pior < 2.4 then for i = 0, 15 do local a = i / 16 * 6.2832; local d = V(math.cos(a), 0, math.sin(a)); local q = c0 - d * 37 * k; local n, yq = pior * 2, Corpo.piso(q, 14); if yq then for _, x in ipairs({ -26, -13, 0, 13, 24 }) do local z = Corpo.piso(q + d * x * k, 16); n += z and math.max(0, z - yq) * 1.2 + math.max(0, yq - z) * 0.2 or 20 end; if not nota or n < nota then nota = n; mel = { c0, V(q.X, yq + C.mar.folga * k, q.Z), d } end end end end end end end; task.wait() end
	if not mel or nota > 24 then return nil end; H.preNinho = mel[2] - mel[3] * 60; return mel[1], mel[2], mel[3], nota
end
-- a 240 studs de fundo nao chega sol: tufos de anemonas que brilham de leve em volta do ninho mostram onde ele esta
local function anemonas(n, c0)
	local R = Random.new(math.floor(c0.X + c0.Z)); local function peca(t, cf, cor, mat) local q = Instance.new("Part"); q.Name = "Anemona"; q.Size = t; q.CFrame = cf; q.Color = cor; q.Material = mat; q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false; q.CastShadow = false; q.TopSurface = Enum.SurfaceType.Smooth; q.BottomSurface = Enum.SurfaceType.Smooth; q.Parent = n; return q end
	for i = 0, 8 do local a = i / 9 * 6.2832 + R:NextNumber(-0.2, 0.2); local r = R:NextNumber(9.5, 15); local p = c0 + V(math.cos(a) * r, 0, math.sin(a) * r); local y = Corpo.piso(p + V(0, 4, 0), 14)
		if y and math.abs(y - c0.Y) < 5 then local cor = R:NextNumber() < 0.6 and Color3.fromRGB(96, 206, 214) or Color3.fromRGB(128, 140, 236)
			for j = 1, 6 do local b = R:NextNumber(0, 6.28); local h = R:NextNumber(1.1, 2.7); local pe = V(p.X + math.cos(b) * R:NextNumber(0.1, 0.8), 0, p.Z + math.sin(b) * R:NextNumber(0.1, 0.8)); pe = V(pe.X, (Corpo.piso(V(pe.X, y + 3, pe.Z), 8) or y) - 0.25, pe.Z); local cf = CFrame.new(pe) * CFrame.Angles(R:NextNumber(-0.3, 0.3), b, R:NextNumber(-0.3, 0.3)); peca(V(0.16, h, 0.16), cf * CFrame.new(0, h / 2, 0), cor:Lerp(Color3.fromRGB(28, 44, 58), 0.72), Enum.Material.SmoothPlastic); local z = peca(V(0.34, 0.34, 0.34), cf * CFrame.new(0, h, 0), cor, Enum.Material.Neon); z.Shape = Enum.PartType.Ball
				if j == 1 and i % 2 == 0 then local l = Instance.new("PointLight"); l.Color = cor; l.Range = 20; l.Brightness = 1.6; l.Shadows = false; l.Parent = z end end end end
end
function W.fazNinho(n, c0, BI) local r = BI.Ninhos.selvagem(n, c0, X.id, 0.7, "palha"); anemonas(n, c0); return r end
function W.planeja(H, s)
	local N = H.ninho; if s.papel ~= "mae" or not N then return nil end; local t = os.clock(); local d = s:longe(N.posto)
	if s.saiu == 1 then s.saiu = nil; local L = H.mapa.agua; for _ = 1, 40 do local p = H.mapa:pos(L[U.rng:NextInteger(1, #L)]); local x = ((p - N.c0) * XZ).Magnitude; if x > 230 and x < 430 then return { tipo = "anda", p = p, vel = C.trotar, fundo = 0, taxa = 13, perto = 20, depois = { tipo = "cena", clipe = "Respirar", faz = "respira", vezes = 4, depois = { tipo = "olha", ate = t + 60, fundo = 0 } } } end end end
	local fica = { tipo = "cena", clipe = "FundoParado", laco = true, dura = { 70, 130 }, fundo = true }; s.saiu = 1; if d < 6 and s.c:frente():Dot(((N.postoOlha - N.posto) * XZ).Unit) > 0.93 then return fica end
	return { tipo = "anda", p = H.preNinho, perto = 14, fundo = true, taxa = 16, depois = { tipo = "anda", p = N.posto, perto = 4, fundo = true, taxa = 16, vel = C.andar * 0.8, depois = fica } }
end
return W
end
