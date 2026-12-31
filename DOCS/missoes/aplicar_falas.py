# troca as falas pelo comeco do texto. "comeco => novo"  |  "comeco +> tabela" poe uma linha nova depois
import re,sys
def aplica(n):
    p=f'src/{n[0]}.luau'; t=open(p,encoding='utf8').read(); LIT=re.compile(r'"((?:[^"\\]|\\.)*)"'); feitos=0; poe=[]
    for l in open(f'falas/{n[1]}.txt',encoding='utf8'):
        l=l.rstrip('\n')
        if not l.strip(): continue
        m=re.match(r'(.*?) (=>|\+>) (.*)$',l); a,op,b=m[1],m[2],m[3]
        if op=='+>': poe.append((a,b)); continue
        c=[x for x in LIT.finditer(t) if x[1].startswith(a)]
        if len(c)!=1: print(n[0],len(c),'x',a); continue
        nv=re.sub(r'(?<!\\)"',r'\\"',b); novo.setdefault((n[1],a),nv)
        t=t[:c[0].start()]+'"'+nv+'"'+t[c[0].end():]; feitos+=1
    for a,b in poe:
        k=novo[(n[1],a)]; i=t.index('"'+k+'"')+len(k)+2; t=t[:i]+',\n\t\t'+b+t[i:]
    open(p,'w',encoding='utf8',newline='\n').write(t); print(n[0],feitos,'falas',len(poe),'rodas')
novo={}
if __name__=='__main__':
    for x in sys.argv[1:]: aplica(x.split(':'))
