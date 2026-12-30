# Crocodilo Primordial — ficha do subchat

Criatura **domesticável** do **Pântano Nebuloso**. Espécie-base **Crocodilo** (forma regional única: Crocodilo Primordial). A outra domesticável do bioma é o **Basilisco** (subchat próprio).

Fontes: `RPG_02_Criaturas_Elementos_e_Poderes_ATUALIZADO` (§0, §1, §2, Etapa 15.1, §10, §12, §13, §15, §18.2, §19.2) e `RPG_01` (só cita o Crocodilo no catálogo). A **ATUALIZAÇÃO OFICIAL de 30/10/2026** prevalece sobre o que vem depois no documento.

Regras de convivência: `DOCS/ORGANIZACAO-CHATS.md`. Studio um chat por vez (`DOCS/estado/studio-em-uso.md`).

Ficha criada em 03/11/2026, só com leitura. Nada foi alterado no Studio nem em `src/`.

## 1. Identidade

| Item | Valor | Status |
|---|---|---|
| Bioma / habitat | Pântano Nebuloso; margens, lagos e canais | [OFICIAL] |
| Anatomia | Crocodiliano **quadrúpede gigantesco**, corpo baixo, escamas grossas, cauda musculosa | [OFICIAL] |
| Locomoção | **Anfíbio**: caminha em terra normalmente e se desloca na água | [OFICIAL] |
| Especialidade | **Agarrões, emboscadas aquáticas (submersas) e combate próximo** | [OFICIAL] |
| Porte adulto | **5–7 studs até os ombros**; **~24–32 studs de comprimento total** (inclui cauda). Não confundir as duas medidas | [OFICIAL] |
| Estágios | Ovo, Bebê, Jovem, Pré-adulto, Adulto, Ancião (regra geral) | [OFICIAL] |
| Tamanho por estágio | — | [PENDENTE] |
| Montaria | A partir do **Adulto**, sela para locomoção em **terra E água** (ambas aprovadas na Etapa 15.1) | [OFICIAL] |
| Mergulho com cavaleiro | **Não definido** — nem aprovado nem proibido. Faltam respiração, câmera, profundidade, oxigênio/segurança e interações; diferenciar de Serpente/Leviatã (que têm mergulho montado aprovado) | [PENDENTE] |
| Capacete aquático do cavaleiro | **Ideia do usuário (17/11):** para montar no crocodilo, o cavaleiro deve usar um **capacete aquático**. Só registrado; o usuário vai detalhar depois (item, obtenção, respiração e se vale para toda montaria ou só para o mergulho). Nada implementado | [ANOTADO — A DEFINIR] |
| Velocidade relativa terra × água | — | [PENDENTE] |
| Padrões visuais | **Verde Pantanal**, **Marrom Aluvial**, **Negro de Rio**. Só cosméticos: não definem elemento nem raridade | [OFICIAL] |
| Cores exatas, evolução estética por estágio, adornos por raridade | — | [PENDENTE] |
| Pistas de aproximação | Lentidão em terra seca; trilhas de bolhas e ondulações que revelam a aproximação | [PROPOSTA] |
| Painel de referência | `RPG_Referencias_Visuais_GitHub/REFERENCES/03_CREATURES/03-basilisco-crocodilo-escorpiao-lagarto.png` | referência visual |

Papel ecológico em relação aos vizinhos:
- **[OFICIAL]** Leviatã = ofensiva oceânica; Serpente Marinha = perseguição/constrição aquática; **Crocodilo = emboscada de margens e rios** (agarrões, emboscada anfíbia, com patas).
- **[PROPOSTA]** Basilisco domina terra/água rasa; Crocodilo tende a dominar canais e água mais profunda. Precisa de margem e cobertura; fraco contra alvos aéreos; pouca perseguição prolongada em terra seca e aberta.

## 2. Elemento e habilidades

### Kit oficial — **[OFICIAL — decisão do usuário 20/11/2026]**
- **Elemento único: ÁGUA.**
  - Pela matriz oficial (RPG_02 §3), é forte contra Terra e Sombra e fraco contra Natureza e Luz.
- **Ativas (4):**
  1. Mordida de Agarrão;
  2. Giro de Emboscada;
  3. Submersão;
  4. Cauda de Maré.
  - A **Mordida esmagadora** é a finalização própria do crocodilo e fica **fora dos slots**, como os ataques básicos.
- **Passivas (2):** Escamas Grossas e Sentido de Vibração.
- **Visual do elemento:** **natural, sem brilho**: água e lama de verdade (respingos, ondas, espuma, gotas), sem energia mágica brilhante.
- **Números:** continuam **PROVISÓRIOS**, para balancear depois.
- O que cada poder já faz está descrito no protótipo, abaixo e na seção 5.
- **[OFICIAL — decisão do usuário 20/11/2026, depois do vídeo do kit Água]**
  - **"Giro de Emboscada" passa a ser só "Emboscada", sem giro** ("não quero que o crocodilo gire"). É um **bote saltando**: o crocodilo explode para fora da água com o corpo reto e a boca aberta, faz um salto curto e baixo para a frente, cai com peso e morde/derruba quem estiver na frente.
  - **Cauda de Maré com onda real:** o golpe da cauda levanta uma onda que se espalha pela água; quem ela alcança leva dano e é empurrado para fora. Quem a cauda toca direto leva o golpe cheio.
  - **Em terra**, a Cauda de Maré mantém a mesma mecânica com uma **onda de lama**: menor, mais curta, com dano e empurrão menores.
  - **Visual:** **onda 3D** (parede de água que cresce e avança) com **crista de espuma**, borrifos e gotas caindo; sem anéis desenhados e sem brilho.
  - Números: PROVISÓRIOS.
  - **20/11 — implementado no piloto e testado em Play. Aguarda avaliação.**
    - **Clipes novos** (`anim_crocodilo.py`):
      - `EmboscadaSaida` (0,6 s, evento impulso 0,33): sai reto e abre a boca;
      - `EmboscadaVoo` (laço de 0,5 s): corpo reto, boca aberta, dianteiras para a frente e traseiras para trás;
      - `EmboscadaPouso` (1,0 s, evento morde 0,07): a boca fecha de estalo e as patas plantam.
      - QA: IK ≤ 0,015. A pata chega 0,5 abaixo do chão no pouso, contra 0,29 no antigo.
      - Substituem GiroSaida, RolarDaMorte em laço e GiroPouso.
    - **Servidor** (`PoderesTeste`):
      - `M.emboscada` (o `giroEmboscada` continua como nome interno);
      - salto de 12, altura 3, voo de 0,55 s;
      - mordida no pouso a até 4,5 da superfície do corpo, num ponto 15,5 à frente do pivô (a ponta do focinho);
      - dano de Água; derruba pelo contrato de porte.
      - O atributo de efeito `Giro` virou `NoAr`.
    - **Onda real** (`ondaReal`):
      - a frente da onda cresce de 0,8 até o raio (água 14 em 0,9 s; lama 8 em 0,6 s);
      - cada alvo alcançado é atingido uma vez, com dano de Água (água 12, lama 8);
      - o alvo é empurrado para fora deslizando por 0,45 s (água 7, lama 4, menos para quem é pego mais longe);
      - quem a cauda acerta direto não leva a onda.
      - Números provisórios, em `Cauda.onda_*`.
    - **Cliente** (`CrocodiloFX_Cliente`):
      - `onda3D`: anel de 26 segmentos 3D (14 no celular), de água turva semitransparente (em terra, lama), que sobe, avança e tomba para a frente, com espuma fina na crista e borrifos que caem. Usa o mesmo raio e a mesma duração do servidor.
      - Emboscada: a água explode na saída (respingo + onda pequena); no pouso, respingo + onda na água, ou lama em terra.
      - A ponta da cauda levanta água ou lama durante a varrida.
      - Saíram os anéis desenhados da Cauda e da Emboscada. Nada brilha.
    - **Testes (Play):**
      - **Cauda na água:** a onda alcançou os alvos a 7,1 e 9,2 do centro (dano 12; empurrados 6,1 e 5,8); os alvos a mais de 14 não foram atingidos.
      - **Cauda em terra:** a onda de lama alcançou um alvo a 7,4 (dano 8; empurrado 2,8).
      - **Emboscada no raso:**
        - `NoAr` liga e desliga;
        - mordida de 24 na presa da frente, que caiu por 3,45 s; a presa a 9 de lado não foi atingida;
        - inclinação lateral depois do pouso: 0,0° (sem giro).
    - **Evidências:** vídeo `review/emboscada_onda_2011/Crocodilo_Emboscada_OndaReal.mp4` e prancha dos clipes `review/kit_agua_2011/prancha_emboscada_blender.jpg`.
    - **No place:** backup `ServerStorage.Crocodilo_ANTES_EmboscadaOnda`; place local salvo.
    - **r2 (usuário 20/11: "a onda deve chegar mais longe, e a água subir mais"):**
      - alcance: água 14 → **20** (1,2 s); lama 8 → **10** (0,7 s);
      - altura da parede de água até ~4,4 (antes ~2,4); lama até 1,4;
      - respingo do centro maior.
      - Teste: a onda alcançou alvos a 7,1, 9,2, **17,5 e 19,8** (dano 12; empurrados 6,4 → 4,5); os alvos mais longe não foram atingidos. Lama: 7,4 e 8,9.
      - Vídeo `review/onda_r2_2011/Crocodilo_Onda_r2.mp4`. Aguarda avaliação.
    - **r3 (usuário 20/11: "na terra, alcance mais longe"):**
      - onda de lama 10 → **15** (0,9 s); dano e empurrão iguais (8 e 4).
      - Teste: alcançou alvos a 7,4, 8,9 e **13,6** (empurrados 3,5 → 2,9); os alvos mais longe não foram atingidos.
      - Vídeo `review/onda_r3_2011/Crocodilo_OndaLama_r3.mp4`. Aguarda avaliação.
    - **r4 (usuário 20/11: "aumente o alcance da cauda de maré em terra"; escolheu "onda de lama até 20"):**
      - lama 15 → **20** (1,1 s), igual ao alcance na água; dano e empurrão continuam menores que os da água (8 e 4).
      - Teste (2 rodadas): alcançou alvos a 7,4–8,9 e 14,6 (empurrados 3,7 → 3,2); o alvo a ~20,6 da superfície e os mais longe não foram atingidos.
      - Vídeo `review/onda_r4_2011/Crocodilo_OndaLama_20.mp4`, de perto e de cima. **APROVADO pelo usuário em 20/11** ("Aprovar"). É a versão final da onda: água 20, lama 20.
    - **Limitação:** a onda é um anel de peças 3D, sem deformar a água do terreno. Na água funda o crocodilo fica quase todo submerso e aparece pouco na tomada.
- **20/11 — aplicado no piloto (Crocodilo-testes). Testado em Play. Aguarda avaliação.**
  - **Config:** `ConfigPoderes_Teste.Elemento = "Agua"`.
  - **Dano marcado como Água** por `ferir()` no `PoderesTeste`: grava `UltimoDanoElemento = "Agua"` e `UltimoDanoPoder` no alvo e depois aplica o dano.
    - Vale para a Mordida de Agarrão, o Giro de Emboscada e a Cauda de Maré.
    - A Submersão não causa dano; o bote dela é a Mordida de Agarrão.
    - A finalização continua física.
    - O sistema de vantagem e fraqueza entre elementos ainda não existe no jogo, então a marca só registra.
  - **Efeitos visuais** (`CrocodiloFX_Cliente`), sem brilho:
    - saiu o contorno verde (Highlight) do corpo no Giro;
    - saiu a esfera verde de campo de força das Escamas;
    - as gotas escorrendo ficaram sem emissão de luz (`LightEmission` 0).
  - **Novo `respingo()`:** gotas de água que sobem e caem pela gravidade, iluminadas pelo sol, sem emissão.
    - Aparece ao sair da água no Giro, no pouso na água, no impacto da Cauda na água e no golpe que as Escamas reduzem (borrifo curto).
  - **Testes:**
    - agarrão: `Agua` / `MordidaAgarrao`, vida 78;
    - cauda em terra: `Agua` / `CaudaDeMare`, dano 20;
    - cauda na água: funciona;
    - giro no raso: `Agua` / `GiroEmboscada`, dano 24;
    - Escamas: dano 20 → 17, com 3 respingos no cliente.
  - **Vídeo:** `review/kit_agua_2011/Crocodilo_KitAgua_Natural.mp4`.
  - **No place:** backup `ServerStorage.Crocodilo_ANTES_KitAgua`; place local salvo.
  - **Achado fora desta tarefa:** na emboscada da Submersão, o bote no boneco do canal errou por altura ("fora do vão 3,87"): a boca submersa fica abaixo do alvo na superfície. A pegada real ainda não sobe a cabeça até o alvo na água. A corrigir numa próxima etapa.
  - **20/11 — CORRIGIDO (usuário: "Sim, corrigir"). Testado em Play. APROVADO pelo usuário em 20/11 ("Aprovar e commitar").**
    - Na pegada na água, o corpo agora também **sobe** até a presa, não só se ajusta na horizontal. São passos curtos (≤1,2 por quadro), até `Agarrao.subir_agua` = 5. Isso fica em `pegarEm` e só vale na água; em terra nada muda.
    - **Testes (Submersão → emboscada):**
      - Boneco do canal: o desvio vertical caiu de 3,87 para 0,03–0,10, com o corpo subindo 3,7–4,1. O boneco é grosso demais (5,5 > vão 1,52), então leva **só a mordida** (dano 10), como manda a regra.
      - Presa pequena boiando (espessura 1,13): **presa pela cabeça**. O corpo subiu 4,0, os dentes cravaram 0,39, ficou presa por 3,51 s e foi solta pelo marcador.
    - **Sem vídeo:** a tomada ficou tapada por um poste da arena e a captura caiu para ~8 qps. A evidência são os registros acima.
    - **No place:** backup `ServerStorage.Crocodilo_ANTES_BoteAgua`; place local salvo.

### Elemento
- **[OFICIAL — 30/10/2026]** Cada criatura tem **um único elemento natural**. Não há 2º/3º elemento, alternância nem fusão elemental no sistema atual.
- **[OFICIAL — usuário 20/11/2026]** O elemento único do Crocodilo Primordial é **Água** (ver "Kit oficial" acima).
  - A lista da Etapa 15.1 "Água, Terra, Natureza" (nasce com uma e desbloqueia até mais duas) é histórico superado.

### Habilidades
- **[OFICIAL — 30/10/2026]** Cada criatura tem no mínimo **1 passiva + 3 ativas**; nomes, efeitos e quantidades são aprovados criatura por criatura. Ataques básicos físicos não ocupam slots.
- **Lista da Etapa 15.1** (era OFICIAL; após 30/10 vale como referência anterior; a lista final está **[PENDENTE]**):
  1. **Mordida de Agarrão** — mordida que agarra. PvE: agarrões prolongados. PvP: **[OFICIAL 19/11] prende por mais tempo, interrompível por aliados** (ver seção abaixo). [PROPOSTA] dano inicial, sinais de antecipação, esquiva por ângulo/distância.
     - **[ANOTADO — A DEFINIR, usuário 17/11] Depois de neutralizar:** quando o crocodilo agarra e balança (rola) até neutralizar o oponente, ele pode escolher entre **(a) soltar o corpo e comer** ou **(b) continuar andando com o corpo na boca para mais longe, para evitar roubos**. Clipes já existentes que podem servir: SegurarPresa/SegurarPresaAgua, ArrastarPresa, SoltarPresa, Comer. Nada implementado.
       - **Quem decide (usuário 17/11):** quando o crocodilo está **selvagem**, ou **tem dono mas está andando sozinho pelo mundo**, **ele mesmo decide**: verifica se há **oponente próximo**; se houver, **leva o corpo embora para outro lugar**; se não houver, **come**.
       - **O que é roubo (usuário 17/11):** outro animal — **controlado pela IA ou montado por um jogador** — chegar e **pegar o corpo para comer**.
       - Ainda a definir: raio de "oponente próximo", para onde leva (distância/abrigo), tempo de comer, o que acontece com o crocodilo montado (o cavaleiro decide?) e a regra em PvP.
  2. **Giro Predatório** — rotação de corpo e cauda, especialmente eficaz na água. [PROPOSTA] redemoinho local que desloca inimigos.
     - **[DECISÃO DO USUÁRIO 19/11/2026]** **Removido o Rolar da Morte como poder** (o giro com o alvo preso na boca, encadeado no agarrão). **Fica o Giro de Emboscada** (sai da água girando e cai em terra). O clipe `RolarDaMorte` continua existindo porque o Giro de Emboscada o usa no voo; o `M.giro()` do protótipo deve ser desativado (pendente, Studio não alterado).
  3. **Submersão** — [OFICIAL] mergulho e aproximação furtiva na água; **fora da água vira postura de camuflagem em lama e vegetação, não desaparecimento mágico total**. [PROPOSTA] bolhas/ondulações/folhas mexidas denunciam.
  4. **Cauda de Maré** — golpe poderoso de cauda que desloca inimigos; aproveita a água para gerar ondas locais. [PROPOSTA] em solo seco, varredura lateral.
- **Passivas:**
  - **Escamas Grossas** — −15% de dano físico; 70% da velocidade fora da água (referência v6.2; protótipo testado).
  - **Sentido de Vibração** — **[DECISÃO DO USUÁRIO 19/11/2026: nova passiva, no lugar do Rolar da Morte]**. Na água ou na margem, o crocodilo percebe criaturas que se mexem por perto pelas ondulações/vibração, mesmo sem vê-las; ajuda a emboscada. Só informação, sem dano. **[PROPOSTA de números, a aprovar]:** raio 40 studs na água / 20 em terra a até 10 studs da margem; só detecta quem está se movendo (parado não vibra); mostra ao dono do crocodilo uma marca discreta de ondulação na direção (sem atravessar paredes de terreno).
    - **19/11 — protótipo no Crocodilo-testes, APROVADO ("Aprovar e commitar", 19/11):** `Vibracao` no `ConfigPoderes_Teste` (raio 40 água / 20 margem, margem 10, só quem se move entre 1,5 e 60 studs/s — acima de 60 é teletransporte e é ignorado) e laço do servidor a cada 0,25 s no `PoderesTeste` (mede a água real, distância da cabeça, terreno sólido bloqueia); manda as posições só ao dono (`DonoUserId`), e o novo `VibracaoCrocodilo_Cliente` desenha um anel fino que abre e some. O `M.giro()` (Rolar da Morte) agora recusa ("removido"; `Giro.ativo = false`). Backups `ServerStorage.*_ANTES_Vibracao_2026-11-19`; place salvo; local = Studio (hash, 3 scripts).
    - Testes (Play): Rolar da Morte → "removido". Água: andando a 15–16 da cabeça → percebido (3,0–6,2 studs/s); parado a 25 → não; andando a ~55 → não (fora do raio). Margem: 5 e 19 da cabeça → percebido (raio 20). Terra longe da água → nada. Teletransporte para dentro do raio e parado → nada (antes do ajuste dava falso positivo de 616 studs/s). Cliente do dono: 9 anéis em 4 s de movimento, nenhum parado. Vídeo `review/pvp_1911/Crocodilo_SentidoVibracao.mp4` (8,2 s).
    - Observação: o anel é bem discreto (como pedido na proposta); no vídeo aparece pouco. Não testado: vários jogadores, celular, desempenho com muitos crocodilos (cada um faz ~9 raios por leitura).
- **[PROPOSTA — histórico, superada]** Transformações por afinidade (Água/Terra/Natureza) e as seis fusões direcionais (Corrente de Cipós, Manguezal Vivo, Couraça Enraizada, Armadilha das Margens etc.) contrariam a regra de elemento único. Não implementar.

### Agarrão contra jogadores (PvP) — **[OFICIAL — usuário 19/11/2026: Versão B]**
**Decisão do usuário (19/11/2026, "B: prende, aliados soltam"):** no PvP o agarrão **prende de verdade e segura por mais tempo, e os aliados da vítima podem interromper**. A Versão A ("só empurra") fica descartada. Continuam **[PENDENTE]**: duração no PvP, resistência a controle repetido (§18.2), como os aliados soltam (dano mínimo, golpe específico ou quebra de postura) e contrajogo da própria vítima. Histórico do conflito abaixo.

#### Números do agarrão PvP — **APROVADOS pelo usuário em 19/11/2026 ("Aprovo") [A TESTAR]** (valores de partida; balanceamento final depois, como nos demais kits)
Base: referência v6.2 §4 (agarrão 2,5 s, 4/s, alcance 9, cone 60°, recarga 10 s, energia 25), porte §0d (Crocodilo adulto 24–32 de comprimento ÷ 2,5 = **grande**), limites globais (controle PvP curto, resistência a repetição, mínimo de 4 s entre atordoamentos no mesmo alvo) e o padrão já definido das outras pegadas (Pinças do Escorpião, Espiral da Serpente: efeito muda com o tamanho do alvo).

| Item | Proposta |
|---|---|
| Duração PvP | **2,5 s** (PvE continua 3,5 s) |
| Por porte do alvo | pequeno/médio/grande: **preso e imobilizado**; **colossal** (dragões, Leviatã): morde um membro, **50% de lentidão**, não salta nem decola, 1,5 s |
| Giro encadeado (Rolar da Morte) | usa o tempo que resta da pegada: **agarrão + giro ≤ 2,5 s no total** (o giro não renova a pegada) |
| Dano | contato 0,5× a mordida (10) + 4/s (≈ 20 no total), igual ao protótipo |
| Aliados soltam | dano somado no crocodilo durante a pegada **≥ 8% da vida dele** (950 → 76; Escamas contam) **ou** 1 golpe pesado (atordoa/derruba). Ao soltar assim, o crocodilo fica **0,6 s de boca aberta** (vulnerável, sem nova pegada) |
| Contrajogo da vítima | esquivar na antecipação (sinal de ~0,35 s antes do bote); presa, cada golpe dela na cabeça do crocodilo tira **0,3 s** da pegada (máx. −1,0 s) |
| Resistência a repetição | depois de solta, a vítima fica **8 s imune a qualquer agarrão** (de qualquer crocodilo); outro controle (atordoar, derrubar, prender) recebido nos **4 s** seguintes dura **50%** |
| Idade do crocodilo | duração × Força da idade (§0c): Jovem 55%, Pré-adulto 80%, Adulto 100%, Ancião 110% (2,75 s) |
| Água | no PvP **não arrasta a vítima para o fundo** (fica na superfície); emboscada submersa continua valendo para iniciar |
| Depois de neutralizar (PvP) | criatura de jogador **não é comida nem levada**: sai da luta e vai ao refúgio (regra geral do contrato por porte); comer/levar o corpo fica só para presas e selvagens |

**Respostas do usuário (19/11/2026) [OFICIAL]:**
- **Só criaturas:** o agarrão não pega o humano a pé.
- **Vítima montada:** antes da mordida do crocodilo, **o cavaleiro pula rapidamente** da montaria (não é agarrado junto; só a criatura é presa).
- **O cavaleiro que pulou conta como aliado** (usuário 19/11, "Sim, conta"): os golpes dele somam para soltar a criatura, como os de qualquer aliado.
- Ainda a definir: para onde ele pula e se o pulo tem tempo mínimo de aviso.
- **19/11 — protótipo (só bonecos), APROVADO com o "Ok" de 19/11:** `pularCavaleiro` no `PoderesTeste` (convenção de teste: ObjectValue `Cavaleiro` na montaria). Na mordida em criatura de jogador montada, o cavaleiro sai da sela 0,10 s depois do início e pula em 0,30 s, **7 studs para longe do crocodilo** [PROPOSTA de direção/tempo, `AgarraoPvP.pulo_*`]; chega ao chão 0,05 s antes do contato (0,42 × 0,47 s), não é agarrado. Os golpes dele soltam a criatura como aliado (3 × 40 com Escamas → 102 ≥ 76). Criatura que não é de jogador: sem reação. Não testado: jogador real, câmera do cavaleiro, pulo sobre água (cai na altura do fundo + 2,5, a revisar). Vídeo: `review/pvp_1911/Crocodilo_AgarraoPvP_Cavaleiro.mp4` (20 s, 2 tomadas: cavaleiro pula e solta a criatura como aliado; sem aliado a pegada solta sozinha em 2,5 s).
- **19/11 — teste com jogador e outra criatura (só em Play, nada salvo no place):** o jogador do Play (R15) montado no crocodilo antigo em escala de Jovem (0,65 = porte médio, PvP) como criatura-vítima. Pulo aos 0,12–0,17 s, contato 0,46–0,80 s; o jogador corre até a cabeça e dá socos (KFS de soco só de teste); o servidor só aceita o soco a até 8 studs da cabeça. Rodada A: 3 socos a 5,7–5,8 studs → "ALIADO Yxx_Winner SOLTOU a presa" (102 ≥ 76) aos 2,2 s do contato. Rodada B: chegou em 0,95–1,6 s e só deu 2 socos antes do prazo (68 < 76, solta pelo prazo). Rodada C: ficou preso num boneco de teste a 13,9 studs → socos recusados pelo alcance, solta pelo prazo. Vídeo `review/pvp_1911/Crocodilo_AgarraoPvP_Jogador.mp4` (14,6 s, 2 tomadas).
- **Achados para decisão:** (1) com o pulo de 7 studs para longe + 2,5 s de pegada, **um cavaleiro sozinho mal consegue soltar** a própria criatura (às vezes 3 socos, às vezes 2) → **decisão do usuário 19/11: "pular mais perto"**; (2) a criatura presa é segurada pelo pivô, então um corpo grande (21 studs) gira inteiro junto com a mandíbula — fica estranho; para criaturas médias/grandes a pegada visual precisa de um ponto de mordida no corpo (pescoço/pata) em vez do centro.
- **19/11 — pulo mais perto (usuário), APROVADO ("Ok", 19/11):** o cavaleiro agora cai **ao lado da cabeça do crocodilo** (5 de lado, 1,5 atrás do focinho; `AgarraoPvP.pulo_lado/pulo_recuo`, substitui `pulo_dist`), do lado em que estava. Backups `ServerStorage.*_ANTES_PuloPerto_2026-11-19`; place salvo; local = Studio (hash). Teste com o jogador (5 rodadas iguais): cai aos 0,40 s a 4,4–4,5 da cabeça, socos aos 0,63/1,20/1,77 s a 4,3–5,3 studs, **solta a criatura em 1,3 s após a mordida** (102 ≥ 76), sem precisar correr. Vídeo `review/pvp_1911/Crocodilo_AgarraoPvP_PuloPerto.mp4` (9,3 s, 2 tomadas, captura a ~23 qps). Consequência: sozinho, o cavaleiro agora sempre solta antes do prazo (1,3 de 2,5 s) — se ficar fácil demais, ajustar o limite (8%) ou o dano do soco.
- **19/11 — opção "Soltar aliado" (usuário), APROVADA ("Ok", 19/11):**
  - **[PENDENTE — depende das armas, usuário 19/11]:** depois que existirem espadas e as outras armas do jogador, **só será possível soltar o aliado golpeando com uma arma** (sem soco de mão vazia). O soco atual é só de teste; ao integrar, trocar `animSoco`/`soco_dano` pelo ataque e dano reais da arma equipada e não mostrar (ou recusar) a opção para quem estiver sem arma. quando o crocodilo agarra a criatura de um jogador, os aliados dela (o cavaleiro que pulou e quem estiver no atributo `Aliados`, a até 60 studs) recebem o botão **"Soltar aliado [E]"** (clique/toque no celular, tecla E, botão X do controle; `SoltarAliado_Cliente` em StarterPlayerScripts, só mostra e pede). Ao escolher, o **servidor** valida (é aliado, pegada ativa; senão recusa e registra) e leva o personagem andando de verdade (`Humanoid:MoveTo`) até o lado da cabeça do crocodilo; perto, vira para a cabeça e golpeia a cada 0,55 s; cada golpe só conta a até 8 studs da cabeça no impacto (dano de teste 40, `AgarraoPvP.soco_*`). O botão some quando a criatura é solta ou a pegada acaba. Backups `ServerStorage.*_ANTES_SoltarAliado_2026-11-19`; place salvo; local = Studio (hash, 3 scripts). O cavaleiro não golpeia mais sozinho: só se escolher.
  - Testes (jogador R15 no Play): pedido sem pegada → recusado. Montado: botão em 0,42 s (no contato), escolhido 0,15–0,35 s depois, 3 golpes a 4,9–5,2 studs → solta (102 ≥ 76) aos ~2,2 s; botão some sozinho. Aliado a pé a 26 studs: corre 1,75 s, 1 golpe a 5,9–6,0 antes do prazo → solta pelo prazo (longe demais para salvar sozinho). Vídeo `review/pvp_1911/Crocodilo_SoltarAliado.mp4` (11 s, 2 tomadas, botão visível).
  - Não testado: jogador real clicando (o teste aciona o mesmo pedido que o botão manda), vários jogadores, celular de verdade, combate real do jogador (o soco é animação de teste).
- **19/11 — PONTO DE MORDIDA (resolve o achado 2), APROVADO (19/11):** alvo com mais de 6 studs (`Agarrao.rigido_max`) não é mais segurado pelo centro: no contato o servidor escolhe o **osso da vítima mais perto dos dentes** (ex.: `CoxaE`; sem ossos, o ponto da caixa mais perto) e só esse ponto segue a ponta dos dentes. O corpo **fica em pé** (sem inclinar, na altura do contato) e **vira aos poucos (2,5 rad/s, `giro_corpo`) para ficar atrás da mordida**, como se fosse arrastado; ao soltar, fica onde está, em pé. Alvos pequenos (bonecos, 5,5 studs) continuam presos rígidos na boca como antes. Backups `ServerStorage.*_ANTES_PontoMordida_2026-11-19`; place salvo; local = Studio (hash).
  - Teste em Play (crocodilo jovem ×0,65, 21 studs, agarrão + Giro): "PONTO DE MORDIDA: CoxaE (2,6 dos dentes)"; inclinação máxima 0,00°, variação de altura 0,000, o corpo girou 64° para ficar atrás; solto em pé no prazo (2,97 s). Boneco pequeno: modo rígido, igual antes. Vídeo `review/pvp_1911/Crocodilo_PontoDeMordida.mp4` (11,2 s, 2 tomadas: lado e de cima).
  - Limitação: o corpo da vítima é rígido (sem animação de ser arrastada/debater-se); no Giro o crocodilo rola mas a vítima continua em pé — pede clipes de reação da vítima quando existirem.

**19/11/2026 — protótipo no Crocodilo-testes (só bonecos). Implementado e testado em Play; APROVADO pelo usuário em 19/11/2026 ("Aprovar").**
- `ConfigPoderes_Teste.AgarraoPvP` com os números aprovados; `PoderesTeste`: boneco com `PvP=true` simula a criatura de um jogador, `Porte` muda o efeito; imunidade 8 s e redução de controle 4 s em atributos do alvo; solta por aliado (`receberGolpe(..., {pesado})`), corte da vítima (`{deVitima}`), boca aberta 0,6 s, giro dentro do prazo, Idade do crocodilo, derrotado → `Refugio` (simulado). Backups `ServerStorage.*_ANTES_PvP_2026-11-19`. Place salvo.
- Resultados: pegada 2,53 s; giro encadeado termina em 2,54 s no total; aliado solta no 3º golpe (102 ≥ 76) e a nova pegada é recusada por 0,6 s; golpe pesado solta na hora; vítima corta até −1,0 s (1,55 s); colossal só lentidão 1,52 s; PvE continua 3,5 s; Jovem 1,38 s; derrubada do Giro de Emboscada cai para 0,75 s logo depois de solto; reagarrar imune = só mordida.
- Lição: prazo contado pelo `dt` da simulação (com o servidor a 4–7 fps o clipe atrasava e o relógio real vencia antes). Evidência: `review/pvp_1911/testes_agarrao_pvp_play.txt`.
- Não testado: jogadores reais, celular, montado, humano a pé, refúgio real.

O próprio RPG_02 se contradizia (resolvido em 19/11):
- **Versão A — "PvP só empurra":** ficha da Etapa 15.1, catálogo §2, tabela de habilidades, comparação ecológica, tabela de balanceamento, tabela §10 e o texto "a decisão 7 foi opção C, não A". Diz: agarrões prolongados só no PvE; no PvP, efeitos de agarrão viram **empurrões, sem prender nem arrastar, mesmo com interrupção por aliados**.
- **Versão B — "agarrão PvP mais longo, interrompível por aliados":** §12 (correção de consistência), §13 item 2 e §18.2. Diz que "só empurra" **foi um erro de auditoria** e que a escolha do usuário na Etapa 15.1 foi agarrão PvP mais longo, porém interrompível por aliados.
- Em ambas: **PvE pode ter agarrão prolongado**; durações, resistência a controle repetido e contrajogo estão **[PENDENTE]**. A regra global (§18.2) exige resistência a controle repetido e interrupção por aliados.

## 3. Atributos (Etapa 24)
- **[OFICIAL — 24.1]** 6 atributos: Vida, Defesa, Força, Velocidade, Energia, Poder Elemental. Comparação entre Adultos nível 100. Velocidade e manobra analisadas separadamente em terra, água e ar. Vantagem ambiental ~10–15%; raridade 1–5%.
- **[PROPOSTA — 24.2, NÃO APROVADA]** Números do Crocodilo Primordial:
  - escala 1–5: Vida 4, Defesa 4, Força 4, Velocidade 5 (no meio favorável), Energia 3, Poder Elemental 3;
  - valores absolutos: 5.350 HP, Defesa 160, Força 190, Energia 120, Poder Elemental 120;
  - velocidade: terra 16 studs/s (manobra 1), água 43 studs/s (manobra 5), sem voo.
- **[SIMULAÇÃO ILUSTRATIVA, NÃO OFICIAL]** §19.2: duelo Crocodilo Primordial × Basilisco ≈ 111,5 s.

## 4. Mundo e habitat (segundo os registros do mapa)
- `DOCS/estado/mundo-pantano.md` (M3/M3b, 22/10): marcadores em `Pantano_Nebuloso/Habitats/Crocodilo_Primordial` (V2, **sem IA**):
  - 11 Territórios (um por sistema de água funda ≥8, com área, profundidade máx., raio e população sugerida);
  - 7 Tocas_Submersas (poços-toca de 28–54 de profundidade, `M.POCOS` do `PantanoGen`);
  - 10 Corredores (197 pontos ao longo dos canais fundos);
  - 8 Emboscadas_Travessia (água funda junto de cada travessia);
  - 14 Descanso_Margem (margem seca, >30 da trilha);
  - 4 LocalNinhoElegivel **inativos** (>60 da trilha).
  - Versão antiga em `Retirados_Pantano`. M3d baixou 216 marcadores aquáticos para dentro da água.
- Hidrografia: canais 16–38 de profundidade, prateleira rasa nas bordas (emboscada), Lago Profundo até ~50.
- **[OFICIAL]** Ninhos reaparecem em 30–60 min; quantidade por jogador é [PROPOSTA].
- **Conferir no Studio** se os marcadores continuam lá antes de usar (não conferido nesta sessão).

## 5. O que já existe

### Roblox Studio (segundo os registros; não conferido nesta sessão)
- `ServerStorage.Biblioteca_Criaturas.Catalogo` registra a forma (medidas, elementos históricos, locomoção, montaria, 4 habilidades) — `DOCS/estado/criaturas-gerais.md`, 26/10.
- **Nenhum modelo do Crocodilo foi importado nem testado no Studio.**
- Atenção: o PILOTO de 27/10 registrou um place antigo aberto (PlaceVersion 394) sem `Biblioteca_Criaturas`. Conferir qual place está aberto antes de qualquer trabalho.

### Blender
Três gerações, nenhuma aprovada artisticamente pelo criador:
1. **C1 (26/10)** — `BLENDER/Criaturas/Crocodilo_Primordial.blend/.glb/.fbx` + `_Cor_Verde_Pantanal`, `_Cor_Marrom_Aluvial`, `_Cor_Negro_de_Rio`, `_Normal` (.png). 23 ossos, 8.520 tris, 6,2 de ombro e 25,7 de comprimento (dentro do oficial). 11 animações: Repouso, Andar, Corrida, VirarEsquerda, VirarDireita, Observar, Natacao + MordidaDeAgarrao, GiroPredatorio, Submersao, CaudaDeMare. Script: `BLENDER/Criaturas/scripts/repteis_crocodilo_basilisco_lagarto.py`.
2. **V2 refinada (27/10)** — `BLENDER/Criaturas/Blockouts/Crocodilo_Primordial/` (`_blockout`, `_refinado`, `_final` .blend) e `_Export/Crocodilo_Primordial.glb`. Script `build/build_Crocodilo_Primordial.py` (+ `esqueletos.py`, `pipeline_final.py`). 24 ossos, 31 animações, 28.718 tris. Crânio largo e plano, mandíbula pesada com dentes, olhos/narinas no topo, osteodermos em escudos, crista dupla na cauda, patas com cotovelo para fora. Medida do blockout: ombro ~5,8, comprimento 30,6.
   - Auditoria numérica `AUDITORIA-ANIMACOES-V2.csv`: 30 aprovadas, 1 "pequenos ajustes" (**GuardarNinho**). Inclui locomoção, Arrancada/Frenagem, ReacaoGolpe, AtaqueBasico, Morte, Comer, Descanso (3), Montar/Desmontar, Montado* (5), Alerta, Ameaca, **NadoCruzeiro, Mergulho, Emersao** e as 4 habilidades.
3. **V5 (27/10)** — `_refinado_v5.blend`, `_final_v5.blend`, `_Export/Crocodilo_Primordial_v5.glb` (5,0 MB). Revestimento de placas (`build/revest.py`), osteodermos maiores. 56.198 tris (maior malha 15.998), 24 ossos, animações 30/1/0. **Falta cavidade da boca, dentes e língua** para rugido/ameaça. Anatomia ainda é a silhueta V2.
- Renders `review/Crocodilo_Primordial/` são citados no relatório V5, mas **não foram encontrados** no repositório.

### Código (`src/`)
- Nada específico do Crocodilo: sem IA, combate, montaria, nado nem sons. A IA, os sons e a montaria existentes são dos dragões e são arquivos compartilhados (`Cerebro`, `EstadosDragao`, `ConfigCombate`, `SonsConfig`…).

### Modelo adulto fiel à referência (03/11/2026, aguardando aprovação visual)
- Referência escolhida pelo usuário: `REFERENCIAS/pantano-nebuloso/crocodilo-primordial/crocodilo-primordial-referencia-principal.png` (cópia sem alteração, SHA-256 `dc5df015…888f`).
- Pasta própria: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/` (`asset-brief.md`, `scripts/`, `review/`, `meshy/`). Nada anterior foi alterado.
- **Base A — procedural** (`scripts/criar_crocodilo.py` → `CR_Crocodilo_Ref.blend`): seções elípticas + voxel, boca cortada (fenda, cavidade, garganta), dentes/gengivas/língua/olhos/cristas/garras. 8 rodadas (R1–R8). 30,2 de comprimento, ombro 6,63. Corpo ~500 mil tris (alta). Fica longe da referência no rosto e na pele.
- **Base B — Meshy 7.1 image-to-3D** (`scripts/meshy_img3d.py`, 1 tarefa, **30 créditos**; `normalizar_meshy.py` → `CR_Crocodilo_Meshy.blend`): muito mais fiel no rosto, olho, dentes, cristas e escamas. Boca aberta como a referência, com palato, língua e gengivas.
  - Escala: com 29,5 de comprimento, ombro da pele ≈ 4,7–4,9, **abaixo do mínimo oficial de 5**. Com 32 (máximo oficial), ombro ≈ 5,1. Corpo mais esguio que a referência.
  - Defeitos: textura rosada na parte de baixo da mandíbula; ventre e mandíbula mais claros (creme) que o ocre da referência; garras fundidas aos dedos; 692 mil tris; malha dividida por costuras de UV (432 ilhas).
- Prancha: `review/PRANCHA_comparativa_A_procedural_x_B_meshy.png`.
- Não testado no Roblox nem no celular.

**03/11/2026 (tarde) — usuário escolheu a base B (Meshy).** Feito (só Blender, sem Studio):
- Escala oficial: comprimento **32,0** (máximo da faixa), ombro da pele ≈ **5,3–5,5** (5,73 com cristas), largura 10,1. `CR_Crocodilo_Meshy_v2.blend` (o v1 com 29,5 foi preservado).
- Cor: máscara por geometria na HIGH — ventre/flanco baixo creme → ocre terroso; faixa rosada sob a mandíbula removida; saturação +15%, valor −7%. Dentes, garras e boca fora da máscara.
- LOW: `CR_Crocodilo_LOW.blend` — **19.000 tris / 9.487 verts, 1 malha, 1 material** (cabe num MeshPart ≤ 20k). Costuras soldadas antes do Decimate, UV nova. Bake HIGH→LOW: cor, normal (tangente), rugosidade em `tex/` 2048 (mestre) e 1024 (Roblox). Memória estimada a 1024: ~4 MB por mapa sem compressão (~12 MB os 3, +⅓ com mipmaps); comprimido na GPU ~0,7–1,3 MB por mapa.
- Rig de TESTE (`CR_Crocodilo_LOW_rigteste.blend`, 27 ossos: Raiz, Pelve, Coluna, Pescoco, Pescoco2, Cabeca, Mandibula, Cauda1–8, 4 patas × 3): pesos heat + mandíbula por disputa geodésica crânio×queixo. Dobradiça medida y −10,26 / z 3,92; boca do Meshy aberta ~14°.
  - Cauda: flexão lateral e vertical limpas.
  - Mandíbula: fecha bem até **80%**; a 100% os dentes de baixo atravessam o focinho (o Meshy não tem encaixes). Aberta +14°: faixa esticada e um dente de cima puxado no canto da boca → corrigir com pesos manuais no rig final.
- Prancha: `review/m3/prancha_m3.png` (cor/escala) e `review/rig4/PRANCHA_rig_teste.png` (rig).
- Diferenças que continuam frente à referência: corpo mais esguio e baixo (patas mais curtas); ventre ainda um pouco mais claro; garras fundidas aos dedos; cristas na região do ombro vão atrapalhar a sela.
- [PROPOSTA] LOD: deixar `RenderFidelity` automático do Roblox ou exportar LOD1 ~8k e LOD2 ~3k para distância.

**03/11/2026 (noite) — visual aprovado pelo usuário ("Aprovo, seguir"): rig final, 6 clipes e GLB (só Blender).**
- `scripts/rig_final.py` → `CR_Crocodilo_Rig.blend`: 28 ossos com nomes do jogo (Raiz, Pelve, Coluna1–2, Pescoco, Pescoco2, Cabeca, Mandibula, Cauda1–8, BracoE/D, AntebracoE/D, MaoE/D, CoxaE/D, CanelaE/D, PeE/D). Articulações de cada pata medidas na própria malha. As traseiras do Meshy estão desencontradas (pose de passo da referência); **a malha não foi reposicionada** (lição do Silverwing).
  - Pesos: heat + mandíbula por disputa geodésica crânio×queixo com linha lateral do lábio + voto de maioria; suavização só atrás do canto; ≤ 4 influências.
  - IK de 2 ossos por pata só para animar (polo por busca numérica, desvio no repouso 0,0003); os clipes são gravados em FK.
- `scripts/anim_crocodilo.py` → `CR_Crocodilo_Anim.blend` + `clipes/Crocodilo_<Clipe>.json` (mesmo formato dos dragões para `montar_kfs_json.luau`) + `clipes/manifesto_clipes.json`:
  - Repouso (4 s, laço; boca 80% fechada, respiração, cauda lenta); Andar (1,5 s, laço, pares diagonais, **1,85 studs/s**); Corrida (16 quadros, laço, **8,75 studs/s**); Nado (2 s, laço, patas recolhidas, cauda em onda); Mordida (1 s, antecipação → bote → recuperação); Ameaça (2 s, corpo e cabeça erguidos, boca aberta com tremor).
  - QA numérico: erro de IK ≤ 0,005; escorregão do pé apoiado ≤ 0,06 studs/s (corrida) e 0 (andar); ponta do pé no chão.
  - A traseira direita tem a base 0,6 stud para dentro em todos os clipes (no Meshy está aberta e quase esticada).
  - Limites da boca: fecha no máximo **80%** (a 100% os dentes de baixo atravessam o focinho); abre no máximo **+4°** além da boca do Meshy (~14°, a abertura da referência). Mais que isso estica dentes.
- `scripts/exportar_croc.py` → `export/CR_Crocodilo_Primordial.glb` (7,0 MB): 1 malha 19.000 tris, 28 ossos (todos com peso), texturas 1024, sem animação. Reimportado no Blender: 1 malha, 28 juntas, 4 influências, 32,0 × 10,1 × 5,7.
- Pranchas: `review/clipes4/PRANCHA_boca_v3.png` (estado atual da boca), `review/clipes2/PRANCHA_patas.png`, `review/clipes2/PRANCHA_topo.png`, GIFs em `review/clipes2/`.
- **Defeitos conhecidos:** 1 dente grande de cima ainda estica como fio quando a boca abre além do repouso; uma pontinha de dente fica sob o queixo no estalo da Mordida. A tentativa automática de corrigir contatos dente-arcada piorou (jogava a ponta do focinho na mandíbula) e ficou desligada (`CONTATOS = False`). Correção dirigida por vértice pendente.
- **Não testado no Roblox/celular.** Importação do GLB (Import 3D) é passo manual; KeyframeSequence só toca no Studio; publicar animações exige a conta do usuário. Unidade: 1 unidade Blender = 1 stud (conferir escala na importação).

**03/11/2026 — correção do dente (pedido do usuário "Sim, corrigir dente").** Diagnóstico com `scripts/diag_esticadas.py` (arestas que esticam com a mandíbula girada):
- Causa: entre palato e assoalho, por dentro dos dentes, o Meshy fez uma parede contínua (bochecha interna) que liga as arcadas; e os caninos esquerdos de cima e de baixo se tocam ponta com ponta.
- Correções em `rig_final.py`: (1) membrana interna com peso em degradê do assoalho ao palato; (2) suavização local (bola de 0,3) onde ainda esticava; (3) canino de baixo esquerdo todo com a mandíbula e **encurtado para 55%** a partir da base (a ponta para dentro do canino de cima ao fechar); a ponta do canino de cima volta para o crânio.
- Em `anim_crocodilo.py`: fecha no máximo **65%** (a boca descansa entreaberta, como crocodilos reais) e **não abre além da boca do Meshy** (`ABRE_MAX = 0`, que é a abertura da referência).
- Testado e descartado: trocar dono por contato (cascata, focinho ia para a mandíbula); bolas inteiras para um lado (até 7,7×); inclinar o canino para fora (fica enterrado na lateral do focinho).
- Resultado: na abertura máxima dos clipes nenhuma aresta estica (1,00×); fechada 65%, máximo 1,8× em arestas minúsculas. Prancha: `review/clipes9/PRANCHA_boca_corrigida.png`. GLB reexportado (19.000 tris, 28 ossos).
- Diferença visível frente ao Meshy: canino de baixo esquerdo mais curto, ligado ao de cima por uma ponte fina na boca aberta.
- **Superado pelo Lote 1** (abaixo): os limites 65%/0° escondiam o defeito.

**03/11/2026 — Lote 1 do complemento (boca funcional + revisão dos 6 clipes). Aguardando aprovação.**
- Baseline preservado: `baseline_L0/` (rig, anim, JSON, GLB e scripts anteriores).
- Diagnóstico: `scripts/cortes_boca.py` → `review/cortes_L0.png`. Na frente as arcadas já eram cascas separadas, ligadas só por pontas de dente; de y −12,75 até o canto (−10,8), colunas de tecido do Meshy ligam as arcadas por dentro.
- Correção na origem (`scripts/rig_final_v2.py` → `CR_Crocodilo_Rig.blend`): rasgo da malha entre faces de donos diferentes na frente (contatos de dente) e no meio das colunas internas do canto; furinhos tampados com UV do vizinho e normais refeitas; degradê só no canto anatômico. Removidos os remendos da v1 (membrana, bolas, canino encurtado). Malha: 19.012 tris (12 de tampas), 1 malha, 1 material, texturas 1024.
- Resultado: **fecha 100%** com os dentes de cima por fora, sem furar o focinho; **abre +12°** além da boca do Meshy sem fios. Prancha antes/depois: `review/L1_boca/ANTES_DEPOIS_boca.png` (fechada/meia/repouso/aberta × esquerda/direita/frente).
- Clipes (`scripts/anim_crocodilo.py`): boca 100%/+12°; pé dobra na saída/pouso sem entrar no chão; Repouso com cauda mais calma; Nado com patas encostadas apontando para trás e cabeça estabilizada.
- Exportador: o osso Raiz recebe só 2% num vértice (antes 100% → puxão).
- Evidências: `review/L1_clipes/` (FOLHA_* e GIFs de 3 ciclos; Mordida e Ameaça também em câmera lenta). Chão quadriculado de 1 stud com deslocamento na velocidade do clipe; água de teste no Nado (não é física).
- QA (`scripts/qa_clipes_json.py`): 28 ossos iguais no JSON e no GLB reimportado, erro de norma ≤ 0,000007, laços sem salto exceto a Corrida (último→primeiro quadro da mão 26° contra passo máximo de 17°, ciclo de 16 quadros).
- Pendências: 2–3 lasquinhas minúsculas e franjas finas no fundo da boca só visíveis bem aberta; dedos não são ossos (pé é bloco único); Roblox/celular/física não testados.
- Inventário completo e especificação dos poderes: `DOCS/criaturas/crocodilo-primordial-animacoes.md`.

**03/11/2026 — correções finais do Lote 1 (versão L1b). Aguardando aprovação; Lote 2 não iniciado.**
- Versão do Lote 1 preservada em `versao_L1/` (além de `baseline_L0/`).
- **Corrida:** diagnóstico com `scripts/diag_ciclo.py` (posição e rotação no mundo, quadro a quadro, incluindo o retorno último→primeiro). O salto vinha do IK: o pouso da dianteira caía no ponto mais à frente com a pata quase esticada, e o antebraço girava 26,7° num quadro. Correção: passo das dianteiras centrado 0,3 stud mais para trás (sob o ombro), mesma passada (2,1), mesma duração (16 quadros) e mesma velocidade de sincronização (8,75 studs/s). Retorno agora abaixo do maior passo interno em todos os ossos (antebraço esquerdo 12,9° contra 15,6°; braço 9,9° contra 15,0°); no JSON a mão passou de +8,98° para −4,06°; escorregão do pé 0. Tabelas por osso dos seis clipes: `review/diag_ciclo_<Clipe>.txt`.
- **Boca:** causas achadas com `scripts/diag_bordas.py` e `scripts/pixel_face.py` (raio da câmera até a face):
  - lasca escura = uma tampa de 8 lados (face 19000) atravessando a ponta do canino de cima esquerdo;
  - franjas = 4 laços abertos deixados pelo rasgo das colunas do canto.
  - Correção em `rig_final_v2.py`: rasgo da frente separa também os vértices das pontas; os furos da frente são fechados juntando a borda num ponto; as faces mistas das colunas do canto saem e todo laço aberto do canto recebe um leque com UV de tecido do palato. O dono (crânio/mandíbula) passou a viajar numa camada da malha, porque juntar vértices renumera índices.
  - Testados e descartados: encolher os toquinhos (textura em listras), tampa com UV do vizinho (atravessa ilhas da UV).
- Mantido: fecha 100% e abre +12°. Malha final 18.993 tris, 28 ossos, 1 material, texturas 1024; bordas abertas na cabeça: 2 arestas na ponta de um canino.
- Evidências: `review/L1b/` — `boca/GRADE_L1_antes.png` × `boca/GRADE_L1b_depois.png`; `clipes/` (folhas e GIFs de 3 ciclos; Corrida, Mordida e Ameaça também em câmera lenta); `glb/GRADE_glb_json.png` (GLB reimportado + quadros dos JSON); `PRANCHA_ref_x_L1b.png`.
- GLB reimportado: 28 ossos, raiz "Raiz", 1 material, 28 grupos, modificador Armature; poses dos JSON reproduzidas. **Roblox, celular e física continuam sem teste.**

**03/11/2026 — Lote 2 (locomoção, transições e água). Aguardando aprovação; Lote 3 não iniciado.**
- Versão L1b preservada em `versao_L1b/`. Rig e GLB **não mudaram** (só animação): `export/CR_Crocodilo_Primordial.glb` continua válido; 21 JSON em `clipes/`, todos com os 28 ossos do GLB.
- 15 clipes novos em `scripts/anim_crocodilo.py`: VirarEsquerda/Direita (laço), Arrancada, Frenagem, RepousoParaAndar, AndarParaRepouso, AndarParaCorrida, CorridaParaAndar, NadoParado (laço), CurvaAquaticaEsquerda/Direita (laço), Mergulho, Emersao, EntradaAgua, SaidaAgua. Nado = NadoCruzeiro (sem duplicata). NadoRapido não feito (proposta).
- Técnica: planejador de passos (pé fixo no mundo, pouso meio passo à frente do neutro, levanta ao chegar ao limite de alcance de cada pata, passos de acomodação ao parar, estado inicial igual ao do laço de origem); viradas com o pé apoiado girando em torno do pivô; na água os alvos dos pés acompanham o corpo.
- QA: IK ≤ 0,04 e escorregão no mundo ≤ 0,06 studs/s em todos; laços fecham sem salto; tabelas em `review/qa_json_L2.txt` e `review/diag_ciclo_<Clipe>.txt`; emendas em `clipes/emendas_transicoes.json`.
- Evidências: `review/L2/clipes/` (22 folhas, 36 GIFs) e resumos `review/L2/RESUMO_terra.png`, `RESUMO_agua.png`.
- Limitações: na entrada/saída da água não há margem nem água no render de teste (o corpo aparece afundando no chão); a profundidade do mergulho é do jogo; velocidades/giros são sincronização técnica; curvas aquáticas com giro só proposto (25°/s).

**03/11/2026 — pendências do Lote 2 (versão L2b). Lote 2 aguardando avaliação; Lote 3 não iniciado.**
- Versão L2 preservada em `versao_L2/`. Rig e GLB **não mudaram**. Só 4 JSON mudaram (EntradaAgua, SaidaAgua, VirarDireita, VirarEsquerda); os outros 17 estão idênticos à L2.
- **VirarDireita, divergência:** o "0,002/0,06" do relatório L2 vinha de uma rodada parcial anterior; o manifesto (0,0058/0,175) era o real. Medido de novo (`scripts/qa_pe_mundo.py`): osso MaoE 0,175 studs/s no fim do apoio e sola 0,473; a VirarEsquerda também escorregava na sola (0,263) porque o pé não contra-girava. Correção na origem: o pé apoiado gira junto com o corpo (guinada = ângulo de apoio) e as dianteiras ficam 0,25 para dentro. Agora IK 0, osso 0, sola 0,135 (D) e 0,119 (E), resíduo da deformação da pele do tornozelo; laço fecha com excedente ≤ 0,01°.
- **EntradaAgua/SaidaAgua:** cena de teste `scripts/cena_agua.py` (margem 10°, fundo submerso, plano de água; **água só visual, não é física do Roblox**). Problemas achados e corrigidos: a entrada desacelerava até 0 e nivelava o corpo em cima da rampa (rabo/quadril penetrando até 4,7); havia um salto oculto da Raiz (−0,35) e arfagens internas que brigavam com a inclinação do terreno. Agora a entrada mantém a passada, a inclinação vem do terreno (jogo) e a profundidade também. Penetração máxima nas sequências Andar→EntradaAgua→Nado, Nado→SaidaAgua→Andar e terra: 0,18 (garras).
- Emendas: EntradaAgua começo×Andar 1,4°, fim×Nado 10,1°; SaidaAgua começo×Nado 6,5°, fim×Andar 13,3° (crossfade no jogo).
- Evidências: `review/L2b/` — `seq/` (folhas e GIFs lado/3-4, normal e lento, `medidas_*.json`), `virar/` (topo e patas, 3 ciclos), `virar_antes/`, `COMPARA_VirarDireita_antes_depois.png`, `RESUMO_L2b.png`; QA em `review/qa_json_L2b.txt`.
- Pendências achadas (fora do escopo): Mergulho termina e Emersao começa com a Raiz em −0,35 (salto de 0,35 se emendar com o Nado; proposta: profundidade pelo jogo); sola do Andar 0,19 e da Corrida 1,0 studs/s no fim do apoio (osso em 0). Roblox, celular e física sem teste.
- **Lote 2 (com L2b) aprovado pelo usuário em 03/11/2026** ("Aprovo, Lote 3").

**03/11/2026 — Lote 3 (reações e vida). Aguardando aprovação; Lote 4 não iniciado.**
- Versão L2b preservada em `versao_L2b/`. Rig e GLB **não mudaram**; 29 JSON em `clipes/` (28 ossos, iguais ao GLB); os 21 anteriores estão idênticos à L2b.
- 8 clipes novos: ReacaoGolpe (0,8 s), Morte/incapacitação visual (2,4 s, fica no último quadro), Comer (3,0 s), Deitar (2,0 s), DescansoDeitado (6,0 s, laço), Levantar (1,8 s), Observar (4,0 s), Alerta (2,5 s). GuardarNinho continua proposta.
- Técnica: patas plantadas (IK 0, pé não escorrega); Deitar desce a frente primeiro e depois o quadril, abre as dianteiras 0,35 com um passo curto (o cotovelo D entrava 0,05 no chão) e pousa o queixo; Levantar faz o inverso e devolve as patas sob o ombro. Transições saem/chegam no quadro 0 do Repouso (emenda 0,4°) e do DescansoDeitado (0,5°). Eventos visuais no bloco `sincronizacao` (ex.: Comer abocanha 0,62 s, engole 1,25 s).
- Correção achada no render: a Mandibula é filha do Pescoco2 (não da Cabeca); girar só a Cabeca cruzava os dentes. Nos clipes do Lote 3 a mandíbula gira junto (`soma_cab`); clipes anteriores não foram mexidos.
- QA de contato com o chão (malha deformada, `scripts/qa_malha_chao.py`, z = 0): corpo ≥ 0,04, cauda ≥ 0,13, cabeça/focinho ≥ −0,003 (queixo apoiado), pernas ≥ 0,009. Pés: −0,21 a −0,23 na ponta da traseira D, **igual ao Repouso aprovado (−0,21) e ao Andar (−0,27)** — pendência antiga da malha, não do Lote 3.
- Evidências: `review/L3/` — `clipes/` (folhas e GIFs lado/3-4 normal e lento; cabeça para ReacaoGolpe, Comer, Observar, Alerta, Morte; patas para Deitar/Levantar/Descanso, 3 ciclos), `PRANCHA_ref_x_L3.png`, `qa_chao_L3.txt/.json`, `qa_transicoes_L3.txt`, `qa_json_L3.txt`, `geracao_L3.txt`.
- Limites: Morte é só visual (sem regra de morte, ragdoll ou física); ReacaoGolpe só de frente; Alerta não tem laço (proposta); Roblox, celular e FPS sem teste.

**04/11/2026 — Lote 4 (montaria, só apresentação no Blender). Aprovado pelo usuário em 04/11/2026 ("Aprovar Lote 4").**
- A aprovação vale para a apresentação no Blender. Sela, lado de montar, mergulho montado e a integração no Roblox continuam pendentes.
- Versão L3 preservada em `versao_L3/` (Anim.blend, clipes, scripts, md5 do GLB/rig). Rig e GLB **não mudaram**; agora 31 JSON (28 ossos, iguais ao GLB); os 29 anteriores estão idênticos.
- Encaixe (`scripts/encaixe_l4.py`, `scripts/manequim_r15.py`): manequim de teste com proporções aproximadas do R15 em bloco (altura 5,2, quadril 2,0) — **não é rig R15 validado**. O dorso fica a ~5,5 studs (acima da cabeça do manequim em pé). As cristas grandes do ombro ficam em y −7 a −9; o assento foi posto em y −4,6 (perto do pivô de giro, y −4,2), atrás delas, e o volume `TESTE_Sela_PROPOSTA` (2,4 × 2,3, 0,22 de espessura, preso ao osso Coluna1) cobre as cristas menores do dorso. Sem a sela o manequim apoia direto nas pontas das cristas. Nada da criatura foi reduzido ou deformado.
- Montar (4,0 s) e Desmontar (3,6 s): clipes do crocodilo (baixa 0,20 com patas plantadas, IK 0; rola 1,5° para o lado do apoio; cabeça acompanha; amortece ao sentar). Cavaleiro de demonstração: chega pela esquerda, mãos espalmadas no flanco, pé E no cotovelo, pé D atrás do cotovelo, mãos na borda do dorso, perna D passa por cima da garupa e senta; Desmontar faz outro caminho (perna D volta pela garupa, desce de frente para o flanco segurando a borda e solta perto do chão). Emenda com o Repouso 0,4°; maior passo do quadril na sequência inteira 0,23 stud por quadro (sem teleporte).
- Folgas medidas (caixa do manequim × pele, negativa = entra): corpo e membros ≥ −0,18 em 5 de 121 quadros (Montar) e ≥ −0,15 em 4 de 109 quadros (Desmontar); mãos/pés de apoio até −0,26 em quadros de troca de apoio. Sentado: −0,06 (canela no dorso) e −0,13 no volume da sela. Reutilização: Repouso, Andar, Corrida, VirarE/D, NadoParado, Nado, CurvaAquáticaE/D em 3 ciclos com o cavaleiro preso ao osso — deriva 0, nenhuma parte abaixo de −0,07 da pele; nenhuma variante Montado* foi necessária.
- Água de teste (só superfície): no nado o quadril fica 2,1 acima da linha d'água e a base do tronco 2,5; na entrada pela margem o tronco fica ≥ 1,57 e o pé toca a água (−0,02); na saída o tronco fica ≥ 1,97. **Não é teste de respiração, flutuação nem física do Roblox.** Mergulho/Emersão montados não foram feitos.
- Evidências: `review/L4/` — `PRANCHA_ref_x_L3_x_L4.png`, `PRANCHA_encaixe_L4.png`, `encaixe/`, `demo/` (Montar/Desmontar em lado, 3/4, frente, topo, subida e flanco; GIF normal e lento), `seq/` (Repouso → Montar → montado → Desmontar → Repouso), `reuso/` (GIFs de 3 ciclos), `agua/` (entrada/saída), `RESUMO_L4.txt`, `qa_demo_L4.json`, `qa_transicoes_L4.txt`, `qa_json_L4.txt`, `qa_chao_L4.txt`. Cena: `CR_Crocodilo_Montaria_Teste.blend`.
- Limites: manequim em caixas de 1 stud (membros R15 reais são mais finos, e a animação final do personagem será outra); sela e lado de montar não são definição; sem controles, câmera, física, autoridade do servidor, regra de queda em combate; Roblox, celular e FPS sem teste. Herdados e não corrigidos: ponta do pé traseiro D −0,21 (Repouso), cotovelo D a −0,005 do chão na pose baixa, resíduos de sola e da Raiz na emenda Mergulho/Emersao↔Nado (L2b), reação a golpe só frontal.

**04/11/2026 — correção: dentes rangendo/colidindo com o crocodilo em movimento (pedido do usuário).**
- **Correção aprovada pelo usuário em 04/11/2026** ("Aprovar correção"). Lote 4 (montaria) aprovado em seguida, no mesmo dia.
- Causa: a Mandibula é filha do Pescoco2, não da Cabeca. Em todos os clipes a cabeça girava (até 2° no Repouso, 7,3° nas viradas) e a mandíbula ficava para trás: os dentes raspavam de lado (até 7,3°, VirarE/D), o queixo deslizava até 0,65 stud em relação à cabeça e Arrancada, Mergulho e Mordida fechavam até 5° além do fechado (arcadas cruzando). O ajuste do Lote 3 (`soma_cab`) só cobria parte dos clipes novos.
- Correção em `scripts/anim_crocodilo.py` (`mandibula_segue_cabeca`): na amostragem de cada quadro a mandíbula recebe o mesmo giro da cabeça em torno do pivô da cabeça (mordida rígida); abrir/fechar vale em relação à cabeça e nunca passa do fechado aprovado (100%). Rig, malha e GLB **não mudaram**.
- Medição (`scripts/qa_boca_relativa.py`, `review/boca_mov/qa_boca_antes.txt` × `qa_boca_depois.txt`): nos 31 clipes o desvio lateral caiu para ≤ 0,07° (resíduo da pose de descanso), o deslizamento do queixo para 0,000 e nenhum clipe fecha além do fechado.
- Regressão: nos 31 JSON só o canal da Mandibula mudou (quadros e sincronização iguais); 28 ossos iguais ao GLB; emendas com os mesmos ângulos; contato do focinho com o chão igual ou melhor (Deitar/Descanso/Levantar −0,003 → +0,019). Mergulho continua com o focinho abaixo de z 0, como antes (é clipe de água). A cena `CR_Crocodilo_Montaria_Teste.blend` foi regenerada sem mudança nas medidas do cavaleiro.
- Efeito visível: com a boca fechada os dentes de cima ficam por fora, como no estado "fechada 100%" aprovado no Lote 1. Na Mordida/Ameaça a abertura agora é exatamente a da mandíbula (máx. +12°), sem o giro extra da cabeça. Versão anterior em `versao_L4/`. Prancha: `review/boca_mov/PRANCHA_boca_antes_depois.png`; GIFs de cabeça em `review/boca_mov/antes|depois/`. Roblox não testado.

**05/11/2026 — Lote 5 (montaria): sela definitiva e subida/descida pelos dois lados. Aprovado pelo usuário em 06/11/2026 ("Aprovar Lote 5").**
- A aprovação vale para a forma da sela e os clipes no Blender. Textura em atlas, GLB da sela, integração no Roblox e mergulho montado continuam pendentes.
- Decisões do usuário (05/11): sela definitiva no Blender; o jogador sobe e desce **pelos dois lados**; mergulho montado **continua pendente**.
- Sela (`scripts/sela_crocodilo.py`, malha `CR_Croc_Sela`, 5.824 tris, 2.934 vértices): manta de tecido verde-musgo com debrum ocre (passa lisa por cima das cristas no meio e cai como pano na borda), aba de couro escuro, assento de couro com cabeça (frente) e patilha (atrás), alça de bronze na cabeça para a mão, cilha de couro em volta da barriga em y −3,95 com argolas de bronze nos dois lados, e **apoios de pé** de couro com alça de bronze nos dois lados. Não há estribo pendurado: o dorso é largo e as pernas do R15 são curtas, então o estribo ficaria solto no ar sem cavaleiro. O corpo do Meshy não é simétrico: o apoio direito é mais alto (0,48 contra 0,21). Pesos copiados da pele (média suave, até 4 ossos, incluindo as patas, porque a pele do ombro se mexe com elas). Rig, malha do crocodilo, escala e GLB **não mudaram**. Cena: `CR_Crocodilo_Sela.blend`.
- Folga sela × pele, quadro a quadro, nos 33 clipes (`scripts/qa_sela_clipes.py`): em terra ≥ −0,04 em todos. Nos clipes de água a cilha chega a −0,11/−0,13 (Nado, CurvaAquáticaE/D, Emersão) sob a pata dianteira recolhida; EntradaAgua −0,07, SaidaAgua −0,08. Cilha mais atrás (y −3,8) batia na coxa traseira direita.
- Clipes novos: `MontarDireita` (4,0 s) e `DesmontarDireita` (3,6 s), espelhos de Montar/Desmontar (rolagem, olhar e cauda para −X). Montar/Desmontar continuam sendo o lado esquerdo, sem mudança. Agora 33 JSON; os 31 anteriores estão **idênticos** (md5 em `versao_L4b/md5_clipes.txt`); no manifesto só entraram as 2 linhas novas.
- Cavaleiro de demonstração (`scripts/demo_montaria_l5.py`; base: demo do Lote 4 sem reescrever trajetórias): o lado direito é calculado num mundo espelhado em X e devolvido ao mundo real com esquerda↔direita trocados; os apoios são medidos na pele e na sela reais. Ajustes do lado direito: pontos do braço 0,3 para dentro (a pata dianteira D é mais fechada), descida em y −4,1 e 0,6 mais longe do corpo (o joelho traseiro D abre até x 4,1). Mãos apoiadas na manta usam a normal da pele.
- Folgas (manequim × pele; apoio = mãos/pés): Montar E corpo −0,18 / apoio −0,26 (iguais ao Lote 4); Desmontar E −0,15 / −0,25; MontarDireita −0,15 / −0,30 (1 quadro de pé de apoio no cotovelo); DesmontarDireita −0,11 / −0,03. Cavaleiro × sela: sentado −0,13 (coxa na lateral do assento), até −0,20 quando a perna passa sobre a sela. Reutilização (Repouso, Andar, Corrida, VirarE/D, NadoParado, Nado, CurvaAquáticaE/D, 3 ciclos): deriva 0, corpo ≥ −0,12 da pele, ≥ −0,15 da sela. Sequências Repouso → Montar → montado → Desmontar → Repouso dos dois lados: maior passo do quadril 0,23 stud por quadro.
- Evidências: `review/L5/` — `PRANCHA_sela_forma.png`, `PRANCHA_dois_lados.png`, `forma/`, `demo/` (folhas e GIFs dos 4 clipes), `seq/`, `reuso/`, `qa3/`, `qa_sela_clipes.txt`, `qa_demo_L5.json`, `RESUMO_L5.txt`. Cena: `CR_Crocodilo_Montaria_L5.blend`. Versão aprovada do Lote 4 em `versao_L4b/`.
- Limites: sela com materiais procedurais do Blender (5 materiais) — falta assar textura em um atlas e exportar o GLB da sela para o Roblox (só após aprovação da forma); manequim em caixas (R15 real é mais fino); sem controles, câmera, física, regra de lado no jogo; Roblox, celular e FPS sem teste; mergulho montado pendente.

**06/11/2026 — Lote 5b: textura em atlas e GLB da sela (só Blender). Aprovado pelo usuário em 06/11/2026 ("Aprovar e commitar").**
- `scripts/exportar_sela.py` (sobre `CR_Crocodilo_Sela.blend`): UV novo em atlas único (margem ~4 px) e os 5 materiais procedurais assados em 4 mapas 1024 num material só (`M_Sela_Atlas`): `tex/CR_Sela_cor_1024.png`, `_normal_1024`, `_rugosidade_1024`, `_metal_1024`. A cor é assada pela emissão (o passe difuso do Cycles deixava o bronze preto).
- `export/CR_Crocodilo_Sela.glb` (2,0 MB): só o esqueleto do crocodilo (mesmos 28 ossos, rig sem mudança) + a malha da sela (5.824 tris), sem animação. O GLB do crocodilo **não mudou** (md5 conferido).
- Conferência por reimportação: 1 malha no arquivo (a "Icosphere" que aparece é o desenho de osso criado pelo importador do Blender), 28 juntas, até 4 influências, ossos com peso: Pelve, Coluna1/2, Pescoço, BraçoE/D, CoxaE/D, Cauda1; medidas 5,74 × 3,39 × 5,84. Numa pose de teste (Pelve, Coluna1, Coluna2 e BraçoE girados) a sela reimportada fica a no máximo 0,000002 da original.
- No jogo: a sela entra como MeshPart DENTRO do modelo do crocodilo e usa os ossos dele (o Roblox liga a pele pelo nome do osso); os ossos que a sela não usa somem ao importar o GLB da sela, sem efeito. Importação (Import 3D) é manual; **Roblox não testado**.
- Evidências: `review/L5/PRANCHA_atlas.png` (procedural × atlas), `review/L5/atlas/`, `export/CR_Crocodilo_Sela_conferencia.json`. Cena de revisão: `CR_Crocodilo_Sela_Atlas.blend`.

**06/11/2026 — Lote 5c: materiais da sela pelos do Pântano Nebuloso (pedido do usuário). Aprovado pelo usuário em 06/11/2026 ("Aprovar e commitar").**
- Motivo: a sela aprovada usava materiais genéricos (bronze, que não é material básico, e manta de feltro tingido), fora da regra de materiais por bioma/fauna (RPG_01 25.3.1, 25.10, 25.22.7; base de peças em `DOCS/equipamentos/sela-dragoes.md`, que é [PROPOSTA] e feita para os dragões).
- Agora: assento, aba, cilha e apoios em couro de **Javali-do-Brejo** (escuro, lamacento); manta trançada de **Fibra de Mangue** (material estrutural oficial do bioma); argolas e alças dos pés em **ferro** escurecido com ferrugem (sem bronze); borda do arção em madeira de **Mangue Cinzento** na cabeça e na patilha; alça da mão em couro trançado com **tendão de Javali-do-Brejo**. Os nomes da fauna (Couro/Tendão de Javali-do-Brejo) são [PROPOSTA] da ficha de fauna.
- Adorno regional: Pena de Garça foi testada e **retirada** (as penas pareciam presas/espinhos saindo da sela). Fica [PENDENTE]; o material especial (Essência do Brejo) não tem visual definido.
- Forma, encaixe e pesos iguais aos do Lote 5. Peças novas só na borda de madeira (6.156 tris no GLB, antes 5.824). Medições refeitas iguais: sela × pele nos 33 clipes (terra ≥ −0,04; cilha −0,11/−0,13 nos clipes de água, como antes) e cavaleiro dos dois lados com os mesmos números do Lote 5.
- Atlas e GLB refeitos: `export/CR_Crocodilo_Sela.glb` (2,3 MB, 28 ossos, 1 malha, até 4 influências, pose de teste com diferença ≤ 0,000002); GLB do crocodilo sem mudança (md5). Versão anterior (aprovada) em `versao_L5b/`.
- Evidências: `review/L5c/PRANCHA_atual_x_pantano.png`, `review/L5c/forma/`, `review/L5c/atlas/`, `qa_sela_clipes.txt`, `qa_demo_L5c.json`. Roblox não testado.

**11/11/2026 — Lote R1 (comportamento real): postura de crocodilo de verdade. Aprovado pelo usuário em 11/11/2026 ("Aprovar e commitar").**
- Base: `DOCS/criaturas/crocodilo-primordial-referencias-reais.md` (pesquisa com fontes). Versão anterior preservada em `versao_L5c/` (clipes, Anim.blend, cena de montaria, script, md5).
- **Cauda arrastando** (`cauda_no_chao` em `scripts/anim_crocodilo.py`): na caminhada alta real a base da cauda sai do chão e a metade de trás vai encostada. Antes a cauda inteira ficava suspensa a 0,8–1,2 do chão. Agora, em todos os clipes de terra, Cauda4 a Cauda8 levam a pele ao chão e a Cauda3 desce até a metade; a onda lateral continua (a cauda varre o chão). Na água fica desligado; em EntradaAgua/SaidaAgua acompanha a troca das patas. Medido: cauda a 0,001–0,017 do chão em todos os 30 clipes de terra (encosta, não atravessa).
- Só os canais Cauda3–8 mudaram nos clipes de terra (quadros, sincronização e demais ossos iguais); Nado, CurvaAquáticaE/D, Mergulho e Emersão estão **idênticos** (md5). Emendas com os mesmos ângulos (diferença ≤ 0,1°), dentes iguais (lateral ≤ 0,07°, deslize ≤ 0,07), sela × pele igual ao Lote 5c, cavaleiro dos dois lados igual.
- **DeitadoBocaAberta** (novo, laço 6 s): *gaping* ao sol/calor — a mandíbula fica no chão e o **crânio sobe** a abertura máxima aprovada (+26°); queixo a 0,021 do chão. Emenda com DescansoDeitado por cruzamento curto.
- **NadoParado** refeito e **CurvaLentaEsquerda/Direita** (novos, 3 s, giro proposto 12°/s): devagar, patas abertas guiando; as traseiras remam alternadas (puxada para trás aberta, volta recolhida), na curva a traseira de fora rema mais forte e a dianteira de dentro segura. As CurvaAquática rápidas continuam com as patas recolhidas (correto para nado rápido). IK 0.
- Repouso padrão: o real fica deitado de barriga em terra. Os clipes já existem (Deitar → DescansoDeitado/DeitadoBocaAberta → Levantar); o "Repouso em pé" fica como pose de alerta/transição. **Quem escolhe deitar é a IA** (não existe ainda) — anotado para quando for feita.
- Agora 36 JSON. Evidências: `review/R1/` (antes × depois, `qa_chao_R1.txt`, `qa_transicoes_R1.txt`, `qa_sela_clipes.txt`, `qa_demo_R1.json`, `geracao_R1.txt`). Roblox não testado.

**11/11/2026 — Lote R2 (comportamento real): caça. Aprovado pelo usuário em 11/11/2026 ("Aprovar e commitar"). Só animação.**
- 8 clipes novos em `scripts/anim_crocodilo.py` (44 JSON; os 36 anteriores **idênticos**, md5 em `versao_R1/`):
  - **Espreita** (laço 6 s, água): imóvel, patas abertas e soltas, cabeça nivelada; o jogo deixa só olhos, narinas e cristas fora d'água.
  - **AproximacaoSubmersa** (laço 3 s, água): patas coladas, cauda em onda longa e baixa, corpo e cabeça estáveis (silencioso).
  - **BoteAquatico** (1,6 s, água): afunda e encolhe a cauda → chicotada lança o corpo para cima/frente (até 1,5 de altura e 1,2 à frente no clipe) com a **cabeça virada de lado** e a boca toda aberta → fecha de estalo no alto (0,62 s) → volta para a água segurando.
  - **MordidaLateralEsquerda/Direita** (1,0 s, terra): vira para o lado oposto e abre, varre a cabeça de lado e fecha no meio da varrida.
  - **ArrastarPresa** (laço 1,8 s): anda de ré (ciclo do Andar invertido, 0,79 studs/s para trás), cabeça baixa, boca travada, dois puxões de cabeça por ciclo; cauda arrasta.
  - **Engolir** (2,2 s): ergue a cabeça e dá dois trancos para trás com a boca entreaberta (o pedaço escorrega).
  - **RolarDaMorte** (laço 1,2 s = 1 volta): gira o corpo inteiro no eixo longo (eixo no meio do tronco, não na sola), patas coladas, cauda dobrada de lado, boca travada. **Só animação**: agarrão, dano, regra PvP e se vira habilidade continuam decisão do criador.
- QA: IK 0 nos 8; terra com cauda a 0,016–0,017 do chão e focinho ≥ 1,3 (mordidas), pés iguais ao Andar (−0,25, pendência antiga); dentes sem cruzar (lateral ≤ 0,07°, deslize 0). Alturas de água nos renders são **de teste**.
- Evidências: `review/R2/` (folhas e GIFs por clipe, `qa_chao_R2.txt`, `geracao_R2.txt`). Roblox não testado.

**11/11/2026 — Lote R3 (comportamento real): sinais. Aprovado pelo usuário em 11/11/2026 ("Aprovar e commitar"). Só animação.**
- 3 clipes novos (47 JSON; os 44 anteriores **idênticos**, md5 em `versao_R2/`):
  - **AmeacaInflada** (2,6 s, terra): ergue-se alto nas patas, arqueia o tronco, cabeça alta de boca toda aberta (sibilo, tremor), cauda chicoteando; termina com **bote curto** de estalo (0,45 à frente) e volta ao Repouso. O rig não tem canal de escala (JSON = rotação + posição): o "inflar" aparece pela postura.
  - **BatidaDeCabeca** (2,6 s, água): postura cabeça-e-cauda-para-fora (HOTA), ergue a cabeça de boca entreaberta e bate a parte de baixo na superfície fechando de estalo (evento em 1,2 s para som/respingo), quica e relaxa.
  - **Bramido** (4,0 s, água): HOTA com o dorso arqueado; **vibração** do tronco de 0,8 a 2,1 s (no jogo: gotas "dançando" sobre o dorso como VFX, desempenho a medir) e depois brame de boca meio aberta com a cabeça subindo.
- QA: IK ≤ 0,013 (o bote curto foi limitado a 0,45 porque 0,8 esticava a traseira E plantada, IK 0,14); AmeacaInflada com cauda a 0,015 do chão e pés iguais ao Repouso; dentes sem cruzar (lateral ≤ 0,07°, deslize 0).
- Evidências: `review/R3/` (folhas, GIFs normal e lento, `qa_chao_R3.txt`, `geracao_R3.txt`). Roblox não testado.

**11/11/2026 — Lote R4 (comportamento real): margem. Aprovado pelo usuário em 11/11/2026 ("Aprovar e commitar"). Só animação.**
- 2 clipes novos (49 JSON; os 47 anteriores **idênticos**, md5 em `versao_R3/`):
  - **FugaDeBarriga** (laço 0,8 s, 3,64 studs/s): barriga raspando o chão (0,011), patas bem abertas para os lados empurrando em pares diagonais rápidos, tronco em S forte, cabeça baixa; a cauda arrasta varrendo. Pé apoiado sem escorregar (0,0).
  - **EscorregarBarranco** (laço 1,2 s): de barriga (0,016 do chão), patas arrastadas para trás com a sola para cima (não fincam), cauda varrendo forte de lado a lado; a descida pela rampa é do jogo.
- QA: IK 0; cauda a 0,016 do chão; dentes sem cruzar (lateral 0,04°, deslize 0). Pés da Fuga −0,23, igual à pendência antiga do Andar.
- Com o R4, o plano de comportamento real (R1–R4) está completo. Evidências: `review/R4/`. Roblox não testado.

**15/11/2026 — Piloto no Studio (place de teste RBX Crocodilo = `Documents/RPG_Roblox/BACKUPS/Crocodilo-testes.rbxl`, local) + protótipos de poderes [PROPOSTA]. Entregue; animações APROVADAS pelo usuário 15/11 (vídeo review/video_1511/Crocodilo_50_animacoes_Studio.mp4). Poderes seguem [PROPOSTA].**
- Place confirmado pelo usuário. Cópia antes de mexer: `Crocodilo-testes_ANTES_import_2026-11-15.rbxl`. A pedido do usuário ("limpe o backup para ficar sem lags") saíram os backups do ServerStorage (~1,13 M instâncias); as animações dos dragões foram para `ServerStorage.Dragoes_Fora_do_Teste` e os 4 scripts de servidor dos dragões ficaram desligados (atributo `DesligadoPeloTesteCrocodilo`) — reversível; o Play com 4,5 M instâncias travava o Studio.
- Import 3D (manual, usuário): `Workspace.Teste_Crocodilo.Crocodilo_Primordial` — 28 ossos com nomes e hierarquia do Blender, 1 MeshPart com SurfaceAppearance (cor, normal, rugosidade, metal), AnimationController; 10,1 × 5,7 × 32,0 studs (altura no ombro ~5,7, comprimento 32,0: dentro de 5–7 e 24–32, no limite superior).
- Convenção dos ossos **medida**: "giro180y" (6 poses × 3 pontos, erro 0,0014 stud; sem conversão 9,42). Adaptador próprio `studio/AdaptadorCrocodilo.luau` (sem a ponte dos dragões), dados por `studio/Crocodilo_Piloto.rbxmx` (empacotador `studio/empacotar_clipes_croc.py`).
- **49 + 1 clipes** montados como KeyframeSequence (sem osso faltando; eventos viraram KeyframeMarker) e **tocados em Play** pelo Animator (id temporário do Studio, sem publicar): duração exata e pose igual ao Blender (laços ≤ 0,04°; transições ≤ 2,1° por amostrar a 0,004 s do fim). Inventário: `review/studio_1511/inventario_49_play.txt`.
- Atenções do pedido: emenda Nado↔Mergulho/Emersão na raiz 0,00° e 0,000 stud; Corrida sem escorregão (ponta do pé 0,056); **RolarDaMorte corrigido (r2)**: o polo do IK ficava no mundo e torcia a pata dianteira E até 28°/quadro na volta do laço — pernas agora presas ao corpo (≤ 0,34°). Só esse JSON mudou (md5 em `versao_R4/`).
- **Clipe novo `CaudaDeMare`** (1,5 s, água; evento `impacto_cauda` 0,56 s) — protótipo de poder; IK 0,089 nas patas boiando (torção da pelve, sem efeito visível).
- **Protótipos [PROPOSTA]** (`studio/PoderesTeste.luau` + `ConfigPoderes_Teste.luau`, valores provisórios, só bonecos `BonecoTeste`, servidor decide alvo/alcance/estado/efeitos/cancelamento): Mordida de Agarrão (terra: MordidaLateral do lado do alvo; água: desce + BoteAquatico; **sustentação provisória = ArrastarPresa — falta clipe próprio de sustentação/recuperação**), Giro Predatório (RolarDaMorte, efeito no fim de cada volta), Submersão (água: Mergulho→Espreita/Aproximação→Emersão, sempre visível; terra: Deitar→Descanso→Levantar), Cauda de Maré (varredura + empurrão no raio). Testados em Play: acerto, erro de alcance, cancelamento, alvo removido (4 instantes), crocodilo removido, reativação — `review/studio_1511/testes_poderes_play.txt`.
- **Continuam decisões do criador:** elemento, passiva, kit final, regra do agarrão PvP (protótipo bloqueado a bonecos), mergulho montado. Não testado: rede com vários jogadores, celular, desempenho com várias criaturas. Nada publicado; rpg_roblox e mapa intocados.

**16/11/2026 — P2: clipes de segurar e soltar a presa (protótipo do agarrão, só Blender). APROVADO no Blender pelo usuário em 16/11 (53 clipes).**
- Motivo: no protótipo do agarrão a sustentação usava `ArrastarPresa` (anda de ré). Crocodilo real segurando: mandíbula travada, corpo firme nas 4 patas, puxões curtos para trás, rajada de sacudidas laterais da cabeça e reajuste rápido da mordida; ao soltar abre a boca e dá um tranco da cabeça para trás.
- **`SegurarPresa`** (laço 2,0 s, terra; de MordidaLateralE/D, para SoltarPresa/RolarDaMorte), **`SoltarPresa`** (1,0 s; evento `solta` 0,12 s; do quadro 0 do SegurarPresa ao Repouso), **`SegurarPresaAgua`** (laço 2,0 s, boiando; de BoteAquatico, para RolarDaMorte/NadoParado).
- QA: IK 0,000; pés sem escorregar; boca fecha_alem 0,00° / lateral 0,07° / desloca 0,000 (igual MordidaLateral); malha × chão: pés −0,23 (igual ao Repouso), cabeça ≥ 1,45, focinho ≥ 1,60. Os 50 clipes antigos regenerados saíram **idênticos byte a byte**. Total: 53 JSON. Backup do gerador: `versao_P1/`.
- Renders: `review/p2/render/`. Studio não testado (precisa liberação para trocar ArrastarPresa por SegurarPresa no PoderesTeste). Duração do agarrão e regra PvP continuam decisão do criador.
- Uso previsto: o marcador `solta` (0,12 s) do SoltarPresa sincroniza a liberação do boneco no fim normal do agarrão; no cancelamento e na remoção do crocodilo a liberação é imediata pelo servidor (a validar no Studio).

**16/11/2026 — P2 no Studio (RBX Crocodilo, autorizado). APROVADO pelo usuário em 16/11.**
- Instalados os 3 KFS (53 animações no place); marcador `solta` do SoltarPresa caiu em 0,133 s (quadro 4; o JSON pede 0,12).
- `PoderesTeste`: sustentação = `SegurarPresa` (terra) / `SegurarPresaAgua` (água) no lugar de ArrastarPresa; fim normal toca `SoltarPresa` e o marcador libera o boneco (dano para no início do SoltarPresa); cancelar, alvo removido e crocodilo removido soltam na hora; Giro só encadeia durante a sustentação. Backup no place: `ServerStorage.PoderesTeste_ANTES_P2_2026-11-16`; cópia local antiga em `versao_P1/`.
- Testes em Play (todos ok, sem erro no console): terra e água com soltura no marcador (0,13 s após o início do SoltarPresa), cancelar na sustentação e no SoltarPresa, alvo removido, crocodilo removido (sustentação e soltura), fora do alcance, reativação imediata, Giro encadeado e Giro bloqueado na soltura. Evidência: `review/studio_1611/testes_P2_play.txt`. Place salvo (arquivo local).
- **Sustentação do agarrão: 3,5 s** (decisão do usuário 16/11, "por enquanto"; era 2,5 de teste). Aplicada no `ConfigPoderes_Teste` (place e `studio/`) e testada em Play: terra 3,52 s e água 3,50 s segurando, soltura no marcador nos dois.
- Não verificado: aparência do SoltarPresa na água (é clipe de terra tocado boiando); vários jogadores; celular. Duração do agarrão e regra PvP continuam pendentes.

**16/11/2026 — P3: vídeo dos 4 poderes + correção de altura na água (RBX Crocodilo). Entregue, aguardando avaliação.**
- Vídeo r1 (50 s, tempo real) dos protótipos: agarrão terra/água, Giro encadeado, Submersão água/terra, Cauda de Maré. Ele mostrou que no agarrão na água o crocodilo afundava 2,4 de uma vez (todo submerso segurando) e voltava num salto.
- Correção no `PoderesTeste`: mudança de altura sempre suave (`moverPivo`); agarrão na água desce só à altura de espreita (0,85, `Agarrao.profundidade_agua`) e sobe durante o SoltarPresa; cancelar/remoções voltam em 0,4 s; Giro encadeado mantém a altura. Maior salto por quadro: 2,4 → 0,07. Boneco de teste na água agora na linha d'água (presa na margem). Evidência: `review/studio_1611/testes_P3_play.txt`; vídeo r2: `review/video_poderes_1611/Crocodilo_4_poderes_Studio_r2.mp4`.
- Na água a presa presa fica pendurada abaixo da mandíbula (arrastada para dentro d'água, como o crocodilo real); ao soltar volta ao fundo de teste.

**16/11/2026 — P4 etapa 1: Submersão com água real (RBX Crocodilo). Entregue, aguardando avaliação.**
- Diagnóstico: a arena antiga tinha só uma placa de vidro em y 4,3 sobre o chão (nenhuma água de terreno), e a Submersão só trocava a pose no lugar.
- Canal novo `Workspace.Teste_Crocodilo.Canal`: água de terreno de 14, raso de 3 nas duas pontas, fundo de lodo, marcos de 10 em 10 e régua de nível.
- `PoderesTeste`: o servidor mede superfície e fundo; espreita com olhos/narinas na superfície → mergulho em 0,5 s → deslocamento real no mundo (10 studs/s de teste, 5 de energia/s) checando a profundidade à frente → emerge adiante. Raso (< 8,2) e sem água: recusa clara, sem atravessar o fundo. Terra: postura baixa separada.
- Efeitos no cliente (`CrocodiloFX_Cliente`, prévia): ondulação na entrada/saída, rastro e poucas bolhas.
- Testes em Play: fundo, beira, raso, sem água, cancelar, crocodilo removido (3x), reativação, ocupado, terra — ok. Evidência: `review/P4_1611/submersao/` (vídeo, pranchas, antes/depois, `testes_submersao_play.txt`).
- Pendente nesta tarefa: Giro de Emboscada, Agarrão, Cauda de Maré, Escamas Grossas e olhos (a malha não tem ossos de olho/pálpebra: 28 ossos, olho faz parte da malha única).

**16/11/2026 — P4b: Submersão corrigida + Giro de Emboscada + Cauda de Maré terra/água + Escamas Grossas (RBX Crocodilo). Entregue, aguardando avaliação.**
- Pedido do usuário: montado afunda mais; mais fundo; subir rápido e pegar o alvo com naturalidade; errou = continua nadando.
- Submersão: topo 4,0 abaixo da superfície (era 1,5), montado +3,5; canal com 19,6 de fundo. Emboscada: presa à frente → sobe em 0,3 s, investe pela ponta dos dentes e dá o bote (acerto a 4,65 → SegurarPresaAgua 3,5 s → SoltarPresa); errou → segue nadando e vira na beira.
- Giro de Emboscada: clipes novos `GiroSaida`/`GiroPouso` + RolarDaMorte r2 no ar; janela de 1,5 s após emergir (2,0×, +50% em distraído), raso 1,2×, senão recusa; pouso na praia derruba no raio 12.
- Cauda de Maré: clipe novo `CaudaDeMareTerra`; acerto pela trajetória real da cauda; cobertura medida ~73° × 360° propostos (decisão de design).
- Escamas Grossas: −15% (100 → 85) em terra e água; pulso curto nas escamas.
- 56 clipes (53 + GiroSaida, GiroPouso, CaudaDeMareTerra); os 53 anteriores idênticos byte a byte.
- Olhos: malha única sem ossos de olho/pálpebra → etapa própria (rig + novo Import 3D).
- Evidência: `review/P4_1611/testes_P4b_poderes_play.txt`, vídeos em `review/P4_1611/`.
- 17/11: usuário respondeu "Ok" à proposta de seguir para os olhos (P4b sem novos ajustes pedidos).

**17/11/2026 — O1: olhos (só Blender). APROVADO ("Aprovar e levar", 17/11).**
- Antes: olho só pintado na textura (~0,25 × 0,14 stud), sem geometria nem osso; cabeça do Meshy levemente assimétrica (olho E x 0,94, D x −0,56).
- `scripts/olhos_crocodilo.py` → `CR_Crocodilo_Rig_Olhos.blend` (cópia; `CR_Crocodilo_Rig.blend` intacto, cópia em `versao_O0/`):
  - globo ocular (calota, sai 0,055 da pele) preso a `OlhoE/OlhoD`; o olhar gira o globo (testado ±20°, sem mostrar a borda);
  - pálpebras superior/inferior com borda em amêndoa, presas a `PalpebraSupE/InfE/SupD/InfD` (filhos de Cabeca). Fechar = Sup −22°, Inf +17° no X do osso;
  - íris âmbar com pupila vertical pintada na área livre da UV (texturas novas `tex/*_olhos_2048.png`; originais intactas); pele das pálpebras com UV contínua da pele vizinha.
  - Malha 19.877 tris (+884, limite 20.000), 34 ossos (28 originais sem mudança de nome, posição ou peso).
- Pele em volta dos olhos 98–100% no osso Cabeca → o olho acompanha a cabeça em todos os clipes.
- Clipes: os 56 de corpo **não gravam** ossos de olho (regenerados com o rig novo: 56 idênticos byte a byte). 3 clipes novos só de pálpebras, para tocar por cima: `Piscar` (0,30 s), `PiscarLento` (0,70 s), `FecharOlhosAgua` (0,80 s: fecha em 0,07, segura, reabre em 0,45). Olhar fica para script do jogo. Total 59 clipes.
- Demo (só revisão): piscadas irregulares, olho vira antes da cabeça e volta conforme ela chega, fixação com micro-sacadas, fechamento ao entrar na água. Evidência: `review/O1_1711/` (`PRANCHA_antes_x_O1.png`, `demo_olhos_O1.gif`, `folha_demo.png`).
- Usuário: "Aprovar e levar" (17/11).

**17/11/2026 — O1 no Studio (Crocodilo-testes). APROVADO pelo usuário em 17/11/2026 ("Aprovar").**
- `export/CR_Crocodilo_Primordial_Olhos.glb` (34 ossos, 19.877 tris, texturas 1024) importado pelo usuário; modelo trocado (antigo em `ServerStorage.Crocodilo_Primordial_ANTES_O1_2026-11-17`), posição idêntica; 59 KFS remontados (antigos em `Animacoes_ANTES_O1`). Backup do place: `BACKUPS/Crocodilo-testes_ANTES_O1_2026-11-17.rbxl`.
- `AdaptadorCrocodilo`: osso que o clipe não grava não entra na pose (clipe de corpo não trava os olhos; Piscar não trava o corpo).
- `OlhosCrocodilo_Cliente` (LocalScript, só visual) [PROPOSTA]: piscada irregular (2,5–7 s, às vezes dupla), olhar no alvo (atributo `AlvoOlhar` do servidor ou boneco/jogador mais perto no campo de visão) com micro-sacadas e olhadas de lado sem alvo, olho guia a cabeça, fecha ao `Submerso`.
- Lição: o Animator devolve ao repouso, a cada quadro, os ossos sem clipe → ajustar `Bone.Transform` em `RunService.PreSimulation` (no RenderStepped era zerado).
- Testes em Play: corpo igual ao Blender (0,028°); 5 piscadas em 12 s, fecha 22°; olho segue o alvo com erro 0,5–1,4° antes da cabeça virar; alvo à frente = os dois olhos convergem (cone 110°, sem alternar); mergulho fecha em 0,07 s e reabre até 0,82 s.
- Evidência: `review/O1_1711/Crocodilo_O1_Olhos_Studio.mp4`, `folha_video_studio.jpg`, `testes_O1_studio_play.txt`.
- Não testado: celular, vários jogadores, câmera montada. No ângulo de jogo o olho quase não aparece (é pequeno).

**19/11/2026 — O2: olhar definido pelo servidor nos poderes (Crocodilo-testes). APROVADO pelo usuário em 19/11/2026 ("Aprovar").**
- `studio/PoderesTeste.luau`: `olharPara` / `seguirOlhar` (atributo `AlvoOlhar`, 10 Hz) — Emboscada: fixa a presa no instante da detecção; Agarrão: alvo do bote e, depois, o preso; Giro (encadeado): o preso; Giro de Emboscada: ponto de pouso (chão + 1). `cancelar` limpa o atributo (o cliente volta a escolher sozinho). Só visual; dano, alcance e decisões inalterados.
- Aplicado por patch com âncoras únicas, compilação conferida; backup `ServerStorage.PoderesTeste_ANTES_O2_2026-11-19`. Place salvo. O arquivo local foi igualado ao do Studio (33.676 bytes).
- Testes em Play (servidor): emboscada no canal → `AlvoOlhar` na presa aos 4,1 s (detecção), segue o boneco no bote, no contato e nos 3,5 s de sustentação, volta a nil no fim; agarrão em terra + Giro encadeado → alvo preso o tempo todo, nil no fim; Giro de Emboscada (raso, z −522) → (−300, 22, −550) = centro do pouso desde o início, nil no fim (8,35 s).
- Cliente: com o preso na boca o alvo fica a 58–105° do eixo de cada olho; os dois globos giram até o limite de 22° na direção dele (o crocodilo não consegue "olhar" para dentro da própria boca) — comportamento esperado.
- Não testado: vídeo, celular, vários jogadores.

**20/11/2026 — Regras do Lobo Ancestral adotadas no crocodilo (usuário: "verifique as regras que passei ao lobo ancestral, e faça da mesma maneira"). APROVADO ("Aprovar e commitar", 20/11).**
- Fonte: chat do Lobo Ancestral (pedido de 19/11 "golpes por porte, queda e finalização" + última mensagem "arrume a finalização e a hitbox... bata diretamente no oponente... ao finalizar, puxe... morda e estrangule; isso para o lobo, para outras criaturas seria outra finalização") e o contrato `BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/CONTRATO-CONTROLE-PORTE.md` (linha do crocodilo: comprimento 28 → 11,2 = grande, Força 60, "não somar agarrão e queda").
- **Finalização do crocodilo = MORDIDA ESMAGADORA** (escolha do usuário 20/11): sibilo anunciado 0,9 s → aproxima andando → prende a cabeça/pescoço do caído → aperta sacudindo 1,8 s → selvagem morre; criatura de jogador é retirada (refúgio simulado, Vida mantida); humano nunca. Cancela sem dano se o alvo levantar antes de ser preso, for removido, ou se o crocodilo for ferido. **Preso na boca o alvo não consegue levantar** (a queda dura até o desfecho).
- **Hitbox de contato:** agarrão/bote medidos dos dentes até a **superfície** do corpo (cápsulas nos ossos; sem ossos, caixa das partes), tolerância 1,5; Cauda de Maré precisa tocar o corpo (1,0); impacto do Giro de Emboscada até a superfície. Antes: alcance 6,5 até o **centro**.
- **Controle por porte** (`ConfigPoderes_Teste.Controle`, [A TESTAR]): rolagem por golpe válido (base × impacto × porte relativo × Força relativa), lentidão/claudicação/queda (`Caido`/`CaidoAte`, nunca `Incapacitado` numa queda recuperável), ≥ 4 s de pé entre quedas, colossal metade, PvP x0,5 e imunidade. Giro de Emboscada derruba sempre (v6.2) com duração 1,5 × porte; Cauda de Maré impacto 1,2 (só lento/manca); agarrão não derruba.
- **IA:** uma decisão por queda: FINALIZAR / POUPAR / APROVEITA, com motivo (`DecisaoQueda`); crocodilo de dono nunca finaliza sozinho; alvo > 35% = aproveita; própria vida < 30%, alvo longe ou outro inimigo a < 25 = poupa.
- Backups `ServerStorage.*_ANTES_RegrasLobo_2026-11-20`; place salvo; local = Studio (hash).
- **Testes (Play):** mordida em boneco a 3,6 e 7,8 da superfície → erra (antes acertava pelo centro); encostado → acerta (0,00). Cauda acerta a 0,80 da superfície e rola lento. Frequência da Cauda (400 sorteios): pequeno M42/L58, médio M34/L66, grande (Leão sim.) M24/L57, colossal (Dragão sim.) M6/L11 (nada 83%). Giro de Emboscada: queda 1,50 s; alvo forte → APROVEITA; alvo 30% → FINALIZAR → **cancela (alvo levantou)**. Com queda-base de 3 s: selvagem morre (Boneco e crocodilo jovem, mordido no **Pescoco**); criatura de jogador RETIRADA (Vida 30 mantida); crocodilo ferido no aperto → solta sem dano; alvo levanta no sibilo → cancela; humano e alvo forte → recusados. Vídeo `review/regras_lobo_2011/Crocodilo_MordidaEsmagadora.mp4` (8,5 s).
- **20/11 r2 — Mordida esmagadora corrigida (usuário: "não faz sentido o crocodilo girar; morda, segure a criatura de maneira correta, o seu corpo e não o vento, e para finalizar mexa a boca para cravar mais os dentes"). Aguarda avaliação.**
  - **Clipe novo `MordidaEsmagadora`** (Blender, `scripts/anim_crocodilo.py`; 1,8 s, 55 quadros, IK 0, pés sem escorregar): parte da pose de segurar, **abaixa a cabeça até o corpo da presa** (Pescoço +7°, Pescoço2 +3°, Cabeça +3°) e dá **2 re-mordidas** (a boca abre um pouco e trava mais fundo, a cabeça pressiona e torce de leve, o tronco empurra para a frente); eventos `crava1` 0,49 s e `crava2` 1,24 s. **O corpo fica parado** (sem girar). Montado no Studio (61 clipes; Dados_Clipes atualizado).
  - **Servidor:** removido o giro do corpo; aproxima (de ré com `ArrastarPresa` quando a presa ficou sob o pescoço) até os dentes ficarem sobre o corpo na altura do ponto mordido; **prende o corpo** (o ponto mordido fica nos dentes, como no agarrão); toca SegurarPresa → MordidaEsmagadora; dano 5 em cada cravada; ao terminar, larga o corpo onde caiu. Backups `ServerStorage.*_ANTES_MordidaR2_2026-11-20`; place salvo; local = Studio (hash).
  - **Teste (Play):** antes os dentes ficavam **1,4 stud acima do corpo** (mordendo o ar). Agora: dentes a **0,05 e 0,06** da superfície nas cravadas (mediana 0,09 enquanto preso); **giro do corpo 0°**; presa selvagem morre no fim. Vídeo `review/regras_lobo_2011/Crocodilo_MordidaEsmagadora_r2.mp4` (aberto + de perto).
  - Limitações: a presa caída não tem animação própria (fica no Repouso); a tomada de perto ficou com o corpo do crocodilo grande no quadro.
- **Achados para decisão:** (1) a queda do Giro de Emboscada (1,5 s, v6.2) é mais curta que sibilo + aproximação (~1,4 s + 1,8 s de aperto), então a finalização natural depois do Giro não acontece — o mesmo achado do Lobo no PvP. **→ Decisão do usuário 20/11: queda do Giro de Emboscada = 3 s** (`GiroEmboscada.derruba = 3.0`; backup `ConfigPoderes_Teste_ANTES_QuedaGiro3s_2026-11-20`). A aproximação também foi corrigida: depois do Giro o alvo fica sob o pescoço, então o corpo agora recua/avança até a ponta dos dentes chegar ao ponto (antes só andava para a frente e se afastava). Teste: selvagem fraco → Giro → queda 3,0 s → FINALIZAR → prendeu aos 4,23 s → morreu aos 6,02 s; alvo forte → APROVEITA; **criatura de jogador (PvP) → queda 1,5 s (x0,5 do contrato) → cancela "alvo levantou"** — igual ao Lobo (em PvP só finaliza se já estiver em posição); (2) contra alvos pequenos/médios a Cauda sempre causa algum efeito (crocodilo grande e Força 60) — números [A TESTAR]; (3) a vítima caída não tem animação de caída/morte própria (o crocodilo jovem continua no Repouso); (4) no protótipo "PvP" = atributo da vítima; no contrato do Lobo, ataque de selvagem é PvE — alinhar.

**20/11/2026 — Encaixe real da presa na boca, ETAPA 1 (pedido "quero REALISMO... agarre o alvo na boca, simetricamente, o corpo encaixe certinho; se não couber, só morde"). Em andamento; nada ligado ao PoderesTeste ainda.**
- **Vídeo r2 revisto** (folhas `review/regras_lobo_2011/q30b`, `q30c`): os dentes encostavam no pescoço do crocodilo jovem, mas o pescoço medido tem **3,1 de espessura** (raios) e a boca só abre **1,52** de vão: a r2 era geometricamente impossível (não era encaixe; era "dente encostado").
- **Referencial e capacidade da boca** (`scripts/medir_boca.py` → `boca_medidas.json`, malha 1:1 com o Studio): dobradiça (osso Mandibula), F/U/R do crânio (osso Cabeca); folga interna entre as arcadas por profundidade d (2,5–5,5 a partir da dobradiça; ponta em 5,74) e abertura α (0 = fechada … 25,57° = máximo do rig). **Folga máxima ~1,3–1,5 na metade da frente** (d 4,0–5,5); < 0,7 no fundo.
- **Abertura variável sem atravessar o corpo:** 6 poses novas (Blender) `SegurarPresa`, `SegurarPresaAgua`, `MordidaEsmagadora` em `_Boca0` (α 0) e `_Boca1` (α 25,57), idênticas no corpo (diferença só na Mandibula, 25,57° exatos). No Studio, tocadas juntas com pesos (1−w, w): **medido linear** — w 0/0,25/0,5/0,75/1 → mandíbula −8,0/−1,7/4,8/11,2/17,5° em relação ao crânio (faixa 25,5°). Assim a boca fecha só até a espessura da presa. Re-mordidas: abre 6° e crava 1,5° além do contato.
- **`studio/EncaixeBoca.luau`** (novo módulo no place): seção da presa por raios na própria colisão (espessura ao longo de U e extensão ao longo de F), candidatos nos segmentos osso→pai (sem olhos/raiz; sem ossos = caixa), decisão cabe/não cabe com motivo, profundidade e abertura de contato, e desenho de diagnóstico (eixos, vão, pegada). Medido (Play): crocodilo escala 0,4 → cabe na canela (1,21); 0,55 → antebraço (1,27); 0,65 → cauda (1,28; pescoço/canela 2,0+ não cabem); 1,0 → ponta da cauda (1,18; canela 3,1 não cabe); boneco em pé 5,5 → não cabe; boneco deitado 1,42 de espessura mas 2,92 de extensão → não entra. Imagem `review/encaixe_2011/diag_boca_r2_x_encaixe.jpg`.
- **Achado que bloqueia a etapa 2:** o centro da boca fica a **2,4–3,0 do chão** na pose de segurar (3,1–3,3 em repouso); as partes mordíveis de uma presa **caída** ficam a 0,3–1,0 do chão — para fechar a boca nelas a arcada de baixo teria de entrar no chão. Precisa de poses novas (cabeça baixa e/ou mordida de lado, cabeça girada como o crocodilo real) antes de ligar o encaixe ao agarrão e à finalização.

**20/11/2026 — Encaixe real da presa, ETAPA 2 (usuário: "Mordida de lado"). Ligado ao agarrão e à Mordida esmagadora; testado em Play. Aguarda avaliação.**
- **Poses de mordida de lado** (Blender, `scripts/anim_crocodilo.py`): `SegurarLadoE/D` e `EsmagarLadoE/D`, cada uma em `_Boca0/_Boca1` (8 clipes; 75 no manifesto). A cabeça gira ~79° pelo pescoço e desce; o vão fica na horizontal. Medido em Play, com a boca aberta: o centro do vão fica a **1,8 (E) / 1,4 (D)** do chão, contra 2,3 na pose normal. O lado E leva a boca para +X local (convenção giro180y).
- **Pegada real** (`studio/PoderesTeste.luau`, `pegar`/`fixarPegada`), no fecha_boca do agarrão e na finalização:
  1. Escolhe a região que cabe mais perto do centro do vão. A distância é medida em 3D a partir de um ponto fixo no corpo (`EncaixeBoca.CENTRO_LOCAL`/`CENTRO_LADO_E/D`). Região baixa (≤ 1,9 do chão) é medida com o eixo da mordida de lado.
  2. Põe a pose (normal / de lado / água) com a boca aberta.
  3. Ajusta o corpo do crocodilo para o centro do vão chegar na região. O limite é o deslocamento líquido: agarrão 1,5, finalização 3,0. A boca morde onde alcança: desliza no plano mediano e centraliza a espessura.
  4. Mede de novo no referencial real da boca.
  5. Resultado:
     - cabe → fecha até as arcadas encostarem (pesos do par) e prende a presa ao vão;
     - não cabe → **só a mordida de contato** (dano 10, sem prender nem esmagar);
     - fora do plano/alcance → **erra**.
  6. Se a região que cabe está fora de alcance, tenta a mais perto.
  7. Enquanto segura, revalida a cada 0,5 s (espessura × vão na faixa ocupada → penetração; solta se não couber mais) e registra a deriva.
- **Finalização:** escolhe a região preferindo Pescoço/Cabeça e se aproxima pondo o centro do vão da pose escolhida na região. Toca o par `MordidaEsmagadora`/`EsmagarLado` na abertura de contato. Só dá dano numa cravada se houver corpo entre as arcadas; se não couber, só morde e cancela. A presa selvagem toca a própria Morte (presa com esqueleto); a queda toca DescansoDeitado e o levantar toca Levantar (os bonecos de teste não têm esqueleto: tombam como antes).
- **`EncaixeBoca`:** a extensão agora é separada em trás (lado da dobradiça, que precisa entrar na faixa útil) e frente (pode sair pela ponta). Assim um focinho comprido de presa grande cabe.
- **Testes em Play** (presas de teste com partes e Humanoid, `studio/TesteEncaixe.luau`):

  | Caso | Situação | Resultado | Medidas |
  |---|---|---|---|
  | 1 | Filhote (tronco 1,0) | **CAPTURA** pelo tronco | α 22,8°, d 4,30; corrigiu 0,7; penetração máx **−0,01**; deriva 0,000 |
  | 2 | No limite (1,25) | CAPTURA | α 23,5°; penetração 0,00 |
  | 2b | Passa do limite (1,6 > vão 1,52) | **SÓ MORDIDA** | — |
  | 3 | Presa grande, focinho 0,95 | CAPTURA pelo focinho | extensão 6,9, o resto fica para fora da ponta |
  | 4 | Búfalo (3,0) | SÓ MORDIDA | — |
  | 5 | Oblíquo a 3,8 de lado / sob o pescoço | **ERRA** ("fora de alcance") | — |
  | 5c | Deitado com o pescoço 0,9 em pé | **MORDIDA DE LADO** (ladoE) | desvio lateral 0,03, vão 0,02 |
  | 6 | Água (filhote nadando) | CAPTURA em SegurarPresaAgua | — |
  | F1 | Finalização, pescoço 0,9 | CAPTURA de lado (ladoD), 2 cravadas, morre | penetração **0,08** nas cravadas |
  | F2 | Finalização, pescoço 2,2 | SÓ MORDIDA, vida 30→20, sem morte | — |

  Regressões:
  - PvP solta no prazo de 2,50 s, com imunidade de 8 s;
  - `cancelar` no meio solta na hora (a presa não se move depois);
  - presa removida → cancela;
  - a sustentação de 3,5 s foi mantida.
- **Vídeo** `review/encaixe_2011/Crocodilo_Encaixe_Presa_r1.mp4` (~93 s, 30 qps):
  - tomadas: presa inteira, frente, lado e perto do caso que cabe; frente e lado do que não cabe; presa grande pelo focinho; finalização geral, perto e "não cabe"; água sob a superfície;
  - repete em câmera lenta 0,5× a tomada de perto da pegada e a da finalização.
- **Imagens:** comparação `antes_depois_r2_x_encaixe.jpg` (r2 × agarrão e finalização novos), folhas em `pranchas/` e `still_cabe_lado.jpg` (presa semitransparente entre as arcadas).
- **No place:** `EncaixeBoca`, `PoderesTeste`, `ConfigPoderes_Teste` (`altura_lado`, `corrigir_*`, `revalidar`) e `TesteEncaixe` foram instalados. Backup em `ServerStorage.Crocodilo_ANTES_Encaixe2`; place local salvo; local = Studio (hash).
- **Limitações:**
  - A deriva é 0 por construção: a presa é presa ao referencial da boca, por isso esse número não prova nada visualmente.
  - Uma presa grande presa pelo focinho é levantada até ~0,5 (o crocodilo não abaixa a cabeça por IK).
  - Presas muito baixas (< ~1,2 de altura deitadas) ficam abaixo do vão da mordida de lado → erra.
  - Nos testes foram usados blocos de teste, não criaturas reais.
  - A tomada geral da finalização ficou mal enquadrada (a câmera ficou atrás do corpo do crocodilo).

**20/11/2026 — Encaixe r2: dentes cravados + arremesso.** O usuário aprovou a mordida da etapa 2 e pediu "enfincar mais os dentes" e "jogar a criatura presa mais pra longe". Respostas às perguntas:
- os dentes cravam ~0,4;
- a sacudida é de lado e a presa voa ~8 studs;
- a presa cai e levanta;
- no PvP o arremesso é mais curto.

Testado em Play. **APROVADO pelo usuário em 20/11.**
- **Dentes cravados** (`EncaixeBoca.avaliar(..., crava)`, `Agarrao.cravar = 0.4`):
  - as arcadas fecham até `espessura − 0,4`, com o corpo no centro do vão, então os dois lados cravam por igual;
  - medido: penetração 0,39–0,40 no agarrão (filhote, deitado, água) e 0,48 na finalização. Antes era −0,01 a 0,00.
  - A abertura de contato fica registrada em `alfaContato`, por exemplo 22,8° contato → 17,0° cravado.
- **Arremesso** (`PoderesTeste`: `arremessar`/`lancar`, `CFG.Arremesso`):
  1. O crocodilo dá uma sacudida de lado: o corpo e a cabeça giram 20° em 0,22 s, acelerando, com a presa ainda presa.
  2. Ele solta no pico. A sustentação continua em 3,5 s no total, porque a sacudida começa 0,22 s antes.
  3. A presa voa em arco (2,5 de altura, 0,7 s) até 8 studs, mais para o lado que para a frente, dando uma cambalhota.
  4. Ela fica caída 1,5 s, sem dano na queda, e levanta.
  - O lado segue a pose: lado E/D na mordida de lado; na boca normal é sorteado.
  - **PvP:** metade (4 studs, arco 1,2), sem cambalhota e sem queda. Solta aos 2,52 s do contato, com 8 s de imunidade.
  - **Água:** só solta, como antes (`Arremesso.agua = false`).
  - **Presa com física** (não ancorada): recebe velocidade balística no servidor. Isso não foi testado, porque os testes usaram só bonecos ancorados.
- **Testes (Play):**
  - filhote: cravou 0,39 e voou 8,0;
  - queda: levantou após 1,50 s;
  - PvP: 4,0, sem queda, imune;
  - deitado com mordida de lado: cravou 0,40 e voou 8,0 para E;
  - finalização F1: 2 cravadas, morte, penetração 0,48;
  - água: SoltarPresa sem arremesso.
- **Vídeo** em `review/encaixe_r2_2011/`: perto dos dentes, arremesso visto de cima, mordida de lado e PvP, com câmera lenta 0,35× das 3 primeiras tomadas.
- **No place:** backup `ServerStorage.Crocodilo_ANTES_Encaixe_r2`, módulos com hash conferido.
- **Limitação:** a sacudida é um giro do corpo inteiro em volta do pivô, não um clipe próprio de cabeça e pescoço. Um clipe `ArremessarPresa` E/D no Blender deixaria o movimento mais natural. **Resolvido no r3, abaixo.**

**20/11/2026 — Arremesso r3: clipes `ArremessarPresaE/D`.** Pedido do usuário: "Fazer os clipes". Escolhas dele: "Arma e chicoteia" e "corpo gira pouco, ~6°". Testado em Play. **APROVADO pelo usuário em 20/11.**
- **Clipe** (`scripts/anim_crocodilo.py`, `_arremessar`):
  - dura 1,0 s, em par `_Boca0`/`_Boca1`, com a boca na abertura da pegada até soltar;
  - parte do quadro 0 do SegurarPresa;
  - **arma:** a cabeça vai ~15° para o lado oposto, com o focinho um pouco baixo;
  - **chicoteia:** ~35° para o lado do arremesso, erguendo o focinho; o tronco da frente acompanha e a cauda contrapesa;
  - evento **solta em 0,44 s**: a boca abre 12° além do encaixe;
  - depois volta ao Repouso.
  - QA: IK 0,000, pé sem deslizar. Revisão no Blender: `review/arremesso_r3/prancha_clipe_E.jpg`.
  - **Sinal:** com lado +1 no Blender, a boca ia para −X local do jogo (medido em Play). Por isso o nome segue o jogo: `ArremessarPresaE` lança para +X, como `SegurarLadoE`.
- **Jogo** (`PoderesTeste`):
  1. O clipe começa 0,44 s antes do fim da sustentação, então o total continua 3,5 s.
  2. O corpo gira só `giro_clipe` = 6° durante a chicotada (0,30 → 0,44 s).
  3. No evento "solta", a presa é solta e lançada.
  4. O próprio clipe volta ao Repouso, sem tocar o SoltarPresa.
  - Sem o clipe no place, o código volta ao giro de 20° do r2.
- **Testes (Play):**
  - deitado: chicotada +3,47 em X, pousa em X 13,2, Caido;
  - filhote: E +3,22 / D −3,62, pousa a ~10,5 do eixo, Caido;
  - PvP: D −3,21, pousa a −6,5, sem queda, solta aos 2,50 s;
  - sustentação PvE: 3,07 s + 0,43 s = 3,50 s;
  - água: SoltarPresa, sem arremesso.
- **Vídeo:** `review/arremesso_r3/Crocodilo_ArremessarPresa_r3.mp4`, com frente, de cima, mordida de lado e PvP, e câmera lenta 0,35× das 3 primeiras tomadas. Captura a 15 qps e codificação em prioridade baixa.
- **No place:** backup `ServerStorage.Crocodilo_ANTES_Arremesso_r3`; 4 KFS em `Animacoes` com o marcador `solta`; place local salvo.

**20/11/2026 — Montaria no Roblox, primeira entrega: decisões do usuário (rodada de perguntas).**
- **Montar:** botão perto da sela ("Montar [E]", toque no celular). Sobe pelo lado em que está, com o clipe daquele lado; a mesma tecla desce.
- **Controle:** pela direção da câmera (WASD/analógico em relação à câmera; Shift corre). O crocodilo vira com peso, como no controlador do Lobo Ártico. Câmera atrás, livre no mouse.
- **Água:** montado, entra na água e nada sozinho na superfície, com o cavaleiro fora d'água. **Submersão montada bloqueada** até o criador decidir o mergulho com cavaleiro.
- **Poderes montado:** ficam para depois. A primeira entrega é só locomoção: montar, andar, correr, nadar e desmontar.

**20/11/2026 — Montaria no Roblox, primeira entrega: implementada e testada em Play no Crocodilo-testes. Base da r2, aprovada junto com ela em 20/11.**
- **Sela no corpo:**
  - Model separado `Teste_Crocodilo.Crocodilo_Sela`, com a sela já importada (Import 3D) alinhada pelo osso Raiz (erro 0,0000) e soldada ao corpo.
  - No cliente, cada osso da sela copia o osso animado do crocodilo, pelo mesmo método do Urso: ossos de mesmo nome no mesmo Model fariam a pele do crocodilo usar os da sela.
- **Assento e botão:**
  - assento invisível (`Assento_Sela`, Seat) no topo da sela (y 5,88), soldado ao corpo;
  - botão "Montar [E]" (ProximityPrompt, alcance 12).
- **Servidor** (`PoderesTeste`, seção MONTARIA; ligada pelo Script `MontariaCrocodilo_Servidor`):
  - **Montar:** confere fase, poder em uso, Submersão, distância e se o jogador já está sentado. O lado vem do X local do jogador (−X = E, clipe `Montar`; +X = D, `MontarDireita`). O servidor conduz o jogador numa curva até a sela durante o clipe (4 s) e depois o senta.
  - **Descer:** pela mesma tecla E (`Comando` "desmontar", só aceito do cavaleiro). Toca `Desmontar`/`DesmontarDireita` do lado da subida e conduz o jogador até o chão (3,6 s).
  - **Movimento:** a intenção (`Entrada`, ~15 Hz) é validada: só do cavaleiro, Vector3 finito, módulo ≤ 1. Pacote velho (> 0,6 s) solta o comando.
  - **Velocidades e giro (provisórios):**
    - andar 2,8 (clipe Andar a 1,5×); correr 8,75 (velocidade do próprio clipe);
    - nado 8 (Shift 1,3×); aceleração 5/4, frenagem 9;
    - giro 60/70/45/55°/s (parado/andar/correr/nado).
  - **Relevo:** sem chão ou com degrau > 2,5 à frente, ele para.
  - **Água funda (≥ 5):** toca EntradaAgua, nada na superfície (0,4 acima da altura de espreita) e, ao sair, toca SaidaAgua.
  - **Poderes e Submersão:** recusados enquanto montado ("poderes montado ficam para depois").
- **Cliente** (`MontariaCrocodilo_Cliente`):
  - sela seguindo os ossos;
  - direção pela câmera (Humanoid.MoveDirection; se faltar, WASD relativo à câmera, porque este place não tem PlayerModule);
  - Shift corre, E desce, pular fica desligado montado;
  - no celular, botões Correr (alterna) e Descer, e uma dica na tela.
  - Tem um gancho **só de teste**: os atributos `TESTE_MontariaDir`/`TESTE_MontariaCorrer` no jogador, usados no ensaio automático.
- **Correções durante o teste:**
  - ao montar em terra tocava SaidaAgua (o estado inicial da água não estava definido);
  - o Sentido de Vibração percebia o próprio cavaleiro (agora ele é ignorado).
- **Testes (Play, jogador R15 do Studio):**
  - montar pelo lado E: subindo em 0,4 s, montado em 3,8 s, Sit=true, painel de comandos na tela;
  - andar: 9,2 studs em 4 s; correr: 24,2 em 3 s; correndo, vira 90° à direita; soltar o comando: freia;
  - água funda: nada 24 studs em 4 s (rápido: 31,9 em 3 s); cavaleiro 2,9 acima da água; no raso volta a andar pelo fundo;
  - pacotes falsos (NaN, vetor de 500, texto): andou 0,00;
  - descer pela tecla: livre em 4,1 s, no chão do lado E, sem âncora;
  - montar pelo lado D: montado em 3,9 s;
  - cavaleiro morto montado: livre em 0,1 s e o botão volta.
- **Vídeo:** `review/montaria_2011/Crocodilo_Montaria_1aEntrega.mp4` (montar E, andar/correr/virar, nado, descer). A captura ficou em ~5 qps porque o PC estava ocupado.
- **No place:** backup `ServerStorage.Crocodilo_ANTES_Montaria` (módulos); place local salvo.
- **Não testado / limitações:**
  - dois jogadores reais (só existe um no Studio); jogador saindo do jogo (o código trata, mas não foi exercitado);
  - celular de verdade; câmera sem atravessar obstáculos (o script do jogo não está neste place);
  - o cavaleiro usa a pose padrão de sentado do Roblox (sem inércia, ao contrário do Urso);
  - a subida e a descida do jogador são uma curva conduzida, sem animação própria do personagem;
  - nas tomadas em terra aparece a placa de água de teste (só visual).

**20/11/2026 — Montaria r2: o cavaleiro igual ao do Blender** (usuário: "quero a montaria igual havíamos montado no blender"). Testada em Play. **APROVADA pelo usuário em 20/11.**
- **Fonte:** o cavaleiro de teste aprovado no Lote 5.
  - `scripts/exportar_cavaleiro.py` lê `CR_Crocodilo_Montaria_L5.blend` e grava `studio/cavaleiro/cavaleiro_L5.json`. Por quadro (15 qps), exporta o centro do LowerTorso no espaço do pivô do crocodilo e a rotação de cada parte R15.
  - Eixos: Blender (x, y, z) → Roblox (−x, z, y); a origem é o osso Raiz.
  - Conferência: reconstruindo as posições das 15 partes a partir dos dados, o erro em relação ao Blender é ≤ 0,001.
  - O módulo gerado `CavaleiroCrocodilo` (ReplicatedStorage, 98 KB) traz Montar, Desmontar, MontarDireita, DesmontarDireita e Sentado.
- **Servidor:**
  - subir e descer: a HRP percorre o caminho do Blender, sincronizada com o clipe do crocodilo, juntando 0,35 s a partir de onde o jogador estava;
  - o lado escolhe a ação;
  - ao sentar, a solda do assento é posta na pose sentada do Blender;
  - aceita as juntas antigas (Motor6D) e as novas (AnimationConstraint) do avatar.
- **Cliente** (todos os clientes, para quem está montando):
  - dobra as juntas R15 como no Blender, depois das animações do avatar (PreSimulation) — no RenderStepped elas eram sobrescritas;
  - montado, o cavaleiro inteiro acompanha a Coluna2 do crocodilo pela solda do assento (o Humanoid sentado zera a junta do quadril);
  - os ossos são procurados de novo até chegarem ao cliente (o place usa streaming: antes a sela e a coluna não eram achadas ao iniciar).
- **Testes (Play):**
  - montado: as 13 partes ficam com a rotação do Blender (erro 0°); pés a ±1,78–1,8 e altura 2,47–2,5 (Blender ±1,75, 2,45); cabeça em 6,0 (5,99);
  - subindo: o quadril segue o caminho (aos 3,2 s em (0, 3,4, −4,6), como no Blender);
  - descendo: a 2,4 s difere ~0,1 do Blender e termina de pé no chão;
  - lado D: pernas abertas iguais;
  - correndo montado: o quadril inclina até ~5,6° com a coluna; sela × coluna ≤ 0,28.
- **Diferença que fica:** as mãos podem ficar ~0,5–0,7 fora do lugar do Blender por causa das proporções do avatar (ombro a ±1 do centro do tronco, contra ±1,5 no boneco do Blender). As rotações são as mesmas.
- **Evidências:** vídeo `review/montaria_r2_2011/Crocodilo_Montaria_IgualBlender.mp4` (subir E, montado andando/correndo, descer E, subir D) e `prancha_montaria_r2.jpg`, ao lado de `blender_L5_referencia.png`.
- **No place:** backup `ServerStorage.Crocodilo_ANTES_Montaria_r2`; place local salvo.
- **Para a versão do jogo:** publicar a pose do cavaleiro como animação na conta do usuário. Hoje ela é aplicada direto nas juntas, o que serve só para teste.

### Montar e descer com realismo (08/12/2026) — APROVADO pelo usuário em 08/12 (itens 1–4: subida, descida, sincronização, demonstração)
- **Decisões do usuário:** na subida, pé no cotovelo da pata dianteira; na descida, escorrega pelo flanco.
- **Feito:**
  - coreografia r7 (`scripts/coreografia_cavaleiro.py` → `studio/CavaleiroCrocodilo.luau`);
  - ajuste ao chão inclinado: na duna o crocodilo inclina 20°; o cavaleiro começa e termina de pé no terreno real (servidor `ajusteChaoSrv` + cliente `giroChao`);
  - troca cruzada de 0,3 s no início da subida e no fim da descida;
  - pedido de descer durante a subida espera sentar (antes o corpo saltava 3,1 num quadro).
- **Medido no cliente B (servidor local, 2 clientes):**
  - giro máximo por quadro: descida 25,0–25,3°; subida 31–40° nas mãos e antebraços só no 1º 0,3 s;
  - solas: no fim da descida, 0,00–0,06 do chão; pé de apoio a 0,12–0,15 acima do apoio;
  - A×B: desvio médio 0,005–0,042;
  - interrupções: descer na subida, montar duas vezes, morrer na subida, descer durante a Cauda, crocodilo removido e recriado.
- **Pendências:**
  - pico de giro das mãos no início da subida;
  - deslize de 0,35 s do jogador até o ponto de partida (comportamento antigo; andar até o ponto mudaria o tempo — perguntar antes).
- **Evidências:** `review/realismo_0812/realismo_montar_descer_r1.mp4`, `criterios_realismo.txt`, `opiniao_codex_r1.txt`, pranchas em `review/realismo_0812/`.
- **Place:** mudanças só no Edit, sem salvar (nuvem v39). Backup dos scripts em `studio/versao_antes_Realismo_0812/`.
- **Refação r2 (decisão do usuário, 08/12):**
  - refazer mesmo com a r1 aprovada; a r1 fica como base;
  - aproximação: o jogador ANDA até o ponto de partida com a animação normal de andar (sem deslize) e depois sobe; a subida continua com 4,0 s.
  - Status (08/12): refação EXECUTADA e ENTREGUE (vídeo r2). **APROVADA por inteiro pelo usuário em 08/12: "Aprovo os 4" (itens 1–4).** Place SALVO na nuvem em 08/12 (versão 71 do Team Create, a pedido do usuário: "Salvar e commitar"); scripts e ficha commitados.
  - Pendência registrada (revisão automática do Codex, não decidida pelo usuário): se o aviso "pronto_montar" não chegar em 2,4 s, o servidor começa a subida de onde o jogador estiver (volta a juncão de 0,35 s). Não ocorreu nos testes (sempre "pronto"); caso de tempo esgotado NÃO testado. Opções: cancelar e liberar nova tentativa, ou manter.
  - Mudanças (feitas no Edit; a nuvem estava na v39 durante a refação; salvo depois da aprovação na versão 71; backup dos 3 scripts em `studio/versao_antes_Refacao_r2_0812/`):
    - cliente `MontariaCrocodilo_Cliente` (66 841 bytes, sha256 e784229c7c90…): aproximação ANDANDO (`Humanoid:Move` até 0,1 do ponto, colisão do crocodilo desligada só no cliente do cavaleiro até ancorar, vira no lugar e avisa `pronto_montar`); braços vão direto à pose de apoio nos primeiros 0,6 s (`bracoSubida`); FallingDown desligado enquanto o jogador é o cavaleiro (antes: na descida ancorada o Humanoid entrava em FallingDown em t=1,47 s e, solto, tombava e escorregava ~4,7 na duna);
    - servidor `PoderesTeste` (176 548 bytes, sha256 787220e205f9…): espera o `pronto_montar` (até 2,4 s) e a posição do cliente chegar, sem teletransporte, + 0,2 s parado; `chaoFirme` (o raio do chão acertava a Presa_Viva, que nasce em lugar aleatório: subida pela esquerda levantava 2,9); morte na subida solta NA HORA (`hum.Died`; antes só no fim do caminho, 2,5 s depois);
    - `CavaleiroCrocodilo` sem mudança (r7).
  - Medido (2 clientes no Studio, cliente B): giro máx. 24,6–25,3°/quadro, 0 quadros > 25,5 (r1: 31–40° nas mãos); entrada da subida corpo 0,00, pés 0,01, mãos 0,00–0,02; aproximação 0,95–1,07 s, resto 0,01–0,17; pé de apoio 0,12–0,15 acima, outro pé 0,01–0,02; solas no fim da descida 0,00–0,05; inclinação depois de soltar 0–3° (estado Running). A×B pelo relógio do servidor: mediana 0,02–0,03, máx. 0,144 por execução, atraso 0,00 s (morte: 0,77, corpo morto com física própria em cada cliente).
  - Interrupções (A = cavaleiro/controla, B = observador): descer na subida espera sentar; pedidos de montar repetidos ignorados; morte solta em 0,3 s (fase livre); descer na Cauda de Maré encerra o poder e desce; remover/recriar com sela recolocada. Depois de cada caso: raiz solta, 1 painel (86 elementos), sela presente, 1 PoderesTeste ativo (31 cópias de backup paradas no ServerStorage).
  - Evidências: `review/realismo_0812/r2/realismo_montar_descer_r2.mp4` (4:14; capítulos 0:00 Início da subida · 0:45.7 Descida · 1:37 Sincronização e interrupções · 3:05.1 Demonstração), `criterios_r2.txt`, `opiniao_codex_r2.txt` (a ferramenta marcou 1/3), medições em `r2/medicoes/`, brutos em `r2/brutos/`; tomadas descartadas (com o tombo / morte atrasada) em `r2/descartados_tombo/`.
  - Limites: Studio com 2 clientes no mesmo PC e emulador de celular (não é app publicado nem celular físico); grama decorativa desligada só no cliente B nas câmeras que seguem o cavaleiro.

## 6. Pendências
1. **Decisões do criador:**
   - ~~conflito do agarrão PvP~~ **decidido 19/11: Versão B** (prende, aliados soltam); números aprovados e protótipo com bonecos/jogador feitos;
   - **Soltar aliado só com armas** (usuário 19/11): depende da criação das espadas etc.; hoje o golpe é soco de teste;
   - elemento único;
   - lista final de passivas e ativas e seus efeitos;
   - **mergulho com cavaleiro** (sim/não; respiração, câmera, profundidade, segurança);
   - velocidades em terra e água; números (24.2 é só proposta);
   - duração do agarrão PvE: **3,5 s por enquanto** (usuário 16/11); tamanho máximo de presa;
   - cores dos 3 padrões; tamanhos por estágio;
   - **capacete aquático** exigido para montar (anotado 17/11, detalhar depois);
   - **depois do agarrão que neutraliza:** selvagem/sem cavaleiro decide sozinho: oponente próximo → leva o corpo embora; senão → come; roubo = outro animal (IA ou montado) pegar o corpo para comer (17/11). Faltam raio, destino, tempo de comer e o caso montado.
2. **Modelo:** escolher a base (V2 ou V5) e revisar contra o painel 03; boca/dentes/língua; custo da V5 (56 mil tris) precisa de LOD.
3. **Estágios:** só existe o Adulto. Faltam Bebê, Jovem, Pré-adulto, Ancião e ovo.
4. **Roblox:** importar (Import 3D manual), conferir escala, pés no chão, superfície da água (corpo meio submerso), SurfaceAppearance e FPS. Publicar animações exige a conta do usuário.
5. **Animações:** auditadas só numericamente. GuardarNinho com ajustes. Seguir `padrao-movimento-criaturas` (cauda em onda base→ponta, ondulação lateral no nado, antecipação→contato→recuperação nos ataques).
6. **Sistemas (não iniciados):** IA selvagem (território, emboscada submersa, toca, descanso na margem), companheiro domesticado, montaria anfíbia (troca terra↔água), sons (rugido grave, sibilo, batida de mandíbula, respingos), VFX (bolhas, ondulações, ondas da cauda). Tudo com validação no servidor; agarrão com autoridade do servidor e regra PvP/PvE separada.

## 7. Próximos passos sugeridos (aguardam aprovação)
1. ~~Pedir a decisão do agarrão PvP~~ (decidido 19/11: Versão B). Próximo: proposta de números do agarrão PvP (duração, resistência a controle repetido, como os aliados soltam) para aprovação; depois elemento único + kit (passiva + ativas).
2. **Revisar V2 × V5** com prancha lado a lado com o painel 03 (só leitura e renders no Blender) e listar correções (boca, mandíbula, patas espalhadas, osteodermos).
3. **Teste de importação num place vazio local** (sem tocar no mapa): escala 5–7 de ombro, nado na linha d'água, Mergulho/Emersão.
4. **Só depois:** clipes refinados, sons, IA selvagem e montaria terra/água. Um sistema por vez; mergulho montado só depois de definido pelo criador.

### Painel de teste para o usuário — 20/11/2026 (só no place de teste)
- Pedido do usuário: "libere tudo, quero testar os poderes e a montaria, e deixe uma criatura viva".
- `PainelCrocodilo_Servidor` (ServerScriptService) + `PainelCrocodilo_Cliente` (StarterPlayerScripts), fontes em `studio/`.
  - Botões/teclas: 1 Mordida de Agarrão (vira para a presa mais perto, até 18 studs), 2 Emboscada, 3 Submersão, 4 Cauda de Maré, R virar para a presa, X cancelar, "Bonecos de pé", "Ir ao crocodilo".
  - O servidor valida a ação e recusa poderes com cavaleiro (poderes montado ainda não decididos).
  - O jogador nasce ao lado do crocodilo; o primeiro jogador vira `DonoUserId` (Sentido de Vibração).
- `Presa_Viva`: criatura de teste (caixa marrom de quatro patas, 100 de vida, `BonecoTeste`) que passeia na terra em frente ao crocodilo e renasce 6 s depois de morrer.
- Conferido em Play curto: painel aparece, Cauda de Maré e Agarrão disparam pelo painel, a presa anda. Teste completo é do usuário.

### Mordida mais natural — 20/11/2026 (decisões do usuário) — **APROVADA pelo usuário em 20/11**
- Pedido: "quando usa mordida de agarrão a presa sumiu, evaporou; com o alvo em pé o crocodilo vira muito a cabeça e o corpo todo; quero um movimento mais natural e real".
- Causas medidas em Play:
  - a `Presa_Viva` tinha física e o corpo do crocodilo, ao se ajustar na mordida ou girar, a empurrava/arremessava;
  - em terra a mordida usava sempre a varrida lateral (cabeça ~35° para o lado);
  - o painel virava o corpo de uma vez (estalo).
- Decisões do usuário (20/11): **bote frontal curto** com a presa à frente; **gira devagar com as patas** quando ela está fora da frente; **alvo em pé = morde a parte baixa e puxa**.
- Implementado (números PROVISÓRIOS em `ConfigPoderes_Teste.Agarrao`):
  - `cone_frontal = 20`: até 20° = clipe `Mordida` (abre, avança reto, impulso do corpo; contato no estalo, `estalo_frontal = 0.38` s; alcance +`bote_frontal = 0.9`); acima = varrida lateral;
  - `M.virarPara(alvo, tol)`: gira a `virar_vel = 45`°/s com `VirarEsquerda/Direita`; o painel vira antes se a presa passar de `cone_virar = 30`°;
  - `peso_alto = 3` em `EncaixeBoca.escolher`: cada stud acima da faixa baixa custa 3 studs → escolhe perna/pata;
  - painel: presa firme (ancorada) enquanto o crocodilo ataca ou gira perto, presa na boca ou caída; volta a andar 0,4 s depois.
- Testes em Play curto: presa a 60° → virou 52° em 1,2 s, bote frontal, mordeu a Pata1, a presa não se mexeu (HP 100→90); boneco em pé → virou 41° em 0,9 s, bote frontal, região baixa (pose de lado). Sem vídeo (pedido de não pesar o PC).

### Poderes montado — decisões do usuário 23/11/2026 (antes de construir)
- Pedido: "quero usar os poderes montado".
- **Controle:** teclas 1-4 + botões na tela (celular), só enquanto montado.
- **Alvo:** a presa mais perto no **cone à frente do corpo**; o cavaleiro mira virando o crocodilo.
- **Submersão montada = mergulho raso:** afunda só até olhos/costas na linha d'água; o cavaleiro fica com tronco e cabeça fora; sem oxigênio por enquanto. (Mergulho completo com cavaleiro e capacete aquático continuam pendentes.)
- **Movimento:** a Mordida sai como camada sobre o andar (atacar em movimento); Emboscada, Cauda e Submersão assumem o corpo e o controle volta no fim.
- Números: PROVISÓRIOS.
- **23/11 — implementado no piloto e testado em Play curto (aguarda avaliação do usuário):**
  - `TestePlayCrocodilo`: modo `parcial` (cópia dos clipes só com cabeça/pescoço/boca/olhos, Action) + camada de locomoção própria (`loco`, prioridade Movement) — a mordida toca por cima do andar.
  - `PoderesTeste`: `M.poderMontado(plr, nome)` pelo remoto `Crocodilo_Montaria.Comando` ("poder", nome), validado no servidor (só o cavaleiro montado, sem outro poder, recarga 0,3 s).
    - Mordida: presa no cone (`poder_cone = 25`° por lado, `poder_alcance = 12`, vértice `poder_recuo = 6` atrás da cabeça); o bote sai quando ela entra em `mordida_alcance = 3` da boca dentro de `mordida_janela = 1,5` s; senão morde o vazio. A locomoção só segura o corpo durante a pegada e a sacudida/arremesso.
    - Emboscada, Cauda e Submersão: assumem o corpo (`mont.corpo`), clipes inteiros; o controle volta ao terminar.
    - Submersão montada = rasa: `ySubmerso` montado = nado montado − `raso_montado = 0,8`; volta à superfície a `subida_agua = 3` studs/s.
  - Cliente: barra de 4 botões + teclas 1-4 só montado, aviso do servidor na tela; o painel de teste ignora as teclas quando você é o cavaleiro.
  - Testes: montou pelo lado E; Mordida andando acertou a Pata4 (HP 100→90) com o crocodilo seguindo em frente (parou ~0,4 s na pegada); fora do alcance = mordida no vazio; Cauda de Maré em terra montado → controle de volta em 1,5 s; Submersão rasa no Canal: pivô 18,27→17,47, quadril do cavaleiro 1,9 acima da água e cabeça 3,5 acima, deslocou 42 studs e emergiu; Emboscada fora da janela recusada (esperado). Cavaleiro sentado o tempo todo.
  - Não testado: Emboscada montada dentro da janela (salto com cavaleiro), pegada completa + arremesso montado, celular, dois jogadores, vídeo.

### Lago real de teste — 24/11/2026 (só no place de teste)
- Usuário: "não consigo testar direito nesta água". Causa: a `Agua_Teste` em volta do crocodilo era só uma placa de enfeite (os poderes mediam "fora da água"); a água real era só o Canal ao sul (estreito, 20 de fundo, paredes retas).
- Decisão do usuário (24/11): **lago real no lugar da placa, fundura média ~12**.
- Feito no `Crocodilo-testes.rbxl`: lago de terreno (água real) elíptico 80 × 90 centrado em (−300, −305), fundo 12 no meio (placa base), margens em rampa de lama, **prainha rasa de areia ao norte** e barranco de terra/grama por fora (o chão do place é a placa plana, então o lago fica dentro de um barranco baixo de 13).
  - Crocodilo começa na prainha (−300, −264), de frente para a água; sela junto (mesmo encaixe).
  - Boneco_Perto e Boneco_Longe boiando na água (y 13); Boneco_Cauda e Boneco_ForaCauda na margem; `PosicaoInicial` atualizada.
  - `Presa_Viva` passeia na terra firme atrás da prainha (centro (−300, −242), raio 14), com altura do chão por raio.
  - Placa `Agua_Teste`, terreno anterior da área e posições antigas guardados em `ServerStorage.Crocodilo_ANTES_Lago`.
- Teste em Play curto: montado, andou para a frente e entrou na água ("ENTROU NA AGUA", superfície 12, fundo 0); Submersão rasa → mergulhou, avançou 11,8 studs e emergiu; Emboscada logo depois → saiu da água com o cavaleiro sentado e o controle voltou.

### Poderes não pegavam nos bonecos — correção 26/11/2026
- Usuário: "a mordida não está funcionando nos bonecos, os poderes não estão pegando nos bonecos".
- Causas (log do Play do usuário):
  - **"Bonecos de pé"** usava o atributo `PosicaoInicial`, que nos 4 bonecos do Canal estava errado (−300, 2, −314): o botão os mandou para o **fundo do lago**, 10 studs debaixo d'água;
  - o **Boneco_Perto flutuava 8 studs acima do fundo raso** (y 13): a boca do crocodilo passava por baixo ("fora do vão 4,4");
  - com o alvo **colado no focinho/de lado**, a pegada completa não encaixava e a mordida não dava dano nenhum (`erro_alcance`).
- Correções:
  - painel: "Bonecos de pé" volta cada boneco para onde estava no início do teste; `PosicaoInicial` de todos os bonecos regravado em Edit;
  - Boneco_Perto **em pé no fundo raso** (−300, 9,6, −278; metade fora d'água); Boneco_Longe **boiando com o centro na linha d'água** (y 12);
  - `PoderesTeste`: **mordida de contato** — se a pegada não encaixa mas a boca está a até `contato_raio = 2,5` [PROVISÓRIO] da superfície do corpo do alvo, conta como mordida (dano de contato, sem prender).
- Teste em Play curto (montado): Boneco_Perto (raso) → mordida de contato a 1,88 da boca, HP 100→90; Boneco_Longe (fundo) → bote aquático, contato 0,00, HP 100→90; Cauda de Maré em terra acertou Boneco_Cauda (−20) e a onda pegou a Presa_Viva; "Bonecos de pé" manteve os 8 bonecos nos lugares.

### Correção de todos os poderes + teste jogável — 26/11/2026 (pedido do usuário: "nenhuma funciona corretamente")
Place: `Documents/RPG_Roblox/BACKUPS/Crocodilo-testes.rbxl` (local, salvo). Cópia anterior: `Crocodilo-testes_ANTES_CorrecaoPoderes_2026-11-26.rbxl` + `ServerStorage.Crocodilo_ANTES_CorrecaoPoderes` (scripts antigos). Código instalado = código local (hashes conferidos). Nada commitado.

**Causas encontradas (reproduzidas no log do Play do usuário e em Play próprio):**
1. Mordida e Emboscada davam dano **sem os dentes encostarem**: o contato era medido do meio da boca até a caixa do alvo (2,5) e, na Emboscada, num ponto fixo 15,5 à frente com raio 4,5 (log do usuário: "dano 24 a 3,7 da superfície").
2. **Emboscada pousava no FUNDO do lago** (altura do chão ignorando a água): crocodilo e cavaleiro afundavam. Não havia validação de alvo nem de margem/obstáculo.
3. **Raios de água/chão batiam no chapéu do cavaleiro** (4–5 studs à frente do pivô): Emboscada montada recusada como "margem íngreme" e Submersão montada parando cedo ("fundo acaba", 6,7 studs).
4. **Emboscada "ocupada"** logo após a emersão: a Submersão continuava ativa ~0,9 s depois de o crocodilo aparecer, e a janela só abria no fim.
5. Soltura sem pegada levava a presa a **y 2,5 fixo** (dentro do fundo do lago). Após o bote na água, o crocodilo ficava **boiando 3 acima** da espreita. Presa solta na água ficava 0,5 acima da superfície.
6. O painel media a "cabeça" a 7 studs do pivô (real: 16). O Boneco_Perto ficava **embaixo do pescoço**. "Bonecos de pé" usava `PosicaoInicial` errado (os bonecos do Canal iam para o fundo do lago). Nenhum alvo **cabia** na boca, então a captura era impossível de testar.
7. Erro meu nesta sessão: um parêntese no painel quebrou o script (corrigido). A checagem de sintaxe passa a usar `luau-lsp analyze --platform=standard`.

**Correções (PoderesTeste / EncaixeBoca / Config / Painel):**
- `bocaNoCorpo`: contato medido nos **ossos reais** da boca (superfície do corpo dentro do vão entre as arcadas, d 2,5–5,5).
  - Quando a pegada não encaixa, o corpo se ajusta em passos curtos (`encostarBoca`, sem estalo, para em terreno no caminho).
  - Só dá **mordida simples** se os dentes encostarem (`contato_raio = 0,3` [PROVISÓRIO]); senão, erro sem dano.
- A pegada tenta a **2ª região que cabe** antes de desistir.
  - `EncaixeBoca.escolher` aceita lista de exclusão.
  - Partes com atributo `NaoMorder` (apoios de boneco) não viram região.
- **Emboscada**:
  - valida o alvo no cone de 30° a até 12 do focinho;
  - o salto tem o comprimento que leva os dentes ao corpo, com pouso na **superfície** em água funda;
  - degrau > 3 = "margem íngreme" e terreno no caminho = "obstáculo" (recusa clara);
  - mordida no marcador `morde` do pouso, medida nos dentes (`contato_boca = 0,5`);
  - sai **direto da emersão** da Submersão (a janela abre na emersão visível).
- `ignorarMedicao`: as medições de água/chão ignoram o crocodilo, as presas, a sela e todos os personagens.
- `M.cancelar` na água volta à altura de espreita. A soltura usa o chão real. Presa solta em água funda volta a boiar.
- Escamas: sem recuo quando montado (brigava com a locomoção).
- Painel (sem cavaleiro):
  - cabeça real; presa escolhida pela distância ao corpo;
  - **gira com as patas até alinhar** (≤2°) e **anda com as patas** (`M.aproximarPara`, Andar/Nado) até a região da pegada ficar ≤0,3 à frente do centro da boca da pose;
  - botões novos: **Crocodilo: prainha**, **Crocodilo: água** e **Golpear o crocodilo (Escamas)**.
- Place:
  - o crocodilo começa na prainha (−300, −250);
  - Boneco_Perto em pé no raso (−300, −274); Boneco_Longe boiando (−300, −326);
  - **Presa_Pequena_Terra** (4 patas, corpo a 2,1 do chão, cabe) e **Presa_Pequena_Agua** (boiando, cabe);
  - a Presa_Viva passeia a oeste (−338, −236).

**Testes em Play** (fluxo: remotos dos botões do painel e da barra/teclas 1–4 montado; cliques/teclas físicas não simulados):

| Poder | Entrada | Pré-condição | Esperado | Resultado |
|---|---|---|---|---|
| Mordida (sem cav.) | painel 1 | boneco grande no raso, 8 à frente | anda, encosta, mordida simples | andou 6,3; dentes 0,23; 100→90 ✔ |
| Agarrão terra (sem cav.) | painel 1 | presa pequena a 36° | gira, anda, captura, segura, arremessa | giro 36° em 0,8 s; andou 8,1; captura (crava 0,29); 3,07 s; arremesso 8,0; queda e levanta ✔ |
| Agarrão água (sem cav.) | painel 1 | presa pequena boiando | bote aquático, captura, SoltarPresa | captura d 5,06; 3,52 s; solta no marcador ✔ |
| Agarrão: cancelar | X na pegada | presa presa | solta limpo, reativa | solto (painel); 2ª captura + arremesso ✔ |
| Agarrão: alvo morre | vida 0 na pegada | presa presa | solta, sem estado preso | `alvo_removido_ou_derrotado`; volta à espreita; olhar liberado; Cauda seguinte ok ✔ |
| Emboscada (sem cav.) | painel 2 | em terra | recusa clara | `fora_da_agua` ✔ |
| Emboscada (sem cav.) | painel 2 | presa a 14 do focinho | recusa (fora de alcance) | `sem_alvo` ✔ |
| Emboscada (sem cav.) | painel 2 | raso, presa a 5,4 | salto, pouso na superfície, mordida nos dentes | salto 4,8; dentes 0,42; dano 24; queda ✔ |
| Submersão (sem cav.) | painel 3 | 8,3 de fundo | recusa | `raso_insuficiente` (precisa 10,7) ✔ |
| Submersão (sem cav.) | painel 3 | centro, sem presa | espreita → mergulho → avança → emerge | 16 studs, volta à espreita ✔ |
| Submersão + bote | painel 3 | presa à frente | detecta e morde | bote, mordida 100→90, volta à espreita ✔ |
| Cauda (sem cav.) | painel 4 ×2 rápido | bonecos: caminho, onda, fora | 1 execução; golpe direto / onda / nada | 1 só; direto 0,27 (20); onda 5,5 e 19,7 (12); fora a 34: nada ✔ |
| Mordida andando (montado) | 1 ×2 rápido | andando, boneco à frente | continua andando; mordida | "aguarde" na 2ª; dentes 0,06; 100→90 ✔ |
| Cauda + descer (montado) | 4 e E | em terra | poder para antes do impacto, desce limpo | sem dano fantasma; desceu; livre ✔ |
| Submersão rasa + Emboscada (montado) | 3, e 2 na emersão | lago, presa à frente | rasa, emboscada na emersão, cavaleiro fora d'água | 15,7 studs; cabeça do cavaleiro a 15,5 (água 12); salto 10,3 na superfície; dentes 0,00; dano 40; queda; controle volta ✔ |
| Escamas | botão Golpear | — | físico −15%, uma vez | 20→17 físico; 20→20 não físico ✔ |
| Vibração | — | presa se mexendo | percebe e mostra ao dono | log "VIBRACAO (agua, raio 40)" ✔ (cliente não filmado) |
| Bonecos de pé | botão | partida nova | todos no lugar | 8 bonecos nos lugares ✔ |

- **Vídeo** (tempo real, 15 qps, câmera de jogo + closes): `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/correcao_2611/Crocodilo_Poderes_Corrigidos_2611.mp4` (88 s), mais `prancha_quadros.jpg`.
  - Mostra: captura em terra com arremesso, recusa da Emboscada em terra, captura na água (close), Cauda com golpe direto e onda, Mordida andando montado, e Submersão rasa + Emboscada na emersão montado.
  - Para isolar o alvo de cada tomada, os outros bonecos foram desligados por atributo, só no Play.
- **Não testado:**
  - segundo cliente/rede (a rejeição de comando indevido está só no código: só o cavaleiro);
  - celular e FPS;
  - Giro encadeado (removido do contrato em 19/11);
  - Mordida Esmagadora/finalização (crocodilo de dono poupa);
  - soltar aliado em PvP;
  - remoção do crocodilo durante um poder;
  - obstáculo de terreno real no caminho da Emboscada (lógica pronta, sem cenário de teste).

### Decisões do usuário — 27/11/2026
- **Escape do agarrão no PvE = tempo por porte** (determinístico, sem sorteio): presa pequena fica os 3,5 s; média escapa em 2,5 s; grande (porte do crocodilo) escapa em 1,5 s se debatendo; colossal = só mordida no membro. Números PROVISÓRIOS.
- **Submersão rasa montada = bote automático** ao detectar presa à frente (igual ao sem cavaleiro).

### Captura, escape por porte e encostas — 27/11/2026 (pedido do usuário: "Submersão não agarra", "Agarrão não mantém", "movimento duro", "flutua ao descer")
Place: `Documents/RPG_Roblox/BACKUPS/Crocodilo-testes.rbxl` (local, salvo). Cópia anterior: `Crocodilo-testes_ANTES_Encostas_2026-11-27.rbxl` + `ServerStorage.Crocodilo_ANTES_Encostas` (scripts antigos). Código instalado = código local (hashes conferidos). Nada commitado.

**Reprodução e causas:**
- **"Submersão/Agarrão não agarram":** no log do Play do usuário, todas as tentativas foram em **alvos que não cabem na boca** (bonecos grandes, presa viva), que por regra só levam mordida simples. Com a presa pequena, a Submersão sem cavaleiro já chegava a capturar e sustentar 3,50 s.
  - Falha real 1: a Emboscada a partir do raso pousava no fundo e a boca ficava 0,86 abaixo da presa que boia (errava).
  - Falha real 2: a pegada só tentava 1 região que cabe.
  - Falha real 3 (introduzida pela correção das encostas e corrigida): em terra, a altura da boca não era corrigida quando o corpo inclinava na encosta.
- **Tempo de pegada:** conta a partir do CONTATO; terra = 3,07 s segurando + sacudida, soltando aos 3,50 s; água = 3,50 s e solta no marcador. Não havia escape por porte no PvE (contrato pendente).
- **"Flutua ao descer":** a montaria usava um raio só no centro e o corpo sempre na horizontal.
  - Antes (módulo antigo, medido nesta pista): o crocodilo não subia a rampa de 20°; pivô travado em y 2,87; patas até 5,1 studs dentro do chão; empacou em x −227.
  - Na descida, as patas da frente ficavam no ar e as de trás dentro do chão.

**Decisões do usuário (27/11):** escape no PvE = **tempo por porte**; Submersão rasa montada = **bote automático**.

**Correções:**
- `PoderesTeste`:
  - escape por porte na sustentação (`escape_porte = {medio 2,5, grande 1,5}`, pequeno fica 3,5, sem sorteio); a presa **se debate** na boca quando vai escapar; log da causa da soltura;
  - 2ª região que cabe;
  - em terra a pegada corrige a altura da boca **arfando o corpo em torno das patas** (até 8°);
  - na Emboscada, encosta a boca antes de medir se pousou a menos de 1,5 do corpo.
- **Apoio no terreno** (`apoioTerreno`/`alturaPivo`, montado e aproximação do painel):
  - amostra o chão sob as 4 patas (posições medidas no rig), com arfagem/rolagem do plano das patas (máx. 35°/25°) suavizadas;
  - a altura usa a inclinação aplicada (nenhuma pata abaixo do chão);
  - parede = o chão sob uma pata da frente salta mais de 2,6 num passo;
  - precipício = par de patas sem apoio (mais de 8 abaixo): o corpo fica pelo par apoiado;
  - sem apoio = **queda com gravidade** (120 studs/s²); atributo `EstadoChao` terra/agua/queda.
- `PatasNoChao_Cliente` (novo, StarterPlayerScripts): depois do Animator, cada perna sobe/desce pela diferença entre o chão real sob o pé e a altura do pé, preservando a passada; limite ±2,2; desligado na água/submerso/no ar e a mais de 160 studs da câmera.
- Painel: botões **Porte das presas pequenas** (pequeno → médio → grande) e **Crocodilo: encostas**; mensagem montado atualizada.
- Place: **pista de encostas** (terreno liso) a leste do lago, em x −236…−148 e z −312…−248.
  - Faixa A (z ≈ −256): rampa de 20°, crista em 12,4, descida de 34°, plano e degrau de 1 stud (bloco `Pista_Encostas.Degrau_1stud`).
  - Faixa B (z ≈ −300): crista até a beira, com queda de 11,5.

**Testes em Play** (fluxo: remotos dos botões do painel e da barra/teclas 1–4 montado):

| Caso | Resultado |
|---|---|
| Submersão (3), presa pequena | detecta → bote → captura (crava 0,40) → **3,50 s** → SoltarPresa no marcador; presa volta a boiar ✔ |
| Submersão, alvo grande | mordida simples, sem prender ✔ |
| Agarrão terra, porte pequeno | captura na encosta da prainha; segura 3,07 s + sacudida, solta aos **3,50 s** (arremesso 8) ✔ |
| Agarrão terra, porte **médio** | se debate e **escapa aos 2,52 s** ✔ |
| Submersão, porte **grande** | captura e **escapa aos 1,52 s** ✔ |
| Montado na pista A, andando (pé-solo do osso; plano = 0,76–1,25) | rampa, crista, descida e degrau: **0,5–1,4**; transições côncavas (pé da rampa e fim da descida): **−1,1…+2,9 por <1 s** ✔ com limitação |
| Faixa B, beira de queda | nivela, cai 8 com gravidade (~0,3 s), pousa, cavaleiro sentado ✔ |
| Mordida (1) e Cauda (4) no meio da descida | mordida no vazio sem parar; Cauda segura o corpo no chão (sem congelar no ar) e a locomoção volta sem estalo ✔ |
| Margem do lago montado | terra → água ("ENTROU NA AGUA") → terra ("SAIU DA AGUA"); altura de nado não fica em terra ✔ |
| Botões novos | porte alterna 3 estados; "Crocodilo: encostas" posiciona no início da pista ✔ |

- **Vídeo** (tempo real, painel de depuração temporário com cronômetro da pegada, pé-solo, inclinação, velocidade, estado, e marcadores amarelos/verdes nas patas/chão): `review/correcao_2711/Crocodilo_Captura_Escape_Encostas_2711.mp4` (~2 min 45 s) + `prancha_quadros.jpg`.
- **Limitações:**
  - nas transições côncavas o corpo rígido ainda deixa uma pata até ~2,9 acima ou ~1,1 abaixo por menos de 1 s (a adaptação de pernas é deslocamento, não IK de 2 ossos);
  - ~0,8 stud de salto no instante em que a borda é detectada;
  - o sem cavaleiro só usa o apoio na aproximação do painel (não há IA de locomoção livre);
  - celular, rede com 2 jogadores e FPS não testados;
  - comparação lado a lado com a referência não feita (nenhuma pose/deformação de modelo mudou; só altura/inclinação do corpo e deslocamento das pernas).

### Submersão guiada pela câmera (montado) — 28/11/2026
- Pedido do usuário: "deixe a movimentação da câmera na submersão livre, para que o usuário possa direcionar o crocodilo".
- Antes: a aproximação submersa seguia sempre reta, para onde o crocodilo apontava ao mergulhar.
- Agora (montado): durante a aproximação submersa o rumo segue o cavaleiro.
  - Com WASD, vale a direção relativa à câmera; sem tecla, o crocodilo vai para onde a câmera olha.
  - Gira a `giro_nado` = 55°/s, sem estalo.
  - O cliente da montaria manda o rumo da câmera junto com a entrada (15 Hz); o servidor valida e só usa entrada recente (< 0,5 s).
  - Sem cavaleiro (painel), a aproximação continua reta.
- Teste em Play (montado, centro do lago, câmera apontada 73° à esquerda): o rumo foi de 0° a 71° em ~1,2 s e o trajeto curvou. A aproximação parou depois de 12,8 studs por "fundo acaba à frente", porque a parte de 12 de fundo do lago é pequena.
- Observação: a Submersão exige 10,7 de fundura mesmo montada (regra antiga); no lago de teste só o centro tem isso.
- **28/11 — fundura reduzida (usuário: "Sim, reduzir"):** a Submersão **rasa montada** passa a exigir **6,4** de fundura, em vez de 10,7.
  - O valor sai do próprio corpo: olhos 5,0 − nado 0,4 + mergulho raso 0,8 + folga do fundo 1,0.
  - Vale para a recusa inicial e para o "fundo acaba à frente" durante a aproximação.
  - Sem cavaleiro continua 10,7 (mergulho completo); a regra "raso" da Emboscada não mudou.
  - Teste em Play (montado, 7,2 de fundura, antes recusado): mergulhou, avançou 19 studs curvando até 59° (rumo da câmera), parou antes da margem e devolveu o controle; cabeça do cavaleiro ~3,5 acima da água.

### Vídeo "teste de tudo" — 28/11/2026 (pedido do usuário: "faça um vídeo testando tudo")
Nenhum código mudou. Gravado em Play no `Crocodilo-testes.rbxl` pelo fluxo real (remotos do painel e da barra 1–4 montado; montar pelo ProximityPrompt). Só durante o Play, para isolar o alvo de cada tomada, os outros bonecos tiveram o atributo `BonecoTeste` desligado, e o Boneco_Longe foi movido. 15 qps, ffmpeg em 1 thread, quadros brutos apagados.
- Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/teste_tudo_2811/Crocodilo_Teste_Tudo_2811.mp4` (3 min 11 s, 21 tomadas, títulos numerados) + `prancha_quadros.jpg`.
- Confirmado no log:
  - Agarrão em terra: captura 3,07 s + arremesso de 8 (pegada solta aos 3,50 s);
  - porte médio escapa aos 2,50 s;
  - alvo grande: só mordida;
  - Submersão: captura de 3,50 s, e o porte grande escapa aos 1,50 s;
  - Emboscada recusada em terra (`fora_da_agua`) e em água funda (`fora_da_janela`);
  - Cauda: golpe direto 20 e onda 8;
  - Escamas: 20→17 / 20→20;
  - montar e descer;
  - Mordida andando montado: 1 dano;
  - Cauda montado: onda de 8;
  - encostas, e queda de 8 com cavaleiro sentado;
  - margem terra→água;
  - Submersão guiada: curva de 42°;
  - bote automático na Submersão rasa;
  - Emboscada no raso com presa boiando: dentes 0,43, dano 24.
- **Achados (não corrigidos; aguardam decisão):**
  1. **Emboscada na emersão quase inalcançável com presa à frente.** A Submersão detecta a presa a 12 da cabeça (o focinho fica a 16 do pivô) e dá o bote automático. A Emboscada pede a presa a até 12 do focinho, medidos até a superfície do corpo. A faixa que sobra é só a espessura do alvo (~0,5–1 stud): em 4 tentativas, deu `sem_alvo` ou o bote automático tomou a vez.
  2. **Emboscada no raso contra presa na praia (mais alta que a água): o salto pousa na superfície e os dentes não chegam** (ficaram a 2,97; sem dano).
  3. Com a câmera livre, a Submersão montada segue a câmera. Uma câmera de lado vira o crocodilo para a margem, o que é esperado, mas pede atenção do jogador.
  4. 2º toque rápido na Mordida montada: a mensagem é "cancelado" em vez de "aguarde". O comportamento está certo (um só dano).
- Não filmado: Emboscada sem cavaleiro no raso (o painel não tem botão para pôr o crocodilo no raso); celular, rede e FPS.

### Auditoria do vídeo "teste de tudo" + correções — 27/11/2026 (pedido colado do usuário "Crocodilo — auditoria do último vídeo e correções")
**Datas:** pelo relógio do PC, as entradas marcadas "28/11" nesta ficha (Submersão guiada, fundura 6,4 e vídeo `review/teste_tudo_2811/`) foram feitas em 27/11; o vídeo tem data de modificação 27/11 09:58. Os rótulos antigos ficam como estão; esta nota os corrige.
Place: `Documents/RPG_Roblox/BACKUPS/Crocodilo-testes.rbxl` (local, salvo). Cópia anterior: `Crocodilo-testes_ANTES_Auditoria_2026-11-27.rbxl` + `ServerStorage.Crocodilo_ANTES_Auditoria` (PoderesTeste, ConfigPoderes_Teste, painel servidor/cliente). M0: o código instalado era igual ao local (hashes). Código instalado = código local (hashes conferidos). Nada commitado.

**Decisão do usuário (27/11):** na Submersão, a **tecla 2 vence**. A Emboscada apertada antes da emersão fica guardada e sai no lugar do bote automático; sem apertar, o bote automático continua.

**Causas e correções:**
1. **Emboscada após a Submersão:**
   - Causa: apertar 2 submerso dava "ocupado" e a entrada se perdia. Além disso, o bote automático (presa a até 12 da cabeça) e a Emboscada (12 do focinho, que fica no mesmo ponto) disputavam a mesma presa.
   - Correção: `giroEmboscada` guarda o pedido (`est.embPedida`). Na presa detectada, sai a Emboscada no lugar do bote (se ela recusar, sai o bote). Na emersão sem presa, tenta e avisa.
   - O montado aceita a tecla durante a Submersão.
2. **Emboscada contra presa mais alta (margem):**
   - Causa: o pouso ficava sempre na superfície e na horizontal (dentes a 2,97, sem dano).
   - Correção: antes do salto, procura a arfagem (0–25°) que leva a ponta do focinho mais perto do corpo, com as 4 solas fora do barranco. O corpo sobe na margem até o degrau (3). Compensa o avanço que o focinho perde ao arfar e prevê onde os dentes vão ficar: acima de 1,5 = recusa "fora do alcance", sem salto.
   - O voo interpola posição e arfagem, sem teleporte e sem aumentar alcance ou hitbox.
   - Config: `arfar_margem = 25`, `alcance_previsto = 1,5` [PROVISÓRIO].
3. **Corpo arfado depois da Emboscada na água (sem cavaleiro):** `cancelar` na água funda passa a nivelar (só o rumo) em 0,4 s.
4. **Mordida andando montada em presa que CABE virava mordida simples:**
   - Causa: o bote saía a 3 da boca, e o corpo precisava se ajustar 2,46 (máx. 2,4).
   - Correção: para presa que cabe, o bote sai quando a região da pegada chega ao centro da boca da pose (mesmo critério da aproximação do painel). Presa que não cabe continua a 3. Nenhum alcance aumentou.
5. **Repetição rápida no painel (sem cavaleiro):**
   - Causa: o 2º toque roubava a aproximação do 1º, e nenhuma mordida saía.
   - Correção: trava no painel; o 2º toque responde "aguarde".
6. **Painel:**
   - botões "Crocodilo: diante da presa pequena (terra/água)" (posiciona só o crocodilo, do lado em que aquela presa é a mais perto; as presas não se movem);
   - dica atualizada.
7. **Place:**
   - pista de encostas, faixa A **sem capim** (Grass → Ground só em x −244…−140, z −320…−240);
   - camada de terra sob a faixa A, que removeu os degraus de voxel de 2,5 no pé da rampa e de 3,2 no fim da descida. O piso da faixa passou a y 2,0, e o bloco do degrau subiu junto (+2);
   - boneco fixo **Boneco_Margem_Sul** na praia sul (y 16,1).

**Encostas (faixa limpa, montado, pé apoiado = menor pé-solo em janela de 0,8 s; plano 0,80):**
- Antes do conserto da pista: pé da rampa −0,37 e arfagem 30,5°. Parado no ponto, as 4 patas mediam 0,80; a causa era o degrau de voxel, não o código.
- Depois: rampa, crista e descida com 0,64–0,85, arfagem acompanhando a rampa (20–23°) e a descida (−32…−35°).
- Nenhum trecho flutuando (maior pé apoiado 0,85).
- Restam afundamentos breves de até 0,35 abaixo do apoio (0,45–0,55) no fim da descida e na borda do degrau, por menos de 0,8 s.

**Margem do lago:** andando a 2,7 studs/s, a água entra aos 11,0 s e o nado segue sem parada. No vídeo anterior, o trecho "parado" era intervalo sem comando entre dois blocos do roteiro, não travamento.

**Teste final pelo fluxo real** (painel e barra/teclas 1–4 montado; todos os alvos nos lugares de entrega; só o botão Porte muda o porte, e isso está rotulado):

| Caso | Resultado |
|---|---|
| Agarrão, presa pequena | captura (Head 0,68, crava 0,39, deriva 0); 3,07 s + sacudida; arremesso 8 (pegada solta aos 3,50 s) ✔ |
| Porte médio / grande (água) | escapa aos 2,50 s / 1,50 s ✔ |
| Submersão, presa pequena | 3,50 s, solta no marcador ✔ |
| Alvo concorrente (prainha) | vale o mais perto: Boneco_Cauda (grande, atrás), gira 148°, mordida simples ✔ |
| Interrupção X na pegada | solta limpo ✔ |
| Repetição rápida | antes: nenhuma mordida (bug); depois: "aguarde" + 1 captura ✔ |
| Emboscada em terra / água funda | recusa `fora_da_agua` / `fora_da_janela` ✔ |
| Submersão + 2 (sem cav. e montado) | guardada → Emboscada no lugar do bote (dentes 0,31–0,36, dano 40), nivela depois ✔ |
| 2 apertado depois de o bote começar | vale o bote (decisão) ✔ |
| Cauda | direto 20 (cauda a 0,27); onda montado 12 em 3 alvos; ForaCauda intocado ✔ |
| Escamas | 20 → 17 físico / 20 → 20 não físico ✔ |
| Montado: alvo em movimento | Presa_Viva 100 → 90 ✔ |
| Montado: alvo mais perto no cone | Boneco_ForaCauda (parado ao lado da Presa_Viva) leva a mordida ✔ |
| Montado: fora do cone (77°) | mordida no vazio, sem dano ✔ |
| Montado: presa que cabe (terra) | captura 3,06 s + arremesso, cavaleiro sentado ✔ (após a correção 4) |
| Montado: Submersão + presa que cabe | bote automático, 3,52 s, solta ✔ |
| Montado: Submersão guiada | 70° em 31 studs (fundura 8,4) ✔ |
| Montado: Emboscada na margem | pouso arfado 16°, dentes 0,29, dano 24 ✔ |
| Montado: beira | cai 11,5, pousa, sentado ✔ |
| Montar / descer | ✔ |

- **Vídeo:** `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/auditoria_2711/Crocodilo_Auditoria_Correcoes_2711.mp4` (4 min 57 s, 27 tomadas + 4 em câmera lenta 0,5x) + `prancha_quadros.jpg`.
  - HUD de teste: estado, arfagem/altura, cronômetro da pegada, vida dos alvos a até 34 studs, pé-solo das 4 patas (apoio/balanço) e marcadores pé/chão.
  - Câmera de frente para a boca e lateral.
- **Observações / limites:**
  - A mordida andando montada só tem 1,5 s de janela: andando (2,7 studs/s), apertar com a presa a mais de ~4 da boca morde o vazio. Valores [PROVISÓRIOS].
  - A Cauda cobre um arco real de ~74° (o log compara com a proposta de 360°): só registrado.
  - O HUD mostrou "última pegada 1,07 s" numa tentativa que o log deu como mordida simples. O atributo Agarrado acende durante a tentativa da 2ª região; é só o HUD, a soltura foi limpa.
  - A Emboscada sem cavaleiro no raso não foi filmada (o painel não posiciona no raso).
  - Não testados: obstáculo de terreno real na Emboscada, remoção do crocodilo durante um poder, celular, 2º cliente/rede, FPS.
  - Comparação lado a lado com a referência: nenhuma pose, rig, olho, boca ou sela mudou (só altura, arfagem e momento do bote), então não foi refeita.

### Revisão de controle e realismo — 27/11/2026 (aprovação do usuário: "aceito" às 4 propostas da supervisão)
**Decisões aprovadas:**
1. Submersão **montada** = modo de aproximação controlado, **sem bote automático**.
2. Emboscada = bote direcionado a partir desse modo, **sem janela de emersão**.
3. Agarrão com **luta visível**.
4. Cauda com **varredura direcional** (substitui a ideia de 360°).

Sem cavaleiro, a lógica própria continua (bote automático; 2 guardado na Submersão).
Place: `Crocodilo-testes.rbxl` (local, salvo). Cópias: `Crocodilo-testes_ANTES_Revisao_2026-11-27.rbxl` + `ServerStorage.Crocodilo_ANTES_Revisao`. Código instalado = código local (hashes conferidos). Nada commitado.

**1. Deformação ao montar** (vídeo da auditoria, ~01:50):
- **Causa:** no `PatasNoChao_Cliente`, a correção das pernas era multiplicada sobre o Transform do quadro, supondo que o Animator o reescreve sempre. Montado e parado, só a camada da cabeça toca, então nenhum clipe reescreve BracoD/BracoE e a correção acumulava (Transform medido: 15,2 studs). A malha esticava até o céu com a arfagem do corpo em só 23°.
- **Correção:** o script lembra o que escreveu. Se o Animator não reescreveu, parte da pose de animação guardada, mede o pé sem o próprio deslocamento e devolve o osso ao desligar.
- **Depois** (montar, parado 5 s, andar, descer): margem máx. 2,20 (limite normal), plano 0,72, rampa 0,43.
- Vídeo: `review/revisao_2711/Montagem_Antes_Depois_2711.mp4` + `prancha_montagem.jpg`.

**2. Submersão montada dirigida** (`PoderesTeste`, `MontariaCrocodilo_Cliente`):
- **Movimento:** só anda com tecla (WASD relativo à câmera); sem tecla fica parado submerso, gastando energia 5/s. Não avança para o raso: aviso "Raso à frente: aperte 3".
- **Indicador discreto** "presa ao alcance" (atributo `PresaAoAlcance`, só informativo) + energia.
- **Comandos:**
  - **1** = mordida: bote, captura se cabe, mordida simples se não cabe;
  - **2** = Emboscada daqui (mesma validação de alvo, pouso arfado, alcance previsto e obstáculo); sem alvo, recusa e o modo continua;
  - **3** = emergir.
- Energia no fim = emerge. Profundidade rasa aprovada mantida.

**3. Emboscada:**
- A partir do modo, sai de dentro d'água sem janela.
- **Defeito antigo corrigido:** o obstáculo só era checado no caminho do pivô, e o bote atravessava uma pedra entre o focinho e a presa. Agora também se checa o trajeto da ponta do focinho até onde os dentes vão parar ("obstáculo à frente", sem saltar).
- Fora do modo continua: raso, e janela de 1,5 s depois de emergir.

**4. Agarrão com luta** (`CFG.Agarrao.luta` [PROVISÓRIO, só visual]):
- **Presa pequena:** balança com peso (pêndulo amortecido), patas chutam (giram no quadril; validado nas presas de teste próprias).
- **Presa que vai escapar:** debate-se e, nos últimos 0,5 s, faz o **esforço final** (torce e puxa para longe da boca). Ao escapar, **foge 3,5 studs em 0,55 s**, descendo ao chão ou à superfície, sem teleporte.
- **Crocodilo:** sacode de leve o corpo, 1,2° (2,6° se a presa luta).
- Torções em torno do ponto agarrado: deriva continua 0,000. Tempos aprovados preservados: pequeno 3,07 s + sacudida (solta aos 3,50 s), médio 2,50, grande 1,52.

**5. Cauda direcional** (config `torcao_prep 14`, `torcao_varre 38`, `onda_meio_graus 55` [PROVISÓRIO]):
- Prepara para o lado oposto; o corpo torce em torno da linha das patas da frente e varre; recupera ao rumo inicial sem estalo (rumo final 0,0°).
- **Arco real da ponta: 137–139°** (antes ~74°).
- Golpe direto pela trajetória real dos ossos.
- A onda nasce na ponta e corre num **setor de 110°** na direção da varredura; o cliente desenha só o setor.

**6. Ferramenta de teste (painel):**
- "Bonecos de pé" recoloca um boneco **morto** como cópia nova (Humanoid morto não revive).
- Pontos de partida "teste de obstáculo" e "teste da margem".

**Cenário:**
- **Boneco_Obstaculo** + pedra de terreno (−326, −302, topo 14,9) no oeste do lago.
- A pedra provisória da praia sul foi retirada (fundo e água reconstruídos pelas colunas vizinhas).

**Apoio no terreno:**
- O HUD antigo mostrava a altura do **osso** do pé (0,80 acima da sola), daí "apoio" com valores diferentes. O HUD novo mostra a sola (osso − 0,80).
- Sem mudança de código nesta etapa (ver auditoria: pé apoiado 0,64–0,85 do osso na faixa limpa).

**Testes pelo fluxo real** (painel sem cavaleiro; barra/teclas montado; todos os alvos nos lugares de entrega; o botão Porte e uma intervenção rotulada):

| Caso | Esperado | Resultado |
|---|---|---|
| Montar e ficar parado (margem/plano/rampa) | malha contínua | desloc. máx. 2,20/0,72/0,43 (antes 15,2) ✔ |
| Agarrão presa pequena | captura, luta, arremesso | crava 0,38–0,40, deriva 0,000, 3,07 s + arremesso ✔ |
| Porte médio / grande | esforço final, escape, fuga | 2,50 s / 1,52 s; fuga 3,5 em 0,55 s ✔ |
| Submersão sem cavaleiro | bote automático (lógica própria) | captura 3,50 s ✔ |
| Concorrente na prainha | vale o mais perto | Boneco_Cauda, mordida simples ✔ |
| X na pegada / repetição rápida | solta limpo / "aguarde" | ✔ / ✔ |
| Alvo derrotado na pegada (intervenção) | solta sem estado preso | `alvo_removido_ou_derrotado` ✔ |
| Emboscada em terra | recusa | `fora_da_agua` ✔ |
| Sem cavaleiro: Submersão + 2 | Emboscada guardada | dentes 0,29, dano 40 ✔ |
| Cauda sem cavaleiro | arco direcional, direto, ForaCauda intocado | 139°, direto 20 (0,34) ✔ |
| Escamas | −15% físico | 20 → 17 / 20 → 20 ✔ |
| Montado: presa que cabe | captura | 3,07 s + arremesso ✔ |
| Montado: alvo em movimento | acerto/erro real | 1ª erra (3,6 > 3,0), 2ª 100 → 90 ✔ |
| Montado: fora do cone | vazio | ✔ |
| Cauda montado | direto / só onda | direto na Presa_Pequena_Terra; Boneco_Perto só pela onda (100 → 88) ✔ |
| Encostas / beira / margem | sem salto | pé-solo e queda ok; terra → água ✔ |
| Modo: parado, 1/2 sem alvo, dirige | parado 0,00; recusas; modo segue | ✔ |
| Modo: 1 em presa que cabe | captura | 3,52 s ✔ |
| Modo: 2 no Boneco_Longe / margem | Emboscada daqui | dano 40, dentes 0,28 / pouso arfado 16°, dentes 0,30 ✔ |
| Modo: 2 com pedra no caminho | recusa | antes: atravessava (bug); depois: "obstáculo" sem saltar, modo continua ✔ |
| Modo: energia | emerge | 20 s, controle volta ✔ |
| Descer | livre | ✔ |

- **Vídeo:** `review/revisao_2711/Crocodilo_Revisao_Controle_Realismo_2711.mp4` (5 min 25 s, 30 tomadas + 4 em câmera lenta) + `prancha_quadros.jpg`.
- **Controles atualizados (montado):**
  - **1** = mordida andando (presa que cabe: o bote sai no centro da boca);
  - **2** = Emboscada (raso, depois de emergir ou dentro do modo submerso);
  - **3** = entra/sai do modo submerso;
  - **4** = Cauda;
  - **E** = descer.
  No modo submerso: WASD dirige pela câmera, sem tecla fica parado.
- **Limitações / pendentes:**
  - Alvo em movimento pode escapar da mordida andando (janela 1,5 s, alcance 3).
  - O texto "Cauda de Maré (terra)" aparece montado em água rasa (rótulo do cliente).
  - Remoção do crocodilo durante um poder não testada.
  - A luta foi validada só nas presas de teste próprias (outras criaturas não foram tocadas).
  - Comparação lado a lado com a referência não refeita (sem mudança de malha, rig, boca, olhos ou sela; só pose procedural de pernas, corpo e presas).
  - Celular, rede com 2 jogadores e FPS não testados.

### Robustez, dois clientes e toque — 27/11/2026 (pedido `DOCS/pedidos/2026-11-27-crocodilo-robustez-rede-e-toque.md`)
Decisões do usuário (27/11): 2 clientes abertos pelo usuário; animações = **só documentar o bloqueio** (nada publicado); emulador ligado pelo usuário.
Place: `Crocodilo-testes.rbxl` (local, salvo). Cópias: `Crocodilo-testes_ANTES_Robustez_2026-11-27.rbxl`, `ServerStorage.Crocodilo_ANTES_Robustez` e `ServerStorage.Crocodilo_ANTES_Toque`. Código instalado = código local (hashes conferidos). Nada commitado, nada publicado.

**Mudanças:**
- `PoderesTeste`: vigia permanente de remoção por modelo (`aoSairModelo`/`ligarModelo`): cancela o poder, libera o cavaleiro (sem sela, sem âncora), zera a posse, mata tarefas atrasadas (`est.gen`, token da montaria); `M.vincular(novo)` liga um crocodilo novo sem reiniciar o servidor; a onda da Cauda para se o dono sumiu (sem dano atrasado); presa solta por remoção/X cai ao chão ou à superfície pela fuga (antes ficava ancorada no ar); rótulo da Cauda montada usa o cenário real (água/lama/terra).
- `TestePlayCrocodilo.vincular`, painel (botões de TESTE "remover o crocodilo" / "crocodilo novo"), `ReligarCrocodilo_Cliente` (novo: desliga/religa os scripts do cliente, HUD, pasta de efeitos, pulo e câmera).
- Toque: `MontariaCrocodilo_Cliente` considera celular também quando o toque é a entrada preferida (emulador, tablet com teclado; antes só "toque sem teclado" → no emulador aparecia o HUD de PC, sem Correr/Descer); texto do modo submerso sem números de tecla no celular. `CrocodiloFX_Cliente`: aviso "aperte 3" vira "toque em Submersão" no celular (instalado; **não visto na tela**).

**P1 — remoção/derrota em cada fase (Play de 1 jogador, logs):**

| Cenário | Fase | Esperado | Resultado |
|---|---|---|---|
| Agarrão | sustentação | presa solta em posição válida | solta, base 0,11 do chão ✔ |
| Crocodilo novo | depois | poderes funcionam sem reiniciar | Agarrão 3,07 s + arremesso ✔ |
| Agarrão | arremesso | presa no chão | 0,01 do chão ✔ |
| Montaria | subida | cavaleiro livre | sit/âncora falsos, pulo de volta, HUD fecha ✔ |
| Modo submerso montado | dirigindo | cavaleiro livre | ✔ |
| Emboscada | no ar | sem dano atrasado | 100 → 100, cavaleiro livre ✔ |
| Cauda | antes do impacto | sem dano | 100 → 100 ✔ |
| Cauda | depois do impacto | só o golpe já dado | direto 20; onda interrompida ✔ |
| Submersão sem cavaleiro | andando | cancela | ✔ |
| Cavaleiro morto (intervenção no servidor) | montado | posse livre | livre em 0,1 s; ao renascer monta e usa a Cauda ✔ |
| Descer | durante a subida | livre | remonta depois ✔ |

**P2 — dois clientes reais (servidor local + 2 jogadores; A cavaleiro, B observa):**

| Cenário | Esperado | Resultado |
|---|---|---|
| Animações nos clientes | — | **BLOQUEIO**: faixa do Repouso 4,00 s no servidor e 0,00 s (peso 0) no cliente → crocodilo sem animação nos clientes (id temporário de `RegisterAnimationClip`). Só documentado |
| B usa poder / desce / move / monta o de A | recusado | "só o cavaleiro montado", "não é o cavaleiro", 20 comandos = 0,00 andado, botão da sela desligado ✔ |
| A morde andando a presa que cabe | igual nos dois | trajetória igual (atraso 0,1–0,2 s); posição final idêntica no servidor, A e B ✔ |
| Cauda 4× seguidas | 1 golpe | 1 golpe + 3 "ocupado"; onda recebida igual (instante, origem, direção, setor) ✔ |
| Pedidos durante o arremesso | sem dano extra | 4 "ocupado" ✔ |
| Remoção com A montado | A livre; B vê o mesmo | ✔; scripts dos dois religados ao novo, 1 pasta de efeitos ✔ |
| B monta o novo; A comanda | recusado | ✔ |
| B desconecta montado | posse livre | livre em 1,1 s; A montou ✔ |
| Olhos | — | alvo do olhar vem do servidor (igual); piscada sorteada por cliente (não sincroniza, por desenho) |

**P3 — celular (emulador iPhone XR do Studio, tela 801×413):** toques **simulados pelo Studio** (botões pelo caminho da instância chegam como `Touch`; analógico e câmera por arraste). Não é aparelho real.

| Cenário | Esperado | Resultado |
|---|---|---|
| HUD de celular | Correr/Descer + poderes sem números | ✔ (depois da correção) |
| Botões Submersão (entrar/sair), Mordida, Emboscada, Correr, Cauda, Descer | respondem ao toque | todos ✔ (Mordida/Emboscada sem presa = recusa com aviso) |
| Analógico em terra/superfície | anda, para ao soltar | ~3 st/s (8,5–11 correndo), para em ~1 s ✔ |
| Modo submerso + analógico | anda | 10 st/s (velocidade do modo) até "raso à frente" ✔ |
| Modo submerso, analógico solto | para | 0,00 ✔ |
| Modo submerso, arraste de câmera (~136°) | crocodilo parado | 0,00 ✔ (também 0,00 em terra) |
| Cauda na água | rótulo "água" | "Cauda de Maré (água)" ✔ |
| Descer | livre | sem sela, HUD fecha ✔ |
| Montar tocando no botão da sela | — | **não testado por toque** (o toque simulado não aciona o ProximityPrompt; montado pelo mesmo caminho do botão, `InputHoldBegin`) |

**Desempenho (mesmo PC, 4 Studios abertos, Play de 1 jogador; não é medida de celular):** quadro do cliente ~67 ms (Studio em segundo plano), Heartbeat do servidor 16,7 ms; depois de 10 ciclos de poderes + 2 trocas de crocodilo: instâncias 3186→3174 (cliente) e 3173→3159 (servidor), memória menor, 0 erros no log. Deformação ao montar (regressão): margem 2,20, plano 0,94, rampa 0,29 — sem regressão.

**Vídeo:** `review/robustez_2711/Crocodilo_Robustez_Rede_Toque_2711.mp4` (remoção durante os poderes + crocodilo novo; 2 clientes lado a lado; celular).

**Controles no celular (montado):** analógico = mover (relativo à câmera); arrastar a tela = câmera (não move o crocodilo); botões Mordida, Emboscada, Submersão (entra/sai), Cauda de Maré, Correr (liga/desliga), Descer.

**Pendentes / limitações:**
- Animações não tocam nos clientes reais (id temporário) — publicar os clipes como Animation ou registrar no cliente; **rede não validada com animação**.
- Barra de poderes no celular fica no meio da tela (cobre a visão do alvo); proposta: levar os 4 poderes para o canto inferior direito, em volta do pulo — aguarda decisão.
- Controller Emulator do Studio aberto faz o Roblox preferir gamepad e esconder o analógico.
- Montar por toque no botão da sela, aviso "toque em Submersão" e aparelho real: não verificados.
- O painel de teste cobre o analógico (só no place de teste).

**Decisão do usuário 27/11 ("Sim, mover"): poderes no canto inferior direito no celular** (`MontariaCrocodilo_Cliente`, cópia anterior em `ServerStorage.Crocodilo_ANTES_Arco`):
- **Mordida:** montado o pulo fica desligado e o Roblox esconde o botão de pular. A Mordida, ataque principal, ocupa o lugar dele, maior (76 px).
- **Arco:** Emboscada (esquerda), Submersão (diagonal) e Cauda de Maré (em cima) ficam em volta da Mordida, 60 px, raio 100 [PROVISÓRIO].
- **Correr/Descer:** menores (84×40), acima do arco.
- **Textos no alto da tela:** dica, faixa do modo submerso e aviso. A faixa do modo submerso ficou curta no celular ("● presa ao alcance: X · energia N"), porque a anterior transbordava a caixa.
- **Teste no emulador iPhone XR:**
  - os 4 poderes, Correr e Descer responderam a toques simulados como `Touch`;
  - o aviso aparece no alto;
  - Descer deixou o crocodilo livre;
  - o centro da tela ficou livre.
- **Captura:** `review/robustez_2711/celular_poderes_canto_direito.png`. A faixa submersa foi vista ligando o atributo só no cliente, para ver a tela.
- **Não verificado:** aparelho real e telas de outros tamanhos. O centro do pulo (−100, −57) foi medido no emulador.
- **Armadilha da ferramenta:** no emulador o toque simulado cai ~47 px à esquerda (margem do entalhe). Mirar por coordenada + 47.

### Interface bonita, acessível e responsiva — 27/11/2026 (pedido `DOCS/pedidos/2026-11-27-crocodilo-interface-responsiva-celular.md`)
- **Place:** `Crocodilo-testes.rbxl` (local, SALVO). Código instalado = código local (hashes conferidos). Nada commitado ou publicado.
- **Cópias anteriores:** `ServerStorage.Crocodilo_ANTES_UI` (Montaria, Painel, FX, PoderesTeste).

**Arquivos:**
- `MontariaCrocodilo_Cliente.luau`: HUD da montaria refeito.
- `PainelCrocodilo_Cliente.client.luau`: gaveta de testes.
- `CrocodiloFX_Cliente.luau`: para o cavaleiro, a placa de recusa sobre a cabeça dá lugar ao aviso do HUD.
- `PoderesTeste.luau`: publica o atributo `PoderAtivo`, só informativo; a validação continua no servidor.
- `video/foto_emulador.py` e `video/capturar_celular.py`: ferramentas de captura.

**Como ficou:**
- **Layout:** calculado pela área segura (`ScreenInsets = CoreUISafeInsets`: entalhe, barras e barra do Roblox de fora) e pelo tamanho real dela.
  - Escala `s = clamp(lado menor/390, 0,95, 1,3)`.
  - Refaz ao mudar tamanho, orientação ou entrada.
  - Autoverificação grava `Layout`/`Problemas` no ScreenGui (fora da área, sobre o analógico, sobreposição).
- **Celular:**
  - Mordida 92·s no canto inferior direito.
  - Emboscada, Submersão/Emergir e Cauda (72·s) em arco, com espaço entre vizinhos; raio maior na diagonal.
  - Correr ao lado da Emboscada, ou acima da Cauda quando encostaria no analógico (retrato).
  - Descer + "?" no alto à direita, longe da Mordida. Alvos ≥ 48.
- **PC:** barra compacta 76·s com teclas 1–4, "Shift · Correr", "E · Descer"; ajuda com comandos de teclado.
  - Híbrido: começa no layout de PC e troca no primeiro toque, sem duplicar.
  - Gamepad usa o layout de PC (não validado).
- **Visual:** ícones vetoriais feitos de Frames (mandíbula, bote, mergulho/emergir, cauda, correr, descer), com nome legível.
  - Paleta carvão/verde-petróleo, contorno fino, acento âmbar/musgo.
  - Gotham.
- **Status (alto à esquerda, não cobre a cabeça):** "CROCODILO PRIMORDIAL", estado (Em terra / Na água / Submerso + poder em andamento), barra de energia (só se `EnergiaSubmersao` existir) e "Alvo: nome" (cortado no fim).
- **Estados dos botões:**
  - Em execução: selo ATIVO e contorno âmbar (`PoderAtivo`).
  - Submersão vira "Emergir" no modo.
  - Ocupado = esmaecido (o servidor recusaria).
  - Correr "SIM/não" com cor e texto.
  - Recarga: não existe no servidor, então nenhum timer foi inventado.
- **Aviso único no alto:** substitui o anterior, sem repetir.
  - Tipos com cor + símbolo: sem alvo, fora de alcance, obstáculo, água rasa, precisa de água, "aguarde".
  - Sucesso confirmado pelo servidor = contorno âmbar breve no botão.
- **Ajuda:** curta, abre sozinha na 1ª montaria da sessão (7 s) e depois pelo "?".
- **Gaveta "Testes":**
  - Fechada por padrão e fecha ao montar.
  - Paisagem: coluna do meio, entre analógico e poderes. Retrato: abaixo do status, acima do analógico.
  - Grupos: poderes sem cavaleiro, posição, presas, diagnóstico, e "Avançado" separado em vermelho para remover/recriar.
  - Respostas técnicas só dentro da gaveta, ou na tela com "Diagnóstico" ligado.
  - O Correr some enquanto a gaveta está aberta.
  - O servidor continua autorizando os comandos de teste.
- **HUD técnico de ossos/distâncias:** não existe nos scripts instalados (os textos técnicos dos vídeos anteriores eram sobreposições das capturas).

**Testes no emulador do Studio** (toques simulados pelo Studio; NÃO é aparelho físico):

| Tela (área útil do jogo) | Layout | Toques | Observação |
|---|---|---|---|
| Celular pequeno 666×374 | sem problemas | Correr, Ajuda, 4 poderes ✔ | gaveta cobre o Correr (some ao abrir) |
| iPhone XR 801×413 | sem problemas | todos + Montar tocando no botão da sela ✔ | sequência completa no vídeo |
| iPhone 844×390 (útil 749×388) | sem problemas | 4 poderes, Correr, Testes ✔ | gaveta estreita ajustada |
| iPad 10ª ger. 1179×819 | sem problemas, s = 1,30 | 4 poderes, Correr, Ajuda ✔ | textos escalam |
| iPad retrato 819×1179 | sem problemas | — | captura cortada pelo painel do Studio (rola) |
| iPhone XR retrato 413×814 | sem problemas após correção (Correr saía pela borda) | 4 poderes, Correr, Ajuda ✔ | |
| PC 1736×761 | sem problemas | teclas 4, Shift, 2 ✔ | troca automática ao desligar o emulador |

- **Câmera e analógico:** arrastar a câmera girou 113° sem mover o crocodilo nem disparar poder; o analógico andou e parou ao soltar.
- **Ciclo de vida:** descer, remover/recriar o crocodilo e a morte do cavaleiro deixam 0 ou 1 HUD, e o pulo volta.
- **Defeitos achados e corrigidos:**
  - arco sobreposto;
  - alvos de 45 px;
  - nome longo escondia o nome;
  - gaveta baixa demais na paisagem;
  - gaveta estreita;
  - Correr fora da área no retrato;
  - textos sem escala no iPad.
- **Evidências** em `review/interface_2711/`:
  - `comparacao_celular_antes_depois.jpg`;
  - `comparacao_pc_antes_depois.jpg`;
  - `prancha_tamanhos.jpg`;
  - capturas por tamanho;
  - `Crocodilo_Interface_Toque_2711.mp4` (69 s, 2× mais rápido, gaveta fechada).

**Limites / pendências:**
- Aparelho físico não testado.
- Desempenho no celular não medido (emulação não serve).
- Gamepad não validado.
- A notificação do próprio Roblox (canto superior direito) pode cobrir o Descer enquanto aparece.
- As animações seguem sem tocar nos clientes reais (id temporário); a interface não comprova a animação multiplayer.
- A ajuda reaparece depois de recriar o crocodilo, porque o script do cliente é recriado.
- **Roteiro para aparelho real** (2 min):
  1. tocar Montar;
  2. ver a ajuda e fechar no "?";
  3. arrastar a câmera;
  4. analógico até a água;
  5. Submersão → Emergir;
  6. Mordida, Emboscada, Cauda;
  7. Correr liga/desliga;
  8. Descer;
  9. girar o aparelho e repetir 1–2 botões.

### Interface vibrante — 28/11/2026 (pedido `DOCS/pedidos/2026-11-28-crocodilo-interface-vibrante.md`) — AGUARDA AVALIAÇÃO VISUAL
- **Place:** `Crocodilo-testes.rbxl` (local, SALVO). Código instalado = código local (hashes: Montaria 693793852, Painel 161941714, FX 657200053 inalterado). Nada commitado/publicado.
- **Cópia anterior:** `ServerStorage.Crocodilo_ANTES_Vibrante` (Montaria + Painel da versão responsiva).
- **Arquivos:** `MontariaCrocodilo_Cliente.luau` (seção do HUD refeita), `PainelCrocodilo_Cliente.client.luau` (aba "Testes" restilizada), `ui/gerar_icones.py` + `ui/IconesCrocodilo.luau` (ModuleScript filho do script da montaria).
- **Ícones:** 14 máscaras desenhadas em Python (PIL), guardadas como alfa 128×128 comprimido no ModuleScript e criadas em tempo de execução com `AssetService:CreateEditableImage` (sem upload, sem asset externo). Se EditableImage falhar, cai para um quadro simples (o HUD continua funcionando). **Não verificado no jogo publicado** (EditableImage pode depender de configuração da experiência).
- **Visual:**
  - paleta aquática: esmeralda, turquesa/ciano, âmbar dourado sobre fundo verde-petróleo escuro;
  - cada poder com cor própria (Mordida âmbar/laranja, Emboscada esmeralda, Submersão turquesa, Cauda ciano/azul), gradiente, faixa de brilho, borda clara, sombra curta, ícone grande e nome em GothamBlack com contorno;
  - status: emblema (olho de crocodilo), chip de estado com texto e ícone (EM TERRA / NA ÁGUA / SUBMERSO + "· PODER"), barra de energia em gradiente (dourada abaixo de 30%) com ícone e valor, "ALVO:" em dourado;
  - Submersão vira "EMERGIR" (turquesa claro + borda dourada) no modo submerso;
  - Correr = pílula com borda dourada; ligado = dourado cheio "CORRENDO"; Descer/"?" com borda turquesa, abaixo dos poderes na hierarquia.
- **Retorno:** aperto imediato (UIScale 0,9); poder em execução (pelo atributo `PoderAtivo` do servidor) = selo ATIVO + contorno dourado girando só nesse botão, demais esmaecidos; fim do poder = acende a borda; sucesso confirmado = borda dourada breve; recusa = tremida curta + borda vermelha no botão + aviso com ícone por tipo. Sem tremer câmera, sem flash de tela, sem laço contínuo além do giro do poder ativo. `ReducedMotionEnabled` desliga tremida e giro.
- **Recarga:** o servidor não tem tempo de recarga → nenhum anel/timer foi criado.
- **Mecânica, dano, mira, água:** inalterados (o cliente só apresenta estados do servidor).

**Testes no emulador do Studio** (toques simulados; NÃO é aparelho físico):

| Tela | Resultado |
|---|---|
| iPhone XR 801×413 | 4 cenas antes/depois + vídeo; todos os comandos chegaram ao servidor (Cauda, Emboscada recusada fora d'água, Mordida no vazio, Submersão terra/água, Emergir, Descer) |
| Celular pequeno 666×374 | antes/depois, sem problemas |
| iPhone 844×390 (749×388) | sem problemas |
| iPad retrato 819×1179 | título não cabia no cartão (s=1,30) → **corrigido** (largura mínima do cartão escala); posições dos botões conferidas por script (captura cortada pelo painel) |
| PC 1736×761 | antes/depois; tecla 4 = Cauda ATIVA; Shift segurado = "Shift · CORRENDO"; notificação do Roblox não cobre o Descer (rebaixado em telas altas) |

- iPad paisagem não recapturado nesta rodada (mesma largura de cartão que antes da correção).
- **Evidências** em `review/interface_vibrante_2811/`: `comparacao_celular_XR_cenas.jpg` (cenas 1–4), `comparacao_celular_pequeno.jpg`, `comparacao_pc.jpg`, `prancha_tamanhos_vibrante.jpg`, capturas individuais, `Crocodilo_Interface_Vibrante_2811.mp4` (68 s, velocidade normal). Nome da conta desfocado nas capturas do PC/iPad.
- **Limites:** aparelho físico não testado; desempenho no celular não medido; EditableImage no jogo publicado não verificado; notificação do Roblox ainda pode cobrir o Descer em celular deitado enquanto aparece; animações seguem sem tocar em clientes reais (id temporário) — pendência anterior preservada.

### HUD compacto — 28/11/2026 (usuário avaliou pelo Studio/emulador no PC — NÃO foi celular físico, correção 29/11: "tela poluída, botões menores, mais espaço") — AGUARDA NOVO TESTE DO USUÁRIO NO CELULAR
- **Place:** `Crocodilo-testes.rbxl` (local, SALVO). Instalado = local (hashes: Montaria 308631170, Painel 616245442). Nada commitado/publicado.
- **Cópia anterior (vibrante):** `ServerStorage.Crocodilo_ANTES_Compacto` (Montaria 693793852 + Painel 161941714, desativados).
- **O que mudou (só interface; mecânica intocada):**
  - poderes: arte −25% (Mordida 96·s→72·s, demais 74·s→56·s); área de toque = arte + folga de 3·s (nunca < 48); base escura leve, contorno fino e ícone na cor do poder; cor cheia só apertado ou em uso (selo ATIVO / EMERGIR);
  - nomes: etiqueta sobre o botão enquanto a ajuda está aberta (1ª montaria) ou por 1,1 s ao acionar; PC mantém nome + tecla;
  - Correr: botão redondo 48 logo acima da área REAL do analógico dinâmico do Roblox (lida do TouchGui), texto "Correr/CORRENDO" ao lado;
  - Descer (100·s) e "?" (48) menores no alto à direita; aba "Testes" (painel) ao lado do "?", discreta;
  - indicador do alto: sem emblema/título; aparece só na água/submerso/energia gasta (estado + barra fina + valor); "Ao alcance: presa" some após 3 s;
  - aviso de recusa menor; ajuda posicionada no vão entre Correr e poderes;
  - **defeito antigo corrigido:** o "afundar" encolhia o botão inteiro e o toque na borda se perdia → agora encolhe só a arte (tremida de recusa também só na arte).
- **Medidas (bloco dos 4 poderes):**

| Tela (área útil) | Antes (vibrante) | Depois (arte / toque) | Arte dos poderes na tela |
|---|---|---|---|
| Celular pequeno 666×316 | ~197×197 | 142×142 / 146×146 | 10,9% → 6,2% |
| iPhone XR 801×355 | ~197×197 | 142×142 / 146×146 | 8,1% → 4,6% |
| iPhone 844 (749×330) | ~197×197 | 142×142 / 146×146 | 9,3% → 5,3% |
| iPad deitado 1179×761 | — | 194×194 / 200×200 | 2,7% |
  (antes = calculado pela fórmula do layout anterior; depois = medido no Studio pelo atributo `Medidas`.)
- **Testes no emulador do Studio** (toque simulado; NÃO é aparelho físico): autoverificação "nenhum" problema em todos os tamanhos acima; toques nos centros, 4 nos vãos (nenhuma ativação), 4 nas bordas (ativam após a correção), arrasto de câmera começando fora e soltando sobre a Mordida (câmera girou 161°, nada ativou); gaveta Testes abre/fecha e esconde o Correr; percurso gravado (câmera, analógico, Mordida, água, Submersão, Emboscada recusada "sem alvo", Cauda na água, Descer) — trecho andando/entrada na água com o movimento de teste do place (o mouse simulado não faz dois toques); HUD some ao descer (0 HUD).
- **Não testado nesta rodada:** retrato (usuário pediu menos fotos; o layout de retrato usa a mesma regra da área segura, mas não foi conferido de novo), PC, gamepad, aparelho físico, desempenho.
- **Evidências** em `review/hud_compacto_2811/`: `comparacao_antes_depois_compacto.jpg` (XR terra, XR submerso, celular pequeno — 1:1, mesma câmera), `Crocodilo_HUD_Compacto_2811.mp4` (86 s, velocidade normal), capturas avulsas. A captura "depois" do celular pequeno é anterior à subida do Correr (~50 px acima da área do analógico); o vídeo e o XR mostram a posição final.
- **Pendência preservada:** animações com id temporário não tocam em clientes reais.
- **Roteiro para o celular real (2 min):** montar; ver a ajuda (nomes sobre os botões); arrastar a câmera passando por cima dos botões; analógico até a água; Submersão → Emergir; Mordida, Emboscada, Cauda (tocar também perto das bordas); Correr liga/desliga; Descer; dizer se os ícones são reconhecíveis sem nome e se o tamanho está bom para o polegar.

- **28/11 (usuário: "gostei, deixe somente o HUD que aparece ao jogador"):** a aba "Testes" nasce ESCONDIDA; F2 (PC) mostra/esconde para quem testa (no celular não há acesso à gaveta). Conferido em Play: ScreenGuis visíveis = só `HUD_MontariaCrocodilo` (poderes, Correr, Descer, ?) + analógico do Roblox; F2 liga/desliga. Painel instalado = local (hash 789480098); place SALVO. Evidência: `review/hud_compacto_2811/final_so_hud.png` (iPad, nome da conta desfocado). Os nomes/placas no mundo (bonecos, "10 m") são objetos da arena de teste, não HUD.

### Acabamento do HUD compacto — 29/11/2026 — AGUARDA TESTE DO USUÁRIO NO CELULAR
- **Place:** `Crocodilo-testes.rbxl` (local, SALVO). Instalado = local (Montaria 304937595; Painel 789480098 inalterado). Nada commitado/publicado.
- **Baseline:** `ServerStorage.Crocodilo_ANTES_Acabamento` (Montaria 308631170 + Painel, desativados) = commit b4b206a.
- **Mudanças (só HUD; mecânica intocada):**
  - **Correr** ancorado ao anel do analógico do Roblox em repouso (`ThumbstickStart`), na diagonal acima-direita, canto a 12·s da borda do anel; lido uma vez por tamanho de tela (não segue o dedo). Antes ficava acima de toda a área do analógico dinâmico (celular pequeno: ~123 px acima do anel; tablet: no alto, y 187).
  - **Nomes:** etiquetas sobre cada botão removidas (a da Mordida encostava na Cauda). Agora: rótulo único acima do bloco ao tocar (1,1 s, nunca sobre outro botão) + **legenda ícone + nome** dentro da ajuda (celular).
  - **Ajuda:** o cartão é um botão — tocar fecha e o toque não passa para trás; a ajuda inicial aparece uma vez por sessão (atributo `CrocAjudaVista` no jogador, sobrevive a recriar crocodilo/renascer); "?" reabre.
  - **Autoverificação:** Correr só não pode encostar no anel; no retrato a área do analógico (que o Roblox estende pela largura toda embaixo) conta até a metade da tela. Medidas incluem a distância Correr–anel.
  - Defeito do próprio acabamento achado e corrigido: o botão invisível de fechar entrou na lista do cartão e a ajuda ficou 572×707 → o cartão virou o botão.
- **Testes no emulador do Studio (toque simulado, um dedo por vez) e PC:**

| Tela | Resultado |
|---|---|
| PC 1736×743 | nenhum problema; 4 = Cauda, Shift "CORRENDO", E desce |
| Celular pequeno 666×316 | nenhum problema; Correr a 81 px do centro do anel (raio 37) |
| iPad deitado 1179×761 | nenhum problema; Correr a 130 px do centro do anel (raio 74), embaixo junto dele |
| iPad retrato 819×1121 | nenhum problema (após ajuste da autoverificação); captura cortada pelo painel do Studio, posições conferidas por script |

  - Toques: ajuda abre no "?", fecha tocando no cartão sem acionar nada; rótulo acima do bloco (y 135–154; Cauda começa em 159) dentro da tela; Correr liga/desliga.
  - Arrasto: começando fora e soltando sobre a Mordida = câmera (101°), nada acionado; começando na Emboscada e saindo = nem câmera nem poder.
  - Status (atributo injetado SÓ no cliente, para teste): nome longo cortado com "…" (cartão 181 px), troca de alvo atualiza, some sem presa e após 3 s.
  - Ciclo de vida: descer = 0 HUD; remontar = 1; morte montado = 0 HUD e renasce com pulo/andar normais; remover/recriar crocodilo = 1 HUD; ajuda não reaparece.
  - Vídeo `review/hud_acabamento_2911/Crocodilo_HUD_Acabamento_2911.mp4` (26 s, velocidade normal, toque simulado, sem movimento injetado): Mordida, Submersão, Cauda recusada "ocupado", Emboscada recusada "sem alvo", Descer — todos recebidos pelo servidor.
- **Multitouch NÃO validado** (o emulador só faz um dedo por vez): segurar analógico + Mordida; dirigir na água + Submersão/Emergir; arrastar câmera + Emboscada; segundo dedo não cancelar o primeiro. Depende do teste do usuário no celular.
- **Observações fora da UI (não alteradas):** parado submerso a energia vai de 100 a 0 em ~20 s e o crocodilo emerge sozinho; no retrato, com a câmera padrão, a sela pode ficar fora da tela e o botão Montar não aceita até girar a câmera.
- **Evidências:** `review/hud_acabamento_2911/` — `comparacao_acabamento.jpg` (antes 28/11 × depois 29/11; câmera livre, não idêntica), `final_pequeno_terra.png`, `final_pequeno_submerso.png`, `final_tablet.png`, `pequeno_ajuda.png`, `pc_ajuda.png`, vídeo.
- **Pendência preservada:** animações com id temporário não tocam em clientes reais.
- **Roteiro no celular (3 min):** 1) montar, ver a ajuda (legenda) e fechar tocando nela; 2) segurar o analógico e, com o outro dedo, tocar Mordida; 3) virar a câmera enquanto dirige; 4) ligar/desligar Correr com o polegar esquerdo sem soltar muito o analógico; 5) entrar na água, Submersão, parar, Mordida, Emergir; 6) Emboscada e Cauda; 7) descer e remontar. Dizer: Correr alcança bem? ícones reconhecíveis? algum toque perdido ou poder disparado sem querer?
- **Acesso no aparelho:** o place é um arquivo local; para abrir no celular é preciso o mesmo caminho do teste de 28/11 (place publicado/Team Test). Se exigir publicar, pedir autorização — nada foi publicado.

### Teste no celular real — 29/11/2026 — AGUARDANDO ACESSO / TESTE FÍSICO (pedido `DOCS/pedidos/2026-11-29-crocodilo-teste-real-celular.md`)
- **Correção de registro:** o "teste no celular físico" de 28/11 foi, segundo o usuário (29/11), uma avaliação pelo Studio/emulador no PC. Nenhum aparelho físico abriu o Crocodilo até agora.
- **Versão atual conferida (só leitura):** instalado = local (Montaria 304937595, Painel 789480098); backup `ServerStorage.Crocodilo_ANTES_Acabamento` presente; place `Crocodilo-testes.rbxl` 37,2 MB, **PlaceId 0 (nunca publicado)**. A Montaria tem mudanças não commitadas (acabamento 29/11) sobre o commit b4b206a.
- **Acesso no aparelho:** impossível sem publicar. Decisão do usuário (29/11): **não publicar por enquanto**. Nada foi publicado, commitado ou enviado.
- **Quando houver autorização, o que publicar e o que já se sabe:**
  - destino a combinar (ex.: experiência PRIVADA própria só para testes, como o Cérbero fez com `testes-cerbero`); conteúdo = o place inteiro (arena de teste + crocodilo + scripts do piloto), ~37 MB (< 100 MB);
  - as animações usam ids temporários → no cliente do aparelho o crocodilo NÃO anima (pendência já registrada; exige publicar os clipes, etapa própria);
  - os ícones usam EditableImage: no jogo publicado podem exigir a opção de APIs de malha/imagem nas configurações da experiência — NÃO verificado; se não carregarem, o HUD cai para quadros simples (funciona, sem desenho);
  - o painel de testes (F2) não existe no celular → as posições de teste (água/presa) não ficam acessíveis no aparelho; o percurso é feito andando até o lago.
- **Instruções de entrada (para quando estiver publicado):** abrir a experiência pelo app Roblox no celular deitado → andar até o crocodilo → tocar "Montar" na sela.
- **Roteiro (~3 min):**
  1. Montar; ler a legenda da ajuda (4 ícones + nomes); fechar tocando no cartão — nenhum poder deve disparar.
  2. Segurar o analógico e, com o outro dedo, tocar Mordida (repetir perto da borda do botão) — o crocodilo deve continuar andando.
  3. Virar a câmera enquanto anda; arrastar começando fora dos botões e soltando em cima deles — nenhum poder.
  4. Ligar/desligar Correr com o polegar esquerdo — alcança sem largar o analógico? algum conflito?
  5. Entrar no lago, dirigir e tocar Submersão com o outro dedo; parar, Mordida, Emergir — anotar energia e mensagens (a energia acaba em ~20 s parado; regra atual, não mexer).
  6. Emboscada (perto de uma presa na água) e Cauda — separar: recusa com mensagem (prevista) × toque que não respondeu (input) × poder que não fez nada (habilidade).
  7. Descer e remontar — um só HUD, controle normal, "?" reabre a ajuda.
- **Retorno pedido:** modelo do aparelho e orientação; etapa que falhou; o que aconteceu; posição incômoda; gravação de tela se possível.
- **Aceite desta rodada — tudo PENDENTE (sem aparelho):** versão no aparelho; analógico + ataque sem cancelar; analógico + Submersão; câmera sem disparo; Correr alcançável; ícones legíveis (e se aparecem no cliente publicado); HUD único ao remontar. Já validado só no emulador (1 dedo) e no Play do Studio no PC — não conta como cliente real nem aparelho.

### Auditoria das animações para clientes reais — 29/11/2026 (só leitura; nada alterado/publicado; Studio não usado)
- Documento completo: `DOCS/criaturas/crocodilo-primordial-animacoes-auditoria.md` (inventário, causas, arquivos, lote futuro).
- **54 clipes acionados** pelo piloto (todos com JSON; 18 deles são pares _Boca0/_Boca1 do agarrão) + variante runtime `Mordida#cabeca`; **27 JSON sem uso**; nenhuma chamada sem clipe.
- **Causa comprovada:** todos tocam no SERVIDOR com id temporário de `RegisterAnimationClip`; medido 27/11 no Repouso (servidor 4,00 s × cliente 0,00 s/peso 0). Demais clipes = mesmo caminho, inferido (não medido um a um).
- Rig: 28 ossos dos clipes ⊂ GLB de 34 (estático). Cavaleiro, sela, olhos e patas são procedurais no cliente e independem de id, mas acompanham a pose que chegar.
- **Próximo lote proposto (aguarda aprovação e publicação autorizada):** publicar só `Crocodilo_Repouso`, id fixo com retorno fácil, validar com servidor local + 2 clientes; depois migrar o resto em ordem.

### Pacote piloto do Repouso (sem publicar) — 29/11/2026
- Pasta: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/studio/publicacao_piloto_repouso_2911/` — `Crocodilo_Repouso.rbxmx` (KeyframeSequence, XML do Roblox), `gerar_kfs_repouso.py` (cópia própria da conversão em uso), `conferencia.json`, `referencia_studio_instalado.txt`, `LEIA-ME.md` (manifesto, ligação futura, retorno, roteiro de 2 clientes).
- **Conferido contra o KFS instalado** (leitura no Studio, nada alterado/salvo): 121 keyframes 0–4 s, laço fechado, 28 poses com peso = ossos do JSON, árvore `Crocodilo_Corpo(w0) > Raiz > …` idêntica, Loop/Action iguais, transformações com diferença ≤ 5,4e-6 (limite dos 6 decimais lidos).
- **Não verificado:** importação do `.rbxmx` no Studio (exige Insert from File pelo usuário); Easing das Poses (padrão nos dois).
- **Id publicado: PENDENTE.** Nada publicado; piloto instalado intacto; nenhum outro clipe migrado. Replicação NÃO corrigida — depende de publicação autorizada e do teste com 2 clientes descrito no LEIA-ME.

### Importação real do pacote do Repouso — 29/11/2026
- `Crocodilo_Repouso.rbxmx` importado no Studio pelo usuário (Insert from File): **formato aceito**; importado × instalado = 121/121 keyframes, 3.509 poses iguais em caminho/peso/Easing (Linear/In), tempos idênticos, CFrame ≤ 1,8e-7, Loop/Action iguais. Temporários removidos, place não salvo, piloto intacto. Resultados em `studio/publicacao_piloto_repouso_2911/conferencia.json` e `LEIA-ME.md`.
- Isso prova que o ARQUIVO está correto; **não** prova reprodução em clientes reais (id temporário). Publicação + teste com 2 clientes continuam pendentes (decisão do usuário: não publicar por enquanto).

### Autorização de publicação única — 29/11/2026
- **Decisão do usuário (29/11, "Autorizo assim"):** publicar SOMENTE o asset de animação `Crocodilo_Repouso` (arquivo `studio/publicacao_piloto_repouso_2911/Crocodilo_Repouso.rbxmx`), dono = conta Roblox 4975569556 (mesma do Lobo Ancestral); NÃO publicar o place nem outros clipes; depois ligar só esse id no Repouso (`TestePlayCrocodilo` M.faixa/M.loco) + pré-carga no cliente, com backup; testar com servidor local + 2 clientes. Retorno desfaz a integração local, não o upload.

### Repouso publicado e testado com 2 clientes — 29/11/2026
- Asset **121827514537231** (Animation, conta 4975569556, autorizado só este clipe) — conferido idêntico ao instalado após baixar.
- Place: o usuário publicou o place do Crocodilo como `Yxx_Winner's Place: 11292026_2` (placeId 132737040932713) e mandou seguir nele; ligação instalada lá (TestePlay 373198017 + PreCarga 191938873; backup `ServerStorage.Crocodilo_ANTES_Repouso_Publicado`); salvo como versão 4. O `Crocodilo-testes.rbxl` local NÃO tem esta ligação.
- **Servidor local + Player1 (A) + Player2 (B):** Repouso visível em A e B (4,00 s, peso 1, faixa única, ossos ≤ 0,57° do clipe) sem cavaleiro, montado depois de andar/parar, depois de descer e após remover/recriar. ACEITE TÉCNICO DO REPOUSO nesses casos; aprovação visual do usuário pendente; app publicado e celular não testados.
- **Defeito ANTERIOR achado (não corrigido):** montado e parado logo após montar, nenhuma faixa toca. **Observação:** deslocamento constante ~2 studs em BracoD/BracoE só nos clientes (apoio procedural), sem acúmulo.
- Demais clipes (53 + #cabeca) seguem com id temporário: não animam nos clientes.

### Repouso publicado: APROVADO pelo usuário — 29/11/2026
- Aprovação visual do usuário (pelo vídeo de 2 clientes) do `Crocodilo_Repouso` publicado (asset 121827514537231). Limites mantidos: testado só em servidor local + 2 clientes do Studio; app publicado e celular físico não testados.
- **Correção preparada (local, ainda não instalada/testada):** `PoderesTeste.luau` (826308322 → 630349150), fim de `montar`: `T.tocar("Crocodilo_Repouso")` + `mont.anim = "Repouso"` → `T.parar(); mont.anim = nil`, para o passo da locomoção montada iniciar o Repouso (Movement) logo após montar parado. Aguarda Studio livre (Lobo Ancestral e Cérbero em uso).

### Repouso ao montar parado — 30/11/2026 (correção instalada e testada; place SALVO na nuvem, versão 6, com autorização do usuário)
- **Causa confirmada:** fim de `montar` em `PoderesTeste.luau` marcava `mont.anim = "Repouso"` enquanto `T.tocar` ignorava o repouso no modo parcial montado → nenhuma faixa até mudar o movimento.
- **Correção:** `T.parar(); mont.anim = nil` (hash 826308322 → 630349150); o `passoMont` seguinte escolhe o estado real (terra parado = Repouso Movement; água = NadoParado; poder/transição = nada). Backup `ServerStorage.Crocodilo_ANTES_RepousoMontar`. Instalada no place 132737040932713 (Edit).
- **Servidor local + 2 clientes (A Player1, B Player2), sessão aberta DEPOIS da correção (hash conferido no servidor):** montar sem mover → Repouso publicado começa no mesmo instante da fase "montado" (servidor 19,62 s, B 19,75 s), Movement, faixa única, 4,00 s, peso 1 em A e B; andar/parar, descer (Action), remontar parado (imediato), descer durante a subida (sem faixa tardia), morte montado (HUD 0, fase livre), remover/recriar + montar parado (imediato) — todos OK, sem duplicação.
- Vídeo: `review/repouso_ao_montar_3011/Crocodilo_RepousoAoMontar_2clientes_3011_A-esq_B-dir.mp4` (velocidade normal). A 1ª gravação saiu com o mundo em branco (janelas escondidas) e foi descartada.
- **Achado:** nos clientes deste place publicado os ícones do HUD aparecem como quadrados (fallback) — EditableImage provavelmente não liberado na experiência; não verificado a fundo.
- Montar/Descer e demais clipes seguem com id temporário (não animam nos clientes). Deslocamento constante BracoD/BracoE não alterado.

### Andar e Corrida publicados e testados com 2 clientes — 30/11/2026
- Autorização do usuário ("Prossiga" ao lote proposto). Assets: **Andar 117626922825821**, **Corrida 92752595464599** (conta 4975569556; conferidos idênticos aos instalados, CFrame ≤ 1,2e-7).
- Ligados no place 132737040932713 (TestePlay 870746620; pré-carga 86341369; backup `ServerStorage.Crocodilo_ANTES_AndarCorrida`). Pacote em `studio/publicacao_piloto_repouso_2911/lote_andar_corrida_3011/`.
- **2 clientes (A controla, B observa; movimento injetado pelo atributo de teste):** Repouso → Andar → Corrida → Andar → Repouso visíveis em A e B, com transições suaves e faixa única por estado. Vídeo em `review/andar_corrida_publicados_3011/`. **APROVADO pelo usuário 30/11.**
- Pendentes com id temporário: giro parado (VirarE/D), nado/NadoParado, Entrada/Saída da água, montar/descer, poderes, #cabeca. Place salvo na nuvem, versão 7, com autorização do usuário.

### Giro parado (VirarEsquerda/VirarDireita) publicado — 30/11/2026
- Assets **VirarEsquerda 82471416307303**, **VirarDireita 97123195839330** (autorizado "Pode seguir"; conferidos idênticos aos instalados). Ligados no place (TestePlay 316231572; pré-carga 733329843; backup `ServerStorage.Crocodilo_ANTES_Virar`).
- 2 clientes: em B os giros carregam com o asset publicado (1,50 s) e, no giro parado sem cavaleiro, aparecem com peso total. Montado, o giro só aparece por instantes (o controle passa logo ao Andar — comportamento existente).
- Artefato do teste: o `require` do módulo pela ferramenta criou uma 2ª cópia do PoderesTeste e causou Repouso duplicado no 1º giro; não é defeito do jogo. Detalhes em `studio/publicacao_piloto_repouso_2911/lote_virar_3011/LEIA-ME.md`. **APROVADO pelo usuário 30/11; place salvo na nuvem versão 8.**

### Lote água publicado e testado com 2 clientes — 01/12/2026
- Assets: **Nado 98374193582785**, **NadoParado 139656538196694**, **EntradaAgua 82314102290960**, **SaidaAgua 72402530505858** (autorizado; conferidos idênticos). Ligados no place (TestePlay 460645599; pré-carga 222745629 com 9 clipes; backup `ServerStorage.Crocodilo_ANTES_Agua`).
- 2 clientes: em B a locomoção inteira (terra e água, com entrada/saída) aparece com assets publicados, sem clipe temporário. Vídeo `review/agua_publicada_0112/`. Aguarda avaliação; place NÃO salvo após este lote.
- **Locomoção montada completa em multiplayer** (Repouso, Andar, Corrida, Virar E/D, Nado, NadoParado, EntradaAgua, SaidaAgua = 9 clipes publicados). Pendentes: montar/descer, poderes, #cabeca.

### Contato na margem (terra–água–terra) — 01/12/2026
**Status:** lote água NÃO aprovado pelo usuário (correção do registro anterior). Esta etapa só revisou o contato na margem; montar/descer e poderes não foram tocados.

**Diagnóstico (servidor local + medições por pata):**
- Terra/rampa/crista montado: sem defeito (patas no apoio 0,80; inclinação do corpo segue a encosta, +23° na crista, −18° descendo).
- **Defeito 1 (reproduzido):** na água rasa junto à margem o corpo ficava na altura fixa de flutuação e as patas da frente entravam no barranco (MaoE −3,36).
- **Defeito 2 (reproduzido):** na saída em diagonal o estado oscilava terra→água→terra (12,2/13,5/14,6 s).

**Correção instalada no Edit (`PoderesTeste` 630349150 → 133363751; backup `ServerStorage.Crocodilo_ANTES_Margem`):**
1. Histerese de 0,6 stud para sair do estado água (`prof >= olhos − 0,6` enquanto está na água).
2. Na água, piso pelo apoio do terreno: se o apoio das 4 patas pedir pivô mais alto que a flutuação, sobe até ele (velocidade de subida em terra).

**Resultados depois da correção:** MaoE −3,36 → −0,32; 4 transições limpas (saída reta + diagonal). ~1 s de patas a ~2 studs logo após sair = pose do clipe SaidaAgua (pivô na altura certa), não do controlador. Descida mais íngreme (−31° a −34°): correção da frente satura (2,2) e sobra −0,39 → limite do `incl_max` 35 (parâmetro aprovado, não alterado).

**Demonstração com 2 clientes** (A = Player1 controla, B = Player2 observa; movimento pelo atributo `TESTE_MontariaDir` — não valida teclado/toque; sem Corrida; nenhum teleporte no trecho de contato):
- Parte 1 (entrada): terra → margem → entrar → nadar → parar → voltar. Faixas iguais em A e B: Repouso → Andar → EntradaAgua → NadoParado → Nado → SaidaAgua → Andar → Repouso. Vídeo: `review/margem_terra_agua_terra_0112/Crocodilo_Margem_TerraAguaTerra_0112_A-geral-esq_B-lateral-dir.mp4` (30 s; o limite de 30 s da captura cortou a saída).
- Parte 2 (saída, sentido inverso, regravada): parado na água → nada de volta → sai (6,5 s) → anda 5 s em terra → para → Repouso (15,5 s). Vídeo: `.../Crocodilo_Margem_Saida_0112_A-geral-esq_B-lateral-dir.mp4` (20 s). A entrada até a água antes da parte 2 foi feita andando (sem teleporte), fora da gravação.
- Repouso final em B: patas MaoD/MaoE/PeD/PeE todas a 0,80 do chão (apoio), estado terra, uma única faixa = Repouso publicado (Length 4,00, peso 1).
- Quadros: `quadros_parte1.jpg`, `quadros_saida.jpg`; comparação com a referência (só proporção): `comparacao_referencia.jpg`. O vídeo anterior (`agua_publicada_0112`) não mostra a margem; a comparação de contato com a versão anterior é pelas medições acima.

**Limitações:** em B, a folga mínima geral −5,95/−4,79 ocorreu parado no pé da rampa externa da ilha (mais íngreme que 35°), fora da margem do lago; não corrigido (sem defeito reproduzido na margem). Dois clientes no Studio ≠ app publicado nem celular. **Place salvo na nuvem versão 11** (01/12, autorizado pelo usuário: lote água + correção da margem). Salvar não equivale a aprovar o lote.

### Saída da água com apoio + término em terreno quase plano — 01–02/12/2026
**Status:** lote água continua SEM aprovação do usuário; esta etapa só tratou a aparência de patas suspensas na saída. Montar/descer e poderes não foram tocados.

**Medição usada:** "sola" = menor altura acima do terreno entre 4 pontos da sola de cada pé (dedos, calcanhar, lado interno, lado externo), tirados da malha do GLB (vértices com peso > 0,3 no osso do pé, faixa de 0,12 acima do ponto mais baixo) e levados ao osso no Studio. No GLB o osso do pé fica 0,78–0,80 acima da sola com o pé plano, então "osso a 0,80" = sola encostada se o pé estiver plano.

**Causa comprovada (servidor + 2 clientes, mesma rota, código anterior 133363751):** o SaidaAgua repete nos primeiros 0,6 s as patas recolhidas do nado (pé 2,0–2,2 acima da sola no rig, conferido por cinemática a partir do JSON) e só desce as patas em 0,6–1,2 s; o servidor já apoia o corpo no chão ao virar "terra". Em B: 4 solas +1,0 a +1,7 por 0,6–0,8 s, depois pontas da frente −0,52. Não era histerese, resíduo de fade nem acúmulo do apoio procedural.

**Correção (PoderesTeste 133363751 → 175861205; backup `ServerStorage.Crocodilo_ANTES_SaidaApoio`):** ao sair da água o SaidaAgua começa em 0,5 s do clipe (pose ainda de nado, início da descida do próprio clipe); o fim da transição continua em 1,4 s do clipe (0,9 s). `MC.saida_inicio` [PROVISÓRIO]; retorno = `saida_inicio = 0`. JSON, rig e asset 72402530505858 intactos; histerese e apoio na água rasa preservados.
- Tentativa intermediária rejeitada (por mim): início em 1,0 s → a mistura Nado→pata apoiada girou as patas por baixo do chão (−1,1 por ~0,1 s) e a transição curta fez a Corrida piscar (peso até 0,30). Simulação fora do Studio: início ≥ 0,8 s gera −0,8 a −0,97; início 0,5 s = 4 patas no ar por 0,15 s, mínimo −0,28 (igual ao clipe original).

**Depois (2 clientes; A = Player1 controla, B = Player2 observa; movimento pelo atributo de teste `TESTE_MontariaDir`, não valida teclado/toque; sem teleporte no trecho):** duas passagens iguais — 4 patas no ar ~0,13–0,14 s após virar "terra" (antes 0,6–0,8 s); sola mínima −0,46/−0,50 por ~0,4 s (pata esticando no próprio clipe; antes −0,52); sem Corrida; sequência igual em A e B: NadoParado → Nado → SaidaAgua → Andar → Repouso, no máximo 2–3 faixas.
- **Término:** nenhuma encosta externa chega ao chão plano dentro de 35° (todas ≥ 36° + degrau de 2–4 studs na base); término no platô sul do alto da margem (3° frente / 8° lado). Repouso: ossos 0,80; solas −0,35/−0,17/+0,10/−0,17; estado terra; uma faixa (Repouso publicado, peso 1); sem acúmulo em 16 s.
- Na volta de câmera a pata traseira esquerda parece no ar vista do lado do lago: oclusão (câmera abaixo da borda; sola medida −0,17). Do lado do platô as 4 patas aparecem apoiadas. No 1º diagnóstico, −0,50 numa ponta veio de ondulação do terreno (0,9 stud em 1,5 stud) — relevo, não controle.
- Evidência: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/saida_apoio_0112/` (LEIA-ME lá).

**Limpeza do place de teste (02/12, autorizada pelo usuário):** 3,70 M → 150.532 objetos. Removidos: `ServerStorage.Dragoes_Fora_do_Teste` (3,37 M), `Crocodilo_Piloto.Animacoes_ANTES_O1` (115 k), `RBX_ANIMSAVES` (63 k), `ConfigDev_Montaria`; no Workspace os 5 dragões, 4 cenas de importação e `Laboratorio_IA`; scripts/pastas dos dragões (RS: Combate/Montaria/VFX_Dragoes, MovimentoVivo, Comportamento_Dragoes; SSS: IA_Dragao, Combate_Dragao e 4 servidores; 5 LocalScripts). Nenhum script do croc os usava; 81 clipes e hashes do croc iguais. Teste com 2 clientes no place limpo: monta, entra/sai da água, Repouso; 9 clipes pré-carregados; sem erro de script (aviso `rbxassetid://203785492 Asset type does not match` não está no place — vem do ambiente de teste). Restauração: versão 11 na nuvem tem tudo.

**Salvo na nuvem:** versão 16 (02/12, autorizado pelo usuário; o número pulou de 11 para 16 por salvamentos intermediários do Team Create). Salvar não equivale a aprovar o lote.

**Limitações:** dois clientes no Studio ≠ app publicado/celular; 0,5 s é provisório; o platô não é perfeitamente plano.

### Montar/descer publicados e testados com 2 clientes — 02/12/2026
- Assets (autorizado, conta 4975569556): **Montar 122767854317027**, **MontarDireita 132319615303119**, **Desmontar 121253110497637**, **DesmontarDireita 131118931085284**; conferidos idênticos ao instalado (CFrame ≤ 1,8×10⁻⁷).
- Ligados no place (TestePlay 771103137, pré-carga 608630529, 13 clipes publicados; backup `ServerStorage.Crocodilo_ANTES_Montaria_Publicada`).
- 2 clientes: B vê os 4 clipes publicados (4,00/3,60 s, peso 1), sincronia com o cavaleiro ≤ 0,02 s, sem duplicata nem clipe temporário. Vídeos em `review/montaria_publicada_0212/`. Place salvo na nuvem versão 17 (autorizado). Aguarda avaliação do usuário.
- Observação pré-existente: montado em encosta o corpo segue a inclinação; parado sem cavaleiro fica reto.
- Pendentes: poderes e `#cabeca` ainda temporários; app publicado/celular não testados.

### Poder Cauda de Maré publicado e testado com 2 clientes — 02/12/2026
- Assets (autorizado, conta 4975569556): **CaudaDeMare 124530233980549**, **CaudaDeMareTerra 78907488657414**, com os marcadores `arma`/`impacto_cauda`/`fim_varredura` (o gerador deste lote passou a gravar KeyframeMarkers igual ao AdaptadorCrocodilo; conferidos idênticos).
- Ligados (TestePlay 866146266, pré-carga 885899776, 15 publicados; backup `Crocodilo_ANTES_Cauda_Publicada`).
- 2 clientes: B vê os clipes publicados; o servidor dispara a onda no `impacto_cauda` com o asset publicado (terra: acerto no boneco; água: onda alcança a presa). Vídeo `review/cauda_publicada_0212/`. Place salvo na nuvem versão 18 (autorizado). Aguarda avaliação.
- Achado: `Espreita` (temporário) toca ao fim da Cauda na água → 1 quadro sem faixa em B; entra no lote Emboscada/Submersão.
- **Lição:** clipes de poder têm marcadores que o servidor usa para dano/soltura; todo lote de poder precisa publicar com marcadores e testar o efeito no servidor.

### Retorno da Cauda ao estado aquático (e terrestre) — 02/12/2026
**Status:** sem aprovação do usuário (lotes água, montaria e Cauda continuam em avaliação). Medição quadro a quadro (servidor, A e B no relógio do servidor; peso total = soma de WeightCurrent das faixas).

**Medido antes (versão 18, PoderesTeste 175861205):**
| Caso | Em B | Causa |
|---|---|---|
| Sem cavaleiro, água | peso total 0,00 depois da Cauda (> 7 s) = pose de bind | `Crocodilo_Espreita` (estado correto) com id temporário |
| Montado, terra + comando de movimento | peso 0,07 por ~0,27 s | locomoção montada só começava no FIM da Cauda; fim local × Play pela rede |
| Montado, água | sem lacuna nesta medição; servidor tocava Espreita temporária 1 quadro (concorrente) | `M.cancelar` tocava o repouso sem cavaleiro mesmo montado |
| Sem cavaleiro, terra | sem lacuna | Repouso publicado |
O "quadro sem faixa" do teste anterior não se reproduziu quadro a quadro; o mecanismo (latência) explica a intermitência.

**Mudanças (PoderesTeste 175861205 → 850495194; backups `Crocodilo_ANTES_RetornoCauda`, `Crocodilo_ANTES_Espreita_Publicada`):**
1. Poder montado Cauda: a camada de locomoção fica no repouso do meio (Repouso/NadoParado, Movement) por baixo do clipe Action em vez de parar.
2. `M.cancelar`: montado não toca o repouso sem cavaleiro (a locomoção montada assume).
3. Cauda sem cavaleiro NA ÁGUA: `NadoParado` (Movement) por baixo; `M.cancelar` o retira (`pararLoco 0.3`) quando a Espreita entra. Terra sem cavaleiro: sem camada de baixo.
4. Descer durante a Cauda: encerra a Cauda antes do Desmontar (antes o fim da Cauda parava o Desmontar e tocava Repouso). Só a Cauda.
5. **Espreita publicada** (autorizado): **80474146755728**, conferida idêntica (CFrame ≤ 2,4×10⁻⁷); TestePlay 252602892, pré-carga 37803689 (16 publicados).
- Tentativa rejeitada no caminho: o mesmo clipe (Espreita) nas duas camadas → no cliente as duas faixas viram uma e parar a de baixo apagou a de cima (B ficou sem faixa). Regra: **nunca o mesmo clipe em duas camadas**.
- Nenhuma mudança em dano, tempo, alcance, regras, rig ou clipes.

**Depois (2 clientes; A = Player1 por eventos disparados por script — painel e `Comando`; B = Player2):**
- Sem cavaleiro, água: peso mínimo 1,00 (Cauda → NadoParado por baixo → Espreita); Espreita contínua depois.
- Montado, terra + movimento: 1,00 (antes 0,07). Montado, água + movimento: 1,00.
- Onda/dano uma única vez por lançamento, disparada no marcador `impacto_cauda`.
- Interrupções: cancelar pelo painel aos 0,47 s → FIM "painel", sem onda; remover o crocodilo aos 0,45 s → FIM "crocodilo_removido", sem onda nem ação tardia, novo crocodilo com Repouso em B; descer aos 0,47 s → FIM "desmontar", sem onda, B vê o Desmontar publicado.
- Nenhuma faixa duplicada e nenhum id temporário nos caminhos testados.
- Vídeos (emulador de celular, 272×608): `review/retorno_cauda_0212/` (sem cavaleiro na água; montado em terra com movimento).
- Teste aberto pelo próprio Claude com `StudioTestService:ExecuteMultiplayerTestAsync(2, {})`.

**Pendências separadas:** fim de QUALQUER descida: o Desmontar termina no cliente antes do Repouso chegar (B: peso 0,25 por alguns quadros) — fluxo de montaria, não tratado aqui. Saída da água (início 0,5 s) segue em avaliação; ícones do HUD em fallback; poderes Mordida/Emboscada/Submersão ainda temporários. Dois clientes no Studio ≠ app publicado/celular.

**Complementos do retorno da Cauda (02/12, mesmo código PoderesTeste 850495194; teste aberto pelo Claude):**
- **Ordem dos marcadores no servidor** (faixa CaudaDeMareTerra publicada, sem cavaleiro em terra): `arma` em 0,217 s → `impacto_cauda` 0,567 s → `fim_varredura` 0,783 s → fim 1,500 s; onda de lama 0,90 s após o Play (= impacto), acerto único no Boneco_Cauda.
- **Sem cavaleiro em terra (remedido):** fim da Cauda → Repouso com queda em B (peso 0,22 → 0,00 por ~0,13 s; latência). NÃO corrigido: a única camada de baixo seria o mesmo Repouso, e o mesmo clipe em duas camadas apaga a faixa no cliente. Início de qualquer poder sem cavaleiro: 1 quadro com peso 0,17 (repouso parado na hora + clipe novo com mistura 0,1) — já existia. Proposta (para decidir): repouso-base sem cavaleiro em camada própria permanente ou um idle de terra distinto para cobrir trocas.
- **Cavaleiro morre aos 0,45 s da Cauda montada:** DESMONTAR (cavaleiro_invalido), FIM fim_cauda; `arma` disparou, `impacto_cauda` não → sem onda/dano; fase livre (sem estado preso); B: Repouso → Cauda → Repouso, peso mínimo 1,00, sem duplicata nem temporário.
- **Observação (já existia):** interrompida no início, a Cauda deixa o corpo girado 4–11° do rumo inicial (sem estalo). Recuperar o giro na interrupção = decisão de regra/sensação, não alterado.
- Vídeos: `review/retorno_cauda_0212/` (sem cavaleiro na água, sem cavaleiro em terra, montado em terra com movimento); prancha `comparacao_referencia_antes_depois.jpg` (referência só para proporção; antes × agora em B).

### Fim da descida (Desmontar → Repouso) sem lacuna — 02/12/2026
**Status:** sem aprovação do usuário. Pedido: `DOCS/pedidos/2026-12-02-crocodilo-corrigir-fim-descida.md` (atualiza o de "descer-retorno-sem-lacuna").

**Causa comprovada (código anterior, 2 clientes, servidor/A/B no relógio do servidor):** no fim da descida `T.tocar("Crocodilo_Repouso", 0.25)` parava o Desmontar NA HORA (`Stop(0)`) e o Repouso subia de 0 em 0,25 s sem nada por baixo — ordem de parada/início com mistura de um lado só (não fim natural nem latência). B: peso 0,20 / 0,05 / 0,07 (lado E / lado D / descer durante a Cauda), ~0,2 s de pose de bind. O início da descida já cruzava certo (Repouso Movement sai 0,2 s, Desmontar entra 0,15 s).

**Mudança (backup `ServerStorage.Crocodilo_ANTES_FimDescida`):**
- `TestePlayCrocodilo` 252602892 → **875592733**: `M.parar(fade)` e `M.tocar(nome, misturar, vel, pararFade)` — parâmetro opcional; sem ele tudo continua parando na hora como antes.
- `PoderesTeste` 850495194 → **225177534**: fim da descida `T.tocar("Crocodilo_Repouso", 0.25, nil, 0.25)` (troca cruzada). Duração da descida, liberação do cavaleiro, estado final e camadas iguais; sem o mesmo clipe em duas camadas.
- Retorno: tirar o 4º argumento (ou restaurar o backup).

**Depois (2 clientes; A = Player1 por eventos disparados por script):**
- Lado E: peso mínimo em B 0,94 (Desmontar segura a pose final 3,60 enquanto sai; Repouso entra). Lado D: 1,00. Duas descidas seguidas: 1,00. Descer durante a Cauda: 1,00 (FIM "desmontar", sem onda). Cavaleiro morre no meio da descida: uma só liberação, 1,00. Remover o crocodilo no meio da descida: CROCODILO REMOVIDO + cavaleiro liberado, sem DESMONTADO tardio; novo crocodilo com Repouso; nada no modelo antigo.
- Em todos: cavaleiro solto (Sit falso, sem assento, raiz não ancorada), HUD removido; sem faixa duplicada; sem id temporário.
- Regressão: Cauda montada terra e água e sem cavaleiro na água = peso mínimo 1,00; onda/dano uma vez.
- Vídeo (emulador de celular 288×624; o crocodilo não aparece inteiro no quadro vertical): `review/fim_descida_0212/` + câmera lenta antes/depois e prancha (antes = vídeo paisagem de 02/12, depois = vertical; escala diferente).

**Achados (não alterados):**
- Descer DENTRO da água termina em Repouso (idle de terra) — já era assim; trocar por Espreita = mudança de regra, aguarda decisão.
- Início de Montar às vezes com peso 0,44 em B (o repouso para na hora quando o clipe começa) — mesmo padrão geral de início; fora do escopo.
- No cliente o Repouso tocado sem cavaleiro aparece com prioridade Movement (o cliente reaproveita a faixa já carregada pela locomoção montada).
- Pendente separado: Cauda sem cavaleiro em terra (queda ~0,13 s no fim) e início de poderes sem cavaleiro. Saída da água em avaliação; ícones em fallback; Mordida/Emboscada/Submersão temporários.
- A ponte de integração do Studio caiu uma vez no meio dos testes e voltou sozinha (Studio seguiu aberto).

### Lote — Continuidade das animações de montaria e Cauda — 02/12/2026
**Status:** lista do lote aprovada pelo usuário no chat da criatura ("APROVO"); itens **aguardam avaliação item por item** (nada aprovado ainda). Pedido: `DOCS/pedidos/2026-12-02-pantano-crocodilo-continuidade-montaria-cauda.md`.

**Base:** TestePlay 875592733 / PoderesTeste 225177534 (backup `ServerStorage.Crocodilo_ANTES_LoteContinuidade`). **Final:** TestePlay **653597239**, PoderesTeste **17938095**, pré-carga 37803689 (sem mudança). Mesmas mudanças no arquivo local e no Edit.

**Mudanças (todas troca cruzada local, com RETORNO comentado no código):**
- `TestePlay`: `M.parar(fade, exceto)` — `exceto` = faixa que continua tocando.
- Entrada do Montar: `T.tocar(acao, 0.15, nil, 0.15)` (antes B 0,44).
- Fim do Montar: `T.parar(0.35)` no lugar de `T.parar()` (antes servidor/B 0,05–0,19).
- Início da Cauda: `T.tocar(clipe, 0.1, nil, 0.1)` (antes 1 quadro 0,17).
- Fim da Cauda sem cavaleiro em terra: o Repouso (mesma faixa Action) começa 0,35 s antes do fim do clipe e não é parado pelo `M.cancelar` (antes 0,22 → 0 por ~0,13 s). Sem o mesmo clipe em duas camadas.
- `M.cancelar`: o clipe do poder sai em 0,2 s (`T.parar(0.2, exceto)`) enquanto o repouso entra (antes B 0,31 ao cancelar).
- Cavaleiro morto na SUBIDA (achado no lote): `T.tocar("Crocodilo_Repouso", 0.2, nil, 0.2)` no caminho imediato do `desmontar` (antes B 0,25).
- Correções anteriores preservadas (fim da descida, NadoParado por baixo na água, descer durante a Cauda, `saida_inicio` 0,5, histerese da margem).

**Testes (2 clientes do Studio abertos pelo Claude; A = Player1 por eventos disparados por script; B = observador; peso somado das faixas por quadro no relógio do servidor):**
- Cauda sem cavaleiro em terra + Montar E/D: B mínimo 1,00; marcadores arma 0,217 → impacto_cauda 0,567 → fim_varredura 0,783; uma onda e um acerto.
- Descer E, montar/descer D, duas descidas; Cauda montada em terra e na água; descer na água; Cauda sem cavaleiro na água: B 1,00.
- Cancelar aos 0,47 s (sem onda) e 1,10 s (onda já tinha saído, 1x): B 1,00. Descer aos 0,45 s da Cauda: FIM "desmontar", sem onda.
- Remover durante a descida: cavaleiro liberado 1x, nada no modelo antigo; novo crocodilo com Repouso.
- Morte na subida: B 1,00; morte na descida: B 0,97, DESMONTADO 1x. HUD removido e cavaleiro solto em todos.
- Sequência normal completa (terra → montar D → Cauda → água → Cauda → sai → descer D): B 1,00, sem duplicata, sem id temporário.

**Vídeo:** `review/lote_continuidade_0212/Crocodilo_LoteContinuidade_0212_capitulos.mp4` (1280×720; A em cima, B embaixo, painel de resultados). Cap. 1 Lacunas 0:00–0:42 · Cap. 2 Continuidade 0:42–3:23 · Cap. 3 Demonstração 3:23–4:28. Brutos `bruto_cap*`; prancha `comparacao_referencia_lote.jpg` (referência só para proporção).

**Limitações / pendências (não alteradas):**
- 1º uso de um clipe publicado no servidor demora ~0,33 s para carregar (servidor com Desm/Montar a peso 0 nesse intervalo; 1ª onda da Cauda sai em 0,90 s em vez de 0,57). B não mostrou queda. Proposta: pré-carga no servidor (decisão pendente).
- "Novo crocodilo" do painel: em B, 1 quadro sem faixa + Repouso subindo de 0 ao nascer; `croc_agua` troca Repouso→Espreita na hora (0,08). Ambos são ferramentas de teste (posicionar), não fluxo de jogo.
- Captura de vídeo do Studio para em 30 s: a sequência do cap. 3 foi gravada em 2 partes da mesma execução; ~11 s de nado parado fora do vídeo (registro por quadro contínuo, B 1,00). O 2c do vídeo ainda mostra o cancelamento antigo (refeito no 2d).
- Provisórios sem mudança: `saida_inicio` 0,5; ícones em fallback; Repouso após descer na água; rumo residual 4–11° após interromper a Cauda.
- Dois clientes do Studio ≠ aplicativo publicado ou celular. Place NÃO salvo na nuvem (versão 18 na nuvem).
- Consultas ao Codex: nenhuma.

### Lote — Chão sem cavaleiro, botões à direita, sem tutorial, ícones como imagens — 02/12/2026
**Decisões do usuário (02/12/2026, chat da criatura):** ícones dos poderes enviados como IMAGENS pequenas (os 14 ícones já desenhados, só um "iconezinho" por poder); Correr do celular ACIMA do arco de poderes; no PC também tudo à direita; nada de tutorial ao montar, mas o botão "?" continua (abre só ao tocar). Lista do lote aprovada ("Aprovo"); o "aprovo" autoriza enviar só as 14 imagens dos ícones. Salvar na nuvem continua exigindo autorização à parte.

**Execução (02/12, em andamento; nada aprovado ainda).** Backup `ServerStorage.Crocodilo_ANTES_ChaoBotoes` (HUD, PatasNoChao, PoderesTeste, TestePlay, Painel). PoderesTeste **957205150**, MontariaCrocodilo_Cliente **682406954** (local = Edit).
- **Item 1 — chão sem cavaleiro:** `posicionar` em terra usa o apoio das 4 patas (`apoioTerreno` + `alturaPivo`, agora `M.alturaPivo`); ao montar, a inclinação da montaria parte da pose atual do corpo. Medido no servidor (2 clientes): prainha (inclinada) 22,9°, patas +0,57 a +0,71 do chão; pose antiga reproduzida (reta, chão do centro): mãos -2,3 a -2,5 (dentro da areia). Montar/descer na prainha e na encosta (parado no meio da rampa, 20,6°), Cauda sem cavaleiro na encosta: corpo parado, nenhum salto por quadro. Vídeos `review/lote_chao_botoes_0212/bruto_item1*`.
- **Itens 2/3 — celular (emulador deitado 750×323):** Correr acima do arco (alinhado à Cauda), Descer e "?" no alto à direita; autoverificação "Problemas nenhum"; a ajuda não abre ao montar (atributo CrocAjudaVista nunca definido); "?" abre a ajuda por toque e toque nela fecha; Correr liga por toque ("CORRENDO"). Capturas `hud_celular_*.jpg`. **PC não testado ainda** (emulador precisa ser trocado na interface).
- **Item 4 — ícones:** 14 PNG 128×128 exportados em `studio/ui/png_icones/` (script `ui/exportar_png_icones.py`). Envio RECUSADO pela ferramenta: a pasta não está aprovada nas permissões MCP do Studio. Nesse teste com 2 clientes os ícones também apareceram como quadrados (EditableImage falha no cliente do teste).

**Conclusão da execução (02/12; aguarda avaliação item por item — nada aprovado).** MontariaCrocodilo_Cliente final **699958503**, PoderesTeste **957205150** (local = Edit).
- **Item 4 — ícones enviados** (autorização só para estes 14; conta 4975569556; tipo Decal, moderação "Approved"); ids da IMAGEM usados no HUD:

| Ícone | Decal | Imagem |
|---|---|---|
| mordida | 122387178661454 | 101951907624274 |
| bote | 102378796326191 | 136299150335246 |
| mergulho | 131387470791404 | 140513979673058 |
| emergir | 123741285647050 | 90843475623475 |
| cauda | 71856733340109 | 75885164153942 |
| correr | 133031981168914 | 106439300482766 |
| descer | 100644154235773 | 108718570240126 |
| emblema | 79957625672924 | 73034310311022 |
| energia | 126596393415896 | 93262438982790 |
| alvo | 87757533677035 | 73644091922643 |
| alerta | 87328403747455 | 105717279839686 |
| info | 118014311568518 | 120587590877633 |
| espera | 81425281164959 | 123535037421763 |
| ajuda | 112590520709548 | 131077296236879 |

  O HUD usa a imagem enviada sempre que o ícone tem id em `IMAGENS` (todos os 14); o EditableImage e o quadrado só entram para nomes SEM id. **Não há reserva se uma imagem cadastrada falhar ao carregar** (correção proposta: mostrar o desenho até a imagem carregar — aguarda decisão do usuário). Retorno: esvaziar `IMAGENS` (não apaga os assets).
- **Testes:** celular em pé (401×720, 2 clientes): ícones visíveis, Correr acima do arco liga/desliga ao toque, autoverificação sem problemas. PC (Play de 1 jogador na janela principal, emulador desligado, 1736×743): poderes 1-4, Correr (Shift · CORRENDO), E·Descer e ? no canto direito, ícones visíveis, ajuda fechada, autoverificação sem problemas. Os clientes do teste com 2 jogadores continuaram emulando celular mesmo com o emulador desligado na janela principal.
- **Vídeo:** `review/lote_chao_botoes_0212/Crocodilo_ChaoBotoesIcones_0212_capitulos.mp4` — Cap. 1 Chão 0:00–1:01 · Cap. 2 Botões à direita 1:01–1:35 · Cap. 3 Sem tutorial 1:35–1:44 · Cap. 4 Ícones 1:44–2:04.
- **Limitações:** celular físico e app publicado não testados; celular deitado gravado antes dos ícones (mesmo layout); na pista de encostas a câmera baixa de B fica atrás do capim em parte do trecho; "antes" do chão é uma reprodução da pose antiga (reto pelo chão do centro), não o código antigo rodando. Place NÃO salvo na nuvem (v18). Consultas ao Codex: nenhuma.

**Salvo na nuvem — 02/12/2026** (autorização do usuário: "Pode salvar"): place 132737040932713 versão **30** (Team Create). Inclui tudo que estava só no Edit desde a v18: retorno da Cauda, Espreita publicada, fim da descida, lote de continuidade e lote chão/botões/ícones. Hashes no momento: PoderesTeste 957205150, TestePlayCrocodilo 653597239, MontariaCrocodilo_Cliente 699958503. Salvar não publica para jogadores. Itens dos lotes seguem aguardando avaliação do usuário.

**Reserva dos ícones — 02/12/2026** (pedido do usuário: "Pode fazer"). MontariaCrocodilo_Cliente **17312145** (local = Edit; depois da v30 na nuvem, NÃO salvo). O ícone nasce com o desenho anterior (EditableImage; se faltar, quadrado colorido) e só troca para a imagem enviada quando ela carrega (`ContentProvider:PreloadAsync` com um ImageLabel — o id em texto puro dava Failure); se falhar, o desenho fica. Vale também na troca Submersão↔Emergir. Atributos de diagnóstico no ícone: `Nome` e `Fonte` (enviada / desenho (imagem falhou)).
- **Teste (Play de 1 jogador, PC):** carregando: os 9 ícones do HUD com Fonte=enviada; Submersão→Emergir com imagem 90843475623475 (enviada). Falha (variante temporária só no Edit: id da Cauda = 1): Cauda ficou com o quadrado colorido (Fonte "desenho (imagem falhou)"), os outros carregaram; id restaurado e hash conferido. Capturas `review/lote_chao_botoes_0212/reserva_*.jpg`.

**Salvo na nuvem — 02/12/2026** ("Pode salvar"): versão **32** (Team Create), com a reserva dos ícones. Hashes: PoderesTeste 957205150, TestePlayCrocodilo 653597239, MontariaCrocodilo_Cliente 17312145. Não publicado. Itens dos lotes aguardam avaliação do usuário.

**APROVADO pelo usuário — 02/12/2026** ("Aprovo o lote, já terminou tudo"): lote chão sem cavaleiro + botões à direita (celular e PC) + sem tutorial ao montar + ícones como imagens (com a reserva). Versão na nuvem: 32. Pendentes fora do lote: celular físico e app publicado não testados; commit não autorizado.

**APROVADO pelo usuário — 02/12/2026** ("Sim, aprovado"): lote Continuidade das animações de montaria e Cauda (itens 1 Lacunas, 2 Continuidade e interrupções, 3 Demonstração consolidada). Nuvem v32. Provisórios do lote seguem como estavam (saida_inicio 0,5; Repouso após descer na água; rumo residual 4–11° após interromper a Cauda); pré-carga dos clipes no servidor segue como proposta.

### Lote — Mordida e agarrão em multiplayer — M0 02/12/2026
**M0 (só leitura):** nenhum clipe da Mordida/agarrão está publicado (id temporário = invisível em cliente real). Clipes de corpo inteiro acionados: Mordida, MordidaLateralEsquerda/Direita, BoteAquatico, SegurarPresa/SegurarPresaAgua/SegurarLadoE/D (pares _Boca0/_Boca1), MordidaEsmagadora/EsmagarLadoE/D (pares), SoltarPresa, ArremessarPresaE/D (pares) = 22. Marcadores: fecha_boca 0,47 (laterais), chicotada 0,30/fecha_boca 0,63/volta_agua 1,00 (bote), crava1 0,50/crava2 1,23 (esmagar), solta 0,13 (SoltarPresa) e 0,43 (arremesso); Mordida frontal sem marcador (estalo por tempo no código). Montado: cópias "#cabeca" criadas em tempo de execução.
**Decisões do usuário (02/12/2026):** montado = medir quais cópias "só cabeça" são realmente pedidas e publicar só essas (com autorização específica); Giro (RolarDaMorte) FORA deste lote; ArrastarPresa (Finalização) fora.

**Medição dos clipes pedidos (02/12, 2 clientes, log "id TEMPORARIO" do servidor):**
- Sem cavaleiro: Mordida; SegurarPresa_Boca0/1; SegurarLadoE_Boca0/1; ArremessarPresaE_Boca0/1 e D_Boca0/1; BoteAquatico; SegurarPresaAgua_Boca0/1; SoltarPresa.
- Montado (cópias "#cabeca"): Mordida, SegurarPresa_Boca0/1, SegurarLadoD_Boca0/1, ArremessarPresaD_Boca0/1, BoteAquatico, SegurarPresaAgua_Boca0/1. Por simetria/cone também entram as do lado E, SoltarPresa e as MordidaLateral E/D (cone montado 25° > bote frontal 20°).
- MordidaEsmagadora/EsmagarLado só são usadas na Finalização (fora do lote). Os clipes que a PRESA de teste toca (Levantar, DescansoDeitado, Morte) também ficam fora (bonecos de teste).
- Observações (sem mudança): a mesma presa pequena em terra às vezes dá "não cabe" (HumanoidRootPart, "parte de trás 1,92 não entra") e às vezes é capturada — depende do estado da presa; montado em terra, uma pegada soltou aos 3,45 s ("seção 2,70 não cabe mais no vão"); montado na água, uma tentativa deu só mordida (ajuste 2,12 > 1,5).
- Incidente: um `require` do PoderesTeste pela ferramenta pode ter criado uma 2ª instância; o teste foi reiniciado do zero e as medições acima são do teste limpo (exceto a comparação reto x inclinado, refeita depois).

**Execução (02/12, em andamento; nada aprovado ainda).** Backup `ServerStorage.Crocodilo_ANTES_MordidaMultiplayer`.
- **Publicação (autorização do usuário "Autorizo os 34"):** 34 animações na conta 4975569556 (17 de corpo inteiro + 17 "_cabeca" com peso 0 fora de cabeça/pescoço/boca/olhos), geradas de `clipes/*.json` por `studio/publicacao_piloto_repouso_2911/lote_mordida_0212/gerar_kfs_clipe.py` (opção `cabeca`), conferidas antes (rbxmx x instalado: quadros, poses, laço, marcadores e 2 somas de controle — `comparar.py`, 17/17) e depois (asset baixado x instalado, 34/34). Moderação "Approved".

| Clipe | Asset |
|---|---|
| Crocodilo_Mordida | 72004981078940 |
| Crocodilo_MordidaLateralEsquerda | 114892657992087 |
| Crocodilo_MordidaLateralDireita | 70992993502170 |
| Crocodilo_BoteAquatico | 129087476974434 |
| Crocodilo_SegurarPresa_Boca0 | 108392140876823 |
| Crocodilo_SegurarPresa_Boca1 | 134564666180807 |
| Crocodilo_SegurarPresaAgua_Boca0 | 75360754363165 |
| Crocodilo_SegurarPresaAgua_Boca1 | 134425263178864 |
| Crocodilo_SegurarLadoE_Boca0 | 95139224181077 |
| Crocodilo_SegurarLadoE_Boca1 | 115847774517709 |
| Crocodilo_SegurarLadoD_Boca0 | 113223739495027 |
| Crocodilo_SegurarLadoD_Boca1 | 90834414689234 |
| Crocodilo_SoltarPresa | 138815185476805 |
| Crocodilo_ArremessarPresaE_Boca0 | 115620562008654 |
| Crocodilo_ArremessarPresaE_Boca1 | 93397545092509 |
| Crocodilo_ArremessarPresaD_Boca0 | 115950471469008 |
| Crocodilo_ArremessarPresaD_Boca1 | 90070290532869 |
| Crocodilo_Mordida_cabeca | 116030693334621 |
| Crocodilo_MordidaLateralEsquerda_cabeca | 76882314346355 |
| Crocodilo_MordidaLateralDireita_cabeca | 113398396469759 |
| Crocodilo_BoteAquatico_cabeca | 70932716536313 |
| Crocodilo_SegurarPresa_Boca0_cabeca | 138370445147582 |
| Crocodilo_SegurarPresa_Boca1_cabeca | 133528330506658 |
| Crocodilo_SegurarPresaAgua_Boca0_cabeca | 102542561359601 |
| Crocodilo_SegurarPresaAgua_Boca1_cabeca | 73769824506940 |
| Crocodilo_SegurarLadoE_Boca0_cabeca | 71827929707151 |
| Crocodilo_SegurarLadoE_Boca1_cabeca | 98795067380729 |
| Crocodilo_SegurarLadoD_Boca0_cabeca | 75078469642539 |
| Crocodilo_SegurarLadoD_Boca1_cabeca | 111656997198515 |
| Crocodilo_SoltarPresa_cabeca | 120242391879928 |
| Crocodilo_ArremessarPresaE_Boca0_cabeca | 110241271733650 |
| Crocodilo_ArremessarPresaE_Boca1_cabeca | 107660554076019 |
| Crocodilo_ArremessarPresaD_Boca0_cabeca | 87181533729143 |
| Crocodilo_ArremessarPresaD_Boca1_cabeca | 131863247659924 |

- **Ligação:** `TestePlayCrocodilo` `PUBLICADOS` (+34; cópias como `"<clipe>#cabeca"`) e pré-carga do cliente (+34). Hash TestePlay 767503467, PreCarga 119059378.
- **Correções (PoderesTeste 496305128):** troca cruzada em `tocarPar`, início da mordida/bote, SoltarPresa, virar/aproximar; repouso antecipado (0,35 s antes do fim, só sem cavaleiro) na mordida sem pegada, arremesso e SoltarPresa; `aposBote` uma vez só; cavaleiro que sai à força com o AGARRAO em curso deixa o corpo no repouso da locomoção e o par da cabeça segue (antes: Repouso de corpo inteiro parava o par e a boca fechava dentro da presa, penetração 2,09; + faixa duplicada). Cauda inalterada.
- **Pré-carga no servidor (proposta antes; necessária aqui):** `TestePlay.preCarregar` carrega as faixas dos publicados no Animator ao iniciar e ao recriar o crocodilo. Motivo medido: 1º uso de cada clipe publicado ficava 0,4–0,9 s sem peso no servidor e a pegada (medida na pose da boca do servidor) saía errada. Depois: servidor sem quedas além do reposicionamento do painel; pegada direta.
- **Medido (2 clientes, celular em pé no emulador):** sem cavaleiro em terra (captura, 3,07 s, arremesso 8 studs) e água (captura, 3,50 s, SoltarPresa no marcador), boneco humano (mordida simples, dano 10 uma vez); montado: mordida andando com cópias "_cabeca" por cima da locomoção (captura de lado, arremesso), mordida no vazio, bote na água (mordida simples — ajuste 3,13 > 1,5, já existia). B: todas as trocas do agarrão em 1,00 (montado ≥ 0,90); sem id temporário nem faixa duplicada; distância presa–boca igual em servidor e B. Marcadores em ordem.
- **Robustez:** porte médio escapa aos 2,43 s (pela verificação de seção, 0,07 s antes do temporizador; a presa cai em vez de fugir — já existia, sem mudança); cancelar solta na hora; presa morta solta na hora; crocodilo removido solta a presa (bonecos são ancorados de fábrica, sem resíduo) e o novo crocodilo vem limpo; cavaleiro morto na pegada → corrigido (reteste pendente).
- **Observações:** o "não cabe" que aparecia às vezes em terra vinha do boneco de teste ainda na pose de caída do arremesso anterior ("Bonecos de pé" reposiciona mas não para a animação do boneco).

- **Atualização (02/12, noite):** cavaleiro morto com a presa na boca — a 1ª correção (repouso da locomoção por baixo) segurou a presa certo, mas no fim deixou o MESMO clipe Repouso em duas camadas (locomoção + repouso antecipado; servidor `dup1`) e o observador ficou ~0,5 s sem pose. Trocada por: par "só cabeça" → mesmo par de CORPO INTEIRO (troca cruzada) + locomoção sai (PoderesTeste **662203720**). Reteste pendente.
- **Instabilidade do encaixe (achado, já existia — também com clipes temporários antes das mudanças):** na mesma cena (presa pequena em terra), cerca de 4 em 9 tentativas deram "não cabe" na entrada (seção 2,0–2,2 x folga 1,52) e cerca de 5 em 13 pegadas soltaram antes do tempo pela reverificação ("seção 2,1–2,7 não cabe mais no vão", aos 1,9/2,4/3,95 s); as demais seguraram 3,07 s e arremessaram. Não corrigido: é o algoritmo de encaixe aprovado — decisão do usuário.
- **Vídeos gravados (deitado, 733×391):** `review/lote_mordida_0212/V1_terra`, `V2_agua`, `V3_humano`, `V4_montado` (código antes da última correção; esses fluxos não usam o trecho corrigido), `V9_cavaleiro_morre` (com a correção anterior, mostra o defeito no fim); tentativas com falha em `extras/`.

**Fechamento da execução (02/12; aguarda avaliação item por item — nada aprovado).** PoderesTeste **662203720**, TestePlayCrocodilo **767503467**, PreCarga **119059378** (local = Edit). Place NÃO salvo (nuvem v32).
- **Cavaleiro morto segurando (reteste):** o par "só cabeça" passa para o par de corpo inteiro; segura até o fim (penetração 0,39), arremessa; B mínimo 0,84 (1 quadro no início da locomoção montada, fora do agarrão), sem faixa duplicada.
- **Robustez (gravado):** cancelar, presa morta e crocodilo removido soltam na hora; novo crocodilo limpo. **Regressão:** Cauda sem cavaleiro + montar + Cauda montada + descer: B ≥ 0,92 (1 quadro no fim do Montar), marcadores da Cauda em ordem.
- **Vídeo:** `review/lote_mordida_0212/Crocodilo_MordidaAgarrao_0212_capitulos.mp4` — Cap. 1 Mordida 0:00–0:22 · Cap. 2 Agarrão por tamanho 0:22–0:52 · Cap. 3 Segurar e soltar 0:52–1:23 · Cap. 4 Robustez 1:23–2:29. Brutos `V*_A/B.mp4`; falhas em `extras/`.
- **Pendência principal (decisão do usuário):** instabilidade do encaixe já existente — "não cabe" falso na entrada (~4/9) e soltura antecipada pela reverificação (~5/13, inclusive no porte médio: escape limpo não gravado). Não alterado.
- **Limitações:** capítulos 1–3 gravados com o emulador deitado; capítulo 4 em pé (a orientação dos clientes do teste voltou sozinha), câmeras afastadas para caber o corpo; trechos V1–V4 gravados antes da última correção (não usam o trecho corrigido). Celular físico e app publicado não testados. Consultas ao Codex: nenhuma.

**Decisão do usuário (03/12/2026):** a instabilidade do encaixe ("não cabe" falso na entrada e soltura antecipada pela reverificação) vai para um **lote próprio depois**; não entra neste lote. Dados para esse lote: ~4/9 "não cabe" falso e ~5/13 solturas antecipadas na presa pequena em terra; água estável; vídeos em `review/lote_mordida_0212/extras/`.

**Salvo na nuvem — 03/12/2026** ("Pode salvar"): versão **39** (Team Create), com o lote Mordida e agarrão. Hashes conferidos antes de salvar: PoderesTeste 662203720, TestePlayCrocodilo 767503467, PreCarga 119059378, MontariaCrocodilo_Cliente 17312145. Não publicado. Itens do lote aguardam avaliação do usuário.

**Decisão do usuário (03/12/2026) — agarrar NA ÁGUA:** o corpo do crocodilo fica parado na altura em que está (não afunda antes nem sobe no bote; sem escorregar); só a cabeça/boca faz o bote e a PRESA vem até a boca ao fechar. Só na água (terra fica como está). Substitui a regra de 20/11 "bote na água sobe até a presa".

**Resultado — agarrar na água parado (03/12/2026, só no Edit, NÃO salvo na nuvem; nuvem = v39):** PoderesTeste hash 251353914 (backup `ServerStorage.Crocodilo_ANTES_AguaParado`). Teste com servidor local + 2 clientes, 5 pegadas na presa pequena da água: corpo com Y 9,87 constante (variação 0,00) e deslocamento no plano 0,00 do fechar da boca até soltar; log "corrigiu 0.00, subiu 0.00"; a presa desliza ~2,3 studs até a boca em 0,25 s; segura 3,5 s e solta no marcador. A aproximação nadando ANTES do bote (7–10 studs, clipe Nado) continua como antes. **Achado:** o próprio clipe `BoteAquatico` levanta a cabeça bem acima da água no bote (o corpo não se move, mas a cabeça empina) — pode ser o "subir" que o usuário vê; aguarda decisão. Vídeo: `review/lote_mordida_0212/Crocodilo_AgarrarNaAgua_Parado_0312.mp4` (brutos em `agua_parado_0312/`). Gravar o observador B ao mesmo tempo falhou (timeout) e apagou a gravação de A; vídeo só do controlador.

**Decisão do usuário (03/12/2026) — bote rente na água:** "Bote baixo na água" → clipe `BoteAquatico` NOVO, sem empinar: corpo e raiz sem subir, cabeça avança rente à água virando ~20° de lado, patas recolhidas, mesmos tempos (abre 0,30 / fecha_boca 0,62 / volta_agua 1,0). Vale para o agarrão na água E a emboscada submersa; terra não muda. Lote aprovado com publicação de 2 clipes (corpo + só cabeça). Aceite: cabeça não sai da água acima da linha dos olhos da espreita; corpo parado; presa vem até a boca. Provisório: ângulos e avanço da cabeça. Retorno: ids antigos 129087476974434 / 70932716536313.

**Resultado — bote rente na água (03/12/2026; Edit, NÃO salvo na nuvem; nuvem = v39):**
- Clipe: `scripts/anim_crocodilo.py` `clipe_bote_aquatico` novo (o antigo ficou como `clipe_bote_aquatico_empinado`); JSON antigo em `versao_bote_empinado_0312/`. No Blender: raiz sem subir (0,00), focinho sobe no máximo 0,01 (antigo: 6,01), avanço 0,76. Sem `CR_Crocodilo_Anim.blend` alterado (gerado em pasta temporária).
- Publicados (autorizado no lote): corpo **79430438889860**, só cabeça **70467657980395** (`studio/publicacao_piloto_repouso_2911/lote_bote_rente_0312/ids.txt`). Trocados no Edit: `TestePlayCrocodilo` (hash 656550897), `PreCargaAnimCrocodilo_Cliente` (hash 267834716), KFS `Animacoes.Crocodilo_BoteAquatico` (49 quadros, marcadores chicotada/fecha_boca/volta_agua). Backup: `ServerStorage.Crocodilo_ANTES_BoteRente`. Pendente: StringValue `Dados_Clipes.Crocodilo_BoteAquatico` ainda é do clipe antigo (só usado por `TestePlay.verificar`).
- Teste com 2 jogadores (servidor local): agarrão na água em 3 tomadas — osso da cabeça sobe no máximo 0,04 (antigo ~3,7); corpo Y constante e plano 0,00 na pegada; captura, segura 3,5 s, solta no marcador. Observador B: só o id novo, sem faixa duplicada, peso mínimo 1,00.
- Emboscada submersa: sobe até a espreita e morde sem empinar (cabeça nunca acima do início, máx. 0,01). **Achado:** a investida levou a boca para além da presa ("parte de trás 1,90 não entra") → só mordida, sem agarrar; sem a correção do corpo na água (decisão de 03/12), a investida precisa parar mais cedo. Também no B: peso 0 em quadros da emboscada por `Mergulho`/`AproximacaoSubmersa` com id temporário (já existia, fora do lote).
- Vídeo: `review/lote_bote_rente_0312/Crocodilo_BoteRente_0312_capitulos.mp4` (Antes 0:00; Cap. 1 Agarrão 0:14; Cap. 2 Emboscada 0:41).

**Lote aprovado pelo usuário (07/12/2026) — "Emboscada aquática: contato, continuidade e demonstração"** (pedido `DOCS/pedidos/2026-12-07-pantano-crocodilo-emboscada-aquatica-contato.md`): (1) investida para pela posição real da boca no fechamento (sem mudar boca/alcance/dano/critério de tamanho; várias tentativas contadas); (2) publicar 3 clipes de corpo inteiro — Mergulho, AproximacaoSubmersa, Emersao (autorizado "Aprovo, pode publicar os 3") — ligar ids/pré-carga; interrupções e regressão curta; (3) regenerar Dados_Clipes do bote novo; vídeo 3 capítulos A+B + opinião do Codex. Fora: encaixe em terra e provisórios. Salvar na nuvem continua pedindo autorização. M0: causa provável — parada calculada do pivô ao CENTRO da presa com `ponta_bote` 13,8 − `parar_antes` 0,5 (`PoderesTeste.luau:787`) + avanço de 0,8 do bote novo.

**Resultado — lote Emboscada aquática (07/12/2026; só no Edit/Team Create, NÃO salvo na nuvem; nuvem = v39). Aguarda avaliação item por item.**
- Causa medida (M0): o bote parava `bote_abaixo` 2,0 abaixo da espreita e a investida usava a ponta dos dentes até o centro da presa → no fechamento a presa ficava 4,1 acima e 0,95 atrás do ponto de pegada ("parte de trás 1,90 não entra").
- Correções em `PoderesTeste` (hash final 544002444; backups em `ServerStorage.Crocodilo_ANTES_Emboscada0712`, inclusive `PoderesTeste_antesMira` e `TestePlayCrocodilo_antesTroca`):
  1. o bote da emboscada termina NA espreita (mesma altura do agarrão direto);
  2. a investida para com o ponto de pegada da boca no centro da presa — `ConfigPoderes_Teste.Submersao.pega_frente = 15,25` [PROVISÓRIO, medido] (hash 40163454);
  3. a investida MIRA a presa detectada: o corpo gira até ela durante o bote (limitado ao cone de detecção de 40°) e avança nessa direção (antes ia reto: presa a 9° = boca 4 ao lado);
  4. trocas cruzadas na Submersão (Espreita → Mergulho → AproximaçãoSubmersa → Emersão) e, em `TestePlayCrocodilo.tocar` (hash 312231334), a nova faixa entra ANTES de parar as outras (o B via peso 0,17–0,33 por 1 quadro na troca para o bote).
- Publicados (autorizado "Aprovo, pode publicar os 3"): Mergulho 114150215051527, AproximacaoSubmersa 132964828171959 (loop), Emersao 91238124795990 — ids e pré-carga ligados (`PreCargaAnimCrocodilo_Cliente` hash 298510454). `Dados_Clipes.Crocodilo_BoteAquatico` regenerado do clipe novo (42 comparações com a KFS, diferença 0,0000).
- Tentativas (servidor local + 2 jogadores, presa pequena da água): 26 execuções. Antes da mira: 3 capturas (24/20/32 studs) + 1 erro lateral (9°). Depois da mira: 12 capturas (0°, ±9,5°, -14°, 16 e 24 studs; também com crocodilo recriado), 2 só mordida (+14°, repetido), 1 sem bote (19°: fora do cone de detecção, regra existente). Nas capturas, no fechamento: presa a F 0,36–0,37 / U 2,11–2,14 / R 0,00–0,01 do ponto de pegada; corpo Y 9,87 constante e plano 0,00 na pegada.
- **Achado (fora do lote — encaixe):** a +14° só morde porque o `BoteAquatico` vira a cabeça ~20° para um lado (decisão 03/12) e a presa (caixa 1×2,4) fica ~34° atravessada na boca; o contato é igual ao das capturas (F 0,38 / U 2,08 / R 0,03), quem recusa é o critério de tamanho/encaixe ("parte de trás 1,51 não entra"). A -14° fica ~6° e captura. Também: agarrão direto com a presa já a 15 (sem nadar) → só mordida; a 24 (nada 8,2 antes) captura como em 03/12.
- Interrupções (todas sem erro, presa nunca agarrada inválida, volta à espreita): cancelar no bote (2), presa morta no bote (2, "alvo_invalido"), presa removida (1), crocodilo removido no bote e recriado (2; o novo captura em seguida). Observador B: depois da troca cruzada, peso mínimo 1,00 em todas as medições; sem faixa duplicada.
- Regressão curta: agarrão direto na água (captura, corpo parado), Cauda na água (sem estalo, 0 erros), montar → andar 11,3 studs → desmontar ok. Log: só o aviso antigo do asset 203785492.
- Vídeo: `review/lote_emboscada_0712/Crocodilo_Emboscada_0712_capitulos.mp4` (99,6 s; Cap. 1 Contato 0:00; Cap. 2 Continuidade 0:40; Cap. 3 Demonstração 1:08). Brutos T1–T7 na mesma pasta. A cartela do Cap. 1 diz "11 de 11 tentativas medidas" — leia como 11 tentativas medidas no item 1 (9 capturas, 1 erro antes da mira, 1 fora do cone), não 11 capturas. Opinião do Codex (1/3) em `opiniao_codex_1.txt`.

**Decisão do usuário (07/12/2026) — avaliação do lote Emboscada aquática** (pedido `DOCS/pedidos/` de refação; o usuário confirmou com "ok" a pergunta da supervisão):
- **Item 1 — Contato: APROVADO pelo usuário.**
- **Item 2 — Continuidade e interrupções: APROVADO pelo usuário.**
- **Item 3 — Demonstração: refazer só a evidência** (contato e centralização visíveis, observador B com o mesmo caso e vista geral, cartela com contagem sem ambiguidade, limitação de +14° separada). Aguarda nova avaliação. O lote ainda NÃO está aprovado por inteiro.
- A assimetria do encaixe por ângulo fica para lote próprio; nesta refação não se altera algoritmo, cabeça nem regras de tamanho.
- Estado conferido no Edit antes da refação: PoderesTeste 544002444, ConfigPoderes_Teste 40163454, TestePlayCrocodilo 312231334, PreCarga 298510454 (iguais ao encerramento); nuvem = v39.

**Refação da evidência do item 3 (07/12/2026; lista confirmada pelo usuário: "Pode seguir com toda a refação do item 3"). Aguarda avaliação do usuário; o lote NÃO está aprovado por inteiro.**
- Nada mudou em código, mecânica, animação, assets ou nuvem. Hashes conferidos antes: PoderesTeste 544002444, ConfigPoderes_Teste 40163454, TestePlay 312231334, PreCarga 298510454; nuvem = v39.
- Teste com servidor local + 2 jogadores, comandos por script pelo painel (não é controle físico nem o jogo publicado). Mesmo caso: presa pequena da água de frente a 24 studs. 7 execuções novas, cada vista numa execução separada: 7 capturas, com o fechamento sempre em F 0,36–0,37 / U 2,11–2,14 / R 0,00–0,01 e o corpo parado (Y 9,87, plano 0,00). E2 (A frontal) ficou fora do vídeo por enquadramento distante e foi refeita como E4.
- Vistas: A lateral próxima (E1), A frontal/oblíqua (E4), A subaquática de diagnóstico (E3); B geral (E6), B lateral próxima (E5), B subaquática (E7). Na visão normal a água cobre a presa durante a sustentação; a subaquática (rotulada como diagnóstico) mostra a presa entre as arcadas em A e em B.
- Vídeo: `review/refacao_item3_0712/Crocodilo_Emboscada_Item3_Refacao_0712.mp4` (118 s; Cap. 1 Contato e centralização 0:00; Cap. 2 Observador B 0:52; Cap. 3 Contagens e limitação 1:28). O trecho de +14° reaproveita a tomada T6 do lote original, rotulada como limitação fora da refação. Comparação com a referência: `comparacao_referencia.png`. Opinião do Codex 2/3: `opiniao_codex_2.txt`.
- Ponto apontado pelo Codex (não corrigido, aguarda decisão): a cartela "Lote completo 07/12 - 26 execuções" lista também as 7 da refação; as 7 são ADICIONAIS (26 do lote + 7 da refação = 33).

**Correção da cartela de contagens — item 3 (07/12/2026; confirmada pelo usuário: "Pode seguir"). Item 3 continua aguardando avaliação; itens 1 e 2 seguem aprovados.**
- Só edição de vídeo: sem regravação, sem Studio, sem mudança no jogo.
- Novo arquivo: `review/refacao_item3_0712/Crocodilo_Emboscada_Item3_Refacao_0712_r2.mp4`. O vídeo anterior foi mantido sem alteração.
- Trocada só a cartela de 1:34,8 a 1:41,8. Texto novo: "26 execuções do lote original + 7 adicionais da refação = 33 execuções no total", em três grupos:
  - lote original antes da mira: 3 capturas + 1 erro lateral;
  - lote original depois da mira: 12 capturas + 2 só mordida (+14°) + 1 sem bote + 7 interrupções;
  - refação: 7 adicionais do mesmo caso, 7 capturas; E2 fora do vídeo.
- Conferência:
  - mesma duração (117,97 s) e mesmos 3539 quadros do vídeo anterior;
  - trechos antes e depois da cartela idênticos quadro a quadro;
  - capítulos mantidos (0:00 / 0:52 / 1:28);
  - cartela "11 tentativas medidas" preservada.
- Opinião do Codex 3/3 (a última deste lote): `opiniao_codex_3.txt`.

**Decisão do usuário (07/12/2026): "Aprovo o item 3"** (vídeo r2 `review/refacao_item3_0712/Crocodilo_Emboscada_Item3_Refacao_0712_r2.mp4`). Com os itens 1 e 2 já aprovados, o lote "Emboscada aquática: contato, continuidade e demonstração" está **APROVADO por inteiro**.
- As mudanças estão só no Edit/Team Create: PoderesTeste 544002444, ConfigPoderes_Teste 40163454, TestePlay 312231334, PreCarga 298510454. O place NÃO foi salvo na nuvem (continua v39); salvar exige autorização própria. Sem commit.
- Continuam fora do lote:
  - assimetria do encaixe por ângulo (+14°): vai para lote próprio;
  - instabilidade do encaixe em terra;
  - provisórios: `pega_frente` 15,25, saida_inicio 0,5, Repouso ao descer na água, giro residual da Cauda.

**07/12/2026 — Lote "Proporções naturais e cauda viva": M0 (só leitura) e decisões do usuário.**
- Referência nova preservada: `REFERENCIAS/pantano-nebuloso/crocodilo-primordial/crocodilo-real-proporcoes-corpo-cauda-2026-12-07.png` (md5 igual ao arquivo temporário enviado), com `.txt` de origem e finalidade.
- Modelo instalado vem de `CR_Crocodilo_Rig_Olhos.blend` → `export/CR_Crocodilo_Primordial_Olhos.glb`. Malha `CR_Croc_LOW`: 19.449 faces, 34 ossos. Medidas: 10,1 × 32,0 × 5,74. Frente em −Y.
- Medidas antes (malha, faixas de 1 stud em Y, largura sem patas):
  - cabeça ~6 (focinho −16 até a dobradiça −10,3), largura 1,6–2,4;
  - pescoço ~3;
  - tronco ~7 (ombro −7,3 até o quadril ~−1,2), largura 5,6–6,9;
  - cauda ~17,2 (53%), largura da base 3,6 em +2, afinando até 0,4.
- **Decisões do usuário (07/12/2026):**
  - manter o comprimento total em 32, redistribuindo: cabeça menor, tronco maior e mais largo, base da cauda mais grossa;
  - deformar a malha atual por regiões, preservando boca, olhos, textura e escamas;
  - manter os 8 ossos da cauda (hierarquia de 34 ossos).
  - Os números da proposta (cabeça ~4,6, tronco ~9,5, base da cauda ~5,5, cauda ~17,5) são PROVISÓRIOS.
- Dependências anatômicas a recalibrar:
  - boca: `boca_medidas.json`, `EncaixeBoca`, `Agarrao.ponta` 4,5, `Corpo.ponta_bote` 13,8, `Submersao.pega_frente` 15,25, `Corpo.cabeca` 16;
  - olhos: `Corpo.olhos` 5,0 e a altura de espreita;
  - sela, assento e cavaleiro: `altura_hrp`, `lado_x/z`;
  - patas no chão;
  - Cauda de Maré;
  - 83 clipes JSON;
  - publicados (34 + Mergulho/Aproximação/Emersão).

**07/12/2026 — Lote P1 aprovado para execução ("Pode seguir", 07/12): parte Blender feita. Studio: só backup em Edit e 1 clipe publicado (ver abaixo). Troca da malha, recalibração e teste com 2 clientes PENDENTES.**
- Baseline: `versao_antes_P1_0712/` (blends, export, clipes, scripts, studio/*.luau, md5.txt).
- `scripts/proporcoes_p1.py` (r2c) gera cópias `*_P1.blend` de Rig, Rig_Olhos, Sela e Sela_Atlas (originais intactos).
  - Cabeça ×0,70 em volta da dobradiça; pescoço ×0,85; tronco ×1,361 (6,04 → 8,22).
  - Largura: tronco até ×1,32, base da cauda ×1,65. Altura: tronco ×1,08 a partir do dorso, base da cauda ×1,38.
  - Total segue 32,0; cauda 17,2 (54%). Patas só transladam, pés no chão. A sela não estica: anda e alarga com o dorso.
  - Todos esses valores são PROVISÓRIOS.
- Medidas (malha), antes → depois:
  - cabeça à frente da dobradiça: 5,75 → 4,03;
  - largura do tronco em y −4: 5,6 → 7,4;
  - base da cauda em +2: 3,6 → 5,9 de largura, 3,1 → 4,3 de altura;
  - envelope: 10,1 × 32,0 × 5,74 → 10,8 × 32,0 × 5,78.
- QA da malha:
  - arestas 0,54–1,91× (p99 1,52); nenhuma face virada;
  - r2b (suavizar o deslocamento) foi descartada: gerava 25 faces viradas.
- Clipes `clipes_P1/` (81 + manifesto). Mudanças de movimento da cauda (PROVISÓRIO):
  - Repouso: atraso 0,10.
  - Andar 15 / Corrida 20, base 40%, atraso 0,13.
  - A cauda segue a curva (0,6).
  - Nado 11/28, atraso 0,15.
  - Curva aquática progressiva até a ponta.
- `RAIO_CAUDA` remedido na malha P1.
- Regressão de anatomia achada e corrigida: com o tronco longo, a dianteira E passava do alcance (Frenagem escorregava 1,9 studs/s). Base das dianteiras +0,2 para trás → Frenagem/Andar/Corrida com IK 0 e escorregão 0.
- Resíduos: EmboscadaSaida IK 0,076 (antes 0,015), CaudaDeMare 0,118 (antes 0,089), GiroSaida/RolarDaMorte 0,051 (pé no ar).
- GLB:
  - `export/CR_Crocodilo_Primordial_Olhos_P1.glb`: 19.877 tris, 34 ossos, 10,84 × 32,01 × 5,78;
  - `export/CR_Crocodilo_Sela_P1.glb`: 6.156 tris, 28 ossos.
- Evidência: `review/P1_0712/` (pranchas antes×depois, closes de transição, referências, medidas_*.json, anim_log.txt).
- No Studio (instância do place 132737040932713, só leitura): corpo atual MeshId 93267383569335; sela 134812209146242. Os 53 clipes publicados (36 de corpo + 17 `#cabeca`) estão listados em `review/P1_0712/lista_publicacao.txt` e precisam ser republicados para o teste com 2 clientes.
- **07/12 — Autorizações do usuário (lote P1):**
  - "Claude importa (Open Cloud)": subir os 2 GLB P1 como Model na conta 4975569556.
  - "Autorizo as 53": republicar as 53 animações.
- Backup no place (Edit): `ServerStorage.Crocodilo_ANTES_P1_0712` (modelo, sela e 6 scripts do piloto).
- Upload dos GLB **barrado**: a pasta `export/` não está entre as aprovadas para upload nas permissões MCP do Assistant. Não copiei os arquivos para contornar; aguardo o usuário aprovar a pasta.
- Os 53 `.rbxmx` foram gerados em `studio/publicacao_piloto_repouso_2911/lote_P1_0712/` a partir de `clipes_P1` e do GLB P1.
- 1 já publicado, para validar o caminho (`contentType model/x-rbxm`): Crocodilo_Repouso P1 = **138426280951425** (Approved).
- Os outros 52 ficam para depois da malha nova estar no place e conferida, como combinado. Assim evito republicar tudo se a anatomia precisar de ajuste.
- **07/12 — Lote P1 executado e entregue (aguarda aprovação item por item):**
  - Malha P1 (corpo 89901445110639 / mesh 134383880880451; sela 73583126835022) no place, com o atributo `Convencao="bruta"`.
  - 53 clipes republicados com a malha P1 (`lote_P1_0712/ids.txt`, todos Approved; mapa antigo→novo em `mapa_antigo_novo.json`). O primeiro Repouso P1 (138426280951425, ainda em giro180y) foi descartado: 54 publicações no total.
  - Recalibração: `EncaixeBoca` (profundidades 1,75–3,85, ponta 4,017, centros transferidos), `PoderesTeste` (dEst, D_BOCA, patas e solas da Emboscada), `ConfigPoderes_Teste` (Agarrao.ponta 3,15; Corpo pivo 2,89, olhos 4,7, topo 5,78, ponta_bote 14,2), `TesteEncaixe`, `PatasNoChao_Cliente`, `OlhosCrocodilo_Cliente`.
  - **Convenção bruta**: o osso não tem o giro de 180° em Y. LookVector e RightVector ficam invertidos em relação ao giro180y. Por isso o eixo da boca usa U = `+LookVector`, e `alfaAtual` e o sinal das pálpebras foram trocados conforme o atributo.
  - PROVISÓRIOS: `CENTRO_*` da boca (estimados por transferência), `Submersao.pega_frente` 15,6, `ponta_bote` 14,2.
  - Teste com 2 clientes:
    - montar e desmontar funcionam;
    - olhos ficam a 0,01 da linha d'água;
    - patas no declive entre −0,26 e −0,05;
    - agarrão capturou na água, em terra e no bote da Emboscada, com penetração de 0,38 a 0,41;
    - a Cauda de Maré atingiu 1 alvo (dano 12);
    - o cliente B vê os ids P1;
    - não apareceu nenhum "id TEMPORARIO".
  - Achados:
    - A cabeça menor reduz a folga da boca. Numa rodada montada anterior, a pose ladoE resultou em só mordida.
    - `novo_croc` perde a `Crocodilo_Sela` separada. O problema já existia antes do lote.
  - Vídeo: `review/P1_0712/video/P1_proporcoes_cauda_r1.mp4` (3:32, 4 capítulos), com opinião do Codex em `opiniao_codex_r1.txt`.
  - Place NÃO salvo na nuvem (nuvem continua na v39). Sem commit.
- **07/12 — Lote P1 APROVADO pelo usuário** ("Ok, aprovo, só faltou arrumar a montaria"). Pendência apontada: montaria. No vídeo, o croc montado aparece SEM a sela (a `Crocodilo_Sela` separada se perdeu no `novo_croc` durante o teste) e o cavaleiro fica com as pernas enterradas nas placas. Correção a combinar.
- **07/12 18:02 (local)**: queda de rede (`DnsResolve`) fechou a janela de edição do place 132737040932713. O lote Lobo também foi afetado. O teste com 2 clientes continuou até o fim.
  - Arquivo de recuperação: `%LOCALAPPDATA%\Roblox\RobloxStudio\AutoSaves\132737040932713_AutoRecovery_0.rbxl` (18:02).
  - As edições P1 foram feitas só no Edit, sem salvar na nuvem (v39). Ao reabrir o place, conferir se elas estão lá. Se faltarem, reaplicar a partir dos arquivos locais (`studio/*.luau`, `lote_P1_0712/ids.txt`) ou do AutoRecovery.
- **07/12 — Refação da montaria do P1** (o usuário escolheu "Sela e cavaleiro"). Só Edit; place NÃO salvo (nuvem v39). Backup em `ServerStorage.Crocodilo_ANTES_MontariaP1_0712`; originais locais em `studio/versao_antes_MontariaP1_0712/`.
  - `PainelCrocodilo_Servidor`: guarda a sela e a posição dela no corpo. O `novo_croc` recria e solda a sela ("sela recolocada").
  - `MontariaCrocodilo_Cliente`: ao surgir um crocodilo ou uma sela nova, religa os ossos, a coluna e os atributos.
  - Cavaleiro: o atributo `CavDesvio = (0, 0.053, −1.256)` no modelo P1 é o quanto o assento P1 andou em relação ao antigo. O `cavQuadro` (servidor) e a pose sentada (cliente) somam esse valor ao caminho do Lote 5. O quadril foi de z −4,60 para −5,86, com o assento em −6,21.
  - Teste com 2 clientes:
    - montar, andar, desmontar, remover e recriar o croc, montar de novo: tudo OK;
    - a sela segue os ossos (desvio 0,0002);
    - o cliente B vê o quadril no mesmo lugar;
    - nenhum erro no log.
  - Vídeo: `review/P1_0712/video/P1_montaria_r1.mp4` (1:30). Opinião do Codex 2/3: `opiniao_codex_montaria_r1.txt`.
  - Pendência fora do escopo: `OlhosCrocodilo_Cliente` e `PatasNoChao_Cliente` também guardam o croc do início. Não foi verificado se eles seguem o "crocodilo novo".
- **08/12 — Subida e descida do cavaleiro no P1** (pedido do usuário: "e a animação de subida e descida"). Só Edit; place NÃO salvo (nuvem v39).
  - `scripts/cavaleiro_p1.py` passa o caminho do quadril do cavaleiro (`CavaleiroCrocodilo`, aprovado no Lote 5) pelo mesmo campo do corpo P1:
    - comprimento: `remap_y`;
    - largura: sobre o flanco escala por GX, longe do corpo anda só o que a pata andou (+0,27);
    - altura: acima do dorso sobe no máximo 0,06, igual ao assento.
  - As rotações das partes não mudaram. O atributo `CavDesvio` foi removido, porque o caminho já inclui esse deslocamento.
  - Backup: `ServerStorage.Crocodilo_ANTES_MontariaP1_0812`, com o atributo `CavDesvio_antes`, e localmente `studio/versao_antes_MontariaP1_0712/CavaleiroCrocodilo.luau`.
  - Teste com 2 clientes: montar e desmontar pelos dois lados sem erro no log.
    - Pé a 0,60 (esquerda) e 0,54 (direita) do osso do cotovelo.
    - Sentado com o quadril em (0; 3,668; −5,836).
  - Vídeo: `review/P1_0712/video/P1_subida_descida_r1.mp4` (1:24). Opinião do Codex 3/3: `opiniao_codex_subida_r1.txt`; as opiniões deste lote esgotaram.

### Lote — Montar e descer com realismo — M0 08/12/2026
Pedido: `DOCS/pedidos/2026-12-08-pantano-crocodilo-montar-descer-realismo.md`. Status (atualizado 08/12): lote executado e entregue (vídeo r1), APROVADO pelo usuário em 08/12, ver a seção "Montar e descer com realismo (08/12/2026)". Refação de fluidez e evidência pedida pela supervisão (`DOCS/pedidos`, despacho de 08/12).
- Diagnóstico (só leitura, `CavaleiroCrocodilo` atual):
  - Cotovelos e joelhos não dobram: a parte inferior gira junto com a superior, com no máximo 1,8° de diferença.
  - Os membros saltam de pose em um quadro de 1/15 s: braço 65–122° (Montar q13, q14, q28), perna esquerda 122° (q15).
  - Esses defeitos vêm do manequim de blocos do Lote 5. O cliente aplica as rotações em PreSimulation por Motor6D.Transform; isso ainda vai ser conferido nos 2 clientes.
- Decisões do usuário (08/12):
  - Subida: o pé apoia no cotovelo da pata dianteira, como no Lote 5. Sem estribo novo.
  - Descida: escorrega pelo flanco segurando a sela e pousa com os joelhos dobrados antes de se erguer.

### Lote — Encaixe estável das presas — 08/12/2026
**Status:** lista curta aprovada pelo usuário no chat da criatura ("Aprovo, pode seguir", 08/12). Itens: 1 Captura consistente; 2 Encaixe por ângulo; 3 Sustentação; 4 Multiplayer e robustez. Nada aprovado até a avaliação item por item. Pedido: despacho da supervisão (08/12).
- Base: nuvem v71; scripts do Edit iguais ao repositório (tamanhos conferidos). Backup dos arquivos: `studio/versao_antes_EncaixeEstavel_0812/` (EncaixeBoca, PoderesTeste, ConfigPoderes_Teste, TesteEncaixe, TestePlayCrocodilo, PainelCrocodilo_Servidor, boca_medidas_P1.json).
- M0 (código, hipóteses a reproduzir): vão útil máximo do P1 ≈ 1,06 (antes 1,52); seção medida com o U da cabeça mesmo com F girado para o alvo; revalidação usa ALFA_MAX num ponto só (+0,15) enquanto a entrada usa ALFA_MAX − 1,5 na faixa; raio de seção pega a primeira superfície da presa (pode somar outra parte do corpo); boneco possivelmente na pose de queda.

#### Resultado (entregue 09/12/2026; itens 1 a 4 APROVADOS pelo usuário em 09/12: "Aprovo os 4")
- **Código (Edit + `studio/`):** `EncaixeBoca` (23.242 bytes) mede o perfil do corpo dentro da boca, parte por parte (`M.linha`, `M.perfil`, `M.violacao`, `M.revalidar`); critério antigo guardado em `M.avaliarPonto`. `PoderesTeste` (178.660 bytes): revalidação na sustentação pelo mesmo perfil e escolha da colocação que fica ao alcance. Alcance, boca, presas, dano, energia, tempos e animações sem mudança.
- **Antes (original):** água −14° 0/3; 0° e ±7° 6/6; +14° 3/3; terra de frente 10/10; 270° 4 capturas, 4 solturas antecipadas; 90° 3 capturas, 1 soltura antecipada; porte médio 2 solturas antecipadas em 4.
- **Depois (código final, 2 clientes):** água −14° 2/2; 0° e ±7° 3/3; **+14° 0/2** (1,53 > 1,50); terra de frente 14/14 (13 na robustez); 90° 2/2; **270° 0/2** (2,41 e 2,47 > 2,40); 180° só mordida (1,12 > 1,06); médio escapa 2,5 s, grande 1,5 s; búfalo de teste e humano só mordida. Nenhuma soltura antecipada.
- **Decisão pendente do usuário:** +14° (água) e 270° (terra) viraram recusa por alcance; aumentar o alcance seria regra nova e não foi feito.
- **A/B:** lateral média −0,050 (servidor), −0,050 (A), −0,055 (B). Interrupções na pegada (morte, remoção da presa, cancelar, remover crocodilo): soltam na hora. Regressão: montar/descer E e D, mordida montada, Emboscada, Cauda (sem alvo no alcance).
- **Limites:** erro já existente ao remover o crocodilo enquanto ele anda até a presa (painel trata e segue); saliência < 0,1 pode passar; PvP real, celular físico e app publicado não testados.
- **Vídeo:** `review/encaixe_0812/encaixe_estavel_presas.mp4`; opinião do Codex em `opiniao_codex.txt` (1/3). Backup no Edit: `ServerStorage.Crocodilo_ANTES_EncaixeEstavel`. Sem commit.

#### Refação dos itens 2 e 4 — Encaixe estável das presas — 09/12/2026 (itens 1 a 4 APROVADOS pelo usuário em 09/12: "Aprovo os 4")
Pedido: `DOCS/pedidos/2026-12-09-pantano-crocodilo-encaixe-refacao-angulos-robustez.md`; lista confirmada com "Pode seguir". Só Edit/Play; place NÃO salvo por este chat (PlaceVersion lida 86, sobe por conta do Team Create).
- **Correção ao relatório anterior:** as recusas em +14° (água) e 270° (terra) NÃO eram legítimas; eram erro de seleção.
- **+14° água:** a margem opcional de 0,10 (`MARGEM_F`) era tratada como obrigatória e só um ponto da cabeça era tentado (1,53 > 1,50). Havia colocação válida a 1,38–1,48. O critério ORIGINAL (1 ponto) capturava a 0,84, mas com 0,34 de tronco além do vão entre as arcadas.
- **270° terra:** só um dos 3 pontos da cabeça era tentado (pedia 2,47) e a 2ª tentativa excluía a região inteira pelo nome. O pescoço acompanha o alvo, então a distância prevista mudava no ajuste.
- **Mudança** (`EncaixeBoca.avaliar` + `PoderesTeste.melhorColocacao`, `escolherColocacao` em `pegarEm`): tenta todos os pontos da região (e 2 entre cada par), exige caber 0,12 para cada lado e reescolhe durante o ajuste. Limites 1,50 e 2,40 iguais. RETORNO: `studio/versao_antes_Encaixe_r2_0912/`.
- **Medido (código final):** água +14° 6/6, −14° 4/4, 0/±7° 4/4; terra 270° 8/8, 90° 2/2, 45° 1/1, 315° 1/1; nenhuma soltura antecipada, menor folga 0,26. Limites: água 1,48 dentro, 1,73/1,83 fora (dois lados); terra 2,29–2,32 dentro, 2,45–2,54 fora. Água ±18°: fora do cone da Submersão. 180°: só mordida (medida na iteração anterior).
- **Limite conhecido:** em 270° o corpo anda 2,30–2,39 de 2,40 e a pegada fica junto ao tronco; o critério mede o plano mediano da boca ± 0,12, não a largura inteira da arcada.
- **Remoção na aproximação:** reproduzida 3/3 (`EncaixeBoca:69`, via `aproximarPara`). `virarPara`/`aproximarPara` encerram se aquele crocodilo sumiu ou foi trocado; `iniciar` recusa sem corpo; `aoSairModelo`/`vincular` matam giro e volta suave pendentes; `PainelCrocodilo_Servidor` (3 linhas) não segue para o bote. 10/10 limpas na aproximação/giro e 6/6 no bote/pegada; 2 rodadas descartadas (o painel ignora comandos a < 0,4 s).
- **Cauda:** contato 6/6 com dano 20 uma vez; só onda 2/2 com dano 8; fora 2/2 sem dano. A e B viram a vida cair para 80.
- **2 clientes:** interrupções 4/4; posição média da presa na boca A×B difere até 0,04 (20 pegadas); montar/descer E e D, mordida montado, Emboscada 2/2, frontal: sem erro.
- Vídeo: `review/encaixe_r2_0912/encaixe_r2_angulos_robustez.mp4` (194,6 s; 0 Ângulos e limites; 94,3 Robustez e regressão com acerto). Opinião do Codex (2/3): `opiniao_codex.txt`.

## 09/12 — Lote "Crocodilo visível para todos" (7 itens APROVADOS pelo usuário em 09/12: "Aprovo os 7")
Lista e publicação dos 8 clipes aprovadas pelo usuário ("Aprovo o lote"). Place SALVO na nuvem em 09/12 por autorização do usuário ("Salvar e commitar"): v98. Volta: v71 (antes do "Encaixe estável"); v72–v97 são salvamentos automáticos do Team Create durante os testes (podem conter módulos `TESTE_`). O v98 leva também o código do "Encaixe estável", aprovado em seguida pelo usuário. Terra 270° vale como no lote posterior (só mordida). Vídeo: `review/visivel_0912/crocodilo_visivel_para_todos.mp4`.
- **8 clipes publicados** (Approved, idênticos aos instalados): ids em `studio/publicacao_piloto_repouso_2911/lote_visivel_0912/ids.txt`.
- **1 Encaixe:** folga dos lados obrigatória + novo teste de vida depois da espera do quadro. Trocas 9/9 (novo crocodilo 0,000); água 0/±7/±14 8/8; terra 90/45/315 4/4; **terra 270° virou só mordida (2/2)**; 180° só mordida.
- **2 Emboscada / 3 Submersão em terra:** trocas cruzadas; no observador o peso não cai. Achados (clipes não mexidos): EmboscadaSaida gira as dianteiras ~170° entre 0,20 e 0,23 s; DescansoDeitado baixa o corpo só 0,62 stud (discreto).
- **4 Curvas:** usadas só após errar o bote na água com margem à frente. Corrigido: pose vazia de ~4,7 s no fim (est.restoJa velho) e reinício do clipe a cada quadro (24°).
- **5 Montar sem chegar:** cancela após 2,4 s (4 bloqueios, 4 cancelados; controles subiram). **6 Descer na água:** termina em Espreita.
- **7 Revisão:** corrigido também início da Submersão montado (peso 0,5) e sair da sela/morrer com o crocodilo deitado (encerra a Submersão em terra). Emboscada montado na água errou 2/2 por 0,05 (alcance fora do lote).
- Recuperação: `studio/versao_antes_Visivel_0912/` e `ServerStorage.Crocodilo_ANTES_Visivel_0912`.

## 09/12 — Lote "Acabamento e finalização" (5 itens APROVADOS pelo usuário em 09/12: "Aprovo os 5")
Lista e publicação de 13 clipes aprovadas pelo usuário ("Aprovo o lote"). Place SALVO na nuvem em 09/12 por autorização do usuário ("Salvar e commitar"): v101. Volta: v98.
- **13 clipes publicados** (Approved): `studio/publicacao_piloto_repouso_2911/lote_acabamento_0912/ids.txt` (9 da finalização + EmboscadaSaida, Deitar, DescansoDeitado, Levantar refeitos).
- **1 Finalização:** trocas cruzadas e clipes publicados. 2 clientes: terra, lado E, lado D, água e presa com esqueleto (Morte) tocam inteiras; peso mínimo 0,86 por 0,15 s. Achado (não mexido): no raso, alvo grande demais levou "só mordida" (dano 10) com a boca a 3,15 do alvo no registro.
- **2 Recriado:** só verificação; 6 recriações, olhos mexem e patas a 0,80 do chão nas 2 telas, inclusive em ladeira.
- **3 Emboscada montada na água:** o salto parava a 0,6 do corpo e a mordida vale até 0,5. O planejamento agora avança até 0,4 a mais. 7/7 acertos (2,4 a 11,7 do focinho; dentes 0,34–0,36; dano 40); 4/4 recusas fora (12 studs, cone, lado).
- **4 EmboscadaSaida:** maior giro por quadro das pernas 175° → 16°.
- **5 Deitar:** corpo desce 0,48, pernas abertas, queixo no chão (Blender: barriga −0,10, queixo −0,03). CORREÇÃO ao registro anterior: o clipe antigo já punha a barriga 0,25–0,30 abaixo do chão; parecia em pé pelas pernas retas e queixo alto. Na duna o relevo disfarça.
- Vídeo: `review/acabamento_0912/crocodilo_acabamento.mp4` (146,9 s). Codex vídeo 1/3: 3 e 5 "parece bom"; 1, 2 e 4 "não dá para ver nos quadros". Recuperação: `studio/versao_antes_Acabamento_0912/` e `ServerStorage.Crocodilo_ANTES_Acabamento_0912`.

**10/12/2026 — Lote "Movimento vivo e reações" APROVADO pelo usuário (5 itens, 10/12). Place salvo v104 (volta v101).** 
- 13 clipes publicados: RepousoParaAndar, AndarParaRepouso, AndarParaCorrida, CorridaParaAndar, Arrancada, Frenagem, CurvaLentaE/D, ReacaoGolpe, Observar, Alerta, Bramido, DeitadoBocaAberta.
- 1 mordida sem encostar: confirmada (na água o corpo fica parado e ninguém conferia os dentes); agora exige contato_raio (0,3). 2 passagens montadas (ritmo do clipe segue a velocidade real). 3 curva lenta nadando (entra >10°/s, sai <4°/s, mín. 0,9 s). 4 reação a golpe (camada Action3, só visual). 5 vida sem cavaleiro (tempos em `VIDA`, provisórios).
- Teste: 2 clientes no Studio; trocas normais com peso 1,0; 0,68 só em toques de 0,3 s; sem erro no servidor. Não testado: celular físico, app publicado; peso da curva em S não remedido depois de subir a permanência para 0,9 s.
- Pendente (achado do Codex, não corrigido nem testado): alvo imune e PvP colossal levam dano da Mordida antes da conferência de contato.
- Volta: `ServerStorage.Crocodilo_ANTES_Movimento_1012`, `studio/versao_antes_Movimento_1012/`. Vídeo: `review/movimento_1012/crocodilo_movimento.mp4`.

**10/12/2026 — Decisões do usuário sobre a IA (lote "Mordida justa e crocodilo vivo", lista APROVADA em 10/12):**
- Selvagem: em terra avisa antes (boca aberta) e só ataca quem insistir; na água embosca sem avisar.
- Perseguição curta, perto da água; desiste e volta para a água.
- Pouca vida: larga a luta e foge para a água (valor provisório).
- Com dono e sem cavaleiro: só se defende (revida quem o atacar).
- Segue valendo 17/11: depois de vencer, inimigo perto = leva o corpo; senão come.

**10/12/2026 — Lote "Mordida justa e crocodilo vivo": APROVADO pelo usuário em 10/12, os 6 itens. Place SALVO v115 (volta v104; o Team Create gravou versões automáticas entre elas). Caso raro do item 5 (corpo some em água rasa) fica como está.**
- Código: `studio/IACrocodilo.luau` (novo módulo em ServerStorage.Crocodilo_Piloto), PoderesTeste, TestePlayCrocodilo, PreCarga, Painel. Retorno: `workspace.Teste_Crocodilo.IA="desligada"` (só a IA) ou `ServerStorage.Crocodilo_ANTES_IA_1012` / `studio/versao_antes_IA_1012`.
- Publicados: Comer 80976557082228, Engolir 115037872654294 (autorizados).
- Item 1: defeito confirmado (imune/colossal perdia vida até atrás do crocodilo). 42 casos (terra/água, imune/colossal/comum, perto/longe/lado/atrás): só encostado leva dano. Depois achado um 3º caminho em terra (alvo fugindo, "mordida" sem conferir contato); corrigido.
- Itens 2–6: um cenário por caso, 2 jogadores, sem erro no console. Provisórios em `K` no topo de IACrocodilo. Modo por atributo `Teste_Crocodilo.IA` = selvagem | dono | desligada.
- Limites: cenários repetidos 2–4 vezes; só bonecos de teste; não testado em celular físico; `DonoUserId` do jogo real ainda não liga o modo "dono" (é manual no teste).
- O Studio caiu 1 vez por travamento da placa de vídeo; nada se perdeu.
- Vídeo: `review/ia_1012/crocodilo_vivo.mp4`. Codex: consultas 1/5; opinião do vídeo 1/3 (item 5: conferir a carga do corpo).

**10/12/2026 — Correção pedida pelo usuário: "após o fim da emboscada fica nadando fora da água" — APROVADO pelo usuário em 10/12, salvo na v115.**
- Causa: no pouso, qualquer lâmina de água contava como "nadando" (pose Espreita/NadoParado e corpo a 5,8 do chão; apoiado = 3,1).
- Correção (só PoderesTeste, 206826/78044496): nada só onde a água cobre até os olhos (mesmo critério do pouso); apoia nas 4 patas logo após a checagem da mordida; vale montado, cancelado no ar e nos golpes seguintes da IA. Dano, alcance e tempos iguais. Retorno: `CFG.GiroEmboscada.pose_terra = false`.
- Teste: 2 jogadores, com e sem cavaleiro, raso/margem/água funda, cancelada no ar, IA. Vídeo: `review/ia_1012/emboscada_corrigida.mp4`.
- Visto e não mexido: salto a 0,53 do alvo errou (limite 0,5), caso que já existia; Emboscada recusada quando pedida durante o Bramido (a boca erguida muda a conta).
- Item 5 (revisão automática): em água rasa após 22 s o corpo some sem mergulho. Fica como está (usuário aprovou os 6 itens sem o conserto).

**10/12/2026 — Decisões do usuário para o lote "Sons e acertos" (lista APROVADA em 10/12):** estilo "natural, grave, porém mais tranquilo, sem ser forçado e exagerado"; pouca voz fora do combate (respiração leve, bramido só no gesto, silêncio na espreita); bramido ouvido a cerca de 150 studs.

**10/12/2026 — Lote "Sons e acertos": APROVADO pelo usuário em 10/12, os 5 itens (bramido na versão refeita). Place SALVO v124 (volta v115).**
- Acertos: corpo só some depois de mergulhar ou de engolir; Emboscada interrompe o bramido; salto que termina até 0,8 da boca encosta (antes 0,5). Medido: 0,57 e 0,72 acertam (dano 24); 0,87, 1,02 e 2,7 erram. Dano e alcance do salto iguais.
- Sons: `studio/SonsCrocodilo.luau` (biblioteca, gerada por `review/sons_1012/gerar_sons.py`) e `studio/SonsCrocodilo_Cliente.client.luau`; só no cliente, áudios da biblioteca do Roblox (Pro Sound Effects). Volumes e tons PROVISÓRIOS.
- Teste com 2 jogadores: mesmos sons nos dois, diferença de 0 a 35 ms; bramido a 145 studs bem fraco, a 200 nada; abafado debaixo d'água; custo 0,04 ms por quadro.
- Não testado: montado e celular físico (só emulador). Visto e não mexido: em ladeira o agarrão e a finalização às vezes não alcançam a presa; no plano funcionam.
- Retorno: `ServerStorage.Crocodilo_ANTES_Sons_1012` / `studio/versao_antes_sons_1012`; para os sons, apagar o LocalScript e a pasta CrocodiloSons.
- Vídeo: `review/sons_1012/crocodilo_sons.mp4`. Codex: consultas 1/5, opinião do vídeo 1/3.

**10/12/2026 — Bramido reprovado pelo usuário ("cortado", fora de sincronia com a boca, quer natural e real) e REFEITO: APROVADO pelo usuário em 10/12, salvo na v124.**
- Causa: o som era cortado aos 2 s e ficava mais forte com a boca já fechando.
- Agora: áudio 9116294371 (Pro Sound Effects) sem corte, volume 0,45; `RITMO.Bramido` em PoderesTeste deixa a boca aberta mais tempo e fecha devagar (mesmo clipe publicado, gesto de 4 para cerca de 7 s). Retorno: `RITMO.Bramido = nil`.
- Vídeo: `review/sons_1012/bramido_refeito.mp4`. Codex: opinião 2/3.

**10/12/2026 — Passo por tipo de solo (pedido do usuário, `DOCS/PASSOS-POR-SOLO.md`): APROVADO pelo usuário em 10/12; place SALVO v127 (volta v124; 125 e 126 são salvamentos automáticos do meio do trabalho).**
- O passo grave continua (volume 0,8 para 0,6, e mais macio no chão fofo); por cima entra o som do solo: grama, terra, areia, pedra, madeira, neve, lama. Água rasa mantém o som aprovado. Solo desconhecido usa terra. Volumes e tons PROVISÓRIOS.
- Só no cliente (`SonsCrocodilo.luau`, `SonsCrocodilo_Cliente.client.luau`). Teste com 2 jogadores: mesmos sons nos dois (0 a 30 ms); custo 0,04 ms por quadro. Não testado: montado, chão real dos biomas e celular físico.
- Vídeo: `review/sons_1012/crocodilo_passos.mp4`. Codex: opinião 1/3 (não ouve áudio). Retorno: `studio/versao_antes_passos_1012`.

**10/12/2026 — Lote "Acabamento na prática": sem queixa do usuário (só pediu sela e água, abaixo); salvo na v132 (volta v127).**
- Ladeira: o "baixo/alto" da presa era medido pela altura do mundo; agora segue a inclinação do corpo (`M.altPata`, `EncaixeBoca.escolher`) e o corpo acompanha o chão ao virar e finalizar (`M.noChao`). Teste a 0, 10 e 18 graus, subindo, descendo e de lado: captura e finaliza; a 27 studs continua errando.
- Água rasa: sem conserto necessário; todo dano medido foi com a boca a 0–0,15 do corpo. Não testado: presa em movimento.
- Com cavaleiro (2 jogadores): mesmos sons nos dois; nenhum conserto.
- Biomas: só a areia compactada (Limestone no terreno, Costas e Deserto) estava como pedra; virou areia (`S.materialTerreno`).
- Celular (emulador): analógico, Correr, Mordida, Cauda, Submersão/Emergir e Descer por toque, sem erro. Emboscada: toque chegou, sem alvo. Fluidez: janela do teste limitada a 15 quadros/s, não serve de medida; falta o celular físico.
- Vídeo: `review/pratica_1012/crocodilo_pratica.mp4`. Codex: consultas 0/5, opinião 1/3. Retorno: `studio/versao_antes_pratica_1012`.

**10/12/2026 — Sela e jogador na água (pedido do usuário ao ver o lote "Acabamento na prática"; os outros itens sem queixa): APROVADO pelo usuário 10/12; salvo na v132 (volta v127).**
- Sela parada: com streaming, a malha da sela chegava depois do script e os ossos nunca eram ligados (medido: corpo até 6 graus, sela 0,0). `montarPares` agora insiste até os 10 ossos chegarem (`MontariaCrocodilo_Cliente`).
- Na água o cavaleiro deita e segura as placas do pescoço (só visual, bloco "NA AGUA"/`poseAgua`; 1,0 s deita, 0,9 s senta, PROVISÓRIO).
- Decisão do usuário: some por completo só na Submersão. `Submersao.fundo_montado = 4,5` [PROVISÓRIO]; em água menos funda desce o que couber; a profundidade mínima do poder não mudou. Medido: topo do jogador 11,90 com a superfície em 12.
- Vídeo: `review/sela_agua_1012/crocodilo_sela_agua.mp4`. Retorno: `studio/versao_antes_sela_agua_1012`.

**10/12/2026 — Lote "Quem ataca quem" (regra 19): ENTREGUE, aguarda aprovação item por item; place não salvo, sem commit.**
- Atributos: `Especie = CrocodiloPrimordial`, `DonoUserId`, `ModoIA` (selvagem/dono/desligada). Sem IA definida (ou "auto"), o modo vem do dono; o place de teste começa em "selvagem" e o painel troca.
- Selvagem ignora crocodilo selvagem e ataca as outras espécies, inclusive animal de jogador. Com dono não começa briga. Golpe da IA só fere quem ela pode atacar (`est.iaFiltro`), também nos golpes de área.
- Defesa: `ServerStorage.Crocodilo_DonoAtacado:Fire(jogador, modeloQueBateu)`; nada no jogo dispara isso sozinho ainda (cada criatura precisa avisar). Entram o agressor, o jogador por trás e os animais dele; sem limite de tempo nem distância.
- Descansar: H no PC, botão no celular, dono a pé. Na briga larga, volta e ignora novos golpes por 3 s [PROVISÓRIO]; sem briga deita/levanta. O servidor recusa quem não é o dono.
- Teste com 2 jogadores e bonecos: itens 1–5 sem erro. Não testado: defesa dentro d'água, montado, morte do crocodilo (ainda não existe), criaturas reais.
- Vídeo: `review/briga_1012/crocodilo_quem_ataca_quem.mp4`. Codex: consultas 0/5, opinião 1/3. Retorno: `studio/versao_antes_briga_1012`.

**11/12/2026 — Lote "Sons calmos" (o usuário reprovou na prática os sons de 10/12: "parecem falsos, altos ou exagerados"): ENTREGUE, aguarda aprovação item por item; sem salvamento deliberado, sem commit.** Um som por pisada (patas que pisam juntas tocam uma vez), areia com gravação nova; voz sem leão/touro exceto o bramido (ronco grave de garganta, gravação "lion", pela metade do volume); chiado = jacaré; ataques = boca fechando + impacto abafado; água contínua igual à do Lobo. Testado com 2 jogadores, sem erro dos sons. Não testado: sela/arrasto com cavaleiro/presa de verdade. Volumes PROVISÓRIOS. Volta: `studio/versao_antes_sons_calmos_1112/` e ServerStorage.Crocodilo_ANTES_SonsCalmos_1112. Vídeo: `review/sons_1012/crocodilo_sons_calmos.mp4`.

**11/12/2026 — "Sons calmos" rodada 2 (usuário: "falta início-meio-fim, aparecem do nada e terminam como um corte"): ENTREGUE, aguarda aprovação; sem salvamento deliberado, sem commit.** Todo som entra subindo e some devagar, com eco leve no grupo; passos iniciais crescem; golpes começam pelo ar da investida; água em dois laços desencontrados; mergulho muda o som aos poucos. Vídeo: `review/sons_1012/crocodilo_sons_calmos_r2.mp4`. Volta: `studio/versao_sons_calmos_r1/`.

**11/12/2026 — Bramido refeito (usuário: "achei estranho"; "Pode refazer"): prévia em vídeo, aguarda aprovação; NÃO publicado.** `clipe_bramido` novo em `scripts/anim_crocodilo.py` (5,6 s, sem patamar parado, patas remando como no NadoParado); JSON em `review/bramido_1112/clipes/`; antigo em `versao_bramido_1012/`. Ao publicar: `RITMO.Bramido=nil`, id novo em PUBLICADOS/PreCarga/S.nomes, `S.clipe.Bramido={{1.5,"bramido"}}`, JSON para clipes_P1. Atenção: rodar o gerador só em cópia do rig (ele regrava `CR_Crocodilo_Anim_P1.blend`; hoje ficou só com Bramido e NadoParado; refazer pelos scripts se precisar).

**11/12/2026 — Bramido novo publicado ("Pode publicar") e ligado no Edit: 136289552741167 (antigo 82322955482487).** `RITMO` vazio, evento do som em 1,5 s; hashes: TestePlay 672362441, PreCarga 651233249, SonsCrocodilo 931230238, PoderesTeste 211261333. 2 clientes: toca inteiro (5,6 s, velocidade 1) com som, sem erro. Vídeo `review/bramido_1112/crocodilo_bramido_jogo.mp4`. Retorno: `versao_bramido_1012/`. Sem salvar deliberadamente, sem commit; aguarda o usuário.

**11/12/2026 — Bramido novo APROVADO pelo usuário ("Aprovado").** Item travado. Faltam: salvar o place e commit (pedir autorização); lotes "Sons calmos" e "Quem ataca quem" seguem sem aprovação.

**11/12/2026 — Lote "Sons calmos" (rodada 2) APROVADO pelo usuário ("Aprovados").** Itens travados. Falta: lote "Quem ataca quem"; depois pedir autorização para salvar o place e commit.

**11/12/2026 — Lote "Quem ataca quem" APROVADO pelo usuário ("Aprovados", 5 itens).** Travado. Falta autorização para salvar o place (132737040932713) e commit/push.

**11/12/2026 — Salvo e registrado ("Sim, salvar tudo"):** place do Crocodilo 132737040932713 salvo na nuvem **v144** (22 scripts conferidos, iguais ao repositório). Entram os lotes "Quem ataca quem", "Sons calmos" e o bramido novo.
- Commit 1adc9f3 + push (com os 3 commits pendentes do Lobo, autorizado pelo usuário: "Sim, enviar tudo").

**11/12/2026 — Lote "Acertos pendentes" (lista aprovada "Pode seguir"): ENTREGUE, aguarda aprovação item por item; place não salvo de propósito, sem commit.**
- Itens 1 e 2: já estavam consertados e aprovados em 10/12 (mordida só com contato; ladeira 0/10/18 graus). A lista foi montada com anotações velhas; nada refeito.
- Item 3: defesa do dono testada com 2 jogadores. Água/inimigo em terra: funciona (sai com a emboscada, morde, Descansar para). Água/inimigo dentro d água: **falha achada** (presa debaixo do queixo, mordia o ar sem fim); corrigido em `IACrocodilo.luau` (`recuarAgua`: recua nadando 1,6 studs/s até 4 s, só em água funda) — hash 40627/296744454, Edit = repo. Montado: o jogador comanda (igual ao Lobo); a pé de novo, defende.
- Item 4: `CR_Crocodilo_Anim_P1.blend` remontado dos JSON de `clipes_P1/` (`scripts/remontar_anim_p1.py (+ conferir_anim_p1.py)`), 81/81 conferidas (dif. máx 1,1e-7); as 3 de pálpebra ficam fora (rig sem esses ossos, como antes).
- Vídeo `review/bramido_1112/crocodilo_acertos_pendentes.mp4`. Codex: consultas 0/5, opinião 1/3. Volta: `studio/versao_antes_acertos_1112/IACrocodilo.luau`.
- **APROVADO pelo usuário em 11/12 ("Aprovados")**, todos os itens. Falta autorização para salvar o place e commit/push.
- Salvo na nuvem **v145** (Edit = repo; volta v144). Commit + push autorizados ("commit push salve").

**11/12/2026 — Decisões do usuário para o lote "Morte do crocodilo":** (base oficial RPG_01: criatura com vida zerada fica incapacitada e volta ao refúgio após o combate)
- Do jogador: cai incapacitado, ninguém ataca mais, fica caído até o combate acabar e some (volta ao refúgio); no teste reaparece curado por botão.
- Montado: o cavaleiro desce na hora, de pé ao lado (igual ao Lobo).
- Selvagem: corpo fica [PROVISÓRIO] 20 s e some devagar; sem saque (não decidido).
- Queda: em terra perde força nas patas e tomba de lado; na água para de nadar, vira um pouco e afunda devagar.

**11/12/2026 — Lote "Morte do crocodilo" (lista aprovada "Pode seguir"): ENTREGUE, aguarda aprovação item por item; place não salvo, sem commit.**
- Item 1: clipes novos `Crocodilo_MorteTerra` (140569189827612) e `Crocodilo_MorteAgua` (90119982653284), publicados com autorização; gerados por `scripts/anim_crocodilo.py` (volta: `versao_bramido_1012/anim_crocodilo_antes_morte.py`). Maior salto entre quadros 7,1°/quadro (terra) e 5,3 (água).
- Item 2: `PoderesTeste.luau` (`M.cair`, `M.reviver`, `M.combate`): vida zero = Incapacitado, golpes dão 0, IA suspensa; some 8 s [PROVISÓRIO] depois do último golpe (fade 3 s) e vai ao refúgio. Na água afunda 0,3/s. Botões de teste no painel: zerar a vida / trazer de volta curado.
- Item 3: desce na hora, em pé ao lado (8 studs). O personagem é do cliente: o servidor manda `descer_ja` e `MontariaCrocodilo_Cliente` se põe no ponto (só o servidor não bastava: o cliente o devolvia ao lombo). Testado lados esquerdo e direito em terra e na água (fica nadando ao lado).
- Item 4: selvagem para de agir e de ser atacado; corpo 20 s [PROVISÓRIO] e some; na água afunda. Sem saque.
- Item 5: `SonsCrocodilo.luau`: gemido + pouso + tombo (asset 9113470178) em terra; gemido + sons de água na água.
- Vídeo `review/morte_1112/crocodilo_morte.mp4` (130 s, 5 capítulos). Codex: consultas 0/5, opinião 1/3. Volta dos scripts: `studio/versao_antes_morte_1112/` e ServerStorage.Crocodilo_ANTES_Morte_1112.
- **11/12 — decisão do usuário:** itens 2 a 5 APROVADOS. Item 1 REPROVADO: "caia deitado da forma que esta", não de lado; vale para as duas quedas ("As duas sem virar"). Refação r2: em terra desaba de barriga (patas abrem para os lados/trás, queixo no chão, corpo desce 0,15); na água não rola mais. JSON em `review/morte_1112/clipes_r2/` (repo `clipes_P1/` ainda com a versão antiga até publicar), prévia `review/morte_1112/quedas_preview_r2.mp4`. Saltos máx 2,7°/quadro (terra) e 3,4 (água); chão: 3 vértices até -0,13. Volta: `review/morte_1112/anim_crocodilo_tomba_de_lado.py`. Falta: autorização para publicar os 2 clipes novos.
- **11/12 — refação r2 publicada ("Pode publicar"):** MorteTerra **107729587858404**, MorteAgua **103891971412629** (moderação Approved). Ids trocados em PreCarga, SonsCrocodilo (tombo agora em 1,35 s, quando a barriga bate) e TestePlay — repo = Studio por hash; KFS novas em Crocodilo_Piloto.Animacoes (v1 em Crocodilo_ANTES_Morte_1112). Teste com 2 jogadores: terra e água tocam o clipe novo até 2,9/3,0 e param; sem erros. Vídeo `review/morte_1112/crocodilo_morte_item1_r2.mp4`. Codex opinião 2/3. Item 1 aguarda o usuário; place não salvo, sem commit.
- **11/12 — item 1 refeito APROVADO pelo usuário ("Aprovado").** Lote "Morte do crocodilo" todo aprovado e travado. Falta autorização para salvar o place (132737040932713) e commit/push.
- **11/12 — Salvo e registrado ("Salvar e enviar"):** place do Crocodilo salvo na nuvem **v150** (8 scripts conferidos por hash, iguais ao repositório; sem sobras de teste). Commit + push deste lote.

**11/12/2026 — Decisões do usuário para o lote "Depois do agarrão":** (completa a regra de 17/11; já existe desde 10/12: selvagem com inimigo a até 25 studs leva o corpo ao meio do lago e mergulha; sem inimigo come)
- Montado: aparecem botões para o jogador — Comer ou Levar (segura o corpo na boca enquanto anda/nada; solta ou come quando quiser).
- Roubo: o crocodilo defende a comida — larga o corpo, ataca o ladrão e volta a comer; se estiver perdendo, desiste e o ladrão leva.
- Corpo largado: fica [PROVISÓRIO] 60 s no chão; qualquer um pode comer (o próprio crocodilo volta para ele); depois some devagar.
- Teste: o ladrão é um boneco-animal de teste de outra espécie; roubo por jogador montado fica para quando houver outro animal montável no mesmo place.

**11/12 — Lote "Depois do agarrão": entregue, aguarda aprovação do usuário item por item** (lista aprovada com "Pode seguir"; place não salvo, sem commit)
- Item 1 (montado): `IACrocodilo` `M.IA.comida(plr, "comer"|"levar"|"soltar")` + atributos `CorpoPerto`/`Carregando`; botões COMER e LEVAR/SOLTAR no topo da tela (`MontariaCrocodilo_Cliente`, HUD_ComidaCrocodilo; F e G no PC). Levar = corpo preso na boca (pose SegurarPresa por cima da locomoção); comer = Comer ×2 + Engolir, a locomoção trava e volta no fim. Desmontar/poder com o corpo = solta (poderes recusados levando). Alcance da boca para os botões: 12 studs [PROVISÓRIO].
- Item 2 (corpo largado): fica 60 s [PROVISÓRIO] (atributo `CorpoAte`), some devagar em 3 s; o crocodilo volta para um corpo livre a até 25 studs [PROVISÓRIO] sem inimigo perto; qualquer animal que come carne pode comer.
- Item 3 (ladrão de teste): `Ladrao_Teste` no painel ("Soltar o ladrão", "Ladrão forte"): outra espécie, come carne, vai à comida, pega, leva para longe e come em 6 s; larga e encara quando o dono da comida chega ou bate nele; depois de comer vai embora. Fraco = 40 de vida (boneco), forte = 900 e mordida 150 — valores só do boneco.
- Item 4 (defesa): ladrão a até 12 studs da comida (ou carregando) = larga, briga sem limite de golpes/tempo/território, segue quem foge com a comida; vence = come e volta para a comida; pouca vida (regra existente) = desiste e o ladrão leva.
- Item 5 (com dono, sozinho): igual ao selvagem. O filtro da regra 19 passa a aceitar como alvo quem rouba a comida dele (60 s); fora isso nada muda.
- Correções no caminho: fim de comer não registra mais "interrompida" quando o corpo some ao engolir (selvagem e montado); a Presa_Viva de teste renasce 2 s depois de comida.
- Testes com 2 jogadores (servidor local): terra e água em todos os itens; sem erros dos scripts (cliente 1 com 8 avisos "EditableImage", do Studio). Vídeo `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/agarrao_1112/crocodilo_depois_do_agarrao.mp4`. Volta: `studio/versao_antes_agarrao_1112/` e ServerStorage.Crocodilo_ANTES_Agarrao_1112.
- **11/12 — decisões do usuário (depois da revisão do Codex):** "Autorizo a exceção" — o crocodilo com dono, andando sozinho, pode morder quem rouba a comida dele (60 s), exceção à regra 19 só neste caso; distância para voltar ao corpo largado = 25 studs [PROVISÓRIO] (antes 35; repositório = Studio por hash). Itens do lote seguem aguardando aprovação; vídeo não refeito (a mudança só encurta a distância).
- **11/12 — lote "Depois do agarrão": os 5 itens APROVADOS pelo usuário ("Aprovo").** Pedido junto: os botões COMER/LEVAR/SOLTAR estão fora do padrão do jogo; refazer com ícones de RPG no estilo dos ícones do Lobo Ancestral. Place não salvo, sem commit.
- **12/12 — ícones Comer/Levar/Soltar: ADIADOS pelo usuário** ("Deixe os ícones para depois, estou vendo isto em outro chat"). Rascunho local em `BLENDER/Criaturas/Crocodilo_Primordial_Ref/studio/icones_comida/` (não publicado; botões do jogo seguem os de texto).
- **12/12 — Salvo e registrado ("Salve, commit"):** place do Crocodilo salvo na nuvem **v160** (volta: v150); 5 scripts conferidos por hash, iguais ao repositório; sem sobras de teste. Commit + push deste lote.

**12/12/2026 — Próximo lote escolhido pelo usuário: "Pistas da aproximação". Decisões do usuário:**
- Visibilidade: **discreta, de perto** — esteira fraca e bolhas que só chamam atenção a menos de ~40 studs [PROVISÓRIO]; a emboscada continua forte.
- Parado à espreita (submerso): **bolhas raras e olhos** — de vez em quando uma bolha; topo da cabeça e olhos rente à água; sem esteira.
- Em terra (camuflagem): **capim mexendo e lama** — ao se mexer camuflado, capim/folhas por cima balançam e sai um pouco de lama das patas; parado, nada.
- M0: já existem bolhas + anéis com `Submerso`/`Movendo` (`CrocodiloFX_Cliente`, visíveis até 150 studs, metade no celular); lentidão em terra já existe (andar 2,8 / corrida 8,75 contra nado 8 e submerso 10).
- **12/12 — lista do lote "Pistas da aproximação" APROVADA pelo usuário ("aprovo"):** 1 esteira discreta na água (V fraco + bolhas, ~40 studs); 2 parado à espreita = bolhas raras e olhos rente à água (sobe depois de ~1 s parado, desce ao andar; bote e detecção testados dessa altura); 3 camuflagem em terra = capim/folhas balançando e lama das patas ao se mexer. Vale para selvagem, montado e com dono sozinho. Provisórios: 40 studs, bolha a cada 3–6 s, ~1 s para subir. Não muda dano/alcance/energia/velocidades/clipes/HUD.
- **12/12 — conflito no item 2 resolvido pelo usuário ("Só bolhas raras"):** subir os olhos mostraria o cavaleiro escondido (decisão de 10/12). Parado submerso fica só com bolhas raras; os olhos NÃO sobem. Parado submerso só acontece montado (o selvagem só submerge andando).
- **12/12 — lote "Pistas da aproximação" ENTREGUE (aguarda aprovação item por item):**
  - 1 Esteira na água: os anéis e as 5 bolhas/s (vistos até 150 studs) deram lugar a um V fraco (dois traços em SurfaceGui que se abrem e somem em 2,2 s) + anel pequeno no focinho + 2,5 bolhas/s, só até 40 studs [PROVISÓRIO] (distância medida da cabeça ou do meio do corpo, para o cavaleiro ver a sua), metade no celular.
  - 2 Parado à espreita: sem esteira; 1 bolha a cada 3–6 s [PROVISÓRIO]; "parado" só conta depois de 0,6 s sem andar (evita piscar o atributo `Movendo` no montado).
  - 3 Camuflagem em terra: a Submersão em terra é parada, então as pistas saem ao **deitar e ao levantar** (3 rajadas em 0,9 s): talos de capim seco pulam acima da grama (só em Grass/LeafyGrass) e respingos de lama clara saem do lado de fora das patas (Mud/Ground/Grass/LeafyGrass); areia/pedra: nada; deitado parado: nada. Só até 40 studs.
  - Teste com 2 jogadores (servidor local do Studio, emulador de celular): água (selvagem perto/longe, montado andando/parado/andando), terra (capim, margem de lama, longe, montado). Longe (~65-69 studs): 0 efeitos no Jogador 2. Sem erro novo nos consoles.
  - Não testado: o modo "metade no celular" (o emulador também informa teclado, então `CELULAR` fica falso); o crocodilo com dono andando sozinho (mesmo código do selvagem, sem cena própria). Água de teste é limpa; o pântano real é turvo.
  - Vídeo: `review/pistas_1212/crocodilo_pistas_da_aproximacao.mp4` (71,7 s; capítulos 0 / 31,5 / 47,6). Place NÃO salvo; nada publicado; sem commit.
  - Correção depois da revisão automática do Codex (12/12): a 1ª bolha parado saía logo ao parar; agora a espera de 3–6 s é sorteada ao parar e recomeça ao andar ou emergir. Reteste com 2 jogadores: 1ª bolha 3,3 s depois de parar, a seguinte 4,5 s depois; paradas de 1,1 s, 2,5 s e 1,9 s sem bolha. O vídeo foi gravado antes desta correção (o item 2 pode mostrar uma bolha cedo demais).

**12/12/2026 — Pedido "Roda de ações + mochila de animais" (despachado pelo chat do Lobo). M0 feita; decisões do usuário neste chat:**
- M0: o Crocodilo já tem Montar (aviso da sela), Descansar/Levantar (tecla H + botão DESCANSAR no celular, servidor valida o dono), queda incapacitado do jogador com volta sozinha ao refúgio após 8 s sem golpes (`NoRefugio`). Não tem Chamar nem poção. `ReplicatedStorage.Comum` ainda não existe no place. Tema `crocodilo` existe no gerador comum (prévia aprovada).
- Caído: **igual ao Lobo** — roda com Refúgio (manda na hora; servidor valida), Poção apagada sem reação e Fechar; a volta sozinha após 8 s continua.
- Chamar do refúgio: **igual ao Lobo** — criar o Chamar no servidor do Crocodilo com a mesma espera do Lobo [PROVISÓRIO], anel sem texto na mochila.
- Descansar: **roda + tecla H** — sai o botão DESCANSAR da tela; H continua como atalho no PC.
- Ícones: **tema crocodilo**, gerados na pasta do Crocodilo; publicação dos 6 PNGs (5 ícones + placa) autorizada.

- **12/12 — lote "Roda e mochila do Crocodilo" APROVADO como lista pelo usuário ("Aprovo o lote") e ENTREGUE (aguarda aprovação item por item):**
  - Cliente novo `studio/RodaCrocodilo_Cliente.client.luau` (StarterPlayerScripts): roda pelos módulos comuns (de pé: Montar/Descansar-Levantar/Fechar; caído: Refúgio/Poção apagada/Fechar; no refúgio não abre); aviso "Montar" da sela desligado só na tela do dono; mochila com o crocodilo como Guardião (lugar, estado, anel do Chamar); o cartão só existe para o dono (entra e sai quando muda `DonoUserId`).
  - `MontariaCrocodilo_Cliente`: botão DESCANSAR fica escondido; H continua no PC.
  - `PoderesTeste` (servidor): comandos `montar`, `refugio`, `chamar`; `M.refugioJa` (só dono, só caído) e `M.chamar` (só dono, no refúgio, espera 60 s [PROVISÓRIO] contada de `RefugioDesde`, volta ao lado do dono com 25% da vida, +2/s depois de 5 s sem perder vida); `M.reviver` aceita destino e fração de vida.
  - Ícones tema crocodilo publicados (`studio/icones_roda/ASSETS.txt`). `MenuRodaAnimal` e `PainelMeusAnimais` copiados sem mudança para `ReplicatedStorage.Comum` do place (hash igual ao arquivo).
  - Testes (2 jogadores, emulador de toque 733x391): roda abre ao tocar no corpo; Descansar, Levantar, Montar, Refúgio na hora (6,1 s, antes dos 8 s) funcionaram; Poção não reage e a roda fica; Chamar trouxe a 9,7 studs do dono com 238/950 e subiu 2/s; recusas do servidor: não-dono (descansar/refugio/chamar), "espera (20 s)", "nao esta caido", "nao esta no refugio"; aviso "Montar" desligado só no dono; outro jogador sem roda e sem mochila; cabe na tela; sem erro dos scripts do lote. "No refúgio não abre": conferido pelo código (estado nil), não por toque.
  - Corrigido durante o teste: o não-dono via um cartão "Crocodilo Primordial · Longe" na mochila (agora só o dono). Frase do log "vida cheia" passou a mostrar a % real.
  - Vídeo `review/roda_1212/crocodilo_roda_e_mochila.mp4` (145,7 s; capítulos 0 / 46,7 / 70,4 / 106,0 / 127,6 / 143,7 Fim). Opinião do Codex 1/3: itens 1–4 "parece bom", 5 e Fim "não dá para ver nos quadros". Backup no Studio: `ServerStorage.Crocodilo_ANTES_Roda_1212`; arquivos antes do lote em `studio/versao_antes_roda_1212/`. Place não salvo, sem commit.
  - Correção depois da revisão automática do Codex (12/12): (a) o Refúgio pela roda agora vai na hora, sem o desaparecimento de 3 s, igual ao `K.voltarRefugio` do Lobo; a espera do Chamar começa no mesmo instante. Sem toque, a queda continua voltando sozinha em 8 s, com o desaparecimento. (b) A recusa do Chamar não aparece mais na tela: o servidor responde com o tipo "chamar" e só registra no log; a recusa do Refúgio continua aparecendo. Reteste (2 jogadores): REFUGIO 159,61 → "voltou ao refugio" 159,63; Chamar forçado logo depois: "recusado: espera (59 s)", aviso vazio; recusa do Refúgio na tela "Nao esta caido"; Chamar depois dos 60 s: "de volta com 25% da vida"; queda sem toque: 8,0 s; 0 erros. O capítulo 2 do vídeo ainda mostra o desaparecimento antigo (as 2 regravações não pegaram o momento).
- **12/12 — lote "Roda e mochila do Crocodilo" APROVADO pelo usuário ("Aprovo tudo", itens 1–6).** Place ainda não salvo, sem commit.
  - Place salvo **v182** (12/12; volta v160, o último salvamento deste chat; v161–v181 são versões automáticas do Team Create). Por decisão do usuário o salvamento leva junto o lote "Pistas da aproximação" (ainda não aprovado); o código das Pistas (`CrocodiloFX_Cliente`) fica fora do commit até a aprovação.

**12/12/2026 — Modo automático para finalizar o Crocodilo (decisão do usuário neste chat).** Palavras do usuário: "Quero que finalize o crocodilo, porem neste place, depois mandamos o crocodilo para o place do jogo, pois o lobo esta usando agora. Igulamnet ao lobo, quero que finalize tudo que falta do crocodilo, junto ao codex, sem minha aprovaçao, seguindo os conceitos e design de um rpg realista fantasioso, baseado em aprovações minhas e designs que eu aprovei [...] voce te toda permissão que precisa para terminar o crocodilo, portanto nao me pergunte nada". Vale como a regra 18 para este chat: o "ok" do Codex aprova o item ("aprovado pelo Codex (delegado)"); salvar só no place do Crocodilo (132737040932713); nada no rpg_roblox; regra de jogo nova fica de fora (registrada como pendente para o usuário), seguindo só o que ele já aprovou.
- **12/12 — lote "Finalizar o Crocodilo" (modo automático, aprovação delegada ao Codex).** Fonte das provas: `review/final_1212/` (vídeo `crocodilo_finalizar.mp4`, 115,5 s, e textos/respostas em `conferir/`).
  1. Pistas da aproximação (fechar): **aprovado pelo Codex (delegado)**, rodada 2.
  2. Pistas com o dono andando sozinho: **aprovado pelo Codex (delegado)**. Em 16 s na água, nenhuma esteira, nenhuma bolha, submerso 0%.
  3. Agarrão PvP com jogadores reais: **aprovado pelo Codex (delegado)**, rodada 3.
     - Só o aliado vê "Soltar aliado [E]"; o dono do crocodilo não vê. As duas telas foram gravadas no mesmo instante.
     - O clique real leva o aliado até a cabeça, e os golpes acertam a 4,7–5,5 studs.
     - A pegada conta a partir do contato e solta em 2,50 s exatos; com o aliado, soltou em 1,73 s.
     - Depois vem a imunidade de 8 s: uma 2ª tentativa vira só a mordida.
  4. Agarrão em água rasa com a presa andando: **aprovado pelo Codex (delegado)**.
     - Em 1 de 3 tentativas a presa foi capturada pela cabeça (deriva 0, arremesso de 8 studs).
     - Em 2 de 3 foi só a mordida (dano 10, com encosto), porque a presa anda 0,72 stud entre a colocação e o fechamento.
     - A mira não foi mudada. **Fica para o usuário** decidir se quer que a boca acompanhe a presa nos últimos 0,2 s.
  5. Curva em S montado: **corrigido e aprovado pelo Codex (delegado)**.
     - Correção em `PoderesTeste.luau` (~2643): ao virar direto para o outro lado, a curva troca de lado sem passar 1 quadro pelo Nado, e a saída da curva para o Nado leva 0,4 s.
     - Antes: em 7 de 7 trocas o peso descia a 0,60 por 0,30 s (18,4% do tempo abaixo de 0,9).
     - Depois: o pior caso nas trocas é 0,861 (4,1% do tempo abaixo de 0,9, média 0,987).
     - A parada final ainda desce a 0,755 por 0,23 s; não foi mexida.
  6. Sons calmos com sela, arrasto e presa: **PENDENTE para o usuário**. O Codex não ouve áudio, então precisa ouvir o capítulo 6.
     - Medido: sela de 0 a 0,154 em 0,2 s, some em 1,1 s; passos na areia somem em 0,6 s; arrasto de 0 a pico em 0,5 s, some em 1,2 s, só fora da água.
     - O "estalo" já chega ao silêncio antes do fim da amostra; o Codex retirou a correção que tinha pedido.
  7. Sentido de Vibração: **aprovado pelo Codex (delegado)**.
     - Percebe 2 jogadores ao mesmo tempo; o dono recebeu 25 eventos e o outro jogador 0 (com 1 cópia do módulo).
     - Custo de 11–20 µs por leitura, ou seja 0,05–0,08 ms/s por crocodilo.
  8. Os 7 pedidos do Crocodilo que estavam "despacho: pronto" foram marcados como concluídos: **aprovado pelo Codex (delegado)**.
  9. Place salvo **v185**. Para voltar, use a v182; v183 e v184 são automáticas do Team Create.
  - Limitações:
    - Em água funda o avatar de teste afunda e não chega à cabeça do crocodilo, então o "Soltar aliado" foi testado em terra.
    - O cliente do dono mostra 8 erros "EditableImage is not accessible" (os ícones caem para traços simples). A correção depende de uma opção em Experience Settings, que é do usuário.

**14/12/2026 — Decisões do usuário para o Crocodilo no mapa do jogo (rpg_roblox):**
- **População:** "2 por territorio". São 2 crocodilos selvagens em cada um dos 11 `Territorios` já marcados em `Pantano_Nebuloso/Habitats/Crocodilo_Primordial`, 22 no total.
- **O jogador não recebe crocodilo ao entrar.** Palavras do usuário: "O jogador nao recebe nada ao entrar, ele deve se equipar e desbloquear itens para lutar com os animais e conseguir seu ovos."
- **Ordem:** preparar e testar o pacote no place do Crocodilo agora. Importar no rpg_roblox quando o chat do Lobo liberar.
- O lote "Finalizar" recebeu commit 48272e3 e foi enviado ao GitHub (autorizado pelo usuário).
- O vídeo foi refeito como `review/final_1212/crocodilo_finalizar_v2.mp4`. No 1º vídeo, os capítulos 1 e 2 tinham só a cartela parada.
- **14/12 — vídeo v3** (`review/final_1212/crocodilo_finalizar_v3.mp4`, 136 s). O usuário viu que, na curva em S, o crocodilo ficava parado. Era defeito da gravação, não do jogo: o script de teste mandava a direção direto ao servidor, e a montaria do cliente sobrescrevia isso a cada quadro, então o crocodilo só girava no lugar. Regravado com o atributo de teste `TESTE_MontariaDir`: montado, nadou 80 studs em 12 s, com o rumo indo de +24° a −42° e voltando. A gravação "antes" tinha o mesmo defeito e saiu do vídeo; o antes/depois fica só pelos números medidos (pior peso 0,60 → 0,86).
- **14/12 — Curva em S sem animação (reclamação do usuário: "nao teve animacao nenhuma, foi so ele parado ido pra esquerda e direita").**
  - **Causa:** nadando montado, a curva tocava o `CurvaLenta`. Esse clipe é derivado do NadoParado e serve para virar devagar: a cauda mexe só 8–24° em 3 s. Por isso o crocodilo parecia duro, só girando.
  - **Correção** (`PoderesTeste.luau`, no bloco da curva nadando):
    - a partir de 3 studs/s, a curva toca o `CurvaAquatica` (já publicado e usado pela IA), que bate a cauda como o Nado (até ±34° na ponta) e dobra o corpo para o lado da curva;
    - abaixo de 3 studs/s continua o `CurvaLenta`.
    - Volta: `MC.curva_nadando_v = math.huge`, `studio/versao_antes_curva_1412/` ou `ServerStorage.Crocodilo_ANTES_Curva_1412`.
  - **Teste** no mesmo Play, mesmo S montado (80 studs em 12 s):
    - antes: CurvaLenta tocou 11,9 s; a Cauda5 teve 283° de movimento.
    - depois: CurvaAquatica tocou 11,3 s; a Cauda5 teve 584° de movimento.
  - **Estado:** o Edit está igual ao arquivo (224025 bytes, mesmo hash). Place não salvo, sem commit.
  - **Vídeo:** `review/final_1212/crocodilo_finalizar_v4.mp4`, capítulo 5 com antes e depois lado a lado.
- **14/12 — Arrasto real da presa (decisão do usuário).** O trecho "segura a presa e arrasta" do vídeo v4 era só um teste de som: o clipe tocava com o crocodilo parado. Não existia mecânica de arrasto.
  - **Quando:** durante o agarrão, com a presa viva. O crocodilo anda de ré puxando a presa pela boca, em direção à água. A presa continua podendo escapar no tempo de sempre.
  - **Montado:** decide o jogador. Segurando a presa, puxar para trás no controle faz o crocodilo andar de ré arrastando; não há botão novo.
  - **PvP:** só animais e presas (PvE). Jogador agarrado não é arrastado.
  - **Distância:** até chegar à água ou no máximo cerca de 10 studs. Depois segura ou rola. Números PROVISÓRIOS.
  - A regra de 17/11 (levar o corpo embora ou comer depois de neutralizar) continua em aberto e não entra agora.
- **14/12 — Arrasto real construído** (no Edit do place do Crocodilo; place não salvo, sem commit).
  - **Código** (`PoderesTeste.luau`):
    - `arrastar()` roda dentro da sustentação do agarrão, só em PvE e em terra.
    - Selvagem: acha a água mais perto (até 32 studs) e anda de ré até ela.
    - Montado: anda de ré quando o comando do cavaleiro aponta para trás. A locomoção montada fica parada enquanto ele segura a presa e as patas tocam o ArrastarPresa.
    - Para na água, aos 10 studs ou quando a sustentação acaba (3,5 s, sem mudança).
    - Config: `Agarrao.arrasto = {vel 2,0, max 10, giro 70, raio_agua 32, cos_re 0,3}` PROVISÓRIO.
  - **Clipes:**
    - O ArrastarPresa puro fechava a boca mais que a pegada: dentes 1,19 dentro da presa, contra 0,27 parado.
    - Criei 6 KeyframeSequences no Edit: `Crocodilo_ArrastarSegurar{Presa,LadoE,LadoD}_Boca0/1`. São as patas, o corpo e a cauda do ArrastarPresa com o pescoço, a cabeça e a mandíbula do par da pegada.
    - O ArrastarPresa original fica por baixo com peso 0,001, só para o som.
    - **Ainda não publicados:** têm id temporário, funcionam no Play do Studio, mas não em cliente real. Publicar precisa do "sim" do usuário.
  - **Testes** (Play de 1 jogador):

    | Cena | Arrasto | Dentes na presa (cravar 0,40) |
    |---|---|---|
    | Selvagem, antes | sem arrasto | 0,19–0,28 |
    | Selvagem, depois | 6 studs em 3 s, "agua a 8 studs" | 0,28 |
    | Montado | — | 0,40 |

    - No cliente montado tocaram o par da cabeça (0,39/0,61) e o ArrastarPresa nas patas (1,00).
  - **Vídeo:** `review/final_1212/crocodilo_arrasto_v1.mp4`.
  - **Volta:**
    - `Agarrao.arrasto.ativo = false`;
    - `studio/versao_antes_arrasto_1412/`;
    - `ServerStorage.Crocodilo_ANTES_Arrasto_1412`.
- **14/12 — Arrasto v2: o usuário reprovou porque o crocodilo "esta se tremendo com o animal na boca".**
  - **Causas:**
    - os clipes do arrasto copiavam a cabeça do par Segurar, que tem as sacudidas laterais, e tocavam 2,5 vezes mais rápido (velocidade do arrasto);
    - o corpo seguia com o balanço da luta (1,2°);
    - a presa tinha um tremor de 11 rad/s.
  - **Correção:**
    - nos 6 clipes `Crocodilo_ArrastarSegurar*_Boca0/1`, pescoço, cabeça e mandíbula ficam fixos na pose inicial do par, com mordida firme;
    - arrastando, o corpo não balança (`amp = 0`) e a presa só balança de leve, sem o tremor;
    - `arrasto.vel` caiu de 2,0 para 1,3 studs/s: o clipe toca a 1,65x em vez de 2,5x.
  - **Medido no cliente:**

    | Situação | Movimento dos ossos (graus/s) | Presa em relação à cabeça (graus/s) |
    |---|---|---|
    | Segurando parado (clipe aprovado) | pescoço 19, mandíbula 18 | — |
    | Arrastando, selvagem | pescoço, cabeça e mandíbula 0 | 8 |
    | Arrastando, montado | cabeça 1, mandíbula 1 | 12 |

    - Dentes: 0,27 (selvagem) e 0,40 (montado), dentro do limite de cravar 0,40.
  - **Vídeo:** `review/final_1212/crocodilo_arrasto_v2.mp4`.
  - **Estado:** clipes ainda não publicados; place não salvo; sem commit.
- **14/12 — Arrasto v2 APROVADO pelo usuário** ("Aprovado"). Curva em S (v4): sem resposta explícita.
- **14/12 — Publicado, salvo e commitado** (autorização do usuário: "Sim, os três").
  - **Clipes publicados** (moderação Approved). Os JSON estão em `clipes_P1/Crocodilo_ArrastarSegurar*.json`. Gerador, manifestos e ids estão em `studio/publicacao_piloto_repouso_2911/lote_arrasto_1412/`.

    | Clipe | Inteiro | Só cabeça (montado) |
    |---|---|---|
    | ArrastarSegurarPresa_Boca0 | 114757698521681 | 124921827857081 |
    | ArrastarSegurarPresa_Boca1 | 118260626120801 | 93363314626375 |
    | ArrastarSegurarLadoE_Boca0 | 103025081111622 | 79545729215783 |
    | ArrastarSegurarLadoE_Boca1 | 126631260867871 | 111354623867222 |
    | ArrastarSegurarLadoD_Boca0 | 128559424365395 | 75000734261562 |
    | ArrastarSegurarLadoD_Boca1 | 106211210349397 | 136106535992050 |

  - **Conferência:** os clipes baixados de volta da nuvem batem com os do Edit: 55 quadros, 1540 poses, diferença máxima de 0,03°.
  - **Ids ligados** em `TestePlayCrocodilo.luau` (PUBLICADOS) e `PreCargaAnimCrocodilo_Cliente.client.luau`. O Edit está igual aos arquivos (mesmo hash). O som de arrasto continua vindo do `ArrastarPresa`, já publicado.
  - **Correção no montado:** as patas já tocam o `ArrastarPresa` inteiro, então o arrasto não toca mais a cópia `#cabeca` dele, que tinha id temporário e não tocaria em cliente real. `pararArrasto` agora para só a faixa que o arrasto tocou.
  - **Reteste** (Play de 1 jogador, sem nenhum aviso de id temporário e sem erros):

    | Caso | Clipes publicados que tocaram | Distância | Dentes na presa |
    |---|---|---|---|
    | Selvagem | ArrastarSegurarLadoE 0,29/0,71 | "agua a 12 studs" | 0,27 |
    | Montado | cópias só cabeça 0,39/0,61 + ArrastarPresa nas patas 1,00 | 3,3 studs, parou sem comando | 0,40 (limite 0,40) |

    Não houve teste com 2 clientes reais.
  - **Place salvo na v194.** Antes de salvar, a nuvem tinha as v186 a v193, automáticas do Team Create desta sessão (14/12, 17:52 a 19:41), da mesma conta. Para voltar, use a **v185**.
  - **14/12 — Ratificado pelo usuário ("sim"):** a autorização era para 6 clipes, mas foram publicados 12 (as 6 cópias só cabeça a mais). O usuário aceitou as 6 cópias depois de avisado; elas ficam.
  - **Volta dos ids:** `studio/versao_antes_arrasto_1412/`, com TestePlay e PreCarga anteriores, e `ServerStorage.Crocodilo_ANTES_Arrasto_1412`.
- **14/12 — Curva em S (v4) APROVADA pelo usuário** ("Aprovo a curva").
- **14/12 — Sons reenviados:** `review/final_1212/crocodilo_sons_v5.mp4` (43 s; sela 0:00, arrasto selvagem 0:20, arrasto montado 0:32).
  - Os vídeos do arrasto v1/v2 saíram mudos: o Studio estava em volume 0 no mixer na hora da gravação. Tomadas novas com o volume do processo em 0,001 só durante a gravação, depois de volta a 0.
  - O arrasto toca, mas baixo: no jogo o som `arrasta` sai com volume ~0,013. Na gravação ele fica uns 20–25 dB abaixo da sela; os picos de −13 dB nos capítulos 2 e 3 são o fechar da boca, não o arrasto.
  - Aguarda o usuário ouvir.
- **14/12 — "Aumentar o arrasto" (pedido do usuário).** Em `SonsCrocodilo.luau`, o som `arrasta` mudou de vol 0,12 / entra 0,5 / abafa −30 / medio −6 / ganho 5 para vol 0,3 / entra 0,3 / abafa −15 / medio −3 / ganho 9,4. Os outros sons não mudaram.
  - Medido na gravação: o arrasto subiu de cerca de −40 dB para cerca de −23 dB, nos dois casos (selvagem e montado). Fica uns 6 dB abaixo do fechar da boca. No jogo, o volume do som chega a 2,8.
  - O Edit está igual ao arquivo. Volta: `studio/versao_antes_som_arrasto_1412/` ou `ServerStorage.Crocodilo_ANTES_Arrasto_1412.SonsCrocodilo`.
  - Vídeo `review/final_1212/crocodilo_sons_v6.mp4`. Aguarda o usuário; place não salvo e sem commit.
- **14/12 — "Achei alto" (usuário sobre o v6).** O som `arrasta` foi para vol 0,15, abafa −20 e medio −4. Na gravação fica em cerca de −30 dB, entre o original (−40) e o v6 (−23), nos dois casos (selvagem e montado). O Edit está igual ao arquivo. Vídeo `review/final_1212/crocodilo_sons_v7.mp4`. Aguarda o usuário.
- **14/12 — Som do arrasto v7 APROVADO pelo usuário** ("Aprovado"). Os sons da sela já estavam no capítulo 1 do v5/v6. Place salvo e commit feitos com autorização do usuário ("Sim, os dois").
  - Place salvo: o Studio respondeu **v196**. Antes havia só as v195 e v196, automáticas do Team Create desta sessão. Para voltar, use a **v194**.

**14/12/2026 — Lote "Crocodilo no mapa do jogo": decisões do usuário.**
- O selvagem trata o jogador igual aos bonecos. Em terra, ameaça e só morde quem insiste. Na água, embosca sem avisar.
- Brigas com outras espécies (regra 19) ficam para um lote depois, comum a todos os animais.
- Lista do lote aprovada pelo usuário ("Pode seguir"). Itens: (1) crocodilo independente; (2) territórios; (3) jogadores como alvo; (4) desempenho; (5) pacote pronto; (6) vídeo com capítulos e relatório.
- **14/12 — Lote ENTREGUE, aguarda o usuário item por item.** Vídeo: `review/final_1212/crocodilo_mapa_v2.mp4` (155 s). O título de cada item aparece numa cartela preta de 2 s antes do capítulo (regra 17), e a imagem do jogo fica sem texto (decisão de 11/12). Os capítulos também estão nos metadados. O v1 não tinha cartelas; a revisão do Codex apontou a falta.
  - **O que mudou:**
    - `CrocodiloMapa_Servidor` (novo, em ServerScriptService):
      - procura os marcadores e cria 2 crocodilos por marcador em `workspace.Fauna_CrocodiloPrimordial`;
      - cada crocodilo tem a sua cópia dos módulos em `ServerStorage.CrocodiloMapa_Mods`;
      - quem cai volta em 180 s;
      - o crocodilo dorme a mais de 220 studs do jogador mais perto e acorda a menos de 180;
      - o evento `ReceberGolpe`, só no servidor, recebe dano vindo de outros scripts.
    - Modelo `ServerStorage.CrocodiloPrimordial_Modelo`: o crocodilo de teste sem assento.
    - `PoderesTeste`, `TestePlayCrocodilo` e `IACrocodilo`: com o ObjectValue `Raiz`, usam a pasta do próprio crocodilo. O atributo `AlvoJogadores` põe os jogadores como alvo, e um jogador nunca vira comida. O crocodilo do mapa manda os efeitos pelo `Crocodilo_FX` da própria pasta.
    - Clientes de efeitos, olhos, patas e sons: agora acompanham cada crocodilo (o de teste e os da etiqueta `CrocodiloPrimordial`). As ligações caem quando o crocodilo sai do jogo. Os olhos só são calculados até 120 studs.
    - O crocodilo de teste continua igual.
  - **Testes (place do Crocodilo, 1 jogador):**
    - 4 crocodilos em 2 territórios agiram cada um por si.
    - Em terra, avisaram, o jogador recuou e não houve mordida (vida 100).
    - Na água, emboscaram sem aviso: pegada pelo braço e mordida (100 → 82). Em outra tomada, 2 mordidas de 10 e uma pegada da qual o jogador escapou.
    - Morte por `ReceberGolpe`: o crocodilo caiu, o corpo sumiu aos ~20–23 s e ele voltou curado 179,5 s depois, a 2–11 studs do centro do território.
    - 22 crocodilos no servidor: 0,8–0,96 ms por quadro dormindo e 2,5 ms com 21 acordados, a 60 quadros/s. No jogador: CPU de render 4,5 ms (contra 4,2 longe) e sons 0,35 ms por quadro.
    - Cópia limpa simulada (sem `Teste_Crocodilo` e com 8 scripts de fora desligados): sem erro, sons 36/36.
  - **Pacote:** `ServerStorage.PACOTE_CrocodiloPrimordial` e `studio/pacote_mapa/LEIA-ME.md`. O `Crocodilo_Piloto` (162 mil objetos) não foi copiado; o LEIA-ME manda trazê-lo inteiro.
  - **Números PROVISÓRIOS:** corpo 20 s; volta 180 s; dorme a mais de 220 studs e acorda a menos de 180; raio padrão 46 studs.
  - **Volta:**
    - arquivos em `studio/versao_antes_mapa_1412/`;
    - no Studio, `ServerStorage.Crocodilo_ANTES_Mapa_1412`;
    - para desligar, `CrocodiloMapa_Servidor.Enabled = false`.
  - **Pendente:**
    - importar para o rpg_roblox (exige autorização; o Studio é do chat do Lobo);
    - salvar o place (não salvo) e fazer o commit;
    - testar com 2 clientes reais;
    - armas do jogo (hoje o jogador não fere o selvagem);
    - brigas entre espécies (lote futuro).

**14/12/2026 — Selvagem discreto: fundo e boiando (pedido e decisões do usuário).**
- Pedido do usuário: "quero que os crocodilos fiquem alternando entre ficar no fundo e boiando, predominando ficar no fundo da agua, para ser discreto."
- **Proporção:** cerca de 75% no fundo. Fica 25–45 s no fundo, depois boia 8–15 s e volta [PROVISÓRIO].
- **Ao nadar:** se estava no fundo, atravessa submerso; se estava boiando, nada na superfície.
- **Ataque:** se um jogador entra na água perto, o crocodilo percebe, sobe e embosca sem aviso (mesmas regras de hoje).
- **Quem:** só o selvagem. O crocodilo com dono continua como hoje.
- "Pode seguir" do usuário em 14/12/2026.
- **Implementado (14/12, sem salvar o place):** IACrocodilo, tabela `FUNDO` (`ligado`, tempos, descida 1,6 s, subida 0,8 s).
  - Parado na água funda (profundidade ≥ mínimo da Submersão), ele mergulha (clipe Mergulho) e deita no fundo: pivô 1,0 acima do fundo, clipe Repouso, atributos NoFundo + Submerso.
  - Acabado o tempo, sobe (Emersão) e boia (Espreita). Acabado o tempo de boiar, até no meio da patrulha, ele para e desce.
  - No fundo, a patrulha só escolhe pontos na água e anda pelo fundo (clipe AproximacaoSubmersa). Se a água ficar rasa no caminho, sobe e boia.
  - Ameaça (jogador ou presa que se mexe na água perto): sobe em 0,5 s e marca a emersão, para a Emboscada de hoje valer. Alcance, dano e regras não mudaram.
  - Com dono, montado, caído ou fora da água: sai do fundo. PoderesTeste: deitado no fundo não faz gesto de parado.
  - A prainha fixa da patrulha (-300,-264) só vale no lago de teste; nos territórios do mapa, o ponto de terra é sorteado.
  - RETORNO: `FUNDO.ligado = false`, ou `studio/versao_antes_fundo_1412/` (local) e `ServerStorage.Crocodilo_ANTES_Fundo_1412` (Edit).
  - Ajustes do teste: acabado o tempo de boiar no meio da patrulha, ele para e desce. No fundo, só escolhe ponto de patrulha fundo; se o caminho à frente (6 studs) fica raso, para e continua deitado.
- **Testes (Play no place do Crocodilo, 4 selvagens em 2 territórios, sem salvar):**
  - 5 min: 72% do tempo na água no fundo (70% do tempo total), 0 erros. Esperado pelos tempos provisórios, com subidas e descidas: cerca de 72%.
  - Das 22 idas ao fundo, 19 duraram 25–47 s; 3 foram curtas (10–16 s), saindo por raso no caminho (fica como limitação).
  - Emboscada a partir do fundo: jogador entra na água a 13 studs; o crocodilo sobe em 0,4–0,9 s ("subiu do fundo (ameaca: alvo)") e ataca sem aviso. Vida do jogador 100 → 80 numa tomada, 100 → 90 (mordida de 10) em outra. Alguns botes erram por alcance, como antes, porque o jogador simulado nada em círculo.
  - Arquivo local = Edit (hashes IACrocodilo 839581024, PoderesTeste 278373716); selene 0 erros.
- **Vídeo:** `review/final_1212/crocodilo_fundo_v1.mp4` (63 s; capítulos 0:00 e 0:38,7, com cartelas). Tomadas em `review/fundo_1412/`.
- **Opinião do Codex sobre o vídeo (2/3 do lote):**
  - Item 1 "ajustar": as placas douradas ainda aparecem sob a água, e boiando expõe bastante do dorso.
  - Item 2 "problema": aos 57 s os dois crocodilos se sobrepõem; aos 61 s parecem saltar juntos acima da água (conferir lançamento por colisão).
  - Não é aprovação; nada foi corrigido por causa dela.
- **Consultas ao Codex (0/5):** nenhuma no meio do lote. O registro do lote tem só as 2 opiniões sobre vídeo, que não contam como consulta.
- **15/12: usuário APROVOU os 2 itens** (fundo/boiando e emboscada a partir do fundo). Pediu: "so arrume essa colisao, um crocodilo nao deve subir em cima do outro".

**15/12/2026 — Um crocodilo não sobe no outro; ataque "um de cada vez" (decisão do usuário).**
- **Causa:** os raios que medem o chão e a água sob as patas ignoravam o próprio crocodilo, os bonecos e os jogadores, mas não os outros crocodilos. As costas do vizinho viravam "chão".
- **Correção 1 (PoderesTeste):** `outrosCrocs()` (etiqueta CrocodiloPrimordial + o de teste) entra em `ignorarMedicao`, `chaoMont` e `chaoFirme`.
- **Correção 2 (IACrocodilo):** andando ou nadando pela IA, os corpos não se sobrepõem. São 2 círculos por corpo, de raio 3,5 [PROVISÓRIO]; ao encostar, ele desliza para longe. RETORNO: `SEP.r = 0`.
- **Pergunta ao usuário:** no bote os dois ainda se atravessavam. Escolha do usuário em 15/12: "Um de cada vez".
- **Correção 3 (IACrocodilo):** no mesmo alvo, ataca quem começou primeiro (atributos IAAlvo/IAAlvoDesde). O outro espera a 12 studs, de frente, e ataca quando o primeiro termina, desiste ou cai. Defesa do dono e disputa de comida ficam como antes. RETORNO: `VEZ.ligado = false`.
- **Cópias de antes:** `studio/versao_antes_colisao_1412/` e `ServerStorage.Crocodilo_ANTES_Colisao_1412`.
- **Testes (Play, place do Crocodilo):**
  - 3 rodadas com o jogador na água: antes da correção 3, os corpos não chegaram a menos de 6,2 studs nas rodadas, mas numa tomada passaram um por baixo do outro (0 a 1,5 stud por 1,5 s).
  - Depois da correção 3, "espera a vez" apareceu em todas as rodadas; os corpos ficaram a no mínimo 7 e 8 studs. Repetição com monitor: 0 amostras encostados.
  - Tomada do vídeo: 0 amostras encostados; vida do jogador 100 → 90.
  - Colocados encostados de propósito, em terra e na água, eles se afastaram (9,8 a 19,5 studs). Em terra, o pivô ficou a 2,9–3,5 do chão (altura normal); nenhum subiu no outro.
  - 0 erros. Local = Edit: IACrocodilo 431963647, PoderesTeste 270310273.
- **Studio:** o Studio de 14/12 foi fechado; o place foi reaberto em 15/12 e o Team Create tinha guardado tudo. A versão na nuvem agora é 206 (não fui eu que salvei).
- **Vídeo:** `review/final_1212/crocodilo_vez_v1.mp4` (28 s, 1 capítulo com cartela).
- **Opinião do Codex sobre o vídeo (3/3):** "não dá para ver nos quadros". Não há sobreposição evidente, mas não dá para confirmar a espera nem a distância pela prancha; ele pede conferir no vídeo contínuo.
- **15/12: APROVADO pelo usuário** ("Aprovo"). Interruptores: `SEP.r = 0` e `VEZ.ligado = false`. O filtro dos raios (`outrosCrocs`) não tem interruptor; volta só pelas cópias de antes. Place não salvo; sem commit.

**15/12/2026 — Lote "Crocodilo com 2 jogadores": lista aprovada pelo usuário ("Pode seguir").**
- Escolha do usuário para o próximo lote: "Teste com 2 jogadores". Fica no place do Crocodilo, com servidor local e 2 clientes abertos pelo Claude.
- **Itens:**
  1. Os dois veem os mesmos crocodilos no mesmo lugar, com animações nos dois (fundo, boiando, nado), olhos, bolhas e sons.
  2. Emboscada: o jogador 1 entra na água e o jogador 2 vê o ataque e o dano.
  3. Dois jogadores na água: "um de cada vez" no mesmo alvo e alvos diferentes, sem um crocodilo subir no outro.
  4. Morte e volta em 180 s, vistas pelos dois.
  5. Dormir e acordar.
  6. Vídeo com capítulos e relatório.
- **Aceite:** zero erros no servidor e nos clientes; mesmas posições nos dois clientes; animações tocando nos dois.
- **Defeitos:** correção só nos scripts do Crocodilo, dentro do lote. Salvar e commit só com pedido do usuário.
- **15/12 — Lote ENTREGUE, aguarda o usuário item por item.** Vídeo `review/final_1212/crocodilo_2jogadores_v1.mp4` (175 s). Tela dividida: à esquerda o jogador 1, à direita o jogador 2; cartela preta com o título antes de cada capítulo. Tomadas e montagem em `review/dois_1512/` (`montar.py`). Nenhum script do jogo foi mudado; o Edit não foi salvo; sem commit.
  1. **Mesmos crocodilos:** em 20 s de amostras a cada 0,2 s, as posições dos 4 crocodilos batem entre o servidor e os dois clientes, no mesmo horário do servidor (diferença abaixo de 0,5 stud nas amostras comparadas). Nos dois clientes, todas as animações tocaram com duração real (nenhuma faixa com duração 0) e os sons tocaram nos crocodilos perto dos jogadores.
  2. **Emboscada:** o jogador 1 entra na água; os dois crocodilos sobem do fundo; um ataca e o outro espera a vez. A vida caiu de 100 para 90, 82 e 75. O cliente do jogador 2 viu essas quedas com menos de 0,2 s de diferença do servidor, e as animações de subir e atacar (Emersão, mordida etc.) com duração real.
  3. **Dois jogadores na água:**
     - O 01_1 atacou o jogador 1 e, quando o jogador 2 entrou, passou para ele (vida do jogador 2: 100 para 74).
     - Os dois crocodilos nunca ficaram a menos de 10 studs um do outro.
     - Teste dedicado com dois crocodilos no mesmo jogador: o 01_1 mordeu 3 vezes (100 para 64) e desistiu; o 01_2 ganhou a vez e acertou as 3 dele (67 para 29).
     - **Observação, não reproduzida:** numa rodada, o crocodilo que esperou a vez fez 3 tentativas sem dano contra um jogador parado na beirada rasa e desistiu. Não se repetiu no teste dedicado.
  4. **Morte:** derrubado pelo `ReceberGolpe` (o caminho do jogo). Os dois clientes viram, com menos de 0,5 s de diferença: queda (3290,6), afundar devagar, sumir aos poucos (3311–3314) e ir para o refúgio.
  5. **Volta:** "CURADO (renasceu)" em 3471,3, ou seja, 180,7 s depois da queda, com 100% da vida. Os dois clientes mostram o crocodilo no mesmo ponto e na mesma hora, e ele volta a patrulhar.
  6. **Dormir e acordar:** com os jogadores a cerca de 400 studs, os 4 crocodilos dormiram em 0,3 s. Quando os jogadores voltaram à margem, acordaram em 0,7 s. O jogador 2 viu as duas mudanças na mesma hora.
  - **Erros:** 0 no servidor e 0 nos dois clientes (conferido na 2ª sessão, ao final dos itens 4 e 5). Na 1ª sessão: 0 no servidor e 0 nos clientes no começo; não conferi os clientes de novo antes de fechar.
  - **Erro meu de teste, corrigido:**
    - O `require` do módulo pelo console da integração criou uma 2ª cópia do PoderesTeste. A morte feita por ela não voltava ("não está caído"), porque a cópia do jogo não sabia da queda.
    - A sessão foi refeita do zero e a morte passou a ser feita pelo `ReceberGolpe`. Não é defeito do jogo.
    - Também desliguei a IA do crocodilo de teste no lugar errado (na pasta, não no modelo) na 1ª rodada do item 3. A rodada foi repetida com ele desligado e fora do lago.
  - **Opinião do Codex sobre o vídeo (1/3):**
    - itens 1, 2 e 4: "parece bom";
    - itens 3, 5 e 6: "não dá para ver nos quadros" (a vez de atacar, a volta e o repouso não aparecem nas pranchas). As medidas estão acima.
  - **Consultas ao Codex:** nenhuma.

**15/12/2026 — Pedido do usuário: "O crocodilo deve ser mais agressivo e rastrear mais de longe, e ser mais rápido também na água". Decisões do usuário (15/12), todas [PROVISÓRIO]:**
- Alcance: na água de 34 para cerca de 60 studs; em terra, de 24 para 40.
- Velocidade na água +50%: nado de 4,5 para 6,8; ataque na água de 7 para 10,5.
- Desiste menos: de 3 para 5 mordidas; calma depois de desistir de 15 para 6 s.
- Vê quem está parado na água (hoje só percebe quem se mexeu nos últimos 4 s).
- Ficam como estão: perseguir fora do território e o aviso antes de morder em terra.
- **15/12 — decisão do usuário durante o lote:** "Só desiste se a pessoa fugir". O tempo de perseguição (4,5 s) e a distância (24 studs) só contam enquanto o alvo se **afasta** da boca do crocodilo; se o alvo está parado ou sendo alcançado, ele continua. O limite do território não mudou. Chave `K.so_fuga` (para voltar: `false`). [PROVISÓRIO]

**Lote "Crocodilo mais agressivo" — ENTREGUE em 15/12, aguarda o usuário item por item.**
- **Mudança:** só em `studio/IACrocodilo.luau`, igual no arquivo e no Edit (hash 745987489).
  - Números: `ve_agua` 60, `ve_terra` 40, `vel_nado` 6,8, `vel_ataque_agua` 10,5, `golpes_max` 5, `calma` 6.
  - Chaves novas, cada uma desligável com `false`: `ve_parado` (vê quem está parado na água) e `so_fuga` (só desiste da perseguição se o alvo fugir).
  - Cópias de segurança: `studio/versao_antes_agressivo_1512/IACrocodilo.luau` e `ServerStorage.Crocodilo_ANTES_Agressivo_1512` no Edit (hash 431963647).
  - O place não foi salvo; não houve commit.
- **Teste:** servidor local com 2 jogadores. Vídeo `review/final_1212/crocodilo_agressivo_v1.mp4` (91 s, 5 capítulos), montado com `review/dois_1512/montar_agr.py`.
  1. **Mais longe:** um jogador parado na água a 46 studs foi notado. O crocodilo subiu do fundo e foi atacar (o limite antigo era 34).
  2. **Velocidade:** no ataque nadando, chegou a 10,7 studs/s (o limite novo é 10,5); na patrulha nadando, a 7,4 studs/s (eram 4,5).
     - A aproximação submersa de longe usa o poder Submersão, que tem velocidade própria. Ela **não mudou** (não estava nos itens aprovados).
     - Também continua o limite de 40 s por ataque, que existia antes ("desistiu: tempo").
  3. **Desiste menos:** "desistiu de Player1 (já atacou 5 vezes)", mais de uma vez. **Atenção:** o limite conta **golpes**, não só mordidas. Entram na conta a mordida, a Submersão, a Emboscada e a Cauda de Maré; em terra, uma tentativa de mordida que erra conta meio golpe. A contagem é a mesma de antes; só o limite subiu de 3 para 5. Depois de desistir, voltou ao mesmo jogador cerca de 6 s depois (calma de 6 s).
  4. **Parado:** jogador preso no lugar, sem se mexer, desde o segundo 0. O crocodilo atacou aos 8,1 s, a 30 studs, depois de passada a memória de 4 s. O outro crocodilo atacou aos 34,9 s.
  5. **Um de cada vez:** continua; o segundo crocodilo ficou em "espera a vez".
  6. **Fuga para a terra:** os dois desistiram ao sair do território e voltaram para a água.
  - **Erros:** 0 no servidor nas duas sessões.
- **Ocorrência:** o PC reiniciou às 17:21 no meio do teste e fechou todos os Studios. As mudanças no Edit sobreviveram (Team Create; os hashes conferem) e o teste foi refeito.
- **Opinião do Codex sobre o vídeo (1/3):**
  - item 1: "parece bom" (a distância não se mede pela imagem);
  - itens 2 e 3: "não dá para ver nos quadros";
  - item 4: "parece bom";
  - item 5: "ajustar" (a fuga em terra e o ponto onde desistem ficam pouco claros; pede câmera mais perto da margem).
- **Consultas ao Codex:** nenhuma.

**15/12/2026 — Pedido do usuário: "Quero que ele fique mordendo mais e use o agarrão". Decisões do usuário (15/12), todas [PROVISÓRIO]:**
- Mordidas mais seguidas: a pausa entre mordidas cai de ~2,5 s para ~1,2 s, e o limite sobe de 5 para 8 golpes.
- O Agarrão prende o jogador com as regras já aprovadas para presa pequena: segura 3,5 s, 10 de dano ao pegar mais 4 por segundo, e o jogador não anda enquanto está preso.
- Vale na água e na beira rasa. Em terra continua como está.
- Na água ele só segura; não puxa para o fundo.
- **15/12 — decisão do usuário durante o lote:** "Mira o pé ou a mão". Contra o jogador, a pegada e a aproximação preferem as partes finas que cabem na boca (pé, mão, antebraço), sem afrouxar o encaixe. [PROVISÓRIO]

**Lote "Crocodilo morde mais e agarra" — PARCIAL em 15/12, parado numa decisão do usuário.**
- **Mudanças** (arquivo local igual ao Edit; cópias de segurança em `studio/versao_antes_morde_1512/` e `ServerStorage.Crocodilo_ANTES_Morde_1512`):
  - `IACrocodilo` (hash 631780679): `golpes_max` 8; pausa entre golpes `K.respira` de 0,15 a 0,40 s (antes 0,8 a 1,4 s); contra jogador, vira o corpo para o pé ou a mão antes de morder.
  - `EncaixeBoca` (hash 626261383): no personagem de jogador, acessórios (Handle de cabelo ou chapéu) e a `HumanoidRootPart` deixam de contar como corpo. Era isso que fazia o Handle de 2,2 de espessura virar "não cabe". Chave `M.SO_CORPO_JOGADOR`.
  - `PoderesTeste` (hash 543098296):
    - contra jogador, prefere pé, mão e antebraço (`JOGADOR_PEGA`);
    - o jogador preso fica os 3,5 s inteiros (regra da presa pequena; antes ele era classificado como porte médio e escapava aos 2,5 s);
    - o jogador preso fica com velocidade e pulo em zero, que voltam ao valor anterior quando é solto (`M.travarJogador`).
- **Testes** (servidor local com 2 jogadores, 0 erros):
  - **Mordidas seguidas:** uma mordida a cada 1,3–1,8 s (antes ~2,7 s); desistência em "já atacou 8 vezes". Num jogador parado na água, dois crocodilos alternando levaram a vida de 100 a 0 em cerca de 40 s.
  - **Agarrão:** 4 rodadas.
    - Numa rodada, prendeu o jogador 2 vezes pelo pé e segurou os 3,5 s inteiros.
    - Nas outras 3, só mordidas simples.
    - Causas registradas: o pé fica 1,3–1,6 stud abaixo da boca; na água o corpo fica parado ao morder (decisão de 03/12) e não desce; e a coxa e a canela do avatar (1,6–2,0) não cabem no vão máximo (1,06).
  - **Ainda não verificado:** a trava do andar durante a pegada (foi aplicada depois da rodada que teve capturas).
- **Vídeo parcial:** `review/final_1212/crocodilo_mordemais_parcial_v1.mp4` (33 s), com o item 1.
- **15/12 — decisões do usuário depois do parcial:**
  - Manter o dano como está.
  - Contra jogador na água, a pegada alcança o pé ou a mão até 2,5 studs no plano (antes 1,5). Continua só prendendo o que cabe na boca. Chave `JOGADOR_PEGA.alcance_agua`, [PROVISÓRIO].
  - Correção do meu diagnóstico: a altura não era o problema, porque na água a pegada já alcança até 5 studs na vertical. O que barrava era a distância no plano.
- **Lote ENTREGUE em 15/12, aguarda o usuário item por item.**
  - `PoderesTeste` final: hash 533847589. `IACrocodilo`: 631780679. `EncaixeBoca`: 626261383. O arquivo local e o Edit estão iguais.
  - **Teste final** (2 jogadores, 0 erros): mordidas a cada 1,4–2,0 s. Prendeu o jogador 2 vezes pela mão (espessura 1,03 e 1,04). Cada pegada segurou ~3,6 s. Durante a pegada, WalkSpeed 0 e JumpHeight 0; ao soltar, voltaram a 16 e 7,2. O deslocamento máximo de ~2 studs é a mão sendo puxada até a boca. Desistiu em "já atacou 8 vezes", e o outro crocodilo assumiu a vez.
  - **Taxa de captura:** varia. Na rodada final foram 2 capturas em 8 golpes; nas rodadas anteriores ao alcance novo, 2 capturas em 4 rodadas. Continua só prendendo o que cabe.
  - **Vídeo:** `review/final_1212/crocodilo_morde_agarra_v1.mp4` (40,5 s, 4 capítulos), montado com `review/dois_1512/montar_agarra.py`.
  - **Opinião do Codex sobre o vídeo (1/3):**
    - itens 1 a 3: "não dá para ver nos quadros" (câmera distante; ele pede conferir se a boca prende só a mão, a duração e a trava);
    - item 4: "parece bom".
  - **Consultas ao Codex:** nenhuma.
  - Place não salvo; sem commit.
- **15/12 — Lote "Crocodilo morde mais e agarra" APROVADO pelo usuário ("Aprovo todos"), os 4 itens.** Place não salvo; sem commit.
- **15/12 — Place salvo na nuvem a pedido do usuário: v214** (volta v207). As versões v208 a v214 eram salvamentos automáticos do Team Create desta sessão. O place inclui os lotes "mais agressivo" e "morde mais e agarra"; o "mais agressivo" e o "2 jogadores" ainda aguardam a aprovação do usuário.

**15/12/2026 — Lote "Jogador fere o crocodilo" (escolha do usuário; "Pode seguir" da lista em 15/12).** Decisões do usuário, todas [PROVISÓRIO]:
- Arma: espada de teste provisória, só no place do Crocodilo. Clique = golpe curto. O servidor valida a distância (~8 studs) e o intervalo (~0,8 s). As armas oficiais vão usar a mesma entrada de dano.
- Uns 15 golpes para matar: dano de teste 75; com a Escamas (−15%) dá ~64 de 950.
- Reação: revida quem bateu, na água e em terra. Abaixo de 25% de vida (antes 30%), foge para a água funda e se esconde no fundo.
- Acerto: encolhida rápida, som de dor e barra de vida pequena sobre ele, só durante a luta.
- Morte: usa a queda e a volta já aprovadas.
- **Lote ENTREGUE em 15/12, aguarda o usuário item por item.**
  - **Arquivos:** o local e o Edit estão iguais, conferido por hash.
    - `EspadaTeste_Servidor` (novo, ServerScriptService; hash 293649158): dá a espada no nascimento. O `Tool.Activated` chega ao servidor, que confere o intervalo (0,8 s) e o alcance (leque de raios de 8 studs a partir do peito, só contra o corpo dos crocodilos). O golpe entra por `CrocodiloMapa_Mods.<nome>.ReceberGolpe` com dano 75, Escamas e `agressor` = personagem.
    - `BarraVidaCrocodilo_Cliente` (novo, StarterPlayerScripts; hash 319299771): barra 6×0,55 stud, 4 studs acima da cabeça, sempre por cima (`AlwaysOnTop`), até 90 studs. Aparece no golpe e some 8 s depois do último.
    - `SonsCrocodilo_Cliente` (110764676): a cada acerto que não mata tocam "golpeado" e "dor" (condição `v > 0`), também na água e em movimento, onde o clipe de reação não toca. O golpe fatal não toca o som de dor: segue para a queda já aprovada.
    - `IACrocodilo` (487998097):
      - `vida_baixa` passou de 0,30 para 0,25;
      - na regra "um de cada vez", um crocodilo com IA desligada ou dormindo deixa de guardar a vez. Antes, um crocodilo parado no meio de um ataque mantinha `IAAlvo` e travava o outro em "espera a vez".
  - **Cópias de segurança:** `studio/versao_antes_espada_1512/` e `ServerStorage.Crocodilo_ANTES_Espada_1512`.
  - O `PACOTE_CrocodiloPrimordial` ainda **não** tem a espada, a barra nem o som novo. A espada é de teste e não deve ir para o jogo.
  - **Testes** (servidor local + 2 jogadores, 0 erros em 5 rodadas):
    - **Em terra:** 2 jogadores, 16 acertos de 64. O crocodilo revidou com 4 mordidas no jogador 1, fugiu com 19% de vida e caiu no 16º acerto, ainda fugindo. O corpo sumiu aos 20 s.
    - **Na água:** mordeu quem bateu, fugiu com 13% de vida e ficou no fundo ("recolhido", 33 s).
    - **Volta:** o T02_1, morto numa rodada, voltou com 950 de vida antes da rodada seguinte.
    - **Barra:** liga e desliga no cliente na hora certa. Na 1ª versão, sem ficar por cima, ela não aparecia na imagem.
  - **Limites:**
    - a reação em clipe ("encolhida") só toca em terra e parado, como já era; na água e andando ficam o recuo, o som e a barra;
    - com 2 jogadores ele morre em ~14 s;
    - a espada acerta qualquer crocodilo ao alcance, inclusive um vizinho.
  - **Nota de teste:** a IA dos crocodilos do mapa é desligada pelo atributo `IA` da **pasta** (raiz, `Fauna_CrocodiloPrimordial.<nome>`), e a do crocodilo de teste pelo de `workspace.Teste_Crocodilo`. O atributo no modelo não faz nada. Por isso testes anteriores tinham crocodilos "desligados" ainda ativos.
  - **Vídeo:** `review/final_1212/crocodilo_espada_v1.mp4` (66,7 s, 7 capítulos), montado com `review/dois_1512/montar_espada.py`.
  - **Opinião do Codex sobre o vídeo (1/3):**
    - "parece bom": itens 1 e 4;
    - "não dá para ver nos quadros": itens 2, 3, 5, 6 e 6b (escala pequena, sem áudio).
  - **Consultas ao Codex:** nenhuma.
  - Place não salvo; sem commit.
- **15/12 — Correção "voando inclinado ao morder"** (pedido do usuário: "quando fica inclinado assim, fica meio bugado voando") **APROVADA pelo usuário em 15/12 ("Ficou boa").**
  - **Causa:** na mordida e no Agarrão em terra, o corpo se ajusta para a boca alcançar a presa. Esse ajuste andava até 2,4 studs na horizontal, sem seguir o chão, e girava o corpo até 8° em torno do centro. Ao terminar, só a Emboscada voltava a apoiar as 4 patas.
  - **Medido antes:** na beira inclinada, as 4 patas ficaram 1,6–2,3 studs acima do chão por cerca de 8 s, com inclinação de −21,8°, enquanto ele repetia as mordidas.
  - **Mudança** (`PoderesTeste`, hash 533847589 → 778831746; local e Edit iguais):
    1. o ajuste horizontal em terra acompanha a altura do chão;
    2. o giro (até 8°) recoloca o corpo de modo que nenhuma pata fique enterrada; o outro par só se ergue;
    3. o fim de qualquer poder em terra, fora da água funda, apoia as 4 patas (`M.apoiado`).
  - **Cópias de segurança:** `studio/versao_antes_chao_1512/` e `ServerStorage.Crocodilo_ANTES_Chao_1512`.
  - **Medido depois** (2 jogadores, 0 erros): 476 amostras em terra, 109 delas atacando, sendo 3 acima de 1,3 stud (até 1,74), numa encosta de cerca de 30–33°.
  - **Limite que continua:** em encosta muito íngreme (28–35°), a pata de baixo ainda entra no chão em parte das amostras (104 de 476). Isso já acontecia antes, ao andar, e não foi mexido.
  - **Vídeo:** `review/final_1212/crocodilo_chao_mordida_v1.mp4` (antes de lado; depois visto de trás). Montado com `review/dois_1512/montar_chao.py`.
  - Place não salvo; sem commit.

**16/12/2026 — "Finalize o que puder do crocodilo neste place" (pedido do usuário, sem perguntas nem aprovação no meio).** Antes, o usuário escolheu o lote "Levar ao pacote do jogo", com a barra de vida indo junto ("Sim, vai junto") e só preparar e testar aqui ("Só preparar e testar aqui").
- **Pacote atualizado** (`ServerStorage.PACOTE_CrocodiloPrimordial`):
  - `SonsCrocodilo_Cliente` trocado pelo atual (hash 150607130 → 110764676, com o som de dor);
  - `BarraVidaCrocodilo_Cliente` adicionado (319299771);
  - nenhuma espada no pacote;
  - LEIA-ME do pacote e `studio/pacote_mapa/LEIA-ME.md` atualizados: 6 clientes, não instalar a `EspadaTeste_Servidor`, `opcoes.agressor` para revidar.
  - Os módulos (IA, poderes) vão pela pasta `Crocodilo_Piloto`, que já está atualizada.
  - Cópia de segurança: `ServerStorage.Crocodilo_ANTES_Pacote_1612`.
- **Teste da cópia limpa** (servidor local + 2 jogadores): ficaram desligados só durante o teste, e foram religados ao final, a montaria, o painel, a espada, os clientes do crocodilo de jogador e o `Teste_Crocodilo`. Resultados:
  - 0 erros no servidor;
  - no cliente, 1 aviso de um asset que não é do Crocodilo (`203785492`, "Asset type does not match");
  - 4 crocodilos vivos;
  - os golpes por `ReceberGolpe` com `agressor` fizeram a vida cair de 64 em 64 (886, 822, 758, 695, 631, 567);
  - a barra ligou na cabeça e sumiu depois;
  - o log do cliente registrou "golpeado" e "dor" em cada golpe.
- **Tentativa descartada:** amostrar de novo o chão sob as patas em encostas acima de 12° (para a pata não entrar no chão). Na mesma descida de encosta, 3 rodadas com e 3 sem a mudança:
  - com: 6 de 71 amostras com pata abaixo de 0,6 stud, a pior em −0,86;
  - sem: 6 de 64, a pior em −0,77.
  - Não houve ganho, então a mudança foi desfeita no local e no Edit (`PoderesTeste` voltou a 778831746). As entradas de pata maiores (até −2,8) aparecem na passagem terra/água, não na encosta.
- **Vídeo:** `review/final_1212/crocodilo_pacote_v2.mp4` (42,8 s, 2 capítulos), montado com `review/dois_1512/montar_pacote.py`.
- **Opinião do Codex (1/3):** "parece bom" nos 2 capítulos. Ele pede para conferir o apoio das patas na encosta; o som não dá para avaliar sem áudio.
- **O que não dá para fechar neste place sem o usuário:**
  - ouvir os sons calmos (item 6 do "Finalizar");
  - ícones Comer/Levar/Soltar (adiados pelo usuário);
  - brigas entre espécies (lote comum a todos os animais);
  - instalar no rpg_roblox (Studio do chat do Lobo);
  - salvar o place e fazer o commit.
- Place não salvo desde a v218; sem commit.

## 16/12/2026 — Lote "Peles e armaduras do Pântano" (place do Crocodilo, sem salvar)

**Pedido do usuário:** "Poderia fazer a armadura do crocodilo e do basilico, do pantano. Crie uma mecanica de pegar itens e matar o crocodilo e o basilico para conseguir suas peles, crie tudo e depois eu vejo." Sem perguntas no meio; a entrega é revisada item por item.

**Regras já decididas que foram seguidas** (Refúgio do Lobo, 15/12):
- a pele só vem de animal derrotado pelo jogador;
- 3 peças por armadura (capuz, peitoral, botas), feitas numa bancada;
- armadura e itens não mudam nada no combate.

O formato da receita é o mesmo de `ConfigKitLobo.RefugioPortal.armaduras`, para o chat do Lobo poder copiar.

**O que foi feito** (todos [PROVISÓRIOS]), em `studio/peles/`:
- `PelesArmaduras_Config` em `ReplicatedStorage.PelesArmaduras`.
- `PelesArmaduras_Servidor` em `ServerScriptService`.
- `PelesArmaduras_Cliente` em `StarterPlayerScripts`.
- **Pele ao derrotar:**
  - vale para o crocodilo do mapa (escuta o `ReceberGolpe` oficial e o atributo `Incapacitado`) e para o Basilisco de teste;
  - leva a pele quem bateu nos últimos 10 s; morte sem golpe de jogador não dá pele;
  - 2 peles por animal; rolo de pele no chão com brilho leve, que some em 3 min.
- **Pegar:** segurar E por 0,5 s. O servidor confere a distância (10) e o dono. Só o dono pega nos primeiros 60 s; depois, qualquer jogador.
- **Bancada** de tábuas em (−246, −282), perto do lago T01:
  - um lado da mesa para cada armadura, marcado por um rolo da cor do animal;
  - segurar E (0,9 s) faz a primeira peça que falta e que dá para pagar;
  - os rolos vão para a mesa, sobem para uma luz e a peça cresce girando;
  - o material só é gasto quando a peça se forma, com nova conferência antes;
  - sem material, aparece "Capuz: faltam N Pele de …".
- **Receitas:** capuz 1, botas 2, peitoral 3 peles. São 3 animais por armadura.
- **Vestir:** as peças aparecem no personagem (capuz na cabeça, peitoral no tronco, botas nos pés), feitas de partes.
  - Uma peça por parte do corpo: a última feita.
  - Ao completar uma armadura, o jogador veste o conjunto.
  - Com a armadura completa, o lado dela na bancada veste o conjunto (troca).
  - Chapéu e cabelo do avatar ficam invisíveis sob o capuz.
  - A armadura volta ao renascer.
- **Visual:**
  - Crocodilo: verde-escuro com escamas douradas e focinho no capuz.
  - Basilisco: verde com crista roxa em lâmina e arcadas sobre os olhos.
- **Basilisco_Teste:** o Basilisco ainda não tem modelo nem IA, então este é um boneco de partes perto do lago, em (−232, −330):
  - lagarto baixo, cauda longa e crista;
  - vida 600;
  - revida quem bateu com mordida de 8, vira para o agressor e tomba ao cair;
  - volta 60 s depois.
- **Interface:** aviso curto no alto e um contador pequeno no canto (peles e "Armadura de X: n/3"), visível só quando há algo.
- **Espada de teste e barra de vida:** também atingem e mostram alvos de teste (etiquetas `AlvoEspadaTeste` e `BarraVidaAlvo`, vida máxima `VidaMax`).
- **Teste do servidor:** `ServerStorage.PelesArmaduras_Teste:Invoke("dar", nome, item, n)` / `("dados", nome)`.
- **Dados:** só em memória (place de testes). A gravação fica para quando entrar no Refúgio do jogo.

**Problemas achados e corrigidos no teste:**
- O Roblox escolhe o aviso E também pela direção da câmera, e o lado errado da bancada ganhava. Agora o cliente deixa ativo só o lado da mesa mais perto do jogador; o servidor continua conferindo.
- Dois capuzes ficavam vestidos ao mesmo tempo. Agora cada parte do corpo tem uma peça só.
- Ao completar uma armadura, sobrava uma peça da outra. Agora ao completar o jogador veste o conjunto inteiro.
- O chapéu e o cabelo cobriam o capuz.
- A concordância de "Botas … prontas" estava errada.

**Testes** (servidor local + 2 jogadores reais):

| Teste | Resultado |
|---|---|
| Crocodilo, golpes pela entrada oficial | vida 886 → 0, pele do Player1 |
| Crocodilo pela espada real | vida caiu de 64 em 64 até 0, pele caiu |
| Player2 tenta pegar antes de 60 s | "Esta pele é de Player1 por enquanto", a pele fica |
| Player1 pega | +2, contador certo |
| Player2 pega depois de 101 s | +2 |
| Crocodilo morto sem jogador | nenhuma pele |
| Basilisco pela espada real | 8 golpes, revidou (vida do jogador caiu), pele do Player1 |
| Bancada sem material | "Capuz: faltam 1 Pele de Crocodilo" |
| Bancada, 6 + 6 peles | 6 peças, peles 0/0, gasto certo |
| Troca de conjunto | certa |
| Renascer | armadura continua |
| Velocidade ao andar | 16 → 16 |
| Erros | 0 no servidor; nos clientes, só o aviso antigo `203785492`, que não é do Crocodilo |

- **Vídeo:** `review/final_1212/crocodilo_peles_armaduras_v1.mp4` (144 s, 5 capítulos), montado com `review/peles_1612/montar_peles.py`.
- **Cópias de segurança:**
  - `ServerStorage.Crocodilo_ANTES_Peles_1612`, com a espada e a barra antigas;
  - `studio/versao_antes_peles_1612/`.
- **Hashes:** servidor 371661698, cliente 870918229, Config 963009044, espada 917086843, barra 904337935.

**Limites e pendências:**
- Peças e Basilisco feitos de partes, não de malhas.
- Um acessório de costas do avatar ainda atravessa o peitoral.
- Dados sem gravação.
- O pacote do mapa não leva esse sistema; ele é só deste place.
- No vídeo, o crocodilo do capítulo 1 estava com a IA desligada e foi posto na margem seca para o golpe ficar visível. Na água, à deriva, a espada errou golpes.
- Place não salvo; sem commit.


## 16/12/2026 — Correção r2 de "Peles e armaduras do Pântano" (place do Crocodilo, sem salvar)
Pedido do usuário: "a pele deve aparecer quando o crocodilo sumir"; seguir o sistema de craftar armaduras do Lobo Ancestral e do Urso,
"porem [...] estetica mais dark e que combine mais com o pantano, nao precisa ser necessariamente naquele formato".
- **Pele no sumiço do corpo.** O crédito (golpe de jogador nos 10 s antes da queda) é decidido na queda; a pele só aparece quando o
  corpo some: crocodilo selvagem = quando ganha `Morto` (corpo 20 s + 3 s sumindo; pele no último lugar do corpo antes de ir ao refúgio);
  Basilisco_Teste = quando termina de sumir (8 s). Crocodilo que não é selvagem (ex.: IA desligada vira "do jogador") volta ao refúgio sem pele.
- **Bancada no sentido do Lobo.** Um aviso "Colocar <pele>"; cada segurar E coloca UMA pele que voa até o manequim de madeira da mesa
  (escala 0,6) e a peça aparece em camadas E1..En; com a última ela se forma (luz, faíscas e névoa na cor do conjunto), o material é gasto
  só nessa hora (conferido de novo) e a peça vai para o **expositor**: 2 manequins em tamanho real (Crocodilo, Basilisco) a 10 studs da
  bancada; cada jogador vê as SUAS peças neles (montadas no cliente); "Vestir/Tirar" veste o conjunto inteiro (como o Lobo), o manequim
  fica só com a sombra. Sair de perto ou parar 60 s cancela sem gastar nada. Uma bancada no mundo: um jogador por vez ("Em uso por X").
- **Armaduras escuras do Pântano.** Malhas em `BLENDER/Equipamentos/Armaduras_Pantano/` (bmesh, mesmo referencial R15 e nomes
  `<cj>_<peca>_E<n>_<camada>[_E|_D]` do Lobo): couro quase preto, osteodermos/escamas, ossos e dentes, ferro enferrujado, musgo pendurado,
  brilho verde-água (Crocodilo, capuz = crânio e maxila do próprio Crocodilo Primordial) e veneno amarelo com crista roxa (Basilisco).
  GLB em `export/r1/` (68 objetos, maior 4.740 tris). **NÃO subidas** (upload precisa de autorização). Até lá o jogo usa uma versão
  PROVISÓRIA de partes com as mesmas camadas e cores (`construirMolde`); quando a pasta `ReplicatedStorage.PelesArmaduras.Armaduras` tiver as malhas,
  o servidor usa as malhas sem mudar código.
- Vestir como o Lobo: cada parte soldada ao osso R15 (Head/UpperTorso/LowerTorso/braços/canelas) medido num boneco padrão; chapéu e cabelo somem sob o capuz.
- Testes (servidor local + 2 jogadores): crocodilo pele 22,4–23,3 s, junto com `Morto`, no mesmo lugar (distância 0,0); Basilisco 8,6–8,9 s
  com o corpo 100% invisível; bancada capuz 1/botas 2/peitoral 3 peles, camadas 1-2 de 5 visíveis depois da 1ª pele das botas; sair no meio
  cancela sem gastar; Player2 não vê as peças do Player1 no expositor; vestir = 215 partes soldadas nos ossos certos; troca para Basilisco;
  renascer mantém a armadura; WalkSpeed 16 → 16; 0 erros no servidor. Corrigido nos testes: aviso do expositor disputava com o da bancada
  (expositores de 6,5 para 10 studs); "Em uso por" para os outros jogadores; texto "Formando a peça..."; laço que repetia a queda do croc depois de sumir.
- Vídeo `review/final_1212/crocodilo_peles_armaduras_r2.mp4` (157 s, 6 capítulos). Opinião do Codex (1/3): itens 2, 4, 5, 6 "parece bom";
  1 e 3 "não dá para ver nos quadros" (pele pequena na água; avisos encobrem o manequim).
- Retorno: cópias v1 em `studio/versao_antes_peles_1612/` e `ServerStorage.Crocodilo_ANTES_Peles_1612` (`*_v1`, desativadas).

## 16/12/2026 — Máscara no capuz (r3)
Pedido do usuário: "tente cubrir a cara, de uma maneira que nao estrague a armadura e eleve-a de beleza". Nova última camada do capuz (E5),
fechando o rosto: Crocodilo = placa de couro duro com crista do nariz, osteodermos nas bochechas, sobrancelhas de escama, dentes fechando
a boca e presas nos cantos; Basilisco = escamas sobrepostas como pele de serpente, cristas roxas nas sobrancelhas e duas presas de veneno.
Olhos em fenda que brilham na cor do conjunto (os olhos antigos do Basilisco na testa saíram para não ficar com 4). Blender:
`blend/armaduras_pantano_r3.blend`, `export/r3/` (76 objetos; capuz croc 8.394 e basilisco 6.442 tris; NÃO subido). Jogo (versão de partes):
+28 partes no croc, +24 no basilisco, conferido no expositor do teste com 2 jogadores, 0 erros. Cópia anterior: `ServerStorage.Crocodilo_ANTES_Peles_1612.PelesArmaduras_Servidor_r2`. Place NÃO salvo.

## 16/12/2026 — Malhas do Blender no jogo (armaduras do Pântano)
Usuário reprovou a máscara na versão de blocos: "no blender ficou bom, mas no roblox ficou outra textura, mudou muita coisa".
Autorizou ("Sim") enviar as 2 malhas e liberou a pasta `Armaduras_Pantano/export` nas permissões do Studio.
- **Assets (conta do usuário, Model, Approved):** Armadura_Crocodilo_r3 = 134045886984141, Armadura_Basilisco_r3 = 88734288060613.
  Revisão 2 de cada um (mesmo id) = `export/r3b`, com as normais corrigidas. Prova: `export/r3/upload_r3.json`.
- **Normais:** o Blender desenha os dois lados da face e o Roblox só um. 1.375 faces viradas (cristas do Basilisco, parte das
  máscaras, uma bota) apareciam escuras/vazadas no jogo. Agora `novo_obj` recalcula as normais para fora (menos a cabeça importada
  do crocodilo); conferido com `scripts/checar_normais.py` (sobram só as 301 da cabeça, de propósito).
- **Montagem:** `scripts/montar_no_studio.luau` monta `ReplicatedStorage.PelesArmaduras.Armaduras` (6 modelos, 76 malhas, Origem nos pés).
  Usa a cor do Blender convertida de linear para sRGB, com materiais lisos (SmoothPlastic, ferro Metal, brilho Neon) e sem as texturas
  de pedra/grama do Roblox. O crânio do crocodilo fica com a textura. **Brilho mais baixo** (croc 45,150,115; basilisco 150,170,40):
  o place tem Bloom (Intensity 1, Size 24) e o Neon na cor cheia virava névoa azul sobre a máscara.
  O servidor usa as malhas sem mudar código; os blocos só voltam se a pasta faltar.
- Teste local com 2 jogadores e 0 erros: vestir (38 malhas por conjunto), volta completa, bancada (capuz 5 camadas, botas, peitoral 7 camadas,
  "Todas as peças prontas") e Vestir no expositor. Atalho de teste novo, só pelo ServerStorage: `("vestirTeste", nome, arm)`.
- Vídeo `review/final_1212/crocodilo_armaduras_malhas_r3.mp4` (85 s, 5 capítulos); comparativo `review/peles_r2/comparativo_blender_jogo.jpg`.
  Opinião do Codex: os 5 itens "parece bom". Os capítulos 4 e 5 foram gravados com a revisão 1 (antes das normais), os demais com a 2.
- Edit: malhas novas em RS; a revisão 1 ficou em `ServerStorage.Armaduras_r3_rev1` (para voltar). Place NÃO salvo; sem commit.

## 16/12/2026 — Cabeça do capuz do Crocodilo endireitada e apoiada
Usuário: "a cabeça do crocodilo esta torta, fora que parece que esta flutuando, por nao ter apoio atras da cabeça e ter cortado".
- **Torta:** o crânio estava 0,14 deslocado para um lado, porque o modelo do Crocodilo não é centrado em x=0. A inclinação e o giro eram ~0.
  Agora `cabeca_croc` centraliza o crânio pela largura medida, e os olhos acesos seguem o mesmo deslocamento.
- **Flutuando/cortado:** entrou `_E2_nuca`, um pescoço de couro (tubo elíptico pela curva `curva_pescoco`) que sai do corte do crânio
  e desce pelas costas do capuz. Junto vai `_E2_escamas2`, com 8 fileiras de osteodermos. As fileiras antigas da nuca saíram.
- Blender `blend/armaduras_pantano_r4.blend`, `export/r4`; antes/depois em `review/cabcroc_antes_depois.jpg`. Normais conferidas
  (só a cabeça importada, de propósito). Asset do Crocodilo **revisão 3** (mesmo id 134045886984141, Approved). Montagem: `nuca` = cor pescoco
  (77,74,52) e `escamas2` = escama. A cópia anterior do Edit ficou em `ServerStorage.Armaduras_r3_rev2`.
- Teste com 2 jogadores e 0 erros: frente, lado, costas, de cima e volta completa. Vídeo `review/final_1212/crocodilo_cabeca_capuz_r4.mp4` (38 s).
  Opinião do Codex (2/3): itens 1 e 3 "parece bom"; no 2, os quadros eram pequenos demais. Place NÃO salvo; sem commit.

## 17/12/2026 — Cabeça do capuz do Crocodilo acima da touca
Usuário: "arrume a cabeça do crocodilo, para nao colidir com a touca, deixe mais acima".
- O crânio entrava até 0,40 na touca (68 pontos; `scripts/medir_colisao_touca.py`). Subiu 0,45 (`q0` z 5,78 → 6,23) e agora tem 0 pontos dentro.
  O pescoço de couro subiu junto (curva de 6,07 a 4,5) e continua apoiando por trás. Os dentes não cobrem mais a máscara.
- Blender `blend/armaduras_pantano_r5.blend`, `export/r5`; antes/depois em `review/cabcroc_r4_r5.jpg`. Asset do Crocodilo **revisão 4**
  (mesmo id, Approved). No Edit, a cabeça foi de 5,51 para 5,96 acima dos pés; a versão anterior ficou em `ServerStorage.Armaduras_anterior`.
- Teste com 2 jogadores e 0 erros: frente, lado, costas e de cima (`review/peles_r2/cabeca_croc_jogo_r5.jpg`). Place NÃO salvo; sem commit.
- O Studio fechou sozinho durante o envio (as duas janelas); ao reabrir, o Edit do Crocodilo voltou inteiro (Team Create).
  Depois de reabrir, o HttpService do Assistant passou a recusar 127.0.0.1, então o script de montagem foi colado direto.

## 17/12/2026 — Cabeça do capuz na cor da armadura
Usuário: "O que esta me incomodando é a cabeça estar de uma cor diferente da armadura".
- O crânio usava a textura do Crocodilo, marrom-dourada (média sRGB 52,44,28), enquanto a armadura é verde-oliva escura.
  `scripts/tingir_cabeca_croc.py` refaz a textura com um gradiente pelo brilho, nas cores do TEMA: sombra (20,23,18), escama (60,66,50),
  escama2 (93,89,63) e osso (196,188,158) nos dentes, com 12% do original. Resultado em `tex/CR_Croc_cor_armadura.png` (média 49,50,37).
  `cabeca_croc` troca a imagem de cor por essa ao montar.
- Blender `blend/armaduras_pantano_r6.blend`, `export/r6`; antes/depois em `review/cabcroc_r5_r6.jpg`. Asset do Crocodilo **revisão 5** (Approved).
  No Edit, o ColorMap passou a 118894193101633; a anterior ficou em `ServerStorage.Armaduras_anterior`.
- Teste com 2 jogadores e 0 erros (`review/peles_r2/cabeca_croc_jogo_r6.jpg`). Place NÃO salvo; sem commit.

## 17/12/2026 — Sem vão de costas entre a touca e a cabeça do crocodilo
Usuário: "de costas fica um buraco entre a cabeça e a cabeça do crocodilo".
- Com a cabeça 0,45 mais alta, o pescoço de couro ficou como um arco, com ar por baixo (`review/costas_r6.jpg`). Agora `pescoco_croc(..., touca=)`
  desce a metade de baixo do tubo, com um raio para baixo, até 0,05 dentro da touca. O vão fechou (`review/costas_r6_r7.jpg`).
- A cor do pescoço no jogo passou a ser a das escamas, C(62,66,50), igual à cabeça tingida; só muda o `montar_no_studio.luau`.
- Blender `blend/armaduras_pantano_r7.blend`, `export/r7`. Asset do Crocodilo **revisão 6** (Approved), montado no Edit; a anterior está em `ServerStorage.Armaduras_anterior`.
- Teste com 2 jogadores e 0 erros, de costas e de trás em diagonal (`review/peles_r2/costas_jogo_r7.jpg`). Place NÃO salvo; sem commit.
- **17/12/2026: APROVADO pelo usuário ("Ficou boa").** Vale para o capuz do Crocodilo como está agora: cabeça centrada, mais alta, tingida e sem vão (asset rev 6). Place ainda NÃO salvo; sem commit.

## 17/12/2026 — Armadura do Basilisco sem peças atravessando umas nas outras
Usuário: "tem algumas coisas que estao entrando em colisao, e fica feio, parece que ta em cima um do outro porem sai de dentro. Portanto arrume as colisoes e deixe tudo alinhado, junto ao codex".
- Mudei só o ramo do Basilisco em `construir_armaduras_pantano.py`. O Crocodilo aprovado ficou idêntico: a impressão de vértices dos 40 objetos é igual (`review/hash_croc_r7.txt` x r8, `scripts/hash_conjunto.py`).
- **Peito:** as escamas viraram telhas. Passo 0,44 para largura 0,4; a fileira de cima fica mais para fora, e a borda de baixo de cada escama inclina para fora. Nas costas há um canal fino para a crista.
  A corrente da frente passa por fora das escamas; a de trás saiu, porque cruzava a crista dorsal.
- **Capuz:** a casca de escamas virou um superelipsoide (p=3) que envolve a caixa de couro. O manto e as franjas saíram, porque atravessavam as ombreiras.
  O couro termina em cima da gola, a máscara e as presas ficam acima dela, e a presa pendurada fica na frente da gola. O musgo fica só por fora.
- **Gola:** mais larga, para o capuz assentar. **Botas:** os canos param no meio (antes se cruzavam), as escamas são 2x2 entre as tiras, as tiras não se tocam e o musgo fica fora da frente.
- **Medição** (`scripts/medir_cruzamentos.py`, triângulos que se atravessam com o conjunto vestido): de 4078 para 1522 visíveis.
  O que sobra é cinto, tiras e gola abraçando o corpo, mais bases de espinhos encravadas de propósito.
- Blender `blend/armaduras_pantano_r8.blend`, `export/r8`. Asset do Basilisco **revisão 3** (Approved), montado no Edit; a anterior está em `ServerStorage.Armaduras_anterior`.
- Teste com 2 jogadores e 0 erros. Vídeo `review/final_1212/basilisco_colisoes_r8.mp4` (51 s, 4 capítulos).
- Codex: plano (1/5) concordou em parte; conferência (2/5) em parte, alertando sobre as remoções; vídeo (1/3): itens 1–3 "parece bom", 4 (andando) "não dá para ver nos quadros". Place NÃO salvo; sem commit.

### 17/12 — Espinhos presos na armadura do Basilisco (r9, asset rev 4)
Usuário: "os espinhos estao soltos, preciso que fiquem em assincronidade com a armadura" (entendido como: presos, acompanhando a armadura).
- Causa: a base dos espinhos/lâminas/presas ficava encostada ou afastada da peça (de 1 a 18 cm no modelo); várias peças foram reposicionadas no lote das colisões e os espinhos não acompanharam. No jogo cada espinho já ia soldado no mesmo osso da sua peça (o servidor solda por nome: capuz→Head, ombreiras _E/_D→braço, tronco→UpperTorso/LowerTorso, botas→perna), então o problema era só a malha.
- Correção (só Basilisco; `scripts/pontas_assentar.py`, chamado no fim do `construir_armaduras_pantano.py`): cada canto solto da base cresce na própria aresta até passar 2,5 cm para dentro da peça (raiz escondida). A parte visível não muda de tamanho nem de ângulo. Ajustes à mão: presas laterais do pingente nascem dentro do disco de ferro (estavam fora dele) e o disco ficou mais grosso (0,05→0,13); cristas e presas da máscara com base dentro da máscara; crista da frente do capuz afundada na casca.
- Medida (`scripts/medir_espinhos.py`, aresta da ponta até a base atravessa a peça): 36 espinhos com canto solto → 0 (1 canto encosta exato na casca). Cruzamentos visíveis entre peças iguais (1175 → 1175, `medir_cruzamentos.py` corrigido para nomes com _E/_D). Crocodilo com impressão digital igual.
- Asset Basilisco rev 4 (operação 545de202…), Approved; montado no Edit; teste com 2 jogadores, 0 erros, 38 peças no jogador. Vídeo `review/final_1212/basilisco_espinhos_r9.mp4` (83 s, 6 capítulos). Place NÃO salvo; sem commit; aguarda usuário item por item.
- O Crocodilo tem folgas parecidas (presas das botas, ombreiras, dentes da máscara); não mexido por estar aprovado.
- Revisão automática do Codex: a medida aceitava outro espinho como apoio. Com a régua estrita (só peças de armadura apoiam; `review/espinhos_bas_r9_estrito.txt`), a r9 tem **2 lâminas da crista do alto do capuz (#1 e #2) com canto a ~8 cm da casca**, apoiadas só nas lâminas vizinhas. Corrigir exige nova malha + envio + Studio: aguarda decisão do usuário. `pontas_assentar.py` já usa a régua estrita para a próxima versão.

### 17/12 — Decisão do usuário: armaduras do Pântano no estilo medieval, simples e agressivo
- Muda só Crocodilo e Basilisco (Lobo e Urso ficam como estão, aprovadas no chat do Lobo).
- Medieval = placas de metal escuro sobrepostas, ombreiras em lâmina, elmo fechado com viseira; couro só nas juntas.
- Criatura só no elmo (mandíbula do Crocodilo / crista do Basilisco) e num emblema no peito, como Lobo/Urso.
- Ofensivo = poucas pontas grandes (ombreiras, joelheiras, elmo), viseira com presas e olhos acesos; sem musgo, franjas, correntes e penduricalhos.
- "Pode seguir" dado em 17/12 (lista do lote aprovada).

### 17/12 — Lote "Pântano medieval" APROVADO pelo usuário (todos os 4 itens; r10; Crocodilo rev 7, Basilisco rev 5)
- Script novo `BLENDER/Equipamentos/Armaduras_Pantano/scripts/construir_pantano_medieval.py` (o antigo `construir_armaduras_pantano.py` fica como r9). Saída `blend/armaduras_pantano_r10.blend`, `export/r10/`.
- Elmo fechado de ferro + viseira (Crocodilo: focinho largo com narinas, 6 presas, 2 chifres de osso; Basilisco: bico, crista alta roxa + 2 lâminas, 2 presas), olhos acesos; peitoral = couro + placa de peito/costas + faldas + friso + emblema da criatura + 1 ponta grande por ombreira + pontas nas costas; botas = couro + caneleira + biqueira + joelheira com ponta. Sem musgo, franjas, correntes, caveira, escamas redondas, cabeça do crocodilo (substitui o capuz aprovado em 17/12, por decisão do usuário).
- Medidas: pontas soltas 0/0 (regra estrita); cruzamentos visíveis 64 (Croc) / 68 (Basilisco), contra 1175 no r9; restam friso/emblema montados na placa, borda da joelheira e ombreira no canto do tronco. Normais 0. Tris: Croc 8,5k, Basilisco 8,7k.
- Studio (Edit, place do Crocodilo): `ReplicatedStorage.PelesArmaduras.Armaduras` remontado (croc capuz 4, peitoral 14, botas 8; basilisco 5/14/8); o r9 está em `ServerStorage.Armaduras_anterior`. Place NÃO salvo (último v237).
- Teste com 2 jogadores: Player1 vestido de Crocodilo (26 peças), Player2 de Basilisco (27), voltas e caminhada. Vídeo `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/final_1212/pantano_medieval_r10.mp4` (117 s, 4 capítulos).
- Place do Crocodilo SALVO na v240 por pedido do usuário ("Salvar e commit", 17/12); volta = v237 (antes deste lote e dos ajustes do Basilisco r8/r9).

### 17/12 — Decisões do usuário: skins do Crocodilo (lote "Skins do Crocodilo", aguarda o "pode seguir")
- Obter: loja com compra SIMULADA (sem produto Robux real; produto de verdade só depois, com autorização). Oficial: "aparência criatura 459 Robux", só visual, sem vantagem.
- Primeiro lote: 3 skins + a base. Visual: cores e padrões naturais (mesmo corpo e rig, só textura nova).
- Só no crocodilo do jogador; os selvagens continuam com a aparência normal; todos os jogadores veem a skin.
- M0: o corpo é 1 MeshPart com SurfaceAppearance (ColorMap 105336153671809, NormalMap 72876447592217); o place não tem DataStore.
- 17/12 "pode seguir" do usuário. Feito até agora (sem salvar o place):
  - Texturas: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/skins/` (`scripts/gerar_skins.py` recolore `tex/CR_Croc_cor_1024.png` = ColorMap do jogo; boca e dentes mantêm a cor original; prévia `review/skins_blender.jpg`).
  - Studio (Edit): `ReplicatedStorage.SkinsCrocodilo` (Config, Pedido, Abrir), `ServerStorage.SkinsCrocodilo_Aparencias` (só `base` por enquanto), `ServerScriptService.SkinsCrocodilo_Servidor`, `StarterPlayerScripts.SkinsCrocodilo_Cliente`; fontes em `.../studio/skins/`. Banca em (-252, -294), ao lado da bancada de armaduras.
  - Play (1 jogador): longe da banca → recusado; ação falsa/skin inexistente → recusado; usar sem ter → recusado; compra de teste libera; comprar de novo → recusado; crocodilo do jogador reconhecido (DonoUserId), 4 selvagens ficam na base.
  - PARADO: o envio das 3 texturas foi recusado pelo Studio (pasta `skins/tex` fora das pastas liberadas para upload em Assistant Settings → MCP Permissions).
- 17/12 (continuação, usuário liberou a pasta): texturas enviadas — albino 110779897978220, pantano_escuro 95377215715534, bronze_rio 95726366494463 (moldes em `ServerStorage.SkinsCrocodilo_Aparencias`, mesmo relevo/rugosidade da base).
  - Correções no meio: (a) teste local usa ids negativos → selvagem passa a ser só `DonoUserId == 0`/vazio; (b) painel ancorado embaixo, no máximo 70% da altura (no celular o X ficava sob a barra do Roblox e o crocodilo sumia atrás do painel).
  - Teste 2 jogadores (servidor local): Player1 comprou (teste) e usou as 3 + base pelos botões; Player2 viu cada troca (ColorMap replicado); Player2 perto da banca: "usar" sem ter → recusado, ação falsa → recusada; 4 selvagens ficaram na base; X fecha o painel.
  - Ferramenta de teste: o clique do MCP no emulador chega 59 px à esquerda (compensado no teste; não é problema do jogo).
  - NÃO testado: skin após Refúgio/Chamar (o crocodilo de teste não cai sem golpes e o Chamar espera 60 s); pelo código o Chamar reaproveita o mesmo modelo (`PivotTo`/`reviver`), então a skin fica.
  - Vídeo `review/final_1212/skins_crocodilo_r1.mp4` (77 s; capítulos 0 Blender, 11,3 Banca, 61,7 Fechar). ENTREGUE, aguarda o usuário. Place não salvo.

### 18/12 — Decisões do usuário: skin lendária do Crocodilo (usuário: "Pode seguir")
- Sobre o lote das 3 skins o usuário disse "Gostei" e pediu uma lendária com aura do elemento (Água), como a do Lobo.
- Brilho: permitido SÓ na skin lendária (linhas azuis entre as escamas). Os poderes continuam com água natural, sem brilho (decisão de 20/11 mantida).
- Aura: correntes de água girando soltas em volta do corpo, gotas e névoa baixa. Sempre ligada: suave parado/andando, forte ao correr e nos poderes; apaga submerso, para não entregar a emboscada.
- Nomes oficiais: base = Verde Pantanal; Bronze do Rio = Marrom Aluvial; Pântano Escuro = Negro de Rio; Albino fica como extra. As cores não mudam.
- M0: a lendária do Lobo é textura com linhas que brilham (`Lobo_Ancestral_Ref/skins/r3`, módulo Pelagens); as rajadas de vento vêm do kit de poderes dele.
- **18/12 — Lote "Skin lendária do Crocodilo" APROVADO pelo usuário ("Aprovo todos", 18/12, dito depois de ver os dois vídeos). Place salvo na v254.**
  - Textura: `skins/scripts/gerar_lendaria.py` (cor 81767592086788, brilho 122163327585552; moderação "Approved"). Nome "Senhor das Águas" [PROVISÓRIO], preço de teste 459.
  - Aura: `studio/skins/AuraCrocodilo_Cliente.client.luau` (StarterPlayerScripts). Só visual e local. Suave 0,6; forte 1,0 ao correr (em terra de 4 a 8,5 studs/s; na água de 8,3 a 10,2) e nos poderes; na Submersão sem reforço; 0 submerso, caído ou no Refúgio. Celular 6 fitas (80 studs), PC 9 (130 studs). Para o próprio cavaleiro, mais fraca e só dos lados.
  - Banca: 5 cartões, nomes oficiais. Aquecimento das texturas perto da banca (amostras dentro do balcão): sem ele o corpo ficava branco ~0,8 s na 1ª troca.
  - Teste local com 2 jogadores (emulador de celular): os dois veem a troca; P2 sem posse foi recusado; 4 selvagens ficaram na base; andando 2,8 = suave, correndo 8,8 e cauda = forte; submerso = 0 fitas e brilho 0; caído (atributo simulado) = 0. Custo do script: ~0,07 ms/quadro com 1, 0,28–0,41 ms com 5 lendários; 60 fps com e sem (limite do emulador no PC, não é celular real).
  - Não testado: celular real, noite, skin depois de Refúgio/Chamar.
  - Vídeo: `review/final_1212/skin_lendaria_crocodilo_r1.mp4` (91 s, 5 capítulos; `review/skins_1812/montar_lendaria.py`). Voltar: `ServerStorage.SkinsCrocodilo_antes_1812` e apagar AuraCrocodilo_Cliente; cópia em `studio/versao_antes_lendaria_1812`.
  - **ACHADO FORA DO LOTE (18/12, Studio 0.751): Montar a distância falha.** "MONTAR cancelado: Player1 nao chegou ao ponto de subida", com 1 e com 2 jogadores. O `PlayerModule` não existe mais em PlayerScripts nesta sessão; a aproximação usa `Humanoid:Move` e não consegue desligar os controles, então o jogador anda só ~0,2 stud. `Humanoid:MoveTo` andou normal (11,2 studs). Parado no ponto exato, monta. Causa provável, não confirmada. Nada corrigido.

### 18/12 — Decisões do usuário: poderes com efeito especial SÓ na skin lendária (usuário: "Pode seguir")
- Pedido: "E o efeito dos poderes, somente na skin lendaria". Só visual: dano, alcance, tempo e energia iguais. Nas outras skins e nos selvagens continua a água natural, sem brilho (20/11).
- Visual: mesma onda e respingos em azul vivo, com espuma e gotas acesas e correntes de água como as da aura.
- Ataques: Cauda de Maré, Emboscada e Mordida de Agarrão. Mordidas e golpes comuns não mudam.
- Em terra, a onda de lama da Cauda vira água azul, do mesmo tamanho e dano.
- Submersão: mergulho discreto; anel de água azul só ao emergir.
- **18/12 — Lote "Poderes da skin lendária" APROVADO pelo usuário ("Aprovo todos", 18/12). Place salvo na v254.**
  - Código: `studio/CrocodiloFX_Cliente.luau` (cor, gotas e correntes só com `Skin = "lendario"`, lida na hora de cada efeito) e `studio/PoderesTeste.luau` (aviso visual `agarrao_pega` quando a mordida do Agarrão acerta; nenhuma regra mudou). Luz curta só no PC; celular com menos gotas e correntes [PROVISÓRIO].
  - Ajuste durante o lote: a crista em Neon parecia tubo de luz; virou espuma translúcida e o brilho vem das gotas. O anel de emergir não aparece na Emboscada.
  - Teste com 2 jogadores (emulador de celular), mesma cena com as duas peles: Cauda na água 20 + 12; em terra 20 + 8; Emboscada 40; Agarrão 24 e prendeu: danos iguais. Voltar à pele comum devolve a onda de lama. Sem sobras de peças e sem erro novo. 60 qps com as duas peles nas rodadas 1 e 2; nas 3 e 4 o Studio caiu (42 na lendária, 15 na comum), sem ligação com a skin.
  - Não testado: celular real; Emboscada caindo em terra com a lendária; Agarrão em terra com a lendária.
  - Vídeo: `review/final_1212/poderes_lendaria_crocodilo_r1.mp4` (56 s; `review/skins_1812/montar_poderes.py`). Voltar: `studio/versao_antes_poderes_lend_1812/` ou `ServerStorage.Crocodilo_ANTES_PoderesLend_1812`.
  - O pacote do jogo (`PACOTE_CrocodiloPrimordial`) recebeu o `CrocodiloFX_Cliente` novo em 18/12, depois da aprovação (salvo na v254; volta em `ServerStorage.Crocodilo_ANTES_PoderesLend_1812`). Banca, skins e aura NÃO estão no pacote: lá os efeitos ficam naturais até elas irem junto.
- **18/12 — Place do Crocodilo SALVO na v254 ("Salvar e commit"); volta = v240.** As versões 241–253 são salvamentos automáticos do Studio durante as edições destes lotes (nada publicado).

### 18/12 — Conserto "Montar a distância" (usuário: "Pode consertar") APROVADO pelo usuário ("Aprovo", 18/12); place salvo na v258 (volta v254)
- Causa: no Studio 0.751 o `PlayerModule` não fica mais em `PlayerScripts` (está em `StarterPlayer`); `GetControls()` não era achado e o controle padrão zerava o `Humanoid:Move` a cada quadro. Medido em 1,2 s: Move no Heartbeat 0 studs; em `BindToRenderStep` depois do controle, 19.
- Mudança (só `studio/MontariaCrocodilo_Cliente.luau`, 78.130 bytes, igual ao Studio): a ordem de andar vai em `BindToRenderStep("CrocAproximar", Character + 1)`; freia na chegada; aceita a chegada a menos de 0,35 stud sem avanço; durante a aproximação o personagem passa por outro jogador a menos de 15 studs do ponto (`NoCollisionConstraint` só neste cliente, apagado depois). Servidor, alcance (12 + 2) e limite de 2,4 s iguais.
- Defeitos achados no teste: parar a 0,11 com tolerância 0,10; outro jogador parado no ponto cancelava a subida (faltavam 0,47 a 0,91 stud).
- Teste final com 2 jogadores: 8 de 8 subidas em 0,63–0,98 s de caminhada, resto 0,07–0,19 (D/E, 7 a 11,5 studs, outro jogador no ponto, FPS baixo forçado no Player2); a 20,3 studs recusado; sem sobras nem erro de script novo.
- Não testado: celular real; servidor publicado; latência alta.
- Vídeo: `review/final_1212/montar_distancia_crocodilo_r1.mp4` (26,6 s). Volta: `studio/versao_antes_aproximacao_1812/`.

### 18/12 — Decisões do usuário: lote "Skins no pacote do Crocodilo" (usuário: "Pode seguir")
- Compra no mapa do jogo: preço aparece, botão "Em breve", servidor recusa até existir o produto real; no place de teste a compra simulada continua.
- Lugar da banca: por marcador posto no mapa; sem marcador, não há banca.
- M0: o pacote não tem `SkinsCrocodilo` (Config, Pedido, Abrir), `SkinsCrocodilo_Aparencias`, o servidor nem os 2 clientes das skins; a `BarraVidaCrocodilo_Cliente` dele é a antiga (a atual mostra também animais com a etiqueta `BarraVidaAlvo`); cliente e servidor usam `CFG.banca.pos` fixo; posse só em memória; no jogo o jogador ainda não tem crocodilo.
- Codex (plano, 1/5): parcial; pediu recusa da compra no servidor, teste sem banca/com banca deslocada, cinco aparências e dois clientes. Tudo aceito.
- **ENTREGUE 18/12, aguarda aprovação do usuário; place NÃO salvo, sem commit.**
  - Banca: nasce na peça `BancaSkinsCrocodilo` (lugar e frente dela); sem peça, usa `pos/olhar` da Config; sem os dois, não há banca. No place de teste ela ficou no mesmo ponto (-252, 7,56, -294).
  - Compra: `compraTeste` na Config e PlaceId do place de teste, os dois juntos; fora disso o servidor recusa ("Em breve").
  - O cliente não procura mais o corpo no mapa todo para aquecer as texturas: o servidor deixa `SkinsCrocodilo.CorpoAmostra`.
  - Pacote: aparências, banca, aura, barra de vida atual e `CavaleiroCrocodilo`. **Defeito achado no teste:** sem esse módulo, o `PoderesTeste` espera para sempre e só nascia 1 dos 4 crocodilos.
  - Teste com 2 jogadores só com as peças do pacote: 4 de 4 crocodilos; recusas no servidor; 5 aparências vistas pelos dois; ataque real com o selvagem comum e o do jogador lendário; nenhum erro novo.
  - Codex: conferência 2/5 = concorda; vídeo 1/3 = itens 1 e 3 "parece bom", 2, 4 e 5 "não dá para ver nos quadros".
  - Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/final_1212/skins_pacote_crocodilo_r1.mp4`. Volta: `studio/versao_antes_pacoteskins_1812/` e `ServerStorage.Crocodilo_ANTES_PacoteSkins_1812`.
  - Limites: mover o marcador com o jogo aberto não move a banca; posse só em memória; celular real, servidor publicado e rpg_roblox não testados.

### 20/12/2026 — Auditoria "Crocodilo completo para o jogo" (só leitura; lista de 8 itens aprovada pelo usuário: "sim prossiga")
- Pedido do usuário: "procure por cada detalhe e qualquer coisa que possa fazer no crocodilo, para quamdo mandar ao rpg_roblox, ele estar completo."
- **Decisões do usuário (20/12):**
  - **Ovo igual ao Lobo:** ninho no Pântano guardado pelos crocodilos; 1 ovo por jogador; o ninho volta para ele em 30–60 min; nasce o crocodilo adulto.
  - **Skins por missões, como o Lobo** (substitui a compra por 459 de 18/12): naturais por missões do Pântano; lendária trancada "em breve" até existirem dungeon e chefe.
  - **Mergulho fundo montado e capacete aquático:** lote próprio, depois.
- **Achados (rpg_roblox lido em Edit, sem mudar nada; o place do Crocodilo não foi aberto):**
  - DEFEITO (lido no código, ainda não reproduzido): os 11 `Territorios` têm `Populacao` em texto ("1-2", "2-3", "1"); `CrocodiloMapa_Servidor` usa esse valor como limite do `for` e pararia no primeiro território, sem crocodilos.
  - Nascimento sem conferir água. Sorteios em terra ou raso, de 60: S7 51, S4 37, S6 30, S2 23; nos outros, de 0 a 8.
  - O passeio na água fica a 26 studs do centro, mas os raios vão de 86 a 449; S1 e S3 se sobrepõem. `planoEm` usa a altura fixa do lago de teste (f < 6).
  - Marcadores não usados: 7 tocas, 14 descansos de margem, 8 emboscadas, corredores e 4 ninhos (inativos).
  - Ninho (6708, -1512) está sobre a água e o (7580, -344) está abaixo do chão medido (conferir).
  - `Crocodilo_Piloto` leva ~162 mil objetos de quadros, com os clipes já publicados.
  - O crocodilo do jogador (montaria, roda, mochila, refúgio, poderes) é um só (`Teste_Crocodilo`) e está fora do pacote.
  - O selvagem não enxerga animais de outras espécies (regra 19).
  - Peles, armaduras e skins guardam dados só em memória. Refúgio, bancada, missões e gravação do jogo são do kit do Lobo (compartilhado).

### 20/12/2026 — Lote "Crocodilo completo para o jogo" (8 itens; APROVADO pelo usuário em 20/12: "aprovo")
**Construído (só no place do Crocodilo, 132737040932713):**
1. **Selvagens:** `Populacao` em texto não para mais a criação; nascem e renascem em água que cobre o corpo, longe uns dos outros e dos jogadores.
2. **Vida no Pântano:** usam o território todo, margens, tocas e travessias; um destino longe é mantido por até 8 trechos.
3. **Pacote leve:** de 162 mil para 7.102 objetos; 76 clipes publicados só com nome e duração, 4 sem id completos.
4. **Um crocodilo por jogador:** `CrocodiloJogador` (dados, vida, Refúgio/Chamar), `CrocodilosJogador_Cliente` (uma montaria por crocodilo), roda e mochila por dono.
5. **Ninho e ovo:** `NinhoCrocodilo_Servidor`; 1 ovo por jogador, volta em 30–60 min, choca em 10 s em terra, nasce adulto. Ninho fora dos territórios ganha um crocodilo guarda.
6. **Aparências por missão [PROVISÓRIO]:** Marrom Aluvial = 5 territórios; Negro de Rio = 25 crocodilos; Albino = 10 animais por emboscada; lendária "Em breve". Missões na aba da pata, uma fixada.
7. **Regra 19:** selvagem ataca outra espécie; animais do jogador defendem o dono; sem PvP o golpe é recusado; contrato `Criatura/Vida/ReceberDano`, igual ao do Lobo.
8. **Fechamento:** armaduras no pacote (bancada pelo marcador `BancadaPelesPantano`, dados do jogador), encaixes documentados em `studio/pacote_mapa/LEIA-ME.md`.

**Testes:**
| Teste | Resultado |
|---|---|
| 11 territórios reais (relevo refeito no Play) | 22 de 22 em água |
| Renascer | em água, vida cheia |
| Guarda do ninho | nasce, deita no ninho, ataca e impede pegar o ovo |
| 2 jogadores só com o pacote | cada um com ovo, crocodilo, HUD e poderes próprios; um não monta o do outro |
| Dono morre montado | crocodilo fica livre e perto; o outro segue montado |
| Sair e voltar | vida 64%, aparência e missão mantidas (volta simulada com um 3º jogador, pois o Studio dá id novo) |
| Aparências | usar sem ter e liberar sem missão recusados; com a missão, aplicada |
| Outra espécie | atacada na água; desiste depois de 8 golpes e volta à emboscada |
| Agarrão no jogador com clipes leves | pose de segurar na água tocou nas 3 vezes |
| Bancada | 6 peles viraram capuz, botas e peitoral; armadura vestida |
| Erros de script | 0 no servidor e nos clientes; só os avisos antigos `203785492` e EditableImage |

**Achados corrigidos no teste:** sela do outro jogador invisível; HUD que não abria por erro no status; aviso "Montar" do crocodilo alheio na mesma tecla de descer; texto "Label" no alto da tela.
**Não testado:** servidor publicado, aparelho físico, gravação real, terreno verdadeiro do `rpg_roblox` e animais reais de outras espécies (usados bonecos).
**Para o usuário decidir:** a Mordida tira 10 e o crocodilo tem 950 de vida (cerca de 119 mordidas com as Escamas); 25 crocodilos é inviável assim. O crocodilo só pode ser chamado pelo Refúgio, não quando está apenas longe.
**Evidência:** `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/completo_2012/crocodilo_completo_2012.mp4`.
**Voltar atrás:** `studio/versao_antes_completo_2012/` e `ServerStorage.Crocodilo_ANTES_Completo_2012`; place salvo anterior v258.

**Conferência do Codex (2/5), depois do vídeo; 2 falhas reais corrigidas e testadas com 2 jogadores:**
- Bancada: as peles eram gastas quase 2 s antes de a peça ser registrada; quem saísse nesse tempo perdia as duas. Agora gasta e entrega juntos (jogador desconectado no meio: capuz guardado, bancada livre).
- Dano recebido: não respeitava a tag `ZonaSegura` e, pela entrada `ReceberGolpe`, aceitava o animal de outro jogador sem PvP. Medido: sem PvP 0; com PvP 17; em zona segura 0.
- Ficam para a ligação com o jogo: gravação real (falhas, salvamentos ao mesmo tempo, troca de servidor) e ciclos longos de entrada e saída.
- Vídeo, 40,1 s: a "cauda solta" é o rastro do golpe; a cauda segue presa ao corpo.

### 20/12/2026 — Corretivo do item 2: passeio pelo rio (APROVADO pelo usuário em 20/12)
- **Pedido do usuário:** "ele deve andar mais, devagar porem ir andando pelo rio".
- **Mudança (`IACrocodilo`, tabela `PASSEIO` [PROVISÓRIO]; place e pacote):** nado de passeio 4 studs/s (era 6,8); paradas de 1,5–4 s (eram 11–18 s) e descanso de 8–14 s a cada 4–6 trechos; segue rio adiante; tocas 14–24 s e travessias 12–20 s; margem mais rara; afunda nadando, sem frear; no raso sobe e continua (antes ficava parando no mesmo lugar). Ataque, perseguição, fuga e guarda do ninho não mudaram.
- **Medido no Play (rio do território S4, 2 crocodilos):** andando 23–28% antes (148 s) e 71–76% depois (238 s); maior parada 82 s antes e 16 s depois; no fundo 50–61% do tempo; ataque ao cervo de teste: 6 golpes, venceu; 0 erro.
- **Evidência:** `review/completo_2012/crocodilo_passeio_rio.mp4` (gravado antes do último ajuste, que só deixou a margem mais rara). **Voltar atrás:** `PASSEIO.ligado = false`.
- **Decisão do usuário (20/12), para depois:** o ovo vai ao Refúgio e passa por uma transformação; será feito no Refúgio do `rpg_roblox`. Chocar em 10 s ao lado do jogador é provisório até lá (encaixe: `CrocodiloJogador.aoReceberOvo`).

## Idades do Crocodilo — visual em Blender (20/12/2026) [APROVADO pelo usuário em 20/12; tamanhos provisórios]
- Usuário aprovou começar pelas imagens ("aprovo", 20/12). Nada mudou no jogo, no Studio nem no Adulto.
- `idades/idades_croc.py`: mesma malha (19.877 tris), UV, pesos e 34 ossos do Adulto P1. Escalas propostas: Filhote 0,30 (7,5 studs), Jovem 0,60 (17,9), Pré-adulto 0,83 (25,9), Adulto 1,0 (32,0), Ancião 1,10 (35,5).
- 10 clipes do Adulto medidos em cada idade (14 quadros por clipe): altura dos pés difere até 0,05 stud do Adulto. Ancião deitado: barriga até 0,24 stud mais baixa; corrigir ao levar ao jogo.
- Cor do Filhote/Jovem (faixas) e do Ancião (cinza e limo) feita só sobre a pele natural; as aparências de missão ainda não foram testadas nas idades.
- Já existia no Adulto: pontinhas da sela atravessando a manta.
- 20/12, depois da aprovação: ancião engorda só para os lados e para cima; diferença da barriga contra o Adulto caiu de 0,24 para no máximo 0,09 (no modelo) nos 10 clipes. GLB das 4 idades em `idades/export_r1/` (34 ossos, 13–16 MB), ainda não importados no Studio. Exige Import 3D (envio de malhas e texturas), que precisa de autorização.
- Proposta de regras = as do Lobo (`ConfigKitLobo.Idade`): tempos 2 h / 8 h / 24 h / 8 dias [PROVISÓRIO], montar só Adulto e Ancião [OFICIAL]. `Controle.tamanhoIdade` do Crocodilo (0,40/0,65/0,85) ainda difere dos tamanhos aprovados no visual (0,30/0,60/0,83); alinhar no lote.

### 20/12/2026 — Lote "Idades no jogo" (7 itens; lista autorizada pelo usuário: "Sim"; 7 itens e "os novos seguem o dono" APROVADOS pelo usuário em 20/12; place salvo v297, volta v277)
- Regras em `studio/IdadeCrocodilo.luau` [PROVISÓRIO]: jovem 2 h, pré-adulto 8 h, adulto 24 h, ancião 8 dias; perto do dono (60) conta 4x; nunca volta. Vida 285/475/713/950/1093. Mordida 3/5,5/8/10/11. Quem já tinha crocodilo = Adulto, sem nenhuma conta nova.
- Montar: só Adulto e Ancião [OFICIAL]. Poderes: Filhote só mordida; Jovem + Cauda de Maré; Pré-adulto + Emboscada; Adulto e Ancião todos.
- Escolha do Claude, a confirmar pelo usuário: quem ainda não leva cavaleiro SEGUE o dono (sem isso ficaria parado). `IACrocodilo`, tabela SEGUIR.
- Corpos (asset): Filhote 105271983155454, Jovem 102891294664699, Pré-adulto 124104722882842, Ancião 118089260074718 -> `ServerStorage.CrocodiloIdades` (e no pacote). Clipes novos: Brincar 101940456338696, Rabo 138594856783499, Rolar 111850997393119, Chamar 112424306366456.
- Corrigido nos testes: espera da IA (12 s) deixava o novo parado após crescer -> 1,5 s; pontos da boca (`D_BOCA`) não seguiam o tamanho e o Ancião errava a Emboscada.
- Testes (Play, 1 jogador): 5 idades em terra e água sem erro de script; patas no chão; Emboscada 9 de 9; crescimento por tempo 4 trocas; 5 aparências x 5 idades. 2 jogadores: tamanho, cor, clipes e dono certos nas duas telas.
- Não testado: celular real, servidor publicado, gravação real da idade (`CrocodiloDados` é só memória). Ovo no Refúgio: depois.
- Vídeo: `review/idades_2012/video/crocodilo_idades_2012.mp4`. RETORNO: `studio/versao_antes_idades_2012/` e, no place, `ServerStorage.Crocodilo_ANTES_Idades_2012`; versão salva v277.

### 20/12/2026 — Correção do Agarrão em pessoa (pedido do usuário: "vira a cabeça mas o boneco fica no mesmo lugar e fica meio travado"; APROVADO pelo usuário em 20/12; place salvo v297, volta v277)
- Causa: o corpo ficava em pé com a física do Humanoid ligada, brigando com a boca a cada quadro. As juntas dos avatares novos são `AnimationConstraint`, não `Motor6D`.
- `PoderesTeste` (repo = place = pacote, hash 404548519): só para corpo de jogador/boneco R15/R6 preso. A raiz é ancorada pelo servidor; a parte mordida fica atravessada nos dentes; o corpo dobra no quadril/ombro, cai, acompanha a cabeça e se debate; ao soltar, física e juntas voltam. Dano, tempo, alcance, conferência de encaixe e clipes não mudaram. Números visuais em `M.PESSOA` [PROVISÓRIO].
- Testes da versão final: em terra, 9 de 9 até o fim com 1 jogador (4 Adulto, 5 Ancião) e 1 de 2 com 2 jogadores. No Ancião, a forma antiga soltava antes do fim em 6 de 6. Jogador na água: pé 2 de 2; mão 0 de 1 (soltou em 0,5 s pela conferência de encaixe). 2 jogadores: o outro vê a coxa a 4,1–4,2 da boca o tempo todo.
- Pendente: mão ou pé do boneco entra até ~1 stud no chão por instantes; erro `TestePlayCrocodilo:134` apareceu uma vez num selvagem quando o teste levou o jogador para longe (causa não investigada).
- Vídeo: `review/idades_2012/video/crocodilo_agarrao_2012.mp4`. RETORNO: `M.PESSOA.ativo = false` ou `studio/versao_antes_idades_2012/PoderesTeste_antes_pessoa.luau`.

### 20/12/2026 — Lote "Gravação e acertos do Crocodilo" (itens 1 a 6 APROVADOS pelo usuário em 20/12: "Sim"; place NÃO salvo, volta v297)
- Gravação: `completo/CrocodiloDados.luau` (DataStore `CrocodiloPrimordial_v1`; Studio usa `_TESTE`) e `CrocodiloJogador.luau`. UpdateAsync com 3 tentativas, junção do que mudou em dois servidores e marca de cada gravação. Salva até 6 s após mudar, a cada 120 s, ao sair e ao fechar; quem saiu sem salvar é tentado de novo.
- `PelesArmaduras_Servidor`: corrigido um jogador sem dados mudar os dados de outro (tabela vazia compartilhada).
- Agarrão (`PoderesTeste`, hash 260770264): membro preso estica; presa pela mão sai para a frente da boca; presa pela perna leva os braços para longe dos dentes; a escolha olha onde o corpo vai ficar e o chão. Conferência de encaixe e tolerância iguais.
- Erro `TestePlayCrocodilo:134`: o modelo sumia com uma ação em andamento. Agora a ação para e o preso é solto.
- Testes: `lune run .../studio/testes/testar_dados.luau` 38 certos, 0 errados (DataStore simulado). 2 jogadores: 3 falhas seguidas + saída do jogo, tudo gravado no máximo 40 s depois (em memória). Adulto em terra até o fim 7/7 e 6/6 (antes 7/10 e 4/6), chão até -0,38. Ancião 15/19 nas posições difíceis (antes 9/14), pé até -0,79. Jogador na água pela mão: 7/8 e 5/6 (antes 0/6); nas duas telas a mão fica no mesmo ponto da boca. Crocodilo ou jogador sumindo no meio: sem erro.
- Não testado: DataStore real (API desligada no Studio; só o usuário liga), servidor publicado, morte do jogador preso.
- Limites: no Ancião a pegada ainda solta cedo em cerca de 1 de 5 nas posições difíceis e o pé encosta no piso.
- Vídeo: `review/gravacao_2012/video/crocodilo_gravacao_2012.mp4`. RETORNO: `studio/versao_antes_gravacao_2012/` e, no place, `ServerStorage.Crocodilo_ANTES_Gravacao_2012`.
- **20/12, teste com o banco de dados real (itens 1 e 2):** o usuário autorizou e Claude ligou "Enable Studio Access to API Services" no place do Crocodilo (Experience Settings → Security, salvo). Gaveta `CrocodiloPrimordial_v1_TESTE` (só a do Studio; dados reais dos jogadores intocados). Play 1: dado "novo" → mudados idade (nasc), vida 0,6, aparências, escolha, missão fixada, selvagens 7, emboscadas 3, 2 territórios, 4+2 peles, 2 peças → "gravado". Play 2 (outro servidor): tudo igual (só o bônus de idade junto do dono subiu, como previsto). Falhas reais: 2 falhas + resposta perdida na 3ª, ao sair gravou de novo → Play 3 trouxe peles 5 (não 6), selvagens 8 (não 9), aparência nova mantida; marcas no banco confirmam a gravação reconhecida. Scripts de teste só no Play (sumiram; Edit limpo). Não testado: servidor publicado.

### 20/12/2026 — Crescer devagar (pedido do usuário: "quero que em todas as fases ele vá crescendo devagar")
Decisões do usuário (20/12, perguntas): tamanho igual ao Lobo (sobe sem parar do nascimento ao Ancião; na virada só troca o corpo, já no mesmo tamanho); vida, força, velocidade e poderes continuam mudando na virada; tempo adiantado junto do dono aparece em passos pequenos (até 0,4% por vez, PROVISÓRIO); não cresce montado, submerso ou em golpe, retoma depois. Hoje (antes): troca o corpo inteiro de uma vez em cada idade.
- **Lote "Crescer devagar" APROVADO pelo usuário em 20/12 (itens 1 a 5: "aprovo"; place salvo v308, volta v305).** Itens: 0 salvar + commit antes (v305, 7f24ac3); 1 tamanho contínuo; 2 corpo/patas/boca/encaixe seguem o tamanho; 3 passos pequenos e pausa; 4 pacote igual ao place + 2 jogadores; 5 vídeo e relatório.
- Como funciona: `PoderesTeste.M.reescalar(novo)` muda o tamanho do corpo e da sela em volta do pivô (patas ficam no chão) e multiplica as medidas do corpo (boca, patas, passadas, encaixe, cauda, caminho do cavaleiro `CavEscala`). `IdadeCrocodilo.tamanho/fim`: cada corpo cresce até o tamanho em que o da próxima idade é visto igual (V = comprimento^0,5 × altura^0,25 × largura^0,25; Filhote 0,6628, Jovem 0,8632, Pré-adulto 1,0285, Adulto 1,138). `CrocodiloJogador.crescer`: passos de até 0,4% a cada 0,12 s [PROVISÓRIO], só quando tranquilo (sem golpe, sem cavaleiro, sem submergir); nunca rejuvenesce; troca uma idade por vez. Clientes (patas, barra, aura) e Skins acompanham o atributo `Escala`. Corrigido no teste: o repouso guardado (`BASE`) não subia junto e o fim de um golpe enfiava as patas no chão.
- Hashes (repo = place = pacote): PoderesTeste 738243909, EncaixeBoca 826032631, IACrocodilo 73681677, IdadeCrocodilo 910664075, CrocodiloJogador 911172674, SkinsCrocodilo_Servidor 382948303, PatasNoChao 683088408, BarraVida 948933208, Aura 582007128.
- Testes: tamanho visto contínuo nas 4 trocas (V antes→depois: 8,936→8,951; 12,877→12,852; 15,925→15,916; 18,112→18,126); patas a 0,00 do chão em 7 tamanhos (Jovem 0/60%, Pré-adulto 0/99%, Adulto 0/50%, Ancião); pausa submerso e montado (simulado por atributo) 2,5 s e retoma; mordida igual no Jovem 60% e no início; agarrão no clone do jogador: Adulto 1,0 e 1,069 prendem pela mão e seguram 3,4 s, mesmo fim; 2 jogadores: servidor e as duas telas com Escala 0,73452 e caixa 7,46 × 4,49 × 21,86.
- Não testado: montar de verdade num Adulto crescido (posição do cavaleiro), celular, servidor publicado; Pausa montado só por atributo.
- Vídeo: `review/crescer_2012/video/crocodilo_crescer_2012.mp4`. RETORNO: `studio/versao_antes_crescer_2012/`.

### 21/12/2026 — Lote "Acabamento e sons" (lista autorizada pelo usuário: "ambos, prossigq"; itens 1 a 5 APROVADOS pelo usuário em 21/12: "aprovo"; place salvo v311, volta v308)
- Correção de registro: os sons de mordida, rugido, mergulho e passos já existiam e estavam aprovados (10 a 14/12). O que faltava era o som das idades pequenas: o Filhote andava sem som nenhum.
- Montaria: o crocodilo de jogador aparecia SEM a sela (fora do mundo a solda não leva a sela; ela ficava no lugar do molde). Corrigido em `CrocodiloJogador` (move a sela junto). Montado de verdade: Adulto 1,00 e 1,137 e Ancião 1,10, quadril no mesmo ponto da sela, desce com os pés a 0,00 do chão. Crescimento parado enquanto montado; virou Ancião depois de descer.
- Celular: a lista de peles cobria o botão Correr; some enquanto montado em tela de toque (`PelesArmaduras_Cliente`). Menu do crocodilo abre com o toque nas 5 idades; Montar só no Adulto e no Ancião.
- Agarrão em pessoa (`PoderesTeste`, só depois que a presa já está presa): `M.parteNaBoca` usa a parte que está de verdade nos dentes (antes soltava aos 0,5 s); braços e pernas dobram para não entrar no chão, também na queda. Ancião com jogador de verdade: 3 de 3 capturas até o fim (3,07 s). Adulto: 3 de 3. No chão: pior 0,33 stud por 0,02 s com jogador de verdade; com clone, 0,30 por 0,20 s (antes até 1,05).
- Limite: 1 clone preso pela coxa, com o Ancião, soltou em 0,5 s (não coube). Adulto prende poucas vezes em pessoa: 3 de cerca de 20 posições; nas outras só morde, porque a coxa/perna é mais grossa que a folga da boca (regra já aprovada, não mudada).
- Sons por idade [PROVISÓRIO]: `SonsCrocodilo.S.idade = {tom = -0.35, vol = 0.45, alcance = 0.45}`; passos, nado e água rasa seguem o tamanho; Adulto a 100% igual a antes. Só sons que já existiam, nenhum envio.
- Hashes (repo = place = pacote): PoderesTeste 769612673, CrocodiloJogador 45427298, SonsCrocodilo 816113267, SonsCrocodilo_Cliente 59820973, PelesArmaduras_Cliente 410456401. Os 2 `Config` do pacote diferem de propósito (compra e basilisco de teste desligados).
- Não testado: celular de verdade, 2 jogadores nesta versão, servidor publicado.
- Vídeo: `review/final_2112/video/crocodilo_acabamento_sons.mp4`. RETORNO: `studio/versao_antes_final_2112/`; versão salva v308.

## 21/12/2026 — Lote "Crocodilo no jogo" (rpg_roblox) — ENTREGUE, aguarda o usuário (não aprovado)
Lista de 7 itens aprovada pelo usuário ("ok aprov"): instalar no `rpg_roblox` sem salvar e juntar as missões às do Lobo. Volta: v883.

- **Instalado em Edit (10:49):** 31 partes do pacote, sem conflito de nome. Scripts em `studio/no_jogo_2112/`.
- **Bancas:** marcadores em `Pantano_Nebuloso.Bancas_Crocodilo`, em (4200, -78) e (4200, -32), de frente para a Floresta. Ainda não vistas no jogo.
- **Missões:** `LoboKit_Servidor.MissoesMenu` junta `CrocodiloJogador.missoes`. Original em `ServerStorage.MissoesMenu_antes_croc_2112`. Ainda não testado.
- **Visto no primeiro Play:** 22 selvagens em 11 territórios, 1 guarda e o ninho criado.
- **Registro do servidor (`PoderesTeste` 224795801):** no jogo não escreve mais cada bramido, e o histórico guarda só os últimos 400. Está no repositório, no place do Crocodilo e no pacote (sem salvar). Falta levar ao `rpg_roblox`.
- **Pausado:** o chat do Lobo está testando no mesmo place. Roteiro dos testes em `studio/no_jogo_2112/testes/ROTEIRO.md`.
- **Salvo sem aprovação (11:48):** o chat do Lobo salvou o `rpg_roblox` na v896 com o Crocodilo já instalado. O aviso deste chat para não salvar ficou na fila e não foi lido. Causa: a instalação foi feita depois de este chat ter liberado o place, sem confirmar de novo. Todos os scripts do Crocodilo estão ligados nessa versão. Volta sem o Crocodilo: v883, que também perde a briga entre lobos.
- **Testado no `rpg_roblox` (12:13–12:18, Play de 1 jogador):** sem erro de script do Crocodilo; servidor a ~58 fps com os 23 crocodilos; as duas bancas montadas na clareira; 4 missões do Crocodilo na lista, junto das do Lobo; missão fixada aparece na tela e passou de 0 para 1/5 sozinha; jogador entra sem ganhar crocodilo; ninho com a guarda perto fica bloqueado. `PoderesTeste` 224795801 levado para o jogo (sem salvar).
- **Observado uma vez:** tela toda branca no Play, sumiu ao reabrir. Causa não encontrada; na mesma hora o chat do Lobo usava o mesmo Studio.
- **Interrompido:** o chat do Lobo voltou a testar no mesmo Play. Falta pegar e chocar o ovo, crocodilo do jogador, bancas em uso, brigas, 2 jogadores e celular.
- **Tarde de 21/12, testes completados (Play de 1 jogador, emulador de celular; nada salvo por este chat):**
  - Selvagens: notou um jogador em movimento a cerca de 56 studs, veio escondido, saltou, mordeu, agarrou e arrastou. Quem fica parado na margem 14 s não foi atacado (em terra ele só vê movimento). Servidor de 57 a 59 fps com 24 crocodilos.
  - Ovo: um por jogador, o segundo é recusado; chocou em 10 s, Filhote 0,30. Idades: Jovem 0,60, Pré-adulto 0,83, Adulto 1,00, Ancião 1,10.
  - Montaria em terra e na água, poderes, roda, mochila, Refúgio/Chamar pelo servidor; sair e voltar devolve o crocodilo. Bancada de skins (Marrom Aluvial), bancada de armadura (Botas, 2/3), 4 missões na aba do Lobo com fixar.
  - Crocodilo contra crocodilo: os dois perdem vida (1093 para 1059 e 950 para 871). Defesa do dono contra o lobo: 19 mordidas em cerca de 32 s, lobo de 400 para 210, dono sem perder vida.
- **Defeitos achados no mapa e corrigidos** (repositório = `rpg_roblox` = place do Crocodilo e pacote; PoderesTeste 535915434, IACrocodilo 78560696, CrocodiloJogador 638923257):
  - Não revidava nem defendia o dono; mordia o ar contra outro crocodilo na água; perseguia inimigo longe com um lobo mordendo o dono.
  - Subia no topo de árvores sem colisão: os raios de chão agora usam `RespectCanCollide`.
  - Mordida no lobo era anulada pelo chão (o centro do lobo fica nos pés). Só mudou para terreno a menos de 2 studs do centro de um animal.
  - Aviso vermelho aparecia quando a IA agia sozinha; agora só para quem comanda.
  - Câmera entrava na cabeça do cavaleiro: a sela é um modelo separado e virava obstáculo. A sela recebe um `AnimationController` (`MarcaCriatura`); o script comum da câmera não mudou. Depois: mínimo 12,5 studs, 0 de 1.030 quadros perto demais.
- **Limites:** Lobo e Crocodilo lutam colados e quase parados, e o lobo quase não revida; filhote chocado na borda do ninho nasce inclinado; a defesa do dono não tem limite de distância (para com "Descansar"); a bancada de skins só atualiza o progresso ao reabrir; o console mostra 1 aviso de som não autorizado (`96905790908554`, dono não identificado).
- **Em aberto (usuário):** a mochila só mostra "Chamar" para o animal na vaga de Guardião. Quem tem Lobo e Crocodilo não chama o Crocodilo de volta. É arquivo compartilhado.
- **NÃO testado:** 2 jogadores no `rpg_roblox` (memória do PC não basta), celular de verdade, regressão do Lobo (montar, roda e luta), PvP desligado, chocar o ovo na água.
- **Salvo de novo sem aprovação:** o chat do Lobo salvou a v903 com o Crocodilo dentro. As correções da tarde podem não estar nela.
- **Vídeo:** `review/rpg_2112/video/crocodilo_no_jogo.mp4` (9 capítulos, 2 min 34 s). RETORNO: `studio/versao_antes_rpg_2112/`; missões originais em `ServerStorage.MissoesMenu_antes_croc_2112`.
- **Opinião do Codex sobre o vídeo (1/3, não é aprovação):** parece bom em 1, 4a, 4b e 5; ajustar em 2 (filhote inclinado na borda do ninho) e 3c (faixas brancas encobrem a montaria no mergulho); não deu para ver em 3a e 3b; o 6 ficou sem quadros (limite de 8 capítulos). Consultas ao Codex: nenhuma.

## 21/12/2026 — Lote "Crocodilo mais perigoso" — ENTREGUE, aguarda o usuário (itens 3 e 5 parados; sem salvar)
Pedido do usuário: "ele pode usar os poderes contra o lobo, principalmente o agarrão; o ovo deve ser muito mais difícil de pegar, além de ter que chocar no Refúgio após liberar o Pântano; e o crocodilo selvagem deve usar os poderes".
Decisões do usuário (21/12): Agarrão no lobo = "Só lobos pequenos" (Filhote e Jovem; o adulto só leva mordida); ovo = "Guarda e ninho perigoso"; selvagem = "Todos, mais vezes"; Refúgio = "Já foi decidido no chat do Lobo".

- **1. Poderes mais vezes (`IACrocodilo` 184381615, tabela `POD` [PROVISÓRIO]):**
  - Submersão: a partir de 7 studs, e também de perto (30%, a cada 8 s).
  - Cauda de Maré: também na água e de lado (40% dos golpes de perto, a cada 5 s).
  - Emboscada: também na água rasa.
  - Para voltar: `POD.ligado = false` NÃO volta tudo (revisão do Codex, 21/12): desligado, a Submersão de longe também some, porque `podPronto` dá falso. Antes valia acima de 10 studs. Por isso a medição "desligado" subestima a Submersão. Correção pendente (precisa do Studio). Volta completa: `studio/versao_antes_perigoso_2112/`.
  - Medido em 45 s, jogador andando:

    | Onde | Submersão | Cauda | Agarrão | POD |
    |---|---|---|---|---|
    | Água | 7 | 4 | 4 | ligado |
    | Água (50 s) | 2 | 0 | 20 | desligado |
    | Terra | 5 | 2 | 7 | ligado |
    | Terra | 2 | 2 | 1 | desligado |

- **4. Ninho perigoso (`CrocodiloMapa_Servidor` 780516137, `NinhoCrocodilo_Servidor` 463055998):**
  - Sempre 3 guardas (`Crocodilo_Ninho`, `_2`, `_3`). O primeiro é a mãe (`MaeDoNinho`) e sempre volta ao ovo.
  - Enquanto há guarda a 40 studs, o ovo não sai ("O crocodilo protege o ovo").
  - Pegar o ovo dispara `ServerStorage.CrocodiloOvoAlarme`: todos a até 130 studs acordam e perseguem por até 90 s, sem limite de golpes nem de vez, até a pessoa se afastar 130 studs.
  - Medido: 5 perseguiram e usaram 10 Agarrões e 6 Caudas; a 135 studs voltaram para a água.
- **Defeito achado e corrigido (`PoderesTeste` 234950229):** com dois crocodilos segurando o mesmo jogador, ao soltar o jogador ficava travado (ancorado). Agora o script conta quantos seguram. Testado: 0 vezes travado sem estar preso em 50 s.
- **5. Ovo no Refúgio: PARADO (arquivo compartilhado e regra que falta).**
  - Regra do chat do Lobo (14/12 e 15/12): ovo de região trancada fica guardado e só choca quando a região abre (`LoboRefugio.guardados`).
  - Hoje `LoboRefugio.receberOvo` grava sempre `regiao = "floresta"`.
  - Só o lobo choca de verdade no Refúgio.
  - `regioes.pantano` não tem missão, então nunca abre.
  - Falta decidir a missão que abre o Pântano, e o chat do Lobo precisa mudar o `LoboRefugio` (arquivo dele).
- **2. Defesa do dono contra o lobo (rpg_roblox, 19:03):** o crocodilo do jogador usou 4 Caudas de Maré e 4 Agarrões em 45 s; no segundo teste, 7 Caudas em 38 s (lobo de 310 para 210). O dono não perdeu vida.
- **3. Agarrão no lobo pequeno: PARADO (arquivo compartilhado).**
  - Medido no rpg_roblox, com o lobo do jogo encolhido para cada idade:
    - Filhote 0,27 (corpo 1,0 × 2,6 × 3,6): os dentes ficaram a 0,81 do corpo e não houve dano.
    - Jovem 0,65 (2,4 × 6,2 × 8,7): mordida sem prender.
  - Causa: desde 20/12, animal de outro sistema leva só mordida (`M.ehAnimal`), porque o corpo do lobo é movido pelo script do Lobo. Esse script não conhece o estado "preso" (só `LentidaoAte`).
  - Para prender o lobo, o kit do Lobo (`LoboIA`/`LoboKit_Servidor`) precisa parar o lobo enquanto ele estiver preso. São arquivos do chat do Lobo.
  - O Filhote é baixo demais para os dentes. A tolerância não foi aumentada; resolver isso mudaria a pose da boca, que está aprovada.
- **Vídeo:** `review/rpg_2112/video/crocodilo_mais_perigoso.mp4` (5 capítulos, 3 min 15 s). Cenas 1 a 4 no place do Crocodilo; cena 5 no rpg_roblox.
- **Aplicado:** repositório, place do Crocodilo (scripts soltos e pacote, Edit, sem salvar) e `rpg_roblox` (Edit, sem salvar, 18:45; o chat do Lobo foi avisado).
- Original de tudo em `studio/versao_antes_perigoso_2112/`.

## 21/12 lote "Colisão e chacoalhão" — APROVADO pelo usuário 21/12 ("aprovo", os 3 itens como estão; sem salvar)
Pedido do usuário: "nenhum animal entra dentro do outro, ou de qualquer objeto ou obstaculo [...] caso o player suba em cima do crocodilo, adicione um extra [...] ele chacoalha seu corpo e o player cai". Respostas: selvagem e do jogador; movimento por script; cai com dano leve; só o Crocodilo agora.

| Item | Feito | Medido (place do Crocodilo, 7 selvagens na água) |
|---|---|---|
| 1. Colisão | `SEP.corpo` (9 círculos no corpo todo); desvio de jogadores e animais `Fauna_*`; separação parado; lugar livre para quem espera a vez (sem lugar: fica onde está); `moverSeguro` (malha real contra sólidos); `entrouSolido` no ajuste do Agarrão, na aproximação da mordida, no nado após o bote, no bote aquático, no salto da Emboscada e na travessia da Submersão (outros crocodilos contam como sólido, menos o alvo) | croc dentro de croc: antes 230/230 amostras; agora 19 a 30 em ~390 (pior 4,4), quase tudo "espera a vez" e Submersão. Troncos: andando 0 entradas; ainda 2 a 5 entradas em 30–45 s vindas de poderes (estados "suspensa", "avisa", "emboscada", ex. giro da Cauda de Maré, não tratado). Lobo x croc no `rpg_roblox` (1ª versão): 0 contatos em 40 s com 4 Agarrões; num teste o lobo andou para dentro do croc (script do Lobo: pedido em `DOCS/pedidos/2026-12-21-lobo-ancestral-colisao-corpos.md`) |
| 2. Chacoalhão | `CHAC` em PoderesTeste [PROVISÓRIO: espera 1,2 s, 0,9 s de sacudida, ±24°, dano 8; crocodilo de jogador só fere com PvP] | cai 1,6–1,7 s depois de subir, a ~7,6 do centro, vida 100 → 92 (place do Crocodilo e `rpg_roblox`) |
| 3. Submersão com a regra desligada | sem pausa própria na Submersão de longe | desligado: Agarrão 5, Cauda 3, Submersão 4 (45 s); ligado varia muito (Submersão 3 a 17) |

Desempenho `rpg_roblox` (26 crocodilos, 1ª versão): servidor 17,3 ms por quadro em média, p95 19,0 ms.
Scripts: IACrocodilo 505120800, PoderesTeste 803972542 (place do Crocodilo solto + PACOTE, Edit, sem salvar). `rpg_roblox`: versão final aplicada 21/12 (Edit, sem salvar); Play de 30 s sem erros, servidor 18,8 ms médio (p95 38 ms). Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/colisao_chacoalhao.mp4`.
Observado e não mudado: no `rpg_roblox`, a Submersão de longe se repete a cada ~3 s quando a pessoa fica fora d'água a ~40 studs.

## 22/12 — Lote "Acertos do Crocodilo" (APROVADO pelo usuário, os 6 itens: "aprovo", 22/12)
Place do Crocodilo (scripts soltos + `PACOTE_CrocodiloPrimordial`, Edit). **Place salvo v340 em 22/12 (volta v311) + commit (autorizado: "pode")**. Alcance, dano, energia, tempos, animações aprovadas, HUD e mapa não mudaram.

| Item | O que mudou | Medido |
|---|---|---|
| 1. Poderes não entram em obstáculos | `PoderesTeste`: giro da Cauda, sacudida do Agarrão, arremesso e chacoalhão passam por `girarSeguro` (desfaz o passo que entraria em sólido); a aproximação (`aproximarPara`) e o giro para a presa (`virarPara`) param no obstáculo; o apoio no chão no fim de qualquer poder não tomba o corpo para dentro de obstáculo; o raio da pata ignora topo de objeto (não terreno) mais de 3 studs acima do pivô (topo de tronco não vira chão; o teste de parede da montaria segue com o 1º toque) | troncos colados dos dois lados e à frente, piso plano de teste: 0 de 906 amostras em 6 rodadas (3 Agarrões + 3 Caudas) e 0 de 555 na gravação; campo aberto: Cauda gira ~38°, Agarrão em campo aberto igual ao de antes (só mordida na presa pequena) |
| 2. Submersão que não chega | `IACrocodilo`: `sub_falhou_dist = 15`, `sub_falhou_cd = 8` — Submersão de longe que termina a mais de 15 studs do alvo (ou andou < 4) espera 8 s | anel de troncos no lago: tentativas a 15 s uma da outra (antes ~3 s no `rpg_roblox`) |
| 3. Chave desligada | nada novo: com `POD.ligado = false` a condição da Submersão de longe é a antiga (`dC > 10`, sem espera) | conferido no código; sem imagem |
| 4. Filhote nivelado | `NinhoCrocodilo_Servidor`: o ovo procura, a 10 studs (frente, depois os lados de 45° em 45°), o chão mais plano fora da água | barrancos do lago: 39°→4°, 33°→7°, 20°→1°, 12°→2°; em 2 pontos sem lugar melhor ficou 12° e 16°. Nascimento real não gravado (exige ovo nos dados) |
| 5. Mergulho montado | `CrocodiloFX_Cliente`: para o próprio cavaleiro (ou câmera a menos de 3 studs da superfície) a esteira fica só com a marola da cabeça, sem os braços claros do V; de fora o V continua | 3 s: cavaleiro 0 braços, de fora 10–14 |
| 6. Bancada de skins | `SkinsCrocodilo_Cliente`: com o painel aberto pede o estado a cada 2 s; o botão espera 0,3 s depois de um pedido automático (o servidor recusa 2 pedidos em 0,25 s) | redesenha em ≤ 2,1 s; com o evento real `Crocodilo_Derrotou`, "8/25" virou "9/25" 0,5 s depois, sem reabrir (os dados de teste `_TESTE` ficaram com +1 crocodilo derrotado) |

Hashes (repositório = Studio): PoderesTeste 698918778, IACrocodilo 57397493, NinhoCrocodilo_Servidor 646447905, SkinsCrocodilo_Cliente 264225874, CrocodiloFX_Cliente 816454284. Cópias anteriores no scratchpad do chat (PT_803972542, IA_505120800, Ninho_463055998, SkinsCli_442516947, FX_orig).
Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/acertos_do_crocodilo.mp4` (96,8 s; capítulos em `capitulos_acertos.txt`).
Achado no teste: a área do lago neste place é toda irregular (não há trecho plano); o ponto (-200, -305) fica na beira de um barranco de 12,3 → 4. Os testes finais usaram um piso plano temporário no Play.
Falta: levar ao `rpg_roblox` (chat do Lobo usa o place); conferir lá a Submersão repetida.

## 22/12 — Lote "Mergulho fundo e capacete aquático": decisões do usuário (antes de construir)
- **Capacete:** só para o mergulho fundo. Qualquer um monta; sem o capacete, o mergulho montado continua raso, e com ele o crocodilo afunda inteiro com o cavaleiro.
- **Como conseguir:** na bancada do Pântano (o mesmo sistema das peles e armaduras). Receita PROVISÓRIA: 2 peles de Crocodilo + 1 de Basilisco.
- **Ar:** barra de ar com o capacete, cerca de 60 s (PROVISÓRIO). Quando acaba, o crocodilo sobe sozinho; na superfície o ar volta.
- **Controle:** tecla e botão no celular para Descer e para Subir; no fundo ele nada livre.
- **Cabeça:** o capacete fica guardado e aparece na cabeça só no fundo. Ao subir, o Capuz volta.
- **Visual:** elmo fechado de placas de metal escuro (estilo das armaduras do Pântano), com visor de vidro esverdeado.

## 22/12 — Lote "Mergulho fundo e capacete aquático": APROVADO pelo usuário 22/12 (sem salvar o place; malha do capacete não enviada)
| Item | O que foi feito | Evidência |
|---|---|---|
| 1. Capacete no Blender | `BLENDER/Equipamentos/Armaduras_Pantano/scripts/construir_capacete_aquatico.py` (r3: casco arredondado de metal escuro, visor de vidro verde com grade, respiros laterais com brilho, gola, crista, rebites de bronze; 7.036 tris). GLB em `export/aquatico_r3/Capacete_Aquatico.glb` (136 KB). **Não enviado ao Roblox** (precisa de autorização); no jogo aparece uma versão PROVISÓRIA de partes | folha `review/aquatico_r3.jpg` |
| 2. Bancada | Config `extras` (peça avulsa, não entra no expositor). Servidor: aviso próprio "Fazer Capacete Aquático" (F, separado do aviso da bancada), receita com mais de um item (fila 2 Crocodilo + 1 Basilisco), gasta tudo junto ao formar; atributo `CapaceteAquatico` no jogador. Cliente: "Capacete Aquático" na lista | 3 toques → "Capacete Aquático pronto"; peles 5→3 e 2→1 |
| 3. Afundar/Subir | `PoderesTeste` (`M.fundoPasso`, comando `fundo` −1/0/1, vale 0,6 s): afunda 4 studs/s até 1 stud acima do fundo, segue o fundo; poder montado recusado no fundo [PROVISÓRIO]. `MontariaCrocodilo_Cliente`: botões SUBIR / AFUNDAR (Espaço / C no PC; "AFUNDAR" porque "Descer" já é sair da sela), só montado, na água e com o capacete | piscina 26 de fundo: 28,6 → 3,9/7,9 em ~6 s; sem capacete: aviso e fica em 28,6 |
| 4. Troca na cabeça | atributo `NoFundo` (profundidade > 0,3) → servidor das peles veste o capacete no lugar do Capuz; zera ao subir, ao sair da água e ao desmontar | Capuz na superfície, capacete no fundo, Capuz de volta |
| 5. Barra de ar | 60 s com a cabeça do cavaleiro 0,3 abaixo da água; recarga 20/s; < 25% fica vermelha; acabou → "Sem ar: subindo" e sobe sozinho [PROVISÓRIO] | ar acabou a 24,7 abaixo do nado e o crocodilo subiu |
| 6. Câmera e segurança | câmera do jogo (sem mudança) ficou ≥ 10 studs acima do chão nadando para a rampa e virando; desmontar no fundo: cavaleiro nadando, chegou a 29,3 (superfície 30) | vídeo cap. 6 |

Hashes (repositório = Studio, solto e pacote): PoderesTeste 658437978, MontariaCrocodilo_Cliente 734695802, PelesArmaduras_Servidor 780715071 (inclui `tirarTeste` no BindableFunction de teste), PelesArmaduras_Cliente 623771969, Config 435938689 (pacote 280739518).
Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/mergulho_fundo.mp4` (139,8 s; capítulos em `capitulos_mergulho.txt`). Piscina funda só no Play (o lago do place tem 8 studs e embaixo há um Baseplate em y 0).
Limites conhecidos: o aviso "Fazer Capacete Aquático" continua na bancada depois de feito (responde "Você já tem"); um teste isolado parou a 10 studs do fundo uma vez e não se repetiu; parede vertical faz o crocodilo subir por ela (regra antiga da beira do lago).
- **22/12, decisão do usuário ("1"):** o aro do visor e os rebites do Capacete Aquático ficam **na cor da armadura vestida**: roxo das cristas com a de Basilisco; com a de Crocodilo ou sem armadura, como no Blender (aro de metal escuro, rebites de bronze). Servidor das peles: ao vestir o capacete com `vestida == "basilisco"`, partes `_aro` / `_acento` recebem `TEMA.basilisco.crista` (hash 186722428, solto e pacote). Play: aro 98,30,122 com a de Basilisco. Imagem do Blender: `BLENDER/Equipamentos/Armaduras_Pantano/review/combina/combina_capacete_armaduras_r2.jpg` (script `render_capacete_com_armaduras.py`). A versão provisória de partes não tem rebites; eles chegam com a malha.

## 22/12 — Modo sem aprovação (decisão do usuário neste chat)
Palavras do usuário (22/12): "Quero que faca diversos lotes agora, sem minha aprovacao, pois terei de sair, lhe dou qualquer permissao que precisar, quero que trabalhe por mais de uma-duas horas, sem minha aprovacao, prossiga continuamente". Próximo lote escolhido por ele: "Pontas soltas". Aplicado como o modo automático de 12/12: Claude faz, testa e o "ok" do Codex aprova o item ("aprovado pelo Codex (delegado)"); salvar só no place do Crocodilo; commits só dos arquivos deste chat; sem push; nada no `rpg_roblox` nem em arquivos de outras criaturas; nenhuma regra de jogo nova (fica pendente para o usuário). Envio do capacete do Blender ao Roblox: coberto por "qualquer permissão".
- Mergulho fundo: place salvo **v343** (volta v340) + commit 5b43a9d (autorizado pelo modo sem aprovação).

## 22/12 — Lote "Pontas soltas" (modo sem aprovação; itens 1–3, 5, 6 ok pelo Codex (delegado); item 4 intermitente)
| Item | Feito | Medido |
|---|---|---|
| 1. Aviso "Fazer Capacete" na bancada | `PelesArmaduras_Cliente` (294224808, solto + PACOTE): o botão de peça avulsa some para quem já tem a peça | com capacete: só "Todas as peças prontas"; tirado (teste): "Fazer Capacete" volta |
| 2. Mordida em alvo imune/colossal | já corrigido em 10/12 ("Mordida justa", `encosta()` antes de ferir) | conferido no código |
| 3. Mordida mirava a armadura (achado novo) | `EncaixeBoca` (779817425, solto + PACOTE): partes dentro de `ArmaduraPele` contam como acessório do jogador; muda só onde a boca mira, não o dano | jogador com armadura de Basilisco: antes "tenta a mais perto (basilisco_botas_E4_crista_E)" e errava; agora prendeu pela RightHand, penetração −0,11, sustentação 3,5 s |
| 4. Mão/pé no chão no Agarrão em pessoa | nada mudado | 4 rodadas válidas: 0 de ~1.260 quadros presos abaixo de −0,3; 1 rodada (logo após iniciar o Play) teve 111/867 medidas abaixo, pior cabeça −3,9, sem causa achada e não repetiu (intermitente) |
| 5. Poderes entrando em tronco | nada mudado | 14 troncos em volta do jogador na beira, 7 selvagens, 120 s em 2 rodadas: 0 amostras com o corpo >0,5 dentro (a 1ª rodada foi inválida: troncos nasceram sobre os crocodilos) |
| 6. Erro `TestePlayCrocodilo:134` | já corrigido em 20/12 (`animator()` usa "SemCorpo") | conferido no código |
Visto no teste, não mudado: Submersão que "não chega" (fundo acaba à frente, andou 0) se repete a cada ~11 s na beira (espera de 8 s funcionando); com armadura de Basilisco a bota fica grossa demais para a boca (só mordida) — ela agora mira a mão.

## 22/12 — Lote "Capacete do Blender" (modo sem aprovação; envio coberto por "qualquer permissão")
- Asset **90285725189151** (Model, Approved) = `export/aquatico_r3/Capacete_Aquatico.glb` (normais conferidas: 0 viradas). Registro: `export/aquatico_r3/upload.json`.
- Montagem: `Armaduras_Pantano/scripts/montar_capacete_aquatico.luau` → `RS.PelesArmaduras.Armaduras.aquatico_capacete` (solto + PACOTE), 9 malhas, Origem (0,0,0), cores lisas do Blender (metal escuro 50,56,46; bronze 149,134,97; vidro 89,153,124 a 0,45; brilho baixo por causa do Bloom). Rodar depois de `montar_no_studio.luau` (que recria a pasta).
- Play: bancada forma a malha no manequim (1/3, 2/3, 3/3); no fundo a malha aparece na cabeça; aro e rebites 149,134,97/50,56,46 com a de Crocodilo e 98,30,122 com a de Basilisco.
- Vídeo dos dois lotes: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/lotes_2212_tarde.mp4` (72,7 s; capítulos em `capitulos_lotes_2212.txt`). Codex vídeo 2/3: 1–3 "parece bom"; 4 "ajustar" (o visor fica encoberto: deitado de bruços, o rosto fica virado para o crocodilo) — fica para o usuário.
- **Place salvo v346 (volta v343).**

## 22/12 — Lote "Nascimento do filhote" (só teste, nada mudado; opinião do Codex sobre o vídeo favorável — não é aprovação; aguarda o usuário)
- Teste com servidor local + 1 jogador de teste (`ExecuteMultiplayerTestAsync(1)`, Player1, id -1, que JÁ tinha dados gravados; o "jogador novo" foi simulado zerando os dados só na sessão), roteiros temporários `TESTE_Ovo`/`TESTE_OvoCli` (apagados depois): marcador `NinhoCrocodiloPrimordial` só no Play (o place não tem ninho); o jogador -1 tinha crocodilo gravado de testes antigos, então o roteiro zerou `tem`/`ovo` só nesta sessão; guardas do ninho paradas.
- Resultado (log): "Player1 pegou o ovo" → `OvoCrocodilo=true` → chocar → `OvoCrocodiloAte` (10 s, "Chocando… 10…1") → "crocodilo de Player1 no mundo (Filhote)" → "nasceu o crocodilo de Player1"; Filhote escala 0,30, a 10 studs do dono, nivelado no chão plano (vídeo). Os 35,5° medidos no pivô são o eixo de referência do modelo (iguais em chão plano e na borda do ninho), não o corpo.
- Visto: se o jogador choca colado ao ninho, o filhote nasce em cima da borda do ninho (corpo acompanha a borda). Não mudado; no jogo o ovo vai ser chocado no Refúgio (decisão do usuário).
- Vídeo: capítulo 5 de `review/rpg_2112/video/lotes_2212_tarde.mp4` (105,5 s). Codex vídeo 1/3: "parece bom".
- **22/12: usuário aprovou os 5 itens do vídeo** ("Aprovo") — aviso do capacete, cores por armadura, bancada, capacete no fundo e nascimento do filhote. Lotes "Pontas soltas", "Capacete do Blender" e "Nascimento do filhote" APROVADOS pelo usuário.

## 22/12 — Lote "Acertos finos" (lista aprovada pelo usuário: "Pode seguir")
1. Visor: o vidro e a luz verde do capacete aquático brilham um pouco mais só debaixo d'água (pose do cavaleiro não muda) — decisão do usuário.
2. Agarrão que às vezes afunda a mão no chão: investigar; corrigir só se a causa for achada.
3. Filhote nasce num lugar livre ao lado do dono, nunca em cima do ninho ou de outro objeto.
Fim: vídeo com capítulos, salvar o place do Crocodilo e commit.
Resultado (22/12, aguarda o usuário; opinião do Codex não é aprovação):
1. Visor — `PelesArmaduras_Servidor` (793491618, solto + PACOTE): no fundo o vidro do capacete aquático vai a 125,205,165 / transparência 0,30, o respiro a 80,220,160, e uma PointLight verde (brilho 1,4, alcance 7, sem sombra) sai do vidro. Na bancada nada muda. Conferido no Play (peças com essas cores e a luz). Codex vídeo: "ajustar" — de frente aparece, de lado/de cima fica discreto.
2. Filhote — `NinhoCrocodilo_Servidor` (330557513, solto + PACOTE): `livre()` aceita só ponto com a caixa de 10×2,8×10 sem peças com colisão e longe do ninho (metade do tamanho dele + 5); tenta a 10 studs e depois a 14. O ninho é decoração sem colisão/consulta, por isso a 1ª versão (só a caixa) ainda nascia na borda (4,0 do centro). Final: chocando colado ao ninho (dono a 6,0 do centro), filhote a 11,7 do centro, 0 partes tocando o ninho. Codex vídeo: "parece bom".
3. Agarrão/mão no chão — 2 rodadas de 120 s logo após iniciar o Play, jogador na beira junto de um selvagem: o selvagem não agarrou o jogador (0 agarrões), então não reproduziu; sem causa achada, nada mudado. Codex vídeo: "não dá para ver" (só cartão).
- Teste do nascimento: 1 rodada caiu porque o DataStore do Roblox respondeu 503 e expulsou o jogador de teste; repetida.
- Vídeo: `review/rpg_2112/video/acertos_finos_2212.mp4` (50 s). **Place salvo v351 (volta v346).**
- **22/12: usuário aprovou o lote "Acertos finos"** ("aprovo") — visor com brilho, filhote longe do ninho, Agarrão investigado sem mudança.

## 22/12 — Lote "Crocodilo atualizado no rpg_roblox" (lista aprovada: "Pode seguir"; salvar: "Não salvar")
1. Levar ao `rpg_roblox` (Edit) as versões aprovadas de 10 scripts: PoderesTeste, IACrocodilo, EncaixeBoca, NinhoCrocodilo_Servidor, PelesArmaduras_Servidor/_Cliente/Config, CrocodiloFX_Cliente, SkinsCrocodilo_Cliente, MontariaCrocodilo_Cliente. `MissoesJogador_Cliente` fica como está (no jogo é a versão juntada com o Lobo, mais nova que a do pacote).
2. Capacete aquático de malha (`aquatico_capacete`).
3. Play de 1 jogador: sem erros, mergulho fundo num lago do mapa, bancada, nascimento do filhote.
4. Vídeo. Sem salvar o `rpg_roblox` (o chat do Lobo tem trabalho não salvo lá).
M0: `HttpService` recusa 127.0.0.1; a cópia vai por diferença de linhas, conferida por hash antes e depois.
- **Parado no meio (22/12):** com 7 de 10 scripts já trocados em Edit (EncaixeBoca 779817425, PelesArmaduras_Cliente 294224808, Config 280739518, Servidor 793491618, CrocodiloFX_Cliente 816454284, SkinsCrocodilo_Cliente 264225874, MontariaCrocodilo_Cliente 734695802; cada um conferido por hash), o `rpg_roblox` foi fechado no Studio — o processo continuou aberto e passou a mostrar outro chat no place `Testes-loboancestral`. Faltam NinhoCrocodilo_Servidor, IACrocodilo, PoderesTeste e o capacete de malha. Cópias dos 10 antes: `ServerStorage.Crocodilo_ANTES_rpg_2212`. Patches prontos (por diferença, com hash antes/depois) no scratchpad desta sessão (`rpgp/`). Aguarda o usuário.
- **Terminado em 22/12, 20h25 (sem salvar; aguarda o usuário).** O chat do Lobo fechou e reabriu o place com autorização do usuário; as 7 trocas estavam guardadas. Aplicados NinhoCrocodilo_Servidor 330557513, IACrocodilo 57397493, PoderesTeste 658437978 e `aquatico_capacete` (asset 90285725189151). Conferência final: 10/10 iguais ao repositório.
- **Play no `rpg_roblox` (1 jogador, 26 crocodilos, iPhone 16 emulado):** nenhum erro de script. Bancada: capacete em 3 toques (2 peles de Crocodilo + 1 de Basilisco), o aviso some. Mergulho no lago (4800, -1280): y 6,5 → −22,0 (28,5 studs), "Fundo do lago", ar 60 → 48,8, capacete no fundo, volta a 6,5 com NoFundo e ar limpos. Ovo no ninho: nasceu em 10,3 s, Filhote, a 11,7 do centro do ninho (raio 5,0) e 10,0 do dono; guardas paradas só para o teste; dados da gaveta _TESTE devolvidos.
- **Visto, não mudado:** o fundo do lago é quase preto (iluminação do mapa pela profundidade): mal se vê o crocodilo. 2 sons da ambientação dos biomas (71529789940414, 96905790908554) sem aprovação; não são do Crocodilo.
- **Não testado:** 2 jogadores, celular real, mordida em jogador de armadura e ninho com as guardas ativas no `rpg_roblox`.
- Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/croc_rpg_roblox_2212.mp4` (110 s).

## 22/12 — Lanterna no Capacete Aquático (pedido do usuário: "Adicione uma lanterna ao capacete aquatico")
- Acende sozinha no fundo (junto com o capacete) e aponta para onde o crocodilo vai; só luz, sem mudar ar, velocidade, dano nem a iluminação do mapa. Valores [PROVISÓRIO].
- **ENTREGUE 22/12 21h10, aguarda o usuário (nada salvo, sem commit).** 4 peças novas no molde (`aquatico_capacete_E6_*`: base, corpo, aro que segue a cor da armadura, lente) e `acenderLanterna` em `PelesArmaduras_Servidor` **200937747** (repositório = place do Crocodilo solto + PACOTE = `rpg_roblox`). SpotLight 12 / alcance 60 / 55°, luz em volta 4,5 / alcance 34, facho visível de 8 feixes finos.
- Eixo inclinado 48° na testa: medido no Play, com o cavaleiro deitado aponta 1,00 para a frente do crocodilo e 0,00 na vertical. Em pé, a lanterna fica virada para cima (só aparece assim na bancada).
- Play no `rpg_roblox` (lago 4800, -1280): acende no fundo, some na superfície, 0 erros de script. O corpo do crocodilo passa a ser visível; adiante a água segue escura e turva (partículas e exposição do `Ambiente_Biomas`, não mexido).
- Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/lanterna_2212.mp4`. Não testado: celular real e 2 jogadores.
- **r2 (22/12, pedido do usuário: "deve haver um botao para acender, e tres lanternas, fora que nao esta iluminando nada debaixo da agua"). A r1 foi reprovada.**
  - Causa: com a câmera na água, `Ambiente_Biomas` põe nuvens de partículas quase opacas, desfoque a partir de ~15 studs e escurece a imagem.
  - 3 lanternas (testa + dois lados, 28° para fora e para baixo; 10 peças novas no molde) e botão LANTERNA (toque; tecla L no PC), só no fundo; começa apagada e apaga ao subir. O servidor valida cavaleiro, fundo e capacete (`M.lanternaCmd`, atributo `LanternaAcesa`).
  - Acesa, a água "abre" só na tela de quem mergulha (partículas, desfoque e correção de cor); apagada, volta como era. `Ambiente_Biomas` não mudou.
  - Hashes (repositório = place do Crocodilo solto + PACOTE = `rpg_roblox`): PelesArmaduras_Servidor 51456236, PoderesTeste 731384183, MontariaCrocodilo_Cliente 145179820.
  - Play no `rpg_roblox`: na superfície o pedido é recusado e o botão some; 3 toques = acesa, apagada, acesa; L funciona; 3/3 lanternas; efeitos do mapa voltam ao apagar e ao subir; 0 erros de script. Não testado: celular real, 2 jogadores.
  - Vídeo: `review/rpg_2112/video/lanterna_r2_2212.mp4`. Nada salvo, sem commit; aguarda o usuário.
- **r3 (22/12, pedido do usuário: "deixa ela iluminando somente a frente, sem iliminar o chao ou os lados, para dar mais um medo e terror").**
  - As 3 lanternas ficam paralelas, 6° acima da frente, cone 10, sem luz em volta. Com ela acesa, a luz do ambiente some só na tela do mergulhador conforme desce (raso quase nada; a partir de ~14 studs, breu) e volta ao apagar ou subir.
  - O mapa reescreve a luz ~19x por segundo; a resposta é na hora da mudança: 1.543 quadros escuros e 1 claro (o do acender). Com RenderStep eram 36 claros em 214 (piscava).
  - Resta uma mancha fraca no chão, longe, onde o facho encontra o fundo. O corpo do crocodilo quase não aparece com a lanterna acesa.
  - Hashes: PelesArmaduras_Servidor 174983179, PoderesTeste 731384183, MontariaCrocodilo_Cliente 301872668 (repositório = os dois places). 0 erros no Play do `rpg_roblox`.
  - Vídeo: `review/rpg_2112/video/lanterna_r3_2212.mp4`. Opiniões de vídeo do Codex esgotadas neste lote (3/3). Nada salvo, sem commit; aguarda o usuário.
- **r4 (22/12, usuário reprovou a r3: "agora não dá pra ver nada").** Penumbra no lugar do breu (ambiente 104,118,100; brilho 1; exposição 0,45) e cone 34; continua sem luz em volta. PelesArmaduras_Servidor 173106834, MontariaCrocodilo_Cliente 162588063 (repositório = os dois places). Play no `rpg_roblox`: 0 erros; chão, paredes e crocodilo visíveis. Aguarda o usuário; nada salvo, sem commit.

## 26/12/2026 — Lote "Ninho e Refúgio" no rpg_roblox (ordem do usuário: "faca o ninhk dos lobos dos crocodilos e dos dragoes, mantendo dificuldade como um requisito"; modo sem aprovação) — ENTREGUE, sem salvar
- **Pegar o ovo:** segurar 3 s a menos de 10 studs; as guardas saem da água e atacam já a 45 studs; o alarme chama reforço (mordida 19). O ovo só é seu a 270 studs do ninho; quem cai antes perde. O ninho volta depois de ~33 min.
- **Refúgio:** o ovo vai nas costas e é posto no ninho de barro do lago, que só existe com o Pântano do Refúgio aberto (história "Águas Alteradas"). Choca em 10 min (`chocarSeg` 600) e o filhote nasce ao lado. O capim em volta virou barro, para o ninho aparecer.
- **Agarrão em lobo pequeno** (Filhote e Jovem), como decidido; o adulto só leva mordida.
- Montado, o contador de moedas some da tela.
- **Testado:** roubo com o comando real (vida 600 → 438 em 16 s de fuga), ninho no Refúgio e nascimento 2x, barro pelo script instalado, Jovem preso na boca, montar, andar, Cauda e descer. 0 erro. **Não testado:** Filhote de lobo preso, 2 jogadores, celular real.
- Volta: `ServerStorage.Croc_ANTES_2612`. Vídeo: `review/rpg_2112/video/animais_2612.mp4`. Números PROVISÓRIOS.
