terraform {
  required_providers {
    stash = {
      source = "okunix/stash"
    }
  }
}


variable "stash_username" {
  type = string
}

variable "stash_password" {
  type = string
}

variable "new_stash_password" {
  type      = string
  default   = "t0ps3cr3t$123"
  sensitive = true
}

variable "super_secret_data" {
  type      = string
  default   = "secret_data"
  sensitive = true
}

provider "stash" {
  api_version = "v1"
  api_server  = "http://localhost:7878"
  user {
    username = var.stash_username
    password = var.stash_password
  }
}

data "stash_user" "self" {
}

resource "stash_stash" "new_stash" {
  name        = "new_stash"
  description = "my description"
  password    = var.new_stash_password
}

resource "stash_secret" "test_secret" {
  depends_on = [stash_stash.new_stash]
  stash_id   = stash_stash.new_stash.id
  name       = "test-secret.1"
  value      = var.super_secret_data
}

data "stash_secret" "test_secret" {
  depends_on = [stash_secret.test_secret]
  stash_id   = stash_secret.test_secret.stash_id
  name       = stash_secret.test_secret.name
}

output "test_secret" {
  depends_on = [data.stash_secret.test_secret]
  value      = data.stash_secret.test_secret.value
  sensitive  = true
}
