# Dragão Glacial (Gelo) — ficha do subchat

Criatura **domesticável** da **Tundra Congelada**. Pertence à espécie-base **Dragão**, que tem três formas regionais:
- Dragão das Montanhas (Fogo), com subchat próprio;
- Dragão Glacial (este subchat);
- Dragão Sombrio (Sombra), com subchat próprio.

O Lobo Ártico é a outra criatura domesticável da Tundra.

Fontes oficiais:
- `RPG_02_Criaturas_Elementos_e_Poderes_ATUALIZADO`: topo "ATUALIZAÇÃO OFICIAL 30/10/2026" (linha 11), revisões de 30/10 (linhas 341–342 e 385) e padrões visuais (linhas 1129–1132);
- `RPG_01_Mundo_e_Sistemas_ATUALIZADO`, linha 11.

O kit de Gelo foi **definido pelo usuário em 02/11/2026**; ele não aparece nos .docx. A ATUALIZAÇÃO OFICIAL de 30/10 prevalece sobre as tabelas históricas (afinidades Gelo/Água/Ar, fusões, "Domínio").

Regras de convivência: `DOCS/ORGANIZACAO-CHATS.md`. O Studio é usado por um chat por vez (`DOCS/estado/studio-em-uso.md`).

Esta ficha foi criada em 03/11/2026, só com leitura. Nada foi alterado no Studio, em `src/` nem em arquivos compartilhados.

O histórico detalhado (não duplicado aqui) está em `DOCS/estado/dragao-2026-10-30.md`, nas seções do Glacial:
- U–AE, AG–AN, AP–AX: modelo, rig, Studio, certificação, kit, VFX, áudio;
- AF (sistema universal), BB, BE e "BF 03/11" (rugidos), compartilhadas com o Fogo.

Ver também `DOCS/SISTEMA-ANIMACAO-DRAGOES.md`. Em 29/10, o "Silverwing_Glacial" de `dragao-modelos-animacao.md` era **outro modelo** (o Silverwing ajustado). Ele não é o Glacial atual.

## 1. Regras oficiais

| Item | Valor | Status |
|---|---|---|
| Elemento | **Gelo, exclusivo.** Não desbloqueia outro elemento, não alterna e não faz fusões | [OFICIAL 30/10] |
| Papel regional | "Controle de terreno PARA ATACAR" (controle ofensivo); especialista em ofensiva aérea e campo aberto, como toda a espécie | [OFICIAL] |
| Corpo | Quadrúpede com duas asas independentes | [OFICIAL] |
| Vulnerabilidades | O porte dificulta manobras em espaço fechado; o voo consome energia | [OFICIAL] |
| Montaria | Desde o **Adulto**; o voo montado depende da missão de desbloqueio | [OFICIAL] |
| Padrões visuais | **Branco Glacial**, **Azul da Geada**, **Cinza da Nevasca** (Etapa 23), só cosméticos | [OFICIAL] |
| Escala 18–24 studs (adulto) | Escala narrativa histórica; não substitui as medidas técnicas do modelo | [OFICIAL] |
| Tabelas de atributos/velocidades (RPG_02, linhas ~1275–1640) | Escala preliminar | [PROPOSTA — exige aprovação] |
| Números (dano, recarga, energia, voo, arreios) | — | [PENDENTE]; os do código são NAO_APROVADO |

### Kit de Gelo (definido pelo usuário em 02/11/2026; números NAO_APROVADO)

Ativas, pelos slots das teclas 1–4. `ConfigCombate.kitForma.Glacial` traduz os ids dos slots do Fogo para a habilidade real:
1. **Sopro Glacial**: jato contínuo enquanto o comando é segurado, com mira viva no cursor.
2. **Rajadas de Gelo**: ocupa o lugar da investida. São projéteis precisos, com mais dano e mais difíceis de acertar.
3. **Zero Absoluto**: onda em área que deixa o chão congelado.
4. **Nevasca Ancestral** (ultimate): o dragão sobe e ruge, o corpo INTEIRO fica azul brilhante e uma tempestade de fragmentos atinge a área.

