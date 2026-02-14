# Terraform Associate 004

## Table of contents

1. [Infrastructure as Code](#infrastructure-as-code)
2. [What is Terraform](#what-is-terraform)
3. [Provider](#providers)
4. [Terraform Registery](#terraform-registry)
5. [Using Terraform provider](#using-terraform-providers)
6. [Terraform State](#terraform-state)
7. [Terraform Workflow](#terraform-workflow)
8. [Terraform Language](#terraform-language)
9. [Resource](#resource)
10. [Data Source](#data-source)
11. [Meta-Arguments](#meta_arguments)
12. [Resource Dependencies](#resource-depedencies)
13. [Reference to Named Values](#reference-to-named-values)
14. [Resource Addressing](#resource-addressing)
15. [Variables](#variables)
16. [Local variables](#local-variables)
17. [Outputs](#outputs)
18. [Functions in Terraform](#functions-in-terraform)
19. [Dynamic Expressions in Terraform](#dynamic-expressions-in-terraform)
20. [Type Constraints](#type-constraints)
21. [Resource Lifecycle](#resource-lifecycle)
22. [Configuration Validation](#configuration-validation)
23. [Sensitive Data Handling](#sensitive-data-handling)
24. [Module](#module)
25. [State Management](#state-management)
26. [Resource drift](#resource-drift)
27. [Spilting State file](#spilting-state-file)
28. [Remote State](#remote-state)
29. [State Locking](#state-locking)
30. [Enable Terraform Logs](#enable-terraform-logs)

## Infrastructure as Code

IaC is a practice of provision and managing infrastructure through human and machine readable code and configuration file rather than a graphical interface.

### Benifits of IaC

- Automation
- Consistency and Repeatablility
- Speed and Efficiency
- Version Control
- Scalabilty

### Declarative and Imperative

IaC can be implemennted by two primary approaches. Declarative which focus on defining the end result of infrastructure without including the in between steps. The IaC tool decide how to achive the desired state. Imperative on the othe hand need to be specifie the exact steps or commands that requeired to configure the instructure.

## What is Terraform

Terraform is an IaC tool developed by Hashicorp that let you provision infrastructure resources automatically by using declarivate human-reable code.

### How does Terraform work?

Terraform create and manage resources by interacting targeted platforms' application programming interfaces (APIs). Terraform provider enable to interact with any platforms that can access APIs.

### Terraform Core and Plugins

Terraform Core is written in Golang and CLI tool. Terrafrom Plugins are also writte in Golang and invoke by Terraform Core.

## Providers

Terraform Providers are plugis to interact with cloud platforms and other APIs. Terraform configuration need to delcare providers in order to use their repective platforms. Each providers include pre-define codes which define a set of resource types and data sources, without provider Terraform can't manage any kind of infrastructure.

## Terraform Registry

Terraform Registry is the main repository of a collection Terraform providers. Terraform Registry also provide the comprehensive documentation for a wide range of providers developed by HashiCorp, third-party vedors and community.

## Using Terraform Providers

1. define required provider in the top level ***terraform*** block
2. add a top level ***provider*** block to configure the provider-specific arguments such as authentication, region, etc.
3. install the provider by initiating the terraform workflow

```hcl
terraform {
    required_providers{
        aws = {
            source  = "hasicorp/aws"
            version = "~> 6.0"
        }
    }
    required_versionn = ">= 1.2"
}

provider {
    access_key = "aws access key"
    secret_key = "aws secret key"
    profile    = "aws iam profile"
    region     = "aws region"
}
```

### Provider Plugin Cache

`Terraform init` will always downloads the required plugins into the working directory. That would lead to stroage constraint. Terraform give the option of using a shared plugin cache. To enable the plugin cache, first need to create the terraform config file *.terraformrc* under home directory and configure plugin_cache_dir option.

`plugin_cache_dir = '$HOME/.terraform.d/plugin-cache'`

## Terraform State

Terraform state is the foundation of terraform process. Terraform state file mirror the real infrastructure. Terraform state track not only resources but also its metadata such as resource dependencies so that it can provison the resources in necessairy depencies order. Terraform state also help at syncing the configuration when collectborating.

## Terraform Workflow

Terraform have three core steps:

1. Write - write terraform configuration
2. Plan - preview the changes
3. Apply - costruct the infrastructure

Indivtual Work - Write local > `Terraform init` > `Terraform plan` and edit > `Terraform apply` > `Terraform destory`

Team Work - Branch > Write > Pull Requst (CI will `Terraform plan`) > Review > Merge > Excute (Provision Infra)

### `Terraform init` - initialize the current working direatroy to work with terraform, download providers, install modules

### `Terraform fmt` - formats Terraform configuration files

### `Terraform validate` - validates the configuration files

### `Terraform plan` - output a preview for about to make changes

### `Terraform apply` - provisions the infrastructure changes defined in the configuration files

`Terraform apply -invoke='action.aws_lambda_invoke.test'` - invoke the lambda named test and ignnore all other configuration

### `Terraform destory` - deprovisions all the infrastrucure defined in the cofiguration files

## Terraform Language

The main purpose of Terraform language is declarig resources. The terraform configuation is mainly build with blocks and arguments.

```hcl
<BLOCK TYPE> "<BLOCK LABEL>" "<BLOCK LABEL>" {
    #block body
    <IDENTIFIER> = <EXPRESSIONN> #arguument
}
```

**Note: Terraform language is a part of HashiCrop Language (HCL) which is also used in other products of HashiCrop.**

## Resource

A resource is any infrastructure object to create and manage with Terraform. To create a resources in Terraform, add `resource` blocks in the Terraform configurationn and specify the required arguments.

### Configure a resource

- Declare a `resource` block and specify a type and a label
- Configure provider arguments.
- Configure Terraform meta-arguments.

```hcl
#resource block
resource "random_pet" "name" {
  length    = 5
  separator = "-"
}

resource "aws_s3_bucket" "example" {
  bucket = random_pet.name.id

  tags = {
    Name = "Sample_Bucket"
  }
}
```

## Data Source

Terraform allow to retrive data source from the providers. To access data from a data source, configure the `data` block and specify its arguments.

```hcl
data "aws_ami" "example" {
    most_recent = true
    owners = ["self"]
    filter {
        name    = "state"
        values  = ["available"]
    }
    tags = {
        Name    = "app-server"
        Tested  = "true"
    }
}
```

## Meta_arguments

- depend_on
- count
- for_each
- lifecycle
- provider
- providers

## Resource depedencies

In most case, Terrform can detect dependencies between resouces base on configuration. In some case where Terraform cannot infer dependencies, you to need to manually create an explicit dependency with `depend_on` argument.

```hcl
resource "aws_ebs_volume" "example" {
  availability_zone = "us-west-2a"
  size              = 40

  tags = {
    Name = "VM_EBS"
  }
}

resource "aws_instance" "VM" {
    availability_zone   = "us-west-2a"
    ami                 = "ami-abc123456790"
    instance_type       = "t2.micro"

    depend_on   = [aws_ebs_volume.example]
}

resource "aws_volume_attachment" "ebs_att" {
  device_name = "/dev/sdh"
  volume_id   = aws_ebs_volume.example.id
  instance_id = aws_instance.VM.id

  depend_on = [aws_ebs_volume.example, aws_instance.VM]
}
```

## Reference to Named Values

Terraform allow to reference named values such as resource attributes, data source attributes, input variable values, output values and module outputs by using expression syntax.

Resource attribute reference syntax:

`<RESOURCE TYPE>.<RESOURCE NAME>.<ATTRIBUTE NAME>`

Data source attribute reference syntax:

`data.<DATA SOURCE TYPE>.<DATA SOURCE NAME>.<ATTRIBUTE NAME>`

Input variable reference syntax:

`var.<VARIABLE NAME>`

Output value reference syntax:

`output.<OUTPUT NAME>`

Module output reference syntax:

`module.<MODULE NAME>.<OUTPUT NAME>`

## Resource Addressing

Resource addressing is a way to uniquely identify a resource within a Terraform configuration. The syntax for resource addressing is:

`<RESOURCE TYPE>.<RESOURCE NAME>`

```hcl
resource "aws_instance" "Web_VM" {
    ami             = "ami-abc123456790"
    instance_type   = "t2.micro"
}

output "instance_id" {
    #reference the resource address with attribute "id"
    value = aws_instance.Web_VM.id
}
```

## Variables

Variables in Terraform are used to parameterize configurations, making them more flexible and reusable. Variables can be defined using the `variable` block and can have default values, descriptions, and type constraints.

```hcl
variable "instance_type" {
    description = "Type of AWS EC2 instance"
    type        = string
    default     = "t2.micro"

    validation {
        condition     = contains(["t2.micro", "t2.small", "t2.medium"], var.instance_type)
        error_message = "Instance type must be one of 't2.micro', 't2.small', or 't2.medium'."
    }
}

resource "aws_instance" "Web_VM" {
    ami             = "ami-abc123456790"
    instance_type   = var.instance_type #reference variable
}
```

### Assigning Variable Values

There are several ways to assign values to variables in Terraform:

1. **Default Values**: Define a default value in the variable block.
2. **Terraform.tfvars File**: Create a file named `terraform.tfvars` or any `.tfvars` file and define variable values in it.
3. **Command-Line Flags**: Use the `-var` flag with `terraform plan` and `terraform apply` commands.
4. **Environment Variables**: Set environment variables using the format `TF_VAR_<VARIABLE_NAME>`.
5. **Input Prompt**: Terraform will prompt for variable values during execution if not provided by other means.
6. **Variable Definitions File**: Use the `-var-file` flag to specify a file containing variable definitions.

Terraform uses a specific precedence order when determining the final value of a variable.

1. `-var` and `-var-file` command-line options
2. `.tfvars` files or `.tfvars.json` files
3. Environment variables
4. Default values in the variable block

## Local variables

Local variables in Terraform are used to define reusable values within a configuration. They are defined using the `locals` block and can help simplify complex expressions and improve readability.

```hcl
locals {
    instance_name = "web-server-${var.environment}"
    tags = {
        Name        = local.instance_name
        Environment = var.environment
    }
}

resource "aws_instance" "Web_VM" {
    ami             = "ami-abc123456790"
    instance_type   = "t2.micro"
    tags            = local.tags #reference local variable
}
```

## Outputs

Outputs in Terraform are used to expose certain values from a configuration after the infrastructure has been provisioned. They are defined using the `output` block and can be useful for displaying important information, such as resource IDs or IP addresses.

```hcl
output "instance_id" {
    description = "The ID of the AWS EC2 instance"
    value       = aws_instance.Web_VM.id #reference resource attribute
}

output "load_balancer_url" {
    description = "The URL of the load balancer"
    value       = "http://${aws_lb.web_lb.dns_name}/"
}

output "server_count" {
    description = "Number of web servers"
    value       = length(aws_instance.Web_VM.*.id) #using expression to get count
}
```

Outputs can be queried all or individually using the `terraform output` and `terraform output <OUTPUT NAME>` commands after applying the configuration.

### Outputs to expose module values

When using modules in Terraform, outputs can be defined within the module to expose specific values to the parent configuration. This allows for better modularity and reusability of code.

```hcl
module "web_server" {
    source = "./modules/web_server"
    instance_count = 3
}

output "web_server_instance_ids" {
    description = "The IDs of the web server instances"
    value       = module.web_server.instance_ids #reference module output
}
```

### Sensitive Variables and Outputs

Sensitive variables and outputs in Terraform are used to handle sensitive information, such as passwords or API keys, that should not be exposed in plain text. By marking a variable or output as sensitive, Terraform will redact its value in the CLI output and state files.

`sensitive = true` argument can be added to variable and output blocks.

## Functions in Terraform

Terraform have built-in functions to perform certain operation dynamically. Bilt-in functions can be used by calling the function with syntax:

`<FUNCTION NAME> (<ARGUMENT 1>, <ARGUMENT 2>)`

```hcl
resource "aws_instance" "Web_VM" {
    ami             = lookup(var.ami_map, var.aws_region) #using built-in function lookup()
    instance_type   = "t2.micro"

    user_data = templatefile("user_data.sh.tpl", {
        server_name = "web-server" #passing argument to the templatefile function
    })

    tags = {
        Name = merge("web-server", "-", var.environment) #using built-in function merge()
    }
}

output "current_time" {
    value = timestamp() #using built-in function timestamp()
}
```

## Dynamic Expressions in Terraform

Dynamic expressions in Terraform allow for more complex and flexible configurations by enabling the use of conditionals, loops, and other programming constructs within the configuration files.

### Conditional Expressions

Conditional expressions in Terraform allow you to choose between two values based on a condition. The syntax for a conditional expression is:

`<CONDITION> ? <VALUE IF TRUE> : <VALUE IF FALSE>`

```hcl
resource "aws_instance" "Web_VM" {
    ami             = "ami-abc123456790"
    instance_type   = var.instance_type == "large" ? "t2.large" : "t2.micro" #using conditional expression

    tags = {
        Name = var.environment == "production" ? "prod-web-server" : "dev-web-server"
    }
}
```

### For Expressions

For expressions in Terraform allow you to iterate over a collection and generate a new collection based on the elements of the original collection. The syntax for a for expression is:

`[ for <ITEM> in <COLLECTION> : <EXPRESSION> ]` for lists

`{ for <KEY>, <VALUE> in <MAP> : <KEY> => <EXPRESSION> }` for maps

```hcl
variable "availability_zones" {
    type    = list(string)
    default = ["us-west-2a", "us-west-2b", "us-west-2c"]
}

resource "aws_subnet" "example" {
    vpc_id            = aws_vpc.example.id
    cidr_block       = cidrsubnet(aws_vpc.example.cidr_block, 8, index(var.availability_zones, az))
    availability_zone = az

    #using for expression to create subnets in multiple availability zones
    for_each = { for az in var.availability_zones : az => az }
}
```

### Splat Expressions

Splat expressions in Terraform allow you to extract a specific attribute from all elements in a list of resources. The syntax for a splat expression is:

`<RESOURCE TYPE>.<RESOURCE NAME>.*.<ATTRIBUTE NAME>`

```hcl
resource "aws_instance" "Web_VM" {
    count           = 3
    ami             = "ami-abc123456790"
    instance_type   = "t2.micro"
    associate_public_ip_address = (count.index == 0) ? true : false #assign public IP only to the first instance
}
output "instance_ids" {
    value = aws_instance.Web_VM.*.id #using splat expression to get all instance IDs
}
```

### Null Values

Null values in Terraform represent the absence of a value. They can be used to conditionally omit arguments or to reset values to their default state.

```hcl
resource "aws_instance" "Web_VM" {
    ami             = "ami-abc123456790"
    instance_type   = "t2.micro"
    key_name       = var.use_key_pair ? var.key_name : null #using null to omit key_name if use_key_pair is false
}
```

## Type Constraints

Terraform support type constraints to enforce specific data types for variables and outputs. The supported types include:

### Primitive Types

- string    : "example"
- number    : 123, 45.67
- bool      : true, false

### Complex Types

- list      : ["item1", "item2"]
- map       : { key1 = "value1", key2 = "value2" }
- set       : to represent a collection of unique values  {"item1", "item2"}
- object    : to represent a collection of named attributes { name = "example", age = 30 }
- tuple     : to represent a fixed-length collection of elements with specific types [ "item1", 123, true ]

## Resource Lifecycle

Terraform provide lifecycle meta-argument to customize the behavior of resource management. The lifecycle block can include the following arguments:

- create_before_destroy : ensures that a new resource is created before the old one is destroyed during updates.
- prevent_destroy       : prevents the resource from being destroyed.
- ignore_changes        : specifies a list of resource attributes to ignore during updates.

```hcl
resource "aws_instance" "Web_VM" {
    ami             = "ami-abc123456790"
    instance_type   = "t2.micro"

    lifecycle {
        create_before_destroy = true
        prevent_destroy       = false
        ignore_changes        = [tags]
    }
}
```

## Configuration Validation

Validating the configuration is important to ensure that the infrastructure is provisioned as intended, helping to improve troubleshooting and prevent errors in deployment. Terraform allow to vlaidate configuration in serval ways:

- input variable validation
- `preconditions` and `postconditions` in resource lifecycle
- `terraform validate` command to check syntax and internal consistency
- `check` block let you validate resource attributes after provisioning without blocking the apply process

### Input Variable Validation

`validation` block can be added to variable blocks to define custom validation rules using expressions to ensure that the variable values meet specific criteria.

```hcl
variable "cidr_block" {
    description = "the CIDR block for the VPC"
    type        = string
    validation {
        condition     = can(cidrnetmask(var.cidr_block)) && cidrnetmask(var.cidr_block) >= 16 && cidrnetmask(var.cidr_block) <= 28
        error_message = "The CIDR block must be a valid CIDR notation with a netmask between /16 and /28."
    }
}
```

### Preconditions and Postconditions

`precondition` blocks can be use to validate conditions before creating or updating a resource, data source, or output.

```hcl
resource "aws_instance" "example" {
  ami           = "ami-abc123456790"
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.example.id
  associate_public_ip_address = true

  lifecycle {
    precondition {
      condition     = aws_instance.example.associate_public_ip_address == true
      error_message = "Public IP must be associated with the instance."
    }
  }
}

output "instance_public_ip" {
    value = aws_instance.example.public_ip

    precondition {
        condition     = self.associate_public_ip_address == true
        error_message = "The instance must have a public IP address."
    }
}
```

`postcondition` blocks can be used to validate conditions after a resource has been created or updated.

```hcl
resource "aws_instance" "example" {
  ami           = "ami-abc123456790"
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.example.id

  lifecycle {
    postcondition {
      condition     = self.public_ip != ""
      error_message = "The instance must have a public IP address after creation."
    }
  }
}

output "instance_public_ip" {
    value = aws_instance.example.public_ip

    postcondition {
        condition     = self != ""
        error_message = "The output value must not be empty."
    }
}
```

### Check Block

Use the check block to validate your infrastructure outside of the typical resource lifecycle. `check` block execute as the final step of paln or apply process.

```hcl
check "validate_internet_gateway" {
    assert {
        condition     = length(aws_internet_gateway.example.*.id) > 0
        error_message = "At least one Internet Gateway must be created."
    }
}

check "validate_ami_architecture" {
    data "aws_ami" "example" {
        most_recent = true
        filters = [{
            name   = "architecture"
            values = ["x86_64"]
        }]
    }

    assert {
        condition     = data.aws_ami.example.architecture == "x86_64"
        error_message = "The selected AMI must be for the x86_64 architecture."
    }
}
```

### Continous validation in HCP terraform

If you enable health checks on a workspace, HCP Terraform continuously validates any check blocks, preconditions, and postconditions in your workspace's configuration to regularly verify your infrastructure. For example, you can use a check block to continuously monitor the validity of an API gateway certificate. Continuous validation alerts you when the condition fails, so you can update the certificate and avoid errors the next time you want to update your infrastructure.

### Order of  validation

Terraform validates the configuration as early as possible in the workflow to catch errors before making any changes to infrastructure. The order of validation is as follows:

1. input variable validation is executed before generating the execution plan.
2. preconditions is executed during the plan phase before any changes are made to the infrastructure.
3. postconditions is executed while applying changes after a resource has been created or updated.
4. check blocks is executed at the end of the plan or apply process and every time health assessments runs on a workspace in HCP Terraform.

which order terrafrom executes for checks, preconditions, and postconnditions is depend on whther terraform have the condition's value before or after making changes to the infrastructure.

- If the condition's value is known before making changes, Terraform executes the validation during the plan phase.
- If the condition's value is only known after making changes, Terraform executes the validation during the apply phase.

all validations must include error_message argument to provide a clear message when the validation fails.

## Sensitive Data Handling

Nature of terrform workflow may need to include several sensitive data such as api tokens, database passwords, and other credentials to provision and manage the infrastructure. Terrafrom store sensitive data in plane text in state files and plan files if put sercret value directly in the configuration. It is important to handle sensitive data properly to prevent unintentional exposure.

It is important to not include state files and plan files in version control systems. Use remote state backends with encryption and access controls to store state files securely.

`sensitive` argument can be added to variable and output blocks to hide those values from CLI output and in HCP Terraform UI. Howerver, sensitive data will still be stored in plain text in state files.

`ephemeral` argument and `ephemeral` block can be used to mark resource attributes as ephemeral so that those values are not stored in the state file.

by combining `sentitive` and `ephemeral`, you can prevent terraform from storing sensitive data in state files and exposing them in CLI output.

```hcl
variable "db_password" {
    description = "The password for the database"
    type        = string
    sensitive   = true
    ephemeral   = true
}
```

Terraform also allow to use environment variables to pass sensitive data during execution without hardcoding them in the configuration files.

`export TF_VAR_db_password="your_database_password"`

You can also use external secret management tools such as HashiCorp Vault, AWS Secrets Manager, or Azure Key Vault to store and retrieve sensitive data securely. Integrate these tools with Terraform to fetch sensitive values at runtime without hardcoding them in the configuration files.

## Module

A module in Terraform is a container for multiple resources that are used together. Modules can be used to create reusable components, organize code, and encapsulate complex configurations. Terraform has two types of modules: root module and child modules.

- Root Module is the main module where you define your infrastructure. It is the main directory where configuration files are located and where you run Terraform commands.

- Child Modules are modules that are called by the root module or other child modules. They are defined in separate directories and can be reused across different configurations.

After configurating, you need to install the module by running `terraform init` or `terraform get` to download the module source and its dependencies.

### Module block

To use a module in Terraform, you need to declare a `module` block in your configuration and specify the source of the module. Modules can be sourced from local directories, VCS repositories, or the Terraform Registry.

```hcl
module "ec2_instance" {
  #using module from Terraform Registry
  source  = "terraform-aws-modules/ec2-instance/aws"

  #can add for_each or count to create multiple instances with the module 
  #instead of using the module multiple times in the configuration
  for_each = toset(["one", "two", "three"])

  name = "instance-${each.key}"

  instance_type = "t3.micro"
  key_name      = "user1"
  monitoring    = true
  subnet_id     = "subnet-eddcdzz4"

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}
```

### Module Outputs

Modules can also have outputs that expose specific values to the parent configuration. This allows for better modularity and reusability of code.

```hcl
module "web_server" {
    source = "./modules/web_server"
    instance_count = 3
}

output "web_server_instance_ids" {
    description = "The IDs of the web server instances"
    value       = module.web_server.instance_ids #reference module output
}
```

### `moved` block

You may want to move existing resources into a module. To change a resource address and move a resource into a child module without destroying and recreating it, use the `moved` block.

```hcl
moved {
    from = aws_instance.Web_VM
    to = module.web_server.aws_instance.Web_VM
}
```

### `removed` block

If you want to remove a module from your configuration without destroying the actual resource, you can use the `removed` block. This is useful when you want to decommission a resource but keep it intact in the infrastructure.

```hcl
removed {
    from = module.web_server

    lifecycle {
        destroy = false
    }   
}
```

### Standard Module Structure

A standard module structure typically includes the following files:

minimal-module/

```bash
$ tree minimal-module/
.
├── README.md
├── main.tf
├── variables.tf
├── outputs.tf
```

complete-module/

```bash
$ tree complete-module/
.
├── README.md
├── main.tf
├── variables.tf
├── outputs.tf
├── ...
├── modules/
│   ├── nestedA/
│   │   ├── README.md
│   │   ├── variables.tf
│   │   ├── main.tf
│   │   ├── outputs.tf
│   ├── nestedB/
│   ├── .../
├── examples/
│   ├── exampleA/
│   │   ├── main.tf
│   ├── exampleB/
│   ├── .../
```

### Module Composition

Module composition is the practice of building complex infrastructure by combining multiple modules together. This allows for better organization, reusability, and maintainability of Terraform configurations.

```hcl
module "network" {
    source = "./modules/network"
}

module "web_server" {
    source = "./modules/web_server"
    subnet_id = module.network.subnet_id #reference output from network module
}
```

## State Management

Terraform state is a crucial component of Terraform's operation. It tracks the current state of your infrastructure and allows Terraform to know what changes to make when you run `terraform apply`. The state file is used to map real-world resources to their configuration in Terraform, ensuring that Terraform can manage and update resources correctly.

### Resource drift

Resource drift occurs when the actual state of your infrastructure diverges from the state defined in your Terraform configuration. This can happen when changes are made to resources outside of Terraform, such as through a cloud provider's console or API. If state and configuration do not match, Terraform may attempt to make unintended changes to your infrastructure when you run `terraform apply`.

`terraform plan -refresh-only` can be used to update the state file with the current state of the infrastructure without making any changes. This allows you to see any drift between the state and infrastructure before applying changes with `terraform apply -refresh-only`.

### Spilting State file

As your infrastructure grows, you may want to split your state file into multiple files for better organization and management. This will help to reduce the risk of state file corruption and improve performance when working with large infrastructures. It also allows to manage different environments separately by having separate state files for each environment.

### Dependencies with split state files

When splitting state files, it's important to consider dependencies between resources. If resources in different state files have dependencies on each other, you need to ensure that Terraform can still manage those dependencies correctly. This may involve using data sources to reference resources across state files or using remote state backends to share state information between different configurations.

`terraform graph` command can help to visualize the dependencies between resources and identify any potential issues when splitting state files.

### Migrate resource

There are two common approaches to migrate resources between state files:

- remove and import

remove a resource from state file without destroying the resource

```hcl
removed {
  from = aws_instance.example

  lifecycle {
    destroy = false
  }
}
```

`terraform state rm aws_instance.example`

import an exisiting resource to a new state file

```hcl
import {
    id = "i-09765432112345df2" # example instance ID
    to = aws_instance.example
}
```

`terraform import aws_instance.example aws_instance.example`

- move resources directly to a new state file

`terraform state mv -state ../source.tfstate -state-out=../destination.tfstate aws_instance.example aws_instance.new_example`

## Remote State

Remote state in Terraform refers to the practice of storing the Terraform state file in a remote location rather than on the local filesystem. This is particularly useful when working in a team or managing infrastructure across multiple environments, as it allows for better collaboration and ensures that everyone is working with the same state information.
Using remote state backends also provides additional benefits such as state locking, versioning, and encryption, which help to prevent conflicts and ensure the integrity of the state file.

`backend` block allow to configure remote state backends in Terraform unless you are using HCP Terraform which automatically configure remote state backend for you. You can either nest the `backend` block within the `terraform` block or configure it in a separate file.

```hcl
terraform {
    backend "s3" {
        bucket = "my-terraform-state" #the name of the S3 bucket to store the state file
        key    = "path/to/my/terraform.tfstate" #the path within the bucket where the state file will be stored
        region = "us-west-2"
    }
}
```

### Backend Initialization

After configuring the backend, you need to initialize it by running `terraform init`. This will set up the remote state backend and migrate any existing state to the remote location if necessary.

You can also migrate an existing state file to a new remote backend by using the `terraform init -migrate-state` command, which will prompt you to confirm the migration before proceeding.

### pull the latest state from remote backend

`terraform state pull > terraform.tfstate`

### push the local state to remote backend

`terraform state push terraform.tfstate`

### State Locking

State locking is a mechanism used by Terraform to prevent concurrent modifications to the state file. When a user runs `terraform apply`, Terraform will acquire a lock on the state file to ensure that no other user can make changes to it at the same time. This helps to prevent conflicts and ensure the integrity of the state file.

You can force unlock a state file if it becomes locked due to an error or if a user forgets to release the lock by using the `terraform force-unlock` command followed by the lock ID.

### Terraform state list

- `terraform state list` - list all the resources in the state file
- `terraform state list <RESOURCE TYPE>.<RESOURCE NAME>` - list specific resources in the state file
- `terraform state list module.<MODULE NAME>` - list all resources in a module in the state file
- `terraform state list -state=../terraform.tfstate` - list resources in a specific state file
- `terraform state list -id=<RESOURCE ID>` - list resources with a specific ID in the state file

### Terraform state show

- `terraform state show` - show detailed information about a specific resource in the state file

## Enable Terraform Logs

You can enable Terraform logs by setting the `TF_LOG` environment variable to one of the following log levels: TRACE, DEBUG, INFO, WARN, or ERROR. The log levels are ordered from most to least verbose.

`TF_LOG_CORE` or `TF_LOG_PROVIDER` environment variables can be used to set log levels specifically for core Terraform components or provider plugins, respectively.

Use `TF_LOG_PATH` environment variable to specify a file path where the logs should be written. If not set, logs will be output to standard error.

### References

- [Terraform Associate Learning Path (004)](https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-study-004)
