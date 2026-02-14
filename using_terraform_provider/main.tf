provider "aws" {
  profile = "Mgod"
  region = "ap-southeast-1"
}

resource "aws_bucket" "example" {
  bucket = "bucketname"

  tag = {
    Name = "sample"
  }
}