Passivas:
- **Sangue Glacial**: identidade fria. Dá resistência a Gelo e imunidade ao Frostbite; em combate, olhos e boca brilham frios.
- **Frostbite**: acúmulo progressivo que causa lentidão e vulnerabilidade e, em 100, congela o alvo.

Ficam **fora dos slots** os básicos garra, mordida e mordida aérea, além do rugido (T).

Não usar no Glacial: nada do kit de Fogo (Sopro Dracônico, Arremetida, Tempestade, Coração Infernal, Burning, Sangue de Magma) nem o rugido "Creature Roar" do Montanhas.

## 2. O que já foi feito

Todos os valores numéricos no código são **calibração de teste (NAO_APROVADO)**.

Lugar de teste: `Teste-animacoes_CR.rbxl`. O usuário salvou o arquivo em 31/10. Tudo o que foi feito de 01 a 03/11 só existe na sessão aberta e depende de Ctrl+S (ver §5).

O mapa principal da Tundra não recebeu o dragão.

### 2.1 Modelo — linhagem (`BLENDER/Criaturas/Teste_IA/dragao_gelo/`)

| Versão | Script | Mudança principal | Commit |
|---|---|---|---|
| v1–v4 | `criar_glacial_ref.py` | Base procedural com as MESMAS articulações do CR_Dragao; referência `ref/ref_glacial.png` | 0d98c14 |
| v6, v7 | `criar_glacial_ref.py` | Rosto, olhos, chifres cristalinos, escamas em camadas, membrana com veios | 500c748, 689c403 |
| e2 | `criar_glacial_esguio.py` | Corpo esguio fiel à referência, pescoço em S, cauda chicote, azul-pó | c54b646 |
| r1, r2 | `criar_glacial_refinado.py` | Coroa em leque, babado, pescoço oval, membrana recortada | 280f707, acac1f9 |
| r3 | `criar_glacial_r3.py` | Boca real (grupo `GL_Mandibula`), chifres ramificados, 3 dedos e 3 garras; `teste_poses_r3.py` | 146601d |
| r4 | `criar_glacial_r4.py` | Silhueta esguia; primeira LOW, rig e clipes ("APROVO") | 8f20a4a, e428c00 |
| r5–r7 | `criar_glacial_r5/6/7.py` | Corpo mais grosso; pescoço unido ao peito em rampa; pernas iguais | 7f3b597, 97d824d, 512fbc1, 71eb722 |
| r8 | `criar_glacial_r8.py` | Boca como bolsa contínua, cabeça densa na LOW, bake sem preto, rugido padrão v2 | 7f866ac |
| **r9** | `criar_glacial_r9.py` | **Corpo único** (pernas e pescoço fundidos ao tronco). **Base atual (decisão do usuário)** | 1410bbf |

Pipeline do r9, do master até o GLB:
1. Master `review/r9/GL_Dragao_master.blend`.
2. `low_glacial.py` → `low/` (Decimate simétrico com a cabeça protegida; UV única; bake em 2048).
3. `rig_glacial.py` → `rig/GL_Dragao_M2M.blend`.
   - Esqueleto Silverwing de 100 ossos, com os mesmos nomes; K = 0,744 e DY = −0,339, como no CR.
   - A cabeça leva o OFF; `spine_2..4` acompanham o pescoço em S; a cauda vai até 2,28.
   - `mouth_lower` só pesa dentro do grupo `GL_Mandibula`.
4. Membrana: `dragao_novo/repesar_membrana.py` e `prender_borda_ataque.py`.
5. Export: `exportar_glacial.py` → `final/GL_Dragao_Roblox.glb`, idêntico a `GL_Dragao_Glacial_r9.glb` (6,1 MB).
   - Malhas: Corpo 15.475, Asas 4.974 e Detalhes 16.068 tris (todas ≤ 20k).
   - Texturas de 1024; ORM explícito, sem metal.

