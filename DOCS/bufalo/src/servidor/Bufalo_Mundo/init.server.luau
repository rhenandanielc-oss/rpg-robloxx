-- Bufalo_Mundo (servidor) - 27/12: as quatro manadas de Bufalo Colossal das Planicies Douradas e o ninho com o ovo (poucos ninhos, conforme o numero de jogadores).
-- Pastos, descansos, pontos de agua e zonas de filhotes sao os marcadores de Planicies_Douradas.Habitats.Ecologia_Fauna.Bufalo_Colossal. Numeros em Config. RETORNO: Config.ligado = false.
local SS, RS, SSS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local Players, CS, Run, Tw = game:GetService("Players"), game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("TweenService")
local C = require(script.Config); if not C.ligado then return end
local Corpo, IA, Mapa, Manada, Dados, Casa, Vestir, Jogador = require(script.Corpo), require(script.IA), require(script.Mapa), require(script.Manada), require(script.Dados), require(script.Casa), require(script.Vestir), require(script.Jogador)
local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new(); local function log(f, ...) print("[Bufalo] " .. string.format(f, ...)) end
local pacote = SS:WaitForChild(C.pacote, 20); if not (pacote and pacote:FindFirstChild("Corpos") and pacote.Corpos:FindFirstChild("Adulto") and pacote:FindFirstChild("Cores")) then warn("[Bufalo] sem modelo") return end; Vestir.usar(pacote)
local hab = workspace; for _, n in ipairs(C.habitat) do hab = hab and hab:WaitForChild(n, 30) end; if not hab then warn("[Bufalo] sem habitat") return end
local pasta = workspace:FindFirstChild(C.pasta) or Instance.new("Folder"); pasta.Name = C.pasta; pasta.Parent = workspace
local clipes = {}; do local L = RS:WaitForChild("Bufalo_Clipes", 10); for nome, t in pairs(L and require(L) or {}) do local a = Instance.new("Animation"); a.Name = nome; a.AnimationId = t.id; clipes[nome] = { obj = a, vazio = t.id == "", loop = t.loop, dur = t.dur, cabeca = nome:find("Mov") ~= nil and nome ~= "PisoteioMov" } end end
local mods = { clipes = clipes }
local function marcas(onde, nome) local L = {}; for _, x in ipairs(onde:GetDescendants()) do if x:IsA("BasePart") and x.Name == nome then table.insert(L, x) end end; return L end
local function perto(p, d) for _, q in ipairs(Players:GetPlayers()) do local r = q.Character and q.Character:FindFirstChild("HumanoidRootPart"); if r and (r.Position - p).Magnitude < d then return true end end return false end
local manadas, mortos = {}, {}

local function criar(H, e, onde)                                             -- e = linha de Config.manada
	local m = Vestir.novo(e.corpo, false); m.Name = "Bufalo_" .. e.papel; local a = rng:NextNumber(0, 6.28); m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic; m:PivotTo(CFrame.new(onde) * CFrame.Angles(0, a, 0)); Vestir.tamanho(m, e.corpo, e.k)
	local pad = Vestir.sorteia(rng); m:SetAttribute("Padrao", pad[1]); Vestir.cor(m, pad[2]); CS:AddTag(m, "BufaloSelvagem"); m.Parent = pasta; local s
	s = IA.novo(m, { H = H, papel = e.papel, k = e.k, vida = e.vida, dano = e.dano, res = e.res, mods = mods, aoMorrer = function(_, quem)
		log("%s: %s caiu (%s)", H.nome, e.papel, quem and "jogador" or "-"); H:sai(s); mortos[s] = true
		task.delay(C.corpo, function()                                      -- o corpo fica no chao um tempo, some, e o lugar dele na manada volta depois
			if m.Parent then for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false; if p.Transparency < 1 then Tw:Create(p, TweenInfo.new(1.6), { Transparency = 1 }):Play() end end end; s.c.sumindo = true; task.wait(1.7) end
			mortos[s] = nil; m:Destroy(); task.wait(rng:NextNumber(C.renasce[1], C.renasce[2])); local p; for _ = 1, 40 do p = H.mapa:sorteio(rng, H:meio(), 30); if not perto(p, C.renasceLonge) then break end; p = nil; task.wait(3) end; if p then H.criar(e, p) end
		end)
	end }); s.fase = rng:NextNumber(0, 0.1); H:entra(s); if H.pronta then if H.dorme then H:assentar() else H:recebeu(s) end end; return s
