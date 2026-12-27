#!/usr/bin/env bash
# Genera un certificado autofirmado y lo guarda en Secret Manager. La llave nunca toca el repositorio.
# Si ya existe uno, solo lo valida; ROTAR=1 publica uno nuevo.
set -euo pipefail
: "${PROJECT_ID:?define PROJECT_ID}"
DOMAIN="${DOMAIN:-pipelaverde.platfform.loc}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
umask 077
existing="$(gcloud secrets versions list cp-tls-key --project "$PROJECT_ID" --filter=state:ENABLED --format='value(name)')"
if [[ -n "$existing" && "${ROTAR:-0}" != "1" ]]; then
  gcloud secrets versions access latest --project "$PROJECT_ID" --secret cp-tls-cert > "$tmp/cert.pem"
  exec bash "$(dirname "$0")/validar-certificado.sh" "$tmp/cert.pem" "$DOMAIN"
fi
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout "$tmp/key.pem" -out "$tmp/cert.pem" \
  -subj "/CN=${DOMAIN}" -addext "subjectAltName=DNS:${DOMAIN}"
bash "$(dirname "$0")/validar-certificado.sh" "$tmp/cert.pem" "$DOMAIN"
gcloud secrets versions add cp-tls-cert --project "$PROJECT_ID" --data-file="$tmp/cert.pem"
gcloud secrets versions add cp-tls-key --project "$PROJECT_ID" --data-file="$tmp/key.pem"
