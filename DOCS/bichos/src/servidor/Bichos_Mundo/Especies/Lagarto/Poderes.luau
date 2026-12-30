-- Poderes do Lagarto Cristalino (28/12): Golpe de Cauda (giro que varre em volta e quebra escudos), Disparo Prismatico (tres feixes; juntam no alvo ou abrem em leque; o terceiro ofusca) e Escalada
-- (seis segundos mais rapido, subindo rocha e cristal). Passivas: Escamas (as vezes devolvem um raio) e Escudo de Cristal (engole o primeiro golpe, devolve parte e se refaz em 20 s).
local V = Vector3.new; local XZ, UP = V(1, 0, 1), V(0, 1, 0)
return function(X)
local C, Est = X.C, X.Est; local G = C.poderes; local IA = X.pega("IA"); local U = IA.util; local Corpo = X.pega("Corpo"); local Com = require(script.Parent.Parent.Parent.Base.Comum); local W = {}; local agora = U.agora
local function cristal(s) return s.idade and C.idadeCristal[s.idade.chave] or s.c.k < 0.7 and 0.8 or 1 end      -- os cristais crescem com a idade
-- ------------------------------------------------------------------ Golpe de Cauda
local function varre(s, frente, ja)
	local K, c = G.cauda, s.c; local f = c:frente(); for _, x in ipairs(s:emArea(c.pos, K.raio * c.k, { alto = 6 * c.k + 1, baixo = 5 })) do local a = x[1]; local v = (x[3] - c.pos) * XZ; local n = v.Magnitude > 0.5 and v.Unit or f; if not ja[a] and (n:Dot(f) > 0.6) == frente then
		ja[a] = true; local o = Com.fichas[a]; if o and o.escudo then o.escudo.ate = 0 end; if o and o.quebraCristal then o:quebraCristal() end
		local r = s:ferir(a, C.golpe * K.fator, c.pos, {}); if r ~= "nada" and r ~= "perfeito" then s.m:SetAttribute("Acertou", agora()); local p = a:FindFirstChildOfClass("Humanoid") and "pequeno" or a:GetAttribute("Porte") or "pequeno"; local e = K.empurra[p]; if e then Est.empurra(a, n * e / 0.28) end end end end
end
local function cauda(s)
	local ja = {}; s:lancar("cauda", "GolpeDeCauda", false, { clipe = "GolpeCauda", bate = 0.6, vel = 1.2, solta = 0.3, trava = not s.montada }, function() s.m:SetAttribute("Varreu", agora()); varre(s, false, ja); task.delay(0.12, function() if U.vivo(s.m) then varre(s, true, ja) end end) end)
end
-- ------------------------------------------------------------------ Disparo Prismatico
local function prisma(s, dir, a, mov)
	local K = G.prisma; s:lancar("prisma", "DisparoPrismatico", mov or s.c.parede ~= nil, { clipe = "Disparo", mov = "DisparoMov", bate = 0.5667, bateMov = 0.5667, vel = 1.2, velMov = 1.2, solta = 0.4 }, function()
		local c, k = s.c, s.c.k; local w = c.parede; local f, cima = c:frente(), UP; if w and w.f then f, cima = w.f, w.n end; local l = f:Cross(cima); local o = c.pos + f * 2.6 * k + cima * 6.4 * k; local d0 = dir.Magnitude > 0.1 and dir.Unit or f
		for i = 1, 3 do
			local r = a and U.vivo(a) and U.raizDe(a); local de = o + l * (i - 2) * 1.5 * k + cima * (i == 2 and 0.8 or 0) * k; local d = r and (r.Position + U.velDe(a) * 0.08 - de).Unit or CFrame.Angles(0, math.rad(K.leque * (2 - i)), 0):VectorToWorldSpace(d0)
			s:atirar({ tipo = "prisma", de = de, dir = d, alc = K.alc * math.max(0.7, k) + 6, vel = K.vel, giro = r and K.giro or 0, alvo = r and a or nil, raio = 1, alto = 3.6, n = i, ao = function(x) local res = s:ferir(x, C.golpe * K.fator, de, { el = "luz" }); if i == 3 and res ~= "nada" and res ~= "perfeito" then Est.ofuscar(x, K.cega, K.erra) end end }); task.wait(0.07); if not U.vivo(s.m) then return end
		end
	end)
