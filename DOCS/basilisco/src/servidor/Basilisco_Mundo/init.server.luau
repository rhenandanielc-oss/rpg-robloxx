-- Basilisco_Mundo (servidor) - 26/12: poe os basiliscos selvagens nos territorios do Pantano e um ninho com a mae de guarda (poucos ninhos, conforme o numero de jogadores).
-- Territorios, descansos, lamas de tocaia e lugares de ninho sao os marcadores de Pantano_Nebuloso.Habitats.Basilisco. Numeros em Config. RETORNO: Config.ligado = false.
local SS, RS, SSS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local Players, CS, Run, Tw = game:GetService("Players"), game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("TweenService")
local C = require(script.Config); if not C.ligado then return end
local Corpo, IA, Mapa, Dados, Casa, Jogador = require(script.Corpo), require(script.IA), require(script.Mapa), require(script.Dados), require(script.Casa), require(script.Jogador)
local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new(); local function log(f, ...) print("[Basilisco] " .. string.format(f, ...)) end
local pacote = SS:WaitForChild(C.pacote, 20); local molde = pacote and pacote:FindFirstChild("Modelo"); if not molde then warn("[Basilisco] sem modelo") return end
local hab = workspace; for _, n in ipairs(C.habitat) do hab = hab and hab:WaitForChild(n, 30) end; if not hab then warn("[Basilisco] sem habitat") return end
local pasta = workspace:FindFirstChild(C.pasta) or Instance.new("Folder"); pasta.Name = C.pasta; pasta.Parent = workspace
local clipes = {}; do local L = RS:WaitForChild("Basilisco_Clipes", 10); for nome, t in pairs(L and require(L) or {}) do local a = Instance.new("Animation"); a.Name = nome; a.AnimationId = t.id; clipes[nome] = { obj = a, vazio = t.id == "", loop = t.loop, dur = t.dur, cabeca = nome:find("Mov") ~= nil } end end
local mods = { clipes = clipes }
local function marcas(nome) local L = {}; for _, x in ipairs(hab:GetDescendants()) do if x:IsA("BasePart") and (x:GetAttribute("Marcador") == nome or x.Name == nome) then table.insert(L, x) end end; return L end
local function perto(p, d) for _, q in ipairs(Players:GetPlayers()) do local r = q.Character and q.Character:FindFirstChild("HumanoidRootPart"); if r and (r.Position - p).Magnitude < d then return true end end return false end
local vivos = {}                                                          -- [ia] = {acordado}

