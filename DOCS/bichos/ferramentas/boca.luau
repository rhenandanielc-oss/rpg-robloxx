local fs,roblox,process=require("@lune/fs"),require("@lune/roblox"),require("@lune/process")
for _,arg in process.args do
 local nome,arq=arg:match("^(.-)=(.+)$")
 local ok,raiz=pcall(roblox.deserializeModel,fs.readFile(arq)) if not ok then print("ERRO",nome,raiz) continue end
 local L={} for _,r in raiz do if r.ClassName=="KeyframeSequence" then table.insert(L,r) end for _,d in r:GetDescendants() do if d.ClassName=="KeyframeSequence" then table.insert(L,d) end end end
 table.sort(L,function(a,b) return a.Name<b.Name end)
 for _,k in L do local J={}
  for _,f in k:GetChildren() do if f.ClassName=="Keyframe" then for _,p in f:GetDescendants() do if p.ClassName=="Pose" and p.Name:match("^Mandibula") then local r=p.CFrame local x,y,z,a,b,c,d,e,g,h,i,j=r:GetComponents() local ang=math.deg(math.acos(math.clamp((a+e+j-1)/2,-1,1))) J[p.Name]=J[p.Name] or {} table.insert(J[p.Name],{f.Time,ang}) end end end end
  for n,c in J do table.sort(c,function(a,b) return a[1]<b[1] end) local mx,mn=0,1e9 for _,q in c do mx=math.max(mx,q[2]) mn=math.min(mn,q[2]) end
   if mx-mn>=4 then local ev={} local lim=mn+(mx-mn)*0.3 local aberto=c[1][2]>lim local ini,pk,tp=c[1][1],0,0
    for i,q in c do if not aberto and q[2]>lim then aberto=true ini=q[1] pk=0 end if aberto then if q[2]>pk then pk=q[2] tp=q[1] end if q[2]<=lim or i==#c then table.insert(ev,("%.2f/%.2f/%.2f(%.0f)"):format(ini,tp,q[1],pk-mn)) aberto=false end end end
    print(nome.."\t"..k.Name.."\t"..n.."\t"..table.concat(ev," ")) end end end end
