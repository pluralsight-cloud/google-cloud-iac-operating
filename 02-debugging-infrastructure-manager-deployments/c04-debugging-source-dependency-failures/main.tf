# This configuration consumes the pubsub-topic module that lives in the
# course GitHub repo under reference-modules/pubsub-topic.
#
# The source path below is intentionally WRONG for the demo. It points to
# a "modules/" folder that does not exist in the repo, so Terraform cannot
# download the module during init and the Infrastructure Manager
# deployment fails before any resources are created.
#
# The fix is to change "//modules/pubsub-topic" to
# "//reference-modules/pubsub-topic".

module "pubsub_topic" {
  source = "git::https://github.com/pluralsight-cloud/google-cloud-iac-operating.git//modules/pubsub-topic?ref=main"

  project_id = var.project_id
  topic_name = var.topic_name
}
