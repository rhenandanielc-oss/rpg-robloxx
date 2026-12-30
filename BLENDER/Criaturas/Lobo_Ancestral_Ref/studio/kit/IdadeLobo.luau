-- IdadeLobo (ModuleScript filho de LoboKit_Servidor) - 20/12/2026 lote "Finalizar o Lobo Ancestral" [PROVISORIO]
-- Oficial (RPG_02): Ovo + Filhote, Jovem, Pre-adulto, Adulto, Anciao; cresce tambem offline; montaria so desde o Adulto; Anciao
-- mais imponente. Numeros: ESTATISTICAS_POR_IDADE.md [PROPOSTA] e CFG.Idade [PROVISORIO].
-- Dados (registro do Refugio): d.cresc = {nasc = hora do servidor, bonus = segundos adiantados por acoes, dia/hoje = teto do dia,
-- padrao = cor natural, v = 2 (regua de tempos de 20/12)}.
-- Idade em segundos = agora - nasc + bonus. Quem ja tinha lobo antes deste lote entra como Adulto (legado).
-- Malhas: ServerStorage.LoboAncestral_Idades.<Idade>.Lobo_Ancestral_LOW (mesmos ossos). Sem a malha = corpo do Adulto no tamanho da idade.
local Players = game:GetService("Players")
local SS = game:GetService("ServerStorage")
local I = {}
local C, R, K, log, loboDe                                                 -- C = CFG.Idade
local MARCHA = {Andar = true, Trote = true, Corrida = true, AndarCurvaE = true, AndarCurvaD = true, Espreita = true, FarejarAndando = true}

local function agora() return workspace:GetServerTimeNow() end
function I.config(cfg) C = cfg end
function I.segundos(c, t) return math.max(0, (t or agora()) - (c.nasc or 0) + (c.bonus or 0)) end
function I.de(c, t)                                                         -- nome, indice, segundos ate a proxima (nil = ultima)
	local s = I.segundos(c, t); local n = 1
	for i, e in ipairs(C.estagios) do if s >= e.desde then n = i end end
	local prox = C.estagios[n + 1]
	return C.estagios[n].nome, n, prox and prox.desde - s or nil
end
local function estagio(nome) for i, e in ipairs(C.estagios) do if e.nome == nome then return e, i end end return nil end
I.estagio = estagio
function I.novo(t) return {nasc = t or agora(), bonus = 0, padrao = I.sortear(), v = 2} end
function I.legado(t) return {nasc = (t or agora()) - estagio("Adulto").desde, bonus = 0, padrao = C.padroes[1].nome, legado = true, v = 2} end
-- 20/12 lote "Lobo companheiro": os tempos ficaram maiores. Registro antigo (sem v) passa para a regua nova no MESMO ponto da mesma idade:
-- ninguem volta a ser mais novo.
local ANTIGO = {0, 7200, 28800, 86400, 691200}
local function migrar(c, t)
	if type(c) ~= "table" or type(c.nasc) ~= "number" or c.v == 2 then return c end
	t = t or agora(); local s = I.segundos(c, t); local n = 1
	for i, d in ipairs(ANTIGO) do if s >= d then n = i end end
	local de, para = C.estagios[n].desde, C.estagios[n + 1] and C.estagios[n + 1].desde
	local novo = para and de + (s - ANTIGO[n]) / (ANTIGO[n + 1] - ANTIGO[n]) * (para - de) or de + (s - ANTIGO[n])
	local r = table.clone(c); r.nasc = t - novo; r.bonus = 0; r.v = 2
	return r
end
I.migrar = migrar
function I.sortear(r)
	local soma = 0; for _, p in ipairs(C.padroes) do soma += p.peso end
	local x = (r or math.random()) * soma
	for _, p in ipairs(C.padroes) do x -= p.peso; if x <= 0 then return p.nome end end
	return C.padroes[1].nome
