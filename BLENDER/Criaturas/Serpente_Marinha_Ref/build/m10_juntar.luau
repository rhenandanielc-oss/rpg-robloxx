-- junta o segundo lote de mar num pacote so. lune run build/m10_juntar.luau (na pasta Serpente_Marinha_Ref)
local fs, roblox, serde = require("@lune/fs"), require("@lune/roblox"), require("@lune/serde")
local C = serde.decode("json", fs.readFile("export/clipes_mar2/duracoes.json")); local SAI = "../Envio_2712/Serpente/envio/Serpente_Mar2.rbxm"
local P = roblox.Instance.new("Folder"); P.Name = "Serpente_Mar2"; local n = 0; local nomes = {}
for k in C do table.insert(nomes, k) end; table.sort(nomes)
for _, k in nomes do local x = roblox.deserializeModel(fs.readFile("export/clipes_mar2/Serpente_" .. k .. ".rbxmx"))[1]; x.Name = k; x.Parent = P; n += 1 end
local b = roblox.serializeModel({ P }); fs.writeFile(SAI, b); print(n, "movimentos", math.floor(#b / 1e4) / 100, "MB")
local V = roblox.deserializeModel(fs.readFile(SAI))[1]; for _, a in V:GetChildren() do local k = a:GetChildren(); print(a.Name, a.ClassName, a.Loop, a.Priority, #k, k[1]:GetChildren()[1].Name, k[1]:GetChildren()[1]:GetChildren()[1].Name, k[#k].Time) end
