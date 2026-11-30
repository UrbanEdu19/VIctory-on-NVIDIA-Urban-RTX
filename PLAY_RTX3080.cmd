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

echo ============================================================================
echo   GTA VI - Configuracao Otimizada para RTX 3080 (10 GB VRAM / 16 GB RAM)
echo   Ryzen 7 5700X (16 Threads) ^| VIctory-NVIDIA Base Nova (v26.3)
echo ============================================================================
echo   1. [FLUIDEZ + CORES LIMPA] Base Nova + FSR 3 FG 2x + Cores Naturais
echo      - Fix travada 500ms: PIPELINE_WORKERS=2 (WORKERS=1 travava todo frame)
echo      - GPU_DETILE=1 (refreshes cairam para ~8ms) + INDIRECT_MERGE=1
echo      - AMBIENT 1.6 + AIR 0.05 + SHADE 0.75,0.45 + DLSS Balanced K + FSR 3 FG
echo   2. [MAXIMA QUALIDADE LIMPA] Base Nova + DLSS Quality K (Sem FG)
echo      - Mesmo motor novo + WORKERS=2 + GPU_DETILE=1 + DLSS Quality
echo      - ROOM 86%% + Evict 82/75%% + LEVELS_ON_DEMAND=0
echo   3. Qualidade Series X (1080p-^>1440p + DLSS Balanced K, sem Frame Gen)
echo      - Mais pesado na VRAM/RAM (86%% VRAM, pode ter quedas com 16 GB RAM)
echo   Q. Sair
echo.
choice /C 123Q /N /M "Escolha 1, 2, 3 ou Q: "
if errorlevel 4 goto :eof
if errorlevel 3 goto :seriesx
if errorlevel 2 goto :seriess_fg
if errorlevel 1 goto :seriess_quality

:seriess_quality
echo.
echo Iniciando Modo 1 [v26.3 FLUIDEZ+CORES] (WORKERS=2 + GPU_DETILE=1 + INDIRECT_MERGE=1 + FSR 3 FG 2x)...
%PSH% -NoProfile -ExecutionPolicy Bypass -Command "& '%PS1%' -Exe '%GAME%' -Build release -SeriesS -Dlss balanced -FrameGen -FgType fsr -Preload -More @{ VICTORY_DLSS_PRESET='k'; VICTORY_LEAVE_OUT='02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_WORKERS='2'; VICTORY_INDIRECT_MERGE='1'; VICTORY_GPU_DETILE='1'; VICTORY_AMBIENT='1.6'; VICTORY_AMBIENT_AIR='0.05'; VICTORY_AMBIENT_SPECULAR='1'; VICTORY_AMBIENT_SHADE='0.75,0.45'; VICTORY_LEVELS_ON_DEMAND='0'; VICTORY_ALLOCATOR_TRIM='1'; VICTORY_ALLOCATOR_TRIM_S='15'; VICTORY_SLOT_EVICT='1'; VICTORY_SLOT_EVICT_PERCENT='78'; VICTORY_SLOT_EVICT_LOW_PERCENT='71'; VICTORY_SLOT_EVICT_MB='128'; VICTORY_TEXTURE_ROOM_PERCENT='80'; VICTORY_TEXTURE_STAGE_MS='32' }"
goto :end

:seriess_fg
echo.
echo Iniciando Modo 2 [v26.3 MAXIMA QUALIDADE] (WORKERS=2 + GPU_DETILE=1 + INDIRECT_MERGE=1 + DLSS Quality K)...
%PSH% -NoProfile -ExecutionPolicy Bypass -Command "& '%PS1%' -Exe '%GAME%' -Build release -SeriesS -Dlss quality -NoFrameGenReady -Preload -More @{ VICTORY_DLSS_PRESET='k'; VICTORY_LEAVE_OUT='02384a60fda6f2d0,731a39171b568298'; VICTORY_PIPELINE_WORKERS='2'; VICTORY_INDIRECT_MERGE='1'; VICTORY_GPU_DETILE='1'; VICTORY_AMBIENT='1.6'; VICTORY_AMBIENT_AIR='0.05'; VICTORY_AMBIENT_SPECULAR='1'; VICTORY_AMBIENT_SHADE='0.75,0.45'; VICTORY_LEVELS_ON_DEMAND='0'; VICTORY_ALLOCATOR_TRIM='1'; VICTORY_ALLOCATOR_TRIM_S='15'; VICTORY_SLOT_EVICT='1'; VICTORY_SLOT_EVICT_PERCENT='82'; VICTORY_SLOT_EVICT_LOW_PERCENT='75'; VICTORY_SLOT_EVICT_MB='128'; VICTORY_TEXTURE_ROOM_PERCENT='86'; VICTORY_TEXTURE_STAGE_MS='32' }"
goto :end

:seriesx
echo.
echo Iniciando Modo 3 [Series X] (1080p-^>1440p + DLSS Balanced K, sem Frame Gen)...
%PSH% -NoProfile -ExecutionPolicy Bypass -Command "& '%PS1%' -Exe '%GAME%' -Build release -Res 1080to1440 -Dlss balanced -NoFrameGenReady -More @{ VICTORY_DLSS_PRESET='k'; VICTORY_AMBIENT='2.5'; VICTORY_AMBIENT_ONCE='1'; VICTORY_AMBIENT_FLOOR='3.0'; VICTORY_AMBIENT_AIR='0.00001'; VICTORY_AMBIENT_SPECULAR='0.6'; VICTORY_AMBIENT_SHADE='0.15,0.3'; VICTORY_INDIRECT_MERGE='1'; VICTORY_LEVELS_ON_DEMAND='1'; VICTORY_TEXTURE_ROOM_PERCENT='86'; VICTORY_TEXTURE_STAGE_MS='10'; VICTORY_WAIT_RESIDENT='0'; VICTORY_PLACED_ORDER='1'; VICTORY_THIN_THREADS='12'; VICTORY_UNDER_THREADS='8'; VICTORY_LAND_THREADS='6' }"

:end
if errorlevel 1 (
    echo.
    pause
)
