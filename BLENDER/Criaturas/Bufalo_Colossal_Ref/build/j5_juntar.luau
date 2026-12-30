-- junta os movimentos num pacote so (.rbxm). lune run build/j5_juntar.luau (na pasta Bufalo_Colossal_Ref)
local fs, roblox, serde = require("@lune/fs"), require("@lune/roblox"), require("@lune/serde")
local C = serde.decode("json", fs.readFile("export/clipes/duracoes.json"))
local FORA = { Corrida = true, Investida = true, ImpactoInvestida = true, Arrancada = true, Frenagem = true, CorridaParaTrote = true, TroteParaCorrida = true, CocarChifres = false }
local P = roblox.Instance.new("Folder"); P.Name = "Bufalo_Movimentos"; local n = 0; local nomes = {}
for k in C do if not FORA[k] then table.insert(nomes, k) end end; table.sort(nomes)
for _, k in nomes do local x = roblox.deserializeModel(fs.readFile("export/clipes/Bufalo_" .. k .. ".rbxmx"))[1]; x.Name = k; x.Parent = P; n += 1 end
local b = roblox.serializeModel({ P }); fs.writeFile("export/envio/Bufalo_Movimentos.rbxm", b); print(n, "movimentos", math.floor(#b / 1e4) / 100, "MB")