end
local function valido(c) return type(c) == "table" and type(c.nasc) == "number" and c.nasc == c.nasc end
I.valido = valido
-- duas sessoes: a = a outra copia (banco), b = a minha, base = a ultima comum. Nunca rejuvenesce; o bonus ganho nas duas soma.
function I.juntar(a, b, base)
	local t = agora(); a, b, base = migrar(a, t), migrar(b, t), migrar(base, t)
	if not valido(a) then return valido(b) and table.clone(b) or nil end
	if not valido(b) then return table.clone(a) end
	local r = table.clone(a)
	r.nasc = math.min(a.nasc, b.nasc)
	if a.nasc == b.nasc or (a.legado and b.legado) then r.bonus = (a.bonus or 0) + math.max(0, (b.bonus or 0) - (valido(base) and base.nasc == b.nasc and base.bonus or 0))
	else r.bonus = math.max(a.bonus or 0, b.bonus or 0) end
	-- teto do dia vale para as duas sessoes juntas: em cada dia, soma o que cada uma ganhou sobre a base comum e corta o excesso do bonus
	-- (ant = ganho do dia anterior, para a sessao que atravessa a meia-noite)
	local function no(c, dia) return c and (c.dia == dia and c.hoje or c.ant and c.ant.dia == dia and c.ant.v) or 0 end
	local soma2 = a.nasc == b.nasc or (a.legado and b.legado); local bs = valido(base) and base.nasc == b.nasc and base or nil
	local function doDia(dia)
		if not soma2 then return math.max(no(a, dia), no(b, dia)) end
		local soma = no(a, dia) + math.max(0, no(b, dia) - no(bs, dia)); local sobra = math.max(0, soma - C.tetoDia)
		r.bonus = math.max(a.bonus or 0, r.bonus - sobra); return soma - sobra
	end
	r.dia = math.max(a.dia or 0, b.dia or 0); r.hoje = doDia(r.dia); r.ant = nil
	local d2 = 0
	for _, c in ipairs({a, b}) do for _, d in ipairs({c.dia or 0, c.ant and c.ant.dia or 0}) do if d < r.dia then d2 = math.max(d2, d) end end end
	if d2 > 0 then r.ant = {dia = d2, v = doDia(d2)} end
	r.padrao = a.padrao or b.padrao; r.legado = (a.legado or b.legado) or nil
	return r
end

-- ------------------------------------------------------------------ corpo
local function malhaDe(nome)
	local P = SS:FindFirstChild("LoboAncestral_Idades"); local m = P and P:FindFirstChild(nome)
	return m and m:FindFirstChild("Lobo_Ancestral_LOW", true)
end
-- 20/12 (visual aprovado pelo usuario): cada idade tem textura propria e o Filhote tem olhos em peca separada.
local TEXTURA_DA_IDADE = {CinzaFloresta = true, MarromSelvagem = true}         -- cores feitas sobre a textura do lobo: usam a da idade
local TINTA = {Filhote = Color3.new(0.66, 0.60, 0.55), Jovem = Color3.new(0.86, 0.81, 0.75), PreAdulto = Color3.new(0.95, 0.93, 0.90)}   -- as outras so escurecem [PROVISORIO]
local function trocarOlhos(m, nova, n, raiz)
	local v = m:FindFirstChild("Lobo_Ancestral_Olhos", true); if v then v:Destroy() end
	local src = nova.Parent:FindFirstChild("Lobo_Ancestral_Olhos"); local rel = src and src:GetAttribute("RelRaiz"); if not rel then return end
	local o = src:Clone(); for _, j in ipairs(o:GetChildren()) do if j:IsA("JointInstance") then j:Destroy() end end
	o.Anchored = false; o.CanCollide = false; o.CanQuery = false; o.CanTouch = false; o.Massless = true; o.Transparency = n.Transparency
	o.CFrame = raiz.CFrame * rel
	local j = Instance.new("Motor6D"); j.Name = "OlhosMotor6D"; j.Part0 = raiz; j.Part1 = o; j.C0 = rel; j.Parent = o; o.Parent = n.Parent
	return o
