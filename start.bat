@echo off
setlocal
set "HERE=%~dp0"

rem already running? just open the dashboard
netstat -ano | findstr /C:":8080 " | findstr LISTENING >nul 2>&1
if not errorlevel 1 goto open

rem find java: JAVA_HOME first, then the minecraft launcher's bundled jdk
set "JAVA=%JAVA_HOME%\bin\java.exe"
if exist "%JAVA%" goto havejava
set "JAVA=%APPDATA%\.minecraft\runtime\java-runtime-delta\windows-x64\bin\java.exe"
if exist "%JAVA%" goto havejava
echo couldn't find java - install a JDK 17+ or set JAVA_HOME
pause
exit /b 1

:havejava
rem compile on first run
if exist "%HERE%out\com\archstatus\Main.class" goto run
echo compiling...
set "JAVAC=%JAVA:java.exe=javac.exe%"
set FILES=
for %%f in ("%HERE%src\com\archstatus\*.java") do call set FILES=%%FILES%% "%%f"
"%JAVAC%" --release 21 -cp "%HERE%libs\*" -d "%HERE%out" %FILES%
if errorlevel 1 (
    echo compile failed
    pause
    exit /b 1
)

:run
start "archmc status monitor" /min "%JAVA%" -Dapp.dir="%HERE%." -cp "%HERE%out;%HERE%libs\*" com.archstatus.Main
ping -n 3 127.0.0.1 >nul

:open
start "" http://localhost:8080
exit /b 0
