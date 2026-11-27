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

## The scenario

This configuration is for a non-production environment. It creates a Pub/Sub topic and subscription, and it can also create a Firestore database. The database is only meant for production, and the code says so:

```bash
cat main.tf
```

Look at the comment above `google_firestore_database.orders`. The database only deploys when `deploy_firestore` is `true`, and that should only happen in production.

Now look at `variables.tf`:

```bash
cat variables.tf
```

The default for `deploy_firestore` is `true`. Someone set this "accidentally". Because the default is wrong, every deployment that does not override it will create the production database.

In this demo we will:

1. Deploy the configuration with the accidental default.
2. Review the deployed resources and spot the database that should not be there.
3. Fix the variable and redeploy.
4. Confirm the deployment removed the database and is back to the known-good state.

## Deploy the configuration

Make sure the Pub/Sub and Firestore APIs are enabled:

```bash
gcloud services enable pubsub.googleapis.com firestore.googleapis.com
```

Run the deployment. Notice that we do not pass `deploy_firestore`, so the default is used:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/orders-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

Creating the Firestore database can take a minute or two.

## Review the deployed resources

Check that the deployment is active and find the latest revision:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/orders-demo \
--format="yaml(state,latestRevision)"
```

List the resources Infrastructure Manager is tracking for that revision. Replace `r-0` with the revision ID from the output above if yours is different:

```bash
gcloud infra-manager resources list \
--revision=projects/$PROJECT_ID/locations/$REGION/deployments/orders-demo/revisions/r-0
```

You should see three resources: the topic, the subscription, and `google_firestore_database.orders[0]`. That last one should not be here.

Confirm the database really exists:

```bash
gcloud firestore databases list --format="table(name,locationId,type)"
```

You can also see it in the console, under **Infrastructure Manager > orders-demo > Resources**, and under **Firestore**, where `orders-prod-db` is listed.

## Fix the variable and redeploy

Change the default for `deploy_firestore` to `false`. You can edit `variables.tf` in the Cloud Shell editor, or run:

```bash
sed -i '/variable "deploy_firestore"/,/^}/ s/default     = true/default     = false/' variables.tf
```

Confirm the change:

```bash
grep -A 4 'variable "deploy_firestore"' variables.tf
```

You should see `default     = false`.

Fixing the default in code, rather than just passing `deploy_firestore=false` on the command line, makes sure the next person who deploys does not make the same mistake.

Redeploy with the fix:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/orders-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

Terraform sees that `google_firestore_database.orders[0]` is no longer in the configuration and deletes it. The topic and subscription are unchanged.

## Confirm the deployment is back to a known-good state

Check the deployment and find the new revision:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/orders-demo \
--format="yaml(state,latestRevision)"
```

List the resources for the new revision. Replace `r-1` if yours is different:

```bash
gcloud infra-manager resources list \
--revision=projects/$PROJECT_ID/locations/$REGION/deployments/orders-demo/revisions/r-1
```

Only the topic and subscription should be listed now. Confirm the database is gone:

```bash
gcloud firestore databases list --format="table(name,locationId,type)"
```

`orders-prod-db` should no longer appear. In the console, open **Infrastructure Manager > orders-demo > Revisions** to compare `r-0` and `r-1`, and open the build logs for `r-1` to see Terraform's `Destroying...` and `Destruction complete` lines for the database.

## Clean up

Delete the deployment (this also deletes the topic and subscription):

```bash
gcloud infra-manager deployments delete \
projects/$PROJECT_ID/locations/$REGION/deployments/orders-demo
```

If you want to run the demo again, put the accidental default back:

```bash
sed -i '/variable "deploy_firestore"/,/^}/ s/default     = false/default     = true/' variables.tf
```

Firestore may not let you reuse a database name right after it is deleted. If the first deployment fails because `orders-prod-db` is unavailable, pass a different name, for example `--input-values=project_id=$PROJECT_ID,database_name=orders-prod-db-2`.
