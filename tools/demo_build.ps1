# The playable demo: powershell -File tools/demo_build.ps1 -Godot <Godot 4.8 console exe> -Template <Godot 4.8 Windows release exe> [-Out <folder>] [-Work <folder>]
# Like alpha_build.ps1: it exports a snapshot, so the project itself is never touched. The demo keeps its saves in its own folder, away from the full game's.
param([string]$Godot, [string]$Template, [string]$Out, [string]$Work, [string]$Stage)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$game=Join-Path $root 'game'
if(-not $Out){$Out=Join-Path $root 'builds/Demo'}
if(-not $Work){$Work=Join-Path $root '.wipe-check/demo'}
# -Stage <folder of an earlier build>: only what changed since is copied. A new snapshot takes 2.2 GB and stays there.
if($Stage){$stage=(Resolve-Path -LiteralPath $Stage).Path}else{$stage=Join-Path $Work ([guid]::NewGuid().ToString())}
$src=Join-Path $stage 'source'
$env:APPDATA=Join-Path $stage 'profile'
$env:LOCALAPPDATA=$env:APPDATA
$exe=Join-Path $Out 'LuckyLittleDiceDemo.exe'
New-Item -ItemType Directory -Force $src,$env:APPDATA,$Out | Out-Null
robocopy $game $src /E /XD tests bin editor shader_cache /XF '*.tmp' /NFL /NDL /NJH /NJS /R:1 /W:1 | Out-Null
if($LASTEXITCODE -ge 8){throw "Snapshot failed $LASTEXITCODE"}
if($Stage){$gone=@(Get-ChildItem $src -File -Recurse|Where-Object {$_.FullName -notmatch '\\\.godot\\' -and !(Test-Path -LiteralPath ($game+$_.FullName.Substring($src.Length)))}); if($gone.Count){throw "The old snapshot still has $($gone.Count) files the game no longer has, first $($gone[0].FullName). Build without -Stage."}}
$project=Join-Path $src 'project.godot'
[IO.File]::WriteAllText($project,[IO.File]::ReadAllText($project).Replace('[application]',"[application]`nconfig/use_custom_user_dir=true`nconfig/custom_user_dir_name=`"LuckyLittleDice-Demo`""))
$preset=Join-Path $src 'export_presets.cfg'
$path=(Resolve-Path -LiteralPath $Template).Path.Replace('\','/')
[IO.File]::WriteAllText($preset,[IO.File]::ReadAllText($preset).Replace('custom_template/release=""','custom_template/release="'+$path+'"'))
# Not --headless: without a renderer Godot leaves the prepared shaders out, and says nothing. A Godot window is open for a minute.
$p=Start-Process -FilePath $Godot -ArgumentList @('--audio-driver','Dummy','--path',('"{0}"' -f $src),'--export-release','"Windows Demo"',('"{0}"' -f $exe)) -WindowStyle Hidden -RedirectStandardOutput "$stage/build.log" -RedirectStandardError "$stage/build.err" -PassThru
$null=$p.Handle
$p.PriorityClass='BelowNormal'
if(-not $p.WaitForExit(500000)){$p.Kill();throw 'Export timeout'}
if($p.ExitCode -ne 0 -or !(Test-Path $exe) -or !(Test-Path "$Out/LuckyLittleDiceDemo.pck")){throw "Export failed. Inspect $stage/build.err"}
Get-ChildItem $src -File -Recurse -Include '*license*.txt','OFL*.txt','CREDITS.*'|ForEach-Object {
  $dest=Join-Path "$Out/notices" ($_.FullName.Substring((Get-Item $src).FullName.Length+1))
  New-Item -ItemType Directory -Force (Split-Path $dest)|Out-Null
  Copy-Item -LiteralPath $_.FullName -Destination $dest
}
Copy-Item -LiteralPath "$root/docs/audio-sources.md","$root/docs/fear-resources.md","$root/docs/night-assets.md" -Destination "$Out/notices"
$env:APPDATA=Join-Path $stage '.wipe-check/core/notices'    # alpha_probe.gd only runs in a throwaway profile
$env:LOCALAPPDATA=$env:APPDATA
New-Item -ItemType Directory -Force $env:APPDATA | Out-Null
$env:NOTICES_TO=(Resolve-Path "$Out/notices").Path
$notice=Start-Process -FilePath $Godot -ArgumentList @('--headless','--path',('"{0}"' -f $game),'-s','res://tests/alpha_probe.gd','--','notices') -WindowStyle Hidden -PassThru -RedirectStandardOutput "$stage/notice.log" -RedirectStandardError "$stage/notice.err"
$null=$notice.Handle
if(-not $notice.WaitForExit(30000)){$notice.Kill();throw 'Notice extraction timeout'}
if(!(Test-Path "$Out/notices/Godot.txt")){throw "Engine notices failed $stage/notice.err"}
Get-ChildItem $Out -File|Select-Object Name,Length
Get-Content "$stage/build.err" -First 8