end
-- ------------------------------------------------------------------ Escalada
local function escalada(s)
	local K = G.escalada; s:gasta("escalada"); s.escala = os.clock() + K.dura; s.c.escalando = true; s:impulsionar("escalada", 1 + K.vel, K.dura); s.m:SetAttribute("Poder", "Escalada#" .. math.floor(agora() * 10)); s.m:SetAttribute("Escalando", true); s.m:SetAttribute("EscaladaAte", agora() + K.dura)
end
function W.bater(s, a, dano) local r = U.raizDe(a); return s.escala and r and s.c.pos.Y - r.Position.Y > 4 and dano * (1 + G.escalada.alto) or dano end      -- golpe vindo de cima
-- ------------------------------------------------------------------ passivas
local function devolve(s, a, dano)                                             -- um raio de luz salta do cristal para quem bateu
	if not (typeof(a) == "Instance" and a.Parent and U.vivo(a) and U.raizDe(a)) or s:longe(U.raizDe(a).Position) > 70 then return end; s.m:SetAttribute("Refletiu", agora()); IA.mostrar("reflexo", { m = s.m, de = s.c.pos + UP * 5.5 * s.c.k, ate = U.raizDe(a).Position, k = s.c.k }); s:ferir(a, dano / s.dano, s.c.pos, { livre = true, el = "luz" })
end
local function quebra(s) s.cristal = false; s.tCristal = os.clock() + C.escudo.volta; s.m:SetAttribute("EscudoCristal", "quebrou") end
function W.novo(s) s.cristal = true; s.m:SetAttribute("EscudoCristal", "pronto"); s.quebraCristal = function(x) if x.cristal then quebra(x) end end end
function W.receber(s, v, _, fonte)
	if not fonte or s.est == "caido" or v < C.escudo.minimo then return v end; local f = cristal(s)
	if s.cristal then local d = math.min(v, C.escudo.parte * f * (s.m:GetAttribute("VidaMax") or 100)); quebra(s); s.m:SetAttribute("UltimoDano", agora()); task.defer(devolve, s, fonte, math.min(d * C.escudo.reflete, C.golpe * C.escudo.teto)); return math.max(0.01, v - d) end
	if U.rng:NextNumber() < C.escamas.chance * f then task.defer(devolve, s, fonte, C.golpe * C.escamas.raio * f) end; return v
end
function W.pensar(s)
	local t, c = os.clock(), s.c; if s.cristal == false and t > s.tCristal and s.est ~= "caido" then s.cristal = true; s.m:SetAttribute("EscudoCristal", "pronto") end
	if s.escala and t > s.escala then s.escala = nil; s.m:SetAttribute("Escalando", nil); s.m:SetAttribute("EscaladaAte", nil) end
	if c.escalando and not s.escala and not (s.est == "vida" and s.plano and s.plano.faz) then c.escalando = nil; c.subir = nil; c.direto = s.montada and true or nil end
end
function W.largar(s) local c = s.c; c.subir = nil; c.direto = s.montada and true or nil; if not s.montada then if c.parede then c:largaParede() end; if not s.escala then c.escalando = nil end end end
-- ------------------------------------------------------------------ rotina: sobe uma parede de pedra e fica la, parado, tomando conta
W.lugar = {}
function W.lugar.parede(_, s, p)
	local k = s.c.k; local g = U.rng:NextNumber(0, 6.28); for i = 0, 9 do local a = g + i * 0.628; local d = V(math.cos(a), 0, math.sin(a)); local o = p + UP * 4 * k; local h = Corpo.paredeEm(o, d * 30, k, 5); if h and h.Normal:Dot(d) < -0.7 then
		local n = (h.Normal * XZ).Unit; local alto; for _, y in ipairs({ 20, 15, 11 }) do if Corpo.paredeEm(o + UP * y, -n * (34 + y * 0.6), k, 8) then alto = y; break end end
		local b = h.Position + n * (C.corpo.frente * k + 5); local y = alto and Corpo.livreEm(V(b.X, p.Y, b.Z), 0.1); if y and math.abs(y - p.Y) < 4 then s.altoCena = alto; return V(b.X, y, b.Z), V(h.Position.X, y, h.Position.Z) - n * 8 end end end
