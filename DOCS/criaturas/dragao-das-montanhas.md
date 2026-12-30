# Dragão das Montanhas (Fogo) — ficha do subchat

Criatura **domesticável** das **Montanhas Altas**. Espécie-base **Dragão**, que tem três formas regionais: Dragão das Montanhas (este subchat), Dragão Glacial (Tundra, subchat próprio) e Dragão Sombrio (Terras Corrompidas, subchat próprio). A Wyvern é **outra espécie** (subchat próprio nas Montanhas).

Fontes oficiais: `RPG_02_Criaturas_Elementos_e_Poderes_ATUALIZADO` (topo "ATUALIZAÇÃO OFICIAL 30/10/2026", linhas 11–20, e revisões de 30/10 nas linhas 37, 341–342, 385) e `RPG_01_Mundo_e_Sistemas_ATUALIZADO` (ninhos, §8). A **ATUALIZAÇÃO OFICIAL de 30/10/2026** prevalece sobre tabelas históricas (Fogo/Terra/Raio/Ar, Ruptura Vulcânica, Domínio Dracônico, fusões).

Regras de convivência: `DOCS/ORGANIZACAO-CHATS.md`. Studio um chat por vez (`DOCS/estado/studio-em-uso.md`).

Ficha criada em 03/11/2026, só com leitura. Nada foi alterado no Studio, em `src/` nem em arquivos compartilhados. Histórico detalhado (não duplicado aqui): `DOCS/estado/dragao-modelos-animacao.md` (até 29/10), `DOCS/estado/dragao-ia-combate-montaria.md` (até 29/10), `DOCS/estado/dragao-2026-10-30.md` (30/10 em diante; seções do Fogo: A–T, AF, AO, AS, AY–BE e "BF 03/11"), `DOCS/SISTEMA-ANIMACAO-DRAGOES.md`.

## 1. Regras oficiais

| Item | Valor | Status |
|---|---|---|
| Elemento | **Fogo, exclusivo.** Não desbloqueia outro elemento, não alterna, não faz fusões | [OFICIAL 30/10] |
| Perfil | Mais resistência RELATIVA entre os Dragões, mas continua ofensivo; especialista em ofensiva aérea e campo aberto | [OFICIAL] |
| Corpo | Quadrúpede com duas asas independentes | [OFICIAL] |
| Vulnerabilidades | Porte dificulta manobras em espaço fechado; voo consome energia | [OFICIAL] |
| Montaria | Desde o **Adulto**; voo montado condicionado à missão de desbloqueio | [OFICIAL] |
| Escala | 18–24 studs (adulto) é escala narrativa histórica; não substitui as medidas técnicas do modelo atual | [OFICIAL] |
| Padrões visuais | **Basalto Cinzento**, **Cobre das Alturas**, **Verde da Montanha** (Etapa 23), só cosméticos | [OFICIAL] |
| Ninhos | Poucos, por número de jogadores; reaparecem em 30–60 min longe do anterior; achados por pistas naturais; o primeiro a coletar ganha o ovo; guardião adulto não é capturável | [OFICIAL] (faixas por jogador são [PROPOSTA]) |
| Números (dano, recarga, energia, voo, arreios, estatísticas) | — | [PENDENTE] |

### 4 ativas

1. **Sopro Dracônico** — jato CONTÍNUO só de fogo, pela boca; dura enquanto o comando é mantido e há energia (consumo, interrupção, recarga); mira livre nos limites anatômicos; combustão, brasas, calor, impacto ígneo.
2. **Arremetida Dracônica** — aceleração física natural no solo ou no voo, com chamas e impacto; não é teleporte/step. **Atualização do usuário de 02/11:** 5 s de velocidade extraordinária (o jogador dirige) e, ao contato com inimigo válido, UMA mordida devastadora por ativação (com Burning).
3. **Tempestade de Asas** — no solo, eleva-se e bate as asas repetidamente; no ar, bate direto. Ondas de pressão e vento quente levantam brasas, poeira e rochas **de superfícies próximas** (nunca rochas no ar sem superfície), causam dano e empurram.
4. **Coração Infernal** — concentra energia e EXPELE PELA BOCA uma lâmina flamejante que GIRA AO REDOR DO CORPO; solo ou ar; hitbox acompanha a lâmina (não é explosão circular). Duração, giros, raio e dano [PENDENTE].

### 2 passivas

