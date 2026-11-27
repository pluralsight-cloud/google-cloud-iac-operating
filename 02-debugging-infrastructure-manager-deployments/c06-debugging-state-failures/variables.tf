variable "project_id" {
  description = "Google Cloud Project ID"
  type        = string
}

variable "region" {
  description = "Region for regional resources"
  type        = string
  default     = "us-central1"
}

variable "topic_name" {
  description = "Pub/Sub Topic Name"
  type        = string
  default     = "state-demo-topic"
}

variable "subscription_name" {
  description = "Pub/Sub Subscription Name"
  type        = string
  default     = "state-demo-subscription"
}
