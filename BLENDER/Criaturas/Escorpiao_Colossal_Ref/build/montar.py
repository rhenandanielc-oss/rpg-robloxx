"""Montagem: copia as pecas unicas (metade E, perna 2) para os dois lados e as 4 pernas. Usado por varios scripts."""
import bpy, json, numpy as np, os
from mathutils import Vector as V, Matrix as M
def base(a,n): a=V(a).normalized(); n=V(n); n=(n-a*n.dot(a)).normalized(); return np.array(M((n.cross(a),a,n)).transposed())
def esq(): return {k:[V(x) for x in v] for k,v in json.load(open('build/esqueleto.json')).items()}
SEG=('Quadril','Coxa','Canela','Pe')
def espelho(v): return V((-v[0],v[1],v[2]))
def instancias(E):
    """lista (peca, osso, matriz 3x3, deslocamento, espelhada)"""
    L=[]; I=np.eye(3); X=np.diag([-1.,1,1])
    for p in('Corpo','Cauda1','Cauda2','Cauda3','Cauda4','Cauda5','Ferrao'): L+=[(p,p,I,np.zeros(3),False),(p,p,X,np.zeros(3),True)]
    for p in('Braco','Antebraco','Mao','Dedo','Quelicera'): L+=[(p,p+'E',I,np.zeros(3),False),(p,p+'D',X,np.zeros(3),True)]
    for k in '1234':
        for s in SEG:
            h,t,n=E[s+'2E']; H,T,N=E[s+k+'E']; sc=(T-H).length/(t-h).length; A=base(T-H,N)@(np.eye(3)*sc)@base(t-h,n).T; d=np.array(H)-A@np.array(h); L+=[(s,s+k+'E',A,d,False),(s,s+k+'D',X@A,X@d,True)]
    return L
