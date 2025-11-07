# --- Config ---
$root   = 'D:\'
$outDir = 'C:\Temp'

# --- Stamp the output file ---
$hostn  = $env:COMPUTERNAME
$ts     = Get-Date -Format 'yyyyMMdd-HHmmss'
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$out    = Join-Path $outDir ("d_drive_file_sizes_{0}_{1}.csv" -f $hostn, $ts)

# --- Size converter (1024-based) ---
function Convert-Size {
    param([long]$bytes)
    if ($bytes -ge 1GB) { "{0} GB" -f ([math]::Round($bytes / 1GB, 2)) }
    elseif ($bytes -ge 1MB) { "{0} MB" -f ([math]::Round($bytes / 1MB, 2)) }
    else { "{0} KB" -f ([math]::Round([math]::Max($bytes,0) / 1KB, 2)) }
}

# --- Scan and export ---
Get-ChildItem -LiteralPath $root -Recurse -File -Force -ErrorAction SilentlyContinue |
Select-Object @{Name='Path';Expression={$_.FullName}},
              @{Name='SizeBytes';Expression={$_.Length}},
              @{Name='SizeHuman';Expression={ Convert-Size $_.Length }} |
Export-Csv -Path $out -NoTypeInformation -Encoding UTF8

Write-Host "Done. Wrote $out"