No Studio:
- `workspace.Glacial` (montável), criado com `V14/ia/studio_montar_glacial.luau`. Escala 17,5 e pivô nos pés.
  - Atributos: `FormaRegional=Glacial`, `ElementoNato=Gelo`, `PastaAnimacoes=Glacial`, `PerfilMovimento=Silverwing`, `MixVerticalParado`.
  - As malhas foram renomeadas para Corpo, Asas e Detalhes.
  - O MetalnessMap foi removido das SurfaceAppearance, e o corpo e as asas receberam um tom leve contra o bloom.
- `workspace.Glacial_Guardiao` (selvagem): cópia do Glacial, sem prompt de montar e com `TomVoz` 0,8.
- Uma segunda importação extra ficou em `ServerStorage.Dragoes_Retirados.Import_Glacial_extra_*`.

Saídas antigas: `low_r4/7/8`, `rig_r4/7/8`, `final_r4/7/8`, todas fora do git.

### 2.2 Rig, clipes e animação

Os clipes saem do gerador compartilhado `meshy/anim_silverwing.py` (**arquivo compartilhado**). A personalidade do Glacial está em `dragao_gelo/env_clipes_glacial.sh`, que parte do env do CR e muda:
- `NECK_BASE=0` (pescoço já erguido) e `P_ERGUIDA` (sentado: recua 30, ergue 54);
- `AMP 2,0`, `NB_VOO/NB_PAIRAR 3`;
- `ROAR_ESTILO=gelo` e `CABECA_RUGIDO=gelo`;
- **`ASAS_ARMADAS=1`**, porque o usuário disse "não quero ele em nenhuma animação com as asas dobradas";
- `AG_DEITADO 0,235`, `ASA_GOLPE 0,35` e `T_VOO 3,6` (batida de 1,2 s, mais lenta que a do Fogo);
- `P_DESCANSO`/`ALVO_DESCANSO`: no descanso as asas ficam baixas, quase no chão;
- **`AMP_ASA=1.18` + `OMBRO_FIXO=1`**: a asa fica presa ao corpo no voo. O arquivo ainda tem a linha antiga `AMP_ASA=0.7`, mas ela é sobrescrita logo abaixo.

Ponte JSON → Studio:
- `meshy/exportar_clipes_json.py` com `PREFIXO_SAIDA=Glacial_` grava em `V14/ia/anim_json_glacial/`, que fica fora do git e é servida em `http://127.0.0.1:8766/`.
- `V14/ia/montar_kfs_json_glacial.luau` monta em `ReplicatedStorage.Animacoes_Glacial`, com Apelidos próprios. As versões antigas ficam em `Anteriores`.
- Situação atual: 93 ações no rig e **80 clipes montados no Studio**.

Repertório:
- **Locomoção:** Parado, Andar, Correr, Parada, Curva_E/D, Giro_E/D, Decolagem, Voo, Voo_Rapido, Pairar, Subida, Descida, Planeio, Mergulho/Mergulho_Saida, Curva_Aerea, Pouso.
- **Posturas:** Sentar/Sentado/Levantar_Sentado, Deitar/Deitado_Acordado, Adormecer/Dormir/Acordar, Abaixar/Abaixado/Levantar, Espreguicar.
- **Comportamento:** Observar, Farejar, Reagir, Alerta, Intimidar, Curiosidade, Beber(_Loop), Comer(_Mastigar), Preparar_Combate.
- **Combate e dano:** Ataque_Mordida, Garra_E/D, Cauda, Mordida_Aerea, Dano_Leve/Forte(+_Ar).
- **Rugidos:** Rugido_Combate(+_Camada), Rugido_Territorial, Ninho_Ameaca.
- **Kit:** Sopro_Glacial_Inicio/Loop/Fim, Rajadas_Gelo, Zero_Absoluto, Nevasca_Ancestral, cada um com `_Camada` (versão no ar), mais 12 clipes `_Sup` do sopro.
- **Genéricos:** `Hab_*` (só movimento), ainda sem uso.

