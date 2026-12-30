-- PelesArmaduras_Servidor (ServerScriptService) — 16/12/2026 lote "Peles e armaduras do Pantano" [PROVISORIO]
-- Pedido do usuario: armaduras do Crocodilo e do Basilisco; pegar itens; derrotar o animal para conseguir a pele.
-- Tudo validado no SERVIDOR (regra 9): quem derrotou, distancia para pegar, dono da pele, material da bancada.
--   1. Pele aparece quando o corpo do animal some (credito decidido na queda) se foi derrotado por um jogador (credito: quem bateu nos ultimos `creditoSeg`); morte sem
--      jogador (agua, queda, outro animal) nao da pele. O dono pega primeiro; depois de `donoSeg` qualquer um.
--   2. Pegar = segurar E perto da pele (ProximityPrompt; o servidor confere distancia e dono).
--   3. Bancada (r2, no sentido da do Lobo): um aviso "Colocar <pele>"; cada segurar E coloca UM item, que voa ate o manequim
--      de madeira da mesa, e a peca aparece em camadas; com o ultimo item ela se forma (luz, faiscas, nevoa), o material e
--      gasto so nessa hora e a peca vai para o expositor (2 manequins: Crocodilo e Basilisco) onde se veste/tira o conjunto.
--   4. Pecas (r2): malhas do Blender (Armaduras_Pantano) quando montadas no Studio; ate la, versao de partes com as mesmas
--      camadas, estetica escura do pantano. Vestidas como no Lobo (soldadas ao corpo R15). NAO mudam nada no combate.
--   5. Basilisco_Teste: o Basilisco ainda nao existe no jogo (sem modelo nem IA); este e um boneco PROVISORIO de partes,
--      so para testar a pele dele. Revida quem bateu com uma mordida curta e volta 60 s depois de derrotado.
-- Dados: CrocodiloJogador/CrocodiloDados (no jogo, J.aoPegarItem leva a pele para o inventario do Refugio).
-- RETORNO: apagar este script, ReplicatedStorage.PelesArmaduras e PelesArmaduras_Cliente.

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local Tw = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local pasta = RS:WaitForChild("PelesArmaduras")
local CFG = require(pasta:WaitForChild("Config"))
local evAviso = pasta:FindFirstChild("Aviso") or Instance.new("RemoteEvent"); evAviso.Name = "Aviso"; evAviso.Parent = pasta

-- 20/12 lote "Crocodilo completo": itens e pecas ficam nos dados do jogador (CrocodiloJogador.peles), que seguem com ele.
local J = require(SS:WaitForChild("CrocodiloJogador"))
local function dadosDe(pl)                         -- {itens = {nome = n}, pecas = {"crocodilo_capuz" = true}, vestida = "crocodilo"|false}
	local d = J.dados(pl.UserId); return d and d.peles or {itens = {}, pecas = {}, vestida = false}   -- 20/12: sempre novo (antes um jogador sem dados mexia na tabela dos outros)
end
local atualizarAtributos                           -- (definida na bancada) textos dos avisos e pecas que o cliente mostra
local function enviar(pl, texto)
	local d = dadosDe(pl)
	evAviso:FireClient(pl, {itens = d.itens, pecas = d.pecas, texto = texto})
	if atualizarAtributos then atualizarAtributos(pl) end
	local n = 0; for _, v in pairs(d.itens) do n += v end
	pl:SetAttribute("PelesItens", n)                -- (leitura de teste)
end
local function log(...) print("[PelesArmaduras] " .. string.format(...)) end

-- ---------- chao ----------
local rpChao = RaycastParams.new(); rpChao.FilterType = Enum.RaycastFilterType.Include; rpChao.IgnoreWater = false
rpChao.FilterDescendantsInstances = {workspace.Terrain}
local function chaoEm(x, z, y0)
	local r = workspace:Raycast(Vector3.new(x, (y0 or 120) + 4, z), Vector3.new(0, -260, 0), rpChao)
	return r and r.Position.Y or 0
end
local function parte(pai, nome, tam, cf, cor, mat, forma)
	local p = Instance.new(forma == "cunha" and "WedgePart" or "Part"); p.Name = nome; p.Size = tam; p.CFrame = cf
	if forma == "bola" then p.Shape = Enum.PartType.Ball elseif forma == "cilindro" then p.Shape = Enum.PartType.Cylinder end
	p.Color = cor; p.Material = mat or Enum.Material.SmoothPlastic; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = true
	p.Parent = pai
	return p
end

-- ---------- moldes das pecas (r2, 16/12: no sentido das armaduras do Lobo/Urso, estetica escura do Pantano) ----------
-- Um Model por peca em RS.PelesArmaduras.Armaduras.<arm>_<peca>, PrimaryPart "Origem" nos pes do R15 (frente -Z, esquerda -X).
-- Partes nomeadas "<arm>_<peca>_E<n>_<camada>[_E|_D]": n = etapa em que a camada aparece na bancada; _E/_D = lado (braco/perna).
-- Se a pasta ja tiver as malhas (BLENDER/Equipamentos/Armaduras_Pantano, montadas no Studio depois do upload autorizado), usa as malhas;
-- senao monta aqui uma versao PROVISORIA de partes com as mesmas camadas.
local TEMA = {
	crocodilo = {couro = Color3.fromRGB(30, 32, 26), duro = Color3.fromRGB(46, 50, 36), escama = Color3.fromRGB(40, 52, 30), escama2 = Color3.fromRGB(78, 74, 46),
		osso = Color3.fromRGB(182, 166, 122), ferro = Color3.fromRGB(74, 50, 34), musgo = Color3.fromRGB(56, 80, 30), brilho = Color3.fromRGB(60, 240, 170), crista = Color3.fromRGB(58, 54, 36)},
	basilisco = {couro = Color3.fromRGB(24, 28, 30), duro = Color3.fromRGB(34, 50, 38), escama = Color3.fromRGB(30, 64, 40), escama2 = Color3.fromRGB(60, 94, 50),
		osso = Color3.fromRGB(164, 154, 120), ferro = Color3.fromRGB(62, 44, 30), musgo = Color3.fromRGB(48, 70, 32), brilho = Color3.fromRGB(196, 255, 40), crista = Color3.fromRGB(98, 30, 122)},
}
TEMA.aquatico = {couro = Color3.fromRGB(30, 26, 20), ferro = Color3.fromRGB(56, 64, 50), acento = Color3.fromRGB(149, 134, 97),   -- 22/12 capacete aquatico
	brilho = Color3.fromRGB(60, 240, 170), vidro = Color3.fromRGB(70, 150, 110)}
local EXTRA = {}                                                 -- 22/12: pecas avulsas por "<arm>_<peca>"
for _, e in ipairs(CFG.extras or {}) do EXTRA[e.arm .. "_" .. e.peca] = e end
local function nomeDe(arm, peca)                                 -- "Capuz de Crocodilo" / "Capacete Aquático"
	local e = EXTRA[arm .. "_" .. peca]; if e then return e.nome end
	return CFG.nomePeca[peca] .. " de " .. CFG.armaduras[arm].nome
end
-- material/cor por camada (vale para as partes provisorias e para estilizar as malhas)
local function estilo(arm, camada)
	local T = TEMA[arm]; local c = camada:gsub("_[ED]$", "")
	if arm == "aquatico" then                                    -- 22/12: metal escuro, couro no queixo, rebites de bronze, visor de vidro verde
		if c == "vidro" then return Enum.Material.Glass, T.vidro, 0 end
		if c == "couro" then return Enum.Material.Leather, T.couro, 0 end
		if c == "acento" then return Enum.Material.Metal, T.acento, 0 end
		if c == "brilho" then return Enum.Material.Neon, T.brilho, 0 end
		return Enum.Material.Metal, T.ferro, 0
	end
	if c == "couro" or c == "cano" then return Enum.Material.Leather, T.couro, 0
	elseif c == "duro" or c == "ombreira" then return Enum.Material.Leather, T.duro, 0
	elseif c == "escamas" or c == "placas" then return Enum.Material.Slate, T.escama, 0
	elseif c == "gola" then return Enum.Material.Slate, T.escama2, 0
	elseif c == "osso" then return Enum.Material.SmoothPlastic, T.osso, 0
	elseif c == "ferro" then return Enum.Material.CorrodedMetal, T.ferro, 0
	elseif c == "musgo" then return Enum.Material.Grass, T.musgo, 0
	elseif c == "brilho" then return Enum.Material.Neon, T.brilho, 0
	elseif c == "crista" then return Enum.Material.Slate, T.crista, 0
	elseif c == "mascara" then if arm == "crocodilo" then return Enum.Material.Leather, T.duro, 0 end return Enum.Material.Slate, T.escama, 0
	elseif c == "cabeca" then return nil, nil, 0 end                -- cabeca do crocodilo (malha com textura propria)
	return Enum.Material.Leather, T.couro, 0
