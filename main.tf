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

provider "stash" {
  api_version = "v1"
  api_server  = "http://localhost:7878"
  user {
    username = var.stash_username
    password = var.stash_password
  }
}

data "stash_whoami" "current_user" {

}

output "current_user" {
  depends_on = [data.stash_whoami.current_user]
  value      = data.stash_whoami.current_user.username
}

data "stash_user_by_id" "admin" {
  id = "bc8e4d8a-87f9-4c2e-b294-1663d5a42e66"
}

output "admin_user_info" {
  depends_on = [data.stash_user_by_id.admin]
  value      = data.stash_user_by_id.admin.username
}

data "stash_user_by_name" "test_user" {
  username = "test"
}

output "test_user_info" {
  depends_on = [data.stash_user_by_name.test_user]
  value      = data.stash_user_by_name.test_user.id
}

data "stash_stash_by_name" "something" {
  depends_on    = [data.stash_user_by_name.test_user]
  name          = "something"
  maintainer_id = data.stash_user_by_name.test_user.id
}

output "something_stash" {
  depends_on = [data.stash_stash_by_name.something]
  value      = data.stash_stash_by_name.something
}