Clipes `_Sup` do sopro:
- Têm peso só em pescoço, cabeça e mandíbula, para o dragão soprar andando ou voando com patas e asas seguindo a locomoção.
- Quem os cria é `V14/ia/patch_sopro_em_movimento.luau`. **Remontar os clipes de sopro exige rodar esse patch de novo.**

Certificação de 02/11 (seção AP):
- Patinação, laços, cauda e asas no chão foram corrigidos e medidos. Ferramentas: `auditar_clipes.py`, `diag_contato.py`, `meshy/qa_silverwing.py` e `medir_costura_asa.py`.
- Andar e Correr foram aprovados; a tabela completa APROVADA/CORRIGIDA/NÃO TESTADA está na seção AP.

Camada do cliente: `MovimentoVivo_Cliente`, com olhar `AlvoOlhar`.

Principais commits: e428c00, 17afc5c, 690ccfe, d76f774, b5da2c8, 2ac328c, a49bddc, 07661e0, 19fdf31.

### 2.3 Kit de Gelo (código em `src/`, aplicado no Studio; seção AQ)

`ServerScriptService/Combate_Dragao/ConfigCombate` (**compartilhado**) tem `kitForma.Glacial` e os números do Gelo.

`Combate_Dragao/Passivas.luau`:
- **Frostbite:**
  - O acúmulo vai de 0 a 100 por alvo: básicos 10, Sopro 6 por tick, Rajadas 24, Zero 50 mais 6 da zona a cada 0,5 s, Nevasca 30 por onda.
  - Dá lentidão de até 55% e vulnerabilidade de até +25%.
  - Em 100, o alvo **congela por 1,4 s** e volta a 45; depois disso acumula a 40% por 4 s.
  - Sem novos acertos, cai 12 por segundo a partir de 2 s.
- **Sangue Glacial:**
  - Resistência de 30% a Gelo e imunidade ao Frostbite.
  - Em combate (até 6 s depois de atacar), olhos e boca brilham e sai névoa da boca (atributo `SangueGlacialFim`, só visual).

`Combate_Dragao/Nucleo.luau` (PATCH_KIT_GELO; funções `_SoproGlacial`, `_Rajadas`, `_ZeroAbsoluto`, `_Nevasca`):
- **Sopro:** 6 de dano por tick de 0,3 s, cone do pescoço.
- **Rajadas:** 4 lanças (0,72 a 1,80 s), a 240 studs/s, alcance 230, 22 de dano por acerto; cada lança usa a mira do momento.
- **Zero Absoluto:** descarga em 1,06 s; onda de 64 studs (24 de dano, Frostbite 50) e zona congelada de 52 studs por 4 s.
- **Nevasca:** `CorpoElevado`; no solo sobe 26 studs e no ar ganha 14; rugido em 1,75 s; 4 ondas de raio 95 com linha de visão, de 30 e 16,5 de dano.

Rig antes do kit: `rig/GL_Dragao_M2M_antes_kit_gelo.blend`.

Montaria e HUD:
- O atributo `HabilidadesForma` controla slots e teclas (`patch_hud_habilidades_forma.luau`).
- O HUD mostra os nomes das habilidades da forma e uma barra de energia azul.
- Os poderes no chão seguram o corpo; a Nevasca no ar suspende o voo enquanto dura.

Commit: 43a9928. O código está espelhado em `src/` (9 scripts, com o mesmo tamanho em bytes do Studio).

### 2.4 VFX (seções AV e AW)

`ReplicatedStorage/Combate_Dragoes/VFXGelo.luau` está na **v2**. A v1 ficou em `V14/ia/vfx_gelo_v1.luau` (não rastreada) e em `ServerStorage.Backup_VFXGelo_v1_2026-11-02`.
- Texturas próprias geradas por código: `V14/vfx/gerar_texturas_gelo.py`, saída em `V14/ia/vfx_gelo_tex`.
- **Sopro:** feixes translúcidos com fios, névoa que cai, lascas; no impacto, geada e cristais.
- **Rajadas:** lança sólida de vidro-gelo girando, com rastro; estilhaços reais no impacto.
- **Zero:** frente de congelamento com disco, geada e 22 veios; cristais só depois que a frente passa; derrete no fim.
- **Nevasca:** corpo azul com preenchimento e contorno; fragmentos grandes e luminosos (5–14 studs) durante toda a descarga; pulsos em cascas ForceField.
- **Frostbite** aparece no alvo como névoa e tom azul crescentes, crosta de gelo ao congelar e estilhaço ao soltar.
- `VFXCombate` repassa os eventos de Gelo para o `VFXGelo`. Sem elemento, a forma usa o perfil "Neutro", sem fogo (`patch_vfx_neutro.luau`).

