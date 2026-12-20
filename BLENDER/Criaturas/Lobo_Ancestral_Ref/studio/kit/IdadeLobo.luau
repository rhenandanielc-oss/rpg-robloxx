-- IdadeLobo (ModuleScript filho de LoboKit_Servidor) - 20/12/2026 lote "Finalizar o Lobo Ancestral" [PROVISORIO]
-- Oficial (RPG_02): Ovo + Filhote, Jovem, Pre-adulto, Adulto, Anciao; cresce tambem offline; montaria so desde o Adulto; Anciao
-- mais imponente. Numeros: ESTATISTICAS_POR_IDADE.md [PROPOSTA] e CFG.Idade [PROVISORIO].
-- Dados (registro do Refugio): d.cresc = {nasc = hora do servidor, bonus = segundos ganhos com o dono, padrao = cor natural}.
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
function I.novo(t) return {nasc = t or agora(), bonus = 0, padrao = I.sortear()} end
function I.legado(t) return {nasc = (t or agora()) - estagio("Adulto").desde, bonus = 0, padrao = C.padroes[1].nome, legado = true} end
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
	if not valido(a) then return valido(b) and table.clone(b) or nil end
	if not valido(b) then return table.clone(a) end
	local r = table.clone(a)
	r.nasc = math.min(a.nasc, b.nasc)
	if a.nasc == b.nasc or (a.legado and b.legado) then r.bonus = (a.bonus or 0) + math.max(0, (b.bonus or 0) - (valido(base) and base.nasc == b.nasc and base.bonus or 0))
	else r.bonus = math.max(a.bonus or 0, b.bonus or 0) end
	r.padrao = a.padrao or b.padrao; r.legado = (a.legado or b.legado) or nil
	return r
end

-- ------------------------------------------------------------------ corpo
local function malhaDe(nome)
	local P = SS:FindFirstChild("LoboAncestral_Idades"); local m = P and P:FindFirstChild(nome)
	return m and m:FindFirstChild("Lobo_Ancestral_LOW", true)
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
	n.Name = velha.Name; n.Parent = velha.Parent; velha:Destroy()
	return true
end
function I.padraoNatural(m, nome)                                          -- cor natural: troca a textura-base (a pelagem de missao fica por cima)
	local P = SS:FindFirstChild("Pelagens"); P = P and P:FindFirstChild("lobo_natural"); local src = P and P:FindFirstChild(nome or "")
	local sn = src and src:FindFirstChildOfClass("SurfaceAppearance"); local mp = m:FindFirstChild("Lobo_Ancestral_LOW", true)
	if not (sn and mp) then return false end
	local guarda = mp:FindFirstChild("PelagemOriginal"); local alvo = guarda or mp
	local v = alvo:FindFirstChildOfClass("SurfaceAppearance"); if v then v:Destroy() end
	local s = sn:Clone(); s.Name = "SurfaceAppearance"; s.Parent = alvo
	m:SetAttribute("PadraoNatural", nome); return true
end
-- poe a idade no lobo L (tamanho, vida, dano, velocidade, o que pode fazer). Usa a vida em fracao: crescer nunca cura nem fere.
function I.aplicar(L, nome)
	local e = estagio(nome); local m = L.modelo; if not e or not m.Parent then return false end
	if L.idade == nome then return true end
	local piv = m:GetPivot(); local antes = m:GetScale(); local fr = L.vida / (L.vidaMax or K.CFG_Vida)
	local temMalha = malhaDe(nome) ~= nil
	if temMalha or (L.idadeMalha and L.idadeMalha ~= nome) then m:ScaleTo(1); if trocarMalha(L, m, temMalha and nome or "Adulto") then L.idadeMalha = nome end end
	m:ScaleTo(e.tamanho); m:PivotTo(piv)
	L.idade = nome; L.esc = e.tamanho; L.caixa = nil; L.chao = nil; L.assenta = true
	L.vidaMax = math.floor(K.CFG_Vida * e.vida + 0.5); L.vida = math.max(1, math.floor(L.vidaMax * math.clamp(fr, 0, 1) + 0.5))
	L.idDano = e.dano; L.idVel = e.vel; L.idEsq = e.esquiva; L.idAcoes = e.acoes
	if L.vida >= L.vidaMax then L.recuperando = nil end
	m:SetAttribute("VidaMax", L.vidaMax); m:SetAttribute("Vida", L.vida); m:SetAttribute("Idade", e.chave); m:SetAttribute("IdadeNome", e.rotulo)
	m:SetAttribute("PodeMontar", e.montar); m:SetAttribute("Forca", K.CFG_Forca)   -- Forca do Adulto: quem mede o porte (classePorte) aplica a idade uma vez
	local seat = m:FindFirstChild("Assento_Sela", true); local pr = seat and seat:FindFirstChildOfClass("ProximityPrompt")
	if pr and (not e.montar) then pr.Enabled = false elseif pr and L.dono and L.mont and L.mont.fase == "livre" and not m:GetAttribute("Nadando") and L.estado == "Livre" then pr.Enabled = true end
	if pr and L.refugioSalvo and L.refugioSalvo[pr] then L.refugioSalvo[pr] = {e.montar} end
	K.recalcular(L)
	if L.C.baseNome then local b = L.C.baseNome; L.ritmoApl = nil; L.C.base(b, 0.2, MARCHA[b] and L.velMult or 1) end
	log(string.format("[IDADE] %s: %s (tamanho %.2f -> %.2f, vida %d, dano x%.2f, malha %s)", m.Name, nome, antes, e.tamanho, L.vidaMax, e.dano, temMalha and "propria" or "do Adulto"))
	return true
