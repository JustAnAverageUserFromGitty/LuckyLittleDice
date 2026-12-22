param([string[]]$JobsToRun=@('table','take2','night','wreck'))
$ErrorActionPreference='Stop'
Set-Location (Join-Path $PSScriptRoot '../..')
$env:SHOTS=Join-Path $PWD '.wipe-check/core/trailer'
$exe=(Get-ChildItem $HOME/Downloads/*Godot*/*_win64.exe|Select-Object -First 1).FullName
foreach($j in $JobsToRun){
 $env:APPDATA=Join-Path $env:SHOTS ([guid]::NewGuid().ToString())
 $env:LOCALAPPDATA=$env:APPDATA
 New-Item -ItemType Directory -Force $env:APPDATA|Out-Null
 $log="$env:SHOTS/$j.log"
 $err="$env:SHOTS/$j.err"
 $proc=Start-Process -FilePath $exe -WindowStyle Hidden -ArgumentList "--path game --fixed-fps 60 --windowed --position -4800,-2400 --resolution 1920x1080 --audio-driver Dummy -s ../promo/trailer/capture.gd -- $j" -RedirectStandardOutput $log -RedirectStandardError $err -PassThru
 $sw=[Diagnostics.Stopwatch]::StartNew()
 while(!$proc.WaitForExit(300)){
  if($sw.Elapsed.TotalSeconds -gt 270 -or (Select-String -Path $err -Pattern 'SCRIPT ERROR' -Quiet)){$proc.Kill(); break}
 }
 Get-Content $log -Tail 4
 Get-Content $err -Head 6
 if($proc.ExitCode -ne 0){exit 1}
}
