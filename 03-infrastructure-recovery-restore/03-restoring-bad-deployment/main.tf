resource "google_pubsub_topic" "orders" {
  name = var.topic_name
}

resource "google_pubsub_subscription" "orders" {
  name  = var.subscription_name
  topic = google_pubsub_topic.orders.id

  ack_deadline_seconds = 20
}

# PRODUCTION ONLY: this Firestore database should only be deployed in the
# production environment. It is controlled by var.deploy_firestore, which
# must be false for every other environment (including this demo).
resource "google_firestore_database" "orders" {
  count = var.deploy_firestore ? 1 : 0

  name        = var.database_name
  location_id = "nam5"
  type        = "FIRESTORE_NATIVE"

  # By default, Terraform only removes a Firestore database from state and
  # leaves the real database running. DELETE makes Terraform actually
  # delete it when it is removed from the configuration.
  deletion_policy = "DELETE"
}
