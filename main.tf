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

data "stash_user" "admin" {
  id = "45dcd5f3-ed05-43ba-a7c5-933c8630a42d"
}

output "test_user_ds" {
  value = data.stash_user.admin
}

data "stash_user" "self" {
}

output "myself" {
  value = data.stash_user.self
}

data "stash_stash" "something" {
  depends_on    = [data.stash_user.self]
  name          = "test_stash"
  maintainer_id = data.stash_user.self.id
}


data "stash_stash" "test1" {
  depends_on    = [data.stash_user.self]
  name          = "test1"
  maintainer_id = data.stash_user.self.id
}

data "stash_stash" "test2" {
  depends_on    = [data.stash_user.self]
  name          = "test_stash2"
  maintainer_id = data.stash_user.self.id
}

resource "stash_member" "admin" {
  depends_on = [data.stash_stash.something, data.stash_user.admin]
  stash_id   = data.stash_stash.something.id
  user_id    = data.stash_user.admin.id
}

resource "stash_secret" "test_secret" {
  depends_on = [data.stash_stash.test2]
  stash_id   = data.stash_stash.test2.id
  name       = "topsecret-changed"
  value      = "t0Ps3cr3t"
}

resource "stash_stash" "new_stash" {
  name        = "New_Stash_With_Moon"
  description = "my description, go artemis 2!"
  password    = "t0ps3cr3t$123"
}

resource "stash_secret" "another_secret" {
  depends_on = [stash_stash.new_stash]
  stash_id   = stash_stash.new_stash.id
  name       = "ahoy1"
  value      = "hellow_moon"
}

data "stash_secret" "ahoy" {
  depends_on = [stash_secret.another_secret]
  stash_id   = stash_secret.another_secret.stash_id
  name       = stash_secret.another_secret.name
}

output "ahoy" {
  depends_on = [data.stash_secret.ahoy]
  value      = data.stash_secret.ahoy.value
  #sensitive  = true
}
