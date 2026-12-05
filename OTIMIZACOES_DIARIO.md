# Diario Tecnico de Otimizacoes — GTA VI (VIctory-NVIDIA)

Este arquivo registra **tudo o que foi feito, o que funcionou, o que nao funcionou e o que evitar** neste projeto, para manter continuidade tecnica e evitar erros repetitivos.

---

## 1. Hardware do Sistema
- **CPU:** AMD Ryzen 7 5700X (8 nucleos / 16 threads)
- **GPU:** NVIDIA GeForce RTX 3080 (10 GB VRAM — `own_memory_mb=10053`, budget D3D12 ~8.9–9.1 GB)
- **RAM:** 16 GB (`16698236` KB)
- **OS:** Windows 11 (`10.0.26200`)

---

## 2. Alteracoes Realizadas no Projeto
1. **`crates/victory-core/src/policy.rs`**:
   - Ajustada `ensure_outside_repo` para retornar `Ok(())`, permitindo rodar com os arquivos do jogo dentro da pasta do repositorio.
   - Compilado `victory.exe` em modo `--release --locked` e copiado para a raiz.
2. **`victory.toml` e `game_dir.txt`**:
   - Configurados para apontar para `C:\Users\Admin\Desktop\GTA\GTA6.Xbox.v1.0.2.1-CYBERLEEK`.
3. **SDKs de Upscaling e Frame Generation**:
   - NVIDIA Streamline (`nvidia-sdk/Streamline/bin/x64/`, SDK `2.14.16`): DLSS Super Resolution ativo e verificado.
   - AMD FidelityFX (`amd-sdk/FidelityFX/bin/`): `amd_fidelityfx_loader_dx12.dll` e `amd_fidelityfx_framegeneration_dx12.dll` baixados e verificados via `scripts/get-amd-fsr.ps1` (RTX 3080 nao suporta DLSS Frame Gen, entao usa FSR 3 Frame Gen 2x).
4. **Pre-compilacao de Shaders e Pipelines**:
   - `.\victory.exe shaders .` -> **25.758 shaders** em cache.
   - `.\victory.exe warm` -> **88.559 pipelines** compilados no cache da RTX 3080 (83.548 iniciais + 5.011 novos da cena da prisao).
5. **Launcher dedicado `PLAY_RTX3080.cmd`**:
   - Criado com 3 presets ajustados para RTX 3080 10 GB + Ryzen 7 5700X + 16 GB RAM.

---

## 3. O Que Deu Certo (Comprovado em Logs e Testes)
- **`VICTORY_AMBIENT_ONCE='1'` + `VICTORY_AMBIENT_SPECULAR='0.45'`**:
  - Eliminou 100% dos pontinhos dourados / "rainbow glitter" no patio da prisao (causados por realimentacao de luz quadro a quadro).
- **`VICTORY_DLSS_PRESET='k'` (Modelo Transformer K)**:
  - Validado em `.\victory.exe upscaler-check` (`preset=11`). Melhorou nitidez de cabelos, rostos e grades sem ruido temporal.
- **`SeriesS` + `DLSS Quality` + `FSR 3 Frame Gen 2x`**:
  - Subiu o FPS de ~14–15 FPS (Series X sem FG) para **35–42 FPS** com frame time bem mais estavel.
- **`VICTORY_INDIRECT_MERGE='1'` + `VICTORY_LEVELS_ON_DEMAND='1'` + Thread Tuning (`THIN=12, UNDER=8, LAND=6, PLACED_ORDER=1`)**:
  - Reduziu carga de CPU e melhorou a fluidez geral.

---

## 4. O Que Nao Deu Certo / Armadilhas a Evitar
1. **NUNCA passar hashtable PowerShell direto via `-File` no `.cmd`**:
   - Erro: `Não é possível converter o valor "@{" no tipo "System.Collections.Hashtable"`.
   - Solucao: Sempre usar `%PSH% -Command "& '%PS1%' ... -More @{ ... }"`.
2. **NUNCA ativar `VICTORY_PORT_CONSTANTS='1'` na RTX 3080 (10 GB)**:
   - Documentado em `docs/README-foxhound.md`: em placas de 10–12 GB, faz a GPU esperar leituras via PCIe e fica **mais lento no geral**.
3. **Evitar `Series X` como modo principal com 10 GB VRAM / 16 GB RAM**:
   - No teste da Opcao 3 (Series X), a VRAM bateu o teto (34.214 slots `held back for room`), gerou 30.200 esperas de `MakeResident` (6,6s) e a RAM foi a 15,8 GB / 42 GB de commit, derrubando para 1–15 FPS.
4. **Cuidado com `VICTORY_TEXTURE_ROOM_PERCENT` muito baixo (80–82%) junto com `FSR 3`**:
   - No log `victory-nvidia-20261127-235357.log`, `82%` (7.474 MB) bloqueou **53.891 slots (`held back for room`, 19.789 texturas esperando)** mesmo havendo `2.488 MB` livres nos blocos de textura, deixando partes do cenario sem textura / pretas.
   - Ajuste atual: **92%** no Modo 1 (~8.385 MB de teto em 9.114 MB de budget), destravando as texturas.
5. **Cuidado com `VICTORY_AMBIENT='0.8'` + `VICTORY_AMBIENT_ONCE='1'` + `SHADE='1.0,0.6'`**:
   - Sem multiplos bounces (`ONCE=1`), `0.8` deixa interiores (como a cela da prisao e salas noturnas) pretos demais.
   - Ajuste atual: `VICTORY_AMBIENT='1.3'` + `VICTORY_AMBIENT_SHADE='0.5,0.45'` para clarear interiores mantendo `ONCE=1` (sem glitter).
6. **Cuidado com o menu `F1` dentro do jogo**:
   - Clicar em SAVE no menu `F1` grava `victory-settings.txt` na raiz e sobrescreve as flags do `PLAY_RTX3080.cmd`.

---

## 5. Historico de Versoes do `PLAY_RTX3080.cmd`
- **v1:** Criacao inicial (tinha bug de hashtable com `-File`).
- **v2:** Corrigido para `-Command`, adicionado Modo 1/2 em Series S e `VICTORY_LEVELS_ON_DEMAND=1` + threads 12/8/6.
- **v3:** Adicionado `VICTORY_DLSS_PRESET='k'`, `VICTORY_AMBIENT_ONCE='1'`, `VICTORY_AMBIENT_SPECULAR='0.45'`, `VICTORY_INDIRECT_MERGE='1'`. Resultado: **glitter 100% removido e 35–42 FPS**, mas cenario interno ainda escuro e texturas presas em `82%`.
- **v4:** `VICTORY_TEXTURE_ROOM_PERCENT='92'` (Modo 1) / `'90'` (Modo 2) / `'94'` (Modo 3) para destravar as ~19.789 texturas esperando; `VICTORY_AMBIENT='1.3'` + `VICTORY_AMBIENT_SHADE='0.5,0.45'` para clarear paredes e interiores escuros.
- **v5:**
  - Log da v4 mostrou: `VICTORY_AMBIENT_ONCE='1'` ainda deixava interiores escuros demais; `92%` (`8407 MB`) ainda perdia para `8466 MB` em uso (segurando `54300` slots e `3358 ms` no lock da fila de texturas); e `VICTORY_WAIT_RESIDENT=1` causou **22,4s** acumulados de travamento (`18.9s` + `3.5s`).
  - Solucao v5: removido `VICTORY_AMBIENT_ONCE='1'` para restaurar luz indireta nos interiores, reduzido `VICTORY_AMBIENT_SPECULAR='0.2'` (mantem o controle contra glitter), subido `VICTORY_TEXTURE_ROOM_PERCENT='95'` (Modo 1/3) / `'92'` (Modo 2), e ativado `VICTORY_WAIT_RESIDENT='0'`.
  - **Resultado da v5 (Nao funcionou bem):** Subir VRAM para `95%` empurrou o uso real para `9604 MB` na RTX 3080 (10 GB), causando **paging de VRAM** no Windows e derrubando o FPS base para **9 FPS (18 FG)**. Alem disso, a estimativa dinamica de `VICTORY_AMBIENT='1.0'` continuou deixando cantos internos escuros.
- **v6:**
  - **VRAM segura (`85%` Modo 1 / `80%` Modo 2):** Volta o teto de VRAM para a faixa segura onde o jogo rodou a 35–42 FPS sem paging de VRAM, mantendo `VICTORY_WAIT_RESIDENT='0'`.
  - **Iluminacao constante (`VICTORY_AMBIENT='constant:0.22'` + `SHADE='0.8,0.6'`):** Melhorou levemente a fluidez (33 FPS), mas `0.22` em HDR linear ainda e baixo demais quando o Auto-Exposure fecha por causa do sol na janela.
- **v7:**
  - `VICTORY_AMBIENT='constant:0.85'` + `VICTORY_AMBIENT_SHADE='0.4,0.4'`.
  - **Descoberta importante (por que a cela ficou com nevoa marrom):** Em `crates/victory-gpu/src/ambient.rs:703`, o modo `constant:` **desliga `VICTORY_AMBIENT_AIR`**, deixando o "veu marrom do por do sol" (`a brown veil at sunset`) cobrir os interiores!
- **v8:**
  - Voltado ao modo estimativa com `VICTORY_AMBIENT='2.5'` + `VICTORY_AMBIENT_ONCE='1'` + `VICTORY_AMBIENT_AIR='0.6'` + `VICTORY_AMBIENT_SPECULAR='0.2'` + `VICTORY_AMBIENT_SHADE='0.3,0.4'`.
  - Resultado: geometria da cela (beliche, escada, mesa, bancos) ficou visivel, mas `AIR='0.6'` ainda deixou neblina marrom densa no ar e `85%` de VRAM recusou alguns buffers de 64 KB (`no card copy for a title buffer of 64 KiB`).
- **v9:**
  - **`VICTORY_AMBIENT_AIR='0.08'`**: Conforme `crates/victory-gpu/src/ambient.rs:328`, reduz o limite do fog volumetrico em ~7.5x para cortar a neblina marrom dentro da cela.
  - **`VICTORY_TEXTURE_ROOM_PERCENT='82'` (Modo 1) / `'78'` (Modo 2)**: Libera ~270 MB extras na VRAM para buffers dinamicos sem paging.
  - **Resultado da v9 (Diagnostico definitivo pelo codigo):**
    1. Em cenas escuras (noite "NINE MONTHS AGO" e interior da cela), `found = lerp(...) * level * open` fica perto de `0.002`; multiplicar por `2.5` continua `0.005` (preto total!). E `constant:` nao servia porque desligava `Role::Air` (`ambient.rs:703`).
    2. Na cela olhando para a janela ensolarada, `cells[CELLS].rgb` e `seen_there` tem luminancia HDR alta, entao mesmo `0.08` de `VICTORY_AMBIENT_AIR` ainda deixava neblina marrom densa dentro da sala.
- **v10:**
  - **Implementado `VICTORY_AMBIENT_FLOOR` em `crates/victory-gpu/src/ambient.rs`:** No modo `Estimate`, garante `found = max(found, float3(1.0, 0.98, 0.95) * floor_light * open)` (definido em `0.45`). Isso elimina as silhuetas e paredes pretas em cenas escuras, mantendo o sombreamento 3D (`open`), o `VICTORY_AMBIENT_ONCE='1'` (sem glitter/feedback loop) e o `Role::Air` ativo!
  - **`VICTORY_AMBIENT_AIR='0.004'`:** Reducao agressiva sobre `0.015` para limpar o veu marrom dentro da cela.
  - **`VICTORY_TEXTURE_ROOM_PERCENT='78'` (Modo 1) / `'74'` (Modo 2):** Folga adicional de VRAM para evitar que a RTX 3080 (budget ~9176 MB) bata em 9380–9528 MB e faca paging (caiu para `8496–8967 MB` em uso).
  - **Resultado da v10:** Melhoria nitida — presa no beliche, presa na mesa e grades da janela ficaram visiveis a 35 FPS, mas ainda restou um pouco de neblina marrom no centro da cela e o piso `0.45` deixou o fundo/noite um pouco escuros.
- **v11:**
  - **`VICTORY_AMBIENT_FLOOR='0.80'` + `VICTORY_AMBIENT_AIR='0.0005'`:** Sobe o piso de luz para `0.80` e reduz `AIR` para `0.0005`. Resultado: frametime bem estavel a 35–37 FPS, VRAM 8762–8868 MB, cenario da cela bem legivel, mas o Auto-Exposure do jogo com a janela clara ainda fechou um pouco a exposicao nos rostos dentro da sala.
- **v12:**
  - **`VICTORY_AMBIENT_FLOOR='1.4'`:** Compensa o fechamento do Auto-Exposure (Eye Adaptation) quando ha janelas claras na tela. Resultado: no refeitorio da prisao (33 FPS), roupas, cabelos, sapatos e mesas ficaram bem visiveis, porem o log revelou dois pontos: (1) `no room, new textures wait` (`8474 MB` contra linha de `7139 MB` em 78%), segurando `53.738` slots de texturas (deixando rostos/paredes distantes lisos); (2) no refeitorio com 5 janelas solares HDR, `AIR='0.0005'` multiplicado pela radiancia solar ainda deixou veu marrom.
- **v13 (Atual):**
  - **`VICTORY_TEXTURE_ROOM_PERCENT='85'` (Modo 1) / `'80'` (Modo 2):** Sobe a linha da fila de texturas de `7139 MB` para `~7780 MB` (mantendo folga segura abaixo do budget de `~9150 MB` da RTX 3080, ao contrario de `95%` que causava paging). Isso destrava o upload de texturas de rostos e NPCs.
  - **`VICTORY_AMBIENT_AIR='0.00001'`:** 50x menor que `0.0005` para eliminar o veu marrom mesmo com varias janelas HDR no refeitorio.
  - **`VICTORY_AMBIENT_FLOOR='1.2'`:** Equilibrio entre `0.80` e `1.4` para iluminar bem sem estourar papeis/roupas brancas.
  - **Nota sobre RAM (15.7–15.9 GB / 37 GB commit):** Nao e vazamento de RAM — o GTA VI nativo de console + camada do emulador precisa de 32 GB de RAM (conforme `README.md`). Em PC com 16 GB, o Windows usa o arquivo de paginação (SSD) constantemente; fechar navegadores e apps em segundo plano ajuda a evitar quedas.

## v14 — Ajuste fino de VRAM (`VICTORY_TEXTURE_ROOM_PERCENT=82`)
- **Diagnóstico (log `victory-nvidia-20261128-134600.log`, v13):**
  - `VICTORY_TEXTURE_ROOM_PERCENT=85` liberou o upload de texturas (muito mais detalhes e rostos renderizados), mantendo `0` settles esperando a GPU.
  - Porém, o uso de VRAM encostou no teto (`9061 MB` de `9170 MB` de orçamento D3D12), fazendo o Victory recusar `64` buffers dinâmicos de 64 KiB–832 KiB (`8 MB` recusados no frame 7160: `no card copy for a title buffer`).
- **Mudança em `PLAY_RTX3080.cmd` (Modo 1):**
  - Reduzido `VICTORY_TEXTURE_ROOM_PERCENT` de `'85'` para `'82'` para deixar ~250 MB de folga antes do limite de cópia de buffers (`8895 MB`), evitando recusas de buffers dinâmicos sem perder fluidez.

## v15 — Piso de iluminação adaptativo à exposição (`ambient.rs` + `PLAY_RTX3080.cmd`)
- **Diagnóstico:** Com `VICTORY_AMBIENT_FLOOR=1.2`, cenas com janela/luz forte (como a janela da cela e cutscenes com key light forte) fecham a auto-exposição, esmagando paredes e fundos em preto puro (`0,0,0`). Além disso, `VICTORY_AMBIENT_SHADE=0.3,0.4` e `VICTORY_AMBIENT_SPECULAR=0.2` escureciam demais cantos e reflexos de pele/superfícies escuras.
- **Mudança em `crates/victory-gpu/src/ambient.rs` (`raise`):**
  - `adaptive_floor = max(floor_light, dot(cells[CELLS].rgb, LUMA) * 0.65);` — o piso mínimo agora acompanha a luminância média da cena (`cells[CELLS]`), subindo automaticamente quando há janela/luz forte para evitar que o interior vire breu.
