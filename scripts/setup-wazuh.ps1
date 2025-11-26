$ErrorActionPreference = "Stop"

Write-Host "Bootstrapping Wazuh single-node (official repo)..." -ForegroundColor Cyan

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Write-Error "git is required to clone wazuh-docker repository."
  exit 1
}

if (-not (Test-Path ".wazuh")) {
  git clone https://github.com/wazuh/wazuh-docker .wazuh
}

Push-Location .wazuh/single-node
try {
  docker compose -f docker-compose.yml up -d
  Write-Host "Wazuh single-node is starting. See .wazuh/single-node/README.md for access details." -ForegroundColor Green
} finally {
  Pop-Location
}


