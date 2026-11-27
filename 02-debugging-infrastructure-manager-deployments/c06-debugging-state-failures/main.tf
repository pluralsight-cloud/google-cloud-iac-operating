# A small multi-resource configuration. There is nothing wrong with these
# resources. The only problem in this demo is the backend block in
# backend.tf, which conflicts with Infrastructure Manager's own state
# management.

resource "google_storage_bucket" "archive" {
  name                        = "${var.project_id}-state-demo-archive"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true
}

resource "google_pubsub_topic" "events" {
  name = var.topic_name
}

resource "google_pubsub_subscription" "events" {
  name  = var.subscription_name
  topic = google_pubsub_topic.events.id

  ack_deadline_seconds = 20
}
