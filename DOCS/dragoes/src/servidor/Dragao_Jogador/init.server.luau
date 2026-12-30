-- Dragao_Jogador (servidor, 26/12): o ovo roubado do ninho vira o dragao do jogador. Oficial: choca no Refugio, cresce em idades, montaria
-- desde o Adulto, voo montado so depois da missao. Um dragao de cada forma por jogador; um deles ao lado do dono, os outros no Refugio.
-- Ninguem ganha dragao ao entrar: so quem roubou o ovo e escapou. Quem cai antes de escapar perde o ovo (volta ao ninho).
-- Outros scripts: ServerStorage.DragaoJogador_API:Invoke("missoes", uid) e o evento DragaoJogador_Mudou(uid).
local SS, RS, SSS, Players = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService"), game:GetService("Players")
local Http, CS = game:GetService("HttpService"), game:GetService("CollectionService")
local C = require(script.Config); local Dados = require(script.Dados); local Comp = require(script.Companheiro); local Ninho = require(script.NinhoRefugio)
local Terr = require(SSS:WaitForChild("IA_Dragao"):WaitForChild("Territorio")); local Pecas = require(SSS:WaitForChild("Dragoes_Mundo"):WaitForChild("Pecas")); local Cores = require(SSS.Dragoes_Mundo:WaitForChild("Cores"))
local pacote = SS:WaitForChild("Dragoes_Pacote", 30); if not pacote then warn("[DragaoJogador] sem o pacote dos dragoes"); return end
Pecas.pacote = Pecas.pacote or pacote
local V, PLANO = Vector3.new, Vector3.new(1, 0, 1)
local reg = {}                                                        -- [uid] = {d, ok, sujo, c, ninho, costas}
local pend = {}
local function evento(classe, nome, pai) local e = pai:FindFirstChild(nome) or Instance.new(classe); e.Name = nome; e.Parent = pai; return e end
local RE = evento("RemoteEvent", "DragaoJogador", RS); local mudouEv = evento("BindableEvent", "DragaoJogador_Mudou", SS)
local donoEv, meuEv, matouEv = evento("BindableEvent", "Dragao_DonoAtacado", SS), evento("BindableEvent", "Dragao_Atacado", SS), evento("BindableEvent", "Dragao_Derrotou", SS)
local function novo() return { v = 1, ovo = nil, dragoes = {}, fora = "", voo = false, missao = { dist = 0, animais = 0, ninhos = {} }, carinho = 0 } end
local function dados(uid) local r = reg[uid]; return r and r.ok and r.d or nil, r end
local function hrpDe(plr) local c = plr.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); return h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") or nil end

-- retratos para a mochila e para a tela de aparencia (os que estao no Refugio nao tem corpo no mundo)
for forma, F in pairs(C.formas) do Cores.retratos(pacote, F.modelo, forma, RS) end
-- ---------------------------------------------------------------- idade
local function porteDe(S, f) local F = f and C.formas[f]; return S * (1 + ((F and F.porte or 1) - 1) * math.clamp((S - 0.2) / 0.8, 0, 1)) end      -- 29/12: adulto maior (usuario); o filhote continua cabendo na casca
local function idadeDe(x, t, f)                                           -- estagio, indice, tamanho, instante da proxima idade
	local s = math.max(0, (t or os.time()) - x.nasc + (x.bonus or 0)); local n = 1
	for i, e in ipairs(C.estagios) do if s >= e.desde then n = i end end
	local e, p = C.estagios[n], C.estagios[n + 1]; if not p then return e, n, porteDe(e.S, f), nil end
	local novo = n == 1 and 1 - (1 - C.recem.k) * (1 - math.clamp(s / C.recem.seg, 0, 1)) or 1
	return e, n, porteDe((e.S + (p.S - e.S) * math.clamp((s - e.desde) / (p.desde - e.desde), 0, 1)) * novo, f), (t or os.time()) + (p.desde - s)
