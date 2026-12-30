-- Servidor, Play: bancas, selvagens, ninho, missoes e erros (so le)
local o = {}; local function p(...) table.insert(o, string.format(...)) end
for _, n in ipairs({"BancaSkinsCrocodilo", "BancadaPelesPantano"}) do local m = workspace:FindFirstChild(n, true); p("%s: %s", n, m and m:GetFullName() .. " " .. tostring(m.Position) or "NAO ACHEI") end
for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("ProximityPrompt") and (d:GetFullName():find("Croc") or d:GetFullName():find("Peles") or d:GetFullName():find("Banca")) then p("acao: %s (%s)", d:GetFullName(), d.ActionText) end end
local F = workspace:FindFirstChild("Fauna_CrocodiloPrimordial"); p("selvagens: %d", F and #F:GetChildren() or 0)
local e = {}; for _, m in ipairs(game:GetService("LogService"):GetLogHistory()) do if m.messageType == Enum.MessageType.MessageError then e[m.message:sub(1, 200)] = true end end
for k in pairs(e) do p("ERRO %s", k) end
return table.concat(o, "\n")
