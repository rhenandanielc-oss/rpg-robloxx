-- LoboKit_Servidor (Script em ServerScriptService.LoboAncestral_Kit) - kit Natureza do Lobo Ancestral, PROTOTIPO no place
-- isolado Testes-loboancestral (15/11/2026). Fonte: BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/LoboKit_Servidor.luau.
-- Servidor decide tudo: dono, estado, alvo, alcance, linha de visao, obstaculos, dano, energia, recarga, duracao, noite e
-- acumulo de bonus. O cliente so pede (RemoteEvent PedidoKit) e mostra efeitos (EventoKit). Numeros: ConfigKitLobo [PROPOSTA].
-- Montaria do lobo nao existe neste place: teste montado fica PENDENTE.
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local PFS = game:GetService("PathfindingService")   -- 09/12: rota do lobo do dono ate ele
local Lighting = game:GetService("Lighting")
local Rep = game:GetService("ReplicatedStorage")
local PASTA = Rep:WaitForChild("LoboAncestral")
local CFG = require(PASTA:WaitForChild("ConfigKitLobo"))
local LA = require(PASTA:WaitForChild("LoboAnimacao"))
local AdL = require(PASTA:WaitForChild("AdaptadorLobo"))   -- 29/11: pose animada calculada no servidor (posOsso)
-- 12/12 (lote "Lobo no mapa do jogo"): pasta do jogo "Fauna_LoboAncestral" (antes "Teste_LoboAncestral"); criada se faltar
local AREA = workspace:FindFirstChild("Fauna_LoboAncestral")
if not AREA then AREA = Instance.new("Folder"); AREA.Name = "Fauna_LoboAncestral"; AREA.Parent = workspace end

local remotes = PASTA:FindFirstChild("Remotes") or Instance.new("Folder", PASTA); remotes.Name = "Remotes"
local function remote(n) local r = remotes:FindFirstChild(n) or Instance.new("RemoteEvent", remotes); r.Name = n; return r end
local PEDIDO, EVENTO = remote("PedidoKit"), remote("EventoKit")

local K = {lobos = {}, log = {}}
_G.LoboKit = K
local function log(s) table.insert(K.log, string.format("%.2f %s", os.clock(), s)); if #K.log > 400 then table.remove(K.log, 1) end end
-- 17/11: logs por categoria - [PERCEPCAO] (servidor viu/perdeu), [IA] (decisao do guardiao), [HABILIDADE] (execucao e
-- resultado), [INDICADOR] (o que foi mostrado ao dono). Formato: "<categoria> <lobo>: texto".
local function logc(cat, L, s) log(string.format("[%s] %s: %s", cat, L and L.modelo.Name or "-", s)) end

-- ------------------------------------------------------------------ alvos e geometria
local aplicarDano                                  -- r8: definida mais abaixo (contrato de dano)
local function alvosPasta() return AREA:FindFirstChild("Alvos") end
-- r8 (18/11, "contrato de criatura", so arquivos do Lobo): alvo nao precisa mais estar na pasta de teste. Vale:
--   (a) Model com Humanoid vivo; (b) Model com atributo Criatura = true (convencao ja usada pelo Lobo Artico) ou
--   GuardiaoNinho (guardioes do jogo), com Vida > 0 e sem Incapacitado. As protecoes (dono, aliado, zona segura, PvP,
--   mesmo dono) continuam em protegido(). O Lobo tambem EXPOE o contrato (Criatura, Vida/VidaMax, ReceberDano).
local function ehCriatura(m) return m:GetAttribute("Criatura") == true or m:GetAttribute("GuardiaoNinho") == true end
local function alvoValido(m)
	if typeof(m) ~= "Instance" or not m:IsA("Model") or not m:IsDescendantOf(workspace) then return false end
	local h = m:FindFirstChildOfClass("Humanoid")
	if h then return h.Health > 0 and (m.PrimaryPart or m:FindFirstChild("HumanoidRootPart")) ~= nil end
	if ehCriatura(m) then
		if m:GetAttribute("Incapacitado") or m:GetAttribute("Estado") == "Morto" then return false end
		return (m:GetAttribute("Vida") or 1) > 0 and m:FindFirstChildWhichIsA("BasePart", true) ~= nil
	end
	return false
end
local function centro(m) local r = m.PrimaryPart or m:FindFirstChild("HumanoidRootPart"); return r and r.Position or (m:IsA("Model") and m:GetPivot().Position) end
-- sobe de uma parte ate o Model do alvo (personagem, criatura ou guardiao)
local function modeloAlvo(inst)
	local m = inst and inst:FindFirstAncestorOfClass("Model")
	while m do
		if m:FindFirstChildOfClass("Humanoid") or ehCriatura(m) then return m end
		m = m:FindFirstAncestorOfClass("Model")
	end
end
-- candidatos perto do lobo (partes num raio -> modelos alvo unicos); a pasta Alvos do ensaio continua valendo
local function candidatos(L, raio)
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = {L.modelo}
	local vistos, lista = {}, {}
	for _, pt in ipairs(workspace:GetPartBoundsInRadius(L.modelo:GetPivot().Position, raio, op)) do
		local m = modeloAlvo(pt)
		if m and not vistos[m] then vistos[m] = true; table.insert(lista, m) end
	end
	local pa = alvosPasta()
	for _, a in ipairs(pa and pa:GetChildren() or {}) do if not vistos[a] then vistos[a] = true; table.insert(lista, a) end end
	return lista
end
-- r5 (18/11, auditoria de compatibilidade): alcance e contato medidos ate a SUPERFICIE do corpo do alvo (ponto mais proximo
-- das partes visiveis), nao ao centro. Antes: Mordida/Garra 0 em corpos grandes, Salto pousava dentro e o Instinto perdia
-- colossais. Devolve o ponto e a distancia HORIZONTAL ate ele.
-- 20/11 HITBOX DE CONTATO: corpo = capsulas nos ossos (acompanham a animacao, sem cauda/pelos); golpes medidos da BOCA/PATA.
local HB = CFG.Hitbox
local cacheCorpo = setmetatable({}, {__mode = "k"})
local function ignorarOsso(n) for _, k in ipairs(HB.ignorarOssos) do if n:find(k) then return true end end return false end
-- 18/12: caixa do alvo sem pecas perdidas (o Lobo Artico guarda moldes a ~2000 studs: a caixa dava 606x1807x612, a Mordida
-- "encostava" a ~130 studs e a mira apontava para o vazio). Caixa normal (ate 90 studs) = igual a antes.
local function caixaReal(m)
	local cf, sz = m:GetBoundingBox(); if math.max(sz.X, sz.Y, sz.Z) <= 90 then return cf, sz end
	local p = m:GetPivot().Position; local a, b
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and (d.Position - p).Magnitude <= 45 then
			local r = d.Size.Magnitude / 2; if r <= 45 then
				local x, y, z = d.CFrame.XVector:Abs() * d.Size.X / 2, d.CFrame.YVector:Abs() * d.Size.Y / 2, d.CFrame.ZVector:Abs() * d.Size.Z / 2
				local e = x + y + z; a = a and a:Min(d.Position - e) or d.Position - e; b = b and b:Max(d.Position + e) or d.Position + e
			end
		end
	end
	if not a then return cf, sz end
	return CFrame.new((a + b) / 2), b - a
end
local function corpoDe(m)
	local c = cacheCorpo[m]
	if c == false or (c and c.esc == m:GetScale()) then return c or nil end   -- 20/12: o lobo cresce aos poucos; o raio acompanha
	local ossos, segs = {}, {}
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("Bone") then ossos[d.Name] = d end end
	local esc = (m.GetScale and m:GetScale()) or 1
	if ossos.Peito and ossos.Pelve and ossos.Cabeca and ossos.Mandibula then          -- quadrupede no padrao do Lobo
		for _, sg in ipairs(HB.capsulasLobo) do
			local a, b = ossos[sg[1]], ossos[sg[2]]
			if a and b then table.insert(segs, {a, b, sg[3] * esc}) end
		end
	elseif next(ossos) then                                                             -- outra criatura com ossos: osso -> pai
		local _, sz = caixaReal(m); local r = math.min(sz.X, sz.Y, sz.Z) * HB.raioGenerico
		for _, b in pairs(ossos) do
			local pai = b.Parent
			if pai and pai:IsA("Bone") and not ignorarOsso(b.Name) and not ignorarOsso(pai.Name) then table.insert(segs, {pai, b, r}) end
		end
	end
	if #segs == 0 then cacheCorpo[m] = false; return nil end
	segs.esc = m:GetScale(); cacheCorpo[m] = segs; return segs
end
local function pontoSeg(p, a, b) local ab = b - a; local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1); return a + ab * t end
-- 29/11 (multiplayer): no servidor REAL os ossos ficam em repouso (a animacao so roda nos clientes). No Play de 1 jogador o
-- servidor via os ossos animados; por isso a finalizacao funcionava la e falhava com 2 clientes (caido "em pe" no servidor:
-- flanco e boca no lugar errado, "boca a 3,60 da barriga"). posOsso calcula a posicao do osso pela pose que o lobo esta
-- mostrando (L.poseServidor: caido de lado = CaidoLado; atacante mordendo = clipe da mordida no tempo atual), a partir dos
-- dados do clipe (mesmo calculo do cavaleiro no cliente). Sem pose registrada, usa o osso como antes.
local function posOsso(m, b)
	local L = K.lobos[m]; local ps = L and L.poseServidor
	if not ps then return b.TransformedWorldCFrame.Position end
	local okC, c = pcall(AdL.clipe, ps.clipe)
	if not okC or not c then return b.TransformedWorldCFrame.Position end
	local t = ps.t or (os.clock() - (ps.inicio or os.clock()))
	local i = math.floor(t * c.fps + 0.5)
	if c.loop then i = i % c.quadros else i = math.clamp(i, 0, c.quadros - 1) end
	local cadeia, x = {}, b
	while x and x:IsA("Bone") do table.insert(cadeia, 1, x); x = x.Parent end
	if not (x and x:IsA("BasePart")) then return b.TransformedWorldCFrame.Position end
	local cf = x.CFrame
	for _, o in ipairs(cadeia) do cf = cf * o.CFrame * (AdL.cframe(c, o.Name, i, true) or CFrame.identity) end
	return cf.Position
end
K.posOsso = posOsso
-- distancia 3D de um ponto a SUPERFICIE do corpo (capsulas); nil se o alvo nao tem ossos
local function distCorpo(alvo, p)
	local segs = corpoDe(alvo); if not segs then return nil end
	local md, mq = math.huge, nil
	for _, sg in ipairs(segs) do
		local q = pontoSeg(p, posOsso(alvo, sg[1]), posOsso(alvo, sg[2]))
		local d = (p - q).Magnitude - sg[3]
		if d < md then md, mq = d, q end
	end
	return md, mq
end
K.distCorpo = distCorpo
local function ossoDe(m, nome) local x = m:FindFirstChild(nome, true); return x and x:IsA("Bone") and x or nil end
-- ponta do focinho do lobo (Mandibula + HB.boca na direcao pescoco -> mandibula) e patas dianteiras
local function boca(L)
	local mj, pc = ossoDe(L.modelo, "Mandibula"), ossoDe(L.modelo, "Pescoco1")
	if not (mj and pc) then local piv = L.modelo:GetPivot(); return piv.Position + piv.LookVector * 6.3 + Vector3.new(0, 6.3, 0) end
	local a, b = posOsso(L.modelo, pc), posOsso(L.modelo, mj)
	return b + (b - a).Unit * HB.boca * ((L.modelo.GetScale and L.modelo:GetScale()) or 1)
end
local function patas(L)
	local r = {}
	for _, n in ipairs({"MaoD", "MaoE"}) do local o = ossoDe(L.modelo, n); if o then table.insert(r, posOsso(L.modelo, o)) end end
	return r
end
K.boca = boca
K.patas = patas
-- 20/12: pontos que o golpe toca. Lobo novo e baixo: ergue a cabeca/pata ate a altura do adulto para alcancar o corpo do rival
-- (so na vertical; na horizontal continua exigindo encostar). Adulto e Anciao: igual a antes.
local function pontosGolpe(L, nome)
	local r = (nome == "Garra") and patas(L) or {boca(L)}
	local sobe = (1 - (L.esc or 1)) * 6.3
	if sobe > 0.05 then for i = 1, #r do table.insert(r, r[i] + Vector3.new(0, sobe / 2, 0)); table.insert(r, r[i] + Vector3.new(0, sobe, 0)) end end
	local X = L.ia and L.ia.duelo and K.lobos[L.ia.alvo]                       -- 21/12 briga de lobos: a cabeca acompanha a ladeira e a altura do rival
	local dy = X and math.clamp(X.modelo:GetPivot().Position.Y - L.modelo:GetPivot().Position.Y, -3, 3) - ((L.esc or 1) - (X.esc or 1)) * 6.3 or 0
	if math.abs(dy) > 0.05 then for i = 1, #r do table.insert(r, r[i] + Vector3.new(0, dy / 2, 0)); table.insert(r, r[i] + Vector3.new(0, dy, 0)) end end
	return r
end
K.pontosGolpe = pontosGolpe
-- contato de um golpe: menor distancia entre os pontos de ataque e o corpo; sem ossos no alvo = caixa das partes (como antes)
local function contato(alvo, pontos)
	local md = math.huge
	for _, p in ipairs(pontos) do
		local d = distCorpo(alvo, p)
		if d == nil then                                                                   -- fallback: superficie das partes visiveis
			for _, pt in ipairs(alvo:GetDescendants()) do
				if pt:IsA("BasePart") and pt.Transparency < 1 then
					local l = pt.CFrame:PointToObjectSpace(p); local h = pt.Size / 2
					local q = pt.CFrame:PointToWorldSpace(Vector3.new(math.clamp(l.X, -h.X, h.X), math.clamp(l.Y, -h.Y, h.Y), math.clamp(l.Z, -h.Z, h.Z)))
					d = math.min(d or math.huge, (p - q).Magnitude)
				end
			end
		end
		if d and d < md then md = d end
	end
	return md
end
K.contato = contato
-- r3 20/11: lado da BARRIGA do caido (onde estao as patas), perpendicular ao eixo Peito-Pelve: +1/-1 em nrm, mais a medida
function K.ladoBarriga(alvo)
	local pe, pv = alvo:FindFirstChild("Peito", true), alvo:FindFirstChild("Pelve", true)
	if not (pe and pv and pe:IsA("Bone") and pv:IsA("Bone")) then return nil end
	local P1, P2 = posOsso(alvo, pe), posOsso(alvo, pv)
	local e = Vector3.new(P1.X - P2.X, 0, P1.Z - P2.Z); if e.Magnitude < 1e-3 then return nil end
	e = e.Unit; local nrm = Vector3.new(-e.Z, 0, e.X); local meio = (P1 + P2) / 2
	local soma, n = Vector3.zero, 0
	for _, nm in ipairs({"MaoE", "MaoD", "PeE", "PeD"}) do local o = alvo:FindFirstChild(nm, true); if o and o:IsA("Bone") then soma += posOsso(alvo, o); n += 1 end end
	local lp = 0
	if n > 0 then local d = soma / n - meio; lp = Vector3.new(d.X, 0, d.Z):Dot(nrm) end
	return (lp < 0) and -1 or 1, lp, nrm, P1, P2
end
-- r3 20/11: capsula do TRONCO para a mordida. Em pe/deitado sobre o peito: Pelve-Peito com raio 1,3 x escala. Deitado DE LADO
-- (atributo CaidoLado): a coluna fica na borda de cima e a barriga para o lado das patas, entao a capsula vai para o centro
-- real do tronco (ladoDesloc) com a meia largura medida (ladoRaio), as duas como fracao do comprimento Peito-Pelve.
function K.troncoAlvo(alvo)
	local E = CFG.Controle.estilo
	local pe, pv = alvo:FindFirstChild("Peito", true), alvo:FindFirstChild("Pelve", true)
	if not (pe and pv and pe:IsA("Bone") and pv:IsA("Bone")) then return nil end
	local P1, P2 = posOsso(alvo, pe), posOsso(alvo, pv)
	if alvo:GetAttribute("CaidoLado") then
		local s, _, nrm = K.ladoBarriga(alvo)
		if s then
			local len = (P1 - P2).Magnitude; local off = nrm * (s * E.ladoDesloc * len)
			return P1 + off, P2 + off, E.ladoRaio * len, nrm * s
		end
	end
	return P1, P2, E.raioTronco * ((alvo.GetScale and alvo:GetScale()) or 1), nil
end
-- 20/11 r2: distancia a superficie do TRONCO (barriga/flanco = capsula Pelve-Peito); outras criaturas: o corpo todo
function K.distTronco(alvo, p)
	local P1, P2, raio = K.troncoAlvo(alvo)
	if P1 then return (p - pontoSeg(p, P2, P1)).Magnitude - raio end
	return contato(alvo, {p})
