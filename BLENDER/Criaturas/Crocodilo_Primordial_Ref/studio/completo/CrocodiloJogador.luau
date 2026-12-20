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
--   J.nascer(plr)             o jogador passa a ter o crocodilo ADULTO (nasce ao lado dele)
--   J.missoes(uid)            lista no formato da aba Missoes do menu da pata (a mesma do Lobo)
--   J.Mudou.Event(uid)        algo mudou (dados, aparencia, missao)
-- RETORNO: desligar CrocodiloJogador_Servidor, NinhoCrocodilo_Servidor e MissoesCrocodilo_Servidor.
local SS = game:GetService("ServerStorage")
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local DADOS = require(SS:WaitForChild("CrocodiloDados"))
local PILOTO = SS:WaitForChild("Crocodilo_Piloto")
local MOLDE = SS:WaitForChild("CrocodiloJogador_Molde")
local MODULOS = {"PoderesTeste", "TestePlayCrocodilo", "ConfigPoderes_Teste", "EncaixeBoca", "IACrocodilo"}
local J = {}
local ev = Instance.new("BindableEvent"); J.Mudou = ev
J.C = {longe = 60, salvar_cada = 120}                       -- [PROVISORIO] personagem renasceu a mais disto do crocodilo = ele vem para perto
-- 20/12 decisao do usuario: aparencias por MISSAO (quantidades [PROVISORIO]); a lendaria fica "Em breve"
J.MISSOES = {
	{skin = "bronze_rio", campo = "territorios", alvo = 5, parte = "Territórios", texto = "Visite territórios do Pântano montado no seu crocodilo"},
	{skin = "pantano_escuro", campo = "selvagens", alvo = 25, parte = "Crocodilos", texto = "Derrote crocodilos selvagens com o seu crocodilo"},
	{skin = "albino", campo = "emboscadas", alvo = 10, parte = "Animais", texto = "Derrote animais de outras espécies por emboscada na água"},
	{skin = "lendario", breve = true, texto = "Em breve"},
}
local reg = {}                                                -- [uid] = {d, ok, sujo, croc}
local function log(f, ...) print("[CrocodiloJogador] " .. string.format(f, ...)) end
local function novoDado() return {v = 1, tem = false, vida = 1, ovo = false, ninhoVolta = 0, skins = {base = true}, escolha = "base", territorios = {}, selvagens = 0, emboscadas = 0, fixada = "",
	peles = {itens = {}, pecas = {}, vestida = false}} end

local fauna = workspace:FindFirstChild("Fauna_CrocodiloPrimordial") or Instance.new("Folder"); fauna.Name = "Fauna_CrocodiloPrimordial"; fauna.Parent = workspace
local mods = SS:FindFirstChild("CrocodiloMapa_Mods") or Instance.new("Folder"); mods.Name = "CrocodiloMapa_Mods"; mods.Parent = SS

