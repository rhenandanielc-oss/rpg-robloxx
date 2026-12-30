-- CrocodiloJogador (ModuleScript em ServerStorage) - 20/12/2026 lote "Crocodilo completo para o jogo" (lista aprovada: "sim prossiga").
-- UM CROCODILO POR JOGADOR + progresso (ovo, aparencias, missoes). Quem usa: CrocodiloJogador_Servidor (liga), NinhoCrocodilo_Servidor,
-- SkinsCrocodilo_Servidor, MissoesCrocodilo_Servidor e, no jogo, o Refugio/missoes/bancada (encaixes abaixo).
-- Ninguem ganha crocodilo ao entrar (regra do usuario 14/12): so quem chocou o ovo.
-- Cada crocodilo de jogador = pasta propria em workspace.Fauna_CrocodiloPrimordial (modelo, sela, pedidos) + copia propria dos modulos,
-- igual aos selvagens: nada e dividido entre dois crocodilos.
-- ENCAIXES PARA O JOGO:
--   J.dados(uid)              tabela do jogador (nil = ainda nao carregou)          J.mudou(uid)   avise depois de mexer nela
--   J.bloqueioOvo(plr)        texto do motivo, ou nil se pode pegar o ovo
--   J.receberOvo(plr, volta)  guarda o ovo. Se o jogo definir J.aoReceberOvo = function(plr, volta) return true end, o ovo vai para la
--                             (ex.: ninho da regiao "pantano" do Refugio) e o jogo chama J.nascer(plr) quando ele chocar
--   J.aoPegarItem             se o jogo definir function(plr, item, n) return true end, a pele pega do chao vai para la (ex.: darItem do Refugio)
--   J.nascer(plr)             o jogador passa a ter o crocodilo FILHOTE (nasce ao lado dele e cresce: modulo IdadeCrocodilo)
--   J.porIdade(uid, chave)    (teste) poe na idade pedida
--   J.missoes(uid)            lista no formato da aba Missoes do menu da pata (a mesma do Lobo)
--   J.Mudou.Event(uid)        algo mudou (dados, aparencia, missao)
-- RETORNO: desligar CrocodiloJogador_Servidor, NinhoCrocodilo_Servidor e MissoesCrocodilo_Servidor.
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local DADOS = require(SS:WaitForChild("CrocodiloDados"))
local PILOTO = SS:WaitForChild("Crocodilo_Piloto")
local MOLDE = SS:WaitForChild("CrocodiloJogador_Molde")
local IDADE = require(PILOTO:WaitForChild("IdadeCrocodilo"))   -- 20/12 lote "Idades no jogo"
local CORPOS = SS:FindFirstChild("CrocodiloIdades")          -- um molde por idade (menos o Adulto, que e o MOLDE)
local MODULOS = {"PoderesTeste", "TestePlayCrocodilo", "ConfigPoderes_Teste", "EncaixeBoca", "IACrocodilo"}
local J = {}
local ev = Instance.new("BindableEvent"); J.Mudou = ev
J.C = {longe = 60, salvar_cada = 120, salvar_logo = 6}                       -- [PROVISORIO] personagem renasceu a mais disto do crocodilo = ele vem para perto
-- 20/12 decisao do usuario: aparencias por MISSAO (quantidades [PROVISORIO]); a lendaria fica "Em breve"
J.MISSOES = {
	{skin = "bronze_rio", campo = "territorios", alvo = 5, parte = "Territórios", texto = "Visite territórios do Pântano montado no seu crocodilo"},
	{skin = "pantano_escuro", campo = "selvagens", alvo = 25, parte = "Crocodilos", texto = "Derrote crocodilos selvagens com o seu crocodilo"},
	{skin = "albino", campo = "emboscadas", alvo = 10, parte = "Animais", texto = "Derrote animais de outras espécies por emboscada na água"},
	{skin = "lendario", breve = true, texto = "Em breve"},
}
local reg = {}                                                -- [uid] = {d, ok, sujo, croc, logo}
local pend = {}                                               -- 20/12 lote "Gravacao": [uid] = registro de quem saiu e ainda nao terminou de gravar
local function log(f, ...) print("[CrocodiloJogador] " .. string.format(f, ...)) end
local function novoDado() return {v = 1, tem = false, vida = 1, ovo = false, ninhoVolta = 0, skins = {base = true}, escolha = "base", territorios = {}, selvagens = 0, emboscadas = 0, fixada = "",
	peles = {itens = {}, pecas = {}, vestida = false}} end

