# Pacote piloto — Crocodilo_Repouso (29/11/2026)

Preparação **local** de um único clipe para uma futura publicação e um teste de replicação.
**Nada foi publicado.** O piloto instalado não foi alterado e nenhum outro clipe foi migrado.
No Studio foi feita apenas uma leitura do KFS instalado para conferência: nada alterado e nada salvo.

## Manifesto
| Campo | Valor |
|---|---|
| Clipe | `Crocodilo_Repouso` |
| Fonte | `../../clipes/Crocodilo_Repouso.json`, sha256 `a41f9de56bc13dedde0beda3c0d7a7c851f0ea03408595e553dfc4ba1ab9e952`. O JSON não tem campo de versão. |
| Rig esperado | `../../export/CR_Crocodilo_Primordial_Olhos.glb`, 34 ossos, sha256 `c260b5042dfd858233e82ca5f66b3d65b00cda10b4f371d9bfe86fcc6ac4ecb6`. O clipe usa 28 desses ossos. |
| Modelo no place | Parte do osso Raiz = MeshPart `Crocodilo_Corpo`; atributo `Convencao = giro180y` (lido no Studio em 29/11). |
| Arquivo importável | `Crocodilo_Repouso.rbxmx` (XML do Roblox, 1.568.893 bytes), sha256 `13683ac68c45749a05f7a04591ee4a4fa7e9533a5e22907e517def860ce82f11` |
| Duração / laço | 4,00 s; 30 fps; 120 quadros no JSON → 121 keyframes de 0 a 4 s, com o último igual ao primeiro (laço fechado, como no instalado); `Loop = true` |
| Prioridade no asset | `Action`, igual ao instalado |
| Prioridade usada pelos chamadores | `T.tocar` / `T.faixa`: a do KFS (Action). `T.loco` / `T.tocarLoco` (locomoção montada): a faixa recebe **Movement**. Repouso parado montado vem de `animMont("Repouso")`, que usa `tocarLoco`. |
| Marcadores | nenhum (o JSON do Repouso não tem eventos) |
| **Id publicado** | **121827514537231** (Animation, dono conta 4975569556, revisão 1, moderação Approved, 29/11/2026 20:31 UTC) — autorizado pelo usuário só para este clipe |
| Gerador | `gerar_kfs_repouso.py`, cópia própria. Repete `empacotar_clipes_croc.py` + `AdaptadorCrocodilo.lua` sem alterar os originais. |
| Conferência | `conferencia.json` e `referencia_studio_instalado.txt` |

## Conferência feita (conteúdo, não só tamanho)
O gerador relê o `.rbxmx` gravado e o compara com a leitura do KFS instalado (`ServerStorage.Crocodilo_Piloto.Animacoes.Crocodilo_Repouso`):

| Item | Resultado |
|---|---|
| Keyframes | 121, de 0 a 4 s, passo constante de 1/30 s; o último é idêntico ao primeiro |
| Poses com peso | 28, os mesmos ossos do JSON |
| Árvore | `Crocodilo_Corpo` (peso 0) > `Raiz` > …, **idêntica** à instalada em nomes, ordem e profundidade |
| Transformações | maior diferença na soma dos 121 quadros, por osso e componente: 5,4×10⁻⁶; nas amostras dos quadros 0 e 60: 6,2×10⁻⁷. Esse é o limite dos 6 decimais da leitura. |
| Loop / Priority | iguais ao instalado |

**Importação real — 29/11/2026 (Studio, `Insert from File` feito pelo usuário):**
- Formato **aceito**, sem avisos relatados. O arquivo entrou no Workspace duas vezes (uma cópia aninhada); as duas foram conferidas.
- Comparação no Studio, importado × instalado: KeyframeSequence; 121 × 121 keyframes; **3.509 poses** com o mesmo caminho/nome dos dois lados (0 só num lado); diferença máxima de tempo **0**; diferença máxima de CFrame **1,8×10⁻⁷** (tolerância 10⁻⁵); pesos iguais; **Easing Linear/In nos dois** (0 diferenças); Loop igual; Priority Action = Action; 0 marcadores; AuthoredHipHeight 2 nos dois.
- Os objetos temporários foram removidos. O place **não foi salvo** (o conteúdo é igual ao salvo). Piloto intacto.
- A integração não consegue importar sozinha: `InsertService:LoadLocalAsset` é bloqueado por permissão.

## Ligação futura de um id fixo SÓ ao Repouso (não instalada)
Arquivo a mudar: `studio/TestePlayCrocodilo.luau`.

1. No topo, criar um mapa de ids publicados:
   `local PUBLICADOS = {Crocodilo_Repouso = "rbxassetid://<ID>"}`
   Fica vazio até publicar. Se crescer, pode virar um ModuleScript em ReplicatedStorage.
2. Em `M.faixa(nome)` e em `M.loco(nome)`, trocar a linha
   `estado.ids[x] = estado.ids[x] or ACP:RegisterAnimationClip(kfs)`
   por: usar `PUBLICADOS[nome]` **quando existir e a chave não for `#cabeca`**; senão, manter `RegisterAnimationClip`.
