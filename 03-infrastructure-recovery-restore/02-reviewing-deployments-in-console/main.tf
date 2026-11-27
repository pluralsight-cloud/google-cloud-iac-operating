# A very basic deployment: a single Pub/Sub topic.
#
# In the second half of the demo we deploy this again with a
# message_retention_duration value that Pub/Sub does not accept, so we can
# see how a failed deployment and its errors look in the console.

resource "google_pubsub_topic" "console_demo" {
  name = var.topic_name

  message_retention_duration = var.message_retention_duration

  labels = {
    demo = "console-review"
  }
}
