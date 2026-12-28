#!/usr/bin/env bash
# Últimos comprobantes cargados y su rastro de auditoría. No imprime IP ni contenido.
# Variables: PROJECT_ID; opcional ENV_NAME, GITHUB_STEP_SUMMARY.
set -uo pipefail
name="cp-${ENV_NAME:-test}"
bucket="$PROJECT_ID-$name-comprobantes"
audit="$PROJECT_ID-$name-auditoria"
out="${GITHUB_STEP_SUMMARY:-/dev/stdout}"

show() { echo "$1"; echo "$1" >>"$out"; }

show "## Comprobantes en el bucket (10 más recientes, hora UTC)"
show '```'
if objects="$(gcloud storage objects list "gs://$bucket/comprobantes/**" --format=json 2>&1)"; then
  show "$(jq -r 'sort_by(.creation_time) | reverse | .[:10][] |
    "\(.creation_time)  \(.size) bytes  por=\(.custom_fields.subido_por // "?")  \(.name)"' <<<"$objects")"
else
  show "No se encontraron comprobantes o no se pudo listar el bucket."
fi
show '```'

fields='"\(.timestamp)  \(.protoPayload.methodName)  \(.protoPayload.authenticationInfo.principalEmail)  \(.protoPayload.resourceName | split("/objects/")[1])"'

show "## Auditoría en Cloud Logging"
show '```'
if logs="$(gcloud logging read "protoPayload.serviceName=\"storage.googleapis.com\" AND protoPayload.methodName=\"storage.objects.create\" AND protoPayload.resourceName:\"$bucket/objects/comprobantes/\"" \
  --project "$PROJECT_ID" --freshness=1d --limit=10 --format=json 2>/tmp/log.err)" && [[ "$(jq length <<<"$logs")" != "0" ]]; then
  show "$(jq -r ".[] | $fields" <<<"$logs")"
elif grep -qi 'PERMISSION_DENIED' /tmp/log.err; then
  show "NO VERIFICADO: falta el rol roles/logging.privateLogViewer a la identidad del pipeline."
else
  show "NO VERIFICADO: aún no hay registros."
fi
show '```'

show "## Cargas por usuario (registro de la aplicación)"
show '```'
if app="$(gcloud logging read "logName=\"projects/$PROJECT_ID/logs/cordillera-cargas\" AND jsonPayload.usuario:*" --project "$PROJECT_ID" --freshness=1d --limit=10 --format=json 2>/dev/null)" && [[ "$(jq length <<<"$app")" != "0" ]]; then
  show "$(jq -r '.[] | "\(.timestamp)  usuario=\(.jsonPayload.usuario)  archivo=\(.jsonPayload.nombre_original | @json)  \(.jsonPayload.bytes) bytes\n    objeto=\(.jsonPayload.objeto)\n    sha256=\(.jsonPayload.sha256)"' <<<"$app")"
else
  show "NO VERIFICADO: aún no hay cargas registradas."
fi
show '```'

show "## Cambios hechos por cuentas distintas del servidor"
show '```'
if manual="$(gcloud logging read "protoPayload.serviceName=\"storage.googleapis.com\" AND resource.labels.bucket_name=\"$bucket\" AND protoPayload.methodName:(\"delete\" OR \"update\" OR \"create\") AND NOT protoPayload.authenticationInfo.principalEmail:\"$name-server@\"" \
  --project "$PROJECT_ID" --freshness=1d --limit=10 --format=json 2>/dev/null)" && [[ "$(jq length <<<"$manual")" != "0" ]]; then
  # Las cuentas de personas se enmascaran: este registro es público.
  show "$(jq -r '.[] | "\(.timestamp)  \(.protoPayload.methodName)  \(.protoPayload.authenticationInfo.principalEmail | if endswith("gserviceaccount.com") then . else .[:3] + "***@" + (split("@")[1]) end)  \(.protoPayload.resourceName | split("/objects/")[1] // .)"' <<<"$manual")"
else
  show "Sin cambios de otras cuentas en las últimas 24 horas."
fi
show '```'

show "## Auditoría exportada al bucket (llega por lotes, puede tardar más de una hora)"
show '```'
found=""
if files="$(gcloud storage ls "gs://$audit/cloudaudit.googleapis.com/data_access/**" 2>/dev/null)"; then
  found="$(tail -n 6 <<<"$files" | while read -r f; do gcloud storage cat "$f"; done |
    jq -r "select(.protoPayload.methodName == \"storage.objects.create\" and (.protoPayload.resourceName | contains(\"/objects/comprobantes/\"))) | $fields" | tail -n 10)"
fi
show "${found:-NO VERIFICADO: todavía no hay un lote exportado con cargas.}"
if app_files="$(gcloud storage ls "gs://$audit/cordillera-cargas/**" 2>/dev/null)"; then
  show "Registros de usuario ya exportados: $(wc -l <<<"$app_files") archivo(s) en gs://$audit/cordillera-cargas/"
fi
show '```'
