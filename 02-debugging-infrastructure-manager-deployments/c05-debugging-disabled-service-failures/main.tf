# This configuration creates a Secret Manager secret (with no secret
# versions, so it stores no data and costs nothing).
#
# Secret Manager is not enabled by default in a new project, and in this
# demo we make sure it is disabled before deploying. Terraform has no
# problem with this code, but the Google API rejects the request with a
# 403 SERVICE_DISABLED error until we enable secretmanager.googleapis.com.

resource "google_secret_manager_secret" "demo" {
  secret_id = var.secret_id

  replication {
    auto {}
  }
}