Commits: b97a3b6, d7c9c4d, 8e5205c.

### 2.5 Sons e rugidos (seções AX, BB, BE e BF 03/11)

O áudio usa **só a biblioteca Pro Sound Effects**. São 52 ids conferidos.

Identidade sonora:
- voz de felino grande, grave e cansado (Lion Roar pitched down, Lion Growls);
- gelo com som de vidro real;
- asas de membrana pesada;
- passos de neve compacta com garras e baque.

Módulos:
- `ReplicatedStorage/Combate_Dragoes/SonsGelo.luau` (**compartilhado**: o `SonsFogo` usa o mixer dele):
  - mixer 3D, limite de 26 sons globais e 7 por pai, com prioridades;
  - laços com fade e token por poder;
  - envelope natural do rugido (PATCH_RUGIDO_NATURAL);
  - pool de Sound "aquecido" (PATCH_RUGIDO_SEM_ATRASO).
- `SonsConfig.formas.Glacial` e `SonsDragao_Cliente` (**compartilhados**):
  - vozes por comportamento e rugido de combate próprio;
  - vento do voo pela velocidade;
  - pouso com batida e baque;
  - `TomVoz` (0,8 no guardião);
  - `inicioAudivel` por arquivo.

Rugidos do Glacial:
- **Clipes:** Rugido_Combate(+_Camada), Rugido_Territorial e Ninho_Ameaca foram regerados em 03/11 com cabeça "gelo". No combate, a virada é lenta e deliberada, com o queixo recolhido; no territorial, a cabeça faz um arco contínuo; no ninho, uma varredura e um avanço firme.
- **Emissão:** no rugido de combate, sai em 0,72.
- **Ninho:** usa `rugidoAmeaca` = 9116303194 (Snarl Growl 1).
- **Sincronia medida** (boca a 50% × som a 15%): combate +0,05, territorial −0,18, ninho −0,07/+0,43.

Commits: 4c6df1e, b110aaf, 5f3833c, 9c78322. O backup do rig antes desta rodada é `GL_Dragao_M2M_antes_cabeca_rugidos.blend`.

### 2.6 IA selvagem (guardião de ninho)

- Usa o mesmo `IA_Dragao` do Fogo (Cerebro, Locomotor, Territorio, Config), o `EstadosDragao` (**compartilhado**) e os patches universais.
- **Ninho:** `Laboratorio_IA.Ninho_Glacial` em (150, 2, 300), criado com `V14/ia/studio_glacial_guardiao.luau`.
- **Comportamento visto em Play:**
  - ReturnHome em voo, Wander com Curva_Aerea;
  - DefendNest com giro, Ninho_Ameaca com `AlvoOlhar`, Preparar_Combate, Attack com garra;
  - AirCombat;
  - incapacitado → Deitar → Deitado_Acordado;
  - Nevasca e Zero usados contra NPCs; dois Glaciais soando juntos.
- **Limitação:** o Frostbite não deixa os guardiões-dragão mais lentos (a IA não tem esse hook).

### 2.7 Montaria e voo

- Usa o `Montaria_Dragao_Servidor` + `ConfigMontaria` + `Montaria_Cliente` compartilhados com o Fogo. O servidor é autoritativo: o cliente só manda a intenção.
- Qualquer Model com `FormaRegional` é registrado; o estágio Adulto dispensa `formasGrandes`.
- **Testado montado:**
  - andar a 10 studs/s e correr a 22 studs/s;
  - decolar, subir com E e descer com Q (mistura Subida/Descida parado no ar, `patch_mix_vertical_parado.luau`);
  - voo a 34 studs/s, depois pairar e pousar com contato automático.
