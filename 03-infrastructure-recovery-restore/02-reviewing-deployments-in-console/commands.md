## Getting started - Git clone and env vars

In general, if you need to download this code repo you can run:

```bash
git clone https://github.com/pluralsight-cloud/google-cloud-iac-operating.git
```

Then you should have all the demos you need for the course while you are still in the shell. But they will likely not remain there past your current session.

The commands below use environment variables so they refer to your project and your other custom values. Run this block before every demo (it is the same block in every demo of the course):

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION=us-central1
export TF_BUCKET=${PROJECT_ID}-tf-configs
export SITE_BUCKET=${PROJECT_ID}-static-site
export TEST_BUCKET=${PROJECT_ID}-test-bucket
export IM_SERVICE_ACCOUNT=im-deployer@${PROJECT_ID}.iam.gserviceaccount.com
```

## Deploy a basic Pub/Sub topic

Make sure the Pub/Sub API is enabled:

```bash
gcloud services enable pubsub.googleapis.com
```

Review the `main.tf` file in this folder. It creates a single Pub/Sub topic that keeps messages for one day (`86400s`) by default.

Run the deployment:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/console-review-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

Confirm the deployment is active before moving to the console:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/console-review-demo \
--format="yaml(state,latestRevision)"
```

## Review the successful deployment in the console

In the GCP Console, search for **Infrastructure Manager** in the top search bar and open it.

On the **Deployments** page, find `console-review-demo`. The list shows each deployment's region, state and latest revision. Check that the state is **Active**, then click the deployment name to open its details.

Walk through the sections of the deployment page:

- **Details**: the deployment's state, the service account it runs as, the Terraform version, and where the source came from. This deployment came from a local folder, so the source is a Cloud Storage location that `gcloud` uploaded our files to. A deployment from a Git repo (like the one in the earlier Git demo) shows the repo URL, directory and ref instead.
- **Resources**: every resource that Terraform created and Infrastructure Manager is tracking. You should see `google_pubsub_topic.console_demo`.
- **Outputs**: the values from `outputs.tf`, such as the topic ID.
- **Revisions**: the history of the deployment. Every apply creates a new revision (`r-0`, `r-1`, and so on). Right now there is one revision. Click it to see when it ran, its state, the input values it used, and a link to its build logs.

Infrastructure Manager itself does not have triggers. If you want a deployment to update automatically when code changes in a repo, you set that up outside Infrastructure Manager, for example with a Cloud Build trigger that runs `gcloud infra-manager deployments apply`. That is why you will not find a triggers tab on the deployment.

Finally, open **Pub/Sub > Topics** and confirm `console-demo-topic` exists. Click it and check that the message retention is set to 1 day.

## Change a parameter so the deployment fails

Now deploy again, but set `message_retention_duration` to `60s`. Pub/Sub only accepts a retention between 10 minutes and 31 days, so this value will be rejected. Notice that we do not change any code, only an input value:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/console-review-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID,message_retention_duration=60s
```

This apply should fail.

## Find the error in the console

Go back to **Infrastructure Manager > Deployments**. Notice that `console-review-demo` now shows a failed state.

Open the deployment and look at:

- **Details**: the state and the error summary for the latest attempt.
- **Revisions**: there is now a second revision (`r-1`) that failed, next to the first revision (`r-0`) that succeeded. Click the failed revision. It shows the Terraform error for `google_pubsub_topic.console_demo`, including the HTTP status from Pub/Sub (a `400`) and a message saying the retention duration is invalid. It also shows the input values used, so you can see `message_retention_duration` was `60s`.
- **Logs**: from the failed revision, follow the link to the build logs. This opens the Cloud Build log for the Terraform run, where you can scroll to the `apply` step and read the full Terraform output, including the same error.

Then open **Pub/Sub > Topics** and click `console-demo-topic` again. The retention is still 1 day. The failed apply did not change the topic, because Pub/Sub rejected the update.

You can see the same error from the CLI if you prefer:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/console-review-demo \
--format="yaml(state,stateDetail,errorCode,tfErrors,latestRevision)"
```

## Fix the deployment and clean up

Deploy again with the default retention (no `message_retention_duration` override) to get the deployment back to a working state:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/console-review-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

In the console, refresh the deployment and confirm it is **Active** again, with a third revision (`r-2`).

Delete the deployment (this also deletes the topic):

```bash
gcloud infra-manager deployments delete \
projects/$PROJECT_ID/locations/$REGION/deployments/console-review-demo
```