end
local function atributos(uid)
	local plr = Players:GetPlayerByUserId(uid); local d, r = dados(uid); if not (plr and d) then return end
	plr:SetAttribute("OvoDragao", d.ovo and not d.ovo.fim and d.ovo.forma or nil); plr:SetAttribute("OvoDragaoFim", d.ovo and d.ovo.fim or nil)
	local L = {}
	for f, x in pairs(d.dragoes) do
		local e, _, _, prox = idadeDe(x); local fora = d.fora == f
		table.insert(L, { f = f, n = C.formas[f].nome, i = e.rotulo, p = prox, fora = fora, espera = (x.caido or 0) + C.chamarEspera, montar = e.montar == true, pad = Cores.padrao(f, x.pad)[1], pele = x.pele })
	end
	for f in pairs(C.formas) do                                            -- 28/12: a tela de aparencia (Bichos_Aparencia) le Meu<Forma>
		local x = d.dragoes[f]; local t = x and Http:JSONEncode({ fora = d.fora == f, pad = Cores.padrao(f, x.pad)[1], pele = x.pele, len = x.len }) or nil; if plr:GetAttribute("Meu" .. f) ~= t then plr:SetAttribute("Meu" .. f, t) end
	end
	table.sort(L, function(a, b) return a.f < b.f end); local json = Http:JSONEncode(L)
	if plr:GetAttribute("MeusDragoes") ~= json then plr:SetAttribute("MeusDragoes", json) end
end
local function mudou(uid, logo) local r = reg[uid]; if not r then return end; r.sujo = true; if logo ~= false then r.logo = r.logo or os.clock() + C.salvar_logo end; atributos(uid); mudouEv:Fire(uid) end

-- ---------------------------------------------------------------- corpo no mundo
local function guardarVida(r) local c = r.c; local x = c and r.d.dragoes[c.forma]; if x and c.m.Parent then x.vida = math.clamp((c.m:GetAttribute("Vida") or 1) / math.max(1, c.m:GetAttribute("VidaMax") or 1), 0.05, 1) end end
local function tirar(uid) local r = reg[uid]; local c = r and r.c; if not c then return end; guardarVida(r); r.c = nil; c:parar(); c.m:Destroy() end
local function criar(plr, forma, pos, olhar)
	local uid = plr.UserId; local d, r = dados(uid); local x = d and d.dragoes[forma]; local F = C.formas[forma]; if not x or r.c then return nil end
	local e, _, S = idadeDe(x, nil, forma); local m = Cores.corpo(pacote, F.modelo, e.chave); m.Name = "Dragao_J" .. uid; Cores.pintar(m, forma, x.pad, x.pele == "lendario" and x.len == true)
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true; if p.Name:find("Sela") and not e.montar then p:Destroy() end end end
	for _, a in ipairs({ "TesteSomente", "TesteScriptsMontanhas", "GuardiaoNinho", "GuardiaoId", "Versao", "Origem" }) do m:SetAttribute(a, nil) end
	if not m:GetAttribute("PastaAnimacoes") then m:SetAttribute("PastaAnimacoes", F.modelo) end
	m:SetAttribute("Especie", forma == "Wyvern" and "Wyvern" or "Dragao"); m:SetAttribute("FormaRegional", forma); m:SetAttribute("NomeExibicao", F.nome); m:SetAttribute("MordidaEmMovimento", forma ~= "Glacial" or nil); m:SetAttribute("Estagio", e.estagio); m:SetAttribute("IdadeNome", e.rotulo)
	m:SetAttribute("ElementoNato", ({ Montanhas = "Fogo", Glacial = "Gelo", Sombrio = "Sombra", Wyvern = "Ar" })[forma]); m:SetAttribute("ElementoAtivo", m:GetAttribute("ElementoNato")); m:SetAttribute("ElementosDesbloqueados", "")
	m:SetAttribute("VooDesbloqueado", d.voo and e.montar or false); m:SetAttribute("VooLivre", true); m:SetAttribute("PodeMontar", e.montar == true)
	m:SetAttribute("PoderesIdade", e.poderes); m:SetAttribute("DanoMult", math.max(e.dano, 0.01)); local vmax = math.floor(F.vida * e.vida); m:SetAttribute("VidaMax", vmax); m:SetAttribute("Vida", math.max(1, math.floor(vmax * (x.vida or 1))))
	m:SetAttribute("RitmoAndar0", m:GetAttribute("RitmoAndarBase")); m:SetAttribute("RitmoCorrer0", m:GetAttribute("RitmoCorrerBase")); m:SetAttribute("Assento0", m:GetAttribute("AssentoAcima")); m:SetAttribute("AssentoFrente0", m:GetAttribute("AssentoFrente")); m:SetAttribute("Raio0", F.raio); m:SetAttribute("Corre0", F.corre); m:SetAttribute("Voo0", F.voo); m:SetAttribute("Altura0", F.altura)
	local base = m:GetScale(); m:SetAttribute("EscalaBase", base)                  -- 28/12: escala do adulto no pacote (dragoes 17,5; Wyvern 1)
	m:ScaleTo(base * S); Comp.medidas(m, e, S); m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local pv = m:GetPivot(); local altura = Pecas.alturaPe(m); m:PivotTo(CFrame.new(pos + V(0, altura, 0)) * pv.Rotation)
	m:SetAttribute("DonoUserId", uid); m.Parent = workspace
	local c = Comp.novo(m, plr, e, S, altura); c.forma = forma; c.chave = e.chave; r.c = c; c:por(pos, olhar or V(0, 0, 1))
	print(("[DragaoJogador] %s: %s %s no mundo (S %.2f)"):format(plr.Name, forma, e.rotulo, S)); return c
