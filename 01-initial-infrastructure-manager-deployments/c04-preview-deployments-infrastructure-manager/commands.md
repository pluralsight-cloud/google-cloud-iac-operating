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

## Start by enabling the Google Cloud Functions API:

```bash
gcloud services enable cloudfunctions.googleapis.com
```

## Grant the build service account permission to build functions

Cloud Functions (2nd gen) builds your code with Cloud Build, running as the Compute Engine default service account. On newer projects, that account no longer gets the Editor role automatically, so the build fails with a "missing permission on the build service account" error. Grant it the Cloud Build builder role:

```bash
export PROJECT_NUMBER=$(gcloud projects describe $PROJECT_ID --format="value(projectNumber)")

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}-compute@developer.gserviceaccount.com" \
  --role="roles/cloudbuild.builds.builder"
```

## Creating and upload the source code archive

Create the source code archive by zipping it up from within the `function-source` folder:

```bash
cd function-source
zip -r ../function-source.zip .
cd ..
```

Then upload the archive to the storage bucket:

```bash
gsutil -m cp -r . gs://$TF_BUCKET/cloudrun-function/
```

## Create a preview deployment

```bash
gcloud infra-manager previews create \
  projects/$PROJECT_ID/locations/$REGION/previews/cloudrun-preview \
  --service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
  --gcs-source=gs://$TF_BUCKET/cloudrun-function \
  --input-values=project_id=$PROJECT_ID,region=$REGION
```

Review the preview deployment:

```bash
gcloud infra-manager previews describe \
  projects/$PROJECT_ID/locations/$REGION/previews/cloudrun-preview
```

If the preview `state` is `FAILED`, pull out just the error details:

```bash
gcloud infra-manager previews describe \
  projects/$PROJECT_ID/locations/$REGION/previews/cloudrun-preview \
  --format="yaml(state,errorCode,tfErrors,errorLogs,logs)"
```

The `tfErrors` field shows the variable validation message (for example, the unsupported runtime), and `logs` links to the full Cloud Build output.

Once the preview succeeds, export it so we can review it in more detail:

```bash
EXPORT_JSON=$(gcloud infra-manager previews export \
  projects/$PROJECT_ID/locations/$REGION/previews/cloudrun-preview \
  --format=json)
```

You have to also get the file itself with a presigned URL:
```bash
JSON_URL=$(echo "$EXPORT_JSON" | jq -r '.result.jsonSignedUri')
curl -sS "$JSON_URL" -o tfplan.json
```

Then list every resource the plan will change, and how:

```bash
jq -r '.resource_changes[] | select(.change.actions != ["no-op"]) | "\(.change.actions | join(" then ")): \(.address)"' tfplan.json
```

## Run the actual deployment

```bash
gcloud infra-manager deployments apply \
  projects/$PROJECT_ID/locations/$REGION/deployments/cloudrun-demo \
  --service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
  --gcs-source=gs://$TF_BUCKET/cloudrun-function \
  --input-values=project_id=$PROJECT_ID,region=$REGION
```

## Test the deployment

Get the details of the API endpoint:

```bash
gcloud infra-manager deployments describe \
  projects/$PROJECT_ID/locations/$REGION/deployments/cloudrun-demo
```

Then save the `function_url` output as an env var and test the endpoint with curl:

```bash
export FUNCTION_URL=<your-function-url>
curl $FUNCTION_URL
```

## Delete the deployment

```bash
gcloud infra-manager deployments delete \
  projects/$PROJECT_ID/locations/$REGION/deployments/cloudrun-demo
```
