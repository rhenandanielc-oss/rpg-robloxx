-- Bichos_Visual/Lagarto (28/12): luz atravessando cristal. Kit de 16/11: estilhacos no arco da cauda, tres feixes finos que saem dos cristais das costas, casca facetada que racha quando o escudo engole um golpe,
-- raio curto que volta para quem bateu, lascas de pedra onde as garras cravam. No animal comum os feixes sao palidos e curtos; na lendaria sao as cores do prisma, com mais luz e estilhacos acesos.
local V, CF = Vector3.new, CFrame.new; local UP = Vector3.yAxis; local KP = ColorSequenceKeypoint.new
return function(K, D)
	local X = { em = {}, fim = {}, mostra = {} }; local PO = K.PO; local RGB = Color3.fromRGB; local BRANCO = RGB(255, 252, 240)
	local PRISMA = { RGB(48, 206, 236), RGB(255, 176, 44), RGB(168, 92, 255) }; local CLARO = { RGB(214, 240, 242), RGB(255, 240, 206), RGB(226, 214, 246) }
	local G = K.G; local TOM = { quartzo = RGB(232, 228, 222), ambar = RGB(240, 172, 74), ametista = RGB(166, 122, 220) }
	local function tom(m) return K.lend(m) and PRISMA[math.random(3)] or TOM[m:GetAttribute("Padrao") or ""] or TOM[m:GetAttribute("Skin") or ""] or TOM.quartzo end
	local function som(...) local S = require(game:GetService("ReplicatedStorage"):WaitForChild("Sons_Bichos")); if S.em then S.em(...) end end; local function sp(b, r) return NumberSequence.new({ NumberSequenceKeypoint.new(0, b), NumberSequenceKeypoint.new(1, r) }) end
	-- ------------------------------------------------------------------ lascas de cristal que voam e caem (pecas facetadas, reaproveitadas)
	local soltas, livres = {}, {}
	local function voa(p, dir, n, forca, tam, cor, brilho)
		if K.longe(p) > 420 then return end; for _ = 1, math.ceil(n * PO) do if #soltas > (K.CEL and 34 or 140) then return end
			local q = table.remove(livres); if not q then q = K.peca({ Transparency = 0.1, Size = Vector3.one }); K.nova("SpecialMesh", q, { Name = "M", MeshType = Enum.MeshType.FileMesh, MeshId = "rbxassetid://9756362" }) end
			local s = tam * K.sorte(0.45, 1.15); q.M.Scale = V(s * 0.32, s, s * 0.32); q.Material = brilho and Enum.Material.Neon or Enum.Material.Glass; q.Color = cor; q.Transparency = brilho and 0.25 or 0.08; q.CFrame = CF(p) * CFrame.Angles(K.sorte(0, 6), K.sorte(0, 6), 0); q.Parent = K.pasta
			local d = (dir + V(K.sorte(-0.6, 0.6), K.sorte(0.1, 0.8), K.sorte(-0.6, 0.6))).Unit; table.insert(soltas, { q = q, v = d * forca * K.sorte(0.6, 1.2), w = V(K.sorte(-9, 9), K.sorte(-9, 9), 0), t = 0, tr = q.Transparency }) end
	end
	local function brilha(p, n, cor, vel, tam, op) local t = { Color = ColorSequence.new(BRANCO, cor), Lifetime = NumberRange.new(0.25, 0.7), Speed = NumberRange.new(vel * 0.4, vel), SpreadAngle = Vector2.new(180, 180), Drag = 3, Brightness = 2, Size = K.seq({ 0, tam }, { 1, 0 }), Transparency = K.seq({ 0, 0.05 }, { 0.6, 0.3 }, { 1, 1 }) }; for a, b in pairs(op or {}) do t[a] = b end; K.solta(p, n, t, true) end
	-- 28/12 (pedido: "mais efeitos nos poderes do lagarto... animais explosivos"): todo cristal que bate estoura
	local function coresDe(m, n) if K.lend(m) then return PRISMA, (PRISMA)[n or math.random(3)] end; local a = TOM[m:GetAttribute("Padrao") or ""] or TOM[m:GetAttribute("Skin") or ""] or TOM.quartzo; return { a, a:Lerp(BRANCO, 0.5), CLARO[2] }, a:Lerp(CLARO[n or 2], 0.35) end
	local function estoura(pos, r, m, op)                                       -- r = tamanho do estouro em studs
		op = op or {}; if K.longe(pos) > 700 then return end; local lend = m and K.lend(m); local L, c = coresDe(m, op.n); G.bola(pos, r * 1.25, 6, 0.85, c, { brilho = lend and 1.9 or 1.4, eluz = 0.45, vel = 1.2 }); G.bola(pos, r * 0.6, 2, 0.4, BRANCO, { brilho = 2.4, eluz = 0.8, vel = 1 }); K.clarao(pos, r * 3.2, lend and 1 or 0.8, 0.4, c); G.gotas(pos, lend and 60 or 40, r * 5, 0.09 * r + 0.25, { cor = ColorSequence.new(BRANCO, c), brilho = 3, abre = 180, seg = 1.1, cai = -30, freio = 1.4 }); voa(pos, UP, lend and 20 or 14, r * 4.6, r * 0.42, c, lend); voa(pos, UP, 6, r * 3.6, r * 0.5, BRANCO, false); K.tremer(pos, math.min(1.4, r / 7))
		local h = K.chao(pos); if h and h.Material ~= Enum.Material.Water and (h.Position - pos).Magnitude < r * 1.6 then local q = h.Position; G.choque(q, r * 0.3, r * 2, 0.5, c, { brilho = 2.4, n = h.Normal }); G.cristais(q, r * 0.75, op.brota or 9, r * 0.95, L, { brilho = lend, seg = 0.75, inclina = 0.7 }); G.nevoa(q + UP, r * 0.8, 10, r * 2.6, { deita = true, cor = K.cores(h), seg = 1.6, tr = 0.6 }); K.marca(h, V(1, 0, 0), r * 2.1, r * 2.1, K.RACHALUZ, c, 2.6, { luz = true, tr = 0.25, cresce = 0.18, alto = 0.1 }); task.delay(1.15, function() for i = 1, 4 do local a = i * 1.57; voa(q + V(math.cos(a), 0.3, math.sin(a)) * r * 0.8, UP, 3, r * 2.4, r * 0.3, c, lend) end; G.gotas(q + UP, 16, r * 3, 0.4, { cor = ColorSequence.new(BRANCO, c), brilho = 2.4, abre = 70, seg = 0.8 }) end) end
	end
	-- ------------------------------------------------------------------ feixe: uma linha de luz que some depressa (nucleo claro e halo da cor)
	local feixes = {}
	local function feixe(a, b, cor, larg, seg, forte)
		local d = b - a; if d.Magnitude < 0.1 then return end; local L = {}
		for i, w in ipairs({ { larg, BRANCO, 0.05 }, { larg * 3.2, cor, forte and 0.5 or 0.72 } }) do local q = K.peca({ Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Color = w[2], Transparency = w[3], Size = V(d.Magnitude, w[1], w[1]), CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0) }); q.Parent = K.pasta; L[i] = { q = q, tr = w[3], w = w[1] } end
		table.insert(feixes, { L = L, c = d.Magnitude, t = 0, seg = seg })
	end
	function X.quadro(dt)
		for i = #soltas, 1, -1 do local x = soltas[i]; x.t += dt; if x.t > 0.9 then x.q.Parent = nil; table.insert(livres, x.q); table.remove(soltas, i) else x.v -= V(0, 46 * dt, 0); x.q.CFrame = (x.q.CFrame + x.v * dt) * CFrame.Angles(x.w.X * dt, x.w.Y * dt, 0); x.q.Transparency = x.tr + (1 - x.tr) * math.clamp((x.t - 0.45) / 0.45, 0, 1) end end
		for i = #feixes, 1, -1 do local x = feixes[i]; x.t += dt; local u = x.t / x.seg; if u >= 1 then for _, y in ipairs(x.L) do y.q:Destroy() end; table.remove(feixes, i) else for _, y in ipairs(x.L) do y.q.Transparency = y.tr + (1 - y.tr) * u * u; y.q.Size = V(x.c, y.w * (1 - 0.7 * u), y.w * (1 - 0.7 * u)) end end end
	end
	-- ------------------------------------------------------------------ os tres feixes: ponta de luz com rastro longo
	K.tiro.prisma = { some = 0.5, faz = function(t)
		local lend = t.m and K.lend(t.m); local k = math.max(0.5, t.k or 1); local cor = (lend and PRISMA or CLARO)[t.n or 1]; local p = K.peca({ Size = V(0.2, 0.2, 0.2), CFrame = CFrame.lookAt(t.de, t.de + t.dir) }); p.Parent = K.pasta
		for i, w in ipairs({ { 0.8 * k, BRANCO, 0.02 }, { (lend and 3.4 or 2.4) * k, cor, lend and 0.1 or 0.32 } }) do local a, b = K.nova("Attachment", p, { Position = V(0, w[1] / 2, 0) }), K.nova("Attachment", p, { Position = V(0, -w[1] / 2, 0) }); K.nova("Trail", p, { Attachment0 = a, Attachment1 = b, FaceCamera = true, LightEmission = i == 2 and lend and 0.25 or 1, LightInfluence = 0, Brightness = i == 1 and 3 or 2, Lifetime = lend and 0.34 or 0.26, MinLength = 0, Color = ColorSequence.new(w[2]), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, w[3]), NumberSequenceKeypoint.new(1, 1) }), WidthScale = sp(1, 0.35) }) end
		K.nova("PointLight", p, { Color = cor, Range = 18 * k, Brightness = lend and 3 or 2, Shadows = false }); K.luz(p, { Enabled = true, Rate = 70 * PO, Color = ColorSequence.new(BRANCO, cor), Brightness = 2.4, Lifetime = NumberRange.new(0.25, 0.6), Speed = NumberRange.new(2 * k, 7 * k), SpreadAngle = Vector2.new(180, 180), Drag = 2, Size = K.seq({ 0, 0.9 * k }, { 1, 0 }) }); local c = K.peca({ Transparency = 0.05, Material = Enum.Material.Neon, Color = cor:Lerp(BRANCO, 0.35), Size = Vector3.one }); K.nova("SpecialMesh", c, { MeshType = Enum.MeshType.FileMesh, MeshId = "rbxassetid://9756362", Scale = V(0.7, 3, 0.7) * k }); c.Parent = K.pasta; brilha(t.de, lend and 22 or 14, cor, 16 * k, 0.9 * k); K.clarao(t.de, 7 * k, 0.8, 0.25, cor); return { p = p, corpo = c }
	end, move = function(x) x.corpo.CFrame = CFrame.lookAt(x.pos, x.pos + x.dir) * CFrame.Angles(-math.pi / 2, os.clock() * 14, 0) end, bate = function(pos, t) som("cristal_bate", pos, 0.8); local k = math.max(0.5, t.k or 1); estoura(pos, (t.m and K.lend(t.m) and 7.5 or 6) * k, t.m, { n = t.n or 1 }) end }
	function X.mostra.reflexo(t) if K.longe(t.de) > 420 then return end; local lend = t.m and K.lend(t.m); local cor = lend and PRISMA[math.random(3)] or CLARO[2]; local a = t.de; local d = t.ate - a; local n = 4; local q = a; for i = 1, n do local b = i == n and t.ate or a + d * (i / n) + V(K.sorte(-1, 1), K.sorte(-0.8, 0.8), K.sorte(-1, 1)) * math.min(1.6, d.Magnitude * 0.06); feixe(q, b, cor, 0.34 * (t.k or 1), 0.4, true); q = b end; brilha(t.ate, 14, cor, 18, 0.8); estoura(t.ate, 3.6, t.m, { brota = 4 }) end
	-- ------------------------------------------------------------------ no corpo
	local DORSO = { "Coluna2", "Peito", "Coluna1", "Quadril", "Cauda2" }
	local function emCima(s, n, h) local b = K.osso(s, n); return b and b.Position + s.r.CFrame.UpVector * (h or 2.6) * s.k end
	function X.ligar(s) s.tJ = 0 end
	function X.passo(m, s, dt, cf)
		local k = s.k; local at = m:GetAttribute("EmAtaque"); local lend = K.lend(m)
		if at == "DisparoPrismatico" then                                       -- os cristais das costas acendem em sequencia, do quadril ao pescoco
			s.tAc = (s.tAc or 0) + dt; local i = math.floor(s.tAc / 0.09) + 1; if i ~= s.iAc and i <= 5 then s.iAc = i; local p = emCima(s, ({ "Cauda2", "Quadril", "Coluna1", "Coluna2", "Peito" })[i], 3); if p then local c = lend and PRISMA[(i - 1) % 3 + 1] or tom(m); brilha(p, lend and 22 or 14, c, 9 * k, 1.1 * k); K.clarao(p, (lend and 9 or 7) * k, lend and 0.9 or 0.65, 0.4, c); G.bola(p, 2.6 * k, 1, 0.4, c, { brilho = 3, eluz = 0.9, abre = 20 }); if i == 1 or i == 5 then local h = K.chao(cf.Position); if h then G.choque(h.Position, (i == 1 and 13 or 3) * k, (i == 1 and 4 or 15) * k, 0.4, c, { brilho = 2 }) end end end end
		else s.tAc, s.iAc = nil, nil end
		if at == "GolpeDeCauda" then local a = K.osso(s, "Cauda8"); if a then local p = a.Position; if s.uC and (p - s.uC).Magnitude > 1.1 * k then local d = (p - s.uC).Unit; voa(p, d, lend and 4 or 3, 32 * k, 1.3 * k, tom(m), lend); brilha(p, lend and 9 or 6, tom(m), 9 * k, 1 * k); feixe(s.uC, p, tom(m), 0.5 * k, 0.32, true); s.uC = p elseif not s.uC then s.uC = p end end else s.uC = nil end
		-- garras cravadas na pedra: lascas de rocha e po a cada passada
		if m:GetAttribute("NaParede") then local p = cf.Position; s.tG = (s.tG or 0) - dt; if (not s.uG or (p - s.uG).Magnitude > 1.7 * k) and s.tG < 0 then s.tG = 0.14; s.uG = p; s.lG = -(s.lG or 1); local q = (cf * CF(2.4 * k * s.lG, 0.3, -4 * k)).Position; K.solta(q, 5, { Color = ColorSequence.new(RGB(196, 176, 146)), Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(1, 4), Acceleration = V(0, -7, 0), SpreadAngle = Vector2.new(60, 60), Size = K.seq({ 0, 0.5 * k }, { 1, 1.9 * k }), Transparency = K.seq({ 0, 0.45 }, { 1, 1 }) }); K.jogar(q, RGB(176, 152, 118), 2, 4, 0.5 * k) end end
		-- Escalada ligada: as linhas do corpo correm (so na lendaria); no comum, um brilho curto nas garras
		if m:GetAttribute("Escalando") and s.vel > 6 then local p = cf.Position; if not s.uE or (p - s.uE).Magnitude > 7 * k then s.uE = p; s.lE = -(s.lE or 1); local h = K.chao((cf * CF(2.6 * k * s.lE, 0, 5 * k)).Position); if h and h.Material ~= Enum.Material.Water and not m:GetAttribute("NaParede") then local L = coresDe(m); G.cristais(h.Position, 0.6 * k, 3, 4 * k, L, { brilho = lend, seg = 0.6, inclina = 0.8 }) end end end      -- cristais nascem na trilha da corrida
		if m:GetAttribute("Escalando") and lend then s.tE = (s.tE or 0) - dt; if s.tE < 0 then s.tE = 0.07; local p = emCima(s, DORSO[math.random(#DORSO)], K.sorte(0.5, 2.6)); if p then brilha(p, 1, PRISMA[math.random(3)], 1.5 * k, 0.55 * k) end end end
		-- cristais prontos: de vez em quando um deles pisca
		if m:GetAttribute("EscudoCristal") == "pronto" and not m:GetAttribute("Incapacitado") then s.tJ -= dt; if s.tJ < 0 then s.tJ = K.sorte(0.7, 1.9) / (lend and 2 or 1); local p = emCima(s, DORSO[math.random(#DORSO)], K.sorte(2, 3.6)); if p then brilha(p, 1, BRANCO, 0.2, 1.1 * k, { Lifetime = NumberRange.new(0.35, 0.5), Size = K.seq({ 0, 0 }, { 0.5, 1.2 * k }, { 1, 0 }) }) end end end
	end
	X.acabou = function() end
	local function casca(s, abre)                                                -- facetas em volta do corpo: racham e voam (abre) ou voltam a crescer
		local cf, k, lend = s.r.CFrame, s.k, K.lend(s.m); for i = 1, math.ceil((abre and 30 or 22) * PO) do local a = i * 2.4; local z = K.sorte(-7, 8) * k; local o = V(math.cos(a) * 4.4 * k, (4 + math.sin(a) * 3.6) * k, z); if o.Y > 0.6 * k then local p = cf * o; local fora = (p - (cf * V(0, 4 * k, z))).Unit
			if abre then voa(p, fora, 1, 34, 2.1 * k, i % 3 == 0 and BRANCO or tom(s.m), lend or i % 4 == 0) else brilha(p, 1, tom(s.m), 0.6, 1.5 * k, { Lifetime = NumberRange.new(0.5, 0.9), Size = K.seq({ 0, 0 }, { 0.6, 1.6 * k }, { 1, 0 }) }) end end end
	end
	X.em.EscudoCristal = function(s, v)
		local k = s.k; local c = (s.r.CFrame * CF(0, 5 * k, 0)).Position; if v == "quebrou" then casca(s, true); estoura(c, 8.5 * k, s.m, { brota = 14 }); local h = K.chao(s.r.Position); if h then local L, x = coresDe(s.m); G.choque(h.Position, 4 * k, 24 * k, 0.65, x, { brilho = 2.6 }); G.cristais(h.Position, 12 * k, 14, 6.5 * k, L, { brilho = K.lend(s.m), espera = 0.06, seg = 0.9, inclina = 0.8 }) end
		elseif v == "pronto" then casca(s, false); local _, x = coresDe(s.m); K.clarao(c, 14 * k, 0.6, 0.6, x) end
	end
	X.em.Varreu = function(s)                                                   -- a cauda levanta duas voltas de cristal, que estouram logo depois
		K.poeira(s, 0, 40); local k, lend = s.k, K.lend(s.m); local h = K.chao(s.r.Position); if not h then return end; local p = h.Position; local L, c = coresDe(s.m); G.poeirao(p, 9 * k, K.cores(h), 0.8); G.choque(p, 4 * k, 22 * k, 0.55, c, { brilho = 2.4 }); G.cristais(p, 9 * k, 16, 6 * k, L, { brilho = lend, seg = 0.55 }); G.cristais(p, 13 * k, 20, 8 * k, L, { brilho = lend, espera = 0.09, seg = 0.55 }); K.tremer(p, 1)
		task.delay(0.95, function() som("gelo_quebra", p, 0.7, 1.2); for i = 1, K.CEL and 4 or 8 do local a = i * 0.785; local q = p + V(math.cos(a), 0, math.sin(a)) * 12 * k + UP * 2.5 * k; G.bola(q, 4.6 * k, 1, 0.6, c, { brilho = 2.8, eluz = 0.85, abre = 30 }); voa(q, V(math.cos(a), 0.6, math.sin(a)), 4, 26, 1.5 * k, L[i % #L + 1], lend); G.gotas(q, 8, 24, 0.5, { cor = ColorSequence.new(BRANCO, c), brilho = 2.6, abre = 80, seg = 0.8 }) end; K.clarao(p + UP * 4 * k, 26 * k, 0.7, 0.35, c); K.tremer(p, 0.8) end)
	end
	X.em.Escalando = function(s, v)                                             -- arranque: estouro de cristal nos quatro pes e onda de luz; depois as marcas correm atras (em passo)
		if not v then return end; local k, lend = s.k, K.lend(s.m); local L, c = coresDe(s.m); for i, o in ipairs({ { -2.4, -4.6 }, { 2.4, -4.6 }, { -2.4, 4.6 }, { 2.4, 4.6 } }) do local q = (s.r.CFrame * CF(o[1] * k, 0.5 * k, o[2] * k)).Position; brilha(q, lend and 9 or 6, tom(s.m), 7 * k, 0.6 * k); voa(q, V(0, 1, 0), 3, 22, 1.4 * k, L[i % #L + 1], lend) end
		local h = K.chao(s.r.Position); K.clarao(s.r.Position + UP * 4 * k, 22 * k, 0.7, 0.4, c); if h and h.Material ~= Enum.Material.Water then G.choque(h.Position, 3 * k, 18 * k, 0.5, c, { brilho = 2.4 }); G.cristais(h.Position, 7 * k, 10, 5 * k, L, { brilho = lend, seg = 0.7, inclina = 0.9 }); G.poeirao(h.Position, 7 * k, K.cores(h), 0.7) end
	end
	return X
end
