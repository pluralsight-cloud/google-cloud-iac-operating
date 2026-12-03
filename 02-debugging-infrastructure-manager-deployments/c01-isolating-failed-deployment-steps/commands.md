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

Make sure the Firestore APIs are enabled:

```bash
gcloud services enable firestore.googleapis.com
```

Also make sure your service role has permissions to deploy a FireStore resource:

```bash
gcloud projects add-iam-policy-binding $PROJECT_ID \
--member="serviceAccount:$IM_SERVICE_ACCOUNT" \
--role="roles/datastore.owner" --condition=None
```

## Running the deployment

Start with a preview deployment:

```bash
gcloud infra-manager previews create \
projects/$PROJECT_ID/locations/$REGION/previews/firestore-preview \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

See if Infrastructure Manager reports any errors. 

If so, check the `variables.tf` file and notice that there is no default variable.

Then, set a `database_name` variable with the CLI and retest your deployment preview:

```bash
gcloud infra-manager previews create \
projects/$PROJECT_ID/locations/$REGION/previews/firestore-preview \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID,database_name=demo-firestore
```

If that succeeds, run the real deployment:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/firestore-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID,database_name=demo-firestore
```

## Verify the deployment and clean up:

Check that the firestore database was created using the CLI:

```bash
gcloud firestore databases list
```

Also confirm it was created in the GCP Console.

Then delete the deployment and the preview:

```bash
gcloud infra-manager deployments delete \
projects/$PROJECT_ID/locations/$REGION/deployments/firestore-demo --quiet

gcloud infra-manager previews delete \
projects/$PROJECT_ID/locations/$REGION/previews/firestore-preview --quiet
```

By default, Terraform does not delete a Firestore database when it is destroyed. It only stops tracking it. So delete the database directly:

```bash
gcloud firestore databases delete --database=demo-firestore --quiet
```

Confirm it is gone:

```bash
gcloud firestore databases list
```
