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

## How state works in Infrastructure Manager

Terraform keeps a state file that records which real resources belong to your configuration. When you run Terraform yourself, you often add a `backend` block so that state is stored somewhere shared, like a Cloud Storage bucket.

Infrastructure Manager manages state for you. Each deployment gets its own state, stored and locked by Infrastructure Manager. Because of this, a configuration you deploy with Infrastructure Manager must not define its own backend. If it does, the deployment fails.

This is a common mistake when moving existing Terraform code into Infrastructure Manager, because that code often already has a `backend.tf`.

In this demo we will:

1. Deploy a configuration with a few resources and a `backend.tf` file, and watch it fail.
2. Find the error with the CLI and in the console.
3. Remove the backend, redeploy, and watch the deployment succeed.
4. Confirm that Infrastructure Manager is now managing the state.

## Review the Terraform code

Make sure the Pub/Sub API is enabled, so the only problem in this demo is the backend:

```bash
gcloud services enable pubsub.googleapis.com
```

Review the `main.tf` file in this folder. It creates a Cloud Storage bucket, a Pub/Sub topic and a Pub/Sub subscription:

```bash
cat main.tf
```

Then review `backend.tf`:

```bash
cat backend.tf
```

It tells Terraform to store state in a Cloud Storage bucket called `any-arbitrary-bucket-name`. This is the problem we will debug.

## Deploy with the backend defined

Run the deployment:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/state-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

The deployment should fail.

## Debug the state failure

Check the state of the deployment and the error details:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/state-demo \
--format="yaml(state,stateDetail,errorCode,tfErrors,errorLogs,latestRevision)"
```

Look for `state: FAILED` and read the `stateDetail` and `errorCode` fields. Notice that `tfErrors` is likely empty. No resource ever failed, because Terraform never got as far as planning resources. The failure happened while setting up state, before any resources were created.

To see the full error, list the revisions of the deployment:

```bash
gcloud infra-manager revisions list \
--deployment=projects/$PROJECT_ID/locations/$REGION/deployments/state-demo
```

Then describe the latest revision. Replace `r-0` with the revision ID from the list if yours is different:

```bash
gcloud infra-manager revisions describe \
projects/$PROJECT_ID/locations/$REGION/deployments/state-demo/revisions/r-0 \
--format="yaml(state,stateDetail,errorCode,errorLogs,logs,build)"
```

The `logs` field points to the Cloud Build logs for this revision. Open that link (or look up the `build` ID in **Cloud Build > History**) and look at the `terraform init` step. The error mentions the `gcs` backend, which tells us the problem is the `backend` block, not any of our resources.

You can also review the same error in the GCP Console: go to **Infrastructure Manager**, select the `state-demo` deployment, and open the latest revision to see the error and the link to the build logs.

Confirm that none of the resources were created:

```bash
gcloud storage buckets list --filter="name:${PROJECT_ID}-state-demo-archive"
gcloud pubsub topics list --filter="name:state-demo-topic"
```

Both commands should return nothing.

## Remove the backend and redeploy

We do not need a backend at all, because Infrastructure Manager will store the state for us. Terraform only reads files that end in `.tf`, so rename the file to take it out of the configuration (this keeps it around so you can run the demo again):

```bash
mv backend.tf backend.tf.disabled
```

You could also delete the file with `rm backend.tf`.

Confirm no other file defines a backend:

```bash
grep -n "backend" *.tf
```

This should return nothing.

Run the same deployment again:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/state-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

Check that the deployment is now active:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/state-demo \
--format="yaml(state,stateDetail,latestRevision)"
```

You should see `state: ACTIVE`. Confirm the resources exist:

```bash
gcloud storage buckets list --filter="name:${PROJECT_ID}-state-demo-archive"
gcloud pubsub topics list --filter="name:state-demo-topic"
gcloud pubsub subscriptions list --filter="name:state-demo-subscription"
```

## Confirm Infrastructure Manager is managing the state

Infrastructure Manager now holds the state for this deployment. You can export it to look at it. This command returns a signed URL for the state file:

```bash
gcloud infra-manager deployments export-statefile \
projects/$PROJECT_ID/locations/$REGION/deployments/state-demo
```

Download the state file from the `signedUri` in the output and list the resources it tracks:

```bash
curl -s "$(gcloud infra-manager deployments export-statefile \
projects/$PROJECT_ID/locations/$REGION/deployments/state-demo \
--format='value(signedUri)')" | jq -r '.resources[] | "\(.type).\(.name)"'
```

You should see the bucket, the topic and the subscription.

## Clean up

Delete the deployment (this also deletes the bucket, topic and subscription):

```bash
gcloud infra-manager deployments delete \
projects/$PROJECT_ID/locations/$REGION/deployments/state-demo
```

If you want to run the demo again, put the backend file back:

```bash
mv backend.tf.disabled backend.tf
```
