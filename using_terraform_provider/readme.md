# Using Terraform Providers

1. define required provider in the top level ***terraform*** block (terraform block can be inside configuration or seperate file **terraform.tf**)
2. add a top level ***provider*** block to configure the provider-specific arguments such as authentication, region, etc.
3. install the provider by initiating the terraform workflow with `terraform init` command
