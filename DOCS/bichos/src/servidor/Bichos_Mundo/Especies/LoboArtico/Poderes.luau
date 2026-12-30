-- Poderes do Lobo Artico (28/12): Cometa Glacial (salta envolto em gelo, acompanha o alvo e estoura ao cair), Uivo Boreal (ele fica mais rapido e dificil de acertar; quem esta perto fica lento) e Avalanche
-- (corrida baixa que levanta neve, termina numa onda e deixa um rastro gelado). Passivas: Instinto Boreal (marca o rastro para o dono; mais forte na nevasca) e Pelagem Polar (resiste ao gelo; parado na neve some da vista).
local V = Vector3.new; local XZ = V(1, 0, 1)
return function(X)
local C, Est = X.C, X.Est; local G = C.poderes; local IA = X.pega("IA"); local U = IA.util; local Corpo = X.pega("Corpo"); local W = {}; local agora = U.agora
local function gela(s, L, fator, lento, seg, ja) for _, x in ipairs(L) do local a = x[1]; if not (ja and ja[a]) then local r = s:ferir(a, C.golpe * fator, s.c.pos, { el = "gelo" }); if r == "acertou" or r == "derrubou" then Est.devagar(a, "gelo", lento, seg) end end end end
local function cometaOp(s)
	return { nome = "CometaGlacial", impacto = function() local K = G.cometa; s.m:SetAttribute("Impacto", agora()); s.m:SetAttribute("Estourou", agora()); gela(s, s:emArea(s.c.pos, K.raio * math.max(0.6, s.c.k), { alto = 5, baixo = 4 }), K.fator, K.lento, K.dura) end }
end
local function uivo(s)
	local K, c, m = G.uivo, s.c, s.m; s:lancar("uivo", "UivoBoreal", false, { clipe = "Uivar", bate = 1.05, vel = 1.6, solta = 0.05, preso = true, fim = function()
		if not U.vivo(m) then return end; local t = c:agir("Uivando", { trava = not s.montada, vira = true, mistura = 0.15, solta = math.max(0.1, 5 - K.nota) }); s.tGolpe = os.clock() + (s.montada and 0.3 or t); task.delay(t, function() local f = c.faixas.Uivando; if f and f.IsPlaying and c.calmo ~= "Uivando" then f:Stop(0.2) end; if U.vivo(m) and not s.montada and c:livre() and math.abs(c.vel) < 1 then c:agir("PararUivar", { mistura = 0.15, solta = 0.6, vel = 1.5 }) end end)
	end }, function()
		m:SetAttribute("Rugiu", agora()); m:SetAttribute("UivoAte", agora() + K.dura); s.uivo = os.clock() + K.dura; s:impulsionar("uivo", 1 + K.vel, K.dura)
		for _, x in ipairs(s:emArea(c.pos, K.raio * math.max(0.7, c.k), { alto = 9, baixo = 9 })) do Est.devagar(x[1], "gelo", K.lento, K.seg) end
	end)
end
local function onda(s, ja)                                                   -- fim da Avalanche: a neve que ele empurrou passa por cima de quem esta na frente
	local K, c = G.avalanche, s.c; local d = c:frente(); s.m:SetAttribute("Onda", agora()); gela(s, s:emArea(c.pos + d * 2 * c.k, (K.cone + 3) * math.max(0.7, c.k), { alto = 5, baixo = 4, cone = { d, K.angulo } }), K.fator, K.lento, K.seg, ja)
end
local function avalanche(s, a, dir)
	local c = s.c; local ja = {}; s:investir("avalanche", a, dir or c:frente(), { nome = "Avalanche", umSo = true, impacto = function(x, r) ja[x] = true; if r == "acertou" or r == "derrubou" then Est.devagar(x, "gelo", G.avalanche.lento, G.avalanche.seg) end end, el = "gelo",
		fim = function(por) if (por == "fim" or por == "impacto") and U.vivo(s.m) and not s.presoDe then c:agir("AvalancheOnda", { trava = not s.montada, mistura = 0.1, solta = 0.35, vel = 1.25 }); task.delay(0.12, function() if U.vivo(s.m) then onda(s, ja) end end) end end })
