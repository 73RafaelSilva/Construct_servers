#!/usr/bin/env bash
set -u

# ==============================================================================
# gera-docker-debian.sh
# Provisiona 1 ou N containers Debian Trixie a partir da raiz do repositório:
#   1. Valida pré-requisitos e CA local
#   2. Gera chave + certificado assinado pela CA (via scripts/emitir-cert.sh)
#   3. Garante a imagem base (build opcional se não existir)
#   4. Sobe o container com porta SSH incremental, hostname/FQDN e mounts
# Em caso de falha, executa rollback explícito (LIFO) revertendo cada etapa.
# ==============================================================================

DOMAIN="${LAB_DOMAIN:-lab.local}"
IMAGE_TAG="${LAB_IMAGE:-srv-base:trixie}"
DOCKERFILE_PATH="${LAB_DOCKERFILE:-profiles/debian-trixie/Dockerfile}"
BASE_SSH_PORT="${LAB_BASE_SSH_PORT:-2222}"
SSH_PUBKEY="${LAB_SSH_PUBKEY:-$HOME/.ssh/id_ed25519.pub}"
CA_DIR="./segredo/ca"
NODES_DIR="./segredo/nodes"

# Pilha de ações de rollback (formato: "TIPO|ALVO")
ROLLBACK_STACK=()
CURRENT_HOST=""
EXIT_CODE=0

log_info()  { echo -e "\033[1;34m[INFO]\033[0m  $*"; }
log_ok()    { echo -e "\033[1;32m[OK]\033[0m    $*"; }
log_warn()  { echo -e "\033[1;33m[WARN]\033[0m  $*"; }
log_err()   { echo -e "\033[1;31m[ERRO]\033[0m  $*"; }

push_rollback() {
  ROLLBACK_STACK+=("$1|$2")
}

rollback_all() {
  local count=${#ROLLBACK_STACK[@]}
  if (( count == 0 )); then
    log_warn "Nenhuma alteração para reverter."
    return
  fi

  log_warn "Iniciando rollback de ${count} etapa(s) (ordem reversa)..."
  for (( i=count-1; i>=0; i-- )); do
    local entry="${ROLLBACK_STACK[$i]}"
    local action="${entry%%|*}"
    local target="${entry#*|}"

    case "$action" in
      CONTAINER)
        log_warn "Revertendo container '${target}' (parando e removendo)..."
        docker rm -f "$target" >/dev/null 2>&1 \
          && log_ok "Revertido: container '${target}' removido." \
          || log_err "Falha ao reverter container '${target}'."
        ;;
      NODE_CERTS)
        log_warn "Revertendo certificados/diretório do nó '${target}'..."
        rm -rf "$target" \
          && log_ok "Revertido: diretório '${target}' removido." \
          || log_err "Falha ao reverter diretório '${target}'."
        ;;
      IMAGE)
        log_warn "Revertendo imagem '${target}' criada nesta execução..."
        docker rmi "$target" >/dev/null 2>&1 \
          && log_ok "Revertido: imagem '${target}' removida." \
          || log_err "Falha ao reverter imagem '${target}'."
        ;;
      *)
        log_warn "Ação de rollback desconhecida ignorada: ${entry}"
        ;;
    esac
  done
}

on_error() {
  local line="$1"
  local cmd="$2"
  EXIT_CODE=1
  log_err "Falha na linha ${line} (host=${CURRENT_HOST:-N/A}): ${cmd}"
  rollback_all
}

trap 'on_error "${LINENO}" "${BASH_COMMAND}"' ERR

usage() {
  cat <<EOF
Uso: $0 <hostname1> [hostname2 ... hostnameN]

Variáveis opcionais de ambiente:
  LAB_DOMAIN          Domínio do lab (padrão: lab.local)
  LAB_IMAGE           Tag da imagem base (padrão: srv-base:trixie)
  LAB_DOCKERFILE      Caminho do Dockerfile (padrão: profiles/debian-trixie/Dockerfile)
  LAB_BASE_SSH_PORT   Porta SSH inicial no host (padrão: 2222)
  LAB_SSH_PUBKEY      Chave pública SSH (padrão: \$HOME/.ssh/id_ed25519.pub)
EOF
}

