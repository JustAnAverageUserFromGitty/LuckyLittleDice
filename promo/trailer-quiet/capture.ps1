param([string[]]$Jobs=@('wave','tear'))
$ErrorActionPreference='Stop'
Set-Location (Join-Path $PSScriptRoot '../..')
$env:TAKES=Join-Path $PWD 'promo/trailer-quiet/takes'
$exe=(Get-ChildItem $HOME/Downloads/*Godot*/*_win64.exe|Select-Object -First 1).FullName
$run=foreach($j in $Jobs){
 $env:APPDATA=Join-Path ([IO.Path]::GetTempPath()) "trailer-profile/$([guid]::NewGuid())"
 $env:LOCALAPPDATA=$env:APPDATA
 New-Item -ItemType Directory -Force $env:APPDATA|Out-Null
 $log="$env:APPDATA/$j"
 $p=Start-Process -FilePath $exe -WindowStyle Hidden -ArgumentList "--path game --fixed-fps 60 --windowed --position -4800,-2400 --resolution 1920x1080 --audio-driver Dummy -s ../promo/trailer-quiet/capture.gd -- $j" -RedirectStandardOutput "$log.log" -RedirectStandardError "$log.err" -PassThru
 [pscustomobject]@{p=$p;log=$log}
}
foreach($r in $run){
 if(!$r.p.WaitForExit(100000)){$r.p.Kill(); "TIMEOUT"}
 Get-Content "$($r.log).log" -Tail 16
 Get-Content "$($r.log).err" -Head 8
}