- **A. Sangue de Magma** — resistência a dano de Fogo; ao sofrer dano significativo, reforço ofensivo temporário. Percentuais, limiar, duração e intervalo [PENDENTE].
- **B. Burning** — ataques ofensivos queimam o alvo (dano ao longo do tempo). Duração, dano, stacks, imunidades e limites PvP [PENDENTE].

Básicos fora dos slots: **garra, mordida e mordida aérea**. Fora do kit (não usar): Ruptura Vulcânica, Domínio Dracônico, Terra/Ar/Raio.

## 2. O que já foi feito

Todos os valores numéricos no código são **calibração de teste (NAO_APROVADO)**. Lugar de teste: `Teste-animacoes_CR.rbxl` (salvo pelo usuário em 31/10; as mudanças de 01–03/11 aguardam Ctrl+S, ver §5). O mapa principal não recebeu o dragão.

### 2.1 Modelo — linhagem

| Fase | O que foi | Situação |
|---|---|---|
| Testes IA 3D (28/10) | Hunyuan/TRELLIS, V6–V13 | Descartados; movidos para `Downloads\RPG_Arquivo_Morto_2026-10-30` |
| V14 (28/10) | Malha Meshy 1,08 M tris, rig, clipes, IA/combate/montaria originais | Modelo arquivado; **código V14 (`V14/ia`, `combate`, `montaria`, `vfx`) continua a base** |
| Silverwing Drake3→5 (29–30/10) | Meshy em pose neutra + esqueleto CC0 Mesh2Motion (100 ossos) | **O esqueleto e o gerador de clipes vieram daqui.** `meshy/saida_drake5/Silverwing_M2M.blend` é a base de rig das 3 formas |
| **CR_Dragao** (30/10 →) | Dragão vermelho, ventre marfim, coroa de chifres marfim; modelado por código | **Modelo atual do Fogo** |

**CR_Dragao** (`BLENDER/Criaturas/Teste_IA/dragao_novo/`):
- Conceito: `ref/conceito_dragao_vermelho.png`; fonte `criar_dragao_ref.py` (aprovado na v12); brief `asset-brief.md`.
- LOW `low/CR_Dragao_LOW.glb` (~20k tris, UV única) → retexture Meshy variante TEXTO (`meshy_retexture.py`, 20 créditos) → `corrigir_marfim.py` + `reempacotar_glb.py` (sem emissão) → `final/CR_Dragao_final.glb`.
- Rig `rig_dragao.py` → `rig/CR_Dragao_M2M.blend` (mesmos 100 ossos e nomes do Silverwing, K = 0,744; andar 7,9 / correr 18,94 studs/s).
- Refinos no rig: rosto/boca/olho com pálpebras (`refinar_rosto.py`), membrana repesada (`repesar_membrana.py`), garras no punho/pontas e espinhos no antebraço (`garras_asa.py`), borda de ataque presa (`prender_borda_ataque.py`), interior da boca com língua e garganta (`boca_interior.py`, malha `Silverwing_Boca`).
- Export `exportar_cr.py` (ossos já com nomes do jogo). GLB atual no Studio: **`final/CR_Dragao_Roblox_v3_boca.glb`** (Corpo 17.060 / Asas 3.137 / Detalhes 3.876 / Boca 540 tris; texturas 1024). Anteriores: `CR_Dragao_Roblox.glb` (v2 garras), `CR_Dragao_Roblox_antes_garras.glb`.
- Studio: `workspace.Silverwing` (montável) e `workspace.Silverwing_Guardiao` (selvagem), "Versao v3", trocados com `V14/ia/studio_trocar_cr.luau` (alinha pivô→pés; aplica SurfaceAppearance na boca).

### 2.2 Clipes e animação

