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

## Create the Infrastructure Manager service account (one time only)

Infrastructure Manager runs Terraform as a service account that you choose, not as your own user. Every demo in this course uses the `im-deployer` service account in `$IM_SERVICE_ACCOUNT`, so we create it once here. If you already created it in this project, skip to the next section.

Enable the Infrastructure Manager and IAM APIs:

```bash
gcloud services enable config.googleapis.com iam.googleapis.com
```

Create the service account:

```bash
gcloud iam service-accounts create im-deployer \
    --display-name="Infrastructure Manager deployer"
```

Grant it the roles it needs. `roles/config.agent` lets Infrastructure Manager run Terraform with this service account. The other roles let Terraform create the resources used across the course (Cloud Storage, Pub/Sub, Firestore, networks, Cloud Run functions and their IAM settings). `roles/datastore.owner` is needed because `roles/editor` cannot create Firestore databases:

```bash
for ROLE in roles/config.agent roles/editor roles/storage.admin roles/datastore.owner roles/run.admin roles/iam.serviceAccountUser; do
  gcloud projects add-iam-policy-binding $PROJECT_ID \
      --member="serviceAccount:$IM_SERVICE_ACCOUNT" \
      --role="$ROLE" \
      --condition=None \
      --quiet > /dev/null && echo "Granted $ROLE"
done
```

If this says the service account does not exist, wait a few seconds and run it again. New service accounts can take a moment to show up.

`roles/editor` is broad. It keeps the demos simple in a sandbox project, but in a real project you should grant only the roles your configurations need.

Confirm the roles:

```bash
gcloud projects get-iam-policy $PROJECT_ID \
    --flatten="bindings[].members" \
    --filter="bindings.members:serviceAccount:$IM_SERVICE_ACCOUNT" \
    --format="table(bindings.role)"
```

## Prepare and run your deployment

First, create a Cloud Storage Bucket for Terraform configurations:

```bash
gsutil mb -p $PROJECT_ID -l $REGION gs://$TF_BUCKET
```

Next, copy the terraform configs from this project folder into the bucket:

```bash
gsutil -m cp -r . gs://$TF_BUCKET/static-site/
```

Then, run the Infrastructure Manager deployment:

```bash
gcloud infra-manager deployments apply static-site \
    --location=$REGION \
    --service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
    --gcs-source=gs://$TF_BUCKET/static-site \
    --input-values=project_id=$PROJECT_ID,region=$REGION,bucket_name=$SITE_BUCKET
```

And check on the deployment state:

```bash
gcloud infra-manager deployments describe static-site \
    --location=$REGION
```

Then check on the site and confirm it is active. You can print the URL with:

```bash
echo "http://storage.googleapis.com/$SITE_BUCKET/index.html"
```