end
local function firme(L, mapa, centro, raio) local r = {}; for _, x in ipairs(L) do if ((x.Position - centro) * XZ).Magnitude < raio then local k = mapa:perto(x.Position, 30); if k then table.insert(r, mapa:pos(k)) end end end; return r end
local function manada(f)
	local t = f:FindFirstChild("Territorio_Manada", true); local z = f:FindFirstChild("Zona_Filhotes", true); if not (t and z) then return end; local raio, centro = t:GetAttribute("Raio") or 500, t.Position; local mapa = Mapa.novo(centro, raio + 40); if #mapa.lista < 200 then log("%s sem chao suficiente (%d)", f.Name, #mapa.lista) return end
	local agua = {}; for _, x in ipairs(marcas(f, "Ponto_Agua")) do local d = x:GetAttribute("DirecaoAgua"); if typeof(d) == "Vector3" and d.Magnitude > 0.1 then local y = Corpo.chao(x.Position, 20, 40); if y then table.insert(agua, { p = V(x.Position.X, y, x.Position.Z), dir = (d * XZ).Unit }) end end end
	local k = mapa:perto(z.Position, 45); local H = Manada.novo({ nome = f.Name, centro = centro, raio = raio, mapa = mapa, pasto = firme(marcas(f, "Pastagem"), mapa, centro, raio + 40), descanso = firme(marcas(f, "Descanso_Manada"), mapa, centro, raio + 40), agua = agua, filhotes = k and mapa:pos(k) or mapa:sorteio(rng), zona = z })
	mapa:completar(H.pasto, "seco", 4, raio * 0.85, rng); H.criar = function(e, p) return criar(H, e, p) end; for _, e in ipairs(C.manada) do criar(H, e, H.filhotes) end; H.pronta = true; H.lugar = H:escolhe(); if perto(H.lugar.p, 120) then H.lugar = { p = H.filhotes, tipo = "pasta" } end; H:assentar()
	table.insert(manadas, H); log("%s: %d celulas, %d pastos, %d descansos, %d aguas, %d bufalos", f.Name, #mapa.lista, #H.pasto, #H.descanso, #agua, #H.membros)
end

-- ------------------------------------------------------------------ ninho
local Bi; local function biomas() if not Bi then Bi = require(SSS:WaitForChild("Refugio_Biomas")) end; return Bi end
local ninhos, ultimo = {}, nil; local N = C.ninho; local RE = RS:FindFirstChild("CrocodiloOvo")
local function aviso(plr, t) RE = RE or RS:FindFirstChild("CrocodiloOvo"); if RE then RE:FireClient(plr, "aviso", t) end end
local D = {}                                                               -- [uid] = dados do jogador
local TEMA = { Grossos = Color3.fromRGB(122, 96, 58), Finos = Color3.fromRGB(190, 158, 88), palha = Color3.fromRGB(206, 174, 98), Forro = Color3.fromRGB(206, 174, 98), Monte = Color3.fromRGB(112, 88, 56), cinza = Color3.fromRGB(92, 74, 50) }      -- capim seco dourado das Planicies
local function costas(plr)                                                  -- o ovo vai preso as costas de quem pegou
	local ch = plr.Character; if not ch then return end; local v = ch:FindFirstChild("OvoBufaloNasCostas"); if v then v:Destroy() end; local d = D[plr.UserId]; local t = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"); if not (t and plr:GetAttribute("OvoBufalo")) or (d and d.ovoFim or 0) > 0 then return end
	local o = biomas().Ovo.parado(ch, "OvoBufaloNasCostas", t.Position, "bufalo", 0, 0.4); local base = o.CFrame; o.CanCollide = false; o.Massless = true
	for _, x in ipairs(o:GetChildren()) do if x:IsA("BasePart") then x.Massless = true; local w = Instance.new("Weld"); w.Part0 = o; w.Part1 = x; w.C0 = base:ToObjectSpace(x.CFrame); w.Parent = x; x.Anchored = false end end
	local w = Instance.new("Weld"); w.Part0 = t; w.Part1 = o; w.C0 = CFrame.new(0, 0, 1.35) * CFrame.Angles(math.rad(-8), 0, math.rad(20)); w.Parent = o; o.Anchored = false
end
local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude
local function lugarPosto(c0, R)                                           -- faixa plana e livre ao lado do ninho, para uma das grandes ficar de guarda
	lv.FilterDescendantsInstances = { workspace.Terrain, pasta }; local mel, nota, dirM
	for _, folga in ipairs({ 9, 13, 18 }) do for i = 0, 31 do
		local a = i / 32 * 6.2832; local r = V(math.cos(a), 0, math.sin(a)); local d = V(-r.Z, 0, r.X); local p = c0 + r * (R + folga); local y0 = Corpo.chao(p, 9, 20)
		if y0 then
			local soma, ok = 0, true; for f = -13, 15, 7 do for _, l in ipairs({ -4, 4 }) do local q = p + d * f + r * l; local y = Corpo.chao(V(q.X, y0, q.Z), 7, 14); if not y or math.abs(y - y0) > 3.6 or Corpo.fundo(V(q.X, y0, q.Z), y) > 0.6 then ok = false; break end; soma += (y - y0) ^ 2 end; if not ok then break end end
			if ok and #workspace:GetPartBoundsInBox(CFrame.lookAt(V(p.X, y0 + 7.5, p.Z), V(p.X, y0 + 7.5, p.Z) + d), V(12, 11, 34), lv) > 0 then ok = false end
			if ok then local n = math.sqrt(soma / 10) + folga * 0.06; if not nota or n < nota then mel, nota, dirM = V(p.X, y0, p.Z), n, d end end
		end
	end end; return mel, dirM, nota
end
local function lugarNinho(p)                                               -- perto do marcador, o pedaco mais plano, seco e sem nada em cima
	lv.FilterDescendantsInstances = { workspace.Terrain, pasta }; local mel, nota
	for dx = -36, 36, 6 do for dz = -36, 36, 6 do local ok, y = Corpo.livreEm(p + V(dx, 0, dz), 0.05); if ok then
		local s, m = 0, true; for i = 1, 12 do local a = i / 12 * 6.2832; local q = V(p.X + dx + math.cos(a) * 9, y, p.Z + dz + math.sin(a) * 9); local h = Corpo.chao(q, 8, 14); if not h or Corpo.fundo(q, h) > 0 then m = false; break end; s = math.max(s, math.abs(h - y)) end
		if m then local n = s + math.sqrt(dx * dx + dz * dz) * 0.02; if (not nota or n < nota) and #workspace:GetPartBoundsInBox(CFrame.new(p.X + dx, y + 5, p.Z + dz), V(19, 8, 19), lv) == 0 then mel, nota = V(p.X + dx, y, p.Z + dz), n end end
	end end end; return mel, nota
end
local function ninho(H)
	local B = biomas(); local c0 = lugarNinho(H.zona.Position); if not c0 then log("ninho %s: sem lugar plano", H.nome) return nil end; local posto, dir, nt = lugarPosto(c0, 9.4); if not posto then log("ninho %s: sem lugar para a guarda", H.nome) return nil end
	B.Ninhos.temas.Bufalo = TEMA; local n = Instance.new("Model"); n.Name = "Ninho_Bufalo"; n.ModelStreamingMode = Enum.ModelStreamingMode.Atomic; local coroa = B.Ninhos.selvagem(n, c0, "Bufalo", 0.9, "palha"); local meio = coroa.PrimaryPart; n.PrimaryPart = meio; n:SetAttribute("Raio", 9.5 + 1.2)
	local base = CFrame.new(c0) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0); local ovos = {}
	for i, q in ipairs({ { -0.4, -0.9, 1 }, { 2.5, 1.5, 0.82 } }) do local w = base * V(q[1], 0, q[2]); ovos[i] = B.Ovo.parado(n, i == 1 and "Ovo" or "OvoVisual", B.Ninhos.chao(w) + V(0, 0.22, 0), "bufalo", i * 1.3, q[3]) end
	CS:AddTag(n, "NinhoBufalo"); n.Parent = pasta; local desfaz = Casa.terra({ { c0, 17 }, { posto, 9 } }, c0.X % 17)
	local x = { m = n, H = H, c0 = c0, ovo = ovos[1], desfaz = desfaz, posto = posto, postoOlha = posto + dir * 40 }; H.ninho = x; H.lugar = H:escolhe(); if not perto(H:meio(), C.acorda) and not perto(c0, C.acorda) then H:assentar() else H:muda("pasta"); H.ate = 90; H:distribui() end
	local pr = Instance.new("ProximityPrompt"); pr.ObjectText = "Ovo de Búfalo"; pr.ActionText = "Pegar ovo"; pr.HoldDuration = N.pegar; pr.MaxActivationDistance = N.alcance; pr.RequiresLineOfSight = false; pr.Parent = ovos[1]
	local function visivel(v) pr.Enabled = v; ovos[1].CanCollide = v; for _, q in ipairs(ovos[1]:GetChildren()) do if q:IsA("BasePart") then q.Transparency = v and 0 or 1 end end end
	pr.PromptButtonHoldBegan:Connect(function(plr) if plr.Character then H:alarme(plr.Character) end end)      -- a manada sempre percebe a coleta
	pr.Triggered:Connect(function(plr)
		local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); local d = D[plr.UserId]; if not (r and d and pr.Enabled) or (r.Position - ovos[1].Position).Magnitude > N.alcance + 3 then return end
		if d.ovo or d.tem or d.bicho or plr:GetAttribute("OvoFugaBufalo") then aviso(plr, "Você já tem um búfalo") return end
		visivel(false); plr:SetAttribute("OvoBufalo", true); plr:SetAttribute("OvoFugaBufalo", true); costas(plr); aviso(plr, "Fuja com o ovo!"); H:roubado(plr.Character); log("ovo levado")
		task.spawn(function()
			local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid"); local ok = false
			while plr.Parent and h and h.Health > 0 and r.Parent do if ((r.Position - c0) * XZ).Magnitude > N.salvo then ok = true; break end; task.wait(0.25) end
			local l = H.membros[2] or H.membros[1]; x.pad = l and l.m:GetAttribute("Padrao") or x.pad; plr:SetAttribute("OvoFugaBufalo", nil); H:recuperou()
			if ok then d.ovo = true; d.ovoFim = 0; d.ovoPad = x.pad; d.volta = os.time(); Jogador.gravar(plr); x.some = os.clock() + rng:NextNumber(N.volta[1], N.volta[2]); aviso(plr, "O ovo de búfalo é seu"); log("escapou com o ovo")
			else if plr.Parent then plr:SetAttribute("OvoBufalo", nil); costas(plr) end; visivel(true); log("o ovo voltou para o ninho") end
		end)
	end)
	x.visivel = visivel; ninhos[n] = x; ultimo = H; log("ninho em %.0f, %.0f (posto %.1f)", c0.X, c0.Z, nt); return x
