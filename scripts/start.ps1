$ErrorActionPreference = "Stop"

Write-Host "Starting SOC Simulation Lab (Splunk, victim, attacker)..." -ForegroundColor Cyan

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
  Write-Error "Docker is not installed or not in PATH."
  exit 1
}

docker compose pull
docker compose build --no-cache victim attacker
docker compose up -d

Write-Host "Waiting for Splunk UI to become available at http://localhost:8000 ..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

try {
  for ($i=0; $i -lt 20; $i++) {
    try {
      $resp = Invoke-WebRequest -Uri "http://localhost:8000" -UseBasicParsing -TimeoutSec 5
      if ($resp.StatusCode -ge 200 -and $resp.StatusCode -lt 500) {
        Write-Host "Splunk UI is responding." -ForegroundColor Green
        break
      }
    } catch { Start-Sleep -Seconds 5 }
  }
} catch {}

Write-Host "Done. Use .\scripts\open-ui.ps1 to open the UI." -ForegroundColor Green


