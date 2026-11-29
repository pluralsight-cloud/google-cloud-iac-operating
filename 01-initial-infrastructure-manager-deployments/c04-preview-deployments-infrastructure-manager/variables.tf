variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "function_name" {
  type    = string
  default = "hello-http"
}

variable "runtime" {
  type    = string
  default = "python999"
  # default = "python312"

  validation {
    condition     = contains(["python310", "python311", "python312", "python313"], var.runtime)
    error_message = "runtime must be a supported Python runtime (python310-python313), got \"${var.runtime}\"."
  }
}

variable "available_memory" {
  type    = string
  default = "123M"
  # default = "256M"

  validation {
    condition     = contains(["128Mi", "256M", "256Mi", "512M", "512Mi", "1G", "1Gi", "2G", "2Gi", "4G", "4Gi"], var.available_memory)
    error_message = "available_memory must be a supported size of at least 128Mi (e.g. 256M), got \"${var.available_memory}\"."
  }
}
