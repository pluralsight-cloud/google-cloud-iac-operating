# One application environment: a storage bucket, a VPC network with a
# subnet, and a Pub/Sub topic. The same code is used for dev and prod; only
# the input values change. See variables.tf for the dev defaults and the
# matching prod values.

locals {
  labels = {
    environment = var.environment
    managed-by  = "infrastructure-manager"
  }
}

# Changing bucket_location forces Terraform to replace (delete and
# recreate) the bucket. force_destroy lets it delete a bucket that still
# has objects in it.
resource "google_storage_bucket" "app_data" {
  name                        = "${var.project_id}-app-data"
  location                    = var.bucket_location
  storage_class               = var.bucket_storage_class
  uniform_bucket_level_access = true
  force_destroy               = true

  versioning {
    enabled = var.bucket_versioning
  }

  labels = local.labels
}

resource "google_compute_network" "app" {
  name                    = "app-network"
  auto_create_subnetworks = false
}

# A subnet's range can be expanded in place, but moving it to a different
# or smaller range forces Terraform to replace the subnet.
resource "google_compute_subnetwork" "app" {
  name          = "app-subnet"
  region        = var.region
  network       = google_compute_network.app.id
  ip_cidr_range = var.subnet_cidr
}

resource "google_pubsub_topic" "app_events" {
  name = "app-events"

  message_retention_duration = var.message_retention_duration

  labels = local.labels
}
