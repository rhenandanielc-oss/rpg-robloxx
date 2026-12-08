# Lote Espreita — retorno da Cauda ao estado aquático (02/12/2026)

Preparação **local**. **Nada foi publicado.** Só leitura do KFS instalado para conferência.

## Por que este clipe (medido, 2 clientes, base versão 18)
`M.cancelar` (fim de qualquer poder SEM cavaleiro) e `M.posicionar` deixam o crocodilo na água em `Crocodilo_Espreita` — é o estado
de repouso aquático sem cavaleiro no fluxo existente. Com id temporário, o observador (B) não vê nada: medido peso total 0,00 em B
antes e depois da Cauda sem cavaleiro na água (por > 7 s, até outra ação) = corpo na pose de bind. Montado, o retorno é a locomoção
montada (NadoParado/Repouso já publicados) — ver correção de código em `DOCS/criaturas/crocodilo-primordial.md`.

## Manifesto
| Clipe | Keyframes | Duração | Laço | Marcadores | sha256 do .rbxmx |
|---|---|---|---|---|---|
| Crocodilo_Espreita | 181 | 6,0 s | **sim** | nenhum (o JSON não tem eventos) | 70b523b3526bf857d2cb0244bc01fbb148fcee8e9e82e2b899e8be03bdf645f5 |

Fonte `clipes/Crocodilo_Espreita.json` (sha256 4d3fe22f…); rig c260b504…; `Crocodilo_Corpo` peso 0 > Raiz > 28 ossos; giro180y; Action.
Gerador: cópia de `lote_cauda_0212/gerar_kfs_clipe.py` (com suporte a marcadores; aqui não há nenhum).

## Conferência contra o instalado (`conferencia.json`)
keyframes 181 = 181 · poses 5.068 = 5.068 · ossos iguais · Loop true = true · Priority Action = Action · marcadores 0 = 0 ·
maior diferença na soma das 12 componentes por osso: 1,1×10⁻⁵ (arredondamento da leitura).

## Publicação (SÓ com autorização explícita do usuário para ESTE asset)
- Open Cloud `POST /assets/v1/assets`, Animation, dono conta 4975569556; baixar de volta e comparar com o instalado.
- Ligação: +1 id em `PUBLICADOS` (`TestePlayCrocodilo`) e na pré-carga (16 clipes); backup `ServerStorage.Crocodilo_ANTES_Espreita_Publicada`.
- Usos que passam a ver o asset: `M.posicionar`/`M.cancelar` na água sem cavaleiro, `ponto`/`aproximarPara` do painel e a Submersão
  (linhas 990/996) — o mesmo clipe, sem mudar regra nem tempo.
- **Retorno:** apagar a entrada (ou restaurar o backup). Não apaga o asset.

## Resultado — 02/12/2026 (publicado com autorização, ligado e testado com 2 clientes)
- **Asset 80474146755728** (conta 4975569556, revisão 1, Approved 18:36 UTC). Baixado × instalado: 181/181 keyframes, 0 pose só num lado, tempo 0, CFrame ≤ 2,4×10⁻⁷, peso/Easing/Loop/Priority iguais, 0 marcadores.
- Ligado: TestePlay 866146266 → 252602892; pré-carga 885899776 → 37803689 (16 publicados). Backup `ServerStorage.Crocodilo_ANTES_Espreita_Publicada`.
- B passa a ver a Espreita antes/depois da Cauda sem cavaleiro na água (antes peso 0). Detalhes e demais mudanças: ficha, seção "Retorno da Cauda".
- **Retorno:** apagar a entrada (ou restaurar o backup). Não apaga o asset.
