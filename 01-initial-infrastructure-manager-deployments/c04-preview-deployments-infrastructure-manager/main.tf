resource "google_storage_bucket" "source" {
  name                        = "${var.project_id}-cloudrun-function-src"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true
}

resource "google_storage_bucket_object" "archive" {
  name   = "function-source.zip"
  bucket = google_storage_bucket.source.name
  source = "function-source.zip"
}

resource "google_cloudfunctions2_function" "hello" {
  name     = var.function_name
  location = var.region

  build_config {
    runtime     = "python999"
    # runtime     = "python312"
    entry_point = "hello_http"

    source {
      storage_source {
        bucket = google_storage_bucket.source.name
        object = google_storage_bucket_object.archive.name
      }
    }
  }

  service_config {
    max_instance_count = 1
    available_memory   = "123M"
    # available_memory   = "256M"
    timeout_seconds    = 60
    ingress_settings   = "ALLOW_ALL"
  }
}

resource "google_cloud_run_service_iam_member" "public" {
  location = google_cloudfunctions2_function.hello.location
  service  = google_cloudfunctions2_function.hello.name

  role   = "roles/run.invoker"
  member = "allUsers"
}
