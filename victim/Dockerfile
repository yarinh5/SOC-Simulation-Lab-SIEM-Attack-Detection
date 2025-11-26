FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server \
    fail2ban \
    rsyslog \
    python3 \
    supervisor \
  && rm -rf /var/lib/apt/lists/* \
  && mkdir -p /var/run/sshd /var/log/supervisor

# Create lab user with weak password for demo
RUN useradd -m -s /bin/bash labuser \
  && echo 'labuser:Lab123!' | chpasswd \
  && mkdir -p /home/labuser/.ssh \
  && chown -R labuser:labuser /home/labuser/.ssh

# SSHD config: enable password auth
RUN sed -ri 's/^#?PasswordAuthentication .*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
  && sed -ri 's/^#?PermitRootLogin .*/PermitRootLogin no/' /etc/ssh/sshd_config \
  && sed -ri 's/^#?UsePAM .*/UsePAM yes/' /etc/ssh/sshd_config

# Fail2ban config (low thresholds to trigger quickly)
COPY fail2ban/jail.local /etc/fail2ban/jail.d/ssh.lab.local

# RSyslog: forward all + ingest phishing log via imfile
COPY rsyslog.d/50-forward.conf /etc/rsyslog.d/50-forward.conf

# Phishing server
COPY phishing_server.py /opt/phishing_server.py

# Supervisord
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

EXPOSE 22 8080

CMD ["/usr/bin/supervisord", "-n"]


