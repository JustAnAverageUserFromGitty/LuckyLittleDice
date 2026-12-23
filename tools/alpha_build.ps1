param([string]$Godot, [string]$Template, [string]$Stage)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$work=Join-Path $root '.wipe-check/dice-alpha'
$out=Join-Path $root 'builds/DiceAlpha'
$game=Join-Path $root 'game'
# -Stage <folder of an earlier build>: only what changed since is copied. A new snapshot takes 2.2 GB and stays there.
if($Stage){$stage=(Resolve-Path -LiteralPath $Stage).Path}else{$stage=Join-Path $work ([guid]::NewGuid().ToString())}
$src=Join-Path $stage 'source'
$env:APPDATA=Join-Path $stage 'profile'
$env:LOCALAPPDATA=$env:APPDATA
$exe=Join-Path $out 'LuckyLittleDice.exe'
New-Item -ItemType Directory -Force $src,$env:APPDATA,$out | Out-Null
$stage|Set-Content (Join-Path $work 'stage.path')
# Works in Windows PowerShell 5.1 and in PowerShell 7: files are read and written as UTF-8 without a mark.
# Export a snapshot so editor-generated metadata and imports never alter the shared source.
robocopy $game $src /E /XD tests bin editor shader_cache /XF '*.tmp' /NFL /NDL /NJH /NJS /R:1 /W:1 | Out-Null
if($LASTEXITCODE -ge 8){throw "Snapshot failed $LASTEXITCODE"}
if($Stage){$gone=@(Get-ChildItem $src -File -Recurse|Where-Object {$_.FullName -notmatch '\\\.godot\\' -and !(Test-Path -LiteralPath ($game+$_.FullName.Substring($src.Length)))}); if($gone.Count){throw "The old snapshot still has $($gone.Count) files the game no longer has, first $($gone[0].FullName). Build without -Stage."}}
# The release preset gets its own user directory. Never migrate live player slots implicitly.
$project=Join-Path $src 'project.godot'
[IO.File]::WriteAllText($project,[IO.File]::ReadAllText($project).Replace('[application]',"[application]`nconfig/use_custom_user_dir=true`nconfig/custom_user_dir_name=`"LuckyLittleDice-InternalAlpha`""))
$preset=Join-Path $src 'export_presets.cfg'
$path=(Resolve-Path -LiteralPath $Template).Path.Replace('\','/')
[IO.File]::WriteAllText($preset,[IO.File]::ReadAllText($preset).Replace('custom_template/release=""','custom_template/release="'+$path+'"'))
# Not --headless: without a renderer Godot leaves the prepared shaders out, and says nothing. A Godot window is open for a minute.
$p=Start-Process -FilePath $Godot -ArgumentList @('--audio-driver','Dummy','--path',('"{0}"' -f $src),'--export-release','"Windows Internal Alpha"',('"{0}"' -f $exe)) -WindowStyle Hidden -RedirectStandardOutput "$stage/build.log" -RedirectStandardError "$stage/build.err" -PassThru
$null=$p.Handle   # 5.1 forgets the exit code without this
if(-not $p.WaitForExit(360000)){$p.Kill();throw 'Export timeout'}
if($p.ExitCode -ne 0 -or !(Test-Path $exe) -or !(Test-Path "$out/LuckyLittleDice.pck")){throw "Export failed. Inspect $stage/build.err"}
robocopy "$game/bin" "$out/bin" /E /XF '*.cs' '.gdignore' /NFL /NDL /NJH /NJS /R:1 /W:1 | Out-Null
if($LASTEXITCODE -ge 8){throw 'Optional local voice helpers failed to copy'}
Get-ChildItem $src -File -Recurse -Include '*license*.txt','OFL*.txt','CREDITS.*'|ForEach-Object {
  $dest=Join-Path "$out/notices" ($_.FullName.Substring((Get-Item $src).FullName.Length+1))
  New-Item -ItemType Directory -Force (Split-Path $dest)|Out-Null
  Copy-Item -LiteralPath $_.FullName -Destination $dest
}
Copy-Item -LiteralPath "$root/docs/audio-sources.md","$root/docs/fear-resources.md","$root/docs/night-assets.md" -Destination "$out/notices"
Copy-Item -LiteralPath "$root/docs/collaboration/asset-review.csv" -Destination "$out/notices/AssetInventory.csv"   # every sound and picture with its source, tools/asset_register.py
$env:APPDATA=Join-Path $root ('.wipe-check/core/'+[guid]::NewGuid())
$env:LOCALAPPDATA=$env:APPDATA
New-Item -ItemType Directory -Force $env:APPDATA |Out-Null
$notice=Start-Process -FilePath $Godot -ArgumentList @('--headless','--path',('"{0}"' -f $game),'-s','res://tests/alpha_probe.gd','--','notices') -WindowStyle Hidden -PassThru -RedirectStandardOutput "$stage/notice.log" -RedirectStandardError "$stage/notice.err"
$null=$notice.Handle
if(-not $notice.WaitForExit(30000)){$notice.Kill();throw 'Notice extraction timeout'}
if($notice.ExitCode -ne 0 -or !(Select-String "$stage/notice.log" -Pattern 'PASS notices' -Quiet)){throw "Engine notices failed $stage/notice.err"}
Get-ChildItem $out|Select-Object Name,Length
Get-Content "$stage/build.err" -First 6
