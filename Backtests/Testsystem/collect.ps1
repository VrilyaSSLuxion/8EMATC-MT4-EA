param([Parameter(Mandatory)][string]$Copy)
. "$PSScriptRoot\lib.ps1"
$rf = Get-ChildItem (Join-Path $Base 'jobs\running') -Filter "${Copy}__*.json" | Select-Object -First 1
if ($rf) { Complete-Orphan $Copy $rf.FullName } else { $h = Join-Path $Base "HOLD-$Copy"; if (Test-Path $h) { Remove-Item $h -Force } }
