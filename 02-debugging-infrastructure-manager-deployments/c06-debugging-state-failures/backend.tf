# This backend block is intentionally included for the demo.
#
# Infrastructure Manager stores and manages Terraform state for you, so
# configurations deployed with it must not define their own backend.
# Leaving this file in place causes the deployment to fail. The fix is to
# remove it (or rename it so it no longer ends in .tf).

terraform {
  backend "gcs" {
    bucket = "any-arbitrary-bucket-name"
    prefix = "terraform/state"
  }
}
