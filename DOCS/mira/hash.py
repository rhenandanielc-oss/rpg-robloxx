import sys
for p in sys.argv[1:]:
    b=open(p,'rb').read().replace(b'\r\n',b'\n'); x=0
    for c in b: x=(x*31+c)%1000000007
    print(p.split('/')[-1],len(b),x)
