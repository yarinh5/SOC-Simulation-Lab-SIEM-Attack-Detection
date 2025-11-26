FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    hydra \
    openssh-client \
    sshpass \
    curl \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /opt
COPY wordlists/rockyou-mini.txt /opt/wordlists.txt

ENTRYPOINT ["bash", "-lc"]
CMD ["sleep infinity"]


