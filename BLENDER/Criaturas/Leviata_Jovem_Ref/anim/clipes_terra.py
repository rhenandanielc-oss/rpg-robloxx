# continuacao de clipes.py (exec): movimentos na areia. A barriga encosta no chao (grava ajusta a altura com chao=0).
# postura na areia: corpo assentado, cauda e leque deitados, nadadeiras de lado com a ponta no chao
INCT=ar(-7,-5,-3,-1,0,1,1.5,1.0,.5,0,-1,-2)
def areia(r=0.): return dict(E=dict(bate=2.,var=6,tor=0,d2=1.,d3=1.),D=dict(bate=2.,var=6,tor=0,d2=1.,d3=1.))
def tterra(): return dict(bate=2.,var=6,tor=0,d2=0.,d3=0.)
CHAO=-.04
if quer('TerraParada'):
    T=5.
    def f(t):
        p=t/T; r=S2(p); return dict(inc=INCT+seg(Cabeca=-2.2,Pescoco2=-1.5,Pescoco1=-.8)*(.5+.5*r),vira=seg(Cabeca=2.5,Pescoco2=1.5,Pescoco1=.6)*S2(p+.3)+seg(Cauda3=1,Cauda4=2,Cauda5=3)*S2(p-.2),rola=.5*S2(p+.2)*np.ones(NE),F=dict(bate=2+1.2*r,var=6,tor=1.5*r,d2=1-.8*r,d3=1-1.0*r),T=dict(bate=2+.8*r,var=6,d2=-.4*r,d3=-.4*r),boca=1.8+1.6*S2(p-.12),ling=(1.5*r,1.5*r),palp=.18+.10*S2(p+.1))
    grava('TerraParada',T,f,True,0.,meio='areia',chao=CHAO)
if quer('Terra'):
    T=2.6; VT=5.8
    def f(t):
        # as duas nadadeiras da frente avancam no ar, fincam a ponta e puxam o corpo; o peito sobe na puxada (como foca/tartaruga)
        p=t/T; av=np.cos(2*pi*p); a=p%1.; ar_=float(np.clip(np.sin(2*pi*a),0,1)) if a<.5 else 0.                # 0..0,5 volta pelo ar ; 0,5..1 puxa
        var=-20*np.cos(pi*a/.5) if a<.5 else 20*np.cos(pi*(a-.5)/.5); var=-var                                       # +20 atras -> -20 na frente -> +20 atras
        s=sv(a/.46) if a<.46 else 1-(a-.46)/.54; varF=16-27*s; pux=max(0.,np.sin(pi*(a-.44)/.56)) if a>.44 else 0.; ond=S2(p-.05)
        return dict(inc=INCT+ar(-6,-5,-5,-4,-2,0,2,2,1,0,0,0)*pux+seg(Cabeca=4,Pescoco2=3)*ar_+ar(0,0,0,0,1,2,3,2,-1,-3,-3,-2)*S2(p-.2),rola=.8*S2(p)*np.ones(NE),vira=ar(1.5,1,.5,0,-.6,-1.2,-1.6,-1.2,.6,2.6,4.6,6.)*S2(p+.1),
          F=dict(bate=2+15*ar_-1.5*pux,var=varF,tor=9*ar_-5*pux,d2=1+8*ar_-2.5*pux,d3=1+7*ar_-1.*pux),T=dict(bate=2+7*max(0,S2(p+.42)),var=6+14*C2(p+.42),tor=0,d2=0,d3=0),boca=3+5*pux,ling=(3*pux,2*pux),leque=(3*max(0,S2(p-.3)),)*2)
    grava('Terra',T,f,True,VT,{'puxa':1.3},meio='areia',chao=CHAO)
def sobe(nome,s,desce=False):
    """encosta: inclina o corpo para o lado de quem monta e estende a nadadeira como rampa"""
    D=2.6
    def f(t):
        u=t if not desce else D-t; g=float(spl(u,[(0,0),(.62,1),(1.75,1),(2.6,0)])); q=float(spl(u,[(.75,0),(.95,1),(1.15,0),(1.35,.6),(1.6,0)])); L=dict(bate=5.+4*g,var=10-16*g,tor=-3*g,d2=3-4*g+1.0*q,d3=4-6*g+1.4*q); O=dict(bate=5+10*g,var=10-2*g,tor=0,d2=3+2*g,d3=4+2*g)
        return dict(inc=INC0+g*seg(Cabeca=5,Pescoco2=4,Pescoco1=2),vira=VIR0+s*g*seg(Cabeca=12,Pescoco2=8,Pescoco1=4,Cauda3=-3,Cauda4=-5,Cauda5=-6),rola=ROL0-s*g*(17+1.0*q)*rampa(.72,.45,.45,1.)*ar(.55,.8,.95,1,1,1,1,1,1,1,1,1),pos=(-s*.8*g,0,-1.1*g-.18*q),F=dict(E=L,D=O) if s>0 else dict(E=O,D=L),T=dict(bate=3,var=8,d2=2,d3=3),boca=2-g,palp=.25*g)
    golpe(nome,D,f,dict(rampa_pronta=.62,sentou=1.55) if not desce else dict(rampa_pronta=.85,desceu=1.9),.5,.2,extra=dict(lado='E' if s>0 else 'D',nota='a ponta da nadadeira fica dentro da agua, na altura dos pes; o caminho e nadadeira -> ombro -> sela'))
