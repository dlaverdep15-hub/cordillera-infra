#!/usr/bin/env bash
# Crea el proyecto, la federación OIDC, el certificado y las variables de GitHub.
# Se puede ejecutar varias veces. Uso:
#   PROJECT_ID=mi-proyecto BILLING_ACCOUNT=XXXXXX-XXXXXX-XXXXXX bash bootstrap/arranque.sh
set -euo pipefail
: "${PROJECT_ID:?define PROJECT_ID (único en GCP, 6 a 30 caracteres)}"
: "${BILLING_ACCOUNT:?define BILLING_ACCOUNT (gcloud billing accounts list)}"
OWNER="${OWNER:-dlaverdep15-hub}"
INFRA_REPO="$OWNER/cordillera-infra"
PORTAL_REPO="$OWNER/cordillera-portal"
BUDGET_USD="${BUDGET_USD:-150}"
here="$(cd "$(dirname "$0")" && pwd)"

for tool in gcloud terraform gh openssl; do
  command -v "$tool" >/dev/null || { echo "Falta $tool" >&2; exit 1; }
done
gh auth status >/dev/null

echo "== Proyecto"
gcloud projects describe "$PROJECT_ID" >/dev/null 2>&1 || gcloud projects create "$PROJECT_ID"
gcloud billing projects link "$PROJECT_ID" --billing-account="$BILLING_ACCOUNT" >/dev/null
gcloud services enable --project "$PROJECT_ID" \
  serviceusage.googleapis.com cloudresourcemanager.googleapis.com billingbudgets.googleapis.com

echo "== Alerta de presupuesto"
number="$(gcloud projects describe "$PROJECT_ID" --format='value(projectNumber)')"
if ! gcloud billing budgets list --billing-account="$BILLING_ACCOUNT" \
  --format='value(displayName)' | grep -qx "cordillera-$PROJECT_ID"; then
  gcloud billing budgets create --billing-account="$BILLING_ACCOUNT" \
    --display-name="cordillera-$PROJECT_ID" --budget-amount="${BUDGET_USD}USD" \
    --filter-projects="projects/$number" \
    --threshold-rule=percent=0.5 --threshold-rule=percent=0.9 ||
    echo "Aviso: crea la alerta de presupuesto desde la consola."
fi

echo "== Estado, OIDC e identidades"
sub_prefix() { gh api "repos/$1" --jq '"repo:\(.owner.login)@\(.owner.id)/\(.name)@\(.id)"'; }
terraform -chdir="$here" init -input=false
terraform -chdir="$here" apply \
  -var "project_id=$PROJECT_ID" \
  -var "infra_sub_prefix=$(sub_prefix "$INFRA_REPO")" \
  -var "portal_sub_prefix=$(sub_prefix "$PORTAL_REPO")"

echo "== Certificado"
if [[ -z "$(gcloud secrets versions list cp-tls-key --project "$PROJECT_ID" --format='value(name)')" ]]; then
  PROJECT_ID="$PROJECT_ID" bash "$here/certificado.sh"
fi

echo "== Variables de GitHub (no son secretos)"
out() { terraform -chdir="$here" output -raw "$1"; }
sa() { echo "cp-ci-$1@$PROJECT_ID.iam.gserviceaccount.com"; }
set_var() { gh variable set "$1" --repo "$2" --body "$3"; }
set_var GCP_PROJECT_ID "$INFRA_REPO" "$PROJECT_ID"
set_var WIF_PROVIDER "$INFRA_REPO" "$(out wif_provider)"
set_var TF_STATE_BUCKET "$INFRA_REPO" "$(out state_bucket)"
set_var SA_PLAN "$INFRA_REPO" "$(sa plan)"
set_var SA_APPLY "$INFRA_REPO" "$(sa apply)"
set_var SA_IMAGE "$INFRA_REPO" "$(sa image)"
set_var GCP_PROJECT_ID "$PORTAL_REPO" "$PROJECT_ID"
set_var WIF_PROVIDER "$PORTAL_REPO" "$(out wif_provider)"
set_var SA_PORTAL "$PORTAL_REPO" "$(sa portal)"

echo "Listo. Siguiente paso: construir la imagen (README, paso 4)."
