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

variable "deploy_firestore" {
  description = "Deploy the orders Firestore database. PRODUCTION ONLY: set to true only for the production environment."
  type        = bool
  default     = true
}

variable "database_name" {
  description = "Firestore database name"
  type        = string
  default     = "orders-prod-db"
}
