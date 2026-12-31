-- Exploracao_Servidor (24/12/2026): descoberta de lugares, baus e coleta. O servidor decide tudo; o cliente so mostra.
-- Desligar: workspace:SetAttribute("Exploracao", false)
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local E = game:GetService("ServerStorage").Exploracao
local C, N = require(E.Catalogo), require(E.Nucleo)
local Perfis = require(script.Parent.Services.Perfis)
local remoto = game:GetService("ReplicatedStorage").Remotes.Exploracao
local V = C.valores
local rnd = Random.new()
local pontos = {}                                  -- [idPonto] = {tipo, lugar, parte}
local fila
repeat task.wait(0.1) until Perfis.ds              -- o Bootstrap liga a ponte

local function vivo(plr)
	local c = plr.Character; local h, r = c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return r end
	return nil
end

local function titulo(plr, texto)
	plr:SetAttribute("Titulo", texto ~= "" and texto or nil)
end

-- flechas: o perfil guarda o total; os tiros descontam na hora daqui (gastas) e entram no perfil na proxima gravacao.
-- Atributos do jogador para os outros sistemas: TemBolsa, Flechas. Armas_Servidor gasta por ServerStorage.Flechas_Gastar(plr).
local gastas = {}
local function mostrarFlechas(plr, e)
	plr:SetAttribute("TemBolsa", (e.f.bolsa or 0) >= 1 or nil); plr:SetAttribute("Flechas", math.max(0, e.fl - (gastas[plr.UserId] or 0)))
end
local function estado(plr)
	local h = Perfis.handle(plr.UserId); if not h then return end
	local p = Perfis.ds:Read(h); local e = N.dados(p); local agora = os.time()
	local S = { ouro = p.currency[Perfis.config.CurrencyKey], ordem = C.ordem, biomas = {}, baus = {}, coletas = {}, uso = e.u }
	S.ferr = e.f; S.loja = {}; mostrarFlechas(plr, e)
	for i, f in ipairs(C.ferramentas) do
		local tem = e.f[f.tipo] or 0; local mats, pode = {}, S.ouro >= f.preco
		for k, c in ipairs(f.custo) do local q = N.quantos(p, c[1]); mats[k] = { nome = C.materiais[c[1]], n = c[2], tenho = q }; pode = pode and q >= c[2] end
		S.loja[i] = { id = f.id, nome = f.nome, uso = f.uso, preco = f.preco, custo = mats, estado = tem >= f.nivel and "tem" or tem ~= f.nivel - 1 and "anterior" or pode and "pode" or "falta", verbo = f.verbo, icone = f.icone }
	end
	do local f = C.flechas; local mats, pode = {}, S.ouro >= f.preco; local tenho = plr:GetAttribute("Flechas") or 0
		for k, c in ipairs(f.custo) do local q = N.quantos(p, c[1]); mats[k] = { nome = C.materiais[c[1]], n = c[2], tenho = q }; pode = pode and q >= c[2] end
		local est = (e.f.bolsa or 0) < 1 and "bolsa" or e.fl + f.quantas > f.limite and "cheia" or pode and "pode" or "falta"
		table.insert(S.loja, 2, { id = f.id, nome = f.nome, uso = est == "bolsa" and "Faça a bolsa primeiro" or "Na bolsa: " .. tenho .. " de " .. f.limite, preco = f.preco, custo = mats, estado = est, verbo = est == "cheia" and "Bolsa cheia" or "Fazer", icone = f.icone })
	end
	local qtd = {}
	for _, s in pairs(p.inventory.slots) do if s.kind == "stack" then qtd[s.itemId] = (qtd[s.itemId] or 0) + s.count end end
	for b, q in pairs(C.biomas) do
		S.biomas[b] = { nome = q.nome, total = 0, achados = {}, titulo = e.t[b] and q.titulo or nil, materiais = {} }
		if q.ferramenta then S.biomas[b].ferramenta = { nome = N.ferramenta(C, q.ferramenta[1], q.ferramenta[2]).nome, tem = N.temFerramenta(e, C, b) } end
		for i, k in ipairs({ q.estrutural, q.especial }) do S.biomas[b].materiais[i] = { nome = (e.m[k] or qtd[k]) and C.materiais[k] or nil, n = qtd[k] or 0 } end
	end
	for id, L in pairs(C.lugares) do
		local b = S.biomas[L.bioma]; b.total += 1
		if e.l[id] then table.insert(b.achados, L.nome) end
		if e.b[id] and e.b[id] >= N.dia(agora) then table.insert(S.baus, id) end
	end
	for _, b in pairs(S.biomas) do table.sort(b.achados) end
	for k, t in pairs(e.c) do local f = V.esperaColeta - (agora - t); if f > 0 then S.coletas[k] = f end end
	titulo(plr, e.u ~= "" and C.biomas[e.u] and C.biomas[e.u].titulo or "")
	remoto:FireClient(plr, "estado", S)
