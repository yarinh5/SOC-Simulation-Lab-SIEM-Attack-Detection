### SOC Simulation Lab – SIEM + Attack Detection

**מטרה**: להדגים הקמה, ניטור ותגובה לאירועי סייבר בסביבת סימולציה. הלב כולל SIEM (ברירת מחדל Splunk עם קונפיגורציה אוטומטית), תחנת קורבן Linux עם SSH+Fail2ban+שרת פישינג, ומכונת תוקף להפעלת מתקפות. יש גם אפשרות אופציונלית ל-Wazuh במקום Splunk.

### מה תקבלו
- **SIEM מוכן**: Splunk בתוך Docker עם האזנה ל-Syslog ו-HEC, ושמורות (saved searches) לדיטקציות בסיסיות.
- **Victim Linux**: `sshd`, `fail2ban`, `rsyslog`, שרת פישינג פשוט, ו-Supervisord שמרים הכל.
- **Attacker**: כלי Brute Force (hydra), `curl` וכד׳.
- **סקריפטי תקיפה**: Brute Force, ניסיונות התחברות כושלים/מוצלחים, ופישינג.
- **דוח Incident Template**: תבנית Markdown ממולאת חלקית + שאילתות.

### דרישות מוקדמות
- Windows 10/11 עם Docker Desktop (WSL2 מומלץ).
- PowerShell (רץ כברירת מחדל ב-Windows).
- משאבים: ~4GB RAM פנוי, ~10GB דיסק.

### התקנה והרצה מהירה
1) פתחו PowerShell בתיקיית הפרויקט:

```powershell
cd "F:\project\SOC Simulation Lab – SIEM + Attack Detection"
.\scripts\start.ps1
```

2) המתינו 2-3 דקות ל-Splunk לעלות. פתחו את הממשק:

```powershell
.\scripts\open-ui.ps1
# כתובת: http://localhost:8000  (משתמש: admin, סיסמה: Chang3dPwd!)
```

3) הריצו סימולציות תקיפה (למשל Brute Force + פישינג):

```powershell
.\scripts\attack-bruteforce.ps1
.\scripts\attack-phishing.ps1
.\scripts\attack-unauthorized.ps1
```

4) בדיקת התראות ב-Splunk:
- Search: `index=main host=victim "Failed password"`
- Saved Searches (Alerts) כבר מוטענות באפליקציית `soc_lab` (בתפריט Settings → Searches, reports, and alerts).

5) עצירה וניקוי:

```powershell
.\scripts\stop.ps1
```

### מבנה הסביבה (ברירת מחדל Splunk)
- `splunk`: SIEM (פורטים: 8000 UI, 8089 Mgmt, 8088 HEC, 514 TCP/UDP Syslog)
- `victim`: Linux עם SSH (יציאה 2222), Fail2ban, Rsyslog (שולח לסיסלוג של Splunk), ושרת פישינג (8080)
- `attacker`: קונטיינר כלים להרצת התקפות

### תרחישי תקיפה כלולים
- **Brute Force SSH**: hydra נגד `victim:22` עם רשימת סיסמאות קטנה. יצור רצף כישלונות → טריגר Fail2ban → לוגים ב-Splunk.
- **Unauthorized Access**: נסיונות כושלים ואחד מוצלח למשתמש `labuser` (סיסמה חלשה לצורך הדגמה).
- **Phishing Simulation**: שליחת POST מזוייף ל-`http://localhost:8080/login` והפקת לוג ייעודי שנכנס ל-Splunk.

### דיטקציות (Splunk – דוגמאות)
- SSH Brute Force (שאילתת דוגמה):
  - `index=main host=victim ("Failed password for" OR "Invalid user") | rex field=_raw "from (?<src>\d+\.\d+\.\d+\.\d+)" | stats count as failed by src, user | where failed>=6`
- Fail2ban Ban:
  - `index=main host=victim "fail2ban" "Ban" | rex field=_raw "Ban (?<src>\d+\.\d+\.\d+\.\d+)" | stats count by src, jail`
- Phishing:
  - `index=main sourcetype=phish tag=phishing_login | stats count by src_ip, user`

Saved Searches מוכנות זמינות באפליקציה `soc_lab` (ראו `splunk/apps/soc_lab/local/savedsearches.conf`).

### משתמשים/סיסמאות בקורבן (Lab Only)
- `labuser` / `Lab123!`  (מומלץ לא להשתמש מחוץ לסביבת המעבדה)

### Wazuh (אופציונלי)
אם אתם מעדיפים SIEM פתוח (Wazuh), קיים סקריפט bootstrap שמוריד את ה-Compose הרשמי ומרים single-node. לאחר הרמת ה-Wazuh, ניתן לחבר את ה-`victim` (עם agent אוSyslog) לאותה רשת ולשנות יעדי לוגים לסביבת Wazuh.

להרצה (אופציונלי):
```powershell
.\scripts\setup-wazuh.ps1
```

### חקירה ודוח Incident
- מלאו את `incident-templates/incident_report.md` לפי האירועים שנוצרו, צרפו קישורים לשאילתות Splunk וצילומי מסך.
- שאילתות לדוגמה מצורפות בקובץ ובאפליקציית Splunk.

### פתרון תקלות
- אם Splunk לא עולה: בדקו `docker ps`, ולאחר מכן לוגים: `docker logs splunk`.
- אם אין לוגים: ודאו שה-`victim` רץ ושירות `rsyslog` פעיל (מנוהל ע"י Supervisord), ושפורטים 514/UDP ו-514/TCP פתוחים בקונטיינר Splunk.
- אם Brute Force לא מזוהה: ודאו שהרצתם את הסקריפט ושהשאילתת Splunk פועלת לטווח זמן אחרון (Last 15 minutes).

### רישוי
Splunk Enterprise Docker משמש לצורכי דמו/מעבדה. לשימוש מסחרי מלא נדרש רישוי מתאים. חלופה פתוחה – Wazuh (ראו סקריפט אופציונלי).


