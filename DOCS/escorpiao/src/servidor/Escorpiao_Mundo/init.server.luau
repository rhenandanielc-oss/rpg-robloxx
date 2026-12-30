-- Escorpiao_Mundo (servidor) - 27/12: os tres territorios de Escorpiao Colossal do Deserto de Cristal e o ninho com o ovo (poucos ninhos, conforme o numero de jogadores).
-- Territorios, areias de tocaia e lugares de ninho sao os marcadores de Deserto_de_Cristal.Habitats.Ecologia_Fauna.Escorpiao_Colossal. Numeros em Config. RETORNO: Config.ligado = false.
local SS, RS, SSS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local Players, CS, Run, Tw = game:GetService("Players"), game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("TweenService")
local C = require(script.Config); if not C.ligado then return end
local Corpo, IA, Mapa, Territorio, Dados, Vestir, Jogador = require(script.Corpo), require(script.IA), require(script.Mapa), require(script.Territorio), require(script.Dados), require(script.Vestir), require(script.Jogador)
local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new(); local function log(f, ...) print("[Escorpiao] " .. string.format(f, ...)) end
local pacote = SS:WaitForChild(C.pacote, 20); if not (pacote and pacote:FindFirstChild("Corpos") and pacote.Corpos:FindFirstChild("Adulto") and pacote:FindFirstChild("Cores")) then warn("[Escorpiao] sem modelo") return end; Vestir.usar(pacote)
local hab = workspace; for _, n in ipairs(C.habitat) do hab = hab and hab:WaitForChild(n, 30) end; if not hab then warn("[Escorpiao] sem habitat") return end
local pasta = workspace:FindFirstChild(C.pasta) or Instance.new("Folder"); pasta.Name = C.pasta; pasta.Parent = workspace
local clipes = {}; do local L = RS:WaitForChild("Escorpiao_Clipes", 10); for nome, t in pairs(L and require(L) or {}) do local a = Instance.new("Animation"); a.Name = nome; a.AnimationId = t.id; clipes[nome] = { obj = a, vazio = t.id == "", loop = t.loop, dur = t.dur, cabeca = nome:find("Mov") ~= nil } end end
local mods = { clipes = clipes }
local function marcas(onde, nome) local L = {}; for _, x in ipairs(onde:GetDescendants()) do if x:IsA("BasePart") and x.Name == nome then table.insert(L, x) end end; return L end
local function perto(p, d) for _, q in ipairs(Players:GetPlayers()) do local r = q.Character and q.Character:FindFirstChild("HumanoidRootPart"); if r and (r.Position - p).Magnitude < d then return true end end return false end
local casas, mortos = {}, {}

local function criar(H, e, onde)                                             -- e = linha de Config.grupo
	local m = Vestir.novo(e.corpo, false); m.Name = "Escorpiao_" .. e.papel; local a = rng:NextNumber(0, 6.28); m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic; m:PivotTo(CFrame.new(onde) * CFrame.Angles(0, a, 0)); Vestir.tamanho(m, e.corpo, e.k)
	local pad = Vestir.sorteia(rng); m:SetAttribute("Padrao", pad[1]); Vestir.cor(m, pad[2]); CS:AddTag(m, "EscorpiaoSelvagem"); m.Parent = pasta; local s
	s = IA.novo(m, { H = H, papel = e.papel, k = e.k, vida = e.vida, dano = e.dano, res = e.res, mods = mods, aoMorrer = function(_, quem)
		log("%s: %s caiu (%s)", H.nome, e.papel, quem and "jogador" or "-"); H:sai(s); mortos[s] = true
		task.delay(C.corpo, function()                                      -- o corpo fica no chao um tempo, some, e o lugar dele no territorio volta depois
			if m.Parent then for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false; if p.Transparency < 1 then Tw:Create(p, TweenInfo.new(1.6), { Transparency = 1 }):Play() end end end; s.c.sumindo = true; task.wait(1.7) end
			mortos[s] = nil; m:Destroy(); task.wait(rng:NextNumber(C.renasce[1], C.renasce[2])); local p; for _ = 1, 60 do p = H.mapa:sorteio(rng, onde, 90); if not perto(p, C.renasceLonge) then break end; p = nil; task.wait(3) end; if p then H.criar(e, p) end
		end)
	end }); s.fase = rng:NextNumber(0, 0.1); H:entra(s); s.c.pos = onde; if H.pronta then H:assenta(s) end; return s
