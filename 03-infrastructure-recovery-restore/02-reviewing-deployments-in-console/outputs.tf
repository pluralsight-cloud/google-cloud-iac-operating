output "topic_id" {
  value = google_pubsub_topic.console_demo.id
}

output "message_retention_duration" {
  value = google_pubsub_topic.console_demo.message_retention_duration
}
