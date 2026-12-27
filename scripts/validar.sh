#!/usr/bin/env bash
# Comprueba las necesidades N1 a N8 sobre el ambiente desplegado.
# Variables: PROJECT_ID; opcionales ZONE, ENV_NAME, GITHUB_STEP_SUMMARY, GITHUB_RUN_ID, GITHUB_REPOSITORY, GH_TOKEN.
set -uo pipefail

name="cp-${ENV_NAME:-test}"
zone="${ZONE:?falta ZONE}"
bucket="$PROJECT_ID-$name-comprobantes"
rows=()
failed=0

report() { # necesidad, estado, evidencia
  rows+=("| $1 | $2 | $3 |")
  echo "$1 $2: $3"
  if [[ "$2" == "FALLA" ]]; then failed=1; fi
}

g() { gcloud "$@" --project "$PROJECT_ID"; }

ip="$(g compute addresses describe "$name-navegador" --global --format='value(address)')"
url="https://${ip//./-}.nip.io"
health() { curl -sS -o /dev/null -w '%{http_code}' --max-time 10 "$url/health" 2>/dev/null || true; }

# N1: HTTPS es la única entrada
code="$(health)"
if [[ "$code" != "200" ]]; then
  report N1 FALLA "HTTPS respondió $code"
elif curl -s -o /dev/null --max-time 10 "http://${url#https://}/health"; then
  report N1 FALLA "también responde por HTTP sin cifrar"
else
  report N1 CUMPLE "HTTPS responde 200 y el puerto 80 no responde"
fi

# N2: VM sin IP pública y sin puertos de administración abiertos a internet
instance() { g compute instance-groups managed list-instances "$name" --zone "$zone" --format='value(instance.basename())' | head -n1; }
vm="$(instance)"
if public="$(g compute instances describe "$vm" --zone "$zone" --format=json | jq '[.networkInterfaces[].accessConfigs // [] | .[]] | length')" &&
  open="$(g compute firewall-rules list --filter="network~/$name\$" --format=json | jq '[.[] | select((.sourceRanges // []) | index("0.0.0.0/0"))] | length')"; then
  if [[ "$public" == "0" && "$open" == "0" ]]; then
    report N2 CUMPLE "VM sin IP pública; ninguna regla abre a 0.0.0.0/0"
  else
    report N2 FALLA "IPs públicas: $public; reglas abiertas: $open"
  fi
else
  report N2 "NO VERIFICADO" "no se pudo leer la VM o el firewall"
fi

# N3: retención de 5 años y Coldline a los 90 días
if cfg="$(gcloud storage buckets describe "gs://$bucket" --raw --format=json)"; then
  if jq -e '(.retentionPolicy.retentionPeriod | tonumber) >= 157680000 and
      any(.lifecycle.rule[]; .action.storageClass == "COLDLINE" and .condition.age == 90)' <<<"$cfg" >/dev/null; then
    report N3 CUMPLE "retención de 5 años y paso a Coldline a los 90 días"
  else
    report N3 FALLA "configuración distinta de la exigida"
  fi
else
  report N3 "NO VERIFICADO" "no se pudo leer el bucket"
fi

# N4: un comprobante no se puede borrar
object="validacion/${GITHUB_RUN_ID:-local}-$(date +%s).txt"
if echo "objeto sintético de validación" | gcloud storage cp - "gs://$bucket/$object" >/dev/null 2>&1; then
  out="$(gcloud storage rm "gs://$bucket/$object" 2>&1)"
  rc=$?
  if [[ $rc -eq 0 ]]; then
    report N4 FALLA "el objeto se pudo borrar"
  elif grep -qiE 'retention' <<<"$out" && gcloud storage objects describe "gs://$bucket/$object" >/dev/null 2>&1; then
    report N4 CUMPLE "borrado rechazado por retención, incluso con la identidad del pipeline"
  else
    report N4 "NO VERIFICADO" "el borrado falló por otra causa"
  fi
else
  report N4 "NO VERIFICADO" "no se pudo cargar el objeto de prueba"
fi

# N5: reemplazo del servidor en 5 minutos o menos
if [[ "$code" == "200" && -n "$vm" ]]; then
  id() { g compute instances describe "$(instance)" --zone "$zone" --format='value(id)' 2>/dev/null || true; }
  old="$(id)"
  start=$SECONDS
  if g compute instances delete "$vm" --zone "$zone" --quiet; then
    recovered=""
    while ((SECONDS - start < 900)); do
      new="$(id)"
      if [[ -n "$new" && "$new" != "$old" && "$(health)" == "200" ]]; then
        recovered=$((SECONDS - start))
        break
      fi
      sleep 10
    done
    if [[ -z "$recovered" ]]; then
      report N5 FALLA "sin recuperación en 900 s"
    elif ((recovered <= 300)); then
      report N5 CUMPLE "instancia nueva respondiendo en ${recovered} s"
    else
      report N5 FALLA "tardó ${recovered} s"
    fi
  else
    report N5 "NO VERIFICADO" "no se pudo eliminar la instancia"
  fi
else
  report N5 "NO VERIFICADO" "el servicio no estaba sano antes de la prueba"
fi

# N6: rastro de acceso en los registros de auditoría
entry=""
for _ in $(seq 12); do
  entry="$(g logging read "protoPayload.serviceName=\"storage.googleapis.com\" AND protoPayload.resourceName:\"$object\"" --limit=1 --freshness=1h --format='value(protoPayload.methodName)' 2>/dev/null)"
  [[ -n "$entry" ]] && break
  sleep 15
done
if [[ -n "$entry" ]]; then
  report N6 CUMPLE "acceso registrado ($entry); la revisión por un par es la excepción declarada en el README"
else
  report N6 "NO VERIFICADO" "no se encontró o no se pudo leer el registro"
fi

# N7: reconstrucción en menos de 1 hora
if started="$(gh api "repos/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID" --jq .run_started_at 2>/dev/null)"; then
  minutes=$((($(date +%s) - $(date -d "$started" +%s)) / 60))
  if ((minutes < 60)); then
    report N7 CUMPLE "${minutes} min desde el inicio de esta ejecución (cuenta como reconstrucción solo si partió de cero)"
  else
    report N7 FALLA "${minutes} min"
  fi
else
  report N7 "NO VERIFICADO" "sin datos de la ejecución"
fi

# N8: recursos etiquetados para control de costo
if labels="$(gcloud storage buckets describe "gs://$bucket" --raw --format=json | jq -r '.labels.centro_costo // empty')" && [[ -n "$labels" ]]; then
  report N8 CUMPLE "etiqueta centro_costo=$labels; estimación mensual en el README"
else
  report N8 FALLA "falta la etiqueta centro_costo"
fi

{
  echo "## Validación de necesidades"
  echo
  echo "| Necesidad | Resultado | Evidencia |"
  echo "|---|---|---|"
  printf '%s\n' "${rows[@]}"
} >>"${GITHUB_STEP_SUMMARY:-/dev/stdout}"
exit $failed
