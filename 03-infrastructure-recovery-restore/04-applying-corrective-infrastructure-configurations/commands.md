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

This demo also uses two sets of input values, one for each environment. Set these extra variables too:

```bash
export DEV_INPUTS="project_id=$PROJECT_ID,region=$REGION,environment=dev,bucket_location=US-CENTRAL1,bucket_storage_class=NEARLINE,bucket_versioning=false,subnet_cidr=10.10.0.0/24,message_retention_duration=86400s"
export PROD_INPUTS="project_id=$PROJECT_ID,region=$REGION,environment=prod,bucket_location=US,bucket_storage_class=STANDARD,bucket_versioning=true,subnet_cidr=10.100.0.0/20,message_retention_duration=604800s"
```

## The scenario

This configuration describes one application environment: a Cloud Storage bucket, a VPC network with a subnet, and a Pub/Sub topic. The same Terraform code is used for dev and prod. Only the input values change:

| Setting | Dev | Prod |
| --- | --- | --- |
| `environment` label | `dev` | `prod` |
| Bucket location | `US-CENTRAL1` (single region) | `US` (multi-region) |
| Bucket storage class | `NEARLINE` | `STANDARD` |
| Bucket versioning | off | on |
| Subnet range | `10.10.0.0/24` | `10.100.0.0/20` |
| Topic message retention | 1 day | 7 days |

Review the code:

```bash
cat main.tf
cat variables.tf
```

The defaults in `variables.tf` are the dev values.

The `app-dev` deployment is supposed to be our dev environment. But someone deployed it with the production values, maybe by copying a command from the prod runbook. Now the dev environment has production settings: a more expensive multi-region bucket, a production network range that could clash with the real production network, and production labels that would confuse anyone looking at the project.

In this demo we will:

1. Make the accidental deployment with the prod values.
2. Review the incorrect deployment.
3. Preview a corrective deployment with the dev values, and check the plan to verify exactly what will change.
4. Apply the corrective deployment.
5. Confirm the changes in the console and in the Infrastructure Manager logs.

## Make the accidental deployment

Make sure the APIs this demo uses are enabled:

```bash
gcloud services enable pubsub.googleapis.com compute.googleapis.com storage.googleapis.com
```

Deploy `app-dev` with the prod values:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/app-dev \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=$PROD_INPUTS
```

## Review the incorrect deployment

Check that the deployment is active:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/app-dev \
--format="yaml(state,latestRevision)"
```

Then check the resources themselves:

```bash
gcloud storage buckets describe gs://${PROJECT_ID}-app-data \
--format="yaml(location,default_storage_class,versioning_enabled,labels)"

gcloud compute networks subnets describe app-subnet --region=$REGION \
--format="yaml(ipCidrRange)"

gcloud pubsub topics describe app-events \
--format="yaml(messageRetentionDuration,labels)"
```

Everything shows production values: a `US` multi-region `STANDARD` bucket with versioning, a `10.100.0.0/20` subnet, 7-day retention and `environment: prod` labels. This is the deployment we need to correct.

## Preview the corrective deployment

Before changing anything, preview what the dev values would do to the existing `app-dev` deployment. The `--deployment` flag makes the preview compare against that deployment's current state, so the plan shows only the changes:

```bash
gcloud infra-manager previews create \
projects/$PROJECT_ID/locations/$REGION/previews/app-dev-correction \
--deployment=projects/$PROJECT_ID/locations/$REGION/deployments/app-dev \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=$DEV_INPUTS
```

Check that the preview succeeded:

```bash
gcloud infra-manager previews describe \
projects/$PROJECT_ID/locations/$REGION/previews/app-dev-correction \
--format="yaml(state,errorCode,tfErrors)"
```

Export the plan:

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

You should see something like:

```
delete then create: google_storage_bucket.app_data
delete then create: google_compute_subnetwork.app
update: google_pubsub_topic.app_events
```

This tells us a lot before we apply anything:

- The bucket will be **replaced**, because a bucket's location cannot be changed in place. Any objects in it would be deleted. Here that is fine, because this bucket should never have been created as a prod bucket.
- The subnet will be **replaced**, because it is moving to a different, smaller range.
- The topic will be **updated in place** to the dev retention and labels.
- The network itself is not in the list, so it will not change.

To see exactly which attributes cause each replacement, check `replace_paths`:

```bash
jq '.resource_changes[] | select(.change.replace_paths != null) | {address, replace_paths: .change.replace_paths}' tfplan.json
```

The bucket should point at `location` and the subnet at `ip_cidr_range`.

## Apply the corrective deployment

The plan matches what we expect, so apply the dev values to the same deployment:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/app-dev \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=$DEV_INPUTS
```

## Confirm the corrective deployment worked

Check that the deployment is active and has a new revision:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/app-dev \
--format="yaml(state,latestRevision)"
```

Check the resources again:

```bash
gcloud storage buckets describe gs://${PROJECT_ID}-app-data \
--format="yaml(location,default_storage_class,versioning_enabled,labels)"

gcloud compute networks subnets describe app-subnet --region=$REGION \
--format="yaml(ipCidrRange)"

gcloud pubsub topics describe app-events \
--format="yaml(messageRetentionDuration,labels)"
```

Everything should now show the dev values.

Then confirm the same thing in the console:

- **Cloud Storage > Buckets**: `<project-id>-app-data` is now in `us-central1` with the `Nearline` default class and an `environment: dev` label.
- **VPC network > VPC networks > app-network**: the `app-subnet` range is `10.10.0.0/24`.
- **Pub/Sub > Topics > app-events**: retention is 1 day.

Finally, find the evidence that resources were recreated. In **Infrastructure Manager**, open `app-dev`, go to **Revisions**, and open the latest revision. Follow the link to its build logs and scroll to the `terraform apply` output. You should see lines like:

```
google_storage_bucket.app_data: Destroying...
google_storage_bucket.app_data: Destruction complete
google_storage_bucket.app_data: Creating...
google_compute_subnetwork.app: Destroying...
google_compute_subnetwork.app: Creating...
google_pubsub_topic.app_events: Modifying...
```

The first revision in the list is the accidental prod deployment, and the latest is the correction, so the revision history also records what happened.

## Clean up

Delete the preview and the deployment (this also deletes the bucket, network, subnet and topic):

```bash
gcloud infra-manager previews delete \
projects/$PROJECT_ID/locations/$REGION/previews/app-dev-correction

gcloud infra-manager deployments delete \
projects/$PROJECT_ID/locations/$REGION/deployments/app-dev
```

Remove the exported plan files:

```bash
rm -f tfplan.json tfplan.tfplan
```
