@echo off
setlocal
set "PS1=%~dp0scripts\play-foxhound.ps1"
set "GAME=%~dp0game_scarlett_master.exe"
if not exist "%GAME%" if exist "%~dp0..\game_scarlett_master.exe" set "GAME=%~dp0..\game_scarlett_master.exe"
if not exist "%GAME%" if exist "%~dp0game_dir.txt" (
    for /f "usebackq delims=" %%D in ("%~dp0game_dir.txt") do if exist "%%~D\game_scarlett_master.exe" set "GAME=%%~D\game_scarlett_master.exe"
)
set "PSH=powershell"
where pwsh >nul 2>nul && set "PSH=pwsh"

set "GPU_NAME=NVIDIA RTX 30 (Auto)"
set "VRAM_MB=10240"
for /f "tokens=1,2 delims=," %%A in ('nvidia-smi --query-gpu=name^,memory.total --format=csv^,noheader^,nounits 2^>nul') do (
    set "GPU_NAME=%%~A"
    set "VRAM_MB=%%~B"
)
set "VRAM_MB=%VRAM_MB: =%"

set "RAM_GB=16"
for /f %%R in ('%PSH% -NoProfile -Command "[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)" 2^>nul') do set "RAM_GB=%%R"

set "WORKERS=2"
if %RAM_GB% GEQ 24 set "WORKERS=4"

set "VRAM_TIER=10GB (RTX 3080 Safe 16GB RAM)"
set "ROOM_FG=78"
set "EVICT_FG_HI=76"
set "EVICT_FG_LO=68"
set "ROOM_Q=78"
set "EVICT_Q_HI=75"
set "EVICT_Q_LO=66"
set "ROOM_SX=76"
set "EVICT_SX_HI=74"
set "EVICT_SX_LO=65"
set "EVICT_MB=256"
set "CARD_WIN_MB=512"
set "CARD_BUF_MB=768"
set "CARD_WIN_PCT=75"
set "SOFT_MB=1536"
set "SPARES=0"

if %RAM_GB% GEQ 24 (
    set "SOFT_MB=1792"
    set "SPARES=0"
)

if %VRAM_MB% GEQ 11776 (
    set "VRAM_TIER=12GB-16GB+ (Alto Desempenho)"
    set "ROOM_FG=88"
    set "EVICT_FG_HI=86"
    set "EVICT_FG_LO=80"
    set "ROOM_Q=92"
    set "EVICT_Q_HI=90"
    set "EVICT_Q_LO=84"
    set "ROOM_SX=90"
    set "EVICT_SX_HI=88"
    set "EVICT_SX_LO=82"
    set "EVICT_MB=256"
    set "CARD_WIN_MB=2048"
    set "CARD_BUF_MB=2048"
    set "CARD_WIN_PCT=88"
)

echo ============================================================================
echo   GTA VI - Configuracao Otimizada Serie RTX 30 (10 GB a 16 GB+ VRAM)
echo   VIctory-NVIDIA v28.0 (Base Darner Completa + LTO Fat + SIMD + Heap Twin + RamTrim Soft)
echo   GPU: %GPU_NAME% (%VRAM_MB% MB) ^| RAM: %RAM_GB% GB
echo   Perfil Ativo: %VRAM_TIER% ^| Workers: %WORKERS%
echo   Dica Mouse: Pressione [F9] no jogo para alternar/liberar o mouse se travar.
echo ============================================================================
echo   1. [RECOMENDADO - FLUIDEZ + CORES] Series S + DLSS Balanced K + FSR 3 FG 2x
echo      - ROOM %ROOM_FG%%% ^| Buffers VRAM %CARD_BUF_MB% MB + Windows %CARD_WIN_MB% MB (%CARD_WIN_PCT%%%)
echo      - Evita estouro de RAM/Pagefile (SOFT=%SOFT_MB%MB, SPARE=%SPARES%, TRIM=15s, CPU_FILE=0)
echo      - SKIP_BINK=1 (Sem tela preta) + Rostos detalhados nas cutscenes
echo   2. [MAXIMA NITIDEZ SEM FG] Series S + DLSS Quality K (Sem Frame Gen)
echo      - ROOM %ROOM_Q%%% ^| Imagem mais nitida sem artefatos de interpolacao
echo      - Uso controlado de VRAM sem transbordar para RAM compartilhada
echo   3. [SERIES X 1080p-^>1440p - EXIGE MAIS RAM] DLSS Balanced K
echo      - ROOM %ROOM_SX%%% ^| Resolucao maior (use apenas se tiver RAM livre)
echo   Q. Sair
echo.
choice /C 123Q /N /M "Escolha 1, 2, 3 ou Q: "
if errorlevel 4 goto :eof
if errorlevel 3 goto :seriesx
if errorlevel 2 goto :seriess_quality
if errorlevel 1 goto :seriess_fg