end
local function trocarMalha(L, m, nome)                                         -- troca corpo e repouso dos ossos, na escala 1
	local nova = malhaDe(nome) or (malhaDe("Adulto") and malhaDe("Adulto")); if not nova then return false end
	local velha = m:FindFirstChild("Lobo_Ancestral_LOW", true); local raiz = m.PrimaryPart
	if not velha or not raiz then return false end
	local rep = nova.Parent:FindFirstChild("Repouso") or nova.Parent.Parent:FindFirstChild("Repouso")
	local n = nova:Clone(); local sa = velha:FindFirstChildOfClass("SurfaceAppearance"); local orig = velha:FindFirstChild("PelagemOriginal")
	for _, x in ipairs(n:GetChildren()) do if x:IsA("SurfaceAppearance") or x.Name == "PelagemOriginal" then x:Destroy() end end
	if sa then sa:Clone().Parent = n end; if orig then orig:Clone().Parent = n end
	local mo = velha:FindFirstChildWhichIsA("Motor6D"); local mn = n:FindFirstChildWhichIsA("Motor6D")
	if not mo then n:Destroy(); return false end
	n.Transparency = velha.Transparency; n.CanCollide = velha.CanCollide; n.CanQuery = velha.CanQuery; n.CanTouch = velha.CanTouch; n.Anchored = velha.Anchored; n.Massless = velha.Massless
	local rel = nova:GetAttribute("RelRaiz")                                  -- CFrame da malha no espaco da RootPart (medido na montagem)
	if not mn then mn = mo:Clone(); mn.Parent = n end
	mn.Part0 = mo.Part0 == velha and n or mo.Part0; mn.Part1 = mo.Part1 == velha and n or mo.Part1; mn.C0 = mo.C0; mn.C1 = mo.C1
	if rel then if mn.Part0 == raiz then mn.C0 = rel * mn.C1 else mn.C1 = rel:Inverse() * mn.C0 end; n.CFrame = raiz.CFrame * rel end
	if rep then                                                               -- ossos: cada um com o repouso desta idade
		for _, b in ipairs(m:GetDescendants()) do if b:IsA("Bone") then local v = rep:GetAttribute(b.Name); if v then b.CFrame = v end end end
	end
	if L.refugioSalvo and L.refugioSalvo[velha] then L.refugioSalvo[n] = L.refugioSalvo[velha]; L.refugioSalvo[velha] = nil end   -- guardado e invisivel: volta a aparecer ao chamar
	n.Name = velha.Name; n.Parent = velha.Parent
	local olhoVelho = m:FindFirstChild("Lobo_Ancestral_Olhos", true); if olhoVelho and L.refugioSalvo then L.refugioSalvo[olhoVelho] = nil end
	local olho = trocarOlhos(m, nova, n, raiz); if olho and L.refugioSalvo and L.refugioSalvo[n] then L.refugioSalvo[olho] = L.refugioSalvo[n] end
	m:SetAttribute("MalhaIdade", nova.Parent.Name); velha:Destroy()
	return true
end
function I.padraoNatural(m, nome)                                          -- cor natural: troca a textura-base (a pelagem de missao fica por cima)
	local P = SS:FindFirstChild("Pelagens"); P = P and P:FindFirstChild("lobo_natural"); local src = P and P:FindFirstChild(nome or "")
	local sn = src and src:FindFirstChildOfClass("SurfaceAppearance"); local mp = m:FindFirstChild("Lobo_Ancestral_LOW", true)
	if not (sn and mp) then return false end
	local guarda = mp:FindFirstChild("PelagemOriginal"); local alvo = guarda or mp
	local v = alvo:FindFirstChildOfClass("SurfaceAppearance"); if v then v:Destroy() end
	local idade = m:GetAttribute("MalhaIdade"); local propria = idade and idade ~= "Adulto" and malhaDe(idade); propria = propria and propria:FindFirstChildOfClass("SurfaceAppearance")
	local s = (propria and TEXTURA_DA_IDADE[nome] and propria or sn):Clone(); s.Name = "SurfaceAppearance"
	local cor, tom = sn.Color, propria and not TEXTURA_DA_IDADE[nome] and TINTA[idade]
	s.Color = tom and Color3.new(cor.R * tom.R, cor.G * tom.G, cor.B * tom.B) or cor; s.Parent = alvo
	m:SetAttribute("PadraoNatural", nome); return true
