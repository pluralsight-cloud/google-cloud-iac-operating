# The limited service account used in this demo only has the
# Infrastructure Manager Agent role (roles/config.agent). That role lets
# Infrastructure Manager run Terraform, but it does not include any
# Pub/Sub permissions, so creating these resources fails with a 403
# until we grant the service account access to Pub/Sub.

resource "google_pubsub_topic" "orders" {
  name = var.topic_name
}

resource "google_pubsub_subscription" "orders" {
  name  = var.subscription_name
  topic = google_pubsub_topic.orders.id

  ack_deadline_seconds = 20
}