end
function W.escala(s, p)
	local c, t = s.c, os.clock(); if not p.ini then p.ini = t; p.base = c.pos; p.alto = (s.altoCena or 11) * U.rng:NextNumber(0.75, 1) end; local function fim() c.escalando = nil; c.subir = nil; c.direto = nil; if c.parede then c:largaParede() end; s.plano = nil end
	if t - p.ini > (p.fica and 70 or 26) then return fim() end
	if not c.parede then if p.subiu then return fim() end; c.escalando = true; c.subir = true; c.direto = true; c:ir(p.olha, 5) return end; p.subiu = true
	if not p.fica then c:ir(V(p.olha.X, p.base.Y + 60, p.olha.Z), 4.6); if c.pos.Y - p.base.Y > p.alto + 4 then p.fica = t + U.entre({ 10, 24 }) end elseif t < p.fica then c:parar() else c:ir(p.base - UP * 6, 5) end
end
local function mordeDaParede(s, a)
	local c, G = s.c, C.golpes.MordidaMov; s.m:SetAttribute("EmAtaque", "Golpe"); s.m:SetAttribute("Golpe", "MordidaMov"); local dur = c:agir("MordidaMov", { vel = G.vel, mistura = 0.08, solta = 0.12, tAo = G[1], ao = function()
		if s.m:GetAttribute("EmAtaque") == "Golpe" then s.m:SetAttribute("EmAtaque", nil) end; if not U.vivo(s.m) then return end; local o = c:boca(); s.m:SetAttribute("Bateu", "MordidaMov#" .. math.floor(agora() * 10)); if U.vivo(a) and U.raizDe(a) and (U.ponto(a, o) - o).Magnitude < 4.6 * c.k + U.raioDe(a) and s:ferir(a, C.golpe, o, G) ~= "nada" then s.m:SetAttribute("Acertou", agora()) end
	end }); s.tGolpe = os.clock() + dur + U.entre(C.intervalo)
end
-- ------------------------------------------------------------------ o que o selvagem (e o companheiro defendendo) escolhe
function W.sempre(s, q)
	local c, k, t = s.c, q.k, q.t; local alto = q.r.Position.Y - (q.gente and 3 or 0) - c.pos.Y
	if c.parede then c.subir = true; c:ir(q.r.Position, 14); s.tPerto = t; if c:livre() and t > s.tGolpe and (q.r.Position - c:boca()).Magnitude < 5.4 * k then mordeDaParede(s, q.a) return true end; if s:pronto("prisma") and q.ve and q.d < 34 and c:livre() and t > s.tGolpe then prisma(s, q.n, q.a, true) end return true end
	if alto > 5.5 * k and q.d < 48 then                                         -- a pessoa subiu numa pedra: ele crava as garras e sobe atras
		if not c.subir and t > (s.tAlto or 0) and c:livre() then s.tAlto = t + 0.6; if (s.escala or s:pronto("escalada")) and Corpo.paredeEm(c.pos + V(0, 3.4 * k + 0.4, 0), q.n * math.max(8, q.d), k) then if not s.escala then escalada(s) end; c.subir = true end end
		if c.subir and s.escala then c.direto = true; c:ir(q.r.Position, C.correr); s.tPerto = t return true end
	end; if c.subir then c.subir = nil; c.direto = nil end; return false
end
function W.luta(s, q)
	local r = U.rng:NextNumber(); local k = q.k
	if s:pronto("cauda") and (q.db < 2.5 * k and (q.f < 0.35 or r < 0.22) or #s:emArea(s.c.pos, 11 * k) > 1 and r < 0.5) then cauda(s) return true end
	if not q.ve then return false end
	if s:pronto("prisma") and q.d > G.prisma.de * k and q.d < G.prisma.ate and q.f > 0.3 and (r < 0.35 or q.caca) then prisma(s, q.n, q.a, q.mov) return true end
	if not s.escala and s:pronto("escalada") and s.energia > 60 and (q.caca and q.d > 14 or q.d > 18 and r < 0.08) then escalada(s) end      -- mais rapido para alcancar
	return false
end
function W.caca(s, q) if s:pronto("prisma") and q.d < 26 and q.d > 9 and q.f > 0.6 then prisma(s, q.n, q.a, true) return true end; return false end
function W.poder(s, n, dir, mov)
	if n == "cauda" then if s.c.parede then return false end; cauda(s) elseif n == "escalada" then escalada(s) elseif n == "prisma" then local d, a = s:mira(dir, G.prisma.alc, s.c.parede and 179 or 100); prisma(s, d, a, mov) else return false end; return true
end
return W
end
