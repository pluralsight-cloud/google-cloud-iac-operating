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

This demo also uses a second, limited service account. Set these extra variables too:

```bash
export LIMITED_SA_NAME=im-limited-deployer
export LIMITED_SA=${LIMITED_SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com
```

## How permissions work in Infrastructure Manager

Infrastructure Manager runs Terraform as the service account you pass with `--service-account`, not as you. So the permissions that matter for creating resources are the permissions of that service account. Your own user only needs permission to start the deployment and to act as (impersonate) the service account.

In this demo we will:

1. Use our admin user to create a new service account that only has the Infrastructure Manager Agent role.
2. Try to deploy Pub/Sub resources with that service account and watch it fail with a permission error.
3. Find the error with the CLI and in the console.
4. Grant the service account access to Pub/Sub and redeploy to watch the error go away.

## Create a service account with limited permissions

Make sure the Pub/Sub API is enabled, so the only problem in this demo is permissions:

```bash
gcloud services enable pubsub.googleapis.com
```

As your admin user, create the new service account:

```bash
gcloud iam service-accounts create $LIMITED_SA_NAME \
--display-name="Infrastructure Manager limited deployer"
```

Give it only the Infrastructure Manager Agent role. This is the minimum role Infrastructure Manager needs to run Terraform, but it does not include permission to create Pub/Sub resources:

```bash
gcloud projects add-iam-policy-binding $PROJECT_ID \
--member="serviceAccount:$LIMITED_SA" \
--role="roles/config.agent"
```

If this command says the service account does not exist, wait a few seconds and run it again. New service accounts can take a moment to show up.

Confirm which roles the service account has:

```bash
gcloud projects get-iam-policy $PROJECT_ID \
--flatten="bindings[].members" \
--filter="bindings.members:serviceAccount:$LIMITED_SA" \
--format="table(bindings.role)"
```

You should only see `roles/config.agent`.

## Deploy with the limited service account

Review the `main.tf` file in this folder. It creates a Pub/Sub topic and a subscription.

Run the deployment with the limited service account:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-permissions-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$LIMITED_SA \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

The deployment should fail.

## Debug the permission failure

Check the state of the deployment and the error details:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-permissions-demo \
--format="yaml(state,stateDetail,errorCode,tfErrors,latestRevision)"
```

Look for:

- `state: FAILED`
- `errorCode: APPLY_BUILD_RUN_FAILED`
- A `tfErrors` entry for `google_pubsub_topic.orders` with `httpResponseCode: 403` and an error saying `pubsub.topics.create` was denied.

The 403 and the missing permission name tell us this is a permission problem, and they tell us which permission is missing.

List the revisions of the deployment to see each attempt:

```bash
gcloud infra-manager revisions list \
--deployment=projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-permissions-demo
```

Then describe the latest revision. Replace `r-0` with the revision ID from the list if yours is different. The `logs` field shows where the full Terraform logs are stored:

```bash
gcloud infra-manager revisions describe \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-permissions-demo/revisions/r-0 \
--format="yaml(state,errorCode,tfErrors,logs)"
```

You can also review the same error in the GCP Console: go to **Infrastructure Manager**, select the `pubsub-permissions-demo` deployment, and open the latest revision to see the Terraform error and logs.

## Fix the permissions and redeploy

Grant the limited service account permission to manage Pub/Sub:

```bash
gcloud projects add-iam-policy-binding $PROJECT_ID \
--member="serviceAccount:$LIMITED_SA" \
--role="roles/pubsub.editor"
```

Confirm the new role is there:

```bash
gcloud projects get-iam-policy $PROJECT_ID \
--flatten="bindings[].members" \
--filter="bindings.members:serviceAccount:$LIMITED_SA" \
--format="table(bindings.role)"
```

IAM changes can take a minute or two to apply. Wait briefly, then run the same deployment again. You do not need to change any Terraform code:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-permissions-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$LIMITED_SA \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

Check that the deployment is now active:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-permissions-demo \
--format="yaml(state,stateDetail,latestRevision)"
```

You should see `state: ACTIVE`. Confirm the Pub/Sub resources exist:

```bash
gcloud pubsub topics list --filter="name:orders-topic"
gcloud pubsub subscriptions list --filter="name:orders-subscription"
```

## Clean up

Delete the deployment (this also deletes the topic and subscription). Do this before removing the service account's roles, because the delete runs as that service account too:

```bash
gcloud infra-manager deployments delete \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-permissions-demo
```

Remove the role bindings and delete the limited service account:

```bash
gcloud projects remove-iam-policy-binding $PROJECT_ID \
--member="serviceAccount:$LIMITED_SA" \
--role="roles/pubsub.editor"

gcloud projects remove-iam-policy-binding $PROJECT_ID \
--member="serviceAccount:$LIMITED_SA" \
--role="roles/config.agent"

gcloud iam service-accounts delete $LIMITED_SA
```
