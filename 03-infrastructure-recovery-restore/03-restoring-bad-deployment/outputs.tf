output "topic_id" {
  value = google_pubsub_topic.orders.id
}

output "subscription_id" {
  value = google_pubsub_subscription.orders.id
}

output "firestore_database" {
  value = var.deploy_firestore ? google_firestore_database.orders[0].name : "not deployed"
}
