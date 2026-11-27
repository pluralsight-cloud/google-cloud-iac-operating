resource "google_storage_bucket" "website" {
  name                        = var.bucket_name
  location                    = var.region
  force_destroy               = true
  uniform_bucket_level_access = true

  website {
    main_page_suffix = "index.html"
    not_found_page = "index.html"
    # not_found_page   = "error.html"
  }
}

resource "google_storage_bucket_object" "index" {
  name         = "index.html"
  bucket       = google_storage_bucket.website.name
  source       = "index.html"
  content_type = "text/html"
}

# resource "google_storage_bucket_object" "error" {
#   name         = "error.html"
#   bucket       = google_storage_bucket.website.name
#   source       = "error.html"
#   content_type = "text/html"
# }

resource "google_storage_bucket_iam_member" "public" {
  bucket = google_storage_bucket.website.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}