local fauna = workspace:FindFirstChild("Fauna_CrocodiloPrimordial") or Instance.new("Folder"); fauna.Name = "Fauna_CrocodiloPrimordial"; fauna.Parent = workspace
local mods = SS:FindFirstChild("CrocodiloMapa_Mods") or Instance.new("Folder"); mods.Name = "CrocodiloMapa_Mods"; mods.Parent = SS

function J.dados(uid) local r = reg[uid]; return r and r.ok and r.d or nil end
function J.crocDe(uid) local r = reg[uid]; return r and r.croc end
function J.mudou(uid) local r = reg[uid]; if r then r.sujo = true; r.rev = (r.rev or 0) + 1; r.logo = r.logo or os.clock() + J.C.salvar_logo; ev:Fire(uid) end end   -- grava em ate 6 s

-- ------------------------------------------------------------ o crocodilo
local function hrpDe(plr) local c = plr.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); return h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") or nil end
local function aoLado(hrp) local p = hrp.Position + hrp.CFrame.RightVector * 12; local l = hrp.CFrame.LookVector * Vector3.new(1, 0, 1); return CFrame.lookAt(p, p + (l.Magnitude > 0.05 and l.Unit or Vector3.zAxis)) end
local function guardar(uid)                                   -- vida e refugio do crocodilo vivo -> dados
	local r = reg[uid]; local c = r and r.croc; if not (c and r.ok and c.m.Parent) then return end
	local max = c.M.vidaMax or 1; local v = (c.m:GetAttribute("VidaTeste") or max) / max
	if c.m:GetAttribute("Incapacitado") then                   -- caido ou no refugio: volta pelo Chamar (a espera continua contando)
		r.d.refugioDesde = r.d.refugioDesde or os.time() - math.floor(workspace:GetServerTimeNow() - (c.m:GetAttribute("RefugioDesde") or workspace:GetServerTimeNow()))
	else r.d.refugioDesde = nil; r.d.vida = math.clamp(v, 0.05, 1) end