end
local function pontoProximo(alvo, de)
	-- 20/11: com ossos, superficie das capsulas (horizontal, como antes); sem ossos, caixa das partes
	local segs = corpoDe(alvo)
	if segs then
		local mq, md = nil, math.huge
		for _, sg in ipairs(segs) do
			local a, b = posOsso(alvo, sg[1]), posOsso(alvo, sg[2])
			local a2, b2 = Vector3.new(a.X, de.Y, a.Z), Vector3.new(b.X, de.Y, b.Z)
			local q = pontoSeg(de, a2, b2)
			local d = math.max(0, (Vector3.new(de.X, 0, de.Z) - Vector3.new(q.X, 0, q.Z)).Magnitude - sg[3])
			if d < md then
				local dir = Vector3.new(de.X - q.X, 0, de.Z - q.Z); dir = dir.Magnitude > 1e-3 and dir.Unit or Vector3.zero
				local qy = pontoSeg(de, a, b).Y
				md, mq = d, Vector3.new(q.X, qy, q.Z) + dir * sg[3]
			end
		end
		return mq, md
	end
	local melhor, md = nil, math.huge
	for _, p in ipairs(alvo:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local l = p.CFrame:PointToObjectSpace(de); local h = p.Size / 2
			local q = p.CFrame:PointToWorldSpace(Vector3.new(math.clamp(l.X, -h.X, h.X), math.clamp(l.Y, -h.Y, h.Y), math.clamp(l.Z, -h.Z, h.Z)))
			local dd = Vector3.new(q.X - de.X, 0, q.Z - de.Z).Magnitude
			if dd < md then melhor, md = q, dd end
		end
	end
	if not melhor then local c = centro(alvo); return c, c and Vector3.new(c.X - de.X, 0, c.Z - de.Z).Magnitude or math.huge end
	return melhor, md
end
-- r6 (18/11): mesmas PROTECOES do jogo (regra de Nucleo.alvosValidos/emZonaSegura, lida em src/, copiada aqui; o Nucleo
-- nao foi alterado): nunca o dono; nunca aliado do dono (AliadoDe); nunca alvo dentro de parte com a tag "ZonaSegura";
-- jogador so com workspace.PvPAtivo. Vale para basicos, Salto, Investida, dano, marca, Instinto (pegadas/revelar) e IA.
-- A integracao com N.ferir/alvosValidos do jogo continua pendente (etapa combinada).
local CS = game:GetService("CollectionService")
local function emZonaSegura(pos)
	for _, z in ipairs(CS:GetTagged("ZonaSegura")) do
		if z:IsA("BasePart") then
			local p = z.CFrame:PointToObjectSpace(pos); local s = z.Size / 2
			if math.abs(p.X) <= s.X and math.abs(p.Y) <= s.Y and math.abs(p.Z) <= s.Z then return true end
		end
	end
	return false
end
-- 10/12 (regra 19 do usuario): lobos selvagens nao se atacam; Lobo Ancestral e Lobo Artico contam como a mesma especie.
local ESPECIE_LOBO = {LoboAncestral = true, LoboArtico = true}
local function loboSelvagem(m)
	if (m:GetAttribute("DonoUserId") or 0) ~= 0 then return false end
	return K.lobos[m] ~= nil or ESPECIE_LOBO[m:GetAttribute("Especie") or ""] == true
end
local function ehLobo(m) return K.lobos[m] ~= nil or ESPECIE_LOBO[m:GetAttribute("Especie") or ""] == true end
local function protegido(L, m)
	local dono = L and L.dono and L.dono.UserId
	if L and m == L.modelo then return "proprio lobo" end
	if L and not dono and loboSelvagem(m) then return "mesma especie" end
	if dono and m:GetAttribute("DonoUserId") == dono then return "mesmo dono" end   -- r8: criaturas do mesmo jogador
	local plr = Players:GetPlayerFromCharacter(m)
	if plr then
		if dono and plr.UserId == dono then return "dono" end
		-- 10/12 (decisao do usuario, "Lobo selvagem vivo"): o lobo SEM dono e PvE e pode atacar o jogador; com dono, so com PvP
		if dono and workspace:GetAttribute("PvPAtivo") ~= true then return "PvP desligado" end
	end
	if dono and m:GetAttribute("AliadoDe") == dono then return "aliado" end
	-- 19/11: criatura de OUTRO jogador so e alvo do lobo de um dono com PvP ligado (lobo selvagem segue podendo atacar: PvE)
	local donoAlvo = m:GetAttribute("DonoUserId")
	if dono and donoAlvo and donoAlvo ~= 0 and donoAlvo ~= dono and workspace:GetAttribute("PvPAtivo") ~= true then return "PvP desligado (criatura de outro jogador)" end
	local c = centro(m); if c and emZonaSegura(c) then return "zona segura" end
	return nil
end
local function alvoPermitido(L, m) return alvoValido(m) and not protegido(L, m) end
K.protegido = protegido
local function filtro(L, extra)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude
	local lista = {L.modelo}
	for _, x in ipairs(extra or {}) do table.insert(lista, x) end
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(lista, pl.Character) end end
	p.FilterDescendantsInstances = lista; return p
end
local function peito(L) return L.modelo:GetPivot().Position + Vector3.new(0, 4.5, 0) end
-- linha de visao: raio do peito do lobo ao centro do alvo; so o proprio alvo pode ser atingido
local function lobosModelos() local t = {}; for m in pairs(K.lobos) do table.insert(t, m) end; return t end   -- 11/12: companheiro de caca nao tapa a visao
local function linhaDeVisao(L, alvo, ignora)
	-- 24/11: mira o MEIO da caixa do alvo (antes: o pivo/RootPart, que no Lobo fica rente ao pe; com o chao 2 studs acima do
	-- pivo perto do spawn o raio batia no terreno e a Mordida montada dava "sem alvo" mesmo encostando)
	local bb = alvo:IsA("Model") and caixaReal(alvo)
	local a, b = peito(L), (bb and bb.Position or centro(alvo))
	local hit = workspace:Raycast(a, b - a, filtro(L, ignora))
	return hit == nil or hit.Instance:IsDescendantOf(alvo)
end
-- 03/12 (decisao do usuario, lote "acertos no PvP montado"): golpe de CONTATO (Mordida, Garra, Investida) que toca um
-- cavaleiro MONTADO acerta o LOBO dele quando esse lobo tambem esta ao alcance do MESMO golpe (contato <= limite do golpe e
-- linha de visao), de qualquer angulo. O cavaleiro so leva o golpe se o lobo dele estiver fora do alcance. Sem imunidade e sem
-- novo modo de mira: alvo escolhido (Salto travado no cavaleiro) segue a regra de sempre. Antes: pelo flanco as pernas do
-- cavaleiro ficavam mais perto da boca que o corpo do lobo e o golpe ia para o cavaleiro (Mordida/Investida, variando).
local function montariaDe(m)
	local plr = Players:GetPlayerFromCharacter(m); if not plr then return nil end
	for mod in pairs(K.lobos) do
		local f = mod:GetAttribute("FaseMontaria")
		if mod:GetAttribute("CavaleiroUserId") == plr.UserId and (f == "montado" or f == "subindo") then return mod end
	end
end
local function montariaPrioritaria(L, alvo, d, pontos, lim)
	local mont = montariaDe(alvo)
	if not mont or mont == L.modelo or not alvoPermitido(L, mont) then return alvo, d end
	local dm = contato(mont, pontos)
	if dm <= lim and linhaDeVisao(L, mont) then
		logc("HITBOX", L, string.format("cavaleiro %s tocado (%.2f) -> golpe no lobo montado %s (%.2f; limite %.1f)", alvo.Name, d, mont.Name, dm, lim))
		return mont, dm
	end
	logc("HITBOX", L, string.format("cavaleiro %s tocado (%.2f); lobo montado %s fora do alcance (%.2f; limite %.1f) -> golpe no cavaleiro", alvo.Name, d, mont.Name, dm, lim))
	return alvo, d
end
K.montariaPrioritaria = montariaPrioritaria
-- r2 (03/12, teste com 2 clientes): na INVESTIDA (corrida) a boca encosta nas pernas do cavaleiro ~0,2 stud antes do corpo do
-- lobo pelo flanco (cavaleiro 0,91 x lobo 1,11-1,26; limite 1,0) e a corrida parava ali. cavaleiroComMontaria = lobo montado
-- (alvo permitido) do cavaleiro; r3 (07/12): a Investida so ignora o cavaleiro enquanto a corrida alcanca esse lobo (cavaleiroSegue).
local function cavaleiroComMontaria(L, a)
	local mont = montariaDe(a)
	return mont and mont ~= L.modelo and alvoPermitido(L, mont) and mont or nil
end
-- 17/11: velocidade estimada de cada alvo (posicao entre quadros; usa a fisica quando existe). Serve para o Salto antecipar
-- um alvo em movimento e para a IA medir quem se APROXIMA (sem confundir com o proprio movimento do lobo).
K.velAlvos = {}
RS.Heartbeat:Connect(function(dt)
	if dt <= 0 then return end
	local pa = alvosPasta(); local lista = pa and pa:GetChildren() or {}
	for _, L in pairs(K.lobos) do for a in pairs(L.percebidos or {}) do table.insert(lista, a) end end   -- r8
	local feitos = {}                                   -- 19/11: alvo na pasta E percebido entrava 2x por quadro (2a passada = vel 0)
	for _, a in ipairs(lista) do
		if feitos[a] then continue end; feitos[a] = true
		local r = a:IsA("Model") and (a.PrimaryPart or a:FindFirstChild("HumanoidRootPart"))
		if r then
			local e = K.velAlvos[a] or {p = r.Position, v = Vector3.zero}; K.velAlvos[a] = e
			local v = (r.Position - e.p) / dt
			if (r.Position - e.p).Magnitude > 2 then v = Vector3.zero; e.v = Vector3.zero end   -- teletransporte/respawn: nao e velocidade
			if not r.Anchored and r.AssemblyLinearVelocity.Magnitude > 0.5 then v = r.AssemblyLinearVelocity end
			e.v = e.v:Lerp(v, math.min(1, dt * 10)); e.p = r.Position
		end
	end
	for a in pairs(K.velAlvos) do if not a.Parent then K.velAlvos[a] = nil end end
end)
local function velAlvo(a) local e = K.velAlvos[a]; return e and Vector3.new(e.v.X, 0, e.v.Z) or Vector3.zero end

-- ------------------------------------------------------------------ modificadores (tabela unica, aditiva, com teto)
local function recalcular(L)
	local v, e, d = 0, 0, 0
	for _, mod in pairs(L.mods) do v += mod.vel or 0; e += mod.esq or 0; d += mod.dano or 0 end
	L.velMult = (1 + math.min(v, CFG.Acumulo.tetoVelocidade)) * (L.idVel or 1)                     -- 20/12: x idade
	L.esquiva = CFG.Esquiva.chanceBase * (L.idEsq or 1) + math.min(e, CFG.Acumulo.tetoEsquiva)
	L.danoMult = (1 + math.min(d, CFG.Acumulo.tetoDano)) * (L.idDano or 1)
	local m = L.modelo
	m:SetAttribute("VelMult", L.velMult); m:SetAttribute("Esquiva", L.esquiva); m:SetAttribute("DanoMult", L.danoMult)
	local fontes = {} for k in pairs(L.mods) do table.insert(fontes, k) end; table.sort(fontes)
	m:SetAttribute("Bonus", table.concat(fontes, ","))
end
local function setMod(L, nome, mod) L.mods[nome] = mod; recalcular(L) end
K.recalcular = recalcular; K.setMod = setMod; K.CFG_Vida = CFG.Vida; K.CFG_Forca = CFG.Controle.porte.forca    -- 20/12 idades (IdadeLobo)

-- ------------------------------------------------------------------ lobo
local function vivo(L) return L.ativo and L.modelo.Parent ~= nil and L.vida > 0 end
local function registrar(modelo, dono)
	local vidaIni = dono and CFG.Vida or (CFG.VidaLoboSelvagem or CFG.Vida)    -- 23/12: selvagem tem vida propria (lobo de jogador = CFG.Vida + idade)
	local L = {modelo = modelo, dono = dono, C = LA.preparar(modelo), mods = {}, recargas = {}, estado = "Livre",
		energia = CFG.Energia.max, vida = vidaIni, ativo = true, tarefas = {}, noite = false, rastros = {}, percebidos = {}}
	modelo:SetAttribute("DonoUserId", dono and dono.UserId or 0); modelo:SetAttribute("Especie", "LoboAncestral"); L.donoUid = dono and dono.UserId or nil
	-- r8: contrato de criatura (mesmo do Lobo Artico): Criatura, Vida/VidaMax e ReceberDano(valor, elemento, fonte)
	modelo:SetAttribute("Criatura", true); modelo:SetAttribute("VidaMax", vidaIni); modelo:SetAttribute("Vida", vidaIni)
	-- 08/12: partes INVISIVEIS do lobo (ex.: Lobo_Ancestral_Sela, transparencia 1) nao respondem a raios: antes o toque no braco
	-- visivel de um jogador ao lado do lobo batia na sela invisivel e selecionava o lobo. A parte-raiz fica como estava.
	for _, p in ipairs(modelo:GetDescendants()) do
		if p:IsA("BasePart") and p ~= modelo.PrimaryPart and p.Transparency >= 0.99 and not p.CanCollide then p.CanQuery = false end
	end
	local fn = modelo:FindFirstChild("ReceberDano") or Instance.new("BindableFunction"); fn.Name = "ReceberDano"; fn.Parent = modelo
	fn.OnInvoke = function(valor, elemento, fonte)
		if type(valor) ~= "number" or valor <= 0 then return 0, "invalido" end
		local res = K.receberDano(L, valor, fonte)
		return res == "acertou" and valor or 0, res
	end
	-- 26/12 (decisao do usuario de 21/12, "So lobos pequenos"): o crocodilo prende na boca o Filhote e o Jovem (K.serPreso)
	local pr = modelo:FindFirstChild("SerPreso") or Instance.new("BindableFunction"); pr.Name = "SerPreso"; pr.Parent = modelo
	pr.OnInvoke = function(quem, seg) return K.serPreso(L, quem, seg) end
	K.lobos[modelo] = L; L.vidaMax = vidaIni
	if K.idade then K.idade.prender(L) end                                    -- 20/12: passada no ritmo do tamanho
	K.agua.prepararC(L)                                                       -- 10/12: lobo na agua
	recalcular(L)
	if noiteGlobalRef and noiteGlobalRef() then setMod(L, "CacadorNoturno", {vel = CFG.CacadorNoturno.velocidade, esq = CFG.CacadorNoturno.esquiva, dano = CFG.CacadorNoturno.danoFisico}); modelo:SetAttribute("Noite", true) end
	L.C.base("Repouso", 0); L.assenta = true                                  -- 09/12: poe as patas no chao ja parado
	modelo.AncestryChanged:Connect(function(_, pai) if pai == nil then K.remover(L, "removido") end end)
	log("registrado " .. modelo:GetFullName() .. " dono=" .. tostring(dono))
	return L
end
-- 20/12: idades do lobo (modulo filho); carregado antes de qualquer lobo nascer
do
	local mi = script:FindFirstChild("IdadeLobo")
	if CFG.Idade and CFG.Idade.ligado and mi then
		local ok, r = pcall(require, mi); if ok then r.config(CFG.Idade); K.idade = r else log("[IDADE] modulo falhou: " .. tostring(r)) end
	end
	local mc = script:FindFirstChild("CuidadoLobo")                            -- 20/12 lote "Cuidar do lobo"
	if CFG.Cuidado and CFG.Cuidado.ligado and mc then
		local ok, r = pcall(require, mc); if ok then r.config(CFG.Cuidado); K.cuidado = r else log("[CUIDADO] modulo falhou: " .. tostring(r)) end
	end
end
function K.remover(L, motivo)
	if not L.ativo then return end
	if K.limparFinalizacao then pcall(K.limparFinalizacao, L, "lobo removido") end
	if K.limparControle then K.limparControle(L.modelo) end
	L.ativo = false; L.estado = "Removido"
	for _, t in ipairs(L.tarefas) do pcall(task.cancel, t) end
	L.mods = {}; pcall(recalcular, L)
	K.lobos[L.modelo] = nil
	log("lobo encerrado: " .. motivo)
end
function K.morrer(L)
	if L.dono and K.incapacitar then return K.incapacitar(L, "vida zerada") end    -- 11/12: lobo de jogador nao morre, vai ao refugio
	if K.limparFinalizacao then K.limparFinalizacao(L, "lobo morreu") end
	L.vida = 0; L.estado = "Morto"; L.mods = {}; recalcular(L)
	L.modelo:SetAttribute("Caido", nil); L.modelo:SetAttribute("CaidoAte", nil)
	for _, t in ipairs(L.tarefas) do pcall(task.cancel, t) end; L.tarefas = {}
	if K.cairDoSalto then K.cairDoSalto(L) end
	L.C.pararTudo(0.1); L.C.acao("Impacto", 0.05)
	L.modelo:SetAttribute("Estado", "Morto"); log("lobo morto")
	if L.ultimoAgressorUid and K.refugio and K.refugio.contarAbate then K.refugio.contarAbate(L.ultimoAgressorUid, "lobo") end   -- 15/12 lote 2
end
-- dano recebido (para testar esquiva): rola a chance calculada no servidor
function K.receberDano(L, dano, origem)
	if not vivo(L) then return "morto" end
	if origem and not L.dono and loboSelvagem(origem) then return "mesma especie" end   -- 10/12 (regra 19)
	if K.IA2 and K.IA2.sofreu then K.IA2.sofreu(L) end                          -- 10/12: lobo selvagem deitado levanta
	if origem then L.atacadoPor = {alvo = origem, ate = os.clock() + 6} end     -- a IA trata como ameaca (se perceber o atacante)
	if origem and L.dono and K.idade then K.idade.loboAtacado(L, origem) end     -- 20/12: revida; Filhote foge
	if L.estado ~= "Caido" and L.estado ~= "Levantando" and math.random() < L.esquiva then   -- 19/11: caido nao esquiva
		log("esquivou"); logc("ESQUIVA", L, "passiva (sorteio) contra " .. (origem and origem.Name or "?"))
		if K.esquivaDesloc then task.spawn(K.esquivaDesloc, L, origem, "passiva") end   -- 19/11: reacao visivel (sem mudar o resultado)
		return "esquivou"
	end
	if origem and not L.dono and typeof(origem) == "Instance" then              -- 15/12 lote 2/3: quem ACERTOU o selvagem (depois da esquiva)
		local pl = Players:GetPlayerFromCharacter(origem) or (origem.Parent and Players:GetPlayerFromCharacter(origem.Parent))
		local Lo = K.lobos[origem]
		local uidA = pl and pl.UserId or (Lo and Lo.dono and Lo.donoUid)
		if uidA then L.ultimoAgressorUid = uidA end
	end
	L.vida -= dano; L.ultimoDanoS = workspace:GetServerTimeNow(); L.modelo:SetAttribute("Vida", math.max(0, L.vida)); if L.vida <= 0 then K.morrer(L) end
	logc("HABILIDADE", L, string.format("recebeu %.1f de %s (vida %.0f)", dano, origem and origem.Name or "?", math.max(0, L.vida)))
	return "acertou"
end
local function tarefa(L, f)                                                 -- 24/12 revisao: sai da lista ao terminar (a lista so crescia)
	local t, fim = nil, false
	t = task.spawn(function() f(); fim = true; local i = t and table.find(L.tarefas, t); if i then table.remove(L.tarefas, i) end end)
	if not fim then table.insert(L.tarefas, t) end
	return t
end

-- ------------------------------------------------------------------ passiva: Cacador Noturno (estado unico no servidor)
local CN = CFG.CacadorNoturno
local noiteGlobal = nil
noiteGlobalRef = function() return noiteGlobal end
local function ehNoite(ct, anterior)
	local h = anterior and CN.histerese or -CN.histerese          -- histerese: para sair do estado precisa passar a borda
	return ct >= CN.noiteInicio - h or ct < CN.noiteFim + h
end
task.spawn(function()
	while true do
		local n = ehNoite(Lighting.ClockTime, noiteGlobal)
		if n ~= noiteGlobal then
			noiteGlobal = n; workspace:SetAttribute("LoboNoite", n)
			for _, L in pairs(K.lobos) do
				if vivo(L) then
					setMod(L, "CacadorNoturno", n and {vel = CN.velocidade, esq = CN.esquiva, dano = CN.danoFisico} or nil)
					L.modelo:SetAttribute("Noite", n)
					if L.dono then EVENTO:FireClient(L.dono, "Noite", L.modelo, n) end
				end
			end
			log("noite=" .. tostring(n) .. " ClockTime=" .. Lighting.ClockTime)
		end
		task.wait(CN.intervalo)
	end
end)
K.ehNoite = function() return noiteGlobal end

-- ------------------------------------------------------------------ passiva: Instinto de Caca
-- pegadas = posicoes ANTIGAS (>= atrasoMin s) de inimigos que o lobo viu (linha de visao) a <= raio; indicador so para o dono.
-- pista de ninho = direcao aproximada (erro aleatorio +-ninhoErroGraus), sem distancia nem posicao.
local IC = CFG.InstintoCaca
-- v6.2: "revela inimigos escondidos em vegetacao". Vegetacao = parte com atributo Vegetacao = true (arbusto, capim alto).
-- Para o Instinto a vegetacao NAO bloqueia a visao (paredes/rochas continuam bloqueando). Inimigo dentro de vegetacao ou
-- com atributo Escondido = true, a <= raio e visivel por esse criterio, e revelado SO para o dono (contorno no cliente).
local vegCache, vegT = {}, -math.huge
local function partesVegetacao()
	if os.clock() - vegT < 1 then return vegCache end                          -- 24/12 revisao: a IA pedia a lista a cada olhar (varria a pasta toda)
	local l = {}; vegCache = l; vegT = os.clock()
	for _, d in ipairs(AREA:GetDescendants()) do if d:IsA("BasePart") and d:GetAttribute("Vegetacao") then table.insert(l, d) end end
	return l
end
local function escondido(a, veg)
	if a:GetAttribute("Escondido") then return true end
	local c = centro(a); if not c or #veg == 0 then return false end
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.FilterDescendantsInstances = veg
	return #workspace:GetPartBoundsInRadius(c, 1.0, op) > 0
end
local function visaoInstinto(L, alvo, veg)
	local a, b = peito(L), centro(alvo)
	local hit = workspace:Raycast(a, b - a, filtro(L, veg))
	return hit == nil or hit.Instance:IsDescendantOf(alvo)
end
-- 17/11: PERCEPCAO separada do INDICADOR. Antes o laco inteiro dependia de L.dono: um lobo sem dono (IA/guardiao) nao
-- percebia nada. Agora o servidor percebe para TODO lobo vivo (raio, linha de visao com paredes bloqueando e vegetacao
-- nao bloqueando, alvos validos); so os indicadores (pegadas, contorno de revelado, pista de ninho) vao ao dono, por
-- FireClient, nunca a todos. K.percepcaoSemDono = false reproduz o comportamento antigo (teste A/B pelo gancho).
K.percepcaoSemDono = true
local function perceber(L, veg)
	local vistos = {}
	local piv = L.modelo:GetPivot().Position
	for _, a in ipairs(candidatos(L, IC.raio + 40)) do                 -- r8: qualquer criatura/personagem perto (nao so a pasta)
		if alvoPermitido(L, a) then                                        -- r6: protegidos nao sao percebidos/revelados
			local c = centro(a); local _, dist = pontoProximo(a, piv)          -- r5: raio ate a superficie
			if dist <= IC.raio and visaoInstinto(L, a, veg) then
				vistos[a] = {dist = dist, pos = c, escondido = escondido(a, veg), t = os.clock()}
			end
		end
	end
	return vistos
end
K.perceber = perceber
task.spawn(function()
	local t, espera = 0, IC.intervalo
	while true do
		task.wait(espera); t += IC.intervalo
		local veg = partesVegetacao()
		local iniC = os.clock(); local listaL = {}; for _, L in pairs(K.lobos) do table.insert(listaL, L) end
		for _, L in ipairs(listaL) do
			if L.estado == "Refugio" or K.IA2 and K.IA2.pausado(L) then L.percebidos = {}; L.rastros = {}          -- 24/12 revisao: guardado, ou selvagem longe de todos: nao procura alvos (varria 120 studs por segundo)
			elseif vivo(L) and (L.dono or K.percepcaoSemDono) then
				RS.Heartbeat:Wait(); if not vivo(L) then continue end                   -- 24/12 revisao: um lobo por quadro (todos no mesmo quadro dava um pico por segundo)
				local agora = os.clock()
				local vistos = perceber(L, veg)
				-- [PERCEPCAO]: so mudancas (novo / perdido / escondido) para nao inundar o log
				for a, v in pairs(vistos) do
					local antes = L.percebidos[a]
					if not antes then logc("PERCEPCAO", L, string.format("viu %s a %.1f%s", a.Name, v.dist, v.escondido and " (escondido na vegetacao)" or ""))
					elseif antes.escondido ~= v.escondido then logc("PERCEPCAO", L, a.Name .. (v.escondido and " entrou na vegetacao" or " saiu da vegetacao")) end
				end
				for a in pairs(L.percebidos) do if not vistos[a] then logc("PERCEPCAO", L, "perdeu " .. (a.Parent and a.Name or "alvo removido")) end end
				L.percebidos = vistos
				-- rastros (servidor, para qualquer lobo): posicoes vistas com o tempo
				local pistas, revelados = {}, {}
				for a, v in pairs(vistos) do
					local hist = L.rastros[a] or {}; L.rastros[a] = hist
					table.insert(hist, {t = agora, p = v.pos})                       -- 24/12 revisao: altura real (Y 0 deixava a pegada debaixo do chao no mapa)
					if v.escondido then table.insert(revelados, a) end
				end
				for a, hist in pairs(L.rastros) do
					while hist[1] and agora - hist[1].t > IC.rastroSeg do table.remove(hist, 1) end
					if #hist == 0 or not a.Parent then L.rastros[a] = nil
					else
						-- pegadas com IDADE e ordem (o cliente orienta e esmaece pela idade); sempre >= atrasoMin atrasadas
						for _, h in ipairs(hist) do if agora - h.t >= IC.atrasoMin then table.insert(pistas, {p = h.p, idade = agora - h.t, id = a.Name}) end end
					end
				end
				if L.dono then
					K.ultimasPegadas = #pistas
					K.ultimosRevelados = #revelados
					if #pistas > 0 then EVENTO:FireClient(L.dono, "Pegadas", L.modelo, pistas) end
					if #revelados > 0 then EVENTO:FireClient(L.dono, "Revelar", L.modelo, revelados, IC.intervalo + 0.3) end
					local resumo = #pistas .. "/" .. #revelados
					if resumo ~= L.ultimoIndicador then L.ultimoIndicador = resumo; logc("INDICADOR", L, string.format("so ao dono %s: %d pegadas, %d revelados", L.dono.Name, #pistas, #revelados)) end
					if t % IC.ninhoIntervalo < IC.intervalo then
						for _, n in ipairs(AREA:GetDescendants()) do
							if n:IsA("BasePart") and n:GetAttribute("PistaNinho") then
								local d = n.Position - L.modelo:GetPivot().Position
								if Vector3.new(d.X, 0, d.Z).Magnitude <= IC.ninhoRaio then
									local ang = math.atan2(d.X, d.Z) + math.rad((math.random() * 2 - 1) * IC.ninhoErroGraus)
									local dirN = Vector3.new(math.sin(ang), 0, math.cos(ang))
									K.ultimaPistaNinho = {dir = dirN, erroGraus = math.deg(math.acos(math.clamp(dirN:Dot(Vector3.new(d.X, 0, d.Z).Unit), -1, 1)))}
									EVENTO:FireClient(L.dono, "PistaNinho", L.modelo, dirN)
									logc("INDICADOR", L, "pista de ninho ao dono (direcao com erro)")
								end
							end
						end
					end
				end
			end
		end
		espera = math.max(0.1, IC.intervalo - (os.clock() - iniC))
	end
end)

-- ------------------------------------------------------------------ energia e recargas
task.spawn(function()
	while true do
		local dt = task.wait(0.25)
		for _, L in pairs(K.lobos) do
			if vivo(L) then
				L.energia = math.min(CFG.Energia.max, L.energia + CFG.Energia.regenPorS * (L.descansando and CFG.Descanso.regen or 1) * dt)
				local RFv = CFG.Refugio                                              -- 11/12: depois do Chamar a vida sobe devagar fora de combate
				if L.recuperando and RFv and workspace:GetServerTimeNow() - (L.ultimoDanoS or 0) >= RFv.regenEsperaSeg then
					L.vida = math.min(L.vidaMax, L.vida + RFv.regenVidaPorS * dt); if L.vida >= L.vidaMax then L.recuperando = nil end
				end
				L.modelo:SetAttribute("Energia", math.floor(L.energia)); L.modelo:SetAttribute("Vida", L.vida)
			end
		end
	end
end)
local function podeUsar(L, nome, c)
	if not vivo(L) then return false, "lobo inativo" end
	if K.idade and not K.idade.pode(L, nome) then return false, "o lobo ainda é novo para isso" end   -- 20/12: habilidades por idade
	if L.estado ~= "Livre" then return false, "ocupado (" .. L.estado .. ")" end
	if L.basicoAte and os.clock() < L.basicoAte then return false, "ocupado (golpe andando)" end   -- r7
	if L.dashando then return false, "esquivando" end                                                 -- 19/11
	local r = L.recargas[nome]; if r and os.clock() < r then return false, string.format("recarga %.1fs", r - os.clock()) end
	if c.energia and L.energia < c.energia then return false, "energia" end
	return true
end
local function gastar(L, nome, c)
	L.recargas[nome] = os.clock() + (c.recarga or 0)
	if c.energia then L.energia -= c.energia end
	L.modelo:SetAttribute("Recarga_" .. nome, L.recargas[nome])
end
-- Instinto de Caca v6.2: marca da presa (8 s, +10% de dano SO nela; so o dono ve). Marcada = alvo do Salto ou quem o lobo acerta.
local function marcar(L, alvo)
	if not alvoPermitido(L, alvo) then return end
	local novo = not (L.presa and L.presa.alvo == alvo and os.clock() < L.presa.ate)
	L.presa = {alvo = alvo, ate = os.clock() + IC.marcaSeg}
	if novo then logc("HABILIDADE", L, "presa marcada: " .. alvo.Name) end
	if novo and L.dono then EVENTO:FireClient(L.dono, "Marca", L.modelo, alvo, IC.marcaSeg); logc("INDICADOR", L, "marca da presa so ao dono " .. L.dono.Name) end
end
-- 19/11 (IA estrategica): o golpe em curso fica publico no atributo EmAtaque (mesma convencao do combate dos dragoes),
-- para outras IAs (inclusive outro lobo) poderem esquivar/recuar. Limpo no fim do golpe.
local function anunciar(L, nome) L.modelo:SetAttribute("EmAtaque", nome) end
local function encerrar(L, nome) if L.modelo:GetAttribute("EmAtaque") == nome then L.modelo:SetAttribute("EmAtaque", nil) end end
local function presaMarcada(L, alvo) return L.presa ~= nil and L.presa.alvo == alvo and os.clock() < L.presa.ate end
-- r8: aplicacao do dano pelo CONTRATO. Ordem: (1) Nucleo do jogo (N.ferir), se existir no place - resistencias, guardioes,
-- reacao e UltimoCombate ficam com ele; (2) Humanoid; (3) ReceberDano do proprio alvo (esquiva/resistencias dele);
-- (4) guardiao/criatura so com Vida: desconta Vida (guardiao: so lobo COM dono, como no Nucleo; avisa IA_Eventos).
local Nucleo = nil
pcall(function()
	local cd = game:GetService("ServerScriptService"):FindFirstChild("Combate_Dragao")
	local mod = cd and cd:FindFirstChild("Nucleo")
	if mod and mod:IsA("ModuleScript") then Nucleo = require(mod) end
end)
aplicarDano = function(L, alvo, d, tipo)
	local agora = workspace:GetServerTimeNow()
	if Nucleo and Nucleo.ferir and (alvo:FindFirstChildOfClass("Humanoid") or alvo:GetAttribute("GuardiaoNinho")) then   -- 24/12 revisao: o Nucleo so sabe ferir esses dois; lobo e outros animais seguem pelo ReceberDano deles
		local ok = Nucleo.ferir(L.modelo, alvo, d, nil, tipo, "moderado")
		return ok and d or 0, "Nucleo.ferir"
	end
	local h = alvo:FindFirstChildOfClass("Humanoid")
	local aplicado, via = 0, "?"
	if h then h:TakeDamage(d); aplicado, via = d, "Humanoid"
	else
		local fn = alvo:FindFirstChild("ReceberDano")
		if fn and fn:IsA("BindableFunction") then
			local ok, v = pcall(function() return fn:Invoke(d, nil, L.modelo) end)
			aplicado, via = (ok and type(v) == "number") and v or 0, "ReceberDano do alvo"
		elseif alvo:GetAttribute("GuardiaoNinho") then
			via = "Vida do guardiao (sem Nucleo no place)"
			if L.dono then
				local v = math.max(0, (alvo:GetAttribute("Vida") or alvo:GetAttribute("VidaMax") or 600) - d)
				alvo:SetAttribute("Vida", v); alvo:SetAttribute("UltimoDano", agora); aplicado = d
				local ev = game:GetService("ServerStorage"):FindFirstChild("IA_Eventos")
				if ev and ev:FindFirstChild("GuardiaoAtacado") then ev.GuardiaoAtacado:Fire(alvo, (L.dono and L.dono.Character) or L.modelo) end
				if v <= 0 then alvo:SetAttribute("Incapacitado", true); alvo:SetAttribute("Derrotado", agora) end
			else via ..= ": lobo sem dono nao fere guardiao (regra do Nucleo)" end
		elseif alvo:GetAttribute("Criatura") then
			local v = math.max(0, (alvo:GetAttribute("Vida") or 0) - d); alvo:SetAttribute("Vida", v); aplicado, via = d, "Vida da criatura"
		end
	end
	if aplicado > 0 then L.modelo:SetAttribute("UltimoCombate", agora); alvo:SetAttribute("UltimoCombate", agora) end
	return aplicado, via
end
-- 10/12 (regra 19): o animal defende o DONO. Golpe em um jogador avisa o lobo dele; o lobo a pe passa a lutar com quem bateu
-- (o animal e, se tiver, o dono do animal). So termina se o lobo ou os inimigos cairem, ou o dono mandar (K.descansar).
-- Protecoes (PvP desligado, aliado, zona segura) continuam valendo em alvoPermitido. Outras criaturas avisam pelo evento abaixo.
function K.donoAtacado(plr, ag, so)                                       -- so = bateram no lobo, nao no dono (20/12)
	if K.marcarCombateDono and not so then K.marcarCombateDono(plr) end                        -- 11/12: refugio conta o combate do dono
	if typeof(ag) ~= "Instance" or not ag:IsA("Model") or not alvoValido(ag) then return end
	for _, D in pairs(K.lobos) do
		if D.dono == plr and vivo(D) and not D.montada and ag ~= D.modelo and os.clock() >= (D.pausaDefesa or 0) and not protegido(D, ag) then
			if K.idade and K.idade.medo(D, ag) then continue end                     -- 20/12: Filhote nao luta
			local lg = D.largou and D.largou[ag]                                     -- 20/12: o dono mandou largar ESTA briga
			if lg and os.clock() < lg then D.largou[ag] = os.clock() + CFG.Descanso.largarSeg; continue end
			D.inimigos = D.inimigos or {}
			if not so then D.mordeuDono = D.mordeuDono or setmetatable({}, {__mode = "k"}); D.mordeuDono[ag] = os.clock() end   -- 23/12: quem ataca o dono vira o alvo (LoboIA)
			if not D.inimigos[ag] then D.inimigos[ag] = true; logc("DEFESA", D, (so and "lobo" or "dono") .. " atacado por " .. ag.Name) end
		end
	end
end
function K.feriu(L, alvo)
	local plr = Players:GetPlayerFromCharacter(alvo)
	if not plr or plr == L.dono then return end
	K.donoAtacado(plr, L.modelo)
	if L.dono and L.dono.Character then K.donoAtacado(plr, L.dono.Character) end
end
do
	local ev = game:GetService("ServerStorage"):FindFirstChild("Lobo_DonoAtacado") or Instance.new("BindableEvent")
	ev.Name = "Lobo_DonoAtacado"; ev.Parent = game:GetService("ServerStorage")
	ev.Event:Connect(function(plr, ag) K.donoAtacado(plr, ag) end)          -- outras criaturas: :Fire(jogador, modeloQueBateu)
end
local function causarDano(L, alvo, base, tipo)
	local pr = protegido(L, alvo)                                          -- r6: ultima barreira (ex.: alvo entrou na zona no voo)
	if pr then logc("PROTECAO", L, tipo .. " sem dano em " .. alvo.Name .. " (" .. pr .. ")"); return 0 end
	local mult = L.danoMult
	local marcada = presaMarcada(L, alvo)
	if K.cuidado then mult += K.cuidado.bonusDano(L, alvo) end                 -- 20/12: vinculo, so fora do PvP
	if marcada then mult += IC.marcaDano end                                   -- aditivo com noite/kit (teto do dano do kit nao muda)
	local d = base * mult
	local vAntes = alvo:GetAttribute("Vida")
	local aplicado, via = aplicarDano(L, alvo, d, tipo)
	if L.dono and K.conquista and (vAntes or 0) > 0 and (alvo:GetAttribute("Vida") or 0) <= 0 then task.spawn(K.conquista.derrotou, L, alvo) end   -- 18/12: golpe final do lobo do jogador
	logc("HABILIDADE", L, string.format("%s acertou %s: %.1f (x%.2f%s) via %s -> aplicado %.1f", tipo, alvo.Name, d, mult, marcada and ", presa marcada" or "", via, aplicado))
	K.ultimoDano = {tipo = tipo, alvo = alvo.Name, dano = d, aplicado = aplicado, via = via, mult = mult, marcada = marcada}
	marcar(L, alvo)
	if aplicado > 0 then K.feriu(L, alvo) end
	-- 19/11: controle por porte SO depois de acerto valido com dano (uma rolagem por golpe, no servidor)
	if aplicado > 0 and K.rolarControle and alvo.Parent and (alvo:GetAttribute("Vida") or 1) > 0 and alvo:GetAttribute("Estado") ~= "Morto" then
		local ok, R = pcall(K.rolarControle, L, alvo, tipo, aplicado, false, K.forcarControle)
		if not ok then logc("CONTROLE", L, "erro: " .. tostring(R))
		elseif R and R.porteA then
			logc("CONTROLE", L, string.format("%s -> %s: porte %s(%.1f %s, F%.0f) x %s(%.1f %s, F%.0f) rel %+d | chances queda %.0f%% manca %.0f%% lento %.0f%% | %s%s",
				tipo, alvo.Name, R.porteA.nome, R.porteA.medida, R.porteA.idade, R.porteA.forca, R.porteB.nome, R.porteB.medida, R.porteB.idade, R.porteB.forca, R.rel,
				R.cQ * 100, R.cM * 100, R.cL * 100, R.efeito, R.motivo and (" (" .. R.motivo .. ")") or ""))
		end
		K.ultimoControle = R
	end
	return aplicado
end
-- espera ate o tempo t do clipe (pelo relogio do servidor); cancela se o lobo deixar de existir
local function ate(L, t0, t) while vivo(L) and os.clock() - t0 < t do RS.Heartbeat:Wait() end return vivo(L) end

-- ------------------------------------------------------------------ CONTROLE POR PORTE, QUEDA E FINALIZACAO (19/11) [PROPOSTA]
-- Contrato geral das domesticaveis (prototipo no Lobo; as outras especies adotam nos chats delas):
--   ALVO expoe: PorteOmbro ou PorteComprimento (studs, adulto), Idade, Forca (indice §0c), Domesticavel = true, DonoUserId
--   (0 = selvagem), ImuneDerrubada / ImuneLentidao (opcionais).
--   ESTADOS TEMPORARIOS (atributos no alvo, decididos so no servidor, so depois de acerto com dano > 0):
--     LentidaoControle (0..0,6) + LentidaoAte; Mancando = true + LentidaoAte; Caido = true + CaidoAte (Vida > 0).
--     Caido NUNCA usa Incapacitado (os sistemas atuais deixam de mirar quem esta Incapacitado).
--   DESFECHO (so por finalizacao anunciada com contato real): selvagem -> Vida 0 + Estado "Morto" (sem loot/respawn aqui);
--     criatura de jogador -> RetiradaDeCombate + Incapacitado (vai ao refugio; integracao pendente); humano -> nunca.
local CT = CFG.Controle
K.ultimoStun, K.drCtrl = {}, {}
local function classePorte(m)
	local L2 = K.lobos[m]
	local ombro, comp, idade, forca
	if L2 then   -- lobo do kit: porte oficial; atributos so para os testes de porte simulado (registrado no log)
		ombro, idade, forca = m:GetAttribute("PorteOmbro") or CT.porte.ombro, m:GetAttribute("Idade") or CT.porte.idade, m:GetAttribute("Forca") or CT.porte.forca
	else ombro, comp, idade, forca = m:GetAttribute("PorteOmbro"), m:GetAttribute("PorteComprimento"), m:GetAttribute("Idade") or "Adulto", m:GetAttribute("Forca") end
	local medida, fonte = ombro, "ombro"
	if not medida and comp then medida, fonte = comp / 2.5, "comprimento/2,5" end
	if not medida then local _, sz = caixaReal(m); medida, fonte = sz.Y * 0.65, "estimado pela caixa" end
	medida *= (CT.tamanhoIdade[idade] or 1)
	local nome, idx = "colossal", 4
	for i, c in ipairs(CT.classes) do if medida < c[2] then nome, idx = c[1], i; break end end
	forca = (forca or 20) * (CT.forcaIdade[idade] or 1)
	return {nome = nome, idx = idx, medida = medida, fonte = fonte, forca = forca, idade = idade}
end
K.classePorte = classePorte
local function deJogador(m) return (m:GetAttribute("DonoUserId") or 0) ~= 0 end
local function ehDomesticavel(m) return K.lobos[m] ~= nil or m:GetAttribute("Domesticavel") == true or m:GetAttribute("GuardiaoNinho") ~= nil end
local function agoraS() return workspace:GetServerTimeNow() end
-- aplica (ou so simula) o controle depois de um acerto valido; devolve o resultado para log/medicao
function K.rolarControle(L, alvo, tipo, aplicado, simular, forcar)
	local g = CT.golpes[tipo]
	if not g or not alvo or not alvo.Parent then return {efeito = "nenhum", motivo = "golpe sem controle"} end
	if Players:GetPlayerFromCharacter(alvo) then return {efeito = "nenhum", motivo = "humano: regra so de criatura"} end
	if not ehDomesticavel(alvo) then return {efeito = "nenhum", motivo = "nao e domesticavel (fauna de recurso/outro)"} end
	if not simular and (aplicado or 0) <= 0 then return {efeito = "nenhum", motivo = "sem dano valido (esquiva/protecao)"} end
	local pa, pb = classePorte(L.modelo), classePorte(alvo)
	local rel = math.clamp(pa.idx - pb.idx, -3, 3)
	local fP = CT.porteRelativo[rel] or 1
	local fF = math.clamp(pa.forca / math.max(pb.forca, 1), CT.forcaMinMax[1], CT.forcaMinMax[2])
	local k = g.impacto * fP * fF
	local cQ = (g.impacto >= CT.queda.impactoMin and not alvo:GetAttribute("ImuneDerrubada")) and CT.queda.chance * k or 0
	local cM = (g.impacto >= CT.manca.impactoMin and not alvo:GetAttribute("ImuneLentidao")) and CT.manca.chance * k or 0
	local cL = (not alvo:GetAttribute("ImuneLentidao")) and CT.lento.chance * k or 0
	local R = {porteA = pa, porteB = pb, rel = rel, fP = fP, fF = fF, cQ = cQ, cM = cM, cL = cL, efeito = "nenhum"}
	local t = agoraS()
	local pvp = deJogador(alvo) and L.dono ~= nil         -- PvP = criatura de jogador atacada por criatura de outro jogador (selvagem = PvE)
	local dr = K.drCtrl[alvo]
	if pvp and dr and t > dr.ate + CT.pvp.janela then dr = nil; K.drCtrl[alvo] = nil end
	local u = math.random()
	local efeito
	if forcar then efeito = forcar
	elseif u < cQ then efeito = "queda" elseif u < cQ + cM then efeito = "manca" elseif u < cQ + cM + cL then efeito = "lento" end
	if not efeito then R.motivo = string.format("sorteio %.2f acima das chances", u); return R end
	-- regras oficiais: >= 4 s entre atordoamentos (queda); PvP: duracao curta, resistencia a repeticao, imunidade temporaria
	-- r2: os 4 s contam a partir de quando o alvo TERMINA de levantar (de pe), nao do inicio da queda: sem derrubada em cadeia
	if efeito == "queda" and K.ultimoStun[alvo] and t < K.ultimoStun[alvo] + CT.queda.intervaloMin then
		R.motivo = string.format("queda negada: de pe ha %.1f s (< %d s)", math.max(0, t - K.ultimoStun[alvo]), CT.queda.intervaloMin); efeito = "manca"
	end
	if pvp and dr and dr.imuneAte and t < dr.imuneAte then R.efeito = "nenhum"; R.motivo = "imune a controle (PvP, repeticao)"; return R end
	local base = (efeito == "queda" and CT.queda.dur) or (efeito == "manca" and CT.manca.dur) or CT.lento.dur
	local dur = base * (CT.duracaoPorte[pb.nome] or 1)
	if efeito == "queda" and CT.queda.extraEnfraquecido then                      -- r2: enfraquecido (Vida <= limite de finalizar) levanta mais devagar
		local vF = (alvo:GetAttribute("Vida") or 1) / math.max(alvo:GetAttribute("VidaMax") or 1, 1)
		if vF <= CT.finalizar.vidaAlvoMax then dur += CT.queda.extraEnfraquecido * (CT.duracaoPorte[pb.nome] or 1); R.enfraquecido = true end
	end
	if pvp then dur *= CT.pvp.fatorDur * (0.5 ^ (dr and dr.n or 0)) end
	R.efeito, R.dur = efeito, dur
	R.fracao = (efeito == "manca" and CT.manca.fracao) or (efeito == "lento" and CT.lento.fracao) or nil
	if simular then return R end
	if pvp then
		dr = dr or {n = 0, ate = 0}; dr.n += 1; dr.ate = t
		if dr.n >= CT.pvp.maxSeguidos then dr.imuneAte = t + dur + CT.pvp.imuneSeg end
		K.drCtrl[alvo] = dr
	end
	K.aplicarEstado(L, alvo, efeito, dur, R.fracao)
	return R
end
-- estados temporarios: no lobo do kit mexem no estado/velocidade; em outro modelo so os atributos do contrato
-- r3 20/11: escolhe o lado em que o caido tomba. Preferido: cair para LONGE do atacante (barriga voltada para ele). Confere,
-- na escala do alvo, se ha espaco para as pernas (lado da barriga) e para as costas (lado oposto) - paredes e outros corpos
-- por raio horizontal, chao/desnivel por raio para baixo. Nenhum lado livre: o de mais espaco, e o log registra a limitacao.
local function espacoLado(alvo, piv, dir, s)
	local QL = CT.queda.lateral
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	local ign = {alvo}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ign, pl.Character) end end
	rp.FilterDescendantsInstances = ign
	local o = piv.Position + Vector3.new(0, QL.alturaSonda * s, 0)
	local perna, costas = QL.pernas * s, QL.costas * s
	local h1 = workspace:Raycast(o, dir * perna, rp); local h2 = workspace:Raycast(o, -dir * costas, rp)
	local livreP = h1 and (h1.Position - o).Magnitude or perna
	local livreC = h2 and (h2.Position - o).Magnitude or costas
	local motivo = nil
	if h1 then motivo = "pernas batem em " .. h1.Instance.Name elseif h2 then motivo = "costas batem em " .. h2.Instance.Name end
	if not motivo then
		for _, ponta in ipairs({o + dir * perna * 0.8, o - dir * costas * 0.8}) do
			local hc = workspace:Raycast(ponta, Vector3.new(0, -(QL.alturaSonda * s + QL.desnivelMax * s + 1), 0), rp)
			if not hc then motivo = "sem chao"; break end
			if math.abs(hc.Position.Y - piv.Position.Y) > QL.desnivelMax * s then motivo = string.format("desnivel %.1f", hc.Position.Y - piv.Position.Y); break end
		end
	end
	return motivo, livreP / perna + livreC / costas
end
function K.escolherLadoQueda(L, alvo)
	local QL = CT.queda.lateral
	local piv = alvo:GetPivot(); local s = (alvo.GetScale and alvo:GetScale()) or 1
	local pA = L.modelo:GetPivot().Position
	local dir = Vector3.new(piv.Position.X - pA.X, 0, piv.Position.Z - pA.Z)
	local rv = Vector3.new(piv.RightVector.X, 0, piv.RightVector.Z).Unit
	local function barriga(lado) return rv * QL.barrigaE * (lado == "E" and 1 or -1) end
	-- barriga voltada para o atacante: o lado cuja barriga aponta contra o golpe (dir vai do atacante para o alvo)
	local pref = (dir.Magnitude < 0.1 or barriga("E"):Dot(-dir.Unit) >= 0) and "E" or "D"
	local outro = (pref == "E") and "D" or "E"
	local res = {}
	for _, lado in ipairs({pref, outro}) do
		local m, folga = espacoLado(alvo, piv, barriga(lado), s)
		res[lado] = {m = m, folga = folga}
		if not m then return lado, (lado == pref) and "barriga para o atacante" or ("outro lado: " .. tostring(res[pref].m)) end
	end
	local lado = (res.E.folga >= res.D.folga) and "E" or "D"
	return lado, string.format("LIMITACAO: nenhum lado livre (E: %s; D: %s) - usa o de mais espaco", tostring(res.E.m), tostring(res.D.m))
end
function K.aplicarEstado(L, alvo, efeito, dur, fracao)
	local t = agoraS()
	local L2 = K.lobos[alvo]
	if efeito == "queda" then
		local QL = CT.queda.lateral
		local ladoQ, porqueQ = "E", "-"
		-- r3: ja caido de lado (nova queda antes de levantar): mantem o lado e so prolonga, sem repetir o tombo
		local jaCaido = L2 and L2.estado == "Caido" and alvo:GetAttribute("CaidoLado")
		if jaCaido then ladoQ, porqueQ = jaCaido, "ja estava caido"
		elseif L2 then ladoQ, porqueQ = K.escolherLadoQueda(L, alvo) end
		local okC, cl = pcall(LA.clipe, QL.clipeLevantar .. ladoQ)
		local tLev = (L2 and okC and cl and cl.quadros) and (cl.quadros / cl.fps / CT.queda.levantarVel) or (L2 and 1.6 or 0)
		for k in pairs(K.ultimoStun) do if not k.Parent then K.ultimoStun[k] = nil; K.drCtrl[k] = nil end end   -- 24/12 revisao: animal que ja sumiu
		K.ultimoStun[alvo] = t + dur + tLev                                       -- fim do levantar (de pe)
		alvo:SetAttribute("Caido", true); alvo:SetAttribute("CaidoAte", t + dur)
		if L2 and vivo(L2) then
			K.limparFinalizacao(L2, "derrubado durante a finalizacao")
			-- interrompe tudo o que estava em curso (habilidade, golpe andando, esquiva): sem dano atrasado de quem caiu
			for _, tk in ipairs(L2.tarefas) do pcall(task.cancel, tk) end; L2.tarefas = {}
			if K.cairDoSalto then K.cairDoSalto(L2) end
			L2.modelo:SetAttribute("EmAtaque", nil); L2.dashando = false
			if L2.ia then L2.ia.mov = nil; L2.ia.andando = false end
			-- 29/11: a IA para com Repouso (Idle); antes passava o CaidoLado, que tocava junto do tombo (mesma prioridade) e
			-- misturava 50/50 a pose deitada no tombo do lobo de IA. O CaidoLado entra so depois do tombo, como no lobo de jogador.
			pcall(function() if K.IA2 and K.IA2.pararMov and L2.ia then K.IA2.pararMov(L2, L2.ia, "Repouso") end end)
			L2.estado = "Caido"; L2.basicoAte = nil
			-- r3 20/11: tombo LATERAL proprio (QuedaLado) -> laco de lado respirando (CaidoLado); nada de Deitado (descanso)
			if jaCaido then logc("CONTROLE", L2, string.format("continua caido de lado %s (nova queda so prolonga)", ladoQ))
			else
				-- 29/11: duracao do tombo pelos dados do clipe (no servidor a faixa recem-carregada pode ter Length 0). Controle
				-- curto (2a queda PvP 0,75 s < tombo 1,1 s): SO o tombo acelera para assentar e ficar caido um instante antes do
				-- levantar; a duracao do controle (dur) nao muda.
				local okQ, clQ = pcall(LA.clipe, QL.clipeQueda .. ladoQ)
				local lenQ = (okQ and clQ and clQ.quadros) and ((clQ.quadros - 1) / clQ.fps) or 1.1
				local tTombo = lenQ
				if dur < lenQ + QL.caidoMinVisivel then tTombo = math.max(QL.tomboMin, dur - QL.caidoMinVisivel) end
				alvo:SetAttribute("CaidoLado", ladoQ)
				L2.C.pararTudo(0.1); L2.C.acao(QL.clipeQueda .. ladoQ, 0.08, lenQ / tTombo)
				L2.poseServidor = {clipe = QL.clipeCaido .. ladoQ, t = 0}   -- 29/11: geometria do caido de lado no servidor (posOsso)
				logc("CONTROLE", L2, string.format("tomba de lado %s (%s)%s", ladoQ, porqueQ, tTombo < lenQ and string.format("; tombo em %.2f s (controle %.2f s)", tTombo, dur) or ""))
				-- 29/11: a troca para o laco caido tem contador PROPRIO do tombo; o prolongamento (nova queda com o lobo ja caido,
				-- prolongarQueda) troca so o quedaId do levantar e nao cancela mais esta troca (antes o lobo voltava em pe ~1,6 s)
				L2.tomboId = (L2.tomboId or 0) + 1; local tid = L2.tomboId
				task.delay(math.max(0.2, tTombo - 0.12), function()
					if L2.estado == "Caido" and L2.tomboId == tid then L2.C.base(QL.clipeCaido .. ladoQ, 0.12) end
				end)
			end
			L2.quedaId = (L2.quedaId or 0) + 1; local id = L2.quedaId
			task.delay(dur, function() K.levantar(L2, id) end)
		else
			task.delay(dur, function() if alvo.Parent and (alvo:GetAttribute("CaidoAte") or 0) <= agoraS() + 0.05 then alvo:SetAttribute("Caido", nil) end end)
		end
	else
		local fr = math.min(fracao or 0, CT.tetoLentidao)
		alvo:SetAttribute("LentidaoControle", fr); alvo:SetAttribute("LentidaoAte", t + dur)
		if efeito == "manca" then alvo:SetAttribute("Mancando", true) end
		if L2 then setMod(L2, "Controle", {vel = -fr}) end
		task.delay(dur, function()
			if not alvo.Parent or (alvo:GetAttribute("LentidaoAte") or 0) > agoraS() + 0.05 then return end
			alvo:SetAttribute("LentidaoControle", nil); alvo:SetAttribute("LentidaoAte", nil); alvo:SetAttribute("Mancando", nil)
			if L2 and L2.mods.Controle then setMod(L2, "Controle", nil) end
		end)
	end
	logc("CONTROLE", L, string.format("%s em %s por %.1f s%s", efeito, alvo.Name, dur, fracao and string.format(" (lentidao %.0f%%)", math.min(fracao, CT.tetoLentidao) * 100) or ""))
	EVENTO:FireAllClients("Controle", alvo, efeito, dur)
end
function K.prolongarQueda(alvo, ate)
	if not (alvo and alvo.Parent) or ate <= (alvo:GetAttribute("CaidoAte") or 0) then return end
	alvo:SetAttribute("Caido", true); alvo:SetAttribute("CaidoAte", ate)
	if K.ultimoStun[alvo] then K.ultimoStun[alvo] = math.max(K.ultimoStun[alvo], ate + 1.6) end
	local L2 = K.lobos[alvo]
	if L2 and L2.estado == "Caido" then
		L2.quedaId = (L2.quedaId or 0) + 1; local id = L2.quedaId
		task.delay(ate - agoraS(), function() K.levantar(L2, id) end)
	elseif not L2 then
		task.delay(ate - agoraS(), function() if alvo.Parent and (alvo:GetAttribute("CaidoAte") or 0) <= agoraS() + 0.05 then alvo:SetAttribute("Caido", nil) end end)
	end
end
function K.levantar(L2, id)
	if not vivo(L2) or L2.estado ~= "Caido" or (id and L2.quedaId ~= id) then return end
	L2.estado = "Levantando"; L2.poseServidor = nil
	local lado = L2.modelo:GetAttribute("CaidoLado") or "E"
	local f = L2.C.acao(CT.queda.lateral.clipeLevantar .. lado, 0.15, CT.queda.levantarVel)   -- r3: levanta pelo lado em que caiu
	logc("CONTROLE", L2, "levanta (queda terminou)")
	-- r3: duracao pelo clipe (quadros/fps); a faixa recem-carregada tem Length 0 e o levantar "terminava" na hora
	local okL, clL = pcall(LA.clipe, CT.queda.lateral.clipeLevantar .. lado)
	local durL = (okL and clL and clL.quadros) and (clL.quadros / clL.fps) or ((f and f.Length > 0) and f.Length or 1.9)
	task.delay(durL / CT.queda.levantarVel, function()
		if L2.estado == "Levantando" and vivo(L2) then
			L2.estado = "Livre"; L2.C.base("Repouso", 0.2)
			L2.modelo:SetAttribute("Caido", nil); L2.modelo:SetAttribute("CaidoAte", nil); L2.modelo:SetAttribute("CaidoLado", nil)
		end
	end)
end
-- desfecho de criatura caida (so via finalizacao valida)
local function desfecho(L, alvo)
	local L2 = K.lobos[alvo]
	if deJogador(alvo) then
		alvo:SetAttribute("RetiradaDeCombate", true); alvo:SetAttribute("Incapacitado", true); alvo:SetAttribute("Caido", nil)
		if L2 and K.incapacitar then K.incapacitar(L2, "finalizado")                     -- 11/12: cai, fica deitado e vai ao refugio
		elseif L2 then L2.estado = "Retirado"; for _, tk in ipairs(L2.tarefas) do pcall(task.cancel, tk) end; L2.tarefas = {} end
		logc("CONTROLE", L, alvo.Name .. ": criatura de jogador RETIRADA da luta (refugio: integracao pendente; sem morte permanente)")
		return "retirada"
	end
	if L2 then
		L2.vida = 0; L2.estado = "Morto"; L2.mods = {}; recalcular(L2)
		for _, tk in ipairs(L2.tarefas) do pcall(task.cancel, tk) end; L2.tarefas = {}
		L2.C.base(CT.queda.lateral.clipeCaido .. (alvo:GetAttribute("CaidoLado") or "E"), 0.2, 0)   -- r3: fica de lado, parado (sem respirar)
	end
	alvo:SetAttribute("Vida", 0); alvo:SetAttribute("Estado", "Morto"); alvo:SetAttribute("Incapacitado", true); alvo:SetAttribute("Caido", nil)
	if L.dono and K.conquista then task.spawn(K.conquista.derrotou, L, alvo) end   -- 18/12: finalizacao tambem conta
	if L2 and L.dono and K.refugio and K.refugio.contarAbate then K.refugio.contarAbate(L.donoUid, "lobo") end   -- 24/12 revisao: finalizado nao contava para as missoes do Refugio nem dava a pele
	logc("CONTROLE", L, alvo.Name .. ": selvagem finalizado (prototipo: sem loot/respawn)")
	return "morte"
end
-- FINALIZACAO anunciada: valida, anuncia (rosnado), confere de novo no contato; qualquer condicao falhando = cancela sem dano
-- 01/12: as condicoes da finalizacao ficam numa funcao so: K.finalizar e a ORDEM DO DONO (K.ordemFinalizar) usam a mesma.
-- fase "ordem" = pedido do dono ANTES da aproximacao: confere tudo (humano, caido no prazo, protecao, PvP <= 35%, linha de
-- visao) menos alcance/cone de mordida, porque o lobo ainda vai ate o flanco.
local function podeFinalizar(L, alvo, fase, encaixe)
	local F = CT.finalizar
		if not vivo(L) then return false, "lobo fora de acao" end
		if not (alvo and alvo.Parent) then return false, "alvo removido" end
		if Players:GetPlayerFromCharacter(alvo) then return false, "humano nao e finalizavel" end
		if not alvo:GetAttribute("Caido") or (alvo:GetAttribute("CaidoAte") or 0) <= agoraS() then return false, "alvo levantou" end
		local pr = protegido(L, alvo); if pr then return false, "alvo protegido (" .. pr .. ")" end
		-- 29/11 (opcao (a) do usuario): em PvP so se finaliza alvo ENFRAQUECIDO. A queda PvP de alvo forte (1,5 s / 0,75 s) nao
		-- da tempo para anuncio + aproximacao + mordida (medido com 2 clientes); a do enfraquecido (+2,5 s x porte, metade em PvP)
		-- da. Recusa logo, sem rosnar e sem prolongar o controle. PvE (lobo selvagem) inalterado: a IA ja so finaliza enfraquecido.
		if (fase == "inicio" or fase == "ordem") and L.dono ~= nil and deJogador(alvo) then
			local vA = (alvo:GetAttribute("Vida") or 0) / math.max(alvo:GetAttribute("VidaMax") or 1, 1)
			if vA > F.vidaAlvoMax then return false, string.format("PvP: so alvo enfraquecido (vida %.0f%% > %.0f%%)", vA * 100, F.vidaAlvoMax * 100) end
		end
		if fase == "ordem" then
			if not linhaDeVisao(L, alvo) then return false, "sem linha de visao" end
			return true
		end
		-- r2: histerese. O inicio exige alcance/cone normais; durante anuncio e bote ha folga (+1 stud, +30 graus), senao o ponto
		-- mais proximo do corpo que esta caindo troca de lado e cancelava no mesmo quadro do anuncio (ensaio 19/11)
		local folgaA, folgaC = 0, 0
		if fase ~= "inicio" then folgaA, folgaC = 1.0, 30 end
		local piv = L.modelo:GetPivot(); local sp, ds = pontoProximo(alvo, piv.Position)
		if ds > F.alcance + folgaA then return false, string.format("fora do alcance (%.1f)", ds) end
		local d = Vector3.new(sp.X - piv.Position.X, 0, sp.Z - piv.Position.Z)
		local semCone = encaixe ~= nil and (fase == "inicio" or fase == "anuncio")   -- r2: com encaixe, o cone vale depois do giro
		if not semCone and d.Magnitude > 0.1 and math.deg(math.acos(math.clamp(d.Unit:Dot(piv.LookVector), -1, 1))) > F.cone / 2 + folgaC then return false, "alvo fora do cone" end
		if not linhaDeVisao(L, alvo) then return false, "sem linha de visao" end
		return true
end
K.podeFinalizar = podeFinalizar
function K.finalizar(L, alvo, motivo, encaixe)
	local F = CT.finalizar
	local function pode(fase) return podeFinalizar(L, alvo, fase, encaixe) end
	if L.estado ~= "Livre" then return false, "ocupado (" .. tostring(L.estado) .. ")" end
	if L.virando then return false, "girando no lugar" end                    -- r3: o giro aplica 90 graus no fim e virava o lobo de costas
	local ok, por = pode("inicio"); if not ok then logc("CONTROLE", L, "finalizacao recusada: " .. por); return false, por end
	L.estado = "Finalizando"; L.finalizando = alvo; anunciar(L, "Finalizacao"); alvo:SetAttribute("FinalizacaoDe", L.modelo.Name)
	L.C.acao(F.clipeAnuncio, 0.1)
	logc("CONTROLE", L, string.format("FINALIZACAO anunciada em %s (%s)", alvo.Name, motivo or "-"))
	EVENTO:FireAllClients("Finalizacao", L.modelo, alvo, F.anuncio)
	tarefa(L, function()
		local function cancelar(p)
			logc("CONTROLE", L, "finalizacao CANCELADA: " .. p .. " (sem dano)")
			L.poseServidor = nil
			if alvo.Parent then alvo:SetAttribute("FinalizacaoDe", nil); alvo:SetAttribute("MordidoPor", nil) end
			L.finalizando = nil
			encerrar(L, "Finalizacao"); if vivo(L) and L.estado == "Finalizando" then L.estado = "Livre"; L.C.base("Repouso", 0.2) end
			K.ultimaFinalizacao = {resultado = "cancelada", motivo = p, lobo = L.modelo.Name, alvo = alvo.Name}
		end
		local t0 = os.clock()
		local pivE0 = L.modelo:GetPivot()
		if encaixe then                                                           -- encaixe so pequeno (nada de deslizar longe)
			local dE = Vector3.new(encaixe.X - pivE0.X, 0, encaixe.Z - pivE0.Z).Magnitude
			local _, yA = pivE0:ToOrientation(); local _, yB = encaixe:ToOrientation()
			local dG = math.abs(math.deg((yB - yA + math.pi) % (2 * math.pi) - math.pi))
			if dE > CT.estilo.ajusteMax or dG > CT.estilo.giroMax then encaixe = nil; logc("CONTROLE", L, string.format("encaixe grande demais (%.1f studs, %.0f graus): sem encaixe", dE, dG))
			else encaixe = CFrame.new(Vector3.new(encaixe.X, pivE0.Y, encaixe.Z)) * CFrame.fromOrientation(0, yB, 0) end
		end
		while os.clock() - t0 < F.anuncio do
			RS.Heartbeat:Wait()
			if L.estado ~= "Finalizando" then return cancelar("lobo interrompido") end
			local ok2, p2 = pode("anuncio"); if not ok2 then return cancelar(p2) end
			if encaixe then                                                       -- r2: assenta ao lado do flanco durante o rosnado
				local u = math.clamp((os.clock() - t0) / F.anuncio, 0, 1)
				L.modelo:PivotTo(pivE0:Lerp(encaixe, 1 - (1 - u) ^ 2))
			end
		end
		-- 20/11 r2 FINALIZACAO DO LOBO: mordida no FLANCO/barriga do caido + sacudidas da PROPRIA cabeca (Hab_MordidaFlanco).
		-- O alvo NAO e puxado nem girado; a boca precisa encostar no tronco no Contato e continuar encostada ate soltar.
		local E = CT.estilo
		local clipeF = alvo:GetAttribute("CaidoLado") and E.clipeLado or E.clipe   -- r3: alvo de lado = boca na barriga lateral
		local cl = LA.clipe(clipeF); local tC, tS = 0.5, 1.85
		for _, mk in ipairs(cl.marcadores) do if mk.nome == "Contato" then tC = mk.t elseif mk.nome == "Solta" then tS = mk.t end end
		local fl = L.C.acao(clipeF, 0.12); L.poseServidor = {clipe = clipeF, inicio = os.clock()}   -- 29/11: boca animada no servidor
		local function soltar() L.poseServidor = nil; if alvo.Parent then alvo:SetAttribute("MordidoPor", nil) end; if fl then pcall(function() fl:Stop(0.25) end) end end
		local t1 = os.clock()
		while os.clock() - t1 < tC do
			RS.Heartbeat:Wait()
			if L.estado ~= "Finalizando" then soltar(); return cancelar("lobo interrompido no bote") end
			local okB, pB = pode("bote"); if not okB then soltar(); return cancelar(pB .. " (no bote)") end
		end
		local d0 = K.distTronco(alvo, boca(L))
		if d0 > E.contato then soltar(); return cancelar(string.format("boca a %.2f da barriga no contato (sem encaixe)", d0)) end
		K.prolongarQueda(alvo, agoraS() + (tS - tC) + 0.8)                      -- segura a queda enquanto morde
		alvo:SetAttribute("MordidoPor", L.modelo.Name)
		EVENTO:FireAllClients("MordidaFlanco", L.modelo, alvo, tS - tC)
		local pivA0 = alvo:GetPivot()
		logc("CONTROLE", L, string.format("FINALIZACAO: mordeu o flanco de %s (boca a %.2f da barriga); sacode a cabeca", alvo.Name, d0))
		local vida0, dmin, dmax = L.vida, d0, d0
		while os.clock() - t1 < tS do
			RS.Heartbeat:Wait()
			if L.estado ~= "Finalizando" then soltar(); return cancelar("lobo interrompido durante a mordida") end
			if L.vida < vida0 - E.cancelaDano then soltar(); return cancelar("lobo ferido: soltou a mordida") end
			local okS, pS = pode("segurar"); if not okS then soltar(); return cancelar(pS .. " (durante a mordida)") end
			local d = K.distTronco(alvo, boca(L)); dmin = math.min(dmin, d); dmax = math.max(dmax, d)
			if d > E.contatoSegurar then soltar(); return cancelar(string.format("perdeu o contato com a barriga (%.2f)", d)) end
		end
		local moveu = (alvo:GetPivot().Position - pivA0.Position).Magnitude
		K.ultimaMordidaFlanco = {dmin = dmin, dmax = dmax, alvoMoveu = moveu}
		logc("CONTROLE", L, string.format("segurou %.1f s: boca->barriga %.2f a %.2f; corpo do alvo moveu %.2f", tS - tC, dmin, dmax, moveu))
		if alvo.Parent then alvo:SetAttribute("MordidoPor", nil) end
		local r = desfecho(L, alvo)
		if alvo.Parent then alvo:SetAttribute("FinalizacaoDe", nil) end
		L.finalizando = nil
		K.ultimaFinalizacao = {resultado = r, lobo = L.modelo.Name, alvo = alvo.Name, estilo = E.nome}
		ate(L, t1, cl.quadros / cl.fps); L.poseServidor = nil
		encerrar(L, "Finalizacao")
		if vivo(L) and L.estado == "Finalizando" then L.estado = "Livre"; L.C.base("Repouso", 0.2) end
	end)
	return true
end
-- limpeza: lobo removido/morto nao deixa estado preso em ninguem
-- limpeza: finalizacao interrompida por fora (lobo derrubado, morto ou removido) nao deixa atributo preso no alvo
function K.limparFinalizacao(L, motivo)
	local a = L.finalizando; if not a then return end
	L.poseServidor = nil
	L.finalizando = nil
	if a.Parent then a:SetAttribute("FinalizacaoDe", nil); a:SetAttribute("MordidoPor", nil) end
	if L.modelo.Parent then encerrar(L, "Finalizacao") end
	logc("CONTROLE", L, "finalizacao CANCELADA: " .. motivo .. " (sem dano)")
	K.ultimaFinalizacao = {resultado = "cancelada", motivo = motivo, lobo = L.modelo.Name, alvo = a.Name}
end
function K.limparControle(m)
	K.ultimoStun[m] = nil; K.drCtrl[m] = nil
end


-- ------------------------------------------------------------------ REACAO DO ALVO AO ACERTO r1 (28/11, aprovada no Blender)
-- So VISUAL: depois de Mordida/Garra com dano APLICADO > 0, o lobo atingido toca ReacaoFrente/E/D (clipes parciais: cabeca,
-- pescoco, orelhas, juba e cauda) numa faixa PROPRIA, sem C.acao: nao para o golpe nem a marcha dele, nao mexe em estado,
-- velocidade, dano ou controle. Direcao pela posicao do CORPO do atacante (pivo) no contato em relacao ao corpo do alvo
-- (frente = ate 45 graus da direcao da cabeca; senao o lado). A boca nao serve: no contato ela pode passar do meio do alvo. Queda, morte e finalizacao tem prioridade (sem reacao).
-- O cavaleiro do alvo balanca no cliente pelo atributo ReacaoGolpe ("<dir>|<hora do servidor>").
local REACAO_FRENTE_GRAUS = 45
local function reagir(L, alvo, origem, tipo, aplicado)
	local A = K.lobos[alvo]
	if not A or not vivo(A) then return end
	if A.estado == "Caido" or A.estado == "Finalizando" or A.finalizando or alvo:GetAttribute("Caido") or alvo:GetAttribute("Estado") == "Morto" then
		logc("REACAO", A, string.format("sem reacao (%s; estado %s)", alvo:GetAttribute("Caido") and "caido" or "ocupado", tostring(A.estado))); return
	end
	local cab, oe, od = ossoDe(alvo, "Cabeca"), ossoDe(alvo, "OrelhaE"), ossoDe(alvo, "OrelhaD")
	local piv = alvo:GetPivot().Position
	local plano = Vector3.new(1, 0, 1)
	local fwd = cab and ((cab.WorldPosition - piv) * plano) or (alvo:GetPivot().LookVector * plano)
	local esq = (oe and od) and ((oe.WorldPosition - od.WorldPosition) * plano) or (-alvo:GetPivot().RightVector * plano)
	local rel = (origem - piv) * plano
	if fwd.Magnitude < 1e-3 or esq.Magnitude < 1e-3 or rel.Magnitude < 1e-3 then return end
	fwd, esq = fwd.Unit, esq.Unit
	local ang = math.deg(math.atan2(rel:Dot(esq), rel:Dot(fwd)))      -- 0 = frente; + = lado E (esquerdo do alvo)
	local dir = (math.abs(ang) <= REACAO_FRENTE_GRAUS) and "Frente" or (ang > 0 and "E" or "D")
	local f = A.C.faixa("Reacao" .. dir)
	if A.reacaoFaixa and A.reacaoFaixa ~= f and A.reacaoFaixa.IsPlaying then A.reacaoFaixa:Stop(0.06) end
	if f.IsPlaying then f:Stop(0) end
	f:Play(0.04, 1, 1)
	A.reacaoFaixa = f; A.reacaoN = (A.reacaoN or 0) + 1
	local n = A.reacaoN
	task.delay(math.max(0.05, (f.Length > 0 and f.Length or 0.467) - 0.12), function()     -- sai suave (sem estalo ao fim)
		if A.reacaoN == n and f.IsPlaying then f:Stop(0.12) end
	end)
	local agora = workspace:GetServerTimeNow()
	alvo:SetAttribute("ReacaoGolpe", string.format("%s|%.3f", dir, agora))
	logc("REACAO", A, string.format("%s <- %s de %s: Reacao%s (angulo %.0f, aplicado %.1f, hora %.2f)", alvo.Name, tipo, L.modelo.Name, dir, ang, aplicado, agora % 1000))
end
K.reagir = reagir

-- ------------------------------------------------------------------ basicos (fora dos slots)
local GIRO_MIRA_MAX, GIRO_MIRA_T = 45, 0.15   -- 07/12 r3 (lote mira circular, decisao do usuario) [PROVISORIO]
local O_GIRO = CFrame.new(0, 0, -2.196)        -- = O_IA: gira em volta do meio do corpo (mesmo ponto das curvas)
-- 24/12 revisao (regra 19): golpe decidido pela IA na defesa do dono pegava QUALQUER corpo mais perto da boca; com o PvP ligado podia
-- morder um jogador (ou o animal dele) que so estava ao lado e comecar uma briga. Golpe pedido pelo jogador: como antes.
local function inocente(L, a)
	if not (L.golpeIA and L.dono and L.ia and L.ia.defesa) then return false end
	if not Players:GetPlayerFromCharacter(a) and not deJogador(a) then return false end
	local ini = L.inimigos or {}
	if ini[a] then return false end
	for b in pairs(ini) do if montariaDe(b) == a then return false end end         -- o animal em que o inimigo esta montado
	return true
end
local function basico(L, nome, alvoMira)
	local c = CFG.Basico[nome]
	local ok, por = podeUsar(L, nome, c); if not ok then return false, por end
	-- r3: pedido do JOGADOR com alvo travado -> o lobo vira ate 45 graus para o centro do alvo em 0,15 s antes do contato.
	-- O alvo so orienta: o servidor confere que e um alvo valido; o acerto continua sendo o contato real da boca/pata
	-- (alcance, prioridade de corpo, protecoes e dano inalterados). Sem alvo (ou IA) = golpe a frente, como antes.
	local giro = 0
	if typeof(alvoMira) == "Instance" and alvoMira:IsA("Model") and alvoMira:IsDescendantOf(workspace) and alvoMira ~= L.modelo and alvoValido(alvoMira) then
		local piv = L.modelo:GetPivot(); local cA = centro(alvoMira)
		local d = cA and Vector3.new(cA.X - piv.Position.X, 0, cA.Z - piv.Position.Z)
		if d and d.Magnitude > 0.5 then
			local fr = Vector3.new(piv.LookVector.X, 0, piv.LookVector.Z).Unit
			local ang = math.atan2(fr:Cross(d.Unit).Y, fr:Dot(d.Unit))
			giro = math.clamp(ang, -math.rad(GIRO_MIRA_MAX), math.rad(GIRO_MIRA_MAX))
			logc("HABILIDADE", L, string.format("%s virando para %s: %.0f graus (pedido %.0f)", nome, alvoMira.Name, math.deg(giro), math.deg(ang)))
		end
	end
	-- r7 (18/11, pedido do usuario: atacar ANDANDO para haver PvP de verdade): em movimento o basico NAO para o lobo.
	-- Usa o clipe PARCIAL (cabeca/pescoco; Garra + pata dianteira D) por cima da marcha e o estado continua "Livre"
	-- (o seguir/IA seguem andando); L.basicoAte impede outra habilidade ate o fim do golpe. Parado = clipe inteiro, como antes.
	local andando = (L.nadando or (L.seguindo and not L.parado and not L.virando) or (L.ia and L.ia.andando)) and true or false   -- r7b: so em movimento real
	gastar(L, nome, c); anunciar(L, nome)
	local clip = andando and (c.clipe .. "_Andando") or c.clipe
	local cl = LA.clipe(clip); local tC
	for _, mk in ipairs(cl.marcadores) do if mk.nome == c.marcador then tC = mk.t end end
	if andando then L.basicoAte = os.clock() + cl.quadros / cl.fps else L.estado = nome end
	L.C.acao(clip, 0.08)
	logc("HABILIDADE", L, nome .. (andando and " ANDANDO (clipe parcial, marcha continua)" or " parado"))
	tarefa(L, function()
		local t0 = os.clock()
		if math.abs(giro) > 0.01 then                                    -- r3: virada curta, distribuida por quadro (sem salto)
			local feito, amostras, tv = 0, {}, os.clock()
			while vivo(L) and feito < 1 do
				local dt = RS.Heartbeat:Wait()
				local passo = math.min(1 - feito, dt / GIRO_MIRA_T); feito += passo
				L.modelo:PivotTo(L.modelo:GetPivot() * O_GIRO * CFrame.Angles(0, giro * passo, 0) * O_GIRO:Inverse())
				table.insert(amostras, string.format("%.3f:%.1f", os.clock() - tv, math.deg(giro * feito)))   -- r4: prova da virada por quadro
			end
			logc("HABILIDADE", L, string.format("%s virada aplicada %.1f graus em %.3f s, %d quadros do servidor [%s]", nome, math.deg(giro * feito), os.clock() - tv, #amostras, table.concat(amostras, " ")))
		end
		if not ate(L, t0, tC or 0.5) then return end
		-- 20/11: acerta so com CONTATO real: boca (Mordida) ou patas dianteiras (Garra) ate HB.contato da superficie do corpo
		local pontos = pontosGolpe(L, nome)
		local lim = (nome == "Garra") and HB.contatoGarra or HB.contatoMordida + math.max(0, (L.esc or 1) - 1) * 5   -- 20/12: boca do Anciao fica mais alta
		local melhor, md = nil, math.huge
		for _, a in ipairs(candidatos(L, c.alcance + 25)) do            -- r8
			if alvoPermitido(L, a) and not inocente(L, a) then
				local presa = K.cuidado and K.cuidado.presas[a]                  -- 20/12: cervo/javali sao baixos: o lobo abaixa a cabeca/pata
				local dc = contato(a, presa and K.cuidado.abaixar(pontos) or pontos) - (presa and CFG.Cuidado.caca.folga or 0)
				local naCaca = not L.dono and K.IA2 and K.IA2.ehPresa(a)         -- 11/12: lobo selvagem cacando: a presa correndo e alcancada com folga
				if dc <= lim + (naCaca and CFG.Alcateia.tolPresa or 0) and dc < md and ((dc <= lim * 0.5 and not L.dono) or linhaDeVisao(L, a, naCaca and lobosModelos())) then melhor, md = a, dc end   -- 23/12 r2 (so lobo SELVAGEM; Codex): boca/pata ENCOSTADA acerta sem a linha peito->meio (um tronco ao lado tapava e a mordida encostada dava "sem alvo")
			end
		end
		if melhor then melhor, md = montariaPrioritaria(L, melhor, md, pontos, lim) end   -- 03/12 lote PvP montado
		if melhor then
			local ap = causarDano(L, melhor, c.dano, nome); logc("HITBOX", L, string.format("%s contato %.2f (limite %.1f)", nome, md, lim))
			if ap and ap > 0 then                                        -- 28/11: reacao visual so com dano aplicado (queda tem prioridade)
				pcall(reagir, L, melhor, L.modelo:GetPivot().Position, nome, ap)   -- origem = corpo do atacante (a boca pode passar do meio do alvo)
			end
		else
			local mais, dm = nil, math.huge
			for _, a in ipairs(candidatos(L, 12)) do if alvoPermitido(L, a) then local dc = contato(a, pontos); if dc < dm then mais, dm = a, dc end end end
			logc("HABILIDADE", L, nome .. " sem alvo" .. (mais and string.format(" (%s a %.2f do %s; limite %.1f)", mais.Name, dm, nome == "Garra" and "golpe da pata" or "focinho", lim) or ""))
		end
		ate(L, t0, cl.quadros / cl.fps); encerrar(L, nome); if vivo(L) and not andando then L.estado = "Livre" end
	end)
	return true
end

-- ------------------------------------------------------------------ ATIVA 1: Salto Predatorio
local SP = CFG.SaltoPredatorio
-- v6.2: dados = Model (alvo travado / sob o mouse) OU Vector3 (ponto do mouse/camera no chao). Sem alvo: salto de mobilidade
-- (sem dano, energia 12). Planeio de 0,6 s no apice (o clipe congela no apice). Encadeavel: em ate 2 s apos pousar, o 2o
-- salto ignora a recarga e custa metade da energia (uma vez por cadeia).
-- 17/11: pouso no CHAO REAL (antes o lobo pousava na altura de partida: flutuava em declive e entrava em degrau).
-- Chao = raycast para baixo (respeita CanCollide; ignora lobos, alvos e jogadores). Desnivel ate SP.desnivelMax [PROPOSTA].
-- Sem alvo: se o ponto pedido nao tem chao valido (borda/buraco/parede alta), o pouso recua de 2 em 2 studs ate achar
-- (nunca alem do pedido nem do alcance). Com alvo: desnivel maior que o limite = recusado sem gastar energia.
local function filtroChao(L)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.RespectCanCollide = true
	local lista = {}
	local pa = alvosPasta(); if pa then table.insert(lista, pa) end
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(lista, pl.Character) end end
	for _, x in pairs(K.lobos) do table.insert(lista, x.modelo) end
	if not K.lobos[L.modelo] then table.insert(lista, L.modelo) end
	local ia = L.ia; if ia and ia.alvo and ia.alvo.Parent then table.insert(lista, ia.alvo) end   -- 23/12: o corpo do alvo (urso etc.) nao e chao (antes: "passo recusado: degrau 27")
	p.FilterDescendantsInstances = lista; p.IgnoreWater = true; return p      -- 10/12: o chao e o FUNDO (antes a superficie da agua)
end
-- 10/12 lote "Lobo na agua": o chao do lobo e o fundo; onde a agua passa do calado, o corpo flutua (superficie - calado). A
-- passagem raso -> fundo e continua (as duas alturas coincidem no calado), por isso entrar e sair nao da tranco.
do
	local ag = {}; K.agua = ag
	local N = CFG.Nado
	local rpA = RaycastParams.new(); rpA.FilterType = Enum.RaycastFilterType.Include; rpA.FilterDescendantsInstances = {workspace.Terrain}; rpA.IgnoreWater = false
	local rpF = RaycastParams.new(); rpF.FilterType = Enum.RaycastFilterType.Include; rpF.FilterDescendantsInstances = {workspace.Terrain}; rpF.IgnoreWater = true
	function ag.superficie(pos)                                                -- altura da agua no ponto (nil = sem agua)
		local h = N.ligado and workspace:Raycast(Vector3.new(pos.X, pos.Y + 14, pos.Z), Vector3.new(0, -134, 0), rpA)
		return h and h.Material == Enum.Material.Water and h.Position.Y or nil
	end
	function ag.ajusta(pos, y, L)                                              -- chao real -> altura em que o lobo fica
		local s = ag.superficie(pos)
		if s then s -= N.calado * (L and L.esc or 1); if not y or y < s then return s end end
		return y
	end
	function ag.funda(L, pos)                                                  -- true = ali o lobo teria de nadar
		local s = ag.superficie(pos); if not s then return false end
		local h = workspace:Raycast(Vector3.new(pos.X, pos.Y + 14, pos.Z), Vector3.new(0, -134, 0), rpF)
		return not (h and s - h.Position.Y <= N.calado * (L.esc or 1) + 0.05)
	end
	function ag.beira(L, pos, novo, fr)                                        -- montado: true = este passo entra na funda (de dentro, so anda para a margem)
		if ag.funda(L, pos) then
			if not ag.funda(L, novo + fr * 8) then return false end
			for i = 0, 7 do local a = i * math.pi / 4; if not ag.funda(L, pos + Vector3.new(math.cos(a), 0, math.sin(a)) * 8) then return true end end
			return false                                                       -- longe de toda margem (acidente): deixa nadar ate sair
		end
		return ag.funda(L, novo) or ag.funda(L, novo + fr * 4)
	end
	local PARADO = {Repouso = true, RepousoVivo = true, Farejar = true, Sentado = true, Deitado = true, Descanso = true, DormirEnrolado = true, Observar = true}
	local NAOTOCA = {Rosnar = true, Alerta = true, Sacudir = true, SacudirAgua = true, Observar = true, Farejar = true, Bocejar = true, Espreguicar = true, Uivo = true, Cavar = true, Sentar = true, LevantarSentado = true, Saudacao = true, Ganido = true, LatidoAviso = true, ConviteBrincar = true, PulinhoBrincar = true, PerseguirRabo = true, RolarBarriga = true}
	function ag.prepararC(L)                                                   -- nadando, a locomocao pedida vira Nadar/Boiar
		local C = L.C; local base0, acao0 = C.base, C.acao
		function C.base(nome, fade, vel)
			L.basePedida = {nome, vel}
			if L.nadando then
				local n = PARADO[nome] and "Boiar" or "Nadar"
				if C.baseNome == n then return C.faixa(n) end
				return base0(n, fade or 0.3, 1)
			end
			return base0(nome, fade, vel)
		end
		function C.acao(nome, fade, vel)
			if L.nadando and NAOTOCA[nome] then return C.faixa(nome) end            -- gesto de pe nao toca dentro da agua
			return acao0(nome, fade, vel)
		end
	end
	local function trocar(L, nada)
		L.nadando = nada or nil; L.modelo:SetAttribute("Nadando", nada or nil)
		if nada then
			L.nadouEm = os.clock(); L.modelo:SetAttribute("Molhado", true)
			for _, n in ipairs({"AndarCurvaE", "AndarCurvaD"}) do local f = L.C.faixas[n]; if f and f.IsPlaying then f:Stop(0.25) end end
			L.pc = 0
			if L.C.acaoNome and NAOTOCA[L.C.acaoNome] and L.C.faixas[L.C.acaoNome].IsPlaying then L.C.faixas[L.C.acaoNome]:Stop(0.25) end
		else L.nadouPor = os.clock() - (L.nadouEm or os.clock()) end
		L.ritmoApl = nil
		local b = L.basePedida; if b then L.C.base(b[1], 0.6, b[2]) end
		logc("AGUA", L, nada and "nadando" or "pisou no fundo")
	end
	function ag.passo(L, t)                                                    -- 10x por segundo: nada / pisa / sacode
		local m = L.modelo; local piv = m:GetPivot(); local esc = L.esc or 1; local cal = N.calado * esc   -- 20/12: calado do tamanho da idade
		local meio = piv.Position + Vector3.new(piv.LookVector.X, 0, piv.LookVector.Z) * 2.2 * esc
		local s = ag.superficie(meio)
		if not s and not L.nadando and not L.molhado then return end
		local fundo = s and s - cal
		local h = s and workspace:Raycast(Vector3.new(meio.X, piv.Position.Y + 14, meio.Z), Vector3.new(0, -134, 0), rpF)
		local prof = s and (h and s - h.Position.Y or 99) or 0
		-- no ar (salto por cima da agua) nao nada; folga de 0,4 para nao alternar na beira
		local nada = s ~= nil and piv.Position.Y <= fundo + (L.offPiv or 0) + N.margemSai * esc and prof > cal + (L.nadando and -0.4 or 0.1) * esc
			and (not L.montada or ag.funda(L, piv.Position))                   -- montado na beira: so o focinho passa da linha, segue em pe
		if nada ~= (L.nadando == true) then trocar(L, nada); if nada then L.molhado = true end end
		if L.montada then L.molhado = nil; m:SetAttribute("Molhado", nil) end
		if L.molhado then
			if not L.molhPos or (piv.Position - L.molhPos).Magnitude > 0.15 then L.molhPos = piv.Position; L.paradoEm = t end
		else L.molhPos = nil; L.paradoEm = nil end
		if L.molhado and not nada and prof < 0.4 and L.estado == "Livre" and not L.virando and not L.dashando
			and not ag.superficie(piv.Position + piv.LookVector * 5.3 * esc)
			-- as patas de tras tambem fora da agua; parado na beira por 2,5 s, sacode assim mesmo
			and (not ag.superficie(piv.Position - piv.LookVector * 1) or t - (L.paradoEm or t) > 2.5) then
			L.molhado = nil
			local calmo = not (L.atacadoPor and t < L.atacadoPor.ate) and not (L.basicoAte and t < L.basicoAte) and not (L.ia and L.ia.plano and L.ia.plano ~= "Calmo")
				and workspace:GetServerTimeNow() - (m:GetAttribute("UltimoCombate") or -99) > 4
			if calmo and (L.nadouPor or 0) >= N.sacodeApos then
				L.sacodeAte = t + N.sacodeDur; L.segV = nil; L.segMarcha = nil; L.seguindo = false; L.ritmoApl = nil
				K.pararCurvas(L, 0.25); L.C.base("Repouso", 0.3); L.C.acao("SacudirAgua", 0.2); logc("AGUA", L, "saiu da agua e sacudiu o pelo")
				task.delay(N.sacodeDur, function() if m.Parent then m:SetAttribute("Molhado", nil) end end)
			else m:SetAttribute("Molhado", nil) end
		end
	end
	local prox = 0
	RS.Heartbeat:Connect(function()
		local t = os.clock(); if t < prox then return end; prox = t + 0.1
		for _, L in pairs(K.lobos) do if vivo(L) then ag.passo(L, t) end end
	end)
end
local function chaoY(L, pos)
	local fp = filtroChao(L)
	local h = workspace:Raycast(Vector3.new(pos.X, pos.Y + 30, pos.Z), Vector3.new(0, -120, 0), fp)
	-- 23/12 r2: parte solida bem ACIMA do lobo (colisor de tronco/galho em que o golpe o empurrou) nao e chao: mede de novo por baixo dela
	-- (antes o lobo encostado no Carvalho lia o topo do colisor, 19 acima, e ficava parado: "passo recusado: degrau 19.6")
	if h and h.Position.Y > pos.Y + 6 and not h.Instance:IsA("Terrain") then
		local h2 = workspace:Raycast(Vector3.new(pos.X, pos.Y + 2, pos.Z), Vector3.new(0, -60, 0), fp)
		if h2 then h = h2 end
	end
	return K.agua.ajusta(pos, h and h.Position.Y or nil, L)
end
K.chaoY = chaoY
-- pouso FIRME (medido no Studio 17/11: patas de tras ~0,5 e da frente ~5,3 studs a frente do pivo): chao sob as patas de
-- tras e da frente, sem degrau no meio; declive ate PATA_DESNIVEL entre elas (~26 graus) vira inclinacao do corpo no pouso.
local PATA_TRAS, PATA_FRENTE, PATA_DESNIVEL = 0.5, 5.3, 2.6
local function chaoFirme(L, p, dir, offPiv, yRef)
	local yT = chaoY(L, p + dir * PATA_TRAS); local yF = chaoY(L, p + dir * PATA_FRENTE)
	if not yT or not yF or math.abs(yF - yT) > PATA_DESNIVEL then return nil end
	local yM = chaoY(L, p + dir * ((PATA_TRAS + PATA_FRENTE) / 2))
	if not yM or math.abs(yM - (yT + yF) / 2) > 1.0 then return nil end          -- degrau/buraco entre as patas
	if math.abs(yT + offPiv - yRef) > SP.desnivelMax then return nil end
	return yT, math.atan2(yF - yT, PATA_FRENTE - PATA_TRAS)
end
-- 24/12 revisao: derrubado ou sem vida no meio do Salto, a tarefa do voo era cortada e o corpo ficava parado no ar; agora cai ate o chao
function K.cairDoSalto(L)
	local ns = L.noSalto; if not ns then return end
	L.noSalto = nil
	local de = L.modelo:GetPivot(); local y = chaoY(L, de.Position); if not y then return end
	local alt = de.Position.Y - (y + ns.off); if alt < 0.2 then return end
	task.spawn(function()
		local t0, d, feito = os.clock(), math.clamp(math.sqrt(alt / 40) * 1.2, 0.12, 0.6), 0
		while L.modelo.Parent and feito < 1 do
			local u = math.clamp((os.clock() - t0) / d, 0, 1); u *= u
			L.modelo:PivotTo(L.modelo:GetPivot() - Vector3.new(0, alt * (u - feito), 0)); feito = u
			if u < 1 then RS.Heartbeat:Wait() end
		end
	end)
end
local function salto(L, dados)
	if typeof(dados) == "Instance" and alvoValido(dados) then
		local pr = protegido(L, dados)
		if pr then logc("PROTECAO", L, "salto recusado: " .. dados.Name .. " (" .. pr .. ")"); return false, "alvo protegido (" .. pr .. ")" end
	end
	local alvo = (typeof(dados) == "Instance" and alvoValido(dados)) and dados or nil
	local ponto = (not alvo and typeof(dados) == "Vector3") and dados or nil
	if not alvo and not ponto then return false, "alvo invalido" end
	local cadeia = L.saltoCadeiaAte and os.clock() < L.saltoCadeiaAte
	local custo = (alvo and SP.energia or SP.energiaSemAlvo) * (cadeia and SP.cadeiaFatorEnergia or 1)
	if not vivo(L) then return false, "lobo inativo" end
	if K.idade and not K.idade.pode(L, "SaltoPredatorio") then return false, "o lobo ainda é novo para isso" end   -- 20/12
	if L.estado ~= "Livre" then return false, "ocupado (" .. L.estado .. ")" end
	if L.basicoAte and os.clock() < L.basicoAte then return false, "ocupado (golpe andando)" end   -- r7
	if L.dashando then return false, "esquivando" end                                                 -- 19/11
	if not cadeia then
		local r = L.recargas.SaltoPredatorio; if r and os.clock() < r then return false, string.format("recarga %.1fs", r - os.clock()) end
	end
	if L.energia < custo then return false, "energia" end
	local p0 = L.modelo:GetPivot()
	local c = alvo and (pontoProximo(alvo, p0.Position)) or ponto          -- r5: com alvo mira o ponto mais proximo do corpo
	local d = Vector3.new(c.X - p0.Position.X, 0, c.Z - p0.Position.Z)
	if d.Magnitude < 0.5 then return false, "direcao invalida" end
	local dist = d.Magnitude
	if alvo then
		if dist < SP.alcanceMin or dist > SP.alcanceMax then return false, string.format("fora de alcance (%.1f)", dist) end
		if not linhaDeVisao(L, alvo) then return false, "sem linha de visao" end
	else
		dist = math.clamp(dist, SP.alcanceMin, SP.alcanceMax)                    -- sem alvo: o servidor limita a distancia
	end
	local dir = d.Unit
	local y0 = chaoY(L, p0.Position)
	local offPiv = y0 and (p0.Position.Y - y0) or 0                              -- altura do pivo acima do chao (mantida no pouso)
	local destino, recuo, inclin
	local anteci = Vector3.zero
	if alvo then
		-- 17/11: alvo em movimento - mira onde ele estara no pouso (velocidade medida x tempo ate o pouso), limitado a
		-- SP.anteciparMax e SEM passar do alcance maximo (o alcance nao aumenta)
		anteci = velAlvo(alvo) * (SP.decolagem + SP.voo + SP.planeio)
		if anteci.Magnitude > SP.anteciparMax then anteci = anteci.Unit * SP.anteciparMax end
		local cp = Vector3.new(c.X, p0.Position.Y, c.Z) + anteci
		local dp = Vector3.new(cp.X - p0.Position.X, 0, cp.Z - p0.Position.Z)
		if dp.Magnitude > SP.alcanceMax then cp = p0.Position + dp.Unit * SP.alcanceMax; dp = Vector3.new(cp.X - p0.Position.X, 0, cp.Z - p0.Position.Z) end
		if dp.Magnitude >= SP.alcanceMin then dir = dp.Unit; c = cp else anteci = Vector3.zero end
		local dh = Vector3.new(c.X, p0.Position.Y, c.Z) - dir * SP.folgaPouso       -- r5: pousa diante da SUPERFICIE (focinho encostado)
		local yd = chaoY(L, dh)
		if not yd then return false, "sem chao diante do alvo" end
		if math.abs(yd + offPiv - p0.Position.Y) > SP.desnivelMax then return false, string.format("desnivel %.1f", yd + offPiv - p0.Position.Y) end
		local yF, ang = chaoFirme(L, dh, dir, offPiv, p0.Position.Y)
		if not yF then return false, "sem apoio firme diante do alvo" end
		if L.montada and (K.agua.funda(L, dh) or K.agua.funda(L, dh + dir * 5)) then return false, "agua funda" end
		destino = Vector3.new(dh.X, yF + offPiv, dh.Z); inclin = ang
	else
		local dd = dist
		while dd >= SP.alcanceMin do
			local pp = p0.Position + dir * dd
			local yd, ang = chaoFirme(L, pp, dir, offPiv, p0.Position.Y)
			if yd and L.montada and (K.agua.funda(L, pp) or K.agua.funda(L, pp + dir * 5)) then yd = nil end       -- 10/12: montado nao salta para a agua funda
			if yd then destino = Vector3.new(pp.X, yd + offPiv, pp.Z); inclin = ang; break end
			dd -= 2
		end
		if not destino then return false, "sem chao valido no trajeto" end
		recuo = dist - dd
	end
	L.energia -= custo
	if cadeia then L.saltoCadeiaAte = nil else L.recargas.SaltoPredatorio = os.clock() + SP.recarga end
	L.modelo:SetAttribute("Recarga_SaltoPredatorio", L.recargas.SaltoPredatorio)
	L.estado = "SaltoPredatorio"; if alvo then anunciar(L, "SaltoPredatorio") end
	if alvo then marcar(L, alvo) end
	L.modelo:PivotTo(CFrame.lookAt(p0.Position, p0.Position + dir))
	local faixa = L.C.acao(SP.clipe, 0.06)
	local vooTotal = SP.voo + SP.planeio
	EVENTO:FireAllClients("Salto", L.modelo, p0.Position, destino, vooTotal,
		{cadeia = cadeia or false, alvo = alvo ~= nil, decolagem = SP.decolagem, voo = SP.voo, planeio = SP.planeio, apice = SP.apiceClipe})
	local distH = (Vector3.new(destino.X, 0, destino.Z) - Vector3.new(p0.Position.X, 0, p0.Position.Z)).Magnitude
	logc("HABILIDADE", L, string.format("salto %s%s dist %.1f desnivel %.1f%s%s custo %.0f energia %.0f",
		alvo and ("com alvo " .. alvo.Name) or "sem alvo", cadeia and " (encadeado)" or "", distH, destino.Y - p0.Position.Y,
		(recuo and recuo > 0) and string.format(" (recuou %.0f da borda)", recuo) or "",
		anteci.Magnitude > 0.3 and string.format(" (antecipou %.1f)", anteci.Magnitude) or "", custo, L.energia))
	L.noSalto = {off = offPiv}
	tarefa(L, function()
		local t0 = os.clock()
		if not ate(L, t0, SP.decolagem) then return end
		local ini = L.modelo:GetPivot().Position
		local alt = SP.alturaArco * distH; local prev = ini; local parou = nil; local hMax = 0
		local fp = filtro(L, alvo and {alvo} or nil)
		local congelado, soltou = false, false
		while vivo(L) do
			local tv = os.clock() - t0 - SP.decolagem
			local u = math.clamp(tv / vooTotal, 0, 1)
			-- planeio: o clipe para no apice enquanto o lobo plana; a altura segue um arco achatado no meio
			if not congelado and os.clock() - t0 >= SP.apiceClipe then faixa:AdjustSpeed(0); congelado = true end
			if congelado and not soltou and tv >= SP.voo / 2 + SP.planeio then faixa:AdjustSpeed(1); soltou = true end
			local h = math.min(1, 4 * u * (1 - u) * 1.35)                        -- topo plano (~40% do voo perto do apice)
			local pos = ini:Lerp(destino, u) + Vector3.new(0, alt * h, 0)
			hMax = math.max(hMax, pos.Y - ini.Y)
			local hit = workspace:Raycast(prev + Vector3.new(0, 3, 0), pos - prev, fp)   -- trajeto bloqueado: para ali e cai
			if hit then
				parou = hit.Position - (pos - prev).Unit * 2.5
				local yc = chaoY(L, parou) or (p0.Position.Y - offPiv)
				local de, para = Vector3.new(parou.X, prev.Y, parou.Z), Vector3.new(parou.X, yc + offPiv, parou.Z)
				logc("HABILIDADE", L, "salto interrompido por obstaculo: " .. hit.Instance.Name)
				local tq = os.clock(); local dq = math.clamp(math.sqrt(math.max(de.Y - para.Y, 0) / 40) * 1.2, 0.12, 0.45)   -- cai ate o chao (sem teleporte)
				while vivo(L) do
					local q = math.clamp((os.clock() - tq) / dq, 0, 1)
					local pq = de:Lerp(para, q * q)
					L.modelo:PivotTo(CFrame.lookAt(pq, pq + dir)); if q >= 1 then break end
					RS.Heartbeat:Wait()
				end
				break
			end
			L.modelo:PivotTo(CFrame.lookAt(pos, pos + dir)); prev = pos
			if u >= 1 then break end
			RS.Heartbeat:Wait()
		end
		if not vivo(L) then return end
		L.noSalto = nil
		if congelado and not soltou then faixa:AdjustSpeed(1) end
		local fim = L.modelo:GetPivot().Position
		if not parou then L.modelo:PivotTo(CFrame.lookAt(destino, destino + dir) * CFrame.Angles(inclin or 0, 0, 0)); fim = destino end   -- acompanha o declive
		local acertou, dano = false, 0
		-- 20/11: acerto so com CONTATO da boca/patas no corpo do alvo ao pousar (antes: 8,5 studs da anca ate a caixa)
		local pts = patas(L); table.insert(pts, boca(L))
		local dAlvo = alvo and alvoValido(alvo) and contato(alvo, pts) or nil
		if alvo and not parou and dAlvo and dAlvo <= HB.contatoSalto then
			dano = causarDano(L, alvo, CFG.Basico.Mordida.dano * SP.multDano, "SaltoPredatorio"); acertou = true
		elseif alvo then logc("HABILIDADE", L, "salto sem acerto" .. (parou and " (obstaculo)" or string.format(" (boca/patas a %.2f do corpo; limite %.1f)", dAlvo or -1, HB.contatoSalto)))
		else logc("HABILIDADE", L, "salto de mobilidade pousou" .. (parou and " (obstaculo)" or "")) end
		EVENTO:FireAllClients("SaltoPouso", L.modelo, {acertou = acertou, parou = parou ~= nil, cadeia = cadeia or false, pos = fim})
		K.ultimoSalto = {dist = (Vector3.new(fim.X, 0, fim.Z) - Vector3.new(p0.Position.X, 0, p0.Position.Z)).Magnitude, alvo = alvo ~= nil,
			cadeia = cadeia, custo = custo, tempoVoo = os.clock() - t0 - SP.decolagem, apice = hMax, desnivel = fim.Y - p0.Position.Y,
			parou = parou ~= nil, acertou = acertou, dano = dano, dAlvo = dAlvo, recuo = recuo, energia = L.energia, pouso = fim,
			planejado = destino, antecipou = anteci.Magnitude, inclinacao = math.deg(inclin or 0), recarga = L.recargas.SaltoPredatorio and (L.recargas.SaltoPredatorio - os.clock()) or 0}
		ate(L, t0, SP.golpe + SP.planeio + 0.49); encerrar(L, "SaltoPredatorio"); if vivo(L) and L.estado == "SaltoPredatorio" then L.estado = "Livre" end
		if not cadeia and vivo(L) then L.saltoCadeiaAte = os.clock() + SP.cadeiaJanela end   -- abre a janela do 2o salto
	end)
	return true
end

-- ------------------------------------------------------------------ ESQUIVA VISIVEL (19/11) [PROPOSTA]
-- Pedido do usuario: quando uma esquiva REALMENTE ocorre (ativa da IA ou passiva sorteada no dano), o lobo da um pequeno
-- "teleporte" lateral muito rapido; o cliente mostra silhueta residual na saida e faixas verdes de ar no trajeto.
-- O SERVIDOR decide e valida: trajeto (paredes), chao nas patas de tras e da frente (borda/desnivel), corpo de outra
-- criatura no destino, zona segura e territorio (lobo com IA). Prefere o lado para onde o atacante NAO olha (sai do cone).
-- Nenhum lado seguro = reacao curta no lugar (registrada). Sem invulnerabilidade, sem bonus: a passiva mantem o sorteio e o
-- dano atuais (so ganha a reacao); a ativa (IA) sai de fato da linha do golpe. Intervalo minimo evita deslocamento duplo.
local EV = CFG.EsquivaVisual
function K.esquivaDesloc(L, origem, tipo)
	if not vivo(L) then return false, "inativo" end
	if L.nadando then return false, "nadando" end
	if L.deitado then return false, "deitado" end                              -- 10/12
	if L.estado == "Caido" or L.estado == "Levantando" or L.estado == "Finalizando" then return false, "caido/levantando" end
	local agora = os.clock()
	local piv = L.modelo:GetPivot(); local pos = piv.Position
	local fr = Vector3.new(piv.LookVector.X, 0, piv.LookVector.Z).Unit
	local function reagir(motivo)
		logc("ESQUIVA", L, string.format("%s: deslocamento bloqueado (%s) -> reacao no lugar", tipo, motivo))
		EVENTO:FireAllClients("Esquiva", L.modelo, pos, pos, 0, motivo)
		return false, motivo
	end
	if L.dashAte and agora < L.dashAte then return reagir("deslocamento recente") end
	if L.estado ~= "Livre" then return reagir("em habilidade " .. tostring(L.estado)) end
	local ref = (typeof(origem) == "Instance" and origem.Parent and centro(origem)) or (pos - fr * 5)
	local linha = Vector3.new(pos.X - ref.X, 0, pos.Z - ref.Z); if linha.Magnitude < 0.1 then linha = -fr end; linha = linha.Unit
	local lados = {Vector3.new(-linha.Z, 0, linha.X), Vector3.new(linha.Z, 0, -linha.X)}
	if typeof(origem) == "Instance" and origem.Parent then
		local lk = origem:GetPivot().LookVector
		if lados[1]:Dot(lk) > lados[2]:Dot(lk) then lados[1], lados[2] = lados[2], lados[1] end
	end
	local y0 = chaoY(L, pos); local off = y0 and (pos.Y - y0) or 0
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.RespectCanCollide = true
	local ign = {L.modelo}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ign, pl.Character) end end
	rp.FilterDescendantsInstances = ign
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = {L.modelo}
	-- 19/11: candidatos em ordem: laterais (preferido, oposto), diagonais AFASTANDO do atacante e laterais curtas.
	-- Em arena aberta quase sempre ha saida; parede/borda/corpo/zona/territorio continuam recusando cada candidato.
	local cands = {}
	for _, d in ipairs(lados) do table.insert(cands, {d = d, dist = EV.dist, nome = "lateral"}) end
	for _, d in ipairs(lados) do table.insert(cands, {d = (d + linha * EV.diagonal).Unit, dist = EV.dist, nome = "diagonal"}) end
	for _, d in ipairs(lados) do table.insert(cands, {d = d, dist = EV.distCurta, nome = "lateral curta"}) end
	local motivos = {}
	for i, cnd in ipairs(cands) do
		local d = cnd.d
		local dest = pos + d * cnd.dist
		local por = nil
		for _, f in ipairs({0.5, 2.2, 5.0}) do                                    -- traseira, meio e frente do corpo
			for _, h in ipairs({1.2, 3.5}) do
				local hit = workspace:Raycast(pos + fr * f + Vector3.new(0, h, 0), d * (cnd.dist + EV.largura / 2), rp)
				if hit and not por then por = "parede " .. hit.Instance.Name end
			end
		end
		local yT, yF = chaoY(L, dest + fr * 0.5), chaoY(L, dest + fr * 5.3)
		if not por and (not yT or not yF) then por = "sem chao (borda)" end
		if not por and y0 and (math.abs(yT - y0) > EV.desnivel or math.abs(yF - y0) > EV.desnivel) then por = string.format("desnivel %.1f", math.max(math.abs(yT - y0), math.abs(yF - y0))) end
		if not por then
			local cx = dest + fr * 2.2 + Vector3.new(0, 3, 0)
			for _, pt in ipairs(workspace:GetPartBoundsInBox(CFrame.lookAt(cx, cx + fr), Vector3.new(EV.largura, 4, EV.comprimento), op)) do
				local mm = modeloAlvo(pt)
				if mm and mm ~= L.modelo then por = "corpo de " .. mm.Name; break end
			end
		end
		if not por and emZonaSegura(dest) then por = "zona segura" end
		if not por and L.ia and L.ia.posto then
			local g = CFG.IA_Guardiao
			if Vector3.new(dest.X - L.ia.posto.X, 0, dest.Z - L.ia.posto.Z).Magnitude > g.coleira + g.raioAmeaca then por = "fora do territorio" end
		end
		if not por then
			L.dashAte = agora + EV.intervalo; L.dashando = true
			local yd = (yT or y0 or pos.Y) + off
			local para = CFrame.lookAt(Vector3.new(dest.X, yd, dest.Z), Vector3.new(dest.X, yd, dest.Z) + fr)
			EVENTO:FireAllClients("Esquiva", L.modelo, pos, para.Position, EV.dur, nil)
			logc("ESQUIVA", L, string.format("%s: deslocou %.1f (%s %s) em %.2f s%s", tipo, cnd.dist, cnd.nome, (i % 2 == 1) and "preferido" or "oposto",
				EV.dur, #motivos > 0 and (" (recusados antes: " .. table.concat(motivos, " / ") .. ")") or ""))
			K.ultimaEsquiva = {tipo = tipo, de = pos, para = para.Position, lado = i, t = agora}
			tarefa(L, function()
				local t0 = os.clock(); local de = L.modelo:GetPivot()
				while vivo(L) do
					local u = math.clamp((os.clock() - t0) / EV.dur, 0, 1); local s = 1 - (1 - u) ^ 3   -- quase instantaneo
					L.modelo:PivotTo(de:Lerp(para, s))
					if u >= 1 then break end
					RS.Heartbeat:Wait()
				end
				L.dashando = false
			end)
			return true
		end
		table.insert(motivos, por)
	end
	return reagir(table.concat(motivos, " / "))
end

-- ------------------------------------------------------------------ ATIVA 2: Uivo Ancestral (so o proprio lobo)
local UV = CFG.UivoAncestral
local function uivo(L)
	local ok, por = podeUsar(L, "UivoAncestral", UV); if not ok then return false, por end
	gastar(L, "UivoAncestral", UV); L.estado = "UivoAncestral"
	L.C.acao(UV.clipe, 0.1)
	-- 17/11: o visual acompanha o clipe desde o inicio (inspiracao 0-0,55 s, nota 0,55-1,85 s, bonus a partir de 0,6 s)
	EVENTO:FireAllClients("UivoInicio", L.modelo, UV.duracao, UV.buffInicio)
	logc("HABILIDADE", L, "uivo: inicio (clipe)")
	tarefa(L, function()
		local t0 = os.clock()
		if not ate(L, t0, UV.buffInicio) then return end
		setMod(L, "UivoAncestral", {vel = UV.velocidade, esq = UV.esquiva})
		L.modelo:SetAttribute("UivoAte", os.clock() + UV.duracao)
		-- 24/12 revisao: o fim do bonus fica FORA da tarefa; derrubado no meio do Uivo, a tarefa era cortada e o bonus (e o "ja ativo") ficava para sempre
		L.uivoN = (L.uivoN or 0) + 1; local nU = L.uivoN
		task.delay(UV.duracao, function()
			if not L.ativo or L.uivoN ~= nU or not L.mods.UivoAncestral then return end
			setMod(L, "UivoAncestral", nil); L.modelo:SetAttribute("UivoAte", nil); logc("HABILIDADE", L, "uivo: bonus desligado")
			EVENTO:FireAllClients("UivoFim", L.modelo)
		end)
		EVENTO:FireAllClients("Uivo", L.modelo, UV.duracao); logc("HABILIDADE", L, "uivo: bonus ligado")
		ate(L, t0, 2.6); if vivo(L) and L.estado == "UivoAncestral" then L.estado = "Livre" end
	end)
	return true
end

-- ------------------------------------------------------------------ ATIVA 3: Investida (direcao escolhida)
local IV = CFG.Investida
local VEL_GALOPE = 21.43
local function velInvestida(t)        -- = clipes_kit30/Investida_velocidade.json (sincronizado com as patas)
	local function s(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
	if t < 0.22 then return 0 elseif t < 0.36 then return VEL_GALOPE * s((t - 0.22) / 0.14)
	elseif t < 0.78 then return VEL_GALOPE elseif t < 0.96 then return VEL_GALOPE * (1 - s((t - 0.78) / 0.18)) end
	return 0
end
-- 22/12 (decisao do usuario): Investida mais longa, selvagem 2,5x e lobo do jogador 1,75x (IV.alonga). O trecho extra entra no meio
-- do galope (GALOPE_DE): o clipe da Investida pausa escondido, o galope comum (Corrida, 21,43 studs/s = mesma passada) toca, e o clipe volta para o bote.
local GALOPE_DE = 0.6
local function velInvestidaE(t, E)
	if E and E > 0 then if t >= GALOPE_DE + E then t = t - E elseif t >= GALOPE_DE then return VEL_GALOPE end end
	return velInvestida(t)
end
local function extraInvestida(L)
	local a = IV.alonga; local m = a and (L.dono and a.dono or a.selvagem) or 1
	return math.max(0, (m - 1) * 12.4 / VEL_GALOPE)
end
-- r3 (07/12, lote corretivo; regra do usuario): o cavaleiro montado so e IGNORADO pela Investida enquanto a corrida ainda vai
-- alcancar o lobo dele (o lobo fica mais perto a cada passo e cabe no avanco que falta + limite de contato). Se o lobo esta ao
-- alcance, o golpe vai para o lobo (montariaPrioritaria); se o lobo esta FORA do alcance da corrida (raspao paralelo), o
-- cavaleiro tocado e alvo valido e recebe o golpe. Antes (r2) todo cavaleiro montado era ignorado, mesmo no raspao.
local function restanteInvestida(t, E)               -- deslocamento que ainda falta na corrida (curva velInvestida), em studs
	local s, x = 0, t
	while x < 1.2 + (E or 0) do s += velInvestidaE(x, E) * 0.02; x += 0.02 end
	return s
end
local function cavaleiroSegue(L, a, bc, dir, t, E)
	local eq = a:GetAttribute("EsquivaAte"); if eq and workspace:GetServerTimeNow() < eq then return true end   -- 25/12 (usuario): quem esta no dash nao e pego; o lobo continua correndo
	local mont = cavaleiroComMontaria(L, a); if not mont then return false end
	local d0 = contato(mont, {bc})
	if d0 <= HB.contatoMordida then return false end                 -- lobo ao alcance: o golpe vai para ele
	local resto = restanteInvestida(t, E); if resto <= 0.05 then return false end
	local d1 = contato(mont, {bc + dir * math.min(resto, 2)})
	return d1 < d0 - 0.05 and d0 <= HB.contatoMordida + resto          -- o lobo esta a frente e a corrida chega nele
end
local function investida(L, dir)
	local ok, por = podeUsar(L, "Investida", IV); if not ok then return false, por end
	if typeof(dir) ~= "Vector3" then return false, "direcao invalida" end
	dir = Vector3.new(dir.X, 0, dir.Z); if dir.Magnitude < 0.1 then return false, "direcao invalida" end
	dir = dir.Unit
	if dir ~= dir then return false, "direcao invalida" end                    -- 24/12 revisao: numero quebrado vindo do cliente
	gastar(L, "Investida", IV); L.estado = "Investida"; anunciar(L, "Investida")
	local p0 = L.modelo:GetPivot().Position
	L.modelo:PivotTo(CFrame.lookAt(p0, p0 + dir))
	L.C.acao(IV.clipe, 0.06)
	local E = extraInvestida(L); local fase2, base0n = nil, nil
	local yIni = chaoY(L, p0); local offI = yIni and p0.Y - yIni or 0          -- 24/12 revisao: altura do corpo sobre o chao, mantida na corrida toda
	EVENTO:FireAllClients("Investida", L.modelo, dir, E)
	logc("HABILIDADE", L, "investida: inicio")
	tarefa(L, function()
		local t0 = os.clock(); local acertou = {}; local parado = false; local fimTipo, fimPos = "nada", nil
		local fp = filtro(L)
		local ultimo = 0
		while vivo(L) do
			if parado and not fase2 and E > 0 then E = 0 end                         -- 24/12 revisao: acertou antes do trecho extra: nao fica parado esperando por ele
			local t = os.clock() - t0; if t >= 1.2 + E then break end
			local dt = t - ultimo; ultimo = t
			if E > 0 and not fase2 and not parado and t >= GALOPE_DE then           -- trecho extra: galope comum por baixo
				fase2 = true; local f = L.C.faixas[IV.clipe]; if f then f:AdjustSpeed(0); f:AdjustWeight(0.01, 0.12) end
				base0n = L.C.baseNome; L.C.base("Corrida", 0.12, 1)
			end
			if fase2 == true and (parado or t >= GALOPE_DE + E) then              -- volta o clipe da Investida para o bote
				fase2 = "fim"; local f = L.C.faixas[IV.clipe]; if f then f:AdjustWeight(1, 0.12); f:AdjustSpeed(1) end
				if base0n and base0n ~= "Corrida" then L.C.base(base0n, 0.3) end
			end
			local v = parado and 0 or velInvestidaE(t, E)
			if v > 0 then
				local pos = L.modelo:GetPivot().Position
				-- 22/12 (decisao do usuario): a Investida do SELVAGEM vira aos poucos atras do alvo (IV.persegue); a do lobo do jogador segue reta
				local PG = IV.persegue; local aP = PG and not K.investidaReta and not L.dono and not L.montada and L.ia and L.ia.alvo   -- K.investidaReta: so teste ("flag")
				if aP and aP.Parent and alvoValido(aP) then
					local pA = pontoProximo(aP, pos); local qer = Vector3.new(pA.X - pos.X, 0, pA.Z - pos.Z)
					if qer.Magnitude > 1 then
						qer = qer.Unit; local ang = math.atan2(dir:Cross(qer).Y, dir:Dot(qer))
						if math.abs(ang) < math.rad(PG.cone) then local mx = math.rad(PG.giro) * dt; dir = (CFrame.Angles(0, math.clamp(ang, -mx, mx), 0) * dir).Unit end
					end
				end
				local passo = dir * v * dt
				-- obstaculo: caixa da largura do lobo a frente do peito (alvos validos contam como acerto, nao como parede)
				local cf = CFrame.lookAt(pos + Vector3.new(0, 3.5, 0), pos + Vector3.new(0, 3.5, 0) + dir)
				-- 24/12 revisao: em ladeira de terreno a caixa acompanha a subida (batia no chao e parava logo); pedra e parede continuam parando
				local hs = workspace:Raycast(pos + dir * 6.5 + Vector3.new(0, 9, 0), Vector3.new(0, -24, 0), fp)
				local rampa = hs and hs.Instance:IsA("Terrain") and hs.Normal.Y > 0.7 and math.clamp((hs.Position.Y - (pos.Y - offI)) / 6.5, -0.7, 0.7) or 0
				local hit = workspace:Blockcast(cf, Vector3.new(IV.largura, 4, 1), (dir + Vector3.new(0, rampa, 0)) * (passo.Magnitude + 6.5), fp)
				local alvo = hit and modeloAlvo(hit.Instance)                   -- r8
				-- 20/11: criaturas/personagens saem do blockcast (a caixa da malha parava a investida de longe); o acerto e
				-- pela BOCA no corpo real; corpo encostado (peito) ou alvo protegido param sem dano
				local bc = boca(L)
				-- 03/12 (lote PvP montado): acerta o contato MAIS PERTO (antes: o 1o da lista, que variava) + lobo montado tem prioridade
				local melhor, md = nil, math.huge
				for _, a in ipairs(candidatos(L, 16)) do
					if not acertou[a] and alvoValido(a) and not protegido(L, a) and not inocente(L, a) and not cavaleiroSegue(L, a, bc, dir, t, E) then
						local dcB = contato(a, {bc}); if dcB <= HB.contatoMordida and dcB < md then melhor, md = a, dcB end
					end
				end
				if melhor then melhor, md = montariaPrioritaria(L, melhor, md, {bc}, HB.contatoMordida) end
				if melhor then
					acertou[melhor] = true; causarDano(L, melhor, CFG.Basico.Mordida.dano * IV.multDano, "Investida")
					parado = true; fimTipo, fimPos = "alvo", bc; logc("HITBOX", L, string.format("investida mordeu %s (contato %.2f)", melhor.Name, md))
					EVENTO:FireAllClients("InvestidaFim", L.modelo, "alvo", bc)
				end
				for _, a in ipairs(parado and {} or candidatos(L, 16)) do
					if not acertou[a] and alvoValido(a) and not cavaleiroSegue(L, a, bc, dir, t, E) then
						local dcB = contato(a, {bc})
						if dcB <= HB.contatoMordida or contato(a, {pos + Vector3.new(0, 4.5, 0) + dir * 2}) <= HB.corpoInvestida then
							parado = true; fimTipo, fimPos = "corpo", bc; logc("HABILIDADE", L, "investida parou encostada em " .. a.Name .. (protegido(L, a) and " (protegido, sem dano)" or " (sem mordida)"))
							EVENTO:FireAllClients("InvestidaFim", L.modelo, "obstaculo", bc); break
						end
					end
				end
				-- 23/12 lote "Alcateia contra quem foge" (nada entra em nada): lobo que NAO e o alvo (companheiro da alcateia) nao conta como
				-- alvo valido e a Investida passava por dentro dele; agora o peito/focinho para encostado no corpo dele (capsula anca-focinho)
				if not parado then
					local e1 = L.esc or 1; local p1, p2 = pos + passo + dir * 2.6 * e1, pos + passo + dir * 5.4 * e1
					for m2, L2 in pairs(K.lobos) do
						if m2 ~= L.modelo and m2.Parent and not acertou[m2] and m2 ~= (L.ia and L.ia.alvo) then
							local c2 = m2:GetPivot(); local f2 = Vector3.new(c2.LookVector.X, 0, c2.LookVector.Z); if f2.Magnitude > 0.01 then f2 = f2.Unit end
							local e2 = L2.esc or 1; local a2, b2 = c2.Position - f2 * 0.3 * e2, c2.Position + f2 * 5.6 * e2
							local dm = math.huge
							for _, p in ipairs({p1, p2}) do
								local ab = Vector3.new(b2.X - a2.X, 0, b2.Z - a2.Z); local ap = Vector3.new(p.X - a2.X, 0, p.Z - a2.Z)
								local tt = math.clamp(ap:Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1); dm = math.min(dm, (ap - ab * tt).Magnitude)
							end
							if dm < 1.8 * math.max(e1, e2) and math.abs(c2.Position.Y - pos.Y) < 6 then
								parado = true; fimTipo, fimPos = "corpo", bc; logc("HABILIDADE", L, "investida parou encostada no lobo " .. m2.Name .. " (nao e o alvo)")
								EVENTO:FireAllClients("InvestidaFim", L.modelo, "obstaculo", bc); break
							end
						end
					end
				end
				if not parado and L.montada and K.agua.funda(L, pos + passo + dir * 7) then   -- 10/12: montado para na beira da agua funda
					parado = true; fimTipo, fimPos = "corpo", bc; logc("HABILIDADE", L, "investida parou na beira da agua funda")
				end
				if parado then
				elseif hit and alvo then                                        -- criatura: tratada acima, nao e parede
				elseif hit and hit.Distance < passo.Magnitude + 6.0 then   -- focinho fica ~6 studs a frente do pivo
					parado = true; fimTipo, fimPos = "obstaculo", hit.Position; logc("HABILIDADE", L, "investida parou em obstaculo: " .. hit.Instance.Name)
					EVENTO:FireAllClients("InvestidaFim", L.modelo, "obstaculo", hit.Position)
				end
				if not parado then                                                     -- 24/12 revisao: acompanha o chao (antes a altura ficava fixa: voava na descida)
					local yc = chaoY(L, pos + passo); local dy = yc and yc + offI - pos.Y
					if not dy or dy > 2.5 or -dy > SP.desnivelMax then
						parado = true; fimTipo, fimPos = "corpo", bc; logc("HABILIDADE", L, "investida parou na borda ou degrau")
						EVENTO:FireAllClients("InvestidaFim", L.modelo, "obstaculo", bc)
					else
						local p2 = pos + passo + Vector3.new(0, dy * math.min(1, dt * 25), 0)
						L.modelo:PivotTo(CFrame.lookAt(p2, p2 + dir))
					end
				end
			end
			RS.Heartbeat:Wait()
		end
		encerrar(L, "Investida"); L.assenta = true; if vivo(L) and L.estado == "Investida" then L.estado = "Livre" end
		local n = 0 for _ in pairs(acertou) do n += 1 end
		K.ultimaInvestida = {dist = (L.modelo:GetPivot().Position - p0).Magnitude, acertos = n, fim = fimTipo}
		if fimTipo == "nada" then EVENTO:FireAllClients("InvestidaFim", L.modelo, "nada", L.modelo:GetPivot().Position) end
	end)
	return true
end

-- ------------------------------------------------------------------ pedidos (mesmo caminho para o remoto e os testes)
local ACOES = {SaltoPredatorio = function(L, d) return salto(L, d) end, UivoAncestral = function(L) return uivo(L) end,
	Investida = function(L, d) return investida(L, d) end, Mordida = function(L) return basico(L, "Mordida") end,
	Garra = function(L) return basico(L, "Garra") end,
	-- r3 (07/12): so o pedido do JOGADOR leva o alvo da mira para Mordida/Garra (a IA segue chamando sem alvo, como antes)
	MordidaMira = function(L, d) return basico(L, "Mordida", d) end, GarraMira = function(L, d) return basico(L, "Garra", d) end,
	-- 01/12: ORDEM DO DONO para finalizar um alvo caido (o lobo do dono nunca finaliza sozinho; nao agir = poupar)
	Finalizar = function(L, d) return K.ordemFinalizar(L, d) end}
-- 01/12 (decisoes do usuario 30/11): o dono PEDE, o servidor decide. Nada do cliente e confiado: o alvo enviado so diz QUAL
-- caido; aqui confere lobo livre (nem em habilidade, giro, queda ou transicao da montaria), alvo (Model no workspace, nao o
-- proprio lobo, valido) e as MESMAS condicoes da finalizacao (podeFinalizar "ordem": humano, caido no prazo, protecao/PvP
-- desligado/aliado, PvP so <= 35%, linha de visao), mais o alcance da ordem (ate a superficie do caido). Depois a IA leva o
-- lobo ao flanco pelo MESMO ramo da IA (flanco, estimativa do caminho, contorno, encaixe e K.finalizar); nao cabendo no
-- tempo da queda, recusa na hora, sem rosnar. Spam: uma ordem por vez (L.ordemFin) + limite de 0,1 s do PedidoKit.
function K.ordemFinalizar(L, alvo)
	local F = CT.finalizar
	if typeof(alvo) ~= "Instance" or not alvo:IsA("Model") or not alvo:IsDescendantOf(workspace) then return false, "alvo invalido" end
	if alvo == L.modelo then return false, "alvo invalido (o proprio lobo)" end
	if L.ordemFin or L.finalizando then return false, "finalizacao ja em curso" end
	if L.estado ~= "Livre" or L.virando or L.dashando or (L.basicoAte and os.clock() < L.basicoAte) then return false, "lobo ocupado (" .. tostring(L.estado) .. ")" end
	if L.montada and L.modelo:GetAttribute("FaseMontaria") ~= "montado" then return false, "montaria em transicao" end
	if not alvoValido(alvo) then return false, "alvo invalido" end
	local ok, por = podeFinalizar(L, alvo, "ordem")
	if not ok then return false, por end
	local _, ds = pontoProximo(alvo, L.modelo:GetPivot().Position)
	if ds > (F.ordemAlcance or 10) then return false, string.format("longe (%.1f > %.0f studs)", ds, F.ordemAlcance or 10) end
	if not (K.IA2 and K.IA2.ordemFinalizar) then return false, "IA indisponivel" end
	return K.IA2.ordemFinalizar(L, alvo)
end
for n, f in pairs(ACOES) do                                                  -- 10/12 (decisao do usuario): nadando, so a Mordida
	if n ~= "Mordida" and n ~= "MordidaMira" then
		ACOES[n] = function(L, d) if L.nadando then return false, "nadando" end return f(L, d) end
	end
end
-- 10/12 (decisao do usuario): H / botao DESCANSAR. Defendendo ou em combate = larga a briga e volta ao dono; calmo = deita e
-- recupera energia; deitado = levanta.
function K.descansar(L)
	if L.montada then return false, "montado" end
	if not K.IA2 then return false, "IA indisponivel" end
	local ag, D = os.clock(), CFG.Descanso
	if L.ia and L.ia.defesa or (L.inimigos and next(L.inimigos)) then
		L.pausaDefesa = ag + D.pausaDefesa; L.parado = false
		L.largou = {}; for a in pairs(L.inimigos or {}) do L.largou[a] = ag + D.pausaDefesa + D.largarSeg end
		K.IA2.encerrarDefesa(L, "o dono mandou parar"); return true, "volta ao dono"
	end
	if L.ia and L.ia.descanso then L.ia.levanta = true; L.ia.proxima = 0; return true, "levanta" end
	if L.ia then return false, "ocupado" end
	local uc = L.modelo:GetAttribute("UltimoCombate") or -99
	if (L.atacadoPor and ag < L.atacadoPor.ate) or workspace:GetServerTimeNow() - uc < D.combateSeg then L.parado = false; L.esperaPos = nil; return true, "volta ao dono" end
	if L.estado ~= "Livre" or L.virando or L.dashando or L.nadando or (L.basicoAte and ag < L.basicoAte) or (L.sacodeAte and ag < L.sacodeAte) then return false, "ocupado" end
	if K.pararGesto then K.pararGesto(L) end L.seguindo = false
	return K.IA2.descansar(L)
end
ACOES.Descansar = function(L) return K.descansar(L) end
function K.pedido(jogador, modelo, acao, dados)
	local L = K.lobos[modelo]
	if not L then return false, "lobo desconhecido" end
	if L.dono ~= jogador then return false, "nao e o dono" end
	if acao == "MordidaMira" or acao == "GarraMira" then return false, "acao invalida" end
	if acao == "ChamarLobo" then return K.chamar(L, jogador) end                    -- 11/12 refugio da retirada
	if acao == "VoltarRefugio" then return K.voltarRefugio(L, jogador) end          -- 11/12 menu do lobo caido
	if acao == "PocaoReviver" then return K.pocaoReviver(L, jogador) end
	local cuidar = K.cuidado and type(acao) == "string" and K.cuidado.acoes[acao]   -- 20/12 lote "Cuidar do lobo"
	if acao == "Nome" and cuidar then return cuidar(L, dados) end
	if L.estado == "Retirado" then return false, "o lobo está incapacitado" end
	if L.estado == "Refugio" then return false, "o lobo está no refúgio" end
	if cuidar then return cuidar(L) end
	local f = ACOES[acao]; if type(acao) ~= "string" or not f then return false, "acao invalida" end
	if acao ~= "Descansar" then                                                -- 24/12 (decisao do usuario): dono sem vida nao manda atacar; volta a valer ao renascer
		local ch = jogador.Character; local hu = ch and ch.Parent and ch:FindFirstChildOfClass("Humanoid")
		if not hu or hu.Health <= 0 then return false, "você está sem vida" end
	end
	if L.ia and L.ia.descanso and acao ~= "Descansar" then L.ia.levanta = true; L.ia.proxima = 0; return false, "levantando" end
	if acao == "Mordida" or acao == "Garra" then f = ACOES[acao .. "Mira"] end      -- r3: alvo da mira so orienta
	local antesIA = L.golpeIA; if L.estado == "Livre" and not (L.basicoAte and os.clock() < L.basicoAte) then L.golpeIA = nil end
	local ok, por = f(L, dados)
	if not ok then L.golpeIA = antesIA end
	logc("HABILIDADE", L, string.format("pedido do jogador %s -> %s %s", acao, ok and "executada" or "recusada", por or ""))
	return ok, por
end
local ultimoPedido = {}
-- ------------------------------------------------------------------ 11/12 REFUGIO DA RETIRADA (piloto so no Lobo; decisoes do usuario)
-- Regra oficial (RPG_01): criatura com vida zerada fica incapacitada e volta ao refugio apos o combate. Refugio pessoal e pocoes
-- ainda NAO existem: o "Chamar lobo" (tecla R / botao) faz o papel da volta. Lobo de JOGADOR incapacitado (vida 0 ou finalizado):
-- cai de lado e fica deitado; ninguem mira (Incapacitado); o dono perde o apoio (sem ordens). Dono semCombateSeg sem bater nem
-- levar golpe (ou fora do jogo) -> o lobo some (vai ao refugio). Chamar so depois de chamarSeg, com vidaVolta da vida, e a vida
-- sobe devagar ate encher (regenVidaPorS, parando regenEsperaSeg apos cada golpe). Numeros em ConfigKitLobo.Refugio [PROVISORIO].
local RF = CFG.Refugio or {semCombateSeg = 10, chamarSeg = 60, vidaVolta = 0.25, regenVidaPorS = 2, regenEsperaSeg = 5}
K.refugioAte = {}            -- UserId -> hora do servidor em que o Chamar libera (vale ao sair e voltar ao jogo nesta sessao do servidor)
K.combateDono = {}           -- UserId -> ultima hora de combate do dono (golpe recebido, aviso de agressor, UltimoCombate do personagem)
function K.marcarCombateDono(plr) if plr then K.combateDono[plr.UserId] = agoraS() end end
local function ultimoCombateDono(L)
	local t = K.combateDono[L.donoUid or 0] or 0
	local ch = L.dono and L.dono.Character
	if ch then t = math.max(t, ch:GetAttribute("UltimoCombate") or 0) end     -- quem bate no dono (ou o dono, se o sistema dele marcar)
	return t
end
local function mostrarLobo(L, sim)
	if not sim then
		if L.refugioSalvo then return end                                        -- 29/12: ja guardado: guardar de novo gravava "invisivel" como o normal e o lobo voltava sem corpo
		L.refugioSalvo = {}
		for _, p in ipairs(L.modelo:GetDescendants()) do
			if p:IsA("BasePart") then L.refugioSalvo[p] = {p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch, p.Anchored}
				p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
			elseif p:IsA("Decal") or p:IsA("Texture") then L.refugioSalvo[p] = {p.Transparency}
			elseif p:IsA("ParticleEmitter") or p:IsA("Trail") or p:IsA("Beam") or p:IsA("Light") or p:IsA("ProximityPrompt") or p:IsA("BillboardGui") then
				L.refugioSalvo[p] = {p.Enabled}; p.Enabled = false end
		end
		local raiz = L.modelo.PrimaryPart; if raiz then raiz.Anchored = true end
		local salvo = L.refugioSalvo
		for i = 1, 8 do                                                          -- some em 0,8 s
			if L.estado ~= "Refugio" or L.refugioSalvo ~= salvo then break end    -- chamado no meio do sumico: para (ja foi restaurado)
			for p, v in pairs(salvo) do
				if p.Parent and (p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture")) then p.Transparency = v[1] + (1 - v[1]) * i / 8 end
			end
			task.wait(0.1)
		end
	else
		for p, v in pairs(L.refugioSalvo or {}) do
			if p.Parent then
				if p:IsA("BasePart") then p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch, p.Anchored = v[1], v[2], v[3], v[4], v[5]
				elseif p:IsA("Decal") or p:IsA("Texture") then p.Transparency = v[1]
				else p.Enabled = v[1] end
			end
		end
		L.refugioSalvo = nil
	end
end
function K.irRefugio(L, motivo)
	if L.estado ~= "Retirado" then return end
	L.estado = "Refugio"
	local ate = agoraS() + RF.chamarSeg
	K.refugioAte[L.donoUid or 0] = ate
	L.modelo:SetAttribute("NoRefugio", true); L.modelo:SetAttribute("RefugioAte", ate)
	logc("CONTROLE", L, string.format("REFUGIO: some (%s); Chamar libera em %d s", motivo, RF.chamarSeg))
	mostrarLobo(L, false)
end
function K.incapacitar(L, motivo)
	if L.estado == "Retirado" or L.estado == "Refugio" then return end
	local m = L.modelo
	local jaCaido = L.estado == "Caido" and m:GetAttribute("CaidoLado")
	if K.limparFinalizacao then pcall(K.limparFinalizacao, L, "lobo incapacitado") end
	for _, tk in ipairs(L.tarefas) do pcall(task.cancel, tk) end; L.tarefas = {}
	if K.cairDoSalto then K.cairDoSalto(L) end
	local lado = jaCaido
	if not lado then
		local ag = L.atacadoPor and L.atacadoPor.alvo
		local LA2 = ag and K.lobos[ag]
		local ok, l = false, nil
		if LA2 then ok, l = pcall(K.escolherLadoQueda, LA2, m) end
		lado = (ok and (l == "E" or l == "D")) and l or "E"
	end
	local QL = CT.queda.lateral
	m:SetAttribute("Incapacitado", true); m:SetAttribute("RetiradaDeCombate", true); m:SetAttribute("Estado", "Incapacitado")
	m:SetAttribute("CaidoLado", lado); m:SetAttribute("CaidoAte", nil)
	-- montado: arremessa o cavaleiro para o lado de cima ANTES de zerar a vida (com vida 0 a montaria so desmontava no lugar)
	if L.mont and (L.mont.fase == "montado" or L.mont.fase == "subindo") and K.arremessarCavaleiro then pcall(K.arremessarCavaleiro, L) end
	L.vida = 0; L.estado = "Retirado"; L.mods = {}; recalcular(L); L.recuperando = nil; L.dashando = false; L.basicoAte = nil
	m:SetAttribute("EmAtaque", nil); m:SetAttribute("Vida", 0)
	pcall(function() if K.IA2 and K.IA2.pararMov and L.ia then K.IA2.pararMov(L, L.ia, "Repouso") end end)
	if L.ia then L.ia.mov = nil; L.ia.andando = false end
	m:SetAttribute("Caido", true)                                              -- o Montar fica escondido ate o Chamar
	if jaCaido then L.C.base(QL.clipeCaido .. lado, 0.15)
	else
		local okQ, clQ = pcall(LA.clipe, QL.clipeQueda .. lado)
		local lenQ = (okQ and clQ and clQ.quadros) and ((clQ.quadros - 1) / clQ.fps) or 1.1
		L.C.pararTudo(0.1); L.C.acao(QL.clipeQueda .. lado, 0.08)
		task.delay(math.max(0.2, lenQ - 0.12), function() if L.estado == "Retirado" then L.C.base(QL.clipeCaido .. lado, 0.12) end end)
	end
	L.poseServidor = {clipe = QL.clipeCaido .. lado, t = 0}
	L.incapDesde = agoraS()
	logc("CONTROLE", L, string.format("INCAPACITADO (%s): cai de lado %s e fica deitado; vai ao refugio apos %d s sem combate do dono", motivo or "?", lado, RF.semCombateSeg))
	task.spawn(function()
		local hum0, saude = nil, 0
		while L.ativo and L.estado == "Retirado" do
			local dono = L.dono
			local presente = dono ~= nil and dono.Parent == Players
			if presente then
				local hum = dono.Character and dono.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					if hum ~= hum0 then hum0, saude = hum, hum.Health
					elseif hum.Health < saude - 0.01 then K.combateDono[L.donoUid or 0] = agoraS() end
					saude = hum.Health
				end
			end
			local quieto = agoraS() - math.max(ultimoCombateDono(L), L.incapDesde or 0)
			if not presente or quieto >= RF.semCombateSeg then
				K.irRefugio(L, presente and string.format("dono %.1f s sem combate", quieto) or "dono saiu do jogo"); break
			end
			task.wait(0.25)
		end
	end)
end
-- 11/12 lote "Menu do lobo caido" (decisoes do usuario): perto do lobo caido o dono abre um menu (so ele ve) com
-- "Voltar ao refugio" (vai na hora; sem clique continua o automatico de semCombateSeg) e "Usar pocao de reviver". Pocoes e
-- inventario ainda NAO existem: K.temPocaoReviver devolve false e o pedido e recusado "sem poção". K.reviver ja levanta o lobo
-- (reviverVida, so fora de combate) para quando o item existir; hoje so o gancho de teste o chama.
local function pertoDoLobo(L, jogador)
	local hrp = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return false, "sem personagem" end
	local d = (hrp.Position - L.modelo:GetPivot().Position) * Vector3.new(1, 0, 1)
	if d.Magnitude > (RF.menuDist or 12) + 4 then return false, "longe do lobo" end      -- +4: folga da rede
	return true
end
function K.voltarRefugio(L, jogador)
	if L.estado == "Refugio" then return false, "o lobo já está no refúgio" end
	if L.estado ~= "Retirado" then return false, "o lobo não está caído" end
	local ok, por = pertoDoLobo(L, jogador); if not ok then return false, por end
	task.spawn(K.irRefugio, L, "dono mandou pelo menu")
	return true
end
function K.temPocaoReviver(jogador) return false end                               -- inventario futuro substitui esta funcao
function K.reviver(L, jogador)
	if L.estado ~= "Retirado" then return false, "o lobo não está caído" end
	local ok, por = pertoDoLobo(L, jogador); if not ok then return false, por end
	local quieto = agoraS() - math.max(ultimoCombateDono(L), L.incapDesde or 0, L.ultimoDanoS or 0)   -- dono E lobo sem combate
	if quieto < (RF.reviverSemCombateSeg or 5) then return false, string.format("em combate (espere %d s)", math.ceil((RF.reviverSemCombateSeg or 5) - quieto)) end
	L.vida = math.floor(L.vidaMax * (RF.reviverVida or 0.5)); L.estado = "Livre"; L.recuperando = true; L.poseServidor = nil; L.atacadoPor = nil
	local m = L.modelo
	for _, k in ipairs({"Incapacitado", "RetiradaDeCombate", "Estado", "CaidoLado", "CaidoAte"}) do m:SetAttribute(k, nil) end
	m:SetAttribute("Vida", L.vida)
	m:SetAttribute("Caido", nil)
	L.C.pararTudo(0.2); L.C.base("Repouso", 0.3); L.assenta = true; recalcular(L)
	if K.ehNoite() then setMod(L, "CacadorNoturno", {vel = CFG.CacadorNoturno.velocidade, esq = CFG.CacadorNoturno.esquiva, dano = CFG.CacadorNoturno.danoFisico}) end
	if L.ia then L.ia.proxima = 0 end
	logc("CONTROLE", L, string.format("REVIVER: levanta no lugar com vida %d de %d", L.vida, L.vidaMax))
	return true
end
function K.pocaoReviver(L, jogador)
	if L.estado ~= "Retirado" then return false, "o lobo não está caído" end
	if not K.temPocaoReviver(jogador) then return false, "sem poção" end
	return K.reviver(L, jogador)
end
function K.chamar(L, jogador)
	if L.estado == "Retirado" then return false, "incapacitado: vai ao refúgio quando a luta acabar" end
	if L.estado ~= "Refugio" then return false, "o lobo não está no refúgio" end
	local falta = (K.refugioAte[L.donoUid or 0] or 0) - agoraS()
	if falta > 0 then return false, string.format("o lobo ainda se recupera (%d s)", math.ceil(falta)) end
	local hrp = jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return false, "sem personagem" end
	local piv = L.modelo:GetPivot()
	local yAnt = chaoY(L, piv.Position); local offY = yAnt and (piv.Position.Y - yAnt) or 0
	local fr = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z); fr = fr.Magnitude > 0.01 and fr.Unit or Vector3.zAxis
	if L.vidaRefugio and K.IA2 and K.IA2.vidaRefugio then K.IA2.vidaRefugio(L, nil) end   -- 14/12: vivia no Refugio: para antes de sair
	local p = hrp.Position + hrp.CFrame.RightVector * 6 - fr * 2
	local y = chaoY(L, p) or (hrp.Position.Y - 3)
	mostrarLobo(L, true)
	L.modelo:PivotTo(CFrame.lookAt(Vector3.new(p.X, y + offY, p.Z), Vector3.new(p.X, y + offY, p.Z) + fr))
	local fr2 = L.refugioCheio and 1 or RF.vidaVolta; L.refugioCheio = nil    -- 14/12: guardado saudavel (nasceu/entrou no jogo) volta cheio
	L.vida = math.floor(L.vidaMax * fr2); L.estado = "Livre"; L.recuperando = fr2 < 1 or nil; L.poseServidor = nil; L.atacadoPor = nil
	L.energia = CFG.Energia.max * fr2
	K.refugioAte[L.donoUid or 0] = nil
	local m = L.modelo
	for _, k in ipairs({"Incapacitado", "RetiradaDeCombate", "Estado", "NoRefugio", "RefugioAte", "CaidoLado", "CaidoAte", "UltimoCombate"}) do m:SetAttribute(k, nil) end
	m:SetAttribute("Vida", L.vida)
	m:SetAttribute("Caido", nil)                                               -- por ultimo: a montaria libera o Montar
	L.C.pararTudo(0); L.C.base("Repouso", 0); L.assenta = true; recalcular(L)
	if K.ehNoite() then setMod(L, "CacadorNoturno", {vel = CFG.CacadorNoturno.velocidade, esq = CFG.CacadorNoturno.esquiva, dano = CFG.CacadorNoturno.danoFisico}) end
	if L.ia then L.ia.proxima = 0 end
	logc("CONTROLE", L, string.format("CHAMAR: volta do refugio ao lado de %s com vida %d de %d (recupera %.1f/s fora de combate)", jogador.Name, L.vida, L.vidaMax, RF.regenVidaPorS))
	return true
end
PEDIDO.OnServerEvent:Connect(function(jogador, modelo, acao, dados)
	local t = os.clock(); if ultimoPedido[jogador] and t - ultimoPedido[jogador] < 0.1 then return end   -- limite de spam
	ultimoPedido[jogador] = t
	local ok, por = K.pedido(jogador, modelo, acao, dados)
	EVENTO:FireClient(jogador, "Resposta", modelo, acao, ok, por)
end)

-- ------------------------------------------------------------------ IA de DEFESA (guardiao de TESTE, 17/11) [PROPOSTA]
-- Nao existe IA de combate do lobo no projeto: este guardiao e so do place isolado (nao integrado ao jogo principal).
-- Liga com L.ia = {posto = Vector3}. Usa a MESMA percepcao do servidor (L.percebidos: raio, paredes bloqueiam, vegetacao nao)
-- e as MESMAS funcoes das habilidades (energia, recarga, alcance, linha de visao validados igual ao jogador).
-- Sem agressividade permanente: so age quando AMEACADO e volta a "Calmo" depois de IA.calmaSeg sem ameaca. Sem patrulha:
-- parado no posto; depois da ameaca volta andando ao posto. Nao persegue alem de IA.coleira do posto.
-- Ameaca = inimigo PERCEBIDO a <= IA.raioAmeaca, ou se aproximando (>= IA.aproximacao studs/s) a <= IA.raioAlerta,
-- ou que atacou o lobo (L.atacadoPor) e esta percebido. Inimigo atras de parede nao e percebido -> nao gera ameaca.
local IA = CFG.IA_Guardiao
local O_IA = CFrame.new(0, 0, -2.196)       -- gira em volta do meio do corpo (mesmo ponto das curvas)
local function linhaDeVisaoIA(L, a) return visaoInstinto(L, a, partesVegetacao()) end
local function acaoIA(L, acao, dados, motivo)
	local f = ACOES[acao]
	logc("IA", L, string.format("decidiu %s (%s)", acao, motivo))
	L.golpeIA = true                                                          -- 24/12 revisao: vale ate o proximo pedido (ver inocente)
	local ok, por = f(L, dados)
	logc("HABILIDADE", L, string.format("%s pela IA -> %s %s", acao, ok and "executada" or "recusada", por or ""))
	return ok, por
end
local function virarPara(L, p, dt)
	local piv = L.modelo:GetPivot()
	local d = Vector3.new(p.X - piv.Position.X, 0, p.Z - piv.Position.Z); if d.Magnitude < 0.1 then return 0 end
	local fr = Vector3.new(piv.LookVector.X, 0, piv.LookVector.Z).Unit
	local ang = math.atan2(fr:Cross(d.Unit).Y, fr:Dot(d.Unit))
	local passo = math.clamp(ang, -IA.giroGrausS * math.pi / 180 * dt, IA.giroGrausS * math.pi / 180 * dt)
	L.modelo:PivotTo(piv * O_IA * CFrame.Angles(0, passo, 0) * O_IA:Inverse())
	return math.deg(math.abs(ang - passo))
end
task.spawn(function()
	while true do
		local dt = task.wait(IA.intervalo)
		for _, L in pairs(K.lobos) do
			if vivo(L) and L.ia and not L.ia.v2 then          -- 19/11: lobos com a IA estrategica (LoboIA) ficam com ela
				local I = L.ia
				local agora = os.clock()
				local piv = L.modelo:GetPivot().Position
				-- escolhe a ameaca entre os PERCEBIDOS (re-checa distancia e parede a cada tick: a percepcao roda a cada 1 s)
				local melhor, mdist, motivo = nil, math.huge, nil
				for a, v in pairs(L.percebidos) do
					if alvoPermitido(L, a) and linhaDeVisaoIA(L, a) then
						local c, dist = pontoProximo(a, piv)                       -- r5: ameaca medida ate a superficie
						local distPosto = (c - I.posto).Magnitude
						local aprox = (dist > 0.1) and velAlvo(a):Dot(Vector3.new(piv.X - c.X, 0, piv.Z - c.Z).Unit) or 0   -- so o movimento DO ALVO
						local m = nil
						if dist <= IA.raioAmeaca then m = string.format("perto %.1f", dist)
						elseif dist <= IA.raioAlerta and aprox >= IA.aproximacao then m = string.format("aproximando %.1f studs/s a %.1f", aprox, dist)
						elseif L.atacadoPor and L.atacadoPor.alvo == a and agora < L.atacadoPor.ate then m = "atacou o lobo" end
						if m and distPosto <= IA.coleira + IA.raioAmeaca and dist < mdist then melhor, mdist, motivo = a, dist, m end
					end
				end
				if melhor then
					if I.estado ~= "Ameacado" or I.alvo ~= melhor then logc("IA", L, string.format("AMEACADO por %s (%s)", melhor.Name, motivo)) end
					I.estado = "Ameacado"; I.alvo = melhor; I.ultimaAmeaca = agora
				elseif I.estado == "Ameacado" and agora - (I.ultimaAmeaca or 0) > IA.calmaSeg then
					I.estado = "Calmo"; I.alvo = nil; logc("IA", L, "calmo (sem ameaca percebida por " .. IA.calmaSeg .. " s)")
				end
				if L.estado == "Livre" then
					if I.estado == "Ameacado" and I.alvo and alvoPermitido(L, I.alvo) then
						local a = I.alvo; local c, dist = pontoProximo(a, piv)
						local fora = virarPara(L, c, dt)
						local E = L.energia
						local livre = function(n) local r = L.recargas[n]; return not r or agora >= r end
						if livre("UivoAncestral") and E >= UV.energia and not L.mods.UivoAncestral and dist <= IA.uivoAte then
							acaoIA(L, "UivoAncestral", nil, string.format("defesa: buff com ameaca a %.1f", dist))
						elseif dist <= CFG.Basico.Mordida.alcance + 1 and fora <= 25 and livre("Mordida") then
							acaoIA(L, "Mordida", nil, string.format("corpo a corpo %.1f", dist))
						elseif dist > CFG.Basico.Mordida.alcance + 1 and dist <= IA.investidaAte and fora <= 12 and livre("Investida") and E >= IV.energia then
							local d = c - piv; acaoIA(L, "Investida", Vector3.new(d.X, 0, d.Z), string.format("investida %.1f", dist))
						elseif dist >= IA.saltoDesde and dist <= SP.alcanceMax and fora <= 20 and livre("SaltoPredatorio") and E >= SP.energia then
							acaoIA(L, "SaltoPredatorio", a, string.format("salto %.1f", dist))
						end
					elseif I.estado == "Calmo" then
						-- volta ao posto andando (Andar na velocidade do clipe, sem patinar); sem patrulha
						local d = Vector3.new(I.posto.X - piv.X, 0, I.posto.Z - piv.Z)
						if d.Magnitude > IA.voltaPostoDist then
							local fora = virarPara(L, I.posto, dt)
							if fora < 30 then
								L.C.base("Andar", 0.25, L.velMult)
								local p = L.modelo:GetPivot(); L.modelo:PivotTo(p + p.LookVector * math.min(CFG.Movimento.andar * L.velMult * dt, d.Magnitude))
								I.andando = true
							end
						elseif I.andando then I.andando = false; L.C.base("Repouso", 0.3); logc("IA", L, "de volta ao posto") end
					end
				end
			end
		end
	end
end)

-- ------------------------------------------------------------------ seguir o dono a pe (andar/corrida nas velocidades dos clipes)
-- 16/11 (curvas v32, aprovadas pelo usuario): ANDANDO o lobo nao gira mais "no lugar" - anda sempre para a frente e vira
-- descrevendo o arco dos clipes AndarCurvaE/D (giro de 30 graus/s na velocidade do Andar, em volta do ponto O sob o meio do
-- corpo, 2,196 studs a frente do pivo = o mesmo centro usado no Blender). Reto e curva tocam juntos, na mesma fase, com pesos
-- (1-|pc|) e |pc|; o giro aplicado = pc x 30 graus/s x ritmo, entao as patas apoiadas ficam paradas no chao.
-- Dono atras (> 120 graus) com o lobo parado: VirarE/D r2 (90 graus no lugar com as patas girando junto) e depois segue.
-- Corrida: sem clipe de curva ainda (mantem o giro antigo). Numeros [PROPOSTA].
local GIRO_CURVA = math.rad(30)              -- = LOBO_CURVA_GIRO do Blender (rotacao_raiz 36 graus por ciclo de 1,2 s)
local O_CURVA = CFrame.new(0, 0, -2.196)     -- Y_MEIO do rig (frente = -Z)
local GANHO_CURVA, SUAVE_CURVA = 1.6, 3.0     -- pc alvo = ganho x erro de direcao / giro; pc muda no maximo 3/s
local VIRAR_ANG = math.rad(120)
local function pararCurvas(L, fade)
	for _, n in ipairs({"AndarCurvaE", "AndarCurvaD"}) do local f = L.C.faixas[n]; if f and f.IsPlaying then f:Stop(fade or 0.2) end end
	L.pc = 0
end
K.pararCurvas = pararCurvas
local function misturarCurva(L, pc)
	if L.nadando then return end
	local base = L.C.faixas["Andar"]
	if not base then return end
	local pesos = {AndarCurvaE = math.max(pc, 0), AndarCurvaD = math.max(-pc, 0)}
	for n, w in pairs(pesos) do
		local f = L.C.faixa(n); w = math.max(w, 0.001)
		if not f.IsPlaying then
			f:Play(0.15, w, L.velMult)
			if base.Length > 0 and f.Length > 0 then f.TimePosition = (base.TimePosition / base.Length % 1) * f.Length end
		else
			if math.abs(f.WeightTarget - w) > 0.04 then f:AdjustWeight(w, 0.1) end
			if math.abs(f.Speed - L.velMult) > 0.005 then f:AdjustSpeed(L.velMult) end
		end
	end
	local wb = math.max(1 - math.abs(pc), 0.001)
	if math.abs(base.WeightTarget - wb) > 0.04 then base:AdjustWeight(wb, 0.1) end
end
local function virarNoLugar(L, sinal, vel)              -- vel: ritmo do clipe (montaria r4 usa 2,2; a pe 1)
	if L.nadando then                                       -- 10/12: na agua gira nadando (1 s), sem o clipe de patas no chao
		L.virando = true; L.C.base("Andar", 0.3)
		task.spawn(function()
			local feito = 0
			while feito < 1 and L.modelo.Parent and vivo(L) do
				local p = math.min(1 - feito, RS.Heartbeat:Wait()); feito += p
				L.modelo:PivotTo(L.modelo:GetPivot() * O_CURVA * CFrame.Angles(0, math.rad(90) * sinal * p, 0) * O_CURVA:Inverse())
			end
			L.virando = false; L.C.base("Repouso", 0.4)
		end)
		return
	end
	L.virando = true
	local nome = sinal > 0 and "VirarE" or "VirarD"
	local f = L.C.acao(nome, 0.15, vel or 1)
	local feito = false
	-- 24/12 revisao: giro cortado no meio (golpe, queda) gira so o que o corpo ja tinha virado; antes aplicava os 90 graus de uma vez (tranco)
	local cv = LA.clipe(nome); local tG, tIni = cv.quadros / cv.fps, os.clock()
	for _, mk in ipairs(cv.marcadores) do if mk.nome == "GiroCompleto" then tG = mk.t end end
	local function concluir(cortado)
		if feito then return end; feito = true
		local u = cortado == true and math.clamp((os.clock() - tIni) * (vel or 1) / math.max(tG, 0.1), 0, 1) or 1; u = u * u * (3 - 2 * u)
		if L.modelo.Parent then L.modelo:PivotTo(L.modelo:GetPivot() * O_CURVA * CFrame.Angles(0, math.rad(90) * sinal * u, 0) * O_CURVA:Inverse()) end
		f:Stop(0); L.virando = false; L.assenta = true
	end
	f:GetMarkerReachedSignal("GiroCompleto"):Once(function() concluir(false) end)
	f.Stopped:Once(function() concluir(true) end)
	task.delay(f.Length / (vel or 1) + 0.5, concluir)  -- seguranca: nunca fica preso no giro
end
-- 08/12 (lote "jogador a pe junto ao lobo"): o lobo do dono parava com o CENTRO a 6 studs do dono, mas o focinho fica ~7 a
-- frente do centro -> a cabeca do lobo terminava SOBRE o jogador (nome escondido para os outros, toque no jogador pegava o
-- lobo). Corretivo 08/12: a folga e a distancia horizontal do dono ate a PEGADA do lobo (caixa das partes visiveis no espaco
-- do pivo: x +-1,85, z -7,02 focinho .. +6,37 cauda), calculada uma vez por lobo. Vale igual a frente (= ao focinho, como
-- antes), nos flancos (ao lado do corpo) e atras (ate a cauda); antes "radial menos frente" so era real com o dono a frente.
-- Velocidades, clipes, histerese e o resto do seguir ficam iguais.
local function caixaDe(L)
	if L.caixa then return L.caixa end
	local piv = L.modelo:GetPivot(); local c = {x0 = 0, x1 = 0, z0 = 0, z1 = 0}
	for _, p in ipairs(L.modelo:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 0.95 then
			local h = p.Size / 2
			for _, s in ipairs({Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(1, -1, -1),
				Vector3.new(-1, 1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, -1, -1)}) do
				local o = piv:PointToObjectSpace(p.CFrame:PointToWorldSpace(h * s))
				c.x0 = math.min(c.x0, o.X); c.x1 = math.max(c.x1, o.X); c.z0 = math.min(c.z0, o.Z); c.z1 = math.max(c.z1, o.Z)
			end
		end
	end
	L.caixa = c; return c
end
local function frenteDe(L) return -caixaDe(L).z0 end                     -- extensao frontal (focinho = -Z do pivo)
local function folgaDe(L, piv, pos)                                        -- distancia horizontal de pos ate a pegada (0 dentro)
	local c = caixaDe(L); local o = piv:PointToObjectSpace(pos)
	local dx = math.max(c.x0 - o.X, 0, o.X - c.x1); local dz = math.max(c.z0 - o.Z, 0, o.Z - c.z1)
	return math.sqrt(dx * dx + dz * dz)
end
K.frenteDe = frenteDe; K.folgaDe = folgaDe
-- 09/12 [PROVISORIO] lote "Lobo companheiro completo" (so o lobo do dono, a pe): chao, obstaculos, freada e gestos do seguir.
local function plano(v) return Vector3.new(v.X, 0, v.Z) end
local function filtroSeg(L)                                                -- params guardados 1 s por lobo (lista de jogadores/lobos muda pouco)
	local ag = os.clock()
	if not L.fpSeg or ag > L.fpSegT then L.fpSeg = filtroChao(L); L.fpSegT = ag + 1 end
	return L.fpSeg
end
local function chaoSeg(L, p)                                               -- chao perto da altura do lobo (nao pega telhado alto)
	local h = workspace:Raycast(Vector3.new(p.X, p.Y + 5, p.Z), Vector3.new(0, -24, 0), filtroSeg(L))
	return K.agua.ajusta(p, h and h.Position.Y or nil, L)
end
-- poe o lobo no chao: altura e inclinacao pelas patas de tras e da frente (cf = so yaw). Sem chao = mantem a altura.
local function assentar(L, cf, dt)
	local mv = CFG.Movimento; local p = cf.Position; local fr = plano(cf.LookVector).Unit
	if not mv.assentaChao then L.assenta = nil; L.modelo:PivotTo(CFrame.lookAt(Vector3.zero, fr) + p); return end      -- desligado: altura e inclinacao como antes
	local esc = L.esc or 1; local PATA_TRAS, PATA_FRENTE = PATA_TRAS * esc, PATA_FRENTE * esc      -- 20/12: patas no tamanho da idade
	local vao = PATA_FRENTE - PATA_TRAS; local ag = os.clock()
	-- sonda o chao 30 vezes por segundo; entre sondas segue a mesma rampa (custo com varios lobos)
	local ch = L.chao
	if not ch or ag >= ch.t or not ch.yT then
		local yT, yF = chaoSeg(L, p + fr * PATA_TRAS), chaoSeg(L, p + fr * PATA_FRENTE)
		local yM = yT and yF and math.abs(yF - yT) > 0.05 and chaoSeg(L, p + fr * (PATA_TRAS + PATA_FRENTE) / 2)
		-- correndo, a pata estendida alcanca alem do ponto de apoio: se o chao ali passa da linha das patas, levanta aquela ponta
		-- (fim da descida: a traseira ainda esta na rampa quando o corpo ja esta no plano; pe da subida: a dianteira)
		if yT and yF then
			local v = L.segV or 0
			local al = v > 0.5 and mv.alcanceMin + v * mv.alcanceS or 0
			local rT, rF = math.min(al, mv.alcanceTras), math.min(al, mv.alcanceFrente)
			local g0 = (yF - yT) / vao; local sT, sF = 0, 0
			-- x = posicao ao longo do corpo (0 = apoio de tras, vao = apoio da frente): fora e dentro de cada apoio
			local pts = al > 0 and {-rT, -rT / 2, 0.7, 1.4, vao - 1.4, vao - 0.7, vao + rF / 2, vao + rF} or {}
			for _, x in ipairs(pts) do
				local y = chaoSeg(L, p + fr * (PATA_TRAS + x)); local e = y and y - (yT + g0 * x) or 0
				if e > 0.05 and e <= mv.degrau then
					if x > vao / 2 then sF = math.max(sF, e / (x / vao)) else sT = math.max(sT, e / (1 - x / vao)) end
				end
			end
			if math.abs(yF - yT) <= mv.patasDesnivel then yT += sT; yF += sF end
		end
		ch = {t = ag + 0.033, p = p, yT = yT, yF = yF, yM = yM}; L.chao = ch
	end
	local y, alvoP = p.Y, 0
	if ch.yT and ch.yF and math.abs(ch.yF - ch.yT) <= mv.patasDesnivel then
		local g = (ch.yF - ch.yT) / vao; alvoP = math.atan(g)
		local sobe = ch.yM and math.clamp(ch.yM - (ch.yT + ch.yF) / 2, 0, 1.2) or 0         -- lombada/degrau sob a barriga
		y = ch.yT + g * (fr:Dot(p - ch.p) - PATA_TRAS) + sobe + (L.offPiv or 0)
	elseif ch.yT then y = ch.yT + (L.offPiv or 0) end
	L.pitch = (L.pitch or 0) + (alvoP - (L.pitch or 0)) * math.min(1, dt * mv.inclinaRapido)
	local dy = y - p.Y
	local passo = math.clamp(dy, -mv.desce_s * dt, mv.sobe_s * dt)
	L.assenta = math.abs(dy - passo) > 0.03 or math.abs(alvoP - L.pitch) > 0.02
	L.modelo:PivotTo(CFrame.lookAt(Vector3.zero, fr) * CFrame.Angles(L.pitch, 0, 0) + Vector3.new(p.X, p.Y + passo, p.Z))
end
-- espaco livre a frente do focinho (10 vezes por segundo): parede/pedra/tronco barra; rampa e degrau que da para subir nao.
local function livreFrente(L, piv, fr, v)
	local mv = CFG.Movimento
	local cf = CFrame.lookAt(Vector3.zero, fr) * CFrame.Angles(L.pitch or 0, 0, 0) + piv.Position
	local esc = L.esc or 1                                                       -- 20/12: corpo no tamanho da idade
	local o = (cf * CFrame.new(0, 3.2 * esc, -2.2 * esc)); local meio = frenteDe(L) - 2.2 * esc
	local alc = meio + 3 + v * 0.45
	local hit = workspace:Blockcast(o, Vector3.new(2.6 * esc, 2.6 * esc, 0.5), o.LookVector * alc, filtroSeg(L))
	local livre = math.huge
	if hit then
		local q = Vector3.new(hit.Position.X, piv.Position.Y, hit.Position.Z)
		local d = fr:Dot(q - piv.Position); local ponto = piv.Position + fr * d
		local function alto(k) local h = workspace:Raycast(ponto + plano(q - ponto) + fr * k + Vector3.new(0, 30, 0), Vector3.new(0, -60, 0), filtroSeg(L)); return h and h.Position.Y end
		local a, b = alto(-1), alto(0.5)
		local sup = L.nadando and K.agua.superficie(piv.Position)                         -- 10/12: da agua sobe na margem baixa
		if not (a and b and (b - a <= mv.degrau or (sup and b <= sup + CFG.Nado.degrauMargem))) then livre = hit.Distance - meio end
	end
	local pB = piv.Position + fr * (frenteDe(L) + 1)
	local yB = chaoSeg(L, pB)
	local sB = yB and K.agua.superficie(pB); if sB and sB > yB then yB = sB end        -- 10/12: margem alta: conta ate a agua                      -- borda: nao pula sozinho
	if not yB or piv.Position.Y - yB > mv.bordaMax then livre = math.min(livre, 0) end
	return livre
end
-- caminho ate o dono: reto se ha espaco; senao rota do PathfindingService (no maximo 1 conta por segundo por lobo)
local function vistaLivre(L, de, ate)
	local d = ate - de; if d.Magnitude < 2 then return true end
	local lado = plano(d).Unit:Cross(Vector3.yAxis) * 1.4; d = d - d.Unit * 1.5
	for _, k in ipairs({-1, 1}) do
		local h = workspace:Raycast(de + lado * k, d, filtroSeg(L))
		if h and h.Normal.Y < 0.6 then return false end
	end
	return true
end
local function rumo(L, piv, fr, dono, ag)
	local mv = CFG.Movimento; local meio = piv.Position + fr * 2.2
	if ag >= (L.vistaT or 0) then
		L.vistaT = ag + 0.25
		if ag >= (L.rotaForca or 0) and vistaLivre(L, meio + Vector3.new(0, 3, 0), dono) then L.rota = nil
		elseif not L.rotaConta and ag >= (L.rotaT or 0) then
			L.rotaConta = true; L.rotaT = ag + 1
			task.spawn(function()
				local ok, pts = pcall(function()
					local cam = PFS:CreatePath({AgentRadius = mv.rotaRaio, AgentHeight = 6, AgentCanJump = false, WaypointSpacing = 4})
					cam:ComputeAsync(meio + Vector3.new(0, 1, 0), dono)
					return cam.Status == Enum.PathStatus.Success and cam:GetWaypoints() or nil
				end)
				L.rotaConta = false
				if ok and pts and #pts > 1 then L.rota = {pts = pts, i = 2} end
			end)
		end
	end
	local r = L.rota; if not r then return nil end
	while r.i < #r.pts and plano(r.pts[r.i].Position - meio).Magnitude < mv.rotaPerto do r.i += 1 end
	local resta = plano(r.pts[r.i].Position - meio).Magnitude
	for k = r.i, #r.pts - 1 do resta += plano(r.pts[k + 1].Position - r.pts[k].Position).Magnitude end
	return plano(r.pts[r.i].Position - meio), math.max(resta - (frenteDe(L) - 2.2), 0)
end
-- troca de clipe/ritmo so quando muda de verdade: cada AdjustSpeed vai pela rede para todos os jogadores
local function baseSuave(L, clipe, fade, ritmo)
	if L.C.baseNome == clipe and math.abs((L.ritmoApl or -1) - ritmo) < CFG.Movimento.ritmoPasso then return end
	L.ritmoApl = ritmo; L.C.base(clipe, fade, ritmo)
end
local function clipeDe(m, v, L)                                            -- clipe pela velocidade real (acelerando/freando)
	local mv = CFG.Movimento; local c = m
	if c == "Andar" and v > mv.andar * 1.3 * L.velMult then c = "Trote" end
	if c ~= "Corrida" and v > mv.trote * 1.4 * L.velMult then c = "Corrida" end
	if c == "Corrida" and v < mv.trote * 1.4 * L.velMult then c = "Trote" end
	return c
end
-- gestos com o dono parado (so clipes ja aprovados); qualquer movimento, golpe, montaria ou combate interrompe na hora
local function pararGesto(L)
	if L.gesto then
		if L.C.acaoNome == L.gesto.nome and L.gesto.f.IsPlaying then L.gesto.f:Stop(0.2) end
		L.gesto = nil
		if L.C.baseNome == "Sentado" then L.C.base("Repouso", 0.25) end             -- 20/12
	end
	L.calmoDesde = nil
end
local function gestos(L, vDono, ag)
	if not CFG.Gestos.ligado then return end
	if L.nadando or (L.sacodeAte and ag < L.sacodeAte) then return pararGesto(L) end
	if L.seguindo or vDono > 1 then if L.calmoDesde then pararGesto(L) end return end
	if ag < (L.gestoT or 0) then return end
	L.gestoT = ag + 0.1                                                        -- parado: confere 10 vezes por segundo
	local G = CFG.Gestos; local m = L.modelo
	local combate = workspace:GetServerTimeNow() - (m:GetAttribute("UltimoCombate") or -99) < G.semCombate or (L.atacadoPor and ag < L.atacadoPor.ate) or m:GetAttribute("EmAtaque") or m:GetAttribute("Caido")
		or (L.C.acaoNome and (not L.gesto or L.C.acaoNome ~= L.gesto.nome) and L.C.faixas[L.C.acaoNome].IsPlaying)
	if combate then pararGesto(L); return end
	if not L.calmoDesde then L.calmoDesde = ag; L.gestoEm = ag + (L.saudar and 1 or (G.ritmo[L.idade] or G).espera) end
	local rit = G.ritmo[L.idade] or G
	local ped = L.gestoPedido; if ped and ag > ped.ate then L.gestoPedido = nil; ped = nil end   -- 20/12: carinho, comida e gestos do dono
	if K.cuidado and not L.gesto and L.gestoEm - ag > 0 and not L.gestoJeito then L.gestoJeito = true; L.gestoEm = ag + (L.gestoEm - ag) * K.cuidado.ritmo(L) end
	if ped and not L.gesto then L.gestoEm = ag end
	if L.gestoForca and not L.gesto then L.gestoEm = ag end                    -- so teste
	if L.gesto and L.gesto.senta then                                          -- 20/12: senta, fica e levanta
		local g = L.gesto; local t = ag - g.ini
		if g.fase == 1 and t >= 1 then g.fase = 2; L.C.base("Sentado", 0.3)
		elseif g.fase == 2 and t >= 1.6 + g.senta then g.fase = 3; g.nome = "LevantarSentado"; g.f = L.C.acao("LevantarSentado", 0.3); g.t3 = t
		elseif g.fase == 3 and t >= g.t3 + 0.5 and L.C.baseNome == "Sentado" then L.C.base("Repouso", 0.3)
		elseif g.fase == 3 and t >= g.t3 + 1.4 then L.gesto = nil; L.gestoEm = ag + math.random() * (rit.max - rit.min) + rit.min end
	elseif L.gesto then
		if not L.gesto.f.IsPlaying or ag >= L.gesto.ate then
			if L.gesto.f.IsPlaying then L.gesto.f:Stop(0.4) end
			L.gesto = nil; L.gestoEm = ag + math.random() * (rit.max - rit.min) + rit.min
		end
	elseif ag >= L.gestoEm then
		local op = {} for _, g in ipairs(K.cuidado and K.cuidado.lista(L, G.porIdade[L.idade] or G.lista) or G.porIdade[L.idade] or G.lista) do if g.nome ~= L.gestoUlt then table.insert(op, g) end end
		local g = op[math.random(#op)]
		L.gestoJeito = nil
		if ped then g = ped; L.gestoPedido = nil
		elseif L.gestoForca then for _, l in ipairs({G.lista, G.porIdade.Filhote, {{nome = "Saudacao", dur = 3.6}, {nome = "Ganido", dur = 3.6}}}) do for _, x in ipairs(l) do if x.nome == L.gestoForca then g = x end end end; L.gestoForca = nil
		elseif L.saudar then g = {nome = "Saudacao", dur = 3.6}; L.saudar = nil
		elseif L.vida <= (L.vidaMax or CFG.Vida) * G.ferido and L.gestoUlt ~= "Ganido" then g = {nome = "Ganido", dur = 3.6}
		elseif K.cuidado and K.cuidado.comFome(L) and L.gestoUlt ~= "Ganido" and math.random() < 0.5 then g = {nome = "Ganido", dur = 3.6} end   -- 20/12: pede comida
		L.gestoUlt = g.nome
		L.gesto = {nome = g.nome, f = L.C.acao(g.nome, 0.4), ate = ag + (g.dur or 99), senta = type(g.senta) == "number" and g.senta or g.senta and g.senta[1] + math.random() * (g.senta[2] - g.senta[1]), ini = ag, fase = 1}
		logc("GESTO", L, g.nome)
	end
end
K.gestos = gestos; K.pararGesto = pararGesto
-- 09/12: parado a pe com o dono VIVO o corpo nao fica estatico (clipe RepousoVivo); montar, cair e andar pedem a propria
-- base e o trocam sozinhos. Dono morto ou fora: volta ao Repouso.
local function repousoVivo(L, parado)
	local b = L.C.baseNome
	if b ~= "Repouso" and b ~= "RepousoVivo" then return end
	local ch = L.dono and L.dono.Character; local h = ch and ch:FindFirstChildOfClass("Humanoid")
	local donoVivo = h ~= nil and h.Health > 0
	if b == "Repouso" and parado and donoVivo and CFG.RepousoVivo.ligado then L.C.base("RepousoVivo", CFG.RepousoVivo.fade)
	elseif b == "RepousoVivo" and not donoVivo then L.C.base("Repouso", CFG.RepousoVivo.fade) end
end
-- 22/12 teste com 2 jogadores: os lobos de dois donos andando juntos ficavam um dentro do outro (o seguir so via o dono).
local function lado(piv, eA, pB, eB, desempate)                             -- lado (unitario, horizontal) para longe do corpo do outro
	local fr = plano(piv.LookVector).Unit; local dir = fr:Cross(Vector3.yAxis)
	local s = plano(piv.Position + fr * 2.6 * eA - pB.Position) - plano(pB.LookVector).Unit * 2.6 * eB
	local x = s:Dot(dir); if math.abs(x) < 0.3 then x = desempate and 1 or -1 end
	return dir * math.sign(x)
end
local function desviaVizinho(L, piv, dir)                                   -- seguindo: abre a rota quando outro lobo com dono corre colado
	local mv = CFG.Movimento; if not (K.IA2 and K.IA2.folgaCapsulas) then return dir end
	for m, x in pairs(K.lobos) do
		if x ~= L and x.dono and m.Parent then
			local pB = m:GetPivot()
			if plano(pB.Position - piv.Position).Magnitude < 16 then
				local eA, eB = L.esc or 1, x.esc or 1; local f = K.IA2.folgaCapsulas(piv, pB, eA, eB)
				if f < mv.vizinhoDesde then dir = (dir + lado(piv, eA, pB, eB, L.donoUid < (x.donoUid or 0)) * mv.vizinhoPeso * math.clamp(1 - f / mv.vizinhoDesde, 0, 1)).Unit end
			end
		end
	end
	return dir
end
local function solto(L) return vivo(L) and L.estado == "Livre" and L.dono and not L.montada and not L.dashando and not L.ordemFin and not L.deitado and not (L.ia and L.ia.defesa) end
-- 26/12: preso na boca de outro animal. "pode" = ossos onde a boca cabe e a espessura; numero = fica caido e mole por N s (nao anda,
-- nao ataca, nao esquiva; quem prende move o corpo); 0 = solto: volta ao chao e levanta sozinho. So as idades de CFG.Preso.
function K.serPreso(L, quem, seg)
	local m = L.modelo; local P = CFG.Preso and CFG.Preso[m:GetAttribute("Idade") or ""]
	if seg == "pode" then
		if not P or not vivo(L) or L.montada or (L.estado ~= "Livre" and L.estado ~= "Caido") then return nil end
		return P.ossos, P.espessura * (L.esc or m:GetScale())
	elseif seg == 0 then
		if not L.preso then return false end
		L.preso = nil; m:SetAttribute("Agarrado", nil)
		local p = m:GetPivot(); local fr = plano(p.LookVector); fr = fr.Magnitude > 0.05 and fr.Unit or Vector3.zAxis
		L.chao = nil; assentar(L, CFrame.lookAt(p.Position, p.Position + fr), 1); L.assenta = true; L.chao = nil
		return true
	end
	if not P or not vivo(L) or type(seg) ~= "number" or seg <= 0 or seg > 6 then return false end
	L.preso = quem; m:SetAttribute("Agarrado", true)
	K.aplicarEstado({modelo = quem}, m, "queda", seg + 0.5)
	return true
end
local function desencosta(L, d)                                             -- nao empurra para dentro de parede
	local piv = L.modelo:GetPivot(); local fr = plano(piv.LookVector).Unit
	for _, k in ipairs({0.5, 5}) do if workspace:Raycast(piv.Position + fr * k * (L.esc or 1) + Vector3.new(0, 3 * (L.esc or 1), 0), d.Unit * (1.8 * (L.esc or 1) + d.Magnitude), filtroSeg(L)) then return end end
	L.modelo:PivotTo(piv + d); L.assenta = true; L.chao = nil
end
local function separarCompanheiros(dt)
	local F = K.IA2 and K.IA2.folgaCapsulas; if not F then return end
	for m, L in pairs(K.lobos) do
		if solto(L) then
			for n, x in pairs(K.lobos) do
				local xs = x ~= L and x.dono and n.Parent and solto(x)
				if x ~= L and x.dono and n.Parent and (not xs or L.donoUid < x.donoUid) then      -- par de soltos: uma vez; montado/lutando: so este sai
					local cA, cB = m:GetPivot(), n:GetPivot()
					if plano(cA.Position - cB.Position).Magnitude < 16 then
						local eA, eB = L.esc or 1, x.esc or 1; local f = F(cA, cB, eA, eB)
						if f < -0.1 then
							local d = lado(cA, eA, cB, eB, true) * math.min(-f + 0.05, CFG.Movimento.vizinhoVel * dt)
							desencosta(L, d); if xs then desencosta(x, -d) end
						end
					end
				end
			end
		end
	end
end
RS.Heartbeat:Connect(function(dt)
	separarCompanheiros(dt)
	for _, L in pairs(K.lobos) do
		local pode = vivo(L) and L.estado == "Livre" and L.dono and L.dono.Character and L.dono.Character.PrimaryPart and not L.virando and not L.dashando and not L.montada and not L.ordemFin
			and not L.deitado and not (L.ia and (L.ia.defesa or L.ia.descanso))       -- 10/12: defendendo ou descansando
		if not pode or L.parado or (L.sacodeAte and os.clock() < L.sacodeAte) then
			if L.estado == "Refugio" then L.saudar = true end
			pararGesto(L); repousoVivo(L, false); L.rota = nil; L.freV = nil; L.licenca = nil; L.licT = nil
		else
			local piv = L.modelo:GetPivot(); local alvo = L.dono.Character.PrimaryPart.Position
			local agoraS = os.clock(); local medo = L.medoDe and K.idade.esconder(L, alvo); alvo = medo or alvo   -- 20/12: Filhote atras do dono
			piv = CFrame.lookAt(Vector3.zero, plano(piv.LookVector).Unit) + piv.Position       -- so o yaw: a inclinacao volta no assentar
			if not L.offPiv then
				local y0 = chaoSeg(L, piv.Position); local o = y0 and piv.Position.Y - y0 or 0
				L.offPiv = math.abs(o) < 0.6 and o or 0
			end
			local d = Vector3.new(alvo.X - piv.Position.X, 0, alvo.Z - piv.Position.Z)
			local dist = d.Magnitude
			local mv = CFG.Movimento
			local folga = folgaDe(L, piv, alvo)                                 -- espaco real dono->pegada do lobo em qualquer direcao
			-- 08/12 [PROVISORIO] lote curvas: dono vindo de encontro correndo = para antes (margemEncontro s x velocidade de
			-- aproximacao, e o seguir sobe junto: mesma histerese de 3); parado ou se afastando = 5,5/2,5 aprovadas sem mudanca
			local vdH = L.dono.Character.PrimaryPart.AssemblyLinearVelocity; vdH = Vector3.new(vdH.X, 0, vdH.Z)
			local extra = mv.margemEncontro * math.max(0, -vdH:Dot(dist > 0.01 and d.Unit or Vector3.zero))
			local folgaPara = (medo and CFG.Idade.medo.parar or mv.folgaParar) + extra; local segEm = medo and CFG.Idade.medo.seguir or mv.folgaSeguir
			if dist > CFG.Gestos.saudarDist then L.saudar = true end                    -- 20/12: reencontro
			if not medo then gestos(L, vdH.Magnitude, agoraS) end
			local frS = plano(piv.LookVector).Unit
			local dirRota, resta = nil, nil
			if L.seguindo or folga > segEm then dirRota, resta = rumo(L, piv, frS, alvo, agoraS) else L.rota = nil end
			if resta then folga = math.max(folga, resta) end                                -- com parede no meio conta o caminho, nao a reta
			local fim = folga <= folgaPara
			if L.esperaPos and (alvo - L.esperaPos).Magnitude > mv.esperaAndou then L.esperaPos = nil end
			if (folga > segEm + extra and not L.esperaPos) or (L.seguindo and not fim) then
				L.licenca = nil; L.licT = nil
				local dir = (dirRota and dirRota.Magnitude > 0.1) and dirRota.Unit or d.Unit
				if L.seguindo then dir = desviaVizinho(L, piv, dir) end                       -- 22/12: outro companheiro colado
				local fr = Vector3.new(piv.LookVector.X, 0, piv.LookVector.Z).Unit
				local ang = math.atan2(fr:Cross(dir).Y, fr:Dot(dir))       -- + = dono a esquerda
				if not L.seguindo and not medo and math.abs(ang) > VIRAR_ANG and vdH.Magnitude < mv.virarDonoAte and not L.nadando then
					virarNoLugar(L, ang > 0 and 1 or -1)
				else
					-- 08/12 [PROVISORIO] lote "lobo acompanha o dono em curvas": antes so havia Andar (3,02) ate 25 de raio e a
					-- Corrida girava por Lerp andando na direcao do dono (deslizava de lado); com o dono a 16 studs/s o lobo ficava
					-- 14-23 atras e levava 4-6 s para chegar. Agora a marcha sai da folga e do angulo (Movimento.*), Trote/Corrida
					-- andam so para a frente com giro limitado e a passada segue a velocidade real. Andar = curva aprovada (igual).
					-- recomeca do passo se estava parado ou se o seguir ficou suspenso (golpe, salto, giro, ordem) por mais de 0,3 s
					if not L.seguindo or agoraS - (L.segT or 0) > 0.3 then L.segV = mv.andar * L.velMult; L.segMarcha = "Andar" end
					L.segT = agoraS
					L.seguindo = true
					local aa = math.abs(ang); local m = L.segMarcha or "Andar"
					local vDono = vdH:Dot(fr)                                             -- + dono se afastando pela frente; - vindo de encontro
					-- chegada pela velocidade de aproximacao: teto para parar na folga de parada (dono vindo de encontro = freia antes)
					local vCheg = vDono + math.sqrt(2 * mv.frear * math.max(folga - folgaPara, 0))
					local correCabe = vCheg >= mv.corridaMin * mv.corrida                -- galope abaixo de corridaMin ficaria em camera lenta
					if m == "Corrida" then
						if folga < mv.corridaAte or aa > math.rad(mv.corridaAngMax) or not correCabe then m = "Trote" end
					elseif m == "Trote" then
						if folga > mv.corridaDesde and aa <= math.rad(mv.corridaAngEntra) and correCabe then m = "Corrida"
						elseif folga < mv.troteAte and aa < math.rad(mv.troteAng) and vDono < mv.andar * 1.3 then m = "Andar" end
					elseif folga > mv.troteDesde or (aa > math.rad(mv.troteAng) and folga > mv.troteAngFolga) then
						m = "Trote"
					end
					L.segMarcha = m
					local VEL = {Andar = mv.andar, Trote = mv.trote, Corrida = mv.corrida}
					local fator = (m ~= "Andar") and math.clamp(1 - aa / math.rad(120), 0.45, 1) or 1   -- curva fechada = passo menor
					local vAlvo = VEL[m] * fator
					if m == "Corrida" then vAlvo = math.clamp(math.max(vDono, 0) + mv.ganhoAlcance * (folga - mv.folgaCorrida), mv.corridaMin * mv.corrida, mv.corrida) * fator end
					-- dono andando devagar (analogico meio inclinado, lentidao): o trote acompanha a velocidade dele em vez de
					-- alternar andar/trotar a cada segundo; dono parado = trote normal ate a chegada
					if m == "Trote" and vDono > mv.andar * 1.3 then vAlvo = math.clamp(vDono + mv.ganhoAlcance * (folga - mv.folgaTrote), mv.troteMin * mv.trote, mv.trote) * fator end
					-- dono vindo de encontro correndo: o lobo abre para o lado enquanto freia, em vez de ir de focinho nele
					-- (so se o caminho do dono passa perto do lobo: quem passa longe ao lado nao faz o lobo virar para o outro lado)
					local passaA = vdH.Magnitude > 1 and math.abs(plano(d):Cross(vdH.Unit).Y) or 99
					if vDono < -mv.encontroVel and passaA < mv.encontroPassa and aa < math.rad(mv.encontroAng) and folga < mv.encontroDesde and not dirRota then
						L.abre = L.abre or (ang > 0 and -1 or 1)
					elseif not L.abre or vDono > -2 or aa > math.rad(60) or passaA > mv.encontroPassa + 1.5 then L.abre = nil end
					if agoraS >= (L.livreT or 0) then L.livreT = agoraS + 0.1; L.livre = livreFrente(L, piv, fr, L.segV or 0) end
					vAlvo = math.max(math.min(vAlvo, vCheg), mv.andar) * L.velMult
					if L.nadando then vAlvo = math.min(vAlvo, CFG.Nado.vel * L.velMult) end      -- 10/12: nada devagar
					if dirRota then vAlvo = math.min(vAlvo, mv.trote * L.velMult) end
					-- freada firme so quando a velocidade passa do teto de chegada (dono parou de repente ou vem de encontro)
					local frear = (L.nadando or (L.segV and L.segV > vCheg * L.velMult)) and mv.frearForte or mv.frear
					L.segV = (L.segV or vAlvo) + math.clamp(vAlvo - (L.segV or vAlvo), -frear * dt, mv.acel * dt)
					-- obstaculo a frente: freia para parar antes dele; encostado, so gira no lugar procurando a saida
					local barrado = L.livre < mv.livreMin
					if L.livre < math.huge then L.segV = math.min(L.segV, math.max(math.sqrt(2 * mv.frearMax * math.max(L.livre - mv.livreMin, 0)), mv.andar * L.velMult)) end
					local v = L.segV
					local clipe = clipeDe(m, v, L)                                        -- clipe pela velocidade real
					if clipe == "Andar" then v = mv.andar * L.velMult; L.segV = v end
					if not barrado then L.barradoT = nil end
					if barrado then
						-- encostado: pede rota mesmo vendo o dono; sem saida por esperaBarrado s, espera ali ate o dono andar
						L.barradoT = L.barradoT or agoraS; L.rotaForca = agoraS + 2; L.segV = 0
						pararCurvas(L)
						if agoraS - L.barradoT > mv.esperaBarrado then
							L.barradoT = nil; L.seguindo = false; L.segMarcha = nil; L.esperaPos = alvo; L.ritmoApl = nil
							L.C.base("Repouso", 0.35); logc("SEGUIR", L, "sem caminho: espera o dono"); continue
						end
						local gira = aa > math.rad(8)
						baseSuave(L, gira and "Andar" or "Repouso", 0.25, gira and 0.8 or 1)
						local giro = gira and math.clamp(ang, -math.rad(mv.giroBarrado) * dt, math.rad(mv.giroBarrado) * dt) or 0
						assentar(L, piv * O_CURVA * CFrame.Angles(0, giro, 0) * O_CURVA:Inverse(), dt)
						continue
					end
					baseSuave(L, clipe, 0.25, v / VEL[clipe])                             -- passada no ritmo da velocidade: sem patinar
					if clipe == "Andar" then
						local alvoPc = math.clamp(GANHO_CURVA * ang / GIRO_CURVA, -1, 1)
						L.pc = (L.pc or 0) + math.clamp(alvoPc - (L.pc or 0), -SUAVE_CURVA * dt, SUAVE_CURVA * dt)
						misturarCurva(L, L.pc)
						local cf = piv + fr * (v * dt)                                   -- anda so para a frente (sem deslizar de lado)
						cf = cf * O_CURVA * CFrame.Angles(0, L.pc * GIRO_CURVA * L.velMult * dt, 0) * O_CURVA:Inverse()
						assentar(L, cf, dt)
					else
						pararCurvas(L)
						local giroMax = math.rad(clipe == "Corrida" and mv.giroCorrida or mv.giroTrote) * L.velMult
						local passoG = L.abre and L.abre * math.rad(mv.giroTrote) * dt or math.clamp(ang, -giroMax * dt, giroMax * dt)
						local cf = piv * O_CURVA * CFrame.Angles(0, passoG, 0) * O_CURVA:Inverse()
						assentar(L, cf + plano(cf.LookVector).Unit * (v * dt), dt)                  -- so para a frente
					end
				end
			elseif L.seguindo then
				-- 09/12: chegou na folga de parada ainda correndo (dono veio de frente ou parou de repente): antes a velocidade ia a
				-- zero num quadro. Agora freia com a passada (frearForte..frearMax) e abre para o lado do dono; nunca entra nele.
				local v = math.max((L.segV or 0) - math.clamp(((L.segV or 0) ^ 2 / 2 + (L.segV or 0) * extra / mv.margemEncontro) / math.max(folga - mv.freadaFolga, 0.4), mv.frearForte, mv.frearMax) * dt, 0)
				if (L.segV or 0) > mv.andar * 1.3 * L.velMult and v > 1.5 and folga > mv.freadaMin then
					if not L.freV then L.freV = v; logc("SEGUIR", L, string.format("freada de %.1f com folga %.2f", v, folga)) end
					L.segV = v; L.segT = agoraS
					local lp = piv:PointToObjectSpace(alvo)
					if not L.abre and lp.Z < 0 and (vdH.Magnitude > 1 and math.abs(plano(d):Cross(vdH.Unit).Y) or math.abs(lp.X)) < mv.encontroPassa then L.abre = lp.X < 0 and -1 or 1 end
					pararCurvas(L)
					local clipe = clipeDe("Andar", v, L); if clipe == "Andar" then clipe = "Trote" end
					baseSuave(L, clipe, 0.2, math.max(v / (clipe == "Corrida" and mv.corrida or mv.trote), 0.45))
					local giro = (L.abre or 0) * math.rad(mv.giroTrote) * dt * math.min(1, v / mv.trote)
					local cf = piv * O_CURVA * CFrame.Angles(0, giro, 0) * O_CURVA:Inverse()
					local frN = plano(cf.LookVector).Unit
					if agoraS >= (L.livreT or 0) then L.livreT = agoraS + 0.1; L.livre = livreFrente(L, piv, frN, v) end
					assentar(L, cf + frN * ((L.livre or math.huge) > mv.livreMin and v * dt or 0), dt)
				else
					L.seguindo = false; L.segMarcha = nil; L.abre = nil; L.freV = nil; L.segV = nil; L.ritmoApl = nil; L.assenta = true; L.chao = nil
					pararCurvas(L, 0.3); L.C.base("Repouso", 0.35)
				end
			elseif L.licenca then
				-- dono parado DENTRO do corpo: o lobo da alguns passos para a frente, virando para o lado oposto, ate abrir espaco
				local lp = piv:PointToObjectSpace(alvo)
				if agoraS >= (L.livreT or 0) then L.livreT = agoraS + 0.1; L.livre = livreFrente(L, piv, frS, 4) end
				local v = math.max(L.segV or 0, 0) + 8 * dt
				if folga >= mv.licencaAte then v = (L.segV or 0) - 12 * dt end
				v = math.min(v, mv.licencaVel)
				if v < 1 and folga >= mv.licencaAte or agoraS > L.licenca.ate or (L.livre or 9) < mv.livreMin then
					L.licenca = nil; L.licT = nil; L.segV = nil; L.ritmoApl = nil; L.assenta = true; L.chao = nil; L.C.base("Repouso", 0.35)
				else
					L.segV = v; baseSuave(L, "Trote", 0.25, math.max(v / mv.trote, 0.45))
					local giro = lp.Z < -1 and L.licenca.lado * math.rad(mv.giroTrote) * dt * math.min(1, v / 3) or 0
					local cf = piv * O_CURVA * CFrame.Angles(0, giro, 0) * O_CURVA:Inverse()
					assentar(L, cf + plano(cf.LookVector).Unit * (v * dt), dt)
				end
			else
				if folga < mv.licencaEm and vdH.Magnitude < 0.5 and not medo and agoraS > (L.carinhoAte or 0) then   -- 20/12: recebendo carinho ele fica
					L.licT = L.licT or agoraS
					if agoraS - L.licT > mv.licencaEspera then
						local lp = piv:PointToObjectSpace(alvo); pararGesto(L); L.segV = 0
						L.licenca = {lado = lp.X < 0 and -1 or 1, ate = agoraS + 4}; logc("SEGUIR", L, "da licenca ao dono")
					end
				else L.licT = nil end
				if L.assenta then assentar(L, piv, dt) end
				repousoVivo(L, true)
			end
		end
	end
end)

-- ------------------------------------------------------------------ IA ESTRATEGICA (modulo LoboIA, 19/11) [PROPOSTA]
-- Percepcao/plano/locomocao no modulo; EXECUCAO pelas mesmas ACOES do jogador (acaoIA): validacoes iguais.
local function filtroMov(L, extra)
	local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.RespectCanCollide = true
	local lista = {}
	for _, x in pairs(K.lobos) do table.insert(lista, x.modelo) end
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(lista, pl.Character) end end
	for _, x in ipairs(extra or {}) do table.insert(lista, x) end
	p.FilterDescendantsInstances = lista; return p
end
local IA2 = nil
-- 14/12 lote "Lobos vivos na floresta e ovo": pontos do passeio = partes/modelos de lobo do mapa (CFG.Passeio.nomes).
-- Lidos uma vez (o mapa e grande); sem nenhum ponto, tenta de novo depois de 60 s.
local rotaCache, rotaT = nil, -math.huge
local function pontosRota()
	if rotaCache and (#rotaCache > 0 or os.clock() - rotaT < 60) then return rotaCache end
	local nomes = (CFG.Passeio and CFG.Passeio.nomes) or {}; local r = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if (d:IsA("BasePart") or d:IsA("Model")) and not K.lobos[d] then
			for _, n in ipairs(nomes) do
				if d.Name:sub(1, #n) == n then
					local ok, cf = pcall(d.GetPivot, d)
					if ok then
						local perto = false
						for _, q in ipairs(r) do if (Vector3.new(q.X, 0, q.Z) - Vector3.new(cf.X, 0, cf.Z)).Magnitude < 15 then perto = true; break end end
						if not perto then table.insert(r, cf.Position) end
					end
					break
				end
			end
		end
	end
	rotaCache, rotaT = r, os.clock(); log(string.format("[PASSEIO] %d pontos de lobo no mapa", #r))
	return r
end
K.pontosRota = pontosRota
do
	local mod = script:FindFirstChild("LoboIA")
	if mod then
		local ok, r = pcall(require, mod)
		if ok then
			IA2 = r.iniciar({CFG = CFG, lobos = K.lobos, logc = logc, vivo = vivo, alvoValido = alvoValido, alvoPermitido = alvoPermitido,
				protegido = protegido, pontoProximo = pontoProximo, centro = centro, linhaDeVisao = linhaDeVisao,
				visao = function(L, a) return visaoInstinto(L, a, partesVegetacao()) end, velAlvo = velAlvo, chaoY = chaoY,
				filtroMov = filtroMov, misturarCurva = misturarCurva, pararCurvas = pararCurvas, virarNoLugar = virarNoLugar,
				esquivaDesloc = function(L, origem, tipo) return K.esquivaDesloc(L, origem, tipo) end,
				classePorte = function(m) return K.classePorte(m) end, finalizar = function(L, alvo, motivo, enc) return K.finalizar(L, alvo, motivo, enc) end,
				distTronco = function(alvo, p) return K.distTronco(alvo, p) end, troncoAlvo = function(alvo) return K.troncoAlvo(alvo) end,
				boca = function(L) return K.boca(L) end, posOsso = function(m, b) return K.posOsso(m, b) end, contato = function(alvo, pts) return K.contato(alvo, pts) end, patas = function(L) return K.patas(L) end, pontosGolpe = function(L, n) return K.pontosGolpe(L, n) end,
				acao = function(L, n, d, motivo) return acaoIA(L, n, d, motivo) end,
				duracao = function(n) local c = LA.clipe(n); return c.quadros / c.fps end,
				ehLobo = ehLobo, candidatos = candidatos, assentar = assentar, agua = K.agua, noite = (function()                       -- 29/12: rotina (dormir, patrulhar, uivar) pela hora que o jogador ve; o bonus Cacador Noturno segue no relogio antigo (decisao do usuario)
					local h = game:GetService("ReplicatedStorage"):FindFirstChild("HoraDoMundo"); local ok, Hora = pcall(function() return h and require(h) end)
					if not (ok and Hora) then return function() return K.ehNoite() end end
					return function() local t = Hora(); return t > 18.3 or t < 5.7 end
				end)(),                 -- 10/12: lobo selvagem vivo
				pontosRota = pontosRota,                                                                                                              -- 14/12: passeio
				-- 01/12: ordem do dono (aviso ao dono e resultado da ultima finalizacao)
				avisar = function(L, acao, ok, por) if L.dono then EVENTO:FireClient(L.dono, "Resposta", L.modelo, acao, ok, por) end end,
				ultimaFinalizacao = function() return K.ultimaFinalizacao end})
			K.IA2 = IA2; log("LoboIA (IA estrategica) carregada")
		else log("LoboIA falhou: " .. tostring(r)) end
	end
end

-- 20/11 MONTARIA (modulo LoboMontaria, decisoes do usuario 20/11): montado, o seguir acima fica desligado (L.montada)
do
	local mod = script:FindFirstChild("LoboMontaria")
	if mod then
		local ok, r = pcall(function() require(mod).iniciar({K = K, CFG = CFG, logc = logc, vivo = vivo, pararCurvas = pararCurvas, misturarCurva = misturarCurva, virarNoLugar = virarNoLugar, candidatos = candidatos, alvoPermitido = alvoPermitido, patas = patas}) end)
		if not ok then log("LoboMontaria falhou: " .. tostring(r)) end
	end
end

-- ------------------------------------------------------------------ 12/12 lote "Lobo no mapa do jogo" [PROVISORIO]
-- Modelo-base: ServerStorage.LoboAncestral_Modelo (atributo AlturaPivo = altura do pivo acima do chao).
-- Cada jogador recebe o seu lobo ao entrar (ate existir o sistema de domar) e ele some quando o jogador sai.
-- Selvagens: parte "TerritorioLobo" = alcateia de 3; parte "LoboSolitario" = 1 lobo sozinho. Renascem depois de um tempo.
local SS = game:GetService("ServerStorage")
local MAPA = CFG.Mapa or {}
local LIMPAR_ATR = {"EmAtaque", "PlanoIA", "UltimoCombate", "Caido", "CaidoAte", "LentidaoControle", "LentidaoAte", "Mancando",
	"RetiradaDeCombate", "Incapacitado", "Estado", "FinalizacaoDe", "PorteOmbro", "Idade", "Forca", "DecisaoQueda", "Estrangulado", "MordidoPor",
	"NoRefugio", "RefugioAte", "CaidoLado", "Vida", "VidaMax", "DonoUserId", "CavaleiroUserId", "Noite"}
local function modeloBase() return SS:FindFirstChild("LoboAncestral_Modelo") end
K.modeloBase = modeloBase
local function novoLobo(nome, cf)
	local base = modeloBase(); if not base then return nil end
	local m = base:Clone(); m.Name = nome
	for _, k in ipairs(LIMPAR_ATR) do m:SetAttribute(k, nil) end
	m:SetAttribute("AlturaPivo", nil)
	m:PivotTo(cf); m.Parent = AREA
	return m, base:GetAttribute("AlturaPivo") or 0
end
local function noChao(L, pos, olhar, altura)
	local y = chaoY(L, pos) or pos.Y
	local p = Vector3.new(pos.X, y + altura, pos.Z)
	L.modelo:PivotTo(CFrame.lookAt(p, p + olhar))
end
function K.novoSelvagem(cf, nome)
	if not IA2 then return nil end
	local m, alt = novoLobo(nome or "Lobo_Selvagem", cf); if not m then return nil end
	m:SetAttribute("Criatura", true)
	local st = m:FindFirstChild("Assento_Sela", true); local pp = st and st:FindFirstChildOfClass("ProximityPrompt")
	if pp then pp.Enabled = false end                                    -- 14/12: selvagem nao mostra "Montar" (o modelo-base traz o botao)
	local L = registrar(m, nil)
	local f = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z); f = f.Magnitude > 0.01 and f.Unit or Vector3.zAxis
	if K.idade then K.idade.padraoNatural(m, K.idade.sortear()) end             -- 20/12: selvagens variam entre as 3 cores oficiais
	local T = K.idade and K.idade.adulto() or 1; if T ~= 1 then m:ScaleTo(m:GetScale() * T); L.esc = T; L.caixa = nil; L.chao = nil; alt *= T; if L.idade == nil then L.assenta = true end end      -- 29/12: selvagem no tamanho do Adulto
	noChao(L, cf.Position, f, alt)
	IA2.ligar(L, cf.Position); return m, L
end
function K.novaAlcateia(cf, nome)
	if not IA2 then return nil end
	local ms, Ls = {}, {}
	for k, o in ipairs({CFrame.new(0, 0, 0), CFrame.new(-8, 0, 6), CFrame.new(8, 0, 6)}) do
		local m, L = K.novoSelvagem(cf * o, (nome or "Lobo_Alcateia") .. k)
		if m then table.insert(ms, m); table.insert(Ls, L) end
	end
	if #Ls > 0 then IA2.alcateia(Ls, cf) end
	return ms
end

-- lobo do jogador
local function loboDe(uid) for m, L in pairs(K.lobos) do if L.donoUid == uid and m.Parent then return L end end end
local function darLobo(jogador, hrp)
	if loboDe(jogador.UserId) then return end
	local fr = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z); fr = fr.Magnitude > 0.01 and fr.Unit or Vector3.zAxis
	local pos = hrp.Position + hrp.CFrame.RightVector * 6 - fr * 2
	local m, alt = novoLobo("Lobo_Ancestral", CFrame.new(pos)); if not m then return end
	local L = registrar(m, jogador)
	noChao(L, pos, fr, alt)
	local ate = K.refugioAte[jogador.UserId]                                -- voltou ao jogo com o lobo no refugio: o tempo continua
	if ate and ate > agoraS() then
		L.estado = "Retirado"; K.irRefugio(L, "dono voltou ao jogo")
		K.refugioAte[jogador.UserId] = ate; m:SetAttribute("RefugioAte", ate)
	end
	if K.idade then K.idade.doJogador(jogador.UserId, true) end                 -- 20/12: idade e cor natural dos dados
	if K.conquista then K.conquista.aplicar(jogador.UserId) end                -- 18/12: pelagem salva
	logc("CONTROLE", L, "lobo do jogador criado para " .. jogador.Name)
end
K.chocado = K.chocado or {}                                             -- 14/12: uid -> nasceu do ovo (so nesta sessao do servidor)
local function iniciar(jogador)
	if modeloBase() then
		local function comPersonagem(ch)
			local hrp = ch:WaitForChild("HumanoidRootPart", 15)
			if not hrp then return end
			task.wait(1)
			-- 14/12 (regra do usuario: jogador sem animal inicial): o lobo vem so do ovo; quem chocou o ovo recebe o seu de volta
			if CFG.LoboInicial == false and not K.chocado[jogador.UserId] then
				local R = K.refugio                                             -- 14/12 Refugio: o lobo chocado vem dos dados salvos
				if not (R and R.temLobo(jogador, 20)) then return end
			end
			if jogador.Parent == Players and jogador.Character == ch and hrp.Parent then
				darLobo(jogador, hrp)                                            -- saiu na espera: nada
				if K.refugio then K.refugio.aoCriarLobo(jogador) end            -- 1o lobo da sessao vindo dos dados: guardado no Refugio
			end
		end
		jogador.CharacterAdded:Connect(comPersonagem)
		if jogador.Character then task.spawn(comPersonagem, jogador.Character) end
		return
	end
	-- sem modelo-base (place antigo de teste): o lobo da pasta fica com o primeiro jogador
	local m = AREA:FindFirstChild("Lobo_Ancestral")
	if m and not K.lobos[m] then registrar(m, jogador)
	elseif m and K.lobos[m] and K.lobos[m].donoUid == jogador.UserId then K.lobos[m].dono = jogador end   -- 11/12: voltou ao jogo (o tempo do refugio continua)
end
Players.PlayerAdded:Connect(iniciar)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(iniciar, p) end
Players.PlayerRemoving:Connect(function(jogador)
	ultimoPedido[jogador] = nil
	if not modeloBase() then return end
	task.defer(function()                                                   -- depois da montaria descer o cavaleiro
		local L = loboDe(jogador.UserId)
		if L and L.estado == "Retirado" and not K.refugioAte[jogador.UserId] then K.refugioAte[jogador.UserId] = agoraS() + RF.chamarSeg end   -- 24/12 revisao: sair com o lobo caido e voltar nao pula a espera
		if L and L.modelo.Parent then L.modelo:Destroy() end
	end)
end)
K.registrar = registrar

-- territorios dos selvagens
do
	local RENASCE = MAPA.renasceSeg or 90                                  -- [PROVISORIO] tempo para a toca ganhar lobos de novo
	local LIMPA = MAPA.corpoSomeSeg or 15                                  -- corpo do selvagem some depois disto
	local marcas = {}
	local function marcar(p)
		if marcas[p] or not p:IsA("BasePart") then return end
		local tipo = (p.Name == "TerritorioLobo" and "alcateia") or (p.Name == "LoboSolitario" and "solitario") or nil
		if not tipo then return end
		p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1
		marcas[p] = {tipo = tipo, lobos = {}, vazioDesde = -math.huge}
	end
	for _, d in ipairs(workspace:GetDescendants()) do marcar(d) end
	workspace.DescendantAdded:Connect(marcar)
	task.spawn(function()
		task.wait(3)
		while true do
			local n = 0
			for p, M in pairs(marcas) do
				n += 1
				if not p:IsDescendantOf(workspace) then                          -- marcador apagado ou tirado do mapa: leva os lobos dele
					for _, m in ipairs(M.lobos) do if m.Parent then m:Destroy() end end
					marcas[p] = nil
				else
					local vivos = 0
					for i = #M.lobos, 1, -1 do
						local m = M.lobos[i]
						if not m.Parent then table.remove(M.lobos, i)
						elseif (m:GetAttribute("Vida") or 1) <= 0 or m:GetAttribute("Estado") == "Morto" then
							local t = m:GetAttribute("MortoEm")
							if not t then m:SetAttribute("MortoEm", os.clock()) elseif os.clock() - t > LIMPA then m:Destroy(); table.remove(M.lobos, i) end
						else vivos += 1 end
					end
					if vivos == 0 and #M.lobos == 0 then
						if M.vazioDesde == nil then M.vazioDesde = os.clock() end
						if os.clock() - M.vazioDesde >= RENASCE or M.vazioDesde == -math.huge then
							local ok, r = pcall(function()
								if M.tipo == "alcateia" then
									local ms = K.novaAlcateia(p.CFrame, "Lobo_Alcateia")
									if ms and K.guardarNinho and K.ninhoPos and (p.Position - K.ninhoPos).Magnitude < 60 then for _, m in ipairs(ms) do K.guardarNinho(m) end end      -- 26/12
									return ms
								end
								local m = K.novoSelvagem(p.CFrame, "Lobo_Solitario"); return m and {m} or nil
							end)
							if ok and r and #r > 0 then M.lobos = r; M.vazioDesde = nil; log("[MAPA] " .. M.tipo .. " nasceu em " .. tostring(p.Position))
							elseif not ok then log("[MAPA] falhou: " .. tostring(r)); M.vazioDesde = os.clock() end
						end
					elseif vivos > 0 then M.vazioDesde = nil end
				end
			end
			task.wait(n > 0 and 2 or 5)
		end
	end)
		-- 14/12 lote "Lobos vivos na floresta e ovo" [PROVISORIO]: NINHO guardado pela alcateia. Fica na parte "NinhoLobo" ou, sem
		-- ela, ao lado da primeira toca de alcateia. Cada jogador pega 1 ovo; o ninho volta para ele em CFG.Ninho.voltaSeg (oficial
		-- 30-60 min). Com lobo selvagem vivo perto, nao deixa pegar. O ovo choca (RemoteEvent LoboOvo "chocar") e nasce o lobo adulto.
		local NI = CFG.Ninho
		if NI and NI.ligado then
			local RE = Rep:FindFirstChild("LoboOvo") or Instance.new("RemoteEvent"); RE.Name = "LoboOvo"; RE.Parent = Rep
			local voltaAte, chocando = {}, {}
			local MARROM, OSSO = Color3.fromRGB(92, 70, 48), Color3.fromRGB(214, 206, 188)
			local function parte(pai, nome, tam, cf, cor, mat)
				local q = Instance.new("Part"); q.Name = nome; q.Size = tam; q.CFrame = cf; q.Color = cor; q.Material = mat or Enum.Material.Wood
				q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false; q.CastShadow = true; q.Parent = pai; return q
			end
			local function ovoParte(pai, cf, k)
				k = k or 1
				local o = parte(pai, "Ovo", Vector3.new(1.5, 2, 1.5) * k, cf, OSSO, Enum.Material.Marble)
				local me = Instance.new("SpecialMesh"); me.MeshType = Enum.MeshType.Sphere; me.Parent = o
				for i = 1, 5 do                                                   -- pintas escuras
					local a = i * 1.26
					local pt = parte(o, "Pinta", Vector3.new(0.32, 0.32, 0.12) * k, cf * CFrame.Angles(0, a, 0) * CFrame.new(0, (i % 3 - 1) * 0.45 * k, -0.72 * k), Color3.fromRGB(70, 66, 62), Enum.Material.SmoothPlastic)
					local mp = Instance.new("SpecialMesh"); mp.MeshType = Enum.MeshType.Sphere; mp.Parent = pt
				end
				return o
			end
			local function chao(pos)
				local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
				local ex = {AREA}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
				rp.FilterDescendantsInstances = ex
				local r = workspace:Raycast(pos + Vector3.new(0, 30, 0), Vector3.new(0, -90, 0), rp)
				return r and r.Position.Y or pos.Y
			end
			local function lugar()
				for _, d in ipairs(workspace:GetDescendants()) do if d.Name == NI.marcador and d:IsA("BasePart") then d.Transparency = 1; d.CanCollide = false; return d.Position end end
				for p, Mk in pairs(marcas) do if Mk.tipo == "alcateia" then return (p.CFrame * CFrame.new(0, 0, -10)).Position end end
			end
			task.spawn(function()
				local pos; for _ = 1, 30 do pos = lugar(); if pos then break end; task.wait(2) end
				if not pos then log("[NINHO] sem toca de alcateia nem parte NinhoLobo: sem ninho"); return end
				local y = chao(pos); local base = CFrame.new(pos.X, y, pos.Z)
				-- 26/12 (usuario: "o certo seria um ninho do animal no bioma"): o mesmo ninho trancado e o mesmo ovo do Refugio
				local Bi = require(game:GetService("ServerScriptService"):WaitForChild("Refugio_Biomas"))
				local m, forro = Bi.Ninhos.folhas(workspace, base.Position); m.Name = "Ninho_LoboAncestral"
				for _, d in ipairs(m:GetChildren()) do if d.Name == "GalhoColisao" then d.CanQuery = true end end   -- 26/12: o chao do lobo ve a coroa (na briga pisa em cima, nao por dentro)
				local ovo = Bi.Ovo.parado(m, "Ovo", forro, "lobo", 0.6)
				local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Pegar ovo"; pr.ObjectText = "Ovo de Lobo Ancestral"
				pr.HoldDuration = 1.5; pr.MaxActivationDistance = NI.pegarDist; pr.RequiresLineOfSight = false; pr.Parent = ovo
				K.ninho = m; K.ninhoPos = base.Position
				-- 26/12 lote "Ninhos dificeis": alcateia do ninho mais resistente
				function K.guardarNinho(mod)
					local L = K.lobos[mod]; if not L or L.dono or not NI.guardaVida then return end
					L.vidaMax = NI.guardaVida; L.vida = NI.guardaVida; mod:SetAttribute("VidaMax", L.vidaMax); mod:SetAttribute("Vida", L.vida); mod:SetAttribute("GuardaNinho", true); L.idDano = NI.guardaDano or L.idDano; K.recalcular(L)
				end
				for mod, L in pairs(K.lobos) do if not L.dono and (mod:GetPivot().Position - K.ninhoPos).Magnitude < 60 then K.guardarNinho(mod) end end
				
				local function alarme(plr)
					local ch = plr.Character; if not ch then return end
					local function soar(L) if L.ia then L.ia.alarme = {alvo = ch, ate = os.clock() + NI.alarmeSeg, lim = NI.alarmeLim}; if K.IA2 and K.IA2.sofreu then pcall(K.IA2.sofreu, L) end end
						K.setMod(L, "Alarme", {vel = NI.alarmeVel}); task.delay(NI.alarmeSeg, function() if L.modelo.Parent then K.setMod(L, "Alarme", nil) end end) end
					local n = 0
					for mod, L in pairs(K.lobos) do if not L.dono and vivo(L) and (mod:GetPivot().Position - K.ninhoPos).Magnitude <= NI.alarmeRaio then n += 1; soar(L) end end
					log(string.format("[NINHO] alarme: %d lobos cacam %s", n, plr.Name))
					if n < NI.reforcoMin then                 -- a alcateia volta da caca: chega pelo lado oposto ao do ladrao, em terra firme
						local hrp = ch:FindFirstChild("HumanoidRootPart"); local d = hrp and Vector3.new(K.ninhoPos.X - hrp.Position.X, 0, K.ninhoPos.Z - hrp.Position.Z) or Vector3.zAxis; d = d.Magnitude > 1 and d.Unit or Vector3.zAxis
						-- tres lados ao mesmo tempo (cerco): em cada setor, de preferencia fora da vista do ladrao (atras de arvore ou de um morro)
						local ms, Ls = {}, {}; local olho = hrp and hrp.Position + Vector3.new(0, 3, 0)
						for k = 0, 2 do
							local melhor, nota
							for i = 0, 20 do
								local v = CFrame.Angles(0, math.rad(k * 120 + (i % 7 - 3) * 16), 0):VectorToWorldSpace(d); local q = K.ninhoPos + v * (NI.reforcoDist + 13 * (i // 7))
								local h = workspace:Raycast(q + Vector3.new(0, 90, 0), Vector3.new(0, -170, 0))
								if h and h.Material ~= Enum.Material.Water and h.Normal.Y > 0.8 and math.abs(h.Position.Y - K.ninhoPos.Y) < 25 and h.Instance == workspace.Terrain then
									local alvo = h.Position + Vector3.new(0, 4, 0); local t = (olho and workspace:Raycast(olho, alvo - olho) and 0 or 100) + i; if not nota or t < nota then melhor, nota = h.Position, t end
								end
							end
							if melhor then local mod, L = K.novoSelvagem(CFrame.lookAt(melhor, Vector3.new(K.ninhoPos.X, melhor.Y, K.ninhoPos.Z)), "Lobo_Reforco" .. (k + 1)); if mod then table.insert(ms, mod); table.insert(Ls, L) end end
						end
						if #ms > 0 then
							IA2.alcateia(Ls)
							for i, mod in ipairs(ms) do K.guardarNinho(mod); local L = Ls[i]; if L.ia then L.ia.casa = K.ninhoPos; L.ia.posto = K.ninhoPos end; soar(L) end
							log("[NINHO] a alcateia voltou da caca: " .. #ms .. " lobos")
							task.spawn(function()                                              -- passado o alarme e sem ninguem por perto, vao embora
								task.wait(NI.alarmeSeg + 15)
								while true do
									local perto = false; for _, pl in ipairs(Players:GetPlayers()) do local r = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart"); if r then for _, mod in ipairs(ms) do if mod.Parent and (mod:GetPivot().Position - r.Position).Magnitude < 160 then perto = true end end end end
									if not perto then for _, mod in ipairs(ms) do if mod.Parent then mod:Destroy() end end return end
									task.wait(5)
								end
							end)
						end
					end
				end
				-- o ovo so fica com o jogador depois de escapar
				local function vigiarFuga(plr)
					local uid = plr.UserId; local ch = plr.Character; local hum = ch and ch:FindFirstChildOfClass("Humanoid"); local r = ch and ch:FindFirstChild("HumanoidRootPart"); if not (hum and r) then return end
					while plr.Parent and plr:GetAttribute("OvoLoboCarregado") do
						if hum.Health <= 0 or not r.Parent then
							if K.refugio and K.refugio.perderOvo and K.refugio.perderOvo(plr) then voltaAte[uid] = nil; plr:SetAttribute("NinhoLoboVolta", nil) end
							return
						end
						if plr:GetAttribute("NoRefugioPessoal") or Vector3.new(r.Position.X - K.ninhoPos.X, 0, r.Position.Z - K.ninhoPos.Z).Magnitude > NI.salvoDist then log("[NINHO] " .. plr.Name .. " escapou com o ovo"); return end
						task.wait(0.25)
					end
				end
				K.alarmeNinho = alarme
				log(string.format("[NINHO] criado em %.0f, %.0f, %.0f", pos.X, y, pos.Z))
				local function guardado()
					for _, L in pairs(K.lobos) do
						if not L.dono and vivo(L) and (L.modelo:GetPivot().Position - ovo.Position).Magnitude <= NI.guardaRaio then return L end
					end
				end
				task.spawn(function()
					while m.Parent do
						local g = guardado() ~= nil
						if m:GetAttribute("Guardado") ~= g then m:SetAttribute("Guardado", g); pr.ActionText = g and "Os lobos protegem o ovo" or "Pegar ovo" end
						task.wait(1)
					end
				end)
				pr.Triggered:Connect(function(plr)
					local uid = plr.UserId; local agora = agoraS()
					local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
					local por = nil
					if (voltaAte[uid] or 0) > agora then por = "ja pegou (volta em " .. math.floor(voltaAte[uid] - agora) .. " s)"
					elseif guardado() then por = "guardado por " .. guardado().modelo.Name
					elseif not hrp or (hrp.Position - ovo.Position).Magnitude > NI.pegarDist + 3 then por = "longe"
					elseif plr:GetAttribute("OvoLobo") or chocando[uid] then por = "ja tem um ovo"
					elseif loboDe(uid) then por = "ja tem lobo"
					elseif K.refugio then por = K.refugio.bloqueioOvo(plr) end      -- 14/12 Refugio: dados carregados, sem ovo nem lobo guardado
					if por then log("[NINHO] " .. plr.Name .. " nao pegou: " .. por); return end
					voltaAte[uid] = agora + NI.voltaSeg[1] + math.random() * (NI.voltaSeg[2] - NI.voltaSeg[1])
					plr:SetAttribute("NinhoLoboVolta", voltaAte[uid])
					if K.refugio and K.refugio.ovoPego then K.refugio.ovoPego(plr) end   -- 15/12 lote 3: missao "pegar o ovo sem ser pego" (antes de receber)
					if K.refugio then K.refugio.receberOvo(plr, voltaAte[uid]) else plr:SetAttribute("OvoLobo", 1) end   -- 14/12: o ovo vai ao Refugio
					log(string.format("[NINHO] %s pegou o ovo (ninho volta para ele em %.0f min)", plr.Name, (voltaAte[uid] - agora) / 60))
					alarme(plr); task.spawn(vigiarFuga, plr)
				end)
			end)
			Players.PlayerAdded:Connect(function(plr) local v = voltaAte[plr.UserId]; if v then plr:SetAttribute("NinhoLoboVolta", v) end end)
			K.ninhoVoltaDe = function(uid, v) voltaAte[uid] = v; local pl = Players:GetPlayerByUserId(uid); if pl then pl:SetAttribute("NinhoLoboVolta", v) end end   -- 14/12: vem dos dados salvos
			K.ninhoReset = function(uid) voltaAte[uid] = nil; for _, pl in ipairs(Players:GetPlayers()) do if pl.UserId == uid then pl:SetAttribute("NinhoLoboVolta", nil) end end end
			-- chocar: o ovo aparece ao lado do jogador, treme chocarSeg e racha; nasce o lobo adulto dele
			RE.OnServerEvent:Connect(function(plr, acao)
				if acao ~= "chocar" then return end
				local uid = plr.UserId
				local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
				if not plr:GetAttribute("OvoLobo") or chocando[uid] or loboDe(uid) or not hrp or not hum or hum.Health <= 0 then return end
				chocando[uid] = true; plr:SetAttribute("OvoLobo", nil); plr:SetAttribute("OvoChocaAte", agoraS() + NI.chocarSeg)
				local fr = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z); fr = fr.Magnitude > 0.01 and fr.Unit or Vector3.zAxis
				local p = hrp.Position + fr * 5
				local cf = CFrame.lookAt(Vector3.new(p.X, chao(p) + 1.6, p.Z), Vector3.new(hrp.Position.X, chao(p) + 1.6, hrp.Position.Z))
				local m = Instance.new("Model"); m.Name = "OvoChocando_" .. uid
				local o = ovoParte(m, cf, 1.6); m.PrimaryPart = o; m.Parent = workspace
				log("[OVO] " .. plr.Name .. " choca o ovo")
				task.spawn(function()
					local t0 = os.clock(); local ok = true
					while os.clock() - t0 < NI.chocarSeg do
						if plr.Parent ~= Players then ok = false; break end
						local k = (os.clock() - t0) / NI.chocarSeg                    -- treme mais perto de nascer
						local ang = math.sin(os.clock() * (10 + 20 * k)) * math.rad(4 + 14 * k)
						m:PivotTo(cf * CFrame.Angles(0, 0, ang))
						task.wait(0.05)
					end
					if ok then                                                    -- casca racha: pedacos caem e somem
						for i = 1, 7 do
							local a = i / 7 * math.pi * 2
							local q = Instance.new("Part"); q.Name = "Casca"; q.Size = Vector3.new(0.7, 0.5, 0.15); q.Color = OSSO; q.Material = Enum.Material.Marble
							q.CFrame = cf * CFrame.Angles(0, a, 0) * CFrame.new(0, (i % 3) * 0.5, -0.9); q.CanCollide = true; q.CanQuery = false; q.CanTouch = false
							q.AssemblyLinearVelocity = (cf * CFrame.Angles(0, a, 0)).LookVector * -9 + Vector3.new(0, 12, 0); q.Parent = workspace
							game:GetService("Debris"):AddItem(q, 3)
						end
					end
					m:Destroy(); chocando[uid] = nil; plr:SetAttribute("OvoChocaAte", nil)
					if not ok then return end
					local h2 = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
					if not h2 then plr:SetAttribute("OvoLobo", 1); log("[OVO] " .. plr.Name .. " sem personagem: ovo volta"); return end
					K.chocado[uid] = true
					darLobo(plr, h2)
					local L = loboDe(uid)
					if L then                                                     -- nasce onde estava o ovo, olhando o dono
						local pv = L.modelo:GetPivot().Position; local alt = pv.Y - chao(pv)
						local q = Vector3.new(cf.X, chao(cf.Position) + alt, cf.Z)
						L.modelo:PivotTo(CFrame.lookAt(q, Vector3.new(h2.Position.X, q.Y, h2.Position.Z)))
					end
					log("[OVO] nasceu o lobo de " .. plr.Name)
				end)
			end)
		end
end

-- 14/12 lote "Refugio com portal" [PROVISORIO]: arvore-portal, clareira de cada jogador, ovo chocando la, pedra de chamado e
-- dados salvos (DataStore). Modulo proprio do Lobo (o modulo comum da mochila nao foi tocado).
do
	local RP = CFG.RefugioPortal
	local mod = script:FindFirstChild("LoboRefugio")
	if RP and RP.ligado and mod then
		local okR, R = pcall(require, mod)
		if okR then
			K.refugio = R
			local mq, mpel = script:FindFirstChild("ConquistaPelagem"), script:FindFirstChild("Pelagens")   -- 18/12 lote "Conquistar as skins do lobo"
			if RP.pelagens and mq and mpel then
				local okQ, e = pcall(function() local q = require(mq); q.iniciar({R = R, K = K, cfg = RP.pelagens, log = log, loboDe = loboDe, Pelagens = require(mpel)}); K.conquista = q end)
				if not okQ then log("[PELAGEM] modulo falhou: " .. tostring(e)) end
			end
			if K.idade then K.idade.iniciar({R = R, K = K, log = log, loboDe = loboDe}) end   -- 20/12
			if K.cuidado then K.cuidado.iniciar({R = R, K = K, log = log, loboDe = loboDe, avise = function(p, m, t, a, b) EVENTO:FireClient(p, "Cuidado", m, t, a, b) end}) end   -- 20/12 lote "Cuidar do lobo"
			local okI, e = pcall(R.iniciar, {K = K, CFG = CFG, log = log, darLobo = darLobo, loboDe = loboDe, noChao = noChao})
			if not okI then log("[REFUGIO] iniciar falhou: " .. tostring(e)); K.refugio = nil end
			local mm = script:FindFirstChild("MissoesMenu")                         -- 18/12 lote "Menu com abas e missoes"
			if okI and mm then
				local okM, e2 = pcall(function() local s = require(mm); s.iniciar({R = R, Q = K.conquista, RP = RP, log = log}); K.missoes = s end)
				if not okM then log("[MISSOES] modulo falhou: " .. tostring(e2)) end
			end
		else log("[REFUGIO] modulo falhou: " .. tostring(R)) end
	end
end

-- ------------------------------------------------------------------ gancho de TESTE (so Studio; ServerStorage nao replica)
-- usa exatamente K.pedido / K.receberDano / K.morrer; nao ha atalho que pule a validacao
if RS:IsStudio() then
	local bf = game.ServerStorage:FindFirstChild("LoboKitTeste") or Instance.new("BindableFunction")
	bf.Name = "LoboKitTeste"; bf.Parent = game.ServerStorage
	local function umLobo(m) if m then return K.lobos[m] end for _, x in pairs(K.lobos) do if x.modelo.Name == "Lobo_Ancestral" and x.modelo.Parent then return x end end end
	bf.OnInvoke = function(cmd, a, b, c, d)
		local jogador = Players:GetPlayers()[1]
		if cmd == "pedido" then local L = umLobo(c); return K.pedido(jogador, L and L.modelo, a, b)
		elseif cmd == "pedidoDe" then return K.pedido(a, b, c, d)                              -- (jogador, modelo, acao): testes com 2 jogadores
		elseif cmd == "pedidoOutro" then local L = umLobo(); return K.pedido("outro", L and L.modelo, a, b)
		elseif cmd == "estado" then
			local L = umLobo(a); if not L then return {existe = false} end
			local fontes = {} for k in pairs(L.mods) do table.insert(fontes, k) end
			local lg = {} for i = math.max(1, #K.log - (b or 8) + 1), #K.log do table.insert(lg, K.log[i]) end
			return {existe = true, ativo = L.ativo, estado = L.estado, energia = L.energia, vida = L.vida, velMult = L.velMult, esquiva = L.esquiva,
				danoMult = L.danoMult, bonus = table.concat(fontes, ","), noite = K.ehNoite(), pos = L.modelo:GetPivot().Position,
				ultimoDano = K.ultimoDano, ultimaInvestida = K.ultimaInvestida, ultimoSalto = K.ultimoSalto, revelados = K.ultimosRevelados,
				presa = (L.presa and os.clock() < L.presa.ate) and L.presa.alvo.Name or nil, recargaSalto = L.recargas.SaltoPredatorio and (L.recargas.SaltoPredatorio - os.clock()) or nil,
				cadeia = L.saltoCadeiaAte and (L.saltoCadeiaAte - os.clock()) or nil, pegadas = K.ultimasPegadas, ninho = K.ultimaPistaNinho, log = lg}
		elseif cmd == "danoDe" then local L = K.lobos[a]; return L and K.receberDano(L, b, c)   -- 15/12 lote 2: dano com origem (a = modelo, c = quem bateu)
		elseif cmd == "cuida" then return K.cuidado and K.cuidado.teste(jogador, a, b, c, d)   -- 20/12 teste: lote "Cuidar do lobo"
		elseif cmd == "dano" then
			local L = umLobo(); local r = {acertou = 0, esquivou = 0, morto = 0}
			for _ = 1, b or 1 do local x = K.receberDano(L, a); r[x] += 1 end
			return r
		elseif cmd == "morrer" then K.morrer(umLobo(a)); return true
		elseif cmd == "reviverTeste" then return K.reviver(umLobo(a), b)                  -- 11/12 teste: reviver sem pocao (item nao existe)
		elseif cmd == "refugioAdiantar" then local L = umLobo(a); K.refugioAte[L.donoUid or 0] = agoraS(); return true   -- 11/12: so o tempo
		elseif cmd == "montar" then local L = umLobo(a); if K.montar then K.montar(L, b) end; return L.mont and L.mont.fase   -- 11/12 teste
		elseif cmd == "refugio" then local L = umLobo(a)                                -- 11/12 teste: estado do refugio
			return {estado = L.estado, vida = L.vida, fase = L.mont and L.mont.fase, ate = K.refugioAte[L.donoUid or 0] and (K.refugioAte[L.donoUid or 0] - agoraS()), dono = L.dono and L.dono.Name, rec = L.recuperando}
		elseif cmd == "reviver" then local L = umLobo(); L.vida = L.vidaMax; L.estado = "Livre"; L.modelo:SetAttribute("Estado", nil); L.C.pararTudo(0); L.C.base("Repouso", 0); recalcular(L)
			if K.ehNoite() then setMod(L, "CacadorNoturno", {vel = CN.velocidade, esq = CN.esquiva, dano = CN.danoFisico}) end; return true
		elseif cmd == "recargas" then local L = umLobo(c); L.recargas = {}; L.energia = CFG.Energia.max; L.saltoCadeiaAte = nil; return true   -- 17/11: zera tambem a janela do encadeado
		elseif cmd == "flag" then K[a] = b; return true                                    -- ex.: ("flag", "percepcaoSemDono", false) = comportamento antigo
		elseif cmd == "clonarIA" then                                                       -- guardiao de TESTE sem dono, com IA de defesa
			local L0 = umLobo(); if not L0 then return nil end; local m2 = L0.modelo:Clone(); m2.Name = b or "Lobo_Guardiao"; m2.Parent = AREA; m2:PivotTo(a)
			local L2 = registrar(m2, nil); L2.ia = {posto = a.Position, estado = "Calmo", dists = {}}; logc("IA", L2, "guardiao de teste criado (sem dono)"); return m2
		elseif cmd == "clonarIA2" then                                                      -- 19/11: lobo sem dono com a IA ESTRATEGICA
			if not IA2 then return nil end
			local L0 = umLobo(); if not L0 then return nil end; local m2 = L0.modelo:Clone(); m2.Name = b or "Lobo_IA"; m2.Parent = AREA; m2:PivotTo(a)
			for _, k in ipairs({"EmAtaque", "PlanoIA", "UltimoCombate", "Caido", "CaidoAte", "LentidaoControle", "LentidaoAte", "Mancando",
				"RetiradaDeCombate", "Incapacitado", "Estado", "FinalizacaoDe", "PorteOmbro", "Idade", "Forca", "DecisaoQueda", "Estrangulado", "MordidoPor"}) do m2:SetAttribute(k, nil) end
			local L2 = registrar(m2, nil); IA2.ligar(L2, a.Position); return m2
		elseif cmd == "alcateia" then                                                       -- 11/12: 3 lobos sem dono em alcateia (a = onde, b = nome)
			if not IA2 then return nil end
			local ms, Ls = {}, {}
			for k, o in ipairs({CFrame.new(0, 0, 0), CFrame.new(-8, 0, 6), CFrame.new(8, 0, 6)}) do
				local m2 = bf:Invoke("clonarIA2", a * o, (b or "Lobo_Alcateia") .. k); table.insert(ms, m2); table.insert(Ls, K.lobos[m2])
			end
			IA2.alcateia(Ls, a); return ms
		elseif cmd == "ref" then                                                  -- 14/12 teste do Refugio: a = subcomando
			local R = K.refugio; if not R then return "sem refugio" end
			local pl = c or jogador
			if a == "pedra" then return R.darPedra(pl)
			elseif a == "ovo" then if R.bloqueioOvo(pl) then return false, R.bloqueioOvo(pl) end; R.receberOvo(pl); return true   -- como pegar no ninho
			elseif a == "perderOvo" then return R.perderOvo(pl)                  -- 26/12
			elseif a == "falhar" then R.falhar = b or 0; return R.falhar
			elseif a == "atraso" then R.atraso = b or 0; return R.atraso
			elseif a == "pendente" then local p = R.pendentes[pl.UserId]; return p and {v = p.d.v, lobo = p.d.lobo, ovo = p.d.ovo ~= nil, pedra = p.d.pedra, sujo = p.sujo} or false
			elseif a == "fimOvo" then local reg = R.dados[pl.UserId]; if reg and reg.d.ovo then reg.d.ovo.fim = workspace:GetServerTimeNow() + (b or 0) end; return reg and reg.d.ovo ~= nil
			elseif a == "dados" then local reg = R.dados[pl.UserId]; return reg and {carregado = reg.carregado, v = reg.d.v, ovo = reg.d.ovo and reg.d.ovo.fim, lobo = reg.d.lobo, pedra = reg.d.pedra, ninho = reg.d.ninhoVolta, sujo = reg.sujo, dentro = R.dentro[pl.UserId] ~= nil, memoria = R.memoria ~= nil}
			elseif a == "memoria" then return R.memoria and R.memoria["u_" .. pl.UserId]
			-- 15/12 lote 2 (regioes): prog = progresso; ovoRegiao = ovo carregado de outra regiao (b); missao = cumpre a missao de b
			elseif a == "prog" then local reg = R.dados[pl.UserId]; return reg and {regioes = reg.d.regioes, missoes = reg.d.missoes, abates = reg.d.abates, guardados = reg.d.guardados, ovo = reg.d.ovo, v = reg.d.v, falta = R.falta(pl.UserId, b or "floresta"), sujo = reg.sujo, tarefas = reg.d.tarefas, itens = reg.d.itens, pecas = reg.d.pecas}
			elseif a == "ovoRegiao" then local reg = R.dados[pl.UserId]; if not reg or reg.d.ovo then return false end; reg.d.ovo = {carregando = true, regiao = b}; pl:SetAttribute("OvoLoboCarregado", true); R.atualizarOvo(pl.UserId); return true
			elseif a == "missao" then return R.cumprirMissao(pl, b, "teste")
			elseif a == "colocar" then return R.colocarOvo(pl)
			-- 15/12 lote 3: item (b = nome, d = quantidade), tarefa (b, d = lugar), fabricar, checar (mundo agora), perseguir (b = modelo do lobo)
			elseif a == "item" then return R.darItem(pl.UserId, b, d or 1, "teste")
			elseif a == "tarefa" then return R.marcarTarefa(pl, b, d)
			elseif a == "fabricar" then return R.fabricar(pl)
			elseif a == "colocarBancada" then return R.colocarNaBancada(pl)   -- 15/12 lote 3 r2: o mesmo que segurar E na bancada
			elseif a == "checar" then return R.checarMundo(pl)
			elseif a == "perseguir" then local L = K.lobos[b]; if L and L.ia then L.ia.alvo = pl.Character end; return R.perseguido(pl)
			elseif a == "ovoPegoTeste" then local L = K.lobos[b]; if not (L and L.ia) then return "sem ia" end   -- alvo e checagem no mesmo instante
				local old = L.ia.alvo; L.ia.alvo = pl.Character; local r = R.ovoPego(pl); L.ia.alvo = old; return r
			elseif a == "usarMemoria" then if RS:IsStudio() then R.usarMemoria(); return true end; return false
			-- 17/12 lote "Teste de falha dos dados": gaveta so de teste do DataStore de verdade (so no Studio)
			elseif a == "usarTeste" then return R.usarTeste()
			elseif a == "gaveta" then return R.gaveta()
			elseif a == "lerGaveta" then local ok, r = R.lerGaveta(pl.UserId); return ok and (r or "vazio") or ("erro: " .. tostring(r))
			elseif a == "limparGaveta" then local ok, r = R.limparGaveta(pl.UserId); return ok or ("erro: " .. tostring(r))
			elseif a == "gravarGaveta" then local ok, r = R.gravarGaveta(pl.UserId, b); return ok and r or ("erro: " .. tostring(r))   -- b = funcao(velho) -> novo
			elseif a == "limpar" then if R.memoria then R.memoria["u_" .. pl.UserId] = nil end; return true
			elseif a == "salvar" then return R.salvar(pl.UserId, "teste")
			elseif a == "recarregar" then R.carregar(pl); return R.dados[pl.UserId] and R.dados[pl.UserId].carregado
			elseif a == "guardar" then local L = loboDe(pl.UserId); if L then R.guardar(L, "teste") end; return L and L.estado   -- 20/12: lobo saudavel guardado
			elseif a == "sair" then return R.sair(pl, "teste")
			elseif a == "pedraReset" then R.pedraAte[pl.UserId] = nil; pl:SetAttribute("PedraRecargaAte", nil); return true
			elseif a == "saiuDoJogo" then R.saiu(pl); return true                 -- simula sair (salva e solta os dados)
			elseif a == "memoriaSet" then local t = R.memoria and R.memoria["u_" .. pl.UserId]; if t then t[b] = d end; return t ~= nil   -- c = jogador (nil), d = valor
			elseif a == "versaoMemoria" then if R.memoria and R.memoria["u_" .. pl.UserId] then R.memoria["u_" .. pl.UserId].v = b end; return true end
			return "?"
		elseif cmd == "conq" then                                                -- 18/12 teste: a = subcomando, b = valor, c = jogador
			local q, R, pl = K.conquista, K.refugio, c or jogador; if not q then return "sem conquista" end
			local reg = R.dados[pl.UserId]; if not reg then return "sem dados" end
			if a == "info" then return {abates = reg.d.abates, tarefas = reg.d.tarefas, pelagem = reg.d.pelagem, uso = q.emUso(reg), cinza = q.tem(reg, "cinza"), neve = q.tem(reg, "neve"), lendario = q.tem(reg, "lendario"), sujo = reg.sujo, v = reg.d.v}
			elseif a == "usar" then return q.usar(pl, b)
			elseif a == "lista" then return K.missoes.lista(pl.UserId, reg), reg.d.fixada
			elseif a == "fixar" then return K.missoes.fixar(pl, b)
			elseif a == "tundra" then return q.checarTundra(pl)
			elseif a == "territorios" then return q.territorios()
			elseif a == "golpe" then return causarDano(loboDe(pl.UserId), b, d or 5, "Teste")   -- golpe do lobo do jogador em b, pelo caminho normal do dano
			elseif a == "set" then local ab = table.clone(reg.d.abates or {}); for k, v in pairs(b) do ab[k] = v end; reg.d.abates = ab; R.sujar(pl.UserId); return true end
			return "?"
		elseif cmd == "pelagem" then                                             -- 17/12 lote "Skins do lobo e do urso" [PROVISORIO]: a = modelo | "lobo" | "urso", b = nome, c = jogador
			local P = script:FindFirstChild("Pelagens"); if not P then return false, "sem modulo Pelagens" end
			P = require(P)
			local m, animal
			if typeof(a) == "Instance" then m = a; animal = a:GetAttribute("Animal") or "lobo"
			elseif a == "lobo" then local L = loboDe((c or jogador).UserId); m = L and L.modelo; animal = "lobo"
			elseif a == "urso" then local t = workspace:FindFirstChild("Teste_Urso_v2"); m = t and t:FindFirstChild("Urso_Silvestre_v2_Piloto"); animal = "urso" end
			if not m then return false, "animal nao achado" end
			return P.aplicar(m, animal, b)
		elseif cmd == "darLobo" then local pl = a or jogador; K.chocado[pl.UserId] = true; darLobo(pl, pl.Character.HumanoidRootPart); return loboDe(pl.UserId) ~= nil   -- 14/12 teste: sem lobo de graca
		elseif cmd == "idade" then                                              -- 20/12 teste: a = nome da idade | "info" | "passar" (b = segundos)
			local J, R, pl = K.idade, K.refugio, c or jogador; local reg = R and R.dados[pl.UserId]; local L = loboDe(pl.UserId)
			if not (J and reg) then return "sem idade" end
			if a == "info" then local cr = reg.d.cresc; return {cresc = cr, nome = cr and J.de(cr), seg = cr and J.segundos(cr), L = L and {idade = L.idade, esc = L.esc, vida = L.vida, max = L.vidaMax, vel = L.velMult, dano = L.danoMult, esq = L.esquiva, estado = L.estado} or nil} end
			local cr = table.clone(reg.d.cresc or J.novo())
			if a == "passar" then cr.nasc -= b elseif a == "nova" then cr = J.novo() elseif a == "padrao" then cr.padrao = b else cr.nasc = workspace:GetServerTimeNow() - J.estagio(a).desde - 1; cr.bonus = 0 end
			reg.d.cresc = cr; R.sujar(pl.UserId); return J.doJogador(pl.UserId, b == "forcar"), L and L.idade
		elseif cmd == "gesto" then local L = loboDe(jogador.UserId); if L then L.gestoForca = a; L.gestoT = 0 end; return L ~= nil
		elseif cmd == "ninhoReset" then if K.ninhoReset then K.ninhoReset((a or jogador).UserId) end; return true
		elseif cmd == "rota" then return #pontosRota()
		elseif cmd == "fome" then return IA2 and IA2.fome(umLobo(a))
		elseif cmd == "bando" then return IA2 and IA2.bando(umLobo(a))
		elseif cmd == "esquiva" then local L = umLobo(a); return K.esquivaDesloc(L, b, c or "teste")       -- 19/11: dispara a esquiva visivel (teste)
		elseif cmd == "vel" then local e = K.velAlvos[a]; return e and e.v or "sem registro"
		elseif cmd == "vida" then local L = umLobo(a); return L and IA2 and IA2.forcarVida(L, b)            -- 10/12: pede uma atividade do lobo calmo
		elseif cmd == "iaInfo" then local L = umLobo(a); return (L and IA2) and IA2.info(L) or {}
		elseif cmd == "setVida" then local L = umLobo(b); L.vida = a; L.modelo:SetAttribute("Vida", a); return true
		elseif cmd == "setEnergia" then local L = umLobo(b); L.energia = a; return true
		-- 19/11 controle por porte / queda / finalizacao (testes)
		elseif cmd == "porte" then local r = K.classePorte(a); return r
		elseif cmd == "forcarControle" then K.forcarControle = a; return true                 -- "queda"/"manca"/"lento"/nil
		elseif cmd == "simControle" then                                                       -- frequencia por porte sem aplicar (N sorteios)
			local L = umLobo(c); local n = {queda = 0, manca = 0, lento = 0, nenhum = 0}; local R
			for _ = 1, (b and b.n or 1000) do R = K.rolarControle(L, a, b and b.tipo or "Mordida", 1, true); n[R.efeito] = (n[R.efeito] or 0) + 1 end
			return {n = n, dur = R and R.dur, porteA = R and R.porteA and R.porteA.nome, porteB = R and R.porteB and R.porteB.nome, rel = R and R.rel, motivo = R and R.motivo}
		elseif cmd == "derrubar" then local L = umLobo(c); K.ultimoStun[a] = nil; K.aplicarEstado(L, a, b or "queda", K.rolarControle(L, a, "Investida", 1, true, b or "queda").dur); return true
		elseif cmd == "finalizar" then local L = umLobo(b); return K.finalizar(L, a, c or "teste")
		elseif cmd == "ultimaMordidaFlanco" then return K.ultimaMordidaFlanco
		elseif cmd == "ultimaFinalizacao" then return K.ultimaFinalizacao
		elseif cmd == "hitbox" then local L = umLobo(b); local pt = patas(L)
			return {boca = K.contato(a, {boca(L)}), patas = K.contato(a, pt), pivoSuperficie = select(2, pontoProximo(a, L.modelo:GetPivot().Position))}
		elseif cmd == "ultimoControle" then local R = K.ultimoControle; return R and {efeito = R.efeito, dur = R.dur, rel = R.rel, motivo = R.motivo} or nil
		elseif cmd == "estadoLobo" then local L = umLobo(a); return L and {estado = L.estado, vida = L.vida, vel = L.velMult, caido = L.modelo:GetAttribute("Caido"), lent = L.modelo:GetAttribute("LentidaoControle")} or nil
		elseif cmd == "clonarSemDono" then                                                  -- lobo sem dono e SEM IA (so percepcao)
			local L0 = umLobo(); if not L0 then return nil end; local m2 = L0.modelo:Clone(); m2.Name = b or "Lobo_SemDono"; m2.Parent = AREA; m2:PivotTo(a); registrar(m2, nil); return m2
		elseif cmd == "percebidos" then local L = umLobo(a); local r = {} if not L then return r end
			for al, v in pairs(L.percebidos) do r[al.Name] = string.format("%.1f%s", v.dist, v.escondido and " esc" or "") end; return r
		elseif cmd == "ia" then local L = umLobo(a); return L and L.ia and {estado = L.ia.estado, alvo = L.ia.alvo and L.ia.alvo.Name, energia = L.energia, estadoLobo = L.estado, pos = L.modelo:GetPivot().Position} or {}
		elseif cmd == "atacar" then local L = umLobo(a); return K.receberDano(L, c or 5, b)           -- b = alvo que ataca (Model)
		elseif cmd == "log" then local r = {} for i = math.max(1, #K.log - (a or 30) + 1), #K.log do if not b or K.log[i]:find(b, 1, true) then table.insert(r, K.log[i]) end end; return r
		elseif cmd == "chao" then local L = umLobo(); return K.chaoY(L, a)
		elseif cmd == "parado" then local L = umLobo(); L.parado = a; return true
		elseif cmd == "pivo" then local L = umLobo(b); L.modelo:PivotTo(a); return true
		elseif cmd == "clonar" then local L0 = umLobo(); if not L0 then return nil end; local m2 = L0.modelo:Clone(); m2.Name = c or "Lobo_Clone"; m2.Parent = AREA; m2:PivotTo(a or CFrame.new(-680, 0, -680)); local L2 = registrar(m2, b or jogador); L2.parado = b == nil; return m2
		end
	end
end