end
local pastaMoldes = pasta:FindFirstChild("Armaduras")
local function construirMolde(arm, peca)
	local m = Instance.new("Model"); m.Name = arm .. "_" .. peca
	local o = Instance.new("Part"); o.Name = "Origem"; o.Size = Vector3.new(0.2, 0.2, 0.2); o.Transparency = 1; o.Anchored = true
	o.CanCollide = false; o.CanQuery = false; o.CanTouch = false; o.CFrame = CFrame.new(); o.Parent = m; m.PrimaryPart = o
	local croc = arm == "crocodilo"
	local function P(n, camada, tam, cf, forma)
		local mat, cor = estilo(arm, camada)
		return parte(m, arm .. "_" .. peca .. "_E" .. n .. "_" .. camada, tam, cf, cor, mat, forma)
	end
	local function C(x, y, z) return CFrame.new(x, y, z) end
	local A = CFrame.Angles; local r = math.rad
	if peca == "capacete" then
		-- 22/12 PROVISORIO de partes (vale ate a malha do Blender ser enviada): casco redondo, visor de vidro verde, aro, gola, crista
		P(1, "ferro", Vector3.new(1.66, 1.62, 1.68), C(0, 4.92, 0.02), "bola")
		P(2, "aro", Vector3.new(0.12, 0.92, 1.08), C(0, 4.94, -0.74) * A(0, r(90), 0), "cilindro")
		P(2, "vidro", Vector3.new(0.13, 0.7, 0.88), C(0, 4.94, -0.81) * A(0, r(90), 0), "cilindro").Transparency = 0.45
		P(3, "gola", Vector3.new(0.26, 1.9, 1.9), C(0, 4.27, 0.02) * A(0, 0, r(90)), "cilindro")
		for _, sx in ipairs({-1, 1}) do P(3, "gola", Vector3.new(0.18, 0.42, 0.42), C(sx * 0.82, 4.9, 0.05), "cilindro") end
		P(4, "crista", Vector3.new(0.08, 0.26, 1.5), C(0, 5.75, 0.1))
		for _, sx in ipairs({-1, 1}) do P(5, "brilho", Vector3.new(0.04, 0.18, 0.18), C(sx * 0.92, 4.9, 0.05), "cilindro") end
	elseif peca == "capuz" then
		-- E1 capuz de couro (rosto livre) + manto curto nos ombros
		P(1, "couro", Vector3.new(1.52, 0.3, 1.54), C(0, 5.6, 0.04))
		P(1, "couro", Vector3.new(1.52, 1.3, 0.3), C(0, 4.98, 0.66))
		for _, sx in ipairs({-1, 1}) do P(1, "couro", Vector3.new(0.22, 1.3, 1.36), C(sx * 0.7, 4.98, 0.06)) end
		P(1, "couro", Vector3.new(2.3, 0.32, 1.3), C(0, 4.26, 0.12))
		for k = 0, 6 do P(1, "couro", Vector3.new(0.26, 0.5 + (k % 3) * 0.08, 0.06), C(-0.96 + k * 0.32, 3.92, 0.78) * A(r(-8), 0, 0)) end
		if croc then
			-- E2 cranio e maxila do crocodilo por cima da testa + escamas descendo a nuca
			P(2, "escamas", Vector3.new(1.34, 0.32, 1.1), C(0, 5.86, -0.08))
			P(2, "escamas", Vector3.new(1.02, 0.3, 1.5), C(0, 5.66, -1.18) * A(r(4), 0, 0))
			P(2, "escamas", Vector3.new(0.7, 0.24, 0.4), C(0, 5.7, -2.0))
			for _, sx in ipairs({-1, 1}) do P(2, "escamas", Vector3.new(0.32, 0.24, 0.34), C(sx * 0.4, 6.06, -0.38)) end
			for i = 0, 3 do for _, sx in ipairs({-1, 0, 1}) do
				P(2, "escamas", Vector3.new(0.3, 0.16, 0.3), C(sx * 0.38, 5.62 - i * 0.3, 0.86 + i * 0.03) * A(r(-70), 0, 0), "cunha")
			end end
			-- E3 dentes na beira da maxila, colar de dentes, fecho de ferro, musgo pendurado
			for _, sx in ipairs({-1, 1}) do for i = 0, 5 do
				P(3, "osso", Vector3.new(0.08, 0.24 - (i % 2) * 0.08, 0.1), C(sx * 0.45, 5.42, -0.62 - i * 0.26) * A(r(180), 0, 0), "cunha")
			end end
			for k = -3, 3 do P(3, "osso", Vector3.new(0.08, 0.22 - math.abs(k) * 0.02, 0.08), C(k * 0.17, 3.96, -0.64 + math.abs(k) * 0.03) * A(r(180), 0, 0), "cunha") end
			P(3, "ferro", Vector3.new(0.06, 0.34, 0.34), C(0, 4.12, -0.66) * A(0, r(90), 0), "cilindro")
			for k = 0, 7 do P(3, "musgo", Vector3.new(0.06, 0.55 + (k % 3) * 0.12, 0.06), C(-0.84 + k * 0.24, 3.84, 0.72 + (k % 2) * 0.1) * A(r(6), 0, r((k % 3 - 1) * 6))) end
			-- E4 olhos verdes acesos no cranio + runa no fecho
			for _, sx in ipairs({-1, 1}) do P(4, "brilho", Vector3.new(0.14, 0.08, 0.14), C(sx * 0.4, 6.18, -0.42)) end
			P(4, "brilho", Vector3.new(0.16, 0.16, 0.16), C(0, 4.12, -0.72), "bola")
		else
			-- E2 cranio de escamas com arcadas sobre os olhos
			P(2, "escamas", Vector3.new(1.6, 0.4, 1.7), C(0, 5.66, 0.04))
			for _, sx in ipairs({-1, 1}) do P(2, "escamas", Vector3.new(0.62, 0.22, 0.38), C(sx * 0.34, 5.42, -0.72) * A(r(-15), r(sx * -12), 0)) end
			P(2, "escamas", Vector3.new(0.3, 0.16, 0.36), C(0, 5.62, -0.86) * A(r(-40), 0, 0), "cunha")
			for i = 0, 2 do for _, sx in ipairs({-1, 1}) do P(2, "escamas", Vector3.new(0.28, 0.14, 0.3), C(sx * 0.52, 5.5 - i * 0.26, 0.1 + i * 0.22) * A(r(-30), 0, 0), "cunha") end end
			-- E3 crista em laminas roxas da testa a nuca + babado de espinhos dos lados + musgo
			for i = 0, 5 do P(3, "crista", Vector3.new(0.08, 0.6 - math.abs(i - 2) * 0.07, 0.5), C(0, 6.05 - math.max(0, i - 2) * 0.1, -0.45 + i * 0.26) * A(r(-25), 0, 0), "cunha") end
			for _, sx in ipairs({-1, 1}) do for k = 0, 2 do
				P(3, "crista", Vector3.new(0.06, 0.5 - k * 0.08, 0.26), C(sx * 0.95, 5.15 - k * 0.15, -0.1 + k * 0.25) * A(0, 0, r(sx * -60)), "cunha")
			end end
			for k = 0, 6 do P(3, "musgo", Vector3.new(0.06, 0.5 + (k % 3) * 0.1, 0.06), C(-0.72 + k * 0.24, 3.86, 0.74 + (k % 2) * 0.08) * A(r(6), 0, 0)) end
			-- E4 olhos de veneno nas arcadas, presas penduradas e gota acesa, fecho de ferro
			P(4, "brilho", Vector3.new(0.14, 0.18, 0.14), C(0, 3.86, -0.72), "bola")
			P(4, "osso", Vector3.new(0.12, 0.32, 0.12), C(0, 4.0, -0.68) * A(r(180), 0, 0), "cunha")
			for _, sx in ipairs({-1, 1}) do P(4, "osso", Vector3.new(0.08, 0.2, 0.08), C(sx * 0.2, 4.08, -0.64) * A(r(180), 0, 0), "cunha") end
			P(4, "ferro", Vector3.new(0.05, 0.28, 0.28), C(0, 4.22, -0.64) * A(0, r(90), 0), "cilindro")
		end
		-- E5 (r3, pedido do usuario: cobrir a cara sem estragar a armadura) mascara que fecha o rosto, ultima camada do capuz
		P(5, "mascara", Vector3.new(1.18, 1.08, 0.1), C(0, 4.84, -0.7))
		P(5, "mascara", Vector3.new(0.9, 0.3, 0.1), C(0, 4.42, -0.74))
		for _, sx in ipairs({-1, 1}) do P(5, "brilho", Vector3.new(0.3, 0.07, 0.04), C(sx * 0.25, 5.02, -0.78) * A(0, 0, r(sx * (croc and 14 or 18)))) end
		if croc then
			P(5, "mascara", Vector3.new(0.1, 0.6, 0.1), C(0, 4.98, -0.8))
			for _, sx in ipairs({-1, 1}) do
				P(5, "escamas", Vector3.new(0.22, 0.18, 0.08), C(sx * 0.34, 4.6, -0.77) * A(0, 0, r(sx * 20)))
				P(5, "gola", Vector3.new(0.4, 0.09, 0.1), C(sx * 0.26, 5.17, -0.8) * A(0, 0, r(sx * 16)))
				P(5, "osso", Vector3.new(0.08, 0.22, 0.08), C(sx * 0.5, 4.46, -0.74) * A(r(180), 0, 0), "cunha")
			end
			for k = -4, 4 do P(5, "osso", Vector3.new(0.05, 0.13 - math.abs(k) * 0.01, 0.05), C(k * 0.1, 4.54, -0.78) * A(r(180), 0, 0), "cunha") end
			for k = -4, 3 do P(5, "osso", Vector3.new(0.045, 0.1, 0.045), C(k * 0.1 + 0.05, 4.4, -0.78), "cunha") end
		else
			for rr = 0, 3 do for cc = -2, 2 do
				if math.abs(cc * 0.22) <= 0.5 - rr * 0.04 then P(5, "mascara", Vector3.new(0.22, 0.2, 0.06), C(cc * 0.22, 4.62 + rr * 0.17, -0.77 - math.abs(cc) * 0.0) * A(r(12), 0, 0)) end
			end end
			for _, sx in ipairs({-1, 1}) do
				P(5, "crista", Vector3.new(0.05, 0.34, 0.16), C(sx * 0.36, 5.32, -0.8) * A(r(-20), 0, r(sx * -38)), "cunha")
				P(5, "osso", Vector3.new(0.07, 0.3, 0.07), C(sx * 0.13, 4.36, -0.78) * A(r(180), 0, 0), "cunha")
			end
		end
	elseif peca == "peitoral" then
		-- E1 gibao de couro escuro + saiote de tiras rasgadas
		P(1, "couro", Vector3.new(2.18, 2.2, 1.22), C(0, 3.32, 0))
		for _, fz in ipairs({-0.62, 0.62}) do for k = -2, 2 do
			P(1, "couro", Vector3.new(0.34, 0.6 + ((k + 3) % 3) * 0.1, 0.07), C(k * 0.39, 2.0, fz) * A(r(fz < 0 and 8 or -8), 0, 0))
		end end
		-- E2 placas na frente e nas costas (osteodermos do croc / escamas sobrepostas do basilisco)
		for _, fz in ipairs({-0.66, 0.66}) do for rr = 0, 3 do for cc = 0, (rr < 3 and 3 or 2) do
			local x = (cc - (rr < 3 and 1.5 or 1.0)) * 0.42; local y = 4.0 - rr * 0.42
			if croc then P(2, "placas", Vector3.new(0.34, 0.36, 0.14), C(x, y, fz) * A(0, fz < 0 and 0 or r(180), 0))
			else P(2, "placas", Vector3.new(0.4, 0.42, 0.1), C(x + (rr % 2 == 1 and 0.21 or 0), y, fz + (fz < 0 and -0.02 or 0.02)) * A(r(fz < 0 and 10 or -10), 0, 0)) end
		end end end
		-- E3/E4 ombreiras (uma por braco) com dentes (croc) ou laminas (basilisco) e musgo pendurado
		for k, lado in ipairs({"E", "D"}) do
			local sx = lado == "E" and -1 or 1; local ox = sx * 1.47; local n = 2 + k
			for i = 0, 2 do P(n, "ombreira_" .. lado, Vector3.new(1.3 - i * 0.12, 0.3, 1.36 - i * 0.12), C(ox + sx * i * 0.05, 4.32 - i * 0.22, 0) * A(0, 0, r(sx * -16))) end
			for g = 0, 3 do
				if croc then P(n, "osso_" .. lado, Vector3.new(0.12, 0.36, 0.12), C(ox + sx * 0.35, 4.62, -0.42 + g * 0.28) * A(0, 0, r(sx * -50)), "cunha")
				else P(n, "crista_" .. lado, Vector3.new(0.06, 0.6 - math.abs(g - 1.5) * 0.06, 0.26), C(ox + sx * 0.25, 4.75, -0.4 + g * 0.27) * A(0, 0, r(sx * -35)), "cunha") end
			end
			for g = 0, 5 do P(n, "musgo_" .. lado, Vector3.new(0.06, 0.55 + (g % 3) * 0.12, 0.06), C(ox + sx * 0.62, 3.75, -0.5 + g * 0.2) * A(0, 0, r(sx * 8))) end
		end
		-- E5 gola de escamas + corrente de ferro cruzada no peito e nas costas
		P(5, "gola", Vector3.new(2.0, 0.34, 1.4), C(0, 4.38, 0))
		for k = 0, 9 do local t = r(-160 + k * 36); P(5, "gola", Vector3.new(0.3, 0.14, 0.32), C(math.cos(t) * 0.95, 4.58, math.sin(t) * 0.68) * A(0, -t, r(-30)), "cunha") end
		for _, fz in ipairs({-0.68, 0.68}) do for k = 0, 7 do
			local u = (k + 0.5) / 8; local sx = fz < 0 and 1 or -1
			P(5, "ferro", Vector3.new(0.18, 0.1, 0.06), C(sx * (-0.9 + 1.5 * u), 4.15 - 1.45 * u, fz) * A(0, 0, r(sx * 45 + (k % 2) * 90)))
		end end
		-- E6 cinto largo com fivela de ferro e cranio pequeno pendurado
		P(6, "duro", Vector3.new(2.28, 0.3, 1.34), C(0, 2.4, 0))
		P(6, "ferro", Vector3.new(0.07, 0.4, 0.4), C(0, 2.4, -0.7) * A(0, r(90), 0), "cilindro")
		P(6, "osso", Vector3.new(0.28, 0.26, 0.26), C(0.55, 2.2, -0.74))
		P(6, "osso", Vector3.new(0.2, 0.1, 0.16), C(0.55, 2.04, -0.8))
		-- E7 brilho: rachaduras verde-agua entre as placas (croc) / frascos de veneno no cinto (basilisco); costas: escudos altos / crista roxa
		if croc then
			for _, c in ipairs({{-0.42, 3.6, 20}, {0.21, 3.8, -25}, {0, 3.2, 10}, {-0.21, 2.95, -30}, {0.42, 3.38, 35}, {0.63, 3.0, -15}}) do
				P(7, "brilho", Vector3.new(0.04, 0.34, 0.03), C(c[1], c[2], -0.76) * A(0, 0, r(c[3])))
			end
			P(7, "brilho", Vector3.new(0.16, 0.16, 0.16), C(0, 2.4, -0.76), "bola")
			for i = 0, 4 do for _, sx in ipairs({-1, 1}) do P(7, "escamas", Vector3.new(0.28, 0.3, 0.34), C(sx * 0.25, 4.05 - i * 0.4, 0.8), "cunha") end end
		else
			for _, dx in ipairs({-0.35, -0.6}) do P(7, "brilho", Vector3.new(0.12, 0.24, 0.12), C(dx, 2.2, -0.78), "cilindro").CFrame = CFrame.new(dx, 2.2, -0.78) * A(0, 0, r(90)) end
			P(7, "brilho", Vector3.new(0.2, 0.12, 0.06), C(0, 2.4, -0.78))
			for i = 0, 4 do P(7, "crista", Vector3.new(0.08, 0.55 - math.abs(i - 2) * 0.06, 0.42), C(0, 4.1 - i * 0.36, 0.84) * A(r(-70), 0, 0), "cunha") end
		end
	else -- botas: uma malha por perna em cada camada (esquerda = -X)
		for _, lado in ipairs({"E", "D"}) do
			local px = lado == "E" and -0.5 or 0.5; local sx = lado == "E" and -1 or 1
			P(1, "cano_" .. lado, Vector3.new(1.14, 1.25, 1.14), C(px, 0.72, 0))
			P(1, "cano_" .. lado, Vector3.new(0.98, 0.42, 1.32), C(px, 0.21, -0.22))
			if croc then
				for i = 0, 2 do P(2, "placas_" .. lado, Vector3.new(0.4, 0.32, 0.14), C(px, 0.55 + i * 0.36, -0.6)) end
				for i = 0, 1 do P(2, "placas_" .. lado, Vector3.new(0.14, 0.3, 0.34), C(px + sx * 0.6, 0.7 + i * 0.36, 0)) end
			else
				for i = 0, 3 do P(2, "placas_" .. lado, Vector3.new(0.44, 0.28, 0.1), C(px + (i % 2 == 1 and 0.12 or -0.12), 0.5 + i * 0.3, -0.6) * A(r(-10), 0, 0)) end
			end
			P(2, "placas_" .. lado, Vector3.new(0.9, 0.3, 0.12), C(px, 0.24, -0.86) * A(r(20), 0, 0))
			for _, zz in ipairs({0.5, 1.0}) do P(3, "ferro_" .. lado, Vector3.new(1.2, 0.1, 1.2), C(px, zz, 0)) end
			for g = 0, 2 do P(4, "osso_" .. lado, Vector3.new(0.12, 0.12, croc and 0.3 or 0.24), C(px + (g - 1) * 0.28, 0.12, -1.05)) end
			for g = 0, 5 do local t = r(g * 60); P(5, "musgo_" .. lado, Vector3.new(0.05, 0.45 + (g % 2) * 0.12, 0.05), C(px + math.cos(t) * 0.62, 1.12, math.sin(t) * 0.62)) end
			if croc then P(5, "brilho_" .. lado, Vector3.new(0.04, 0.8, 0.03), C(px, 0.9, -0.68))
			else for k = 0, 1 do P(5, "crista_" .. lado, Vector3.new(0.06, 0.42 - k * 0.08, 0.2), C(px + sx * 0.6, 1.15 + k * 0.08, 0.1 + k * 0.2) * A(0, 0, r(sx * -40)), "cunha") end end
		end
	end
	for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") and p.Material == Enum.Material.Neon then p.CastShadow = false end end
	return m