end
local function criar(plr, cf, direto, chave)                    -- 20/12 Crescer devagar: direto=false fica no tamanho do inicio da idade; chave = idade do corpo
	local uid = plr.UserId; local r = reg[uid]; if not (r and r.ok and r.d.tem) or r.croc or r.criando then return end
	r.criando = true
	local nome = "Crocodilo_J" .. uid
	local velha = fauna:FindFirstChild(nome); if velha then velha:Destroy() end
	if not IDADE.valido(r.d.cresc) then r.d.cresc = IDADE.legado(); r.sujo = true end   -- quem ja tinha crocodilo continua Adulto
	local idade = (chave and IDADE.estagio(chave)) or IDADE.de(r.d.cresc); local corpo = CORPOS and CORPOS:FindFirstChild(idade.chave)
	if idade.chave ~= "Adulto" and not corpo then warn("[CrocodiloJogador] sem corpo de " .. idade.chave .. ": usa o Adulto"); idade = IDADE.estagio("Adulto") end
	local raiz = (corpo or MOLDE):Clone(); raiz.Name = nome; raiz:SetAttribute("DonoUserId", uid)
	local m = raiz.Crocodilo_Primordial
	m:SetAttribute("Especie", "CrocodiloPrimordial"); m:SetAttribute("DonoUserId", uid); IDADE.marcar(m, idade); m:SetAttribute("CorpoIdade", idade.chave)
	for _, x in ipairs({m, raiz.Crocodilo_Sela}) do x.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end   -- poucos por servidor: nenhuma tela perde o crocodilo nem a sela (PerPlayer escondia a sela dos outros no teste)
	Instance.new("AnimationController", raiz.Crocodilo_Sela).Name = "MarcaCriatura"   -- 21/12: a camera do jogo so ignora criaturas; a sela contava como cenario e a camera entrava na cabeca do cavaleiro
	local sela = raiz.Crocodilo_Sela; local relSela = m:GetPivot():ToObjectSpace(sela:GetPivot())
	m:PivotTo(cf); sela:PivotTo(cf * relSela)                 -- 21/12: fora do mundo a solda nao leva a sela junto (ela ficava no lugar do molde e o crocodilo aparecia sem sela)
	raiz.Parent = fauna; CS:AddTag(m, "CrocodiloPrimordial")
	local pasta = Instance.new("Folder"); pasta.Name = nome
	for _, n in ipairs(MODULOS) do PILOTO[n]:Clone().Parent = pasta end
	local rv = Instance.new("ObjectValue"); rv.Name = "Raiz"; rv.Value = raiz; rv.Parent = pasta; pasta.Parent = mods
	local c = {raiz = raiz, m = m, pasta = pasta, idade = idade.chave}
	local ok, e = pcall(function()
		local CFG = require(pasta.ConfigPoderes_Teste); CFG.SoBonecos = false; IDADE.ajustar(CFG, idade)
		local M = require(pasta.PoderesTeste); c.M = M; M.vidaMax = CFG.Escamas.vida
		M.posicionar(cf); M.contrato()
		log("%s: montaria %s", plr.Name, tostring(M.montariaIniciar()))
		local golpe = Instance.new("BindableEvent"); golpe.Name = "ReceberGolpe"; golpe.Parent = pasta      -- mesma entrada de dano dos selvagens
		golpe.Event:Connect(function(dano, ponto, passiva, op)
			if typeof(dano) ~= "number" or m:GetAttribute("Incapacitado") then return end
			op = type(op) == "table" and op or {}
			local ag = op.agressor; local pa = typeof(ag) == "Instance" and Players:GetPlayerFromCharacter(ag)
			local du = pa and pa.UserId or (typeof(ag) == "Instance" and tonumber(ag:GetAttribute("DonoUserId"))) or 0   -- 20/12: vale tambem para o animal de outro jogador
			if M.emZonaSegura(m:GetPivot().Position) then return end
			if du ~= 0 and (du == uid or workspace:GetAttribute("PvPAtivo") ~= true) then return end   -- o dono nao fere o proprio; outro jogador so com PvP
			M.receberGolpe(dano, typeof(ponto) == "Vector3" and ponto or m:GetPivot().Position, passiva == true, op)
		end)
	end)
	r.criando = nil
	if not ok then warn("[CrocodiloJogador] " .. nome .. ": " .. tostring(e)); if c.M and c.M.encerrar then pcall(c.M.encerrar) end; raiz:Destroy(); pasta:Destroy(); return end
	r.croc = c
	if r.d.refugioDesde then c.M.noRefugio(workspace:GetServerTimeNow() - (os.time() - r.d.refugioDesde)); r.d.refugioDesde = nil
	elseif r.d.vida < 1 then m:SetAttribute("VidaTeste", c.M.vidaMax * r.d.vida); c.M.regenerar() end
	if direto ~= false and not chave then                     -- 20/12 Crescer devagar: ja no tamanho de agora (entrar, renascer, Chamar)
		local tam, n = IDADE.tamanho(r.d.cresc); local _, ni = IDADE.estagio(idade.chave)
		if n == ni and math.abs(tam - c.M.escala) > 1e-4 then c.M.reescalar(tam) end
	elseif direto == false then c.crescendo = true end
	ev:Fire(uid); log("crocodilo de %s no mundo (%s, vida %.0f%%)", plr.Name, idade.rotulo, r.d.vida * 100)
	return c
end
local function tirar(uid)
	local r = reg[uid]; local c = r and r.croc; if not c then return end
	r.croc = nil
	pcall(c.M.encerrar); c.raiz:Destroy(); c.pasta:Destroy()
