-- Parte 2: o que esta em cima (posicao, chao antes, altura livre)
local R=_G.RIOS local V3=Vector3.new local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true R.rp=rp
function R.chao(x,z) local h=workspace:Raycast(V3(x,300,z),V3(0,-500,0),rp) return h and h.Position.Y,h and h.Normal end
R.itens={} local P=workspace.Pantano_Nebuloso local cont={} local function add(m,tipo) local c,s if m:IsA("Model") then c,s=m:GetBoundingBox() elseif m:IsA("BasePart") then c,s=m.CFrame,m.Size else return end local cap=R.cap(c.X,c.Z) if not cap then return end local g=R.chao(c.X,c.Z) table.insert(R.itens,{m=m,t=tipo,p=c.Position,s=s,g0=g,cf=m:GetPivot(),pai=m.Parent}) cont[tipo]=(cont[tipo] or 0)+1 end
for _,f in P.Vegetacao_Arvores:GetChildren() do for _,m in f:GetChildren() do add(m,"arvore") end end task.wait()
for i,f in P.Vegetacao_Solo:GetChildren() do for _,m in f:GetChildren() do add(m,"solo") end if i%40==0 then task.wait() end end
for _,m in workspace.Agua_Fundo.Pantano:GetChildren() do add(m,"fundo") end
for _,m in P.Habitats.Basilisco:GetChildren() do if m.Name=="Descanso" or m.Name=="Emboscada_Lama" then add(m,"marca") end end for _,m in P.Habitats.Camas_Basilisco:GetChildren() do add(m,"cama") end for _,m in P.Habitats.Crocodilo_Primordial.Descanso_Margem:GetChildren() do add(m,"marca") end
local baixa,agua0=0,0 local nm={} for _,i in R.itens do if i.g0 and R.cap(i.p.X,i.p.Z)<i.g0-0.3 then baixa+=1 nm[i.t]=(nm[i.t] or 0)+1 if i.g0<7 then agua0+=1 end end end
local s="" for k,v in cont do s..=k.."="..v.."("..(nm[k] or 0)..") " end return s.." mexem "..baixa.." ja na agua "..agua0
