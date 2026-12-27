#!/usr/bin/env bash
# Crea, si faltan, el usuario "demo" y la llave de sesión del portal. La contraseña es aleatoria
# y queda en Secret Manager (cp-portal-demo-password); no se imprime.
set -euo pipefail
: "${PROJECT_ID:?define PROJECT_ID}"
has() { [[ -n "$(gcloud secrets versions list "$1" --project "$PROJECT_ID" --filter=state:ENABLED --format='value(name)')" ]]; }
add() { gcloud secrets versions add "$1" --project "$PROJECT_ID" --data-file=-; }
if has cp-portal-users && has cp-portal-session-key; then
  echo "El usuario del portal ya existe."
  exit 0
fi
password="$(openssl rand -base64 18)"
printf '%s' "$password" | add cp-portal-demo-password
printf '%s' "$password" |
  python3 -c 'import json,sys; from werkzeug.security import generate_password_hash as h; print(json.dumps({"demo": h(sys.stdin.read())}), end="")' |
  add cp-portal-users
openssl rand -base64 48 | tr -d '\n' | add cp-portal-session-key
