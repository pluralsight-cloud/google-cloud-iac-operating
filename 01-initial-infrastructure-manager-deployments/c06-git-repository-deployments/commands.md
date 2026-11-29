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

## Preview the deployment:

Run the command to trigger the preview:

```bash
gcloud infra-manager previews create \
projects/$PROJECT_ID/locations/$REGION/previews/pubsub-preview \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--git-source-repo=https://github.com/pluralsight-cloud/google-cloud-iac-operating.git \
--git-source-directory=reference-modules/pubsub-topic \
--git-source-ref=main \
--input-values=project_id=$PROJECT_ID,topic_name=demo-topic
```

Then view the preview:

```bash
gcloud infra-manager previews describe \
projects/$PROJECT_ID/locations/$REGION/previews/pubsub-preview
```

Then export the terraform plan:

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

## Run the deployment

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--git-source-repo=https://github.com/pluralsight-cloud/google-cloud-iac-operating.git \
--git-source-directory=reference-modules/pubsub-topic \
--git-source-ref=main \
--input-values=project_id=$PROJECT_ID,topic_name=demo-topic
```

## Delete the deployment

```bash
gcloud infra-manager deployments delete \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-demo
```