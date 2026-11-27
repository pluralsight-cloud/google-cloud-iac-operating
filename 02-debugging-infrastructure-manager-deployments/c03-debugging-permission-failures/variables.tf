variable "project_id" {
  description = "Google Cloud Project ID"
  type        = string
}

variable "topic_name" {
  description = "Pub/Sub Topic Name"
  type        = string
  default     = "orders-topic"
}

variable "subscription_name" {
  description = "Pub/Sub Subscription Name"
  type        = string
  default     = "orders-subscription"
}
