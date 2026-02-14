# Resource

A resource is any infrastructure object to create and manage with Terraform. To create a resources in Terraform, add `resource` blocks in the Terraform configurationn and specify the required arguments.

Configurations

- main.tf
- terraform.tf

1. Configure a resource

   - Declare a `resource` block and specify a type and a label
   - Configure provider arguments.

2. Inititate workflow and download providerr with `terraform init`

3. Review plan with `terraform plan`

4. Create bucket with `terraform apply` & confirm the operation

5. Delete bucket with `terraform destroy`
