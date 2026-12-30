-- Pecas (26/12): ovo de dragao e ninho natural de pedras e galhos. Usado pelos ninhos do mapa e pelo ninho do Refugio.
local CS = game:GetService("CollectionService"); local C = require(script.Parent.Config); local rng = Random.new()
local P = { pacote = nil }
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { workspace.Terrain }
local function chao(p, sobe) local r = workspace:Raycast(p + Vector3.new(0, sobe or 14, 0), Vector3.new(0, -60, 0), rp); return r and r.Position end
function P.ovo(forma, cf, alt, nome)
	local O = C.formas[forma].ovo; alt *= O.escala or 1; local base = P.pacote:FindFirstChild("OvoDragao")
	local p = base and base:Clone() or Instance.new("Part"); if not base then p.Shape = Enum.PartType.Ball end
	p.Name = nome; p.Size = Vector3.new(0.74, 1, 0.74) * alt; p.Color = O.cor; p.Material = O.mat; p.Anchored = true; p.CanCollide = true; p.CanQuery = false; p.CFrame = cf * CFrame.new(0, alt * 0.44, 0)
	if nome == "Ovo" then
		local l = Instance.new("PointLight"); l.Color = O.luz; l.Range = 14; l.Brightness = 1.1; l.Shadows = false; l.Parent = p
		local e = Instance.new("ParticleEmitter"); e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(O.luz); e.LightEmission = 1; e.Rate = 5; e.Lifetime = NumberRange.new(1.4, 2.4); e.Speed = NumberRange.new(0.6, 1.4)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.22), NumberSequenceKeypoint.new(1, 0) }); e.SpreadAngle = Vector2.new(180, 180); e.Parent = p; CS:AddTag(p, "OvoDragao")
	end
	return p
end
-- ninho natural onde o lugar ainda nao tem um: pedras do bioma em roda e galhos/ossos por cima
local TEMA = {
	Refugio = { var = "Pedra_Musgo", pedra = Color3.fromRGB(150, 146, 134), galhos = { Color3.fromRGB(96, 74, 54), Color3.fromRGB(122, 98, 72), Color3.fromRGB(78, 60, 46) }, palha = Color3.fromRGB(176, 150, 96) },
	Glacial = { var = "Pedra_Gelida", mat = Enum.Material.Slate, pedra = Color3.fromRGB(214, 222, 234), galhos = { Color3.fromRGB(96, 84, 74), Color3.fromRGB(120, 108, 98), Color3.fromRGB(206, 198, 178) }, palha = Color3.fromRGB(170, 176, 176) },
	Outro = { var = "Pedra_Sombria", mat = Enum.Material.Slate, pedra = Color3.fromRGB(176, 164, 180), galhos = { Color3.fromRGB(52, 42, 38), Color3.fromRGB(70, 56, 48), Color3.fromRGB(206, 198, 178) }, palha = Color3.fromRGB(84, 72, 62) },
}
function P.ninhoNatural(forma, centro, pai)
	local t = TEMA[forma] or TEMA.Outro; local m = Instance.new("Model"); m.Name = "Ninho_Natural"; local pd = P.pacote and P.pacote:FindFirstChild("PedrasNinho"); local moldes = pd and pd:GetChildren() or {}
	for i = 1, 23 do                                                      -- roda de pedras, um terco enterrada, uma encostada na outra
		local a = i / 23 * math.pi * 2 + rng:NextNumber(-0.06, 0.06); local r = 14.6 + rng:NextNumber(-0.5, 0.8); local q = centro + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r); local g = chao(q) or q; local s = rng:NextNumber(3.6, 5.6)
		local base = #moldes > 0 and moldes[rng:NextInteger(1, #moldes)]; local p = base and base:Clone() or Instance.new("Part"); p.Name = "Pedra"; p.Anchored = true; p.CanCollide = true; p.CastShadow = true
		if base then p.Size = base.Size * (s * 1.25 / math.max(base.Size.X, base.Size.Z)); p.Material = t.mat or Enum.Material.Rock; p.MaterialVariant = t.var else p.Size = Vector3.new(s * 1.2, s * 0.9, s); p.Material = Enum.Material.Slate end
		p.Color = t.pedra:Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.2)); p.CFrame = CFrame.new(g + Vector3.new(0, p.Size.Y * 0.17, 0)) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), -a + rng:NextNumber(-0.6, 0.6), rng:NextNumber(-0.2, 0.2)); p.Parent = m
	end
	require(game:GetService("ServerScriptService"):WaitForChild("Refugio_Biomas"):WaitForChild("Ninhos")).selvagem(m, centro, forma == "Glacial" and "Glacial" or forma == "Sombrio" and "Sombrio" or "Montanhas", 1.2, "palha")      -- 26/12: coroa trancada, com o meio livre para os ovos
	m.Parent = pai; return m
end
function P.alturaPe(m) local q = m:GetAttribute("PisoRaiz"); if q then return q * (m:GetAttribute("Escala") or 1) end; local y = math.huge; for _, b in ipairs(m:GetDescendants()) do if b:IsA("Bone") and b.Name:find("toes_tip") then y = math.min(y, b.WorldPosition.Y) end end; return m:GetPivot().Position.Y - y end
return P
