# Lote poder 4 — Cauda de Maré: CaudaDeMare (água) + CaudaDeMareTerra (terra) — 02/12/2026

Preparação **local**. **Nada foi publicado** e nada foi alterado no Studio (só leitura dos KFS instalados).
1º lote de poderes (o menor e mais isolado). Os lotes água e montaria continuam aguardando avaliação do usuário.

## Uso no jogo
`PoderesTeste.caudaDeMare` toca `Crocodilo_CaudaDeMare` (na água) ou `Crocodilo_CaudaDeMareTerra` (em terra) com `T.tocar` (Action).
Montado, o poder assume o corpo (`mont.corpo = true; T.parcial = false`): toca o clipe INTEIRO (não há cópia `#cabeca`).
O servidor usa o **marcador `impacto_cauda`** (`GetMarkerReachedSignal`) para soltar a onda/dano — por isso o asset precisa levar os marcadores.

## Novidade no gerador deste lote: marcadores
Os lotes anteriores não tinham eventos. Aqui a cópia de `gerar_kfs_clipe.py` grava `KeyframeMarker` exatamente como o instalado:
`empacotar_clipes_croc.py` arredonda o evento a 4 casas; `AdaptadorCrocodilo` põe o marcador no quadro `floor(t*fps + 0.5)` com `Value = "%.3f"`.
O gerador do lote montaria/água não foi alterado.

## Manifesto
| Clipe | Keyframes | Duração | Laço | Marcadores (quadro: nome=valor) |
|---|---|---|---|---|
| Crocodilo_CaudaDeMare | 46 | 1,5 s | não | 0,200 arma=0.200 · 0,567 impacto_cauda=0.560 · 0,767 fim_varredura=0.750 |
| Crocodilo_CaudaDeMareTerra | 46 | 1,5 s | não | idem |

Estrutura igual aos publicados (`Crocodilo_Corpo` peso 0 > Raiz > 28 ossos, giro180y, Action). Fonte `clipes/<nome>.json`; rig sha256 c260b504….

## Conferência contra o instalado (`comparar.py` → `conferencia.json`)
| Clipe | keyframes | poses | ossos | Loop/Priority | marcadores | maior diferença na soma |
|---|---|---|---|---|---|---|
| CaudaDeMare | 46 = 46 | 1.288 = 1.288 | iguais | iguais | **iguais** (3) | 6,0×10⁻⁴ (só Coluna2 R01/R10, soma de 46 quadros ⇒ ≤ 0,03° por quadro) |
| CaudaDeMareTerra | 46 = 46 | 1.288 = 1.288 | iguais | iguais | **iguais** (3) | 6,8×10⁻⁶ |

## Publicação (SÓ com autorização explícita do usuário para estes 2)
- Open Cloud `POST /assets/v1/assets`, Animation, dono conta 4975569556; baixar de volta e comparar poses **e marcadores** com o instalado.
- Ligação: +2 ids em `PUBLICADOS` (`TestePlayCrocodilo`) e na pré-carga; backup `ServerStorage.Crocodilo_ANTES_Cauda_Publicada`.
- Teste 2 clientes: A usa a Cauda (tecla 4) em terra e na água (montado), B observa: clipe publicado em B, marcador `impacto_cauda`
  disparando no servidor (log "ONDA ..." + dano na Presa/boneco), sem faixa duplicada; vídeo A e B.
- **Retorno:** apagar as 2 entradas (ou restaurar o backup). Não apaga os assets.

## Resultado — 02/12/2026 (publicado com autorização, ligado e testado com 2 clientes)
| Clipe | Asset |
|---|---|
| Crocodilo_CaudaDeMare | **124530233980549** |
| Crocodilo_CaudaDeMareTerra | **78907488657414** |

- Dono conta 4975569556; revisão 1; moderação Approved (02/12 18:16 UTC). Autorização do usuário: "Pode publicar" (só estes 2).
- **Conferência depois de publicar:** keyframes 46/46, 0 pose só num lado, tempo 0; CFrame ≤ 1,8×10⁻⁷ (Terra) e ≤ 2×10⁻⁴ (água, Coluna2 ≈ 0,01°); peso/Easing/Loop/Priority iguais; **marcadores idênticos** (arma 0.200, impacto_cauda 0.560, fim_varredura 0.750).
- **Ligação:** `TestePlayCrocodilo` 771103137 → 866146266 (15 publicados); pré-carga 608630529 → 885899776 (15). Backup `ServerStorage.Crocodilo_ANTES_Cauda_Publicada`.
- **Teste (servidor local + 2 clientes no emulador de celular; A = Player1 montado usa a Cauda pelo evento `Comando "poder","cauda"` disparado por script; B = Player2 observa):**
  - Terra: B vê `CaudaDeMareTerra` publicado (1,50 s, peso 1); servidor: "ONDA DE LAMA" aos 0,90 s (marcador `impacto_cauda`), acerto no `Boneco_Cauda` (dano 20), rumo final 0,0° (sem estalo).
  - Água: B vê `CaudaDeMare` publicado (1,50 s, peso 1); servidor: "ONDA DE AGUA" aos 0,88 s, onda alcançou `Presa_Pequena_Terra` a 16,3 studs (dano 12).
  - Nenhuma faixa duplicada; nenhum clipe temporário durante o poder.
  - **Achado:** ao terminar a Cauda na água o servidor toca `Crocodilo_Espreita` (ainda id temporário): em B 1 quadro sem faixa antes do NadoParado. Resolve-se quando `Espreita` for publicado (lote Emboscada/Submersão).
  - Vídeo: `review/cauda_publicada_0212/Crocodilo_Cauda_publicada_0212_A-esq_B-dir.mp4`.
- **Retorno:** apagar as 2 entradas (ou restaurar o backup). Não apaga os assets.
