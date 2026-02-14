provider "aws" {
  profile = "Mgod"
  region = "ap-southeast-1"
}

resource "aws_s3_bucket" "example" {
  bucket = "bucketname"

  tags = {
    Name = "sample"
  }
}