end

fila = N.novaFila({
	ds = Perfis.ds, config = Perfis.config, C = C, intervalo = V.intervaloGravar,
	aoResultado = function(uid, op, ok, motivo, extra)
		if op.fim then op.fim(ok, motivo, extra); return end
		if op.tipo == "gasta" and ok then gastas[uid] = math.max(0, (gastas[uid] or 0) - op.n) end
		local plr = Players:GetPlayerByUserId(uid); if not plr then return end
		if op.tipo == "lugar" then
			if ok then
				local L = C.lugares[op.id]
				remoto:FireClient(plr, "lugar", { nome = L.nome, bioma = C.biomas[L.bioma].nome, moedas = V.moedasDescoberta, titulo = extra and extra.completou and C.biomas[L.bioma].titulo or nil })
			end
		elseif op.tipo == "ferramenta" then
			local nome; for _, f in ipairs(C.ferramentas) do if f.id == op.id then nome = f.nome end end
			remoto:FireClient(plr, "ferramenta", { ok = ok, nome = nome, motivo = motivo, dica = op.id == "bolsa" and "Está no Inventário" or nil })
		elseif op.tipo == "flechas" then
			remoto:FireClient(plr, "ferramenta", { ok = ok, nome = "+" .. C.flechas.quantas .. " flechas", motivo = motivo, dica = "" })
		elseif op.tipo == "gasta" then
		elseif op.tipo ~= "titulo" then
			local itens = {}; for _, it in ipairs(op.itens) do table.insert(itens, { C.materiais[it[1]], it[2] }) end
			remoto:FireClient(plr, "premio", { ok = ok, tipo = op.tipo, id = op.ponto or op.id, moedas = op.moedas, itens = itens, cheia = motivo == "InventoryFull" or nil, motivo = not ok and motivo or nil })
		end
	end,
	aoGravar = function(uid) local plr = Players:GetPlayerByUserId(uid); if plr then estado(plr) end end,
})
Perfis.fila = fila
Perfis.aoSair(function(uid) for _, f in ipairs(Perfis.preparar) do pcall(f, uid) end; Perfis.saindo[uid] = true; if not fila:fechar(uid, Perfis.fechando and 18 or 75) then warn("[EXPLORACAO] saida com pedido sem gravar: " .. uid) end end)

local ultGasta = {}
local function descontar(uid)
	local h = Perfis.handle(uid); if not h or (gastas[uid] or 0) <= 0 then return end; ultGasta[uid] = os.clock()
	fila:pedir(uid, h, { tipo = "gasta", id = "gasta", t = os.time(), quanto = function() return gastas[uid] or 0 end })
end
table.insert(Perfis.preparar, descontar)                 -- saida: os ultimos tiros entram antes de fechar a fila
local fg = Instance.new("BindableFunction"); fg.Name = "Flechas_Gastar"; fg.Parent = game:GetService("ServerStorage")
fg.OnInvoke = function(plr)                                 -- true = tinha flecha e gastou uma
	local h = Perfis.handle(plr.UserId); if not h then return false end; local e = N.dados(Perfis.ds:Read(h))
	if (e.f.bolsa or 0) < 1 or e.fl - (gastas[plr.UserId] or 0) < 1 then return false end
	gastas[plr.UserId] = (gastas[plr.UserId] or 0) + 1; mostrarFlechas(plr, e); return true
