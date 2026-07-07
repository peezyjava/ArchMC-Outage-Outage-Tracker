# Compiles the app into the out\ folder.
# Uses JAVA_HOME if set, otherwise the JDK bundled with the Minecraft launcher.
$ErrorActionPreference = "Stop"

$jdkBin = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME "bin" }
          else { "$env:APPDATA\.minecraft\runtime\java-runtime-delta\windows-x64\bin" }

if (-not (Test-Path (Join-Path $jdkBin "javac.exe"))) {
    Write-Error "No JDK found. Set JAVA_HOME to a JDK 17+ install."
}

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$sources = Get-ChildItem -Recurse (Join-Path $here "src") -Filter *.java | ForEach-Object FullName

& (Join-Path $jdkBin "javac.exe") --release 21 -cp "$here\libs\*" -d "$here\out" $sources
if ($LASTEXITCODE -eq 0) { Write-Host "Build OK -> out\" -ForegroundColor Green }
else { Write-Error "Build failed." }
