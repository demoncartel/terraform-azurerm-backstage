# Example: minimal

Public networking, `small` SKUs and the Container Apps hello-world image. Use
it to smoke-test the module in a sandbox subscription.

```sh
az login
export ARM_SUBSCRIPTION_ID=<sandbox subscription>
terraform init
terraform apply
curl -sSf "$(terraform output -raw backstage_url)"
terraform destroy
```

The deploying identity needs `Owner` (or `Contributor` + `Role Based Access
Control Administrator`) on the subscription, because the module creates role
assignments.