end
local function prepararMoldes()
	if not pastaMoldes then pastaMoldes = Instance.new("Folder"); pastaMoldes.Name = "Armaduras"; pastaMoldes.Parent = pasta end
	local n = 0
	for arm in pairs(CFG.armaduras) do for _, peca in ipairs(CFG.ordem) do
		local nome = arm .. "_" .. peca
		if not (pastaMoldes:FindFirstChild(nome) and pastaMoldes[nome].PrimaryPart) then
			local mm = construirMolde(arm, peca); mm:SetAttribute("Provisorio", true); mm.Parent = pastaMoldes; n += 1
		end
	end end
	for nome, e in pairs(EXTRA) do                              -- 22/12 capacete aquatico (provisorio de partes ate a malha chegar)
		if not (pastaMoldes:FindFirstChild(nome) and pastaMoldes[nome].PrimaryPart) then
			local mm = construirMolde(e.arm, e.peca); mm:SetAttribute("Provisorio", true); mm.Parent = pastaMoldes; n += 1
		end
	end
	log("moldes: %d provisorios de partes, %d no total", n, #pastaMoldes:GetChildren())
end
local function molde(arm, peca) return pastaMoldes and pastaMoldes:FindFirstChild(arm .. "_" .. peca) end
local function etapaDe(q) return tonumber(q.Name:match("_E(%d+)_")) or 1 end

-- ---------- vestir (como o Lobo: soldado ao corpo R15 medido num boneco padrao) ----------
local repouso
local function medirRepouso()
	if repouso then return repouso end
	local ok, rig = pcall(function() return Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15) end)
	if not ok or not rig or not rig:FindFirstChild("HumanoidRootPart") then log("vestir: nao deu para medir o corpo padrao"); return nil end
	rig.HumanoidRootPart.Anchored = true; rig:PivotTo(CFrame.new(0, 4000, 0)); rig.Parent = workspace; task.wait()
	local hrp = rig.HumanoidRootPart; local minY = math.huge
	for _, p in ipairs(rig:GetChildren()) do if p:IsA("BasePart") and p ~= hrp then minY = math.min(minY, p.Position.Y - p.Size.Y / 2) end end
	local pes = CFrame.new(hrp.Position.X, minY, hrp.Position.Z) * (hrp.CFrame - hrp.Position)
	local r = {}
	for _, p in ipairs(rig:GetChildren()) do if p:IsA("BasePart") then r[p.Name] = pes:ToObjectSpace(p.CFrame) end end
	rig:Destroy(); repouso = r; return r
end
local function membro(peca, q, R0)
	if peca == "capuz" or peca == "capacete" then return "Head" end
	local lado = q.Name:gsub("%.%d+$", ""):match("_([ED])$")
	if peca == "botas" then
		if lado then return lado == "E" and "LeftLowerLeg" or "RightLowerLeg" end
		return q.Position.X < 0 and "LeftLowerLeg" or "RightLowerLeg"
	end
	if lado then return lado == "E" and "LeftUpperArm" or "RightUpperArm" end
	return q.Position.Y < 2.6 and "LowerTorso" or "UpperTorso"
