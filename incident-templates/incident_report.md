### Incident Report – SOC Simulation Lab

- Incident Title: SSH Brute Force and Phishing Attempt on victim
- Date/Time (UTC): 
- Reported by: 

### Executive Summary
Provide a brief summary of what happened, impact, and resolution status.

### Timeline (UTC)
- T0: Attacker initiated SSH brute force against victim
- T1: Multiple failed logins observed
- T2: Fail2ban banned attacking IP
- T3: Phishing credential posts received by victim web form

### Detection
- Splunk Saved Search: SSH Brute Force - Excessive Failures
  - Example query:
    - index=main host=victim ("Failed password for" OR "Invalid user") | rex field=_raw "from (?<src>\\d+\\.\\d+\\.\\d+\\.\\d+)" | rex field=_raw "Failed password for (invalid user )?(?<user>[A-Za-z0-9_\\-]+)" | stats count as failed by src user | where failed>=6
- Splunk Saved Search: Fail2ban - Ban Triggered
  - index=main host=victim "fail2ban" "Ban" | rex field=_raw "Ban (?<src>\\d+\\.\\d+\\.\\d+\\.\\d+)" | stats count by src
- Splunk Saved Search: Phishing - Credential Post
  - index=main sourcetype=phish phishing_login | rex field=_raw "src_ip=(?<src_ip>\\d+\\.\\d+\\.\\d+\\.\\d+)" | rex field=_raw "user=(?<user>[^ ]+)" | stats count by src_ip user

### Affected Assets
- victim (Linux container) – SSH, Fail2ban, Phishing server

### Impact Assessment
- Authentication attempts against SSH
- Bans applied by Fail2ban
- Phishing credentials posted to demo endpoint

### Containment, Eradication, Recovery
- Containment: Fail2ban auto-ban enforced for repeated failures
- Eradication: Reset lab credentials, rotate passwords
- Recovery: Unban as needed, restore normal service

### Root Cause and Lessons Learned
- Weak credentials and exposed services in lab used to simulate attack
- Harden SSH, enforce MFA/keys, rate-limit, monitor with SIEM

### Evidence (attach or link)
- Splunk screenshots of searches and alerts
- Raw log excerpts for auth.log, fail2ban, and phishing logs


