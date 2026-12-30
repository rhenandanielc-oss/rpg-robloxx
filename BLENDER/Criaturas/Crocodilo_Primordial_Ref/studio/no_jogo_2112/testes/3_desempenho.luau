-- Servidor, Play: tempo do servidor por 10 s. Comparar no mesmo lugar e sem outro teste rodando.
local St, RS = game:GetService("Stats"), game:GetService("RunService")
local function medir() local n, s, mx = 0, 0, 0; local t = os.clock(); while os.clock() - t < 10 do local dt = RS.Heartbeat:Wait(); n += 1; s += dt; mx = math.max(mx, dt) end; return ("%.1f fps, pior quadro %.0f ms, conta %.1f ms"):format(n / s, mx * 1000, St.HeartbeatTimeMs or -1) end
local F = workspace.Fauna_CrocodiloPrimordial; local com = medir()   -- "sem": repetir com CrocodiloMapa_Servidor desligado antes do Play
local q = #F:GetChildren(); return ("com %d: %s"):format(q, com)