end
-- chapeu e cabelo do avatar atravessam o capuz: ficam invisiveis enquanto o capuz esta vestido (oculos e o resto ficam)
local function chapeuOuCabelo(acc)
	local ok, tipo = pcall(function() return acc.AccessoryType end)
	if ok and (tipo == Enum.AccessoryType.Hat or tipo == Enum.AccessoryType.Hair) then return true end
	local h = acc:FindFirstChild("Handle")
	return h and (h:FindFirstChild("HatAttachment") or h:FindFirstChild("HairAttachment")) and true or false
end
local function esconderCabeca(ch, esconder)
	for _, acc in ipairs(ch:GetChildren()) do
		local h = acc:IsA("Accessory") and acc:FindFirstChild("Handle")
		if h and chapeuOuCabelo(acc) then
			if esconder then
				if h:GetAttribute("TranspAntesCapuz") == nil then h:SetAttribute("TranspAntesCapuz", h.Transparency) end
				h.Transparency = 1
			elseif h:GetAttribute("TranspAntesCapuz") ~= nil then
				h.Transparency = h:GetAttribute("TranspAntesCapuz"); h:SetAttribute("TranspAntesCapuz", nil)
			end
		end
	end
end
-- 22/12 (pedidos do usuario): tres lanternas no Capacete Aquatico (testa e dois lados), com botao de acender e apagar.
-- Com o cavaleiro deitado, as tres apontam so para a frente (r3, pedido do usuario: terror; nada de luz no chao ou dos lados). O botao (cliente)
-- pede ao servidor, que poe LanternaAcesa no jogador; saiu do fundo = apaga. So luz [PROVISORIO]. RETORNO: tirar a chamada em vestir.
local LANT = {brilho = 24, brilhoLado = 15, alcance = 60, angulo = 34, facho = 42, fachoLado = 34, larguras = {2, 4, 6, 8, 10, 12, 14, 16}}
local function ligarLanterna(q, ligada)
	for _, x in ipairs(q:GetChildren()) do if x:IsA("Light") or x:IsA("Beam") then x.Enabled = ligada end end
	q.Material = ligada and Enum.Material.Neon or Enum.Material.Glass; q.Color = ligada and Color3.fromRGB(240, 252, 230) or Color3.fromRGB(120, 132, 118)
end
local function porLanterna(q, ligada)
	local lado = q:GetAttribute("Lado") == true
	local s = Instance.new("SpotLight"); s.Name = "Lanterna"; s.Face = Enum.NormalId.Right; s.Brightness = lado and LANT.brilhoLado or LANT.brilho; s.Range = LANT.alcance; s.Angle = LANT.angulo
	s.Color = Color3.fromRGB(232, 246, 224); s.Shadows = false; s.Parent = q
	local a0 = Instance.new("Attachment"); a0.Position = Vector3.new(0.04, 0, 0); a0.Parent = q
	local a1 = Instance.new("Attachment"); a1.Position = Vector3.new(lado and LANT.fachoLado or LANT.facho, 0, 0); a1.Parent = q
	for k, w in ipairs(LANT.larguras) do                         -- facho visivel: leques finos somados = borda macia (os lados usam a metade)
		if not lado or k % 2 == 0 then
			local b = Instance.new("Beam"); b.Attachment0 = a0; b.Attachment1 = a1; b.Width0 = 0.36; b.Width1 = lado and w * 0.6 or w; b.FaceCamera = true; b.Segments = 1; b.LightInfluence = 0; b.LightEmission = 0.7
			b.Color = ColorSequence.new(Color3.fromRGB(225, 245, 215), Color3.fromRGB(150, 190, 150))
			b.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.93), NumberSequenceKeypoint.new(0.5, 0.97), NumberSequenceKeypoint.new(1, 1)}); b.Parent = q
		end
	end
	ligarLanterna(q, ligada)
end
local function lanternas(pl)                                    -- o botao mudou: liga/desliga o que ja esta vestido
	local f = pl.Character and pl.Character:FindFirstChild("ArmaduraPele"); if not f then return end
	for _, q in ipairs(f:GetDescendants()) do if q:IsA("BasePart") and q.Name:match("_lente$") then ligarLanterna(q, pl:GetAttribute("LanternaAcesa") == true) end end
end
local function vestir(pl)
	local ch = pl.Character; if not ch then return end
	local velho = ch:FindFirstChild("ArmaduraPele"); if velho then velho:Destroy() end
	local d = dadosDe(pl); local arm = d.vestida
	local capuz = false
	-- 22/12 lote "Mergulho fundo": no fundo (NoFundo, posto pelo crocodilo no servidor) o Capacete Aquatico entra no lugar do Capuz
	local fundo = pl:GetAttribute("NoFundo") == true and d.pecas["aquatico_capacete"] == true
	local lista = {}
	if arm and CFG.armaduras[arm] then
		for _, peca in ipairs(CFG.ordem) do if d.pecas[arm .. "_" .. peca] and not (fundo and peca == "capuz") then table.insert(lista, {arm, peca}) end end
	end
	if fundo then table.insert(lista, {"aquatico", "capacete"}) end
	if #lista > 0 then
		local hum = ch:FindFirstChildOfClass("Humanoid")
		local R0 = hum and hum.RigType == Enum.HumanoidRigType.R15 and medirRepouso()
		if R0 then
			local f = Instance.new("Folder"); f.Name = "ArmaduraPele"
			for _, ap in ipairs(lista) do
				local arm, peca = ap[1], ap[2]
				local mo = molde(arm, peca)
				if mo and mo.PrimaryPart then
					local c = mo:Clone(); c:PivotTo(CFrame.identity)
					if peca == "capacete" and d.vestida == "basilisco" then   -- 22/12 usuario: aro do visor e rebites na cor da armadura vestida (Basilisco = roxo; Crocodilo/sem = bronze)
						for _, q in ipairs(c:GetDescendants()) do
							if q:IsA("BasePart") and (q.Name:match("_aro$") or q.Name:match("_acento")) then q.Color = TEMA.basilisco.crista end
						end
					end
					if arm == "aquatico" then                             -- 22/12 lote "Acertos finos" (usuario: brilho no visor): no fundo o vidro clareia, o respiro brilha mais
						for _, q in ipairs(c:GetDescendants()) do         -- e uma luz verde fraca sai do visor, para ele aparecer com o cavaleiro deitado. RETORNO: apagar o bloco.
							if q:IsA("BasePart") and q.Name:match("_vidro$") then
								q.Color = Color3.fromRGB(125, 205, 165); q.Transparency = 0.3
								local l = Instance.new("PointLight"); l.Color = Color3.fromRGB(90, 230, 170); l.Brightness = 1.4; l.Range = 7; l.Shadows = false; l.Parent = q
							elseif q:IsA("BasePart") and q.Name:match("_brilho$") then q.Color = Color3.fromRGB(80, 220, 160)
							elseif q:IsA("BasePart") and q.Name:match("_lente$") then porLanterna(q, pl:GetAttribute("LanternaAcesa") == true) end
						end
					end
					local origem = c.PrimaryPart; c.PrimaryPart = nil; origem:Destroy()
					for _, q in ipairs(c:GetChildren()) do
						if q:IsA("BasePart") then
							local bp = membro(peca, q, R0); local alvo = ch:FindFirstChild(bp)
							if alvo and alvo:IsA("BasePart") and R0[bp] then
								local rel = q.CFrame
								q.Anchored = false; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false; q.Massless = true
								q.CFrame = alvo.CFrame * R0[bp]:Inverse() * rel
								local w = Instance.new("Weld"); w.Part0 = alvo; w.Part1 = q; w.C0 = R0[bp]:Inverse() * rel; w.Parent = q
							else q:Destroy() end
						end
					end
					c.Parent = f; if peca == "capuz" or peca == "capacete" then capuz = true end
				end
			end
			f.Parent = ch
		end
	end
	esconderCabeca(ch, capuz)
end

-- ---------- efeitos de formacao (luz, faiscas e nevoa do pantano na cor do conjunto) ----------
local function efeitoForma(pos, cor, dur)
	local a = parte(workspace, "FormaPeleLuz", Vector3.new(0.2, 0.2, 0.2), CFrame.new(pos), cor, Enum.Material.Neon, "bola"); a.Transparency = 1
	local luz = Instance.new("PointLight"); luz.Color = cor; luz.Range = 14; luz.Brightness = 0; luz.Shadows = false; luz.Parent = a
	local fa = Instance.new("ParticleEmitter"); fa.Color = ColorSequence.new(cor); fa.LightEmission = 1; fa.Size = NumberSequence.new(0.18, 0)
	fa.Lifetime = NumberRange.new(0.4, 0.8); fa.Speed = NumberRange.new(5, 9); fa.SpreadAngle = Vector2.new(180, 180); fa.Rate = 0
	fa.Texture = "rbxasset://textures/particles/sparkles_main.dds"; fa.Parent = a
	local ne = Instance.new("ParticleEmitter"); ne.Color = ColorSequence.new(Color3.fromRGB(70, 90, 60), Color3.fromRGB(30, 40, 30)); ne.LightEmission = 0.2
	ne.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 2.2)})
	ne.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.6), NumberSequenceKeypoint.new(1, 1)})
	ne.Lifetime = NumberRange.new(1.2, 2); ne.Speed = NumberRange.new(0.5, 1.5); ne.SpreadAngle = Vector2.new(180, 30); ne.Rate = 0
	ne.Texture = "rbxasset://textures/particles/smoke_main.dds"; ne.Parent = a
	a.Parent = workspace
	Tw:Create(luz, TweenInfo.new(dur * 0.4), {Brightness = 4}):Play()
	ne:Emit(14); fa:Emit(30)
	task.delay(dur * 0.5, function() if a.Parent then fa:Emit(40); Tw:Create(luz, TweenInfo.new(dur * 0.5), {Brightness = 0}):Play() end end)
	Debris:AddItem(a, dur + 2)
end