end

local function perto(raiz, parte, d) return (raiz.Position - parte.Position).Magnitude <= d end

local function usar(plr, id)
	local pt = pontos[id]; local raiz = vivo(plr); local h = Perfis.handle(plr.UserId)
	if not (pt and raiz and h) or workspace:GetAttribute("Exploracao") == false then return end
	if not perto(raiz, pt.parte, V.alcance) then return end
	local L = C.lugares[pt.lugar]; local B = C.biomas[L.bioma]
	local op = { id = pt.lugar, t = os.time(), itens = {} }
	if pt.tipo == "bau" then
		op.tipo = "bau"; op.moedas = rnd:NextInteger(V.bauMoedas[1], V.bauMoedas[2])
		table.insert(op.itens, { B.estrutural, rnd:NextInteger(V.bauMaterial[1], V.bauMaterial[2]) })
		if rnd:NextNumber() < V.bauEspecial then table.insert(op.itens, { B.especial, 1 }) end
	else
		if not N.temFerramenta(N.dados(Perfis.ds:Read(h)), C, L.bioma) then return end
		op.tipo = "coleta"; op.ponto = id
		table.insert(op.itens, { B.estrutural, rnd:NextInteger(V.coletaMaterial[1], V.coletaMaterial[2]) })
		if rnd:NextNumber() < V.coletaEspecial then table.insert(op.itens, { B.especial, 1 }) end
	end
	if fila:pedir(plr.UserId, h, op) then remoto:FireClient(plr, "pegou", { moedas = op.moedas, itens = op.itens }) end      -- 25/12: o aviso aparece na hora; a gravacao continua em grupo
end

local function ligar(m)
	local id, lugar, tipo = m:GetAttribute("Ponto"), m:GetAttribute("Lugar"), m:GetAttribute("Tipo")
	local parte = m:FindFirstChild("Centro")
	if not (id and C.lugares[lugar] and parte) or pontos[id] then return end
	pontos[id] = { tipo = tipo, lugar = lugar, parte = parte }
	local p = Instance.new("ProximityPrompt")
	p.Name = "Usar"; p.ObjectText = ""; p.ActionText = tipo == "bau" and "Abrir" or C.biomas[C.lugares[lugar].bioma].coleta
	p.HoldDuration = tipo == "bau" and 0.5 or 1; p.MaxActivationDistance = 9; p.RequiresLineOfSight = false
	local req = tipo ~= "bau" and C.biomas[C.lugares[lugar].bioma].ferramenta
	if req then                                             -- a tela de cada jogador usa estes atributos para dizer o que falta
		p.HoldDuration = V.tempoFerramenta
		p:SetAttribute("PrecisaTipo", req[1]); p:SetAttribute("PrecisaNivel", req[2]); p:SetAttribute("PrecisaNome", N.ferramenta(C, req[1], req[2]).nome); p:SetAttribute("Acao", p.ActionText)
		p.PromptButtonHoldBegan:Connect(function(plr)          -- golpe com a ferramenta na mao, visto por todos
			local h = Perfis.handle(plr.UserId); local e = h and N.dados(Perfis.ds:Read(h))
			if e and vivo(plr) and N.temFerramenta(e, C, C.lugares[lugar].bioma) then plr.Character:SetAttribute("Golpe", N.ferramenta(C, req[1], e.f[req[1]]).id) end
		end)
		p.PromptButtonHoldEnded:Connect(function(plr) if plr.Character then plr.Character:SetAttribute("Golpe", nil) end end)
	end
	p.Triggered:Connect(function(plr) usar(plr, id) end)
	p.Parent = parte
end
for _, m in ipairs(CS:GetTagged("PontoExploracao")) do ligar(m) end
CS:GetInstanceAddedSignal("PontoExploracao"):Connect(ligar)