3. **O fallback temporário (`RegisterAnimationClip`) vale só para teste local no Studio.** Ao cair nele, o código deve registrar no Output: `[Anim] <nome>: id TEMPORARIO (so Studio; nao toca em cliente real)`. Assim a falha em cliente real não fica escondida.
4. Pré-carga no cliente: um LocalScript com `ContentProvider:PreloadAsync({Animation com o id})`. Lição do Lobo Ancestral: sem ela, o primeiro uso fica cerca de 0,5 s com Length 0.
5. **O que não muda:** `tocarNaPresa`, `animSoco`, pares `_Boca0/_Boca1` e cópias `#cabeca`. Ficam fora deste piloto.

**Retorno:** apagar a entrada `Crocodilo_Repouso` de `PUBLICADOS`, ou reinstalar o `TestePlayCrocodilo` guardado em backup no ServerStorage antes da troca. O comportamento volta a ser idêntico ao de hoje.

## Roteiro do teste futuro (não executado)
**Pré-requisitos:**
- Publicação autorizada pelo usuário, com dono e destino definidos.
- Id real anotado neste manifesto.
- Studio reservado em `DOCS/estado/studio-em-uso.md`.
- Backup das fontes no ServerStorage.
- RAM livre para o servidor local e dois clientes.

**Execução:** Testar → Servidor local + 2 jogadores. A = controlador (monta), B = observador.
1. Crocodilo parado, sem cavaleiro: em A e em B, a faixa `Crocodilo_Repouso` com `Length ≈ 4,0`, peso > 0 e `IsPlaying`. A pose deve coincidir com o Blender: amostrar `Bone.Transform` de Pelve, Cabeca, Mandibula, Cauda5, PeD e comparar com `AdaptadorCrocodilo.cframe`.
2. Vídeo em velocidade normal, de corpo inteiro, com chão e água visíveis, nas telas de A e de B.
3. Conferir que não há faixa duplicada: uma só faixa com esse id no Animator, nos dois clientes.
4. A monta e fica parado (Repouso via `tocarLoco`, prioridade Movement): B vê o mesmo. Depois A desce; Repouso volta.
5. Remover e recriar o crocodilo pelo painel (F2): o Repouso volta em A e em B, com uma só faixa.
6. **Critério:** o clipe correto visível para o controlador e para outro cliente, sem faixa duplicada, sem deformação acumulada e sem perder as transições. Interromper ou descer restaura o estado.

**Medir a reprodução visual, não só o recebimento de comandos nem o `Length`.**
**Dois clientes no Studio não substituem o app publicado nem o celular físico.**

## Riscos
- **Convenção de eixos:** o asset fica "gravado" em `giro180y`. Um modelo importado com outra convenção exigiria gerar de novo.
- **Nome da parte:** a Pose topo se chama `Crocodilo_Corpo`. Se a parte for renomeada, o clipe deixa de achar os ossos.
- **Rig divergente:** um GLB diferente do de 34 ossos com hash acima exige refazer a conferência.
- **Permissões:** o asset precisa pertencer ao dono da experiência (usuário ou grupo), que ainda está indefinido.

## Resultado — 29/11/2026 (publicado, ligado e testado com 2 clientes)
- **Asset 121827514537231** (conta 4975569556), baixado de volta = idêntico ao instalado (3.509 poses, CFrame ≤ 1,8e-7).
- **Ligação instalada** no place `Yxx_Winner's Place: 11292026_2` (placeId 132737040932713; publicado pelo usuário): `TestePlayCrocodilo` hash 373198017 (mapa `PUBLICADOS` só com o Repouso; aviso único por clipe temporário) + `PreCargaAnimCrocodilo_Cliente` 191938873. Backup: `ServerStorage.Crocodilo_ANTES_Repouso_Publicado`. Place salvo (versão 4 na nuvem).
- **Servidor local + 2 clientes (A controla, B observa):** sem cavaleiro, montado após andar/parar (Movement), após descer (Action) e após remover/recriar → Repouso publicado tocando em A e B com 4,00 s e peso 1, uma única faixa; ossos dos clientes a ≤ 0,57° do clipe.
- **Defeito anterior encontrado (não corrigido):** logo após montar e sem mover, nenhuma faixa toca (o servidor marca `mont.anim = "Repouso"` e o `T.tocar` do Repouso é ignorado no modo montado).
- **Observação:** BracoD/BracoE com deslocamento constante (~2 studs) só nos clientes (ajuste de apoio procedural); não cresce.
- Vídeo: `review/repouso_publicado_2911/` (A à esquerda, B à direita).
- **Retorno:** apagar `Crocodilo_Repouso` de `PUBLICADOS` (ou restaurar o backup) e apagar `PreCargaAnimCrocodilo_Cliente`. Isso não apaga o asset publicado.
