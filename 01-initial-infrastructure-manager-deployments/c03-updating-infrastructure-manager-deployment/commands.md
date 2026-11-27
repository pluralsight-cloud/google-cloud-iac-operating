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

## Update and Redeploy

Review the updates to the `index.html` file and the new `error.html` file.

Then, update the `main.tf` file with the new error file location and new storage bucket object.

Copy the updated terraform configs from this project folder into the bucket, replacing the previous version:

```bash
gsutil -m cp -r . gs://$TF_BUCKET/static-site/
```

Then, run another deployment to redeploy the site:

```bash
gcloud infra-manager deployments apply static-site \
    --location=$REGION \
    --service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
    --gcs-source=gs://$TF_BUCKET/static-site \
    --input-values=project_id=$PROJECT_ID,region=$REGION,bucket_name=$SITE_BUCKET
```

And check on the deployment state again as well as reviewing the progress in the GCP console:

```bash
gcloud infra-manager deployments describe static-site \
    --location=$REGION
```

Then check on the site and confirm it is active. You can print the URL with:

```bash
echo "http://storage.googleapis.com/$SITE_BUCKET/index.html"
```

Finally, check on a page that does not exist and confirm your error page now appears too:

```bash
echo "http://storage.googleapis.com/$SITE_BUCKET/does-not-exist.html"
```
