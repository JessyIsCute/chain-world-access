# Chain World: push your fitting-room slots from the VRChat log to access.json (git).
# Run on the PC you played on (PowerShell), after pressing "Sync with git" in the world:
#   irm https://raw.githubusercontent.com/JessyIsCute/chain-world-access/main/get-fit.ps1 | iex
#
# It reads the newest VRChat log that has "[ChainWorld fit]" lines (one per slot, the latest line per
# slot wins), merges them into presets.<your name> with their slot numbers, shows the diff and asks
# before it commits and pushes (with your own git login). Without git it copies the JSON to the
# clipboard and opens access.json on GitHub instead.

$repoUrl = 'https://github.com/JessyIsCute/chain-world-access.git'
$dir = Join-Path $env:USERPROFILE 'AppData\LocalLow\VRChat\VRChat'
$logs = Get-ChildItem -Path $dir -Filter 'output_log_*.txt' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
if (-not $logs) { Write-Host "No VRChat logs found in $dir"; return }

$lines = $null; $file = $null
foreach ($log in $logs) {
    $hit = Select-String -Path $log.FullName -Pattern '\[ChainWorld fit\] '
    if ($hit) { $lines = $hit; $file = $log.FullName; break }
}
if (-not $lines) { Write-Host "No '[ChainWorld fit]' lines in the last $($logs.Count) logs. In the world: fitting panel > Sync with git, then run this again."; return }

# latest line per slot (lines without a slot: per profile name)
$fits = [ordered]@{}
foreach ($l in $lines) {
    $payload = $l.Line.Substring($l.Line.IndexOf('[ChainWorld fit] ') + 17).Trim()
    try { $o = ('{' + $payload + '}') | ConvertFrom-Json } catch { continue }
    foreach ($p in $o.PSObject.Properties) {
        $player = $p.Name
        foreach ($q in $p.Value.PSObject.Properties) {
            $slot = $q.Value.slot
            $key = if ($slot) { "slot $slot" } else { "profile $($q.Name)" }
            $fits[$key] = [pscustomobject]@{ Player = $player; Profile = $q.Name; Slot = $slot; Data = $q.Value }
        }
    }
}
Write-Host "From $file"
foreach ($f in $fits.Values) { Write-Host ("  {0}: slot {1}  ""{2}""" -f $f.Player, $(if ($f.Slot) { $f.Slot } else { '-' }), $f.Profile) }

$git = Get-Command git -ErrorAction SilentlyContinue
if (-not $git) {
    $json = ($fits.Values | ForEach-Object { '"' + $_.Profile + '": ' + ($_.Data | ConvertTo-Json -Depth 10 -Compress) }) -join ",`n"
    try { Set-Clipboard -Value $json; Write-Host "`ngit is not installed: the profiles are on the clipboard, paste them under presets > your name." } catch { Write-Host $json }
    Start-Process 'https://github.com/JessyIsCute/chain-world-access/edit/main/access.json'
    return
}

$work = Join-Path $env:TEMP 'chain-world-access'
if (Test-Path (Join-Path $work '.git')) { git -C $work pull -q } else { git clone -q $repoUrl $work }
if ($LASTEXITCODE -ne 0) { Write-Host "git clone / pull failed."; return }
$path = Join-Path $work 'access.json'
$acc = Get-Content -Raw -Encoding UTF8 $path | ConvertFrom-Json
if (-not $acc.presets) { $acc | Add-Member -NotePropertyName presets -NotePropertyValue ([pscustomobject]@{}) -Force }

foreach ($f in $fits.Values) {
    $mine = $acc.presets.PSObject.Properties[$f.Player]
    if (-not $mine) { $acc.presets | Add-Member -NotePropertyName $f.Player -NotePropertyValue ([pscustomobject]@{}) -Force; $mine = $acc.presets.PSObject.Properties[$f.Player] }
    $profiles = $mine.Value
    if ($f.Slot) {
        # one profile per slot: a renamed slot replaces the old name
        foreach ($old in @($profiles.PSObject.Properties)) {
            if ($old.Name -ne $f.Profile -and $old.Value.slot -eq $f.Slot) { $profiles.PSObject.Properties.Remove($old.Name) }
        }
    }
    $profiles | Add-Member -NotePropertyName $f.Profile -NotePropertyValue $f.Data -Force
}
[IO.File]::WriteAllText($path, ($acc | ConvertTo-Json -Depth 12) + "`n", (New-Object Text.UTF8Encoding $false))

git -C $work --no-pager diff --stat
if (-not (git -C $work status --porcelain)) { Write-Host "`naccess.json already has these profiles: nothing to push."; return }
git -C $work --no-pager diff --color=always | Select-Object -First 80
$answer = Read-Host "`nCommit and push these profiles? (y/n)"
if ($answer -ne 'y') { Write-Host "Not pushed. The merged file is in $path"; return }
git -C $work commit -q -am "Fitting profiles from the VRChat log"
git -C $work push -q
if ($LASTEXITCODE -eq 0) { Write-Host "Pushed. In the world press Sync with git (the list also reloads every 5 minutes)." } else { Write-Host "Push failed (are you logged in to git for this repo?)." }