function J.dados(uid) local r = reg[uid]; return r and r.ok and r.d or nil end
function J.crocDe(uid) local r = reg[uid]; return r and r.croc end
function J.mudou(uid) local r = reg[uid]; if r then r.sujo = true; ev:Fire(uid) end end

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
local function criar(plr, cf)
	local uid = plr.UserId; local r = reg[uid]; if not (r and r.ok and r.d.tem) or r.croc or r.criando then return end
	r.criando = true
	local nome = "Crocodilo_J" .. uid
	local velha = fauna:FindFirstChild(nome); if velha then velha:Destroy() end
	local raiz = MOLDE:Clone(); raiz.Name = nome; raiz:SetAttribute("DonoUserId", uid)
	local m = raiz.Crocodilo_Primordial
	m:SetAttribute("Especie", "CrocodiloPrimordial"); m:SetAttribute("DonoUserId", uid); m:SetAttribute("Idade", "Adulto")
	for _, x in ipairs({m, raiz.Crocodilo_Sela}) do x.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end   -- poucos por servidor: nenhuma tela perde o crocodilo nem a sela (PerPlayer escondia a sela dos outros no teste)
	m:PivotTo(cf); raiz.Parent = fauna; CS:AddTag(m, "CrocodiloPrimordial")
	local pasta = Instance.new("Folder"); pasta.Name = nome
	for _, n in ipairs(MODULOS) do PILOTO[n]:Clone().Parent = pasta end
	local rv = Instance.new("ObjectValue"); rv.Name = "Raiz"; rv.Value = raiz; rv.Parent = pasta; pasta.Parent = mods
	local c = {raiz = raiz, m = m, pasta = pasta}
	local ok, e = pcall(function()
		local CFG = require(pasta.ConfigPoderes_Teste); CFG.SoBonecos = false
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
	ev:Fire(uid); log("crocodilo de %s no mundo (vida %.0f%%)", plr.Name, r.d.vida * 100)
	return c
end
local function tirar(uid)
	local r = reg[uid]; local c = r and r.croc; if not c then return end
	r.croc = nil
	pcall(c.M.encerrar); c.raiz:Destroy(); c.pasta:Destroy()
end
function J.nascer(plr, cf)
	local d = J.dados(plr.UserId); local hrp = hrpDe(plr)
	if not d or d.tem then return false end
	d.tem = true; d.ovo = false; d.vida = 1; d.refugioDesde = nil; J.mudou(plr.UserId)
	if hrp or cf then criar(plr, cf or aoLado(hrp)) end
	return true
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
local function salvar(uid)
	local r = reg[uid]; if not (r and r.ok) then return end
	guardar(uid); local ok, res = pcall(DADOS.salvar, uid, r.d); if ok and res then r.sujo = false else warn("[CrocodiloJogador] nao salvou " .. uid) end
end
local function comPersonagem(plr, ch)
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
	local r = {d = novoDado(), ok = false}; reg[uid] = r
	plr.CharacterAdded:Connect(function(ch) comPersonagem(plr, ch) end)
	local ok, leu, d = pcall(DADOS.carregar, uid)
	if reg[uid] ~= r then return end                           -- saiu enquanto carregava
	if ok and leu then
		if type(d) == "table" then for k, v in pairs(d) do r.d[k] = v end end
		r.ok = true
	else warn("[CrocodiloJogador] dados de " .. plr.Name .. " nao carregaram: sem crocodilo nesta sessao, nada sera gravado") end
	r.pronto = true
	if r.ok then plr:SetAttribute("NinhoCrocodiloVolta", r.d.ninhoVolta); plr:SetAttribute("OvoCrocodilo", r.d.ovo or nil); ev:Fire(uid) end
	if plr.Character then comPersonagem(plr, plr.Character) end
end
function J.iniciar()
	if J.ligado then return end; J.ligado = true
	Players.PlayerAdded:Connect(entrou); for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end
	Players.PlayerRemoving:Connect(function(plr)
		local uid = plr.UserId; salvar(uid)
		task.defer(function() tirar(uid); reg[uid] = nil end)  -- depois de a montaria soltar o cavaleiro
	end)
	game:BindToClose(function() for uid in pairs(reg) do salvar(uid) end end)
	local dv = SS:FindFirstChild("Crocodilo_Derrotou") or Instance.new("BindableEvent"); dv.Name = "Crocodilo_Derrotou"; dv.Parent = SS
	dv.Event:Connect(function(uid, _, info)
		if info.jogador or not info.selvagem then return end    -- so animais selvagens contam
		if info.especie == "CrocodiloPrimordial" then J.contar(uid, "selvagens") elseif info.emboscada then J.contar(uid, "emboscadas") end
	end)
	task.spawn(function()                                       -- territorio visitado montado + gravacao de tempos em tempos
		local tS = os.clock()
		while true do
			task.wait(1)
			local ter = {}
			for _, r in ipairs(fauna:GetChildren()) do local c = r:GetAttribute("Territorio"); if c and not r:GetAttribute("Guarda") then ter[string.format("%.0f,%.0f", c.X, c.Z)] = {c, r:GetAttribute("TerritorioRaio")} end end
			for uid, r in pairs(reg) do
				local m = r.croc and r.croc.m
				if m and m:GetAttribute("FaseMontaria") == "montado" and m:GetAttribute("CavaleiroUserId") == uid then
					local p = m:GetPivot().Position
					for k, t in pairs(ter) do if ((p - t[1]) * Vector3.new(1, 0, 1)).Magnitude <= t[2] then J.contar(uid, "territorios", k) end end
				end
			end
			if os.clock() - tS > J.C.salvar_cada then tS = os.clock(); for uid, r in pairs(reg) do if r.sujo or r.croc then task.spawn(salvar, uid) end end end
		end
	end)
end
return J