-- ---------- pele no chao ----------
local function soltarPele(item, n, pos, donoNome)
	local info = CFG.itens[item]
	local y = chaoEm(pos.X, pos.Z, pos.Y + 6)
	local agua = workspace.Terrain:ReadVoxels(Region3.new(Vector3.new(pos.X - 2, y + 0.5, pos.Z - 2), Vector3.new(pos.X + 2, y + 4.5, pos.Z + 2)):ExpandToGrid(4), 4)
	local temAgua = false; for _, a in ipairs(agua[1] or {}) do for _, b in ipairs(a) do if b == Enum.Material.Water then temAgua = true end end end
	if temAgua then y = math.max(y, pos.Y - 0.5) end          -- na agua: fica boiando onde o corpo estava
	local m = Instance.new("Model"); m.Name = "Pele_" .. item
	local cf = CFrame.new(pos.X, y + 0.35, pos.Z) * CFrame.Angles(0, math.random() * 6.28, 0)
	local rolo = parte(m, "Rolo", Vector3.new(2.2, 0.75, 0.75), cf * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)), info.cor, Enum.Material.Slate, "cilindro")
	parte(m, "Aba", Vector3.new(1.9, 0.08, 1.4), cf * CFrame.new(0, -0.14, 0.55), info.cor, Enum.Material.Slate)
	parte(m, "Faixa1", Vector3.new(0.18, 0.82, 0.82), cf * CFrame.new(-0.55, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(80, 56, 34), Enum.Material.Leather, "cilindro")
	parte(m, "Faixa2", Vector3.new(0.18, 0.82, 0.82), cf * CFrame.new(0.55, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(80, 56, 34), Enum.Material.Leather, "cilindro")
	for i = 0, 2 do parte(m, "Escama", Vector3.new(0.12, 0.16, 0.24), cf * CFrame.new(-0.5 + i * 0.5, 0.6, 0), info.cor2, Enum.Material.Slate, "cunha") end
	m.PrimaryPart = rolo
	local brilho = Instance.new("PointLight"); brilho.Color = Color3.fromRGB(255, 230, 170); brilho.Range = 7; brilho.Brightness = 0.6; brilho.Parent = rolo
	m:SetAttribute("Item", item); m:SetAttribute("Qtd", n); m:SetAttribute("Dono", donoNome); m:SetAttribute("Criada", os.clock())
	local pp = Instance.new("ProximityPrompt"); pp.ActionText = "Pegar"; pp.ObjectText = info.nome .. (n > 1 and (" x" .. n) or "")
	pp.HoldDuration = CFG.pele.segurar; pp.MaxActivationDistance = CFG.pele.pegarDist - 1; pp.RequiresLineOfSight = false
	pp.KeyboardKeyCode = Enum.KeyCode.E; pp.Parent = rolo
	pp.Triggered:Connect(function(pl)
		if not m.Parent then return end
		local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		if not hrp or (hrp.Position - rolo.Position).Magnitude > CFG.pele.pegarDist then return end   -- servidor confere
		local dono = m:GetAttribute("Dono")
		if dono and dono ~= pl.Name and os.clock() - m:GetAttribute("Criada") < CFG.pele.donoSeg then
			enviar(pl, "Esta pele é de " .. dono .. " por enquanto"); return
		end
		if not J.dados(pl.UserId) then return end
		m.Parent = nil
		if not (J.aoPegarItem and J.aoPegarItem(pl, item, n)) then local d = dadosDe(pl); d.itens[item] = (d.itens[item] or 0) + n; J.mudou(pl.UserId) end
		log("%s pegou %d %s", pl.Name, n, item)
		enviar(pl, "+" .. n .. " " .. info.nome)
		m:Destroy()
	end)
	CS:AddTag(m, "PeleNoChao")
	m.Parent = workspace
	Debris:AddItem(m, CFG.pele.someSeg)
	log("pele %s x%d caiu em %s (dono %s)", item, n, tostring(Vector3.new(pos.X, y, pos.Z)), tostring(donoNome))
	return m
end

-- ---------- quem derrotou ----------
local ultimoGolpe = {}                                -- [modelo] = {de = nome, em = os.clock()}
local function registrarGolpe(m, op)
	if type(op) == "table" and op.de and Players:FindFirstChild(op.de) then ultimoGolpe[m] = {de = op.de, em = os.clock()} end
end
-- 16/12 r2 (pedido do usuario): o credito e decidido na queda, mas a pele so aparece quando o corpo some.
do	-- 20/12: golpe vindo de outro animal ou arma do jogo (ReceberDano): o credito e do jogador ou do dono do animal que bateu
	local fe = SS:FindFirstChild("Crocodilo_Ferido") or Instance.new("BindableEvent"); fe.Name = "Crocodilo_Ferido"; fe.Parent = SS
	fe.Event:Connect(function(m, q)
		local pl = q and (Players:GetPlayerFromCharacter(q) or Players:GetPlayerByUserId(q:GetAttribute("DonoUserId") or 0))
		if pl then ultimoGolpe[m] = {de = pl.Name, em = os.clock()} end
	end)
end
local function quemDerrotou(m)
	local g = ultimoGolpe[m]; ultimoGolpe[m] = nil
	if not g or os.clock() - g.em > CFG.pele.creditoSeg then log("%s caiu sem golpe de jogador recente: sem pele", m:GetFullName()); return nil end
	return g.de
end
local function darPele(nome, tipo, pos)
	local pl = nome and Players:FindFirstChild(nome)
	if not pl then if nome then log("%s saiu antes do corpo sumir: sem pele", nome) end return end
	local item = CFG.armaduras[tipo].item
	soltarPele(item, CFG.pele.porAnimal[tipo] or 1, pos, pl.Name)
	enviar(pl, CFG.itens[item].nome .. " no chão: segure E para pegar")
end

-- crocodilos do mapa: ouvir a entrada oficial de golpe (ReceberGolpe) e a queda (atributo Incapacitado)
local ligados = {}
local function ligarCroc(pastaMod)
	if ligados[pastaMod] then return end
	local ev = pastaMod:FindFirstChild("ReceberGolpe"); local raiz = pastaMod:FindFirstChild("Raiz")
	if not (ev and raiz and raiz.Value) then return end
	ligados[pastaMod] = true
	local function modelo() return raiz.Value and raiz.Value:FindFirstChild("Crocodilo_Primordial") end
	ev.Event:Connect(function(_, _, _, op) local m = modelo(); if m then registrarGolpe(m, op) end end)
	-- caido: corpo no chao (Incapacitado), ainda no lugar; Morto: o corpo sumiu (foi levado ao refugio) -> a pele aparece onde ele estava
	local caido, credito, ultimaPos, esperaReviver = false, nil, nil, false
	local refugio = Vector3.new(-700, -150, -640)                  -- PoderesTeste: MORTE.refugio
	task.spawn(function()
		while pastaMod.Parent do
			local m = modelo()
			local inc = m and m:GetAttribute("Incapacitado") and true or false
			local morto = m and m:GetAttribute("Morto") and true or false
			if esperaReviver and not inc and not morto then esperaReviver = false end   -- renasceu: pode dar pele de novo
			if inc and not caido and not esperaReviver then credito = quemDerrotou(m); caido = true end
			if caido and m and not morto then
				local p = m:GetPivot().Position
				if (p - refugio).Magnitude > 60 then ultimaPos = p end
			end
			if caido and morto then
				if credito and ultimaPos then darPele(credito, "crocodilo", ultimaPos) end
				caido, credito, ultimaPos, esperaReviver = false, nil, nil, true
			elseif caido and not inc and not morto then caido, credito, ultimaPos = false, nil, nil end   -- reviveu sem sumir
			task.wait(0.25)
		end
	end)
end
task.spawn(function()
	local mods = SS:WaitForChild("CrocodiloMapa_Mods", 60); if not mods then log("sem CrocodiloMapa_Mods"); return end
	for _, p in ipairs(mods:GetChildren()) do task.spawn(function() p:WaitForChild("Raiz", 10); ligarCroc(p) end) end
	mods.ChildAdded:Connect(function(p) p:WaitForChild("Raiz", 10); task.wait(0.5); ligarCroc(p) end)
end)

-- ---------- bancada (r2, 16/12: no sentido da bancada do Refugio do Lobo) ----------
-- Um aviso so: "Colocar <pele>" (segurar E). Cada vez coloca UM item: ele voa ate o manequim de madeira em cima da mesa e
-- a peca vai aparecendo em camadas (E1, E2, ...). Com o ultimo item a peca se forma (luz, faiscas e nevoa na cor do conjunto),
-- o material e gasto nessa hora (conferido de novo) e a peca vai para o expositor. Sair da bancada no meio cancela sem gastar nada.
-- A bancada e uma so no mundo: um jogador por vez.
local topo, pesBancada, expo = nil, nil, {}
local sessao = nil                                    -- {pl, arm, peca, item, N, i, forma, camadas, ult}
local MADEIRA, MADEIRA2 = Color3.fromRGB(78, 60, 42), Color3.fromRGB(52, 40, 28)
local function manequim(pai, pe, s, nome)
	local m = Instance.new("Model"); m.Name = nome
	local partes = {
		{"Tronco", Vector3.new(1.94, 1.7, 1.0), Vector3.new(0, 3.44, 0)}, {"Quadril", Vector3.new(1.99, 0.4, 1.0), Vector3.new(0, 2.39, 0)},
		{"Cabeca", Vector3.new(1.16, 1.18, 1.16), Vector3.new(0, 4.87, 0)}, {"BracoE", Vector3.new(1.0, 2.32, 1.0), Vector3.new(-1.47, 3.33, 0)},
		{"BracoD", Vector3.new(1.0, 2.32, 1.0), Vector3.new(1.47, 3.33, 0)}, {"PernaE", Vector3.new(1.0, 2.4, 1.0), Vector3.new(-0.5, 1.2, 0)},
		{"PernaD", Vector3.new(1.0, 2.4, 1.0), Vector3.new(0.5, 1.2, 0)},
	}
	for _, p in ipairs(partes) do parte(m, p[1], p[2] * s, pe * CFrame.new(p[3] * s), MADEIRA, Enum.Material.Wood) end
	parte(m, "Base", Vector3.new(0.25 * s / 0.6, 2.6 * s, 2.6 * s), pe * CFrame.new(0, -0.125 * s / 0.6, 0) * CFrame.Angles(0, 0, math.rad(90)), MADEIRA2, Enum.Material.Wood, "cilindro")
	m.Parent = pai
	return m
end
local function nomeItem(item) return CFG.itens[item].nome end
local function filaDe(item, n) local f = {}; for _ = 1, n do table.insert(f, item) end; return f end
local function proximaPeca(d, so)                      -- primeira peca que falta e que da para pagar (ordem: conjunto, depois capuz/botas/peitoral)
	local falta                                          -- 22/12: so = "<arm>_<peca>" de uma peca avulsa (botao proprio na bancada)
	for _, arm in ipairs(so and {} or {"crocodilo", "basilisco"}) do
		local A = CFG.armaduras[arm]
		for _, peca in ipairs(CFG.ordem) do
			if not d.pecas[arm .. "_" .. peca] then
				local item, n = next(A.pecas[peca])
				if (d.itens[item] or 0) >= n then return arm, peca, item, n, filaDe(item, n) end
				local tem = (d.itens[item] or 0) > 0
				if not falta or (tem and not falta.tem) then falta = {arm = arm, peca = peca, item = item, n = n - (d.itens[item] or 0), tem = tem} end
			end
		end
	end
	for _, e in ipairs(CFG.extras or {}) do                       -- 22/12 pecas avulsas (capacete aquatico), receita com mais de um item
		if not d.pecas[e.arm .. "_" .. e.peca] and (not so or so == e.arm .. "_" .. e.peca) then
			local fila, ok = {}, true
			for _, r in ipairs(e.receita) do
				for _ = 1, r[2] do table.insert(fila, r[1]) end
				if (d.itens[r[1]] or 0) < r[2] then
					ok = false
					if not falta then falta = {arm = e.arm, peca = e.peca, item = r[1], n = r[2] - (d.itens[r[1]] or 0), tem = false} end
				end
			end
			if ok then return e.arm, e.peca, fila[1], #fila, fila end
		end
	end
	return nil, falta
end
local function usado(s, k) local c = 0; for i = 1, k do if s.fila[i] == s.fila[k] then c += 1 end end; return c end   -- quantos deste item ate a k-esima
local function textoBancada(pl)
	local d = dadosDe(pl)
	if sessao and sessao.pl == pl then
		if sessao.formando then return "Formando a peça..." end
		return string.format("Colocar %s (%d/%d)", nomeItem(sessao.fila[sessao.i + 1] or sessao.item), sessao.i + 1, sessao.N)
	end
	local arm, peca, item = proximaPeca(d)
	if arm then return "Colocar " .. nomeItem(item) end
	if not peca then return "Todas as peças prontas" end
	return "Ver o que falta"
end
atualizarAtributos = function(pl)
	local d = dadosDe(pl); local lista = {}
	for k in pairs(d.pecas) do table.insert(lista, k) end
	table.sort(lista)
	pl:SetAttribute("PelesPecas", table.concat(lista, ","))
	pl:SetAttribute("PelesVestida", d.vestida or "")
	pl:SetAttribute("PelesBancada", textoBancada(pl))
	pl:SetAttribute("PelesBancadaDe", sessao and sessao.pl.Name or "")
	pl:SetAttribute("CapaceteAquatico", d.pecas["aquatico_capacete"] == true or nil)   -- 22/12: o crocodilo le (servidor) para o mergulho fundo
end
local function revelar(s, ate)                          -- mostra as camadas da forma ate a etapa 'ate'
	for _, q in ipairs(s.forma:GetDescendants()) do
		if q:IsA("BasePart") and q.Name ~= "Origem" and etapaDe(q) <= ate and q.Transparency > 0.99 then
			Tw:Create(q, TweenInfo.new(0.35), {Transparency = q:GetAttribute("T0") or 0}):Play()
		end
	end
end
local function cancelar(motivo)
	local s = sessao; if not s then return end
	sessao = nil
	if s.forma then s.forma:Destroy() end
	log("bancada: %s cancelou (%s), %s", s.pl.Name, motivo, s.formando and "peca ja entregue" or "nada gasto")
	for _, p in ipairs(Players:GetPlayers()) do if p ~= s.pl then atualizarAtributos(p) end end
	if s.pl.Parent then enviar(s.pl, motivo == "saiu" and not s.formando and "Você saiu da bancada: as peles voltaram para a mochila" or nil); atualizarAtributos(s.pl) end
end
local function voarItem(pl, item, ate)                  -- um rolo de pele sai do jogador e cai no manequim
	local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return end
	local info = CFG.itens[item]
	local r = parte(workspace, "PeleVoando", Vector3.new(1.1, 0.4, 0.4), hrp.CFrame * CFrame.new(0, 1, -1) * CFrame.Angles(0, 0, math.rad(90)), info.cor, Enum.Material.Slate, "cilindro")
	local meio = (r.Position + ate) / 2 + Vector3.new(0, 2.5, 0)
	local t0 = os.clock(); local p0 = r.Position
	while os.clock() - t0 < 0.45 do
		local u = (os.clock() - t0) / 0.45
		local p = p0:Lerp(meio, u):Lerp(meio:Lerp(ate, u), u)
		r.CFrame = CFrame.new(p) * CFrame.Angles(u * 6, 0, math.rad(90)); r.Size = Vector3.new(1.1, 0.4, 0.4) * (1 - u * 0.7)
		task.wait()
	end
	r:Destroy()
end
local function formar(s)
	local d = dadosDe(s.pl)
	local conta = {}; for _, it in ipairs(s.fila) do conta[it] = (conta[it] or 0) + 1 end   -- 22/12: receita pode ter mais de um item
	for it, n in pairs(conta) do if (d.itens[it] or 0) < n then cancelar("material mudou"); return end end   -- confere de novo e so entao gasta
	for it, n in pairs(conta) do d.itens[it] -= n end
	d.pecas[s.arm .. "_" .. s.peca] = true; J.mudou(s.pl.UserId)   -- 20/12: gasta e entrega juntos; sair no meio da animacao nao perde a peca
	local cor = TEMA[s.arm].brilho
	local centro = s.forma:GetPivot().Position + Vector3.new(0, 2.0, 0)
	efeitoForma(centro, cor, 2.2)
	revelar(s, 99)
	local neons = {}
	for _, q in ipairs(s.forma:GetDescendants()) do if q:IsA("BasePart") and q.Material == Enum.Material.Neon then table.insert(neons, q) end end
	for k = 1, 3 do                                      -- o brilho pulsa enquanto fecha
		for _, q in ipairs(neons) do Tw:Create(q, TweenInfo.new(0.25), {Color = cor:Lerp(Color3.new(1, 1, 1), 0.6)}):Play() end
		task.wait(0.3)
		for _, q in ipairs(neons) do Tw:Create(q, TweenInfo.new(0.3), {Color = cor}):Play() end
		task.wait(0.35)
	end
	local A = CFG.armaduras[s.arm]; local ex = EXTRA[s.arm .. "_" .. s.peca]
	local comp = A ~= nil; if A then for _, peca in ipairs(CFG.ordem) do if not d.pecas[s.arm .. "_" .. peca] then comp = false end end end
	log("%s formou %s de %s (itens: %s)", s.pl.Name, s.peca, s.arm, game:GetService("HttpService"):JSONEncode(d.itens))
	-- a peca sobe e vai para o expositor (some aqui, aparece la)
	local alvo = expo[s.arm] and expo[s.arm].pe
	local cf0 = s.forma:GetPivot()
	if alvo then
		local t0 = os.clock()
		while os.clock() - t0 < 0.9 and s.forma.Parent do
			local u = (os.clock() - t0) / 0.9
			s.forma:PivotTo(cf0:Lerp(alvo, u) + Vector3.new(0, math.sin(u * math.pi) * 3, 0)); s.forma:ScaleTo(0.6 + 0.4 * u); task.wait()
		end
	end
	s.forma:Destroy(); if sessao == s then sessao = nil end
	if ex then enviar(s.pl, ex.pronto or (ex.nome .. " pronto"))
	else enviar(s.pl, CFG.nomePeca[s.peca] .. " de " .. A.nome .. (s.peca == "botas" and " prontas" or " pronto") .. (comp and " — armadura completa!" or "") .. " Vista no expositor") end
	if s.pl.Character then efeitoForma((alvo or cf0).Position + Vector3.new(0, 3, 0), cor, 1.2) end
	atualizarAtributos(s.pl)
	if d.vestida == s.arm then vestir(s.pl) end           -- ja usava este conjunto: a peca nova entra no corpo
	for _, p in ipairs(Players:GetPlayers()) do if p ~= s.pl then atualizarAtributos(p) end end
end
local function colocar(pl, so)
	local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not topo or (hrp.Position - topo.Position).Magnitude > CFG.bancada.dist + 2 then return "longe" end
	if sessao and sessao.pl ~= pl then
		if sessao.pl.Parent and os.clock() - sessao.ult < 40 then enviar(pl, "A bancada está em uso por " .. sessao.pl.Name); return "ocupada" end
		cancelar("abandonou")
	end
	local d = dadosDe(pl)
	if sessao and sessao.formando then return "formando" end
	if not sessao then
		if so and d.pecas[so] then enviar(pl, "Você já tem o " .. nomeDe(EXTRA[so].arm, EXTRA[so].peca)); return "ja tem" end
		local arm, peca, item, n, fila = proximaPeca(d, so)
		if not arm then
			local falta = peca
			if falta then enviar(pl, string.format("%s: faltam %d %s", nomeDe(falta.arm, falta.peca), falta.n, nomeItem(falta.item)))
			else enviar(pl, "Você já fez todas as peças") end
			return "falta"
		end
		local mo = molde(arm, peca); if not mo then enviar(pl, "Molde da peça não encontrado"); return "sem molde" end
		local forma = mo:Clone(); forma.Name = "FormaNaBancada"
		local G = 1
		for _, q in ipairs(forma:GetDescendants()) do
			if q:IsA("BasePart") then
				q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false
				if q.Name ~= "Origem" then q:SetAttribute("T0", q.Transparency); q.Transparency = 1; G = math.max(G, etapaDe(q)) end
			end
		end
		forma:ScaleTo(0.6); forma:PivotTo(pesBancada); forma.Parent = workspace
		sessao = {pl = pl, arm = arm, peca = peca, item = item, N = n, fila = fila, i = 0, forma = forma, G = G, ult = os.clock()}
		log("bancada: %s comecou %s de %s (%d %s, %d camadas)", pl.Name, peca, arm, n, item, G)
		for _, p in ipairs(Players:GetPlayers()) do if p ~= pl then atualizarAtributos(p) end end
	end
	local s = sessao
	s.item = s.fila[s.i + 1]                                      -- 22/12: o item desta vez (receita com mais de um item)
	if (d.itens[s.item] or 0) < usado(s, s.i + 1) then cancelar("material mudou"); return "mudou" end
	s.i += 1; s.ult = os.clock()
	voarItem(pl, s.item, pesBancada.Position + Vector3.new(0, 2.0, 0))
	if sessao ~= s then return "cancelado" end
	if s.i < s.N then
		revelar(s, math.ceil(s.i * (s.G - 1) / s.N))
		enviar(pl, string.format("%s: %d/%d", nomeDe(s.arm, s.peca), s.i, s.N))
		atualizarAtributos(pl)
		return "colocou"
	end
	revelar(s, s.G - 1); task.wait(0.4)
	s.formando = true; atualizarAtributos(pl)
	formar(s)
	return s.peca
end

local function construirBancada()
	local b = CFG.bancada; local mk
	for _, d in ipairs(workspace:GetDescendants()) do if d.Name == b.marcador and d:IsA("BasePart") then mk = d; break end end
	if topo or not (mk or b.pos) then return end
	local base
	if mk then
		mk.Transparency = 1; mk.CanCollide = false; mk.CanQuery = false; mk.CanTouch = false; mk.Anchored = true
		local f = mk.CFrame.LookVector * Vector3.new(1, 0, 1); f = f.Magnitude > 0.05 and f.Unit or Vector3.new(0, 0, -1)
		local p = Vector3.new(mk.Position.X, chaoEm(mk.Position.X, mk.Position.Z, mk.Position.Y), mk.Position.Z); base = CFrame.lookAt(p, p + f)
	else local y = chaoEm(b.pos.X, b.pos.Z); base = CFrame.lookAt(Vector3.new(b.pos.X, y, b.pos.Z), Vector3.new(b.olhar.X, y, b.olhar.Z)) end
	local y = base.Position.Y
	local m = Instance.new("Model"); m.Name = "Bancada_Peles"
	topo = parte(m, "Tampo", Vector3.new(7, 0.5, 3.4), base * CFrame.new(0, 3.1, 0), MADEIRA, Enum.Material.WoodPlanks)
	for _, x in ipairs({-3.1, 3.1}) do for _, z in ipairs({-1.4, 1.4}) do parte(m, "Perna", Vector3.new(0.5, 2.9, 0.5), base * CFrame.new(x, 1.45, z), MADEIRA2, Enum.Material.Wood) end end
	parte(m, "Prateleira", Vector3.new(6.4, 0.3, 2.8), base * CFrame.new(0, 0.9, 0), MADEIRA2, Enum.Material.WoodPlanks)
	parte(m, "Faca", Vector3.new(1.2, 0.08, 0.22), base * CFrame.new(-2.5, 3.4, 1.1) * CFrame.Angles(0, math.rad(20), 0), Color3.fromRGB(120, 116, 108), Enum.Material.CorrodedMetal)
	parte(m, "Couro", Vector3.new(2.2, 0.9, 0.9), base * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(40, 44, 32), Enum.Material.Leather, "cilindro")
	for k = 0, 5 do parte(m, "Musgo", Vector3.new(0.08, 0.5 + (k % 3) * 0.15, 0.08), base * CFrame.new(-3.2 + k * 1.28, 2.6, -1.72), Color3.fromRGB(56, 80, 30), Enum.Material.Grass) end
	local lan = parte(m, "Lanterna", Vector3.new(0.4, 0.55, 0.4), base * CFrame.new(3.0, 3.65, 1.2), Color3.fromRGB(60, 46, 32), Enum.Material.CorrodedMetal)
	local vidro = parte(m, "LanternaLuz", Vector3.new(0.26, 0.34, 0.26), lan.CFrame, Color3.fromRGB(80, 230, 170), Enum.Material.Neon); vidro.CastShadow = false
	local pl0 = Instance.new("PointLight"); pl0.Color = vidro.Color; pl0.Range = 10; pl0.Brightness = 0.8; pl0.Parent = vidro
	for _, p in ipairs(m:GetChildren()) do if p.Name ~= "Musgo" and p.Name ~= "LanternaLuz" then p.CanCollide = true; p.CanQuery = true end end
	m.PrimaryPart = topo; m.Parent = workspace
	-- manequim de madeira (escala 0,6) em cima da mesa: a peca se forma nele
	pesBancada = topo.CFrame * CFrame.new(0, 0.25 + 0.25, 0)
	manequim(m, pesBancada, 0.6, "ManequimBancada")
	local a = Instance.new("Attachment"); a.Name = "Aviso"; a.Position = Vector3.new(0, 1.5, 0); a.Parent = topo
	local pp = Instance.new("ProximityPrompt"); pp.Name = "ColocarPele"; pp.ActionText = "Colocar pele"; pp.ObjectText = "Bancada do Pântano"
	pp.HoldDuration = CFG.bancada.segurar; pp.MaxActivationDistance = CFG.bancada.dist - 1; pp.RequiresLineOfSight = false
	pp.KeyboardKeyCode = Enum.KeyCode.E; pp.Parent = a
	pp.Triggered:Connect(function(pl) local ok, e = pcall(colocar, pl); if not ok then log("colocar: %s", tostring(e)); if sessao and sessao.pl == pl then cancelar("erro") end end end)
	for nome, e in pairs(EXTRA) do                              -- 22/12 lote "Mergulho fundo": botao proprio para a peca avulsa (escolhe o capacete)
		local a2 = Instance.new("Attachment"); a2.Name = "Aviso_" .. nome; a2.Position = Vector3.new(2.6, 1.5, 0); a2.Parent = topo
		local p2 = Instance.new("ProximityPrompt"); p2.Name = "Fazer_" .. nome; p2.ActionText = "Fazer " .. e.nome; p2.ObjectText = "Bancada do Pântano"
		p2.HoldDuration = CFG.bancada.segurar; p2.MaxActivationDistance = CFG.bancada.dist - 1; p2.RequiresLineOfSight = false
		p2.KeyboardKeyCode = Enum.KeyCode.F; p2.UIOffset = Vector2.new(0, 72); p2.Parent = a2   -- separado do aviso da bancada
		p2.Triggered:Connect(function(pl)
			local alvo = (sessao and sessao.pl == pl) and nil or nome       -- ja comecou: continua a mesma peca
			local ok, er = pcall(colocar, pl, alvo); if not ok then log("colocar: %s", tostring(er)); if sessao and sessao.pl == pl then cancelar("erro") end end
		end)
	end
	-- expositor: dois manequins em tamanho real ao lado da bancada; cada jogador ve as SUAS pecas neles (o cliente monta)
	for i, arm in ipairs({"crocodilo", "basilisco"}) do
		local x = i == 1 and -10 or 10                          -- longe o bastante para o aviso da bancada e o do manequim nao disputarem
		local yy = chaoEm((base * CFrame.new(x, 0, 0)).X, (base * CFrame.new(x, 0, 0)).Z, y + 6)
		local pe = CFrame.new((base * CFrame.new(x, 0, 0)).X, yy + 0.25, (base * CFrame.new(x, 0, 0)).Z) * (base - base.Position)
		local mq = manequim(m, pe, 1, "Expositor_" .. arm)
		mq:SetAttribute("Armadura", arm); mq:SetAttribute("Pes", pe)
		local placa = parte(mq, "Placa", Vector3.new(1.6, 0.5, 0.12), pe * CFrame.new(0, 0.3, -1.4) * CFrame.Angles(math.rad(-20), 0, 0), MADEIRA2, Enum.Material.Wood)
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.CanvasSize = Vector2.new(320, 100); sg.Parent = placa
		local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.Text = CFG.armaduras[arm].nome
		tl.TextColor3 = TEMA[arm].brilho:Lerp(Color3.new(1, 1, 1), 0.4); tl.Font = Enum.Font.Fantasy; tl.TextScaled = true; tl.Parent = sg
		local ap = Instance.new("ProximityPrompt"); ap.Name = "Vestir"; ap.ActionText = "Vestir"; ap.ObjectText = "Armadura de " .. CFG.armaduras[arm].nome
		ap.HoldDuration = 0.5; ap.MaxActivationDistance = 8; ap.RequiresLineOfSight = false; ap.KeyboardKeyCode = Enum.KeyCode.E; ap.Enabled = false
		ap.Parent = mq.Tronco
		ap.Triggered:Connect(function(pl)
			local hrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if not hrp or (hrp.Position - mq.Tronco.Position).Magnitude > 10 then return end
			local d = dadosDe(pl)
			local tem = false; for _, peca in ipairs(CFG.ordem) do if d.pecas[arm .. "_" .. peca] then tem = true end end
			if not tem then enviar(pl, "Faça uma peça na bancada primeiro"); return end
			if d.vestida == arm then d.vestida = false; vestir(pl); enviar(pl, "Tirou a armadura de " .. CFG.armaduras[arm].nome)
			else d.vestida = arm; vestir(pl); enviar(pl, "Vestiu a armadura de " .. CFG.armaduras[arm].nome) end
			J.mudou(pl.UserId); atualizarAtributos(pl)
		end)
		expo[arm] = {pe = pe, modelo = mq}
	end
	-- quem comecou e saiu de perto (ou parou por muito tempo) perde a vez; nada e gasto
	task.spawn(function()
		while true do
			task.wait(0.5)
			local s = sessao
			if s and not s.formando then
				local hrp = s.pl.Parent and s.pl.Character and s.pl.Character:FindFirstChild("HumanoidRootPart")
				if not hrp or (hrp.Position - topo.Position).Magnitude > CFG.bancada.dist + 8 then cancelar("saiu")
				elseif os.clock() - s.ult > 60 then cancelar("parado") end
			end
		end
	end)
end

-- ---------- Basilisco de teste (boneco provisorio de partes) ----------
local function construirBasilisco()
	local B = CFG.basilisco; local y = chaoEm(B.pos.X, B.pos.Z)
	local base = CFrame.lookAt(Vector3.new(B.pos.X, y, B.pos.Z), Vector3.new(B.olhar.X, y, B.olhar.Z))
	local m = Instance.new("Model"); m.Name = "Basilisco_Teste"
	local verde, escuro, barriga, crista = Color3.fromRGB(52, 84, 50), Color3.fromRGB(34, 54, 34), Color3.fromRGB(120, 124, 82), Color3.fromRGB(110, 58, 110)
	local raiz = parte(m, "Raiz", Vector3.new(1, 1, 1), base * CFrame.new(0, 4.2, 0), verde); raiz.Transparency = 1
	parte(m, "Corpo", Vector3.new(5.2, 3.6, 11), base * CFrame.new(0, 4.6, 0), verde, Enum.Material.Slate)
	parte(m, "Barriga", Vector3.new(4.4, 0.6, 9.4), base * CFrame.new(0, 2.85, 0), barriga, Enum.Material.Slate)
	parte(m, "Pescoco", Vector3.new(3.4, 2.8, 3.6), base * CFrame.new(0, 5.6, -6.6) * CFrame.Angles(math.rad(12), 0, 0), verde, Enum.Material.Slate)
	local cab = parte(m, "Cabeca", Vector3.new(3.2, 2.0, 4.4), base * CFrame.new(0, 6.0, -9.6), verde, Enum.Material.Slate)
	parte(m, "Mandibula", Vector3.new(2.8, 0.7, 3.8), base * CFrame.new(0, 4.75, -9.9), escuro, Enum.Material.Slate)
	for _, x in ipairs({-0.9, 0.9}) do
		parte(m, "Olho", Vector3.new(0.5, 0.5, 0.5), base * CFrame.new(x * 1.5, 6.55, -10.6), Color3.fromRGB(240, 210, 60), Enum.Material.Neon, "bola")
		parte(m, "Arcada", Vector3.new(0.9, 0.35, 0.8), base * CFrame.new(x * 1.45, 7.0, -10.45), escuro, Enum.Material.Slate)
	end
	for _, s in ipairs({{-1, -1}, {1, -1}, {-1, 1}, {1, 1}}) do      -- pernas abertas (lagarto)
		local z = s[2] < 0 and -3.6 or 3.2
		parte(m, "Coxa", Vector3.new(2.4, 1.3, 1.4), base * CFrame.new(s[1] * 3.4, 3.9, z) * CFrame.Angles(0, 0, math.rad(s[1] * -20)), verde, Enum.Material.Slate)
		parte(m, "Canela", Vector3.new(1.1, 2.8, 1.1), base * CFrame.new(s[1] * 4.5, 1.6, z), verde, Enum.Material.Slate)
		parte(m, "Pe", Vector3.new(1.6, 0.4, 2.0), base * CFrame.new(s[1] * 4.6, 0.2, z - 0.4), escuro, Enum.Material.Slate)
	end
	local zc, tam = 5.4, 3.6
	for i = 1, 6 do                                                -- cauda longa
		parte(m, "Cauda", Vector3.new(tam, tam * 0.75, 3.2), base * CFrame.new(0, 4.3 - i * 0.42, zc + 1.6), verde, Enum.Material.Slate)
		zc += 2.9; tam *= 0.8
	end
	for i = 0, 11 do                                               -- crista em lamina do pescoco a cauda
		local z = -7.5 + i * 2.0; local h = (i < 7) and 1.4 or (1.4 - (i - 6) * 0.2)
		local alt = 6.5 - math.max(0, i - 5) * 0.4
		parte(m, "Crista", Vector3.new(0.25, h, 1.6), base * CFrame.new(0, alt + h / 2, z), crista, Enum.Material.Slate, "cunha")
	end
	for _, p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.CanQuery = true; p.CanCollide = p.Name ~= "Raiz" end end
	m.PrimaryPart = raiz
	m:SetAttribute("VidaTeste", B.vida); m:SetAttribute("VidaMax", B.vida)
	local ev = Instance.new("BindableEvent"); ev.Name = "ReceberGolpe"; ev.Parent = m
	CS:AddTag(m, "AlvoEspadaTeste"); CS:AddTag(m, "BarraVidaAlvo")
	m.Parent = workspace
	local pose0 = m:GetPivot(); local raiva, ultMordida = nil, 0
	ev.Event:Connect(function(dano, _, _, op)
		if m:GetAttribute("Incapacitado") then return end
		registrarGolpe(m, op)
		local v = math.max(0, (m:GetAttribute("VidaTeste") or B.vida) - (tonumber(dano) or 0)); m:SetAttribute("VidaTeste", v)
		if type(op) == "table" and op.agressor then raiva = {alvo = op.agressor, ate = os.clock() + B.raivaSeg} end
		cab.Color = Color3.fromRGB(150, 70, 60); task.delay(0.15, function() cab.Color = verde end)   -- acerto visivel
		log("Basilisco_Teste levou %s (vida %d)", tostring(dano), v)
		if v <= 0 then
			m:SetAttribute("Incapacitado", true)
			local credito = quemDerrotou(m); local posPele = m:GetPivot().Position + m:GetPivot().LookVector * -2
			local cf = m:GetPivot()
			for i = 1, 15 do m:PivotTo(cf * CFrame.new(0, -i * 0.12, 0) * CFrame.Angles(0, 0, math.rad(i * 6))); task.wait(0.03) end   -- tomba de lado
			task.delay(6, function() for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Name ~= "Raiz" then Tw:Create(p, TweenInfo.new(2), {Transparency = 1}):Play() end end end)
			task.delay(8, function() darPele(credito, "basilisco", posPele) end)   -- a pele aparece quando o corpo termina de sumir
			task.delay(B.voltaSeg, function()
				m:PivotTo(pose0); m:SetAttribute("VidaTeste", B.vida); m:SetAttribute("Incapacitado", nil); raiva = nil
				for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p.Name ~= "Raiz" then p.Transparency = 0 end end
				log("Basilisco_Teste voltou")
			end)
		end
	end)
	task.spawn(function()                                          -- revida: vira para quem bateu e morde de perto
		while m.Parent do
			task.wait(0.2)
			if raiva and not m:GetAttribute("Incapacitado") and os.clock() < raiva.ate and raiva.alvo.Parent then
				local hrp = raiva.alvo:FindFirstChild("HumanoidRootPart"); local hum = raiva.alvo:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 then
					local p = m:GetPivot(); local alvo = Vector3.new(hrp.Position.X, p.Y, hrp.Position.Z)
					m:PivotTo(p:Lerp(CFrame.lookAt(p.Position, alvo), 0.35))
					if (cab.Position - hrp.Position).Magnitude < B.alcanceMordida and os.clock() - ultMordida > B.mordidaIntervalo then
						ultMordida = os.clock()
						local c0 = m:GetPivot()
						m:PivotTo(c0 * CFrame.new(0, 0, -1.2)); task.wait(0.12); m:PivotTo(c0)
						hum:TakeDamage(B.mordida); log("Basilisco_Teste mordeu %s", raiva.alvo.Name)
					end
				end
			end
		end
	end)
	return m
end

-- ---------- jogadores ----------
local function entrou(pl)
	pl.CharacterAdded:Connect(function() task.wait(0.5); vestir(pl); enviar(pl) end)
	pl.CharacterAppearanceLoaded:Connect(function() vestir(pl) end)   -- chapeu/cabelo chegam depois: esconder sob o capuz
	pl:GetAttributeChangedSignal("LanternaAcesa"):Connect(function() lanternas(pl) end)   -- 22/12: botao da lanterna
	pl:GetAttributeChangedSignal("NoFundo"):Connect(function() vestir(pl) end)   -- 22/12: capacete aquatico so no fundo
	local t = os.clock(); while not J.dados(pl.UserId) and pl.Parent and os.clock() - t < 30 do task.wait(0.2) end
	if not pl.Parent then return end
	if pl.Character then vestir(pl) end
	task.delay(1, function() if pl.Parent then enviar(pl) end end)
end
for _, pl in ipairs(Players:GetPlayers()) do task.spawn(entrou, pl) end
Players.PlayerAdded:Connect(entrou)
Players.PlayerRemoving:Connect(function(pl) if sessao and sessao.pl == pl then cancelar("saiu do jogo") end end)

prepararMoldes()
construirBancada()
if not topo and CFG.bancada.marcador then                        -- mapa montado depois: a bancada nasce quando o marcador chegar
	workspace.DescendantAdded:Connect(function(d) if d.Name == CFG.bancada.marcador then task.defer(construirBancada) end end)
end
if CFG.basilisco.ligado then construirBasilisco() end
-- teste (so servidor, ServerStorage): ("dar", nome, item, n) da itens sem matar; ("vestirTeste", nome, arm); ("dados", nome) devolve os dados
local teste = Instance.new("BindableFunction"); teste.Name = "PelesArmaduras_Teste"; teste.Parent = SS
teste.OnInvoke = function(acao, nome, item, n)
	local pl = Players:FindFirstChild(nome); if not pl then return nil end
	local d = dadosDe(pl)
	if acao == "dar" then d.itens[item] = (d.itens[item] or 0) + n; J.mudou(pl.UserId); enviar(pl, "+" .. n .. " " .. CFG.itens[item].nome .. " (teste)") end
	-- ("vestirTeste", nome, arm): da o conjunto pronto e veste, para conferir a aparencia (so pelo ServerStorage, nunca pelo cliente)
	if acao == "vestirTeste" and CFG.armaduras[item] then
		for _, peca in ipairs(CFG.ordem) do d.pecas[item .. "_" .. peca] = true end
		d.vestida = item; J.mudou(pl.UserId); vestir(pl); enviar(pl, "")
	end
	if acao == "tirarTeste" and type(item) == "string" then d.pecas[item] = nil; J.mudou(pl.UserId); atualizarAtributos(pl); vestir(pl) end   -- 22/12: refazer a peca no teste
	return game:GetService("HttpService"):JSONEncode(d)
end
-- 25/12/2026: ao vestir a armadura de um conjunto (Armas_Servidor), a armadura de pele sai do corpo (as pecas continuam do jogador). RETORNO: apagar o bloco.
do local bf = Instance.new("BindableFunction"); bf.Name = "PelesArmaduras_Tirar"; bf.OnInvoke = function(pl) local d = dadosDe(pl); if d.vestida then d.vestida = false; J.mudou(pl.UserId); vestir(pl); atualizarAtributos(pl) end; return true end; bf.Parent = game:GetService("ServerStorage") end
log("pronto: bancada %s, Basilisco_Teste %s", topo and "no mapa" or "sem marcador", tostring(CFG.basilisco.ligado == true))