:seriess_fg
echo.
echo Iniciando Modo 1 [v28.0 SERIES S + FSR3 FG + DARNER CORE] (%VRAM_TIER% ^| ROOM %ROOM_FG%%% ^| WORKERS=%WORKERS%)...
%PSH% -NoProfile -ExecutionPolicy Bypass -Command "& '%PS1%' -Exe '%GAME%' -Build release -SeriesS -Dlss balanced -FrameGen -FgType fsr -Preload -More @{ VICTORY_DLSS_PRESET='k'; VICTORY_PIPELINE_WORKERS='%WORKERS%'; VICTORY_FAST_CORES='3'; VICTORY_HELPER_PRIORITY='2'; VICTORY_ASK_FIRST='1'; VICTORY_COMPILE_MEMORY='0'; VICTORY_INDIRECT_MERGE='1'; VICTORY_GPU_DETILE='1'; VICTORY_RAM_TRIM='soft'; VICTORY_SWEEP_OFF_THREAD='1'; VICTORY_TEX_PASS_CLAIM='1'; VICTORY_AMBIENT='1.6'; VICTORY_AMBIENT_AIR='0.05'; VICTORY_AMBIENT_SPECULAR='1'; VICTORY_AMBIENT_SHADE='0.75,0.45'; VICTORY_LEVELS_ON_DEMAND='auto'; VICTORY_ALLOCATOR_TRIM='1'; VICTORY_ALLOCATOR_TRIM_S='15'; VICTORY_CARD_CPU_FILE='0'; VICTORY_SLOT_EVICT='1'; VICTORY_SAMPLED_MARKS='1'; VICTORY_SAMPLED_EVICT='1'; VICTORY_SLOT_EVICT_PERCENT='%EVICT_FG_HI%'; VICTORY_SLOT_EVICT_LOW_PERCENT='%EVICT_FG_LO%'; VICTORY_SLOT_EVICT_MB='%EVICT_MB%'; VICTORY_TEXTURE_ROOM_PERCENT='%ROOM_FG%'; VICTORY_CARD_ROOM_FOR_TARGETS_MB='1536'; VICTORY_CARD_WINDOWS_MB='%CARD_WIN_MB%'; VICTORY_CARD_WINDOWS_PERCENT='%CARD_WIN_PCT%'; VICTORY_CARD_BUFFERS_MB='%CARD_BUF_MB%'; VICTORY_CARD_BUFFERS_MIN_KB='512'; VICTORY_ASYNC_SUBMIT='1'; VICTORY_THIN='1'; VICTORY_JOIN_PARTS='8'; VICTORY_TEXTURE_CATCHUP='0'; VICTORY_TEXSPK_PASS_MS='32'; VICTORY_TEXTURE_STAGE_MS='32'; VICTORY_SKIP_BINK='1'; VICTORY_IGNORE_PRESSURE='0'; VICTORY_KEEP_FREED='0'; VICTORY_HOST_TEXTURE_SWEEP='1'; VICTORY_SPARE_BLOCKS='%SPARES%'; VICTORY_SPARE_SCALE='1'; VICTORY_TEXTURE_SOFT_MB='%SOFT_MB%'; VICTORY_NATIVE_MOUSE='1' }"
goto :end

:seriess_quality
echo.
echo Iniciando Modo 2 [v28.0 SERIES S + DLSS QUALITY + DARNER CORE] (%VRAM_TIER% ^| ROOM %ROOM_Q%%% ^| WORKERS=%WORKERS%)...
%PSH% -NoProfile -ExecutionPolicy Bypass -Command "& '%PS1%' -Exe '%GAME%' -Build release -SeriesS -Dlss quality -NoFrameGenReady -Preload -More @{ VICTORY_DLSS_PRESET='k'; VICTORY_PIPELINE_WORKERS='%WORKERS%'; VICTORY_FAST_CORES='3'; VICTORY_HELPER_PRIORITY='2'; VICTORY_ASK_FIRST='1'; VICTORY_COMPILE_MEMORY='0'; VICTORY_INDIRECT_MERGE='1'; VICTORY_GPU_DETILE='1'; VICTORY_RAM_TRIM='soft'; VICTORY_SWEEP_OFF_THREAD='1'; VICTORY_TEX_PASS_CLAIM='1'; VICTORY_AMBIENT='1.6'; VICTORY_AMBIENT_AIR='0.05'; VICTORY_AMBIENT_SPECULAR='1'; VICTORY_AMBIENT_SHADE='0.75,0.45'; VICTORY_LEVELS_ON_DEMAND='auto'; VICTORY_ALLOCATOR_TRIM='1'; VICTORY_ALLOCATOR_TRIM_S='15'; VICTORY_CARD_CPU_FILE='0'; VICTORY_SLOT_EVICT='1'; VICTORY_SAMPLED_MARKS='1'; VICTORY_SAMPLED_EVICT='1'; VICTORY_SLOT_EVICT_PERCENT='%EVICT_Q_HI%'; VICTORY_SLOT_EVICT_LOW_PERCENT='%EVICT_Q_LO%'; VICTORY_SLOT_EVICT_MB='%EVICT_MB%'; VICTORY_TEXTURE_ROOM_PERCENT='%ROOM_Q%'; VICTORY_CARD_ROOM_FOR_TARGETS_MB='1536'; VICTORY_CARD_WINDOWS_MB='%CARD_WIN_MB%'; VICTORY_CARD_WINDOWS_PERCENT='%CARD_WIN_PCT%'; VICTORY_CARD_BUFFERS_MB='%CARD_BUF_MB%'; VICTORY_CARD_BUFFERS_MIN_KB='512'; VICTORY_ASYNC_SUBMIT='1'; VICTORY_THIN='1'; VICTORY_JOIN_PARTS='8'; VICTORY_TEXTURE_CATCHUP='0'; VICTORY_TEXSPK_PASS_MS='32'; VICTORY_TEXTURE_STAGE_MS='32'; VICTORY_SKIP_BINK='1'; VICTORY_IGNORE_PRESSURE='0'; VICTORY_KEEP_FREED='0'; VICTORY_HOST_TEXTURE_SWEEP='1'; VICTORY_SPARE_BLOCKS='%SPARES%'; VICTORY_SPARE_SCALE='1'; VICTORY_TEXTURE_SOFT_MB='%SOFT_MB%'; VICTORY_NATIVE_MOUSE='1' }"
goto :end

