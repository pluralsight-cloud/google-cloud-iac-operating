output "topic_id" {
  value = google_pubsub_topic.orders.id
}

output "subscription_id" {
  value = google_pubsub_subscription.orders.id
}