end
J.tirar = tirar                                              -- 26/12: (teste) tira o crocodilo do mundo
function J.nascer(plr, cf)
	local d = J.dados(plr.UserId); local hrp = hrpDe(plr)
	if not d or d.tem then return false end
	d.tem = true; d.cresc = IDADE.novo(); d.ovo = false; d.ovoFim = nil; d.vida = 1; d.refugioDesde = nil; J.mudou(plr.UserId)
	if hrp or cf then criar(plr, cf or aoLado(hrp)) end
	return true
end

-- ------------------------------------------------------------ 20/12 crescimento: so troca de corpo com ele tranquilo (livre, sem golpe, sem cavaleiro)
local ultPos, andouEm = {}, {}
local function tranquilo(c)
	local m = c.m; local f = m:GetAttribute("FaseMontaria"); local e = c.M.estado()
	return m.Parent and (f == nil or f == "livre") and not e.poder and not m:GetAttribute("Incapacitado") and not m:GetAttribute("Defendendo") and not m:GetAttribute("Submerso")
end
local function crescer(uid, dt)
	local r = reg[uid]; local c = r and r.croc; local plr = Players:GetPlayerByUserId(uid)
	if not (c and r.ok and plr) or r.criando or not IDADE.valido(r.d.cresc) then return end
	local hrp = hrpDe(plr)
	if hrp then
		if not ultPos[uid] or (ultPos[uid] - hrp.Position).Magnitude > 2 then andouEm[uid] = os.clock() end; ultPos[uid] = hrp.Position
		if not c.m:GetAttribute("Incapacitado") and (hrp.Position - c.m:GetPivot().Position).Magnitude <= IDADE.perto and os.clock() - (andouEm[uid] or 0) <= IDADE.paradoAte then
			r.d.cresc.bonus = (r.d.cresc.bonus or 0) + dt * IDADE.bonusJunto; r.sujo = true
		end
	end
	local e, n, falta = IDADE.de(r.d.cresc); c.m:SetAttribute("ProximaIdadeEm", falta and os.time() + falta or nil)
	local _, atual = IDADE.estagio(c.idade)
	if (n < atual and not r.forcar) or not tranquilo(c) then return end   -- nunca rejuvenesce; so cresce tranquilo (livre, sem golpe, sem cavaleiro, sem submergir)
	-- 20/12 lote "Crescer devagar": dentro da idade o corpo cresce aos poucos; antes de trocar de corpo chega ao tamanho em que a proxima
	-- idade comeca, e o corpo novo nasce nesse tamanho (sem pulo). O tempo adiantado alcanca em passos de IDADE.passo.
	if n == atual and not r.forcar then
		local alvo = IDADE.tamanho(r.d.cresc); local s = c.M.escala
		if alvo > s * (1 + IDADE.minimo) or (c.crescendo and alvo > s) then
			local passo = math.min(alvo, s * (1 + IDADE.passo)); c.M.reescalar(passo); c.crescendo = passo < alvo or nil
		else c.crescendo = nil end
		return
	end
	local direto = r.forcar; r.forcar = nil
	local chave
	if not direto then
		local fim, tf = IDADE.estagios[atual + 1], IDADE.fim(atual); local s = c.M.escala   -- tf: tamanho em que o corpo novo e visto igual
		if s < tf * (1 - 1e-4) then c.M.reescalar(math.min(tf, s * (1 + IDADE.passo))); c.crescendo = true; return end
		chave = fim.chave                                         -- uma idade por vez
	end
	local cf = c.m:GetPivot(); local _, yw = cf:ToOrientation(); guardar(uid); tirar(uid)
	local novo = criar(plr, CFrame.new(cf.Position) * CFrame.Angles(0, yw, 0), direto and true or false, chave)
	if novo then novo.m:SetAttribute("CresceuEm", workspace:GetServerTimeNow()); log("%s: o crocodilo cresceu -> %s", plr.Name, IDADE.estagio(novo.idade).rotulo) end
	J.mudou(uid)
end
function J.porIdade(uid, chave)                               -- (teste/video) poe na idade pedida, mesmo mais nova
	local r = reg[uid]; local e = IDADE.estagio(chave); if not (r and r.ok and r.d.tem and e) then return false end
	r.d.cresc = {nasc = os.time() - e.desde, bonus = 0}; r.forcar = true; crescer(uid, 0); return r.croc ~= nil and r.croc.idade == chave