local function criar(op, onde, dir)
	local m = molde:Clone(); local sela = m:FindFirstChild("Basilisco_Sela"); if sela then sela:Destroy() end; m.Name = op.ninho and "Basilisco_Mae" or "Basilisco"; local cf = CFrame.lookAt(onde, onde + (dir or V(math.cos(rng:NextNumber(0, 6.28)), 0, math.sin(rng:NextNumber(0, 6.28)))))
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic; m:PivotTo(cf); if op.ninho then local n = Instance.new("ObjectValue"); n.Name = "NinhoRef"; n.Value = op.ninho; n.Parent = m end; CS:AddTag(m, "BasiliscoSelvagem"); m.Parent = pasta
	local pad = C.padroes[rng:NextInteger(1, #C.padroes)]; m:SetAttribute("Padrao", pad[1]); m:SetAttribute("PadraoCor", pad[2]); op.mods = mods; local s = IA.novo(m, op); vivos[s] = true; s.dorme = true; s.fase = rng:NextNumber(0, 0.1); return s
end
-- morto: o corpo fica um tempo no chao, some, e so entao a pele aparece no lugar dele (regra do usuario para o crocodilo)
local function enterrar(s, quem, depois)
	task.delay(C.corpo, function()
		local m = s.m; if m.Parent then for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false; if p.Transparency < 1 then Tw:Create(p, TweenInfo.new(1.6), { Transparency = 1 }):Play() end end end; task.wait(1.7) end
		vivos[s] = nil; local f = SS:FindFirstChild("Peles_Derrotado"); if f and quem and quem.Parent then f:Fire(quem.Name, "basilisco", s.c.pos) end; m:Destroy(); depois()
	end)
end

-- ------------------------------------------------------------------ territorios
local descansos, lamas = marcas("Descanso"), marcas("Emboscada_Lama")
local function dentro(L, mapa, centro, raio) local r = {}; for _, x in ipairs(L) do if ((x.Position - centro) * XZ).Magnitude < raio then local k = mapa:perto(x.Position, 26); if k then local ok, y = Corpo.livreEm(x.Position); table.insert(r, ok and V(x.Position.X, y, x.Position.Z) or mapa:pos(k)) end end end; return r end
local function territorio(marca)
	local raio = marca:GetAttribute("Raio") or 340; local centro = marca.Position; local mapa = Mapa.novo(centro, raio + 60); if #mapa.lista < 90 then log("territorio %s sem chao suficiente (%d)", tostring(marca:GetAttribute("Regiao")), #mapa.lista) return end
	local op = { centro = centro, raio = raio, mapa = mapa, descansos = dentro(descansos, mapa, centro, raio + 60), lamas = dentro(lamas, mapa, centro, raio + 60), regiao = marca:GetAttribute("Regiao") }; mapa:completar(op.descansos, "seco", 3, raio, rng); mapa:completar(op.lamas, "lama", 6, raio, rng)
	local function nascer(primeira)
		local p; for _ = 1, 40 do p = mapa:sorteio(rng); if primeira or not perto(p, C.renasceLonge) then break end; p = nil; task.wait(3) end
		if not p then task.delay(30, nascer) return end; local o = table.clone(op); o.aoMorrer = function(s, quem) log("%s: caiu (%s)", op.regiao or "?", quem and quem.Name or "-"); enterrar(s, quem, function() task.wait(rng:NextNumber(C.renasce[1], C.renasce[2])); nascer() end) end; criar(o, p)
	end
	for _ = 1, C.porTerritorio do nascer(true) end; log("%s: %d celulas, %d descansos, %d lamas", op.regiao or "?", #mapa.lista, #op.descansos, #op.lamas)
end

-- ------------------------------------------------------------------ ninho
local Bi; local function biomas() if not Bi then Bi = require(SSS:WaitForChild("Refugio_Biomas")) end; return Bi end
local ninhos, ultimo = {}, nil; local N = C.ninho; local RE = RS:FindFirstChild("CrocodiloOvo")
local function aviso(plr, t) RE = RE or RS:FindFirstChild("CrocodiloOvo"); if RE then RE:FireClient(plr, "aviso", t) end end
local D = {}                                                               -- [uid] = dados do jogador
local function D_ovo(plr) local d = D[plr.UserId]; return d and d.ovoFim end
local function costas(plr)                                                  -- o ovo vai preso as costas de quem pegou
	local ch = plr.Character; if not ch then return end; local v = ch:FindFirstChild("OvoBasiliscoNasCostas"); if v then v:Destroy() end; local t = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"); if not (t and plr:GetAttribute("OvoBasilisco")) or (D_ovo(plr) or 0) > 0 then return end
	local o = biomas().Ovo.parado(ch, "OvoBasiliscoNasCostas", t.Position, "basilisco", 0, 0.42); local base = o.CFrame; o.CanCollide = false; o.Massless = true
	for _, x in ipairs(o:GetChildren()) do if x:IsA("BasePart") then x.Massless = true; local w = Instance.new("Weld"); w.Part0 = o; w.Part1 = x; w.C0 = base:ToObjectSpace(x.CFrame); w.Parent = x; x.Anchored = false end end
	local w = Instance.new("Weld"); w.Part0 = t; w.Part1 = o; w.C0 = CFrame.new(0, 0, 1.3) * CFrame.Angles(math.rad(-8), 0, math.rad(20)); w.Parent = o; o.Anchored = false
end
local function lugarPosto(c0, R, mapa)                                     -- faixa plana e livre ao lado do ninho, para a mae inteira (32 de comprimento) sem encostar na coroa
	local mel, nota, dirM; local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = { workspace.Terrain }
	for _, folga in ipairs({ 6.5, 10, 15 }) do for i = 0, 31 do
		local a = i / 32 * 6.2832; local r = V(math.cos(a), 0, math.sin(a)); local d = V(-r.Z, 0, r.X); local p = c0 + r * (R + folga); local y0 = Corpo.chao(p, 9, 20)
		if y0 then
			local soma, ok = 0, true; for f = -17, 13, 5 do for _, l in ipairs({ -3, 3 }) do local q = p + d * f + r * l; local y = Corpo.chao(V(q.X, y0, q.Z), 7, 14); if not y or math.abs(y - y0) > 4 or Corpo.fundo(V(q.X, y0, q.Z), y) > 1 then ok = false; break end; soma += (y - y0) ^ 2 end; if not ok then break end end
			if ok then local cf = CFrame.lookAt(V(p.X, y0 + 5, p.Z), V(p.X, y0 + 5, p.Z) + d); if #workspace:GetPartBoundsInBox(cf * CFrame.new(0, 0, 2), V(8, 7, 34), lv) > 0 then ok = false end end
			if ok then local n = math.sqrt(soma / 14) + folga * 0.06; if not nota or n < nota then mel, nota, dirM = V(p.X, y0, p.Z), n, d end end
		end
	end end; return mel, dirM, nota
end
local function lugarNinho(p)                                               -- perto do marcador, o pedaco mais plano, seco e sem nada em cima
	local mel, nota; local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = { workspace.Terrain }
	for dx = -30, 30, 6 do for dz = -30, 30, 6 do local ok, y = Corpo.livreEm(p + V(dx, 0, dz)); if ok then
		local s, m = 0, true; for i = 1, 12 do local a = i / 12 * 6.2832; local q = V(p.X + dx + math.cos(a) * 9, y, p.Z + dz + math.sin(a) * 9); local h = Corpo.chao(q, 8, 14); if not h or Corpo.fundo(q, h) > 0 then m = false; break end; s = math.max(s, math.abs(h - y)) end
		if m then local n = s + math.sqrt(dx * dx + dz * dz) * 0.02; if (not nota or n < nota) and #workspace:GetPartBoundsInBox(CFrame.new(p.X + dx, y + 5, p.Z + dz), V(19, 8, 19), lv) == 0 then mel, nota = V(p.X + dx, y, p.Z + dz), n end end
	end end end; return mel, nota
end
local function ninho(marca)
	local B = biomas(); local c0 = lugarNinho(marca.Position); if not c0 then log("ninho %s: sem lugar plano", tostring(marca:GetAttribute("Id"))) return nil end
	B.Ninhos.temas.Basilisco = { Grossos = Color3.fromRGB(74, 62, 46), Finos = Color3.fromRGB(96, 112, 56), palha = Color3.fromRGB(96, 112, 58), cinza = Color3.fromRGB(60, 54, 40) }      -- raizes escuras e musgo
	local n = Instance.new("Model"); n.Name = "Ninho_Basilisco"; n.ModelStreamingMode = Enum.ModelStreamingMode.Atomic; local coroa = B.Ninhos.selvagem(n, c0, "Basilisco", 0.86, "palha"); local meio = coroa.PrimaryPart; n.PrimaryPart = meio; n:SetAttribute("Raio", 9.1 + 1.2)
	local base = CFrame.new(c0) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0); local ovos = {}
	for i, q in ipairs({ { -0.9, -1.7, 1 }, { 2.6, 0.3, 0.84 }, { -1.5, 2.3, 0.88 } }) do local w = base * V(q[1], 0, q[2]); local o = B.Ovo.parado(n, i == 1 and "Ovo" or "OvoVisual", B.Ninhos.chao(w) + V(0, 0.22, 0), "basilisco", i * 1.3, q[3]); ovos[i] = o end
	CS:AddTag(n, "NinhoBasilisco"); n.Parent = pasta
	local mapa = Mapa.novo(c0, 130); local posto, dir, nt = lugarPosto(c0, 9.1, mapa); if not posto then log("ninho sem lugar para a mae") n:Destroy() return nil end
	-- a casa: chao de lama embaixo do ninho e do posto da mae, com raizes, troncos, juncos e ossos na beira (nada no lugar onde ela deita nem na frente dela)
	local desfaz = Casa.lama({ { c0, 17 }, { posto + dir * 7, 9 }, { posto - dir * 7, 9 } }, c0.X % 17); local enf = Instance.new("Model"); enf.Name = "Casa"; enf.Parent = n; local evita = { { c0, 10.4 } }; for f = -20, 26, 5 do table.insert(evita, { posto + dir * f, 5 }) end
	if pacote:FindFirstChild("Casa") then Casa.enfeitar(enf, c0, Casa.NINHO, evita, rng, pacote.Casa) end
	local x = { m = n, marca = marca, c0 = c0, ovo = ovos[1], desfaz = desfaz, posto = posto }; local s
	local function mae(primeira)
		if not n.Parent then return end; local onde, d = posto, dir; if not primeira then for _ = 1, 40 do onde = mapa:sorteio(rng, c0, 70); if not perto(onde, 110) then break end; task.wait(3) end; d = (c0 - onde) * XZ end
		s = criar({ centro = c0, raio = 120, mapa = mapa, descansos = {}, lamas = {}, ninho = n, posto = posto, postoOlha = posto + dir * 30, aoMorrer = function(q, quem) log("mae caiu (%s)", quem and quem.Name or "-"); enterrar(q, quem, function() task.wait(rng:NextNumber(C.renasce[1], C.renasce[2])); mae(false) end) end }, onde, d); x.mae = s; s:estado("guarda", 30)
	end; mae(true)
	local pr = Instance.new("ProximityPrompt"); pr.ObjectText = "Ovo de Basilisco"; pr.ActionText = "Pegar ovo"; pr.HoldDuration = N.pegar; pr.MaxActivationDistance = N.alcance; pr.RequiresLineOfSight = false; pr.Parent = ovos[1]
	local function visivel(v) pr.Enabled = v; ovos[1].CanCollide = v; for _, q in ipairs(ovos[1]:GetChildren()) do if q:IsA("BasePart") then q.Transparency = v and 0 or 1 end end end
	pr.PromptButtonHoldBegan:Connect(function(plr) if x.mae and plr.Character then x.mae:alarme(plr.Character) end end)      -- o guardiao sempre percebe a coleta
	pr.Triggered:Connect(function(plr)
		local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); local d = D[plr.UserId]; if not (r and d and pr.Enabled) or (r.Position - ovos[1].Position).Magnitude > N.alcance + 3 then return end
		if d.ovo or d.tem or d.bicho or plr:GetAttribute("OvoFugaBasilisco") then aviso(plr, "Você já tem um basilisco") return end
		visivel(false); plr:SetAttribute("OvoBasilisco", true); plr:SetAttribute("OvoFugaBasilisco", true); costas(plr); aviso(plr, "Fuja com o ovo!"); if x.mae then x.mae:roubado(plr.Character) end; log("%s pegou o ovo", plr.Name)
		task.spawn(function()
			local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid"); local ok = false
			while plr.Parent and h and h.Health > 0 and r.Parent do if ((r.Position - c0) * XZ).Magnitude > N.salvo then ok = true; break end; task.wait(0.25) end
			x.pad = x.mae and x.mae.m:GetAttribute("Padrao") or x.pad; plr:SetAttribute("OvoFugaBasilisco", nil); if x.mae then x.mae:recuperou() end
			if ok then d.ovo = true; d.ovoFim = 0; d.ovoPad = x.pad; d.volta = os.time(); task.spawn(Dados.salvar, plr.UserId, d); x.some = os.clock() + rng:NextNumber(N.volta[1], N.volta[2]); aviso(plr, "O ovo de basilisco é seu"); log("%s escapou com o ovo", plr.Name)
			else if plr.Parent then plr:SetAttribute("OvoBasilisco", nil); costas(plr) end; visivel(true); log("o ovo voltou para o ninho") end
		end)
	end)
	x.visivel = visivel; ninhos[n] = x; ultimo = marca; log("ninho em %.0f, %.0f (posto %.1f)", c0.X, c0.Z, nt); return x
end
-- ovo guardado de cada jogador
local function entrou(plr)
	local ok, d = Dados.carregar(plr.UserId); if not ok then warn("[Basilisco] sem dados de um jogador: ele nao pode pegar o ovo nesta visita") return end; D[plr.UserId] = d or { ovo = false, tem = false, volta = 0 }
	plr.CharacterAdded:Connect(function(ch) ch:WaitForChild("UpperTorso", 10); task.wait(0.6); costas(plr) end); if D[plr.UserId].ovo and (D[plr.UserId].ovoFim or 0) == 0 then plr:SetAttribute("OvoBasilisco", true); costas(plr) end; Jogador.entrou(plr, D[plr.UserId])
end

Jogador.iniciar({ cfg = C, molde = molde, mods = mods, costas = costas, tema = { Grossos = Color3.fromRGB(74, 62, 46), Finos = Color3.fromRGB(96, 112, 56), Forro = Color3.fromRGB(96, 112, 58), Monte = Color3.fromRGB(60, 54, 40) } })
task.spawn(function()
	local Ch = require(RS:WaitForChild("Choco"):WaitForChild("Choco")); Ch.especies.basilisco = Ch.especies.basilisco or { casca = "Escama", alt = 4.6, cor = Color3.fromRGB(104, 116, 74), brilho = Color3.fromRGB(150, 235, 70), elemento = "agua", livre = 5, fora = 9.1, bioma = "pantano" }
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end; Players.PlayerAdded:Connect(entrou); Players.PlayerRemoving:Connect(function(p) D[p.UserId] = nil; Jogador.saiu(p) end)
	for _, t in ipairs(marcas("Territorio")) do local ok, e = pcall(territorio, t); if not ok then warn("[Basilisco] " .. tostring(e)) end; task.wait() end
	local sit = marcas("LocalNinhoElegivel"); local t0 = os.clock()
	while N.ligado do
		for n, x in pairs(ninhos) do if x.some and os.clock() > x.some and not perto(x.c0, N.limpaDist) then ninhos[n] = nil; if x.mae then vivos[x.mae] = nil; x.mae.m:Destroy() end; n:Destroy(); x.desfaz() end end
		local k = 0; for _ in pairs(ninhos) do k += 1 end
		if k < 1 + math.floor(math.max(0, #Players:GetPlayers() - 1) / N.jogadoresPorNinho) then
			local L = {}; for _, s in ipairs(sit) do local usado = s == ultimo; for _, x in pairs(ninhos) do if x.marca == s then usado = true end end; if not usado and (os.clock() - t0 < 60 or not perto(s.Position, 260)) then table.insert(L, s) end end
			if #L > 0 then local q = L[rng:NextInteger(1, #L)]; local ok, e = pcall(ninho, q); if not ok then warn("[Basilisco] ninho: " .. tostring(e)) end; if not ok or not e then table.remove(sit, table.find(sit, q)) end end      -- lugar que nao serve sai da lista
		end
		task.wait(5)
	end
end)

-- ------------------------------------------------------------------ relogio: o corpo anda todo quadro, a cabeca pensa 10x por segundo; longe dos jogadores, dorme
Run.Heartbeat:Connect(function(dt)
	dt = math.min(dt, 0.1); local t = os.clock()
	for s in pairs(vivos) do
		if t > (s.tDorme or 0) then s.tDorme = t + 1; local p = s.c.pos; if s.dorme then if perto(p, C.acorda) then s.dorme = false end elseif not perto(p, C.dorme) and s.est ~= "morto" then s.dorme = true; s.m:SetAttribute("EmAtaque", nil); if s.est == "luta" then s:voltar() end; if s.mae and s.op.ninho.Parent and not perto(s.op.posto, C.dorme) then s.c.pos = s.op.posto; s.c.vel = 0; s:estado("guarda", 25) end end end      -- ninguem por perto: a mae ja esta de volta ao lado do ninho
		if not s.dorme and s.m.Parent then
			s.fase += dt; if s.fase >= 0.1 then local ok, e = pcall(s.pensar, s, s.fase); if not ok and t > (s.tErro or 0) then s.tErro = t + 5; warn("[Basilisco] " .. tostring(e)) end; s.fase = 0 end
			local ok, e = pcall(s.c.passo, s.c, dt); if not ok and t > (s.tErro or 0) then s.tErro = t + 5; warn("[Basilisco] " .. tostring(e)) end
		end
	end
end)
-- testes (so servidor)
local bf = Instance.new("BindableFunction"); bf.Name = "Basilisco_Teste"; bf.Parent = SS
bf.OnInvoke = function(cmd, a, b, c)
	if cmd:sub(1, 1) == "j" then return Jogador.teste(cmd, a, b, c) end
	if cmd == "lista" then local L = {}; for s in pairs(vivos) do table.insert(L, { m = s.m, est = s.est, mae = s.mae, dorme = s.dorme, pos = s.c.pos, regiao = s.op.regiao, vida = s.m:GetAttribute("Vida"), vel = s.c.vel, t = s.t }) end; return L end
	if cmd == "rapido" then C.renasce = { 5, 8 }; return true end
	if cmd == "ninhos" then local L = {}; for n, x in pairs(ninhos) do table.insert(L, { m = n, c0 = x.c0, some = x.some, mae = x.mae and x.mae.m }) end; return L end
	for s in pairs(vivos) do if s.m == a then
		if cmd == "estado" then s:postura(nil); if b == "patrulha" then s:patrulhar() elseif b == "Deitado" then s:estado("descanso", 60); s:postura("Deitado") elseif b == "Emboscado" then s:estado("emboscada", 60); s:postura("Emboscado") else s:estado(b, 30) end
		elseif cmd == "por" then s.c.pos = b; s.c.vel = 0; s.dorme = false elseif cmd == "virar" then s.c.yaw = b elseif cmd == "atacar" then s:atacar(b) end; return true end end
	if cmd == "dados" then return D[a.UserId] elseif cmd == "limparOvo" then local d = D[a.UserId]; d.ovo = false; a:SetAttribute("OvoBasilisco", nil); costas(a); Dados.salvar(a.UserId, d) end
end
