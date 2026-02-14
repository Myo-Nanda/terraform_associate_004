provider "aws" {
  profile = "Mgod"
  region  = "ap-southeast-1"
}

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