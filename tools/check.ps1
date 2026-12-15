# Godot integration suite. No changes to the player's save slots.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$engine = Join-Path $root '_engine\Godot_v4.7.2-stable_win64_console.exe'
$run = Join-Path $root '.run'
[void][System.IO.Directory]::CreateDirectory($run)
$oldAppData = $env:APPDATA
$oldLocal = $env:LOCALAPPDATA
Push-Location $root
try {
    $env:APPDATA = $run
    $env:LOCALAPPDATA = $run
    function Invoke-IslandCheck([string]$Name,[string[]]$Parameters) {
        $log = Join-Path $run "$Name.log"
        & $engine --path game --headless --log-file $log @Parameters
        if ($LASTEXITCODE -ne 0 -or (Select-String -LiteralPath $log -Pattern 'FAIL |SCRIPT ERROR|SHADER ERROR|^ERROR: (?!Failed to read the root certificate store)')) {
            throw "$Name failed. $log"
        }
    }
    Invoke-IslandCheck 'import' @('--import')
    Invoke-IslandCheck 'logic' @('--script','res://tests/logic.gd')
    Invoke-IslandCheck 'watch' @('--script','res://tests/watch.gd')
    Invoke-IslandCheck 'council' @('--script','res://tests/council.gd')
    Invoke-IslandCheck 'orchard' @('--script','res://tests/orchard.gd')
    Invoke-IslandCheck 'trails' @('--script','res://tests/trails.gd')
    Invoke-IslandCheck 'coast' @('--script','res://tests/coast.gd','--quit-after','180')
    Invoke-IslandCheck 'workshop' @('--script','res://tests/workshop.gd','--quit-after','180')
    Invoke-IslandCheck 'village' @('--script','res://tests/village.gd','--quit-after','80')
    Invoke-IslandCheck 'recovery' @('--script','res://tests/recovery.gd','--quit-after','900')
    Invoke-IslandCheck 'restart' @('--script','res://tests/logic.gd','--','restart')
    # The scene uses real-time UI waits. Keep fast headless runs from reaching
    # the frame watchdog before the last click and audio cleanup.
    Invoke-IslandCheck 'play' @('--max-fps','80','--quit-after','4800','--','smoke')
    foreach ($case in @('logic','play','watch','council','orchard','trails','coast','workshop','village','recovery')) {
        if (!(Select-String -LiteralPath ".run/$case.log" -Pattern 'RESULT 0')) {throw $case}
    }
    $server = Start-Process -FilePath $engine -ArgumentList "--path game --headless --log-file `"$run\host.log`" --script res://tests/visit.gd -- host" -PassThru -WindowStyle Hidden
    Start-Sleep -Milliseconds 1250
    Invoke-IslandCheck 'client' @('--script','res://tests/visit.gd','--','client')
    if (!$server.WaitForExit(20000) -or $server.ExitCode -ne 0) {throw 'ENet host'}
    if (!(Select-String -LiteralPath '.run/host.log' -Pattern 'PASS host disconnect')) {throw 'ENet host log'}
    if (!(Select-String -LiteralPath '.run/client.log' -Pattern 'PASS guest read-only after rejoin')) {throw 'ENet guest log'}
    Write-Output 'GODISH OK'
} finally {
    $env:APPDATA = $oldAppData
    $env:LOCALAPPDATA = $oldLocal
    Pop-Location
}