end
local function firme(L, mapa, longe) local r = {}; for _, x in ipairs(L) do local k = mapa:perto(x.Position, longe); if k then table.insert(r, mapa:pos(k)) end end; return r end
local function territorio(f)
	local t = f:FindFirstChild("Territorio"); if not t then return end; local raio, centro = t:GetAttribute("Raio") or 520, t.Position; local mapa = Mapa.novo(centro, raio); if #mapa.lista < 200 or #mapa.areia < 60 then log("%s sem areia suficiente (%d, %d)", f.Name, #mapa.lista, #mapa.areia) return end
	local pontos = firme(marcas(f, "Zona_Emboscada_Areia"), mapa, 26); local casa = firme(marcas(f, "LocalNinhoElegivel"), mapa, 40); for _, p in ipairs(pontos) do table.insert(casa, p) end
	local H = Territorio.novo({ nome = f.Name, centro = centro, raio = raio, mapa = mapa, pontos = pontos, casa = casa }); H.criar = function(e, p) return criar(H, e, p) end; for _, e in ipairs(C.grupo) do criar(H, e, mapa:sorteio(rng)) end; H.pronta = true; for _, s in ipairs(H.membros) do H:assenta(s) end
	table.insert(casas, H); log("%s: %d celulas, %d de areia, %d tocaias, %d escorpioes", f.Name, #mapa.lista, #mapa.areia, #pontos, #H.membros)
end

-- ------------------------------------------------------------------ ninho
local Bi; local function biomas() if not Bi then Bi = require(SSS:WaitForChild("Refugio_Biomas")) end; return Bi end
local ninhos, ultimo = {}, nil; local N = C.ninho; local RE = RS:FindFirstChild("CrocodiloOvo")
local function aviso(plr, t) RE = RE or RS:FindFirstChild("CrocodiloOvo"); if RE then RE:FireClient(plr, "aviso", t) end end
local D = {}                                                               -- [uid] = dados do jogador
local TEMA = { Grossos = Color3.fromRGB(116, 92, 66), Finos = Color3.fromRGB(158, 130, 92), palha = Color3.fromRGB(186, 156, 108), Forro = Color3.fromRGB(202, 170, 118), Monte = Color3.fromRGB(196, 160, 106), cinza = Color3.fromRGB(104, 88, 70) }      -- galhos secos do deserto e areia
local function costas(plr)                                                  -- o ovo vai preso as costas de quem pegou
	local ch = plr.Character; if not ch then return end; local v = ch:FindFirstChild("OvoEscorpiaoNasCostas"); if v then v:Destroy() end; local d = D[plr.UserId]; local t = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"); if not (t and plr:GetAttribute("OvoEscorpiao")) or (d and d.ovoFim or 0) > 0 then return end
	local o = biomas().Ovo.parado(ch, "OvoEscorpiaoNasCostas", t.Position, "escorpiao", 0, 0.4); local base = o.CFrame; o.CanCollide = false; o.Massless = true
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
		local s, m = Corpo.solo(V(p.X + dx, y, p.Z + dz)) == Enum.Material.Sand and 0 or 1.2, true; for i = 1, 12 do local a = i / 12 * 6.2832; local q = V(p.X + dx + math.cos(a) * 9, y, p.Z + dz + math.sin(a) * 9); local h = Corpo.chao(q, 8, 14); if not h or Corpo.fundo(q, h) > 0 then m = false; break end; s = math.max(s, math.abs(h - y)) end
		if m then local n = s + math.sqrt(dx * dx + dz * dz) * 0.02; if (not nota or n < nota) and #workspace:GetPartBoundsInBox(CFrame.new(p.X + dx, y + 5, p.Z + dz), V(19, 8, 19), lv) == 0 then mel, nota = V(p.X + dx, y, p.Z + dz), n end end
	end end end; return mel, nota
end
local function ninho(H)
	local B = biomas(); local c0, nota; for _, p in ipairs(H.casa) do local q, n = lugarNinho(p); if q and (not nota or n < nota) then c0, nota = q, n end; task.wait() end; if not c0 then log("ninho %s: sem lugar plano", H.nome) return nil end; local posto, dir, nt = lugarPosto(c0, 10.4); if not posto then log("ninho %s: sem lugar para a guarda", H.nome) return nil end
	B.Ninhos.temas.Escorpiao = TEMA; local n = Instance.new("Model"); n.Name = "Ninho_Escorpiao"; n.ModelStreamingMode = Enum.ModelStreamingMode.Atomic; local coroa = B.Ninhos.selvagem(n, c0, "Escorpiao", 0.9, "palha"); local meio = coroa.PrimaryPart; n.PrimaryPart = meio; n:SetAttribute("Raio", 9.5 + 1.2)
	local base = CFrame.new(c0) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0); local ovos = {}
	for i, q in ipairs({ { -0.4, -0.9, 1 }, { 2.5, 1.5, 0.82 } }) do local w = base * V(q[1], 0, q[2]); ovos[i] = B.Ovo.parado(n, i == 1 and "Ovo" or "OvoVisual", B.Ninhos.chao(w) + V(0, 0.22, 0), "escorpiao", i * 1.3, q[3]) end
	CS:AddTag(n, "NinhoEscorpiao"); n.Parent = pasta; local esconde; for _, r in ipairs({ 30, 36, 42, 50 }) do for i = 0, 15 do local a = i / 16 * 6.2832; local q = c0 + V(math.cos(a), 0, math.sin(a)) * r; local y = (q - posto).Magnitude > 27 and Corpo.livreEm(q, 0.1); if y and Corpo.areia(V(q.X, y, q.Z), (c0 - q).Unit * XZ, 1) then esconde = V(q.X, y, q.Z) break end end; if esconde then break end end      -- a areia onde o macho espera
	local esconde2; if esconde then local d0 = ((esconde - c0) * XZ).Unit; for _, r in ipairs({ 34, 42, 50, 58 }) do for i = 0, 10 do local a = math.ceil(i / 2) * (i % 2 == 0 and 1 or -1) * 0.24; local d = CFrame.Angles(0, a, 0):VectorToWorldSpace(-d0); local q = c0 + d * r; local y = (q - posto).Magnitude > 27 and Corpo.livreEm(q, 0.1); if y and Corpo.areia(V(q.X, y, q.Z), -d, 1) then esconde2 = V(q.X, y, q.Z) break end end; if esconde2 then break end end end      -- e, do outro lado, o terceiro
	local x = { m = n, H = H, c0 = c0, ovo = ovos[1], posto = posto, postoOlha = posto + dir * 40, esconde = esconde, esconde2 = esconde2 }; H.ninho = x; for _, s in ipairs(H.membros) do if s.papel == "mae" or s.papel == "macho" or s.papel == "comum" and esconde2 then if s.dorme and not perto(s.c.pos, C.acorda) and not perto(c0, C.acorda) then H:assenta(s) elseif s.est == "vida" then s:desperta(); s.plano = nil end end end
	local pr = Instance.new("ProximityPrompt"); pr.ObjectText = "Ovo de Escorpião"; pr.ActionText = "Pegar ovo"; pr.HoldDuration = N.pegar; pr.MaxActivationDistance = N.alcance; pr.RequiresLineOfSight = false; pr.Parent = ovos[1]
	local function visivel(v) pr.Enabled = v; ovos[1].CanCollide = v; for _, q in ipairs(ovos[1]:GetChildren()) do if q:IsA("BasePart") then q.Transparency = v and 0 or 1 end end end
	local levando = {}; local function parou(plr) local l = levando[plr]; if l then levando[plr] = nil; l:Disconnect() end end      -- colher leva 6 s e qualquer golpe interrompe (mesma regra do ovo de dragao, 26/12)
	pr.PromptButtonHoldBegan:Connect(function(plr) if not plr.Character then return end; H:alarme(plr.Character); parou(plr); local h = plr.Character:FindFirstChildOfClass("Humanoid"); if not h then return end; local v0 = h.Health; levando[plr] = h.HealthChanged:Connect(function(v) if v < v0 - 0.5 and pr.Enabled and levando[plr] then parou(plr); pr.Enabled = false; aviso(plr, "O golpe fez você largar o ovo"); task.delay(0.8, function() if n.Parent and ovos[1].CanCollide then pr.Enabled = true end end) end; v0 = v end) end)
	pr.PromptButtonHoldEnded:Connect(parou)
	pr.Triggered:Connect(function(plr)
		local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); local d = D[plr.UserId]; if not (r and d and pr.Enabled) or (r.Position - ovos[1].Position).Magnitude > N.alcance + 3 then return end
		if d.ovo or d.tem or d.bicho or plr:GetAttribute("OvoFugaEscorpiao") then aviso(plr, "Você já tem um escorpião") return end
		visivel(false); plr:SetAttribute("OvoEscorpiao", true); plr:SetAttribute("OvoFugaEscorpiao", true); local pesa = plr:GetAttribute("OvoFuga") == nil; if pesa then plr:SetAttribute("OvoFuga", true) end; costas(plr); if not pesa then aviso(plr, "Fuja com o ovo!") end; H:roubado(plr.Character); log("ovo levado")
		task.spawn(function()
			local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid"); local ok = false
			while plr.Parent and h and h.Health > 0 and r.Parent do if ((r.Position - c0) * XZ).Magnitude > N.salvo then ok = true; break end; if h.Sit and h:GetState() ~= Enum.HumanoidStateType.Physics and not plr.Character:GetAttribute("CarregadoPor") then aviso(plr, "Não dá para fugir montado: o ovo voltou para o ninho"); break end; task.wait(0.25) end      -- montado seria facil demais
			if pesa then plr:SetAttribute("OvoFuga", nil) end
			local l = H:lider(); x.pad = l and l.m:GetAttribute("Padrao") or x.pad; plr:SetAttribute("OvoFugaEscorpiao", nil); H:recuperou()
			if ok then d.ovo = true; d.ovoFim = 0; d.ovoPad = x.pad; d.volta = os.time(); Jogador.gravar(plr); x.some = os.clock() + rng:NextNumber(N.volta[1], N.volta[2]); aviso(plr, "O ovo de escorpião é seu"); log("escapou com o ovo")
			else if plr.Parent then plr:SetAttribute("OvoEscorpiao", nil); costas(plr) end; visivel(true); log("o ovo voltou para o ninho") end
		end)
	end)
	x.visivel = visivel; ninhos[n] = x; ultimo = H; log("ninho em %.0f, %.0f (posto %.1f)", c0.X, c0.Z, nt); return x
