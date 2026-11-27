variable "project_id" {
  description = "Google Cloud Project ID"
  type        = string
}

variable "topic_name" {
  description = "Pub/Sub Topic Name"
  type        = string
  default     = "console-demo-topic"
}

variable "message_retention_duration" {
  description = "How long the topic keeps messages, in seconds with an s suffix. Pub/Sub accepts values between 600s (10 minutes) and 2678400s (31 days)."
  type        = string
  default     = "86400s"
}
