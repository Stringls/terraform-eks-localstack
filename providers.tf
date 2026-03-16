variable "use_localstack" {
  type    = bool
  default = true
}

provider "aws" {
  region = "us-east-1"

  dynamic "endpoints" { for_each = var.use_localstack ? [1] : []
    content {
      ec2 = "http://localhost:4566"
      eks = "http://localhost:4566"
    }
  }
}

