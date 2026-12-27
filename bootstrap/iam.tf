locals {
  # Sujetos exactos: ningún comodín. El prefijo sale de:
  # gh api repos/OWNER/REPO/actions/oidc/customization/sub --jq .sub_claim_prefix
  subjects = {
    plan-pr    = { sa = "plan", sub = "${var.infra_sub_prefix}:pull_request" }
    plan-drift = { sa = "plan", sub = "${var.infra_sub_prefix}:ref:refs/heads/main" }
    apply      = { sa = "apply", sub = "${var.infra_sub_prefix}:environment:${var.env}" }
    image      = { sa = "image", sub = "${var.infra_sub_prefix}:environment:image" }
    portal     = { sa = "portal", sub = "${var.portal_sub_prefix}:ref:refs/heads/main" }
  }

  # Únicos roles que la identidad de apply puede conceder a otras identidades.
  grantable = ["roles/logging.logWriter", "roles/monitoring.metricWriter"]

  project_roles = {
    plan-compute   = { sa = "plan", role = "roles/compute.viewer" }
    plan-buckets   = { sa = "plan", role = "roles/storage.bucketViewer" }
    plan-sa        = { sa = "plan", role = "roles/iam.serviceAccountViewer" }
    plan-registry  = { sa = "plan", role = "roles/artifactregistry.reader" }
    plan-iam       = { sa = "plan", role = "roles/iam.securityReviewer" }
    plan-logging   = { sa = "plan", role = "roles/logging.viewer" }
    apply-logging  = { sa = "apply", role = "roles/logging.configWriter" }
    apply-compute  = { sa = "apply", role = "roles/compute.admin" }
    apply-storage  = { sa = "apply", role = "roles/storage.admin" }
    apply-sa       = { sa = "apply", role = "roles/iam.serviceAccountAdmin" }
    apply-actas    = { sa = "apply", role = "roles/iam.serviceAccountUser" }
    apply-registry = { sa = "apply", role = "roles/artifactregistry.admin" }
    image-compute  = { sa = "image", role = "roles/compute.instanceAdmin.v1" }
    image-actas    = { sa = "image", role = "roles/iam.serviceAccountUser" }
    image-iap      = { sa = "image", role = "roles/iap.tunnelResourceAccessor" }
  }
}

resource "google_service_account" "ci" {
  for_each   = toset([for n in ["plan", "apply", "image", "portal"] : n if var.create_ci_identities])
  account_id = "cp-ci-${each.key}"
}

resource "google_iam_workload_identity_pool" "github" {
  count = var.create_ci_identities ? 1 : 0

  workload_identity_pool_id = "github"
  depends_on                = [google_project_service.apis]
}

resource "google_iam_workload_identity_pool_provider" "github" {
  count = var.create_ci_identities ? 1 : 0

  #checkov:skip=CKV_GCP_125:La condición exige sujetos exactos; Checkov no evalúa la interpolación
  workload_identity_pool_id          = google_iam_workload_identity_pool.github[0].workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  attribute_mapping = {
    "google.subject" = "assertion.sub"
  }
  attribute_condition = "assertion.sub in ['${join("','", [for s in local.subjects : s.sub])}']"
  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account_iam_member" "federation" {
  for_each           = { for k, v in local.subjects : k => v if var.create_ci_identities }
  service_account_id = google_service_account.ci[each.value.sa].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.github[0].name}/subject/${each.value.sub}"
}

resource "google_project_iam_member" "ci" {
  #checkov:skip=CKV_GCP_41:actAs a nivel de proyecto en un proyecto dedicado al caso
  #checkov:skip=CKV_GCP_49:actAs a nivel de proyecto en un proyecto dedicado al caso
  for_each = { for k, v in local.project_roles : k => v if var.create_ci_identities }
  project  = var.project_id
  role     = each.value.role
  member   = "serviceAccount:${google_service_account.ci[each.value.sa].email}"
}

resource "google_project_iam_member" "apply_grants" {
  count = var.create_ci_identities ? 1 : 0

  project = var.project_id
  role    = "roles/resourcemanager.projectIamAdmin"
  member  = "serviceAccount:${google_service_account.ci["apply"].email}"
  condition {
    title      = "solo-roles-del-servidor"
    expression = "api.getAttribute('iam.googleapis.com/modifiedGrantsByRole', []).hasOnly(['${join("','", local.grantable)}'])"
  }
}

resource "google_storage_bucket_iam_member" "state_plan" {
  count = var.create_ci_identities ? 1 : 0

  bucket = google_storage_bucket.state.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.ci["plan"].email}"
}

resource "google_secret_manager_secret_iam_member" "tls" {
  for_each = {
    for t in setproduct(["cp-tls-cert", "cp-tls-key"], ["plan", "apply"], ["secretAccessor", "viewer"]) :
    "${t[0]}-${t[1]}-${t[2]}" => { secret = t[0], sa = t[1], role = t[2] } if var.create_ci_identities
  }
  secret_id = google_secret_manager_secret.tls[each.value.secret].id
  role      = "roles/secretmanager.${each.value.role}"
  member    = "serviceAccount:${google_service_account.ci[each.value.sa].email}"
}

resource "google_artifact_registry_repository_iam_member" "portal_push" {
  count = var.create_ci_identities ? 1 : 0

  repository = google_artifact_registry_repository.portal.name
  location   = var.region
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.ci["portal"].email}"
}

# apply administra quién lee los secretos del portal, y ningún otro.
resource "google_secret_manager_secret_iam_member" "portal_admin" {
  for_each  = toset([for n in ["cp-portal-users", "cp-portal-session-key"] : n if var.create_ci_identities])
  secret_id = google_secret_manager_secret.tls[each.key].id
  role      = "roles/secretmanager.admin"
  member    = "serviceAccount:${google_service_account.ci["apply"].email}"
}
