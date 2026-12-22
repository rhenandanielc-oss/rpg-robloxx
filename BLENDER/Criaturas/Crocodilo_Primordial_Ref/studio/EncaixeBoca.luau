-- EncaixeBoca (ModuleScript em ServerStorage.Crocodilo_Piloto) - 20/11 [PROPOSTA], encaixe REAL da presa na boca.
-- Pedido do usuario: "agarre o alvo na boca, simetricamente na boca, o corpo encaixe certinho; se nao couber, so morde".
-- * Referencial da boca (servidor, a cada uso): O = dobradica (osso Mandibula), F = frente do cranio (osso Cabeca +Y),
--   U = cima do cranio (osso Cabeca +Z = -LookVector), R = F x U. Plano mediano = plano F/U pelo centro (x lateral 0).
-- * Capacidade medida na malha (scripts/medir_boca.py -> boca_medidas.json; malha 1:1 com o Studio): folga interna entre
--   as arcadas (terco central, gengiva/palato) por profundidade d (ao longo de F, a partir da dobradica) e abertura alfa
--   (0 = fechada ... ALFA_MAX = 25,57 graus, a abertura maxima do rig). MEIO = altura do meio do vao (ao longo de U).
-- * Secao da presa medida com RAIOS na colisao da propria presa (partes/MeshPart), no ponto candidato: espessura ao longo
--   de U (o que fica entre as arcadas) e extensao ao longo de F (quanto o corpo entra para o fundo da boca). Candidatos =
--   pontos nos segmentos osso->pai da presa (sem olhos/raiz); sem ossos, pontos na caixa das partes.
-- * Cabe: espessura <= folga na abertura maxima em toda a faixa que o corpo ocupa (do fundo ate a ponta; a frente da boca
--   e aberta). Abertura de contato: menor alfa com folga >= espessura nessa faixa (as arcadas encostam no corpo).
-- * Nao cabe: so mordida (sem captura). Sem contato/alcance: erra.
-- Custo: ~4 raios por candidato, so no instante da decisao (nao por quadro); diagnostico visual so com Diagnostico=true.
-- 07/12 lote P1 (cabeca 0,70 sobre a dobradica): tabelas medidas de novo na malha P1 (scripts/medir_boca_p1.py ->
-- boca_medidas_P1.json, d = 0,35 k); centros transferidos pelo referencial da cabeca nas poses P1 (Blender) [PROVISORIO ate
-- conferir no Play]. RETORNO: versao_antes_P1_0712/studio/EncaixeBoca.luau.
local M = {}
M.ALFA_MAX = 25.57
M.CENTRO_LOCAL = Vector3.new(0.13, -0.12, -15.11)
M.CENTRO_LADO_E = Vector3.new(1.02, -0.64, -15.00); M.CENTRO_LADO_D = Vector3.new(-1.28, -1.15, -14.83)   -- poses SegurarLadoE/D (Play 20/11)   -- centro do vao aberto na pose SegurarPresa, no referencial do pivo (medido em Play 20/11)
M.PONTA_D = 4.017                       -- ponta do focinho a partir da dobradica
M.DS = {1.75, 2.10, 2.45, 2.80, 3.15, 3.50, 3.85}
M.ALFAS = {0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24}
M.FOLGA = {
	[0] = {-0.494, -0.385, -0.589, -0.442, -0.333, -0.619, -0.619},
	[2] = {-0.440, -0.315, -0.501, -0.352, -0.217, -0.492, -0.492},
	[4] = {-0.387, -0.244, -0.412, -0.261, -0.105, -0.365, -0.365},
	[6] = {-0.333, -0.186, -0.324, -0.171, 0.008, -0.238, -0.238},
	[8] = {-0.279, -0.121, -0.235, -0.080, 0.120, -0.110, -0.110},
	[10] = {-0.225, -0.056, -0.146, 0.011, 0.232, 0.017, 0.021},
	[12] = {-0.171, 0.027, -0.057, 0.102, 0.339, 0.145, 0.148},
	[14] = {-0.116, 0.093, 0.031, 0.192, 0.445, 0.272, 0.275},
	[16] = {-0.062, 0.159, 0.119, 0.283, 0.551, 0.398, 0.401},
	[18] = {-0.008, 0.225, 0.207, 0.372, 0.655, 0.524, 0.540},
	[20] = {0.046, 0.290, 0.294, 0.600, 0.759, 0.649, 0.666},
	[22] = {0.100, 0.385, 0.381, 0.779, 0.862, 0.773, 0.906},
	[24] = {0.153, 0.453, 0.467, 0.870, 0.987, 0.896, 1.063},
}
M.MEIO = {
	[0] = {0.099, 0.063, 0.073, 0.146, 0.109, 0.180, 0.180},
	[4] = {0.046, -0.007, -0.016, 0.056, -0.005, 0.053, 0.053},
	[8] = {-0.008, -0.068, -0.105, -0.035, -0.117, -0.075, -0.075},
	[12] = {-0.062, -0.142, -0.194, -0.126, -0.227, -0.202, -0.204},
	[16] = {-0.117, -0.208, -0.282, -0.216, -0.332, -0.329, -0.330},
	[20] = {-0.171, -0.274, -0.369, -0.374, -0.437, -0.454, -0.463},
	[24] = {-0.224, -0.356, -0.456, -0.510, -0.551, -0.578, -0.661},
}
M.LARG = {1.436, 1.420, 1.345, 1.216, 1.142, 1.081, 0.779}
M.TOL = {contato = 1.0, altura = 1.2, lateral = 0.6}   -- studs: alcance do ponto ate a boca; desnivel vertical; desvio do plano mediano