end
local function entrou(plr)
	local ok, d = Dados.carregar(plr.UserId); if not ok then warn("[Bufalo] sem dados de um jogador: ele nao pode pegar o ovo nesta visita") return end; if plr.Parent ~= Players then return end; D[plr.UserId] = d or { ovo = false, tem = false, volta = 0 }
	plr.CharacterAdded:Connect(function(ch) ch:WaitForChild("UpperTorso", 10); task.wait(0.6); costas(plr) end); if D[plr.UserId].ovo and (D[plr.UserId].ovoFim or 0) == 0 then plr:SetAttribute("OvoBufalo", true); costas(plr) end; Jogador.entrou(plr, D[plr.UserId])
end

Jogador.iniciar({ cfg = C, mods = mods, costas = costas, tema = TEMA, pacote = pacote })
task.spawn(function()
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end; Players.PlayerAdded:Connect(entrou); Players.PlayerRemoving:Connect(function(p) D[p.UserId] = nil; Jogador.saiu(p) end)
	for _, f in ipairs(hab:GetChildren()) do if f.Name:match("^Manada_") then local ok, e = pcall(manada, f); if not ok then warn("[Bufalo] " .. tostring(e)) end; task.wait() end end
	local t0 = os.clock(); local ruim = {}
	while N.ligado do
		for n, x in pairs(ninhos) do if x.some and os.clock() > x.some and not perto(x.c0, N.limpaDist) then ninhos[n] = nil; x.H.ninho = nil; n:Destroy(); x.desfaz() end end
		local k = 0; for _ in pairs(ninhos) do k += 1 end
		if k < 1 + math.floor(math.max(0, #Players:GetPlayers() - 1) / N.jogadoresPorNinho) then
			local L = {}; for _, H in ipairs(manadas) do if not ruim[H] and not H.ninho and H ~= ultimo and (os.clock() - t0 < 60 or not perto(H.zona.Position, 260)) and (H.dorme or H.est == "pasta") then table.insert(L, H) end end
			if #L > 0 then local q = L[rng:NextInteger(1, #L)]; local ok, e = pcall(ninho, q); if not ok then warn("[Bufalo] ninho: " .. tostring(e)) end; if not ok or not e then ruim[q] = true end end      -- lugar que nao serve sai da lista
		end
		task.wait(5)
	end
end)

-- ------------------------------------------------------------------ relogio: longe dos jogadores a manada dorme; de media distancia anda a 30 quadros por segundo
local function erro(s, e, t) if t > (s.tErro or 0) then s.tErro = t + 5; warn("[Bufalo] " .. tostring(e)) end end
Run.Heartbeat:Connect(function(dt)
	dt = math.min(dt, 0.1); local t = os.clock()
	for _, H in ipairs(manadas) do
		if t > (H.tDorme or 0) then H.tDorme = t + 0.7; local m = H:meio(); local ativo = H.est == "defesa" or H.est == "ataque"
			if H.dorme then if perto(m, C.acorda) or H.ninho and perto(H.ninho.c0, C.acorda) then H.dorme = false end
			elseif not ativo and not perto(m, C.dorme) and not (H.ninho and perto(H.ninho.c0, C.dorme)) or ativo and not perto(m, 420) then H.dorme = true; H.roubando = nil; for _, s in ipairs(H.membros) do s.roubo, s.ladrao = nil, nil end; H.visto, H.alvo, H.quemAvisa = nil, nil, nil; local L = H:escolhe(); if not perto(L.p, C.acorda) then H.lugar = L end; if not perto(H.lugar.p, C.acorda) then H:assentar() end end
			H.longe = not perto(m, 135)
		end
		if not H.dorme then
			H.fase = (H.fase or 0) + dt; if H.fase >= 0.25 then local ok, e = pcall(H.pensar, H, H.fase); if not ok then erro(H, e, t) end; H.fase = 0 end
			for _, s in ipairs(table.clone(H.membros)) do if s.m.Parent then
				s.fase += dt; if s.fase >= 0.1 then local ok, e = pcall(s.pensar, s, s.fase); if not ok then erro(s, e, t) end; s.fase = 0 end
				s.dtA = (s.dtA or 0) + dt; if not H.longe or s.dtA >= 0.032 then local ok, e = pcall(s.c.passo, s.c, s.dtA); if not ok then erro(s, e, t) end; s.dtA = 0 end
			end end
		end
	end
	for s in pairs(mortos) do if s.m.Parent then pcall(s.c.passo, s.c, dt) end end      -- termina a queda
end)
-- testes (so servidor)
local bf = Instance.new("BindableFunction"); bf.Name = "Bufalo_Teste"; bf.Parent = SS
bf.OnInvoke = function(cmd, a, b, c)
	if cmd:sub(1, 1) == "j" then return Jogador.teste(cmd, a, b, c) end
	if cmd == "manadas" then local L = {}; for i, H in ipairs(manadas) do table.insert(L, { i = i, nome = H.nome, est = H.est, tEst = H.tEst, ate = H.ate, dorme = H.dorme, meio = H:meio(), lugar = H.lugar.p, tipo = H.lugar.tipo, n = #H.membros, ninho = H.ninho and H.ninho.c0 }) end; return L end
	if cmd == "lista" then local L = {}; for i, H in ipairs(manadas) do if not a or a == i then for _, s in ipairs(H.membros) do table.insert(L, { h = i, m = s.m, papel = s.papel, est = s.est, sub = s.sub, pos = s.c.pos, vel = s.c.vel, k = s.c.k, vida = s.m:GetAttribute("Vida"), post = s.c.postura, loco = s.c.loco, acao = s.c.acao and s.c.acao.nome, faz = s.ordem and s.ordem.faz, tipo = s.ordem and s.ordem.tipo, preso = s.c.preso, ene = s.energia }) end end end; return L end
	if cmd == "ir" then local H = manadas[a]; if b == "bebe" then local w = H.agua[c or 1]; H:partir({ p = w.p, dir = w.dir, tipo = "bebe" }) elseif b == "por" then H.lugar = c; H:assentar() else H:partir({ p = c, tipo = b }) end; return true end
	if cmd == "agua" then return manadas[a].agua elseif cmd == "pressa" then manadas[a].ate = 0; return true elseif cmd == "acalma" then local H = manadas[a]; for _, s in ipairs(H.membros) do s.raiva = {}; if s.est ~= "rebanho" then s:voltar() end end; H.acost = b and { a = b, d = 0, t = c or 60 } or nil; H:acalma(); return true end
	if cmd == "falhar" then Dados.falhar = a return true elseif cmd == "gravar" then Jogador.gravar(a) return true end
	if cmd == "repor" then for _, x in pairs(ninhos) do x.some = nil; x.visivel(true) end return true end
	if cmd == "ninhoEm" then for n, x in pairs(ninhos) do ninhos[n] = nil; x.H.ninho = nil; n:Destroy(); x.desfaz() end; return ninho(manadas[a]) ~= nil end
	if cmd == "rapido" then C.renasce = { 5, 8 }; return true end
	if cmd == "ninhos" then local L = {}; for n, x in pairs(ninhos) do table.insert(L, { m = n, c0 = x.c0, posto = x.posto, some = x.some, h = table.find(manadas, x.H) }) end; return L end
	for _, H in ipairs(manadas) do for _, s in ipairs(H.membros) do if s.m == a then
		if cmd == "por" then s.c.pos = b; s.c.vel = 0; s.c.assentou = nil elseif cmd == "virar" then s.c.yaw = b; s.c.assentou = nil elseif cmd == "atacar" then s:atacar(b); H:muda("ataque"); H.alvo = b elseif cmd == "agir" then s.c:agir(b, c or { trava = true }) elseif cmd == "fn" then return s[b](s, c) end; return true end end end
	if cmd == "dados" then return D[a.UserId] elseif cmd == "limparOvo" then local d = D[a.UserId]; d.ovo = false; a:SetAttribute("OvoBufalo", nil); costas(a); Dados.salvar(a.UserId, d) end
end
