#!/usr/bin/env bash
# Uso: validar-certificado.sh <cert.pem> [dominio]. Falla si no cubre el dominio, vence pronto o la llave es débil.
set -euo pipefail
cert="$1"
domain="${2:-pipelaverde.platfform.loc}"
openssl x509 -in "$cert" -noout -ext subjectAltName | grep -q "DNS:${domain}" || { echo "No cubre $domain" >&2; exit 1; }
openssl x509 -in "$cert" -noout -checkend $((30 * 24 * 3600)) >/dev/null || { echo "Vence en menos de 30 días" >&2; exit 1; }
bits="$(openssl x509 -in "$cert" -noout -text | sed -n 's/.*Public-Key: (\([0-9]*\) bit).*/\1/p')"
[[ "$bits" -ge 2048 ]] || { echo "Llave de $bits bits" >&2; exit 1; }
echo "Certificado válido para $domain"
