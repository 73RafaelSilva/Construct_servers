# Comandos Docker e automação

Todos os comandos assumem execução a partir da raiz do repositório (`construct_servers/`).

## Pré-requisito: Docker sem `sudo`

```bash
sudo usermod -aG docker "$USER"
newgrp docker
```

## 1. Baixar a imagem base Debian Trixie

```bash
docker pull debian:trixie-slim
```

## 2. Subir container interativo de teste

```bash
docker run --rm -it --name lab-debian debian:trixie-slim bash
```

## 3. Inspeção rápida

```bash
docker images
docker ps -a
```

## 4. Emulação multi-arquitetura (`arm64` / QEMU)

```bash
docker run --rm -it --platform linux/arm64 debian:trixie-slim uname -m
```

- **Fedora:** `sudo dnf install qemu-user-static-aarch64 && sudo systemctl restart systemd-binfmt`
- **Arch:** `sudo pacman -Syu --needed qemu-user-static qemu-user-static-binfmt && sudo systemctl restart systemd-binfmt`

## 5. Provisionamento automatizado com rollback

```bash
./scripts/gera-docker-debian.sh srv01
```

- **O que é:** orquestrador que valida pré-requisitos, garante a imagem base, emite o certificado do nó e sobe o container com rollback LIFO em caso de erro.
- **Variáveis úteis:** `LAB_DOMAIN`, `LAB_IMAGE`, `LAB_DOCKERFILE` (padrão `profiles/debian-trixie/Dockerfile`), `LAB_BASE_SSH_PORT`, `LAB_SSH_PUBKEY`.