- Gerador compartilhado `meshy/anim_silverwing.py` (**arquivo compartilhado**) com a personalidade do Fogo em `dragao_novo/env_clipes_cr.sh` (AMP 2,5; 4 batidas; `PASSO_PESADO=1`; `ASAS_ARMADAS=1`; `NECK_BASE=0.7`; `PESC_VOO=-30`; `CAUDA_BASE_K=0`; `DOBRA_JSON`; `ROAR_ESTILO=fogo`; `CABECA_RUGIDO=fogo`).
- Ponte: JSON em `V14/ia/anim_json_cr` → `V14/ia/montar_kfs_json_cr.luau` → `ReplicatedStorage.Animacoes_Silverwing` (prefixo `Silverwing_`, Apelidos; versões antigas em `Animacoes_Silverwing.Anteriores`). ~61+ clipes.
- Repertório: locomoção completa (chão e voo, Voo_Rapido, Mergulho/Mergulho_Saida, curvas, pouso), comportamento (Beber, Comer, Dormir, Sentar/Sentado/Levantar_Sentado, Observar, Curiosidade, Intimidar, Dano_Leve/Forte), combate (Mordida, Mordida_Aerea, Garras, Cauda, Preparar_Combate), poderes (Sopro Início/Loop/Fim + `_Sup` e `_Camada`, Arremetida, Tempestade solo/ar, Coracao_Infernal + `_Camada`), rugidos (§2.5).
- Decisões do usuário já aplicadas: **asas ARMADAS no chão** ("não quero ver as asas dobradas de novo"), mais baixas no andar para o montador; sentado com asas erguidas para trás; passo pesado.
- Clipes `_Sup` (só pescoço/cabeça/mandíbula com peso) para soprar/rugir/morder andando ou voando sem travar patas e asas (`V14/ia/patch_sopro_em_movimento.luau`; remontar o sopro exige rodar de novo).
- Camada cliente `MovimentoVivo_Cliente` (olhar `AlvoOlhar`/`AlvoGolpe`, molas); bug da "cabeça girando parada" corrigido (b1c8565).

### 2.3 Kit de Fogo (código em `src/`, aplicado no Studio)

- `ServerScriptService/Combate_Dragao/ConfigCombate` (**compartilhado**): `elementosForma`, `habilidadesForma`, `passivasForma`, `habilidades.Coracao`, `passivas`, `basicos.Rugido.porForma.Montanhas`.
- `Combate_Dragao/Passivas.luau`: Sangue de Magma (resistência 30%, ativa >48 de dano em 3 s, ×1,20 por 8 s, intervalo 20 s) e Burning (ticks, renova sem empilhar, tetos, revalida zona segura/PvP).
- `Combate_Dragao/Nucleo`: `N.ferir` (dano único), Arremetida 5 s (PATCH_ARREMETIDA_5S, chão alvo 52 / ar 90, mordida 46 + Burning, IA por perseguição integrada), Tempestade em batidas (PATCH_TEMPESTADE_V2: 5 solo / 4 ar, onda por batida), Coração Infernal (1,25 volta, hitbox por setor varrido, 1 acerto por alvo, solo e ar), Sopro contínuo com mira.
- VFX: `ReplicatedStorage/Combate_Dragoes/VFXFogo.luau` (texturas próprias `V14/vfx/gerar_texturas_fogo.py`; chamas pela velocidade, rochas balísticas, arcos de pressão, garganta acesa) + `VFXCombate.luau` (lâmina do Coração, asas em brasa na Tempestade, indicadores de passivas).
- Sons: `Combate_Dragoes/SonsFogo.luau` (usa o mixer do `SonsGelo`; laço contínuo do sopro, pulso por batida, silvo na ponta da lâmina) + `SonsConfig.formas.Montanhas` e `SonsDragao_Cliente` (**compartilhados**). Só áudio licenciado Pro Sound Effects.
- Montaria/HUD: 4 slots (teclas 1–4), sem tecla Z (forma de elemento único), T = rugir, "Elemento: Fogo | Passivas".
- Commits: f2dc5d4 (kit oficial), dca9176 (asas em brasa), ce9c781 / 5067eec (sopro andando), f9b02da (Arremetida 5 s, Tempestade, VFXFogo, SonsFogo).

### 2.4 IA selvagem (guardião de ninho)

- `ServerScriptService.IA_Dragao` (Cerebro, Locomotor, Territorio, Config) + `IA_Dragao_Servidor`; laboratório `Laboratorio_IA` (pico com ninho, caverna, lago; `V14/ia/montar_laboratorio.luau`).
- 21+ estados (rotinas, defesa do ninho, perseguição limitada, caverna, beber na margem real, sono, sentado), percepção, LOD dormente a 1500 studs, convivência entre dragões, depuração (`IA_DebugVisual`, `ServerStorage.IA_Debug`).
- Combate tático da IA com todo o kit, combate aéreo (decola e persegue alvos voando), **pode ser derrotado** (decisão do usuário 30/10: Vida 600, incapacita, recupera em 120 s; sem loot), rugidos de ameaça/vitória.
- Patches em `V14/ia/` (patch_ia_selvagem, _margem, _ajustes, _derrota_ar, _corrida_tarefa, patch_animacao_universal). **Atenção:** os `.luau` base de `V14/ia/` estão ATRÁS do Studio; o instalado = originais em `ServerStorage.Backup_Scripts_IA_Selvagem` + patches em ordem. `src/` (Rojo) foi espelhado a partir do Studio.

