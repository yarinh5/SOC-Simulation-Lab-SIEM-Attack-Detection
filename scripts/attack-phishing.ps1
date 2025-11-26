Write-Host "Simulating phishing credential posts to victim:8080 ..." -ForegroundColor Yellow

$script = @'
set -e
for i in $(seq 1 5); do
  curl -s -o /dev/null -w "%{http_code}\n" -X POST \
    -d "username=alice$i&password=Winter2024!" http://victim:8080/login || true
  sleep 1
done
'@

docker exec attacker bash -lc $script

Write-Host "Phishing simulation complete." -ForegroundColor Green


