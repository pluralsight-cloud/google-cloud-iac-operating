## Getting started - Git clone and env vars

In general, if you need to download this code repo you can run:

```bash
git clone https://github.com/pluralsight-cloud/google-cloud-iac-operating.git
```

Then you should have all the demos you need for the course while you are still in the shell. But they will likely not remain there past your current session.

## Confirm the identity of the CLI user

Set the project you will use for this course (replace `your-project-id` with your project ID):

```bash
gcloud config set project your-project-id
```

## Set your environment variables

The commands in every demo of this course use the same environment variables. Run the block below now, and run it again at the start of every demo (or any time you open a new shell). The bucket names are built from your project ID so they are unique without you needing to make up a name. You only need to change `REGION` if you want to use a different region.

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION=us-central1
export TF_BUCKET=${PROJECT_ID}-tf-configs
export SITE_BUCKET=${PROJECT_ID}-static-site
export TEST_BUCKET=${PROJECT_ID}-test-bucket
export IM_SERVICE_ACCOUNT=im-deployer@${PROJECT_ID}.iam.gserviceaccount.com
```

Confirm the values look right:

```bash
echo "Project: $PROJECT_ID | Region: $REGION | TF bucket: $TF_BUCKET | Site bucket: $SITE_BUCKET | SA: $IM_SERVICE_ACCOUNT"
```

## Confirm the CLI credentials

Confirm the CLI credentials have sufficient permissions to interact with GCP. Test by creating a storage bucket:

```bash
gcloud storage buckets create gs://$TEST_BUCKET --location=$REGION
```

List the buckets to confirm the bucket was created:

```bash
gcloud storage buckets list --uri
```

Delete the bucket:

```bash
gcloud storage buckets delete gs://$TEST_BUCKET
```

Confirm that your GCP CLI credentials can interact with infrastructure manager:

```bash
gcloud infra-manager deployments list \
    --location=$REGION
```

You may be asked to Enable Infrastructure Manager to run this command.
