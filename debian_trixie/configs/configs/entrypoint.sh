#!/usr/bin/env bash
set -e
echo "Iniciando em $(hostname -f 2>/dev/null || hostname)..."
exec /usr/sbin/sshd -D -e