end
local function naNeve(p) return Corpo.solo(p) == Enum.Material.Snow or Corpo.solo(p) == Enum.Material.Glacier or Corpo.solo(p) == Enum.Material.Ice end
local function nevasca(p)                                                    -- a nevasca da Tundra (mesma conta de Tundra_Clima); ligar a mao: atributo Nevasca do Workspace
	local w = workspace:GetAttribute("Nevasca"); if w ~= nil then return w == true end; if p.Z > C.neve[1][1] or math.abs(p.X - 1000) > 5200 then return false end; local t = os.clock(); return 0.6 + 0.4 * math.sin(t / 80) + 0.18 * math.sin(t / 23 + 1.1) > 0.5
end
function W.receber(_, v, el) return el == "gelo" and v * (1 - C.pelagem.gelo) or v end
function W.pensar(s)
	local t, c, m = os.clock(), s.c, s.m; if s.uivo and t > s.uivo then s.uivo = nil; m:SetAttribute("UivoAte", nil) end
	if t > (s.tNeve or 0) then s.tNeve = t + 0.5; local neva = nevasca(c.pos); if neva then s:impulsionar("nevasca", 1 + C.instinto.vel, 1) end; s.nevando = neva; local quieto = math.abs(c.vel) < 0.3 and s.est ~= "luta" and naNeve(c.pos); s.quietoNeve = quieto and (s.quietoNeve or 0) + 0.5 or 0; m:SetAttribute("AlcanceNotarMult", s.quietoNeve >= C.pelagem.parado and C.pelagem.nota or nil) end
	s.esqMais = (s.uivo and G.uivo.esq or 0) + (s.nevando and C.instinto.esq or 0)
	s:trilhar(G.avalanche, "gelo", s.ch ~= nil and s.ch.id == "avalanche")      -- o rastro gelado segura quem pisa nele
	s:farejar(C.instinto, 0.7)                                                -- Instinto Boreal: aponta ao dono a presa ou o inimigo mais perto que ele nao ve
	if not s.imune then s.imune = true; m:SetAttribute("Imune_gelo", true); m:SetAttribute("Imune_frio", true) end
end
function W.luta(s, q)                                                        -- o que o selvagem (e o companheiro defendendo) escolhe
	local k = q.k; local r = U.rng:NextNumber()
	if not q.caca and s:pronto("uivo") and q.db > 9 and q.db < 34 and (q.vida < 0.7 and r < 0.16 or r < 0.03) then uivo(s) return true end
	if not q.ve or q.t < (s.tLinha or 0) then return false end
	if q.d > 17 * k and q.d < G.cometa.ate and s:pronto("cometa") and q.f > 0.4 then s.tLinha = q.t + 0.5; local p, alvo = s:pousoEm("cometa", q.a); p = p and s.c:podeSaltar(p, alvo); if p and s:longe(p) > G.cometa.de then s:pular("cometa", p, q.a, cometaOp(s)) return true end end
	if q.d > 11 * k and q.d < G.avalanche.ate and s:pronto("avalanche") and q.f > 0.6 and (r < 0.3 or q.caca) then s.tLinha = q.t + 0.3; if s.c:linhaLivre(q.r.Position) then avalanche(s, q.a, q.n) return true end end
	return false
end
function W.poder(s, n, dir)
	if n == "uivo" then uivo(s) elseif n == "avalanche" then local d, a = s:mira(dir, G.avalanche.ate, 80); avalanche(s, a, d) elseif n == "cometa" then local d, a = s:mira(dir, G.cometa.ate, 80); return s:pularMirado("cometa", d, a, cometaOp(s)) else return false end; return true
end
return W
end
