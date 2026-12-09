@echo off
rem builds the release: releases\caveman.prg, caveman.d64 and caveman.tap, beside scripts
rem
rem   make          build them all and copy them to releases
rem   make prg      ... then autostart the crunched prg in VICE
rem   make disk     ... then autostart the disk
rem   make tape     ... then autostart the tape
rem
rem The game is crunched (bin\caveman.prg): the unpacked bin\game.prg runs from $0801 to $FFFF,
rem over the i/o at $D000, so only the crunched one can be LOADed. The decruncher turns the
rem screen on as it exits (the title screen never does, and the tape loader leaves it off).
rem
rem   TAPE  bin\caveman.tap and .wav: a KERNAL file carrying a turbo loader, then the loading
rem         picture (..\assets\loader.kla, a Koala file: left out if there's none) and the
rem         game about 6 times faster (tape\turbo_loader.asm and tape\maketap.js, as in
rem         Galaga - needs node)

set dir=%~dp0
set kickass=C:\C64\Tools\KickAssembler\KickAss.jar
set vice=C:\C64\Tools\Vice
set exomizer=%USERPROFILE%\Dropbox\C64\Tools\exomizer.exe
set name=caveman
set releases=%dir%..\releases

cd /d "%dir%"

java -jar "%kickass%" game.asm -odir bin
if errorlevel 1 goto failed

"%exomizer%" sfx sys -t 64 -x1 -f"lda #$1b sta $d011" -o bin\%name%.prg bin\game.prg
if errorlevel 1 goto failed

if exist bin\%name%.d64 del bin\%name%.d64
"%vice%\c1541.exe" -format "caveman,cm" d64 bin\%name%.d64 -write bin\%name%.prg "caveman"
if errorlevel 1 goto failed

java -jar "%kickass%" tape\turbo_loader.asm -odir ..\bin\tape
if errorlevel 1 goto failed

set picture=
if exist ..\assets\loader.kla set picture=..\assets\loader.kla
if "%picture%"=="" echo No ..\assets\loader.kla, so the tape has no loading picture

node tape\maketap.js bin\tape bin\%name%.prg bin\%name%.tap bin\%name%.wav %picture%
if errorlevel 1 goto failed

if not exist "%releases%" mkdir "%releases%"
copy /y bin\%name%.prg "%releases%" >nul
if errorlevel 1 goto failed
copy /y bin\%name%.d64 "%releases%" >nul
if errorlevel 1 goto failed
copy /y bin\%name%.tap "%releases%" >nul
if errorlevel 1 goto failed

echo Built %name%.prg, %name%.d64 and %name%.tap and copied them to releases

set image=
if /i "%1"=="prg" set image=bin\%name%.prg
if /i "%1"=="disk" set image=bin\%name%.d64
if /i "%1"=="tape" set image=bin\%name%.tap
if "%image%"=="" goto :eof

taskkill /im "x64sc.exe" >nul 2>&1
start "" "%vice%\x64sc.exe" -autostart %image%
goto :eof

:failed
echo The release build failed
exit /b 1