end
-- 20/12 (pedido do usuario: "cresca progressivamente, sem crescer do nada"): o tamanho sobe sem parar, do tamanho de uma idade ao da proxima, e os
-- ossos vao do repouso de uma para o da outra. Na troca de idade o lobo ja tem a altura nova: so muda o corpo. Devolve tamanho, idade, fracao.
function I.tamanho(s)
	local nome, n = I.de({nasc = 0, bonus = s}, 0); local e, p = C.estagios[n], C.estagios[n + 1]
	if not p then return e.tamanho, nome, 0 end
	local f = math.clamp((s - e.desde) / (p.desde - e.desde), 0, 1)
	local novo = n == 1 and C.recem and 1 - (1 - C.recem.k) * (1 - math.clamp(s / C.recem.seg, 0, 1)) or 1      -- 26/12: sai do ovo do tamanho do ovo e chega ao Filhote logo
	return (e.tamanho + (p.tamanho - e.tamanho) * f) * novo, nome, f
end
local function repousoDe(nome) local P = SS:FindFirstChild("LoboAncestral_Idades"); local g = P and P:FindFirstChild(nome); return g and g:FindFirstChild("Repouso") end
local function porTamanho(L, s)                                                -- poe o lobo no tamanho da idade em segundos s
	local tam, nome, f = I.tamanho(s); local m = L.modelo; if L.idade ~= nome then return end
	L.vis = s; if math.abs(tam - m:GetScale()) < 0.0025 * tam and L.fCorpo and math.abs(f - L.fCorpo) < 0.02 then return end
	m:ScaleTo(tam)
	local _, n = estagio(nome); local a, b = repousoDe(nome), C.estagios[n + 1] and repousoDe(C.estagios[n + 1].nome)
	if a and b and L.idadeMalha == nome then
		if L.ossosDe ~= m:FindFirstChild("Lobo_Ancestral_LOW", true) then
			L.ossosDe = m:FindFirstChild("Lobo_Ancestral_LOW", true); L.ossos = {}
			for _, o in ipairs(m:GetDescendants()) do if o:IsA("Bone") and a:GetAttribute(o.Name) and b:GetAttribute(o.Name) then table.insert(L.ossos, o) end end
		end
		for _, o in ipairs(L.ossos) do local c = a:GetAttribute(o.Name):Lerp(b:GetAttribute(o.Name), f); o.CFrame = c.Rotation + c.Position * tam end
	end
	L.fCorpo = f; L.esc = tam; L.caixa = nil; L.chao = nil; L.assenta = true