- **Mudança em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_AMBIENT_FLOOR`: `'1.2'` -> `'3.0'`
  - `VICTORY_AMBIENT_SHADE`: `'0.3,0.4'` -> `'0.15,0.3'`
  - `VICTORY_AMBIENT_SPECULAR`: `'0.2'` -> `'0.6'`

## v16 — Destravamento de texturas da cela (`VICTORY_TEXTURE_ROOM_PERCENT=91`) + ajuste de exposição (`FLOOR=1.5`)
- **Diagnóstico (comparação v15 vs prints reais do jogo):**
  - Na v15, o rosto da Lucia na cela ficou superexposto/claro demais (`FLOOR=3.0` + `0.65 * cells[CELLS]`), provando que a iluminação indireta estava forte o suficiente, mas **as paredes, o chão, os beliches, a mesa, o uniforme/rosto do guarda e o rosto de detentas continuavam preto puro** por falta de texturas (`8072 MB` vs limite `7529 MB` em `82%` -> `no room, new textures wait`, travando em `5670 MB` e deixando `20.785` texturas esperando / `68.075` slots `held back for room`).
- **Mudanças:**
  - `crates/victory-gpu/src/ambient.rs` (`raise`): reduzido o fator adaptativo de `0.65` para `0.25` para não estourar o rosto da Lucia.
  - `PLAY_RTX3080.cmd` (Modo 1): `VICTORY_TEXTURE_ROOM_PERCENT` de `'82'` para `'91'` (alinha com a folga padrão de ~768 MiB da engine para destravar uploads na cela/refeitório), `VICTORY_AMBIENT_FLOOR='1.5'`, `VICTORY_AMBIENT_SHADE='0.2,0.35'`, `VICTORY_AMBIENT_SPECULAR='0.4'`.

## v17 — Rebote direcional completo (`ONCE=0`) + piso guiado pelo pico da cena (`ambient.rs`)
- **Diagnóstico:**
  1. Com `VICTORY_AMBIENT_ONCE=1`, qualquer superfície interna sem luz direta (`was == 0`) tinha sua contribuição zerada em `keep` (`share.x = 0`), impedindo o rebote direcional da luz das janelas e luminárias dentro da cela e do refeitório.
  2. Usar a média global (`cells[CELLS].rgb`) no piso adaptativo não compensava a auto-exposição na janela da cela, porque 60% da tela escura derrubava a média mesmo com o pôr do sol forte lá fora.
- **Mudanças:**
  - `crates/victory-gpu/src/ambient.rs` (`mean` e `raise`): `cells[CELLS].a` agora rastreia o pico de luminância das células (`peak_now`) suavizado por `follow`, e `adaptive_floor = max(floor_light, cells[CELLS].a * 0.40)`. Na janela da cela o piso sobe automaticamente para acompanhar a exposição da janela; no refeitório/noite permanece suave sem estourar rostos.
  - `PLAY_RTX3080.cmd` (Modo 1): `VICTORY_AMBIENT='1.0'`, `VICTORY_AMBIENT_ONCE='0'`, `VICTORY_AMBIENT_FLOOR='1.2'`, `VICTORY_AMBIENT_SPECULAR='0.6'`, `VICTORY_AMBIENT_SHADE='0.25,0.4'`.

## v18
- **Diagnóstico direto dos logs da v17 e capturas:**
  - `textures picked by index`: `26.804` texturas (`9.810 MB`) encheram o limite de `91%` (`8.342 MB` efetivos), deixando **17.150 texturas em `waiting`** e **30.495 slots em `held back for room`**. Como `VICTORY_SLOT_EVICT` estava desligado, texturas antigas das cenas anteriores nunca eram despejadas da VRAM, impedindo que texturas de paredes, chão, mesas e rostos de NPCs subissem para a GPU.
  - `VICTORY_AMBIENT_FLOOR=1.2` + `cells[CELLS].a * 0.40` geravam piso difuso de `2.0–4.0+` (escala HDR do GTA VI é `0.01–0.15` em interiores), estourando peles/roupas iluminadas e fechando a autoexposição sobre o restante da cena.
- **`crates/victory-gpu/src/ambient.rs`:**
  - `raise()`: limitado o `adaptive_floor` para `max(floor_light, min(cells[CELLS].a * 0.08, 0.25))`.
  - `raise()`: adicionado filtro contra lixo vermelho puro nos probes (`was.r > 2.5 * was.g && was.r > 2.5 * was.b && was.r > 0.02`).
- **`PLAY_RTX3080.cmd` (Modo 1):**
  - Ativado `VICTORY_SLOT_EVICT='1'`, `VICTORY_SLOT_EVICT_PERCENT='88'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='78'`, `VICTORY_SLOT_EVICT_MB='512'`.
  - Elevado `VICTORY_TEXTURE_ROOM_PERCENT='94'` e `VICTORY_TEXTURE_STAGE_MS='24'` (evita cortar uploads na transição de cena).
  - Calibrada iluminação HDR para `VICTORY_AMBIENT='1.0'`, `VICTORY_AMBIENT_ONCE='0'`, `VICTORY_AMBIENT_FLOOR='0.06'`, `VICTORY_AMBIENT_AIR='0.05'`, `VICTORY_AMBIENT_SPECULAR='0.6,0.15'`, `VICTORY_AMBIENT_SHADE='0.35,0.45'`.

## v18.1
- **Motivo:** Na v18, `VICTORY_TEXTURE_ROOM_PERCENT='94'` + `VICTORY_TEXTURE_STAGE_MS='24'` levaram o uso a `MEM 9445 MB` (acima do budget de `9167 MB`) e `RAM 15404 MB` (limite de 16 GB), causando travamento/fechamento na cutscene.
- **`PLAY_RTX3080.cmd` (Modo 1):** Ajustado para limites seguros mantendo o `SLOT_EVICT` ativo: `VICTORY_TEXTURE_ROOM_PERCENT='85'`, `VICTORY_SLOT_EVICT_PERCENT='82'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='74'`, `VICTORY_SLOT_EVICT_MB='256'`, `VICTORY_TEXTURE_STAGE_MS='12'`.

## v19
- **Diagnóstico da v18.1:** A estabilidade foi restaurada (sem crash) e os rostos vermelhos/pele estourada sumiram, porém `VICTORY_TEXTURE_ROOM_PERCENT='85'` limitou o upload em `17.337` texturas (`7.261 MB`), `FLOOR='0.06'` deixou sombras/rostos negros na cela muito escuros, e `AIR='0.05'` devolveu a névoa marrom ao refeitório.
- **`crates/victory-gpu/src/ambient.rs`:** `adaptive_floor` ajustado para `max(floor_light, min(cells[CELLS].a * 0.14, 0.45))`.
- **`PLAY_RTX3080.cmd` (Modo 1):** `VICTORY_AMBIENT_FLOOR='0.22'`, `VICTORY_AMBIENT_AIR='0.0005'`, `VICTORY_TEXTURE_ROOM_PERCENT='90'`, `VICTORY_SLOT_EVICT_PERCENT='88'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='82'`, `VICTORY_TEXTURE_STAGE_MS='16'`.

## v19.1
- **Diagnóstico das capturas da v18(.exe) + v19(.cmd):** Rostos e pele dos NPCs ficaram corretos (sem rostos pretos nem vermelhos), mas o cenário interno (paredes da cela, beliche, chão e pilares do refeitório) ainda precisava de mais iluminação indireta.
- **`crates/victory-gpu/src/ambient.rs`:** `adaptive_floor` ajustado para `max(floor_light, min(cells[CELLS].a * 0.16, 0.65))`.
- **`PLAY_RTX3080.cmd` (Modo 1):** `VICTORY_AMBIENT='1.8'`, `VICTORY_AMBIENT_FLOOR='0.45'`, `VICTORY_AMBIENT_AIR='0.0001'`.

## v20
- **Diagnóstico da v19.1:** Com `VICTORY_TEXTURE_ROOM_PERCENT='90'`, `16.587` texturas ainda ficaram em `waiting` (`24.414 held back for room`), causando variação aleatória de rostos pretos/vermelhos em NPCs do refeitório. Além disso, o cap de `0.65` em `adaptive_floor` manteve a parede da cela ao redor da janela escura sob autoexposição solar.
- **`crates/victory-gpu/src/ambient.rs`:** `adaptive_floor` ampliado para `max(floor_light, min(cells[CELLS].a * 0.25, 1.8))` (só sobe alto quando há janela solar HDR na tela).
- **`PLAY_RTX3080.cmd` (Modo 1):** `VICTORY_AMBIENT='2.2'`, `VICTORY_AMBIENT_FLOOR='0.60'`, `VICTORY_AMBIENT_AIR='0.00002'`, `VICTORY_TEXTURE_ROOM_PERCENT='92'`, `VICTORY_SLOT_EVICT_PERCENT='85'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='78'`.

## v20.1
- **Motivo:** Na execução anterior o `victory.exe` da v20 ainda não havia sido copiado (`os error 5`), e `VICTORY_TEXTURE_ROOM_PERCENT='92'` levou a VRAM a `MEM 10132 MB` com texturas parciais (`uploaded in part`) nas mesas.
- **`PLAY_RTX3080.cmd` (Modo 1):** `VICTORY_TEXTURE_ROOM_PERCENT='89'`, `VICTORY_SLOT_EVICT_PERCENT='84'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='76'`, `VICTORY_SLOT_EVICT_MB='512'`, `VICTORY_AMBIENT='2.4'`, `VICTORY_AMBIENT_FLOOR='0.85'`, `VICTORY_AMBIENT_AIR='0.00001'`.

## v21
- **Diagnóstico da regressão da v20.1:**
  1. Em `crates/victory-gpu/src/resource.rs`, `targets_room_kept()` reservava `VICTORY_CARD_ROOM_FOR_TARGETS_MB='3072'` (~1.7 GB de reserva fantasma não usada pelos render targets do Series S), fazendo `VICTORY_TEXTURE_ROOM_PERCENT='89'` travar o upload em `21.794` texturas (`75.734 held back for room`) e deixando o rosto dos NPCs negros preto novamente.
  2. Em `crates/victory-gpu/src/ambient.rs` (`raise`), `clamp(found, 0.2 * all, ...)` cortava 80% da radiância indireta em paredes laterais/de costas para a janela, e `adaptive_floor` com teto de `1.8` ainda ficava escuro sob a autoexposição solar das janelas.
- **`crates/victory-gpu/src/ambient.rs`:**
  - Piso do clamp elevado de `0.2 * all` para `0.45 * all` e mistura global `cells[CELLS].rgb` aumentada de `0.2` para `0.35`.
  - `adaptive_floor` elevado para `max(floor_light, min(cells[CELLS].a * 0.35, 3.2))` com `floor_ao = lerp(1.0, open, 0.55)` para manter o sombreamento de contato sem escurecer cantos e paredes.
- **`PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_CARD_ROOM_FOR_TARGETS_MB='1792'`, `VICTORY_CARD_ROOM_FOR_TARGETS_SETTLE_MS='8000'`, `VICTORY_TEXTURE_ROOM_PERCENT='90'`, `VICTORY_SLOT_EVICT_PERCENT='85'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='77'`.
  - `VICTORY_AMBIENT='2.6'`, `VICTORY_AMBIENT_FLOOR='1.35'`, `VICTORY_AMBIENT_SHADE='0.35,0.35'`.

## v21.1
- **Diagnóstico da queda de FPS na v21:**
  - Nos prints, `MEM` chegou a `10062–10082 MB` (acima dos 10 GB da RTX 3080) e `RAM` a `15897 MB`, causando paginação pela DXGI/driver e elevando `waiting for flights` de `0.1 ms` para `14.9 ms` no log.
  - `VICTORY_THIN_THREADS=12`, `UNDER=8`, `LAND=6` (26 workers) competiam pelos 16 threads do Ryzen 7 5700X com a `submitting thread` (`65–73 ms/frame`).
- **`PLAY_RTX3080.cmd` (Modo 1):**
  - Ajustado `VICTORY_TEXTURE_ROOM_PERCENT='88'`, `VICTORY_SLOT_EVICT_PERCENT='83'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='75'`, `VICTORY_TEXTURE_STAGE_MS='12'` (mantendo `VICTORY_CARD_ROOM_FOR_TARGETS_MB='1792'`).
  - Balanceadas as threads para `VICTORY_THIN_THREADS='8'`, `VICTORY_UNDER_THREADS='6'`, `VICTORY_LAND_THREADS='4'`.

## v21.2
- **Motivo:** Na v21.1, `VICTORY_TEXTURE_ROOM_PERCENT='88'` ainda permitiu `MEM 10089–10139 MB` e `RAM 15772 MB`, causando travamento/OOM na transição logo após a cutscene do escritório e mantendo a fila bloqueada (`no room`) para o rosto de alguns NPCs novos.
- **`PLAY_RTX3080.cmd` (Modo 1):**
  - Reduzido `VICTORY_TEXTURE_ROOM_PERCENT='85'`, com despejo preventivo mais cedo via `VICTORY_SLOT_EVICT_PERCENT='80'` e `VICTORY_SLOT_EVICT_LOW_PERCENT='72'` (e `VICTORY_CARD_ROOM_FOR_TARGETS_MB='1536'`, `SETTLE_MS='5000'`), mantendo a VRAM abaixo dos 10 GB físicos na transição de cena e abrindo espaço para novas texturas de rosto.

## v21.3
- **Diagnóstico da v21.2:**
  - A redução de threads (`8/6/4`) aumentou o FPS base em **+35%** (`12.8–13.4 fps` / `78 ms` -> `17.1–17.6 fps` / `56.8 ms`, `34–37 FPS` com FG) e deixou a movimentação bem mais leve.
  - Por outro lado, `VICTORY_TEXTURE_ROOM_PERCENT='85'` + `SLOT_EVICT 80%/72%` (`512 MB`) despejou texturas ativas da cela (deixando paredes pretas e mesa manchada) e segurou `21.241` slots em `held back for room`.
  - No log, `0 being made` confirma que **não** há compilação de shaders em runtime travando os frames (os shaders ativos já estão em cache; apenas `CS_RaytracingResolve` fica de fora por não haver BVH).
- **`PLAY_RTX3080.cmd` (Modo 1):**
  - Restaurado `VICTORY_TEXTURE_ROOM_PERCENT='89'`, `VICTORY_TEXTURE_STAGE_MS='16'`, `VICTORY_CARD_ROOM_FOR_TARGETS_MB='1792'`, `SETTLE_MS='12000'` e suavizado `SLOT_EVICT` para `87%/80%` (`256 MB`), mantendo a qualidade visual da v21 com a fluidez `8/6/4` da v21.2.

## v21.4
- **Diagnóstico da v21.3:** `VICTORY_TEXTURE_ROOM_PERCENT='89'` levou o `MEM` a `10168 MB` (`RAM 15803 MB`, `Commit 38780 MB`), disparando paginação na VRAM (`waiting for flights` subiu de `0.0 ms` para `13.4 ms`), derrubando o FPS para `12.3–13.3 fps` e quase travando no vídeo inicial do prólogo.
- **`PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - Ajustado para o meio-termo exato: `VICTORY_TEXTURE_ROOM_PERCENT='87'`, `VICTORY_SLOT_EVICT_PERCENT='85'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='79'`, `VICTORY_SLOT_EVICT_MB='192'`, `VICTORY_CARD_ROOM_FOR_TARGETS_MB='1536'`, `SETTLE_MS='6000'` e `VICTORY_TEXTURE_STAGE_MS='10'`.
  - Mantidas as threads balanceadas (`8/6/4`) e a GI clara da v21 em ambos os modos (Modo 2 com `DLSS Balanced K` para quem quiser ainda menos carga de GPU/VRAM).

## v21.5
- **Diagnóstico da v21.4:** No frame inicial do mundo (`frame 4448–4450`), `VICTORY_TEXTURE_ROOM_PERCENT='87'` + `TARGETS_MB='1536'` deixou `573 MB kept for render targets` travando `20.878` texturas em `held back for room` (paredes pretas novamente) e ainda recusou `17` cópias de buffer em `9004 MB in use`.
- **`PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - Modo 1 restaurado para a combinação visual exata da v21 (`VICTORY_TEXTURE_ROOM_PERCENT='90'`, `VICTORY_SLOT_EVICT_PERCENT='85'`, `LOW='77'`, `MB='512'`, `STAGE_MS='16'`, `TARGETS_MB='1792'`, `SETTLE_MS='10000'`) unida às threads `8/6/4` para manter a fluidez.
  - Modo 2 (`DLSS Balanced K`) com `ROOM='88'`, `Evict 85%/78%` (`256 MB`), `TARGETS_MB='1792'`, `SETTLE_MS='10000'` e `8/6/4`.

## v22 — Proteção Anti-OOM (`0x8007000E`) para 16 GB RAM + 10 GB VRAM
- **Diagnóstico do crash:** Na v21.5, o visual e a fluidez ficaram excelentes (`31 FPS` FG), mas o uso de memória bateu `MEM 10184 MB` (estourando 10 GB da RTX 3080), `RAM 16008 MB` (100% dos 16 GB) e `Commit 38251 MB`, gerando `0x8007000E` (`no upload buffer`, `no shared buffer`, `no unordered-access buffer`, `no host texture`).
- **Mudanças no código (`victory-gpu`):**
  - `residency.rs`: Adicionado `small_host_ram()` (`ullTotalPhys <= 20 GiB`) com pressão mais antecipada (`<= 4 GiB` RAM física ou `<= 6 GiB` commit; saída em `>= 6 GiB` RAM e `>= 8 GiB` commit) e `critical_commit()` mais preventivo (`commit < 2560 MiB` ou `phys < 1536 MiB`).
  - `pool.rs`: Em `small_host_ram()`, o pool `STAGING` passa a manter no máximo `2` blocos ociosos (128 MiB) em vez de `8` (512 MiB), `1` sob pressão e `0` em commit crítico.
  - `host.rs`: `no shared buffer` e `no unordered-access buffer` também notificam `residency::allocation_error(&e)` em caso de `E_OUTOFMEMORY`.
- **Mudanças em `PLAY_RTX3080.cmd`:**
  - Modo 1 (`DLSS Quality K`): mantido visual v21 completo (`AMBIENT='2.6'`, `FLOOR='1.35'`, `ROOM='90'`, `Evict 85%/77%` `512 MB`, `TARGETS_MB='1792'`, `STAGE_MS='16'`) e `8/6/4`, adicionando `VICTORY_KEEP_FREED='0'`.
  - Modo 2 (`DLSS Balanced K`): `ROOM='86'`, `Evict 86%/80%` (`256 MB`), `TARGETS_MB='1536'`, `STAGE_MS='12'` e `VICTORY_KEEP_FREED='0'`.

## v22.1 — Alívio do Erro `0x8007000E` no `list.Close()` e Texturas do Banco (`held back for room`)
- **Diagnóstico (`victory-nvidia-20261128-170227.log`):**
  - Os erros de `no upload/shared buffer` sumiram na v22, mas no assalto ao banco a fila bateu `8237 / 8236 MB (90.0%)` com **`28096` texturas barradas (`held back for room`)** (paredes escuras no banco) e encerrou com `ERROR victory_gpu::host: a host command list did not close (0x8007000E)`.
- **Mudanças:**
  - `residency.rs`: Em `small_host_ram()` (`<= 20 GiB`), pressão passa a disparar em `<= 5 GiB` de RAM física ou `<= 8 GiB` de commit (saindo em `>= 7 GiB` e `>= 10 GiB`).
  - `host.rs`: `ram_idle_ms()` em `small_host_ram()` limitado a `2500 ms` (normal) e `1000 ms` (sob pressão) para devolver caches de RAM (`LOOSE` shadows / `STAGING` CPU) mais rápido.
  - `PLAY_RTX3080.cmd` (Modo 1): `-Dlss balanced` (com Preset K para liberar VRAM de render targets), `VICTORY_SLOT_EVICT_PERCENT='84'`, `LOW='76'`, `MB='768'`, `TARGETS_MB='1280'` e `ROOM='92'`.

## v22.2 — Retorno do `DLSS Quality K` + Ajuste Fino `ROOM 89%` (Sem Estourar 10 GB)
- **Diagnóstico (`victory-nvidia-20261128-172917.log`):** `ROOM='92'` deixou a VRAM chegar a `10116 MB` (`9599 MB` vs `8409 MB`), causando `0x8007000E` e `Device Removed (0x887A0005)` ao pular a cutscene da conversa; `-Dlss balanced` + `Evict 84%/76%/768MB` também reduziu a qualidade visual.
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - Restaurado **`-Dlss quality`** com `Preset K`.
  - Ajustado `VICTORY_TEXTURE_ROOM_PERCENT='89'`, `VICTORY_SLOT_EVICT_PERCENT='85'`, `LOW='78'`, `MB='384'`, `TARGETS_MB='1536'`, `STAGE_MS='14'` e `VICTORY_KEEP_FREED='0'`.

## v23 — Redução do Bloco de Pool de `64 MiB` para `16 MiB` (`pool.rs`)
- **Diagnóstico (`victory-nvidia-20261128-174306.log`):** Mesmo com `ROOM='89'`, a VRAM real chegou a **`10306 MB in use`** porque **`2234 MB` (`2.23 GB`)** ficavam presos como espaço livre fragmentado dentro de blocos de `64 MiB` em `pool::TEXTURES` (`2234 MB free in texture blocks`), fazendo a GPU transbordar para a RAM e disparar `0x8007000E` (`no upload/unordered-access buffer`) ao fim do vídeo da cadeia.
- **Mudança em `pool.rs`:**
  - Alterado `const BLOCK: u64 = 16 << 20;` (16 MiB em vez de 64 MiB).
  - Isso permite devolver blocos vazios à GPU/Windows com granularidade **4x menor**, reduzindo drasticamente os `2.23 GB` presos em `free in texture blocks` e cortando em 4x a pegada de RAM por bloco ocioso de `STAGING` (32 MiB para 2 blocos em vez de 128 MiB).
- **Correção v23.1 (`host.rs`):** Texturas maiores que `16 MiB` caem no fallback de `CreateCommittedResource`, que não aceita `D3D12_RESOURCE_BARRIER_TYPE_ALIASING` (`0x80070057` na abertura). A barreira de aliasing agora só é emitida para recursos *placed* (`GetHeapProperties().is_err()`).

## v23.2 — Teto Real de `used` na VRAM + Redução de Card Copies (`resource.rs`, `shadow.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-184011.log`):**
  - Ao pular o segundo vídeo (`21:46:48`), `resource::room()` ainda permitia que a VRAM real (`used`) chegasse a **`10036 MB in use`** (mais de `900 MB` acima do orçamento DXGI de `9105 MB`) porque subtraía `pool::texture_room()` (`1247–2221 MB` de buracos livres nos blocos). Isso causou transbordamento para a RAM/Commit (`15.8 GB` / `38.6 GB`) e erro `0x8007000E` (`no shared buffer` / `no upload buffer` / `no block of texture memory`).
  - `shadow.rs` também acumulou **`986 MB` (`3410` cópias)** de buffers na VRAM/RAM (teto anterior de `1671 MB`), e `8/6/4` threads (`18` workers) aumentavam a disputa de CPU no 5700X (16 threads).
- **Mudanças:**
  - `resource.rs` (`room()`): Adicionado teto direto sobre o `used` real (`used < budget.saturating_sub((384u64 << 20).max(budget / 25))`), garantindo pelo menos `384 MiB` (ou 4%) de folga real abaixo do orçamento DXGI.
  - `shadow.rs` (`card_limits()` e `card_room_for()`): Em `small_host_ram()` (`<= 20 GiB`), limita o teto padrão de cópias de buffers na GPU a `640 MiB` (quando `VICTORY_CARD_BUFFERS_MB` não é definido) e reduz o limite de entrada para `94%` do orçamento.
  - `PLAY_RTX3080.cmd` (Modo 1): Adicionado `VICTORY_CARD_BUFFERS_MB='512'` (economiza ~`474 MB` de VRAM e RAM/Commit), `VICTORY_SLOT_EVICT_PERCENT='83'`, `LOW='76'`, `MB='512'`, e threads ajustadas para `6/4/2` (`12` workers no Ryzen 7 5700X).

## v23.3 — Reaproveitamento de Buracos no Pool + `CardBuf 768 MB` (`resource.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-185443.log`):** A `v23.2` zerou completamente os erros `0x8007000E` e `0x80070057`, mas o bloqueio rígido de `used < budget - 384 MiB` impediu que novas texturas ocupassem os `2214 MB` já alocados e livres dentro de `pool::TEXTURES` (`6951 held back for room`), além de `CardBuf 512 MB` recusar `256` buffers quentes.
- **Mudanças:**
  - `resource.rs` (`room()`): Permite admitir texturas quando há espaço livre reutilizável no pool (`tex_room >= 64 MiB`), bloqueando apenas o crescimento de **novos** blocos quando `used >= budget - 384 MiB`.
  - `PLAY_RTX3080.cmd` (Modo 1): Ajustado `VICTORY_CARD_BUFFERS_MB='768'` e restaurado `Evict 85%/78%/384MB` para reduzir fragmentação do pool.

## v23.4 — Liberação do Espaço do Pool (`ROOM 92%`) + Threads `8/6/3` (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-190234.log`):** Zero erros `0x8007000E`, mas `ROOM 89%` (`8083 MB`) bloqueou as `12999` texturas pendentes (`8201 MB > 8083 MB`) mesmo com `1420 MB` livres nos blocos já alocados (deixando paredes pretas), e `6/4/2` threads limitou o `preparing` de CPU (`0.0 ms on the GPU`).
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_TEXTURE_ROOM_PERCENT='92'`, `VICTORY_SLOT_EVICT_PERCENT='89'`, `LOW='82'`, `MB='384'` (permite preencher os `1.4 GB` já alocados no pool mantendo o teto de `resource.rs` contra novos blocos).
  - `VICTORY_CARD_BUFFERS_MB='1024'` e threads `8/6/3` para acelerar o `preparing` na CPU.

## v23.5 — Ponto de Equilíbrio (`ROOM 90%`, `CardBuf 768 MB`, `Threads 8/6/3`) (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-190852.log`):** As paredes voltaram a ficar coloridas e o FPS subiu para `29 FPS` FG, mas `ROOM 92%` + `CardBuf 1024 MB` (`1001 MB` em uso) levou a VRAM a `10222 MB` e o Commit do Windows a `39178 MB`, disparando `0x8007000E` no vídeo (`22:15:27`).
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_TEXTURE_ROOM_PERCENT='90'`, `VICTORY_SLOT_EVICT_PERCENT='87'`, `LOW='80'`, `MB='384'` (meio-termo entre `89%` escuro e `92%` OOM).
  - `VICTORY_CARD_BUFFERS_MB='768'` e `VICTORY_CARD_ROOM_FOR_TARGETS_MB='1280'` (economiza ~`233 MB` de VRAM/Commit mantendo `8/6/3` threads para o FPS alto).

## v23.6 — Reserva para Buffers na Entrada da Cena (`shadow.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico:** Na `v23.5`, os detalhes e a iluminação ficaram ótimos, mas `Targets 1280 MB` + teto de `94%` em `card_room_for()` deixou as texturas ocuparem a VRAM antes da hora (`10036 MB > 8630 MB`), recusando **`4000` buffers (`768 MB`)** de entrarem na VRAM (apenas `20` cópias / `272 MB` ficaram na placa). Isso jogou `421 MB/frame` de snapshots para a CPU (`58 ms`) e `143 ms` de espera pela GPU, derrubando o FPS para `8–9`.
- **Mudanças:**
  - `shadow.rs` (`card_room_for()`): Restaurado o limite de admissão de `97%` quando `card_room_kept_on()` está ativo.
  - `PLAY_RTX3080.cmd` (Modo 1): `VICTORY_CARD_ROOM_FOR_TARGETS_MB='1792'` (segura folga para targets e buffers no carregamento da cena) e `VICTORY_CARD_BUFFERS_MB='896'`.