end
-- passada no ritmo certo: perna menor = mais passos para a mesma velocidade (o clipe foi feito para o Adulto)
function I.prender(L)
	local base = L.C.base
	L.C.base = function(nome, fade, vel) return base(nome, fade, MARCHA[nome] and (vel or 1) / (L.esc or 1) or vel) end
end
function I.pode(L, acao) if not L.idAcoes or not C.ativas[acao] then return true end return L.idAcoes[acao] == true end

-- ------------------------------------------------------------------ lobo do jogador
local function regDe(uid) local r = R and R.dados[uid]; return r and r.carregado and r or nil end
function I.doJogador(uid, forcar)                                           -- poe no lobo a idade dos dados; devolve se mudou
	local reg, L = regDe(uid), loboDe(uid); if not (reg and L and valido(reg.d.cresc)) then return false end
	local nome, _, falta = I.de(reg.d.cresc)
	L.modelo:SetAttribute("ProximaIdadeEm", falta and agora() + falta or nil)
	if L.modelo:GetAttribute("PadraoNatural") ~= reg.d.cresc.padrao then I.padraoNatural(L.modelo, reg.d.cresc.padrao) end
	if L.idade == nome then return false end
	local livre = L.estado == "Refugio" or (L.estado == "Livre" and not L.dashando and not L.virando and not L.nadando and not (L.ia and L.ia.defesa) and not L.modelo:GetAttribute("EmAtaque")
		and (not L.mont or L.mont.fase == "livre"))
	if not (forcar or livre) then return false end                             -- cresce quando estiver tranquilo (nunca no meio de golpe/montaria)
	local primeira = L.idade == nil
	I.aplicar(L, nome)
	if not primeira then
		L.modelo:SetAttribute("CresceuEm", agora())
		local re = game:GetService("ReplicatedStorage"):FindFirstChild("LoboRefugio"); if re and L.dono then re:FireClient(L.dono, "aviso", "Seu lobo cresceu: " .. estagio(nome).rotulo) end
	end
	return true
end
function I.garantir(uid, reg)                                               -- ao carregar: perfil antigo com lobo vira Adulto; ovo pendente nao ganha idade
	if reg.d.lobo and not valido(reg.d.cresc) then reg.d.cresc = I.legado(); return true end
	return false
end
function I.iniciar(ctx)
	R, K, log, loboDe = ctx.R, ctx.K, ctx.log, ctx.loboDe
	I.passo = function(dt)                                                    -- tempo com o dono conta mais (atividade)
		for _, plr in ipairs(Players:GetPlayers()) do
			local uid = plr.UserId; local reg, L = regDe(uid), loboDe(uid)
			if reg and L and valido(reg.d.cresc) then
				local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if hrp and L.estado ~= "Refugio" and L.estado ~= "Retirado" and L.vida > 0 and (hrp.Position - L.modelo:GetPivot().Position).Magnitude <= C.perto
					and (plr.Character:GetAttribute("AndouEm") or 0) >= os.clock() - C.paradoAte then
					local c = table.clone(reg.d.cresc); c.bonus = (c.bonus or 0) + dt * C.bonusJunto; reg.d.cresc = c; R.sujar(uid)
				end
				I.doJogador(uid)
			end
		end
	end
	local ultPos = {}
	task.spawn(function()
		while true do
			local t0 = os.clock(); task.wait(5)
			for _, plr in ipairs(Players:GetPlayers()) do                          -- parado muito tempo (AFK) nao acelera
				local h = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if h then if not ultPos[plr] or (ultPos[plr] - h.Position).Magnitude > 2 then plr.Character:SetAttribute("AndouEm", os.clock()) end; ultPos[plr] = h.Position end
			end
			for p in pairs(ultPos) do if not p.Parent then ultPos[p] = nil end end
			local ok, e = pcall(I.passo, os.clock() - t0); if not ok then log("[IDADE] passo: " .. tostring(e)) end
		end
	end)
end
return I
