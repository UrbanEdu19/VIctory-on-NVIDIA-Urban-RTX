# VIctory on NVIDIA — Urban RTX Edition (v26.3)

Fork/edição otimizada baseada no projeto original **VIctory on NVIDIA** (baseado no **VIctory**), com foco em **estabilidade de VRAM (zero crashes no mundo aberto)**, **fim de flickering/manchas pretas**, **cores naturais sem névoa lavada** e **otimização para placas NVIDIA RTX 3080 (10 GB VRAM) / Ryzen 7 5700X**.

> **Aviso Legal:** Este repositório **não contém nenhum arquivo do jogo** (`.rpf`, `.exe`, `.dll` proprietárias, assets ou vídeos). Você precisa possuir os arquivos originais do jogo localmente para executar.

---

## O que foi otimizado nesta versão (v26.3)

Todas as etapas e testes estão documentados em [OTIMIZACOES_DIARIO.md](OTIMIZACOES_DIARIO.md). Os principais destaques no launcher [PLAY_RTX3080.cmd](PLAY_RTX3080.cmd):

- **Motor Atualizado + Menos Gargalo de VRAM/CPU:** `VICTORY_POOL_SMALL=1` (~800 MB menos VRAM), `VICTORY_SOFT_VIEWS=copies` (sem travar em cortes de vídeo), `VICTORY_GPU_DETILE=1`, `VICTORY_INDIRECT_MERGE=1`, `VICTORY_WC_NO_BACK=1` e `VICTORY_EARLY_DEPTH=1`.
- **Menos Picos em 16 GB de RAM:** `-Preload` (pré-compila shaders antes do jogo abrir) + `VICTORY_PIPELINE_WORKERS=2`.
- **Zero Flickering e Zero Patches Pretos:** Sincronização segura de heaps (`VICTORY_SHOW_AFTER=1`, `VICTORY_KEEP_SHOWN=1`) e `VICTORY_LEVELS_ON_DEMAND=0`.
- **Estabilidade Total em 10 GB VRAM (Mundo Aberto):** `VICTORY_SLOT_EVICT=1` calibrado (`78/71%` no Modo 1 com FG, `82/75%` no Modo 2 sem FG, `128 MB`) + `VICTORY_ALLOCATOR_TRIM=1` (`15s`).
- **Cores Naturais e Profundidade:** `VICTORY_AMBIENT=1.6`, `VICTORY_AMBIENT_AIR=0.05` (remove a névoa cinzenta/lavada), `VICTORY_AMBIENT_SPECULAR=1` e `VICTORY_AMBIENT_SHADE=0.75,0.45`.
- **Dois Modos Prontos no Launcher:**
  1. **Modo 1 (`FLUIDEZ + CORES LIMPA`):** Perfil Series S + **DLSS Balanced (Preset K)** + **AMD FSR 3 Frame Generation 2x**.
  2. **Modo 2 (`MAXIMA QUALIDADE LIMPA`):** Perfil Series S + **DLSS Quality (Preset K)** sem Frame Generation (imagem mais nítida e sem artefatos de interpolação).

---

## Como Rodar Passo a Passo

### Pré-requisitos
1. **Windows 10 ou 11** (64 bits) com driver NVIDIA atualizado.
2. **Arquivos do jogo** já extraídos em uma pasta local (ex.: `C:\PastaDoJogo`).
3. **Rust instalado** ([rustup.rs](https://rustup.rs/)) — necessário na primeira vez para compilar o `victory.exe` automaticamente pelos scripts `.cmd` (ou baixe/copie um `victory.exe` já compilado para a pasta).
4. **PowerShell 7 (`pwsh`)** instalado (recomendado pelo `Play-VIctory.cmd` e `PLAY_RTX3080.cmd`).

### Passo 1: Copiar os arquivos do port para a pasta do jogo
Coloque os arquivos deste repositório na **mesma pasta onde está o executável do jogo** (`game_scarlett_master.exe`), ou aponte `game_dir.txt` / `victory.toml` para a pasta do jogo.

### Passo 2: Baixar as DLLs de Upscaling / Frame Gen (apenas na 1ª vez)
Execute os scripts auxiliares incluídos:
- Para **NVIDIA DLSS**: execute `Get-NVIDIA-DLSS.cmd`
- Para **AMD FSR 3 Frame Generation** (necessário para o Modo 1 em placas RTX 20/30): execute `Get-AMD-FSR.cmd`

*(Esses scripts baixam as DLLs oficiais direto da NVIDIA/AMD para as pastas `nvidia-sdk/` e `amd-sdk/`.)*

### Passo 3: Iniciar o Jogo
1. Dê duplo clique em **`PLAY_RTX3080.cmd`** (ou execute pelo terminal).
2. Escolha a opção desejada:
   - Digite **`1`** para **Fluidez + Cores Limpa** (DLSS Balanced + FSR 3 Frame Gen 2x).
   - Digite **`2`** para **Máxima Qualidade Limpa** (DLSS Quality, sem Frame Gen).
3. Dentro do jogo, você pode apertar **`F1`** a qualquer momento para abrir o menu do VIctory e ajustar opções em tempo real.

---

## Logs e Diagnóstico
Se precisar depurar desempenho ou algum erro, os logs são salvos automaticamente em:
- `%LOCALAPPDATA%\victory\logs\` (`victory-nvidia-*.log`)
- `%LOCALAPPDATA%\VIctory\data\7952987A\crashes.log`
