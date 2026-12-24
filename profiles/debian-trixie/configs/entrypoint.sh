#!/usr/bin/env bash
set -euo pipefail

TARGET_USER="${LAB_USER:-manutencao}"
CA_FILE="/usr/local/share/ca-certificates/lab-ca.crt"

log_info() { echo "[entrypoint] $*"; }
log_warn() { echo "[entrypoint][WARN] $*" >&2; }

log_info "Iniciando em $(hostname -f 2>/dev/null || hostname)..."

# 1. Atualizar trust store se solicitado e se o certificado da CA estiver montado
case "${RUN_UPDATE_CA:-0}" in
  1|true|TRUE|yes|YES)
    if [[ -s "$CA_FILE" ]]; then
      log_info "Atualizando trust store com ${CA_FILE}..."
      update-ca-certificates
    else
      log_warn "RUN_UPDATE_CA ativo, mas ${CA_FILE} não existe ou está vazio; pulando."
    fi
    ;;
esac

# 2. Preparar ~/.ssh do usuário sem alterar o arquivo authorized_keys (pode ser :ro)
if id "$TARGET_USER" >/dev/null 2>&1; then
  home_dir="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
  ssh_dir="${home_dir}/.ssh"
  auth_keys="${ssh_dir}/authorized_keys"

  mkdir -p "$ssh_dir"
  chown "${TARGET_USER}:${TARGET_USER}" "$ssh_dir"
  chmod 700 "$ssh_dir"

  if [[ -e "$auth_keys" ]]; then
    if [[ ! -r "$auth_keys" ]]; then
      log_warn "${auth_keys} existe mas não é legível pelo daemon/usuário."
    fi
  else
    log_warn "Nenhum ${auth_keys} montado; login por chave pode falhar."
  fi
else
  log_warn "Usuário ${TARGET_USER} não encontrado no sistema."
fi

# 3. Garantir diretório de runtime e host keys do OpenSSH
mkdir -p /run/sshd /var/run/sshd
ssh-keygen -A >/dev/null 2>&1

exec /usr/sbin/sshd -D -e

