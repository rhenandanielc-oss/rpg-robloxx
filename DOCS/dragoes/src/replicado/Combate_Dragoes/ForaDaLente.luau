--!strict
-- ForaDaLente (26/12): quando a camera de quem joga fica DENTRO do jato de um sopro, a tela inteira virava uma cor so e a pessoa nao via nada.
-- As particulas e feixes do jato ficam quase transparentes so nesta tela, aos poucos, enquanto a camera estiver no caminho; de fora nada muda.
-- anc = ancora do jato (o jato sai para a frente dela); alc = alcance do sopro em studs.
local SOME = 0.8                                                      -- transparencia extra com a camera bem no meio do jato
return function(anc: Attachment, alc: number?)
	local cam = workspace.CurrentCamera; if not cam then return end
	local cf = anc.WorldCFrame; local v = cam.CFrame.Position - cf.Position; local a = alc or 100
	local ao = math.clamp(v:Dot(cf.LookVector), 0, a); local fora = (v - cf.LookVector * ao).Magnitude
	local raio = 6 + ao * 0.14                                            -- o jato abre com a distancia
	local quer = SOME * math.clamp(1 - (fora - raio) / 9, 0, 1)
	local k = anc:GetAttribute("Lente"); local atual = type(k) == "number" and k or 0
	local novo = math.abs(quer - atual) < 0.01 and quer or atual + (quer - atual) * 0.3
	if novo == atual then return end
	anc:SetAttribute("Lente", novo)
	for _, e in anc:GetChildren() do if e:IsA("ParticleEmitter") or e:IsA("Beam") then e.LocalTransparencyModifier = novo end end
end
