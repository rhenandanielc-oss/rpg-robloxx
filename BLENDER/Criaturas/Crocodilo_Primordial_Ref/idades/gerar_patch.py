# gera edicoes por posicao (linha, coluna, apagar, inserir) entre a copia anterior e o arquivo atual
import difflib,io,os,sys
A="versao_antes_idades_2012/"
def h(b):
    x=0
    for c in b: x=(x*31+c)%1000000007
    return x
def lq(s):
    n=""
    while ("]"+n+"]") in s or s.endswith("]"+n): n+="="
    return "["+n+"["+("\n" if s.startswith("\n") else "")+s+"]"+n+"]"
for f in sys.argv[1:]:
    a=io.open(A+os.path.basename(f),"rb").read().replace(b"\r\n",b"\n"); b=io.open(f,"rb").read().replace(b"\r\n",b"\n")
    la=a.split(b"\n"); lb=b.split(b"\n"); off=[0]
    for l in la: off.append(off[-1]+len(l)+1)
    ops=[]
    for t,i1,i2,j1,j2 in difflib.SequenceMatcher(None,la,lb,autojunk=False).get_opcodes():
        if t=="equal": continue
        if t=="replace" and i2-i1==j2-j1:
            par=[(i1+k,i1+k+1,j1+k,j1+k+1) for k in range(i2-i1)]
        else: par=[(i1,i2,j1,j2)]
        for p1,p2,q1,q2 in par:
            x=b"\n".join(la[p1:p2])+(b"\n" if p2>p1 else b""); y=b"\n".join(lb[q1:q2])+(b"\n" if q2>q1 else b"")
            p=0
            while p<min(len(x),len(y)) and x[p]==y[p]: p+=1
            s=0
            while s<min(len(x),len(y))-p and x[-1-s]==y[-1-s]: s+=1
            ops.append((off[p1]+p,len(x)-p-s,y[p:len(y)-s].decode("utf8")))
    r=b""; pos=0
    for o,d,i in ops: r+=a[pos:o]+i.encode(); pos=o+d
    r+=a[pos:]; assert r==b,f
    print('{"%s",%d,%d,{'%(os.path.basename(f).split(".")[0],h(a),h(b)))
    print(",\n".join("{%d,%d,%s}"%(o,d,lq(i)) for o,d,i in ops)+"}},")