end
-- poe a idade no lobo L (tamanho, vida, dano, velocidade, o que pode fazer). Usa a vida em fracao: crescer nunca cura nem fere.
function I.aplicar(L, nome)
	local e = estagio(nome); local m = L.modelo; if not e or not m.Parent then return false end
	if L.idade == nome then return true end
	local piv = m:GetPivot(); local antes = m:GetScale(); local fr = L.vida / (L.vidaMax or K.CFG_Vida)
	local temMalha = malhaDe(nome) ~= nil
	if temMalha or (L.idadeMalha and L.idadeMalha ~= nome) then m:ScaleTo(1); if trocarMalha(L, m, temMalha and nome or "Adulto") then L.idadeMalha = nome; I.padraoNatural(m, m:GetAttribute("PadraoNatural") or C.padroes[1].nome) end end
	m:ScaleTo(e.tamanho); m:PivotTo(piv); L.fCorpo = nil; L.vis = e.desde
	L.idade = nome; L.esc = e.tamanho; L.caixa = nil; L.chao = nil; L.assenta = true
	L.vidaMax = math.floor(K.CFG_Vida * e.vida + 0.5); L.vida = math.max(1, math.floor(L.vidaMax * math.clamp(fr, 0, 1) + 0.5))
	L.idDano = e.dano; L.idVel = e.vel; L.idEsq = e.esquiva; L.idAcoes = e.acoes
	if L.vida >= L.vidaMax then L.recuperando = nil end
	m:SetAttribute("VidaMax", L.vidaMax); m:SetAttribute("Vida", L.vida); m:SetAttribute("Idade", e.chave); m:SetAttribute("IdadeNome", e.rotulo)
	m:SetAttribute("PodeMontar", e.montar); m:SetAttribute("Forca", K.CFG_Forca)   -- Forca do Adulto: quem mede o porte (classePorte) aplica a idade uma vez
	local sela = m:FindFirstChild("Lobo_Ancestral_Sela", true); local corpo = m:FindFirstChild("Lobo_Ancestral_LOW", true)   -- 29/12: a sela aprovada aparece quando ja da para montar (como nos outros animais)
	if sela then local t = e.montar and L.donoUid and 0 or 1; local v = L.refugioSalvo and L.refugioSalvo[sela]; if v then v[1] = t end; if not v or corpo and corpo.Transparency < 0.5 then sela.Transparency = t end end
	local seat = m:FindFirstChild("Assento_Sela", true); local pr = seat and seat:FindFirstChildOfClass("ProximityPrompt")
	if pr and (not e.montar) then pr.Enabled = false elseif pr and L.dono and L.mont and L.mont.fase == "livre" and not m:GetAttribute("Nadando") and L.estado == "Livre" then pr.Enabled = true end
	if pr and L.refugioSalvo and L.refugioSalvo[pr] then L.refugioSalvo[pr] = {e.montar} end
	K.recalcular(L)
	if L.C.baseNome then local b = L.C.baseNome; L.ritmoApl = nil; L.C.base(b, 0.2, MARCHA[b] and L.velMult or 1) end
	log(string.format("[IDADE] %s: %s (tamanho %.2f -> %.2f, vida %d, dano x%.2f, malha %s)", m.Name, nome, antes, e.tamanho, L.vidaMax, e.dano, temMalha and "propria" or "do Adulto"))
	return true
end
-- passada no ritmo certo: perna menor = mais passos para a mesma velocidade (o clipe foi feito para o Adulto)
function I.adulto() return (estagio("Adulto") or { tamanho = 1 }).tamanho end      -- 29/12: tamanho do adulto (os selvagens tambem usam)
function I.prender(L)
	local base = L.C.base
	L.C.base = function(nome, fade, vel) return base(nome, fade, MARCHA[nome] and (vel or 1) / (L.esc or 1) or vel) end
end
function I.pode(L, acao) if not L.idAcoes or not C.ativas[acao] then return true end return L.idAcoes[acao] == true end

