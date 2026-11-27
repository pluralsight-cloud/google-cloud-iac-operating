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

## Creating and upload the source code archive

Create the source code archive by zipping it up from within the `function-source` folder:

```bash
cd function-source
zip -r ../function-source.zip .
cd ..
```

Then upload the archive to the storage bucket. If you already created `$TF_BUCKET` in an earlier demo, skip the `gsutil mb` command:

```bash
gsutil mb -p $PROJECT_ID -l $REGION gs://$TF_BUCKET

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

Then export the preview so we can review it in more detail:

```bash
gcloud infra-manager previews export \
  projects/$PROJECT_ID/locations/$REGION/previews/cloudrun-preview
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
