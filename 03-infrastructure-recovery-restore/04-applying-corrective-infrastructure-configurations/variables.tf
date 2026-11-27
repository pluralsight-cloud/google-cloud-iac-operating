# The defaults in this file are the DEV configuration.
# The production values are noted in each description, and are passed in
# with --input-values during the "accidental" first deployment.

variable "project_id" {
  description = "Google Cloud Project ID"
  type        = string
}

variable "region" {
  description = "Region for regional resources"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Environment name, used in labels. dev or prod."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "bucket_location" {
  description = "Bucket location. Dev: US-CENTRAL1 (single region). Prod: US (multi-region)."
  type        = string
  default     = "US-CENTRAL1"
}

variable "bucket_storage_class" {
  description = "Default storage class. Dev: NEARLINE (data rarely read). Prod: STANDARD."
  type        = string
  default     = "NEARLINE"
}

variable "bucket_versioning" {
  description = "Keep old versions of objects. Dev: false. Prod: true."
  type        = bool
  default     = false
}

variable "subnet_cidr" {
  description = "Subnet IP range. Dev: 10.10.0.0/24. Prod: 10.100.0.0/20."
  type        = string
  default     = "10.10.0.0/24"
}

variable "message_retention_duration" {
  description = "Pub/Sub topic message retention. Dev: 86400s (1 day). Prod: 604800s (7 days)."
  type        = string
  default     = "86400s"
}