local function interp(tab, alfa, d)                     -- bilinear na tabela (alfa em graus, d em studs)
	local as = {}; for a in pairs(tab) do table.insert(as, a) end; table.sort(as)
	alfa = math.clamp(alfa, as[1], as[#as]); d = math.clamp(d, M.DS[1], M.DS[#M.DS])
	local a0, a1 = as[1], as[#as]
	for i = 1, #as - 1 do if alfa >= as[i] and alfa <= as[i + 1] then a0, a1 = as[i], as[i + 1]; break end end
	local i0 = 1; for i = 1, #M.DS - 1 do if d >= M.DS[i] then i0 = i end end
	local i1 = math.min(i0 + 1, #M.DS); local u = (i1 == i0) and 0 or (d - M.DS[i0]) / (M.DS[i1] - M.DS[i0])
	local function linha(a) return tab[a][i0] + (tab[a][i1] - tab[a][i0]) * u end
	local v = (a1 == a0) and 0 or (alfa - a0) / (a1 - a0)
	return linha(a0) + (linha(a1) - linha(a0)) * v
end
function M.folga(alfa, d) return interp(M.FOLGA, alfa, d) end
function M.meio(alfa, d) return interp(M.MEIO, alfa, d) end

-- referencial da boca do crocodilo (mundo)
function M.boca(croc)
	local cab = croc:FindFirstChild("Cabeca", true); local mand = croc:FindFirstChild("Mandibula", true)
	local cf = cab.TransformedWorldCFrame
	-- 07/12 P1: no modelo de convencao "bruta" (sem o giro de 180 graus no Y do osso) o LookVector do osso sai invertido
	local F = cf.UpVector; local U = (croc:GetAttribute("Convencao") == "bruta") and cf.LookVector or -cf.LookVector; local R = F:Cross(U).Unit
	return {O = mand.TransformedWorldCFrame.Position, F = F, U = U, R = R}
end
function M.pontoBoca(b, d, alfa) return b.O + b.F * d + b.U * M.meio(alfa, d) end

-- secao da presa num ponto: espessura ao longo de U e extensao ao longo de F (raios so na presa)
local function raio(origem, dir, filtro)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = {filtro}
	return workspace:Raycast(origem, dir, rp)
end
-- 08/12 lote "Encaixe estavel": espessura CONTINUA na linha q + U*s. Cada parte da presa que a linha cruza da um intervalo
-- (entrada vinda de cima x entrada vinda de baixo; um raio por parte, excluindo as ja achadas). Intervalos que se tocam
-- (vao <= JUNTA) viram um corpo so; vale o que contem q (ou o mais perto, ate 0,1). Antes: do 1o toque de cima ao 1o de
-- baixo, somando partes separadas por ar (a pata embaixo da cabeca dava 2,1-2,9 de "espessura" na sustentacao).
M.JUNTA = 0.05
-- 15/12 usuario ("use o agarrao" no jogador): no personagem de JOGADOR, acessorios (cabelo, chapeu: Handle) e a HumanoidRootPart
-- (invisivel) nao sao corpo; antes o Handle de 2,2 virava a regiao mais perto e a pegada dava "nao cabe". So jogadores; as
-- presas/bonecos continuam iguais. RETORNO: M.SO_CORPO_JOGADOR = false.
M.SO_CORPO_JOGADOR = true
local PlayersE = game:GetService("Players")
local function foraDoCorpo(presa, d)
	if not M.SO_CORPO_JOGADOR or not PlayersE:GetPlayerFromCharacter(presa) then return false end
	return d.Name == "HumanoidRootPart" or d:FindFirstAncestorWhichIsA("Accessory") ~= nil or d:FindFirstAncestor("ArmaduraPele") ~= nil   -- 22/12: armadura do Pantano vestida conta como acessorio (a boca mira o membro, nao a crista da bota)
end
local function partesDe(presa) local t = {} for _, d in ipairs(presa:GetDescendants()) do if d:IsA("BasePart") and not foraDoCorpo(presa, d) then table.insert(t, d) end end return t end
local function entradas(origem, dir, partes)
	local resto = table.clone(partes); local out = {}
	for _ = 1, 8 do
		if #resto == 0 then break end
		local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = resto
		local r = workspace:Raycast(origem, dir, rp); if not r then break end
		out[r.Instance] = r.Position; table.remove(resto, table.find(resto, r.Instance))
	end
	return out
end
function M.linha(presa, q, U, partes)
	partes = partes or partesDe(presa)
	local de = entradas(q + U * 8, -U * 16, partes); local db = entradas(q - U * 8, U * 16, partes)
	local iv = {}
	for pt, pc in pairs(de) do local pb = db[pt]; if pb then table.insert(iv, {(pb - q):Dot(U), (pc - q):Dot(U)}) end end
	if #iv == 0 then return nil end
	table.sort(iv, function(a, b) return a[1] < b[1] end)
	local grupos = {}
	for _, v in ipairs(iv) do
		local g = grupos[#grupos]
		if g and v[1] <= g[2] + M.JUNTA then g[2] = math.max(g[2], v[2]) else table.insert(grupos, {v[1], v[2]}) end
	end
	local melhor, dm = nil, math.huge
	for _, g in ipairs(grupos) do
		local dist = (g[1] <= 0 and g[2] >= 0) and 0 or math.min(math.abs(g[1]), math.abs(g[2]))
		if dist < dm then melhor, dm = g, dist end
	end
	if dm > 0.1 then return nil end
	return math.max(0, melhor[2] - melhor[1]), q + U * ((melhor[1] + melhor[2]) / 2), q + U * melhor[2], q + U * melhor[1]
end
M.partesDe = partesDe
function M.secao(presa, p, F, U)
	-- 08/12: espessura ao longo de U = corpo continuo em volta de p (M.linha). RETORNO: as 2 linhas comentadas no lugar das 3 seguintes.
	-- local cima = raio(p + U * 8, -U * 16, presa); local baixo = raio(p - U * 8, U * 16, presa)
	local tC, _, topo, base = M.linha(presa, p, U)
	if not tC then return nil end
	local cima, baixo = {Position = topo}, {Position = base}
	local frente = raio(p + F * 10, -F * 20, presa); local tras = raio(p - F * 10, F * 20, presa)
	if not (cima and baixo) then return nil end
	local tU = (cima.Position - baixo.Position):Dot(U)
	local tF = (frente and tras) and (frente.Position - tras.Position):Dot(F) or 0
	local centroU = (cima.Position + baixo.Position) / 2
	-- tras = superficie do lado da dobradica (o que entra primeiro); frente = a mais distante (pode ficar fora, pela ponta)
	local aTras = tras and math.max(0, (p - tras.Position):Dot(F)) or tF / 2
	local cFrente = frente and math.max(0, (frente.Position - p):Dot(F)) or tF / 2
	return {tU = math.max(0, tU), tF = math.max(0, tF), aTras = aTras, cFrente = cFrente, cima = cima.Position, baixo = baixo.Position, centro = centroU}
end

-- pontos candidatos de pegada na presa
local IGN = {"Olho", "Palpebra", "Raiz", "Root"}
local function ignora(n) for _, k in ipairs(IGN) do if n:find(k) then return true end end return false end
function M.candidatos(presa)
	local out = {}
	for _, b in ipairs(presa:GetDescendants()) do
		if b:IsA("Bone") and b.Parent:IsA("Bone") and not ignora(b.Name) and not ignora(b.Parent.Name) then
			local a, c = b.Parent.TransformedWorldCFrame.Position, b.TransformedWorldCFrame.Position
			for _, u in ipairs({0.25, 0.5, 0.75}) do table.insert(out, {p = a:Lerp(c, u), nome = b.Parent.Name .. ">" .. b.Name}) end
		end
	end
	if #out == 0 then
		for _, pt in ipairs(presa:GetDescendants()) do
			if pt:IsA("BasePart") and pt.Transparency < 1 and not pt:GetAttribute("NaoMorder") and not foraDoCorpo(presa, pt) then   -- 26/11: apoio decorativo de boneco de teste; 15/12: sem acessorio do jogador
				local cf, s = pt.CFrame, pt.Size; local ax = (s.X >= s.Y and s.X >= s.Z) and cf.RightVector * s.X or ((s.Y >= s.Z) and cf.UpVector * s.Y or cf.LookVector * s.Z)
				for _, u in ipairs({-0.35, 0, 0.35}) do table.insert(out, {p = cf.Position + ax * u, nome = pt.Name}) end
			end
		end
	end
	return out
end

-- 08/12 lote "Encaixe estavel": PERFIL da presa ao longo do eixo da boca (F) que passa pelo ponto p. Para cada passo k
-- (studs ao longo de F; k < 0 = lado da dobradica), espessura CONTINUA ao longo de U (M.linha). A extensao
-- segue a partir de k = 0 enquanto houver corpo (vaos ate PERFIL_VAO contam como o mesmo corpo). Motivo medido no Play:
-- a espessura de UM ponto valia para a faixa inteira; o ponto do fundo da cabeca da presa pequena ficava a 0,02-0,08 da
-- juncao com o tronco e, conforme o lado da aproximacao (+-14 graus), a linha pegava o tronco (1,28) ou so a cabeca (0,75);
-- e o tronco (1,10, maior que o vao maximo 1,06) podia ficar entre as arcadas sem ser conferido.
M.PERFIL_PASSO, M.PERFIL_MAX, M.PERFIL_VAO = 0.1, 2.6, 0.25
M.MARGEM_F, M.DENTRO_MIN, M.DESLIZE_MAX = 0.1, 0.4, 0.6   -- studs: folga ao longo de F na entrada; corpo minimo entre as arcadas; quanto a pegada pode deslizar do ponto
function M.perfil(presa, p, F, U)
	local partes = partesDe(presa)
	local function tU(q) return M.linha(presa, q, U, partes) or 0 end   -- corpo continuo (M.linha)
	local t0 = tU(p); if t0 <= 0 then return nil end
	local pts = {{k = 0, t = t0}}
	for _, sinal in ipairs({-1, 1}) do
		local vazio = 0
		for i = 1, math.floor(M.PERFIL_MAX / M.PERFIL_PASSO) do
			local k = sinal * i * M.PERFIL_PASSO; local t = tU(p + F * k)
			if t > 0 then vazio = 0; table.insert(pts, {k = k, t = t}) else vazio += M.PERFIL_PASSO; if vazio > M.PERFIL_VAO then break end end
		end
	end
	local kmin, kmax = 0, 0; for _, q in ipairs(pts) do kmin = math.min(kmin, q.k); kmax = math.max(kmax, q.k) end
	return {pts = pts, t0 = t0, kmin = kmin, kmax = kmax}
end
-- pior violacao do perfil com o ponto p na profundidade dP e abertura alfa (folga - espessura; < 0 = nao cabe). So conta o
-- que fica entre as arcadas (d <= ponta); o que passa da ponta fica fora da boca. Corpo atras do fundo medido = nao entra.
function M.violacao(pf, dP, alfa, desconto)
	local pior, kPior, tPior = math.huge, 0, 0
	for _, q in ipairs(pf.pts) do
		local d = dP + q.k
		if d < M.DS[1] - 0.05 then return -math.huge, q.k, q.t end
		if d - M.PERFIL_PASSO / 2 <= M.PONTA_D then   -- a amostra vale pela fatia inteira (+-meio passo): se encosta na boca, conta
			local f = M.folga(alfa, math.min(d, M.PONTA_D)) - (q.t - (desconto or 0)); if f < pior then pior, kPior, tPior = f, q.k, q.t end end
	end
	return pior, kPior, tPior
end
M.avaliarPonto = nil                                      -- (definido abaixo: criterio antigo de 1 ponto, para RETORNO)
function M.avaliar(presa, p, b, crava, aceitar, semMargem)
	-- 08/12: criterio por PERFIL (ver M.perfil). RETORNO: trocar o corpo desta funcao por `return M.avaliarPonto(presa, p, b, crava)`.
	-- aceitar (opcional): funcao(res) -> bool; entre as colocacoes que cabem (da mais funda para a mais rasa), fica a 1a aceita
	-- (ex.: agua com o corpo parado = a presa precisa estar ao alcance). Nenhuma aceita: devolve a mais funda.
	-- semMargem (09/12 refacao): comeca na 1a colocacao que CABE, sem somar MARGEM_F. A margem e preferencia, nao regra de
	-- tamanho: usada como obrigatoria, descartava colocacao valida ao alcance (agua +14: 1,43 cabia e so se media 1,53).
	local pf0 = M.perfil(presa, p, b.F, b.U)
	if not pf0 then return {cabe = false, motivo = "sem secao (raio nao achou o corpo)"} end
	local A = M.ALFA_MAX - 1.5
	-- dP = profundidade do ponto p. Vai do mais fundo (corpo encostado no fundo medido) ate deixar so DENTRO_MIN de corpo
	-- entre as arcadas; o primeiro em que o perfil cabe ganha MARGEM_F para a ponta (folga contra a grade de amostras e a
	-- medida na sustentacao, que reamostra o mesmo corpo). Depois a pegada vai ao CENTRO do corpo que ficou entre as arcadas.
	local dHi = M.PONTA_D - M.DENTRO_MIN - pf0.kmin + 1e-6
	local dFirst, melhorV, melhorK, melhorT = nil, -math.huge, 0, 0
	for dP = M.DS[1] - pf0.kmin, dHi, 0.05 do
		local v, k, t = M.violacao(pf0, dP, A)
		if v >= 0 then dFirst = dP; break end
		if v > melhorV then melhorV, melhorK, melhorT = v, k, t end
	end
	if not dFirst then
		local res = {cabe = false, tU = pf0.t0, tF = pf0.kmax - pf0.kmin, perfil = pf0}
		res.motivo = (pf0.t0 > M.folga(A, M.DS[#M.DS])) and string.format("espessura %.2f > folga maxima %.2f", pf0.t0, M.folga(A, M.DS[#M.DS]))
			or string.format("perfil nao cabe: corpo com %.2f a %.2f do ponto (ponto %.2f; folga maxima %.2f)", melhorT, melhorK, pf0.t0, M.folga(A, M.DS[#M.DS]))
		return res
	end
	local function colocar(dP)
		local res = {tF = pf0.kmax - pf0.kmin}
		res.d0 = math.max(M.DS[1], dP + pf0.kmin); res.d1 = math.min(M.PONTA_D, dP + pf0.kmax)
		local tMax = 0
		for _, q in ipairs(pf0.pts) do local d = dP + q.k; if d <= M.PONTA_D then tMax = math.max(tMax, q.t) end end
		-- deslocamento em multiplos do passo: a sustentacao reamostra o perfil na MESMA grade da entrada (sugestao do Codex 08/12)
		local desloc = math.floor((math.clamp((res.d0 + res.d1) / 2, M.DS[1], M.DS[#M.DS]) - dP) / M.PERFIL_PASSO + 0.5) * M.PERFIL_PASSO
		if math.abs(desloc) > M.DESLIZE_MAX then   -- o corpo que cabe fica longe deste ponto: e outra regiao (outro candidato)
			res.cabe = false; res.tU = pf0.t0
			res.motivo = string.format("o corpo que cabe fica a %.2f deste ponto (max %.2f): outra regiao", desloc, M.DESLIZE_MAX); return res
		end
		local dc = dP + desloc; local pf = {pts = {}, t0 = pf0.t0, kmin = pf0.kmin - desloc, kmax = pf0.kmax - desloc}
		for _, q in ipairs(pf0.pts) do table.insert(pf.pts, {k = q.k - desloc, t = q.t}) end
		res.perfil = pf; res.pNovo = p + b.F * desloc
		local function alfaPara(desc)
			for a = 0, M.ALFA_MAX, 0.25 do if M.violacao(pf, dc, a, desc) >= 0 then return a end end
			return M.ALFA_MAX
		end
		local alfaC = alfaPara(0)
		local alfa = (crava and crava > 0) and alfaPara(crava) or alfaC
		res.cabe = true; res.dPega = dc; res.alfa = alfa; res.w = alfa / M.ALFA_MAX; res.dMin = res.d0; res.alfaContato = alfaC; res.crava = crava or 0
		res.tU = tMax; res.t0 = pf0.t0
		res.motivo = string.format("cabe (perfil): espessura %.2f (max na boca %.2f), extensao %.2f, ocupa d %.2f-%.2f, pega em d=%.2f, abertura %.1f graus (contato %.1f, crava %.2f)",
			pf0.t0, tMax, res.tF, res.d0, res.d1, dc, alfa, alfaC, crava or 0)
		return res
	end
	local d1 = dFirst
	if not semMargem and M.violacao(pf0, dFirst + M.MARGEM_F, A) >= 0 and dFirst + M.MARGEM_F <= dHi then d1 = dFirst + M.MARGEM_F end
	local primeiro = colocar(d1)
	if not aceitar then return primeiro end
	local n = 0
	for dP = d1, dHi, 0.1 do
		if M.violacao(pf0, dP, A) >= 0 then
			local r = colocar(dP); if r.cabe and aceitar(r) then r.aceita = true; if n > 0 then r.motivo ..= string.format(" [colocacao mais rasa: %d passo(s) para ficar ao alcance]", n) end return r end
		end
		n += 1
	end
	return primeiro
end
-- revalidacao na sustentacao (08/12): o mesmo perfil, na pose atual, contra o vao na abertura MAXIMA (+tol); devolve a
-- pior folga (< 0 = parte do corpo nao cabe mais) e a espessura no ponto agarrado
function M.revalidar(presa, p, b, dP, tol)
	local pf = M.perfil(presa, p, b.F, b.U); if not pf then return nil end
	local v, k, t = M.violacao(pf, dP, M.ALFA_MAX, tol or 0)   -- tol: a espessura pode passar o vao em ate tol
	return v, k, t, pf.t0, pf
end

-- avalia uma pegada no ponto p com o referencial b (F, U do cranio): cabe? em que profundidade e abertura?
-- crava (20/11 r2, usuario "enfincar mais os dentes"): as arcadas fecham `crava` studs ALEM da espessura (dentes dentro do
-- corpo, simetrico: o corpo fica no centro do vao). res.alfaContato = abertura em que as arcadas so encostam.
-- 08/12: criterio ANTIGO (1 ponto), mantido so para RETORNO.
function M.avaliarPonto(presa, p, b, crava)
	local s = M.secao(presa, p, b.F, b.U)
	if not s then return {cabe = false, motivo = "sem secao (raio nao achou o corpo)"} end
	-- faixa util: do fundo minimo dMin (folga >= espessura daqui ate a ponta, na abertura maxima) ate a ponta
	local dMin = nil
	for d = M.DS[#M.DS], M.DS[1], -0.07 do if M.folga(M.ALFA_MAX - 1.5, d) >= s.tU then dMin = d else break end end   -- 07/12 P1: limites da tabela (antes 5,5 .. 2,5 passo 0,1)
	local res = {tU = s.tU, tF = s.tF, secao = s}
	if not dMin then res.cabe = false; res.motivo = string.format("espessura %.2f > folga maxima %.2f", s.tU, M.folga(M.ALFA_MAX - 1.5, M.DS[#M.DS])); return res end
	-- o corpo ocupa [dPega - aTras, dPega + cFrente]: o lado da dobradica precisa ficar na faixa util; a frente pode sair pela ponta
	local dPega = math.min(M.DS[#M.DS] - 0.14, dMin + s.aTras + 0.05)   -- 07/12 P1: antes 5,3
	if dPega - s.aTras < dMin - 0.05 then res.cabe = false; res.motivo = string.format("parte de tras %.2f nao entra: faixa util %.2f-%.2f", s.aTras, dMin, M.PONTA_D); return res end
	res.d0, res.d1 = math.max(M.DS[1], dPega - s.aTras), math.min(M.DS[#M.DS], dPega + s.cFrente)
	-- abertura de contato: menor alfa com folga >= espessura em toda a faixa ocupada (arcadas encostam)
	local function alfaPara(t)
		for a = 0, M.ALFA_MAX, 0.25 do
			local ok = true
			for d = res.d0, res.d1, 0.1 do if M.folga(a, d) < t then ok = false; break end end
			if ok then return a end
		end
		return M.ALFA_MAX
	end
	local alfaC = alfaPara(s.tU)
	local alfa = (crava and crava > 0) and alfaPara(math.max(0, s.tU - crava)) or alfaC
	res.cabe = true; res.dPega = dPega; res.alfa = alfa; res.w = alfa / M.ALFA_MAX; res.dMin = dMin; res.alfaContato = alfaC; res.crava = crava or 0
	res.motivo = string.format("cabe: espessura %.2f, extensao %.2f, faixa %.2f-%.2f, pega em d=%.2f, abertura %.1f graus (contato %.1f, crava %.2f)", s.tU, s.tF, dMin, M.PONTA_D, dPega, alfa, alfaC, crava or 0)
	return res
end

-- escolhe a regiao de pegada: mais perto da boca entre as que cabem; se nenhuma cabe, a mais perto (so mordida)
function M.escolher(croc, presa, alcanceMax, preferir, bRef, yLado, pesoAlto, excluir)
	local b = bRef or M.boca(croc)
	local pv = croc:GetPivot()
	local ref = pv * M.CENTRO_LOCAL                        -- fixo no corpo: a cabeca virada do bote nao muda a escolha
	local refL = {pv * M.CENTRO_LADO_E, pv * M.CENTRO_LADO_D}
	local melhor, melhorNao
	local function pref(nome) if not preferir then return false end for _, k in ipairs(preferir) do if nome:find(k) then return true end end return false end
	for _, c in ipairs(M.candidatos(presa)) do
		if excluir and excluir[c.nome] then continue end   -- 26/11: a regiao que ja falhou por alcance
		local yc = pv:PointToObjectSpace(c.p).Y + pv.Y         -- 10/12: altura no corpo INCLINADO (no plano = c.p.Y; ladeira)
		local baixo = yLado and yc <= yLado                -- regiao baixa = MORDIDA DE LADO (cabeca girada: o vao fica na horizontal)
		local dist = baixo and math.min((c.p - refL[1]).Magnitude, (c.p - refL[2]).Magnitude) or (c.p - ref).Magnitude   -- 3D ate o centro do vao na pose
		if dist <= (alcanceMax or 40) then
			local yaw = (c.p - b.O) * Vector3.new(1, 0, 1); yaw = yaw.Magnitude > 0.1 and yaw.Unit or b.F
			local bb = {O = b.O, F = (yaw + Vector3.new(0, b.F.Y, 0)).Unit, U = b.U, R = b.R}   -- boca virada para o ponto
			-- 08/12: U ortogonal ao F virado (antes U do cranio sem ajuste: F e U nao perpendiculares na cabeca girada)
			bb.U = (b.U - bb.F * b.U:Dot(bb.F)).Unit; bb.R = bb.F:Cross(bb.U).Unit
			if baixo then bb.F = yaw; bb.U = Vector3.new(-yaw.Z, 0, yaw.X); bb.R = bb.F:Cross(bb.U) end
			local r = M.avaliar(presa, c.p, bb); r.p = r.pNovo or c.p; r.nome = c.nome; r.dist = dist   -- 08/12: ponto = centro do corpo entre as arcadas
			r.score = dist - (pref(c.nome) and 6 or 0)       -- regiao preferida (ex.: pescoco na finalizacao) ganha 6 studs
			if pesoAlto and yLado then r.score += math.max(0, yc - yLado) * pesoAlto end   -- 20/11: alvo em pe = prefere a parte baixa
			if r.cabe then if not melhor or r.score < melhor.score then melhor = r end
			elseif not melhorNao or dist < melhorNao.dist then melhorNao = r end
		end
	end
	return melhor, melhorNao
end

-- diagnostico visual temporario (eixos da boca, limites e pegada); some sozinho
function M.desenhar(croc, alfa, pega, dur)
	local pasta = workspace:FindFirstChild("Diag_Boca") or Instance.new("Folder"); pasta.Name = "Diag_Boca"; pasta.Parent = workspace
	local b = M.boca(croc)
	local function linha(a, c, cor, esp)
		local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
		p.Material = Enum.Material.Neon; p.Color = cor; p.Size = Vector3.new(esp or 0.06, esp or 0.06, (c - a).Magnitude)
		p.CFrame = CFrame.lookAt((a + c) / 2, c); p.Parent = pasta; game:GetService("Debris"):AddItem(p, dur or 3)
	end
	local base = M.pontoBoca(b, M.DS[1], alfa)
	linha(b.O, b.O + b.F * M.PONTA_D, Color3.new(1, 0.2, 0.2))                  -- F (vermelho): eixo da boca
	linha(b.O, b.O + b.U * 1.5, Color3.new(0.2, 1, 0.2))                         -- U (verde)
	linha(b.O, b.O + b.R * 1.5, Color3.new(0.3, 0.5, 1))                         -- R (azul): lateral
	for _, d in ipairs({M.DS[1], M.DS[3], M.DS[5], M.DS[7]}) do                   -- limites do vao (folga) na abertura atual
		local c = M.pontoBoca(b, d, alfa); local h = math.max(0, M.folga(alfa, d)) / 2
		linha(c - b.U * h, c + b.U * h, Color3.new(1, 1, 0.3), 0.04)
	end
	if pega then local s = Instance.new("Part"); s.Shape = Enum.PartType.Ball; s.Anchored = true; s.CanCollide = false; s.CanQuery = false
		s.Material = Enum.Material.Neon; s.Color = Color3.new(1, 0.4, 1); s.Size = Vector3.new(0.35, 0.35, 0.35); s.Position = pega; s.Parent = pasta
		game:GetService("Debris"):AddItem(s, dur or 3) end
	return base
end
-- 20/12 lote "Idades no jogo": boca desta idade (id = CFG.Idade): centros no focinho dela e tabelas na escala da cabeca. Adulto: nao e chamada.
function M.ajustar(id)
	local k = id.boca; local ant = {}
	local function centro(v) return Vector3.new(v.X * k, v.Y * id.S, -id.mand + (v.Z + 11.98) * k) end
	M.CENTRO_LOCAL = centro(M.CENTRO_LOCAL); M.CENTRO_LADO_E = centro(M.CENTRO_LADO_E); M.CENTRO_LADO_D = centro(M.CENTRO_LADO_D)
	M.PONTA_D *= k
	for _, t in ipairs({M.DS, M.LARG}) do for i, v in ipairs(t) do t[i] = v * k end end
	for _, tab in ipairs({M.FOLGA, M.MEIO}) do for _, t in pairs(tab) do for i, v in ipairs(t) do t[i] = v * k end end end
end
-- 20/12 lote "Crescer devagar": o corpo cresce aos poucos (ScaleTo em volta do pivo); tudo o que e comprimento no referencial
-- do pivo acompanha por k (novo/atual). Mesmas tabelas que M.ajustar muda.
function M.reescalar(k)
	M.CENTRO_LOCAL *= k; M.CENTRO_LADO_E *= k; M.CENTRO_LADO_D *= k; M.PONTA_D *= k
	for _, t in ipairs({M.DS, M.LARG}) do for i, v in ipairs(t) do t[i] = v * k end end
	for _, tab in ipairs({M.FOLGA, M.MEIO}) do for _, t in pairs(tab) do for i, v in ipairs(t) do t[i] = v * k end end end
end
return M
