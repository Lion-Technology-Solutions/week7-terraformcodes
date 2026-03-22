terraform {
  backend "s3" {
    bucket = "2026-state"
    key    = "terraform.tfstate"
    region = "ca-central-1"
  }
}
