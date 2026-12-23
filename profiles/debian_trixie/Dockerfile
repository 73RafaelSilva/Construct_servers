FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=America/Sao_Paulo

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        openssh-server \
        nftables \
        procps \
        iproute2 \
        tzdata \
    && mkdir -p /var/run/sshd /run/sshd \
    && useradd -m -s /bin/bash -G sudo manutencao \
    && rm -rf /var/lib/apt/lists/*

COPY configs/sshd_config /etc/ssh/sshd_config
COPY configs/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 22
USER root
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