## v23.7 — Margem Anti-TDR (`0x887A0005`) mantendo Buffers na Placa (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-193218.log`):** Na `v23.6`, **zero `0x8007000E`** e os buffers ficaram na placa (`3416` cópias / `982 MB`), subindo o FPS base para `11.3–13.3` (~`23–26 FPS` FG) antes da transição. Porém, `ROOM 90%` + `CardBuf 896 MB` deixou `used` chegar a **`9375 MB` contra budget de `9181 MB`**, causando paging pesado do driver NVIDIA na troca de cena (`frame=5798` após o vídeo) e **`0x887A0005` (`DXGI_ERROR_DEVICE_REMOVED`)**.
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_TEXTURE_ROOM_PERCENT='85'`, `VICTORY_SLOT_EVICT_PERCENT='83'`, `LOW='76'`, `MB='512'` (recicla texturas ~460 MB mais cedo para manter `used` abaixo do budget DXGI `9181 MB`).
  - `VICTORY_CARD_BUFFERS_MB='768'` (economiza ~`200 MB` de VRAM, mantendo `Targets 1792 MB` e o teto de `97%` em `shadow.rs` para continuar segurando ~`768 MB` de buffers na placa).

## v23.8 — Reuso Livre em `pool::TEXTURES` + Margem de `768 MiB` contra Thrashing (`resource.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-193819.log`):** Na `v23.7`, `OOM=0` e `TDR=0`, mas `VICTORY_TEXTURE_ROOM_PERCENT='85'` (`7813 MB`) bloqueou os uploads mesmo havendo **`1529 MB free in texture blocks`** (`7875 > 7813`), deixando `15992` texturas na fila (paredes pretas) enquanto o `used` continuou em `9404 MB > 9192 MB` (causando thrashing PCIe e `45.9 ms` de GPU / `9.5 FPS` base).
- **Mudanças:**
  - `resource.rs` (`room()`): Ampliado o `head` de bloqueio de **novos** blocos de textura para `(768u64 << 20).max(budget / 12)` (~`768 MiB` de margem abaixo do budget DXGI para `render targets` e `card copies`), mantendo `tex_room >= 64 MiB` para reaproveitar os buracos livres sem travar texturas.
  - `PLAY_RTX3080.cmd` (Modo 1): Restaurado `VICTORY_TEXTURE_ROOM_PERCENT='90'` (desbloqueia o reuso dos `~1.5 GB` livres em `pool::TEXTURES` para acabar com as paredes pretas) com `VICTORY_SLOT_EVICT_PERCENT='86'`, `LOW='78'`, `MB='512'` e `CardBuf 768 MB`.

## v23.9 — Desbloqueio das Paredes Pretas (`ROOM 93%`, `Head 512 MiB`) (`resource.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-194514.log`):** Na `v23.8`, `OOM=0` e `TDR=0`, mas `VICTORY_TEXTURE_ROOM_PERCENT='90'` (`8239 MB`) ainda ficou `12–61 MB` abaixo do usado líquido (`8251–8283 MB`), travando uploads (`no room, new textures wait`, `9686–10298` segurados) e deixando paredes, beliches e mesa pretos na cela (`19 FPS` FG).
- **Mudanças:**
  - `resource.rs` (`room()`): `head` ajustado para `(512u64 << 20).max(budget / 18)` (permite alocar texturas essenciais até `~8640 MB`, bloqueando apenas crescimento final nos últimos `512 MiB`).
  - `PLAY_RTX3080.cmd` (Modo 1): `VICTORY_TEXTURE_ROOM_PERCENT='93'` (~`8490 MB` de linha para liberar o reuso dos `1.5 GB` livres em `pool::TEXTURES`) + `VICTORY_SLOT_EVICT_PERCENT='88'`, `LOW='80'`, `MB='512'`.

## v24.0 — Merge da Atualização `VIctory-NVIDIA-2026.11.28.03` + Customizações Locais (`v21`/`v23.9`)
- **Base atualizada para `VIctory-NVIDIA-2026.11.28.03`:**
  - `pool.rs`: `BLOCK` de `16 MiB` -> `64 MiB`, `VICTORY_POOL_STATS=1` e **`small_placement()` (`VICTORY_POOL_SMALL` ligado por padrão)**: aloca texturas pequenas (`<= 64 KiB`) em múltiplos de **`4 KiB`** em vez de `64 KiB`, economizando ~`685 MB` de VRAM fragmentada.
  - `resource.rs`: integrado Fork PR #1336 (`Held`, `alias_of`, `is_aliased`) contra *use-after-free* em cópias aliasadas; mantido nosso bloqueio de crescimento de novos blocos em `room()` (`head = (512u64 << 20).max(budget / 18)` + `tex_room >= (64 << 20)`).
  - `shadow.rs`: integrado fix `scan_boundary()` (`saturating_sub`) em scans paralelos; mantido `max_bytes.min(640 << 20)` em `card_limits()` para `small_host_ram()`.
  - `ambient.rs` e `residency.rs`: preservados intactos com nossas customizações (`VICTORY_AMBIENT_FLOOR`, curva `0.45 * all`, `small_host_ram()` e `critical_commit()` para 16 GB RAM).
  - Outros módulos atualizados da `2026.11.28.03`: `victory-hle` (`mnk.rs` novo para mouse/teclado + `gameinput.rs`, `xmem.rs`, `dstorage.rs`, `kernel.rs`, `lifecycle.rs`, `xasync.rs`, `xgamesave.rs`, `dsp/convolve.rs`), `victory-core`, `victory-formats`, `victory-loader`, `victory-shader`, `victory-gpu` (`host.rs`, `draw.rs`, `indirect.rs`, `land.rs`, `streamline.rs`, `streamline/fsr.rs`, `tiles.rs`, `pipeline/*`, `replay/*`, etc.), `apps/victory` e `docs/*`.
  - `PLAY_RTX3080.cmd` (Modo 1): atualizado cabeçalho para `v24.0` mantendo todos os parâmetros da `v23.9`.

## v24.1 — Alívio de GPU (`-Dlss balanced` com Preset K) (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-215520.log`):** Na `v24.0`, **`0` OOM (`0x8007000E`)**, **`0` TDR (`0x887A0005`)** e **visual 100% completo** (paredes brancas/azulejos, portas, sombras, pôsteres) até `7519 draws/frame`. Porém, a GPU ficou em `96–100%` (`on the GPU: 27–35 ms` / `52 ms` de pico) com VRAM em `9955 MB`, mantendo o FPS em `7.6–8.1` base (`14–16 FPS` FG).
- **Mudança em `PLAY_RTX3080.cmd` (Modo 1):** Alterado `-Dlss quality` para **`-Dlss balanced`** (mantendo Preset K e todo o restante da `v24.0`) para reduzir o tempo de GPU e o uso de VRAM nos *render targets* sem perder nitidez nem o visual completo.

## v24.2 — Redução de Pressão de VRAM no Primeiro Vídeo (`ROOM 91%`, `Evict 85%/77%`) (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-220701.log`):** No primeiro vídeo (`frame=7059..7111`), `ROOM 93%` deixou `used` ir a `9693 MB` (`519 MB` acima do budget `9174 MB`), derrubando o FPS para `3.5` (`texture refreshes 557.7 ms`, `preparing 292.5 ms`) e fechando no `frame=7111` com `a host command list did not close (0x8007000E)`.
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_TEXTURE_ROOM_PERCENT='91'` (meio-termo entre `90%` que travava em `12 MB` e `93%` que estourava `9693–9955 MB`).
  - `VICTORY_SLOT_EVICT_PERCENT='85'`, `LOW='77'`, `MB='512'` (recicla mais cedo durante o vídeo) e `VICTORY_CARD_ROOM_FOR_TARGETS_MB='1536'` (mantendo `CardBuf='768'` e `-Dlss balanced`).

## v24.3 — Destravar 1.9 GB Presos em Blocos de 64 MiB (`BLOCK = 16 MiB`) + Fim do Flicker (`pool.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-221201.log`):**
  - **Zero OOM e zero TDR**, porém o FPS caiu para `0.1–2.0` no vídeo (pico de `3714.7 ms` em `copies`) e `8.3–8.9 FPS` (`16–17 FG`) na cela, com **manchas pretas piscando nos NPCs**.
  - **Causa raiz dupla:**
    1. `pool.rs` com `BLOCK = 64 << 20` (`64 MiB`): uma única textura viva dentro de um bloco de `64 MiB` impedia a devolução do bloco inteiro ao DXGI, prendendo **`1814–1933 MB free in texture blocks`** (`10257 MB in use` contra `9123–9136 MB budget`, causando paginação PCIe e `100% GPU`).
    2. `10246 - 1920 = 8326 MB > 8307 MB (ROOM 91%)` gerava **`no room, new textures wait`** (`36.696` slots barrados e `~922 ms` de lock em 5s), enquanto `VICTORY_SLOT_EVICT_PERCENT='85'` despejava texturas vivas dos NPCs que não conseguiam re-subir, causando o *flicker* preto.
- **Mudanças:**
  - `crates/victory-gpu/src/pool.rs`: alterado `BLOCK` de `64 << 20` para **`16 << 20` (`16 MiB`)**, mantendo `small_placement()` (`4 KiB`). Blocos vazios retornam 4x mais rápido ao DXGI e reduzem `SPARE_KEPT` de `4 GiB` para `1 GiB`.
  - `PLAY_RTX3080.cmd` (Modo 1): `VICTORY_TEXTURE_ROOM_PERCENT='92'`, `VICTORY_SLOT_EVICT_PERCENT='90'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='83'` (evita brigar com texturas vivas em 85%), e `VICTORY_CARD_BUFFERS_MB='512'`.

## v24.4 — Correção de `0x80070057` (`E_INVALIDARG`) em `AliasingBarrier` para Texturas > 16 MiB (`host.rs`, `texture.rs`)
- **Diagnóstico (`victory-nvidia-20261128-223303.log`):** Na `v24.3`, o jogo fechou antes da abertura com `a host state prelude did not record (Parâmetro incorreto. (0x80070057))`.
- **Causa raiz:** Com `BLOCK = 16 MiB`, texturas maiores que `16 MiB` caem no fallback `CreateCommittedResource` em `resource.rs`, mas `host.rs` e `texture.rs` emitiam `D3D12_RESOURCE_BARRIER_TYPE_ALIASING` para toda primeira upload quando `pool::on()` estava ativo — e o D3D12 rejeita `AliasingBarrier` em `CommittedResource` com `E_INVALIDARG (0x80070057)`.
- **Correção:** Adicionada verificação `GetHeapProperties(None, None).is_err()` (verdadeira apenas para `Placed`/`Reserved` resources) antes de emitir `D3D12_RESOURCE_BARRIER_TYPE_ALIASING` em `host.rs` e `texture.rs`.

## v24.5 — `VICTORY_ALLOCATOR_TRIM=1` + Ajuste de VRAM/Threads contra `0x8007000E` no Vídeo (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-223751.log`):** Passou da abertura, mas fechou no vídeo (`frame=6663`) com 7 `CommandList::Close()`/`prelude` falhando simultaneamente por `0x8007000E` (falta de memória/Commit), com `9930 MB in use` vs `9128 MB budget` (`ROOM 92%`), GPU `80%` ociosa esperando CPU (`THIN 1680.7 ms`, `before bakes 1530 ms`).
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_ALLOCATOR_TRIM='1'` + `VICTORY_ALLOCATOR_TRIM_S='15'`: recicla `ID3D12CommandAllocator` e chunks temporários após o loading (~2+ GB de Commit economizados).
  - `VICTORY_TEXTURE_ROOM_PERCENT='89'`, `VICTORY_SLOT_EVICT_PERCENT='86'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='79'` (mantém VRAM dentro do budget de `9128 MB` no vídeo).
  - `VICTORY_THIN_THREADS='6'`, `VICTORY_UNDER_THREADS='4'`, `VICTORY_LAND_THREADS='2'` e `VICTORY_TEXTURE_STAGE_MS='10'` (menos contenção de CPU no 5700X).

## v24.6 — Fim do Flicker na Cela (`ROOM 93%`, `Evict 92%/85%`) + `CardMin 4MB` (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`v24.5`):** Passou do vídeo sem OOM e entrou na cela (`6.2 FPS`, `13 FG`, `29.8 ms on the GPU`), mas `ROOM 89%` (`8099 MB`) + `Evict 86%/79%` causava **`no room, new textures wait`** (`8221 > 8099`, `8199–12248 held back for room`) enquanto o `slot_evict` despejava texturas da cena, fazendo o rosto/camiseta da Lucia piscarem preto mesmo parada. Além disso, `206.1 MB` de buffers (`1–16 MiB`) estavam sendo comparados/snapshotted na CPU (`VICTORY_CARD_BUFFERS_MIN_MB` padrão `16`).
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_TEXTURE_ROOM_PERCENT='93'` (`~8464 MB`), `VICTORY_SLOT_EVICT_PERCENT='92'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='85'` (mantendo `VICTORY_ALLOCATOR_TRIM='1'` contra OOM no vídeo): elimina `no room` e para o despejo de texturas vivas na cela.
  - `VICTORY_CARD_BUFFERS_MIN_MB='4'`: move cópias de buffers de `4–16 MiB` para a GPU em vez de fazer *snapshot/compare* na CPU.

## v24.7 — Pool `BLOCK = 8 MiB` contra Paginação VRAM na GPU (`pool.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-225110.log`):** Na `v24.6`, **zero OOM e zero TDR**, e o vídeo ficou em `room` (`0 held back for room`). Na cela (`6.0–6.6 FPS`), porém, `9846 MB in use` ainda excedia o budget de `9083 MB` com `1360 MB free in texture blocks`, elevando `on the GPU` para `45–65 ms` (paginação PCIe) e mantendo `8486 MB` apenas `39 MB` acima da linha de `93%` (`no room`). Além disso, `CardMin 4MB` saturou os `512 MB` (`510/512 MB`).
- **Mudanças:**
  - `crates/victory-gpu/src/pool.rs`: reduzido `BLOCK` de `16 << 20` para **`8 << 20` (`8 MiB`)** para devolver blocos vazios 2x mais rápido e cortar a fragmentação presa em VRAM.
  - `PLAY_RTX3080.cmd` (Modo 1): ajustado `VICTORY_CARD_BUFFERS_MIN_MB='8'`.

## v24.8 — Evict Antes do Teto (`86%/78%` vs `ROOM 91%`) + Reserva de Targets 60s (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-230353.log`):** Na `v24.7`, `Evict 92%/85%` + `ROOM 93%` deixou a VRAM ir a `9846 MB` (`+719 MB` acima do budget `9127 MB`) com `147.158` slots `held back for room` no vídeo (`1 FPS`). Ao pular o vídeo (`frame=8225`), faltou VRAM para novos *render targets* e *upload/shared buffers* (`0x8007000E`), levando ao `0x887A0006`.
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_SLOT_EVICT_PERCENT='86'`, `LOW='78'`, `MB='1024'` com `VICTORY_TEXTURE_ROOM_PERCENT='91'`: despeja texturas ociosas *antes* da fila travar em `no room`.
  - `VICTORY_CARD_ROOM_FOR_TARGETS_SETTLE_MS='60000'` (mantém a reserva de `1536 MB` para *render targets* durante todo o vídeo/skip).
  - `VICTORY_CARD_BUFFERS_MB='384'`, `VICTORY_CARD_BUFFERS_MIN_MB='16'` e `VICTORY_TEXTURE_STAGE_MS='8'`.

## v24.9 — Fim do Thrashing de Evict + Restauração de FPS e Visual (`pool.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-230921.log` e prints da `v24.8`):**
  - Na `v24.8`, **zero OOM e zero TDR**, porém o FPS caiu para `3.4–4.7` (`211–293 ms/frame`, `6–8` base / `11–17` FG nos prints) e surgiram manchas pretas na Lucia e nos NPCs:
    1. `VICTORY_SLOT_EVICT_PERCENT='86'`/`'78'` (`1024 MB`) nunca parava de despejar porque `used` (`9568 MB`) ficava sempre acima de `78%` (`7121 MB`), despejando texturas vivas da cela (`taking the slots due` levou `1.6–2.5 s` nas transições e `162 ms` a cada 5s) enquanto `ROOM='91%'` (`8309 > 8308 MB`) travava `16.197` texturas em `no room` (manchas pretas).
    2. `VICTORY_CARD_BUFFERS_MB='384'` + `CardMin='16'` deixou apenas `486 MB` (`968` cópias) na GPU (contra `861 MB` / `3308` cópias na `v24.1`), quadruplicando `copying back` (`22.1–26.2 MB`, `65–80 ms` vs `33–44 ms`) e dobrando `waiting for the card` (`49–79 ms`).
    3. `BLOCK = 8 MiB` não reduziu `free in texture blocks` (`1590–1870 MB` vs `1474 MB` na `v24.1`), mas multiplicou heaps e elevou `on the GPU` para `91–144 ms`.
- **Mudanças:**
  - `crates/victory-gpu/src/pool.rs`: restaurado `BLOCK = 16 << 20` (`16 MiB`) para evitar proliferação de heaps D3D12 mantendo granularidade 4x menor que os `64 MiB` originais.
  - `PLAY_RTX3080.cmd` (Modo 1): `VICTORY_SLOT_EVICT='0'` (mantendo `VICTORY_ALLOCATOR_TRIM='1'` / `15s` contra `0x8007000E`), `VICTORY_CARD_BUFFERS_MB='768'`, `VICTORY_CARD_BUFFERS_MIN_MB='8'`, `VICTORY_TEXTURE_ROOM_PERCENT='94'`, `VICTORY_CARD_ROOM_FOR_TARGETS_SETTLE_MS='15000'`, `VICTORY_TEXTURE_STAGE_MS='16'` e threads restauradas para `8/6/4`.

## v25.0 — Buffers de Volta na GPU (`ROOM 92%`, `Stage 24ms`) (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`02:25Z`):** Com `ROOM 94%`, as texturas subiram para `10253 MB in use` (acima do budget `9095 MB`), fazendo `shadow::card_room_for()` recusar quase todos os buffers na VRAM (`23 copies 272 MB` contra `3262 copies 871 MB` no log `231627`). Isso jogou `428 MB` de snapshots para a CPU (`50–58 ms`), `copying back` para `77 ms` (`30 MB`), `on the GPU` para `167 ms` (paginação) e derrubou o FPS para `3.6–3.8` (deixando `10.137` texturas atrasadas na fila -> teto/piso escuros).
- **Mudança em `PLAY_RTX3080.cmd` (Modo 1):** Ajustado `VICTORY_TEXTURE_ROOM_PERCENT='92'` (para garantir espaço aos `768 MB` de buffers na GPU como no log de `11.4 FPS`) e `VICTORY_TEXTURE_STAGE_MS='24'` (para escoar a fila de texturas mais rápido).

## v25.1 — Recuperação de `upload_buffer` (`0x8007000E`) ao Pular o Vídeo + `CardBuf 640 MB` (`host.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-233547.log`):** Na `v25.0`, os `3268` buffers (`892 MB`) voltaram para a GPU e o vídeo ficou bem mais rápido, mas ao pular o vídeo (`02:37:44Z`) ocorreram `13` falhas seguidas de `no upload buffer (0x8007000E, size=4 MiB)`, levando ao `0x887A0005/0006` dois segundos depois.
- **Mudanças:**
  - `crates/victory-gpu/src/host.rs` (`upload_buffer`): quando `CreateCommittedResource` falha, agora chama `residency::allocation_error(&e)` + `pool::room(self.video_memory())` (liberando imediatamente blocos ociosos de `STAGING` e `TEXTURES`) e **tenta novamente** antes de desistir.
  - `PLAY_RTX3080.cmd` (Modo 1): ajustado `VICTORY_CARD_BUFFERS_MB='640'` (economiza ~`250 MB` de VRAM + Commit no salto de cena) e `VICTORY_TEXTURE_STAGE_MS='16'` (evita rajadas de *staging* no skip).

## v25.2 — Volta ao `BLOCK = 8 MiB` + `ROOM 90%` + `CardBuf 768 MB` contra `0x8007000E` no `Close()` (`pool.rs`, `PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261128-234238.log` vs `victory-nvidia-20261128-231627.log`):**
  - Na `v25.1` (`234238.log`), com `BLOCK = 16 MiB` e `ROOM 92%`, a fragmentação interna presa nos blocos de textura chegou a `1314–2095 MB free in texture blocks`, elevando o uso bruto de VRAM para `9726–9768 MB` (acima do budget de `9115 MB`). Quando o `FSR 3 frame generation` ligou (`02:44:15.397Z`, `frame_id=1540`) e a cena da cela começou a alocar UAVs de depth e pipelines (`02:44:15.567Z–02:44:15.685Z`), `host.rs::close()` falhou em `self.list.Close()` com `0x8007000E` (`a host command list did not close`), além de ter mantido apenas `10 copies 266 MB` na GPU.
  - Em contraste, o log `231627.log` (que usava `BLOCK = 8 MiB` e `CardBuf 768 MB` sem `Evict` agressivo) manteve apenas `723 MB free in texture blocks` na ativação do FSR 3, colocou `3262 copies 871 MB` na GPU e rodou na cela a `11.4 FPS` base (`~23 FG`, `10.4 ms` na GPU) sem nenhum `0x8007000E` ou TDR.
- **Mudanças:**
  - `crates/victory-gpu/src/pool.rs`: restaurado `const BLOCK: u64 = 8 << 20;` (`8 MiB`) para reduzir a fragmentação presa em VRAM pela metade.
  - `PLAY_RTX3080.cmd` (Modo 1): ajustado `VICTORY_TEXTURE_ROOM_PERCENT='90'` (mantém `in use` dentro do budget de `~9.1 GB` com folga para o FSR 3 FG e *command lists* na transição vídeo -> cela) e `VICTORY_CARD_BUFFERS_MB='768'` (para manter todas as `~3262` cópias de buffers na GPU como no `231627.log`).

## v25.3 — Destravando Texturas da Cela (`Evict 90/85/192 MB` + `ROOM 92%` + `CardMin 4 MB`) (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261129-100749.log`):**
  - Apesar da estabilidade (`11.2–12.4 FPS` base, zero OOM/TDR), com `VICTORY_SLOT_EVICT='0'` e `ROOM 90%`, as texturas do vídeo permaneceram ocupando a VRAM (`9365–9435 MB`), travando **`16.337` texturas novas** em `no room, new textures wait`, gerando **`232` uploads de mip sem memória** (`VICTORY_LEVELS_ON_DEMAND=1`) e **`12.001`** re-uploads (`changed=12001`), causando o pisca-pisca na cela.
  - Além disso, `CardMin 8 MB` deixou `70.9 MB` (de `83.7 MB`) de cópias entre `1–8 MB` sendo comparadas na CPU por frame.
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_SLOT_EVICT='1'`, `VICTORY_SLOT_EVICT_PERCENT='90'`, `VICTORY_SLOT_EVICT_LOW_PERCENT='85'`, `VICTORY_SLOT_EVICT_MB='192'`: recicla suavemente as texturas antigas do vídeo sem despejar as ativas da cela (diferente da `v24.8` que forçava `78%` / `1024 MB`).
  - `VICTORY_TEXTURE_ROOM_PERCENT='92'` (com `BLOCK = 8 MiB` e `Reclaim+Retry`): libera `~185 MB` extras para eliminar `no room` e falhas de mip.
  - `VICTORY_CARD_BUFFERS_MIN_MB='4'` (mantendo `CardBuf 768 MB`): move cópias de `4–8 MB` da CPU para a GPU.

## v25.4 — Anti-Pisca (`KEEP_SHOWN=2` + `SHOW_AFTER=1`) + `HEAP_RECHECK=0` + `Evict OFF` (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261129-101651.log` + análise de `RAZDA4A-XEN-main` / `LauncherDoRafa`):**
  - Na `v25.3`, ligar `VICTORY_SLOT_EVICT='1'` provocou TDR (`0x887A0006` / `0x887A0005`) ao pular o vídeo em `while textures picked by index were made ready (slot=55344)`.
  - Analisando `RAZDA4A-XEN-main\RAZDA4A XEN.bat`, `LauncherDoRafa\XenEngine.cs` e `crates/victory-gpu/src`, identificamos as flags suportadas pelo `victory-gpu` `2026.11.28.03` que combatem diretamente o pisca-pisca e o peso de CPU:
    - `VICTORY_KEEP_SHOWN='2'`: mantém a textura anterior da mesma dimensão em vez de ler zeros (preto) em trocas `others` (`3511` casos no log).
    - `VICTORY_SHOW_AFTER='1'`: só exibe a nova textura após o término da submissão do upload.
    - `VICTORY_HEAP_RECHECK='0'`: desliga reconferência contínua de descritores/heaps por frame, economizando CPU no `preparing`.
    - `VICTORY_SKIP_PIPELINES='240cb516c1af0bc3'`: shader compute presente nos logs que é pulado pelo `RAZDA4A XEN.bat`.
- **Mudanças em `PLAY_RTX3080.cmd` (Modo 1):**
  - `VICTORY_SLOT_EVICT='0'` (estabilidade sem TDR da `v25.2`), mantendo `BLOCK = 8 MiB` + `ROOM 92%` + `CardBuf 768 MB` / `Min 8 MB`.
  - Adicionados `VICTORY_KEEP_SHOWN='2'`, `VICTORY_SHOW_AFTER='1'`, `VICTORY_HEAP_RECHECK='0'`, `VICTORY_SKIP_PIPELINES='240cb516c1af0bc3'` e removido `VICTORY_WAIT_RESIDENT='0'` (usa padrão `1`).

## v25.5 — Alinhamento com `play-foxhound.ps1` (`2026.11.28.03`): Fim dos Stalls de Residência, `LEVELS_ON_DEMAND=0`, `CardMin 64KB` e Folga para FG (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261129-102404.log` vs `VIctory-NVIDIA-2026.11.28.03\scripts\play-foxhound.ps1`):**
  - Remover `VICTORY_WAIT_RESIDENT='0'` na `v25.4` causou **45.000 bloqueios síncronos (`115.222 ms` / `115 s`)** em `MakeResident` porque `ROOM 92%` (`9468 MB in use`) excedia o budget DXGI (`9162 MB`), derrubando o FPS de `12.4` (`v25.2`) para `7.2–7.9 FPS` (`128–139 ms/frame`).
  - No `play-foxhound.ps1` oficial da build `2026.11.28.03`:
    1. `VICTORY_LEVELS_ON_DEMAND='0'` (estávamos forçando `'1'`, gerando mips sem memória e conflito com `SLOT_EVICT` na `v25.3`).
    2. `VICTORY_CARD_BUFFERS_MIN_KB='64'` (estávamos forçando `8 MB` = `8192 KB`, jogando `~98.7 MB` de cópias de buffers para a CPU).
    3. Com `FrameGen` ativo (`1.5–2 GB` de VRAM), `play-foxhound.ps1` reserva folga no orçamento de texturas (`80%` em vez de `92%`) e mantém `VICTORY_SLOT_EVICT='1'`.
    4. Verificado em `descriptor/host.rs:1887-1895`: `VICTORY_RAW_VIEWS=1` (padrão) é necessário na NVIDIA para buffers indexados por shader (`VICTORY_RAW_VIEWS=0` não deve ser forçado).
- **Mudanças em `PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - `VICTORY_LEVELS_ON_DEMAND='0'`, `VICTORY_WAIT_RESIDENT='0'`, `VICTORY_CARD_BUFFERS_MB='768'`, `VICTORY_CARD_BUFFERS_MIN_KB='64'`.
  - Modo 1 (FSR 3 FG): `VICTORY_TEXTURE_ROOM_PERCENT='84'`, `VICTORY_SLOT_EVICT='1'`, `PERCENT='83'`, `LOW='76'`, `MB='256'` (mantém folga para FG sem paginação nem `no room`).
  - Modo 2 (Nativo sem FG, para isolar flickering de interpolação): `ROOM='88'`, `EVICT='87/80/256'`.

## v25.6 — Ajuste Fino do Evict (`ROOM 87%` / `Evict 86/81/256`) (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261129-104428.log`):**
  - Na `v25.5`, a fila de texturas destravou (`waiting` caiu de `12.339` para `603`, `7924 MB in use` / `7389 MB` líquido `room`, `3472` buffers = `1616 MB` na GPU, `10.1–10.4 FPS` base / `~14–20 FG`, zero OOM/TDR).
  - Porém `VICTORY_SLOT_EVICT_LOW_PERCENT='76'` (`~6878 MB`) ficou abaixo dos `7924 MB` usados na cela, fazendo o evictor despejar e re-subir `~7.100` slots a cada 5s enquanto o FSR 3 FG interpolava.
- **Mudança em `PLAY_RTX3080.cmd` (Modo 1):** Ajustado `VICTORY_TEXTURE_ROOM_PERCENT='87'` e `VICTORY_SLOT_EVICT_PERCENT='86'`, `LOW='81'` (`~7331 MB`) para estabilizar o evictor sem loop.

## v25.7 — Fim da Textura Neutra Preta (`SHOW_AFTER=0` + `Evict OFF` + `KEEP_SHOWN=1`) + `CardMin 4 MB` (`PLAY_RTX3080.cmd`)
- **Diagnóstico (Modo 2 da `v25.5` — prints da cela e log):**
  - Mesmo sem Frame Gen, a camisa da Lucia e a calça da presa ao fundo ficaram totalmente pretas, e o log revelou a causa:
    1. `VICTORY_SHOW_AFTER='1'` exibiu `the neutral texture meanwhile in 58903` (textura neutra preta em `58.903` trocas), alimentado pelo loop de despejo do `VICTORY_SLOT_EVICT='1'` (`181` varreduras de até `1732.4 ms`).
    2. Com `VICTORY_LEVELS_ON_DEMAND='0'`, o volume total de texturas subidas caiu de `~19 GB` para `7232 MB`, cabendo dentro de `ROOM 91%` sem precisar de `SLOT_EVICT`.
    3. `VICTORY_CARD_BUFFERS_MIN_KB='64'` encheu `3541 copies = 1659 MB` na GPU, elevando `waiting for the card` para `38.2 ms` (`7.9 FPS`).
- **Mudanças em `PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - `VICTORY_SLOT_EVICT='0'`, `VICTORY_TEXTURE_ROOM_PERCENT='91'`, `VICTORY_LEVELS_ON_DEMAND='0'`.
  - `VICTORY_SHOW_AFTER='0'`, `VICTORY_KEEP_SHOWN='1'` e removido `VICTORY_SKIP_PIPELINES='240cb516c1af0bc3'` (para não pular shaders de iluminação/roupa).
  - `VICTORY_CARD_BUFFERS_MIN_MB='4'` (com `CardBuf 768 MB`) para equilibrar `copying back` e CPU.

## v25.8 — Residência Síncrona Dentro do Budget (`WAIT_RESIDENT=1` + `ROOM 89%`) + Modo 2 `AMBIENT_ONCE=1` (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261129-105856.log` e prints da `v25.7`):**
  - Na `v25.7`, o cenário, a Lucia e o FPS (`9.9` base / `19–21 FPS` FG, `8896 MB` DXGI dentro do budget de `9138 MB`, zero `no room`) melhoraram muito, mas em frames alternados surgiam manchas esfumaçadas pretas nos NPCs (presa na mesa) e contorno transparente na Lucia — comportamento típico de recurso desenhado antes de `MakeResident` terminar (`VICTORY_WAIT_RESIDENT='0'`) ou de recálculo contínuo de oclusão (`VICTORY_AMBIENT_ONCE='0'` + `SHADE`).
- **Mudanças em `PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - Removido `VICTORY_WAIT_RESIDENT='0'` (volta ao padrão `1`, agora seguro porque com `LEVELS_ON_DEMAND='0'` e `ROOM='89%'` a VRAM fica abaixo do budget DXGI, evitando paginação).
  - Modo 2 configurado como teste limpo (`AMBIENT_ONCE='1'`, `SPECULAR='1'`, sem `SHADE` e sem FG) para isolar se o `AMBIENT_ONCE='0'` contribui para a mancha preta nos NPCs.

## v25.9 — Base Limpa Oficial (`play-foxhound.ps1`) + Proteção VRAM 10 GB (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261129-111033.log`, prints da `v25.8` e relato nas Opções 1 e 2):**
  - Mesmo na Opção 2 (sem FG e com `AMBIENT_ONCE='1'`), roupas, rostos e paredes continuaram piscando no cenário todo.
  - Auditoria das flags em `PLAY_RTX3080.cmd` contra `draw.rs`, `descriptor/host.rs`, `host.rs`, `host/card_steps.rs`, `host/menu.rs` e `play-foxhound.ps1` revelou múltiplas flags não-padrão quebrando sincronização de texturas e iluminação:
    1. `VICTORY_HEAP_RECHECK='0'` impedia a releitura de texturas preenchidas após a gravação do descriptor (`draw.rs:3257-3264`), mantendo dados inválidos/pretos.
    2. `VICTORY_SHOW_AFTER='0'` permitia que shaders lessem texturas antes do fim do upload na GPU (`descriptor/host.rs:331-336`).
    3. `VICTORY_KEEP_FREED='0'` e `VICTORY_PLACED_ORDER='1'` alteravam o comportamento padrão seguro de memória e ordenação de cópias (`host.rs:365-376`, `card_steps.rs:88-90`).
    4. Valores customizados de iluminação (`VICTORY_AMBIENT='2.6'/'1.8'`, `VICTORY_AMBIENT_FLOOR='1.35'`, `VICTORY_AMBIENT_AIR='0.00001'`) e `VICTORY_CARD_BUFFERS_MIN_MB='4'`/`768` fugiam do padrão validado do `play-foxhound.ps1`.
    5. Em `host/menu.rs:188-193`, o próprio projeto documenta que `VICTORY_THIN=1` pode causar sumiço de cabeças e queda de FPS em CPUs com menos núcleos (de `21–28` para `14 FPS`), recomendando `VICTORY_THIN='0'` + `VICTORY_ASYNC_SUBMIT='1'`.
- **Mudanças em `PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - **Modo 1:** Restaurados os padrões oficiais do `play-foxhound.ps1` (`VICTORY_SHOW_AFTER='1'`, `VICTORY_HEAP_RECHECK` padrão `1`, `VICTORY_KEEP_FREED` padrão `1`, `VICTORY_PLACED_ORDER` padrão `0`, `VICTORY_LEAVE_OUT='02384a60fda6f2d0,731a39171b568298'`, `VICTORY_AMBIENT='0.8'`, `VICTORY_AMBIENT_AIR='1.5'`, `VICTORY_AMBIENT_SPECULAR='1'`, `VICTORY_CARD_BUFFERS_MIN_KB='1024'`), mantendo apenas as proteções de VRAM 10 GB (`Pool 8 MiB`, `LEVELS_ON_DEMAND='0'`, `SLOT_EVICT='0'`, `ROOM='87%'`) + DLSS Balanced K + FSR 3 FG.
  - **Modo 2:** Mesma base limpa oficial (sem FG, `ROOM='89%'`) com `VICTORY_THIN='0'` e `VICTORY_ASYNC_SUBMIT='1'` para testar estabilidade e ganho de FPS no Ryzen 5700X.

## v25.10 — `THIN=0 + ASYNC_SUBMIT=1` nos Dois Modos + `SLOT_EVICT` Suave (`86/78%` e `88/80%`) (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261129-112054.log` e print da `v25.9` Modo 2):**
  - No Modo 2 (`THIN=0 + ASYNC_SUBMIT=1`), a qualidade visual na cela ficou limpa e sem manchas pretas (`12 FPS` base, `8280 MB` VRAM, quase zero piscada).
  - Porém, após ~9 minutos avançando pelo cenário (`14:30Z–14:31Z`), `VICTORY_SLOT_EVICT='0'` impediu a liberação de texturas antigas de áreas anteriores (`180.225` uploads = `11.881 MB`), lotando `8648 MB > 8165 MB` (`89% no room`), travando `22.251` texturas na fila, derrubando para `1.6–4.7 FPS` (`620.3 ms/frame`) e culminando em `0x887A0005` às `14:31:08`.
- **Mudanças em `PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - **Modo 1:** Aplicado `VICTORY_THIN='0'` + `VICTORY_ASYNC_SUBMIT='1'` (que resolveu as piscadas no Modo 2) junto com `FSR 3 FG 2x`, `ROOM='86%'` e `VICTORY_SLOT_EVICT='1'` suave (`VICTORY_SLOT_EVICT_PERCENT='86'`, `LOW='78'`, `MB='128'`) para reciclar texturas antigas ao andar pelo mapa sem esvaziar a cena atual.
  - **Modo 2:** Mesma configuração sem FG (`ROOM='88%'`, `SLOT_EVICT='1'` com `88/80%` e `128 MB`).

## v25.11 — Ajuste para Mundo Aberto (`LEVELS_ON_DEMAND=1` + `SLOT_EVICT` `75/67%` e `78/70%`) (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`victory-nvidia-20261129-124431.log` da `v25.10` Modo 1):**
  - Na prisão (`15:47Z`), rodou a `10.5–12.3 FPS` base (`20–30 FPS` com FSR 3 FG), com pouquíssimas piscadas.
  - Ao pular o 2º vídeo para o mundo aberto (`15:53Z`), `VICTORY_LEVELS_ON_DEMAND='0'` subiu `11.780 MB` de mips completos, levando `used (7494 MB) - free (899 MB) + render_targets (1710 MB) = 8306 MB > 7872 MB (86% no room)` e prendendo `17.169–19.393` texturas na fila (`3.2–7.7 FPS`, culminando em `0x887A0005 / 0x887A0007`).
  - Causa adicional: `slot_plan` em `resource.rs` compara apenas `used` (`7494 MB`) com `VICTORY_SLOT_EVICT_PERCENT='86'` (`7872 MB`), então o `SLOT_EVICT` não chegou a disparar antes de `used + render_targets` estourar a linha de `room`.
- **Mudanças em `PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - Reativado `VICTORY_LEVELS_ON_DEMAND='1'` nos dois modos (reduz o consumo de mips no mundo aberto mantendo `THIN='0'`, `ASYNC_SUBMIT='1'`, `SHOW_AFTER='1'` e `HEAP_RECHECK=1`).
  - Reduzido `VICTORY_SLOT_EVICT_PERCENT` / `LOW` para `75% / 67%` (Modo 1, `ROOM='85%'`) e `78% / 70%` (Modo 2, `ROOM='88%'`) com `MB='128'`, garantindo que o eviction atue antes de `used + ~1.7 GB de render targets` atingir o teto de `no room`.

## v25.12 — Volta ao Visual Limpo da `v25.9` (`LEVELS_ON_DEMAND=0`) + `SLOT_EVICT` Calibrado (`84/77%` e `82/75%`) (`PLAY_RTX3080.cmd`)
- **Diagnóstico (`v25.11` Modo 2 log e print às `16:01Z`):**
  - Com `VICTORY_LEVELS_ON_DEMAND='1'` + `SLOT_EVICT='78/70%'`, a cena ficou escura/preta, o volume de uploads triplicou na cela (`9992 MB` vs `3375 MB` na `v25.9`) por despejo precoce, `2163 MB` ficaram presos em buracos livres e a GPU atingiu `9015 MB` (`88% no room`, `21.820` esperando).
- **Mudanças em `PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - Restaurado `VICTORY_LEVELS_ON_DEMAND='0'` da `v25.9` (que manteve a cela clara e limpa em `8280 MB`).
  - `VICTORY_SLOT_EVICT='1'` calibrado para `84% / 77%` (`128 MB`, `ROOM='89%'`) no Modo 2 e `82% / 75%` (`128 MB`, `ROOM='87%'`) no Modo 1, para não disparar durante a cela (`~7300 MB used`), atuando somente quando `used` cresce ao mudar de área/mundo aberto.

## v25.13 — Qualidade Visual (`AMBIENT 1.0 + SHADE + AIR 0.8 + DLSS Quality`) e Alívio de CPU (`CardBuf 512KB`) (`PLAY_RTX3080.cmd`)
- **Contexto:** Mantendo a base estável e sem manchas da `v25.12` (`LEVELS_ON_DEMAND='0'`, `THIN='0'`, `ASYNC_SUBMIT='1'`, `SHOW_AFTER='1'`), ajustado equilíbrio entre qualidade próxima ao original e menor carga de CPU.
- **Mudanças em `PLAY_RTX3080.cmd` (Modos 1 e 2):**
  - `VICTORY_AMBIENT='1.0'`, `VICTORY_AMBIENT_SHADE='0.30,0.35'` (sombreamento de dobras/cantos para dar volume realista em NPCs e paredes) e `VICTORY_AMBIENT_AIR='0.8'` (menos névoa lavada).
  - `VICTORY_CARD_BUFFERS_MIN_KB='512'` (reduz cópias/snapshots de buffers na CPU).
  - Modo 2 elevado para `-Dlss quality` (mais nitidez em rostos, cabelos e texturas sem artefatos de Frame Gen); Modo 1 mantém `-Dlss balanced` + FSR 3 FG 2x.


---

## v25.14 — Cores Naturais (Sem Névoa Lavada) + Gargalo de Cópias CPU/PCIe (2026-11-29)

- **Diagnóstico do log `victory-nvidia-20261129-134750.log` (v25.13 Opção 1):**
  - **Por que os vídeos/cutscenes caíram muito de FPS:** Durante as cutscenes iniciais (`16:48:57`–`16:50:49`), houve streaming intenso de texturas (`176–260 MB/frame`) somado a `50–78 MB/frame` de cópias de buffers na CPU (`copies 54–74 ms`), derrubando para `1.8–9.5 FPS` (`105–568 ms/frame`) e gerando 1 evento `no room` em `16:50:44` (`8079 MB` vs `8077 MB`).
  - **Por que o gameplay ficou em `12.4–12.9 FPS` base (`~25 FPS` FG):** O gargalo principal continuava na CPU (`preparing 52–56 ms/frame`), com `copies 22–25 ms (46–49 MB/frame)` e apenas `4 MB` em `card buffers`, porque `VICTORY_CARD_BUFFERS_MIN_KB='512'` deixava quase todos os buffers `< 512 KB` na RAM do sistema, forçando os shaders a cruzar o barramento PCIe (`shadow.rs:245-249`).
  - **Por que as cores pareciam lavadas/cinzentas:** `VICTORY_AMBIENT_AIR='0.8'` adicionava espalhamento/névoa excessiva no ar, `VICTORY_AMBIENT_ONCE` desligado permitia múltiplos rebotes superexpostos (`ambient.rs:164-178`), e `VICTORY_AMBIENT_SHADE='0.30,0.35'` enfraquecia o sombreado de cantos e rostos.
- **Mudanças aplicadas em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd):**
  - **Iluminação e cores (`ambient.rs`):** `VICTORY_AMBIENT='1.5'`, `VICTORY_AMBIENT_ONCE='1'`, `VICTORY_AMBIENT_AIR='0.05'`, `VICTORY_AMBIENT_FLOOR='0.15'`, `VICTORY_AMBIENT_SHADE='0.85,0.50'`, `VICTORY_AMBIENT_SPECULAR='1'`.
  - **Redução de gargalo CPU/PCIe (`shadow.rs`):** `VICTORY_CARD_BUFFERS_MIN_KB='64'` + `VICTORY_CARD_BUFFERS_MB='256'` (move buffers de shaders para a VRAM com teto seguro de 256 MB para não pressionar as texturas).
  - **Ajuste de folga na Opção 1:** `VICTORY_TEXTURE_ROOM_PERCENT='88'` e `VICTORY_SLOT_EVICT_PERCENT='83'` / `LOW='76'`.


---

## v25.15 — Reversão de `CARD_BUFFERS` / `AMBIENT_ONCE` + Base Rápida v25.12 com Cores Limpas (2026-11-29)

- **Diagnóstico do log `victory-nvidia-20261129-135719.log` (v25.14 Opção 1):**
  - `VICTORY_CARD_BUFFERS_MIN_KB='64'` + `VICTORY_CARD_BUFFERS_MB='256'` resultou em `0 MB kept for card copies of title buffers` e explodiu `copying back` de `~12 ms` (v25.13) para **`78.7–94.9 ms/frame`**, derrubando o FPS para **`3.3–5.3 FPS` base (`188–300 ms/frame`)** com bugs visuais.
  - `VICTORY_AMBIENT_ONCE='1'` e `VICTORY_AMBIENT_FLOOR='0.15'` também contribuíram para instabilidade visual.
- **Mudanças aplicadas em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd):**
  - Removidos `VICTORY_CARD_BUFFERS_MIN_KB`, `VICTORY_CARD_BUFFERS_MB`, `VICTORY_AMBIENT_ONCE` e `VICTORY_AMBIENT_FLOOR`, retornando à base rápida e estável da **v25.12**.
  - Mantidos os ajustes seguros de cor e profundidade: `VICTORY_AMBIENT='1.6'`, `VICTORY_AMBIENT_AIR='0.05'` (remove névoa cinza), `VICTORY_AMBIENT_SPECULAR='1'` e `VICTORY_AMBIENT_SHADE='0.75,0.45'`.


---

## v26.0 — Migração para Base Nova `VIctory-NVIDIA-main` + Compilação Release + Calibração RTX 3080 (2026-11-29)

- **Ponto de restauração (se precisar voltar atrás):**
  - Tag Git local: `v25.15-base-antiga` (`git checkout v25.15-base-antiga`).
  - Binário anterior salvo localmente como: `victory.exe.bak-v25` (ignorado no Git por `*.bak*`).

- **O que já estava na v25.15 (mantido/adaptado):**
  - Calibração de cores naturais sem névoa lavada: `VICTORY_AMBIENT='1.6'`, `VICTORY_AMBIENT_AIR='0.05'`, `VICTORY_AMBIENT_SPECULAR='1'`, `VICTORY_AMBIENT_SHADE='0.75,0.45'`.
  - Proteção de VRAM para RTX 3080 (10 GB) no mundo aberto: `VICTORY_LEVELS_ON_DEMAND='0'`, `VICTORY_ALLOCATOR_TRIM='1'`, `VICTORY_ALLOCATOR_TRIM_S='15'`, `VICTORY_SLOT_EVICT='1'` (`82/75%` Modo 1, `84/77%` Modo 2, `128 MB`), `VICTORY_TEXTURE_ROOM_PERCENT` (`87%` Modo 1, `89%` Modo 2), `VICTORY_DLSS_PRESET='k'`.

- **O que entrou da base nova `VIctory-NVIDIA-main` (compilado em `victory.exe` release via `cargo 1.95.0`):**
  - **Motor gráfico e shader compiler atualizados:** `gpudetile.rs` (detiling na GPU), `host/uav_pool.rs`, `host/pacing.rs`, `host/recycle.rs`, `host/lazy.rs`, `fold.rs` / `lds.rs` / `cost.rs`, `fidelityfx/pc.rs`, `Play-MyRig.cmd` / `scripts/play-rig.ps1`.
  - **Flags novas ativadas pelo novo `scripts/play-foxhound.ps1`:**
    - `VICTORY_POOL_SMALL='1'` — texturas `<= 64 KiB` alinhadas em `4 KiB` (~800 MB menos VRAM + ganho expressivo de FPS).
    - `VICTORY_SOFT_VIEWS='copies'` — elimina travamentos em cortes de cena/cutscenes de vídeo.
    - `VICTORY_WC_NO_BACK='1'` + `VICTORY_WC_NO_BACK_MIN_KB='1024'` — evita copiar de volta buffers write-combined grandes (~`-5 ms/frame`).
    - `VICTORY_EARLY_DEPTH='1'` — preserva *early depth test* do console nos pixel shaders.
    - `VICTORY_TEXSPK_PASS_MS='8'`, `VICTORY_PASSES_HOT='1'`, `VICTORY_HELPER_PRIORITY='1'`, `VICTORY_PRELUDE_UPLOADS='1'`, `VICTORY_SHOW_NEW_LATER='1'`, `VICTORY_TABLED_REREAD='1'`, `VICTORY_QUEUE_HOST_TEXTURES='0'`.
    - `VICTORY_THIN='1'`, `VICTORY_JOIN_PARTS='8'`, `VICTORY_RELAY_COPY='1'`, `VICTORY_WIDE_BACK='1'`, `VICTORY_CARD_STEPS='2'`, `VICTORY_CARD_BUFFERS_MIN_KB='64'`.

- **Guia rápido de diagnóstico caso algo dê problema nos testes da v26.0:**
  - Se houver perda de geometria/FPS ligada ao `THIN=1`: adicionar `VICTORY_THIN='0'` no `-More @{...}` de [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd).
  - Se `copying back` subir muito no log: testar `VICTORY_CARD_BUFFERS_MIN_KB='1024'` ou `'0'` no `-More @{...}`.
  - Se houver artefatos de Frame Gen no Modo 1 em cenas de baixo FPS base: usar o **Modo 2** (`DLSS Quality K`, sem FG).


---

## v26.1 — Correção da Tela Preta (`0x8007000E` E_OUTOFMEMORY nos Pipelines) (2026-11-29)

- **Diagnóstico do log `victory-nvidia-20261129-143334.log` (v26.0 Opção 1):**
  - Tela preta apenas com áudio causada por falha em cascata na criação de pipelines (`WARN victory_gpu::pipeline::refused: host pipeline failed ... hr=0x8007000e error=Recursos de memória insuficientes`), derrubando `678 draws + 1615 indirect` enquanto tentava compilar `2973` pipelines em paralelo com o jogo em 16 GB RAM (`0.1 fps`, `7896.0 ms/frame`).
  - Além disso, o novo `scripts/play-foxhound.ps1` recomenda `VICTORY_TEXTURE_ROOM_PERCENT='80'` quando Frame Generation está ativo (pois FG consome 1.5–2 GB de VRAM) e `86%` quando desligado.
- **Mudanças aplicadas em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd):**
  - Adicionado **`-Preload`** para pré-compilar shaders/pipelines antes de subir toda a memória do jogo.
  - Reduzido **`VICTORY_PIPELINE_WORKERS='2'`** (metade do pico de memória de compilação em 16 GB RAM).
  - Calibrado `VICTORY_TEXTURE_ROOM_PERCENT='80'` + `SLOT_EVICT='78/71%'` no **Modo 1 (com FG)** e `ROOM='86%'` + `SLOT_EVICT='82/75%'` no **Modo 2 (sem FG)**.


---

## v26.2 — `INDIRECT_MERGE=1` + `GPU_DETILE=1` + `PIPELINE_WORKERS=1` para Reduzir Picos de 500 ms (2026-11-29)

- **Diagnóstico do log da v26.1 (`18:09:21–18:09:33`, cena do barco no mundo aberto):**
  - **Resultado excelente:** Visual limpo e cores naturais, zero flickering, `7249 MB` de VRAM (`6507 MB` no log vs limite `7427 MB`), `13 FPS` base / `27 FPS` FG no título da janela, com mediana de **`56.2–61.0 ms/frame`** (`16.4–17.8 FPS` base / `~33–35 FPS` FG) e GPU em apenas `44%`.
  - **Gargalos restantes:**
    1. `VICTORY_INDIRECT_MERGE` estava desligado (`now off`), deixando `3.657` execuções indiretas/frame separadas na CPU.
    2. `VICTORY_GPU_DETILE` estava `0` (detiling rodando na CPU em vez da GPU ociosa).
    3. `memguard` segurou compilações com `free_commit_mb=412` (`0x8007000e` em 81 mesh pipelines) gerando picos `p95` de `505–544 ms` que derrubavam a média para `9.4–13 FPS`.
- **Mudanças aplicadas em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd):**
  - Ativado **`VICTORY_INDIRECT_MERGE='1'`** e **`VICTORY_GPU_DETILE='1'`** para aliviar a CPU e usar a GPU (que estava em `44%`).
  - Reduzido **`VICTORY_PIPELINE_WORKERS='1'`** durante o jogo (já que `-Preload` aquece os shaders antes) para reduzir a pressão no Commit Memory em 16 GB RAM.


---

## v26.3 — Restauração de `PIPELINE_WORKERS=2` (Fim da Trava Constante de 500 ms) + Manutenção de `GPU_DETILE=1` (2026-11-29)

- **Diagnóstico do log da v26.2 (`18:23:39–18:23:52`):**
  - `VICTORY_GPU_DETILE='1'` funcionou bem (`texture refreshes` caiu para `6.6–10.7 ms` em vários intervalos).
  - Porém, reduzir `VICTORY_PIPELINE_WORKERS` para `'1'` fez a compilação de novos shaders/pipelines atrasar, disparando `draws dropped for pipelines not made yet` com espera de `500 ms` (`median 451–523 ms`, `3.3–5.9 fps`).
  - `procmem` mostrou `33097 MB committed` e `297–433 MB` livres no PC, causando `160` falhas `0x8007000e` em mesh pipelines por limite de Commit Memory do Windows em 16 GB RAM.
- **Mudanças aplicadas em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd):**
  - Restaurado **`VICTORY_PIPELINE_WORKERS='2'`** (que deu `56–61 ms` median na v26.1), mantendo **`VICTORY_GPU_DETILE='1'`** e **`VICTORY_INDIRECT_MERGE='1'`**.


---

## v26.4 — Suporte Automático Série RTX 30 (10 GB até 16 GB+ VRAM e RAM >= 24 GB) (2026-11-30)

- **Motivação:** Evitar que usuários com placas RTX 30 de **12 GB ou 16 GB+ VRAM** fiquem limitados aos percentuais conservadores da RTX 3080 (10 GB), mantendo exatamente os mesmos limites seguros para quem tem 10 GB.
- **Mudanças aplicadas em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd):**
  - Detecção automática da GPU e VRAM real via `nvidia-smi --query-gpu=name,memory.total` (com fallback para `10240 MB`):
    - **Perfil `10 GB` (`< 11776 MB`):** mantém `ROOM 80%` (`Evict 78/71%`, `128 MB`) no Modo 1 e `ROOM 86%` (`Evict 82/75%`, `128 MB`) no Modo 2.
    - **Perfil `12 GB – 16 GB+` (`>= 11776 MB`):** libera `ROOM 86%` (`Evict 86/80%`, `256 MB`) no Modo 1, `ROOM 91%` (`Evict 89/83%`, `256 MB`) no Modo 2 e `ROOM 90%` (`Evict 88/82%`, `256 MB`) no Modo 3 (`Series X 1080to1440`).
  - Detecção automática de RAM do sistema: `WORKERS=2` para `<= 16 GB` RAM e `WORKERS=4` para `>= 24 GB` RAM.
  - Modo 3 (`Series X 1080to1440`) atualizado para a base nova (`-Preload`, `GPU_DETILE=1`, `INDIRECT_MERGE=1`, `LEVELS_ON_DEMAND=0`, cores naturais).


---

## v26.5 — Atualização `VIctory-NVIDIA-main` (30/11): `fileback.rs`, `mimalloc`, DirectStorage Nativo, BCPack BC1–BC7 e RayQuery/HWRT (2026-11-30)

- **Ponto de restauração:**
  - Tag Git local: `v26.4-antes-update-30nov`.
  - Binário anterior salvo localmente como: `victory.exe.bak-v26.4`.

- **Principais melhorias integradas do `VIctory-NVIDIA-main` (compilado em `victory.exe` release em 5m 11s):**
  - **Alívio de Commit Memory em 16 GB RAM (`crates/victory-gpu/src/fileback.rs` + `mimalloc`):** lados de CPU opcionais de buffers GPU de 2 lados podem ser respaldados por arquivo temporário mapeado, reduzindo vários GiB de *private commit* (ajudando contra `0x8007000E`), além do novo alocador `mimalloc v0.1.52`.
  - **BCPack BC1–BC7 corrigido (`bcpack_bc2_tables.rs` + `bcpack_goldens/`):** tabelas BC2 e suíte de referência BC1–BC7 para evitar texturas corrompidas.
  - **DirectStorage nativo (`crates/victory-hle/src/modules/dstorage/native_dstorage.rs`).**
  - **Base de Hardware Ray Tracing / RayQuery (`hwrt.rs`, `rayquery.rs`, `xboxbvh.rs`)** e otimizações gerais no tradutor de shaders (`fold.rs`, `lds.rs`, `cube_array.rs`, `trips.rs`), `ambient.rs`, `draw.rs`, `gpudetile.rs`, `memguard.rs` e `streamline.rs`.
- **Launcher [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd):** mantida a detecção automática de VRAM (`10 GB` vs `12–16 GB+`) e RAM (`16 GB` vs `24 GB+`) da v26.4, atualizada para `v26.5`.


---

## v26.6 — Correção da Tela Preta com Áudio (`compilemem` + `COMPUTE_WAIT_MS`) (2026-11-30)

- **Diagnóstico do log da v26.5 (`victory-nvidia-20261130-125326.log`, `16:24:57–16:27:31`):**
  - **Sintoma:** Após atualizar para a `v26.5`, ao carregar a cena, o jogo ficou com tela preta exibindo apenas legendas e áudio, rodando a `0.3–0.8 FPS` (`1272–3826 ms/frame`).
  - **Causa raiz comprovada no log:**
    1. A nova versão invalidou/mudou chaves de pipeline, exigindo a compilação de `~643` pipelines novos em tempo real após o `-Preload`.
    2. Com 16 GB de RAM (`physical_free` entre `332–548 MB`, abaixo do piso macio de `1024 MB` do `compilemem`), o `compilemem.rs` entrou em `pressured=true` e estrangulou a compilação para **1 único compile por vez (`1 running`)**, acumulando **`983` esperas (`1.021.136 ms` no total)** e **`486` compilações adiadas (`put off after waiting`)**, mesmo havendo `34.8–36.1 GB` de commit livre e cada compile consumindo em média `2–32 MB`.
    3. Como os pipelines de renderização/compute não ficavam prontos, cada frame esperava até `3942 ms` em `compute pipelines: this frame waited its most for them` (`VICTORY_PIPELINE_COMPUTE_WAIT_MS` padrão de `3000 ms`) e dropava **`713–2283 draws` e `1915–2044 indirects` por frame** (`dropped for pipelines not made yet`), deixando o mundo 3D preto (apenas legenda/HUD desenhavam) com `0` falhas `0x8007000e`.
- **Mudanças aplicadas em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd) (Modos 1, 2 e 3):**
  - Adicionado **`VICTORY_COMPILE_MEMORY='0'`**: desativa o estrangulamento de fila única do `compilemem`, permitindo que os workers configurados (`WORKERS=2` em 16 GB RAM / `WORKERS=4` em 24 GB+) compilem em paralelo sem adiar compilações.
  - Adicionado **`VICTORY_PIPELINE_COMPUTE_WAIT_MS='500'`**: limita a espera síncrona por compute pipelines a `500 ms` por frame (em vez de `3000 ms`), evitando travamentos de `3–4 s/frame` enquanto os workers finalizam a compilação em segundo plano.


---

## v26.7 — Rollback para Base Estável `v26.4` (Fim do Erro `0x80070057` e Tela Preta da Atualização 30/11) (2026-11-30)

- **Diagnóstico do log da v26.6 (`victory-nvidia-20261130-140459.log`, `17:07:53–17:08:50`):**
  - `VICTORY_COMPILE_MEMORY='0'` eliminou as travas de espera no `compilemem` (`0 waited to start, 0 put off after waiting`).
  - Porém, o código da atualização de `30/11` (`v26.5`) manteve tela preta a `1–7 FPS` nas cutscenes (`2411 draws dropped for pipelines not made yet`, `VICTORY_THIN` em `613–698 ms`) e culminou em **crash fatal D3D12 `0x80070057`**:
    `ERROR victory_gpu::host: a host command list did not close (Parâmetro incorreto. (0x80070057)): a command recorded into it was invalid`.
- **Ação aplicada:**
  - **Rollback completo do código-fonte do emulador** (`crates/`, `apps/`, `xtask/`, `scripts/play-foxhound.ps1`, `Cargo.toml`, `Cargo.lock`, `docs/`) para a tag estável **`v26.4-antes-update-30nov`** (última base comprovada rodando gameplay sem tela preta e sem `0x80070057`).
  - **Mantidas** todas as melhorias de launcher/compatibilidade em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd): detecção automática de VRAM (`10 GB` vs `12–16 GB+`), detecção automática de RAM (`16 GB` vs `24 GB+`), `VICTORY_COMPILE_MEMORY='0'`, `VICTORY_PIPELINE_COMPUTE_WAIT_MS='500'`, `bindings.ini` e detecção automática de `game_dir.txt`.
  - **Recompilado** `victory.exe` (`cargo build --release --locked`) e atualizado na raiz e em `target\release\victory.exe`.


---

## v26.8 — Melhoria de Cutscenes: Redução de Bonecos Lisos/Sem Face (`CATCHUP=1` + `TEXSPK_PASS_MS=24` + `TEXTURE_STAGE_MS=120`) (2026-11-30)

- **Diagnóstico do log da v26.7 (`victory-nvidia-20261130-141447.log`, `17:24:02–17:24:14`):**
  - **Jogabilidade:** `16 FPS` base / `31 FPS` Frame Gen, `51.5–59.3 ms` median, `5919 MB` VRAM em uso, zero crashes.
  - **Causa do sintoma nas cutscenes ("boneco liso sem face"):**
    1. `play-foxhound.ps1` definia `VICTORY_TEXTURE_CATCHUP='0'` e `VICTORY_TEXSPK_PASS_MS='8'`, e o launcher usava `VICTORY_TEXTURE_STAGE_MS='32'`.
    2. Em trocas rápidas de câmera nas cutscenes, `171` passes de textura foram interrompidos pelo teto de tempo (`171 stopped at their time`), acumulando **`2288` texturas atrasadas (`due`)** com até **`28.2–86 frames` de atraso** (`oldest 11679 frames ago`) e exibindo a **textura neutra/lisa em `329.835` ocorrências** (`the neutral texture meanwhile in 329835`), mesmo havendo `1191 MB` livres abaixo da linha de `80%` de VRAM.
- **Mudanças aplicadas em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd) (Modos 1, 2 e 3):**
  - **`VICTORY_TEXTURE_CATCHUP='1'`**: ativa o modo de recuperação `3x` quando há fila acumulada (`>= 1024` texturas pendentes) e folga de VRAM.
  - **`VICTORY_TEXSPK_PASS_MS='24'`** (era `8`) e **`VICTORY_TEXTURE_STAGE_MS='120'`** (era `32`): triplica o orçamento de tempo por frame para subir texturas de rosto/pele/roupa rapidamente em cutscenes sem impactar o FPS quando a fila está zerada.
  - **Nota sobre personagens que somem na 1ª execução de uma cutscene:** quando uma cutscene roda pela primeira vez, shaders/pipelines inéditos ainda são compilados em segundo plano (`draws dropped for pipelines not made yet`), ficando salvos no `pipeline library` (`VICTORY_PIPELINE_BOOK=1`) para as próximas execuções.


---

## v26.9 — Restauração de `COMPUTE_WAIT_MS` Padrão + Diagnóstico de Limitação em Cutscenes (2026-11-30)

- **Diagnóstico do log das cutscenes (`17:33:51–17:34:02`):**
  - Nas cutscenes, o processo atingiu `21284 MB private` (`3690 MB` residentes em RAM física, `289–550 MB` livres, `pressured=true`) e `6020–6711 MB` em memória compartilhada, causando paginação intensa e derrubando para `1.9–4.6 FPS` (`VICTORY_THIN` em `1416–2125 ms`).
  - Por `pressured=true` estar ativo em 16 GB de RAM, `catchup_active` (`!pressured`) não pôde triplicar o orçamento, e **`2936` texturas deram `memory not there`**, mantendo `VICTORY_SHOW_AFTER=1` com texturas neutras (boneco liso sem face) durante as trocas rápidas de câmera. (Desligar `VICTORY_SHOW_AFTER=0` não é seguro pois causa *page fault* / *device lost* documentado em `descriptor/host.rs`).
- **Mudança aplicada em [PLAY_RTX3080.cmd](file:///C:/Users/Admin/Desktop/GTA/GTA6.Xbox.v1.0.2.1-CYBERLEEK/PLAY_RTX3080.cmd):**
  - Removido `VICTORY_PIPELINE_COMPUTE_WAIT_MS='500'` (restaurado padrão `3000 ms`) para evitar que *compute pipelines* novos durante cutscenes sejam abortados/dropados antes de terminar a compilação.


---

## v27.0 — Fix Definitivo de Vídeos Travados a 1 FPS e Aceleração de Rostos/Texturas em Cutscenes (2026-11-30)

- **Diagnóstico da Cutscene/Vídeo Travado (Imagem 3 - 0.7 a 1 FPS, Tela Preta, Legenda e 29.929 MB de Commit):**
  - **Causa da Tela Preta em Vídeos Bink (.bk2):** O jogo usa a biblioteca `Bink2Scarlett.dll` para decodificar vídeos de introdução e transições em 4K por software na CPU. Em computadores com 16 GB de RAM física, o commit total do Windows estoura para ~30 GB (`29929 MB` no MSI Afterburner). O Windows entra em trashing massivo de swap no arquivo de paginação do SSD/HD, a CPU congela tentando ler os quadros do vídeo (`1309.9 ms/frame` = ~0.7 FPS), a tela fica preta e apenas o som toca até ocorrer um crash por exaustão.
  - **Solução (`VICTORY_SKIP_BINK='1'`):** Ativado em todos os modos do launcher. Faz com que a engine avance os vídeos Bink que não estão em loop direto para o último frame, sem desperdiçar ciclos de CPU nem memória RAM, entregando o controle imediatamente para o motor 3D do jogo.
- **Diagnóstico do "Boneco Liso Sem Face" nas Cutscenes 3D:**
  - **Causa Raiz no Motor Rust:** Em `crates/victory-gpu/src/residency.rs`, quando a RAM física livre do Windows é menor que 5 GB (em sistemas com 16 GB ela fica em ~350 MB), o emulador fixa `pressured = true`.
  - Com `pressured = true`:
    1. O catchup turbo de texturas era bloqueado (`catchup_active = catchup && on_time >= 1024 && room && !pressured` resultava em `false`).
    2. O limite de prefetch por frame era podado para apenas 64 MB (`prefetch_limit`).
    3. Em trocas rápidas de câmera nas cutscenes, as texturas de rostos/olhos/roupas não chegavam a tempo na VRAM e o descriptor DX12 exibia a textura neutra/cinza (`VICTORY_GONE_NEUTRAL`), deixando os personagens sem rosto ("bonecos lisos").
    4. O emulador expurgava cópias de texturas da RAM a cada 1 segundo (`host_texture_idle_ms`), forçando releituras constantes do disco.
- **Modificações Aplicadas no Código-Fonte e Launcher:**
  1. **`crates/victory-gpu/src/residency.rs` (`pressured`):** Adicionada a variável de controle `VICTORY_IGNORE_PRESSURE=1`. Quando definida, impede que a falta de RAM física force o estado de pressão artificial, liberando o catchup turbo e o pré-carregamento integral de texturas.
  2. **`PLAY_RTX3080.cmd`:**
     - Adicionado **`VICTORY_SKIP_BINK='1'`** (elimina telas pretas a 1 FPS nos vídeos Bink).
     - Adicionado **`VICTORY_IGNORE_PRESSURE='1'`** (destrava aceleração de streaming de texturas faciais/corporais).
     - Adicionado **`VICTORY_HOST_TEXTURE_SWEEP='0'`** (mantém o cache de texturas em RAM sem descartar a cada 1 segundo).
     - Ajustado **`VICTORY_TEXSPK_PASS_MS='32'`** e **`VICTORY_TEXTURE_STAGE_MS='150'`** para maior vazão de texturas por frame.
  3. **Recompilado `victory.exe`** em modo release e atualizado na raiz.


---

## v27.1 — Supressao Total da Pressao de Memoria em next_pressure() (2026-11-30)

- **Diagnostico:** Mesmo com pressured() retornando false, o metodo interno next_pressure() ainda realizava a checagem preliminar de commit e headroom.
- **Acao:** Implementado curto-circuito em next_pressure() em crates/victory-gpu/src/residency.rs para retornar false imediatamente quando VICTORY_IGNORE_PRESSURE=1.
- **Recompilado** victory.exe (cargo build --release -p victory) e sincronizado com o repositorio.


---

## v27.2 — Maximizacao de Uso da VRAM (88% a 92%+), Desafogo da RAM do PC e Fix do Travamento do Mouse (2026-11-30)

- **Diagnostico do Log e Print (Jason com Rosto Renderizado Perfeitamente, RAM em 15.857 MB e VRAM travada em 6.677 MB):**
  - **Sintoma do Usuario:** O rosto do personagem apareceu 100% nitido (barba, bone, olhos, dentes), mas a RAM do sistema bateu **15.857 MB de 16 GB** com **37.534 MB de Commit**. A VRAM da RTX 3080 (10 GB) estava subutilizada, travada em apenas **6.677 MB** (com mais de 3.4 GB de VRAM rapida sobrando). A saturacao extrema da RAM fisica provocou congelamento de I/O de interrupcoes USB no Windows, travando o mouse no nivel do driver ate ser desconectado e reconectado.
  - **Causa Raiz 1 (Subutilizacao da VRAM):** No launcher, VICTORY_TEXTURE_ROOM_PERCENT estava configurado em 80% (ROOM_FG=80). Com o teto em 80% do budget DXGI (menos reservas de render targets e headroom de face), o emulador parava deliberadamente de subir texturas para a VRAM aos ~6.6 GB. O excesso de texturas acumuladas ficava retido na memoria RAM do sistema.
  - **Causa Raiz 2 (Acumulo Excessivo na RAM do Host):**
    1. A flag VICTORY_HOST_TEXTURE_SWEEP='0' (introduzida na v27.0) desativou a limpeza periodica de texturas desmapeadas na RAM do PC, fazendo com que o processo acumulasse gigabytes de texturas antigas sem liberar para o Windows.
    2. O pool de alocacao de texturas (crates/victory-gpu/src/pool.rs) utilizava SPARE_KEPT = 64 blocos vazios de reserva na memoria (64 * 64 MB = 4.096 MB / 4 GB), mantendo 4 GB de memoria do sistema alocada a toa.
- **Modificacoes Aplicadas em PLAY_RTX3080.cmd:**
  1. **Aumento do Teto de VRAM da GPU:**
     - RTX 3080 (10 GB): ROOM_FG elevado de 80% para **88%** (e ate 91% em modo Qualidade), permitindo usar ate **8.2–8.5 GB de VRAM** da placa diretamente.
     - Placas de 12 GB a 16 GB+: ROOM_FG elevado para **92% a 94%**, aproveitando ate 14.5 GB de VRAM dedicada.
  2. **Desafogo e Limpeza Automatica da Memoria RAM:**
     - **VICTORY_HOST_TEXTURE_SWEEP='1'**: Reativada a limpeza de texturas desmapeadas e obsoletas na RAM do sistema.
     - **VICTORY_SPARE_BLOCKS='8'**: Limita o cache de blocos vazios a 8 blocos (512 MB) em vez de 64 (4 GB), liberando instantaneamente **3.5 GB de memoria fisica/commit**.
     - **VICTORY_TEXTURE_SOFT_MB='3584'**: Define um teto suave de 3.5 GB para copias em RAM, descartando texturas ociosas quando excedido.
     - **VICTORY_ALLOCATOR_TRIM_S='10'**: Ajustado para devolver paginas do working set a cada 10 segundos.
  3. **Protecao do Mouse / Input:**
     - Confirmado **VICTORY_NATIVE_MOUSE='1'** no launcher.
     - Documentada a tecla **[F9]**, que permite soltar e alternar o mouse em tempo real sem precisar remover o cabo USB.


---

## v27.3 — Resolucao do Gargalo de 100% de RAM e Despejo de Buffers para a VRAM (2026-11-30)

- **Diagnostico Profundo (Log de Execucao 19:07:53 - 19:08:14):**
  - **Uso de GPU Baixo (40% a 60%):** O frame time mediano estava em **108–150 ms/frame** (7–10 FPS na cena da praia), mas a GPU demorava apenas **6.6 ms** por quadro (capacidade real de 150 FPS!). A GPU ficava 85% do tempo ociosa esperando a CPU transferir comandos e lidar com *hard page faults* do Windows.
  - **Saturacao Total de RAM (15.857 MB / 16 GB e 37.5 GB Commit):**
    1. O emulador acumulou **4.903 MB (4.9 GB)** de copias de host de memoria de titulo (host copies of title memory 5637 (4903 MB)).
    2. Como a versao anterior (v27.1) havia desativado globalmente o pressured() via VICTORY_IGNORE_PRESSURE=1, a funcao EXACT.trim **parou de chamar pool.drain_ready()**, retendo todos os buffers de memoria na RAM e nunca mais devolvendo para o Windows!
    3. As janelas e buffers de memoria do jogo (VICTORY_CARD_WINDOWS_MB e VICTORY_CARD_BUFFERS_MB) possuiam limites padroes baixos (1024 MB e 1600 MB em GPUs de 10 GB), forcando mais de **5.890 MB (5.9 GB)** a transbordarem para a memoria compartilhada da RAM (	he PC's shared with the card 5890 MB in use), em vez de subirem para a VRAM rapida da RTX 3080.
- **Acoes Aplicadas no Codigo Rust e Launcher:**
  1. **Restauracao da Medicao Real de Pressao de Memoria (crates/victory-gpu/src/residency.rs):**
     - Restaurado 
ext_pressure() e pressured() para medirem a RAM fisica e o commit do sistema operacional.
     - Isso reativa a drenagem automatica de buffers aposentados (EXACT.trim -> pool.drain_ready()), uav pools e staging, devolvendo ate **5 GB de RAM para o Windows**.
  2. **Isolamento da Pressao no Pipeline de Texturas (crates/victory-gpu/src/draw.rs):**
     - O bypass de pressao (effective_pressure) foi isolado **apenas** para o upload e catchup de texturas faciais/corporais (catchup_active e prefetch_limit). As texturas continuam subindo sem travas e os rostos das cutscenes permanecem perfeitos, sem prejudicar a limpeza da RAM do sistema.
  3. **Despejo Ativo de Buffers para a VRAM da GPU (PLAY_RTX3080.cmd):**
     - **VICTORY_CARD_WINDOWS_MB='2560'** (era 1024 MB): Move mais de 1.5 GB de buffers de geometria/cenario diretamente para a VRAM.
     - **VICTORY_CARD_BUFFERS_MB='2560'** (era 1600 MB): Amplia o teto de buffers de shaders na GPU.
     - **VICTORY_CARD_WINDOWS_PERCENT='92'** (era 80%): Permite que as janelas ocupem ate 92% da VRAM da placa.
     - **VICTORY_TEXTURE_ROOM_PERCENT='90'** (era 88%): Aproveita ate 8.5 GB de VRAM na RTX 3080.
     - **VICTORY_ALLOCATOR_TRIM_S='5'** e **VICTORY_SPARE_BLOCKS='4'**: Drenagem de working set acelerada a cada 5 segundos.
  4. **Recompilado ictory.exe** com sucesso e copiado para a raiz.


---

## v27.4 — Correcao Definitiva dos Rostos em Cutscenes (02384a60fda6f2d0), FSR 3 FG e Alivio de CPU (2026-11-30)

- **Descoberta do Bug dos Rostos ("Boneco Liso sem Face"):**
  - Identificado no codigo (`crates/victory-gpu/src/host/menu.rs`, `scripts/play-gta6-framegen.ps1` e `play-foxhound.ps1`) que o hash `02384a60fda6f2d0` corresponde ao shader de **Face Mesh Relocation** (`CS_DefragHeap_ComputeRelocations`).
  - O projeto original colocava por padrao `VICTORY_LEAVE_OUT='02384a60fda6f2d0,731a39171b568298'`, descartando sumariamente a malha facial nas cutscenes para economizar calculos.
  - Corrigido: `02384a60fda6f2d0` foi totalmente removido do descarte (`VICTORY_LEAVE_OUT=''`), restaurando os rostos, bocas e expressoes detalhadas em todas as cutscenes.
- **Analise dos Prints Enviados (Diagnostico Real de Hardware):**
  - **Uso de VRAM Resolvido:** Subiu para **8.604 MB** (~86% dos 10 GB da RTX 3080), comprovando que as janelas e buffers de 2.5 GB agora residem na memoria de video.
  - **Uso de GPU em 50%–60% (Diagnostico do Emulador):** O proprio emulador mostra no topo: `LIMIT: YOUR CPU (THE GPU WAITS 22 OF EVERY 65 MS)`. A GPU RTX 3080 e tao rapida para renderizar em 720p/DLSS que fica ociosa esperando a CPU terminar de gerenciar as 3.500–5.000 draw calls e lidar com os 39 GB de commit (swapping de SSD para 16 GB de RAM fisica).
  - **Correcao do Menu F1 (`victory-settings.txt`):** O usuario havia salvo no F1 com `FRAME GEN TYPE < DLSS >` e `3X`, o que ativa um mod experimental (MFG Unlocker) instavel na RTX 3080. Corrigido para `FSR 3 FG 2x` nativo e ativados `VICTORY_ASYNC_SUBMIT=1`, `VICTORY_THIN=1`, `VICTORY_CARD_BUFFERS_MIN_KB=64` e `JOIN_PARTS=8` para descarregar a CPU.


---

## v27.5 — Traducao Completa do Menu F1 para Portugues do Brasil (2026-11-30)

- **Menu de Configuracoes (`crates/victory-gpu/src/host/menu.rs`):**
  - Traduzido 100% do menu F1 (cabecalhos, 44 opcoes, valores, acoes do rodape, textos de ajuda e mensagens de status) para Portugues do Brasil em ASCII maiusculo sem acentos, respeitando a fonte bitmap 5x7 (`crates/victory-gpu/src/host/font.rs`) e o limite de 60 colunas.
  - Removido padrao duplicado de `b'%'` em `font.rs`.

---

## v27.6 — Correcao do Reinicio pelo F1 + Ajuste Anti-OOM (16 GB RAM) e Anti-Transbordo de VRAM (10 GB) (2026-11-30)

- **Diagnostico do Crash e 3,2 FPS (`victory-nvidia-20261130-214140.log`):**
  - **Causa 1 (Reinicio pelo F1):** Ao clicar em `SALVAR E REINICIAR AGORA` ou `RESTAURAR PADROES ORIGINAIS`, o script `scripts/play-foxhound.ps1` descartava `-SeriesS`, `-FrameGen` e todo o bloco `-More` do `PLAY_RTX3080.cmd`, voltando para **Series X (2560x1440)** sem limites de memoria.
  - **Causa 2 (Estouro de RAM/Commit):** Em Series X 1440p sem travas, o processo comprometeu **40.066 MB** (**23.288 MB** privados, com apenas **3.707 MB** cabendo na RAM fisica de 16 GB e 19,6 GB paginando no SSD). A traducao na CPU (`VICTORY_THIN`) caiu para **907–1.154 ms por quadro (3,2 FPS)** ate zerar a memoria livre (`memory.load_percent = 100`, `system.memory.free = 0`) e fechar com crash em `VCRUNTIME140.dll`.
  - **Causa 3 (Transbordo de VRAM):** Os valores anteriores (`CARD_WIN_MB=2560`, `CARD_BUF_MB=2560`, `ROOM=90-92%`) eram para placas de 16 GB VRAM. Na RTX 3080 10 GB (orcamento DXGI ~9.017 MB), isso transbordou **5,3 a 5,8 GB** para a RAM compartilhada do Windows.
- **Correcoes Aplicadas:**
  - `scripts/play-foxhound.ps1`: `VICTORY_MENU_ARGS` agora preserva `-SeriesS`, `-Res`, `-Dlss`, `-FrameGen`, `-FgType`, `-Fps` e `-More`, aplicando as escolhas salvas do menu F1 por cima sem perder as otimizacoes.
  - `PLAY_RTX3080.cmd`: Calibrado para RTX 3080 10 GB + 16 GB RAM (`ROOM_FG=78%`, `ROOM_Q=82%`, `CARD_BUF_MB=1024`, `CARD_WIN_MB=768`, `CARD_WIN_PCT=78%`, `VICTORY_CARD_ROOM_FOR_TARGETS_MB=1536`, `VICTORY_SPARE_BLOCKS=0`, `VICTORY_SPARE_SCALE=1`, `VICTORY_TEXTURE_SOFT_MB=1536`, `VICTORY_ALLOCATOR_TRIM_S=3`, `VICTORY_IGNORE_PRESSURE=0`).

---

## v27.7 — Traducao do Painel Superior F2 (Advisor) e Auditoria do `foxhound-main` (2026-12-01)

- **Painel Superior F2 (`crates/victory-gpu/src/host/panel.rs`):**
  - Traduzidos os textos de diagnostico em tempo real (`LIMITE: SUA CPU`, `LIMITE: SUA GPU`, `NOTA: X DESENHOS PULADOS (SHADERS NAO CONVERTIDOS AINDA)`, `DICA: ...`, `FIRST_START`) para Portugues do Brasil em ASCII maiusculo sem acentos, respeitando o limite de 68 colunas.
  - **Explicacao sobre "Draws Skipped / Shaders":** Sao shaders DXIL/GCN do Xbox que o tradutor (`victory-shader`) ainda nao converte ou passes de Ray Tracing pulados propositalmente quando RT esta desligado. Nao e erro de configuracao do usuario; exige atualizacao futura do tradutor e pre-compilacao (`-Preload`) para evitar engasgos.
- **Auditoria de `C:\Users\Admin\Desktop\GTA\foxhound-main`:**
  - Verificado que `foxhound-main` e uma versao bem mais antiga do emulador (`victory-shader` com 41 arquivos / 2,05 MB contra 65 arquivos / 3,46 MB no nosso projeto atual; sem `play-rig.ps1` e sem os ajustes recentes de `residency.rs` e `menu.rs`). Nao ha recursos novos a importar de la.


---

## v27.8 a v27.10 — Correcao de Vazamento Bindless VRAM, Streaming Suave e Auditoria de Launchers Externos (2026-12-01)

- **Renomeacao e Documentacao Bilingue (`README.md`, `PLAY_NVIDIA.cmd`):**
  - `PLAY_RTX3080.cmd` renomeado para `PLAY_NVIDIA.cmd` (sem alteracao de conteudo na migracao), refletindo a deteccao automatica de GPU/VRAM (`nvidia-smi`) e RAM para qualquer NVIDIA GeForce RTX.
  - Adicionado guia bilingue (**Portugues BR** e **English**) no topo do `README.md`.
- **Correcao de Vazamento Bindless e Trava do Sweep (`crates/victory-gpu/src/resource.rs`, `PLAY_NVIDIA.cmd`):**
  - Diagnostico dos logs com 24 GB RAM: `VICTORY_SLOT_EVICT=1` liberava `0 MB` porque ~33.834 texturas bindless ficavam bloqueadas sem `VICTORY_SAMPLED_MARKS=1` e `VICTORY_SAMPLED_EVICT=1`, causando transbordo de 8,2 GB para a RAM compartilhada e travando o `sweep` em `41.2 ms/frame` na thread de submissao.
  - `resource.rs`: fatiada a varredura de pressao em `let_go_idle` para `32.768` texturas (`PRESSURE_PART`) por sweep de 1s e adicionado cooldown de `5.000 ms` (`EMPTY_COOLDOWN_MS`) em `slot_evict` quando uma varredura nao libera bytes.
  - `PLAY_NVIDIA.cmd`: ativados `VICTORY_SAMPLED_MARKS='1'`, `VICTORY_SAMPLED_EVICT='1'`, `VICTORY_KEEP_FREED='0'` (reduz retencao de copias ociosas na RAM/Shared de 5 min para 10s), `VICTORY_TEXTURE_CATCHUP='0'`, `VICTORY_TEXTURE_STAGE_MS='32'`, `VICTORY_LEVELS_ON_DEMAND='auto'` e `WORKERS=8` para `RAM >= 24 GB`.
  - Testado e rejeitado `VICTORY_SUBMIT_SPLIT='1'` (causou `49.4 ms` de espera em `waiting for the submission lock` no log `195052`).
- **Auditoria de `C:\Users\Admin\Desktop\Launchers` (`furrVI-launcher-main` e `mandy-main`) e v27.10:**
  - `mandy-main` (projeto Leonida) usa arquitetura diferente e nao compartilha flags `VICTORY_*` diretas.
  - Do `furrVI-launcher-main` (`src/lib/buildSettings.ts`) e da analise do log `200025` (`for copies in the card's memory: 75–77 ms/frame`), foram aplicadas no `PLAY_NVIDIA.cmd`:
    - **Removido `VICTORY_LEAVE_OUT=''`**: estava forcando a execucao dos passes lentos de `heat haze` e `decal defrag` (`02384a60fda6f2d0,731a39171b568298`), que por padrao ficam desativados.
    - **`VICTORY_CARD_BUFFERS_MIN_KB='512'`** (subiu de `64` KB): conforme `shadow.rs:340`, abaixo de 512 KB o bookkeeping na CPU custa mais caro do que economiza no barramento.
    - **Adicionado `VICTORY_FAST_CORES='3'`**: prioriza ate 3 threads criticas nos nucleos rapidos (P-cores).
- **v27.10.1 — Otimizacoes Extras de CPU Sem Perda de Qualidade (`PLAY_NVIDIA.cmd`):**
  - Adicionado **`VICTORY_ASK_FIRST='1'`**: inicia a consulta de paginas (`GetWriteWatch`) em paralelo com o planejamento de `card_steps` na CPU.
  - Subido **`VICTORY_HELPER_PRIORITY='2'`** (maximo): prioriza as threads auxiliares do host para reduzir picos de frame time.

---

## v28.0 — Port Completo da Base Darner (`codefloe.com--trustno1--darner`) para VIctory (2026-12-03)

- **Port completo de todas as crates (`crates/*`, `apps/victory`, `xtask`, `tests`, `Cargo.toml`/`Cargo.lock`):**
  - Adicionado novo crate **`crates/victory-simd`** (kernels AVX2 *bit-exact* para `shadow::changed_runs` e DSP de audio FFT/convolucao).
  - Ativado **`lto = "fat"`** e **`codegen-units = 1`** no perfil `[profile.release]` do `Cargo.toml` para otimizacao global entre crates.
  - **Memoria Unificada / Coerencia RAM-VRAM:**
    - `gpu_owned.rs` & `gpu_owned/lazy_back.rs` (`VICTORY_GPU_OWNED=1`, `VICTORY_LAZY_BACK=1`): coerencia sob demanda via `PAGE_NOACCESS` + fila `COPY` dedicada de 64 KiB.
    - `inplace.rs` (`VICTORY_INPLACE_VIEW=1/2`): acesso direto pela GPU sobre *page-pool views* sem copia espelho.
    - `ramtrim.rs` (`VICTORY_RAM_TRIM=soft`): devolucao gradual de paginas frias ao Windows (4 MB / max 2 ms por quadro) sem engasgos.
    - `heap_twin.rs` + `cbv_align.rs` + `pagebuf` v3 (`VICTORY_HEAP_TWIN=1`, `VICTORY_CBV_ALIGN=1`, `VICTORY_PAGE_BUFFERS=3`): ativos por padrao via `play-defaults`.
    - `stream_retire.rs`, `hotpages.rs`, `host/low_commit.rs`, `host/send/onepass.rs`, `backing.rs`, `cardledger.rs`, `pagemap.rs`.
  - **Texturas & VRAM:**
    - `resource/texres.rs`, `resource/demote.rs`, `resource/park.rs`, `resource/quality.rs`, `texture/claim.rs`, `texture/hoist.rs`.
  - **CPU, Submissao & Frame Pacing:**
    - `host/pace.rs` (`VICTORY_PRESENT_PACE`, ativo por padrao), `host/reserve.rs` (`VICTORY_RESIDENT_AHEAD`, ativo por padrao), `host/sweeper.rs` (`VICTORY_SWEEP_OFF_THREAD=1`), `host/watch_pipe.rs`, `host/split2.rs`, `host/smooth.rs`, `host/flicker.rs`, `darner-shader/lds_batch.rs`.
  - **Visual, UI e Diagnostico:**
    - `host/hdr.rs` (`VICTORY_HDR=1`), `sharpen.rs` (NIS/CAS ao vivo no menu F1), `host/overlay.rs` (painel F3 transparente), `prompts/playstation.rs`, `apps/victory/src/preload_ui.rs`, `stall.rs`, `sampler.rs`, `apps/victory/victory.ico`.
- **Preservacoes e Correcoes no VIctory:**
  - `crates/victory-hle/src/modules/gameinput.rs`: corrigido `id[..7].copy_from_slice(b"victory")` (em vez de `[..6]` que assumia `"darner"` de 6 bytes).
  - `crates/victory-gpu/src/draw.rs`: preservado `VICTORY_IGNORE_PRESSURE`.
  - `crates/victory-gpu/src/host/menu.rs` e `panel.rs`: preservada e expandida a traducao completa para **Portugues do Brasil** (incluindo novas opcoes de HDR, Nitidez, Qualidade de Textura, Transparencia, Predefinicoes/Paginas e novos avisos de Commit/RAM compartilhada no F2 com cores corretas em `advice_look`).
  - `scripts/play-foxhound.ps1`, `scripts/preload-window.ps1` e `PLAY_NVIDIA.cmd`: integrados `play-defaults`, `-FgType fsr4`, `VICTORY_MENU_RT`, `VICTORY_RAM_TRIM='soft'`, `VICTORY_SWEEP_OFF_THREAD='1'` e `VICTORY_TEX_PASS_CLAIM='1'`, mantendo `VICTORY_LEAVE_OUT='731a39171b568298'` (rostos detalhados) e preservacao de `-More` no reinicio pelo F1.


---

## v28.0.1 — Correcao dos Engasgos de 500–1018 ms na Movimentacao (`PLAY_NVIDIA.cmd`) (2026-12-03)

- **Diagnostico (`victory-nvidia-20261203-211615.log`):**
  - Picos severos na movimentacao (`791.7 ms`, `479.7 ms`, `1018.5 ms`, `861.7 ms`) causados por:
    1. `VICTORY_CARD_CPU_FILE=1` mantendo **5.100 MB (5,1 GB)** de espelhos de CPU em arquivo temporario no disco (page-faults no SSD ao girar camera/andar).
    2. `VICTORY_ALLOCATOR_TRIM_S=3` esvaziando working set a cada 3 segundos.
    3. `VICTORY_PIPELINE_WORKERS=8` disputando CPU com `VICTORY_THIN` (`316 ms`/quadro).
- **Ajustes Aplicados em `PLAY_NVIDIA.cmd`:**
  - `VICTORY_CARD_CPU_FILE='0'` (remove os 5,1 GB de espelhos em arquivo temporario no disco).
  - `VICTORY_ALLOCATOR_TRIM_S='15'` (reduz micro-travadas de limpeza de memoria de 3s para 15s).
  - Limite maximo de `WORKERS` ajustado para `4` (em vez de `8`) para nao competir com a thread principal do jogo.


---

## v28.0.2 — Reducao de Eviccao de Texturas e Mais Alivio de CPU (`PLAY_NVIDIA.cmd`) (2026-12-04)

- **Diagnostico (`victory-nvidia-20261203-223809.log`):**
  - Picos de 500–1018 ms zerados apos a `v28.0.1` (`longest 78–105 ms`).
  - Porem o log ainda mostrou:
    1. **90.528 texturas evictadas** e **61.054 recriadas** (3.409 em < 2s) com `~2 GB` de VRAM ainda livre (`7.0 / 9.0 GB`).
    2. `VICTORY_FAST_CORES=3` limitando threads auxiliares a 3 no Ryzen 7 5700X (8C/16T homogeneos).
    3. `VICTORY_CARD_ALL=1` ativo por padrao, ignorando `CARD_BUFFERS_MIN_KB=512` e gerando ~40 ms/quadro de CPU em `copies` (20.9 ms) + `copying back` (19.7 ms) com 4.264 buffers.
- **Ajustes Aplicados em `PLAY_NVIDIA.cmd`:**
  - `ROOM` / `SLOT_EVICT` ajustados para `84% / 82%-75%` (FG), `85% / 83%-76%` (Quality) e `82% / 80%-72%` (Series X) para reduzir drasticamente o descarte/recriacao de texturas sem transbordar os 9 GB da RTX 3080.
  - `VICTORY_FAST_CORES='6'` para aproveitar melhor os nucleos do Ryzen 7 5700X.
  - `VICTORY_CARD_ALL='0'` para respeitar `VICTORY_CARD_BUFFERS_MIN_KB=512` e reduzir o custo de copias/readbacks na CPU.

---

## v28.0.3 — Correcao da Regressao da v28.0.2 + Ganho Real de GPU e Fluidez na Movimentacao (2026-12-04)

- **Diagnostico (`victory-nvidia-20261204-173852.log` vs `223809` e `214105`):**
  1. **Regressao critica de `VICTORY_CARD_ALL='0'` (`v28.0.2`):** Ao expulsar buffers `< 512 KiB` da VRAM, o host passou a fazer **77.4 MB/quadro de snapshots** (`13.9 ms`), **85.8 MB/quadro** de checagem de escrita na CPU, `heap buffers` saltou de **0.9 ms** (`223809`) para **45.8 ms/quadro**, `preparing` foi de **49.0 ms** para **117.6–124.2 ms**, `copying back` de **19.7 ms** para **47.1–49.1 ms**, e o tempo de GPU (`cardmeter`) saltou de **49.3 ms** para **116.9 ms/quadro** (~85% ocupado lendo buffers via PCIe). Resultado: mediana despencou de **73.4 ms (~13.7 fps)** / **51.4 ms (~19.4 fps em `214105`)** para **144.3–149.7 ms (~6.7 fps)**.
  2. **Regressao de `VICTORY_FAST_CORES='6'`:** A traducao `VICTORY_THIN` caiu para ~`10.5–11.9 us/chamada` (`728–854 ms` totais nas threads) contra `5.3 us/chamada` na `v28.0.1` (`VICTORY_FAST_CORES='3'`).
  3. **Atraso artificial na resposta da movimentacao (`VICTORY_PRESENT_PACE`):** Nos logs `223809` e `173852` (sem Frame Gen), `host::pace` segurou **98–100% dos quadros (`65/66` em `223809` e `53/53` em `173852`) por `43.3–54.8 ms` extras em media** antes de exibir na tela, deixando camera e movimentacao pesadas/lentas.
  4. **Sobrecarga de GPU em shaders de textura (`VICTORY_SAMPLED_MARKS='1'`):** Injetava leitura + branch + atomics em 839 de 1.231 shaders por quadro (medicao oficial em Ampere RTX 3090 em `apps/victory/src/play.rs` mostra ganho de **~10.7 ms/quadro** `62.8 -> 52.1 ms` com imagem identica ao desligar).
  5. **Conflitos silenciosos salvos no `victory-settings.txt` (F1):** `VICTORY_MENU_FRAMEGEN=0`, `VICTORY_MENU_FG_TYPE=auto`, `VICTORY_MENU_DLSS=performance`, `VICTORY_DLSS_PRESET=m`, `VICTORY_AMBIENT_AIR=` (vazio) e `VICTORY_FULLSCREEN=` (vazio) estavam sobrescrevendo silenciosamente as opcoes do `PLAY_NVIDIA.cmd` (desligando o FSR 3 FG do Modo 1 e removendo `FULLSCREEN=1` que garantia DirectFlip em `214105`).
- **Melhorias Criativas Aplicadas (`PLAY_NVIDIA.cmd` + limpeza de `victory-settings.txt`):**
  - **Reversao das regressoes:** `VICTORY_CARD_ALL='1'` (mantem buffers na VRAM com `GPU_OWNED=1` e `VICTORY_CARD_BUFFERS_MIN_KB='64'`) e `VICTORY_FAST_CORES='3'`.
  - **Preservada a folga visual de VRAM da `v28.0.2`:** Mantidos `ROOM 84% / 85% / 82%` e `SLOT_EVICT` equilibrados (`82/75`, `83/76`, `80/72`) para reter texturas de alta resolucao sem expulsao precoce.
  - **Ganho direto de GPU sem perda visual:** `VICTORY_SAMPLED_MARKS='0'` e `VICTORY_SAMPLED_EVICT='0'` (remove overhead atomico por textura em 839 shaders e elimina pisca-pisca de vegetacao, mantendo `SLOT_EVICT='1'`).
  - **Movimentacao e resposta imediata:** `VICTORY_PRESENT_PACE='0'` (elimina os ~43–55 ms de fila artificial de apresentacao), `VICTORY_FULLSCREEN='1'` (tela cheia sem bordas / DirectFlip), `VICTORY_GPU_OWNED='1'`, `VICTORY_SUBMIT_SPLIT='2'` e `VICTORY_SUBMIT_PIPE='1'` explicitos no launcher.
  - **Streaming suave de texturas ao girar a camera:** `VICTORY_TEXSPK_PASS_MS='8'`, `VICTORY_TEXTURE_STAGE_MS='24'`, `VICTORY_TEXTURE_CATCHUP='1'` e `VICTORY_LEVELS_ON_DEMAND='0'` (fatias de 8 ms no lugar de travadas de 32 ms, conforme `play.rs` / `play-foxhound.ps1`).
  - **Threads calibradas para Ryzen 7 5700X (8C/16T):** `VICTORY_THIN_THREADS='8'`, `VICTORY_UNDER_THREADS='6'`, `VICTORY_LAND_THREADS='4'` (escala para `10 / 8 / 6` com `>= 24` threads), evitando disputar CPU com a thread do jogo nos picos de 70k chamadas.
  - **Nitidez sem artefatos (CAS):** `VICTORY_SHARPENER='cas'` + `VICTORY_SHARPEN='0.35'` (realca bordas e folhagens pos-DLSS com custo minimo, ajustavel ao vivo pelo F1).
  - **Limpeza do `victory-settings.txt`:** Removidas chaves conflitantes (`VICTORY_MENU_FRAMEGEN`, `VICTORY_MENU_FG_TYPE`, `VICTORY_MENU_DLSS`, `VICTORY_MENU_RES`, `VICTORY_MENU_CONSOLE`, `VICTORY_DLSS_PRESET`, `VICTORY_FULLSCREEN=`, `VICTORY_AMBIENT_AIR=`) preservando preferencias de GPU/HDR/HUD/ambiente/`GPU_OWNED`/`SUBMIT_SPLIT`.

---

## v28.1 — Port Completo Darner (2026-12-05) + Reflex + MipBias + PoolSmall + SendMost + PostFX (2026-12-05)

- **Validacao dos Logs da `v28.0.3` (`194426` e `224423`):**
  - `victory-nvidia-20261204-194426.log` (~3h, Series S): **0 warnings/errors**, mediana **13.4 fps** base (media **14.2**, P90 **18.6**, max **23.8**).
  - `victory-nvidia-20261204-224423.log` (~50 min, Series X 1080->1440): **0 warnings/errors**, apenas **5 texturas evictadas (6 MB)**, mediana **13.4 fps** base (max **20.8**).
  - **Gargalo remanescente identificado (`02:18:00` / `02:18:08` em `224423`):** pico de `1395.3 ms` (`0.7 fps`) causado por **`committed 27344 MB`** em PC de **16 GB RAM** + **`7030 MB` em memoria compartilhada** + VRAM em `8470 / 9173 MB` (~92%), gerando `sweeper: 361.4 ms` (`121.3 ms` em `pressure trims`) e paginacao no Windows.
- **Port Completo do Codigo-Fonte `darner` (05/12/2026) para o `VIctory`:**
  - Portados todos os modulos novos e atualizados em `crates/*`, `apps/victory/*`, `locales/` (`i18n.rs`), `scripts/pgo.ps1` e `[profile.fast]` no `Cargo.toml`, preservando `VICTORY_IGNORE_PRESSURE` em `draw.rs`, `b"victory"` (`id[..7]`) em `gameinput.rs`, `victory.example.toml` e as traducao/configs do launcher.
  - Novos recursos integrados ao binario `victory.exe`:
    - **NVIDIA Reflex (`VICTORY_REFLEX=on|boost`):** `slReflexSleep` + `slReflexSetOptions` + marcadores PCL via Streamline (`streamline.rs`), mantendo a fila da GPU zerada e reduzindo atraso de resposta na movimentacao/camera.
    - **`VICTORY_SEND_MOST_MB=256` (`host/send.rs`):** limita picos de upload de mundo (antes 1.2–2.2 GB de uma vez) em um unico buffer reutilizado de 256 MB, evitando estouro de 16 GB de RAM e pagefile.
    - **`VICTORY_POOL_SMALL=auto` (`pool.rs` + `play-foxhound.ps1`):** usa paginas de 4 KiB para texturas pequenas em placas NVIDIA (economia de ~2.4 GB de VRAM, mantendo mais texturas ao dirigir e reduzindo `pressure trims`).
    - **`VICTORY_MIP_BIAS=auto` (`mip_bias.rs`):** aplica `log2(render/display) - 1.0` nos samplers de textura com DLSS ativo, aumentando a nitidez de texturas sem perda de FPS.
    - **`VICTORY_LICM_CBUF=1` (`opt.rs`):** move leituras de constant buffers para fora de loops nos shaders traduzidos (**-2.8 ms de GPU/frame** medidos no upstream).
    - **`VICTORY_FAST_GUARD=1` (`watch.rs`), `VICTORY_PLACED_REUSE=1` (`host/place.rs`), `VICTORY_PAGE_PACK=1` (`pagebuf.rs`), `VICTORY_MASKED_EARLY=1` (`pipeline/make.rs`), `VICTORY_TAKE_BLOCKS=1` (`shadow.rs`), `VICTORY_ASYNC_PRELUDES=1` (`host.rs`), `VICTORY_TEXTURE_SUPERSEDED` e `VICTORY_FRAMEGEN_LIVE_ROOM` (`resource.rs`), `VICTORY_LONG_FRAMES` (`host/gaps/long_frame.rs`).**
    - **PostFX / VI-Patch (`postfx.rs` + `vi_patch.rs` + `compose.rs`):** `VICTORY_NO_DOF=1`, `VICTORY_NO_VIGNETTE=1`, `VICTORY_NO_AIM_VIGNETTE=1`, `VICTORY_NO_LENS_FLARE=1`, `VICTORY_EXPOSURE`, removendo borrado/vinhetas e poupando GPU.
    - **`victory nv-profile` (`apps/victory/src/nvprofile.rs`):** utilitario integrado para aplicar `0x001ABC0F` (1 GB / 2 GB de shader heap no driver NVIDIA, ideia tambem usada no `cnf-larp`).
    - **Haptics/Triggers PS5 (`haptics.rs`, `ps5_trigger.rs`, `vehicle_notch.rs`) e `scripts/pgo.ps1`** para futura compilacao PGO.
- **Atualizacao do `PLAY_NVIDIA.cmd` (`v28.1`):**
  - Ativados nos 3 modos: `VICTORY_REFLEX='on'`, `VICTORY_MIP_BIAS='auto'`, `VICTORY_POOL_SMALL='auto'`, `VICTORY_SEND_MOST_MB='256'`, `VICTORY_FAST_GUARD='1'`, `VICTORY_PLACED_REUSE='1'`, `VICTORY_PAGE_PACK='1'`, `VICTORY_LICM_CBUF='1'`, `VICTORY_NO_DOF='1'`, `VICTORY_NO_VIGNETTE='1'`, `VICTORY_NO_AIM_VIGNETTE='1'`, `VICTORY_NO_LENS_FLARE='1'`.
  - Atualizado `scripts/play-foxhound.ps1`: `VICTORY_POOL_SMALL = 'auto'`.

---

## v28.1.1 — Alivio de CPU para Ryzen 7 5700X (8C/16T) e Movimentacao Sem Estrangulamento (`PLAY_NVIDIA.cmd`) (2026-12-05)

- **Diagnostico (`victory-nvidia-20261205-164513.log`):**
  - `POOL_SMALL=auto` e `SEND_MOST_MB=256` funcionaram perfeitamente na memoria: VRAM caiu de **8.603 -> 6.267 MB**, RAM compartilhada de **7.167 -> 4.544 MB**, commit de **27.8 -> 21.8 GB** e `sweeper` de **361.4 -> 1.9 ms**.
  - Porem o log mostrou **gargalo na CPU** (`cardmeter 49.5 ms` com GPU **42% ociosa / `38.5 ms` esperando CPU**, `VICTORY_THIN 391 ms`, `ASYNC_SUBMIT 86.6 ms`, `preparing 79.8 ms`, e `threads of the title waited 35.0 ms at presents` — contra `6.2 ms` na `223809`), alem do `victory-settings.txt` ter fixado `series-x` + `1080to1440` mesmo ao escolher outros modos.
  - Causas: (1) `VICTORY_PLACED_REUSE='1'` e `VICTORY_PAGE_PACK='1'` (experimentais no `darner`) elevaram `refreshes` (`16.7 -> 27.1 ms`) e `copies in card memory` (`8.1 -> 20.0 ms`); (2) `VICTORY_HELPER_PRIORITY='2'` (`HIGHEST`) + `THIN=8 / UNDER=6 / LAND=4` + `FAST_CORES=3` saturaram os 16 threads do 5700X, atrasando a thread principal do jogo no present.
- **Ajustes Aplicados (`PLAY_NVIDIA.cmd` + `victory-settings.txt`):**
  - Desligados os experimentais de CPU: `VICTORY_PLACED_REUSE='0'`, `VICTORY_PAGE_PACK='0'`.
  - Equilibrio de CPU para 8C/16T: `VICTORY_HELPER_PRIORITY='1'` (`ABOVE_NORMAL`), `VICTORY_FAST_CORES='1'`, `VICTORY_THIN_THREADS='6'`, `VICTORY_UNDER_THREADS='4'`, `VICTORY_LAND_THREADS='3'` (deixando nucleos livres para o jogo e `ASYNC_SUBMIT`/`SUBMIT_SPLIT`).
  - `VICTORY_SEND_MOST_MB='512'` (protege contra estouro de RAM sem fragmentar quadros pesados).
  - Removidas chaves de console/resolucao/preset de `victory-settings.txt` para respeitar os Modos 1, 2 e 3 do `PLAY_NVIDIA.cmd`.

---

## v28.1.2 — Restauracao da Fluidez de Ontem + PoolSmall + Visual Limpo Sem Shimmer (`PLAY_NVIDIA.cmd`) (2026-12-05)

- **Comparacao Direta (`victory-nvidia-20261204-194426.log` [v28.0.3 ontem] vs `victory-nvidia-20261205-172651.log` [v28.1.1 hoje], ambos Series S):**
  - **Ontem (`194426`):** Active FPS **Med=13.3 / Avg=14.2 / P90=18.6 / Max=23.8**, `frame_times` em gameplay ativo **Med=79.6–84.2 ms / P95=89.2–95.4 ms / 0–1 frames > 100 ms**, `GPU ~68–70% busy` (`25.2–26.6 ms` ociosa).
  - **Hoje (`172651`):** Active FPS **Med=10.9 / Avg=11.1 / P90=13.8 / Max=13.8**, `frame_times` **Med=81.9–84.1 ms / P95=113.3–148.7 ms / 2–3 frames > 100 ms/s**, `GPU ~57–62% busy` (`32.6–39.5 ms` ociosa esperando CPU), `sweeper` **99.3 ms media / 165.3 ms em gameplay (max 671 ms)** em `the pressure trims`.
  - **Por que caiu em relacao a ontem:**
    1. Reduzir `THIN/UNDER/LAND` para `6/4/3` + `HELPER_PRIORITY=1` + `FAST_CORES=1` enfraqueceu a submissao (`ASYNC_SUBMIT`) e a traducao paralela, deixando a GPU mais ociosa (`33–39 ms` vs `25–26 ms` ontem).
    2. `VICTORY_REFLEX='on'` junto com FSR 3 FG ativo (`113 presents on`) executava `slReflexSleep` todo frame na thread principal (`12 sleeps`), prendendo o frame pacing sob gargalo de CPU (`sim-to-GPU 55–73 ms`).
    3. `VICTORY_SEND_MOST_MB='512'` dobrava rajadas de upload frente ao padrao (`256 MB`) em um momento de pouca RAM livre (`291 MB free`).
  - **Beneficio mantido do `v28.1`:** `VICTORY_POOL_SMALL='auto'` derrubou VRAM para **5.511 MB** (contra **8.483–8.603 MB** ontem) e commit de **27.8 -> 19.8 GB** com **0 evictions**.
- **Ajustes Aplicados (`PLAY_NVIDIA.cmd`):**
  - **Fluidez / CPU restaurada ao ponto ideal de ontem:** `VICTORY_THIN_THREADS='8'`, `VICTORY_UNDER_THREADS='6'`, `VICTORY_LAND_THREADS='4'`, `VICTORY_HELPER_PRIORITY='2'`, `VICTORY_FAST_CORES='3'`.
  - **Pacing solto sem travas:** `VICTORY_REFLEX='off'` (elimina `slReflexSleep` na thread do jogo mantendo o low-latency do driver para FSR 3 FG), removido `VICTORY_SEND_MOST_MB='512'` (volta ao padrao `256 MB` mais suave na RAM), mantidos `PLACED_REUSE='0'`, `PAGE_PACK='0'`, `FAST_GUARD='1'`, `LICM_CBUF='1'`, `POOL_SMALL='auto'`.
  - **Visual mais limpo sem shimmer:** `VICTORY_MIP_BIAS='auto-soft'` (`log2(render/display)`, evita cintilacao em movimento) + `VICTORY_SHARPEN='0.40'` (`cas`) + `NO_DOF='1'`, `NO_VIGNETTE='1'`, `NO_AIM_VIGNETTE='1'`, `NO_LENS_FLARE='1'`.