### 2.5 Rugidos e boca

- Clipes do Fogo: Rugido_Ameaca, Rugido_Combate (+`_Sup`), Rugido_Aereo(`_Sup`), Rugido_Vitoria, Rugido_Territorial, Ninho_Ameaca — com movimento de cabeça próprio por tipo (03/11).
- Som: uma tomada própria por rugido (família "Thunder With Lion Roar Growl Low Rumble Roar", Pro Sound Effects; ids 9126100408 combate, 9126100484 ameaça, 9126100903 territorial, 9126100708 vitória, 9126100618 aéreo), mesmo tom 0,92, envelope natural (entrada curta, curva de tom, fade), `inicioAudivel` e Sound aquecido para não atrasar.
- Boca v3: língua volumosa e garganta escura; mandíbula ~41°.
- Commits: 25ec7b8, 9342b2c, 9e40b07, b110aaf, b69f54c, 0b23c94, 5f3833c, 9c78322.

### 2.6 Montaria e voo

- `Montaria_Dragao_Servidor` + `ConfigMontaria` + `Montaria_Cliente` (autoritativo: cliente só manda intenção). Montar, andar/correr, girar, decolar, voo guiado pela câmera, E/Q subir/descer, planar, pousar só em chão válido, desmontar parado; queda/desconexão no ar pousa sozinho. Câmera e mira por cursor.
- Voo de teste sem missão: `ServerStorage.ConfigDev_Montaria` (só no Studio, só userId do dono).
- `Teste_Montaria_Dono` dá a posse do dragão de teste (**só teste**).

## 3. Backups

- **Blender (rig):** `dragao_novo/rig/CR_Dragao_M2M_antes_*.blend` (rosto, dobra, asas_armadas, garras, universal, rugido_v2, rugidos_fogo, boca, cabeca_rugidos).
- **GLBs:** `dragao_novo/final/` (v3 boca atual, v2, antes_garras, final Meshy 4K).
- **Studio, ServerStorage:** `Dragoes_Retirados` (*_Drake4_*, *_CRv1_*), `Backup_Clipes_Silverwing_Drake4`, `Backup_Scripts_IA_Selvagem`, `Backup_IA_*` (Margem, Ajustes, DerrotaAr, CorridaTarefa, Sentado), `Backup_Cabeca_Parado`, `Backup_Combate_Antes_Coracao`, `Backup_VFX_Antes_AsasFogo`, `Backup_Sopro_Andando`, `Backup_Sopro_Movimento_2026-11-02`, `Backup_Animacao_Universal_2026-11-01`, `Backup_VFX_Neutro_2026-11-02`, `Backup_Sons_Voz_2026-11-02`, `Backup_Fogo_Refino_2026-11-02`, `Backup_Rugidos_Fogo_2026-11-02`, `Backup_Rugido_Natural_2026-11-02`, `Backup_Rugido_Unico_2026-11-02`, `Backup_Rugido_Sem_Atraso_2026-11-02`, `Backup_Cabeca_Rugidos_2026-11-03`. Clipes antigos em `Animacoes_Silverwing.Anteriores`.
- **Arquivo morto:** `C:\Users\Rhenan\Downloads\RPG_Arquivo_Morto_2026-10-30` (`MANIFESTO.txt`).
- **Git:** histórico local em `main` (sem remoto). Pastas **não rastreadas** `V14/ia/cabrug/`, `ruglimpo/`, `rugsematraso/` parecem cópias pré-patch de SonsConfig/SonsDragao_Cliente/SonsFogo/SonsGelo/ConfigCombate dos patches de rugido; não são deste subchat e não foram tocadas.

## 4. Testes já feitos (Play no Studio, 1 cliente)

