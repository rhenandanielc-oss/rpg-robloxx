# Fauna: o que ja esta em export/ e pode ser enviado
QUADRUPEDES (8) prontos 27/12: ibex, antilope, tatu, lebre, raposa, cabra_neves, lagarto, rato_espinhoso. GLB em export/<nome>.glb (malha Corpo, raiz Raiz, sem imagem), texturas em export/tex, clipes em export/clipes/<nome>_<Clipe>.rbxmx, tempos e velocidades em export/clipes.json, medidas em export/fichas.json.
Especiais: Ataque (ibex, cabra_neves; evento dano=.45 s), Ericar (rato_espinhoso, 2 s), Enrolar/Enrolado/Desenrolar (tatu; o corpo desce sozinho e encosta no chao).
Os arquivos com o mesmo nome podem ser regravados se eu achar defeito; quando isso acontecer eu escrevo aqui "REFEITO <nome>".

AVES POUSADAS (7) prontas: garca, avestruz, aguia, coruja, abutre, gaivota, corvo. Mesma interface. Clipes: Parado, Comer, Alerta, Andar, Correr, Dano, Morte, Morto; avestruz tambem Ataque (chute, evento dano=.40 s).
AVES EM VOO (5) prontas: garca_voo, abutre_voo, gaivota_voo, corvo_voo, aguia_voo. Clipes Voar, Planar, Morto (de barriga, asas abertas no chao); aguia_voo tambem Ataque (garras, evento dano=.48 s).
A malha _voo tem a barriga em z=0 em repouso: o corpo sobe e desce cerca de 5% da envergadura no Voar; velocidade em voo e livre (nao ha pe no chao).

INSETOS (4) prontos: besouro_luminoso, besouro_rochoso, besouro_cinzas, escaravelho (6 pernas, simetricos). Clipes: Parado, Comer, Alerta, Andar, Correr, Dano, Morte (vira de costas), Morto, Esconder (encolhe e enterra ate a borda da casca) e Escondido (ultimo quadro em laco); besouro_rochoso tambem Ataque (mandibula, evento dano=.36 s).
CARANGUEJO pronto: ATENCAO, Andar e Correr sao DE LADO, para o lado E do bicho (+X no Blender): para andar para a frente do caminho, vire o modelo 90 graus. Parado, Comer, Alerta, Ataque (pinca E, dano=.36), Dano, Morte, Morto olham para a frente normal.
MARIPOSA pronta (um modelo so, asas abertas, barriga para baixo): Voar (.30 s), Planar, Parado (pousada, abre e fecha as asas) e Morto.

OS 4 QUE JA EXISTIAM prontos na mesma interface: cervo (x3, 5,9 studs com galhada), javali (x4,35), javali_brejo (x4,6), coruja_voo (modelo antigo de asas abertas x4,68). Malha unica Corpo, atlas 1024 (cabeca + corpo). Clipes = os aprovados (nome original em "origem" no clipes.json): Parado=Repouso, Comer=Pastar/Fucar, Correr=Corrida, Dano=ReacaoFrente/ReacaoImpacto, Morte=Derrota, Morto=Caido/Derrotado, Voar=BaterAsas.
javali_brejo tem Ataque (chifrada com bote, evento dano=.40 s, montada com Investida + Chifrada aprovadas) e Investida extra. A morte de cervo e javalis e a aprovada antes: caem DE LADO.
coruja_voo: o corpo voa cerca de 2 studs acima do pivo (nos outros _voo o corpo fica logo acima do pivo, z 0 a 0,9).
Tudo exportado: 30 modelos, 226 clipes, 90 texturas (27/12). Folha com todos: review/todos.jpg.

ENVIO (27/12): mandar so export/envio (30 GLB com textura dentro, 2 pacotes .rbxm com os 226 clipes, 3 folhas de icones). Passo a passo em DOCS/fauna/IA-E-MODELOS.md.

ENVIADO (27/12): 35 de 35 arquivos no Roblox; numeros em export/ids_modelos.json e export/ids.json. No jogo, em cervo, javali, javali_brejo e coruja_voo a malha se chama RootPart (e a peca de base, Base), porque os clipes desses 4 mexem o osso Raiz.

REALIDADE (27/12, noite): tatu_bola.glb novo (build/bola.py, a casca do tatu dobrada em esfera, sem osso); 8 clipes refeitos por build/quad.py (tatu, raposa e antilope Correr; lebre Correr, Andar, Parado, Comer, Alerta); mariposa com UV e cor novas (build/mariposa_uv.py e mariposa_cor.py). Enviados e no jogo; numeros em export/ids*.json. Versoes de antes em review/ (nomes com "antes").