:seriesx
echo.
echo Iniciando Modo 3 [v28.0 SERIES X 1080p-^>1440p + DARNER CORE] (%VRAM_TIER% ^| ROOM %ROOM_SX%%% ^| WORKERS=%WORKERS%)...
%PSH% -NoProfile -ExecutionPolicy Bypass -Command "& '%PS1%' -Exe '%GAME%' -Build release -Res 1080to1440 -Dlss balanced -NoFrameGenReady -Preload -More @{ VICTORY_DLSS_PRESET='k'; VICTORY_PIPELINE_WORKERS='%WORKERS%'; VICTORY_FAST_CORES='3'; VICTORY_HELPER_PRIORITY='2'; VICTORY_ASK_FIRST='1'; VICTORY_COMPILE_MEMORY='0'; VICTORY_INDIRECT_MERGE='1'; VICTORY_GPU_DETILE='1'; VICTORY_RAM_TRIM='soft'; VICTORY_SWEEP_OFF_THREAD='1'; VICTORY_TEX_PASS_CLAIM='1'; VICTORY_AMBIENT='1.6'; VICTORY_AMBIENT_AIR='0.05'; VICTORY_AMBIENT_SPECULAR='1'; VICTORY_AMBIENT_SHADE='0.75,0.45'; VICTORY_LEVELS_ON_DEMAND='auto'; VICTORY_ALLOCATOR_TRIM='1'; VICTORY_ALLOCATOR_TRIM_S='15'; VICTORY_CARD_CPU_FILE='0'; VICTORY_SLOT_EVICT='1'; VICTORY_SAMPLED_MARKS='1'; VICTORY_SAMPLED_EVICT='1'; VICTORY_SLOT_EVICT_PERCENT='%EVICT_SX_HI%'; VICTORY_SLOT_EVICT_LOW_PERCENT='%EVICT_SX_LO%'; VICTORY_SLOT_EVICT_MB='%EVICT_MB%'; VICTORY_TEXTURE_ROOM_PERCENT='%ROOM_SX%'; VICTORY_CARD_ROOM_FOR_TARGETS_MB='2304'; VICTORY_CARD_WINDOWS_MB='%CARD_WIN_MB%'; VICTORY_CARD_WINDOWS_PERCENT='%CARD_WIN_PCT%'; VICTORY_CARD_BUFFERS_MB='%CARD_BUF_MB%'; VICTORY_CARD_BUFFERS_MIN_KB='512'; VICTORY_ASYNC_SUBMIT='1'; VICTORY_THIN='1'; VICTORY_JOIN_PARTS='8'; VICTORY_TEXTURE_CATCHUP='0'; VICTORY_TEXSPK_PASS_MS='32'; VICTORY_TEXTURE_STAGE_MS='32'; VICTORY_SKIP_BINK='1'; VICTORY_IGNORE_PRESSURE='0'; VICTORY_KEEP_FREED='0'; VICTORY_HOST_TEXTURE_SWEEP='1'; VICTORY_SPARE_BLOCKS='%SPARES%'; VICTORY_SPARE_SCALE='1'; VICTORY_TEXTURE_SOFT_MB='%SOFT_MB%'; VICTORY_NATIVE_MOUSE='1' }"

:end
if errorlevel 1 (
    echo.
    pause
)