if quer('Montar_E'): sobe('Montar_E',1)
if quer('Montar_D'): sobe('Montar_D',-1)
if quer('Desmontar_E'): sobe('Desmontar_E',1,True)
if quer('Desmontar_D'): sobe('Desmontar_D',-1,True)
def sobe_areia(nome,s,desce=False):
    """na praia: assenta o corpo, inclina de leve e deita a nadadeira na areia como rampa"""
    D=2.6
    def f(t):
        u=t if not desce else D-t; g=float(spl(u,[(0,0),(.62,1),(1.75,1),(2.6,0)])); q=float(spl(u,[(.75,0),(.95,1),(1.15,0),(1.35,.6),(1.6,0)])); L=dict(bate=2.+4.2*g-.5*q,var=6-14*g,tor=2*g,d2=1+.6*g-.4*q,d3=1+.4*g-.4*q); O=dict(bate=2+1.5*g,var=6,tor=0,d2=1.-2.5*g,d3=1.-3*g)
        return dict(inc=INCT+seg(Cabeca=-2.2,Pescoco2=-1.5,Pescoco1=-.8)*.5*(1-g)+g*seg(Cabeca=7,Pescoco2=5,Pescoco1=3,Corpo=1),vira=s*g*seg(Cabeca=12,Pescoco2=8,Pescoco1=4),rola=-s*g*(5.5+.5*q)*rampa(1.,.25,.35,.8),F=dict(E=L,D=O) if s>0 else dict(E=O,D=L),T=tterra(),boca=1.8-g,palp=.18+.2*g)
    grava(nome,D,f,False,0.,dict(rampa_pronta=.62,sentou=1.55) if not desce else dict(rampa_pronta=.85,desceu=1.9),meio='areia',chao=CHAO,extra=dict(lado='E' if s>0 else 'D'))
if quer('MontarAreia_E'): sobe_areia('MontarAreia_E',1)
if quer('MontarAreia_D'): sobe_areia('MontarAreia_D',-1)
if quer('DesmontarAreia_E'): sobe_areia('DesmontarAreia_E',1,True)
if quer('DesmontarAreia_D'): sobe_areia('DesmontarAreia_D',-1,True)
def cadaver(t):
    """pose final: tombado para o lado D, nadadeiras soltas, boca aberta, boiando de lado"""
    p=t/8.; r=S2(p); return dict(inc=ar(12,8,4,0,-2,-4,-7,-10,-12,-14,-15,-15)+ondinha(p,A_NADO*.10,.6),vira=ar(10,7,4,1,-2,-4,-7,-10,-13,-15,-17,-18),rola=-104*np.ones(NE)+ar(-10,-7,-4,0,2,4,6,8,9,10,10,10)+1.6*S2(p+.2),pos=(0,0,-1.6+.35*r),F=dict(E=dict(bate=-34+2*S2(p-.1),var=20,tor=0,d2=-14+2*S2(p-.2),d3=-18+3*S2(p-.3)),D=dict(bate=22+2*S2(p-.15),var=26,tor=0,d2=12+2*S2(p-.25),d3=14+2.5*S2(p-.35))),T=dict(E=dict(bate=-26+2*S2(p-.4),var=18,d2=-10,d3=-13+2*S2(p-.5)),D=dict(bate=18+2*S2(p-.4),var=20,d2=9,d3=12)),boca=21+.8*r,ling=(-6,-14),palp=.62,leque=(-7+1.5*r,5-1.5*r))
if quer('Morte'):
    D=4.6
    def f(t):
        c=cadaver(0.); g=float(spl(t,[(0,0),(.35,.02),(1.2,.10),(2.6,.82),(3.3,1.04),(3.9,.985),(4.6,1.)])); h=spl(t,[(0,0),(.35,1),(.75,.9),(1.4,.2),(2.2,0)]); tr=S2(t*5.)*spl(t,[(.4,0),(.7,1),(1.5,.3),(2.2,0)])   # primeiro ergue a cabeca (ultimo esforco), treme e tomba
        b=lambda a0,a1:a0*(1-g)+a1*g; F={l:mix(F0[l],c['F'][l],float(su((t-(.8 if l=='E' else 1.1))/2.4))) for l in 'ED'}; T_={l:mix(T0[l],c['T'][l],float(su((t-1.0)/2.4))) for l in 'ED'}
        for l in 'ED': F[l]['bate']+=22*h+1.5*tr; F[l]['d3']+=10*h
        return dict(inc=b(INC0,c['inc'])+h*ar(-30,-25,-20,-13,-7,-2,2,4,4,2,0,0)+seg(Cabeca=1.2,Pescoco2=.8)*tr,vira=b(VIR0,c['vira'])+.8*tr*seg(Cabeca=2,Pescoco2=1),rola=ROL0*(1-g)+c['rola']*g,pos=(0,-1.2*h,b(0,-1.6)+1.7*h-1.1*np.sin(pi*np.clip((t-2.4)/1.4,0,1))),F=F,T=T_,boca=spl(t,[(0,BOC0),(.4,34),(.9,30),(1.6,10),(2.6,16),(3.6,21),(4.6,21)]),ling=(spl(t,[(0,0),(.5,8),(2.5,-6)]),spl(t,[(0,0),(.5,6),(2.7,-14)])),palp=spl(t,[(0,0),(1.4,.25),(2.8,.62)]),leque=(spl(t,[(0,0),(3.,-7)]),spl(t,[(0,0),(3.,5)])))
    grava('Morte',D,f,False,0.,dict(ultimo_grito=.4,tomba=2.6),meio='superficie',extra=dict(nota='termina no quadro 0 do Morto; depois o jogo pode afundar o corpo'))
if quer('Morto'): grava('Morto',8.,cadaver,True,0.,meio='superficie')
