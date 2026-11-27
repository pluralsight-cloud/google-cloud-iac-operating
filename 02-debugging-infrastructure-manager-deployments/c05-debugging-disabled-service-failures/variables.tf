variable "project_id" {
  description = "Google Cloud Project ID"
  type        = string
}

variable "secret_id" {
  description = "Secret Manager Secret ID"
  type        = string
  default     = "disabled-service-demo-secret"
}