end

-- ------------------------------------------------------------ ovo
function J.bloqueioOvo(plr)
	local d = J.dados(plr.UserId)
	if not d then return "os dados ainda nao carregaram" elseif d.tem then return "ja tem crocodilo" elseif d.ovo then return "ja tem um ovo"
	elseif d.ninhoVolta > os.time() then return string.format("o ninho volta para ele em %d s", d.ninhoVolta - os.time()) end
end
function J.receberOvo(plr, volta)
	local d = J.dados(plr.UserId); if J.bloqueioOvo(plr) then return false end
	d.ninhoVolta = volta; plr:SetAttribute("NinhoCrocodiloVolta", volta)
	if not (J.aoReceberOvo and J.aoReceberOvo(plr, volta)) then d.ovo = true; plr:SetAttribute("OvoCrocodilo", true) end
	J.mudou(plr.UserId); return true
end

-- ------------------------------------------------------------ missoes das aparencias
local function feito(d, ms) local v = d[ms.campo]; if type(v) == "table" then local n = 0; for _ in pairs(v) do n += 1 end; return n end; return v or 0 end
function J.progresso(uid, skin)
	local d = J.dados(uid); if not d then return nil end
	for _, ms in ipairs(J.MISSOES) do if ms.skin == skin then
		if ms.breve then return {breve = true, texto = ms.texto} end
		return {feito = math.min(feito(d, ms), ms.alvo), alvo = ms.alvo, texto = ms.texto, parte = ms.parte}
	end end
end
local function conferir(uid)
	local d = J.dados(uid)
	for _, ms in ipairs(J.MISSOES) do if not ms.breve and not d.skins[ms.skin] and feito(d, ms) >= ms.alvo then d.skins[ms.skin] = true; log("%d liberou a aparencia %s", uid, ms.skin) end end
	J.mudou(uid)
end
function J.contar(uid, campo, chave)                          -- territorios: chave = qual; os outros: +1
	local d = J.dados(uid); if not d then return end
	if campo == "territorios" then if d.territorios[chave] then return end; d.territorios[chave] = true
	elseif campo == "selvagens" or campo == "emboscadas" then d[campo] += 1 else return end
	conferir(uid)
end
function J.missoes(uid, nomes)                                -- nomes[skin] = nome da aparencia (da Config)
	local d = J.dados(uid); local l = {}; if not d then return l end
	for _, ms in ipairs(J.MISSOES) do
		local nome = "Crocodilo: " .. (nomes and nomes[ms.skin] or ms.skin)
		if ms.breve then table.insert(l, {id = "croc_" .. ms.skin, nome = nome, texto = ms.texto, partes = {}, feita = false, breve = true})
		else table.insert(l, {id = "croc_" .. ms.skin, nome = nome, texto = ms.texto, partes = {{ms.parte, math.min(feito(d, ms), ms.alvo), ms.alvo}}, feita = d.skins[ms.skin] == true}) end
	end
	return l
end

-- ------------------------------------------------------------ entrar, renascer, sair
local function salvar(uid, quem)                               -- quem = registro de quem ja saiu
	local r = quem or reg[uid]; if not (r and r.ok) then return false end
	if not quem then guardar(uid) end
	r.logo = nil; local rev = r.rev or 0
	local ok, res, juntou = pcall(DADOS.salvar, uid, r.d)
	if not (ok and res) then r.sujo = true; warn("[CrocodiloJogador] nao salvou " .. uid .. ": tenta de novo" .. (ok and "" or " (" .. tostring(res) .. ")")); return false end
	if (r.rev or 0) == rev then r.sujo = false end
	if juntou and reg[uid] == r then                           -- veio coisa de outro servidor: a tela e o crocodilo acompanham
		local plr = Players:GetPlayerByUserId(uid); if plr then plr:SetAttribute("NinhoCrocodiloVolta", r.d.ninhoVolta); plr:SetAttribute("OvoCrocodilo", r.d.ovo and not r.d.ovoFim or nil); plr:SetAttribute("OvoCrocodiloFim", r.d.ovo and r.d.ovoFim or nil) end
		ev:Fire(uid)
	end
	return true
