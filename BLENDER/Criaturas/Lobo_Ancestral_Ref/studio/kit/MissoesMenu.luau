-- MissoesMenu (ModuleScript filho de LoboKit_Servidor) — 18/12/2026 lote "Menu com abas e missoes" [PROVISORIO]
-- Decisoes do usuario (18/12): toda missao aparece na aba "Missoes" do menu da pata; o jogador fixa UMA em andamento na tela;
-- missao concluida nao avisa nada (sai da tela e vai para "Concluidas"); so a fixada mostra progresso; Inventario so para ver.
-- O servidor monta a lista e guarda a fixada (reg.d.fixada, "" = nenhuma, no mesmo registro do Refugio). O cliente so desenha e pede.
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local S = {}
local R, Q, RP, log
local RE
local enviado = {}                                                         -- uid -> {reg, rev, v, json}
local ultimoPedido = {}

-- 21/12 missoes do Crocodilo (ids "croc_*") na mesma lista; sem o Crocodilo no place, nada muda. RETORNO: ServerStorage.MissoesMenu_antes_croc_2112
local croc, crocNomes, crocMudou = nil, {}, {}
task.spawn(function()
	local m = game:GetService("ServerStorage"):WaitForChild("CrocodiloJogador", 20); if not m then return end
	local ok, J = pcall(require, m); if not ok then warn("[MISSOES] Crocodilo: " .. tostring(J)); return end
	local c = game:GetService("ReplicatedStorage"):FindFirstChild("SkinsCrocodilo"); c = c and c:FindFirstChild("Config")
	if c then for _, k in ipairs(require(c).skins) do crocNomes[k.id] = k.nome end end
	J.Mudou.Event:Connect(function(uid) crocMudou[uid] = true end)
	croc = J; for _, p in ipairs(Players:GetPlayers()) do crocMudou[p.UserId] = true end
end)

-- 26/12 missao de voo do Dragao (id "dragao_voo") na mesma lista; sem os dragoes no place, nada muda. RETORNO: ServerStorage.MissoesMenu_ANTES_2612
local dragao
task.spawn(function()
	local SSt = game:GetService("ServerStorage"); local a, e = SSt:WaitForChild("DragaoJogador_API", 25), SSt:WaitForChild("DragaoJogador_Mudou", 5); if not (a and e) then return end
	e.Event:Connect(function(uid) crocMudou[uid] = true end); dragao = a; for _, p in ipairs(Players:GetPlayers()) do crocMudou[p.UserId] = true end
end)

local TEXTOS = {
	explorar = "Árvore Ancestral, rio e uma toca de lobos",
	ovoLimpo = "No ninho selvagem, sem lobo atrás de você",
	coleta = "Ervas e penas ficam perto da Árvore Ancestral",
	ovoNoNinho = "Leve o ovo até o ninho do seu Refúgio",
	armadura = "Fabrique as três peças na bancada do Refúgio",
	pelagem_lendario = "Dungeons da Floresta e a Essência do Vento",
}
local ITENS = {{"peleLobo", "Pele de lobo"}, {"peleUrso", "Pele de urso"}, {"erva", "Erva"}, {"pena", "Pena"}, {"carne", "Carne"}}

function S.lista(uid, reg)                                                 -- {id, nome, texto, partes = {{nome, feito, alvo}}, feita, breve}
	local r = {}
	local Rg = RP.regioes and RP.regioes.floresta; local aberta = R.aberta(uid, "floresta")
	for _, t in ipairs((Rg and type(Rg.missao) == "table") and Rg.missao or {}) do
		local ok, pr = R.tarefaInfo(uid, t)
		if pr ~= "desligada" then
			local partes = {}
			if t == "explorar" then local a, b = tostring(pr):match("(%d+)/(%d+)"); if a then partes = {{"Lugares", tonumber(a), tonumber(b)}} end
			elseif t == "coleta" then local c = RP.missoesFloresta.coleta
				partes = {{"Ervas", math.min(R.recebido(reg.d, "erva"), c.erva), c.erva}, {"Penas", math.min(R.recebido(reg.d, "pena"), c.pena), c.pena}} end
			table.insert(r, {id = "floresta_" .. t, nome = R.NOMES_T[t] or t, texto = TEXTOS[t], partes = partes, feita = ok or aberta})
		end
	end
	if Q and RP.pelagens then
		local breves = {}
		for _, n in ipairs(RP.pelagens.ordem) do
			local c = RP.pelagens.skins[n]
			table.insert(c.breve and breves or r, {id = "pelagem_" .. n, nome = "Pelagem: " .. c.nome, texto = TEXTOS["pelagem_" .. n] or c.texto, partes = Q.progresso(reg, n), feita = Q.tem(reg, n), breve = c.breve or nil})
		end
		for _, b in ipairs(breves) do table.insert(r, b) end
	end
	if croc then local ok, l = pcall(croc.missoes, uid, crocNomes); if ok then for _, m in ipairs(l) do table.insert(r, m) end end end
	if dragao then local ok, l = pcall(dragao.Invoke, dragao, "missoes", uid); if ok and type(l) == "table" then for _, m in ipairs(l) do table.insert(r, m) end end end
	return r
