#!/usr/bin/env bash
# Sin app-image: proceso nativo (cumple la restricción del proveedor).
# Con app-image: contenedor del portal (extra opcional de demostración).
set -euo pipefail
attr() {
  curl -sf -H 'Metadata-Flavor: Google' \
    "http://metadata.google.internal/computeMetadata/v1/instance/attributes/$1" || true
}
image="$(attr app-image)"
if [[ -z "$image" ]]; then
  exec setpriv --reuid=comprobantes --regid=comprobantes --clear-groups \
    python3 /opt/comprobantes/health_server.py
fi
registry="${image%%/*}"
token="$(curl -sf -H 'Metadata-Flavor: Google' \
  http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token |
  python3 -c 'import json,sys; print(json.load(sys.stdin)["access_token"])')"
echo "$token" | docker login -u oauth2accesstoken --password-stdin "https://${registry}"
docker rm -f portal >/dev/null 2>&1 || true
exec docker run --rm --name portal --read-only --tmpfs /tmp \
  --cap-drop ALL --security-opt no-new-privileges \
  -p 8080:8080 -e "RECEIPTS_BUCKET=$(attr receipts-bucket)" "$image"
