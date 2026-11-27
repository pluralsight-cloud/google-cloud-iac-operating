output "website_url" {
  value = "http://storage.googleapis.com/${google_storage_bucket.website.name}/index.html"
}

output "bucket_name" {
  value = google_storage_bucket.website.name
}
