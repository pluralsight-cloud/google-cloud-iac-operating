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

## How enabled services affect Infrastructure Manager

Every Google Cloud product is served by an API (also called a service), such as `pubsub.googleapis.com` or `secretmanager.googleapis.com`. A project can only use a product after its API is enabled. Many APIs are not enabled in a new project.

Terraform does not check this for you. It will happily plan a resource for a disabled API, and then the apply fails when the Google API rejects the request. Infrastructure Manager reports that failure like any other Terraform error.

In this demo we will:

1. Make sure the Secret Manager API is disabled.
2. Try to deploy a Secret Manager secret and watch it fail with a "service disabled" error.
3. Find the error with the CLI and in the console.
4. Enable the API, confirm it is enabled, and redeploy to watch the error go away.

## Useful commands for managing services

List enabled services:

```bash
gcloud services list --enabled
```

List all available services (enabled and disabled):

```bash
gcloud services list --available
```

Enable a service:

```bash
gcloud services enable <service-name>
```

Disable a service:

```bash
gcloud services disable <service-name>
```

## Make sure the Secret Manager API is disabled

Check whether Secret Manager is already enabled:

```bash
gcloud services list --enabled --filter="config.name:secretmanager.googleapis.com"
```

If the command prints nothing (`Listed 0 items.`), the API is disabled and you can move on. If it prints `secretmanager.googleapis.com`, disable it so we can see the error:

```bash
gcloud services disable secretmanager.googleapis.com --force
```

`--force` disables the API even if other enabled services depend on it. Only do this in a demo or sandbox project, because anything in the project that uses Secret Manager will stop working.

Run the check again and confirm it prints nothing:

```bash
gcloud services list --enabled --filter="config.name:secretmanager.googleapis.com"
```

## Deploy with the service disabled

Review the `main.tf` file in this folder. It creates a single Secret Manager secret. There is nothing wrong with the Terraform code itself.

Run the deployment:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/secret-service-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

The deployment should fail.

## Debug the disabled service failure

Check the state of the deployment and the error details:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/secret-service-demo \
--format="yaml(state,stateDetail,errorCode,tfErrors,latestRevision)"
```

Look for:

- `state: FAILED`
- `errorCode: APPLY_BUILD_RUN_FAILED`
- A `tfErrors` entry for `google_secret_manager_secret.demo` with `httpResponseCode: 403` and an error similar to `Secret Manager API has not been used in project ... before or it is disabled`.

Notice this is also a 403, just like the permission failure in the previous demo. The difference is in the message: it names an API that is disabled, and the details include the reason `SERVICE_DISABLED` and the service name `secretmanager.googleapis.com`. No IAM role change would fix this. The API itself has to be enabled.

List the revisions of the deployment to see each attempt:

```bash
gcloud infra-manager revisions list \
--deployment=projects/$PROJECT_ID/locations/$REGION/deployments/secret-service-demo
```

Then describe the latest revision. Replace `r-0` with the revision ID from the list if yours is different. The `logs` field shows where the full Terraform logs are stored:

```bash
gcloud infra-manager revisions describe \
projects/$PROJECT_ID/locations/$REGION/deployments/secret-service-demo/revisions/r-0 \
--format="yaml(state,errorCode,tfErrors,logs)"
```

You can also review the same error in the GCP Console: go to **Infrastructure Manager**, select the `secret-service-demo` deployment, and open the latest revision to see the Terraform error and logs. The error message also includes a link that opens the API's page in the console, where you could enable it.

## Enable the service and redeploy

Enable the Secret Manager API:

```bash
gcloud services enable secretmanager.googleapis.com
```

Confirm it is enabled:

```bash
gcloud services list --enabled --filter="config.name:secretmanager.googleapis.com"
```

You should see `secretmanager.googleapis.com` in the output.

A newly enabled API can take a minute or two to be ready. Wait briefly, then run the same deployment again. You do not need to change any Terraform code:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/secret-service-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

Check that the deployment is now active:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/secret-service-demo \
--format="yaml(state,stateDetail,latestRevision)"
```

You should see `state: ACTIVE`. Confirm the secret exists:

```bash
gcloud secrets list --filter="name:disabled-service-demo-secret"
```

## Clean up

Delete the deployment (this also deletes the secret):

```bash
gcloud infra-manager deployments delete \
projects/$PROJECT_ID/locations/$REGION/deployments/secret-service-demo
```

If you want to run the demo again, or you want to leave the project the way you found it, disable the API again:

```bash
gcloud services disable secretmanager.googleapis.com --force
```
