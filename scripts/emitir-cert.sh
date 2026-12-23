#!/usr/bin/env bash
set -euo pipefail

HOST_NAME="${1:?Uso: $0 <hostname> [dominio] [ip]}"
DOMAIN="${2:-lab.local}"
NODE_IP="${3:-}"
FQDN="${HOST_NAME}.${DOMAIN}"

CA_DIR="segredo/ca"
OUT_DIR="segredo/nodes/${HOST_NAME}"
mkdir -p "$OUT_DIR"

SAN="DNS:${FQDN},DNS:${HOST_NAME}"
if [[ -n "$NODE_IP" ]]; then
  SAN="${SAN},IP:${NODE_IP}"
fi

cat <<EXT > "${OUT_DIR}/${HOST_NAME}.ext"
subjectAltName = ${SAN}
extendedKeyUsage = serverAuth
EXT

openssl genpkey -algorithm ED25519 -out "${OUT_DIR}/${HOST_NAME}.key"
openssl req -new -key "${OUT_DIR}/${HOST_NAME}.key" \
  -subj "/CN=${FQDN}" \
  -out "${OUT_DIR}/${HOST_NAME}.csr"

openssl x509 -req \
  -in "${OUT_DIR}/${HOST_NAME}.csr" \
  -CA "${CA_DIR}/ca.crt" \
  -CAkey "${CA_DIR}/ca.key" \
  -CAcreateserial \
  -out "${OUT_DIR}/${HOST_NAME}.crt" \
  -days 365 -sha256 \
  -extfile "${OUT_DIR}/${HOST_NAME}.ext"

rm -f "${OUT_DIR}/${HOST_NAME}.csr"
echo "Gerado em ${OUT_DIR}/ para ${FQDN}"