end
local function trazer(plr, forma)                                       -- chama um dragao para o lado do dono; o que estava fora vai descansar
	local uid = plr.UserId; local d, r = dados(uid); local hrp = hrpDe(plr); local x = d and d.dragoes[forma]
	if not (x and hrp) then return false, "sem dragão" end
	if os.time() < (x.caido or 0) + C.chamarEspera then return false, "Ainda se recupera no Refúgio" end
	if r.c and (r.c.m:GetAttribute("Controlador") or r.c.m:GetAttribute("EmAtaque")) then return false, "Desça do dragão primeiro" end
	if r.c and r.c.forma == forma then return r.c:juntoDoDono(), "Sem espaço aqui" end
	local _, _, S = idadeDe(x, nil, forma); local q = Comp.lugar(hrp, S, { plr.Character, r.c and r.c.m or plr.Character }); if not q then return false, "Sem espaço para ele aqui" end
	tirar(uid); d.fora = forma; if x.caido then x.caido = nil; x.vida = math.max(x.vida or 0, C.voltaVida) end
	criar(plr, forma, q, hrp.Position - q); mudou(uid); return true
end
local function guardar(plr)
	local uid = plr.UserId; local d, r = dados(uid); if not (r and r.c) or r.c.m:GetAttribute("Controlador") then return false, "Desça do dragão primeiro" end
	local caiu = r.c.m:GetAttribute("Incapacitado"); local x = d.dragoes[r.c.forma]; tirar(uid); d.fora = ""; if caiu then x.caido = os.time(); x.vida = C.voltaVida end; mudou(uid); return true
end

