# Sistema de confiança e PKI

Documenta a base de identidade e confiança entre servidores do laboratório: chaves SSH (sem senha), cadeia de certificados X.509 e separação estrita entre segredos locais e repositório.

## Arquitetura

- **Root CA local (`segredo/ca/`):** chave privada (`ca.key`) e certificado público (`ca.crt`) autoassinado (ex.: Ed25519, validade longa). Fica fora do Git via `.gitignore`.
- **Certificados por nó (`segredo/nodes/<hostname>/`):** par `<host>.key` / `<host>.crt` e extensão SAN gerados por `scripts/emitir-cert.sh`.
- **Acesso SSH:** `PermitRootLogin no`, `PasswordAuthentication no` e `PubkeyAuthentication yes` (via `profiles/debian-trixie/configs/sshd_config`).

## Geração da Root CA (a partir da raiz do repositório)

```bash
mkdir -p segredo/ca segredo/nodes
openssl genpkey -algorithm ED25519 -out segredo/ca/ca.key
openssl req -x509 -new -key segredo/ca/ca.key -sha256 -days 3650 \
  -subj "/CN=Lab Root CA" -out segredo/ca/ca.crt
```

- **O que é:** `genpkey` gera a chave privada Ed25519; `req -x509` emite o certificado raiz autoassinado.
- **O que faz:** cria `segredo/ca/ca.key` e `segredo/ca/ca.crt` (10 anos).
- **Por que usar:** centraliza a confiança TLS do laboratório sem depender de autoridades externas.

## Emissão por servidor

Use `./scripts/emitir-cert.sh <hostname> [dominio] [ip]` — chamado automaticamente pelo `scripts/gera-docker-debian.sh`. Nunca commite `*.key`, `*.crt`, `*.srl` ou `authorized_keys`.