- IA: dormir/furtivo/alerta/defesa, retorno voando, coleta (2ª recusada), caverna, sede/lago, perseguição limitada, derrota e recuperação, combate aéreo, LOD; desempenho 2 guardiões ~16,7 ms (p95 17,3).
- Montaria: montar/andar/correr/voar/pousar/desmontar, recusas (guardião, outro dono, estágio, voo sem missão), queda/desconexão no ar, teclado real para W/Shift/Espaço/F/X/E/Q.
- Kit: só Fogo (troca recusada); Coração no solo (5/6 bonecos) e no ar; Arremetida montada (0→52 chão, 0→90 ar, mordida 500→445) e da IA; Tempestade solo/ar com tempos; Sopro segurado sem reinício; Burning e Sangue de Magma (no guardião).
- Animação/visual: sentado, andar/correr com asas armadas, sopro andando com patas seguindo; boca v3 nos rugidos.
- Rugidos: sincronia boca × som medida (±0,2 s), 1 som por rugido, IA ninho → ameaça → vitória.

## 5. Pendências abertas

- **Som de passo por tipo de solo — pedido do usuário (10/12/2026), repassado pelo chat do Lobo Ancestral:** "passe essa funcao a todos os outros chats, dou permissão, deve ter som de passo a cada tipo de solo". Guia e código modelo: `DOCS/PASSOS-POR-SOLO.md`. **Feito em 28/12/2026** no rpg_roblox (sem salvar), em `SonsDragao_Cliente`; volume ainda não julgado pelo usuário.; entra no próximo lote deste dragão, pelas regras do `CLAUDE.md`. No Fogo: criatura pesada (tom mais grave, sem exagero), som só com as patas no chão, limiares das patas medidos neste modelo. Os passos atuais tocam no `SonsDragao_Cliente` (compartilhado): combinar com o usuário antes de mexer e evitar passo duplicado. O pedido não libera salvar nem publicar.
- **Salvar o Studio (Ctrl+S)** — várias rodadas de 01–03/11 dependem disso (boca v3, rugidos, sopro `_Sup`, Arremetida/Tempestade novas).
- **Sangue de Magma no dragão do jogador:** o dragão de jogador não recebe dano em nenhum caminho do combate, então a passiva dele nunca ativa. Regra a decidir pelo usuário.
- **Cantos da boca** ainda esticam um pouco na abertura máxima (limite da topologia; exige remodelar a região e reimportar).
- **Multiplayer real** (2+ clientes), **FPS em celular**, gamepad e toque reais: não testados.
- Aprovação de ouvido dos rugidos e da mixagem (a ferramenta não captura áudio); no rugido de combate o som segue ~0,8 s depois de a boca fechar.
- Aprovação visual da lâmina do Coração Infernal.
- Sem clipe próprio de preparo/arranque da Arremetida (usa Correr acelerado + reações procedurais).
- Não observados: rugido de combate escolhido pela IA, dois dragões rugindo juntos, mordida aérea do jogador no guardião, coleta com guardião derrotado.
- `Mergulho_Saida` não ligado ao misturador de voo; MetalnessMap do CR.
- Integração com o mapa real das Montanhas Altas (ninhos reais, passagens estreitas, streaming/ModelStreamingMode), reaparecimento de ninhos (30–60 min), ovo → inventário/incubadora, DataStore de criaturas, loot do guardião derrotado: não feitos (sem regra ou fora deste laboratório).
- Testar a tecla E do ProximityPrompt "Montar" manualmente; otimizar `filtroMundo`/`alvosValidos` antes do mapa principal.
- Padrões visuais oficiais (Basalto Cinzento, Cobre das Alturas, Verde da Montanha) ainda não produzidos: o CR_Dragao atual é vermelho/marfim.
- Estágios (ovo, bebê, jovem, pré-adulto, ancião) sem modelo.

## 6. Próximos passos sugeridos (aguardando aprovação)

1. Usuário salva o Studio com Ctrl+S (com nome definitivo) — protege todo o trabalho de 01–03/11.
2. Decidir a regra de vida/dano do dragão do jogador (destrava o Sangue de Magma do jogador).
3. Teste multiplayer (Team Test 2 clientes) + medição de FPS em qualidade baixa/celular com o kit completo.
4. Aprovação de ouvido/visual dos rugidos e da lâmina do Coração; ajustes finos se pedidos.
5. Cantos da boca: remodelar a região no Blender e reimportar (passo manual de Import 3D).
6. Clipe próprio de arranque da Arremetida.
7. Planejar os 3 padrões visuais oficiais sobre o mesmo rig.

Antes de qualquer item que use o Studio: conferir `DOCS/estado/studio-em-uso.md`. Mudanças em arquivos compartilhados (`anim_silverwing.py`, `SonsConfig`, `SonsDragao_Cliente`, `SonsGelo`, `ConfigCombate`, `EstadosDragao`, `Cerebro`) só combinando com o usuário.
