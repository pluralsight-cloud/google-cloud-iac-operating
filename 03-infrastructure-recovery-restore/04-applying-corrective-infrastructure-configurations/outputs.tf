output "environment" {
  value = var.environment
}

output "bucket_name" {
  value = google_storage_bucket.app_data.name
}

output "bucket_location" {
  value = google_storage_bucket.app_data.location
}

output "bucket_storage_class" {
  value = google_storage_bucket.app_data.storage_class
}

output "subnet_cidr" {
  value = google_compute_subnetwork.app.ip_cidr_range
}

output "topic_id" {
  value = google_pubsub_topic.app_events.id
}
