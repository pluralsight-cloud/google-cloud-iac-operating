variable "project_id" {
  description = "Google Cloud Project ID"
  type        = string
}

variable "topic_name" {
  description = "Pub/Sub Topic Name"
  type        = string
  default     = "source-demo-topic"
}