end
local function achar(lista, id) for _, m in ipairs(lista) do if m.id == id then return m end end end

local function montar(uid, reg)
	local lista = S.lista(uid, reg); local fix = reg.d.fixada or ""
	if fix ~= "" then local m = achar(lista, fix); if (not m and fix:sub(1, 5) ~= "croc_" and fix:sub(1, 7) ~= "dragao_") or (m and (m.feita or m.breve)) then fix = ""; reg.d.fixada = ""; R.mudou(uid, "missao fixada saiu da tela") end end
	local itens = {}; for _, i in ipairs(ITENS) do table.insert(itens, {id = i[1], nome = i[2], n = R.tem(reg.d, i[1])}) end
	return {missoes = lista, fixada = fix, itens = itens}
end
function S.enviar(plr, forcar)
	local uid = plr.UserId; local reg = R.dados[uid]; if not (reg and reg.carregado) then return false end
	local e = enviado[uid]
	if not forcar and not crocMudou[uid] and e and e.reg == reg and e.rev == reg.rev and e.v == reg.d.v then return false end   -- nada mudou nos dados
	local ok, p = pcall(montar, uid, reg); if not ok then log("[MISSOES] " .. tostring(p)); return false end
	crocMudou[uid] = nil
	local json = Http:JSONEncode(p); local igual = e and e.json == json
	enviado[uid] = {reg = reg, rev = reg.rev, v = reg.d.v, json = json}
	if forcar or not igual then RE:FireClient(plr, "lista", p); return true end
	return false
end
function S.fixar(plr, id)                                                  -- "" tira da tela; o servidor confere a missao
	local uid = plr.UserId; local reg = R.dados[uid]
	if not (reg and reg.carregado) then return false, "dados nao carregaram" end
	if type(id) ~= "string" or #id > 60 then return false, "pedido invalido" end
	if id ~= "" then
		local m = achar(S.lista(uid, reg), id)
		if not m then return false, "missao inexistente" elseif m.breve then return false, "em breve" elseif m.feita then return false, "ja concluida" end
	end
	if (reg.d.fixada or "") ~= id then reg.d.fixada = id; R.sujar(uid) end      -- 24/12 revisao: grava no ciclo de 30 s e ao sair (trocar sem parar nao pesa)
	S.enviar(plr, true)
	return true
end

function S.iniciar(ctx)                                                    -- ctx = {R, Q, RP, log}
	R, Q, RP, log = ctx.R, ctx.Q, ctx.RP, ctx.log
	RE = Instance.new("RemoteEvent"); RE.Name = "MissoesJogador"; RE.Parent = game:GetService("ReplicatedStorage")
	RE.OnServerEvent:Connect(function(plr, acao, id)
		local t = os.clock(); if t - (ultimoPedido[plr] or 0) < 0.15 then return end; ultimoPedido[plr] = t
		if acao == "pedir" then S.enviar(plr, true)
		elseif acao == "fixar" then local ok = S.fixar(plr, id); if not ok then S.enviar(plr, true) end end
	end)
	Players.PlayerRemoving:Connect(function(plr) enviado[plr.UserId] = nil; ultimoPedido[plr] = nil end)
	task.spawn(function()
		while true do task.wait(0.4); for _, plr in ipairs(Players:GetPlayers()) do S.enviar(plr) end end
	end)
end
return S