if (( $# < 1 )); then
  usage
  exit 1
fi

# --- Etapa 0: Pré-requisitos ---
log_info "Validando pré-requisitos na raiz do repositório..."
for bin in docker openssl; do
  command -v "$bin" >/dev/null 2>&1 || { log_err "Binário obrigatório ausente: $bin"; exit 1; }
done
[[ -f "${CA_DIR}/ca.crt" && -f "${CA_DIR}/ca.key" ]] || {
  log_err "CA ausente em ${CA_DIR}/ (esperado ca.crt e ca.key)."
  exit 1
}
[[ -f "$SSH_PUBKEY" ]] || {
  log_err "Chave pública SSH não encontrada em: $SSH_PUBKEY"
  exit 1
}
[[ -x "./scripts/emitir-cert.sh" ]] || {
  log_err "Script ./scripts/emitir-cert.sh não encontrado ou sem permissão de execução."
  exit 1
}
log_ok "Pré-requisitos validados."

# --- Etapa 1: Garantir imagem base ---
if ! docker image inspect "$IMAGE_TAG" >/dev/null 2>&1; then
  log_info "Imagem '${IMAGE_TAG}' não encontrada. Executando docker build..."
  docker build -f "$DOCKERFILE_PATH" -t "$IMAGE_TAG" .
  push_rollback "IMAGE" "$IMAGE_TAG"
  log_ok "Imagem '${IMAGE_TAG}' construída."
else
  log_ok "Imagem '${IMAGE_TAG}' já existe localmente."
fi

# --- Etapa 2: Processar cada host ---
idx=0
for host in "$@"; do
  CURRENT_HOST="$host"
  fqdn="${host}.${DOMAIN}"
  node_dir="${NODES_DIR}/${host}"
  ssh_port=$((BASE_SSH_PORT + idx))

  log_info "=== [${host}] Preparando nó (${fqdn}, porta SSH ${ssh_port}) ==="

  # 2a. Evitar colisão de container existente
  if docker container inspect "$host" >/dev/null 2>&1; then
    log_err "Container '${host}' já existe. Remova antes ou escolha outro hostname."
    exit 1
  fi

  # 2b. Gerar e assinar certificado do nó
  if [[ -d "$node_dir" ]]; then
    log_warn "Diretório '${node_dir}' já existia; mantendo para não sobrescrever sem aviso (ou remova antes)."
  else
    log_info "[${host}] Gerando chave e assinando certificado com CA..."
    ./scripts/emitir-cert.sh "$host" "$DOMAIN"
    push_rollback "NODE_CERTS" "$node_dir"
    log_ok "[${host}] Certificado gerado em ${node_dir}."
  fi

  # 2c. Subir container com mounts de CA, TLS do nó e chave pública SSH
  log_info "[${host}] Subindo container Docker '${host}'..."
  docker run -d \
    --name "$host" \
    --hostname "$host" \
    --add-host "${fqdn}:127.0.0.1" \
    -p "${ssh_port}:22" \
    -v "$(pwd)/segredo/ca/ca.crt:/usr/local/share/ca-certificates/lab-ca.crt:ro" \
    -v "$(pwd)/segredo/nodes/${host}:/etc/lab-tls:ro" \
    -v "${SSH_PUBKEY}:/home/manutencao/.ssh/authorized_keys:ro" \
    -e "FQDN=${fqdn}" \
    -e "RUN_UPDATE_CA=1" \
    "$IMAGE_TAG" >/dev/null

  push_rollback "CONTAINER" "$host"
  log_ok "[${host}] Container ativo (SSH -> localhost:${ssh_port})."

  idx=$((idx + 1))
done

CURRENT_HOST=""
log_ok "Concluído: $# host(s) provisionado(s) com sucesso."
exit "$EXIT_CODE"

