terraform {
  backend "s3" {
    bucket         = "2026-state"
    key            = "mtn-cmr-dla/terraform.tfstate"
    region         = "ca-central-1"
    # encrypt        = true
    # dynamodb_table = "terraform-locks"
  }
}