-- ---------------------------------------------------------------- ovo na mao
local function costas(plr)                                             -- o ovo vai preso as costas: todo mundo ve quem o carrega
	local r = reg[plr.UserId]; if r.costas then r.costas:Destroy(); r.costas = nil end
	local d = dados(plr.UserId); local o = d and d.ovo; local ch = plr.Character; local t = ch and (ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")); if not (o and not o.fim and t) then return end
	local p = Pecas.ovo(o.forma, CFrame.new(), 2.3, "OvoNasCostas"); p.Anchored = false; p.CanCollide = false; p.CanTouch = false; p.Massless = true
	local w = Instance.new("Weld"); w.Part0 = t; w.Part1 = p; w.C0 = CFrame.new(0, 0.1, 1.35) * CFrame.Angles(math.rad(-8), 0, 0); w.Parent = p; p.Parent = ch; r.costas = p
end
local function perderOvo(uid, por)
	local d, r = dados(uid); if not (d and d.ovo) or d.ovo.fim or d.ovo.salvo then return end
	d.ovo = nil; if r.ninho then Terr.devolver(r.ninho) end; r.ninho = nil; local pl = Players:GetPlayerByUserId(uid); if pl then pl:SetAttribute("OvoFuga", nil) end; if r.costas then r.costas:Destroy(); r.costas = nil end
	print("[DragaoJogador] ovo perdido (" .. por .. ")"); mudou(uid)
end
Terr.podeReceber = function(plr, forma)
	local d = dados(plr.UserId); if not d then return false, "dados" end
	if d.ovo then RE:FireClient(plr, "aviso", "Você já cuida de um ovo"); return false, "ja tem ovo" end
	if d.dragoes[forma] then RE:FireClient(plr, "aviso", "Você já tem um " .. C.formas[forma].nome); return false, "ja tem" end
	return true
end
Terr.Eventos.OvoColetado.Event:Connect(function(plr, forma, _, ninho)
	local d, r = dados(plr.UserId); if not d or d.ovo then return end
	d.ovo = { forma = forma, salvo = false }; r.ninho = ninho; r.origem = ninho and ninho.PrimaryPart and ninho.PrimaryPart.Position; costas(plr); mudou(plr.UserId)
	plr:SetAttribute("OvoFuga", true)                                       -- 26/12: em fuga: ovo pesado (corre menos) e o Refugio nao abre
end)

-- ---------------------------------------------------------------- Refugio: colocar, cuidar e nascer
local fRefugio = {
	total = C.chocarSeg, pode = function(plr) local _, r = dados(plr.UserId); return r ~= nil and not (r.c and r.c.m:GetAttribute("Controlador")) end,
	estado = function(uid) local d = dados(uid); return d and d.ovo end,
	colocar = function(plr)
		local d, r = dados(plr.UserId); if not (d and d.ovo) or d.ovo.fim then return false end
		d.ovo.fim = os.time() + C.chocarSeg; d.ovo.salvo = true; r.ninho = nil; costas(plr); mudou(plr.UserId); return true
	end,
	cuidar = function(plr)
		local d = dados(plr.UserId); if not (d and d.ovo and d.ovo.fim) or os.time() < (d.ovo.cuidado or 0) + C.cuidarEspera then return false end
		d.ovo.cuidado = os.time(); d.ovo.fim -= C.cuidarSeg; mudou(plr.UserId); return true
	end,
	espera = function(uid) local d = dados(uid); return d and d.ovo and (d.ovo.cuidado or 0) + C.cuidarEspera or 0 end,
	filhote = function(uid)                                               -- 28/12: corpo do filhote ja pintado, para a pintura carregar enquanto o ovo choca (ele aparecia branco)
		local d = dados(uid); local o = d and d.ovo; if not o then return nil end; o.pad = o.pad or Cores.sorteia(o.forma); local m = Cores.corpo(pacote, C.formas[o.forma].modelo, "Filhote"); Cores.pintar(m, o.forma, o.pad); for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Name:find("Sela") then p:Destroy() end end; return m
	end,
	nascer = function(plr, pos, olhar)
		local uid = plr.UserId; local d, r = dados(uid); local o = d and d.ovo; if not (o and o.fim and os.time() >= o.fim) then return false end
		if r.c and r.c.m:GetAttribute("Controlador") then return false end
		tirar(uid); d.ovo = nil; d.dragoes[o.forma] = { nasc = os.time(), bonus = 0, vida = 1, pad = o.pad or Cores.sorteia(o.forma) }; d.fora = o.forma
		criar(plr, o.forma, pos, olhar); local c = r.c                        -- nasce deitado na casca, acorda, ruge e sai voando para o dono
		if c then c:nascer(o.forma) end; mudou(uid); return true
	end,
}
Ninho.iniciar(fRefugio)

-- ---------------------------------------------------------------- defesa do dono e do proprio corpo (regra 19)
local function ameaca(plr, quem) local r = plr and reg[plr.UserId]; if r and r.c and typeof(quem) == "Instance" and quem:IsA("Model") and quem ~= plr.Character then r.c:defender(quem) end end
donoEv.Event:Connect(ameaca)
for _, n in ipairs({ "Lobo_DonoAtacado", "Crocodilo_DonoAtacado" }) do task.spawn(function() local e = SS:WaitForChild(n, 60); if e then e.Event:Connect(ameaca) end end) end
meuEv.Event:Connect(function(m, quem) local r = reg[m:GetAttribute("DonoUserId") or 0]; if r and r.c and r.c.m == m and quem then ameaca(r.c.plr, quem) end end)
-- animais que nao avisam: o golpe poe o mesmo UltimoCombate em quem bateu e em quem apanhou
local function vigiar(plr, ch)
	local h = ch:WaitForChild("Humanoid", 15); if not h then return end; local vida, perdeu = h.Health, -9
	h.HealthChanged:Connect(function(v) if v < vida then perdeu = os.clock() end; vida = v end)
	ch:GetAttributeChangedSignal("UltimoCombate"):Connect(function()
		local t = ch:GetAttribute("UltimoCombate"); local r = reg[plr.UserId]; if not t or os.clock() - perdeu > 0.5 or not (r and r.c) then return end
		for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m ~= r.c.m and m:GetAttribute("UltimoCombate") == t then ameaca(plr, m); return end end
	end)
	h.Died:Connect(function() perderOvo(plr.UserId, "caiu antes de escapar") end)
end

-- ---------------------------------------------------------------- missao do voo
local function vooFeito(d) local M = C.missaoVoo; local n = 0; for _ in pairs(d.missao.ninhos or {}) do n += 1 end; return d.missao.dist >= M.dist and d.missao.animais >= M.animais and n >= M.ninhos, n end
local function conferirVoo(uid) local d, r = dados(uid); if not d or d.voo or not vooFeito(d) then return end; d.voo = true; if r.c then r.c.m:SetAttribute("VooDesbloqueado", r.c.est.montar or false) end; mudou(uid) end
matouEv.Event:Connect(function(uid, alvo) local d, r = dados(uid); if d and not d.voo and r.c and r.c.est.montar and (alvo:GetAttribute("DonoUserId") or 0) == 0 then d.missao.animais += 1; conferirVoo(uid); mudou(uid, false) end end)
local function missoes(uid)
	local d = dados(uid); local L = {}; if not d or not next(d.dragoes) then return L end
	local M = C.missaoVoo; local _, n = vooFeito(d)
	table.insert(L, { id = "dragao_voo", nome = "Dragão: o primeiro voo", texto = "Ganhe a confiança do seu dragão adulto para voar montado nele", feita = d.voo == true,
		partes = { { "Percorra montado", math.floor(math.min(d.missao.dist, M.dist)), M.dist }, { "Animais derrotados por ele", math.min(d.missao.animais, M.animais), M.animais }, { "Ninho de dragão visitado montado", math.min(n, M.ninhos), M.ninhos } } })
	return L
end
local api = evento("BindableFunction", "DragaoJogador_API", SS)
api.OnInvoke = function(cmd, uid) if cmd == "missoes" then return missoes(uid) elseif cmd == "modelo" then local r = reg[uid]; return r and r.c and r.c.m end end

-- ---------------------------------------------------------------- pedidos do cliente
local ult = {}
RE.OnServerEvent:Connect(function(plr, acao, arg)
	if type(acao) ~= "string" or os.clock() - (ult[plr] or 0) < 0.25 then return end; ult[plr] = os.clock()
	local d, r = dados(plr.UserId); if not d then return end; local ok, por = true, nil
	if acao == "chamar" and type(arg) == "string" and C.formas[arg] then ok, por = trazer(plr, arg)
	elseif acao == "refugio" then ok, por = guardar(plr)
	elseif acao == "descansar" and r.c then r.c:descansar()
	elseif acao == "parar" and r.c then r.c:esquecer(12)
	elseif acao == "carinho" and r.c then
		if r.c:carinho() and os.time() >= (d.carinho or 0) + C.carinhoEspera then d.carinho = os.time(); local x = d.dragoes[r.c.forma]; x.bonus = (x.bonus or 0) + C.carinhoBonus; mudou(plr.UserId, false) end
	end
	if not ok and por then RE:FireClient(plr, "aviso", por) end
end)

-- 28/12: pele lendaria: so aparencia, trocada so no Refugio e so do que ja e dele. x.len so sera dado quando o usuario decidir como se conquista ("Em breve")
local function repintar(r, forma) local x = r.d.dragoes[forma]; if r.c and r.c.forma == forma and x then Cores.pintar(r.c.m, forma, x.pad, x.pele == "lendario" and x.len == true) end end
for forma in pairs(C.formas) do
	evento("RemoteEvent", forma .. "Jogador", RS).OnServerEvent:Connect(function(plr, acao)
		if acao ~= "pele_base" and acao ~= "pele_lendario" or os.clock() - (ult[plr] or 0) < 0.25 then return end; ult[plr] = os.clock()
		local d, r = dados(plr.UserId); local x = d and d.dragoes[forma]; if not x or not plr:GetAttribute("NoRefugioPessoal") then return end
		if acao == "pele_lendario" and not x.len then RE:FireClient(plr, "aviso", "Você ainda não tem esta aparência"); return end
		local q = acao == "pele_lendario" and "lendario" or nil; if x.pele ~= q then x.pele = q; repintar(r, forma); mudou(plr.UserId) end
	end)
end

-- ---------------------------------------------------------------- entrar, renascer, sair, gravar
local function salvar(uid, quem)
	local r = quem or reg[uid]; if not (r and r.ok) then return false end; if not quem then guardarVida(r) end; r.logo = nil; r.sujo = false
	local copia = r.d; if copia.ovo and not copia.ovo.salvo and quem then copia.ovo = nil end
	local ok, res = pcall(Dados.salvar, uid, r.d); if not (ok and res) then r.sujo = true; return false end; return true
end
local function salvarPend(uid) local r = pend[uid]; if not r or r.saindo then return end; r.saindo = true; local ok = salvar(uid, r); r.saindo = nil; if ok and pend[uid] == r then pend[uid] = nil end end
local function comPersonagem(plr, ch)
	task.spawn(vigiar, plr, ch); local hrp = ch:WaitForChild("HumanoidRootPart", 15); local r = reg[plr.UserId]; if not hrp or not r then return end
	local t = os.clock(); while not r.pronto and os.clock() - t < 25 do task.wait(0.2) end; task.wait(1); if not r.ok or plr.Character ~= ch or reg[plr.UserId] ~= r then return end
	costas(plr); if r.d.fora ~= "" and r.d.dragoes[r.d.fora] and not r.c then for _ = 1, 8 do if plr.Character ~= ch or r.c or trazer(plr, r.d.fora) then break end; task.wait(3) end end
end
local function entrou(plr)
	local uid = plr.UserId; if reg[uid] then return end; local volta = pend[uid]; pend[uid] = nil
	local r = volta and { d = volta.d, ok = true, sujo = true } or { d = novo(), ok = false }; reg[uid] = r
	plr.CharacterAdded:Connect(function(ch) comPersonagem(plr, ch) end); if plr.Character then task.spawn(comPersonagem, plr, plr.Character) end
	if not volta then
		local ok, leu, d = pcall(Dados.carregar, uid); if reg[uid] ~= r then return end
		if ok and leu then if type(d) == "table" then for k, v in pairs(d) do r.d[k] = v end end; r.ok = true; if r.d.ovo and not r.d.ovo.fim then r.d.ovo.salvo = true end
		else warn("[DragaoJogador] dados nao carregaram: sem dragao nesta sessao, nada sera gravado") end
	end
	r.pronto = true; atributos(uid); mudouEv:Fire(uid)
end
Players.PlayerAdded:Connect(entrou); for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end
Players.PlayerRemoving:Connect(function(plr)
	local uid = plr.UserId; ult[plr] = nil; perderOvo(uid, "saiu antes de escapar"); local r = reg[uid]
	task.defer(function() tirar(uid); reg[uid] = nil; if r and r.ok then pend[uid] = r; salvarPend(uid) end end)
end)
game:BindToClose(function()
	local t, n = os.clock(), 0; for uid, r in pairs(reg) do if r.ok then n += 1; task.spawn(function() salvar(uid); n -= 1 end) end end
	for uid in pairs(pend) do task.spawn(salvarPend, uid) end; while (n > 0 or next(pend)) and os.clock() - t < 25 do task.wait(0.1) end
end)

-- ---------------------------------------------------------------- relogio (1 s): idade, vida, derrota, ovo salvo, missao, gravacao
local ultPos, andou = {}, {}
local function passo(uid, r, dt)
	local plr = Players:GetPlayerByUserId(uid); if not (plr and r.ok) then return end; local d = r.d; local hrp = hrpDe(plr)
	if hrp then if not ultPos[uid] or (ultPos[uid] - hrp.Position).Magnitude > 2 then andou[uid] = os.clock() end; ultPos[uid] = hrp.Position end
	if d.ovo and not d.ovo.fim and not d.ovo.salvo and hrp and (not r.origem or ((hrp.Position - r.origem) * PLANO).Magnitude > C.salvoDist) then d.ovo.salvo = true; Terr.escapou(r.ninho); r.ninho = nil; plr:SetAttribute("OvoFuga", nil); mudou(uid); RE:FireClient(plr, "aviso", "Você despistou o dragão. O ovo é seu!") end
	local c = r.c; if not c then return end; local m, x = c.m, d.dragoes[c.forma]; if not m.Parent then r.c = nil; return end
	if m:GetAttribute("Incapacitado") then
		r.caiuEm = r.caiuEm or os.clock(); if os.clock() - r.caiuEm > C.caidoSeg and not m:GetAttribute("Controlador") then r.caiuEm = nil; guardar(plr) end; return
	end
	r.caiuEm = nil
	local vm, v = m:GetAttribute("VidaMax") or 1, m:GetAttribute("Vida") or 1
	if v < vm and workspace:GetServerTimeNow() - (m:GetAttribute("UltimoDano") or 0) > C.regenApos then m:SetAttribute("Vida", math.min(vm, v + vm * C.regenParte * dt)) end
	local montado = m:GetAttribute("Cavaleiro") == uid
	if hrp and (hrp.Position - m:GetPivot().Position).Magnitude < C.perto and os.clock() - (andou[uid] or 0) < C.paradoAte then x.bonus = (x.bonus or 0) + C.bonusJunto * dt; r.sujo = true end
	if montado and not d.voo then
		local p = m:GetPivot().Position; if r.pMontado then d.missao.dist += math.min(((p - r.pMontado) * PLANO).Magnitude, 60 * dt) end; r.pMontado = p
		for _, n in ipairs(workspace:GetChildren()) do if n.Name:sub(1, 12) == "NinhoDragao_" and n.PrimaryPart and ((n.PrimaryPart.Position - p) * PLANO).Magnitude < 130 then d.missao.ninhos[n:GetAttribute("NinhoId") or n.Name] = true end end
		conferirVoo(uid)
	else r.pMontado = nil end
	-- crescer: aos poucos; na virada da idade o corpo e refeito no mesmo lugar (vida, poderes, sela)
	local e, _, S = idadeDe(x, nil, c.forma); local calmo = c:livre() and not c.alvo and (not c.L.noAr or c.est.sempreVoa) and not m:GetAttribute("EmAtaque") and c.E.postura == "pe"
	if e.chave ~= c.chave then
		if calmo then
			local p = c.L:pos(); local olhar = c.L:frente(); local chao = V(p.X, p.Y - c.L.alturaPivo, p.Z); local forma = c.forma
			if c.L.noAr then local h = hrpDe(plr); chao = h and Comp.lugar(h, S, { plr.Character, m }); if not chao then return end end      -- filhote voando: a idade nova comeca no chao, ao lado do dono
			tirar(uid); local n = criar(plr, forma, chao, olhar)
			if n then n.m:SetAttribute("CresceuEm", workspace:GetServerTimeNow()); RE:FireClient(plr, "cresceu", n.m) end; mudou(uid)
		end
	elseif S > c.S * 1.004 and calmo then c:tamanho(math.min(S, c.S * 1.02)) end
end
task.spawn(function()
	local t0, tS, tP, tA = os.clock(), os.clock(), os.clock(), os.clock()
	while true do
		task.wait(1); local dt = math.min(os.clock() - t0, 3); t0 = os.clock()
		for uid, r in pairs(reg) do local ok, er = pcall(passo, uid, r, dt); if not ok then warn("[DragaoJogador] " .. tostring(er)) end; if r.logo and os.clock() >= r.logo then task.spawn(salvar, uid) end end
		if os.clock() - tA > 15 then tA = os.clock(); for uid in pairs(reg) do atributos(uid) end end
		if os.clock() - tP > 30 then tP = os.clock(); for uid in pairs(pend) do task.spawn(salvarPend, uid) end end
		if os.clock() - tS > C.salvar_cada then tS = os.clock(); for uid, r in pairs(reg) do if r.sujo then task.spawn(salvar, uid) end end end
	end
end)

-- ---------------------------------------------------------------- testes (so servidor, so no Studio)
if game:GetService("RunService"):IsStudio() then
	local t = evento("BindableFunction", "DragaoJogador_Teste", SS)
	t.OnInvoke = function(cmd, plr, a, b)
		local d, r = dados(plr.UserId); if not d then return "sem dados" end
		if cmd == "limpar" then tirar(plr.UserId); plr:SetAttribute("OvoFuga", nil); r.d = novo(); costas(plr); mudou(plr.UserId); return "ok"
		elseif cmd == "ovo" then d.ovo = { forma = a, salvo = b ~= false }; local rt = hrpDe(plr); reg[plr.UserId].origem = b == false and rt and rt.Position or nil; costas(plr); mudou(plr.UserId); return "ok"
		elseif cmd == "amostra" then d.ovo = { forma = a, salvo = true, fim = os.time() + 60 }; return fRefugio.filhote(plr.UserId)
		elseif cmd == "nascer" then d.ovo = { forma = a, salvo = true, fim = os.time() - 1, pad = d.ovo and d.ovo.forma == a and d.ovo.pad or nil }; local h = hrpDe(plr); return fRefugio.nascer(plr, b, h.Position - b)      -- teste: nasce em qualquer ponto
		elseif cmd == "fim" then if d.ovo and d.ovo.fim then d.ovo.fim = os.time() + (a or 1) end; mudou(plr.UserId); return "ok"
		elseif cmd == "pele" then local x = d.dragoes[d.fora]; if x then x.len = a and true or nil; x.pele = a and "lendario" or nil; repintar(r, d.fora); mudou(plr.UserId) end; return x and r.c and r.c.m:GetAttribute("Skin") or "base"
		elseif cmd == "cor" then local x = d.dragoes[d.fora]; if x then x.pad = a; repintar(r, d.fora); mudou(plr.UserId) end; return x and Cores.padrao(d.fora, a)[1]
		elseif cmd == "dar" then local e; for _, x in ipairs(C.estagios) do if x.chave == b then e = x end end; tirar(plr.UserId); d.dragoes[a] = { nasc = os.time() - e.desde, bonus = 0, vida = 1 }; return trazer(plr, a)
		elseif cmd == "voo" then d.voo = a ~= false; if r.c then r.c.m:SetAttribute("VooDesbloqueado", d.voo and r.c.est.montar or false) end; mudou(plr.UserId); return "ok"
		elseif cmd == "tempo" then local x = d.dragoes[d.fora]; if x then x.nasc -= a end; return "ok"
		elseif cmd == "missao" then d.missao = a; conferirVoo(plr.UserId); mudou(plr.UserId); return "ok"
		elseif cmd == "acao" then if a == "chamar" then return trazer(plr, b) elseif a == "refugio" then return guardar(plr) elseif a == "carinho" then return r.c and r.c:carinho() elseif a == "descansar" then return r.c and r.c:descansar() elseif a == "defender" then return r.c and r.c:defender(b) end
		elseif cmd == "info" then local c = r.c; return Http:JSONEncode({ ovo = d.ovo or false, fora = d.fora, voo = d.voo, dragoes = d.dragoes, missao = d.missao, c = c and { S = c.S, falhas = c.falhas, alvo = c.alvo and c.alvo.Name, desc = c.descansa, est = c.E.estado, pos = tostring(c.L:pos()) } or false })
		elseif cmd == "salvar" then return salvar(plr.UserId) end
	end
end
