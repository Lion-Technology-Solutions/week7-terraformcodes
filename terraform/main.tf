terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = "ca-central-1"  #var.region  
}

resource "aws_iam_group" "liontech_intern" {
  name = "2026-liontech-intern" #not best practices /  we are hard coding] 
}

data "aws_iam_policy" "readonly" {
  arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_iam_group_policy_attachment" "readonly_attach" {
  group      = aws_iam_group.liontech_intern.name
  policy_arn = data.aws_iam_policy.readonly.arn
}

resource "aws_iam_user" "intern" {
  count = 40

  name = "intern-${format("%02d", count.index + 1)}"

  tags = {
    Team = "liontech-infra"
    Role = "engineer"
  }
}

resource "random_password" "intern_password" {
  count           = 40
  length          = 24
  special         = true
  override_special = "@#$%&*()-_+=[]{}<>?"
}

resource "aws_iam_user_login_profile" "intern_console" {
  count               = 40
  user                = aws_iam_user.intern[count.index].name
  password_reset_required = true
}

resource "aws_iam_group_membership" "intern_group_membership" {
  name  = "2026-liontech-intern-members"
  group = aws_iam_group.liontech_intern.name

  users = [for u in aws_iam_user.intern : u.name]
}