- No lugar de teste, `Teste_Montaria_Dono` dá o Glacial ao primeiro jogador (**só teste**). O voo sem missão usa `ServerStorage.ConfigDev_Montaria`.

## 3. Backups

- **Blender (rig)**, em `dragao_gelo/rig/`, ficam as cópias `GL_Dragao_M2M_antes_*.blend`:
  - certificacao, kit_gelo, asas_armadas, asas_fora, ombro_fixo, cabeca_rugidos;
  - além delas, `GL_Dragao_M2M_sem_clipes.blend`.
  - Os backups de rodadas antigas (`antes_membrana`, `antes_universal`) foram feitos sobre o rig r4/r7 e estão em `rig_r4/7/8`.
- **Modelos e GLB:** os masters `review/rN/`; as gerações antigas em `final_r4/7/8`, `low_r4/7/8` e `rig_r4/7/8`.
- **JSON dos clipes:** `V14/ia/anim_json_glacial_antes_certificacao/`.
- **Studio, ServerStorage:**
  - `Backup_HUD_Forma_2026-11-01`, `Backup_Glacial_SurfaceAppearance`, `Backup_VFX_Neutro_2026-11-02`;
  - `Backup_Sons_Voz_2026-11-02`, `Backup_Mix_Vertical_2026-11-02`, `Backup_Kit_Gelo_2026-11-02`;
  - `Backup_Sopro_Movimento_2026-11-02`, `Backup_VFXGelo_v1_2026-11-02`, `Backup_Audio_Gelo_2026-11-02`;
  - `Backup_Rugido_Natural_2026-11-02`, `Backup_Rugido_Sem_Atraso_2026-11-02`, `Backup_Cabeca_Rugidos_2026-11-03`;
  - `Backup_Animacao_Universal_2026-11-01`, `Dragoes_Retirados.Import_Glacial_extra_*`;
  - clipes antigos em `Animacoes_Glacial.Anteriores`.
- **Git:** histórico local em `main`, sem remoto. A pasta `dragao_gelo/review/` (pranchas, certificação, vídeos) fica **fora do git**.
- **Pastas não rastreadas:** `V14/ia/cabrug/`, `ruglimpo/`, `rugsematraso/` e `vfx_gelo_v1.luau` são cópias anteriores aos patches de rugido e de VFX. Esta ficha não as tocou.

## 4. Testes já feitos (Play no Studio, 1 cliente)

- **Locomoção e posturas:**
  - Idle, Sentado, Deitado_Acordado;
  - andar e correr sem patinação (residual ≤ 0,7 stud por apoio);
  - decolar, voo, pairar, E/Q, pouso;
  - asa presa ao flanco no voo (costura ≤ 0,84 stud).
- **Kit** (bonecos R15 de 1000 de vida):
  - Sopro: 1000 → 893, Frostbite 96, velocidade de 16 para 7,6;
  - Rajadas: 4 de 4 lanças no alvo mirado, vizinhos intactos;
  - Zero: 3 de 3 bonecos na onda, zona funcionando;
  - Nevasca: no solo, +26,8 studs e volta a 0, congelamento de 1,4 s; no ar, +14 studs e estável.
- **Som** (registro de cada Sound criado):
  - laços do sopro sem reinício, cancelados limpos quando o dragão é incapacitado;
  - 4 disparos das Rajadas sincronizados;
  - fases do Zero e da Nevasca nos tempos certos;
  - Frostbite, congelamento e quebra;
  - pico de 20 sons simultâneos (limite 26).
- **IA:** defesa do ninho, combate aéreo, incapacitação, uso de Nevasca e Zero.
- **Rugidos:** sincronia boca × som medida (§2.5); um som por rugido.
- **Console:** nenhum erro de script.

## 5. Pendências abertas

