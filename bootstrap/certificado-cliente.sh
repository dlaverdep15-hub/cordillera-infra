#!/usr/bin/env bash
# CA de pruebas y certificado de cliente para TLS mutuo. La llave de la CA se descarta.
# Si ya existen, solo valida; ROTAR=1 emite CA y cliente nuevos.
set -euo pipefail
: "${PROJECT_ID:?define PROJECT_ID}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
umask 077
latest() { gcloud secrets versions access latest --project "$PROJECT_ID" --secret "$1"; }
check() {
  openssl verify -purpose sslclient -CAfile "$tmp/ca.pem" "$tmp/client.pem"
  openssl x509 -in "$tmp/client.pem" -noout -checkend $((30 * 24 * 3600)) >/dev/null ||
    { echo "El certificado de cliente vence en menos de 30 días; usa ROTAR=1" >&2; exit 1; }
}
existing="$(gcloud secrets versions list cp-client-key --project "$PROJECT_ID" --filter=state:ENABLED --format='value(name)')"
if [[ -n "$existing" && "${ROTAR:-0}" != "1" ]]; then
  latest cp-client-ca-cert > "$tmp/ca.pem"
  latest cp-client-cert > "$tmp/client.pem"
  check
  exit 0
fi
openssl req -x509 -newkey rsa:3072 -nodes -days 730 -keyout "$tmp/ca.key" -out "$tmp/ca.pem" \
  -subj "/CN=Cordillera Pruebas CA" \
  -addext "basicConstraints=critical,CA:TRUE" -addext "keyUsage=critical,keyCertSign,cRLSign"
openssl req -newkey rsa:2048 -nodes -keyout "$tmp/client.key" -out "$tmp/client.csr" -subj "/CN=comercio-demo"
printf 'basicConstraints=CA:FALSE\nkeyUsage=critical,digitalSignature,keyEncipherment\nextendedKeyUsage=clientAuth\nsubjectKeyIdentifier=hash\nauthorityKeyIdentifier=keyid,issuer\n' > "$tmp/ext"
openssl x509 -req -in "$tmp/client.csr" -CA "$tmp/ca.pem" -CAkey "$tmp/ca.key" -set_serial "0x$(openssl rand -hex 16)" \
  -days 365 -extfile "$tmp/ext" -out "$tmp/client.pem"
check
gcloud secrets versions add cp-client-ca-cert --project "$PROJECT_ID" --data-file="$tmp/ca.pem"
gcloud secrets versions add cp-client-cert --project "$PROJECT_ID" --data-file="$tmp/client.pem"
gcloud secrets versions add cp-client-key --project "$PROJECT_ID" --data-file="$tmp/client.key"