-- ------------------------------------------------------------------ lobo do jogador
local function regDe(uid) local r = R and R.dados[uid]; return r and r.carregado and r or nil end
function I.doJogador(uid, forcar)                                           -- poe no lobo a idade dos dados; devolve se mudou
	local reg, L = regDe(uid), loboDe(uid); if not (reg and L and valido(reg.d.cresc)) then return false end
	local real = I.segundos(reg.d.cresc); local _, _, falta = I.de(reg.d.cresc)
	L.modelo:SetAttribute("ProximaIdadeEm", falta and agora() + falta or nil)
	if L.modelo:GetAttribute("PadraoNatural") ~= reg.d.cresc.padrao then I.padraoNatural(L.modelo, reg.d.cresc.padrao) end
	local livre = L.estado == "Refugio" or (L.estado == "Livre" and not L.dashando and not L.virando and not L.nadando and not (L.ia and L.ia.defesa) and not L.modelo:GetAttribute("EmAtaque")
		and (not L.mont or L.mont.fase == "livre"))
	if not (forcar or livre) then return false end                             -- cresce quando estiver tranquilo (nunca no meio de golpe/montaria)
	local primeira = L.idade == nil
	-- tempo que o corpo ja mostra (vis) alcanca o tempo real aos poucos: acao que adianta vira um crescimento suave, sem pulo
	local vis = real
	if not (forcar or primeira or L.estado == "Refugio") and L.vis and real > L.vis then
		local t = I.tamanho(L.vis)
		if I.tamanho(real) - t > C.passoTamanho * t then
			local a, b = L.vis, real                                            -- maior tempo que cabe num passo
			for _ = 1, 24 do local x = (a + b) / 2; if I.tamanho(x) - t > C.passoTamanho * t then b = x else a = x end end
			vis = b
		end
	end
	L.crescendo = vis < real or nil
	local _, nome = I.tamanho(vis)
	if L.idade == nome then porTamanho(L, vis); return false end
	I.aplicar(L, nome); porTamanho(L, vis)
	if not primeira then
		L.modelo:SetAttribute("CresceuEm", agora())
		local re = game:GetService("ReplicatedStorage"):FindFirstChild("LoboRefugio"); if re and L.dono then re:FireClient(L.dono, "aviso", "Seu lobo cresceu: " .. estagio(nome).rotulo) end
	end
	return true
end
function I.garantir(uid, reg)                                               -- ao carregar: perfil antigo com lobo vira Adulto; ovo pendente nao ganha idade
	if reg.d.lobo and not valido(reg.d.cresc) then reg.d.cresc = I.legado(); return true end
	if valido(reg.d.cresc) and reg.d.cresc.v ~= 2 then reg.d.cresc = migrar(reg.d.cresc); return true end
	return false
end
-- acoes que adiantam o crescimento (so com o lobo do jogador; teto por dia). Devolve os segundos ganhos.
function I.ganhar(uid, acao)
	local reg = regDe(uid); local v = C.adianta[acao]; if not (reg and v and valido(reg.d.cresc)) then return 0 end
	local c = table.clone(migrar(reg.d.cresc)); local dia = math.floor(agora() / 86400)
	if c.dia ~= dia then c.ant = c.dia and {dia = c.dia, v = c.hoje or 0} or nil; c.dia = dia; c.hoje = 0 end
	local g = math.min(v, C.tetoDia - (c.hoje or 0)); if g <= 0 then return 0 end
	c.bonus = (c.bonus or 0) + g; c.hoje = (c.hoje or 0) + g; reg.d.cresc = c; R.sujar(uid)
	log(string.format("[IDADE] %d: %s adiantou %d s (hoje %d de %d)", uid, acao, g, c.hoje, C.tetoDia))
	I.doJogador(uid); return g
end

-- ------------------------------------------------------------------ 20/12 lote "Lobo companheiro": briga
-- decisoes do usuario: (1) selvagem que ataca so o lobo: o lobo revida (mesma luta da defesa do dono, ate 35 studs do dono, para quando o
-- dono manda); (2) Filhote nao luta: foge para tras do dono. Golpe de jogador ou do animal dele no lobo segue como era (so o medo vale).
function I.medo(L, ag)
	local e = L.idade and estagio(L.idade); if not (e and e.medo) then return false end
	L.medoDe = ag; L.medoAte = os.clock() + C.medo.seg
	if not L.modelo:GetAttribute("ComMedo") then
		L.modelo:SetAttribute("ComMedo", true); if K.pararGesto then K.pararGesto(L) end
		log("[IDADE] " .. L.modelo.Name .. ": com medo de " .. ag.Name)
	end
	if L.ia and L.ia.descanso then L.ia.levanta = true; L.ia.pressa = true end
	return true