local ferreiros = {}
local function ligarFerreiro(m)
	local parte = m:FindFirstChild("Centro"); if not parte or ferreiros[m] then return end
	ferreiros[m] = parte
	local p = Instance.new("ProximityPrompt"); p.Name = "Usar"; p.ObjectText = ""; p.ActionText = "Ferreiro"; p.HoldDuration = 0; p.MaxActivationDistance = 9; p.RequiresLineOfSight = false
	p.Triggered:Connect(function(plr) estado(plr); remoto:FireClient(plr, "ferreiro", m) end)
	p.Parent = parte
end
for _, m in ipairs(CS:GetTagged("Ferreiro")) do ligarFerreiro(m) end
CS:GetInstanceAddedSignal("Ferreiro"):Connect(ligarFerreiro)
local function pertoDeFerreiro(raiz) for _, parte in pairs(ferreiros) do if perto(raiz, parte, V.alcance + 4) then return true end end return false end
local function pertoDaMesa(plr, raiz) for _, m in ipairs(game:GetService("CollectionService"):GetTagged("MesaCriacao")) do local c = m:FindFirstChild("Centro"); if c and m:GetAttribute("Dono") == plr.UserId and (c.Position - raiz.Position).Magnitude < 15 then return true end end return false end      -- 26/12: bolsa e flechas sao feitas na mesa do Refugio

local ultimo = {}
remoto.OnServerEvent:Connect(function(plr, oque, x)
	local t = os.clock(); local u = ultimo[plr] or {}; ultimo[plr] = u
	if u[oque] and t - u[oque] < 0.5 then return end
	if oque == "pedir" then u.pedir = t; estado(plr)
	elseif oque == "ferramenta" and type(x) == "string" and #x <= 12 then
		u.ferramenta = t; local h, raiz = Perfis.handle(plr.UserId), vivo(plr)
		if h and raiz and ((x == "bolsa" or x == "flechas") and pertoDaMesa(plr, raiz) or x ~= "bolsa" and x ~= "flechas" and pertoDeFerreiro(raiz)) and workspace:GetAttribute("Exploracao") ~= false then descontar(plr.UserId); fila:pedir(plr.UserId, h, { tipo = x == "flechas" and "flechas" or "ferramenta", id = x, t = os.time(), pressa = x == "bolsa" or x == "flechas" or nil }) end
	elseif oque == "titulo" and type(x) == "string" and #x <= 8 then
		u.titulo = t; local h = Perfis.handle(plr.UserId)
		if h then fila:pedir(plr.UserId, h, { tipo = "titulo", id = x, t = os.time() }) end
	end
end)
Players.PlayerRemoving:Connect(function(plr) ultimo[plr] = nil; local uid = plr.UserId; task.delay(30, function() if not Players:GetPlayerByUserId(uid) then gastas[uid] = nil; ultGasta[uid] = nil end end) end)

-- chegada nos lugares: 1 vez por segundo; ao virar o dia (UTC), avisa que os baus voltaram
local dia = N.dia(os.time()); local pronto = {}
while true do
	task.wait(1)
	local virou = N.dia(os.time()) ~= dia; dia = N.dia(os.time())
	for _, plr in ipairs(Players:GetPlayers()) do
		local h = Perfis.handle(plr.UserId)
		if h then
			if virou or not pronto[plr.UserId] then pronto[plr.UserId] = true; estado(plr) end
			if os.clock() - (ultGasta[plr.UserId] or 0) > V.gravarFlechas then descontar(plr.UserId) end
			local raiz = vivo(plr)
			if raiz and workspace:GetAttribute("Exploracao") ~= false then
				local p, e = raiz.Position, N.dados(Perfis.ds:Read(h))
				for id, L in pairs(C.lugares) do
					if not e.l[id] and math.abs(p.Y - L.y) < 70 and (p.X - L.x) ^ 2 + (p.Z - L.z) ^ 2 < (L.r + V.folga) ^ 2 then
						fila:pedir(plr.UserId, h, { tipo = "lugar", id = id, t = os.time() })
					end
				end
			end
		else pronto[plr.UserId] = nil end
	end
	for uid in pairs(pronto) do if not Players:GetPlayerByUserId(uid) then pronto[uid] = nil end end
end