- **Som de passo por tipo de solo — pedido do usuário (10/12/2026), para o próximo lote.** "Deve ter som de passo a cada tipo de solo", em todas as criaturas; recado recebido pelo chat do Lobo Ancestral. **Feito em 28/12/2026** no rpg_roblox (sem salvar), em `SonsDragao_Cliente`; volume ainda não julgado pelo usuário. Guia: `DOCS/PASSOS-POR-SOLO.md`. Estilo aprovado: baixo e calmo.
  - No Glacial: só com as patas no chão, tom mais grave pelo porte e medidas de pata próprias.
  - Hoje o Glacial já tem passo fixo de neve em `SonsDragao_Cliente`/`SonsConfig` (compartilhados): mexer neles exige combinar antes com o usuário.
- **Salvar o Studio (Ctrl+S).** Todo o trabalho de 01 a 03/11 do Glacial no Studio depende disso: modelo, clipes, kit, VFX, áudio e rugidos.
- **Balanceamento:** todos os números do kit estão NAO_APROVADO.
- **Lentidão do Frostbite na IA dos dragões:** hoje o efeito é só vulnerabilidade e visual.
- **Áudio de ouvido:** aprovação do usuário (as ferramentas não captam áudio).
  - Não verificados: beber, comer, sono, despertar, farejar e rugido de combate pela tecla.
- **Testes ainda não feitos:**
  - multiplayer real com 2+ clientes (PvP e replicação), FPS em celular, gamepad e toque;
  - no jogo: Planeio, Voo_Rapido, Mergulho e Mergulho_Saida; Beber e Comer (o lugar de teste não tem água); vários clipes de comportamento e de ataque nesta versão;
  - rugido da Nevasca, que não foi amostrado sozinho.
- **Mergulho e clipes genéricos:** `Mergulho_Saida` não está ligado à montaria; os `Hab_*` continuam sem uso.
  - `Hab_Area` afunda no chão; usado, exige erguer o corpo.
- **Rig:**
  - sem pálpebras, então o dragão não pisca;
  - língua e garganta não se mexem no rugido.
  - A costura da asa fica 100% colada só com repeso da raiz e reimportação.
- **Publicação:** KeyframeSequence só toca no Studio. Para o jogo publicado, os clipes precisam virar Animation (o usuário publica).
- **Padrões visuais:** os 3 oficiais (Branco Glacial, Azul da Geada, Cinza da Nevasca) não foram produzidos; o modelo atual é azul-pó.
- **Estágios de vida:** ovo, bebê, jovem, pré-adulto e ancião não têm modelo.
- **Integração com o mapa real da Tundra:** não feita, e várias partes ainda não têm regra ou estão fora deste laboratório.
  - Faltam ninhos reais, nevasca e passagens estreitas, e o streaming.
  - Também não existem reaparecimento de ninhos, ovo → inventário, DataStore e loot do guardião.

## 6. Próximos passos sugeridos (aguardando aprovação)

1. Usuário salva o Studio com Ctrl+S, com nome definitivo. Isso protege todo o Glacial de 01 a 03/11.
2. Aprovação de ouvido e visual dos rugidos novos e da mixagem do kit; ajustes finos se pedidos.
3. Teste multiplayer (Team Test com 2 clientes) e medição de FPS em qualidade baixa ou celular com a Nevasca, que é o pico de VFX e som.
4. Lentidão do Frostbite também na IA dos dragões selvagens. Exige mexer no `Cerebro`/Locomotor, que são compartilhados: combinar antes com o usuário.
5. Ligar `Mergulho_Saida` e conferir no jogo Planeio, Voo_Rapido e Mergulho.
6. Planejar os 3 padrões visuais oficiais sobre o mesmo rig.

Antes de qualquer item que use o Studio, conferir `DOCS/estado/studio-em-uso.md`.

Mudanças nos arquivos compartilhados só combinando com o usuário:
- `anim_silverwing.py`;
- `SonsConfig`, `SonsDragao_Cliente`, `SonsGelo`;
- `ConfigCombate`, `EstadosDragao`, `Cerebro`.

O Dragão das Montanhas não pode mudar por causa do Glacial.
