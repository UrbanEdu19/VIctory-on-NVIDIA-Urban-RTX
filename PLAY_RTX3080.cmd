@echo off
setlocal
set "PS1=%~dp0scripts\play-foxhound.ps1"
set "GAME=%~dp0game_scarlett_master.exe"
set "PSH=powershell"
where pwsh >nul 2>nul && set "PSH=pwsh"

echo ============================================================================
echo   GTA VI - Configuracao Otimizada para RTX 3080 (10 GB VRAM / 16 GB RAM)
echo   Ryzen 7 5700X (16 Threads) ^| VIctory 2026.11.28.03 (v25.15 - Base Rapida + Cores)
echo ============================================================================
echo   1. [FLUIDEZ + CORES LIMPA] Base v25.12 Rapida + FSR 3 FG 2x (24-30 FPS)
echo      - AMBIENT 1.6 + AIR 0.05 (tira nevoa cinza) + SHADE 0.75,0.45
echo      - Sem CARD_BUFFERS forcado (copyback volta de 90ms para ~12ms)
echo      - DLSS Balanced K + FSR 3 FG 2x + ROOM 87%% + Evict 82/75%% + THIN=0
echo   2. [MAXIMA QUALIDADE LIMPA] Base v25.12 + DLSS Quality K (Sem FG)
echo      - Mesmas cores limpas + DLSS Quality (zero artefato de FG)
echo      - ROOM 89%% + Evict 84/77%% + LEVELS_ON_DEMAND=0 + THIN=0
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
echo Iniciando Modo 1 [v25.15 FLUIDEZ+CORES] (Base v25.12 + AMBIENT 1.6 + AIR 0.05 + SHADE 0.75,0.45 + FSR 3 FG 2x)...
%PSH% -NoProfile -ExecutionPolicy Bypass -Command "& '%PS1%' -Exe '%GAME%' -Build release -SeriesS -Dlss balanced -FrameGen -FgType fsr -More @{ VICTORY_DLSS_PRESET='k'; VICTORY_LEAVE_OUT='02384a60fda6f2d0,731a39171b568298'; VICTORY_AMBIENT='1.6'; VICTORY_AMBIENT_AIR='0.05'; VICTORY_AMBIENT_SPECULAR='1'; VICTORY_AMBIENT_SHADE='0.75,0.45'; VICTORY_INDIRECT_MERGE='1'; VICTORY_LEVELS_ON_DEMAND='0'; VICTORY_ALLOCATOR_TRIM='1'; VICTORY_ALLOCATOR_TRIM_S='15'; VICTORY_SLOT_EVICT='1'; VICTORY_SLOT_EVICT_PERCENT='82'; VICTORY_SLOT_EVICT_LOW_PERCENT='75'; VICTORY_SLOT_EVICT_MB='128'; VICTORY_TEXTURE_ROOM_PERCENT='87'; VICTORY_TEXTURE_STAGE_MS='16'; VICTORY_SHOW_AFTER='1'; VICTORY_KEEP_SHOWN='1'; VICTORY_THIN='0'; VICTORY_ASYNC_SUBMIT='1' }"
goto :end

:seriess_fg
echo.
echo Iniciando Modo 2 [v25.15 MAXIMA QUALIDADE] (Base v25.12 + AMBIENT 1.6 + AIR 0.05 + SHADE 0.75,0.45 + DLSS Quality K)...
%PSH% -NoProfile -ExecutionPolicy Bypass -Command "& '%PS1%' -Exe '%GAME%' -Build release -SeriesS -Dlss quality -NoFrameGenReady -More @{ VICTORY_DLSS_PRESET='k'; VICTORY_LEAVE_OUT='02384a60fda6f2d0,731a39171b568298'; VICTORY_AMBIENT='1.6'; VICTORY_AMBIENT_AIR='0.05'; VICTORY_AMBIENT_SPECULAR='1'; VICTORY_AMBIENT_SHADE='0.75,0.45'; VICTORY_INDIRECT_MERGE='1'; VICTORY_LEVELS_ON_DEMAND='0'; VICTORY_ALLOCATOR_TRIM='1'; VICTORY_ALLOCATOR_TRIM_S='15'; VICTORY_SLOT_EVICT='1'; VICTORY_SLOT_EVICT_PERCENT='84'; VICTORY_SLOT_EVICT_LOW_PERCENT='77'; VICTORY_SLOT_EVICT_MB='128'; VICTORY_TEXTURE_ROOM_PERCENT='89'; VICTORY_TEXTURE_STAGE_MS='16'; VICTORY_SHOW_AFTER='1'; VICTORY_KEEP_SHOWN='1'; VICTORY_THIN='0'; VICTORY_ASYNC_SUBMIT='1' }"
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
