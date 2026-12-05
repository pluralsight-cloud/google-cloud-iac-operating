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

## How source dependencies work in Infrastructure Manager

When a Terraform configuration uses a `module` block with a remote `source` (like a GitHub repo), Terraform has to download that module during `terraform init`, before it can plan or apply anything. Infrastructure Manager runs `init` for you inside its build, so if the module source is wrong, the deployment fails during init and no resources are created.

In this demo we will:

1. Deploy a configuration that consumes the `pubsub-topic` module from this course's GitHub repo, but with the wrong path to the module.
2. Watch the deployment fail and find the error with the CLI and in the console.
3. Verify where the module actually lives in the repo.
4. Fix the `source` in the Terraform code, redeploy, and confirm the Pub/Sub topic was created.

## Review the Terraform code

Make sure the Pub/Sub API is enabled, so the only problem in this demo is the module source:

```bash
gcloud services enable pubsub.googleapis.com
```

Review the `main.tf` file in this folder. It does not create any resources directly. Instead, it calls a module:

```bash
cat main.tf
```

The `source` is made of three parts:

- `git::https://github.com/pluralsight-cloud/google-cloud-iac-operating.git` is the repo to download.
- `//modules/pubsub-topic` is the folder inside the repo that holds the module.
- `?ref=main` is the branch (or tag, or commit) to use.

## Deploy with the incorrect module source

Run the deployment:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-module-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

The deployment should fail.

## Debug the source dependency failure

Check the state of the deployment and the error details:

```bash
gcloud infra-manager deployments describe \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-module-demo \
--format="yaml(state,stateDetail,errorCode,tfErrors,errorLogs,latestRevision)"
```

Look for `state: FAILED` and an `errorCode` such as `REVISION_FAILED`. Notice that `tfErrors` is likely empty. That is a clue: `tfErrors` lists errors for specific resources during apply, and we never got that far. Terraform failed while downloading the module, before it knew about any resources.

This tells us Terraform reached GitHub and found the repo, but the folder we asked for does not exist in it.

You can also review the same error in the GCP Console: go to **Infrastructure Manager**, select the `pubsub-module-demo` deployment, and open the latest revision to see the error and the link to the build logs.

## Fix the module source and redeploy

Update the main.tf file with nano so that the correct URL is present for the source. You should see:

```
source = "git::https://github.com/pluralsight-cloud/google-cloud-iac-operating.git//reference-modules/pubsub-topic?ref=main"
```

Run the same deployment again:

```bash
gcloud infra-manager deployments apply \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-module-demo \
--service-account=projects/$PROJECT_ID/serviceAccounts/$IM_SERVICE_ACCOUNT \
--local-source=. \
--input-values=project_id=$PROJECT_ID
```

It should be successful.

Confirm the topic created by the module exists:

```bash
gcloud pubsub topics list --filter="name:source-demo-topic"
```

## Clean up

Delete the deployment (this also deletes the topic):

```bash
gcloud infra-manager deployments delete \
projects/$PROJECT_ID/locations/$REGION/deployments/pubsub-module-demo
```