end
function I.semMedo(L) L.medoDe = nil; L.medoAte = nil; L.modelo:SetAttribute("ComMedo", nil) end
local function plano(v) return Vector3.new(v.X, 0, v.Z) end
function I.esconder(L, dono)                                                -- ponto atras do dono, do lado contrario ao agressor; nil = passou
	local ag, t, M = L.medoDe, os.clock(), C.medo
	local h = ag and ag:FindFirstChildOfClass("Humanoid")
	if not ag or t >= L.medoAte or not ag.Parent or (ag:GetAttribute("Vida") or 1) <= 0 or (h and h.Health <= 0) or not estagio(L.idade).medo then I.semMedo(L); return nil end
	local fora = plano(dono - ag:GetPivot().Position)
	if fora.Magnitude > M.raio then I.semMedo(L); return nil end
	local rel = plano(L.modelo:GetPivot().Position - dono)
	if fora.Magnitude < 0.5 then fora = rel.Magnitude > 0.1 and rel or Vector3.zAxis end
	local u = fora.Unit; local lado = Vector3.new(-u.Z, 0, u.X)
	if L.seguindo and L.gesto and K.pararGesto then K.pararGesto(L) end
	if not L.seguindo and not L.gesto and t >= (L.medoGanido or 0) then       -- encolhido atras do dono: gane
		L.medoGanido = t + M.ganido; L.gesto = {nome = "Ganido", f = L.C.acao("Ganido", 0.3), ate = t + 3.6, ini = t, fase = 1}
	end
	if rel:Dot(u) < 0.5 then return dono + lado * (rel:Dot(lado) < 0 and -1 or 1) * M.dist * 0.75 + u * M.dist end   -- esta na frente: contorna o dono
	return dono + u * M.dist
end
function I.loboAtacado(L, ag)
	if not L.dono or L.montada or typeof(ag) ~= "Instance" or not ag:IsA("Model") or ag == L.dono.Character then return end
	local LA = K.lobos[ag]
	local deJogador = Players:GetPlayerFromCharacter(ag) ~= nil or (ag:GetAttribute("DonoUserId") or 0) ~= 0 or (LA ~= nil and LA.dono ~= nil)
	if deJogador then I.medo(L, ag); return end
	local r = L.dono.Character and L.dono.Character.PrimaryPart
	if r and (r.Position - ag:GetPivot().Position).Magnitude <= C.medo.raio then K.donoAtacado(L.dono, ag, true) end
end

local passeio = {}                                                         -- uid -> {pos, soma} (andar junto com o lobo)
function I.iniciar(ctx)
	R, K, log, loboDe = ctx.R, ctx.K, ctx.log, ctx.loboDe
	I.passo = function()
		for _, plr in ipairs(Players:GetPlayers()) do
			local uid = plr.UserId; local reg, L = regDe(uid), loboDe(uid)
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			local junto = reg and L and valido(reg.d.cresc) and hrp and L.estado ~= "Refugio" and L.estado ~= "Retirado" and L.vida > 0
				and (hrp.Position - L.modelo:GetPivot().Position).Magnitude <= C.perto
			local p = passeio[uid]
			if junto then
				if p then
					local d = plano(hrp.Position - p.pos).Magnitude
					if d > 2 and d <= 200 then p.soma += d end                         -- parado nao conta; teleporte tambem nao
					p.pos = hrp.Position
					if p.soma >= C.passeioStuds then p.soma -= C.passeioStuds; I.ganhar(uid, "passear") end
				else passeio[uid] = {pos = hrp.Position, soma = 0} end
			elseif p and hrp then p.pos = hrp.Position end
			if reg and L and valido(reg.d.cresc) then I.doJogador(uid) end
		end
	end
	Players.PlayerRemoving:Connect(function(p) passeio[p.UserId] = nil end)
	task.spawn(function()                                                      -- enquanto o corpo alcanca o tempo adiantado: passos pequenos
		while true do
			task.wait(C.passoSeg)
			for _, plr in ipairs(Players:GetPlayers()) do local L = loboDe(plr.UserId); if L and L.crescendo then local ok, e = pcall(I.doJogador, plr.UserId); if not ok then L.crescendo = nil; log("[IDADE] crescer: " .. tostring(e)) end end end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(5); local ok, e = pcall(I.passo); if not ok then log("[IDADE] passo: " .. tostring(e)) end
		end
	end)
end
return I