end
local function salvarPend(uid)                                -- quem saiu: continua tentando neste servidor
	local r = pend[uid]; if not r or r.saindo then return end
	r.saindo = true; local ok = salvar(uid, r); r.saindo = nil
	if ok and pend[uid] == r then pend[uid] = nil end
end
-- 21/12 lote rpg_roblox: o crocodilo tambem defende o dono de animais que nao avisam (o Lobo so avisa os lobos). O golpe dos animais do jogo
-- poe o mesmo UltimoCombate em quem bateu e em quem apanhou: se o dono acabou de perder vida, quem tem a mesma marca e o agressor.
local function vigiarDono(plr, ch)
	local h = ch:WaitForChild("Humanoid", 15); if not h then return end
	local vida, perdeu, avisou = h.Health, -9, -9
	h.HealthChanged:Connect(function(v) if v < vida then perdeu = os.clock() end; vida = v end)
	ch:GetAttributeChangedSignal("UltimoCombate"):Connect(function()
		local t = ch:GetAttribute("UltimoCombate"); local agora = os.clock()
		if not t or agora - perdeu > 0.5 or agora - avisou < 1 or not J.crocDe(plr.UserId) then return end
		for _, f in ipairs(workspace:GetChildren()) do
			if f:IsA("Folder") and f.Name:sub(1, 6) == "Fauna_" then
				for _, x in ipairs(f:GetChildren()) do
					if x:IsA("Model") and x:GetAttribute("Criatura") and x:GetAttribute("UltimoCombate") == t then
						avisou = agora; local e = SS:FindFirstChild("Crocodilo_DonoAtacado"); if e then e:Fire(plr, x) end; return
					end
				end
			end
		end
	end)
end
local function comPersonagem(plr, ch)
	task.spawn(vigiarDono, plr, ch)
	local hrp = ch:WaitForChild("HumanoidRootPart", 15); if not hrp then return end
	task.wait(1); local uid = plr.UserId; local r = reg[uid]
	local t = os.clock(); while r and not r.pronto and os.clock() - t < 20 do task.wait(0.2) end
	if not (r and r.ok and r.d.tem) or plr.Parent ~= Players or plr.Character ~= ch or not hrp.Parent then return end
	if not r.croc then criar(plr, aoLado(hrp)); return end
	local m = r.croc.m; local f = m:GetAttribute("FaseMontaria")
	if not m:GetAttribute("Incapacitado") and (f == nil or f == "livre") and (m:GetPivot().Position - hrp.Position).Magnitude > J.C.longe then
		if r.croc.M.IA then r.croc.M.IA.suspender(1, "dono renasceu") end
		r.croc.M.posicionar(aoLado(hrp)); log("%s renasceu longe: o crocodilo veio para perto", plr.Name)
	end
end
local function entrou(plr)
	local uid = plr.UserId; if reg[uid] then return end
	local volta = pend[uid]; pend[uid] = nil                     -- saiu e voltou antes de terminar de gravar: continua com os mesmos dados
	local r = volta and {d = volta.d, ok = true, sujo = true} or {d = novoDado(), ok = false}; reg[uid] = r
	plr.CharacterAdded:Connect(function(ch) comPersonagem(plr, ch) end)
	local ok, leu, d = true, true, nil
	if not volta then ok, leu, d = pcall(DADOS.carregar, uid) end
	if reg[uid] ~= r then return end                           -- saiu enquanto carregava
	if ok and leu then
		if type(d) == "table" then for k, v in pairs(d) do r.d[k] = v end end
		r.ok = true
	else warn("[CrocodiloJogador] dados de " .. plr.Name .. " nao carregaram: sem crocodilo nesta sessao, nada sera gravado") end
	r.pronto = true; plr:SetAttribute("CrocodiloDados", r.ok and "ok" or "erro")
	if r.ok then plr:SetAttribute("NinhoCrocodiloVolta", r.d.ninhoVolta); plr:SetAttribute("OvoCrocodilo", r.d.ovo and not r.d.ovoFim or nil); plr:SetAttribute("OvoCrocodiloFim", r.d.ovo and r.d.ovoFim or nil); ev:Fire(uid) end
	if plr.Character then comPersonagem(plr, plr.Character) end
