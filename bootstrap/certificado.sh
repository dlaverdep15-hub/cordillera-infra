#!/usr/bin/env bash
# Genera un certificado autofirmado y lo guarda en Secret Manager. La llave nunca toca el repositorio.
set -euo pipefail
: "${PROJECT_ID:?define PROJECT_ID}"
DOMAIN="${DOMAIN:-pipelaverde.platfform.loc}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
umask 077
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout "$tmp/key.pem" -out "$tmp/cert.pem" \
  -subj "/CN=${DOMAIN}" -addext "subjectAltName=DNS:${DOMAIN}"
bash "$(dirname "$0")/validar-certificado.sh" "$tmp/cert.pem" "$DOMAIN"
gcloud secrets versions add cp-tls-cert --project "$PROJECT_ID" --data-file="$tmp/cert.pem"
gcloud secrets versions add cp-tls-key --project "$PROJECT_ID" --data-file="$tmp/key.pem"
