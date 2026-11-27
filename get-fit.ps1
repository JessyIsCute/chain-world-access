# Chain World: grab your latest fitting-room "Print fit" output from the VRChat log.
# Run on the PC you played on (PowerShell):
#   irm https://raw.githubusercontent.com/JessyIsCute/chain-world-access/main/get-fit.ps1 | iex
# It prints the JSON, copies it to the clipboard and opens access.json on GitHub so you can paste it
# into "presets" (replace the profile with the same name, or add it).

$dir = Join-Path $env:USERPROFILE 'AppData\LocalLow\VRChat\VRChat'
$logs = Get-ChildItem -Path $dir -Filter 'output_log_*.txt' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
if (-not $logs) { Write-Host "No VRChat logs found in $dir"; return }
$found = $null
foreach ($log in $logs) {
    $lines = Select-String -Path $log.FullName -Pattern '\[ChainWorld fit\] ' -SimpleMatch:$false
    if ($lines) { $found = $lines[-1].Line; $file = $log.FullName; break }
}
if (-not $found) { Write-Host "No '[ChainWorld fit]' line in the last $($logs.Count) logs. In the world: fitting panel > Print fit, then run this again."; return }
$json = $found.Substring($found.IndexOf('[ChainWorld fit] ') + 17).Trim()
Write-Host "From $file`n"
Write-Host $json
try { Set-Clipboard -Value $json; Write-Host "`nCopied to the clipboard." } catch { Write-Host "`n(Could not copy to the clipboard.)" }
Start-Process 'https://github.com/JessyIsCute/chain-world-access/edit/main/access.json'