end
local function entrou(plr)
	local ok, d = Dados.carregar(plr.UserId); if not ok then warn("[Escorpiao] sem dados de um jogador: ele nao pode pegar o ovo nesta visita") return end; if plr.Parent ~= Players then return end; D[plr.UserId] = d or { ovo = false, tem = false, volta = 0 }
	plr.CharacterAdded:Connect(function(ch) ch:WaitForChild("UpperTorso", 10); task.wait(0.6); costas(plr) end); if D[plr.UserId].ovo and (D[plr.UserId].ovoFim or 0) == 0 then plr:SetAttribute("OvoEscorpiao", true); costas(plr) end; Jogador.entrou(plr, D[plr.UserId])
end

Jogador.iniciar({ cfg = C, mods = mods, costas = costas, tema = TEMA, pacote = pacote })
task.spawn(function()
	for _, p in ipairs(Players:GetPlayers()) do task.spawn(entrou, p) end; Players.PlayerAdded:Connect(entrou); Players.PlayerRemoving:Connect(function(p) D[p.UserId] = nil; Jogador.saiu(p) end)
	for _, f in ipairs(hab:GetChildren()) do if f.Name:match("^Bando_") then local ok, e = pcall(territorio, f); if not ok then warn("[Escorpiao] " .. tostring(e)) end; task.wait() end end
	local t0 = os.clock(); local ruim = {}
	while N.ligado do
		for n, x in pairs(ninhos) do if x.some and os.clock() > x.some and not perto(x.c0, N.limpaDist) then ninhos[n] = nil; x.H.ninho = nil; n:Destroy() end end
		local k = 0; for _ in pairs(ninhos) do k += 1 end
		if k < 1 + math.floor(math.max(0, #Players:GetPlayers() - 1) / N.jogadoresPorNinho) then
			local L = {}; for _, H in ipairs(casas) do if not ruim[H] and not H.ninho and H ~= ultimo and H:papel("mae") and (os.clock() - t0 < 60 or not perto(H.centro, 300)) then table.insert(L, H) end end
			if #L > 0 then local q = L[rng:NextInteger(1, #L)]; local ok, e = pcall(ninho, q); if not ok then warn("[Escorpiao] ninho: " .. tostring(e)) end; if not ok or not e then ruim[q] = true end end      -- lugar que nao serve sai da lista
		end
		task.wait(5)
	end
end)

-- ------------------------------------------------------------------ relogio: cada um dorme sozinho quando nao ha jogador por perto (nao gasta nada); de media distancia anda a 30 quadros por segundo
local function erro(s, e, t) if t > (s.tErro or 0) then s.tErro = t + 5; warn("[Escorpiao] " .. tostring(e)) end end
Run.Heartbeat:Connect(function(dt)
	dt = math.min(dt, 0.1); local t = os.clock()
	for _, H in ipairs(casas) do
		H.fase = (H.fase or 0) + dt; if H.fase >= 0.25 then local ok, e = pcall(H.pensar, H, H.fase); if not ok then erro(H, e, t) end; H.fase = 0 end
		for _, s in ipairs(table.clone(H.membros)) do if s.m.Parent then
			if t > (s.tDorme or 0) then s.tDorme = t + 0.6 + rng:NextNumber(0, 0.3); local p = s.c.pos; local n = H.ninho and (s.papel == "mae" or s.papel == "macho" or s.papel == "comum") and H.ninho.c0; local ativo = s.est ~= "vida"; s.afastado = not perto(p, 135)
				if s.dorme then if perto(p, C.acorda) or n and perto(n, C.acorda) then s.dorme = nil end
				elseif not perto(p, ativo and 420 or C.dorme) and not (n and perto(n, C.dorme)) then s.dorme = true; s.visto = nil; s.roubo, s.ladrao = nil, nil; H:assenta(s) end end
			if not s.dorme then
				s.fase += dt; if s.fase >= 0.1 then local ok, e = pcall(s.pensar, s, s.fase); if not ok then erro(s, e, t) end; s.fase = 0 end
				s.dtA = (s.dtA or 0) + dt; if not s.afastado or s.dtA >= 0.032 then local ok, e = pcall(s.c.passo, s.c, s.dtA); if not ok then erro(s, e, t) end; s.dtA = 0 end
			end end end
	end
	for s in pairs(mortos) do if s.m.Parent then pcall(s.c.passo, s.c, dt) end end      -- termina a queda
end)
-- testes (so servidor)
local bf = Instance.new("BindableFunction"); bf.Name = "Escorpiao_Teste"; bf.Parent = SS
bf.OnInvoke = function(cmd, a, b, c)
	if cmd:sub(1, 1) == "j" then return Jogador.teste(cmd, a, b, c) end
	if cmd == "casas" then local L = {}; for i, H in ipairs(casas) do table.insert(L, { i = i, nome = H.nome, centro = H.centro, n = #H.membros, ninho = H.ninho and H.ninho.c0, posto = H.ninho and H.ninho.posto, esconde = H.ninho and H.ninho.esconde, pontos = H.pontos, areia = #H.mapa.areia, roubando = H.roubando }) end; return L end
	if cmd == "lista" then local L = {}; for i, H in ipairs(casas) do if not a or a == i then for _, s in ipairs(H.membros) do table.insert(L, { h = i, m = s.m, papel = s.papel, est = s.est, sub = s.sub, pos = s.c.pos, vel = s.c.vel, lat = s.c.lat, k = s.c.k, vida = s.m:GetAttribute("Vida"), post = s.c.postura, loco = s.c.loco, acao = s.c.acao and s.c.acao.nome, cauda = s.c.cauda ~= nil, plano = s.plano and s.plano.tipo, enterrado = s.c.enterrado, dorme = s.dorme, preso = s.c.preso, ene = s.energia }) end end end; return L end
	if cmd == "tocaia" then return casas[a]:tocaia(casas[a].membros[b or 1], 0, 300) elseif cmd == "acalma" then for _, s in ipairs(casas[a].membros) do s.raiva = {}; if s.est ~= "vida" then s:voltar() end; s.tCalma = os.clock() + (c or 6) end; return true end
	if cmd == "falhar" then Dados.falhar = a return true elseif cmd == "gravar" then Jogador.gravar(a) return true end
	if cmd == "repor" then for _, x in pairs(ninhos) do x.some = nil; x.visivel(true) end return true end
	if cmd == "ninhoEm" then for n, x in pairs(ninhos) do ninhos[n] = nil; x.H.ninho = nil; n:Destroy() end; return ninho(casas[a]) ~= nil end
	if cmd == "rapido" then C.renasce = { 5, 8 }; return true end
	if cmd == "ninhos" then local L = {}; for n, x in pairs(ninhos) do table.insert(L, { m = n, c0 = x.c0, posto = x.posto, esconde = x.esconde, some = x.some, h = table.find(casas, x.H) }) end; return L end
	for _, H in ipairs(casas) do for _, s in ipairs(H.membros) do if s.m == a then
		if cmd == "por" then s.c.pos = b; s.c.vel = 0; s.c.assentou = nil elseif cmd == "virar" then s.c.yaw = b; s.c.assentou = nil elseif cmd == "atacar" then s:atacar(b) elseif cmd == "plano" then if s.c.enterrado then s:emergir(false) end; s.plano = b elseif cmd == "agir" then s.c:agir(b, c or { trava = true }) elseif cmd == "fn" then return s[b](s, c) end; return true end end end
	if cmd == "dados" then return D[a.UserId] elseif cmd == "limparOvo" then local d = D[a.UserId]; d.ovo = false; a:SetAttribute("OvoEscorpiao", nil); costas(a); Dados.salvar(a.UserId, d) end
end
