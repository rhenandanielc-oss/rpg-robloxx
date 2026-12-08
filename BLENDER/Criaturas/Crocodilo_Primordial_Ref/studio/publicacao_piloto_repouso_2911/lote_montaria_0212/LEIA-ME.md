# Lote montaria — Montar, MontarDireita, Desmontar, DesmontarDireita (02/12/2026)

Preparação **local**. **Nada foi publicado** e nada foi alterado no Studio (só leitura dos KFS instalados para conferência).
O lote água continua sem aprovação do usuário; este pacote não muda isso.

## O que estes clipes fazem no jogo
`PoderesTeste.montar` toca `Crocodilo_Montar` (lado E) ou `Crocodilo_MontarDireita` (lado D) com `T.tocar` (prioridade Action do KFS),
e `desmontar` toca `Crocodilo_Desmontar` / `Crocodilo_DesmontarDireita`. O caminho do cavaleiro vem do módulo `CavaleiroCrocodilo`
(sem asset de animação) e é sincronizado pelo tempo, não pela faixa. Hoje os quatro usam id TEMPORÁRIO (só Studio): num cliente real o
crocodilo fica parado enquanto o cavaleiro sobe/desce.

## Manifesto
| Clipe | Keyframes | Duração | Laço | sha256 do .rbxmx |
|---|---|---|---|---|
| Crocodilo_Montar | 121 | 4,0 s | não | ver `Crocodilo_Montar_manifesto.json` |
| Crocodilo_MontarDireita | 121 | 4,0 s | não | ver manifesto |
| Crocodilo_Desmontar | 109 | 3,6 s | não | ver manifesto |
| Crocodilo_DesmontarDireita | 109 | 3,6 s | não | ver manifesto |

- Fonte: `../../../clipes/<nome>.json`; rig `export/CR_Crocodilo_Primordial_Olhos.glb` (34 ossos, sha256 c260b504…). 28 ossos com peso por clipe.
- Estrutura igual aos lotes publicados: `Crocodilo_Corpo` (peso 0) > Raiz > ossos; convenção giro180y; prioridade Action; sem marcadores.
- Gerador: cópia de `lote_agua_3011/gerar_kfs_clipe.py` (sem alteração).

## Conferência contra o instalado (conteúdo, não só tamanho)
`comparar.py` soma, por osso, as 12 componentes do CFrame de todas as poses com peso no `.rbxmx` e compara com a mesma soma lida no
Studio (`referencia_studio_instalado.txt`, place 132737040932713 versão 16). Resultado (`conferencia.json`):

| Clipe | keyframes | poses | ossos | Loop/Priority | maior diferença na soma |
|---|---|---|---|---|---|
| Montar | 121 = 121 | 3.388 = 3.388 | iguais | iguais | 1,1×10⁻⁵ |
| MontarDireita | 121 = 121 | 3.388 = 3.388 | iguais | iguais | 6,8×10⁻⁶ |
| Desmontar | 109 = 109 | 3.052 = 3.052 | iguais | iguais | 6,8×10⁻⁶ |
| DesmontarDireita | 109 = 109 | 3.052 = 3.052 | iguais | iguais | 7,2×10⁻⁶ |

(a diferença é o arredondamento de 5 casas da leitura do Studio; Easing Linear/In no instalado.)

## Publicação (SÓ com autorização explícita do usuário para estes 4)
- Operação: Open Cloud `POST /assets/v1/assets`, `assetType Animation`, dono = conta 4975569556 (a mesma dos 9 já publicados), um
  asset por clipe, `displayName` = nome do clipe. Depois: baixar de volta e comparar keyframes/poses/CFrame com o instalado.
- Ligação: acrescentar os 4 ids ao mapa `PUBLICADOS` de `TestePlayCrocodilo` e à pré-carga `PreCargaAnimCrocodilo_Cliente`
  (backup `ServerStorage.Crocodilo_ANTES_Montaria_Publicada`). Nada mais muda (caminho do cavaleiro, tempos, poderes).
- Teste: servidor local + 2 clientes; A monta e desce pelos dois lados; B observa: faixa com o asset publicado, Length 4,0/3,6,
  peso > 0, sem faixa duplicada, cavaleiro e crocodilo em sincronia; vídeo A e B.
- **Retorno:** apagar as 4 entradas de `PUBLICADOS` e da pré-carga (ou restaurar o backup). Não apaga os assets publicados.
- Dois clientes no Studio ≠ app publicado/celular.

## Resultado — 02/12/2026 (publicado com autorização, ligado e testado com 2 clientes)
| Clipe | Asset |
|---|---|
| Crocodilo_Montar | **122767854317027** |
| Crocodilo_MontarDireita | **132319615303119** |
| Crocodilo_Desmontar | **121253110497637** |
| Crocodilo_DesmontarDireita | **131118931085284** |

- Dono conta 4975569556; revisão 1; moderação Approved (02/12 17:54 UTC). Autorização do usuário: "Pode publicar" (só estes 4).
- **Conferência depois de publicar** (baixados de volta × instalados): keyframes 121/109 iguais, poses 3.509/3.161, 0 só num lado, tempo 0, CFrame ≤ 1,8×10⁻⁷, peso/Easing/Loop/Priority iguais, 0 marcadores.
- **Ligação:** `TestePlayCrocodilo` hash 460645599 → 771103137 (13 ids em `PUBLICADOS`); `PreCargaAnimCrocodilo_Cliente` 222745629 → 608630529 (13 clipes). Backup `ServerStorage.Crocodilo_ANTES_Montaria_Publicada`. Caminho do cavaleiro, tempos e poderes inalterados.
- **Teste (servidor local + 2 clientes; A = Player1 monta/desce pelo ProximityPrompt e pelo evento `Comando "desmontar"` disparados por script; B = Player2 observa):**
  - Lado E, em B: Repouso → Montar (asset publicado, Length 4,00, peso 1) → Repouso montado → Desmontar (3,60, peso 1) → Repouso.
  - Lado D, em B: Repouso → MontarDireita (4,00) → Repouso → DesmontarDireita (3,60) → Repouso.
  - Sincronia crocodilo × cavaleiro (tempo da faixa × relógio do servidor desde `CavT0`): no máximo 0,02 s; nenhuma faixa duplicada; nenhum clipe temporário; o servidor não imprimiu mais "id TEMPORARIO" para Montar.
  - Vídeos: `review/montaria_publicada_0212/` (A à esquerda, B à direita, lados E e D).
- **Observação (já existia, fora deste lote):** parado sem cavaleiro o crocodilo fica reto; montado numa encosta o corpo passa a seguir a inclinação do chão (focinho sobe) e continua assim depois de descer.
- **Ainda temporários:** poderes e cópias `#cabeca`. Dois clientes no Studio ≠ app publicado/celular.
- **Retorno:** apagar as 4 entradas de `PUBLICADOS` e da pré-carga (ou restaurar o backup). Não apaga os assets.