end
function J.iniciar()
	if J.ligado then return end; J.ligado = true
	Players.PlayerAdded:Connect(entrou); for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end
	Players.PlayerRemoving:Connect(function(plr)
		local uid = plr.UserId; guardar(uid)
		ultPos[uid] = nil; andouEm[uid] = nil
		task.defer(function()                                      -- depois de a montaria soltar o cavaleiro
			local r = reg[uid]; tirar(uid); reg[uid] = nil
			if r and r.ok then pend[uid] = r; salvarPend(uid) end
		end)
	end)
	game:BindToClose(function()                                  -- todos ao mesmo tempo; ate 25 s (o Roblox da 30)
		local t = os.clock(); local n = 0
		for uid, r in pairs(reg) do if r.ok then n += 1; task.spawn(function() salvar(uid); n -= 1 end) end end
		for uid in pairs(pend) do task.spawn(salvarPend, uid) end
		while (n > 0 or next(pend)) and os.clock() - t < 25 do task.wait(0.1) end
	end)
	local dv = SS:FindFirstChild("Crocodilo_Derrotou") or Instance.new("BindableEvent"); dv.Name = "Crocodilo_Derrotou"; dv.Parent = SS
	dv.Event:Connect(function(uid, _, info)
		if info.jogador or not info.selvagem then return end    -- so animais selvagens contam
		if info.especie == "CrocodiloPrimordial" then J.contar(uid, "selvagens") elseif info.emboscada then J.contar(uid, "emboscadas") end
	end)
	task.spawn(function()                                       -- 20/12 Crescer devagar: passos pequenos enquanto o corpo alcanca o tamanho
		while true do
			task.wait(IDADE.passoSeg)
			for uid, r in pairs(reg) do if r.croc and r.croc.crescendo then local ok, e = pcall(crescer, uid, 0); if not ok then r.croc.crescendo = nil; warn("[CrocodiloJogador] crescer: " .. tostring(e)) end end end
		end
	end)
	task.spawn(function()                                       -- territorio visitado montado + gravacao de tempos em tempos
		local tS, tC, tP = os.clock(), os.clock(), os.clock()
		while true do
			task.wait(1)
			if os.clock() - tC >= 5 then                         -- 20/12 crescimento
				local dt = os.clock() - tC; tC = os.clock(); for uid in pairs(reg) do local ok, e = pcall(crescer, uid, dt); if not ok then warn("[CrocodiloJogador] crescer: " .. tostring(e)) end end
			end
			local ter = {}
			for _, r in ipairs(fauna:GetChildren()) do local c = r:GetAttribute("Territorio"); if c and not r:GetAttribute("Guarda") then ter[string.format("%.0f,%.0f", c.X, c.Z)] = {c, r:GetAttribute("TerritorioRaio")} end end
			for uid, r in pairs(reg) do
				local m = r.croc and r.croc.m
				if m and m:GetAttribute("FaseMontaria") == "montado" and m:GetAttribute("CavaleiroUserId") == uid then
					local p = m:GetPivot().Position
					for k, t in pairs(ter) do if ((p - t[1]) * Vector3.new(1, 0, 1)).Magnitude <= t[2] then J.contar(uid, "territorios", k) end end
				end
			end
			for uid, r in pairs(reg) do if r.logo and os.clock() >= r.logo then task.spawn(salvar, uid) end end
			if os.clock() - tP > 30 then tP = os.clock(); for uid in pairs(pend) do task.spawn(salvarPend, uid) end end
			if os.clock() - tS > J.C.salvar_cada then tS = os.clock(); for uid, r in pairs(reg) do if r.sujo or r.croc then task.spawn(salvar, uid) end end end
		end
	end)
end
return J
