# Runs the monitor + dashboard. Pass -Once to do a single test ping and exit.
param([switch]$Once)
$ErrorActionPreference = "Stop"

$jdkBin = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME "bin" }
          else { "$env:APPDATA\.minecraft\runtime\java-runtime-delta\windows-x64\bin" }

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$javaArgs = @("-Dapp.dir=$here", "-cp", "$here\out;$here\libs\*", "com.archstatus.Main")
if ($Once) { $javaArgs += "--once" }

& (Join-Path $jdkBin "java.exe") @javaArgs
